if SERVER then
    util.AddNetworkString("ZC_SlitNeckRequest")
end

local function HasAccess(ply)
    if not IsValid(ply) then return false end
    if game.SinglePlayer() then return true end
    if (ply.IsSuperAdmin and ply:IsSuperAdmin())
        or (ply.IsAdmin and ply:IsAdmin()) then
        return true
    end
    if ply.ZCTools_GetAccess then
        local ok, allowed = pcall(ply.ZCTools_GetAccess, ply)
        if ok and allowed then return true end
    end
    return false
end

local function TargetPlayer(ent)
    if not IsValid(ent) then return end
    if ent:IsPlayer() then return ent end
    if ent:IsRagdoll() and hg and hg.RagdollOwner then
        local owner = hg.RagdollOwner(ent)
        if IsValid(owner) and owner:IsPlayer() then return owner end
    end
end

if SERVER then
    local function ClearStaleNeckState(target)
        if not IsValid(target) or not target.ZC_Neck then return end
        target.ZC_Neck = nil
        timer.Remove("ZC_Neck_" .. target:EntIndex())
        target:SetNWBool("ZC_NeckDown", false)
    end

    net.Receive("ZC_SlitNeckRequest", function(_, ply)
        local ent = net.ReadEntity()

        if not HasAccess(ply) then
            return
        end

        local target = TargetPlayer(ent)
        if not IsValid(target) or not target:Alive() then
            return
        end

        local org = target.organism
        if not org then
            return
        end
        org.arterialwounds = org.arterialwounds or {}

        if not isfunction(ZC_NeckSlash) then
            return
        end

        ClearStaleNeckState(target)

        local oldSuicide = target.suiciding
        local oldHit = target.ZC_LastHit
        target.suiciding = true
        target.ZC_LastHit = {
            class = "weapon_melee",
            bullet = false,
            suicide = true,
            melee = true,
            time = CurTime(),
            amount = 50,
        }

        local sev = math.Rand(0.18, 0.95)
        local callOK, ok = pcall(ZC_NeckSlash, target, nil, false, sev)
        if not callOK then
            target.suiciding = oldSuicide
            target.ZC_LastHit = oldHit
            ClearStaleNeckState(target)
        elseif not ok then
            target.suiciding = oldSuicide
            target.ZC_LastHit = oldHit
        else
            timer.Simple(0.25, function()
                if not IsValid(target) or not target:Alive() then return end
                local st = target.ZC_Neck
                if not st or IsValid(target.FakeRagdoll) then return end
                if hg and hg.Fake then
                    pcall(hg.Fake, target, nil, false, true)
                end
                target:SetNWBool("ZC_NeckDown", true)
            end)
        end
    end)
end

if CLIENT then
    if not properties or not properties.Add then return end

    properties.Add("zc_slit_neck", {
        MenuLabel = "Перерезать горло",
        Order = 8,
        MenuIcon = "icon16/cross.png",

        Filter = function(self, ent, ply)
            if not HasAccess(ply) then return false end
            local target = TargetPlayer(ent)
            return IsValid(target) and target:Alive()
        end,

        Action = function(self, ent)
            net.Start("ZC_SlitNeckRequest")
            net.WriteEntity(ent)
            net.SendToServer()
        end,
    })
end
