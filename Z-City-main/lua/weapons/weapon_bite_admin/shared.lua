SWEP.Base = "weapon_base"
SWEP.PrintName = "Укус (Admin)"
SWEP.Author = "Bite SWEP"
SWEP.Instructions = "ЛКМ - укусить"
SWEP.Category = "Другое"

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.Slot = 0
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true
SWEP.HoldType = "normal"      -- "fist" ломает анимацию c_arms.mdl и растягивает руку - используем нормальный holdtype

SWEP.Primary.Damage = 1000    -- супер урон одного укуса
SWEP.Primary.Delay = 0.8      -- задержка между укусами (сек)
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.Ammo = "none"

SWEP.BiteRange = 85           -- дистанция укуса

-- ===== ЗВУКИ =====
-- звук замаха/укуса (проигрывается сразу при нажатии ЛКМ)
SWEP.SwingSounds = {
    "weapons/bite/bite.mp3",
}
-- звук попадания (проигрывается при реальном укусе цели) - тот же файл
SWEP.HitSounds = {
    "weapons/bite/bite.mp3",
}

if CLIENT then
    for _, s in ipairs(SWEP.SwingSounds) do util.PrecacheSound(s) end
    for _, s in ipairs(SWEP.HitSounds) do util.PrecacheSound(s) end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)

    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    -- звук замаха играем сразу, без ожидания сервера - так отзывчивее
    self:PlaySwingSound()

    if SERVER then
        self:DoBite(owner)
    end

    owner:ViewPunch(Angle(math.Rand(-3, 1), math.Rand(-2, 2), 0))
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 1)
end

function SWEP:PlaySwingSound()
    local snd = self.SwingSounds[math.random(#self.SwingSounds)]
    self:GetOwner():EmitSound(snd, 75, math.random(95, 105))
end

function SWEP:PlayHitSound()
    local snd = self.HitSounds[math.random(#self.HitSounds)]
    self:GetOwner():EmitSound(snd, 75, math.random(95, 105))
end

-- ===== ФИКС "ВЫТЯНУТЫХ" РУК =====
-- Стрейч рук в viewmodel почти всегда возникает из-за того, что текущая
-- модель игрока не имеет корректно зарегистрированных "рук" (hands),
-- и движок пытается притянуть c_arms.mdl к чужому скелету.
-- Хук PlayerSetHandsModel позволяет принудительно поставить
-- стандартные, гарантированно нормальные руки, независимо от playermodel.
hook.Add("PlayerSetHandsModel", "BiteSWEP_FixStretchedHands", function(ply, ent)
    ent:SetModel("models/weapons/c_arms.mdl")
    ent:SetSkin(0)
    ent:SetBodygroup(1, 0)
end)
