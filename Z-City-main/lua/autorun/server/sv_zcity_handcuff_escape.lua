util.AddNetworkString("hg_handcuffs_escape")
util.AddNetworkString("hg_handcuffs_escape_message")

local escapeDuration = 8
local escapeCooldown = 10

local function playCuffRattle(ply)
	ply:EmitSound("physics/metal/metal_solid_impact_soft1.wav", 38, math.random(92, 108), 0.2, CHAN_ITEM)
end

local function sendEscapeMessage(ply, key)
	net.Start("hg_handcuffs_escape_message")
	net.WriteString(key)
	net.Send(ply)
end

local function isHandcuffed(ply)
	return ply:GetNetVar("handcuffed", false) or ply:GetNW2Bool("handcuffed", false) or ply.organism and ply.organism.handcuffed
end

local function clearEscapeAttempt(ply, attempt, message)
	if not IsValid(ply) or ply._hgHandcuffEscape ~= attempt then return end

	timer.Remove(attempt.timerName)
	ply._hgHandcuffEscape = nil
	ply:SetNW2Bool("hg_handcuff_escape_in_progress", false)
	ply._hgHandcuffEscapeCooldown = CurTime() + escapeCooldown
	ply:SetNW2Float("hg_handcuff_escape_cooldown", ply._hgHandcuffEscapeCooldown)
	if message then sendEscapeMessage(ply, message) end
end

local function removeHandcuffsFromRagdoll(ragdoll)
	if not IsValid(ragdoll) then return end

	if ragdoll.handcuffs then
		for _, ent in ipairs(ragdoll.handcuffs) do
			if IsValid(ent) then ent:Remove() end
		end
	end

	ragdoll.handcuffs = nil
	ragdoll.handcuffed = false
	ragdoll:SetNetVar("handcuffed", false)
	ragdoll:SetNW2Bool("handcuffed", false)
end

local function finishEscapeAttempt(ply, attempt)
	if not IsValid(ply) or ply._hgHandcuffEscape ~= attempt then return end
	clearEscapeAttempt(ply, attempt)

	local org = ply.organism
	if not ply:Alive() or not isHandcuffed(ply) then return end
	if ply:HasWeapon("weapon_handcuffs_key") then
		sendEscapeMessage(ply, "key")
		return
	end

	if math.random(100) <= 30 then
		if org then org.handcuffed = false end
		ply:SetNetVar("handcuffed", false)
		ply:SetNW2Bool("handcuffed", false)
		removeHandcuffsFromRagdoll(ply.FakeRagdoll)
		if not ply:HasWeapon("weapon_handcuffs") then
			ply:Give("weapon_handcuffs")
		end
		playCuffRattle(ply)
		sendEscapeMessage(ply, "success")
		return
	end

	if math.random(100) <= 65 and org and hg.organism and hg.organism.AddWoundManual then
		local hand = math.random(2) == 1 and "L" or "R"
		local bone = "ValveBiped.Bip01_" .. hand .. "_Hand"
		local scrapedHand = math.random(100) <= 70
		local wound = scrapedHand and math.Rand(10, 16) or math.Rand(20, 30)
		hg.organism.AddWoundManual(ply, wound, vector_origin, AngleRand(), bone, CurTime())
		org.painadd = (org.painadd or 0) + 15
		ply:EmitSound("player/pl_pain5.wav", 42, math.random(95, 105), 0.3, CHAN_VOICE)
		ply:ViewPunch(Angle(-2, math.Rand(-1, 1), 0))
		sendEscapeMessage(ply, scrapedHand and "scraped" or "cut")
	else
		playCuffRattle(ply)
		sendEscapeMessage(ply, "failed")
	end
end

net.Receive("hg_handcuffs_escape", function(_, ply)
	if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end
	if not isHandcuffed(ply) then return end
	if ply:HasWeapon("weapon_handcuffs_key") then
		sendEscapeMessage(ply, "key")
		return
	end
	if ply._hgHandcuffEscape then return end
	if (ply._hgHandcuffEscapeCooldown or 0) > CurTime() then
		sendEscapeMessage(ply, "wait")
		return
	end

	local attempt = {
		position = ply:GetPos(),
		finish = CurTime() + escapeDuration,
		timerName = "hg_handcuff_escape_" .. ply:UserID()
	}
	ply._hgHandcuffEscape = attempt
	ply:SetNW2Bool("hg_handcuff_escape_in_progress", true)
	ply:SetNW2Float("hg_handcuff_escape_attempt_end", attempt.finish)
	playCuffRattle(ply)
	sendEscapeMessage(ply, "started")
	local nextRattle = CurTime() + 2.5

	timer.Create(attempt.timerName, 0.2, 0, function()
		if not IsValid(ply) or ply._hgHandcuffEscape ~= attempt then
			timer.Remove(attempt.timerName)
			return
		end

		if not ply:Alive() or not isHandcuffed(ply) then
			clearEscapeAttempt(ply, attempt, "interrupted")
			return
		end

		if ply:GetPos():DistToSqr(attempt.position) > 48 * 48 then
			clearEscapeAttempt(ply, attempt, "moved")
			return
		end

		if CurTime() >= nextRattle then
			playCuffRattle(ply)
			nextRattle = CurTime() + 2.5
		end

		if CurTime() >= attempt.finish then
			finishEscapeAttempt(ply, attempt)
		end
	end)
end)

hook.Add("EntityTakeDamage", "hg_handcuff_escape_interrupt", function(ent, dmgInfo)
	if not IsValid(ent) or not ent:IsPlayer() or dmgInfo:GetDamage() <= 0 then return end

	local attempt = ent._hgHandcuffEscape
	if attempt then
		clearEscapeAttempt(ent, attempt, "pain")
	end
end)

hook.Add("PlayerDisconnected", "hg_handcuff_escape_cleanup", function(ply)
	local attempt = ply._hgHandcuffEscape
	if attempt then
		timer.Remove(attempt.timerName)
		ply._hgHandcuffEscape = nil
	end
end)
