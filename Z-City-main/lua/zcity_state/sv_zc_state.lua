-- Z-City: состояния сознания. Сервер.
-- Только чтение полей ply.organism и свои хуки/сеть. Ядро не изменяется.
--
-- В состоянии «при смерти» считаем не одно число, а набор механизмов смерти.
-- Каждый механизм -> своя доля (frac, 1 = спокоен, 0 = вот-вот) и своё ETA.
-- Наружу уходит только доля и время; реальные величины (мл, проценты) НЕ отдаём.

if not SERVER then return end

if ZCS and ZCS.svDone then return end
ZCS = ZCS or {}
ZCS.svDone = true

util.AddNetworkString("zc_state")

local function conv(name, def, desc)
	return ConVarExists(name) and GetConVar(name) or CreateConVar(name, def, FCVAR_ARCHIVE, desc)
end

local cv_enable  = conv("zc_state_enable", "1", "Модуль состояний сознания (1 - вкл)")
local cv_rate    = conv("zc_state_rate", "4", "Частота обновлений состояния в секунду")
local cv_deadwin = conv("zc_state_dead_window", "6", "Сколько секунд после смерти показывать «МЁРТВ»")

local REASON = { PAIN = 1, SHOCK = 2, BLOOD = 3, BRAIN = 4, O2 = 5, HEART = 6, SPINE = 7, LUNGS = 8, ARTERY = 9 }

-- механизмы, которые рисуются отдельными полосами
local MECH_BLOOD = 1
local MECH_BRAIN = 2
local MECH_O2    = 3
local MECH_HEART = 4
local MECH_MAX   = 4

-- ---------- предиктор ----------

local function ema(prev, cur, dt, tau)
	if prev == nil then return cur end
	local a = 1 - math.exp(-dt / tau)
	return prev + (cur - prev) * a
end

local function track(P, key, value, dt)
	local e = P[key]
	if not e then
		P[key] = { v = value, r = 0 }
		return
	end
	if dt > 0 then
		e.r = ema(e.r, (value - e.v) / dt, dt, 0.6)
	end
	e.v = value
end

-- ---------- классификация ----------

-- o2 в ядре - таблица {кислород, ...}, но при неполной инициализации может прийти числом
local function o2val(org)
	local o = org.o2
	if type(o) == "table" then return o[1] or 30 end
	if type(o) == "number" then return o end
	return 30
end

local function brokenSpine(org)
	local f2 = (hg and hg.organism and hg.organism.fake_spine2) or 1
	local f3 = (hg and hg.organism and hg.organism.fake_spine3) or 0.5
	return (org.spine2 or 0) >= f2 or (org.spine3 or 0) >= f3
end

-- «не встанет без лечения»: зеркалим родной org.incapacitated из sv_blood.lua
local function isDying(org)
	if org.incapacitated then return true end
	if org.heartstop then return true end
	if (org.brain or 0) >= 0.4 then return true end
	if o2val(org) < 5 then return true end
	if (org.trachea or 0) >= 0.5 then return true end
	if brokenSpine(org) then return true end
	return false
end

-- ---------- механизмы смерти ----------

local function collectMech(org, P)
	local list = {}

	local function add(id, frac, eta)
		if not frac or frac ~= frac then return end
		frac = math.Clamp(frac, 0, 1)
		if eta and eta == eta and eta > 0 then
			eta = math.Clamp(eta, 0, 255)
		else
			eta = 0
		end
		list[#list + 1] = { id = id, frac = frac, eta = eta }
	end

	-- кровь: путь до порога отключки и до нуля
	local blood = org.blood or 5000
	local fBlood = math.Clamp(blood / 2600, 0, 1)
	if fBlood < 0.995 then
		local bleed = org.bleed or 0
		add(MECH_BLOOD, fBlood, bleed > 0.3 and (blood / bleed) or 0)
	end

	-- мозг: рост до 0.7 = смерть (sv_lungs.lua)
	local brain = org.brain or 0
	if brain > 0.02 then
		local br = P.brain and P.brain.r or 0
		add(MECH_BRAIN, math.Clamp(1 - brain / 0.7, 0, 1), br > 0.0008 and ((0.7 - brain) / br) or 0)
	end

	-- кислород
	local o2 = o2val(org)
	if o2 < 29 then
		local orate = P.o2 and P.o2.r or 0
		add(MECH_O2, math.Clamp(o2 / 30, 0, 1), orate < -0.05 and ((o2 - 0.25) / -orate) or 0)
	end

	-- сердце: асистолия / фибрилляция / нитевидный пульс
	local pulse = org.pulse or 70
	if org.heartstop or org.fibrillation or pulse < 55 then
		local frac = math.Clamp(pulse / 55, 0, 1)
		if org.heartstop then frac = math.min(frac, 0.12) end
		add(MECH_HEART, frac, 0)
	end

	-- не больше MECH_MAX полос, чтобы не превращать экран в радугу
	while #list > MECH_MAX do
		table.remove(list)
	end

	return list
end

-- ---------- пробуждение ----------

local function etaWake(org, P)
	local worst, reason = 0, REASON.PAIN

	local pain = org.pain or 0
	local painTurn = (org.pain_turn or 112) * 0.9
	if pain > painTurn then
		local d = -(P.pain and P.pain.r or 0)
		local t = d > 1 and (pain - painTurn) / d or 25
		if t > worst then worst, reason = t, REASON.PAIN end
	end

	local shock = org.shock or 0
	if shock >= 80 then
		local d = -(P.shock and P.shock.r or 0)
		local t = d > 1 and (shock - 80) / d or 25
		if t > worst then worst, reason = t, REASON.SHOCK end
	end

	local blood = org.blood or 0
	local need = 2460
	if blood < need then
		local d = P.blood and P.blood.r or 0
		if d > 0.1 then
			local t = (need - blood) / d
			if t > worst then worst, reason = t, REASON.BLOOD end
		elseif worst < 25 then
			worst, reason = 25, REASON.BLOOD
		end
	end

	if worst <= 0 then return nil end
	return worst, reason
end

-- ---------- отправка ----------

local function send(ply, state, reason, aggEta, ref, hb, list)
	net.Start("zc_state")
	net.WriteUInt(math.Clamp(state, 0, 3), 3)
	net.WriteUInt(math.Clamp(reason or 0, 0, 15), 4)
	net.WriteFloat(math.Clamp(aggEta or 0, 0, 255))
	net.WriteFloat(math.Clamp(ref or 0, 0, 255))
	net.WriteUInt(math.Clamp(math.floor((hb or 0) + 0.5), 0, 255), 8)

	local n = list and #list or 0
	if n > MECH_MAX then n = MECH_MAX end
	net.WriteUInt(n, 3)
	for i = 1, n do
		local e = list[i]
		net.WriteUInt(math.Clamp(e.id, 0, 7), 3)
		net.WriteUInt(math.Clamp(math.floor(e.frac * 255 + 0.5), 0, 255), 8)
		net.WriteUInt(math.Clamp(math.floor(e.eta + 0.5), 0, 255), 8)
	end
	net.Send(ply)
end

local function reset(ply)
	ply.zcs = nil
	ply.zcsPred = nil
end

hook.Add("PlayerSpawn", "zc_state_reset", function(ply)
	reset(ply)
	send(ply, 0, 0, 0, 0, 0, nil)
end)

hook.Add("PlayerDeath", "zc_state_mark", function(ply)
	local s = ply.zcs or {}
	s.deadAt = CurTime()
	ply.zcs = s
end)

-- ---------- тик ----------

hook.Add("Think", "zc_state_tick", function()
	if not cv_enable:GetBool() then return end

	local now = CurTime()
	local interval = 1 / math.max(cv_rate:GetInt(), 1)

	for _, ply in ipairs(player.GetAll()) do
		local org = ply.organism
		if IsValid(ply) and org then
			if now >= (ply.zcsNext or 0) then
				ply.zcsNext = now + interval

				local s = ply.zcs
				if not s then s = {} ply.zcs = s end
				local P = ply.zcsPred
				if not P then P = {} ply.zcsPred = P end

				local dt = now - (ply.zcsLast or (now - interval))
				if dt <= 0 then dt = interval end
				if dt > 1 then dt = 1 end
				ply.zcsLast = now

				track(P, "blood", org.blood or 0, dt)
				track(P, "brain", org.brain or 0, dt)
				track(P, "o2", o2val(org), dt)
				track(P, "pain", org.pain or 0, dt)
				track(P, "shock", org.shock or 0, dt)

				local state = 0
				if not ply:Alive() then
					if s.deadAt and now - s.deadAt < cv_deadwin:GetFloat() then state = 3 end
				elseif org.otrub then
					state = isDying(org) and 2 or 1
				end

				if s.state ~= state then
					s.state = state
					s.refWake = nil
					s.sent = nil
				end

				local reason, ref, list = 0, 0, nil
				local agg = 0

				if state == 3 then
					list = { { id = 0, frac = 1, eta = 0 } }

				elseif state == 2 then
					list = collectMech(org, P)

					-- общее время — самый близкий смертельный механизм
					for i = 1, #list do
						local e = list[i]
						if e.eta > 0 and (agg <= 0 or e.eta < agg) then agg = e.eta end
					end
					-- если ни один не отдаёт время (например, чистый heartstop),
					-- берём родной путь крови до 2500 мл
					if agg <= 0 then
						local tu = org.timetouncon or 0
						agg = (tu > 0 and tu < 200) and tu or 35
					end
					agg = math.Clamp(agg, 1, 255)
					ref = math.max(agg, 60)

					-- причина нужна только для служебных целей/конвара, по умолчанию скрыта
					local worstEta = 0
					for i = 1, #list do
						local e = list[i]
						if e.eta > 0 and (worstEta <= 0 or e.eta < worstEta) then
							worstEta = e.eta
							reason = (e.id == MECH_BLOOD and REASON.BLOOD)
								or (e.id == MECH_BRAIN and REASON.BRAIN)
								or (e.id == MECH_O2 and REASON.O2)
								or (e.id == MECH_HEART and REASON.HEART)
						end
					end

				elseif state == 1 then
					local t, r = etaWake(org, P)
					agg = math.Clamp(t or 25, 2, 255)
					reason = r or REASON.PAIN
					s.refWake = math.max(s.refWake or agg, agg, 8)
					ref = s.refWake
					list = { { id = 0, frac = math.Clamp(agg / ref, 0, 1), eta = agg } }
				end

				s.state, s.eta, s.ref, s.reason = state, agg, ref, reason

				local changed = s.sent == nil or s.sent.state ~= state
				if not changed then
					local old = s.sent.list or {}
					if #old ~= #(list or {}) then
						changed = true
					else
						for i = 1, #old do
							if math.abs(old[i].frac - list[i].frac) > 0.04
								or math.abs(old[i].eta - list[i].eta) > 2 then
								changed = true
								break
							end
						end
					end
					if math.abs((s.sent.eta or 0) - agg) > 1 then changed = true end
					if math.abs((s.sent.hb or 0) - (org.heartbeat or 0)) > 6 then changed = true end
				end

				if changed then
					local copy = {}
					for i = 1, #(list or {}) do copy[i] = { id = list[i].id, frac = list[i].frac, eta = list[i].eta } end
					s.sent = { state = state, eta = agg, ref = ref, hb = org.heartbeat or 0, list = copy }
					send(ply, state, reason, agg, ref, org.heartbeat or 0, list)
				end
			end
		end
	end
end)

-- ---------- диагностика ----------
-- zc_state_dump: вывести в консоль сервера и себе в консоль реальные значения
-- организма и вычисленное состояние. Нужен, если HUD не появляется.
concommand.Add("zc_state_dump", function(ply)
	local n = 0
	for _, p in ipairs(player.GetAll()) do
		local o = p.organism
		if o then
			n = n + 1
			local line = string.format(
				"%s | alive=%s otrub=%s incap=%s blood=%.0f bleed=%.2f brain=%.2f o2=%.1f pulse=%.0f shock=%.0f pain=%.0f heartstop=%s timetouncon=%.1f => state=%s",
				p:Nick(), tostring(p:Alive()), tostring(o.otrub), tostring(o.incapacitated),
				o.blood or -1, o.bleed or -1, o.brain or -1, o2val(o), o.pulse or -1,
				o.shock or -1, o.pain or -1, tostring(o.heartstop), o.timetouncon or -1,
				tostring((p.zcs or {}).state)
			)
			MsgN("[ZC-STATES] " .. line)
			if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, "[ZC-STATES] " .. line) end
		end
	end
	if n == 0 then
		local msg = "[ZC-STATES] ни у одного игрока нет ply.organism - ядро Z-City не загружено"
		MsgN(msg)
		if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, msg) end
	end
end)
