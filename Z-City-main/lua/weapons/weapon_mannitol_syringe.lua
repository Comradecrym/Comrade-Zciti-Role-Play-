if SERVER then AddCSLuaFile() end

-- 客户端创建语言ConVar
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Шприц с маннитолом"
SWEP.Instructions = [[Маннитол вводится внутривенно, чтобы снизить острое повышение внутричерепного давления до тех пор, пока не будет проведено более определённое лечение, например после черепно-мозговой травмы. Хотя инъекции маннитола являются основным средством при высоком давлении в черепе после тяжёлой травмы мозга, как первая линия лечения он не лучше гипертонического раствора. В случаях, устойчивых к лечению, лучше работает гипертонический раствор. Внутриартериальные вливания маннитола могут временно открыть гематоэнцефалический барьер, разрушая плотные контакты. ПКМ — ввести другому.]]
SWEP.Category = "IEM: медицина — инъекторы"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.HoldType = "normal"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/morphine_syrette/morphine.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("vgui/icons/ico_manitol.png")
	SWEP.IconOverride = "vgui/icons/ico_manitol.png"
	SWEP.BounceWeaponIcon = false
end
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 5
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(4, -1.5, 0)
SWEP.offsetAng = Angle(-30, 20, 180)
SWEP.Color = Color(137, 207, 240)
SWEP.modes = 1
SWEP.modeNames = {
	[1] = "mannitol"
}

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "甘露醇注射器",
		INSTRUCTIONS = [[甘露醇用于静脉注射，以降低急性颅内压，直至可以采取更明确的治疗，例如头部创伤后。虽然甘露醇注射液是治疗严重脑损伤后颅内高压的主要手段，但作为一线治疗，它并不优于高渗盐水。在难治性病例中，高渗盐水效果更好。动脉内输注甘露醇可通过破坏紧密连接暂时打开血脑屏障。
右键对他人注射。]],
		MODE_MANNITOL = "甘露醇",
	},
	["en"] = {
		PRINT_NAME = "Шприц с маннитолом",
		INSTRUCTIONS = [[Маннитол вводится внутривенно, чтобы снизить острое повышение внутричерепного давления до тех пор, пока не будет проведено более определённое лечение, например после черепно-мозговой травмы. Хотя инъекции маннитола являются основным средством при высоком давлении в черепе после тяжёлой травмы мозга, как первая линия лечения он не лучше гипертонического раствора. В случаях, устойчивых к лечению, лучше работает гипертонический раствор. Внутриартериальные вливания маннитола могут временно открыть гематоэнцефалический барьер, разрушая плотные контакты. ПКМ — ввести другому.]],
		MODE_MANNITOL = "Шприц с маннитолом",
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
	self.modeNames[1] = L("MODE_MANNITOL")
end

SWEP.DeploySnd = ""
SWEP.HolsterSnd = ""

function SWEP:InitializeAdd()
	self:SetHold(self.HoldType)
	self.CurrentLang = ""
	self.modeValues = {
		[1] = 1,
	}
	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
end

SWEP.ofsV = Vector(0,8,-3)
SWEP.ofsA = Angle(-90,-90,90)
SWEP.modeValuesdef = {
	[1] = {1, true},
}

SWEP.showstats = true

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

sound.Add({
	name = "pshiksnd",
	channel = CHAN_AUTO,
	volume = 0.02,
	level = 65,
	pitch = {5555, 5555},
	sound = "snd_jack_sss.wav",
})

function SWEP:OwnerChanged()
	local owner = self:GetOwner()
	if IsValid(owner) and owner:IsNPC() then
		self:SpawnGarbage(nil, nil, nil, self.Color, nil)
		self:NPCHeal(owner, 0.3, "snd_jack_hmcd_needleprick.wav")
	end
end

if SERVER then
	function SWEP:Heal(ent, mode)
		if ent:IsNPC() then
			self:SpawnGarbage(nil, nil, nil, self.Color, nil)
			self:NPCHeal(ent, 0.3, "snd_jack_hmcd_needleprick.wav")
			return
		end

		local org = ent.organism
		if not org then return end

		if self.modeValues[1] <= 0 then return end

		local owner = self:GetOwner()
		if ent == hg.GetCurrentCharacter(owner) and hg_healanims:GetBool() then
			self:SetHolding(math.Clamp(self:GetHolding() + 100, 0, 50))
		end

		local entOwner = IsValid(owner.FakeRagdoll) and owner.FakeRagdoll or owner

		local injected = math.min(FrameTime() * 0.5, self.modeValues[1] * 2)
		org.mannitol = math.min(org.mannitol + injected, 4)
		self.modeValues[1] = math.max(self.modeValues[1] - injected, 0)

		owner.injectedinto = owner.injectedinto or {}
		owner.injectedinto[org.owner] = owner.injectedinto[org.owner] or 0
		owner.injectedinto[org.owner] = owner.injectedinto[org.owner] + injected

		if owner.injectedinto[org.owner] > 1 and injected > 0 then
			local dmgInfo = DamageInfo()
			dmgInfo:SetAttacker(owner)
			hook.Run("HomigradDamage", org.owner, dmgInfo, HITGROUP_RIGHTARM, hg.GetCurrentCharacter(org.owner), injected * (zb and zb.MaximumHarm or 1))
		end

		if self.poisoned2 then
			org.poison4 = CurTime()
			self.poisoned2 = nil
		end

		if self.modeValues[1] != 0 then
			entOwner:EmitSound("pshiksnd")
		end

		if self.modeValues[1] == 0 then
			owner:SelectWeapon("weapon_hands_sh")
			self:SpawnGarbage(nil, nil, nil, self.Color, nil)
			self:Remove()
		end
	end
end