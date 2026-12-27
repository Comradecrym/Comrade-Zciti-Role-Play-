if SERVER then
    AddCSLuaFile()
    util.AddNetworkString("ZC_ArmMusic")
    util.AddNetworkString("ZC_ArmTest")
end

local CFG = {
    TICK              = 0.05,
    SCAN_INTERVAL     = 0.25,

    PAIN_RAMP         = 28,
    PAIN_ADD_MAX      = 130,
    PAIN_AVG_MAX      = 78,
    PAIN_SCALE        = 0.20,
    LIMB_MAX          = 0.95,

    ADRENALINE_START  = 1.6,
    ADRENALINE_ADD    = 2.0,

    HOLD_EASE         = 0.7,
    HOLD_RELEASE      = 0.12,

    THOUGHT_MIN       = 4.0,
    THOUGHT_MAX       = 7.0,
    SOUND_MIN         = 6.0,
    SOUND_MAX         = 12.0,
    SOUND_VOL         = 50,

    MUSIC_FOLDER      = "armartery/music",
    MUSIC_FALLBACK    = "armartery/music/wrist.mp3",
    MUSIC_DELAY       = 1.2,
    MUSIC_VOLUME      = 0.45,
    MUSIC_FADE_IN     = 8,
    MUSIC_FADE_OUT    = 4,

    FUMBLE_CHANCE     = 6,
    FUMBLE_RECOIL     = 320,
    FUMBLE_RECOIL_UP  = 150,
    MELEE_SLIP_DELAY  = 0.25,
    MELEE_SLIP_FORCE  = 420,
    MELEE_SLIP_UP     = 90,
    GRIP_THOUGHT_GAP  = 6.0,

    WRIGGLE_MIN       = 1.1,
    WRIGGLE_MAX       = 2.4,
    WRIGGLE_FORCE     = 13,
    CUT_ARM_DAMP      = 0.92,
    GRIP_SLIP_MIN     = 0.3,
    GRIP_SLIP_MAX     = 0.9,
    HOLD_BLEND        = 0.45,
    HOLD_GAIN         = 12,
    HOLD_SPEED        = 300,
}

local WRIST_MELEE_SLOW = 0.45

local LIMB_ARTERY_BLEED_CAP = 3.5

local function CapLimbArteryWounds(org)
    for _, w in ipairs((org and org.arterialwounds) or {}) do
        if w[7] == "larmartery" or w[7] == "rarmartery" then
            local value = tonumber(w[1]) or 0
            if value > LIMB_ARTERY_BLEED_CAP then
                w[1] = LIMB_ARTERY_BLEED_CAP
            end
        end
    end
end

local function IsMeleeWeaponForSlow(wep)
    if not IsValid(wep) then return false end
    if wep.ismelee or wep.ismelee2 or wep.Base == "weapon_melee" then return true end
    local class = string.lower(wep:GetClass())
    return string.find(class, "hands", 1, true) ~= nil
        or string.find(class, "fist", 1, true) ~= nil
        or string.find(class, "knuckle", 1, true) ~= nil
end

if CLIENT then
    local music = { ch = nil, want = false, t0 = 0, vol = 0, path = nil }

    local function StopMusicNow()
        if IsValid(music.ch) then music.ch:Stop() end
        music.ch = nil
    end

    net.Receive("ZC_ArmMusic", function()
        local on = net.ReadBool()
        local path = net.ReadString()

        if on then
            if music.want and music.path == path then return end
            StopMusicNow()
            music.want = true
            music.path = path
            music.t0 = CurTime()
            music.vol = 0

            sound.PlayFile("sound/" .. path, "noplay", function(ch)
                if not IsValid(ch) then
                    return
                end
                if not music.want then ch:Stop() return end
                music.ch = ch
                ch:SetVolume(0)
                ch:Play()
            end)
        else
            music.want = false
        end
    end)

    hook.Add("Think", "ZC_ArmMusicFade", function()
        local ch = music.ch
        if not IsValid(ch) then return end
        if music.want then
            music.vol = math.min(1, (CurTime() - music.t0) / CFG.MUSIC_FADE_IN)
        else
            music.vol = music.vol - FrameTime() * CFG.MUSIC_FADE_OUT * 0.1
            if music.vol <= 0 then StopMusicNow() return end
        end
        ch:SetVolume(math.max(music.vol, 0) * CFG.MUSIC_VOLUME)
    end)

    hook.Add("PlayerSpawn", "ZC_ArmMusicWipe", function(ply)
        if ply == LocalPlayer() then music.want = false end
    end)
    hook.Add("PlayerDeath", "ZC_ArmMusicWipe", function(ply)
        if ply == LocalPlayer() then music.want = false end
    end)

    timer.Simple(0, function()
        if not hg or not hg.ShouldTPIK then return end
        local oldShould = hg.ShouldTPIK
        hg.ShouldTPIK = function(ply)
            if IsValid(ply) and ply:GetNWBool("ZC_AA_Hold", false) then
                return false
            end
            return oldShould(ply)
        end
    end)

    hook.Add("PreDrawViewModel", "ZC_ArmHideVM", function(vm, ply, wep)
        if IsValid(ply) and ply:GetNWBool("ZC_AA_Hold", false) then
            return true
        end
    end)

    local function SmoothC(x)
        x = math.Clamp(x, 0, 1)
        return x * x * (3 - 2 * x)
    end

    local function RotateVecC(v, axis, ang)
        local c, s = math.cos(ang), math.sin(ang)
        return v * c + axis:Cross(v) * s + axis * (axis:Dot(v) * (1 - c))
    end

    local function AimC(angCur, dir)
        local f = angCur:Forward()
        local axis = f:Cross(dir)
        if axis:LengthSqr() < 1e-6 then return angCur end
        axis:Normalize()
        local a = math.acos(math.Clamp(f:Dot(dir), -1, 1))
        return dir:AngleEx(RotateVecC(angCur:Up(), axis, a))
    end

    local function RotMatrixC(ang)
        local m = Matrix()
        m:SetAngles(ang)
        return m
    end

    local function LocalDeltaC(cur, des)
        local _, d = WorldToLocal(Vector(0, 0, 0), des, Vector(0, 0, 0), cur)
        return d
    end

    local function RollAngleC(ang, deg)
        local f = ang:Forward()
        local up = ang:Up()
        local c, s = math.cos(math.rad(deg)), math.sin(math.rad(deg))
        local newUp = up * c + f:Cross(up) * s + f * (f:Dot(up) * (1 - c))
        if newUp:LengthSqr() < 1e-6 then return ang end
        newUp:Normalize()
        return f:AngleEx(newUp)
    end

    local ARM_NAMES = { "UpperArm", "Forearm", "Hand" }
    local function ArmBonesC(ply, side)
        local b = {}
        for i, name in ipairs(ARM_NAMES) do
            b[i] = ply:LookupBone("ValveBiped.Bip01_" .. side .. "_" .. name)
            if not b[i] then return end
        end
        return b
    end

    local function ZeroArmC(ply, b)
        for i = 1, 3 do ply:ManipulateBoneAngles(b[i], Angle(0, 0, 0)) end
    end

    local function ReadArmC(ply, b)
        local m = {}
        for i = 1, 3 do
            m[i] = ply:GetBoneMatrix(b[i])
            if not m[i] then return end
        end
        return m
    end

    local function PoseArmC(ply, b, m, target, pole, w, roll, rollToward)
        local S = m[1]:GetTranslation()
        local E0 = m[2]:GetTranslation()
        local W0 = m[3]:GetTranslation()
        local L1, L2 = (E0 - S):Length(), (W0 - E0):Length()
        if L1 < 1 or L2 < 1 then return end

        local T = LerpVector(w, W0, target)
        local to = T - S
        local d = to:Length()
        local maxReach = (L1 + L2) * 0.98
        if d > maxReach then
            to = to:GetNormalized() * maxReach
            d = maxReach
            T = S + to
        end
        if d < 1 then return end
        local dir = to / d

        local pp = pole - dir * pole:Dot(dir)
        if pp:LengthSqr() < 0.0001 then pp = Vector(0, 0, -1) end
        pp:Normalize()
        local a = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
        local h = math.sqrt(math.max(L1 * L1 - a * a, 0))
        local E = LerpVector(w, E0, S + dir * a + pp * h)

        local Ru = m[1]:GetAngles()
        local Ud = AimC(Ru, (E - S):GetNormalized())
        ply:ManipulateBoneAngles(b[1], LocalDeltaC(Ru, Ud))
        local Pu = RotMatrixC(Ud) * RotMatrixC(Ru):GetInverse()

        local Rf = (Pu * RotMatrixC(m[2]:GetAngles())):GetAngles()
        local Fd = AimC(Rf, (T - E):GetNormalized())
        ply:ManipulateBoneAngles(b[2], LocalDeltaC(Rf, Fd))
        local Pf = RotMatrixC(Fd) * RotMatrixC(Rf):GetInverse()

        local Rh0 = (Pf * Pu * RotMatrixC(m[3]:GetAngles())):GetAngles()
        local Rh = Rh0
        if roll and roll ~= 0 then
            local deg = roll
            if rollToward then
                local f = Rh0:Forward()
                local up = Rh0:Up()
                if f:Cross(up):Dot(rollToward) < 0 then deg = -deg end
            end
            Rh = RollAngleC(Rh0, deg)
        end
        ply:ManipulateBoneAngles(b[3], LocalDeltaC(Rh0, Rh))
    end

    local FINGERS = {
        { "Finger0", 0.5, true }, { "Finger01", 0.6, true }, { "Finger02", 0.5, true },
        { "Finger1", 0.8 }, { "Finger11", 1.0 }, { "Finger12", 0.7 },
        { "Finger2", 0.8 }, { "Finger21", 1.0 }, { "Finger22", 0.7 },
        { "Finger3", 0.8 }, { "Finger31", 1.0 }, { "Finger32", 0.7 },
        { "Finger4", 0.8 }, { "Finger41", 1.0 }, { "Finger42", 0.7 },
    }

    local function ResetArmsC(ply)
        for _, side in ipairs({ "L", "R" }) do
            local b = ArmBonesC(ply, side)
            if b then ZeroArmC(ply, b) end
            for _, f in ipairs(FINGERS) do
                local bone = ply:LookupBone("ValveBiped.Bip01_" .. side .. "_" .. f[1])
                if bone then ply:ManipulateBoneAngles(bone, Angle(0, 0, 0)) end
            end
        end
    end

    local FINGER_CURL = { R = Angle(0, -72, 0), L = Angle(0, -72, 0) }

    local THUMB_CURL_GRIP  = { R = Angle(-38, 35, 0), L = Angle(-38, 35, 0) }
    local THUMB_SCALE_GRIP = 0.62

    local THUMB_CURL_FIST  = { R = Angle(0, 0, -80), L = Angle(0, 0, -80) }
    local THUMB_SCALE_FIST = 1.0

    local function ClenchHandC(ply, side, amount, fist, skipThumb)
        if not ply then return end
        amount = math.Clamp(amount, 0, 1.2)
        local thumbCurl = fist and THUMB_CURL_FIST or THUMB_CURL_GRIP
        local thumbScale = fist and THUMB_SCALE_FIST or THUMB_SCALE_GRIP
        for _, f in ipairs(FINGERS) do
            local bone = ply:LookupBone("ValveBiped.Bip01_" .. side .. "_" .. f[1])
            if bone then
                if f[3] and skipThumb then
                    ply:ManipulateBoneAngles(bone, Angle(0, 0, 0))
                elseif amount > 0.01 then
                    local curl = f[3] and thumbCurl[side] or FINGER_CURL[side]
                    local scale = f[3] and thumbScale or f[2]
                    ply:ManipulateBoneAngles(bone, curl * (amount * scale))
                end
            end
        end
    end

    local WRIST_FWD   = 14
    local WRIST_UP    = 7
    local WRIST_SIDE  = 2
    local HOLD_DOWN   = 2.0
    local HOLD_FWD    = 3.5
    local HOLD_SIDE   = 1.5
    local GRIP_AMOUNT = 0.9
    local CUT_FIST    = 0.85

    local function HoldPoseC(ply, side, ease)
        local other = side == "L" and "R" or "L"
        local bS, bO = ArmBonesC(ply, side), ArmBonesC(ply, other)
        if not (bS and bO) then return end

        ZeroArmC(ply, bS)
        ZeroArmC(ply, bO)
        ply:SetupBones()
        local mS, mO = ReadArmC(ply, bS), ReadArmC(ply, bO)
        if not (mS and mO) then return end

        local ang = ply:GetAngles()
        local fwd = ang:Forward()
        fwd.z = 0
        if fwd:LengthSqr() < 0.01 then fwd = Vector(1, 0, 0) end
        fwd:Normalize()
        local right = ang:Right()
        right.z = 0
        if right:LengthSqr() < 0.01 then right = Vector(0, 1, 0) end
        right:Normalize()
        local up = Vector(0, 0, 1)
        local sign = side == "R" and 1 or -1

        local headBone = ply:LookupBone("ValveBiped.Bip01_Head1")
        local headPos = headBone and ply:GetBonePosition(headBone)
        local base
        if isvector(headPos) then
            base = headPos - up * 16
        else
            base = ply:GetPos() + up * (ply:Crouching() and 24 or 48)
        end

        local wrist = base + fwd * WRIST_FWD + up * WRIST_UP + right * (sign * WRIST_SIDE)
        if isvector(headPos) then
            wrist.z = math.min(wrist.z, headPos.z - 4)
        end
        PoseArmC(ply, bS, mS, wrist, right * (sign * 0.8) - up * 1.2, ease)

        local holdPos = wrist - fwd * HOLD_FWD - up * HOLD_DOWN
            + right * (-sign * HOLD_SIDE)
        if isvector(headPos) then
            holdPos.z = math.min(holdPos.z, headPos.z - 6)
        end
        local gripRoll, gripRollToward = 0, nil
        if side == "R" or side == "L" then
            gripRoll = 90
            gripRollToward = right
        end
        PoseArmC(ply, bO, mO, holdPos, right * (-sign * 0.8) - up * 1.2,
            ease, gripRoll, gripRollToward)

        local skipThumb = (side == "R")
        ClenchHandC(ply, other, ease * GRIP_AMOUNT, false, skipThumb)
        ClenchHandC(ply, side, ease * CUT_FIST, true, skipThumb)
    end

    hook.Add("Think", "ZC_ArmHoldPose", function()
        for _, ply in ipairs(player.GetAll()) do
            local alive = IsValid(ply) and ply:Alive()
            local ease = ply.ZC_AA_Ease or 0

            if alive and ply:GetNWBool("ZC_AA_Hold", false) then
                ease = math.min(1, ease + FrameTime() / CFG.HOLD_EASE)
            else
                ease = math.max(0, ease - FrameTime() / CFG.HOLD_RELEASE)
            end
            ply.ZC_AA_Ease = ease

            if ease > 0 and alive then
                local side = ply:GetNWBool("ZC_AA_SideR", false)
                    and "R" or "L"
                HoldPoseC(ply, side, SmoothC(ease))
                ply.ZC_AA_Posed = true
            elseif ply.ZC_AA_Posed then
                ply.ZC_AA_Posed = false
                ResetArmsC(ply)
            end
        end
    end)

    local FUMBLE_ANIM_TIME = 0.22

    local function FumblePoseC(ply, t)
        local b = ArmBonesC(ply, "R")
        if not b then return end
        ZeroArmC(ply, b)
        ply:SetupBones()
        local m = ReadArmC(ply, b)
        if not m then return end

        local wrist = m[3]:GetTranslation()
        local aim = ply:GetAimVector()
        local back = Vector(-aim.x, -aim.y, 0)
        if back:LengthSqr() < 0.01 then
            back = -ply:GetForward()
            back.z = 0
        end
        if back:LengthSqr() < 0.01 then back = Vector(0, 1, 0) end
        back:Normalize()

        local up = Vector(0, 0, 1)
        local k = math.sin(math.Clamp(t / FUMBLE_ANIM_TIME, 0, 1) * math.pi)
        local target = wrist + back * (6 * k) + up * (2 * k)
        local pole = ply:GetRight() * 0.8 - up * 1.2
        PoseArmC(ply, b, m, target, pole, 1)
    end

    hook.Add("Think", "ZC_ArmFumblePose", function()
        for _, ply in ipairs(player.GetAll()) do
            local at = ply:GetNWFloat("ZC_AA_FumbleAt", 0)
            if at ~= (ply.ZC_AA_FumbleSeen or 0) then
                ply.ZC_AA_FumbleSeen = at
                ply.ZC_AA_FumbleStart = at > 0 and CurTime() or nil
            end

            local start = ply.ZC_AA_FumbleStart
            if not start then continue end
            if not IsValid(ply) or not ply:Alive() then
                ply.ZC_AA_FumbleStart = nil
                continue
            end

            if ply:GetNWBool("ZC_AA_Hold", false) then continue end

            local t = CurTime() - start
            if t < FUMBLE_ANIM_TIME then
                FumblePoseC(ply, t)
                ply.ZC_AA_FumblePosed = true
            else
                ply.ZC_AA_FumbleStart = nil
                if ply.ZC_AA_FumblePosed then
                    ply.ZC_AA_FumblePosed = false
                    ResetArmsC(ply)
                end
            end
        end
    end)

    concommand.Add("armartery_thumb", function(_, _, args)
        local lp = LocalPlayer and LocalPlayer() or nil
        if IsValid(lp) and not game.SinglePlayer()
            and not ((lp.IsAdmin and lp:IsAdmin()) or (lp.IsSuperAdmin and lp:IsSuperAdmin())) then
            return
        end
        local p = tonumber(args[1]) or 0
        local y = tonumber(args[2]) or 0
        local r = tonumber(args[3]) or 0
        THUMB_CURL_FIST.R = Angle(p, y, r)
        THUMB_CURL_FIST.L = Angle(p, y, r)
    end)

    local function ForwardArm(cmd, args)
        net.Start("ZC_ArmTest")
        net.WriteString(cmd)
        net.WriteString((args and args[1]) or "")
        net.SendToServer()
    end
    concommand.Add("armartery_test", function(_, _, args) ForwardArm("test", args) end)
    concommand.Add("armartery_reset", function() ForwardArm("reset", {}) end)

    local function WrapMeleeSlowC(wep)
        if not IsValid(wep) or wep.ZC_WristSlowC
            or not IsMeleeWeaponForSlow(wep) then return end
        if not isfunction(wep.PrimaryAttack) then return end

        wep.ZC_WristSlowC = true
        local original = wep.PrimaryAttack
        wep.PrimaryAttack = function(self, ...)
            local owner = self:GetOwner()
            if IsValid(owner) and owner:GetNWBool("ZC_AA_Active", false) then
                local now = CurTime()
                if now < (self.ZC_WristNextC or 0) then return end
                local wait = tonumber(self.WaitTime1)
                    or tonumber(self.AttackTime) or 0.4
                self.ZC_WristNextC = now + math.max(0.05, wait * WRIST_MELEE_SLOW)
            end
            return original(self, ...)
        end
    end

    hook.Add("Think", "ZC_AA_WristMeleeSlowC", function()
        local lp = LocalPlayer and LocalPlayer() or nil
        if not IsValid(lp) then return end
        WrapMeleeSlowC(lp:GetActiveWeapon())
    end)

    return
end

if SERVER then
    hook.Add("PlayerCanLegAttack", "ZC_AA_BlockKick", function(ply)
        if IsValid(ply) and ply:GetNWBool("ZC_AA_Hold", false) then
            return false
        end
    end)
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
local VICTIM_MUSIC = {}

do
    for _, sub in ipairs({ "male", "female" }) do
        local base = "sound/armartery/" .. sub
        for _, f in ipairs(file.Find(base .. "/*", "GAME") or {}) do
            if IsAudio(f) and not string.find(string.lower(f), "skibidi", 1, true) then
                local path = "armartery/" .. sub .. "/" .. f
                AddRes("sound/" .. path)
                table.insert(PAIN_SOUNDS[sub], path)
            end
        end
    end

    local musicBase = "sound/" .. CFG.MUSIC_FOLDER
    for _, f in ipairs(file.Find(musicBase .. "/*", "GAME") or {}) do
        if IsAudio(f) then
            local path = CFG.MUSIC_FOLDER .. "/" .. f
            AddRes("sound/" .. path)
            table.insert(VICTIM_MUSIC, path)
        end
    end
    AddRes("sound/" .. CFG.MUSIC_FALLBACK)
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
    local st = IsValid(ply) and ply.ZC_ArmArtery
    local text = PickFrom(list, st and st.lastThought or nil)
    if not text then return end
    if st then st.lastThought = text end
    Say(ply, text)
end

local function FindArmWound(org, side)
    if not (org and org.arterialwounds) then return end
    local kind = side == "L" and "larmartery" or "rarmartery"
    for _, w in ipairs(org.arterialwounds) do
        if w[7] == kind then return w end
    end
    if (org[kind] or 0) > 0 then
        return {
            6,
            Vector(0, 0, 0),
            Angle(0, 0, 0),
            "ValveBiped.Bip01_" .. side .. "_Forearm",
            CurTime(),
            Vector(0, 0, 1),
            kind,
        }
    end
end

local function FindArmSides(org)
    local sides = {}
    if org.larmartery and org.larmartery > 0 and not org.larmamputated then
        sides.L = true
    end
    if org.rarmartery and org.rarmartery > 0 and not org.rarmamputated then
        sides.R = true
    end
    for _, w in ipairs(org.arterialwounds or {}) do
        if w[7] == "larmartery" and not org.larmamputated then sides.L = true end
        if w[7] == "rarmartery" and not org.rarmamputated then sides.R = true end
    end
    return sides
end

local function LeftWristWound(org, recent)
    for _, w in ipairs((org and org.wounds) or {}) do
        if w[4] == "ValveBiped.Bip01_L_Forearm" then
            if not recent or (CurTime() - (w[5] or 0)) <= recent then
                return w
            end
        end
    end
end

local function SetHoldWound(ply, st, active)
    local org = ply.organism
    if not org then return end

    if active then
        local wound = st.wound
        if not wound then
            if st.side == "L" then
                wound = LeftWristWound(org)
            elseif st.side == "R" then
                for _, w in ipairs(org.wounds or {}) do
                    if w[4] == "ValveBiped.Bip01_R_Forearm" then
                        wound = w
                        break
                    end
                end
            end
        end

        if wound then
            local arterial = wound[7] == "larmartery" or wound[7] == "rarmartery"
            org.manualHoldWound = true
            org.manualHoldWoundTarget = wound
            org.manualHoldWoundHands = 1
            org.manualHoldWoundUseRight = st.side == "R"
            org.manualHoldWoundArterial = arterial
            st.holdWoundTarget = wound
            return
        end
    end

    if st.holdWoundTarget and org.manualHoldWoundTarget == st.holdWoundTarget then
        org.manualHoldWound = false
        org.manualHoldWoundTarget = nil
        org.manualHoldWoundHands = 0
        org.manualHoldWoundUseRight = false
        org.manualHoldWoundArterial = false
    end
    st.holdWoundTarget = nil
end

local function SelfCutWrist(ply, org)
    local sc = ply.ZC_SelfCut
    if sc and sc.mode == "wrist" then return true end
    return LeftWristWound(org, 5) ~= nil
end

local function WoundPos(rag, wound)
    if not IsValid(rag) or not wound then return end
    local bone = rag:LookupBone(wound[4])
    if not bone then return end
    local bpos, bang = rag:GetBonePosition(bone)
    if not bpos or not bang then return end
    return LocalToWorld(wound[2], wound[3], bpos, bang)
end

local function Phys(rag, boneName)
    local b = rag:LookupBone(boneName)
    if not b then return end
    local p = rag:GetPhysicsObjectNum(rag:TranslateBoneToPhysBone(b))
    if IsValid(p) then return p end
end

local function Ent(ply)
    return IsValid(ply.FakeRagdoll) and ply.FakeRagdoll or ply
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

local function PickPainSound(ply)
    local gender = Female(ply) and "female" or "male"
    local list = PAIN_SOUNDS[gender]
    if list and #list > 0 then return list[math.random(#list)] end
    return nil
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

local function PlayPainSound(ply, st)
    local path = PickPainSound(ply)
    if not path then return end
    local ent = Ent(ply)
    if IsValid(ent) then
        StopPainSound(st)
        pcall(ent.EmitSound, ent, path, CFG.SOUND_VOL, math.random(94, 108))
        if st then
            st.painSoundEnt = ent
            st.painSoundPath = path
        end
    end
end

local function SendMusic(ply, on, path)
    if not IsValid(ply) then return end
    net.Start("ZC_ArmMusic")
    net.WriteBool(on and true or false)
    net.WriteString(path or "")
    net.Send(ply)
end

local ARM_NAMES = { "UpperArm", "Forearm", "Hand" }
local function ArmBones(ply, side)
    local b = {}
    for i, name in ipairs(ARM_NAMES) do
        b[i] = ply:LookupBone("ValveBiped.Bip01_" .. side .. "_" .. name)
        if not b[i] then return end
    end
    return b
end

local function ZeroArm(ply, b)
    for i = 1, 3 do ply:ManipulateBoneAngles(b[i], Angle(0, 0, 0)) end
end

local function ResetArms(ply)
    if not IsValid(ply) then return end
    for _, side in ipairs({ "L", "R" }) do
        local b = ArmBones(ply, side)
        if b then ZeroArm(ply, b) end
    end
end

local function IsHands(wep)
    if not IsValid(wep) then return true end
    local class = string.lower(wep:GetClass())
    if string.find(class, "hands", 1, true) then return true end
    if string.find(class, "fist", 1, true) then return true end
    if wep.GetFists then
        local ok, res = pcall(wep.GetFists, wep)
        if ok and res then return true end
    end
    return false
end

local function IsUnarmed(ply)
    local wep = ply:GetActiveWeapon()
    return IsHands(wep)
end

local function IsMelee(wep)
    if not IsValid(wep) then return false end
    return wep.ismelee2 == true or wep.Base == "weapon_melee" or wep.ismelee == true
end

local function OtherPoseActive(ply)
    local ns = ply.ZC_Neck
    if ns and not ns.fallen then return true end
    if ply.ZC_SelfCut then return true end
    if ply.ZC_LegArtery then return true end
    return false
end

local function ShouldHoldPose(ply, st)
    if not IsValid(ply) or not ply:Alive() then return false end
    if IsValid(ply.FakeRagdoll) then return false end
    if not ply:OnGround() or ply:InVehicle() then return false end
    if not IsUnarmed(ply) then return false end

    local wep = ply:GetActiveWeapon()
    if IsValid(wep) and wep.GetFists then
        local ok, fists = pcall(wep.GetFists, wep)
        if ok and fists then return false end
    end
    if ply:KeyDown(IN_ATTACK) then return false end

    if OtherPoseActive(ply) then return false end
    if not st.sides then return false end
    local cut = st.side
    local other = cut == "L" and "R" or "L"
    local org = ply.organism
    if org and org[string.lower(other) .. "armamputated"] then return false end
    if st.sides[other] or not st.sides[cut] then return false end
    return true
end

local function SetupRagdoll(st, rag)
    st.rag = rag
    st.head = Phys(rag, "ValveBiped.Bip01_Head1")
    st.spine = Phys(rag, "ValveBiped.Bip01_Spine2")
    st.pelvis = Phys(rag, "ValveBiped.Bip01_Pelvis")

    local cut = st.side
    local other = cut == "L" and "R" or "L"
    st.cutUpper = Phys(rag, "ValveBiped.Bip01_" .. cut .. "_UpperArm")
    st.cutFore = Phys(rag, "ValveBiped.Bip01_" .. cut .. "_Forearm")
    st.cutHand = Phys(rag, "ValveBiped.Bip01_" .. cut .. "_Hand")
    st.otherUpper = Phys(rag, "ValveBiped.Bip01_" .. other .. "_UpperArm")
    st.otherFore = Phys(rag, "ValveBiped.Bip01_" .. other .. "_Forearm")
    st.otherHand = Phys(rag, "ValveBiped.Bip01_" .. other .. "_Hand")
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
    if st.rag ~= rag or (st.ragSide and st.ragSide ~= st.side) then
        st.ragSide = st.side
        SetupRagdoll(st, rag)
    end
    if rag:IsPlayerHolding() then return end

    local pain = st.painT or 0
    st.wigglePhase = (st.wigglePhase or 0) + dt *
        Lerp(CFG.WRIGGLE_MIN, CFG.WRIGGLE_MAX, pain) * math.pi * 2
    local s1 = math.sin(st.wigglePhase)
    local s2 = math.cos(st.wigglePhase * 0.73 + 1.1)
    local force = CFG.WRIGGLE_FORCE * (0.35 + 0.65 * pain)

    if IsValid(st.spine) then
        st.spine:AddVelocity(Vector(s1 * force, s2 * force * 0.7, 0))
        st.spine:AddAngleVelocity(Vector(0, 0, s2 * force * 0.6))
    end
    if IsValid(st.pelvis) then
        st.pelvis:AddVelocity(Vector(-s1 * force * 0.6, -s2 * force * 0.5, 0))
    end
    if IsValid(st.head) then
        st.head:AddVelocity(Vector(s2 * force * 0.8, s1 * force * 0.6, 0))
    end
    for _, f in ipairs(st.feet or {}) do
        if IsValid(f) then
            f:AddVelocity(Vector(0, 0, s1 * force * 0.35))
        end
    end

    for _, p in ipairs({ st.cutUpper, st.cutFore, st.cutHand }) do
        if IsValid(p) then
            p:SetVelocity(p:GetVelocity() * CFG.CUT_ARM_DAMP)
            p:SetAngleVelocity(p:GetAngleVelocity() * CFG.CUT_ARM_DAMP)
        end
    end

    local consName = st.side == "L" and "ConsLH" or "ConsRH"
    local cons = rag[consName]
    if IsValid(cons) then
        if st.gripCons ~= cons then
            st.gripCons = cons
            st.gripStart = now
            st.gripHold = math.Rand(CFG.GRIP_SLIP_MIN, CFG.GRIP_SLIP_MAX)
        end
        if now - st.gripStart >= st.gripHold then
            pcall(cons.Remove, cons)
            rag[consName] = nil
            st.gripCons = nil
            if now >= (st.nextGripThought or 0) then
                st.nextGripThought = now + CFG.GRIP_THOUGHT_GAP
                PickThought(ply, THOUGHTS.grip)
            end
        end
    else
        st.gripCons = nil
    end

    local org = ply.organism
    local other = st.side == "L" and "R" or "L"
    local otherGone = org and org[string.lower(other) .. "armamputated"]
    if not otherGone and not (st.sides and st.sides.L and st.sides.R) then
        local w = FindArmWound(ply.organism, st.side)
        local wpos = WoundPos(rag, w)
        if wpos and IsValid(st.otherHand) then
            local target = wpos + Vector(0, 0, 1.5)
            Pull(st.otherHand, target, CFG.HOLD_BLEND, CFG.HOLD_GAIN, CFG.HOLD_SPEED)
            if IsValid(st.otherFore) then
                Pull(st.otherFore,
                    LerpVector(0.5, st.otherHand:GetPos(), target),
                    CFG.HOLD_BLEND * 0.6, CFG.HOLD_GAIN * 0.8, CFG.HOLD_SPEED)
            end
            if IsValid(st.otherUpper) then
                local forePos = IsValid(st.otherFore) and st.otherFore:GetPos() or target
                Pull(st.otherUpper, LerpVector(0.5, forePos, target),
                    CFG.HOLD_BLEND * 0.35, CFG.HOLD_GAIN * 0.6, CFG.HOLD_SPEED)
            end
        end
    end
end

local THOUGHTS = {
    cutArm = {
        "Моя рука...",
        "Это моя рука. Моя рука.",
        "Это слишком много крови.",
        "Кровь идёт слишком быстро...",
        "Вижу это. Вижу кровь.",
        "Почему не останавливается?",
        "Надо её удержать.",
        "Рука раскрывается...",
        "Запястье... оно открыто.",
        "Глубже, чем я думал.",
        "Вижу порез.",
        "Кровь течёт по руке.",
        "Пальцы немеют.",
        "Не могу перестать дрожать.",
        "Слишком глубоко...",
        "Чувствую, как пульсирует.",
        "Бьёт фонтаном...",
        "Держи давление. Держи давление.",
        "Не смотри. Не смотри.",
        "Кровь такая тёплая...",
        "Рукав весь промок.",
        "Кровь повсюду.",
        "Надо держаться.",
        "Не так...",
    },
    grip = {
        "Не могу нормально схватить..",
        "Пальцы не сжимаются.",
        "Просто выскользнула из руки.",
        "Не могу удержать...",
        "Рука так бесполезна.",
        "Давай... держи. Держи.",
        "Не могу ничего схватить.",
        "Рука меня не слушает.",
    },
    dropGun = {
        "Отдача выбила её прямо из руки..",
        "Я потерял оружие. Я потерял оружие.",
        "Отдало, и я не смог удержать.",
        "Оружие вылетело из руки..",
        "Так оружие не удержать...",
        "Выскользнуло.",
        "Я потерял оружие."
    },
    dropMelee = {
        "Оружие выскользнуло из руки.",
        "Оно просто... вылетело из руки.",
        "Пальцы отпустили рукоять.",
        "Не могу его удержать.",
        "Больше не могу сжимать.",
        "Слишком больно что-либо держать..",
        "Рука ничего не держит.",
    },
    stand = {
        "Нужно держать давление.",
        "Не перестаёт кровоточить.",
        "Рука горит.",
        "Надо продолжать держать.",
        "Не отпускай... Не отпускай.",
        "Становится тепло...",
        "Чувствую, как течёт по руке.",
        "Плохо. Очень плохо.",
        "Рукав весь мокрый.."
    },
    floor = {
        "Держу... не останавливается.",
        "Рука не двигается...",
        "Так тепло...",
        "Кто-нибудь... пожалуйста...",
        "Не отпускай. Продолжай давить.",
        "Не чувствую пальцев...",
        "Всё в крови на полу...",
    },
    help = {
        "Я здесь... помогите...",
        "Пожалуйста... моя рука...",
        "Не стойте просто так...",
        "Сильнее дави...",
        "Please...",
        "Не хочу умирать здесь.",
        "Нужен жгут..",
    },
    fade = {
        "Всё становится тихим...",
        "Вся рука холодная...",
        "Теперь не так больно...",
        "Свет гаснет...",
        "Неужели это...",
        "Не могу держать глаза открытыми...",
    },
    adrenaline = {
        "Не могу перестать дрожать..",
        "Мои руки твёрдые...",
        "Я ещё могу двигаться...",
        "Боль...",
        "Двигайся. Двигайся.",
        "Ещё не время... пожалуйста.",
    },
}

local function ThoughtStage(ply, st, org)
    if st.out then return nil end
    if st.fallen or IsValid(ply.FakeRagdoll) then
        if org.blood and org.blood < 3200 then return "fade" end
        if st.helperNear and (st.floorAge or 0) > 2 then return "help" end
        return "floor"
    end
    if (org.adrenaline or 0) >= 1.5 and not st.adrenalineSaid then
        return "adrenaline"
    end
    return "stand"
end

local function StartState(ply, st, now)
    local org = ply.organism
    st.start = now
    st.sides = st.sides or FindArmSides(org)
    st.side = st.side or (st.sides.R and "R" or "L")
    st.wound = st.wound or FindArmWound(org, st.side)
    st.painBase = math.Clamp((tonumber(org.pain) or 0) / 120, 0.15, 0.45)
    st.painT = st.painBase
    st.wigglePhase = 0
    st.hold = false
    st.holdEase = 0
    st.rag = nil
    st.ragSide = nil
    st.lastThought = nil
    st.nextThought = now + math.Rand(1.2, 2.2)
    st.nextSound = now + math.Rand(1.0, 3.0)
    st.prevAttack = ply:KeyDown(IN_ATTACK)
    st.nextGripThought = 0
    st.fallen = false
    st.floorAge = 0
    st.adrenalineSaid = false
    st.out = false
    st.music = (#VICTIM_MUSIC > 0) and VICTIM_MUSIC[math.random(#VICTIM_MUSIC)]
        or CFG.MUSIC_FALLBACK
    st.musicOn = false
    st.musicSent = false

    ply:SetNWBool("ZC_AA_Active", true)
    ply:SetNWBool("ZC_AA_Hold", false)

    PickThought(ply, THOUGHTS.cutArm)
    PlayPainSound(ply, st)

    if ply.AddNaturalAdrenaline then
        pcall(ply.AddNaturalAdrenaline, ply, CFG.ADRENALINE_START)
    end
    org.adrenaline = math.max(org.adrenaline or 0, CFG.ADRENALINE_START)
    org.adrenalineAdd = math.max(org.adrenalineAdd or 0, CFG.ADRENALINE_ADD)
    org.fear = math.max(org.fear or 0, 1)

    if CFG.MUSIC_DELAY >= 0 then
        timer.Simple(CFG.MUSIC_DELAY, function()
            if not IsValid(ply) or ply.ZC_ArmArtery ~= st or st.out or st.musicSent then
                return
            end
            st.musicSent = true
            st.musicOn = true
            SendMusic(ply, true, st.music)
        end)
    end

end

local function ClearState(ply)
    if not IsValid(ply) then return end
    local st = ply.ZC_ArmArtery
    ply.ZC_ArmArtery = nil
    if st then
        StopPainSound(st)
        SetHoldWound(ply, st, false)
    end
    ply:SetNWBool("ZC_AA_Active", false)
    ply:SetNWBool("ZC_AA_Hold", false)
    ResetArms(ply)
    SendMusic(ply, false)
end

local function ShouldSlowMeleeS(ply)
    local st = IsValid(ply) and ply.ZC_ArmArtery
    return st and st.sides and (st.sides.L or st.sides.R) or false
end

local function WrapMeleeSlowS(wep)
    if not IsValid(wep) or wep.ZC_WristSlowS
        or not IsMeleeWeaponForSlow(wep) then return end
    if not isfunction(wep.PrimaryAttack) then return end

    wep.ZC_WristSlowS = true
    local original = wep.PrimaryAttack
    wep.PrimaryAttack = function(self, ...)
        if ShouldSlowMeleeS(self:GetOwner()) then
            local now = CurTime()
            if now < (self.ZC_WristNextS or 0) then return end
            local wait = tonumber(self.WaitTime1)
                or tonumber(self.AttackTime) or 0.4
            self.ZC_WristNextS = now + math.max(0.05, wait * WRIST_MELEE_SLOW)
        end
        return original(self, ...)
    end
end

local function DropFumbledWeapon(ply, st, wep, vel, melee)
    if not IsValid(ply) or not IsValid(wep) then return end
    local class = wep:GetClass()

    ply:SetNWFloat("ZC_AA_FumbleAt", CurTime())

    if wep.RemoveFake then pcall(wep.RemoveFake, wep) end
    pcall(ply.DropWeapon, ply, wep, nil, vel)

    if vel and vel:LengthSqr() > 1 then
        timer.Simple(0, function()
            if not IsValid(wep) then return end
            local phys = wep:GetPhysicsObject()
            if IsValid(phys) then
                phys:Wake()
                phys:SetVelocity(vel)
                phys:AddAngleVelocity(VectorRand() * 220)
            end
        end)
    end

    if st then
        st.gripLost = true
        st.ragSide = nil
        if CurTime() >= (st.nextGripThought or 0) then
            st.nextGripThought = CurTime() + CFG.GRIP_THOUGHT_GAP
            PickThought(ply, melee and THOUGHTS.dropMelee or THOUGHTS.dropGun)
        end
    end
end

local function UpdatePlayer(ply, st, now, dt)
    local org = ply.organism
    if not (IsValid(ply) and ply:Alive() and org) then
        ClearState(ply)
        return
    end

    local sides = FindArmSides(org)
    if not next(sides) and st.selfCutWrist and LeftWristWound(org) then
        sides = { L = true }
    end
    if not next(sides) then
        ClearState(ply)
        return
    end
    st.sides = sides
    if not sides[st.side] then
        st.side = sides.R and "R" or "L"
        st.ragSide = nil
    end
    st.wound = FindArmWound(org, st.side)
    CapLimbArteryWounds(org)

    local activeWep = ply:GetActiveWeapon()
    if IsValid(activeWep) then WrapMeleeSlowS(activeWep) end

    local age = math.max(0, now - (st.start or now))
    local base = math.Clamp(st.painBase or 0.15, 0, 0.9)
    st.painT = base + (1 - base) * Smooth(age / CFG.PAIN_RAMP)
    local painT = st.painT

    local painScale = CFG.PAIN_SCALE or 1
    org.painadd = math.max(org.painadd or 0, painT * CFG.PAIN_ADD_MAX * painScale)
    org.avgpain = math.max(org.avgpain or 0, painT * CFG.PAIN_AVG_MAX * painScale)
    if sides.L then org.larm = math.max(org.larm or 0, painT * CFG.LIMB_MAX) end
    if sides.R then org.rarm = math.max(org.rarm or 0, painT * CFG.LIMB_MAX) end

    local out = (org.otrub and org.blood and org.blood <= 2400)
        or org.painUnconscious == true
        or (org.consciousness and org.consciousness < 0.1)
        or false
    if out and not st.out then
        st.out = true
        st.hold = false
        ply:SetNWBool("ZC_AA_Hold", false)
        StopPainSound(st)
        SetHoldWound(ply, st, false)
        ResetArms(ply)
        if st.musicOn then
            st.musicOn = false
            SendMusic(ply, false)
        end
    elseif not out then
        st.out = false
    end

    local attackNow = ply:KeyDown(IN_ATTACK)
    local attackPressed = attackNow and not st.prevAttack
    st.prevAttack = attackNow

    if sides.R and not out and attackPressed then
        local wep = ply:GetActiveWeapon()
        if IsValid(wep) and not IsHands(wep) and not wep.NoDrop then
            local melee = IsMelee(wep)

            if melee then
                local delay = (wep.AnimTime1 or (CFG.MELEE_SLIP_DELAY * 2)) * 0.5
                timer.Simple(delay, function()
                    if not IsValid(ply) or not IsValid(wep) then return end
                    if ply.ZC_ArmArtery ~= st then return end
                    if ply:GetActiveWeapon() ~= wep then return end
                    if math.random(CFG.FUMBLE_CHANCE) ~= 1 then return end

                    local aim = ply:GetAimVector()
                    local vel = aim * CFG.MELEE_SLIP_FORCE
                        + Vector(0, 0, CFG.MELEE_SLIP_UP)
                    DropFumbledWeapon(ply, st, wep, vel, true)
                end)
            else
                timer.Simple(0.1, function()
                    if not IsValid(ply) or not IsValid(wep) then return end
                    if ply.ZC_ArmArtery ~= st then return end
                    if ply:GetActiveWeapon() ~= wep then return end
                    if math.random(CFG.FUMBLE_CHANCE) ~= 1 then return end

                    local clip = (wep.Clip1 and wep:Clip1()) or -1
                    local loaded = clip ~= 0
                    local vel = Vector(0, 0, 0)
                    if loaded then
                        local aim = ply:GetAimVector()
                        local flat = Vector(aim.x, aim.y, 0)
                        if flat:LengthSqr() > 0.01 then flat:Normalize() end
                        vel = -flat * CFG.FUMBLE_RECOIL + Vector(0, 0, CFG.FUMBLE_RECOIL_UP)
                    end
                    DropFumbledWeapon(ply, st, wep, vel, false)
                end)
            end
        end
    end

    if not out and now >= (st.nextThought or 0) then
        st.nextThought = now + math.Rand(CFG.THOUGHT_MIN, CFG.THOUGHT_MAX)
        st.floorAge = (st.fallen or IsValid(ply.FakeRagdoll))
            and ((st.floorAge or 0) + (CFG.THOUGHT_MIN + CFG.THOUGHT_MAX) * 0.5) or 0
        local stage = ThoughtStage(ply, st, org)
        if stage then
            if stage == "adrenaline" then st.adrenalineSaid = true end
            PickThought(ply, THOUGHTS[stage])
        end
    end

    if not out and now >= (st.nextSound or 0) then
        st.nextSound = now + math.Rand(CFG.SOUND_MIN, CFG.SOUND_MAX)
        PlayPainSound(ply, st)
    end

    local fallen = IsValid(ply.FakeRagdoll)
    if fallen ~= st.fallen then
        st.fallen = fallen
        if fallen then
            st.hold = false
            st.holdEase = 0
            ply:SetNWBool("ZC_AA_Hold", false)
            SetHoldWound(ply, st, false)
            ResetArms(ply)
        end
    end
    st.floorAge = fallen and ((st.floorAge or 0) + dt) or 0

    local wantHold = not out and not fallen and ShouldHoldPose(ply, st)
    if wantHold then
        if not st.hold then
            st.hold = true
            st.holdEase = 0
            ply:SetNWBool("ZC_AA_SideR", st.side == "R")
            ply:SetNWBool("ZC_AA_Hold", true)
        end
        st.holdEase = math.min(1, st.holdEase + dt / CFG.HOLD_EASE)
        SetHoldWound(ply, st, true)
    elseif st.hold then
        st.hold = false
        st.holdEase = 0
        ply:SetNWBool("ZC_AA_Hold", false)
        SetHoldWound(ply, st, false)
        ResetArms(ply)
    end

    if fallen and not out and not ply.ZC_Neck and not ply.ZC_SelfCut
        and not ply.ZC_LegArtery then
        RagdollTick(ply, st, now, dt)
    else
        st.rag = nil
        st.ragSide = nil
    end
end

local function StartFor(ply, now)
    local org = ply.organism
    if not (IsValid(ply) and ply:Alive() and org) then return end

    local sides = FindArmSides(org)
    local wristCut = false
    if not next(sides) then
        if SelfCutWrist(ply, org) then
            sides = { L = true }
            wristCut = true
        else
            return
        end
    end

    local st = {
        sides = sides,
        side = sides.R and "R" or "L",
        selfCutWrist = wristCut,
    }
    ply.ZC_ArmArtery = st
    StartState(ply, st, now)
end

local scanAcc = 0
timer.Create("ZC_ArmArteryTick", CFG.TICK, 0, function()
    local now = CurTime()
    scanAcc = scanAcc + CFG.TICK

    if scanAcc >= CFG.SCAN_INTERVAL then
        scanAcc = 0
        for _, ply in ipairs(player.GetAll()) do
            if not ply.ZC_ArmArtery then
                StartFor(ply, now)
            end
        end
    end

    for _, ply in ipairs(player.GetAll()) do
        local st = ply.ZC_ArmArtery
        if st then
            UpdatePlayer(ply, st, now, CFG.TICK)
        end
    end
end)

hook.Add("PlayerSpawn", "ZC_ArmArteryClear", ClearState)
hook.Add("PlayerDeath", "ZC_ArmArteryClear", ClearState)
hook.Add("PostPlayerDeath", "ZC_ArmArteryClear", ClearState)
hook.Add("PlayerSilentDeath", "ZC_ArmArteryClear", ClearState)
hook.Add("Player_Death", "ZC_ArmArteryClear", ClearState)
hook.Add("Player Spawn", "ZC_ArmArteryClear", ClearState)
hook.Add("PlayerDisconnected", "ZC_ArmArteryClear", function(ply)
    if IsValid(ply) then ClearState(ply) end
end)

local function TestWound(ply, side)
    local org = ply.organism
    if not (IsValid(ply) and ply:Alive() and org) then return end
    local kind = string.lower(side) .. "armartery"
    local bone = "ValveBiped.Bip01_" .. side .. "_Forearm"
    org[kind] = 1
    org.arterialwounds = org.arterialwounds or {}
    table.insert(org.arterialwounds, {
        6, Vector(0, 0, 0), Angle(0, 0, 0), bone, CurTime(),
        Vector(0, 0, 1), kind,
    })
    ply:SetNetVar("arterialwounds", org.arterialwounds)
end

local function TestWrist(ply)
    local org = ply.organism
    if not (IsValid(ply) and ply:Alive() and org) then return end
    local bone = "ValveBiped.Bip01_L_Forearm"
    org.wounds = org.wounds or {}
    table.insert(org.wounds, {
        12, Vector(0, 0, 0), Angle(0, 0, 0), bone, CurTime(),
        Vector(0, 0, 1),
    })
    ply:SetNetVar("wounds", org.wounds)
    ply.ZC_SelfCut = { mode = "wrist", start = CurTime() }
end

local function ResolveTestPly(ply)
    if IsValid(ply) then return ply end
    if IsListenServerHost then
        local ok, host = pcall(IsListenServerHost)
        if ok and IsValid(host) then return host end
    end
    return player.GetAll()[1]
end

local function CanUseTest(ply)
    if not IsValid(ply) then return true end
    if game.SinglePlayer() then return true end
    return (ply.IsSuperAdmin and ply:IsSuperAdmin())
        or (ply.IsAdmin and ply:IsAdmin()) or false
end

local function RunArmTest(ply, args)
    local caller = ply
    ply = ResolveTestPly(ply)
    if not CanUseTest(caller) then
        return
    end
    local a = string.upper((args and args[1]) or "R")
    if a == "WRIST" or a == "W" then
        TestWrist(ply)
        ClearState(ply)
        StartFor(ply, CurTime())
        return
    end
    if a == "L" then
        TestWound(ply, "L")
    elseif a == "BOTH" or a == "B" then
        TestWound(ply, "L")
        TestWound(ply, "R")
    else
        TestWound(ply, "R")
    end
    ClearState(ply)
    StartFor(ply, CurTime())
    if not IsUnarmed(ply) then
        local hands = ply:GetWeapon("weapon_hands_sh")
        if IsValid(hands) then pcall(ply.SelectWeapon, ply, "weapon_hands_sh") end
    end
end

local function RunArmReset(ply)
    local caller = ply
    ply = ResolveTestPly(ply)
    if not CanUseTest(caller) then
        return
    end
    local org = ply.organism
    if org then
        for i = #(org.arterialwounds or {}), 1, -1 do
            local w = org.arterialwounds[i]
            if w[7] == "larmartery" or w[7] == "rarmartery" then
                table.remove(org.arterialwounds, i)
            end
        end
        org.larmartery = 0
        org.rarmartery = 0
        if IsValid(ply) then ply:SetNetVar("arterialwounds", org.arterialwounds) end
    end
    ClearState(ply)
end

concommand.Add("armartery_test", function(ply, cmd, args) RunArmTest(ply, args) end)
concommand.Add("armartery_reset", function(ply) RunArmReset(ply) end)

net.Receive("ZC_ArmTest", function(_, ply)
    local which = net.ReadString()
    local arg1 = net.ReadString()
    if which == "test" then
        RunArmTest(ply, { arg1 })
    elseif which == "reset" then
        RunArmReset(ply)
    end
end)

hook.Add("PlayerSay", "ZC_ArmTestChat", function(ply, text)
    if not IsValid(ply) then return end
    local msg = string.lower(text or "")
    if string.sub(msg, 1, 15) == "!armartery_test" then
        local arg = string.Trim(string.sub(text, 16))
        RunArmTest(ply, { arg })
        return ""
    elseif msg == "!armartery_reset" then
        RunArmReset(ply)
        return ""
    end
end)

hook.Add("Org Clear", "ZC_ArmArteryOrgClear", function(org)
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

hook.Add("Move", "ZC_ArmWristSpeedFloor", function(ply, mv)
    local st = IsValid(ply) and ply.ZC_ArmArtery
    if not st or not st.sides or not (st.sides.L or st.sides.R) then return end
    if not ply:OnGround() then return end

    local buttons = mv:GetButtons() or 0
    if ply:Crouching() or bit.band(buttons, IN_DUCK) ~= 0 then return end
    local f = (bit.band(buttons, IN_FORWARD) ~= 0 and 1 or 0)
        - (bit.band(buttons, IN_BACK) ~= 0 and 1 or 0)
    local s = (bit.band(buttons, IN_MOVERIGHT) ~= 0 and 1 or 0)
        - (bit.band(buttons, IN_MOVELEFT) ~= 0 and 1 or 0)
    if f == 0 and s == 0 then return end

    local sprint = bit.band(buttons, IN_SPEED) ~= 0
    local base = sprint and (ply:GetRunSpeed() or 400)
        or (ply:GetWalkSpeed() or 200)
    if ply:Crouching() then
        local mult = ply.GetCrouchedWalkSpeed and ply:GetCrouchedWalkSpeed() or 0.5
        base = base * mult
    end

    local floorSpeed = base * 0.85
    local max = mv:GetMaxSpeed() or 0
    if max < floorSpeed then mv:SetMaxSpeed(floorSpeed) end
    local client = mv:GetMaxClientSpeed()
    if client and client > 0 and client < floorSpeed then
        mv:SetMaxClientSpeed(floorSpeed)
    end

    local fv = mv:GetForwardSpeed() or 0
    local sv = mv:GetSideSpeed() or 0
    local cur = math.sqrt(fv * fv + sv * sv)
    if cur > 1 and cur < floorSpeed * 0.85 then
        local scale = floorSpeed / cur
        mv:SetForwardSpeed(fv * scale)
        mv:SetSideSpeed(sv * scale)
    end
end)
