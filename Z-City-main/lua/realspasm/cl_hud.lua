--[[
    Клиентский HUD.

    Показывает состояние, шкалу возбуждения и кальций, таймер фазы.
    Все данные приходят с сервера через NW-переменные, клиент сам
    ничего не считает.
]]

hg = hg or {}
local R = hg.realspasm
R.Tag("cl_hud")

local enable = CreateClientConVar("hg_rs_hud", "1", true, false,
    "Показывать индикатор судорог")

local COLORS = {
    tonic       = Color(255,  80,  80),
    clonic      = Color(255, 160,  60),
    postictal   = Color(140, 140, 210),
    tetany      = Color(255, 220,  60),
    cramp       = Color(255, 200, 120),
    contracture = Color(180, 120, 255),
    decorticate = Color(120, 200, 255),
    decerebrate = Color(255, 100, 100),
}

local PANEL_W   = 300
local PANEL_H   = 86
local PAD       = 12

local function drawBar(x, y, w, h, frac, col, label)
    frac = math.Clamp(frac or 0, 0, 1)

    surface.SetDrawColor(30, 30, 34, 200)
    surface.DrawRect(x, y, w, h)

    surface.SetDrawColor(col.r, col.g, col.b, 230)
    surface.DrawRect(x, y, w * frac, h)

    surface.SetDrawColor(70, 70, 78, 220)
    surface.DrawOutlinedRect(x, y, w, h)

    draw.SimpleText(label, "DermaDefault", x + 4, y + h / 2, Color(235, 235, 240),
        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "RealSpasm", function()
    if not enable:GetBool() then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local state = ply:GetNWString("rs_state", "")
    if state == "" then return end

    local col = COLORS[state] or Color(255, 255, 255)

    local w, h = ScrW(), ScrH()
    local x = w / 2 - PANEL_W / 2
    local y = h * 0.74

    -- подложка
    surface.SetDrawColor(10, 10, 12, 190)
    surface.DrawRect(x, y, PANEL_W, PANEL_H)

    -- цветная полоса слева по типу состояния
    surface.SetDrawColor(col.r, col.g, col.b, 240)
    surface.DrawRect(x, y, 4, PANEL_H)

    draw.SimpleText(R.StateLabel(state), "DermaLarge",
        x + PAD, y + 8, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    -- возбуждение относительно порога приступа
    local drive = ply:GetNWFloat("rs_drive", 0)
    local frac = math.Clamp(drive / 1.6, 0, 1)

    local barCol = Color(90, 200, 120)
    if drive >= 1.0 then
        barCol = Color(255, 80, 80)
    elseif drive >= 0.6 then
        barCol = Color(255, 190, 70)
    end

    drawBar(x + PAD, y + 38, PANEL_W - 2 * PAD, 14, frac, barCol,
        string.format("возбуждение %.2f", drive))

    -- кальций: ниже 1.9 начинается тетания
    local ca = ply:GetNWFloat("rs_ca", 0)
    if ca > 0 then
        local caCol = (ca < 1.9) and Color(255, 220, 60) or Color(110, 160, 230)
        drawBar(x + PAD, y + 58, PANEL_W - 2 * PAD, 12,
            math.Clamp((ca - 1.0) / 1.6, 0, 1), caCol,
            string.format("кальций %.2f ммоль/л", ca))
    end
end)
