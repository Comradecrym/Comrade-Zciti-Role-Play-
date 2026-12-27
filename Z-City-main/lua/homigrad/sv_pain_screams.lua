if not SERVER then return end

local Addon = {}
Addon.Volume = 100
Addon.SoundLevel = 325
Addon.IgnoreTypes = bit.bor(DMG_DROWN, DMG_DISSOLVE)
Addon.PainCooldown = 0.1
Addon.LongPhraseCooldown = 1.5
Addon.LowDamageCooldown = 2.5 -- КД для мелкого урона
Addon.LimbHitgroups = {
    [HITGROUP_LEFTARM] = true, [HITGROUP_RIGHTARM] = true,
    [HITGROUP_LEFTLEG] = true, [HITGROUP_RIGHTLEG] = true
}

local disarmTime = CreateConVar("hg_pain_disarm", "0.5", {FCVAR_ARCHIVE, FCVAR_NOTIFY}, "Время блокировки стрельбы при ранении в правую руку (0 = выкл)")

local function GetPitch(ply)
    return ply.VoicePitch or 100
end

local function GetGender(ply)
    if isfunction(ThatPlyIsFemale) then return ThatPlyIsFemale(ply) and "female" or "male" end
    local mdl = string.lower(ply:GetModel() or "")
    return string.find(mdl, "female") ~= nil and "female" or "male"
end

local function PlayPain(ply, ent, hitgroup, damage)
    local class = ply.PlayerClassName
    if class == "Gordon" or class == "furry" or class == "Slugcat" then return end

    local curTime = CurTime()
    local snd
    local canUseLong = not ply.lastLongPhrase or (curTime > ply.lastLongPhrase + Addon.LongPhraseCooldown)

    if class == "Combine" then
        snd = "npc/combine_soldier/pain" .. math.random(1, 3) .. ".wav"
    elseif class == "Metrocop" then
        snd = "npc/metropolice/pain" .. math.random(1, 4) .. ".wav"
    elseif class == "headcrabzombie" then
        snd = "npc/zombie/zombie_pain" .. math.random(1, 3) .. ".wav"
    else
        local gender = GetGender(ply)
        
        if canUseLong then
            if hitgroup == HITGROUP_STOMACH then
                snd = "vo/npc/" .. gender .. "01/hitingut0" .. math.random(1, 2) .. ".wav"
                if math.random(2) == 1 then snd = "vo/npc/" .. gender .. "01/mygut02.wav" end
            elseif hitgroup == HITGROUP_LEFTARM or hitgroup == HITGROUP_RIGHTARM then
                snd = "vo/npc/" .. gender .. "01/myarm0" .. math.random(1, 2) .. ".wav"
            elseif hitgroup == HITGROUP_LEFTLEG or hitgroup == HITGROUP_RIGHTLEG then
                snd = "vo/npc/" .. gender .. "01/myleg0" .. math.random(1, 2) .. ".wav"
            else
                snd = "vo/npc/" .. gender .. "01/pain0" .. math.random(1, 9) .. ".wav"
            end
            ply.lastLongPhrase = curTime
        else
            snd = "vo/npc/" .. gender .. "01/pain0" .. math.random(1, 9) .. ".wav"
        end
    end

    if not snd then return end

    ent:EmitSound(snd, Addon.SoundLevel, GetPitch(ply))
    
    -- Если урон меньше 5, ставим кулдаун 3 секунды, иначе стандартный 0.1
    if damage < 5 and ply.organism.pain < 20 then
        ply.nextPain = curTime + Addon.LowDamageCooldown
    else
        ply.nextPain = curTime + Addon.PainCooldown + 0.3
    end
end

hook.Add("HomigradDamage", "ZCityPainScreams", function(ply, dmgInfo, hitgroup, ent, harm, hitBoxs, inputHole)
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end
    if dmgInfo and (dmgInfo:IsDamageType(Addon.IgnoreTypes) or dmgInfo:GetDamage() <= 0) then return end
    
    local curTime = CurTime()
    local damage = dmgInfo and dmgInfo:GetDamage() or 0
    local dTime = disarmTime:GetFloat()

    if not ply.FakeRagdoll and hitgroup == HITGROUP_CHEST then
        local dmgPos = dmgInfo:GetDamagePosition()
        local eyePos = ply:EyePos()
        if dmgPos.z < eyePos.z - 20 then
            hitgroup = HITGROUP_STOMACH
        end
    end

    if dTime > 0 and hitgroup == HITGROUP_RIGHTARM and damage > 10 then
        ply:SetNWFloat("ZCityDisarmTime", curTime + dTime)
    end

    if hitgroup and (hitgroup == HITGROUP_STOMACH or hitgroup == HITGROUP_CHEST or Addon.LimbHitgroups[hitgroup]) then
        if not ply.nextPain or ply.nextPain < curTime then
            if not (ply.organism and (ply.organism.otrub or ply.organism.holdingbreath)) then
                PlayPain(ply, ent or ply, hitgroup, damage)
            end
        end
    end
end)

hook.Add("PlayerBindPress", "ZCityDisarm_BlockAttack", function(ply, bind, pressed)
    if not pressed or bind ~= "+attack" then return end
    if ply:GetNWFloat("ZCityDisarmTime", 0) > CurTime() then return true end
end)

hook.Add("Think", "ZCityDisarm_CheckWeapon", function()
    for _, ply in ipairs(player.GetAll()) do
        if ply:GetNWFloat("ZCityDisarmTime", 0) > CurTime() then
            local wep = ply:GetActiveWeapon()
            if IsValid(wep) and wep.SetNextPrimaryFire then
                wep:SetNextPrimaryFire(CurTime() + 0.1)
            end
        end
    end
end)