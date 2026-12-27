if SERVER then AddCSLuaFile() end

-- 客户端创建语言ConVar
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Герметизирующая наклейка"
SWEP.Instructions = [[Боевой стимулятор. Используется для получения бета-блокатора перед боем. Снижает страх и боль. Разрешён к использованию в спецподразделениях.
ПКМ — ввести другому.]]
SWEP.Category = "IEM: медицина — препараты"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.ViewModel = ""
SWEP.WorldModel = "models/suetafrontieres/medkit/sealed.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("chestseal.png")
	SWEP.IconOverride = "entities/weapon_chestseal.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(4, -3.75, -1)
SWEP.offsetAng = Angle(70, 20, 0)
SWEP.modes = 1
SWEP.modeNames = {
	[1] = "chestseal"
}

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "胸腔密封贴",
		INSTRUCTIONS = [[无菌封闭敷料，用于密封开放性胸部伤口并防止张力性气胸。
右键对他人使用。]],
		MODE_CHESTSEAL = "胸腔密封贴",
	},
	["en"] = {
		PRINT_NAME = "Герметизирующая наклейка",
		INSTRUCTIONS = [[Боевой стимулятор. Используется для получения бета-блокатора перед боем. Снижает страх и боль. Разрешён к использованию в спецподразделениях.
ПКМ — ввести другому.]],
		MODE_CHESTSEAL = "Герметизирующая наклейка",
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
	self.modeNames[1] = L("MODE_SJ1")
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

SWEP.DeploySnd = "weapons/eft/item_medkit_salewa_02_bandagetake.wav"
SWEP.FallSnd = "weapons/eft/item_medkit_salewa_02_bandagetake.wav"

SWEP.showstats = false

local hg_healanims = ConVarExists("hg_healanims") and GetConVar("hg_healanims") or CreateConVar("hg_healanims", 0, FCVAR_REPLICATED + FCVAR_ARCHIVE, "Переключить анимации лечения/еды", 0, 1)

function SWEP:Think()
	if not self:GetOwner():KeyDown(IN_ATTACK) and hg_healanims:GetBool() then
		self:SetHolding(math.max(self:GetHolding() - 12, 0))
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

function SWEP:OwnerChanged()
	local owner = self:GetOwner()
	if IsValid(owner) and owner:IsNPC() then
		self:SpawnGarbage()
		self:NPCHeal(owner, 0.25, "snd_jack_hmcd_bandage.wav")
	end
end

if SERVER then
	function SWEP:Heal(ent, mode)
		if ent:IsNPC() then
			self:SpawnGarbage()
			self:NPCHeal(ent, 0.25, "snd_jack_hmcd_bandage.wav")
			return
		end

		local org = ent.organism
		if not org then return end

		local owner = self:GetOwner()
		if ent == hg.GetCurrentCharacter(owner) and hg_healanims:GetBool() then
			self:SetHolding(math.min(self:GetHolding() + 4, 100))
			if self:GetHolding() < 100 then return end
		end

		local entOwner = IsValid(org.owner.FakeRagdoll) and org.owner.FakeRagdoll or org.owner
		entOwner:EmitSound("snd_jack_hmcd_bandage.wav", 60, math.random(95, 105))
		org.lungsR[2] = 0
		org.lungsL[2] = 0
		org.pneumothorax = math.max(org.pneumothorax - 0.5, 0)

		if self.poisoned2 then
			org.poison4 = CurTime()
			self.poisoned2 = nil
		end

		self.modeValues[1] = 0

		if self.modeValues[1] == 0 then
			owner:SelectWeapon("weapon_hands_sh")
			self:SpawnGarbage("models/suetafrontieres/medkit/sealed_open.mdl", nil, nil, nil, nil)
			self:Remove()
		end
	end
end