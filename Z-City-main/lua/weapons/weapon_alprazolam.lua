if SERVER then AddCSLuaFile() end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Алпразолам"
SWEP.Instructions = [[Алпразолам помогает в стрессовых ситуациях, снижает панику и адреналин. Очень полезен в бою при определённых дозах. ПКМ — ввести другому.]]
SWEP.Category = "IEM: медицина — таблетки"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.HoldType = "slam"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/suetafrontieres/medkit/omega4d2/alprazolam.mdl"

if CLIENT then
	SWEP.WepSelectIcon = Material("alprazolam.png")
	SWEP.IconOverride = "entities/weapon_alprazolam.png"
    SWEP.BounceWeaponIcon = false
end

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(2.9, -1.6, -0.5)
SWEP.offsetAng = Angle(160, 10, -5)
SWEP.modeNames = {
    [1] = "Alprazolam"
}

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "阿普唑仑",
		INSTRUCTIONS = [[阿普唑仑可在紧张情况下提供帮助，能减少恐慌和肾上腺素。
在战斗中以适当剂量服用非常有用。
右键对他人使用。]],
		MODE_ALPRAZOLAM = "阿普唑仑",
	},
	["en"] = {
		PRINT_NAME = "Алпразолам",
		INSTRUCTIONS = [[Алпразолам помогает в стрессовых ситуациях, снижает панику и адреналин. Очень полезен в бою при определённых дозах. ПКМ — ввести другому.]],
		MODE_ALPRAZOLAM = "Алпразолам",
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
	-- 更新模式名称（只有一个模式）
	self.modeNames[1] = L("MODE_ALPRAZOLAM")
end

function SWEP:InitializeAdd()
	self:SetHold(self.HoldType)
	self.modeValues = { [1] = 4 }
	self.CurrentLang = ""
	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
end

SWEP.modeValuesdef = {
    [1] = {4,false}
}

SWEP.DeploySnd = "snd_jack_hmcd_pillsbounce.wav"
SWEP.FallSnd = "snd_jack_hmcd_pillsbounce.wav"

SWEP.showstats = true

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

		local owner = self:GetOwner()
		if ent == hg.GetCurrentCharacter(owner) and hg_healanims:GetBool() then
			self:SetHolding(math.min(self:GetHolding() + 4, 100))

			if self:GetHolding() < 100 then return end
		end

		if self.NextActionTime and self.NextActionTime > CurTime() then return end
        local entOwner = IsValid(owner.FakeRagdoll) and owner.FakeRagdoll or owner
        entOwner:EmitSound("snd_jack_hmcd_pillsuse.wav", 60, math.random(95, 105))

        org.adrenalineAdd = math.Approach(org.adrenalineAdd, -4, 1 * 2)
		org.wantToVomit = math.min(org.wantToVomit + 0.1, 1.01)

		if (org.depressionadd or 0) > 0 then
			org.depressionadd = 0
		end
        org.panicattackadd = math.max((org.panicattackadd or 0) - 0.4, 0)
        org.panicattack = math.max((org.panicattackadd or 0) - 0.25, 0)
		org.nextPanicHeartRoll = 0

        self.modeValues[1] = self.modeValues[1] - 1
		self.NextActionTime = CurTime() + 1

        if self.modeValues[1] == 0 then
            owner:SelectWeapon("weapon_hands_sh")
			self:SpawnGarbage(nil, nil, "snd_jack_hmcd_foodbounce.wav", nil, "01")
            self:Remove()
        end
    end
end