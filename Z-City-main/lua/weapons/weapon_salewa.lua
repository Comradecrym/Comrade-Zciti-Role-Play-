if SERVER then AddCSLuaFile() end

-- 统一语言 ConVar（所有医疗包共享）
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Аптечка Salewa"
SWEP.Instructions = [[Аптечка с бивибагом, различными видами бинтов и инструментами для перевязки.
Внутри дополнительные бинты и транексамовая кислота.
Внутри два жгута.
Внутри два обезболивающих.
Внутри один адреналин.
ПКМ — применить на другом,
R — сменить режим использования.]]
SWEP.Category = "IEM: медицина — аптечки"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.HoldType = "slam"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/sweps/eft/salewa/w_meds_salewa.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("vgui/hud/vgui_salewa")
	SWEP.IconOverride = "entities/weapon_eft_salewa.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(2, -5, 7)
SWEP.offsetAng = Angle(0, 90, 170)
SWEP.modes = 6
SWEP.modeNames = {
	[1] = "bandaging",
	[2] = "painkiller",
	[3] = "tranexamic acid",
	[4] = "tourniquet",
	[5] = "decompression needle",
	[6] = "adrenaline",
}
SWEP.ofsV = Vector(-2,-10,8)
SWEP.ofsA = Angle(90,-90,90)

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "Salewa 急救包",
		INSTRUCTIONS = [[包含救生袋、各类绷带和包扎工具的急救包。
内含更多绷带和止血酸。
内含两条止血带。
内含两支止痛药。
内含一支肾上腺素。
右键对他人使用
R键切换使用模式]],
		MODE_BANDAGING = "绷带",
		MODE_PAINKILLER = "止痛药",
		MODE_TRANEXAMIC_ACID = "止血酸",
		MODE_TOURNIQUET = "止血带",
		MODE_DECOMPRESSION_NEEDLE = "减压针",
		MODE_ADRENALINE = "肾上腺素",
		REFILL_NOTHING = "没有可补充的物品！",
		NO_BANDAGES_LEFT = "绷带已用完！",
		NO_PAINKILLERS_LEFT = "止痛药已用完！",
		NO_TRANEXAMIC_ACID_LEFT = "止血酸已用完！",
		NO_TOURNIQUETS_LEFT = "止血带已用完！",
		NO_NEEDLES_LEFT = "减压针已用完！",
		NO_ADRENALINE_LEFT = "肾上腺素已用完！",
		TAKE_BANDAGE = "取出绷带",
		TAKE_PAINKILLER = "取出布洛芬",
		TAKE_TRANEXAMIC_ACID = "取出止血酸",
		TAKE_TOURNIQUET = "取出止血带",
		TAKE_NEEDLE = "取出减压针",
		TAKE_ADRENALINE = "取出肾上腺素",
		REFILL_SALEWA = "补充 Salewa",
		SALEWA_OPTIONS = "Salewa 选项",
	},
	["en"] = {
		PRINT_NAME = "Аптечка Salewa",
		INSTRUCTIONS = [[Аптечка с бивибагом, различными видами бинтов и инструментами для перевязки.
Внутри дополнительные бинты и транексамовая кислота.
Внутри два жгута.
Внутри два обезболивающих.
Внутри один адреналин.
ПКМ — применить на другом,
R — сменить режим использования.]],
		MODE_BANDAGING = "Аптечка Salewa",
		MODE_PAINKILLER = "Аптечка Salewa",
		MODE_TRANEXAMIC_ACID = "Аптечка Salewa",
		MODE_TOURNIQUET = "Аптечка Salewa",
		MODE_DECOMPRESSION_NEEDLE = "Аптечка Salewa",
		MODE_ADRENALINE = "Аптечка Salewa",
		REFILL_NOTHING = "Нечего пополнять!",
		NO_BANDAGES_LEFT = "Бинтов не осталось!",
		NO_PAINKILLERS_LEFT = "Обезболивающих не осталось!",
		NO_TRANEXAMIC_ACID_LEFT = "Транексамовой кислоты не осталось!",
		NO_TOURNIQUETS_LEFT = "Жгутов не осталось!",
		NO_NEEDLES_LEFT = "Игл не осталось!",
		NO_ADRENALINE_LEFT = "Адреналина не осталось!",
		TAKE_BANDAGE = "Take Bandage",
		TAKE_PAINKILLER = "Take Ibuprofen",
		TAKE_TRANEXAMIC_ACID = "Take Tranexamic Acid",
		TAKE_TOURNIQUET = "Take Tourniquet",
		TAKE_NEEDLE = "Take Needle",
		TAKE_ADRENALINE = "Take Adrenaline",
		REFILL_SALEWA = "Refill Salewa",
		SALEWA_OPTIONS = "Salewa Options",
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
end

function SWEP:InitializeAdd()
	self:SetHold(self.HoldType)
	self.NextActionTime = 0
	self.CurrentLang = ""
	self.modeValues = {
		[1] = 200,
		[2] = 2,
		[3] = 15,
		[4] = 2,
		[5] = 1,
		[6] = 1,
	}
	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
end

SWEP.modeValuesdef = {
	[1] = {200,true},
	[2] = {2,false},
	[3] = {15,true},
	[4] = {2,true},
	[5] = {1,false},
	[6] = {1,false},
}
SWEP.ShouldDeleteOnFullUse = false
SWEP.DeploySnd = "weapons/eft/item_medkit_salewa_00_draw.wav"

local math = math
local hg_healanims = ConVarExists("hg_healanims") and GetConVar("hg_healanims") or CreateConVar("hg_healanims", 0, FCVAR_REPLICATED + FCVAR_ARCHIVE, "Переключить анимации лечения/еды", 0, 1)

function SWEP:Think()
	if self.BaseClass and self.BaseClass.Think then
		self.BaseClass.Think(self)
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

local salewaRefillBandages = {
	"weapon_bandage_sh",
	"weapon_bandage_roll",
	"weapon_bandage_roll_large",
	"weapon_bigbandage_sh",
	"weapon_bandage_package",
}

local salewaRefillMeds = {
	{mode = 4, weapons = {"weapon_tourniquet"}},
	{mode = 5, weapons = {"weapon_needle"}},
	{mode = 6, weapons = {"weapon_adrenaline", "weapon_adrenaline_injector"}},
}

-- ==================== 共享辅助函数 ====================

local function dropOrGive(ply, class, amount, modeKey, salewa)
	if not SERVER then return end
	salewa.modeValues[modeKey] = (salewa.modeValues[modeKey] or 0) - amount
	if salewa.SetNetVar then
		salewa:SetNetVar("modeValues", salewa.modeValues)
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
		timer.Simple(1.5, function()
			if IsValid(ent) then ent.IsSpawned = true end
		end)
		if IsValid(phys) then
			phys:SetVelocity(ply:GetForward() * 150 + Vector(0, 0, 50) + VectorRand(-20, 20))
			phys:AddAngleVelocity(VectorRand(-200, 200))
		end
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
		sound = "weapons/eft/item_medkit_salewa_00_draw.wav",
		msgKey = "NO_BANDAGES_LEFT",
	},
	[2] = {
		class = "weapon_ibuprofen_pill", amount = 1,
		sound = "snds_jack_gmod/ez_medical/15.wav",
		msgKey = "NO_PAINKILLERS_LEFT",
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
		class = "weapon_adrenaline_injector", amount = 1,
		sound = "weapons/eft/item_injector_00_draw.wav",
		msgKey = "NO_ADRENALINE_LEFT",
	},
}

local function doRefill(ply, salewa, L)
	if not SERVER then return end
	local anythingRefilled = false

	-- === 第一步：补充绷带 ===
	local bandageMax = salewa.modeValuesdef[1][1]
	local needed = bandageMax - (salewa.modeValues[1] or 0)
	if needed > 0 then
		for _, class in ipairs(salewaRefillBandages) do
			if needed <= 0 then break end
			local bandage = ply:GetWeapon(class)
			if not IsValid(bandage) then continue end
			if not bandage.modeValues then continue end
			local available = bandage.modeValues[1] or 0
			if available <= 0 then continue end
			local toTransfer = math.min(needed, available)
			salewa.modeValues[1] = (salewa.modeValues[1] or 0) + toTransfer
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

	-- === 第二步：补充止痛药（优先 painkillers，再扣 ibuprofen 数值，最后 ibuprofen_pill） ===
	local pkMax = salewa.modeValuesdef[2][1]
	local pkCurrent = salewa.modeValues[2] or 0
	local pkNeeded = pkMax - pkCurrent

	if pkNeeded > 0 then
		local painkillers = ply:GetWeapon("weapon_painkillers")
		if IsValid(painkillers) then
			local toTake = math.min(pkNeeded, 1)
			salewa.modeValues[2] = pkCurrent + toTake
			pkCurrent = salewa.modeValues[2]
			pkNeeded = pkNeeded - toTake
			ply:SelectWeapon("weapon_hands_sh")
			painkillers:Remove()
			anythingRefilled = true
		end

		if pkNeeded > 0 then
			local ibuprofen = ply:GetWeapon("weapon_ibuprofen")
			if IsValid(ibuprofen) and ibuprofen.modeValues and (ibuprofen.modeValues[1] or 0) > 0 then
				local toTake = math.min(pkNeeded, ibuprofen.modeValues[1])
				salewa.modeValues[2] = pkCurrent + toTake
				ibuprofen.modeValues[1] = ibuprofen.modeValues[1] - toTake
				if ibuprofen.SetNetVar then
					ibuprofen:SetNetVar("modeValues", ibuprofen.modeValues)
				end
				if ibuprofen.modeValues[1] <= 0 then
					ply:SelectWeapon("weapon_hands_sh")
					ibuprofen:Remove()
				end
				anythingRefilled = true
			end
		end

		if pkNeeded > 0 then
			local ibuPill = ply:GetWeapon("weapon_ibuprofen_pill")
			if IsValid(ibuPill) then
				local toTake = math.min(pkNeeded, 1)
				salewa.modeValues[2] = pkCurrent + toTake
				pkCurrent = salewa.modeValues[2]
				pkNeeded = pkNeeded - toTake
				ply:SelectWeapon("weapon_hands_sh")
				ibuPill:Remove()
				anythingRefilled = true
			end
		end
	end

	-- === 第三步：补充其他一次性药物（止血带 / 减压针 / 肾上腺素） ===
	for _, info in ipairs(salewaRefillMeds) do
		local max = salewa.modeValuesdef[info.mode][1]
		local current = salewa.modeValues[info.mode] or 0
		if current >= max then continue end
		local targetWep = nil
		for _, class in ipairs(info.weapons) do
			targetWep = ply:GetWeapon(class)
			if IsValid(targetWep) then break end
		end
		if IsValid(targetWep) then
			salewa.modeValues[info.mode] = current + 1
			ply:SelectWeapon("weapon_hands_sh")
			targetWep:Remove()
			anythingRefilled = true
		end
	end

	-- === 第四步：补充止血酸 ===
	local taMax = salewa.modeValuesdef[3][1]
	local taCurrent = salewa.modeValues[3] or 0
	if taCurrent < taMax then
		local ta = ply:GetWeapon("weapon_tranexamicacid")
		if IsValid(ta) and ta.modeValues and (ta.modeValues[1] or 0) > 0 then
			local available = ta.modeValues[1]
			local needed = taMax - taCurrent
			local toTransfer = math.min(needed, available)
			salewa.modeValues[3] = taCurrent + toTransfer
			ta.modeValues[1] = available - toTransfer
			if ta.SetNetVar then
				ta:SetNetVar("modeValues", ta.modeValues)
			end
			if ta.modeValues[1] <= 0 then
				ply:SelectWeapon("weapon_hands_sh")
				ta:Remove()
			end
			anythingRefilled = true
		end
	end

	-- === 同步 & 反馈 ===
	if anythingRefilled then
		if salewa.SetNetVar then
			salewa:SetNetVar("modeValues", salewa.modeValues)
		end
		ply:EmitSound("weapons/eft/item_medkit_salewa_00_draw.wav", 60, math.random(95, 105))
		ply:ViewPunch(Angle(-1, 0, 0))
	else
		ply:ChatPrint(L("REFILL_NOTHING"))
	end
end

local function doTake(ply, salewa, mode, L)
	if not SERVER then return end
	local cfg = takeConfig[mode]
	if not cfg then return end

	local val = salewa.modeValues[mode] or 0
	if val <= 0 then ply:ChatPrint(L(cfg.msgKey)) return end

	local class, amount
	if cfg.getClassAndAmount then
		class, amount = cfg.getClassAndAmount(val)
	else
		class = cfg.class
		amount = cfg.getAmount and cfg.getAmount(val) or cfg.amount
	end

	dropOrGive(ply, class, amount, mode, salewa)

	local snd = cfg.sound
	if cfg.soundPrefix then
		snd = cfg.soundPrefix .. math.random(cfg.soundRand[1], cfg.soundRand[2]) .. ".wav"
	end
	ply:EmitSound(snd, 60, math.random(95, 105))
end

-- ==================== 统一指令入口 ====================
-- hg_salewa refill
-- hg_salewa take <mode>
-- hg_salewa lang <cn/en>
concommand.Add("hg_salewa", function(ply, cmd, args)
	local action = args[1]
	if not action then return end

	if action == "lang" then
		if CLIENT then
			local lang = args[2]
			if lang == "cn" or lang == "en" or lang == "zh" then
				RunConsoleCommand("hg_iem_language", lang)
				local wep = LocalPlayer():GetWeapon("weapon_salewa")
				if IsValid(wep) then wep:UpdateLang(LocalPlayer()) end
			end
		end
		return
	end

	if SERVER then
		local salewa = ply:GetWeapon("weapon_salewa")
		if not IsValid(salewa) or not salewa.modeValues then return end
		local L = function(key) return salewa:Tr(ply, key) end

		if action == "refill" then
			doRefill(ply, salewa, L)
		elseif action == "take" then
			local mode = tonumber(args[2])
			if mode then doTake(ply, salewa, mode, L) end
		end
	end
end)

-- ==================== 服务端治疗逻辑 ====================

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
			org.analgesiaAdd = math.min(org.analgesiaAdd + 0.4, 4)
			org.temperature = math.max(org.temperature - 0.3, 36)
			org.wantToVomit = math.min(org.wantToVomit + 0.1, 1.01)
			self.modeValues[2] = self.modeValues[2] - 1
			self.NextActionTime = CurTime() + 1
			entOwner:EmitSound("snds_jack_gmod/ez_medical/15.wav", 60, math.random(95, 105))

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
			org.adrenalineAdd = math.Approach(org.adrenalineAdd, 4, 1 * 4)
			if self.poisoned2 then
				org.poison4 = CurTime()
				self.poisoned2 = nil
			end
			self.modeValues[6] = self.modeValues[6] - 1
			self.NextActionTime = CurTime() + 1
			entOwner:EmitSound("weapons/eft/item_injector_02_injection.wav", 60, math.random(95, 105))
		end

		if self.net_cooldown2 < CurTime() then
			self:SetNetVar("modeValues", self.modeValues)
			self.net_cooldown2 = CurTime() + 0.1
		end
	end
end

-- ==================== 客户端径向菜单 ====================

if CLIENT then
	local function refillSalewa()
		RunConsoleCommand("hg_salewa", "refill")
	end

	hook.Add("radialOptions","salewa_refill_all",function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local salewa = ply:GetWeapon("weapon_salewa")
		if not IsValid(salewa) then return end
		if not salewa.modeValues or not salewa.modeValuesdef then return end

		local L = function(key) return salewa:Tr(ply, key) end
		local needsRefill = false

		local bandageMax = salewa.modeValuesdef[1][1]
		if (salewa.modeValues[1] or 0) < bandageMax then
			for _, class in ipairs(salewaRefillBandages) do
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
			local pkMax = salewa.modeValuesdef[2][1]
			local pkCurrent = salewa.modeValues[2] or 0
			if pkCurrent < pkMax then
				if ply:HasWeapon("weapon_painkillers") then
					needsRefill = true
				elseif ply:HasWeapon("weapon_ibuprofen_pill") then
					needsRefill = true
				elseif ply:HasWeapon("weapon_ibuprofen") then
					local ibu = ply:GetWeapon("weapon_ibuprofen")
					if IsValid(ibu) and ibu.modeValues and (ibu.modeValues[1] or 0) > 0 then
						needsRefill = true
					end
				end
			end
		end

		if not needsRefill then
			for _, info in ipairs(salewaRefillMeds) do
				local max = salewa.modeValuesdef[info.mode][1]
				if (salewa.modeValues[info.mode] or 0) >= max then continue end
				for _, class in ipairs(info.weapons) do
					if ply:HasWeapon(class) then
						needsRefill = true
						break
					end
				end
				if needsRefill then break end
			end
		end

		if not needsRefill then
			local taMax = salewa.modeValuesdef[3][1]
			local taCurrent = salewa.modeValues[3] or 0
			if taCurrent < taMax and ply:HasWeapon("weapon_tranexamicacid") then
				local ta = ply:GetWeapon("weapon_tranexamicacid")
				if IsValid(ta) and ta.modeValues and (ta.modeValues[1] or 0) > 0 then
					needsRefill = true
				end
			end
		end

		if needsRefill then
			local tbl = {refillSalewa, L("REFILL_SALEWA")}
			hg.radialOptions[#hg.radialOptions + 1] = tbl
		end
	end)

	local function openSalewaMenu()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local salewa = ply:GetWeapon("weapon_salewa")
		if not IsValid(salewa) then return end

		local L = function(key) return salewa:Tr(ply, key) end
		local menuItems = {}

		if salewa.modeValues and (salewa.modeValues[1] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_salewa", "take", "1") end, L("TAKE_BANDAGE")})
		end
		if salewa.modeValues and (salewa.modeValues[2] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_salewa", "take", "2") end, L("TAKE_PAINKILLER")})
		end
		if salewa.modeValues and (salewa.modeValues[3] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_salewa", "take", "3") end, L("TAKE_TRANEXAMIC_ACID")})
		end
		if salewa.modeValues and (salewa.modeValues[4] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_salewa", "take", "4") end, L("TAKE_TOURNIQUET")})
		end
		if salewa.modeValues and (salewa.modeValues[5] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_salewa", "take", "5") end, L("TAKE_NEEDLE")})
		end
		if salewa.modeValues and (salewa.modeValues[6] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_salewa", "take", "6") end, L("TAKE_ADRENALINE")})
		end

		hg.CreateRadialMenu(menuItems)
	end

	local salewaTakeModes = {1, 2, 3, 4, 5, 6}

	hook.Add("radialOptions","salewa_take_supplies",function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local activeWep = ply:GetActiveWeapon()
		if not IsValid(activeWep) or activeWep:GetClass() ~= "weapon_salewa" then return end

		local hasAnything = false
		for _, mode in ipairs(salewaTakeModes) do
			if activeWep.modeValues and (activeWep.modeValues[mode] or 0) > 0 then
				hasAnything = true
				break
			end
		end
		if not hasAnything then return end

		local salewa = activeWep
		local L = function(key) return salewa:Tr(ply, key) end

		local tbl = {
			[1] = function(mouseClick)
				openSalewaMenu()
				return -1
			end,
			[2] = L("SALEWA_OPTIONS")
		}
		hg.radialOptions[#hg.radialOptions + 1] = tbl
	end)
end