AddCSLuaFile()

local VEHICLE_LOCKED = "HGDoorKeyVehicleLocked"
local LOCKPICK_CLASS = "weapon_lockpick"
local VEHICLE_ALARM_SOUND = "alarm.mp3"
local VEHICLE_ALARM_FAIL_CHANCE = 0.35
local VEHICLE_ALARM_DURATION = 45

if SERVER and file.Exists("sound/" .. VEHICLE_ALARM_SOUND, "GAME") then
	resource.AddFile("sound/" .. VEHICLE_ALARM_SOUND)
end

SWEP.Base = "weapon_tpik_base"
SWEP.PrintName = "Отмычка"
SWEP.Author = ""
SWEP.Instructions = "простая отмычка для вора.."
SWEP.Category = "Прочее ZCity"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.Slot = 5
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.HoldType = "camera"
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/custom/w_lockpick.mdl"
SWEP.WorldModelReal = "models/weapons/custom/v_lockpick.mdl"
SWEP.WorldModelExchange = false
if CLIENT then
	SWEP.WepSelectIcon = Material("icons/lockpick.png")
	SWEP.IconOverride = "icons/lockpick.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.UseHands = false
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.WorkWithFake = true
SWEP.setlh = true
SWEP.setrh = true
SWEP.HoldPos = Vector(1, -0.5, -2)
SWEP.HoldAng = Angle(0, 0, 0)
SWEP.DrawAnimTime = 1.0
SWEP.ActionAnimTime = 1.1
SWEP.SuccessAnimTime = 1.0

SWEP.AnimList = {
	["pick_start"] = {"draw", 1.0, false},
	["pick"] = {"repeat", 1.1, true},
	["success"] = {"idle", 1.0, false}
}

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

local function IsDoorEntity(ent)
	if not IsValid(ent) then return false end

	local class = string.lower(ent:GetClass() or "")
	if class == "prop_door" or class == "prop_door_rotating" or class == "func_door" or class == "func_door_rotating" then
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

	if ent:IsVehicle() and IsValid(ent:GetParent()) then
		ent = ent:GetParent()
	end

	if ent.IsGlideVehicle or ent.IsSimfphyscar or ent:IsVehicle() then
		return ent
	end

	local parent = ent:GetParent()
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

local function IsDoorLocked(ent)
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

local function UnlockAndOpenDoor(ent, activator)
	if not IsValid(ent) then return end

	ent:Fire("Unlock", "", 0, activator, activator)
	ent:Fire("Open", "", 0, activator, activator)
	ent:Fire("Use", "", 0, activator, activator)
end

local function IsVehicleLocked(ent)
	local veh = ResolveVehicleEntity(ent)
	if not IsValid(veh) then return false end

	if veh:GetNWBool(VEHICLE_LOCKED, false) then
		return true
	end

	if veh:GetNWBool("CarKeys_Locked", false) then
		return true
	end

	if veh.IsGlideVehicle and veh.GetIsLocked then
		return veh:GetIsLocked()
	end

	return false
end

function SWEP:Initialize()
	self.InMiniGame = false
	if self.BaseClass.Initialize then
		self.BaseClass.Initialize(self)
	end
end

function SWEP:Deploy()
	self:SetHold(self.HoldType)
	self:PlayAnim("success", self.SuccessAnimTime, false)
	return true
end

function SWEP:OwnerChanged()
	if IsValid(self:GetOwner()) and self:GetOwner():IsPlayer() then
		self:SetHold(self.HoldType)
		timer.Simple(0, function()
			if IsValid(self) then
				self.picked = true
				if IsValid(self:GetOwner()) and self:GetOwner():GetActiveWeapon() == self then
					self:PlayAnim("success", self.SuccessAnimTime, false)
				end
			end
		end)
	else
		timer.Simple(0, function()
			if IsValid(self) then
				self.picked = nil
			end
		end)
	end
end

function SWEP:Holster()
	self.InMiniGame = false
	return true
end

function SWEP:IsVehicleTarget(ent)
	return IsValid(ResolveVehicleEntity(ent))
end

function SWEP:GetLockpickTarget()
	local owner = self:GetOwner()
	if not IsValid(owner) then return nil, nil end

	local ent = owner:GetEyeTrace().Entity
	local veh = ResolveVehicleEntity(ent)
	if IsValid(veh) then
		return "vehicle", veh
	end

	if IsDoorEntity(ent) then
		return "door", ent
	end

	return nil, nil
end

if SERVER then
	local function stopVehicleAlarm(veh)
		if not IsValid(veh) then return end

		local timerName = veh.HGLockpickAlarmTimer
		if timerName then
			timer.Remove(timerName)
			veh.HGLockpickAlarmTimer = nil
		end

		veh:StopSound(VEHICLE_ALARM_SOUND)
	end

	local function startVehicleAlarm(veh)
		if not IsValid(veh) then return end

		stopVehicleAlarm(veh)

		local timerName = "HGLockpickAlarmStop" .. veh:EntIndex()
		veh.HGLockpickAlarmTimer = timerName
		veh:CallOnRemove("HGLockpickStopAlarm", function(ent)
			if not IsValid(ent) then return end
			stopVehicleAlarm(ent)
		end)
		veh:EmitSound(VEHICLE_ALARM_SOUND, 75, 100, 1, CHAN_AUTO)

		timer.Create(timerName, VEHICLE_ALARM_DURATION, 1, function()
			if not IsValid(veh) then return end
			stopVehicleAlarm(veh)
		end)
	end

	util.AddNetworkString("hg_lockpick_open")
	util.AddNetworkString("hg_lockpick_success")
	util.AddNetworkString("hg_lockpick_end")
	util.AddNetworkString("hg_lockpick_failed")

	net.Receive("hg_lockpick_end", function(_, ply)
		local wep = ply:GetActiveWeapon()
		if IsValid(wep) and wep:GetClass() == LOCKPICK_CLASS then
			wep.InMiniGame = false
		end
	end)

	net.Receive("hg_lockpick_success", function(_, ply)
		local entType = net.ReadString()
		local ent = net.ReadEntity()
		local wep = ply:GetActiveWeapon()
		if not IsValid(wep) or wep:GetClass() ~= LOCKPICK_CLASS then return end

		wep.InMiniGame = false
		wep:PlayAnim("success", wep.SuccessAnimTime, false)

		if entType == "vehicle" then
			local veh = ResolveVehicleEntity(ent)
			if not IsValid(veh) then return end

			veh:SetNWBool(VEHICLE_LOCKED, false)
			veh:SetNWBool("CarKeys_Locked", false)

			if veh.IsGlideVehicle and veh.SetLocked then
				veh:SetLocked(false)
			end

			local soundPath = file.Exists("sound/keys.mp3", "GAME") and "keys.mp3" or "doors/latchunlocked1.wav"
			veh:EmitSound(soundPath, 60, 100, 1, CHAN_AUTO)
			return
		end

		if entType == "door" then
			if not IsValid(ent) or not IsDoorEntity(ent) then return end

			UnlockAndOpenDoor(ent, ply)

			local soundPath = file.Exists("sound/keys.mp3", "GAME") and "keys.mp3" or "doors/latchunlocked1.wav"
			ent:EmitSound(soundPath, 60, 100, 1, CHAN_AUTO)
		end

	end)

	net.Receive("hg_lockpick_failed", function(_, ply)
		local entType = net.ReadString()
		local ent = net.ReadEntity()
		local wep = ply:GetActiveWeapon()
		if not IsValid(wep) or wep:GetClass() ~= LOCKPICK_CLASS then return end
		if entType ~= "vehicle" then return end
		if math.Rand(0, 1) > VEHICLE_ALARM_FAIL_CHANCE then return end

		local veh = ResolveVehicleEntity(ent)
		if not IsValid(veh) then return end

		startVehicleAlarm(veh)
	end)
end

if CLIENT then
	CreateClientConVar("octolib_blur", "1", true, false)

	surface.CreateFont("hg_lockpick_title", {
		font = "Trebuchet MS",
		size = 30,
		weight = 800,
		antialias = true
	})

	surface.CreateFont("hg_lockpick_text", {
		font = "Trebuchet MS",
		size = 20,
		weight = 500,
		antialias = true
	})

	local function lockpick_push_sound()
		surface.PlaySound("weapons/357/357_reload" .. math.random(1, 4) .. ".wav")
	end

	local function lockpick_failed_sound()
		surface.PlaySound("weapons/crowbar/crowbar_impact" .. math.random(1, 2) .. ".wav")
	end

	local function lockpick_reach_sound()
		surface.PlaySound("doors/door_latch3.wav")
	end

	local function lockpick_correct_sound()
		surface.PlaySound("buttons/button3.wav")
	end

	local function CloseMinigame(failed, entType, ent)
		HGSuppressEntityHints = nil

		local ply = LocalPlayer()
		if IsValid(ply) then
			local active = ply:GetActiveWeapon()
			if IsValid(active) and active:GetClass() == LOCKPICK_CLASS then
				active.InMiniGame = false
				active:PlayAnim("success", active.SuccessAnimTime, false)
			end
		end

		timer.Simple(0.1, function()
			hook.Remove("HUDPaint", "hg-lockpick")
			hook.Remove("Think", "hg-lockpick")
			hook.Remove("RenderScreenspaceEffects", "hg-lockpick")
			hook.Remove("InputMouseApply", "hg-lockpick")
			hook.Remove("CreateMove", "hg-lockpick")
			timer.Remove("hg-lockpick")
			if IsValid(ply) then
				local active = ply:GetActiveWeapon()
				if IsValid(active) and active:GetClass() == LOCKPICK_CLASS then
					active.InMiniGame = false
				end
			end

			net.Start("hg_lockpick_end")
			net.SendToServer()

			if failed and entType == "vehicle" and IsValid(ent) then
				net.Start("hg_lockpick_failed")
				net.WriteString(entType)
				net.WriteEntity(ent)
				net.SendToServer()
			end
		end)
	end

	local function OpenMinigame(entType, ent)
		HGSuppressEntityHints = true

		local opened = true
		local pinsCount = 5
		local pins = {}
		local pin = {}
		local pinTime = 0.5
		local pinOrder = {}
		local currentPinIndex = 1
		local a = 0
		local n = RealTime()
		local d = true
		local blurMaterial = Material("pp/blurscreen")
		local hookMat = Material("hooklockpick.png", "smooth")
		local pinMat = Material("pin.png", "smooth")
		local springMat = Material("spring.png", "smooth")
		local lockMat = Material("lock.png", "smooth")
		local wrenchMat = Material("wrench.png", "smooth")

		local function GetScaledValues()
			local scrw, scrh = ScrW(), ScrH()
			local scale = scrh / 720

			return {
				scale = scale,
				pinWidth = math.max(math.ceil(25 * scale), 20),
				pinSpace = math.max(math.ceil(40 * scale), 35),
				pinHeight = math.ceil(150 * scale),
				pinDrawHeight = math.ceil(50 * scale),
				lockHeight = math.ceil(220 * scale),
				wrenchSize = math.ceil(50 * scale),
				instructionOffset = math.ceil(20 * scale),
				lineHeight = math.ceil(20 * scale),
				sensitivity = scale * 50
			}
		end

		for i = 1, pinsCount do
			pinOrder[i] = i
		end

		for i = #pinOrder, 2, -1 do
			local j = math.random(i)
			pinOrder[i], pinOrder[j] = pinOrder[j], pinOrder[i]
		end

		local values = GetScaledValues()
		local lockpickBorder = pinsCount * values.pinSpace / 2
		local rightLockpickBorder = -lockpickBorder

		for i = 1, pinsCount do
			local offset = rightLockpickBorder + (i - 1) * values.pinSpace + (values.pinSpace - values.pinWidth) / 2
			pin[i] = {
				xmin = offset,
				xmax = offset + values.pinWidth,
				time = pinTime,
				st = 0,
				locked = false,
				id = i
			}
		end

		local function PaintLockPick(x, y, scale)
			x, y = math.floor(x), math.floor(y)
			if hookMat then
				surface.SetMaterial(hookMat)
				surface.SetDrawColor(255, 255, 255, 255)
				surface.DrawTexturedRect(x, y, math.ceil(330.8 * scale), math.ceil(26 * scale))
			end
		end

		hook.Add("HUDPaint", "hg-lockpick", function()
			local scrw, scrh = ScrW(), ScrH()
			local c_x = scrw / 2
			local c_y = scrh / 2
			local drawValues = GetScaledValues()
			local totalWidth = pinsCount * drawValues.pinSpace
			local boxX = (scrw - totalWidth) / 2 - math.ceil(5 * drawValues.scale)
			local boxY = scrh / 2 - math.ceil(110 * drawValues.scale)
			local boxW = totalWidth + math.ceil(10 * drawValues.scale)
			local accent = entType == "vehicle" and Color(217, 170, 74) or Color(98, 155, 218)
			local pinBack = Color(48, 50, 54, 235)
			local pinDone = Color(126, 201, 120, 255)

			surface.SetDrawColor(0, 0, 0, 55)
			surface.DrawRect(boxX - math.ceil(8 * drawValues.scale), boxY - math.ceil(8 * drawValues.scale), boxW + math.ceil(16 * drawValues.scale), drawValues.lockHeight + math.ceil(16 * drawValues.scale))
			surface.SetDrawColor(accent.r, accent.g, accent.b, 90)
			surface.DrawRect(boxX, boxY + drawValues.lockHeight + math.ceil(12 * drawValues.scale), boxW, math.ceil(2 * drawValues.scale))

			if lockMat then
				surface.SetMaterial(lockMat)
				surface.SetDrawColor(230, 230, 230, 245)
				surface.DrawTexturedRect(boxX, boxY, boxW, drawValues.lockHeight)
			end

			if wrenchMat then
				surface.SetMaterial(wrenchMat)
				surface.SetDrawColor(240, 240, 240, 245)
				surface.DrawTexturedRect(boxX + boxW - drawValues.wrenchSize + math.ceil(25 * drawValues.scale), boxY + math.ceil(195 * drawValues.scale), math.ceil(52 * drawValues.scale), math.ceil(168.8 * drawValues.scale))
			end

			for i = 1, pinsCount do
				local currentPin = pin[i]
				local pinStateColor = currentPin.locked and pinDone or pinBack
				draw.RoundedBox(3, c_x + currentPin.xmin + 1, c_y - math.ceil(100 * drawValues.scale), drawValues.pinWidth - 2, drawValues.pinHeight, pinStateColor)

				local topY = c_y - math.ceil(100 * drawValues.scale)
				local pinY = topY + (drawValues.pinHeight - drawValues.pinDrawHeight) - currentPin.st * (drawValues.pinHeight - drawValues.pinDrawHeight)
				local springHeight = pinY - topY

				if springMat then
					surface.SetMaterial(springMat)
					surface.SetDrawColor(255, 255, 255, 255)
					surface.DrawTexturedRect(c_x + currentPin.xmin + (drawValues.pinWidth / 4) - math.ceil(4 * drawValues.scale), topY, drawValues.pinWidth / 2 + math.ceil(12 * drawValues.scale), springHeight)
				end

				if pinMat then
					surface.SetMaterial(pinMat)
					surface.SetDrawColor(255, 255, 255, 255)
					surface.DrawTexturedRect(c_x + currentPin.xmin + 2, pinY, drawValues.pinWidth - 2, drawValues.pinDrawHeight)
				end
			end

			local pickY = c_y + math.ceil(60 * drawValues.scale)
			if RealTime() < n then
				pickY = pickY - (n - RealTime()) / 0.3 * math.ceil(16 * drawValues.scale)
			end

			PaintLockPick(c_x + a, pickY, drawValues.scale)

		end)

		local curtime
		hook.Add("Think", "hg-lockpick", function()
			for i = 1, pinsCount do
				local currentPin = pin[i]
				if currentPin.st > 0 and not currentPin.locked then
					local delta = CurTime() - (curtime or CurTime())
					currentPin.st = math.Approach(currentPin.st, 0, delta / currentPin.time)
				end
			end
			curtime = CurTime()
		end)

		timer.Create("hg-lockpick", 0.5, 0, function() end)

		hook.Add("InputMouseApply", "hg-lockpick", function(cmdinfo, mouseX, mouseY)
			local drawValues = GetScaledValues()
			local pushed = false

			if RealTime() > n and d then
				a = math.Clamp(a + mouseX * GetConVar("sensitivity"):GetFloat() / drawValues.sensitivity, rightLockpickBorder, lockpickBorder)
				if -mouseY / FrameTime() > 10000 then
					local targetPin

					for i = 1, pinsCount do
						local currentPin = pin[i]
						if a > currentPin.xmin and a < currentPin.xmax then
							targetPin = currentPin
							break
						end
					end

					if not targetPin then
						lockpick_failed_sound()
						CloseMinigame(true, entType, ent)
					else
						if targetPin.id == pinOrder[currentPinIndex] and not targetPin.locked then
							targetPin.st = 1
							targetPin.locked = true
							currentPinIndex = currentPinIndex + 1
							lockpick_correct_sound()

							if currentPinIndex > pinsCount then
								CloseMinigame(false, entType, ent)
								lockpick_reach_sound()

								net.Start("hg_lockpick_success")
								net.WriteString(entType)
								net.WriteEntity(ent)
								net.SendToServer()
							end
						elseif not targetPin.locked then
							targetPin.st = 1
							lockpick_push_sound()
						end
					end

					n = RealTime() + 0.3
					pushed = true
				end
			end

			cmdinfo:SetMouseX(0)
			cmdinfo:SetMouseY(0)
			return true
		end)

		local lastAttemptTime = RealTime()
		hook.Add("CreateMove", "hg-lockpick", function(cmd)
			if not cmd:KeyDown(IN_ATTACK) then
				d = true
			end

			if cmd:KeyDown(IN_ATTACK) and d and (RealTime() - lastAttemptTime) >= 1.0 then
				lastAttemptTime = RealTime()
				d = false
			end

			if cmd:KeyDown(IN_ATTACK2) then
				CloseMinigame(false, entType, ent)
			end

			cmd:RemoveKey(IN_ATTACK)
			cmd:RemoveKey(IN_ATTACK2)
			cmd:ClearMovement()
		end)

		hook.Add("RenderScreenspaceEffects", "hg-lockpick", function()
			local blurAmount = 0.89
			if blurAmount <= 0 then return end

			local tab = {
				["$pp_colour_addr"] = 0,
				["$pp_colour_addg"] = 0,
				["$pp_colour_addb"] = 0,
				["$pp_colour_mulr"] = 0,
				["$pp_colour_mulg"] = 0,
				["$pp_colour_mulb"] = 0,
				["$pp_colour_brightness"] = -blurAmount * 0.2,
				["$pp_colour_contrast"] = 1 + 0.5 * blurAmount,
				["$pp_colour_colour"] = 1 - blurAmount,
			}

			if GetConVar("octolib_blur"):GetBool() then
				DrawColorModify(tab)
				surface.SetDrawColor(255, 255, 255, blurAmount * 255)
				surface.SetMaterial(blurMaterial)

				for i = 1, 3 do
					blurMaterial:SetFloat("$blur", blurAmount * i * 2)
					blurMaterial:Recompute()
					render.UpdateScreenEffectTexture()
					surface.DrawTexturedRect(-1, -1, ScrW() + 2, ScrH() + 2)
				end
			else
				tab["$pp_colour_brightness"] = -0.4 * blurAmount
				tab["$pp_colour_contrast"] = 1 + 0.2 * blurAmount
				DrawColorModify(tab)
			end

			draw.NoTexture()
			surface.SetDrawColor(85, 68, 85, blurAmount * 100)
			surface.DrawRect(-1, -1, ScrW() + 1, ScrH() + 1)
		end)
	end

	net.Receive("hg_lockpick_open", function()
		local ply = LocalPlayer()
		local wep = ply:GetActiveWeapon()
		if not IsValid(wep) or wep:GetClass() ~= LOCKPICK_CLASS then return end

		local entType = net.ReadString()
		local ent = net.ReadEntity()
		OpenMinigame(entType, ent)
	end)
end

function SWEP:PrimaryAttack()
	if self.InMiniGame then return end
	if CLIENT then return end

	local owner = self:GetOwner()
	local entType, ent = self:GetLockpickTarget()
	if not entType or not IsValid(ent) then return end

	if entType == "vehicle" and not IsVehicleLocked(ent) then return end
	if entType == "door" and not IsDoorLocked(ent) then return end

	self.InMiniGame = true
	self:PlayAnim("pick_start", self.DrawAnimTime, false)

	timer.Simple(self.DrawAnimTime, function()
		if not IsValid(self) then return end
		if not IsValid(owner) then return end
		if owner:GetActiveWeapon() ~= self then return end
		if not self.InMiniGame then return end
		self:PlayAnim("pick", self.ActionAnimTime, true)
	end)

	net.Start("hg_lockpick_open")
	net.WriteString(entType)
	net.WriteEntity(ent)
	net.Send(owner)
end

function SWEP:SecondaryAttack()
end
