--[[
    Физиология организма.

    Считает четыре вещи, которые в реальности и определяют, будет спазм или нет:

      1. Мембранная возбудимость нерва — зависит от Ca, Mg, K, Na в крови.
         Мало кальция или магния — мембрана деполяризуется самопроизвольно,
         нерв стреляет без команды. Это тетания.

      2. Возбуждение минус торможение в ЦНС (drive). Приступ начинается,
         когда возбуждение перевешивает торможение. Торможение поднимают
         бензодиазепины, возбуждение — травма мозга, гипоксия, жар,
         нехватка АТФ, электролитные сдвиги.

      3. Эффективность закачки кальция обратно в саркоплазматический
         ретикулум (caReuptake). Усталая мышца закачивает плохо, кальций
         задерживается в цитоплазме — мышца не расслабляется. Это судорога.

      4. Запас АТФ. Без АТФ головка миозина не отрывается от актина.
         Это контрактура и, в пределе, трупное окоченение.

    ВАЖНО о полях организма.
    org.stamina и org.o2 в Z-City — таблицы, а org.blood хранится
    в миллилитрах (норма 5000). Поэтому здесь нигде нет прямого обращения
    к полям: только через R.OrgStamina / R.OrgBlood / R.OrgO2 и т.д.
]]

hg = hg or {}
local R = hg.realspasm
R.Tag("sv_physiology")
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

-- ---------------------------------------------------------------------
--  Инициализация
-- ---------------------------------------------------------------------

--[[
    Состояние организма: создание и ВОССТАНОВЛЕНИЕ.

    Ключевое: org.rs живёт столько же, сколько организм. Если аддон
    обновили, а состояние осталось от прошлой версии, в нём может не быть
    полей drugs, act, target или числовых atp/ca. Прежняя версия Init
    возвращала такую таблицу как есть, и тик падал на pairs(nil) или на
    арифметике с nil. Ошибка при этом указывает на строку в sv_physiology
    и переживает любую замену файлов — потому что лечит надо состояние,
    а не файл.

    Поэтому здесь не "вернуть как есть", а проверка схемы: чего нет —
    создаём, что не того типа — приводим. Быстрый путь через метку версии,
    чтобы не делать это каждый тик.
]]

local SCHEMA = 4

local NUM_DEFAULTS = {
    ca         = cfg.caBase,
    mg         = cfg.mgBase,
    k          = 4.2,
    na         = 140,
    atp        = cfg.atpBase,
    caReuptake = 1,
    excitation = 0,
    inhibition = 0,
    drive      = 0,
    driveSmooth = 0,
    fever      = 0,
    stateStart = 0,
    stateEnd   = 0,
    burstPhase = 0,
    burstFreq  = 3,
    amp        = 1,
    stretch    = 0,
}

local schemaWarned = false

local function repairDrugs(s)
    for id, d in pairs(s.drugs) do
        if not istable(d) then
            s.drugs[id] = nil
        else
            local conc = tonumber(d.conc)

            if conc == nil or conc ~= conc then
                s.drugs[id] = nil
            else
                d.conc     = conc
                d.t        = tonumber(d.t) or 0
                d.halfLife = tonumber(d.halfLife) or 60
                d.onset    = tonumber(d.onset) or 0
            end
        end
    end
end

function R.Init(org)
    if not istable(org) then return end

    local s = org.rs

    -- быстрый путь: состояние уже этой схемы
    if istable(s) and s.__schema == SCHEMA then
        return s
    end

    local fresh = not istable(s)
    if fresh then
        s = {}
        org.rs = s
    end

    local fixed = 0

    for name, def in pairs(NUM_DEFAULTS) do
        local v = tonumber(s[name])

        if v == nil or v ~= v then
            s[name] = def
            if not fresh then fixed = fixed + 1 end
        else
            s[name] = v
        end
    end

    if not istable(s.drugs)  then s.drugs  = {}; if not fresh then fixed = fixed + 1 end end
    if not istable(s.act)    then s.act    = {}; if not fresh then fixed = fixed + 1 end end
    if not istable(s.target) then s.target = {}; if not fresh then fixed = fixed + 1 end end

    if type(s.state) ~= "string" and s.state ~= nil then
        s.state = nil
    end

    if s.owned == nil then s.owned = false end

    repairDrugs(s)

    for k, v in pairs(s.act) do
        local n = tonumber(v)

        if n == nil or n ~= n then
            s.act[k] = nil
        else
            s.act[k] = n
        end
    end

    s.__schema = SCHEMA

    -- сообщаем один раз: значит на сервере жило старое состояние
    if fixed > 0 and not schemaWarned then
        schemaWarned = true
        print("[RealSpasm] состояние организма было от прошлой сборки, "
            .. "восстановлено полей: " .. fixed .. " (это разово)")
    end

    return s
end

-- ---------------------------------------------------------------------
--  Препараты: кинетика
-- ---------------------------------------------------------------------

local function decayDrugs(s, dt)
    for id, d in pairs(s.drugs) do
        d.t = d.t + dt
        -- экспоненциальное выведение по периоду полувыведения
        d.conc = d.conc * (0.5 ^ (dt / (d.halfLife or 60)))

        if d.conc < 0.005 and d.t > (d.onset or 0) + 1 then
            s.drugs[id] = nil
        end
    end
end

--[[  Эффект препарата: 0 пока не прошёл латентный период,
      дальше гипербола с EC50 = 0.5 (стандартная модель доза-эффект). ]]
local function drugEffect(d, def)
    if d.t < (def.onset or 0) then return 0 end
    return d.conc / (d.conc + 0.5)
end

local function collectDrugs(s)
    local gaba, nmda, caRelease, spastic, restoresCa = 0, 0, 0, 0, false

    for id, d in pairs(s.drugs) do
        local def = R.drugs[id]
        if def then
            local e = drugEffect(d, def)
            gaba      = gaba      + (def.gaba      or 0) * e
            nmda      = nmda      + (def.nmda      or 0) * e
            caRelease = caRelease + (def.caRelease or 0) * e
            spastic   = spastic   + (def.spastic   or 0) * e
            if def.restoresCa and e > 0.3 then restoresCa = true end
        end
    end

    return gaba, nmda, caRelease, spastic, restoresCa
end

-- ---------------------------------------------------------------------
--  Электролиты и АТФ
-- ---------------------------------------------------------------------

local function stepMetabolism(org, s, dt, caRelease, restoresCa)
    if restoresCa then
        s.ca = s.ca + (cfg.caBase - s.ca) * math.min(dt * 0.35, 1)
    else
        s.ca = s.ca + (cfg.caBase - s.ca) * math.min(dt * 0.01, 1)
    end
    s.mg = s.mg + (cfg.mgBase - s.mg) * math.min(dt * 0.01, 1)

    -- АТФ тратится на активацию мышц и на кислородное голодание,
    -- восстанавливается в покое.
    local burn = 0
    for _, v in pairs(s.act) do burn = burn + v end

    local o2    = orgNum(R.OrgO2, org, "OrgO2")
    local blood = orgNum(R.OrgBlood, org, "OrgBlood")
    local stam  = orgNum(R.OrgStamina, org, "OrgStamina")

    -- недостаток кислорода и кровопотери складываются
    local hypoxiaDrive = (1 - o2) * 0.6 + (1 - blood) * 0.4

    local use   = 0.02 * burn + 0.05 * hypoxiaDrive
    local regen = 0.02 + 0.10 * (1 - burn / math.max(#R.joints * 2, 1))

    s.atp = clamp(s.atp - use * dt + regen * dt, 0, 1)

    -- Усталость мышцы: чем ниже АТФ и чем сильнее истощён запас сил,
    -- тем хуже закачивается кальций обратно. Это предпосылка судороги.
    local fatigue = 1 - clamp(s.atp * 0.7 + 0.3, 0, 1)
    local drain   = (stam < 0.25) and 1 or 0

    s.caReuptake = clamp(1 - fatigue * 0.6 - drain * 0.3 - caRelease, 0.05, 1)
end

-- ---------------------------------------------------------------------
--  Возбудимость ЦНС
-- ---------------------------------------------------------------------

local function stepExcitability(org, s, dt, gaba, nmda)
    local brain = orgNum(R.OrgBrain, org, "OrgBrain")
    local skull = orgNum(R.OrgSkull, org, "OrgSkull")
    local temp  = orgNum(R.OrgTemp, org, "OrgTemp")
    local o2    = orgNum(R.OrgO2, org, "OrgO2")

    local exc = 0

    -- травма мозга: очаг раздражения, посттравматические приступы
    exc = exc + brain * 2.20

    -- ушиб черепа сам по себе раздражает кору
    exc = exc + skull * 0.25

    -- гипертермия: 39.5 и выше срывает торможение
    s.fever = clamp((temp - 38.5) / 3, 0, 1)
    exc = exc + s.fever * 0.60

    -- энергодефицит: нейрон не держит мембранный потенциал
    exc = exc + (1 - s.atp) * 0.15

    -- электролиты
    exc = exc + math.max(0, cfg.caTetany - s.ca) * 1.60
    exc = exc + math.max(0, cfg.mgLow - s.mg) * 1.20

    -- сбой кальциевого насоса в самой мышце тоже снижает порог
    exc = exc + (1 - s.caReuptake) * 0.30

    -- гипоксия
    exc = exc + (1 - o2) * 0.50

    -- торможение: базовое плюс ГАМК-ергическое от препаратов.
    -- NMDA-блокада (магний) работает как вычитание возбуждения.
    local inh = 0.45 + gaba * 1.00

    s.excitation = exc
    s.inhibition = inh
    s.drive      = exc - inh - nmda * 0.6

    -- сглаживание, чтобы не дёргалось от одного тика урона
    s.driveSmooth = (s.driveSmooth or s.drive) * 0.9 + s.drive * 0.1
end

-- ---------------------------------------------------------------------
--  Публичный шаг
-- ---------------------------------------------------------------------

function R.StepPhysiology(org, dt)
    local s = R.Init(org)
    if not s then return end

    decayDrugs(s, dt)
    local gaba, nmda, caRelease, spastic, restoresCa = collectDrugs(s)

    s.spasticDrug = spastic

    stepMetabolism(org, s, dt, caRelease, restoresCa)
    stepExcitability(org, s, dt, gaba, nmda)
end

-- ---------------------------------------------------------------------
--  Диагностика
-- ---------------------------------------------------------------------

function R.Report(org)
    local s = R.Init(org)
    if not s then return "нет организма" end

    local lines = {}
    local function add(fmt, ...) lines[#lines + 1] = string.format(fmt, ...) end

    add("Состояние      : %s", R.StateLabel(s.state))
    add("Возбуждение    : %.2f   торможение: %.2f   drive: %.2f",
        s.excitation, s.inhibition, s.driveSmooth or s.drive)
    add("Порог приступа : %.2f %s", cfg.excThreshold,
        (s.driveSmooth or s.drive) >= cfg.excThreshold and "<-- ПРЕВЫШЕН" or "")
    add("Ca: %.2f ммоль/л (тетания ниже %.2f)", s.ca, cfg.caTetany)
    add("Mg: %.2f ммоль/л", s.mg)
    add("АТФ: %.2f   закачка Ca: %.2f", s.atp, s.caReuptake)

    add("Организм       : кровь %d%%  O2 %d%%  запас сил %d%%  темп %.1fC",
        math.Round(orgNum(R.OrgBlood, org, "OrgBlood") * 100),
        math.Round(orgNum(R.OrgO2, org, "OrgO2") * 100),
        math.Round(orgNum(R.OrgStamina, org, "OrgStamina") * 100),
        orgNum(R.OrgTemp, org, "OrgTemp"))

    local any = false
    for id, d in pairs(s.drugs) do
        local def = R.drugs[id]
        if def then
            any = true
            add("  %s: %.2f (t=%.0fs, t1/2=%.0fs)",
                def.label, d.conc, d.t, d.halfLife)
        end
    end
    if not any then add("Препараты      : нет") end

    return table.concat(lines, "\n")
end

return R
