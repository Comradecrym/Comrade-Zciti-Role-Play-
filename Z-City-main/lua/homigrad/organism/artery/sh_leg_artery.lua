local NET_HEART = "ZC_LegArteryHeart"
local NET_PANIC = "ZC_LegArteryPanic"
local NET_STOP  = "ZC_LegArteryStop"
local NET_GRACE = "ZC_LegArteryGrace"

local SOUND_ROOT = "legartery/leg_slash"

local LEG_ORDER = { "lleg", "rleg" }

local LEG = {
    lleg = {
        key       = "lleg",
        artery    = "llegartery",
        amputated = "llegamputated",
        thigh     = "ValveBiped.Bip01_L_Thigh",
        calf      = "ValveBiped.Bip01_L_Calf",
        foot      = "ValveBiped.Bip01_L_Foot",
        phys      = 11,
        calfPhys  = 12,
        side      = -1,
        label     = "left",
        hitgroup  = HITGROUP_LEFTLEG,
    },
    rleg = {
        key       = "rleg",
        artery    = "rlegartery",
        amputated = "rlegamputated",
        thigh     = "ValveBiped.Bip01_R_Thigh",
        calf      = "ValveBiped.Bip01_R_Calf",
        foot      = "ValveBiped.Bip01_R_Foot",
        phys      = 8,
        calfPhys  = 9,
        side      = 1,
        label     = "right",
        hitgroup  = HITGROUP_RIGHTLEG,
    },
}

local SIDE_NUM = { lleg = 1, rleg = 2 }

local LIMB_ARTERY_BLEED_CAP = 3.5

local function Clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local function IsVectorValue(v)
    return type(v) == "Vector"
end

local function GraceBoost(org)
    if type(org) ~= "table" then return 1 end
    local imm = Clamp(5 / ((org.immobilization or 0) + 1), 0.45, 1)
    local shock = Clamp(10 / ((org.shock or 0) + 1), 0.45, 1)
    local pain = Clamp(20 / ((org.pain or 0) + 1), 0.01, 1)
    local blood = Clamp((org.blood or 5000) / 5000, 0.2, 1)
    local reduction = imm * shock * pain * blood
    if reduction >= 0.999 then return 1 end
    return math.min(1 / reduction, 10)
end

local function ScaleMoveSpeed(mv, boost)
    if boost <= 1.001 then return end
    local max = mv:GetMaxSpeed() or 0
    if max > 0 then mv:SetMaxSpeed(max * boost) end
    local clientMax = mv:GetMaxClientSpeed()
    if clientMax and clientMax > 0 then
        mv:SetMaxClientSpeed(clientMax * boost)
    end
    local fwd = mv:GetForwardSpeed() or 0
    if fwd ~= 0 then mv:SetForwardSpeed(fwd * boost) end
    local side = mv:GetSideSpeed() or 0
    if side ~= 0 then mv:SetSideSpeed(side * boost) end
end

timer.Simple(0, function()
    hook.Add("SetupMove", "ZC_LegArteryGraceBoost", function(ply, mv)
        if not IsValid(ply) or not ply:Alive() then return end
        if CurTime() >= ply:GetNWFloat(NET_GRACE, 0) then return end
        ScaleMoveSpeed(mv, GraceBoost(ply.organism))
    end)
end)

if SERVER then
    util.AddNetworkString(NET_HEART)
    util.AddNetworkString(NET_PANIC)
    util.AddNetworkString(NET_STOP)
    util.AddNetworkString("ZC_LegTest")

    local function AddSoundDir(dir)
        local files, dirs = file.Find(dir .. "/*", "GAME")
        for _, f in ipairs(files or {}) do
            resource.AddFile(dir .. "/" .. f)
        end
        for _, d in ipairs(dirs or {}) do
            AddSoundDir(dir .. "/" .. d)
        end
    end
    AddSoundDir("sound/legartery/leg_slash")

    local cv = {}

    local function MakeCVar(name, default, description)
        cv[name] = CreateConVar(name, tostring(default), FCVAR_ARCHIVE, description)
    end

    MakeCVar("hg_legartery_enabled", 1,
        "Включить реакцию ZCity на порез артерии ноги.")

    MakeCVar("hg_legartery_trip_chance", 14,
        "Шанс (%) при каждом броске во время бега, что раненая нога споткнёт игрока.")
    MakeCVar("hg_legartery_trip_interval", 0.9,
        "Секунды между бросками споткнуться при беге.")
    MakeCVar("hg_legartery_trip_cooldown", 7,
        "Секунды после падения, прежде чем следующий бросок может сработать.")
    MakeCVar("hg_legartery_trip_speed", 60,
        "Минимальная горизонтальная скорость для броска споткнуться при беге.")
    MakeCVar("hg_legartery_trip_walk_chance", 6,
        "Шанс (%) при каждом броске во время ходьбы, что раненая нога споткнёт игрока.")
    MakeCVar("hg_legartery_trip_walk_speed", 25,
        "Минимальная горизонтальная скорость для броска споткнуться при ходьбе.")
    MakeCVar("hg_legartery_getup_min", 1,
        "Минимальное время лежания после падения (сек).")
    MakeCVar("hg_legartery_getup_max", 3,
        "Максимальное время лежания после падения (сек).")
    MakeCVar("hg_legartery_getup_cooldown", 5,
        "Минимальное время лежания после падения, прежде чем игрок сможет встать и выйти из рэгдолла.")
    MakeCVar("hg_legartery_limp_delay", 10,
        "Секунды после пореза до начала хромоты и замедления.")

    MakeCVar("hg_legartery_melee_chance", 8,
        "Шанс (%), что острый удар по ноге также повредит артерию.")

    MakeCVar("hg_legartery_thought_min", 9,
        "Минимум секунд между контекстными мыслями.")
    MakeCVar("hg_legartery_thought_max", 17,
        "Максимум секунд между контекстными мыслями.")
    MakeCVar("hg_legartery_pain_interval", 1.2,
        "Секунды между импульсами боли.")
    MakeCVar("hg_legartery_pain_amount", 2.3,
        "Боль, добавляемая каждым импульсом.")
    MakeCVar("hg_legartery_panic_min", 5,
        "Minimum seconds between panic/adrenaline bursts.")
    MakeCVar("hg_legartery_panic_max", 11,
        "Maximum seconds between panic/adrenaline bursts.")
    MakeCVar("hg_legartery_panic_amount", 0.9,
        "Adrenaline/fear added by each panic burst.")
    MakeCVar("hg_legartery_cry_min", 5,
        "Minimum seconds between crying or gasping sounds.")
    MakeCVar("hg_legartery_cry_max", 12,
        "Maximum seconds between crying or gasping sounds.")

    MakeCVar("hg_legartery_pain_volume", 0.8,
        "Громкость криков боли.")
    MakeCVar("hg_legartery_cry_volume", 0.65,
        "Volume of crying and gasping sounds.")
    MakeCVar("hg_legartery_heartbeat_volume", 0.45,
        "Целевая громкость звука сердцебиения.")
    MakeCVar("hg_legartery_music_volume", 1,
        "Целевая громкость музыки паники.")
    MakeCVar("hg_legartery_fade_in", 4,
        "Секунды на нарастание сердцебиения и музыки.")
    MakeCVar("hg_legartery_fade_out", 3,
        "Секунды на затухание сердцебиения и музыки.")

    MakeCVar("hg_legartery_writhe_min", 1.8,
        "Минимальное время судорог рэгдолла (сек).")
    MakeCVar("hg_legartery_writhe_max", 3.8,
        "Максимальное время судорог рэгдолла (сек).")
    MakeCVar("hg_legartery_still_min", 1.2,
        "Минимальное время относительного покоя рэгдолла (сек).")
    MakeCVar("hg_legartery_still_max", 2.8,
        "Максимальное время относительного покоя рэгдолла (сек).")

    MakeCVar("hg_legartery_blood_slow", 1,
        "Снижать скорость движения при потере крови (0 — выключено).")
    MakeCVar("hg_legartery_blood_slow_min", 0.85,
        "Минимальный множитель скорости движения при нулевой крови (по умолчанию мягко).")

    MakeCVar("hg_legartery_recovery", 42,
        "Секунды, за которые хромота проходит после позднего жгута.")
    MakeCVar("hg_legartery_recovery_fast", 9,
        "Секунды, за которые хромота проходит после лечения в быстром окне.")
    MakeCVar("hg_legartery_fast_window", 5,
        "Секунды после пореза, в течение которых жгут считается быстрым лечением.")
    MakeCVar("hg_legartery_amputation_intensity", 1.6,
        "Множитель интенсивности боли, паники и мыслей после ампутации.")

    local function Enabled() return cv["hg_legartery_enabled"]:GetBool() end

    local function Num(name, fallback)
        local c = cv[name]
        if not c then return fallback end
        local v = c:GetFloat()
        if v ~= v then return fallback end
        return v
    end

    local function GetOrg(ply)
        if not IsValid(ply) then return nil end
        local org = ply.organism
        if type(org) ~= "table" then return nil end
        return org
    end

    local function GetCharacter(ply)
        if IsValid(ply.FakeRagdoll) then return ply.FakeRagdoll end
        return ply
    end

    local function IsFemale(ply)
        if not IsValid(ply) then return false end
        if ThatPlyIsFemale then
            local ok, result = pcall(ThatPlyIsFemale, ply)
            if ok and result ~= nil then return result and true or false end
        end
        local model = string.lower(ply:GetModel() or "")
        return string.find(model, "female", 1, true) ~= nil
    end

    local function Gender(ply)
        return IsFemale(ply) and "female" or "male"
    end

    local activeOneShots = setmetatable({}, { __mode = "k" })

    local function StopPainSounds(ply)
        local list = activeOneShots[ply]
        if not list then return end
        for _, s in ipairs(list) do
            if IsValid(s.ent) and s.path then
                pcall(s.ent.StopSound, s.ent, s.path)
            end
        end
        activeOneShots[ply] = nil
    end

    local function OutNow(ply)
        local org = IsValid(ply) and ply.organism
        if not org then return false end
        return (org.otrub and org.blood and org.blood <= 2400)
            or org.painUnconscious == true
            or (org.consciousness and org.consciousness < 0.1)
            or false
    end

    local function EmitAt(ply, path, level, pitch, volume)
        if not IsValid(ply) or not path then return end
        if OutNow(ply) then return end
        local ent = IsValid(ply.FakeRagdoll) and ply.FakeRagdoll or ply
        if not IsValid(ent) then return end
        pcall(ent.EmitSound, ent, path, level or 65,
            pitch or math.random(96, 104), Clamp(volume or 1, 0, 1), CHAN_AUTO)

        local list = activeOneShots[ply]
        if not list then list = {}; activeOneShots[ply] = list end
        table.insert(list, { ent = ent, path = path })
        if #list > 8 then table.remove(list, 1) end
    end

    local function PlayPain(ply, scale)
        if OutNow(ply) then return end
        local vol = Num("hg_legartery_pain_volume", 0.8) * (scale or 1)
        if vol <= 0 then return end
        EmitAt(ply, string.format("%s/pain/%s/pain_%d.mp3", SOUND_ROOT,
            Gender(ply), math.random(4)),
            73, math.random(94, 106), Clamp(vol, 0, 1))
    end

    local function PlayGasp(ply, scale)
        if OutNow(ply) then return end
        local vol = Num("hg_legartery_pain_volume", 0.8) * 0.55 * (scale or 1)
        if vol <= 0 then return end
        EmitAt(ply, string.format("%s/pain/%s/gasp_%d.wav", SOUND_ROOT,
            Gender(ply), math.random(3)),
            65, math.random(94, 106), Clamp(vol, 0, 1))
    end

    local function PlayCry(ply, scale)
        if OutNow(ply) then return end
        local vol = Num("hg_legartery_cry_volume", 0.65) * (scale or 1)
        if vol <= 0 then return end
        EmitAt(ply, string.format("%s/pain/%s/sob_%d.mp3", SOUND_ROOT,
            Gender(ply), math.random(3)),
            68, math.random(93, 107), Clamp(vol, 0, 1))
    end

    local THOUGHTS = {
        shock = {
            "Fuck..",
            "Не может быть..",
            "Моя нога...",
            "Что только что произошло?",
            "Это моя кровь...",
            "Всё случилось так быстро...",
            "Нога хлещет кровью...",
            "Не могу дышать...",
            "Пожалуйста. Не так.",
            "Я истекаю кровью...",
            "Спокойно. Спокойно.",
        },
        pain = {
            "Так жжёт...",
            "Каждый шаг — мука...",
            "Чувствую пульс в ране...",
            "Не останавливается...",
            "Кровь такая тёплая...",
            "Нужно остановить кровотечение...",
            "Просто продолжай двигаться...",
            "Нога немеет...",
            "Больно даже думать...",
            "Не могу наступить на неё...",
            "Пусть это прекратится...",
            "Сейчас потеряю сознание...",
        },
        both = {
            "Обе ноги...",
            "Так не побегу...",
            "Я оставляю след...",
            "Слишком много крови...",
            "Я не выживу...",
            "Обе кровоточат...",
            "Едва стою...",
        },
        down = {
            "Вставай. Давай.",
            "Нога меня не держит...",
            "Я на земле...",
            "Кровь пропитывает...",
            "Не могу здесь потерять сознание...",
            "Дотянись до неё. Дави.",
            "Слишком больно двигаться...",
            "Someone...",
            "Нужно остановить кровотечение...",
            "Просто дыши...",
            "Руки дрожат...",
            "Больше не чувствую ногу...",
        },
        amputation = {
            "Я всё ещё это чувствую...",
            "Кровь...",
            "Надо перетянуть то, что осталось...",
            "Я умру здесь...",
        },
        treated = {
            "Кровотечение остановилось...",
            "Держит...",
            "Может, и выживу...",
            "Шаг за шагом...",
            "Успел вовремя...",
            "Просто дыши...",
            "Я ещё жив...",
        },
        dizzy = {
            "Слышу свой пульс...",
            "Не теряй сознание. Не здесь...",
            "Не вижу прямо...",
        },
    }

    local function PickThought(st, pool)
        if type(pool) ~= "table" or #pool == 0 then return nil end
        local line
        for _ = 1, 6 do
            line = pool[math.random(#pool)]
            if line ~= st.lastThought then break end
        end
        st.lastThought = line
        return line
    end

    local function Say(ply, text, key)
        if not IsValid(ply) or not text then return end
        if not ply.Notify then return end
        pcall(ply.Notify, ply, text, 0.15, key or "legartery_thought",
            0, nil, Color(255, 70, 70, 255))
    end

    local function SendHeart(ply, on, volume, fadeIn, fadeOut)
        if not IsValid(ply) then return end
        net.Start(NET_HEART)
        net.WriteBool(on and true or false)
        net.WriteFloat(Clamp(volume or 0, 0, 1))
        net.WriteFloat(math.max(0, fadeIn or 0))
        net.WriteFloat(math.max(0, fadeOut or 0))
        net.Send(ply)
    end

    local function SendPanic(ply, on, volume, fadeIn, fadeOut)
        if not IsValid(ply) then return end
        net.Start(NET_PANIC)
        net.WriteBool(on and true or false)
        net.WriteFloat(Clamp(volume or 0, 0, 1))
        net.WriteFloat(math.max(0, fadeIn or 0))
        net.WriteFloat(math.max(0, fadeOut or 0))
        net.Send(ply)
    end

    local function SendStop(ply)
        if not IsValid(ply) then return end
        net.Start(NET_STOP)
        net.Send(ply)
    end

    local function StartMusic(ply, st)
        if not IsValid(ply) or not st then return end
        if not st.heartOn then
            st.heartOn = true
            SendHeart(ply, true,
                Num("hg_legartery_heartbeat_volume", 0.45),
                Num("hg_legartery_fade_in", 4),
                Num("hg_legartery_fade_out", 3))
        end
        if not st.panicOn then
            st.panicOn = true
            SendPanic(ply, true,
                Num("hg_legartery_music_volume", 1),
                Num("hg_legartery_fade_in", 4),
                Num("hg_legartery_fade_out", 3))
        end
    end

    local function StopPanic(ply, st)
        if not IsValid(ply) or not st or not st.panicOn then return end
        st.panicOn = false
        SendPanic(ply, false, 0,
            Num("hg_legartery_fade_in", 4),
            Num("hg_legartery_fade_out", 3))
    end

    local function StopHeart(ply, st)
        if not IsValid(ply) or not st or not st.heartOn then return end
        st.heartOn = false
        SendHeart(ply, false, 0,
            Num("hg_legartery_fade_in", 4),
            Num("hg_legartery_fade_out", 3))
    end

    local function NewLegState(side)
        return {
            key         = side,
            cut         = false,
            amputated   = false,
            severity    = 1,
            injuredAt   = 0,
            treatedAt   = 0,
            original    = 0,
            originalSet = false,
            changed     = false,
            lastApplied = 0,
            clutchBone  = LEG[side].thigh,
        }
    end

    local function NewState(now)
        return {
            legs               = {},
            start              = now,
            nextPain           = now + 0.7,
            nextThought        = now + 1.2,
            nextPanic          = now + 3.0,
            nextCry            = now + 2.0,
            nextTripRoll       = now + 1.2,
            nextTripAllowed    = now + 1.2,
            injuryGraceUntil   = now + 1.2,
            nextWritheChange   = now,
            writheMode         = "clutch",
            writheSide         = nil,
            down               = false,
            downReason         = nil,
            downStarted        = 0,
            tripDown           = false,
            tripLockUntil      = 0,
            tripCooldownUntil  = 0,
            tripToken          = 0,
            getUpAt            = 0,
            recovering         = false,
            recoveryStart      = 0,
            recoveryDuration   = 0,
            recoveryProgress   = 0,
            recoveryFast       = false,
            heartOn            = false,
            panicOn            = false,
            heartUntil         = 0,
            treatedThoughtShown = false,
            lastThought        = "",
            bleeding           = 0,
            amputatedCount     = 0,
            injuredCount       = 0,
        }
    end

    local function GetState(ply)
        local st = ply.ZC_LegArtery
        if not st then
            st = NewState(CurTime())
            ply.ZC_LegArtery = st
        end
        return st
    end

    local function EnsureLeg(st, side)
        local d = st.legs[side]
        if not d then
            d = NewLegState(side)
            st.legs[side] = d
        end
        return d
    end

    local function CurrentCut(org, side)
        if not org then return false end
        local def = LEG[side]
        if not def then return false end
        return (tonumber(org[def.artery]) or 0) > 0
    end

    local function FreshLegWound(org, side, recent)
        local def = LEG[side]
        if not (org and def) then return end
        for _, w in ipairs(org.wounds or {}) do
            if type(w) == "table" then
                local bone = w[4]
                if bone == def.thigh or bone == def.calf then
                    if not recent or (CurTime() - (w[5] or 0)) <= recent then
                        return w
                    end
                end
            end
        end
    end

    local function Counts(st)
        local cut, amp, injured = 0, 0, 0
        for _, side in ipairs(LEG_ORDER) do
            local d = st.legs[side]
            if d then
                if d.amputated then
                    amp = amp + 1
                    injured = injured + 1
                elseif d.cut then
                    cut = cut + 1
                    injured = injured + 1
                end
            end
        end
        st.bleeding = cut
        st.amputatedCount = amp
        st.injuredCount = injured
        return cut, amp, injured
    end

    local function ActiveSides(st, includeAmputated)
        local out = {}
        for _, side in ipairs(LEG_ORDER) do
            local d = st.legs[side]
            if d then
                if d.cut or d.treatedAt > 0 or (includeAmputated and d.amputated) then
                    out[#out + 1] = side
                end
            end
        end
        return out
    end

    local function PrimarySide(st)
        local best, bestScore
        for _, side in ipairs(LEG_ORDER) do
            local d = st.legs[side]
            if d and (d.cut or d.amputated or d.treatedAt > 0) then
                local score = 1
                if d.cut then score = 2 end
                if d.amputated then score = math.max(score, 1) end
                if not best or score > bestScore then
                    best, bestScore = side, score
                end
            end
        end
        return best
    end

    local function HasCut(st)
        for _, side in ipairs(LEG_ORDER) do
            local d = st.legs[side]
            if d and d.cut then return true end
        end
        return false
    end

    local function HasTreated(st)
        for _, side in ipairs(LEG_ORDER) do
            local d = st.legs[side]
            if d and d.treatedAt > 0 and not d.amputated then return true end
        end
        return false
    end

    local function WorstSeverity(st)
        local worst = 0
        for _, side in ipairs(LEG_ORDER) do
            local d = st.legs[side]
            if d and (d.cut or d.amputated) then
                worst = math.max(worst, d.severity or 1)
            end
        end
        return worst
    end

    local function NetWounds(ply, org)
        if not IsValid(ply) or not org or not org.arterialwounds then return end
        pcall(ply.SetNetVar, ply, "arterialwounds", org.arterialwounds)
    end

    local function CapLimbArteryWounds(org)
        for _, wound in ipairs((org and org.arterialwounds) or {}) do
            if type(wound) == "table" then
                local kind = wound[7]
                if kind == "llegartery" or kind == "rlegartery" then
                    local value = tonumber(wound[1]) or 0
                    if value > LIMB_ARTERY_BLEED_CAP then
                        wound[1] = LIMB_ARTERY_BLEED_CAP
                    end
                end
            end
        end
    end

    local function ScaleWound(ply, org, side)
        if not org then return end
        local def = LEG[side]
        if not def or type(org.arterialwounds) ~= "table" then return end
        local wanted = LIMB_ARTERY_BLEED_CAP
        local changed = false
        for _, wound in ipairs(org.arterialwounds) do
            if type(wound) == "table" and wound[7] == def.artery then
                local value = tonumber(wound[1]) or 0
                if value < wanted then
                    wound[1] = wanted
                    changed = true
                end
            end
        end
        if changed then NetWounds(ply, org) end
    end

    local function RemoveWound(ply, org, side)
        if not org or type(org.arterialwounds) ~= "table" then return end
        local def = LEG[side]
        if not def then return end
        local changed = false
        for i = #org.arterialwounds, 1, -1 do
            local wound = org.arterialwounds[i]
            if type(wound) == "table" and wound[7] == def.artery then
                table.remove(org.arterialwounds, i)
                changed = true
            end
        end
        if changed then NetWounds(ply, org) end
    end

    local function CreateArteryWound(ply, org, side)
        if not IsValid(ply) or not org then return false end
        local def = LEG[side]
        if not def then return false end
        if CurrentCut(org, side) then return false end
        if org[def.amputated] then return false end

        local ent = GetCharacter(ply)
        if not IsValid(ent) then return false end

        local boneName = def.thigh
        local bone = ent:LookupBone(boneName)
        if not bone or bone < 0 then
            boneName = def.calf
            bone = ent:LookupBone(boneName)
        end
        if not bone or bone < 0 then return false end

        local bonePos, boneAng = ent:GetBonePosition(bone)
        if not IsVectorValue(bonePos) then return false end

        local angZero = Angle(0, 0, 0)
        local localPos, localAng = bonePos, boneAng or angZero
        local ok, lp, la = pcall(WorldToLocal, bonePos, angZero, bonePos, boneAng)
        if ok and IsVectorValue(lp) then localPos = lp end
        if ok and la then localAng = la end

        local out = ent:GetRight() * (def.side or 1) + Vector(0, 0, 0.3)
        out:Normalize()

        if type(org.arterialwounds) ~= "table" then org.arterialwounds = {} end
        org[def.artery] = 1
        table.insert(org.arterialwounds, {
            9, localPos, localAng, boneName, CurTime(), out * 100, def.artery,
        })
        NetWounds(ply, org)
        return true
    end

    local function SeverLeg(ply, side, hit)
        local org = GetOrg(ply)
        if not org or not side then return false end
        if CurrentCut(org, side) then return false end
        if org[LEG[side].amputated] then return false end

        local list = hg and hg.organism and hg.organism.input_list
        local input = list and list[LEG[side].artery]
        if input then
            local ent = GetCharacter(ply)
            if IsValid(ent) then
                local boneName = LEG[side].thigh
                if hit and IsVectorValue(hit.pos) then
                    local bestDist
                    for _, candidate in ipairs({ LEG[side].thigh, LEG[side].calf }) do
                        local bone = ent:LookupBone(candidate)
                        if bone and bone >= 0 then
                            local bonePos = ent:GetBonePosition(bone)
                            if IsVectorValue(bonePos) then
                                local dist = hit.pos:DistToSqr(bonePos)
                                if not bestDist or dist < bestDist then
                                    boneName, bestDist = candidate, dist
                                end
                            end
                        end
                    end
                end
                local bone = ent:LookupBone(boneName)
                if not bone or bone < 0 then
                    boneName = LEG[side].calf
                    bone = ent:LookupBone(boneName)
                end
                if bone and bone >= 0 then
                    local dmg = DamageInfo()
                    dmg:SetDamage(25)
                    dmg:SetDamageType(DMG_SLASH)
                    dmg:SetDamageForce(Vector(0, 0, 0))
                    local bonePos = ent:GetBonePosition(bone)
                    if IsVectorValue(bonePos) then dmg:SetDamagePosition(bonePos) end
                    local attacker = hit and hit.attacker
                    if not IsValid(attacker) then attacker = ply end
                    dmg:SetAttacker(attacker)
                    dmg:SetInflictor(ent)
                    local dir = ent:GetRight() * (side == "lleg" and 1 or -1) +
                        Vector(0, 0, 0.2)
                    pcall(input, org, bone, 5, dmg, boneName, dir, false)
                end
            end
        end

        if not CurrentCut(org, side) then
            return CreateArteryWound(ply, org, side)
        end
        return true
    end

    local function RefreshOriginal(org, d)
        if not d or not d.originalSet then return end
        local current = tonumber(org[d.key]) or 0
        local base = d.original or 0

        if not d.lastApplied then
            if current > base + 0.06 then d.original = current end
            return
        end

        local last = d.lastApplied or current
        local diff = current - last
        if diff > 0.015 and current > base + 0.015 then
            d.original = current
        end
    end

    local function RestoreLeg(ply, d, force)
        if not d or not d.originalSet or not d.changed then return end
        local org = GetOrg(ply)
        if not org then
            d.changed = false
            return
        end

        RefreshOriginal(org, d)
        local current = tonumber(org[d.key]) or 0
        local last = d.lastApplied or current
        local base = d.original or 0

        if math.abs(current - base) <= 0.015 then
            d.lastApplied = current
            d.changed = false
            return
        end

        if force or d.amputated or current <= last + 0.04 then
            org[d.key] = base
            d.lastApplied = base
            d.changed = false
        end
    end

    local function RestoreAll(ply, st)
        if not st then return end
        for _, side in ipairs(LEG_ORDER) do
            RestoreLeg(ply, st.legs[side], true)
        end
    end

    local function ApplyLimp(ply, st, org, now)
        local graceUntil = 0
        for _, side in ipairs(LEG_ORDER) do
            local d = st.legs[side]
            if d and d.cut and not d.amputated then
                graceUntil = math.max(graceUntil, (d.injuredAt or 0) +
                    Num("hg_legartery_limp_delay", 10))
            end
        end
        if math.abs(ply:GetNWFloat(NET_GRACE, 0) - graceUntil) > 0.05 then
            ply:SetNWFloat(NET_GRACE, graceUntil)
        end
        if not org then return end
        for _, side in ipairs(LEG_ORDER) do
            local d = st.legs[side]
            if d then
                local graceEnd = (d.injuredAt or 0) +
                    Num("hg_legartery_limp_delay", 10)
                local inGrace = d.cut and now < graceEnd
                local eligible = not d.amputated and
                    (d.cut or d.treatedAt > 0) and not inGrace
                if eligible then
                    if not d.originalSet then
                        d.original = tonumber(org[d.key]) or 0
                        d.originalSet = true
                    end
                    RefreshOriginal(org, d)
                    local base = d.original or 0

                    local blood = tonumber(org.blood) or 5000
                    local loss = Clamp((5000 - blood) / 2300, 0, 1)
                    local target = 0.1 + loss * 0.3
                    if base >= 1 then target = base end
                    target = math.max(target, base)
                    target = Clamp(target, 0, 1)

                    org[d.key] = target
                    d.lastApplied = target

                    if target > base + 0.001 then
                        d.changed = true
                    elseif d.changed then
                        d.changed = false
                    end
                else
                    RestoreLeg(ply, d, false)
                end
            end
        end
    end

    local function AddPain(org, amount, adrenaline)
        if not org then return end
        amount = math.max(0, amount or 0) * 0.20
        org.painadd = math.min((org.painadd or 0) + amount, 200)
        org.avgpain = math.min(math.max(org.avgpain or 0, amount * 0.8), 150)
        if adrenaline and adrenaline > 0 then
            org.adrenalineAdd = math.max(org.adrenalineAdd or 0, adrenaline)
            org.fearadd = math.min((org.fearadd or 0) + adrenaline * 0.35, 3)
        end
    end

    local function ZeroHorizontal(ply)
        local vel = ply:GetVelocity()
        ply:SetVelocity(Vector(0, 0, math.min(vel.z or 0, 0)))
    end

    local function BeginFall(ply, st, reason)
        if not IsValid(ply) or not ply:Alive() then return false end
        if IsValid(ply.FakeRagdoll) then
            st.down = true
            st.downReason = st.downReason or reason
            return false
        end
        if ply:InVehicle() then return false end
        if not hg or not hg.Fake then return false end

        st.poseAnchor = nil
        st.turnFlipAt = 0

        ZeroHorizontal(ply)
        local ok = pcall(hg.Fake, ply)
        if not ok then
            return false
        end
        if not IsValid(ply.FakeRagdoll) then
            return false
        end

        st.down = true
        st.downReason = reason
        st.downStarted = CurTime()
        return true
    end

    local function StartTrip(ply, st)
        if not IsValid(ply) or not st then return end

        local forward = ply:GetForward()
        forward.z = 0
        if forward:LengthSqr() < 1 then forward = Vector(1, 0, 0) end
        st.tripForward = forward:GetNormalized()
        st.tripKick = false

        if not BeginFall(ply, st, "trip") then return end

        local now = CurTime()
        local minDelay = math.max(0.4, Num("hg_legartery_getup_min", 1))
        local maxDelay = math.max(minDelay, Num("hg_legartery_getup_max", 3))
        local cooldown = math.max(0.5, Num("hg_legartery_getup_cooldown", 5))
        local delay = math.max(cooldown, math.Rand(minDelay, maxDelay))

        st.tripDown = true
        st.downReason = "trip"
        st.tripLockUntil = now + delay
        st.getUpAt = now + delay
        st.catchUntil = now + 0.7
        st.tripCooldownUntil = now + math.max(1, Num("hg_legartery_trip_cooldown", 7))
        st.nextTripAllowed = st.tripCooldownUntil
        st.nextTripRoll = now + math.max(0.25, Num("hg_legartery_trip_interval", 0.9))
        st.nextPain = math.min(st.nextPain or now, now + 0.25)
        st.nextThought = now + 2.0
        st.nextCry = math.min(st.nextCry or now, now + 1.2)

        st.tripToken = (st.tripToken or 0) + 1
        local token = st.tripToken

        Say(ply, "Нога подкашивается. Вы не можете удержаться.",
            "legartery_trip")
        PlayPain(ply, 0.9)

        timer.Simple(delay, function()
            if not IsValid(ply) or not ply:Alive() then return end
            local current = ply.ZC_LegArtery
            if current ~= st or current.tripToken ~= token then return end
            if not current.tripDown then return end
            current.tripLockUntil = 0
            current.getUpAt = 0
            if IsValid(ply.FakeRagdoll) and hg and hg.FakeUp then
                pcall(hg.FakeUp, ply)
            end
        end)

    end

    local function AmputationFall(ply, st)
        if not IsValid(ply) or not st then return end
        if IsValid(ply.FakeRagdoll) then
            st.down = true
            st.downReason = "amputation"
            return
        end
        BeginFall(ply, st, "amputation")
    end

    local function StartRecovery(ply, org, st, silent)
        if not IsValid(ply) or not st or st.recovering then return end

        local maxDelay, any = 0, false
        for _, side in ipairs(LEG_ORDER) do
            local d = st.legs[side]
            if d and d.treatedAt > 0 and not d.amputated then
                any = true
                local delay = d.treatedAt - (d.injuredAt or d.treatedAt)
                maxDelay = math.max(maxDelay, delay)
            end
        end
        if not any then return end

        local window = math.max(0, Num("hg_legartery_fast_window", 5))
        local fast = maxDelay <= window
        local duration = fast and
            Num("hg_legartery_recovery_fast", 9) or
            Num("hg_legartery_recovery", 42)

        st.recovering = true
        st.recoveryStart = CurTime()
        st.recoveryDuration = math.max(0.5, duration)
        st.recoveryProgress = 0
        st.recoveryFast = fast
        st.nextPain = CurTime() + 1.0
        st.nextThought = CurTime() + 2.0
        st.nextCry = CurTime() + 2.0
        st.treatedThoughtShown = false

        if (st.amputatedCount or 0) > 0 then
            st.heartUntil = math.max(st.heartUntil or 0,
                CurTime() + math.max(10, 60))
        else
            StopHeart(ply, st)
            StopPanic(ply, st)
        end

        if not silent then
            if fast then
                Say(ply, "Вы успели перетянуть. Кровотечение замедляется.",
                    "legartery_treat")
            else
                Say(ply, "Жгут держит. Кровотечение остановлено.",
                    "legartery_treat")
            end
        end

    end

    local function OnTreatment(ply, org, side)
        if not IsValid(ply) or not org then return end
        local st = ply.ZC_LegArtery
        if not st then return end
        local d = st.legs[side]
        if not d or not d.cut then return end

        local now = CurTime()
        d.cut = false
        d.treatedAt = now
        d.severity = math.max(1, d.severity or 1)
        RemoveWound(ply, org, side)

        Say(ply, "Кровотечение в вашей " .. LEG[side].label ..
            " leg has stopped.", "legartery_treat")

        if not HasCut(st) then
            StartRecovery(ply, org, st)
        end

    end

    local function OnCut(ply, org, side, severity)
        if not IsValid(ply) or not org then return end
        local now = CurTime()
        local st = GetState(ply)
        local d = EnsureLeg(st, side)

        if d.amputated or org[LEG[side].amputated] then return end

        if d.cut then
            d.severity = math.max(d.severity or 1, severity or 1)
            ScaleWound(ply, org, side)
            return
        end

        d.cut = true
        d.amputated = false
        d.injuredAt = now
        d.treatedAt = 0
        d.severity = math.max(1, severity or 1)
        if not d.originalSet then
            d.original = tonumber(org[side]) or 0
            d.originalSet = true
        end

        st.recovering = false
        st.recoveryProgress = 0
        st.recoveryStart = 0
        st.start = st.start or now
        local grace = math.max(1.2, Num("hg_legartery_limp_delay", 10))
        st.injuryGraceUntil = now + grace
        st.nextTripRoll = now + grace
        st.nextTripAllowed = now + grace
        st.nextPain = math.min(st.nextPain or now, now + 0.4)
        st.nextThought = now + 2.0
        st.nextPanic = now + 1.1
        st.nextCry = now + 1.6

        ScaleWound(ply, org, side)
        Counts(st)
        StartMusic(ply, st)
        AddPain(org, 18 * d.severity, 1.2)
        PlayPain(ply, 1.1)

        Say(ply, "Ваша " .. LEG[side].label ..
            " leg is cut deep. Blood is pouring down it.", "legartery_cut")

        if st.bleeding >= 2 then
            Say(ply, "Обе ноги кровоточат. Нужно это остановить.",
                "legartery_both")
        end

    end

    local function OnAmputation(ply, org, side)
        if not IsValid(ply) or not ply:Alive() or not org then return end
        local now = CurTime()
        local st = GetState(ply)
        local d = EnsureLeg(st, side)
        if d.amputated then return end

        d.amputated = true
        d.cut = false
        d.treatedAt = 0
        d.severity = math.max(1, Num("hg_legartery_amputation_intensity", 1.6))
        d.injuredAt = d.injuredAt and d.injuredAt > 0 and d.injuredAt or now
        if not d.originalSet then
            d.original = tonumber(org[side]) or 0
            d.originalSet = true
        end

        RestoreLeg(ply, d, true)

        Counts(st)
        if HasTreated(st) then
            if not st.recovering and not HasCut(st) then
                StartRecovery(ply, org, st, true)
            end
        else
            st.recovering = false
            st.recoveryProgress = 0
            st.recoveryStart = 0
        end

        st.start = st.start or now
        st.heartUntil = now + math.max(10, 60)
        st.nextPain = now + 0.2
        st.nextThought = now + 2.0
        st.nextPanic = now + 0.5
        st.nextCry = now + 0.8
        st.injuryGraceUntil = now + 1.5

        StartMusic(ply, st)
        AddPain(org, 48 * d.severity, 2.0)
        PlayPain(ply, 1.2)
        Say(ply, "Моя " .. LEG[side].label ..
            " leg... it is gone. Oh God, it is gone.", "legartery_amp")

        timer.Simple(0.15, function()
            if not IsValid(ply) or not ply:Alive() then return end
            if ply.ZC_LegArtery ~= st then return end
            AmputationFall(ply, st)
        end)

    end

    local function UpdateInjuries(ply, org, st)
        for _, side in ipairs(LEG_ORDER) do
            local def = LEG[side]
            local amp = org[def.amputated] and true or false
            local cut = not amp and (tonumber(org[def.artery]) or 0) > 0
            local d = st.legs[side]

            if amp then
                if d and (d.cut or d.treatedAt > 0) then
                    d.cut = false
                    d.treatedAt = 0
                    d.injuredAt = 0
                    d.shallow = false
                end
            elseif cut then
                if not d or not d.cut then
                    OnCut(ply, org, side, 1)
                else
                    ScaleWound(ply, org, side)
                end
            elseif d and d.shallow then
                if not FreshLegWound(org, side) then
                    d.cut = false
                    d.shallow = false
                end
            end
        end

        for _, side in ipairs(LEG_ORDER) do
            local def = LEG[side]
            local d = st.legs[side]
            local amp = org[def.amputated] and true or false
            if d and d.cut and not d.shallow and not amp and
                (tonumber(org[def.artery]) or 0) <= 0 then
                OnTreatment(ply, org, side)
            end
        end
    end

    local function UpdateThoughts(ply, org, st, now)
        if now < (st.nextThought or 0) then return end
        local minT = math.max(2, Num("hg_legartery_thought_min", 9))
        local maxT = math.max(minT, Num("hg_legartery_thought_max", 17))
        st.nextThought = now + math.Rand(minT, maxT)

        if ply.ZC_Neck then return end

        local pool = THOUGHTS.pain
        local cut, amp = Counts(st)

        if amp > 0 then
            pool = THOUGHTS.amputation
        elseif st.recovering then
            if st.treatedThoughtShown then return end
            st.treatedThoughtShown = true
            pool = THOUGHTS.treated
        elseif st.down or IsValid(ply.FakeRagdoll) then
            pool = THOUGHTS.down
        elseif cut >= 2 then
            pool = THOUGHTS.both
        elseif now - (st.start or now) < 8 then
            pool = THOUGHTS.shock
        elseif org and (org.blood or 5000) < 3200 then
            pool = THOUGHTS.dizzy
        end

        local text = PickThought(st, pool)
        if text then Say(ply, text, "legartery_thought") end
    end

    local function UpdateSymptoms(ply, org, st, now)
        local cut, amp, injured = Counts(st)
        if injured == 0 and not st.recovering then return end

        local ampMul = amp > 0 and
            math.max(1, Num("hg_legartery_amputation_intensity", 1.6)) or 1

        local activePain = (not st.recovering) or amp > 0

        if activePain and now >= (st.nextPain or 0) then
            local amount = Num("hg_legartery_pain_amount", 2.3) *
                (0.8 + WorstSeverity(st) * 0.5) * ampMul
            AddPain(org, amount)
            st.nextPain = now + math.max(0.4,
                Num("hg_legartery_pain_interval", 1.2)) * math.Rand(0.8, 1.3)

            if math.random() < (amp > 0 and 0.4 or 0.2) then
                PlayPain(ply, 1)
            end
        end

        if activePain and now >= (st.nextPanic or 0) then
            local minP = math.max(0, Num("hg_legartery_panic_min", 5))
            local maxP = math.max(minP, Num("hg_legartery_panic_max", 11))
            if maxP > 0 then
                local amount = Num("hg_legartery_panic_amount", 0.9) * ampMul
                org.adrenalineAdd = math.min(
                    math.max(org.adrenalineAdd or 0, amount), 3)
                org.fearadd = math.min((org.fearadd or 0) +
                    amount * 0.45, 3)
                st.nextPanic = now + math.Rand(minP, maxP)
            else
                st.nextPanic = now + 1
            end
        end

        if now >= (st.nextCry or 0) then
            local minC = math.max(2, Num("hg_legartery_cry_min", 5))
            local maxC = math.max(minC, Num("hg_legartery_cry_max", 12))
            st.nextCry = now + math.Rand(minC, maxC)

            if amp > 0 then
                PlayCry(ply, 1.15)
            elseif st.recovering then
                if math.random() < 0.35 then PlayGasp(ply, 0.55) end
            elseif math.random() < 0.75 then
                PlayCry(ply, 1)
            end
        end

        UpdateThoughts(ply, org, st, now)
    end

    local function UpdateTrips(ply, st, org, now)
        if st.down or st.tripDown or IsValid(ply.FakeRagdoll) then return end
        if not ply:Alive() or ply:InVehicle() then return end
        if now < (st.injuryGraceUntil or 0) then return end
        if now < (st.nextTripAllowed or 0) then return end
        if now < (st.nextTripRoll or 0) then return end

        local interval = math.max(0.25, Num("hg_legartery_trip_interval", 0.9))
        st.nextTripRoll = now + interval * math.Rand(0.85, 1.15)

        local cut, amp, injured = Counts(st)
        if amp > 0 or (cut == 0 and not st.recovering) then return end
        if ply:Crouching() or ply:WaterLevel() >= 2 then return end
        if not ply:OnGround() then return end

        local speed = ply:GetVelocity():Length2D()
        local runThreshold = math.max(40, Num("hg_legartery_trip_speed", 60))
        local walkThreshold = math.max(10, Num("hg_legartery_trip_walk_speed", 25))

        local sprinting = (ply.IsSprinting and ply:IsSprinting())
            or (ply:KeyDown(IN_SPEED) and not ply:KeyDown(IN_WALK))
        local running = sprinting or speed >= runThreshold * 1.5
        local threshold = running and runThreshold or walkThreshold

        if speed < 1 then return end

        local chance = running
            and Num("hg_legartery_trip_chance", 14)
            or Num("hg_legartery_trip_walk_chance", 6)
        if chance <= 0 then return end

        local mul = (0.7 + WorstSeverity(st) * 0.5)
        if cut >= 2 then mul = mul * 1.35 end
        if st.recovering then mul = mul * 0.25 end

        local roll = math.Rand(0, 100)
        if roll <= chance * mul then
            StartTrip(ply, st)
        end
    end

    local function RagdollPelvisPhys(rag)
        if not IsValid(rag) or not hg or not hg.realPhysNum then return nil end
        return rag:GetPhysicsObjectNum(hg.realPhysNum(rag, 0) or 0)
    end

    local function SetMotion(phys, on)
        if IsValid(phys) then pcall(phys.EnableMotion, phys, on) end
    end

    local function PlayerWantsControl(ply)
        if not IsValid(ply) then return false end
        return ply:KeyDown(IN_FORWARD) or ply:KeyDown(IN_BACK) or
            ply:KeyDown(IN_MOVELEFT) or ply:KeyDown(IN_MOVERIGHT) or
            ply:KeyDown(IN_ATTACK) or ply:KeyDown(IN_ATTACK2) or
            ply:KeyDown(IN_USE)
    end

    local function SafeShadow(rag, index, ss, angle, maxang, maxangdamp,
        pos, maxspeed, maxspeeddamp)
        if not IsValid(rag) or not hg or not hg.ShadowControl then return end
        pcall(hg.ShadowControl, rag, index, ss, angle, maxang, maxangdamp,
            pos, maxspeed, maxspeeddamp)
    end

    local function RagdollHasBone(rag, boneName)
        if not IsValid(rag) or not boneName then return false end
        local bone = rag:LookupBone(boneName)
        if not bone or bone < 0 then return false end
        local phys = rag:TranslateBoneToPhysBone(bone)
        return phys ~= nil and phys >= 0
    end

    local function ShadowReady(rag, logical, boneName)
        if not IsValid(rag) or not hg or not hg.realPhysNum then return false end
        if not RagdollHasBone(rag, boneName) then return false end
        local mapped = hg.realPhysNum(rag, logical)
        return mapped ~= nil and mapped >= 0
    end

    local function UpdateTripFall(ply, st, now)
        local rag = ply.FakeRagdoll
        if not IsValid(rag) then return end
        local pelvis = RagdollPelvisPhys(rag)
        if not IsValid(pelvis) then return end

        local forward = st.tripForward
        if not IsVectorValue(forward) or forward:LengthSqr() < 1 then
            forward = ply:GetForward()
            forward.z = 0
            if forward:LengthSqr() < 1 then forward = Vector(1, 0, 0) end
            forward = forward:GetNormalized()
        end
        local right = Vector(forward.y, -forward.x, 0)
        local pos = pelvis:GetPos()
        local age = now - (st.downStarted or now)

        if age < 0.85 then
            local k = 1 - math.Clamp(age / 0.85, 0, 1)
            local av = pelvis:GetAngleVelocity()
            local current = av and av:Dot(right) or 0
            pelvis:AddAngleVelocity(right * ((-190 * k) - current) * 0.35)
            if not st.tripKick then
                st.tripKick = true
                pelvis:AddVelocity(forward * 65 + Vector(0, 0, 10))
            end
        end

        local tr = util.TraceLine({
            start = pos + Vector(0, 0, 10),
            endpos = pos - Vector(0, 0, 100),
            filter = { rag, ply },
            mask = MASK_SOLID,
        })
        local groundZ = tr.Hit and tr.HitPos.z or (pos.z - 45)

        local handZ = math.max(groundZ + 2, pos.z - 16)
        local handL = Vector(pos.x, pos.y, handZ) + forward * 20 - right * 8
        local handR = Vector(pos.x, pos.y, handZ) + forward * 20 + right * 8
        local upperZ = math.max(groundZ + 7, pos.z - 4)
        local upperL = Vector(pos.x, pos.y, upperZ) + forward * 10 - right * 10
        local upperR = Vector(pos.x, pos.y, upperZ) + forward * 10 + right * 10

        if ShadowReady(rag, 5, "ValveBiped.Bip01_L_Hand") then
            SafeShadow(rag, 5, 0.12, nil, nil, nil, handL, 95, 50)
        end
        if ShadowReady(rag, 7, "ValveBiped.Bip01_R_Hand") then
            SafeShadow(rag, 7, 0.12, nil, nil, nil, handR, 95, 50)
        end
        if ShadowReady(rag, 3, "ValveBiped.Bip01_L_UpperArm") then
            SafeShadow(rag, 3, 0.2, nil, nil, nil, upperL, 55, 35)
        end
        if ShadowReady(rag, 2, "ValveBiped.Bip01_R_UpperArm") then
            SafeShadow(rag, 2, 0.2, nil, nil, nil, upperR, 55, 35)
        end

        local spineZ = math.max(groundZ + 11, pos.z + 1)
        if ShadowReady(rag, 1, "ValveBiped.Bip01_Spine2") then
            SafeShadow(rag, 1, 0.25, nil, nil, nil,
                Vector(pos.x, pos.y, spineZ) + forward * 12, 40, 30)
        end

        local headZ = math.max(groundZ + 5, pos.z - 6)
        if ShadowReady(rag, 10, "ValveBiped.Bip01_Head1") then
            SafeShadow(rag, 10, 0.2, nil, 110, 35,
                Vector(pos.x, pos.y, headZ) + forward * 22, 60, 40)
        end
    end

    local function UpdateReaction(ply, st, now)
        local rag = ply.FakeRagdoll
        if not IsValid(rag) then return end
        if ply.ZC_Neck then return end

        if st.downReason == "trip" then
            UpdateTripFall(ply, st, now)
            return
        end

        if PlayerWantsControl(ply) then
            st.poseAnchor = nil
            return
        end

        local side = PrimarySide(st)
        local d = side and st.legs[side]
        if not d then return end
        local sideSign = LEG[side].side or 1
        local otherSide = side == "lleg" and "rleg" or "lleg"
        local ampPanic = (st.amputatedCount or 0) > 0

        local pelvisPhys = RagdollPelvisPhys(rag)
        if not IsValid(pelvisPhys) then return end
        local pelvisPos = pelvisPhys:GetPos()

        local groundTr = util.TraceLine({
            start = pelvisPos + Vector(0, 0, 4),
            endpos = pelvisPos - Vector(0, 0, 22),
            filter = { rag, ply },
            mask = MASK_SOLID,
        })
        if not groundTr.Hit then
            st.poseAnchor = nil
            return
        end

        local pAng = pelvisPhys:GetAngles()
        local yawAng = Angle(0, pAng.y, 0)
        local right = yawAng:Right()
        local forward = yawAng:Forward()
        local worldUp = Vector(0, 0, 1)

        if now >= (st.turnFlipAt or 0) then
            st.turnDir = -(st.turnDir or 1)
            st.turnFlipAt = now + math.Rand(2.5, 4.5)
        end
        local wantYaw = (st.turnDir or 1) * (ampPanic and 55 or 35)
        local av = pelvisPhys:GetAngleVelocity()
        pelvisPhys:AddAngleVelocity(Vector(0, 0,
            (wantYaw - (av and av.z or 0)) * 0.3))

        local anchor = st.poseAnchor
        if not anchor then
            anchor = pelvisPos
        else
            anchor = anchor + (pelvisPos - anchor) * 0.2
        end
        st.poseAnchor = anchor

        local hurtThigh = anchor + forward * 4 + worldUp * 6 +
            right * (sideSign * 3)
        local otherThigh = anchor + forward * 4 + worldUp * 6 -
            right * (sideSign * 3)
        local hurtCalf = anchor + forward * 1 + worldUp * 7 +
            right * (sideSign * 3)
        local otherCalf = anchor + forward * 1 + worldUp * 7 -
            right * (sideSign * 3)
        local spineTarget = anchor + forward * 6 + worldUp * 5
        local headTarget = anchor + forward * 9 + worldUp * 4

        local wound
        if d.amputated then
            wound = anchor + forward * 2 + worldUp * 4 +
                right * (sideSign * 5)
        else
            wound = hurtThigh + forward * 2 + worldUp * 1
        end

        if ShadowReady(rag, LEG[side].phys, LEG[side].thigh) then
            SafeShadow(rag, LEG[side].phys, 0.2, nil, nil, nil,
                hurtThigh, 45, 35)
        end
        if ShadowReady(rag, LEG[side].calfPhys, LEG[side].calf) then
            SafeShadow(rag, LEG[side].calfPhys, 0.2, nil, nil, nil,
                hurtCalf, 45, 35)
        end
        if ShadowReady(rag, LEG[otherSide].phys, LEG[otherSide].thigh) then
            SafeShadow(rag, LEG[otherSide].phys, 0.2, nil, nil, nil,
                otherThigh, 45, 35)
        end
        if ShadowReady(rag, LEG[otherSide].calfPhys, LEG[otherSide].calf) then
            SafeShadow(rag, LEG[otherSide].calfPhys, 0.2, nil, nil, nil,
                otherCalf, 45, 35)
        end

        if ShadowReady(rag, 1, "ValveBiped.Bip01_Spine2") then
            SafeShadow(rag, 1, 0.2, nil, nil, nil, spineTarget, 45, 35)
        end

        local headPos = rag:GetBonePosition(rag:LookupBone(
            "ValveBiped.Bip01_Head1") or 0)
        if ShadowReady(rag, 10, "ValveBiped.Bip01_Head1") then
            local headAng
            if IsVectorValue(headPos) then
                local look = wound - headPos
                if look:LengthSqr() > 1 then headAng = look:Angle() end
            end
            SafeShadow(rag, 10, 0.2, headAng, 110, 35, headTarget, 45, 35)
        end

        local handPrimary = side == "lleg" and 5 or 7
        local handOther = side == "lleg" and 7 or 5
        local primaryBone = side == "lleg" and
            "ValveBiped.Bip01_L_Hand" or "ValveBiped.Bip01_R_Hand"
        local otherBone = side == "lleg" and
            "ValveBiped.Bip01_R_Hand" or "ValveBiped.Bip01_L_Hand"
        local primaryPos = wound + right * (sideSign * 1) + worldUp * 1
        local otherPos = wound - right * (sideSign * 1) - worldUp * 1

        if ShadowReady(rag, handPrimary, primaryBone) then
            SafeShadow(rag, handPrimary, 0.1, nil, nil, nil, primaryPos,
                70, 45)
        end
        if ShadowReady(rag, handOther, otherBone) then
            SafeShadow(rag, handOther, 0.1, nil, nil, nil, otherPos,
                70, 45)
        end

        local sameUpper = side == "lleg" and 3 or 2
        local otherUpper = side == "lleg" and 2 or 3
        local sameUpperBone = side == "lleg" and
            "ValveBiped.Bip01_L_UpperArm" or "ValveBiped.Bip01_R_UpperArm"
        local otherUpperBone = side == "lleg" and
            "ValveBiped.Bip01_R_UpperArm" or "ValveBiped.Bip01_L_UpperArm"
        if ShadowReady(rag, sameUpper, sameUpperBone) then
            SafeShadow(rag, sameUpper, 0.2, nil, nil, nil,
                wound + worldUp * 3 + right * (sideSign * 3), 45, 35)
        end
        if ShadowReady(rag, otherUpper, otherUpperBone) then
            SafeShadow(rag, otherUpper, 0.2, nil, nil, nil,
                wound + worldUp * 3 - right * (sideSign * 2), 45, 35)
        end
    end

    local function ReleasePose(ply)
        if not IsValid(ply) then return end
        local rag = ply.FakeRagdoll
        if IsValid(rag) then SetMotion(RagdollPelvisPhys(rag), true) end
    end

    local function ClearState(ply, st, sendStop)
        if not IsValid(ply) then return end
        StopPainSounds(ply)
        ReleasePose(ply)
        ply:SetNWFloat(NET_GRACE, 0)
        if st then RestoreAll(ply, st) end
        if ply.ZC_LegArtery == st then ply.ZC_LegArtery = nil end
        ply.ZC_LegHitId = nil
        ply.ZC_LegRolled = nil
        if sendStop then
            SendStop(ply)
            SendHeart(ply, false, 0, 0, 0)
            SendPanic(ply, false, 0,
                Num("hg_legartery_fade_in", 4), Num("hg_legartery_fade_out", 3))
        end
    end

    local function StopForPlayer(ply, restore, sendStop)
        if not IsValid(ply) then return end
        StopPainSounds(ply)
        ReleasePose(ply)
        ply:SetNWFloat(NET_GRACE, 0)
        local st = ply.ZC_LegArtery
        ply.ZC_LegHitId = nil
        ply.ZC_LegRolled = nil
        if not st then
            if sendStop then
                SendStop(ply)
                SendHeart(ply, false, 0, 0, 0)
                SendPanic(ply, false, 0,
                Num("hg_legartery_fade_in", 4), Num("hg_legartery_fade_out", 3))
            end
            return
        end
        if restore then RestoreAll(ply, st) end
        ply.ZC_LegArtery = nil
        if sendStop then
            SendStop(ply)
            SendHeart(ply, false, 0, 0, 0)
            SendPanic(ply, false, 0,
                Num("hg_legartery_fade_in", 4), Num("hg_legartery_fade_out", 3))
        end
    end

    local function UpdateRecovery(ply, org, st, now)
        if not st.recovering then return end

        local duration = math.max(0.5, st.recoveryDuration or 1)
        local progress = Clamp((now - (st.recoveryStart or now)) / duration, 0, 1)
        st.recoveryProgress = progress
        if progress < 1 then return end

        st.recovering = false
        st.recoveryProgress = 1

        for _, side in ipairs(LEG_ORDER) do
            local d = st.legs[side]
            if d and d.treatedAt > 0 then d.treatedAt = 0 end
        end
        ApplyLimp(ply, st, org, now)

        st.nextThought = now + 3.5
        if (st.amputatedCount or 0) > 0 then
            Say(ply, "Порез перестал кровоточить. Культя всё ещё пульсирует.",
                "legartery_recovered")
        else
            Say(ply, "Можно снова опираться на ногу. Всё ещё больно.",
                "legartery_recovered")
        end

        if (st.amputatedCount or 0) == 0 and
            not st.down and not IsValid(ply.FakeRagdoll) then
            ClearState(ply, st, false)
        end
    end

    local function UpdateHeart(ply, st, now)
        if not st.heartOn then return end
        local cut = Counts(st)
        if cut > 0 then return end
        if (st.amputatedCount or 0) > 0 then
            if st.heartUntil and now < st.heartUntil then return end
        end
        StopHeart(ply, st)
    end

    local function UpdatePanic(ply, org, st, now)
        if not st.panicOn then return end
        if org and org.otrub then
            StopPanic(ply, st)
            return
        end
        local cut, amp = Counts(st)
        if cut == 0 and amp == 0 then
            StopPanic(ply, st)
        end
    end

    local function BloodSpeedFactor(org)
        local blood = org and org.blood
        if blood == nil then return 1 end
        local min = Clamp(Num("hg_legartery_blood_slow_min", 0.85), 0.05, 1)
        return min + (1 - min) * Clamp(blood / 5000, 0, 1)
    end

    hook.Add("Move", "ZC_LegArteryBloodSpeed", function(ply, mv)
        if not IsValid(ply) or not ply:Alive() then return end
        local st = ply.ZC_LegArtery
        if not st then return end
        local cut, amp = Counts(st)
        if cut == 0 and amp == 0 then return end
        if not ply:OnGround() then return end

        local buttons = mv:GetButtons() or 0
        if ply:Crouching() or bit.band(buttons, IN_DUCK) ~= 0 then return end
        local f = (bit.band(buttons, IN_FORWARD) ~= 0 and 1 or 0)
            - (bit.band(buttons, IN_BACK) ~= 0 and 1 or 0)
        local s = (bit.band(buttons, IN_MOVERIGHT) ~= 0 and 1 or 0)
            - (bit.band(buttons, IN_MOVELEFT) ~= 0 and 1 or 0)
        if f == 0 and s == 0 then return end

        local org = GetOrg(ply)
        if not org then return end

        if CurTime() < ply:GetNWFloat(NET_GRACE, 0) then return end

        local sprint = bit.band(buttons, IN_SPEED) ~= 0
        local base = sprint and (ply:GetRunSpeed() or 400)
            or (ply:GetWalkSpeed() or 200)
        if ply:Crouching() then
            local mult = ply.GetCrouchedWalkSpeed and ply:GetCrouchedWalkSpeed() or 0.5
            base = base * mult
        end

        local blood = tonumber(org.blood) or 5000
        local loss = Clamp((5000 - blood) / 2300, 0, 1)
        local floorFactor = 0.85 - 0.35 * loss
        if amp > 0 then floorFactor = math.max(0.45, floorFactor - 0.05) end
        local floorSpeed = base * math.max(0.4, floorFactor)

        local factor = BloodSpeedFactor(org)
        local max = mv:GetMaxSpeed() or 0
        local newMax = math.max(max * factor, floorSpeed)
        if newMax > 0 then
            mv:SetMaxSpeed(newMax)
            local client = mv:GetMaxClientSpeed()
            if client and client > 0 then
                mv:SetMaxClientSpeed(math.max(client * factor, floorSpeed))
            end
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

    hook.Add("Org Think", "ZC_LegArtery", function(ply, org, timeValue)
        if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end
        if type(org) ~= "table" then return end

        if not Enabled() then
            if ply.ZC_LegArtery then StopForPlayer(ply, true, true) end
            return
        end

        local now = CurTime()
        local st = ply.ZC_LegArtery

        if not st then
            local any = false
            for _, side in ipairs(LEG_ORDER) do
                local def = LEG[side]
                if (org[def.amputated] and true or false) or
                    (tonumber(org[def.artery]) or 0) > 0 then
                    any = true
                    break
                end
            end
            if not any then
                local shallowSide
                for _, side in ipairs(LEG_ORDER) do
                    if FreshLegWound(org, side, 5) then
                        shallowSide = side
                        break
                    end
                end
                if not shallowSide then return end
                st = GetState(ply)
                OnCut(ply, org, shallowSide, 0.5)
                EnsureLeg(st, shallowSide).shallow = true
            else
                st = GetState(ply)
            end
        end

        if OutNow(ply) then StopPainSounds(ply) end

        CapLimbArteryWounds(org)
        UpdateInjuries(ply, org, st)

        if not st.recovering and not HasCut(st) and HasTreated(st) then
            StartRecovery(ply, org, st)
        end

        local cut, amp, injured = Counts(st)
        if injured == 0 and not st.recovering and not st.down then
            ClearState(ply, st, true)
            return
        end

        ApplyLimp(ply, st, org, now)
        UpdateRecovery(ply, org, st, now)

        cut, amp, injured = Counts(st)
        if injured > 0 or st.recovering then
            UpdateSymptoms(ply, org, st, now)
            UpdateTrips(ply, st, org, now)
        end

        if IsValid(ply.FakeRagdoll) then
            st.down = true
            if not st.downReason then st.downReason = "injury" end
            UpdateReaction(ply, st, now)
        elseif st.down and now > (st.downStarted or 0) + 0.6 then
            st.down = false
            st.tripDown = false
            st.downReason = nil
            st.tripLockUntil = 0
            st.getUpAt = 0
        end

        UpdateHeart(ply, st, now)
        UpdatePanic(ply, org, st, now)
    end)

    hook.Add("Should Fake Up", "ZC_LegArteryTripLock", function(ply)
        local st = ply.ZC_LegArtery
        if not st then return end
        local lockUntil = math.max(st.tripLockUntil or 0, st.getUpAt or 0)
        if lockUntil > CurTime() and
            (st.tripDown or st.downReason == "trip") then
            return false
        end
    end)

    hook.Add("CanControlFake", "ZC_LegArteryWritheControl", function(ply, rag)
        if not IsValid(ply) then return end
        local st = ply.ZC_LegArtery
        if not st or ply.ZC_Neck then return end
        local cut, amp = Counts(st)
        if cut > 0 or amp > 0 then
            if PlayerWantsControl(ply) then return nil end
            return false
        end
    end)

    hook.Add("Player Getup", "ZC_LegArteryGetup", function(ply)
        ReleasePose(ply)
        local st = ply.ZC_LegArtery
        if not st then return end
        st.down = false
        st.downReason = nil
        st.tripDown = false
        st.tripLockUntil = 0
        st.getUpAt = 0
        st.nextTripAllowed = math.max(st.nextTripAllowed or 0,
            CurTime() + math.max(1, Num("hg_legartery_trip_cooldown", 7)) * 0.5)
        local cut, amp, injured = Counts(st)
        if injured == 0 and not st.recovering then
            ClearState(ply, st, true)
        end
    end)

    hook.Add("Org Clear", "ZC_LegArteryClear", function(org)
        local ply = org and org.owner
        if IsValid(ply) and ply.ZC_LegArtery then
            StopForPlayer(ply, false, true)
        end
    end)

    local SHARP_CLASS = {
        "knife", "dagger", "blade", "bayonet", "shard", "glass", "spear",
        "sickle", "machete", "axe",
    }
    local BLUNT_HINTS = {
        "bat", "club", "hammer", "pipe", "crowbar", "wrench", "stick",
        "shovel", "fist", "knuckle", "baton", "nightstick",
    }
    local SHARP_HINTS = {
        "sword", "katana", "saber", "sabre", "cleaver", "scythe", "pitchfork",
        "bayonet", "combatknife", "huntingknife",
    }

    local function Contains(text, part)
        return text and part and string.find(text, part, 1, true) ~= nil
    end

    local function IsSharpClass(class)
        if not class then return false end
        local text = string.lower(class)
        if Contains(text, "bottle") and
            (Contains(text, "broken") or Contains(text, "glass")) then
            return true
        end
        for _, part in ipairs(SHARP_CLASS) do
            if Contains(text, part) then return true end
        end
        for _, part in ipairs(BLUNT_HINTS) do
            if Contains(text, part) then return false end
        end
        for _, part in ipairs(SHARP_HINTS) do
            if Contains(text, part) then return true end
        end
        return false
    end

    local function GetWeapon(dmgInfo)
        if not dmgInfo then return nil end
        local inflictor = dmgInfo:GetInflictor()
        if IsValid(inflictor) and inflictor:IsWeapon() then return inflictor end
        local attacker = dmgInfo:GetAttacker()
        if IsValid(attacker) and attacker:IsPlayer() then
            local wep = attacker:GetActiveWeapon()
            if IsValid(wep) then return wep end
        end
    end

    local function LegFromHitgroup(hitgroup)
        if hitgroup == HITGROUP_LEFTLEG then return "lleg" end
        if hitgroup == HITGROUP_RIGHTLEG then return "rleg" end
    end

    local function LegFromPosition(ply, pos)
        if not IsVectorValue(pos) then return nil end
        local ent = GetCharacter(ply)
        if not IsValid(ent) then return nil end
        local best, bestDist
        for _, side in ipairs(LEG_ORDER) do
            for _, boneName in ipairs({ LEG[side].thigh, LEG[side].calf }) do
                local bone = ent:LookupBone(boneName)
                if bone and bone >= 0 then
                    local bonePos = ent:GetBonePosition(bone)
                    if IsVectorValue(bonePos) then
                        local dist = pos:DistToSqr(bonePos)
                        if not bestDist or dist < bestDist then
                            best, bestDist = side, dist
                        end
                    end
                end
            end
        end
        if best and bestDist and bestDist <= 34 * 34 then return best end
    end

    local function RecordHit(ply, dmgInfo, hitgroup)
        if not IsValid(ply) or not ply:IsPlayer() or not dmgInfo then return nil end
        local leg = LegFromHitgroup(hitgroup)
        if not leg and (hitgroup == nil or hitgroup == HITGROUP_GENERIC) then
            leg = LegFromPosition(ply, dmgInfo:GetDamagePosition())
        end
        if not leg then return nil end

        local wep = GetWeapon(dmgInfo)
        local class = IsValid(wep) and wep:GetClass() or nil
        if not class then
            local inflictor = dmgInfo:GetInflictor()
            if IsValid(inflictor) then class = inflictor:GetClass() end
        end

        local damageType = dmgInfo:GetDamageType() or 0
        local bullet = dmgInfo:IsBulletDamage() or
            bit.band(damageType, DMG_BULLET) ~= 0

        ply.ZC_LegHitId = (ply.ZC_LegHitId or 0) + 1
        return {
            id = ply.ZC_LegHitId,
            time = CurTime(),
            leg = leg,
            class = class,
            dmg = tonumber(dmgInfo:GetDamage()) or 0,
            bullet = bullet,
            attacker = IsValid(dmgInfo:GetAttacker()) and
                dmgInfo:GetAttacker() or nil,
            pos = dmgInfo:GetDamagePosition(),
        }
    end

    local function MeleeRoll(ply, hit)
        if not IsValid(ply) or not ply:Alive() then return end
        local org = GetOrg(ply)
        if not org or not hit or not hit.leg then return end
        if ply.ZC_LegRolled == hit.id then return end
        ply.ZC_LegRolled = hit.id

        if CurrentCut(org, hit.leg) then
            OnCut(ply, org, hit.leg, 1)
            return
        end
        if hit.bullet then return end
        if not IsSharpClass(hit.class) then return end
        if (hit.dmg or 0) < 2 then return end

        local chance = Clamp(Num("hg_legartery_melee_chance", 8), 0, 100)
        if chance <= 0 or math.Rand(0, 100) > chance then return end

        if SeverLeg(ply, hit.leg, hit) then
            OnCut(ply, org, hit.leg, 1)
        end
    end

    hook.Add("HomigradDamage", "ZC_LegArteryDamage",
        function(ent, dmgInfo, hitgroup)
            if not Enabled() then return end
            if not IsValid(ent) or not dmgInfo then return end

            local ply = ent
            if ent:IsRagdoll() then
                local owner = hg and hg.RagdollOwner and hg.RagdollOwner(ent)
                if IsValid(owner) and owner:IsPlayer() then ply = owner end
            end
            if not ply:IsPlayer() or not ply:Alive() then return end

            local hit = RecordHit(ply, dmgInfo, hitgroup)
            if not hit then return end
            if hit.bullet then return end
            if not IsSharpClass(hit.class) then return end

            timer.Simple(0, function()
                if not IsValid(ply) or not ply:Alive() then return end
                MeleeRoll(ply, hit)
            end)
        end)

    hook.Add("PlayerDeath", "ZC_LegArteryDeath", function(ply)
        StopForPlayer(ply, true, true)
    end)
    hook.Add("PlayerSilentDeath", "ZC_LegArterySilentDeath", function(ply)
        StopForPlayer(ply, true, true)
    end)
    hook.Add("PlayerSpawn", "ZC_LegArterySpawn", function(ply)
        StopForPlayer(ply, false, true)
    end)
    hook.Add("Player Spawn", "ZC_LegArterySpawnZC", function(ply)
        StopForPlayer(ply, false, true)
    end)
    hook.Add("PlayerInitialSpawn", "ZC_LegArteryInitialSpawn", function(ply)
        StopForPlayer(ply, false, true)
    end)
    hook.Add("PlayerDisconnected", "ZC_LegArteryDisconnect", function(ply)
        StopForPlayer(ply, true, false)
    end)
    hook.Add("EntityRemoved", "ZC_LegArteryEntityRemoved", function(ent)
        if not IsValid(ent) or not ent:IsPlayer() then return end
        if ent.ZC_LegArtery then ent.ZC_LegArtery = nil end
    end)

    local function ParseSide(arg)
        arg = string.lower(arg or "l")
        if arg == "l" or arg == "left" or arg == "lleg" then return "lleg" end
        if arg == "r" or arg == "right" or arg == "rleg" then return "rleg" end
        if arg == "b" or arg == "both" then return "both" end
    end

    local function CanTest(ply)
        if not IsValid(ply) then return true end
        if game.SinglePlayer() then return true end
        return (ply.IsSuperAdmin and ply:IsSuperAdmin())
            or (ply.IsAdmin and ply:IsAdmin()) or false
    end

    local function ResolveLegPly(ply)
        if IsValid(ply) then return ply end
        if IsListenServerHost then
            local ok, host = pcall(IsListenServerHost)
            if ok and IsValid(host) then return host end
        end
        return player.GetAll()[1]
    end

    local function RunLegCut(ply, args)
        if not CanTest(ply) then
            return
        end
        ply = ResolveLegPly(ply)
        if not IsValid(ply) then return end
        local org = GetOrg(ply)
        if not org then return end
        local side = ParseSide((args and args[1]) or "")
        if not side then
            return
        end
        local sides = side == "both" and LEG_ORDER or { side }
        for _, s in ipairs(sides) do
            if not org[LEG[s].amputated] then
                SeverLeg(ply, s, nil)
                OnCut(ply, org, s, 1)
            end
        end
    end

    local function RunLegClear(ply)
        if not CanTest(ply) then
            return
        end
        ply = ResolveLegPly(ply)
        if not IsValid(ply) then return end
        local org = GetOrg(ply)
        if org then
            for _, side in ipairs(LEG_ORDER) do
                org[LEG[side].artery] = 0
                RemoveWound(ply, org, side)
            end
        end
        StopForPlayer(ply, true, true)
    end

    concommand.Add("legartery_cut", function(ply, cmd, args) RunLegCut(ply, args) end,
        nil, "Cut one or both leg arteries for testing.")
    concommand.Add("legartery_clear", function(ply) RunLegClear(ply) end,
        nil, "Сбросить состояние артерии ноги для тестирования.")

    net.Receive("ZC_LegTest", function(_, ply)
        local which = net.ReadString()
        local args = net.ReadTable()
        if which == "cut" then
            RunLegCut(ply, args)
        elseif which == "clear" then
            RunLegClear(ply)
        end
    end)

    hook.Add("Org Clear", "ZC_LegArteryOrgClear", function(org)
        if type(org) ~= "table" or not IsValid(org.owner) then return end
        local ply = org.owner
        if not ply:IsPlayer() and hg and hg.RagdollOwner then
            local owner = hg.RagdollOwner(ply)
            if IsValid(owner) then ply = owner end
        end
        if IsValid(ply) and ply:IsPlayer() then
            StopForPlayer(ply, true, true)
            ply.ZC_LastThought = nil
        end
    end)

    local function InstallKickSlow()
        local PLAYER = FindMetaTable("Player")
        if PLAYER.ZC_LegKickSlowWrapped then return true end
        local originalLegAttack = PLAYER.LegAttack
        if not isfunction(originalLegAttack) then return false end

        PLAYER.ZC_LegKickSlowWrapped = true
        PLAYER.LegAttack = function(ply)
            if not IsValid(ply) then return end
            local st = ply.ZC_LegArtery
            local d = st and st.legs and st.legs.rleg
            if not (d and (d.cut or d.shallow)) then
                return originalLegAttack(ply)
            end

            local org = ply.organism
            local stamina = org and org.stamina
            if not stamina then return originalLegAttack(ply) end

            local old = stamina[1]
            local max = tonumber(stamina.max) or 180
            stamina[1] = math.min(tonumber(old) or max, max * 0.05)

            local ok, ret = pcall(originalLegAttack, ply)
            stamina[1] = old

            if not ok then return end
            return ret
        end
        return true
    end

    if not InstallKickSlow() then
        hook.Add("InitPostEntity", "ZC_LegKickSlowInstall", InstallKickSlow)
        timer.Simple(1, InstallKickSlow)
        timer.Simple(3, InstallKickSlow)
    end
end

if CLIENT then
    local cvZCDuck = CreateClientConVar("hg_legartery_zcity_music_duck",
        "0.25", true, false,
        "Ограничение громкости музыки боли ZCity, пока играет OST артерии ноги.")
    local ZCITY_PAIN_TRACKS = {
        breakaleg = true,
        overdose = true,
        final_heartbeat = true,
    }
    local heartTarget = 0
    local heartCurrent = 0
    local heartFadeIn = 4
    local heartFadeOut = 3
    local heartNextBeat = 0

    local panicCh = nil
    local panicWant = false
    local panicVol = 0
    local panicT0 = 0
    local panicVolume = 0.45
    local panicFadeIn = 4
    local panicFadeOut = 3
    local panicRetryAt = 0
    local panicFallback = false
    local panicFallbackPath = nil
    local panicFallbackStep = 0
    local panicFallbackNext = 0

    local PANIC_CANDIDATES = {
        "sound/" .. SOUND_ROOT .. "/music/leg.mp3",
        "sound/" .. SOUND_ROOT .. "/music/panic.mp3",
    }
    local HEART_PATH = SOUND_ROOT .. "/music/heartbeat.wav"

    local function ResolveMusicPath()
        for _, path in ipairs(PANIC_CANDIDATES) do
            if file.Exists(path, "GAME") then return path end
        end
        return nil
    end

    local function StopFallback()
        if not panicFallback then return end
        local ply = LocalPlayer()
        if IsValid(ply) and panicFallbackPath then
            pcall(ply.StopSound, ply, panicFallbackPath)
        end
        panicFallback = false
        panicFallbackPath = nil
        panicFallbackStep = 0
        panicFallbackNext = 0
    end

    local function StopPanicNow()
        if IsValid(panicCh) then pcall(panicCh.Stop, panicCh) end
        StopFallback()
        panicCh = nil
        panicWant = false
        panicVol = 0
    end

    local function EmitFallbackVolume(vol)
        local ply = LocalPlayer()
        if not IsValid(ply) or not panicFallbackPath then return end
        pcall(ply.StopSound, ply, panicFallbackPath)
        pcall(ply.EmitSound, ply, panicFallbackPath, 75, 100,
            Clamp(vol, 0, 1), CHAN_STATIC)
    end

    local function StartPanicFallback(path)
        StopFallback()
        panicFallback = true
        panicFallbackPath = (path or PANIC_CANDIDATES[1]):gsub("^sound/", "")
        panicFallbackStep = 0
        panicFallbackNext = CurTime() + 0.7
        EmitFallbackVolume(0.12)
    end

    local function StartPanicFile()
        if not panicWant or panicFallback then return end
        local path = ResolveMusicPath()
        if not path then
            StartPanicFallback(PANIC_CANDIDATES[1])
            return
        end
        if not sound or not sound.PlayFile then
            StartPanicFallback(path)
            return
        end
        sound.PlayFile(path, "noplay", function(ch)
            if not IsValid(ch) then
                panicCh = nil
                StartPanicFallback(path)
                return
            end
            if not panicWant then
                pcall(ch.Stop, ch)
                return
            end
            panicCh = ch
            pcall(ch.SetLooping, ch, true)
            pcall(ch.SetVolume, ch, math.max(panicVol, 0) * panicVolume)
            ch:Play()
        end)
    end

    local function SoftStop()
        heartTarget = 0
        heartCurrent = 0
        heartNextBeat = 0
        panicWant = false
    end

    local function StopEverything()
        SoftStop()
        StopPanicNow()
    end

    net.Receive(NET_HEART, function()
        local on = net.ReadBool()
        local volume = net.ReadFloat()
        local fadeIn = net.ReadFloat()
        local fadeOut = net.ReadFloat()

        heartFadeIn = math.max(0, fadeIn or 0)
        heartFadeOut = math.max(0, fadeOut or 0)

        if on then
            heartTarget = Clamp(volume or 0, 0, 1)
            if heartTarget > 0 and heartCurrent <= 0 then
                heartNextBeat = 0
            end
        else
            heartTarget = 0
        end
    end)

    net.Receive(NET_PANIC, function()
        local on = net.ReadBool()
        local volume = net.ReadFloat()
        local fadeIn = net.ReadFloat()
        local fadeOut = net.ReadFloat()

        panicVolume = math.max(Clamp(volume or 0, 0, 1), 1)
        panicFadeIn = math.max(0.001, fadeIn or 4)
        panicFadeOut = math.max(0.001, fadeOut or 3)

        if on then
            if panicWant and IsValid(panicCh) then return end
            StopPanicNow()
            panicWant = true
            panicT0 = CurTime()
            panicVol = 0.25
            StartPanicFile()
        else
            panicWant = false
        end
    end)

    net.Receive(NET_STOP, function()
        SoftStop()
    end)

    hook.Add("Think", "ZC_LegArteryHeart", function()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() then
            heartTarget = 0
            heartCurrent = 0
            heartNextBeat = 0
            return
        end

        local dt = FrameTime()
        local fade = heartTarget > heartCurrent and heartFadeIn or heartFadeOut
        local speed = fade and fade > 0 and (1 / fade) or 4
        heartCurrent = Clamp(heartCurrent + (heartTarget > heartCurrent and
            dt * speed or -dt * speed), 0, 1)

        local now = CurTime()
        if heartCurrent > 0.012 and now >= heartNextBeat then
            pcall(EmitSound, HEART_PATH, ply:GetPos(), 55, 100,
                Clamp(heartCurrent, 0, 1), CHAN_AUTO)
            heartNextBeat = now + 1.15
        end

        if heartCurrent <= 0.012 and heartTarget <= 0 then
            heartCurrent = 0
            heartNextBeat = 0
        end
    end)

    hook.Add("Think", "ZC_LegArteryPanicFade", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then
            StopPanicNow()
            return
        end
        if not ply:Alive() then
            panicWant = false
        end

        if panicFallback then
            if not panicWant then
                StopFallback()
                return
            end
            local now = CurTime()
            if now >= panicFallbackNext and panicFallbackStep < 4 then
                panicFallbackStep = panicFallbackStep + 1
                local t = panicFallbackStep / 4
                EmitFallbackVolume(0.12 + (panicVolume - 0.12) * t)
                panicFallbackNext = now + 0.7
            end
            return
        end

        local ch = panicCh
        if not IsValid(ch) then
            if panicWant then
                if CurTime() >= panicRetryAt then
                    panicRetryAt = CurTime() + 1
                    StartPanicFile()
                end
            else
                panicVol = 0
            end
            return
        end
        panicRetryAt = 0

        if panicWant then
            local t = math.min(1, (CurTime() - panicT0) / panicFadeIn)
            panicVol = 0.25 + 0.75 * t
        else
            panicVol = panicVol - FrameTime() / panicFadeOut
            if panicVol <= 0 then
                StopPanicNow()
                return
            end
        end

        pcall(ch.SetVolume, ch, math.max(panicVol, 0) * panicVolume)
    end)

    timer.Simple(0, function()
        hook.Add("Think", "ZC_LegArteryDuckZCityMusic", function()
            if not panicWant and panicVol <= 0 then return end
            local dm = hg and hg.DynamicMusicV2 and hg.DynamicMusicV2.Player
            if not dm then return end
            if not ZCITY_PAIN_TRACKS[dm.CurrentTrack] then return end
            local cap = math.Clamp(cvZCDuck:GetFloat(), 0, 1)
            local layers = dm.Layers
            if not layers then return end
            for i = 1, #layers do
                local ch = layers[i] and layers[i][2]
                if IsValid(ch) and ch.GetVolume then
                    local v = ch:GetVolume()
                    if v and v > cap then pcall(ch.SetVolume, ch, cap) end
                end
            end
        end)
    end)

    hook.Add("PlayerSpawn", "ZC_LegArteryClientSpawn", function(ply)
        if ply == LocalPlayer() then StopEverything() end
    end)
    hook.Add("PlayerDeath", "ZC_LegArteryClientDeath", function(ply)
        if ply == LocalPlayer() then SoftStop() end
    end)
    hook.Add("PlayerSilentDeath", "ZC_LegArteryClientSilentDeath", function(ply)
        if ply == LocalPlayer() then SoftStop() end
    end)

    local function ForwardLeg(cmd, args)
        net.Start("ZC_LegTest")
        net.WriteString(cmd)
        net.WriteTable(args or {})
        net.SendToServer()
    end
    concommand.Add("legartery_cut", function(_, _, args) ForwardLeg("cut", args) end)
    concommand.Add("legartery_clear", function() ForwardLeg("clear", {}) end)
end
