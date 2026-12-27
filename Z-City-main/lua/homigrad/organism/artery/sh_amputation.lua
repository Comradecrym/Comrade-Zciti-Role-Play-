if SERVER then
    AddCSLuaFile()
    util.AddNetworkString("ZC_AmpTest")
end

local CFG = {
    TICK              = 0.05,
    SCAN_INTERVAL     = 0.25,

    PAIN_ADD_MAX      = 180,
    PAIN_AVG_MAX      = 95,
    PAIN_RAMP         = 6,

    SOUND_MIN         = 3.0,
    SOUND_MAX         = 6.0,
    SOUND_VOL         = 65,

    WRIGGLE_MIN       = 1.4,
    WRIGGLE_MAX       = 3.0,
    WRIGGLE_FORCE     = 16,
    SIDE_ROLL_FORCE   = 22,
    LEG_ROCK_FORCE    = 28,

    HEAD_STIFFEN_TIME = 1.2,
    HEAD_RELEASE_TIME = 2.5,

    ARM_GETUP_TIME    = 5.0,

    TOURNIQUET_FADE_TIME = 8.0,

    BLOOD_BURST_COUNT = 3,
    BLOOD_BURST_GAP   = 0.3,

    THOUGHT_MIN       = 3.0,
    THOUGHT_MAX       = 6.0,

}

if CLIENT then
    local function ForwardAmp(cmd, args)
        net.Start("ZC_AmpTest")
        net.WriteString(cmd)
        net.WriteTable(args or {})
        net.SendToServer()
    end
    concommand.Add("amputation_test", function(_, _, args) ForwardAmp("test", args) end)
    concommand.Add("amputation_reset", function() ForwardAmp("reset", {}) end)
    return
end

local AUDIO_EXT = { wav = true, mp3 = true, ogg = true, flac = true }
local function IsAudio(name)
    if not name then return false end
    local ext = string.lower(string.GetExtensionFromFilename(name) or "")
    return AUDIO_EXT[ext] == true
end

local function AddRes(path)
    if file.Exists(path, "GAME") then resource.AddSingleFile(path) end
end

local PAIN_SOUNDS = { male = {}, female = {} }
do
    for _, sub in ipairs({ "male", "female" }) do
        local base = "sound/amputation/pain/" .. sub
        for _, f in ipairs(file.Find(base .. "/*", "GAME") or {}) do
            if IsAudio(f) then
                local path = "amputation/pain/" .. sub .. "/" .. f
                AddRes("sound/" .. path)
                table.insert(PAIN_SOUNDS[sub], path)
            end
        end
    end
end

local function Smooth(x)
    x = math.Clamp(x, 0, 1)
    return x * x * (3 - 2 * x)
end

local function Female(ply)
    if ThatPlyIsFemale then
        local ok, res = pcall(ThatPlyIsFemale, ply)
        if ok then return res and true or false end
    end
    local model = string.lower((IsValid(ply) and ply:GetModel()) or "")
    return string.find(model, "female", 1, true) ~= nil
end

local function PickFrom(list, last)
    if not list or #list == 0 then return nil end
    local text
    for _ = 1, 6 do
        text = list[math.random(#list)]
        if text ~= last then break end
    end
    return text
end

local function Say(ply, text)
    if not IsValid(ply) or not text then return end
    if ply.Notify then
        pcall(ply.Notify, ply, text, 0, nil, 1, nil, Color(255, 120, 120, 255))
    else
        ply:PrintMessage(HUD_PRINTCENTER, text)
    end
end

local function PickThought(ply, list)
    local st = IsValid(ply) and ply.ZC_Amp
    local text = PickFrom(list, st and st.lastThought or nil)
    if not text then return end
    if st then st.lastThought = text end
    Say(ply, text)
end

local function StopPainSound(st)
    if not st then return end
    local ent, path = st.painSoundEnt, st.painSoundPath
    if IsValid(ent) and path then
        pcall(ent.StopSound, ent, path)
    end
    st.painSoundEnt = nil
    st.painSoundPath = nil
end

local function PlayPainSound(ply)
    local gender = Female(ply) and "female" or "male"
    local list = PAIN_SOUNDS[gender]
    if not list or #list == 0 then return end
    local path = list[math.random(#list)]
    local ent = IsValid(ply.FakeRagdoll) and ply.FakeRagdoll or ply
    if IsValid(ent) then
        local st = ply.ZC_Amp
        StopPainSound(st)
        pcall(ent.EmitSound, ent, path, CFG.SOUND_VOL, math.random(94, 108))
        if st then
            st.painSoundEnt = ent
            st.painSoundPath = path
        end
    end
end

local function Phys(rag, boneName)
    local b = rag:LookupBone(boneName)
    if not b then return end
    local physBone = rag:TranslateBoneToPhysBone(b)
    if not physBone or physBone < 0 then return end
    local p = rag:GetPhysicsObjectNum(physBone)
    if IsValid(p) then return p end
end

local function Pull(p, target, blend, gain, maxSpeed)
    if not IsValid(p) or not target then return end
    local want = (target - p:GetPos()) * gain
    if want:LengthSqr() > maxSpeed * maxSpeed then
        want = want:GetNormalized() * maxSpeed
    end
    p:Wake()
    p:SetVelocity(LerpVector(blend, p:GetVelocity(), want))
end

local function EmitBloodBurst(rag, boneName)
    if not IsValid(rag) then return end
    local bone = rag:LookupBone(boneName)
    if not bone then return end
    local mat = rag:GetBoneMatrix(bone)
    if not mat then return end
    net.Start("bloodsquirt2")
    net.WriteEntity(rag)
    net.WriteString(boneName)
    net.WriteMatrix(mat)
    net.WriteVector(mat:GetTranslation() + mat:GetAngles():Right() * 6 + mat:GetAngles():Forward() * 1)
    net.WriteVector(mat:GetAngles():Right() * 2 * 1.5)
    net.Broadcast()
end

local LIMBS = {
    larm = { bone = "ValveBiped.Bip01_L_Forearm", side = "L", type = "arm" },
    rarm = { bone = "ValveBiped.Bip01_R_Forearm", side = "R", type = "arm" },
    lleg = { bone = "ValveBiped.Bip01_L_Calf",    side = "L", type = "leg" },
    rleg = { bone = "ValveBiped.Bip01_R_Calf",    side = "R", type = "leg" },
    head = { bone = "ValveBiped.Bip01_Head1",     side = nil, type = "head" },
}
local AMP_KEYS = { "larm", "rarm", "lleg", "rleg", "head" }

local TOURNIQUET_BONES = {
    larm = {
        ["ValveBiped.Bip01_L_UpperArm"] = true,
        ["ValveBiped.Bip01_L_Forearm"] = true,
        ["ValveBiped.Bip01_L_Hand"] = true,
    },
    rarm = {
        ["ValveBiped.Bip01_R_UpperArm"] = true,
        ["ValveBiped.Bip01_R_Forearm"] = true,
        ["ValveBiped.Bip01_R_Hand"] = true,
    },
    lleg = {
        ["ValveBiped.Bip01_L_Thigh"] = true,
        ["ValveBiped.Bip01_L_Calf"] = true,
        ["ValveBiped.Bip01_L_Foot"] = true,
    },
    rleg = {
        ["ValveBiped.Bip01_R_Thigh"] = true,
        ["ValveBiped.Bip01_R_Calf"] = true,
        ["ValveBiped.Bip01_R_Foot"] = true,
    },
}

local function HasTourniquet(ply, limb)
    local set = TOURNIQUET_BONES[limb]
    if not set then return false end
    local ents = { ply }
    if IsValid(ply.FakeRagdoll) then
        ents[#ents + 1] = ply.FakeRagdoll
    end
    for _, ent in ipairs(ents) do
        local list = ent.tourniquets
        if list then
            for _, t in ipairs(list) do
                if t and t[3] and set[t[3]] then return true end
            end
        end
    end
    return false
end

local THOUGHTS = {
    larm = {
        "Моя рука... её нет.",
        "Моей руки нет! Моей руки нет!",
        "Не чувствую руку...",
        "Боль... моя рука...",
        "Что случилось с моей рукой?!",
        "Кровь... так много крови...",
        "Держите рану...",
        "Моей руки нет... Моей руки нет.",
        "Так больно...",
        "Я не могу... не могу двигать рукой.",
        "Где моя рука? Где моя рука?",
        "Боль невыносима...",
        "Кто-нибудь... моя рука...",
        "Я истекаю кровью...",
    },
    rarm = {
        "Моя рука... её нет.",
        "Моей руки нет! Моей руки нет!",
        "Не чувствую руку...",
        "Боль... моя рука...",
        "Что случилось с моей рукой?!",
        "Кровь... так много крови...",
        "Держите рану...",
        "Моей руки нет. Моей руки нет.",
        "Так больно...",
        "Я не могу... не могу двигать рукой.",
        "Где моя рука? Где моя рука?",
        "Боль невыносима...",
        "Кто-нибудь... моя рука...",
        "Я истекаю кровью...",
    },
    lleg = {
        "Моя нога... не чувствую её.",
        "Моей ноги нет!",
        "Не могу стоять... моя нога...",
        "Боль...",
        "Кровь... повсюду...",
        "Не могу идти...",
        "Моя нога... её нет.",
        "Помогите... моя нога...",
        "Не могу встать...",
        "Так больно...",
        "Не могу двигать ногой...",
        "Где моя нога?",
        "Боль невыносима...",
        "Кто-нибудь... моя нога...",
        "Я истекаю кровью...",
    },
    rleg = {
        "Моя нога... не чувствую её.",
        "Моей ноги нет!",
        "Не могу стоять... моя нога...",
        "Боль... ",
        "Кровь... повсюду...",
        "Не могу идти...",
        "Моя нога... её нет.",
        "Помогите... моя нога...",
        "Не могу встать...",
        "Так больно...",
        "Не могу двигать ногой...",
        "Где моя нога?",
        "Боль невыносима...",
        "Кто-нибудь... моя нога...",
        "Я истекаю кровью...",
        "Кто-нибудь... пожалуйста...",
    },
}

local PHANTOM = {
    arm = {
        "Моя рука... я всё ещё чувствую руку...",
        "Рука всё ещё здесь... я её чувствую.",
        "Почему болит отсутствующая рука?",
        "Я чувствую руку... но её нет.",
        "Пальцы холодные... те, которых нет...",

    },
    leg = {
        "Я всё ещё чувствую ногу..",
        "Стопа всё ещё тут. Клянусь, чувствую её.",
        "Нога горит...",
        "Культя продолжает дёргаться...",
        "Пальцы ног... я всё ещё чувствую пальцы...",
    },
}

local function SetupRagdoll(st, rag, ampLimb)
    st.rag = rag
    st.head = Phys(rag, "ValveBiped.Bip01_Head1")
    st.spine = Phys(rag, "ValveBiped.Bip01_Spine2")
    st.pelvis = Phys(rag, "ValveBiped.Bip01_Pelvis")

    local limb = LIMBS[ampLimb]
    if limb and limb.type == "arm" then
        local s = limb.side
        local o = (s == "L") and "R" or "L"
        st.cutUpper = Phys(rag, "ValveBiped.Bip01_" .. s .. "_UpperArm")
        st.cutFore = Phys(rag, "ValveBiped.Bip01_" .. s .. "_Forearm")
        st.cutHand = Phys(rag, "ValveBiped.Bip01_" .. s .. "_Hand")
        st.otherUpper = Phys(rag, "ValveBiped.Bip01_" .. o .. "_UpperArm")
        st.otherFore = Phys(rag, "ValveBiped.Bip01_" .. o .. "_Forearm")
        st.otherHand = Phys(rag, "ValveBiped.Bip01_" .. o .. "_Hand")
    elseif limb and limb.type == "leg" then
        local s = limb.side
        local o = (s == "L") and "R" or "L"
        st.cutUpper = Phys(rag, "ValveBiped.Bip01_" .. s .. "_Thigh")
        st.cutFore = Phys(rag, "ValveBiped.Bip01_" .. s .. "_Calf")
        st.cutHand = Phys(rag, "ValveBiped.Bip01_" .. s .. "_Foot")
        st.otherUpper = Phys(rag, "ValveBiped.Bip01_" .. o .. "_UpperArm")
        st.otherFore = Phys(rag, "ValveBiped.Bip01_" .. o .. "_Forearm")
        st.otherHand = Phys(rag, "ValveBiped.Bip01_" .. o .. "_Hand")
        st.intactThigh = Phys(rag, "ValveBiped.Bip01_" .. o .. "_Thigh")
        st.intactCalf = Phys(rag, "ValveBiped.Bip01_" .. o .. "_Calf")
        st.intactFoot = Phys(rag, "ValveBiped.Bip01_" .. o .. "_Foot")
    else
        st.cutUpper, st.cutFore, st.cutHand = nil, nil, nil
        st.otherUpper, st.otherFore, st.otherHand = nil, nil, nil
    end

    st.feet = {
        Phys(rag, "ValveBiped.Bip01_R_Foot"),
        Phys(rag, "ValveBiped.Bip01_L_Foot"),
    }
end

local function RagdollTick(ply, st, now, dt)
    local rag = ply.FakeRagdoll
    if not IsValid(rag) then
        st.rag = nil
        return
    end
    if st.rag ~= rag then
        st.holdTarget = nil
        SetupRagdoll(st, rag, st.ampLimb)
    end
    if rag:IsPlayerHolding() then return end

    local pain = st.painT or 0
    if pain < 0.15 then return end

    st.wigglePhase = (st.wigglePhase or 0) + dt *
        Lerp(CFG.WRIGGLE_MIN, CFG.WRIGGLE_MAX, pain) * math.pi * 2
    local s1 = math.sin(st.wigglePhase)
    local s2 = math.cos(st.wigglePhase * 0.73 + 1.1)
    local force = CFG.WRIGGLE_FORCE * (0.35 + 0.65 * pain)

    if st.ampLimb == "head" then
        local age = now - (st.start or now)
        if age < CFG.HEAD_STIFFEN_TIME then
            for _, p in ipairs({ st.spine, st.pelvis, st.head }) do
                if IsValid(p) then
                    p:SetVelocity(Vector(0, 0, 0))
                    p:SetAngleVelocity(Vector(0, 0, 0))
                end
            end
            return
        elseif age < CFG.HEAD_STIFFEN_TIME + CFG.HEAD_RELEASE_TIME then
            if IsValid(st.spine) then st.spine:SetVelocity(st.spine:GetVelocity() * 0.92) end
            if IsValid(st.pelvis) then st.pelvis:SetVelocity(st.pelvis:GetVelocity() * 0.92) end
            return
        end
    end

    if st.ampLimb == "lleg" or st.ampLimb == "rleg" then
        local headPos = (IsValid(st.head) and st.head:GetPos()) or rag:GetPos()
        local pelvisPos = (IsValid(st.pelvis) and st.pelvis:GetPos()) or rag:GetPos()
        local bodyDir = headPos - pelvisPos
        bodyDir.z = 0
        if bodyDir:LengthSqr() < 1 then bodyDir = Vector(1, 0, 0) end
        bodyDir:Normalize()
        local right = bodyDir:Cross(Vector(0, 0, 1))
        if right:LengthSqr() < 0.001 then right = Vector(0, 1, 0) end
        right:Normalize()
        local rock = CFG.LEG_ROCK_FORCE * s1 * (0.6 + 0.4 * pain)
        if IsValid(st.spine) then
            st.spine:AddAngleVelocity(right * rock)
        end
        if IsValid(st.pelvis) then
            st.pelvis:AddAngleVelocity(right * rock * 0.8)
            st.pelvis:AddVelocity(bodyDir * s2 * force * 0.8)
        end

        local base = (IsValid(st.pelvis) and st.pelvis:GetPos()) or rag:GetPos()
        local brace = base - bodyDir * 7 + Vector(0, 0, -3)
        if IsValid(st.intactFoot) then
            Pull(st.intactFoot, brace, 0.35, 8, 180)
        end
        if IsValid(st.intactCalf) then
            local mid = LerpVector(0.45, brace, base - bodyDir * 2)
            Pull(st.intactCalf, mid, 0.25, 7, 150)
        end
    else
        if IsValid(st.spine) then
            st.spine:AddVelocity(Vector(s1 * force, s2 * force * 0.7, 0))
            st.spine:AddAngleVelocity(Vector(0, 0, s2 * force * 0.6))
        end
        if IsValid(st.pelvis) then
            st.pelvis:AddVelocity(Vector(-s1 * force * 0.6, -s2 * force * 0.5, 0))
        end
    end

    if IsValid(st.head) then
        st.head:AddVelocity(Vector(s2 * force * 0.8, s1 * force * 0.6, 0))
    end
    for _, f in ipairs(st.feet or {}) do
        if IsValid(f) then f:AddVelocity(Vector(0, 0, s1 * force * 0.35)) end
    end

    for _, p in ipairs({ st.cutUpper, st.cutFore, st.cutHand }) do
        if IsValid(p) then
            p:SetVelocity(p:GetVelocity() * 0.85)
            p:SetAngleVelocity(p:GetAngleVelocity() * 0.85)
        end
    end

    local isArmAmp = (st.ampLimb == "larm" or st.ampLimb == "rarm")
    local isLegAmp = (st.ampLimb == "lleg" or st.ampLimb == "rleg")
    if isArmAmp or isLegAmp then
        local target = nil
        if isArmAmp and IsValid(st.cutHand) then
            target = st.cutHand:GetPos()
        elseif isLegAmp and IsValid(st.cutUpper) then
            target = st.cutUpper:GetPos()
        end
        if target and IsValid(st.otherHand) then
            target = target + Vector(0, 0, 2)
            st.holdTarget = st.holdTarget and LerpVector(0.18, st.holdTarget, target)
                or target
            Pull(st.otherHand, st.holdTarget, 0.3, 7, 200)
            if IsValid(st.otherFore) then
                Pull(st.otherFore,
                    LerpVector(0.45, st.otherHand:GetPos(), st.holdTarget),
                    0.22, 6, 160)
            end
        end
    end
end

local function StartState(ply, st, now, ampLimb)
    local org = ply.organism
    st.start = now
    st.ampLimb = ampLimb
    st.painBase = math.Clamp((tonumber(org and org.pain) or 0) / 100, 0.35, 0.8)
    st.painT = st.painBase
    st.wigglePhase = 0
    st.rag = nil
    st.lastThought = nil
    st.nextThought = now + 0.6
    st.nextSound = now + 0.2
    st.fallen = false
    st.out = false
    st.bloodDone = false
    st.bloodCount = 0
    st.nextBlood = 0
    st.tourniquet = false
    st.nextSpurt = now + math.Rand(1.2, 2.5)
    st.nextSpasm = now + math.Rand(3.5, 7.0)
    st.controlReturned = false
    if ampLimb == "lleg" or ampLimb == "rleg" then
        st.controlAt = now + 3.0
    end
    if org then
        org.fear = math.max(org.fear or 0, 2)
        org.fearadd = math.max(org.fearadd or 0, 1.4)
        org.adrenaline = math.max(org.adrenaline or 0, 1.2)
        org.adrenalineAdd = math.max(org.adrenalineAdd or 0, 1.8)
        org.pulse = math.max(org.pulse or 70, 125)
    end
    if org then
        org.needfake = true
        if ampLimb == "lleg" or ampLimb == "rleg" then
            org.canmove = false
        end
    end
end

local function ClearState(ply)
    if not IsValid(ply) then return end
    StopPainSound(ply.ZC_Amp)
    ply.ZC_Amp = nil
end

local function UpdatePlayer(ply, st, now, dt)
    local org = ply.organism
    if not (IsValid(ply) and ply:Alive() and org) then
        ClearState(ply)
        return
    end

    if st.ampLimb ~= "head" then
        if not st.tourniquet and HasTourniquet(ply, st.ampLimb) then
            st.tourniquet = true
            st.tourniquetAt = now
            org.pulse = math.max(org.pulse or 70, 105)
            Say(ply, "Давление... держите давление...")
        elseif st.tourniquet and now > (st.tourniquetAt or now) + 1.5
            and not HasTourniquet(ply, st.ampLimb) then
            st.tourniquet = false
            st.tourniquetAt = nil
            st.painT = math.max(st.painT or 0, 0.8)
            org.painadd = math.min((org.painadd or 0) + 22, 200)
            org.pulse = math.max(org.pulse or 70, 120)
            Say(ply, "Жгут соскользнул. Снова кровотечение...")
            if IsValid(ply.FakeRagdoll) then
                local limb = LIMBS[st.ampLimb]
                EmitBloodBurst(ply.FakeRagdoll, limb and limb.bone or
                    "ValveBiped.Bip01_Spine2")
            end
            st.nextSpurt = now
            st.nextSpasm = now + math.Rand(2, 4)
        end
    end
    local fadeMul = 1
    if st.tourniquet then
        fadeMul = 1 - math.Clamp((now - (st.tourniquetAt or now)) / CFG.TOURNIQUET_FADE_TIME, 0, 1)
    end

    local sinceStart = now - (st.start or now)
    local isLeg = (st.ampLimb == "lleg" or st.ampLimb == "rleg")

    if isLeg and not st.controlReturned and now >= (st.controlAt or (st.start or now) + 3) then
        st.controlReturned = true
        org.canmove = true
        org.needfake = false
    elseif not isLeg and st.ampLimb and not st.controlReturned
        and sinceStart >= CFG.ARM_GETUP_TIME then
        st.controlReturned = true
        org.canmove = true
        org.needfake = false
    end

    if st.ampLimb and not st.controlReturned and fadeMul > 0.05 then
        org.needfake = true
        if isLeg then
            org.canmove = false
        end
        if not IsValid(ply.FakeRagdoll) and now >= (st.nextForcedFake or 0) then
            st.nextForcedFake = now + 0.5
            if hg and hg.Fake then
                pcall(hg.Fake, ply, nil, false, true)
            end
        end
    end

    local age = math.max(0, sinceStart)
    local base = st.painBase or 0.35
    local raw = base + (1 - base) * Smooth(age / CFG.PAIN_RAMP)
    st.painT = raw * fadeMul
    local painT = st.painT
    org.painadd = math.max(org.painadd or 0, painT * CFG.PAIN_ADD_MAX)
    org.avgpain = math.max(org.avgpain or 0, painT * CFG.PAIN_AVG_MAX)
    if st.ampLimb == "larm" then org.larm = math.max(org.larm or 0, painT * 0.95) end
    if st.ampLimb == "rarm" then org.rarm = math.max(org.rarm or 0, painT * 0.95) end
    if st.ampLimb == "lleg" then org.lleg = math.max(org.lleg or 0, painT * 0.95) end
    if st.ampLimb == "rleg" then org.rleg = math.max(org.rleg or 0, painT * 0.95) end

    local out = (org.otrub and org.blood and org.blood <= 2400)
        or org.painUnconscious == true
        or (org.consciousness and org.consciousness < 0.1)
        or false

    if out then StopPainSound(st) end

    if not out and fadeMul > 0.1 and now >= (st.nextThought or 0) then
        st.nextThought = now + math.Rand(CFG.THOUGHT_MIN, CFG.THOUGHT_MAX)
        local list = THOUGHTS[st.ampLimb] or THOUGHTS.larm
        local isArm = (st.ampLimb == "larm" or st.ampLimb == "rarm")
        local isLeg = (st.ampLimb == "lleg" or st.ampLimb == "rleg")
        if (isArm or isLeg) and math.random() < 0.35 then
            list = PHANTOM[isArm and "arm" or "leg"]
        end
        PickThought(ply, list)
    end

    if not out and fadeMul > 0.1 and now >= (st.nextSound or 0) then
        st.nextSound = now + math.Rand(CFG.SOUND_MIN, CFG.SOUND_MAX)
        PlayPainSound(ply)
    end

    if IsValid(ply.FakeRagdoll) and not out and fadeMul > 0.05 then
        RagdollTick(ply, st, now, dt)
    end

    local rag = ply.FakeRagdoll
    if IsValid(rag) and st.bloodCount > 0 and now >= (st.nextBlood or 0) then
        st.bloodCount = st.bloodCount - 1
        st.nextBlood = now + CFG.BLOOD_BURST_GAP
        local limb = LIMBS[st.ampLimb]
        local boneName = limb and limb.bone or "ValveBiped.Bip01_Spine2"
        EmitBloodBurst(rag, boneName)
    end

    if IsValid(rag) and not out and st.ampLimb ~= "head" and now >= (st.nextSpurt or 0) then
        st.nextSpurt = now + (st.tourniquet and math.Rand(8, 14) or math.Rand(2, 4))
        if not st.tourniquet or math.random() < 0.12 then
            local limb = LIMBS[st.ampLimb]
            EmitBloodBurst(rag, limb and limb.bone or "ValveBiped.Bip01_Spine2")
        end
    end

    if IsValid(rag) and not out and st.ampLimb ~= "head" and now >= (st.nextSpasm or 0) then
        st.nextSpasm = now + math.Rand(4, 9)
        local stump = st.cutFore or st.cutUpper
        if IsValid(stump) then
            stump:Wake()
            stump:AddVelocity(VectorRand(-28, 28) + Vector(0, 0, 16))
            stump:AddAngleVelocity(VectorRand(-45, 45))
        end
        org.painadd = math.min((org.painadd or 0) + 3, 200)
        if math.random() < 0.45 then
            Say(ply, "Культя... дёргается...")
        end
    end
end

local function DetectAmp(org)
    -- Torso severing (sv_torsohalve.lua) sets the leg flags too. Those legs
    -- belong to a torso-split body, so the leg amputation module must skip it.
    if org.torsoamputated then return nil end
    for _, key in ipairs(AMP_KEYS) do
        if org[key .. "amputated"] then return key end
    end
end

local function StartFor(ply, now)
    local org = ply.organism
    if not (IsValid(ply) and ply:Alive() and org) then return end
    local ampLimb = DetectAmp(org)
    if not ampLimb then return end
    if ply.ZC_Amp then return end

    local st = {}
    ply.ZC_Amp = st
    StartState(ply, st, now, ampLimb)
    st.bloodCount = CFG.BLOOD_BURST_COUNT

    if hg and hg.Fake then
        pcall(hg.Fake, ply, nil, false, true)
    end

    if ampLimb == "larm" or ampLimb == "rarm" then
        local wep = ply:GetActiveWeapon()
        if IsValid(wep) and not wep.NoDrop then
            if wep.RemoveFake then pcall(wep.RemoveFake, wep) end
            pcall(ply.DropWeapon, ply, wep, nil, Vector(0, 0, 0))
        end
    end
end

local scanAcc = 0
timer.Create("ZC_AmpTick", CFG.TICK, 0, function()
    local now = CurTime()
    scanAcc = scanAcc + CFG.TICK
    if scanAcc >= CFG.SCAN_INTERVAL then
        scanAcc = 0
        for _, ply in ipairs(player.GetAll()) do
            if not ply.ZC_Amp then
                pcall(StartFor, ply, now)
            end
        end
    end
    for _, ply in ipairs(player.GetAll()) do
        local st = ply.ZC_Amp
        if st then
            pcall(UpdatePlayer, ply, st, now, CFG.TICK)
        end
    end
end)

local function ResolvePly(ply)
    if IsValid(ply) then return ply end
    if IsListenServerHost then
        local ok, host = pcall(IsListenServerHost)
        if ok and IsValid(host) then return host end
    end
    return player.GetAll()[1]
end

local function IsAdmin(ply)
    if not IsValid(ply) then return true end
    if game.SinglePlayer() then return true end
    return (ply.IsSuperAdmin and ply:IsSuperAdmin())
        or (ply.IsAdmin and ply:IsAdmin()) or false
end

local function RunAmpTest(ply, args)
    local caller = ply
    ply = ResolvePly(ply)
    if not IsAdmin(caller) then
        return
    end
    if not IsValid(ply) then
        return
    end
    local limb = string.lower((args and args[1]) or "larm")
    if not LIMBS[limb] then
        return
    end
    local org = ply.organism
    if not org then
        return
    end
    org[limb .. "amputated"] = true
end

local function RunAmpReset(ply)
    local caller = ply
    ply = ResolvePly(ply)
    if not IsAdmin(caller) then
        return
    end
    if not IsValid(ply) then return end
    local org = ply.organism
    if not org then return end
    for _, key in ipairs(AMP_KEYS) do
        org[key .. "amputated"] = false
    end
    if ply.ZC_Amp then ClearState(ply) end
end

concommand.Add("amputation_test", function(ply, cmd, args) RunAmpTest(ply, args) end)
concommand.Add("amputation_reset", function(ply) RunAmpReset(ply) end)

net.Receive("ZC_AmpTest", function(_, ply)
    local which = net.ReadString()
    local args = net.ReadTable()
    if which == "test" then
        RunAmpTest(ply, args)
    elseif which == "reset" then
        RunAmpReset(ply)
    end
end)

hook.Add("Org Clear", "ZC_AmputationOrgClear", function(org)
    if type(org) ~= "table" or not IsValid(org.owner) then return end
    local ply = org.owner
    if not ply:IsPlayer() and hg and hg.RagdollOwner then
        local owner = hg.RagdollOwner(ply)
        if IsValid(owner) then ply = owner end
    end
    if IsValid(ply) and ply:IsPlayer() then
        ClearState(ply)
        ply.ZC_LastThought = nil
    end
end)
