SWEP.Base = "homigrad_base"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.PrintName = "Gustloff Volkssturmgewehr"
SWEP.Author = "Gustloff Werke"
SWEP.Instructions = "Gustloff Volkssturmgewehr — название нескольких винтовочных конструкций, разработанных нацистской Германией в последние месяцы Второй мировой войны. Общая черта — сильное упрощение, чтобы адаптироваться к острой нехватке ресурсов и промышленных мощностей Германии на заключительном этапе войны. Калибр 7.92×33 мм Kurz. Конструкция во многом похожа на полуавтоматические пистолеты: вокруг ствола есть кожух и пружина, и весь кожух откатывается назад."
SWEP.Category = "Оружие — штурмовые винтовки"
SWEP.Slot = 2
SWEP.SlotPos = 10
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/w_rif_ak47.mdl"
SWEP.WorldModelFake = "models/weapons/comradebear/ww2/c_vg1-5.mdl"

DEFINE_BASECLASS( "homigrad_base" )

SWEP.FakePos = Vector(-7, 2.6, 5.8)
SWEP.FakeAng = Angle(-0, 0.0, 0)
SWEP.AttachmentPos = Vector(3,3,-26.8)
SWEP.AttachmentAng = Angle(0,-1.5,0)
SWEP.FakeAttachment = "muzzle"
SWEP.FakeBodyGroups = "00000"

SWEP.FakeEjectBrassATT = "2"

SWEP.FakeViewBobBone = "CAM_Homefield"

SWEP.FakeReloadSounds = {
	[0.22] = "weapons/universal/uni_crawl_l_03.wav",
	[0.4] = "weapons/ak47/ak47_magout.wav",
	[0.45] = "weapons/newakm/akmm_magout_rattle.wav",

	[0.8] = "weapons/ak47/ak47_magin.wav",
	[1] = "weapons/universal/uni_crawl_l_03.wav",

}

SWEP.FakeEmptyReloadSounds = {

	[0.22] = "weapons/universal/uni_crawl_l_03.wav",
	[0.35] = "weapons/ak47/ak47_magout.wav",
	[0.4] = "weapons/newakm/akmm_magout_rattle.wav",
	[0.65] = "weapons/ak47/ak47_magin.wav",

	[0.85] = "weapons/tfa_ins2/cz805/boltback.wav",
	[0.9] = "weapons/mk18/mk18_boltrelease.wav",
	[1.01] = "weapons/universal/uni_crawl_l_04.wav",
}

SWEP.MagModel = "models/btk/nam_akmmag.mdl"

SWEP.lmagpos = Vector(0,0,1)
SWEP.lmagang = Angle(30,0,0)
SWEP.lmagpos2 = Vector(0,-2.5,1)
SWEP.lmagang2 = Angle(0,0,-90)
SWEP.stupidgun = true

SWEP.FakeViewBobBone = "ValveBiped.Bip01_R_Hand"
SWEP.FakeViewBobBaseBone = "ValveBiped.Bip01_R_UpperArm"
SWEP.ViewPunchDiv = 60
SWEP.FakeMagDropBone = 57

SWEP.AnimList = {
	["idle"] = "base_idle",
	["reload"] = "base_reload",
	["reload_empty"] = "base_reloadempty",
	-- ["unload"] = "reload",
	-- ["unload_1"] = "idle",
	-- ["reload_unloaded"] = "reload_empty",
}
SWEP.UnloadAnimTime = 3

local vector_full = Vector(1,1,1)


function SWEP:RevertMag()
	-- local wm = self:GetWM()

	-- if IsValid(wm) and wm:GetManipulateBoneScale(55):IsEqualTol(vector_origin, 0.1) then
	-- 	wm:ManipulateBoneScale(55, vector_full)
	-- 	wm:ManipulateBoneScale(56, vector_full)
	-- 	wm:ManipulateBoneScale(57, vector_origin)
	-- 	wm:ManipulateBoneScale(58, vector_origin)
	-- end
end

if CLIENT then
	SWEP.FakeReloadEvents = {
	}
end


SWEP.GunCamPos = Vector(4,-15,-6)
SWEP.GunCamAng = Angle(190,-5,-100)

SWEP.ReloadHold = nil
SWEP.FakeVPShouldUseHand = false

SWEP.weaponInvCategory = 1
SWEP.Primary.ClipSize = 30
SWEP.Primary.DefaultClip = 30
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "7.92x33mm Kurz"
SWEP.Primary.Cone = 0
SWEP.Primary.Damage = 48
SWEP.Primary.Spread = 0
SWEP.Primary.Force = 48
SWEP.ShockMultiplier = 2

SWEP.Primary.Sound = {"weapons/ak47/ak47_tp.wav", 85, 90, 100}
SWEP.Primary.SoundFP = {"weapons/ak47/ak47_fp.wav", 85, 90, 100}

SWEP.SupressedSound = {"weapons/ak47/ak47_suppressed_tp.wav", 65, 90, 100}
SWEP.SupressedSoundFP = {"weapons/ak47/ak47_suppressed_fp.wav", 65, 90, 100}

SWEP.Primary.SoundEmpty = {"weapons/ak47/ak47_empty.wav", 75, 100, 105, CHAN_WEAPON, 2}

SWEP.DistSound = "weapons/ak47/ak47_dist.wav"



SWEP.WepSelectIcon2 = Material("vgui/inventory/newernewer/SINOK.png")
SWEP.IconOverride = "vgui/inventory/newernewer/SINOK.png"
SWEP.ScrappersSlot = "Primary"

SWEP.Primary.Wait = PISTOLS_WAIT
SWEP.ReloadTime = 5.2
SWEP.ReloadSoundes = {
	"none",
	"none",
	"none",
	"weapons/tfa_ins2/ak103/ak103_magout.wav",
	"none",
	"weapons/tfa_ins2/ak103/ak103_magin.wav",
	"none",
	"weapons/tfa_ins2/ak103/ak103_boltback.wav",
	"weapons/tfa_ins2/ak103/ak103_boltrelease.wav",
	"none",
	"none",
	"none"
}

SWEP.LocalMuzzlePos = Vector(22.7,0.15,3.4)
SWEP.LocalMuzzleAng = Angle(-0.0,0,0)
SWEP.WeaponEyeAngles = Angle(0,0,0)

SWEP.PPSMuzzleEffect = "pcf_jack_mf_mrifle1" -- shared in sh_effects.lua

SWEP.HoldType = "rpg"
SWEP.ZoomPos = Vector(0, 0.122, 4.588)
SWEP.availableAttachments = {
	barrel = {
		[1] = {"supressor8", Vector(0,0,0), {}},
		[2] = {"supressor6", Vector(1.8,0.7,0), {}},
		["mount"] = Vector(-1.1,-0.145,0.0),
		["mountAngle"] = Angle(0,0,0)
	},
	}


SWEP.RHandPos = Vector(-12, -1, 4)
SWEP.LHandPos = Vector(7, -3, -2)
SWEP.Spray = {}
for i = 1, 30 do
	SWEP.Spray[i] = Angle(-0.02 - math.cos(i) * 0.03, math.cos(i * i) * 0.02, 0) * 1.2
end

SWEP.Ergonomics = 0.9
SWEP.HaveModel = "models/pwb/weapons/w_akm.mdl"
--SWEP.ShellEject = "EjectBrass_338Mag"
SWEP.CustomShell = "762x39"

SWEP.Penetration = 12.7
SWEP.WorldPos = Vector(4, -1, -1.5)
SWEP.WorldAng = Angle(0, 0, 0)
SWEP.UseCustomWorldModel = true
--https://youtu.be/I7TUHPn_W8c?list=RDEMAfyWQ8p5xUzfAWa3B6zoJg
SWEP.attPos = Vector(-2, -3, 26.8)
SWEP.attAng = Angle(-0, 1.6, 0)
SWEP.lengthSub = 20
SWEP.handsAng = Angle(3, -1, 0)
SWEP.AimHands = Vector(-4, 0.5, -4)


SWEP.weight = 3.6

--local to head
SWEP.RHPos = Vector(3,-6.5,3.5)
SWEP.RHAng = Angle(0,-8,90)
--local to rh
SWEP.LHPos = Vector(15,1.5,-3.5)
SWEP.LHAng = Angle(-110,-180,0)
SWEP.RecoilMul = 0.85

SWEP.ShootAnimMul = 4.5

function SWEP:DrawPost()
	local wep = self:GetWeaponEntity()
	self.vec = self.vec or Vector(0,0,0)
	local vec = self.vec
	if CLIENT and IsValid(wep) then
		self.shooanim = Lerp(FrameTime()*15,self.shooanim or 0,self.ReloadSlideOffset)
		vec[1] = -1.1*self.shooanim
		vec[2] = 0
		vec[3] = 0*self.shooanim
		wep:ManipulateBonePosition(43,vec,false)
	end
end



local lfang4 = Angle(0,70,0)
local lfang3 = Angle(0,-25,0)
local lfang2 = Angle(0,46,0)
local lfang1 = Angle(0,-30,0)
local lfang0 = Angle(0,-7,0)
local vec_zero = Vector(0,0,0)
local l_finger02 = Angle(-10,0,0)
function SWEP:AnimHoldPost()

end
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