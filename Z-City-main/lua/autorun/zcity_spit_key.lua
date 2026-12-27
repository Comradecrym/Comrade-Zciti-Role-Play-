-- ZCity Spit Key
-- Плевок без SWEP. Рекомендуемая клавиша: P.

local NET_NAME = "ZCitySpit_Request"
local NET_MOUTH = "ZCitySpit_Mouth"

-- Серверные настройки
local SPIT_COOLDOWN = 0.8
local SPIT_SPEED = 430
local SPIT_GRAVITY = 420
local SPIT_LIFETIME = 4
local SPIT_STEP = 0.015
local SPIT_SPRITE = "zcity_spit/spit.vmt"
local SPIT_SOUND = "zcity_spit/spit.mp3"
local SPITS_TO_VOMIT = 5

if SERVER then
    AddCSLuaFile()

    util.AddNetworkString(NET_NAME)
    util.AddNetworkString(NET_MOUTH)

    resource.AddFile("materials/zcity_spit/spit.vmt")
    resource.AddFile("materials/zcity_spit/spit.vtf")
    resource.AddFile("sound/zcity_spit/spit.mp3")

    local function removeProjectile(sprite, timerName)
        if timer.Exists(timerName) then
            timer.Remove(timerName)
        end

        if IsValid(sprite) then
            sprite:Remove()
        end
    end

    local function getHitPlayer(ent)
        if not IsValid(ent) then return nil end

        if ent:IsPlayer() then
            return ent
        end

        -- У ZCity FakeRagdoll хранит владельца как NWEntity "ply".
        local ragOwner = ent:GetNWEntity("ply")
        if IsValid(ragOwner) and ragOwner:IsPlayer() then
            return ragOwner
        end

        -- Запасной вариант для некоторых версий/модулей ZCity.
        if IsValid(ent.ply) and ent.ply:IsPlayer() then
            return ent.ply
        end

        return nil
    end

    local function registerSpitHit(owner, ent)
        local target = getHitPlayer(ent)
        if not IsValid(target) or not target:Alive() or target == owner then return end

        target.ZCitySpitHits = (target.ZCitySpitHits or 0) + 1

        if target.ZCitySpitHits < SPITS_TO_VOMIT then return end
        target.ZCitySpitHits = 0

        -- Используем родную механику рвоты ZCity.
        if hg and hg.organism and isfunction(hg.organism.Vomit) then
            hg.organism.Vomit(target)
        end
    end

    local function impactSpit(owner, tr)
        -- Белое пятно как в исходном Spit SWEP.
        -- Небольшой запас по обе стороны поверхности помогает decal попасть и на entity.
        util.Decal(
            "PaintWhite",
            tr.HitPos + tr.HitNormal * 3,
            tr.HitPos - tr.HitNormal * 3,
            owner
        )

        local effect = EffectData()
        effect:SetOrigin(tr.HitPos)
        effect:SetNormal(tr.HitNormal)
        util.Effect("GlassImpact", effect, true, true)

        -- Любая часть тела считается: обычный player и его FakeRagdoll.
        registerSpitHit(owner, tr.Entity)
    end

    local function spawnSpit(owner)
        if not IsValid(owner) or not owner:IsPlayer() or not owner:Alive() then return end

        local aim = owner:GetAimVector()
        if not isvector(aim) or aim:LengthSqr() <= 0 then return end
        aim:Normalize()

        local startPos = owner:EyePos() + aim * 7 + Vector(0, 0, -2)

        local sprite = ents.Create("env_sprite")
        if not IsValid(sprite) then return end

        sprite:SetKeyValue("model", SPIT_SPRITE)
        sprite:SetKeyValue("rendercolor", "215 215 215")
        sprite:SetKeyValue("scale", "0.022")
        sprite:SetKeyValue("rendermode", "5")
        sprite:SetKeyValue("spawnflags", "1")
        sprite:SetPos(startPos)
        sprite:SetOwner(owner)
        sprite:Spawn()
        sprite:Activate()

        sound.Play(SPIT_SOUND, owner:EyePos(), 78, math.random(96, 104), 1)

        -- Сообщаем всем клиентам, чтобы на короткое время слегка открыть рот.
        net.Start(NET_MOUTH)
            net.WriteEntity(owner)
        net.Broadcast()

        local velocity = aim * SPIT_SPEED
        local gravity = Vector(0, 0, -SPIT_GRAVITY)
        local currentPos = startPos
        local born = CurTime()
        local timerName = "ZCitySpit_Projectile_" .. sprite:EntIndex()

        timer.Create(timerName, SPIT_STEP, 0, function()
            if not IsValid(sprite) then
                timer.Remove(timerName)
                return
            end

            if CurTime() - born >= SPIT_LIFETIME then
                removeProjectile(sprite, timerName)
                return
            end

            velocity = velocity + gravity * SPIT_STEP
            local nextPos = currentPos + velocity * SPIT_STEP

            local tr = util.TraceHull({
                start = currentPos,
                endpos = nextPos,
                mins = Vector(-1.25, -1.25, -1.25),
                maxs = Vector(1.25, 1.25, 1.25),
                filter = {owner, sprite},
                mask = MASK_SHOT
            })

            if tr.Hit then
                impactSpit(owner, tr)
                removeProjectile(sprite, timerName)
                return
            end

            currentPos = nextPos
            sprite:SetPos(currentPos)
        end)
    end

    net.Receive(NET_NAME, function(_, ply)
        if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end

        local now = CurTime()
        if (ply.ZCitySpitNext or 0) > now then return end
        ply.ZCitySpitNext = now + SPIT_COOLDOWN

        spawnSpit(ply)
    end)

    hook.Add("PlayerDisconnected", "ZCitySpit_ClearCooldown", function(ply)
        ply.ZCitySpitNext = nil
        ply.ZCitySpitHits = nil
    end)

    hook.Add("PlayerSpawn", "ZCitySpit_ClearHitCount", function(ply)
        ply.ZCitySpitHits = 0
    end)
end

if CLIENT then
    local localNextRequest = 0

    -- Короткая анимация рта при плевке.
    -- ZCity сам использует эти flex'ы для голосового чата, поэтому мы работаем
    -- через ту же систему и не трогаем кости/модель игрока.
    local MOUTH_DURATION = 0.28
    local MOUTH_OPEN = 0.48
    local activeMouth = {}

    local mouthFlexes = {
        {name = "jaw_drop",        mul = 1.00},
        {name = "left_mouth_drop", mul = 0.55},
        {name = "right_mouth_drop",mul = 0.55},
        {name = "lower_lip",       mul = 0.40}
    }

    local function getMouthEntity(ply)
        if not IsValid(ply) then return nil end
        if IsValid(ply.FakeRagdoll) then return ply.FakeRagdoll end
        return ply
    end

    local function spitMouthWeight(data)
        local elapsed = CurTime() - data.started
        if elapsed < 0 or elapsed >= MOUTH_DURATION then return 0 end

        -- Быстро приоткрыть, затем плавно закрыть.
        local openIn = math.Clamp(elapsed / 0.055, 0, 1)
        local closeOut = 1 - math.Clamp((elapsed - 0.09) / (MOUTH_DURATION - 0.09), 0, 1)
        return math.min(openIn, closeOut) * MOUTH_OPEN
    end

    local function applySpitMouth(ply)
        local data = activeMouth[ply]
        if not data then return end

        if not IsValid(ply) or not ply:Alive() or CurTime() - data.started >= MOUTH_DURATION then
            activeMouth[ply] = nil
            return
        end

        local ent = getMouthEntity(ply)
        if not IsValid(ent) then return end

        -- Если игрок говорит, не закрываем рот поверх голосовой анимации.
        local voiceWeight = 0
        if ply:IsSpeaking() then
            voiceWeight = math.Clamp(ply:VoiceVolume() * 5, 0, 2)
        end

        local weight = spitMouthWeight(data)
        if weight <= 0 then return end

        for _, info in ipairs(mouthFlexes) do
            local id = ent:GetFlexIDByName(info.name)
            if id and id >= 0 then
                ent:SetFlexWeight(id, math.max(voiceWeight, weight * info.mul))
            end
        end
    end

    net.Receive(NET_MOUTH, function()
        local ply = net.ReadEntity()
        if not IsValid(ply) or not ply:IsPlayer() then return end
        activeMouth[ply] = {started = CurTime()}
    end)

    -- Для обычных игроков применяем flex непосредственно перед отрисовкой.
    hook.Add("PrePlayerDraw", "ZCitySpit_MouthPlayer", function(ply)
        applySpitMouth(ply)
    end)

    -- Для FakeRagdoll ZCity рот тоже должен двигаться.
    hook.Add("PreDrawOpaqueRenderables", "ZCitySpit_MouthRagdoll", function()
        for ply in pairs(activeMouth) do
            if IsValid(ply) and IsValid(ply.FakeRagdoll) then
                applySpitMouth(ply)
            elseif not IsValid(ply) then
                activeMouth[ply] = nil
            end
        end
    end)

    -- Дополнительное обновление между кадрами, чтобы flex не успевал сбрасываться
    -- системой MouthMoveAnimation в нестандартных RenderOverride ZCity.
    hook.Add("Think", "ZCitySpit_MouthThink", function()
        for ply in pairs(activeMouth) do
            applySpitMouth(ply)
        end
    end)

    local function requestSpit()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() then return end

        if CurTime() < localNextRequest then return end
        localNextRequest = CurTime() + 0.1

        net.Start(NET_NAME)
        net.SendToServer()
    end

    -- Основная команда для bind.
    -- Пример: bind "p" "zcity_spit_setkey"
    concommand.Add("zcity_spit_setkey", requestSpit)

    -- Оставляем короткий алиас для ручного теста из консоли.
    concommand.Add("zcity_spit", requestSpit)

    hook.Add("radialOptions", "ZCitySpit_Radial", function()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() then return end
        if ply.organism and ply.organism.otrub then return end

        hg.radialOptions[#hg.radialOptions + 1] = {
            [1] = function()
                RunConsoleCommand("zcity_spit")
            end,
            [2] = function()
                return "Плюнуть"
            end
        }
    end)

    -- Подсказка в консоли при загрузке клиента.
    hook.Add("InitPostEntity", "ZCitySpit_BindHint", function()
        timer.Simple(2, function()
            if not IsValid(LocalPlayer()) then return end

            local bound = input.LookupBinding("zcity_spit_setkey", true)
            if bound and bound ~= "" then
                MsgC(Color(120, 220, 120), "[ZCity Spit] ", color_white,
                    "Плевок привязан к клавише: " .. string.upper(bound) .. "\n")
                return
            end

            MsgC(Color(255, 210, 90), "[ZCity Spit] ", color_white,
                'Клавиша не назначена. По умолчанию рекомендуется P: bind \"p\" \"zcity_spit_setkey\"\n')
        end)
    end)

    -- Небольшая страница в Q-menu только с инструкцией.
    -- Сам Lua не может выполнить bind: эта команда заблокирована движком GMod.
    hook.Add("PopulateToolMenu", "ZCitySpit_AddToolMenu", function()
        spawnmenu.AddToolMenuOption("Utilities", "ZCity", "ZCitySpitSettings", "Плевок", "", "", function(panel)
            panel:ClearControls()
            panel:Help("Плевок работает через обычный Garry's Mod bind.")
            panel:Help('По умолчанию используй P:')
            panel:Help('bind "p" "zcity_spit_setkey"')
            panel:Help("Для другой кнопки замени p, например:")
            panel:Help('bind "b" "zcity_spit_setkey"')
            panel:Help("Команда zcity_spit также оставлена для теста из консоли.")
        end)
    end)
end
