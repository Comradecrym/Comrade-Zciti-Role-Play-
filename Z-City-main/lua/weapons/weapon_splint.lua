if SERVER then AddCSLuaFile() end

-- 客户端创建语言ConVar
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Алюминиевая шина"
SWEP.Instructions = [[Жёсткая шина для иммобилизации сломанных конечностей. Работает быстрее бинтов при переломах. ПКМ — использовать на другом.]]
SWEP.Category = "IEM: медицина — препараты"
SWEP.Spawnable = true
SWEP.Primary.Wait = 0.3
SWEP.Primary.Next = 0
SWEP.HoldType = "slam"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/sweps/eft/alusplint/w_meds_alusplint.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("vgui/hud/vgui_alusplint")
	SWEP.IconOverride = "entities/weapon_eft_alusplint.png"
	SWEP.BounceWeaponIcon = false
end
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 2
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(3, -2, -3)
SWEP.offsetAng = Angle(0, -90, 0)
SWEP.modes = 1
SWEP.modeNames = {
	[1] = "splinting"
}

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "铝制夹板",
		INSTRUCTIONS = "用于固定骨折肢体的刚性夹板。处理骨折时比绷带更快。右键对他人使用。",
		MODE_SPLINTING = "夹板固定",
	},
	["en"] = {
		PRINT_NAME = "Алюминиевая шина",
		INSTRUCTIONS = [[Жёсткая шина для иммобилизации сломанных конечностей. Работает быстрее бинтов при переломах. ПКМ — использовать на другом.]],
		MODE_SPLINTING = "Алюминиевая шина",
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
	self.modeNames[1] = L("MODE_SPLINTING")
end

function SWEP:InitializeAdd()
	self:SetHold(self.HoldType)
	self.NextActionTime = 0
	self.CurrentLang = ""
	self.modeValues = {
		[1] = 4
	}
	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
end

SWEP.modeValuesdef = {
	[1] = {4,false},
}

SWEP.DeploySnd = "weapons/eft/item_splint_draw.wav"
SWEP.FallSnd = "weapons/eft/item_splint_draw.wav"

SWEP.showstats = true

local hg_healanims = ConVarExists("hg_healanims") and GetConVar("hg_healanims") or CreateConVar("hg_healanims", 0, FCVAR_REPLICATED + FCVAR_ARCHIVE, "Переключить анимации лечения/еды", 0, 1)

function SWEP:Think()
	self:SetHold(self.HoldType)

	if not self:GetOwner():KeyDown(IN_ATTACK) and hg_healanims:GetBool() then
		self:SetHolding(math.max(self:GetHolding() - 6, 0))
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
	local aimvec = self:GetOwner():GetAimVector()
	local hold = self:GetHolding()
	if (owner.zmanipstart ~= nil and not owner.organism.larmamputated) then return end
	self:BoneSet("r_upperarm", vector_origin, Angle(30 - hold / 4, -30 + hold / 2 + 20 * aimvec[3], 5 - hold / 3.5))
    self:BoneSet("r_forearm", vector_origin, Angle(hold / 10, -hold / 2.5, 35 - hold / 1.5))
end

function SWEP:OwnerChanged()
	local owner = self:GetOwner()
	if IsValid(owner) and owner:IsNPC() then
		self:SpawnGarbage(nil, nil, "snd_jack_hmcd_foodbounce.wav")
		self:NPCHeal(owner, 0.2, "snd_jack_hmcd_bandage.wav")
	end
end

if SERVER then
    local SPLINT_HEAL_DURATION = 30
    local SPLINT_HEAL_RATE     = 0.03
    local SPLINT_TICK          = 1

    local splintTimers = {}

    local function StopSplintHeal(ent)
        if not IsValid(ent) then return end
        local id = splintTimers[ent]
        if id and timer.Exists(id) then
            timer.Remove(id)
        end
        splintTimers[ent] = nil
        if ent.splintEffects then
            ent.splintEffects = nil
        end
    end

    local function StartSplintHealTimer(ent)
        local id = "splint_heal_" .. ent:EntIndex()
        if timer.Exists(id) then return end

        splintTimers[ent] = id

        timer.Create(id, SPLINT_TICK, 0, function()
            if not IsValid(ent) then
                timer.Remove(id)
                splintTimers[ent] = nil
                return
            end
            local org = ent.organism
            if not org or not ent.splintEffects then
                timer.Remove(id)
                splintTimers[ent] = nil
                return
            end

            local now = CurTime()
            local anyActive = false
            for field, endTime in pairs(ent.splintEffects) do
                if now < endTime then
                    anyActive = true
                    local cur = org[field] or 0
                    if cur > 0 then
                        org[field] = math.max(cur - SPLINT_HEAL_RATE * SPLINT_TICK, 0)
                    end
                else
                    ent.splintEffects[field] = nil
                end
            end
            if org.owner then org.owner:SetNetVar("wounds", org.wounds) end
            if not anyActive then
                timer.Remove(id)
                splintTimers[ent] = nil
            end
        end)
    end

    function SWEP:Splint(ent, bone)
        local org = ent.organism
        local owner = self:GetOwner()
        if not org then return false end
    
        local splintLeft = self.modeValues[1] or 0
        if splintLeft <= 0 then return false end
    
        local fractureFields = {}
        if org.lleg > 0.3 and not org.llegamputated then
            table.insert(fractureFields, {field = "lleg", bone = "ValveBiped.Bip01_L_Thigh", cost = 1})
        end
        if org.rleg > 0.3 and not org.rlegamputated then
            table.insert(fractureFields, {field = "rleg", bone = "ValveBiped.Bip01_R_Thigh", cost = 1})
        end
        if org.larm > 0.3 and not org.larmamputated then
            table.insert(fractureFields, {field = "larm", bone = "ValveBiped.Bip01_L_UpperArm", cost = 1})
        end
        if org.rarm > 0.3 and not org.rarmamputated then
            table.insert(fractureFields, {field = "rarm", bone = "ValveBiped.Bip01_R_UpperArm", cost = 1})
        end
    
        if #fractureFields == 0 then return false end
    
        ent.splintEffects = ent.splintEffects or {}
        ent.bandaged_limbs = ent.bandaged_limbs or {}
    
        -- 若指定了骨骼，则只针对该肢体；否则同时治疗所有骨折肢体
        local targets
        if bone then
            for _, frac in ipairs(fractureFields) do
                if frac.bone == bone then
                    targets = {frac}
                    break
                end
            end
        else
            targets = fractureFields
        end
        if not targets or #targets == 0 then return false end
    
        local treated = 0
        for _, frac in ipairs(targets) do
            if splintLeft <= 0 then break end
    
            local curEnd = ent.splintEffects[frac.field]
            -- 已在治疗中的肢体跳过（不重复扣费）
            if not (curEnd and CurTime() < curEnd) then
                splintLeft = splintLeft - frac.cost
                ent.splintEffects[frac.field] = CurTime() + SPLINT_HEAL_DURATION
                ent.bandaged_limbs[frac.bone] = true
                org.pain = math.max((org.pain or 0) - 10, 0)
                treated = treated + 1
            end
        end
    
        if treated == 0 then return false end
    
        self.modeValues[1] = splintLeft
        org.owner:SetNetVar("wounds", org.wounds)
    
        timer.Create("splint_limbs" .. ent:EntIndex(), 0.1, 1, function()
            if not IsValid(ent) then return end
            ent:SetNetVar("bandaged_limbs", ent.bandaged_limbs)
            if ent:IsRagdoll() and hg.RagdollOwner(ent) and hg.RagdollOwner(ent):Alive() then
                hg.RagdollOwner(ent):SetNetVar("bandaged_limbs", ent.bandaged_limbs)
            end
        end)
    
        StartSplintHealTimer(ent)
    
        owner:EmitSound("snd_jack_hmcd_bandage.wav", 60, math.random(95, 105))
        return true
    end

    function SWEP:Heal(ent, mode)
        if ent:IsNPC() then
            self:NPCHeal(ent, 0.2, "snd_jack_hmcd_bandage.wav")
            return
        end

        local org = ent.organism
        if not org then return end
        if ent ~= self:GetOwner() and !IsValid(org.owner.FakeRagdoll) then return end
        if !org.lleg or !org.rleg or !org.larm or !org.rarm or !self.modeValues or !self.modeValues[1] then return end

        local owner = self:GetOwner()
        if ent == hg.GetCurrentCharacter(owner) and hg_healanims:GetBool() then
            self:SetHolding(math.min(self:GetHolding() + 10, 100))
            if self:GetHolding() < 100 then return false end
        end

        if self.NextActionTime and self.NextActionTime > CurTime() then return end

        local done = self:Splint(ent, nil)
        if not done then return false end

        self.NextActionTime = CurTime() + 0.3

        if self.modeValues[1] == 0 then
            owner:SelectWeapon("weapon_hands_sh")
            self:Remove()
        end

        return done
    end

    -- ==================== Org Clear 清理 ====================
    hook.Add("Org Clear", "Splint_EffectCleanup", function(org)
        local ent = org and org.owner
        if not ent then return end
        StopSplintHeal(ent)
    end)
end