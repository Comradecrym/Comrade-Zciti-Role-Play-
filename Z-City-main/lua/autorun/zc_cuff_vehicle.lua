--[[
Made by ssvtkr
]]

ZC_CuffVeh = ZC_CuffVeh or {}
local CFG = ZC_CuffVeh

-- ===== Настройки =====
CFG.MaxTargetDist         = 200   -- макс. расстояние от тебя до закованного (чтобы начать вести / посадить)
CFG.MaxVehicleDist        = 350   -- макс. расстояние от тебя до машины
CFG.RearOffsetX           = 20    -- насколько сиденье должно быть позади водительского, чтобы считаться задним
CFG.AllowAnyPassengerSeat = false -- true: если задних мест нет, сажать на любое свободное (кроме водительского)
CFG.Cooldown              = 1     -- анти-спам, секунд

CFG.LeadDistance          = 70    -- на каком расстоянии перед собой вести человека
CFG.LeadStopRadius        = 15    -- ближе этого расстояния до точки закованный стоит на месте
CFG.LeadBreakDist         = 300   -- если закованный дальше от тебя -- вести прекращается

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString("zc_cuffveh")
end

local ACTION_SEAT, ACTION_EJECT, ACTION_LEAD, ACTION_RELEASE = 1, 2, 3, 4

local function Char(ply)
    local c = hg and hg.GetCurrentCharacter and hg.GetCurrentCharacter(ply)
    return IsValid(c) and c or ply
end

local function GetCuffedPlayer(ent)
    if not IsValid(ent) then return end

    local ply
    if ent:IsPlayer() then
        ply = ent
    elseif ent:IsRagdoll() and hg and hg.RagdollOwner then
        ply = hg.RagdollOwner(ent)
    end

    if IsValid(ply) and ply:IsPlayer() and ply:GetNetVar("handcuffed", false) then
        return ply
    end
end

local function GetGlideVehicle(ent)
    if not IsValid(ent) then return end
    if ent.IsGlideVehicle then return ent end

    local parent = ent:GetParent()
    if IsValid(parent) and parent.IsGlideVehicle then return parent end
end

local function PlayerName(ply)
    return (ply.GetPlayerName and ply:GetPlayerName()) or ply:Nick()
end

hook.Add("StartCommand", "zc_cuffveh_lead_move", function(ply, cmd)
    local officer = ply:GetNWEntity("zc_leader")
    if not IsValid(officer) then return end
    if not ply:Alive() or ply:InVehicle() then return end

    cmd:RemoveKey(IN_JUMP)
    cmd:RemoveKey(IN_SPEED)
    cmd:SetSideMove(0)

    local goal = Char(officer):GetPos()
        + Angle(0, officer:EyeAngles().y, 0):Forward() * CFG.LeadDistance

    local to = goal - ply:GetPos()
    to.z = 0

    if to:Length() < CFG.LeadStopRadius then
        cmd:SetForwardMove(0)
        return
    end

    local ang = cmd:GetViewAngles()
    ang.y = to:Angle().y
    cmd:SetViewAngles(ang)
    cmd:SetForwardMove(10000)
end)

if SERVER then
    local function CanOperate(officer)
        if not IsValid(officer) or not officer:Alive() then return false end
        if officer:InVehicle() then return false end
        if officer:GetNetVar("handcuffed", false) then return false end

        local org = officer.organism
        if org and org.otrub then return false end 

        return true
    end

    local function StopLead(officer, msg)
        if not IsValid(officer) then return end

        local target = officer:GetNWEntity("zc_lead")
        officer:SetNWEntity("zc_lead", NULL)

        if IsValid(target) then
            target:SetNWEntity("zc_leader", NULL)
            if msg then
                officer:ChatPrint(msg)
            end
        end
    end

    local function StopLeadByTarget(target)
        local officer = target:GetNWEntity("zc_leader")
        if IsValid(officer) then
            StopLead(officer)
        else
            target:SetNWEntity("zc_leader", NULL)
        end
    end

    local function DoLead(officer, target)
        if target == officer or not target:Alive() then return end
        if not target:GetNetVar("handcuffed", false) then return end
        if target:InVehicle() then return end

        if IsValid(target.FakeRagdoll) then
            officer:ChatPrint("Человек должен стоять на ногах.")
            return
        end

        if IsValid(target:GetNWEntity("zc_leader")) then return end 

        if Char(officer):GetPos():DistToSqr(Char(target):GetPos()) > CFG.MaxTargetDist ^ 2 then return end
        if hook.Run("ZC_CuffVeh_CanLead", officer, target) == false then return end

        StopLead(officer) 

        officer:SetNWEntity("zc_lead", target)
        target:SetNWEntity("zc_leader", officer)
        officer:ChatPrint("Ведём " .. PlayerName(target) .. ".")
    end

    local nextCheck = 0
    hook.Add("Think", "zc_cuffveh_lead_check", function()
        if nextCheck > CurTime() then return end
        nextCheck = CurTime() + 0.25

        for _, officer in player.Iterator() do
            local target = officer:GetNWEntity("zc_lead")
            if IsValid(target) then
                local reason
                if not CanOperate(officer) then
                    reason = "Вы перестали вести."
                elseif not target:Alive() or not target:GetNetVar("handcuffed", false) then
                    reason = "Вы перестали вести."
                elseif target:InVehicle() or IsValid(target.FakeRagdoll) then
                    reason = "Вы перестали вести."
                elseif Char(officer):GetPos():DistToSqr(Char(target):GetPos()) > CFG.LeadBreakDist ^ 2 then
                    reason = "Человек слишком далеко, вы перестали его вести."
                end

                if reason then
                    StopLead(officer, reason)
                end
            end
        end
    end)

    hook.Add("PlayerDisconnected", "zc_cuffveh_lead_dc", function(ply)
        StopLead(ply)
        StopLeadByTarget(ply)
    end)

    hook.Add("PlayerDeath", "zc_cuffveh_lead_death", function(ply)
        StopLead(ply)
        StopLeadByTarget(ply)
    end)

    local function FindRearSeat(veh)
        if not veh.seats then return end

        local driverSeat = veh.seats[1]
        local baseX = IsValid(driverSeat) and veh:WorldToLocal(driverSeat:GetPos()).x or 0

        local best, bestX, fallback
        for i, seat in pairs(veh.seats) do
            if i ~= 1 and IsValid(seat) and not IsValid(seat:GetDriver()) then
                local x = veh:WorldToLocal(seat:GetPos()).x

                if x <= baseX - CFG.RearOffsetX then
                    if not bestX or x < bestX then
                        best, bestX = seat, x
                    end
                elseif CFG.AllowAnyPassengerSeat then
                    fallback = fallback or seat
                end
            end
        end

        return best or fallback
    end

    local function DoSeat(officer, target, veh)
        if target == officer or not target:Alive() then return end
        if not target:GetNetVar("handcuffed", false) then return end
        if target:InVehicle() then return end

        if Char(officer):GetPos():DistToSqr(Char(target):GetPos()) > CFG.MaxTargetDist ^ 2 then return end
        if officer:GetPos():DistToSqr(veh:GetPos()) > CFG.MaxVehicleDist ^ 2 then return end

        if veh.GetIsLocked and veh:GetIsLocked() and Glide and Glide.CanEnterLockedVehicle
            and not Glide.CanEnterLockedVehicle(officer, veh) then
            officer:ChatPrint("Транспорт заперт.")
            return
        end

        if hook.Run("ZC_CuffVeh_CanSeat", officer, target, veh) == false then return end

        local seat = FindRearSeat(veh)
        if not seat then
            officer:ChatPrint("Нет свободного заднего сиденья.")
            return
        end

        if IsValid(target.FakeRagdoll) and hg and hg.FakeUp then
            hg.FakeUp(target, true, true)
        end

        target.zc_cuffSeatPending = seat

        timer.Simple(0.15, function()
            if not (IsValid(target) and IsValid(seat) and IsValid(veh)) then return end
            if target:InVehicle() or IsValid(seat:GetDriver()) then return end

            target:EnterVehicle(seat)

            timer.Simple(0.2, function()
                if not (IsValid(target) and IsValid(officer)) then return end
                if not target:InVehicle() then
                    target.zc_cuffSeatPending = nil
                    officer:ChatPrint("Не удалось посадить человека (транспорт движется или место заблокировано).")
                end
            end)
        end)
    end

    local function DoEject(officer, target, veh)
        if not target.zc_cuffSeated then return end

        local seat = target:GetVehicle()
        if not IsValid(seat) or GetGlideVehicle(seat) ~= veh then return end
        if officer:GetPos():DistToSqr(veh:GetPos()) > CFG.MaxVehicleDist ^ 2 then return end

        if hook.Run("ZC_CuffVeh_CanEject", officer, target, veh) == false then return end

        target.zc_cuffSeated = nil
        target:ExitVehicle() 
    end

    net.Receive("zc_cuffveh", function(_, officer)
        if (officer.zc_cuffveh_next or 0) > CurTime() then return end
        officer.zc_cuffveh_next = CurTime() + CFG.Cooldown

        local action = net.ReadUInt(3)
        local target = net.ReadEntity()
        local veh    = GetGlideVehicle(net.ReadEntity())

        if action == ACTION_RELEASE then
            StopLead(officer, "Вы перестали вести.")
            return
        end

        if not CanOperate(officer) then return end
        if not (IsValid(target) and target:IsPlayer()) then return end

        if action == ACTION_LEAD then
            DoLead(officer, target)
        elseif action == ACTION_SEAT and IsValid(veh) then
            DoSeat(officer, target, veh)
        elseif action == ACTION_EJECT and IsValid(veh) then
            DoEject(officer, target, veh)
        end
    end)

    hook.Add("PlayerEnteredVehicle", "zc_cuffveh_enter", function(ply, seat)
        if ply.zc_cuffSeatPending and ply.zc_cuffSeatPending == seat then
            ply.zc_cuffSeated = true
        end
        ply.zc_cuffSeatPending = nil

        StopLeadByTarget(ply)
    end)

    hook.Add("PlayerLeaveVehicle", "zc_cuffveh_leave", function(ply)
        ply.zc_cuffSeated = nil
    end)

    hook.Add("CanExitVehicle", "zc_cuffveh_noexit", function(ply)
        if ply.zc_cuffSeated and ply:GetNetVar("handcuffed", false) then
            return false
        end
    end)

    hook.Add("Glide_CanSwitchSeat", "zc_cuffveh_noswitch", function(ply)
        if ply.zc_cuffSeated and ply:GetNetVar("handcuffed", false) then
            return false
        end
    end)
end

if CLIENT then
    local function Send(action, target, veh)
        net.Start("zc_cuffveh")
            net.WriteUInt(action, 3)
            net.WriteEntity(target or NULL)
            net.WriteEntity(veh or NULL)
        net.SendToServer()
    end

    local function FindVehicle(lp, tr)
        local v = GetGlideVehicle(tr.Entity)
        if v then return v end

        local pos = lp:GetPos()
        local best, bestDist
        for _, e in ipairs(ents.FindInSphere(pos, CFG.MaxVehicleDist)) do
            if e.IsGlideVehicle then
                local d = e:GetPos():DistToSqr(pos)
                if not bestDist or d < bestDist then best, bestDist = e, d end
            end
        end
        return best
    end

    hook.Add("radialOptions", "zc_cuffveh", function()
        local lp = LocalPlayer()
        if not IsValid(lp) or not lp:Alive() or lp:InVehicle() then return end
        if lp:GetNetVar("handcuffed", false) then return end

        local org = lp.organism
        if org and org.otrub then return end

        local led = lp:GetNWEntity("zc_lead")
        if IsValid(led) then
            hg.radialOptions[#hg.radialOptions + 1] = {
                function() Send(ACTION_RELEASE) end,
                "Прекратить вести " .. PlayerName(led)
            }
        end

        local tr = hg.eyeTrace(lp)
        if not tr then return end

        local target = GetCuffedPlayer(tr.Entity)

        if target and target ~= lp then
            if target:InVehicle() then
                local veh = GetGlideVehicle(target:GetVehicle())
                if veh then
                    hg.radialOptions[#hg.radialOptions + 1] = {
                        function() Send(ACTION_EJECT, target, veh) end,
                        "Вытащить " .. PlayerName(target) .. " из транспорта"
                    }
                end
            else
                if tr.Entity == target and not IsValid(led)
                    and not IsValid(target:GetNWEntity("zc_leader")) then
                    hg.radialOptions[#hg.radialOptions + 1] = {
                        function() Send(ACTION_LEAD, target) end,
                        "Вести " .. PlayerName(target)
                    }
                end

                local veh = FindVehicle(lp, tr)
                if veh then
                    hg.radialOptions[#hg.radialOptions + 1] = {
                        function() Send(ACTION_SEAT, target, veh) end,
                        "Посадить " .. PlayerName(target) .. " в транспорт"
                    }
                end
            end
            return
        end

        local veh = GetGlideVehicle(tr.Entity)
        if veh then
            for _, p in player.Iterator() do
                if p ~= lp and p:InVehicle() and p:GetNetVar("handcuffed", false)
                    and GetGlideVehicle(p:GetVehicle()) == veh then
                    hg.radialOptions[#hg.radialOptions + 1] = {
                        function() Send(ACTION_EJECT, p, veh) end,
                        "Вытащить " .. PlayerName(p) .. " из транспорта"
                    }
                    break
                end
            end
        end
    end)
end
