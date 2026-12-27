if SERVER then AddCSLuaFile() end

-- 客户端创建语言ConVar (带userinfo标记, 服务器可读取)
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Риталин"
SWEP.Instructions = [[Стимулятор на основе метилфенидата. Лечит черепно-мозговые травмы и неврологические повреждения.
Побочные эффекты включают сильную тошноту.
ПКМ — использовать на другом.]]
SWEP.Category = "IEM: медицина — таблетки"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.HoldType = "slam"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/suetafrontieres/medkit/omega4d2/ritalin.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("ritalin.png")
	SWEP.IconOverride = "entities/weapon_ritalin.png"
	SWEP.BounceWeaponIcon = false
end
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(2.8, -1.7, -0.5)
SWEP.offsetAng = Angle(-20, 70, -200)
SWEP.modes = 1
SWEP.modeNames = {
	[1] = "ritalin"
}

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "利他林",
		INSTRUCTIONS = [[哌甲酯兴奋剂。治疗脑创伤和神经损伤。
副作用包括极度恶心。
右键对他人使用。]],
		MODE_RITALIN = "利他林",
	},
	["en"] = {
		PRINT_NAME = "Риталин",
		INSTRUCTIONS = [[Стимулятор на основе метилфенидата. Лечит черепно-мозговые травмы и неврологические повреждения.
Побочные эффекты включают сильную тошноту.
ПКМ — использовать на другом.]],
		MODE_RITALIN = "Риталин",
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
	self.modeNames[1] = L("MODE_RITALIN")
end

function SWEP:InitializeAdd()
	self:SetHold(self.HoldType)
	self.CurrentLang = ""
	self.modeValues = {
		[1] = 2
	}
	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
end

SWEP.modeValuesdef = {
    [1] = {2,false}
}

SWEP.showstats = true

SWEP.DeploySnd = "snd_jack_hmcd_pillsbounce.wav"
SWEP.FallSnd = "snd_jack_hmcd_pillsbounce.wav"

local hg_healanims = ConVarExists("hg_healanims") and GetConVar("hg_healanims") or CreateConVar("hg_healanims", 0, FCVAR_REPLICATED + FCVAR_ARCHIVE, "Переключить анимации лечения/еды", 0, 1)

function SWEP:Think()
	self:SetBodyGroups("111")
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
		self:SpawnGarbage(nil, nil, "snd_jack_hmcd_foodbounce.wav", nil, "01")
		self:NPCHeal(owner, 0.1, "snd_jack_hmcd_pillsuse.wav")
	end
end

if SERVER then
	function SWEP:Heal(ent, mode)
		if ent:IsNPC() then
			self:SpawnGarbage(nil, nil, "snd_jack_hmcd_foodbounce.wav", nil, "01")
			self:NPCHeal(ent, 0.1, "snd_jack_hmcd_pillsuse.wav")
		end

		local org = ent.organism
		if not org then return end
		if !org.analgesiaAdd or !self.modeValues or !self.modeValues[1] then return end

		local victim = org.owner
		local victimDeaths = victim:Deaths()

		local owner = self:GetOwner()
		if ent == hg.GetCurrentCharacter(owner) and hg_healanims:GetBool() then
			self:SetHolding(math.min(self:GetHolding() + 4, 100))

			if self:GetHolding() < 100 then return end
		end

		if self.NextActionTime and self.NextActionTime > CurTime() then return end
		local entOwner = IsValid(owner.FakeRagdoll) and owner.FakeRagdoll or owner
		entOwner:EmitSound("snd_jack_hmcd_pillsuse.wav", 60, math.random(95, 105))

		org.mannitol = math.Approach(org.mannitol, 4, 1 * 1)
		org.wantToVomit = math.min(org.wantToVomit + 0.75, 1.01)
		org.consciousness = math.max((org.consciousness or 0.5) - 0.5, 0.1)
		org.immobilization = math.min((org.immobilization or 0) + 15, 30)
		org.shock = math.min((org.shock or 0) + 35, 70)

		if (org.depressionadd or 0) > 0 then
			org.depressionadd = 0
		end
		org.depression = math.max((org.depression or 0) - 0.15, 0)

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

        self.modeValues[1] = self.modeValues[1] - 1
		self.NextActionTime = CurTime() + 1

		if self.modeValues[1] == 0 then
			owner:SelectWeapon("weapon_hands_sh")
			self:SpawnGarbage(nil, nil, "snd_jack_hmcd_foodbounce.wav", nil, "01")
			self:Remove()
		end
		
		return true
	end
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