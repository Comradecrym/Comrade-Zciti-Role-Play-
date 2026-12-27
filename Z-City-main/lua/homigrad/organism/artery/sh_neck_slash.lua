if SERVER then
    AddCSLuaFile()
    util.AddNetworkString("ZC_NeckState")
    util.AddNetworkString("ZC_NeckMusic")
    util.AddNetworkString("ZC_NeckMusicStop")
    util.AddNetworkString("ZC_NeckVoicePress")
    util.AddNetworkString("ZC_NeckRetryAnim")
    util.AddNetworkString("ZC_NeckTest")
end

local CFG = {
    ARTERY_CHANCE     = 14,
    NECK_HIT_DIST     = 16,

    NECK_BONE         = "ValveBiped.Bip01_Neck1",
    BURST_BASE        = 16,
    BURST_PER_SEV     = 38,
    DRAIN_PER_SEC     = 450,
    UNCON_DRAIN_MULT  = 0.3,
    DEATH_BLOOD       = 600,
    DEATH_AFTER_UNCON = 32,
    PASS_OUT_BLOOD    = 2400,
    CONSCIOUS_GRACE   = 3.0,
    PEDAL_STOP_BUFFER = 350,

    PAIN_CAP          = 78,
    PAIN_FALL         = 0.08,
    HOLD_SHOCK        = true,
    SHOCK_CEIL        = 28,
    BURST_TIME        = 1.0,

    DROP_MIN          = 0.3,
    DROP_MAX          = 1.6,
    KEEP_WEAPON_CHANCE = 0.3,
    LET_GO_MIN        = 0.35,
    LET_GO_MAX        = 0.9,

    STUMBLE_SMALL_MIN  = 1.0,
    STUMBLE_SMALL_MAX  = 10.0,
    STUMBLE_NORMAL_MIN = 0.3,
    STUMBLE_NORMAL_MAX = 5.0,
    INSTANT_NORMAL    = 0.25,
    LARGE_STAND_DELAY = 0.5,

    FALL_SMALL_TIME   = 2.8,
    SMALL_BALANCE_MIN = 0.9,
    SMALL_BALANCE_MAX = 1.7,
    SMALL_BALANCE_TILT = 50,
    SLOW_PEDAL_RATE   = 0.65,
    SLOW_PEDAL_AMP    = 0.32,
    SLOW_PEDAL_BURST_MIN = 1.2,
    SLOW_PEDAL_BURST_MAX = 2.0,
    SLOW_PEDAL_PAUSE_MIN = 1.5,
    SLOW_PEDAL_PAUSE_MAX = 7.5,
    PANIC_STAND_SPEED = 90,
    PANIC_GESTURE_MIN = 0.7,
    PANIC_GESTURE_MAX = 1.4,

    GROUND_DIST      = 90,
    AIR_ENTER        = 64,
    AIR_EXIT         = 36,
    AIR_KICK_RATE    = 2.6,
    BUCK_SPEED       = 160,
    BUCK_RATE        = 2.0,
    CATCH_DIST       = 30,

    PEDAL_SMALL_MAX  = 0.3,
    PEDAL_MID_MAX    = 0.6,
    PEDAL_MID        = 0.40,
    PEDAL_BIG        = 0.70,
    PEDAL_BULLET     = 0.90,
    PEDAL_LARGE_MIN  = 0.7,
    PEDAL_RATE       = 2.2,
    PEDAL_GAIN       = 12,
    PEDAL_MAX        = 420,
    BICYCLE_RATE     = 3.6,
    BICYCLE_GAIN     = 18,
    BICYCLE_MAX      = 700,
    PEDAL_DOWN_CHANCE = 0.35,
    LEG_L1           = 18,
    LEG_L2           = 18,
    LEG_EXTEND       = 10,
    LEG_TUCK         = 130,
    KNEE_BEND        = 140,
    FLIP_FWD         = "auto",

    PRESS_FORCE      = 120,
    PRESS_TORQUE     = 14,
    KICK_DECAY_TIME  = 26,
    WIGGLE_TIME      = 2.5,
    WIGGLE_FORCE     = 0.25,
    OUT_TWITCH_MIN   = 1.2,
    OUT_TWITCH_MAX   = 3.8,
    OUT_TWITCH_FADE  = 24,
    TURN_KICK_RATE   = 55,
    TURN_KICK_TIME   = 0.9,
    TURN_KICK_CD     = 0.6,

    SWIM_ARM_R       = 30,
    SWIM_ARM_RATE    = 1,
    SWIM_HAND_FREE   = 1.5,

    REACH_DELAY_MIN  = 0.8, REACH_DELAY_MAX = 2.0,
    REACH_TIME_MIN   = 2.5, REACH_TIME_MAX = 4.5,
    REACH_DIST       = 34,
    HELP_DIST        = 1200, HELP_REACH_CHANCE = 1.0,

    ARM_FRONT_DEPTH   = 7,
    ARM_FRONT_BLEND   = 0.20,
    ARM_FRONT_GAIN    = 10,
    ARM_FRONT_MAX     = 180,

    FINGER_CURL      = { R = Angle(0, -72, 0), L = Angle(0, -72, 0) },
    THUMB_CURL       = { R = Angle(-38, 35, 0), L = Angle(-38, 35, 0) },
    THUMB_SCALE      = 0.62,

    TORSO_MASS_KICK  = 6,
    MAX_UP_SPEED     = 70,
    HALT_TIME        = 1.0,
    RELEASE_TIME     = 2.0,
    ROLL_FORCE       = 70,
    CURL_START       = 0.55,
    CURL_GAIN        = 8,
    CURL_MAX         = 220,

    LOCK_GET_UP      = true,
    HIT_WINDOW       = 1.5,
    AUTO_TRIGGER     = true,
    TICK             = 0.03,

    DISABLE_VOICE    = true,
    VOMIT_ON_VOICE   = true,
    VOMIT_COOLDOWN   = 6,
    VOMIT_SOUND_LEVEL = 30,

    POCKET_ARTERY_MIN = 9,
    POCKET_ARTERY_MAX = 15,
    POCKET_ARTERY_DRAIN = 0.35,

    SUPPRESS_SOUND_PATHS = {
        "zcitysnd/real_sonar",
        "snds_jack_hmcd_breathing",
        "vomit/",
    },

    DROWN_TIME       = 7,
    WATER_CLOUD_EVERY = 0.5,

    MUSIC_FOLDER     = "neckslash/victimmusic",
    MUSIC_FILE       = "neckslash/entering_zero_g.mp3",
    MUSIC_VOLUME     = 0.8,
    MUSIC_DELAY      = 0.6,
    MUSIC_FADE_IN    = 7,
    MUSIC_FADE_OUT   = 7,

    OVERLAY            = true,
    OVERLAY_RAMP_SMALL = 26,
    OVERLAY_RAMP_LARGE = 7,
    OVERLAY_BLOOD_SPEED = 0.55,

    THOUGHT_MIN     = 3.5,
    THOUGHT_MAX     = 6.0,

    SMALL_CLASSES = { "weapon_pocketknife", "weapon_hammer", "weapon_hg_bottlebroken" },
    NORMAL_CLASSES = { "weapon_buck200knife", "weapon_sogknife", "weapon_hg_glassshard",
        "weapon_hg_glassshard_taped", "weapon_melee" },
    LARGE_CLASSES = { "weapon_crowbar", "weapon_hg_crowbar", "weapon_hg_crowbar_gordon", "weapon_tomahawk", "weapon_hg_machete",
        "weapon_hg_axe", "weapon_hatchet" },
}

local FALLBACK_SOUNDS = {
    male = {
        "zcitysnd/real_sonar/male_cough1.mp3",
        "ambient/voices/cough1.wav",
        "player/pl_pain5.wav",
        "physics/flesh/flesh_impact_hard1.wav",
    },
    female = {
        "zcitysnd/real_sonar/female_cough1.mp3",
        "ambient/voices/cough2.wav",
        "player/pl_pain6.wav",
        "physics/flesh/flesh_impact_hard1.wav",
    },
}

local KNOWN_SLASH_FILES = {
    male = {
        "neckslash/male/guy throat.mp3",
        "neckslash/male/male 1  for mod.mp3",
        "neckslash/male/male 2 for mod.mp3",
        "neckslash/male/peak.mp3",
        "neckslash/male/universal for mod 1.mp3",
        "neckslash/male/yeah.mp3",
    },
    female = {
        "neckslash/female/choki.mp3",
        "neckslash/female/female 1 for mod.mp3",
        "neckslash/female/female 2  for mod.mp3",
        "neckslash/female/female 3.mp3",
        "neckslash/female/universal for mod 1.mp3",
        "neckslash/female/yeah.mp3",
    },
}
local DEATH_SOUND = "physics/flesh/flesh_impact_hard3.wav"

local function Smooth(x)
    x = math.Clamp(x, 0, 1)
    return x * x * (3 - 2 * x)
end

local function IsServerOwner(ply)
    if not IsValid(ply) then return false end
    if game.SinglePlayer() then return true end
    if ply.IsListenServerHost then
        local ok, host = pcall(ply.IsListenServerHost, ply)
        if ok and host then return true end
    end
    if IsListenServerHost then
        local ok, host = pcall(IsListenServerHost)
        if ok and host == ply then return true end
    end
    if ply.IsSuperAdmin and ply:IsSuperAdmin() then return true end
    if ply.IsAdmin and ply:IsAdmin() then return true end
    return false
end

if CLIENT then

    local overlayCvar = CreateClientConVar("neckslash_overlay", "1", true, false,
        "показывать экран кровотечения (0 = полностью выключено)")
    local ov = { active = false, start = 0, blood = 1, bpm = 70, out = false, sev = 0.5,
        cover = 0, flashAt = 0, lastMsg = 0, wasAlive = true }

    local function WipeOverlay()
        ov.active, ov.out, ov.cover = false, false, 0
        ov.lastMsg = 0
    end

    net.Receive("ZC_NeckState", function()
        local active = net.ReadBool()
        local blood = net.ReadUInt(8) / 255
        local bpm = math.max(net.ReadUInt(10), 30)
        local outNow = net.ReadBool()
        local sev = net.ReadUInt(8) / 255

        if not active then
            local lp = LocalPlayer()
            if ov.active and not ov.out and IsValid(lp) and lp:Alive()
                and CurTime() - (ov.lastMsg or 0) < 1.0 then
                return
            end
            WipeOverlay()
            return
        end

        ov.blood, ov.bpm, ov.out, ov.sev = blood, bpm, outNow, sev
        ov.lastMsg = CurTime()
        if not ov.active then
            ov.start = CurTime()
            ov.flashAt = CurTime()
        end
        local ply = LocalPlayer()
        ov.active = IsValid(ply) and ply:Alive()
        if not ov.active or ov.out then ov.cover = 0 end
    end)

    local function NeckDown()
        local lp = LocalPlayer()
        return IsValid(lp) and lp:GetNWBool("ZC_NeckDown", false)
    end

    hook.Add("PlayerBindPress", "ZC_NeckBindBlock", function(ply, bind, pressed)
        if not IsValid(ply) or ply ~= LocalPlayer() then return end
        if not pressed then return end
        if string.find(bind, "voice", 1, true) then
            if NeckDown() or (ov and ov.active) then
                net.Start("ZC_NeckVoicePress")
                net.SendToServer()
                return true
            end
            return
        end
        if not NeckDown() then return end
        local blocked = {
            ["+menu"] = true,
            ["+menu_context"] = true,
            ["gm_showspare1"] = true,
            ["gm_showspare2"] = true,
            ["gm_showhelp"] = true,
            ["gm_showteam"] = true,
        }
        if blocked[bind] then return true end
    end)

    local voiceWasDown = false
    hook.Add("Think", "ZC_NeckNoRadial", function()
        local down = NeckDown()
        if down and not voiceWasDown then
            RunConsoleCommand("-voicerecord")
        end
        voiceWasDown = down
        if not down then return end

        if IsValid(MENUPANELHUYHUY) then
            MENUPANELHUYHUY:Remove()
            MENUPANELHUYHUY = nil
        end
        if IsValid(menuPanel) then
            menuPanel:Remove()
            menuPanel = nil
        end
    end)

    net.Receive("ZC_NeckRetryAnim", function()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        lp.suiciding = true
        timer.Simple(0.7, function()
            if IsValid(lp) then lp.suiciding = false end
        end)
    end)

    local splats = {}
    local function GetSplats()
        if #splats > 0 then return splats end
        for _, n in ipairs({ "effects/blood_core", "effects/blood" }) do
            local m = Material(n)
            if m and not m:IsError() then table.insert(splats, m) end
        end
        if #splats == 0 then splats = { Material("effects/blood_core") } end
        return splats
    end

    local function Hash(n)
        n = (n * 73856093) % 2147483647
        return (n % 100000) / 100000
    end

    hook.Add("PlayerSpawn", "ZC_NeckOverlayWipe", function(ply)
        if ply == LocalPlayer() then
            ov.active, ov.out, ov.cover = false, false, 0
        end
    end)

    hook.Add("PlayerDeath", "ZC_NeckOverlayWipe2", function(ply)
        if ply == LocalPlayer() then
            ov.active, ov.out, ov.cover = false, false, 0
        end
    end)
    hook.Add("PlayerInitialSpawn", "ZC_NeckOverlayWipe3", function(ply)
        if ply == LocalPlayer() then
            ov.active, ov.out, ov.cover = false, false, 0
        end
    end)

    hook.Add("Think", "ZC_NeckDeadStrip", function()
        hook.Remove("Post Post Pre Post Processing", "organism-effects")
        local lp = LocalPlayer()
        if not IsValid(lp) then return end

        local alive = lp:Alive()
        if alive ~= ov.wasAlive then
            ov.wasAlive = alive
            WipeOverlay()
        end

        if (ov.active or ov.out) and CurTime() - ov.lastMsg > 0.9 then
            WipeOverlay()
        end

        if not alive or ov.out then
            ov.active, ov.cover = false, 0
        end
    end)

    hook.Add("HUDPaint", "ZC_NeckOverlay", function()
        if not CFG.OVERLAY or not overlayCvar:GetBool() then return end
        local now, ft = CurTime(), FrameTime()

        local lp = LocalPlayer()
        if not IsValid(lp) or not lp:Alive() then
            ov.active, ov.out, ov.cover = false, false, 0
            return
        end

        local target = 0
        if ov.active and not ov.out then
            local bloodK = math.Clamp((1 - ov.blood) / CFG.OVERLAY_BLOOD_SPEED, 0, 1)
            local rampTime = Lerp(ov.sev, CFG.OVERLAY_RAMP_SMALL, CFG.OVERLAY_RAMP_LARGE)
            target = math.max(bloodK, Smooth((now - ov.start) / rampTime))
        end
        local speed = ov.out and 4 or (ov.active and 0.7 or 2.0)
        if ov.out then target = 0 end
        ov.cover = Lerp(math.min(ft * speed, 1), ov.cover, target)
        local c = ov.cover
        if c < 0.02 then return end

        local sw, sh = ScrW(), ScrH()
        local cx, cy = sw * 0.5, sh * 0.5
        local maxR = math.sqrt(cx * cx + cy * cy)

        local ph = (now * ov.bpm / 60) % 1
        local beat = 0.72 + 0.28 * math.exp(-ph * 6)
        local sevK = 0.35 + 0.65 * ov.sev

        local mats = GetSplats()
        for s = 1, 16 do
            local baseAng = (s - 1) / 16 * math.pi * 2
            local wobble = math.sin(now * 0.7 + s * 1.7) * 0.10
            local count = math.floor(c * 8 + 0.5)
            for i = 1, count do
                local h1 = Hash(s * 97 + i * 31)
                local h2 = Hash(s * 57 + i * 7)
                local h3 = Hash(s * 11 + i * 89)
                local ang = baseAng + (h1 - 0.5) * (math.pi * 2 / 16) + wobble + baseAng
                local depth = (Smooth(((i - 1) + h2) / 8) * 0.82 + 0.05) * c
                local size = (h3 * 0.6 + 0.55) * (0.30 + 0.75 * c) * maxR * (0.35 + 0.4 * sevK)
                local dist = maxR * (1 - depth * 0.85) + size * 0.15
                local alpha = math.Clamp((0.45 + 0.55 * h2) * 190 * math.min(c * 1.4, 1) * beat, 0, 255)
                if alpha >= 4 then
                    surface.SetMaterial(mats[math.floor(h3 * #mats) + 1] or mats[1])
                    surface.SetDrawColor(55 + 45 * h1, 2, 2, alpha)
                    surface.DrawTexturedRectRotated(cx + math.cos(ang) * dist, cy + math.sin(ang) * dist,
                        size, size * (0.75 + 0.35 * h2), math.deg(ang) + h2 * 180)
                end
            end
        end
    end)

    hook.Add("RenderScreenspaceEffects", "ZC_NeckPostProcess", function()
        if not CFG.OVERLAY or not overlayCvar:GetBool() then return end
        local lp = LocalPlayer()
        if ov.out or not IsValid(lp) or not lp:Alive() then
            ov.cover = 0
            return
        end
        local c = ov.cover
        if c < 0.02 then return end
        DrawColorModify({
            ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
            ["$pp_colour_brightness"] = -0.06 * c, ["$pp_colour_contrast"] = 1 + 0.04 * c,
            ["$pp_colour_colour"] = 1 - 0.55 * c,
        })
        if c > 0.45 then DrawMotionBlur(0.15, 0.35 * c, 0.012) end
    end)

    hook.Remove("Post Post Pre Post Processing", "organism-effects")
    hook.Add("InitPostEntity", "ZC_NeckKillOldPP", function()
        hook.Remove("Post Post Pre Post Processing", "organism-effects")
    end)

    local adrenalineSharpen = 0
    local hgPotato = (hg and hg.ConVars and hg.ConVars.potatopc) or nil
    hook.Add("Post Post Pre Post Processing", "ZC_NeckOrganismPP", function()
        local ply = IsValid(lply) and lply or LocalPlayer()
        if not IsValid(ply) then return end
        local spec = IsValid(ply:GetNWEntity("spect")) and ply:GetNWEntity("spect")
        local org = (ply:Alive() and ply.organism) or (viewmode == 1 and IsValid(spec) and spec.organism) or nil
        if not org or not org.brain then return end
        if not ply:Alive() then return end

        local adrenaline = org.adrenaline or 0
        local pain, brain = org.pain or 0, org.brain or 0
        local blood = org.blood or 5000
        local o2 = org.o2 and org.o2[1] or 30
        local analgesia = org.analgesia or 0
        local disorientation = (org.disorientation or 0) + (amtflashed or 0) * 5

        adrenalineSharpen = Lerp(math.min(FrameTime() * 15, 1), adrenalineSharpen,
            math.min(math.min(adrenaline, 2), 1.5))
        DrawSharpen(adrenalineSharpen * 2, adrenalineSharpen * 1)

        local newpain = pain - 10
        if newpain > 0 then
            local blur = math.max(newpain / 30 + brain * 10, 0) / 30
            if blur > 0 then DrawMaterialOverlay("sprites/mat_jack_hmcd_scope_aberration", blur) end
        end

        local k2 = (30 - o2) / 30 + (1 - (consciousnessLerp or 1)) * 1
        local k3 = ((5000 / math.max(blood, 1000)) - 1) * 1.5
        local potato = hgPotato and hgPotato:GetBool() or false
        if (adrenalineSharpen > 0) or (k2 > 0) or (k3 > 0) or brain > 0 then
            if not potato then
                DrawToyTown(2, (k3 * 3 + k2 * 1 + brain * 10) * ScrH() / 2)
            end
        end

        if analgesia > 1 then
            DrawMaterialOverlay("particle/warp4_warp_noz", -(analgesia - 0.5) * math.sin(CurTime()) * 5 / 150)
        end

        if (disorientation > 4 or brain > 0) then
            local add2 = math.max(math.min(disorientation / 5, 1), 0)
            if disorientation > 4 then
                DrawMotionBlur(0.15 - math.Clamp(add2 * 0.1, 0, 0.1), add2 * 1.5, 0.001)
            end
            if disorientation > 8 then
                local mul = math.Clamp((disorientation - 8) / 50, 0, 0.2)
                local time = CurTime() * 3
                local ang1 = Angle(
                    math.cos(time) + math.sin(time * 0.5) + math.sin((time - 5) * 1.1),
                    math.sin(time) + math.cos(time * 0.5) + math.sin((time + 1) * 1.1), 0)
                ViewPunch(ang1 * mul * 0.125)
            end
        end

        local ent = IsValid(ply.FakeRagdoll) and ply.FakeRagdoll or ply
        if IsValid(ent) and ent.Blinking and ply:Alive() then
            if amtflashed and amtflashed > 0.1 and amtflashed < 0.8 and ent.Blinking > 0.1 then
                surface.SetDrawColor(0, 0, 0, 255)
                surface.DrawRect(-1, -1, ScrW() + 1, ScrH() + 1)
            end
        end
    end)

    local tinnitusFactor
    local hgGopro = GetConVar("hg_gopro")
    local lastCmd = 0
    hook.Add("Think", "ZC_NeckDSP", function()
        local ply = IsValid(lply) and lply or LocalPlayer()
        if not IsValid(ply) or not ply:Alive() then return end
        local org = ply.organism
        if not org then return end

        tinnitusFactor = Lerp(FrameTime() * 2.5, tinnitusFactor or 0,
            math.min(math.max(math.max((ply.tinnitus or 0) - CurTime(), 0) * 7.5, 0), 120))
        local t2 = math.floor((tinnitusFactor or 0) + (hook.Run("ModifyTinnitusFactor", tinnitusFactor) or 0))

        local time = CurTime()
        if time < lastCmd then return end
        lastCmd = time + 0.1

        local normaldsp = hgGopro and hgGopro:GetBool() and 55 or 0
        if org.otrub then
            if isnumber(zb and zb.ROUND_STATE) and zb.ROUND_STATE ~= 1 then
                ply:SetDSP(0)
                ply:ConCommand("soundfade " .. t2 .. " 25")
            else
                ply:SetDSP(17)
                ply:ConCommand("soundfade 100 25")
            end
        else
            ply:ConCommand("soundfade " .. t2 .. " 25")
            local dis = (org.disorientation or 0) + (amtflashed or 0) * 5
            if (dis > 3) or (org.brain or 0) > 0.2 or ply.PlayerClassName == "headcrabzombie" then
                ply:SetDSP(130)
            else
                ply:SetDSP(ply.suiciding and 130 or normaldsp)
            end
        end
    end)

    local music = { ch = nil, want = false, t0 = 0, vol = 0, path = nil }
    local function StopMusicNow()
        music.want = false
        if IsValid(music.ch) then music.ch:Stop() end
        music.ch = nil
    end

    net.Receive("ZC_NeckMusicStop", function()
        StopMusicNow()
    end)

    net.Receive("ZC_NeckMusic", function()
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

    hook.Add("Think", "ZC_NeckMusicFade", function()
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

    hook.Add("Player Spawn", "ZC_NeckMusicWipe", function(ply)
        if ply == LocalPlayer() then music.want = false end
    end)

    local function ForwardNeck(cmd, args)
        net.Start("ZC_NeckTest")
        net.WriteString(cmd)
        net.WriteTable(args or {})
        net.SendToServer()
    end
    concommand.Add("neckslash_test", function(_, _, args) ForwardNeck("test", args) end)
    concommand.Add("neckslash_suicide", function() ForwardNeck("suicide", {}) end)
    concommand.Add("neckslash_reset", function() ForwardNeck("reset", {}) end)

    return
end

local AUDIO_EXT = { wav = true, mp3 = true, ogg = true, flac = true }
local function AddRes(path)
    if file.Exists(path, "GAME") then resource.AddSingleFile(path) end
end
AddRes("sound/" .. CFG.MUSIC_FILE)

local SLASH_FILES = { male = {}, female = {} }
local VICTIM_MUSIC = {}
do
    for _, sub in ipairs({ "male", "female", "victimmusic" }) do
        local files = {}
        local base = "sound/neckslash/" .. sub
        files = file.Find(base .. "/*", "GAME") or {}
        for _, f in ipairs(files) do
            local ext = string.lower(string.GetExtensionFromFilename(f) or "")
            if AUDIO_EXT[ext] then
                local path = "neckslash/" .. sub .. "/" .. f
                if not string.find(f, "  ", 1, true)
                    and file.Exists("sound/" .. path, "GAME") then
                    AddRes("sound/" .. path)
                    if sub == "male" or sub == "female" then
                        table.insert(SLASH_FILES[sub], path)
                    else
                        table.insert(VICTIM_MUSIC, path)
                    end
                end
            end
        end
    end
end

local SUPPRESS = CFG.SUPPRESS_SOUND_PATHS
local function ShouldSuppress(name)
    if not name then return false end
    local lower = string.lower(name)
    for _, part in ipairs(SUPPRESS) do
        if string.find(lower, part, 1, true) then return true end
    end
    return false
end

local META = FindMetaTable("Entity")
local ENTITY_EMITSOUND = META.EmitSound
function META:EmitSound(name, ...)
    local owner = IsValid(self.ply) and self.ply:IsPlayer() and self.ply or nil
    if not owner and self:IsRagdoll() then
        local p = self:GetNWEntity("ply")
        if IsValid(p) and p:IsPlayer() then owner = p end
    end
    local st = self.ZC_Neck or (owner and owner.ZC_Neck)
    if (self.ZC_NeckMute or 0) > CurTime() then return end
    if IsValid(owner) and (owner.ZC_NeckMute or 0) > CurTime() then return end
    if st and not st.bypass and ShouldSuppress(name) then return end
    return ENTITY_EMITSOUND(self, name, ...)
end

local function EmitBypass(ent, name, ...)
    if not IsValid(ent) then return end
    local st = ent.ZC_Neck
    local owner = IsValid(ent.ply) and ent.ply:IsPlayer() and ent.ply or nil
    if not owner and ent:IsRagdoll() then
        local p = ent:GetNWEntity("ply")
        if IsValid(p) and p:IsPlayer() then owner = p end
    end
    local ownerSt = owner and owner.ZC_Neck
    local prev, ownerPrev
    if st then prev = st.bypass; st.bypass = true end
    if ownerSt and ownerSt ~= st then ownerPrev = ownerSt.bypass; ownerSt.bypass = true end
    ENTITY_EMITSOUND(ent, name, ...)
    if st then st.bypass = prev end
    if ownerSt and ownerSt ~= st then ownerSt.bypass = ownerPrev end
end

local THOUGHTS = {
    slash = {
        small = {
            "Это... моя кровь?",
            "Это моя...",
            "Тёплая..",
            "Не может быть..",
            "Это просто царапина. Просто царапина.",
            "Не смотри вниз. Не смотри вниз.",
            "Мои руки красные...",
        },
        normal = {
            "Это... моя кровь?",
            "Ох, блядь...",
            "Выходит слишком быстро...",
            "Моя шея..",
            "Кто-нибудь, помогите!",
            "Чувствую, как это течёт по груди...",
            "Нет, не так...",
            "Держи руку на ране. Держи руку на ране.",
            "Почему так громко?",
            "я не могу это остановить..",
        },
        large = {
            "КРОВЬ ПОВСЮДУ",
            "МОЯ ШЕЯ... ОНА ОТКРЫТА",
            "БЛИН... БЛИН... МОЯ ШЕЯ",
            "Не останавливается. Не останавливается.",
            "Слышу, как это капает на пол...",
            "Кто-нибудь... кто угодно...",
            "Я умру здесь.",
            "Не отпускай. Не отпускай.",
            "Этого не может быть...",
        },
    },
    balance = {
        "Ещё не время. Ещё не время.",
        "Дыши. Дыши.",
        "Комната кренится...",
        "Держи рану. Просто держи.",

    },
    fall = {
        "Пол поднимается...",
        "Нет... нет... нет...",
        "Вот и всё...",
        "Я не могу это остановить...",
    },
    air = {
        "Я падаю...",
    },
    floor = {
        "Дави сильнее... не отпускай...",
        "Так тепло...",
        "Кто-нибудь... кто угодно...",
        "Голова пульсирует...",
        "Не могу встать...",
        "Ноги не слушаются...",
        "Это всё? Это всё?",
        "Не засыпай... не засыпай...",
        "Позовите кого-нибудь..",
        "Не оставляйте меня здесь.",
    },
    floorSmall = {
        "Просто порез. Это просто порез.",
        "Когда стало так холодно?",
        "Мои ноги... почему они не двигаются?",

    },
    floorSevere = {
        "КРОВЬ ПОВСЮДУ",
        "МОЯ ШЕЯ... ОНА ОТКРЫТА",
        "Дави сильнее... не отпускай...",
        "БЛИН... БЛИН... МОЯ ШЕЯ",
        "Во рту кровь...",
        "Я чувствую вкус...",
        "Не дайте мне умереть здесь.",
        "Кто-нибудь, помогите. Пожалуйста.",
        "Останься со мной. Останься со мной.",
        "Не могу... удержать...",
    },
    help = {
        "Помогите... пожалуйста...",
        "Не стойте просто так...",

    },
    fade = {
        "Всё становится тихим...",
        "Тишина растёт..",
        "Не чувствую рук...",
        "Теперь не так больно...",
        "Это... так ощущается смерть?",
        "Скажите им... скажите, что мне жаль...",
        "Не могу держать глаза открытыми...",
        "Тепло... почему так тепло...",
        "Чёрт.. всё темнеет..",
        "Ничего не вижу..",
        "Простите меня..",
    },
    water = {
        "Вода... она краснеет...",
        "Не... могу... дышать...",
        "Во рту кровь...",
        "Течение тянет меня...",
    },
    vomit = {
        "Я захлёбываюсь...",
        "Я даже не могу позвать...",
        "Оно поднимается...",
        "Не хватает воздуха...",
    },
    adrenaline = {
        "Мои руки твёрдые...",
        "Я ещё могу двигаться...",
        "Боль затихла...",
        "Продолжай. Продолжай.",
        "Ещё не время. Я не закончил.",
    },
    suicideStand = {
        "Вот, значит, как всё кончается...",
        "Скоро даже больно не будет.",
        "Простите... всех...",
        "Я ни о чём не жалею.",
        "Неужели всё кончится вот так?",
        "Никогда не думал, что уйду вот так..",
        "Чёрт.. надо было использовать пистолет..",
        "Один порез. Уже всё.",
        "Не думай. Не думай.",
        "Finally.",
        "Я готов...",
        "Пути назад уже нет...",
        "ЧЁРТ.. Я УЖЕ ЖАЛЕЮ..",
    },
    suicideFall = {
        "Простите...",
        "Просто отпусти...",
    },
    suicideFloor = {
        "Как тихо...",
        "Никого не зовите...",
        "Просто пусть будет что будет...",
        "Не чувствую рук...",
        "Никто не должен это видеть.",

    },
    suicideFade = {
        "Становится холодно...",
        "Больше не больно...",
        "Надеюсь, они поймут...",
        "Я больше не боюсь...",
        "Всё так тихо...",
        "Чёрт.. всё темнеет..",
        "Ничего не вижу..",
        "Мне жаль..",
        "Простите меня..",
    },
    suicideVomit = {
        "Я даже умереть нормально не могу...",
        "Всё снова поднимается...",
        "Не так... не так...",
        "Я просто хочу, чтобы это прекратилось...",
        "Дайте задохнуться... дайте задохнуться...",
    },
    suicideAdrenaline = {
        "Почему я всё ещё в сознании?",
        "Сердце не замедляется...",
        "Нет... ещё не время...",
        "Не хочу это чувствовать...",
    },
    suicideFail = {
        "Почти..",
        "Fuck...",
        "Again..",
        "Ещё чуть-чуть..",
        "Руки не перестают дрожать...",
        "Недостаточно глубоко...",
        "Почему так трудно сделать хоть что-то правильно...",
        "Недостаточно глубоко.",
        "Вот теперь должно было хватить.",
        "Не останавливайся.",
        "Чуть сильнее.",
        "Пожалуйста... просто сработай.",
        "Ещё одна попытка. Ещё.",
        "Я всё ещё это чувствую...",
        "Даже это не могу сделать правильно.",
    },
    hesitate = {
        "No...",
        "Не надо этого делать..",
        "Я скучаю по ним..",
        "Надо просто поторопиться..",
        "Не делай этого...",
        "Один порез. И всё.",
        "Ещё не поздно остановиться...",
        "А что, если не сработает?",
        "Кто меня найдёт?",
        "Не хочу умирать... Просто хочу, чтобы это прекратилось.",
        "Рука не перестаёт дрожать.",
        "Ещё одна секунда.",
        "Ещё не время.",
        "Простите меня.",
        "Я ничтожество...",
        "Мне нужно это сделать.",
        "Кажется, я больше не должен этого делать...",
        "Кто-нибудь.. пожалуйста...",
        "Мне нужна помощь..",
    },
    suicideCut = {
        "Пути назад уже нет...",
        "ЧЁРТ.. Я УЖЕ ЖАЛЕЮ..",
        "Что же я наделал...",
        "Простите меня."
    },
}

local FINGERS = {
    { "Finger0", 0.5, true }, { "Finger01", 0.6, true }, { "Finger02", 0.5, true },
    { "Finger1", 0.8 }, { "Finger11", 1.0 }, { "Finger12", 0.7 },
    { "Finger2", 0.8 }, { "Finger21", 1.0 }, { "Finger22", 0.7 },
    { "Finger3", 0.8 }, { "Finger31", 1.0 }, { "Finger32", 0.7 },
    { "Finger4", 0.8 }, { "Finger41", 1.0 }, { "Finger42", 0.7 },
}

local function MeleeProfile(sev)
    local function blend(small, normal, large)
        if sev < 0.5 then return Lerp(sev / 0.5, small, normal) end
        return Lerp((sev - 0.5) / 0.5, normal, large)
    end
    local pick = (sev < 0.35 and 1) or (sev > 0.7 and 3) or 2

    local p = {
        stumbleMin = (pick == 1 and CFG.STUMBLE_SMALL_MIN) or (pick == 2 and CFG.STUMBLE_NORMAL_MIN) or 0,
        stumbleMax = (pick == 1 and CFG.STUMBLE_SMALL_MAX) or (pick == 2 and CFG.STUMBLE_NORMAL_MAX) or 0,
        instantFallChance = (pick == 1 and 0)
            or (pick == 2 and CFG.INSTANT_NORMAL or 1),
        fallDuration = (pick == 3 and 0.2) or (pick == 1 and CFG.FALL_SMALL_TIME) or 0.5,

        woundMult = blend(0.5, 1, 2.3),
        drainMult = blend(0.4, 1, 1.3),
        deathMult = blend(1.6, 1, 0.8),
        pulseDuty = blend(0.22, 0.4, 0.55),
        sprayMult = blend(0.5, 3, 1.5),

        painBurst = blend(0.15, 0.35, 0.55),
        painPeak  = blend(0.55, 0.9, 1.0),
        painRamp  = blend(4.0, 3.0, 2.0),

        kickRate  = blend(0.7, 1.0, 1.6),
        kickSize  = (pick == 3 and 1.6) or 1,
        holdGrip  = blend(0.9, 0.8, 0.7),
        rollRate  = blend(0.5, 1, 1.5),
        plantDamp = blend(0.6, 0.7, 0.8),

        flailTime = 0,
        tense     = 0,

        swim = false,
        bicycle = pick == 3,

        hedgehogChance = (pick == 3 and 0.15) or 0.1,
        catchChance    = (pick == 3 and 0.3) or 0.4,
        reachChance    = (pick == 3 and 0.2) or 0.5,
        name = (pick == 1 and "small") or (pick == 3 and "large") or "normal",
    }
    return p, sev
end

local GRAVITY = GetConVar("sv_gravity")

local function Blend(b) return 1 - (1 - b) ^ (CFG.TICK / 0.05) end
local function Damp(f) return f ^ (CFG.TICK / 0.05) end

local function WeaponCanSuicide(wep)
    if not IsValid(wep) then return false end
    return wep.CanSuicide == true or wep.suicide == true or wep.SuicideCutVec ~= nil
end

local function HitClass(ply, hit)
    if hit and hit.class then return hit.class end
    local wep = IsValid(ply) and ply.GetActiveWeapon and ply:GetActiveWeapon()
    return IsValid(wep) and wep:GetClass() or nil
end

local function IsHammerClass(class)
    if not class then return false end
    return string.find(string.lower(class), "hammer", 1, true) ~= nil
end

local function Snapshot(wep)
    if not IsValid(wep) then return nil end
    return {
        class = wep:GetClass(),
        weight = tonumber(wep.weight) or nil,
        dmg = tonumber(wep.DamagePrimary) or nil,
        melee = wep.DamagePrimary ~= nil,
        canSuicide = WeaponCanSuicide(wep),
    }
end

local function MatchesAny(class, list)
    for _, part in ipairs(list) do
        if class == part then return true end
    end
    return false
end

local BLUNT_HINTS = {
    "hammer", "brass", "knuckle", "hands", "fist", "crowbar", "sling",
    "bat", "pipe", "wrench", "sledge", "shovel", "flashlight", "tool",
}
local SHARP_HINTS = {
    "knife", "machete", "blade", "shard", "glass", "axe", "hatchet", "tomahawk",
}
local function IsSharpClass(class)
    if not class then return false end
    class = string.lower(class)
    for _, blunt in ipairs(BLUNT_HINTS) do
        if string.find(class, blunt, 1, true) then return false end
    end
    if MatchesAny(class, CFG.SMALL_CLASSES) or MatchesAny(class, CFG.NORMAL_CLASSES)
        or MatchesAny(class, CFG.LARGE_CLASSES) then
        return true
    end
    for _, hint in ipairs(SHARP_HINTS) do
        if string.find(class, hint, 1, true) then return true end
    end
    return false
end

local function IsSuicideCut(ply, hit)
    local suicide = (hit and hit.suicide) or (IsValid(ply) and ply.suiciding and true or false)
    if not suicide then return false end
    if hit and hit.snap and hit.snap.canSuicide then return true end
    return WeaponCanSuicide(IsValid(ply) and ply.GetActiveWeapon and ply:GetActiveWeapon() or nil)
end

local function CanSliceNeck(ply, hit, class, bullet)
    if bullet or (hit and hit.bullet) then return true end
    if IsSuicideCut(ply, hit) then return true end
    return IsSharpClass(class or (hit and hit.class))
end

local function WeaponSeverity(snap)
    if not snap then return 0.5 end
    local sev
    if snap.weight then
        sev = math.Clamp((snap.weight - 0.5) / 1.8, 0.05, 0.95)
    else
        sev = 0.5
    end
    if snap.dmg then
        sev = sev * 0.7 + math.Clamp((snap.dmg - 10) / 40, 0.05, 0.95) * 0.3
    end
    return sev
end

local function GetProfile(class, bullet, snap, sevOverride)
    if bullet then
        return {
            stumbleTime = 0, instantFallChance = 1,
            woundMult = 1.5, drainMult = 1.3, pulseDuty = 0.5, sprayMult = 3,
            painBurst = 0.9, painPeak = 1.0, painRamp = 0.6,
            kickRate = 1.3, kickSize = 2, holdGrip = 1, rollRate = 1.5, plantDamp = 0.8,
            swim = false, flailTime = 3, tense = 0.55, rollEvery = 1.1,
            hedgehogChance = 0.4, catchChance = 0.3, reachChance = 0.5,
            name = "bullet",
        }, 1
    end

    local sev = sevOverride or WeaponSeverity(snap)
    if class and not sevOverride then
        class = string.lower(class)
        if MatchesAny(class, CFG.LARGE_CLASSES) then      sev = 0.9
        elseif MatchesAny(class, CFG.SMALL_CLASSES) then  sev = 0.12
        elseif MatchesAny(class, CFG.NORMAL_CLASSES) then sev = 0.5
        elseif string.find(class, "knife", 1, true) then  sev = 0.5
        end
    end
    return MeleeProfile(sev), sev
end

local function Ent(ply)
    return IsValid(ply.FakeRagdoll) and ply.FakeRagdoll or ply
end

local function Phys(rag, boneName)
    local b = rag:LookupBone(boneName)
    if not b then return end
    local p = rag:GetPhysicsObjectNum(rag:TranslateBoneToPhysBone(b))
    if IsValid(p) then return p end
end

local function FindArtery(org)
    for _, w in ipairs(org.arterialwounds or {}) do
        if w[7] == "arteria" then return w end
    end
end

local function ArteryCut(org)
    return FindArtery(org) ~= nil
end

local function NeckPos(ent)
    local b = ent:LookupBone(CFG.NECK_BONE)
    if b then
        local p = ent:GetBonePosition(b)
        if p then return p end
    end
    return ent:GetPos() + Vector(0, 0, 55)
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

local function ResetStandingArm(ply)
    if not IsValid(ply) then return end
    local b = ArmBones(ply, "L")
    if b then ZeroArm(ply, b) end
end

local curBase = Vector(0, 0, 0)

local function Pull(p, target, blend, gain, maxSpeed)
    local want = (target - p:GetPos()) * gain
    if want:LengthSqr() > maxSpeed * maxSpeed then want = want:GetNormalized() * maxSpeed end
    p:Wake()
    p:SetVelocity(LerpVector(Blend(blend), p:GetVelocity(), curBase + want))
end

local function HoldNeck(st, grip, weights)
    local neck = LerpVector(0.3, st.head:GetPos(), st.spine:GetPos())
    for i, hand in ipairs(st.hands) do
        local g = grip * (weights and weights[i] or 1)
        if g > 0 then
            local want = (neck - hand:GetPos()) * 18
            if want:LengthSqr() > 300 * 300 then want = want:GetNormalized() * 300 end
            hand:Wake()
            hand:SetVelocity(LerpVector(Blend(0.45 * g), hand:GetVelocity(), curBase + want))
        end
    end
end

local function ReachArm(st, i, now, strength, ease, dir, dist)
    local hand, fore, upper = st.hands[i], st.fore[i], st.upper[i]
    local shoulder = upper and upper:GetPos() or hand:GetPos()
    local weak = 0.4 + 0.6 * strength
    local tremble = Vector(
        math.sin(now * 11 + i * 2.1), math.sin(now * 9.3 + i), math.sin(now * 13.7 + i * 0.7)) * 3
    local target = shoulder + dir * dist + tremble
    if fore then Pull(fore, LerpVector(0.5, shoulder, target), 0.25 * ease * weak, 10, 220) end
    Pull(hand, target, 0.35 * ease * weak, 10, 220)
end

local function SwimArm(st, i, phase, amp, up, fwd)
    local hand, fore, upper = st.hands[i], st.fore[i], st.upper[i]
    if not (hand and upper) then return end
    local ang = phase * CFG.SWIM_ARM_RATE + (i == 2 and math.pi or 0)
    local ring = up * math.cos(ang) + fwd * math.sin(ang)
    local target = upper:GetPos() + up * 10 + ring * (CFG.SWIM_ARM_R * amp)
    if fore then Pull(fore, LerpVector(0.5, upper:GetPos(), target), 0.3, 10, 380) end
    Pull(hand, target, 0.4, 10, 380)
end

local function SetupFingers(st, ent)
    st.fingers, st.fingerCur = {}, 0
    for _, side in ipairs({ "R", "L" }) do
        for _, f in ipairs(FINGERS) do
            local bone = ent:LookupBone("ValveBiped.Bip01_" .. side .. "_" .. f[1])
            if bone then
                table.insert(st.fingers, {
                    bone = bone, side = side, scale = f[2],
                    thumb = f[3] or false, ph = math.Rand(0, 6.28),
                })
            end
        end
    end
end

local function UpdateFingers(st, ent, amount, now, dt)
    if not st.fingers then return end
    dt = math.Clamp(dt or 0.03, 0.001, 0.2)

    local age = math.max(0, now - (st.start or now))
    local rate = 1.1 + 4.8 * math.exp(-age / 2.2)
    local strength = math.Clamp(1 - age / 16, 0.20, 1) *
        math.Clamp(amount, 0, 1.2)
    st.gripPhase = (st.gripPhase or 0) + dt * rate * math.pi * 2

    local clenchWave = 0.5 + 0.5 * math.sin(st.gripPhase)
    local slowSqueeze = 0.5 + 0.5 * math.sin(st.gripPhase * 0.5 + 0.8)
    local clench = math.Clamp((0.22 + 0.78 * clenchWave) *
        (0.85 + 0.15 * slowSqueeze) * strength, 0, 1.15)
    local slack = math.Clamp(1 - strength, 0, 1)

    local sideCount = { R = 0, L = 0 }
    for i, f in ipairs(st.fingers) do
        sideCount[f.side] = (sideCount[f.side] or 0) + 1
        local lag = (sideCount[f.side] - 1) * 0.04
        local wave = 0.5 + 0.5 * math.sin(st.gripPhase - lag)
        local target = (0.30 + 0.70 * wave) * clench
        target = target * (1 - 0.55 * slack)
        if f.thumb then target = target * 0.72 end

        f.cur = Lerp(1 - math.exp(-dt * 12), f.cur or 0,
            math.Clamp(target, 0, 1.2))
        local cfgAngle = f.thumb and CFG.THUMB_CURL[f.side]
            or CFG.FINGER_CURL[f.side]
        local scale = f.thumb and CFG.THUMB_SCALE or f.scale
        local tremor = 1 + 0.025 * math.sin(now * 7.5 + i * 1.3)
        local curl = math.Clamp(f.cur * scale * 1.15 * tremor, 0, 1.3)
        ent:ManipulateBoneAngles(f.bone, cfgAngle * curl)
    end
end

local function SetTorsoMass(st, mult)
    if not (st.spine and st.pelvis and st.baseSpine) then return end
    if not (IsValid(st.spine) and IsValid(st.pelvis)) then return end
    if st.massMult and math.abs(st.massMult - mult) < 0.25 then return end
    st.massMult = mult
    st.spine:SetMass(st.baseSpine * mult)
    st.pelvis:SetMass(st.basePelvis * mult)
end

local function RestoreMass(st)
    if not st then return end
    if st.spine and IsValid(st.spine) and st.baseSpine then st.spine:SetMass(st.baseSpine) end
    if st.pelvis and IsValid(st.pelvis) and st.basePelvis then st.pelvis:SetMass(st.basePelvis) end
    st.massMult = 1
end

local function GroundBelow(rag, ply, pos, dist)
    local tr = util.TraceLine({
        start = pos,
        endpos = pos - Vector(0, 0, dist),
        filter = { rag, ply },
    })
    return tr.Hit
end

local function GroundZ(rag, ply, pos)
    if not IsValid(rag) then return end
    local tr = util.TraceLine({
        start = pos + Vector(0, 0, 12),
        endpos = pos - Vector(0, 0, 140),
        filter = { rag, ply },
        mask = MASK_SOLID,
    })
    if tr.Hit then return tr.HitPos.z end
end

local function KeepAbove(target, gz, margin)
    if gz and target.z < gz + (margin or 3) then
        target.z = gz + (margin or 3)
    end
    return target
end

local function WaterSurface(pos)
    local tr = util.TraceLine({
        start = pos + Vector(0, 0, 96),
        endpos = pos - Vector(0, 0, 96),
        mask = MASK_WATER,
    })
    if tr.Hit then return tr.HitPos.z end
end

local function RawFrame(st, rag)
    local pelvisPos = st.pelvis:GetPos()
    local up, fwd
    local m = st.spineBone and rag:GetBoneMatrix(st.spineBone)
    if m then
        local a = m:GetAngles()
        up = a:Forward()
        fwd = -a:Right()
    else
        up = st.spine:GetPos() - pelvisPos
        fwd = Vector(1, 0, 0)
    end
    if up:LengthSqr() < 0.01 then up = Vector(0, 0, 1) end
    up:Normalize()
    fwd = fwd - up * fwd:Dot(up)
    if fwd:LengthSqr() < 0.01 then fwd = Vector(1, 0, 0) end
    fwd:Normalize()
    return pelvisPos, up, fwd
end

local function GetFrame(st, rag)
    local pelvisPos, up, fwd = RawFrame(st, rag)
    if st.flip then fwd = -fwd end
    return pelvisPos, up, fwd
end

local function LegPose(hip, up, fwd, t)
    local down = -up
    local a = math.rad(Lerp(t, CFG.LEG_EXTEND, CFG.LEG_TUCK))
    local g = a - math.rad(Lerp(t, 5, CFG.KNEE_BEND))
    local knee = hip + (down * math.cos(a) + fwd * math.sin(a)) * CFG.LEG_L1
    local foot = knee + (down * math.cos(g) + fwd * math.sin(g)) * CFG.LEG_L2
    return knee, foot
end

local function Cycle(f, phase, amp, curl, pelvisPos, up, fwd, chest, swim, bicycle, floorZ, down)
    local hip = pelvisPos
    if f.thigh then
        local lat = f.thigh:GetPos() - pelvisPos
        lat = lat - up * lat:Dot(up) - fwd * lat:Dot(fwd)
        hip = pelvisPos + lat
    end

    local ang = phase + f.phase
    local t = 0.5 - 0.5 * math.cos(ang)
    if swim then t = 0.05 + 0.25 * t end
    t = math.Clamp(t * amp, 0, 1)

    local knee, foot = LegPose(hip, up, fwd, t)
    if bicycle then
        local size = math.Clamp(amp, 0, 1)
        local fwdMul = down and 0.7 or 1
        local downShift = down and 9 or 0
        foot = hip + up * (-12 + 12 * math.cos(ang) - downShift) * size
            + fwd * (18 + 13 * math.sin(ang)) * fwdMul * size - up * 32 * (1 - size)
        local delta = foot - hip
        local distance = math.Clamp(delta:Length(), 0.1, CFG.LEG_L1 + CFG.LEG_L2 - 0.1)
        local axis = delta:GetNormalized()
        foot = hip + axis * distance
        local bend = fwd - axis * fwd:Dot(axis)
        if bend:LengthSqr() < 0.01 then bend = up - axis * up:Dot(axis) end
        bend:Normalize()
        local along = (CFG.LEG_L1 ^ 2 - CFG.LEG_L2 ^ 2 + distance ^ 2) / (2 * distance)
        knee = hip + axis * along + bend * math.sqrt(math.max(CFG.LEG_L1 ^ 2 - along ^ 2, 0))
    end
    if floorZ then
        local down = math.max(0, math.sin(ang)) * math.Clamp(amp, 0, 1)
        if down > 0 and foot.z > floorZ + 2 then
            foot = Vector(foot.x, foot.y, Lerp(down * 0.8, foot.z, floorZ + 2))
        end
        if foot.z < floorZ + 3 then foot.z = floorZ + 3 end
    end

    local thigh = LerpVector(0.5, hip, knee)
    local calf = LerpVector(0.5, knee, foot)

    if curl > 0 then
        local toChest = chest - pelvisPos
        foot = LerpVector(curl, foot, pelvisPos + toChest * 0.2) + fwd * math.sin(ang) * 3 * curl
        calf = LerpVector(curl, calf, pelvisPos + toChest * 0.5)
        thigh = LerpVector(curl, thigh, chest)
    end

    local gain = bicycle and CFG.BICYCLE_GAIN or CFG.PEDAL_GAIN
    local vmax = bicycle and CFG.BICYCLE_MAX or CFG.PEDAL_MAX
    if f.foot then Pull(f.foot, foot, 0.5, gain, vmax) end
    if f.calf and f.calf ~= f.foot then Pull(f.calf, calf, 0.35, gain, vmax) end
    if f.thigh then Pull(f.thigh, thigh, 0.25, gain, vmax) end
end

local function BentLegTargets(f, pelvisPos, up, fwd, bend, floorZ)
    local hip = pelvisPos
    if f and f.thigh then
        local lat = f.thigh:GetPos() - pelvisPos
        lat = lat - up * lat:Dot(up) - fwd * lat:Dot(fwd)
        hip = pelvisPos + lat
    end
    local down = -up
    local a = math.rad(Lerp(bend, CFG.LEG_EXTEND, CFG.LEG_TUCK))
    local g = a - math.rad(Lerp(bend, 5, CFG.KNEE_BEND))
    local knee = hip + (down * math.cos(a) + fwd * math.sin(a)) * CFG.LEG_L1
    local foot = knee + (down * math.cos(g) + fwd * math.sin(g)) * CFG.LEG_L2
    if floorZ then
        KeepAbove(knee, floorZ, 4)
        KeepAbove(foot, floorZ, 3)
    end
    local calf = LerpVector(0.5, knee, foot)
    if floorZ then KeepAbove(calf, floorZ, 3) end
    local thigh = LerpVector(0.5, hip, knee)
    return foot, calf, thigh
end

local function SmallKick(f, phase, amp, pelvisPos, up, fwd, floorZ)
    local hip = pelvisPos
    if f.thigh then
        local lat = f.thigh:GetPos() - pelvisPos
        lat = lat - up * lat:Dot(up) - fwd * lat:Dot(fwd)
        hip = pelvisPos + lat
    end
    local s = 0.5 - 0.5 * math.cos(phase + (f.phase or 0))
    local bend = 0.15 + 0.85 * s * math.Clamp(amp or 0.3, 0, 1)
    local knee = hip - up * (10 + 4 * bend) + fwd * (3 + 5 * bend)
    local foot = hip - up * (18 - 6 * bend) + fwd * (1 + 6 * bend)
    if floorZ then
        KeepAbove(knee, floorZ, 4)
        KeepAbove(foot, floorZ, 3)
    end
    local calf = LerpVector(0.5, knee, foot)
    if floorZ then KeepAbove(calf, floorZ, 3) end
    local thigh = LerpVector(0.5, hip, knee)
    if IsValid(f.foot) then Pull(f.foot, foot, 0.35, 8, 180) end
    if IsValid(f.calf) then Pull(f.calf, calf, 0.25, 6, 140) end
    if IsValid(f.thigh) then Pull(f.thigh, thigh, 0.2, 5, 100) end
end

local function KeepArmsInFront(st, rag, floorZ)
    if not (st and st.fallen and st.floorTime and not st.air) then return end
    if not (IsValid(rag) and IsValid(st.spine) and IsValid(st.pelvis)) then return end

    local pelvisPos, up, fwd = GetFrame(st, rag)
    if up:LengthSqr() < 0.01 or fwd:LengthSqr() < 0.01 then return end

    local chest = LerpVector(0.65, pelvisPos, st.spine:GetPos())
    local side = up:Cross(fwd)
    if side:LengthSqr() < 0.001 then return end
    side:Normalize()

    local depth = CFG.ARM_FRONT_DEPTH
    local gz = floorZ or GroundZ(rag, st.ply, pelvisPos)

    for i = 1, 2 do
        local hand, fore, upper = st.hands[i], st.fore[i], st.upper[i]
        local anchor = IsValid(hand) and hand or nil
        if anchor then
            local off = anchor:GetPos() - chest
            local behind = off:Dot(fwd)
            if behind < -depth then
                local lat = off:Dot(side)
                local sideSign = lat >= 0 and 1 or -1
                local latMag = math.Clamp(math.abs(lat), 12, 22)
                local target = chest + fwd * 12 + side * (sideSign * latMag) + up * 3
                KeepAbove(target, gz, 4)

                local severity = math.Clamp((-behind - depth) / 18, 0, 1)
                local blend = CFG.ARM_FRONT_BLEND * (0.65 + 0.35 * severity)
                Pull(hand, target, blend, CFG.ARM_FRONT_GAIN, CFG.ARM_FRONT_MAX)
                if IsValid(fore) then
                    local shoulder = IsValid(upper) and upper:GetPos() or chest
                    Pull(fore, LerpVector(0.45, shoulder, target),
                        blend * 0.55, CFG.ARM_FRONT_GAIN * 0.6,
                        CFG.ARM_FRONT_MAX * 0.75)
                end
            end
        end
    end
end

local function PlantFloorBody(st, rag)
    if not (st and st.fallen and st.floorTime and not st.air) then return end
    if not IsValid(rag) then return end

    local torso = {}
    if IsValid(st.pelvis) then torso[st.pelvis] = true end
    if IsValid(st.spine) then torso[st.spine] = true end
    if IsValid(st.head) then torso[st.head] = true end

    for i = 0, rag:GetPhysicsObjectCount() - 1 do
        local p = rag:GetPhysicsObjectNum(i)
        if IsValid(p) then
            local v = p:GetVelocity()
            local speed = math.sqrt(v.x * v.x + v.y * v.y)
            local keep = torso[p] and Damp(0.18) or Damp(0.55)
            local nx, ny = v.x * keep, v.y * keep
            if speed < 7 then nx, ny = 0, 0 end
            local nz = v.z
            if torso[p] and nz > CFG.MAX_UP_SPEED then nz = CFG.MAX_UP_SPEED end
            p:SetVelocity(Vector(nx, ny, nz))
        end
    end
end

local function KeepLegsBent(st, rag, floorZ)
    if not (st and st.fallen and st.floorTime and not st.air) then return end
    if not (IsValid(rag) and IsValid(st.spine) and IsValid(st.pelvis)) then return end
    if st.isBullet then return end

    local pelvisPos, up, fwd = GetFrame(st, rag)
    if up:LengthSqr() < 0.01 or fwd:LengthSqr() < 0.01 then return end
    local gz = floorZ or GroundZ(rag, st.ply, pelvisPos)

    for i = 1, 2 do
        local leg = st.feet and st.feet[i]
        if leg and IsValid(leg.calf) and IsValid(leg.foot) then
            local calfPos = leg.calf:GetPos()
            local footPos = leg.foot:GetPos()
            local forward = (footPos - calfPos):Dot(fwd)
            if forward > 8 then
                local target = footPos - fwd * math.Clamp(forward * 0.9, 8, 18)
                KeepAbove(target, gz, 3)
                Pull(leg.foot, target, 0.22, 8, 150)
            end
        end
    end
end

local function RollOver(st, up, fwd, violence, sign)
    local press = st.press
    local s = (sign or 1) < 0 and -1 or 1
    press.side = s
    press.hold = math.Rand(1.3, 2.0)
    press.holdFrom = CurTime()
    press.keyL, press.keyR = s < 0, s > 0
    press.switchAt = CurTime() + press.hold
    st.rollBoost = CurTime() + press.hold
end

local function Buck(st, now, amount)
    local since = now - (st.fallTime or now)
    if not st.air and since > 0.45 then return end

    for _, f in ipairs(st.feet) do
        local a = since * CFG.BUCK_RATE * math.pi * 2 + f.phase
        local k = math.max(0, math.sin(a)) * amount
        if k > 0 and f.foot then
            f.foot:Wake()
            local v = f.foot:GetVelocity()
            local up = CFG.BUCK_SPEED * k
            if not st.air then up = math.min(up, CFG.MAX_UP_SPEED) end
            f.foot:SetVelocity(Vector(v.x, v.y, curBase.z + up))
        end
    end
end

local function PressSim(st, up, fwd, now, forceMul, slideMul)
    local press = st.press
    if now >= (press.switchAt or 0) then
        if press.side == nil then
            press.side = math.random() < 0.5 and -1 or 1
        else
            press.side = -press.side
        end
        press.hold = math.Rand(1.1, 2.0)
        press.holdFrom = now
        press.keyL, press.keyR = press.side < 0, press.side > 0
        press.switchAt = now + press.hold
    end

    local hold = press.hold or 1
    local phase = math.Clamp((now - (press.holdFrom or now)) / hold, 0, 1)
    local env = Smooth(math.min(phase / 0.28, (1 - phase) / 0.28))
    press.env = Lerp(Blend(0.15), press.env or 0, env)

    slideMul = slideMul or 1
    if st.fallen and not st.air then slideMul = 0 end

    local boost = (st.rollBoost and now < st.rollBoost) and 1.8 or 1
    local scale = CFG.PRESS_FORCE * forceMul * boost * (CFG.TICK / 0.05) * slideMul * press.env
    local side = up:Cross(fwd)
    side:Normalize()
    local torque = CFG.PRESS_TORQUE * forceMul * boost * (CFG.TICK / 0.05) * press.env

    local pressing = false
    local rollActive = st.rollBoost and now < st.rollBoost
    local spinCap = rollActive and 140 or 60
    if press.keyL and not press.keyR then
        if IsValid(st.pelvis) then st.pelvis:AddVelocity(side * -scale) end
        if IsValid(st.spine) then st.spine:AddVelocity(side * -scale * 0.6) end
        if IsValid(st.spine) and st.spine:GetAngleVelocity():Dot(up) > -spinCap then
            st.spine:AddAngleVelocity(up * -torque)
        end
        pressing = true
    elseif press.keyR and not press.keyL then
        if IsValid(st.pelvis) then st.pelvis:AddVelocity(side * scale) end
        if IsValid(st.spine) then st.spine:AddVelocity(side * scale * 0.6) end
        if IsValid(st.spine) and st.spine:GetAngleVelocity():Dot(up) < spinCap then
            st.spine:AddAngleVelocity(up * torque)
        end
        pressing = true
    elseif press.keyL and press.keyR then
        if IsValid(st.pelvis) then st.pelvis:AddVelocity(VectorRand() * scale * 0.25) end
    end
    return pressing
end

local function GentleDrop(ply, st)
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) then return end
    if wep.RemoveFake then pcall(wep.RemoveFake, wep) end

    local handPos, handVel
    local hand = st.hands and st.hands[1]
    if hand and IsValid(hand) then
        handPos, handVel = hand:GetPos(), hand:GetVelocity()
    end

    ply:DropWeapon(wep, nil, Vector(0, 0, 0))
    timer.Simple(0, function()
        if not IsValid(wep) then return end
        if handPos then wep:SetPos(handPos) end
        local phys = wep:GetPhysicsObject()
        if IsValid(phys) then
            phys:SetVelocity((handVel or Vector(0, 0, 0)) * 0.2)
            phys:SetAngleVelocityInstantaneous(VectorRand() * 30)
        end
    end)
end

local function NeckSprayDir(ent, wound)
    local bone = ent:LookupBone(wound[4])
    if not bone then return VectorRand() * 20 end
    local _, ang = ent:GetBonePosition(bone)
    local len = wound[6]:Length()
    local _, a = LocalToWorld(Vector(0, 0, 0), wound[6]:Angle(), Vector(0, 0, 0), ang)
    return -a:Forward() * len
end

local function Droplet(ply, org, wound, vel)
    if hg and hg.organism and hg.organism.BloodDroplet2 then
        pcall(hg.organism.BloodDroplet2, ply, org, wound, vel, true)
    end
end

local function NeckFountain(ply, st, sev, bullet)
    local ent = Ent(ply)
    local org = ply.organism
    local w = FindArtery(org)
    if not w then return end

    local base = NeckSprayDir(ent, w)
    if base:LengthSqr() < 0.01 then base = Vector(0, 0, 25) end
    local carry = ent:GetVelocity()

    local n = (CFG.BURST_BASE + CFG.BURST_PER_SEV * sev) * (bullet and 1.3 or 1)
    for i = 1, math.floor(n) do
        Droplet(ply, org, w, carry + base * math.Rand(0.7, 1.5) + VectorRand() * base:Length() * 0.35)
    end
end

local function BloodBurst(ply, st, org, now, dt)
    local t = now - st.start
    if t >= CFG.BURST_TIME then return end

    local profile = st.profile
    local k = 1 - t / CFG.BURST_TIME
    k = k * (0.25 + 0.75 * math.abs(math.sin(t * 13)))

    st.burstAcc = (st.burstAcc or 0) + profile.sprayMult * 60 * k * dt
    local n = math.floor(st.burstAcc)
    if n <= 0 then return end
    st.burstAcc = st.burstAcc - n

    local w = FindArtery(org)
    if not w then return end
    local ent = Ent(ply)
    local base = NeckSprayDir(ent, w)
    local carry = ent:GetVelocity()
    for i = 1, n do
        Droplet(ply, org, w, carry + base * math.Rand(0.6, 1.4) + VectorRand() * base:Length() * 0.4)
    end
end

local function PulseGate(org, now, bpm, ph, duty)
    if ph < duty then return end
    local untilBeat = (1 - ph) * 60 / bpm
    for _, w in ipairs(org.arterialwounds) do
        if w[7] == "arteria" then
            w[5] = math.max(w[5], now + untilBeat)
        end
    end
end

local function Female(ply)
    if ThatPlyIsFemale then
        local ok, res = pcall(ThatPlyIsFemale, ply)
        if ok then return res and true or false end
    end
    return false
end

local function PickSlashSound(gender)
    local list = SLASH_FILES[gender]
    if list and #list > 0 then return list[math.random(#list)] end

    for _, snd in ipairs(KNOWN_SLASH_FILES[gender] or {}) do
        if not string.find(snd, "  ", 1, true)
            and file.Exists("sound/" .. snd, "GAME") then
            return snd
        end
    end

    local fallbacks = FALLBACK_SOUNDS[gender] or FALLBACK_SOUNDS.male
    for _, snd in ipairs(fallbacks) do
        if file.Exists("sound/" .. snd, "GAME") then return snd end
    end
    return fallbacks[1]
end

local function PlaySlashSound(ply, outAtSlash)
    if outAtSlash then return end
    local snd = PickSlashSound(Female(ply) and "female" or "male")
    if not snd then return end
    local ent = Ent(ply)
    if not IsValid(ent) then return end
    local pitch = math.random(94, 106)
    local ok = pcall(EmitBypass, ent, snd, 75, pitch)
    if not ok then
        pcall(ENTITY_EMITSOUND, ent, snd, 75, pitch)
    end

    local st = IsValid(ply) and ply.ZC_Neck
    if st then
        st.slashSoundEnt = ent
        st.slashSoundPath = snd
    end
end

local function Say(ply, text)
    if not text or not IsValid(ply) then return end
    if ply.Notify then
        pcall(ply.Notify, ply, text, 0, nil, 1, nil, Color(255, 70, 70, 255))
    else
        ply:PrintMessage(HUD_PRINTCENTER, text)
    end
end

local function PickThought(ply, list)
    if not list or #list == 0 then return end
    local st = IsValid(ply) and ply.ZC_Neck
    local last = st and st.lastThought or (IsValid(ply) and ply.ZC_LastThought) or nil
    local text
    for _ = 1, 5 do
        text = list[math.random(#list)]
        if text ~= last then break end
    end
    if st then
        st.lastThought = text
    elseif IsValid(ply) then
        ply.ZC_LastThought = text
    end
    Say(ply, text)
end

local function Think(ply, stage, profile)
    local st = IsValid(ply) and ply.ZC_Neck
    if st and st.suicide then
        if stage == "water" then stage = "suicideWater"
        elseif stage == "vomit" then stage = "suicideVomit"
        elseif stage == "fade" then stage = "suicideFade"
        elseif stage == "air" or stage == "fall" then stage = "suicideFall"
        elseif stage == "floor" or stage == "floorSmall" or stage == "floorSevere"
            or stage == "help" then stage = "suicideFloor"
        elseif stage == "adrenaline" then stage = "suicideAdrenaline"
        elseif stage ~= "suicideStand" and stage ~= "suicideFall"
            and stage ~= "suicideFloor" and stage ~= "suicideFade"
            and stage ~= "suicideWater" and stage ~= "suicideVomit"
            and stage ~= "suicideAdrenaline" then
            stage = "suicideStand"
        end
    end
    local list
    if stage == "slash" and profile then
        list = (profile.name == "small" and THOUGHTS.slash.small)
            or (profile.name == "large" and THOUGHTS.slash.large)
            or THOUGHTS.slash.normal
    elseif stage == "suicideStand" and st and st.suicide and not st.suicideCutSaid then
        st.suicideCutSaid = true
        list = THOUGHTS.suicideCut
    elseif stage == "floor" and profile and profile.name ~= "small" then
        list = THOUGHTS.floorSevere
    else
        list = THOUGHTS[stage]
    end
    if not list then
        list = (st and st.suicide and THOUGHTS.suicideStand) or THOUGHTS.stumble
    end
    PickThought(ply, list)
end

local function ThoughtStage(st, profile, org, now)
    if st.drowning then return "water" end
    local adrenaline = (org and org.adrenaline) or 0
    local fallWindow = (profile and profile.fallDuration) or 2
    if st.smallCalm and st.balanceBroken then fallWindow = math.min(fallWindow, 0.8) end
    if st.suicide then
        if st.air then return "suicideFall" end
        if not st.fallen then
            if adrenaline >= 1.5 and not st.adrenalineSaid then return "suicideAdrenaline" end
            return "suicideStand"
        end
        if not st.fallTime then return "suicideFall" end
        if st.reach and st.reach.helper and st.reach.began then return "suicideFloor" end
        if org and org.blood < 3200 then return "suicideFade" end
        if st.fallTime and (now - st.fallTime) < fallWindow then
            return "suicideFall"
        end
        if adrenaline >= 1.5 and not st.adrenalineSaid then return "suicideAdrenaline" end
        return "suicideFloor"
    end
    if st.air then return "air" end
    if not st.fallen then
        if adrenaline >= 1.5 and not st.adrenalineSaid then return "adrenaline" end
        if st.smallCalm or (profile and profile.name == "small") then return "balance" end
        return "stumble"
    end
    if not st.fallTime then return "fall" end
    if st.reach and st.reach.helper and st.reach.began then return "help" end
    if org and org.blood < 3200 then return "fade" end
    if adrenaline >= 1.5 and not st.adrenalineSaid then return "adrenaline" end
    if profile and profile.name == "small" then return "floorSmall" end
    return "floorSevere"
end

local function MouthBloodSpray(ply, ent)
    if not IsValid(ply) or not IsValid(ent) then return false end

    local bon = "ValveBiped.Bip01_Head1"
    local bone = ent:LookupBone(bon)
    local mat = bone and ent:GetBoneMatrix(bone)
    if not mat then return false end

    local org = ply.organism
    local ang = mat:GetAngles()
    local pulse = tonumber(org and org.pulse) or 70
    local power = math.Clamp(pulse / 70, 0.7, 1.5)

    local pos = mat:GetTranslation() + ang:Right() * 6 + ang:Forward() * 1
    local dir = ang:Right() * (2.2 * power) + ang:Forward() * 0.6 + Vector(0, 0, 0.35)

    pcall(util.AddNetworkString, "bloodsquirt2")
    net.Start("bloodsquirt2")
    net.WriteEntity(ent)
    net.WriteString(bon)
    net.WriteMatrix(mat)
    net.WriteVector(pos)
    net.WriteVector(dir)
    net.Broadcast()
    return true
end

local VOMIT_SOUNDS = {
    "vomit/vomit5.mp3",
    "zcitysnd/real_sonar/male_cough1.mp3",
    "zcitysnd/real_sonar/female_cough1.mp3",
    "ambient/voices/cough1.wav",
    "ambient/voices/cough2.wav",
    "ambient/voices/cough3.wav",
    "ambient/voices/cough4.wav",
}
local vomitSoundPath

local function PlayVomitSound(ent)
    if not IsValid(ent) then return end
    if not vomitSoundPath then
        for _, snd in ipairs(VOMIT_SOUNDS) do
            if file.Exists("sound/" .. snd, "GAME") then
                vomitSoundPath = snd
                break
            end
        end
    end
    EmitBypass(ent, vomitSoundPath or "ambient/voices/cough1.wav",
        CFG.VOMIT_SOUND_LEVEL, math.random(96, 104))
end

local CHOKE_PARTS = {
    "gh", "kh", "hk", "hrk", "kuh", "guh", "hck", "khh",
    "ckh", "ghk", "hurk", "kgh", "ugh", "hh", "kk", "gkh", "khr",
}

local function ChokeChat()
    local n = math.random(3, 6)
    local out = {}
    for i = 1, n do
        out[#out + 1] = CHOKE_PARTS[math.random(#CHOKE_PARTS)]
        if i < n then
            out[#out + 1] = (math.random() < 0.6) and "..." or " "
        end
    end
    local text = table.concat(out)
    if math.random() < 0.5 then text = text .. "..." end
    return text
end

hook.Add("HG_PlayerSay", "ZC_NeckChokeChat", function(ply, txtTbl, text)
    if not IsValid(ply) or not ply:Alive() then return end
    if not ply.ZC_Neck then return end
    if type(text) ~= "string" or text == "" then return end

    local first = string.sub(text, 1, 1)
    if first == "/" or first == "!" then return end

    if type(txtTbl) == "table" then
        local choke = ChokeChat()
        txtTbl[1] = nil
        setmetatable(txtTbl, {
            __index = function() return choke end,
            __newindex = function() end,
        })
    end
end)

local function DoVomit(ply)
    if not IsValid(ply) then return end
    local ent = IsValid(ply.FakeRagdoll) and ply.FakeRagdoll or ply
    PlayVomitSound(ent)
    if ply.organism then
        ply.organism.blood = math.max((ply.organism.blood or 0) - 200, 0)
    end

    local bone = ent.LookupBone and ent:LookupBone("ValveBiped.Bip01_Head1")
    local mat = bone and ent.GetBoneMatrix and ent:GetBoneMatrix(bone)
    local onSpine = mat and mat:GetAngles():Right()[3] > 0.25
    local faceMask = false
    if ply.armors and ply.armors.face and hg and hg.armor and hg.armor.face then
        local armor = hg.armor.face[ply.armors.face]
        faceMask = armor and armor.voice_change and true or false
    end

    local zcityVomit = false
    if hg and hg.organism and hg.organism.Vomit then
        local ok = pcall(hg.organism.Vomit, ply)
        zcityVomit = ok
    end

    if mat and (not zcityVomit or onSpine or faceMask) then
        MouthBloodSpray(ply, ent)
    end
end

net.Receive("ZC_NeckVoicePress", function(_, ply)
    if not IsValid(ply) then return end
    local st = ply.ZC_Neck
    if not st or not ply:Alive() then return end

    local now = CurTime()
    if now < (st.nextVomit or 0) then return end
    st.nextVomit = now + CFG.VOMIT_COOLDOWN

    DoVomit(ply)
    Think(ply, "vomit", st.profile)
    st.thoughtStage = "vomit"
    st.lastStageThought = now
    st.nextThought = now + math.Rand(CFG.THOUGHT_MIN, CFG.THOUGHT_MAX)
    ply:ViewPunch(Angle(math.Rand(-3, 3), math.Rand(-3, 3), 0))
end)

hook.Add("PlayerStartVoice", "ZC_NeckVoiceStartVomit", function(ply)
    if not IsValid(ply) then return end
    local st = ply.ZC_Neck
    if not st or not ply:Alive() then return end
    local now = CurTime()
    if now < (st.nextVomit or 0) then return end
    st.nextVomit = now + CFG.VOMIT_COOLDOWN
    DoVomit(ply)
    Think(ply, "vomit", st.profile)
    st.thoughtStage = "vomit"
    st.lastStageThought = now
    st.nextThought = now + math.Rand(CFG.THOUGHT_MIN, CFG.THOUGHT_MAX)
    ply:ViewPunch(Angle(math.Rand(-3, 3), math.Rand(-3, 3), 0))
end)

local function SendState(ply, active, blood, bpm, out, sev)
    net.Start("ZC_NeckState")
    net.WriteBool(active)
    net.WriteUInt(math.Round(math.Clamp(blood / 5000, 0, 1) * 255), 8)
    net.WriteUInt(math.Clamp(math.floor(bpm), 0, 1023), 10)
    net.WriteBool(out)
    net.WriteUInt(math.Round(math.Clamp(sev or 0.5, 0, 1) * 255), 8)
    net.Send(ply)
end

local function SendMusic(ply, on, path)
    net.Start("ZC_NeckMusic")
    net.WriteBool(on)
    net.WriteString(path or "")
    net.Send(ply)
end

local function SendMusicStopNow(ply)
    if not IsValid(ply) then return end
    net.Start("ZC_NeckMusicStop")
    net.Send(ply)
end

local function StopSlashSound(ply, st, delay)
    if not st or not st.slashSoundPath then return end
    local ent, path = st.slashSoundEnt, st.slashSoundPath
    st.slashSoundEnt = nil
    st.slashSoundPath = nil

    local function stopNow()
        if IsValid(ent) then pcall(ent.StopSound, ent, path) end
        if IsValid(ply) then pcall(ply.StopSound, ply, path) end
    end

    if delay and delay > 0 then
        timer.Simple(delay, stopNow)
    else
        stopNow()
    end
end

local function ClearClient(ply)
    if not IsValid(ply) then return end
    SendState(ply, false, 5000, 70, false, 0)
end

local function Cosmetics(ply, st, now, painFrac, out)
    local ent = Ent(ply)
    if st.bodyEnt ~= ent then
        st.bodyEnt = ent
        SetupFingers(st, ent)
    end

    local onFloor = IsValid(ply.FakeRagdoll) or st.fallen
    if not onFloor then return end
    if st.fingersDone then return end
    st.fingersDone = true
    UpdateFingers(st, ent, out and 0.08 or (0.78 + 0.42 * painFrac), now, 0.2)
end

local function FindHelper(ply)
    local best, bestD
    local from = Ent(ply):GetPos()
    for _, other in ipairs(player.GetAll()) do
        if other ~= ply and other:Alive() then
            local d = Ent(other):GetPos():Distance(from)
            if d <= CFG.HELP_DIST and (not bestD or d < bestD) then best, bestD = other, d end
        end
    end
    return best
end

local PANIC_GESTURES = {}
local function AddPanicGesture(act)
    if act then table.insert(PANIC_GESTURES, act) end
end
AddPanicGesture(ACT_GMOD_GESTURE_COVER_MOUTH)
AddPanicGesture(ACT_GMOD_GESTURE_FLINCH)
AddPanicGesture(ACT_GMOD_GESTURE_DISAGREE)
AddPanicGesture(ACT_GMOD_GESTURE_WAVE)
AddPanicGesture(ACT_GMOD_GESTURE_POINT)

local function ClearPanic(ply, st)
    if IsValid(ply) and ply.SetViewPunchAngles then
        pcall(ply.SetViewPunchAngles, ply, angle_zero)
    end
    if st then st.panic = nil end
end

local function AdrenalineBoost(ply, amount)
    local org = IsValid(ply) and ply.organism
    if not org then return end
    amount = amount or 2
    org.adrenaline = math.max(org.adrenaline or 0, math.min(amount, 2))
    org.adrenalineAdd = math.max(org.adrenalineAdd or 0, amount)
    org.fear = math.max(org.fear or 0, 1)
end

local function LetGoLeftHand(ply)
    local rag = IsValid(ply) and ply.FakeRagdoll
    if not IsValid(rag) then return false end
    local cons = rag.ConsLH
    if not IsValid(cons) then return false end
    cons:Remove()
    rag.ConsLH = nil
    rag.cooldownLH = CurTime() + 8.0
    for i = 1, 4 do
        local bone = rag:LookupBone("ValveBiped.Bip01_L_Finger" .. i .. "1")
        if bone then rag:ManipulateBoneAngles(bone, Angle(0, 0, 0)) end
    end
    return true
end

local function PanicStand(ply, st, now, dt)
    local t = now - (st.start or now)
    local p = st.panic
    if not p then
        p = { nextGesture = now + 0.35, nextView = 0, nextStep = now + 0.5 }
        st.panic = p
    end

    local k = math.Clamp(1 - t / 8, 0.35, 1)

    local ang = ply:GetAngles()
    local f = ang:Forward()
    local r = ang:Right()
    local fwd = Vector(f.x, f.y, 0)
    local right = Vector(r.x, r.y, 0)
    if fwd:LengthSqr() > 0.01 then fwd:Normalize() else fwd = Vector(1, 0, 0) end
    if right:LengthSqr() > 0.01 then right:Normalize() else right = Vector(0, 1, 0) end

    local phase = t * 1.35
    local sx = math.sin(phase) * 0.7 + math.sin(phase * 0.53 + 1.1) * 0.3
    local sy = math.sin(phase * 0.77 + 2.0)
    local dir = fwd * sy + right * sx
    if dir:LengthSqr() > 0.01 then dir:Normalize() end

    local v = ply:GetVelocity()
    if ply:OnGround() then
        if now >= (p.nextStep or 0) then
            p.nextStep = now + math.Rand(0.55, 1.05)
            p.stepSide = -(p.stepSide or 1)
            local side = p.stepSide
            p.stepUntil = now + math.Rand(0.12, 0.22)
            local sp = CFG.PANIC_STAND_SPEED * k
            p.stepVel = Vector(
                (right.x * side * 0.9 + fwd.x * 0.45) * sp,
                (right.y * side * 0.9 + fwd.y * 0.45) * sp,
                v.z)
        end
        if now < (p.stepUntil or 0) and p.stepVel then
            ply:SetVelocity(p.stepVel)
        else
            local sp = (CFG.PANIC_STAND_SPEED * 0.55 + 35 * math.abs(math.sin(phase * 1.7))) * k
            ply:SetVelocity(Vector(dir.x * sp, dir.y * sp, v.z))
        end
    end

    if now >= (p.nextView or 0) then
        p.nextView = now + 0.05
        local a = Angle(
            (math.sin(t * 2.2) * 2.2 + math.sin(t * 3.7 + 0.6) * 0.8) * k,
            math.sin(t * 1.6 + 0.9) * 3.8 * k,
            math.sin(t * 1.1) * 1.4 * k)
        if ply.SetViewPunchAngles then
            pcall(ply.SetViewPunchAngles, ply, a)
        else
            ply:ViewPunch(Angle(a.p * 0.08, a.y * 0.08, 0))
        end
    end

    if now >= (p.nextGesture or 0) then
        p.nextGesture = now + math.Rand(CFG.PANIC_GESTURE_MIN, CFG.PANIC_GESTURE_MAX)
        if #PANIC_GESTURES > 0 then
            local slot = GESTURE_SLOT_ATTACK_AND_RELOAD or 0
            local act = PANIC_GESTURES[math.random(#PANIC_GESTURES)]
            pcall(ply.AnimRestartGesture, ply, slot, act, true)
        end
    end
end

local function StopLaunch(ply, rag)
    if not IsValid(ply) then return end
    rag = rag or ply.FakeRagdoll or ply.RagdollDeath or ply:GetNWEntity("RagdollDeath")
    if not IsValid(rag) then return end
    for i = 0, rag:GetPhysicsObjectCount() - 1 do
        local p = rag:GetPhysicsObjectNum(i)
        if IsValid(p) then
            local v = p:GetVelocity()
            p:Wake()
            p:SetVelocity(Vector(v.x * 0.03, v.y * 0.03, math.min(v.z, 0)))
            p:SetAngleVelocity(p:GetAngleVelocity() * 0.22)
        end
    end
end

local function TenseRagdoll(rag, duration)
    if not IsValid(rag) then return end
    local id = "ZC_NeckTense_" .. rag:EntIndex()
    local stopAt = CurTime() + (duration or 1.0)
    timer.Create(id, 0.03, 0, function()
        if not IsValid(rag) or CurTime() >= stopAt then
            timer.Remove(id)
            return
        end
        for i = 0, rag:GetPhysicsObjectCount() - 1 do
            local p = rag:GetPhysicsObjectNum(i)
            if IsValid(p) then
                p:Wake()
                p:SetAngleVelocity(p:GetAngleVelocity() * 0.35)
            end
        end
    end)
end

local POSTURES = {
    "pedal", "curl", "seizure", "swim", "backclutch", "arch", "clutch",
    "flail",
}

local function ApplyPosture(st, name)
    st.posture = name
    st.hedgehog = (name == "curl")
    st.swimPosture = (name == "swim")
    st.backPosture = (name == "backclutch")
    st.archPosture = (name == "arch")
    st.clutchPosture = (name == "clutch")
    st.seizurePosture = (name == "seizure")
    st.flailPosture = (name == "flail")
    st.legsActive = (name == "pedal" or name == "swim" or name == "seizure")
        and not st.flailPosture
    st.postureStart = CurTime()
    if st.swimPosture then
        st.swimClutch = math.random(2)
        st.swimLegNext = 0
        st.swimLegTuck = 0.5
    end
end

local function Die(ply, st, id)
    timer.Remove(id)
    if IsValid(ply) then
        ply:SetNWBool("ZC_NeckDown", false)
        ResetStandingArm(ply)
    end
    RestoreMass(st)
    ClearPanic(ply, st)
    LetGoLeftHand(ply)

    StopSlashSound(ply, st, 0.6)
    SendMusicStopNow(ply)
    if IsValid(ply) then ply.ZC_NeckMute = CurTime() + 2 end
    local deadEnt = Ent(ply)
    if IsValid(deadEnt) then deadEnt.ZC_NeckMute = CurTime() + 2 end
    ClearClient(ply)
    if st and st.suicide and st.hammer then ply:SetVelocity(Vector(0, 0, 0)) end
    if st and st.profile and st.profile.name == "small" then
        local v = ply:GetVelocity()
        ply:SetVelocity(Vector(0, 0, math.min(v.z, 0)))
        StopLaunch(ply, ply.FakeRagdoll)
    end
    ply.ZC_NeckTense = true
    ply:Kill()
end

local function DoFall(ply, bullet, sev)
    local st = ply.ZC_Neck
    if not st or st.fallen then return end
    st.fallen = true
    if IsValid(ply) then
        ply:SetNWBool("ZC_NeckDown", true)
        ResetStandingArm(ply)
    end
    st.fallTime = nil
    st.wasOnGround = ply:OnGround()
    ClearPanic(ply, st)
    st.nextVomit = CurTime() + 2
    st.downedSmall = (not bullet and st.profile and st.profile.name == "small"
        and st.wasDowned)
    st.smallPanic = (not bullet and st.profile and st.profile.name == "small"
        and not st.downedSmall)
    if st.smallPanic then
        local a = math.Rand(0, math.pi * 2)
        st.fallLean = Vector(math.cos(a), math.sin(a), 0):GetNormalized()
        st.panicPhase = 0
        st.panicClutch = 1
    end

    if st.profile.bicycle then
        st.legsActive = true
    elseif st.profile.swim then
        st.legsActive = false
    else
        local r = math.random()
        if bullet then
            st.legsActive = r < CFG.PEDAL_BULLET
        elseif sev <= CFG.PEDAL_SMALL_MAX then
            st.legsActive = false
            st.gentle = true
        elseif sev <= CFG.PEDAL_MID_MAX then
            st.legsActive = r < CFG.PEDAL_MID
        elseif sev >= CFG.PEDAL_LARGE_MIN then
            st.legsActive = true
        else
            st.legsActive = r < CFG.PEDAL_BIG
        end
    end

    st.hedgehog = math.random() < st.profile.hedgehogChance
    if sev >= CFG.PEDAL_LARGE_MIN and not bullet then st.hedgehog = false end
    if st.hedgehog then st.legsActive = false end
    st.pedalDown = st.profile.bicycle and math.random() < CFG.PEDAL_DOWN_CHANCE

    st.smallCalm = (st.profile and st.profile.name == "small"
        and not st.wasDowned) or false
    if st.smallCalm then
        st.smallPanic = true
        st.balanceHold = math.Rand(CFG.SMALL_BALANCE_MIN, CFG.SMALL_BALANCE_MAX)
        st.balanceBroken = false
        st.legsActive = false
        st.gentle = false
        st.hedgehog = false
        st.catch = false
    end
    st.crawl = false
    st.smallPedal = (not bullet and st.profile
        and st.profile.name == "small") or false
    if st.smallPedal then
        st.hedgehog = false
        st.gentle = false
    end

    if not bullet and st.profile and st.profile.name == "large"
        and math.random() < 0.35 then
        st.profile.bicycle = false
        st.flailAfterPedal = true
    elseif bullet and st.profile and st.profile.name == "bullet"
        and math.random() < 0.70 then
        st.profile.bicycle = false
        -- при попадании в артерию человек хватается за рану, а не разбрасывает
        -- конечности: поза flail (ноги вверх, руки в стороны) остаётся только
        -- для обычного пулевого пореза без артерии
        if ArteryCut(ply.organism) then
            ApplyPosture(st, "clutch")
        else
            ApplyPosture(st, "flail")
        end
    end

    if not bullet and st.profile and st.profile.name == "normal" then
        local name = POSTURES[math.random(#POSTURES)]
        ApplyPosture(st, name)
        if not st.legsActive and not st.seizurePosture and not st.swimPosture then
            ApplyPosture(st, (math.random(2) == 1) and "seizure" or "swim")
        end
    end

    if not st.smallCalm and not st.crawl and not st.hedgehog
        and math.random() < st.profile.catchChance then
        st.catch = math.random(2)
        local h = math.Rand(0, math.pi * 2)
        st.catchDir = Vector(math.cos(h) * 0.25, math.sin(h) * 0.25, -1):GetNormalized()
    end

    if st.smallCalm or st.crawl then
        local v = ply:GetVelocity()
        if st.wasOnGround then
            ply:SetVelocity(Vector(0, 0, 0))
        else
            ply:SetVelocity(Vector(v.x * 0.12, v.y * 0.12, math.min(v.z, 0)))
        end
    end
    if not IsValid(ply.FakeRagdoll) then hg.Fake(ply) end
    if st.smallCalm or st.crawl then
        StopLaunch(ply, ply.FakeRagdoll)
        timer.Simple(0, function()
            if IsValid(ply) and (st.smallCalm or st.crawl) then
                StopLaunch(ply, ply.FakeRagdoll)
            end
        end)
    end
    timer.Simple(0, function()
        if IsValid(ply) and ply.organism then
            ply:SetNetVar("arterialwounds", ply.organism.arterialwounds)
        end
    end)
end

local function SetupBody(st, ply, rag, profile)
    st.rag = rag
    st.ply = ply
    st.head   = Phys(rag, "ValveBiped.Bip01_Head1")
    st.spine  = Phys(rag, "ValveBiped.Bip01_Spine2")
    st.pelvis = Phys(rag, "ValveBiped.Bip01_Pelvis")
    st.spineBone = rag:LookupBone("ValveBiped.Bip01_Spine2")
    st.hands  = { Phys(rag, "ValveBiped.Bip01_R_Hand"), Phys(rag, "ValveBiped.Bip01_L_Hand") }
    st.fore   = { Phys(rag, "ValveBiped.Bip01_R_Forearm"), Phys(rag, "ValveBiped.Bip01_L_Forearm") }
    st.upper  = { Phys(rag, "ValveBiped.Bip01_R_UpperArm"), Phys(rag, "ValveBiped.Bip01_L_UpperArm") }
    local rc, lc = Phys(rag, "ValveBiped.Bip01_R_Calf"), Phys(rag, "ValveBiped.Bip01_L_Calf")
    st.feet = {
        { thigh = Phys(rag, "ValveBiped.Bip01_R_Thigh"), calf = rc, foot = Phys(rag, "ValveBiped.Bip01_R_Foot") or rc, phase = 0 },
        { thigh = Phys(rag, "ValveBiped.Bip01_L_Thigh"), calf = lc, foot = Phys(rag, "ValveBiped.Bip01_L_Foot") or lc, phase = math.pi },
    }
    if not (st.spine and st.pelvis) then return end

    st.baseSpine = st.spine:GetMass()
    st.basePelvis = st.pelvis:GetMass()
    st.massMult = 1
    st.press = st.press or {}

    st.flip = false
    if CFG.FLIP_FWD == "auto" then
        local _, up, fwd = RawFrame(st, rag)
        local face = Angle(0, ply:GetAngles().y, 0):Forward()
        local flat = Vector(fwd.x, fwd.y, 0)
        if up.z > 0.6 and flat:LengthSqr() > 0.15 then
            st.flip = flat:GetNormalized():Dot(face) < 0
        end
    else
        st.flip = CFG.FLIP_FWD and true or false
    end

    st.noSupport = not (st.wasOnGround and GroundBelow(rag, ply, st.pelvis:GetPos(), CFG.GROUND_DIST))
    if st.smallCalm and st.wasOnGround then st.noSupport = false end
    st.air = false

    if not st.fallTime then st.fallTime = CurTime() end

    if profile.tense > 0 and st.wasOnGround then
        for i = 0, rag:GetPhysicsObjectCount() - 1 do
            local p = rag:GetPhysicsObjectNum(i)
            if IsValid(p) then
                p:AddVelocity(Vector(
                    math.Rand(-1, 1) * 40, math.Rand(-1, 1) * 40, -45))
            end
        end
    end
    st.ready = true
end

local function CrawlMode(st, now)
    if st.crawlMode == "turn" then
        if not st.crawlTurnStart then
            st.crawlTurnStart = now
            st.crawlModeUntil = now + 1.6
            return st.crawlMode
        end
        if now >= (st.crawlModeUntil or 0) then
            st.crawlMode = "crawl"
            st.crawlModeUntil = now + math.Rand(2.8, 4.6)
            st.crawlPhase = 0
        end
        return st.crawlMode
    end
    if now < (st.crawlModeUntil or 0) then return st.crawlMode end

    if st.crawlMode == "crawl" then
        st.crawlMode = "kick"
        st.crawlModeUntil = now + math.Rand(1.1, 1.9)
        st.crawlKickArm = nil
    elseif st.crawlMode == "kick" then
        st.crawlMode = "neck"
        st.crawlModeUntil = now + math.Rand(2.0, 3.4)
        st.crawlKickArm = nil
    else
        st.crawlMode = "crawl"
        st.crawlModeUntil = now + math.Rand(2.8, 4.6)
        st.crawlPhase = 0
    end
    return st.crawlMode
end

local function SmallCrawl(st, ply, now, dt, fallT, pelvisPos, up, fwd, grip, floorZ, bloodRate)
    if not st.crawl or not st.spine or not st.pelvis then return end
    local mode = st.crawlMode or "turn"

    local bodyFwd = Vector(up.x, up.y, 0)
    if bodyFwd:LengthSqr() < 0.01 then bodyFwd = Vector(fwd.x, fwd.y, 0) end
    if bodyFwd:LengthSqr() < 0.01 then bodyFwd = Vector(1, 0, 0) end
    bodyFwd:Normalize()
    local worldDown = Vector(0, 0, -1)

    if mode == "turn" then
        local turned = math.abs(fwd.z) > 0.55 and fwd.z < 0
        local turnT = now - (st.crawlTurnStart or now)
        if not turned and turnT < 1.5 then
            local sign = st.crawlTurnSign or 1
            local fade = 1 - math.Clamp(turnT / 1.5, 0, 1)
            local function roll(p, force)
                if not IsValid(p) then return end
                local av = p:GetAngleVelocity()
                if math.abs(av:Dot(up)) < 130 then
                    p:AddAngleVelocity(up * force * sign * fade)
                end
            end
            roll(st.spine, 7.5)
            roll(st.pelvis, 5.0)
            roll(st.head, 3.0)
        end
        for i = 1, 2 do
            local shoulder = st.upper[i] and st.upper[i]:GetPos() or pelvisPos
            local target = shoulder + bodyFwd * 8 + worldDown * 6
            if st.hands[i] then Pull(st.hands[i], target, 0.18, 6, 130) end
        end
        return
    end

    local chest = LerpVector(0.7, pelvisPos, st.spine:GetPos())

    if mode == "neck" then
        HoldNeck(st, grip, { 1, 1 })
        local slow = (st.crawlPhase or 0) + math.min(dt * 1.1 * math.pi * 2, 0.4)
        st.crawlPhase = slow
        for _, f in ipairs(st.feet) do
            Cycle(f, slow, 0.12, 0, pelvisPos, up, fwd, chest, false, false, floorZ)
        end
        return
    end

    if mode == "kick" then
        st.crawlPhase = (st.crawlPhase or 0) + math.min(dt * 4.2 * bloodRate * math.pi * 2, 0.9)
        st.crawlKickArm = st.crawlKickArm or (math.random() < 0.5 and 1 or 2)
        for _, f in ipairs(st.feet) do
            Cycle(f, st.crawlPhase, 0.58, 0, pelvisPos, up, fwd, chest, false, true, floorZ, false)
        end
        SwimArm(st, st.crawlKickArm, st.crawlPhase * 0.8, 0.52, up, fwd)
        return
    end

    st.crawlPhase = (st.crawlPhase or 0) + math.min(dt * 2.6 * math.pi * 2, 1.2)
    local freeHand = (math.sin(st.crawlPhase) >= 0) and 1 or 2
    st.crawlGrip = 3 - freeHand
    local shoulder = st.upper[freeHand] and st.upper[freeHand]:GetPos() or pelvisPos
    local reach = bodyFwd * (17 + 8 * math.sin(st.crawlPhase)) + worldDown * 7
    if st.fore[freeHand] then
        Pull(st.fore[freeHand], LerpVector(0.45, shoulder, shoulder + reach), 0.28, 8, 220)
    end
    if st.hands[freeHand] then
        Pull(st.hands[freeHand], shoulder + reach, 0.38, 8, 220)
    end

    local legPhase = st.crawlPhase + math.pi
    for i, f in ipairs(st.feet) do
        Cycle(f, legPhase + (i == 1 and 0 or math.pi), 0.30, 0,
            pelvisPos, up, fwd, chest, false, false, floorZ)
    end

    if IsValid(st.pelvis) then
        local along = st.pelvis:GetVelocity():Dot(bodyFwd)
        if along < 9 then st.pelvis:AddVelocity(bodyFwd * 1.6) end
    end
end

local function SmallFloorControl(ply, st)
    if not (st and st.profile and st.profile.name == "small") then return false end
    if not st.fallen or st.air ~= false then return false end
    local rag = IsValid(ply) and ply.FakeRagdoll or nil
    if not IsValid(rag) or not st.pelvis then return false end
    if not GroundBelow(rag, ply, st.pelvis:GetPos(), 12) then return false end
    if st.smallPedal then return true end
    local landed = st.floorTime or st.fallTime or 0
    return CurTime() < landed + 1.0
end

local function SpasmTick(ply, st, now, dt, pelvisPos, up, fwd, intensity)
    if not st.spasmNext then st.spasmNext = now + math.Rand(0.2, 0.7) end
    if not st.spasmLimb and now >= st.spasmNext then
        st.spasmLimb = math.random(4)
        st.spasmExtend = (intensity or 1) >= 1 and math.random() < 0.5 or false
        st.spasmBend = st.spasmExtend and math.Rand(0.22, 0.48)
            or math.Rand(0.60, 0.88)
        st.spasmUntil = now + math.Rand(0.18, 0.55)
        st.spasmNext = st.spasmUntil + math.Rand(0.15, 0.6)
    end
    if not st.spasmLimb then return end
    if now >= st.spasmUntil then
        st.spasmLimb = nil
        return
    end

    local chest = (IsValid(st.spine) and st.spine:GetPos()) or pelvisPos
    local side = up:Cross(fwd)
    if side:LengthSqr() < 0.001 then side = Vector(0, 1, 0) end
    side:Normalize()
    intensity = intensity or 1
    local gz = GroundZ(IsValid(ply) and ply.FakeRagdoll or nil, ply, pelvisPos)

    local i = st.spasmLimb
    if i <= 2 then
        local leg = st.feet and st.feet[i]
        if not leg then return end
        local bend = st.spasmBend or (st.spasmExtend and 0.35 or 0.7)
        local foot, calf, thigh
        if not st.isBullet then
            foot, calf, thigh = BentLegTargets(leg, pelvisPos, up, fwd, bend, gz)
        else
            local sign = i == 1 and -1 or 1
            local target
            if st.spasmExtend then
                target = pelvisPos + fwd * math.Rand(24, 38)
                    + side * sign * math.Rand(4, 14) + up * math.Rand(2, 10)
            else
                target = pelvisPos + fwd * math.Rand(2, 10)
                    + side * sign * math.Rand(2, 6) + up * math.Rand(-2, 4)
            end
            KeepAbove(target, gz, 3)
            foot = target
            calf = LerpVector(0.45, pelvisPos, target)
            thigh = pelvisPos
        end
        if IsValid(leg.foot) then
            Pull(leg.foot, foot, 0.6, 18 * intensity, 520)
        end
        if IsValid(leg.calf) then
            Pull(leg.calf, calf, 0.4, 12 * intensity, 380)
        end
        if IsValid(leg.thigh) then
            Pull(leg.thigh, thigh, 0.25, 8 * intensity, 260)
        end
    else
        local h = i - 2
        local hand, fore = st.hands[h], st.fore[h]
        local sign = h == 1 and 1 or -1
        local target
        if st.spasmExtend then
            target = chest + side * sign * math.Rand(16, 30)
                + up * math.Rand(8, 20) + fwd * math.Rand(2, 12)
        else
            target = chest + side * sign * math.Rand(4, 10)
                + up * math.Rand(2, 8) + fwd * math.Rand(2, 6)
        end
        if IsValid(hand) then Pull(hand, target, 0.6, 16 * intensity, 420) end
        if IsValid(fore) then
            Pull(fore, LerpVector(0.5, chest, target), 0.35,
                10 * intensity, 300)
        end
        local open = (math.sin(now * 12) + 1) * 0.5
        UpdateFingers(st, Ent(ply), open, now, dt)
    end
end

local function FlailTick(ply, st, now, dt, pelvisPos, up, fwd)
    local chest = (IsValid(st.spine) and st.spine:GetPos()) or pelvisPos
    local side = up:Cross(fwd)
    if side:LengthSqr() < 0.001 then side = Vector(0, 1, 0) end
    side:Normalize()
    local gz = GroundZ(IsValid(ply) and ply.FakeRagdoll or nil, ply, pelvisPos)

    if not st.flailNext then st.flailNext = now + 0.2 end
    if now >= st.flailNext then
        st.flailNext = now + math.Rand(0.35, 0.9)
        st.flailLeg = math.random(2)
        st.flailBend = math.Rand(0.28, 0.82)
        st.flailUntil = now + math.Rand(0.15, 0.38)
    end

    if now < (st.flailUntil or 0) then
        local i = st.flailLeg or 1
        local leg = st.feet and st.feet[i]
        if leg then
            local foot, calf, thigh
            if not st.isBullet then
                foot, calf, thigh = BentLegTargets(leg, pelvisPos, up, fwd,
                    st.flailBend or 0.55, gz)
            else
                local target = pelvisPos + fwd * math.Rand(30, 46)
                    + side * (i == 1 and -12 or 12) + up * math.Rand(4, 18)
                KeepAbove(target, gz, 3)
                foot = target
                calf = LerpVector(0.45, pelvisPos, target)
                thigh = pelvisPos
            end
            if IsValid(leg.foot) then
                Pull(leg.foot, foot, 0.6, 24, 650)
            end
            if IsValid(leg.calf) then
                Pull(leg.calf, calf, 0.4, 16, 480)
            end
            if IsValid(leg.thigh) then
                Pull(leg.thigh, thigh, 0.25, 10, 300)
            end
        end
    end

    local open = (math.sin(now * 7.5) + 1) * 0.5
    for h = 1, 2 do
        local hand, fore = st.hands[h], st.fore[h]
        local target = chest + up * math.Rand(15, 26)
            + side * (h == 1 and -17 or 17) + fwd * math.Rand(2, 10)
        if IsValid(hand) then Pull(hand, target, 0.55, 16, 400) end
        if IsValid(fore) then
            Pull(fore, LerpVector(0.5, chest, target), 0.35, 10, 300)
        end
    end
    UpdateFingers(st, Ent(ply), open, now, dt)
end

local function OutTwitch(st, rag, now)
    if not (st and st.otrubSince) then return end
    local since = now - st.otrubSince
    local start = CFG.WIGGLE_TIME + CFG.HALT_TIME
    if since < start then return end

    if not st.outTwitchNext then
        st.outTwitchNext = now + math.Rand(0.2, 1.2)
        return
    end
    if now < st.outTwitchNext then return end

    local fade = math.Clamp(1 - (since - start) / CFG.OUT_TWITCH_FADE, 0.25, 1)
    st.outTwitchNext = now + math.Rand(CFG.OUT_TWITCH_MIN, CFG.OUT_TWITCH_MAX)
        / math.max(fade, 0.3)

    local pick = math.random(6)
    if pick <= 2 then
        local hand = st.hands and st.hands[pick]
        local fore = st.fore and st.fore[pick]
        if IsValid(hand) then
            hand:Wake()
            hand:AddAngleVelocity(VectorRand() * math.Rand(10, 24) * fade)
            hand:AddVelocity(Vector(math.Rand(-4, 4), math.Rand(-4, 4),
                math.Rand(0, 4)) * fade)
        end
        if IsValid(fore) then
            fore:AddAngleVelocity(VectorRand() * math.Rand(4, 10) * fade)
        end
    elseif pick <= 4 then
        local f = st.feet and st.feet[pick - 2]
        if f then
            if IsValid(f.foot) then
                f.foot:Wake()
                f.foot:AddAngleVelocity(VectorRand() * math.Rand(12, 28) * fade)
                local v = f.foot:GetVelocity()
                f.foot:SetVelocity(Vector(v.x, v.y,
                    math.max(v.z, 0) + math.Rand(4, 14) * fade))
            end
            if IsValid(f.calf) then
                f.calf:AddAngleVelocity(VectorRand() * math.Rand(4, 10) * fade)
            end
        end
    else
        local i = pick - 4
        local upper = st.upper and st.upper[i]
        if IsValid(upper) then
            upper:AddAngleVelocity(VectorRand() * math.Rand(4, 9) * fade)
        end
    end
end

local function Tick(ply)
    local id = "ZC_Neck_" .. (IsValid(ply) and ply:EntIndex() or 0)
    local st = IsValid(ply) and ply.ZC_Neck
    if not st or not ply:Alive() or not ply.organism then
        timer.Remove(id)
        RestoreMass(st)
        if IsValid(ply) then
            ClearClient(ply)
            if st and not ply:Alive() then ply.ZC_Neck = nil end
        end
        return
    end

    local org = ply.organism
    local profile = st.profile
    local now = CurTime()
    local dt = math.Clamp(now - (st.last or now), 0, 0.2)
    st.last = now
    local elapsed = now - st.start
    local ent = Ent(ply)

    if st.letGoAt and now >= st.letGoAt then
        st.letGoAt = nil
        LetGoLeftHand(ply)
    end

    local zOut = org.otrub and org.blood <= CFG.PASS_OUT_BLOOD
    if zOut and not st.out and not st.outGraceUntil then
        st.outGraceUntil = now + CFG.CONSCIOUS_GRACE
    elseif not zOut then
        st.outGraceUntil = nil
    end
    local out = st.out or (zOut and now >= (st.outGraceUntil or 0)) or false
    if out then
        st.otrubSince = st.otrubSince or now
    else
        st.otrubSince = nil
    end

    if not st.pedalStopped
        and (zOut or (tonumber(org.blood) or 5000)
            <= CFG.PASS_OUT_BLOOD + CFG.PEDAL_STOP_BUFFER) then
        st.pedalStopped = true
        st.smallPedalOn = false
        st.spasmNext = now + 0.15
    end

    if st.flailAfterPedal and st.pedalStopped and not out then
        ApplyPosture(st, ArteryCut(org) and "clutch" or "flail")
        st.flailAfterPedal = nil
    end

    local ramp = Smooth(elapsed / profile.painRamp)
    local targetPain = profile.painBurst + (profile.painPeak - profile.painBurst) * ramp
    if out then targetPain = 0 end
    if targetPain >= (st.pain or 0) then
        st.pain = targetPain
    else
        st.pain = math.max(st.pain - CFG.PAIN_FALL * dt, targetPain)
    end
    local painFrac = st.pain or 0
    if type(org.avgpain) == "number" then
        org.avgpain = math.max(org.avgpain, painFrac * CFG.PAIN_CAP)
    end
    if CFG.HOLD_SHOCK and not out and org.blood > CFG.PASS_OUT_BLOOD + 300 and type(org.shock) == "number" then
        org.shock = math.min(org.shock, CFG.SHOCK_CEIL)
    end

    local bpm = math.Clamp(org.pulse or 70, 20, 220)
    st.beat = (st.beat or 0) + dt * bpm / 60
    local ph = st.beat % 1
    local wave = math.exp(-ph * 5) * 5
    local pressure = math.Clamp(org.blood / 5000, 0.25, 1) * math.Clamp(bpm / 70, 0.4, 1.2)
    local grace = st.pocketArtery and not st.fallen and now < (st.graceUntil or 0)
    local mult = (out and CFG.UNCON_DRAIN_MULT or 1) * profile.drainMult
    if grace then mult = mult * CFG.POCKET_ARTERY_DRAIN end
    org.blood = math.max(org.blood - CFG.DRAIN_PER_SEC * pressure * mult * (0.5 + 0.5 * wave) * dt, 1)
    if grace then org.blood = math.max(org.blood, CFG.DEATH_BLOOD + 120) end
    PulseGate(org, now, bpm, ph, profile.pulseDuty)

    local beatN = math.floor(st.beat)
    if beatN ~= (st.lastBeatN or beatN) then
        st.lastBeatN = beatN
        if not out and org.blood > CFG.DEATH_BLOOD then
            local w = FindArtery(org)
            if w then
                local entB = Ent(ply)
                local base = NeckSprayDir(entB, w)
                local carry = entB:GetVelocity()
                local power = math.Clamp(bpm / 90, 0.5, 2)
                    * math.Clamp(org.blood / 5000, 0.3, 1)
                    * (profile.sprayMult or 1)
                for i = 1, math.random(4, 8) do
                    Droplet(ply, org, w, carry + base * (8 + math.random(24) * power) + VectorRand() * 12)
                end
            end
        end
    end

    local diedOut = out and (now - st.otrubSince) >= CFG.DEATH_AFTER_UNCON * (profile.deathMult or 1)
    if not grace and (org.blood <= CFG.DEATH_BLOOD or diedOut) then
        Die(ply, st, id)
        return
    end

    BloodBurst(ply, st, org, now, dt)

    if ent:WaterLevel() >= 3 then
        st.waterT = (st.waterT or 0) + dt
        if not st.drowning and st.waterT > 0.5 then
            st.drowning = true
            Think(ply, "water", profile)
            st.thoughtStage = "water"
            st.lastStageThought = now
            st.nextThought = now + math.Rand(CFG.THOUGHT_MIN, CFG.THOUGHT_MAX)
        end
        if st.waterT >= CFG.DROWN_TIME then
            Die(ply, st, id)
            return
        end
    else
        st.waterT = math.max((st.waterT or 0) - dt * 2, 0)
        if st.waterT <= 0 then st.drowning = false end
    end

    if out and st.musicOn then
        st.musicOn = false
        SendMusic(ply, false)
    end

    if not out and now >= (st.nextVomit or 0) and (st.fallen or st.out) then
        st.nextVomit = now + CFG.VOMIT_COOLDOWN
        DoVomit(ply)
        Think(ply, "vomit", st.profile)
        st.thoughtStage = "vomit"
        st.lastStageThought = now
        st.nextThought = now + math.Rand(CFG.THOUGHT_MIN, CFG.THOUGHT_MAX)
        ply:ViewPunch(Angle(math.Rand(-3, 3), math.Rand(-3, 3), 0))
    end

    if not st.dropped and st.dropDelay and st.fallTime and not out
        and now >= st.fallTime + st.dropDelay then
        st.dropped = true
        GentleDrop(ply, st)
    end

    if CFG.VOMIT_ON_VOICE and not out and st.talkedAt and now - st.talkedAt < 0.4
        and now >= (st.nextVomit or 0) and elapsed > 0.3 then
        st.nextVomit = now + CFG.VOMIT_COOLDOWN
        DoVomit(ply)
        Think(ply, "vomit")
        st.thoughtStage = "vomit"
        st.lastStageThought = now
        st.nextThought = now + math.Rand(CFG.THOUGHT_MIN, CFG.THOUGHT_MAX)
    end

    Cosmetics(ply, st, now, painFrac, out)
    if now >= (st.nextState or 0) then
        st.nextState = now + 0.25
        SendState(ply, true, org.blood, bpm, out, st.sev)
    end

    if not out then
        local stage = ThoughtStage(st, profile, org, now)
        if stage ~= st.thoughtStage then
            local wasAdrenaline = st.thoughtStage == "adrenaline"
                or st.thoughtStage == "suicideAdrenaline"
            st.thoughtStage = stage
            if not wasAdrenaline and now - (st.lastStageThought or -10) > 0.8 then
                st.thoughtDue = now + 0.45
                st.lastStageThought = now
            end
        end
        if now >= (st.thoughtDue or st.nextThought or 0) then
            st.thoughtDue = nil
            st.nextThought = now + math.Rand(CFG.THOUGHT_MIN, CFG.THOUGHT_MAX)
            if stage == "adrenaline" or stage == "suicideAdrenaline" then
                st.adrenalineSaid = true
            end
            Think(ply, stage, profile)
        end
    end

    if st.standUntil and not st.fallen then
        if IsValid(ply.FakeRagdoll) or out or now >= st.standUntil then
            st.standUntil = nil
            DoFall(ply, st.isBullet, st.sev or 0.5)
            return
        end
        if type(org.needfake) == "boolean" and (org.consciousness or 1) > 0.15 then
            org.needfake = false
        end
        if st.smallPanic and not st.smallCalm then PanicStand(ply, st, now, dt) end
        return
    end

    local rag = ply.FakeRagdoll
    if not IsValid(rag) then return end
    if st.rag ~= rag then SetupBody(st, ply, rag, profile) end
    if not (st.ready and st.head and st.spine and st.pelvis and st.hands[1] and st.hands[2]) then return end

    if out and not st.unconsciousTense then
        st.unconsciousTense = true
        st.tenseUntil = now + 1.0
    end
    if st.tenseUntil then
        if now < st.tenseUntil then
            for i = 0, rag:GetPhysicsObjectCount() - 1 do
                local p = rag:GetPhysicsObjectNum(i)
                if IsValid(p) then
                    p:Wake()
                    p:SetAngleVelocity(p:GetAngleVelocity() * 0.35)
                end
            end
            return
        end
        st.tenseUntil = nil
    end

    if rag:IsPlayerHolding() then
        SetTorsoMass(st, 1)
        return
    end

    curBase = st.pelvis:GetVelocity()

    st.air = not GroundBelow(rag, ply, st.pelvis:GetPos(), st.air and CFG.AIR_EXIT or CFG.AIR_ENTER)
    if st.air then
        st.floorTime = nil
    elseif not st.floorTime and GroundBelow(rag, ply, st.pelvis:GetPos(), 12) then
        st.floorTime = now
    end

    local strength = math.Clamp((org.blood - 2000) / 3000, 0.25, 1)
    local bloodRate = math.Clamp(org.blood / 5000, 0.3, 1)
    local grip = (0.3 + 0.7 * strength) * profile.holdGrip

    local pelvisPos, up, fwd = GetFrame(st, rag)

    if st.smallCalm and not st.balanceBroken then
        local sinceFall = now - st.fallTime
        local tilt = math.deg(math.acos(math.Clamp(up.z, -1, 1)))
        if (sinceFall > 0.12 and tilt > CFG.SMALL_BALANCE_TILT)
            or sinceFall > (st.balanceHold or CFG.SMALL_BALANCE_MAX) then
            st.balanceBroken = true
        end
    end

    if ent:WaterLevel() >= 3 then
        local surf = WaterSurface(pelvisPos)
        local worldUp = Vector(0, 0, 1)
        local yawRate = 0
        if IsValid(st.spine) then yawRate = st.spine:GetAngleVelocity():Dot(worldUp) end
        if surf then
            local lift = math.Clamp((surf - 6 - pelvisPos.z) * 5, -50, 60)
            for i = 0, rag:GetPhysicsObjectCount() - 1 do
                local p = rag:GetPhysicsObjectNum(i)
                if IsValid(p) then
                    local v = p:GetVelocity()
                    p:Wake()
                    p:SetVelocity(Vector(v.x * 0.988, v.y * 0.988,
                        math.Clamp(v.z + lift * 0.5, -120, 90)))

                    local av = p:GetAngleVelocity()
                    if math.abs(yawRate) > 30 then
                        av = av - worldUp * yawRate * (p == st.head and 0.24 or 0.09)
                    end
                    if p == st.head then
                        p:SetAngleVelocity(av * 0.58)
                    elseif p == st.spine then
                        p:SetAngleVelocity(av * 0.74)
                    else
                        p:SetAngleVelocity(av * 0.88)
                    end
                end
            end
        end
        if not surf then
            for i = 0, rag:GetPhysicsObjectCount() - 1 do
                local p = rag:GetPhysicsObjectNum(i)
                if IsValid(p) then
                    local av = p:GetAngleVelocity()
                    p:Wake()
                    p:SetAngleVelocity(av * (p == st.head and 0.62 or 0.78))
                end
            end
        end

        st.phase = (st.phase or 0) + math.min(dt * 2.4 * math.pi * 2, 0.9)
        for i = 1, 2 do SwimArm(st, i, st.phase, 0.5, up, fwd) end
        if st.feet then
            for _, f in ipairs(st.feet) do
                Cycle(f, st.phase * 0.65, 0.35, 0, pelvisPos, up, fwd, pelvisPos, true, false)
            end
        end
        return
    end

    if st.air and not out then
        SetTorsoMass(st, 1)
        st.phase = (st.phase or 0) + math.min(dt * CFG.AIR_KICK_RATE * bloodRate * math.pi * 2, 1.2)
        local chest = LerpVector(0.7, pelvisPos, st.spine:GetPos())
        for _, f in ipairs(st.feet) do
            Cycle(f, st.phase, 1, 0, pelvisPos, up, fwd, chest,
                profile.swim, profile.bicycle, nil, st.pedalDown)
        end
        if painFrac > 0.45 then
            for i = 1, 2 do SwimArm(st, i, st.phase * 0.8, 0.9, up, fwd) end
        else
            HoldNeck(st, grip, nil)
        end
        return
    end

    if out then
        SetTorsoMass(st, 1)
        local since = now - st.otrubSince

        if since < CFG.WIGGLE_TIME then
            PressSim(st, up, fwd, now, CFG.WIGGLE_FORCE)
        else
            if since < CFG.WIGGLE_TIME + CFG.HALT_TIME then
                for i = 0, rag:GetPhysicsObjectCount() - 1 do
                    local p = rag:GetPhysicsObjectNum(i)
                    if IsValid(p) then
                        local v = p:GetVelocity()
                        p:SetVelocity(Vector(v.x * Damp(0.6), v.y * Damp(0.6), v.z))
                        p:AddAngleVelocity(-p:GetAngleVelocity() * Blend(0.3))
                    end
                end
            end
        end
        PlantFloorBody(st, rag)
        OutTwitch(st, rag, now)
        return
    end

    st.lastGrip = grip

    local smallFloor = SmallFloorControl(ply, st)
    local armOverride = smallFloor or st.flailPosture or st.pedalStopped

    local fallT = math.Clamp((now - st.fallTime) / (profile.fallDuration or 2), 0, 1)
    local takeover = Smooth((now - st.fallTime) / 0.4)

    if fallT < 1 and not st.noSupport and not st.air and not profile.bicycle and not st.downedSmall
        and not (st.smallCalm and st.balanceBroken) then
        local g = GRAVITY and GRAVITY:GetFloat() or 600
        local cancel, ramp
        if st.smallCalm then
            cancel = 0.97
            ramp = 0
        elseif st.smallPanic then
            cancel = 0.97
            ramp = Smooth(math.max(0, (fallT - 0.55) / 0.45))
        else
            cancel = 0.85
            ramp = Smooth(fallT)
        end
        local lift = g * cancel * (1 - ramp) * dt
        for i = 0, rag:GetPhysicsObjectCount() - 1 do
            local p = rag:GetPhysicsObjectNum(i)
            if IsValid(p) then p:AddVelocity(Vector(0, 0, lift)) end
        end
    end

    local tenseTime = math.max(profile.tense or 0, st.isBullet and 1.0 or 0)
    if tenseTime > 0 and (now - st.fallTime) < tenseTime and not armOverride then
        local chest = LerpVector(0.7, pelvisPos,
            (IsValid(st.spine) and st.spine:GetPos()) or pelvisPos)
        local side = up:Cross(fwd)
        if side:LengthSqr() < 0.001 then side = Vector(0, 1, 0) end
        side:Normalize()

        for i = 0, rag:GetPhysicsObjectCount() - 1 do
            local p = rag:GetPhysicsObjectNum(i)
            if IsValid(p) then
                p:SetAngleVelocity(p:GetAngleVelocity() * 0.08)
            end
        end

        for i = 1, 2 do
            local target = chest + up * 8 + side * (i == 1 and -7 or 7)
                + fwd * 2
            if IsValid(st.hands[i]) then
                Pull(st.hands[i], target, 0.6, 16, 300)
            end
            if IsValid(st.fore[i]) then
                Pull(st.fore[i], LerpVector(0.5, chest, target), 0.35, 10, 220)
            end
        end
        UpdateFingers(st, Ent(ply), 1, now, dt)
        return
    end

    local life = 1
    if profile.flailTime > 0 then
        life = 1 - Smooth((now - st.fallTime - profile.tense) / profile.flailTime)
    end

    if now >= (st.nextWobble or 0) then
        st.wobbleTarget = math.Rand(0.75, 1.15)
        st.nextWobble = now + math.Rand(0.6, 1.2)
    end
    st.wobble = Lerp(Blend(0.1), st.wobble or 1, st.wobbleTarget or 1)
    local violence = math.Clamp(painFrac * st.wobble, 0, 1)

    local curl
    if st.hedgehog then
        curl = Smooth((fallT - 0.4) / 0.6)
    else
        curl = Smooth((painFrac - CFG.CURL_START) / (1 - CFG.CURL_START)) * Smooth((fallT - 0.3) / 0.7)
    end
    if profile.swim or profile.bicycle or st.swimPosture then curl = 0 end
    if st.smallCalm or st.crawl or st.smallPedal then curl = 0 end
    if st.archPosture or st.backPosture or st.clutchPosture then curl = 0 end

    local yawRate = 0
    if st.lastFwd then
        local cosd = math.Clamp(st.lastFwd:Dot(fwd), -1, 1)
        yawRate = math.deg(math.acos(cosd)) / math.max(dt, 0.001)
    end
    st.lastFwd = Vector(fwd.x, fwd.y, 0)
    if yawRate > CFG.TURN_KICK_RATE and violence > 0.15 and now >= (st.turnKickCd or 0) then
        st.turnKickCd = now + CFG.TURN_KICK_CD
        st.turnKickUntil = now + CFG.TURN_KICK_TIME
    end

    local legsGo = (st.legsActive or now < (st.turnKickUntil or 0))
        and not st.hedgehog and not st.smallCalm and not st.smallPedal
        and not st.crawl and not st.archPosture and not st.backPosture
        and not st.clutchPosture and not st.swimPosture
        and not st.flailPosture and not st.pedalStopped

    local weights = { 1, 1 }
    if st.catch and not armOverride and fallT > 0.05 and fallT < 0.65 then
        local ease = Smooth(math.min((fallT - 0.05) / 0.2, (0.65 - fallT) / 0.2))
        weights[st.catch] = math.min(weights[st.catch], 1 - ease)
        ReachArm(st, st.catch, now, strength, ease, st.catchDir, CFG.CATCH_DIST)
    end

    if st.reach == nil and not armOverride then
        local right = math.random() < 0.5
        local reachBase = st.fallTime
            + ((st.smallPanic or st.smallCalm)
                and (profile.fallDuration or CFG.FALL_SMALL_TIME) or 0)
        st.reach = {
            startAt = reachBase + math.Rand(CFG.REACH_DELAY_MIN, CFG.REACH_DELAY_MAX),
            duration = math.Rand(CFG.REACH_TIME_MIN, CFG.REACH_TIME_MAX),
            hands = { right, not right },
        }
        local h = math.Rand(0, math.pi * 2)
        st.reachDir = Vector(math.cos(h) * 0.6, math.sin(h) * 0.6, 0.55):GetNormalized()
    end

    local reach = st.reach
    local reachLetGo = 0
    local reachLarge = st.profile and st.profile.name == "large"
    if reach and not armOverride then
        local t0, t1 = reach.startAt, reach.startAt + reach.duration
        if now >= t0 and not reach.decided then
            reach.decided = true
            reach.helper = FindHelper(ply)
            if reachLarge then
                if not reach.helper and math.random() > st.profile.reachChance then
                    reach.skip = true
                end
                if reach.helper and math.random() < CFG.HELP_REACH_CHANCE then
                    reach.skip = false
                end
            end
            local shoulder = st.upper[1] and st.upper[1]:GetPos() or st.spine:GetPos()
            if IsValid(reach.helper) and reach.helper:Alive() then
                local helperEnt = Ent(reach.helper)
                local dir = (helperEnt:GetPos() + Vector(0, 0, 40) - shoulder):GetNormalized()
                st.reachDir = (dir + Vector(0, 0, 0.15)):GetNormalized()
            end
            if not reach.skip then Think(ply, "help", profile) end
        end

        if reach.began and IsValid(reach.helper) and IsValid(st.head) then
            local helperEnt = Ent(reach.helper)
            local headPos = st.head:GetPos()
            local look = (helperEnt:GetPos() + Vector(0, 0, 55) - headPos)
            if look:LengthSqr() > 1 then
                local want = look:GetNormalized()
                local cur = st.head:GetAngles():Forward()
                local axis = cur:Cross(want)
                if axis:LengthSqr() > 0.0001 then
                    axis:Normalize()
                    local angle = math.deg(math.acos(math.Clamp(cur:Dot(want), -1, 1)))
                    st.head:AddAngleVelocity(axis * math.min(angle * 2.0, 140))
                end
            end
        end

        if now >= t0 and now < t1 and not reach.skip then
            reach.began = true
            local ease = Smooth(math.min((now - t0) / 0.6, (t1 - now) / 0.6))
            reachLetGo = math.max(reachLetGo, ease)
            for i = 1, 2 do
                if reach.hands[i] then
                    ReachArm(st, i, now, strength, ease, st.reachDir, CFG.REACH_DIST)
                end
            end
        end
    end

    if profile.swim then
        local free = CFG.SWIM_HAND_FREE * Smooth(fallT / 0.6)
        weights[1] = math.min(weights[1], 1 - free)
        weights[2] = math.min(weights[2], 1 - free)
    elseif st.swimPosture then
        local clutch = st.swimClutch or 1
        weights[clutch] = 1
        weights[3 - clutch] = 0.05
    end
    local crawlStart = st.downedSmall and 0.3 or 0.9
    local bodyDown = st.downedSmall or (st.balanceBroken and math.abs(up.z) < 0.6)
        or (st.smallPedal and fallT >= 1)
    local crawlMode
    if st.crawl and not st.air and bodyDown and fallT >= crawlStart then
        crawlMode = CrawlMode(st, now)
        if crawlMode == "turn" then
            weights[1], weights[2] = 0.15, 0.15
        elseif crawlMode == "neck" then
            weights[1], weights[2] = 1, 1
        elseif crawlMode == "kick" then
            weights[1] = math.min(weights[1], 0.3)
            weights[2] = math.min(weights[2], 0.3)
        else
            local clutch = st.crawlGrip or 1
            weights[clutch] = 1
            weights[3 - clutch] = 0.05
        end
    elseif st.smallPedal and not armOverride and not st.air and bodyDown and fallT >= 1 then
        local free = (math.sin(now * 0.45) > 0) and 1 or 2
        st.smallFreeHand = free
        weights[free] = 0.15
        weights[3 - free] = 1

        local shoulder = st.upper[free] and st.upper[free]:GetPos() or pelvisPos
        local side = up:Cross(fwd)
        if side:LengthSqr() > 0.001 then side:Normalize() else side = Vector(0, 1, 0) end
        local target = shoulder + fwd * 9 + side * ((free == 1) and 6 or -6) - up * 5
        if st.fore[free] then
            Pull(st.fore[free], LerpVector(0.5, shoulder, target), 0.16, 4, 60)
        end
        if st.hands[free] then
            Pull(st.hands[free], target, 0.22, 4, 60)
        end
    elseif st.smallCalm then
        weights[1] = 1
        weights[2] = 1
    elseif st.smallPanic and fallT < 1 and not st.hedgehog then
        local clutch = (math.sin((now - st.fallTime) * 1.6) > 0) and 1 or 2
        st.panicClutch = clutch
        weights[clutch] = math.max(weights[clutch], 0.9)
        weights[3 - clutch] = math.min(weights[3 - clutch], 0.1)
    elseif st.backPosture or st.archPosture or st.clutchPosture then
        weights[1], weights[2] = 1, 1
    end

    if reachLetGo > 0 and reach and reach.hands then
        for i = 1, 2 do
            if reach.hands[i] then
                weights[i] = math.min(weights[i], 1 - reachLetGo)
            end
        end
    end

    if not armOverride then
        HoldNeck(st, grip, weights)
    end

    if not armOverride and st.fallen and not st.pedalStopped
        and (st.profile and (st.profile.name == "small" or st.profile.name == "normal")) then
        if not st.patNext then st.patNext = now + math.Rand(2.5, 6.0) end
        if now >= st.patNext then
            st.patHand = math.random(2)
            st.patUntil = now + math.Rand(0.8, 1.6)
            st.patNext = st.patUntil + math.Rand(3.5, 8.0)
        end
        if st.patUntil and now < st.patUntil then
            local neck = LerpVector(0.3, st.head:GetPos(), st.spine:GetPos())
            local hand = st.hands[st.patHand or 1]
            if IsValid(hand) then
                local target = neck
                    + Vector(math.sin(now * 9.0) * 4,
                        math.cos(now * 7.0) * 4,
                        math.sin(now * 11.0) * 2)
                Pull(hand, target, 0.45, 14, 320)
                UpdateFingers(st, Ent(ply), 0.35 + 0.45 *
                    ((math.sin(now * 18) + 1) * 0.5), now, dt)
            end
        end
    end

    if st.seizurePosture then
        SetTorsoMass(st, 1.05)
        st.seizurePhase = (st.seizurePhase or 0) +
            dt * (16 + 7 * math.sin(now * 2.5) + 4 * math.sin(now * 6.3)) * math.pi * 2
        local sk = math.Clamp(1 - fallT * 0.25, 0.45, 1) * strength
        local s1 = math.sin(st.seizurePhase)
        local s2 = math.sin(st.seizurePhase * 1.7 + 1.2)
        local s3 = math.sin(st.seizurePhase * 2.9 + 0.4)
        local s4 = math.sin(st.seizurePhase * 3.7 + 2.1)
        local worldUp = Vector(0, 0, 1)
        local side = up:Cross(fwd)
        if side:LengthSqr() < 0.001 then side = Vector(0, 1, 0) end
        side:Normalize()

        if IsValid(st.spine) then
            st.spine:AddVelocity((fwd * s1 * 15 + side * s4 * 9 + worldUp * s2 * 6) * sk)
            st.spine:AddAngleVelocity((worldUp * s1 * 26 + fwd * s3 * 12 + side * s4 * 10) * sk)
        end
        if IsValid(st.pelvis) then
            st.pelvis:AddVelocity((fwd * -s1 * 11 + side * -s3 * 7 + worldUp * -s2 * 5) * sk)
            st.pelvis:AddAngleVelocity((worldUp * s2 * 18 + fwd * s3 * 9) * sk)
        end
        if IsValid(st.head) then
            st.head:AddVelocity((fwd * s2 * 13 + side * s1 * 8 + worldUp * s1 * 6) * sk)
            st.head:AddAngleVelocity((worldUp * s2 * 24 + fwd * s1 * 11 + side * s3 * 9) * sk)
        end
        for i = 1, 2 do
            if IsValid(st.upper[i]) then
                st.upper[i]:AddVelocity((side * s3 * 7 + fwd * s4 * 5) * sk)
            end
            if IsValid(st.fore[i]) then
                st.fore[i]:AddVelocity((side * -s4 * 8 + worldUp * s1 * 5) * sk)
                st.fore[i]:AddAngleVelocity((fwd * s2 * 10) * sk)
            end
            if IsValid(st.hands[i]) then
                st.hands[i]:AddVelocity((side * s2 * 10 + fwd * s1 * 8 + worldUp * s4 * 6) * sk)
                st.hands[i]:AddAngleVelocity((worldUp * s3 * 14) * sk)
            end
        end
        for _, f in ipairs(st.feet) do
            if f.foot then
                f.foot:AddVelocity((fwd * s3 * 8 + side * s4 * 5 + Vector(0, 0,
                    math.sin(st.seizurePhase + f.phase) * 14)) * sk)
            end
            if f.calf then
                f.calf:AddVelocity((fwd * -s4 * 6 + side * s1 * 4) * sk)
            end
        end
        if now >= (st.nextSeizureJolt or 0) then
            st.nextSeizureJolt = now + math.Rand(0.05, 0.14)
            local k = 14 * sk
            if IsValid(st.spine) then st.spine:AddVelocity(VectorRand() * k) end
            if IsValid(st.pelvis) then st.pelvis:AddVelocity(VectorRand() * k * 0.7) end
            if IsValid(st.head) then st.head:AddVelocity(VectorRand() * k * 0.8) end
            for i = 1, 2 do
                if IsValid(st.hands[i]) then st.hands[i]:AddVelocity(VectorRand() * k) end
            end
        end
        if not smallFloor then
            PlantFloorBody(st, rag)
            KeepLegsBent(st, rag)
            KeepArmsInFront(st, rag)
        end
        return
    end

    local turnKickBonus = now < (st.turnKickUntil or 0) and 1.3 or 1
    if not st.smallCalm and not st.crawl then
        PressSim(st, up, fwd, now,
            math.max(0.15, strength * (0.35 + 0.65 * violence) * 0.9) * turnKickBonus,
            0.2)
    end

    local pedalIn = profile.bicycle and Smooth((now - st.fallTime) / 0.2) or Smooth((fallT - 0.5) / 0.5)
    if legsGo and fallT < 1 then
        Buck(st, now, strength * (1 - pedalIn))
    end

    local kickDecay = math.Clamp(1 - (now - st.fallTime) / CFG.KICK_DECAY_TIME, 0.16, 1)
    if profile.bicycle then kickDecay = math.max(kickDecay, 0.45) end

    local floorZ
    if not st.air and fallT >= 0.3 then
        local tr = util.TraceLine({
            start = pelvisPos,
            endpos = pelvisPos - Vector(0, 0, 90),
            filter = { rag, ply },
        })
        if tr.Hit then floorZ = tr.HitPos.z end
    end

    if st.crawl and not st.air and bodyDown and fallT >= crawlStart then
        SmallCrawl(st, ply, now, dt, fallT, pelvisPos, up, fwd, grip, floorZ, bloodRate)
    end

    local thrash = strength * (0.2 + 0.8 * violence)
    if st.hedgehog then thrash = 0 end
    local amp = 0
    if legsGo and profile.bicycle then
        amp = math.Clamp((0.9 + 0.3 * violence) * pedalIn * takeover, 0, 1.3) * kickDecay
    elseif legsGo then
        amp = math.Clamp(thrash * pedalIn * profile.kickSize * life * takeover * turnKickBonus, 0, 1.3) * kickDecay
    end

    if legsGo then
        if not st.pedalRandAt or now >= st.pedalRandAt then
            st.pedalRandAt = now + math.Rand(0.8, 2.0)
            st.pedalRateMul = math.Rand(0.72, 1.32)
            st.pedalAmpMul = math.Rand(0.82, 1.22)
            for _, f in ipairs(st.feet or {}) do
                f.phase = math.Rand(0, math.pi * 2)
            end
        end
        amp = math.Clamp(amp * (st.pedalAmpMul or 1), 0, 1.6)
        SetTorsoMass(st, Lerp(math.Clamp(amp * 1.5, 0, 1), 1, CFG.TORSO_MASS_KICK))
        local rate = (profile.bicycle and CFG.BICYCLE_RATE or (CFG.PEDAL_RATE * profile.kickRate))
            * (st.pedalRateMul or 1)
        local rateK = (profile.bicycle and 1 or (0.5 + 0.5 * violence))
            * (0.35 + 0.65 * kickDecay) * bloodRate
        st.phase = (st.phase or 0) + math.min(dt * rate * rateK * math.pi * 2, math.pi * 0.5)

        if profile.bicycle and now >= (st.nextJolt or 0) then
            st.nextJolt = now + math.Rand(0.12, 0.3)
            local k = 25 + 30 * violence
            st.spine:AddVelocity(VectorRand() * k)
            st.pelvis:AddVelocity(VectorRand() * k * 0.6)
            for i = 1, 2 do st.hands[i]:AddVelocity(VectorRand() * k) end
        end

        local chest = LerpVector(0.7, pelvisPos, st.spine:GetPos())

        if profile.swim then
            for i = 1, 2 do SwimArm(st, i, st.phase, math.Clamp(amp, 0, 1), up, fwd) end
        end

        if fallT >= 0.3 then
            for _, f in ipairs(st.feet) do
                Cycle(f, st.phase, amp, curl, pelvisPos, up, fwd, chest,
                    profile.swim, profile.bicycle, floorZ, st.pedalDown)
            end
        end
    else
        SetTorsoMass(st, 1)
    end

    if st.swimPosture then
        SetTorsoMass(st, 1.15)

        local worldUp = Vector(0, 0, 1)
        local _, _, rawFwd = RawFrame(st, rag)
        if rawFwd.z > -0.35 and IsValid(st.spine) then
            local axis = rawFwd:Cross(worldUp)
            if axis:LengthSqr() > 0.001 then
                axis:Normalize()
                local k = dt / 0.05
                st.spine:AddAngleVelocity(-axis * 24 * k)
                if IsValid(st.pelvis) then
                    st.pelvis:AddAngleVelocity(-axis * 13 * k)
                end
            end
        end

        if now >= (st.swimLegNext or 0) then
            st.swimLegNext = now + math.Rand(0.5, 1.3)
            st.swimLegTuck = (math.random() < 0.5)
                and math.Rand(0.8, 1.0) or math.Rand(0.1, 0.35)
        end
        st.swimLegCur = Lerp(Blend(0.10), st.swimLegCur or 0.5, st.swimLegTuck or 0.5)
        st.swimPhase = (st.swimPhase or 0) + dt * 1.0 * math.pi * 2
        local chest = LerpVector(0.7, pelvisPos, st.spine:GetPos())
        for _, f in ipairs(st.feet) do
            Cycle(f, st.swimPhase, st.swimLegCur, 0, pelvisPos, up, fwd, chest,
                false, false, floorZ, false)
        end

        local clutch = st.swimClutch or 1
        local free = 3 - clutch
        local hand, fore = st.hands[free], st.fore[free]
        local floorZ2 = floorZ or (pelvisPos.z - 25)
        local side = up:Cross(fwd)
        if side:LengthSqr() < 0.001 then side = Vector(0, 1, 0) end
        side:Normalize()

        st.swimTorso = (st.swimTorso or 0) + dt * (2.0 + 1.0 * math.sin(now * 1.1))
        local trock = math.sin(st.swimTorso)
        local trock2 = math.sin(st.swimTorso * 1.7 + 0.6)
        if IsValid(st.spine) then
            st.spine:AddVelocity(side * trock * 9 + fwd * trock2 * 5)
            st.spine:AddAngleVelocity(up * trock * 15 + side * trock2 * 8)
        end
        if IsValid(st.pelvis) then
            st.pelvis:AddVelocity(side * -trock * 5)
            st.pelvis:AddAngleVelocity(up * trock2 * 6)
        end
        if IsValid(st.head) then
            st.head:AddVelocity(side * trock2 * 7 + up * trock * 4)
            st.head:AddAngleVelocity(up * trock * 11 + fwd * trock2 * 6)
        end

        st.swimRub = (st.swimRub or 0) + dt * (2.2 + 1.4 * math.sin(now * 0.9))
        local reach = fwd * (9 + 7 * math.sin(st.swimRub))
            + side * (11 * math.sin(st.swimRub * 0.63))
        local target = pelvisPos + reach
        target.z = floorZ2 + 2
        if IsValid(hand) then
            if IsValid(fore) then
                Pull(fore, LerpVector(0.45, hand:GetPos(), target), 0.5, 14, 360)
            end
            Pull(hand, target, 0.6, 18, 400)
        end

        if now >= (st.nextSwimJolt or 0) then
            st.nextSwimJolt = now + math.Rand(0.4, 0.9)
            if IsValid(st.spine) then st.spine:AddVelocity(VectorRand() * 9) end
            if IsValid(st.pelvis) then st.pelvis:AddVelocity(VectorRand() * 6) end
        end
    end

    if st.backPosture then
        local worldUp = Vector(0, 0, 1)
        local _, _, rawFwd = RawFrame(st, rag)
        if rawFwd.z < 0.45 and IsValid(st.spine) then
            local axis = rawFwd:Cross(worldUp)
            if axis:LengthSqr() > 0.001 then
                axis:Normalize()
                st.spine:AddAngleVelocity(axis * 16 * (CFG.TICK / 0.05))
                if IsValid(st.pelvis) then
                    st.pelvis:AddAngleVelocity(axis * 9 * (CFG.TICK / 0.05))
                end
            end
        end
        if now >= (st.nextBackRoll or 0) then
            st.nextBackRoll = now + math.Rand(1.4, 2.8)
            st.backRollSign = -(st.backRollSign or 1)
            st.backRollUntil = now + 0.5
        end
        if now < (st.backRollUntil or 0) and IsValid(st.spine) then
            local sign = st.backRollSign or 1
            local k = CFG.TICK / 0.05
            st.spine:AddAngleVelocity(up * 20 * sign * k)
            if IsValid(st.pelvis) then
                st.pelvis:AddAngleVelocity(up * 12 * sign * k)
            end
        end
    elseif st.archPosture then
        if IsValid(st.head) then
            st.head:AddVelocity(-fwd * 8 * (CFG.TICK / 0.05))
        end
        if IsValid(st.pelvis) then
            st.pelvis:AddVelocity(fwd * 4 * (CFG.TICK / 0.05))
        end
    end

    if st.smallCalm and not (st.crawl and st.crawlTurnStart)
        and not st.balanceBroken and fallT < 1 then
        local k = 1 - fallT
        local tipK = Smooth((fallT - 0.2) / 0.55)
        local lean = st.fallLean or fwd
        st.panicPhase = (st.panicPhase or 0) + math.min(dt * 1.6, 0.25)
        local chest2 = LerpVector(0.7, pelvisPos, st.spine:GetPos())
        local amp = 0.12 + 0.2 * fallT
        for _, f in ipairs(st.feet) do
            Cycle(f, st.panicPhase, amp, 0, pelvisPos, up, fwd, chest2, false, false, floorZ)
        end
        if tipK > 0 and IsValid(st.spine) then
            st.spine:AddVelocity(lean * 22 * tipK * k * dt)
            if IsValid(st.head) then st.head:AddVelocity(lean * 14 * tipK * k * dt) end
        end
    end

    if st.smallPanic and not st.smallCalm and fallT < 1 and not st.hedgehog then
        local k = 1 - fallT
        local tipK = Smooth((fallT - 0.2) / 0.55)
        local lean = st.fallLean or fwd

        st.panicPhase = (st.panicPhase or 0) + math.min(dt * 5.2, 0.5)
        local chest2 = LerpVector(0.7, pelvisPos, st.spine:GetPos())
        local amp = 0.22 + 0.38 * fallT
        for _, f in ipairs(st.feet) do
            Cycle(f, st.panicPhase, amp, 0, pelvisPos, up, fwd, chest2, false, false, floorZ)
        end

        if tipK > 0 and IsValid(st.spine) then
            st.spine:AddVelocity(lean * 30 * tipK * k * dt)
            if IsValid(st.head) then st.head:AddVelocity(lean * 22 * tipK * k * dt) end
        end

        local side = up:Cross(fwd)
        if IsValid(st.spine) then
            st.spine:AddVelocity(side * math.sin((now - st.fallTime) * 3.4) * 12 * k * dt)
        end

        local clutch = st.panicClutch or 1
        for i = 1, 2 do
            if i ~= clutch then
                SwimArm(st, i, st.panicPhase * 0.85, 0.6 * k, up, fwd)
            end
        end
    end

    local gentleStart = st.downedSmall and 0.3 or 1
    if st.gentle and not st.hedgehog and not st.air and fallT >= gentleStart then
        if not st.gentleStarted then
            st.gentleStarted = true
            st.nextRoll = now + math.Rand(1.5, 3.0)
        end
    end
    if st.smallPedal and not st.pedalStopped and not st.hedgehog and not st.air and bodyDown
        and fallT >= gentleStart then
        if now >= (st.smallJoltNext or 0) then
            st.smallJoltNext = now + math.Rand(0.45, 1.4)
            if IsValid(st.spine) then st.spine:AddVelocity(VectorRand() * 9) end
            if IsValid(st.pelvis) then st.pelvis:AddVelocity(VectorRand() * 6) end
            if IsValid(st.head) then st.head:AddVelocity(VectorRand() * 7) end
        end
        if not st.smallPedalInit then
            st.smallPedalInit = true
            st.smallPedalNext = now + math.Rand(0.8, 1.8)
        end
        if not st.smallPedalOn and now >= (st.smallPedalNext or 0) then
            st.smallPedalOn = true
            st.smallPedalUntil = now + math.Rand(CFG.SLOW_PEDAL_BURST_MIN, CFG.SLOW_PEDAL_BURST_MAX)
        end
        if st.smallPedalOn then
            if now >= (st.smallPedalUntil or 0) then
                st.smallPedalOn = false
                st.smallPedalNext = now + math.Rand(CFG.SLOW_PEDAL_PAUSE_MIN, CFG.SLOW_PEDAL_PAUSE_MAX)
            else
                st.smallPedalPhase = (st.smallPedalPhase or 0)
                    + math.min(dt * CFG.SLOW_PEDAL_RATE * bloodRate * math.pi * 2, math.pi * 0.5)
                local chest = LerpVector(0.7, pelvisPos, st.spine:GetPos())
                local slowAmp = CFG.SLOW_PEDAL_AMP * kickDecay
                for _, f in ipairs(st.feet) do
                    SmallKick(f, st.smallPedalPhase, slowAmp, pelvisPos, up, fwd, floorZ)
                end
            end
        end
    end

    if curl > 0 and st.feet[1].thigh and st.feet[2].thigh then
        local kneeMid = (st.feet[1].thigh:GetPos() + st.feet[2].thigh:GetPos()) * 0.5
        local pullBlend = st.hedgehog and 0.4 or 0.25
        Pull(st.head, kneeMid, pullBlend * curl, CFG.CURL_GAIN * (st.hedgehog and 0.6 or 0.4), st.hedgehog and 160 or 120)
    end

    if profile.rollEvery and not smallFloor then
        if now >= (st.nextRoll or 0) and not st.hedgehog then
            st.nextRoll = now + math.Rand(profile.rollEvery * 0.7, profile.rollEvery * 1.3)
            st.rollSign = -(st.rollSign or 1)
            RollOver(st, up, fwd, violence, st.rollSign)
        end
    elseif not smallFloor and not st.smallCalm and not st.crawl and not st.smallPedal
        and not st.backPosture and not st.archPosture and not st.clutchPosture
        and (violence > 0.5 or (st.gentle and fallT >= gentleStart))
        and not st.hedgehog and now >= (st.nextRoll or 0) then
        if st.gentle then
            st.nextRoll = now + math.Rand(4.0, 6.5)
        else
            st.nextRoll = now + math.Rand(2.5, 4.5) / (profile.rollRate * (0.5 + violence))
        end
        st.rollSign = -(st.rollSign or 1)
        RollOver(st, up, fwd, math.max(violence, 0.3) * 0.5, st.rollSign)
    end

    if st.flailPosture then
        FlailTick(ply, st, now, dt, pelvisPos, up, fwd)
    elseif st.pedalStopped then
        SpasmTick(ply, st, now, dt, pelvisPos, up, fwd, 1.45)
    end

    if not smallFloor then PlantFloorBody(st, rag) end
    if not smallFloor then KeepLegsBent(st, rag, floorZ) end

    if not smallFloor then KeepArmsInFront(st, rag, floorZ) end
end

local function RemoveNeckArtery(org, ply)
    local removed = false
    for i = #org.arterialwounds, 1, -1 do
        local w = org.arterialwounds[i]
        if w[7] == "arteria" or w[4] == CFG.NECK_BONE then
            table.remove(org.arterialwounds, i)
            removed = true
        end
    end
    if removed then
        org.arteria = 0
        if IsValid(ply) then ply:SetNetVar("arterialwounds", org.arterialwounds) end
    end
    return removed
end

local function ReduceNeckBleeding(ply, org)
    if not (org and org.wounds) then return end
    local kept = 0
    for i = #org.wounds, 1, -1 do
        local w = org.wounds[i]
        if w and w[4] == CFG.NECK_BONE then
            if kept >= 2 then
                table.remove(org.wounds, i)
            else
                w[1] = math.min((tonumber(w[1]) or 0) * 0.10, 1.0)
                kept = kept + 1
            end
        end
    end
    if IsValid(ply) then
        ply:SetNetVar("wounds", org.wounds)
        local rag = ply.FakeRagdoll or ply.RagdollDeath or ply:GetNWEntity("RagdollDeath")
        if IsValid(rag) then rag:SetNetVar("wounds", org.wounds) end
    end
end

local function DoubleNeckBleed(ply, org)
    if not (org and org.wounds) then return end
    local changed = false
    for _, w in ipairs(org.wounds) do
        if w and w[4] == CFG.NECK_BONE then
            local old = tonumber(w[1]) or 0
            local new = math.min(old * 2, 120)
            if new > old then
                w[1] = new
                changed = true
            end
        end
    end
    if changed and IsValid(ply) then
        ply:SetNetVar("wounds", org.wounds)
        local rag = ply.FakeRagdoll or ply.RagdollDeath or ply:GetNWEntity("RagdollDeath")
        if IsValid(rag) then rag:SetNetVar("wounds", org.wounds) end
    end
end

local function SuicideRoll(ply, hit, org)
    local stamp = (hit and hit.time) or math.floor(CurTime())
    if ply.ZC_SuicideRollAt == stamp then return ply.ZC_SuicideRollOK == true end
    ply.ZC_SuicideRollAt = stamp

    if IsValid(ply) then
        ply.msgs = ply.msgs or {}
        ply.msgs["arteria"] = nil
    end

    local profile = GetProfile(hit and hit.class, false, hit and hit.snap)
    local smallCut = profile and profile.name == "small"
    local ok
    if not smallCut then
        ok = true
    else
        local cls = string.lower(tostring(hit and hit.class or ""))
        if string.find(cls, "pocketknife", 1, true)
            or string.find(cls, "pocket_knife", 1, true) then
            ok = math.random(100) <= 70
        else
            ok = math.random(4) == 1
        end
    end
    ply.ZC_SuicideRollOK = ok

    if not ok then
        RemoveNeckArtery(org, ply)
        ReduceNeckBleeding(ply, org)
        DoubleNeckBleed(ply, org)
        PickThought(ply, THOUGHTS.suicideFail)
        if IsHammerClass(HitClass(ply, hit)) then AdrenalineBoost(ply, 2) end
        ply.ZC_NeckRetry = CurTime() + 0.35
        ply.ZC_NeckRetryUntil = CurTime() + 12
        ply.ZC_NeckRetryLatch = nil
    else
        ply.ZC_NeckRetry = nil
        ply.ZC_NeckRetryUntil = nil
        ply.ZC_NeckRetryLatch = nil
    end
    return ok
end

local function ArteryRoll(ply)
    if not IsValid(ply) or not ply:Alive() or not ply.organism then return end
    if ply.ZC_NeckArteryRoll and CurTime() < ply.ZC_NeckArteryRoll then return end
    ply.ZC_NeckArteryRoll = CurTime() + 0.5

    local org = ply.organism
    local hit = ply.ZC_LastHit
    local suicide = (hit and hit.suicide) or (ply.suiciding and true or false)
    if not CanSliceNeck(ply, hit, hit and hit.class, hit and hit.bullet) then
        return
    end
    local has = ArteryCut(org)

    if suicide then
        SuicideRoll(ply, hit, org)
        return
    end

    local suc = math.random(CFG.ARTERY_CHANCE) == 1

    if has and not suc then
        RemoveNeckArtery(org, ply)
        DoubleNeckBleed(ply, org)
    elseif not has and suc then
        local list = hg and hg.organism and hg.organism.input_list
        if list and list.arteria then
            local ent = Ent(ply)
            local bone = ent:LookupBone(CFG.NECK_BONE)
            local ang = (bone and ent:GetBoneMatrix(bone) and ent:GetBoneMatrix(bone):GetAngles()) or ent:GetAngles()
            local _, a = LocalToWorld(Vector(0, 0, 0), Angle(0, -60, 0), Vector(0, 0, 0), ang)
            local dmg = DamageInfo()
            dmg:SetDamageType(DMG_SLASH)
            dmg:SetDamage(25)
            dmg:SetAttacker(ply)
            dmg:SetInflictor(ent)
            dmg:SetDamagePosition(NeckPos(ent))
            pcall(list.arteria, org, 0, 5, dmg, nil, -a:Forward())
            ply:SetNetVar("arterialwounds", org.arterialwounds)
        end
    end
end

local function CreateNeckArtery(ply, org)
    if not IsValid(ply) or not org or type(org.arterialwounds) ~= "table" then
        return false
    end
    if ArteryCut(org) then return true end

    local ent = Ent(ply)
    local list = hg and hg.organism and hg.organism.input_list
    if list and list.arteria then
        local bone = ent.LookupBone and ent:LookupBone(CFG.NECK_BONE)
        local ang = (bone and ent:GetBoneMatrix(bone)
            and ent:GetBoneMatrix(bone):GetAngles()) or ent:GetAngles()
        local _, a = LocalToWorld(Vector(0, 0, 0), Angle(0, -60, 0),
            Vector(0, 0, 0), ang)
        local dmg = DamageInfo()
        dmg:SetDamageType(DMG_SLASH)
        dmg:SetDamage(25)
        dmg:SetAttacker(ply)
        dmg:SetInflictor(ent)
        dmg:SetDamagePosition(NeckPos(ent))
        pcall(list.arteria, org, 0, 5, dmg, nil, -a:Forward())
    end

    if not ArteryCut(org) then
        local bone = ent.LookupBone and ent:LookupBone(CFG.NECK_BONE)
        local mat = bone and ent:GetBoneMatrix(bone)
        local dir = mat and -mat:GetAngles():Forward() or Vector(0, 0, 1)
        table.insert(org.arterialwounds, {
            9, Vector(0, 0, 0), Angle(0, 0, 0), CFG.NECK_BONE,
            CurTime(), dir, "arteria",
        })
        org.arteria = 1
    end

    if ply.SetNetVar then
        ply:SetNetVar("arterialwounds", org.arterialwounds)
    end
    return ArteryCut(org) ~= nil
end

function ZC_NeckSlash(ply, weaponClass, bullet, sevOverride)
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() or ply.ZC_Neck then return false end

    local org = ply.organism
    if not org or not org.arterialwounds then
        return false
    end

    local now = CurTime()

    local hit = ply.ZC_LastHit
    if hit and now - (hit.time or 0) <= CFG.HIT_WINDOW then
        weaponClass = weaponClass or hit.class
        bullet = (bullet == nil) and hit.bullet or bullet
    elseif not weaponClass and hit and now - (hit.time or 0) <= 10 then
        weaponClass = hit.class
    end
    local suicide = (hit and hit.suicide) or IsSuicideCut(ply, hit)
        or (ply.suiciding and true or false)
    local class = weaponClass or HitClass(ply, hit)
    local hammer = IsHammerClass(class)

    if suicide and not SuicideRoll(ply, hit, org) then return false end

    if not bullet and not sevOverride and not CanSliceNeck(ply, hit, weaponClass, bullet) then
        return false
    end

    local snap = hit and hit.snap
    local profile, sev = GetProfile(weaponClass, bullet, snap, sevOverride)

    if not ArteryCut(org) then
        CreateNeckArtery(ply, org)
    end

    local classLower = string.lower(tostring(weaponClass or ""))
    local pocketArtery = profile.name == "small" and ArteryCut(org)
        and (classLower == "weapon_pocketknife"
            or string.find(classLower, "pocketknife", 1, true) ~= nil)
    local pocketStand = pocketArtery and
        math.Rand(CFG.POCKET_ARTERY_MIN, CFG.POCKET_ARTERY_MAX) or nil

    ply.ZC_NeckRetry = nil
    ply.ZC_NeckRetryUntil = nil
    ply.ZC_NeckRetryLatch = nil

    local largeStand = (not bullet and profile.name == "large")
        and CFG.LARGE_STAND_DELAY or nil

    ply.ZC_Neck = {
        start = now,
        sev = sev or 0.5,
        profile = profile,
        dropped = false,
        dropDelay = (math.random() < CFG.KEEP_WEAPON_CHANCE) and nil or math.Rand(CFG.DROP_MIN, CFG.DROP_MAX),
        pocketArtery = pocketArtery and true or false,
        graceUntil = pocketStand and (now + pocketStand) or nil,
        stumbleWanted = pocketStand or largeStand
            or ((bullet or profile.instantFallChance >= 1) and 0
                or (math.random() < (profile.instantFallChance or 0) and 0
                    or math.Rand(profile.stumbleMin, profile.stumbleMax))),
        nextThought = now + math.Rand(1.5, 2.5),
        out = org.otrub and true or false,
        suicide = suicide and true or false,
        hammer = hammer and true or false,
        pain = profile.painBurst,
        press = {},
        fallen = false,
        wasDowned = IsValid(ply.FakeRagdoll),
        letGoAt = (IsValid(ply.FakeRagdoll) and IsValid(ply.FakeRagdoll.ConsLH))
            and (now + math.Rand(CFG.LET_GO_MIN, CFG.LET_GO_MAX)) or nil,
        smallPanic = (profile.name == "small" and not bullet),
        music = #VICTIM_MUSIC > 0 and VICTIM_MUSIC[math.random(#VICTIM_MUSIC)] or CFG.MUSIC_FILE,
    }
    local st = ply.ZC_Neck
    st.smallCalm = (profile.name == "small" and not st.wasDowned) or false
    ply.ZC_NoLaunch = (profile.name == "small") or nil

    if st.suicide and st.hammer then AdrenalineBoost(ply, 2) end

    if ArteryCut(org) and (profile.woundMult ~= 1 or profile.sprayMult ~= 1) then
        for _, w in ipairs(org.arterialwounds) do
            if w[7] == "arteria" then
                w[1] = w[1] * profile.woundMult
                w[6] = w[6] * profile.sprayMult
            end
        end
    end
    ply:SetNetVar("arterialwounds", org.arterialwounds)

    if type(org.avgpain) == "number" then
        org.avgpain = math.max(org.avgpain, profile.painBurst * CFG.PAIN_CAP)
    end

    NeckFountain(ply, st, st.sev, bullet == true)
    PlaySlashSound(ply, st.out)
    if st.suicide then
        st.suicideCutSaid = true
        PickThought(ply, THOUGHTS.suicideCut)
        st.thoughtStage = "suicideStand"
        st.lastStageThought = now
        st.nextThought = now + math.Rand(CFG.THOUGHT_MIN or 2.0, CFG.THOUGHT_MAX or 5.0)
    else
        Think(ply, "slash", profile)
        st.thoughtStage = (bullet == true and "air")
            or (profile.name == "small" and "balance" or "stumble")
        st.lastStageThought = now
    end
    SendState(ply, true, org.blood, org.pulse or 70, st.out, st.sev)
    timer.Simple(CFG.MUSIC_DELAY, function()
        if IsValid(ply) and ply.ZC_Neck == st and not st.out and not st.musicSent then
            st.musicSent = true
            st.musicOn = true
            SendMusic(ply, true, st.music)
        end
    end)

    st.isBullet = bullet == true
    if (st.stumbleWanted or 0) > 0 and ply:OnGround() and not IsValid(ply.FakeRagdoll) then
        st.standUntil = now + st.stumbleWanted
    else
        st.stumbleWanted = 0
        DoFall(ply, st.isBullet, sev or 0.5)
    end

    timer.Create("ZC_Neck_" .. ply:EntIndex(), CFG.TICK, 0, function() Tick(ply) end)
    return true
end

local function VictimOf(ent)
    if not IsValid(ent) then return end
    if ent:IsPlayer() then return ent end
    if ent:IsRagdoll() then
        local p = ent.ply
        if not IsValid(p) then p = ent:GetNWEntity("ply") end
        if IsValid(p) and p:IsPlayer() then return p end
    end
end

local function RecordHit(victim, dmg, headGroup)
    local inflictor, attacker = dmg:GetInflictor(), dmg:GetAttacker()
    local wep
    if IsValid(inflictor) and inflictor:IsWeapon() then
        wep = inflictor
    elseif IsValid(attacker) and attacker:IsPlayer() then
        wep = attacker:GetActiveWeapon()
    end
    local snap
    if not wep and IsValid(victim) and victim:IsPlayer() then
        wep = victim.GetActiveWeapon and victim:GetActiveWeapon() or nil
        if IsValid(wep) and wep.IsWeapon and wep:IsWeapon() then
            snap = Snapshot(wep)
        end
    end
    if not snap then snap = Snapshot(wep) end

    local bullet = dmg:IsBulletDamage() or bit.band(dmg:GetDamageType(), bit.bor(DMG_BULLET, DMG_BUCKSHOT)) ~= 0
    local suicide = (IsValid(victim) and victim.suiciding and true)
        or (IsValid(attacker) and attacker == victim)
        or false

    local old = victim.ZC_LastHit
    if not suicide and old and old.suicide
        and CurTime() - (old.time or 0) < CFG.HIT_WINDOW
        and not (IsValid(attacker) and attacker:IsPlayer()) then
        suicide = true
    end
    if not snap and old and CurTime() - old.time < 3 then return end

    local melee = snap and snap.melee and not bullet
    local neck = false
    if melee then
        if headGroup then
            neck = true
        elseif dmg.GetDamagePosition then
            local pos = dmg:GetDamagePosition()
            if pos then
                neck = pos:DistToSqr(NeckPos(Ent(victim))) < (CFG.NECK_HIT_DIST * CFG.NECK_HIT_DIST)
            end
        end
    end

    victim.ZC_LastHit = {
        snap = snap,
        class = snap and snap.class or (IsValid(wep) and wep:GetClass() or nil),
        bullet = bullet and true or false,
        suicide = suicide and true or false,
        melee = melee and true or false,
        time = CurTime(),
        amount = dmg:GetDamage(),
    }

    if melee and neck then
        timer.Simple(0, function() ArteryRoll(victim) end)
    end
end

hook.Add("EntityTakeDamage", "ZC_NeckRecordHit", function(target, dmg)
    local victim = VictimOf(target)
    if not victim or not victim:IsPlayer() or dmg:GetDamage() <= 0 then return end
    RecordHit(victim, dmg)
end)

hook.Add("HomigradDamage", "ZC_NeckRecordHit2", function(ply, dmgInfo, hitgroup, ent, harm)
    if IsValid(ply) and ply:IsPlayer() and dmgInfo and dmgInfo.GetInflictor then
        local neckGroup = (hitgroup == HITGROUP_HEAD) or nil
        RecordHit(ply, dmgInfo, neckGroup)
    end
end)

hook.Add("Ragdoll_Create", "ZC_NeckNoLaunch", function(ply, rag)
    if IsValid(ply) and ply.ZC_NoLaunch then StopLaunch(ply, rag) end
end)

hook.Add("Ragdoll_Create", "ZC_NeckDeathTense", function(ply, rag)
    if not IsValid(ply) or not ply.ZC_NeckTense then return end
    ply.ZC_NeckTense = nil
    TenseRagdoll(rag, 1.0)
end)

hook.Add("DoPlayerDeath", "ZC_NeckTenseDeath", function(ply)
    if IsValid(ply) and ply.ZC_Neck then ply.ZC_NeckTense = true end
end)

hook.Add("DoPlayerDeath", "ZC_NeckNoLaunchDeath", function(ply)
    if not IsValid(ply) or not ply.ZC_NoLaunch then return end
    local v = ply:GetVelocity()
    ply:SetVelocity(Vector(0, 0, math.min(v.z, 0)))
    timer.Simple(0, function()
        if IsValid(ply) then
            StopLaunch(ply, ply.FakeRagdoll or ply.RagdollDeath or ply:GetNWEntity("RagdollDeath"))
        end
    end)
end)

hook.Add("Should Fake Up", "ZC_NeckNoGetUp", function(ply)
    if CFG.LOCK_GET_UP and ply.ZC_Neck then return false end
end)

local function ControlLost(ply)
    local st = ply.ZC_Neck
    if not st or not st.fallen then return false end
    if SmallFloorControl(ply, st) then return false end
    return true
end

hook.Add("CanControlFake", "ZC_NeckNoControl", function(ply, rag)
    if ControlLost(ply) then return false end
end)

hook.Add("StartCommand", "ZC_NeckNoInput", function(ply, cmd)
    local attackDown = cmd:KeyDown(IN_ATTACK)
    if not attackDown then ply.ZC_NeckRetryLatch = nil end
    if not ply.ZC_Neck and ply:Alive() and attackDown
        and not ply.ZC_NeckRetryLatch and ply.ZC_NeckRetry
        and CurTime() >= ply.ZC_NeckRetry
        and CurTime() <= (ply.ZC_NeckRetryUntil or 0) then
        local retryWep = ply:GetActiveWeapon()
        if IsValid(retryWep) and WeaponCanSuicide(retryWep) then
            ply.ZC_NeckRetryLatch = true
            ply.ZC_NeckRetry = nil
            ply.suiciding = true
            ply.startsuicide = CurTime()
            retryWep.SuicideStart = nil
            retryWep.cutthroat = nil
            net.Start("ZC_NeckRetryAnim")
            net.Send(ply)
        end
    end

    if SERVER and ply.suiciding and cmd:KeyDown(IN_ATTACK) then
        local wep = ply:GetActiveWeapon()
        if WeaponCanSuicide(wep) then
            ply.msgs = ply.msgs or {}
            ply.msgs["arteria"] = true
        end
    elseif SERVER and ply.msgs and ply.msgs["arteria"] == true then
        ply.msgs["arteria"] = nil
    end
    if ControlLost(ply) then
        cmd:ClearMovement()
        cmd:ClearButtons()
    end
end)

hook.Add("PlayerCanHearPlayersVoice", "ZC_NeckVoice", function(listener, talker)
    local st = IsValid(talker) and talker.ZC_Neck
    if st and CFG.DISABLE_VOICE then
        st.talkedAt = CurTime()
        return false, false
    end
end)

hook.Add("PlayerSwitchWeapon", "ZC_NeckBlock", function(ply)
    local st = ply.ZC_Neck
    if st and st.fallen then return true end
end)
hook.Add("PlayerCanPickupWeapon", "ZC_NeckBlock", function(ply)
    local st = ply.ZC_Neck
    if st and st.fallen then return false end
end)

local function Clear(ply)
    if not IsValid(ply) then return end
    local st = ply.ZC_Neck
    if st and st.suicide and st.hammer and st.fallen and ply:Alive() then
        AdrenalineBoost(ply, 2)
    end
    ClearPanic(ply, st)
    RestoreMass(st)
    StopSlashSound(ply, st)
    if not ply:Alive() then
        SendMusicStopNow(ply)
        ply.ZC_NeckMute = CurTime() + 2
        local ent = Ent(ply)
        if IsValid(ent) then ent.ZC_NeckMute = CurTime() + 2 end
    end
    ClearClient(ply)
    if ply:Alive() then
        ply.ZC_NoLaunch = nil
        ResetStandingArm(ply)
    elseif st then
        ply.ZC_NeckTense = true
    end
    ply:SetNWBool("ZC_NeckDown", false)
    ply.ZC_NeckRetry = nil
    ply.ZC_NeckRetryUntil = nil
    ply.ZC_NeckRetryLatch = nil
    ply.ZC_Neck = nil
    timer.Remove("ZC_Neck_" .. ply:EntIndex())
end
hook.Add("PlayerSpawn", "ZC_NeckReset", Clear)
hook.Add("PostPlayerDeath", "ZC_NeckReset", Clear)
hook.Add("PlayerDeath", "ZC_NeckReset", Clear)
hook.Add("PlayerSilentDeath", "ZC_NeckReset", Clear)
hook.Add("Player_Death", "ZC_NeckReset", Clear)
hook.Add("Player Spawn", "ZC_NeckReset", Clear)

hook.Add("PlayerSpawn", "ZC_NeckNoLaunchReset", function(ply)
    if IsValid(ply) then ply.ZC_NoLaunch = nil end
end)

local function StopNeckMusic(ply)
    if IsValid(ply) then SendMusicStopNow(ply) end
end
hook.Add("PostPlayerDeath", "ZC_NeckMusicStop", StopNeckMusic)
hook.Add("PlayerDeath", "ZC_NeckMusicStop", StopNeckMusic)
hook.Add("PlayerSilentDeath", "ZC_NeckMusicStop", StopNeckMusic)
hook.Add("Player_Death", "ZC_NeckMusicStop", StopNeckMusic)

timer.Create("ZC_NeckDeadWatch", 0.5, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        local st = ply.ZC_Neck
        if st then
            if not ply:Alive() then
                Clear(ply)
            elseif not (ply.organism and ArteryCut(ply.organism)) then
                Clear(ply)
            end
        end
    end
end)

if CFG.AUTO_TRIGGER then
    timer.Create("ZC_NeckWatch", 0.1, 0, function()
        for _, ply in ipairs(player.GetAll()) do
            if ply:Alive() and not ply.ZC_Neck and ply.organism and ArteryCut(ply.organism) then
                local hit = ply.ZC_LastHit
                if CanSliceNeck(ply, hit, hit and hit.class, hit and hit.bullet) then
                    ZC_NeckSlash(ply)
                end
            end
        end
    end)
end

timer.Create("ZC_NeckHesitate", 0.1, 0, function()
    local now = CurTime()
    for _, ply in ipairs(player.GetAll()) do
        local atThroat = false
        if ply:Alive() and not ply.ZC_Neck and ply.suiciding then
            local wep = ply:GetActiveWeapon()
            local melee = IsValid(wep) and (wep.ismelee or wep.ismelee2
                or wep.DamagePrimary ~= nil)
            atThroat = (melee and WeaponCanSuicide(wep)) and true or false
            if atThroat and now >= (ply.ZC_NextHesitate or 0) then
                ply.ZC_NextHesitate = now + math.Rand(4, 7)
                PickThought(ply, THOUGHTS.hesitate)
            end
        end
    end
end)

local function ResolveTestPly(ply)
    if IsValid(ply) then return ply end
    if IsListenServerHost then
        local ok, host = pcall(IsListenServerHost)
        if ok and IsValid(host) then return host end
    end
    return player.GetAll()[1]
end

local function RunNeckTest(ply, args)
    local caller = ply
    ply = ResolveTestPly(ply)
    if IsValid(caller) and not IsServerOwner(caller) then
        return
    end
    if not IsValid(ply) then
        return
    end
    local a = (args and args[1]) or nil
    local words = { small = 0.12, medium = 0.5, normal = 0.5, large = 0.9 }
    local sev = words[a] or tonumber(a)
    ZC_NeckSlash(ply, (not sev) and a or nil, (a == "bullet") or nil, sev)
end

local function RunNeckSuicide(ply)
    local caller = ply
    ply = ResolveTestPly(ply)
    if IsValid(caller) and not IsServerOwner(caller) then
        return
    end
    if not IsValid(ply) then return end
    ply.ZC_LastHit = {
        snap = Snapshot(ply:GetActiveWeapon()),
        class = "weapon_melee",
        bullet = false, suicide = true, melee = true,
        time = CurTime(), amount = 50,
    }
    ZC_NeckSlash(ply, nil, false, 0.5)
end

local function RunNeckReset(ply)
    local caller = ply
    ply = ResolveTestPly(ply)
    if IsValid(caller) and not IsServerOwner(caller) then
        return
    end
    if not IsValid(ply) then return end
    Clear(ply)
end

concommand.Add("neckslash_test", function(ply, cmd, args) RunNeckTest(ply, args) end)
concommand.Add("neckslash_suicide", function(ply) RunNeckSuicide(ply) end)
concommand.Add("neckslash_reset", function(ply) RunNeckReset(ply) end)

net.Receive("ZC_NeckTest", function(_, ply)
    local which = net.ReadString()
    local args = net.ReadTable()
    if which == "test" then
        RunNeckTest(ply, args)
    elseif which == "suicide" then
        RunNeckSuicide(ply)
    elseif which == "reset" then
        RunNeckReset(ply)
    end
end)

hook.Add("Org Clear", "ZC_NeckOrgClear", function(org)
    if type(org) ~= "table" or not IsValid(org.owner) then return end
    local ply = org.owner
    if not ply:IsPlayer() and hg and hg.RagdollOwner then
        local owner = hg.RagdollOwner(ply)
        if IsValid(owner) then ply = owner end
    end
    if IsValid(ply) and ply:IsPlayer() then
        Clear(ply)
        ply.ZC_LastThought = nil
    end
end)
