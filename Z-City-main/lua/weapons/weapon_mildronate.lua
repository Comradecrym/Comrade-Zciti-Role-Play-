if SERVER then AddCSLuaFile() end

-- 客户端创建语言ConVar
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Инъектор милдроната"
SWEP.Instructions = [[Кардиопротектор для лечения ишемии миокарда и повреждений сердечной ткани.
Медленно восстанавливает повреждённую сердечную мышцу в течение длительного времени.
ВНИМАНИЕ: серьёзные побочные эффекты — вызывает значительную кровопотерю, токсичность для печени и нарушения работы нервной системы.
Использовать только при угрожающих жизни сердечных неотложных состояниях.
ПКМ — ввести другому.]]
SWEP.Category = "IEM: медицина — инъекторы"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.HoldType = "normal"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/sweps/eft/injector/mildronate.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("vgui/hud/vgui_mildronate")
	SWEP.IconOverride = "entities/weapon_eft_mildronate.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(4.5, -0.75, -4)
SWEP.offsetAng = Angle(0, 0, 0)
SWEP.modes = 1
SWEP.modeNames = {
	[1] = "mildronate"
}

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "米屈肼注射器",
		INSTRUCTIONS = [[用于治疗心肌缺血和心脏组织损伤的心脏保护剂。
在较长时间内缓慢再生受损的心肌。
警告：严重副作用——导致显著失血、肝毒性和神经损伤。
仅用于危及生命的心脏急症。
右键对他人注射。]],
		MODE_MILDRONATE = "米屈肼",
	},
	["en"] = {
		PRINT_NAME = "Инъектор милдроната",
		INSTRUCTIONS = [[Кардиопротектор для лечения ишемии миокарда и повреждений сердечной ткани.
Медленно восстанавливает повреждённую сердечную мышцу в течение длительного времени.
ВНИМАНИЕ: серьёзные побочные эффекты — вызывает значительную кровопотерю, токсичность для печени и нарушения работы нервной системы.
Использовать только при угрожающих жизни сердечных неотложных состояниях.
ПКМ — ввести другому.]],
		MODE_MILDRONATE = "Инъектор милдроната",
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
	self.modeNames[1] = L("MODE_MILDRONATE")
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

-- 米屈肼药效参数
local MELD_DURATION = 60
local MELD_BLOOD_COST = 3000
local MELD_BLOOD_DRAIN_RATE = MELD_BLOOD_COST / MELD_DURATION
local MELD_HEART_HEAL_RATE = 0.015
local MELD_LIVER_DAMAGE_RATE = 0.025
local MELD_STOMACH_DAMAGE_RATE = 0.015
local MELD_MAX_BRAIN_DAMAGE = 0.5
local meldActive = {}

if SERVER then
	timer.Create("MildronateEffectThink", 1, 0, function()
		local curTime = CurTime()
		for ent, data in pairs(meldActive) do
			if not IsValid(ent) or not ent.organism then
				meldActive[ent] = nil
				continue
			end

			local org = ent.organism
			if curTime >= data.expireTime then
				meldActive[ent] = nil
				continue
			end

			org.blood = math.max(org.blood - data.bloodDrainRate, 0)
			org.heart = math.max(org.heart - MELD_HEART_HEAL_RATE, 0)
			org.liver = math.min(org.liver + MELD_LIVER_DAMAGE_RATE, 1)
			org.stomach = math.min(org.stomach + MELD_STOMACH_DAMAGE_RATE, 1)
			org.intestines = math.min(org.intestines + MELD_STOMACH_DAMAGE_RATE, 1)

			org.owner.fullsend = true
			hg.send_bareinfo(org)
			if IsValid(ent) and ent:IsPlayer() and ent:Alive() then
				hg.send_organism(org, ent)
			end
		end
	end)

	function SWEP:Heal(ent, mode)
		if ent:IsNPC() then
			self:SpawnGarbage()
			self:NPCHeal(ent, 0.1, "weapons/eft/item_injector_02_injection.wav")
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
		entOwner:EmitSound("weapons/eft/item_injector_02_injection.wav", 60, math.random(95, 105))

		self.modeValues[1] = 0

		if self.poisoned2 then
			org.poison4 = CurTime()
			self.poisoned2 = nil
		end

		if IsValid(ent) and ent.organism then
			local targetOrg = ent.organism
			local canApply = true

			if targetOrg.brain >= MELD_MAX_BRAIN_DAMAGE then
				canApply = false
			end

			if canApply then
				if meldActive[ent] then
					meldActive[ent] = nil
				end

				local bloodDrainRate = MELD_BLOOD_COST / MELD_DURATION

				meldActive[ent] = {
					expireTime = CurTime() + MELD_DURATION,
					startTime = CurTime(),
					bloodDrainRate = bloodDrainRate,
				}

				targetOrg.owner.fullsend = true
				hg.send_bareinfo(targetOrg)
				if ent:IsPlayer() and ent:Alive() then
					hg.send_organism(targetOrg, ent)
				end
			end
		end

		if self.modeValues[1] == 0 then
			owner:SelectWeapon("weapon_hands_sh")
			self:SpawnGarbage()
			self:Remove()
		end
	end

	hook.Add("Org Clear", "Mildronate_EffectCleanup", function(org)
		local ent = org.owner
		if not ent then return end
		if meldActive[ent] then
			meldActive[ent] = nil
		end
	end)
end