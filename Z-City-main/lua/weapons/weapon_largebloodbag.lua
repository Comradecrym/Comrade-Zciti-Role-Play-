if SERVER then AddCSLuaFile() end

-- 客户端语言ConVar
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Большой пакет крови"
SWEP.Instructions = "Большой пластиковый пакет с инструментами для определения группы крови и переливания. Помогает при критической кровопотере."
SWEP.Category = "IEM: медицина — аптечки"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.HoldType = "slam"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/zcity/other/largebloodbag.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("zcity/hud/wepicons/bloodbag.png")
	SWEP.IconOverride = "zcity/hud/wepicons/bloodbag.png"
	SWEP.BounceWeaponIcon = false
end
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(4, -5, 0)
SWEP.offsetAng = Angle(-30, 20, 180)
SWEP.modeNames = {
	[1] = "blood"
}

SWEP.ofsV = Vector(-1,3,11)
SWEP.ofsA = Angle(-0,-90,90)

-- ==================== 多语言系统 ====================
SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "大型血袋",
		INSTRUCTIONS = "一个装有抽血和输血工具的大型血袋。可用于处理严重失血。",
		MODE_TAKE_BLOOD = "抽血",
		MODE_GIVE_BLOOD = "输血",
		BLOOD_TYPE = "血型",
		RECIPIENT = "受血者",
		BLOOD_EMPTY = "已空",
	},
	["en"] = {
		PRINT_NAME = "Большой пакет крови",
		INSTRUCTIONS = "Большой пластиковый пакет с инструментами для определения группы крови и переливания. Помогает при критической кровопотере.",
		MODE_TAKE_BLOOD = "Большой пакет крови",
		MODE_GIVE_BLOOD = "Большой пакет крови",
		BLOOD_TYPE = "Blood Type",
		RECIPIENT = "Recipient",
		BLOOD_EMPTY = "Empty",
	}
}

function SWEP:GetLang(ply)
	local lang = "en"
	if CLIENT then
		lang = GetConVarString("hg_iem_language") or "en"
	elseif IsValid(ply) then
		lang = ply:GetInfo("hg_iem_language") or "en"
	end
	if lang == "zh" or lang == "cn" or lang == "chinese" or lang == "中文" then return "cn" end
	return "en"
end

function SWEP:Tr(ply, key, ...)
	local lang = self:GetLang(ply)
	local dict = self.Languages[lang] or self.Languages["en"]
	local str = dict[key] or key
	if ... then str = string.format(str, ...) end
	return str
end

function SWEP:UpdateLang(ply)
	if not IsValid(ply) then return end
	local lang = self:GetLang(ply)
	if self.CurrentLang == lang then return end
	self.CurrentLang = lang
	local L = function(key, ...) return self:Tr(ply, key, ...) end
	self.PrintName = L("PRINT_NAME")
	self.Instructions = L("INSTRUCTIONS")
	-- 模式切换名称
	self.modeNames2 = {
		[1] = L("MODE_TAKE_BLOOD"),
		[2] = L("MODE_GIVE_BLOOD"),
	}
end

-- ========== 重要：定义网络变量 HasBlood ==========
function SWEP:SetupDataTablesAdd()
	self:NetworkVar( "Bool", 0, "HasBlood" )
end

function SWEP:InitializeAdd()
	self:SetHold(self.HoldType)
	self.ModelScale = 1.25
	self.modeValues = { [1] = 0 }
	self.CurrentLang = ""
	local owner = self:GetOwner()
	if IsValid(owner) then self:UpdateLang(owner) end
	if SERVER then
		if math.random(2) == 1 then
			self.modeValues[1] = 2
			self.bloodtype = "o-"
		end
	end
end

SWEP.modeValuesdef = {
	[1] = {2,true},
}

SWEP.showstats = true

SWEP.modeNames2 = {
	[1] = "take blood",
	[2] = "give blood"
}

function SWEP:GetInfo()
	if not IsValid(self) then
		local modevalues = {}
		for i,val in ipairs(self.modeValuesdef) do
			modevalues[i] = istable(val) and val[1] or val
		end
		return modevalues
	end
	local tblcopy = table.Copy(self.modeValues)
	tblcopy.bloodtype = self.bloodtype or "o-"
	return tblcopy
end

function SWEP:SetInfo(info)
	self:SetNetVar("modeValues",info)
	self.modeValues = info
	self.bloodtype = ""..(self.modeValues.bloodtype or "o-")
	self.modeValues.bloodtype = nil
end

function SWEP:Deploy()
	local result = true
	if self.BaseClass and self.BaseClass.Deploy then result = self.BaseClass.Deploy(self) end
	local owner = self:GetOwner()
	if IsValid(owner) then self:UpdateLang(owner) end
	return result
end

function SWEP:OwnerChanged()
	local owner = self:GetOwner()
	if IsValid(owner) and owner:IsNPC() then
		self:SpawnGarbage()
		self:NPCHeal(owner, 0.3, "zcity/healing/bloodbag_spear_0.wav")
	end
end

local math = math
local hg_healanims = ConVarExists("hg_healanims") and GetConVar("hg_healanims") or CreateConVar("hg_healanims", 0, FCVAR_REPLICATED + FCVAR_ARCHIVE, "Переключить анимации лечения/еды", 0, 1)

if SERVER then
	function SWEP:SecondaryAttack()
		if not self:GetOwner():KeyPressed(IN_ATTACK2) then return end
		local ent = hg.eyeTrace(self:GetOwner()).Entity
		if ent:IsPlayer() or ent:IsRagdoll() then
			self.sndcd = CurTime() + 1
			self:GetOwner():EmitSound("zcity/healing/bloodbag_spear_0.wav")
			self:SetNextSecondaryFire(CurTime() + 1)
		end
	end

	function SWEP:PrimaryAttack()
		local owner = self:GetOwner()
		if hg_healanims:GetBool() then
			self:SetHolding(math.min(self:GetHolding() + 50, 100))
			if self:GetHolding() < 100 then return end
		end
		if not self:GetOwner():KeyPressed(IN_ATTACK) then return end
		self.sndcd = CurTime() + 1
		self:GetOwner():EmitSound("zcity/healing/bloodbag_spear_0.wav")
		self:SetNextPrimaryFire(CurTime() + 1)
	end

	function SWEP:Reload()
		if self:GetOwner():KeyPressed(IN_RELOAD) then
			local mode = self:GetNetVar("mode",2)
			self:SetNetVar("mode",((mode + 1) > 2) and 1 or (mode + 1))
		end
	end

	SWEP.sndcd = 0

	function SWEP:Think()
		self:SetHold(self.HoldType)
		self.net_cooldown = self.net_cooldown or CurTime()
		local owner = self:GetOwner()

		if IsValid(owner) and (self.NextLangCheck or 0) < CurTime() then
			self.NextLangCheck = CurTime() + 0.5
			self:UpdateLang(owner)
		end

		if not owner:KeyDown(IN_ATTACK) and hg_healanims:GetBool() then
			self:SetHolding(math.max(self:GetHolding() - 12, 0))
		end
		
		if self:GetNetVar("mode",2) == 2 then
			if self.modeValues[1] != 2 then
				if owner:KeyDown(IN_ATTACK) or owner:KeyDown(IN_ATTACK2) then
					local ent = owner:KeyDown(IN_ATTACK) and owner or hg.eyeTrace(self:GetOwner()).Entity
					if not ent.organism then return end
					local ent = hg.GetCurrentCharacter(ent)
					if ent:GetVelocity():LengthSqr() < 25 and ent.organism.blood > 2000 and (not self.bloodtype or ent.organism.bloodtype == self.bloodtype) then
						local old = -(-self.modeValues[1])
						self.modeValues[1] = math.min(self.modeValues[1] + FrameTime() * (math.max(ent.organism.pulse / 70,0.3)) * 0.25,2)
						self.bloodtype = ent.organism.bloodtype
						if ent.organism.blood >= 5200 then return end
						if ent.organism.furryinfected then
							self.furryinfected = true
						end
						if self.poisoned2 then
							ent.organism.poison4 = CurTime()
							self.poisoned2 = nil
						end
						ent.organism.blood = math.max(ent.organism.blood - (self.modeValues[1] - old) * 500,0)
						if self.sndcd < CurTime() and old ~= self.modeValues[1] then
							owner:EmitSound("zcity/healing/bloodbag_loop_".. math.random(8) ..".wav")
							self.sndcd = CurTime() + 0.7
						end
					end
				end
			end
		else
			if self.modeValues[1] > 0 then
				if owner:KeyDown(IN_ATTACK) or owner:KeyDown(IN_ATTACK2) then
					local ent = owner:KeyDown(IN_ATTACK) and owner or hg.eyeTrace(self:GetOwner()).Entity
					if not ent.organism then return end
					local ent = hg.GetCurrentCharacter(ent)
					if ent:GetVelocity():LengthSqr() < 1000 then
						local old = -(-ent.organism.blood)
						local good_type = hg.organism.bloodtypes[self.bloodtype or "o-"][ent.organism.bloodtype or "o-"]
						if self.poisoned2 then
							ent.organism.poison4 = CurTime()
							self.poisoned2 = nil
						end
						if good_type then
							ent.organism.blood = math.min(ent.organism.blood + math.min(FrameTime() * 0.25 * (math.max(ent.organism.pulse / 70,0.3)),self.modeValues[1]) * 500, 5200)
						else
							ent.organism.blood = math.min(ent.organism.blood + math.min(FrameTime() * 0.25 * (math.max(ent.organism.pulse / 70,0.3)),self.modeValues[1]) * 200, 5200)
							ent.organism.hemotransfusionshock = ent.organism.hemotransfusionshock + math.min(FrameTime() * 0.25,self.modeValues[1])
						end
						if (self.bloodtype == "c-" or self.furryinfected) and ent.PlayerClassName != "furry" and (ent.organism.blood - old) > 0 then
							ent.organism.furryinfected = true
						end
						self.modeValues[1] = math.max(self.modeValues[1] - (ent.organism.blood - old) / (good_type and 500 or 200),0)
						if self.sndcd < CurTime() and old ~= ent.organism.blood  then
							owner:EmitSound("zcity/healing/bloodbag_loop_".. math.random(8) ..".wav")
							self.sndcd = CurTime() + 0.7
						end
					end
				end
			else
				self.bloodtype = nil
			end
		end

		if self.modeValues[1] < 0.00001 then 
			self.modeValues[1] = 0 
			self:SetHasBlood(false) 
			self:SetBodygroup(1,1)
		else
			self:SetHasBlood(true)
			self:SetBodygroup(1,0)
		end

		if self.net_cooldown < CurTime() then
			self:SetNetVar("modeValues",self.modeValues)
			self:SetNetVar("type",self.bloodtype)
			self.net_cooldown = CurTime() + 0.1
		end
	end
else
	local lang1, lang2 = Angle(0, -10, 0), Angle(0, 10, 0)
	function SWEP:Animation()
		local owner = self:GetOwner()
		if (owner.zmanipstart ~= nil and not owner.organism.larmamputated) then return end
		local aimvec = owner:GetAimVector()
		if not aimvec then return end
		local hold = self:GetHolding()
		local ducking = owner:IsFlagSet(FL_ANIMDUCKING)
		self:BoneSet("r_upperarm", vector_origin, Angle(30 - hold / 5, -40 + hold / 2 + 20 * aimvec[3] * (ducking and -3 or -1), 5 - hold / 4))
		self:BoneSet("r_forearm", vector_origin, Angle(hold / 25, -hold / 2.5, 35 -hold / 1.4))
		self:BoneSet("l_upperarm", vector_origin, lang1)
		self:BoneSet("l_forearm", vector_origin, lang2)
	end

	function SWEP:Think()
		local ply = self:GetOwner()
		if not IsValid(ply) then return end
		local L = function(key, ...) return self:Tr(ply, key, ...) end

		if (self.NextLangCheck or 0) < CurTime() then
			self.NextLangCheck = CurTime() + 0.5
			self:UpdateLang(ply)
		end

		local ent = hg.eyeTrace(ply).Entity
		ent = IsValid(ent) and ent.organism and ent or ply
		local mode = self:GetNetVar("mode",2) - 1
		if mode == 0 then mode = 2 end
		local modeDisplay = (mode == 1) and L("MODE_TAKE_BLOOD") or L("MODE_GIVE_BLOOD")
		local bloodType = self:GetNetVar("type","o-") or "o-"
		local recipientType = ent.organism and ent.organism.bloodtype or "??"
		local val = self:GetNetVar("modeValues", {})[1] or 0
		if val == 0 then
			self.modeNames[1] = modeDisplay .. " | " .. L("RECIPIENT") .. ": " .. recipientType .. " (" .. L("BLOOD_EMPTY") .. ")"
		else
			self.modeNames[1] = modeDisplay .. " | " .. L("BLOOD_TYPE") .. ": " .. bloodType .. " | " .. L("RECIPIENT") .. ": " .. recipientType
		end
	end

	function SWEP:AfterDrawModel(wm,nodraw)
		local set = (self:GetHasBlood() and 0 or 1)//IsValid(self:GetOwner()) and (self:GetHasBlood() and 0 or 1) or (self:GetHasBlood() and 1 or 0)
		if IsValid(wm) and wm:GetBodygroup(0) != set then
			wm:SetBodygroup(0, set)
		end
	end
end