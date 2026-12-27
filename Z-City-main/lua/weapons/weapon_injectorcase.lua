if SERVER then AddCSLuaFile() end

-- 客户端语言ConVar
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Футляр для инъектора"
SWEP.Instructions = [[Футляр для хранения инъекторов, стимуляторов и других специализированных препаратов.
ПКМ — применить на другом,
R — сменить режим использования.]]
SWEP.Category = "IEM: медицина — инъекторы"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.HoldType = "slam"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/tfa_ins2/upgrades/phy_optic_eotech.mdl"
SWEP.Model = "models/weapons/sweps/eft/injector/item_container_injectorcase.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("injectorcase.png")
	SWEP.IconOverride = "entities/weapon_eft_injectorcase.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(4.7, -1.75, -1)
SWEP.offsetAng = Angle(90, -70, 90)
SWEP.modes = 7
SWEP.modeNames = {
	[1] = "morphine",
	[2] = "adrenaline",
	[3] = "mannitol",
	[4] = "sj1 combat stimulant",
	[5] = "eTG change",
	[6] = "zagustin",
	[7] = "propital",
}
SWEP.ofsV = Vector(-2,-10,8)
SWEP.ofsA = Angle(90,-90,90)

-- ==================== 多语言系统 ====================
SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "注射器盒",
		INSTRUCTIONS = [[用于存放注射器、兴奋剂和其他专用药物的容器。
右键对他人使用，
R键切换使用模式。]],
		MODE_MORPHINE = "吗啡",
		MODE_ADRENALINE = "肾上腺素",
		MODE_MANNITOL = "甘露醇",
		MODE_SJ1_COMBAT_STIMULANT = "SJ1 战斗兴奋剂",
		MODE_ETG_CHANGE = "eTG-change 细胞再生剂",
		MODE_ZAGUSTIN = "Zagustin 止血剂",
		MODE_PROPITAL = "Propital 复合药",
		REFILL_NOTHING = "没有可补充的物品！",
		NO_MORPHINE_LEFT = "吗啡已用完！",
		NO_ADRENALINE_LEFT = "肾上腺素已用完！",
		NO_MANNITOL_LEFT = "甘露醇已用完！",
		NO_SJ1_LEFT = "SJ1 已用完！",
		NO_ETG_LEFT = "eTG 已用完！",
		NO_ZAGUSTIN_LEFT = "Zagustin 已用完！",
		NO_PROPITAL_LEFT = "Propital 已用完！",
		TAKE_MORPHINE = "取出吗啡",
		TAKE_ADRENALINE = "取出肾上腺素",
		TAKE_MANNITOL = "取出甘露醇",
		TAKE_SJ1 = "取出 SJ1",
		TAKE_ETG = "取出 eTG",
		TAKE_ZAGUSTIN = "取出 Zagustin",
		TAKE_PROPITAL = "取出 Propital",
		REFILL_INJECTOR = "补充注射器盒",
		INJECTOR_OPTIONS = "注射器盒选项",
	},
	["en"] = {
		PRINT_NAME = "Футляр для инъектора",
		INSTRUCTIONS = [[Футляр для хранения инъекторов, стимуляторов и других специализированных препаратов.
ПКМ — применить на другом,
R — сменить режим использования.]],
		MODE_MORPHINE = "Футляр для инъектора",
		MODE_ADRENALINE = "Футляр для инъектора",
		MODE_MANNITOL = "Футляр для инъектора",
		MODE_SJ1_COMBAT_STIMULAN = "Футляр для инъектора",
		MODE_ETG_CHANGE = "Футляр для инъектора",
		MODE_ZAGUSTIN = "Футляр для инъектора",
		MODE_PROPITAL = "Футляр для инъектора",
		REFILL_NOTHING = "Нечего пополнять!",
		NO_MORPHINE_LEFT = "Морфина не осталось!",
		NO_ADRENALINE_LEFT = "Адреналина не осталось!",
		NO_MANNITOL_LEFT = "Маннитола не осталось!",
		NO_SJ1_LEFT = "SJ1 не осталось!",
		NO_ETG_LEFT = "eTG не осталось!",
		NO_ZAGUSTIN_LEFT = "Zagustin не осталось!",
		NO_PROPITAL_LEFT = "Пропиталя не осталось!",
		TAKE_MORPHINE = "Take Morphine",
		TAKE_ADRENALINE = "Take Adrenaline",
		TAKE_MANNITOL = "Take Mannitol",
		TAKE_SJ1 = "Take SJ1",
		TAKE_ETG = "Take eTG",
		TAKE_ZAGUSTIN = "Take Zagustin",
		TAKE_PROPITAL = "Take Propital",
		REFILL_INJECTOR = "Refill Injector Case",
		INJECTOR_OPTIONS = "Injector Options",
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
end

function SWEP:InitializeAdd()
	self:SetHold(self.HoldType)
	self.NextActionTime = 0
	self.CurrentLang = ""
	self.modeValues = {
		[1] = 2,
		[2] = 2,
		[3] = 2,
		[4] = 1,
		[5] = 1,
		[6] = 1,
		[7] = 1,
	}

	local owner = self:GetOwner()
	if IsValid(owner) then self:UpdateLang(owner) end
end

SWEP.modeValuesdef = {
	[1] = {2,false},
	[2] = {2,false},
	[3] = {2,false},
	[4] = {1,false},
	[5] = {1,false},
	[6] = {1,false},
	[7] = {1,false},
}
SWEP.ShouldDeleteOnFullUse = true

SWEP.DeploySnd = "weapons/eft/item_medkit_salewa_00_draw.wav"

local math = math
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
	if self.BaseClass and self.BaseClass.Deploy then result = self.BaseClass.Deploy(self) end
	local owner = self:GetOwner()
	if IsValid(owner) then self:UpdateLang(owner) end
	return result
end

local lang1, lang2 = Angle(0, -10, 0), Angle(0, 10, 0)
function SWEP:Animation()
	local owner = self:GetOwner()
	if (owner.zmanipstart ~= nil and not owner.organism.larmamputated) then return end
	local aimvec = owner:GetAimVector()
	if not aimvec then return end
	local hold = self:GetHolding()
	local ducking = owner:IsFlagSet(FL_ANIMDUCKING)
    self:BoneSet("r_upperarm", vector_origin, Angle(30 - hold / 5, -30 + hold / 2 + 20 * aimvec[3] * (ducking and -3 or -1), 5 - hold / 4))
    self:BoneSet("r_forearm", vector_origin, Angle(hold / 25, -hold / 2.5, 35 -hold / 1.4))
    self:BoneSet("l_upperarm", vector_origin, lang1)
    self:BoneSet("l_forearm", vector_origin, lang2)
end

-- Zagustin / eTG 效果相关（保持不变，只翻译提示）
local ZAGUSTIN_DURATION = 60
local ZAGUSTIN_BLEED_MUL = 0.15
local ZAGUSTIN_HEART_DAMAGE = 0.1
local zagustinActive = {}

local ETG_DURATION = 20
local ETG_BLOOD_COST = 2000
local ETG_BLOOD_DRAIN_RATE = ETG_BLOOD_COST / ETG_DURATION
local ETG_ORGAN_HEAL_RATE = 0.05
local ETG_VITAL_ORGAN_HEAL_RATE = 0.03
local ETG_BRAIN_HEAL_RATE = 0.02
local ETG_MAX_BRAIN_DAMAGE = 0.6
local ETG_VITAL_DAMAGE_THRESHOLD = 1.0
local etgActive = {}

local injectorRefillMeds = {
	{mode = 1, weapons = {"weapon_morphine_injector"}},
	{mode = 2, weapons = {"weapon_adrenaline", "weapon_adrenaline_injector"}},
	{mode = 3, weapons = {"weapon_mannitol"}},
	{mode = 4, weapons = {"weapon_sj1"}},
	{mode = 5, weapons = {"weapon_etg"}},
	{mode = 6, weapons = {"weapon_zagus"}},
	{mode = 7, weapons = {"weapon_propital"}},
}

if SERVER then
	timer.Create("ZagustinEffectThink", 1, 0, function()
		local curTime = CurTime()
		for ent, data in pairs(zagustinActive) do
			if not IsValid(ent) or not ent.organism then
				if IsValid(ent) then ent:SetNW2Float("zagustin_expire", 0) end
				zagustinActive[ent] = nil
				continue
			end
			local org = ent.organism
			if org and data.heartDamageRate then
				org.heart = math.min(org.heart + data.heartDamageRate, 1)
			end
			if curTime >= data.expireTime then
				local org = ent.organism
				if org then org.bleedingmul = data.originalMul end
				ent:SetNW2Float("zagustin_expire", 0)
				zagustinActive[ent] = nil
			end
		end
	end)

	timer.Create("ETGEffectThink", 1, 0, function()
		local curTime = CurTime()
		for ent, data in pairs(etgActive) do
			if not IsValid(ent) or not ent.organism then
				etgActive[ent] = nil
				continue
			end
			local org = ent.organism
			if curTime >= data.expireTime then
				etgActive[ent] = nil
				continue
			end
			org.blood = math.max(org.blood - data.bloodDrainRate, 0)
			org.stomach = math.max(org.stomach - ETG_ORGAN_HEAL_RATE, 0)
			org.intestines = math.max(org.intestines - ETG_ORGAN_HEAL_RATE, 0)
			org.liver = math.max(org.liver - ETG_ORGAN_HEAL_RATE, 0)
			if org.heart < ETG_VITAL_DAMAGE_THRESHOLD then
				org.heart = math.max(org.heart - ETG_VITAL_ORGAN_HEAL_RATE, 0)
			end
			if org.lungsR[1] < ETG_VITAL_DAMAGE_THRESHOLD then
				org.lungsR[1] = math.max(org.lungsR[1] - ETG_VITAL_ORGAN_HEAL_RATE, 0)
			end
			if org.lungsL[1] < ETG_VITAL_DAMAGE_THRESHOLD then
				org.lungsL[1] = math.max(org.lungsL[1] - ETG_VITAL_ORGAN_HEAL_RATE, 0)
			end
			if org.trachea < ETG_VITAL_DAMAGE_THRESHOLD then
				org.trachea = math.max(org.trachea - ETG_VITAL_ORGAN_HEAL_RATE, 0)
			end
			if org.brain < ETG_VITAL_DAMAGE_THRESHOLD then
				org.brain = math.max(org.brain - ETG_BRAIN_HEAL_RATE, 0)
			end
			org.owner.fullsend = true
			hg.send_bareinfo(org)
			if IsValid(ent) and ent:IsPlayer() and ent:Alive() then
				hg.send_organism(org, ent)
			end
		end
	end)

	function SWEP:Heal(ent, mode, bone)
		if self.NextActionTime and self.NextActionTime > CurTime() then return end
		local org = ent.organism
		if not org then return end

		local victim = org.owner
		local victimDeaths = victim:Deaths()

		local owner = self:GetOwner()
		if ent == hg.GetCurrentCharacter(owner) and hg_healanims:GetBool() then
			self:SetHolding(math.min(self:GetHolding() + 50, 100))
			if self:GetHolding() < 100 then return end
		end

		local entOwner = IsValid(owner.FakeRagdoll) and owner.FakeRagdoll or owner

		if self.mode == 1 then
			if self.modeValues[1] <= 0 then return end
			if self.NextActionTime and self.NextActionTime > CurTime() then return end
			org.analgesiaAdd = math.min(org.analgesiaAdd + 1, 4)
			org.temperature = math.max(org.temperature - 1, 34)
			self.modeValues[1] = self.modeValues[1] - 1
			if self.poisoned2 then
				org.poison4 = CurTime()
				self.poisoned2 = nil
			end
			self.NextActionTime = CurTime() + 1
			entOwner:EmitSound("weapons/eft/item_injector_02_injection.wav", 60, math.random(95, 105))
		elseif self.mode == 2 then
			if self.modeValues[2] <= 0 then return end
			org.adrenalineAdd = math.Approach(org.adrenalineAdd, 4, 1 * 4)
			if self.poisoned2 then
				org.poison4 = CurTime()
				self.poisoned2 = nil
			end
			self.modeValues[2] = self.modeValues[2] - 1
			self.NextActionTime = CurTime() + 1
			entOwner:EmitSound("weapons/eft/item_injector_02_injection.wav", 60, math.random(95, 105))
		elseif self.mode == 3 then
			if self.modeValues[3] <= 0 then return end
			if self.NextActionTime and self.NextActionTime > CurTime() then return end
			org.mannitol = math.Approach(org.mannitol, 4, 1 * 2)
			if self.poisoned2 then
				org.poison4 = CurTime()
				self.poisoned2 = nil
			end
			self.modeValues[3] = self.modeValues[3] - 1
			self.NextActionTime = CurTime() + 1
			entOwner:EmitSound("snd_jack_hmcd_needleprick.wav", 60, math.random(95, 105))
		elseif self.mode == 4 then
			if self.modeValues[4] <= 0 then return end
			if self.NextActionTime and self.NextActionTime > CurTime() then return end
			org.adrenalineAdd = math.Approach(org.adrenalineAdd, -4, self.modeValues[1] * 4)
			org.analgesiaAdd = math.min(org.analgesiaAdd + 0.5, 4)
			org.temperature = math.max(org.temperature - 0.5, 36)
			if (org.depressionadd or 0) > 0 then
				org.depressionadd = 0
			end
			org.depression = math.max((org.depression or 0) - 0.5, 0)
			org.panicattackadd = 0
			org.panicattack = 0
			org.nextPanicHeartRoll = 0
			org.panicattackActive  = false
			if self.poisoned2 then
				org.poison4 = CurTime()
				self.poisoned2 = nil
			end
			self.modeValues[4] = self.modeValues[4] - 1 
			self.NextActionTime = CurTime() + 1
			entOwner:EmitSound("weapons/eft/item_injector_02_injection.wav", 60, math.random(95, 105))
		elseif self.mode == 5 then
			if self.modeValues[5] <= 0 then return end
			if self.NextActionTime and self.NextActionTime > CurTime() then return end
			if self.poisoned2 then
				org.poison4 = CurTime()
				self.poisoned2 = nil
			end
			if IsValid(ent) and ent.organism then
				local targetOrg = ent.organism
				local canApply = true
				if targetOrg.brain >= ETG_MAX_BRAIN_DAMAGE then
					canApply = false
				end
				if canApply then
					if etgActive[ent] then etgActive[ent] = nil end
					local bloodDrainRate = ETG_BLOOD_COST / ETG_DURATION
					etgActive[ent] = {
						expireTime = CurTime() + ETG_DURATION,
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
			end
			self.modeValues[5] = self.modeValues[5] - 1
			self.NextActionTime = CurTime() + 1
			entOwner:EmitSound("weapons/eft/item_injector_02_injection.wav", 60, math.random(95, 105))
		elseif self.mode == 6 then
			if self.modeValues[6] <= 0 then return end
			if self.NextActionTime and self.NextActionTime > CurTime() then return end
			if IsValid(ent) and ent.organism then
				local targetOrg = ent.organism
				if zagustinActive[ent] then
					targetOrg.bleedingmul = zagustinActive[ent].originalMul
				end
				local originalMul = targetOrg.bleedingmul or 1
				targetOrg.bleedingmul = ZAGUSTIN_BLEED_MUL
				local heartDamageRate = ZAGUSTIN_HEART_DAMAGE / ZAGUSTIN_DURATION
				local expireTime = CurTime() + ZAGUSTIN_DURATION
				zagustinActive[ent] = {
					expireTime = expireTime,
					originalMul = originalMul,
					heartDamageRate = heartDamageRate,
				}
				ent:SetNW2Float("zagustin_expire", expireTime)
			end
			if self.poisoned2 then
				org.poison4 = CurTime()
				self.poisoned2 = nil
			end
			self.modeValues[6] = self.modeValues[6] - 1
			self.NextActionTime = CurTime() + 1
			entOwner:EmitSound("weapons/eft/item_injector_02_injection.wav", 60, math.random(95, 105))
		elseif self.mode == 7 then
			if self.modeValues[7] <= 0 then return end
			if self.NextActionTime and self.NextActionTime > CurTime() then return end
			org.adrenalineAdd = math.Approach(org.adrenalineAdd, 4, self.modeValues[1] * 4)
			org.mannitol = math.Approach(org.mannitol, 4, self.modeValues[1] * 2)
			org.analgesiaAdd = math.min(org.analgesiaAdd + 1, 4)
			org.temperature = math.max(org.temperature - 1, 36)
			org.thiamine = math.min(org.thiamine + 1, 1)
			org.satiety = org.satiety + 100
			if (org.depressionadd or 0) > 0 then
				org.depressionadd = 0
			end
			org.depression = math.max((org.depression or 0) - 0.35, 0)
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
			end
			if self.poisoned2 then
				org.poison4 = CurTime()
				self.poisoned2 = nil
			end
			self.modeValues[7] = self.modeValues[7] - 1
			self.NextActionTime = CurTime() + 1
			entOwner:EmitSound("weapons/eft/item_injector_02_injection.wav", 60, math.random(95, 105))
		end

		if self.net_cooldown2 < CurTime() then
			self:SetNetVar("modeValues", self.modeValues)
			self.net_cooldown2 = CurTime() + 0.1
		end
	end

	hook.Add("Org Clear", "InjectorCase_ZagustinETG_Cleanup", function(org)
		local ent = org.owner
		if not ent then return end
		if zagustinActive[ent] then
			if org.bleedingmul then org.bleedingmul = zagustinActive[ent].originalMul end
			if IsValid(ent) then ent:SetNW2Float("zagustin_expire", 0) end
			zagustinActive[ent] = nil
		end
		if etgActive[ent] then
			etgActive[ent] = nil
		end
	end)

	-- ========== 取出/补充命令（已翻译） ==========
	local function getCaseAndTr(ply, key, ...)
		local case = ply:GetWeapon("weapon_injectorcase")
		if not IsValid(case) then return key end
		return case:Tr(ply, key, ...)
	end

	local function dropOrGive(ply, class, amount, modeKey, case)
		case.modeValues[modeKey] = (case.modeValues[modeKey] or 0) - amount
		if case.SetNetVar then case:SetNetVar("modeValues", case.modeValues) end
		local hasSame = ply:HasWeapon(class)
		if hasSame then
			local ent = ents.Create(class)
			if IsValid(ent) then
				local dropPos = ply:EyePos() + ply:GetForward() * 30 + Vector(0, 0, -10)
				ent:SetPos(dropPos)
				ent:SetAngles(AngleRand(-180, 180))
				ent:Spawn()
				ent:Activate()
				ent.modeValues = {[1] = amount}
				if ent.SetNetVar then ent:SetNetVar("modeValues", ent.modeValues) end
				local phys = ent:GetPhysicsObject()
				timer.Simple(1.5, function() if IsValid(ent) then ent.IsSpawned = true end end)
				if IsValid(phys) then
					phys:SetVelocity(ply:GetForward() * 150 + Vector(0, 0, 50) + VectorRand(-20, 20))
					phys:AddAngleVelocity(VectorRand(-200, 200))
				end
			end
		else
			local wep = ply:Give(class)
			if IsValid(wep) then
				wep.modeValues = {[1] = amount}
				if wep.SetNetVar then wep:SetNetVar("modeValues", wep.modeValues) end
			end
		end
	end

	concommand.Add("hg_injectorcase_take_morphine", function(ply)
		local case = ply:GetWeapon("weapon_injectorcase")
		if not IsValid(case) or not case.modeValues then return end
		local L = function(key, ...) return getCaseAndTr(ply, key, ...) end
		if (case.modeValues[1] or 0) <= 0 then ply:ChatPrint(L("NO_MORPHINE_LEFT")) return end
		dropOrGive(ply, "weapon_morphine_injector", 1, 1, case)
		ply:EmitSound("weapons/eft/item_injector_00_draw.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_injectorcase_take_adrenaline", function(ply)
		local case = ply:GetWeapon("weapon_injectorcase")
		if not IsValid(case) or not case.modeValues then return end
		local L = function(key, ...) return getCaseAndTr(ply, key, ...) end
		if (case.modeValues[2] or 0) <= 0 then ply:ChatPrint(L("NO_ADRENALINE_LEFT")) return end
		dropOrGive(ply, "weapon_adrenaline_injector", 1, 2, case)
		ply:EmitSound("weapons/eft/item_injector_00_draw.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_injectorcase_take_mannitol", function(ply)
		local case = ply:GetWeapon("weapon_injectorcase")
		if not IsValid(case) or not case.modeValues then return end
		local L = function(key, ...) return getCaseAndTr(ply, key, ...) end
		if (case.modeValues[3] or 0) <= 0 then ply:ChatPrint(L("NO_MANNITOL_LEFT")) return end
		dropOrGive(ply, "weapon_mannitol", 1, 3, case)
		ply:EmitSound("snd_jack_hmcd_needleprick.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_injectorcase_take_sj1", function(ply)
		local case = ply:GetWeapon("weapon_injectorcase")
		if not IsValid(case) or not case.modeValues then return end
		local L = function(key, ...) return getCaseAndTr(ply, key, ...) end
		if (case.modeValues[4] or 0) <= 0 then ply:ChatPrint(L("NO_SJ1_LEFT")) return end
		dropOrGive(ply, "weapon_sj1", 1, 4, case)
		ply:EmitSound("weapons/eft/item_injector_00_draw.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_injectorcase_take_etg", function(ply)
		local case = ply:GetWeapon("weapon_injectorcase")
		if not IsValid(case) or not case.modeValues then return end
		local L = function(key, ...) return getCaseAndTr(ply, key, ...) end
		if (case.modeValues[5] or 0) <= 0 then ply:ChatPrint(L("NO_ETG_LEFT")) return end
		dropOrGive(ply, "weapon_etg", 1, 5, case)
		ply:EmitSound("weapons/eft/item_injector_00_draw.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_injectorcase_take_zagustin", function(ply)
		local case = ply:GetWeapon("weapon_injectorcase")
		if not IsValid(case) or not case.modeValues then return end
		local L = function(key, ...) return getCaseAndTr(ply, key, ...) end
		if (case.modeValues[6] or 0) <= 0 then ply:ChatPrint(L("NO_ZAGUSTIN_LEFT")) return end
		dropOrGive(ply, "weapon_zagus", 1, 6, case)
		ply:EmitSound("weapons/eft/item_injector_00_draw.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_injectorcase_take_propital", function(ply)
		local case = ply:GetWeapon("weapon_injectorcase")
		if not IsValid(case) or not case.modeValues then return end
		local L = function(key, ...) return getCaseAndTr(ply, key, ...) end
		if (case.modeValues[7] or 0) <= 0 then ply:ChatPrint(L("NO_PROPITAL_LEFT")) return end
		dropOrGive(ply, "weapon_propital", 1, 7, case)
		ply:EmitSound("weapons/eft/item_injector_00_draw.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_injectorcase_refill_all", function(ply)
		local case = ply:GetWeapon("weapon_injectorcase")
		if not IsValid(case) then return end
		if not case.modeValues or not case.modeValuesdef then return end
		local L = function(key, ...) return getCaseAndTr(ply, key, ...) end
		local anythingRefilled = false
		for _, info in ipairs(injectorRefillMeds) do
			local max = case.modeValuesdef[info.mode][1]
			local current = case.modeValues[info.mode] or 0
			if current >= max then continue end
			local targetWep = nil
			for _, class in ipairs(info.weapons) do
				targetWep = ply:GetWeapon(class)
				if IsValid(targetWep) then break end
			end
			if IsValid(targetWep) then
				case.modeValues[info.mode] = current + 1
				ply:SelectWeapon("weapon_hands_sh")
				targetWep:Remove()
				anythingRefilled = true
			end
		end
		if anythingRefilled then
			if case.SetNetVar then case:SetNetVar("modeValues", case.modeValues) end
			ply:EmitSound("weapons/eft/item_medkit_salewa_00_draw.wav", 60, math.random(95, 105))
			ply:ViewPunch(Angle(-1, 0, 0))
		else
			ply:ChatPrint(L("REFILL_NOTHING"))
		end
	end)
end

if CLIENT then
	local function refillInjectorCase()
		RunConsoleCommand("hg_injectorcase_refill_all")
	end

	hook.Add("radialOptions","injectorcase_refill_all",function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local case = ply:GetWeapon("weapon_injectorcase")
		if not IsValid(case) or not case.modeValues or not case.modeValuesdef then return end
		local L = function(key, ...) return case:Tr(ply, key, ...) end
		local needsRefill = false
		for _, info in ipairs(injectorRefillMeds) do
			local max = case.modeValuesdef[info.mode][1]
			local current = case.modeValues[info.mode] or 0
			if current >= max then continue end
			for _, class in ipairs(info.weapons) do
				if ply:HasWeapon(class) then
					needsRefill = true
					break
				end
			end
			if needsRefill then break end
		end
		if needsRefill then
			local tbl = {refillInjectorCase, L("REFILL_INJECTOR")}
			hg.radialOptions[#hg.radialOptions + 1] = tbl
		end
	end)

	local function openInjectorMenu()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local case = ply:GetWeapon("weapon_injectorcase")
		if not IsValid(case) then return end
		local L = function(key, ...) return case:Tr(ply, key, ...) end

		local menuItems = {}
		if case.modeValues and (case.modeValues[1] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_injectorcase_take_morphine") end, L("TAKE_MORPHINE")})
		end
		if case.modeValues and (case.modeValues[2] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_injectorcase_take_adrenaline") end, L("TAKE_ADRENALINE")})
		end
		if case.modeValues and (case.modeValues[3] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_injectorcase_take_mannitol") end, L("TAKE_MANNITOL")})
		end
		if case.modeValues and (case.modeValues[4] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_injectorcase_take_sj1") end, L("TAKE_SJ1")})
		end
		if case.modeValues and (case.modeValues[5] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_injectorcase_take_etg") end, L("TAKE_ETG")})
		end
		if case.modeValues and (case.modeValues[6] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_injectorcase_take_zagustin") end, L("TAKE_ZAGUSTIN")})
		end
		if case.modeValues and (case.modeValues[7] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_injectorcase_take_propital") end, L("TAKE_PROPITAL")})
		end
		hg.CreateRadialMenu(menuItems)
	end

	local injectorTakeModes = {1,2,3,4,5,6,7}

	hook.Add("radialOptions","injectorcase_take_supplies",function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local activeWep = ply:GetActiveWeapon()
		if not IsValid(activeWep) or activeWep:GetClass() ~= "weapon_injectorcase" then return end
		local hasAnything = false
		for _, mode in ipairs(injectorTakeModes) do
			if activeWep.modeValues and (activeWep.modeValues[mode] or 0) > 0 then
				hasAnything = true
				break
			end
		end
		if not hasAnything then return end
		local L = function(key, ...) return activeWep:Tr(ply, key, ...) end
		local tbl = {
			[1] = function(mouseClick) openInjectorMenu() return -1 end,
			[2] = L("INJECTOR_OPTIONS")
		}
		hg.radialOptions[#hg.radialOptions + 1] = tbl
	end)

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