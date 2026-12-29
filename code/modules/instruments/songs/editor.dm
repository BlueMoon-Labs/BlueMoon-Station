/datum/song/ui_interact(mob/user, datum/tgui/ui)
	if(user && check_can_use(user))
		ui = open_simple_menu(user, ui, parent?.name || "Музыкальный инструмент")
		if(!QDELETED(ui))
			ui.set_autoupdate(FALSE)

/datum/song/ui_host(mob/user)
	return parent

/datum/song/ui_status(mob/user, datum/ui_state/state)
	if(QDELETED(parent) || !user || !check_can_use(user))
		return UI_CLOSE
	return min(user.shared_ui_interaction(parent), UI_INTERACTIVE)

/datum/song/ui_data(mob/user)
	var/list/settings = list(
		tgui_menu_row("Инструмент", using_instrument?.name || "Не выбран", list(tgui_menu_button("Выбрать", "switchinstrument"))),
		tgui_menu_row("Состояние", using_instrument?.ready() ? "Готов" : "Ошибка определения инструмента"),
		tgui_menu_row("Тип", legacy ? "Старый" : "Синтезируемый"),
		tgui_menu_row("Режим затухания", sustain_mode == SUSTAIN_LINEAR ? "Линейный" : "Экспоненциальный", list(tgui_menu_button("Изменить", "setsustainmode"))),
		tgui_menu_row("Линейное затухание", "[sustain_linear_duration / 10] с", list(tgui_menu_button("Изменить", "setlinearfalloff"))),
		tgui_menu_row("Экспоненциальное затухание", "[sustain_exponential_dropoff]% / дс", list(tgui_menu_button("Изменить", "setexpfalloff"))),
		tgui_menu_row("Громкость", volume, list(tgui_menu_button("Изменить", "setvolume"))),
		tgui_menu_row("Порог затухания", sustain_dropoff_volume, list(tgui_menu_button("Изменить", "setdropoffvolume"))),
		tgui_menu_row("Удерживать последнюю ноту", full_sustain_held_note ? "Да" : "Нет", list(tgui_menu_button("Переключить", "togglesustainhold")))
	)
	if(can_noteshift)
		settings += list(tgui_menu_row("Транспонирование", "[note_shift] полутонов", list(tgui_menu_button("Изменить", "setnoteshift"))))
	var/list/playback = list(
		tgui_menu_row("Воспроизведение", playing ? "Играет" : "Остановлено", list(tgui_menu_button("Играть", "play", disabled = playing || !length(lines)), tgui_menu_button("Стоп", "stop", disabled = !playing))),
		tgui_menu_row("Повторы", repeat, list(tgui_menu_button("−10", "repeat", list("value" = -10), playing), tgui_menu_button("−1", "repeat", list("value" = -1), playing), tgui_menu_button("+1", "repeat", list("value" = 1), playing), tgui_menu_button("+10", "repeat", list("value" = 10), playing))),
		tgui_menu_row("Редактор", null, list(tgui_menu_button(editing ? "Скрыть" : "Открыть", "edit", list("value" = editing ? 1 : 2))))
	)
	var/list/sections = list(tgui_menu_section("Инструмент", settings), tgui_menu_section("Воспроизведение", playback))
	if(editing)
		var/list/editor_rows = list(
			tgui_menu_row("Композиция", null, list(tgui_menu_button("Новая", "newsong"), tgui_menu_button("Импортировать", "import"), tgui_menu_button("Добавить строку", "newline"))),
			tgui_menu_row("Темп", "[round(600 / tempo)] уд/мин", list(tgui_menu_button("−", "tempo", list("value" = world.tick_lag)), tgui_menu_button("+", "tempo", list("value" = -world.tick_lag)))),
			tgui_menu_row("Справка", null, list(tgui_menu_button(help ? "Скрыть" : "Показать", "help", list("value" = help ? 1 : 2))))
		)
		for(var/index in 1 to length(lines))
			editor_rows += list(tgui_menu_row("Строка [index]", html_decode(lines[index]), list(tgui_menu_button("Изменить", "modifyline", list("value" = index)), tgui_menu_button("Удалить", "deleteline", list("value" = index)))))
		sections += list(tgui_menu_section("Редактор", editor_rows, help ? "Аккорды разделяются запятыми, ноты в аккорде — дефисами. Пустой аккорд означает паузу. После буквы ноты можно указать знак альтерации и номер октавы; по умолчанию используется третья октава. Знак и октава запоминаются для соответствующей ноты. Суффикс /x делит длительность аккорда на x. Не более [MUSIC_MAXLINES] строк по [MUSIC_MAXLINECHARS] символов." : null))
	return list("sections" = sections)

/datum/song/proc/ParseSong(text)
	set waitfor = FALSE
	//split into lines
	lines = splittext(text, "\n")
	if(lines.len)
		var/bpm_string = "BPM: "
		if(findtext(lines[1], bpm_string, 1, length(bpm_string) + 1))
			var/divisor = text2num(copytext(lines[1], length(bpm_string) + 1)) || 120 // default
			tempo = sanitize_tempo(600 / round(divisor, 1))
			lines.Cut(1, 2)
		else
			tempo = sanitize_tempo(5) // default 120 BPM
		if(lines.len > MUSIC_MAXLINES)
			to_chat(usr, "Too many lines!")
			lines.Cut(MUSIC_MAXLINES + 1)
		var/linenum = 1
		for(var/l in lines)
			if(length_char(l) > MUSIC_MAXLINECHARS)
				to_chat(usr, "Line [linenum] too long!")
				lines.Remove(l)
			else
				linenum++
		updateDialog(usr)		// make sure updates when complete

/datum/song/proc/check_can_use(mob/user)
	return !QDELETED(parent) && !QDELETED(user) && user.canUseTopic(parent, TRUE, FALSE, FALSE, FALSE)

/datum/song/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	if(!check_can_use(usr))
		return
	if(!(action in list("newsong", "import", "help", "edit", "repeat", "tempo", "play", "newline", "deleteline", "modifyline", "stop", "setlinearfalloff", "setexpfalloff", "setvolume", "setdropoffvolume", "switchinstrument", "setnoteshift", "setsustainmode", "togglesustainhold")))
		return
	if(action == "repeat" && !(params["value"] in list(-10, -1, 1, 10)))
		return
	if(action == "tempo" && !(params["value"] in list(world.tick_lag, -world.tick_lag)))
		return
	if((action == "edit" || action == "help") && !(params["value"] in list(1, 2)))
		return
	if((action == "modifyline" || action == "deleteline") && (!isnum(params["value"]) || params["value"] != round(params["value"]) || params["value"] < 1 || params["value"] > length(lines)))
		return
	var/list/href_list = list()
	href_list[action] = isnull(params["value"]) ? "1" : "[params["value"]]"

	parent.add_fingerprint(usr)

	if(href_list["newsong"])
		lines = new()
		tempo = sanitize_tempo(5) // default 120 BPM
		name = ""

	else if(href_list["import"])
		var/t = ""
		do
			var/song_input = tgui_input_text(usr, "Вставьте всю песню в нужном формате:", text("[]", name), t, multiline = TRUE, trim_input = FALSE)
			if(isnull(song_input) || QDELETED(src) || !check_can_use(usr))
				return
			t = html_encode(song_input)
			if(!in_range(parent, usr))
				return

			if(length_char(t) >= MUSIC_MAXLINES * MUSIC_MAXLINECHARS)
				var/cont = tgui_input_list(usr, "Текст слишком длинный! Продолжить редактирование?", "Редактирование песни", list("yes", "no"), "yes", localize = TRUE)
				if(isnull(cont) || QDELETED(src) || !check_can_use(usr))
					return
				if(cont == "no")
					break
		while(length_char(t) > MUSIC_MAXLINES * MUSIC_MAXLINECHARS)
		ParseSong(t)

	else if(href_list["help"])
		help = text2num(href_list["help"]) - 1

	else if(href_list["edit"])
		editing = text2num(href_list["edit"]) - 1

	if(href_list["repeat"]) //Changing this from a toggle to a number of repeats to avoid infinite loops.
		if(playing)
			return //So that people cant keep adding to repeat. If the do it intentionally, it could result in the server crashing.
		repeat += round(text2num(href_list["repeat"]))
		if(repeat < 0)
			repeat = 0
		if(repeat > max_repeats)
			repeat = max_repeats

	else if(href_list["tempo"])
		tempo = sanitize_tempo(tempo + text2num(href_list["tempo"]))

	else if(href_list["play"])
		INVOKE_ASYNC(src, PROC_REF(start_playing), usr)

	else if(href_list["newline"])
		var/newline = html_encode(tgui_input_text(usr, "Введите строку:", parent.name, trim_input = FALSE))
		if(!newline || QDELETED(src) || !check_can_use(usr))
			return
		if(lines.len >= MUSIC_MAXLINES)
			return
		if(length(newline) > MUSIC_MAXLINECHARS)
			newline = copytext(newline, 1, MUSIC_MAXLINECHARS)
		lines.Add(newline)

	else if(href_list["deleteline"])
		var/num = round(text2num(href_list["deleteline"]))
		if(num > lines.len || num < 1)
			return
		lines.Cut(num, num+1)

	else if(href_list["modifyline"])
		var/num = round(text2num(href_list["modifyline"]),1)
		if(num > lines.len || num < 1)
			return
		var/previous_line = lines[num]
		var/content = tgui_input_text(usr, "Введите строку:", parent.name, html_decode(previous_line), MUSIC_MAXLINECHARS, encode = TRUE)
		if(!content || QDELETED(src) || !check_can_use(usr))
			return
		if(num > lines.len || num < 1 || lines[num] != previous_line)
			return
		lines[num] = content

	else if(href_list["stop"])
		stop_playing()

	else if(href_list["setlinearfalloff"])
		var/amount = tgui_input_number(usr, "Задайте длительность линейного затухания в секундах.", "Линейное затухание")
		if(!isnull(amount) && !QDELETED(src) && check_can_use(usr))
			set_linear_falloff_duration(round(amount * 10, world.tick_lag))

	else if(href_list["setexpfalloff"])
		var/amount = tgui_input_number(usr, "Задайте коэффициент экспоненциального затухания.", "Экспоненциальное затухание")
		if(!isnull(amount) && !QDELETED(src) && check_can_use(usr))
			set_exponential_drop_rate(round(amount, 0.00001))

	else if(href_list["setvolume"])
		var/amount = tgui_input_number(usr, "Задайте громкость.", "Громкость")
		if(!isnull(amount) && !QDELETED(src) && check_can_use(usr))
			set_volume(round(amount, 1))

	else if(href_list["setdropoffvolume"])
		var/amount = tgui_input_number(usr, "Задайте порог затухания.", "Порог громкости")
		if(!isnull(amount) && !QDELETED(src) && check_can_use(usr))
			set_dropoff_volume(round(amount, 0.01))

	else if(href_list["switchinstrument"])
		if(!length(allowed_instrument_ids))
			return
		else if(length(allowed_instrument_ids) == 1)
			set_instrument(allowed_instrument_ids[1])
			updateDialog()
			return
		var/list/categories = list()
		for(var/i in allowed_instrument_ids)
			var/datum/instrument/I = SSinstruments.get_instrument(i)
			if(I)
				LAZYSET(categories[I.category || "ERROR CATEGORY"], I.name, I.id)
		var/cat = tgui_input_list(usr, "Выберите категорию.", "Категория инструмента", categories)
		if(!cat || QDELETED(src) || !check_can_use(usr))
			return
		var/list/instruments = categories[cat]
		var/choice = tgui_input_list(usr, "Выберите инструмент.", "Выбор инструмента", instruments)
		if(!choice || QDELETED(src) || !check_can_use(usr))
			return
		choice = instruments[choice]		//get id
		if(choice)
			set_instrument(choice)

	else if(href_list["setnoteshift"])
		var/amount = tgui_input_number(usr, "Задайте смещение нот.", "Смещение нот")
		if(!isnull(amount) && can_noteshift && !QDELETED(src) && check_can_use(usr))
			note_shift = clamp(amount, note_shift_min, note_shift_max)

	else if(href_list["setsustainmode"])
		var/choice = tgui_input_list(usr, "Выберите режим затухания.", "Режим затухания", list("Linear", "Exponential"), localize = TRUE)
		if(QDELETED(src) || !check_can_use(usr))
			return
		switch(choice)
			if("Linear")
				sustain_mode = SUSTAIN_LINEAR
			if("Exponential")
				sustain_mode = SUSTAIN_EXPONENTIAL

	else if(href_list["togglesustainhold"])
		full_sustain_held_note = !full_sustain_held_note

	updateDialog()
	return TRUE
