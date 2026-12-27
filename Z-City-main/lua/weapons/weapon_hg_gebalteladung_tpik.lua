if SERVER then AddCSLuaFile() end
SWEP.Base = "weapon_hg_stilya_tpik"
SWEP.PrintName = "Geballte Ladung"
SWEP.Instructions = 
[[When the British brought the first tanks into combat during the first world war such as the Mark V tank, the German infantry had no specialized handweapon to deal with them. A makeshift solution was to bundle several hand grenades together making it effective through sheer explosive power, calling it Geballte Ladung. Has a pyrotechnic delay of 4-5 seconds.

LMB - High ready
While high ready:
RMB to remove spoon.
Reload to insert pin back.

RMB - Low ready
While low ready:
LMB to remove spoon.
Reload to insert pin back.
]]--"тильда двуеточее три"
SWEP.Category = "Оружие — взрывчатка"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Wait = 2
SWEP.Primary.Next = 0
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"
SWEP.HoldType = "camera"
SWEP.ViewModel = ""
SWEP.WorkWithFake = true

SWEP.WorldModel = "models/weapons/comradebear/ww2/w_stielhandgranate24_geballteladung.mdl"
SWEP.WorldModelReal = "models/weapons/comradebear/ww2/c_stielhandgranate_geballteladung.mdl"
SWEP.WorldModelExchange = false

if CLIENT then
	SWEP.WepSelectIcon = Material("entities/arc9_cb_ger_stielhandgranate24_geballteladung.png")
	SWEP.IconOverride = "entities/arc9_cb_ger_stielhandgranate24_geballteladung.png"
	SWEP.BounceWeaponIcon = false
end


SWEP.Weight = 0
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.ENT = "ent_hg_grenade_gebalteladun"

SWEP.AnimList = {
    -- self:PlayAnim( anim,time,cycling,callback,reverse,sendtoclient )
	["deploy"] = { "draw", 1.3, false },
    ["attack"] = { "throw", 1.5, false, false, function(self)

		if CLIENT then return end
		--local tr = self:GetEyeTrace()
		--self:Tie(tr)
		
		self:Throw(650, self.SpoonTime or CurTime(),nil,Vector(2,4,0),Angle(-40,0,0))
		self.InThrowing = false
		self.ReadyToThrow = false
		self.SpoonTime = false
		self.Spoon = true
		timer.Simple(0.6,function()
			if not IsValid(self) then return end
			self.count = self.count - 1
			if self.count < 1 then
				if IsValid(self:GetOwner()) and self:GetOwner():IsPlayer() then
					self:GetOwner():SelectWeapon("weapon_hands_sh")
				end
				self:Remove()
			end
			self:PlayAnim("idle")
			self:SetShowSpoon(true)
			self:SetShowGrenade(true)
			self:SetShowPin(true)
		end)
	end, 0.6 },
	["attack2"] = { "lowthrow", 1.5, false, false, function(self)
		--local tr = self:GetEyeTrace()
		--self:Tie(tr)
		if CLIENT then return end
		self:Throw(300, self.SpoonTime or CurTime(),nil,Vector(0,4,-6),Angle(40,0,0))
		self.InThrowing = false
		self.ReadyToThrow = false
		self.IsLowThrow = false
		self.SpoonTime = false
		self.Spoon = true
		timer.Simple(0.6,function()
			if not IsValid(self) then return end
			self.count = self.count - 1
			if self.count < 1 then
				if IsValid(self:GetOwner()) and self:GetOwner():IsPlayer() then
					self:GetOwner():SelectWeapon("weapon_hands_sh")
				end
				self:Remove()
			end

			self:PlayAnim("idle")
			self:SetShowSpoon(true)
			self:SetShowGrenade(true)
			self:SetShowPin(true)
		end)
	end, 0.6 },
	["pullbackhigh"] = {"pullbackhigh", 1.8, false, false, function(self) 
		self:SetShowPin(false)
		--self:PlayAnim("attack")
		self.ReadyToThrow = true
	end,0.6},
	["pullbacklow"] = {"pullbacklow", 1.6, false, false, function(self) 
		--self:PlayAnim("attack2")
		self:SetShowPin(false)
		self.IsLowThrow = true
		self.ReadyToThrow = true
	end,0.6},
	["trapplace"] = {"pullbacklow", 1.8, false, false, function(self)
		self.ReadyToTrap = true
	end},
	["idle"] = {"draw", 1, false,false,function(self)
	end}
}

SWEP.HoldPos = Vector(2,0.2,-1.5)
SWEP.HoldAng = Angle(0,0,0)
SWEP.NoTrap = true

SWEP.ViewBobCamBase = "ValveBiped.Bip01_R_UpperArm"
SWEP.ViewBobCamBone = "ValveBiped.Bip01_R_Hand"
SWEP.ViewPunchDiv = 50

SWEP.CallbackTimeAdjust = 5

SWEP.traceLen = 5

function SWEP:PrimaryAttack()
if self.ReadyToThrow or self.CoolDown > CurTime() or self:GetNWBool("PlacedTrap", false) then return end

	local owner = self:GetOwner()
	if not hg.CanUseLeftHand(owner) or not hg.CanUseRightHand(owner) then return end

	self.CoolDown = CurTime() + 2
	self:PlayAnim("pullbackhigh")
	self.Thrower = self:GetOwner()

	self.TrappingRN = false
	self.ReadyToTrap = false
	self:SetNWBool("PlacedTrap", false)
end

function SWEP:PlayAnim(anim,time,cycling,callbackFuncName,reverse,sendtoclient)
    if SERVER then
        sendtoclient = true
        net.Start("melee_attack2")
            local netTbl = {
                anim = anim,
                time = time,
                cycling = cycling,
                callback = callbackFuncName,
                reverse = reverse
            }
            net.WriteTable(netTbl) 
            net.WriteEntity(self)
            net.WriteBool(sendtoclient)
        net.SendPVS(self:GetPos())

        local tAnim = self.AnimList[anim] or {}
        --self:GetWM():SetSequence(tAnim[1] or anim)
        --self.animtime = CurTime() + ( time or tAnim[2] or 1)
        self.seq = tAnim and tAnim[1] or anim
        self.anim = anim
        self.animspeed = time or tAnim[2] or 1
        --self.cycling = cycling or (tAnim[3] ~= nil and tAnim[3])
        --self.reverseanim = reverse or (tAnim[4] ~= nil and tAnim[4])

        if self[callbackFuncName] or tAnim[5] then
            local timerAnim = self.animspeed - (tAnim[6] or self.CallbackTimeAdjust or 0)
            self.CallbackTime = CurTime() + timerAnim
            self.callback = self[callbackFuncName] or tAnim[5]
            
            hook.Add("Think","AnimCallback"..self:EntIndex(), function()
                if IsValid(self) and IsValid(self:GetOwner()) and self.CallbackTime < CurTime() then
                    hook.Remove("Think","AnimCallback"..self:EntIndex())
                    self.callback(self)
                end
            end)
        end

    return end
    if not IsValid(self:GetWM()) or not IsValid(self:GetOwner()) or self:GetOwner():GetActiveWeapon() ~= self then
		self.tries = self.tries - 1
		if self.tries > 0 then
			timer.Simple(0.01,function()
                if not IsValid(self) then return end
				self:PlayAnim(anim,time,cycling,callback,reverse)
			end)
		end
		return
	end
    self.tries = 10

    local mdl = self:GetWM()
    if mdl:GetModel() ~= self.WorldModelReal then mdl:SetModel(self.WorldModelReal) end
    local tAnim = self.AnimList[anim] or {}
    self.seq = tAnim and tAnim[1] or anim
    self.anim = anim
    mdl:SetSequence(tAnim[1] or anim)
    self.animtime = CurTime() + ( time or tAnim[2] or 1)
    self.animspeed = time or tAnim[2] or 1
    self.cycling = cycling or (tAnim[3] ~= nil and tAnim[3])
    self.reverseanim = reverse or (tAnim[4] ~= nil and tAnim[4])
    if self[callbackFuncName] or tAnim[5] then
        self.callback = self[callbackFuncName] or tAnim[5]
    end

    if self.AnimsEvents and self.AnimsEvents[self.seq] then
		local Time = self.animspeed
		for k,v in pairs(self.AnimsEvents[self.seq]) do
			self.VM_TimerEvents = self.VM_TimerEvents or {}

			local TimerName = "VM_Events_ZC-Base" .. self:EntIndex() .. self.seq .. k
			local TimerID = #self.VM_TimerEvents + 1
			local seq = self.seq

			timer.Create(TimerName, Time * k, 1, function()
				if not IsValid(self) then return end
				if seq != self.seq then self:VM_RemoveAllEvents() end
				v(self, mdl)
				self.VM_TimerEvents[TimerID] = nil
			end)

			self.VM_TimerEvents[TimerID] = TimerName
		end
	end
end

SWEP.ItemsBones = {
	["Grenade"] = {87,89,88},
	["Spoon"] = {},
	["Pin"] = {90},
}


SWEP.CoolDown = 0