local TORSO_UPPER_MODEL = "models/torsopartial/torsovar.mdl"
local TORSO_LOWER_MODEL = "models/torsopartial/abdomenvar.mdl"
local ZERO_SCALE = Vector(0, 0, 0)
local HIDDEN_POS = Vector(0, 0, 0) / 0

local STUMP_OFFSETS = {
	[0] = {
		upperPos = Vector(1.5, 2.5, 0),
		upperAng = Angle(0, 90, 90),
		upperScale = Vector(0.9, 0.9, 0.9),
		lowerPos = Vector(-3, 2, 0),
		lowerAng = Angle(0, 90, 90),
		lowerScale = Vector(1.1, 1.1, 1.1),
		lowerNudge = Vector(0, -4, 1)
	},
	[1] = {
		upperPos = Vector(0, 2.5, 0),
		upperAng = Angle(0, 90, 90),
		upperScale = Vector(0.85, 0.85, 0.85),
		lowerPos = Vector(-3, 2, 0),
		lowerAng = Angle(0, 90, 90),
		lowerScale = Vector(0.9, 0.9, 0.9),
		lowerNudge = Vector(0, -3, 0)
	}
}

local tearSounds = {
	"gore/kf2_tear1.wav",
	"gore/kf2_tear2.wav",
	"gore/kf2_tear3.wav",
	"gore/kf2_tear4.wav",
	"gore/kf2_tear5.wav",
	"gore/kf2_tear6.wav",
	"gore/kf2_tear7.wav"
}

for _, snd in ipairs(tearSounds) do
	util.PrecacheSound(snd)
end
util.PrecacheModel(TORSO_UPPER_MODEL)
util.PrecacheModel(TORSO_LOWER_MODEL)

-- The cap models ship inside workshop content, and this file is included by
-- lua/autorun/loader.lua before that content is guaranteed to be mounted. A hard
-- `return` here would unregister every hook below for the whole session, which is
-- exactly the failure mode this port had. Check lazily, at cap creation time, and
-- never cache a negative: content can finish mounting a second later.
local capModelsOk, capCheckAt = false, 0
local function CapModelsAvailable()
	if capModelsOk then return true end
	local now = CurTime()
	if now < capCheckAt then return false end
	capCheckAt = now + 2
	if util.IsValidModel(TORSO_UPPER_MODEL) and util.IsValidModel(TORSO_LOWER_MODEL) then
		capModelsOk = true
		return true
	end
	return false
end

local cvTorsoTrace = CreateConVar("hg_torso_trace", 1, FCVAR_ARCHIVE, "Выводить, почему разрыв торса сработал или не сработал")
local torsoStates = setmetatable({}, {__mode = "k"})
local splitStates = {}

local initialPhrases = {
	"КАКОГО ХУЯ?! МОИ НОГИ ОТОРВАНЫ!",
	"Я РАЗРЕЗАН НАДВОЕ! БОЖЕ!",
	"МОЯ ТАЛИЯ! ЕЁ ПРОСТО... НЕТ!",
	"ЧЁРТ ВОЗЬМИ! МЕНЯ РАЗРЕЗАЛО!",
	"ПОД МНОЙ НИЧЕГО НЕТ! ЧЁРТ!",
	"МЕНЯ РАЗОРВАЛО ПОПОЛАМ! ПОМОГИТЕ!",
	"СМОТРИТЕ НА МЕНЯ! Я В ЧАСТЯХ!",
	"ЧЁРТ! МОЕ ТЕЛО РАЗРУБЛЕНО!",
	"ПОЛОВИНЫ МЕНЯ НЕТ! ЧЁРТ!",
	"ОХ, ЧЁРТ! МЕНЯ РАЗОРВАЛО!",
	"ГДЕ ОСТАЛЬНАЯ ЧАСТЬ МЕНЯ?!",
	"ИИСУС! Я РАЗЛОМАН НАДВОЕ!"
}

local painPhrases = {
	"БОЖЕ, КАКАЯ БОЛЬ!",
	"Я БЫСТРО ИСТЕКАЮ КРОВЬЮ!",
	"ПОЖАЛУЙСТА! КТО-НИБУДЬ! ПОМОГИТЕ!",
	"МОИ НОГИ НЕ СЛУШАЮТСЯ!",
	"НЕ ТЕРЯЙ СОЗНАНИЕ! НЕ СПИ!",
	"НИЖЕ НИЧЕГО, КРОМЕ БОЛИ!",
	"ДАВИТЕ НА РАНУ! ПОЖАЛУЙСТА!",
	"СТОЛЬКО КРОВИ!",
	"Я НЕ МОГУ ВСТАТЬ! ПОМОГИТЕ!",
	"ВСЁ НИЖЕ АДСКИ БОЛИТ!",
	"МНЕ ХОЛОДНО... ТАК ХОЛОДНО...",
	"ЕЩЁ ДЫШУ! ЕЩЁ ЗДЕСЬ!",
	"ВРАЧА СЮДА, СЕЙЧАС ЖЕ!",
	"Я УСКОЛЬЗАЮ..."
}

local criticalPhrases = {
	"ШОК... ОН МЕНЯ ЗАБИРАЕТ...",
	"ЗРЕНИЕ РАСПЛЫВАЕТСЯ...",
	"ТАК ХОЛОДНО... НЕ МОГУ ПЕРЕСТАТЬ ДРОЖАТЬ...",
	"СЛИШКОМ МНОГО КРОВИ ПОТЕРЯНО...",
	"ВОТ И ВСЁ... ДА?",
	"ТЕМНОТА... ИДЁТ...",
	"СЕРДЦЕ БЬЁТСЯ БЕЗ КОНТРОЛЯ...",
	"НЕ ЧУВСТВУЮ ПАЛЬЦЕВ...",
	"НЕ СПИ... НЕ СПИ..."
}

local function PickPhrase(ply, pool, slot)
	local last = ply[slot]
	local index = math.random(#pool)
	if #pool > 1 and index == last then index = index % #pool + 1 end
	ply[slot] = index
	return pool[index]
end

local function ResolvePlayer(ent)
	if not IsValid(ent) then return nil end
	if ent:IsPlayer() then return ent end
	local directOwner = ent.ply
	if IsValid(directOwner) and directOwner:IsPlayer() then return directOwner end
	if hg.RagdollOwner then
		local owner = hg.RagdollOwner(ent)
		if IsValid(owner) and owner:IsPlayer() then return owner end
	end
	local nwOwner = ent:GetNWEntity("ply")
	if IsValid(nwOwner) and nwOwner:IsPlayer() then return nwOwner end
	return nil
end

local function CopyAppearance(source, target)
	target:SetSkin(source:GetSkin() or 0)
	target:SetColor(source:GetColor())
	target:SetMaterial(source:GetMaterial() or "")
	for _, group in ipairs(source:GetBodyGroups() or {}) do
		if group and group.id then
			target:SetBodygroup(group.id, source:GetBodygroup(group.id))
		end
	end
	local mats = source:GetMaterials() or {}
	for i = 0, #mats - 1 do
		target:SetSubMaterial(i, source:GetSubMaterial(i) or "")
	end
end

local function CopyPhysicsPose(source, target)
	local count = math.min(source:GetPhysicsObjectCount(), target:GetPhysicsObjectCount())
	for i = 0, count - 1 do
		local srcPhys = source:GetPhysicsObjectNum(i)
		local dstPhys = target:GetPhysicsObjectNum(i)
		if IsValid(srcPhys) and IsValid(dstPhys) then
			dstPhys:SetPos(srcPhys:GetPos())
			dstPhys:SetAngles(srcPhys:GetAngles())
			dstPhys:SetVelocity(srcPhys:GetVelocity())
		end
	end
end

local function CollectDescendants(ent, bone, output)
	output[bone] = true
	for _, child in ipairs(ent:GetChildBones(bone) or {}) do
		if not output[child] then
			CollectDescendants(ent, child, output)
		end
	end
end

local function GetBoneTransform(ent, bone)
	if not IsValid(ent) or bone == nil or bone < 0 then return nil end
	local physID = ent:TranslateBoneToPhysBone(bone)
	if physID ~= nil and physID >= 0 then
		local phys = ent:GetPhysicsObjectNum(physID)
		if IsValid(phys) then
			return phys:GetPos(), phys:GetAngles()
		end
	end
	if ent.GetBonePosition then
		local pos, ang = ent:GetBonePosition(bone)
		if isvector(pos) and isangle(ang) then
			return pos, ang
		end
	end
	if ent.GetBoneMatrix then
		local matrix = ent:GetBoneMatrix(bone)
		if matrix then
			local pos = matrix:GetTranslation()
			local ang = matrix:GetAngles()
			if isvector(pos) and isangle(ang) then
				return pos, ang
			end
		end
	end
	return nil
end

local function UpdateCap(cap)
	if not IsValid(cap) then return false end
	local parent = cap.__hgTorsoParent
	local bone = cap.__hgTorsoBone
	if not IsValid(parent) or not bone then
		cap:Remove()
		return false
	end
	local basePos, baseAng = GetBoneTransform(parent, bone)
	if not basePos or not baseAng then return false end
	local pos, ang = LocalToWorld(cap.__hgTorsoLocalPos or vector_origin, cap.__hgTorsoLocalAng or angle_zero, basePos, baseAng)
	cap:SetPos(pos)
	cap:SetAngles(ang)
	return true
end

local function MakeCap(model, parent, bone, localPos, localAng, scale)
	local cap = ents.Create("prop_dynamic")
	if not IsValid(cap) then return nil end
	cap:SetModel(model)
	cap:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
	cap:SetNotSolid(true)
	cap:SetMoveType(MOVETYPE_NONE)
	cap:DrawShadow(false)
	cap:Spawn()
	if scale then cap:ManipulateBoneScale(0, scale) end
	cap.__hgTorsoParent = parent
	cap.__hgTorsoBone = bone
	cap.__hgTorsoLocalPos = localPos
	cap.__hgTorsoLocalAng = localAng
	parent:DeleteOnRemove(cap)
	UpdateCap(cap)
	return cap
end

local function MakeCapBoneParented(model, parent, bone, localPos, localAng, scale)
	local cap = ents.Create("prop_dynamic")
	if not IsValid(cap) then return nil end
	cap:SetModel(model)
	cap:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
	cap:SetNotSolid(true)
	cap:SetMoveType(MOVETYPE_NONE)
	cap:DrawShadow(false)
	cap:Spawn()
	if scale then cap:ManipulateBoneScale(0, scale) end
	local basePos, baseAng = GetBoneTransform(parent, bone)
	if basePos and baseAng then
		local pos, ang = LocalToWorld(localPos or vector_origin, localAng or angle_zero, basePos, baseAng)
		cap:SetPos(pos)
		cap:SetAngles(ang)
	end
	cap:SetParent(parent, bone)
	parent:DeleteOnRemove(cap)
	return cap
end

local function CollectParents(ent, bone)
	local parents = {}
	local parent = ent:GetBoneParent(bone)
	while parent and parent >= 0 do
		parents[parent] = true
		if parent == 0 then break end
		local nextParent = ent:GetBoneParent(parent)
		if nextParent == parent then break end
		parent = nextParent
	end
	return parents
end

local function SetHiddenBone(ent, bone, hardHide)
	ent:ManipulateBoneScale(bone, ZERO_SCALE)
	if hardHide then
		ent:ManipulateBonePosition(bone, HIDDEN_POS)
	end
end

local function ConfigureHiddenPhys(ent, physID)
	if not physID or physID < 0 then return end
	local phys = ent:GetPhysicsObjectNum(physID)
	if not IsValid(phys) then return end
	phys:EnableCollisions(false)
	phys:SetMass(0.01)
	phys:EnableMotion(false)
end

local function AddPhysParent(map, physID, parentPhysID)
	if not physID or physID < 0 then return end
	if not parentPhysID or parentPhysID < 0 then return end
	if physID == parentPhysID then return end
	map[physID] = parentPhysID
end

local function ForceHiddenPhys(ent, map)
	if not IsValid(ent) then return end
	for physID, parentPhysID in pairs(map or {}) do
		local phys = ent:GetPhysicsObjectNum(physID)
		local parentPhys = ent:GetPhysicsObjectNum(parentPhysID)
		if IsValid(phys) and IsValid(parentPhys) then
			phys:SetPos(parentPhys:GetPos())
			phys:SetAngles(parentPhys:GetAngles())
			phys:SetVelocity(parentPhys:GetVelocity())
		end
	end
end

local function BuildUpperHalf(rag, spine2, spine2PhysID)
	local visible = {}
	CollectDescendants(rag, spine2, visible)
	local parents = CollectParents(rag, spine2)
	local physParents = {}
	local seenPhys = {}

	for bone = 0, rag:GetBoneCount() - 1 do
		if not visible[bone] then
			SetHiddenBone(rag, bone, not parents[bone])
			local physID = rag:TranslateBoneToPhysBone(bone)
			if physID and physID >= 0 and not seenPhys[physID] then
				seenPhys[physID] = true
				ConfigureHiddenPhys(rag, physID)
				if not parents[bone] then
					rag:RemoveInternalConstraint(physID)
				end
				AddPhysParent(physParents, physID, spine2PhysID)
			end
		end
	end

	for parentBone in pairs(parents) do
		local physID = rag:TranslateBoneToPhysBone(parentBone)
		if physID and physID >= 0 then
			ConfigureHiddenPhys(rag, physID)
			AddPhysParent(physParents, physID, spine2PhysID)
		end
	end

	rag:RemoveInternalConstraint(spine2PhysID)
	return physParents
end

local function BuildLowerHalf(lower, spine2)
	local hidden = {}
	CollectDescendants(lower, spine2, hidden)
	local spine2PhysID = lower:TranslateBoneToPhysBone(spine2)
	local pelvis = lower:LookupBone("ValveBiped.Bip01_Pelvis")
	local pelvisPhysID = pelvis and lower:TranslateBoneToPhysBone(pelvis) or 0
	if not pelvisPhysID or pelvisPhysID < 0 then pelvisPhysID = 0 end
	local physParents = {}
	local seenPhys = {}

	for bone in pairs(hidden) do
		SetHiddenBone(lower, bone, bone != spine2)
		local physID = lower:TranslateBoneToPhysBone(bone)
		if physID and physID >= 0 and not seenPhys[physID] then
			seenPhys[physID] = true
			ConfigureHiddenPhys(lower, physID)
			if physID != pelvisPhysID then
				lower:RemoveInternalConstraint(physID)
				AddPhysParent(physParents, physID, pelvisPhysID)
			end
		end
	end

	if spine2PhysID and spine2PhysID >= 0 and spine2PhysID != pelvisPhysID then
		lower:RemoveInternalConstraint(spine2PhysID)
		AddPhysParent(physParents, spine2PhysID, pelvisPhysID)
	end

	return physParents
end

local function ApplyOldAmputations(lower, org)
	if not org or not Gib_RemoveBone then return end
	for bonename, limb in pairs(hg.amputeetable or {}) do
		if org[limb.."amputated"] then
			local bone = lower:LookupBone(bonename)
			if bone then
				Gib_RemoveBone(lower, bone, lower:TranslateBoneToPhysBone(bone))
			end
		end
	end
end

local function BuildSplitRagdolls(ply, rag, force)
	local spine2 = rag:LookupBone("ValveBiped.Bip01_Spine2")
	if not spine2 then return nil end
	local spine2PhysID = rag:TranslateBoneToPhysBone(spine2)
	if not spine2PhysID or spine2PhysID < 0 then return nil end
	local spine2Phys = rag:GetPhysicsObjectNum(spine2PhysID)
	if not IsValid(spine2Phys) then return nil end

	local lower = ents.Create("prop_ragdoll")
	if not IsValid(lower) then return nil end
	lower:SetModel(rag:GetModel())
	lower:SetPos(rag:GetPos())
	lower:SetAngles(rag:GetAngles())
	lower:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
	lower:DrawShadow(false)
	lower:Spawn()
	CopyAppearance(rag, lower)
	CopyPhysicsPose(rag, lower)
	lower:SetNWBool("hgTorsoLower", true)
	lower:SetNWVector("PlayerColor", rag:GetNWVector("PlayerColor", vector_origin))
	lower:SetNetVar("Accessories", rag:GetNetVar("Accessories", ""))
	if ApplyAppearanceRagdoll and IsValid(ply) then
		ApplyAppearanceRagdoll(lower, ply)
	else
		lower:SetNWString("PlayerName", rag:GetNWString("PlayerName", "Нижняя часть тела"))
	end
	lower:SetNetVar("wounds", rag:GetNetVar("wounds", {}))
	ApplyOldAmputations(lower, IsValid(ply) and ply.organism or nil)

	local lowerSpine2 = lower:LookupBone("ValveBiped.Bip01_Spine2")
	if not lowerSpine2 then
		lower:Remove()
		return nil
	end

	local upperPhysParents = BuildUpperHalf(rag, spine2, spine2PhysID)
	local lowerPhysParents = BuildLowerHalf(lower, lowerSpine2)

	rag:SetNWBool("hgTorsoSevered", true)
	if IsValid(ply) then ply:SetNWBool("hgTorsoSevered", true) end

	local offsets = STUMP_OFFSETS[ThatPlyIsFemale(IsValid(ply) and ply or rag) and 1 or 0] or STUMP_OFFSETS[0]

	local upperCap = MakeCapBoneParented(TORSO_UPPER_MODEL, rag, spine2, offsets.upperPos, offsets.upperAng, offsets.upperScale)

	local lowerCap = nil
	local lowerPelvis = lower:LookupBone("ValveBiped.Bip01_Pelvis")
	local spine2Pos, spine2Ang = GetBoneTransform(lower, lowerSpine2)
	local pelvisPos, pelvisAng
	if lowerPelvis then
		pelvisPos, pelvisAng = GetBoneTransform(lower, lowerPelvis)
	end
	if spine2Pos and spine2Ang and pelvisPos and pelvisAng then
		local capPos, capAng = LocalToWorld(offsets.lowerPos, offsets.lowerAng, spine2Pos, spine2Ang)
		local lpos, lang = WorldToLocal(capPos, capAng, pelvisPos, pelvisAng)
		lpos = lpos + offsets.lowerNudge
		lowerCap = MakeCap(TORSO_LOWER_MODEL, lower, lowerPelvis, lpos, lang, offsets.lowerScale)
	else
		lowerCap = MakeCap(TORSO_LOWER_MODEL, lower, lowerSpine2, offsets.lowerPos, offsets.lowerAng, offsets.lowerScale)
	end

	ForceHiddenPhys(rag, upperPhysParents)
	ForceHiddenPhys(lower, lowerPhysParents)

	local forceDir = force and force:LengthSqr() > 1 and force:GetNormalized() or VectorRand():GetNormalized()
	local push = math.Clamp(force and force:Length() * 0.012 or 260, 180, 620)
	local upperVelocity = spine2Phys:GetVelocity()
	spine2Phys:EnableMotion(true)
	spine2Phys:Wake()
	spine2Phys:SetVelocity(upperVelocity + forceDir * push + Vector(0, 0, 70))

	local pelvisBone = lower:LookupBone("ValveBiped.Bip01_Pelvis")
	local pelvisPhysID = pelvisBone and lower:TranslateBoneToPhysBone(pelvisBone) or 0
	local lowerRoot = lower:GetPhysicsObjectNum(pelvisPhysID or 0)
	if IsValid(lowerRoot) then
		lowerRoot:EnableMotion(true)
		lowerRoot:Wake()
		lowerRoot:SetVelocity(upperVelocity - forceDir * push * 0.45 + Vector(0, 0, 25))
		lowerRoot:AddAngleVelocity(VectorRand(-120, 120))
	end

	local state = {
		owner = ply,
		rag = rag,
		lower = lower,
		upperCap = upperCap,
		lowerCap = lowerCap,
		upperPhysParents = upperPhysParents,
		lowerPhysParents = lowerPhysParents
	}
	if IsValid(ply) then
		torsoStates[ply] = state
		ply.__hgTorsoLower = lower
	end
	splitStates[state] = true

	local life = 180
	if life > 0 then SafeRemoveEntityDelayed(lower, life) end
	return state
end

local function AddTorsoTrauma(ply, rag, fromExplosion)
	local org = ply.organism
	if not org then return end
	org.torsoamputated = true
	org.llegamputated = true
	org.rlegamputated = true
	org.painadd = math.min((org.painadd or 0) + (fromExplosion and 85 or 70), 150)
	org.shock = math.max(org.shock or 0, fromExplosion and 20 or 16)
	org.internalBleed = (org.internalBleed or 0) + 24
	org.blood = math.max((org.blood or 5000) - 260, 0)
	org.needfake = true
	org.arterialwounds = org.arterialwounds or {}

	local clean = {}
	for _, wound in pairs(org.arterialwounds) do
		if wound[7] != "hg_torso_artery_a" and wound[7] != "hg_torso_artery_b" then
			clean[#clean + 1] = wound
		end
	end
	clean[#clean + 1] = {18, Vector(0, 0, 0), Angle(), "ValveBiped.Bip01_Spine1", CurTime(), Vector(-150, 0, 0), "hg_torso_artery_a"}
	clean[#clean + 1] = {16, Vector(0, 0, 0), Angle(), "ValveBiped.Bip01_Spine1", CurTime(), Vector(150, 0, 0), "hg_torso_artery_b"}
	org.arterialwounds = clean
	ply:SetNetVar("arterialwounds", clean)

	if ply.AddNaturalAdrenaline then ply:AddNaturalAdrenaline(3.5) end

	if hg.organism and hg.organism.AddWoundManual then
		for i = 1, 6 do
			hg.organism.AddWoundManual(ply, 65, VectorRand(-2.5, 2.5), AngleRand(-12, 12), "ValveBiped.Bip01_Spine1", CurTime() + math.Rand(0, 1.2))
		end
	end

	net.Start("organism_send")
	net.WriteTable({owner = ply, torsoamputated = true, llegamputated = true, rlegamputated = true})
	net.WriteBool(true)
	net.WriteBool(false)
	net.WriteBool(false)
	net.WriteBool(true)
	net.Broadcast()

	local spineBone = rag:LookupBone("ValveBiped.Bip01_Spine2")
	local splitPos = spineBone and GetBoneTransform(rag, spineBone) or nil
	if splitPos and SpawnMeatGore then
		SpawnMeatGore(rag, splitPos, 10, VectorRand(-350, 350), 1.15)
	end
	if splitPos then
		util.Decal("Blood", splitPos + Vector(0, 0, 10), splitPos - Vector(0, 0, 35), rag)
	end

	ply:EmitSound(tearSounds[math.random(#tearSounds)], 92, math.random(92, 104), 1.15)
	ply:EmitSound("physics/body/body_medium_break3.wav", 88, math.random(82, 94), 1)
	ply:Notify(PickPhrase(ply, initialPhrases, "__hgTorsoLastInitialPhrase"), 4, "hg_torso_initial", 0, nil, Color(255, 80, 70))

	local timerName = "hg_torsohalve_phrases_" .. ply:EntIndex()
	timer.Remove(timerName)
	timer.Create(timerName, 6, 7, function()
		if not IsValid(ply) or not ply:Alive() then
			timer.Remove(timerName)
			return
		end
		if not ply:GetNWBool("hgTorsoSevered", false) then
			timer.Remove(timerName)
			return
		end
		local orgNow = ply.organism
		if orgNow and not orgNow.otrub then
			local phrasePool = ((orgNow.blood or 5000) < 3000 or (orgNow.shock or 0) > 28) and criticalPhrases or painPhrases
			ply:Notify(PickPhrase(ply, phrasePool, "__hgTorsoLastPainPhrase"), 2, "hg_torso_pain", 0, nil, Color(255, 105, 95))
		end
	end)
end

local function Refuse(reason)
	if cvTorsoTrace and cvTorsoTrace:GetBool() then MsgN("[hg_torso] refuse: " .. reason) end
	return false
end

local function EnsureFakeAndSplit(ply, force, fromExplosion)
	if not IsValid(ply) or not ply:IsPlayer() then return Refuse("not a player") end
	if not ply:Alive() then return Refuse("player dead (use corpse path)") end
	if ply:GetNWBool("hgTorsoSevered", false) then return Refuse("already severed (NW)") end
	if ply.organism and ply.organism.torsoamputated then return Refuse("already severed (organism)") end
	if ply.__hgTorsoPending then return Refuse("pending from earlier call") end
	ply.__hgTorsoPending = true

	if not IsValid(ply.FakeRagdoll) then
		if not hg.Fake then
			ply.__hgTorsoPending = nil
			return Refuse("hg.Fake missing")
		end
		hg.Fake(ply)
	end

	local rag = IsValid(ply.FakeRagdoll) and ply.FakeRagdoll or (hg.GetCurrentCharacter and hg.GetCurrentCharacter(ply) or nil)
	if not IsValid(rag) or not rag:IsRagdoll() then
		ply.__hgTorsoPending = nil
		return Refuse("no fake ragdoll after hg.Fake (FakeRagdoll=" .. tostring(ply.FakeRagdoll) .. ")")
	end

	local state = BuildSplitRagdolls(ply, rag, force or vector_origin)
	if not state then
		ply.__hgTorsoPending = nil
		return Refuse("BuildSplitRagdolls returned nil (spine2 bone/phys missing on " .. rag:GetClass() .. ")")
	end
	AddTorsoTrauma(ply, rag, fromExplosion)
	ply.__hgTorsoPending = nil
	return true
end

-- Forward declaration: hg.AmputateTorso below needs this, but it is defined
-- further down. Without the forward local the name resolves to a nil global and
-- the admin menu would error the moment it is used on a corpse.
local SplitDeadRagdoll

function hg.AmputateTorso(ent, force, fromExplosion)
	local ply = ResolvePlayer(ent)
	if not IsValid(ply) then return false end
	force = force or VectorRand(-250, 250)
	-- Admin menu hits corpses too, so a dead player must go through the ragdoll
	-- path instead of the fake-ragdoll path.
	if ply:Alive() and ply:GetMoveType() ~= MOVETYPE_NONE then
		return EnsureFakeAndSplit(ply, force, fromExplosion == true)
	end
	return SplitDeadRagdoll(ply, ent, force)
end

local blastMask = bit.bor(DMG_BLAST, DMG_BLAST_SURFACE or 0)

local cvRadius = CreateConVar("hg_torso_blast_radius", 130, {FCVAR_ARCHIVE, FCVAR_NOTIFY}, "Насколько близко к взрыву должен быть торс, чтобы разорвать тело пополам (юниты Hammer)")
local cvDamage = CreateConVar("hg_torso_blast_damage", 45, {FCVAR_ARCHIVE, FCVAR_NOTIFY}, "Минимальный урон взрыва, способный разорвать торс пополам")
local cvBoneDmg = CreateConVar("hg_torso_bone_damage", 200, {FCVAR_ARCHIVE, FCVAR_NOTIFY}, "Урон взрыва, всегда отрывающий конечности, независимо от спада по расстоянию в радиусе")

local function IsBlastDamage(dmgInfo)
	if not dmgInfo then return false end
	return bit.band(dmgInfo:GetDamageType(), blastMask) != 0
end

local function LooksExplosive(ent)
	if not IsValid(ent) then return false end
	local class = ent:GetClass()
	if class == "worldspawn" then return false end
	if ent:IsPlayer() or ent:IsWeapon() then return false end
	if string.find(class, "projectile") then return true end
	if string.find(class, "grenade") then return true end
	if string.find(class, "ied") then return true end
	return false
end

local function GetTorsoPosition(ply, target)
	local character = IsValid(target) and target or nil
	if not IsValid(character) or not character:IsRagdoll() then
		character = hg.GetCurrentCharacter and hg.GetCurrentCharacter(ply) or ply
	end
	local torsoPos = IsValid(character) and character:WorldSpaceCenter() or ply:WorldSpaceCenter()
	if IsValid(character) then
		local bone = character:LookupBone("ValveBiped.Bip01_Spine2")
		if bone then
			local pos = character:GetBonePosition(bone)
			if isvector(pos) then torsoPos = pos end
		end
	end
	return torsoPos
end

local function GetExplosionOrigin(target, dmgInfo)
	local inflictor = dmgInfo:GetInflictor()
	if LooksExplosive(inflictor) and inflictor ~= target then
		return inflictor:WorldSpaceCenter(), true
	end
	local attacker = dmgInfo:GetAttacker()
	if LooksExplosive(attacker) and attacker ~= target then
		return attacker:WorldSpaceCenter(), true
	end
	local damagePos = dmgInfo:GetDamagePosition()
	if isvector(damagePos) and damagePos:LengthSqr() > 1 then return damagePos, false end
	return nil, false
end

local function FindDeathRagdoll(ply, target)
	if IsValid(target) and target:IsRagdoll() then return target end
	if IsValid(ply.RagdollDeath) then return ply.RagdollDeath end
	local nwRag = ply:GetNWEntity("RagdollDeath")
	if IsValid(nwRag) then return nwRag end
	if IsValid(ply:GetNWEntity("FakeRagdoll")) then return ply:GetNWEntity("FakeRagdoll") end
	if IsValid(ply.FakeRagdoll) then return ply.FakeRagdoll end
	return nil
end

function SplitDeadRagdoll(ply, target, force)
	local rag = FindDeathRagdoll(ply, target)
	if not IsValid(rag) or not rag:IsRagdoll() then return Refuse("no corpse ragdoll found") end
	if rag:GetNWBool("hgTorsoSevered", false) then return Refuse("corpse already severed") end
	local state = BuildSplitRagdolls(ply, rag, force or vector_origin)
	if not state then return Refuse("BuildSplitRagdolls nil on corpse") end
	local splitBone = rag:LookupBone("ValveBiped.Bip01_Spine2")
	local splitPos = splitBone and GetBoneTransform(rag, splitBone) or rag:WorldSpaceCenter()
	if splitPos and SpawnMeatGore then SpawnMeatGore(rag, splitPos, 10, VectorRand(-350, 350), 1.15) end
	if splitPos then util.Decal("Blood", splitPos + Vector(0, 0, 10), splitPos - Vector(0, 0, 35), rag) end
	rag:EmitSound(tearSounds[math.random(#tearSounds)], 92, math.random(92, 104), 1.15)
	rag:EmitSound("physics/body/body_medium_break3.wav", 88, math.random(82, 94), 1)
	return true
end

-- Blast → split. Runs on EntityTakeDamage, which is the hook the whole Z-City
-- medical stack already hangs off, so there is nothing extra to load or register.
-- Damage arrives before the death ragdoll exists, so the decision is re-evaluated
-- one tick later, when DoPlayerDeath has produced the corpse.
local function BlastLog(msg)
	local dev = GetConVar("developer")
	if dev and dev:GetInt() >= 1 then MsgN("[blast-dbg] " .. msg) end
end

local function QueueBlastTorso(target, dmgInfo)
	if not IsBlastDamage(dmgInfo) then return end

	local attacker = dmgInfo:GetAttacker()
	local inflictor = dmgInfo:GetInflictor()
	BlastLog(string.format("IN target=%s dmg=%.1f type=%d inflictor=%s attacker=%s",
		tostring(target), dmgInfo:GetDamage(), dmgInfo:GetDamageType(),
		IsValid(inflictor) and inflictor:GetClass() or "nil",
		IsValid(attacker) and attacker:GetClass() or "nil"))

	local ply = ResolvePlayer(target)
	if not IsValid(ply) then BlastLog("GATE no player resolved") return end
	if ply.__hgTorsoPending or ply.__hgTorsoBlastQueued then BlastLog("GATE already pending/queued") return end
	if ply:GetNWBool("hgTorsoSevered", false) then BlastLog("GATE already severed (NW)") return end
	if ply.organism and ply.organism.torsoamputated then BlastLog("GATE already severed (organism)") return end
	if IsValid(target) and target:GetNWBool("hgTorsoSevered", false) then BlastLog("GATE target already severed") return end

	if IsValid(attacker) and attacker:GetClass() == "npc_zombie" then BlastLog("GATE attacker is npc_zombie") return end

	local damage = dmgInfo:GetDamage()
	if damage < cvDamage:GetFloat() then
		BlastLog(string.format("GATE damage %.1f < min %.0f", damage, cvDamage:GetFloat()))
		return
	end

	local torsoPos = GetTorsoPosition(ply, target)
	local blastPos, reliableOrigin = GetExplosionOrigin(target, dmgInfo)
	local radius = cvRadius:GetFloat()
	local closeEnough = false
	local dist = blastPos and torsoPos:Distance(blastPos) or -1

	if blastPos then
		if dist <= radius then
			closeEnough = true
		elseif reliableOrigin and damage >= cvBoneDmg:GetFloat() then
			closeEnough = dist <= radius * 2.5
		end
	else
		closeEnough = damage >= cvBoneDmg:GetFloat()
	end
	BlastLog(string.format("DIST torso->blast=%.1f radius=%.0f reliableOrigin=%s closeEnough=%s",
		dist, radius, tostring(reliableOrigin), tostring(closeEnough)))

	if not closeEnough and not reliableOrigin then
		BlastLog("GATE too far and origin unreliable")
		return
	end

	local force = dmgInfo:GetDamageForce()
	if not isvector(force) or force:LengthSqr() < 1 then
		local dir = blastPos and (torsoPos - blastPos) or VectorRand(-1, 1)
		force = dir:GetNormalized() * math.Clamp(damage * 40, 400, 4000)
	end

	local targetRef = IsValid(target) and target or nil
	local isCurrentBody = not targetRef or targetRef == ply or targetRef == ply.FakeRagdoll
	ply.__hgTorsoBlastQueued = true
	BlastLog(string.format("QUEUED alive=%s isCurrentBody=%s target=%s",
		tostring(ply:Alive()), tostring(isCurrentBody), tostring(targetRef)))

	timer.Simple(0, function()
		if not IsValid(ply) then BlastLog("TIMER player invalid") return end
		ply.__hgTorsoBlastQueued = nil
		ply.__hgTorsoBlastDamage = nil
		if ply:GetNWBool("hgTorsoSevered", false) then BlastLog("TIMER already severed") return end
		if ply.organism and ply.organism.torsoamputated then BlastLog("TIMER already severed (organism)") return end

		if ply:Alive() and isCurrentBody then
			local ok = EnsureFakeAndSplit(ply, force, true)
			BlastLog("TIMER path=ALIVE EnsureFakeAndSplit -> " .. tostring(ok))
		else
			local ok = SplitDeadRagdoll(ply, targetRef, force)
			BlastLog("TIMER path=DEAD SplitDeadRagdoll -> " .. tostring(ok) .. " alive=" .. tostring(ply:Alive()))
			if not ok then
				timer.Simple(0.2, function()
					if IsValid(ply) and not ply:GetNWBool("hgTorsoSevered", false) then
						local ok2 = SplitDeadRagdoll(ply, targetRef, force)
						BlastLog("RETRY path=DEAD SplitDeadRagdoll -> " .. tostring(ok2))
					end
				end)
			end
		end
	end)
end

hg.TorsoBlast = QueueBlastTorso

-- Two hooks on purpose. Z-City's own "homigrad-damage" handler returns true for
-- players already in a fake ragdoll, and hook.Run stops at the first non-nil, so
-- EntityTakeDamage alone is not guaranteed to reach us. PostEntityTakeDamage is
-- engine-called after that chain regardless of what it returned. Read the damage
-- in the first hook (it is still full there, later hooks may scale it to 0) and
-- let the queue flag deduplicate.
hook.Add("EntityTakeDamage", "hg-torsohalve-blast", function(target, dmgInfo)
	if IsValid(target) and target:IsPlayer() and IsBlastDamage(dmgInfo) then
		local ply = target
		local prev = ply.__hgTorsoBlastDamage or 0
		if dmgInfo:GetDamage() > prev then ply.__hgTorsoBlastDamage = dmgInfo:GetDamage() end
	end
	QueueBlastTorso(target, dmgInfo)
end)

hook.Add("PostEntityTakeDamage", "hg-torsohalve-blastpost", function(target, dmgInfo)
	if not IsValid(target) then return end
	local ply = ResolvePlayer(target)
	if not IsValid(ply) then return end
	if ply.__hgTorsoBlastQueued or ply:GetNWBool("hgTorsoSevered", false) then return end
	-- Damage may already be zeroed here; fall back to what EntityTakeDamage saw.
	if dmgInfo and IsBlastDamage(dmgInfo) and dmgInfo:GetDamage() >= 1 then
		QueueBlastTorso(target, dmgInfo)
		return
	end
	local seen = ply.__hgTorsoBlastDamage
	if seen and seen >= cvBoneDmg:GetFloat() then
		local fake = dmgInfo
		if fake then
			fake:SetDamage(math.max(seen, fake:GetDamage()))
			fake:SetDamageType(bit.bor(fake:GetDamageType(), DMG_BLAST))
			QueueBlastTorso(target, fake)
		end
	end
end)

--\ Fall → split --------------------------------------------------------------
-- Взрыв рвёт тело пополам сам по себе; то же самое должно происходить, когда
-- удар о землю пришёлся на живот. Один шлюз, два источника: DMG_FALL по живому
-- игроку (движок отдаёт его в sv_input.lua) и fake-рагдолл, который
-- приземлился на живот (рагдоллы DMG_FALL не получают вообще).
local cvFall = CreateConVar("hg_torso_fall", 1, {FCVAR_ARCHIVE, FCVAR_NOTIFY}, "Разрывать торс пополам при жёстком падении на живот")
local cvFallSpeed = CreateConVar("hg_torso_fall_speed", 780, {FCVAR_ARCHIVE, FCVAR_NOTIFY}, "Скорость удара о землю (юниты/с), при которой падение на живот рвёт тело пополам")
local cvFallChance = CreateConVar("hg_torso_fall_chance", 100, {FCVAR_ARCHIVE, FCVAR_NOTIFY}, "Шанс разрыва при ударе животом о землю (%)")

local BELLY_BONE = "ValveBiped.Bip01_Spine1"
local FOOT_BONES = {"ValveBiped.Bip01_L_Foot", "ValveBiped.Bip01_R_Foot", "ValveBiped.Bip01_L_Toe0", "ValveBiped.Bip01_R_Toe0"}

local function BoneSample(ent, name)
	if not IsValid(ent) then return end
	local bone = ent:LookupBone(name)
	if not bone then return end
	local matrix = ent:GetBoneMatrix(bone)
	if not matrix then return end
	return matrix:GetTranslation(), matrix:GetAngles()
end

-- 0 — удар пришёлся не на живот; 1 — живот лежит на полу или на препятствии.
local function BellyImpactScore(ent)
	local pos, ang = BoneSample(ent, BELLY_BONE)
	if not pos or not ang then return 0 end

	local forward = ang:Forward()
	if forward.z > 0.30 then return 0 end -- тело на спине

	-- Ступни ушли ниже живота — удар приняли ноги, а не живот.
	for _, name in ipairs(FOOT_BONES) do
		local foot = BoneSample(ent, name)
		if foot and foot.z < pos.z - 6 then return 0 end
	end

	local score = forward.z <= -0.30 and 0.55 or 0.15
	local tr = util.TraceHull({
		start = pos,
		endpos = pos - vector_up * 22,
		mins = Vector(-4, -4, -4),
		maxs = Vector(4, 4, 4),
		filter = ent,
		mask = MASK_SOLID
	})
	if tr.Hit and tr.Fraction < 1 then score = score + 0.45 end

	return math.Clamp(score, 0, 1)
end

local function FallTorsoNeed(ply, body)
	local score = BellyImpactScore(body)
	if score <= 0 then return 0 end
	local need = cvFallSpeed:GetFloat() * (1.06 - score * 0.46)
	local org = IsValid(ply) and ply.organism
	if org then
		-- разбитый желудок/кишечник рвётся легче
		local gut = math.max(org.stomach or 0, org.intestines or 0)
		need = need * (1 - gut * 0.25)
	end
	return need
end

local function QueueFallTorso(ply, body, speed)
	if not cvFall:GetBool() then return end
	if not IsValid(ply) or not ply:IsPlayer() then return end
	if ply.__hgTorsoFallQueued or ply.__hgTorsoPending or ply.__hgTorsoBlastQueued then return end
	if ply:GetNWBool("hgTorsoSevered", false) then return end
	if ply.organism and ply.organism.torsoamputated then return end

	local need = FallTorsoNeed(ply, body)
	if need <= 0 then return end
	if speed < need then
		if cvTorsoTrace:GetBool() then MsgN(string.format("[hg_torso] fall refuse: speed %.0f < need %.0f (belly hit, слишком мягко)", speed, need)) end
		return
	end
	if math.random(100) > cvFallChance:GetFloat() then
		if cvTorsoTrace:GetBool() then MsgN("[hg_torso] fall refuse: chance roll (hg_torso_fall_chance)") end
		return
	end
	if cvTorsoTrace:GetBool() then MsgN(string.format("[hg_torso] fall queued: speed %.0f need %.0f", speed, need)) end

	local _, ang = BoneSample(body, BELLY_BONE)
	local dir = ang and ang:Right() or VectorRand(-1, 1)
	dir = (dir + vector_up * 0.3):GetNormalized()
	local force = dir * math.Clamp(speed * 6, 700, 3600)

	ply.__hgTorsoFallQueued = true
	timer.Simple(0, function()
		ply.__hgTorsoFallQueued = nil
		if not IsValid(ply) then return end
		if ply:GetNWBool("hgTorsoSevered", false) then return end
		if ply.organism and ply.organism.torsoamputated then return end

		local ok = hg.AmputateTorso(ply, force, false)
		if not ok then
			-- труп появляется на тик позже: повторяем, как это делает взрыв
			timer.Simple(0.2, function()
				if IsValid(ply) and not ply:GetNWBool("hgTorsoSevered", false) then
					hg.AmputateTorso(ply, force, false)
				end
			end)
		end
	end)
end

-- Раньше урон падения считался как (speed - 350) / 4 и здесь переводился обратно.
-- Теперь формула живёт в sv_falldamage.lua, и настоящая скорость удара известна
-- точно — берём её, если модуль её оставил.
local function FallSpeedFromDamage(ply, damage)
	if IsValid(ply) and ply.__hgFallSpeed then
		return ply.__hgFallSpeed
	end
	if hg.FallDamage and hg.FallDamage.SpeedFromDamage then
		return hg.FallDamage.SpeedFromDamage(damage)
	end
	return damage * 4 + 350
end

hook.Add("EntityTakeDamage", "hg-torsohalve-falldmg", function(target, dmgInfo)
	if not IsValid(target) or not target:IsPlayer() or not dmgInfo then return end
	if not dmgInfo:IsDamageType(DMG_FALL) then return end
	local damage = dmgInfo:GetDamage()
	if damage > (target.__hgTorsoFallDamage or 0) then target.__hgTorsoFallDamage = damage end
end)

hook.Add("PostEntityTakeDamage", "hg-torsohalve-fallpost", function(target, dmgInfo)
	if not IsValid(target) or not target:IsPlayer() or not dmgInfo then return end
	if not dmgInfo:IsDamageType(DMG_FALL) then return end
	local ply = target
	-- на этом хуке урон уже могут обнулить модули организма, берём что видели
	local damage = math.max(dmgInfo:GetDamage(), ply.__hgTorsoFallDamage or 0)
	ply.__hgTorsoFallDamage = nil
	if damage < 1 then return end
	local body = IsValid(ply.FakeRagdoll) and ply.FakeRagdoll or ply
	QueueFallTorso(ply, body, FallSpeedFromDamage(ply, damage))
end)

-- sv_falldamage.lua сам ловит удар рэгдолла о землю (по игроку OnPlayerHitGround
-- в состоянии fake не приходит) и зовёт это, чтобы пороги и разрыв оставались в
-- одном месте.
hg.FallSplit = QueueFallTorso
hg.FallBellyScore = BellyImpactScore

local fallBodies = setmetatable({}, {__mode = "k"})

local function BellyVelocity(ent)
	if not IsValid(ent) then return end
	local bone = ent:LookupBone(BELLY_BONE)
	local physID = bone and ent:TranslateBoneToPhysBone(bone)
	local phys = physID and physID >= 0 and ent:GetPhysicsObjectNum(physID)
	if not IsValid(phys) then phys = ent:GetPhysicsObjectNum(0) end
	if not IsValid(phys) then return end
	return phys:GetVelocity()
end

-- fake-тело падает физикой, поэтому DMG_FALL по нему никогда не приходит.
-- Ловим пик скорости вниз и момент, когда тело уже легло: это и есть удар.
local function TrackBellyFall(ply)
	local rag = ply.FakeRagdoll
	if not IsValid(rag) or not rag:IsRagdoll() then
		fallBodies[ply] = nil
		return
	end
	local vel = BellyVelocity(rag)
	if not vel then return end

	local state = fallBodies[ply]
	if not state then
		state = {peak = 0}
		fallBodies[ply] = state
	end

	local down = -vel.z
	if down > state.peak then state.peak = down end
	if state.peak > 0 and down < state.peak * 0.35 and vel:Length() < 120 then
		local peak = state.peak
		state.peak = 0
		QueueFallTorso(ply, rag, peak)
	end
end

hook.Add("Think", "hg-torsohalve-falltrack", function()
	if not cvFall:GetBool() then return end
	-- Детект приземления рэгдолла переехал в sv_falldamage.lua: старый трекер
	-- требовал одновременно "скорость упала" и "тело медленное", из-за чего удар
	-- проскакивал. Оставляем его только как запасной путь без модуля.
	if hg.FallDamage and hg.FallDamage.Enabled and hg.FallDamage.Enabled() then return end
	for _, ply in ipairs(player.GetAll()) do
		TrackBellyFall(ply)
	end
end)

hook.Add("Should Fake Up", "hg-torsohalve-nostand", function(ply)
	if IsValid(ply) and ply:GetNWBool("hgTorsoSevered", false) then return false end
end)

hook.Add("StartCommand", "hg-torsohalve-noduck", function(ply, cmd)
	if IsValid(ply) and ply:GetNWBool("hgTorsoSevered", false) then
		cmd:RemoveKey(IN_DUCK)
	end
end)

hook.Add("Think", "hg-torsohalve-physics", function()
	for state in pairs(splitStates) do
		local ragValid = state and IsValid(state.rag)
		local lowerValid = state and IsValid(state.lower)
		if not ragValid and not lowerValid then
			splitStates[state] = nil
		else
			if ragValid then
				ForceHiddenPhys(state.rag, state.upperPhysParents)
			end
			if lowerValid then
				ForceHiddenPhys(state.lower, state.lowerPhysParents)
				if IsValid(state.lowerCap) then UpdateCap(state.lowerCap) end
			end
		end
	end
	for ply, state in pairs(torsoStates) do
		if not IsValid(ply) or not ply:Alive() or not ply:GetNWBool("hgTorsoSevered", false) or not state then
			torsoStates[ply] = nil
		end
	end
end)

hook.Add("Ragdoll_Create", "hg-torsohalve-resplit", function(ply, rag)
	if not IsValid(ply) or not IsValid(rag) then return end
	local org = ply.organism
	if not org or not org.torsoamputated then return end
	if rag:GetNWBool("hgTorsoSevered", false) or ply.__hgTorsoPending or ply.__hgTorsoBlastQueued then return end
	timer.Simple(0, function()
		if not IsValid(ply) or not IsValid(rag) then return end
		if rag:GetNWBool("hgTorsoSevered", false) or ply.__hgTorsoPending then return end
		if ply:Alive() then
			BuildSplitRagdolls(ply, rag, vector_origin)
		else
			SplitDeadRagdoll(ply, rag, vector_origin)
		end
	end)
end)

hook.Add("Player Spawn", "hg-torsohalve-reset", function(ply)
	ply:SetNWBool("hgTorsoSevered", false)
	ply.__hgTorsoPending = nil
	ply.__hgTorsoBlastQueued = nil
	ply.__hgTorsoFallQueued = nil
	ply.__hgTorsoFallDamage = nil
	ply.__hgTorsoLower = nil
	ply.__hgTorsoLastInitialPhrase = nil
	ply.__hgTorsoLastPainPhrase = nil
	torsoStates[ply] = nil
	timer.Remove("hg_torsohalve_phrases_" .. ply:EntIndex())
	timer.Simple(0, function()
		if not IsValid(ply) or not ply.organism then return end
		ply.organism.torsoamputated = nil
		ply.organism.llegamputated = false
		ply.organism.rlegamputated = false
	end)
end)

hook.Add("PlayerDisconnected", "hg-torsohalve-cleanup", function(ply)
	ply.__hgTorsoBlastQueued = nil
	ply.__hgTorsoLower = nil
	torsoStates[ply] = nil
	timer.Remove("hg_torsohalve_phrases_" .. ply:EntIndex())
end)

--\ Diagnostics -----------------------------------------------------------------
-- The earlier attempts at this feature failed because nobody could tell whether
-- the file had loaded at all. These two commands answer that from the console,
-- and the marker below answers it before anyone types anything.
local function Report(ply)
	local caps = CapModelsAvailable()
	local lines = {
		string.format("[hg_torso] loaded  caps=%s", caps and "ok" or "MISSING (models/torsopartial/*)"),
		string.format("[hg_torso] AmputateTorso=%s  SplitRagdolls=%s", tostring(type(hg.AmputateTorso)), tostring(type(BuildSplitRagdolls))),
		string.format("[hg_torso] radius=%.0f  minDamage=%.0f  severDamage=%.0f",
			cvRadius:GetFloat(), cvDamage:GetFloat(), cvBoneDmg:GetFloat()),
		string.format("[hg_torso] fall=%s  fallSpeed=%.0f  fallChance=%.0f%%",
			cvFall:GetBool() and "on" or "off", cvFallSpeed:GetFloat(), cvFallChance:GetFloat()),
	}
	for _, line in ipairs(lines) do
		if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, line) end
		MsgN(line)
	end
end

concommand.Add("hg_torso_info", function(ply)
	if IsValid(ply) and not ply:IsAdmin() then return end
	Report(ply)
end, nil, "Показать состояние разделения торса: модуль загружен, модели ограничений, пороги взрыва")

concommand.Add("hg_torso_selftest", function(ply)
	if IsValid(ply) and not ply:IsAdmin() then return end
	Report(ply)

	local target = IsValid(ply) and ply or nil
	if IsValid(ply) then
		local tr = ply:GetEyeTrace()
		if tr and IsValid(tr.Entity) then target = tr.Entity end
	end

	if not IsValid(target) then
		MsgN("[hg_torso] selftest: nothing under the crosshair")
		return
	end

	local force = Vector(0, 0, 300)
	local ok = hg.AmputateTorso(target, force, false)
	local line = string.format("[hg_torso] selftest %s -> %s (watch the [hg_torso] refuse line above if false)", target:GetClass(), tostring(ok))
	MsgN(line)
	if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, line) end
end, nil, "Админ: принудительно отсечь сущность под прицелом, выводя причину, если отказ")

concommand.Add("hg_torso_test_blast", function(ply, _, args)
	if IsValid(ply) and not ply:IsAdmin() then return end
	local dmg = tonumber(args[1]) or 300
	local target = IsValid(ply) and ply or nil
	if not IsValid(target) then return end
	local dmgInfo = DamageInfo()
	dmgInfo:SetDamage(dmg)
	dmgInfo:SetDamageType(DMG_BLAST)
	dmgInfo:SetAttacker(ply)
	dmgInfo:SetInflictor(ply)
	dmgInfo:SetDamagePosition(ply:WorldSpaceCenter() + Vector(0, 0, 0))
	dmgInfo:SetDamageForce(Vector(0, 0, 400))
	MsgN(string.format("[hg_torso] test_blast dmg=%.0f -> feeding QueueBlastTorso directly", dmg))
	QueueBlastTorso(target, dmgInfo)
end, nil, "Админ: нанести себе синтетический DMG_BLAST для проверки очереди, необязательный аргумент урона")

MsgN(string.format("[hg_torso] BOOT realm=SERVER loaded=yes caps=%s", CapModelsAvailable() and "ok" or "pending"))
