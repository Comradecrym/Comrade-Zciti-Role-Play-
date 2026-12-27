if SERVER then
	AddCSLuaFile()
end
function hgIsDoor(ent)
	if not IsValid(ent) then return false end

	local class = ent:GetClass()
	return class == "prop_door"
		or class == "prop_door_rotating"
		or class == "func_door"
		or class == "func_door_rotating"
end

function DoorIsOpen2(door)
	if not IsValid(door) then return false end

	local doorClass = door:GetClass()

	if doorClass == "func_door" or doorClass == "func_door_rotating" then
		return door:GetInternalVariable("m_toggle_state") == 0
	elseif doorClass == "prop_door_rotating" then
		return door:GetInternalVariable("m_eDoorState") ~= 0
	else
		return false
	end
end
