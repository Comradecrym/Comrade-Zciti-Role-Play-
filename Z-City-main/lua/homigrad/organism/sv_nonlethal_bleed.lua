-- Non-lethal weapons must not open bleeding wounds.
--
-- sv_input.lua runs this hook right before AddWound and passes hook_info, which
-- carries the bleed amount. A taser deals DMG_SLASH and rubber rounds deal
-- DMG_CLUB, and both damage types are on the "creates a wound" list, so a stun
-- used to leave the victim bleeding like a gunshot.
--
-- These weapons still hurt and still stun, they just do not bleed.

if not SERVER then return end

-- Rubber / stun ammunition. Compare with RealAmmoType on the weapon.
local NONLETHAL_AMMO = {
    [".45rubber"] = true,
}

-- Weapons that stun rather than wound.
local NONLETHAL_WEAPONS = {
    ["weapon_taser"] = true,
}

local function isNonLethal(dmgInfo)
    local att = dmgInfo:GetAttacker()
    local inf = dmgInfo:GetInflictor()

    if IsValid(att) and NONLETHAL_WEAPONS[att:GetClass()] then return true end
    if IsValid(inf) and NONLETHAL_WEAPONS[inf:GetClass()] then return true end

    -- The inflictor is the weapon for bullet damage; fall back to the attacker's
    -- active weapon when it is not.
    local wep = IsValid(inf) and inf or (IsValid(att) and att.GetActiveWeapon and att:GetActiveWeapon())
    if IsValid(wep) then
        local ammo = wep.RealAmmoType
        if isstring(ammo) and NONLETHAL_AMMO[string.lower(ammo)] then
            return true
        end

        local types = wep.AmmoTypes
        if istable(types) then
            local primary = wep.Primary and wep.Primary.Ammo
            local entry = primary and types[primary]
            if istable(entry) and isstring(entry[1]) and NONLETHAL_AMMO[string.lower(entry[1])] then
                return true
            end
        end
    end

    return false
end

hook.Add("PreHomigradDamageBulletBleedAdd", "ZC_NoBleedFromNonLethal", function(ent, org, dmgInfo, hitgroup, harm, hitBoxs, inputHole, hook_info)
    if not hook_info then return end
    if not isNonLethal(dmgInfo) then return end

    hook_info.bleed = 0
    hook_info.restricted = true
end)

-- Same guard for the other path that adds a wound directly from damage type.
hook.Add("HomigradDamage", "ZC_NoBleedFromNonLethalDirect", function(ply, dmgInfo, hitgroup, ent, harm, hitBoxs, inputHole)
    -- nothing to do: the wound is already blocked above. Kept as a marker so the
    -- behaviour is easy to find if AddWound gains another call site.
end)
