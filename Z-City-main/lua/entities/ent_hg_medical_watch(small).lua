AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Медицинские часы (малые)"
ENT.Author = "1nazuma"
ENT.Category = "Снаряжение 1nazuma (ZCity)"
ENT.Spawnable = true
ENT.AdminSpawnable = true

-- 世界模型：使用你提供的 w 模
ENT.Model = "models/models/genomecodex_prop.mdl"
ENT.IconOverride = "vgui/icons/ent_re7_genomecodex.png"

function ENT:Initialize()
    self:SetModel(self.Model)
    
    if SERVER then
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:Wake()
        end
    end
end

function ENT:Use(activator, caller)
    if not IsValid(activator) or not activator:IsPlayer() then return end
    
    local inv = activator:GetNetVar("Inventory", {})
    inv["Weapons"] = inv["Weapons"] or {}
    
    if inv["Weapons"]["hg_medical_smallwatch"] or inv["Weapons"]["hg_medical_watch"] then
        activator:ChatPrint("У вас уже есть медицинские часы.")
        return
    end
    
    inv["Weapons"]["hg_medical_smallwatch"] = true
    activator:SetNetVar("Inventory", inv)
    activator:SetNWBool("MedicalSmallWatchEquipped", true)
    
    activator:EmitSound("items/ammo_pickup.wav", 60, 120)
    
    if SERVER then
        self:Remove()
    end
end