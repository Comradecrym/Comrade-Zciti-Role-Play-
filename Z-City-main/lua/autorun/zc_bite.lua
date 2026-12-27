if SERVER then AddCSLuaFile() end

local BITE_RANGE = 85
local BITE_DELAY = 0.8
local BITE_DAMAGE = 40
local BITE_SOUND = "weapons/bite/bite.mp3"

function ZCityBite_Resolve(ent)
    if not IsValid(ent) then return nil end
    if ent:IsPlayer() then return ent end
    if ent:IsRagdoll() and hg and hg.RagdollOwner then
        local ply = hg.RagdollOwner(ent)
        if IsValid(ply) and ply:IsPlayer() then return ply end
    end
    return nil
end

if SERVER then
    util.AddNetworkString("ZCityBite_Request")

    function ZCityBite_Apply(owner, victim)
        if not IsValid(victim) or not victim:Alive() or victim == owner then return end
        if owner:GetPos():Distance(victim:GetPos()) > BITE_RANGE then return end

        local dmginfo = DamageInfo()
        dmginfo:SetDamage(BITE_DAMAGE)
        dmginfo:SetAttacker(owner)
        dmginfo:SetInflictor(owner:GetActiveWeapon() or owner)
        dmginfo:SetDamageType(DMG_SLASH)
        dmginfo:SetDamagePosition(victim:GetPos())
        victim:TakeDamageInfo(dmginfo)

        owner:EmitSound(BITE_SOUND, 75, math.random(95, 105))
    end

    net.Receive("ZCityBite_Request", function(_, ply)
        local victim = ZCityBite_Resolve(net.ReadEntity())
        if not IsValid(ply) or not ply:Alive() or not victim then return end
        if ply.organism and ply.organism.otrub then return end

        local now = CurTime()
        if (ply.ZCityBiteNext or 0) > now then return end

        local toVictim = (victim:GetPos() - ply:GetShootPos()):GetNormalized()
        if ply:GetAimVector():Dot(toVictim) < 0.5 then return end

        ply.ZCityBiteNext = now + BITE_DELAY
        ZCityBite_Apply(ply, victim)
    end)
end

if CLIENT then
    hook.Add("radialOptions", "ZCityBite_Radial", function()
        local ply = LocalPlayer()
        if IsValid(ply) then
            local dbgEnt = ply:GetEyeTrace().Entity
            print("[ZCityBite DBG] alive=", ply:Alive(), " otrub=", tostring(ply.organism and ply.organism.otrub), " ent=", tostring(dbgEnt), " class=", IsValid(dbgEnt) and dbgEnt:GetClass() or "-", " resolved=", tostring(ZCityBite_Resolve(dbgEnt)), " dist=", IsValid(dbgEnt) and ply:GetPos():Distance(dbgEnt:GetPos()) or -1)
        end
        if not IsValid(ply) or not ply:Alive() then return end
        if ply.organism and ply.organism.otrub then return end

        local tr = ply:GetEyeTrace()
        local victim = ZCityBite_Resolve(tr.Entity)
        if not victim or victim == ply or not victim:Alive() then return end
        if ply:GetPos():Distance(victim:GetPos()) > BITE_RANGE then return end

        local target = tr.Entity
        hg.radialOptions[#hg.radialOptions + 1] = {
            [1] = function()
                net.Start("ZCityBite_Request")
                net.WriteEntity(target)
                net.SendToServer()
            end,
            [2] = function()
                return "Укусить"
            end
        }
    end)
end
