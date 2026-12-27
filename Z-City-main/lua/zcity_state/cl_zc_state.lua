-- Z-City: состояния сознания. Клиент — приём сети, сглаживание, звук.

if not CLIENT then return end

if ZCS and ZCS.clDone then return end
ZCS = ZCS or {}
ZCS.clDone = true

local function cconv(name, def, desc)
	return GetConVar(name) or CreateClientConVar(name, def, true, false, desc)
end

local cv_hud    = cconv("zc_state_hud", "1", "Показывать индикатор состояния")
local cv_nums   = cconv("zc_state_numbers", "1", "Показывать примерное время до события")
local cv_reason = cconv("zc_state_reason", "0", "Раскрывать механизм (по умолчанию скрыто: игрок видит только состояние)")
local cv_sound  = cconv("zc_state_sound", "1", "Звук сердца в состоянии «при смерти»")

ZCS.cv = {
	hud = cv_hud,
	nums = cv_nums,
	reason = cv_reason,
	sound = cv_sound,
	radius = cconv("zc_state_radius", "70", "Радиус первой дуги"),
	thick  = cconv("zc_state_thick", "4", "Толщина дуги"),
	gap    = cconv("zc_state_gap", "9", "Расстояние между дугами механизмов"),
	layer  = cconv("zc_state_layer", "1", "1 - поверх затемнения сознания (VGUI), 0 - обычный HUD"),
}

ZCS.cur = { state = 0, reason = 0, eta = 0, ref = 0, hb = 0, list = {}, baseEta = 0, baseT = 0 }

local c = ZCS.cur

net.Receive("zc_state", function()
	local state  = net.ReadUInt(3)
	local reason = net.ReadUInt(4)
	local eta    = net.ReadFloat()
	local ref    = net.ReadFloat()
	local hb     = net.ReadUInt(8)
	local n      = net.ReadUInt(3)

	local incoming = {}
	for i = 1, n do
		local id   = net.ReadUInt(3)
		local frac = net.ReadUInt(8) / 255
		local et   = net.ReadUInt(8)
		incoming[i] = { id = id, frac = frac, eta = et }
	end

	local now = CurTime()
	local shown = math.max(0, c.baseEta - (now - c.baseT))

	if state ~= c.state then
		c.baseEta = eta
	elseif eta > 0 then
		c.baseEta = Lerp(0.35, shown > 0 and shown or eta, eta)
	else
		c.baseEta = 0
	end
	c.baseT = now

	-- сохраняем сглаженную долю между пакетами, чтобы полосы не дёргались
	for i = 1, #incoming do
		local old = c.list[i]
		if old and old.id == incoming[i].id then
			incoming[i].cur = old.cur or incoming[i].frac
		else
			incoming[i].cur = incoming[i].frac
		end
	end

	c.list = incoming
	c.state, c.reason, c.ref, c.hb = state, reason, ref, hb
end)

-- плавное подтягивание долей (вызывается из отрисовки)
function ZCS.UpdateList()
	local dt = FrameTime()
	if dt <= 0 then dt = 0.01 end
	for i = 1, #c.list do
		local e = c.list[i]
		e.cur = Lerp(math.Clamp(dt * 6, 0, 1), e.cur or e.frac, e.frac)
	end
end

-- Сколько осталось по часам клиента (между пакетами дотикивает само).
function ZCS.GetEta()
	if c.state == 0 or c.baseEta <= 0 then return 0 end
	return math.max(0, c.baseEta - (CurTime() - c.baseT))
end

function ZCS.GetFrac()
	local eta = ZCS.GetEta()
	if eta <= 0 or c.ref <= 0 then return 0 end
	return math.Clamp(eta / c.ref, 0, 1)
end

-- ---------- звук сердца ----------

local SND = "heartbeat/heartbeat_single.wav"
local sndOk
local nextBeat = 0

hook.Add("Think", "zc_state_sound", function()
	if not ZCS.cv.sound:GetBool() then nextBeat = 0 return end
	if c.state ~= 2 then nextBeat = 0 return end

	if sndOk == nil then sndOk = file.Exists("sound/" .. SND, "GAME") end
	if not sndOk then return end

	-- ядро само играет пульс при heartbeat > 30 — не дублируем
	local hb = c.hb or 0
	if hb > 30 then return end

	local now = CurTime()
	if nextBeat > now then return end

	local bpm = math.Clamp(hb >= 4 and hb or 26, 18, 200)
	nextBeat = now + 60 / bpm

	local frac = ZCS.GetFrac()
	local vol = math.Clamp(0.55 - frac * 0.3, 0.15, 0.6)
	local pitch = math.Clamp(60 + (1 - frac) * 40, 60, 100)

	local ply = LocalPlayer()
	if IsValid(ply) then
		EmitSound(SND, ply:EyePos(), 0, CHAN_AUTO, vol, 60, nil, pitch)
	end
end)

-- ---------- диагностика ----------
-- zc_state_test: рисует HUD искусственно, не трогая сервер.
-- Если после этого дуги появились - приём сети/отрисовка живы, причина на сервере.
concommand.Add("zc_state_test", function()
	local c = ZCS.cur
	c.state, c.reason = 2, 3
	c.baseEta, c.baseT, c.ref, c.hb = 24, CurTime() - 1, 30, 22
	c.list = {
		{ id = 1, frac = 0.35, eta = 22, cur = 0.35 },
		{ id = 3, frac = 0.55, eta = 40, cur = 0.55 },
		{ id = 4, frac = 0.80, eta = 70, cur = 0.80 },
	}
	timer.Create("zc_state_test_end", 8, 1, function()
		c.state, c.baseEta, c.list, c.hb = 0, 0, {}, 0
	end)
	MsgN("[ZC-STATES] тест HUD включён на 8 секунд")
end)
