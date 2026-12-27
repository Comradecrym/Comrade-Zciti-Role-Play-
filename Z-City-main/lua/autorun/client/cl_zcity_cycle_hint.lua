local FONT = "HomigradFontSmall"
local FADE_SPEED = 5
local alpha = 0

local function col(r, g, b, a)
	return Color(r, g, b, math.floor(a * alpha))
end

hook.Add("HUDPaint", "zcity_cycle_hint", function()
	local ply = LocalPlayer()
	local wep = IsValid(ply) and ply:Alive() and ply:GetActiveWeapon()
	local needCycle = IsValid(wep) and wep.CycleAction and wep.drawBullet == false

	if needCycle then
		alpha = math.Approach(alpha, 1, FrameTime() * FADE_SPEED)
	else
		alpha = 0
	end
	if alpha <= 0 then return end

	local text, key = "Дослать патрон", "ЛКМ"
	surface.SetFont(FONT)
	local textW, textH = surface.GetTextSize(text)
	local keyTextW, keyTextH = surface.GetTextSize(key)

	local pad = ScreenScale(2)
	local keyW, keyH = keyTextW + pad * 2, keyTextH + pad * 0.5
	local boxW = pad + keyW + pad + textW + pad
	local boxH = math.max(keyH, textH) + pad * 1.5
	local x = ScrW() * 0.5 - boxW * 0.5
	local y = ScrH() * 0.58 - boxH * 0.5
	local midY = y + boxH * 0.5

	draw.RoundedBox(4, x, y, boxW, boxH, col(0, 0, 0, 170))

	local keyX = x + pad
	draw.RoundedBox(3, keyX, midY - keyH * 0.5, keyW, keyH, col(60, 60, 60, 200))
	draw.SimpleText(key, FONT, keyX + keyW * 0.5, midY, col(200, 200, 200, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(text, FONT, keyX + keyW + pad, midY, col(180, 180, 180, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end)
