
if SERVER then AddCSLuaFile() end
ENT.Base = "ent_hg_grenade"
ENT.PrintName = "Grenade"
ENT.Model = "models/weapons/comradebear/ww2/w_stielhandgranate24_geballteladung_thrown.mdl"
ENT.timeToBoom = 5.3
ENT.Fragmentation = 15 * 7
ENT.BlastDis = 20
ENT.Penetration = 8
ENT.Sound = {"weapons/c4/c4_detonate_01.wav", "weapons/c4/c4_detonate_02.wav", "weapons/c4/c4_detonate_03.wav"}
ENT.SoundFar = {"weapons/c4/c4_detonate_far_dist_01.wav", "weapons/c4/c4_detonate_far_dist_02.wav", "weapons/c4/c4_detonate_far_dist_03.wav"}
ENT.SoundWater = "weapons/c4/c4_water_detonate_01.wav"
--ENT.BlastDamage = 80
ENT.DebrisSounds = {
    "snd_jack_hmcd_explosion_debris.mp3",
}
function ENT:Explode()
	if self:PoopBomb() or (!self.shouldBoom and !IsValid(self.owner)) then
		self:EmitSound("weapons/p99/slideback.wav", 75)
		self.Exploded = true
		return
	end
	hg.EmitAISound(self:GetPos(), 512, 16, 1)
	
	self.owner = self.owner or Entity(0)

	local selfPos = self:GetPos() + self:OBBCenter()
	--local SelfaPos, Owner = self:LocalToWorld(self:OBBCenter()), self

	self.Exploded = true

	local indoors = false
	

	local hits = 0
	local total = 4 
	
	local traceUp = util.TraceLine({
		start = selfPos,
		endpos = selfPos + Vector(0, 0, 1000),
		mask = MASK_SOLID,
		filter = self
	})
	
	if traceUp.Hit and not traceUp.HitSky then
		hits = hits + 1
	end
	

	for i = 1, 3 do
		local dir = VectorRand()
		dir.z = math.abs(dir.z) * 1.5 
		dir:Normalize()
		
		local traceAngled = util.TraceLine({
			start = selfPos,
			endpos = selfPos + dir * 700,
			mask = MASK_SOLID_BRUSHONLY,
			filter = self
		})
		
		if traceAngled.Hit and not traceAngled.HitSky then
			hits = hits + 1
		end
	end
	
	indoors = hits / total >= 0.5 

	if self:WaterLevel() == 0 then
		local line = util.TraceLine(
			{
				start = self:GetPos(),
				endpos = self:GetPos() - vector_up * 25,
				mask = MASK_SHOT,
				filter = self
			})
		--if line.Hit then
		--	ParticleEffect("pcf_jack_groundsplode_small3",selfPos,-vector_up:Angle())
		--else
			ParticleEffect("pcf_jack_groundsplode_medium",selfPos,-vector_up:Angle())
		--end
	else
		local effectdata = EffectData()
		effectdata:SetOrigin(selfPos)
		effectdata:SetScale(self.BlastDis/2.5)
		effectdata:SetNormal(-self:GetAngles():Forward())
		util.Effect("eff_jack_genericboom", effectdata)
	end

	net.Start("projectileFarSound")
		net.WriteString(self.Sound[math.random(#self.Sound)])
		net.WriteString(self.SoundFar[math.random(#self.SoundFar)])
		net.WriteVector(self:GetPos())
		net.WriteEntity(self)
		net.WriteBool(self:WaterLevel() > 0)
		net.WriteString(self.SoundWater[math.random(#self.SoundWater)])
	net.Broadcast()

	if self:WaterLevel() > 0 then
		self:EmitSound(self.SoundWater, 140, 85, 1, CHAN_WEAPON)
		self:EmitSound(self.SoundBass[math.random(#self.SoundBass)], 150, 70, 0.8, CHAN_AUTO)
	else
		self:EmitSound(self.Sound[math.random(#self.Sound)], 145, 85, 1, CHAN_WEAPON)
		self:EmitSound(self.SoundFar[math.random(#self.SoundFar)], 140, 85, 0.9, CHAN_WEAPON)
		
		timer.Simple(0.05, function() 
			if IsValid(self) then
				self:EmitSound(self.SoundBass[math.random(#self.SoundBass)], 150, 70, 0.95, CHAN_AUTO) 
			end
		end)

		timer.Simple(0.1, function() 
			if IsValid(self) then
				self:EmitSound(self.SoundBass[math.random(#self.SoundBass)], 155, 60, 0.9, CHAN_BODY) 
			end
		end)
	end

	EmitSound(self.Sound[math.random(#self.Sound)], self:GetPos(), self:EntIndex() + 100, CHAN_STATIC, 1, 140, nil, math.random(75, 85))

	if self:WaterLevel() > 0 then
		self:EmitSound(self.SoundWater, 100, 100, 1, CHAN_WEAPON)
	else
		self:EmitSound(self.Sound[math.random(#self.Sound)], 100, 100, 1, CHAN_WEAPON)
		self:EmitSound(self.SoundFar[math.random(#self.SoundFar)], 95, 100, 0.8, CHAN_WEAPON)
	end


	if indoors and self.LegacyInDoorSound then

		if not util.TraceLine({start = self:GetPos(), endpos = self:GetPos() + Vector(0,0,500), filter = self,mask = MASK_SOLID_BRUSHONLY}).HitSky then
			for i = 1, 3 do
				local debris_sound = self.DebrisSounds[math.random(#self.DebrisSounds)]
				timer.Simple(i * 0.15, function()
					if IsValid(self) then
						self:EmitSound(debris_sound, 90, math.random(95, 105), 1, CHAN_AUTO)
					end
				end)
			end
		end
		
		EmitSound(self.DebrisSounds[math.random(#self.DebrisSounds)], self:GetPos(), self:EntIndex(), CHAN_AUTO, 1, 80)
	end

	util.BlastDamage(self, IsValid(self.owner) and self.owner or self, selfPos, self.BlastDis / 0.01905, 180)
	hgWreckBuildings(self, selfPos, 0.8, self.BlastDis/6, false)
	hgBlastDoors(self, selfPos, 0.8, self.BlastDis/6, false)

	--hg.ExplosionEffect(SelfPos, self.BlastDis / 0.2, 80)

	--;; Расскажу вам тайну но у нас трассировка делалась просто ужасно
	local dis = self.BlastDis / 0.01905
	local disorientation_dis = 6 / 0.01905  
	local entsCount = 0
	for i, enta in ipairs(ents.FindInSphere(selfPos, disorientation_dis)) do
		local tracePos = enta:IsPlayer() and (enta:GetPos() + enta:OBBCenter()) or enta:GetPos()
		local tr = hg.ExplosionTrace(selfPos, tracePos, {self})
		local phys = enta:GetPhysicsObject()
		if IsValid(phys) then
			entsCount = entsCount + 1
		end
		
		local phys = enta:GetPhysicsObject()
		local force = (enta:GetPos() - selfPos)
		local len = force:Length()
		force:Div(len)
		local frac = math.Clamp((disorientation_dis - len) / disorientation_dis, 0.1, 1)  
		local physics_frac = math.Clamp((dis - len) / dis, 0.5, 1)  
		local forceadd = force * physics_frac * 50000  

		if enta.organism then
			local behindwall = tr.Entity != enta and tr.MatType != MAT_GLASS
			if IsValid(enta.organism.owner) and enta.organism.owner:IsPlayer() and not behindwall then
				hg.ExplosionDisorientation(enta, 20 * frac, 22 * frac)
				hg.RunZManipAnim(enta.organism.owner, "shieldexplosion")
			end
		end

		if len > dis then continue end
		if tr.Entity != enta then continue end


		if enta:IsPlayer() then
			hg.AddForceRag(enta, 0, forceadd * 0.5, 0.5)
			hg.AddForceRag(enta, 1, forceadd * 0.5, 0.5)

			hg.LightStunPlayer(enta)
		end

		if not IsValid(phys) then continue end
		phys:ApplyForceCenter(forceadd)
	end

	if entsCount > 10 and not self.LegacyInDoorSound then
		for i = 1, 3 do
			local debris_sound = self.DebrisSounds[math.random(#self.DebrisSounds)]
			timer.Simple(i * 0.15, function()
				if IsValid(self) then
					self:EmitSound(debris_sound, 90, math.random(95, 105), 1, CHAN_AUTO)
				end
			end)
		end

		EmitSound(self.DebrisSounds[math.random(#self.DebrisSounds)], self:GetPos(), self:EntIndex(), CHAN_AUTO, 1, 80)
	end
	
	local Poof=EffectData()
	Poof:SetOrigin(selfPos)
	Poof:SetScale(1.2)
	util.Effect("eff_jack_hmcd_shrapnel",Poof,true,true)

	timer.Simple(0, function()
		util.ScreenShake( selfPos, 35, 200, 1, 1000 )

		local ammo = "Metal Debris"
		local ammotype = hg.ammotypeshuy[ammo].BulletSettings

		local co = coroutine.create(function()

			local LastShrapnel = SysTime()

			for i = 1, self.Fragmentation do
					LastShrapnel = SysTime()

					local dir = VectorRand(-1,1):GetNormalized()--vector_up
					dir[3] = dir[3] > 0 and math.abs(dir[3] - 0.5) or -math.abs(dir[3] + 0.5)
					dir:Normalize()

					local Tr = util.QuickTrace(selfPos, dir * 10000, self)

					if Tr.Hit and !Tr.HitSky and !Tr.HitWorld then
						local bullet = {}

						bullet.Speed = ammotype.Speed
						bullet.Distance = ammotype.Distance or 56756
						bullet.penetrated = 0
						bullet.MaxPenLen = 100
						bullet.Penetration = (ammotype.Penetration or (-(-self.Penetration))) * (self.PenetrationMultiplier or 1)
						bullet.Diameter = ammotype.Diameter or 1

						bullet.Src = selfPos
						bullet.Spread = vecCone
						bullet.Force = 150
						bullet.Damage = 150
						bullet.AmmoType = ammo
						bullet.Attacker = self.owner
						bullet.Inflictor = self
						bullet.Distance = 56756
						bullet.DisableLagComp = true
						bullet.Filter = {self}
						bullet.Dir = dir
						bullet.Callback = hg.bulletHit

						self:FireLuaBullets(bullet, true)
					end

					LastShrapnel = SysTime() - LastShrapnel

					if LastShrapnel > 0.001 then
						coroutine.yield()
					end
			end

			self.ShrapnelDone = true
		end)

		coroutine.resume(co)

		local index = self:EntIndex()

		timer.Create("GrenadeCheck_" .. index, 0, 0, function()
			if !IsValid(self) then
				timer.Remove("GrenadeCheck_" .. index)
			end

			coroutine.resume(co)

			if self.ShrapnelDone then
				SafeRemoveEntity(self)
				timer.Remove("GrenadeCheck_" .. index)
			end
		end)
		if self.ExplodeAdd then
			self:ExplodeAdd()
		end
	end)
	util.ScreenShake( selfPos, 80, 1.5, 1.5, 7000, true )
	hg.EmitAISound(self:GetPos(), 300, 3, bit.bor(1, 33554432)) -- надеюсь буде работать
end