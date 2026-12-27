if SERVER then AddCSLuaFile() end

-- 客户端创建语言ConVar
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Инъектор Zagustin"
SWEP.Instructions = [[Препарат военного образца. Подавляет активаторы профибринолизина и замедляет его превращение в фибринолизин. Временно останавливает кровотечение и повышает устойчивость к кровопотере.
Временно снижает кровотечение из ран на 60 секунд.
Сердце будет повреждено во время действия.
ПКМ — ввести другому.]]
SWEP.Category = "IEM: медицина — инъекторы"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.HoldType = "normal"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/sweps/eft/injector/zagustin.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("zagus.png")
	SWEP.IconOverride = "entities/weapon_eft_zagus.png"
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
	[1] = "zagustin"
}

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "Zagustin 注射器",
		INSTRUCTIONS = [[军用药物。抑制纤溶酶原激活物并减缓其转化为纤溶酶。暂时止血并提高抗失血能力。
暂时减少伤口出血，持续 60 秒。
效果期间心脏会受到损伤。
右键对他人注射。]],
		MODE_ZAGUSTIN = "Zagustin",
	},
	["en"] = {
		PRINT_NAME = "Инъектор Zagustin",
		INSTRUCTIONS = [[Препарат военного образца. Подавляет активаторы профибринолизина и замедляет его превращение в фибринолизин. Временно останавливает кровотечение и повышает устойчивость к кровопотере.
Временно снижает кровотечение из ран на 60 секунд.
Сердце будет повреждено во время действия.
ПКМ — ввести другому.]],
		MODE_ZAGUSTIN = "Инъектор Zagustin",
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
	self.modeNames[1] = L("MODE_ZAGUSTIN")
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

-- Zagustin效果参数
local SZAGUSTIN_DURATION = 60
local SZAGUSTIN_BLEED_MUL = 0.15
local SZAGUSTIN_HEART_DAMAGE = 0.1
local szagustinActive = {}

if SERVER then
	timer.Create("SZagustinEffectThink", 1, 0, function()
		local curTime = CurTime()
		for ent, data in pairs(szagustinActive) do
			if not IsValid(ent) or not ent.organism then
				if IsValid(ent) then ent:SetNW2Float("szagustin_expire", 0) end
				szagustinActive[ent] = nil
				continue
			end

			local org = ent.organism
			if org and data.heartDamageRate then
				org.heart = math.min(org.heart + data.heartDamageRate, 1)
			end

			if curTime >= data.expireTime then
				local org = ent.organism
				if org then org.bleedingmul = data.originalMul end
				ent:SetNW2Float("szagustin_expire", 0)
				szagustinActive[ent] = nil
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

			if szagustinActive[ent] then
				targetOrg.bleedingmul = szagustinActive[ent].originalMul
			end

			local originalMul = targetOrg.bleedingmul or 1
			targetOrg.bleedingmul = SZAGUSTIN_BLEED_MUL

			local heartDamageRate = SZAGUSTIN_HEART_DAMAGE / SZAGUSTIN_DURATION
			local expireTime = CurTime() + SZAGUSTIN_DURATION
			szagustinActive[ent] = {
				expireTime = expireTime,
				originalMul = originalMul,
				heartDamageRate = heartDamageRate,
			}

			ent:SetNW2Float("szagustin_expire", expireTime)
		end

		if self.modeValues[1] == 0 then
			owner:SelectWeapon("weapon_hands_sh")
			self:SpawnGarbage()
			self:Remove()
		end
	end
end

if CLIENT then
	local zagusNext = 0
	hook.Add("Think", "SZagustinVisualBleedReduce", function()
		local curTime = CurTime()
		-- анимация сглаживания идёт ~0.1 с, 20 обновлений в секунду незаметны глазу
		if curTime < zagusNext then return end
		zagusNext = curTime + 0.05
		-- wounds есть и у игрока, и у его ragdoll, поэтому обходим все сущности,
		-- но в 20 раз реже, чем раньше (было: каждый кадр)
		for _, ent in ipairs(ents.GetAll()) do
			if not IsValid(ent) then continue end

			local expireTime = ent:GetNW2Float("szagustin_expire", 0)
			local hasSZagustin = expireTime > curTime
			local wounds = ent.wounds

			if not wounds or #wounds == 0 then continue end

			for _, wound in ipairs(wounds) do
				if not istable(wound) or not isnumber(wound[1]) then continue end

				if hasSZagustin then
					if not isnumber(wound._zagustinOriginal) then
						wound._zagustinOriginal = wound[1]
					end
					local targetSize = wound._zagustinOriginal * SZAGUSTIN_BLEED_MUL
					wound[1] = Lerp(FrameTime() * 8, wound[1], targetSize)
				else
					if isnumber(wound._zagustinOriginal) then
						wound[1] = Lerp(FrameTime() * 8, wound[1], wound._zagustinOriginal)
						if math.abs(wound[1] - wound._zagustinOriginal) < 0.005 then
							wound[1] = wound._zagustinOriginal
							wound._zagustinOriginal = nil
						end
					end
				end
			end
		end
	end)
end