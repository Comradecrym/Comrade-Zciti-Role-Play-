-- =====================================================================
--  Перцовый баллончик / Pepper Spray
--  Совместим с Z-City (organism, fake-ragdoll, armors), работает и без него
-- =====================================================================

AddCSLuaFile()

SWEP.PrintName      = "Перцовый баллончик"
SWEP.Author         = "you"
SWEP.Instructions   = "ЛКМ (удерживать) — распылять"
SWEP.Category       = "Газовый баллончик Z-City"
SWEP.Spawnable      = true
SWEP.AdminOnly      = false

SWEP.Slot           = 1
SWEP.SlotPos        = 4
SWEP.DrawAmmo       = true
SWEP.DrawCrosshair  = true

SWEP.ViewModel      = "models/weapons/c_bugbait.mdl"
SWEP.WorldModel     = file.Exists("models/weapons/w_pepperspray.mdl", "GAME")
                      and "models/weapons/w_pepperspray.mdl"
                      or "models/props_junk/PopCan01a.mdl"
SWEP.UseHands       = true
SWEP.ViewModelFOV   = 60
SWEP.HoldType       = "pistol"

SWEP.WorkWithFake   = true
SWEP.weight         = 0.3
SWEP.ishgweapon     = false

-- Метка, не зависящая от имени файла / класса
SWEP.IsPepperSpray  = true

SWEP.Primary.ClipSize    = 100
SWEP.Primary.DefaultClip = 100
SWEP.Primary.Automatic   = true
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

local SPRAY_RANGE      = 260
local SPRAY_CONE       = 12      -- градусов (расширение струи с дистанцией)
local SPRAY_NEAR_RADIUS= 12      -- "толщина" струи вплотную, units
local SPRAY_INTERVAL   = 0.1
local AMMO_PER_TICK    = 1
local EXPOSURE_FACE    = 0.12
local EXPOSURE_BACK    = 0.03
local PEPPER_DURATION  = 35

local JET_SPEED        = 1300    -- скорость частиц струи

local TAN_CONE = math.tan(math.rad(SPRAY_CONE))

function SWEP:SetupDataTables()
    self:NetworkVar("Bool", 0, "Spraying")
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    self.NextSprayTick = 0
end

function SWEP:PrimaryAttack()
    -- подстраховка: если Z-City перехватывает ввод, PrimaryAttack всё равно может вызываться
    if SERVER then self.LastPrimary = CurTime() end
end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

-- ---------------------------------------------------------------------
--  Общие хелперы (shared)
-- ---------------------------------------------------------------------

-- Текущее "тело" игрока: рэгдолл при fake, иначе сам игрок
local function GetChar(ply)
    if hg and isfunction(hg.GetCurrentCharacter) then
        local c = hg.GetCurrentCharacter(ply)
        if IsValid(c) then return c end
    end
    return ply
end

local function GetHeadPos(ply)
    local char = GetChar(ply)
    if char ~= ply then
        local bone = char:LookupBone("ValveBiped.Bip01_Head1")
        if bone then
            local p = char:GetBonePosition(bone)
            if p then return p end
        end
        return char:WorldSpaceCenter()
    end
    return ply:EyePos()
end

local function GetSprayOrigin(ply)
    local ang = ply:EyeAngles()
    local fwd = ang:Forward()
    local char = GetChar(ply)
    if char ~= ply then
        -- игрок лежит рэгдоллом: струя идёт от головы рэгдолла
        return GetHeadPos(ply) + fwd * 10 - ang:Up() * 2, fwd
    end
    return ply:GetShootPos() + fwd * 18 + ang:Right() * 6 - ang:Up() * 5, fwd
end

-- Проверка попадания точки в струю: возвращает расстояние вдоль струи или nil
local function InSpray(origin, dir, pos)
    local to = pos - origin
    local along = to:Dot(dir)
    if along < 0 or along > SPRAY_RANGE then return nil end
    local perp = (to - dir * along):Length()
    if perp > SPRAY_NEAR_RADIUS + along * TAN_CONE then return nil end
    return along
end

-- ---------------------------------------------------------------------
--  Сервер
-- ---------------------------------------------------------------------
if SERVER then
    local cv_debug = CreateConVar("pepperspray_debug", "0", FCVAR_ARCHIVE,
        "0 - выкл, 1 - логировать попадания, 2 - логировать ещё и причины промахов")

    local function Dbg(level, fmt, ...)
        if cv_debug:GetInt() < level then return end
        MsgC(Color(255, 160, 60), "[PepperSpray] ", color_white, string.format(fmt, ...) .. "\n")
    end

    local function Name(ent)
        if not IsValid(ent) then return "?" end
        if ent:IsPlayer() then return ent:Nick() end
        return ent:GetClass()
    end

    local function HasProtection(ply)
        local res = hook.Run("PepperSpray_ShouldBlock", ply)
        if res ~= nil then return res end
        if istable(ply.armors) then
            for _, v in pairs(ply.armors) do
                if isstring(v) then
                    local s = string.lower(v)
                    if string.find(s, "gasmask") or string.find(s, "gas_mask") or string.find(s, "respirator") then
                        return true
                    end
                end
            end
        end
        return false
    end

    local function ApplyOrganism(ply, amount)
        local org = ply.organism
        if not istable(org) then return end
        if isnumber(org.painadd) then
            org.painadd = org.painadd + amount * 25
        elseif isnumber(org.pain) then
            org.pain = org.pain + amount * 25
        end
        if isnumber(org.disorientation) then
            org.disorientation = math.min(org.disorientation + amount * 3, 4)
        end
        if isnumber(org.adrenalineAdd) then
            org.adrenalineAdd = org.adrenalineAdd + amount * 0.3
        end
    end

    -- возвращает true, если эффект применён
    local function ExposePlayer(ply, amount, attacker)
        if not ply:Alive() then
            Dbg(2, "%s -> %s: цель мертва", Name(attacker), Name(ply))
            return false
        end
        if HasProtection(ply) then
            Dbg(1, "%s -> %s: ЗАБЛОКИРОВАНО защитой (противогаз)", Name(attacker), Name(ply))
            return false
        end
        local cur = ply:GetNWFloat("PepperIntensity", 0)
        local new = math.min(cur + amount, 1)
        ply:SetNWFloat("PepperIntensity", new)
        ply.PepperAttacker = attacker
        ApplyOrganism(ply, amount)
        if cur < 0.05 then
            ply:ViewPunch(Angle(math.Rand(-6, -3), math.Rand(-4, 4), 0))
        end
        Dbg(1, "%s -> %s: +%.3f (%.3f -> %.3f)", Name(attacker), Name(ply), amount, cur, new)
        hook.Run("PepperSpray_OnExposed", ply, new, attacker)
        return true
    end

    local function ExposeNPC(npc, attacker)
        local dmg = DamageInfo()
        dmg:SetDamage(1)
        dmg:SetDamageType(DMG_NERVEGAS)
        dmg:SetAttacker(IsValid(attacker) and attacker or game.GetWorld())
        dmg:SetInflictor(IsValid(attacker) and attacker:GetActiveWeapon() or game.GetWorld())
        npc:TakeDamageInfo(dmg)
        if npc.SetSchedule and math.random() < 0.3 then
            npc:SetSchedule(SCHED_RUN_FROM_ENEMY)
        end
        Dbg(1, "%s -> %s (NPC): 1 урона", Name(attacker), Name(npc))
    end

    -- Фильтр трассировки: игроки, NPC и рэгдоллы струю не загораживают
    local function TraceFilter(e)
        if e:IsPlayer() or e:IsNPC() or e:IsNextBot() then return false end
        if e:GetClass() == "prop_ragdoll" then return false end
        return true
    end

    local function Visible(origin, pos)
        local tr = util.TraceLine({
            start  = origin,
            endpos = pos,
            mask   = MASK_SHOT,
            filter = TraceFilter,
        })
        return not tr.Hit
    end

    function SWEP:StartSpraySound()
        if self.SpraySound then return end
        local owner = self:GetOwner()
        if not IsValid(owner) then return end
        self.SpraySound = CreateSound(owner, "ambient/gas/steam2.wav")
        self.SpraySound:PlayEx(0.5, 160)
    end

    function SWEP:StopSpraySound()
        if self.SpraySound then
            self.SpraySound:Stop()
            self.SpraySound = nil
        end
    end

    function SWEP:StopSpray()
        if self:GetSpraying() then
            self:SetSpraying(false)
        end
        self.TickDue = nil
        self.AttackHeldAt = nil
        self.LastPrimary = nil
        self:StopSpraySound()
    end

    -- Основная логика проверки попаданий
    function SWEP:SprayCore(owner)
        local origin, dir = GetSprayOrigin(owner)

        -- Игроки: перебираем напрямую, берём голову (с учётом fake-рэгдолла) и центр тела
        for _, ply in ipairs(player.GetAll()) do
            if ply == owner then continue end
            if not ply:Alive() then continue end

            local head = GetHeadPos(ply)
            local char = GetChar(ply)
            local center = char:WorldSpaceCenter()

            local along = InSpray(origin, dir, head)
            local usedPos = head
            if not along then
                along = InSpray(origin, dir, center)
                usedPos = center
            end

            if not along then
                Dbg(2, "%s -> %s: вне струи (дист. %.0f)", Name(owner), Name(ply), origin:Distance(head))
                continue
            end

            if not Visible(origin, usedPos) then
                -- вторая попытка: другая точка
                local other = (usedPos == head) and center or head
                if InSpray(origin, dir, other) and Visible(origin, other) then
                    usedPos = other
                else
                    Dbg(2, "%s -> %s: перекрыто геометрией", Name(owner), Name(ply))
                    continue
                end
            end

            local faceDir = ply:GetAimVector()
            local facing = faceDir:Dot(-dir) > 0.2
            local falloff = 1 - (along / SPRAY_RANGE) * 0.5
            ExposePlayer(ply, (facing and EXPOSURE_FACE or EXPOSURE_BACK) * falloff, owner)
        end

        -- NPC / нексботы
        local mid = origin + dir * (SPRAY_RANGE * 0.5)
        for _, ent in ipairs(ents.FindInSphere(mid, SPRAY_RANGE * 0.5 + 40)) do
            if not IsValid(ent) or ent == owner then continue end
            if not (ent:IsNPC() or ent:IsNextBot()) then continue end
            local pos = ent:EyePos()
            if not InSpray(origin, dir, pos) then
                pos = ent:WorldSpaceCenter()
                if not InSpray(origin, dir, pos) then continue end
            end
            if not Visible(origin, pos) then continue end
            ExposeNPC(ent, owner)
        end
    end

    function SWEP:DoSprayTick(useLagComp)
        local owner = self:GetOwner()
        if not IsValid(owner) then return end

        local lc = false
        if useLagComp then
            lc = pcall(owner.LagCompensation, owner, true)
        end
        local ok, err = pcall(self.SprayCore, self, owner)
        if lc then owner:LagCompensation(false) end
        if not ok then ErrorNoHalt("[PepperSpray] " .. tostring(err) .. "\n") end
    end

    function SWEP:Think()
        local owner = self:GetOwner()
        if not IsValid(owner) or not owner:IsPlayer() then return end

        if not owner:Alive() then
            self:StopSpray()
            return
        end

        local now = CurTime()

        -- Фолбэк: если за 0.1с тик не был обработан в StartCommand, делаем его тут (без lag comp)
        if self.TickDue and now - self.TickDue > 0.1 then
            self.TickDue = nil
            self:DoSprayTick(false)
        end

        local held = owner:KeyDown(IN_ATTACK)
            or (self.AttackHeldAt and now - self.AttackHeldAt < 0.2)
            or (self.LastPrimary and now - self.LastPrimary < 0.2)

        local wantSpray = held and self:Clip1() > 0

        if wantSpray then
            if not self:GetSpraying() then
                self:SetSpraying(true)
                self:StartSpraySound()
                self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
                owner:SetAnimation(PLAYER_ATTACK1)
            end
            if now >= (self.NextSprayTick or 0) then
                self.NextSprayTick = now + SPRAY_INTERVAL
                self:SetClip1(math.max(self:Clip1() - AMMO_PER_TICK, 0))
                self.TickDue = now -- обработается в StartCommand с LagCompensation
            end
        else
            if self:GetSpraying() then
                self:StopSpray()
                if self:Clip1() <= 0 then
                    self:EmitSound("weapons/pistol/pistol_empty.wav", 60, 140)
                end
            end
        end

        self:NextThink(CurTime())
        return true
    end

    -- Ввод + обработка тика внутри команды игрока (корректный LagCompensation)
    hook.Add("StartCommand", "PepperSpray_Input", function(ply, cmd)
        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or not wep.IsPepperSpray then return end

        if cmd:KeyDown(IN_ATTACK) then
            wep.AttackHeldAt = CurTime()
        end

        if wep.TickDue then
            wep.TickDue = nil
            wep:DoSprayTick(true)
        end
    end)

    function SWEP:Holster() self:StopSpray() return true end
    function SWEP:OnRemove() self:StopSpray() end
    function SWEP:OnDrop() self:StopSpray() end
    function SWEP:OwnerChanged() self:StopSpray() end

    local coughs = { "ambient/voices/cough1.wav", "ambient/voices/cough2.wav", "ambient/voices/cough3.wav", "ambient/voices/cough4.wav" }

    local nextDecay = 0
    hook.Add("Think", "PepperSpray_Decay", function()
        if CurTime() < nextDecay then return end
        nextDecay = CurTime() + 0.5
        for _, ply in ipairs(player.GetAll()) do
            local i = ply:GetNWFloat("PepperIntensity", 0)
            if i <= 0 then continue end
            if not ply:Alive() then ply:SetNWFloat("PepperIntensity", 0) continue end
            i = math.max(i - 0.5 / PEPPER_DURATION, 0)
            ply:SetNWFloat("PepperIntensity", i)
            if math.random() < i * 0.35 then
                GetChar(ply):EmitSound(coughs[math.random(#coughs)], 70, math.random(95, 110))
                ply:ViewPunch(Angle(math.Rand(2, 5) * i, math.Rand(-2, 2) * i, 0))
            end
            ApplyOrganism(ply, i * 0.02)
        end
    end)

    hook.Add("PlayerSpawn", "PepperSpray_Reset", function(ply)
        ply:SetNWFloat("PepperIntensity", 0)
    end)
end

-- ---------------------------------------------------------------------
--  Замедление (shared)
-- ---------------------------------------------------------------------
hook.Add("SetupMove", "PepperSpray_Slow", function(ply, mv)
    local i = ply:GetNWFloat("PepperIntensity", 0)
    if i <= 0.1 then return end
    local mul = 1 - i * 0.45
    mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * mul)
    mv:SetMaxSpeed(mv:GetMaxSpeed() * mul)
end)

-- ---------------------------------------------------------------------
--  Клиент
-- ---------------------------------------------------------------------
if CLIENT then
    SWEP.WepSelectIcon = surface.GetTextureID("vgui/gmod_tool")
    SWEP.BounceWeaponIcon = false

    function SWEP:DrawWorldModel()
        local owner = self:GetOwner()
        if not IsValid(owner) then self:DrawModel() return end
        local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
        if not bone then self:DrawModel() return end
        local pos, ang = owner:GetBonePosition(bone)
        if not pos then self:DrawModel() return end
        pos = pos + ang:Forward() * 4 + ang:Right() * 2 + ang:Up() * -1
        ang:RotateAroundAxis(ang:Right(), 180)
        self:SetRenderOrigin(pos)
        self:SetRenderAngles(ang)
        self:SetModelScale(0.8)
        self:DrawModel()
        self:SetRenderOrigin()
        self:SetRenderAngles()
    end

    -- ---------------- Частицы: тонкая струя + облако ----------------
    local emitter
    local MAT_SMOKE = "particle/particle_smokegrenade"
    local MAT_GLOW  = "sprites/light_glow02_add"

    local function SpawnSpray(ply, dt)
        local origin, dir = GetSprayOrigin(ply)
        local vel = ply:GetVelocity()

        -- ограничиваем дальность облака стеной
        local tr = util.TraceLine({
            start  = origin,
            endpos = origin + dir * SPRAY_RANGE,
            mask   = MASK_SOLID_BRUSHONLY,
        })
        local maxd = SPRAY_RANGE * tr.Fraction

        -- СТРУЯ: быстрые мелкие плотные частицы, равномерно размазаны по пути за кадр
        local n = math.Clamp(math.ceil(dt * 450), 4, 14)
        local life = (SPRAY_RANGE / JET_SPEED) * 0.95
        local step = JET_SPEED * dt
        for _ = 1, n do
            local pos = origin + dir * math.Rand(0, step)
            local d = (dir + VectorRand() * 0.012):GetNormalized()

            local p = emitter:Add(MAT_SMOKE, pos)
            if p then
                p:SetVelocity(d * JET_SPEED + vel)
                p:SetAirResistance(0)
                p:SetGravity(Vector(0, 0, -15))
                p:SetDieTime(life * math.Rand(0.85, 1))
                p:SetStartAlpha(255)
                p:SetEndAlpha(120)
                p:SetStartSize(1.5)
                p:SetEndSize(4)
                p:SetRoll(math.Rand(0, 360))
                p:SetColor(235, 105, 30)
                p:SetLighting(false)
            end

            local g = emitter:Add(MAT_GLOW, pos)
            if g then
                g:SetVelocity(d * JET_SPEED + vel)
                g:SetAirResistance(0)
                g:SetDieTime(life * math.Rand(0.8, 1))
                g:SetStartAlpha(200)
                g:SetEndAlpha(0)
                g:SetStartSize(2)
                g:SetEndSize(3)
                g:SetColor(255, 130, 40)
            end
        end

        -- ОБЛАКО: рассеивается по ходу струи
        local cn = math.Clamp(math.ceil(dt * 120), 1, 4)
        for _ = 1, cn do
            local dist = math.Rand(0.25, 1) * maxd
            local pos = origin + dir * dist + VectorRand() * (3 + dist * 0.05)
            local p = emitter:Add(MAT_SMOKE, pos)
            if p then
                p:SetVelocity(dir * math.Rand(40, 120) + VectorRand() * math.Rand(15, 45) + vel * 0.3)
                p:SetAirResistance(120)
                p:SetGravity(Vector(0, 0, -20))
                p:SetDieTime(math.Rand(0.8, 1.5))
                p:SetStartAlpha(math.Rand(40, 70))
                p:SetEndAlpha(0)
                p:SetStartSize(math.Rand(5, 9))
                p:SetEndSize(math.Rand(22, 38))
                p:SetRoll(math.Rand(0, 360))
                p:SetRollDelta(math.Rand(-1, 1))
                p:SetColor(235, 130, 60)
                p:SetLighting(false)
            end
        end
    end

    hook.Add("Think", "PepperSpray_Particles", function()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end

        local dt = math.Clamp(FrameTime(), 0.001, 0.05)

        for _, ply in ipairs(player.GetAll()) do
            if not ply:Alive() or ply:IsDormant() then continue end
            local wep = ply:GetActiveWeapon()
            if not IsValid(wep) or not wep.IsPepperSpray then continue end
            if not wep:GetSpraying() then continue end

            if not emitter then emitter = ParticleEmitter(lp:EyePos(), false) end
            -- эмиттер должен быть рядом с камерой, иначе частицы отсекаются
            emitter:SetPos(lp:EyePos())

            SpawnSpray(ply, dt)
        end
    end)

    -- ---------------- Экранные эффекты ----------------
    local smooth = 0
    hook.Add("RenderScreenspaceEffects", "PepperSpray_Screen", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        local target = ply:Alive() and ply:GetNWFloat("PepperIntensity", 0) or 0
        smooth = Lerp(FrameTime() * 3, smooth, target)
        if smooth < 0.01 then return end
        DrawColorModify({
            ["$pp_colour_addr"] = 0.12 * smooth, ["$pp_colour_addg"] = 0.02 * smooth, ["$pp_colour_addb"] = 0,
            ["$pp_colour_brightness"] = -0.05 * smooth, ["$pp_colour_contrast"] = 1 - 0.25 * smooth,
            ["$pp_colour_colour"] = 1 - 0.4 * smooth, ["$pp_colour_mulr"] = 0.6 * smooth,
            ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
        })
        DrawMotionBlur(0.15 + 0.5 * (1 - smooth), 0.9 * smooth, 0.01)
        DrawToyTown(math.ceil(6 * smooth), ScrH() * 0.6 * smooth)
    end)

    local blinkStart, blinkEnd = 0, 0
    local nextBlink = 0
    hook.Add("HUDPaint", "PepperSpray_Overlay", function()
        if smooth < 0.01 then return end
        local w, h = ScrW(), ScrH()
        local t = CurTime()
        surface.SetDrawColor(120, 20, 10, 90 * smooth)
        surface.DrawRect(0, 0, w, h)
        local steps = 12
        for s = 1, steps do
            local frac = s / steps
            local a = 18 * smooth * (1 - frac)
            local bw = w * 0.25 * frac
            local bh = h * 0.25 * frac
            surface.SetDrawColor(0, 0, 0, a)
            surface.DrawRect(0, 0, w, bh)
            surface.DrawRect(0, h - bh, w, bh)
            surface.DrawRect(0, 0, bw, h)
            surface.DrawRect(w - bw, 0, bw, h)
        end
        if t >= nextBlink then
            local len = 0.25 + smooth * 0.9
            blinkStart = t
            blinkEnd = t + len
            nextBlink = t + len + math.Rand(1.5, 4) * (1.2 - smooth)
        end
        if t < blinkEnd then
            local frac = (t - blinkStart) / (blinkEnd - blinkStart)
            local close = math.sin(frac * math.pi) * math.min(smooth * 1.4, 1)
            local lid = h * 0.5 * close
            surface.SetDrawColor(0, 0, 0, 255)
            surface.DrawRect(0, 0, w, lid)
            surface.DrawRect(0, h - lid, w, lid)
        end
    end)

    hook.Add("CreateMove", "PepperSpray_Shake", function(cmd)
        if smooth < 0.15 then return end
        local ang = cmd:GetViewAngles()
        local t = CurTime()
        ang.p = ang.p + math.sin(t * 7.3) * 0.04 * smooth
        ang.y = ang.y + math.cos(t * 5.1) * 0.05 * smooth
        cmd:SetViewAngles(ang)
    end)

    hook.Add("AdjustMouseSensitivity", "PepperSpray_Sens", function()
        if smooth > 0.2 then return 1 - smooth * 0.35 end
    end)

    -- ---------------- HUD оружия ----------------
    function SWEP:CustomAmmoDisplay()
        self.AmmoDisplay = self.AmmoDisplay or {}
        self.AmmoDisplay.Draw = true
        self.AmmoDisplay.PrimaryClip = self:Clip1()
        self.AmmoDisplay.PrimaryAmmo = -1
        self.AmmoDisplay.SecondaryAmmo = -1
        return self.AmmoDisplay
    end

    function SWEP:DrawHUD()
        local pct = math.Clamp(self:Clip1() / self.Primary.ClipSize, 0, 1)
        local w, h = 160, 10
        local x, y = ScrW() * 0.5 - w * 0.5, ScrH() - 60
        surface.SetDrawColor(0, 0, 0, 160)
        surface.DrawRect(x - 2, y - 2, w + 4, h + 4)
        surface.SetDrawColor(230, 120, 50, 220)
        surface.DrawRect(x, y, w * pct, h)
        draw.SimpleText("Баллон: " .. math.floor(pct * 100) .. "%", "DermaDefault", ScrW() * 0.5, y - 8, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end

    function SWEP:GetViewModelPosition(pos, ang)
        if self:GetSpraying() then
            pos = pos + ang:Forward() * 2 + ang:Up() * 0.5
        end
        return pos, ang
    end

    hook.Add("ShutDown", "PepperSpray_Cleanup", function()
        if emitter then emitter:Finish() emitter = nil end
    end)
end