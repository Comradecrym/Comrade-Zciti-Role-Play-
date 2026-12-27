--[[
    KICK DOORS DOWN  (v2 - realistic overhaul)

    Kick open LOCKED doors with your foot. Works like the Z-City battering ram and
    sledgehammer (every solid hit can burst the door through hgBlastThatDoor), but a
    kick is a much weaker tool, so it depends on HOW you kick:

      * (Optional, kickdoors_aim 1) Aim at the LOCK / HANDLE on the latch side.
        By default it doesn't matter where on the door you hit.
      * Every kick wears the door down. A normal door gives way after 1 or 2 kicks
        (random per door). Metal has to be worn down slowly.
      * Broken / dislocated legs kick weaker (and hurt). Being tired does NOT matter.
      * Duct-taped and nailed doors are tougher. Metal doors are close to unkickable.
      * (Optional, kickdoors_pain 1) A failed kick bounces you back and hurts your foot.

    Usage:
      * Face a locked door and run   kickdoor   (bind it: bind g kickdoor)
      * Z-City: the normal kick key / hg_kick works too when you face a locked door
]]

-- ============================================================
--  EDIT THESE LINES TO CHANGE WHAT THE CHARACTER SAYS
-- ============================================================
local LINES_FIRST = {       -- first kick on a door
    "Откройте дверь!",
    "Откройте!",
    "Ладно, отойдите...",
    "Надеюсь, никого нет дома.",
    "Дверь заперта, придётся сделать это по-трудному.",
}

local LINES_FAIL = {        -- kick that landed but didn't break it
    "Ну давай уже, поддайся!",
    "Эта штука крепкая.",
    "Ух, ещё раз!",
    "Ну ДАВАЙ!",
    "Ещё один, и должно получиться...",
}

local LINES_BREAK = {       -- kick that broke it
    "Есть!",
    "Наконец-то!",
    "Вот и всё.",
    "Дверь выбита!",
    "Знал, что когда-нибудь поддастся.",
}

local LINES_OFFTARGET = {   -- poorly placed kick (hinge side / too high / too low)
    "Не то место. Бей у замка.",
    "Слишком близко к петлям...",
    "Нужно бить прямо у ручки.",
    "Почти ничего не дало.",
}

local LINES_GIVING = {      -- the door just took a big step toward breaking
    "Слышу, как трещит дерево.",
    "Начинает поддаваться!",
    "Косяк крошится...",
    "Сдвигается, чувствую.",
}

local LINES_TIRED = {       -- kicker is exhausted
    "Ноги горят...",
    "Не могу вложить в удар силу.",
    "Нужно перевести дух.",
}

local LINES_METAL = {       -- kicking a metal door
    "Это сталь. Бесполезно.",
    "Ой! Это же цельный металл!",
    "Так я сломаю себе ногу.",
}

local LINES_LEG = {         -- kicking on an injured leg
    "Нога этого не выдержит.",
    "Ох, моя нога...",
    "Больно наступать.",
}
-- ============================================================

local DOOR_CLASSES = {
    prop_door_rotating = true,
    func_door_rotating = true,
}

if CLIENT then
    -- Instant on-screen line (no typewriter, no queue). A new line REPLACES the old
    -- one, so lines never stack up or lag behind the kicks.
    local SHOW_TIME = 1.6   -- seconds on screen
    local FADE_TIME = 0.4   -- fade-out at the end

    local text, untilT = "", 0
    net.Receive("KickDoors_Say", function()
        text = net.ReadString()
        untilT = CurTime() + SHOW_TIME
    end)

    hook.Add("HUDPaint", "KickDoors_Text", function()
        local left = untilT - CurTime()
        if left <= 0 then return end
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() then return end

        local a = math.Clamp(left / FADE_TIME, 0, 1) * 255
        local font = (istable(hg) and hg.notificationFont) or "Trebuchet24"
        draw.SimpleTextOutlined(text, font, ScrW() / 2, ScrH() * 0.72,
            Color(255, 235, 215, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, a))
    end)
    return
end

------------------------------------------------------------------
-- SERVER
------------------------------------------------------------------
util.AddNetworkString("KickDoors_Say")

local cv_range  = CreateConVar("kickdoors_range", "80", FCVAR_ARCHIVE, "Насколько далеко можно дотянуться пинком до двери.")
local cv_cool   = CreateConVar("kickdoors_cooldown", "1.0", FCVAR_ARCHIVE, "Минимальное число секунд между пинками.")
local cv_level  = CreateConVar("kickdoors_soundlevel", "110", FCVAR_ARCHIVE, "Громкость (уровень в дБ) звуков пинка и выламывания двери.")
local cv_hp     = CreateConVar("kickdoors_hp", "55", FCVAR_ARCHIVE, "Прочность обычной двери. Больше = нужно больше пинков.")
local cv_damage = CreateConVar("kickdoors_damage", "32", FCVAR_ARCHIVE, "Урон, который наносит двери сильный точный пинок.")
local cv_pain   = CreateConVar("kickdoors_pain", "0", FCVAR_ARCHIVE, "1 = пинки, не ломающие дверь, отбрасывают тебя назад и ранят ногу.")
local cv_aim    = CreateConVar("kickdoors_aim", "0", FCVAR_ARCHIVE, "1 = важно, куда попал по двери (лучше всего в сторону ручки/защёлки). 0 = любой удар считается одинаково.")
local cv_stam   = CreateConVar("kickdoors_stamina", "4", FCVAR_ARCHIVE, "Сколько выносливости/дыхания стоит пинок (обычный пинок в Z-City стоит 20). 0 = бесплатно.")
local cv_metal  = CreateConVar("kickdoors_metal", "0.05", FCVAR_ARCHIVE, "Множитель урона по металлическим дверям. 0 = металлические двери нельзя выбить.")
local cv_debug  = CreateConVar("kickdoors_debug", "0", FCVAR_ARCHIVE, "1 = выводить в консоль пинающего качество удара, урон и прочность двери.")

local LOCK_HEIGHT = 38      -- roughly where the lock / handle sits above the bottom of the door

local function Pick(list) return list[math.random(#list)] end

-- Internal monologue: only the kicker sees it, never goes to the chat box.
local function Say(ply, text)
    net.Start("KickDoors_Say")
    net.WriteString(text)
    net.Send(ply)
end

local function IsLocked(door)
    return door:GetInternalVariable("m_bLocked") == true
end

-- already broken by us (or by a Z-City tool, which hides the door)
local function IsGone(door)
    return door.KD_Broken or door:GetNoDraw()
end

local function IsRagdolled(ply)
    if istable(hg) and isfunction(hg.GetCurrentCharacter) then
        local char = hg.GetCurrentCharacter(ply)
        return IsValid(char) and char:IsRagdoll()
    end
    return false
end

------------------------------------------------------------------
-- Finding and judging the door
------------------------------------------------------------------
local METAL_MATS = {}
if MAT_METAL then METAL_MATS[MAT_METAL] = true end
if MAT_GRATE then METAL_MATS[MAT_GRATE] = true end
if MAT_VENT  then METAL_MATS[MAT_VENT]  = true end

local function IsMetalDoor(door, info)
    if METAL_MATS[info.mat] then return true end

    if util.GetSurfacePropName and info.prop then
        local name = string.lower(util.GetSurfacePropName(info.prop) or "")
        if string.find(name, "metal", 1, true) then return true end
    end

    local model = string.lower(door:GetModel() or "")
    return string.find(model, "metal", 1, true) ~= nil or string.find(model, "steel", 1, true) ~= nil
end

-- What is the player looking at, and where exactly on the door would the foot land?
local function FindDoor(ply)
    local start = ply:EyePos()
    local aim = ply:GetAimVector()
    local range = cv_range:GetFloat()

    local tr = util.TraceHull({
        start  = start,
        endpos = start + aim * range,
        filter = ply,
        mins   = Vector(-6, -6, -6),
        maxs   = Vector(6, 6, 6),
        mask   = MASK_SOLID,
    })

    local door = tr.Entity
    if not (IsValid(door) and DOOR_CLASSES[door:GetClass()]) then return end

    -- the hull only tells us which door; a thin line tells us where the crosshair is on it
    local line = util.TraceLine({
        start  = start,
        endpos = start + aim * (range + 10),
        filter = ply,
        mask   = MASK_SOLID,
    })
    if IsValid(line.Entity) and line.Entity == door then tr = line end

    return {
        door = door,
        pos  = tr.HitPos,
        mat  = tr.MatType,
        prop = tr.SurfaceProps,
    }
end

-- 0.3 .. ~1.15. A kick lands best beside the lock, on the latch side, at handle height.
local function StrikeQuality(door, pos)
    local mins, maxs = door:OBBMins(), door:OBBMaxs()
    local size = maxs - mins
    local lp = door:WorldToLocal(pos)

    -- height above the bottom of the door
    local h = lp.z - mins.z
    local hgt = math.Clamp(1 - math.max(math.abs(h - LOCK_HEIGHT) - 14, 0) / 60, 0.55, 1)

    -- position across the door: hinge edge is the pivot (the entity origin)
    local axis = (size.x > size.y) and "x" or "y"
    local lo, hi, c, span = mins[axis], maxs[axis], lp[axis], size[axis]
    local t
    if math.abs(lo) < span * 0.2 then
        t = (c - lo) / span          -- hinge is at the low end
    elseif math.abs(hi) < span * 0.2 then
        t = (hi - c) / span          -- hinge is at the high end
    end                              -- otherwise we can't tell, so don't judge it

    local lat = 1
    if t then lat = 0.55 + 0.6 * math.Clamp((t - 0.2) / 0.6, 0, 1) end

    return lat * hgt
end

-- How hard can this person kick right now?
local function KickerStats(ply)
    local fatigue, leg, legPain = 1, 1, 0
    local org = ply.organism

    if istable(org) then
        leg = org.legstrength or 1
        if (org.rleg or 0) >= 1 then                        -- broken leg
            leg, legPain = leg * 0.35, 20
        elseif org.rlegdislocation or (org.rleg or 0) >= 0.5 then   -- dislocated
            leg, legPain = leg * 0.6, 15
        end
    end

    return fatigue, leg, legPain
end

------------------------------------------------------------------
-- Sounds and effects
------------------------------------------------------------------
local function SwingSound(ply)
    ply:EmitSound("npc/zombie/claw_miss1.wav", math.max(cv_level:GetInt() - 25, 60), math.random(85, 100), 1)
end

local function HitSound(pos, power, metal)
    local lvl = cv_level:GetInt()
    local pitch = math.Clamp(100 - power * 15 + math.random(-5, 5), 60, 110)

    if metal then
        sound.Play("Canister.ImpactHard", pos, lvl + 5, math.random(55, 70), 1)
        sound.Play("physics/metal/metal_solid_impact_hard" .. math.random(1, 5) .. ".wav", pos, lvl, math.random(70, 90), 1)
    else
        sound.Play("physics/wood/wood_crate_impact_hard" .. math.random(1, 4) .. ".wav", pos, lvl + 10, math.random(75, 90), 1)
        sound.Play("physics/wood/wood_plank_impact_hard" .. math.random(1, 3) .. ".wav", pos, lvl + 10, math.random(70, 85), 1)
    end
    sound.Play("physics/body/body_medium_impact_hard" .. math.random(1, 6) .. ".wav", pos, lvl, math.random(70, 85), 1)
end

-- the door audibly weakening: first a crack, later real splintering
local function CrackSound(pos, stage)
    local lvl = math.max(cv_level:GetInt() - 20, 70)
    if stage == 1 then
        sound.Play("physics/wood/wood_plank_impact_hard" .. math.random(1, 3) .. ".wav", pos, lvl, math.random(60, 75), 1)
    else
        sound.Play("physics/wood/wood_furniture_break" .. math.random(1, 2) .. ".wav", pos, lvl, math.random(130, 150), 0.8)
    end
end

-- Door-break sounds. Z-City's hgBlastThatDoor plays its own, but only at a very low
-- volume (60), so this always plays a full-volume crash on top of it.
local function BreakSound(door)
    local pos, lvl = door:WorldSpaceCenter(), math.min(cv_level:GetInt() + 15, 140)
    sound.Play("physics/wood/wood_furniture_break" .. math.random(1, 2) .. ".wav", pos, lvl, math.random(90, 100), 1)
    sound.Play("physics/wood/wood_crate_impact_hard" .. math.random(1, 4) .. ".wav", pos, lvl, math.random(65, 80), 1)
    sound.Play("Wood_Crate.Break", pos, lvl, 100, 1)
end

------------------------------------------------------------------
-- Breaking the door
------------------------------------------------------------------

-- prop_door_rotating: flying copy that uses the door's own model/skin (identical look)
local function CreateFlyingDoor(door)
    local prop = ents.Create("prop_physics")
    if not IsValid(prop) then return end
    prop:SetModel(door:GetModel())
    prop:SetPos(door:GetPos())
    prop:SetAngles(door:GetAngles())
    prop:SetSkin(door:GetSkin())
    prop:SetMaterial(door:GetMaterial())
    prop:Spawn()
    prop:Activate()
    prop:SetCollisionGroup(COLLISION_GROUP_INTERACTIVE_DEBRIS) -- won't crush players or block the doorway
    return prop
end

-- func_door_rotating: a brush door can't be a physics prop, so the ACTUAL door is thrown
-- by moving it every tick (gravity, tip-over, spin) until it lands flat on the floor.
local flying = {}

local function ApplyFlight(f)
    local ang = Angle(f.base.p, f.base.y, f.base.r)
    ang:RotateAroundAxis(f.tip, f.theta)
    ang:RotateAroundAxis(Vector(0, 0, 1), f.yaw)
    local off = Vector(f.lc.x, f.lc.y, f.lc.z)
    off:Rotate(ang)
    f.door:SetAngles(ang)
    f.door:SetPos(f.center - off)
end

local function LaunchBrushDoor(door, dir, speed)
    local center = door:WorldSpaceCenter()
    local ext = door:OBBMaxs() - door:OBBMins()
    flying[door] = {
        door    = door,
        center  = center,
        lc      = door:WorldToLocal(center),
        base    = door:GetAngles(),
        vel     = dir * speed + Vector(0, 0, 100),
        tip     = Vector(0, 0, 1):Cross(dir),
        theta   = 0,
        rate    = 110,                      -- tip-over speed (deg/s)
        yaw     = 0,
        yawRate = math.Rand(-60, 60),
        half    = math.min(ext.x, ext.y) / 2 + 1,
        t0      = CurTime(),
        last    = CurTime(),
    }
end

hook.Add("Think", "KickDoors_Fly", function()
    if next(flying) == nil then return end
    local now = CurTime()
    for door, f in pairs(flying) do
        if not IsValid(door) then
            flying[door] = nil
        else
            local dt = math.min(now - f.last, 0.05)
            f.last = now

            f.vel.z = f.vel.z - 600 * dt
            f.theta = math.min(90, f.theta + f.rate * dt)
            f.yaw = f.yaw + f.yawRate * dt

            local new = f.center + f.vel * dt
            local tr = util.TraceLine({
                start  = f.center,
                endpos = new,
                filter = door,
                mask   = MASK_SOLID_BRUSHONLY,
            })

            local landed = false
            if tr.Hit then
                if tr.HitNormal.z > 0.6 then
                    f.center = tr.HitPos + Vector(0, 0, f.half)
                    landed = true
                else
                    f.vel.x, f.vel.y = 0, 0      -- hit a wall: drop straight down
                end
            else
                f.center = new
            end

            if landed or now - f.t0 > 3 then
                f.theta = 90                     -- lying flat
                ApplyFlight(f)
                sound.Play("Wood_Crate.ImpactHard", door:WorldSpaceCenter(), cv_level:GetInt(), math.random(70, 85), 1)
                flying[door] = nil
            else
                ApplyFlight(f)
            end
        end
    end
end)

-- strength: 0..1.5, how hard the finishing kick was
local function BreakDoor(door, ply, strength)
    door.KD_Broken = true

    -- tape / nails are gone along with the door
    door.LockedDoor, door.LockedDoorNail, door.LockedDoorMap = nil, nil, nil

    local dir = ply:GetAimVector()
    dir.z = math.Clamp(dir.z, -0.1, 0.25)   -- burst outward, never straight into the floor
    dir:Normalize()

    if isfunction(hgBlastThatDoor) then
        -- EXACTLY what the Z-City sledgehammer / battering ram do when they break a door:
        -- unlocks it, opens the area portals, plays the break sounds and leaves a real
        -- physics door you can grab and drag. A harder kick throws it a bit further.
        hgBlastThatDoor(door, dir * (60 + 60 * strength) + ply:GetVelocity())
        return
    end

    ----------------------------------------------------------------
    -- Fallback for servers WITHOUT Z-City (gentler)
    ----------------------------------------------------------------
    dir.z = 0
    dir:Normalize()

    local name = door:GetName()
    if name ~= "" then
        for _, portal in ipairs(ents.FindByClass("func_areaportal")) do
            if portal:GetInternalVariable("target") == name then
                portal:Fire("Open")
                portal:SetSaveValue("target", "")
            end
        end
    end

    door:Fire("Unlock")

    local speed = 240 + 60 * strength
    if door:GetClass() == "prop_door_rotating" then
        door:SetNoDraw(true)
        door:SetNotSolid(true)
        local prop = CreateFlyingDoor(door)
        if not IsValid(prop) then return end
        local phys = prop:GetPhysicsObject()
        if IsValid(phys) then
            phys:Wake()
            phys:SetVelocity(dir * speed + Vector(0, 0, 60))
            phys:AddAngleVelocity(Vector(0, 0, 1):Cross(dir) * 120)
        end
    else
        door:SetNotSolid(true)
        LaunchBrushDoor(door, dir, speed)
    end
end

-- other Z-City systems (hg_CanDestroyDoor) may veto breaking a door
local function CanBreak(door, ply)
    return hook.Run("hg_CanDestroyDoor", door, ply, door:WorldSpaceCenter(), 1, 1) ~= false
end

------------------------------------------------------------------
-- The kick itself
------------------------------------------------------------------
local function Impact(ply, token)
    if not IsValid(ply) or ply.KD_Token ~= token then return end
    if not ply:Alive() or IsRagdolled(ply) or not ply:IsOnGround() then return end

    -- use the door in front of you, or the one you started kicking if you drifted a bit
    local info = FindDoor(ply)
    if not info and IsValid(ply.KD_Door) and ply:EyePos():DistToSqr(ply.KD_Door:WorldSpaceCenter()) < (cv_range:GetFloat() + 60) ^ 2 then
        info = { door = ply.KD_Door, pos = ply.KD_Door:WorldSpaceCenter(), mat = MAT_WOOD, prop = nil }
    end
    if not info then return end
    local door = info.door
    if IsGone(door) or not IsLocked(door) then return end

    local metal = IsMetalDoor(door, info)
    local quality = cv_aim:GetBool() and StrikeQuality(door, info.pos) or 1
    local fatigue, leg, legPain = KickerStats(ply)

    -- a bit of forward momentum helps (you can't sprint-kick, but you can walk into it)
    local aim2d = ply:GetAimVector()
    aim2d.z = 0
    aim2d:Normalize()
    local closing = math.max(ply:GetVelocity():Dot(aim2d), 0)
    local momentum = 1 + math.Clamp(closing / 200, 0, 1) * 0.25

    local berserk = (isfunction(ply.IsBerserk) and ply:IsBerserk()) and 1.5 or 1

    local power = quality * fatigue * leg * momentum * berserk

    -- reinforcement
    local mult = 1
    if metal then mult = mult * cv_metal:GetFloat() end
    if (door.LockedDoor or 0) > 0 then mult = mult * 0.8 end   -- duct tape
    if door.LockedDoorNail then mult = mult * 0.4 end          -- nailed shut

    local dmg = cv_damage:GetFloat() * power * mult

    door.KD_Max   = door.KD_Max or math.max(cv_hp:GetFloat(), 1)
    door.KD_HP    = door.KD_HP or door.KD_Max
    door.KD_Kicks = (door.KD_Kicks or 0) + 1
    door.KD_Need  = door.KD_Need or math.random(1, 2)   -- this door gives on kick 1 or kick 2

    local before = door.KD_HP / door.KD_Max
    door.KD_HP = door.KD_HP - dmg

    -- break: a normal door gives way after 1 or 2 kicks (decided at random per door).
    -- Metal doors instead have to be worn down by durability, which is very slow.
    local allowed = CanBreak(door, ply)
    local broke = false
    if allowed then
        if metal then
            broke = door.KD_HP <= 0
        else
            broke = door.KD_Kicks >= door.KD_Need
        end
    else
        door.KD_HP = math.max(door.KD_HP, 1)
    end

    local after = math.max(door.KD_HP, 0) / door.KD_Max

    if cv_debug:GetBool() then
        ply:PrintMessage(HUD_PRINTCONSOLE, string.format(
            "[kickdoors] quality %.2f  fatigue %.2f  leg %.2f  power %.2f  dmg %.1f  door %.0f%% -> %.0f%%  %s%s",
            quality, fatigue, leg, power, dmg, before * 100, after * 100,
            metal and "МЕТАЛЛ " or "", broke and "BROKE" or ""))
    end

    local org = ply.organism

    HitSound(info.pos, power, metal)      -- the thud plays on EVERY kick, including the last

    if broke then
        BreakSound(door)
        ply:ViewPunch(Angle(-5, math.Rand(-1.5, 1.5), 0))
        BreakDoor(door, ply, math.Clamp(power, 0, 1.5))
        if cv_pain:GetBool() and legPain > 0 and istable(org) then
            org.painadd = (org.painadd or 0) + legPain
        end
        Say(ply, Pick(LINES_BREAK))
        return
    end

    -- ---- the door held ----
    local stage = 0
    if not metal then
        stage = 1                                   -- first of two kicks: you hear it crack
    else
        if before > 0.66 and after <= 0.66 then stage = 1 end
        if before > 0.33 and after <= 0.33 then stage = 2 end
    end
    if stage > 0 then CrackSound(info.pos, stage) end

    ply:ViewPunch(Angle(metal and -8 or -4, math.Rand(-1, 1), 0))

    if cv_pain:GetBool() then
        -- the door pushes back
        local flat = ply:GetAimVector()
        flat.z = 0
        flat:Normalize()
        ply:SetVelocity(flat * -(metal and 200 or 110))

        if istable(org) then
            local pain = (metal and 20 or (2 + 5 * (1 - math.min(quality, 1)))) + legPain
            org.painadd = (org.painadd or 0) + pain
            if istable(org.stamina) then
                org.stamina.subadd = (org.stamina.subadd or 0) + (metal and 5 or 0)
            end
        end
    end

    if legPain > 0 then
        Say(ply, Pick(LINES_LEG))
    elseif metal then
        Say(ply, Pick(LINES_METAL))
    elseif stage > 0 then
        Say(ply, Pick(LINES_GIVING))
    elseif quality < 0.6 then
        Say(ply, Pick(LINES_OFFTARGET))
    elseif fatigue < 0.7 then
        Say(ply, Pick(LINES_TIRED))
    elseif door.KD_Kicks == 1 then
        Say(ply, Pick(LINES_FIRST))
    else
        Say(ply, Pick(LINES_FAIL))
    end
end

-- Returns true if the kick was handled (i.e. a locked door was in front of the player)
local function TryKick(ply)
    if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return false end
    if IsRagdolled(ply) then return false end

    local info = FindDoor(ply)
    if not info or IsGone(info.door) or not IsLocked(info.door) then return false end

    -- from here on the kick is ours, even if it's on cooldown
    local now = CurTime()
    if (ply.KD_Next or 0) > now or (ply.InLegKick or 0) > now then return true end
    if not ply:IsOnGround() or ply:IsSprinting() then return true end

    local zcity = isfunction(ply.PlayCustomAnims)

    -- barely any stamina cost, and being tired doesn't slow the kick down
    local org = ply.organism
    local cost = cv_stam:GetFloat()
    if cost > 0 and istable(org) and istable(org.stamina) then
        org.stamina.subadd = (org.stamina.subadd or 0) + cost / (org.superfighter and 2 or 1)
    end
    local speed  = 1.2
    local adjust = 0.2
    local busy   = math.max(speed - adjust, cv_cool:GetFloat())
    ply.KD_Next = now + busy

    local delay = 0.3
    if zcity then
        -- Z-City's leg kick animation; the foot lands 33% of the way through it (~0.4s)
        local anim = (ply:KeyDown(IN_DUCK) or ply:Crouching()) and "kick_pistol_base_crouch" or "kick_pistol_base"
        pcall(ply.PlayCustomAnims, ply, anim, true, speed, true, adjust, {})

        -- lock movement for the kick, exactly like a normal Z-City kick
        ply.InLegKick = now + speed - adjust
        ply:SetNWFloat("InLegKick", ply.InLegKick)

        ply:EmitSound("player/clothes_generic_foley_0" .. math.random(1, 5) .. ".wav", 65)
        delay = 0.33 * speed
    end

    SwingSound(ply)

    -- a timer is used instead of an animation callback so the impact can't be skipped
    local token = (ply.KD_Token or 0) + 1
    ply.KD_Token = token
    ply.KD_Door = info.door
    timer.Simple(delay, function() Impact(ply, token) end)
    return true
end

concommand.Add("kickdoor", function(ply)
    if not IsValid(ply) then return end
    if not TryKick(ply) then
        ply:PrintMessage(HUD_PRINTCENTER, "Смотрите на запертую дверь, чтобы выбить её.")
    end
end)

-- Z-City / Homigrad: take over the normal kick when facing a locked door
hook.Add("PlayerCanLegAttack", "KickDoors_ZCity", function(ply)
    if TryKick(ply) then return false end
end)

-- a player who dies mid-kick doesn't land it
hook.Add("PlayerDeath", "KickDoors_Cancel", function(ply)
    ply.KD_Token = (ply.KD_Token or 0) + 1
end)

-- broken doors can't be used while they're gone
hook.Add("PlayerUse", "KickDoors_BlockBroken", function(ply, ent)
    if IsValid(ent) and ent.KD_Broken then return false end
end)
