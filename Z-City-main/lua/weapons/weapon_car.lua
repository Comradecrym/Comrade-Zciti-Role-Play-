if SERVER then AddCSLuaFile() end

-- 统一语言 ConVar（所有医疗包共享）
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Автомобильная аптечка"
SWEP.Instructions = [[Как огнетушитель, автомобильная аптечка — крайне важная мера защиты в случае чрезвычайной ситуации на дороге.
Внутри дополнительные бинты.
ПКМ — применить на другом.
R — сменить режим использования.]]
SWEP.Category = "IEM: медицина — аптечки"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.HoldType = "slam"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/sweps/eft/automedkit/w_meds_automedkit.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("vgui/hud/vgui_carfirstaidkit")
	SWEP.IconOverride = "entities/weapon_eft_automedkit.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(5, 0, -1)
SWEP.offsetAng = Angle(-10, 0, 90)
SWEP.modes = 5
SWEP.modeNames = {
	[1] = "bandaging",
	[2] = "painkiller",
	[3] = "tranexamic acid",
	[4] = "tourniquet",
	[5] = "decompression needle",
}
SWEP.ofsV = Vector(-2,-10,8)
SWEP.ofsA = Angle(90,-90,90)

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "车载急救包",
		INSTRUCTIONS = [[如同灭火器一样，车载急救包是道路上发生紧急情况时至关重要的保护措施。
内含更多绷带。
右键对他人使用
R键切换使用模式]],
		MODE_BANDAGING = "绷带",
		MODE_PAINKILLER = "止痛药",
		MODE_TRANEXAMIC_ACID = "止血酸",
		MODE_TOURNIQUET = "止血带",
		MODE_DECOMPRESSION_NEEDLE = "减压针",
		REFILL_NOTHING = "没有可补充的物品！",
		NO_BANDAGES_LEFT = "绷带已用完！",
		NO_PAINKILLERS_LEFT = "止痛药已用完！",
		NO_TRANEXAMIC_ACID_LEFT = "止血酸已用完！",
		NO_TOURNIQUETS_LEFT = "止血带已用完！",
		NO_NEEDLES_LEFT = "减压针已用完！",
		TAKE_BANDAGE = "取出绷带",
		TAKE_PAINKILLER = "取出布洛芬",
		TAKE_TRANEXAMIC_ACID = "取出止血酸",
		TAKE_TOURNIQUET = "取出止血带",
		TAKE_NEEDLE = "取出减压针",
		REFILL_CAR = "补充车载急救包",
		CAR_OPTIONS = "车载急救包选项",
	},
	["en"] = {
		PRINT_NAME = "Автомобильная аптечка",
		INSTRUCTIONS = [[Как огнетушитель, автомобильная аптечка — крайне важная мера защиты в случае чрезвычайной ситуации на дороге.
Внутри дополнительные бинты.
ПКМ — применить на другом.
R — сменить режим использования.]],
		MODE_BANDAGING = "Бинты",
		MODE_PAINKILLER = "Обезболивающее",
		MODE_TRANEXAMIC_ACID = "Транесамовая кисота",
		MODE_TOURNIQUET = "Жгут",
		MODE_DECOMPRESSION_NEEDLE = "Декомприсионная игла",
		REFILL_NOTHING = "Нечего пополнять!",
		NO_BANDAGES_LEFT = "Бинтов не осталось!",
		NO_PAINKILLERS_LEFT = "Обезболивающих не осталось!",
		NO_TRANEXAMIC_ACID_LEFT = "Транексамовой кислоты не осталось!",
		NO_TOURNIQUETS_LEFT = "Жгутов не осталось!",
		NO_NEEDLES_LEFT = "Игл не осталось!",
		TAKE_BANDAGE = "Take Bandage",
		TAKE_PAINKILLER = "Take Ibuprofen",
		TAKE_TRANEXAMIC_ACID = "Take Tranexamic Acid",
		TAKE_TOURNIQUET = "Take Tourniquet",
		TAKE_NEEDLE = "Take Needle",
		REFILL_CAR = "Refill Car Kit",
		CAR_OPTIONS = "Car Kit Options",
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
		[1] = 120,
		[2] = 1,
		[3] = 10,
		[4] = 1,
		[5] = 1,
	}
	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
end

SWEP.modeValuesdef = {
	[1] = {120,true},
	[2] = {1,false},
	[3] = {10,true},
	[4] = {1,true},
	[5] = {1,false},
}
SWEP.ShouldDeleteOnFullUse = false
SWEP.DeploySnd = "weapons/eft/item_medkit_grizzly_00_draw.wav"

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

local carRefillBandages = {
	"weapon_bandage_sh",
	"weapon_bandage_roll",
	"weapon_bandage_roll_large",
	"weapon_bigbandage_sh",
	"weapon_bandage_package",
}

local carRefillMeds = {
	{mode = 4, weapons = {"weapon_tourniquet"}},
	{mode = 5, weapons = {"weapon_needle"}},
}

-- ==================== 共享辅助函数 ====================

local function dropOrGive(ply, class, amount, modeKey, car)
	if not SERVER then return end
	car.modeValues[modeKey] = (car.modeValues[modeKey] or 0) - amount
	if car.SetNetVar then
		car:SetNetVar("modeValues", car.modeValues)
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
			if val >= 120 then return "weapon_bandage_roll_large", 120
			elseif val > 80 then return "weapon_bandage_roll_large", val
			else return "weapon_bandage_roll", val end
		end,
		sound = "weapons/eft/item_medkit_grizzly_00_draw.wav",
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
}

local function doRefill(ply, car, L)
	if not SERVER then return end
	local anythingRefilled = false

	local bandageMax = car.modeValuesdef[1][1]
	local needed = bandageMax - (car.modeValues[1] or 0)
	if needed > 0 then
		for _, class in ipairs(carRefillBandages) do
			if needed <= 0 then break end
			local bandage = ply:GetWeapon(class)
			if not IsValid(bandage) then continue end
			if not bandage.modeValues then continue end
			local available = bandage.modeValues[1] or 0
			if available <= 0 then continue end
			local toTransfer = math.min(needed, available)
			car.modeValues[1] = (car.modeValues[1] or 0) + toTransfer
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

	local pkMax = car.modeValuesdef[2][1]
	local pkCurrent = car.modeValues[2] or 0
	local pkNeeded = pkMax - pkCurrent

	if pkNeeded > 0 then
		local painkillers = ply:GetWeapon("weapon_painkillers")
		if IsValid(painkillers) then
			local toTake = math.min(pkNeeded, 1)
			car.modeValues[2] = pkCurrent + toTake
			pkCurrent = car.modeValues[2]
			pkNeeded = pkNeeded - toTake
			ply:SelectWeapon("weapon_hands_sh")
			painkillers:Remove()
			anythingRefilled = true
		end

		if pkNeeded > 0 then
			local ibuprofen = ply:GetWeapon("weapon_ibuprofen")
			if IsValid(ibuprofen) and ibuprofen.modeValues and (ibuprofen.modeValues[1] or 0) > 0 then
				local toTake = math.min(pkNeeded, ibuprofen.modeValues[1])
				car.modeValues[2] = pkCurrent + toTake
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
				car.modeValues[2] = pkCurrent + toTake
				pkCurrent = car.modeValues[2]
				pkNeeded = pkNeeded - toTake
				ply:SelectWeapon("weapon_hands_sh")
				ibuPill:Remove()
				anythingRefilled = true
			end
		end
	end

	do
		local mode = 3
		local max = car.modeValuesdef[mode][1]
		local current = car.modeValues[mode] or 0
		local needed = max - current
		if needed > 0 then
			local taWep = ply:GetWeapon("weapon_tranexamicacid")
			if IsValid(taWep) and taWep.modeValues then
				local available = taWep.modeValues[1] or 0
				if available > 0 then
					local toTransfer = math.min(needed, available)
					car.modeValues[mode] = current + toTransfer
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

	for _, info in ipairs(carRefillMeds) do
		local max = car.modeValuesdef[info.mode][1]
		local current = car.modeValues[info.mode] or 0
		if current >= max then continue end
		local targetWep = nil
		for _, class in ipairs(info.weapons) do
			targetWep = ply:GetWeapon(class)
			if IsValid(targetWep) then break end
		end
		if IsValid(targetWep) then
			car.modeValues[info.mode] = current + 1
			ply:SelectWeapon("weapon_hands_sh")
			targetWep:Remove()
			anythingRefilled = true
		end
	end

	if anythingRefilled then
		if car.SetNetVar then
			car:SetNetVar("modeValues", car.modeValues)
		end
		ply:EmitSound("weapons/eft/item_medkit_grizzly_00_draw.wav", 60, math.random(95, 105))
		ply:ViewPunch(Angle(-1, 0, 0))
	else
		ply:ChatPrint(L("REFILL_NOTHING"))
	end
end

local function doTake(ply, car, mode, L)
	if not SERVER then return end
	local cfg = takeConfig[mode]
	if not cfg then return end

	local val = car.modeValues[mode] or 0
	if val <= 0 then ply:ChatPrint(L(cfg.msgKey)) return end

	local class, amount
	if cfg.getClassAndAmount then
		class, amount = cfg.getClassAndAmount(val)
	else
		class = cfg.class
		amount = cfg.getAmount and cfg.getAmount(val) or cfg.amount
	end

	dropOrGive(ply, class, amount, mode, car)

	local snd = cfg.sound
	if cfg.soundPrefix then
		snd = cfg.soundPrefix .. math.random(cfg.soundRand[1], cfg.soundRand[2]) .. ".wav"
	end
	ply:EmitSound(snd, 60, math.random(95, 105))
end

-- ==================== 统一指令入口 ====================
-- hg_car refill
-- hg_car take <mode>
-- hg_car lang <cn/en>
concommand.Add("hg_car", function(ply, cmd, args)
	local action = args[1]
	if not action then return end

	if action == "lang" then
		if CLIENT then
			local lang = args[2]
			if lang == "cn" or lang == "en" or lang == "zh" then
				RunConsoleCommand("hg_iem_language", lang)
				local wep = LocalPlayer():GetWeapon("weapon_car")
				if IsValid(wep) then wep:UpdateLang(LocalPlayer()) end
			end
		end
		return
	end

	if SERVER then
		local car = ply:GetWeapon("weapon_car")
		if not IsValid(car) or not car.modeValues then return end
		local L = function(key) return car:Tr(ply, key) end

		if action == "refill" then
			doRefill(ply, car, L)
		elseif action == "take" then
			local mode = tonumber(args[2])
			if mode then doTake(ply, car, mode, L) end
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
		end

		if self.net_cooldown2 < CurTime() then
			self:SetNetVar("modeValues", self.modeValues)
			self.net_cooldown2 = CurTime() + 0.1
		end
	end
end

-- ==================== 客户端径向菜单 ====================

if CLIENT then
	local function refillCar()
		RunConsoleCommand("hg_car", "refill")
	end

	hook.Add("radialOptions","car_refill_all",function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local car = ply:GetWeapon("weapon_car")
		if not IsValid(car) then return end
		if not car.modeValues or not car.modeValuesdef then return end

		local L = function(key) return car:Tr(ply, key) end
		local needsRefill = false

		local bandageMax = car.modeValuesdef[1][1]
		if (car.modeValues[1] or 0) < bandageMax then
			for _, class in ipairs(carRefillBandages) do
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
			local pkMax = car.modeValuesdef[2][1]
			local pkCurrent = car.modeValues[2] or 0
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
			local taMax = car.modeValuesdef[3][1]
			local taCurrent = car.modeValues[3] or 0
			if taCurrent < taMax and ply:HasWeapon("weapon_tranexamicacid") then
				local ta = ply:GetWeapon("weapon_tranexamicacid")
				if IsValid(ta) and ta.modeValues and (ta.modeValues[1] or 0) > 0 then
					needsRefill = true
				end
			end
		end

		if not needsRefill then
			for _, info in ipairs(carRefillMeds) do
				local max = car.modeValuesdef[info.mode][1]
				if (car.modeValues[info.mode] or 0) >= max then continue end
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
			local tbl = {refillCar, L("REFILL_CAR")}
			hg.radialOptions[#hg.radialOptions + 1] = tbl
		end
	end)

	local function openCarMenu()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local car = ply:GetWeapon("weapon_car")
		if not IsValid(car) then return end

		local L = function(key) return car:Tr(ply, key) end
		local menuItems = {}

		if car.modeValues and (car.modeValues[1] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_car", "take", "1") end, L("TAKE_BANDAGE")})
		end
		if car.modeValues and (car.modeValues[2] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_car", "take", "2") end, L("TAKE_PAINKILLER")})
		end
		if car.modeValues and (car.modeValues[3] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_car", "take", "3") end, L("TAKE_TRANEXAMIC_ACID")})
		end
		if car.modeValues and (car.modeValues[4] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_car", "take", "4") end, L("TAKE_TOURNIQUET")})
		end
		if car.modeValues and (car.modeValues[5] or 0) > 0 then
			table.insert(menuItems, {function() RunConsoleCommand("hg_car", "take", "5") end, L("TAKE_NEEDLE")})
		end

		hg.CreateRadialMenu(menuItems)
	end

	local carTakeModes = {1, 2, 3, 4, 5}

	hook.Add("radialOptions","car_take_supplies",function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local activeWep = ply:GetActiveWeapon()
		if not IsValid(activeWep) or activeWep:GetClass() ~= "weapon_car" then return end

		local hasAnything = false
		for _, mode in ipairs(carTakeModes) do
			if activeWep.modeValues and (activeWep.modeValues[mode] or 0) > 0 then
				hasAnything = true
				break
			end
		end
		if not hasAnything then return end

		local car = activeWep
		local L = function(key) return car:Tr(ply, key) end

		local tbl = {
			[1] = function(mouseClick)
				openCarMenu()
				return -1
			end,
			[2] = L("CAR_OPTIONS")
		}
		hg.radialOptions[#hg.radialOptions + 1] = tbl
	end)
end