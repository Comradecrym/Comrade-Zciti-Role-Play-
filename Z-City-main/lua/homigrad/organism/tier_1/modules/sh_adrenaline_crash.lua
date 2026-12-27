hg.organism.module = hg.organism.module or {}
hg.organism.module.adrenalinecrash = {}
local module = hg.organism.module.adrenalinecrash
local CRASH_TRIGGER_HIGH = 2.5
local CRASH_TRIGGER_LOW  = 0.5
local CRASH_DURATION_MIN = 45
local CRASH_DURATION_MAX = 90
local CRASH_PAIN_MUL_MIN = 1.4
local CRASH_PAIN_MUL_MAX = 2.4
local CRASH_DIZZY_MAX  = 4.5
local CRASH_DIZZY_RATE = 0.35
local CRASH_TEMP_DROP_MIN = 0.3
local CRASH_TEMP_DROP_MAX = 0.8
local CRASH_STAMINA_DRAIN = 8.0
local CRASH_SATIETY_DRAIN = 0.05
local CRASH_HUNGER_ADD    = 0.02
local crashMessages = {
    "Я чувствую... опустошение...",
    "Руки не перестают дрожать.",
    "Не могу... перестать... дрожать.",
    "Ноги как желе... едва стою.",
    "Зубы стучат... Ничего не могу поделать.",
    "Всё дрожит... даже зрение.",
    "Всё тело дрожит...",
    "Не могу держать руки неподвижно...",
    "Сердце не замедляется...",
    "Надо отдышаться...",
    "Задыхаюсь, будто пробежал марафон...",
    "Грудь колотится...",
    "Не могу вдохнуть полной грудью...",
    "Каждый вдох даётся с трудом...",
    "Сердце всё ещё колотится...",
    "I feel cold and clammy...",
    "Я весь в поту... и замерзаю...",
    "Кожа как лёд...",
    "I'm sweating...",
    "Why is it so cold all of a sudden...?",
    "I can't stop shivering...",
    "I feel sick to my stomach...",
    "Кажется, меня сейчас вырвет...",
    "Живот выворачивает...",
    "Всё на вкус как медь...",
    "Чувствую, что меня сейчас вырвет...",
    "Во рту ужасный вкус...",
    "Голова кружится...",
    "Комната не перестаёт крениться...",
    "Ни на чём не могу сосредоточиться...",
    "Всё размыто...",
    "У меня кружится голова...",
    "Мысли путаются...",
    "Просто хочу лечь...",
    "Прилив прошёл... и всё болит.",
    "Трясёт, как безумного... едва стою.",
    "Тело как свинец...",
    "Надо сесть, пока не упал...",
    "Вся энергия просто... ушла...",
    "Не могу держать глаза открытыми...",
    "Каждая мышца ноет...",
    "Всё болит... сразу...",
    "Почему так всё болит...?",
    "Ощущение, будто меня сбил грузовик...",
    "Суставы кричат...",
    "Даже дышать больно...",
    "Со мной что-то не так...",
    "Это ненормально... это неправильно...",
    "Чувствую, что сейчас умру...",
    "Со мной всё будет в порядке...?",
}
module[1] = function(org)
    org.adrenalineCrash         = false
    org.adrenalineCrashEnd      = 0
    org.adrenalineCrashStart    = 0
    org.adrenalineCrashPeak     = 0
    org.adrenalineCrashMul      = 1
    org.adrenalineCrashDizzy    = 0
    org.adrenalineWasHigh       = false
    org.adrenalineCrashPhraseCD = 0
    org.adrenalinePostCrashEnd  = 0
    org.lastNormalVomit         = 0
    org.wantsToVomitBile        = 0
end
if SERVER then
    util.AddNetworkString("AdrenalineCrash")
    local function sendCrash(ply, duration, mul, intensity)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        net.Start("AdrenalineCrash")
        net.WriteFloat(duration  or 0)
        net.WriteFloat(mul       or 0)
        net.WriteFloat(intensity or 0)
        net.Send(ply)
    end
    local function safeNotify(ply, msg, clr)
        if not IsValid(ply) or not ply.Notify then return end
        ply:Notify(msg, 1, "adrenaline_crash", 4, nil, clr)
    end
    module[2] = function(owner, org, timeValue)
        if not IsValid(owner) or not owner:IsPlayer() then return end
        local now = CurTime()
        if not org.alive then
            if org.adrenalineCrash then
                org.adrenalineCrash = false
                sendCrash(owner, 0, 0, 0)
            end
            return
        end
        if org.wantToVomit and org.wantToVomit > 0 and (org.internalBleed or 0) <= 1 and (org.pneumothorax or 0) <= 0 then
            org.wantToVomit = 0
        end
        local adrenaline = org.adrenaline or 0
        if adrenaline > CRASH_TRIGGER_HIGH then
            org.adrenalineWasHigh    = true
            org.adrenalineCrashPeak  = math.max(org.adrenalineCrashPeak or 0, adrenaline)
        end
        if org.adrenalineWasHigh and adrenaline < CRASH_TRIGGER_LOW and not org.adrenalineCrash then
            org.adrenalineCrash      = true
            org.adrenalineCrashStart = now
            local peak        = org.adrenalineCrashPeak or CRASH_TRIGGER_HIGH
            local peakFactor  = math.Clamp((peak - CRASH_TRIGGER_HIGH) / 2.5, 0, 1)
            local duration = Lerp(peakFactor, CRASH_DURATION_MIN, CRASH_DURATION_MAX)
            local painMul  = Lerp(peakFactor, CRASH_PAIN_MUL_MIN, CRASH_PAIN_MUL_MAX)
            org.adrenalineCrashEnd      = now + duration
            org.adrenalineCrashMul      = painMul
            org.adrenalineCrashDizzy    = 0
            org.adrenalineWasHigh       = false
            org.adrenalineCrashPhraseCD = now + 5
            sendCrash(owner, duration, painMul, peakFactor)
            if not org.otrub then
                safeNotify(owner, crashMessages[math.random(#crashMessages)])
            end
        end
        if org.adrenalineCrash and now >= org.adrenalineCrashEnd then
            org.adrenalineCrash      = false
            org.adrenalineCrashEnd   = 0
            org.adrenalineCrashStart = 0
            org.adrenalineCrashPeak  = 0
            org.adrenalineCrashMul   = 1
            org.adrenalineCrashDizzy = 0
            org.adrenalinePostCrashEnd = now + 45
            sendCrash(owner, 0, 0, 0)
            return
        end
        if org.adrenalineCrash then
            local elapsed   = now - org.adrenalineCrashStart
            local remaining = org.adrenalineCrashEnd - now
            local ramp = math.Clamp(elapsed / 2, 0, 1) * math.Clamp(remaining / 5, 0, 1)
            local targetPain = Lerp(org.adrenalineCrashMul - 1, 25, 45) * ramp
            if (org.avgpain or 0) < targetPain then
                org.avgpain = math.Approach(org.avgpain or 0, targetPain, timeValue * 15)
            end
            org.fearadd = math.max(org.fearadd or 0, 0.25 * ramp)
            org.adrenalineCrashDizzy = math.min(
                (org.adrenalineCrashDizzy or 0) + (timeValue * CRASH_DIZZY_RATE * ramp),
                CRASH_DIZZY_MAX
            )
            if (org.disorientation or 0) < org.adrenalineCrashDizzy then
                org.disorientation = math.Approach(org.disorientation, org.adrenalineCrashDizzy, timeValue * 2)
            end
            local tempDrop = Lerp((org.adrenalineCrashMul - 1), CRASH_TEMP_DROP_MIN, CRASH_TEMP_DROP_MAX) * ramp
            local targetTemp = 36.7 - tempDrop
            if (org.temperature or 36.7) > targetTemp then
                org.temperature = math.Approach(org.temperature, targetTemp, timeValue * 0.15)
            end
if not org.vomitInThroat and not org.bileInThroat then
    org.wantsToVomitBile = (org.wantsToVomitBile or 0) + timeValue * 0.05 * ramp
end
            if org.satiety and org.satiety > 0 then
                org.satiety = math.max(org.satiety - CRASH_SATIETY_DRAIN * timeValue, 0)
            end
            org.hungry = math.min((org.hungry or 0) + timeValue * CRASH_HUNGER_ADD, 100)
            if org.stamina and org.stamina[1] then
                org.stamina[1] = math.max(org.stamina[1] - timeValue * CRASH_STAMINA_DRAIN * ramp, 0)
            end
            if now >= (org.adrenalineCrashPhraseCD or 0) and not org.otrub then
                if math.random(3) == 1 then
                    safeNotify(owner, crashMessages[math.random(#crashMessages)])
                end
                org.adrenalineCrashPhraseCD = now + 12
            end
        end
        if (org.adrenalinePostCrashEnd or 0) > now and not org.adrenalineCrash then
            if org.stamina and org.stamina[1] and math.random(3) == 1 then
                org.stamina[1] = math.max(org.stamina[1] - timeValue * 2, 0)
            end
            org.fearadd = math.max(org.fearadd or 0, 0.05)
        end
    end
    hook.Add("Player_Death", "AdrenalineCrash", function(ply)
        if not IsValid(ply) then return end
        local org = ply.organism
        if org and org.adrenalineCrash then
            org.adrenalineCrash      = false
            org.adrenalineCrashEnd   = 0
            org.adrenalineCrashStart = 0
            org.adrenalineCrashPeak  = 0
            org.adrenalineCrashMul   = 1
            org.adrenalineCrashDizzy = 0
            sendCrash(ply, 0, 0, 0)
        end
    end)
else
    local crashEnd        = 0
    local crashMul        = 0
    local crashIntensity  = 0
    local nextTremorPunch = 0
    local nextFaintPunch  = 0
    local vignetteMat = Material("effects/shaders/zb_vignette")
    net.Receive("AdrenalineCrash", function()
        local duration  = net.ReadFloat()
        local mul       = net.ReadFloat()
        local intensity = net.ReadFloat()
        if duration > 0 then
            crashEnd        = CurTime() + duration
            crashMul        = mul
            crashIntensity  = math.Clamp(intensity, 0, 1)
            nextTremorPunch = CurTime()
        else
            crashEnd       = 0
            crashMul       = 0
            crashIntensity = 0
        end
    end)
    hook.Add("Think", "AdrenalineCrashTremor", function()
        if not IsValid(lply) or not lply:Alive() then return end
        if CurTime() >= crashEnd then return end
        local fade      = math.Clamp((crashEnd - CurTime()) / 10, 0, 1)
        local intensity = math.Clamp(crashMul - 1, 0.1, 1) * fade
        if CurTime() >= nextTremorPunch then
            nextTremorPunch = CurTime() + math.Rand(0.25, 0.5)
            ViewPunch(Angle(
                math.abs(math.Rand(-0.2, 0.3)),
                math.Rand(-0.4, 0.4),
                math.Rand(-0.3, 0.3)
            ) * intensity * 1.2)
        end
        if CurTime() >= nextFaintPunch then
            nextFaintPunch = CurTime() + math.Rand(4, 9)
            if math.random(100) < 25 + crashIntensity * 25 then
                ViewPunch(Angle(
                    math.Rand(2, 4) * intensity,
                    math.Rand(-1.5, 1.5) * intensity,
                    math.Rand(-3, 3) * intensity
                ))
            end
        end
    end)
    hook.Add("Post Post Processing", "AdrenalineCrashVisuals", function()
        if not IsValid(lply) or not lply:Alive() then return end
        if CurTime() >= crashEnd then return end
        local fade      = math.Clamp((crashEnd - CurTime()) / 10, 0, 1)
        local intensity = math.Clamp(crashMul - 1, 0.1, 1) * fade
        local pulse = 1 + math.sin(CurTime() * (6 + crashIntensity * 3)) * 0.18 * intensity
        render.UpdateScreenEffectTexture()
        vignetteMat:SetFloat("$c2_x", CurTime() + 10000)
        vignetteMat:SetFloat("$c0_z", math.Clamp(intensity * 0.35 * pulse, 0, 1.1))
        vignetteMat:SetFloat("$c1_y", math.Clamp(intensity * 0.9 * pulse, 0, 2.0))
        render.SetMaterial(vignetteMat)
        render.DrawScreenQuad()
        local gray = math.Clamp(intensity * 0.2, 0, 1)
        DrawColorModify({
            ["$pp_colour_addr"]       = 0.02 * gray,
            ["$pp_colour_addg"]       = 0.02 * gray,
            ["$pp_colour_addb"]       = 0.04 * gray,
            ["$pp_colour_brightness"] = -0.02 * gray,
            ["$pp_colour_contrast"]   = 1 - 0.04 * gray,
            ["$pp_colour_colour"]     = 1 - 0.15 * gray,
            ["$pp_colour_mulr"]       = 0,
            ["$pp_colour_mulg"]       = 0,
            ["$pp_colour_mulb"]       = 0,
        })
    end)
end
if SERVER then
    hook.Add("Org Clear", "AdrenalineCrash", function(org)
        module[1](org)
    end)
    hook.Add("Org Think", "AdrenalineCrash", function(owner, org, timeValue)
        module[2](owner, org, timeValue)
    end)
end