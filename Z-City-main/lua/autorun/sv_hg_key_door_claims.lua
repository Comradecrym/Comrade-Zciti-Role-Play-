if CLIENT then return end

local DOOR_OWNER_STEAMID = "HGDoorKeyOwnerSteamID64"
local DOOR_OWNER_NICK = "HGDoorKeyOwnerNick"

hgDoorKeyClaimedDoors = hgDoorKeyClaimedDoors or {}

local function getSteamID64(ply)
	if not IsValid(ply) then return "" end
	return ply:SteamID64() or ""
end

function hgDoorKeyGetDoorOwnerID(ent)
	if not IsValid(ent) then return "" end
	return ent:GetNWString(DOOR_OWNER_STEAMID, "")
end

function hgDoorKeyResetDoorOwner(ent)
	if not IsValid(ent) then return end

	local ownerID = hgDoorKeyGetDoorOwnerID(ent)
	if ownerID ~= "" and hgDoorKeyClaimedDoors[ownerID] then
		hgDoorKeyClaimedDoors[ownerID][ent] = nil
		if not next(hgDoorKeyClaimedDoors[ownerID]) then
			hgDoorKeyClaimedDoors[ownerID] = nil
		end
	end

	ent:SetNWString(DOOR_OWNER_STEAMID, "")
	ent:SetNWString(DOOR_OWNER_NICK, "")
end

function hgDoorKeySetDoorOwner(ent, ply)
	if not IsValid(ent) or not IsValid(ply) then return end

	local ownerID = getSteamID64(ply)
	if ownerID == "" then return end

	local previousOwnerID = hgDoorKeyGetDoorOwnerID(ent)
	if previousOwnerID ~= "" and previousOwnerID ~= ownerID then
		hgDoorKeyResetDoorOwner(ent)
	end

	hgDoorKeyClaimedDoors[ownerID] = hgDoorKeyClaimedDoors[ownerID] or {}
	hgDoorKeyClaimedDoors[ownerID][ent] = true

	ent:SetNWString(DOOR_OWNER_STEAMID, ownerID)
	ent:SetNWString(DOOR_OWNER_NICK, ply:Nick() or "")
end

function hgDoorKeyResetPlayerDoors(plyOrSteamID64)
	local ownerID = isstring(plyOrSteamID64) and plyOrSteamID64 or getSteamID64(plyOrSteamID64)
	if ownerID == "" then return end

	local claimedDoors = hgDoorKeyClaimedDoors[ownerID]
	if not claimedDoors then return end

	for ent in pairs(claimedDoors) do
		if IsValid(ent) and hgDoorKeyGetDoorOwnerID(ent) == ownerID then
			ent:SetNWString(DOOR_OWNER_STEAMID, "")
			ent:SetNWString(DOOR_OWNER_NICK, "")
		end
	end

	hgDoorKeyClaimedDoors[ownerID] = nil
end

hook.Add("PlayerDeath", "HGDoorKeyResetClaimedDoorsOnDeath", function(victim)
	hgDoorKeyResetPlayerDoors(victim)
end)

hook.Add("PlayerSilentDeath", "HGDoorKeyResetClaimedDoorsOnSilentDeath", function(victim)
	hgDoorKeyResetPlayerDoors(victim)
end)

hook.Add("PlayerDisconnected", "HGDoorKeyResetClaimedDoorsOnDisconnect", function(ply)
	hgDoorKeyResetPlayerDoors(ply)
end)
