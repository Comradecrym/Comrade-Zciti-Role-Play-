CreateClientConVar("surrender_text",   "0", true, false, "Показывать сообщения в чате о сдаче / коленях (1 = вкл., 0 = выкл.)")
CreateClientConVar("surrender_voicel", "0", true, false, "Проигрывать испуганную реплику, когда начинаешь сдаваться (1 = вкл., 0 = выкл.)")
hook.Add("PopulateToolMenu", "hg_surrender_options", function()
	spawnmenu.AddToolMenuOption("Options", "Z-City", "hg_surrender", "Surrender", "", "", function(panel)
		if not IsValid(panel) then return end
		panel:ClearControls()
		panel:CheckBox("Сообщения в чате", "surrender_text")
		panel:ControlHelp("Выводит, что делает ваш персонаж и сколько осталось до конца удержания.")

		panel:CheckBox("Голос испуга", "surrender_voicel")
		panel:ControlHelp("Проигрывает испуганную реплику, когда вы поднимаете руки.")

		panel:Help("Минимальное время удержания задаёт сервер через surrender_min_time.")
	end)
end)
