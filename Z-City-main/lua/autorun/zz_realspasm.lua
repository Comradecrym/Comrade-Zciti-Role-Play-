--[[
    RealSpasm — физиологичная имитация спазмов и судорог для Z-City.

    Загружается из lua/autorun. В этом каталоге файлы исполняются по алфавиту,
    "loader.lua" < "zz_realspasm.lua", значит к моменту старта Z-City уже
    полностью загружен: hg, hg.realPhysNum, хук Org Think на месте.

    Свои файлы сюда не кладём, они лежат в lua/realspasm/ и подключаются отсюда.
]]

hg = hg or {}

if SERVER then
    AddCSLuaFile("realspasm/sh_defs.lua")
    AddCSLuaFile("realspasm/cl_hud.lua")
end

include("realspasm/sh_defs.lua")

if SERVER then
    include("realspasm/sv_physiology.lua")
    include("realspasm/sv_states.lua")
    include("realspasm/sv_motor.lua")
    include("realspasm/sv_drugs.lua")
    include("realspasm/sv_calibrate.lua")
    include("realspasm/sv_events.lua")
else
    include("realspasm/cl_hud.lua")
end
