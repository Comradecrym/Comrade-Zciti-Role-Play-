if SERVER then AddCSLuaFile() end

-- Load the bundled flame before creating it on the lighter's attachment.
if SERVER then resource.AddFile("particles/lighter.pcf") end
game.AddParticles("particles/lighter.pcf")
PrecacheParticleSystem("Lighter_flame")

SWEP.Base = "weapon_tpik_base"
local BaseClass = baseclass.Get(SWEP.Base)
SWEP.PrintName = "Зажигалка"
SWEP.Instructions = "A pocket lighter. Gives a bit of light in the dark and can set things on fire.\n\nLMB - Open and light / close\nRMB - Ignite object"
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
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.Slot = 3
SWEP.SlotPos = 6
SWEP.WorkWithFake = true

SWEP.WorldModel = "models/weapons/w_zippolg.mdl"
SWEP.WorldModelReal = "models/weapons/c_zippo.mdl"
SWEP.WorldModelExchange = false
SWEP.ViewModel = "models/weapons/c_zippo.mdl"
SWEP.HoldType = "slam"

SWEP.HoldPos = Vector(-3.5,0,0)
SWEP.HoldAng = Angle(0,0,0)

-- камера не трясётся от анимаций
SWEP.ViewPunchDiv = math.huge

-- idle гоняем туда-сюда по маленькому куску анимации, чтобы рука не гуляла
SWEP.IdleCycleRange = 0.15
SWEP.IdlePeriod = 4

SWEP.setlh = false
SWEP.setrh = true

SWEP.DeploySnd = "weapons/molotov/handling/molotov_lighter_open.wav"

local function stillHeld(self)
	local owner = self:GetOwner()
	return IsValid(owner) and owner:GetActiveWeapon() == self
end

SWEP.AnimList = {
	-- ["AnimName"] = { "animrealname", time, cycle, reverse, callback, callbackTimeAdjust }
	["deploy"] = {"Draw", 0.8, false, false, function(self)
		if CLIENT or not stillHeld(self) then return end
		self:PlayAnim("idle")
	end, 0},
	["idle"] = {"Idle", 2, false},
	["ignite_success"] = {"Ignite_Success", 1.2, false, false, function(self)
		if CLIENT or not stillHeld(self) then return end
		self:SetLit(true)
		self:PlayAnim("idle")
	end, 0.5},
	["ignite_fail"] = {"Ignite_Fail", 1.2, false, false, function(self)
		if CLIENT or not stillHeld(self) then return end
		self:PlayAnim("idle")
	end, 0},
	["close"] = {"Holster", 0.7, false, false, function(self)
		if CLIENT or not stillHeld(self) then return end
		self:PlayAnim("deploy")
	end, 0},
	["reach_start"] = {"Reach_out_Start", 0.6, false, false, function(self)
		if CLIENT or not stillHeld(self) then return end
		if self:GetLit() then
			local tr = hg.eyeTrace(self:GetOwner(), self.IgniteRange)
			if tr and IsValid(tr.Entity) and tr.Entity.OnMatches then
				tr.Entity:OnMatches()
			end
		end
		self:PlayAnim("reach_end")
	end, 0},
	["reach_end"] = {"Reach_out_End", 0.6, false, false, function(self)
		if CLIENT or not stillHeld(self) then return end
		self:PlayAnim("idle")
	end, 0},
}

SWEP.AnimsEvents = {
	["Ignite_Success"] = {
		[0.05] = function(self)
			self:EmitSound("weapons/molotov/handling/molotov_lighter_open.wav", 60)
		end,
		[0.45] = function(self)
			self:EmitSound("weapons/molotov/handling/molotov_lighter_strike.wav", 60, 100, 1, CHAN_BODY)
		end,
	},
	["Ignite_Fail"] = {
		[0.05] = function(self)
			self:EmitSound("weapons/molotov/handling/molotov_lighter_open.wav", 60)
		end,
		[0.45] = function(self)
			self:EmitSound("weapons/molotov/handling/molotov_lighter_strike.wav", 60, 110, 0.8, CHAN_BODY)
		end,
		[0.8] = function(self)
			self:EmitSound("weapons/molotov/handling/molotov_lighter_close.wav", 60)
		end,
	},
	["Holster"] = {
		[0.2] = function(self)
			self:EmitSound("weapons/molotov/handling/molotov_lighter_close.wav", 60)
		end,
	},
}

SWEP.IgniteFailChance = 0.3

if CLIENT then
	SWEP.WepSelectIcon = Material("entities/vgui/lighter.png")
	SWEP.IconOverride = "entities/vgui/lighter.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.IgniteRange = 80
SWEP.FlameOffset = Vector(4, -1.5, 2) -- от кости правой руки, пока нет модели

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Lit")
end

function SWEP:DeployAdd()
	self:SetLit(false)
end

function SWEP:Holster(wep)
	self:SetLit(false)
	if CLIENT then self:StopFlame() end
	return true
end

function SWEP:OnDrop()
	self:SetLit(false)
end

SWEP.GasReach = 70 -- насколько далеко можно дотянуться огнём до бензина
SWEP.GasRadius = 30

-- примерное положение огня на сервере (клиентской модели тут нет)
function SWEP:GetServerFlamePositions()
	local owner = self:GetOwner()
	local positions = {}

	local tr = hg.eyeTrace(owner, self.GasReach)
	if tr and tr.Hit then positions[#positions + 1] = tr.HitPos end

	local ent = hg.GetCurrentCharacter(owner)
	local bone = IsValid(ent) and ent:LookupBone("ValveBiped.Bip01_R_Hand")
	if bone then
		local pos = ent:GetBonePosition(bone)
		if pos then positions[#positions + 1] = pos end
	end

	return positions
end

function SWEP:IgniteGas()
	local owner = self:GetOwner()
	if not IsValid(owner) or not hg.gasolinePath then return end

	local positions = self:GetServerFlamePositions()
	local radiusSqr = self.GasRadius * self.GasRadius

	-- поджигаем только ближайшую точку, дальше огонь сам расползается по луже
	local closest, closestDist
	for _, v in ipairs(hg.gasolinePath) do
		if v[2] ~= false then continue end
		for _, pos in ipairs(positions) do
			local dist = v[1]:DistToSqr(pos)
			if dist < radiusSqr and (not closestDist or dist < closestDist) then
				closest, closestDist = v, dist
			end
		end
	end

	if closest then
		closest[2] = CurTime()
		closest[3] = owner
	end
end

function SWEP:PrimaryAttack()
	if self:GetNextPrimaryFire() > CurTime() then return end

	if self:GetLit() then
		self:SetNextPrimaryFire(CurTime() + 1.5)
		if SERVER then
			self:SetLit(false)
			self:PlayAnim("close")
		end
	else
		self:SetNextPrimaryFire(CurTime() + 1.3)
		if SERVER then
			self:PlayAnim(math.random() < self.IgniteFailChance and "ignite_fail" or "ignite_success")
		end
	end
end

function SWEP:SecondaryAttack()
	if not self:GetLit() then return end
	if self:GetNextSecondaryFire() > CurTime() then return end
	self:SetNextSecondaryFire(CurTime() + 1.3)
	self:SetNextPrimaryFire(CurTime() + 1.3)

	if SERVER then
		self:PlayAnim("reach_start")
	end
end

function SWEP:ThinkAdd()
	if CLIENT or not self:GetLit() then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	if owner:WaterLevel() >= 3 then
		self:SetLit(false)
		self:PlayAnim("close")
		return
	end

	if (self.NextGasCheck or 0) < CurTime() then
		self.NextGasCheck = CurTime() + 0.2
		self:IgniteGas()
	end
end

if CLIENT then
	-- без модели клиентсайд модель не создаём, иначе база падает на ClientsideModel("")
	function SWEP:GetWM()
		if self.WorldModelReal == "" then return NULL end
		return BaseClass.GetWM(self)
	end

	function SWEP:GetFlamePos()
		local owner = self:GetOwner()
		if not IsValid(owner) then return self:GetPos() end

		local wm = self.worldModel
		if IsValid(wm) then
			local att = wm:LookupAttachment("flame")
			if att and att > 0 then
				local data = wm:GetAttachment(att)
				if data then return data.Pos end
			end
		end

		local ent = hg.GetCurrentCharacter(owner)
		local bone = ent:LookupBone("ValveBiped.Bip01_R_Hand")
		local mat = bone and ent:GetBoneMatrix(bone)
		if not mat then return owner:EyePos() end

		return LocalToWorld(self.FlameOffset, angle_zero, mat:GetTranslation(), mat:GetAngles())
	end

	function SWEP:StopFlame()
		if IsValid(self.flame) then
			self.flame:StopEmissionAndDestroyImmediately()
		end
		self.flame = nil
	end

	function SWEP:CustomTiming()
		if self.anim ~= "idle" then return end
		local t = (CurTime() % self.IdlePeriod) / self.IdlePeriod
		return (0.5 - math.cos(t * math.pi * 2) * 0.5) * self.IdleCycleRange
	end

	function SWEP:UpdateFlame()
		if not self:GetLit() or not IsValid(self:GetOwner()) then
			self:StopFlame()
			return
		end

		local wm = self.worldModel
		if not IsValid(self.flame) and IsValid(wm) then
			local att = wm:LookupAttachment("flame")
			if att and att > 0 then
				self.flame = CreateParticleSystem(wm, "Lighter_flame", PATTACH_POINT_FOLLOW, att)

				-- у чужих игроков Holster на клиенте не вызывается, гасим огонь сами
				local hookName = "hg_lighter_flame" .. self:EntIndex()
				local flame = self.flame
				hook.Add("Think", hookName, function()
					local owner = IsValid(self) and self:GetOwner()
					if IsValid(self) and self:GetLit() and IsValid(owner) and owner:GetActiveWeapon() == self and self.flame == flame then return end
					hook.Remove("Think", hookName)
					if IsValid(flame) then flame:StopEmissionAndDestroyImmediately() end
					if IsValid(self) and self.flame == flame then self.flame = nil end
				end)
			end
		end

		local lightAmountConVar = GetConVar("hg_lighter_light_amount")
		local lightAmount = lightAmountConVar and math.Clamp(lightAmountConVar:GetFloat(), 0, 5) or 1
		if lightAmount <= 0 then return end

		local pos = self:GetFlamePos()

		local dlight = DynamicLight(self:EntIndex())
		if dlight then
			local t = CurTime()
			local flicker = math.sin(t * 7) * 0.5 + math.sin(t * 11 + 1.3) * 0.3
			dlight.pos = pos
			dlight.r = 255
			dlight.g = 145
			dlight.b = 55
			-- Keep a broad, gentle glow instead of a bright, rapidly flickering hotspot.
			dlight.brightness = (0.6 + flicker * 0.05) * lightAmount
			dlight.size = (220 + flicker * 8) * math.sqrt(lightAmount)
			dlight.decay = 1000
			dlight.dietime = t + 0.1
		end
	end

	function SWEP:DrawWorldModel2()
		if self.WorldModelReal ~= "" then
			BaseClass.DrawWorldModel2(self)
		end
		-- после SetupBones, чтобы аттачмент был на месте
		self:UpdateFlame()
	end

	function SWEP:Think()
		if not self:GetLit() then self:StopFlame() end
		BaseClass.Think(self)
	end

	function SWEP:OnRemove()
		self:StopFlame()
		BaseClass.OnRemove(self)
	end

	function SWEP:DrawHUD()
		if not self:GetLit() then return end
		if GetViewEntity() ~= LocalPlayer() or LocalPlayer():InVehicle() then return end

		local tr = hg.eyeTrace(self:GetOwner(), self.IgniteRange)
		if not tr or not IsValid(tr.Entity) or not (tr.Entity.OnMatches or tr.Entity.shouldburn) then return end

		local toScreen = tr.HitPos:ToScreen()
		draw.SimpleText("Поджечь объект", "HomigradFont", toScreen.x + 3, toScreen.y + 27, color_black, TEXT_ALIGN_CENTER)
		draw.SimpleText("Поджечь объект", "HomigradFont", toScreen.x, toScreen.y + 25, Color(150, 0, 0), TEXT_ALIGN_CENTER)
	end
end
