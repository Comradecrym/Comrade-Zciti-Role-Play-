-- if(SERVER)then
	-- PrintMessage(HUD_PRINTTALK, "Use 'stats_help' concommand to understand the stats")
-- end

ABNORMALTIESHELP = ABNORMALTIESHELP or {}
ABNORMALTIESHELP.Stats={
	[1] = {
		Name = "Introduction",
		Desc = [[
		DO NOT USE THIS STOP
		STOP
It seems like you've found something strange.
Something you should NEVER use until you know what you are doing, and you do not know.
If, however, you like some spicy feelings, then.
This book is about commencing rituals and doing other wicked things.

1. Zones
Thaumaturgical zones are special zones, which occur in place of usage of thaumaturgical phrases.
Zones can overlap.
Zones allow for rituals to take place within.
Zones have special attributes which you may not be able to know just by glance, so keep track of everything.
Zones can grow after the usage of thaumaturgical phrases within it.
Growth of thaumaturgical zone is directly affected by the complexity of the thaumaturgical phrase being spoken.

2. Phrases
To chant something useful, you need to put meaning into words.
Every letter of alphabet corresponds to some changes in thaumaturgical table.
You need to create a phrase, that will contain only one thaumaturgical meaning in order to interact with the thaumaturgical zones. This phrase will be added to the zone you're currently standing in.

3. Letters
Thaumaturgical phrases consists of some symbols and thaumaturgical letters.
They will change after map cleanup. This can be delayed by 10 minutes every time by spelling a proper thaumaturgical phrase with these letters.

4. Chanting your first phrase
Try to chant something like "resources of the body" 10 times.
After you chanted it 10 times, some thoughts will appear in your head and point you in the direction you're going.

Example:
<...>
- ноте бено мемо ммммт
~ I'm getting somewhere...
~ sacrifice - 2
~ ritual - 5
~ But there's still something I need to exclude...

So, let's for example get rid of sacrifice
<...>
- ноте бено мемо ммммтч
~ I'm getting somewhere...
~ sacrifice - 1
~ ritual - 6
~ But there's still something I need to exclude...

See, I added letter "ч" and gained 1 ritual and lost 1 sacrifice, let's add one more then
<...>
- ноте бено мемо ммммтчч
~ I'm getting somewhere...
~ ritual - 7
~ This is it... I found it!
~ Now, it's just a matter of chanting it over and over again in one spot...

First thaumaturgical phrase done!

5. Resources
Blood:
To collect blood, you need to have someone bleeding within the zone.
Additional blood will be given if you'll draw some kind of symbol.
Note, that zone's starting radius is small and it's growth is slow, so you should avoid wasting blood outside of the zone.
There is also an Abnormal version of this resource, it is stored inside of you instead of in the zone.

Equalizers:
Take damage.
Note, this resource is stored on you instead of in the zone.

6. Rituals
Continue on the NEXT page.
]]
	},
	[2] = {
		Name = "Ритуал 1",
		Desc = [[Жизненная сила]]
	},
	[3] = {
		Name = "Heal",
		Desc = [[
Тебе понадобится:\n\tжертва 10, помощь 20\n\tКровь 2500\nКак активировать:\n\tЧитать <помощь 1, жертва 1 ...> суммарно 5 слов подряд быстро (у тебя 10 секунд)\nЧто это делает?:\n\tПочти полностью лечит одного игрока, ближайшего к центру тауматургической зоны.\n\tЧитающий игрок получает приоритет в 2 раза выше остальных игроков в зоне.\n\tПеред началом обязательно убери других ненужных игроков.\n\tЗначительно снижает аномальные эффекты на 2 минуты при каждом применении (складывается).\n\tНе лечит никакие психические отклонения.]]
	},
	[4] = {
		Name = "Ressurection",
		Desc = [[
Тебе понадобится:\n\tжертва 50, помощь 30, ритуал 10\n\tКровь 3500\nКак активировать:\n\tЧитать <ритуал 5> 5 раз подряд быстро (у тебя 10 секунд)\nЧто это делает?:\n\tВоскрешает одно тело, ближайшее к центру тауматургической зоны.\n\tПеред началом обязательно убери другие ненужные тела.\n\tВоскрешение иногда даёт непредвиденные последствия.\n\tПомимо них, у воскрешённого человека поначалу может случайно останавливаться сердце.]]
	},
	[5] = {
		Name = "Ритуал 2",
		Desc = [[Невидимость, взаимодействие и т. д.]]
	},
	[6] = {
		Name = "Уклонение когито (невидимость)",
		Desc = [[
Даже если они меня видят, они не могут меня воспринять.\nТебе понадобится:\n\tщит 10, помощь 20, \n\tУравнители 50\nКак активировать:\n\tЧитать <щит 10> 5 раз подряд быстро (у тебя 10 секунд)\nЧто это делает?:\n\tДаёт полное уклонение от когито (невидимость) до контакта с любым другим носителем когито или до истечения 45 секунд (не складывается).\n\tЧитающий игрок получает приоритет в 2 раза выше остальных игроков в зоне.
]]
	},
	[7] = {
		Name = "Трансляция когито",
		Desc = [[
Даже если я их вижу, я не могу их воспринять — разве что использую те же техники, что и они.\nТебе понадобится:\n\tпомощь 20, ритуал 10\n\tУравнители 15\nКак активировать:\n\tЧитать <помощь 5> 5 раз подряд быстро (у тебя 10 секунд)\nЧто это делает?:\n\tУстанавливает контакт с каждым носителем когито.\n\tОтключает невидимость и прочее у всех.\n\tЧитающий игрок получает приоритет в 2 раза выше остальных игроков в зоне.\n\tПобочный эффект: всё, что ты скажешь, примерно на 10 секунд транслируется всем (не складывается).
]]
	},
	[8] = {
		Requirement = true,
		Name = "???",
		Desc = [[
		НЕ ИСПОЛЬЗУЙ ЭТО СТОП\n(остальной текст нечитаем)\n(возможно, мне нужно что-то сделать, чтобы это прочитать)
]]
	},
	[9] = {
		Requirement = true,
		Name = "???",
		Desc = [[
(текст нечитаем)\n(возможно, мне нужно проигнорировать все предупреждения, чтобы это прочитать)
]]
	},
	[10] = {
		Requirement = true,
		Name = "???",
		Desc = [[
(страница порвана и вся в крови, текст нечитаем)\n(возможно, мне нужно сойти с ума, чтобы это прочитать)
]]
	},
	[11] = {
		Name = "Ритуал 3",
		Desc = [[Композитные ритуалы и тяжёлые ритуалы]]
	},
	[12] = {
		Name = "Призыв таумургической руки",
		Desc = [[
Похоже, в ритуалах важнее чистота крови, а не количество.\nИспользуя оружие, пропитанное магией, я смогу извлечь самую чистую кровь.\nТебе понадобится:\n\tритуал 20, вред 10, жертва 10\n\tУравнители 5\n\tКровь 250\n\tЗапасное оружие ближнего боя\nКак активировать:\n\tПоложи оружие ближнего боя внутрь зоны,\n\tЧитать схему <ритуал 2, жертва 2 ...> суммарно 5 слов подряд быстро (у тебя 10 секунд)\nЧто это делает?:\n\tПревращает положенное оружие ближнего боя в Тауматургическую руку.\n\tОружие позволит тебе извлекать аномальную кровь из себя или из любого другого человека.
]]
	},
	[13] = {
		Requirement = true,
		Name = "???",
		Desc = [[
		WIP NOT WORKING\n(текст нечитаем)\n(возможно, мне нужно преувеличить в положительную сторону, чтобы это прочитать)
]]
	},
	[14] = {
		Requirement = true,
		Name = "???",
		Desc = [[
		WIP NOT WORKING\n(текст нечитаем)\n(возможно, мне нужно преувеличить в отрицательную сторону, чтобы это прочитать)
]]
	},
	[15] = {
		Requirement = true,
		Name = "???",
		Desc = [[
(текст нечитаем)\n(возможно, мне нужно преувеличить в положительную сторону, чтобы это прочитать)
]]
	},
	[16] = {
		Requirement = true,
		Name = "???",
		Desc = [[
(текст нечитаем)\n(возможно, мне нужно преувеличить в отрицательную сторону, чтобы это прочитать)
]]
	},
}

--; Добавить ритуалы:
--; Создание магической тыкалки

function ABNORMALTIESHELP:OpenStats(Recipe)
	Recipe=Recipe or 1
	if(!ABNORMALTIESHELP.Stats[Recipe])then
		if(Recipe <= 0)then
			Recipe = #ABNORMALTIESHELP.Stats
		else
			Recipe = 1
		end
	end
	if(IsValid(ABNORMALTIESHELP.Panel))then ABNORMALTIESHELP.Panel:Remove() end
	
	ABNORMALTIESHELP.Panel = vgui.Create("DFrame")
	local frame = ABNORMALTIESHELP.Panel
	local size={math.max(ScrW()/4,640),math.max(ScrH()/2.5,640)}
	
	frame:SetTitle("")
	frame:SetSize(size[1], 0)
	frame:SizeTo(size[1], size[2], 0.1)
	frame:SetPos((ScrW()-size[1])/2, (ScrH()-size[2]))
	frame:MoveTo((ScrW()-size[1])/2, (ScrH()-size[2])/2, 0.1)
	frame:MakePopup()
	frame:NoClipping(true)
	frame.Paint = function( sel, w, h )
		local fancyayy ={
			{ x = -10, y = -15 },
			{ x = w+50, y = -10 },
			{ x = w+4, y = h },
			{ x = -5, y = h+3 }
		}
		draw.NoTexture()
		surface.SetDrawColor( 150, 0, 0, 255 )
		surface.DrawPoly(fancyayy)
		local fancyayy1 ={
			{ x = 0, y = 1 },
			{ x = w+40, y = -4 },
			{ x = w, y = h-1 },		
			{ x = 0, y = h }
		}
		draw.NoTexture()
		surface.SetDrawColor( 50, 50, 50, 255 )
		surface.DrawPoly(fancyayy1)
	end
	

	
	frame.Label = Label(ABNORMALTIESHELP.Stats[Recipe].Name, frame)
	frame.Label:SetFont("CloseCaption_Bold")
	frame.Label:Dock( TOP )
	frame.Label:SetSize(size[1],32)

	frame.Desc = vgui.Create("RichText",frame)
	frame.Desc:AppendText(ABNORMALTIESHELP.Stats[Recipe].Desc)
	function frame.Desc:PerformLayout()
		self:SetVerticalScrollbarEnabled(true)
		self:SetFontInternal("CloseCaption_Normal")
	end
	frame.Desc:Dock( TOP )
	frame.Desc:SetSize(size[1]-90,size[2]-100)

	frame.Prev = vgui.Create("DButton",frame)
	frame.Prev:SetText("<--Назад")
	frame.Prev:SetPos(0, 0)
	frame.Prev:SetSize(50, 20)
	frame.Prev.DoClick = function()
		ABNORMALTIESHELP:OpenStats(Recipe - 1)
	end

	frame.PageNumberEntry = vgui.Create("DTextEntry",frame)
	frame.PageNumberEntry:SetNumeric(true)
	frame.PageNumberEntry:SetText(Recipe)
	frame.PageNumberEntry:SetPos(50, 0)
	frame.PageNumberEntry:SetSize(20, 20)
	frame.PageNumberEntry.OnEnter = function(sel)
		ABNORMALTIESHELP:OpenStats(tonumber(sel:GetValue()))
	end

	frame.Next = vgui.Create("DButton",frame)
	frame.Next:SetText("Вперёд-->")
	frame.Next:SetPos(70, 0)
	frame.Next:SetSize(50, 20)
	frame.Next.DoClick = function()
		ABNORMALTIESHELP:OpenStats(Recipe + 1)
	end
	
	if(ABNORMALTIESHELP.Stats[Recipe].Requirement)then
		net.Start("Abnormalties(SendOpenedPage)")
			net.WriteUInt(Recipe, 8)
		net.SendToServer()
	end
end

concommand.Add("abnormalties_help",function()
	ABNORMALTIESHELP:OpenStats()
end)

--\\Networking
net.Receive("Abnormalties(SendOpenedPage)", function(len, ply)
	local page = net.ReadUInt(8)
	local page_name = net.ReadString()
	local page_desc = net.ReadString()
	ABNORMALTIESHELP.Stats[page].Name = page_name
	ABNORMALTIESHELP.Stats[page].Desc = page_desc
	
	ABNORMALTIESHELP:OpenStats(page)
end)
--//