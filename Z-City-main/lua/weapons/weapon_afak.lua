if SERVER then AddCSLuaFile() end

-- 客户端创建语言ConVar (带userinfo标记, 服务器可读取)
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Аптечка AFAK"
SWEP.Instructions = [[AFAK (Адаптивная аптечка первой помощи)
Усовершенствованная версия личной аптечки.
Больше бинтов, больше транексамовой кислоты.
Внутри четыре жгута.
Внутри два морфина.
Внутри две декомпрессионные иглы.
Внутри два адреналина.
Внутри два маннитола для защиты мозга при серьёзных повреждениях.
ПКМ — применить на другом.
R — сменить режим использования]]
SWEP.Category = "IEM: медицина — аптечки"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.HoldType = "slam"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/sweps/eft/afak/w_meds_afak.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("vgui/hud/vgui_afak")
	SWEP.IconOverride = "entities/weapon_eft_afak.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(4, -4, 2)
SWEP.offsetAng = Angle(10, 180, 180)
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

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "AFAK 急救包",
		INSTRUCTIONS = [[AFAK (адаптивная аптечка)\nПродвинутая версия личной аптечки.\nБольше бинтов, больше гемостатиков.\nВнутри четыре жгута.\nВнутри два морфина.\nВнутри две декомпрессионные иглы.\nВнутри два адреналина.\nВнутри два маннитола — для спасения при тяжёлой травме мозга.\nПКМ — применить на другом\nR — сменить режим применения]],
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
		TAKE_MANNITOL = "取出甘露醇",
		TAKE_ADRENALINE = "取出肾上腺素",
		REFILL_AFAK = "补充 AFAK",
		AFAK_OPTIONS = "AFAK 选项",
	},
	["en"] = {
		PRINT_NAME = "Аптечка AFAK",
		INSTRUCTIONS = [[AFAK (Адаптивная аптечка первой помощи)
Усовершенствованная версия личной аптечки.
Больше бинтов, больше транексамовой кислоты.
Внутри четыре жгута.
Внутри два морфина.
Внутри две декомпрессионные иглы.
Внутри два адреналина.
Внутри два маннитола для защиты мозга при серьёзных повреждениях.
ПКМ — применить на другом.
R — сменить режим использования]],
		MODE_BANDAGING = "Бинты",
		MODE_MORPHINE = "Морфий",
		MODE_TRANEXAMIC_ACID = "Транесамовая кисота",
		MODE_TOURNIQUET = "Жгут",
		MODE_DECOMPRESSION_NEEDLE = "Декомприсионная игла",
		MODE_MANNITOL = "Маннитол",
		MODE_ADRENALINE = "Адреналин",
		REFILL_NOTHING = "Нечего пополнять!",
		NO_BANDAGES_LEFT = "Бинтов не осталось!",
		NO_MORPHINE_LEFT = "Морфина не осталось!",
		NO_TRANEXAMIC_ACID_LEFT = "Транексамовой кислоты не осталось!",
		NO_TOURNIQUETS_LEFT = "Жгутов не осталось!",
		NO_NEEDLES_LEFT = "Игл не осталось!",
		NO_MANNITOL_SYRINGES_LEFT = "Шприцев с маннитолом не осталось!",
		NO_ADRENALINE_LEFT = "Адреналина не осталось!",
		TAKE_BANDAGE = "Take Bandage",
		TAKE_MORPHINE = "Take Morphine",
		TAKE_TRANEXAMIC_ACID = "Take Tranexamic Acid",
		TAKE_TOURNIQUET = "Take Tourniquet",
		TAKE_NEEDLE = "Take Needle",
		TAKE_MANNITOL = "Take Mannitol",
		TAKE_ADRENALINE = "Take Adrenaline",
		REFILL_AFAK = "Refill AFAK",
		AFAK_OPTIONS = "AFAK Options",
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

-- 翻译函数（覆盖基类默认回退）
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
		[1] = 320,
		[2] = 2,
		[3] = 20,
		[4] = 4,
		[5] = 2,
		[6] = 2,
		[7] = 2,
	}

	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
end

SWEP.modeValuesdef = {
	[1] = {320,true},
	[2] = {2,false},
	[3] = {20,true},
	[4] = {4,true},
	[5] = {2,false},
	[6] = {2,false},
	[7] = {2,false},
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

	-- 每 0.5 秒检查一次语言变化，自动同步 PrintName / Instructions
	local owner = self:GetOwner()
	if IsValid(owner) and (self.NextLangCheck or 0) < CurTime() then
		self.NextLangCheck = CurTime() + 0.5
		self:UpdateLang(owner)
	end
end

function SWEP:Deploy()
	-- 调用基类 Deploy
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

local afakRefillBandages = {
	"weapon_bandage_sh",
	"weapon_bandage_roll",
	"weapon_bandage_roll_large",
	"weapon_bigbandage_sh",
	"weapon_bandage_package",
}

local afakRefillMeds = {
	{mode = 2, weapons = {"weapon_morphine_injector"}},
	{mode = 4, weapons = {"weapon_tourniquet"}},
	{mode = 5, weapons = {"weapon_needle"}},
	{mode = 7, weapons = {"weapon_adrenaline", "weapon_adrenaline_injector"}},
}

-- ==================== 服务端统一指令系统 ====================

if SERVER then
	local function dropOrGive(ply, class, amount, modeKey, afak)
		afak.modeValues[modeKey] = (afak.modeValues[modeKey] or 0) - amount
		if afak.SetNetVar then
			afak:SetNetVar("modeValues", afak.modeValues)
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

	local takeConfig = {
		[1] = {
			getClassAndAmount = function(val)
				if val >= 200 then return "weapon_bandage_package", 200
				elseif val > 120 then return "weapon_bandage_package", val
				elseif val > 80 then return "weapon_bandage_roll_large", val
				else return "weapon_bandage_roll", val end
			end,
			sound = "weapons/eft/item_medkit_grizzly_00_draw.wav",
			msgKey = "NO_BANDAGES_LEFT",
		},
		[2] = {
			class = "weapon_morphine_injector", amount = 1,
			sound = "weapons/eft/item_injector_00_draw.wav",
			msgKey = "NO_MORPHINE_LEFT",
		},
		[3] = {
			class = "weapon_tranexamicacid",
			getAmount = function(val) return math.min(val, 10) end,
			soundPrefix = "snds_jack_gmod/ez_medical/",
			soundRand = {16, 18},
			msgKey = "NO_TRANEXAMIC_ACID_LEFT",
		},
		[4] = {
			class = "weapon_tourniquet", amount = 1,
			sound = "snd_jack_hmcd_bandage.wav",
			msgKey = "NO_TOURNIQUETS_LEFT",
		},
		[5] = {
			class = "weapon_needle", amount = 1,
			sound = "snd_jack_hmcd_needleprick.wav",
			msgKey = "NO_NEEDLES_LEFT",
		},
		[6] = {
			class = "weapon_mannitol_syringe", amount = 1,
			sound = "snd_jack_hmcd_needleprick.wav",
			msgKey = "NO_MANNITOL_SYRINGES_LEFT",
		},
		[7] = {
			class = "weapon_adrenaline_injector", amount = 1,
			sound = "weapons/eft/item_injector_00_draw.wav",
			msgKey = "NO_ADRENALINE_LEFT",
		},
	}

	local function doRefill(ply, afak, L)
		local anythingRefilled = false

		local bandageMax = afak.modeValuesdef[1][1]
		local needed = bandageMax - (afak.modeValues[1] or 0)
		if needed > 0 then
			for _, class in ipairs(afakRefillBandages) do
				if needed <= 0 then break end
				local bandage = ply:GetWeapon(class)
				if not IsValid(bandage) then continue end
				if not bandage.modeValues then continue end
				local available = bandage.modeValues[1] or 0
				if available <= 0 then continue end
				local toTransfer = math.min(needed, available)
				afak.modeValues[1] = (afak.modeValues[1] or 0) + toTransfer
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

		do
			local mode = 3
			local max = afak.modeValuesdef[mode][1]
			local current = afak.modeValues[mode] or 0
			local needed = max - current
			if needed > 0 then
				local taWep = ply:GetWeapon("weapon_tranexamicacid")
				if IsValid(taWep) and taWep.modeValues then
					local available = taWep.modeValues[1] or 0
					if available > 0 then
						local toTransfer = math.min(needed, available)
						afak.modeValues[mode] = current + toTransfer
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

		do
			local mode = 6
			local max = afak.modeValuesdef[mode][1]
			local current = afak.modeValues[mode] or 0
			if current < max then
				local syringe = ply:GetWeapon("weapon_mannitol_syringe")
				if IsValid(syringe) and syringe.modeValues and (syringe.modeValues[1] or 0) >= 0.99 then
					afak.modeValues[mode] = current + 1
					ply:SelectWeapon("weapon_hands_sh")
					syringe:Remove()
					anythingRefilled = true
				else
					local med = ply:GetWeapon("weapon_mannitol")
					if IsValid(med) then
						afak.modeValues[mode] = current + 1
						ply:SelectWeapon("weapon_hands_sh")
						med:Remove()
						anythingRefilled = true
					end
				end
			end
		end

		for _, info in ipairs(afakRefillMeds) do
			local max = afak.modeValuesdef[info.mode][1]
			local current = afak.modeValues[info.mode] or 0
			if current >= max then continue end
			local targetWep = nil
			for _, class in ipairs(info.weapons) do
				targetWep = ply:GetWeapon(class)
				if IsValid(targetWep) then break end
			end
			if IsValid(targetWep) then
				afak.modeValues[info.mode] = current + 1
				ply:SelectWeapon("weapon_hands_sh")
				targetWep:Remove()
				anythingRefilled = true
			end
		end

		if anythingRefilled then
			if afak.SetNetVar then
				afak:SetNetVar("modeValues", afak.modeValues)
			end
			ply:EmitSound("weapons/eft/item_medkit_grizzly_00_draw.wav", 60, math.random(95, 105))
			ply:ViewPunch(Angle(-1, 0, 0))
		else
			ply:ChatPrint(L("REFILL_NOTHING"))
		end
	end

	local function doTake(ply, afak, mode, L)
		local cfg = takeConfig[mode]
		if not cfg then return end

		local val = afak.modeValues[mode] or 0
		if val <= 0 then ply:ChatPrint(L(cfg.msgKey)) return end

		local class, amount
		if cfg.getClassAndAmount then
			class, amount = cfg.getClassAndAmount(val)
		else
			class = cfg.class
			amount = cfg.getAmount and cfg.getAmount(val) or cfg.amount
		end

		dropOrGive(ply, class, amount, mode, afak)

		local snd = cfg.sound
		if cfg.soundPrefix then
			snd = cfg.soundPrefix .. math.random(cfg.soundRand[1], cfg.soundRand[2]) .. ".wav"
		end
		ply:EmitSound(snd, 60, math.random(95, 105))
	end

	-- 统一指令入口
	-- hg_afak refill
	-- hg_afak take <mode>
	concommand.Add("hg_afak", function(ply, cmd, args)
		local afak = ply:GetWeapon("weapon_afak")
		if not IsValid(afak) or not afak.modeValues then return end

		local L = function(key) return afak:Tr(ply, key) end
		local action = args[1]

		if action == "refill" then
			doRefill(ply, afak, L)
		elseif action == "take" then
			local mode = tonumber(args[2])
			if not mode then return end
			doTake(ply, afak, mode, L)
		end
	end)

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
			self:Bandage(ent, bone)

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
end

-- ==================== 客户端统一指令调用 ====================

if CLIENT then
	local function refillAFAK()
		RunConsoleCommand("hg_afak", "refill")
	end

	hook.Add("radialOptions","afak_refill_all",function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local afak = ply:GetWeapon("weapon_afak")
		if not IsValid(afak) then return end
		if not afak.modeValues or not afak.modeValuesdef then return end

		local L = function(key) return afak:Tr(ply, key) end
		local needsRefill = false

		local bandageMax = afak.modeValuesdef[1][1]
		local bandageCurrent = afak.modeValues[1] or 0
		if bandageCurrent < bandageMax then
			for _, class in ipairs(afakRefillBandages) do
				if ply:HasWeapon(class) then
					local wep = ply:GetWeapon(class)
					if IsValid(wep) and wep.modeValues and (wep.modeValues[1] or 0) > 0 then
						needsRefill = true
						break
					end
				end
			end
		end

		if not needsRefill then
			local mode = 3
			local max = afak.modeValuesdef[mode][1]
			local current = afak.modeValues[mode] or 0
			if current < max then
				local taWep = ply:GetWeapon("weapon_tranexamicacid")
				if IsValid(taWep) and taWep.modeValues and (taWep.modeValues[1] or 0) > 0 then
					needsRefill = true
				end
			end
		end

		if not needsRefill then
			local mode = 6
			local max = afak.modeValuesdef[mode][1]
			local current = afak.modeValues[mode] or 0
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

		if not needsRefill then
			for _, info in ipairs(afakRefillMeds) do
				local max = afak.modeValuesdef[info.mode][1]
				local current = afak.modeValues[info.mode] or 0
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
			local tbl = {refillAFAK, L("REFILL_AFAK")}
			hg.radialOptions[#hg.radialOptions + 1] = tbl
		end
	end)

	local function openAFAKMenu()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local afak = ply:GetWeapon("weapon_afak")
		if not IsValid(afak) then return end

		local L = function(key) return afak:Tr(ply, key) end
		local menuItems = {}

		if afak.modeValues and (afak.modeValues[1] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_afak", "take", "1") end, L("TAKE_BANDAGE")})
		end
		if afak.modeValues and (afak.modeValues[2] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_afak", "take", "2") end, L("TAKE_MORPHINE")})
		end
		if afak.modeValues and (afak.modeValues[3] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_afak", "take", "3") end, L("TAKE_TRANEXAMIC_ACID")})
		end
		if afak.modeValues and (afak.modeValues[4] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_afak", "take", "4") end, L("TAKE_TOURNIQUET")})
		end
		if afak.modeValues and (afak.modeValues[5] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_afak", "take", "5") end, L("TAKE_NEEDLE")})
		end
		if afak.modeValues and (afak.modeValues[6] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_afak", "take", "6") end, L("TAKE_MANNITOL")})
		end
		if afak.modeValues and (afak.modeValues[7] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_afak", "take", "7") end, L("TAKE_ADRENALINE")})
		end

		hg.CreateRadialMenu(menuItems)
	end

	local afakTakeModes = {1, 2, 3, 4, 5, 6, 7}

	hook.Add("radialOptions","afak_take_supplies",function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local activeWep = ply:GetActiveWeapon()
		if not IsValid(activeWep) or activeWep:GetClass() ~= "weapon_afak" then return end

		local hasAnything = false
		for _, mode in ipairs(afakTakeModes) do
			if activeWep.modeValues and (activeWep.modeValues[mode] or 0) > 0 then
				hasAnything = true
				break
			end
		end
		if not hasAnything then return end

		local afak = activeWep
		local L = function(key) return afak:Tr(ply, key) end

		local tbl = {
			[1] = function(mouseClick)
				openAFAKMenu()
				return -1
			end,
			[2] = L("AFAK_OPTIONS")
		}
		hg.radialOptions[#hg.radialOptions + 1] = tbl
	end)
end