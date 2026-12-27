--[[
    Калибровка направлений суставов и самодиагностика.

    Зачем это нужно: в sh_defs.lua у каждого сустава есть поле dir (+1 или -1).
    Куда реально пойдёт кость при повороте на плюс — зависит от рига модели,
    и угадать это по коду нельзя. Поэтому:

      hg_rs_calibrate   — модуль сам прокрутит все суставы по очереди,
                          с паузой, чтобы посмотреть глазами.
      hg_rs_setdir      — если сустав идёт не туда, перевернуть и запомнить.

    Переопределения пишутся в data/realspasm_calibration.txt и переживают
    перезапуск сервера. Для каждой модели свой набор.
]]

hg = hg or {}
local R = hg.realspasm
R.Tag("sv_calibrate")

local FILE_NAME = "realspasm_calibration.txt"

R.dirOverride = R.dirOverride or {}

-- ---------------------------------------------------------------------
--  Хранение
-- ---------------------------------------------------------------------

local function loadCalibration()
    if not file.Exists(FILE_NAME, "DATA") then return end

    local raw = file.Read(FILE_NAME, "DATA")
    if not raw then return end

    R.dirOverride = {}

    for line in string.gmatch(raw, "[^\n]+") do
        local model, joint, dir = string.match(line, "^(.-);(.-);(%-?%d+)$")
        if model and joint and dir then
            R.dirOverride[model] = R.dirOverride[model] or {}
            R.dirOverride[model][joint] = tonumber(dir)
        end
    end

    local n = 0
    for _ in pairs(R.dirOverride) do n = n + 1 end
    print("[RealSpasm] калибровка загружена: моделей " .. n)
end

local function saveCalibration()
    local out = {}
    for model, tbl in pairs(R.dirOverride) do
        for joint, dir in pairs(tbl) do
            out[#out + 1] = model .. ";" .. joint .. ";" .. tostring(dir)
        end
    end
    file.Write(FILE_NAME, table.concat(out, "\n"))
end

loadCalibration()

function R.GetDir(model, joint)
    local m = R.dirOverride[model]
    if m and m[joint.name] then return m[joint.name] end
    return joint.dir
end

function R.SetDir(model, jointName, dir)
    R.dirOverride[model] = R.dirOverride[model] or {}
    R.dirOverride[model][jointName] = dir
    saveCalibration()
end

-- ---------------------------------------------------------------------
--  Вывод
-- ---------------------------------------------------------------------

local function out(ply, text)
    if IsValid(ply) then
        ply:PrintMessage(HUD_PRINTCONSOLE, text)
    end
    print(text)
end

local function adminOnly(ply)
    if IsValid(ply) and not ply:IsAdmin() then return false end
    return true
end

-- ---------------------------------------------------------------------
--  Переворот знака
-- ---------------------------------------------------------------------

concommand.Add("hg_rs_setdir", function(ply, cmd, args)
    if not adminOnly(ply) then return end

    local jointName = args[1]
    local dir = tonumber(args[2])

    if not jointName or (dir ~= 1 and dir ~= -1) then
        out(ply, "[RS] hg_rs_setdir <сустав> <1|-1>")
        return
    end

    local j = R.JointByName(jointName)
    if not j then
        out(ply, "[RS] нет такого сустава: " .. tostring(jointName))
        return
    end

    local rag = R.GetRagdoll(ply.organism or {})
    local model = IsValid(rag) and rag:GetModel() or "default"

    R.SetDir(model, jointName, dir)
    out(ply, string.format("[RS] %s -> dir=%d для модели %s, записано", jointName, dir, model))
end, nil, "Перевернуть направление сустава и запомнить")

-- ---------------------------------------------------------------------
--  Автоматический проход по всем суставам
-- ---------------------------------------------------------------------

concommand.Add("hg_rs_calibrate", function(ply, cmd, args)
    if not adminOnly(ply) then return end

    local target = IsValid(ply) and ply or player.GetAll()[1]
    if not IsValid(target) or not istable(target.organism) then
        out(ply, "[RS] нужен живой организм")
        return
    end

    timer.Remove("RealSpasmCalibrate")

    out(ply, "[RS] калибровка: каждый сустав по 2.5 секунды.")
    out(ply, "[RS] смотри, куда идёт конечность. Не туда — hg_rs_setdir <сустав> -1")

    local idx = 0
    local total = #R.joints

    timer.Create("RealSpasmCalibrate", 3.0, total, function()
        idx = idx + 1

        if not IsValid(target) or not istable(target.organism) then
            timer.Remove("RealSpasmCalibrate")
            return
        end

        local j = R.joints[idx]
        if not j then return end

        local s = R.Init(target.organism)
        local rag = R.GetRagdoll(target.organism)

        -- принудительно ставим судорогу на нужный сустав
        s.state      = "cramp"
        s.stateStart = CurTime()
        s.stateEnd   = CurTime() + 2.5
        s.crampJoint = j.name
        s.debugForce = 1
        s.debugJoint = j.name

        local current = (R.GetDir(rag and rag:GetModel() or "default", j) == 1) and "+" or "-"

        out(ply, string.format("[RS] %d/%d  %-10s  dir=%s  (flex %d град)",
            idx, total, j.name, current, j.flex))

        if idx == total then
            timer.Simple(3.0, function()
                if IsValid(target) and istable(target.organism) then
                    R.EndState(target.organism)
                    out(ply, "[RS] калибровка завершена")
                end
            end)
        end
    end)
end, nil, "Прокрутить все суставы по очереди для проверки направлений")

-- ---------------------------------------------------------------------
--  Самодиагностика
-- ---------------------------------------------------------------------

local function line(ok, text)
    return string.format("  [%s] %s", ok and "OK  " or "FAIL", text)
end

concommand.Add("hg_rs_selftest", function(ply)
    if not adminOnly(ply) then return end

    local lines = {}
    local function add(s) lines[#lines + 1] = s end

    add("=== RealSpasm: самодиагностика ===")

    -- 1. модуль
    add(line(istable(R) and istable(R.joints), "модуль загружен"))
    add(line(#R.joints == 12, "суставов: " .. tostring(#R.joints) .. " (ожидается 12)"))

    -- 2. интеграция с Z-City
    add(line(isfunction(hg.realPhysNum), "hg.realPhysNum найден (Z-City загружен)"))
    add(line(istable(hg.organism), "hg.organism найден"))

    -- 3. хуки
    local hooks = hook.GetTable()
    local orgThink = hooks["Org Think"] or {}
    add(line(orgThink.Main ~= nil, "хук Org Think Z-City на месте"))
    add(line(hooks["EntityTakeDamage"] and hooks["EntityTakeDamage"].RealSpasm ~= nil,
        "наш хук EntityTakeDamage зарегистрирован"))
    add(line(timer.Exists("RealSpasmTick"), "тик физиологии запущен"))

    -- 4. конкурирующие драйверы
    local hasBrainfuck = orgThink.BrainfuckThink ~= nil
    local hasPosture    = orgThink.Posture ~= nil
    add(line(true, "старый BrainfuckThink: " .. (hasBrainfuck and "присутствует" or "нет")))
    add(line(true, "аддон поз: " .. (hasPosture and "присутствует" or "нет")))
    add(line(true, "  при конфликте выставляет hg_rs_priority 1"))

    -- 5. кукла вызывающего
    local target = IsValid(ply) and ply or player.GetAll()[1]
    if IsValid(target) and istable(target.organism) then
        R.Init(target.organism)
        local rag = R.GetRagdoll(target.organism)

        add(line(IsValid(rag), "кукла найдена: " .. (IsValid(rag) and rag:GetModel() or "нет")))

        if IsValid(rag) then
            local bad = 0
            for i = 1, #R.joints do
                local j = R.joints[i]
                local phys = rag:GetPhysicsObjectNum(hg.realPhysNum and hg.realPhysNum(rag, j.bone) or j.bone)
                if not IsValid(phys) then
                    bad = bad + 1
                    add(false, "  нет физкости для " .. j.name .. " (bone " .. j.bone .. ")")
                end
            end
            add(line(bad == 0, "все физкости на месте, отсутствует: " .. bad))
        end

        local s = target.organism.rs
        add(line(true, "состояние: " .. R.StateLabel(s.state)))
        add(line(true, string.format("drive %.2f  Ca %.2f  АТФ %.2f",
            s.driveSmooth or 0, s.ca, s.atp)))
    else
        add(line(false, "нет организма: нужен живой игрок"))
    end

    add("=== конец ===")

    for i = 1, #lines do out(ply, lines[i]) end
end, nil, "Проверить, что всё загрузилось и работает")

return R
