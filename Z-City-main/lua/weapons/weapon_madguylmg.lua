SWEP.Base = "homigrad_base"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.PrintName = "Madsen machine gun"
SWEP.Author = "Dansk Rekyl Riffel Syndikat A/S"
SWEP.Instructions = "Madsen — ручной пулемёт, сконструированный Юлиусом А. Расмуссеном и Теодором Шоубое и предложенный военным министром Дании полковником Вильгельмом Херманом Олуфом Мадсеном; принят на вооружение датской армии в 1902 году. Этот образец — под патрон 7.92×57 мм Mauser.\n\nСкорострельность 450 выстрелов в минуту."
SWEP.Category = "Оружие — пулемёты"
SWEP.Slot = 2
SWEP.SlotPos = 10
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/w_snip_awp.mdl"
SWEP.WorldModelFake = "models/weapons/v_verdun_madsen.mdl"
SWEP.FakeScale = 1
SWEP.FakePos = Vector(-14.5, 6.5, 9.0)
SWEP.FakeAng = Angle(0.0, 0, 0)
SWEP.AttachmentPos = Vector(-0,0.7,0.2)
SWEP.AttachmentAng = Angle(0,0,0)

SWEP.FakeEjectBrassATT = "2"




SWEP.FakeVPShouldUseHand = true
SWEP.AnimList = {
	["idle"] = "base_idle",
	["reload"] = "base_reload",
	["reload_empty"] = "base_empty_reload",
}

SWEP.FakeViewBobBone = "ValveBiped.Bip01_R_Hand"
SWEP.FakeViewBobBaseBone = "ValveBiped.Bip01_R_UpperArm"
SWEP.ViewPunchDiv = 90

SWEP.FakeReloadSounds = {
	[0.16] = "weapons/m249/m249_shoulder.wav",
	[0.25] = "weapons/fnfal/fnfal_magrelease.wav",
	[0.4] = "weapons/arccw_ud/mini14/magout.ogg",
	[0.45] = "weapons/ak47/ak47_magout_rattle.wav",
	[0.85] = "weapons/arccw_ud/mini14/magin.ogg",
	[1.04] = "weapons/m249/m249_shoulder.wav"
}

SWEP.FakeEmptyReloadSounds = {
	[0.16] = "weapons/m249/m249_shoulder.wav",
	[0.9] = "weapons/fnfal/fnfal_boltback.wav",
	[0.95] = "weapons/fnfal/fnfal_boltrelease.wav",
	[0.25] = "weapons/fnfal/fnfal_magrelease.wav",
	--[0.37] = "weapons/m4a1/m4a1_magrelease.wav",
	[0.35] = "weapons/arccw_ud/mini14/magout.ogg",
	[0.45] = "weapons/ak47/ak47_magout_rattle.wav",
	[0.7] = "weapons/arccw_ud/mini14/magin.ogg",
	[1.04] = "weapons/m249/m249_shoulder.wav"
}
SWEP.MagModel = "models/weapons/zcity/w_glockmag.mdl"


SWEP.RestPosition = Vector(18, 2, 6)


SWEP.WepSelectIcon2 = Material("vgui/hud/tfa_verdun_madsen")
SWEP.IconOverride = "vgui/hud/tfa_verdun_madsen"

--"models/weapons/v_m249.mdl"
SWEP.CustomShell = "762x54"
SWEP.ShellEject = "EjectBrass_762Nato"
--SWEP.EjectPos = Vector(0,-20,5)
--SWEP.EjectAng = Angle(0,90,0)

SWEP.CanSuicide = false

SWEP.ScrappersSlot = "Primary"

SWEP.weight = 4

SWEP.LocalMuzzlePos = Vector(31.3,2.4,4.95)
SWEP.LocalMuzzleAng = Angle(0,0,0)
SWEP.WeaponEyeAngles = Angle(0,0,0)

SWEP.ShockMultiplier = 2

SWEP.weaponInvCategory = 1
SWEP.Primary.ClipSize = 30
SWEP.Primary.DefaultClip = 30	
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "7.92x57mm Mauser"
SWEP.Primary.Cone = 0
SWEP.Primary.Damage = 80
SWEP.Primary.Spread = 0
SWEP.Primary.Force = 80
SWEP.Primary.Sound = {"zcitysnd/sound/weapons/rpk/rpk_tp.wav", 75, 100, 110}
SWEP.Primary.SoundEmpty = {"zcitysnd/sound/weapons/ak47/handling/ak47_empty.wav", 75, 100, 105, CHAN_WEAPON, 2}
SWEP.Primary.Wait = 0.125
SWEP.ReloadTime = 9
SWEP.ReloadSoundes = {
	"none",
	"none",
	"pwb/weapons/m249/coverup.wav",
	"none",
	"none",
	"pwb/weapons/m249/boxout.wav",
	"none",
	"pwb/weapons/m249/boxin.wav",
	"none",
	"none",
	"none",
	"none",
	"none",
	"none",
	"none"
}

SWEP.PPSMuzzleEffect = "muzzleflash_MINIMI" -- shared in sh_effects.lua

SWEP.DeploySnd = {"homigrad/weapons/draw_hmg.mp3", 55, 100, 110}
SWEP.HolsterSnd = {"homigrad/weapons/hmg_holster.mp3", 55, 100, 110}
SWEP.HoldType = "rpg"
SWEP.holsteredPos = Vector(0, 10.8, -7)
SWEP.holsteredAng = Angle(-25, 180, 0)
SWEP.ZoomPos = Vector(0, 2.416, 6.5129)
SWEP.RHandPos = Vector(-5, -2, 0)
SWEP.LHandPos = Vector(7, -2, -2)
--local to head
SWEP.RHPos = Vector(7,-7,5)
SWEP.RHAng = Angle(0,0,90)
--local to rh
SWEP.LHPos = Vector(8.5,-2,-6)
SWEP.LHAng = Angle(-20,0,-90)
SWEP.Spray = {}
for i = 1, 30 do
	SWEP.Spray[i] = Angle(-0.04 - math.cos(i) * 0.03, math.cos(i * i) * 0.06, 0) * 1.5
end

SWEP.Ergonomics = 0.9
SWEP.OpenBolt = true
SWEP.Penetration = 20
SWEP.WorldPos = Vector(4, -0.5, 1)
SWEP.WorldAng = Angle(0, 0, 0)
SWEP.UseCustomWorldModel = true
SWEP.attPos = Vector(0, -1, 0)
SWEP.attAng = Angle(-90, -0.2, 0)
SWEP.AimHands = Vector(0, 1.65, -3.65)
SWEP.lengthSub = 15
SWEP.DistSound = "m249/m249_dist.wav"
SWEP.availableAttachments = {
}

local vector_one = Vector(1,1,1)
local vector_zero = Vector(0,0,0)



SWEP.punchmul = 4.5
SWEP.punchspeed = 0.5

SWEP.RecoilMul = 0.7

SWEP.bipodAvailable = true
SWEP.bipodsub = 15
SWEP.stupidgun = false

function SWEP:PostFireBullet(bullet)
	if CLIENT then
		self:PlayAnim("iron_fire_arccw",1,nil,false)
end
end

-- RELOAD ANIM AKM
SWEP.ReloadAnimLH = {
	Vector(0,0,0),
	Vector(-4,-6,1),
	Vector(0,-7,-5),
	Vector(0,-9,1),
	Vector(-4,-6,1),
	Vector(-4,2,2),
	Vector(-4,4,2),
	Vector(-4,15,-15),
	Vector(-4,4,2),
	Vector(-4,4,2),
	Vector(-4,2,2),
	Vector(0,-9,1),
	Vector(0,-7,-5),
	Vector(-4,-6,1),
	Vector(-2,-3,1),
	"reloadend",
	Vector(0,0,0),
}

SWEP.ReloadAnimRH = {
	Vector(0,0,0),
	Vector(0,0,0),
}

SWEP.ReloadAnimLHAng = {
	Angle(0,0,0),
	Angle(0,0,190),
	Angle(0,0,190),
	Angle(0,0,190),
	Angle(0,0,120),
	Angle(0,0,190),
	Angle(0,0,190),
	Angle(0,0,190),
	Angle(0,0,0),
}

SWEP.ReloadAnimRHAng = {
	Angle(0,0,0),
}

SWEP.ReloadAnimWepAng = {
	Angle(0,0,0),
	Angle(10,0,0),
	Angle(10,0,0),
	Angle(0,15,0),
	Angle(5,15,0),
	Angle(-15,15,0),
	Angle(-15,15,0),
	Angle(0,0,0),
}

-- Inspect Assault

SWEP.InspectAnimWepAng = {
	Angle(0,0,0),
	Angle(4,4,15),
	Angle(10,15,25),
	Angle(10,15,25),
	Angle(10,15,25),
	Angle(-6,-15,-15),
	Angle(1,15,-45),
	Angle(15,25,-55),
	Angle(15,25,-55),
	Angle(15,25,-55),
	Angle(0,0,0),
	Angle(0,0,0)
}