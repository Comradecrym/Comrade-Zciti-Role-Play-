if SERVER then
	AddCSLuaFile()
	resource.AddFile("sound/hg_door/lockdoor.mp3")
	resource.AddFile("sound/hg_door/opendoor.mp3")
end

SWEP.Base = "weapon_tpik_base"
SWEP.PrintName = "Ключи"
SWEP.Instructions = "Default keychain with door keys and car keys \nPress R to change mode of your keys."
SWEP.Category = "Прочее ZCity"
SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.HoldType = "slam"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/sterling/w_enhanced_keys.mdl"
SWEP.WorldModelReal = "models/sterling/c_enhanced_keys.mdl"
SWEP.WorldModelExchange = false

if CLIENT then
	SWEP.WepSelectIcon = Material("icons/keys.png")
	SWEP.IconOverride = "icons/keys.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.Weight = 0
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.Slot = 5
SWEP.SlotPos = 2
SWEP.WorkWithFake = true

SWEP.setlh = false
SWEP.setrh = true
SWEP.HoldPos = Vector(5, -0.3, -3)
SWEP.HoldAng = Angle(0, 0, 0)

SWEP.DoorTraceLen = 90
SWEP.VehicleTraceLen = 900
SWEP.HoldTime = 2.2
SWEP.ModeSwitchTime = 1.5
SWEP.ActionSoundTime = 1.3
SWEP.SoundLock = Sound("doors/door_latch1.wav")
SWEP.SoundUnlock = Sound("doors/door_latch3.wav")

SWEP.AnimList = {
	["deploy"] = {"trans_key_01", 1.5, false},
	["door_idle"] = {"housekey_idle", 5, true},
	["vehicle_idle"] = {"carkey_idle", 5, true},
	["door_lock_action"] = {"housekey_oc", 2.2, false},
	["door_unlock_action"] = {"housekey_oc", 2.2, false},
	["vehicle_lock_action"] = {"carkey_button_02", 2.2, false},
	["vehicle_unlock_action"] = {"carkey_button_03", 2.2, false},
	["switch_to_door"] = {"trans_key_01", 1.5, false},
	["switch_to_vehicle"] = {"trans_key_02", 1.5, false}
}

local VEHICLE_OWNER_STEAMID = "HGDoorKeyVehicleOwnerSteamID64"
local VEHICLE_OWNER_NICK = "HGDoorKeyVehicleOwnerNick"
local VEHICLE_LOCKED = "HGDoorKeyVehicleLocked"
local EXCLUDED_TRANSPORT_CLASSES = {
	["chair_office1"] = true,
	["chair_office2"] = true,
	["chair_plastic"] = true,
	["chair_wood"] = true,
	["seat_airboat"] = true,
	["seat_jalopy"] = true,
	["seat_jeep"] = true,
	["phx_seat3"] = true,
	["phx_seat2"] = true,
	["phx_seat"] = true,
}

local function IsDoorEntity(ent)
	if not IsValid(ent) then return false end

	local class = string.lower(ent:GetClass() or "")
	if class == "prop_door_rotating" or class == "func_door" or class == "func_door_rotating" then
		return true
	end

	if ent.IsDoor and isfunction(ent.IsDoor) then
		local ok, res = pcall(function()
			return ent:IsDoor()
		end)
		if ok and res then return true end
	end

	return false
end

local function ResolveVehicleEntity(ent)
	if not IsValid(ent) then return nil end

	local class = string.lower(ent:GetClass() or "")
	if EXCLUDED_TRANSPORT_CLASSES[class] then
		return nil
	end

	if ent:IsVehicle() and IsValid(ent:GetParent()) then
		ent = ent:GetParent()
		class = string.lower(ent:GetClass() or "")
		if EXCLUDED_TRANSPORT_CLASSES[class] then
			return nil
		end
	end

	if ent.IsGlideVehicle or ent.IsSimfphyscar or ent:IsVehicle() then
		return ent
	end

	local parent = ent:GetParent()
	if IsValid(parent) and EXCLUDED_TRANSPORT_CLASSES[string.lower(parent:GetClass() or "")] then
		return nil
	end

	if IsValid(parent) and (parent.IsGlideVehicle or parent.IsSimfphyscar or parent:IsVehicle()) then
		return parent
	end

	if ent.GetVehicle and isfunction(ent.GetVehicle) then
		local veh = ent:GetVehicle()
		if IsValid(veh) then
			return ResolveVehicleEntity(veh)
		end
	end

	return nil
end

local function IsTransportEntity(ent)
	return IsValid(ResolveVehicleEntity(ent))
end

local function IsLocked(ent)
	if not IsValid(ent) then return false end

	if ent.GetInternalVariable then
		local v = ent:GetInternalVariable("m_bLocked")
		if v ~= nil then
			return v == true or v == 1
		end
	end

	if ent.IsLocked and isfunction(ent.IsLocked) then
		local ok, res = pcall(function()
			return ent:IsLocked()
		end)
		if ok then return res == true end
	end

	return false
end

local function GetDoorOwnerID(ent)
	if hgDoorKeyGetDoorOwnerID then
		return hgDoorKeyGetDoorOwnerID(ent)
	end

	if not IsValid(ent) then return "" end
	return ent:GetNWString("HGDoorKeyOwnerSteamID64", "")
end

local function GetEntityOwnerID(ent)
	if not IsValid(ent) then return "" end

	if IsDoorEntity(ent) then
		return ent:GetNWString("HGDoorKeyOwnerSteamID64", "")
	end

	local veh = ResolveVehicleEntity(ent)
	if IsValid(veh) then
		return veh:GetNWString(VEHICLE_OWNER_STEAMID, "")
	end

	return ""
end

local function SetDoorOwner(ent, ply)
	if hgDoorKeySetDoorOwner then
		hgDoorKeySetDoorOwner(ent, ply)
		return
	end

	if not IsValid(ent) or not IsValid(ply) then return end
	ent:SetNWString("HGDoorKeyOwnerSteamID64", ply:SteamID64() or "")
	ent:SetNWString("HGDoorKeyOwnerNick", ply:Nick() or "")
end

local function SetVehicleOwner(ent, ply)
	local veh = ResolveVehicleEntity(ent)
	if not IsValid(veh) or not IsValid(ply) then return end

	veh:SetNWString(VEHICLE_OWNER_STEAMID, ply:SteamID64() or "")
	veh:SetNWString(VEHICLE_OWNER_NICK, ply:Nick() or "")
end

local function IsEntityOwnedBySomeoneElse(ent, ply)
	if not IsValid(ent) or not IsValid(ply) then return false end

	local ownerID = GetEntityOwnerID(ent)
	if ownerID == "" then return false end

	return ownerID ~= (ply:SteamID64() or "")
end

local door_blocked_phrases = {
	"whoops wrong door i guess..",
	"someone already closed it..",
	"nah my keys doesnt fit in the lock..",
	"this door is not mine..",
}

local function SpeakDoorSubtitle(owner, self, phraseKey)
	if not IsValid(owner) then return end

	local now = CurTime()
	self._NextDoorSubtitle = self._NextDoorSubtitle or 0
	if self._NextDoorSubtitle > now then return end
	self._NextDoorSubtitle = now + 3

	local list = phraseKey == "blocked" and door_blocked_phrases or nil
	if not list or #list == 0 then return end

	self._DoorSubtitleIndex = (self._DoorSubtitleIndex or 0) % #list + 1
	local msg = list[self._DoorSubtitleIndex]

	if owner.Notify then
		owner:Notify(msg, 30, "door_subtitle", 0)
	end
end

local function PlayDoorSound(ent, ply, soundPath)
	if not SERVER then return end
	if IsValid(ent) then
		ent:EmitSound(soundPath, 75, 100, 1, CHAN_AUTO)
	end
	if IsValid(ply) then
		ply:EmitSound(soundPath, 75, 100, 1, CHAN_AUTO)
	end
end

local function PlayVehicleSound(ent, ply, lockedAfter)
	if not SERVER then return end

	local soundPath

	if lockedAfter then
		soundPath = file.Exists("sound/keys2.mp3", "GAME") and "keys2.mp3" or "bricksenhancedsweps/car_lock.wav"
	else
		soundPath = file.Exists("sound/keys.mp3", "GAME") and "keys.mp3" or "doors/latchunlocked1.wav"
	end

	if IsValid(ent) then
		ent:EmitSound(soundPath, 60, 100, 1, CHAN_AUTO)
	end

	if IsValid(ply) then
		ply:EmitSound(soundPath, 60, 100, 1, CHAN_AUTO)
	end
end

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "TransportMode")
end

function SWEP:GetIdleAnimName()
	return self:GetTransportMode() and "vehicle_idle" or "door_idle"
end

function SWEP:SetMode(isTransport)
	self:SetTransportMode(isTransport)
end

function SWEP:GetEyeTrace(dist)
	return hg.eyeTrace(self:GetOwner(), dist)
end

function SWEP:GetTargetEntity()
	local owner = self:GetOwner()
	if not IsValid(owner) then return nil end

	local traceDist = self:GetTransportMode() and self.VehicleTraceLen or self.DoorTraceLen
	local tr = self:GetEyeTrace(traceDist)
	if not tr or not IsValid(tr.Entity) then return nil end

	local ent = tr.Entity
	local resolvedVehicle = ResolveVehicleEntity(ent)

	if self:GetTransportMode() then
		if not IsValid(resolvedVehicle) then return nil end
		if owner:GetPos():Distance(resolvedVehicle:GetPos()) > self.VehicleTraceLen then return nil end
		return resolvedVehicle
	end

	if owner:GetPos():Distance(ent:GetPos()) > self.DoorTraceLen then return nil end
	if not IsDoorEntity(ent) then return nil end

	return ent
end

function SWEP:QueueIdle(delay)
	timer.Simple(delay or 0, function()
		if not IsValid(self) then return end
		if not IsValid(self:GetOwner()) then return end
		if self:GetOwner():GetActiveWeapon() ~= self then return end
		self:PlayAnim(self:GetIdleAnimName(), 5, true)
	end)
end

function SWEP:SwitchMode()
	if not SERVER then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	if self._DoorBusy and self._DoorBusy > CurTime() then return end

	local nextMode = not self:GetTransportMode()
	local anim = nextMode and "switch_to_vehicle" or "switch_to_door"

	self:SetMode(nextMode)
	self._DoorBusy = CurTime() + self.ModeSwitchTime
	self:SetNextPrimaryFire(CurTime() + self.ModeSwitchTime)
	self:SetNextSecondaryFire(CurTime() + self.ModeSwitchTime)

	self:PlayAnim(anim, self.ModeSwitchTime, false)
	self:QueueIdle(self.ModeSwitchTime)
end

function SWEP:Deploy()
	self:SetHold(self.HoldType)

	self:SetMode(false)
	self._DoorBusy = nil
	self._PendingDoor = nil
	self._PendingAction = nil
	self:QueueIdle(0)

	return true
end

function SWEP:Initialize()
	if SERVER then
		util.PrecacheSound(self.SoundLock)
		util.PrecacheSound(self.SoundUnlock)
	end

	if self.BaseClass.Initialize then
		self.BaseClass.Initialize(self)
	end

	if SERVER then
		self:SetMode(false)
	end
end

function SWEP:Think()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	if self.BaseClass.Think then
		self.BaseClass.Think(self)
	end

	self:SetHold(owner:GetNetVar("handcuffed") and "normal" or self.HoldType)
end

if CLIENT then
	function SWEP:DrawHUD()
		if GetViewEntity() ~= LocalPlayer() then return end
		if LocalPlayer():InVehicle() then return end

		local tr = self:GetEyeTrace()
		if not tr or not tr.HitPos then return end

		local toScreen = tr.HitPos:ToScreen()
		surface.SetDrawColor(255, 255, 255, 155)
		surface.DrawRect(toScreen.x - 2.5, toScreen.y - 2.5, 5, 5)
	end
end

function SWEP:ToggleDoor(ent)
	if not SERVER then return end
	if not IsValid(ent) then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	if IsEntityOwnedBySomeoneElse(ent, owner) then
		SpeakDoorSubtitle(owner, self, "blocked")
		return
	end

	local shouldUnlock = IsLocked(ent)
	local soundPath = shouldUnlock and self.SoundUnlock or self.SoundLock

	if shouldUnlock then
		ent:Fire("Unlock", "", 0)
	else
		ent:Fire("Lock", "", 0)
		if GetDoorOwnerID(ent) == "" and IsValid(owner) then
			SetDoorOwner(ent, owner)
		end
	end

	if IsValid(owner) then
		PlayDoorSound(ent, owner, soundPath)
	end
end

function SWEP:IsVehicleLocked(ent)
	local veh = ResolveVehicleEntity(ent)
	if not IsValid(veh) then return false end

	local keySystemLocked = veh:GetNWBool(VEHICLE_LOCKED, false)
	
	if veh.IsGlideVehicle and veh.GetIsLocked then
		local glideLocked = veh:GetIsLocked()
		return keySystemLocked or glideLocked
	end

	return keySystemLocked
end

function SWEP:ToggleTransport(ent)
	if not SERVER then return end

	local veh = ResolveVehicleEntity(ent)
	if not IsValid(veh) then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	if IsEntityOwnedBySomeoneElse(veh, owner) then
		SpeakDoorSubtitle(owner, self, "blocked")
		return
	end

	local locked = self:IsVehicleLocked(veh)
	local lockedAfter = not locked

	-- Always update both systems to keep them synchronized
	veh:SetNWBool(VEHICLE_LOCKED, lockedAfter)

	if veh.IsGlideVehicle and veh.SetLocked then
		veh:SetLocked(lockedAfter)
	end

	if IsValid(owner) then
		PlayVehicleSound(veh, owner, lockedAfter)
	end

	if lockedAfter and IsValid(owner) then
		SetVehicleOwner(veh, owner)
	end
end

function SWEP:PerformPendingDoorAction()
	local ent = self._PendingDoor
	self._PendingDoor = nil
	self._PendingAction = nil

	if IsValid(ent) then
		if IsDoorEntity(ent) then
			self:ToggleDoor(ent)
		elseif IsTransportEntity(ent) then
			self:ToggleTransport(ent)
		end
	end
end

function SWEP:PrimaryAttack()
	if not SERVER then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	if self._DoorBusy and self._DoorBusy > CurTime() then return end

	local ent = self:GetTargetEntity()
	self:SetNextPrimaryFire(CurTime() + 0.15)

	if not IsValid(ent) then return end

	if IsEntityOwnedBySomeoneElse(ent, owner) then
		SpeakDoorSubtitle(owner, self, "blocked")
		return
	end

	local locked = IsDoorEntity(ent) and IsLocked(ent) or self:IsVehicleLocked(ent)
	local anim

	if IsDoorEntity(ent) then
		anim = locked and "door_unlock_action" or "door_lock_action"
	else
		anim = locked and "vehicle_unlock_action" or "vehicle_lock_action"
	end

	self._PendingDoor = ent
	self._PendingAction = anim
	self._DoorBusy = CurTime() + self.HoldTime

	self:PlayAnim(anim, self.HoldTime, false)

	timer.Simple(self.ActionSoundTime, function()
		if not IsValid(self) then return end
		if self._PendingDoor ~= ent then return end
		self:PerformPendingDoorAction()
	end)

	timer.Simple(self.HoldTime, function()
		if not IsValid(self) then return end
		if not IsValid(self:GetOwner()) then return end
		if self:GetOwner():GetActiveWeapon() ~= self then return end
		if self._PendingDoor then return end
		self._DoorBusy = nil
		self:QueueIdle(0)
	end)
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
	if not SERVER then return end
	self:SwitchMode()
end

if SERVER then
	hook.Add("CanPlayerEnterVehicle", "HGDoorKeyVehicleLock", function(ply, seat)
		if not IsValid(ply) or not IsValid(seat) then return end

		local veh = ResolveVehicleEntity(seat)
		if not IsValid(veh) then return end

		local keySystemLocked = veh:GetNWBool(VEHICLE_LOCKED, false)
		local glideLocked = false
		
		if veh.IsGlideVehicle and veh.GetIsLocked then
			glideLocked = veh:GetIsLocked()
		end

		if not keySystemLocked and not glideLocked then return end

		ply:EmitSound("doors/latchlocked2.wav", 50, 100, 1.0, 6, 0, 0)
		return false
	end)

	hook.Add("Glide_CanEnterLockedVehicle", "HGDoorKeyGlideLock", function(ply, veh)
		if not IsValid(ply) or not IsValid(veh) then return end
		if not veh:GetNWBool(VEHICLE_LOCKED, false) and not veh:GetIsLocked() then return end

		return false
	end)
end
