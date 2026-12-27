--[[
    Машина состояний.

    Решает, какие мышцы напряжены в данный момент. Никаких сил и векторов —
    только целевая активация для каждой мышцы от 0 до 1. Физику делает
    sv_motor.lua.

    Состояния и их реальные прототипы:

      tonic       — тоническая фаза генерализованного приступа.
                    Все мышцы в одновременном сокращении, туловище и
                    конечности разгибаются, дыхание останавливается.
                    Именно ко-контракция антагонистов ломает позвонки.

      clonic      — клоническая фаза. Те же мышцы сокращаются ритмично,
                    частота падает с 3 до 1 Гц, амплитуда затухает.

      postictal   — постприступный период. Мышцы вялые, АТФ истрачен.

      tetany      — гипокальциемическая тетания. Карпопедальный спазм:
                    кисти сведены, пальцы приведены, локти согнуты.

      cramp       — мышечная судорога. Одна мышца на максимуме,
                    антагонист молчит. Снимается растяжением.

      contracture — АТФ ниже порога, мышца физически не может расслабиться.

      decorticate — поражение выше красного ядра. Руки согнуты, ноги разогнуты.

      decerebrate — поражение ниже красного ядра. Руки и ноги разогнуты.
]]

hg = hg or {}
local R = hg.realspasm
R.Tag("sv_states")
local cfg = R.cfg

-- ---------------------------------------------------------------------
--  Число из аксессора, гарантированно числовое.
--
--  Ошибка "attempt to compare table with number" возникала потому, что
--  R.Org* возвращала таблицу: рядом лежала вторая копия sh_defs.lua и
--  побеждала её версия функции. Сравнение "table < number" роняло тик.
--
--  Здесь приводим к числу на месте вызова, поэтому упасть невозможно.
--  Первый такой случай печатается один раз — это не маскировка, а
--  сообщение о том, что установка испорчена.
-- ---------------------------------------------------------------------

local orgWarned = {}

local ORG_DEFAULT = {
    OrgStamina       = 1,
    OrgBlood         = 1,
    OrgO2            = 1,
    OrgBrain         = 0,
    OrgSkull         = 0,
    OrgConsciousness = 1,
    OrgTemp          = 36.7,
}

local function orgNum(fn, org, name)
    local default = ORG_DEFAULT[name] or 0
    local v

    if isfunction(fn) then
        v = tonumber(fn(org))
    end

    if v == nil then
        if not orgWarned[name] then
            orgWarned[name] = true
            print("[RealSpasm] " .. name .. " вернула не число, подставлено "
                .. tostring(default) .. ". Вероятно, рядом лежит вторая копия sh_defs.lua.")
        end
        return default
    end

    return v
end


local clamp = math.Clamp
local rand  = math.Rand

-- ---------------------------------------------------------------------
--  Целевые активации
-- ---------------------------------------------------------------------

local function reset(s)
    for i = 1, #R.joints do
        local j = R.joints[i]
        s.target[j.flexor]   = 0
        s.target[j.extensor] = 0
    end
end

local function set(s, jointName, flex, ext)
    local j = R.JointByName(jointName)
    if not j then return end
    s.target[j.flexor]   = clamp(flex or 0, 0, 1)
    s.target[j.extensor] = clamp(ext  or 0, 0, 1)
end

-- применить ко всем суставам сразу
local function all(s, flex, ext)
    for i = 1, #R.joints do
        local j = R.joints[i]
        s.target[j.flexor]   = clamp(flex, 0, 1)
        s.target[j.extensor] = clamp(ext, 0, 1)
    end
end

-- ---------------------------------------------------------------------
--  Переходы
-- ---------------------------------------------------------------------

local function enter(s, state, duration)
    s.state      = state
    s.stateStart = CurTime()
    s.stateEnd   = duration and (CurTime() + duration) or 0
    s.burstPhase = 0
    s.burstFreq  = 3
    s.amp        = 1
end

function R.EndState(org)
    local s = org.rs
    if not s then return end

    s.state      = nil
    s.stateStart = 0
    s.stateEnd   = 0
    s.crampJoint = nil
    reset(s)
end

local function beginSeizure(org, s)
    local tonic = rand(cfg.tonicTime[1], cfg.tonicTime[2])
    enter(s, "tonic", tonic)
    s.seizureTotal = tonic + rand(cfg.clonicTime[1], cfg.clonicTime[2])

    R.OnSeizureStart(org)
end

local function stopSeizure(org, s)
    enter(s, "postictal", rand(cfg.postictalTime[1], cfg.postictalTime[2]))
    R.OnSeizureEnd(org)
end

-- ---------------------------------------------------------------------
--  Расчёт целей по состоянию
-- ---------------------------------------------------------------------

local function computeTonic(s)
    -- ко-контракция: разгибатели туловища и ног на максимуме,
    -- сгибатели не молчат — поэтому сустав жёстко фиксируется.
    all(s, 0.12, 1.00)

    set(s, "shoulderL", 0.45, 0.90)
    set(s, "shoulderR", 0.45, 0.90)
    set(s, "elbowL",    0.35, 0.95)
    set(s, "elbowR",    0.35, 0.95)
    set(s, "wristL",    0.30, 0.85)
    set(s, "wristR",    0.30, 0.85)
    set(s, "head",      0.20, 0.80)
    set(s, "spine",     0.15, 0.90)
end

local function computeClonic(s, dt)
    local now = CurTime()
    local total = math.max(s.stateEnd - s.stateStart, 0.001)
    local progress = clamp((now - s.stateStart) / total, 0, 1)

    -- частота падает с 3 до 1 Гц, амплитуда тоже
    s.burstFreq = 3.0 - 2.0 * progress
    s.amp       = 1.0 - 0.75 * progress

    s.burstPhase = s.burstPhase + dt * s.burstFreq
    local on = (s.burstPhase % 1) < 0.45

    local a = s.amp

    if on then
        all(s, 1.00 * a, 0.05)
        set(s, "spine", 0.85 * a, 0.10)
        set(s, "head",  0.70 * a, 0.10)
    else
        all(s, 0.05, 1.00 * a)
        set(s, "spine", 0.10, 0.85 * a)
        set(s, "head",  0.10, 0.70 * a)
    end
end

local function computeTetany(s)
    -- карпопедальный спазм: кисть сведена, пальцы приведены,
    -- предплечье согнуто. Ноги почти не вовлечены.
    all(s, 0.10, 0.10)

    set(s, "wristL",    1.00, 0.02)
    set(s, "wristR",    1.00, 0.02)
    set(s, "elbowL",    0.85, 0.10)
    set(s, "elbowR",    0.85, 0.10)
    set(s, "shoulderL", 0.45, 0.15)
    set(s, "shoulderR", 0.45, 0.15)
    set(s, "spine",     0.25, 0.05)
end

local function computeCramp(s)
    all(s, 0.03, 0.03)

    local j = s.crampJoint and R.JointByName(s.crampJoint)
    if j then
        -- одна мышца на максимуме, антагонист молчит: конечность
        -- уходит в крайнее укороченное положение
        if s.debugForce == -1 then
            s.target[j.flexor]   = 0.02
            s.target[j.extensor] = 1.00
        else
            s.target[j.flexor]   = 1.00
            s.target[j.extensor] = 0.02
        end
    end
end

local function computePosturing(s, armsFlex, armsExt, legsExt)
    all(s, 0.05, legsExt)

    set(s, "shoulderL", armsFlex, armsExt)
    set(s, "shoulderR", armsFlex, armsExt)
    set(s, "elbowL",    armsFlex, armsExt)
    set(s, "elbowR",    armsFlex, armsExt)
    set(s, "wristL",    armsFlex * 0.6, armsExt * 0.6)
    set(s, "wristR",    armsFlex * 0.6, armsExt * 0.6)
    set(s, "spine",     0.10, 0.80)
    set(s, "head",      0.10, 0.60)
end

-- ---------------------------------------------------------------------
--  Выбор сустава для судороги
--  Самая частая в жизни — икроножная, поэтому вес у неё выше.
-- ---------------------------------------------------------------------

local CRAMP_WEIGHTS = {
    { name = "kneeL", weight = 5 },
    { name = "kneeR", weight = 5 },
    { name = "hipL",  weight = 2 },
    { name = "hipR",  weight = 2 },
    { name = "wristL",weight = 1 },
    { name = "wristR",weight = 1 },
    { name = "spine", weight = 1 },
}

local function pickCrampJoint()
    local total = 0
    for i = 1, #CRAMP_WEIGHTS do total = total + CRAMP_WEIGHTS[i].weight end

    local r = rand(0, total)
    for i = 1, #CRAMP_WEIGHTS do
        r = r - CRAMP_WEIGHTS[i].weight
        if r <= 0 then return CRAMP_WEIGHTS[i].name end
    end
    return "kneeL"
end

R.pickCrampJoint = pickCrampJoint

-- ---------------------------------------------------------------------
--  Риск мышечной судороги
--
--  Складывается из трёх причин, и все три периферические:
--    плохая закачка кальция в ретикулум (усталость, обезвоживание)
--    низкий магний (мембрана нестабильна)
--    низкий кальций крови (порог деполяризации снижен)
--  Плюс истощение запаса сил, которое усиливает первые две.
-- ---------------------------------------------------------------------

local function crampRisk(org, s)
    local stam = orgNum(R.OrgStamina, org, "OrgStamina")

    local risk = (1 - (s.caReuptake or 1)) * 1.2
    risk = risk + math.max(0, cfg.mgLow - (s.mg or cfg.mgBase)) * 1.5
    risk = risk + math.max(0, cfg.caTetany - (s.ca or cfg.caBase)) * 0.8

    if stam < 0.30 then
        risk = risk + 0.40
    elseif stam < 0.50 then
        risk = risk + 0.15
    end

    return risk
end

R.crampRisk = crampRisk

-- ---------------------------------------------------------------------
--  Шаг машины состояний
-- ---------------------------------------------------------------------

function R.StepState(org, dt)
    local s = R.Init(org)
    if not s then return end

    local now     = CurTime()

    -- Мгновенный drive и сглаженный — разные вещи.
    -- Сглаженный нужен для HUD, но для запуска и остановки приступа
    -- берём мгновенный: иначе на первых тиках он ещё не дотягивает
    -- до порога, ветка позы срабатывает раньше, и человек с тяжёлой
    -- травмой мозга получает позу вместо приступа навсегда.
    local drvRaw    = s.drive or 0
    local drvSmooth = s.driveSmooth or drvRaw

    -- ---------------- завершение по времени ----------------

    if s.state == "tonic" and now >= s.stateEnd then
        enter(s, "clonic", rand(cfg.clonicTime[1], cfg.clonicTime[2]))
    elseif s.state == "postictal" and now >= s.stateEnd then
        R.EndState(org)
    elseif s.state == "cramp" then
        if now >= s.stateEnd or (s.stretch or 0) > 1.2 then
            R.EndState(org)
        end
    end

    -- ---------------- препарат прервал приступ ----------------
    -- Мидазолам и диазепам поднимают торможение. Как только drive
    -- падает заметно ниже порога, приступ рвётся.

    if (s.state == "tonic" or s.state == "clonic")
        and drvRaw < cfg.excThreshold - 0.25 then
        stopSeizure(org, s)
    end

    -- ---------------- выход из стойких состояний ----------------

    if s.state == "decorticate" and orgNum(R.OrgBrain, org, "OrgBrain") < 0.10 then
        R.EndState(org)
    elseif s.state == "decerebrate" and orgNum(R.OrgBrain, org, "OrgBrain") < 0.40 then
        R.EndState(org)
    elseif s.state == "contracture" and s.atp > cfg.atpContracture + 0.10 then
        R.EndState(org)
    end

    -- ---------------- запуск нового ----------------

    if not s.state then
        if drvRaw >= cfg.excThreshold and orgNum(R.OrgConsciousness, org, "OrgConsciousness") > 0.10 then
            beginSeizure(org, s)
        elseif s.ca < cfg.caTetany and orgNum(R.OrgConsciousness, org, "OrgConsciousness") > 0.10 then
            enter(s, "tetany", 0)
        elseif s.atp < cfg.atpContracture then
            enter(s, "contracture", 0)
        elseif orgNum(R.OrgBrain, org, "OrgBrain") >= 0.45 then
            enter(s, "decerebrate", 0)
        elseif orgNum(R.OrgBrain, org, "OrgBrain") >= 0.12 then
            enter(s, "decorticate", 0)
        else
            -- Мышечная судорога периферическая: она зависит от состояния
            -- самой мышцы (закачка кальция, магний, истощение), а не от
            -- возбуждения ЦНС. Приступ и судорога — разные механизмы.
            local risk = crampRisk(org, s)
            local chance = clamp((risk - 0.6) * 0.15, 0, 0.5)

            if chance > 0 and rand(0, 1) < chance * dt then
                s.crampJoint = pickCrampJoint()
                enter(s, "cramp", rand(cfg.crampTime[1], cfg.crampTime[2]))
            end
        end
    end

    -- ---------------- цели ----------------

    reset(s)

    local st = s.state

    if st == "tonic" then
        computeTonic(s)
    elseif st == "clonic" then
        computeClonic(s, dt)
    elseif st == "tetany" then
        computeTetany(s)
    elseif st == "cramp" then
        computeCramp(s)
    elseif st == "contracture" then
        -- цель не трогаем: что было сокращено, то и осталось зафиксированным
        for name, v in pairs(s.act) do s.target[name] = v end
    elseif st == "decorticate" then
        computePosturing(s, 1.00, 0.10, 1.00)
    elseif st == "decerebrate" then
        computePosturing(s, 0.05, 1.00, 1.00)
    elseif st == "postictal" then
        all(s, 0, 0)
    end

    -- тетания держится, пока кальций не поднимется
    if st == "tetany" and s.ca >= cfg.caTetany + 0.05 then
        R.EndState(org)
    end
end

return R
