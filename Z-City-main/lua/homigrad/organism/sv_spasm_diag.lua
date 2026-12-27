-- Spasm diagnostics. Prints, at death time, whether the spasm hooks survive and
-- what BrainfuckStart will see. Enable with: developer 1
-- Remove this file once the cause is found.

if not SERVER then return end

local function dev()
	local c = GetConVar("developer")
	return c and c:GetInt() >= 1
end

local function log(msg)
	if dev() then MsgN("[spasm-diag] " .. msg) end
end

hook.Add("PostPlayerDeath", "hg_spasm_diag_death", function(ply)
	if not dev() then return end

	local hooks = hook.GetTable()
	local startHook = hooks["RagdollDeath"] and hooks["RagdollDeath"]["BrainfuckStart"]
	local thinkHook = hooks["Org Think"] and hooks["Org Think"]["BrainfuckThink"]

	local rag = ply:GetNWEntity("RagdollDeath")
	if not IsValid(rag) then rag = ply.FakeRagdoll end

	log(string.format("death ply=%s rag=%s BrainfuckStart=%s BrainfuckThink=%s",
		tostring(ply), tostring(rag),
		startHook and "PRESENT" or "MISSING",
		thinkHook and "PRESENT" or "MISSING"))

	local org = ply.organism
	if not org then log("no organism on player") return end

	log(string.format("org brain=%s skull=%s headDmgstack=%s noHead=%s",
		tostring(org.brain), tostring(org.skull),
		tostring(org.dmgstack and org.dmgstack[HITGROUP_HEAD] and org.dmgstack[HITGROUP_HEAD][1]),
		tostring(org.noHead)))

	if IsValid(rag) then
		log("rag noHead=" .. tostring(rag.noHead))
	end
end)

-- Reports once, after every homigrad file has been included, which spasm hooks
-- are registered. This is the moment the disable list in sv_brainfuckv2 fires.
hook.Add("HomigradRun", "hg_spasm_diag_hooks", function()
	if not dev() then return end
	local hooks = hook.GetTable()
	for _, pair in ipairs({
		{"RagdollDeath", "BrainfuckStart"},
		{"RagdollDeath", "BrainfuckV2"},
		{"Org Think", "BrainfuckThink"},
		{"Org Think", "BrainfuckV2"},
		{"Должен ли вставать", "BrainfuckFencing"},
	}) do
		local present = hooks[pair[1]] and hooks[pair[1]][pair[2]]
		log(string.format("after load: %s/%s = %s", pair[1], pair[2], present and "PRESENT" or "MISSING"))
	end
	log("hg.applySpasm = " .. tostring(hg.applySpasm))
end)
