if SERVER then AddCSLuaFile() end

-- 客户端创建语言ConVar (带userinfo标记, 服务器可读取)
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Транексамовая кислота"
SWEP.Instructions = [[Инъекция транексамовой кислоты — тщательно подобранный фармацевтический раствор для контроля и предотвращения чрезмерного кровотечения в различных клинических ситуациях. Содержит транексамовую кислоту — антифибринолитическое средство, которое подавляет разрушение тромбов и уменьшает кровотечение. Изготовлена по высочайшим стандартам качества; инъекция обеспечивает эффективный гемостаз и улучшенные результаты лечения при нарушениях свёртываемости крови и хирургических вмешательствах. ЛКМ — использовать на себе; ПКМ — использовать на другом.]]
SWEP.Category = "IEM: медицина — препараты"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.HoldType = "normal"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/bloocobalt/l4d/items/w_eq_adrenaline.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("vgui/icons/ta.png")
	SWEP.IconOverride = "vgui/icons/ta.png"
	SWEP.BounceWeaponIcon = false
end
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(4.5, -1.5, -1)
SWEP.offsetAng = Angle(-10, 20, -90)
SWEP.ModelScale = 0.7
SWEP.Color = Color(255, 0, 80)
SWEP.modes = 1
SWEP.modeNames = {
	[1] = "tranexamic acid"
}

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "止血酸注射器",
		INSTRUCTIONS = [[止血酸注射液是一种精心配制的药物溶液，用于控制和预防各种临床环境中的过度出血。它含有止血酸，一种抗纤溶药物，可抑制血凝块分解并减少出血。按照最高质量标准制造，该注射剂在出血性疾病和外科手术中提供有效的止血效果。
左键自我使用；右键对他人使用。]],
		MODE_TRANEXAMIC_ACID = "止血酸",
	},
	["en"] = {
		PRINT_NAME = "Транексамовая кислота",
		INSTRUCTIONS = [[Инъекция транексамовой кислоты — тщательно подобранный фармацевтический раствор для контроля и предотвращения чрезмерного кровотечения в различных клинических ситуациях. Содержит транексамовую кислоту — антифибринолитическое средство, которое подавляет разрушение тромбов и уменьшает кровотечение. Изготовлена по высочайшим стандартам качества; инъекция обеспечивает эффективный гемостаз и улучшенные результаты лечения при нарушениях свёртываемости крови и хирургических вмешательствах. ЛКМ — использовать на себе; ПКМ — использовать на другом.]],
		MODE_TRANEXAMIC_ACID = "Транексамовая кислота",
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
	self.modeNames[1] = L("MODE_TRANEXAMIC_ACID")
end

SWEP.DeploySnd = ""
SWEP.HolsterSnd = ""

function SWEP:InitializeAdd()
	self:SetHold(self.HoldType)
	self.CurrentLang = ""
	self.modeValues = {
		[1] = 10
	}
	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
end

SWEP.modeValuesdef = {
	[1] = {10, true},
}

SWEP.showstats = true

local hg_healanims = ConVarExists("hg_healanims") and GetConVar("hg_healanims") or CreateConVar("hg_healanims", 0, FCVAR_REPLICATED + FCVAR_ARCHIVE, "Переключить анимации лечения/еды", 0, 1)

function SWEP:Think()
	local netVals = self:GetNetVar("modeValues")
	if netVals and istable(netVals) then self.modeValues = netVals end

	self:SetBodyGroups("11")
	if not self:GetOwner():KeyDown(IN_ATTACK) and hg_healanims:GetBool() then
		self:SetHolding(math.max(self:GetHolding() - 4, 0))
	end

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

function SWEP:Animation()
	local hold = self:GetHolding()
    self:BoneSet("r_upperarm", vector_origin, Angle(0, -hold + (100 * (hold / 100)), 0))
    self:BoneSet("r_forearm", vector_origin, Angle(-hold / 6, -hold * 2, -15))
end

function SWEP:OwnerChanged()
	local owner = self:GetOwner()
	if IsValid(owner) and owner:IsNPC() then
		self:SpawnGarbage(nil, nil, nil, self.Color, "2211")
		self:NPCHeal(owner, 0.1, "snds_jack_gmod/ez_medical/" .. math.random(16, 18) .. ".wav")
	end
end

if SERVER then
	function SWEP:Heal(ent, mode)
		if ent:IsNPC() then
			self:SpawnGarbage(nil, nil, nil, self.Color, "2211")
			self:NPCHeal(ent, 0.1, "snds_jack_gmod/ez_medical/" .. math.random(16, 18) .. ".wav")
			return
		end

		local org = ent.organism
		if not org then return end

		local owner = self:GetOwner()
		if ent == hg.GetCurrentCharacter(owner) and hg_healanims:GetBool() then
			self:SetHolding(math.min(self:GetHolding() + 4, 100))
			if self:GetHolding() < 100 then return end
		end

		local entOwner = IsValid(owner.FakeRagdoll) and owner.FakeRagdoll or owner

		local internalBleed = org.internalBleed - org.internalBleedHeal

		if self.poisoned2 then
			org.poison4 = CurTime()
			self.poisoned2 = nil
		end

		if internalBleed > 0 then
			local healed = math.max(internalBleed - self.modeValues[1], 0)
			self.modeValues[1] = self.modeValues[1] - (internalBleed - healed) * (owner.Profession == "doctor" and 0.5 or 1)
			org.internalBleedHeal = org.internalBleedHeal + (internalBleed - healed)
			entOwner:EmitSound("snds_jack_gmod/ez_medical/" .. math.random(16, 18) .. ".wav", 60, math.random(95, 105))
		end

		if self.modeValues[1] <= 0 then
			owner:SelectWeapon("weapon_hands_sh")
			self:SpawnGarbage(nil, nil, nil, self.Color, "2211")
			self:Remove()
		end
	end
end