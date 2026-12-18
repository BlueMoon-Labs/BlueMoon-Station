/datum/language_menu
	var/datum/language_holder/language_holder

/datum/language_menu/New(_language_holder)
	language_holder = _language_holder

/datum/language_menu/Destroy()
	language_holder = null
	. = ..()

/datum/language_menu/ui_state(mob/user)
	return GLOB.language_menu_state

/datum/language_menu/ui_assets(mob/user)
	return list(get_asset_datum(/datum/asset/spritesheet_batched/chat))

/datum/language_menu/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "LanguageMenu")
		ui.open()

/datum/language_menu/ui_data(mob/user)
	var/atom/movable/speaker = language_holder.owner
	var/is_living = isliving(speaker)
	var/admin_mode = check_rights_for(user.client, R_ADMIN) || isobserver(speaker)
	var/mob/living/living_speaker = is_living ? speaker : null
	var/selected_language = living_speaker?.get_selected_language()
	var/datum/asset/spritesheet_batched/chat/sheet = get_asset_datum(/datum/asset/spritesheet_batched/chat)
	var/list/languages = list()
	var/list/unknown_languages = list()
	for(var/datum/language/language as anything in GLOB.all_languages)
		var/is_known = language_holder.has_language(language, UNDERSTOOD_LANGUAGE | SPOKEN_LANGUAGE)
		if(!is_known && !admin_mode)
			continue
		var/icon_state = initial(language.icon_state)
		var/key = initial(language.key)
		var/list/lang_data = list(
			"name" = initial(language.name),
			"desc" = initial(language.desc),
			"icon" = sheet.icon_class_name("language-[icon_state]"),
			"key" = key,
		)
		if(!is_known)
			unknown_languages += list(lang_data)
			continue

		lang_data["is_default"] = (language == selected_language)
		lang_data["can_speak"] = speaker && speaker.can_speak_language(language)
		lang_data["can_understand"] = speaker && speaker.has_language(language)
		// Не подсказываем префикс, если чат его не распознаёт или выбирает другой язык.
		if(living_speaker && (!istext(key) || living_speaker.get_message_language(",[key]") != language))
			lang_data["key"] = null
		languages += list(lang_data)

	return list(
		"is_living" = is_living,
		"admin_mode" = admin_mode,
		"omnitongue" = admin_mode && language_holder.omnitongue,
		"languages" = languages,
		"unknown_languages" = unknown_languages,
	)

/datum/language_menu/ui_act(action, params)
	. = ..()
	if(.)
		return
	var/mob/user = usr
	var/atom/movable/speaker = language_holder.owner
	var/is_admin = check_rights_for(user.client, R_ADMIN)
	var/language_name = params["language_name"]
	var/datum/language/language_datum
	for(var/datum/language/language as anything in GLOB.all_languages)
		if(language_name == initial(language.name))
			language_datum = language

	switch(action)
		if("select_default")
			if(language_datum && speaker.can_speak_language(language_datum))
				language_holder.selected_language = language_datum
				. = TRUE
		if("grant_language")
			if((is_admin || isobserver(speaker)) && language_datum)
				var/list/choices = list("Только говорить", "Только понимать", "Говорить и понимать")
				var/choice = tgui_input_list(user, "Что персонаж сможет делать на этом языке?", language_name, choices)
				if(isnull(choice))
					return
				var/adding_flags = NONE
				switch(choice)
					if("Только говорить")
						adding_flags |= SPOKEN_LANGUAGE
					if("Только понимать")
						adding_flags |= UNDERSTOOD_LANGUAGE
					if("Говорить и понимать")
						adding_flags |= ALL

				if(LAZYACCESS(language_holder.blocked_languages, language_datum))
					choice = tgui_alert(user, "Снять блокировку, которая мешает говорить на этом языке или понимать его?", language_name, list("Да", "Нет"))
					if(choice == "Да")
						language_holder.remove_blocked_language(language_datum, LANGUAGE_ALL)
				language_holder.grant_language(language_datum, adding_flags)
				if(is_admin)
					message_admins("[key_name_admin(user)] granted the [language_name] language to [key_name_admin(speaker)].")
					log_admin("[key_name(user)] granted the language [language_name] to [key_name(speaker)].")
				. = TRUE
		if("remove_language")
			if((is_admin || isobserver(speaker)) && language_datum)
				var/list/choices = list("Только речь", "Только понимание", "Речь и понимание")
				var/choice = tgui_input_list(user, "Какую способность убрать у персонажа?", language_name, choices)
				if(isnull(choice))
					return
				var/removing_flags = NONE
				switch(choice)
					if("Только речь")
						removing_flags |= SPOKEN_LANGUAGE
					if("Только понимание")
						removing_flags |= UNDERSTOOD_LANGUAGE
					if("Речь и понимание")
						removing_flags |= ALL

				language_holder.remove_language(language_datum, removing_flags)
				if(is_admin)
					message_admins("[key_name_admin(user)] removed the [language_name] language to [key_name_admin(speaker)].")
					log_admin("[key_name(user)] removed the language [language_name] to [key_name(speaker)].")
				. = TRUE
		if("toggle_omnitongue")
			if(is_admin || isobserver(speaker))
				language_holder.omnitongue = !language_holder.omnitongue
				if(is_admin)
					message_admins("[key_name_admin(user)] [language_holder.omnitongue ? "enabled" : "disabled"] the ability to speak all languages (that they know) of [key_name_admin(speaker)].")
					log_admin("[key_name(user)] [language_holder.omnitongue ? "enabled" : "disabled"] the ability to speak all languages (that_they know) of [key_name(speaker)].")
				. = TRUE
