local escapeText = {
	en = {
		working = "Working on handcuffs...\n%d s",
		cooldown = "Escape handcuffs\nCooldown: %d s",
		try = "Try to escape handcuffs\nTakes 8 seconds",
		key = "You have a handcuff key; use it to unlock the cuffs.",
		wait = "You need to wait before trying to escape again.",
		started = "You begin working at the handcuffs. Stay still for 8 seconds.",
		interrupted = "Your escape attempt was interrupted.",
		moved = "Your escape attempt was interrupted because you moved.",
		pain = "Your escape attempt was interrupted by the pain.",
		success = "You freed yourself and got the handcuffs back.",
		scraped = "You failed to escape and scraped your hand.",
		cut = "You failed to escape and cut your hand badly. It is bleeding.",
		failed = "You failed to escape the handcuffs."
	},
	ru = {
		working = "Ковыряешь замок наручников...\n%d сек.",
		cooldown = "Попытка побега\nПерезарядка: %d сек.",
		try = "Попытаться освободиться",
		key = "У тебя есть ключ от наручников — используй его.",
		wait = "Нужно немного подождать перед следующей попыткой.",
		started = "Ты пытаешься освободиться. Не двигайся 8 секунд.",
		interrupted = "Попытка освобождения прервана.",
		moved = "Попытка прервана: ты слишком далеко переместился.",
		pain = "Попытка прервана из-за боли.",
		success = "Тебе удалось освободиться.",
		scraped = "Освободиться не удалось — ты ободрал руку.",
		cut = "Освободиться не удалось — ты сильно порезал руку. Идёт кровь.",
		failed = "Освободиться от наручников не удалось."
	}
}

local function getEscapeLanguage()
	local language = GetConVar("gmod_language")
	return language and language:GetString() == "ru" and "ru" or "en"
end

local function getEscapeText(key, ...)
	local text = escapeText[getEscapeLanguage()][key] or escapeText.en[key] or key
	if select("#", ...) > 0 then
		return string.format(text, ...)
	end

	return text
end

hook.Add("radialOptions", "hg_handcuff_escape", function()
	local ply = LocalPlayer()
	local organism = ply.organism
	if not ply:Alive() or not ply:GetNetVar("handcuffed", false) and not ply:GetNW2Bool("handcuffed", false) and not (organism and organism.handcuffed) then return end

	local inProgress = ply:GetNW2Bool("hg_handcuff_escape_in_progress", false)
	local attemptTime = math.max(0, math.ceil(ply:GetNW2Float("hg_handcuff_escape_attempt_end", 0) - CurTime()))
	local cooldown = math.max(0, math.ceil(ply:GetNW2Float("hg_handcuff_escape_cooldown", 0) - CurTime()))
	local label = inProgress and getEscapeText("working", attemptTime) or cooldown > 0 and getEscapeText("cooldown", cooldown) or getEscapeText("try")

	hg.radialOptions[#hg.radialOptions + 1] = {function(mouseClick)
		if mouseClick == 1 and not inProgress and cooldown <= 0 then
			net.Start("hg_handcuffs_escape")
			net.SendToServer()
		end
	end, label}
end)

net.Receive("hg_handcuffs_escape_message", function()
	local key = net.ReadString()
	LocalPlayer():ChatPrint(getEscapeText(key))
end)
