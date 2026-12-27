if SERVER then 
	AddCSLuaFile() 
	util.AddNetworkString("Defib_UseStart")
	util.AddNetworkString("Defib_UseCancel")
	util.AddNetworkString("Defib_UseComplete")
	util.AddNetworkString("Defib_Shock")
end

-- 客户端语言ConVar
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Дефибриллятор"
SWEP.Instructions = [[
Экстренный кардиодефибриллятор для реанимации пациентов при остановке сердца.
Требует наличия жизнеспособного ритма у пациента — не сработает при критических травмах.
Разряд опасен и болезнен. Сначала пациент должен быть стабилизирован.
Нужно проверить пульс и сердцебиение пациента в течение 4,5 секунды.
Если прервать разряд во время зарядки, это навредит сердцу пациента.
Аккумулятора хватает на 5 разрядов.
ЛКМ — применить на себя (нужно лежать).
ПКМ — применить на другого.
]]
SWEP.Category = "IEM: медицина — аптечки"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.HoldType = "slam"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/sweps/eft/defib/defib.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("defib.png")
	SWEP.IconOverride = "entities/weapon_eft_defib.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 2
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(6.5, -5, -1)
SWEP.offsetAng = Angle(90, -90, 90)
SWEP.modes = 1
SWEP.modeNames = {
	[1] = "charges",
}
SWEP.ofsV = Vector(-2,-10,8)
SWEP.ofsA = Angle(90,-90,90)

-- ==================== 多语言系统 ====================
SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "除颤器",
		INSTRUCTIONS = [[用于心脏骤停患者复苏的急救除颤器。
患者需有可恢复心律 — 对致命伤无效。
电击危险且痛苦，患者必须先稳定。
需检查患者脉搏和心跳 4.5 秒。
如果在充电时中断，会损伤患者心脏。
电池可支持 5 次充电。
左键自我使用（必须躺下）。
右键对他人使用。]],
		MODE_CHARGES = "电量",
		USE_LMB_SELF = "请使用左键进行自我除颤。",
		NO_CHARGES = "电量已耗尽！",
		DEFIB_OPTIONS = "除颤器选项",
		USE_DEFIB = "使用除颤器",
		REMOVE_BANDAGES_SELF = "去除绷带（自己）",
		REMOVE_BANDAGES_OTHER = "去除 %s 的绷带",
		REMOVE_TOURNIQUETS_SELF = "去除止血带（自己）",
		REMOVE_TOURNIQUETS_OTHER = "去除 %s 的止血带",
	},
	["en"] = {
		PRINT_NAME = "Дефибриллятор",
		INSTRUCTIONS = [[
Экстренный кардиодефибриллятор для реанимации пациентов при остановке сердца.
Требует наличия жизнеспособного ритма у пациента — не сработает при критических травмах.
Разряд опасен и болезнен. Сначала пациент должен быть стабилизирован.
Нужно проверить пульс и сердцебиение пациента в течение 4,5 секунды.
Если прервать разряд во время зарядки, это навредит сердцу пациента.
Аккумулятора хватает на 5 разрядов.
ЛКМ — применить на себя (нужно лежать).
ПКМ — применить на другого.
]],
		USE_LMB_SELF = "Use LMB to defibrillate yourself.",
		MODE_CHARGE = "Дефибриллятор",
		NO_CHARGES = "Зарядов не осталось!",
		DEFIB_OPTIONS = "Defibrillator Options",
		USE_DEFIB = "Use Defibrillator",
		REMOVE_BANDAGES_SELF = "Remove Bandages (Self)",
		REMOVE_BANDAGES_OTHER = "Remove %s's Bandages",
		REMOVE_TOURNIQUETS_SELF = "Remove Tourniquets (Self)",
		REMOVE_TOURNIQUETS_OTHER = "Remove %s's Tourniquets",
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
	self.modeValues = { [1] = 5 }
	self.LastNoArrestTime = 0
	self.CurrentLang = ""
	local owner = self:GetOwner()
	if IsValid(owner) then self:UpdateLang(owner) end
end

SWEP.modeValuesdef = { [1] = {5,true} }
SWEP.ShouldDeleteOnFullUse = true

SWEP.UseDuration = 9
SWEP.SafeCancelTime = 4.5
SWEP.UseSound = "weapons/eft/defib/aedcharge.wav"
SWEP.DeploySnd = "weapons/eft/item_medkit_salewa_00_draw.wav"

local math = math

function SWEP:CanDefibTarget(ent)
	local org = ent.organism
	if not org then return false, "no_organism" end

	local hasArrest = org.heartstop
		or (org.pulse or 70) <= 32.5
		or org.fibrillation
		or (org.arrhythmia or 0) >= 0.65
		or org.incapacitated

	if not hasArrest then
		return false, "no_arrest"
	end

	-- 以下检查保持原样，不要动
	if org.arterialwounds and #org.arterialwounds > 0 then
		for _, wound in ipairs(org.arterialwounds) do
			if wound[7] == "arteria" then
				return false, "carotid_bleed"
			end
		end
	end
	if org.brain and org.brain >= 0.6 then
		return false, "brain_death"
	end
	if org.skull and org.skull >= 0.8 then
		return false, "skull_fracture"
	end
	if org.pneumothorax and org.pneumothorax > 0.7 then
		return false, "pneumothorax_severe"
	end
	if org.temperature and org.temperature < 28 then
		return false, "hypothermia"
	end
	if org.blood and org.blood < 1500 then
		return false, "exsanguination"
	end
	if org.spine3 and org.spine3 >= hg.organism.fake_spine3 then
		return false, "spine_severed"
	end
	return true
end

function SWEP:Think()
    if SERVER and self.IsUsing then
        local owner = self:GetOwner()
        local target = self.UseTarget
        if not IsValid(owner) or not owner:Alive() then
            self:CancelUse()
            return
        end
        if not IsValid(target) or not target.organism then
            self:CancelUse()
            return
        end
        if target:IsRagdoll() and not target:IsPlayer() then
            local phys = target:GetPhysicsObject()
            if IsValid(phys) then
                local vel = phys:GetVelocity()
                if vel:Length2D() > 10 then
                    self:CancelUse()
                    return
                end
            end
        end
        local stillUsing = (self.UseMode == 1 and owner:KeyDown(IN_ATTACK)) or (self.UseMode == 2 and owner:KeyDown(IN_ATTACK2))
        if not stillUsing then
            self:CancelUse()
            return
        end
        if owner:IsPlayer() and owner.organism and owner.organism.pain > 70 then
            self:CancelUse(true, "pain_exceeded_owner")
            return
        end
        local canDefib, reason = self:CanDefibTarget(target)
        if not canDefib then
            self:CancelUse(true, "condition_worsened_" .. reason)
            return
        end
		if CurTime() >= self.UseStartTime + self.SafeCancelTime then
			self:CheckProgressMonologue()
		end
        if CurTime() >= self.UseStartTime + self.UseDuration then
            self:CompleteUse()
        end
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

function SWEP:OwnerChanged()
	local owner = self:GetOwner()
	if IsValid(owner) and owner:IsNPC() then
		self:SpawnGarbage()
	end
end

if SERVER then
	-- ========== 所有独白保留英文 ==========
	local Cancel_patient = {
		"My chest... it BURNS!",
		"The shock... it stopped my heart AGAIN...",
		"The pain... worse than before... MUCH worse...",
		"Please... PLEASE... don't leave me like this...",
		"All that voltage... for NOTHING...",
		"My ribs... they're CRACKED from the pressure...",
		"The smell... burnt flesh... I'm still dying...",
	}
	local Cancel_self = {
		"Damn...ahhh! The electricity is killing me!",
		"Why didn't I choose that bandage?!",
		"Damn it, not at this time!",
		"My heart...it's still not beating!",
		"I should check their pulse first next time...",
		"Have more important things to do.",
		"Нет! Моё сердце!",
		"Worse...",
	}
	local Cancel_arm = {
		"The trembling hands are perfectly balanced? Kidding me.",
		"My arms are broken,I can't hold the paddles...",
		"I hate my stupid arms!",
		"Better to call a doctor for me.",
		"Arms are too heavy...",
		"Помогите... пожалуйста...",
		"Why am I still here...just to suffer?",
	}
	local Cancel_move = {
		"Hey! Don't move the patient!",
		"I can't position the paddles while they're moving!",
		"Calm down!",
		"Нет! Подождите!",
	}
	local Cancel = {
		"Sorry!",
		"Forgive me, ok?",
		"Нет! Электроды соскользнули!",
		"Hold on...hold on...",
		"Keep awake, don't sleep.",
		"The shock delivered too early!",
		"I don't think I should have stopped...",
		"I hope this won't make it worse...",
	}
	local Self_stand = {
		"Need to lie down first. Can't position the paddles like this.",
		"This is awkward... I need to be on the ground.",
		"How am I supposed to shock myself while standing?",
		"Gravity is not my friend right now.",
		"Should probably collapse first.",
	}
	local Untreatable_reasons = {
		carotid_bleed = {
			"The carotid is severed... brain death is certain.",
			"Too much blood loss from the neck... nothing can save them now.",
			"I can see the arterial spray... this is beyond defibrillation.",
			"Neck wound's too severe. Heart won't matter if brain is dead.",
			"Shit... the carotid... they're already gone.",
			"Нет... я не могу вернуть мёртвых. Не так.",
			"God damn it... why did it have to be the neck?",
			"This wound is laughing at my equipment...",
		},
		brain_death = {
			"Brain activity is flat... they're gone.",
			"Это смерть мозга. Сердце не поможет.",
			"Cerebral damage is total. I'm too late.",
			"Чёрт... вклинение мозга. Ничего не поделать.",
			"God damn it... the head trauma was too severe.",
			"Нет... не могу это исправить. Не здесь.",
			"The EEG would be flatline... why am I even trying?",
		},
		skull_fracture = {
			"Skull is caved in... brain matter visible.",
			"This head trauma is incompatible with life.",
			"Defibrillating a crushed skull? Pointless.",
			"Shit... the cranial fracture... they're gone.",
			"God damn it... why did it have to be the head?",
		},
		pneumothorax_severe = {
			"Лёгкие полностью спались. Кислород не поступает в кровь.",
			"Need to decompress the chest first... but there's no time.",
			"Дефибрилляция не поможет, если они не могут дышать.",
			"Shit... tension pneumothorax. Wrong tool for the job.",
		},
		hypothermia = {
			"Body temperature is too low... heart froze solid.",
			"Need to warm them up first. Defibrillator won't work on ice.",
			"Hypothermic cardiac arrest... I'm not equipped for this.",
			"Shit... they're frozen. Electricity won't restart a frozen heart.",
		},
		exsanguination = {
			"Недостаточно крови для циркуляции. Вены пусты.",
			"They've bled out. Pumping a dry heart is useless.",
			"Need blood, not electricity. Transfusion first.",
			"Чёрт... лужа крови под ними говорит сама за себя.",
			"God damn it... too much blood lost.",
		},
		spine_severed = {
			"Позвоночник перерезан. Нет нервного контроля над сердцем.",
			"Complete spinal transection. Heart won't respond.",
			"Shit... they're broken in half...",
			"God damn it... the spinal column...",
		},
		no_arrest = {
			"Heart is still beating. Defibrillation would induce arrest.",
			"This would kill the heart!",
		},
	}
	local Untreatable_found = {
		"I delivered the shock, but the rhythm didn't convert...",
		"Чёрт... асистолия. Нет электрической активности для перезапуска.",
		"This is the far that a field defib can do...",
		"Беспульсовая электрическая активность... разряд не поможет.",
		"Fine VF, but no cardiac output. They're gone.",
	}
	local Progress_self = {
		[0.75] = {
			"Okay... charging to 200 joules...",
			"Clear! ...Wait, I'm the patient.",
			"Steady hands... steady hands...",
			"Focus... breathe... almost charged.",
			"Please work... please work...",
			"The worst is over... I think. Almost ready.",
			"I can do this... just like in training.",
			"Charging... don't die on me now.",
		},
	}
	local Progress_other_Defib = {
		[0.75] = {
			"Charging defibrillator... stand clear.",
			"200 joules ready. Everyone clear!",
			"Analyzing rhythm... shock advised.",
			"Patient is in V-fib. Preparing countershock.",
			"Charging... keep the airway open.",
			"Almost there... paddles positioned.",
			"Clear the area! Delivering shock soon.",
			"Don't touch the patient. Charging complete.",
		},
	}
	local Success_Defib = {
		"We have a pulse! Rhythm restored!",
		"Sinus rhythm! They're back!",
		"Defibrillation successful. Monitor closely.",
		"Heart's beating again! Don't let them crash!",
		"ROSC achieved! Get them stabilized!",
		"Да! Пульс прощупывается. Получилось!",
	}
	local Success_patient = {
		"Wh... what happened? I was... dead?",
		"I can feel my heart... it's beating...",
		"Thank you... thank you...",
		"I saw a light... then you pulled me back...",
		"It hurts... but I'm alive...",
		"Don't... don't let me go again...",
	}
	local patientPainMsgs = {
		"MAKE IT STOP! THE BURNING!",
		"I can't take it... it hurts too much...",
		"Please... no more... the electricity is unbearable...",
		"AGH! The paddles... they're cooking me!",
		"I can't... I can't stay still... it BURNS!",
	}

	function SWEP:CheckProgressMonologue()
		if not self.IsUsing or not self.UseStartTime then return end
		if not IsValid(self:GetOwner()) then return end
		local elapsed = CurTime() - self.UseStartTime
		local progress = elapsed / self.UseDuration
		self.ProgressTriggered = self.ProgressTriggered or {}
		local owner = self:GetOwner()
		local target = self.UseTarget
		if not IsValid(target) then return end
		local threshold = 0.75
		local key = "0.75"
		if progress >= threshold and not self.ProgressTriggered[key] then
			self.ProgressTriggered[key] = true
			local isSelfDefib = (target == owner)
			local msg
			if isSelfDefib then
				msg = Progress_self[threshold][math.random(#Progress_self[threshold])]
				owner:Notify(msg, 3, "defib_progress_" .. key)
			else
				if math.random(100) <= 70 then
					msg = Progress_other_Defib[threshold][math.random(#Progress_other_Defib[threshold])]
					owner:Notify(msg, 3, "defib_progress_Defib_" .. key)
				end
			end
		end
	end

	function SWEP:GetPlayerFromEntity(ent)
		if not IsValid(ent) then return nil end
		if ent:IsPlayer() then return ent end
		if ent.GetPlayer and isfunction(ent.GetPlayer) then
			local ply = ent:GetPlayer()
			if IsValid(ply) and ply:IsPlayer() then return ply end
		end
		if ent.player and IsValid(ent.player) and ent.player:IsPlayer() then return ent.player end
		if ent.Owner and IsValid(ent.Owner) and ent.Owner:IsPlayer() then return ent.Owner end
		if ent.playerOwner and IsValid(ent.playerOwner) and ent.playerOwner:IsPlayer() then return ent.playerOwner end
		local ply = ent:GetNW2Entity("Player") or ent:GetNWEntity("Player")
		if IsValid(ply) and ply:IsPlayer() then return ply end
		for _, v in ipairs(player.GetAll()) do
			if v.FakeRagdoll == ent then return v end
		end
		for _, v in ipairs(player.GetAll()) do
			if IsValid(v:GetRagdollEntity()) and v:GetRagdollEntity() == ent then return v end
		end
		local ragdollOwner = ent:GetNW2Entity("RagdollOwner") or ent:GetNWEntity("RagdollOwner")
		if IsValid(ragdollOwner) and ragdollOwner:IsPlayer() then return ragdollOwner end
		return nil
	end

	function SWEP:RecordTargetHealth(target)
		if not target.organism then return end
		local org = target.organism
		self.TargetInitialHeartstop = org.heartstop
		self.TargetInitialBrain = org.brain or 0
		self.TargetInitialBlood = org.blood or 5000
	end

	function SWEP:CheckTargetWorsened(target)
		if not target.organism then return false end
		local org = target.organism
		if org.brain and org.brain >= 0.6 and (self.TargetInitialBrain or 0) < 0.6 then return true end
		if org.blood and org.blood < 1000 and (self.TargetInitialBlood or 5000) >= 1000 then return true end
		return false
	end

	function SWEP:PunishTargetForMoving(target)
		if not IsValid(target) or not target.organism then return end
		local org = target.organism
		org.heart = math.min((org.heart or 0) + 0.1, 1)
		org.painadd = (org.painadd or 0) + 45
		org.shock = (org.shock or 0) + 15
		org.fear = (org.fear or 0) + 0.3

		org.arrhythmia = math.max(org.arrhythmia or 0, 0.35)
		org.heartStrain = (org.heartStrain or 0) + 0.25
		target:EmitSound("ambient/energy/spark1.wav", 60, math.random(80, 90))
	end

	local damageHookRegistered = false
	local function RegisterDamageInterrupt()
		if damageHookRegistered then return end
		damageHookRegistered = true
		hook.Add("EntityTakeDamage", "Defib_SurgeryDamageInterrupt", function(ent, dmginfo)
			if not IsValid(ent) then return end
			local ply = ent:IsPlayer() and ent or nil
			if not ply then return end
			local defib = ply.ActiveDefibWeapon
			if IsValid(defib) and defib.IsUsing and defib:IsValid() then
				defib:CancelUse()
			end
		end)
	end

	function SWEP:StartUse(mode)
		if self.IsUsing then return end
		if self.NextActionTime and self.NextActionTime > CurTime() then return end
		if self.LastNoArrestTime and CurTime() - self.LastNoArrestTime < 1.0 then return end

		local owner = self:GetOwner()
		if not IsValid(owner) or not owner:Alive() then return end
		if owner.organism and owner.organism.pain > 70 then return end

		local L = function(key, ...) return self:Tr(owner, key, ...) end

		local org = owner.organism
		if org then
			local leftGood = (org.larm or 0) <= 0.5 and not org.larmdislocation and not org.larmamputated
			local rightGood = (org.rarm or 0) <= 0.5 and not org.rarmdislocation and not org.rarmamputated
			if not (leftGood or rightGood) then
				owner:Notify(Cancel_arm[math.random(#Cancel_arm)], 3, "defib_fail")
				return
			end
		end

		local target
		if mode == 1 then
			target = owner
			if not owner.FakeRagdoll then
				owner:Notify(Self_stand[math.random(#Self_stand)], 3, "defib_self_stand")
				self.LastNoArrestTime = CurTime()
				return
			end
			self.TargetWasRagdoll = false
		else
			local tr = hg.eyeTrace(owner)
			local traceEnt = tr.Entity
			if IsValid(traceEnt) and traceEnt.organism then
				target = traceEnt
			else
				target = self:GetPlayerFromEntity(traceEnt)
			end
			if not IsValid(target) then
				self.LastNoArrestTime = CurTime()
				return
			end
			if target == owner then
				owner:Notify(L("USE_LMB_SELF"), 3, "defib_use_lmb")
				self.LastNoArrestTime = CurTime()
				return
			end
			self.TargetWasRagdoll = target.FakeRagdoll and true or false
		end

		local canDefib, reason = self:CanDefibTarget(target)
		if not canDefib then
			self.LastNoArrestTime = CurTime()
			if IsValid(owner) then
				local msgs = Untreatable_reasons[reason]
				if msgs then
					owner:Notify(msgs[math.random(#msgs)], 4, "defib_untreatable")
				end
			end
			return
		end

		if target:IsPlayer() then target.DefibActive = true end
		self.UseTarget = target
		if target:IsPlayer() and target ~= owner and not IsValid(target.FakeRagdoll) then
			target:SetAllowWeaponsInVehicle(false)
			target:SetNW2Bool("Defib_SurgeryIdle", true)
		end
		owner:SetAllowWeaponsInVehicle(false)
		owner:SetNW2Bool("Defib_SurgeryIdle", true)
		owner.DefibActive = true
		owner.ActiveDefibWeapon = self
		if target:IsPlayer() then target.ActiveDefibWeapon = self end
		RegisterDamageInterrupt()
		self:RecordTargetHealth(target)
		self.ProgressTriggered = {}
		self.UseSoundChannel = CreateSound(owner, self.UseSound)
		if self.UseSoundChannel then self.UseSoundChannel:Play() end
		self.IsUsing = true
		self.UseMode = mode
		self.UseStartTime = CurTime()
		net.Start("Defib_UseStart")
		net.WriteEntity(self)
		net.WriteFloat(self.UseDuration)
		net.Broadcast()
	end

	function SWEP:CancelUse(force, reason)
		if not self.IsUsing then return end
		local owner = self:GetOwner()
		local target = self.UseTarget
		local elapsed = 0
		if self.UseStartTime then
			elapsed = CurTime() - self.UseStartTime
		end
		local progress = math.min(elapsed / self.UseDuration, 1)
		local inSafePeriod = (elapsed < self.SafeCancelTime)

		if IsValid(owner) then
			owner:SetAllowWeaponsInVehicle(true)
			owner:SetNW2Bool("Defib_SurgeryIdle", false)
			owner.DefibActive = nil
			if owner.ActiveDefibWeapon == self then owner.ActiveDefibWeapon = nil end
			if self.UseSoundChannel then
				self.UseSoundChannel:Stop()
				self.UseSoundChannel = nil
			end
		end
		if IsValid(target) and target:IsPlayer() then
			target.DefibActive = nil
			if target.ActiveDefibWeapon == self then target.ActiveDefibWeapon = nil end
			if not IsValid(target.FakeRagdoll) then
				target:SetAllowWeaponsInVehicle(true)
				target:SetNW2Bool("Defib_SurgeryIdle", false)
			end
		end

		local victim = (self.UseMode == 1) and owner or target

		if inSafePeriod then
    		if IsValid(owner) then
        		owner:EmitSound("weapons/eft/defib/aedfinish.wav", 75, 100, 1)
    		end
		end
		if not inSafePeriod and IsValid(victim) and victim.organism then
			local org = victim.organism
			org.painadd = (org.painadd or 0) + 45
			org.shock = (org.shock or 0) + 10
			org.heart = math.min((org.heart or 0) + 0.1, 1)

			org.arrhythmia = math.max(org.arrhythmia or 0, 0.35)
			org.heartStrain = (org.heartStrain or 0) + 0.25
			if victim == owner then
				local cancelst = Cancel_self[math.random(#Cancel_self)]
				owner:EmitSound("ambient/energy/spark1.wav", 60, math.random(80, 90))
				owner:Notify(cancelst, 3, "defib_fail")
			else
				if force and string.StartWith(reason or "", "condition_worsened") then
					local cancelt = Untreatable_found[math.random(#Untreatable_found)]
					victim:EmitSound("ambient/energy/spark1.wav", 60, math.random(80, 90))
					if IsValid(owner) then owner:Notify(cancelt, 4, "defib_fail_worsened") end
				else
					local cancelt = Cancel[math.random(#Cancel)]
					victim:EmitSound("ambient/energy/spark1.wav", 60, math.random(80, 90))
					if IsValid(owner) then owner:Notify(cancelt, 3, "defib_fail") end
				end
				if victim:IsPlayer() and victim.organism and not victim.organism.otrub then
					if force and string.StartWith(reason or "", "pain_exceeded") then
						local patientMsg = patientPainMsgs[math.random(#patientPainMsgs)]
						victim:Notify(patientMsg, 4, "defib_fail_patient_pain")
					else
						local patientMsg = Cancel_patient[math.random(#Cancel_patient)]
						victim:Notify(patientMsg, 4, "defib_fail_patient")
					end
				end
			end
		end

		self.IsUsing = nil
		self.UseMode = nil
		self.UseStartTime = nil
		self.UseTarget = nil
		self.TargetWasRagdoll = nil
		self.TargetInitialHeartstop = nil
		self.TargetInitialBrain = nil
		self.TargetInitialBlood = nil
		self.ProgressTriggered = nil
		self.NextActionTime = CurTime() + 1.5
		net.Start("Defib_UseCancel")
		net.WriteEntity(self)
		net.Broadcast()
	end

	function SWEP:CompleteUse()
		if not self.IsUsing then return end
		local owner = self:GetOwner()
		local target = self.UseTarget
		if IsValid(owner) then
			owner:SetAllowWeaponsInVehicle(true)
			owner:SetNW2Bool("Defib_SurgeryIdle", false)
			owner.DefibActive = nil
			if owner.ActiveDefibWeapon == self then owner.ActiveDefibWeapon = nil end
			if self.UseSoundChannel then
				self.UseSoundChannel:Stop()
				self.UseSoundChannel = nil
			end
		end
		if IsValid(target) and target:IsPlayer() then
			target.DefibActive = nil
			if target.ActiveDefibWeapon == self then target.ActiveDefibWeapon = nil end
			if not IsValid(target.FakeRagdoll) then
				target:SetAllowWeaponsInVehicle(true)
				target:SetNW2Bool("Defib_SurgeryIdle", false)
			end
		end
		self.IsUsing = nil
		self.UseMode = nil
		self.UseStartTime = nil
		local shouldDefib = IsValid(target) and target.organism
		if shouldDefib then
			local defibbed = self:Defibrillate(target)
			if defibbed then
				if IsValid(owner) then
					owner:Notify(Success_Defib[math.random(#Success_Defib)], 4, "defib_success")
				end
				if target:IsPlayer() and target ~= owner and target.organism and not target.organism.otrub then
					target:Notify(Success_patient[math.random(#Success_patient)], 4, "defib_success_patient")
				end
			else
				if IsValid(owner) then
					owner:Notify(Untreatable_found[math.random(#Untreatable_found)], 3, "defib_partial")
				end
			end
		end
		self.UseTarget = nil
		self.TargetWasRagdoll = nil
		self.TargetInitialHeartstop = nil
		self.TargetInitialBrain = nil
		self.TargetInitialBlood = nil
		self.NextActionTime = CurTime() + 2.0
		net.Start("Defib_UseComplete")
		net.WriteEntity(self)
		net.Broadcast()
	end

	function SWEP:Defibrillate(ent)
		if not IsValid(ent) then return false end
		local org = ent.organism
		if not org then return false end
		if self.modeValues[1] <= 0 then return false end
		local canDefib, reason = self:CanDefibTarget(ent)
		if not canDefib then return false end
		self.modeValues[1] = self.modeValues[1] - 1
		if self.SetNetVar then self:SetNetVar("modeValues", self.modeValues) end

		org.consciousness = math.max(org.consciousness or 0, 0.3)
		org.painadd = (org.painadd or 0) + 60
		org.shock = (org.shock or 0) + 10
		org.immobilization = math.max(org.immobilization or 0, 10)

		org.fibrillation = false
		org.arrhythmia = 0
		org.heartStrain = math.max((org.heartStrain or 0) - 0.2, 0)
		org.deathStateKilled = nil
		org.defibDeathGrace = CurTime() + 45
		org.deathStateEnd = math.max(org.deathStateEnd or 0, org.defibDeathGrace)

		if org.heartstop then
			if math.random(100) <= 20 then
				org.heartstop = false
				org.heartstoptime = nil
				org.lungsfunction = true
				org.pulse = math.max(org.pulse or 0, 70)
				org.heartbeat = math.max(org.heartbeat or 0, 70)
				org.otrub = false
				org.needotrub = false
				org.bloodPressure = math.max(org.bloodPressure or 0, 65)
				org.myocardialOxygen = math.max(org.myocardialOxygen or 0, 0.35)
			else
				org.bloodPressure = math.max(org.bloodPressure or 0, 35)
				org.myocardialOxygen = math.max(org.myocardialOxygen or 0, 0.2)
			end
		else
			org.heartstop = false
			org.heartstoptime = nil
			org.lungsfunction = true
			org.pulse = math.max(org.pulse or 0, 70)
			org.heartbeat = math.max(org.heartbeat or 0, 70)
			org.otrub = false
			org.needotrub = false
			org.bloodPressure = math.max(org.bloodPressure or 0, 65)
			org.myocardialOxygen = math.max(org.myocardialOxygen or 0, 0.35)
		end

		net.Start("Defib_Shock")
		net.WriteEntity(ent)
		net.Broadcast()
		ent:EmitSound("weapons/eft/defib/aedfinish.wav", 75, 100, 1)
		ent:EmitSound("ambient/energy/newspark04.wav", 60, 110, 0.8)

		local spark = ents.Create("env_spark")
		if IsValid(spark) then
			local pos = IsValid(ent.FakeRagdoll) and ent.FakeRagdoll:GetPos() or ent:GetPos()
			spark:SetPos(pos + Vector(0, 0, 40))
			spark:SetKeyValue("spawnflags", "192")
			spark:SetKeyValue("traillength", "1")
			spark:SetKeyValue("magnitude", "3")
			spark:Spawn()
			spark:Fire("SparkOnce", "", 0)
			spark:Fire("Kill", "", 0.2)
		end

		local ragdoll = (IsValid(ent) and ent:Alive() and ent.FakeRagdoll) or (ent:IsRagdoll() and ent or nil)
		if IsValid(ragdoll) and ragdoll.organism then
			local time = math.random(0.5, 1)
			local shocked = CurTime() + time
			local i = 1
			local max = math.Round(time * 80)
			timer.Create("DefibTasering" .. ent:EntIndex(), 0.01, max, function()
				i = i + 1
				if not IsValid(ragdoll) or not ragdoll.organism then return end
				local spine2 = ragdoll:GetPhysicsObjectNum(ragdoll:TranslateBoneToPhysBone(ragdoll:LookupBone("ValveBiped.Bip01_Spine2")))
				local ang = spine2:GetAngles()
				ang:Add(AngleRand(-10, 10))
				ang:RotateAroundAxis(ang:Up(), 180)
				local mul = 1000 * ragdoll.organism.pulse / 70
				local damp = 50
				hg.ShadowControl(ragdoll, 3, 0.001, ang, mul, damp, vector_origin, 0, 0)
				hg.ShadowControl(ragdoll, 4, 0.001, ang, mul, damp, vector_origin, 0, 0)
				hg.ShadowControl(ragdoll, 5, 0.001, ang, mul, damp, vector_origin, 0, 0)
				hg.ShadowControl(ragdoll, 2, 0.001, ang, mul, damp, vector_origin, 0, 0)
				hg.ShadowControl(ragdoll, 6, 0.001, ang, mul, damp, vector_origin, 0, 0)
				hg.ShadowControl(ragdoll, 7, 0.001, ang, mul, damp, vector_origin, 0, 0)
				hg.ShadowControl(ragdoll, 8, 0.001, ang, mul, damp, vector_origin, 0, 0)
				hg.ShadowControl(ragdoll, 9, 0.001, ang, mul, damp, vector_origin, 0, 0)
				hg.ShadowControl(ragdoll, 11, 0.001, ang, mul, damp, vector_origin, 0, 0)
				hg.ShadowControl(ragdoll, 12, 0.001, ang, mul, damp, vector_origin, 0, 0)
			end)
		end

		if self.modeValues[1] <= 0 and self.ShouldDeleteOnFullUse then
			local owner = self:GetOwner()
			if IsValid(owner) then owner:SelectWeapon("weapon_hands_sh") end
			self:SpawnGarbage()
			self:Remove()
		end
		return true
	end

	function SWEP:PrimaryAttack()
		if self.IsUsing or (self.NextActionTime and self.NextActionTime > CurTime()) then return end
		self:StartUse(1)
	end

	function SWEP:SecondaryAttack()
		if self.IsUsing or (self.NextActionTime and self.NextActionTime > CurTime()) then return end
		self:StartUse(2)
	end

	function SWEP:Holster(wep)
		if self.IsUsing then self:CancelUse() end
		return true
	end

	function SWEP:OnRemove()
		if self.IsUsing then self:CancelUse() end
	end

	-- ==========================
	-- 地上使用功能
	-- ==========================
	local IsValid, hg, timer, math, AngleRand = IsValid, hg, timer, math, AngleRand
	local mRandom, mRand = math.random, math.Rand

	local function DefibFailSafe(ply)
		if not IsValid(ply) then return end
		ply:SetNW2Bool("DefibFloorUsing", false)
		if timer.Exists("DefibFloorUse_" .. ply:SteamID64()) then timer.Remove("DefibFloorUse_" .. ply:SteamID64()) end
		if timer.Exists("DefibFloorUseCheck_" .. ply:SteamID64()) then timer.Remove("DefibFloorUseCheck_" .. ply:SteamID64()) end
		if IsValid(ply:GetNetVar("carryent2")) then
			local carryEnt = ply:GetNetVar("carryent2")
			ply:SetNetVar("carryent2", NULL)
			ply:SetNetVar("carrybone2", nil)
			ply:SetNetVar("carrymass2", 0)
			ply:SetNetVar("carrypos2", nil)
			if heldents then heldents[carryEnt:EntIndex()] = nil end
		end
		ply.DefibActive = nil
		ply:SetAllowWeaponsInVehicle(true)
		ply:SetNW2Bool("Defib_SurgeryIdle", false)
		ply:SetNW2Bool("Defib_SurgeryIdleCrouch", false)
		if ply.ActiveDefibWeapon then
			local defib = ply.ActiveDefibWeapon
			if IsValid(defib) then
				defib.IsUsing = nil
				defib.UseMode = nil
				defib.UseStartTime = nil
				defib.UseTarget = nil
				defib.TargetWasRagdoll = nil
				defib.TargetInitialHeartstop = nil
				defib.TargetInitialBrain = nil
				defib.TargetInitialBlood = nil
				defib.ProgressTriggered = nil
				defib.FloorUseOwner = nil
				defib.NextActionTime = CurTime() + 1.5
				if defib.UseSoundChannel then
					defib.UseSoundChannel:Stop()
					defib.UseSoundChannel = nil
				end
			end
			ply.ActiveDefibWeapon = nil
		end
	end

	local function DefibSafeCheck(ply, ent)
		if not IsValid(ply) or not ply:Alive() then return false end
		if not IsValid(ent) or ent:GetClass() ~= "weapon_defibrillator" then return false end
		if not ply:GetNW2Bool("DefibFloorUsing", false) then return false end
		if ent:GetPos():DistToSqr(ply:GetPos()) > 14400 then
			DefibFailSafe(ply)
			return false
		end
		local org = ply.organism
		if org then
			local leftGood = (org.larm or 0) <= 0.5 and not org.larmdislocation and not org.larmamputated
			local rightGood = (org.rarm or 0) <= 0.5 and not org.rarmdislocation and not org.rarmamputated
			if not (leftGood or rightGood) then
				DefibFailSafe(ply)
				return false
			end
		end
		if (ply:GetNetVar("carryent2") ~= ent and not IsValid(ply.FakeRagdoll)) then DefibFailSafe(ply) return false end
		if org and org.pain > 70 then
			DefibFailSafe(ply)
			return false
		end
		return true
	end

	local function DefibPunishCancel(ply, ent, reason)
		if not IsValid(ply) or not ply.organism then return end
		local org = ply.organism
		local elapsed = 0
		if IsValid(ent) and ent.UseStartTime then
			elapsed = CurTime() - ent.UseStartTime
		end
		local inSafePeriod = (elapsed < (ent.SafeCancelTime or 4.5))
		if inSafePeriod then
			if IsValid(ply) then
				ply:EmitSound("weapons/eft/defib/aedfinish.wav", 75, 100, 1)
			end
			return
		end
		org.painadd = (org.painadd or 0) + 15
		org.shock = (org.shock or 0) + 10
		org.heart = math.min((org.heart or 0) + 0.1, 1)
		ply:EmitSound("ambient/energy/spark1.wav", 60, mRandom(80, 90))
		local cancelst = Cancel_self[mRandom(#Cancel_self)]
		ply:Notify(cancelst, 3, "defib_fail")
		if IsValid(ent) then
			net.Start("Defib_UseCancel")
			net.WriteEntity(ent)
			net.Broadcast()
		end
	end

	concommand.Add("hg_defib_flooruse", function(ply, cmd, args)
		if not IsValid(ply) or not ply:Alive() then return end
		local org = ply.organism
		if not org then return end
		if org.rarmamputated and org.larmamputated then return end
		local ent = hg.eyeTrace(ply).Entity
		if not IsValid(ent) or ent:GetClass() ~= "weapon_defibrillator" then return end
		if ent:GetPos():DistToSqr(ply:GetPos()) > 1000 then return end
		if ent.IsUsing then return end
		if ent.NextActionTime and ent.NextActionTime > CurTime() then return end
		if ent.LastNoArrestTime and CurTime() - ent.LastNoArrestTime < 1.0 then return end
		if org.pain > 70 then return end
		local leftGood = (org.larm or 0) <= 0.5 and not org.larmdislocation and not org.larmamputated
		local rightGood = (org.rarm or 0) <= 0.5 and not org.rarmdislocation and not org.rarmamputated
		if not (leftGood or rightGood) then
			ply:Notify(Cancel_arm[mRandom(#Cancel_arm)], 3, "defib_fail")
			return
		end
		local canDefib, reason = ent:CanDefibTarget(ply)
		if not canDefib then
			ent.LastNoArrestTime = CurTime()
			local msgs = Untreatable_reasons[reason]
			if msgs then
				ply:Notify(msgs[mRandom(#msgs)], 4, "defib_untreatable")
			end
			return
		end
		local phys = ent:GetPhysicsObject()
		if not IsValid(phys) then return end
		hg.SetCarryEnt2(ply, ent, 0, phys:GetMass(), vector_origin,
			ply:GetAimVector() * 10 + ply:GetUp() * -25 + ply:GetShootPos(), ply:EyeAngles())
		ply:SetNW2Bool("DefibFloorUsing", true)
		ply.DefibActive = true
		ply:SetAllowWeaponsInVehicle(false)
		ply:SetNW2Bool("Defib_SurgeryIdleCrouch", true)
		ply:SetNW2Bool("Defib_SurgeryIdle", true)
		ent.UseTarget = ply
		ent.FloorUseOwner = ply
		ent.ActiveDefibWeapon = ent
		ply.ActiveDefibWeapon = ent
		ent:RecordTargetHealth(ply)
		ent.ProgressTriggered = {}
		ent.UseSoundChannel = CreateSound(ply, ent.UseSound)
		if ent.UseSoundChannel then ent.UseSoundChannel:Play() end
		ent.IsUsing = true
		ent.UseMode = 1
		ent.UseStartTime = CurTime()
		ent.TargetWasRagdoll = false
		ply:EmitSound("physics/body/body_medium_impact_soft" .. mRandom(7) .. ".wav", 55)
		ply:ViewPunch(AngleRand(-2, 2))
		net.Start("Defib_UseStart")
		net.WriteEntity(ent)
		net.WriteFloat(ent.UseDuration)
		net.Broadcast()
		timer.Create("DefibFloorUse_" .. ply:SteamID64(), ent.UseDuration + mRand(0.2, 0.8), 1, function()
			if not DefibSafeCheck(ply, ent) then
				DefibFailSafe(ply)
				return
			end
			ply:EmitSound("physics/body/body_medium_impact_soft" .. mRandom(7) .. ".wav", 55)
			ply:ViewPunch(AngleRand(-2, 2))
			if IsValid(ply:GetNetVar("carryent2")) then
				local carryEnt = ply:GetNetVar("carryent2")
				ply:SetNetVar("carryent2", NULL)
				ply:SetNetVar("carrybone2", nil)
				ply:SetNetVar("carrymass2", 0)
				ply:SetNetVar("carrypos2", nil)
				if heldents then heldents[carryEnt:EntIndex()] = nil end
			end
			ply:SetAllowWeaponsInVehicle(true)
			ply:SetNW2Bool("Defib_SurgeryIdleCrouch", false)
			ply:SetNW2Bool("Defib_SurgeryIdle", false)
			ply.DefibActive = nil
			ent.IsUsing = nil
			ent.UseMode = nil
			ent.UseStartTime = nil
			local defibbed = ent:Defibrillate(ply)
			if defibbed then
				ply:Notify(Success_Defib[mRandom(#Success_Defib)], 4, "defib_success")
			else
				ply:Notify(Untreatable_found[mRandom(#Untreatable_found)], 3, "defib_partial")
			end
			ent.UseTarget = nil
			ent.TargetWasRagdoll = nil
			ent.TargetInitialHeartstop = nil
			ent.TargetInitialBrain = nil
			ent.TargetInitialBlood = nil
			ent.FloorUseOwner = nil
			ent.NextActionTime = CurTime() + 2.0
			if ent.UseSoundChannel then
				ent.UseSoundChannel:Stop()
				ent.UseSoundChannel = nil
			end
			ply.ActiveDefibWeapon = nil
			ply:SetNW2Bool("DefibFloorUsing", false)
			net.Start("Defib_UseComplete")
			net.WriteEntity(ent)
			net.Broadcast()
			if timer.Exists("DefibFloorUseCheck_" .. ply:SteamID64()) then timer.Remove("DefibFloorUseCheck_" .. ply:SteamID64()) end
		end)
		timer.Create("DefibFloorUseCheck_" .. ply:SteamID64(), 0.5, math.ceil((ent.UseDuration + 1) / 0.5), function()
			if not IsValid(ply) or not IsValid(ent) then
				DefibFailSafe(ply)
				return
			end
			if ply:KeyDown(IN_RELOAD) then
				DefibPunishCancel(ply, ent, "reload_cancel")
				DefibFailSafe(ply)
				return
			end
			if not DefibSafeCheck(ply, ent) then
				DefibPunishCancel(ply, ent, "unsafe")
				DefibFailSafe(ply)
				return
			end
			if ent.IsUsing and ent.UseStartTime then
				local elapsed = CurTime() - ent.UseStartTime
				local progress = elapsed / ent.UseDuration
				ent.ProgressTriggered = ent.ProgressTriggered or {}
				local threshold = 0.75
				local key = "0.75"
				if progress >= threshold and not ent.ProgressTriggered[key] and elapsed >= ent.SafeCancelTime then
					ent.ProgressTriggered[key] = true
					local msg = Progress_self[threshold][mRandom(#Progress_self[threshold])]
					ply:Notify(msg, 3, "defib_progress_" .. key)
				end
			end
		end)
	end)

	hook.Add("StartCommand", "defibflooruse", function(ply, cmd)
		if IsValid(ply) and ply:Alive() and ply:GetNW2Bool("DefibFloorUsing", false) and not IsValid(ply.FakeRagdoll) then
			cmd:AddKey(IN_DUCK)
			cmd:RemoveKey(IN_JUMP)
		end
	end)

	hook.Add("StartCommand", "Defib_SurgeryFreeze", function(ply, cmd)
		if ply:GetNW2Bool("Defib_SurgeryIdle", false) and not IsValid(ply.FakeRagdoll) then
			cmd:ClearMovement()
			cmd:SetForwardMove(0)
			cmd:SetSideMove(0)
			cmd:SetUpMove(0)
			cmd:RemoveKey(IN_JUMP)
			cmd:RemoveKey(IN_SPEED)
			cmd:RemoveKey(IN_WALK)
		end
	end)

	hook.Add("PlayerDeath", "Defib_FloorUseDeathCleanup", function(ply)
		if ply:GetNW2Bool("DefibFloorUsing", false) then
			local ent = ply.ActiveDefibWeapon
			if IsValid(ent) then DefibPunishCancel(ply, ent, "death") end
		end
		ply:SetNW2Bool("Defib_SurgeryIdleCrouch", false)
		ply:SetNW2Bool("Defib_SurgeryIdle", false)
		DefibFailSafe(ply)
	end)

	hook.Add("PlayerDisconnected", "Defib_FloorUseDisconnectCleanup", function(ply)
		DefibFailSafe(ply)
	end)
end

if CLIENT then
	net.Receive("Defib_UseStart", function()
		local ent = net.ReadEntity()
		local duration = net.ReadFloat()
		if ent == LocalPlayer():GetActiveWeapon() then
			-- 显示进度条
		end
	end)
	net.Receive("Defib_UseCancel", function()
		local ent = net.ReadEntity()
		if ent == LocalPlayer():GetActiveWeapon() then
			-- 清除进度条
		end
	end)
	net.Receive("Defib_UseComplete", function()
		local ent = net.ReadEntity()
		if ent == LocalPlayer():GetActiveWeapon() then
			-- 完成提示
		end
	end)

	hook.Add("PlayerBindPress", "Defib_BlockInput", function(ply, cmd)
		if ply.DefibActive then
			cmd:AddKey(IN_DUCK)
			cmd:RemoveKey(IN_JUMP)
			cmd:RemoveKey(IN_FORWARD)
			cmd:RemoveKey(IN_BACK)
			cmd:RemoveKey(IN_MOVELEFT)
			cmd:RemoveKey(IN_MOVERIGHT)
			cmd:RemoveKey(IN_ATTACK)
			cmd:RemoveKey(IN_ATTACK2)
		end
	end)

	hook.Add("CalcMainActivity", "Defib_SurgeryIdleAnim", function(ply, velocity)
		if ply:GetNW2Bool("Defib_SurgeryIdleCrouch", false) then
			return ACT_HL2MP_IDLE_CROUCH, -1
		elseif ply:GetNW2Bool("Defib_SurgeryIdle", false) then
			if ply:KeyDown(IN_DUCK) then
				return ACT_HL2MP_IDLE_CROUCH, -1
			else
				return ACT_HL2MP_IDLE_SLAM, -1
			end
		end
	end)

	-- ========== 径向菜单 ==========
	hook.Add("radialOptions", "Defib_UseOnFloor", function()
		if not lply:Alive() or not lply.organism or lply.organism.otrub then return end
		local org = lply.organism
		if org.pain > 70 or (org.rarmamputated and org.larmamputated) then return end
		local ent = hg.eyeTrace(lply).Entity
		if not IsValid(ent) then return end
		if ent:GetClass() ~= "weapon_defibrillator" then return end
		if lply:GetPos():DistToSqr(ent:GetPos()) > 6000 then return end
		if ent.IsUsing then return end
		local canDefib = false
		if org.heartstop or org.pulse <= 32.5 or org.fibrillation or (org.arrhythmia or 0) > 0.65 then
			canDefib = true
		end
		if not canDefib then return end
		local defib = lply:GetWeapon("weapon_defibrillator")
		local L = function(key, ...) return IsValid(defib) and defib:Tr(lply, key, ...) or key end
		local tbl = {
			function() RunConsoleCommand("hg_defib_flooruse") end,
			L("USE_DEFIB")
		}
		hg.radialOptions[#hg.radialOptions + 1] = tbl
	end)

	-- 由于除颤器没有"取出"或"补充"功能，但可能共用去绷带/止血带功能？
	-- 我们添加去绷带/止血带（如果除颤器有的话，但原文件没有），所以跳过
end