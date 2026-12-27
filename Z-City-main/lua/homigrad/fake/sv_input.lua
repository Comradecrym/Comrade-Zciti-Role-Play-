local cooldown = 0.5
local FALL_RAGDOLL_SPEED = 350

local function fallDbg(...)
	if GetConVar("developer"):GetInt() == 0 then return end
	local t = {}
	for i = 1, select("#", ...) do t[i] = tostring((select(i, ...))) end
	MsgN("[ZC fall] ", table.concat(t, " "))
end

local function onFall(ply, inwater, onfloater, speed)
	fallDbg("hitground", ply, "speed=", speed, "inwater=", inwater, "fakeRag=", IsValid(ply.FakeRagdoll), "class=", ply.PlayerClassName)
	local tr = {}
	tr.start = ply:GetPos()
	tr.endpos = ply:GetPos() - vector_up * 2
	tr.filter = ply
	local bottom, top = ply:GetHull()
	bottom[3] = bottom[3] - 5
	tr.mins = bottom
	tr.maxs = top

	tr = util.TraceHull(tr)

	if ply:IsBerserk() then
		fallDbg("stop: berserk")
		return
	end

	if ply.GetPlayerClass and ply:GetPlayerClass() and ply:GetPlayerClass().FallDmgFunc then
		fallDbg("stop: class FallDmgFunc")
		ply:PlayerClassEvent("FallDmgFunc", speed, tr)

		return
	end

	if (ply.PlayerClassName == "furry" and speed > 350 or speed > 250) and tr.Entity:IsPlayer() then
		hg.drop(tr.Entity)
		hg.LightStunPlayer(tr.Entity,2)
		--tr.Entity:TakeDamage(speed / 5,ply,ply)
	end

	if speed > FALL_RAGDOLL_SPEED then
		-- Урон и его последствия для организма считает sv_falldamage.lua: формула по
		-- энергии удара, боль/шок/кровь и переломы по ориентации тела.
		-- Старый путь (speed - 350) / 4 ниже НЕ должен работать параллельно модулю:
		-- иначе падение бьёт дважды — своей формулой модуля и этим костылём, — и
		-- порог модуля ничего не решает. Есть модуль — он и решает, включён он или нет.
		if hg.FallDamage and hg.FallDamage.Apply then
			if hg.FallDamage.Enabled and hg.FallDamage.Enabled() then
				local applied = hg.FallDamage.Apply(ply, speed, "hitground")
				fallDbg("damage(module)", applied, "alive", ply:Alive())
				hg.LightStunPlayer(ply, 2)
			else
				fallDbg("module disabled by convar: no damage")
			end
			return
		end

		local d = DamageInfo()
		d:SetDamage((speed - FALL_RAGDOLL_SPEED) / 4)
		d:SetDamageType(DMG_FALL)
		d:SetAttacker(game.GetWorld())
		d:SetInflictor(game.GetWorld())
		local shockBefore = ply.organism and ply.organism.shock
		ply:TakeDamageInfo(d)
		fallDbg("damage", d:GetDamage(), "shock", shockBefore, "->", ply.organism and ply.organism.shock, "alive", ply:Alive(), "godmode", ply:HasGodMode())

		hg.LightStunPlayer(ply,2)
	else
		fallDbg("no damage: speed <= threshold", FALL_RAGDOLL_SPEED)
	end
end

local fallLanding = {}

hook.Add("Think", "ZCFallLanding", function()
	for _, ply in ipairs(player.GetAll()) do
		local st = fallLanding[ply] or {}
		fallLanding[ply] = st
		if ply:OnGround() then
			if st.air and st.peak > FALL_RAGDOLL_SPEED then
				local peak, landedAt = st.peak, CurTime()
				timer.Simple(0.1, function()
					if not IsValid(ply) then return end
					local hitSeen = (st.hitTime or 0) >= landedAt
					fallDbg("landed peak=", math.Round(peak, 1), "alive=", ply:Alive(), "hitgroundSeen=", hitSeen)
					if not hitSeen then onFall(ply, false, false, peak) end
				end)
			end
			st.air, st.peak = false, 0
		else
			st.air = true
			st.peak = math.max(st.peak or 0, -ply:GetVelocity().z)
		end
	end
end)

hook.Add("PlayerDisconnected", "ZCFallLanding", function(ply)
	fallLanding[ply] = nil
end)

concommand.Add("fake", function(ply)
	if not ply:Alive() then return end
	if ply.fakecd and ply.fakecd > CurTime() then return end
	if ply:IsFlagSet( FL_FROZEN ) then return end
	--ply.fakecd = CurTime() + cooldown
	if not IsValid(ply.FakeRagdoll) then
		hg.Fake(ply)
	else
		hg.FakeUp(ply)
	end
end)

hook.Add("PlayerInitialSpawn", "PlayerColideCallback", function(ply) ply:AddCallback("PhysicsCollide", function(phys, data) hook.Run("PlayerCollide", ply, data.HitEntity, data) end) end)
hook.Add("PlayerCollide", "Fake", function(ply, ent, data)
	if (not ent:IsPlayerHolding()) and data.Speed > math.max(700 - ent:GetPhysicsObject():GetMass(), 200) and ent:GetPhysicsObject():GetMass() > 20 and ent:GetClass() ~= "prop_ragdoll" and ent:GetPhysicsObject():GetVelocity():Length() > 50 then		--[[local d = DamageInfo()
		d:SetDamageType(DMG_CRUSH)
		d:SetAttacker(data.HitEntity)
		d:SetDamage(data.Speed / 40)
		ply:TakeDamageInfo(d)]]
		--
		timer.Simple(0,function()
			hg.LightStunPlayer(ply, 2)
		end)
	end
end)

hook.Add("OnPlayerHitGround", "fallStun", function(ply, inwater, onfloater, speed)
	local st = fallLanding[ply]
	if st then st.hitTime = CurTime() end
	return onFall(ply, inwater, onfloater, speed)
end)

concommand.Add("force_fake", function(ply, cmd, args)
	if IsValid(ply) and not ply:IsAdmin() then return end
	ply = Player(tonumber(args[1]))
	if not IsValid(ply.FakeRagdoll) then
		hg.Fake(ply)
	else
		hg.FakeUp(ply)
	end
end)
