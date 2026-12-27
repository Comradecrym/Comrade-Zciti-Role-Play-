if SERVER then AddCSLuaFile() end

-- Replicated ConVars must be registered in both realms. Only the server saves it.
local lightAmount = CreateConVar("hg_lighter_light_amount", "1",
	SERVER and {FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY} or {FCVAR_REPLICATED},
	"Lighter light output multiplier. 0 disables light; 1 is the default soft glow.", 0, 5)

if SERVER then
	util.AddNetworkString("hg_lighter_set_light_amount")
	net.Receive("hg_lighter_set_light_amount", function(_, ply)
		if not IsValid(ply) or not ply:IsAdmin() then return end
		local amount = net.ReadFloat()
		if amount ~= amount or amount == math.huge or amount == -math.huge then return end
		lightAmount:SetFloat(math.Clamp(amount, 0, 5))
	end)

	return
end

hook.Add("PopulateToolMenu", "hg_lighter_settings", function()
	spawnmenu.AddToolMenuOption("Utilities", "Admin", "HGLighterSettings", "Lighter", "", "", function(panel)
		panel:ClearControls()
		panel:Help("Server-wide lighter light output. Only admins can apply changes.")
		panel:Help("0 = no light, 1 = default soft glow. Higher values increase brightness and range. Click Apply to save.")

		local slider = vgui.Create("DNumSlider", panel)
		slider:SetText("Light amount")
		slider:SetMinMax(0, 5)
		slider:SetDecimals(2)
		slider:SetDefaultValue(1)
		slider:SetDark(true)
		slider:SetValue(lightAmount:GetFloat())
		panel:AddItem(slider)

		local apply = panel:Button("Apply light amount")
		apply.DoClick = function()
			local ply = LocalPlayer()
			if not IsValid(ply) or not ply:IsAdmin() then return end
			net.Start("hg_lighter_set_light_amount")
			net.WriteFloat(math.Clamp(slider:GetValue(), 0, 5))
			net.SendToServer()
		end
		apply.Think = function(self)
			local ply = LocalPlayer()
			self:SetEnabled(IsValid(ply) and ply:IsAdmin())
		end
		panel:Help("Server console: hg_lighter_light_amount 1")
	end)
end)
