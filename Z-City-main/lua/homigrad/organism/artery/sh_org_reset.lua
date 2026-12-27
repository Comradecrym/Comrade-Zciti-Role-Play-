if SERVER then
    util.AddNetworkString("ZC_OrgResetThoughts")
else
    net.Receive("ZC_OrgResetThoughts", function()
        local lp = LocalPlayer and LocalPlayer() or nil
        if IsValid(lp) then lp.ZC_LastThought = nil end
        if not hg then return end
        hg.notifications = {}
        hg.thoughts = {}
        hg.currentNotification = nil
    end)
end

if SERVER then
    local function OwnerPlayer(org)
        local ply = IsValid(org.owner) and org.owner or nil
        if IsValid(ply) and not ply:IsPlayer() and hg and hg.RagdollOwner then
            local owner = hg.RagdollOwner(ply)
            if IsValid(owner) then ply = owner end
        end
        return IsValid(ply) and ply:IsPlayer() and ply or nil
    end

    hook.Add("Org Clear", "ZC_ArteryOverhaulOrgClear", function(org)
        if type(org) ~= "table" then return end

        org.wounds = {}
        org.arterialwounds = {}
        org.internalBleed = 0
        org.bleed = 0
        org.pain = 0
        org.painadd = 0
        org.avgpain = 0
        org.painUnconscious = false
        org.otrub = false
        org.consciousness = 1
        org.needfake = false
        org.canmove = true
        org.canmovehead = true
        org.fear = 0
        org.fearadd = 0

        for _, key in ipairs({ "larm", "rarm", "lleg", "rleg", "head" }) do
            org[key .. "artery"] = 0
            org[key .. "amputated"] = false
        end
        org.larmartery = 0
        org.rarmartery = 0
        org.llegartery = 0
        org.rlegartery = 0
        org.blood = 5000

        local ply = OwnerPlayer(org)
        if not IsValid(ply) then return end

        ply:SetHealth(100)
        ply:SetNetVar("wounds", {})
        ply:SetNetVar("arterialwounds", {})
        ply.msgs = {}
        ply.thoughtmsgs = {}
        ply.ZC_LastThought = nil
        ply.ZC_SuicideRollAt = nil
        ply.ZC_SuicideRollOK = nil
        ply.ZC_NextHesitate = nil
        ply.ZC_LastHit = nil
        ply.ZC_NoLaunch = nil
        ply.ZC_NeckMute = nil
        ply.ZC_SelfCut = nil
        ply.ZC_SelfCutWM = nil

        net.Start("ZC_OrgResetThoughts")
        net.Send(ply)
    end)
end
