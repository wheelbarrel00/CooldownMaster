local ADDON_NAME, ns = ...
local L = ns.L

local AceAddon = LibStub("AceAddon-3.0")
local AceDB    = LibStub("AceDB-3.0")

local CDM = AceAddon:NewAddon(ns.CONST.ADDON_NAME, "AceConsole-3.0", "AceEvent-3.0")
ns.CDM = CDM
_G[ns.CONST.ADDON_NAME] = CDM   -- expose globally so `/dump CooldownMaster` works in-game

CDM.version = ns.CONST.VERSION
CDM.lanes = {}
CDM.readyFrames = {}
CDM.barFrames = {}
-- Free-lists for frame reuse (WoW never GC's frames): `lanes`/`readyFrames` hold the
-- active ones, the pools hold every frame ever built so rebuilds reuse not recreate.
CDM.lanePool = {}
CDM.readyFramePool = {}
CDM.barFramePool = {}


ns.DISCORD_URL = "https://discord.gg/vm8K2WfQUE"


function CDM:OnInitialize()
	self.db = AceDB:New(ns.CONST.SV_KEY, { profile = ns.DEFAULTS }, "Default")

	-- In db.char so the spec-to-profile map survives a profile switch. Empty means no auto-switch.
	self.db.char.specProfiles = self.db.char.specProfiles or {}

	self:RunMigrations()

	if next(self.db.profile.classColors) == nil then
		for class, rgb in pairs(ns.CONST.CLASS_COLORS) do
			self.db.profile.classColors[class] = { r = rgb.r, g = rgb.g, b = rgb.b }
		end
	end

	for _, cmd in ipairs(ns.CONST.SLASH_COMMANDS) do
		self:RegisterChatCommand(cmd, "OnSlash")
	end

	-- A profile switch, copy or reset changes what db.profile holds, so rebuild from it.
	self.db.RegisterCallback(self, "OnProfileChanged", "ApplyProfile")
	self.db.RegisterCallback(self, "OnProfileCopied",  "ApplyProfile")
	self.db.RegisterCallback(self, "OnProfileReset",   "ApplyProfile")

	if ns.DataBroker_Init then ns.DataBroker_Init(self) end
end


-- One-time pre-0.3.0 key cleanup. Idempotent - safe to delete in a later major version.
function CDM:MigrateV030()
	local p = self.db and self.db.profile
	if not p then return end

	-- Dead diagnostic key: /cm curvetest writes db.profile._curveProbe for same-session
	-- inspection. Clear it on load so it never ships permanently in saved variables.
	if p._curveProbe ~= nil then p._curveProbe = nil end

	-- Prune empty per-spell override tables an older build persisted just from viewing the
	-- Filters list. They carry no settings.
	if type(p.spellOverrides) == "table" then
		for id, ov in pairs(p.spellOverrides) do
			if type(ov) == "table" and next(ov) == nil then
				p.spellOverrides[id] = nil
			end
		end
	end

	if type(p.filters) == "table" then
		for _, f in pairs(p.filters) do
			if type(f) == "table" then
				if f.defaultReady ~= nil then f.defaultReady = nil end
			end
		end
	end

	if type(p.perSpellRouting) == "table" then
		p.spellOverrides = p.spellOverrides or {}
		for spellID, laneIdx in pairs(p.perSpellRouting) do
			if type(spellID) == "number" and type(laneIdx) == "number" then
				local existing = p.spellOverrides[spellID]
				if type(existing) ~= "table" then
					p.spellOverrides[spellID] = { lane = laneIdx }
				else
					existing.lane = existing.lane or laneIdx
				end
			end
		end
		p.perSpellRouting = nil
	end
end


-- Box Alpha used to fade the icons too, so it is folded into iconAlpha once. The marker is exported, so an import is never folded twice.
function CDM:MigrateReadyBoxAlpha()
	local p = self.db and self.db.profile
	if not p or p.readyAlphaSplit then return end
	if type(p.readyFrames) == "table" then
		for i = 1, 3 do
			local cfg = p.readyFrames[i]
			if type(cfg) == "table" and type(cfg.alpha) == "number" and cfg.alpha < 1 then
				local iconAlpha = type(cfg.iconAlpha) == "number" and cfg.iconAlpha or 1
				cfg.iconAlpha = iconAlpha * cfg.alpha
			end
		end
	end
	p.readyAlphaSplit = true
end


-- A migration that throws on a malformed saved table must not stop the load or the profile switch around it.
function CDM:RunMigrations()
	local ok, err = pcall(self.MigrateV030, self)
	if not ok then ns.ReportError(err) end
	ok, err = pcall(self.MigrateReadyBoxAlpha, self)
	if not ok then ns.ReportError(err) end
end


function CDM:ApplyProfile()
	if next(self.db.profile.classColors) == nil then
		for class, rgb in pairs(ns.CONST.CLASS_COLORS) do
			self.db.profile.classColors[class] = { r = rgb.r, g = rgb.g, b = rgb.b }
		end
	end
	self:RunMigrations()
	-- Learned durations are per-profile. Without this a manual switch runs on the old profile's values until the next zoning.
	if ns.Engine and ns.Engine.LoadPersistedDurations then
		ns.Engine:LoadPersistedDurations()
	end
	if ns.Engine and ns.Engine.ClearCustomEntries then
		ns.Engine:ClearCustomEntries()
	end
	if ns.Engine and ns.Engine.RebuildCustomTriggers then
		ns.Engine:RebuildCustomTriggers()
	end
	-- Offensives track what is already on the target, so they reproject against the new profile at once instead of waiting for a recast.
	if ns.Engine and ns.Engine.RebuildOffensiveEntries then
		ns.Engine:RebuildOffensiveEntries()
	end
	-- The tracked set is spellbook-derived so a profile switch never rebuilds it, which would leave the old profile's buff trackers behind. Reconcile them against the new profile (Classic-gated inside).
	if ns.Engine and ns.Engine.ApplyBuffTracking then
		ns.Engine:ApplyBuffTracking()
	end
	-- After the rebuilds above, so entries they just recreated are routed too.
	if ns.Engine and ns.Engine.ReapplyRouting then
		ns.Engine:ReapplyRouting()
	end
	for i = 1, 3 do
		ns.ForEachSurface("RebuildOne", i)
	end
	ns.ForEachSurface("RefreshUnlockState", self)
	if ns.DataBroker_ApplyProfile then ns.DataBroker_ApplyProfile(self) end
	-- A frame later, so a profile changed from inside a settings window callback redraws once that callback returns
	if ns.Options_Rebuild then
		C_Timer.After(0, function()
			if ns.Options_Rebuild then ns.Options_Rebuild() end
		end)
	end
end


function CDM:OnEnable()
	self:RegisterEvent("PLAYER_LOGIN",          "OnPlayerLogin")
	self:RegisterEvent("PLAYER_ENTERING_WORLD", "OnEnteringWorld")
	-- Specs exist on retail and MoP only. Era and TBC must not register an unknown event.
	if ns.Compat.GetNumSpecs() then
		self:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED", "OnSpecChanged")
	end
end


function CDM:OnPlayerLogin()
	-- Runs once per session, driven from whichever of PLAYER_LOGIN / first PLAYER_ENTERING_WORLD
	-- reaches us first (PLAYER_LOGIN can be missed -- see OnEnteringWorld).
	if self._loginHandled then return end
	self._loginHandled = true

	if self.db.profile.global.firstRun then
		self:Print(ns.Colorize(ns.CONST.HEX.YELLOW,
			L["Welcome! Type /cdmaster to open the options panel."]))
		self.db.profile.global.firstRun = false
	end
	if ns.WhatsNew_OnLogin then ns.WhatsNew_OnLogin() end
	self:ApplySpecProfile()
end


function CDM:ApplySpecProfile()
	if not self.db.char.specProfiles then return end
	local idx = ns.Compat.GetSpecIndex()
	if not idx then return end
	local specID = ns.Compat.GetSpecInfo(idx)
	if not specID then return end
	local target = self.db.char.specProfiles[specID]
	if not target or target == self.db:GetCurrentProfile() then return end
	for _, name in ipairs(self.db:GetProfiles()) do
		if name == target then
			self.db:SetProfile(target)
			return
		end
	end
end


function CDM:OnSpecChanged(_, unit)
	if unit and unit ~= "player" then return end
	self:ApplySpecProfile()
end


function CDM:OnEnteringWorld()
	-- A /reload mid-combat misses PLAYER_REGEN_DISABLED, so seed combat from the
	-- live API before the first visibility pass (the autohide gate reads self.combat).
	self.combat = InCombatLockdown()
	ns.ForEachSurface("Build", self)
	-- Build is idempotent and won't re-evaluate existing lanes, so refresh the
	-- In Instance / In Group gate explicitly on every world enter.
	ns.ForEachSurface("RefreshVisibility")

	if ns.Events and ns.Events.Register and not self._eventsWired then
		ns.Events.Register(self)
		self._eventsWired = true
	end

	-- Idempotent across world enters: Engine:Start reuses the same tick frame.
	if ns.Engine and ns.Engine.Start then
		ns.Engine:Start(self)
	end

	-- AceAddon enables us mid-PLAYER_LOGIN dispatch on a fresh login, so the PLAYER_LOGIN
	-- handler registered in OnEnable can miss its own event. This fires reliably, so run the
	-- once-per-session login work here too (self-guarded, so a real PLAYER_LOGIN is harmless).
	self:OnPlayerLogin()
end


local OFFENSIVE_COMMANDS = {
	["off"] = true, ["offprobe"] = true, ["offlearn"] = true, ["offreset"] = true,
	["auraprobe"] = true, ["auraapi"] = true,
}


function CDM:OnSlash(input)
	input = (input or ""):trim():lower()

	if not ns.Compat.HAS_OFFENSIVES and OFFENSIVE_COMMANDS[input:match("^%a+") or ""] then
		self:Print("Offensive tracking does not run on WoW Forever, so there is nothing to probe, learn or reset.")
		return
	end

	if input == "" or input == "config" or input == "options" then
		if ns.Options_Toggle then ns.Options_Toggle() end

	elseif input == "lock" then
		self.db.profile.global.unlockFrames = false
		self:Print(L["Frames locked."])
		ns.ForEachSurface("RefreshUnlockState", self)
		if ns.Settings then ns.Settings.Redraw() end

	elseif input == "unlock" then
		self.db.profile.global.unlockFrames = true
		self:Print(L["Frames unlocked."])
		ns.ForEachSurface("RefreshUnlockState", self)
		if ns.Settings then ns.Settings.Redraw() end

	elseif input == "test" then
		self:ToggleTestMode()

	elseif input == "reset" then
		-- An open color picker's cancel would otherwise write its old color into the reset profile
		if ns.Settings then ns.Settings.ClosePicker() end
		if ns.BackupProfile then ns.BackupProfile() end
		self.db:ResetProfile()
		self:Print(L["Settings reset to defaults."])

	elseif input == "version" then
		self:Print(string.format(L["Version %1$s on %2$s"], self.version, ns.Compat.FlavorName()))

	elseif input == "whatsnew" or input == "news" then
		if ns.WhatsNew_Show then ns.WhatsNew_Show() end

	elseif input == "api" then
		if ns.Engine and ns.Engine.RunAPIDiagnostic then
			ns.Engine:RunAPIDiagnostic()
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "curvetest" or input == "curveprobe" then
		if ns.Engine and ns.Engine.RunCurveProbe then
			ns.Engine:RunCurveProbe()
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "offprobe" then
		if ns.Engine and ns.Engine.RunOffensiveProbe then
			ns.Engine:RunOffensiveProbe()
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "off" then
		if ns.Engine and ns.Engine.RunOffensiveDump then
			ns.Engine:RunOffensiveDump()
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "off arm" or input:match("^off arm%s") then
		if ns.Compat.HAS_COMBAT_LOG then
			self:Print("off trace is retail-only (Classic offensives run off the combat log, not the cast-driven binder).")
		elseif ns.Engine then
			-- Learning finishes AFTER combat drops, so the default has to outlast the ~6s regen delay.
			local secs = tonumber(input:match("^off arm%s+(%d+)$")) or 45
			if secs < 5 then secs = 5 elseif secs > 180 then secs = 180 end
			ns.Engine._offTraceUntil = GetTime() + secs
			self:Print(string.format("|cff00ff00off trace armed %ds.|r Cast your dot, then let combat drop with the dot still up. Watching CAST / PEND / RENDER / REANCHOR / DROP / BIND / REJECT.", secs))
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "tagprobe" then
		if ns.RunTagProbe then
			ns.RunTagProbe()
		else
			self:Print("Tags not loaded.")
		end

	elseif input == "masque" then
		if not ns.Masque_Report then
			self:Print("Masque module not loaded.")
		else
			local r = ns.Masque_Report()
			if not r.hasMasque then
				self:Print("Masque not detected. Enable Masque (it must load before CooldownMaster), then /reload.")
			else
				self:Print("Masque detected. Groups:")
				for _, s in ipairs({ "lane", "ready", "bar" }) do
					local g = r.groups[s]
					if g then
						local state = g.created and (g.disabled and "registered, disabled in Masque" or "registered")
							or "not created"
						self:Print(("  %s - %s (%d buttons)"):format(g.name, state, g.buttons))
					end
				end
				self:Print("Open Masque and look for CooldownMaster under Skin Settings.")
			end
		end

	elseif input == "auraprobe" then
		if ns.Engine and ns.Engine.ArmAuraInstanceProbe then
			ns.Engine:ArmAuraInstanceProbe()
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "auraapi" then
		if ns.Engine and ns.Engine.RunAuraApiProbe then
			ns.Engine:RunAuraApiProbe()
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "offreset" then
		if ns.Engine and ns.Engine.ResetOffensiveLearning then
			ns.Engine:ResetOffensiveLearning()
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "offlearn" then
		if ns.Compat.HAS_COMBAT_LOG then
			self:Print("Guided offensive learning is retail-only (Classic reads debuffs straight off the combat log).")
		elseif not ns.Engine then
			self:Print("Engine not loaded.")
		elseif ns.Engine.testActive then
			self:Print("Exit Test Mode first, then run /cm offlearn.")
		else
			ns.Engine:StartOffLearn()
			self:Print("|cff00ff00Offensive learn armed.|r Target a dummy, cast ONE dot ability, then STOP and let combat drop (~6s) so I can read what it applied. Repeat for each ability. A /reload or logout cancels it - just run /cm offlearn again. /cm offlearn stop to end.")
		end

	elseif input == "offlearn stop" then
		if ns.Engine and ns.Engine.StopOffLearn then
			ns.Engine:StopOffLearn()
			self:Print("Offensive learn stopped.")
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "items" then
		if ns.Engine and ns.Engine.RunItemDump then
			ns.Engine:RunItemDump()
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "bagscan" then
		if ns.Engine and ns.Engine.RunBagScan then
			ns.Engine:RunBagScan()
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "itemcd" or input:match("^itemcd%s") then
		if ns.Engine and ns.Engine.RunItemCooldownProbe then
			ns.Engine:RunItemCooldownProbe(input:match("^itemcd%s+(%d+)$"))
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "buffs" then
		if ns.Engine and ns.Engine.RunBuffProbe then
			ns.Engine:RunBuffProbe()
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "petprobe" or input == "pettest" then
		if ns.Engine and ns.Engine.RunPetProbe then
			ns.Engine:RunPetProbe()
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "seedtest" then
		if ns.Engine and ns.Engine.RunSeedDiagnostic then
			ns.Engine:RunSeedDiagnostic()
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "anchor" then
		if ns.Engine and ns.Engine.RunAnchorProbe then
			ns.Engine:RunAnchorProbe()
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "anchor arm" or input:match("^anchor arm%s") then
		if not ns.Compat.HAS_BLIZZ_CDM and not ns.Compat.IS_FOREVER then
			-- The tracer lives in the retail ScanSpells loop, so on Era, TBC and MoP arming would print the banner and nothing else.
			self:Print("anchor trace is retail-only (Classic scans real cooldown numbers directly).")
		elseif ns.Engine then
			local rest = input:match("^anchor arm%s+(.-)%s*$") or ""
			local secs = tonumber(rest:match("^%d+"))
			local filter
			if secs then
				filter = rest:match("^%d+%s+(.+)$")
			elseif rest ~= "" then
				filter = rest
			end
			secs = secs or 12
			if secs < 5 then secs = 5 elseif secs > 60 then secs = 60 end

			local traceID, traceName
			if filter then
				traceID, traceName = ns.Engine:ResolveTraceFilter(filter)
				if not traceID then
					self:Print(string.format("no tracked spell matches '%s' - try /cm spells for the list.", filter))
					return
				end
			end
			ns.Engine._traceUntil = GetTime() + secs
			ns.Engine._traceID = traceID
			wipe(ns.Engine._traceState)
			self:Print(string.format(
				"anchor trace armed %ds%s - legend: A/a=isActive G/g=onGCD V/v=active E/e=entry M/m=multiCharge H/h=gcdHold",
				secs, traceName and (" on " .. traceName) or ""))
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "cdv" then
		if ns.Engine and ns.Engine.RunCooldownViewerDump then
			ns.Engine:RunCooldownViewerDump()
		else
			self:Print("Engine not loaded.")
		end

	elseif input == "spells" then
		self:OnSlashSpells()

	elseif input == "haste" then
		self:OnSlashHaste()

	elseif input == "tracking" then
		if ns.Lanes_TrackingReport then ns.Lanes_TrackingReport() end

	elseif input == "debug" then
		local engine = ns.Engine
		if not engine then
			self:Print("Engine not loaded.")
			return
		end
		self:Print("Active entries: " .. engine:CountEntries())
		self:Print("C_CooldownViewer found: " .. tostring(engine.cooldownViewerFound))
		self:Print("Test mode: " .. (engine.testActive and "on" or "off"))
		self:Print("unlockFrames = " .. tostring(self.db.profile.global.unlockFrames))
		for i = 1, 3 do
			local f = self.lanes and self.lanes[i]
			if f then
				local laneCfg = self.db.profile.lanes[i]
				CDM:Print(string.format(
					"Lane %d: anchor=%s x=%s y=%s isDragging=%s",
					i,
					tostring(laneCfg and laneCfg.anchor),
					tostring(laneCfg and laneCfg.x),
					tostring(laneCfg and laneCfg.y),
					tostring(f._isDragging)))
			else
				CDM:Print("Lane " .. i .. ": <not created>")
			end
		end
		-- [cd.time] off draws the swipe with no number, which is a setting and not a bug.
		for i = 1, 3 do
			local laneCfg = self.db.profile.lanes[i]
			local t2 = laneCfg and laneCfg.iconText and laneCfg.iconText[2]
			self:Print(string.format("Lane %d [cd.time] number: %s",
				i, t2 and tostring(t2.enabled) or "n/a"))
		end
		local now = GetTime()
		for uid, e in pairs(engine.entries) do
			local remaining = (e.endTime or now) - now
			if remaining < 0 then remaining = 0 end
			local tracked = engine.trackedSpells and engine.trackedSpells[e.spellID]
			self:Print(string.format("  [%d] %s (id=%s) %.1fs lane=%s dObj=%s charges=%s src=%s fed=%s",
				uid,
				tostring(e.name),
				tostring(e.spellID),
				remaining,
				tostring(e.laneIndex),
				e.dObj ~= nil and "yes" or "NO",
				tracked and tostring(tracked.hasCharges) or "?",
				tostring(e._source),
				tostring(e._cdFedPath)))
			-- The icon extrapolates from dur, so a dur well under the live time above makes it race to the ready edge.
			self:Print(string.format("       dur=%.1f known=%s obs=%s base=%s fresh=%s seenReady=%s",
				e.duration or 0,
				tostring(engine.knownDurations[e.spellID]),
				tostring(engine.observedDurations[e.spellID]),
				tostring(engine.baselineDurations[e.spellID]),
				tostring(e._fresh),
				tostring(engine._seenReady and engine._seenReady[e.spellID])))
		end
		if ns.Compat.IS_FOREVER then
			for name, rec in pairs(engine._buffByName) do
				local learned = {}
				for points, length in pairs(rec.byPoints or {}) do
					learned[#learned + 1] = string.format("%s=%.1fs", tostring(points), tonumber(length) or 0)
				end
				table.sort(learned)
				local parts = {}
				if rec.variable then parts[1] = "length varies" end
				if #learned > 0 then
					parts[#parts + 1] = "by combo points " .. table.concat(learned, " ")
				elseif rec.variable then
					parts[#parts + 1] = "skipped"
				end
				local note = #parts > 0 and (" (" .. table.concat(parts, ", ") .. ")") or ""
				self:Print(string.format("  cast restarts: %s -> id=%s %.1fs%s", name, tostring(rec.key),
					rec.duration or 0, note))
			end
			local tracked = engine.trackedSpells or {}
			local function BuffLabel(id)
				local t = tracked[id]
				return string.format("%s (%s)", t and tostring(t.name) or "?", tostring(id))
			end
			for id, with in pairs(engine._buffSeenWith) do
				local names = {}
				for other in pairs(with) do names[#names + 1] = BuffLabel(other) end
				self:Print(string.format("  seen beside: %s -> %s", BuffLabel(id),
					#names > 0 and table.concat(names, ", ") or "nothing yet"))
			end
		end

		-- Combat-safe fields only, since currentCharges is secret. A charge spell should track only while usable reads false.
		for spellID, tracked in pairs(engine.trackedSpells or {}) do
			if tracked.hasCharges then
				local cdok, info = pcall(C_Spell.GetSpellCooldown, spellID)
				local uok, usable = pcall(C_Spell.IsSpellUsable, spellID)
				local chok, ch = pcall(C_Spell.GetSpellCharges, spellID)
				local maxC = (chok and type(ch) == "table" and ch.maxCharges) or "?"
				self:Print(string.format("  charge %s (id=%s): isActive=%s onGCD=%s usable=%s maxCharges=%s entry=%s",
					tostring(tracked.name), tostring(spellID),
					tostring(cdok and info and info.isActive),
					tostring(cdok and info and info.isOnGCD),
					tostring(uok and usable),
					tostring(maxC),
					engine.entries[spellID] and "yes" or "no"))
			end
		end

	else
		local compat = ns.Compat
		local offensives = ""
		if compat.HAS_OFFENSIVES then
			offensives = " | offprobe | off" .. (compat.HAS_COMBAT_LOG and "" or " | offlearn") .. " | auraprobe | auraapi | offreset"
		end
		local anchor = (compat.HAS_BLIZZ_CDM or compat.IS_FOREVER) and " | anchor [arm [secs] [spell]]" or " | anchor"
		self:Print("Commands: /cm (or /cdmaster) | lock | unlock | test | reset | version | whatsnew | debug | api | curvetest | seedtest | petprobe"
			.. offensives .. " | tagprobe | masque | items | bagscan | itemcd <id> | buffs" .. anchor
			.. (compat.HAS_BLIZZ_CDM and " | cdv" or "") .. " | spells | haste"
			.. ((compat.IS_RETAIL and not compat.IS_FOREVER) and "" or " | tracking"))
	end
end


function CDM:ToggleTestMode()
	local engine = ns.Engine
	if not engine then
		self:Print("Engine not loaded.")
		return
	end
	if engine.testActive then
		engine:StopTestMode()
	else
		engine:StartTestMode()
	end
	ns.ForEachSurface("RefreshVisibility")
	self:Print(engine.testActive and ("|cff00ff00" .. L["Test mode on."] .. "|r")
		or ("|cffff5555" .. L["Test mode off."] .. "|r"))
end


function CDM:OnSlashSpells()
	local engine = ns.Engine
	if not engine or not engine.trackedSpells then
		self:Print("Engine not started.")
		return
	end

	local list = {}
	for spellID, t in pairs(engine.trackedSpells) do
		table.insert(list, {
			id      = spellID,
			name    = t.name or "?",
			cat     = t.category,
			charges = t.hasCharges,
			cdid    = t.cooldownID,
			base    = engine.knownDurations[spellID]
				or engine.baselineDurations[spellID]
				or 0,
		})
	end
	table.sort(list, function(a, b) return a.name < b.name end)

	self:Print(string.format("===== Tracked spells: %d =====", #list))
	for _, s in ipairs(list) do
		self:Print(string.format(
			"[%d] %s | base=%.1fs | cat=%s | charges=%s | cdID=%s",
			s.id, s.name, s.base or 0, tostring(s.cat),
			tostring(s.charges), tostring(s.cdid)))
	end
end


function CDM:OnSlashHaste()
	local engine = ns.Engine
	local ok, live = pcall(GetHaste)
	if ok then
		self:Print(string.format("Live haste: %s", tostring(live)))
	else
		self:Print("Live haste: <unreadable, likely in combat>")
	end

	self:Print("===== Active entries =====")
	local now = GetTime()
	if engine and engine.entries then
		for spellID, e in pairs(engine.entries) do
			local remaining = (e.endTime or now) - now
			self:Print(string.format(
				"[%d] %s | start=%.1f | dur=%.1f | end=%.1f | rem=%.1fs | lane=%s",
				spellID, e.name or "?",
				e.startTime or 0, e.duration or 0, e.endTime or 0,
				remaining, tostring(e.laneIndex)))
		end
	end
end


function CDM:Print(...)
	print(ns.ChatPrefix() .. table.concat({ tostringall(...) }, " "))
end