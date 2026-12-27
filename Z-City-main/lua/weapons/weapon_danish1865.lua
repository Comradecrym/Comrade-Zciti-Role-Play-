if true then return end
SWEP.Base = "weapon_m4super"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.PrintName = "Danish 1865/97 revolver"
SWEP.Author = "Kronborg Gevaerfabrik"
SWEP.Instructions = "Датский револьвер 1865/97 использовался в вооружённых силах Дании с 1897 по 1946 год как резервное личное оружие. Не выдавался пехоте на передовой, а передавался другим подразделениям, например артиллерии, которым иначе не полагалось оружие для самообороны. Перерассчитан под патрон .45 ACP."
SWEP.Category = "Оружие — пистолеты"
SWEP.Slot = 2
SWEP.SlotPos = 10
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/w_357.mdl"
SWEP.WorldModelFake = "models/weapons/khrcw2/4570.mdl"
SWEP.FakeBodyGroups = "000000"


SWEP.FakePos = Vector(-12.5, 4.2, 7.5)
SWEP.FakeAng = Angle(0, 0, 0)
SWEP.FakeAttachment = "1"

SWEP.AttachmentPos = Vector(2,0,0)
SWEP.AttachmentAng = Angle(0,0,0)

SWEP.FakeReloadSounds = {
	[0.25] = "weapons/ak74/ak74_magout.wav",
	[0.34] = "weapons/ak74/ak74_magout_rattle.wav",
	[0.85] = "weapons/ak74/ak74_magin.wav",
	[0.95] = "weapons/universal/uni_crawl_l_05.wav",

}

SWEP.FakeEmptyReloadSounds = {

	[0.25] = "weapons/ak74/ak74_magout.wav",
	[0.34] = "weapons/ak74/ak74_magout_rattle.wav",
	[0.65] = "weapons/ak74/ak74_magin.wav",
	[0.75] = "weapons/universal/uni_crawl_l_05.wav",

	[0.91] = "weapons/ak74/ak74_boltback.wav",
	[0.96] = "weapons/ak74/ak74_boltrelease.wav",
}
SWEP.MagModel = "models/weapons/upgrades/w_magazine_m1a1_30.mdl"
SWEP.FakeReloadEvents = {
}

SWEP.FakeViewBobBone = "ValveBiped.Bip01_L_Hand"
SWEP.FakeViewBobBaseBone = "ValveBiped.Bip01_L_UpperArm"
SWEP.ViewPunchDiv = 30


SWEP.FakeVPShouldUseHand = false

SWEP.WepSelectIcon2 = Material("vgui/4570")
SWEP.WepSelectIcon2box = false
SWEP.IconOverride = "vgui/4570"
SWEP.DistSound = "weapons/tfa_ins2/sks/sks_dist.wav"


SWEP.WeaponEyeAngles = Angle(-0.7,0.1,0)
SWEP.LocalMuzzlePos = Vector(20.5,1,5.8)
SWEP.LocalMuzzleAng = Angle(0.0,-0.00,0)

SWEP.CustomShell = "762x54"

SWEP.ReloadSound = "weapons/remington_870/870_shell_in_1.wav"
SWEP.CockSound = "pwb2/weapons/ithaca37stakeout/pump.wav"
SWEP.weight = 3.5
SWEP.ScrappersSlot = "Secondary"
SWEP.weaponInvCategory = 2
SWEP.ShellEject = ""
SWEP.ShellEject2 = "EjectBrass_57"
SWEP.AutomaticDraw = false
SWEP.UseCustomWorldModel = false
SWEP.Primary.ClipSize = 5
SWEP.OpenBolt = true
SWEP.podkid = 3.5
SWEP.Primary.DefaultClip = 5
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "7.62x54 mm"
SWEP.Primary.Cone = 0
SWEP.Primary.Spread = Vector(0.0, 0.0, 0.0)
SWEP.Primary.Damage = 65
SWEP.Primary.Force = 65
SWEP.Primary.Sound = {"homigrad/weapons/rifle/loud_awp.wav", 80, 90, 100}
SWEP.SupressedSound = {"toz_shotgun/toz_suppressed_fp.wav", 65, 90, 100}
SWEP.Primary.SoundEmpty = {"zcitysnd/sound/weapons/revolver/handling/revolver_empty.wav", 75, 100, 105, CHAN_WEAPON, 2}
SWEP.availableAttachments = {
	barrel = {
		[2] = {"supressor8", Vector(0,0,0), {}},
		["mount"] = Vector(-1,0.2,-0.0),
	},
	sight = {
		["mountType"] = {"picatinny"},
		["mount"] = {["picatinny"] = Vector(-13.22, 1.12, 0.0)},
	},
}

SWEP.ShockMultiplier = 2
SWEP.AnimShootMul = 4
SWEP.AnimShootHandMul = 2

--models/weapons/tfa_ins2/upgrades/att_suppressor_12ga.mdl
SWEP.Primary.Wait = 0.25
SWEP.NumBullet = 1
SWEP.AnimShootMul = 1
SWEP.AnimShootHandMul = 1
SWEP.DeploySnd = {"homigrad/weapons/draw_pistol.mp3", 55, 100, 110}
SWEP.HolsterSnd = {"homigrad/weapons/holster_pistol.mp3", 55, 100, 110}
SWEP.HoldType = "revolver"
SWEP.ZoomPos = Vector(0, 0.9855, 6.6382)
SWEP.RHandPos = Vector(0, 0, -1)
SWEP.LHandPos = Vector(7, 0, -2)
SWEP.Ergonomics = 0.9
SWEP.Penetration = 10
SWEP.WorldPos = Vector(4.2, -0.5, 1.2)
SWEP.WorldAng = Angle(0.7, -0.1, 0)
SWEP.UseCustomWorldModel = true
SWEP.attPos = Vector(0.4, -0.15, 0)
SWEP.attAng = Angle(0, 0.0, 0)
SWEP.lengthSub = 20

SWEP.holsteredBone = "ValveBiped.Bip01_R_Thigh"
SWEP.holsteredPos = Vector(-7, -3, -5)
SWEP.holsteredAng = Angle(0, 20, 30)
SWEP.shouldntDrawHolstered = true
SWEP.EjectPos = Vector(4.2,27,-3.5)
SWEP.EjectAng = Angle(-90,-90,0)
--SWEP.IsPistol = true

function SWEP:ShiftDrum(val)
	val = math.Round(val % 5)
	
	if val == 0 then val = 1 end

	local drumCopy = table.Copy(self.Drum)

	for i = 1,#self.Drum do
		local nextval = i + val
		
		local setval = nextval < 1 and #self.Drum - nextval or nextval > 5 and nextval - 5 or nextval
		
		self.Drum[i] = drumCopy[setval]
	end

	local stringythingy = ""
	for i = 1,#self.Drum do
		stringythingy = stringythingy..tostring(self.Drum[i]).." "
	end
	
	--[[if SERVER then
		net.Start("hg_senddrum")
		net.WriteInt(self:EntIndex(),32)
		net.WriteString(stringythingy)
		net.Broadcast()
	end--]]
	self:SetNWInt("drumroll",self:GetNWInt("drumroll",0) + val)
	self:SetNWString("drum",stringythingy)
end

function SWEP:Step()
	self:CoreStep()
	local owner = self:GetOwner()
	if not IsValid(owner) or not IsValid(self) then return end

end

function SWEP:PostSetupDataTables()
	self:NetworkVar("Int",0,"GlockSkin")
	if ( CLIENT ) then
		self:NetworkVarNotify( "GlockSkin", self.OnVarChanged2 )
	end
end

function SWEP:ThinkAdd()
	if CLIENT and self:GetWM() and not isbool(self:GetWM()) and isstring(self.FakeBodyGroups) then
		if self:HasAttachment("sight") then
			self:GetWM():SetBodyGroups("01000")
		else
			self:GetWM():SetBodyGroups(self.FakeBodyGroups)
		end
	end
end

function SWEP:OnVarChanged2( name, old, new )
	if !IsValid(self:GetWM()) then return end

	self:GetWM():SetSkin(new)
end

function SWEP:InitializePost()
	self.Drum = {
		[1] = 1,
		[2] = 1,
		[3] = 1,
		[4] = 1,
		[5] = 1
	}
	self:RevolverPostInit()
	local Skin = 0
	if math.random(0,100) > 95 then
		Skin = 1
	end
	self:SetGlockSkin(Skin)
end

function SWEP:RevolverPostInit()
end

if SERVER then
	concommand.Add("hg_insertbullet",function( ply, cmd, args )
		local val = tonumber(args[1])
		local wep = ply:GetActiveWeapon() 
		if not IsValid(wep) then return end
		local primaryammo = wep:GetPrimaryAmmoType()
		local primaryammocount = ply:GetAmmoCount(primaryammo)

		if not wep.Drum then return end

		wep:AttachAnim()
		if wep.Drum[val] != 0 then
			local value = -(-wep.Drum[val])
			wep.Drum[val] = 0
			wep:SendDrum()
			wep:SetClip1(wep:Clip1() - math.max(value,0))
			ply:SetAmmo(primaryammocount+math.max(value,0),primaryammo)
			ply:EmitSound("weapons/usp_match/usp_match_magout.wav")
			return
		end

		if primaryammocount > 0 then
			wep.Drum[val] = 1
			wep:SendDrum()
			wep:SetClip1(wep:Clip1() + 1)
			ply:SetAmmo(primaryammocount-1,primaryammo)
			ply:EmitSound("weapons/usp_match/usp_match_magin.wav")
			wep.Rolled = false
		end
	end)

	concommand.Add("hg_rolldrum",function(ply, cmd, args)
		local wep = ply:GetActiveWeapon()
		if IsValid(wep) and wep.Drum and (ply.DrumCD or 0) < CurTime() then
			wep:AttachAnim()
			wep:ShiftDrum(math.random(6))
			ply:EmitSound("weapons/357/357_spin1.wav")
			wep.Rolled = true
			ply.DrumCD = CurTime() + 0.5
		end
	end)
end

if SERVER then
	util.AddNetworkString("hg_senddrum")
	
	function SWEP:SendDrum()
		local stringythingy = ""
		for i = 1,#self.Drum do
			stringythingy = stringythingy..tostring(self.Drum[i]).." "
		end
		
		--[[net.Start("hg_senddrum")
		net.WriteInt(self:EntIndex(),32)
		net.WriteString(stringythingy)
		net.Broadcast()--]]
		
		self:SetNWString("drum",stringythingy)
	end
else
	net.Receive("hg_senddrum",function() 
		local self = Entity(net.ReadInt(32))
		local drumtbl = string.Split(net.ReadString()," ")

		for i = 1,#self.Drum do
			self.Drum[i] = tonumber(drumtbl[i])
		end
		self.DrumLastPredicted = CurTime() + 0.5
	end)
end

function SWEP:Unload()
	if CLIENT then return end

	if self.SendDrum then
		for i = 1,#self.Drum do
			self.Drum[i] = 0
		end
		self:SendDrum()
	end
end

function SWEP:GetDrum()
	local drumtbl = string.Split(self:GetNWString("drum","1 1 1 1 1 1")," ")
	
	if (self.DrumLastPredicted or 0) < CurTime() then
		for i = 1,#self.Drum do
			self.Drum[i] = tonumber(drumtbl[i])
		end
	end
	
	return self.Drum
end

SWEP.vecSuicidePist = Vector(8,-15,7)
SWEP.vecSuicidePist2 = Vector(8,-15,11)

function SWEP:SetDrum(drum)
	self.Drum = drum
	self.DrumLastPredicted = CurTime() + 1
end

local phrases = {
	"Didn't fire...",
	"Lucky me...",
	"I thought that was it...",
	"Still not dead...",
	"I knew it wasn't there! I really did!..",
	"FUCK- Thought it would fire...",
	"HELL YEAH!",
	"Luck is on my side!",
}

function SWEP:Shoot(override)
	--self:GetWeaponEntity():ResetSequenceInfo()
	--self:GetWeaponEntity():SetSequence(1)
	if not self:CanPrimaryAttack() then return false end
	if self:KeyDown(IN_USE) and !IsValid(self:GetOwner().FakeRagdoll) then return false end
	if not self:CanUse() then return false end
	if CLIENT and self:GetOwner() != LocalPlayer() and not override then return false end
	local primary = self.Primary

	if primary.Next > CurTime() then return false end
	if (primary.NextFire or 0) > CurTime() then return false end

		if !self.drawBullet or (self:Clip1() == 0 and !override) then
		self.LastPrimaryDryFire = CurTime()
		self:PrimaryShootEmpty()
		primary.Automatic = false

		return false
	end

	self.Drum = SERVER and self.Drum or CLIENT and self:GetDrum()
	
	if self.Drum[1] != 1 then
		self.LastPrimaryDryFire = CurTime()
		self:PrimaryShootEmpty()
		primary.Automatic = false
		self.drawBullet = false
		self.shooanim = 1
		self:PlayAnim("idle_empty",1,nil,false)

		local ply = self:GetOwner()
		if SERVER and IsValid(ply) and ply:IsPlayer() and ply.organism and self.Rolled and self:Clip1() > 0 and ply.suiciding then
			ply.organism.adrenalineAdd = ply.organism.adrenalineAdd + self:Clip1()
			ply.organism.fearadd = ply.organism.fearadd + 0.5
			ply:Notify(phrases[math.random(#phrases)], 1, "suicide", nil, nil, Color(122, 0, 0))
			hg.achievements.AddPlayerAchievement(ply, "deadlygambling", 1)
		end

		return false
	end

	self.Drum[1] = -1
	--self:ShiftDrum(1)
	
	primary.Next = CurTime() + primary.Wait
	self:SetLastShootTime(CurTime())
	primary.Automatic = weapons.Get(self:GetClass()).Primary.Automatic
	self:PrimaryShoot()
	self:PrimaryShootPost()
	self:PlayAnim("idle_empty",1,nil,false)
end

function SWEP:InsertAmmo(need)
	local owner = self:GetOwner()
	local primaryAmmo = self:GetPrimaryAmmoType()
	if !owner.GetAmmoCount then self:SetClip1(self:GetMaxClip1()) return end
	
	if SERVER then
		owner:GiveAmmo(self:Clip1(), primaryAmmo, true)
		self:SetClip1(0)
	end
	local primaryAmmoCount = owner:GetAmmoCount(primaryAmmo)
	need = self:GetMaxClip1()
	need = math.min(primaryAmmoCount, need)
	need = math.min(need, self:GetMaxClip1())
	self:SetClip1(need)

	for i = 1, 5 do
		self.Drum[i] = 0
	end

	for i = 1, math.min(need,5) do
		self.Drum[i] = 1
	end
	
	if SERVER then
		self:SendDrum()
	end

	owner:SetAmmo(primaryAmmoCount - need, primaryAmmo)
end



SWEP.AnimList = {
	["idle"] = "idle",
	["reload"] = "reload1",
	["reload_empty"] = "reload1",
	["finish_empty"] = "reloadend",
	["finish"] = "reloadend",
	["insert"] = "reloadinsert",
	["start"] = "reloadstart",
	["cycle"] = "fire",
}
SWEP.NoIdleLoop = true
--local animsounddd = self.Drum[1] != 1 and "weapons/tfa_ins2/winchester_1894/winchester_round_insert_"..math.random(1,3)..".wav" or ""
function SWEP:RevolverPostInit()
end
--local vector_full = Vector(1, 1, 1)
--[[SWEP.AnimsEvents = {
	["reloadinsert"] = {
		[0.0] = function(self, mdl)
			--mdl:ManipulateBoneScale(mdl:LookupBone("polymsh_detached6"), Vector(1, 1, 1))
			--
			hg.WMSetBoneScale(self, 43, vector_origin)
		end,
		[0.35] = function(self, mdl)
			self:EmitSound(animsounddd)
			--mdl:ManipulateBoneScale(mdl:LookupBone("polymsh_detached6"), Vector(1, 1, 1))
			--
			--self:GetWM():ManipulateBoneScale(47, vector_full)
			hg.WMSetBoneScale(self, 43, vector_full)
		end,
		[0.8] = function(self, mdl)
			--self:GetWM():ManipulateBoneScale(47, vector_origin)
		end,
	},
	["reloadstart"] = {
		[0.0] = function(self, mdl)
			self:EmitSound("weapons/arccw_ur/sw329/cyl_latch.ogg")
		end,
		[0.45] = function(self, mdl)
			self:EmitSound("weapons/arccw_ur/sw586/extractor2.ogg")
		end,
	},
	["reloadend"] = {
		[0.2] = function(self, mdl)
			self:EmitSound("weapons/arccw_ur/sw586/extractor1.ogg")
		end,
		[0.4] = function(self, mdl)
			self:EmitSound("weapons/flaregun/flaregun_cockhammer.wav",75)
		end,
	},
	["fire"] = {
		[0.1] = function(self)
			self:EmitSound("weapons/flaregun/flaregun_cockhammer.wav",75)
			--
			--self:GetWM():ManipulateBoneScale(47, vector_full)
		end,
			--
			--self:GetWM():ManipulateBoneScale(47, vector_full)
	}
}--]]

SWEP.stupidgun = false

--[[SWEP.BMerge = nil
function SWEP:SetupBoneMerge(mdl)
	if not mdl then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local vm = self:GetWeaponEntity()
	if not IsValid(vm) then return end

	if not IsValid(self.BMerge) then
		self.BMerge = ClientsideModel(mdl, RENDERGROUP_VIEWMODEL)
		if IsValid(self.BMerge) then
			self.BMerge:SetPos(vm:GetPos())
			self.BMerge:SetAngles(vm:GetAngles())
			self.BMerge:AddEffects(EF_BONEMERGE)
			self.BMerge:SetNoDraw(true)
			self.BMerge:SetParent(vm)
			self.BMerge:SetupBones()
			self.BMerge:DrawModel()
		end
	end
end

function SWEP:DrawPost() --!! оно на груди не видно а еще целится невозможно
	local owner = self:GetOwner()
	if IsValid(owner) and owner.GetActiveWeapon and IsValid(owner:GetActiveWeapon()) then
		if owner:GetActiveWeapon() ~= nil and owner:GetActiveWeapon() ~= NULL and owner:GetActiveWeapon() ~= self then return end
	end
	if not IsValid(self.BMerge) then
		self:SetupBoneMerge("models/weapons/upgrades/a_standard_m590.mdl")
	else
		self.BMerge:SetupBones()
		self.BMerge:DrawModel()
	end
end]]

function SWEP:ModelCreated(model)
	model:SetSkin(self:GetGlockSkin())
	--mdl:ManipulateBoneScale(mdl:LookupBone("polymsh_detached6"), vector_origin)
end

function SWEP:AnimationPost()
	local animpos = math.Clamp(self:GetAnimPos_Draw(CurTime()),0,1)
	local sin = 1 - animpos
	if sin >= 0.5 then
		sin = 1 - sin
	else
		sin = sin * 1
	end
	sin = sin * 2
	--sin = math.ease.InOutExpo(sin)
	sin = math.ease.InOutSine(sin)

	if sin > 0 then
		self.LHPos[1] = 18 - sin * 6
		self.RHPos[1] = 1 - sin * 4
		self.inanim = true
	else
		self.inanim = nil
	end

	local wep = self:GetWeaponEntity()
	if CLIENT and IsValid(wep) then
		--wep:ManipulateBonePosition(4,Vector(0,0,sin * -3),false)
	end
end

function SWEP:GetAnimPos_Insert(time)
	return 0
end

function SWEP:GetAnimPos_Draw(time)
	return 0
end

local function cock(self,time)
	
	if SERVER then
		self:Draw(false)
	end

	if self:Clip1() == 0 then
		self.drawBullet = nil
	end

	if CLIENT and LocalPlayer() == self:GetOwner() then return end

	net.Start("hgwep draw")
		net.WriteEntity(self)
		net.WriteBool(self.drawBullet)
		net.WriteFloat(CurTime())
	net.Broadcast()
	
	self.Primary.Next = CurTime() + self.AnimDraw + self.Primary.Wait
	if CLIENT then self:PlaySnd(self.CockSound or "weapons/shotgun/shotgun_cock.wav",true,CHAN_AUTO) end

	local ply = self:GetOwner()

	self.reloadCoolDown = CurTime() + time
end


SWEP.GunCamPos = Vector(6,-12,-5)
SWEP.GunCamAng = Angle(190,-5,-95)

--SWEP.MagIndex = 55
local vector_full = Vector(1,1,1)
SWEP.AnimsEvents = {
	["reloadinsert"] = {
		[0.0] = function(self, mdl)
			--mdl:ManipulateBoneScale(mdl:LookupBone("polymsh_detached6"), Vector(1, 1, 1))
			--
			hg.WMSetBoneScale(self, 43, vector_origin)
		end,
		[0.35] = function(self, mdl)
			self:EmitSound("weapons/tfa_ins2/winchester_1894/winchester_round_insert_"..math.random(1,3)..".wav")
			--mdl:ManipulateBoneScale(mdl:LookupBone("polymsh_detached6"), Vector(1, 1, 1))
			--
			--self:GetWM():ManipulateBoneScale(47, vector_full)
			hg.WMSetBoneScale(self, 43, vector_full)
		end,
		[0.8] = function(self, mdl)
			--self:GetWM():ManipulateBoneScale(47, vector_origin)
		end,
	},
	["reloadstart"] = {
		[0.0] = function(self, mdl)
			self:EmitSound("weapons/arccw_ur/sw329/cyl_latch.ogg")
		end,
		[0.45] = function(self, mdl)
			self:EmitSound("weapons/arccw_ur/sw586/extractor2.ogg")
		end,
	},
	["reloadend"] = {
		[0.2] = function(self, mdl)
			self:EmitSound("weapons/arccw_ur/sw586/extractor1.ogg")
		end,
		[0.4] = function(self, mdl)
			self:EmitSound("weapons/flaregun/flaregun_cockhammer.wav",75)
		end,
	},
	["fire"] = {
		[0.1] = function(self)
			self:EmitSound("weapons/flaregun/flaregun_cockhammer.wav",75)
			--
			--self:GetWM():ManipulateBoneScale(47, vector_full)
		end,
			--
			--self:GetWM():ManipulateBoneScale(47, vector_full)
	}
}

local function reloadFunc(self)
	if self.Drum[1] != 1 then
	self:EmitSound("weapons/arccw_ur/sw586/bullet-remove-0"..math.random(1,3)..".ogg")
	else
	self:EmitSound("weapons/arccw_ur/sw586/cylinder_rotate_large.ogg")
	end
	local vector_full = Vector(1, 1, 1)
	if not SERVER then return end

	self:SetNetVar("shootgunReload",CurTime() + (self.Drum[1] == 1 and 1.5 or 1.5))

	if self.MagIndex then
		hg.WMSetBoneScale(self, self.MagIndex, vector_full)
	end

local cycl = {"1.4","0.78"}

	self:PlayAnim(self.AnimList["insert"] or "sgreload_insert",self.Drum[1] == 1 and table.Add(cycl) or 1.4 , false, function(ply) 
		if self.Drum[1] != 1 then
		self:SetClip1(self:Clip1() + 1)
		self.Drum[1] = 1
		self:ShiftDrum(1)
		self:SendDrum()
		else
		self:ShiftDrum(1)
		self:SendDrum()
	end

		if self.MagIndex then
			hg.WMSetBoneScale(self, self.MagIndex, vector_origin)
		end
		
		local key = hg.KeyDown(self:GetOwner(), IN_RELOAD)
		--print("reload",key)
		
		if key and self:CanReload() then
			reloadFunc(self)
			return
		end

		if !self.drawBullet then
			cock(self,1)
			self:PlayAnim(self.AnimList["finish_empty"] or "sgreload_finish_empty", 1.5, false, function(self) self:SetNetVar("shootgunReload", 0) end, false, true) 
		else
			self:PlayAnim(self.AnimList["finish"] or "sgreload_finish", 1.5, false, function(self) self:SetNetVar("shootgunReload", 0) end, false, true) 
		end
	end, false, true)
end

SWEP.FakeEjectBrassATT = "polymsh1"

function SWEP:CycleAction()
	local cyclekok = {"1","0.2"}
	cock(self,1)
	self:SetNetVar("shootgunReload",CurTime() + 0.9)
	self:PlayAnim(self.AnimList["cycle"] or "cycle", table.Add(cyclekok), false, nil, false, true)
	self:ShiftDrum(1)
end

function SWEP:Reload(time)
	--print(self:GetNetVar("shootgunReload",0))
	if self.AnimStart_Draw > CurTime() - 0.5 then return end
	if not self:CanUse() then return end
	if self.reloadCoolDown > CurTime() then return end
	if self.Primary.Next > CurTime() then return end
	if self:GetNetVar("shootgunReload", 0) > CurTime() then return end
	local ply = self:GetOwner()
	if ply.organism and (ply.organism.larmamputated or ply.organism.rarmamputated) then return end


	if not self:CanReload() then return end

	if SERVER then
		self:SetNetVar("shootgunReload", CurTime() + 1.2)

		self:PlayAnim(self.AnimList["start"] or "sgreload_start",1.1,false,function() 
			reloadFunc(self)
		end,
		false, true)
	end
end

function SWEP:CanPrimaryAttack()
	return not (self:GetNetVar("shootgunReload",0) > CurTime())
end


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
