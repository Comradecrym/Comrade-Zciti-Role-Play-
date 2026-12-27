SWEP.Base = "homigrad_base"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.PrintName = "PTRS-41"
SWEP.Author = "Izhmash"
SWEP.Instructions = "PTRS-41 — полуавтоматическое противотанковое ружьё образца 1941 года калибра 14.5×114 мм."
SWEP.Category = "Оружие — снайперские винтовки"
SWEP.Slot = 2
SWEP.SlotPos = 10
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/w_snip_awp.mdl"
SWEP.WorldModelFake = "models/weapons/comradebear/ww2/c_ptrs41.mdl"
SWEP.FakeScale = 1

SWEP.FakeAttachment = "muzzle"
SWEP.AttachmentPos = Vector(0,0,0)
SWEP.AttachmentAng = Angle(0,0,0)
SWEP.FakeBodyGroups = "000000000"
SWEP.BarrelLength = 40
SWEP.SUPBarrelLenght = 47
SWEP.OpenBolt = true
SWEP.CantFireFromCollision = false // 2 спусковых крючка все дела

SWEP.FakeViewBobBone = "ValveBiped.Bip01_L_Hand"
SWEP.FakeViewBobBaseBone = "ValveBiped.Bip01_L_UpperArm"
SWEP.ViewPunchDiv = 30

function SWEP:UpdateMagazineBodygroup(overideClip)
	if CLIENT and IsValid(self:GetWM()) then
		local clipSize = self.Primary.ClipSize
		local currentAmmo = overideClip or self:Clip1()

		local remainingAmmo = clipSize - currentAmmo
		local bodygroup = math.SnapTo( remainingAmmo / 1, 1 )

		self:GetWM():SetBodygroup(1, bodygroup)
	end
end


SWEP.FakeVPShouldUseHand = false

SWEP.WepSelectIcon2 = Material("vgui/inventory/newernewer/ptrs-41.png")
SWEP.WepSelectIcon2box = false
SWEP.IconOverride = "vgui/inventory/newernewer/ptrs-41.png"

SWEP.LocalMuzzlePos = Vector(59, 1, 4.7)
SWEP.LocalMuzzleAng = Angle(.0,-0.05,0)
SWEP.WeaponEyeAngles = Angle(-0.7,0.1,0)

SWEP.CustomShell = "762x54"
SWEP.CanSuicide = false

SWEP.ReloadSound = "weapons/tfa_ins2/k98/m40a1_boltlatch.wav"
SWEP.CockSound = "weapons/tfa_ins2/k98/m40a1_boltlatch.wav"
SWEP.DistSound = "mosin/mosin_dist.wav"
SWEP.weight = 5
SWEP.ScrappersSlot = "Primary"
SWEP.weaponInvCategory = 1
SWEP.ShellEject = "RifleShellEject"
SWEP.AutomaticDraw = true
SWEP.UseCustomWorldModel = false
SWEP.Primary.ClipSize = 5
SWEP.Primary.DefaultClip = 5
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "14.5x114mm B32"
SWEP.Primary.Cone = 0
SWEP.Primary.Spread = 0
SWEP.Primary.Damage = 320
SWEP.Primary.Force = 320
SWEP.Primary.Sound = {"weapons/easternfront/ptrd41/ptrd41_fp.wav", 80, 90, 100}
SWEP.SupressedSound = {"mosin/mosin_suppressed_fp.wav", 80, 90, 100}
SWEP.availableAttachments = {
		sight = {
		["mountType"] = "kar98mount", --very shitty
		["mount"] = Vector(-57, 2.5, 0.3),
	},
}

SWEP.Primary.Wait = 0.4
SWEP.ReloadTime = 9.5
SWEP.NumBullet = 1
SWEP.AnimShootMul = 1
SWEP.AnimShootHandMul = 1
SWEP.DeploySnd = {"homigrad/weapons/draw_hmg.mp3", 55, 100, 110}
SWEP.HolsterSnd = {"homigrad/weapons/hmg_holster.mp3", 55, 100, 110}
SWEP.HoldType = "rpg"
SWEP.RHandPos = Vector(0, 0, -1)
SWEP.LHandPos = Vector(7, 0, -2)
SWEP.SprayRand = {Angle(0.02, -0.02, 0), Angle(-0.02, 0.02, 0)}
SWEP.Ergonomics = 0.8
SWEP.Penetration = 7
SWEP.WorldPos = Vector(0.2, -0.5, 0)
SWEP.WorldAng = Angle(0.7, -0.1, 0)
SWEP.UseCustomWorldModel = true
SWEP.attPos = Vector(0.4, -0.15, 0)
SWEP.attAng = Angle(0, 0.2, -90)
SWEP.lengthSub = 20

SWEP.holsteredBone = "ValveBiped.Bip01_Spine2"
SWEP.holsteredPos = Vector(-2, 8, 3.5)
SWEP.holsteredAng = Angle(215, 0, 180)
SWEP.PPSMuzzleEffect = "pcf_jack_mf_mshotgun" -- shared in sh_effects.lua

-- bipod
SWEP.RestPosition = Vector(9, 2, 5)
SWEP.BipodOffset = Vector(0, -6, -5)

SWEP.ReloadNoPitch = true

local math = math
local math_random = math.random
local vecfull = Vector(1,1,1)


SWEP.AnimsEvents = {
	["deployed_reload"] = {
		[0] = function(self)
			self:UpdateMagazineBodygroup()
		end,
		[0.05] = function(self)
			self:EmitSound("comradebear/wpn/rus/ptrs41/handling/clip_cover_release.wav", 55, math_random(95, 105))
		end,
		[0.15] = function(self)
			self:EmitSound("comradebear/wpn/rus/ptrs41/handling/clip_cover_open.wav", 55, math_random(95, 105))
		end,
		[0.3] = function(self)
			self:EmitSound("comradebear/wpn/rus/ptrs41/handling/clip_out.wav", 55, math_random(95, 105))
		end,
		[0.4] = function(self)
			self:EmitSound("weapons/universal/uni_crawl_l_02.wav", 55, math_random(95, 105))
			self:UpdateMagazineBodygroup( math.min(self:GetOwner():GetAmmoCount(self:GetPrimaryAmmoType()) + self:Clip1(),5) )
		end,
		[0.5] = function(self)
			self:EmitSound("comradebear/wpn/rus/ptrs41/handling/clip_insert.wav", 55, math_random(95, 105))
		end,
		[0.67] = function(self)
			self:EmitSound("comradebear/wpn/rus/ptrs41/handling/clip_cover_close.wav", 55, math_random(95, 105))
		end,
		[0.75] = function(self)
			self:EmitSound("comradebear/wpn/rus/ptrs41/handling/clip_cover_tap.wav", 55, math_random(95, 105))
		end,
		[0.85] = function(self)
			self:EmitSound("weapons/universal/uni_crawl_l_01.wav", 45, math_random(95, 105))
		end,
	},
	["deployed_reload_empty"] = {
		[0] = function(self)
			self:UpdateMagazineBodygroup()
		end,
		[0.05] = function(self)
			self:EmitSound("comradebear/wpn/rus/ptrs41/handling/clip_cover_release.wav", 55, math_random(95, 105))
		end,
		[0.15] = function(self)
			self:EmitSound("comradebear/wpn/rus/ptrs41/handling/clip_cover_open.wav", 55, math_random(95, 105))
		end,
		[0.25] = function(self)
			self:EmitSound("comradebear/wpn/rus/ptrs41/handling/clip_out.wav", 55, math_random(95, 105))
		end,
		[0.32] = function(self)
			self:EmitSound("weapons/universal/uni_crawl_l_03.wav", 55, math_random(95, 105))
			self:UpdateMagazineBodygroup( math.min(self:GetOwner():GetAmmoCount(self:GetPrimaryAmmoType()) + self:Clip1(),5) )
		end,
		[0.45] = function(self)
			self:EmitSound("comradebear/wpn/rus/ptrs41/handling/clip_insert.wav", 55, math_random(95, 105))
		end,
		[0.6] = function(self)
			self:EmitSound("comradebear/wpn/rus/ptrs41/handling/clip_cover_close.wav", 55, math_random(95, 105))
		end,
		[0.65] = function(self)
			self:EmitSound("comradebear/wpn/rus/ptrs41/handling/clip_cover_tap.wav", 55, math_random(95, 105))
		end,
		[0.85] = function(self)
			self:EmitSound("comradebear/wpn/rus/ptrs41/handling/bolt_pull.wav", 55, math_random(95, 105))
		end,
		[0.88] = function(self)
			self:EmitSound("comradebear/wpn/rus/ptrs41/handling/bolt_close.wav", 55, math_random(95, 105))
		end,
		[0.95] = function(self)
			self:EmitSound("weapons/universal/uni_crawl_l_04.wav", 45, math_random(95, 105))
		end,
	}
}

--// Custom reload pos
local idlePos, idleAng = Vector(-2.5, 11, 12), Angle(18.5, -57, 1)
local reloadPos, reloadAng = Vector(-2, 5, 11), Angle(60, 0, 0)
local restVec = Vector(-14, 5, 8)
local bipodZoomPos, zoomPos = Vector(0, 1.0218, 4.2354), Vector(0, 2.0, 6.5)

SWEP.FakePos = idlePos
SWEP.FakeAng = idleAng
SWEP.ZoomPos = zoomPos
SWEP.AnimList = {
	["idle"] = "base_idle",
	["reload"] = "deployed_reload",
	["reload_empty"] = "deployed_reload_empty",
}

function SWEP:ThinkAdd()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local ft = FrameTime()

	if CLIENT and self:IsResting() then
		local wm = self:GetWM()
		local bone = wm:LookupBone("bipod_swiv")
		local posa, anga = self:GetBipodPosAng()
		wm:ManipulateBoneAngles(bone, Angle(0, anga[2] - owner:EyeAngles()[2], -owner:EyeAngles()[3]))
	end

	if self:IsResting() and self.FakePos ~= restVec and not self.reload then
		self.ZoomPos = bipodZoomPos
		self.AnimList = {
			["idle"] = "deployed_idle",
			["reload"] = "deployed_reload",
			["reload_empty"] = "deployed_reload_empty",
		}

		self.FakePos = LerpVector(ft * 2, self.FakePos, restVec)
		self.FakeAng = LerpAngle(ft * 4, self.FakeAng, angle_zero)
	elseif not self:IsResting() and self.AnimList["idle"] ~= "base_idle" and not self.reload then
		self.ZoomPos = zoomPos
		self.AnimList = {
			["idle"] = "base_idle",
			["reload"] = "deployed_reload",
			["reload_empty"] = "deployed_reload_empty",
		}

		self:PlayAnim("idle", 0.1, false)
	end

	local israg = hg.GetCurrentCharacter(owner):IsRagdoll()

	if self.reload and self.FakePos ~= reloadPos and self.FakeAng ~= reloadAng then
		if not israg then
			self.FakePos = LerpVector(ft * 2, self.FakePos, reloadPos)
		end
		self.FakeAng = LerpAngle(ft * 4, self.FakeAng, israg and angle_zero or reloadAng)
	elseif (not self.reload and (self.FakePos ~= idlePos and self.FakeAng ~= idleAng or self.FakeAng == angle_zero) or not self.reload and israg) and not self:IsResting() then
		self.FakePos = LerpVector(ft * 2, self.FakePos, idlePos)
		self.FakeAng = LerpAngle(ft * 2, self.FakeAng, idleAng)
	end
end

hook.Add("HG_MovementCalc_2", "HG_PTRSReloading_Slow", function(mul, ply, cmd, mv)
	local wep = IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon()
	if wep and wep ~= NULL and wep:GetClass() == "weapon_ptrs" and wep.reload then
		cmd:RemoveKey(IN_MOVELEFT)
		cmd:RemoveKey(IN_MOVERIGHT)
		cmd:RemoveKey(IN_JUMP)
		if mv then
			mv:RemoveKey(IN_MOVELEFT)
			mv:RemoveKey(IN_MOVERIGHT)
			mv:RemoveKey(IN_JUMP)
		end

		mul[1] = 0.5

		if cmd:KeyDown(IN_DUCK) or ply:Crouching() then
			cmd:AddKey(IN_DUCK)
			if mv then
				mv:AddKey(IN_DUCK)
			end
		else
			cmd:RemoveKey(IN_DUCK)
			if mv then
				mv:RemoveKey(IN_DUCK)
			end
		end
	end
end)

if CLIENT then
	hook.Add("hg_AdjustMouseSensitivity", "HG_PTRSReloading_Sens", function(ply)
		local wep = IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon()
		if wep and wep ~= NULL and wep:GetClass() == "weapon_ptrs" and wep.reload then
			return 0.1
		end
	end)
end

--// Falling on shoot
function SWEP:PrimaryShootPost()
	if CLIENT then return end
	if self:IsResting() then return end

	local owner = self:GetOwner()
	local char = hg.GetCurrentCharacter(owner)
	if not char:IsRagdoll() then
		hg.AddForceRag(owner, 2, owner:EyeAngles():Forward() * -10000, 0.5)
		hg.AddForceRag(owner, 0, owner:EyeAngles():Forward() * -10000, 0.5)

		hg.LightStunPlayer(owner,1)
	end
	
	char:GetPhysicsObjectNum(0):SetVelocity(char:GetVelocity() + owner:EyeAngles():Forward() * -2000)
end

function SWEP:DrawPost()
	local wep = self:GetWeaponEntity()
	if CLIENT and IsValid(wep) then
		self.shooanim = LerpFT(0.4,self.shooanim or 0,((self:Clip1() > 0 or self.reload) and 0) or 1.8)
		wep:ManipulateBonePosition(43,Vector(-3.7*self.shooanim ,0 ,0),false)
		local mul = self:Clip1() > 0 and 1 or 0
		--wep:ManipulateBoneScale(12,Vector(mul,mul,mul),false)
	end
end

function SWEP:PrimaryShoot()
	self.BaseClass.PrimaryShoot(self)

	if CLIENT then
		self:UpdateMagazineBodygroup()
	end
end

function SWEP:Initialize()
	self.BaseClass.Initialize(self)

	if CLIENT then
		timer.Simple(0.1, function()
			if IsValid(self) then
				self:UpdateMagazineBodygroup()
			end
		end)
	end
end

function SWEP:OnReloaded()
	self.BaseClass.OnReloaded(self)

	if CLIENT then
		timer.Simple(0.1, function()
			if IsValid(self) then
				self:UpdateMagazineBodygroup()
			end
		end)
	end
end

function SWEP:SetClip1(amount)
	self.BaseClass.SetClip1(self, amount)

	if CLIENT then
		self:UpdateMagazineBodygroup()
	end
end

SWEP.stupidgun = false

SWEP.GunCamPos = Vector(6,-12,-5)
SWEP.GunCamAng = Angle(190,-5,-95)

local vector_full = Vector(1,1,1)
SWEP.FakeEjectBrassATT = "shell"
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