-- ============================================================
-- 配置：模型等比例缩放
-- ============================================================
local WATCH_SCALE = 2.3

-- ============================================================
-- 多语言表（与医疗平板完全一致）
-- ============================================================
local LANG = {
    ["en"] = {
        PULSE = "Пульс",
        PULSE_BARELY = "Едва прощупывается",
        PULSE_LOW = "Низкий",
        PULSE_TACHY = "Тахикардия",
        PULSE_ELEVATED = "Повышен",
        PULSE_NORMAL = "Норма",

        HEART_BEAT = "СЕРДЦЕБИЕНИЕ",
        HEART_ARREST = "Сердце: ОСТАНОВКА СЕРДЦА",
        HEART_FIB_RISK = "Риск фибрилляции",
        HEART_NORMAL = "Норма",

        BLOOD_VOLUME = "Объём крови",
        BLOOD_NORMAL = "Норма",
        BLOOD_MODERATE = "Умеренная потеря крови",
        BLOOD_SEVERE = "Сильное кровотечение",
        BLOOD_CRITICAL = "КРИТИЧНО — на грани смерти",

        BLOOD_OXYGEN = "Кислород в крови",
        O2_NORMAL = "Норма",
        O2_MILD = "Лёгкая гипоксия",
        O2_MODERATE = "Умеренная гипоксия",
        O2_SEVERE = "Тяжёлая гипоксия",
        O2_CRITICAL = "КРИТИЧНО — гипоксия неизбежна",

        PREFIX = "[Медицинские часы]",
        NOT_EQUIPPED = "Не надеты.",
        NO_DATA = "Ошибка: биологические данные не найдены.",
        NO_CARDIO_DATA = "Данных о сердце нет.",
        MENU_TITLE = "Медицинские часы\nПКМ - меню",
        CHECK_TARGET_VITALS = "Проверить показатели: %s",
        MENU_CHECK = "Проверить показатели",
        MENU_DROP = "Снять часы",
        TOGGLE_ALERT = "Оповещение: %s",
        ALERT_ON = "ВКЛ",
        ALERT_OFF = "ВЫКЛ",
        INVALID_TARGET = "Неверная цель.",
        TARGET_NO_WATCH = "У цели не надеты медицинские часы.",
        TARGET_TOO_FAR = "Цель слишком далеко.",
    },
    ["cn"] = {
        PULSE = "脉搏",
        PULSE_BARELY = "几乎摸不到",
        PULSE_LOW = "偏低",
        PULSE_TACHY = "心动过速",
        PULSE_ELEVATED = "偏高",
        PULSE_NORMAL = "正常",

        HEART_BEAT = "心跳",
        HEART_ARREST = "心脏: 心脏骤停",
        HEART_FIB_RISK = "心室颤动风险",
        HEART_NORMAL = "正常",

        BLOOD_VOLUME = "血容量",
        BLOOD_NORMAL = "正常",
        BLOOD_MODERATE = "中度失血",
        BLOOD_SEVERE = "严重出血",
        BLOOD_CRITICAL = "危急 - 濒临致命",

        BLOOD_OXYGEN = "血氧",
        O2_NORMAL = "正常",
        O2_MILD = "轻度缺氧",
        O2_MODERATE = "中度缺氧",
        O2_SEVERE = "严重缺氧",
        O2_CRITICAL = "危急 - 即将缺氧",

        PREFIX = "[医疗手表]",
        NOT_EQUIPPED = "未装备。",
        NO_DATA = "错误: 未找到生物数据。",
        NO_CARDIO_DATA = "无心脏数据可用。",
        MENU_TITLE = "医疗手表\n右键 - 菜单",
        CHECK_TARGET_VITALS = "检查 %s 的生命体征",
        MENU_CHECK = "检查生命体征",
        MENU_DROP = "丢弃手表",
        TOGGLE_ALERT = "警报: %s",
        ALERT_ON = "开",
        ALERT_OFF = "关",
        INVALID_TARGET = "无效目标。",
        TARGET_NO_WATCH = "目标未佩戴医疗手表。",
        TARGET_TOO_FAR = "目标距离太远。",
    },
    ["ru"] = {
        PULSE = "Пульс",
        PULSE_BARELY = "Едва прощупывается",
        PULSE_LOW = "Низкий",
        PULSE_TACHY = "Тахикардия",
        PULSE_ELEVATED = "Повышен",
        PULSE_NORMAL = "Норма",
        HEART_BEAT = "СЕРДЦЕБИЕНИЕ",
        HEART_ARREST = "Сердце: ОСТАНОВКА СЕРДЦА",
        HEART_FIB_RISK = "Риск фибрилляции",
        HEART_NORMAL = "Норма",
        BLOOD_VOLUME = "Объём крови",
        BLOOD_NORMAL = "Норма",
        BLOOD_MODERATE = "Умеренная потеря крови",
        BLOOD_SEVERE = "Сильное кровотечение",
        BLOOD_CRITICAL = "КРИТИЧНО — на грани смерти",
        BLOOD_OXYGEN = "Кислород в крови",
        O2_NORMAL = "Норма",
        O2_MILD = "Лёгкая гипоксия",
        O2_MODERATE = "Умеренная гипоксия",
        O2_SEVERE = "Тяжёлая гипоксия",
        O2_CRITICAL = "КРИТИЧНО — гипоксия неизбежна",
        PREFIX = "[Медицинские часы]",
        NOT_EQUIPPED = "Не надеты.",
        NO_DATA = "Ошибка: биологические данные не найдены.",
        NO_CARDIO_DATA = "Данных о сердце нет.",
        MENU_TITLE = "Медицинские часы\nПКМ - меню",
        CHECK_TARGET_VITALS = "Проверить показатели: %s",
        MENU_CHECK = "Проверить показатели",
        MENU_DROP = "Снять часы",
        TOGGLE_ALERT = "Оповещение: %s",
        ALERT_ON = "ВКЛ",
        ALERT_OFF = "ВЫКЛ",
        INVALID_TARGET = "Неверная цель.",
        TARGET_NO_WATCH = "У цели не надеты медицинские часы.",
        TARGET_TOO_FAR = "Цель слишком далеко.",
    },
}

-- 获取玩家语言
local function GetPlayerLang(ply)
    local valid = IsValid(ply) and ply:IsPlayer()
    local lang = valid and ply:GetInfo("hg_iem_language") or "auto"
    if lang == "" or lang == "auto" then
        lang = valid and ply:GetInfo("gmod_language") or "en"
    end
    lang = string.lower(lang or "en")
    if lang == "zh" or lang == "zh-cn" or lang == "zh-tw" or lang == "cn" or lang == "chinese" or lang == "中文" then
        return "cn"
    end
    if lang == "ru" or lang == "russian" or lang == "русский" then
        return "ru"
    end
    return "en"
end

-- 翻译函数
local function Tr(ply, key)
    local lang = GetPlayerLang(ply)
    local dict = LANG[lang] or LANG["en"]
    return dict[key] or LANG["en"][key] or key
end

-- ============================================================
-- 格式化数值输出（与医疗平板一致）
-- ============================================================
local function FormatBlood(blood)
    if blood >= 4500 then return "Normal"
    elseif blood >= 3000 then return "Умеренная кровопотеря"
    elseif blood >= 2000 then return "Тяжёлое кровотечение"
    else return "КРИТИЧЕСКИ — почти смертельно" end
end

local function FormatO2(o2)
    if o2 >= 25 then return "Normal"
    elseif o2 >= 20 then return "Лёгкая гипоксия"
    elseif o2 >= 12 then return "Умеренная гипоксия"
    elseif o2 >= 5 then return "Тяжёлая гипоксия"
    else return "КРИТИЧЕСКИ — гипоксия неминуема" end
end

-- ============================================================
-- 服务端
-- ============================================================
if SERVER then
    util.AddNetworkString("MedicalWatchDrop")

    concommand.Add("hg_drop_medical_watch", function(ply, cmd, args)
        if not IsValid(ply) or not ply:Alive() then return end
        if ply.organism and not ply.organism.canmove then return end

        local inv = ply:GetNetVar("Inventory", {})
        if not inv["Weapons"] or not inv["Weapons"]["hg_medical_watch"] then
            return
        end

        local ent = ents.Create("ent_hg_medical_watch")
        if not IsValid(ent) then return end

        ent:SetPos(ply:EyePos() + ply:GetForward() * 10)
        ent:SetAngles(Angle(0, ply:EyeAngles().yaw, 0))
        ent:Spawn()

        local phys = ent:GetPhysicsObject()
        if IsValid(phys) then
            phys:ApplyForceCenter(ply:GetAimVector() * 200 * phys:GetMass())
        end

        inv["Weapons"]["hg_medical_watch"] = nil
        ply:SetNetVar("Inventory", inv)
        ply:SetNWBool("MedicalWatchEquipped", false)

        ply:DoAnimationEvent(ACT_GMOD_GESTURE_MELEE_SHOVE_1HAND)
        ply:EmitSound("npc/footsteps/softshoe_generic6.wav", 75, math.random(90, 110), 1, CHAN_ITEM)
    end)

    concommand.Add("hg_medical_watch_check", function(ply, cmd, args)
        if not IsValid(ply) or not ply:Alive() then return end

        local prefix = Tr(ply, "PREFIX")

        local inv = ply:GetNetVar("Inventory", {})
        if not inv["Weapons"] or not inv["Weapons"]["hg_medical_watch"] then
            ply:ChatPrint(prefix .. " " .. Tr(ply, "NOT_EQUIPPED"))
            return
        end

        local org = ply.organism
        if not org then
            ply:ChatPrint(prefix .. " " .. Tr(ply, "NO_DATA"))
            return
        end

        local lines = {}

        -- ===== 血容量（与医疗平板一致） =====
        if org.blood then
            local bloodStatus
            if org.blood >= 4500 then
                bloodStatus = Tr(ply, "BLOOD_NORMAL")
            elseif org.blood >= 3000 then
                bloodStatus = Tr(ply, "BLOOD_MODERATE")
            elseif org.blood >= 2000 then
                bloodStatus = Tr(ply, "BLOOD_SEVERE")
            else
                bloodStatus = Tr(ply, "BLOOD_CRITICAL")
            end
            table.insert(lines, string.format("%s %s: %d/5000 ml (%s)", prefix, Tr(ply, "BLOOD_VOLUME"), math.Round(org.blood), bloodStatus))
        end

        -- ===== 血氧（与医疗平板一致） =====
        if org.o2 and org.o2[1] then
            local o2 = org.o2[1]
            local o2Status
            if o2 >= 25 then
                o2Status = Tr(ply, "O2_NORMAL")
            elseif o2 >= 20 then
                o2Status = Tr(ply, "O2_MILD")
            elseif o2 >= 12 then
                o2Status = Tr(ply, "O2_MODERATE")
            elseif o2 >= 5 then
                o2Status = Tr(ply, "O2_SEVERE")
            else
                o2Status = Tr(ply, "O2_CRITICAL")
            end
            table.insert(lines, string.format("%s %s: %.1f/30 (%s)", prefix, Tr(ply, "BLOOD_OXYGEN"), o2, o2Status))
        end

        -- ===== 脉搏 =====
        if org.pulse then
            local status
            if org.pulse < 20 then
                status = Tr(ply, "PULSE_BARELY")
            elseif org.pulse < 50 then
                status = Tr(ply, "PULSE_LOW")
            elseif org.pulse > 150 then
                status = Tr(ply, "PULSE_TACHY")
            elseif org.pulse > 90 then
                status = Tr(ply, "PULSE_ELEVATED")
            else
                status = Tr(ply, "PULSE_NORMAL")
            end
            table.insert(lines, string.format("%s %s: %d bpm (%s)", prefix, Tr(ply, "PULSE"), math.Round(org.pulse), status))
        end

        -- ===== 心率/心脏 =====
        if org.heartstop then
            table.insert(lines, prefix .. " " .. Tr(ply, "HEART_ARREST"))
        elseif org.heartbeat then
            if org.heartbeat > 200 then
                table.insert(lines, string.format("%s %s: %d bpm (%s)", prefix, Tr(ply, "HEART_BEAT"), math.Round(org.heartbeat), Tr(ply, "HEART_FIB_RISK")))
            else
                table.insert(lines, string.format("%s %s: %d bpm (%s)", prefix, Tr(ply, "HEART_BEAT"), math.Round(org.heartbeat), Tr(ply, "HEART_NORMAL")))
            end
        end

        if #lines == 0 then
            ply:ChatPrint(prefix .. " " .. Tr(ply, "NO_CARDIO_DATA"))
            return
        end

        for _, txt in ipairs(lines) do
            ply:ChatPrint(txt)
        end
        ply:EmitSound("buttons/button14.wav", 60, 100)
    end)

    -- 新增：检查其他玩家的腕表
    concommand.Add("hg_medical_watch_check_target", function(ply, cmd, args)
        if not IsValid(ply) or not ply:Alive() then return end

        local target = Entity(tonumber(args[1]))
        if not IsValid(target) or not target:IsPlayer() or not target:Alive() then
            ply:ChatPrint(Tr(ply, "INVALID_TARGET"))
            return
        end

        -- 检查目标是否佩戴腕表
        local inv = target:GetNetVar("Inventory", {})
        if not inv["Weapons"] or not inv["Weapons"]["hg_medical_watch"] then
            ply:ChatPrint(Tr(ply, "TARGET_NO_WATCH"))
            return
        end

        -- 距离限制（可选）
        if ply:GetPos():DistToSqr(target:GetPos()) > 6000 then
            ply:ChatPrint(Tr(ply, "TARGET_TOO_FAR"))
            return
        end

        local prefix = Tr(ply, "PREFIX") .. ""
        local org = target.organism
        if not org then
            ply:ChatPrint(prefix .. " " .. Tr(ply, "NO_DATA"))
            return
        end

        local lines = {}

        -- 血容量
        if org.blood then
            local bloodStatus
            if org.blood >= 4500 then
                bloodStatus = Tr(ply, "BLOOD_NORMAL")
            elseif org.blood >= 3000 then
                bloodStatus = Tr(ply, "BLOOD_MODERATE")
            elseif org.blood >= 2000 then
                bloodStatus = Tr(ply, "BLOOD_SEVERE")
            else
                bloodStatus = Tr(ply, "BLOOD_CRITICAL")
            end
            table.insert(lines, string.format("%s %s: %d/5000 ml (%s)", prefix, Tr(ply, "BLOOD_VOLUME"), math.Round(org.blood), bloodStatus))
        end

        -- 血氧
        if org.o2 and org.o2[1] then
            local o2 = org.o2[1]
            local o2Status
            if o2 >= 25 then
                o2Status = Tr(ply, "O2_NORMAL")
            elseif o2 >= 20 then
                o2Status = Tr(ply, "O2_MILD")
            elseif o2 >= 12 then
                o2Status = Tr(ply, "O2_MODERATE")
            elseif o2 >= 5 then
                o2Status = Tr(ply, "O2_SEVERE")
            else
                o2Status = Tr(ply, "O2_CRITICAL")
            end
            table.insert(lines, string.format("%s %s: %.1f/30 (%s)", prefix, Tr(ply, "BLOOD_OXYGEN"), o2, o2Status))
        end

        -- 脉搏
        if org.pulse then
            local status
            if org.pulse < 20 then
                status = Tr(ply, "PULSE_BARELY")
            elseif org.pulse < 50 then
                status = Tr(ply, "PULSE_LOW")
            elseif org.pulse > 150 then
                status = Tr(ply, "PULSE_TACHY")
            elseif org.pulse > 90 then
                status = Tr(ply, "PULSE_ELEVATED")
            else
                status = Tr(ply, "PULSE_NORMAL")
            end
            table.insert(lines, string.format("%s %s: %d bpm (%s)", prefix, Tr(ply, "PULSE"), math.Round(org.pulse), status))
        end

        -- 心率/心脏
        if org.heartstop then
            table.insert(lines, prefix .. " " .. Tr(ply, "HEART_ARREST"))
        elseif org.heartbeat then
            if org.heartbeat > 200 then
                table.insert(lines, string.format("%s %s: %d bpm (%s)", prefix, Tr(ply, "HEART_BEAT"), math.Round(org.heartbeat), Tr(ply, "HEART_FIB_RISK")))
            else
                table.insert(lines, string.format("%s %s: %d bpm (%s)", prefix, Tr(ply, "HEART_BEAT"), math.Round(org.heartbeat), Tr(ply, "HEART_NORMAL")))
            end
        end

        if #lines == 0 then
            ply:ChatPrint(prefix .. " " .. Tr(ply, "NO_CARDIO_DATA"))
            return
        end

        for _, txt in ipairs(lines) do
            ply:ChatPrint(txt)
        end
        ply:EmitSound("buttons/button14.wav", 60, 100)
    end)

    concommand.Add("hg_medical_watch_toggle_alert", function(ply)
        if not IsValid(ply) or not ply:Alive() then return end
        local cur = ply:GetNWBool("MedicalWatchAlertEnabled", true)
        ply:SetNWBool("MedicalWatchAlertEnabled", not cur)
        ply:EmitSound("buttons/button14.wav", 60, 100)
    end)

    hook.Add("OnNetVarSet", "MedicalWatchSync", function(index, key, var)
        if key == "Inventory" then
            local ply = Entity(index)
            if IsValid(ply) and ply:IsPlayer() then
                local hasWatch = var and var["Weapons"] and var["Weapons"]["hg_medical_watch"] ~= nil
                ply:SetNWBool("MedicalWatchEquipped", hasWatch)
            end
        end
    end)

    hook.Add("PlayerSpawn", "MedicalWatchSpawnSync", function(ply)
        local inv = ply:GetNetVar("Inventory", {})
        local hasWatch = inv["Weapons"] and inv["Weapons"]["hg_medical_watch"] ~= nil
        ply:SetNWBool("MedicalWatchEquipped", hasWatch)
        ply:SetNWBool("MedicalWatchAlertEnabled", true)
    end)

    -- ===== 腕表健康警报 =====
    local mwAlertNext = 0
    hook.Add("Think", "MedicalWatchAlert", function()
        -- писк/сигналы идут с шагом 0.5-1 с, обход 10 раз в секунду более чем достаточен
        local mwNow = CurTime()
        if mwAlertNext > mwNow then return end
        mwAlertNext = mwNow + 0.1
        for _, ply in ipairs(player.GetAll()) do
            if not IsValid(ply) or not ply:Alive() then continue end
    
            local inv = ply:GetNetVar("Inventory", {})
            
            if not ply:GetNWBool("MedicalWatchAlertEnabled", true) then
                continue
            end
    
            if not inv["Weapons"] or not inv["Weapons"]["hg_medical_watch"] then
                ply._mwAlert = nil
                continue
            end
    
            local org = ply.organism
            if not org then continue end
    
            ply._mwAlert = ply._mwAlert or {}
            local alert = ply._mwAlert
    
            -- ===== 左臂截肢自动丢弃腕表 =====
            if org.larmamputated and not alert.armAmputatedDropped then
                alert.armAmputatedDropped = true
                -- 执行丢弃逻辑
                local ent = ents.Create("ent_hg_medical_watch")
                if IsValid(ent) then
                    ent:SetPos(ply:GetPos() + Vector(0, 0, 10))
                    ent:SetAngles(Angle(0, ply:EyeAngles().yaw, 0))
                    ent:Spawn()
                    local phys = ent:GetPhysicsObject()
                    if IsValid(phys) then
                        phys:ApplyForceCenter(Vector(0, 0, 100) + VectorRand(-50, 50))
                    end
                    inv["Weapons"]["hg_medical_watch"] = nil
                    ply:SetNetVar("Inventory", inv)
                    ply:SetNWBool("MedicalWatchEquipped", false)
                    ply:EmitSound("npc/footsteps/softshoe_generic6.wav", 75, math.random(90, 110), 1, CHAN_ITEM)
                end
            end
    
            -- ---- Flatline（心脏骤停） ----
            if org.heartstop and not alert.flatlineEmitted then
                alert.flatlineEmitted = true
                hg.GetCurrentCharacter(ply):EmitSound("hl1/fvox/flatline.wav", 100, 100, 0.75, CHAN_AUTO)
            end
            if org.pulse > 10 and org.heartbeat > 70 then
                alert.flatlineEmitted = false
            end
    
            -- ---- Beep（心率/血量/血氧异常） ----
            local pulseLow = org.pulse and org.pulse < 32.5
            local bloodLow = org.blood and org.blood < 3000
            local o2Low = org.o2 and org.o2[1] < 10
            local shouldBeep = pulseLow or bloodLow or o2Low
    
            if shouldBeep and not alert.flatlineEmitted then
                local beepInterval = 0
                if (org.pulse and org.pulse < 20) or (org.blood and org.blood < 2000) then
                    beepInterval = 0.5
                else
                    beepInterval = 1.0
                end
    
                alert.beepTimer = alert.beepTimer or 0
                if CurTime() >= alert.beepTimer then
                    hg.GetCurrentCharacter(ply):EmitSound("hl1/fvox/beep.wav", 75, 100, 0.25)
                    alert.beepTimer = CurTime() + beepInterval
                end
            else
                alert.beepTimer = nil
            end
        end
    end)

    hook.Add("PlayerDeath", "MedicalWatchDropOnDeath", function(ply)
        local inv = ply:GetNetVar("Inventory", {})
        if not inv["Weapons"] or not inv["Weapons"]["hg_medical_watch"] then
            return
        end
    
        -- 创建掉落物
        local ent = ents.Create("ent_hg_medical_watch")
        if not IsValid(ent) then return end
    
        ent:SetPos(ply:GetPos() + Vector(0, 0, 10))
        ent:SetAngles(Angle(0, ply:EyeAngles().yaw, 0))
        ent:Spawn()
    
        local phys = ent:GetPhysicsObject()
        if IsValid(phys) then
            phys:ApplyForceCenter(Vector(0, 0, 100) + VectorRand(-50, 50))
        end
    
        -- 从 Inventory 移除
        inv["Weapons"]["hg_medical_watch"] = nil
        ply:SetNetVar("Inventory", inv)
        ply:SetNWBool("MedicalWatchEquipped", false)
    end)
end

-- ============================================================
-- 客户端
-- ============================================================
if CLIENT then
    local WatchModels = {}
    local WatchData = {}

    local function CleanupWatchModel(ply)
        local idx = IsValid(ply) and ply:EntIndex() or nil
        if not idx then return end
        if IsValid(WatchModels[idx]) then
            WatchModels[idx]:Remove()
        end
        WatchModels[idx] = nil
        WatchData[idx] = nil
    end

    local function GetWatchModel(ply)
        local idx = ply:EntIndex()
        if IsValid(WatchModels[idx]) then
            return WatchModels[idx]
        end

        if WatchModels[idx] then
            WatchModels[idx] = nil
        end

        local mdl = ClientsideModel("models/models/genomecodex_prop.mdl")
        if IsValid(mdl) then
            mdl:SetNoDraw(true)
            mdl:SetModelScale(WATCH_SCALE)
            WatchModels[idx] = mdl
        end
        return mdl
    end

    local function RenderWatchOnEntity(ply, ent)
        if not IsValid(ent) then return end
        if ent.NotSeen == true or ent.shouldTransmit == false then return end

        local bone = ent:LookupBone("ValveBiped.Bip01_L_Forearm")
        if not bone or bone < 0 then return end

        local matrix = ent:GetBoneMatrix(bone)
        if not matrix then return end

        local mdl = GetWatchModel(ply)
        if not IsValid(mdl) then return end

        local bonePos, boneAng = matrix:GetTranslation(), matrix:GetAngles()
        local offsetPos = Vector(11, 4.2, 3)
        local offsetAng = Angle(0, 180, -60)
        local pos, ang = LocalToWorld(offsetPos, offsetAng, bonePos, boneAng)

        local org = ply.organism
        local skin = 0
        if org then
            if org.pulse < 10 and org.heartbeat < 70 then
                skin = 3
            elseif (org.pulse and (org.pulse < 30 or org.heartbeat > 250)) then
                skin = 2
            elseif (org.pulse and (org.pulse < 50 or org.heartbeat > 200)) then
                skin = 1
            else
                skin = 0
            end
        end
        mdl:SetSkin(skin)
        mdl:SetModelScale(WATCH_SCALE)
        mdl:SetRenderOrigin(pos)
        mdl:SetRenderAngles(ang)
        mdl:SetupBones()
        mdl:DrawModel()

        local idx = ply:EntIndex()
        WatchData[idx] = WatchData[idx] or {}
        local data = WatchData[idx]

        if CurTime() > (data.nextUpdate or 0) then
            if org then
                data.pulse = math.Round(org.pulse or 0)
                data.heart = math.Round(org.heartbeat or 0)

                if org.pulse then
                    if org.pulse < 20 then
                        data.pulseStatus = "Barely"
                    elseif org.pulse < 50 then
                        data.pulseStatus = "Low"
                    elseif org.pulse > 150 then
                        data.pulseStatus = "Tachy"
                    elseif org.pulse > 90 then
                        data.pulseStatus = "High"
                    else
                        data.pulseStatus = "Normal"
                    end
                end

                if org.heartstop then
                    data.heartStatus = "ARREST"
                elseif org.heartbeat and org.heartbeat > 200 then
                    data.heartStatus = "Fib.Risk"
                else
                    data.heartStatus = "Normal"
                end
            end
            data.nextUpdate = CurTime() + 0.3
        end
    end

    local function GetPlayerFromEntity(ent)
        if not IsValid(ent) then return nil end
        if ent:IsPlayer() then return ent end
        -- 如果是 ragdoll，尝试获取关联玩家（参照 PDA 的 RagdollOwner 方式）
        local ply = ent:GetNWEntity("ply") or ent:GetNWEntity("RagdollOwner")
        if IsValid(ply) and ply:IsPlayer() then return ply end
        -- 遍历所有玩家进行比对（处理 FakeRagdoll 和 RagdollDeath）
        for _, p in ipairs(player.GetAll()) do
            if p.FakeRagdoll == ent or p:GetNWEntity("FakeRagdoll") == ent or p:GetNWEntity("RagdollDeath") == ent then
                return p
            end
        end
        return nil
    end

    -- 安全获取实体名称（参照 PDA 的 DrawHUD 实现）
    local function GetEntityName(ent)
        if not IsValid(ent) then return "Неизвестно" end
        if ent.GetPlayerName then
            local name = ent:GetPlayerName()
            if name and name ~= "" then return name end
        end
        if ent.Name then
            local name = ent:Name()
            if name and name ~= "" then return name end
        end
        if ent.GetClass then
            return ent:GetClass()
        end
        return "Неизвестно"
    end

    hook.Add("radialOptions", "MedicalWatchRadialMenu", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
    
        local inv = ply:GetNetVar("Inventory", {})
        if not inv["Weapons"] or not inv["Weapons"]["hg_medical_watch"] then return end
    
        local organism = ply.organism or {}
        if not ply:Alive() or organism.otrub or not organism.canmove then return end
    
        hg.radialOptions = hg.radialOptions or {}
    
        local title = Tr(ply, "MENU_TITLE")
    
        local entry = {
            [1] = function(mouseClick)
                if mouseClick == 1 then
                    RunConsoleCommand("hg_medical_watch_check")
                    return 0
                else
                    -- 获取当前警报状态，生成动态文字
                    local enabled = ply:GetNWBool("MedicalWatchAlertEnabled", true)
                    local toggleLabel = Tr(ply, "TOGGLE_ALERT"):format(enabled and Tr(ply, "ALERT_ON") or Tr(ply, "ALERT_OFF"))
    
                    local subMenu = {
                        {[1] = function() RunConsoleCommand("hg_medical_watch_check") end, [2] = Tr(ply, "MENU_CHECK")},
                        {[1] = function() RunConsoleCommand("hg_drop_medical_watch") end, [2] = Tr(ply, "MENU_DROP")},
                        {[1] = function() RunConsoleCommand("hg_medical_watch_toggle_alert") end, [2] = toggleLabel},
                    }
                    hg.CreateRadialMenu(subMenu)
                    return -1
                end
            end,
            [2] = title
        }
    
        hg.radialOptions[#hg.radialOptions + 1] = entry
    end)

    -- ===== 渲染注入 =====
    hook.Add("Initialize", "MedicalWatchInject", function()
        local oldDrawPlayerRagdoll = DrawPlayerRagdoll

        if not oldDrawPlayerRagdoll then
            hook.Add("PostDrawTranslucentRenderables", "MedicalWatchFallback", function(bDrawingDepth, bDrawingSkybox)
                if bDrawingDepth or bDrawingSkybox then return end
                for _, ply in ipairs(player.GetAll()) do
                    if not ply:GetNWBool("MedicalWatchEquipped", false) then
                        CleanupWatchModel(ply)
                        continue
                    end
            
                    -- 只对活着的玩家或 FakeRagdoll 显示
                    local ent = ply
                    if IsValid(ply:GetNWEntity("FakeRagdoll")) then
                        ent = ply:GetNWEntity("FakeRagdoll")
                    end
            
                    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then
                        if not IsValid(ply:GetNWEntity("FakeRagdoll")) then
                            CleanupWatchModel(ply)
                            continue
                        end
                    end
            
                    RenderWatchOnEntity(ply, ent)
                end
            end)
            return
        end

        _G.DrawPlayerRagdoll = function(ent, ply)
            oldDrawPlayerRagdoll(ent, ply)
        
            if not IsValid(ply) then return end
            if not ply:GetNWBool("MedicalWatchEquipped", false) then
                CleanupWatchModel(ply)
                return
            end
        
            if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then
                if not IsValid(ply:GetNWEntity("FakeRagdoll")) then
                    CleanupWatchModel(ply)
                    return
                end
            end
        
            RenderWatchOnEntity(ply, ent)
        end
    end)

    hook.Add("PostPlayerDraw", "MedicalWatchCleanupOnly", function(ply)
        if not IsValid(ply) then return end
        if not ply:GetNWBool("MedicalWatchEquipped", false) then
            CleanupWatchModel(ply)
        end
    end)

    hook.Add("PlayerSpawn", "MedicalWatchCleanupSpawn", function(ply)
        CleanupWatchModel(ply)
    end)

    hook.Add("EntityRemoved", "MedicalWatchCleanup", function(ent)
        if ent:IsPlayer() then
            CleanupWatchModel(ent)
        end
    end)

    timer.Create("MedicalWatchOrphanSweep", 1, 0, function()
        for idx, mdl in pairs(table.Copy(WatchModels)) do
            local ply = Entity(idx)
            local shouldExist = IsValid(ply) and ply:IsPlayer() and ply:GetNWBool("MedicalWatchEquipped", false)
            if not shouldExist then
                if IsValid(mdl) then mdl:Remove() end
                WatchModels[idx] = nil
                WatchData[idx] = nil
            end
        end
    end)

    -- 新增：检查其他佩戴腕表的玩家
    hook.Add("radialOptions", "MedicalWatchCheckOther", function()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() then return end
        if not ply.organism or ply.organism.otrub or not ply.organism.canmove then return end
    
        local tr = hg.eyeTrace(ply)
        if not IsValid(tr.Entity) then return end
    
        -- 先获取玩家（参照 PDA 的 RagdollOwner 处理）
        local target = nil
        if tr.Entity:IsPlayer() then
            target = tr.Entity
        elseif tr.Entity:IsRagdoll() then
            -- 尝试通过 hg.RagdollOwner 获取（如果存在）
            target = hg.RagdollOwner and hg.RagdollOwner(tr.Entity) or nil
            if not IsValid(target) then
                target = GetPlayerFromEntity(tr.Entity)
            end
        else
            target = GetPlayerFromEntity(tr.Entity)
        end
    
        if not IsValid(target) then return end
        if target == ply then return end
        if not target:Alive() then return end  -- 只检查活着的玩家
        if not target:GetNWBool("MedicalWatchEquipped", false) then return end
        if ply:GetPos():DistToSqr(target:GetPos()) > 6000 then return end
    
        hg.radialOptions = hg.radialOptions or {}
        local option = {
            function()
                -- 确保传递的是玩家索引
                RunConsoleCommand("hg_medical_watch_check_target", target:EntIndex())
            end,
            -- 使用安全名称函数（参照 PDA 的 DrawHUD）
            Tr(ply, "CHECK_TARGET_VITALS"):format(GetEntityName(target))
        }
        table.insert(hg.radialOptions, option)
    end)
end