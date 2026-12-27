util.AddNetworkString("hg_eye_gore_pop")

local EYE_BULGE = 0.35      -- с этого урона глаз начинает выпирать из орбиты
local EYE_ROLL_DELAY = 1.1  -- как часто перебрасывается решение (сек)
local EYE_POP_BASE = 7      -- базовый шанс вылета за один ролл (%)
local SKULL_EYE_CHANCE = 30

local function charEnt(org)
	local owner = org and org.owner
	if not IsValid(owner) then return end
	return hg.GetCurrentCharacter(owner)
end

local function eyeAttach(ent)
	if not IsValid(ent) then return end
	local id = ent:LookupAttachment("eyes")
	if not id or id <= 0 then return end
	local att = ent:GetAttachment(id)
	if not att then return end
	return att.Pos, att.Ang:Forward()
end

-- Эффекты вылета: брызги, куски, звук и пятно под телом.
local function popEffects(org, ent, side)
	local pos, dir = eyeAttach(ent)
	if not pos then
		pos = IsValid(ent) and ent:WorldSpaceCenter() or nil
		dir = vector_up
	end
	if not pos then return end

	local eff = EffectData()
	eff:SetOrigin(pos)
	eff:SetNormal(dir)
	eff:SetRadius(4)
	eff:SetMagnitude(3)
	eff:SetScale(1)
	util.Effect("BloodImpact", eff)

	if SpawnMeatGore and IsValid(ent) then
		SpawnMeatGore(ent, pos + dir * 2, 2, (dir + vector_up * 0.3) * 260, 0.3)
	end

	util.Decal("Blood", pos + dir * 4, pos + dir * 4 - vector_up * 160, ent)

	if IsValid(ent) then
		ent:EmitSound("physics/flesh/flesh_impact_hard" .. math.random(1, 6) .. ".wav", 72, math.random(92, 112), 0.8)
	end

	-- жертва в сознании озвучивает потерю глаза
	local owner = org and org.owner
	if IsValid(owner) and owner:IsPlayer() and owner:Alive() and ThatPlyIsFemale then
		local voice = "vo/npc/" .. (ThatPlyIsFemale(owner) and "female" or "male") .. "01/pain0" .. math.random(1, 9) .. ".wav"
		owner:EmitSound(voice, 75, owner.VoicePitch, 1)
	end
end

local function popEye(org, ent, side)
	local key = side:upper()
	local poppedKey, hangKey = "eyePopped" .. key, "eyeHang" .. key
	if org[poppedKey] then return end

	org[hangKey] = nil
	org[poppedKey] = true
	org.painadd = (org.painadd or 0) + 30
	org.shock = (org.shock or 0) + 15
	popEffects(org, ent, side)

	if IsValid(ent) then
		net.Start("hg_eye_gore_pop")
		net.WriteEntity(ent)
		net.WriteString(side)
		net.Broadcast()
	end
end

-- Каждый глаз решается отдельно и не мгновенно: сначала выпирает, потом с
-- накоплением урона всё чаще проверяется шанс, что он вылетит совсем.
local function resolveEye(org, ent, side)
	local key = side:upper()
	local value = org["eye" .. key] or 0
	if value < EYE_BULGE then return end
	if org["eyePopped" .. key] then return end

	local stamp = "eyeRoll" .. key
	if (org[stamp] or 0) > CurTime() then return end
	org[stamp] = CurTime() + EYE_ROLL_DELAY

	local chance = EYE_POP_BASE * (0.5 + value * 1.5)
	if math.random(10000) <= chance * 100 then
		popEye(org, ent, side)
	else
		org["eyeHang" .. key] = true
	end
end

hook.Add("Org Think", "hg_eye_gore", function(owner, org)
	if not org then return end

	local skull = org.skull or 0
	local lastSkull = org.eyeGoreSkull or 0
	if skull >= 1 and lastSkull < 1 and math.random(100) <= SKULL_EYE_CHANCE then
		org[math.random(2) == 1 and "eyeL" or "eyeR"] = 1
	end
	org.eyeGoreSkull = skull

	if (org.eyeL or 0) < EYE_BULGE and (org.eyeR or 0) < EYE_BULGE then return end
	local ent = charEnt(org)
	if not IsValid(ent) then return end

	resolveEye(org, ent, "l")
	resolveEye(org, ent, "r")
end)

hook.Add("Org Clear", "hg_eye_gore", function(org)
	org.eyePoppedL = nil
	org.eyePoppedR = nil
	org.eyeHangL = nil
	org.eyeHangR = nil
	org.eyeRollL = nil
	org.eyeRollR = nil
	org.eyeGoreSkull = nil
end)

-- side = "l" / "r" — только один глаз; без него (как раньше) оба.
function hg.EyeGore(ent, mode, side)
	local org = ent and (ent.organism or ent.new_organism)
	if not org or not IsValid(org.owner) then return end
	local char = charEnt(org)
	if not IsValid(char) then return end

	local sides = {"l", "r"}
	if side == "l" or side == "r" then sides = {side} end

	for _, s in ipairs(sides) do
		local key = s:upper()
		org["eye" .. key] = 1
		if mode == "pop" then
			popEye(org, char, s)
		else
			org["eyePopped" .. key] = nil
			org["eyeHang" .. key] = true
		end
	end
end
