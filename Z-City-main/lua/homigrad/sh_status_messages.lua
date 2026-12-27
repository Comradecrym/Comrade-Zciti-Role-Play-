
local allowedchars = {
	"ah",
	"AH",
	"ghh",
	"GH",
	"AHHH",
}

local audible_pain = {
	"АААА.. ЧЁРТ.. БОЛЬНО.",
	"Я БОЛЬШЕ НЕ МОГУ ЭТО ТЕРПЕТЬ!",
    "Пусть это ПРЕКРАТИТСЯ, пусть это ПРЕКРАТИТСЯ, ПУСТЬ ЭТО ПРЕКРАТИТСЯ",
    "Почему ЭТО НЕ ПРЕКРАЩАЕТСЯ",
    "Пусть я потеряю сознание. ПОЖАЛУЙСТА",
    "Зачем я родился, чтобы это чувствовать... зачем...",
    "Я отдам что угодно, лишь бы это прекратилось... ЧТО УГОДНО.",
    "Это не жизнь, это ПЫТКА",
    "Мне уже всё равно, просто ОСТАНОВИТЕ БОЛЬ",
    "Ничто не важно, КРОМЕ ТОГО, ЧТОБЫ ЭТО ПРЕКРАТИЛОСЬ...",
    "Каждая секунда — вечность в ОГНЕ.",
    "СМЕРТЬ СЕЙЧАС БЫЛА БЫ МИЛОСТЬЮ...",
    "Всего один миг без боли..",
	"ЖАЛЬ, ЧТО У МЕНЯ СЕЙЧАС НЕТ ОБЕЗБОЛИВАЮЩЕГО. ЧЁРТ.",
}

local sharp_pain = {
	"AAAHH",
	"AAAH",
	"AAaaAH",
	"AAaaAH",
	"AAaaAAAGH",
	"AAaaAH",
	"AAaAaaH",
	"AAAAAaaH",
	"AAaaAHHHH",
	"AAaAA",
	"AAAAAa",
	"AAAAaAAAaaaaghh",
	"AAAaaAa",
	"AaaAAaghf",
	"aaAaaAaff",
	"aaahhh",
	"AAAaaGHHH",
	"AAAaaAAHH",
	"AAAaaAAAAAaGHHHH",
	"AAAaaAAAAAaGHAAAHHH",
	"AAAaaAAAAAaGHHAAAAAAHH",
	"AAAaaAAAAAaGHHHH",
	"AAAaaAAAaaAAAaGHHHH",
	"AAAaaAAAaaAAAaAAAAAAAGHHHH",
	"AAAaaAAAAAaGHHHH",
	"AAAaaAAAAAAAAAHHH",
	"AAAaaAAAAAaGHAaaaHH",
	"AAAaaAAAAAaAaaaaaAAAAHH",
	"AAAaaAAAAAaAAAAAAAADGHHHH",
	"AAAaaAAAaaAAAaAAAAAAAAAAAAGGGGGGAGHHHH",
	"AAAaaAAAaaAAAaAAAAAAAAAAAAAAAAAAH",
}

hg.sharp_pain = sharp_pain

local random_phrase = {
	"Здесь как-то прохладно...",
	"Всё вокруг слишком тихо...",
	"Дышать почему-то сейчас приятно.",
	"Что, если эта тишина будет вечной?",
	"Почему ничего не происходит?",
	"Слышу, как бьётся моё сердце...",
	"Тишина почти оглушает.",
	"Время почему-то ощущается... иначе.",
	"Там вообще кто-нибудь есть?",
	"Сколько я уже тут стою?",
	"Воздух какой-то затхлый на вкус.",
	"Не помню, как я сюда попал.",
	"Ничего никогда не меняется, верно?",
	"Я сейчас в сознании?",
	"Тени кажутся глубже обычного.",
	"Мои мысли так громко звучат в этой тишине.",
	"Когда же стало так темно?",
	"Такое чувство, что за мной наблюдают.",
	"Всё стоит ровно там, где и было.",
	"Кто-нибудь знает, что я здесь?",
	"Стены почему-то кажутся ближе.",
	"О чём же я думал?",
	"Здесь время течёт так странно.",
	"Не помню, когда в последний раз что-то менялось.",
	"Тишина начинает казаться живой.",
}


local fear_hurt_ironic = {
	"Наверное, из этого можно извлечь урок... если выживу.",
	"Мой будущий биограф не поверит в эту часть.",
	"Ну и глупый же способ уйти.",
	"По крайней мере, скучно мне не было.",
	"Себе на заметку: больше никогда так не делать.",
	"Не самый худший день, чтобы умереть.",
	"Всё в порядке. Всё нормально.",
	"По крайней мере, умру, зная, что был прав.",
	"Похоже, получаю то, что заслужил.",
	"Ну, сам напросился на приключение.",
	"На моих похоронах, наверное, будут смеяться.",
	"Хоть история выйдет хорошая... если кто-нибудь доживёт, чтобы её услышать.",
	"Переживал и похуже... наверное.",
}

local fear_phrases = {
	"Не так уж и плохо... правда?",
	"Не хочу умирать вот так.",
	"Неужели всё кончится вот так?",
	"Это плохо.",
	"Неужели всё кончится вот так?",
	"Не хочу умирать вот так.",
	"Хотел бы я знать выход отсюда.",
	"Столькое я бы хотел исправить.",
	"Не может быть, что это конец.",
	"Не могу поверить, что это происходит со мной.",
	"Надо было относиться к этому серьёзнее.",
	"А что, если я не выберусь..?",
	"Это хуже, чем я думал.",
	"Это так несправедливо.",
	"Ещё рано сдаваться.",
	"Никогда не думал, что будет вот так.",
	"Надо было слушать своё чутьё.",
	"Дыши. Просто дыши.",
	"Холодные руки. Твёрдые руки.",
}

local is_aimed_at_phrases = {
    "Господи. Вот и всё.",
    "Не. двигайся.",
    "Неужели так я и умру?",
    "Надо было бежать. Почему я не побежал?",
    "Не нажимайте на курок. Пожалуйста.",
    "Вижу их палец на спусковом крючке.",
    "Я не хочу умирать. Не так.",
    "Если умолять, станет хуже?",
    "Это не может быть правдой. Это не может быть правдой.",
    "Кто-нибудь, помогите. Пожалуйста. Кто-нибудь.",
    "Не хочу умирать в таком месте.",
    "Не хочу, чтобы последней мыслью был страх.",
    "Я не хочу умирать.",
}

local near_death_poetic = {
	"Пытаюсь встать... но не могу...",
	"Дыхание — лишь поверхностные глотки пустоты...",
	"Уже не понимаю, открыты ли у меня глаза...",
	"Последнее, что почувствую на вкус, — моя кровь и металл.",
	"Глаза всё время соскальзывают с предметов.",
	"Не помню, как вообще стоят на ногах.",
	"Всё отдаётся эхом у меня в черепе.",
	"Моргание возвращается слишком долго.",
	"Пальцы ни за что не сжимаются.",
	"Лёгкие не хотят наполняться.",
	"Сожалеть уже бессмысленно.",
}

local near_death_positive = {
	"Я не хочу умирать.",
	"Я должен выжить.",
	"Шанс ещё есть.",
	"Я не дам страху победить.",
	"Ещё одна попытка.",
	"Я не хочу умирать здесь.",
	"Ладно... подумай хорошенько.",
	"Просто замри. Движение только ухудшит.",
	"Дыши медленно. Паника не поможет.",
	"Пока не кончилось — не кончилось.",
	"Боль — лишь сигнал. Игнорируй её.",
	"Если это конец... хоть будет быстро.",
	"Переживал и похуже. Наверное.",
	"Я представлял это совсем иначе.",
}

local broken_limb = {
	"ЧЁРТ. ЧЁРТ. ОНО ТОЧНО СЛОМАНО!",
	"ЧУВСТВУЮ, КАК ДВИГАЮТСЯ ОСКОЛКИ КОСТИ!",
	"ЧЁРТ, СЛОМАНО. КАЖЕТСЯ..",
	"Больно даже думать об этом. Точно сломано.",
	"Кажется, здесь не должно так сгибаться.",
	"Ох, блядь. Сломалась нахрен.",
	"Открытого перелома не вижу, но чувствую, что что-то сломал",
}

local dislocated_limb = {
	"Да, так сгибаться не должно.",
	"Нужно вправить эту кость.",
	"Нет... нужно вернуть его на место.",
	"Там так больно. Возможно, нужно к врачу.",
	"Конечность не на месте.",
}

local hungry_a_bit = {
    "Ммм, я голоден...",
    "Сейчас бы чего-нибудь поесть...",
    "Я голоден...",
    "Надо бы поесть.",
}

local very_hungry = {
    "Живот... Ох...",
    "Если не поем, станет ещё хуже...",
    "Живот... Чёрт... Меня тошнит",
}

local after_unconscious = {
    "Что случилось? Больно...",
	"Где я? Почему так больно...",
	"Я-я думал, что умру...",
	"Голова... Что случилось?",
	"Я только что чуть не умер?",
	"Было ощущение, что я умер.",
	"Небеса меня не забрали?",
	"Ооо, блядь... голова раскалывается...",
	"Сейчас тяжело будет встать... но надо...",
	"Не узнаю это место совсем... или всё-таки узнаю?",
	"Я не хочу пережить это ЕЩЁ РАЗ!",
}

local slight_braindamage_phraselist = {
	"Не понимаю...",
	"Это не имеет смысла...",
	"Где я?",
	"А? Что это такое..?",
	"Не понимаю, что происходит...",
	"Алло?",
	"Ууу ооо...      а..",
	"Что... происходит?",
}

local braindamage_phraselist = {
	"Бббе.. ухх мгх?!",
	"Бммее... мехк...",
	"Мм--хххх. Ммм?",
	"Гмгх ууу...",
	"Ахгг...мг?",
	"Ггхх... Д-Дммх.",
	"Лмммфф, мп-хф!",
	"Heeelllhhpphp...",
	"Нгхх... Гмх?",
	"Ггг... Бгх..",
	"Bhrhraihin.",
}

local cold_phraselist = {
	"Становится очень холодно..",
	"Мне слишком холодно.",
	"Меня трясёт, как в ёбаном аду, мужик.",
	"Здесь чертовски холодно..",
	"Нужно чем-нибудь согреться...",
	"Мне довольно холодно...",
	"От этого холода меня тошнит, блядь."
}

local freezing_phraselist = {
	"Я.. не.. могу чувствовать с-своё т-тело..",
	"Не.. могу ч-чувствовать ноги...",
	"Я с-сука за-мерзаю..",
	"Я-я д-думаю, лицо онем-мело..",
	"Хо-лод-но..",
	"Я.. ничего не чу-вствую..",
}

local numb_phraselist = {
	"Уже не.. холодно..",
	"Почему... стало тепло..?",
	"Кажется, я в порядке... кажется...",
	"Наконец-то немного тепла...",
	"Снова тепло... Как-то...",
	"Только что замерзал... Откуда это тепло..?",
}

local hot_phraselist = {
	"Я весь в поту..",
	"Эта жара меня убивает..",
	"Одежда вся в поту, блядь.",
	"Мой пот воняет, как ёбаный сортир. Надо охладиться...",
	"Жарко, блядь, мужик.",
	"Меня сильно перегревает...",
	"Почему здесь так жарко?",
}

local heatstroke_phraselist = {
	"МНЕ НУЖНА ВОДА!!",
	"Пожалуйста... воды...",
	"Кружится голова... Бля-",
	"МОЯ ГОЛОВА!- Больно..",
	"Голова раскалывается..",
}

local heatvomit_phraselist = {
	"Эта жара..- Меня сейчас вырвет-",
	"Ууух... сейчас вырвет-",
	"Блин.. Ох.. Мне не.. "
}

local hg_showthoughts = ConVarExists("hg_showthoughts") and GetConVar("hg_showthoughts") or CreateClientConVar("hg_showthoughts", "1", true, true, "Переключить мысли твоего персонажа", 0, 1)

function string.Random(length)
	local length = tonumber(length)

    if length < 1 then return end

    local result = {}

    for i = 1, length do
        result[i] = allowedchars[math.random(#allowedchars)]
    end

    return table.concat(result)
end

function hg.nothing_happening(ply)
	if not IsValid(ply) then return end

	return ply.organism and ply.organism.fear < -0.6
end

function hg.fearful(ply)
	if not IsValid(ply) then return end

	return ply.organism and ply.organism.fear > 0.5
end

function hg.likely_to_phrase(ply)
	local org = ply.organism

	local pain = org.pain
	local brain = org.brain
	local blood = org.blood
	local fear = org.fear
	local temperature = org.temperature
	local broken_dislocated = org.just_damaged_bone and ((org.just_damaged_bone - CurTime()) < -3)

	return (broken_dislocated) and 5
		or (pain > 65) and 5
		or (temperature < 31 and 0.5)
		or (temperature > 38 and 0.5)
		or (blood < 3000 and 0.3)
		or (fear > 0.5 and 0.7)
		or (brain > 0.1 and brain * 5)
		or (fear < -0.5 and 0.05)
		or -0.1
end

function IsAimedAt(ply)
    return ply.aimed_at or 0
end

local function get_status_message(ply)
	if not IsValid(ply) then
		if CLIENT then
			ply = lply
		else
			return
		end
	end

	local nomessage = hook.Run("HG_CanThoughts", ply) --ply.PlayerClassName == "Gordon" || ply.PlayerClassName == "Combine"
	if nomessage ~= nil and nomessage == false then return "" end

    if ply:GetInfoNum("hg_showthoughts", 1) == 0 then return "" end

	local org = ply.organism
	
	if not org or not org.brain then return "" end

	local pain = org.pain
	local brain = org.brain
	local temperature = org.temperature
	local blood = org.blood
	local hungry = org.hungry
	local broken_dislocated = org.just_damaged_bone and ((org.just_damaged_bone + 3 - CurTime()) < -3)
	local fear = org.fear
	local adrenaline = org.adrenaline

	if broken_dislocated and org.just_damaged_bone then
		org.just_damaged_bone = nil
	end
	
	local broken_notify = (org.rarm == 1) or (org.larm == 1) or (org.rleg == 1) or (org.lleg == 1)
	local dislocated_notify = (org.rarm == 0.5) or (org.larm == 0.5) or (org.rleg == 0.5) or (org.lleg == 0.5)
	local after_unconscious_notify = org.after_otrub

	if not isnumber(pain) then return "" end

	local str = ""

	local most_wanted_phraselist
	
	if temperature < 35 then
		most_wanted_phraselist = temperature > 31 and cold_phraselist or (temperature < 28 and numb_phraselist or freezing_phraselist)
	elseif temperature > 38 then
		most_wanted_phraselist = temperature < 40 and hot_phraselist or heatstroke_phraselist
	end

	if not most_wanted_phraselist and hungry and hungry > 25 and math.random(3) == 1 then
		most_wanted_phraselist = hungry > 45 and very_hungry or hungry_a_bit
	end

	if (blood < 3100) or (pain > 75) or (broken_dislocated) or (broken_notify) or (dislocated_notify) then
		if pain > 75 and (broken_dislocated) then
			most_wanted_phraselist = math.random(2) == 1 and audible_pain or (broken_notify and broken_limb or dislocated_limb)
		elseif pain > 75 then
			most_wanted_phraselist = audible_pain
		elseif broken_dislocated then
			most_wanted_phraselist = (broken_notify and broken_limb or dislocated_limb)
		end

		if pain > 100 then
			most_wanted_phraselist = sharp_pain
		end

		if not most_wanted_phraselist then
			if (broken_dislocated_notify) and (blood < 3100) then
				most_wanted_phraselist = blood < 2900 and (near_death_poetic) or (math.random(2) == 1 and (broken_notify and broken_limb or dislocated_limb) or near_death_poetic)
			--elseif(broken_dislocated_notify)then
				--most_wanted_phraselist = (broken_notify and broken_limb or dislocated_limb)
			elseif(blood < 3100)then
				if adrenaline > 1.3 and fear < 0.5 then
					most_wanted_phraselist = near_death_positive
				else
					most_wanted_phraselist = near_death_poetic
				end
			end
		end
	elseif after_unconscious_notify then
		most_wanted_phraselist = after_unconscious
	elseif hg.nothing_happening(ply) then
		most_wanted_phraselist = random_phrase

		if hungry and hungry > 25 and math.random(5) == 1 then
			most_wanted_phraselist = hungry > 45 and very_hungry or hungry_a_bit
		end
	elseif hg.fearful(ply) then
		most_wanted_phraselist = ((IsAimedAt(ply) > 0.9) and is_aimed_at_phrases or (math.random(10) == 1 and fear_hurt_ironic or fear_phrases))
	end

	if brain > 0.1 then
		most_wanted_phraselist = brain < 0.2 and slight_braindamage_phraselist or braindamage_phraselist
	end
	
	if most_wanted_phraselist then
		str = most_wanted_phraselist[math.random(#most_wanted_phraselist)]

		return str
	else
		return ""
	end
end

local allowedlist_types = {
	heatvomit = heatvomit_phraselist,
}

function hg.get_phraselist(ply, type)
	if not IsValid(ply) then
		if CLIENT then
			ply = lply
		else
			return
		end
	end
	
	local nomessage = ply.PlayerClassName == "Gordon" || ply.PlayerClassName == "Combine"

	if nomessage then return "" end
    if ply:GetInfoNum("hg_showthoughts", 1) == 0 then return "" end

	local org = ply.organism	
	if not org or not org.brain then return "" end

	if not isstring(type) or not allowedlist_types[type] then return "" end

	local needed_list = allowedlist_types[type]

	local str = needed_list[math.random(#needed_list)]
	return str
end

function hg.get_status_message(ply)
	local txt = get_status_message(ply)

	return txt
end
