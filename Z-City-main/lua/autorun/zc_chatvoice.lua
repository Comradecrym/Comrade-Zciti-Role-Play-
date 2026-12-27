--[[
	Chat Voice (zc_chatvoice) - works in Sandbox and Z-City
	When someone chats, their message types out above their head with a blip per letter, in their voice.
	Settings: spawn menu, Utilities > Chat Voice. Each player picks their own voice, pitch and speed.

	Your own voices: make a folder sound/zc_chatvoice/<voicename>/ with short .wav/.ogg/.mp3 blips
	(mono, so they come from the speaker). It shows up in the voice list.

	Voice modifiers (zccv_modifiers, superadmins switch it in the menu): how a message ends changes how it sounds
	  !  shout    !!  yell    !!!  scream    (ALL CAPS counts as one more level, up to scream)
	     louder, carries further, bigger text that shakes, a bit faster and higher
	  ?  the pitch rises over the last letters, and the bubble bobs
	  ... slower, quieter, a little lower
	Voice muffling (zccv_muffle, superadmins switch it in the menu): walls between you and the speaker
	  1 wall: muffled and quieter, 2 walls: very muffled, 3 or more: silent. Around a corner only a bit quieter.
	  Their bubble loses letters like Z-City's chat ("T-i- i- ho- i t-lk"): more walls and more distance, more gone. The muffle filters are the ones the
	  "Sound Muffling Effect" addon (Workshop 3529402381) uses. With that addon installed, you can switch ours off.
]]

local BUILTIN = {
	Blip       = {"buttons/blip1.wav"},
	["Blip 2"] = {"buttons/blip2.wav"},
	Click      = {"buttons/lightswitch2.wav"},
	Beep       = {"buttons/button17.wav"},
	Tick       = {"buttons/button16.wav"},
	Typewriter = {"buttons/button14.wav", "buttons/button15.wav"},
	Soft       = {"ui/buttonrollover.wav"},
	Menu       = {"garrysmod/ui_click.wav"},
	Hover      = {"garrysmod/ui_hover.wav"},
	Talk       = {"common/talk.wav"},
	Pop        = {"garrysmod/balloon_pop_cute.wav"},
	Radio      = {"buttons/combine_button1.wav", "buttons/combine_button2.wav", "buttons/combine_button3.wav"},
	Scanner    = {"npc/scanner/scanner_blip1.wav"},
	Rollermine = {"npc/roller/mine/rmine_blip1.wav"},
	Turret     = {"npc/turret_floor/ping.wav"},
}


-- each player's own settings; USERINFO so the server can pass them on to everyone
CreateClientConVar("zccv_voice", "Blip", true, true, "Chat Voice: your voice")
CreateClientConVar("zccv_pitch", "100", true, true, "Chat Voice: your pitch (50-200)")
CreateClientConVar("zccv_variance", "6", true, true, "Chat Voice: random pitch wobble per letter")
CreateClientConVar("zccv_speed", "22", true, true, "Chat Voice: letters per second")
CreateClientConVar("zccv_sounds", "", true, true, "Chat Voice: your own sound paths, comma separated (overrides the voice)")

-- server switches (superadmins change them in the menu)
local cv_modifiers = CreateConVar("zccv_modifiers", "1", {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Chat Voice: ! ? ... and caps change how messages sound")
local cv_muffle = CreateConVar("zccv_muffle", "1", {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Chat Voice: walls muffle voices")

if SERVER then
	AddCSLuaFile()
	util.AddNetworkString("zc_chatvoice")

	local last = {}
	local function Speak(ply, text)
		if not (IsValid(ply) and isstring(text)) or text == "" or text[1] == "!" or text[1] == "/" then return end
		local key = ply:SteamID64() .. text
		if last[key] and last[key] > CurTime() then return end -- both chat hooks fired
		last[key] = CurTime() + 0.5
		net.Start("zc_chatvoice")
		net.WriteEntity(ply)
		net.WriteString(string.sub(text, 1, 200))
		net.WriteString(ply:GetInfo("zccv_voice"))
		net.WriteString(string.sub(ply:GetInfo("zccv_sounds"), 1, 300))
		net.WriteUInt(math.Clamp(ply:GetInfoNum("zccv_pitch", 100), 50, 200), 8)
		net.WriteUInt(math.Clamp(ply:GetInfoNum("zccv_variance", 6), 0, 40), 6)
		net.WriteUInt(math.Clamp(ply:GetInfoNum("zccv_speed", 22), 4, 60), 6)
		net.Broadcast()
	end
	hook.Add("PlayerSay", "zc_chatvoice", function(ply, text, team) if not team then Speak(ply, text) end end)
	hook.Add("HG_PlayerSay", "zc_chatvoice", function(ply, a, b)
		Speak(ply, isstring(a) and a or (istable(a) and a[1]) or b)
	end)

	util.AddNetworkString("zc_chatvoice_server")
	net.Receive("zc_chatvoice_server", function(_, ply)
		if not IsValid(ply) or not ply:IsSuperAdmin() then return end
		local name, on = net.ReadString(), net.ReadBool()
		if name ~= "zccv_modifiers" and name ~= "zccv_muffle" then return end
		RunConsoleCommand(name, on and "1" or "0")
	end)
	return
end

-- CLIENT
local cv_hear = CreateClientConVar("zccv_hear", "1", true, false, "Chat Voice: hear other people's voices")
local cv_hearself = CreateClientConVar("zccv_hear_self", "1", true, false, "Chat Voice: hear your own voice")
local cv_bubble = CreateClientConVar("zccv_bubble", "1", true, false, "Chat Voice: show other people's bubbles")
local cv_bubbleself = CreateClientConVar("zccv_bubble_self", "1", true, false, "Chat Voice: show your own bubble")
local cv_volume = CreateClientConVar("zccv_volume", "0.7", true, false, "Chat Voice: volume")

local function VoiceSounds(name)
	if BUILTIN[name] then return BUILTIN[name] end
	local list = {}
	for _, ext in ipairs({"wav", "ogg", "mp3"}) do
		for _, f in ipairs(file.Find("sound/zc_chatvoice/" .. name .. "/*." .. ext, "GAME")) do
			list[#list + 1] = "zc_chatvoice/" .. name .. "/" .. f
		end
	end
	return #list > 0 and list or BUILTIN.Blip
end

-- typed-in sound paths ("a.wav, b.wav"); only ones that exist on this game
local function CustomSounds(str)
	local list = {}
	for _, p in ipairs(string.Explode(",", str or "")) do
		p = string.Trim(p):gsub("^sound/", "")
		if p ~= "" and file.Exists("sound/" .. p, "GAME") then list[#list + 1] = p end
	end
	return #list > 0 and list or nil
end

local function VoiceNames()
	local names = table.GetKeys(BUILTIN)
	local _, dirs = file.Find("sound/zc_chatvoice/*", "GAME")
	for _, d in ipairs(dirs or {}) do names[#names + 1] = d end
	table.sort(names)
	return names
end

local talking = {} -- speaker -> {text, shown, voice, pitch, variance, speed, next, done}

local function Hears(ply)
	if ply == LocalPlayer() then return GetConVar("zccv_hear_self"):GetBool() end
	return GetConVar("zccv_hear"):GetBool()
end

local function Source(ply)
	local c = hg and hg.GetCurrentCharacter and hg.GetCurrentCharacter(ply)
	return IsValid(c) and c or ply
end

-- How a message ends: 0-3 = normal, shout, yell, scream; question; trailing off
local LEVELS = {
	[0] = {sndlvl = 65, vol = 1,    pitch = 0,  speed = 1,    font = "ZCCV_Bubble",  shake = 0,   color = Color(255, 255, 255)},
	[1] = {sndlvl = 75, vol = 1.2,  pitch = 4,  speed = 1.1,  font = "ZCCV_Bubble1", shake = 0.3, color = Color(255, 240, 220)},
	[2] = {sndlvl = 80, vol = 1.4,  pitch = 8,  speed = 1.2,  font = "ZCCV_Bubble2", shake = 0.7, color = Color(255, 215, 185)},
	[3] = {sndlvl = 85, vol = 1.6,  pitch = 16, speed = 1.35, font = "ZCCV_Bubble3", shake = 1.4, color = Color(255, 165, 145)},
}

local function Mood(text)
	local mood = {level = 0, question = false, trailing = false}
	if not cv_modifiers:GetBool() then return mood end
	local t = string.Trim(text)
	local tail = t:match("[%?!%.]+$") or ""
	local _, bangs = tail:gsub("!", "")
	mood.question = tail:find("?", 1, true) ~= nil
	mood.trailing = bangs == 0 and not mood.question and (tail:find("..", 1, true) ~= nil or t:sub(-3) == "\226\128\166")
	-- ALL CAPS: most of the letters, and enough of them ("OK" or "lol XD" don't count)
	local _, letters = t:gsub("%a", "")
	local _, upper = t:gsub("%u", "")
	local caps = letters >= 4 and upper / letters >= 0.7
	mood.level = math.min(bangs + (caps and 1 or 0), 3)
	return mood
end

-- Walls between the speaker and you: 0 clear, 0.5 around a corner, 1, 2, 3 (= too many to hear)
local function Blocks(ent)
	if not IsValid(ent) or ent:IsPlayer() or ent:IsNPC() or ent:IsRagdoll() or ent:IsWeapon() then return false end
	if ent:GetClass():find("door", 1, true) then return true end
	return ent:BoundingRadius() > 40 -- big props; small loose things don't
end

local function CountWalls(from, to)
	local walls, start = 0, from
	local dir = (to - from):GetNormalized()
	for _ = 1, 8 do
		local tr = util.TraceLine({start = start, endpos = to, mask = MASK_SOLID, filter = function(e) return Blocks(e) end})
		if tr.StartSolid and tr.FractionLeftSolid > 0 and tr.FractionLeftSolid < 1 then
			start = start + (to - start) * tr.FractionLeftSolid + dir -- step out of the wall we're in
		elseif tr.Hit then
			walls = walls + 1
			if walls >= 3 then return 3 end
			start = tr.HitPos + dir
		else
			return walls
		end
	end
	return walls
end

local function Occlusion(src)
	if not cv_muffle:GetBool() then return 0 end
	local head = src:LookupBone("ValveBiped.Bip01_Head1")
	local from = head and src:GetBonePosition(head) or src:WorldSpaceCenter()
	local to = LocalPlayer():EyePos()
	local walls = CountWalls(from, to)
	if walls ~= 1 then return walls end
	-- one wall: could the voice reach around it? (like Sound Muffling Effect's sound bouncing, lighter)
	for _, off in ipairs({Vector(0, 0, 60), Vector(60, 0, 0), Vector(-60, 0, 0), Vector(0, 60, 0), Vector(0, -60, 0)}) do
		local reach = util.TraceLine({start = from, endpos = from + off, mask = MASK_SOLID_BRUSHONLY}).HitPos
		if not util.TraceLine({start = reach, endpos = to, mask = MASK_SOLID_BRUSHONLY}).Hit then return 0.5 end
	end
	return 1
end

local MUFFLE = { -- walls -> {DSP preset, volume}
	[0] = {0, 1}, [0.5] = {0, 0.8}, [1] = {30, 0.6}, [2] = {14, 0.35},
}

local function Start(ent, text, voice, pitch, variance, speed, custom)
	local mood = Mood(text)
	local lv = LEVELS[mood.level]
	local s = speed * lv.speed
	if mood.trailing then s = s * 0.7 end
	-- which letters drop out when it's muffled: picked once, so the text doesn't flicker
	local order, rank = {}, {}
	for i = 1, #text do if text:sub(i, i):match("%w") then order[#order + 1] = i end end
	table.Shuffle(order)
	for k, i in ipairs(order) do rank[i] = k end
	talking[ent] = {text = text, shown = 0, sounds = CustomSounds(custom) or VoiceSounds(voice), pitch = pitch,
		variance = variance, speed = s, next = CurTime(), done = nil, mood = mood, occ = 0, occNext = 0,
		rank = rank, letters = #order, jx = 0, jy = 0, jNext = 0}
end

-- Like Z-City's chat: letters turn into "-", more of them the more muffled (walls) and the farther away
local GARBLE = {[0] = 0, [0.5] = 0.15, [1] = 0.45, [2] = 0.75}
local function Garble(t, shown, occ, dist)
	local f = (GARBLE[occ] or 0) + math.Clamp((dist - 512) / 512, 0, 1)
	if f <= 0 then return shown end
	local cut = math.Round(math.min(f, 1) * t.letters)
	return (shown:gsub("()%w", function(i) return (t.rank[i] or 0) <= cut and "-" or nil end))
end

net.Receive("zc_chatvoice", function()
	local ply, text, voice, custom = net.ReadEntity(), net.ReadString(), net.ReadString(), net.ReadString()
	local pitch, variance, speed = net.ReadUInt(8), net.ReadUInt(6), net.ReadUInt(6)
	if not IsValid(ply) then return end
	Start(ply, text, voice, pitch, variance, speed, custom)
end)


hook.Add("Think", "zc_chatvoice", function()
	local now = CurTime()
	for ply, t in pairs(talking) do
		if not IsValid(ply) or (t.done and now > t.done) then
			talking[ply] = nil
		elseif not t.done and now >= t.next then
			t.shown = t.shown + 1
			local ch = string.sub(t.text, t.shown, t.shown)
			local wait = 1 / t.speed
			if ch:match("[%.%!%?]") then wait = wait * 6 elseif ch == "," then wait = wait * 3 end
			local hear = (ply == LocalPlayer()) and cv_hearself:GetBool() or (ply ~= LocalPlayer() and cv_hear:GetBool())
			if hear and ch:match("%w") and t.shown % 2 == 1 then -- a blip every other letter
				local src = Source(ply)
				local mood, lv = t.mood, LEVELS[t.mood.level]
				local pitch = t.pitch + lv.pitch + math.random(-t.variance, t.variance)
				local vol = cv_volume:GetFloat() * lv.vol
				if mood.question then -- rises over the last letters
					local left = #t.text - t.shown
					if left < 8 then pitch = pitch + (8 - left) * 3 end
				end
				if mood.trailing then pitch, vol = pitch - 6, vol * 0.8 end

				local occ = 0
				if ply ~= LocalPlayer() then
					occ = Occlusion(src)
					t.occ, t.occNext = occ, now + 0.25 -- the bubble uses it too
				end
				local muffle = MUFFLE[occ]
				if muffle then
					local snd = t.sounds[math.random(#t.sounds)]
					src:EmitSound(snd, lv.sndlvl, math.Clamp(pitch, 30, 255), math.min(vol * muffle[2], 1), CHAN_AUTO, 0, muffle[1])
				end
			end
			t.next = now + wait
			if t.shown >= #t.text then t.done = now + 3 + #t.text * 0.03 end
		end
	end
end)

surface.CreateFont("ZCCV_Bubble", {font = "Roboto", size = 20, weight = 600})
surface.CreateFont("ZCCV_Bubble1", {font = "Roboto", size = 24, weight = 700})
surface.CreateFont("ZCCV_Bubble2", {font = "Roboto", size = 28, weight = 800})
surface.CreateFont("ZCCV_Bubble3", {font = "Roboto", size = 34, weight = 900})

hook.Add("HUDPaint", "zc_chatvoice", function()
	local eye = LocalPlayer():EyePos()
	for ply, t in pairs(talking) do
		local src = Source(ply)
		if ply == LocalPlayer() then
			if not cv_bubbleself:GetBool() or not LocalPlayer():ShouldDrawLocalPlayer() then continue end
		elseif not cv_bubble:GetBool() then
			continue
		end
		local pos = src:GetPos() + Vector(0, 0, src == ply and 80 or 30)
		local head = src:LookupBone("ValveBiped.Bip01_Head1")
		if head then pos = src:GetBonePosition(head) + Vector(0, 0, 14) end
		if pos:DistToSqr(eye) > 800 * 800 then continue end
		local sp = pos:ToScreen()
		if not sp.visible then continue end
		local alpha = t.done and math.Clamp((t.done - CurTime()) / 0.5, 0, 1) * 255 or 255

		-- behind walls: letters drop out (more walls, more gone); nothing past three walls
		local occ = 0
		if ply ~= LocalPlayer() and cv_muffle:GetBool() then
			if CurTime() > (t.occNext or 0) then t.occ, t.occNext = Occlusion(src), CurTime() + 0.25 end
			occ = t.occ or 0
			if occ >= 3 then continue end
		end

		local mood = t.mood or {level = 0}
		local lv = LEVELS[mood.level] or LEVELS[0]
		-- a small wobble, changing 20 times a second so it stays readable
		if lv.shake > 0 and CurTime() > (t.jNext or 0) then
			t.jNext = CurTime() + 0.05
			t.jx, t.jy = math.Rand(-lv.shake, lv.shake), math.Rand(-lv.shake, lv.shake)
		end
		local x, y = sp.x + (lv.shake > 0 and t.jx or 0), sp.y + (lv.shake > 0 and t.jy or 0)
		if mood.question then y = y + math.sin(CurTime() * 6) * 2 end
		local text = string.sub(t.text, 1, t.shown)
		if ply ~= LocalPlayer() and t.rank then
			text = Garble(t, text, cv_muffle:GetBool() and occ or 0, pos:Distance(eye))
		end
		surface.SetFont(lv.font)
		local w, h = surface.GetTextSize(text)
		local c = lv.color
		draw.RoundedBox(6, x - w / 2 - 8, y - h - 6, w + 16, h + 8, Color(0, 0, 0, alpha * 0.6))
		draw.SimpleText(text, lv.font, x, y - h / 2 - 2, Color(c.r, c.g, c.b, alpha * (mood.trailing and 0.8 or 1)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end)

hook.Add("PopulateToolMenu", "zc_chatvoice", function()
	spawnmenu.AddToolMenuOption("Utilities", "Chat Voice", "zc_chatvoice", "Chat Voice", "", "", function(panel)
		panel:ClearControls()
		panel:Help("Your chat types out above your head with a blip per letter. Everyone picks their own voice.")
		local combo = panel:ComboBox("Voice", "zccv_voice")
		for _, n in ipairs(VoiceNames()) do combo:AddChoice(n) end
		panel:NumSlider("Pitch", "zccv_pitch", 50, 200, 0)
		panel:NumSlider("Pitch wobble", "zccv_variance", 0, 40, 0)
		panel:NumSlider("Speed (letters/sec)", "zccv_speed", 4, 60, 0)
		panel:TextEntry("Custom sounds", "zccv_sounds")
		panel:ControlHelp("Optional. Sound paths separated by commas, e.g. buttons/blip1.wav, buttons/button17.wav (from a sound browser). Overrides the voice above.")
		local test = panel:Button("Preview")
		test.DoClick = function()
			local cv = function(n) return GetConVar(n):GetInt() end
			Start(LocalPlayer(), "Hello! This is how I sound.", GetConVar("zccv_voice"):GetString(), cv("zccv_pitch"), cv("zccv_variance"), cv("zccv_speed"), GetConVar("zccv_sounds"):GetString())
		end
		panel:Help("What you see and hear")
		panel:NumSlider("Volume", "zccv_volume", 0, 1, 2)
		panel:CheckBox("Hear my voice", "zccv_hear_self")
		panel:CheckBox("Hear other people's voices", "zccv_hear")
		panel:CheckBox("Show my bubble (third person)", "zccv_bubble_self")
		panel:CheckBox("Show other people's bubbles", "zccv_bubble")
		panel:Help("Own voices: put short sounds in garrysmod/sound/zc_chatvoice/<name>/ and reopen this menu.")

		if LocalPlayer():IsSuperAdmin() then
			panel:Help("Server (superadmins)")
			local function serverBox(text, name, help)
				local cb = panel:CheckBox(text)
				cb:SetValue(GetConVar(name):GetBool())
				cb.OnChange = function(_, v)
					if cb.syncing then return end
					net.Start("zc_chatvoice_server")
					net.WriteString(name)
					net.WriteBool(v)
					net.SendToServer()
				end
				cb.Think = function()
					local v = GetConVar(name):GetBool()
					if cb:GetChecked() ~= v then cb.syncing = true cb:SetValue(v) cb.syncing = nil end
				end
				panel:ControlHelp(help)
			end
			serverBox("Voice modifiers", "zccv_modifiers", "! shout, !! yell, !!! scream (caps count too), ? rising pitch, ... trailing off.")
			serverBox("Voice muffling", "zccv_muffle", "Walls muffle voices and garble the text. Switch off if you run a muffling addon (it would muffle the sound twice).")
		end
	end)
end)
