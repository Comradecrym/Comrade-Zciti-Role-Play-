local eyeData = {
	l = {
		model = "models/gore/head_eye02.mdl",
		bulge = { offset = Vector(-4.5, 0, -1), angle = Angle(10, 0, 0) },
		hang = { offset = Vector(-4.5, 0, -1), angle = Angle(20, 0, 0) },
	},
	r = {
		model = "models/gore/head_eye01.mdl",
		bulge = { offset = Vector(-4.5, 0.25, -1), angle = Angle(10, 0, 0) },
		hang = { offset = Vector(-4.5, 0.25, -1), angle = Angle(20, 0, 0) },
	},
}

local sides = {"l", "r"}
local BULGE_DRAW = 0.35 -- совпадает с EYE_BULGE в sv_eyegore.lua
local modelCache = {}

local function eyeModel(model)
	if modelCache[model] then return modelCache[model] end
	local m = ClientsideModel(model, RENDERGROUP_OPAQUE)
	if IsValid(m) then
		m:SetNoDraw(true)
		modelCache[model] = m
	end
	return m
end

local function eyeValue(org, side)
	return org[side == "l" and "eyeL" or "eyeR"] or 0
end

local function eyePopped(org, side)
	return org[side == "l" and "eyePoppedL" or "eyePoppedR"]
end

local function eachTarget(func)
	for _, rag in ipairs(hg.ragdolls) do
		if IsValid(rag) then
			local org = rag.new_organism or rag.organism
			if org then func(rag, org) end
		end
	end
	for _, ply in player.Iterator() do
		if IsValid(ply) and not IsValid(ply.FakeRagdoll) then
			local org = ply.new_organism or ply.organism
			if org then func(ply, org) end
		end
	end
end

local function hiddenOwnHead(ent)
	local lp = LocalPlayer()
	if not IsValid(lp) or ent ~= hg.GetCurrentCharacter(lp) then return false end
	local head = ent:LookupBone("ValveBiped.Bip01_Head1")
	if not head then return false end
	local scale = ent:GetManipulateBoneScale(head)
	return scale and scale:LengthSqr() < 0.01
end

local function resetFlesh(ent, side)
	local state = ent.hgEyeFlesh
	if not state or not state[side] then return end
	state[side] = nil
	local mats = ent:GetMaterials() or {}
	for i, mat in ipairs(mats) do
		local name = string.lower(mat)
		if string.find(name, "eye") or string.find(name, "pupil") then
			if string.find(name, "%f[%a]" .. side .. "%f[%A]") or string.find(name, "_" .. side) then
				ent:SetSubMaterial(i - 1, "")
			end
		end
	end
end

local function applyFlesh(ent, side)
	local mats = ent:GetMaterials() or {}
	for i, mat in ipairs(mats) do
		local name = string.lower(mat)
		if string.find(name, "eye") or string.find(name, "pupil") then
			if string.find(name, "%f[%a]" .. side .. "%f[%A]") or string.find(name, "_" .. side) then
				ent:SetSubMaterial(i - 1, "models/flesh")
			end
		end
	end
end

local function spawnEye(ent, side)
	local cfg = eyeData[side]
	local attID = ent:LookupAttachment("eyes")
	if not attID or attID <= 0 then return end
	local att = ent:GetAttachment(attID)
	if not att then return end
	local wPos, wAng = LocalToWorld(cfg.bulge.offset, cfg.bulge.angle, att.Pos, att.Ang)
	local prop = ents.CreateClientProp(cfg.model)
	if not IsValid(prop) then return end
	prop:SetPos(wPos)
	prop:SetAngles(wAng)
	prop:Spawn()
	prop:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
	local phys = prop:GetPhysicsObject()
	if IsValid(phys) then
		phys:Wake()
		phys:SetVelocity(att.Ang:Forward() * math.random(25, 50) + VectorRand(-5, 5))
	end
end

net.Receive("hg_eye_gore_pop", function()
	local ent = net.ReadEntity()
	local side = net.ReadString()
	if not IsValid(ent) or not eyeData[side] then return end
	spawnEye(ent, side)
end)

hook.Add("PostDrawOpaqueRenderables", "hg_eye_gore_draw", function()
	eachTarget(function(ent, org)
		if hiddenOwnHead(ent) or org.headamputated then return end
		local attID = ent:LookupAttachment("eyes")
		if not attID or attID <= 0 then return end
		local att = ent:GetAttachment(attID)
		if not att then return end
		for _, side in ipairs(sides) do
			local v = eyeValue(org, side)
			local hangFlag = org[side == "l" and "eyeHangL" or "eyeHangR"]
			local popped = eyePopped(org, side)
			local hanging = v >= 1 or hangFlag
			ent.hgEyeFlesh = ent.hgEyeFlesh or {}
			if hanging or popped then
				if not ent.hgEyeFlesh[side] then
					ent.hgEyeFlesh[side] = true
					applyFlesh(ent, side)
				end
			else
				resetFlesh(ent, side)
			end
			-- Здоровый глаз (нет выпячивания, не выбит и не выбит из глазницы) не рисуем.
			if popped or (not hanging and v < BULGE_DRAW) then continue end
			local cfg = eyeData[side]
			local offset = hanging and cfg.hang.offset or cfg.bulge.offset
			local angle = hanging and cfg.hang.angle or cfg.bulge.angle
			local m = eyeModel(cfg.model)
			if not IsValid(m) then continue end
			local wPos, wAng = LocalToWorld(offset, angle, att.Pos, att.Ang)
			m:SetPos(wPos)
			m:SetAngles(wAng)
			m:SetupBones()
			m:DrawModel()
		end
	end)
end)

local function eyeLost(org, side)
	local k = side == "l" and "L" or "R"
	return (org["eyePopped" .. k] or org["eyeHang" .. k] or (org["eye" .. k] or 0) >= 1) and true or false
end

-- ---------------------------------------------------------------------------
-- Слепота от потери глаз.
-- Считается по флагам глаза на клиенте (eyePopped/eyeHang/eye), а не по
-- org.blindness: blindness приходит с сервера отдельным полем и может не
-- совпадать с фактическим состоянием глаз. Никаких материалов не используется,
-- поэтому эффект не зависит от аддона с effects/shaders/zb_*.
-- ---------------------------------------------------------------------------
local cvFx = CreateClientConVar("hg_eye_fx", "1", true, false, "Сила эффекта слепоты от потери глаз, 0 - выключить")

local function localOrganism()
	local lp = LocalPlayer()
	if not IsValid(lp) or not lp:Alive() then return end

	-- Флаги глаз ставит hg.EyeGore на организме игрока, поэтому сначала он.
	-- hg.GetCurrentCharacter может вернуть фейковый труп с другим организмом.
	local org = lp.organism or lp.new_organism
	if not org or isbool(org) then
		local ent = hg.GetCurrentCharacter(lp)
		if not IsValid(ent) then return end
		org = ent.organism or ent.new_organism
	end
	if not org or isbool(org) then return end
	return org
end

local function eyeState(org)
	if not org then return 0, 0 end
	return eyeLost(org, "l") and 1 or 0, eyeLost(org, "r") and 1 or 0
end

-- Затемнение. Один глаз - половина экрана со стороны потерянного глаза,
-- оба - почти полная темнота.
hook.Add("HUDPaint", "hg_eye_blind_overlay", function()
	local scale = cvFx:GetFloat()
	if scale <= 0 then return end
	local L, R = eyeState(localOrganism())
	if L == 0 and R == 0 then return end

	local sw, sh = ScrW(), ScrH()
	draw.NoTexture()

	if L == 1 and R == 1 then
		surface.SetDrawColor(0, 0, 0, 240 * math.Clamp(scale, 0, 1))
		surface.DrawRect(0, 0, sw, sh)
		return
	end

	local left = (L == 1)
	local alpha = 190 * math.Clamp(scale, 0, 1)
	local half = sw * 0.5

	surface.SetDrawColor(0, 0, 0, alpha)
	surface.DrawRect(left and 0 or half, 0, half, sh)

	-- растушёвка к центру, чтобы граница не выглядела ножом
	local steps = 16
	local w = half / steps
	for i = 1, steps do
		local a = alpha * (1 - i / (steps + 1))
		surface.SetDrawColor(0, 0, 0, a)
		if left then
			surface.DrawRect(half - i * w, 0, w, sh)
		else
			surface.DrawRect(half + (i - 1) * w, 0, w, sh)
		end
	end
end)

-- Обесцвечивание, затемнение изображения и размытие.
hook.Add("RenderScreenspaceEffects", "hg_eye_blind_fx", function()
	local scale = cvFx:GetFloat()
	if scale <= 0 then return end
	local L, R = eyeState(localOrganism())
	if L == 0 and R == 0 then return end

	local both = (L == 1 and R == 1)
	local k = math.Clamp(scale, 0, 1)

	DrawColorModify({
		["$pp_colour_colour"] = both and (0.15 * k) or (1 - 0.45 * k),
		["$pp_colour_brightness"] = both and (-0.40 * k) or (-0.12 * k),
	})

	DrawMotionBlur(both and (0.55 * k) or (0.30 * k), 0.6, 0.02)
end)
