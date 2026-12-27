if SERVER then 
	AddCSLuaFile() 
	util.AddNetworkString("Surv_UseStart")
	util.AddNetworkString("Surv_UseCancel")
	util.AddNetworkString("Surv_UseComplete")
	util.AddNetworkString("Surv_RemoveBandages")
	util.AddNetworkString("Surv_RemoveTourniquets")
end

-- 客户端创建语言ConVar (带userinfo标记, 服务器可读取)
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_medbase"
SWEP.PrintName = "Полевой хирургический набор Surv12"
SWEP.Instructions = [[
Усовершенствованный хирургический набор с дополнительными качественными инструментами, позволяет лечить серьёзные ранения прямо на поле боя.
Внутри бинты, жгуты и инъекторы морфина.
Нужно 14 секунд на восстановление, иначе состояние ухудшится.
Во время лечения нельзя двигаться.
ЛКМ — применить на себя,
ПКМ — применить на другого.
]]
SWEP.Category = "IEM: медицина — аптечки"
SWEP.Spawnable = true
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.HoldType = "normal"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/sweps/eft/surgicalkit/survival_first_aid_rollup_kit.mdl"
if CLIENT then
	SWEP.WepSelectIcon = Material("surv12.png")
	SWEP.IconOverride = "entities/weapon_eft_surv12.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(10.5, 1, 0)
SWEP.offsetAng = Angle(90, 0, 180)
SWEP.modes = 5
SWEP.modeNames = {
	[1] = "bandaging",
	[2] = "suturing materials",
	[3] = "tranexamic acid",
	[4] = "tourniquet",
	[5] = "morphine",
}
SWEP.ofsV = Vector(-2,-10,8)
SWEP.ofsA = Angle(90,-90,90)

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "Surv12 野战手术包",
		INSTRUCTIONS = [[先进的野战手术包，配备额外的高质量工具，可在战场上处理严重创伤。
内含绷带、止血带和吗啡注射器。
需要14秒完成治疗，否则伤势会恶化。
治疗期间不能移动。
左键自我使用，
右键对他人使用。]],
		MODE_BANDAGING = "绷带",
		MODE_SUTURING_MATERIALS = "缝合材料",
		MODE_TRANEXAMIC_ACID = "止血酸",
		MODE_TOURNIQUET = "止血带",
		MODE_MORPHINE = "吗啡",
		REFILL_NOTHING = "没有可补充的物品！",
		NO_BANDAGES_LEFT = "绷带已用完！",
		NO_SUTURE_LEFT = "缝合材料已用完！",
		NO_TRANEXAMIC_ACID_LEFT = "止血酸已用完！",
		NO_TOURNIQUETS_LEFT = "止血带已用完！",
		NO_MORPHINE_LEFT = "吗啡已用完！",
		TAKE_BANDAGE = "取出绷带",
		TAKE_CMS = "取出 CMS 手术包",
		TAKE_APTECHKA = "取出 Aptechka 急救包",
		TAKE_TRANEXAMIC_ACID = "取出止血酸",
		TAKE_TOURNIQUET = "取出止血带",
		TAKE_MORPHINE = "取出吗啡",
		REFILL_SURV12 = "补充 Surv12",
		SURV12_OPTIONS = "Surv12 选项",
		USE_SURGICAL_KIT = "使用手术包",
		REMOVE_BANDAGES_SELF = "去除绷带（自己）",
		REMOVE_BANDAGES_OTHER = "去除 %s 的绷带",
		REMOVE_TOURNIQUETS_SELF = "去除止血带（自己）",
		REMOVE_TOURNIQUETS_OTHER = "去除 %s 的止血带",
	},
	["en"] = {
		PRINT_NAME = "Полевой хирургический набор Surv12",
		INSTRUCTIONS = [[
Усовершенствованный хирургический набор с дополнительными качественными инструментами, позволяет лечить серьёзные ранения прямо на поле боя.
Внутри бинты, жгуты и инъекторы морфина.
Нужно 14 секунд на восстановление, иначе состояние ухудшится.
Во время лечения нельзя двигаться.
ЛКМ — применить на себя,
ПКМ — применить на другого.
]],
		MODE_BANDAGING = "Полевой хирургический набор Surv12",
		MODE_SUTURING_MATERIALS = "Полевой хирургический набор Surv12",
		MODE_TRANEXAMIC_ACID = "Полевой хирургический набор Surv12",
		MODE_TOURNIQUET = "Полевой хирургический набор Surv12",
		MODE_MORPHINE = "Полевой хирургический набор Surv12",
		REFILL_NOTHING = "Nothing to refill!",
		NO_BANDAGES_LEFT = "No bandages left!",
		NO_SUTURE_LEFT = "No suturing materials left!",
		NO_TRANEXAMIC_ACID_LEFT = "No tranexamic acid left!",
		NO_TOURNIQUETS_LEFT = "No tourniquets left!",
		NO_MORPHINE_LEFT = "No morphine left!",
		TAKE_BANDAGE = "Take Bandage",
		TAKE_CMS = "Take CMS Kit",
		TAKE_APTECHKA = "Take Aptechka",
		TAKE_TRANEXAMIC_ACID = "Take Tranexamic Acid",
		TAKE_TOURNIQUET = "Take Tourniquet",
		TAKE_MORPHINE = "Take Morphine",
		REFILL_SURV12 = "Refill Surv12",
		SURV12_OPTIONS = "Surv12 Options",
		USE_SURGICAL_KIT = "Use Surgical Kit",
		REMOVE_BANDAGES_SELF = "Remove Bandages (Self)",
		REMOVE_BANDAGES_OTHER = "Remove %s's Bandages",
		REMOVE_TOURNIQUETS_SELF = "Remove Tourniquets (Self)",
		REMOVE_TOURNIQUETS_OTHER = "Remove %s's Tourniquets",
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
function SWEP:Tr(ply, key, ...)
	local lang = self:GetLang(ply)
	local dict = self.Languages[lang] or self.Languages["en"]
	local str = dict[key] or key
	if ... then
		str = string.format(str, ...)
	end
	return str
end

-- 根据持有者语言动态更新 PrintName / Instructions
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
	self.CurrentLang = ""
	self.modeValues = { 
		[1] = 520,
		[2] = 8,
		[3] = 40,
		[4] = 8,
		[5] = 8,
	}
	self.LastNoInjuryTime = 0

	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
end

SWEP.modeValuesdef = { 
	[1] = {520,true},
	[2] = {8,true},
	[3] = {40,true},
	[4] = {8,true},
	[5] = {8,false},
}

SWEP.ShouldDeleteOnFullUse = false
SWEP.weaponInvCategory = 2

SWEP.UseDuration = 14
SWEP.UseSound = "weapons/eft/surgicalkit/suturing.wav"
SWEP.DeploySnd = "weapons/eft/item_medkit_salewa_00_draw.wav"

local math = math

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

		if target:IsPlayer() and not target:Alive() then
			self:CancelUse()
			return
		end

		local targetIsRagdoll = target.FakeRagdoll and true or false
		if targetIsRagdoll ~= self.TargetWasRagdoll then
			self:CancelUse()
			return
		end

		if target.FakeRagdoll and IsValid(target.FakeRagdoll) then
			local vel = target.FakeRagdoll:GetVelocity()
			local speed = vel:Length2D()
			if speed > 10 then
				self:CancelUse()
				return
			end
		elseif target:IsRagdoll() and not target:IsPlayer() then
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

		if target:IsPlayer() and target.organism and target.organism.pain > 80 then
			self:CancelUse(true, "pain_exceeded_target")
			return
		end

		if owner:IsPlayer() and owner.organism and owner.organism.pain > 80 then
			self:CancelUse(true, "pain_exceeded_owner")
			return
		end

		self:CheckProgressMonologue()

		if target:IsPlayer() and target:Alive() and target.organism then
			local org = target.organism
			self.NextPainAdd = self.NextPainAdd or 0
			if CurTime() >= self.NextPainAdd then
				self.NextPainAdd = CurTime() + 0.5
				local isSelfSurgery = (target == owner)
				local painIncrease = isSelfSurgery and 1.5 or 0.8
				org.painadd = (org.painadd or 0) + painIncrease
			end
		end

		if CurTime() >= self.UseStartTime + self.UseDuration then
			self:CompleteUse()
		end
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

local surv12RefillBandages = {
	"weapon_bandage_sh",
	"weapon_bandage_roll",
	"weapon_bandage_roll_large",
	"weapon_bigbandage_sh",
	"weapon_bandage_package",
}

local surv12RefillMeds = {
	{mode = 5, weapons = {"weapon_morphine_injector"}},
	{mode = 4, weapons = {"weapon_tourniquet"}},
}

if SERVER then
	local Healthy = {
		"There's nothing serious to fix here.",
		"All wounds seem already treated.",
		"Why am I holding this?",
		"I should save this for when it's really needed.",
		"No need for surgery.",
		"Cause another injury,hum?",
		"My kit stays in the bag. Nothing to do.",
		"I'd just be wasting supplies.",
		"I didn't see any wounds.",
		"Kept waiting,huh? No wounds, it's fine.",
		"Nah, Why am I doing this?",
	}

	local Cancel_patient = {
		"My wounds... they're WORSE now!",
		"The needle... it tore something... I can feel it...",
		"The pain... it's worse than before... MUCH worse...",
		"Please... PLEASE come back... I can't die like this...",
		"All that suffering... for NOTHING...",
		"The stitches... they ripped... I'm tearing open...",
		"The blood... there's so much more blood now...",
	}

	local Cancel_self = {
		"Damn...ahhh! The needle is killing me!",
		"Why didn't I choose that bandage?!",
		"Damn it, Why at this time?!",
		"My wounds...they're still bleeding!",
		"I should check around next time...",
		"Have more important things to do.",
		"No! My wounds!",
		"Worse...",
	}

	local Cancel_arm = {
		"The trembling hands are perfectly balanced? Kidding me.",
		"My arms are broken,I can't do it...",
		"I hate my stupid arms!",
		"Better to call a doctor for me.",
		"Arms are too heavy...",
		"Someone help me...please...",
		"Why am I still here...just to suffer?",
	}

	local Cancel_lay = {
		"I don't think I can do this while I'm laying.",
		"What if I fall asleep during surgery?",
		"What a foolish position to do this.",
		"I'd better to get up.",
		"No, I can't catch my limbs.",
		"Too far to catch.",
		"Why do this while lying down? It's so inconvenient.",
	}

	local Cancel_move = {
		"Hey! Don't move!",
		"I can't doing it while moving!",
		"Calm down!",
		"No! Wait!",
	}

	local Cancel = {
		"Sorry!",
		"Forgive me, ok?",
		"No! The needle slipped!",
		"Hold on...hold on...",
		"Keep awake, don't sleep.",
		"The wounds tore open even more!",
		"I don't think I should have stopped...",
		"I hope this won't make it worse...",
	}

	local Untreatable_wounds = {
		"This is beyond what I can fix with a needle and thread...",
		"This needs a proper surgeon, not a field kit.",
		"I can't fix this... it's too deep.",
		"Shit... this isn't something I can stitch up.",
		"God damn it... why did it have to be this bad?",
		"No... no, I can't do this. Not here.",
		"This wound is laughing at my kit...",
		"I can survive, I'm ok!",
	}

	local Untreatable_found = {
		"I did what I could, but some injuries remain...",
		"Damn it...the wounds are too terrible to fix...",
		"This is the far that a field kit can do...",
	}

	local Progress_self = {
		[0.75] = {
			"Okay... okay, I can do this. Just like they showed us.",
			"Steady hands... steady hands...",
			"Focus... breathe... almost done.",
			"Almost done... just need to tie it off.",
			"The worst is over... I think. Almost done.",
			"I can see the end... just a bit more.",
			"Please hold... please don't start bleeding again.",
			"Made it... I actually made it without passing out.",
		},
	}

	local Progress_other_surgeon = {
		[0.75] = {
			"Hold still... this is going to take a while.",
			"Deep breath... for both of us. Here we go.",
			"The wound's deeper than I thought... but I'm managing.",
			"Almost done. Just need to close this last part.",
			"You're going to make it. Almost finished here.",
			"Last few stitches. Try to stay still just a bit longer.",
			"The worst is behind us now. Just tying off.",
			"Done. That was close, but you'll live.",
			"All set. Take it easy for a while, okay?",
		},
	}

	local Progress_other_patient = {
		[0.75] = {
			"Agh... that needle's cold...",
			"I can feel every stitch... god damn it...",
			"Don't stop... please don't stop now...",
			"Almost done? Please say you're almost done...",
			"I don't know how much longer I can stay still...",
			"Just... finish it... I'm trying not to scream...",
			"Hurts... but do what you have to do...",
			"So close... I can feel it...",
			"You... you actually did it...",
			"I owe you... I owe you big time...",
			"Is it over? Is it really over?",
		},
	}

	local painMsgs = {
		"It's convulsing! I can't hold the needle!",
		"Too much pain! The body is rejecting the surgery!",
		"The pain... it's making thrash around!",
		"I can't operate like this! It's in too much agony!",
		"The stitches tore! Response is too strong!",
	}

	local patientPainMsgs = {
		"MAKE IT STOP! THE PAIN!",
		"I can't take it... it hurts too much...",
		"Please... no more... the pain is unbearable...",
		"AGH! The needle... it's tearing me apart!",
		"I can't... I can't stay still... it hurts!",
	}


	local Remove_Rag = {
		"See ya,bloody rag!",
		"I don't need these anymore.",
		"Wounds are already treated,I don't need these rag.",
	}

	local Remove_Rag_Target = {
		"You don't need these anymore,it's fine.",
		"Your rag are covered by blood,I removed them.",
		"Wounds are already treated,You don't need these rag.",
	}

	-- ==========================
	-- 新增：去除绷带和止血带功能
	-- ==========================

	function SWEP:RemoveBandages(target)
		if not IsValid(target) or not target.organism then return false end

		local hadBandages = target.bandaged_limbs and not table.IsEmpty(target.bandaged_limbs)

		target.bandaged_limbs = {}
		target:SetNetVar("bandaged_limbs", {})

		if IsValid(target.FakeRagdoll) then
			target.FakeRagdoll.bandaged_limbs = {}
			target.FakeRagdoll:SetNetVar("bandaged_limbs", {})
		end

		target:EmitSound("snd_jack_hmcd_bandage.wav", 60, math.random(70, 85))

		return hadBandages
	end

	function SWEP:RemoveTourniquets(target)
		if not IsValid(target) or not target.organism then return false end
		local hadTourniquets = target.tourniquets and #target.tourniquets > 0

		target.tourniquets = {}
		target:SetNetVar("Tourniquets", {})

		if IsValid(target.FakeRagdoll) then
			target.FakeRagdoll.tourniquets = {}
			target.FakeRagdoll:SetNetVar("Tourniquets", {})
		end

		for i, ent in ipairs(hg.TourniquetGuys or {}) do
			if ent == target then
				table.remove(hg.TourniquetGuys, i)
				break
			end
		end
		SetNetVar("TourniquetGuys", hg.TourniquetGuys)

		target:EmitSound("snd_jack_hmcd_bandage.wav", 60, math.random(85, 100))

		return hadTourniquets
	end

	net.Receive("Surv_RemoveBandages", function(len, ply)
		if not IsValid(ply) or not ply:Alive() then return end
		if IsValid(ply.FakeRagdoll) then return end

		local tr = hg.eyeTrace(ply)
		local target = tr.Entity

		if not IsValid(target) or not target.organism then
			target = ply
		end

		if IsValid(target.FakeRagdoll) then return end

		if target ~= ply and ply:GetPos():DistToSqr(target:GetPos()) > 6000 then
			ply:Notify("Too far away.", 2, "surv_remove_fail")
			return
		end

		local surv = ply:GetActiveWeapon()
		if not IsValid(surv) or surv:GetClass() ~= "weapon_surv12" then return end

		local hadBandages = surv:RemoveBandages(target)
		if hadBandages then
			if target == ply then
				ply:Notify(Remove_Rag[math.random(#Remove_Rag)], 3, "surv_remove_bandages")
			else
				ply:Notify(Remove_Rag_Target[math.random(#Remove_Rag_Target)], 3, "surv_remove_bandages")
			end
		end
	end)

	net.Receive("Surv_RemoveTourniquets", function(len, ply)
		if not IsValid(ply) or not ply:Alive() then return end
		if IsValid(ply.FakeRagdoll) then return end

		local tr = hg.eyeTrace(ply)
		local target = tr.Entity

		if not IsValid(target) or not target.organism then
			target = ply
		end

		if IsValid(target.FakeRagdoll) then return end

		if target ~= ply and ply:GetPos():DistToSqr(target:GetPos()) > 6000 then
			ply:Notify("Too far away.", 2, "surv_remove_fail")
			return
		end

		local surv = ply:GetActiveWeapon()
		if not IsValid(surv) or surv:GetClass() ~= "weapon_surv12" then return end

		local hadTourniquets = surv:RemoveTourniquets(target)
		if hadTourniquets then
			if target == ply then
				ply:Notify(Remove_Rag[math.random(#Remove_Rag)], 3, "surv_remove_tourniquets")
			else
				ply:Notify(Remove_Rag_Target[math.random(#Remove_Rag_Target)], 3, "surv_remove_tourniquets")
			end
		end
	end)

	SWEP.HealableLimbs = {
		"lleg", "rleg", "pelvis", "larm", "rarm"
	}

	function SWEP:HasHealableInjuries(ent)
		local org = ent.organism
		if not org then return false end

		if org.arterialwounds and #org.arterialwounds > 0 then
			for _, wound in ipairs(org.arterialwounds) do
				if wound[7] ~= "arteria" then
					return true
				end
			end
		end

		if org.wounds and #org.wounds > 0 then return true end

		for _, limb in ipairs(self.HealableLimbs) do
			if org[limb] and org[limb] > 0 then
				return true
			end
		end

		return false
	end

	function SWEP:GetUntreatableReason(ent)
		local org = ent.organism
		if not org then return nil end

		local reasons = {}

		if org.arterialwounds and #org.arterialwounds > 0 then
			for _, wound in ipairs(org.arterialwounds) do
				if wound[7] == "arteria" then
					table.insert(reasons, "carotid artery")
					break
				end
			end
		end

		if org.chest and org.chest > 0 then
			table.insert(reasons, "chest trauma")
		end

		if org.skull and org.skull > 0 then
			table.insert(reasons, "skull fracture")
		end

		if #reasons > 0 then
			return table.concat(reasons, ", ")
		end

		return nil
	end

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

			local isSelfSurgery = (target == owner)
			local msg

			if isSelfSurgery then
				msg = Progress_self[threshold][math.random(#Progress_self[threshold])]
				owner:Notify(msg, 3, "surgery_progress_" .. key)
			else
				if math.random(100) <= 70 then
					msg = Progress_other_surgeon[threshold][math.random(#Progress_other_surgeon[threshold])]
					owner:Notify(msg, 3, "surgery_progress_surgeon_" .. key)
				end

				if target:IsPlayer() and target.organism and not target.organism.otrub then
					if math.random(100) <= 60 then
						msg = Progress_other_patient[threshold][math.random(#Progress_other_patient[threshold])]
						target:Notify(msg, 3, "surgery_progress_patient_" .. key)
					end
				end
			end
		end
	end

	function SWEP:GetPlayerFromEntity(ent)
		if not IsValid(ent) then return nil end

		if ent:IsPlayer() then
			return ent
		end

		if ent.GetPlayer and isfunction(ent.GetPlayer) then
			local ply = ent:GetPlayer()
			if IsValid(ply) and ply:IsPlayer() then return ply end
		end

		if ent.player and IsValid(ent.player) and ent.player:IsPlayer() then
			return ent.player
		end

		if ent.Owner and IsValid(ent.Owner) and ent.Owner:IsPlayer() then
			return ent.Owner
		end

		if ent.playerOwner and IsValid(ent.playerOwner) and ent.playerOwner:IsPlayer() then
			return ent.playerOwner
		end

		local ply = ent:GetNW2Entity("Player") or ent:GetNWEntity("Player")
		if IsValid(ply) and ply:IsPlayer() then return ply end

		for _, v in ipairs(player.GetAll()) do
			if v.FakeRagdoll == ent then
				return v
			end
		end

		for _, v in ipairs(player.GetAll()) do
			if IsValid(v:GetRagdollEntity()) and v:GetRagdollEntity() == ent then
				return v
			end
		end

		local ragdollOwner = ent:GetNW2Entity("RagdollOwner") or ent:GetNWEntity("RagdollOwner")
		if IsValid(ragdollOwner) and ragdollOwner:IsPlayer() then
			return ragdollOwner
		end

		return nil
	end

	function SWEP:RecordTargetHealth(target)
		if not target.organism then return end
		local org = target.organism
		self.TargetInitialWounds = org.wounds and #org.wounds or 0
		self.TargetInitialBleed = org.bleed or 0
		self.TargetInitialPain = org.pain or 0
	end

	function SWEP:CheckTargetInjuredDuringSurgery(target)
		if not target.organism then return false end
		local org = target.organism
		local currentWounds = org.wounds and #org.wounds or 0
		local currentBleed = org.bleed or 0
		local currentPain = org.pain or 0

		if currentWounds > (self.TargetInitialWounds or 0) then return true end
		if currentBleed > (self.TargetInitialBleed or 0) + 0.5 then return true end
		if currentPain > (self.TargetInitialPain or 0) + 5 then return true end

		return false
	end

	function SWEP:PunishTargetForMoving(target)
		if not IsValid(target) or not target.organism then return end
		local org = target.organism

		if not org.wounds then org.wounds = {} end
		local boneList = {
			"ValveBiped.Bip01_Spine2",
			"ValveBiped.Bip01_L_UpperArm",
			"ValveBiped.Bip01_R_UpperArm",
			"ValveBiped.Bip01_L_Thigh",
			"ValveBiped.Bip01_R_Thigh"
		}
		local woundSize = 2.0 + math.random(1, 3)
		local woundBone = boneList[math.random(#boneList)]
		table.insert(org.wounds, {woundSize, vector_origin, Angle(), woundBone, CurTime()})

		org.stabwounds = (org.stabwounds or 0) + math.random(1, 3)
		org.bleed = (org.bleed or 0) + math.random(1.5, 3)
		org.painadd = (org.painadd or 0) + math.random(10, 20)
		org.fear = (org.fear or 0) + 0.2

		target:SetNetVar("wounds", org.wounds)

		target:EmitSound("snd_jack_hmcd_slash.wav", 60, math.random(70, 90))
	end

	local damageHookRegistered = false
	local function RegisterDamageInterrupt()
		if damageHookRegistered then return end
			damageHookRegistered = true
			hook.Add("EntityTakeDamage", "Surv_SurgeryDamageInterrupt", function(ent, dmginfo)
			if not IsValid(ent) then return end
			local ply = ent:IsPlayer() and ent or nil
			if not ply then return end

			local surv = ply.ActiveSurvWeapon
			if IsValid(surv) and surv.IsUsing and surv:IsValid() then
				surv:CancelUse()
			end
		end)
	end

	function SWEP:StartUse(mode)
		if self.IsUsing then return end
		if self.mode ~= 2 then return end
		if self.NextActionTime and self.NextActionTime > CurTime() then return end
		if self.LastNoInjuryTime and CurTime() - self.LastNoInjuryTime < 1.0 then return end

		local owner = self:GetOwner()
		if not IsValid(owner) or not owner:Alive() then return end
		if self.modeValues[2] <= 0 then return end

		if owner.FakeRagdoll then
			local cancellt = Cancel_lay[math.random(#Cancel_lay)]
			owner:Notify(cancellt, 3, "surgery_fail")
			return
		end

		if owner.organism and owner.organism.pain > 80 then return end

		local org = owner.organism
		if org then
			local leftGood = (org.larm or 0) <= 0.5 and not org.larmdislocation and not org.larmamputated
			local rightGood = (org.rarm or 0) <= 0.5 and not org.rarmdislocation and not org.rarmamputated
			if not (leftGood or rightGood) then
				owner:Notify(Cancel_arm[math.random(#Cancel_arm)], 3, "surgery_fail")
				return
			end
		end

		local target
		if mode == 2 then
			local tr = hg.eyeTrace(owner)
			local traceEnt = tr.Entity

			if IsValid(traceEnt) and traceEnt.organism then
				target = traceEnt
			else
				target = self:GetPlayerFromEntity(traceEnt)
			end

			if not IsValid(target) then
				self.LastNoInjuryTime = CurTime()
				return
			end
			if target == owner then
				self.LastNoInjuryTime = CurTime()
				return
			end
			self.TargetWasRagdoll = target.FakeRagdoll and true or false
		else
			target = owner
			self.TargetWasRagdoll = false
		end

		if not self:HasHealableInjuries(target) then
			self.LastNoInjuryTime = CurTime()
			if IsValid(owner) then
				local untreatable = self:GetUntreatableReason(target)
				if untreatable then
					owner:Notify(Untreatable_wounds[math.random(#Untreatable_wounds)], 4, "surgery_untreatable")
				else
					owner:Notify(Healthy[math.random(#Healthy)])
				end
			end
			return
		end

		if target:IsPlayer() then
			target.SurgeryActive = true
		end

		self.UseTarget = target
		if target:IsPlayer() and target ~= owner and not IsValid(target.FakeRagdoll) then
			target:SetAllowWeaponsInVehicle(false)
			target:SetNW2Bool("Surv_SurgeryIdle", true)
		end
		owner:SetAllowWeaponsInVehicle(false)
		owner:SetNW2Bool("Surv_SurgeryIdle", true)
		owner.SurgeryActive = true

		owner.ActiveSurvWeapon = self
		if target:IsPlayer() then
			target.ActiveSurvWeapon = self
		end
		RegisterDamageInterrupt()

		self:RecordTargetHealth(target)
		self.ProgressTriggered = {}

		self.UseSoundChannel = CreateSound(owner, self.UseSound)
		if self.UseSoundChannel then
			self.UseSoundChannel:Play()
		end

		self.IsUsing = true
		self.UseMode = mode
		self.UseStartTime = CurTime()

		net.Start("Surv_UseStart")
		net.WriteEntity(self)
		net.WriteFloat(self.UseDuration)
		net.Broadcast()
	end

	function SWEP:CancelUse(force, reason)
		if not self.IsUsing then return end
		if self.mode ~= 2 then return end
		local owner = self:GetOwner()
		local target = self.UseTarget

		local progress = 0
		if self.UseStartTime then
			progress = math.min((CurTime() - self.UseStartTime) / self.UseDuration, 1)
		end

		if IsValid(owner) then
			owner:SetAllowWeaponsInVehicle(true)
			owner:SetNW2Bool("Surv_SurgeryIdle", false)
			owner.SurgeryActive = nil
			if owner.ActiveSurvWeapon == self then
				owner.ActiveSurvWeapon = nil
			end
			if self.UseSoundChannel then
				self.UseSoundChannel:Stop()
				self.UseSoundChannel = nil
			end
		end

		if IsValid(target) and target:IsPlayer() then
			target.SurgeryActive = nil
			if target.ActiveSurvWeapon == self then
				target.ActiveSurvWeapon = nil
			end
			if not IsValid(target.FakeRagdoll) then
				target:SetAllowWeaponsInVehicle(true)
				target:SetNW2Bool("Surv_SurgeryIdle", false)
			end
		end

		local victim = (self.UseMode == 2 and IsValid(target)) and target or owner
		if IsValid(victim) and victim.organism then
			local org = victim.organism

			if not org.wounds then org.wounds = {} end
			if not org.arterialwounds then org.arterialwounds = {} end
			
			local boneList = {
				"ValveBiped.Bip01_Spine2",
				"ValveBiped.Bip01_L_UpperArm",
				"ValveBiped.Bip01_R_UpperArm",
				"ValveBiped.Bip01_L_Thigh",
				"ValveBiped.Bip01_R_Thigh"
			}
			
			local woundCount = math.random(3, 5)
			for i = 1, woundCount do
				local woundSize = math.random(15, 30)
				local woundBone = boneList[math.random(#boneList)]
				table.insert(org.wounds, {woundSize, vector_origin, Angle(), woundBone, CurTime()})
			end
			
			if math.random(100) <= 60 then
				local arteryData = {
					{"ValveBiped.Bip01_L_Calf", "ValveBiped.Bip01_L_Thigh"},
					{"ValveBiped.Bip01_R_Calf", "ValveBiped.Bip01_R_Thigh"},
					{"ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_L_UpperArm"},
					{"ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_R_UpperArm"},
				}
				local selected = arteryData[math.random(#arteryData)]
				local childBone = selected[1]
				local parentBone = selected[2]
				
				local childBoneId = victim:LookupBone(childBone)
				if childBoneId then
					local len = victim:BoneLength(childBoneId) or 10
					local localPos = Vector(len * 0.5, 0, 0)
					local localAng = Angle()
					
					local boneWorldPos = victim:GetBonePosition(childBoneId)
					
					table.insert(org.arterialwounds, {
						math.random(20, 35),
						localPos,
						localAng,
						parentBone,
						CurTime(),
						Vector(-100, 0, 0),
						childBone .. "artery"
					})
					victim:SetNetVar("arterialwounds", org.arterialwounds)
					
					net.Start("hg_bloodimpact")
					net.WriteVector(boneWorldPos)
					net.WriteVector(Vector(0, 0, -1))
					net.WriteFloat(50)
					net.WriteInt(1, 8)
					net.Broadcast()
				end
			end

			org.stabwounds = (org.stabwounds or 0) + math.random(3, 6)
			org.painadd = (org.painadd or 0) + math.random(30, 60)
			org.fear = (org.fear or 0) + 0.4

			victim:SetNetVar("wounds", org.wounds)

			if victim == owner then
				local cancelst = Cancel_self[math.random(#Cancel_self)]
				owner:EmitSound("snd_jack_hmcd_slash.wav", 60, math.random(80, 90))
				owner:Notify(cancelst, 3, "surgery_fail")
			else
				if force and reason == "pain_exceeded" then
					local cancelt = painMsgs[math.random(#painMsgs)]
					victim:EmitSound("snd_jack_hmcd_slash.wav", 60, math.random(80, 90))
					if IsValid(owner) then
						owner:Notify(cancelt, 4, "surgery_fail_pain")
					end
				else
					local cancelt = Cancel[math.random(#Cancel)]
					victim:EmitSound("snd_jack_hmcd_slash.wav", 60, math.random(80, 90))
					if IsValid(owner) then
						owner:Notify(cancelt, 3, "surgery_fail")
					end
				end

				if victim:IsPlayer() and victim.organism and not victim.organism.otrub then
					if force and (reason == "pain_exceeded_target" or reason == "pain_exceeded_owner") then
						local patientMsg = patientPainMsgs[math.random(#patientPainMsgs)]
						victim:Notify(patientMsg, 4, "surgery_fail_patient_pain")
					else
						local patientMsg = Cancel_patient[math.random(#Cancel_patient)]
						victim:Notify(patientMsg, 4, "surgery_fail_patient")
					end
				end
			end
		end

		self.IsUsing = nil
		self.UseMode = nil
		self.UseStartTime = nil
		self.UseTarget = nil
		self.TargetWasRagdoll = nil
		self.TargetInitialWounds = nil
		self.TargetInitialBleed = nil
		self.TargetInitialPain = nil
		self.ProgressTriggered = nil
		self.FloorUseOwner = nil
		self.NextActionTime = CurTime() + 1.0

		net.Start("Surv_UseCancel")
		net.WriteEntity(self)
		net.Broadcast()
	end

	function SWEP:CompleteUse()
		if not self.IsUsing then return end
		local owner = self:GetOwner()
		local target = self.UseTarget

		if IsValid(owner) then
			owner:SetAllowWeaponsInVehicle(true)
			owner:SetNW2Bool("Surv_SurgeryIdle", false)
			owner.SurgeryActive = nil
			if owner.ActiveSurvWeapon == self then
				owner.ActiveSurvWeapon = nil
			end
			if self.UseSoundChannel then
				self.UseSoundChannel:Stop()
				self.UseSoundChannel = nil
			end
		end

		if IsValid(target) and target:IsPlayer() then
			target.SurgeryActive = nil
			if target.ActiveSurvWeapon == self then
				target.ActiveSurvWeapon = nil
			end
			if not IsValid(target.FakeRagdoll) then
				target:SetAllowWeaponsInVehicle(true)
				target:SetNW2Bool("Surv_SurgeryIdle", false)
			end
		end

		self.IsUsing = nil
		self.UseMode = nil
		self.UseStartTime = nil

		local shouldHeal = false
		if IsValid(target) and target.organism then
			local currentRagdoll = target.FakeRagdoll and true or false
			if currentRagdoll == self.TargetWasRagdoll then
				shouldHeal = true
			else
				if IsValid(owner) then
					local cancelm = Cancel_move[math.random(#Cancel_move)]
					owner:Notify(cancelm, 3, "surgery_fail")
				end
			end
		end

		if shouldHeal then
			local healed = self:Heal(target, self.mode)
			if not healed then
				if IsValid(owner) then
					local untreatable = self:GetUntreatableReason(target)
					if untreatable then
						owner:Notify(Untreatable_wounds[math.random(#Untreatable_wounds)], 4, "surgery_untreatable")
					else
						owner:Notify(Untreatable_found[math.random(#Untreatable_found)], 3, "surgery_partial")
					end
				end
			end
		end

		self.UseTarget = nil
		self.TargetWasRagdoll = nil
		self.TargetInitialWounds = nil
		self.TargetInitialBleed = nil
		self.TargetInitialPain = nil
		self.FloorUseOwner = nil
		self.NextActionTime = CurTime() + 1.0

		net.Start("Surv_UseComplete")
		net.WriteEntity(self)
		net.Broadcast()
	end

	function SWEP:Heal(ent, mode)
		if ent:IsNPC() then
			self:SpawnGarbage()
			self:NPCHeal(ent, 0.6, "snd_jack_hmcd_bandage.wav")
			return true
		end

		local org = ent.organism
		if not org then return false end
		local owner = self:GetOwner()
		local entOwner = IsValid(owner.FakeRagdoll) and owner.FakeRagdoll or owner

		if self.mode == 2 then
			if self.modeValues[2] <= 0 then return false end

			if not self:HasHealableInjuries(ent) then return false end

			local didSomething = false

			if org.arterialwounds and #org.arterialwounds > 0 then
				local newArterialWounds = {}
				for _, wound in ipairs(org.arterialwounds) do
					if wound[7] == "arteria" then
						table.insert(newArterialWounds, wound)
					else
						org[wound[7]] = 0
						didSomething = true
					end
				end
				org.arterialwounds = newArterialWounds
				org.owner:SetNetVar("arterialwounds", org.arterialwounds)
			end

			if org.wounds and #org.wounds > 0 then
				org.wounds = {}
				org.bleed = 0
				org.owner:SetNetVar("wounds", org.wounds)
				didSomething = true
			end

			for _, limb in ipairs(self.HealableLimbs) do
				if org[limb] and org[limb] > 0 then
					org[limb] = 0
					didSomething = true
				end
			end

			if didSomething then
				self.modeValues[2] = self.modeValues[2] - 1
				if self.SetNetVar then
					self:SetNetVar("modeValues", self.modeValues)
				end
				return true
			end
			return false
		elseif self.mode == 1 then
			if self.modeValues[1] <= 0 then return end
			if self:Bandage(ent, bone) then
			end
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

			org.analgesiaAdd = math.min(org.analgesiaAdd + 1, 4)
			org.temperature = math.max(org.temperature - 1, 34)
			self.modeValues[5] = self.modeValues[5] - 1

			self.NextActionTime = CurTime() + 1
			entOwner:EmitSound("weapons/eft/item_injector_02_injection.wav", 60, math.random(95, 105))
		end

		if self.net_cooldown2 < CurTime() then
			self:SetNetVar("modeValues", self.modeValues)
			self.net_cooldown2 = CurTime() + 0.1
		end
	end

	function SWEP:PrimaryAttack()
		if self.IsUsing or (self.NextActionTime and self.NextActionTime > CurTime()) then return end
		
		if self.mode == 2 then
			self:StartUse(1)
		else
			self:Heal(self:GetOwner(), self.mode)
		end
	end
	
	function SWEP:SecondaryAttack()
		if self.IsUsing or (self.NextActionTime and self.NextActionTime > CurTime()) then return end
		
		if self.mode == 2 then
			self:StartUse(2)
		else
			local tr = hg.eyeTrace(self:GetOwner())
			local target = tr.Entity
			if IsValid(target) and target.organism then
				self:Heal(target, self.mode)
			end
		end
	end

	function SWEP:Holster(wep)
		if self.IsUsing then
			self:CancelUse()
		end
		return true
	end

	function SWEP:OnRemove()
		if self.IsUsing then
			self:CancelUse()
		end
	end

	-- ==========================
	-- 地上使用功能
	-- ==========================

	local IsValid, hg, timer, math, AngleRand = IsValid, hg, timer, math, AngleRand
	local mRandom, mRand = math.random, math.Rand

	local function SurvFailSafe(ply)
		if not IsValid(ply) then return end

		ply:SetNW2Bool("SurvFloorUsing", false)
		if timer.Exists("SurvFloorUse_" .. ply:SteamID64()) then
			timer.Remove("SurvFloorUse_" .. ply:SteamID64())
		end
		if timer.Exists("SurvFloorUseCheck_" .. ply:SteamID64()) then
			timer.Remove("SurvFloorUseCheck_" .. ply:SteamID64())
		end

		if IsValid(ply:GetNetVar("carryent2")) then
			local carryEnt = ply:GetNetVar("carryent2")
			ply:SetNetVar("carryent2", NULL)
			ply:SetNetVar("carrybone2", nil)
			ply:SetNetVar("carrymass2", 0)
			ply:SetNetVar("carrypos2", nil)
			if heldents then
				heldents[carryEnt:EntIndex()] = nil
			end
		end

		ply.SurgeryActive = nil
		ply:SetAllowWeaponsInVehicle(true)
		ply:SetNW2Bool("Surv_SurgeryIdle", false)
		ply:SetNW2Bool("Surv_SurgeryIdleCrouch", false)

		if ply.ActiveSurvWeapon then
			local surv = ply.ActiveSurvWeapon
			if IsValid(surv) then
				surv.IsUsing = nil
				surv.UseMode = nil
				surv.UseStartTime = nil
				surv.UseTarget = nil
				surv.TargetWasRagdoll = nil
				surv.TargetInitialWounds = nil
				surv.TargetInitialBleed = nil
				surv.TargetInitialPain = nil
				surv.ProgressTriggered = nil
				surv.FloorUseOwner = nil
				surv.NextActionTime = CurTime() + 1.0
				if surv.UseSoundChannel then
					surv.UseSoundChannel:Stop()
					surv.UseSoundChannel = nil
				end
			end
			ply.ActiveSurvWeapon = nil
		end
	end

	local function SurvSafeCheck(ply, ent)
		if not IsValid(ply) or not ply:Alive() then return false end
		if not IsValid(ent) or ent:GetClass() ~= "weapon_surv12" then return false end
		if not ply:GetNW2Bool("SurvFloorUsing", false) then return false end

		if ent:GetPos():DistToSqr(ply:GetPos()) > 14400 then
			SurvFailSafe(ply)
			return false
		end

		local org = ply.organism
		if org then
			local leftGood = (org.larm or 0) <= 0.5 and not org.larmdislocation and not org.larmamputated
			local rightGood = (org.rarm or 0) <= 0.5 and not org.rarmdislocation and not org.rarmamputated
			if not (leftGood or rightGood) then
				SurvFailSafe(ply)
				return false
			end
		end

		if (ply:GetNetVar("carryent2") ~= ent and not IsValid(ply.FakeRagdoll)) or dist then SurvFailSafe(ply) return false end

		if org and org.pain > 80 then
			SurvFailSafe(ply)
			return false
		end

		return true
	end

	local function SurvPunishCancel(ply, ent, reason)
		if not IsValid(ply) or not ply.organism then return end

		local org = ply.organism
		if not org.wounds then org.wounds = {} end
		if not org.arterialwounds then org.arterialwounds = {} end

		local boneList = {
			"ValveBiped.Bip01_Spine2",
			"ValveBiped.Bip01_L_UpperArm",
			"ValveBiped.Bip01_R_UpperArm",
			"ValveBiped.Bip01_L_Thigh",
			"ValveBiped.Bip01_R_Thigh"
		}
		
		local woundCount = mRandom(3, 5)
		for i = 1, woundCount do
			local woundSize = mRandom(15, 30)
			local woundBone = boneList[mRandom(#boneList)]
			table.insert(org.wounds, {woundSize, vector_origin, Angle(), woundBone, CurTime()})
		end
		
		if mRandom(100) <= 60 then
			local arteryData = {
				{"ValveBiped.Bip01_L_Calf", "ValveBiped.Bip01_L_Thigh"},
				{"ValveBiped.Bip01_R_Calf", "ValveBiped.Bip01_R_Thigh"},
				{"ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_L_UpperArm"},
				{"ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_R_UpperArm"},
			}
			local selected = arteryData[mRandom(#arteryData)]
			local childBone = selected[1]
			local parentBone = selected[2]
			
			local childBoneId = ply:LookupBone(childBone)
			if childBoneId then
				local len = ply:BoneLength(childBoneId) or 10
				local localPos = Vector(len * 0.5, 0, 0)
				local localAng = Angle()
				
				local boneWorldPos = ply:GetBonePosition(childBoneId)
				
				table.insert(org.arterialwounds, {
					mRandom(20, 35),
					localPos,
					localAng,
					parentBone,
					CurTime(),
					Vector(-100, 0, 0),
					childBone .. "artery"
				})
				ply:SetNetVar("arterialwounds", org.arterialwounds)
				
				net.Start("hg_bloodimpact")
				net.WriteVector(boneWorldPos)
				net.WriteVector(Vector(0, 0, -1))
				net.WriteFloat(50)
				net.WriteInt(1, 8)
				net.Broadcast()
			end
		end

		org.stabwounds = (org.stabwounds or 0) + mRandom(3, 6)
		org.painadd = (org.painadd or 0) + mRandom(30, 60)
		org.fear = (org.fear or 0) + 0.4

		ply:SetNetVar("wounds", org.wounds)

		ply:EmitSound("snd_jack_hmcd_slash.wav", 60, mRandom(80, 90))

		local cancelst = Cancel_self[mRandom(#Cancel_self)]
		ply:Notify(cancelst, 3, "surgery_fail")

		if IsValid(ent) then
			net.Start("Surv_UseCancel")
			net.WriteEntity(ent)
			net.Broadcast()
		end
	end

	concommand.Add("hg_surv_flooruse", function(ply, cmd, args)
		if not IsValid(ply) or not ply:Alive() then return end

		local org = ply.organism
		if not org then return end

		if org.rarmamputated and org.larmamputated then return end

		local ent = hg.eyeTrace(ply).Entity
		if not IsValid(ent) or ent:GetClass() ~= "weapon_surv12" then return end

		if ent:GetPos():DistToSqr(ply:GetPos()) > 1000 then return end

		if ent.IsUsing then return end
		if ent.NextActionTime and ent.NextActionTime > CurTime() then return end
		if ent.LastNoInjuryTime and CurTime() - ent.LastNoInjuryTime < 1.0 then return end

		if org.pain > 80 then return end

		local leftGood = (org.larm or 0) <= 0.5 and not org.larmdislocation and not org.larmamputated
		local rightGood = (org.rarm or 0) <= 0.5 and not org.rarmdislocation and not org.rarmamputated
		if not (leftGood or rightGood) then
			ply:Notify(Cancel_arm[mRandom(#Cancel_arm)], 3, "surgery_fail")
			return
		end

		if not ent:HasHealableInjuries(ply) then
			ent.LastNoInjuryTime = CurTime()
			local untreatable = ent:GetUntreatableReason(ply)
			if untreatable then
				ply:Notify(Untreatable_wounds[mRandom(#Untreatable_wounds)], 4, "surgery_untreatable")
			else
				ply:Notify(Healthy[mRandom(#Healthy)])
			end
			return
		end

		local phys = ent:GetPhysicsObject()
		if not IsValid(phys) then return end

		hg.SetCarryEnt2(ply, ent, 0, phys:GetMass(), vector_origin,
			ply:GetAimVector() * 10 + ply:GetUp() * -25 + ply:GetShootPos(), ply:EyeAngles())

		ply:SetNW2Bool("SurvFloorUsing", true)
		ply.SurgeryActive = true
		ply:SetAllowWeaponsInVehicle(false)
		ply:SetNW2Bool("Surv_SurgeryIdleCrouch", true)
		ply:SetNW2Bool("Surv_SurgeryIdle", true)

		ent.mode = 2
		ent.UseTarget = ply
		ent.FloorUseOwner = ply
		ent.ActiveSurvWeapon = ent
		ply.ActiveSurvWeapon = ent

		ent:RecordTargetHealth(ply)
		ent.ProgressTriggered = {}

		ent.UseSoundChannel = CreateSound(ply, ent.UseSound)
		if ent.UseSoundChannel then
			ent.UseSoundChannel:Play()
		end

		ent.IsUsing = true
		ent.UseMode = 1
		ent.UseStartTime = CurTime()
		ent.TargetWasRagdoll = false

		ply:EmitSound("physics/body/body_medium_impact_soft" .. mRandom(7) .. ".wav", 55)
		ply:ViewPunch(AngleRand(-2, 2))

		RegisterDamageInterrupt()

		net.Start("Surv_UseStart")
		net.WriteEntity(ent)
		net.WriteFloat(ent.UseDuration)
		net.Broadcast()

		timer.Create("SurvFloorUse_" .. ply:SteamID64(), ent.UseDuration + mRand(0.2, 0.8), 1, function()
			if not SurvSafeCheck(ply, ent) then
				SurvFailSafe(ply)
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
				if heldents then
					heldents[carryEnt:EntIndex()] = nil
				end
			end

			ply:SetAllowWeaponsInVehicle(true)
			ply:SetNW2Bool("Surv_SurgeryIdleCrouch", false)
			ply:SetNW2Bool("CMS_SurgeryIdle", false)
			ply.SurgeryActive = nil

			ent.IsUsing = nil
			ent.UseMode = nil
			ent.UseStartTime = nil

			local healed = ent:Heal(ply, ent.mode)
			if not healed then
				local untreatable = ent:GetUntreatableReason(ply)
				if untreatable then
					ply:Notify(Untreatable_wounds[mRandom(#Untreatable_wounds)], 4, "surgery_untreatable")
				else
					ply:Notify(Untreatable_found[mRandom(#Untreatable_found)], 3, "surgery_partial")
				end
			end

			ent.UseTarget = nil
			ent.TargetWasRagdoll = nil
			ent.TargetInitialWounds = nil
			ent.TargetInitialBleed = nil
			ent.TargetInitialPain = nil
			ent.FloorUseOwner = nil
			ent.NextActionTime = CurTime() + 1.0

			if ent.UseSoundChannel then
				ent.UseSoundChannel:Stop()
				ent.UseSoundChannel = nil
			end

			ply.ActiveSurvWeapon = nil
			ply:SetNW2Bool("SurvFloorUsing", false)

			net.Start("Surv_UseComplete")
			net.WriteEntity(ent)
			net.Broadcast()

			if timer.Exists("SurvFloorUseCheck_" .. ply:SteamID64()) then
				timer.Remove("SurvFloorUseCheck_" .. ply:SteamID64())
			end
		end)

		timer.Create("SurvFloorUseCheck_" .. ply:SteamID64(), 0.5, math.ceil((ent.UseDuration + 1) / 0.5), function()
			if not IsValid(ply) or not IsValid(ent) then
				SurvFailSafe(ply)
				return
			end

			if ply:KeyDown(IN_RELOAD) then
				SurvPunishCancel(ply, ent, "reload_cancel")
				SurvFailSafe(ply)
				return
			end

			if not SurvSafeCheck(ply, ent) then
				SurvPunishCancel(ply, ent, "unsafe")
				SurvFailSafe(ply)
				return
			end

			if ent.IsUsing and ent.UseStartTime then
				local elapsed = CurTime() - ent.UseStartTime
				local progress = elapsed / ent.UseDuration

				ent.ProgressTriggered = ent.ProgressTriggered or {}
				local threshold = 0.75
				local key = "0.75"

				if progress >= threshold and not ent.ProgressTriggered[key] then
					ent.ProgressTriggered[key] = true
					local msg = Progress_self[threshold][mRandom(#Progress_self[threshold])]
					ply:Notify(msg, 3, "surgery_progress_" .. key)
				end

				if ply.organism then
					ent.NextPainAdd = ent.NextPainAdd or 0
					if CurTime() >= ent.NextPainAdd then
						ent.NextPainAdd = CurTime() + 0.5
						ply.organism.painadd = (ply.organism.painadd or 0) + 1.5
					end
				end
			end
		end)
	end)

	hook.Add("StartCommand", "survflooruse", function(ply, cmd)
		if IsValid(ply) and ply:Alive() and ply:GetNW2Bool("SurvFloorUsing", false) and not IsValid(ply.FakeRagdoll) then
			cmd:AddKey(IN_DUCK)
			cmd:RemoveKey(IN_JUMP)
		end
	end)

	hook.Add("StartCommand", "Surv_SurgeryFreeze", function(ply, cmd)
		if ply:GetNW2Bool("Surv_SurgeryIdle", false) and not IsValid(ply.FakeRagdoll) then
			cmd:ClearMovement()
			cmd:SetForwardMove(0)
			cmd:SetSideMove(0)
			cmd:SetUpMove(0)
			cmd:RemoveKey(IN_JUMP)
			cmd:RemoveKey(IN_SPEED)
			cmd:RemoveKey(IN_WALK)
		end
	end)

	hook.Add("PlayerDeath", "Surv_FloorUseDeathCleanup", function(ply)
		if ply:GetNW2Bool("SurvFloorUsing", false) then
			local ent = ply.ActiveSurvWeapon
			if IsValid(ent) then
				SurvPunishCancel(ply, ent, "death")
			end
		end
		ply:SetNW2Bool("Surv_SurgeryIdleCrouch", false)
		ply:SetNW2Bool("CMS_SurgeryIdle", false)
		SurvFailSafe(ply)
	end)

	hook.Add("PlayerDisconnected", "Surv_FloorUseDisconnectCleanup", function(ply)
		SurvFailSafe(ply)
	end)

	-- 获取翻译辅助
	local function getSurvAndTr(ply, key, ...)
		local surv = ply:GetWeapon("weapon_surv12")
		if not IsValid(surv) then return key end
		return surv:Tr(ply, key, ...)
	end

	-- ==================== 补充指令 ====================
	concommand.Add("hg_surv12_refill_all", function(ply)
		local surv = ply:GetWeapon("weapon_surv12")
		if not IsValid(surv) then return end
		if not surv.modeValues or not surv.modeValuesdef then return end

		local L = function(key, ...) return getSurvAndTr(ply, key, ...) end
		local anythingRefilled = false

		-- 绷带
		local bandageMax = surv.modeValuesdef[1][1]
		local needed = bandageMax - (surv.modeValues[1] or 0)

		if needed > 0 then
			for _, class in ipairs(surv12RefillBandages) do
				if needed <= 0 then break end

				local bandage = ply:GetWeapon(class)
				if not IsValid(bandage) then continue end
				if not bandage.modeValues then continue end

				local available = bandage.modeValues[1] or 0
				if available <= 0 then continue end

				local toTransfer = math.min(needed, available)

				surv.modeValues[1] = (surv.modeValues[1] or 0) + toTransfer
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

		-- 缝合材料
		local sutureMax = surv.modeValuesdef[2][1]
		local sutureCurrent = surv.modeValues[2] or 0
		local sutureNeeded = sutureMax - sutureCurrent

		if sutureNeeded > 0 then
			local aptechka = ply:GetWeapon("weapon_aptechka")
			if IsValid(aptechka) and aptechka.modeValues and (aptechka.modeValues[1] or 0) > 0 then
				local aptAvailable = aptechka.modeValues[1]
				local toTransfer = math.min(sutureNeeded, aptAvailable)

				surv.modeValues[2] = sutureCurrent + toTransfer
				aptechka.modeValues[1] = aptAvailable - toTransfer

				if aptechka.SetNetVar then
					aptechka:SetNetVar("modeValues", aptechka.modeValues)
				end

				if aptechka.modeValues[1] <= 0 then
					local owner = aptechka:GetOwner()
					if IsValid(owner) then owner:SelectWeapon("weapon_hands_sh") end
					aptechka:Remove()
				end
				anythingRefilled = true
				sutureNeeded = sutureNeeded - toTransfer
				sutureCurrent = surv.modeValues[2]
			end

			if sutureNeeded > 0 then
				local cms = ply:GetWeapon("weapon_cms")
				if IsValid(cms) and cms.modeValues and (cms.modeValues[1] or 0) > 0 then
					local cmsAvailable = cms.modeValues[1]
					local toTransfer = math.min(sutureNeeded, cmsAvailable)

					surv.modeValues[2] = sutureCurrent + toTransfer
					cms.modeValues[1] = cmsAvailable - toTransfer

					if cms.SetNetVar then
						cms:SetNetVar("modeValues", cms.modeValues)
					end
					anythingRefilled = true
				end
			end
		end

		-- 止血酸
		do
			local mode = 3
			local max = surv.modeValuesdef[mode][1]
			local current = surv.modeValues[mode] or 0
			local needed = max - current

			if needed > 0 then
				local taWep = ply:GetWeapon("weapon_tranexamicacid")
				if IsValid(taWep) and taWep.modeValues then
					local available = taWep.modeValues[1] or 0
					if available > 0 then
						local toTransfer = math.min(needed, available)

						surv.modeValues[mode] = current + toTransfer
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

		-- 吗啡
		local morMax = surv.modeValuesdef[5][1]
		local morCurrent = surv.modeValues[5] or 0
		if morCurrent < morMax then
			local morph = ply:GetWeapon("weapon_morphine_injector")
			if IsValid(morph) then
				surv.modeValues[5] = morCurrent + 1
				ply:SelectWeapon("weapon_hands_sh")
				morph:Remove()
				anythingRefilled = true
			end
		end

		-- 止血带
		local tMax = surv.modeValuesdef[4][1]
		local tCurrent = surv.modeValues[4] or 0
		if tCurrent < tMax then
			local tourn = ply:GetWeapon("weapon_tourniquet")
			if IsValid(tourn) then
				surv.modeValues[4] = tCurrent + 1
				ply:SelectWeapon("weapon_hands_sh")
				tourn:Remove()
				anythingRefilled = true
			end
		end

		if anythingRefilled then
			if surv.SetNetVar then
				surv:SetNetVar("modeValues", surv.modeValues)
			end
			ply:EmitSound("weapons/eft/item_medkit_grizzly_00_draw.wav", 60, math.random(95, 105))
			ply:ViewPunch(Angle(-1, 0, 0))
		else
			ply:ChatPrint(L("REFILL_NOTHING"))
		end
	end)

	local function dropOrGive(ply, class, amount, modeKey, surv)
		surv.modeValues[modeKey] = (surv.modeValues[modeKey] or 0) - amount
		if surv.SetNetVar then
			surv:SetNetVar("modeValues", surv.modeValues)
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
				if IsValid(ent) then
					ent.IsSpawned = true
				end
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

	concommand.Add("hg_surv12_take_bandage", function(ply)
		local surv = ply:GetWeapon("weapon_surv12")
		if not IsValid(surv) or not surv.modeValues then return end
		local L = function(key, ...) return getSurvAndTr(ply, key, ...) end
		local val = surv.modeValues[1] or 0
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

		dropOrGive(ply, class, amount, 1, surv)
		ply:EmitSound("weapons/eft/item_medkit_grizzly_00_draw.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_surv12_take_cms", function(ply)
		local surv = ply:GetWeapon("weapon_surv12")
		if not IsValid(surv) or not surv.modeValues then return end
		local L = function(key, ...) return getSurvAndTr(ply, key, ...) end
		local val = surv.modeValues[2] or 0
		if val <= 0 then ply:ChatPrint(L("NO_SUTURE_LEFT")) return end

		local takeAmount = math.min(val, 3)
		dropOrGive(ply, "weapon_cms", takeAmount, 2, surv)
		ply:EmitSound("weapons/eft/item_medkit_salewa_00_draw.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_surv12_take_aptechka", function(ply)
		local surv = ply:GetWeapon("weapon_surv12")
		if not IsValid(surv) or not surv.modeValues then return end
		local L = function(key, ...) return getSurvAndTr(ply, key, ...) end
		local val = surv.modeValues[2] or 0
		if val <= 0 then ply:ChatPrint(L("NO_SUTURE_LEFT")) return end

		dropOrGive(ply, "weapon_aptechka", 1, 2, surv)
		ply:EmitSound("weapons/eft/item_medkit_salewa_00_draw.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_surv12_take_tranexamicacid", function(ply)
		local surv = ply:GetWeapon("weapon_surv12")
		if not IsValid(surv) or not surv.modeValues then return end
		local L = function(key, ...) return getSurvAndTr(ply, key, ...) end
		local val = surv.modeValues[3] or 0
		if val <= 0 then ply:ChatPrint(L("NO_TRANEXAMIC_ACID_LEFT")) return end

		local amount = math.min(val, 10)
		dropOrGive(ply, "weapon_tranexamicacid", amount, 3, surv)
		ply:EmitSound("snds_jack_gmod/ez_medical/" .. math.random(16, 18) .. ".wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_surv12_take_tourniquet", function(ply)
		local surv = ply:GetWeapon("weapon_surv12")
		if not IsValid(surv) or not surv.modeValues then return end
		local L = function(key, ...) return getSurvAndTr(ply, key, ...) end
		if (surv.modeValues[4] or 0) <= 0 then ply:ChatPrint(L("NO_TOURNIQUETS_LEFT")) return end
		dropOrGive(ply, "weapon_tourniquet", 1, 4, surv)
		ply:EmitSound("snd_jack_hmcd_bandage.wav", 60, math.random(95, 105))
	end)

	concommand.Add("hg_surv12_take_morphine", function(ply)
		local surv = ply:GetWeapon("weapon_surv12")
		if not IsValid(surv) or not surv.modeValues then return end
		local L = function(key, ...) return getSurvAndTr(ply, key, ...) end
		if (surv.modeValues[5] or 0) <= 0 then ply:ChatPrint(L("NO_MORPHINE_LEFT")) return end
		dropOrGive(ply, "weapon_morphine_injector", 1, 5, surv)
		ply:EmitSound("weapons/eft/item_injector_00_draw.wav", 60, math.random(95, 105))
	end)
end

if CLIENT then
	local function refillSurv12()
		RunConsoleCommand("hg_surv12_refill_all")
	end

	hook.Add("radialOptions","surv12_refill_all",function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local surv = ply:GetWeapon("weapon_surv12")
		if not IsValid(surv) then return end
		if not surv.modeValues or not surv.modeValuesdef then return end

		local L = function(key, ...) return surv:Tr(ply, key, ...) end
		local needsRefill = false

		-- 绷带
		local bandageMax = surv.modeValuesdef[1][1]
		if (surv.modeValues[1] or 0) < bandageMax then
			for _, class in ipairs(surv12RefillBandages) do
				if ply:HasWeapon(class) then
					local wep = ply:GetWeapon(class)
					if IsValid(wep) and wep.modeValues and (wep.modeValues[1] or 0) > 0 then
						needsRefill = true
						break
					end
				end
			end
		end

		-- 缝合材料
		if not needsRefill then
			local sutureMax = surv.modeValuesdef[2][1]
			local sutureCurrent = surv.modeValues[2] or 0
			if sutureCurrent < sutureMax then
				local aptechka = ply:GetWeapon("weapon_aptechka")
				if IsValid(aptechka) and aptechka.modeValues and (aptechka.modeValues[1] or 0) > 0 then
					needsRefill = true
				else
					local cms = ply:GetWeapon("weapon_cms")
					if IsValid(cms) and cms.modeValues and (cms.modeValues[1] or 0) > 0 then
						needsRefill = true
					end
				end
			end
		end

		-- 止血酸
		if not needsRefill then
			local mode = 3
			local max = surv.modeValuesdef[mode][1]
			local current = surv.modeValues[mode] or 0
			if current < max then
				local taWep = ply:GetWeapon("weapon_tranexamicacid")
				if IsValid(taWep) and taWep.modeValues and (taWep.modeValues[1] or 0) > 0 then
					needsRefill = true
				end
			end
		end

		-- 吗啡
		if not needsRefill then
			local morMax = surv.modeValuesdef[5][1]
			local morCurrent = surv.modeValues[5] or 0
			if morCurrent < morMax and ply:HasWeapon("weapon_morphine_injector") then
				needsRefill = true
			end
		end

		-- 止血带
		if not needsRefill then
			local tMax = surv.modeValuesdef[4][1]
			local tCurrent = surv.modeValues[4] or 0
			if tCurrent < tMax and ply:HasWeapon("weapon_tourniquet") then
				needsRefill = true
			end
		end

		if needsRefill then
			local tbl = {refillSurv12, L("REFILL_SURV12")}
			hg.radialOptions[#hg.radialOptions + 1] = tbl
		end
	end)

	local function openSurv12Menu()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local surv = ply:GetWeapon("weapon_surv12")
		if not IsValid(surv) then return end

		local L = function(key, ...) return surv:Tr(ply, key, ...) end
		local menuItems = {}

		if surv.modeValues and (surv.modeValues[1] or 0) > 0 then
			table.insert(menuItems, {
				function() RunConsoleCommand("hg_surv12_take_bandage") end,
				L("TAKE_BANDAGE")
			})
		end

		if surv.modeValues and (surv.modeValues[2] or 0) > 0 then
			table.insert(menuItems, {
				function() RunConsoleCommand("hg_surv12_take_cms") end,
				L("TAKE_CMS")
			})
		end

		if surv.modeValues and (surv.modeValues[2] or 0) > 0 then
			table.insert(menuItems, {
				function() RunConsoleCommand("hg_surv12_take_aptechka") end,
				L("TAKE_APTECHKA")
			})
		end

		if surv.modeValues and (surv.modeValues[3] or 0) > 0 then
			table.insert(menuItems, {
				function() RunConsoleCommand("hg_surv12_take_tranexamicacid") end,
				L("TAKE_TRANEXAMIC_ACID")
			})
		end

		if surv.modeValues and (surv.modeValues[4] or 0) > 0 then
			table.insert(menuItems, {
				function() RunConsoleCommand("hg_surv12_take_tourniquet") end,
				L("TAKE_TOURNIQUET")
			})
		end

		if surv.modeValues and (surv.modeValues[5] or 0) > 0 then
			table.insert(menuItems, {
				function() RunConsoleCommand("hg_surv12_take_morphine") end,
				L("TAKE_MORPHINE")
			})
		end

		hg.CreateRadialMenu(menuItems)
	end

	local surv12TakeModes = {1, 2, 3, 4, 5}

	hook.Add("radialOptions","surv12_take_supplies",function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local activeWep = ply:GetActiveWeapon()
		if not IsValid(activeWep) or activeWep:GetClass() ~= "weapon_surv12" then return end

		local hasAnything = false
		for _, mode in ipairs(surv12TakeModes) do
			if activeWep.modeValues and (activeWep.modeValues[mode] or 0) > 0 then
				hasAnything = true
				break
			end
		end
		if not hasAnything then return end

		local L = function(key, ...) return activeWep:Tr(ply, key, ...) end
		local tbl = {
			[1] = function(mouseClick)
				openSurv12Menu()
				return -1
			end,
			[2] = L("SURV12_OPTIONS")
		}
		hg.radialOptions[#hg.radialOptions + 1] = tbl
	end)

	net.Receive("Surv_UseStart", function()
		local ent = net.ReadEntity()
		local duration = net.ReadFloat()
		if ent == LocalPlayer():GetActiveWeapon() then
			-- 显示进度条或其他UI
		end
	end)
	net.Receive("Surv_UseCancel", function()
		local ent = net.ReadEntity()
		if ent == LocalPlayer():GetActiveWeapon() then
			-- 清除进度条
		end
	end)
	net.Receive("Surv_UseComplete", function()
		local ent = net.ReadEntity()
		if ent == LocalPlayer():GetActiveWeapon() then
			-- 治疗完成提示
		end
	end)

	hook.Add("PlayerBindPress", "Surv_BlockInput", function(ply, bind, pressed)
		if ply.SurgeryActive then
			cmd:RemoveKey(IN_JUMP)
			cmd:RemoveKey(IN_FORWARD)
			cmd:RemoveKey(IN_BACK)
			cmd:RemoveKey(IN_MOVELEFT)
			cmd:RemoveKey(IN_MOVERIGHT)
			cmd:RemoveKey(IN_ATTACK)
			cmd:RemoveKey(IN_ATTACK2)
		end
	end)

	hook.Add("CalcMainActivity", "Surv_SurgeryIdleAnim", function(ply, velocity)
		if ply:GetNW2Bool("Surv_SurgeryIdleCrouch", false) then
			return ACT_HL2MP_IDLE_CROUCH, -1
		elseif ply:GetNW2Bool("Surv_SurgeryIdle", false) then
			if ply:KeyDown(IN_DUCK) then
				return ACT_HL2MP_IDLE_CROUCH, -1
			else
				return ACT_HL2MP_IDLE_SLAM, -1
			end
		end
	end)

	-- ==========================
	-- 地上使用功能（客户端UI）
	-- ==========================
	hook.Add("radialOptions", "Surv_UseOnFloor", function()
		local lply = LocalPlayer()
		if not lply:Alive() or not lply.organism or lply.organism.otrub then return end
		local org = lply.organism
		if org.pain > 80 or (org.rarmamputated and org.larmamputated) then return end

		local ent = hg.eyeTrace(lply).Entity
		if not IsValid(ent) then return end
		if ent:GetClass() ~= "weapon_surv12" then return end

		if lply:GetPos():DistToSqr(ent:GetPos()) > 6000 then return end

		if ent.IsUsing then return end

		local hasWounds = false
		local wounds = lply.wounds or org.wounds
		if wounds and #wounds > 0 then hasWounds = true end
		
		local arterialwounds = lply.arterialwounds or org.arterialwounds
		if arterialwounds and #arterialwounds > 0 then
			for _, wound in ipairs(arterialwounds) do
				if wound[7] ~= "arteria" then
					hasWounds = true
					break
				end
			end
		end
		local healableLimbs = {"lleg", "rleg", "pelvis", "larm", "rarm"}
		for _, limb in ipairs(healableLimbs) do
			if org[limb] and org[limb] > 0 then
				hasWounds = true
				break
			end
		end

		if not hasWounds then return end

		local surv = lply:GetWeapon("weapon_surv12")
		if IsValid(surv) then
			lang = surv:GetLang(lply)
		else
			local cv = GetConVarString("hg_iem_language") or "en"
			if cv == "zh" or cv == "cn" or cv == "chinese" or cv == "中文" then lang = "cn" else lang = "en" end
		end
	
		local swepProto = weapons.Get("weapon_surv12")
		local dict = swepProto and swepProto.Languages[lang] or swepProto.Languages["en"]
		local useText = dict and dict.USE_SURGICAL_KIT or "Use Surgical Kit"
	
		local tbl = {
			function() RunConsoleCommand("hg_surv_flooruse") end,
			useText
		}
		hg.radialOptions[#hg.radialOptions + 1] = tbl
	end)

	-- ==========================
	-- 去除绷带和止血带轮盘
	-- ==========================
	hook.Add("radialOptions", "Surv_RemoveBandagesAndTourniquets", function()
		local lply = LocalPlayer()
		if not IsValid(lply) or not lply:Alive() then return end
		if not lply.organism or lply.organism.otrub then return end
		if IsValid(lply.FakeRagdoll) then return end
	
		local weapon = lply:GetActiveWeapon()
		if not IsValid(weapon) or weapon:GetClass() ~= "weapon_surv12" then return end
	
		local ent = hg.eyeTrace(lply).Entity
		local target = ent
	
		if IsValid(ent) and not ent:IsPlayer() then
			local ragdollOwner = ent:GetNW2Entity("RagdollOwner") or ent:GetNWEntity("RagdollOwner")
			if IsValid(ragdollOwner) and ragdollOwner:IsPlayer() then
				target = ragdollOwner
			else
				for _, v in ipairs(player.GetAll()) do
					if v.FakeRagdoll == ent or v:GetRagdollEntity() == ent then
						target = v
						break
					end
				end
			end
		end
	
		if not IsValid(ent) or not ent.organism then target = lply end
		if IsValid(target.FakeRagdoll) then return end
	
		if target ~= lply and lply:GetPos():DistToSqr(target:GetPos()) > 6000 then return end
	
		local org = target.organism
		if not org then return end
	
		local hasBandages = target.bandaged_limbs and not table.IsEmpty(target.bandaged_limbs)
		local tourniquets = target:GetNetVar("Tourniquets") or target.tourniquets
		local hasTourniquets = tourniquets and #tourniquets > 0
	
		local surv = lply:GetWeapon("weapon_surv12")
		local L = function(key, ...) return IsValid(surv) and surv:Tr(lply, key, ...) or key end
	
		-- 安全获取目标名称
		local targetName = hg.GetEntityDisplayName(target)
	
		if hasBandages then
			local label = (target == lply) and L("REMOVE_BANDAGES_SELF") or L("REMOVE_BANDAGES_OTHER", targetName)
			local tbl = {
				function() net.Start("Surv_RemoveBandages") net.SendToServer() end,
				label
			}
			hg.radialOptions[#hg.radialOptions + 1] = tbl
		end
	
		if hasTourniquets then
			local label = (target == lply) and L("REMOVE_TOURNIQUETS_SELF") or L("REMOVE_TOURNIQUETS_OTHER", targetName)
			local tbl = {
				function() net.Start("Surv_RemoveTourniquets") net.SendToServer() end,
				label
			}
			hg.radialOptions[#hg.radialOptions + 1] = tbl
		end
	end)
end