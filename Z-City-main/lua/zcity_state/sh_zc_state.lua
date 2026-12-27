-- Z-City: состояния сознания. Общие константы и тексты.
-- Загружается в оба realm. Все обращения к ZCS.* из других файлов — только внутри функций (порядок загрузки не важен).

if ZCS and ZCS.version then return end

ZCS = ZCS or {}
ZCS.version = "2.1"

ZCS.UNCON = 1 -- без сознания
ZCS.DYING = 2 -- при смерти
ZCS.DEAD  = 3 -- смерть

-- Причины. Числа уходят по сети, текст собирается на клиенте.
ZCS.REASON = ZCS.REASON or {
	PAIN   = 1,
	SHOCK  = 2,
	BLOOD  = 3,
	BRAIN  = 4,
	O2     = 5,
	HEART  = 6,
	SPINE  = 7,
	LUNGS  = 8,
	ARTERY = 9,
}

ZCS.REASON_TEXT = ZCS.REASON_TEXT or {
	[1] = "болевой шок",
	[2] = "шок",
	[3] = "кровопотеря",
	[4] = "отёк мозга",
	[5] = "кислородное голодание",
	[6] = "остановка сердца",
	[7] = "позвоночник",
	[8] = "лёгкие",
	[9] = "артерия не пережата",
}

-- Округление под «примерно»: точных секунд не показываем намеренно.
function ZCS.FormatEta(eta)
	if not eta or eta <= 0 then return "—" end
	if eta < 4 then return "< 5 с" end
	local n
	if eta < 10 then
		n = math.floor(eta + 0.5)
	elseif eta < 30 then
		n = math.floor(eta / 5 + 0.5) * 5
	else
		n = math.floor(eta / 10 + 0.5) * 10
	end
	if n < 1 then n = 1 end
	return "≈ " .. n .. " с"
end
