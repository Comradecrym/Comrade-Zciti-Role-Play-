--[[
    Препараты: введение, кинетика, команды.

    Реальная фармакология в сжатом времени:

      мидазолам   — ГАМК-А ПАМ, первая линия при эпилептическом статусе.
                    Латентный период 1-5 мин в/в, эффект через несколько
                    минут. Концентрация падает по периоду полувыведения
                    около 1.5-2.5 часов (у нас 60 с).
      диазепам    — то же, но медленнее и дольше.
      магния сульфат — блокирует NMDA и снижает выброс кальция, работает
                    и при тетании, и при рефрактерном статусе.
      кальция глюконат — только при гипокальциемии, других случаев не лечит.
      дантролен   — блокирует рианодиновый рецептор, останавливает выход
                    кальция из ретикулума.
      пропофол    — общая анестезия, гасит всё, но и сознание.
      баклофен    — ГАМК-Б, только спастичность, приступ не купирует.
]]

hg = hg or {}
local R = hg.realspasm
R.Tag("sv_drugs")
local cfg = R.cfg

-- ---------------------------------------------------------------------
--  Введение
-- ---------------------------------------------------------------------

-- Предельная доза за одно введение, мг. Оружие вводит не больше 10,
-- консольная команда раньше не ограничивалась ничем: hg_rs_drug X 1e9
-- загоняло в d.conc бесконечность, дальше эффект становился nan и
-- портил состояние до конца раунда.
local MAX_DOSE = 50

function R.Administer(org, id, dose)
    if not istable(org) then return false, "нет организма" end

    -- id приходит из консоли строкой, из оружия литералом. Таблица или
    -- число здесь означают ошибку вызова, а не препарат.
    if type(id) ~= "string" then return false, "неверный id препарата" end

    local def = R.drugs[id]
    if not istable(def) then return false, "неизвестный препарат: " .. id end

    local s = R.Init(org)
    if not s then return false, "нет организма" end

    local amount = tonumber(dose)

    if amount == nil or amount ~= amount then return false, "неверная доза" end
    if amount <= 0 then return false, "доза должна быть больше нуля" end
    if amount > MAX_DOSE then amount = MAX_DOSE end

    dose = amount

    local d = s.drugs[id]
    if not istable(d) then
        d = {
            t        = 0,
            halfLife = tonumber(def.halfLife) or 60,
            onset    = tonumber(def.onset) or 0,
            conc     = 0,
        }
        s.drugs[id] = d
    end

    -- накопление: повторная доза суммируется, латентный период идёт
    -- от первой, как в жизни
    d.conc = d.conc + dose * 0.20

    return true, string.format("%s %.1f мг введено", def.label, dose)
end

function R.ClearDrugs(org)
    local s = R.Init(org)
    if not s then return end
    s.drugs = {}
end

-- ---------------------------------------------------------------------
--  Команды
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

local function targetOf(ply)
    if IsValid(ply) then return ply end
    return player.GetAll()[1]
end

concommand.Add("hg_rs_drug", function(ply, cmd, args)
    if not adminOnly(ply) then return end

    local id = args[1]
    local dose = tonumber(args[2]) or 5

    if not id then
        out(ply, "[RS] hg_rs_drug <препарат> [доза]")
        local names = {}
        for k, v in pairs(R.drugs) do names[#names + 1] = k .. " (" .. v.label .. ")" end
        table.sort(names)
        for i = 1, #names do out(ply, "    " .. names[i]) end
        return
    end

    local target = targetOf(ply)
    if not IsValid(target) or not istable(target.organism) then
        out(ply, "[RS] нет живого организма")
        return
    end

    local ok, msg = R.Administer(target.organism, id, dose)
    out(ply, (ok and "[RS] " or "[RS] ошибка: ") .. tostring(msg))
end, nil, "Ввести препарат: hg_rs_drug midazolam 10")

concommand.Add("hg_rs_status", function(ply)
    if not adminOnly(ply) then return end

    local target = targetOf(ply)
    if not IsValid(target) or not istable(target.organism) then
        out(ply, "[RS] нет живого организма")
        return
    end

    out(ply, "=== RealSpasm: " .. target:Nick() .. " ===")
    local rep = R.Report(target.organism)
    for line in string.gmatch(rep, "[^\n]+") do out(ply, line) end
    out(ply, "=========================")
end, nil, "Показать физиологическое состояние")

concommand.Add("hg_rs_set", function(ply, cmd, args)
    if not adminOnly(ply) then return end

    local field, value = args[1], tonumber(args[2])
    if not field or not value then
        out(ply, "[RS] hg_rs_set <ca|mg|atp|excitation> <значение>")
        return
    end

    local target = targetOf(ply)
    if not IsValid(target) or not istable(target.organism) then
        out(ply, "[RS] нет организма")
        return
    end

    local s = R.Init(target.organism)
    if s[field] == nil then
        out(ply, "[RS] неизвестное поле: " .. field)
        return
    end

    s[field] = value
    out(ply, string.format("[RS] %s = %s", field, tostring(value)))
end, nil, "Изменить физиологический параметр")

concommand.Add("hg_rs_trigger", function(ply, cmd, args)
    if not adminOnly(ply) then return end

    local state = args[1]
    local target = targetOf(ply)
    if not IsValid(target) or not istable(target.organism) then
        out(ply, "[RS] нет организма")
        return
    end

    local org = target.organism
    local s = R.Init(org)

    if state == "seizure" then
        -- обходим физиологию напрямую, для проверки анимации
        s.driveSmooth = cfg.excThreshold + 0.5
        out(ply, "[RS] принудительный приступ на следующем тике")
    elseif state == "tetany" then
        s.ca = cfg.caTetany - 0.3
        out(ply, "[RS] кальций снижен, ожидаем тетанию")
    elseif state == "cramp" then
        s.crampJoint = R.pickCrampJoint()
        out(ply, "[RS] судорога: " .. tostring(s.crampJoint))
    elseif state == "stop" then
        R.ClearDrugs(org)
        s.driveSmooth = 0
        s.ca = cfg.caBase
        s.atp = cfg.atpBase
        R.EndState(org)
        out(ply, "[RS] всё сброшено")
    else
        out(ply, "[RS] hg_rs_trigger <seizure|tetany|cramp|stop>")
    end
end, nil, "Форсировать состояние для проверки")

--[[  Калибровка направлений.

      Знак dir в R.joints зависит от модели и рига. Команда крутит один
      сустав в чистом виде, чтобы глазами проверить, куда он реально идёт.

        hg_rs_pose elbowL 1     — согнуть до предела
        hg_rs_pose elbowL -1    — разогнуть до предела
        hg_rs_pose elbowL 0     — отпустить

      Если пошло не туда — поменяй знак dir у этого сустава в sh_defs.lua.
]]

concommand.Add("hg_rs_pose", function(ply, cmd, args)
    if not adminOnly(ply) then return end

    local jointName = args[1]
    local mode = tonumber(args[2]) or 0

    local target = targetOf(ply)
    if not IsValid(target) or not istable(target.organism) then
        out(ply, "[RS] нет организма")
        return
    end

    local j = R.JointByName(jointName or "")
    if not j then
        local names = {}
        for i = 1, #R.joints do names[#names + 1] = R.joints[i].name end
        out(ply, "[RS] сустав не найден. Доступны: " .. table.concat(names, ", "))
        return
    end

    local s = R.Init(target.organism)

    if mode == 0 then
        R.EndState(target.organism)
        out(ply, "[RS] " .. jointName .. " отпущен")
        return
    end

    R.EndState(target.organism)
    s.crampJoint = jointName

    -- подменяем активацию напрямую, минуя машину состояний
    s.state = "cramp"
    s.stateEnd = CurTime() + 5
    s.debugForce = mode
    s.debugJoint = jointName

    out(ply, string.format("[RS] %s -> %d, 5 секунд", jointName, mode))
end, nil, "Проверить направление сустава: hg_rs_pose elbowL 1")

concommand.Add("hg_rs_list", function(ply)
    if not adminOnly(ply) then return end

    out(ply, "=== Суставы ===")
    for i = 1, #R.joints do
        local j = R.joints[i]
        out(ply, string.format("  %-10s bone=%2d axis=%s dir=%2d flex=%3d  %s / %s",
            j.name, j.bone, j.axis, j.dir, j.flex, j.flexor, j.extensor))
    end
end, nil, "Список суставов")

return R
