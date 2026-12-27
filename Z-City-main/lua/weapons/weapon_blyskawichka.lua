SWEP.Base = "homigrad_base"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.PrintName = "Błyskawica"
SWEP.Author = "Armia Krajowa"
SWEP.Instructions = "Błyskawica — пистолет-пулемёт калибра 9×19 мм, производившийся Армией Крайовой (Домашней армией), польским движением Сопротивления, которое сражалось с немцами на оккупированной Польше. Вместе с польской версией Sten, с которой у него общие конструктивные элементы, это было единственное оружие, массово производившееся тайно в оккупированной Европе во время Второй мировой войны.\n\nСкорострельность 600 выстрелов в минуту."
SWEP.Category = "Оружие — пистолеты-пулемёты"
SWEP.Slot = 2
SWEP.SlotPos = 10
SWEP.ViewModel = ""
SWEP.WorldModel = "models/pwb2/weapons/w_p90.mdl"
SWEP.WorldModelFake = "models/weapons/vm_ww2_blyskawica.mdl"
//SWEP.FakeScale = 1.2
//SWEP.ZoomPos = Vector(0, -0.0027, 2.6866)
SWEP.FakePos = Vector(-18, 4.8, 2.0)
SWEP.FakeAng = Angle(0.0, 0.0, 0)
SWEP.AttachmentPos = Vector(5.5, 0.2, 0.45)
SWEP.AttachmentAng = Angle(0, 0, 0)
//SWEP.MagIndex = 53
//MagazineSwap
--PrintBones(Entity(1):GetActiveWeapon():GetWM())

SWEP.CanEpicRun = true
SWEP.EpicRunPos = Vector(2, 5, 2)
SWEP.FakeAttachment = "1"
SWEP.FakeEjectBrassATT = "2"

SWEP.FakeReloadSounds = {
	[0.22] = "weapons/universal/uni_crawl_l_03.wav",
	[0.35] = "weapons/mp40/handling/mp40_magout.wav",
	--[0.34] = "weapons/ak74/ak74_magout_rattle.wav",
	[0.45] = "weapons/universal/uni_crawl_l_02.wav",
	[0.75] = "weapons/mp40/handling/mp40_magin.wav",
	[0.94] = "weapons/universal/uni_crawl_l_04.wav",
	--[0.9] = "zcitysnd/sound/weapons/m9/handling/m9_maghit.wav",
	--[0.95] = "weapons/ak74/ak74_boltback.wav"
}
--SWEP.GetDebug = false
SWEP.FakeEmptyReloadSounds = {
	[0.20] = "weapons/universal/uni_crawl_l_03.wav",
	[0.3] = "weapons/mp40/handling/mp40_magout.wav",
	--[0.34] = "weapons/ak74/ak74_magout_rattle.wav",
	[0.4] = "weapons/universal/uni_crawl_l_02.wav",
	[0.6] = "weapons/mp40/handling/mp40_magin.wav",
	[0.79] = "weapons/universal/uni_crawl_l_05.wav",
	--[0.83] = "weapons/tfa_ins2/mp7/boltback.wav",
	[0.81] = "weapons/mp40/handling/mp40_boltback.wav",
	[1.02] = "weapons/universal/uni_crawl_l_04.wav",
	--[0.9] = "zcitysnd/sound/weapons/m9/handling/m9_maghit.wav",
	--[0.95] = "weapons/ak74/ak74_boltback.wav"
}
SWEP.MagModel = "models/weapons/upgrades/w_magazine_m45_15.mdl"
local vector_full = Vector(1,1,1)

SWEP.GetDebug = false
SWEP.lmagpos = Vector(0, 0, 0)
SWEP.lmagang = Angle(0, 0, 0)
SWEP.lmagpos2 = Vector(0, -1.1, 3.5)
SWEP.lmagang2 = Angle(0, 0, -17)

SWEP.FakeViewBobBone = "ValveBiped.Bip01_R_Hand"
SWEP.FakeViewBobBaseBone = "ValveBiped.Bip01_R_UpperArm"
SWEP.ViewPunchDiv = 60
SWEP.FakeMagDropBone = 73

SWEP.FakeReloadEvents = {
}

SWEP.AnimList = {
	["idle"] = "idle",
	["reload"] = "reload",
	["reload_empty"] = "reload_empty",
}

SWEP.WepSelectIcon2 = Material("vgui/inventory/e14d84694aae9b4b.png")
SWEP.WepSelectIcon2box = false
SWEP.IconOverride = "entities/ww2_blyskawica.png"

SWEP.weight = 2
SWEP.ScrappersSlot = "Primary"
SWEP.weaponInvCategory = 1
SWEP.CustomShell = "9x19"
--SWEP.EjectPos = Vector(-5,0,11)
--SWEP.EjectAng = Angle(-80,-90,0)
SWEP.Primary.ClipSize = 32
SWEP.Primary.DefaultClip = 32
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "9x19 mm Parabellum"
SWEP.Primary.Cone = 0
SWEP.Primary.Damage = 25
SWEP.Primary.Spread = 0
SWEP.Primary.Force = 15
SWEP.animposmul = 3
SWEP.Primary.Sound = {"mp5k/mp5k_tp.wav", 75, 120, 130}
SWEP.SupressedSound = {"mp5k/mp5k_suppressed_tp.wav", 55, 90, 100}
SWEP.Primary.Wait = 0.095
SWEP.ReloadTime = 5.2
SWEP.ReloadSoundes = {
	"none",
	"none",
	"pwb/weapons/tmp/clipout.wav",
	"none",
	"none",
	"pwb/weapons/tmp/clipin.wav",
	"none",
	"none",
	"weapons/tfa_ins2/mp7/boltback.wav",
	"none",
	"weapons/tfa_ins2/mp7/boltrelease.wav",
	"none",
	"none",
	"none",
	"none"
}
SWEP.HoldType = "rpg"
SWEP.ZoomPos = Vector(0, 0.9361, 8.2235)
SWEP.RHandPos = Vector(-14, -1, 3)
SWEP.LHandPos = false
SWEP.Spray = {}
for i = 1, 32 do
	SWEP.Spray[i] = Angle(-0.015 - math.cos(i) * 0.025, math.cos(i * 8) * 0.025, 0) * 2.5
end

SWEP.availableAttachments = {
}

SWEP.LocalMuzzlePos = Vector(9.2, 0.97, 7.10)
SWEP.LocalMuzzleAng = Angle(-0.4, 0.0, 0)
SWEP.WeaponEyeAngles = Angle(-1.5, -0.5, 0)

SWEP.Ergonomics = 0.9
SWEP.DistSound = "m9/m9_dist.wav"
SWEP.OpenBolt = true
SWEP.Penetration = 7
SWEP.WorldPos = Vector(10.7, -0.5, 2.5)
SWEP.WorldAng = Angle(2, 0.7, 0)
SWEP.UseCustomWorldModel = true
SWEP.attPos = Vector(-5.5, -0.15, -0.5)
SWEP.attAng = Angle(-0.03, -0.3, 0)
SWEP.lengthSub = 10
SWEP.SetSupressor = false
SWEP.holsteredBone = "ValveBiped.Bip01_Spine2"
SWEP.holsteredPos = Vector(-1, 9, -10.5)
SWEP.holsteredAng = Angle(210, -5, 180)
SWEP.handsAng = Angle(-10, 5, 0)

--local to head
SWEP.RHPos = Vector(5.8, -5.5, 3.5)
SWEP.RHAng = Angle(0, 5, 90)
--local to rh
SWEP.LHPos = Vector(7.5, -1, -3.5)
SWEP.LHAng = Angle(-40, 10, -90)


SWEP.ShootAnimMul = 2.5


function SWEP:AnimHoldPost(model)
	--self:BoneSet("l_finger0", Vector(0, 0, 0), Angle(-5, -10, 0))
	--self:BoneSet("l_finger02", Vector(0, 0, 0), Angle(0, 25, 0))
	--self:BoneSet("l_finger01", Vector(0, 0, 0), Angle(-25, 40, 0))
	--self:BoneSet("l_finger1", Vector(0, 0, 0), Angle(-10, -40, 0))
	--self:BoneSet("l_finger11", Vector(0, 0, 0), Angle(-10, -40, 0))
	--self:BoneSet("l_finger2", Vector(0, 0, 0), Angle(-5, -50, 0))
	--self:BoneSet("l_finger21", Vector(0, 0, 0), Angle(0, -10, 0))
end

function SWEP:DrawPost()
	local wep = self:GetWeaponEntity()
	if CLIENT and IsValid(wep) then
		self.shooanim = LerpFT(0.4,self.shooanim or 0,(self:Clip1() > 0 or self.reload) and 0 or 3)
		wep:ManipulateBonePosition(102,Vector(0.85*self.shooanim ,0 ,0 ),false)
	end
end	

--RELOAD ANIMS SMG????

SWEP.ReloadAnimLH = {
	Vector(0,0,0)
}
SWEP.ReloadAnimLHAng = {
	Angle(0,0,0)
}
SWEP.ReloadSlideAnim = {
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	5,
	5,
	5,
	0,
	0,
	0,
	0,
	0,
	0
}

SWEP.ReloadAnimRH = {
	Vector(0,0,0),
	Vector(0,2,4),
	Vector(0,0,5),
	Vector(-5,-3,9),
	Vector(-15,-15,2),
	Vector(-15,-15,2),
	Vector(-2,1,8),
	Vector(0,0,4),
	Vector(0,0,4),
	Vector(0,0,4),
	"fastreload",
	Vector(-4,1,-3),
	Vector(-8,1,-3),
	Vector(-8,1,-3),
	Vector(-4,4,-1),
	"reloadend",
	"reloadend"
}
SWEP.ReloadAnimRHAng = {
	Angle(0,0,0)
}
SWEP.ReloadAnimWepAng = {
	Angle(0,0,0),
	Angle(-25,25,-44),
	Angle(-15,25,-45),
	Angle(-25,25,-45),
	Angle(-35,26,-44),
	Angle(-35,25,-45),
	Angle(-25,25,-44),
	Angle(-25,25,-44),
	Angle(-45,45,-55),
	Angle(-35,45,-55),
	Angle(-25,25,-44),
	Angle(0,0,0)
}

-- Inspect Assault

SWEP.InspectAnimLH = {
	Vector(0,0,0)
}
SWEP.InspectAnimLHAng = {
	Angle(0,0,0)
}
SWEP.InspectAnimRH = {
	Vector(0,0,0)
}
SWEP.InspectAnimRHAng = {
	Angle(0,0,0)
}
SWEP.InspectAnimWepAng = {
	Angle(0,0,0),
	Angle(15,15,15),
	Angle(15,15,24),
	Angle(15,15,24),
	Angle(15,15,24),
	Angle(15,7,24),
	Angle(10,3,-5),
	Angle(2,3,-15),
	Angle(0,4,-22),
	Angle(0,3,-45),
	Angle(0,3,-45),
	Angle(0,-2,-2),
	Angle(0,0,0)
}