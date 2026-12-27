-- Z-City "Reality Gun" — реалистичная тяжесть оружия
-- Оружие в руке тяжелее: медленнее достаётся/убирается
-- медленнее мушка доворачивается, плюс вес влияет на движение (Z-City CalculateWeight)
-- Работает через нативные поля Z-City: SWEP.Ergonomics (чем меньше — тем медленнее все действия)
-- и SWEP.weight (движение/отдача/покачивание)

-- Настройки (консоль):
-- rg_heavy 1.6   общий множитель тяжести 
-- rg_drawslow 2  множитель замедления доставания/убирания (

local function getHeavy() return GetConVar("rg_heavy") and GetConVar("rg_heavy"):GetFloat() or 1.7 end
local function getDrawSlow() return GetConVar("rg_drawslow") and GetConVar("rg_drawslow"):GetFloat() or 2.2 end

CreateConVar("rg_heavy", "1.7", {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Множитель веса оружия (Reality Gun)", 1, 5)
CreateConVar("rg_drawslow", "2.2", {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Множитель замедления доставания (Reality Gun)", 1, 5)

local function applySWEP(SWEP)
    if not istable(SWEP) then return end
    if not (SWEP.weight or SWEP.Ergonomics or SWEP.CooldownDeploy) then return end

    local heavy = getHeavy()
    local drawslow = getDrawSlow()

    -- вес: выше = тяжелее на бегу/в отдаче
    if SWEP.weight and not SWEP.RG_Weight then
        SWEP.RG_Weight = SWEP.weight
    end
    if SWEP.RG_Weight then
        SWEP.weight = SWEP.RG_Weight * heavy
    end

    -- эргономика: ниже = медленнее доставать/убирать/доводить мушку
    if SWEP.Ergonomics and not SWEP.RG_Ergonomics then
        SWEP.RG_Ergonomics = SWEP.Ergonomics
    end
    if SWEP.RG_Ergonomics then
        SWEP.Ergonomics = SWEP.RG_Ergonomics / drawslow
    end
end

if SERVER then
    AddCSLuaFile()

    hook.Add("InitPostEntity", "RG_ApplyAll", function()
        timer.Simple(0.1, function()
            for _, class in ipairs(weapons.GetList()) do
                local SWEP = weapons.GetStored(class.ClassName)
                if SWEP then applySWEP(SWEP) end
            end
            print("[RealityGun] Применено к оружию: rg_heavy=" .. getHeavy() .. ", rg_drawslow=" .. getDrawSlow())
        end)
    end)

    -- Новые SWEP-ы (аккуратно применяем если ещё не применяли)
    hook.Add("OnEntityCreated", "RG_ApplyNew", function(ent)
        if not ent or not ent:IsWeapon() then return end
        timer.Simple(0, function()
            if not IsValid(ent) then return end
            local SWEP = weapons.GetStored(ent:GetClass())
            if SWEP then applySWEP(SWEP) end
        end)
    end)

    concommand.Add("rg_reload", function()
        for _, class in ipairs(weapons.GetList()) do
            local SWEP = weapons.GetStored(class.ClassName)
            if SWEP then applySWEP(SWEP) end
        end
        print("[RealityGun] rg_reload применён")
    end)
end

-- CLIENT: те же SWEP-таблицы на клиенте (deploy считается там же в predict)
if CLIENT then
    hook.Add("InitPostEntity", "RG_ApplyAll_C", function()
        timer.Simple(0.1, function()
            for _, class in ipairs(weapons.GetList()) do
                local SWEP = weapons.GetStored(class.ClassName)
                if SWEP then applySWEP(SWEP) end
            end
        end)
    end)

    concommand.Add("rg_reload", function()
        for _, class in ipairs(weapons.GetList()) do
            local SWEP = weapons.GetStored(class.ClassName)
            if SWEP then applySWEP(SWEP) end
        end
    end)
end