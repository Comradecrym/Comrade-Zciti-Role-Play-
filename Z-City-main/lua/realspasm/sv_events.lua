--[[
    Интеграция с Z-City: тик, хуки, синхронизация состояния на клиент.

    Обходим hg.organism.list, а не player.GetAll(). Это единственный
    правильный список: после смерти Z-City переносит организм на рэгдолл
    (hg.organism.Add(ragdoll) в PostPlayerDeath), и перебор игроков его
    уже не видит. Раньше из-за этого у трупов ничего не работало.
]]

hg = hg or {}
local R = hg.realspasm
R.Tag("sv_events")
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


local enable = CreateConVar("hg_rs_enable", "1", FCVAR_ARCHIVE,
    "1 = физиологичная имитация спазмов включена, 0 = выключена")

-- ---------------------------------------------------------------------
--  Инициализация состояния организма
-- ---------------------------------------------------------------------

hook.Add("Org Clear", "RealSpasm", function(org)
    if not istable(org) then return end
    org.rs = nil
    R.Init(org)
end)

-- ---------------------------------------------------------------------
--  Тик
-- ---------------------------------------------------------------------

local function tickOrg(org, dt)
    R.StepPhysiology(org, dt)
    R.StepState(org, dt)
    R.StepMotor(org, dt)
end

-- ---------------------------------------------------------------------
--  Защита тика от потопа одинаковых ошибок.
--
--  Ошибка в тике повторяется 30 раз в секунду, и по логу невозможно
--  понять, что происходит: консоль забивается одной и той же строкой.
--  Поэтому первую ошибку печатаем целиком с трейсбеком, остальные
--  считаем молча. Счётчики: hg_rs_errors, сброс: hg_rs_errors_reset.
--
--  Это НЕ маскировка бага: первое сообщение выводится полностью,
--  а консоль остаётся читаемой.
-- ---------------------------------------------------------------------

local muted = {}
R.muted  = muted

local function reportError(err, org)
    local text = tostring(err)
    local key = text:match("^[^\n]*") or text

    local m = muted[key]
    if m then
        m.n = m.n + 1
        return
    end

    muted[key] = { n = 0, text = text }

    print("[RealSpasm] ошибка в тике (build " .. tostring(R.build) .. "):")
    print(text)

    -- Снимаем состояние организма ОДИН раз, при первой ошибке.
    -- Ошибка "compare table with number" не называет поле, поэтому
    -- печатаем типы и то, что вернули аксессоры.
    if isfunction(R.DumpTypes) then
        print("[RealSpasm] состояние организма на момент ошибки:")
        print(R.DumpTypes(org))
    end

    print("[RealSpasm] одинаковые ошибки дальше подавлены. hg_rs_errors — счётчик.")
end

local function safeTick(org, dt)
    -- xpcall в Lua 5.1/JIT не принимает аргументы, поэтому замыкание
    local ok, err = xpcall(function() tickOrg(org, dt) end, debug.traceback)
    if not ok then reportError(err, org) end
    return ok
end

local function syncPlayer(owner, org)
    if not IsValid(owner) or not owner:IsPlayer() then return end

    local st = org.rs and org.rs.state or ""

    if owner.rsLastState ~= st then
        owner.rsLastState = st
        owner:SetNWString("rs_state", st)
    end

    -- полоса возбуждения в сеть реже, чтобы не гонять её каждый тик
    if (owner.rsNextDrive or 0) < CurTime() then
        owner.rsNextDrive = CurTime() + 0.25
        owner:SetNWFloat("rs_drive", org.rs and (org.rs.driveSmooth or 0) or 0)
        owner:SetNWFloat("rs_ca", org.rs and org.rs.ca or 0)
    end
end

timer.Create("RealSpasmTick", cfg.tick, 0, function()
    if not enable:GetBool() then return end

    local dt = math.Clamp(FrameTime(), 0.001, 0.10)

    local list = hg.organism and hg.organism.list
    if istable(list) then
        -- Снимок ключей. Z-City добавляет и убирает организмы из этого же
        -- списка (смерть, спавн рэгдолла). Обход pairs по таблице, которую
        -- в этот момент меняют, ломается с "invalid key to 'next'".
        local keys = {}
        for owner in pairs(list) do keys[#keys + 1] = owner end

        for i = 1, #keys do
            local owner = keys[i]
            local org = list[owner]
            if istable(org) then
                org.owner = org.owner or owner
                if safeTick(org, dt) then syncPlayer(owner, org) end
            end
        end
        return
    end

    -- запасной путь, если структура Z-City другая
    local players = player.GetAll()
    for i = 1, #players do
        local ply = players[i]
        local org = ply.organism
        if istable(org) then
            org.owner = org.owner or ply
            if safeTick(org, dt) then syncPlayer(ply, org) end
        end
    end
end)

-- ---------------------------------------------------------------------
--  Урон: короткий всплеск возбудимости.
--  Посттравматические приступы возникают не мгновенно, но очаг
--  раздражения появляется сразу — это и моделируем.
-- ---------------------------------------------------------------------

hook.Add("EntityTakeDamage", "RealSpasm", function(ent, dmginfo)
    if not IsValid(ent) or not ent:IsPlayer() then return end
    if not istable(ent.organism) then return end

    local s = R.Init(ent.organism)
    local dmg = dmginfo:GetDamage()

    if not dmg or dmg <= 0 then return end

    -- любая значимая травма немного поднимает возбудимость
    s.excitation = (s.excitation or 0) + dmg * 0.004

    -- CTakeDamageInfo в GMod не имеет GetHitGroup, группа попадания
    -- берётся с самого игрока
    local hitgroup = ent.LastHitGroup and ent:LastHitGroup() or -1
    if hitgroup == HITGROUP_HEAD then
        s.excitation = s.excitation + dmg * 0.010
    end

    -- сильная травма сдвигает электролиты
    if dmg > 30 then
        s.ca = math.max(s.ca - dmg * 0.002, 1.2)
        s.mg = math.max(s.mg - dmg * 0.001, 0.30)
    end
end)

-- ---------------------------------------------------------------------
--  Обезвоживание и усталость: медленный сдвиг электролитов.
--  Именно поэтому судороги в жизни чаще всего ловят на жаре и после
--  нагрузки, а не в покое.
-- ---------------------------------------------------------------------

timer.Create("RealSpasmElectrolytes", 5, 0, function()
    if not enable:GetBool() then return end

    local list = hg.organism and hg.organism.list
    if not istable(list) then return end

    for _, org in pairs(list) do
        if istable(org) and istable(org.rs) then
            local s = org.rs

            local temp = orgNum(R.OrgTemp, org, "OrgTemp")
            local stam = orgNum(R.OrgStamina, org, "OrgStamina")

            -- потоотделение: температура выше нормы и физическая нагрузка
            local sweat = math.max(0, (temp - 37.0) * 0.05)
            if stam < 0.5 then sweat = sweat + 0.02 end

            if sweat > 0 then
                s.na = math.max(s.na - sweat * 8, 120)
                s.k  = math.max(s.k  - sweat * 0.4, 2.5)
                s.mg = math.max(s.mg - sweat * 0.05, 0.30)
            else
                -- в покое электролиты восстанавливаются
                s.na = math.min(s.na + 0.5, 140)
                s.k  = math.min(s.k + 0.02, 4.2)
                s.mg = math.min(s.mg + 0.004, cfg.mgBase)
                if s.ca < cfg.caBase then
                    s.ca = math.min(s.ca + 0.002, cfg.caBase)
                end
            end
        end
    end
end)

-- ---------------------------------------------------------------------
--  Диагностика
-- ---------------------------------------------------------------------

local function canUse(ply)
    return not IsValid(ply) or (ply.IsSuperAdmin and ply:IsSuperAdmin())
end

-- ---------------------------------------------------------------------
--  Откуда взяты активные функции.
--
--  include("realspasm/sv_physiology.lua") резолвится КАНОНИЧЕСКИ:
--  GMod объединяет lua/ ВСЕХ смонтированных аддонов в один поисковый
--  путь. Если файл с таким путём есть в двух аддонах, побеждает один
--  из них по порядку монтирования, и второй файл не читается вообще.
--
--  Поэтому недостаточно смотреть, что лежит у тебя на диске — нужно
--  спросить у самой игры, откуда взят работающий код. debug.getinfo
--  возвращает файл и строку, где функция была определена.
-- ---------------------------------------------------------------------

local WATCH = {
    { "StepPhysiology", "sv_physiology.lua" },
    { "StepState",      "sv_states.lua"     },
    { "StepMotor",      "sv_motor.lua"      },
    { "Administer",     "sv_drugs.lua"      },
    { "GetDir",         "sv_calibrate.lua"  },
    { "Init",           "sv_physiology.lua" },
    { "OrgStamina",     "sh_defs.lua"       },
}

function R.WhichReport()
    local lines, bad = {}, 0

    for i = 1, #WATCH do
        local name   = WATCH[i][1]
        local expect = WATCH[i][2]
        local fn     = R[name]

        if not isfunction(fn) then
            lines[#lines + 1] = string.format("  %-15s НЕТ ФУНКЦИИ (ждали %s)", name, expect)
            bad = bad + 1
        else
            local info = debug.getinfo(fn, "S")
            local src  = ((info and info.source) or "?"):gsub("^@", "")
            local base = src:match("([^/\\]+)$") or src
            local line = (info and info.linedefined) or -1
            local ok   = (base == expect)

            if not ok then bad = bad + 1 end

            lines[#lines + 1] = string.format("  %-15s %s %s:%d", name,
                ok and "OK    " or "ЧУЖОЙ ", src, line)
        end
    end

    if bad == 0 then
        lines[#lines + 1] = "  Итог: все функции из этой сборки."
    else
        lines[#lines + 1] = "  Итог: ЧУЖИХ функций " .. bad .. ". На пути realspasm/*.lua победила другая копия аддона."
    end

    return table.concat(lines, "\n"), bad
end

local function say(ply, text)
    if IsValid(ply) then
        ply:PrintMessage(HUD_PRINTCONSOLE, text)
    else
        print(text)
    end
end

concommand.Add("hg_rs_which", function(ply)
    if not canUse(ply) then return end
    local text = R.WhichReport()
    say(ply, "RealSpasm build " .. tostring(R.build) .. " — активные функции:\n" .. text)
end, nil, "Откуда игра взяла функции realspasm (файл и строка определения)")

concommand.Add("hg_rs_build", function(ply)
    if not canUse(ply) then return end

    local lines = {
        "RealSpasm build: " .. tostring(R.build),
        "Загруженные файлы:",
    }

    local names = table.GetKeys(R.paths or {})
    table.sort(names)
    for _, n in ipairs(names) do
        lines[#lines + 1] = "  " .. string.format("%-18s", n) .. tostring(R.paths[n])
    end

    local text = table.concat(lines, "\n")
    if IsValid(ply) then
        ply:PrintMessage(HUD_PRINTCONSOLE, text)
    else
        print(text)
    end
end, nil, "Показать сборку RealSpasm и пути загруженных модулей")

concommand.Add("hg_rs_types", function(ply)
    if not canUse(ply) then return end

    local org

    if IsValid(ply) and ply.organism then
        org = ply.organism
    elseif istable(hg.organism and hg.organism.list) then
        for _, o in pairs(hg.organism.list) do
            if istable(o) then org = o break end
        end
    end

    if not istable(org) then
        say(ply, "RealSpasm: организм не найден. Нужен живой игрок с realspasm в списке.")
        return
    end

    say(ply, "RealSpasm build " .. tostring(R.build) .. " — типы организма:\n" .. R.DumpTypes(org))
end, nil, "Показать типы полей организма и результат аксессоров")

concommand.Add("hg_rs_errors", function(ply)
    if not canUse(ply) then return end

    local keys = table.GetKeys(muted)
    local lines = {}

    if #keys == 0 then
        lines[1] = "RealSpasm: подавленных ошибок нет."
    else
        table.sort(keys)
        for _, k in ipairs(keys) do
            lines[#lines + 1] = string.format("x%d  %s", muted[k].n, k)
        end
    end

    local text = table.concat(lines, "\n")
    if IsValid(ply) then
        ply:PrintMessage(HUD_PRINTCONSOLE, text)
    else
        print(text)
    end
end, nil, "Счётчик подавленных ошибок тика")

concommand.Add("hg_rs_errors_reset", function(ply)
    if not canUse(ply) then return end
    table.Empty(muted)
    print("[RealSpasm] счётчики ошибок сброшены.")
end, nil, "Сбросить счётчики подавленных ошибок")

-- Сторож: GMod грузит аддоны не строго по алфавиту, поэтому чужая
-- копия может определиться позже и перетереть наши функции. Проверяем
-- дважды после старта и громко сообщаем, если победила не эта сборка.
local function watchdog()
    local text, bad = R.WhichReport()
    if bad > 0 then
        print("[RealSpasm] ВНИМАНИЕ: активные функции принадлежат ДРУГОЙ копии аддона.")
        print(text)
        print("[RealSpasm] Ищи дубликат: find addons -name sv_physiology.lua")
    end
end

timer.Simple(3, watchdog)
timer.Simple(20, watchdog)

-- путь этого файла на диске — печатаем при загрузке, чтобы в логе
-- сразу было видно, какая копия аддона запустилась
local src = (R.paths and R.paths["sv_events"]) or "?"

local spInfo = isfunction(R.StepPhysiology) and debug.getinfo(R.StepPhysiology, "S") or nil
local spSrc  = ((spInfo and spInfo.source) or "?"):gsub("^@", "")
local spLine = (spInfo and spInfo.linedefined) or -1

print(("[RealSpasm] build %s, sv_events из %s"):format(tostring(R.build), src))
print(("[RealSpasm] StepPhysiology определена в %s:%d"):format(spSrc, spLine))
print("[RealSpasm] физиологичная имитация загружена. hg_rs_build, hg_rs_errors, hg_rs_selftest.")
