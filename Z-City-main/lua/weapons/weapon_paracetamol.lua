if SERVER then AddCSLuaFile() end

-- 客户端创建语言ConVar (带userinfo标记, 服务器可读取)
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Парацетамол"
SWEP.Instructions = [[Парацетамол (ацетаминофен). Мягкое жаропонижающее и обезболивающее средство. Действует на жар и боль слабее аспирина, но мягче для организма.
Можно принять 20 раз.
ПКМ — использовать на другом.]]
SWEP.Category = "IEM: медицина — таблетки"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.HoldType = "slam"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/suetafrontieres/medkit/omega4d2/ibuprofen.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("paracetamol.png")
	SWEP.IconOverride = "entities/weapon_paracetamol.png"
	SWEP.BounceWeaponIcon = false
end
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(2.8, -1.6, -0.5)
SWEP.offsetAng = Angle(160, -10, -15)
SWEP.modes = 1
SWEP.modeNames = {
	[1] = "paracetamol"
}

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "扑热息痛",
		INSTRUCTIONS = [[对乙酰氨基酚（扑热息痛）。温和的解热镇痛药。退热镇痛效果弱于阿司匹林，但对身体更温和。
可使用 20 次。
右键对他人使用。]],
		MODE_PARACETAMOL = "对乙酰氨基酚",
	},
	["en"] = {
		PRINT_NAME = "Парацетамол",
		INSTRUCTIONS = [[Парацетамол (ацетаминофен). Мягкое жаропонижающее и обезболивающее средство. Действует на жар и боль слабее аспирина, но мягче для организма.
Можно принять 20 раз.
ПКМ — использовать на другом.]],
		MODE_PARACETAMOL = "Парацетамол",
	}
}

function SWEP:GetLang(ply)
	local lang = "en"
	if CLIENT then
		lang = GetConVarString("hg_iem_language") or "en"
	elseif IsValid(ply) then
		lang = ply:GetInfo("hg_iem_language") or "en"
	end
	if lang == "zh" or lang == "cn" or lang == "chinese" or lang == "中文" then
		return "cn"
	end
	return "en"
end

function SWEP:Tr(ply, key)
	local lang = self:GetLang(ply)
	local dict = self.Languages[lang] or self.Languages["en"]
	return dict[key] or key
end

function SWEP:UpdateLang(ply)
	if not IsValid(ply) then return end
	local lang = self:GetLang(ply)
	if self.CurrentLang == lang then return end
	self.CurrentLang = lang

	local L = function(key) return self:Tr(ply, key) end
	self.PrintName = L("PRINT_NAME")
	self.Instructions = L("INSTRUCTIONS")
	self.modeNames[1] = L("MODE_PARACETAMOL")
end

function SWEP:InitializeAdd()
	self:SetHold(self.HoldType)
	self.NextActionTime = 0
	self.CurrentLang = ""
	self.modeValues = {
		[1] = 20
	}
	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
end

SWEP.modeValuesdef = {
	[1] = {20,false},
}

SWEP.DeploySnd = "weapons/eft/item_pillsbottle_00_draw.wav"
SWEP.FallSnd = "weapons/eft/item_pillsbottle_00_draw.wav"

SWEP.showstats = true

local hg_healanims = ConVarExists("hg_healanims") and GetConVar("hg_healanims") or CreateConVar("hg_healanims", 0, FCVAR_REPLICATED + FCVAR_ARCHIVE, "Переключить анимации лечения/еды", 0, 1)

function SWEP:Think()
	local netVals = self:GetNetVar("modeValues")
	if netVals and istable(netVals) then self.modeValues = netVals end

	if not self:GetOwner():KeyDown(IN_ATTACK) and hg_healanims:GetBool() then
		self:SetHolding(math.max(self:GetHolding() - 4, 0))
	end

	-- 语言自动更新
	local owner = self:GetOwner()
	if IsValid(owner) and (self.NextLangCheck or 0) < CurTime() then
		self.NextLangCheck = CurTime() + 0.5
		self:UpdateLang(owner)
	end
end

function SWEP:Deploy()
	local result = true
	if self.BaseClass and self.BaseClass.Deploy then
		result = self.BaseClass.Deploy(self)
	end
	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
	return result
end

local lang1, lang2 = Angle(0, -10, 0), Angle(0, 10, 0)
function SWEP:Animation()
	local owner = self:GetOwner()
	if (owner.zmanipstart ~= nil and not owner.organism.larmamputated) then return end

	local aimvec = owner:GetAimVector()
	if not aimvec then return end

	local hold = self:GetHolding() / 2.75

	if owner:IsFlagSet(FL_DUCKING) or owner:GetVelocity():LengthSqr() >= 17000 then
		aimvec[3] = -2
		hold = hold / 2
	end

	local ducking = owner:IsFlagSet(FL_ANIMDUCKING)

    self:BoneSet("r_upperarm", vector_origin, Angle(30 + 10 * aimvec[3], (-50 - hold) + 10 * aimvec[3] * (ducking and -4 or -2) + hold / 2, 10 - hold / 3))
    self:BoneSet("r_forearm", vector_origin, Angle(-10, -hold, -hold))

    self:BoneSet("l_upperarm", vector_origin, lang1)
    self:BoneSet("l_forearm", vector_origin, lang2)
end

function SWEP:OwnerChanged()
	local owner = self:GetOwner()
	if IsValid(owner) and owner:IsNPC() then
		self:SpawnGarbage(nil, nil, "weapons/eft/item_pillsbottle_00_draw.wav", nil, "01")
		self:NPCHeal(owner, 0.2, "weapons/eft/item_pillsbottle_03_use.wav")
	end
end

if SERVER then
	function SWEP:Heal(ent, mode)
		if not self.modeValues or (self.modeValues[1] or 0) <= 0 then return end
		if ent:IsNPC() then
			self:SpawnGarbage(nil, nil, "weapons/eft/item_pillsbottle_00_draw.wav", nil, "01")
			self:NPCHeal(ent, 0.2, "weapons/eft/item_pillsbottle_03_use.wav")
		end

		local org = ent.organism
		if not org then return end
		if ent ~= self:GetOwner() and !IsValid(org.owner.FakeRagdoll) then return end
		if !org.analgesiaAdd or !self.modeValues or !self.modeValues[1] then return end

		local owner = self:GetOwner()
		if ent == hg.GetCurrentCharacter(owner) and hg_healanims:GetBool() then
			self:SetHolding(math.min(self:GetHolding() + 4, 100))

			if self:GetHolding() < 100 then return end
		end

		if self.NextActionTime and self.NextActionTime > CurTime() then return end
		local entOwner = IsValid(owner.FakeRagdoll) and owner.FakeRagdoll or owner
		entOwner:EmitSound("weapons/eft/item_pillsbottle_03_use.wav", 60, math.random(95, 105))
		
		org.analgesiaAdd = math.min(org.analgesiaAdd + 1 * 0.2, 4)
		org.temperature = math.max(org.temperature - 0.2, 36)
		org.wantToVomit = math.min(org.wantToVomit + 0.1, 1.01)

		self.modeValues[1] = self.modeValues[1] - 1
		self.NextActionTime = CurTime() + 1

		if self.modeValues[1] == 0 then
			owner:SelectWeapon("weapon_hands_sh")
			self:SpawnGarbage(nil, nil, "weapons/eft/item_pillsbottle_00_draw.wav", nil, "01")
			self:Remove()
		end

		return true
	end
end