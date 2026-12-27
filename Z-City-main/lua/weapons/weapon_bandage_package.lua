if SERVER then AddCSLuaFile() end

-- 客户端创建语言ConVar
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Упаковка бинта"
SWEP.Instructions = "Упаковка марлевого бинта, помогает остановить умеренное кровотечение. ПКМ — использовать на другом."
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.WorldModel = "models/suetafrontieres/medkit/bandagesterile.mdl"
SWEP.modeValuesdef = {
	[1] = {200, true},
}

SWEP.offsetVec = Vector(4.5, -3, -1)
SWEP.offsetAng = Angle(70, 20, 180)
SWEP.Category = "IEM: медицина — препараты"

if CLIENT then
	SWEP.WepSelectIcon = Material("package.png")
	SWEP.IconOverride = "entities/weapon_bandage_package.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.modes = 1
SWEP.modeNames = {
	[1] = "bandage"
}

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "绷带包",
		INSTRUCTIONS = "一包纱布绷带，可帮助止住中度出血。右键对他人使用。",
		MODE_BANDAGE = "绷带",
	},
	["en"] = {
		PRINT_NAME = "Упаковка бинта",
		INSTRUCTIONS = "Упаковка марлевого бинта, помогает остановить умеренное кровотечение. ПКМ — использовать на другом.",
		MODE_BANDAGE = "Упаковка бинта",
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
		self:SpawnGarbage()
		self:NPCHeal(owner, 0.25, "snd_jack_hmcd_bandage.wav")
	end
end

function SWEP:Initialize()
	self:SetHold(self.HoldType)
	self.CurrentLang = ""
	self.modeValues = {
		[1] = 200,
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
				[1] = {200, true},
			}
			self.modeValues = {
				[1] = 200,
			}
		end
		self.isFirstDeploy = false
	end

	-- 部署时更新语言
	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end

	return true
end

SWEP.ShouldDeleteOnFullUse = true
SWEP.DeploySnd = "weapons/eft/item_bandage_02_bandagetake.wav"
SWEP.FallSnd = "weapons/eft/item_bandage_02_bandagetake.wav"

local math = math
local hg_healanims = ConVarExists("hg_healanims") and GetConVar("hg_healanims") or CreateConVar("hg_healanims", 0, FCVAR_REPLICATED + FCVAR_ARCHIVE, "Переключить анимации лечения/еды", 0, 1)

function SWEP:Think()
	local netVals = self:GetNetVar("modeValues")
	if netVals and istable(netVals) then self.modeValues = netVals end

	if not self:GetOwner():KeyDown(IN_ATTACK) and hg_healanims:GetBool() then
		self:SetHolding(math.max(self:GetHolding() - 12, 0))
	end

	self:SetHold(self.HoldType)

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
			self:SpawnGarbage()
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
			self:SpawnGarbage()
			self:Remove()
		end
		
		return done
	end
end