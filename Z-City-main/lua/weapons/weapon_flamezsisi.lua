
SWEP.Base = "homigrad_base"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.PrintName = "Flamethrower"
SWEP.Author = "Unknown..."
SWEP.Instructions = "The Flamethrower is a gaseous propellant-based weapon that feeds from heated oil."
SWEP.Category = "Оружие — прочее"
SWEP.Slot = 2
SWEP.SlotPos = 10
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/w_rif_ak47.mdl"
SWEP.WorldModelFake = "models/weapons/metrostuff_k/v_flamethrower.mdl"
--PrintBones(Entity(1):GetActiveWeapon():GetWM())

SWEP.FakePos = Vector(-13, 4, 8.0)
SWEP.FakeAng = Angle(0, 0, 0)
SWEP.AttachmentPos = Vector(0.5,-1.2,-6.5)
SWEP.AttachmentAng = Angle(0,0,0)
SWEP.FakeAttachment = "1"


SWEP.FakeVPShouldUseHand = true

SWEP.AnimList = {
	["idle"] = "idle",
	["reload"] = "reload",
	["reload_empty"] = "reload",
}

SWEP.FakeViewBobBone = "ValveBiped.Bip01_R_Hand"
SWEP.FakeViewBobBaseBone = "ValveBiped.Bip01_R_UpperArm"
SWEP.ViewPunchDiv = 40

SWEP.FakeReloadSounds = {
	[0.18] = "weapons/universal/uni_crawl_l_03.wav",
	[0.4] = "weapons/m249/m249_magout.wav",
	[0.55] = "weapons/newakm/akmm_magout_rattle.wav",
	--[0.37] = "weapons/m4a1/m4a1_magrelease.wav",
	[0.7] = "weapons/gp30/handling/gp30_deselect.wav",
	[0.77] = "weapons/m249/m249_maghit.wav",
	[0.93] = "weapons/universal/uni_crawl_l_04.wav",
	[0.95] = "weapons/m18/m18_detonate.wav",
	--[0.92] = "weapons/m45/m45_boltrelease.wav",
}

SWEP.FakeEmptyReloadSounds = {
	[0.18] = "weapons/universal/uni_crawl_l_03.wav",
	[0.4] = "weapons/m249/m249_magout.wav",
	[0.55] = "weapons/newakm/akmm_magout_rattle.wav",
	--[0.37] = "weapons/m4a1/m4a1_magrelease.wav",
	[0.7] = "weapons/gp30/handling/gp30_deselect.wav",
	[0.77] = "weapons/m249/m249_maghit.wav",
	[0.93] = "weapons/universal/uni_crawl_l_04.wav",
	[0.95] = "weapons/m18/m18_detonate.wav",
	--[0.92] = "weapons/m45/m45_boltrelease.wav",
}

SWEP.lmagpos = Vector(0,0,0)
SWEP.lmagang = Angle(-10,0,0)
SWEP.lmagpos2 = Vector(0,3.5,0.3)
SWEP.lmagang2 = Angle(0,0,-110)

SWEP.GunCamPos = Vector(2.2,-17,-3)
SWEP.GunCamAng = Angle(180,0,-90)

SWEP.MagModel = "models/weapons/zcity/w_glockmag.mdl"

if CLIENT then
	SWEP.FakeReloadEvents = {
	[0.85] = function( self, timeMul )
				self:UpdateMagazinePose( math.min(self:GetOwner():GetAmmoCount(self:GetPrimaryAmmoType()) + self:Clip1(),100) )
		end,
	}
end

SWEP.FakeMagDropBone = "glock_mag"
SWEP.WepSelectIcon2 = Material("vgui/inventory/1_2_3_FIRE.png")
SWEP.WepSelectIcon2box = false
SWEP.IconOverride = "vgui/inventory/1_2_3_FIRE.png"
SWEP.ScrappersSlot = "Primary"
SWEP.weaponInvCategory = 1
SWEP.ShellEject = ""
SWEP.Primary.ClipSize = 100
SWEP.Primary.DefaultClip = 100
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "Heated Oil"
SWEP.Primary.Cone = 0
SWEP.Primary.Damage = 1
SWEP.Primary.Sound = {"weapons/ash12.7/suppressed_fph12.wav", 75, 90, 100}
SWEP.Primary.Force = 25
SWEP.Primary.Wait = 0.05
SWEP.ReloadTime = 10
SWEP.HoldType = "rpg"
SWEP.ZoomPos = Vector(0, 0.5043, 7.6566)
SWEP.RHandPos = Vector(0,0,0)
SWEP.LHandPos = Vector(13,0,0)
SWEP.Ergonomics = 0.75
SWEP.WorldPos = Vector(0,-1,-1)
SWEP.WorldAng = Angle(2, 0, 0)
SWEP.UseCustomWorldModel = true
SWEP.attPos = Vector(1.5,1.1,6.5)
SWEP.attAng = Angle(-0,0,0)
SWEP.lengthSub = 25
SWEP.DistSound = ""
SWEP.holsteredBone = "ValveBiped.Bip01_Spine2"
SWEP.holsteredPos = Vector(1, 7.5, -4.5)
SWEP.holsteredAng = Angle(-150, -10, 180)

SWEP.OpenBolt = true
SWEP.SprayRand = {Angle(-0.05, -0.01, 0), Angle(-0.1, 0.01, 0)}
SWEP.SprayRandOnly = true


SWEP.handsAng = Angle(-5, -1, 0)
--SWEP.AmmoDrawMetod = "nihuya"

	SWEP.DrawAmmoMetods = {
				["Default"] = function(self,texture)
		end
	}

SWEP.ReloadSound = "weapons/crossbow/reload1.wav"
SWEP.ReloadSoundes = {
	"none",
	"weapons/tfa_hl2r/crossbow/crossbow_deploy.wav",
	"none",	
	"weapons/tfa_hl2r/crossbow/bolt_load2.wav",
	"none",
	"weapons/tfa_hl2r/ar2/weapon_movement1.wav",
	"none",
	"none",
	"none"
}
SWEP.AnimShootMul = 2
SWEP.AnimShootHandMul = 5
SWEP.addSprayMul = 2

SWEP.Penetration = 8

SWEP.weight = 5
SWEP.PPSMuzzleEffect = "muzzleflash_m79"

function SWEP:ShootFire(ent, trueAtt)

	-- if !self:GetShooting() then

	-- 	self:SetShooting(true)

	-- 	local effectdata = EffectData()
	-- 	effectdata:SetEntity(self)
	-- 	util.Effect("vfirethrower_jet", effectdata, true, true)

	-- end

	if SERVER then

		local life = math.Rand(5, 10)
		local owner = self:GetOwner()

		-- Determine how far forward we should spawn the fireball (we wish to extend it by default for animation purposes)
		local forwardBoost = math.Rand(20, 40)
		local frac = self:GetTrace().Fraction
		-- We're looking into an obstacle, spawn the fireball exactly on the barrel
		if frac < 0.001245 then
			forwardBoost = 1
		end

		local forward = self:GetOwner():EyeAngles():Forward()
		local tr,pos,ang = self:GetTrace(true)
		--local pos = self.Owner:GetShootPos() + gun + forward * forwardBoost
		local vel = forward * math.Rand(1000, 1200)
		local feedCarry = math.Rand(5, 10)
		CreateVFireBall(life, feedCarry, pos, vel, owner)
	end

end
SWEP.DeploySnd = {"weapons/vfirethrower/deploy.wav", 55, 100, 110}
SWEP.HolsterSnd = {"weapons/vfirethrower/undeploy.wav", 55, 100, 110}

function SWEP:Shoot(override)
	if not self:CanPrimaryAttack() then return false end
	if not self:CanUse() then return false end
	if self:Clip1() == 0 then return end
	local primary = self.Primary
	if not self.drawBullet then
		self.LastPrimaryDryFire = CurTime()
		self:PrimaryShootEmpty()
		primary.Automatic = false
		return false
	end
	local owner = self:GetOwner()
	if primary.Next > CurTime() then return false end
	if (primary.NextFire or 0) > CurTime() then return false end
	primary.Next = CurTime() + primary.Wait
	self:SetLastShootTime(CurTime())
	primary.Automatic = weapons.Get(self:GetClass()).Primary.Automatic
	local attpos = self:GetMuzzleAtt(nil, true, true).Pos
	local attang = self:GetMuzzleAtt(nil, true, true).Ang
	
	local tr,pos,ang = self:GetTrace(true)
	local owner = self:GetOwner()
	owner:ViewPunch(Angle(math.Rand(-0.5, -1.1),0,0))

	if self:GetNextPrimaryFire() > CurTime() then return end

	if IsFirstTimePredicted() then

	--self:ShootFire()
		if (self.Owner:KeyPressed(IN_ATTACK) || !self.Sound) then

			ParticleEffect( "muzzleflash_m79", attpos, attang )
			owner:ViewPunch(Angle(-2.5,0,0))
				self.Sound = CreateSound(self.Owner, Sound("weapons/vfirethrower/fire.wav"))
			end

			if (self.Sound) then self.Sound:PlayEx(1, math.random(80, 110)) end
	
	self:ShootFire()
	--ent:SetPos(owner:GetShootPos() + owner:GetForward()*35)
	self:TakePrimaryAmmo(1)
	if CLIENT then
		self:UpdateMagazinePose()
	end
	--ParticleEffect( "vfirethrower_jet", attpos, attang )
end
end

if CLIENT then

	function SWEP:ReloadStart()
		if not self or not IsValid(self:GetOwner()) then return end
		hook.Run("HGReloading", self)
		--self:SetHold(self.ReloadHold or self.HoldType)
		--self:GetOwner():SetAnimation(PLAYER_RELOAD)
	end
end

function SWEP:PlayCloseSound()
	self:EmitSound("weapons/vfirethrower/close.wav", 80, math.random(90, 110))
end

function SWEP:ThinkAdd()
	if (self.Owner:KeyReleased(IN_ATTACK) || (!self.Owner:KeyDown(IN_ATTACK) && self.Sound)) or self:Clip1() < 1 then
		if (self.Sound) then
			self.Sound:Stop()
			self.Sound = nil
			self:PlayCloseSound()
			if (!game.SinglePlayer()) then self:CallOnClient("PlayCloseSound", "") end
		end
		end
end


function SWEP:UpdateMagazinePose(overideClip)
	if CLIENT and IsValid(self:GetWM()) then
		local clipSize = self.Primary.ClipSize or 100
		local currentAmmo = (overideClip or self:Clip1())

		local poseparam = math.SnapTo( currentAmmo / 1, 1)
		self:GetWM():SetPoseParameter("unload", poseparam)
	end
end

function SWEP:OnReloaded()
	self.BaseClass.OnReloaded(self)

	if CLIENT then
		timer.Simple(0.1, function()
			if IsValid(self) then
				self:UpdateMagazinePose()
			end
		end)
	end
end

function SWEP:Initialize()
	self.BaseClass.Initialize(self)

	if CLIENT then
		timer.Simple(0.1, function()
			if IsValid(self) then
				self:UpdateMagazinePose()
			end
		end)
	end
end

function SWEP:SetClip1(amount)
	self.BaseClass.SetClip1(self, amount)

	if CLIENT then
		self:UpdateMagazinePose()
	end
end


SWEP.NoWINCHESTERFIRE = true

function SWEP:AnimHoldPost(model)

end

function SWEP:ModelCreated(model)
	if CLIENT and self:GetWM() and not isbool(self:GetWM()) then
		self:GetWM():SetPoseParameter("charge",600)
	end
end

SWEP.LocalMuzzlePos = Vector(45.041,2.5,5.0)
SWEP.LocalMuzzleAng = Angle(0,0,0)
SWEP.WeaponEyeAngles = Angle(-2,0,0)

SWEP.CanSuicide = false

--local to head
SWEP.RHPos = Vector(5.5,-7.5,4)
SWEP.RHAng = Angle(0,-5,90)
--local to rh
SWEP.LHPos = Vector(14,-1,-5)
SWEP.LHAng = Angle(-90,-90,-90)

local finger1 = Angle(-15,0,5)
local finger2 = Angle(-15,45,-5)

--RELOAD ANIMS PISTOL

SWEP.ReloadAnimLH = {
	Vector(0,0,0),
	Vector(-7,10,-10),
	Vector(-2,-5,0),
	Vector(1,-9,5),
	Vector(1,-7,0),
	"reloadend",
	Vector(-4,-1,0),
	Vector(0,0,0),
	Vector(0,0,0)
}
SWEP.ReloadAnimLHAng = {
	Angle(0,0,0),
	Angle(-180,180,0),
	Angle(-180,180,-45),
	Angle(-180,180,15),
	Angle(-185,185,15),
	Angle(-2,5,0),
	Angle(0,0,0),
}

SWEP.ReloadAnimRH = {
	Vector(0,0,0)
}
SWEP.ReloadAnimRHAng = {
	Angle(0,0,0)
}
SWEP.ReloadAnimWepAng = {
	Angle(0,0,0),
	Angle(-5,16,1),
	Angle(-3,14,2),
	Angle(12,15,-1),
	Angle(-5,14,0),
	Angle(0,16,0),
	Angle(0,-2,-2),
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