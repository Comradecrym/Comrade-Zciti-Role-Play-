if SERVER then
    hook.Add("Should Fake Up", "HandcuffsHold", function(ply)
        if ply:GetNetVar("beingHeld") then
            return false
        end
    end)

    hook.Add("Think", "HandcuffsHoldControl", function()
        for i, ply in player.Iterator() do
            if ply:GetNetVar("beingHeld") and ply.organism then
                ply.organism.canmove = false
            end
        end
    end)

    hook.Add("PostPlayerDeath", "HandcuffsHoldReset", function(ply)
        ply:SetNetVar("beingHeld", false)
    end)

    hook.Add("PlayerDisconnected", "HandcuffsHoldReset", function(ply)
        ply:SetNetVar("beingHeld", false)
    end)
end
