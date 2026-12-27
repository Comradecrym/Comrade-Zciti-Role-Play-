if SERVER then AddCSLuaFile() end

-- 客户端创建语言ConVar
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Инъектор eTG-change [АДМИН]"
SWEP.Instructions = [[ТОЛЬКО ДЛЯ АДМИНОВ — выполняет hg_organism_clear на цели.
Мгновенно сбрасывает все органы, раны и здоровье.
ЛКМ: ввести себе | ПКМ: ввести цели.
Этот предмет НЕ расходуется при использовании.]]

SWEP.Category = "IEM: медицина — приборы"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Primary.Wait = 0.5
SWEP.Primary.Next = 0
SWEP.HoldType = "normal"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/sweps/eft/injector/etg_change.mdl"

if CLIENT then
	SWEP.WepSelectIcon = Material("vgui/hud/vgui_etg")
	SWEP.IconOverride = "entities/weapon_eft_injectoretg.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(4.5, -0.75, 0)
SWEP.offsetAng = Angle(0, 0, 0)

SWEP.modes = 1
SWEP.modeNames = {
	[1] = "admin_reset"
}

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "eTG-change 细胞再生剂 [管理员]",
		INSTRUCTIONS = [[[Только для админов] Выполняет hg_organism_clear на цели.\nСразу сбрасывает все органы, раны и здоровье.\nЛКМ: укол себе | ПКМ: укол цели.\nПри использовании предмет не расходуется.]],
		MODE_ADMIN_RESET = "管理员重置",
		ADMIN_RESET_LOG = "[eTG 管理员] 已完全重置目标器官: %s",
		ADMIN_ONLY_WARNING = "[仅限管理员] 你没有权限使用此物品。",
	},
	["en"] = {
		PRINT_NAME = "Инъектор eTG-change [АДМИН]",
		INSTRUCTIONS = [[ТОЛЬКО ДЛЯ АДМИНОВ — выполняет hg_organism_clear на цели.
Мгновенно сбрасывает все органы, раны и здоровье.
ЛКМ: ввести себе | ПКМ: ввести цели.
Этот предмет НЕ расходуется при использовании.]],
		MODE_ADMIN_RESET = "Инъектор eTG-change [АДМИН]",
		ADMIN_RESET_LOG = "[eTG Admin] Organism fully cleared for: %s",
		ADMIN_ONLY_WARNING = "[Admin Only] You do not have permission to use this item.",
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
	self.modeNames[1] = L("MODE_ADMIN_RESET")
end

function SWEP:InitializeAdd()
	self:SetHold(self.HoldType)
	self.CurrentLang = ""
	self.modeValues = {
		[1] = 1
	}
	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
end

SWEP.modeValuesdef = {
	[1] = 1
}

SWEP.DeploySnd = "weapons/eft/item_injector_00_draw.wav"
SWEP.FallSnd = "weapons/eft/item_injector_03_putaway.wav"
SWEP.showstats = false

local hg_healanims = ConVarExists("hg_healanims") and GetConVar("hg_healanims") or CreateConVar("hg_healanims", 0, FCVAR_REPLICATED + FCVAR_ARCHIVE, "Переключить анимации лечения/еды", 0, 1)

function SWEP:Think()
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
		self:SpawnGarbage()
		self:NPCHeal(owner, 0.1, "weapons/eft/item_injector_02_injection.wav")
	end
end

if SERVER then
	function SWEP:Heal(ent, mode)
		if self.NextActionTime and self.NextActionTime > CurTime() then return end

		local owner = self:GetOwner()
		if not IsValid(owner) or not owner:IsPlayer() then return end

		-- 管理员权限检查
		if not owner:IsAdmin() and not owner:IsSuperAdmin() then
			local L = function(key, ...) return self:Tr(owner, key, ...) end
			owner:ChatPrint(L("ADMIN_ONLY_WARNING"))
			return
		end

		if ent:IsNPC() then
			self:SpawnGarbage()
			self:NPCHeal(ent, 0.1, "weapons/eft/item_injector_02_injection.wav")
			return
		end

		local org = ent.organism
		if not org then return end

		if ent == hg.GetCurrentCharacter(owner) and hg_healanims:GetBool() then
			self:SetHolding(math.min(self:GetHolding() + 4, 100))
			if self:GetHolding() < 100 then return end
		end

		local entOwner = IsValid(org.owner.FakeRagdoll) and org.owner.FakeRagdoll or org.owner
		entOwner:EmitSound("weapons/eft/item_injector_02_injection.wav", 60, math.random(95, 105))

		-- 核心重置逻辑
		if hg and hg.organism and hg.organism.Clear then
			hg.organism.Clear(org)
		end
		hook.Run("Org Clear", org)

		org.wounds = {}
		org.arterialwounds = {}
		if IsValid(ent) and ent.SetNetVar then
			ent:SetNetVar("wounds", {})
			ent:SetNetVar("arterialwounds", {})
		end

		if ent:IsPlayer() and ent:Alive() then
			ent:SetHealth(ent:GetMaxHealth())
		end

		org.owner.fullsend = true
		if hg.send_bareinfo then hg.send_bareinfo(org) end
		if IsValid(ent) and ent:IsPlayer() and ent:Alive() and hg.send_organism then
			hg.send_organism(org, ent)
		end

		local L = function(key, ...) return self:Tr(owner, key, ...) end
		local targetName = ent:IsPlayer() and ent:Nick() or tostring(ent)
		owner:ChatPrint(L("ADMIN_RESET_LOG", targetName))

		self.NextActionTime = CurTime() + 1
		-- 不消耗，不删除
	end
end