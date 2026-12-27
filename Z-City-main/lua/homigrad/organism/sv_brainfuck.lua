local CurTime, IsValid = CurTime, IsValid
local math_min, math_clamp, math_rand, math_random, math_sin = math.min, math.Clamp, math.Rand, math.random, math.sin
local VectorRand = VectorRand

local function sdbg(msg)
	local dev = GetConVar("developer")
	if dev and dev:GetInt() >= 1 then MsgN("[spasm-dbg] " .. msg) end
end

local FORCE, VIBRATION = 1200, 150
local RIGOR_DAMP, FLEXION_FORCE = 8, 400

-- Death spasms used to fire on 95% of headshots and last up to 20 seconds at full
-- limb-flinging force. That reads as a film effect, not as physiology. Split into
-- two separate things, both tunable:
--   agony  - short weak twitching right after death (agonal movements are real)
--   rigor  - slow stiffening that starts much later and locks the body up
local cvChance    = CreateConVar("hg_spasm_chance", "0.4", FCVAR_ARCHIVE, "Шанс агонального подёргивания при смерти от выстрела в голову", 0, 1)
local cvAgonyOn   = CreateConVar("hg_spasm_agony", "1", FCVAR_ARCHIVE, "1 = агональные подёргивания сразу после смерти", 0, 1)
local cvRigorDelay = CreateConVar("hg_spasm_rigor_delay", "120", FCVAR_ARCHIVE, "Секунды после смерти до начала окоченения", 0, 3600)
local cvRigorDur   = CreateConVar("hg_spasm_rigor_duration", "600", FCVAR_ARCHIVE, "Сколько секунд тело остаётся окоченевшим, прежде чем снова расслабится", 10, 7200)

-- Per-type duration windows. Agony is deliberately short.
local SPASM_DUR = {
	extend  = {4, 10},
	rigor   = {10, 20},
	flexion = {6, 12},
	agony   = {2, 4},
}

-- Agonal movement touches limbs and head only, and far more gently than the old
-- full-body push: a dying body twitches, it does not throw itself around.
local AGONY_FORCE = 90

local agonyBones = {
	"ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_R_Hand",
	"ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_R_Forearm",
	"ValveBiped.Bip01_L_Calf", "ValveBiped.Bip01_R_Calf",
	"ValveBiped.Bip01_Head1",
}

local spasmTypes = {[1] = {35, "extend"}, [2] = {25, "rigor"}, [3] = {15,"flexion"}} --;; Че хотите добавляйте изменяйте

local extendBones = {
	["ValveBiped.Bip01_R_Hand"] = true, ["ValveBiped.Bip01_L_Hand"] = true,
	["ValveBiped.Bip01_R_Foot"] = true, ["ValveBiped.Bip01_L_Foot"] = true,
	["ValveBiped.Bip01_R_Forearm"] = true, ["ValveBiped.Bip01_L_Forearm"] = true,
	["ValveBiped.Bip01_R_Calf"] = true, ["ValveBiped.Bip01_L_Calf"] = true,
	["ValveBiped.Bip01_R_UpperArm"] = true, ["ValveBiped.Bip01_L_UpperArm"] = true,
	["ValveBiped.Bip01_R_Thigh"] = true, ["ValveBiped.Bip01_L_Thigh"] = true,
}

local flexionBones = {
	{"ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_Spine2", 1.2},
	{"ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_Spine2", 1.2},
	{"ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_Spine2", 1.0},
	{"ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_Spine2", 1.0},
	{"ValveBiped.Bip01_Head1", "ValveBiped.Bip01_Spine2", 0.6},
}

local rigorBones = {
	"ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_L_Hand",
	"ValveBiped.Bip01_R_Foot", "ValveBiped.Bip01_L_Foot",
	"ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_L_Forearm",
	"ValveBiped.Bip01_R_Calf", "ValveBiped.Bip01_L_Calf",
	"ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_L_UpperArm",
	"ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_L_Thigh",
	"ValveBiped.Bip01_Head1", "ValveBiped.Bip01_Spine", "ValveBiped.Bip01_Spine1", "ValveBiped.Bip01_Spine2",
}



local fencingArmBones = {
	{"ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_R_UpperArm", 1.0},     
	{"ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_L_UpperArm", 1.0},
	{"ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_Spine2", 0.8},       
	{"ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_Spine2", 0.8},
	{"ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_Spine2", 0.5},      
	{"ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_Spine2", 0.5},
}
local fencingLegBones = {
	{"ValveBiped.Bip01_R_Foot", "ValveBiped.Bip01_R_Thigh", 0.6},         
	{"ValveBiped.Bip01_R_Calf", "ValveBiped.Bip01_R_Thigh", 0.4},         
}

local function getRandomSpasm()
	local _, stype = hg.WeightedRandomSelect(spasmTypes, 1)

	return stype
end

hg.getRandomSpasm = getRandomSpasm

local function applySpasm(rag, stype)
	if not IsValid(rag) then return end
	local window = SPASM_DUR[stype] or SPASM_DUR.agony
	local dur = math_rand(window[1], window[2])
	sdbg("applySpasm rag=" .. tostring(rag) .. " type=" .. tostring(stype) .. " dur=" .. string.format("%.1f", dur) .. " alive_owner=" .. tostring(IsValid(rag.ply) and rag.ply:Alive()))
	
	rag.spasm, rag.spasmType, rag.spasmDur, rag.spasmForce = true, stype, dur, FORCE
	rag.spasmEnd, rag.spasmStart = CurTime() + dur, CurTime()
	
	if stype == "rigor" then
		rag.rigorActive = true
	end
	--rag:EmitSound("physics/body/body_medium_break" .. math_random(2, 4) .. ".wav", 60, math_random(70, 90), 0.4)
end

hg.applySpasm = applySpasm

local function applyBalancedForces(list)
	if #list == 0 then return end
	local sum = Vector(0, 0, 0)
	for i = 1, #list do sum = sum + list[i][2] end
	local corr = sum / #list
	for i = 1, #list do list[i][1]:ApplyForceCenter(list[i][2] - corr) end
end

local function processExtend(rag, fade)
	local force, pulse = rag.spasmForce or FORCE, 0.7 + math_sin(CurTime() * 8) * 0.3
	local pelvis = rag:LookupBone("ValveBiped.Bip01_Pelvis")
	if not pelvis then return end
	local pelvisPos = rag:GetBonePosition(pelvis)
	
	local bal = {}
	for name in pairs(extendBones) do
		local bone = rag:LookupBone(name)
		if not bone then continue end
		local phys = rag:GetPhysicsObjectNum(rag:TranslateBoneToPhysBone(bone))
		if not IsValid(phys) then continue end
		local dir = (rag:GetBonePosition(bone) - pelvisPos):GetNormalized()
		bal[#bal + 1] = {phys, (dir * force * fade * pulse) + VectorRand(-VIBRATION, VIBRATION) * fade}
	end
	applyBalancedForces(bal)
end

local function processAgony(rag, fade)
	-- Weak, irregular twitching that fades out over a couple of seconds.
	local force = AGONY_FORCE * fade
	local bal = {}
	for i = 1, #agonyBones do
		local bone = rag:LookupBone(agonyBones[i])
		if not bone then continue end
		local phys = rag:GetPhysicsObjectNum(rag:TranslateBoneToPhysBone(bone))
		if not IsValid(phys) then continue end
		if math_random() < 0.35 then
			bal[#bal + 1] = {phys, VectorRand(-force, force) * fade}
		end
	end
	applyBalancedForces(bal)
end

-- Stiffening. Damping is what actually makes a ragdoll feel rigid: the old code
-- had this line commented out, so "rigor" was just random shaking.
local function processRigorMortis(rag, progress)
	local damp = 0.5 + RIGOR_DAMP * progress
	for i = 1, #rigorBones do
		local bone = rag:LookupBone(rigorBones[i])
		if not bone then continue end
		local phys = rag:GetPhysicsObjectNum(rag:TranslateBoneToPhysBone(bone))
		if not IsValid(phys) then continue end
		phys:SetDamping(damp, damp * 2)
	end
end

local function clearRigorMortis(rag)
	if not IsValid(rag) then return end
	for i = 1, #rigorBones do
		local bone = rag:LookupBone(rigorBones[i])
		if not bone then continue end
		local phys = rag:GetPhysicsObjectNum(rag:TranslateBoneToPhysBone(bone))
		if IsValid(phys) then phys:SetDamping(0.5, 1) end
	end
	rag.rigorMortisStart, rag.rigorMortisEnd = nil, nil
end

-- Real stiffening is not linear: it comes on, holds, then breaks down.
local function rigorCurve(t)
	if t <= 0.4 then return t / 0.4 end
	if t <= 0.8 then return 1 end
	return math.max((1 - t) / 0.2, 0)
end

local function processRigor(rag, fade)
	if not rag.rigorActive then return end
	local damp = RIGOR_DAMP * fade + 0.5
	
	local bal = {}
	for i = 1, #rigorBones do
		local bone = rag:LookupBone(rigorBones[i])
		if not bone then continue end
		local phys = rag:GetPhysicsObjectNum(rag:TranslateBoneToPhysBone(bone))
		if not IsValid(phys) then continue end
		--phys:SetDamping(damp, damp * 2)
		if fade > 0.3 then bal[#bal + 1] = {phys, VectorRand(-45, 45) * fade} end
	end
	applyBalancedForces(bal)
end

local function processFlexion(rag, fade)
	local force, pulse = FLEXION_FORCE, 0.8 + math_sin(CurTime() * 5) * 0.2
	local bal = {}
	for i = 1, #flexionBones do
		local d = flexionBones[i]
		local bone, targetBone = rag:LookupBone(d[1]), rag:LookupBone(d[2])
		if not bone or not targetBone then continue end
		local phys = rag:GetPhysicsObjectNum(rag:TranslateBoneToPhysBone(bone))
		if not IsValid(phys) then continue end
		local dir = (rag:GetBonePosition(targetBone) - rag:GetBonePosition(bone)):GetNormalized()
		bal[#bal + 1] = {phys, (dir * force * d[3] * fade * pulse) + VectorRand(-30, 30) * fade}
	end
	applyBalancedForces(bal)
end

--;; when furfag
local function applyFencingToPlayer(ply, org)
	if not IsValid(ply) or not ply:Alive() then return end
	if org.fencing then return end 
	
	local dur = math_rand(3, 8) 
	org.fencing = true
	org.fencingEnd = CurTime() + dur
	org.fencingDur = dur
	

	if ply.FakeRagdoll and IsValid(ply.FakeRagdoll) then
		local rag = ply.FakeRagdoll
		rag.fencing = true
		rag.fencingEnd = org.fencingEnd
		rag.fencingDur = dur
	end
end

hg.applyFencingToPlayer = applyFencingToPlayer

local function processFencing(rag, fade)
	local org = rag.organism
	local force = 350 * fade
	local pulse = 0.85 + math_sin(CurTime() * 4) * 0.15

	if org.spine2 < hg.organism.fake_spine2 and org.spine3 < hg.organism.fake_spine3 then
		for i = 1, #fencingArmBones do
			local d = fencingArmBones[i]
			local bone, targetBone = rag:LookupBone(d[1]), rag:LookupBone(d[2])
			if not bone or not targetBone then continue end
			local phys = rag:GetPhysicsObjectNum(rag:TranslateBoneToPhysBone(bone))
			if not IsValid(phys) then continue end
			local bonePos, targetPos = rag:GetBonePosition(bone), rag:GetBonePosition(targetBone)
			local dir = (targetPos - bonePos):GetNormalized()
			phys:ApplyForceCenter((dir * force * d[3] * pulse) + VectorRand(-15, 15) * fade)
		end
	end
	
	if org.spine2 < hg.organism.fake_spine2 and org.spine3 < hg.organism.fake_spine3 and org.spine1 < hg.organism.fake_spine1 then
		for i = 1, #fencingLegBones do
			local d = fencingLegBones[i]
			local bone, targetBone = rag:LookupBone(d[1]), rag:LookupBone(d[2])
			if not bone or not targetBone then continue end
			local phys = rag:GetPhysicsObjectNum(rag:TranslateBoneToPhysBone(bone))
			if not IsValid(phys) then continue end
			local bonePos, targetPos = rag:GetBonePosition(bone), rag:GetBonePosition(targetBone)
			local dir = (targetPos - bonePos):GetNormalized()
			phys:ApplyForceCenter((dir * force * d[3] * pulse) + VectorRand(-10, 10) * fade)
		end
	end
end

local function clearFencing(rag)
	rag.fencing, rag.fencingEnd, rag.fencingDur = nil, nil, nil
end

local function clearSpasm(rag)
	if rag.spasmType == "rigor" and rag.rigorActive then
		for i = 1, #rigorBones do
			local bone = rag:LookupBone(rigorBones[i])
			if not bone then continue end
			local phys = rag:GetPhysicsObjectNum(rag:TranslateBoneToPhysBone(bone))
			if IsValid(phys) then phys:SetDamping(0.5, 1) end
		end
	end
	rag.spasm, rag.spasmEnd, rag.spasmStart, rag.spasmDur, rag.spasmForce, rag.spasmType, rag.rigorActive = nil, nil, nil, nil, nil, nil, nil
end

hook.Add("Should Fake Up", "BrainfuckFencing", function(ply)
	local org = ply.organism
	if org and org.fencing and org.fencingEnd and CurTime() < org.fencingEnd then
		return false
	end
	local rag = ply.FakeRagdoll
	if IsValid(rag) and rag.fencing and rag.fencingEnd and CurTime() < rag.fencingEnd then
		return false
	end
end)

-- After death ply.FakeRagdoll is cleared (fake/sv_tier_0.lua), so the spasm was
-- written to the corpse while Org Think looked at nil and never drove it.
-- Search every handle we have instead of trusting one.
local function spasmTarget(owner)
	if IsValid(owner) and owner.spasm and owner.spasmEnd then return owner end

	if IsValid(owner) then
		local fake = owner.FakeRagdoll
		if IsValid(fake) and fake.spasm and fake.spasmEnd then return fake end

		local org = owner.organism
		if org and IsValid(org.owner) and org.owner.spasm and org.owner.spasmEnd then
			return org.owner
		end
	end

	return nil
end

hook.Add("RagdollDeath", "BrainfuckStart", function(ply, rag)
	-- Read the wound state now: by the time the timer fires, the organism has been
	-- rebuilt from the ragdoll and brain/skull/headDmgstack are already zeroed.
	local liveOrg = ply.organism or {}
	local snap = {
		brain = liveOrg.brain,
		skull = liveOrg.skull,
		head = liveOrg.dmgstack and liveOrg.dmgstack[HITGROUP_HEAD] and liveOrg.dmgstack[HITGROUP_HEAD][1],
	}

	timer.Simple(0.1, function()
		if not IsValid(ply) or not IsValid(rag) then return end
		local org = ply.organism
		if not org then sdbg("BrainfuckStart: no organism on " .. tostring(ply)) return end
		if rag.noHead or org.noHead or ply.noHead then sdbg("BrainfuckStart: noHead flag, skip") return end
		
		local hadBrainDamage = snap.brain and snap.brain > 0
		local hadSkullDamage = snap.skull and snap.skull > 0
		local hadHeadDamage = (snap.head or 0) > 0
		local headshot = hadBrainDamage or hadSkullDamage or hadHeadDamage
		local roll = math_random()
		sdbg(string.format("BrainfuckStart ply=%s alive=%s brain=%s skull=%s headDmgstack=%s headshot=%s roll=%.2f need<%.2f",
			tostring(ply), tostring(ply:Alive()), tostring(snap.brain), tostring(snap.skull), tostring(snap.head), tostring(headshot), roll, cvChance:GetFloat()))
		
		if headshot and roll < cvChance:GetFloat() then
			if cvAgonyOn:GetBool() then
				applySpasm(rag, "agony")
				if rag.organism then rag.organism.spasm, rag.organism.spasmType = true, "agony" end
			end

			-- Stiffening is scheduled separately and starts long after death.
			-- A round rarely lasts that long, which is the point.
			rag.rigorMortisStart = CurTime() + cvRigorDelay:GetFloat()
			rag.rigorMortisEnd = rag.rigorMortisStart + cvRigorDur:GetFloat()
		end
	end)
end)

hook.Add("Org Think", "BrainfuckThink", function(owner)
	if not IsValid(owner) then return end
	local org = owner.organism or owner
	
	if org.fencing and org.fencingEnd then
		local rag = owner.FakeRagdoll
		if IsValid(rag) then
			if CurTime() > org.fencingEnd then
				clearFencing(rag)
				org.fencing, org.fencingEnd, org.fencingDur = nil, nil, nil
			else
				local fade = math_clamp((org.fencingEnd - CurTime()) / (org.fencingDur or 5), 0.1, 1)
				processFencing(rag, fade)
			end
		end
	end
	
	local deathRag = spasmTarget(owner)
	if IsValid(deathRag) and deathRag.spasm and deathRag.spasmEnd then
		if CurTime() > deathRag.spasmEnd then
			clearSpasm(deathRag)
		else
			local fade = math_clamp((deathRag.spasmEnd - CurTime()) / (deathRag.spasmDur or 5), 0.1, 1)
			local stype = deathRag.spasmType or "extend"
			if not deathRag.spasmLogged then
				deathRag.spasmLogged = true
				sdbg("Org Think driving spasm on " .. tostring(deathRag) .. " owner=" .. tostring(owner) .. " ownerAlive=" .. tostring(IsValid(owner) and owner:IsPlayer() and owner:Alive()))
			end

			if stype == "extend" then processExtend(deathRag, fade)
			elseif stype == "rigor" then processRigor(deathRag, fade)
			elseif stype == "agony" then processAgony(deathRag, fade)
			elseif stype == "flexion" then processFlexion(deathRag, fade) end
		end
	end

	-- Stiffening runs on its own clock, independent of the twitching above.
	local rag = (IsValid(owner) and not owner:IsPlayer()) and owner or owner.FakeRagdoll
	if IsValid(rag) and rag.rigorMortisStart then
		local now = CurTime()
		if now >= rag.rigorMortisStart then
			local total = math.max(rag.rigorMortisEnd - rag.rigorMortisStart, 1)
			local t = math.Clamp((now - rag.rigorMortisStart) / total, 0, 1)
			if t >= 1 then
				clearRigorMortis(rag)
			else
				processRigorMortis(rag, rigorCurve(t))
			end
		end
	end
end)

hook.Add("Org Clear", "BrainfuckClear", function(org)
	if not org or not org.owner then return end
	if IsValid(org.owner) then 
		clearSpasm(org.owner)
		clearFencing(org.owner)
		clearRigorMortis(org.owner)
	end
	org.fencing, org.fencingEnd = nil, nil
end)
