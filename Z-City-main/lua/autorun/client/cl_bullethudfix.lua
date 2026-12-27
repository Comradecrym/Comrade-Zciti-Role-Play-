if SERVER then return end

local function NormalizeAmmo(ammo)
    if not ammo then return "" end
    local s = tostring(ammo):lower()
    s = s:gsub("\208\165", "x"):gsub("\209\133", "x"):gsub("\195\151", "x"):gsub("%*", "x")
    s = s:gsub("[%s%.,_%-']", "")
    s = s:gsub("mm", "")
    return s
end

local P = "ammoicons/bullets/"

local EXACT = {
    ["20"] = P.."musket.png",
    ["9"] = P.."9x19.png",
    ["10"] = P.."10x25.png",
    ["22"] = P.."22lr.png",
    ["38"] = P.."357mag.png",
    ["40"] = P.."40sw.png",
    ["44"] = P.."44mag.png",
    ["45"] = P.."45acp.png",
    ["243"] = P.."243win.png",
    ["410"] = P.."410bore.png",
    ["454"] = P.."454casull.png",
    ["pistol"] = P.."9x19.png",
    ["alyxgun"] = P.."9x19.png",
    ["smg1"] = P.."46x30.png",
    ["ar2"] = P.."556x45.png",
    ["sniperround"] = P.."338lapua.png",
    ["sniperpenetratedround"] = P.."338lapua.png",
}

local SILENT = {
    ["none"] = true,
    ["metaldebris"] = true,
    ["blood"] = true,
}

local RULES = {
    {"410bore", P.."410bore.png"},
    {"410gauge", P.."410bore.png"},
    {"410ga", P.."410bore.png"},
    {"12/70", P.."gauge1270.png"},
    {"12/76", P.."gauge1270.png"},
    {"12x76", P.."gauge1270.png"},
    {"12x70", P.."gauge1270.png"},
    {"12g", P.."gauge1270.png"},
    {"1270", P.."gauge1270.png"},
    {"16/70", P.."gauge1270.png"},
    {"16g", P.."gauge1270.png"},
    {"20/70", P.."gauge1270.png"},
    {"2070", P.."gauge1270.png"},
    {"20g", P.."gauge1270.png"},
    {"gauge", P.."gauge1270.png"},
    {"buck", P.."gauge1270.png"},
    {"23x75", P.."23x75.png"},
    {"sh10", P.."23x75.png"},
    {"145x114", P.."145x114.png"},
    {"b32", P.."145x114.png"},
    {"bztm", P.."145x114.png"},
    {"18x45", P.."18x45.png"},
    {"traumatic", P.."18x45.png"},
    {"9pak", P.."9mm_pak.png"},
    {"pak", P.."9mm_pak.png"},
    {"blank", P.."9mm_pak.png"},
    {"40x46", P.."40x46.png"},
    {"m406", P.."40x46.png"},
    {"hedp", P.."40x46.png"},
    {"m433", P.."40x46.png"},
    {"m381", P.."40x46.png"},
    {"40x53", P.."40x46.png"},
    {"40grenade", P.."40x46.png"},
    {"40gl", P.."40x46.png"},
    {"grenade", P.."grenade.png"},
    {"vog", P.."grenade.png"},
    {"rpg", P.."grenade.png"},
    {"30x29", P.."grenade.png"},
    {"ags30", P.."grenade.png"},
    {"ags17", P.."grenade.png"},
    {"rocket", P.."grenade.png"},
    {"missile", P.."grenade.png"},
    {"pg7", P.."grenade.png"},
    {"og7", P.."grenade.png"},
    {"tbg7", P.."grenade.png"},
    {"rshg", P.."grenade.png"},
    {"at4", P.."grenade.png"},
    {"m136", P.."grenade.png"},
    {"gustaf", P.."grenade.png"},
    {"84x246", P.."grenade.png"},
    {"panzerfaust", P.."grenade.png"},
    {"faust", P.."grenade.png"},
    {"panzerschreck", P.."grenade.png"},
    {"schreck", P.."grenade.png"},
    {"43x30", P.."grenade.png"},
    {"gm94", P.."grenade.png"},
    {"kastet", P.."grenade.png"},
    {"snowball", P.."musket.png"},
    {"armature", P.."bolt.png"},
    {"crossbow", P.."bolt.png"},
    {"bolt", P.."bolt.png"},
    {"arrow", P.."bolt.png"},
    {"pulse", P.."pulse.png"},
    {"gauss", P.."pulse.png"},
    {"taser", P.."taser.png"},
    {"tranquilizer", P.."dart.png"},
    {"dart", P.."dart.png"},
    {"nails", P.."nails.png"},
    {"50bmg", P.."50bmg.png"},
    {"127x99", P.."50bmg.png"},
    {"bmg", P.."50bmg.png"},
    {"50cal", P.."50bmg.png"},
    {"127x108", P.."127x108.png"},
    {"50beowulf", P.."50beowulf.png"},
    {"127x42", P.."50beowulf.png"},
    {"127x55", P.."127x55.png"},
    {"ash12", P.."127x55.png"},
    {"300win", P.."300winmag.png"},
    {"300wm", P.."300winmag.png"},
    {"338", P.."338lapua.png"},
    {"408che", P.."338lapua.png"},
    {"lapua", P.."338lapua.png"},
    {"3006", P.."3006.png"},
    {"3030", P.."3030.png"},
    {"303", P.."303british.png"},
    {"792x57", P.."792x57.png"},
    {"93x64", P.."792x57.png"},
    {"93x62", P.."792x57.png"},
    {"93x74", P.."792x57.png"},
    {"8x57", P.."792x57.png"},
    {"8mauser", P.."792x57.png"},
    {"792x33", P.."792x33.png"},
    {"kurz", P.."792x33.png"},
    {"762x54", P.."762x54.png"},
    {"54r", P.."762x54.png"},
    {"mosin", P.."762x54.png"},
    {"762x51", P.."762x51.png"},
    {"762nato", P.."762x51.png"},
    {"308", P.."762x51.png"},
    {"762x38", P.."762x38r.png"},
    {"nagant", P.."762x38r.png"},
    {"300blk", P.."300blk.png"},
    {"300blackout", P.."300blk.png"},
    {"300aac", P.."300blk.png"},
    {"762x35", P.."300blk.png"},
    {"366tkm", P.."366tkm.png"},
    {"762x39", P.."762x39.png"},
    {"65creedmoor", P.."65creedmoor.png"},
    {"creedmoor", P.."65creedmoor.png"},
    {"65crm", P.."65creedmoor.png"},
    {"65x55", P.."65x55.png"},
    {"swedish", P.."65x55.png"},
    {"243win", P.."243win.png"},
    {"277fury", P.."277fury.png"},
    {"68x51", P.."277fury.png"},
    {"58x42", P.."58x42.png"},
    {"473x33", P.."473x33.png"},
    {"g11", P.."473x33.png"},
    {"30carbine", P.."30carbine.png"},
    {"4570", P.."4570.png"},
    {"556x45", P.."556x45.png"},
    {"556", P.."556x45.png"},
    {"223", P.."556x45.png"},
    {"545x39", P.."545x39.png"},
    {"545", P.."545x39.png"},
    {"9x39", P.."9x39.png"},
    {"vss", P.."9x39.png"},
    {"57x28", P.."57x28.png"},
    {"fn57", P.."57x28.png"},
    {"46x30", P.."46x30.png"},
    {"mp7", P.."46x30.png"},
    {"22lr", P.."22lr.png"},
    {"22long", P.."22lr.png"},
    {"22hornet", P.."22lr.png"},
    {"41short", P.."22lr.png"},
    {"41rimfire", P.."22lr.png"},
    {"56x15", P.."22lr.png"},
    {"357", P.."357mag.png"},
    {"38spec", P.."357mag.png"},
    {"38sw", P.."357mag.png"},
    {"38super", P.."357mag.png"},
    {"500s&w", P.."500sw.png"},
    {"500sw", P.."500sw.png"},
    {"454casull", P.."454casull.png"},
    {"44mag", P.."44mag.png"},
    {"44rem", P.."44mag.png"},
    {"44amp", P.."44mag.png"},
    {"44percussion", P.."44mag.png"},
    {"magnum", P.."44mag.png"},
    {"50ae", P.."50ae.png"},
    {"50action", P.."50ae.png"},
    {"actionexpress", P.."50ae.png"},
    {"45rubber", P.."45rubber.png"},
    {"45acp", P.."45acp.png"},
    {"45auto", P.."45acp.png"},
    {"1143x23", P.."45acp.png"},
    {"40sw", P.."40sw.png"},
    {"40s&w", P.."40sw.png"},
    {"10x25", P.."10x25.png"},
    {"10auto", P.."10x25.png"},
    {"10ao", P.."10x25.png"},
    {"765x17", P.."765x17.png"},
    {"32acp", P.."765x17.png"},
    {"32s&w", P.."765x17.png"},
    {"32sw", P.."765x17.png"},
    {"9x17", P.."9x17.png"},
    {"380acp", P.."9x17.png"},
    {"380auto", P.."9x17.png"},
    {"762x25", P.."762x25.png"},
    {"763x25", P.."762x25.png"},
    {"tokarev", P.."762x25.png"},
    {"9x21", P.."9x21g.png"},
    {"gyurza", P.."9x21g.png"},
    {"9x19", P.."9x19.png"},
    {"9luger", P.."9x19.png"},
    {"9para", P.."9x19.png"},
    {"9x23", P.."9x19.png"},
    {"9x25", P.."9x19.png"},
    {"9x18", P.."9x18.png"},
    {"makarov", P.."9x18.png"},
}

for _, rule in ipairs(RULES) do
    local alt = rule[1]:gsub("x", "")
    if alt ~= rule[1] then rule.alt = alt end
end

local DEFAULT_ICON = P.."low_caliber.png"

local materials = {}
local reportedUnknown = {}

local function FindIconPath(norm)
    if EXACT[norm] then return EXACT[norm] end
    for _, rule in ipairs(RULES) do
        if norm:find(rule[1], 1, true) then return rule[2] end
    end
    local compact = norm:gsub("x", "")
    for _, rule in ipairs(RULES) do
        if rule.alt and compact:find(rule.alt, 1, true) then return rule[2] end
    end
end

local function FallbackIcon(ammoType)
    local list = hg and hg.ammotypeshuy
    local t = list and list[tostring(ammoType)]
    local bs = t and t.BulletSettings
    if bs then
        if bs.NumBullet and bs.NumBullet > 1 then return P.."buck_caliber.png" end
        local ic = bs.Icon
        if ic and ic.GetName then
            local n = ic:GetName()
            if n:find("high_caliber", 1, true) then return P.."high_caliber.png" end
            if n:find("buck_caliber", 1, true) then return P.."buck_caliber.png" end
        end
    end
    return DEFAULT_ICON
end

local function GetIconMaterial(ammoType)
    local norm = NormalizeAmmo(ammoType)
    local path = FindIconPath(norm)

    if not path then
        path = FallbackIcon(ammoType)
        if norm ~= "" and not SILENT[norm] and not reportedUnknown[norm] then
            reportedUnknown[norm] = true
            print("[BulletHUD] неизвестный калибр: '" .. tostring(ammoType) ..
                  "' (нормализовано: '" .. norm .. "') - показана иконка по умолчанию. " ..
                  "Скинь эту строку, добавим иконку.")
        end
    end
    if not materials[path] then
        materials[path] = Material(path)
    end
    return materials[path]
end

local function PatchedDrawHUD(self)
    if not IsValid(self:GetOwner()) then return end

    local icon = GetIconMaterial(self.Primary.Ammo)
    local method = self.AmmoDrawMetod or "Default"
    if self.DrawAmmoMetods and self.DrawAmmoMetods[method] then
        self.DrawAmmoMetods[method](self, icon)
    end

    self.isscoping = false
    if self.attachments then
        for plc, att in pairs(self.attachments) do
            if not self:HasAttachment(plc) then continue end
            if hg.attachments[plc][att[1]].sightFunction then
                hg.attachments[plc][att[1]].sightFunction(self)
            end
        end
    end

    self:ChangeFOV()
    self:DrawHUDAdd()
    if self.dort then self:DoRT() end
    self.hudinspect = self.hudinspect or 0
end

local function PatchWeapon(wep)
    if not istable(wep) then return end
    if not wep.DrawAmmoMetods then return end 
    if wep.__CaliberIconPatched then return end
    wep.__CaliberIconPatched = true
    wep.DrawHUD = PatchedDrawHUD
end

local function PatchAll()
    PatchWeapon(weapons.GetStored("homigrad_base"))
    for _, wep in pairs(weapons.GetList()) do
        PatchWeapon(wep)
    end
end

hook.Add("InitPostEntity", "CaliberIcons_Apply", PatchAll)
timer.Simple(3, PatchAll)
timer.Create("CaliberIcons_Rescan", 10, 0, PatchAll)

concommand.Add("bullethud_debug", function()
    local w = LocalPlayer() and LocalPlayer():GetActiveWeapon()
    if not IsValid(w) then print("[BulletHUD] нет оружия в руках") return end
    print("[BulletHUD] class: " .. tostring(w:GetClass()))
    print("[BulletHUD] Base:  " .. tostring(w.Base))
    print("[BulletHUD] ammo:  " .. tostring(w.Primary and w.Primary.Ammo))
    local norm = NormalizeAmmo(w.Primary and w.Primary.Ammo)
    print("[BulletHUD] norm:  " .. norm)
    local path = FindIconPath(norm)
    if path then
        print("[BulletHUD] icon:  " .. path)
    else
        print("[BulletHUD] icon:  " .. FallbackIcon(w.Primary and w.Primary.Ammo) .. " (фолбэк)")
    end
end)

concommand.Add("bullethud_scan", function(ply, cmd, args)
    local all = args[1] == "all"
    local seen, n = {}, 0
    for _, w in ipairs(weapons.GetList()) do
        local full = weapons.Get(w.ClassName)
        local ammo = full and full.Primary and full.Primary.Ammo
        if ammo and ammo ~= "" and not seen[ammo] then
            seen[ammo] = true
            local norm = NormalizeAmmo(ammo)
            local path = FindIconPath(norm)
            if not path and not SILENT[norm] then
                n = n + 1
                print("[BulletHUD] '" .. ammo .. "' (" .. norm .. ") <- " .. w.ClassName)
            elseif all and path then
                print("[BulletHUD] '" .. ammo .. "' -> " .. path)
            end
        end
    end
    print("[BulletHUD] без иконки: " .. n)
end)
