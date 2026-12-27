
SWEP.Base = "homigrad_base"
if SERVER then
	util.AddNetworkString("RemoveWeapon")

net.Receive("RemoveWeapon", function(_, ply)
    local wep = ply:GetActiveWeapon()

    if IsValid(wep) then
        wep:Remove()
	else
    end
end)
end
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.PrintName = "AT4"
SWEP.Author = "Alliant Techsystems"
SWEP.Instructions = "AT4 — шведский 84-мм безоткатный противотанковый гранатомёт одноразового использования, переносимый и стреляющий с плеча, производства Alliant Techsystems."
SWEP.Category = "Оружие — гранатомёты"
SWEP.Slot = 2
SWEP.SlotPos = 10
SWEP.ViewModel = ""
SWEP.cameraShakeMul = 2.5
SWEP.WorldModel = "models/weapons/w_rocket_launcher.mdl"
SWEP.WorldModelFake = "models/weapons/chandstest/v_at4.mdl"

SWEP.FakePos = Vector(-11, 3, 9)
SWEP.FakeAng = Angle(-8, -10, 0)
SWEP.AttachmentPos = Vector(0.3,3.8,-13)
SWEP.AttachmentAng = Angle(0,0,0)
SWEP.FakeAttachment = "muzzle"
SWEP.FakeVPShouldUseHand = true
SWEP.FakeScale = 1.1

SWEP.WepSelectIcon2 = Material("vgui/tfa_ins2_wpns_icons/tfa_ins2_wpn_at4_kill")
SWEP.IconOverride = "vgui/tfa_ins2_wpns_icons/tfa_ins2_wpn_at4_kill"

SWEP.weight = 5
SWEP.ScrappersSlot = "Primary"
local vector_full = Vector(1, 1, 1)
SWEP.CanEpicRun = false
SWEP.EpicRunPos = Vector(1,2,2)
SWEP.MagModel = "models/weapons/w_at4.mdl"
SWEP.FakeMagDropBone = 60
SWEP.lmagpos2 = Vector(0,-0.0,0)
SWEP.lmagang2 = Angle(0,0,0)
SWEP.AnimsEvents = {
	["base_ready"] = {
		[0.3] = function(self)
			self:EmitSound("weapons/at4/at4_latch_01.wav",75)
		end,
		[0.45] = function(self)
			self:EmitSound("weapons/at4/at4_latch_02.wav",75)
		end,
		[0.65] = function(self)
			self:EmitSound("weapons/at4/at4_ready.wav",75)
		end,
		[0.75] = function(self)
			self:EmitSound("weapons/at4/at4_shoulder.wav",75)
		end,
	},
		["base_toss"] = {
		[0.55] = function(self)
			self:EmitSound("weapons/movement/weapon_movement1.wav",75)
		end,
		[0.75] = function(self)
			if not IsValid(self:GetOwner()) then return end
			if wep:GetClass() == "weapon_at4t" then
			hg.CreateMag( self, Vector(0,-20,-20), nil, true )
			for i = 60, 63 do
				hg.WMSetBoneScale(self, i, vector_origin)
			end
			for i = 66, 75 do
				hg.WMSetBoneScale(self, i, vector_origin)
			end
			else
			self:PlayAnim("base_idle",1,nil,false)
			end
		end,
		[0.82] = function(self)
			if not IsValid(self:GetOwner()) then return end
			if wep:GetClass() == "weapon_at4t" then
			net.Start("RemoveWeapon")
			net.SendToServer()
			else
			end
		end,
	},
}



SWEP.FakeViewBobBone = "ValveBiped.Bip01_L_Hand"
SWEP.FakeViewBobBaseBone = "ValveBiped.Bip01_L_UpperArm"
SWEP.ViewPunchDiv = 60

SWEP.weaponInvCategory = 2
SWEP.ShellEject = ""
SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "RPG Rocket"--rpg rounds
SWEP.Primary.Cone = 0
SWEP.Primary.Damage = 1
SWEP.Primary.Sound = {"weapons/at4/at4_fp.wav", 75, 90, 100}
SWEP.Primary.Force = 75
SWEP.Primary.Wait = 2
SWEP.ReloadTime = 2.3
SWEP.DeploySnd = {"weapons/ins2rpg7/handling/rpg7_fetch.wav", 75, 100, 110}
SWEP.HolsterSnd = {"weapons/ins2rpg7/handling/rpg7_endgrab.wav", 75, 100, 110}
SWEP.HoldType = "rpg"
SWEP.ZoomPos = Vector(0, 1.7732, 7.1095)
SWEP.RHandPos = Vector(0,0,0)
SWEP.LHandPos = false--Vector(13,0,0)
SWEP.Ergonomics = 0.9
SWEP.WorldPos = Vector(-5,-4,0)
SWEP.WorldAng = Angle(0, 0, 0)
SWEP.UseCustomWorldModel = true
SWEP.attPos = Vector(0,-4,13)
SWEP.attAng = Angle(0,0,0)
SWEP.lengthSub = 25
SWEP.DistSound = "weapons/at4/at4_dist.wav"
SWEP.holsteredBone = "ValveBiped.Bip01_Spine2"
SWEP.holsteredPos = Vector(10,2,-0)
SWEP.holsteredAng = Angle(0, 0,-260)
SWEP.OpenBolt = true
SWEP.SprayRand = {Angle(-0.05, -0.01, 0), Angle(-0.1, 0.01, 0)}
SWEP.SprayRandOnly = true
SWEP.Penetration = 10
SWEP.ReloadSound = "weapons/tfa_hl2r/rpg/rpg_reload1.wav"
SWEP.ReloadHold = "pistol"
SWEP.AnimShootMul = 5
SWEP.AnimShootHandMul = 5
SWEP.addSprayMul = 1
SWEP.ReloadTime = 5
SWEP.CanSuicide = false
SWEP.ShootAnimMul = 8
function SWEP:Deploy()
	self.BaseClass.Deploy(self)
	if self:Clip1() >= 1 then
	self:PlayAnim("base_ready",3,nil,false)
	else
	self:PlayAnim("base_toss",1,nil,false)
	end
end

function SWEP:OwnerChanged()
self.BaseClass.OwnerChanged(self)
   if not IsValid(self:GetOwner()) then return end
   if self:Clip1() >= 1 then
	self:PlayAnim("base_ready",3,nil,false)
	else
	self:PlayAnim("base_toss",1,nil,false)
	end
end

SWEP.punchmul = 2
SWEP.punchspeed = 6
SWEP.podkid = 0
--local to head
SWEP.RHPos = Vector(14,-6,7)
SWEP.RHAng = Angle(0,0,90)
--local to rh
SWEP.LHPos = Vector(-6,0,-4.5)
SWEP.LHAng = Angle(-0,0,-100)

SWEP.availableAttachments = {}


SWEP.AnimList = {
	["idle"] = "base_idle",
	["reload"] = "base_reloadempty",
	["unload"] = "base_toss",
	["reload_empty"] = "base_reloadempty",
}
SWEP.UnloadAnimTime = 1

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

	if primary.Next > CurTime() then return false end
	if (primary.NextFire or 0) > CurTime() then return false end
	primary.Next = CurTime() + primary.Wait
	self:SetLastShootTime(CurTime())
	primary.Automatic = weapons.Get(self:GetClass()).Primary.Automatic

    local gun = self:GetWeaponEntity()
	local tr, pos, ang = self:GetTrace(true)
	self:TakePrimaryAmmo(1)

	local owner = self:GetOwner()
	if SERVER then
		local projectile = ents.Create("at44_projectile")
		projectile.owner = owner
		projectile:SetPos(pos + ang:Forward() * (owner:GetVelocity():Length()/3) + ang:Right() * 5 + ang:Up() * -2)
		projectile:SetAngles(ang)
		local owncheck = IsValid(owner) and (owner:IsNPC() and owner or owner:InVehicle() and owner:GetVehicle())
		projectile:SetOwner(IsValid(owner) and (owncheck or owner) or self)
		projectile:Spawn()
		projectile:SetModel("models/weapons/comradebear/ww2/proj_panzerfaust30_klein.mdl")
		timer.Simple(.1, function()
			if IsValid(projectile) then
				projectile:SetModel("models/weapons/comradebear/ww2/proj_panzerfaust30_klein.mdl")
			end
		end)
		projectile.Penetration = -(-self.Penetration)

		local phys = projectile:GetPhysicsObject()
		if IsValid(phys) then
			local initialVelocity = owner:GetVelocity() + ang:Forward() * 5249
			phys:SetVelocity(initialVelocity)
			phys:EnableGravity(false)
			timer.Simple(0.2, function()
				if IsValid(projectile) and IsValid(phys) then
					phys:EnableGravity(true)
				end
			end)
		end
		--for i, ent in ipairs(ents.FindInCone(pos, -ang:Forward(), 128, 0.8)) do
		--	if not ent:IsPlayer() then continue end
		--	if ent == hg.GetCurrentCharacter( owner ) then return end
		--	local d = DamageInfo()
		--	d:SetDamage( 4000 )
		--	d:SetAttacker( owner )
		--	d:SetDamageType( DMG_BURN )
		--	d:SetDamagePosition( pos - ang:Forward() * 10 )
--
		--	ent:TakeDamageInfo( d )
--
		--	d:SetDamage( 400 )
		--	d:SetAttacker( owner )
		--	d:SetDamageType( DMG_CLUB )
		--	d:SetDamagePosition( pos - ang:Forward() * 10 )
--
		--	ent:TakeDamageInfo( d )
		--end
	end

	self:EmitShoot()
	--self:PrimaryShootPost()
	self:PlayAnim("base_toss",1,nil,false)
	--self:GetWM():ManipulateBoneScale(42, vector_origin)
	--self:GetWM():ManipulateBoneScale(41, vector_origin)
	--self:GetWM():SetSkin(1)
	local attpos = self:GetMuzzleAtt(nil, true, true).Pos
	local attang = self:GetMuzzleAtt(nil, true, true).Ang
	self:PrimarySpread()
	ParticleEffect( "muzzleflash_m79", attpos, attang )
end

if CLIENT then
	local vector_full = Vector(1, 1, 1)
	function SWEP:ReloadStart()
	end

	function SWEP:ReloadEnd()
	end


	SWEP.FakeReloadEvents = {
	}

	function SWEP:Reload(time)
	end
end
SWEP.NoWINCHESTERFIRE = true

SWEP.CanSuicide = false

-- RELOAD ANIM AKM
SWEP.ReloadAnimLH = {
	Vector(0,0,0),
	Vector(17,2,3),
	Vector(14,0,3),
	Vector(10,1,3),
	Vector(-1,-2,-7),
	Vector(-1,-2,-7),
	Vector(-1,-1,-7),
	Vector(-1,-1,-7),
	"reloadend",
	Vector(0,0,0),
}

SWEP.ReloadAnimRH = {
	Vector(0,0,0)
}

SWEP.ReloadAnimLHAng = {
	Angle(0,0,0),
	Angle(0,0,0),
	Angle(0,0,0),
	Angle(0,0,0),
	Angle(0,0,0),
	Angle(0,0,0)
}

SWEP.ReloadAnimRHAng = {
	Angle(0,0,0),
}

SWEP.ReloadAnimWepAng = {
	Angle(0,0,0),
	Angle(0,5,25),
	Angle(0,5,25),
	Angle(5,5,25),
	Angle(3,5,25),
	Angle(0,0,0)
}

-- Inspect Assault
SWEP.LocalMuzzlePos = Vector(10,-1,5.5)
SWEP.LocalMuzzleAng = Angle(2.8,1.4,0)
SWEP.WeaponEyeAngles = Angle(0,0,0)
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