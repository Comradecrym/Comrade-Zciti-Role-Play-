-- Индикаторы стамины бега и стамины рук.
-- Иммерсивный режим: ничего не рисуется, пока стамина в норме; полоски
-- появляются только когда ресурс просел, и сами гаснут после восстановления.
local cvEnabled = CreateClientConVar("hg_stamina_hud", "1", true, false, "Показывать индикаторы стамины (0 — выключить)")
local cvAlways = CreateClientConVar("hg_stamina_hud_always", "0", true, false, "Показывать индикаторы всегда, даже при полной стамине")
local cvNumbers = CreateClientConVar("hg_stamina_hud_numbers", "0", true, false, "Показывать проценты рядом с полосками")

local RUN_SHOW = 0.9 -- порог появления полоски бега
local ARM_SHOW = 0.75 -- порог появления полоски рук
local RUN_W, RUN_H = 170, 3
local ARM_W, ARM_H = 110, 2
local GAP = 6
local OFFSET_Y = 62 -- отступ вниз от прицела
local FADE = 6 -- скорость плавного появления/исчезновения

local colTrack = Color(0, 0, 0, 150)
local colLow = Color(198, 54, 40)
local colMid = Color(214, 168, 62)
local colOk = Color(152, 176, 152)

local state = {
	run = { frac = 1, alpha = 0, target = 0 },
	arm = { frac = 1, alpha = 0, target = 0 },
}

local function organismOf(ply)
	if not IsValid(ply) then return nil end
	return ply.new_organism or ply.organism
end

local function fraction(entry)
	if not istable(entry) then return nil end

	local cur = entry[1]
	local maxv = entry.max

	if not isnumber(cur) or not isnumber(maxv) or maxv <= 0 then return nil end

	return math.Clamp(cur / maxv, 0, 1)
end

local function colorFor(frac)
	if frac > 0.55 then return colOk end
	if frac > 0.25 then return colMid end
	return colLow
end

local function drawBar(x, y, w, h, frac, alpha, col, jitter)
	if alpha <= 0.01 then return end

	surface.SetDrawColor(colTrack.r, colTrack.g, colTrack.b, colTrack.a * alpha)
	surface.DrawRect(x - 1, y - 1, w + 2, h + 2)

	surface.SetDrawColor(col.r, col.g, col.b, 235 * alpha)
	surface.DrawRect(x + (jitter or 0), y, w * frac, h)

	if cvNumbers:GetBool() then
		draw.SimpleText(math.floor(frac * 100 + 0.5) .. "%", "HomigradFontVSmall", x + w + 6, y - 1, Color(235, 235, 235, 220 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end

local function update(view, frac, showThreshold)
	local ft = FrameTime()

	if not frac then
		frac = 1
	end

	local on = cvAlways:GetBool() or frac < showThreshold

	view.frac = Lerp(math.Clamp(ft * 10, 0, 1), view.frac, frac)
	view.alpha = math.Approach(view.alpha, on and 1 or 0, ft * FADE)
end

hook.Add("HUDPaint", "ZCity_StaminaHUD", function()
	if not cvEnabled:GetBool() then
		state.run.alpha = 0
		state.arm.alpha = 0
		return
	end

	local ply = LocalPlayer()

	if not IsValid(ply) or not ply:Alive() then
		state.run.alpha = 0
		state.arm.alpha = 0
		return
	end

	local org = organismOf(ply)

	if not org then return end

	local runFrac = fraction(org.stamina)
	local armFrac = fraction(org.armstamina)

	update(state.run, runFrac, RUN_SHOW)
	update(state.arm, armFrac, ARM_SHOW)

	local scrW, scrH = ScrW(), ScrH()
	local cx = scrW * 0.5
	local y = scrH * 0.5 + OFFSET_Y

	if runFrac then
		local pulse = org.pulse or 70
		local beat = runFrac < 0.25 and (1 - 0.18 * (0.5 + 0.5 * math.sin(CurTime() * (pulse / 60) * math.pi * 2))) or 1
		drawBar(cx - RUN_W * 0.5, y, RUN_W, RUN_H, state.run.frac, state.run.alpha * beat, colorFor(state.run.frac), 0)
	end

	if armFrac then
		-- руки трясутся: полоска тоже
		local shake = (1 - state.arm.frac) ^ 2 * 2.5 * (state.arm.frac < 0.45 and 1 or 0)
		local jitter = shake > 0 and math.Rand(-shake, shake) or 0
		drawBar(cx - ARM_W * 0.5, y + RUN_H + GAP, ARM_W, ARM_H, state.arm.frac, state.arm.alpha, colorFor(state.arm.frac), jitter)
	end
end)
