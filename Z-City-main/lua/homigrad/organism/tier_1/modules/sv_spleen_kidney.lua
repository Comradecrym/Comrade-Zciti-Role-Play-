local SPLEEN_BLEED = 25
local SPLEEN_PAIN = 0.8
local KIDNEY_TOX_GAIN = 0.02
local KIDNEY_TOX_DECAY = 0.002
local KIDNEY_PAIN = 0.5
local KIDNEY_DISORIENT = 4
local PAIN_CAP = 100
local STOMACH_TO_SPLEEN = 0.4
local STOMACH_TO_KIDNEY = 0.15

local function addDamage(org, key, amount)
	org[key] = math.Round(math.min((org[key] or 0) + amount, 1), 3)
end

hook.Add("Org Clear", "ZC_SpleenKidney", function(org)
	org.spleen = 0
	org.kidney = 0
	org.kidneyTox = 0
end)

hook.Add("HomigradRun", "ZC_SpleenKidneyRoute", function()
	local list = hg.organism.input_list
	local stomach = list.stomach
	list.stomach = function(org, bone, dmg, dmgInfo)
		local result = stomach(org, bone, dmg, dmgInfo)
		if dmg > 0 then
			addDamage(org, "spleen", dmg * STOMACH_TO_SPLEEN * math.Rand(0, 2))
			addDamage(org, "kidney", dmg * STOMACH_TO_KIDNEY * math.Rand(0, 2))
		end
		return result
	end
end)

hook.Add("Org Think", "ZC_SpleenKidney", function(owner, org, timeValue)
	if not org.alive then return end

	local spleen = org.spleen or 0
	if spleen > 0 then
		org.blood = math.max(org.blood - spleen * SPLEEN_BLEED * timeValue, 1)
		org.avgpain = math.min((org.avgpain or 0) + spleen * SPLEEN_PAIN * timeValue, PAIN_CAP)
	end

	local kidney = org.kidney or 0
	org.kidneyTox = math.Clamp((org.kidneyTox or 0) + kidney * KIDNEY_TOX_GAIN * timeValue - KIDNEY_TOX_DECAY * timeValue, 0, 1)
	if org.kidneyTox > 0 then
		org.disorientation = math.max(org.disorientation or 0, org.kidneyTox * KIDNEY_DISORIENT)
		org.avgpain = math.min((org.avgpain or 0) + kidney * KIDNEY_PAIN * timeValue, PAIN_CAP)
	end
end)
