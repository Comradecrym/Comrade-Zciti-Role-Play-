-- Z-City: состояния сознания. HUD.
-- Наружу — только состояние и примерное время. Механизмы видны как полосы,
-- но без подписей и без единой реальной величины.

if not CLIENT then return end

ZCS = ZCS or {}

surface.CreateFont("ZCS_Title", { size = 20, weight = 800, antialias = true, extended = true })
surface.CreateFont("ZCS_Eta", { size = 17, weight = 700, antialias = true, extended = true })
surface.CreateFont("ZCS_Reason", { size = 13, weight = 500, antialias = true, extended = true })

local C_TEAL   = Color(56, 224, 208)
local C_BLUE   = Color(10, 108, 255)
local C_ORANGE = Color(255, 106, 0)
local C_RED    = Color(193, 18, 31)
local C_GREY1  = Color(135, 143, 152)
local C_GREY2  = Color(70, 76, 84)

local STATE_NAME = {
	[1] = "Без сознания",
	[2] = "При смерти",
	[3] = "МЁРТВ",
}

local WHITE_TEX = surface.GetTextureID("vgui/white")

local function mix(a, b, t)
	t = math.Clamp(t, 0, 1)
	return Color(
		math.floor(a.r + (b.r - a.r) * t),
		math.floor(a.g + (b.g - a.g) * t),
		math.floor(a.b + (b.b - a.b) * t),
		255
	)
end

-- доля 1 = спокоен (бирюза), 0.55 = оранжевый, 0 = красный
local function severityColor(f)
	if f >= 0.55 then
		return mix(C_ORANGE, C_TEAL, (f - 0.55) / 0.45)
	end
	return mix(C_RED, C_ORANGE, f / 0.55)
end

-- Дуга: только заполненная часть, круга-подложки нет.
local function drawArc(cx, cy, r, thick, startDeg, sweepDeg, c1, c2, alpha)
	if sweepDeg <= 0.4 or r <= 1 then return end

	local lenPerDeg = r * math.pi / 180
	local segs = math.max(2, math.ceil(math.abs(sweepDeg) * lenPerDeg / 4))
	local step = sweepDeg / segs
	local tall = math.abs(step) * lenPerDeg + 1.2

	surface.SetTexture(WHITE_TEX)

	for i = 0, segs - 1 do
		local a = math.rad(startDeg + step * (i + 0.5))
		local x = cx + math.cos(a) * r
		local y = cy + math.sin(a) * r

		local col = mix(c1, c2, segs > 1 and (i / (segs - 1)) or 0)
		col.a = alpha

		surface.SetDrawColor(col)
		surface.DrawTexturedRectRotated(x, y, thick, tall, math.deg(a) + 90)
	end
end

local function drawText(text, font, x, y, col)
	draw.SimpleText(text, font, x + 1, y + 2, Color(0, 0, 0, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(text, font, x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawIndicator()
	local cur = ZCS.cur
	local state = cur.state
	if not state or state == 0 then return end

	local cv = ZCS.cv
	if not cv or not cv.hud then return end
	if not cv.hud:GetBool() then return end

	ZCS.UpdateList()

	local cx, cy = ScrW() / 2, ScrH() / 2
	local r0 = math.max(cv.radius:GetFloat(), 24)
	local thick = math.max(cv.thick:GetFloat(), 1)
	local gap = math.max(cv.gap:GetFloat(), thick + 2)

	local eta = ZCS.GetEta()

	-- пульсация
	local pulse = 1
	if state == 1 then
		pulse = 0.88 + 0.12 * (0.5 + 0.5 * math.sin(CurTime() * math.pi))
	elseif state == 2 then
		local hb = math.Clamp(cur.hb or 26, 18, 200)
		pulse = 0.82 + 0.18 * (0.5 + 0.5 * math.sin(CurTime() * math.pi * 2 * hb / 60))
		if eta > 0 and eta < 5 then
			pulse = pulse * (0.55 + 0.45 * math.abs(math.sin(CurTime() * 9)))
		end
	else
		pulse = 0.72
	end
	local alpha = math.Clamp(math.floor(255 * pulse), 0, 255)

	local list = cur.list or {}
	local outer = r0

	if state == 3 then
		-- мёртв: одно ровное серое кольцо
		drawArc(cx, cy, r0, thick + 7, -90, 360, C_GREY1, C_GREY2, math.Clamp(math.floor(alpha * 0.14), 0, 255))
		drawArc(cx, cy, r0, thick, -90, 360, C_GREY1, C_GREY2, alpha)
		outer = r0

	elseif state == 1 then
		-- без сознания: одна полоса, «сливается» к пробуждению
		local frac = ZCS.GetFrac()
		drawArc(cx, cy, r0, thick + 7, -90, frac * 360, C_TEAL, C_BLUE, math.Clamp(math.floor(alpha * 0.16), 0, 255))
		drawArc(cx, cy, r0, thick, -90, frac * 360, C_TEAL, C_BLUE, alpha)
		outer = r0

	else
		-- при смерти: по полосе на каждый активный механизм
		for i = 1, #list do
			local e = list[i]
			local f = math.Clamp(e.cur or e.frac, 0, 1)
			local r = r0 + (i - 1) * gap
			if r > outer then outer = r end

			local col = severityColor(f)
			local dark = mix(col, Color(0, 0, 0), 0.45)
			local a = alpha
			if f < 0.25 then
				a = math.Clamp(math.floor(a * (0.7 + 0.3 * math.abs(math.sin(CurTime() * 6 + i)))), 0, 255)
			end

			drawArc(cx, cy, r, thick + 6, -90, f * 360, col, dark, math.Clamp(math.floor(a * 0.15), 0, 255))
			drawArc(cx, cy, r, thick, -90, f * 360, col, dark, a)
		end
	end

	-- состояние
	local titleCol
	if state == 3 then
		titleCol = Color(C_GREY1.r, C_GREY1.g, C_GREY1.b, 240)
	elseif state == 1 then
		titleCol = Color(C_TEAL.r, C_TEAL.g, C_TEAL.b, 245)
	else
		titleCol = severityColor(ZCS.GetFrac())
		titleCol = Color(titleCol.r, titleCol.g, titleCol.b, 245)
	end
	drawText(STATE_NAME[state], "ZCS_Title", cx, cy - outer - 30, titleCol)

	if state == 3 then return end

	-- единственная цифра на экране — примерное время до события
	if cv.nums:GetBool() and eta > 0 then
		local txt
		if cur.ref and cur.ref > 0 and eta > cur.ref then
			txt = "> " .. math.floor(cur.ref) .. " с"
		else
			txt = ZCS.FormatEta(eta)
		end
		local label = (state == 1) and ("очнётся " .. txt) or ("смерть " .. txt)
		drawText(label, "ZCS_Eta", cx, cy + outer + 26, Color(232, 238, 244, 235))
	end

	-- по умолчанию выключено: раскрывать механизм игроку не хотим
	if cv.reason:GetBool() and cur.reason and cur.reason > 0 then
		local txt = ZCS.REASON_TEXT and ZCS.REASON_TEXT[cur.reason]
		if txt then
			drawText(txt, "ZCS_Reason", cx, cy + outer + 48, Color(154, 164, 174, 205))
		end
	end
end

ZCS.DrawIndicator = drawIndicator

local function active()
	if not ZCS.cv then return false end
	local cur = ZCS.cur
	if not cur or not cur.state or cur.state == 0 then return false end
	return IsValid(LocalPlayer())
end

-- Слой 1: VGUI-панель. Нужна только на время состояния: ядро держит ScreenFade,
-- а он рисуется поверх HUDPaint. Панель обязана быть абсолютно прозрачной — фон
-- DPanel по умолчанию закрашивает весь экран и перекрывает HUD с хотбаром оружия.
local overlay

local function dropOverlay()
	if IsValid(overlay) then overlay:Remove() end
	overlay = nil
end

local function makeOverlay()
	if IsValid(overlay) then return overlay end

	overlay = vgui.Create("DPanel")
	overlay:SetPos(0, 0)
	overlay:SetSize(ScrW(), ScrH())
	overlay:SetMouseInputEnabled(false)
	overlay:SetKeyboardInputEnabled(false)
	overlay:SetZPos(32767)
	overlay:SetPaintBackground(false)
	overlay:SetPaintBorderEnabled(false)
	overlay.PaintBackground = function() end
	overlay.Paint = function()
		if not active() then return end
		if not ZCS.cv or not ZCS.cv.layer:GetBool() then return end
		local cvh = GetConVar("cl_drawhud")
		if cvh and not cvh:GetBool() then return end
		drawIndicator()
	end

	return overlay
end

-- панель существует только пока есть состояние; в обычной игре её нет вообще
hook.Add("Think", "zc_state_overlay_life", function()
	if not ZCS.cv then return end
	if ZCS.cv.layer:GetBool() and active() then
		makeOverlay()
	elseif IsValid(overlay) then
		dropOverlay()
	end
end)

hook.Add("OnScreenSizeChanged", "zc_state_overlay_resize", function()
	if IsValid(overlay) then overlay:SetSize(ScrW(), ScrH()) end
end)

hook.Add("HUDPaint", "zc_state_hud_paint", function()
	if not ZCS.cv or not active() then return end
	if ZCS.cv.layer:GetBool() then return end
	drawIndicator()
end)
