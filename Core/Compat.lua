local ADDON_NAME, ns = ...
local L = ns.L

ns.Compat = {}

-- Forever reports WOW_PROJECT_CAMELOT (nil on every other client) since build 70170, but it runs the retail engine.
ns.Compat.IS_RETAIL  = (WOW_PROJECT_ID == WOW_PROJECT_MAINLINE or WOW_PROJECT_ID == WOW_PROJECT_CAMELOT)
ns.Compat.IS_CLASSIC = (WOW_PROJECT_ID == WOW_PROJECT_CLASSIC)
ns.Compat.IS_TBC     = (WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC)
ns.Compat.IS_MOP     = (WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC)

local _, _, _, tocversion = GetBuildInfo()
ns.Compat.TOC_VERSION = tocversion or 0

-- Forever (1.60.x) is a Vanilla ruleset on the retail engine.
ns.Compat.IS_FOREVER = ns.Compat.TOC_VERSION >= 16000 and ns.Compat.TOC_VERSION < 20000

-- Blizzard's native Cooldown Manager arrived in Midnight 12.0.
ns.Compat.HAS_BLIZZ_CDM = ns.Compat.IS_RETAIL and ns.Compat.TOC_VERSION >= 120000

-- Retail 12.0 and Forever forbid COMBAT_LOG_EVENT_UNFILTERED. Registering it fires ADDON_ACTION_FORBIDDEN, so it cannot be probed for.
ns.Compat.HAS_COMBAT_LOG = not (ns.Compat.IS_FOREVER or (ns.Compat.IS_RETAIL and ns.Compat.TOC_VERSION >= 120000))

-- Classic Offensives needs the combat log, and the retail path has never run on a Vanilla ruleset.
ns.Compat.HAS_OFFENSIVES = not ns.Compat.IS_FOREVER

function ns.Compat.GetSpellCooldown(spellID)
	if C_Spell and C_Spell.GetSpellCooldown then
		local info = C_Spell.GetSpellCooldown(spellID)
		if info then
			return info.startTime, info.duration, info.isEnabled, info.modRate
		end
		return 0, 0, false, 1
	else
		local start, duration, enabled, modRate = GetSpellCooldown(spellID)
		return start, duration, enabled, modRate
	end
end

function ns.Compat.GetNumSpecs()
	-- Return nil (not a truthy 0) on spec-less flavors so bare `if GetNumSpecs()` gates skip them.
	local n = GetNumSpecializations and GetNumSpecializations()
	if n and n > 0 then return n end
end

-- The bare GetSpecialization/GetSpecializationInfo globals are nil on MoP Classic, so read them off C_SpecializationInfo first.
function ns.Compat.GetSpecIndex()
	if C_SpecializationInfo and C_SpecializationInfo.GetSpecialization then
		return C_SpecializationInfo.GetSpecialization()
	end
	if GetSpecialization then return GetSpecialization() end
end

function ns.Compat.GetSpecInfo(index)
	if C_SpecializationInfo and C_SpecializationInfo.GetSpecializationInfo then
		return C_SpecializationInfo.GetSpecializationInfo(index)
	end
	if GetSpecializationInfo then return GetSpecializationInfo(index) end
end

function ns.Compat.FlavorLabel()
	if ns.Compat.IS_FOREVER then return "Forever"            end
	if ns.Compat.IS_RETAIL  then return "Retail (Midnight)" end
	if ns.Compat.IS_CLASSIC then return "Classic Era"        end
	if ns.Compat.IS_TBC     then return "TBC Classic"        end
	if ns.Compat.IS_MOP     then return "MoP Classic"        end
	return "Unknown"
end

local FLAVOR_NAMES = {
	["Forever"]           = L["WoW Forever"],
	["Retail (Midnight)"] = L["Retail (Midnight)"],
	["Classic Era"]       = L["Classic Era"],
	["TBC Classic"]       = L["TBC Classic"],
	["MoP Classic"]       = L["MoP Classic"],
}

function ns.Compat.FlavorName(label)
	local key = label or ns.Compat.FlavorLabel()
	return FLAVOR_NAMES[key] or (key ~= "Unknown" and key) or L["Unknown"]
end
