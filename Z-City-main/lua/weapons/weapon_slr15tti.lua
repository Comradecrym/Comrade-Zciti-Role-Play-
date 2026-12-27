
SWEP.Base = "homigrad_base"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.PrintName = "TTI SLR-15"
SWEP.Author = "Taran Tactical Innovations"
SWEP.Instructions = "TTI SLR-15 — автоматическая винтовка калибра 5.56×45 мм.\n\nСкорострельность 900 выстрелов в минуту."
SWEP.Category = "Оружие — штурмовые винтовки"
SWEP.Slot = 2
SWEP.SlotPos = 10
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/w_rif_m4a1.mdl"
SWEP.WorldModelFake = "models/weapons/sobakapol/c_rtx_slr15_nmrih.mdl" -- Контент инсурги https://steamcommunity.com/sharedfiles/filedetails/?id=3437590840 models/weapons/zcity/v_416c.mdl
--uncomment for funny
SWEP.FakePos = Vector(-16.0, 4.3, 5)
SWEP.FakeAng = Angle(0, 0, 0)
SWEP.AttachmentPos = Vector(-25.18,2.5,-0.1)
SWEP.AttachmentAng = Angle(0,90,-91)
--PrintBones(Entity(1):GetActiveWeapon():GetWM())
//SWEP.MagIndex = 53
//MagazineSwap
--Entity(1):GetActiveWeapon():GetWM():SetSubMaterial(0,"NULL")

SWEP.stupidgun = true
SWEP.FakeAttachment = "muzzle"
SWEP.FakeEjectBrassATT = "eject"

SWEP.lmagpos = Vector(0,0,0)
SWEP.lmagang = Angle(0,0,0)
SWEP.lmagpos2 = Vector(0,-1,6.3)
SWEP.lmagang2 = Angle(0,0,-90)
SWEP.lmagpos3 = Vector(0,0,0)
SWEP.lmagang3 = Angle(0,0,0)
SWEP.FakeMagDropBone = 97

SWEP.FakeReloadSounds = {
	[0.22] = "weapons/universal/uni_crawl_l_03.wav",
	[0.29] = "weapons/arccw_ud/m16/magout_empty.ogg",
	[0.32] = "weapons/ak74/ak74_magout_rattle.wav",

	[0.59] = "weapons/arccw_ud/m16/grab.ogg",
	[0.60] = "weapons/arccw_ud/m16/pmagin.ogg",
	[0.70] = "weapons/universal/uni_crawl_l_03.wav",
	[0.90] = "weapons/universal/uni_crawl_l_04.wav",

}

SWEP.FakeEmptyReloadSounds = {

	[0.22] = "weapons/universal/uni_crawl_l_03.wav",
	[0.29] = "weapons/arccw_ud/m16/magout_empty.ogg",
	[0.32] = "weapons/ak74/ak74_magout_rattle.wav",
	[0.48] = "weapons/arccw_ud/m16/grab.ogg",
	[0.55] = "weapons/arccw_ud/m16/pmagin.ogg",

	[0.85] = "weapons/arccw_ud/m16/boltdrop.ogg",
	[0.95] = "weapons/universal/uni_crawl_l_04.wav",
}

SWEP.MagModel = "models/weapons/arc9/darsu_eft/mods/mag_stanag_fn_mk16_std_556x45_30.mdl"

local vector_full = Vector(1,1,1)
local vecPochtiZero = Vector(0.01,0.01,0.01)
if CLIENT then
	SWEP.FakeReloadEvents = {
		[0.3] = function( self, timeMul )
				hg.CreateMag( self, Vector(0,0,0) )
				hg.WMSetBoneScale(self, 97, vecPochtiZero)
				hg.WMSetBoneScale(self, 98, vecPochtiZero)
		end,
		[0.42] = function( self, timeMul )
				hg.WMSetBoneScale(self, 97, vector_full)
				hg.WMSetBoneScale(self, 98, vector_full)
		end,
	}
end

SWEP.AnimList = {
	["idle"] = "idle01",
	["reload"] = "reload_ne2",
	["reload_empty"] = "reload_dry2",
}
SWEP.NoIdleLoop = true 

SWEP.GunCamPos = Vector(5,-10,-5)
SWEP.GunCamAng = Angle(180,-95,-75)

SWEP.weaponInvCategory = 1
SWEP.addSprayMul = 0.3
SWEP.Primary.ClipSize = 30
SWEP.Primary.DefaultClip = 30
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "5.56x45 mm"
SWEP.Primary.Cone = 0
SWEP.Primary.Damage = 44
SWEP.Primary.Spread = 0
SWEP.Primary.Force = 44
SWEP.ShockMultiplier = 3
SWEP.Primary.Sound = {"m4a1/m4a1_fp.wav", 75, 90, 100}
SWEP.SupressedSound = {"m4a1/m4a1_suppressed_fp.wav", 65, 90, 100}
SWEP.Primary.Wait = 0.065

SWEP.CustomShell = "556x45"
SWEP.ScrappersSlot = "Primary"
SWEP.WepSelectIcon2 = Material("vgui/inventory/tfa_nmrih_slr15.png")
SWEP.WepSelectIcon2box = false
SWEP.IconOverride = "vgui/hud/tfa_nmrih_slr15"

SWEP.LocalMuzzlePos = Vector(16.8,1.25,2.25)
SWEP.LocalMuzzleAng = Angle(0.0,0,0)
SWEP.WeaponEyeAngles = Angle(0,-90,0.5)

SWEP.weight = 2.6

SWEP.availableAttachments = {
	barrel = {
		[1] = {"supressor2", Vector(0,0,0), {}},
		[2] = {"supressor6", Vector(3.2,0,-0.2), {}},
		["mount"] = Vector(-2.6,0.4,0.18),
	},
	sight = {
		["mountType"] = {"picatinny","ironsight"},
		["mount"] = {ironsight = Vector(-10.2 - 4.5, 1.7 - 0.4, 0.05), picatinny = Vector(-11.8 - 6, 1.7 - 0.45, 0.05)},
		["mountAngle"] = Angle(0,0,0),
	},
	grip = {
		[1] = {"grip3", Vector(1,0,0), {}},
		["mount"] = Vector(4 + 9 - 6, -0.6 + 1, 0.0),
		["mountType"] = "picatinny"
	},
	underbarrel = {
	[1] = {"laser5", Vector(0.0,0.25,0.1), {}},

		["mount"] = {["picatinny"] = Vector(11.22,0.25,0.05),["picatinny_small"] =Vector(8.7, -0.3, 0.25)},
		["mountAngle"] = {["picatinny_small"] = Angle(0.9, -0.06, 0),["picatinny"] = Angle(-0.05, 0.4, 0)},
		["mountType"] = {"picatinny_small","picatinny"},
	}
}

SWEP.StartAtt = {"ironsight1"}

SWEP.ReloadTime = 3.5
SWEP.ReloadSoundes = {
	"none",
	"none",
	"none",
	"pwb2/weapons/m4a1/ru-556 clip out 1.wav",
	"none",
	"none",
	"pwb2/weapons/m4a1/ru-556 clip in 2.wav",
	"none",
	"none",
	"pwb2/weapons/m4a1/ru-556 bolt back.wav",
	"pwb2/weapons/m4a1/ru-556 bolt forward.wav",
	"none",
	"none",
	"none",
	"none"
}

SWEP.PPSMuzzleEffect = "pcf_jack_mf_mrifle2" -- shared in sh_effects.lua

SWEP.HoldType = "rpg"
SWEP.ZoomPos = Vector(0, 1.1866, 5.0956)

SWEP.attPos = Vector(-4.7, -0.01, -25.2)
SWEP.attAng = Angle(90, 90, 180)

SWEP.cameraShakeMul = 0.7

SWEP.rotatehuy = 0

SWEP.Ergonomics = 1.15
SWEP.Penetration = 13
SWEP.WorldPos = Vector(10, -0, -2)
SWEP.WorldAng = Angle(0, 0, 0)
SWEP.UseCustomWorldModel = true

--local to head
SWEP.RHPos = Vector(2,-6.2,3.2)
SWEP.RHAng = Angle(0,-15,90)
--local to rh
SWEP.LHPos = Vector(13,1.5,-4)
SWEP.LHAng = Angle(-80,90,90)

local finger1 = Angle(15, -15, 0)
local finger2 = Angle(-40, 20, 40)

SWEP.holsteredBone = "ValveBiped.Bip01_Spine2"
SWEP.holsteredPos = Vector(6, 10, -4)
SWEP.holsteredAng = Angle(210, 0, 180)

function SWEP:DrawPost()
	local wep = self:GetWeaponEntity()
	if CLIENT and IsValid(wep) then
		self.shooanim = LerpFT(0.4,self.shooanim or 0,(self:Clip1() > 0 or self.reload) and 0 or 3)
		--wep:ManipulateBonePosition(96,Vector(-1.5*self.shooanim ,0 ,0 ),false)
	end
end

local ang1 = Angle(10, -10, 20)
local ang2 = Angle(0, 40, 0)
local ang3 = Angle(0, 10, 0)

function SWEP:AnimHoldPost()
	self:BoneSet("l_finger0", vector_origin, ang1)
	self:BoneSet("l_finger02", vector_origin, ang2)
	self:BoneSet("l_finger2", vector_origin, ang3)
end

-- RELOAD ANIM SR25/AR15
SWEP.ReloadAnimLH = {
	Vector(0,0,0),
	Vector(-2,1,-8),
	Vector(-2,2,-9),
	Vector(-2,2,-9),
	Vector(-2,7,-10),
	Vector(-15,5,-25),
	Vector(-15,15,-25),
	Vector(-5,15,-25),
	Vector(-2,4,-10),
	Vector(-2,2,-10),
	Vector(-2,2,-10),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
}

SWEP.ReloadAnimRH = {
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	"fastreload",
	Vector(-3,1,-3),
	Vector(-3,2,-3),
	Vector(-3,3,-3),
	Vector(-9,3,-3),
	Vector(-9,3,-3),
	Vector(0,3,-3),
	"reloadend",
	Vector(0,0,0),
	Vector(0,0,0),
}

SWEP.ReloadAnimLHAng = {
	Angle(0,0,0),
	Angle(-60,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(0,0,95),
	Angle(0,0,60),
	Angle(0,0,30),
	Angle(0,0,2),
	Angle(0,0,0),
}

SWEP.ReloadAnimRHAng = {
	Angle(0,0,0),
}

SWEP.ReloadAnimWepAng = {
	Angle(0,0,0),
	Angle(-15,25,-15),
	Angle(-15,25,-25),
	Angle(5,28,-25),
	Angle(5,25,-25),
	Angle(1,24,-22),
	Angle(2,25,-21),
	Angle(-5,24,-22),
	Angle(1,25,-21),
	Angle(0,24,-22),
	Angle(1,25,-32),
	Angle(-5,24,-25),
	Angle(0,25,-26),
	Angle(0,0,2),
	Angle(0,0,0),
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
	0,
	0,
	4,
	4,
	4,
	0,
	0,
	0,
	0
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