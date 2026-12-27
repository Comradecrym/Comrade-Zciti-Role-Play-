--[[
    Драйвер мышц.

    Превращает целевые активации в движение костей. Ключевая идея отличается
    от того, что делает оригинальный brainfuck: там к кости прикладывалась
    сила в случайном направлении (ApplyForceCenter + VectorRand). Здесь
    считается РЕЗУЛЬТАТ работы пары мышц-антагонистов на один сустав.

      net   = flexor - extensor       — куда в итоге уйдёт сустав
      stiff = flexor + extensor       — насколько жёстко он зафиксирован

    Из этого автоматически получается то, что в жизни и происходит:

      * одна мышца на максимуме, антагонист молчит -> сустав уходит
        в крайнее положение (мышечная судорога);
      * обе мышцы на максимуме -> net = 0, но stiff = 1, сустав жёстко
        зафиксирован по центру (тоническая фаза, ко-контракция);
      * обе на нуле -> сустав вялый (постприступный период).

    Активация мышцы не мгновенная: она догоняет цель по экспоненте с
    постоянной времени, как настоящая мышца выходит на тетанус.
]]

hg = hg or {}
local R = hg.realspasm
R.Tag("sv_motor")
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

local params = {
    secondstoarrive = cfg.secondsArrive,
    pos             = vector_origin,
    angle           = Angle(0, 0, 0),
    maxangular      = 0,
    maxangulardamp  = 0,
    maxspeed        = 0,
    maxspeeddamp    = 0,
    dampfactor      = 0.9,
}

local function realPhys(rag, n)
    if hg.realPhysNum then return hg.realPhysNum(rag, n) end
    return n
end

-- ---------------------------------------------------------------------
--  Поиск куклы
-- ---------------------------------------------------------------------

function R.GetRagdoll(org)
    if not org then return nil end

    -- после смерти владелец куклы — сама кукла, а не игрок
    if IsValid(org.ragdoll) and org.ragdoll:IsRagdoll() then
        return org.ragdoll
    end

    local owner = org.owner

    if IsValid(owner) then
        if owner:IsPlayer() then
            local rag = owner.FakeRagdoll
            if IsValid(rag) then return rag end
            rag = owner:GetNWEntity("RagdollDeath")
            if IsValid(rag) then return rag end
        elseif owner:IsRagdoll() then
            return owner
        end
    end

    return nil
end

-- ---------------------------------------------------------------------
--  Скелет: кэш нейтральных углов
--  Считается один раз на модель и не зависит от текущего положения куклы.
-- ---------------------------------------------------------------------

local baseCache = {}

local function getBase(model)
    if baseCache[model] then return baseCache[model].base, baseCache[model].ref end

    local probe = ents.Create("prop_ragdoll")
    if not IsValid(probe) then return nil end

    probe:SetModel(model)
    probe:SetPos(Vector(0, 0, 0))
    probe:Spawn()

    local refPhys = probe:GetPhysicsObjectNum(realPhys(probe, 0))
    if not IsValid(refPhys) then probe:Remove() return nil end

    local refAng = refPhys:GetAngles()
    local base = {}

    for i = 1, #R.joints do
        local j = R.joints[i]
        local phys = probe:GetPhysicsObjectNum(realPhys(probe, j.bone))
        if IsValid(phys) then
            local _, b = WorldToLocal(vector_origin, phys:GetAngles(), vector_origin, refAng)
            base[j.bone] = b
        end
    end

    probe:Remove()

    baseCache[model] = { base = base, ref = refAng }
    return base, refAng
end

-- ---------------------------------------------------------------------
--  Привод одного сустава
-- ---------------------------------------------------------------------

local CV_PRIORITY = CreateConVar("hg_rs_priority", "1", FCVAR_ARCHIVE,
    "1 = пока идёт приступ, гасить чужой драйвер поз")

local function driveJoint(rag, j, flexA, extA, base, refAng, power, dir)
    local phys = rag:GetPhysicsObjectNum(realPhys(rag, j.bone))
    if not IsValid(phys) then return end

    local b = base[j.bone]
    if not b then return end

    -- куда уйдёт сустав и насколько жёстко он зафиксируется
    local net   = (flexA - extA) * j.flex * (dir or j.dir)
    local stiff = 0.20 + 0.80 * math.min(flexA + extA, 1)

    local delta = Angle(0, 0, 0)
    if j.axis == "p" then delta.p = net
    elseif j.axis == "y" then delta.y = net
    else delta.r = net end

    -- собираем целевой угол: смещение -> нейтраль кости -> текущая ориентация
    local _, localAng = LocalToWorld(vector_origin, delta, vector_origin, b)
    local _, target   = LocalToWorld(vector_origin, localAng, vector_origin, refAng)

    params.angle          = target
    params.maxangular     = cfg.maxAngular * stiff * power
    params.maxangulardamp = cfg.angDamp * (0.4 + stiff)

    phys:Wake()
    phys:ComputeShadowControl(params)
end

-- ---------------------------------------------------------------------
--  Шаг
-- ---------------------------------------------------------------------

function R.StepMotor(org, dt)
    local s = R.Init(org)
    if not s then return end

    -- Без активного состояния кости не трогаем вообще: обычная физика
    -- куклы должна работать как обычно, иначе ComputeShadowControl
    -- будет перебивать её каждый кадр у всех на сервере.
    if not s.state then
        for k, v in pairs(s.act) do
            s.act[k] = v * math.exp(-dt / 0.3)
        end
        return
    end

    local rag = R.GetRagdoll(org)
    if not IsValid(rag) then
        s.rag = nil
        return
    end
    s.rag = rag

    local model = rag:GetModel() or ""
    local base, refAng = getBase(model)
    if not base then return end

    -- текущая ориентация опорной кости (таз)
    local refPhys = rag:GetPhysicsObjectNum(realPhys(rag, 0))
    if not IsValid(refPhys) then return end
    local refNow = refPhys:GetAngles()

    local power = (cfg.ragPower or 1.0) * (rag.power or 1)

    -- Арбитраж с аддоном поз. Он тоже зовёт ComputeShadowControl из Org Think,
    -- и порядок хуков в Garry's Mod не определён. Пока у нас активное
    -- состояние, снимаем его поле позы: драйверу нечего будет держать.
    if CV_PRIORITY:GetBool() and org.brainfuckv2Posture ~= nil then
        org.brainfuckv2Posture = nil
        rag.brainfuckv2Posture  = nil
    end

    -- считается только для судорожащего сустава, обнуляем один раз до цикла
    s.stretch = 0

    -- сглаживание активации: мышца не может сократиться мгновенно
    local spastic = 0
    if s.spasticDrug then spastic = s.spasticDrug * 0.3 end

    for i = 1, #R.joints do
        local j = R.joints[i]

        local tFlex = s.target[j.flexor]   or 0
        local tExt  = s.target[j.extensor] or 0

        local tau = (j.bone == 1 or j.bone == 10) and cfg.tauSlow or cfg.tauFast
        local k = 1 - math.exp(-dt / tau)

        local aFlex = (s.act[j.flexor]   or 0)
        local aExt  = (s.act[j.extensor] or 0)

        aFlex = aFlex + (tFlex - aFlex) * k
        aExt  = aExt  + (tExt  - aExt ) * k

        s.act[j.flexor]   = aFlex
        s.act[j.extensor] = aExt

        -- спастика: базовый тонус, не зависящий от состояния
        local f = clamp(aFlex + spastic * 0.5, 0, 1)
        local e = clamp(aExt  + spastic,       0, 1)

        local dir = (R.GetDir and R.GetDir(model, j)) or j.dir
        driveJoint(rag, j, f, e, base, refNow, power, dir)

        -- растяжение при судороге: если конечность тянут извне, сустав
        -- начинает двигаться и судорога снимается рефлекторно.
        -- Раньше здесь стоял else с обнулением, из-за которого все суставы
        -- после судорожащего затирали измеренное значение в ноль.
        if s.state == "cramp" and s.crampJoint == j.name then
            local phys = rag:GetPhysicsObjectNum(realPhys(rag, j.bone))
            if IsValid(phys) then
                local av = phys:GetAngleVelocity()
                s.stretch = av:Length() / 150
            end
        end
    end
end

-- ---------------------------------------------------------------------
--  События приступа
-- ---------------------------------------------------------------------

function R.OnSeizureStart(org)
    local owner = org.owner

    -- живой игрок падает: приступ несовместим с удержанием на ногах
    if IsValid(owner) and owner:IsPlayer() and owner:Alive()
        and not IsValid(owner.FakeRagdoll) then
        if hg.Fake then hg.Fake(owner, nil, true) end
    end

    -- снимаем конкурирующие драйверы один раз, чтобы они не боролись
    -- с нами каждый кадр через ComputeShadowControl
    local rag = R.GetRagdoll(org)
    if IsValid(rag) then
        rag.spasm        = nil
        rag.spasmType    = nil
        rag.fencing      = nil
        rag.rigorActive  = nil
    end

    org.rs.seizureStarted = CurTime()
end

function R.OnSeizureEnd(org)
    org.rs.seizureEnded = CurTime()

    -- постприступная спутанность, как в жизни после генерализованного
    -- приступа: сознание угнетено, тонус низкий
    if orgNum(R.OrgConsciousness, org, "OrgConsciousness") > 0.2 and IsValid(org.owner) and org.owner:IsPlayer() then
        timer.Simple(1, function()
            if IsValid(org.owner) and istable(org.rs) then
                org.rs.postictalConfusionUntil = CurTime() + 30
            end
        end)
    end
end

return R
