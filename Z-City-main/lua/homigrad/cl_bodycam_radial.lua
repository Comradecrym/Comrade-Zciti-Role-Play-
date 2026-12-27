if not CLIENT then return end

-- Radial-menu entry for the Axon bodycam. The camera is a wearable item now, so
-- the entry only appears when the player actually has it on.
hook.Add("radialOptions", "zc_bodycam_radial", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    if not ZCBodycam or not ZCBodycam.Config then return end

    local organism = ply.organism or {}
    if organism.otrub then return end
    if hg.GetCurrentCharacter(ply) ~= ply then return end

    local cfg = ZCBodycam.Config
    if cfg.RequireEquippedArmor and type(ZCBodycam.HasEquippedArmor) == "function" then
        local wearing = ZCBodycam.HasEquippedArmor(ply) or
            ZCBodycam.HasEquippedArmor(hg.GetCurrentCharacter(ply) or ply)
        if not wearing then return end
    end

    hg.radialOptions[#hg.radialOptions + 1] = {
        [1] = function()
            RunConsoleCommand(cfg.Command)
        end,
        [2] = function()
            return ply:GetNWBool(cfg.NetworkBool, false) and "Бодикамера: вкл" or "Бодикамера: выкл"
        end
    }
end)
