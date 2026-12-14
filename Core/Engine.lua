local ADDON_NAME, ns = ...
local L = ns.L

ns.Engine = {}
local Engine = ns.Engine

Engine.trackedSpells   = {}
Engine.trackedItems    = {}
-- Keyed by item, not by spell: two quality ranks of one potion cast the SAME use spell.
Engine.itemUseSpell    = {}   -- [itemID] = use spellID
Engine.itemSpells      = {}   -- [use spellID] = true
Engine.lastUsedSpell   = nil
Engine.restoredOwner   = {}   -- [itemID] = true, owner re-bound from SavedVariables after a reload
Engine.trackedOffensives = {}
Engine.auraDurations   = {}
Engine.auraObserved    = {}
Engine._offPending     = {}
Engine._offPendingStart = {}  -- [spellID] = entry startTime at drop time, so a recast before the flush is not popped as ready
Engine.auraPending     = {}   -- [auraInstanceID] = { cast, solo }, spell not yet known, resolved out of combat where the id reads plain
Engine.auraRec         = {}   -- [spellID] = { start, duration }, current target only, cast-anchored
Engine.castMap         = {}   -- persisted [castSpellID] = { [debuffSpellID] = true }, an unordered set learned out of combat
Engine.offConfirmed    = {}   -- [spellID] = true once one of our casts has claimed the dot. The only ids allowed into the retail offensive catalog, so a foreign dot cannot ride in on a target-swap reseed
Engine.auraRoll        = {}   -- persisted [spellID] = seconds a refresh adds
Engine.ignoredOffUntil = {}   -- [spellID] = GetTime cutoff a manual forget sets to hold a still-live dot off re-adoption until its copy expires
Engine._liveInsts      = {}   -- [auraInstanceID] = true, target-wide drop-detection only, no identity (secret in combat). Empties = the target lost all of our dots
Engine._offLearnInsts  = {}   -- [auraInstanceID] = true, instances captured during a /cm offlearn window, resolved to their cast out of combat
Engine._reanchorAt     = {}   -- [spellID] = last re-anchor GetTime, debounces a proc/Divine-Toll recast burst that would otherwise freeze a dot at the lane start
Engine.knownDurations  = {}   -- learned out of combat and persisted, talent-adjusted, overrides baseline
Engine.observedDurations = {} -- learned in combat from a spell's full observed lifetime. Below a trusted known and above baseline, and capped by LateSpanCap on Forever
Engine._seenReady      = {}   -- spellIDs seen off their own cooldown this session, which gates trusting an observed span
Engine._activeSince    = {}   -- when each spell's cooldown began (first isActive, during GCD) = its real start
Engine.baselineDurations = {} -- hardcoded fallback or GetSpellBaseCooldown seed. Read when nothing is learned, and on Forever it caps an observed span that has no known
Engine._chargeOnCdSince = {}  -- when a multi-charge spell's on-cooldown state began, which debounces the partial-use isActive blip
Engine.entries         = {}
Engine._buffByName     = {}   -- Forever only, saved per character: [buff name] = { key, buffSpellID, icon, duration, variable, byPoints }, learned out of combat
Engine._buffSeenWith   = {}   -- Forever only, saved per character: [buff key] = { [other key] = true }, buffs read in the same pass
Engine._castNames      = {}   -- Forever only: [cast spellID] = name, so a per-cast GetSpellInfo table is not allocated
Engine._trackedCastAt  = {}   -- Forever only: [tracked spellID] = GetTime of its last cast. Not _castAt, which OnCastForAuras owns
Engine._cooldownByName = {}   -- Classic and Forever: [spell name] = the id a cooldown spell is tracked under, rebuilt with trackedSpells
Engine.cooldownViewerFound = false
Engine.testActive      = false
Engine.testSpellIDs    = { 184575, 853, 633, 642 }
-- Gate ready-popup suppression during the loading-screen cooldown blackout (ScanSpells).
Engine._loadingScreen      = false
Engine._readyBlackoutUntil = 0
-- Cast->re-anchor pipeline counters for the /cm anchor probe (numbers only, no per-cast allocs).
Engine._probe = { seen = 0, matched = 0, anchored = 0, aliasHit = 0 }
Engine._traceState = {}   -- per-spell last state string for the /cm anchor arm tracer

-- Blizzard ItemConsumableSubclass IDs: 1 = Potion, 2 = Elixir, 3 = Flask/Phial.
local TRACKED_CONSUMABLE_SUBCLASS = { [1] = true, [2] = true, [3] = true }
-- Era alone reports no consumable subclass - a potion, an elixir, food and drink all read back class
-- 0 sub 0 there - so 1/2/3 matches nothing and food rides along. TBC and MoP classify properly.
if ns.Compat.IS_CLASSIC then
	TRACKED_CONSUMABLE_SUBCLASS[0] = true
end
local TRINKET_SLOTS = { 13, 14 }

-- Conjured items sit in consumable buckets that also hold fishing lures, quest items and food,
-- with no API field separating them (measured on retail and TBC), so they are matched by id.
local ALWAYS_BAG_ITEMS = {
	-- Mage mana gems, Agate through Emerald plus the merged modern Mana Gem
	[5513] = true, [5514] = true, [8007] = true, [8008] = true, [22044] = true, [36799] = true,
	-- Warlock healthstones: base ranks, the ten Improved variants, and TBC's Master ranks
	[5509] = true, [5510] = true, [5511] = true, [5512] = true, [9421] = true,
	[19004] = true, [19005] = true, [19006] = true, [19007] = true, [19008] = true,
	[19009] = true, [19010] = true, [19011] = true, [19012] = true, [19013] = true,
	[22103] = true, [22104] = true, [22105] = true,
	-- Fishliver Oil, measured at a real 120s item cooldown. Attuned Dampener (12650) has one too and
	-- is left out on purpose - it works on one raid boss, so it would be noise on every other pull.
	[1322] = true,
}

-- Shared with /cm bagscan so the diagnostic can never disagree with what discovery did.
local function ClassifyBagItem(itemID)
	if ALWAYS_BAG_ITEMS[itemID] then return true, "matched by id" end
	if not (C_Item and C_Item.GetItemInfoInstant) then return false, "no item API" end
	local _, _, _, _, _, classID, subclassID = C_Item.GetItemInfoInstant(itemID)
	local consumableClass = (Enum and Enum.ItemClass and Enum.ItemClass.Consumable) or 0
	if classID ~= consumableClass then return false, "not a consumable" end
	if TRACKED_CONSUMABLE_SUBCLASS[subclassID] then
		return true, subclassID == 0 and "Era catch-all, no subclass to narrow on" or "potion/elixir/flask"
	end
	return false, "consumable subclass not tracked"
end

Engine.readyCurve      = nil
Engine.progressCurve   = nil
local MAX_DURATION = 600
-- A persisted/learned duration at or below this is a GCD-length mis-read, not a real cooldown.
-- Both the load filter and the trust check (KNOWN_TRUST_MIN) reject it so the spell falls back to
-- its baseline instead of extrapolating from ~1.5s and snapping to the ready edge with time left.
local MIN_TRUSTED_DURATION = 2.5

local READY_BLACKOUT_GRACE = 3      -- seconds after a loading screen, because cooldowns re-sync late
local READY_MAX_POPS_PER_SCAN = 3   -- more ready edges than this in one scan = a blackout, not real
local SHARED_CD_TOL = ns.CONST.SHARED_CD_TOL

-- Same start+end alone is NOT a shared cooldown: two independent same-duration abilities fired
-- together (e.g. Arcane Power + Icy Veins) must not merge. Spells match on name, items on exact start.
function ns.IsSameSharedCD(a, b)
	-- Test entries are seeded together and recycle donor names, so they would merge into one icon.
	if a._source == "test" or b._source == "test" then return false end
	-- Not an unconditional true: the callers' start bound is a tolerance now, so two different
	-- trinkets fired moments apart would reach here and collapse into one icon.
	if a.itemID and b.itemID then return a.startTime == b.startTime end
	if a.itemID or b.itemID then return false end
	return a.name ~= nil and a.name == b.name
end


function ns.IsLastUsedItem(e)
	if e.itemID == nil then return false end
	if Engine.restoredOwner[e.itemID] then return true end
	local spellID = Engine.lastUsedSpell
	if spellID == nil then return false end
	return Engine.itemUseSpell[e.itemID] == spellID
end

-- Baseline (no haste/talent) cooldowns. A learned read overrides these because
-- it accounts for talent modifications. Covers Paladin (Ret) and Mage (all specs).
local FALLBACK_DURATIONS = {
	[375576] = 60,   -- Divine Toll
	[343527] = 60,   -- Execution Sentence
	[853]    = 45,   -- Hammer of Justice
	[96231]  = 15,   -- Rebuke
	[115750] = 90,   -- Blinding Light
	[633]    = 600,  -- Lay on Hands (10min, talent reduces)
	[391054] = 600,  -- Intercession
	[642]    = 300,  -- Divine Shield
	[1022]   = 300,  -- Blessing of Protection
	[1044]   = 25,   -- Blessing of Freedom
	[190784] = 45,   -- Divine Steed
	[403876] = 60,   -- Divine Protection
	[255937] = 30,   -- Wake of Ashes
	[31884]  = 120,  -- Avenging Wrath / Crusade
	[31935]  = 15,   -- Avenger's Shield
	[26573]  = 9,    -- Consecration
	[184662] = 120,  -- Shield of the Righteous
	[407480] = 6,    -- Templar Strike
	[407627] = 6,    -- Templar Slash
	[20271]  = 12,   -- Judgment
	[184575] = 10,   -- Blade of Justice
	[24275]  = 7.5,  -- Hammer of Wrath
	[410126] = 60,   -- Searing Glare

	[122]    = 30,   -- Frost Nova
	[1953]   = 15,   -- Blink
	[212653] = 25,   -- Shimmer, replaces Blink
	[2139]   = 24,   -- Counterspell
	[45438]  = 240,  -- Ice Block
	[55342]  = 120,  -- Mirror Image
	[66]     = 300,  -- Invisibility
	[110959] = 90,   -- Greater Invisibility
	[80353]  = 300,  -- Time Warp
	[120]    = 12,   -- Cone of Cold
	[342245] = 60,   -- Alter Time
	[389713] = 25,   -- Displacement
	[235450] = 25,   -- Prismatic Barrier (Arcane)
	[11426]  = 25,   -- Ice Barrier (Frost)
	[235313] = 25,   -- Blazing Barrier (Fire)

	[365350] = 90,   -- Arcane Surge
	[321507] = 45,   -- Touch of the Magi
	[12051]  = 90,   -- Evocation
	[205025] = 60,   -- Presence of Mind
	[157980] = 25,   -- Supernova
	[153626] = 60,   -- Arcane Orb (talent)

	[190319] = 120,  -- Combustion
	[257541] = 25,   -- Phoenix Flames
	[108853] = 12,   -- Fire Blast
	[31661]  = 20,   -- Dragon's Breath
	[153561] = 45,   -- Meteor
	[157981] = 25,   -- Blast Wave

	[84714]  = 60,   -- Frozen Orb
	[12472]  = 180,  -- Icy Veins
	[235219] = 270,  -- Cold Snap (resets Frost cooldowns)
	[205021] = 75,   -- Ray of Frost
	[153595] = 30,   -- Comet Storm
	[157997] = 25,   -- Ice Nova
	[33395]  = 25,   -- Freeze (water elemental / pet)

	[6948]   = 600,  -- Hearthstone
}

Engine._tickCount        = 0
Engine._curvesBuilt      = false


local function GetSpellNameIcon(spellID)
	if C_Spell and C_Spell.GetSpellInfo then
		local info = C_Spell.GetSpellInfo(spellID)
		if info then return info.name, info.iconID end
	end
	return "?", 134400
end


-- A secret used as a table key throws, so nothing read off an aura record is trusted.
local function PlainOrNil(v)
	local iss = _G.issecretvalue
	if iss and iss(v) then return nil end
	return v
end


-- The first return means an aura EXISTS at this index, not that it read plain. Treating an unreadable buff as the end of the list stops the sweep early.
local function GetPlayerBuff(i)
	if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
		local d = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
		if not d then return false end
		return true, PlainOrNil(d.name), PlainOrNil(d.spellId), PlainOrNil(d.duration),
			PlainOrNil(d.icon), PlainOrNil(d.expirationTime)
	elseif UnitAura then
		local name, icon, _, _, duration, expiration, _, _, _, spellID = UnitAura("player", i, "HELPFUL")
		if not name then return false end
		return true, name, spellID, duration, icon, expiration
	end
end


-- HARMFUL|PLAYER is what makes an aura "ours" here (sourceUnit reads secret). Name and icon are resolved from the spellID instead - a secret name throws in the Filters page's table.sort.
local function GetTargetDebuff(i)
	if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
		local d = C_UnitAuras.GetAuraDataByIndex("target", i, "HARMFUL|PLAYER")
		if not d then return false end
		local issecret = _G.issecretvalue
		local spellID, instanceID = d.spellId, d.auraInstanceID
		local duration, expiration = d.duration, d.expirationTime
		if issecret then
			if issecret(spellID)    then spellID    = nil end
			if issecret(instanceID) then instanceID = nil end
			if issecret(duration)   then duration   = nil end
			if issecret(expiration) then expiration = nil end
		end
		return true, spellID, duration, expiration, instanceID
	elseif UnitAura then
		local name, _, _, _, duration, expiration, _, _, _, spellID = UnitAura("target", i, "HARMFUL|PLAYER")
		if not name then return false end
		return true, spellID, duration, expiration
	end
	return false
end


-- Instant path: nil until the item is cached. addItem's ItemMixin fills it in async.
local function GetItemNameIcon(itemID)
	if not (C_Item and C_Item.GetItemInfo) then return nil, nil end
	local name = C_Item.GetItemInfo(itemID)
	local icon = C_Item.GetItemIconByID and C_Item.GetItemIconByID(itemID) or nil
	return name, icon
end


-- Hoisted to module scope so event handlers reuse one function reference rather
-- than allocate a closure per fire (SPELL_UPDATE_COOLDOWN fires 20-50 times/sec).
local function DeferredCooldownPoll()
	Engine._spellUpdatePending = nil
	if not Engine.testActive then
		Engine:ScanSpells()
	end
end


-- Collapse the cast's UNIT_SPELLCAST_SUCCEEDED + SPELL_UPDATE_COOLDOWN (and proc
-- bursts) into one ScanSpells. Each scan allocates a table per tracked spell, so
-- scan count is the dominant GC knob.
local SCAN_DEBOUNCE = 0.1
local function ScheduleDeferredScan()
	if Engine._spellUpdatePending then return end
	Engine._spellUpdatePending = true
	C_Timer.After(SCAN_DEBOUNCE, DeferredCooldownPoll)
end


-- UNIT_AURA fires in bursts in combat and each ScanBuffs allocates a table per aura, so
-- debounce it the same way (hoisted body + one pending flag) instead of scanning per fire.
local function DeferredBuffPoll()
	Engine._buffScanPending = nil
	if not Engine.testActive then Engine:ScanBuffs() end
end

local function ScheduleBuffScan()
	if Engine._buffScanPending then return end
	Engine._buffScanPending = true
	C_Timer.After(SCAN_DEBOUNCE, DeferredBuffPoll)
end


local function DeferredCustomAuraScan()
	Engine._customAuraScanPending = nil
	Engine:ScanCustomAuras()
end

local function ScheduleCustomAuraScan()
	if Engine._customAuraScanPending then return end
	Engine._customAuraScanPending = true
	C_Timer.After(SCAN_DEBOUNCE, DeferredCustomAuraScan)
end


-- The debounce also lets a kill settle: the target reads dead by the time the scan runs, so the dots it stripped clear silently instead of popping one "ready" each.
local function DeferredOffensiveScan()
	Engine._offensiveScanPending = nil
	if not Engine.testActive then Engine:ScanOffensives() end
end

local function ScheduleOffensiveScan()
	if Engine._offensiveScanPending then return end
	Engine._offensiveScanPending = true
	C_Timer.After(SCAN_DEBOUNCE, DeferredOffensiveScan)
end


-- Bags/equipment change far more often than the tracked-item set actually does, so
-- collapse a burst (looting, swapping) into one rescan + filter-list refresh.
local function DeferredItemRebuild()
	Engine._itemRebuildPending = nil
	if Engine.testActive then return end
	Engine:BuildTrackedItems()
	Engine:PollAllItems()
	if ns.Options_InvalidateFilterLists then ns.Options_InvalidateFilterLists() end
end

local function ScheduleItemRebuild()
	if Engine._itemRebuildPending then return end
	Engine._itemRebuildPending = true
	C_Timer.After(0.5, DeferredItemRebuild)
end


function Engine:CountEntries()
	local n = 0
	for _ in pairs(self.entries) do n = n + 1 end
	return n
end


function Engine:CountTracked()
	local n = 0
	for _ in pairs(self.trackedSpells) do n = n + 1 end
	return n
end


function Engine:GetActiveEntries()
	return self.entries
end


function Engine:LoadPersistedDurations()
	local addon = ns.CDM
	if not (addon and addon.db) then return end
	-- Start from the active profile alone: every learn is persisted the moment it happens, so
	-- nothing is lost, and another profile's knowns cannot skew BestDuration
	-- or mis-trigger the observed-duration purge below after a manual profile switch.
	wipe(self.knownDurations)
	wipe(self.observedDurations)
	wipe(self.auraDurations)
	wipe(self.auraObserved)
	addon.db.profile.knownDurations = addon.db.profile.knownDurations or {}

	for spellID, duration in pairs(addon.db.profile.knownDurations) do
		if type(spellID) == "number" and type(duration) == "number"
			and duration >= MIN_TRUSTED_DURATION then
			self.knownDurations[spellID] = duration
		elseif type(spellID) == "number" then
			-- Purge GCD-length garbage a pre-floor build persisted (e.g. Divine Shield stored as
			-- 1.5s): it made the icon undershoot and park at the ready edge. Dropping it self-heals
			-- the saved file so the spell re-learns cleanly or falls back to baseline.
			addon.db.profile.knownDurations[spellID] = nil
		end
	end

	addon.db.profile.observedDurations = addon.db.profile.observedDurations or {}
	for spellID, duration in pairs(addon.db.profile.observedDurations) do
		local known = type(spellID) == "number" and self.knownDurations[spellID]
		if type(spellID) == "number" and type(duration) == "number"
			and duration >= MIN_TRUSTED_DURATION
			-- A span several times the precise out-of-combat read is a spam artifact from
			-- before charge recasts re-anchored the entry (one entry lived across many casts).
			-- Keep observed only when it's plausibly a single real cooldown.
			and not (known and duration > known * 3) then
			self.observedDurations[spellID] = duration
		elseif type(spellID) == "number" then
			addon.db.profile.observedDurations[spellID] = nil
		end
	end

	-- No MIN_TRUSTED_DURATION floor: that guards against a GCD-length cooldown mis-read, and short debuffs are real.
	addon.db.profile.auraDurations = addon.db.profile.auraDurations or {}
	for spellID, duration in pairs(addon.db.profile.auraDurations) do
		if type(spellID) == "number" and type(duration) == "number" and duration > 0 then
			self.auraDurations[spellID] = duration
		elseif type(spellID) == "number" then
			addon.db.profile.auraDurations[spellID] = nil
		end
	end

	addon.db.profile.auraObserved = addon.db.profile.auraObserved or {}
	for spellID, duration in pairs(addon.db.profile.auraObserved) do
		if type(spellID) == "number" and type(duration) == "number" and duration > 0
			and not self.auraDurations[spellID] then
			self.auraObserved[spellID] = duration
		elseif type(spellID) == "number" then
			addon.db.profile.auraObserved[spellID] = nil
		end
	end

	wipe(self.auraRoll)
	addon.db.profile.auraRoll = addon.db.profile.auraRoll or {}
	for spellID, roll in pairs(addon.db.profile.auraRoll) do
		if type(spellID) == "number" and type(roll) == "number" and roll >= 0 then
			self.auraRoll[spellID] = roll
		elseif type(spellID) == "number" then
			addon.db.profile.auraRoll[spellID] = nil
		end
	end

	-- Retail only, once: every mapping in the old map was minted off an edge that could not prove
	-- ownership, so groupmates' debuffs rode in. It relearns from the first solo cast.
	if not ns.Compat.HAS_COMBAT_LOG and not addon.db.profile.castMapPurged then
		addon.db.profile.castMapPurged = true
		if type(addon.db.profile.castMap) == "table" and next(addon.db.profile.castMap) then
			wipe(addon.db.profile.castMap)
			-- Only for someone who actually had learning to lose, and deferred because this runs
			-- before the chat frame is up at login.
			C_Timer.After(10, function()
				if ns.CDM then
					ns.CDM:Print("Offensives: the learned dot list was reset this update, to clear other players' dots that had been picked up by mistake. Your own dots relearn as you cast them.")
				end
			end)
		end
	end

	wipe(self.castMap)
	addon.db.profile.castMap = addon.db.profile.castMap or {}
	for castID, map in pairs(addon.db.profile.castMap) do
		if type(castID) == "number" and type(map) == "table" then
			-- Migrate the old ordered-slot form to the { [debuffID] = true } set, and pass an already-set map through. A numeric value is an old slot's debuffID, a true value means the key already is one. Real debuff ids are large, so a slot idx never collides.
			local set, saved
			for k, v in pairs(map) do
				local debuffID
				if v == true then
					debuffID = (type(k) == "number") and k or nil
				elseif type(v) == "number" then
					debuffID = v
				end
				if debuffID then
					set = set or {}; set[debuffID] = true
					saved = saved or {}; saved[debuffID] = true
				end
			end
			self.castMap[castID] = set
			addon.db.profile.castMap[castID] = saved
		else
			addon.db.profile.castMap[castID] = nil
		end
	end

	wipe(self.offConfirmed)
	for _, set in pairs(self.castMap) do
		for debuffID in pairs(set) do self.offConfirmed[debuffID] = true end
	end

	-- The offensive catalog is discovered at runtime, so reseed it from the persisted lengths or Filters reads blank until each debuff lands again.
	if ns.Compat.HAS_COMBAT_LOG then
		for spellID in pairs(self.auraDurations) do self:TrackOffensive(spellID) end
		for spellID in pairs(self.auraObserved)  do self:TrackOffensive(spellID) end
	else
		-- Retail cannot read a re-read aura's source, so an unconfirmed length is a foreign dot a past target-swap reseed adopted - purge it so the leak self-heals. A dot that is really ours relearns on its next cast. An empty castMap drops everything here, by design.
		local p = addon.db.profile
		for spellID in pairs(self.auraDurations) do
			if self.offConfirmed[spellID] then
				self:TrackOffensive(spellID)
			else
				self.auraDurations[spellID] = nil
				p.auraDurations[spellID]    = nil
			end
		end
		for spellID in pairs(self.auraObserved) do
			if self.offConfirmed[spellID] then
				self:TrackOffensive(spellID)
			else
				self.auraObserved[spellID] = nil
				p.auraObserved[spellID]    = nil
			end
		end
		for spellID in pairs(self.auraRoll) do
			if not self.offConfirmed[spellID] then
				self.auraRoll[spellID] = nil
				p.auraRoll[spellID]    = nil
			end
		end
	end

	-- The fallbacks are retail-tuned, so Forever seeds from its own GetSpellBaseCooldown instead.
	if ns.Compat.IS_FOREVER then return end

	-- Fallbacks go in baselineDurations, not knownDurations: layering them into
	-- knownDurations makes LearnDuration's "already known" guard skip learning the
	-- real talent-adjusted duration.
	for spellID, duration in pairs(FALLBACK_DURATIONS) do
		if not self.baselineDurations[spellID] then
			self.baselineDurations[spellID] = duration
		end
	end
end


function Engine:SavePersistedDuration(spellID, duration)
	local addon = ns.CDM
	if not (addon and addon.db) then return end
	addon.db.profile.knownDurations = addon.db.profile.knownDurations or {}
	addon.db.profile.knownDurations[spellID] = duration
end


-- Classic spells and items report a plain full duration, so they learn directly - the retail spell
-- path cannot. No upper bound: a 30-minute Hearthstone is what the Ignore Threshold exists to hide.
function Engine:LearnPlainDuration(key, duration)
	if type(key) ~= "number" or type(duration) ~= "number" then return end
	if duration < MIN_TRUSTED_DURATION then return end
	if self.knownDurations[key] == duration then return end
	self.knownDurations[key] = duration
	self:SavePersistedDuration(key, duration)
end


local function BuildReadyCurve()
	if not (C_CurveUtil and C_CurveUtil.CreateCurve and Enum
		and Enum.LuaCurveType and Enum.LuaCurveType.Step) then
		return nil
	end
	local c = C_CurveUtil.CreateCurve()
	if not c then return nil end
	c:SetType(Enum.LuaCurveType.Step)
	c:AddPoint(0,     1)   -- remaining=0 -> ready
	c:AddPoint(0.001, 0)   -- remaining>0 -> on cooldown
	return c
end


local function BuildProgressCurve()
	if not (C_CurveUtil and C_CurveUtil.CreateCurve and Enum
		and Enum.LuaCurveType and Enum.LuaCurveType.Linear) then
		return nil
	end
	local c = C_CurveUtil.CreateCurve()
	if not c then return nil end
	c:SetType(Enum.LuaCurveType.Linear)
	c:AddPoint(0,            0)
	c:AddPoint(MAX_DURATION, 1)
	return c
end


function Engine:EnsureCurves()
	if self._curvesBuilt then return true end
	self.readyCurve    = BuildReadyCurve()
	self.progressCurve = BuildProgressCurve()
	if self.readyCurve and self.progressCurve then
		self._curvesBuilt = true
		return true
	end
	return false
end


-- GetSpellBaseCooldown is the untalented length in milliseconds. It ranks below a learned or hardcoded length and above the 30s default, and on Forever it also caps an observed span when the spell has no known.

-- Runs inside pcall so a comparison against a secret value (were the detector
-- ever unavailable) fails closed instead of erroring up the stack.
local function ReadBaseCooldownSeconds(spellID)
	local cdMS = GetSpellBaseCooldown(spellID)
	if cdMS == nil then return nil end
	local issecret = _G.issecretvalue
	if issecret and issecret(cdMS) then return nil end
	if type(cdMS) ~= "number" then return nil end
	-- Charge spells report 0 here, so their recharge is learned instead.
	if cdMS <= 1500 then return nil end
	return cdMS / 1000
end


function Engine:SeedBaselineDurations()
	if type(GetSpellBaseCooldown) ~= "function" then return end

	for spellID in pairs(self.trackedSpells) do
		-- Forever seeds every spell, since a profile switch reloads the known lengths without a rebuild and its late-span cap needs a length to fall back on.
		if (ns.Compat.IS_FOREVER or not self.knownDurations[spellID])
			and not self.baselineDurations[spellID] then
			local ok, secs = pcall(ReadBaseCooldownSeconds, spellID)
			if ok and secs then
				self.baselineDurations[spellID] = secs
			end
		end
	end
end


-- Blizzard's own Cooldown Manager drops HideByDefault rows. They are modifier passives (Undisputed
-- Ruling) that carry their parent ability's art, so ingesting one shows a bar wearing Judgment's
-- icon, named for the passive, timing the passive's internal proc cooldown.
local HIDE_BY_DEFAULT = (Enum and Enum.CooldownSetSpellFlags and Enum.CooldownSetSpellFlags.HideByDefault) or 2

local function IsHiddenRow(info)
	if type(info.flags) ~= "number" then return false end
	return bit.band(info.flags, HIDE_BY_DEFAULT) ~= 0
end

-- The viewer's overrideSpellID is not always the live replacement, so take it only when the game agrees.
local function ResolveEffectiveID(info)
	local overrideID = info.overrideSpellID
	if not overrideID or overrideID == 0 or overrideID == info.spellID then return info.spellID end
	if C_Spell and C_Spell.GetOverrideSpell then
		local ok, live = pcall(C_Spell.GetOverrideSpell, info.spellID)
		if ok and live ~= overrideID then return info.spellID end
	end
	return overrideID
end


-- Branch on the legacy TAB globals, as the player-book scan does. Retail still exposes a deprecated GetSpellBookItemName, so gating on that name alone sends retail down the legacy path with a "pet" bookType it no longer understands.
local function ReadPetBookItem(i)
	if type(_G.GetNumSpellTabs) == "function" and type(_G.GetSpellBookItemName) == "function" then
		local bookType = _G.BOOKTYPE_PET or "pet"
		local spellID = select(3, _G.GetSpellBookItemName(i, bookType))
		local passive = _G.IsPassiveSpell and _G.IsPassiveSpell(i, bookType)
		return PlainOrNil(spellID), passive
	end
	if C_SpellBook and C_SpellBook.GetSpellBookItemType
		and Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Pet then
		local bank = Enum.SpellBookSpellBank.Pet
		local _, _, spellID = C_SpellBook.GetSpellBookItemType(i, bank)
		-- Third return only. The pet book's actionID is a pet-action id (Attack, Follow, the stances), not a
		-- spell id, and those slots report no spellID at all - which is exactly what filters them out here.
		local passive = C_SpellBook.IsSpellBookItemPassive
			and C_SpellBook.IsSpellBookItemPassive(i, bank)
		return PlainOrNil(spellID), passive
	end
	return nil
end


local function PetBaseCooldown(spellID)
	if type(GetSpellBaseCooldown) ~= "function" then return nil end
	local ok, cdMS, gcdMS = pcall(GetSpellBaseCooldown, spellID)
	if not ok then return nil end
	local issecret = _G.issecretvalue
	if issecret and (issecret(cdMS) or issecret(gcdMS)) then return nil end
	if type(cdMS) ~= "number" then return nil end
	return cdMS, (type(gcdMS) == "number" and gcdMS or 0)
end


-- HasPetSpells returns the COUNT of pet spells despite its name, not a boolean.
local function PetSpellCount()
	local hasPetSpells = (C_SpellBook and C_SpellBook.HasPetSpells) or _G.HasPetSpells
	if type(hasPetSpells) ~= "function" then return nil end
	local ok, n = pcall(hasPetSpells)
	if not ok or type(n) ~= "number" then return nil end
	return n
end


function Engine:DropPetSpells()
	for id, tracked in pairs(self.trackedSpells) do
		if tracked.category == ns.CONST.PET_CATEGORY then
			self.trackedSpells[id] = nil
			self.entries[id] = nil
		end
	end
end


-- A dead or dismissed pet stops answering for its abilities, so every one of them leaves the scan
-- at once and the ready sweep reads that as the whole set coming off cooldown. A state test, not
-- an event: a dead pet keeps its GUID and can keep its spell count, so the UNIT_PET / PET_BAR_UPDATE
-- handler's guid-and-count compare misses the death entirely.
local function PetIsGone()
	return not UnitExists("pet") or UnitIsDead("pet")
end


-- A pet's filler attack (Bite, Claw, Smack) sits on a real 3s cooldown, so the player scan's
-- "cooldown longer than the GCD" gate would put a permanently cycling icon on the lane.
local MIN_PET_COOLDOWN_MS = 5000


-- The pet book is a flat 1..n index, not tab+offset like the player book, and IsPlayerSpell rejects every pet ability, so pet-book membership is the gate instead.
function Engine:AddTrackedPetSpells()
	local numPetSpells = PetSpellCount()
	if not numPetSpells or numPetSpells <= 0 then return end

	for i = 1, numPetSpells do
		local okItem, spellID, passive = pcall(ReadPetBookItem, i)
		if not okItem then spellID = nil end

		if spellID and not passive and not self.trackedSpells[spellID] then
			local cdMS, gcdMS = PetBaseCooldown(spellID)
			if cdMS and cdMS >= MIN_PET_COOLDOWN_MS and cdMS > gcdMS then
				local name, icon = GetSpellNameIcon(spellID)
				if name then
					self.trackedSpells[spellID] = {
						name     = name,
						icon     = icon,
						category = ns.CONST.PET_CATEGORY,
					}
				end
			end
		end
	end
end


-- A control spell's debuff shares its spellID with the spell (Frost Nova, Hammer of Justice) and the cooldown owns that key, so hand back whatever the aura scan claimed before the tracked set was built.
function Engine:DropOffensiveCollisions()
	for spellID in pairs(self.trackedOffensives) do
		if self.trackedSpells[spellID] then
			self.trackedOffensives[spellID] = nil
			local e = self.entries[spellID]
			if e and e._source == "offensive" then self.entries[spellID] = nil end
		end
	end
end


function Engine:BuildTrackedSpells()
	-- Forever's base cooldowns are secret in combat, and a throw after the wipe would leave nothing tracked.
	if ns.Compat.IS_FOREVER and InCombatLockdown() then
		self._rebuildAfterCombat = true
		return
	end

	wipe(self.trackedSpells)

	if not ns.Compat.HAS_BLIZZ_CDM then
		self:BuildTrackedSpellsClassic()
		self:DropOffensiveCollisions()
		if ns.Compat.IS_FOREVER then self:DropBuffMemoryCollisions() end
		self._trackedBuilt = true
		-- Forever runs the retail reader, which extrapolates a cooldown first seen in combat from this seed.
		if ns.Compat.IS_FOREVER then self:SeedBaselineDurations() end
		self:ResyncEntryDisplay()
		return
	end

	if not (C_CooldownViewer
		and C_CooldownViewer.GetCooldownViewerCategorySet
		and C_CooldownViewer.GetCooldownViewerCooldownInfo) then
		-- Still counts as built. Leaving the flag unset keeps the offensive scan dormant all session.
		self._trackedBuilt = true
		return
	end

	for category = 0, 3 do
		local ok, ids = pcall(C_CooldownViewer.GetCooldownViewerCategorySet, category)
		if ok and ids then
			for _, cooldownID in ipairs(ids) do
				local infoOk, info = pcall(C_CooldownViewer.GetCooldownViewerCooldownInfo, cooldownID)
				if infoOk and info and info.isKnown and not IsHiddenRow(info) then
					local effectiveID = ResolveEffectiveID(info)

					-- A spell can sit in several Cooldown Viewer categories. The ascending scan keeps the lowest as primary, and later duplicates still record their cooldownID.
					if effectiveID and not self.trackedSpells[effectiveID] then
						local name, icon = GetSpellNameIcon(effectiveID)
						self.trackedSpells[effectiveID] = {
							name       = name,
							icon       = icon,
							category   = info.category,
							-- Cached raw, a secret here would sit in the central table for the whole session.
							hasCharges = PlainOrNil(info.charges),
							cooldownID = cooldownID,
						}
					end
				end
			end
		end
	end

	self:AddTrackedPetSpells()

	self:DropOffensiveCollisions()
	self._trackedBuilt = true

	self:SeedBaselineDurations()
	self:ResyncEntryDisplay()
end


-- An entry copies its name and icon at birth, so a spell still on cooldown across a talent or spec
-- swap would keep the pre-swap label until it expires. Untracked now means it was dropped, so it goes.
function Engine:ResyncEntryDisplay()
	for id, e in pairs(self.entries) do
		if e._source == "isactive" or e._source == "classic" then
			local tracked = self.trackedSpells[id]
			if tracked then
				e.name      = tracked.name
				e.icon      = tracked.icon
				e.category  = tracked.category or e.category
				e.laneIndex = self:ResolveLaneIndex(id, e.category)
				e.barIndex  = self:ResolveBarIndex(id, e.category)
			else
				self.entries[id] = nil
			end
		end
	end
end


-- Classic has no C_CooldownViewer: scan the spellbook, keep spells whose base cooldown exceeds the GCD.
function Engine:BuildTrackedSpellsClassic()
	if type(GetSpellBaseCooldown) ~= "function" then return end

	self.gcdProbe = nil
	local seenNames = {}
	local function consider(spellID)
		if not spellID or self.trackedSpells[spellID] then return end
		-- The spellbook enumerates inactive-spec tabs too (a Blood DK sees Frost's Pillar of
		-- Frost). IsPlayerSpell keeps only what the active spec can actually cast.
		if IsPlayerSpell and not IsPlayerSpell(spellID) then return end
		local cdMS, gcdMS = GetSpellBaseCooldown(spellID)
		-- First known on-GCD, no-cooldown spell doubles as a GCD probe: its live cooldown
		-- reflects the GCD on pre-3.0 clients where spell 61304/Moonfire don't (per-class).
		if not self.gcdProbe and gcdMS and gcdMS > 0 and (not cdMS or cdMS <= gcdMS) then
			self.gcdProbe = spellID
		end
		if not cdMS or cdMS <= 0 or cdMS <= (gcdMS or 0) then return end
		local name, icon = GetSpellNameIcon(spellID)
		-- MoP ships per-spec spell variants under one name (Soul Reaper x3), so dedupe by name.
		if not name or seenNames[name] then return end
		seenNames[name] = spellID
		local cat = ns.CONST.CLASSIC_UTILITY_SPELLS[spellID] and 1 or 0
		self.trackedSpells[spellID] = { name = name, icon = icon, category = cat }
	end

	if GetNumSpellTabs and GetSpellTabInfo and GetSpellBookItemName then
		local bookType = BOOKTYPE_SPELL or "spell"
		for tab = 1, GetNumSpellTabs() do
			local offset, numSlots = select(3, GetSpellTabInfo(tab))
			if offset and numSlots then
				for j = offset + 1, offset + numSlots do
					consider((select(3, GetSpellBookItemName(j, bookType))))
				end
			end
		end
	elseif C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines and C_SpellBook.GetSpellBookItemType then
		local bank = (Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player) or 0
		for i = 1, C_SpellBook.GetNumSpellBookSkillLines() do
			local line = C_SpellBook.GetSpellBookSkillLineInfo(i)
			if line and line.itemIndexOffset and line.numSpellBookItems then
				for j = line.itemIndexOffset + 1, line.itemIndexOffset + line.numSpellBookItems do
					consider((select(2, C_SpellBook.GetSpellBookItemType(j, bank))))
				end
			end
		end
	end
	self._cooldownByName = seenNames

	self:AddTrackedPetSpells()
	self:ApplyBuffTracking()
end


-- Reconcile the opt-in buff trackers with the current profile - drop stale synthetic keys, add opted-in ones.
-- A profile switch never rebuilds the spellbook-derived tracked set, so this also runs from ApplyProfile. Classic only.
function Engine:ApplyBuffTracking()
	if ns.Compat.HAS_BLIZZ_CDM then return end
	local p = ns.CDM and ns.CDM.db and ns.CDM.db.profile
	local overrides = p and p.spellOverrides
	-- Removing the currently-iterated key is safe under pairs. Only the buff key is ever removed.
	for id, t in pairs(self.trackedSpells) do
		if t.buffSpellID then
			local ov = overrides and overrides[t.buffSpellID]
			local src = self.trackedSpells[t.buffSpellID]
			if not (ov and ov.trackBuff) or not (src and src.category ~= 2) then
				self.trackedSpells[id] = nil
				self.entries[id] = nil
			end
		end
	end
	if not overrides then return end
	for id, ov in pairs(overrides) do
		if ov.trackBuff then
			local src = self.trackedSpells[id]
			if src and src.category ~= 2 then
				local buffKey = ns.CONST.BUFF_ID_BASE + id
				if not self.trackedSpells[buffKey] then
					self.trackedSpells[buffKey] = {
						name        = src.name,
						icon        = src.icon,
						category    = 2,
						buffSpellID = id,
					}
				end
			end
		end
	end
end


-- Live toggle from the Filters checkbox - the caller wrote the override, this matches the tracked state to it.
function Engine:RefreshBuffTracking(spellID)
	if ns.Compat.HAS_BLIZZ_CDM then return end
	local p = ns.CDM and ns.CDM.db and ns.CDM.db.profile
	if not p then return end
	local buffKey = ns.CONST.BUFF_ID_BASE + spellID
	local ov = p.spellOverrides and p.spellOverrides[spellID]
	if ov and ov.trackBuff then
		local src = self.trackedSpells[spellID]
		if src and src.category ~= 2 and not self.trackedSpells[buffKey] then
			self.trackedSpells[buffKey] = {
				name        = src.name,
				icon        = src.icon,
				category    = 2,
				buffSpellID = spellID,
			}
		end
	else
		self.trackedSpells[buffKey] = nil
		self.entries[buffKey] = nil
		if p.spellOverrides then p.spellOverrides[buffKey] = nil end
	end
	if ns.Options_InvalidateFilterLists then ns.Options_InvalidateFilterLists() end
end


-- Classic cooldown numbers are readable in combat (no secret values): entries carry real
-- start/duration and no dObj, so RefreshBody feeds the widget via SetCooldown.
function Engine:ScanSpellsClassic()
	local getCD = ns.Compat and ns.Compat.GetSpellCooldown
	if not getCD then return end

	self._seenSpells = self._seenSpells or {}
	local seen = self._seenSpells
	wipe(seen)
	local now = GetTime()

	for spellID, tracked in pairs(self.trackedSpells) do
		local start, duration
		-- A category-2 key is a buff ScanBuffs owns. A higher rank's own cooldown must not write onto its entry.
		if tracked.category ~= 2 then start, duration = getCD(spellID) end
		-- A real cooldown, not the shared 1.5s GCD every spell reports while one is running.
		if start and duration and start > 0 and duration > 1.5 then
			seen[spellID] = true
			self:LearnPlainDuration(spellID, duration)
			local endTime = start + duration
			local e = self.entries[spellID]
			if not e then
				local cat = tracked.category or 0
				self.entries[spellID] = {
					spellID   = spellID,
					name      = tracked.name,
					icon      = tracked.icon,
					startTime = start,
					duration  = duration,
					endTime   = endTime,
					laneIndex = self:ResolveLaneIndex(spellID, cat),
					barIndex  = self:ResolveBarIndex(spellID, cat),
					category  = cat,
					_source   = "classic",
				}
			else
				e.startTime = start
				e.duration  = duration
				e.endTime   = endTime
			end
		end
	end

	-- A loading screen briefly reports cooldowns as inactive, which would pop the whole set ready at once.
	local blackout = self._loadingScreen or now < (self._readyBlackoutUntil or 0)
	if not blackout then
		self._readyEdges = self._readyEdges or {}
		local edges = self._readyEdges
		wipe(edges)
		for spellID, e in pairs(self.entries) do
			if e._source == "classic" and not seen[spellID] then
				edges[#edges + 1] = spellID
			end
		end
		-- No mass-vanish backstop here on purpose, unlike the retail sweep: Preparation, Readiness
		-- and Cold Snap end four or more cooldowns in one scan by design, and that is exactly when
		-- the pops matter most.
		local petGone = PetIsGone()
		for _, spellID in ipairs(edges) do
			local e = self.entries[spellID]
			local tracked = self.trackedSpells[spellID]
			if tracked and petGone and tracked.category == ns.CONST.PET_CATEGORY then tracked = nil end
			if tracked and ns.ReadyFrames_OnReadyTransition then
				ns.ReadyFrames_OnReadyTransition(spellID, e)
			end
			self.entries[spellID] = nil
		end
	end
end


function Engine:LoadBuffMemory()
	local char = ns.CDM and ns.CDM.db and ns.CDM.db.char
	if not (ns.Compat.IS_FOREVER and char) then return end
	local byName = type(char.buffByName) == "table" and char.buffByName or {}
	-- A malformed saved record would throw wherever it is read.
	for name, rec in pairs(byName) do
		if type(rec) ~= "table" or type(rec.key) ~= "number" or type(rec.duration) ~= "number" then byName[name] = nil end
		if type(rec) == "table" and type(rec.byPoints) ~= "table" then rec.byPoints = nil end
	end
	local seenWith = type(char.buffSeenWith) == "table" and char.buffSeenWith or {}
	for id, with in pairs(seenWith) do
		if type(id) ~= "number" or type(with) ~= "table" then seenWith[id] = nil end
	end
	char.buffByName, char.buffSeenWith = byName, seenWith
	self._buffByName, self._buffSeenWith = byName, seenWith
end


-- A buff remembered before its spell was tracked keeps that cooldown's id, and a cast mid-fight would then show the cooldown as a buff.
function Engine:DropBuffMemoryCollisions()
	local tracked = self.trackedSpells
	for name, rec in pairs(self._buffByName) do
		local owner = tracked[rec.key]
		if owner and owner.category ~= 2 then self._buffByName[name] = nil end
	end
	for id, with in pairs(self._buffSeenWith) do
		local owner = tracked[id]
		if owner and owner.category ~= 2 then
			self._buffSeenWith[id] = nil
		else
			for other in pairs(with) do
				local t = tracked[other]
				if t and t.category ~= 2 then with[other] = nil end
			end
		end
	end
end


-- [cast name] = when and with how many combo points on its target it was last cast in combat, matched to the aura that cast applied.
local finisherAt, finisherPoints = {}, {}

-- Keyed by name, since a cast and the buff it applies can carry different spell ids.
local function RememberBuff(name, key, buffSpellID, icon, duration, startedAt)
	local rec = Engine._buffByName[name]
	if not rec then
		rec = {}
		Engine._buffByName[name] = rec
	-- Every rank of an opted-in buff shares one key, so only the same rank read at a new length makes it variable.
	elseif rec.key == key and rec.buffSpellID == buffSpellID and math.abs(rec.duration - duration) > 0.5 then
		rec.variable = true
	end
	-- A new rank has its own length at each combo point count.
	if rec.key ~= key or rec.buffSpellID ~= buffSpellID then rec.byPoints = nil end
	rec.key, rec.buffSpellID, rec.icon, rec.duration = key, buffSpellID, icon, duration
	-- Slice and Dice lasts longer per combo point spent, so the aura that finisher applied gives that count's length.
	local castAt = finisherAt[name]
	if castAt and math.abs(startedAt - castAt) < 1 then
		rec.byPoints = rec.byPoints or {}
		rec.byPoints[finisherPoints[name]] = duration
	end
end

-- A buff whose length varies, or whose spell is cast with combo points, has no one fixed length for a cast to restart at or the exclusive drop to match on.
local function NoFixedLength(name)
	local rec = Engine._buffByName[name]
	return finisherAt[name] ~= nil or (rec ~= nil and (rec.variable or rec.byPoints ~= nil))
end


-- A higher rank's buff carries its own id, so the cooldown spell it rides is found by name.
local function RiddenSpell(name, buffID)
	local id = name and Engine._cooldownByName[name]
	local src = id and id ~= buffID and Engine.trackedSpells[id]
	return src and src.category ~= 2 and id or nil
end

-- A higher rank's buff ending is not its spell coming ready while that spell still cools down or its Buff column is ticked.
local function RankBuffEndsQuietly(e, key)
	local ridden = RiddenSpell(e.name, key)
	return ridden ~= nil and (Engine.entries[ridden] ~= nil or Engine.trackedSpells[ns.CONST.BUFF_ID_BASE + ridden] ~= nil)
end


local function CastName(spellID)
	local name = Engine._castNames[spellID]
	if not name then
		-- A secret name, or the "?" returned before spell data loads, is not cached so a later cast can read the real one.
		name = PlainOrNil((GetSpellNameIcon(spellID)))
		if not name or name == "?" then return nil end
		Engine._castNames[spellID] = name
	end
	return name
end


-- Classic buffs (Seals, Blessings) have no cooldown, so track them as auras timed by remaining duration. Category 2 is the Buffs filter/lane.
function Engine:ScanBuffs()
	-- Forever raises a Lua error on any aura read while auras are secret, so buff entries hold until they read again.
	if ns.Compat.IS_FOREVER and (InCombatLockdown() or not pcall(GetPlayerBuff, 1)) then return end
	self._seenBuffs = self._seenBuffs or {}
	local seen = self._seenBuffs
	wipe(seen)
	local now = GetTime()
	local discovered = false

	for i = 1, 40 do
		local present, name, spellID, duration, icon, expiration = GetPlayerBuff(i)
		if not present then break end
		if spellID and duration and duration > 0 and expiration and expiration > now
			and IsPlayerSpell and IsPlayerSpell(spellID) then
			local tracked = self.trackedSpells[spellID]
			local ownerID = spellID
			if not (tracked and tracked.category ~= 2) then
				local ridden = RiddenSpell(name, spellID)
				-- An opted-in higher rank's buff rides the tracked rank's key, so the choices made for that key apply to every rank.
				if ridden and self.trackedSpells[ns.CONST.BUFF_ID_BASE + ridden] then
					tracked, ownerID = self.trackedSpells[ridden], ridden
				end
			end
			if not tracked or tracked.category == 2 then
				if not tracked then
					self.trackedSpells[spellID] = { name = name, icon = icon, category = 2 }
					discovered = true
				end
				-- Before the tracked build a cooldown spell's own buff reads as a plain buff, and a record kept under its id would hide that cooldown.
				if ns.Compat.IS_FOREVER and name and self._trackedBuilt then RememberBuff(name, spellID, nil, icon, duration, expiration - duration) end
				if self:IsSpellVisible(spellID, 2) then
					seen[spellID] = true
					local e = self.entries[spellID]
					if not e then
						self.entries[spellID] = {
							spellID   = spellID,
							name      = name,
							icon      = icon,
							startTime = expiration - duration,
							duration  = duration,
							endTime   = expiration,
							laneIndex = self:ResolveLaneIndex(spellID, 2),
							barIndex  = self:ResolveBarIndex(spellID, 2),
							category  = 2,
							_source   = "buff",
						}
					elseif e._source == "buff" then
						e.startTime = expiration - duration
						e.duration  = duration
						e.endTime   = expiration
						e._inferred = nil
					end
				end
			else
				-- An opted-in buff rides a synthetic key so it and the cooldown coexist as two icons.
				local buffKey = ns.CONST.BUFF_ID_BASE + ownerID
				if ns.Compat.IS_FOREVER and name and self.trackedSpells[buffKey] then
					RememberBuff(name, buffKey, spellID, icon, duration, expiration - duration)
				end
				if self.trackedSpells[buffKey] and self:IsSpellVisible(buffKey, 2) then
					seen[buffKey] = true
					local e = self.entries[buffKey]
					if not e then
						self.entries[buffKey] = {
							spellID     = buffKey,
							buffSpellID = spellID,
							name        = name,
							icon        = icon,
							startTime   = expiration - duration,
							duration    = duration,
							endTime     = expiration,
							laneIndex   = self:ResolveLaneIndex(buffKey, 2),
							barIndex    = self:ResolveBarIndex(buffKey, 2),
							category    = 2,
							_source     = "buff",
						}
					elseif e._source == "buff" then
						e.startTime = expiration - duration
						e.duration  = duration
						e.endTime   = expiration
						e._inferred = nil
					end
				end
			end
		end
	end

	-- Buffs read in one pass run together, so a pair never seen together is an exclusive set like the seals.
	if ns.Compat.IS_FOREVER and self._trackedBuilt then
		for id in pairs(seen) do
			local with = self._buffSeenWith[id]
			if not with then
				with = {}
				self._buffSeenWith[id] = with
			end
			for other in pairs(seen) do
				if other ~= id then with[other] = true end
			end
		end
	end

	local blackout = self._loadingScreen or now < (self._readyBlackoutUntil or 0)
	if not blackout then
		self._buffEdges = self._buffEdges or {}
		local edges = self._buffEdges
		wipe(edges)
		for spellID, e in pairs(self.entries) do
			if e._source == "buff" and not seen[spellID] then
				edges[#edges + 1] = spellID
			end
		end
		-- Dying strips every buff in one pass, so more edges than this at once is a mass vanish that reconciles and pops nothing.
		local silent = #edges > 0 and (#edges > READY_MAX_POPS_PER_SCAN or UnitIsDeadOrGhost("player"))
		for _, spellID in ipairs(edges) do
			local e = self.entries[spellID]
			-- A buff riding a cooldown spell just wore off, which is not the spell coming ready, so it leaves quietly with no ready pop.
			if not silent and not e._inferred and not e.buffSpellID and not RankBuffEndsQuietly(e, spellID)
				and self:IsSpellVisible(spellID, 2)
				and ns.ReadyFrames_OnReadyTransition then
				ns.ReadyFrames_OnReadyTransition(spellID, e)
			end
			self.entries[spellID] = nil
		end
	end

	if discovered and ns.Options_InvalidateFilterLists then
		ns.Options_InvalidateFilterLists()
	end
end


-- UNIT_SPELLCAST_SUCCEEDED carries no target or combo points, so Forever reads them off SENT and matches the two by castGUID.
local sentGUID, sentTarget, sentPoints

-- Forever blocks aura reads in combat, so the timing here is an estimate ScanBuffs corrects once auras read again.
function Engine:RestartBuffFromCast(spellID, castGUID)
	if not InCombatLockdown() then return end
	local name = CastName(spellID)
	if not name then return end
	local points = castGUID and castGUID == sentGUID and sentPoints
	if points and points > 0 then
		finisherAt[name], finisherPoints[name] = GetTime(), points
	else
		points = nil
	end
	local rec = self._buffByName[name]
	if not rec then return end
	local key = rec.key
	-- SENT reads nil for a seal, your own name for a self-cast and the enemy for a finisher (probed), so only another name with no combo points means elsewhere.
	local me = PlainOrNil(UnitName("player"))
	local elsewhere = not points and me and sentTarget and sentTarget ~= "" and castGUID and castGUID == sentGUID and sentTarget ~= me
	local length = rec.duration
	-- A buff with no fixed length is restarted only at a learned count's length, so a cast at an unread count, or whose count was lost, restarts nothing.
	local timed = points or NoFixedLength(name)
	if timed then
		length = points and rec.byPoints and rec.byPoints[points]
		if type(length) ~= "number" then length = nil end
	end
	-- A cast aimed elsewhere may still reach you as a party-wide buff, so like an unknown recast length it must not pop the old timer.
	if not length or elsewhere then
		local e = self.entries[key]
		if e and e._source == "buff" then
			if elsewhere and not e._inferred then e._elsewhere = true end
			e._inferred = true
		end
		return
	end
	-- ScanBuffs mints a synthetic key only while its opt-in stands, so a cast must not revive one the user has since unticked.
	if rec.buffSpellID and not self.trackedSpells[key] then return end
	if not self:IsSpellVisible(key, 2) then return end
	local now = GetTime()
	local e = self.entries[key]
	if not e then
		self.entries[key] = {
			spellID     = key,
			buffSpellID = rec.buffSpellID,
			name        = name,
			icon        = rec.icon,
			startTime   = now,
			duration    = length,
			endTime     = now + length,
			laneIndex   = self:ResolveLaneIndex(key, 2),
			barIndex    = self:ResolveBarIndex(key, 2),
			category    = 2,
			_source     = "buff",
			-- A cast proves the buff started, not that it landed on you, so an inferred entry never pops a ready box.
			_inferred   = true,
		}
	elseif e._source == "buff" then
		-- A recast of a buff already read on you keeps its confirmed standing, or regains what a cast aimed elsewhere took, so it still pops.
		e.startTime = now
		e.duration  = length
		e.endTime   = now + length
		if e._elsewhere then e._elsewhere, e._inferred = nil, nil end
	end

	if timed then return end
	-- Absence proves nothing until this buff has been read beside another one.
	local with = self._buffSeenWith[key]
	if not (with and next(with)) then return end
	for id, other in pairs(self.entries) do
		-- Exclusive buffs share a length (seals 30s, blessings 5m), which keeps a raid buff gained since the last read out of the drop.
		if id ~= key and other._source == "buff" and self._buffSeenWith[id] and not with[id]
			and not NoFixedLength(other.name)
			and math.abs((other.duration or 0) - rec.duration) <= 0.5 then
			self.entries[id] = nil
		end
	end
end


-- Classic only ([destGUID] = { [spellID] = { start, duration } }). A hostile unit's GUID is secret on retail, and a secret table key throws.
local debuffs = {}
local playerGUID

-- A refresh rolls the unspent remainder into the new application, capped at 30% of base. No aura API reads this in combat, so it is modeled.
local PANDEMIC_FRACTION = 0.3

-- Pandemic arrived in Mists. On Era and TBC a refresh drops the unspent remainder, so rolling it in there invents time the debuff does not have.
local REFRESH_ROLLS_OVER = ns.Compat.IS_MOP or ns.Compat.IS_RETAIL


-- Silent by design: a dot gone because the target changed or died was not used up, so popping it "ready" would be a lie.
function Engine:ClearOffensiveEntries()
	for spellID, e in pairs(self.entries) do
		if e._source == "offensive" then self.entries[spellID] = nil end
	end
	wipe(self._offPending)
	wipe(self._offPendingStart)
end


-- Name and icon are re-resolved while still missing: spell data can be uncached on first sighting, and this table is never rebuilt.
function Engine:TrackOffensive(spellID)
	local tracked = self.trackedOffensives[spellID]
	if tracked and tracked.name and tracked.name ~= "?" then return tracked end

	local name, icon = GetSpellNameIcon(spellID)
	local isNew = not tracked
	if isNew then
		tracked = { category = ns.CONST.OFFENSIVE_CATEGORY }
		self.trackedOffensives[spellID] = tracked
	end
	tracked.name = name
	tracked.icon = icon
	if isNew and ns.Options_InvalidateFilterLists then
		ns.Options_InvalidateFilterLists()
	end
	return tracked
end


function Engine:SyncOffensiveEntry(spellID, rec)
	-- Gated here and not at the combat-log handler, so its records stay current through the demo and StopTestMode rebuilds the right dots.
	if self.testActive then return end
	local cat = ns.CONST.OFFENSIVE_CATEGORY
	local e = self.entries[spellID]
	if e and e._source ~= "offensive" then return end   -- a cooldown owns this key outright
	if self:IsOffensiveForgotten(spellID) then
		if e then self.entries[spellID] = nil end
		return
	end

	if not (rec and rec.start and rec.duration and rec.duration > 0)
		or not self:IsSpellVisible(spellID, cat) then
		if e then self.entries[spellID] = nil end
		return
	end

	local tracked = self:TrackOffensive(spellID)
	if not e then
		e = {}
		self.entries[spellID] = e
	end
	e.spellID   = spellID
	e.name      = tracked.name
	e.icon      = tracked.icon
	e.startTime = rec.start
	e.duration  = rec.duration
	e.endTime   = rec.start + rec.duration
	e.laneIndex = self:ResolveLaneIndex(spellID, cat)
	e.barIndex  = self:ResolveBarIndex(spellID, cat)
	e.category  = cat
	e._source   = "offensive"
end


function Engine:RebuildOffensiveEntries()
	if not ns.Compat.HAS_COMBAT_LOG then
		return self:ReseedTargetAuras()
	end

	self:SyncCombatLog()
	self:ClearOffensiveEntries()
	if not self._trackedBuilt or self.testActive then return end
	if not self:IsCategoryEnabled(ns.CONST.OFFENSIVE_CATEGORY) then return end
	if not UnitExists("target") or UnitIsDead("target") then return end

	local byGUID = debuffs[UnitGUID("target")]
	if not byGUID then return end
	local now = GetTime()
	for spellID, rec in pairs(byGUID) do
		-- Rebuilding a record past its end recreates an entry the sweep pops ready a second time. The record itself stays - its removal edge, however late it lands, is the only thing that can teach a non-enumerable dot its true length.
		if rec.start and rec.duration and rec.start + rec.duration > now then
			self:SyncOffensiveEntry(spellID, rec)
		end
	end
end


-- Records the dropped dot's start so FlushOffensivePops can tell a real expiry from a recast that
-- landed in the same window. The expiry sweep runs several times a second, so a spellID already
-- queued this cycle must not be pushed twice.
function Engine:QueueOffensivePop(spellID)
	if self._offPendingStart[spellID] ~= nil then return end
	local pending = self._offPending
	pending[#pending + 1] = spellID
	local e = self.entries[spellID]
	self._offPendingStart[spellID] = (e and e.startTime) or false
end


-- Batched on purpose: dots have staggered lengths, so several dropping at once is the target being stripped (an evade, an immunity, a dispel), not each one expiring.
function Engine:FlushOffensivePops()
	local pending = self._offPending
	local n = #pending
	if n == 0 then return end

	local starts = self._offPendingStart
	local massVanish = n > READY_MAX_POPS_PER_SCAN
	local blackout = self._loadingScreen or GetTime() < (self._readyBlackoutUntil or 0)
	for i = 1, n do
		local spellID = pending[i]
		local e = self.entries[spellID]
		-- A recast between the drop and this flush re-anchors the entry to a fresh start, so the dot is live, not ready. Neither pop it nor delete it.
		if e and e._source == "offensive" and e.startTime == starts[spellID] then
			if not massVanish and not blackout and ns.ReadyFrames_OnReadyTransition then
				ns.ReadyFrames_OnReadyTransition(spellID, e)
			end
			self.entries[spellID] = nil
			-- Never leave a live-looking auraRec behind, or the forward-only re-anchor guard suppresses a re-render of this dot on its next cast (empty on Classic, which does not use auraRec).
			self.auraRec[spellID]    = nil
			self._reanchorAt[spellID] = nil
		end
	end
	wipe(pending)
	wipe(starts)
end


-- Retail 12.0 forbids addons the combat log and secrets a target aura's spellId in combat, so a debuff is identified by the cast that applied it - UNIT_SPELLCAST_SUCCEEDED stays plain. Aura reads are a bonus layer that 12.1 turns into Lua errors, so every one is guarded.

local CAST_BIND_WINDOW = 2.0   -- a debuff lands within a couple of frames of the cast that applied it

-- A cast is re-applied far more often than its dot genuinely refreshes (Divine Toll re-casts Judgment, procs fire it again), so only re-anchor a live dot at most once a second, and never to an end sooner than it already has - or it re-stamps to now every frame and freezes at the lane start.
local REANCHOR_DEBOUNCE = 1.0
local REANCHOR_EPS = 0.1

-- An offensive entry lingers on the lane past its extrapolated end (nothing time-prunes it), so a sweep pops it ready once now passes endTime. The tolerance absorbs the gap between the cast-anchored estimate and the server's real expiry.
local EXPIRY_EPS = 0.3

-- The same ability can fire under several cast spellIDs (an override, rank, or empowered variant - Divine Hammer 198137 vs 1236942), so a variant CDM never learned under would miss the map. Key on the base spell, mirroring the cooldown pipeline's GetBaseSpell use.
local function NormalizeOffensiveCast(id)
	if not (id and C_Spell and C_Spell.GetBaseSpell) then return id end
	local ok, base = pcall(C_Spell.GetBaseSpell, id)
	base = ok and PlainOrNil(base) or nil
	return (base and base ~= 0) and base or id
end


-- Out of combat, the only window a mint can happen in, sourceUnit reads plain "player".
-- isFromPlayerOrPlayerPet is NOT a fallback - it reads plain in combat and still returns true for a
-- groupmate's dot, which is exactly how Agony got minted under Divine Hammer.
local function AuraIsOurs(a)
	if type(a) ~= "table" then return false end
	local src = PlainOrNil(a.sourceUnit)
	if type(src) ~= "string" then return false end
	return UnitIsUnit(src, "player") == true or UnitIsUnit(src, "pet") == true
end


function Engine:ClearTargetAuras()
	-- A pend discarded here never reaches the out-of-combat resolve, so learning silently never happens. Worth seeing in the trace before blaming the mint gate.
	if self._offTraceUntil and GetTime() < self._offTraceUntil and ns.CDM and next(self.auraPending) then
		local n = 0
		for _ in pairs(self.auraPending) do n = n + 1 end
		ns.CDM:Print(string.format("[offtrace] CLEAR dropped %d pending instance(s)", n))
	end
	wipe(self.auraPending)
	wipe(self.auraRec)
	wipe(self._reanchorAt)
	wipe(self._liveInsts)
	self:ClearOffensiveEntries()
end


-- force is set only by /cm offlearn, where the user declared the cast, so a stale mapping is moved off its old owner rather than rejected.
function Engine:LearnCastDebuff(castID, spellID, force)
	if not (castID and spellID) then return end
	if self:IsOffensiveForgotten(spellID) then return end
	-- Already mapped under another cast: rejecting a re-learn is what keeps the map clean (a cast merely current in a readable window would otherwise claim a dot it never applied). offlearn overrides this by first moving the id off its stale owner.
	local owner = self:FindMappedOwner(spellID)
	if owner and owner ~= castID then
		if not force then return end
		self.castMap[owner][spellID] = nil
		if not next(self.castMap[owner]) then self.castMap[owner] = nil end
		local a0 = ns.CDM
		if a0 and a0.db and a0.db.profile.castMap and a0.db.profile.castMap[owner] then
			a0.db.profile.castMap[owner][spellID] = nil
			if not next(a0.db.profile.castMap[owner]) then a0.db.profile.castMap[owner] = nil end
		end
	end

	local map = self.castMap[castID]
	if not map then
		map = {}
		self.castMap[castID] = map
	end
	map[spellID] = true
	self.offConfirmed[spellID] = true

	local addon = ns.CDM
	if addon and addon.db then
		addon.db.profile.castMap = addon.db.profile.castMap or {}
		local saved = addon.db.profile.castMap[castID]
		if not saved then
			saved = {}
			addon.db.profile.castMap[castID] = saved
		end
		saved[spellID] = true
	end
end


-- Called only out of combat now (resolve, reseed), where the aura reads plain. In-combat rendering is cast-driven and never touches an aura.
function Engine:BindAura(inst, spellID, aura, now)
	-- HARMFUL|PLAYER does not actually mean "cast by me", so a dot binds only on positive proof. Testing for "not false" fails open, because a secret reads truthy and every foreign dot on a shared target sails through it.
	if not aura or PlainOrNil(aura.isHarmful) == false or not AuraIsOurs(aura) then
		if self._offTraceUntil and now < self._offTraceUntil and ns.CDM then
			ns.CDM:Print(string.format("[offtrace] REJECT-foreign %s(%s)",
				tostring(GetSpellNameIcon(spellID)), tostring(spellID)))
		end
		return
	end

	-- Second gate on top of the source check: an id renders only once one of our own casts has claimed it (offConfirmed, set in LearnCastDebuff), so a dot we can read but never applied stays off the lane.
	if not self.offConfirmed[spellID] then
		if self._offTraceUntil and now < self._offTraceUntil and ns.CDM then
			ns.CDM:Print(string.format("[offtrace] REJECT-unconfirmed %s(%s)",
				tostring(GetSpellNameIcon(spellID)), tostring(spellID)))
		end
		return
	end

	-- A control spell's debuff carries the spell's own id (Hammer of Justice 853, Frost Nova 122), and offensives are exempt from the cooldown prune, so the hijacked icon would stick on the lane.
	if self.trackedSpells[spellID] then return end
	if not self:IsSpellVisible(spellID, ns.CONST.OFFENSIVE_CATEGORY) then return end
	if self:IsOffensiveForgotten(spellID) then return end

	self:TrackOffensive(spellID)

	if self._offTraceUntil and now < self._offTraceUntil and ns.CDM then
		ns.CDM:Print(string.format("[offtrace] BIND %s(%s) inst=%s",
			tostring(GetSpellNameIcon(spellID)), tostring(spellID), tostring(inst)))
	end

	local duration   = aura and PlainOrNil(aura.duration)
	local expiration = aura and PlainOrNil(aura.expirationTime)
	if duration and duration > 0 then self:StoreAuraDuration(spellID, duration) end

	local rec = self.auraRec[spellID]
	if not rec then
		rec = {}
		self.auraRec[spellID] = rec
	end

	-- Clamp the start at now: a pandemic roll-over in the future drives remaining/duration above 1 and pins the icon at the lane start.
	if duration and duration > 0 and expiration then
		local startTime = expiration - duration
		if startTime > now then startTime = now end
		rec.start    = startTime
		rec.duration = expiration - startTime
	else
		rec.start    = now
		rec.duration = self:BestAuraDuration(spellID)
	end
	self._reanchorAt[spellID] = now

	-- Learn the pandemic extension: anything the dot's real length runs past base is the refresh roll, so a later recast reaches the right end. Measured not guessed (a made-up rollover once overstated Judgment by 4.5s), converge-up and capped, under a second is latency.
	local base = self:BestAuraDuration(spellID)
	if base and rec.duration then
		local roll = rec.duration - base
		if roll >= 1 and roll <= base * PANDEMIC_FRACTION + 0.5 then
			local cur = self.auraRoll[spellID]
			if not cur or roll > cur + 0.25 then
				self.auraRoll[spellID] = roll
				local a2 = ns.CDM
				if a2 and a2.db then
					a2.db.profile.auraRoll = a2.db.profile.auraRoll or {}
					a2.db.profile.auraRoll[spellID] = roll
				end
			end
		end
	end

	self:SyncOffensiveEntry(spellID, rec)
end


-- A removed edge carries no identity (spellId is secret), so it only maintains the live-instance count. Emptying the count means every dot of ours went at once, and OnAllOffensiveInstancesGone decides pop-vs-silent by each entry's own end. forceSilent (a target death) forces silence.
function Engine:DropAuraInstance(inst, forceSilent)
	self.auraPending[inst] = nil
	local wasLive = self._liveInsts[inst]
	self._liveInsts[inst] = nil

	if self._offTraceUntil and GetTime() < self._offTraceUntil and ns.CDM then
		ns.CDM:Print(string.format("[offtrace] DROP inst=%s wasLive=%s", tostring(inst), tostring(wasLive)))
	end

	if not wasLive then return end
	if next(self._liveInsts) == nil then self:OnAllOffensiveInstancesGone(forceSilent) end
end


-- Zero live instances, but identity is secret so we cannot tell how each ended. Decide per entry by its addon-computed endTime: at or past its end pops ready, still short of it is a cut-short (dispel/evade) and drops silently, a just-cast one is kept. A death forces silence. Never ClearOffensiveEntries here - it wipes the pop queue.
function Engine:OnAllOffensiveInstancesGone(forceSilent)
	local now = GetTime()
	for spellID, e in pairs(self.entries) do
		if e._source == "offensive" then
			-- Keep a just-cast-rendered entry: its server aura has not registered in the instance list yet, so its absence here is timing, not a strip.
			local young = e.startTime and (now - e.startTime) < CAST_BIND_WINDOW
			if forceSilent then
				self.entries[spellID]    = nil
				self.auraRec[spellID]    = nil
				self._reanchorAt[spellID] = nil
			elseif not young then
				if e.endTime and now >= e.endTime - EXPIRY_EPS then
					self:QueueOffensivePop(spellID)   -- leave the entry live, FlushOffensivePops pops and deletes it
				else
					self.entries[spellID]    = nil
					self.auraRec[spellID]    = nil
					self._reanchorAt[spellID] = nil
				end
			end
		end
	end
end


-- In combat a debuff's spellId is secret, so nothing is rendered here: rendering is cast-driven (OnCastForAuras). The added edge only maintains the live-instance count and pends the instance so an out-of-combat read can attribute it to the cast that applied it.
function Engine:BindAddedAuras(added, now)
	local batch = self._auraBatch or {}
	self._auraBatch = batch
	wipe(batch)

	-- Deliberately loose: in combat these prove nothing (they let a groupmate's dots through), and tightening it here would only pend less without pending right. It is a candidate filter - ownership is proven on the out-of-combat re-read in ResolvePendingAuras. A flag that reads secret still fails closed, because an aura we cannot classify must not reach the mint.
	for i = 1, #added do
		local a = PlainOrNil(added[i])
		local harmful, ours
		if type(a) == "table" then
			harmful, ours = PlainOrNil(a.isHarmful), PlainOrNil(a.isFromPlayerOrPlayerPet)
		end
		if harmful and ours then
			batch[#batch + 1] = a
		elseif self._offTraceUntil and now < self._offTraceUntil and ns.CDM then
			ns.CDM:Print(string.format("[offtrace] SKIP-added harmful=%s fromPlayer=%s",
				tostring(harmful), tostring(ours)))
		end
	end
	local n = #batch
	if n == 0 then return end

	local castID = self._castID
	if castID and (now - (self._castAt or 0)) > CAST_BIND_WINDOW then castID = nil end
	-- Auto-learn only under a cast that was isolated (no other cast within the bind window) and applied one debuff this batch, which excludes the rotation flood that overwrites _castID. Multi-debuff casts learn through /cm offlearn.
	local solo = castID and self._castSolo and (n == 1) or nil

	for i = 1, n do
		local a = batch[i]
		local inst = PlainOrNil(a.auraInstanceID)
		if not inst then return end   -- 12.1: no plain handle, so the cast-driven core carries it alone
		self._liveInsts[inst] = true

		if castID then
			local p = self.auraPending[inst]
			if not p then p = {}; self.auraPending[inst] = p end
			p.cast, p.solo = castID, solo
			if self._offTraceUntil and now < self._offTraceUntil and ns.CDM then
				ns.CDM:Print(string.format("[offtrace] PEND inst=%s cast=%s solo=%s",
					tostring(inst), tostring(GetSpellNameIcon(castID)), tostring(solo)))
			end
		end
	end
end


-- Out of combat is the only window where a pended instance reads its real spellId. An already-known id just re-renders. A genuinely new id is minted into its cast's set only from a clean solo single-debuff window, else its length is banked and identity waits for a clean window or /cm offlearn.
function Engine:ResolvePendingAuras()
	if not next(self.auraPending) then return end
	if not (C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID) then return end
	if not UnitExists("target") then return end

	local now = GetTime()
	for inst, p in pairs(self.auraPending) do
		local ok, a = pcall(C_UnitAuras.GetAuraDataByAuraInstanceID, "target", inst)
		if ok and type(a) == "table" then
			local spellID = PlainOrNil(a.spellId)
			-- In combat the id stays secret and this loop runs at 1 Hz, so the waiting pass prints once per instance instead of burying the CAST and PEND lines the trace exists to show.
			if self._offTraceUntil and now < self._offTraceUntil and ns.CDM
				and (spellID or not p.tracedWait) then
				p.tracedWait = not spellID
				ns.CDM:Print(string.format("[offtrace] RESOLVE inst=%s id=%s src=%s fromPlayer=%s cast=%s solo=%s",
					tostring(inst), spellID and tostring(spellID) or "|cffff5555SECRET|r",
					tostring(PlainOrNil(a.sourceUnit) or "|cffff5555SECRET/nil|r"),
					tostring(PlainOrNil(a.isFromPlayerOrPlayerPet) == nil
						and "|cffff5555SECRET/nil|r" or PlainOrNil(a.isFromPlayerOrPlayerPet)),
					tostring(p.cast), tostring(p.solo)))
			end
			if spellID then
				-- A cast that applies no debuff of its own is always solo, so any dot landing near it
				-- looks like its own - that is how Divine Hammer came to own a groupmate's Agony.
				if not AuraIsOurs(a) then
					if self._offTraceUntil and now < self._offTraceUntil and ns.CDM then
						ns.CDM:Print(string.format("[offtrace] REJECT-foreign %s(%s)",
							tostring(GetSpellNameIcon(spellID)), tostring(spellID)))
					end
				elseif self.offConfirmed[spellID] then
					self:BindAura(inst, spellID, a, now)
				elseif p.solo then
					self:LearnCastDebuff(p.cast, spellID)
					self:BindAura(inst, spellID, a, now)
				else
					local dur = PlainOrNil(a.duration)
					if dur and dur > 0 and not self.trackedSpells[spellID] then
						self:StoreAuraDuration(spellID, dur)
					end
				end
				self.auraPending[inst] = nil
			end
		end
	end
end


-- The live instance list stays plain in combat on 12.0, so a missed removal edge cannot strand the count. Edge-triggered: only a non-empty-to-empty transition clears, so the ~1 Hz sweep landing in the gap between a cast-driven render and its aura registering cannot wipe a just-rendered dot. On 12.1 the list returns a secret vector, which proves nothing and is dropped.
function Engine:ReconcileTargetAuras()
	if not (C_UnitAuras and C_UnitAuras.GetUnitAuraInstanceIDs) then return end
	if not (next(self.auraRec) or next(self.auraPending) or next(self._liveInsts)) then return end

	local ok, list = pcall(C_UnitAuras.GetUnitAuraInstanceIDs, "target", "HARMFUL|PLAYER")
	if not ok or PlainOrNil(list) == nil or type(list) ~= "table" then return end

	local hadLive = next(self._liveInsts) ~= nil
	wipe(self._liveInsts)
	for i = 1, #list do
		local inst = PlainOrNil(list[i])
		if inst then self._liveInsts[inst] = true end
	end

	for inst in pairs(self.auraPending) do
		if not self._liveInsts[inst] then self.auraPending[inst] = nil end
	end

	if hadLive and next(self._liveInsts) == nil then self:OnAllOffensiveInstancesGone(false) end
end


function Engine:HandleTargetAuras(updateInfo)
	if self.testActive or not self._trackedBuilt then return end
	if not self:IsCategoryEnabled(ns.CONST.OFFENSIVE_CATEGORY) then
		if next(self.auraRec) or next(self.auraPending) or next(self._liveInsts) then self:ClearTargetAuras() end
		return
	end
	if not UnitExists("target") or UnitIsDead("target") then
		self:ClearTargetAuras()
		return
	end

	-- The payload reads secret on a hostile target in combat, and a boolean test on a secret boolean throws (isFullUpdate does). Unreadable is not a full refresh though: reseeding clears the cast-driven dots it cannot re-adopt while spellId is secret, so the ~1 Hz reconcile carries liveness instead.
	local iss = _G.issecretvalue
	if iss and iss(updateInfo) then return end

	if not updateInfo or PlainOrNil(updateInfo.isFullUpdate) then
		self:ReseedTargetAuras()
		return
	end

	local now = GetTime()
	local added = PlainOrNil(updateInfo.addedAuras)
	if type(added) == "table" then
		self:BindAddedAuras(added, now)
	elseif iss and iss(updateInfo.addedAuras)
		and self._offTraceUntil and now < self._offTraceUntil and ns.CDM then
		ns.CDM:Print("[offtrace] SKIP-stream addedAuras is secret - nothing can be pended this update")
	end

	local removed = PlainOrNil(updateInfo.removedAuraInstanceIDs)
	if type(removed) == "table" then
		local killed = UnitIsDead("target")
		for i = 1, #removed do
			local inst = PlainOrNil(removed[i])
			if inst then self:DropAuraInstance(inst, killed) end
		end
	end

	-- updatedAuraInstanceIDs is deliberately ignored: it fires on every stack tick, so re-anchoring on it resets a stacking dot to full every couple of seconds.
end


-- A debuff already mapped under some cast must not be re-learned under whatever cast happens to be current in a readable window - that is exactly how the map got polluted. Hand back the cast that already owns it. castMap is a set, so a direct key lookup finds the owner.
function Engine:FindMappedOwner(spellID)
	for cast, map in pairs(self.castMap) do
		if map[spellID] then return cast end
	end
end


-- Our own recast is the only re-anchor signal a refresh gives (it reuses the instance, so no added edge fires), and it is also what RENDERS a cast's dots: every debuff in the cast's set gets an entry, so co-applied dots (Judgment of Justice + Judgment) both show with the cast's timing and no per-instance identity is needed.
function Engine:OnCastForAuras(spellID, now)
	spellID = NormalizeOffensiveCast(spellID)

	-- A different cast within the bind window means this one is not isolated, so a debuff arriving now cannot be safely attributed to it (the rotation-flood case) - only a solo cast auto-teaches a mapping.
	local prev, prevAt = self._castID, self._castAt
	self._castSolo = not (prev and prev ~= spellID and (now - (prevAt or 0)) <= CAST_BIND_WINDOW)
	self._castID, self._castAt = spellID, now

	if self._offTraceUntil and now < self._offTraceUntil and ns.CDM then
		ns.CDM:Print(string.format("[offtrace] CAST %s(%s) hasMap=%s solo=%s",
			tostring(GetSpellNameIcon(spellID)), tostring(spellID),
			tostring(self.castMap[spellID] ~= nil), tostring(self._castSolo)))
	end

	local set = self.castMap[spellID]
	if not set then return end

	-- Debounced (at most once a second) and forward-only (never to an end sooner than it already has) so a burst of proc/Divine-Toll recasts cannot re-stamp a live dot to now every frame and freeze it at the lane start.
	for id in pairs(set) do
		if not self.trackedSpells[id]
			and self:IsSpellVisible(id, ns.CONST.OFFENSIVE_CATEGORY)
			and not self:IsOffensiveForgotten(id) then
			local base = self:BestAuraDuration(id)
			if base then
				local rec = self.auraRec[id]
				if not (rec and rec.start) then
					rec = rec or {}
					self.auraRec[id] = rec
					rec.start, rec.duration = now, base
					self._reanchorAt[id] = now
					self:SyncOffensiveEntry(id, rec)
					if self._offTraceUntil and now < self._offTraceUntil and ns.CDM then
						ns.CDM:Print(string.format("[offtrace] RENDER %s(%s) by cast %s",
							tostring(GetSpellNameIcon(id)), tostring(id), tostring(spellID)))
					end
				elseif (now - (self._reanchorAt[id] or 0)) >= REANCHOR_DEBOUNCE then
					local oldEnd = rec.start + (rec.duration or 0)
					local remaining = oldEnd - now
					if remaining < 0 then remaining = 0 end
					local roll = self.auraRoll[id] or 0
					if roll > remaining then roll = remaining end
					local newDur = base + roll
					if now + newDur > oldEnd + REANCHOR_EPS then
						rec.start, rec.duration = now, newDur
						self._reanchorAt[id] = now
						self:SyncOffensiveEntry(id, rec)
						if self._offTraceUntil and now < self._offTraceUntil and ns.CDM then
							ns.CDM:Print(string.format("[offtrace] REANCHOR %s(%s) by cast %s",
								tostring(GetSpellNameIcon(id)), tostring(id), tostring(spellID)))
						end
					end
				end
			end
		end
	end
end


-- A target swap or full refresh: rebuild liveness from the full instance list. Rendering is cast-driven, so nothing is drawn until we next cast - EXCEPT out of combat, where the aura reads plain and a dot we can positively claim can be rehydrated straight onto the lane on a tab-back.
function Engine:ReseedTargetAuras()
	self:ClearTargetAuras()
	if self.testActive or not self._trackedBuilt then return end
	if not self:IsCategoryEnabled(ns.CONST.OFFENSIVE_CATEGORY) then return end
	if not UnitExists("target") or UnitIsDead("target") then return end
	if not (C_UnitAuras and C_UnitAuras.GetUnitAuraInstanceIDs
		and C_UnitAuras.GetAuraDataByAuraInstanceID) then return end

	local ok, list = pcall(C_UnitAuras.GetUnitAuraInstanceIDs, "target", "HARMFUL|PLAYER")
	if not ok or PlainOrNil(list) == nil or type(list) ~= "table" then return end

	local now = GetTime()
	for i = 1, #list do
		local inst = PlainOrNil(list[i])
		if inst then
			self._liveInsts[inst] = true
			-- Adopt on reseed only a dot that is both cast-confirmed and provably ours. offConfirmed alone means "a spell we have ever cast", so a second player's identical dot would ride in on a swap. In combat spellId is secret, so PlainOrNil skips it and nothing is adopted.
			local ok2, a = pcall(C_UnitAuras.GetAuraDataByAuraInstanceID, "target", inst)
			if ok2 and type(a) == "table" then
				local spellID = PlainOrNil(a.spellId)
				if spellID and self.offConfirmed[spellID] and AuraIsOurs(a) then
					self:BindAura(inst, spellID, a, now)
				end
			end
		end
	end
end


-- Nothing time-prunes an offensive entry (the lane keeps showing it parked at the ready edge), so once its cast-anchored end passes, queue the ready pop. FlushOffensivePops (every tick) does the pop and delete, and its start-time guard suppresses one a recast re-anchored in between.
function Engine:SweepOffensiveExpiry()
	local now = GetTime()
	for spellID, e in pairs(self.entries) do
		if e._source == "offensive" and e.endTime and now >= e.endTime then
			self:QueueOffensivePop(spellID)
		end
	end
end


function Engine:ScanOffensivesRetail()
	if not UnitExists("target") or UnitIsDead("target") then
		if next(self.auraRec) or next(self.auraPending) or next(self._liveInsts) then self:ClearTargetAuras() end
		return
	end
	self:ResolvePendingAuras()
	self:ReconcileTargetAuras()
	self:SweepOffensiveExpiry()
end


-- Guided bootstrap for a multi-debuff cast the automatic path will not mint. The user declares the cast by casting it, we capture the debuffs it applies, and out of combat (where ids read plain) we set-add them - deterministic because the cast is declared. Retail-only, self-disabling on 12.1 where instance ids are secret.
function Engine:OnOffLearnCast(spellID)
	spellID = NormalizeOffensiveCast(spellID)
	if self._offLearnCast then return end   -- one ability per combat: ignore stray casts so their dots are not misattributed
	self._offLearnCast = spellID
	self._offLearnSawSecret = false   -- the flag describes this watch, so a latch from an earlier round must not disarm this one
	wipe(self._offLearnInsts)
	if ns.CDM then
		ns.CDM:Print(string.format("|cff00ff00offlearn:|r watching %s. Let its dots tick, then stop and let combat drop.",
			tostring(GetSpellNameIcon(spellID))))
	end
end


function Engine:CollectOffLearnAuras(updateInfo)
	if not self._offLearnCast then return end
	local iss = _G.issecretvalue
	if iss and iss(updateInfo) then
		self._offLearnSawSecret = true
		return
	end
	if not updateInfo then return end

	local raw = updateInfo.addedAuras
	local added = PlainOrNil(raw)
	if type(added) ~= "table" then
		if iss and iss(raw) then self._offLearnSawSecret = true end
		return
	end

	-- Loose for the same reason as BindAddedAuras: these are candidates, and FinalizeOffLearn proves ownership on the plain read before any of them is minted. Anything unreadable latches the flag instead of being skipped in silence, or the guided path would keep saying "recast it" at a client that can never answer.
	for i = 1, #added do
		local a = PlainOrNil(added[i])
		if type(a) ~= "table" then
			self._offLearnSawSecret = true
		else
			local harmful, ours = PlainOrNil(a.isHarmful), PlainOrNil(a.isFromPlayerOrPlayerPet)
			if harmful == nil or ours == nil then
				self._offLearnSawSecret = true
			elseif harmful and ours then
				local inst = PlainOrNil(a.auraInstanceID)
				if inst then
					self._offLearnInsts[inst] = true
				else
					self._offLearnSawSecret = true
				end
			end
		end
	end
end


function Engine:OnOffLearnTargetChanged()
	self._offLearnCast = nil
	wipe(self._offLearnInsts)
	if ns.CDM then
		ns.CDM:Print("offlearn: target changed mid-learn - re-cast that ability on the new target.")
	end
end


function Engine:FinalizeOffLearn()
	local cast = self._offLearnCast
	self._offLearnCast = nil
	if not cast then wipe(self._offLearnInsts); return end
	if not (C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID and UnitExists("target")) then
		wipe(self._offLearnInsts)
		return
	end

	local learned, names = 0, nil
	for inst in pairs(self._offLearnInsts) do
		local ok, a = pcall(C_UnitAuras.GetAuraDataByAuraInstanceID, "target", inst)
		if ok and type(a) == "table" then
			local spellID = PlainOrNil(a.spellId)
			-- offlearn mints with force, which moves an id off its rightful owner, so it has to prove ownership here or a groupmate's dot landing inside the learn window is handed the declared cast.
			if spellID and not self.trackedSpells[spellID] and AuraIsOurs(a) then
				self:LearnCastDebuff(cast, spellID, true)
				local dur = PlainOrNil(a.duration)
				if dur and dur > 0 then self:StoreAuraDuration(spellID, dur) end
				if self.offConfirmed[spellID] then
					learned = learned + 1
					names = (names and names .. ", " or "") .. tostring(GetSpellNameIcon(spellID))
				end
			end
		end
	end
	wipe(self._offLearnInsts)

	local cdm = ns.CDM
	if not cdm then return end
	if learned > 0 then
		if ns.Options_InvalidateFilterLists then ns.Options_InvalidateFilterLists() end
		cdm:Print(string.format("|cff00ff00offlearn:|r learned %s -> %s. Still armed - cast the next ability, or /cm offlearn stop.",
			tostring(GetSpellNameIcon(cast)), names))
	elseif self._offLearnSawSecret then
		self._offLearnArmed = false
		self._offLearnSawSecret = false
		cdm:Print("offlearn: this client keeps the target's aura data secret in combat, so guided learning cannot read it. Disarmed.")
	else
		cdm:Print("offlearn: could not read that dot yet. Recast it, let it tick, then stop and let combat drop. Still armed.")
	end
end


function Engine:StartOffLearn()
	self._offLearnArmed = true
	self._offLearnCast = nil
	self._offLearnSawSecret = false
	wipe(self._offLearnInsts)
end


function Engine:StopOffLearn()
	self._offLearnArmed = false
	self._offLearnCast = nil
	self._offLearnSawSecret = false
	wipe(self._offLearnInsts)
end


-- The Classic path below runs off the combat log, which retail 12.0 forbids to addons. It names the aura edges exactly, and a stack tick is its own subevent rather than masquerading as a refresh.

-- tostring does not throw on a secret, it hands back a secret string, and string.format on that does throw - so a diagnostic takes the addon down at the format call, not where it read the value.
local function SafeStr(v)
	local issecret = _G.issecretvalue
	if issecret and issecret(v) then return "|cffff5555<secret>|r" end
	return tostring(v)
end


function Engine:HandleAuraLog()
	local _, sub, _, srcGUID, _, _, _, dstGUID, _, _, _, spellID, _, _, auraType = CombatLogGetCurrentEventInfo()

	-- Checked ahead of the filters below because these subevents carry no source and no aura type.
	if sub == "UNIT_DIED" or sub == "UNIT_DESTROYED" or sub == "UNIT_DISSIPATES" then
		if dstGUID then
			debuffs[dstGUID] = nil
			-- The removal events that would normally clear the icons can arrive AFTER this one, when their record is already gone.
			if dstGUID == UnitGUID("target") then self:ClearOffensiveEntries() end
		end
		return
	end

	if not playerGUID then playerGUID = UnitGUID("player") end

	if auraType ~= "DEBUFF" then return end
	if srcGUID ~= playerGUID then return end
	-- Falling and your own Forbearance are debuffs you are both the source and the target of, and an offensive is something you put on somebody else.
	if dstGUID == playerGUID then return end
	if not (spellID and dstGUID) then return end
	if not self._trackedBuilt then return end
	if self.trackedSpells[spellID] then return end
	if not self:IsCategoryEnabled(ns.CONST.OFFENSIVE_CATEGORY) then return end

	local now = GetTime()
	local isTarget = (dstGUID == UnitGUID("target"))
	local byGUID = debuffs[dstGUID]
	local rec = byGUID and byGUID[spellID]

	if sub == "SPELL_AURA_APPLIED" then
		self:TrackOffensive(spellID)
		if not byGUID then
			byGUID = {}
			debuffs[dstGUID] = byGUID
		end
		if not rec then
			rec = {}
			byGUID[spellID] = rec
		end
		rec.start     = now
		rec.duration  = self:BestAuraDuration(spellID)
		rec.refreshed = false
		if isTarget then self:SyncOffensiveEntry(spellID, rec) end

	elseif sub == "SPELL_AURA_REFRESH" then
		-- No record means the dot was up before we started watching, and a maintained dot never fires APPLIED again. Flagged refreshed so it can never teach a length from a start we did not witness.
		if not rec then
			self:TrackOffensive(spellID)
			if not byGUID then
				byGUID = {}
				debuffs[dstGUID] = byGUID
			end
			rec = { start = now, duration = self:BestAuraDuration(spellID), refreshed = true }
			byGUID[spellID] = rec
			if isTarget then self:SyncOffensiveEntry(spellID, rec) end
			return
		end

		-- Only from a CLEAN application: a refreshed record's life is base plus a rollover, which teaches a length longer than the truth.
		if rec.start and not rec.refreshed then
			self:ObserveAuraDuration(spellID, now - rec.start)
		end

		local base = self:BestAuraDuration(spellID)
		if base then
			local remaining = (rec.start and rec.duration) and (rec.start + rec.duration - now) or 0
			if remaining < 0 then remaining = 0 end
			local roll = REFRESH_ROLLS_OVER and (base * PANDEMIC_FRACTION) or 0
			if remaining < roll then roll = remaining end
			rec.duration = base + roll
		end
		rec.start     = now
		rec.refreshed = true
		if isTarget then self:SyncOffensiveEntry(spellID, rec) end

	elseif sub == "SPELL_AURA_APPLIED_DOSE" then
		-- A stack tick is not a refresh, so the start must NOT be re-anchored here. The dot now outlives what this record can account for, so it is disqualified from teaching a length.
		if rec then rec.refreshed = true end

	elseif sub == "SPELL_AURA_REMOVED" then
		-- Deliberately not gated on rec: UNIT_DIED can land first and take the record with it, stranding the icon on the lane with nothing left to remove it.
		if byGUID then
			byGUID[spellID] = nil
			if next(byGUID) == nil then debuffs[dstGUID] = nil end
		end

		-- The kill and this removal can arrive in either order, so re-check: a dot cut short by the kill teaches a span shorter than the truth and pops a "recast me" nobody asked for.
		local killed = isTarget and UnitIsDead("target")
		if rec and rec.start and not rec.refreshed and not killed then
			self:ObserveAuraDuration(spellID, now - rec.start)
		end

		if isTarget then
			if killed then
				local e = self.entries[spellID]
				if e and e._source == "offensive" then self.entries[spellID] = nil end
			else
				self:QueueOffensivePop(spellID)
			end
		end
	end
end


-- Bounds the table on leaving combat: a mob that despawned or leashed never sent a removal. The current target is kept, since a dot can outlive the fight.
function Engine:ResetAuraLog()
	local keep = UnitGUID and UnitGUID("target")
	for guid in pairs(debuffs) do
		if guid ~= keep then debuffs[guid] = nil end
	end
end


-- This frame's combat log feeds only Offensives and fires constantly in a group, so it listens only while that category is on.
function Engine:SyncCombatLog()
	local f = self.auraLogFrame
	if not (f and ns.Compat.HAS_COMBAT_LOG) then return end
	local want = self:IsCategoryEnabled(ns.CONST.OFFENSIVE_CATEGORY)
	if want == self._combatLogOn then return end
	self._combatLogOn = want
	if want then
		f:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
	else
		f:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
		wipe(debuffs)
	end
end


function Engine:ScanOffensives()
	self:SyncCombatLog()
	if self.testActive or not self._trackedBuilt then return end

	if not self:IsCategoryEnabled(ns.CONST.OFFENSIVE_CATEGORY) then
		self:ClearOffensiveEntries()
		if not ns.Compat.HAS_COMBAT_LOG then self:ClearTargetAuras() end
		return
	end

	if not ns.Compat.HAS_COMBAT_LOG then
		return self:ScanOffensivesRetail()
	end

	if not UnitExists("target") or UnitIsDead("target") then
		self:ClearOffensiveEntries()
		return
	end

	local guid = UnitGUID("target")
	local now  = GetTime()

	self._seenOff = self._seenOff or {}
	local seen = self._seenOff
	wipe(seen)
	local unreadable = false

	for i = 1, 40 do
		local present, spellID, duration, expiration = GetTargetDebuff(i)
		if not present then break end

		-- A secret aura is skipped, not treated as absent: the combat log's record already stands, and there is nothing here to correct it with.
		if not spellID then
			unreadable = true
		elseif duration and duration > 0 and expiration
			and not self.trackedSpells[spellID] then

			seen[spellID] = true
			self:StoreAuraDuration(spellID, duration)

			local byGUID = debuffs[guid]
			if not byGUID then
				byGUID = {}
				debuffs[guid] = byGUID
			end
			local rec = byGUID[spellID]
			if not rec then
				rec = {}
				byGUID[spellID] = rec
			end

			local startTime = expiration - duration
			if startTime > now then startTime = now end
			rec.start    = startTime
			rec.duration = expiration - startTime

			-- On the record, not the entry: a rebuild replaces every entry table, and the backstop below re-arms from here, so the flag has to outlive the entry.
			rec.liveSeen = true

			self:SyncOffensiveEntry(spellID, rec)
		end
	end

	-- Backstop for a removal edge the combat log missed, which would strand an icon on the lane forever. Silent, and a pass holding a secret aura proves nothing and must not prune.
	if not unreadable then
		local byGUID = debuffs[guid]
		for spellID, e in pairs(self.entries) do
			if e._source == "offensive" and not seen[spellID] then
				local rec = byGUID and byGUID[spellID]
				if e._liveSeen then
					self.entries[spellID] = nil
					if byGUID then byGUID[spellID] = nil end
				elseif rec and rec.liveSeen then
					-- Armed on the first absent pass, pruned on the second: a target swap rebuilds and scans back to back, so an entry born this frame has had no enumeration to appear in.
					e._liveSeen = true
				end
				-- A record with no liveSeen is a ground effect (Consecration) the log reports but that never enumerates as a target aura, so its absence is a blind spot, not the dot ending.
			end
		end
	end

	-- Last, so it tests the ends the live read above just corrected - queueing off a stale end inflates the mass-vanish count and burns the idempotence guard a real removal needs.
	self:SweepOffensiveExpiry()
end


function Engine:ProbeAuraUpdate(unit, updateInfo)
	if GetTime() > self._auraProbeUntil then
		self._auraProbeUntil = nil
		return
	end
	local cdm = ns.CDM
	if not (cdm and cdm.Print) then return end

	local lastCast = self._probe and self._probe.lastID
	local castAge  = (self._probe and self._probe.lastSeenAt) and (GetTime() - self._probe.lastSeenAt) or 999

	local iss = _G.issecretvalue
	if iss and iss(updateInfo) then
		cdm:Print(string.format("|cffffff00UNIT_AURA|r %s | the whole updateInfo reads |cffff5555secret|r (inCombat=%s)",
			tostring(unit), tostring(InCombatLockdown())))
		return
	end
	if not updateInfo then
		cdm:Print(string.format("UNIT_AURA %s | no updateInfo (full refresh)", tostring(unit)))
		return
	end

	cdm:Print(string.format("|cffffff00UNIT_AURA|r %s | full=%s inCombat=%s | lastCast=%s (%.1fs ago)",
		tostring(unit), SafeStr(updateInfo.isFullUpdate), tostring(InCombatLockdown()),
		SafeStr(lastCast), castAge))

	local added = PlainOrNil(updateInfo.addedAuras)
	if type(added) == "table" then
		for i = 1, #added do
			local a = PlainOrNil(added[i])
			if type(a) ~= "table" then
				cdm:Print("  |cff00ff00ADDED|r " .. SafeStr(added[i]) .. " - the record itself is unreadable")
			else
				cdm:Print(string.format("  |cff00ff00ADDED|r inst=%s - every field:", SafeStr(a.auraInstanceID)))
				local keys = self._probeKeys or {}
				self._probeKeys = keys
				wipe(keys)
				for k in pairs(a) do keys[#keys + 1] = k end
				table.sort(keys)
				for k = 1, #keys do
					cdm:Print(string.format("      %s = %s", keys[k], SafeStr(a[keys[k]])))
				end
			end
		end
	elseif iss and iss(updateInfo.addedAuras) then
		cdm:Print("  addedAuras = |cffff5555secret table|r - the added-aura stream is unreadable")
	end

	local upd = PlainOrNil(updateInfo.updatedAuraInstanceIDs)
	if type(upd) == "table" then
		for i = 1, #upd do
			cdm:Print("  UPDATED inst=" .. SafeStr(upd[i]))
		end
	end

	local rem = PlainOrNil(updateInfo.removedAuraInstanceIDs)
	if type(rem) == "table" then
		for i = 1, #rem do
			cdm:Print("  REMOVED inst=" .. SafeStr(rem[i]))
		end
	elseif iss and iss(updateInfo.removedAuraInstanceIDs) then
		cdm:Print("  removedAuraInstanceIDs = |cffff5555secret table|r")
	end
end


local function Try(label, fn, ...)
	local cdm = ns.CDM
	if type(fn) ~= "function" then
		cdm:Print("   " .. label .. " -> |cff888888absent|r")
		return
	end
	local ok, a = pcall(fn, ...)
	if not ok then
		cdm:Print("   " .. label .. " -> |cffff5555THREW|r " .. SafeStr(a))
		return
	end
	local iss = _G.issecretvalue
	if iss and iss(a) then
		cdm:Print("   " .. label .. " -> |cffff5555<secret>|r")
		return
	end
	if a == nil then
		cdm:Print("   " .. label .. " -> nil")
		return
	end
	if type(a) == "table" then
		cdm:Print(string.format("   %s -> |cff00ff00table|r inst=%s spellId=%s name=%s dur=%s exp=%s",
			label, SafeStr(a.auraInstanceID), SafeStr(a.spellId), SafeStr(a.name),
			SafeStr(a.duration), SafeStr(a.expirationTime)))
		return a
	end
	cdm:Print(string.format("   %s -> |cff00ff00%s|r (%s)", label, SafeStr(a), type(a)))
	return a
end


function Engine:RunAuraApiProbe()
	local cdm = ns.CDM
	if not (cdm and cdm.Print) then return end
	if not C_UnitAuras then cdm:Print("No C_UnitAuras on this flavor.") return end
	if not UnitExists("target") then cdm:Print("Need a target with your debuffs on it.") return end

	local A = C_UnitAuras
	cdm:Print(string.format("===== Aura API probe ===== inCombat=%s", tostring(InCombatLockdown())))

	local ids = {}
	for spellID in pairs(self.trackedOffensives) do ids[#ids + 1] = spellID end
	if #ids == 0 then ids = { 197277, 408383 } end
	table.sort(ids)

	cdm:Print("|cffffff00-- ASK BY SPELL (the identity question) --|r")
	for i = 1, #ids do
		local id = ids[i]
		local name = GetSpellNameIcon(id)
		cdm:Print(string.format("|cffffff00[%d] %s|r", id, tostring(name)))
		Try("GetUnitAuraBySpellID(target,id)",              A.GetUnitAuraBySpellID, "target", id)
		Try("GetUnitAuraBySpellID(target,id,HARMFUL)",      A.GetUnitAuraBySpellID, "target", id, "HARMFUL")
		Try("GetUnitAuraBySpellID(target,id,HARMFUL|PLAYER)", A.GetUnitAuraBySpellID, "target", id, "HARMFUL|PLAYER")
		if name then
			Try("GetAuraDataBySpellName(target,name,HARMFUL|PLAYER)", A.GetAuraDataBySpellName, "target", name, "HARMFUL|PLAYER")
		end
		Try("GetCooldownAuraBySpellID(id)",                 A.GetCooldownAuraBySpellID, id)
	end

	cdm:Print("|cffffff00-- ASK BY INSTANCE (what each live aura will tell us) --|r")
	local ok, list = pcall(A.GetUnitAuraInstanceIDs, "target", "HARMFUL|PLAYER")
	if not (ok and type(list) == "table") then
		cdm:Print("GetUnitAuraInstanceIDs -> " .. SafeStr(list))
		return
	end
	local parts = {}
	for i = 1, #list do parts[#parts + 1] = SafeStr(list[i]) end
	cdm:Print("GetUnitAuraInstanceIDs(target, HARMFUL|PLAYER) -> " .. table.concat(parts, ", "))

	for i = 1, #list do
		local inst = list[i]
		cdm:Print(string.format("|cffffff00inst %s|r", SafeStr(inst)))
		Try("IsAuraFilteredOutByInstanceID(HARMFUL|PLAYER)", A.IsAuraFilteredOutByInstanceID, "target", inst, "HARMFUL|PLAYER")
		local dObj = Try("GetAuraDuration(target,inst)", A.GetAuraDuration, "target", inst)
		-- GetAuraBaseDuration rejects both the instance ID and the AuraData table, so its "auraInstance" is some third handle we have not found.
		if dObj then
			Try("GetAuraBaseDuration(durationObject)",        A.GetAuraBaseDuration, dObj)
			Try("GetAuraBaseDuration(durationObject,spellID)", A.GetAuraBaseDuration, dObj, ids[1])
			Try("GetRefreshExtendedDuration(durationObject)", A.GetRefreshExtendedDuration, dObj)
		end
	end

	cdm:Print("|cffffff00-- GetUnitAuras: the one call never tried, and the likeliest source of an 'auraInstance' --|r")
	local ok2, auras = pcall(A.GetUnitAuras, "target", "HARMFUL|PLAYER")
	if not ok2 then
		cdm:Print("   GetUnitAuras THREW " .. SafeStr(auras))
	elseif PlainOrNil(auras) == nil then
		cdm:Print("   GetUnitAuras -> |cffff5555<secret>|r")
	elseif type(auras) ~= "table" then
		cdm:Print("   GetUnitAuras -> " .. SafeStr(auras) .. " (" .. type(auras) .. ")")
	else
		cdm:Print(string.format("   GetUnitAuras -> table of %d", #auras))
		for i = 1, #auras do
			local u = auras[i]
			cdm:Print(string.format("   [%d] type=%s value=%s", i, type(u), SafeStr(u)))
			Try("  GetAuraBaseDuration(it)",        A.GetAuraBaseDuration, u)
			Try("  GetAuraBaseDuration(it,spellID)", A.GetAuraBaseDuration, u, ids[1])
			Try("  GetRefreshExtendedDuration(it)", A.GetRefreshExtendedDuration, u)
			Try("  DoesAuraHaveExpirationTime(it)", A.DoesAuraHaveExpirationTime, u)
		end
	end
end


function Engine:RunItemDump()
	local cdm = ns.CDM
	if not (cdm and cdm.Print) then return end

	cdm:Print("===== Tracked items =====")
	local n = 0
	for itemID, t in pairs(self.trackedItems) do
		n = n + 1
		local useSpell
		if C_Item and C_Item.GetItemSpell then
			local _, sid = C_Item.GetItemSpell(itemID)
			useSpell = sid
		end
		cdm:Print(string.format("  [%d] %s | cat=%s useSpell=%s",
			itemID, tostring(t.name), tostring(t.category), tostring(useSpell)))
	end
	if n == 0 then cdm:Print("  no tracked items") end

	local m = 0
	for itemID, spellID in pairs(self.itemUseSpell) do
		m = m + 1
		cdm:Print(string.format("  useSpell map: item %s -> spell %s", tostring(itemID), tostring(spellID)))
	end
	if m == 0 then cdm:Print("  |cffff5555useSpell map is EMPTY|r - no item's use spell was ever resolved") end

	cdm:Print("lastUsedSpell = " .. tostring(self.lastUsedSpell)
		.. "  (nil means no item cast has matched the map yet)")

	local rec = cdm.db and cdm.db.char and cdm.db.char.lastItemUse
	local owners = 0
	if rec then
		for itemID, start in pairs(rec) do
			owners = owners + 1
			cdm:Print(string.format("  persisted owner: item %s @ start %.2f  re-bound=%s",
				tostring(itemID), start or 0, tostring(self.restoredOwner[itemID] or false)))
		end
	end
	if owners == 0 then cdm:Print("  no persisted item owners (set on a cast, re-bound after a reload)") end

	cdm:Print("--- live item entries (what the merge actually chooses between) ---")
	local live, now, orphan = 0, GetTime(), false
	for id, e in pairs(self.entries) do
		if e.itemID then
			live = live + 1
			local mine = ns.IsLastUsedItem(e)
			if not mine then orphan = true end
			cdm:Print(string.format("  ENTRY [%s] %s | itemID=%s start=%.2f remaining=%.1fs lastUsed=%s",
				tostring(id), tostring(e.name), tostring(e.itemID), e.startTime or 0,
				(e.endTime or now) - now, tostring(mine)))
		end
	end
	if live == 0 then cdm:Print("  |cffff5555no live item entries|r") end
	if live == 1 and orphan then
		cdm:Print("  only ONE item entry and it is not the item you last used - the item")
		cdm:Print("  you used never produced an entry of its own.")
	end
end


-- string.format on a secret throws, so every value is issecretvalue-checked before formatting.
local function FormatCooldownRead(start, duration, enable)
	local issecret = _G.issecretvalue
	if issecret and (issecret(start) or issecret(duration) or issecret(enable)) then
		return "|cffff5555SECRET|r"
	end
	if type(start) ~= "number" or type(duration) ~= "number" then
		return "start=" .. SafeStr(start) .. " dur=" .. SafeStr(duration)
	end
	return string.format("%.1f/%.1f enable=%s(%s)", start, duration, SafeStr(enable), type(enable))
end


local function IsLiveCooldownRead(start, enable)
	local issecret = _G.issecretvalue
	if issecret and (issecret(start) or issecret(enable)) then return true end
	return (type(start) == "number" and start > 0) or enable == 0
end


function Engine:RunBagScan()
	local cdm = ns.CDM
	if not (cdm and cdm.Print) then return end
	if not (C_Container and C_Container.GetContainerItemID and C_Item and C_Item.GetItemInfoInstant) then
		cdm:Print("Bag API unavailable on this flavor.")
		return
	end

	cdm:Print("===== Bag scan (what discovery sees) =====")
	cdm:Print(ns.Compat.IS_CLASSIC
		and "Rule: every consumable, plus conjured items matched by id. Era reports no consumable subclass to narrow on."
		or "Rule: potions, elixirs and flasks, plus conjured items matched by id.")
	cdm:Print(string.format("In combat: %s   GetItemSpell: %s",
		InCombatLockdown() and "|cff00ff00YES|r" or "no",
		C_Item.GetItemSpell and "present" or "|cffff5555absent|r"))
	cdm:Print("legend: enable is Blizzard's own display flag, printed for diagnosis - the poll ignores it")

	local seen, shown, skipped, taken = {}, 0, 0, 0
	for bag = 0, (NUM_BAG_SLOTS or 4) do
		for slot = 1, (C_Container.GetContainerNumSlots(bag) or 0) do
			local itemID = C_Container.GetContainerItemID(bag, slot)
			if itemID and not seen[itemID] then
				seen[itemID] = true
				local track, why = ClassifyBagItem(itemID)
				local tracked = self.trackedItems[itemID]
				local useSpell
				if C_Item.GetItemSpell then
					local _, sid = C_Item.GetItemSpell(itemID)
					useSpell = sid
				end
				-- An on-use item outside the consumable class still prints, in case the
				-- tracked-subclass guess is the thing that is wrong.
				if why == "not a consumable" and not tracked and not useSpell then
					skipped = skipped + 1
				else
					shown = shown + 1
					if track then taken = taken + 1 end
					local _, itemType, itemSubType, _, _, classID, subclassID = C_Item.GetItemInfoInstant(itemID)
					cdm:Print(string.format("  [%d] %s | %s/%s (class %s sub %s) spell=%s -> %s (%s)%s",
						itemID, tostring(C_Item.GetItemInfo(itemID) or "?"),
						tostring(itemType), tostring(itemSubType),
						tostring(classID), tostring(subclassID), tostring(useSpell),
						track and "|cff00ff00TAKE|r" or "|cffff5555SKIP|r", why,
						tracked and " |cff00ff00[tracked]|r" or ""))
					local start, duration, enable = C_Container.GetItemCooldown(itemID)
					if track or tracked or IsLiveCooldownRead(start, enable) then
						local spellRead, baseRead = "-", "-"
						if useSpell then
							spellRead = FormatCooldownRead(ns.Compat.GetSpellCooldown(useSpell))
							local ok, secs = pcall(ReadBaseCooldownSeconds, useSpell)
							baseRead = (ok and secs) and string.format("%.1fs", secs) or "none"
						end
						cdm:Print(string.format("      item %s | spell %s | spell base %s",
							FormatCooldownRead(start, duration, enable), spellRead, baseRead))
					end
				end
			end
		end
	end
	if shown == 0 then cdm:Print("  no consumables or tracked items in the bags") end
	cdm:Print(string.format("  %d taken of %d listed, %d inert bag items skipped",
		taken, shown, skipped))

	if GetInventoryItemID and GetInventoryItemCooldown then
		cdm:Print("--- equipped trinkets (same poll path, not narrowed by the bag rule) ---")
		for _, eslot in ipairs(TRINKET_SLOTS) do
			local itemID = GetInventoryItemID("player", eslot)
			if itemID then
				cdm:Print(string.format("  slot %d [%d] %s | %s | tracked: %s",
					eslot, itemID, tostring(C_Item.GetItemInfo(itemID) or "?"),
					FormatCooldownRead(GetInventoryItemCooldown("player", eslot)),
					self.trackedItems[itemID] and "|cff00ff00YES|r" or "|cffff5555no|r"))
			else
				cdm:Print(string.format("  slot %d: empty", eslot))
			end
		end
	end
end


-- PollAllItems destroys a hidden item entry every poll, while ScanSpells and ScanSpellsClassic
-- entries survive and are filtered at draw time. So an item has to be admitted up front, and by the
-- ONE frame it routes to - no other frame could draw it.
local function BarShowsLongCooldowns(barIndex)
	if not (barIndex and barIndex > 0) then return false end
	local addon = ns.CDM
	local frames = addon and addon.db and addon.db.profile.barFrames
	local cfg = frames and frames[barIndex]
	return (cfg and cfg.enabled and cfg.showLongCooldowns) == true
end


-- Takes an explicit id, so it still answers for an item that has already left the bags.
function Engine:RunItemCooldownProbe(arg)
	local cdm = ns.CDM
	if not (cdm and cdm.Print) then return end
	local itemID = tonumber(arg)
	if not itemID then
		cdm:Print("Usage: /cm itemcd <itemID> - reads one item whether or not you still carry it.")
		return
	end
	if not (C_Container and C_Container.GetItemCooldown and C_Item and C_Item.GetItemInfoInstant) then
		cdm:Print("Item API unavailable on this flavor.")
		return
	end

	cdm:Print("===== Item cooldown probe: " .. itemID .. " =====")
	local _, itemType, itemSubType, _, _, classID, subclassID = C_Item.GetItemInfoInstant(itemID)
	if not classID then
		cdm:Print("|cffff5555No such item id.|r")
		return
	end
	cdm:Print(string.format("%s | %s/%s (class %s sub %s)",
		tostring(C_Item.GetItemInfo(itemID) or "?"),
		tostring(itemType), tostring(itemSubType), tostring(classID), tostring(subclassID)))

	local track, why = ClassifyBagItem(itemID)
	cdm:Print(string.format("discovery: %s (%s) | tracked: %s | live entry: %s",
		track and "|cff00ff00TAKE|r" or "|cffff5555SKIP|r", why,
		self.trackedItems[itemID] and "|cff00ff00YES|r" or "|cffff5555no|r",
		self.entries[itemID] and "|cff00ff00YES|r" or "|cffff5555no|r"))

	-- Mirrors PollOneItem exactly, or the verdict below would contradict the poll it explains.
	local tracked = self.trackedItems[itemID]
	local start, duration, enable
	if tracked and tracked.slot and GetInventoryItemCooldown then
		start, duration, enable = GetInventoryItemCooldown("player", tracked.slot)
	else
		start, duration, enable = C_Container.GetItemCooldown(itemID)
	end
	cdm:Print("item cd: " .. FormatCooldownRead(start, duration, enable))

	local useSpell
	if C_Item.GetItemSpell then
		local _, sid = C_Item.GetItemSpell(itemID)
		useSpell = sid
	end
	if useSpell then
		local ok, secs = pcall(ReadBaseCooldownSeconds, useSpell)
		cdm:Print(string.format("use spell %s | spell cd %s | spell base %s",
			tostring(useSpell), FormatCooldownRead(ns.Compat.GetSpellCooldown(useSpell)),
			(ok and secs) and string.format("%.1fs", secs) or "none"))
	else
		cdm:Print("|cffff5555no use spell|r")
	end
	cdm:Print("lastUsedSpell = " .. tostring(self.lastUsedSpell)
		.. ((useSpell and self.lastUsedSpell == useSpell) and " |cff00ff00(this item)|r" or ""))

	local category = (tracked and tracked.category) or ns.CONST.POTION_CATEGORY
	local verdict
	if type(start) ~= "number" or type(duration) ~= "number" then
		verdict = "|cffff5555the API returned no numbers|r"
	elseif start <= 0 or duration <= 0 then
		verdict = "|cffff5555no cooldown reported, so there is nothing to draw|r"
	elseif duration <= 1.5 then
		verdict = "|cffff5555GCD length, filtered out|r"
	elseif start + duration <= GetTime() then
		verdict = "|cffff5555already expired|r"
	elseif not self:IsSpellVisible(itemID, category) then
		-- Must mirror the poll's own test, or the probe reports a verdict the screen contradicts.
		local barIndex = self:ResolveBarIndex(itemID, category)
		if BarShowsLongCooldowns(barIndex) and self:IsSpellVisible(itemID, category, true) then
			verdict = string.format(
				"|cffEBB706hidden by Filters, but bar frame %d shows extremely long cooldowns|r", barIndex)
		else
			verdict = "|cffff5555hidden by Filters|r"
		end
	else
		verdict = "|cff00ff00would show|r"
	end
	cdm:Print("poll verdict: " .. verdict)

	cdm:Print("--- tracked items on cooldown now (one shared start = one icon) ---")
	local n = 0
	for otherID, t in pairs(self.trackedItems) do
		local s, d
		if t.slot and GetInventoryItemCooldown then
			s, d = GetInventoryItemCooldown("player", t.slot)
		else
			s, d = C_Container.GetItemCooldown(otherID)
		end
		if type(s) == "number" and s > 0 then
			n = n + 1
			cdm:Print(string.format("  [%d] %s start=%.1f dur=%.1f%s",
				otherID, tostring(t.name), s, type(d) == "number" and d or 0,
				self.entries[otherID] and " |cff00ff00<- holds the icon|r" or ""))
		end
	end
	if n == 0 then cdm:Print("  none") end
end


function Engine:RunBuffProbe()
	local cdm = ns.CDM
	if not (cdm and cdm.Print) then return end
	cdm:Print(string.format("===== Player buffs ===== inCombat=%s", tostring(InCombatLockdown())))
	if ns.Compat.IS_RETAIL or ns.Compat.IS_FOREVER then
		local ok, err = pcall(GetPlayerBuff, 1)
		if not ok then
			cdm:Print("  aura read BLOCKED: " .. tostring(err))
			return
		end
	end

	local i, shown = 1, 0
	while i <= 40 do
		local present, name, spellID, duration, icon, expiration = GetPlayerBuff(i)
		if not present then break end
		shown = shown + 1
		cdm:Print(string.format("  [%d] spellId=%s name=%s dur=%s exp=%s icon=%s",
			i, SafeStr(spellID), SafeStr(name), SafeStr(duration), SafeStr(expiration), SafeStr(icon)))
		i = i + 1
	end
	if shown == 0 then cdm:Print("  no buffs on the player") end
	cdm:Print("A nil spellId in combat is a SECRET one - enumerating buffs cannot identify them.")

	cdm:Print("|cffffff00-- ASK BY SPELL: can a trigger confirm its own buff? --|r")
	local A = C_UnitAuras
	if not A then cdm:Print("  no C_UnitAuras") return end

	local ids = {}
	local store = ns.CDM and ns.CDM.db and ns.CDM.db.profile.customCooldowns
	if store and store.defs then
		for _, def in pairs(store.defs) do
			if def.triggerType == "aura" and def.triggerID then ids[#ids + 1] = def.triggerID end
		end
	end
	if #ids == 0 then
		cdm:Print("  no aura-triggered customs configured - add one, or its trigger id cannot be tested")
		return
	end

	for i = 1, #ids do
		local id = ids[i]
		local nm = GetSpellNameIcon(id)
		cdm:Print(string.format("|cffffff00[%d] %s|r", id, tostring(nm)))
		Try("GetPlayerAuraBySpellID(id)",           A.GetPlayerAuraBySpellID, id)
		Try("GetUnitAuraBySpellID(player,id)",      A.GetUnitAuraBySpellID, "player", id)
		Try("GetUnitAuraBySpellID(player,id,HELPFUL)", A.GetUnitAuraBySpellID, "player", id, "HELPFUL")
	end
end


function Engine:ResetOffensiveLearning()
	local cdm = ns.CDM
	if not (cdm and cdm.Print) then return end

	self:StopOffLearn()
	self:ClearTargetAuras()
	wipe(self.trackedOffensives)
	wipe(self.auraDurations)
	wipe(self.auraObserved)
	wipe(self.auraRoll)
	wipe(self.castMap)
	wipe(self.offConfirmed)

	local addon = ns.CDM
	if addon and addon.db then
		addon.db.profile.auraDurations = {}
		addon.db.profile.auraObserved  = {}
		addon.db.profile.auraRoll      = {}
		addon.db.profile.castMap       = {}
	end

	if ns.Options_InvalidateFilterLists then ns.Options_InvalidateFilterLists() end
	cdm:Print("Offensives: catalog, learned lengths and cast mappings all cleared. They relearn as you cast.")
end


local function purgeCastMap(store, spellID)
	for castID, map in pairs(store) do
		if map[spellID] then
			map[spellID] = nil
			if not next(map) then store[castID] = nil end
		end
	end
end


function Engine:IsOffensiveForgotten(spellID)
	local cutoff = self.ignoredOffUntil[spellID]
	if not cutoff then return false end
	if GetTime() >= cutoff then
		self.ignoredOffUntil[spellID] = nil
		return false
	end
	return true
end


function Engine:ForgetOffensive(spellID)
	if not spellID then return end

	-- A copy still ticking on the target gets re-read off the unit and re-adopted (and re-persisted) with no new cast, so hold this id off re-adoption until that live copy must have expired. Nothing live means no window.
	local rec = self.auraRec[spellID]
	if rec and rec.start and rec.duration then
		local remaining = (rec.start + rec.duration) - GetTime()
		if remaining > 0 then self.ignoredOffUntil[spellID] = GetTime() + remaining + 2 end
	end

	self.trackedOffensives[spellID] = nil
	self.auraDurations[spellID]     = nil
	self.auraObserved[spellID]      = nil
	self.auraRoll[spellID]          = nil
	self.auraRec[spellID]           = nil
	self._offPendingStart[spellID]  = nil

	local e = self.entries[spellID]
	if e and e._source == "offensive" then self.entries[spellID] = nil end

	purgeCastMap(self.castMap, spellID)
	self.offConfirmed[spellID] = nil
	-- _liveInsts is target-wide with no identity, so it cannot be pruned per spell and is left to the next reconcile. The IsOffensiveForgotten cutoff above is what keeps a still-live copy off the lane until it expires.

	for _, byID in pairs(debuffs) do byID[spellID] = nil end

	local addon = ns.CDM
	if addon and addon.db then
		local p = addon.db.profile
		if p.auraDurations then p.auraDurations[spellID] = nil end
		if p.auraObserved  then p.auraObserved[spellID]  = nil end
		if p.auraRoll      then p.auraRoll[spellID]      = nil end
		if p.castMap       then purgeCastMap(p.castMap, spellID) end
	end

	if ns.Options_InvalidateFilterLists then ns.Options_InvalidateFilterLists() end
end


function Engine:ArmAuraInstanceProbe()
	local cdm = ns.CDM
	if not (cdm and cdm.Print) then return end

	if C_UnitAuras then
		local names = {}
		for k, v in pairs(C_UnitAuras) do
			if type(v) == "function" then names[#names + 1] = k end
		end
		table.sort(names)
		cdm:Print("C_UnitAuras exposes: " .. table.concat(names, ", "))
	end

	self._auraProbeUntil = GetTime() + 25
	cdm:Print("|cff00ff00Aura-instance probe armed for 25s.|r Get IN COMBAT, then cast a DoT on your target,")
	cdm:Print("and let it fall off naturally. Watching UNIT_AURA on the target.")
	cdm:Print("Looking for: any PLAIN field on an ADDED aura that identifies WHICH SPELL it is.")
end


function Engine:RunOffensiveDump()
	local cdm = ns.CDM
	if not (cdm and cdm.Print) then return end
	local cat = ns.CONST.OFFENSIVE_CATEGORY

	cdm:Print("===== Offensives state =====")
	cdm:Print(string.format("trackedBuilt=%s  categoryEnabled=%s  inCombat=%s",
		tostring(self._trackedBuilt),
		tostring(self:IsCategoryEnabled(cat)),
		tostring(InCombatLockdown())))

	local n = 0
	for spellID, t in pairs(self.trackedOffensives) do
		n = n + 1
		cdm:Print(string.format("  catalog [%d] %s | lane=%s bar=%s visible=%s length=%s",
			spellID, tostring(t.name),
			tostring(self:ResolveLaneIndex(spellID, cat)),
			tostring(self:ResolveBarIndex(spellID, cat)),
			tostring(self:IsSpellVisible(spellID, cat)),
			tostring(self:BestAuraDuration(spellID))))
	end
	if n == 0 then cdm:Print("  catalog is EMPTY") end

	if not ns.Compat.HAS_COMBAT_LOG then
		cdm:Print("Source: |cff00ff00cast-driven|r (the combat log is forbidden on this flavor)")
		local nLive = 0
		for _ in pairs(self._liveInsts) do nLive = nLive + 1 end
		cdm:Print(string.format("  live harmful-player instances on target: %d%s", nLive,
			self._offLearnArmed and string.format("  |cff00ff00[offlearn armed, watching %s]|r",
				self._offLearnCast and tostring(GetSpellNameIcon(self._offLearnCast)) or "next cast") or ""))

		local n2 = 0
		for spellID, rec in pairs(self.auraRec) do
			n2 = n2 + 1
			cdm:Print(string.format("  rendered [%d] %s | start=%.1fs-ago dur=%s",
				spellID, tostring((self.trackedOffensives[spellID] or {}).name),
				GetTime() - ((rec and rec.start) or GetTime()), tostring(rec and rec.duration)))
		end
		if n2 == 0 then cdm:Print("  no rendered dots on this target") end

		local n3 = 0
		for inst, p in pairs(self.auraPending) do
			n3 = n3 + 1
			cdm:Print(string.format("  |cffffff00unresolved|r inst=%s from cast %s solo=%s - needs an out-of-combat look",
				tostring(inst), tostring(p.cast and GetSpellNameIcon(p.cast) or "none"), tostring(p.solo)))
		end
		if n3 > 0 then cdm:Print("  (unresolved instances are learned out of combat; multi-debuff casts need /cm offlearn)") end

		local n4 = 0
		for castID, map in pairs(self.castMap) do
			n4 = n4 + 1
			local parts = {}
			for id in pairs(map) do parts[#parts + 1] = string.format("%s(%s)", tostring(GetSpellNameIcon(id)), tostring(id)) end
			cdm:Print(string.format("  castMap [%s %s] -> %s", tostring(castID),
				tostring(GetSpellNameIcon(castID)), table.concat(parts, ", ")))
		end
		if n4 == 0 then cdm:Print("  castMap is EMPTY (no cast has been matched to its debuffs yet - try /cm offlearn)") end

		local confirmed = {}
		for spellID in pairs(self.offConfirmed) do
			confirmed[#confirmed + 1] = string.format("%s(%d)", tostring(GetSpellNameIcon(spellID)), spellID)
		end
		if #confirmed > 0 then
			cdm:Print("  offConfirmed (cast-confirmed, allowed to render): " .. table.concat(confirmed, ", "))
		else
			cdm:Print("  offConfirmed is EMPTY")
		end
	end

	local guid = (ns.Compat.HAS_COMBAT_LOG and UnitGUID) and UnitGUID("target") or nil
	if not guid then
		if ns.Compat.HAS_COMBAT_LOG then cdm:Print("No target, so no debuff record to show.") end
	else
		local byGUID = debuffs[guid]
		if not byGUID or next(byGUID) == nil then
			cdm:Print("Combat-log record for this target: |cffff5555none|r")
		else
			local now = GetTime()
			for spellID, rec in pairs(byGUID) do
				cdm:Print(string.format("  record [%d] start=%.1fs-ago dur=%s refreshed=%s",
					spellID, now - (rec.start or now), tostring(rec.duration), tostring(rec.refreshed)))
			end
		end
	end

	local live, now = 0, GetTime()
	for spellID, e in pairs(self.entries) do
		if e._source == "offensive" then
			live = live + 1
			cdm:Print(string.format("  ENTRY [%d] %s | lane=%s remaining=%.1fs of %.1fs",
				spellID, tostring(e.name), tostring(e.laneIndex),
				(e.endTime or now) - now, e.duration or 0))
		end
	end
	if live == 0 then cdm:Print("  no live offensive entries") end
end


function Engine:BuildTrackedItems()
	wipe(self.trackedItems)
	wipe(self.itemUseSpell)
	wipe(self.itemSpells)

	if not (C_Container and C_Container.GetItemCooldown) then
		return
	end

	-- Every potion shares one category cooldown, so the merged icon has to pick one item. The use spell says which one was drunk, and its cast id stays plain in combat.
	local function mapItemSpell(itemID)
		if not (C_Item and C_Item.GetItemSpell) then return end
		local _, spellID = C_Item.GetItemSpell(itemID)
		if not spellID then return end
		Engine.itemUseSpell[itemID] = spellID
		Engine.itemSpells[spellID] = true
	end

	local function addItem(itemID, category, slot)
		if not itemID or self.trackedItems[itemID] then return end
		-- A nil here means the id does not exist, and it would sit in Filters as a nameless row.
		if C_Item and C_Item.GetItemInfoInstant and not C_Item.GetItemInfoInstant(itemID) then
			return
		end
		local name, icon = GetItemNameIcon(itemID)
		self.trackedItems[itemID] = {
			name     = name or ("Item " .. itemID),
			icon     = icon or 134400,
			category = category,
			kind     = "item",
			slot     = slot,   -- set for equipped trinkets (polled via the inventory slot)
		}
		mapItemSpell(itemID)
		-- ItemMixin fills real name/icon/link once the item data loads (or now if cached).
		if Item and Item.CreateFromItemID then
			local item = Item:CreateFromItemID(itemID)
			-- Required precondition: ContinueOnItemLoad asserts on an empty item.
			if item:IsItemEmpty() then
				self.trackedItems[itemID] = nil
				return
			end
			do
				item:ContinueOnItemLoad(function()
					local tracked = Engine.trackedItems[itemID]
					if not tracked then return end
					tracked.name = item:GetItemName() or tracked.name
					tracked.icon = item:GetItemIcon() or tracked.icon
					tracked.link = item:GetItemLink()
					-- The use spell is unreadable until the item data loads, so map it again here.
					mapItemSpell(itemID)
					if ns.Options_UpdateTrackedItemDisplay then
						ns.Options_UpdateTrackedItemDisplay(itemID, tracked.name, tracked.icon)
					end
				end)
			end
		end
	end

	-- Bags are the only bulk source (C_CooldownViewer enumerates spells only). Reagent bag excluded.
	if C_Item and C_Item.GetItemInfoInstant then
		for bag = 0, (NUM_BAG_SLOTS or 4) do
			local numSlots = C_Container.GetContainerNumSlots(bag) or 0
			for slot = 1, numSlots do
				local itemID = C_Container.GetContainerItemID(bag, slot)
				if itemID and ClassifyBagItem(itemID) then
					addItem(itemID, ns.CONST.POTION_CATEGORY)
				end
			end
		end
	end

	-- Equipped on-use trinkets (slots 13/14). GetItemSpell is nil for passive trinkets.
	if C_Item and C_Item.GetItemSpell and GetInventoryItemID then
		for _, eslot in ipairs(TRINKET_SLOTS) do
			local itemID = GetInventoryItemID("player", eslot)
			if itemID and C_Item.GetItemSpell(itemID) then
				addItem(itemID, ns.CONST.TRINKET_CATEGORY, eslot)
			end
		end
	end
end


-- Keyed per item, not one global slot: a trinket used after the potion would overwrite its claim.
local function SaveItemOwner(itemID, startTime)
	local addon = ns.CDM
	if not (addon and addon.db and addon.db.char) then return end
	local rec = addon.db.char.lastItemUse
	if not rec then
		rec = {}
		addon.db.char.lastItemUse = rec
	end
	if rec[itemID] == startTime then return end
	rec[itemID] = startTime
end


local function ClearItemOwner(itemID)
	local addon = ns.CDM
	local rec = addon and addon.db and addon.db.char and addon.db.char.lastItemUse
	if rec then rec[itemID] = nil end
end


-- lastUsedSpell dies with a reload but the cooldown does not. GetTime is client-relative, so a persisted start still identifies that same run.
function Engine:RestoreItemOwner()
	wipe(self.restoredOwner)
	local addon = ns.CDM
	if not (addon and addon.db and addon.db.char) then return end
	local rec = addon.db.char.lastItemUse
	if not rec then return end
	local now = GetTime()
	for itemID, start in pairs(rec) do
		if start > now + 1 then
			-- A start a second into the future means GetTime restarted with the client, so this is another boot's record.
			rec[itemID] = nil
		else
			local tracked = self.trackedItems[itemID]
			if tracked then
				-- Never prune on an inactive read: cooldowns sync late after a loading screen.
				local active, startTime = self:PollOneItem(itemID, tracked)
				-- Not an equality test: SavedVariables writes at most 16 significant digits, one short of a double's round trip.
				if active and math.abs(startTime - start) <= SHARED_CD_TOL then
					self.restoredOwner[itemID] = true
				end
			end
		end
	end
end


function Engine:DefaultLaneForCategory(category)
	if category == 0 then return 1
	elseif category == 1 then return 2
	elseif category == 2 then return 3
	elseif category == 3 then return 3
	end
	return 1
end


-- Returns nil for categories outside the mapping (test entries, future categories).
function Engine:GetCategoryFilterKey(category)
	return ns.CONST.CATEGORY_TO_FILTER_KEY[category]
end


function Engine:IsCategoryEnabled(category)
	if category == ns.CONST.OFFENSIVE_CATEGORY and not ns.Compat.HAS_OFFENSIVES then return false end
	local addon = ns.CDM
	if not (addon and addon.db) then return true end
	local key = self:GetCategoryFilterKey(category)
	local fcfg = key and addon.db.profile.filters and addon.db.profile.filters[key]
	if not fcfg then return true end
	return fcfg.enabled ~= false
end


-- allowLong raises the category's Ignore Threshold to LONG_COOLDOWN_MAX for this one question, so a
-- bar frame set to show extremely long cooldowns can ask without the lanes and ready boxes seeing it.
function Engine:IsSpellVisible(spellID, category, allowLong)
	if category == ns.CONST.OFFENSIVE_CATEGORY and not ns.Compat.HAS_OFFENSIVES then return false end
	local addon = ns.CDM
	if not (addon and addon.db) then return true end

	local profile = addon.db.profile
	local key = self:GetCategoryFilterKey(category)
	if not key then return true end

	local fcfg = profile.filters and profile.filters[key]
	if not fcfg then return true end
	if fcfg.enabled == false then return false end

	local override = profile.spellOverrides and profile.spellOverrides[spellID]
	if override and override.visible ~= nil then
		return override.visible == true
	end

	-- Ignore Threshold hides a cooldown longer than the category's limit, separate from a lane's maxTime window. An explicit override above wins.
	local thr = fcfg.ignoreThreshold
	-- max, not a plain swap, since a hand-edited profile could carry a threshold above the ceiling and lowering it would hide a cooldown the bar shows today.
	if allowLong and thr and thr < ns.CONST.LONG_COOLDOWN_MAX then
		thr = ns.CONST.LONG_COOLDOWN_MAX
	end
	if thr and spellID then
		local dur
		if category == ns.CONST.OFFENSIVE_CATEGORY then
			-- An offensive is timed by aura length, which lives in its own store, so the cooldown store reads nil for one and the threshold would silently do nothing.
			dur = self:BestAuraDuration(spellID)
		elseif category == ns.CONST.POTION_CATEGORY or category == ns.CONST.TRINKET_CATEGORY then
			-- Item entries pass their itemID as spellID, and learned item durations ride ITEM_ID_BASE to stay clear of the spell keyspace.
			dur = self:BestDuration(ns.CONST.ITEM_ID_BASE + spellID)
		else
			dur = self:BestDuration(spellID)
		end
		if dur and dur > thr then return false end
	end

	return fcfg.showByDefault ~= false
end


-- Item and custom ids are not spellIDs, so a bare knownDurations lookup reads nil for all but a
-- plain spell. Not IsSpellVisible's threshold lookup - merging them would change what that hides.
function Engine:RoutingDuration(spellID, category)
	if category == ns.CONST.OFFENSIVE_CATEGORY then
		return self:BestAuraDuration(spellID)
	end
	if category == ns.CONST.POTION_CATEGORY or category == ns.CONST.TRINKET_CATEGORY then
		return self:BestDuration(ns.CONST.ITEM_ID_BASE + spellID)
	end
	if category == ns.CONST.CUSTOM_CATEGORY then
		local addon = ns.CDM
		local store = addon and addon.db and addon.db.profile.customCooldowns
		local def   = store and store.defs and store.defs[spellID]
		if def and def.durationMs and def.durationMs > 0 then
			return def.durationMs / 1000
		end
		return nil
	end
	return self:BestDuration(spellID) or self.baselineDurations[spellID]
end


function Engine:ResolveLaneIndex(spellID, category, durationHint)
	local addon = ns.CDM
	if addon and addon.db then
		local profile = addon.db.profile

		local override = profile.spellOverrides and profile.spellOverrides[spellID]
		if override and override.lane then
			return override.lane
		end

		local band = profile.laneByDuration
		if band and band.enabled then
			-- The LEARNED duration, never the live one: on retail the live remaining time is secret
			-- in combat, and routing has to resolve the same way in and out of it.
			-- Test entries have no learned duration, so they pass their fabricated one in or the band
			-- would never route them and test mode could not preview it.
			local dur = durationHint or self:RoutingDuration(spellID, category)
			if dur then
				local shortMax = band.shortMax or 60
				local midMax   = band.midMax or 180
				-- Crossed thresholds would strand the middle band, so the later one gives way.
				if midMax < shortMax then midMax = shortMax end
				if dur <= shortMax then
					return band.shortLane or 1
				elseif dur <= midMax then
					return band.midLane or 2
				end
				return band.longLane or 3
			end
		end

		local key = self:GetCategoryFilterKey(category)
		local fcfg = key and profile.filters and profile.filters[key]
		if fcfg and fcfg.defaultLane then
			return fcfg.defaultLane
		end
	end
	return self:DefaultLaneForCategory(category)
end


function Engine:ResolveBarIndex(spellID, category)
	local addon = ns.CDM
	if addon and addon.db then
		local profile = addon.db.profile

		local override = profile.spellOverrides and profile.spellOverrides[spellID]
		if override and override.bar ~= nil then
			return override.bar
		end

		local key = self:GetCategoryFilterKey(category)
		local fcfg = key and profile.filters and profile.filters[key]
		if fcfg and fcfg.defaultBar ~= nil then
			return fcfg.defaultBar
		end
	end
	return 0
end


-- Routing is resolved once at entry creation, so a settings change would otherwise not reach live entries.
function Engine:ReapplyRouting()
	for id, e in pairs(self.entries) do
		e.laneIndex = self:ResolveLaneIndex(id, e.category, e._testDur)
		e.barIndex  = self:ResolveBarIndex(id, e.category)
	end
end


-- Hoisted to module scope so LearnDuration's pcall reuses it rather than
-- allocate a closure per call (runs every scan for each unlearned active spell).
local function ReadTotalDuration(dObj)
	if dObj.GetTotalDuration then
		local v = dObj:GetTotalDuration()
		-- Can come back secret even out of combat lockdown (instances, or a scan landing on
		-- the combat-end boundary). Returning it would let the caller's compare taint-throw.
		local issecret = _G.issecretvalue
		if issecret and issecret(v) then return nil end
		return v
	end
	return nil
end


-- A learned (known) duration this short is indistinguishable from a GCD-length mis-read.
local KNOWN_TRUST_MIN = MIN_TRUSTED_DURATION

-- A multi-charge spell blips isActive for ~1 GCD on a partial-charge use (and isOnGCD comes
-- back nil for these, so it can't gate the blip). Only track once the on-cooldown state has
-- persisted past this, so just a real full-depletion recharge (far longer) shows. > base GCD.
local CHARGE_TRACK_DELAY = 1.6

-- A cooldown whose remaining time falls under the running GCD is reported AS the GCD, so
-- isOnGCD reads identically to a ready spell being blipped and the entry would pop up to a GCD
-- early (measured 0.7-0.9s on a 9.3s cooldown). Hold it to its learned end, but only inside this
-- window: outside it the flip cannot be GCD masking, so a wrong duration can never park an entry.
local GCD_MASK_HOLD = 1.6

-- Forever only, just past the 1.5s GCD. Blizzard documents isOnGCD as reliable only inside SPELL_UPDATE_COOLDOWN, so a spell not just cast must read active this long without a break before it gets an entry.
local LOCKOUT_WINDOW = 1.6

function Engine:LearnDuration(spellID, dObj)
	if not dObj then return end
	if InCombatLockdown() then return end

	-- Re-learn (overwrite) rather than write-once, so a value gone stale across a patch or
	-- tuning self-corrects from the next clean out-of-combat read. The GCD-length floor rejects
	-- a read taken during the GCD -- that's how a bogus too-short known got stored before.
	local ok, total = pcall(ReadTotalDuration, dObj)
	if ok and type(total) == "number" and total > KNOWN_TRUST_MIN then
		local cur = self.knownDurations[spellID]
		-- Skip a no-op rewrite, but keep the window tight so a small real correction
		-- (a learned 7.9 tightening to a true 8.0) still lands.
		if cur and math.abs(cur - total) < 0.05 then return end
		self.knownDurations[spellID] = total
		self:SavePersistedDuration(spellID, total)
	end
end


-- Aura lengths live in their own store: a control spell's debuff shares the ability's spellID (Frost Nova 122), so one keyspace would overwrite the cooldown with the much shorter debuff length, and persist it.
function Engine:StoreAuraDuration(spellID, total)
	if type(total) ~= "number" or total <= 0 then return end
	local cur = self.auraDurations[spellID]
	if cur and math.abs(cur - total) < 0.05 then return end
	self.auraDurations[spellID] = total
	local addon = ns.CDM
	if addon and addon.db then
		addon.db.profile.auraDurations = addon.db.profile.auraDurations or {}
		addon.db.profile.auraDurations[spellID] = total
	end
end


-- Beyond this a debuff is a permanent or out-of-combat one, not a dot worth traveling a lane.
local MAX_AURA_DURATION = 600

-- Fallback for a length that never reads plain, timed off the combat log. Converges up only: a dot cut short by an evade or a dispel must never pin the length low for good.
function Engine:ObserveAuraDuration(spellID, observed)
	if type(observed) ~= "number" or observed <= 1 or observed > MAX_AURA_DURATION then return end
	if self.auraDurations[spellID] then return end
	local cur = self.auraObserved[spellID]
	if cur and observed <= cur + 0.5 then return end
	-- A refresh edge out of combat-log range pins the start at the first application, so the removal teaches an inflated length. Clamped, not refused, so a short first observation can still converge up.
	if cur and observed > cur * 2 then observed = cur * 2 end
	self.auraObserved[spellID] = observed
	local addon = ns.CDM
	if addon and addon.db then
		addon.db.profile.auraObserved = addon.db.profile.auraObserved or {}
		addon.db.profile.auraObserved[spellID] = observed
	end
end


function Engine:BestAuraDuration(spellID)
	return self.auraDurations[spellID] or self.auraObserved[spellID]
end


-- Vanilla rules have no haste on cooldowns and talents only shorten them, so on Forever a span past the known or base length is a ready edge seen late and that length is the most it can be.
local function LateSpanCap(self, spellID, span)
	if not ns.Compat.IS_FOREVER then return nil end
	local cap = self.knownDurations[spellID] or self.baselineDurations[spellID]
	if cap and span > cap then return cap end
	return nil
end


-- Converges up because a reset only ever cuts a span short. On Forever a span is trimmed to LateSpanCap's cap first, so it never replaces a stored one already past the cap.
function Engine:ObserveDuration(spellID, observed)
	if type(observed) ~= "number" or observed <= 1.5 then return end
	observed = LateSpanCap(self, spellID, observed) or observed
	local current = self.observedDurations[spellID]
	if current and observed <= current + 0.5 then return end
	self.observedDurations[spellID] = observed
	local addon = ns.CDM
	if addon and addon.db then
		addon.db.profile.observedDurations = addon.db.profile.observedDurations or {}
		addon.db.profile.observedDurations[spellID] = observed
	end
end


-- A successful cast restarts the cooldown NOW: re-anchor the start so a spell recast before
-- a scan caught its ready gap keeps extrapolating from this cast, not the run's first (which
-- pinned the icon at the ready edge).
function Engine:OnTrackedCast(spellID)
	if not spellID then return end
	local p = self._probe
	local tracked = self.trackedSpells and self.trackedSpells[spellID]
	if not tracked and C_Spell and C_Spell.GetBaseSpell then
		-- Override casts (Templar Slash firing for tracked Templar Strike) arrive under their
		-- own ID. Map back to the tracked base so the shared cooldown still re-anchors.
		-- C_Spell.GetBaseSpell is the Midnight API (Skiron and ToxiUI use it, FindBaseSpellByID is dead).
		local base = C_Spell.GetBaseSpell(spellID)
		if base and base ~= spellID and self.trackedSpells[base] then
			spellID, tracked = base, self.trackedSpells[base]
			p.aliasHit = p.aliasHit + 1
		end
	end
	if ns.Compat.IS_FOREVER and (not tracked or tracked.category == 2)
		and IsPlayerSpell and PlainOrNil(IsPlayerSpell(spellID)) then
		-- Forever casts report the rank used (Holy Strike 680), not the one id per name tracked (679), and a rank's own buff can hold that id. IsPlayerSpell keeps out triggered spells that share the name.
		local name = CastName(spellID)
		if name then
			for id, t in pairs(self.trackedSpells) do
				if t.name == name and t.category ~= 2 then
					spellID, tracked = id, t
					p.aliasHit = p.aliasHit + 1
					break
				end
			end
		end
	end
	if not tracked then return end
	p.matched = p.matched + 1
	local now = GetTime()
	if ns.Compat.IS_FOREVER then self._trackedCastAt[spellID] = now end
	local e = self.entries[spellID]
	if tracked.hasCharges then
		-- A charge spell cannot be cast at 0 charges, so a cast while its entry is live means a charge recharged unseen. Restart the recharge from this cast.
		if e and e._source == "isactive" then
			self._activeSince[spellID] = now
			e.startTime = now
			e.endTime   = now + (e.duration or 0)
			e.dObj      = nil
			e._fresh    = true
			p.anchored, p.lastAnchorAt, p.lastAnchorID = p.anchored + 1, now, spellID
			if self:Tracing(spellID) then
				ns.CDM:Print(string.format("[trace] %s ANCHORED (charge cast)", tostring(tracked.name)))
			end
		end
		return
	end
	self._activeSince[spellID] = now
	if e and e._source == "isactive" then
		e.startTime = now
		e.endTime   = now + (e.duration or 0)
		-- The handle describes the cooldown that just ENDED, and the privileged setter accepts an
		-- expired one and renders nothing (no swipe, no number) rather than failing over to numbers.
		-- Drop it so the re-feed uses plain numbers until the next scan hands back a live handle.
		e.dObj      = nil
		e._fresh    = true
		p.anchored, p.lastAnchorAt, p.lastAnchorID = p.anchored + 1, now, spellID
		if self:Tracing(spellID) then
			ns.CDM:Print(string.format("[trace] %s ANCHORED (cast)", tostring(tracked.name)))
		end
	end
end


function Engine:Tracing(spellID)
	return self._traceUntil ~= nil and (not self._traceID or spellID == self._traceID) and ns.CDM ~= nil
end


-- Resolve an "anchor arm" filter to one tracked spellID up front, so the tracer only ever
-- compares numbers on the scan path. A bare number is a spellID, anything else a name.
function Engine:ResolveTraceFilter(text)
	local id = tonumber(text)
	if id then
		local tracked = self.trackedSpells and self.trackedSpells[id]
		if tracked then return id, tracked.name or tostring(id) end
		return nil
	end
	local needle = text:lower()
	local subID, subName
	for spellID, tracked in pairs(self.trackedSpells or {}) do
		local name = tracked.name
		if name then
			local lower = name:lower()
			if lower == needle then return spellID, name end
			if not subID and lower:find(needle, 1, true) then subID, subName = spellID, name end
		end
	end
	return subID, subName
end


-- /cm anchor: one-shot report of the cast->re-anchor pipeline plus live entry ages, to
-- pin down why a parked icon isn't re-anchoring (event dead / secret spellID / gate miss).
function Engine:RunAnchorProbe()
	local cdm = ns.CDM
	if not cdm then return end
	local p = self._probe
	local now = GetTime()
	cdm:Print(string.format("anchor probe: castSeen=%d matched=%d anchored=%d aliasHit=%d",
		p.seen, p.matched, p.anchored, p.aliasHit))
	local okID, lastID = pcall(tostring, p.lastID)
	cdm:Print(string.format("last cast: id=%s secret=%s ago=%s | last anchor: id=%s ago=%s",
		okID and lastID or "?", tostring(p.lastSecret),
		p.lastSeenAt and string.format("%.1fs", now - p.lastSeenAt) or "never",
		tostring(p.lastAnchorID),
		p.lastAnchorAt and string.format("%.1fs", now - p.lastAnchorAt) or "never"))
	for id, e in pairs(self.entries) do
		if e._source == "isactive" then
			local tracked = self.trackedSpells[id]
			cdm:Print(string.format(
				"  %s (id=%d): startAge=%.1f dur=%.1f extRemain=%.1f hasCharges=%s activeSince=%s",
				tostring(e.name), id,
				now - (e.startTime or now), e.duration or 0, (e.endTime or now) - now,
				tostring(tracked and tracked.hasCharges),
				self._activeSince[id]
					and string.format("%.1fs ago", now - self._activeSince[id]) or "nil"))
		end
	end
end


-- A trusted out-of-combat known wins outright, since an observed span can run long from a missed re-anchor or a late ready edge.
function Engine:BestDuration(spellID)
	local k = self.knownDurations[spellID]
	local o = self.observedDurations[spellID]
	if k and k > KNOWN_TRUST_MIN then return k end
	if o then o = LateSpanCap(self, spellID, o) or o end
	if k and o then return (k > o) and k or o end
	return k or o
end


-- Sort ready edges by cooldown start (then spellID) so shared-cooldown siblings are
-- contiguous and the lowest spellID leads its group. Module-level to avoid a per-scan closure.
local function ByReadyEdge(a, b)
	local ea, eb = Engine.entries[a], Engine.entries[b]
	local sa = (ea and ea.startTime) or 0
	local sb = (eb and eb.startTime) or 0
	if sa ~= sb then return sa < sb end
	return a < b
end


-- These sources have their own removal sweep, so the cooldown scan must not prune them: they are absent from its seen set every pass, which reads as "went ready".
local FOREIGN_SOURCE = { test = true, custom = true, offensive = true, buff = true }


-- Remaining time is secret in combat (docs/EXPERIMENTS.md EXP-001/002), so entries key off isActive/isOnGCD and a DurationObject draws the exact swipe.
function Engine:ScanSpells()
	-- Forever's cooldowns are secret in combat like retail's, so it falls through to the retail reader.
	if not ns.Compat.HAS_BLIZZ_CDM and not ns.Compat.IS_FOREVER then
		self:ScanSpellsClassic()
		-- Called straight in, not through ScheduleBuffScan. Its debounce stopped buff entries being created at all on Era.
		self:ScanBuffs()
		return
	end
	if not (C_Spell and C_Spell.GetSpellCooldown) then return end

	self._seenSpells = self._seenSpells or {}
	local seen = self._seenSpells
	wipe(seen)

	local now = GetTime()
	local inCombat = InCombatLockdown()

	for spellID, tracked in pairs(self.trackedSpells) do
		local ok, info = pcall(C_Spell.GetSpellCooldown, spellID)
		-- A Forever category-2 key is a buff ScanBuffs owns. A higher rank's own cooldown must not write onto its entry.
		if ns.Compat.IS_FOREVER and tracked.category == 2 then ok = false end

		-- A multi-charge spell reads isActive only once fully depleted. currentCharges is secret in combat but maxCharges is plain, so it is probed once per tracked-set build and cached.
		local multiCharge = tracked.multiCharge
		if multiCharge == nil then
			multiCharge = false
			if C_Spell.GetSpellCharges then
				local cok, ci = pcall(C_Spell.GetSpellCharges, spellID)
				if cok and type(ci) == "table" and ci.maxCharges and ci.maxCharges > 1 then
					multiCharge = true
				end
			end
			tracked.multiCharge = multiCharge
		end

		---@diagnostic disable-next-line: undefined-field
		local rawActive = ok and info and info.isActive
		---@diagnostic disable-next-line: undefined-field
		local active = rawActive and not info.isOnGCD

		-- Anchor off the GCD-filtered state. The GCD blips every ready spell isActive+isOnGCD, so a stamp from bare isActive survives rotation spam and parks later charge entries at the ready edge.
		if active then
			if not self._activeSince[spellID] then self._activeSince[spellID] = now end
		elseif ok and info then
			self._activeSince[spellID] = nil
			-- Off its own cooldown, not just GCD-blipped, so a later depletion's span can be trusted as a full cooldown.
			if not rawActive then self._seenReady[spellID] = true end
		end

		-- A partial charge use blips isActive for about a GCD with isOnGCD nil, so a multi-charge spell must stay active past CHARGE_TRACK_DELAY before it tracks.
		if multiCharge then
			if active then
				self._chargeOnCdSince[spellID] = self._chargeOnCdSince[spellID] or now
				if now - self._chargeOnCdSince[spellID] < CHARGE_TRACK_DELAY then
					active = false
				end
			else
				self._chargeOnCdSince[spellID] = nil
			end
		end

		if ns.Compat.IS_FOREVER and active and not multiCharge and not self.entries[spellID] then
			local castAt = self._trackedCastAt[spellID]
			local castBorn = castAt ~= nil and now - castAt <= LOCKOUT_WINDOW
			if not castBorn and now - (self._activeSince[spellID] or now) < LOCKOUT_WINDOW then
				active = false
			end
		end

		-- Hold through the GCD-masked tail (GCD_MASK_HOLD), but only on a duration learned out of combat. A baseline or the 30s default would park the entry past the real cooldown.
		local gcdHeld = false
		---@diagnostic disable-next-line: undefined-field
		if not active and rawActive and ok and info and info.isOnGCD then
			local e = self.entries[spellID]
			local known = self.knownDurations[spellID]
			if e and e.endTime and known and known > KNOWN_TRUST_MIN then
				local left = e.endTime - now
				if left > 0 and left <= GCD_MASK_HOLD then
					seen[spellID] = true
					gcdHeld = true
				end
			end
		end

		-- /cm anchor arm state tracer. It prints only on transitions and costs one nil-check per spell when disarmed.
		if self._traceUntil then
			if now > self._traceUntil then
				self._traceUntil = nil
				self._traceID = nil
				if ns.CDM then ns.CDM:Print("anchor trace done.") end
			elseif (not self._traceID or spellID == self._traceID)
				and (rawActive or self.entries[spellID] or self._traceState[spellID]) then
				local st = (rawActive and "A" or "a")
					.. ((ok and info and info.isOnGCD) and "G" or "g")
					.. (active and "V" or "v")
					.. (self.entries[spellID] and "E" or "e")
					.. (multiCharge and "M" or "m")
					.. (gcdHeld and "H" or "h")
				if st ~= self._traceState[spellID] then
					self._traceState[spellID] = st
					local e2 = self.entries[spellID]
					if ns.CDM then
						ns.CDM:Print(string.format("[trace] %s %s startAge=%s activeSince=%s",
							tostring(tracked.name or spellID), st,
							e2 and string.format("%.1f", now - (e2.startTime or now)) or "-",
							self._activeSince[spellID]
								and string.format("%.1f", now - self._activeSince[spellID]) or "-"))
					end
				end
			end
		end

		if active then
			seen[spellID] = true

			local dObj
			if multiCharge and C_Spell.GetSpellChargeDuration then
				local cok, cd = pcall(C_Spell.GetSpellChargeDuration, spellID, true)
				if cok then dObj = cd end
			end
			if not dObj and C_Spell.GetSpellCooldownDuration then
				local dok, d = pcall(C_Spell.GetSpellCooldownDuration, spellID, true)
				if dok then dObj = d end
			end
			if not dObj and tracked.hasCharges and C_Spell.GetSpellChargeDuration then
				local cok, cd = pcall(C_Spell.GetSpellChargeDuration, spellID, true)
				if cok then dObj = cd end
			end

			-- Numbers are readable only out of combat, so learn the talent and haste adjusted duration here for in-combat extrapolation.
			if not inCombat and dObj then
				self:LearnDuration(spellID, dObj)
			end

			local existing = self.entries[spellID]
			if not existing then
				local cat = tracked.category or 0
				-- Position-extrapolation ladder: longer of learned/observed > baseline > 30s.
				local duration = self:BestDuration(spellID)
					or self.baselineDurations[spellID]
					or 30
				local startTime = self._activeSince[spellID] or now
				-- An anchor so old the cooldown would already be over carries no information, so anchor at discovery and let the icon make one full travel.
				if startTime + duration <= now then startTime = now end
				self.entries[spellID] = {
					spellID   = spellID,
					name      = tracked.name,
					icon      = tracked.icon,
					startTime = startTime,
					duration  = duration,
					endTime   = startTime + duration,
					laneIndex = self:ResolveLaneIndex(spellID, cat),
					barIndex  = self:ResolveBarIndex(spellID, cat),
					category  = cat,
					dObj      = dObj,
					-- Trust the span for learning only if we saw this spell ready first.
					_fresh    = self._seenReady[spellID] or false,
					-- On Forever the blip check counts from _activeSince, so the LOCKOUT_WINDOW wait is not counted twice.
					_bornAt   = (ns.Compat.IS_FOREVER and not multiCharge) and (self._activeSince[spellID] or now) or now,
					_source   = "isactive",
				}
				if self:Tracing(spellID) then
					ns.CDM:Print(string.format("[trace] %s ENTRY CREATED start=%.1fs-ago dur=%.1f",
						tostring(tracked.name), now - startTime, duration))
				end
			else
				-- A re-anchor drops the handle, so re-attaching one must force a re-feed. The render frames key on startTime, which the re-anchor already consumed.
				if dObj and not existing.dObj then
					existing._feedGen = (existing._feedGen or 0) + 1
				end
				existing.dObj = dObj or existing.dObj
				-- A duration learned after the entry was born replaces the stale guess. Keep startTime and correct only the span.
				local learned = self:BestDuration(spellID)
				if learned and existing.duration ~= learned then
					existing.duration = learned
					existing.endTime  = existing.startTime + learned
				end
			end
		end
	end

	-- A loading screen briefly reports every cooldown as not active, so pops are suppressed in the blackout window and an implausibly large batch stays silent.
	local blackout = self._loadingScreen or now < (self._readyBlackoutUntil or 0)

	self._readyEdges = self._readyEdges or {}
	local edges = self._readyEdges
	wipe(edges)
	for spellID, entry in pairs(self.entries) do
		if not FOREIGN_SOURCE[entry._source] and entry.kind ~= "item" and not seen[spellID] then
			-- A hidden spell stays out of the sweep and dedupe, or a hidden sibling could suppress a visible one. Its entry is cleared, not popped.
			if not blackout and not self:IsSpellVisible(spellID, entry.category) then
				self.entries[spellID] = nil
			else
				edges[#edges + 1] = spellID
			end
		end
	end
	-- Forever has Cold Snap and Preparation, which end several cooldowns in one scan by design, so it skips the backstop like the Classic scan does.
	local massVanish = not ns.Compat.IS_FOREVER and #edges > READY_MAX_POPS_PER_SCAN

	-- One ability tracked under two spellIDs ends both edges in one scan. Collapse siblings to the lowest spellID before box routing, since a per-box check cannot see a cross-box pair.
	if not blackout and not massVanish and #edges > 1 then
		local addon = ns.CDM
		local g = addon and addon.db and addon.db.profile.global
		if g and g.detectSharedCD then
			table.sort(edges, ByReadyEdge)
			local w = 0
			for r = 1, #edges do
				local id = edges[r]
				local e  = self.entries[id]
				local dup = false
				if e then
					for k = w, 1, -1 do
						local kept = self.entries[edges[k]]
						-- Tolerance, not equality - sorted ascending, so this stays a monotone bound.
						if not kept or ((e.startTime or 0) - (kept.startTime or 0)) > SHARED_CD_TOL then break end
						if math.abs((e.endTime or 0) - (kept.endTime or 0)) <= SHARED_CD_TOL
							and ns.IsSameSharedCD(e, kept) then
							dup = true
							break
						end
					end
				end
				if dup then
					self.entries[id] = nil
				else
					w = w + 1
					edges[w] = id
				end
			end
			for r = #edges, w + 1, -1 do edges[r] = nil end
		end
	end

	local petGone = PetIsGone()
	for _, spellID in ipairs(edges) do
		if not blackout then
			-- Gate on trackedSpells so a spec swap that de-tracks a mid-cooldown spell drops it silently instead of popping a false ready or learning a partial span.
			local tracked = self.trackedSpells and self.trackedSpells[spellID]
			-- Losing the pet is not its abilities coming off cooldown, and learning a span from one would bank its lifetime as the cooldown length.
			if tracked and petGone and tracked.category == ns.CONST.PET_CATEGORY then tracked = nil end
			local popped = false
			if not massVanish and tracked then
				local e = self.entries[spellID]
				-- Falling edge of the CHARGE_TRACK_DELAY guard. An entry that short was a partial-charge blip, never a real cooldown.
				local blip = e and e._bornAt and (now - e._bornAt) < CHARGE_TRACK_DELAY
				if not blip then
					popped = true
					-- Learn only from a cooldown whose start was seen (_fresh), so the wall-clock span is the real length.
					if e and e._fresh and e._source == "isactive" and e.startTime then
						self:ObserveDuration(spellID, now - e.startTime)
					end
					if ns.ReadyFrames_OnReadyTransition then
						ns.ReadyFrames_OnReadyTransition(spellID, e)
					end
				end
			end
			if self._traceUntil and self._traceState[spellID] and ns.CDM then
				-- age well short of dur on a G state = the cooldown was masked by the GCD, not finished.
				local e = self.entries[spellID]
				ns.CDM:Print(string.format("[trace] %s ENTRY REMOVED (ready edge, popped=%s) age=%s dur=%s",
					tostring(spellID), tostring(popped),
					e and string.format("%.1f", now - (e.startTime or now)) or "-",
					e and string.format("%.1f", e.duration or 0) or "-"))
			end
			self.entries[spellID] = nil
		end
	end

	-- Last, so an aura read that throws can never cost the cooldown scan.
	if ns.Compat.IS_FOREVER then self:ScanBuffs() end
end


-- Bag items poll by itemID via C_Container, equipped trinkets by inventory slot.
function Engine:PollOneItem(itemID, tracked)
	local startTime, duration
	if tracked and tracked.slot then
		if not GetInventoryItemCooldown then return false end
		startTime, duration = GetInventoryItemCooldown("player", tracked.slot)
	elseif C_Container and C_Container.GetItemCooldown then
		startTime, duration = C_Container.GetItemCooldown(itemID)
	else
		return false
	end

	-- Do not suppress on these APIs' third `enable` return: every 0 measured was already
	-- zero-duration, which the checks below drop anyway, and acting on it can hide a real cooldown.

	if not startTime or not duration then return false end
	if duration <= 1.5 then return false end
	if startTime <= 0 then return false end

	local endTime = startTime + duration
	if endTime <= GetTime() then return false end

	self:LearnPlainDuration(ns.CONST.ITEM_ID_BASE + itemID, duration)
	return true, startTime, duration, endTime
end


-- PollAllItems hands a shared cooldown to the FIRST item it meets, so this order decides which potion shows. Module-scope so the 1 Hz poll allocates no comparator closure.
local function ByLastUsedThenID(a, b)
	-- An item that already holds an entry keeps it, or drinking a flask mid-potion-cooldown would displace the potion on screen - swapping the icon mid-countdown and popping a false "ready".
	local ea = Engine.entries[a] ~= nil
	local eb = Engine.entries[b] ~= nil
	if ea ~= eb then return ea end

	local used = Engine.lastUsedSpell
	if used then
		local au = Engine.itemUseSpell[a] == used
		local bu = Engine.itemUseSpell[b] == used
		if au ~= bu then return au end
	end

	-- After a reload there is no cast to rank on, so the persisted owner is all that is left.
	local ra = Engine.restoredOwner[a] or false
	local rb = Engine.restoredOwner[b] or false
	if ra ~= rb then return ra end

	return a < b
end


function Engine:PollAllItems()
	-- Rebuilt every pass rather than latched once: an unrelated trinket cast sets lastUsedSpell, and
	-- a latch would let that starve a potion whose owner has not re-bound yet.
	self:RestoreItemOwner()

	self._seenItems = self._seenItems or {}
	local seen = self._seenItems
	wipe(seen)

	self._itemOrder = self._itemOrder or {}
	local order = self._itemOrder
	wipe(order)
	for itemID in pairs(self.trackedItems) do
		order[#order + 1] = itemID
	end
	table.sort(order, ByLastUsedThenID)

	-- Combat potions share one cooldown, so dedupe by startTime (lowest itemID wins):
	-- one use = one icon and one ready pop, not one per carried potion.
	self._cdSeen = self._cdSeen or {}
	local cdSeen = self._cdSeen
	wipe(cdSeen)

	-- A potion drunk to its last leaves the bags mid-cooldown. Claiming the shared start HERE, ahead
	-- of the carried potions, keeps the icon you actually drank. A trinket you unequipped is not a
	-- use, and neither is a hidden item, so both drop out instead of riding on to a ready pop.
	local now = GetTime()
	for itemID, entry in pairs(self.entries) do
		if entry.kind == "item" and not self.trackedItems[itemID] then
			-- entry.barIndex here, ResolveBarIndex below - the loops split on trackedItems, so no item meets both.
			if entry.category ~= ns.CONST.POTION_CATEGORY
				or not self:IsSpellVisible(itemID, entry.category,
					BarShowsLongCooldowns(entry.barIndex)) then
				self.entries[itemID] = nil
			elseif entry.startTime and (entry.endTime or 0) > now then
				cdSeen[entry.startTime] = true
				seen[itemID] = true
			end
		end
	end

	for _, itemID in ipairs(order) do
		local tracked = self.trackedItems[itemID]
		local active, startTime, duration, endTime = self:PollOneItem(itemID, tracked)
		-- Hidden items stay out of the shared-cooldown dedupe: without this, unticking Show on one
		-- potion blanks the visible potion sharing its cooldown instead of just hiding this one.
		local trackedCat = tracked and (tracked.category or ns.CONST.POTION_CATEGORY)
		local hidden = tracked
			and not self:IsSpellVisible(itemID, trackedCat,
				BarShowsLongCooldowns(self:ResolveBarIndex(itemID, trackedCat)))
		if hidden then
			-- itemIDs overlap the spellID range, so only clear an entry this item actually owns.
			local e = self.entries[itemID]
			if e and e.kind == "item" then self.entries[itemID] = nil end
		elseif tracked and active then
			local existing = self.entries[itemID]
			-- itemIDs overlap the spellID range (5512 is both), so a spell already on this key keeps it
			-- and the shared start must not be consumed on its behalf.
			local blocked = existing ~= nil and existing.kind ~= "item"
			if not blocked then
				if cdSeen[startTime] then
					-- Lost the shared-cooldown dedupe. Drop the entry here rather than leaving it to the
					-- sweep below, which reads an unseen entry as "went ready" and pops it mid-cooldown.
					if existing then self.entries[itemID] = nil end
				else
					cdSeen[startTime] = true
					seen[itemID] = true
					-- Only a cast-confirmed claim is persisted, never a lowest-itemID fallback.
					if self.lastUsedSpell and self.itemUseSpell[itemID] == self.lastUsedSpell then
						SaveItemOwner(itemID, startTime)
					end
					if existing then
						existing.startTime = startTime
						existing.duration  = duration
						existing.endTime   = endTime
					else
						local cat = tracked.category or ns.CONST.POTION_CATEGORY
						self.entries[itemID] = {
							spellID    = itemID,
							itemID     = itemID,
							name       = tracked.name,
							icon       = tracked.icon,
							startTime  = startTime,
							duration   = duration,
							endTime    = endTime,
							laneIndex  = self:ResolveLaneIndex(itemID, cat),
							barIndex   = self:ResolveBarIndex(itemID, cat),
							category   = cat,
							kind       = "item",
							_source    = "item-cooldown",
						}
					end
				end
			end
		end
	end

	local blackout = self._loadingScreen or now < (self._readyBlackoutUntil or 0)
	for itemID, entry in pairs(self.entries) do
		if entry.kind == "item" and not seen[itemID] and not blackout then
			-- An unequipped trinket lingers in trackedItems through the 0.5s rebuild debounce, so silence the pop rather than defer it.
			local tracked = self.trackedItems[itemID]
			local unequipped = tracked and tracked.slot and GetInventoryItemID
				and GetInventoryItemID("player", tracked.slot) ~= itemID
			-- A used-up potion is held above until its cooldown finishes, so it pops under the name
			-- that held the icon. Anything that left inventory another way was dropped up there.
			if not unequipped and ns.ReadyFrames_OnReadyTransition then
				ns.ReadyFrames_OnReadyTransition(itemID, entry)
			end
			self.entries[itemID] = nil
			ClearItemOwner(itemID)
		end
	end
end


local MIXED_ORDER = { 0, 2, 1, 3 }   -- spells, buffs, utility, buff bars
local UNKNOWN_ICON = 134400

-- Pooled across seeds: testDonorCount is the live length, not #testDonors (stale entries linger past it).
local testDonors, testDonorCount = {}, 0

local function AddDonor(name, icon, category)
	testDonorCount = testDonorCount + 1
	local d = testDonors[testDonorCount]
	if not d then d = {}; testDonors[testDonorCount] = d end
	d.name, d.icon, d.category = name, icon, category
end

function Engine:CollectTestDonors(category)
	testDonorCount = 0

	if category == ns.CONST.POTION_CATEGORY or category == ns.CONST.TRINKET_CATEGORY then
		for _, tracked in pairs(self.trackedItems) do
			if tracked.category == category and tracked.name and tracked.name ~= "?" then
				AddDonor(tracked.name, tracked.icon, category)
			end
		end

	elseif category then
		for _, tracked in pairs(self.trackedSpells) do
			if tracked.category == category and tracked.name and tracked.name ~= "?" then
				AddDonor(tracked.name, tracked.icon, category)
			end
		end

	else
		local byCat = {}
		for _, tracked in pairs(self.trackedSpells) do
			if tracked.name and tracked.name ~= "?" then
				local c = tracked.category or 0
				byCat[c] = byCat[c] or {}
				byCat[c][#byCat[c] + 1] = tracked
			end
		end
		local cursor, added = {}, true
		while added do
			added = false
			for _, c in ipairs(MIXED_ORDER) do
				local list = byCat[c]
				local pos = (cursor[c] or 0) + 1
				if list and list[pos] then
					cursor[c] = pos
					AddDonor(list[pos].name, list[pos].icon, c)
					added = true
				end
			end
		end
	end

	if testDonorCount == 0 then
		for _, spellID in ipairs(self.testSpellIDs) do
			local name, icon = GetSpellNameIcon(spellID)
			if name then AddDonor(name, icon, category or 0) end
		end
	end
	return testDonorCount
end


function Engine:StartTestMode()
	local g = ns.CDM.db.profile.global
	local count = math.floor(math.max(1, math.min(20, g.testCount or 6)))
	local first = math.max(1, math.min(600, g.testFirst or 5))
	local last  = math.max(1, math.min(600, g.testLast or 120))

	local typeDef = ns.CONST.TEST_TYPES[1]
	for _, def in ipairs(ns.CONST.TEST_TYPES) do
		if def.value == g.testType then typeDef = def; break end
	end

	-- Flag first: ClearAll ends in a relayout, and ReadyBoxKeepShown reads testActive - a clear with
	-- the flag down hides the box for good.
	self.testActive = true
	if ns.ReadyFrames_ClearAll then ns.ReadyFrames_ClearAll() end
	-- Never wipe() the whole table here: customs have no live source to re-read, so they would be lost for good.
	for id, entry in pairs(self.entries) do
		if entry._source ~= "custom" then self.entries[id] = nil end
	end

	local n    = self:CollectTestDonors(typeDef.category)
	local now  = GetTime()
	local span = (count > 1) and ((last - first) / (count - 1)) or 0
	local visible = 0

	for i = 1, count do
		local id    = ns.CONST.TEST_ID_BASE + i
		local dur   = first + span * (i - 1)
		local donor = (n > 0) and testDonors[((i - 1) % n) + 1] or nil
		local cat   = typeDef.category or (donor and donor.category) or MIXED_ORDER[((i - 1) % 4) + 1]

		-- No dObj and no itemID keeps test entries off the secret-value path, so the demo renders the same on every flavor.
		self.entries[id] = {
			spellID   = id,
			name      = (donor and donor.name) or ("Test " .. typeDef.text .. " " .. i),
			icon      = (donor and donor.icon) or UNKNOWN_ICON,
			startTime = now,
			duration  = dur,
			endTime   = now + dur,
			laneIndex = self:ResolveLaneIndex(id, cat, dur),
			barIndex  = self:ResolveBarIndex(id, cat),
			category  = cat,
			_source   = "test",
			_testDur  = dur,
		}
		if self:IsSpellVisible(id, cat) then visible = visible + 1 end
	end

	-- Only on the edge: a slider drag re-seeds repeatedly and would otherwise spam the warning.
	if visible == 0 and not self._testHiddenWarned then
		ns.CDM:Print(L["Test mode: this category is hidden in Filters, so nothing will show."])
	end
	self._testHiddenWarned = visible == 0
end


function Engine:StopTestMode()
	self.testActive = false
	for spellID, entry in pairs(self.entries) do
		if entry._source == "test" then
			self.entries[spellID] = nil
		end
	end
	if ns.ReadyFrames_ClearAll then ns.ReadyFrames_ClearAll() end
	-- No scan ran during the test, so a stamp whose cooldown should be over may only see a wand lock now, and would read as a long-active cooldown.
	if ns.Compat.IS_FOREVER then
		local now = GetTime()
		for id, at in pairs(self._activeSince) do
			local d = self:BestDuration(id) or self.baselineDurations[id]
			if d and at + d <= now then self._activeSince[id] = nil end
		end
	end
	-- Repopulate now, since the 1 Hz sweep would leave the lanes empty for up to a second after the test.
	self:ScanSpells()
	-- Rebuild, do not just poll: DeferredItemRebuild clears its pending flag before the testActive bail, so anything looted or drunk during the test was swallowed and trackedItems is stale until an unrelated bag event.
	self:BuildTrackedItems()
	self:PollAllItems()
	if ns.Options_InvalidateFilterLists then ns.Options_InvalidateFilterLists() end
	self:RebuildOffensiveEntries()
	self:ScanOffensives()
end


-- Fabricated from the user's duration, so no dObj: the render path stays clear of the secret-value pipeline.
function Engine:FireCustomCooldown(def, now)
	if not (def and def.id) then return end
	local dur = (def.durationMs or 0) / 1000
	if dur <= 0 then return end
	now = now or GetTime()
	local cat = ns.CONST.CUSTOM_CATEGORY
	local e = self.entries[def.id]
	if not e then
		e = {}
		self.entries[def.id] = e
	end
	e.spellID   = def.id
	e.name      = def.name
	e.icon      = def.icon
	e.startTime = now
	e.duration  = dur
	e.endTime   = now + dur
	e.category  = cat
	e.laneIndex = self:ResolveLaneIndex(def.id, cat)
	e.barIndex  = self:ResolveBarIndex(def.id, cat)
	e._source   = "custom"
end


-- Holds def refs, not ids, so a live duration edit is honored at fire time.
local customSpellTriggers = {}
local customAuraTriggers  = {}

function Engine:RebuildCustomTriggers()
	wipe(customSpellTriggers)
	wipe(customAuraTriggers)
	local addon = ns.CDM
	local store = addon and addon.db and addon.db.profile.customCooldowns
	if not (store and store.defs) then return end
	for _, def in pairs(store.defs) do
		if def.enabled ~= false and def.triggerID and def.durationMs then
			local tbl = (def.triggerType == "aura") and customAuraTriggers or customSpellTriggers
			local list = tbl[def.triggerID]
			if not list then list = {}; tbl[def.triggerID] = list end
			list[#list + 1] = def
		end
	end
end


function Engine:HasCustomAuraTriggers()
	return next(customAuraTriggers) ~= nil
end


-- The ScanSpells prune skips customs, so a profile switch has to clear the live ones by hand.
-- Clearing the aura prev set makes the next scan re-seed instead of false-firing on buffs already up.
function Engine:ClearCustomEntries()
	for id, entry in pairs(self.entries) do
		if entry._source == "custom" then self.entries[id] = nil end
	end
	self._customAuraPrev = nil
end


function Engine:ForgetCustom(id)
	self.entries[id] = nil
end


function Engine:FireCustomSpellTrigger(spellID)
	local defs = customSpellTriggers[spellID]
	if not defs then return end
	local now = GetTime()
	for i = 1, #defs do
		self:FireCustomCooldown(defs[i], now)
	end
end


-- A nil prev set means the first scan only seeds, so a buff already up at login is not a false gained-edge.
function Engine:ScanCustomAuras()
	if not next(customAuraTriggers) then return end
	if (ns.Compat.IS_RETAIL or ns.Compat.IS_FOREVER) and (InCombatLockdown() or not pcall(GetPlayerBuff, 1)) then return end
	-- Loading screens briefly report no auras. Skip WITHOUT touching prev, so a buff that survived
	-- the zone is not seen as a fresh gained-edge when it reappears.
	if self._loadingScreen or GetTime() < (self._readyBlackoutUntil or 0) then return end
	local prev = self._customAuraPrev
	local seen = self._customAuraSeen or {}
	self._customAuraSeen = seen
	for k in pairs(seen) do seen[k] = nil end
	local now = GetTime()
	local i = 1
	local unreadable = false
	while true do
		local present, _, spellID = GetPlayerBuff(i)
		if not present then break end
		if spellID then
			local defs = customAuraTriggers[spellID]
			if defs then
				seen[spellID] = true
				if prev and not prev[spellID] then
					for k = 1, #defs do self:FireCustomCooldown(defs[k], now) end
				end
			end
		else
			unreadable = true
		end
		i = i + 1
	end

	prev = prev or {}
	self._customAuraPrev = prev
	-- A pass with an unreadable buff in it proves nothing about what fell off, so only a fully readable pass may say a buff is gone.
	if not unreadable then
		for k in pairs(prev) do prev[k] = nil end
	end
	for k in pairs(seen) do prev[k] = true end
end


-- ScanCustomAuras skips combat on the retail engine, so a buff gained mid-fight never enters prev. Fold what is up into prev without firing, or the next scan fires the custom late.
function Engine:ReseedCustomAuras()
	if not next(customAuraTriggers) then return end
	if (ns.Compat.IS_RETAIL or ns.Compat.IS_FOREVER) and (InCombatLockdown() or not pcall(GetPlayerBuff, 1)) then return end
	local prev = self._customAuraPrev or {}
	self._customAuraPrev = prev
	local i = 1
	while true do
		local present, _, spellID = GetPlayerBuff(i)
		if not present then break end
		if spellID and customAuraTriggers[spellID] then prev[spellID] = true end
		i = i + 1
	end
end


function Engine:ArmAuraCapture(onCapture)
	-- The retail engine's player aura read throws while auras are secret, and a capture armed without its snapshot would take a buff already up
	if (ns.Compat.IS_RETAIL or ns.Compat.IS_FOREVER) and (InCombatLockdown() or not pcall(GetPlayerBuff, 1)) then return false end
	local snap = self._auraCaptureSnap or {}
	self._auraCaptureSnap = snap
	for k in pairs(snap) do snap[k] = nil end
	local i = 1
	while true do
		local present, _, spellID = GetPlayerBuff(i)
		if not present then break end
		if spellID then snap[spellID] = true end
		i = i + 1
	end
	self._auraCaptureCb = onCapture
	self._auraCaptureArmed = true
	return true
end

function Engine:CancelAuraCapture()
	self._auraCaptureArmed = false
	self._auraCaptureCb = nil
end

function Engine:PollAuraCapture()
	if not self._auraCaptureArmed then return end
	-- The retail engine's player aura read throws while auras are secret, so a capture armed before the pull reads nothing until it ends
	if (ns.Compat.IS_RETAIL or ns.Compat.IS_FOREVER) and (InCombatLockdown() or not pcall(GetPlayerBuff, 1)) then return end
	local snap = self._auraCaptureSnap
	local i = 1
	while true do
		local present, name, spellID, duration, icon = GetPlayerBuff(i)
		if not present then break end
		if spellID and not (snap and snap[spellID]) then
			local cb = self._auraCaptureCb
			self:CancelAuraCapture()
			if cb then cb(spellID, name, icon, duration) end
			return
		end
		i = i + 1
	end
end


-- A wand shot makes every ready spell read active for 1.0s. The shot's own scan lands inside that read and the 1 Hz sweep hits the gap before the next shot too rarely, so a ready or GCD read is caught here per tick to restart the LOCKOUT_WINDOW wait.
function Engine:DropBrokenWaits()
	local now = GetTime()
	for spellID in pairs(self._activeSince) do
		local tracked = self.trackedSpells[spellID]
		local castAt = self._trackedCastAt[spellID]
		if tracked and tracked.category ~= 2 and not tracked.multiCharge and not self.entries[spellID]
			and not (castAt and now - castAt <= LOCKOUT_WINDOW) then
			local ok, info = pcall(C_Spell.GetSpellCooldown, spellID)
			if ok and info and (not info.isActive or info.isOnGCD) then
				self._activeSince[spellID] = nil
			end
		end
	end
end

-- No event fires when a cooldown runs out and a wand shot hides the ready read for 1.0s, so an overdue entry is read every tick and scanned at once, as a deferred scan can land in the next lock.
function Engine:ScanOverdueEntries(now)
	for spellID, e in pairs(self.entries) do
		if e._source == "isactive" and e.endTime and now >= e.endTime then
			local ok, info = pcall(C_Spell.GetSpellCooldown, spellID)
			if ok and info and (not info.isActive or info.isOnGCD) then
				self:ScanSpells()
				return
			end
		end
	end
end

local tickNow, tickBlackout = 0, false

-- Customs have no cooldown-API edge, so the tick owns their ready pop. It runs in Test Mode too, because customs
-- survive the demo and would otherwise pop stale the moment it ends.
local function TickCustoms()
	if tickBlackout then return end
	local self = Engine
	for id, entry in pairs(self.entries) do
		if entry._source == "custom" and entry.endTime and tickNow >= entry.endTime then
			if ns.ReadyFrames_OnReadyTransition then
				ns.ReadyFrames_OnReadyTransition(id, entry)
			end
			self.entries[id] = nil
		end
	end
end

-- Forever pauses the buff scan for a whole fight, so nothing else retires a buff whose timer ran out.
local function TickForeverBuffs()
	if tickBlackout or not (ns.Compat.IS_FOREVER and InCombatLockdown()) then return end
	local self = Engine
	for id, entry in pairs(self.entries) do
		if entry._source == "buff" and entry.endTime and tickNow >= entry.endTime then
			-- Dead-ness may read secret on this engine, and a boolean test on a secret boolean throws.
			local dead = PlainOrNil(UnitIsDeadOrGhost("player"))
			if not entry._inferred and not entry.buffSpellID and not RankBuffEndsQuietly(entry, id) and not dead
				and self:IsSpellVisible(id, 2) and ns.ReadyFrames_OnReadyTransition then
				ns.ReadyFrames_OnReadyTransition(id, entry)
			end
			self.entries[id] = nil
		end
	end
end

-- Run ahead of the Test Mode step. No scan runs during a test, so a wait begun before it could complete at StopTestMode's rescan.
local function TickBrokenWaits()
	if ns.Compat.IS_FOREVER then Engine:DropBrokenWaits() end
end

local function TickTestMode()
	local self = Engine
	local loop = ns.CDM.db.profile.global.testLoop ~= false
	local remaining = 0
	for spellID, entry in pairs(self.entries) do
		if entry._source == "test" then
			if entry.endTime and tickNow >= entry.endTime then
				if ns.ReadyFrames_OnReadyTransition then
					ns.ReadyFrames_OnReadyTransition(spellID, entry)
				end
				if loop then
					local dur = entry._testDur or entry.duration or 30
					entry.startTime = tickNow
					entry.duration  = dur
					entry.endTime   = tickNow + dur
					remaining = remaining + 1
				else
					self.entries[spellID] = nil
				end
			else
				remaining = remaining + 1
			end
		end
	end
	-- With looping off the demo drains, and a stuck testActive would keep the real scans suspended. Toggle outside the loop - StopTestMode rescans.
	if remaining == 0 then
		ns.CDM:ToggleTestMode()
	end
end

local function TickOffensivePops()
	Engine:FlushOffensivePops()
end

local function TickOverdue()
	if ns.Compat.IS_FOREVER and not tickBlackout then Engine:ScanOverdueEntries(tickNow) end
end

-- A 1 Hz safety net for edges no event reports. A full scan every tick allocated ~400 tables a second at 40 spells, and the item and Offensives polls sit on other ticks to avoid a hitch.
local function TickScans()
	local self = Engine
	self._scanCounter = (self._scanCounter or 0) + 1
	if self._scanCounter == 5 then
		self:PollAllItems()
	elseif self._scanCounter == 8 then
		self:ScanOffensives()
	elseif self._scanCounter >= 10 then
		self._scanCounter = 0
		self:ScanSpells()
	end
end

-- Each step is protected alone, so one that throws every tick cannot starve the steps after it or the drawing.
local function Step(fn)
	xpcall(fn, ns.ReportError)
end

function Engine:Tick()
	self._tickCount = self._tickCount + 1
	tickNow = GetTime()
	tickBlackout = (self._loadingScreen or tickNow < (self._readyBlackoutUntil or 0)) and true or false
	Step(TickCustoms)
	Step(TickForeverBuffs)
	Step(TickBrokenWaits)
	if self.testActive then
		Step(TickTestMode)
	else
		Step(TickOffensivePops)
		Step(TickOverdue)
		Step(TickScans)
	end
	if ns.Lanes_Refresh then
		for i = 1, 3 do ns.Lanes_Refresh(i) end
	end
	if ns.Bars_Refresh then
		for i = 1, 3 do ns.Bars_Refresh(i) end
	end
end


function Engine:Start(addon)
	self.addon = addon
	self.cooldownViewerFound = (C_CooldownViewer ~= nil
		and type(C_CooldownViewer.IsCooldownViewerAvailable) == "function")

	-- Must run before any polling so the extrapolator has data to use.
	self:LoadPersistedDurations()
	self:LoadBuffMemory()
	self:RebuildCustomTriggers()

	if not self._buildScheduled then
		self._buildScheduled = true
		C_Timer.After(1.5, function()
			self:BuildTrackedSpells()
			self:BuildTrackedItems()
			-- Discovery may land after the Filters page opened, so the settings window repaints its lists.
			if ns.Options_InvalidateFilterLists then
				ns.Options_InvalidateFilterLists()
			end
		end)
	end

	-- Specs and this event exist only on retail and MoP, so spec-less Era and TBC skip it.
	if ns.Compat.GetNumSpecs() and not self.specEventFrame then
		local f = CreateFrame("Frame")
		-- Unit-filtered to the player, since party members' spec changes would needlessly wipe learned durations.
		f:RegisterUnitEvent("PLAYER_SPECIALIZATION_CHANGED", "player")
		f:SetScript("OnEvent", function(_, event)
			if event == "PLAYER_SPECIALIZATION_CHANGED" then
				wipe(self.knownDurations)
				-- In-memory only, so a new spec re-observes a spell going ready before trusting its span, and a shared spell mid-cooldown is not learned short.
				wipe(self._seenReady)
				wipe(self._activeSince)
				-- Re-layer persisted and fallback durations after the wipe, or everything extrapolates from the 30s default until /reload.
				self:LoadPersistedDurations()
				self:BuildTrackedSpells()
				self:BuildTrackedItems()
				if ns.Options_InvalidateFilterLists then
					ns.Options_InvalidateFilterLists()
				end
			end
		end)
		self.specEventFrame = f
	end

	-- Talent changes within a spec alter the tracked set but fire no PLAYER_SPECIALIZATION_CHANGED, so rebuild on trait commits. Login fires a burst, hence the debounce.
	if ns.Compat.HAS_BLIZZ_CDM and not self.traitFrame then
		local f = CreateFrame("Frame")
		f:RegisterEvent("TRAIT_CONFIG_UPDATED")
		f:SetScript("OnEvent", function()
			if self._traitRebuildPending then return end
			self._traitRebuildPending = true
			C_Timer.After(1, function()
				self._traitRebuildPending = false
				self:BuildTrackedSpells()
				if ns.Options_InvalidateFilterLists then
					ns.Options_InvalidateFilterLists()
				end
			end)
		end)
		self.traitFrame = f
	end

	-- Classic's tracked set comes from a spellbook scan, so rebuild on SPELLS_CHANGED, debounced because it fires in bursts.
	if not ns.Compat.HAS_BLIZZ_CDM and not self.spellsChangedFrame then
		local f = CreateFrame("Frame")
		f:RegisterEvent("SPELLS_CHANGED")
		if ns.Compat.IS_FOREVER then f:RegisterEvent("PLAYER_REGEN_ENABLED") end
		f:SetScript("OnEvent", function(_, event)
			if event == "PLAYER_REGEN_ENABLED" and not self._rebuildAfterCombat then return end
			self._rebuildAfterCombat = nil
			if self._spellsRebuildPending then return end
			self._spellsRebuildPending = true
			C_Timer.After(1, function()
				self._spellsRebuildPending = false
				self:BuildTrackedSpells()
				if ns.Options_InvalidateFilterLists then
					ns.Options_InvalidateFilterLists()
				end
			end)
		end)
		self.spellsChangedFrame = f
	end

	-- Pet abilities enter and leave the tracked set with the pet, which no spell or trait event covers. Both events fire in bursts on summon, so debounce.
	if not self.petFrame then
		local function SchedulePetRebuild()
			if self._petRebuildPending then return end
			self._petRebuildPending = true
			C_Timer.After(1, function()
				self._petRebuildPending = false
				self:BuildTrackedSpells()
				if ns.Options_InvalidateFilterLists then
					ns.Options_InvalidateFilterLists()
				end
			end)
		end

		local f = CreateFrame("Frame")
		f:RegisterUnitEvent("UNIT_PET", "player")
		f:RegisterEvent("PET_BAR_UPDATE")
		f:RegisterEvent("PLAYER_REGEN_ENABLED")
		f:SetScript("OnEvent", function(_, event)
			if event == "PLAYER_REGEN_ENABLED" then
				if not self._petRebuildDeferred then return end
				self._petRebuildDeferred = nil
				SchedulePetRebuild()
				return
			end

			local guid = UnitGUID and UnitGUID("pet") or nil
			local count = PetSpellCount()
			-- PET_BAR_UPDATE also fires for autocast and stance toggles, which change no spell.
			if guid == self._petGUID and count == self._petSpellCount then return end

			-- Drop them now: a scan inside the rebuild's debounce window reads the old pet's abilities as not-active while still tracked, which the ready-edge sweep pops as "ready".
			if guid ~= self._petGUID then self:DropPetSpells() end
			self._petGUID, self._petSpellCount = guid, count

			-- Discovery needs a readable base cooldown, which is secret in combat.
			if InCombatLockdown() then
				self._petRebuildDeferred = true
				return
			end
			SchedulePetRebuild()
		end)
		self.petFrame = f
	end

	-- Classic buffs change on UNIT_AURA, not SPELL_UPDATE_COOLDOWN.
	if not ns.Compat.HAS_BLIZZ_CDM and not self.auraEventFrame then
		local f = CreateFrame("Frame")
		f:RegisterUnitEvent("UNIT_AURA", "player")
		f:SetScript("OnEvent", ScheduleBuffScan)
		self.auraEventFrame = f
	end

	if not self.offensiveFrame then
		local f = CreateFrame("Frame")
		f:RegisterUnitEvent("UNIT_AURA", "target")
		f:RegisterEvent("PLAYER_TARGET_CHANGED")
		f:SetScript("OnEvent", function(_, event, unit, updateInfo)
			if Engine._auraProbeUntil then Engine:ProbeAuraUpdate(unit, updateInfo) end

			-- Guided-learn capture runs ahead of the Test Mode and category gates so a one-time bootstrap works whatever the filter state.
			if not ns.Compat.HAS_COMBAT_LOG and Engine._offLearnCast then
				if event == "PLAYER_TARGET_CHANGED" then
					Engine:OnOffLearnTargetChanged()
				else
					Engine:CollectOffLearnAuras(updateInfo)
				end
			end

			if Engine.testActive then return end

			-- Retail reads the aura stream itself: the instance handles stay plain in combat, and they are the only edge signal left now that the combat log is forbidden.
			if not ns.Compat.HAS_COMBAT_LOG then
				if event == "PLAYER_TARGET_CHANGED" then
					Engine:ReseedTargetAuras()
				else
					Engine:HandleTargetAuras(updateInfo)
				end
				return
			end

			if event == "PLAYER_TARGET_CHANGED" then
				-- Not debounced: the combat log already knows what the new target is carrying, so the lane is correct on the same frame as the swap.
				Engine:RebuildOffensiveEntries()
				Engine:ScanOffensives()
				return
			end
			ScheduleOffensiveScan()
		end)
		self.offensiveFrame = f
	end

	-- Its own frame: the addon object's COMBAT_LOG_EVENT_UNFILTERED slot belongs to the swing tracker (UI/Lanes.lua), which registers and unregisters it on demand, so sharing would have the two silently cancel each other.
	if not self.auraLogFrame then
		local f = CreateFrame("Frame")
		f:RegisterEvent("PLAYER_REGEN_ENABLED")
		f:SetScript("OnEvent", function(_, event)
			if event == "PLAYER_REGEN_ENABLED" then
				if not ns.Compat.HAS_COMBAT_LOG then
					Engine:ResolvePendingAuras()
					if Engine._offLearnCast then Engine:FinalizeOffLearn() end
					return
				end
				Engine:ResetAuraLog()
				return
			end
			Engine:HandleAuraLog()
		end)
		self.auraLogFrame = f
	end

	-- The aura frame above is Classic-only, so custom aura triggers need their own always-on listener.
	if not self.customAuraFrame then
		local f = CreateFrame("Frame")
		f:RegisterUnitEvent("UNIT_AURA", "player")
		f:RegisterEvent("PLAYER_REGEN_ENABLED")
		f:SetScript("OnEvent", function(_, event)
			if event == "PLAYER_REGEN_ENABLED" then
				Engine:ReseedCustomAuras()
				return
			end
			if Engine._auraCaptureArmed then Engine:PollAuraCapture() end
			if not Engine:HasCustomAuraTriggers() then return end
			ScheduleCustomAuraScan()
		end)
		self.customAuraFrame = f
	end

	-- Debounced so a burst of cooldown changes collapses into a single scan.
	if not self.spellUpdateFrame then
		local f = CreateFrame("Frame")
		f:RegisterEvent("SPELL_UPDATE_COOLDOWN")
		-- Pet cooldowns have their own event and do not raise SPELL_UPDATE_COOLDOWN.
		f:RegisterEvent("PET_BAR_UPDATE_COOLDOWN")
		f:SetScript("OnEvent", function()
			if Engine.testActive then return end
			ScheduleDeferredScan()
		end)
		self.spellUpdateFrame = f
	end

	-- The scan runs off isActive, so OnTrackedCast only re-anchors the start and an override ID may not match. Debounced because the cast raises SPELL_UPDATE_COOLDOWN a few frames later.
	if not self.castSucceededFrame then
		local f = CreateFrame("Frame")
		f:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
		f:SetScript("OnEvent", function(_, _, unit, castGUID, spellID)
			-- Pet abilities are tracked spells too, but their casts arrive on the "pet" unit.
			local isPlayer = unit == "player"
			if not isPlayer and unit ~= "pet" then return end
			local iss = _G.issecretvalue
			local secret = (iss and iss(spellID)) or false

			-- Recorded ahead of the Test Mode bail: this id is what decides which potion owns the shared cooldown, so a real drink during a test would otherwise leave the wrong potion's icon locked in for the rest of that cooldown.
			if isPlayer and not secret and Engine.itemSpells[spellID] then
				Engine.lastUsedSpell = spellID
			end

			local p = Engine._probe
			p.seen, p.lastSeenAt, p.lastID = p.seen + 1, GetTime(), spellID
			p.lastSecret = secret
			-- Never index a table with a secret spellID (Midnight) - it would not match a plain-number key anyway.
			if not secret then Engine:OnTrackedCast(spellID) end
			if isPlayer and not p.lastSecret then Engine:FireCustomSpellTrigger(spellID) end
			-- Test icons never share a real id, so a cast mid-test only stamps its start for after Stop, and customs stay live.
			if Engine.testActive then return end
			if isPlayer and not p.lastSecret and ns.Compat.IS_FOREVER then Engine:RestartBuffFromCast(spellID, PlainOrNil(castGUID)) end
			if isPlayer and not p.lastSecret and not ns.Compat.HAS_COMBAT_LOG then
				Engine:OnCastForAuras(spellID, GetTime())
				if Engine._offLearnArmed then Engine:OnOffLearnCast(spellID) end
			end
			ScheduleDeferredScan()
		end)
		self.castSucceededFrame = f
	end

	if ns.Compat.IS_FOREVER and not self.castSentFrame then
		local f = CreateFrame("Frame")
		f:RegisterUnitEvent("UNIT_SPELLCAST_SENT", "player")
		f:SetScript("OnEvent", function(_, _, _, target, castGUID)
			-- Cleared first, so a read below that throws cannot pair the last cast's combo points with this one.
			sentGUID, sentTarget, sentPoints = PlainOrNil(castGUID), PlainOrNil(target), nil
			-- Combo points read plain in combat and before the finisher spends them (probed 2026-11-23). They count only for a cast at the enemy targeted, and a secret UnitCanAttack fails open.
			sentPoints = sentTarget and sentTarget == PlainOrNil(UnitName("target")) and PlainOrNil(UnitCanAttack("player", "target")) ~= false
				and PlainOrNil(GetComboPoints("player", "target")) or nil
		end)
		self.castSentFrame = f
	end

	-- Item cooldowns have their own event, which keeps potion icons prompt under the 1 Hz sweep. PollAllItems reads about 5 plain items, so no debounce.
	if not self.bagCooldownFrame then
		local f = CreateFrame("Frame")
		f:RegisterEvent("BAG_UPDATE_COOLDOWN")
		f:SetScript("OnEvent", function()
			if Engine.testActive then return end
			Engine:PollAllItems()
		end)
		self.bagCooldownFrame = f
	end

	-- Rediscover items when the bags change or a trinket slot (13/14) is swapped. BAG_UPDATE_DELAYED already collapses a batch of BAG_UPDATEs.
	if not self.itemRebuildFrame then
		local f = CreateFrame("Frame")
		f:RegisterEvent("BAG_UPDATE_DELAYED")
		f:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
		f:SetScript("OnEvent", function(_, event, slot)
			if event == "PLAYER_EQUIPMENT_CHANGED" and slot ~= 13 and slot ~= 14 then return end
			ScheduleItemRebuild()
		end)
		self.itemRebuildFrame = f
	end

	-- PLAYER_ENTERING_WORLD also clears the flag in case LOADING_SCREEN_DISABLED is missed, or it would stick on and suppress every popup.
	if not self.loadingScreenFrame then
		local f = CreateFrame("Frame")
		f:RegisterEvent("LOADING_SCREEN_ENABLED")
		f:RegisterEvent("LOADING_SCREEN_DISABLED")
		f:RegisterEvent("PLAYER_ENTERING_WORLD")
		f:SetScript("OnEvent", function(_, event)
			if event == "LOADING_SCREEN_ENABLED" then
				Engine._loadingScreen = true
			else
				Engine._loadingScreen = false
				Engine._readyBlackoutUntil = GetTime() + READY_BLACKOUT_GRACE
			end
		end)
		self.loadingScreenFrame = f
	end

	if not self.tickFrame then
		local f = CreateFrame("Frame")
		f._elapsed = 0
		f:SetScript("OnUpdate", function(self2, dt)
			self2._elapsed = self2._elapsed + dt
			if self2._elapsed >= 0.1 then
				self2._elapsed = 0
				Engine:Tick()
			end
		end)
		self.tickFrame = f
	end

end


-- Snapshot the Cooldown Viewer scan the way BuildTrackedSpells reads it, then the live tracked -> entry -> visible chain, so an intermittent missing icon can be READ instead of guessed. Run it out of combat with the target dummy up, once while both icons show and once while one is missing, and diff the two.
function Engine:RunCooldownViewerDump()
	local cdm = ns.CDM
	if not (cdm and cdm.Print) then return end
	if not ns.Compat.HAS_BLIZZ_CDM then
		cdm:Print("cdv dump needs the Cooldown Viewer, which this client does not have.")
		return
	end
	if not (C_CooldownViewer and C_CooldownViewer.GetCooldownViewerCategorySet
		and C_CooldownViewer.GetCooldownViewerCooldownInfo) then
		cdm:Print("C_CooldownViewer is unavailable.")
		return
	end

	local function nameOf(id)
		if not id or id == 0 then return "-" end
		return string.format("%s(%d)", tostring(GetSpellNameIcon(id)), id)
	end

	cdm:Print("|cff00ff00--- Cooldown Viewer rows (what BuildTrackedSpells scans) ---|r")
	-- effectiveID -> the first cooldownID that claimed the trackedSpells key. A later row landing on the same key is the one the dedupe silently drops.
	local claimed = {}
	local collisions = 0
	for category = 0, 3 do
		local ok, ids = pcall(C_CooldownViewer.GetCooldownViewerCategorySet, category)
		if ok and type(ids) == "table" then
			for _, cooldownID in ipairs(ids) do
				local infoOk, info = pcall(C_CooldownViewer.GetCooldownViewerCooldownInfo, cooldownID)
				if infoOk and type(info) == "table" then
					local spellID  = PlainOrNil(info.spellID)
					local override = PlainOrNil(info.overrideSpellID)
					local live
					if spellID and C_Spell and C_Spell.GetOverrideSpell then
						local okL, l = pcall(C_Spell.GetOverrideSpell, spellID)
						if okL then live = PlainOrNil(l) end
					end
					local eff     = spellID and ResolveEffectiveID(info) or nil
					local hidden  = IsHiddenRow(info)
					local skipped = (info.isKnown == false) or hidden

					local tags = ""
					if info.isKnown == false then tags = tags .. " |cffff5555NOT-KNOWN|r" end
					if hidden then tags = tags .. " |cffff5555HIDDEN|r" end
					if eff and not skipped then
						if claimed[eff] then
							collisions = collisions + 1
							tags = tags .. string.format(" |cffff5555COLLIDES w/ cd#%d -> DROPPED|r", claimed[eff])
						else
							claimed[eff] = cooldownID
						end
					end

					cdm:Print(string.format("cat%d cd#%d %s ovr=%s live=%s eff=%s%s",
						category, cooldownID, nameOf(spellID), nameOf(override), nameOf(live),
						nameOf(eff), tags))
				end
			end
		end
	end
	cdm:Print(string.format("Effective-ID collisions this scan: %s",
		collisions == 0 and "|cff00ff00none|r"
		or string.format("|cffff5555%d|r (a DROPPED row never reaches a lane)", collisions)))

	cdm:Print("|cff00ff00--- live tracked -> entry -> visible ---|r")
	local now = GetTime()
	for id, t in pairs(self.trackedSpells) do
		local e = self.entries[id]
		local plain = self:IsSpellVisible(id, t.category)
		local vis = tostring(plain)
		if not plain
			and BarShowsLongCooldowns(self:ResolveBarIndex(id, t.category))
			and self:IsSpellVisible(id, t.category, true) then
			vis = "false (allowed on the long-cooldown bar)"
		end
		if e then
			cdm:Print(string.format("  %s cat=%s lane=%s vis=%s | ENTRY src=%s start=%.1fs-ago dur=%.1f ends-in=%.1f",
				nameOf(id), tostring(t.category), tostring(e.laneIndex), tostring(vis),
				tostring(e._source), now - (e.startTime or now), e.duration or 0, (e.endTime or now) - now))
		else
			cdm:Print(string.format("  %s cat=%s vis=%s | no entry",
				nameOf(id), tostring(t.category), tostring(vis)))
		end
	end
end


function Engine:RunAPIDiagnostic()
	local cdm = ns.CDM
	if not cdm or not cdm.Print then return end

	cdm:Print("===== Engine state =====")
	cdm:Print("Cooldown Viewer found: " .. tostring(self.cooldownViewerFound))
	cdm:Print("Curves built: " .. tostring(self._curvesBuilt))
	cdm:Print("Tracked spells: " .. self:CountTracked())
	local kd = 0
	for _ in pairs(self.knownDurations) do kd = kd + 1 end
	cdm:Print("Known durations: " .. kd)
	cdm:Print("Active entries: " .. self:CountEntries())
	cdm:Print("Test mode: " .. (self.testActive and "ON" or "off"))
	cdm:Print("Tick count: " .. self._tickCount)

	if C_Spell and C_Spell.GetSpellCooldownDuration then
		local probeOk, probe = pcall(C_Spell.GetSpellCooldownDuration, 6603)
		if probeOk and probe then
			cdm:Print("DurationObject methods: " ..
				(probe.IsActive and "IsActive " or "") ..
				(probe.GetTotalDuration and "GetTotal " or "") ..
				(probe.GetRemainingDuration and "GetRemaining " or "") ..
				(probe.EvaluateRemainingDuration and "Evaluate " or ""))
		end
	end
end


function Engine:RunSeedDiagnostic()
	local cdm = ns.CDM
	if not (cdm and cdm.Print) then return end

	cdm:Print("===== Baseline duration seeding =====")
	cdm:Print("GetSpellBaseCooldown present: "
		.. tostring(type(GetSpellBaseCooldown) == "function"))

	local learned, hardcoded, seeded, missing = 0, 0, 0, 0
	local sampleSeeded, sampleMissing = {}, {}
	for spellID, tracked in pairs(self.trackedSpells) do
		if self.knownDurations[spellID] then
			learned = learned + 1
		elseif FALLBACK_DURATIONS[spellID] then
			hardcoded = hardcoded + 1
		elseif self.baselineDurations[spellID] then
			seeded = seeded + 1
			if #sampleSeeded < 10 then
				sampleSeeded[#sampleSeeded + 1] = string.format("%s = %.0fs",
					tostring(tracked.name), self.baselineDurations[spellID])
			end
		else
			missing = missing + 1
			if #sampleMissing < 10 then
				sampleMissing[#sampleMissing + 1] = tostring(tracked.name)
			end
		end
	end

	cdm:Print(string.format(
		"Tracked %d | learned %d | hardcoded %d | API-seeded %d | no baseline %d",
		learned + hardcoded + seeded + missing,
		learned, hardcoded, seeded, missing))
	if #sampleSeeded > 0 then
		cdm:Print("API-seeded samples (sanity-check these against tooltips):")
		for _, s in ipairs(sampleSeeded) do cdm:Print("  " .. s) end
	end
	if #sampleMissing > 0 then
		cdm:Print("No baseline (position uses 30s default until learned):")
		for _, s in ipairs(sampleMissing) do cdm:Print("  " .. s) end
	end

	if seeded > 0 then
		cdm:Print("|cff00ff00Verdict: API seeding works on this client.|r Best read on a class WITHOUT hardcoded fallbacks (anything but Paladin/Mage).")
	elseif missing == 0 then
		cdm:Print("|cffEBB706Verdict: inconclusive here -- every tracked spell already has a learned or hardcoded value. Re-run on another class.|r")
	else
		cdm:Print("|cffff5555Verdict: API produced nothing usable. Hardcoded tables (Route 2) needed for uncovered classes.|r")
	end
end


local function ProbeClassify(issecret, fn, ...)
	if type(fn) ~= "function" then return "no-method" end
	local ok, v = pcall(fn, ...)
	if not ok then return "ERR: " .. tostring(v) end
	if v == nil then return "nil" end
	-- Confirm not-secret before touching v with format/tostring. Without a
	-- detector we cannot, so refuse to risk it.
	if not issecret then return "no-detector" end
	if issecret(v) then return "SECRET" end
	local t = type(v)
	if t == "number" then return string.format("%.3f", v) end
	if t == "boolean" then return tostring(v) end
	if t == "string" then return v end   -- unit tokens are the whole point of probing sourceUnit
	return t
end


local function ProbeDObj(cdm, issecret, label, dObj, stepCurve, linCurve, idCurve)
	if dObj == nil then
		cdm:Print("  " .. label .. ": <no DurationObject returned>")
		return { dObj = false }
	end
	local rec = {
		dObj      = true,
		remaining = ProbeClassify(issecret, dObj.GetRemainingDuration, dObj),
		total     = ProbeClassify(issecret, dObj.GetTotalDuration, dObj),
		isZero    = ProbeClassify(issecret, dObj.IsZero, dObj),
		-- EvaluateRemainingDuration(curve [, modifier]). The modifier is optional and
		-- omitted (passing -1 is rejected with "bad argument #3").
		step      = stepCurve and ProbeClassify(issecret, dObj.EvaluateRemainingDuration, dObj, stepCurve) or "n/a",
		linear    = linCurve  and ProbeClassify(issecret, dObj.EvaluateRemainingDuration, dObj, linCurve) or "n/a",
		identity  = idCurve   and ProbeClassify(issecret, dObj.EvaluateRemainingDuration, dObj, idCurve) or "n/a",
	}
	cdm:Print(string.format("  %s raw : rem=%s  total=%s  isZero=%s", label, rec.remaining, rec.total, rec.isZero))
	cdm:Print(string.format("  %s eval step    : %s", label, rec.step))
	cdm:Print(string.format("  %s eval linear  : %s", label, rec.linear))
	cdm:Print(string.format("  %s eval identity: %s", label, rec.identity))
	return rec
end


local function ProbeUsableNum(s)
	local n = tonumber(s)
	return n ~= nil and n >= 0   -- excludes the -1 eval-default sentinel
end


function Engine:RunCurveProbe()
	local cdm = ns.CDM
	if not (cdm and cdm.Print) then return end

	local issecret = _G.issecretvalue   -- canonical Midnight taint detector
	local inCombat = InCombatLockdown()

	cdm:Print("===== Curve-eval probe =====")
	cdm:Print("In combat: " .. (inCombat and "|cff00ff00YES|r" or "|cffff5555no|r (the real test is IN combat)"))
	cdm:Print("issecretvalue() present: " .. tostring(issecret ~= nil))
	cdm:Print("legend: SECRET=taint-blocked  <number>=usable plain value  ERR=call failed")

	if not (C_Spell and C_Spell.GetSpellCooldownDuration and C_Spell.GetSpellCooldown) then
		cdm:Print("C_Spell cooldown API missing -- cannot probe.")
		return
	end

	self:EnsureCurves()
	local stepCurve = self.readyCurve
	local linCurve  = self.progressCurve

	-- Identity curve (0..600 -> 0..600): if it de-taints, the result is the
	-- remaining time in seconds outright.
	local idCurve
	if C_CurveUtil and C_CurveUtil.CreateCurve and Enum and Enum.LuaCurveType and Enum.LuaCurveType.Linear then
		idCurve = C_CurveUtil.CreateCurve()
		if idCurve then
			idCurve:SetType(Enum.LuaCurveType.Linear)
			idCurve:AddPoint(0, 0)
			idCurve:AddPoint(MAX_DURATION, MAX_DURATION)
		end
	end
	cdm:Print(string.format("Curves built: step=%s linear=%s identity=%s",
		tostring(stepCurve ~= nil), tostring(linCurve ~= nil), tostring(idCurve ~= nil)))

	-- isActive/isOnGCD are not secret-protected (the taint-safe path Skiron uses).
	local onCD = {}
	for spellID, tracked in pairs(self.trackedSpells) do
		local ok, info = pcall(C_Spell.GetSpellCooldown, spellID)
		---@diagnostic disable-next-line: undefined-field
		if ok and info and info.isActive and not info.isOnGCD then
			onCD[#onCD + 1] = { id = spellID, name = tracked.name }
			if #onCD >= 3 then break end
		end
	end

	if #onCD == 0 then
		cdm:Print("|cffff5555No tracked spells on cooldown right now.|r Put a few on CD (in combat) and re-run /cdmaster curvetest.")
	end

	local log = { inCombat = inCombat, hasIssecret = issecret ~= nil, spells = {} }

	for _, s in ipairs(onCD) do
		cdm:Print(string.format("|cffEBB706[%d] %s|r", s.id, tostring(s.name)))

		-- Last untested source: if GetSpellCooldown's start+duration are plain in
		-- combat, the timeline can be exact rather than extrapolated.
		local sc = {}
		local okI, info = pcall(C_Spell.GetSpellCooldown, s.id)
		if okI and info then
			sc.startTime = ProbeClassify(issecret, function() return info.startTime end)
			sc.duration  = ProbeClassify(issecret, function() return info.duration end)
			sc.modRate   = ProbeClassify(issecret, function() return info.modRate end)
			---@diagnostic disable-next-line: undefined-field
			sc.isActive  = ProbeClassify(issecret, function() return info.isActive end)
			---@diagnostic disable-next-line: undefined-field
			sc.isOnGCD   = ProbeClassify(issecret, function() return info.isOnGCD end)
			cdm:Print(string.format("  GetSpellCooldown: start=%s  dur=%s  modRate=%s  isActive=%s  isOnGCD=%s",
				sc.startTime, sc.duration, sc.modRate, sc.isActive, sc.isOnGCD))
		else
			cdm:Print("  GetSpellCooldown: <call failed>")
		end

		local okA, dA = pcall(C_Spell.GetSpellCooldownDuration, s.id)
		local okB, dB = pcall(C_Spell.GetSpellCooldownDuration, s.id, true)
		log.spells[#log.spells + 1] = {
			id = s.id, name = s.name,
			sc = sc,
			A = ProbeDObj(cdm, issecret, "A (id)     ", okA and dA or nil, stepCurve, linCurve, idCurve),
			B = ProbeDObj(cdm, issecret, "B (id,true)", okB and dB or nil, stepCurve, linCurve, idCurve),
		}
	end

	-- Track the four paths separately: each can de-taint independently.
	local oldApiUsable, rawUsable, stepUsable, contUsable = false, false, false, false
	for _, sp in ipairs(log.spells) do
		if type(sp.sc) == "table"
			and ProbeUsableNum(sp.sc.startTime) and ProbeUsableNum(sp.sc.duration) then
			oldApiUsable = true
		end
		for _, v in pairs({ sp.A, sp.B }) do
			if type(v) == "table" then
				if ProbeUsableNum(v.remaining) then rawUsable = true end
				if ProbeUsableNum(v.step) then stepUsable = true end
				if ProbeUsableNum(v.linear) or ProbeUsableNum(v.identity) then contUsable = true end
			end
		end
	end

	cdm:Print("===== Verdict =====")
	if not inCombat then
		cdm:Print("Out of combat -- values are normally readable here, so this is only a baseline. |cffEBB706Re-run IN COMBAT for the real test.|r")
	elseif #onCD == 0 then
		cdm:Print("No data captured (nothing was on cooldown).")
	else
		cdm:Print("Old-API start+dur usable:         " .. tostring(oldApiUsable))
		cdm:Print("Raw DurationObject usable:        " .. tostring(rawUsable))
		cdm:Print("Curve STEP de-taints:             " .. tostring(stepUsable))
		cdm:Print("Curve CONTINUOUS (lin/id) usable: " .. tostring(contUsable))
		if oldApiUsable or rawUsable or contUsable then
			cdm:Print("|cff00ff00A plain remaining-time number IS available in combat -> EXACT timeline possible.|r")
		elseif stepUsable then
			cdm:Print("|cffEBB706Only the step curve de-taints -> ready/not-ready only, no position. Timeline stays extrapolated; option C for exact display.|r")
		else
			cdm:Print("|cffff5555No plain number in combat -> hybrid option C: extrapolated position + native Cooldown widgets.|r")
		end
	end

	if cdm.db and cdm.db.profile then
		cdm.db.profile._curveProbe = log
		cdm:Print("Saved to db.profile._curveProbe (written down for next time).")
	end
end


-- Unlike PetBaseCooldown, which collapses every failure into nil, this keeps a missing API and a secret value apart.
local function PetBaseCooldownDetail(spellID)
	if type(GetSpellBaseCooldown) ~= "function" then return "|cffff5555no-method|r" end
	local ok, cdMS, gcdMS = pcall(GetSpellBaseCooldown, spellID)
	if not ok then return "|cffff5555ERR|r: " .. SafeStr(cdMS) end
	if cdMS == nil then return "nil" end
	local iss = _G.issecretvalue
	if iss and (iss(cdMS) or iss(gcdMS)) then return "|cffff5555SECRET|r" end
	if type(cdMS) ~= "number" then return type(cdMS) end
	return string.format("%.0fms (gcd %s)", cdMS,
		type(gcdMS) == "number" and string.format("%.0fms", gcdMS) or "-")
end


local function PetBookRaw(i, useLegacy)
	if useLegacy then
		local ok, a, b, c = pcall(_G.GetSpellBookItemName, i, _G.BOOKTYPE_PET or "pet")
		if not ok then return "|cffff5555ERR|r: " .. SafeStr(a) end
		return string.format("r1=%s r2=%s r3=%s", SafeStr(a), SafeStr(b), SafeStr(c))
	end
	if not (C_SpellBook and C_SpellBook.GetSpellBookItemType) then return "no-method" end
	local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Pet
	local ok, a, b, c = pcall(C_SpellBook.GetSpellBookItemType, i, bank)
	if not ok then return "|cffff5555ERR|r: " .. SafeStr(a) end
	return string.format("itemType=%s actionID=%s spellID=%s", SafeStr(a), SafeStr(b), SafeStr(c))
end


function Engine:RunPetProbe()
	local cdm = ns.CDM
	if not (cdm and cdm.Print) then return end

	local issecret = _G.issecretvalue
	local yes, no = "|cff00ff00yes|r", "|cffff5555NO|r"
	cdm:Print("===== Pet probe =====")
	cdm:Print("In combat: " .. (InCombatLockdown() and "|cff00ff00YES|r" or "no"))
	cdm:Print("legend: SECRET=taint-blocked  <number>=usable plain value  ERR=call failed")

	local petOut = UnitExists and UnitExists("pet")
	cdm:Print("Pet out: " .. (petOut and yes or no))
	cdm:Print("Pet dead or absent: " .. (PetIsGone()
		and "|cffff5555yes - pet ready pops suppressed|r" or "|cff00ff00no|r"))
	if not petOut then
		cdm:Print("|cffff5555Summon a pet, put an ability on cooldown, then re-run.|r")
	end

	cdm:Print(string.format("APIs: GetSpellBaseCooldown=%s  GetSpellCooldown=%s  GetSpellCooldownDuration=%s",
		type(GetSpellBaseCooldown) == "function" and yes or no,
		(C_Spell and C_Spell.GetSpellCooldown) and yes or no,
		(C_Spell and C_Spell.GetSpellCooldownDuration) and yes or no))

	local hasPetSpells = (C_SpellBook and C_SpellBook.HasPetSpells) or _G.HasPetSpells
	if type(hasPetSpells) ~= "function" then
		cdm:Print("|cffff5555No HasPetSpells on this client -- pet discovery impossible.|r")
		return
	end

	local okCount, numPetSpells, petToken = pcall(hasPetSpells)
	cdm:Print(string.format("HasPetSpells() -> count=%s token=%s",
		okCount and SafeStr(numPetSpells) or "ERR", SafeStr(petToken)))
	if not okCount or type(numPetSpells) ~= "number" or numPetSpells <= 0 then
		cdm:Print("|cffff5555No pet spellbook to enumerate.|r")
		return
	end

	local useLegacy = type(_G.GetNumSpellTabs) == "function" and type(_G.GetSpellBookItemName) == "function"
	cdm:Print(string.format("Branch: %s (the one AddTrackedPetSpells takes)",
		useLegacy and "LEGACY spellbook" or "MODERN C_SpellBook"))

	self:EnsureCurves()
	local onCD, discovered = {}, 0

	for i = 1, numPetSpells do
		cdm:Print(string.format("  [%d] raw: %s", i, PetBookRaw(i, useLegacy)))

		local okItem, spellID, passive = pcall(ReadPetBookItem, i)
		if not okItem then
			cdm:Print("      |cffff5555ReadPetBookItem ERR|r: " .. SafeStr(spellID))
			spellID = nil
		end

		if spellID then
			local name = GetSpellNameIcon(spellID)
			local base = PetBaseCooldownDetail(spellID)
			local cdMS, gcdMS = PetBaseCooldown(spellID)
			local tracks = cdMS and cdMS >= MIN_PET_COOLDOWN_MS and cdMS > (gcdMS or 0) and not passive and name
			if tracks then discovered = discovered + 1 end

			cdm:Print(string.format("      id=%s %s passive=%s baseCD=%s -> %s",
				SafeStr(spellID), SafeStr(name), SafeStr(passive or false), base,
				tracks and "|cff00ff00TRACKED|r" or "|cff888888skipped|r"))

			if C_Spell and C_Spell.GetSpellCooldown then
				local ok, info = pcall(C_Spell.GetSpellCooldown, spellID)
				if not ok then
					cdm:Print("      GetSpellCooldown: |cffff5555ERR|r: " .. SafeStr(info))
				elseif info == nil then
					cdm:Print("      GetSpellCooldown: |cffff5555nil -- pet ids REJECTED|r")
				elseif type(info) ~= "table" then
					cdm:Print("      GetSpellCooldown: " .. SafeStr(info))
				else
					cdm:Print(string.format("      GetSpellCooldown: start=%s dur=%s isActive=%s isOnGCD=%s",
						ProbeClassify(issecret, function() return info.startTime end),
						ProbeClassify(issecret, function() return info.duration end),
						---@diagnostic disable-next-line: undefined-field
						ProbeClassify(issecret, function() return info.isActive end),
						---@diagnostic disable-next-line: undefined-field
						ProbeClassify(issecret, function() return info.isOnGCD end)))
					---@diagnostic disable-next-line: undefined-field
					if info.isActive then
						onCD[#onCD + 1] = { id = spellID, name = name }
					end
				end
			end
		end
	end

	cdm:Print(string.format("Discovery: %d of %d pet book entries would be TRACKED.", discovered, numPetSpells))

	if #onCD == 0 then
		cdm:Print("|cffEBB706No pet ability reads as on cooldown.|r If one IS on cooldown right now, the ids are rejected.")
	end
	for _, s in ipairs(onCD) do
		cdm:Print(string.format("|cffEBB706%s (%s) is on cooldown:|r", SafeStr(s.name), SafeStr(s.id)))
		if C_Spell and C_Spell.GetSpellCooldownDuration then
			local okD, dObj = pcall(C_Spell.GetSpellCooldownDuration, s.id, true)
			ProbeDObj(cdm, issecret, "  dObj", okD and dObj or nil,
				self.readyCurve, self.progressCurve, nil)
		end
	end

	if type(_G.GetPetActionCooldown) == "function" then
		for slot = 1, (_G.NUM_PET_ACTION_SLOTS or 10) do
			local ok, start, duration, enable = pcall(_G.GetPetActionCooldown, slot)
			if ok and PlainOrNil(start) and PlainOrNil(start) ~= 0 then
				cdm:Print(string.format("  GetPetActionCooldown(%d): start=%s dur=%s enable=%s", slot,
					ProbeClassify(issecret, function() return start end),
					ProbeClassify(issecret, function() return duration end),
					ProbeClassify(issecret, function() return enable end)))
			end
		end
	else
		cdm:Print("GetPetActionCooldown: absent on this client.")
	end

	local tracked, live = 0, 0
	for id, t in pairs(self.trackedSpells) do
		if t.category == ns.CONST.PET_CATEGORY then
			tracked = tracked + 1
			if self.entries[id] then live = live + 1 end
		end
	end
	cdm:Print(string.format("CDM state: %d pet spells in the tracked set, %d with a live entry.", tracked, live))
end


function Engine:RunOffensiveProbe()
	local cdm = ns.CDM
	if not (cdm and cdm.Print) then return end

	local issecret = _G.issecretvalue
	cdm:Print("===== Offensive probe =====")
	cdm:Print("In combat: " .. (InCombatLockdown() and "|cff00ff00YES|r" or "|cffff5555no|r"))
	cdm:Print("legend: SECRET=taint-blocked  <number>=usable plain value  ERR=call failed")

	if not (UnitExists and UnitExists("target")) then
		cdm:Print("|cffff5555No target.|r Target a mob, apply a damage-over-time effect, then re-run IN COMBAT.")
		return
	end

	cdm:Print(string.format("C_UnitAuras: GetAuraDataByIndex=%s GetAuraDuration=%s IsAuraFilteredOut=%s",
		tostring(C_UnitAuras ~= nil and C_UnitAuras.GetAuraDataByIndex ~= nil),
		tostring(C_UnitAuras ~= nil and C_UnitAuras.GetAuraDuration ~= nil),
		tostring(C_UnitAuras ~= nil and C_UnitAuras.IsAuraFilteredOutByInstanceID ~= nil)))

	if not (C_UnitAuras and C_UnitAuras.GetAuraDataByIndex) then
		cdm:Print("Legacy client: the UnitAura path is used and every number is plain. Nothing to probe.")
		return
	end

	self:EnsureCurves()

	local found = 0
	for i = 1, 40 do
		local ok, d = pcall(C_UnitAuras.GetAuraDataByIndex, "target", i, "HARMFUL|PLAYER")
		if not ok or not d then break end
		found = found + 1

		cdm:Print(string.format("|cffEBB706[%s] %s|r",
			ProbeClassify(issecret, function() return d.spellId end),
			ProbeClassify(issecret, function() return d.name end)))
		cdm:Print(string.format("  duration=%s expiration=%s applications=%s sourceUnit=%s instanceID=%s",
			ProbeClassify(issecret, function() return d.duration end),
			ProbeClassify(issecret, function() return d.expirationTime end),
			ProbeClassify(issecret, function() return d.applications end),
			ProbeClassify(issecret, function() return d.sourceUnit end),
			ProbeClassify(issecret, function() return d.auraInstanceID end)))

		if C_UnitAuras.IsAuraFilteredOutByInstanceID then
			cdm:Print("  IsAuraFilteredOut(HARMFUL|PLAYER): " .. ProbeClassify(issecret,
				C_UnitAuras.IsAuraFilteredOutByInstanceID, "target", d.auraInstanceID, "HARMFUL|PLAYER"))
		end
		if C_UnitAuras.GetAuraDuration then
			local okD, dObj = pcall(C_UnitAuras.GetAuraDuration, "target", d.auraInstanceID)
			ProbeDObj(cdm, issecret, "aura dObj", okD and dObj or nil,
				self.readyCurve, self.progressCurve, nil)
		end
	end

	-- The whole ours-only filter rests on these two booleans plus the HARMFUL|PLAYER filter, so measure
	-- them against EVERY harmful aura on the target, not just the ones the filter already let through.
	cdm:Print("|cffEBB706--- ours-only filter vs EVERY harmful aura on the target ---|r")
	local nAll, nMine = 0, 0
	for i = 1, 40 do
		local ok, d = pcall(C_UnitAuras.GetAuraDataByIndex, "target", i, "HARMFUL")
		if not ok or not d then break end
		nAll = nAll + 1
		cdm:Print(string.format("  [%s] %s | isHarmful=%s isFromPlayerOrPlayerPet=%s src=%s filteredOut(H|P)=%s",
			ProbeClassify(issecret, function() return d.spellId end),
			ProbeClassify(issecret, function() return d.name end),
			ProbeClassify(issecret, function() return d.isHarmful end),
			ProbeClassify(issecret, function() return d.isFromPlayerOrPlayerPet end),
			ProbeClassify(issecret, function() return d.sourceUnit end),
			C_UnitAuras.IsAuraFilteredOutByInstanceID
				and ProbeClassify(issecret, C_UnitAuras.IsAuraFilteredOutByInstanceID,
					"target", d.auraInstanceID, "HARMFUL|PLAYER")
				or "n/a"))
	end
	for i = 1, 40 do
		local ok, d = pcall(C_UnitAuras.GetAuraDataByIndex, "target", i, "HARMFUL|PLAYER")
		if not ok or not d then break end
		nMine = nMine + 1
	end
	cdm:Print(string.format("HARMFUL=%d  HARMFUL|PLAYER=%d  %s", nAll, nMine,
		nAll > nMine and "|cff00ff00PLAYER filter IS narrowing|r"
		or "|cffff5555PLAYER filter is NOT narrowing - every dot on this target looks like ours|r"))

	if found == 0 then
		cdm:Print("|cffEBB706No harmful auras of ours on the target.|r Apply one and re-run.")
		return
	end

	local discovered = 0
	for _ in pairs(self.trackedOffensives) do discovered = discovered + 1 end
	cdm:Print(string.format("Offensives discovered so far: %d", discovered))

	cdm:Print("Learned lengths (exact = read off the aura, timed = clocked off the combat log):")
	for spellID, dur in pairs(self.auraDurations) do
		cdm:Print(string.format("  exact %s = %.1fs", tostring(GetSpellNameIcon(spellID)), dur))
	end
	for spellID, dur in pairs(self.auraObserved) do
		cdm:Print(string.format("  timed %s = %.1fs", tostring(GetSpellNameIcon(spellID)), dur))
	end
	if not next(self.auraDurations) and not next(self.auraObserved) then
		cdm:Print("  |cffff5555none yet|r - no dot can render until one lands here.")
	end
end
