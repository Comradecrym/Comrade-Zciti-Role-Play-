AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

function SWEP:DoBite(owner)
    local victim = ZCityBite_Resolve(owner:GetEyeTrace().Entity)
    if victim then ZCityBite_Apply(owner, victim) end
end
