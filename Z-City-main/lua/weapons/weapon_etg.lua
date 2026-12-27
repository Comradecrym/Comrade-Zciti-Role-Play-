if SERVER then AddCSLuaFile() end

-- 客户端创建语言ConVar
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Инъектор eTG-change"
SWEP.Instructions = [[Мощный стимулятор для процессов регенерации. Используется для быстрого восстановления солдата после ранения или во время транспортировки тяжелораненых.
Восстанавливает почти все органы, если они не полностью повреждены.
Восстановление органов стоит 2 л крови.
ПКМ — ввести другому.]]
SWEP.Category = "IEM: медицина — инъекторы"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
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
	[1] = "etg"
}

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "eTG-change 细胞再生剂",
		INSTRUCTIONS = [[用于再生过程的强效兴奋剂。用于士兵受伤后的快速恢复，或重伤人员的运输途中。
如果器官未完全损坏，几乎可以恢复所有器官。
恢复器官将消耗 2 升血液。
右键对他人注射。]],
		MODE_ETG = "eTG 再生剂",
	},
	["en"] = {
		PRINT_NAME = "Инъектор eTG-change",
		INSTRUCTIONS = [[Мощный стимулятор для процессов регенерации. Используется для быстрого восстановления солдата после ранения или во время транспортировки тяжелораненых.
Восстанавливает почти все органы, если они не полностью повреждены.
Восстановление органов стоит 2 л крови.
ПКМ — ввести другому.]],
		MODE_ETG = "Инъектор eTG-change",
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
	self.modeNames[1] = L("MODE_ETG")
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

-- ====== eTG 药效参数 ======
local SETG_DURATION = 20
local SETG_BLOOD_COST = 2000
local SETG_BLOOD_DRAIN_RATE = SETG_BLOOD_COST / SETG_DURATION
local SETG_ORGAN_HEAL_RATE = 0.05
local SETG_VITAL_ORGAN_HEAL_RATE = 0.03
local SETG_BRAIN_HEAL_RATE = 0.02
local SETG_MAX_BRAIN_DAMAGE = 0.6
local SETG_VITAL_DAMAGE_THRESHOLD = 1.0

local setgActive = {}

if SERVER then
	timer.Create("SETGEffectThink", 1, 0, function()
		local curTime = CurTime()
		for ent, data in pairs(setgActive) do
			if not IsValid(ent) or not ent.organism then
				setgActive[ent] = nil
				continue
			end

			local org = ent.organism

			if curTime >= data.expireTime then
				setgActive[ent] = nil
				continue
			end

			org.blood = math.max(org.blood - data.bloodDrainRate, 0)

			org.stomach = math.max(org.stomach - SETG_ORGAN_HEAL_RATE, 0)
			org.intestines = math.max(org.intestines - SETG_ORGAN_HEAL_RATE, 0)
			org.liver = math.max(org.liver - SETG_ORGAN_HEAL_RATE, 0)

			if org.heart < SETG_VITAL_DAMAGE_THRESHOLD then
				org.heart = math.max(org.heart - SETG_VITAL_ORGAN_HEAL_RATE, 0)
			end

			if org.lungsR[1] < SETG_VITAL_DAMAGE_THRESHOLD then
				org.lungsR[1] = math.max(org.lungsR[1] - SETG_VITAL_ORGAN_HEAL_RATE, 0)
			end
			if org.lungsL[1] < SETG_VITAL_DAMAGE_THRESHOLD then
				org.lungsL[1] = math.max(org.lungsL[1] - SETG_VITAL_ORGAN_HEAL_RATE, 0)
			end

			if org.trachea < SETG_VITAL_DAMAGE_THRESHOLD then
				org.trachea = math.max(org.trachea - SETG_VITAL_ORGAN_HEAL_RATE, 0)
			end

			if org.brain < SETG_VITAL_DAMAGE_THRESHOLD then
				org.brain = math.max(org.brain - SETG_BRAIN_HEAL_RATE, 0)
			end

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

		local victim = org.owner
		local victimDeaths = victim:Deaths()

		local owner = self:GetOwner()
		if ent == hg.GetCurrentCharacter(owner) and hg_healanims:GetBool() then
			self:SetHolding(math.min(self:GetHolding() + 4, 100))
			if self:GetHolding() < 100 then return end
		end

		local entOwner = IsValid(org.owner.FakeRagdoll) and org.owner.FakeRagdoll or org.owner
		entOwner:EmitSound("weapons/eft/item_injector_02_injection.wav", 60, math.random(95, 105))
		
		if org.seizureActive then
			org.seizureEnd = math.max(org.seizureEnd or 0, CurTime() + 16)
			net.Start("rem_midazolam_seizure")
			net.Send(victim)

			timer.Simple(15, function()
				if not IsValid(victim) or not victim:Alive() or victim:Deaths() ~= victimDeaths or victim.organism ~= org then return end
				if hg.organism.StopSeizure then hg.organism.StopSeizure(victim, org) end
				org.seizure = 0
				org.seizureActive = false
				org.seizureStart = 0
				org.seizureEnd = 0
				org.nextSeizureSpasm = 0
				org.consciousness = 0
				victim.fakecd = 0
				victim.fullsend = true
				if hg.send_organism then hg.send_organism(org, victim) end
			end)
		else
			org.seizure = 0
		end

		self.modeValues[1] = 0

		if self.poisoned2 then
			org.poison4 = CurTime()
			self.poisoned2 = nil
		end

		if IsValid(ent) and ent.organism then
			local targetOrg = ent.organism
			local canApply = true

			if targetOrg.brain >= SETG_MAX_BRAIN_DAMAGE then
				canApply = false
			end

			if canApply then
				if setgActive[ent] then
					setgActive[ent] = nil
				end

				local bloodDrainRate = SETG_BLOOD_COST / SETG_DURATION

				setgActive[ent] = {
					expireTime = CurTime() + SETG_DURATION,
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
	
	hook.Add("Org Clear", "ETG_EffectCleanup", function(org)
		local ent = org.owner
		if not ent then return end
	
		if setgActive[ent] then
			setgActive[ent] = nil
		end
	end)
end

if CLIENT then
	local midazolamSnd

	net.Receive("rem_midazolam_seizure", function()
		if REM_MidazolamSeizureFade then REM_MidazolamSeizureFade(15) end

		if IsValid(midazolamSnd) then midazolamSnd:Stop() end
		midazolamSnd = CreateSound(LocalPlayer(), "rem_youarebetteroffdead.mp3")
		midazolamSnd:PlayEx(0, 100)
		midazolamSnd:ChangeVolume(1, 15)

		LocalPlayer():ScreenFade(SCREENFADE.OUT, Color(255, 255, 255, 255), 15, 1)
	end)
end