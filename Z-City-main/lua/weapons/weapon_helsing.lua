--я врун
SWEP.Base = "homigrad_base"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.PrintName = "Helsing"
SWEP.Author = "Unknown..."
SWEP.Instructions = "The Helsing is a semi-automatic, revolving octuple-barreled crossbow that was created from scrap."
SWEP.Category = "Оружие — прочее"
SWEP.Slot = 2
SWEP.SlotPos = 10
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/w_rif_ak47.mdl"
SWEP.WorldModelFake = "models/weapons/c_helsing.mdl"
--PrintBones(Entity(1):GetActiveWeapon():GetWM())

SWEP.FakePos = Vector(-17.5, 6.4, 8.65)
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

local function UpdateVisualBullets(mdl,count)
	for i = 0, 8 do
		local boneid = 43 + i
		mdl:ManipulateBoneScale(boneid,i <= count and Vector(1,1,1) or Vector(0,0,0))
	end
end

SWEP.FakeReloadSounds = {
	[0.18] = "weapons/universal/uni_crawl_l_03.wav",
	[0.4] = "weapons/arccw_ur/g3/struggle.ogg",
	[0.55] = "weapons/newakm/akmm_magout_rattle.wav",
	--[0.37] = "weapons/m4a1/m4a1_magrelease.wav",
	[0.9] = "weapons/arccw_ur/aw_placeholders/magtap.ogg",
	[0.85] = "weapons/ak47/ak47_magout_rattle.wav",
	[0.93] = "weapons/universal/uni_crawl_l_04.wav",
	--[0.92] = "weapons/m45/m45_boltrelease.wav",
}

SWEP.FakeEmptyReloadSounds = {
	[0.18] = "weapons/universal/uni_crawl_l_03.wav",
	[0.4] = "weapons/arccw_ur/g3/struggle.ogg",
	[0.55] = "weapons/newakm/akmm_magout_rattle.wav",
	--[0.37] = "weapons/m4a1/m4a1_magrelease.wav",
	[0.9] = "weapons/arccw_ur/aw_placeholders/magtap.ogg",
	[0.85] = "weapons/ak47/ak47_magout_rattle.wav",
	[0.93] = "weapons/universal/uni_crawl_l_04.wav",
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
		[0.6] = function(self) UpdateVisualBullets(self:GetWM(), math.min(self:GetOwner():GetAmmoCount(self:GetPrimaryAmmoType()) + self:Clip1(),8)) end
	}
end

SWEP.FakeMagDropBone = "glock_mag"
SWEP.WepSelectIcon2 = Material("vgui/inventory/hellsing.png")
SWEP.WepSelectIcon2box = false
SWEP.IconOverride = "entities/arccw_helsing.png"
SWEP.ScrappersSlot = "Primary"
SWEP.weaponInvCategory = 1
SWEP.ShellEject = ""
SWEP.Primary.ClipSize = 8
SWEP.Primary.DefaultClip = 8
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "Armature"
SWEP.Primary.Cone = 0
SWEP.Primary.Damage = 1
SWEP.Primary.Sound = {"weapons/ash12.7/suppressed_fph12.wav", 75, 90, 100}
SWEP.Primary.Force = 25
SWEP.Primary.Wait = 0.7
SWEP.ReloadTime = 5
SWEP.HoldType = "rpg"
SWEP.ZoomPos = Vector(0, 0.5193, 6.4602)
SWEP.RHandPos = Vector(0,0,0)
SWEP.LHandPos = Vector(13,0,0)
SWEP.Ergonomics = 0.85
SWEP.WorldPos = Vector(0,-1,-1)
SWEP.WorldAng = Angle(2, 0, 0)
SWEP.UseCustomWorldModel = true
SWEP.attPos = Vector(-6.55,2.2,-2.1)
SWEP.attAng = Angle(-90,0,0)
SWEP.lengthSub = 25
SWEP.DistSound = ""
SWEP.holsteredBone = "ValveBiped.Bip01_Spine2"
SWEP.holsteredPos = Vector(1, 12, -4.5)
SWEP.holsteredAng = Angle(-150, -10, 180)

SWEP.OpenBolt = true
SWEP.SprayRand = {Angle(-0.05, -0.01, 0), Angle(-0.1, 0.01, 0)}
SWEP.SprayRandOnly = true


SWEP.handsAng = Angle(-5, -1, 0)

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

SWEP.Penetration = 9.8

SWEP.weight = 3.5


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
	
	local tr,pos,ang = self:GetTrace(true)
	local owner = self:GetOwner()
	
	if SERVER then
		local dist, point = util.DistanceToLine(pos, pos - ang:Forward() * 50, owner:EyePos())

		--if(GetGlobalBool("PhysBullets_ReplaceDefault", false))then
		local bullet = {}
			-- bullet.Num = 1
		bullet.Pos = point
		bullet.Dir = ang:Forward()
		bullet.Speed = 120
			-- bullet.Force = ammotype.Force or primary.Force
		bullet.Damage = 120
		bullet.Force = 45
			-- bullet.Size = 0.5
			-- bullet.Spread = ammotype.Spread or self.Primary.Spread or 0
		bullet.AmmoType = "Armature"
		bullet.Attacker = owner.suiciding and Entity(0) or owner
		bullet.IgnoreEntity = not owner.suiciding and (owner.InVehicle and owner:InVehicle() and owner:GetVehicle() or hg.GetCurrentCharacter(owner)) or nil
			-- bullet.Callback = bulletHit
			-- bullet.TracerName = self.Tracer or "nil"
			-- bullet.Speed = ammotype.Speed
			-- bullet.Distance = ammotype.Distance or 56756
		bullet.Penetration = 9.8

		hg.PhysBullet.CreateBullet(bullet)
			-- self:FireBullets(bullet)
		--else
		--	local projectile = ents.Create("crossbow_projectile")
		--	projectile:SetPos(point)
		--	projectile:SetAngles(ang)
		--	projectile:Spawn()
		--	projectile.Penetration = -(-self.Penetration)
--
		--	local phys = projectile:GetPhysicsObject()
		--	if IsValid(phys) then
		--		phys:SetVelocity(self:GetOwner():GetVelocity() + ang:Forward() * 9000)
		--	end
		--end
	end

	self:EmitShoot()
	self:PrimarySpread()
	self:TakePrimaryAmmo(1)
	UpdateVisualBullets(self:GetWM(),self:Clip1())
	local attpos = self:GetMuzzleAtt(nil, true, true).Pos
	local attang = self:GetMuzzleAtt(nil, true, true).Ang
	ParticleEffect( "muzzleflash_suppressed", attpos, attang )
	if self:Clip1() >= 1 then
	self:PlayAnim("shoot",0.4,false,nil,false,false,true)
	else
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


SWEP.NoWINCHESTERFIRE = true

function SWEP:AnimHoldPost(model)

end

SWEP.LocalMuzzlePos = Vector(22.041,0.5,5.9)
SWEP.LocalMuzzleAng = Angle(0,0,0)
SWEP.WeaponEyeAngles = Angle(-2,0,0)

SWEP.CanSuicide = true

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