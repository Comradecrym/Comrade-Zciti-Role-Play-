--local Organism = hg.organism
local function isCrush(dmgInfo)
	return not dmgInfo:IsDamageType(DMG_BULLET + DMG_BUCKSHOT + DMG_SLASH + DMG_BLAST)
end

local function damageOrgan(org, dmg, dmgInfo, key)
	local prot = math.max(0.3 - org[key],0)
	local oldval = org[key]
	org[key] = math.Round(math.min(org[key] + dmg * (isCrush(dmgInfo) and 1 or 3), 1), 3)
	
	//local damage = org[key] - oldval
	//dmgInfo:SetDamage(dmgInfo:GetDamage() + (damage * 5))

	dmgInfo:ScaleDamage(0.8)

	return 0//isCrush(dmgInfo) and 0 or prot
end

local input_list = hg.organism.input_list
input_list.heart = function(org, bone, dmg, dmgInfo)
	local oldDmg = org.heart

	local result = damageOrgan(org, dmg * 0.3, dmgInfo, "heart")
	local delta = org.heart - oldDmg

	hg.AddHarmToAttacker(dmgInfo, delta * 10, "Повреждение сердца")

	org.shock = org.shock + dmg * 20
	org.internalBleed = org.internalBleed + delta * 10
	org.heartStrain = math.Clamp((org.heartStrain or 0) + delta * 1.4, 0, 1)
	if hg.organism.AddCardiacStress then hg.organism.AddCardiacStress(org, delta * 1.2) end
	if delta > 0.08 and dmgInfo:IsDamageType(DMG_BULLET + DMG_BUCKSHOT) and math.Rand(0, 1) < math.Clamp(delta * 1.8, 0, 0.75) and hg.organism.StartFibrillation then hg.organism.StartFibrillation(org) end

	return result
end

input_list.liver = function(org, bone, dmg, dmgInfo)
	local oldDmg = org.liver
	local prot = math.max(0.3 - org.liver,0)
	
	hg.AddHarmToAttacker(dmgInfo, (org.liver - oldDmg) * 3, "Повреждение печени")
	
	org.shock = org.shock + dmg * 20
	org.painadd = org.painadd + dmg * 35
	
	org.liver = math.min(org.liver + dmg, 1)
	local harmed = (org.liver - oldDmg)
	if org.analgesia < 0.4 and harmed >= 0.2 then
		timer.Simple(0, function()
			if harmed > 0 then -- wtf? whatever
				hg.StunPlayer(org.owner,2)
			else
				hg.LightStunPlayer(org.owner,2)
			end
		end)
	end

	org.internalBleed = org.internalBleed + harmed * 4
	
	dmgInfo:ScaleDamage(0.8)

	return 0
end

input_list.stomach = function(org, bone, dmg, dmgInfo)
	local oldDmg = org.stomach

	local result = damageOrgan(org, dmg, dmgInfo, "stomach")

	hg.AddHarmToAttacker(dmgInfo, (org.stomach - oldDmg) * 2, "Повреждение желудка")
	
	org.internalBleed = org.internalBleed + (org.stomach - oldDmg) * 2
	return result
end

input_list.intestines = function(org, bone, dmg, dmgInfo)
	local oldDmg = org.intestines

	local result = damageOrgan(org, dmg, dmgInfo, "intestines")

	hg.AddHarmToAttacker(dmgInfo, (org.intestines - oldDmg) * 2, "Повреждение кишечника")

	org.internalBleed = org.internalBleed + (org.intestines - oldDmg) * 2
	return result
end

local brainLobeProfiles = {
	brainFrontal = {consciousness = 1.2, disorientation = 1.5, shock = 2, pain = 7, hemorrhage = 0.6},
	brainParietal = {consciousness = 1.4, disorientation = 2.2, shock = 2.5, pain = 8, hemorrhage = 0.7},
	brainTemporal = {consciousness = 1.1, disorientation = 1.3, shock = 2.5, pain = 8, hemorrhage = 0.9},
	brainOccipital = {consciousness = 1.3, disorientation = 1.1, shock = 2, pain = 7, hemorrhage = 0.75}
}

-- capped per lobe so a headshot cannot zero the whole brain at once
local function getBrainLobeDamage(org)
	local total = 0
	for key in pairs(brainLobeProfiles) do
		total = total + math.min(org[key] or 0, 0.2)
	end
	return total
end

local function addBrainHemorrhage(org, amount, rate)
	org.brainHemorrhage = math.min((org.brainHemorrhage or 0) + amount, 1)
	org.brainBleedRate = math.min((org.brainBleedRate or 0) + (rate or amount * 0.0015), 0.008)
end

hg.organism.AddBrainHemorrhage = addBrainHemorrhage
hg.organism.GetBrainLobeDamage = getBrainLobeDamage

local function damageBrainLobe(org, bone, dmg, dmgInfo, key)
	local profile = brainLobeProfiles[key]
	if not profile then return 0 end
	if dmgInfo:IsDamageType(DMG_BLAST) then dmg = dmg / 50 end

	local oldBrain = org.brain or 0
	local oldLobeDamage = getBrainLobeDamage(org)
	local oldDmg = org[key] or 0
	local result = damageOrgan(org, dmg, dmgInfo, key)
	local delta = (org[key] or 0) - oldDmg

	org.brain = math.min(oldBrain + (getBrainLobeDamage(org) - oldLobeDamage) * 1.5, 1)
	org.consciousness = math.Approach(org.consciousness, 0, delta * profile.consciousness)
	org.disorientation = org.disorientation + delta * profile.disorientation
	org.shock = org.shock + dmg * profile.shock
	org.painadd = org.painadd + dmg * profile.pain

	hg.AddHarmToAttacker(dmgInfo, delta * 15, key .. " damage harm")

	local penetrating = dmgInfo:IsDamageType(DMG_BULLET + DMG_BUCKSHOT)
	local impact = dmgInfo:IsDamageType(DMG_CLUB + DMG_BLAST + DMG_CRUSH)
	local hemorrhageChance = penetrating and math.Clamp(0.3 + delta * 1.6, 0, 0.95) or impact and math.Clamp(0.04 + delta * profile.hemorrhage, 0, 0.65) or 0.02
	if delta > 0 and math.Rand(0, 1) <= hemorrhageChance then
		addBrainHemorrhage(org, delta * profile.hemorrhage, delta * (penetrating and 0.003 or 0.0012))
	end

	if key == "brainTemporal" and delta > 0.02 and math.random(2) == 1 and IsValid(org.owner) and org.owner.AddTinnitus then
		org.owner:AddTinnitus(math.Clamp(delta * 35, 1.5, 12), true)
	end

	if penetrating then
		local dmgPos = dmgInfo:GetDamagePosition()
		local dirCool = dmgInfo:GetDamageForce():GetNormalized()

		local effdata = EffectData()
		effdata:SetOrigin(dmgPos)
		effdata:SetRadius(dmg / 10)
		effdata:SetMagnitude(dmg / 10)
		effdata:SetScale(1)
		util.Effect("BloodImpact", effdata)

		local ent = hg.GetCurrentCharacter(org.owner)

		if IsValid(ent) and ent.organism and not ent.organism.SpawnedBrainChunks and math.random(5) == 1 then
			SpawnMeatGore(ent, dmgPos + dirCool * 5, 3, dirCool * 1000, 0.4)
			ent.organism.SpawnedBrainChunks = true
		end
	end

	if org.brain >= 0.01 and (org.brain - oldBrain) > 0.01 and math.random(3) == 1 then
		org.shock = 70

		-- postures are driven by sv_brainfuckv2 once it is loaded; v1 has no owner here
		if hg.applyFencingToPlayer then
			timer.Simple(0.1, function()
				local rag = hg.GetCurrentCharacter(org.owner)

				if IsValid(rag) and rag:IsRagdoll() and hg.applyFencingToPlayer then
					hg.applyFencingToPlayer(org.owner, org)
				end
			end)
		end
	end

	return result
end

input_list.brainFrontal = function(org, bone, dmg, dmgInfo) return damageBrainLobe(org, bone, dmg, dmgInfo, "brainFrontal") end
input_list.brainParietal = function(org, bone, dmg, dmgInfo) return damageBrainLobe(org, bone, dmg, dmgInfo, "brainParietal") end
input_list.brainTemporal = function(org, bone, dmg, dmgInfo) return damageBrainLobe(org, bone, dmg, dmgInfo, "brainTemporal") end
input_list.brainOccipital = function(org, bone, dmg, dmgInfo) return damageBrainLobe(org, bone, dmg, dmgInfo, "brainOccipital") end
input_list.brain = input_list.brainFrontal

local brainLobes = {}
for key in pairs(brainLobeProfiles) do brainLobes[key] = true end
brainLobes.brain = true

-- мозжечок и ствол мозга: не входят в brainLobeProfiles, чтобы не ломать расчёт судорог
local brainPartProfiles = {
	brainCerebellum = {consciousness = 0.6, disorientation = 3.2, shock = 1.8, pain = 6, brain = 0.9, hemorrhage = 0.5},
	brainStem = {consciousness = 2.2, disorientation = 1.8, shock = 3.2, pain = 4, brain = 1.5, hemorrhage = 0.8},
}

local function damageBrainPart(org, bone, dmg, dmgInfo, key)
	local profile = brainPartProfiles[key]
	if not profile then return 0 end
	if dmgInfo:IsDamageType(DMG_BLAST) then dmg = dmg / 8 end

	org[key] = org[key] or 0
	local oldDmg = org[key]
	local result = damageOrgan(org, dmg, dmgInfo, key)
	local delta = (org[key] or 0) - oldDmg

	org.brain = math.min((org.brain or 0) + delta * profile.brain, 1)
	org.consciousness = math.Clamp((org.consciousness or 1) - delta * profile.consciousness, 0, 1)
	org.disorientation = math.min((org.disorientation or 0) + delta * profile.disorientation, 1)
	org.shock = (org.shock or 0) + dmg * profile.shock
	org.painadd = (org.painadd or 0) + dmg * profile.pain

	hg.AddHarmToAttacker(dmgInfo, delta * 12, key == "brainStem" and "Повреждение ствола мозга" or "Повреждение мозжечка")

	if key == "brainStem" then
		-- ствол отвечает за дыхание и сердечный ритм
		if org.o2 and org.o2[1] then org.o2[1] = math.max(org.o2[1] - delta * 18, 0) end
		org.internalBleed = (org.internalBleed or 0) + delta * 3
		if delta > 0.05 and math.Rand(0, 1) < math.Clamp(delta * 0.5, 0, 0.35) and hg.organism.StartFibrillation then hg.organism.StartFibrillation(org) end
	else
		-- мозжечок отвечает за координацию
		if istable(org.stamina) and org.stamina[1] then
			org.stamina[1] = math.max(org.stamina[1] - delta * 30, 0)
		end
	end

	if delta > 0 and math.Rand(0, 1) <= math.Clamp(delta * profile.hemorrhage, 0, 0.5) then
		addBrainHemorrhage(org, delta * profile.hemorrhage, delta * 0.0012)
	end

	return result
end

input_list.brainCerebellum = function(org, bone, dmg, dmgInfo) return damageBrainPart(org, bone, dmg, dmgInfo, "brainCerebellum") end
input_list.brainStem = function(org, bone, dmg, dmgInfo) return damageBrainPart(org, bone, dmg, dmgInfo, "brainStem") end

brainLobes.brainCerebellum = true
brainLobes.brainStem = true

-- a fractured skull lets blades and blunt hits reach the brain
hook.Add("PreTraceOrganBulletDamage", "hg_skull_melee_penetration", function(org, bone, dmg, dmgInfo, box, dir, hit, ricochet, organ, hook_info)
	if not organ or not hook_info then return end
	if not brainLobes[organ[1]] then return end
	if not dmgInfo:IsDamageType(DMG_SLASH + DMG_CLUB) then return end

	local skull = org.skull or 0
	if skull >= 1 then return end

	local chance = math.Clamp(0.04 + skull * 0.18 + dmg * 0.025, 0, 0.28)
	if math.Rand(0, 1) > chance then hook_info.restricted = true end
end)

-- trauma through an intact skull: delayed bleeding without a penetrating wound
hook.Add("HomigradDamage", "BrainHemorrhageTrauma", function(ply, dmgInfo, hitgroup)
	local org = ply.organism
	if not org or hitgroup ~= HITGROUP_HEAD or not org.skull then return end
	if org.skull < 0.7 then return end

	local chance = dmgInfo:IsDamageType(DMG_BULLET + DMG_BUCKSHOT) and 0.2 or dmgInfo:IsDamageType(DMG_CLUB + DMG_BLAST + DMG_CRUSH) and 0.08 or 0
	chance = chance + math.max(org.skull - 0.7, 0) * 0.35
	if math.Rand(0, 1) <= chance then
		addBrainHemorrhage(org, math.Rand(0.015, 0.05), math.Rand(0.0002, 0.001))
	end
end)

local angZero = Angle(0, 0, 0)
local vecZero = Vector(0, 0, 0)
local function getlocalshit(ent, bone, dmgInfo, dir, hit)
	if IsValid(ent) and bone then
		local ent = IsValid(ent.FakeRagdoll) and ent.FakeRagdoll or ent
		local bonePos, boneAng = ent:GetBonePosition(bone)
		local dmgPos = not isbool(hit) and hit or bonePos
		
		local localPos, localAng = WorldToLocal(dmgPos, angZero, bonePos, boneAng)
		local _, dir2 = WorldToLocal(vecZero, dir:Angle(), vecZero, boneAng)
		dir2 = dir2:Forward()
		return localPos, localAng, dir2
	end
end

local arterySize = {
	["arteria"] = 14,
	["rarmartery"] = 6,
	["larmartery"] = 6,
	["rlegartery"] = 9,
	["llegartery"] = 9,
	["spineartery"] = 10,
}

local arteryMessages ={
	"Чувствую, как кровь хлещет из шеи...",
	"Моя шея... из неё качает кровь..",
	"Кровь идёт из шеи!"
}

local function hitArtery(artery, org, dmg, dmgInfo, boneindex, dir, hit)
	if isCrush(dmgInfo) then return 1 end
	if dmgInfo:IsDamageType(DMG_BLAST) then return 1 end
	if dmgInfo:IsDamageType(DMG_SLASH) and (math.random(5) != 1) and dmg < 2 then return end
	org.painadd = org.painadd + dmg * 1
	if org[artery] == 1 then return 0 end
	if org[string.Replace(artery, "artery", "").."amputated"] then return end

	if artery ~= "arteria" then
		hg.AddHarmToAttacker(dmgInfo, 4, "Повреждение случайной артерии")//((1 - org[artery]) - math.max((1 - org[artery]) - dmg,0)) / 4
	else
		if org.isPly and not org.otrub then
			org.owner:Notify(table.Random(arteryMessages), true, "arteria", 0)
		end
		
		hg.AddHarmToAttacker(dmgInfo, 15, "Повреждение сонной артерии")
	end

	org[artery] = math.min(org[artery] + 1, 1)

	local owner = org.owner
	local bonea = owner:LookupBone(boneindex)
	local localPos, localAng, dir2 = getlocalshit(owner, bonea, dmgInfo, dir, hit)
	table.insert(org.arterialwounds, {arterySize[artery], localPos, localAng, boneindex, CurTime(), dir2 * 100, artery})
	owner:SetNetVar("arterialwounds", org.arterialwounds)
	--if IsValid(owner:GetNWEntity("RagdollDeath")) then owner:GetNWEntity("RagdollDeath"):SetNetVar("wounds",org.arterialwounds) end
	return 0
end

input_list.arteria = function(org, bone, dmg, dmgInfo, boneindex, dir, hit)
	return hitArtery("arteria", org, dmg, dmgInfo, "ValveBiped.Bip01_Neck1", dir, hit)
end

input_list.rarmartery = function(org, bone, dmg, dmgInfo, boneindex, dir, hit) return hitArtery("rarmartery", org, dmg, dmgInfo, boneindex, dir, hit) end
input_list.larmartery = function(org, bone, dmg, dmgInfo, boneindex, dir, hit) return hitArtery("larmartery", org, dmg, dmgInfo, boneindex, dir, hit) end
input_list.rlegartery = function(org, bone, dmg, dmgInfo, boneindex, dir, hit) return hitArtery("rlegartery", org, dmg, dmgInfo, boneindex, dir, hit) end
input_list.llegartery = function(org, bone, dmg, dmgInfo, boneindex, dir, hit) return hitArtery("llegartery", org, dmg, dmgInfo, boneindex, dir, hit) end
input_list.spineartery = function(org, bone, dmg, dmgInfo, boneindex, dir, hit) return 0 end--hitArtery("spineartery", org, dmg, dmgInfo, boneindex, dir, hit) end
local function damageEye(org, dmg, dmgInfo, key, label)
	dmg = dmg * 0.75
	org[key] = math.min((org[key] or 0) + dmg, 1)

	hg.AddHarmToAttacker(dmgInfo, dmg * 5, label)
	org.painadd = org.painadd + dmg * 20
	org.shock = org.shock + dmg * 10

	dmgInfo:ScaleDamage(0.8)
	return 0
end

input_list.eyeL = function(org, bone, dmg, dmgInfo) return damageEye(org, dmg, dmgInfo, "eyeL", "Повреждение левого глаза") end
input_list.eyeR = function(org, bone, dmg, dmgInfo) return damageEye(org, dmg, dmgInfo, "eyeR", "Повреждение правого глаза") end

input_list.lungsL = function(org, bone, dmg, dmgInfo)
	local prot = math.max(0.3 - org.lungsL[1],0)
	local oldval = org.lungsL[1]

	hg.AddHarmToAttacker(dmgInfo, (dmg * 0.25), "Повреждение левого лёгкого")

	org.lungsL[1] = math.min(org.lungsL[1] + dmg / 4, 1)
	if (dmgInfo:IsDamageType(DMG_BULLET+DMG_SLASH+DMG_BUCKSHOT)) or (math.random(3) == 1) then org.lungsL[2] = math.min(org.lungsL[2] + dmg * 1, 1) end

	org.internalBleed = org.internalBleed + (org.lungsL[1] - oldval) * 2
	
	dmgInfo:ScaleDamage(0.8)

	return 0//isCrush(dmgInfo) and 1 or prot
end

input_list.lungsR = function(org, bone, dmg, dmgInfo)
	local oldval = org.lungsR[1]

	hg.AddHarmToAttacker(dmgInfo, (dmg * 0.25), "Повреждение правого лёгкого")

	org.lungsR[1] = math.min(org.lungsR[1] + dmg / 4, 1)
	if (dmgInfo:IsDamageType(DMG_BULLET+DMG_SLASH+DMG_BUCKSHOT)) or (math.random(3) == 1) then org.lungsR[2] = math.min(org.lungsR[2] + dmg * 1, 1) end

	org.internalBleed = org.internalBleed + (org.lungsR[1] - oldval) * 2

	dmgInfo:ScaleDamage(0.8)

	return 0//isCrush(dmgInfo) and 1 or prot
end

input_list.trachea = function(org, bone, dmg, dmgInfo)
	do return 0 end
	local oldDmg = org.trachea

	if dmgInfo:IsDamageType(DMG_BLAST) then dmg = dmg / 5 end

	local result = damageOrgan(org, dmg * 2, dmgInfo, "trachea")

	hg.AddHarmToAttacker(dmgInfo, (org.trachea - oldDmg) * 8, "Повреждение трахеи")

	//org.internalBleed = org.internalBleed + dmg * 2

	return result
end