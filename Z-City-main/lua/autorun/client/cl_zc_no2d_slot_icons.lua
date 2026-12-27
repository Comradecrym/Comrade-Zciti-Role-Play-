--[[----------------------------------------------------------------------------
	Z-City | отключение 2D-иконок оружия на теле (клиент)

	Что делает: глушит WS.DrawBodySlotSelector из аддона 3760607542
	(lua/zcity_inventory/hud/cl_weapon_selector.lua), то есть убирает квадраты
	с иконками, которые висят поверх тела в HUD.

	Что НЕ трогает: 3D-модель в кобуре (её рисуют gamemode и/или
	zcity_holster_model), меню выбора оружия WeaponSelectorDraw, удержание
	слота, работу рюкзака и сетевые сообщения.

	Зачем перехват снаружи: аддон грузится из .gma (addons/3760607542.gma),
	правка внутри архива слетит при обновлении из Workshop. Здесь мы
	подменяем одну табличную функцию в hg.WeaponSelector после того, как
	аддон реально загрузился.
----------------------------------------------------------------------------]]--

if SERVER then return end

local cvOff = CreateClientConVar("zc_no2d_slot_icons", "1", true, false,
	"1 - не рисовать 2D-иконки оружия на теле (3D-модель остаётся)")

-- Ссылка на оригинал, чтобы можно было вернуть штатное поведение в рантайме
local original = nil
local wrapper = nil

local function WS()
	local ws = hg and hg.WeaponSelector
	if istable(ws) then return ws end
	return nil
end

local function Install()
	local ws = WS()
	if not ws then return false end

	local current = ws.DrawBodySlotSelector
	if type(current) ~= "function" then return false end
	if current == wrapper then return true end -- уже стоит

	original = current

	wrapper = function(ply)
		if cvOff:GetBool() then return end
		return original(ply)
	end
	wrapper.zc_no2d_installed = true

	ws.DrawBodySlotSelector = wrapper
	return true
end

-- Аддон грузится позже autorun'а (через hook "HomigradRun" и timer.Simple(0)),
-- поэтому ставим перехват опросом, а не сразу.
local tries = 0
local hookName = "zc_no2d_slot_icons_wait"

local function StopWaiting()
	if hookName then
		hook.Remove("Think", hookName)
		hookName = nil
	end
end

hook.Add("Think", "zc_no2d_slot_icons_wait", function()
	tries = tries + 1

	if Install() then
		StopWaiting()
		return
	end

	-- ~20 секунд при 60 fps: если аддона нет вообще, дальше смысла ждать нет
	if tries > 1200 then StopWaiting() end
end)

-- Если аддон перезагрузили (смена карты, рестарт Lua), перехват ставится заново
local rearm = "zc_no2d_slot_icons_rearm"
local function Rearm()
	wrapper = nil
	tries = 0
	if Install() then return end
	if hookName then return end

	hookName = "zc_no2d_slot_icons_wait"
	hook.Add("Think", hookName, function()
		tries = tries + 1
		if Install() then StopWaiting() return end
		if tries > 1200 then StopWaiting() end
	end)
end

hook.Add("InitPostEntity", rearm, Rearm)
hook.Add("OnGamemodeLoaded", rearm, Rearm)

-- Диагностика: показывает состояние перехвата и источник аддона
concommand.Add("zc_no2d_status", function()
	local ws = WS()
	local current = ws and ws.DrawBodySlotSelector

	MsgC(Color(120, 200, 255), "[zc_no2d] ")
	if not ws then
		MsgC(color_white, "hg.WeaponSelector не найден — аддон 3760607542 не загружен\n")
		return
	end

	if current == wrapper then
		MsgC(Color(120, 255, 120), "перехват активен")
	elseif type(current) == "function" then
		MsgC(Color(255, 200, 120), "перехват НЕ активен (функция штатная)")
	else
		MsgC(Color(255, 120, 120), "DrawBodySlotSelector отсутствует")
	end

	MsgC(color_white, string.format(" | zc_no2d_slot_icons = %d | оригинал сохранён: %s\n",
		cvOff:GetInt(), original and "да" or "нет"))
end, nil, "Состояние отключения 2D-иконок на теле")
