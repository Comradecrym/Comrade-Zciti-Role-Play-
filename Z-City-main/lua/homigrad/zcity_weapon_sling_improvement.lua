if SERVER then
    local function GetSlingConVar()
        if not ConVarExists("hg_slings") then return nil end
        return GetConVar("hg_slings")
    end
    local function AdjustPrimaryLimit(ply)
        local cv = GetSlingConVar()
        if not cv or not cv:GetBool() then return end
        local inv = ply:GetNetVar("Inventory", {})
        if not inv.Weapons or not inv.Weapons["hg_sling"] then return end
        if not ply.weaponInv then return end
        local slot = ply.weaponInv[1]
        if slot and slot.limit < 2 then
            slot.limit = 2
            hg.weaponInv.Sync(ply)
        end
    end
    hook.Add("PlayerSwitchWeapon", "gunsling_switch", function(ply, oldWep, newWep)
        local cv = GetSlingConVar()
        if not cv or not cv:GetBool() then return end
        if not IsValid(oldWep) or not oldWep.ishgweapon then return end
        if oldWep.weaponInvCategory ~= 1 then return end  -- only primaries
        local inv = ply:GetNetVar("Inventory", {})
        if not inv.Weapons or not inv.Weapons["hg_sling"] then return end
        AdjustPrimaryLimit(ply)
        local newIsPrimary = IsValid(newWep) and newWep.ishgweapon and newWep.weaponInvCategory == 1
        if not newIsPrimary then
            local otherPrimary = false
            for _, wep in ipairs(ply:GetWeapons()) do
                if wep ~= oldWep and wep.ishgweapon and wep.weaponInvCategory == 1 then
                    otherPrimary = true
                    break
                end
            end
            if otherPrimary then
                hg.drop(ply, oldWep)
            end
        end
    end)
end