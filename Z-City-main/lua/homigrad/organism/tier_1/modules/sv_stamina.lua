
local min, max, Round = math.min, math.max, math.Round
local AIM_DRAIN = 6
local ARM_MAX, ARM_AIM_DRAIN, ARM_FIRE_DRAIN, ARM_REGEN = 450, 5, 3.5, 15
local ARM_HIP_FIRE_DRAIN = 4
local ARM_WAIT_REF = 0.1
local ARM_SHOT_CAP = ARM_MAX * 0.15
local arms_gone_phrases = {
	"ВСЁ.. РУКИ УЖЕ НЕ ДЕРЖАТ!",
	"ЧЁРТ, РУКИ НЕ ДЕРЖАТ... ОРУЖИЕ ВЫПАДАЕТ!",
	"Я БОЛЬШЕ НЕ МОГУ ДЕРЖАТЬ... РУКИ УЖЕ НЕ СЛУШАЮТСЯ!",
}
local arm_class_mul = {
	["Оружие — пистолеты"] = 0.8,
	["Оружие — пистолеты-пулемёты"] = 1.4,
	["Оружие — карабины"] = 1.3,
	["Оружие — штурмовые винтовки"] = 1.5,
	["Оружие — снайперские винтовки"] = 1.6,
	["Оружие — дробовики"] = 1.6,
	["Оружие — пулемёты"] = 1.9,
	["Оружие — гранатомёты"] = 1.7,
}
local arm_hold_classes = {["Оружие — ближний бой"] = true, ["Оружие — взрывчатка"] = true}
local arm_caliber_mul = {
	{"12.7", 1.7}, {"14.5", 1.7}, {"20mm", 1.7}, {".50", 1.7},
	{".338", 1.5}, {"7.62x51", 1.4}, {"7.62x54", 1.4},
	{".366", 1.3}, {"gauge", 1.3}, {"23x75", 1.3},
	{"5.56", 1.2}, {"5.45", 1.2}, {"7.62x39", 1.2}, {"9x39", 1.2},
}
local arm_fire_caliber_mul = {
	{"12.7", 1.7}, {"14.5", 1.7}, {"20mm", 1.7}, {".50", 1.7},
	{".338", 1.5}, {"7.62x51", 1.4}, {"7.62x54", 1.4},
	{".366", 1.3}, {"gauge", 1.3}, {"23x75", 1.3},
	{"5.56", 1.2}, {"5.45", 1.2}, {"7.62x39", 1.2}, {"9x39", 1.2},
}
local function skillMul(owner, key)
	local mods = IsValid(owner) and owner.skillMods
	return mods and mods[key] or 1
end

local function armDrainMul(wep, caliberTable, aim)
	local mul = arm_class_mul[wep.Category] or 1.1
	local ammo = wep.Primary and wep.Primary.Ammo or ""
	for _, entry in ipairs(caliberTable) do
		if string.find(ammo, entry[1], 1, true) then
			mul = mul * entry[2]
			break
		end
	end
	local weightMul = aim and math.Clamp((wep.weight or 3) / 3, 0.2, 1.6) or math.Clamp(1 + ((wep.weight or 1) - 3) * 0.05, 0.8, 1.6)
	return mul * weightMul * math.Clamp(1 / (wep.Ergonomics or 1), 0.7, 1.5) * skillMul(wep:GetOwner(), "armDrain")
end

local function armDropWeapon(owner, wep)
	if not IsValid(owner) or not IsValid(wep) or wep:GetClass() == "weapon_hands_sh" then return end
	if owner:GetActiveWeapon() ~= wep then return end
	owner:DropWeapon(wep)
end

local function armShotCost(wep, aiming)
	local base = aiming and ARM_FIRE_DRAIN or ARM_HIP_FIRE_DRAIN
	local cost = base * math.sqrt((wep.Primary.Wait or 0.1) * ARM_WAIT_REF) * armDrainMul(wep, arm_fire_caliber_mul)
	return min(cost, ARM_SHOT_CAP)
end

hook.Add("EntityFireBullets", "hg-arm-shot", function(wep)
	if not ishgweapon(wep) or arm_hold_classes[wep.Category] then return end
	local owner = wep:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() or not owner.organism then return end
	if owner.armShotTime == CurTime() then return end
	owner.armShotTime = CurTime()
	local arm = owner.organism.armstamina
	if not arm then return end
	local wasHolding = arm[1] > 0
	local aiming = owner:KeyDown(IN_ATTACK2)
	arm[1] = max(arm[1] - armShotCost(wep, aiming), 0)
	if wasHolding and arm[1] <= 0 then
		owner:Notify(arms_gone_phrases[math.random(#arms_gone_phrases)], 2, "armsgone", 2, nil, nil)
		timer.Simple(0, function() armDropWeapon(owner, wep) end)
	end
end)

local hg_organism_stamina_sprint_mul = CreateConVar("hg_organism_stamina_sprint_mul","1",{FCVAR_ARCHIVE,FCVAR_NOTIFY,FCVAR_NEVER_AS_STRING},"Множитель расхода выносливости при спринте",0,10)
--local Organism = hg.organism
hg.organism.module.stamina = {}
local module = hg.organism.module.stamina
module[1] = function(org)
	org.adrenaline = 0
	org.adrenalineAdd = 0
	org.adrenalineStorage = 5

	org.stamina = {
		range = 60 * 4,
		regen = 1,
		sub = 0,
		subadd = 0,
		weight = 0,
		max = 60 * 4,
	}

	org.energy = 0

	org.hemotransfusionshock = 0

	org.stamina[1] = org.stamina.range
	org.armstamina = {ARM_MAX, max = ARM_MAX, sub = 0, regen = 0}
	local owner = org.owner
	org.moveMaxSpeed = IsValid(owner) and owner:IsPlayer() and owner:GetMaxSpeed() or 250
end

local hg_infstamina = CreateConVar("hg_infstamina", "0", FCVAR_ARCHIVE + FCVAR_NOTIFY, "Переключить бесконечную выносливость (тратится только от других эффектов организма, не от бега/атак)", 0, 1)
module[2] = function(owner, org, timeValue)
	local stamina = org.stamina
	
	local painfrommoving = (stamina.sub * (org.chest))//(stamina.sub * ((org.jaw == 1 and 1 or 0) + org.chest + (org.jawdislocation and 1 or 0)))
	//org.painadd = org.painadd + painfrommoving * timeValue * 5

	if painfrommoving > 0 then
		//org.owner:Notify("Нужно меньше двигаться...", 30, "painfrommoving", 0, nil, Color(255, 0, 0))
	
		if (org.jaw == 1) or org.jawdislocation then
			//org.owner:Notify("При каждом движении сильно болит челюсть.", 60, "painfromjaw", 0, nil, Color(255, 210, 210))
		end

		if (org.chest > 0.25) then
			//org.owner:Notify("Дышать больно. Что-то не так с рёбрами.", 60, "painfromribs", 0, nil, Color(255, 210, 210))
		end
	end

	stamina.sub = 0
	local velLen = 0
	if owner:IsPlayer() then
		local wep = owner:GetActiveWeapon()
		local walk = owner:KeyDown(IN_FORWARD) or owner:KeyDown(IN_BACK) or owner:KeyDown(IN_MOVELEFT) or owner:KeyDown(IN_MOVERIGHT)
		velLen = max(min(owner:GetVelocity():Length(), org.moveMaxSpeed), 0) / (owner:GetRunSpeed() / hg_organism_stamina_sprint_mul:GetFloat())-- / ((IsValid(wep) and wep ~= NULL and wep:GetClass() == "weapon_hands_sh" and owner:KeyDown(IN_WALK)) and 1.3 or 0.58))
		--print(velLen)
		if (owner:OnGround() or owner:WaterLevel() >= 2) and walk and not owner:InVehicle() and owner:IsSprinting() and (org.stamina[1] > 20 or org.adrenaline > 0) then
			stamina.sub = (owner:WaterLevel() >= 2 and 2 or 1) * (velLen ^ 0.5)
		end
	end

	if org.superfighter then
		org.stamina.subadd = org.stamina.subadd / 4
	end

	if org.chest > 0.3 then
		org.lungsL[2] = math.min(org.lungsL[2] + stamina.sub / 200 * org.chest, 1)
		org.lungsR[2] = math.min(org.lungsR[2] + stamina.sub / 200 * org.chest, 1)
	end

	stamina.sub = stamina.sub + stamina.subadd + (org.painkiller > 1.6 and (stamina[1] > 10 and 0.8 or 0) or 0) + (org.analgesia > 1.7 and (stamina[1] > 10 and 2 or 0) or 0)
	stamina.sub = stamina.sub * (owner.StaminaExhaustMul or 1) * skillMul(owner, "runDrain")
	stamina.sub = stamina.sub / (1 + org.berserk)
	
	if org.o2[1] < 10 then
		stamina.sub = 0
	end

	stamina.subadd = 0
	stamina.weight = owner:IsPlayer() and math.Clamp((1 / hg.CalculateWeight(owner, 250 * skillMul(owner, "carryWeight"))) - 1,0,1) or 0
	local muffed = owner.armors and owner.armors["face"] == "mask2"
	stamina.sub = stamina.sub + stamina.sub * stamina.weight * (muffed and 2 or 1)
	org.hungry = org.hungry or 0
	stamina.max = (org.superfighter and 2 or 1) * ((stamina.range * (1 - (org.pneumothorax) / 2) + org.adrenaline * 20 ) * math.max(1 - org.hemotransfusionshock,0.2)) * math.max(1 - (org.hungry/100),0.65)
	stamina[1] = max(stamina[1] - stamina.sub * timeValue * 20 * (2 - (org.o2[1] / org.o2.range)), 0)

	local aiming = owner:IsPlayer() and ishgweapon(owner:GetActiveWeapon()) and owner:KeyDown(IN_ATTACK2) and owner:GetActiveWeapon():HasAttachment("sight", "optic")
	if aiming then
		stamina[1] = max(stamina[1] - AIM_DRAIN * skillMul(owner, "aimDrain") * (1 + stamina.weight) * timeValue, 0)
	end

	local wep = owner:IsPlayer() and owner:GetActiveWeapon() or nil
	local armFiring = ishgweapon(wep) and owner:KeyDown(IN_ATTACK) and arm_hold_classes[wep.Category]
	local armAiming = owner:IsPlayer() and ishgweapon(owner:GetActiveWeapon()) and owner:KeyDown(IN_ATTACK2)
	local armBusy = owner:IsPlayer() and ishgweapon(wep) and (owner:KeyDown(IN_ATTACK) or owner:KeyDown(IN_ATTACK2))
	local arm = org.armstamina
	arm.max = ARM_MAX * skillMul(owner, "armMax")
	arm.sub = 0
	arm.regen = 0
	if armBusy then
		local activeWep = owner:GetActiveWeapon()
		arm.sub = (armAiming and ARM_AIM_DRAIN * armDrainMul(activeWep, arm_caliber_mul, true) or 0) + (armFiring and ARM_FIRE_DRAIN * armDrainMul(activeWep, arm_caliber_mul) or 0)
		local wasHolding = arm[1] > 0
		arm[1] = max(arm[1] - arm.sub * timeValue, 0)
		if wasHolding and arm[1] <= 0 and owner:IsPlayer() then
			owner:Notify(arms_gone_phrases[math.random(#arms_gone_phrases)], 2, "armsgone", 2, nil, nil)
			armDropWeapon(owner, wep)
		end
	else
		arm.regen = ARM_REGEN
		arm[1] = min(arm[1] + ARM_REGEN * timeValue, arm.max)
	end
	//org.o2[1] = org.o2[1] - min(stamina.sub * timeValue, org.o2.regen * timeValue)
	
	//local old = stamina[1]
	stamina[1] = min(stamina[1] + (aiming and 0 or stamina.regen) * timeValue * 8 * 2 * math.max(org.stamina[1] / org.stamina.max, 0.2) ^ 0.5 * (org.noradrenaline / 2 + 1) * (org.o2[1] / org.o2.range) * (org.adrenaline / 16 + 1) * (org.satiety/700 + 1) * ((owner:IsPlayer() and owner:Crouching() and velLen < 0.1) and 1.1 or 1) * (org.holdingbreath and 0 or 1) * (org.lungsfunction and 1 or 0), stamina.max)

	-- local painfrommoving = (stamina[1] < 150 and 1 or 0) * (stamina[1] - old) * (org.chest)
	-- org.painadd = org.painadd + painfrommoving * timeValue * 5

	if org.nextAdrenalineRegen and org.nextAdrenalineRegen < CurTime() then
		org.adrenalineStorage = math.Approach(org.adrenalineStorage, 5, timeValue / 60 * (org.satiety * 0.01 + 1))
	end

	-- if painfrommoving > 0 then
	-- 	if (org.chest > 0.25) then
	-- 		org.owner:Notify("Breathing is painful. Something is wrong with my ribs.", 60, "painfromribs", 0, nil, Color(255, 210, 210))
	-- 	end
	-- end

	if hg_infstamina:GetBool() then
		stamina.sub = 0
		stamina[1] = stamina.max
	end

	if stamina[1] <= 0 then
		if not org.staminaZero and owner:IsPlayer() and org.adrenaline <= 0 then hg.Fake(owner) end
		org.staminaZero = true
	else
		org.staminaZero = false
	end
end

function hg.organism.AddNaturalAdrenaline(org, fAmount)
	if org.adrenalineStorage == 0 then return end
	if fAmount < 0 then return end
	
	local amt = math.min(org.adrenalineStorage, fAmount)
	org.adrenaline = math.min(org.adrenaline + amt, 5)
	org.adrenalineStorage = org.adrenalineStorage - amt
	org.nextAdrenalineRegen = CurTime() + 30
end

local entMeta = FindMetaTable("Entity")

function entMeta:AddNaturalAdrenaline(fAmount)
	local org = self.organism

	if !org then return end

	hg.organism.AddNaturalAdrenaline(org, fAmount)
end

local vecZero = Vector(0, 0, 0)
hook.Add("FinishMove", "!homigrad-organism", function(ply, move)
	local vel = move:GetFinalJumpVelocity()

	if !ply.organism then return end

	if vel ~= vecZero then ply.organism.stamina[1] = max(ply.organism.stamina[1] - ply:GetJumpPower() / 10,0) end
	ply.organism.moveMaxSpeed = move:GetMaxSpeed()
end)