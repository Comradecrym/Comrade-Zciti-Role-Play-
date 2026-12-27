ZCBodycam = ZCBodycam or {}

local Config = ZCBodycam.Config
local Net = ZCBodycam.Net

util.AddNetworkString(Net.Request)
util.AddNetworkString(Net.Apply)
util.AddNetworkString(Net.ClientFailure)

local CORPSE_OWNER_NW = "ZCBodycamCorpseOwner"
local CORPSE_CAMERA_TYPE_NW = "ZCBodycamCorpseCameraType"
local RECORDING_SOURCE_NW = Config.RecordingSourceNetworkEntity or "ZCBodycamRecordingSource"

local enabled = CreateConVar(
    "zc_bodycam_sv_enabled",
    "1",
    {FCVAR_ARCHIVE, FCVAR_REPLICATED},
    "Разрешить игрокам использовать бодикамеру Z-City.",
    0,
    1
)

local function sendState(ply, state)
    if not IsValid(ply) then return end

    net.Start(Net.Apply)
        net.WriteBool(state)
    net.Send(ply)
end

local function timerName(ply)
    return "ZCBodycam_Press_" .. ply:EntIndex()
end

local function deathTimerName(ply)
    return "ZCBodycam_DeathStop_" .. ply:EntIndex()
end

local function getCurrentCharacter(ply)
    if not IsValid(ply) then return end



    if ply:GetNWBool(Config.NetworkBool, false) then
        local recordingSource = ply:GetNWEntity(RECORDING_SOURCE_NW, NULL)
        if IsValid(recordingSource) then return recordingSource end
    end

    if hg and type(hg.GetCurrentCharacter) == "function" then
        local character = hg.GetCurrentCharacter(ply)
        if IsValid(character) and character ~= ply then
            return character
        end
    end

    if not ply:Alive() then
        local deathRagdoll = ply:GetNWEntity("RagdollDeath", NULL)
        if IsValid(deathRagdoll) then return deathRagdoll end
    end

    local fakeRagdoll = ply:GetNWEntity("FakeRagdoll", NULL)
    if IsValid(fakeRagdoll) then return fakeRagdoll end

    return ply
end

local function resolveEquippedCameraType(ply, character)
    if not Config.RequireEquippedArmor then
        return Config.DefaultCameraType
    end

    if type(ZCBodycam.GetEquippedCameraType) ~= "function" then return end

    local cameraType = ZCBodycam.GetEquippedCameraType(ply)
    if cameraType then return cameraType end

    if IsValid(character) and character ~= ply then
        return ZCBodycam.GetEquippedCameraType(character)
    end
end

local function isKnownCameraType(cameraType)
    return isstring(cameraType) and Config.Cameras and Config.Cameras[cameraType] ~= nil
end

local function setMirroredEquipmentState(ent, equipped, cameraType)
    if not IsValid(ent) then return end

    local networkType = cameraType or ""

    if Config.EquippedNetworkBool and
        ent:GetNWBool(Config.EquippedNetworkBool, false) ~= equipped then
        ent:SetNWBool(Config.EquippedNetworkBool, equipped)
    end

    if Config.EquippedTypeNetworkString and
        ent:GetNWString(Config.EquippedTypeNetworkString, "") ~= networkType then
        ent:SetNWString(Config.EquippedTypeNetworkString, networkType)
    end
end

local function clearCorpseMetadata(corpse, owner)
    if not IsValid(corpse) then return end

    local corpseOwner = corpse:GetNWEntity(CORPSE_OWNER_NW, NULL)
    if not IsValid(owner) or corpseOwner == owner then
        corpse:SetNWEntity(CORPSE_OWNER_NW, NULL)
        corpse:SetNWString(CORPSE_CAMERA_TYPE_NW, "")
        setMirroredEquipmentState(corpse, false, nil)
    end
end

local function clearRecordingSource(ply)
    if not IsValid(ply) then return end

    local source = ply:GetNWEntity(RECORDING_SOURCE_NW, NULL)
    clearCorpseMetadata(source, ply)
    ply:SetNWEntity(RECORDING_SOURCE_NW, NULL)
    ply.ZCBodycamDeathBindUntil = nil
end

local function bindRecordingSource(ply, corpse)
    if not IsValid(ply) or not IsValid(corpse) or corpse == ply then return false end
    if not ply:GetNWBool(Config.NetworkBool, false) then return false end

    local oldSource = ply:GetNWEntity(RECORDING_SOURCE_NW, NULL)
    if IsValid(oldSource) and oldSource ~= corpse then
        clearCorpseMetadata(oldSource, ply)
    end

    local cameraType = ply.ZCBodycamLastEquippedType or Config.DefaultCameraType
    ply:SetNWEntity(RECORDING_SOURCE_NW, corpse)
    corpse:SetNWEntity(CORPSE_OWNER_NW, ply)
    corpse:SetNWString(CORPSE_CAMERA_TYPE_NW, cameraType)
    setMirroredEquipmentState(corpse, true, cameraType)
    return true
end

local function syncEquippedState(ply)
    if not IsValid(ply) then return false end

    local now = CurTime()
    local character = getCurrentCharacter(ply)
    local cameraType = resolveEquippedCameraType(ply, character)

    if cameraType then
        ply.ZCBodycamLastEquippedType = cameraType
        ply.ZCBodycamLastEquippedAt = now
    elseif ply:GetNWBool(Config.NetworkBool, false) then
        local deathTailActive = (ply.ZCBodycamDeathStopAt or 0) > now
        local grace = math.max(tonumber(Config.EquipmentTransitionGrace) or 0, 0)
        local transitionActive = grace > 0 and
            (now - (ply.ZCBodycamLastEquippedAt or -math.huge)) <= grace
        local cachedType = ply.ZCBodycamLastEquippedType

        if (deathTailActive or transitionActive) and isKnownCameraType(cachedType) then
            cameraType = cachedType
        end
    end

    local equipped = cameraType ~= nil
    setMirroredEquipmentState(ply, equipped, cameraType)

    if IsValid(character) and character ~= ply then
        setMirroredEquipmentState(character, equipped, cameraType)
    end

    return equipped, cameraType, character
end

ZCBodycam.SyncEquippedState = syncEquippedState

local function invalidatePending(ply)
    if not IsValid(ply) then return end

    ply.ZCBodycamToken = (ply.ZCBodycamToken or 0) + 1
    ply.ZCBodycamPending = nil
    timer.Remove(timerName(ply))
end

local function clearDeathStop(ply)
    if not IsValid(ply) then return end

    ply.ZCBodycamDeathToken = (ply.ZCBodycamDeathToken or 0) + 1
    ply.ZCBodycamDeathStopAt = nil
    timer.Remove(deathTimerName(ply))
end

local function forceStop(ply, tellClient)
    if not IsValid(ply) then return end

    invalidatePending(ply)
    clearDeathStop(ply)
    clearRecordingSource(ply)

    if ply:GetNWBool(Config.NetworkBool, false) then
        ply:SetNWBool(Config.NetworkBool, false)
        hook.Run("ZCBodycamStateChanged", ply, false, true)
    end

    if tellClient then
        sendState(ply, false)
    end
end

ZCBodycam.ForceStop = forceStop

local function findDeathRagdoll(ply)
    if not IsValid(ply) then return end

    local source = ply:GetNWEntity(RECORDING_SOURCE_NW, NULL)
    if IsValid(source) then return source end

    if IsValid(ply.RagdollDeath) then return ply.RagdollDeath end

    local deathRagdoll = ply:GetNWEntity("RagdollDeath", NULL)
    if IsValid(deathRagdoll) then return deathRagdoll end

    if not ply:Alive() and hg and type(hg.GetCurrentCharacter) == "function" then
        local character = hg.GetCurrentCharacter(ply)
        if IsValid(character) and character ~= ply then return character end
    end
end

local function markDeathRagdoll(ply, suppliedRagdoll)
    if not IsValid(ply) or not ply:GetNWBool(Config.NetworkBool, false) then return false end

    local ragdoll = IsValid(suppliedRagdoll) and suppliedRagdoll or findDeathRagdoll(ply)
    return bindRecordingSource(ply, ragdoll)
end

local function scheduleDeathRagdollBinding(ply)
    if not IsValid(ply) then return end

    ply.ZCBodycamDeathBindUntil = CurTime() + 2
    for _, delay in ipairs({0, 0.05, 0.20, 0.50, 1.0}) do
        timer.Simple(delay, function()
            if not IsValid(ply) or not ply:GetNWBool(Config.NetworkBool, false) then return end
            if (ply.ZCBodycamDeathStopAt or 0) <= CurTime() then return end
            markDeathRagdoll(ply)
        end)
    end
end

local function scheduleDeathStop(ply)
    if not IsValid(ply) then return end

    invalidatePending(ply)
    clearDeathStop(ply)

    if not ply:GetNWBool(Config.NetworkBool, false) then return end


    local delay = tonumber(Config.DeathRecordingDelay) or -1
    if delay < 0 then
        ply.ZCBodycamDeathStopAt = math.huge
        syncEquippedState(ply)
        scheduleDeathRagdollBinding(ply)
        return
    end

    if delay == 0 then
        forceStop(ply, true)
        return
    end

    timer.Remove(deathTimerName(ply))
    local token = (ply.ZCBodycamDeathToken or 0) + 1
    ply.ZCBodycamDeathToken = token
    ply.ZCBodycamDeathStopAt = CurTime() + delay
    syncEquippedState(ply)
    scheduleDeathRagdollBinding(ply)

    timer.Create(deathTimerName(ply), delay, 1, function()
        if not IsValid(ply) or ply.ZCBodycamDeathToken ~= token then return end
        forceStop(ply, true)
    end)
end

local function canToggle(ply)
    if not enabled:GetBool() then return false end
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if not ply:Alive() then return false end

    local recording = ply:GetNWBool(Config.NetworkBool, false)
    if not recording and Config.RequireEquippedArmor and not syncEquippedState(ply) then
        return false
    end

    if ply.ZCBodycamPending then return false end
    if (ply.ZCBodycamNextUse or 0) > CurTime() then return false end
    if not hg or type(hg.RunZManipAnim) ~= "function" then return false end

    local character = getCurrentCharacter(ply)
    if IsValid(character) and character ~= ply then return false end

    if hook.Run("ZCBodycamCanUse", ply) == false then return false end
    return true
end

function ZCBodycam.RequestToggle(ply)
    if not canToggle(ply) then return end

    local targetState = not ply:GetNWBool(Config.NetworkBool, false)
    local token = (ply.ZCBodycamToken or 0) + 1

    ply.ZCBodycamToken = token
    ply.ZCBodycamPending = true
    ply.ZCBodycamNextUse = CurTime() + Config.CommandCooldown

    hg.RunZManipAnim(
        ply,
        Config.AnimationName,
        false,
        Config.AnimationDuration,
        {}
    )

    timer.Create(timerName(ply), Config.PressTime, 1, function()
        if not IsValid(ply) or ply.ZCBodycamToken ~= token then return end

        ply.ZCBodycamPending = nil

        if not ply:Alive() then
            forceStop(ply, true)
            return
        end

        local _, cameraType = syncEquippedState(ply)
        if targetState and Config.RequireEquippedArmor and not cameraType then
            forceStop(ply, true)
            return
        end

        clearDeathStop(ply)
        ply:SetNWBool(Config.NetworkBool, targetState)
        sendState(ply, targetState)

        cameraType = cameraType or Config.DefaultCameraType
        local camera = Config.Cameras and Config.Cameras[cameraType]
        local soundPath = targetState and
            ((camera and camera.SoundOn) or Config.SoundOn) or
            ((camera and camera.SoundOff) or Config.SoundOff)

        ply:EmitSound(
            soundPath,
            Config.SoundLevel,
            100,
            1,
            CHAN_AUTO
        )

        hook.Run("ZCBodycamStateChanged", ply, targetState, false)
    end)
end

net.Receive(Net.Request, function(_, ply)
    ZCBodycam.RequestToggle(ply)
end)

net.Receive(Net.ClientFailure, function(_, ply)
    net.ReadString()

    if not ply:GetNWBool(Config.NetworkBool, false) then return end
    forceStop(ply, true)
end)

timer.Create("ZCBodycam_EquippedArmorMonitor", 0.20, 0, function()
    local now = CurTime()

    for _, ply in ipairs(player.GetAll()) do
        local recording = ply:GetNWBool(Config.NetworkBool, false)
        local equipped = syncEquippedState(ply)
        local deathTailActive = (ply.ZCBodycamDeathStopAt or 0) > now
        local vehicleTransitionActive = (ply.ZCBodycamVehicleTransitionUntil or 0) > now
        local recordingSource = ply:GetNWEntity(RECORDING_SOURCE_NW, NULL)

        if recording and deathTailActive and not IsValid(recordingSource) and
            (ply.ZCBodycamDeathBindUntil or 0) <= now then
            forceStop(ply, true)
        elseif Config.RequireEquippedArmor and recording and
            not deathTailActive and
            not vehicleTransitionActive and
            not equipped then
            forceStop(ply, true)
        end
    end
end)


local function getRecordingOwnerFromInventoryEntity(ent)
    if not IsValid(ent) then return end



    if ent:IsPlayer() then return ent end

    local owner = ent:GetNWEntity(CORPSE_OWNER_NW, NULL)
    if IsValid(owner) and owner:IsPlayer() then return owner end

    local fakeOwner = ent:GetNWEntity("ply", NULL)
    if IsValid(fakeOwner) and fakeOwner:IsPlayer() then return fakeOwner end



    for _, ply in ipairs(player.GetAll()) do
        if ply:GetNWEntity(RECORDING_SOURCE_NW, NULL) == ent or
            ply:GetNWEntity("RagdollDeath", NULL) == ent or
            ply:GetNWEntity("FakeRagdoll", NULL) == ent then
            return ply
        end
    end
end





hook.Add("ItemTransfer", "ZCBodycam_StopAfterInventoryTake", function(retriever, source, placement, armorKey)
    if placement ~= Config.ArmorSlot then return end

    local cameraType = Config.CameraTypeByArmorKey and Config.CameraTypeByArmorKey[armorKey]
    if not cameraType then return end

    local owner = getRecordingOwnerFromInventoryEntity(source)
    if not IsValid(owner) or not owner:GetNWBool(Config.NetworkBool, false) then return end

    forceStop(owner, true)
    hook.Run("ZCBodycamRecoveredFromInventory", retriever, owner, source, cameraType)
end)

local function markVehicleTransition(ply)
    if not IsValid(ply) then return end
    ply.ZCBodycamVehicleTransitionUntil = CurTime() +
        math.max(tonumber(Config.VehicleTransitionGrace) or 3, 0)
end

hook.Add("PlayerLeaveVehicle", "ZCBodycam_VehicleTransitionGrace", markVehicleTransition)
hook.Add("PlayerEnteredVehicle", "ZCBodycam_VehicleEnterGrace", markVehicleTransition)
hook.Add("Glide_OnExitVehicle", "ZCBodycam_GlideExitGrace", markVehicleTransition)
hook.Add("Glide_OnEnterVehicle", "ZCBodycam_GlideEnterGrace", markVehicleTransition)

hook.Add("PlayerSay", "ZCBodycam_ChatCommand", function(ply, text)
    local command = string.Trim(string.lower(text or ""))
    if command ~= "!bodycam" and command ~= "/bodycam" then return end

    ZCBodycam.RequestToggle(ply)
    return ""
end)

hook.Add("PlayerInitialSpawn", "ZCBodycam_ResetInitial", function(ply)
    ply:SetNWBool(Config.NetworkBool, false)
    ply:SetNWEntity(RECORDING_SOURCE_NW, NULL)
    ply.ZCBodycamLastEquippedType = nil
    ply.ZCBodycamLastEquippedAt = nil
    ply.ZCBodycamDeathStopAt = nil
    ply.ZCBodycamDeathBindUntil = nil

    if Config.EquippedNetworkBool then
        ply:SetNWBool(Config.EquippedNetworkBool, false)
    end
    if Config.EquippedTypeNetworkString then
        ply:SetNWString(Config.EquippedTypeNetworkString, "")
    end
end)

local function isZCityCharacterTransitionSpawn(ply)
    if (ply.ZCBodycamVehicleTransitionUntil or 0) > CurTime() then return true end



    return IsValid(ply:GetNWEntity("FakeRagdoll", NULL))
end

hook.Add("PlayerSpawn", "ZCBodycam_ResetSpawn", function(ply)
    local recording = ply:GetNWBool(Config.NetworkBool, false)
    local deathTailActive = (ply.ZCBodycamDeathStopAt or 0) > CurTime()

    if recording and deathTailActive then


        sendState(ply, true)
        timer.Simple(0, function()
            if not IsValid(ply) then return end
            markDeathRagdoll(ply)
            syncEquippedState(ply)
        end)
        return
    end

    if recording and isZCityCharacterTransitionSpawn(ply) then
        markVehicleTransition(ply)
        sendState(ply, true)
        timer.Simple(0, function()
            if IsValid(ply) then syncEquippedState(ply) end
        end)
        return
    end

    forceStop(ply, true)
    timer.Simple(0, function()
        if IsValid(ply) then syncEquippedState(ply) end
    end)
end)

hook.Add("PlayerDeath", "ZCBodycam_FinishOnDeath", function(ply)
    scheduleDeathStop(ply)
end)


hook.Add("RagdollDeath", "ZCBodycam_BindZCityDeathRagdoll", function(ply, ragdoll)
    if IsValid(ply) and ply:GetNWBool(Config.NetworkBool, false) then
        bindRecordingSource(ply, ragdoll)
    end
end)

hook.Add("PostPlayerDeath", "ZCBodycam_BindPostDeathRagdoll", function(ply)
    timer.Simple(0, function()
        if IsValid(ply) and ply:GetNWBool(Config.NetworkBool, false) then
            markDeathRagdoll(ply)
        end
    end)
end)

hook.Add("EntityRemoved", "ZCBodycam_StopWhenSourceRemoved", function(ent)
    if not IsValid(ent) and not ent then return end

    for _, ply in ipairs(player.GetAll()) do
        if ply:GetNWEntity(RECORDING_SOURCE_NW, NULL) == ent then
            timer.Simple(0, function()
                if IsValid(ply) and ply:GetNWEntity(RECORDING_SOURCE_NW, NULL) == ent then
                    forceStop(ply, true)
                end
            end)
        end
    end
end)

hook.Add("PlayerDisconnected", "ZCBodycam_RemovePending", function(ply)
    invalidatePending(ply)
    clearDeathStop(ply)
    clearRecordingSource(ply)
end)
