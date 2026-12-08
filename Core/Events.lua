-- Cooldown data is poll-based (Engine:Tick). Only combat and group-state events live here.
local ADDON_NAME, ns = ...

ns.Events = {}

function ns.Events.Register(addon)
	addon:RegisterEvent("PLAYER_REGEN_DISABLED", function()
		addon.combat = true
		-- Drag tags are a positioning aid, not combat chrome, so every surface re-hides them in combat.
		ns.ForEachSurface("RefreshVisibility")
	end)
	addon:RegisterEvent("PLAYER_REGEN_ENABLED", function()
		addon.combat = false
		ns.ForEachSurface("RefreshVisibility")
	end)

	addon:RegisterEvent("GROUP_ROSTER_UPDATE", function()
		if ns.Lanes_RefreshVisibility then ns.Lanes_RefreshVisibility() end
	end)
end
