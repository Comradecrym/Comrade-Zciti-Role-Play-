if SERVER then
    util.AddNetworkString("ZCity_SyncFiremode")
end

-- УЛЬТИМАТИВНЫЙ ДЕТЕКТОР АВТОМАТИЧЕСКОГО ОРУЖИЯ (Исключает кулаки и холодное оружие)
local function IsAutomaticWeapon(wep)
    if not IsValid(wep) then return false end
    
    -- ИСКЛЮЧЕНИЕ КУЛАКОВ И ХОЛОДНОГО ОРУЖИЯ (Melees)
    -- Проверяем по названию класса оружия
    local class = wep:GetClass():lower()
    local meleeKeywords = {"fist", "hands", "punch", "knife", "mele", "bat", "crowbar", "axe", "sword", "jof", "m9k_fists", "tfa_fists", "hl2_fists", "kick"}
    for _, keyword in ipairs(meleeKeywords) do
        if class:find(keyword) then return false end
    end
    
    -- Проверяем по типу патронов или внутренним флагам
    if wep.IsMelee or wep.IsMeleeWeapon or wep.IsKnife then return false end
    if wep.Primary and (wep.Primary.Ammo == "none" or wep.Primary.Ammo == "") and not wep.IsGun then
        -- Если у оружия нет патронов в конфиге и это не огнестрел, отсекаем его
        if not class:find("gun") and not class:find("pistol") and not class:find("rifle") then
            return false
        end
    end

    -- РАЗРЕШЕНИЕ ДЛЯ АВТОМАТИЧЕСКОГО ОГНЕСТРЕЛА
    -- Если у оружия прописан автоматический огонь в базе Primary — оно подходит
    if wep.Primary and wep.Primary.Automatic == true then return true end
    
    -- Если это кастомная база (TFA, CW, ArcCW, HL2) и в ней есть зажим
    if wep.IsAutomatic or wep.SelectiveFire then return true end
    
    -- Резервная проверка по названию класса пушки (для модов Z-City)
    local autoKeywords = {"ak", "m4", "mp5", "uzi", "pkm", "m249", "mac", "g36", "scar", "hk", "glock18", "ar15", "smg", "rifle", "mg", "auto", "glock"}
    for _, keyword in ipairs(autoKeywords) do
        if class:find(keyword) then return true end
    end
    
    return false
end

-- КОМАНДА ПЕРЕКЛЮЧЕНИЯ (Работает только через бинд в консоли)
concommand.Add("zcity_switch_firemode", function(ply, cmd, args)
    if not IsValid(ply) or not ply:Alive() then return end
    
    local wep = ply:GetActiveWeapon()
    if not IsAutomaticWeapon(wep) then return end

    if not wep.OrigPrimaryDelay then wep.OrigPrimaryDelay = (wep.Primary and wep.Primary.Delay) or 0.1 end

    -- Переключение: 0 = Автоматический, 1 = Одиночный
    wep.CurrentFireMode = wep.CurrentFireMode or 0
    wep.CurrentFireMode = wep.CurrentFireMode + 1
    if wep.CurrentFireMode > 1 then wep.CurrentFireMode = 0 end

    if SERVER then
        -- Реалистичные звуки переключателя режимов
        if wep.CurrentFireMode == 0 then
            ply:EmitSound("weapons/smg1/switch_single.wav", 60, 105)
        else
            ply:EmitSound("weapons/smg1/switch_burst.wav", 60, 85)
        end
        
        -- Синхронизация с клиентом
        net.Start("ZCity_SyncFiremode")
            net.WriteEntity(wep)
            net.WriteInt(wep.CurrentFireMode, 4)
        net.Broadcast()
    end
end)

if CLIENT then
    net.Receive("ZCity_SyncFiremode", function()
        local wep = net.ReadEntity()
        local mode = net.ReadInt(4)
        if IsValid(wep) then wep.CurrentFireMode = mode end
    end)

    hook.Add("radialOptions", "ZCity_FiremodeRadial", function()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() then return end
        if not IsAutomaticWeapon(ply:GetActiveWeapon()) then return end

        hg.radialOptions[#hg.radialOptions + 1] = {
            [1] = function()
                RunConsoleCommand("zcity_switch_firemode")
            end,
            [2] = function()
                return "Режим огня"
            end
        }
    end)
end

-- КОНТРОЛЬ ЗАЖИМА ЛКМ ДЛЯ ОДИНОЧНОГО РЕЖИМА
hook.Add("PlayerTick", "ZCity_ForceFiremodeControl", function(ply, mv)
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or not IsAutomaticWeapon(wep) or not wep.CurrentFireMode then return end

    local mode = wep.CurrentFireMode
    local isFiring = ply:KeyDown(IN_ATTACK)

    -- Если включен Одиночный режим
    if mode == 1 then
        if isFiring then
            if not wep.ZCityHasFiredSingle then
                wep.ZCityHasFiredSingle = true -- Разрешаем только один выстрел при клике
            else
                -- Искусственно сдвигаем таймер выстрела оружия вперед, блокируя зажим
                if wep.SetNextPrimaryFire then wep:SetNextPrimaryFire(CurTime() + 0.1) end
                if wep.SetNextAttack then wep:SetNextAttack(CurTime() + 0.1) end
            end
        else
            wep.ZCityHasFiredSingle = false -- Сбрасываем флаг, когда игрок отпустил ЛКМ
        end
    end
end)