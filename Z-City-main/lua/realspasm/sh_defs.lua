--[[
    Общие определения: конфиг, суставы, мышцы, препараты, подписи состояний.
    Грузится и на сервере, и на клиенте.
]]

hg = hg or {}
hg.realspasm = hg.realspasm or {}
local R = hg.realspasm

-- ---------------------------------------------------------------------
--  Метка сборки и самодиагностика путей.
--
--  Каждый файл регистрирует здесь свой РЕАЛЬНЫЙ путь на диске.
--  Зачем: когда в логе ошибка со строкой, которой в новом файле нет,
--  единственный способ отличить "код неверный" от "файлы не заменились" —
--  посмотреть, откуда именно загружен модуль.
--
--  Проверка: консоль сервера -> hg_rs_build
-- ---------------------------------------------------------------------

R.build = "b5-2026-12-14"
R.paths = R.paths or {}

function R.Tag(name)
    local src = "?"

    -- Без pcall: он добавляет кадр в стек, и уровень 2 указывает
    -- на сам pcall вместо вызвавшего файла — тогда все модули
    -- рапортуют путь sh_defs.lua.
    if debug and debug.getinfo then
        local info = debug.getinfo(2, "S")
        if istable(info) and info.source then
            src = info.source:gsub("^@", "")
        end
    end

    R.paths[name] = src
end

R.cfg = {
    tick            = 1 / 30,

    -- Порог генерализованного приступа. drive = возбуждение - торможение.
    excThreshold    = 1.00,

    -- Электролиты, ммоль/л. Значения взрослого человека.
    caBase          = 2.40,
    caTetany        = 1.90,     -- ниже — тетания
    mgBase          = 0.85,
    mgLow           = 0.75,     -- ниже — повышение возбудимости
    atpBase         = 1.00,
    atpContracture  = 0.15,     -- ниже — мышца не может расслабиться

    -- Длительности, секунды
    tonicTime       = {10, 20},
    clonicTime      = {30, 60},
    postictalTime   = {60, 180},
    crampTime       = {20, 90},

    -- Постоянные времени активации мышцы, секунды.
    -- Быстрые волокна выходят на максимум за ~50 мс, медленные за ~120 мс.
    tauFast         = 0.05,
    tauSlow         = 0.14,

    -- Физический драйвер
    maxAngular      = 1500,
    angDamp         = 50,
    secondsArrive   = 0.05,
    ragPower        = 1.0,
}

--[[  Суставы.

      Каждая строка — одна пара мышц-антагонистов на один физический сустав.
      flexor тянет в сторону сгибания, ext в сторону разгибания, и обе
      активируются независимо. Именно поэтому возможна ко-контракция:
      когда обе тянут одновременно, сустав фиксируется в среднем положении
      с максимальной жёсткостью. Это и есть механизм тонической фазы и
      механизм реальных травм при приступе.

      bone — логический номер физкости в терминах Z-City (hg.realPhysNum).
        0 таз (опора), 1 Spine2, 2 R_UpperArm, 3 L_UpperArm, 4 L_Forearm,
        5 L_Hand, 6 R_Forearm, 7 R_Hand, 8 R_Thigh, 9 R_Calf, 10 Head1,
        11 L_Thigh, 12 L_Calf, 13 L_Foot, 14 R_Foot.
      axis — вокруг какой оси локально крутим.
      flex — максимальный угол сгибания в градусах.
      dir  — знак направления, ПОДБИРАЕТСЯ ПОД МОДЕЛЬ через hg_rs_calibrate.
]]

R.joints = {
    -- туловище и голова
    { name = "spine",     bone =  1, axis = "p", flex =  18, dir =  1,
      flexor = "rectus_abdominis", extensor = "erector_spinae" },
    { name = "head",      bone = 10, axis = "p", flex =  30, dir = -1,
      flexor = "sternocleidomastoid", extensor = "trapezius" },

    -- плечи: ключично-грудная vs дельтовидная
    { name = "shoulderL", bone =  3, axis = "y", flex =  55, dir =  1,
      flexor = "pectoralis_majorL", extensor = "deltoidL" },
    { name = "shoulderR", bone =  2, axis = "y", flex =  55, dir = -1,
      flexor = "pectoralis_majorR", extensor = "deltoidR" },

    -- локти: двуглавая vs трёхглавая
    { name = "elbowL",    bone =  4, axis = "y", flex = 125, dir =  1,
      flexor = "biceps_brachiiL", extensor = "triceps_brachiiL" },
    { name = "elbowR",    bone =  6, axis = "y", flex = 125, dir = -1,
      flexor = "biceps_brachiiR", extensor = "triceps_brachiiR" },

    -- лучезапястные: сгибатели vs разгибатели кисти
    { name = "wristL",    bone =  5, axis = "y", flex =  55, dir =  1,
      flexor = "flexor_carpiL", extensor = "extensor_carpiL" },
    { name = "wristR",    bone =  7, axis = "y", flex =  55, dir = -1,
      flexor = "flexor_carpiR", extensor = "extensor_carpiR" },

    -- тазобедренные: подвздошно-поясничная vs ягодичные
    { name = "hipL",      bone = 11, axis = "y", flex =  80, dir =  1,
      flexor = "iliopsoasL", extensor = "gluteusL" },
    { name = "hipR",      bone =  8, axis = "y", flex =  80, dir = -1,
      flexor = "iliopsoasR", extensor = "gluteusR" },

    -- колени: задняя группа бедра vs четырёхглавая
    { name = "kneeL",     bone = 12, axis = "p", flex = 120, dir = -1,
      flexor = "hamstringsL", extensor = "quadricepsL" },
    { name = "kneeR",     bone =  9, axis = "p", flex = 120, dir = -1,
      flexor = "hamstringsR", extensor = "quadricepsR" },
}

-- ---------------------------------------------------------------------
--  Безопасное чтение полей организма
--
--  Поля Z-City имеют разный тип, и это неочевидно:
--
--    org.stamina      таблица {[1]=запас, max=180, range=180, sub, subadd}
--    org.o2           таблица {[1]=запас, range=30, regen=4}
--    org.blood        число, МИЛЛИЛИТРЫ, норма 5000
--    org.temperature  число, градусы Цельсия, норма 36.7
--    org.brain        число 0..1, повреждение мозга
--    org.skull        число 0..1, повреждение черепа
--    org.consciousness число 0..1
--
--  Поэтому всё, что мы читаем из организма, проходит через эти функции.
--  Прямое сравнение таблицы с числом даёт "attempt to compare table with number".
-- ---------------------------------------------------------------------

function R.Num(v, default)
    if type(v) == "number" then return v end
    return default
end

-- Доля от максимума для полей вида {[1] = ток, max = ..., range = ...}
function R.Frac(v, default, hardRange)
    if type(v) == "table" then
        local cur = tonumber(v[1])
        if cur then
            local mx = tonumber(v.max) or tonumber(v.range) or hardRange
            if mx and mx > 0 then
                return math.Clamp(cur / mx, 0, 1)
            end
        end
        return default
    end
    if type(v) == "number" then
        if hardRange and hardRange > 0 then
            return math.Clamp(v / hardRange, 0, 1)
        end
        return math.Clamp(v, 0, 1)
    end
    return default
end

-- Возврат каждого аксессора прогоняется через tonumber с запасным
-- значением: даже если R.Frac вернёт nil или таблицу, наружу уйдёт число.
function R.OrgStamina(org)       return tonumber(R.Frac(org.stamina, 1))                  or 1    end
function R.OrgBlood(org)         return tonumber(R.Frac(org.blood,   1, 5000))            or 1    end
function R.OrgO2(org)            return tonumber(R.Frac(org.o2,      1, 30))              or 1    end
function R.OrgBrain(org)         return tonumber(math.Clamp(R.Num(org.brain, 0), 0, 1))   or 0    end
function R.OrgSkull(org)         return tonumber(math.Clamp(R.Num(org.skull, 0), 0, 1))   or 0    end
function R.OrgConsciousness(org) return tonumber(math.Clamp(R.Num(org.consciousness, 1), 0, 1)) or 1 end
function R.OrgTemp(org)          return tonumber(R.Num(org.temperature, 36.7))            or 36.7 end

-- ---------------------------------------------------------------------
--  Снятие типов: что на самом деле лежит в организме.
--
--  Нужно потому, что ошибка "attempt to compare table with number"
--  не говорит, КАКОЕ поле оказалось таблицей. А без этого приходится
--  гадать: то ли поле не того типа, то ли функция-аксессор подменена
--  другой копией аддона.
--
--  Печатает два блока: сырые значения полей и результат наших
--  аксессоров. Если OrgStamina вернула table — виноват не организм,
--  а чужая копия sh_defs.lua.
-- ---------------------------------------------------------------------

local NUMERIC_FIELDS = {
    "stamina", "o2", "blood", "brain", "skull",
    "consciousness", "temperature", "health",
}

function R.DumpTypes(org)
    if not istable(org) then
        return "  организм не таблица: " .. type(org)
    end

    local out = { "  --- поля организма ---" }

    for i = 1, #NUMERIC_FIELDS do
        local k = NUMERIC_FIELDS[i]
        local v = org[k]
        local t = type(v)

        if t == "table" then
            local parts = {}

            if v[1] ~= nil then
                parts[#parts + 1] = "[1]=" .. tostring(v[1]) .. " (" .. type(v[1]) .. ")"
            end
            if v.max ~= nil then
                parts[#parts + 1] = "max=" .. tostring(v.max) .. " (" .. type(v.max) .. ")"
            end
            if v.range ~= nil then
                parts[#parts + 1] = "range=" .. tostring(v.range) .. " (" .. type(v.range) .. ")"
            end

            out[#out + 1] = string.format("  %-14s table  {%s}", k, table.concat(parts, ", "))
        elseif t == "nil" then
            out[#out + 1] = string.format("  %-14s nil", k)
        else
            out[#out + 1] = string.format("  %-14s %s  %s", k, t, tostring(v))
        end
    end

    -- главное: что возвращают наши аксессоры. Именно эти значения
    -- попадают в сравнения внутри stepMetabolism.
    out[#out + 1] = "  --- результат аксессоров (должно быть number) ---"

    local probes = {
        { "OrgStamina",       R.OrgStamina       },
        { "OrgO2",            R.OrgO2            },
        { "OrgBlood",         R.OrgBlood         },
        { "OrgBrain",         R.OrgBrain         },
        { "OrgSkull",         R.OrgSkull         },
        { "OrgConsciousness", R.OrgConsciousness },
        { "OrgTemp",          R.OrgTemp          },
    }

    for i = 1, #probes do
        local name, fn = probes[i][1], probes[i][2]

        if not isfunction(fn) then
            out[#out + 1] = string.format("  %-16s НЕТ ФУНКЦИИ", name)
        else
            local ok, val = pcall(fn, org)
            if ok then
                local mark = (type(val) == "number") and "" or "  <-- НЕ ЧИСЛО, ВОТ ПРИЧИНА"
                out[#out + 1] = string.format("  %-16s %s %s%s", name, type(val), tostring(val), mark)
            else
                out[#out + 1] = string.format("  %-16s ОШИБКА: %s", name, tostring(val))
            end
        end
    end

    -- откуда взяты аксессоры: подменённая копия sh_defs видна сразу
    if isfunction(R.OrgStamina) and debug and debug.getinfo then
        local info = debug.getinfo(R.OrgStamina, "S")
        if info and info.source then
            out[#out + 1] = "  OrgStamina определена в " ..
                (info.source:gsub("^@", "")) .. ":" .. tostring(info.linedefined)
        end
    end

    return table.concat(out, "\n")
end

function R.JointByName(name)
    for i = 1, #R.joints do
        if R.joints[i].name == name then return R.joints[i] end
    end
end

--[[  Препараты.

      onset — латентный период до начала действия, секунды (игровые).
      halfLife — период полувыведения, секунды.
      gaba — насколько поднимает ГАМК-ергическое торможение (0..1).
      nmda — насколько блокирует глутаматные NMDA-рецепторы (0..1).
      caRelease — снижение выброса кальция из саркоплазматического ретикулума.
      spastic — снижение спастичности.
      consciousness — угнетение сознания.

      Дозы и фармакология — реальные человеческие, время сжато под игру.
]]

R.drugs = {
    midazolam = {
        label   = "Мидазолам",
        class   = "бензодиазепин, ГАМК-А ПАМ",
        onset   = 2,
        halfLife= 60,
        gaba    = 0.95,
        consciousness = 0.25,
        note    = "Первая линия при эпилептическом статусе. 5-10 мг в/в или в/м.",
    },
    diazepam = {
        label   = "Диазепам",
        class   = "бензодиазепин, ГАМК-А ПАМ",
        onset   = 5,
        halfLife= 180,
        gaba    = 0.75,
        consciousness = 0.20,
        note    = "5-10 мг в/в медленно. Действует медленнее мидазолама.",
    },
    magnesium = {
        label   = "Магния сульфат",
        class   = "блокатор NMDA, снижает выброс Ca",
        onset   = 4,
        halfLife= 300,
        nmda    = 0.60,
        caRelease = 0.35,
        gaba    = 0.15,
        note    = "Эклампсия, тетания, рефрактерный статус. 2-4 г в/в.",
    },
    calcium = {
        label   = "Кальция глюконат",
        class   = "восполнение кальция",
        onset   = 3,
        halfLife= 240,
        restoresCa = true,
        note    = "Только при гипокальциемической тетании. 1 г в/в медленно.",
    },
    dantrolene = {
        label   = "Дантролен",
        class   = "блокатор рианодинового рецептора",
        onset   = 8,
        halfLife= 480,
        caRelease = 0.75,
        note    = "Злокачественная гипертермия, спастичность. 1-2.5 мг/кг.",
    },
    propofol = {
        label   = "Пропофол",
        class   = "общая анестезия, ГАМК-А",
        onset   = 2,
        halfLife= 90,
        gaba    = 1.35,
        consciousness = 0.90,
        note    = "Рефрактерный статус. Только при готовности к ИВЛ.",
    },
    baclofen = {
        label   = "Баклофен",
        class   = "агонист ГАМК-В",
        onset   = 10,
        halfLife= 360,
        spastic = 0.80,
        note    = "Хроническая спастичность, не купирует приступ.",
    },
}

R.stateLabel = {
    tonic       = "Тоническая фаза приступа",
    clonic      = "Клоническая фаза приступа",
    postictal   = "Постприступный период",
    tetany      = "Тетания",
    cramp       = "Мышечная судорога",
    contracture = "Контрактура",
    decorticate = "Декортикационная поза",
    decerebrate = "Децеребрационная поза",
}

function R.StateLabel(s)
    return R.stateLabel[s] or tostring(s or "нет")
end

print("[RealSpasm] определения загружены: " .. tostring(#R.joints) .. " суставов, "
    .. tostring((function() local n = 0 for _ in pairs(R.drugs) do n = n + 1 end return n end)()) .. " препаратов")

return R
