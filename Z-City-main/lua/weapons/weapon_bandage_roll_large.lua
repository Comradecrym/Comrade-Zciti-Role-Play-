if SERVER then AddCSLuaFile() end

-- 客户端创建语言ConVar
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Рулон бинта"
SWEP.Instructions = "Комок марлевого бинта, помогает остановить слабое кровотечение. Бинт вынут из упаковки, стерильность сомнительна. ПКМ — использовать на другом."
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.WorldModel = "models/suetafrontieres/medkit/omega4d2/bandage_roll_large.mdl"
SWEP.modeValuesdef = {
	[1] = {120, true},
}

SWEP.ModelScale = 1
SWEP.offsetVec = Vector(3.5, -1.5, -1.75)
SWEP.offsetAng = Angle(0, 180, -5)
SWEP.Category = "IEM: медицина — препараты"

if CLIENT then
	SWEP.WepSelectIcon = Material("roll.png")
	SWEP.IconOverride = "entities/weapon_bandage_roll_large.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.modes = 1
SWEP.modeNames = {
	[1] = "bandage"
}

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "绷带卷",
		INSTRUCTIONS = "一卷纱布绷带，可帮助止住轻微出血。由于绷带未在无菌包装中，灭菌的可能性较低。右键对他人使用。",
		MODE_BANDAGE = "绷带",
	},
	["en"] = {
		PRINT_NAME = "Рулон бинта",
		INSTRUCTIONS = "Комок марлевого бинта, помогает остановить слабое кровотечение. Бинт вынут из упаковки, стерильность сомнительна. ПКМ — использовать на другом.",
		MODE_BANDAGE = "Рулон бинта",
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
	self.modeNames[1] = L("MODE_BANDAGE")
end

function SWEP:OwnerChanged()
	local owner = self:GetOwner()
	if IsValid(owner) and owner:IsNPC() then
		self:NPCHeal(owner, 0.25, "snd_jack_hmcd_bandage.wav")
	end
end

function SWEP:Initialize()
	self:SetHold(self.HoldType)
	self.CurrentLang = ""
	self.ModelScale = 1
	self.modeValues = {
		[1] = 120,
	}
	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
end

function SWEP:Deploy()
	local netVals = self:GetNetVar("modeValues")
	if netVals and istable(netVals) then
		self.modeValues = table.Copy(netVals)
	end

	if SERVER or (CLIENT and self:IsLocal()) then
		self:EmitSound(self.DeploySnd,50,math.random(90,110))
	end
	if self.DeployAdd then self:DeployAdd() end

	if self.isFirstDeploy then
		local owner = self:GetOwner()
		if IsValid(owner) and owner.Profession == "doctor" then
			self.modeValuesdef = {
				[1] = {120, true},
			}
			self.modeValues = {
				[1] = 120,
			}
		end
		self.isFirstDeploy = false
	end

	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end

	return true
end

SWEP.ShouldDeleteOnFullUse = true
SWEP.DeploySnd = "weapons/eft/item_medkit_salewa_02_bandagetake.wav"
SWEP.FallSnd = "weapons/eft/item_medkit_salewa_02_bandagetake.wav"

local math = math
local hg_healanims = ConVarExists("hg_healanims") and GetConVar("hg_healanims") or CreateConVar("hg_healanims", 0, FCVAR_REPLICATED + FCVAR_ARCHIVE, "Переключить анимации лечения/еды", 0, 1)

function SWEP:Think()
	local netVals = self:GetNetVar("modeValues")
	if netVals and istable(netVals) then self.modeValues = netVals end

	if not self:GetOwner():KeyDown(IN_ATTACK) and hg_healanims:GetBool() then
		self:SetHolding(math.max(self:GetHolding() - 12, 0))
	end

	self:SetHold(self.HoldType)
	self.ModelScale = math.Clamp((self.modeValues[1] / (self.modeValuesdef[1][1] * 0.8)) * 1, 0.5, 1)

	local owner = self:GetOwner()
	if IsValid(owner) and (self.NextLangCheck or 0) < CurTime() then
		self.NextLangCheck = CurTime() + 0.5
		self:UpdateLang(owner)
	end
end

SWEP.isFirstDeploy = true

if SERVER then
	function SWEP:Heal(ent, mode, bone)
		if ent:IsNPC() then
			self:NPCHeal(ent, 0.25, "snd_jack_hmcd_bandage.wav")
			return
		end
	
		local org = ent.organism
		if not org then return end

		local owner = self:GetOwner()
		if ent == hg.GetCurrentCharacter(owner) and hg_healanims:GetBool() then
			self:SetHolding(math.min(self:GetHolding() + 10, 100))
			if self:GetHolding() < 100 then return end
		end
	
		local done = self:Bandage(ent, bone)
		if self.modeValues[1] <= 0 and self.ShouldDeleteOnFullUse then
			self:GetOwner():SelectWeapon("weapon_hands_sh")
			self:Remove()
		end
		
		return done
	end
end