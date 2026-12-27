
SWEP.Base = "homigrad_base"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.PrintName = "OICW"
SWEP.Author = "Universal Union"
SWEP.Instructions = "OICW — газоотводная штурмовая винтовка, изначально разработанная Heckler & Koch, позднее принятая и модифицированная Universal Union в XX веке.\n\nСкорострельность 850 выстрелов в минуту."
SWEP.Category = "Оружие — штурмовые винтовки"
SWEP.Slot = 2
SWEP.SlotPos = 10
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/zcity/w_hk416.mdl"
SWEP.WorldModelFake = "models/weapons/rtb/oicw.mdl" -- Контент инсурги https://steamcommunity.com/sharedfiles/filedetails/?id=3437590840 
SWEP.FakePos = Vector(-6.5, 3, 6.0)
SWEP.FakeAng = Angle(0, 0, 0)
--PrintBones(Entity(1):GetActiveWeapon():GetWM())
SWEP.AttachmentPos = Vector(5,3.2,-22.05)
SWEP.AttachmentAng = Angle(0,0,0)
SWEP.FakeAttachment = "1"
//SWEP.MagIndex = 53
//MagazineSwap
--Entity(1):GetActiveWeapon():GetWM():SetSubMaterial(0,"NULL")

SWEP.CanEpicRun = false
SWEP.EpicRunPos = Vector(0,11,1)
SWEP.FakeEjectBrassATT = "2"

SWEP.FakeReloadSounds = {
	[0.15] = "weapons/tfa_ins2_sr25_eft/m14_magrelease.wav",
	[0.2] = "weapons/arccw_ud/m16/magout_empty.ogg",
	[0.27] = "arccw_uc/common/magpouch.ogg",
	[0.6] = "weapons/m4a1/m4a1_magain.wav",
	[0.75] = "weapons/m4a1/m4a1_hit.wav",
}

SWEP.FakeEmptyReloadSounds = {
	[0.15] = "weapons/tfa_ins2_sr25_eft/m14_magrelease.wav",
	[0.2] = "weapons/arccw_ud/m16/magout_empty.ogg",
	[0.27] = "arccw_uc/common/magpouch.ogg",
	[0.5] = "weapons/m4a1/m4a1_magain.wav",
	[0.65] = "weapons/m4a1/m4a1_hit.wav",
	[0.85] = "weapons/arccw_ud/mini14/chamber.ogg",
}
SWEP.MagModel = "models/weapons/arc9/darsu_eft/mods/mag_stanag_fn_mk16_std_556x45_30.mdl"

SWEP.lmagpos = Vector(0,0,0)
SWEP.lmagang = Angle(0,0,0)
SWEP.lmagpos2 = Vector(0,-3.0,0.8)
SWEP.lmagang2 = Angle(-180,0,90)

local vector_full = Vector(1,1,1)
local vecPochtiZero = Vector(0.01,0.01,0.01)
if CLIENT then
	SWEP.FakeReloadEvents = {
		[0.22] = function( self, timeMul )
				hg.CreateMag( self, Vector(0,0,0), nil, true )
				hg.WMSetBoneScale(self, 39, vecPochtiZero)
				hg.WMSetBoneScale(self, 40, vecPochtiZero)
		end,
		[0.3] = function( self, timeMul )
				hg.WMSetBoneScale(self, 39, vector_full)
				hg.WMSetBoneScale(self, 40, vector_full)
		end,
	}
end
SWEP.AnimList = {
	["idle"] = "idle_sights",
	["reload"] = "reload",
	["reload_empty"] = "reload_empty",
}

SWEP.WepSelectIcon2 = Material("vgui/hud/tfa_hl2_oicw")
SWEP.IconOverride = "vgui/hud/tfa_hl2_oicw"

SWEP.CustomShell = "556x45"
SWEP.EjectPos = Vector(4.7,-21.5,7.2)
SWEP.EjectAng = Angle(-0,-80,0)
SWEP.ShockMultiplier = 3
SWEP.FakeViewBobBone = "ValveBiped.Bip01_R_Hand"
SWEP.FakeViewBobBaseBone = "ValveBiped.Bip01_R_UpperArm"

SWEP.weight = 5.5
SWEP.ScrappersSlot = "Primary"
SWEP.weaponInvCategory = 1
SWEP.Primary.ClipSize = 30
SWEP.Primary.DefaultClip = 30
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "5.56x45 mm"
SWEP.Primary.Cone = 0
SWEP.Primary.Damage = 50
SWEP.Primary.Spread = 0
SWEP.Primary.Force = 50

SWEP.Primary.Sound = {"weapons/arccw_ud/m16/fire-300-04.ogg", 75, 90, 100, 2}
SWEP.Primary.SoundEmpty = {"zcitysnd/sound/weapons/mk18/handling/mk18_empty.wav", 75, 105, 110, CHAN_WEAPON, 2}
SWEP.DistSound = "zcitysnd/sound/weapons/mk18/mk18_dist.wav"
SWEP.Primary.Wait = 0.065

SWEP.availableAttachments = {
	barrel = {
		[1] = {"supressor2", Vector(0,0,0), {}},
		[2] = {"supressor8", Vector(1.5,-0.55,-0.2), {}},
		["mount"] = Vector(-3.55,0.5,0.24),
	},
}


SWEP.ReloadTime = 5
SWEP.ReloadSoundes = {
	"none",
	"none",
	"pwb2/weapons/m4a1/ru-556 clip out 1.wav",
	"none",
	"none",
	"pwb2/weapons/m4a1/ru-556 clip in 2.wav",
	"none",
	"none",
	"pwb2/weapons/m4a1/ru-556 bolt back.wav",
	"pwb2/weapons/m4a1/ru-556 bolt forward.wav",
	"none",
	"none",
	"none",
	"none"
}

SWEP.FakeMagDropBone = 39

SWEP.HoldType = "rpg"
SWEP.ZoomPos = Vector(-1, -1.3288, 4.8319)

--local to head
SWEP.RHPos = Vector(2,-7,3.5)
SWEP.RHAng = Angle(0,0,90)
--local to rh
SWEP.LHPos = Vector(12.5,2.2,-4)
SWEP.LHAng = Angle(-110,-180,0)

SWEP.WorldPos = Vector(-2, -1.5, -2)
SWEP.WorldAng = Angle(0, 0, 0)

function SWEP:AnimationPost()
	self:BoneSet("l_finger0", Vector(0, 0, 0), Angle(-5, -11, 40))
	self:BoneSet("l_finger02", Vector(0, 0, 0), Angle(0, 15, 0))
end

SWEP.LocalMuzzlePos = Vector(29.8,-1.35,-1.2)
SWEP.LocalMuzzleAng = Angle(-0.12,0.12,0)
SWEP.WeaponEyeAngles = Angle(0,0,0.002)

SWEP.attPos = Vector(7, 7.7, 8.5)
SWEP.attAng = Angle(90, 0, 0)


SWEP.Ergonomics = 0.77
SWEP.holsteredPos = Vector(6.5, 6, -4)
SWEP.holsteredAng = Angle(210, 0, 180)

SWEP.UseCustomWorldModel = true
SWEP.RecoilMul = 0.5

function SWEP:DrawPost()
	local wep = self:GetWeaponEntity()
	if CLIENT and IsValid(wep) then
		self.shooanim = LerpFT(0.4,self.shooanim or 0,(self:Clip1() > 0 or self.reload) and 0 or 3)
		wep:ManipulateBonePosition(41,Vector(1.3*self.shooanim ,0 ,0 ),false)
	end
end

function SWEP:ModelCreated(model)
	if CLIENT and self:GetWM() and not isbool(self:GetWM()) then
		hg.WMSetBoneScale(self, 44, vector_origin)
		hg.WMSetBoneScale(self, 45, vector_origin)
		self:GetWM():SetSubMaterial(2,"effects/arc9/rt")
	end
end
SWEP.localScopePos = Vector(-0,0,6)
SWEP.scopemat = Material("decals/scope.png")
SWEP.mat = Material("effects/arc9/rt")
SWEP.perekrestie = Material("hud/scopes/uc_nvis_reticle2.png", "smooth")
SWEP.scope_blackout = 1100
SWEP.ZoomFOV = 20
SWEP.rot = 0
SWEP.FOVMin = 15
SWEP.FOVMax = 35
SWEP.perekrestieSize = true
SWEP.blackoutsize = 3600
SWEP.sizeperekrestie = 2600
SWEP.dort = true
SWEP.scopedef = true
SWEP.IsThermal = true
if CLIENT then
--пизжу и тд
if not CLIENT then return end

local cfg = {
    ct  = 60,
    mh  = 0.05,
    fps = 21,
    pxr = 96, 
}

tmod = 1

local pal = {
    [1] = { 
        bm = Color(50, 60, 45, 255),
        ba = Color(0, 5, 0, 140),
        tg = Color(255, 255, 255, 255),
        vh = Color(200, 200, 200, 220)
    },
    [2] = { 
        bm = Color(20, 30, 120, 255),
        ba = Color(10, 10, 50, 150),
        tg = Color(255, 80, 0, 255),
        vh = Color(150, 150, 0, 255)
    }
}

local bdy = {}

local function gbh(t)
    return 1.0 - math.Clamp((CurTime() - t) / cfg.ct, 0, 1)
end

local function rgd(e)
    if IsValid(e) then bdy[e] = CurTime() end
end

local lcl = 0
local function cln()
    if CurTime() - lcl < 5 then return end
    lcl = CurTime()
    for e, t in pairs(bdy) do
        if not IsValid(e) or gbh(t) <= 0 then
            bdy[e] = nil
        end
    end
end

hook.Add("PostPlayerDeath", "t_dth", function(p) rgd(p) end)

hook.Add("OnEntityCreated", "t_rag", function(e)
    timer.Simple(0, function()
        if not IsValid(e) or e:GetClass() ~= "prop_ragdoll" then return end
        for _, n in ipairs(ents.FindInSphere(e:GetPos(), 100)) do
            if IsValid(n) and n:IsNPC() and not n:Alive() then
                bdy[e] = bdy[n] or CurTime()
                return
            end
        end
        bdy[e] = CurTime()
    end)
end)

local function geh(e)
    if not IsValid(e) then return 0 end
    if e:IsPlayer() then
        if e:Alive() then return 1.0 end
        local t = bdy[e]
        if t then local h = gbh(t); return h > cfg.mh and h or 0 end
        return 0
    end
    if e:GetClass() == "prop_ragdoll" then
        for _, p in player.Iterator() do
            if IsValid(p.FakeRagdoll) and p.FakeRagdoll == e and p:Alive() then return 1.0 end
        end
        local t = bdy[e]
        if t then local h = gbh(t); return h > cfg.mh and h or 0 end
        return 0
    end
    if e:IsNPC() then
        if e:Alive() then return 1.0 end
        local t = bdy[e]
        if not t then bdy[e] = CurTime(); return 1.0 end
        local h = gbh(t); return h > cfg.mh and h or 0
    end
    if e:IsVehicle() then return -1 end
    return 0
end

local cch = {}
local cfr = -1
local function gtr()
    local f = FrameNumber()
    if f == cfr then return cch end
    cfr = f
    cch = {}
    cln()
    for _, e in ipairs(ents.GetAll()) do
        local h = geh(e)
        if h ~= 0 then cch[#cch + 1] = {e = e, h = h} end
    end
    return cch
end

local mat_wt = CreateMaterial("t_mat_wt", "UnlitGeneric", {
    ["$basetexture"] = "color/white",
    ["$vertexalpha"] = 1,
    ["$vertexcolor"] = 1,
})

local rsz = 512


local rtl = GetRenderTargetEx("t_rtl_v4", rsz, rsz, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE, bit.bor(1, 256), 0, IMAGE_FORMAT_BGRA8888)
local mlg = CreateMaterial("t_mlg_v4", "UnlitGeneric", { ["$basetexture"] = "t_rtl_v4", ["$ignorez"] = 1, ["$nocull"] = 1 })


local rsm = GetRenderTargetEx("t_rsm_v4", rsz, rsz, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE, bit.bor(1, 256), 0, IMAGE_FORMAT_BGRA8888)
local msm = CreateMaterial("t_msm_v4", "UnlitGeneric", { ["$basetexture"] = "t_rsm_v4", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1, ["$ignorez"] = 1, ["$nocull"] = 1 })


local rtc = GetRenderTargetEx("t_rtc_v4", rsz, rsz, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE, bit.bor(1, 256), 0, IMAGE_FORMAT_BGRA8888)
local mtc = CreateMaterial("t_mtc_v4", "UnlitGeneric", { ["$basetexture"] = "t_rtc_v4", ["$ignorez"] = 1, ["$nocull"] = 1 })


local rtp = GetRenderTargetEx("t_rtp_v4", cfg.pxr, cfg.pxr, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE, bit.bor(1, 256), 0, IMAGE_FORMAT_BGRA8888)
local mtp = CreateMaterial("t_mtp_v4", "UnlitGeneric", { ["$basetexture"] = "t_rtp_v4", ["$ignorez"] = 1, ["$nocull"] = 1 })

local function ita()
    if not RENDERING_SCOPE then return false end
    local w = RENDERING_SCOPE
    if not IsValid(w) then return false end
    local s, a = w:HasAttachment("sight", "optic")
    --if not s or not a then return false end
	if type(a) == "table" and a.isThermal then return true end
   if wep:GetClass() == "weapon_xm29oicw" then return true
end
end

local lpr = 0
hook.Add("Think", "t_swp", function()
    if input.IsKeyDown(KEY_PAD_5) then
        if CurTime() - lpr > 0.3 then 
            lpr = CurTime()
            tmod = (tmod % #pal) + 1
            surface.PlaySound("arc9_eft_shared/weapon_light_switcher1.ogg")
        end
    end
end)

local nlf = 0

hook.Add("PostDrawOpaqueRenderables", "t_stn", function(d, s)
    if not ita() then return end
    if s then return end
    local tgs = gtr()
    if #tgs == 0 then return end
    render.SetStencilWriteMask(0xFF)
    render.SetStencilTestMask(0xFF)
    render.SetStencilReferenceValue(0)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_KEEP)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.SetBlend(0)
    render.OverrideDepthEnable(true, false)
    for _, t in ipairs(tgs) do
        if IsValid(t.e) then
            render.SetStencilReferenceValue(t.h > 0 and 1 or 2)
            t.e:DrawModel()
        end
    end
    render.OverrideDepthEnable(false, false)
    render.SetBlend(1)
    render.SetStencilEnable(false)
end)

hook.Add("PostDrawTranslucentRenderables", "t_eff", function(d, s)
    if not ita() then return end
    if s then return end
    local p = pal[tmod]
    
    cam.Start2D()
        render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD)
        surface.SetDrawColor(p.bm)
        surface.SetMaterial(mat_wt)
        surface.DrawRect(0, 0, rsz, rsz)
        render.OverrideBlend(false)
        
        render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
        surface.SetDrawColor(p.ba)
        surface.SetMaterial(mat_wt)
        surface.DrawRect(0, 0, rsz, rsz)
        render.OverrideBlend(false)
        
        render.SetStencilEnable(true)
        render.SetStencilWriteMask(0xFF)
        render.SetStencilTestMask(0xFF)
        render.SetStencilPassOperation(STENCIL_KEEP)
        render.SetStencilFailOperation(STENCIL_KEEP)
        render.SetStencilZFailOperation(STENCIL_KEEP)
        
        render.SetStencilReferenceValue(1)
        render.SetStencilCompareFunction(STENCIL_EQUAL)
        surface.SetDrawColor(p.tg)
        surface.SetMaterial(mat_wt)
        surface.DrawRect(0, 0, rsz, rsz)
        
        render.SetStencilReferenceValue(2)
        render.SetStencilCompareFunction(STENCIL_EQUAL)
        surface.SetDrawColor(p.vh)
        surface.SetMaterial(mat_wt)
        surface.DrawRect(0, 0, rsz, rsz)
        render.SetStencilEnable(false)

        
        render.CopyRenderTargetToTexture(rtc)
    cam.End2D()

    
    render.PushRenderTarget(rtp)
    cam.Start2D()
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mtc)
        surface.DrawTexturedRect(0, 0, cfg.pxr, cfg.pxr)
    cam.End2D()
    render.PopRenderTarget()

    cam.Start2D()
        
        render.PushFilterMag(TEXFILTER.POINT)
        render.PushFilterMin(TEXFILTER.POINT)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mtp)
        surface.DrawTexturedRect(0, 0, rsz, rsz)
        render.PopFilterMin()
        render.PopFilterMag()

        
        surface.SetDrawColor(255, 255, 255, 136)
        surface.SetMaterial(msm)
        surface.DrawTexturedRect(0, 0, rsz, rsz)
        render.CopyRenderTargetToTexture(rsm)

       
        if CurTime() >= nlf then
            nlf = CurTime() + (1 / cfg.fps)
            render.CopyRenderTargetToTexture(rtl)
        else
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(mlg)
            surface.DrawTexturedRect(0, 0, rsz, rsz)
        end
    cam.End2D()
end)

ThermalScope = ThermalScope or {}
function ThermalScope.Draw(s)
end
ThermalScope.Draw(self)
end


-- RELOAD ANIM SR25/AR15
SWEP.ReloadAnimLH = {
	Vector(0,0,0),
	Vector(-2,1,-6),
	Vector(-2,2,-6),
	Vector(-2,2,-6),
	Vector(2,7,-10),
	Vector(-15,5,-25),
	Vector(-15,15,-25),
	Vector(-5,15,-25),
	Vector(-2,4,-6),
	Vector(-2,2,-6),
	Vector(-2,2,-6),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
}

SWEP.ReloadAnimRH = {
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	"fastreload",
	Vector(-3,1,-3),
	Vector(-3,2,-3),
	Vector(-3,3,-3),
	Vector(-9,3,-3),
	Vector(-9,3,-3),
	Vector(0,3,-3),
	"reloadend",
	Vector(0,0,0),
	Vector(0,0,0),
}

SWEP.ReloadAnimLHAng = {
	Angle(0,0,0),
	Angle(-60,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(0,0,0),
	Angle(0,0,0),
	Angle(0,0,0),
	Angle(0,0,0),
	Angle(0,0,0),
}

SWEP.ReloadAnimRHAng = {
	Angle(0,0,0),
}

SWEP.ReloadAnimWepAng = {
	Angle(0,0,0),
	Angle(-15,25,-15),
	Angle(-15,25,-25),
	Angle(5,28,-25),
	Angle(5,25,-25),
	Angle(1,24,-22),
	Angle(2,25,-21),
	Angle(-5,24,-22),
	Angle(1,25,-21),
	Angle(0,24,-22),
	Angle(1,25,-32),
	Angle(-5,24,-25),
	Angle(0,25,-26),
	Angle(0,0,2),
	Angle(0,0,0),
}

SWEP.ReloadSlideAnim = {
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	4,
	4,
	4,
	0,
	0,
	0,
	0
}
-- Inspect Assault

SWEP.InspectAnimLH = {
	Vector(0,0,0)
}
SWEP.InspectAnimLHAng = {
	Angle(0,0,0)
}
SWEP.InspectAnimRH = {
	Vector(0,0,0)
}
SWEP.InspectAnimRHAng = {
	Angle(0,0,0)
}
SWEP.InspectAnimWepAng = {
	Angle(0,0,0),
	Angle(15,15,15),
	Angle(15,15,24),
	Angle(15,15,24),
	Angle(15,15,24),
	Angle(15,7,24),
	Angle(10,3,-5),
	Angle(2,3,-15),
	Angle(0,4,-22),
	Angle(0,3,-45),
	Angle(0,3,-45),
	Angle(0,-2,-2),
	Angle(0,0,0)
}