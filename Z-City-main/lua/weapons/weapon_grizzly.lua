if SERVER then AddCSLuaFile() end

-- 客户端创建语言ConVar (带userinfo标记, 服务器可读取)
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Медицинский набор Grizzly"
SWEP.Instructions = [[
Медицинский набор Sportsman Series Grizzly считается одним из лучших. Содержит всё необходимое для своевременной помощи в экстремальных условиях.
Бинты и транексамовая кислота рассчитаны на 4 человек.
Внутри восемь жгутов.
Внутри четыре морфина.
Внутри четыре декомпрессионные иглы.
Внутри четыре адреналина.
Внутри четыре маннитола для защиты мозга при серьёзных повреждениях.
ПКМ — применить на другом,
R — сменить режим использования.]]
SWEP.Category = "IEM: медицина — аптечки"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.HoldType = "normal"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/sweps/eft/grizzly/w_meds_grizzly.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("vgui/hud/vgui_grizzly")
	SWEP.IconOverride = "entities/weapon_eft_grizzly.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.NoHolster = false
SWEP.TwoHanded = true
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(12, -6.5, 4)
SWEP.offsetAng = Angle(0, 60, 240)
SWEP.modes = 7
SWEP.modeNames = {
	[1] = "bandaging",
	[2] = "morphine",
	[3] = "tranexamic acid",
	[4] = "tourniquet",
	[5] = "decompression needle",
	[6] = "mannitol",
	[7] = "adrenaline",
}
SWEP.ofsV = Vector(-2,-10,8)
SWEP.ofsA = Angle(90,-90,90)

SWEP.weaponInvCategory = 2

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "灰熊医疗包",
		INSTRUCTIONS = [[灰熊医疗包被认为是最好的急救包之一。它包含在极端条件下提供及时医疗护理所需的一切。
绷带和止血酸可供4人使用。
内含八条止血带。
内含四支吗啡。
内含四支减压针。
内含四支肾上腺素。
内含四支甘露醇，用于挽救严重脑损伤。
右键对他人使用
R键切换使用模式]],
		MODE_BANDAGING = "绷带",
		MODE_MORPHINE = "吗啡",
		MODE_TRANEXAMIC_ACID = "止血酸",
		MODE_TOURNIQUET = "止血带",
		MODE_DECOMPRESSION_NEEDLE = "减压针",
		MODE_MANNITOL = "甘露醇",
		MODE_ADRENALINE = "肾上腺素",
		REFILL_NOTHING = "没有可补充的物品！",
		NO_BANDAGES_LEFT = "绷带已用完！",
		NO_MORPHINE_LEFT = "吗啡已用完！",
		NO_TRANEXAMIC_ACID_LEFT = "止血酸已用完！",
		NO_TOURNIQUETS_LEFT = "止血带已用完！",
		NO_NEEDLES_LEFT = "减压针已用完！",
		NO_MANNITOL_SYRINGES_LEFT = "甘露醇注射器已用完！",
		NO_ADRENALINE_LEFT = "肾上腺素已用完！",
		TAKE_BANDAGE = "取出绷带",
		TAKE_MORPHINE = "取出吗啡",
		TAKE_TRANEXAMIC_ACID = "取出止血酸",
		TAKE_TOURNIQUET = "取出止血带",
		TAKE_NEEDLE = "取出减压针",
		TAKE_MANNITOL = "取出甘露醇注射器",
		TAKE_ADRENALINE = "取出肾上腺素",
		REFILL_GRIZZLY = "补充灰熊医疗包",
		GRIZZLY_OPTIONS = "灰熊医疗包选项",
	},
	["en"] = {
		PRINT_NAME = "Медицинский набор Grizzly",
		INSTRUCTIONS = [[
Медицинский набор Sportsman Series Grizzly считается одним из лучших. Содержит всё необходимое для своевременной помощи в экстремальных условиях.
Бинты и транексамовая кислота рассчитаны на 4 человек.
Внутри восемь жгутов.
Внутри четыре морфина.
Внутри четыре декомпрессионные иглы.
Внутри четыре адреналина.
Внутри четыре маннитола для защиты мозга при серьёзных повреждениях.
ПКМ — применить на другом,
R — сменить режим использования.]],
		MODE_BANDAGING = "Медицинский набор Grizzly",
		MODE_MORPHINE = "Медицинский набор Grizzly",
		MODE_TRANEXAMIC_ACID = "Медицинский набор Grizzly",
		MODE_TOURNIQUET = "Медицинский набор Grizzly",
		MODE_DECOMPRESSION_NEEDLE = "Медицинский набор Grizzly",
		MODE_MANNITOL = "Медицинский набор Grizzly",
		MODE_ADRENALINE = "Медицинский набор Grizzly",
		REFILL_NOTHING = "Nothing to refill!",
		NO_BANDAGES_LEFT = "No bandages left!",
		NO_MORPHINE_LEFT = "No morphine left!",
		NO_TRANEXAMIC_ACID_LEFT = "No tranexamic acid left!",
		NO_TOURNIQUETS_LEFT = "No tourniquets left!",
		NO_NEEDLES_LEFT = "No needles left!",
		NO_MANNITOL_SYRINGES_LEFT = "No mannitol syringes left!",
		NO_ADRENALINE_LEFT = "No adrenaline left!",
		TAKE_BANDAGE = "Take Bandage",
		TAKE_MORPHINE = "Take Morphine",
		TAKE_TRANEXAMIC_ACID = "Take Tranexamic Acid",
		TAKE_TOURNIQUET = "Take Tourniquet",
		TAKE_NEEDLE = "Take Needle",
		TAKE_MANNITOL = "Take Mannitol Syringe",
		TAKE_ADRENALINE = "Take Adrenaline",
		REFILL_GRIZZLY = "Refill Grizzly",
		GRIZZLY_OPTIONS = "Grizzly Options",
	}
}

-- 获取指定玩家的当前语言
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

-- 翻译函数
function SWEP:Tr(ply, key)
	local lang = self:GetLang(ply)
	local dict = self.Languages[lang] or self.Languages["en"]
	return dict[key] or key
end

-- 根据持有者语言动态更新 PrintName / Instructions
function SWEP:UpdateLang(ply)
	if not IsValid(ply) then return end
	local lang = self:GetLang(ply)
	if self.CurrentLang == lang then return end
	self.CurrentLang = lang

	local L = function(key) return self:Tr(ply, key) end
	self.PrintName = L("PRINT_NAME")
	self.Instructions = L("INSTRUCTIONS")
end

function SWEP:InitializeAdd()
	self:SetHold(self.HoldType)
	self.NextActionTime = 0
	self.CurrentLang = ""

	self.modeValues = {
		[1] = 1320,
		[2] = 4,
		[3] = 40,
		[4] = 8,
		[5] = 4,
		[6] = 4,
		[7] = 4,
	}

	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
end

SWEP.modeValuesdef = {
	[1] = {1320,true},
	[2] = {4,false},
	[3] = {40,true},
	[4] = {8,true},
	[5] = {4,false},
	[6] = {4,false},
	[7] = {4,false},
}
SWEP.ShouldDeleteOnFullUse = false

SWEP.DeploySnd = "weapons/eft/item_medkit_grizzly_00_draw.wav"

local math = math
local hg_healanims = ConVarExists("hg_healanims") and GetConVar("hg_healanims") or CreateConVar("hg_healanims", 0, FCVAR_REPLICATED + FCVAR_ARCHIVE, "Переключить анимации лечения/еды", 0, 1)

function SWEP:Think()
	-- 调用基类 Think（保持原有治疗动画、缩放等逻辑）
	if self.BaseClass and self.BaseClass.Think then
		self.BaseClass.Think(self)
	end

	-- 原有动画冷却逻辑（如未攻击时减少holding）
	local owner = self:GetOwner()
	if IsValid(owner) and not owner:KeyDown(IN_ATTACK) and hg_healanims:GetBool() then
		self:SetHolding(math.max(self:GetHolding() - 12, 0))
	end

	-- 每 0.5 秒检查一次语言变化，自动同步 PrintName / Instructions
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

	local hold = self:GetHolding()
	local ducking = owner:IsFlagSet(FL_ANIMDUCKING)

    self:BoneSet("r_upperarm", vector_origin, Angle(30 - hold / 5, -30 + hold / 2 + 20 * aimvec[3] * (ducking and -3 or -1), 5 - hold / 4))
    self:BoneSet("r_forearm", vector_origin, Angle(hold / 25, -hold / 2.5, 35 -hold / 1.4))

    self:BoneSet("l_upperarm", vector_origin, lang1)
    self:BoneSet("l_forearm", vector_origin, lang2)
end

function SWEP:OwnerChanged()
	local owner = self:GetOwner()
	if IsValid(owner) and owner:IsNPC() then
		self:SpawnGarbage()
		self:NPCHeal(owner, 0.6, "snd_jack_hmcd_bandage.wav")
	end
end

local grizzlyRefillBandages = {
	"weapon_bandage_sh",           -- 40
	"weapon_bandage_roll",         -- 80
	"weapon_bandage_roll_large",   -- 120
	"weapon_bigbandage_sh",        -- 150
	"weapon_bandage_package",      -- 200
}

local grizzlyRefillMeds = {
	{mode = 2, weapons = {"weapon_morphine_injector"}},
	{mode = 4, weapons = {"weapon_tourniquet"}},
	{mode = 5, weapons = {"weapon_needle"}},
	{mode = 7, weapons = {"weapon_adrenaline", "weapon_adrenaline_injector"}},
}

if SERVER then
	function SWEP:Heal(ent, mode, bone)
		if self.NextActionTime and self.NextActionTime > CurTime() then return end

		if ent:IsNPC() then
			self:SpawnGarbage()
			self:NPCHeal(ent, 0.6, "snd_jack_hmcd_bandage.wav")
			return true
		end

		local org = ent.organism
		if not org then return end

		local owner = self:GetOwner()
		if ent == hg.GetCurrentCharacter(owner) and hg_healanims:GetBool() then
			self:SetHolding(math.min(self:GetHolding() + 50, 100))
			if self:GetHolding() < 100 then return end
		end

		local entOwner = IsValid(owner.FakeRagdoll) and owner.FakeRagdoll or owner

		if self.mode == 2 then
			if self.modeValues[2] <= 0 then return end
			if self.NextActionTime and self.NextActionTime > CurTime() then return end

			org.analgesiaAdd = math.min(org.analgesiaAdd + 1, 4)
			org.temperature = math.max(org.temperature - 1, 34)
			self.modeValues[2] = self.modeValues[2] - 1

			self.NextActionTime = CurTime() + 1
			entOwner:EmitSound("weapons/eft/item_injector_02_injection.wav", 60, math.random(95, 105))

		elseif self.mode == 3 then
			if self.modeValues[3] <= 0 then return end
			local internalBleed = org.internalBleed - org.internalBleedHeal

			if self.poisoned2 then
				org.poison4 = CurTime()
				self.poisoned2 = nil
			end

			if internalBleed > 0 then
				local healed = math.max(internalBleed - self.modeValues[3], 0)
				self.modeValues[3] = self.modeValues[3] - (internalBleed - healed) * (owner.Profession == "doctor" and 0.5 or 1)
				org.internalBleedHeal = org.internalBleedHeal + (internalBleed - healed)
				entOwner:EmitSound("snds_jack_gmod/ez_medical/" .. math.random(16, 18) .. ".wav", 60, math.random(95, 105))
			end

		elseif self.mode == 1 then
			if self.modeValues[1] <= 0 then return end
			if self:Bandage(ent, bone) then
			end

		elseif self.mode == 4 then
			if self.modeValues[4] <= 0 then return end
			if self.NextActionTime and self.NextActionTime > CurTime() then return end

			if self:Tourniquet(ent, bone) then 
				self.modeValues[4] = self.modeValues[4] - 1 
				self.NextActionTime = CurTime() + 1
			end

		elseif self.mode == 5 then
			if self.modeValues[5] <= 0 then return end
			if self.NextActionTime and self.NextActionTime > CurTime() then return end

			if self.poisoned2 then
				org.poison4 = CurTime()
				self.poisoned2 = nil
			end

			org.needle = 1

			if !(org.lungsR[2] == 1 or org.lungsL[2] == 1) then
				if math.random(2) == 1 then 
					org.lungsR[2] = 1
				else
					org.lungsL[2] = 1
				end
			end
			self.modeValues[5] = self.modeValues[5] - 1
			self.NextActionTime = CurTime() + 1
			entOwner:EmitSound("snd_jack_hmcd_needleprick.wav", 60, math.random(95, 105))
		elseif self.mode == 6 then
			if self.modeValues[6] <= 0 then return end
			if self.NextActionTime and self.NextActionTime > CurTime() then return end

			org.mannitol = math.Approach(org.mannitol, 4, 1 * 2)

			if self.poisoned2 then
				org.poison4 = CurTime()
				self.poisoned2 = nil
			end

			self.modeValues[6] = self.modeValues[6] - 1
			self.NextActionTime = CurTime() + 1
			entOwner:EmitSound("snd_jack_hmcd_needleprick.wav", 60, math.random(95, 105))
		elseif self.mode == 7 then
			if self.modeValues[7] <= 0 then return end
			if self.NextActionTime and self.NextActionTime > CurTime() then return end

			org.adrenalineAdd = math.Approach(org.adrenalineAdd, 4, 1 * 4)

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

	-- 辅助：从玩家获取Grizzly并调用Tr
	local function getGrizzlyAndTr(ply, key)
		local grizzly = ply:GetWeapon("weapon_grizzly")
		if not IsValid(grizzly) then return key end
		return grizzly:Tr(ply, key)
	end

	-- ==================== 统一补充指令（仿 AFAK） ====================
	concommand.Add("hg_grizzly_refill_all", function(ply)
		local grizzly = ply:GetWeapon("weapon_grizzly")
		if not IsValid(grizzly) then return end
		if not grizzly.modeValues or not grizzly.modeValuesdef then return end

		local L = function(key) return getGrizzlyAndTr(ply, key) end
		local anythingRefilled = false

		-- 绷带
		local bandageMax = grizzly.modeValuesdef[1][1]
		local needed = bandageMax - (grizzly.modeValues[1] or 0)
		if needed > 0 then
			for _, class in ipairs(grizzlyRefillBandages) do
				if needed <= 0 then break end
				local bandage = ply:GetWeapon(class)
				if not IsValid(bandage) then continue end
				if not bandage.modeValues then continue end
				local available = bandage.modeValues[1] or 0
				if available <= 0 then continue end
				local toTransfer = math.min(needed, available)
				grizzly.modeValues[1] = (grizzly.modeValues[1] or 0) + toTransfer
				bandage.modeValues[1] = available - toTransfer
				needed = needed - toTransfer
				anythingRefilled = true
				if bandage.SetNetVar then
					bandage:SetNetVar("modeValues", bandage.modeValues)
				end
				if bandage.modeValues[1] <= 0 then
					local owner = bandage:GetOwner()
					if IsValid(owner) then owner:SelectWeapon("weapon_hands_sh") end
					bandage:Remove()
				end
			end
		end

		-- 止血酸
		do
			local mode = 3
			local max = grizzly.modeValuesdef[mode][1]
			local current = grizzly.modeValues[mode] or 0
			local needed = max - current
			if needed > 0 then
				local taWep = ply:GetWeapon("weapon_tranexamicacid")
				if IsValid(taWep) and taWep.modeValues then
					local available = taWep.modeValues[1] or 0
					if available > 0 then
						local toTransfer = math.min(needed, available)
						grizzly.modeValues[mode] = current + toTransfer
						taWep.modeValues[1] = available - toTransfer
						anythingRefilled = true
						if taWep.SetNetVar then
							taWep:SetNetVar("modeValues", taWep.modeValues)
						end
						if taWep.modeValues[1] <= 0 then
							ply:SelectWeapon("weapon_hands_sh")
							taWep:Remove()
						end
					end
				end
			end
		end

		-- 甘露醇（优先满药注射器）
		do
			local mode = 6
			local max = grizzly.modeValuesdef[mode][1]
			local current = grizzly.modeValues[mode] or 0
			if current < max then
				local syringe = ply:GetWeapon("weapon_mannitol_syringe")
				if IsValid(syringe) and syringe.modeValues and (syringe.modeValues[1] or 0) >= 0.99 then
					grizzly.modeValues[mode] = current + 1
					ply:SelectWeapon("weapon_hands_sh")
					syringe:Remove()
					anythingRefilled = true
				else
					local med = ply:GetWeapon("weapon_mannitol")
					if IsValid(med) then
						grizzly.modeValues[mode] = current + 1
						ply:SelectWeapon("weapon_hands_sh")
						med:Remove()
						anythingRefilled = true
					end
				end
			end
		end

		-- 其他一次性药品
		for _, info in ipairs(grizzlyRefillMeds) do
			local max = grizzly.modeValuesdef[info.mode][1]
			local current = grizzly.modeValues[info.mode] or 0
			if current >= max then continue end
			local targetWep = nil
			for _, class in ipairs(info.weapons) do
				targetWep = ply:GetWeapon(class)
				if IsValid(targetWep) then break end
			end
			if IsValid(targetWep) then
				grizzly.modeValues[info.mode] = current + 1
				ply:SelectWeapon("weapon_hands_sh")
				targetWep:Remove()
				anythingRefilled = true
			end
		end

		if anythingRefilled then
			if grizzly.SetNetVar then
				grizzly:SetNetVar("modeValues", grizzly.modeValues)
			end
			ply:EmitSound("weapons/eft/item_medkit_grizzly_00_draw.wav", 60, math.random(95, 105))
			ply:ViewPunch(Angle(-1, 0, 0))
		else
			ply:ChatPrint(L("REFILL_NOTHING"))
		end
	end)

	-- ==================== 取出药物指令（各模式独立，但使用翻译） ====================

	local function dropOrGive(ply, class, amount, modeKey, grizzly)
		grizzly.modeValues[modeKey] = (grizzly.modeValues[modeKey] or 0) - amount
		if grizzly.SetNetVar then
			grizzly:SetNetVar("modeValues", grizzly.modeValues)
		end

		local hasSame = ply:HasWeapon(class)
		if hasSame then
			local ent = ents.Create(class)
			if not IsValid(ent) then return end
			local dropPos = ply:EyePos() + ply:GetForward() * 30 + Vector(0, 0, -10)
			ent:SetPos(dropPos)
			ent:SetAngles(AngleRand(-180, 180))
			ent:Spawn()
			ent:Activate()
			ent.modeValues = {[1] = amount}
			if ent.SetNetVar then
				ent:SetNetVar("modeValues", ent.modeValues)
			end
			local phys = ent:GetPhysicsObject()
			if IsValid(phys) then
				phys:SetVelocity(ply:GetForward() * 150 + Vector(0, 0, 50) + VectorRand(-20, 20))
				phys:AddAngleVelocity(VectorRand(-200, 200))
			end
			timer.Simple(1.5, function()
				if IsValid(ent) then ent.IsSpawned = true end
			end)
		else
			local wep = ply:Give(class)
			if IsValid(wep) then
				wep.modeValues = {[1] = amount}
				if wep.SetNetVar then
					wep:SetNetVar("modeValues", wep.modeValues)
				end
			end
		end
	end

	concommand.Add("hg_grizzly_take_bandage", function(ply)
		local grizzly = ply:GetWeapon("weapon_grizzly")
		if not IsValid(grizzly) or not grizzly.modeValues then return end
		local L = function(key) return getGrizzlyAndTr(ply, key) end
		local val = grizzly.modeValues[1] or 0
		if val <= 0 then ply:ChatPrint(L("NO_BANDAGES_LEFT")) return end

		local class, amount
		if val >= 200 then
			class, amount = "weapon_bandage_package", 200
		elseif val > 120 then
			class, amount = "weapon_bandage_package", val
		elseif val > 80 then
			class, amount = "weapon_bandage_roll_large", val
		else
			class, amount = "weapon_bandage_roll", val
		end

		dropOrGive(ply, class, amount, 1, grizzly)
		ply:EmitSound("weapons/eft/item_medkit_grizzly_00_draw.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_grizzly_take_morphine", function(ply)
		local grizzly = ply:GetWeapon("weapon_grizzly")
		if not IsValid(grizzly) or not grizzly.modeValues then return end
		local L = function(key) return getGrizzlyAndTr(ply, key) end
		if (grizzly.modeValues[2] or 0) <= 0 then ply:ChatPrint(L("NO_MORPHINE_LEFT")) return end
		dropOrGive(ply, "weapon_morphine_injector", 1, 2, grizzly)
		ply:EmitSound("weapons/eft/item_injector_00_draw.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_grizzly_take_tranexamicacid", function(ply)
		local grizzly = ply:GetWeapon("weapon_grizzly")
		if not IsValid(grizzly) or not grizzly.modeValues then return end
		local L = function(key) return getGrizzlyAndTr(ply, key) end
		local val = grizzly.modeValues[3] or 0
		if val <= 0 then ply:ChatPrint(L("NO_TRANEXAMIC_ACID_LEFT")) return end
		local amount = math.min(val, 10)
		dropOrGive(ply, "weapon_tranexamicacid", amount, 3, grizzly)
		ply:EmitSound("snds_jack_gmod/ez_medical/" .. math.random(16, 18) .. ".wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_grizzly_take_tourniquet", function(ply)
		local grizzly = ply:GetWeapon("weapon_grizzly")
		if not IsValid(grizzly) or not grizzly.modeValues then return end
		local L = function(key) return getGrizzlyAndTr(ply, key) end
		if (grizzly.modeValues[4] or 0) <= 0 then ply:ChatPrint(L("NO_TOURNIQUETS_LEFT")) return end
		dropOrGive(ply, "weapon_tourniquet", 1, 4, grizzly)
		ply:EmitSound("snd_jack_hmcd_bandage.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_grizzly_take_needle", function(ply)
		local grizzly = ply:GetWeapon("weapon_grizzly")
		if not IsValid(grizzly) or not grizzly.modeValues then return end
		local L = function(key) return getGrizzlyAndTr(ply, key) end
		if (grizzly.modeValues[5] or 0) <= 0 then ply:ChatPrint(L("NO_NEEDLES_LEFT")) return end
		dropOrGive(ply, "weapon_needle", 1, 5, grizzly)
		ply:EmitSound("snd_jack_hmcd_needleprick.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_grizzly_take_mannitol", function(ply)
		local grizzly = ply:GetWeapon("weapon_grizzly")
		if not IsValid(grizzly) or not grizzly.modeValues then return end
		local L = function(key) return getGrizzlyAndTr(ply, key) end
		if (grizzly.modeValues[6] or 0) <= 0 then ply:ChatPrint(L("NO_MANNITOL_SYRINGES_LEFT")) return end
		dropOrGive(ply, "weapon_mannitol_syringe", 1, 6, grizzly)
		ply:EmitSound("snd_jack_hmcd_needleprick.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_grizzly_take_adrenaline", function(ply)
		local grizzly = ply:GetWeapon("weapon_grizzly")
		if not IsValid(grizzly) or not grizzly.modeValues then return end
		local L = function(key) return getGrizzlyAndTr(ply, key) end
		if (grizzly.modeValues[7] or 0) <= 0 then ply:ChatPrint(L("NO_ADRENALINE_LEFT")) return end
		dropOrGive(ply, "weapon_adrenaline_injector", 1, 7, grizzly)
		ply:EmitSound("weapons/eft/item_injector_00_draw.wav", 60, math.random(95, 105))
	end)
end

if CLIENT then
	local function refillGrizzly()
		RunConsoleCommand("hg_grizzly_refill_all")
	end

	hook.Add("radialOptions","grizzly_refill_all",function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local grizzly = ply:GetWeapon("weapon_grizzly")
		if not IsValid(grizzly) then return end
		if not grizzly.modeValues or not grizzly.modeValuesdef then return end

		local L = function(key) return grizzly:Tr(ply, key) end
		local needsRefill = false

		-- 绷带
		local bandageMax = grizzly.modeValuesdef[1][1]
		local bandageCurrent = grizzly.modeValues[1] or 0
		if bandageCurrent < bandageMax then
			for _, class in ipairs(grizzlyRefillBandages) do
				if ply:HasWeapon(class) then
					local wep = ply:GetWeapon(class)
					if IsValid(wep) and wep.modeValues and (wep.modeValues[1] or 0) > 0 then
						needsRefill = true
						break
					end
				end
			end
		end

		-- 止血酸
		if not needsRefill then
			local mode = 3
			local max = grizzly.modeValuesdef[mode][1]
			local current = grizzly.modeValues[mode] or 0
			if current < max then
				local taWep = ply:GetWeapon("weapon_tranexamicacid")
				if IsValid(taWep) and taWep.modeValues and (taWep.modeValues[1] or 0) > 0 then
					needsRefill = true
				end
			end
		end

		-- 甘露醇
		if not needsRefill then
			local mode = 6
			local max = grizzly.modeValuesdef[mode][1]
			local current = grizzly.modeValues[mode] or 0
			if current < max then
				local syringe = ply:GetWeapon("weapon_mannitol_syringe")
				if IsValid(syringe) and syringe.modeValues and (syringe.modeValues[1] or 0) >= 0.99 then
					needsRefill = true
				else
					local med = ply:GetWeapon("weapon_mannitol")
					if IsValid(med) then
						needsRefill = true
					end
				end
			end
		end

		-- 其他药品
		if not needsRefill then
			for _, info in ipairs(grizzlyRefillMeds) do
				local max = grizzly.modeValuesdef[info.mode][1]
				local current = grizzly.modeValues[info.mode] or 0
				if current >= max then continue end
				for _, class in ipairs(info.weapons) do
					if ply:HasWeapon(class) then
						needsRefill = true
						break
					end
				end
				if needsRefill then break end
			end
		end

		if needsRefill then
			local tbl = {refillGrizzly, L("REFILL_GRIZZLY")}
			hg.radialOptions[#hg.radialOptions + 1] = tbl
		end
	end)

	-- ==================== 取出药物径向菜单 ====================

	local function openGrizzlyMenu()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local grizzly = ply:GetWeapon("weapon_grizzly")
		if not IsValid(grizzly) then return end

		local L = function(key) return grizzly:Tr(ply, key) end
		local menuItems = {}

		if grizzly.modeValues and (grizzly.modeValues[1] or 0) > 0 then
			table.insert(menuItems, {
				function() RunConsoleCommand("hg_grizzly_take_bandage") end,
				L("TAKE_BANDAGE")
			})
		end
		if grizzly.modeValues and (grizzly.modeValues[2] or 0) > 0 then
			table.insert(menuItems, {
				function() RunConsoleCommand("hg_grizzly_take_morphine") end,
				L("TAKE_MORPHINE")
			})
		end
		if grizzly.modeValues and (grizzly.modeValues[3] or 0) > 0 then
			table.insert(menuItems, {
				function() RunConsoleCommand("hg_grizzly_take_tranexamicacid") end,
				L("TAKE_TRANEXAMIC_ACID")
			})
		end
		if grizzly.modeValues and (grizzly.modeValues[4] or 0) > 0 then
			table.insert(menuItems, {
				function() RunConsoleCommand("hg_grizzly_take_tourniquet") end,
				L("TAKE_TOURNIQUET")
			})
		end
		if grizzly.modeValues and (grizzly.modeValues[5] or 0) > 0 then
			table.insert(menuItems, {
				function() RunConsoleCommand("hg_grizzly_take_needle") end,
				L("TAKE_NEEDLE")
			})
		end
		if grizzly.modeValues and (grizzly.modeValues[6] or 0) > 0 then
			table.insert(menuItems, {
				function() RunConsoleCommand("hg_grizzly_take_mannitol") end,
				L("TAKE_MANNITOL")
			})
		end
		if grizzly.modeValues and (grizzly.modeValues[7] or 0) > 0 then
			table.insert(menuItems, {
				function() RunConsoleCommand("hg_grizzly_take_adrenaline") end,
				L("TAKE_ADRENALINE")
			})
		end

		hg.CreateRadialMenu(menuItems)
	end

	local grizzlyTakeModes = {1, 2, 3, 4, 5, 6, 7}

	hook.Add("radialOptions","grizzly_take_supplies",function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local activeWep = ply:GetActiveWeapon()
		if not IsValid(activeWep) or activeWep:GetClass() ~= "weapon_grizzly" then return end

		local hasAnything = false
		for _, mode in ipairs(grizzlyTakeModes) do
			if activeWep.modeValues and (activeWep.modeValues[mode] or 0) > 0 then
				hasAnything = true
				break
			end
		end
		if not hasAnything then return end

		local L = function(key) return activeWep:Tr(ply, key) end
		local tbl = {
			[1] = function(mouseClick)
				openGrizzlyMenu()
				return -1
			end,
			[2] = L("GRIZZLY_OPTIONS")
		}
		hg.radialOptions[#hg.radialOptions + 1] = tbl
	end)
end