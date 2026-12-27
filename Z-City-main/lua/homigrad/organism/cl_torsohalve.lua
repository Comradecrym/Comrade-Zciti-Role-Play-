-- Torso halve — client half of the effect.
--
-- Why this file exists: for prop_ragdoll, ManipulateBoneScale called on the
-- server does not reach the renderer. The rest of this codebase already proves
-- that — lua/homigrad/fake/cl_fake.lua hides the head with ManipulateBoneScale
-- from the client, every frame, exactly because the server-side call is not
-- enough on its own. The ported sv_torsohalve.lua only did it server-side, so the
-- two halves were physically separated but still *drew* as two complete bodies
-- piled on top of each other. That is what "it doesn't work" looked like.
--
-- This file mirrors the server's bone sets and hides the wrong half on the side
-- where it is actually visible.

local ZERO = Vector(0, 0, 0)
local SPINE2 = "ValveBiped.Bip01_Spine2"

-- Same recursion the server uses, so the two sides agree on what a "half" is.
local function CollectDescendants(ent, bone, out)
	out[bone] = true
	for _, child in ipairs(ent:GetChildBones(bone) or {}) do
		if not out[child] then
			CollectDescendants(ent, child, out)
		end
	end
	return out
end

local function ApplyHalfHide(ent)
	if not IsValid(ent) then return end
	if not ent.LookupBone or not ent.ManipulateBoneScale then return end

	local isLower = ent:GetNWBool("hgTorsoLower", false)
	local isSevered = ent:GetNWBool("hgTorsoSevered", false)
	if not isLower and not isSevered then return false end

	local spine2 = ent:LookupBone(SPINE2)
	if not spine2 then return false end

	local below = CollectDescendants(ent, spine2, {})

	-- Upper half keeps everything hanging off Spine2 and loses the pelvis, the
	-- spine and both legs. Lower half is the exact inverse, Spine2 included —
	-- that is what the server's BuildUpperHalf/BuildLowerHalf hide as well.
	for bone = 0, ent:GetBoneCount() - 1 do
		local keep
		if isLower then
			keep = not below[bone]
		else
			keep = below[bone] == true
		end

		if not keep then
			ent:ManipulateBoneScale(bone, ZERO)
		end
	end

	return true
end

-- Tracked set, so steady-state cost is proportional to severed bodies only.
local tracked = setmetatable({}, {__mode = "k"})
local nextSweep = 0

local function Sweep()
	for ent in pairs(tracked) do
		if not IsValid(ent) then
			tracked[ent] = nil
		elseif not ApplyHalfHide(ent) then
			-- Flags gone (respawn / entity reuse), stop tracking.
			tracked[ent] = nil
		end
	end
end

hook.Add("Think", "hg-torsohalve-cl-hide", function()
	local now = CurTime()
	if now < nextSweep then return end
	nextSweep = now + 0.25

	-- Pick up newly severed ragdolls. This is the only O(n) part and it runs
	-- four times a second, over ragdolls only.
	for _, ent in ipairs(ents.FindByClass("prop_ragdoll")) do
		if not tracked[ent] then
			if ent:GetNWBool("hgTorsoLower", false) or ent:GetNWBool("hgTorsoSevered", false) then
				tracked[ent] = true
				ApplyHalfHide(ent)
			end
		end
	end

	Sweep()
end)

-- Re-apply on the frame the ragdoll appears, so the first visible frame after
-- the blast is already correct rather than two whole bodies for 0.25 s.
hook.Add("OnEntityCreated", "hg-torsohalve-cl-watch", function(ent)
	if ent:GetClass() ~= "prop_ragdoll" then return end
	timer.Simple(0, function()
		if not IsValid(ent) then return end
		if ent:GetNWBool("hgTorsoLower", false) or ent:GetNWBool("hgTorsoSevered", false) then
			tracked[ent] = true
			ApplyHalfHide(ent)
		end
	end)
end)

concommand.Add("hg_torso_cl_debug", function()
	MsgN("[hg_torso][cl] tracked=" .. tostring(table.Count(tracked)))
	for ent in pairs(tracked) do
		MsgN(string.format("[hg_torso][cl]   %s lower=%s severed=%s",
			tostring(ent), tostring(ent:GetNWBool("hgTorsoLower", false)),
			tostring(ent:GetNWBool("hgTorsoSevered", false))))
	end
end, nil, "Показать отсечённые рэгдоллы, у которых этот клиент скрывает кости")
