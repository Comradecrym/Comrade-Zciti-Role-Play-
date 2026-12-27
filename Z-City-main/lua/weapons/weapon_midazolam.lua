--[[
    Мидазолам в шприце.

    Сделан по образцу weapon_morphine.lua: наследует weapon_bandage_sh,
    переопределяет Heal(ent, mode). База сама вызывает Heal каждый кадр,
    пока зажата кнопка, и вычитает из modeValues[1], поэтому впрыск идёт
    постепенно, а не одним щелчком — как настоящий шприц.

    Модель и иконка взяты от морфия: они уже есть в контенте Z-City,
    ничего докачивать не нужно.
]]

if SERVER then AddCSLuaFile() end

SWEP.Base = "weapon_bandage_sh"

SWEP.PrintName    = "Мидазолам"
SWEP.Instructions = "Бензодиазепин. Первая линия при эпилептическом статусе: " ..
    "поднимает ГАМК-ергическое торможение и обрывает приступ. " ..
    "Латентный период около 2 секунд. Не лечит гипокальциемическую тетанию. " ..
    "ПКМ — ввести другому."
SWEP.Category     = "ZCity Medicine"
SWEP.Spawnable    = true

SWEP.Primary.Wait = 0
SWEP.Primary.Next = 0
SWEP.Primary.Delay = 0

SWEP.HoldType   = "normal"
SWEP.ViewModel  = ""
SWEP.WorldModel = "models/morphine_syrette/morphine.mdl"

if CLIENT then
    SWEP.WepSelectIcon   = Material("vgui/wep_jack_hmcd_morphine")
    SWEP.IconOverride    = "vgui/wep_jack_hmcd_morphine.png"
    SWEP.BounceWeaponIcon = false
end

SWEP.AutoSwitchTo   = false
SWEP.AutoSwitchFrom = false
SWEP.Slot           = 5
SWEP.SlotPos        = 1
SWEP.WorkWithFake   = true
SWEP.offsetVec      = Vector(4, -1.5, 0)
SWEP.offsetAng      = Angle(-30, 20, 180)

SWEP.modeNames = {
    [1] = "anticonvulsant"
}

SWEP.DeploySnd = ""
SWEP.HolsterSnd = ""

SWEP.ofsV = Vector(0, 8, -3)
SWEP.ofsA = Angle(-90, -90, 90)

SWEP.modeValuesdef = {
    [1] = {10, true}
}

SWEP.showstats = true

function SWEP:InitializeAdd()
    self:SetHold(self.HoldType)

    -- 10 мг — стандартная доза при статусе. Вычитается по мере впрыска.
    self.modeValues = {
        [1] = 10
    }
end

function SWEP:Think()
    if not self:GetOwner():KeyDown(IN_ATTACK) then
        self:SetHolding(math.max(self:GetHolding() - 4, 0))
    end
end

function SWEP:Animation()
    local hold = self:GetHolding()
    self:BoneSet("r_upperarm", vector_origin, Angle(0, -hold + (100 * (hold / 100)), 0))
    self:BoneSet("r_forearm",  vector_origin, Angle(-hold / 6, -hold * 2, -15))
end

if SERVER then

    function SWEP:OwnerChanged()
        local owner = self:GetOwner()
        if IsValid(owner) and owner:IsNPC() then
            self:SpawnGarbage()
        end
    end

    function SWEP:Heal(ent, mode)
        if not IsValid(ent) then return end

        local org = ent.organism
        if not istable(org) then return end

        if not self.modeValues then return end
        if self.modeValues[1] <= 0 then return end

        local R = hg.realspasm
R.Tag("weapon_midazolam")
        if not R or not isfunction(R.Administer) then
            if not self.warnedOnce then
                self.warnedOnce = true
                print("[Midazolam] RealSpasm не загружен, препарат не действует")
            end
            return
        end

        -- Скорость впрыска считается по реальному времени между вызовами,
        -- а не по FrameTime: база может звать Heal как каждый кадр, так и
        -- раз в секунду, и FrameTime в обоих случаях дал бы разный результат.
        local now = CurTime()
        self.lastInject = self.lastInject or now
        local dt = math.Clamp(now - self.lastInject, 0, 0.25)
        self.lastInject = now

        -- 10 мг примерно за 4 секунды удержания
        local injected = math.min(dt * 2.5, self.modeValues[1])
        if injected <= 0 then return end

        self.modeValues[1] = self.modeValues[1] - injected

        R.Administer(org, "midazolam", injected)

        local owner = self:GetOwner()
        local entOwner = IsValid(owner) and (IsValid(owner.FakeRagdoll) and owner.FakeRagdoll or owner) or ent

        if entOwner.EmitSound then
            entOwner:EmitSound("pshiksnd")
        end

        if self.modeValues[1] <= 0 and not self.emptySaid then
            self.emptySaid = true
            local ply = IsValid(owner) and owner:IsPlayer() and owner or nil
            if IsValid(ply) then
                ply:PrintMessage(HUD_PRINTTALK, "Шприц мидазолама пуст")
            end
        end
    end

end
