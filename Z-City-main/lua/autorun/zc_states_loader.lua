-- Z-City: состояния сознания. Единственная точка входа модуля.
-- Файлы лежат в lua/zcity_state/, а не в lua/autorun/zcity_state/: подпапки
-- autorun движок не гарантирует к загрузке, а здесь порядок include задан явно.

if ZC_STATES_LOADER then return end
ZC_STATES_LOADER = true

local SHARED = {
	"zcity_state/sh_zc_state.lua",
}

local CLIENT_ONLY = {
	"zcity_state/cl_zc_state.lua",
	"zcity_state/cl_zc_state_hud.lua",
}

local SERVER_ONLY = {
	"zcity_state/sv_zc_state.lua",
}

local function safeInclude(path)
	if not file.Exists(path, "LUA") then
		MsgC(Color(230, 80, 70), "[ZC-STATES] ", Color(220, 220, 220), "нет файла " .. path .. "\n")
		return
	end
	include(path)
end

for _, f in ipairs(SHARED) do
	if SERVER then AddCSLuaFile(f) end
	safeInclude(f)
end

if SERVER then
	for _, f in ipairs(CLIENT_ONLY) do AddCSLuaFile(f) end
	for _, f in ipairs(SERVER_ONLY) do safeInclude(f) end
else
	for _, f in ipairs(CLIENT_ONLY) do safeInclude(f) end
end

MsgC(Color(90, 200, 190), "[ZC-STATES] ", Color(220, 220, 220),
	"загружен v2.1 (" .. (SERVER and "server" or "client") .. ")\n")
