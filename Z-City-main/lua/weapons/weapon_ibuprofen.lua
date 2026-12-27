if SERVER then AddCSLuaFile() end

-- 客户端创建语言ConVar (带userinfo标记, 服务器可读取)
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Ибупрофен"
SWEP.Instructions = [[Ибупрофен — препарат из класса нестероидных противовоспалительных средств (НПВС), используется для снятия боли, жара и воспаления.
Можно принять 12 раз.
ПКМ — использовать на другом.]]
SWEP.Category = "IEM: медицина — таблетки"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.HoldType = "slam"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/sweps/eft/ibuprofen/ibuprofen.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("vgui/hud/vgui_augmentin")
	SWEP.IconOverride = "entities/weapon_eft_augmentin.png"
	SWEP.BounceWeaponIcon = false
end
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(4, -2, -1)
SWEP.offsetAng = Angle(-20, 20, 180)
SWEP.modes = 1
SWEP.modeNames = {
	[1] = "ibuprofen"
}

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "布洛芬",
		INSTRUCTIONS = [[Ибупрофен — нестероидное противовоспалительное средство (НПВС) для лечения боли, жара и воспаления.\nИспользований: 12.\nПКМ — применить на другом.]],
		MODE_IBUPROFEN = "布洛芬",
		TAKE_PILL = "取出药片",
		STORE_PILL = "放入药片",
		NO_PILLS_LEFT = "药片已用完！",
		BOTTLE_FULL = "药瓶已满！",
		NO_PILL_TO_STORE = "没有布洛芬药片可存放！",
	},
	["en"] = {
		PRINT_NAME = "Ибупрофен",
		INSTRUCTIONS = [[Ибупрофен — препарат из класса нестероидных противовоспалительных средств (НПВС), используется для снятия боли, жара и воспаления.
Можно принять 12 раз.
ПКМ — использовать на другом.]],
		MODE_IBUPROFEN = "Ибупрофен",
		TAKE_PILL = "Take Pill",
		STORE_PILL = "Store Pill",
		NO_PILLS_LEFT = "Таблеток не осталось!",
		BOTTLE_FULL = "Bottle is full!",
		NO_PILL_TO_STORE = "Нет таблетки ибупрофена для хранения!",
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
	self.modeNames[1] = L("MODE_IBUPROFEN")
end

function SWEP:InitializeAdd()
	self:SetHold(self.HoldType)
	self.NextActionTime = 0
	self.CurrentLang = ""
	self.modeValues = {
		[1] = 12
	}
	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
end

SWEP.modeValuesdef = {
	[1] = {12,false},
}

SWEP.DeploySnd = "weapons/eft/item_pillsbottle_00_draw.wav"
SWEP.FallSnd = "weapons/eft/item_pillsbottle_00_draw.wav"

SWEP.showstats = true

local hg_healanims = ConVarExists("hg_healanims") and GetConVar("hg_healanims") or CreateConVar("hg_healanims", 0, FCVAR_REPLICATED + FCVAR_ARCHIVE, "Переключить анимации лечения/еды", 0, 1)

function SWEP:Think()
	local netVals = self:GetNetVar("modeValues")
	if netVals and istable(netVals) then self.modeValues = netVals end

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
		self:SpawnGarbage(nil, nil, "weapons/eft/item_pillsbottle_00_draw.wav")
		self:NPCHeal(owner, 0.2, "weapons/eft/item_pillsbottle_03_use.wav")
	end
end

if SERVER then
	-- 辅助函数：获取布洛芬并翻译
	local function getIbuAndTr(ply, key)
		local ibu = ply:GetWeapon("weapon_ibuprofen")
		if not IsValid(ibu) then return key end
		return ibu:Tr(ply, key)
	end

	function SWEP:Heal(ent, mode)
		if not self.modeValues or (self.modeValues[1] or 0) <= 0 then return end
		if ent:IsNPC() then
			self:SpawnGarbage(nil, nil, "weapons/eft/item_pillsbottle_00_draw.wav")
			self:NPCHeal(ent, 0.2, "weapons/eft/item_pillsbottle_03_use.wav")
		end

		local org = ent.organism
		if not org then return end
		if ent ~= self:GetOwner() and !IsValid(org.owner.FakeRagdoll) then return end
		if !org.analgesiaAdd or !self.modeValues or !self.modeValues[1] then return end

		local owner = self:GetOwner()
		if ent == hg.GetCurrentCharacter(owner) and hg_healanims:GetBool() then
			self:SetHolding(math.min(self:GetHolding() + 4, 100))

			if self:GetHolding() < 100 then return end
		end

		if self.NextActionTime and self.NextActionTime > CurTime() then return end
		local entOwner = IsValid(owner.FakeRagdoll) and owner.FakeRagdoll or owner
		entOwner:EmitSound("weapons/eft/item_pillsbottle_03_use.wav", 60, math.random(95, 105))
		
		org.analgesiaAdd = math.min(org.analgesiaAdd + 1 * 0.4, 4)
		org.temperature = math.max(org.temperature - 0.3, 36)
		org.wantToVomit = math.min(org.wantToVomit + 0.1, 1.01)

		self.modeValues[1] = self.modeValues[1] - 1
		self.NextActionTime = CurTime() + 1
		return true
	end

	concommand.Add("hg_ibuprofen_take", function(ply)
		local ibu = ply:GetWeapon("weapon_ibuprofen")
		if not IsValid(ibu) or not ibu.modeValues then return end
		local L = function(key) return getIbuAndTr(ply, key) end

		if (ibu.modeValues[1] or 0) <= 0 then
			ply:ChatPrint(L("NO_PILLS_LEFT"))
			return
		end

		ibu.modeValues[1] = ibu.modeValues[1] - 1
		if ibu.SetNetVar then
			ibu:SetNetVar("modeValues", ibu.modeValues)
		end

		local hasSame = ply:HasWeapon("weapon_ibuprofen_pill")
		if hasSame then
			local ent = ents.Create("weapon_ibuprofen_pill")
			if IsValid(ent) then
				local dropPos = ply:EyePos() + ply:GetForward() * 30 + Vector(0, 0, -10)
				ent:SetPos(dropPos)
				ent:SetAngles(AngleRand(-180, 180))
				ent:Spawn()
				ent:Activate()
				local phys = ent:GetPhysicsObject()
				timer.Simple(1.5, function()
					if IsValid(ent) then
						ent.IsSpawned = true
					end
				end)
				if IsValid(phys) then
					phys:SetVelocity(ply:GetForward() * 150 + Vector(0, 0, 50) + VectorRand(-20, 20))
					phys:AddAngleVelocity(VectorRand(-200, 200))
				end
			end
		else
			ply:Give("weapon_ibuprofen_pill")
		end

		ply:EmitSound("weapons/eft/item_pillsbottle_00_draw.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_ibuprofen_store", function(ply)
		local ibu = ply:GetWeapon("weapon_ibuprofen")
		if not IsValid(ibu) or not ibu.modeValues or not ibu.modeValuesdef then return end
		local L = function(key) return getIbuAndTr(ply, key) end

		local max = ibu.modeValuesdef[1][1]
		local current = ibu.modeValues[1] or 0
		if current >= max then
			ply:ChatPrint(L("BOTTLE_FULL"))
			return
		end

		local pill = ply:GetWeapon("weapon_ibuprofen_pill")
		if not IsValid(pill) then
			ply:ChatPrint(L("NO_PILL_TO_STORE"))
			return
		end

		local pillCount = pill.modeValues and (pill.modeValues[1] or 1) or 1
		ibu.modeValues[1] = math.min(current + pillCount, max)
		if ibu.SetNetVar then
			ibu:SetNetVar("modeValues", ibu.modeValues)
		end

		ply:SelectWeapon("weapon_hands_sh")
		pill:Remove()

		ply:EmitSound("weapons/eft/item_pillsbottle_00_draw.wav", 60, math.random(95, 105))
	end)
end

if CLIENT then
	hook.Add("radialOptions","ibuprofen_take_store",function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local activeWep = ply:GetActiveWeapon()
		local isHoldingIbuprofen = IsValid(activeWep) and activeWep:GetClass() == "weapon_ibuprofen"

		-- 获取翻译（如果有药瓶）
		local function getL()
			local ibu = ply:GetWeapon("weapon_ibuprofen")
			if IsValid(ibu) then
				return function(key) return ibu:Tr(ply, key) end
			end
			return function(key) return key end
		end
		local L = getL()

		-- 手持药瓶时：显示取出 + 放入
		if isHoldingIbuprofen then
			local current = activeWep.modeValues[1] or 0
			local max = activeWep.modeValuesdef[1][1]

			-- 取出
			if current > 0 then
				hg.radialOptions[#hg.radialOptions + 1] = {
					function() RunConsoleCommand("hg_ibuprofen_take") end,
					L("TAKE_PILL")
				}
			end

			-- 放入
			if current < max and ply:HasWeapon("weapon_ibuprofen_pill") then
				hg.radialOptions[#hg.radialOptions + 1] = {
					function() RunConsoleCommand("hg_ibuprofen_store") end,
					L("STORE_PILL")
				}
			end
		else
			-- 不手持药瓶时：只要有药瓶和药片，仍可放入
			local ibu = ply:GetWeapon("weapon_ibuprofen")
			if IsValid(ibu) and ibu.modeValues and ibu.modeValuesdef then
				local current = ibu.modeValues[1] or 0
				local max = ibu.modeValuesdef[1][1]
				if current < max and ply:HasWeapon("weapon_ibuprofen_pill") then
					hg.radialOptions[#hg.radialOptions + 1] = {
						function() RunConsoleCommand("hg_ibuprofen_store") end,
						L("STORE_PILL")
					}
				end
			end
		end
	end)
end