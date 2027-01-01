// Самая старая поддерживаемая версия данных. Более старые файлы требуют ручной проверки.
#define SAVEFILE_VERSION_MIN	18

//This is the current version, anything below this will attempt to update (if it's not obsolete)
//	You do not need to raise this if you are adding new values that have sane defaults.
//	Only raise this value when changing the meaning/format/name/layout of an existing value
//	where you would want the updater procs below to run
#define SAVEFILE_VERSION_MAX	98

/datum/preferences
	var/tmp/pending_savefile_version

/// Обычная запись идёт прямо в документ; экспорт и миграции сохраняют путь через savefile.

/*
Версия относится к содержимому корня или слота и не зависит от версии JSON-контейнера.
Поддерживаемые старые версии проходят прежние update_preferences/update_character.
Неизвестные, слишком старые и будущие версии не удаляются и не перезаписываются.
*/
/datum/preferences/proc/savefile_needs_update(savefile/S)
	var/savefile_version
	S["version"] >> savefile_version
	return player_save_version_status(savefile_version)

/proc/player_save_version_status(savefile_version)
	if(!isnum(savefile_version) || savefile_version < SAVEFILE_VERSION_MIN || savefile_version > SAVEFILE_VERSION_MAX)
		return -2
	if(savefile_version < SAVEFILE_VERSION_MAX)
		return savefile_version
	return -1

/datum/preferences/proc/update_preferences(current_version, savefile/S)
	if(current_version < 30)
		outline_enabled = TRUE
		outline_color = COLOR_THEME_MIDNIGHT
	if(current_version < 46)	//If you remove this, remove force_reset_keybindings() too.
		force_reset_keybindings_direct(TRUE)
		addtimer(CALLBACK(src, PROC_REF(force_reset_keybindings)), 30)	//No mob available when this is run, timer allows user choice.
	if(current_version < 55) //Bitflag toggles don't set their defaults when they're added, always defaulting to off instead.
		toggles |= SOUND_BARK
	if(current_version < 56)
		if("NO_ANTAGS" in be_special)
			toggles |= NO_ANTAG
			be_special -= "NO_ANTAGS"
		for(var/be_special_type in be_special)
			be_special[be_special_type] = 1
	if(current_version < 57)
		if(screentip_pref)
			screentip_pref = SCREENTIP_PREFERENCE_ENABLED
		else
			// Let's give it a little chance okay, change if you don't like still.
			screentip_pref = SCREENTIP_PREFERENCE_CONTEXT_ONLY
	// Input had a bad reception anyways, this way people won't even have to look into it.
	if(current_version < 59)
		hotkeys = TRUE

	// BLUEMOON ADD - миграция кейбинда pixel_tilt
	if(current_version < 62)
		if(GLOB.keybindings_by_name["pixel_tilt"])
			var/has_pixel_tilt = FALSE
			for(var/key in key_bindings)
				if("pixel_tilt" in key_bindings[key])
					has_pixel_tilt = TRUE
					break
			if(!has_pixel_tilt)
				LAZYADD(key_bindings["N"], "pixel_tilt")

	// BLUEMOON ADD - принудительный FPS 120 для фикса лага движения в BYOND 516
	if(current_version < 64)
		clientfps = 120

	// Возможность выключения кастомного цвета для педалей
	if(current_version < 65)
		custom_colors = TOGGLES_DEFAULT_CUSTOM_COLORS

	//Возвращение тильтинга по пикселям
	if(current_version < 66)
		var/static/list/dat_to_check = list("pixel_tilt_east", "pixel_tilt_west")
		for(var/dat_key in dat_to_check)
			var/datum/keybinding/mob/key_dat = GLOB.keybindings_by_name[dat_key]
			if(!key_dat)
				continue
			for(var/button in key_dat.hotkey_keys)
				var/list/hotkey_list = key_bindings[button]
				if(!hotkey_list)
					var/list/temp = list()
					key_bindings[button] = temp
					hotkey_list = temp
				hotkey_list |= dat_key

	// Преф на старый вариант say, OOC, me и прочих окон ввода, которые часто используются
	if(current_version < 67)
		tgui_input_verbs = tgui_input_mode

	if(current_version < 69)
		chat_on_map_looc = TRUE

	if(current_version < 70) // Bitflag toggles don't set their defaults when they're added, always defaulting to off instead.
		toggles |= SOUND_PERSONAL_JUKEBOXES

	if(current_version < 74)
		new_character_creator = TRUE
		charcreation_theme = "modern"

	if(current_version < 75)
		toggles |= SOUND_EMOTE

	if(current_version < 76) // BLUEMOON ADD - новые звуковые тогглы
		mentor_toggles |= SOUND_MENTORHELP
		toggles |= SOUND_FAX

	// На версию 78 пришлись две независимые миграции - дедуп антаг-префов и чистка
	// привязок Subtle. Поля разные, порядок между ними не важен.
	if(current_version < 78)
		// чиним сейвы, испорченные `be_special += role` в окне антаг-префов: каждый
		// клик дописывал ещё одну строку с тем же ключом и значением null, а
		// выключение убирало только одну из них - роль так и оставалась включённой
		var/list/deduped_be_special = list()
		for(var/role in be_special)
			if(role in deduped_be_special)
				continue
			// индексация по ключу всегда попадает в ПЕРВОЕ вхождение, а его-то
			// старый код и держал в актуальном состоянии
			var/priority = be_special[role]
			deduped_be_special[role] = isnull(priority) ? ANTAG_PRIORITY_LOW : priority
		be_special = deduped_be_special

	if(current_version < 78) // Удаление Subtle и замена клавиш
		var/static/list/commands_to_clear = list(
			"Subtle",
			"Subtle_Indicator",
			"Subtler",
			"Subtler (Indicatored)",
			"subtler_indicatored",
			"Subtler Target",
			"subtler_target",
			"Subtler Target (Indicator)",
			"subtler_target_indicatored",
		)
		// Чистим старые привязки клавиш
		for(var/key in key_bindings)
			var/list/commands = key_bindings[key]
			for(var/command_to_clear in commands_to_clear)
				commands -= command_to_clear
		// Находим и устанавливаем новые
		for(var/command_to_set in commands_to_clear)
			var/datum/keybinding/KB = GLOB.keybindings_by_name[command_to_set]
			if(!KB)
				continue
			for(var/HK in KB.hotkey_keys)
				LAZYADD(key_bindings[HK], KB.name)

	if(current_version < 80)
		ENABLE_BITFIELD(deadmin, DEADMIN_AUTODMENTOR)
		if(CHECK_BITFIELD(mentor_toggles, (1<<6)))
			ENABLE_BITFIELD(mentor_toggles, DEMENTOR_ON_LOGIN)
			DISABLE_BITFIELD(mentor_toggles, (1<<6))

	if(current_version < 82) // BLUEMOON ADD - звук кнопок способностей включён по умолчанию
		sound_toggles |= SOUND_BUTTONS

	if(current_version < 83) // Переносим часики экспедиторов
		var/playtime_summ = (exp["Expeditor"] || 0) + (exp["Vanguard operative"] || 0)

		if(playtime_summ > 0)
			exp["Vanguard Operative"] = (exp["Vanguard Operative"] || 0) + playtime_summ

		exp -= "Expeditor"
		exp -= "Vanguard operative"

	// уже включённая антаг-роль поднимает порог согласия, так что HK-47 его не меняет
	if(current_version < 85 && antag_opt_in_prefs_force_minimum(src) && !(ROLE_HK47 in be_special))
		be_special[ROLE_HK47] = ANTAG_PRIORITY_HIGH

	if(current_version < 86 && antag_opt_in_prefs_force_minimum(src) && !(ROLE_BROTHER in be_special))
		be_special[ROLE_BROTHER] = ANTAG_PRIORITY_HIGH

	if(current_version < 88)
		dynamic_window_size = initial(dynamic_window_size)

	if(current_version < 89 && path)
		pending_savefile_version = null
		var/account_key = player_save_ckey()
		if(!migrate_personal_album_to_pda_cloud(account_key))
			// Остальные настройки сохраняются штатно, а перенос повторится при следующей загрузке.
			pending_savefile_version = 88
			log_game("Не завершён перенос личного фотоальбома в облако ПДА для [account_key].")

	if(current_version < 93 && isnull(show_in_who))
		show_in_who = TRUE

	if(current_version < 94)
		// Миграция старой версии: TTS включён по умолчанию, но флаг живёт в sound_toggles.
		sound_toggles |= SOUND_TTS

	if(current_version < 95)
		// SOUND_TTS ранее ошибочно жил в toggles как 1<<24; это переполняло 24-битную мантиссу DM float.
		// Переносим выбор игрока в sound_toggles и снимаем старый бит из toggles.
		var/legacy_tts_enabled = current_version < 94 || !!(toggles & 16777216)
		if(legacy_tts_enabled)
			sound_toggles |= SOUND_TTS
		else
			sound_toggles &= ~SOUND_TTS
		toggles &= ~16777216

	if(current_version < 96)
		// Однократно включаем TTS в существующих профилях; последующее отключение игроком сохраняется.
		sound_toggles |= SOUND_TTS

/datum/preferences/proc/update_character(current_version, savefile/S, datum/player_save_document/document)
	if(current_version < 19)
		pda_style = "mono"
	if(current_version < 20)
		pda_color = "#808000"
	if((current_version < 21) && features["meat_type"] && (features["meat_type"] == null))
		features["meat_type"] = "Mammalian"
	if(current_version < 22)

		job_preferences = list() //It loaded null from nonexistant savefile field.

		var/job_civilian_high = 0
		var/job_civilian_med = 0
		var/job_civilian_low = 0

		var/job_medsci_high = 0
		var/job_medsci_med = 0
		var/job_medsci_low = 0

		var/job_engsec_high = 0
		var/job_engsec_med = 0
		var/job_engsec_low = 0

		S["job_civilian_high"] >> job_civilian_high
		S["job_civilian_med"] >> job_civilian_med
		S["job_civilian_low"] >> job_civilian_low
		S["job_medsci_high"] >> job_medsci_high
		S["job_medsci_med"] >> job_medsci_med
		S["job_medsci_low"] >> job_medsci_low
		S["job_engsec_high"] >> job_engsec_high
		S["job_engsec_med"] >> job_engsec_med
		S["job_engsec_low"] >> job_engsec_low

		//Can't use SSjob here since this happens right away on login
		for(var/job in subtypesof(/datum/job))
			var/datum/job/J = job
			var/new_value
			var/fval = initial(J.flag)
			switch(initial(J.department_flag))
				if(CIVILIAN)
					if(job_civilian_high & fval)
						new_value = JP_HIGH
					else if(job_civilian_med & fval)
						new_value = JP_MEDIUM
					else if(job_civilian_low & fval)
						new_value = JP_LOW
				if(MEDSCI)
					if(job_medsci_high & fval)
						new_value = JP_HIGH
					else if(job_medsci_med & fval)
						new_value = JP_MEDIUM
					else if(job_medsci_low & fval)
						new_value = JP_LOW
				if(ENGSEC)
					if(job_engsec_high & fval)
						new_value = JP_HIGH
					else if(job_engsec_med & fval)
						new_value = JP_MEDIUM
					else if(job_engsec_low & fval)
						new_value = JP_LOW
			if(new_value)
				job_preferences["[initial(J.title)]"] = new_value
	else if(current_version < 23) // we are fixing a gamebreaking bug.
		job_preferences = list() //It loaded null from nonexistant savefile field.

	if(current_version < 25)
		var/digi
		S["feature_lizard_legs"] >> digi
		if(digi == "Digitigrade Legs")
			WRITE_FILE(S["feature_lizard_legs"], "Digitigrade")

	if(current_version < 26)
		var/vr_path = "data/player_saves/[parent.ckey[1]]/[parent.ckey]/vore/character[default_slot].json"
		if(fexists(vr_path))
			var/list/json_from_file = json_decode(file2text(vr_path))
			if(json_from_file)
				if(json_from_file["digestable"])
					vore_flags |= DIGESTABLE
				if(json_from_file["devourable"])
					vore_flags |= DEVOURABLE
				if(json_from_file["feeding"])
					vore_flags |= FEEDING
				if(json_from_file["lickable"])
					vore_flags |= LICKABLE
				belly_prefs = json_from_file["belly_prefs"]
				vore_taste = json_from_file["vore_taste"]

		for(var/V in all_quirks) // quirk migration
			switch(V)
				if("Acute hepatic pharmacokinesis")
					cit_toggles &= ~(PENIS_ENLARGEMENT)
					cit_toggles &= ~(BREAST_ENLARGEMENT)
					cit_toggles |= FORCED_FEM
					cit_toggles |= FORCED_MASC
					all_quirks -= V
				if("Crocin Immunity")
					cit_toggles |= NO_APHRO
					all_quirks -= V
				if("Buns of Steel")
					cit_toggles |= NO_ASS_SLAP
					all_quirks -= V

		if(features["meat_type"] == "Inesct")
			features["meat_type"] = "Insect"

	if(current_version < 27)
		var/tennis
		S["feature_balls_shape"] >> tennis
		if(tennis == "Hidden")
			features["balls_visibility"] = GEN_VISIBLE_NEVER

	if(current_version < 28)
		var/hockey
		S["feature_cock_shape"] >> hockey
		var/list/malformed_hockeys = list("Taur, Flared" = "Flared", "Taur, Knotted" = "Knotted", "Taur, Tapered" = "Tapered")
		if(malformed_hockeys[hockey])
			features["cock_shape"] = malformed_hockeys[hockey]
			features["cock_taur"] = TRUE

	if(current_version < 29)
		var/digestable
		var/devourable
		var/feeding
		var/lickable
		S["digestable"] >> digestable
		S["devourable"] >> devourable
		S["feeding"] >> feeding
		S["lickable"] >> lickable
		if(digestable)
			vore_flags |= DIGESTABLE
		if(devourable)
			vore_flags |= DEVOURABLE
		if(feeding)
			vore_flags |= FEEDING
		if(lickable)
			vore_flags |= LICKABLE

	if(current_version < 30)
		switch(features["taur"])
			if("Husky", "Lab", "Shepherd", "Fox", "Wolf")
				features["taur"] = "Canine"
			if("Panther", "Tiger")
				features["taur"] = "Feline"
			if("Cow")
				features["taur"] = "Cow (Spotted)"

	if(current_version < 31)
		S["wing_color"] >> features["wings_color"]
		S["horn_color"] >> features["horns_color"]

	if(current_version < 33)
		features["flavor_text"]			= strip_html_simple(features["flavor_text"], MAX_FLAVOR_LEN, TRUE)
		features["silicon_flavor_text"]			= strip_html_simple(features["silicon_flavor_text"], MAX_FLAVOR_LEN, TRUE)
		features["ooc_notes"]			= strip_html_simple(features["ooc_notes"], MAX_FLAVOR_LEN, TRUE)

	if(current_version < 35)
		if(S["species"] == "lizard")
			features["mam_snouts"] = features["snout"]

	if(current_version < 36) //introduction of heterochromia
		left_eye_color = S["eye_color"]
		right_eye_color = S["eye_color"]

	if(current_version < 37) //introduction of chooseable eye types/sprites
		if(S["species"] == "insect")
			left_eye_color = "#000000"
			right_eye_color = "#000000"
			if(chosen_limb_id == "moth" || chosen_limb_id == "moth_not_greyscale") //these actually have slightly different eyes!
				eye_type = "moth"
			else
				eye_type = "insect"

	if(current_version < 38) //further eye sprite changes
		if(S["species"] == "plasmaman")
			left_eye_color = "#FFC90E"
			right_eye_color = "#FFC90E"
		else
			if(S["species"] == "skeleton")
				left_eye_color = "#BAB99E"
				right_eye_color = "#BAB99E"

	if(current_version < 43) //extreme changes to how things are coloured (the introduction of the advanced coloring system)
		features["color_scheme"] = OLD_CHARACTER_COLORING //disable advanced coloring system by default
		for(var/feature in features)
			var/feature_value = features[feature]
			if(feature_value)
				var/ref_list = GLOB.mutant_reference_list[feature]
				if(ref_list)
					var/datum/sprite_accessory/accessory = ref_list[feature_value]
					if(accessory)
						var/mutant_string = accessory.mutant_part_string
						if(!mutant_string)
							if(istype(accessory, /datum/sprite_accessory/mam_body_markings))
								mutant_string = "mam_body_markings"
						var/primary_string = "[mutant_string]_primary"
						var/secondary_string = "[mutant_string]_secondary"
						var/tertiary_string = "[mutant_string]_tertiary"
						if(accessory.color_src == MATRIXED && !accessory.matrixed_sections && feature_value != "None")
							message_admins("Sprite Accessory Failure (migration from [current_version] to 39): Accessory [accessory.type] is a matrixed item without any matrixed sections set!")
							continue
						var/primary_exists = features[primary_string]
						var/secondary_exists = features[secondary_string]
						var/tertiary_exists = features[tertiary_string]
						if(accessory.color_src == MATRIXED && !primary_exists && !secondary_exists && !tertiary_exists)
							features[primary_string] = features["mcolor"]
							features[secondary_string] = features["mcolor2"]
							features[tertiary_string] = features["mcolor3"]
						else if(accessory.color_src == MUTCOLORS && !primary_exists)
							features[primary_string] = features["mcolor"]
						else if(accessory.color_src == MUTCOLORS2 && !secondary_exists)
							features[secondary_string] = features["mcolor2"]
						else if(accessory.color_src == MUTCOLORS3 && !tertiary_exists)
							features[tertiary_string] = features["mcolor3"]

		features["color_scheme"] = OLD_CHARACTER_COLORING //advanced is off by default

	if(current_version < 47) //loadout save gets changed to json
		var/text_to_load
		S["loadout"] >> text_to_load
		var/list/saved_loadout_paths = splittext(text_to_load, "|")
		//MAXIMUM_LOADOUT_SAVES save slots per loadout now
		for(var/i=1, i<= MAXIMUM_LOADOUT_SAVES, i++)
			loadout_data["SAVE_[i]"] = list()
		for(var/some_gear_item in saved_loadout_paths)
			if(!ispath(text2path(some_gear_item)))
				log_game("Failed to copy item [some_gear_item] to new loadout system when migrating from version [current_version] to 40, issue: item is not a path")
				continue
			var/datum/gear/gear_item = text2path(some_gear_item)
			if(!(initial(gear_item.loadout_flags) & LOADOUT_CAN_COLOR_POLYCHROMIC))
				loadout_data["SAVE_1"] += list(list(LOADOUT_ITEM = some_gear_item)) //for the migration we put their old save into the first save slot, which is loaded by default!
			else
				//the same but we setup some new polychromic data  (you can't get the initial value for a list so we have to do this horrible thing here)
				var/datum/gear/temporary_gear_item = new gear_item
				loadout_data["SAVE_1"] += list(list(LOADOUT_ITEM = some_gear_item, LOADOUT_COLOR = temporary_gear_item.loadout_initial_colors))
				qdel(temporary_gear_item)
			//it's double packed into a list because += will union the two lists contents

		S["loadout"] = loadout_data

	if(current_version < 48) //unlockable loadout items but we need to clear bad data from a mistake
		S["unlockable_loadout"] = list()

	if(current_version < 50)
		var/list/L
		S["be_special"] >> L
		if(islist(L))
			L -= ROLE_INTEQ
		S["be_special"] << L

	if(current_version < 51) //humans can have digi legs now, make sure they dont default to them or human players will murder me in my sleep
		if(S["species"] == SPECIES_HUMAN)
			features["legs"] = "Plantigrade"

	if(current_version < 52) // rp markings means markings are now stored as a list, lizard markings now mam like the rest
		var/marking_type
		var/species_id = S["species"]
		var/datum/species/actual_species = GLOB.species_datums[species_id]

		// convert lizard markings to lizard markings
		if(species_id == SPECIES_LIZARD && S["feature_lizard_body_markings"])
			features["mam_body_markings"] = features["body_markings"]

		// convert mam body marking data to the new rp marking data
		if(actual_species.mutant_bodyparts["mam_body_markings"] && S["feature_mam_body_markings"]) marking_type = "feature_mam_body_markings"

		if(marking_type)
			var/old_marking_value = S[marking_type]
			var/list/color_list = list("#FFFFFF","#FFFFFF","#FFFFFF")

			if(S["feature_mcolor"]) color_list[1] = "#" + S["feature_mcolor"]
			if(S["feature_mcolor2"]) color_list[2] = "#" + S["feature_mcolor2"]
			if(S["feature_mcolor3"]) color_list[3] = "#" + S["feature_mcolor3"]

			var/list/marking_list = list()
			for(var/part in list(ARM_LEFT, ARM_RIGHT, LEG_LEFT, LEG_RIGHT, CHEST, HEAD))
				var/list/copied_color_list = color_list.Copy()
				var/datum/sprite_accessory/mam_body_markings/mam_marking = GLOB.mam_body_markings_list[old_marking_value]
				var/part_name = GLOB.bodypart_names[num2text(part)]
				if(length(mam_marking.covered_limbs) && mam_marking.covered_limbs[part_name])
					var/matrixed_sections = mam_marking.covered_limbs[part_name]
					// just trust me this is fine
					switch(matrixed_sections)
						if(MATRIX_GREEN)
							copied_color_list[1] = copied_color_list[2]
						if(MATRIX_BLUE)
							copied_color_list[1] = copied_color_list[3]
						if(MATRIX_RED_BLUE)
							copied_color_list[2] = copied_color_list[3]
						if(MATRIX_GREEN_BLUE)
							copied_color_list[1] = copied_color_list[2]
							copied_color_list[2] = copied_color_list[3]
				marking_list += list(list(part, old_marking_value, copied_color_list))
			features["mam_body_markings"] = marking_list

	if(current_version < 53)
		parallax = PARALLAX_INSANE

	// Some genius decided to make features update on the loading part, go figure.
	if(current_version < 54)
		var/old_silicon_flavor = S["silicon_feature_flavor_text"]
		if(length(old_silicon_flavor))
			features["feature_silicon_flavor_text"] = old_silicon_flavor
		var/old_flavor_text = S["flavor_text"]
		// If they have the old flavor text but also have the new one, i suppose the new one is more important.
		if(length(old_flavor_text) && !length(features["feature_flavor_text"]))
			features["feature_flavor_text"] = old_flavor_text

	// hey what happened to 55

	// dullahans as a species cease to exist
	if(current_version < 56)
		var/species_id = S["species"]
		if(species_id == SPECIES_DULLAHAN)
			S["species"] = SPECIES_HUMAN
			if(islist(S["all_quirks"]))
				S["all_quirks"] += "Dullahan"
			else
				S["all_quirks"] = list("Dullahan")

	// So, we're already on 57 even though we were meant to be on like, 56? i'm gonna try to correct this,
	// And i'm so sorry for this.
	if(current_version < 58)
		S["screentip_images"] = TRUE // This was meant to default active, i'm so sorry. Turn it off if you must.

	if(current_version < 59.2) //BLUEMOON ADD Удаление квирков веса и перевод их в отдельную переменную
		var/list/quirks = S["all_quirks"]
		if(quirks.Find("Лёгкий"))
			all_quirks.Remove("Лёгкий")
			S["body_weight"] = NAME_WEIGHT_LIGHT
		else if(quirks.Find("Тяжёлый"))
			all_quirks.Remove("Тяжёлый")
			S["body_weight"] = NAME_WEIGHT_HEAVY
		else if(quirks.Find("Сверхтяжёлый"))
			all_quirks.Remove("Сверхтяжёлый")
			S["body_weight"] = NAME_WEIGHT_HEAVY_SUPER

	// BLUEMOON ADD - улучшение эмоут панели
	if(current_version < 60)
		var/list/new_custom_emote_panel = list()
		for(var/emote_key in custom_emote_panel)
			var/emote_name = html_encode(custom_emote_panel[emote_key])
			if(!emote_name)
				continue
			// Если у игрока были эмоуты с одинаковыми названиями, но разными ключами, некоторые из них могут быть потеряны.
			// Но это уже проблемы игрока...
			new_custom_emote_panel[emote_name] = list("type" = TGUI_PANEL_EMOTE_TYPE_DEFAULT, "key" = emote_key)
		custom_emote_panel = new_custom_emote_panel

	if(current_version < 79)
		var/species_id = S["species"]
		if(species_id != SPECIES_XENOHYBRID)
			features["xenohead"] = "None"
			features["xenodorsal"] = "None"
			features["xenotail"] = "None"

	// Quirk selections are saved by display name. Preserve the localized selection.
	if(current_version < 84 && islist(all_quirks) && ("Echolocation" in all_quirks))
		all_quirks -= "Echolocation"
		all_quirks |= /datum/quirk/echolocation::name

	if(current_version < 90 && !syndimatic_character_id && path)
		// Повторное чтение старого слота до пересохранения даёт тот же идентификатор.
		syndimatic_character_id = rustg_hash_string(RUSTG_HASH_SHA256, "syndimatic/[path]/[default_slot]")

	if(current_version < 91)
		security_records = normalize_character_record(security_records)
		medical_records = normalize_character_record(medical_records)

	// Миграция human хвостов в mam_tail.
	if(current_version < 92)
		var/old_tail
		if(S)
			S["feature_human_tail"] >> old_tail
		if(istext(old_tail) && length(old_tail) && old_tail != "None")
			var/existing
			if(S)
				S["feature_mam_tail"] >> existing
			if(isnull(existing) || existing == "None")
				if(S)
					S["feature_mam_tail"] << old_tail
				features["mam_tail"] = old_tail
		if(S)
			S["feature_human_tail"] = null
		features -= "tail_human"
		if(!features["mam_tail"])
			features["mam_tail"] = "None"

	if(current_version < 97)
		// Старые слоты без поля получали FALSE; новое значение по умолчанию TRUE только для новых персонажей.
		if((S || document) && isnull(PLAYER_SAVE_VALUE(S, document, "feature_slime_independent_hair")))
			features["slime_independent_hair"] = FALSE

	if(current_version < 98)
		// Возвращаем временный ID из разделения стартовых слаймов к совместимому ID обычного вида.
		if((S || document) && PLAYER_SAVE_VALUE(S, document, "species") == "slimepeople")
			pref_species = new /datum/species/jelly/roundstartslime

/datum/preferences/proc/load_path(ckey,filename="preferences.sav")
	if(!ckey)
		return
	path = "data/player_saves/[ckey[1]]/[ckey]/[filename]"
	vr_path = "data/player_saves/[ckey[1]]/[ckey]/vore"

/datum/preferences/proc/read_preferences(bypass_cooldown = FALSE)
	if(!path)
		return FALSE
	if(!bypass_cooldown)
		if(world.time < loadprefcooldown)
			if(istype(parent))
				to_chat(parent, "<span class='warning'>You're attempting to load your preferences a little too fast. Wait half a second, then try again.</span>")
			return FALSE
		COOLDOWN_START(src, loadprefcooldown, PREF_LOAD_COOLDOWN)
	if(!player_save_exists())
		return FALSE

	// Буфер склейки держит правки, которых на диске ещё нет. Читать поверх них - значит
	// затереть свежее значение старым в переменной датума, а потом дописать старое же
	// на диск при сбросе буфера. Дописываем до чтения, чтобы диск был авторитетом.
	flush_single_prefs()

	var/datum/player_save_document/document
	var/savefile/S
	var/needs_update
	var/datum/player_save_json/account/storage = get_player_save_storage()
	if(storage?.legacy_only())
		// До переноса корень читается из копии .sav, как на старом формате, без разбора анкет.
		S = storage.legacy_view("/")
		if(!S)
			player_save_error(storage.error)
			return FALSE
		needs_update = savefile_needs_update(S)
		if(needs_update == -2 && length(S.dir) > 1)
			player_save_error("Неподдерживаемая версия старого сохранения")
		else if(needs_update >= 0)
			// Обновление версии переписывает все анкеты - оно идёт по перенесённому JSON.
			S = null
	if(!S)
		document = open_player_document()
		if(!document)
			return FALSE
		needs_update = player_save_version_status(document.read("version"))
		if(needs_update >= 0)
			S = open_player_save("/")
			if(!S)
				return FALSE
			document = null
			needs_update = savefile_needs_update(S)
	if(needs_update == -2)		//fatal, can't load any data
		return FALSE

	. = TRUE

	READ_PLAYER_SAVE(S, document, "show_in_who", show_in_who)

	//general preferences
	READ_PLAYER_SAVE(S, document, "ooccolor", ooccolor)
	READ_PLAYER_SAVE(S, document, "aooccolor", aooccolor)
	READ_PLAYER_SAVE(S, document, "ooc_nickname", ooc_nickname)
	READ_PLAYER_SAVE(S, document, "ooc_icon", ooc_icon)
	READ_PLAYER_SAVE(S, document, "ooc_effect", ooc_effect)
	READ_PLAYER_SAVE(S, document, "lastchangelog", lastchangelog)
	READ_PLAYER_SAVE(S, document, "lastchangelog_date", lastchangelog_date)
	READ_PLAYER_SAVE(S, document, "UI_style", UI_style)
	READ_PLAYER_SAVE(S, document, "outline_color", outline_color)
	READ_PLAYER_SAVE(S, document, "outline_enabled", outline_enabled)
	READ_PLAYER_SAVE(S, document, "screentip_pref", screentip_pref)
	READ_PLAYER_SAVE(S, document, "screentip_color", screentip_color)
	READ_PLAYER_SAVE(S, document, "screentip_images", screentip_images)
	READ_PLAYER_SAVE(S, document, "hotkeys", hotkeys)
	READ_PLAYER_SAVE(S, document, "chat_on_map", chat_on_map)
	READ_PLAYER_SAVE(S, document, "chat_on_map_looc", chat_on_map_looc)
	READ_PLAYER_SAVE(S, document, "max_chat_length", max_chat_length)
	READ_PLAYER_SAVE(S, document, "see_chat_non_mob", see_chat_non_mob)
	READ_PLAYER_SAVE(S, document, "runechat_anim", runechat_anim)
	READ_PLAYER_SAVE(S, document, "runechat_speech_fx", runechat_speech_fx)
	READ_PLAYER_SAVE(S, document, "runechat_lifespan_percent", runechat_lifespan_percent)
	READ_PLAYER_SAVE(S, document, "runechat_text_size", runechat_text_size)
	READ_PLAYER_SAVE(S, document, "runechat_font", runechat_font)
	READ_PLAYER_SAVE(S, document, "runechat_backdrop", runechat_backdrop)
	READ_PLAYER_SAVE(S, document, "runechat_outline", runechat_outline)
	READ_PLAYER_SAVE(S, document, "runechat_outline_color", runechat_outline_color)
	READ_PLAYER_SAVE(S, document, "runechat_opacity", runechat_opacity)
	READ_PLAYER_SAVE(S, document, "runechat_color_mode", runechat_color_mode)
	READ_PLAYER_SAVE(S, document, "runechat_custom_color", runechat_custom_color)
	READ_PLAYER_SAVE(S, document, "runechat_width", runechat_width)
	READ_PLAYER_SAVE(S, document, "runechat_exit", runechat_exit)
	READ_PLAYER_SAVE(S, document, "runechat_stack_limit", runechat_stack_limit)
	READ_PLAYER_SAVE(S, document, "runechat_show_whisper", runechat_show_whisper)
	READ_PLAYER_SAVE(S, document, "runechat_show_self", runechat_show_self)
	READ_PLAYER_SAVE(S, document, "runechat_show_icons", runechat_show_icons)
	READ_PLAYER_SAVE(S, document, "tgui_fancy", tgui_fancy)
	READ_PLAYER_SAVE(S, document, "tgui_lock", tgui_lock)
	READ_PLAYER_SAVE(S, document, "tgui_input_mode", tgui_input_mode)
	READ_PLAYER_SAVE(S, document, "tgui_input_verbs", tgui_input_verbs)
	READ_PLAYER_SAVE(S, document, "tgui_large_buttons", tgui_large_buttons)
	READ_PLAYER_SAVE(S, document, "tgui_swapped_buttons", tgui_swapped_buttons)
	READ_PLAYER_SAVE(S, document, "tgui_panel_theme", tgui_panel_theme)
	READ_PLAYER_SAVE(S, document, "tgui_panel_state", tgui_panel_state)
	READ_PLAYER_SAVE(S, document, "character_setup_theme", character_setup_theme)
	READ_PLAYER_SAVE(S, document, "character_setup_single_view", character_setup_single_view)
	READ_PLAYER_SAVE(S, document, "character_setup_appearance_split_view", character_setup_appearance_split_view)
	READ_PLAYER_SAVE(S, document, "character_setup_autosave", character_setup_autosave)
	READ_PLAYER_SAVE(S, document, "character_setup_preset_autosave", character_setup_preset_autosave)
	READ_PLAYER_SAVE(S, document, "character_slot_name_replace", character_slot_name_replace)
	READ_PLAYER_SAVE(S, document, "ui_zoom_preferences", ui_zoom_preferences)
	READ_PLAYER_SAVE(S, document, "vending_layouts", vending_layouts)
	READ_PLAYER_SAVE(S, document, "podlauncher_presets", podlauncher_presets)
	READ_PLAYER_SAVE(S, document, "windowflash", windowflashing)
	READ_PLAYER_SAVE(S, document, "adminhelp_windowflash", adminhelp_windowflash)
	READ_PLAYER_SAVE(S, document, "windownoise", windownoise)
	READ_PLAYER_SAVE(S, document, "examine_headshots", examine_headshots)
	READ_PLAYER_SAVE(S, document, "syndimatic_notifications", syndimatic_notifications)
	READ_PLAYER_SAVE(S, document, "syndimatic_follow_notifications", syndimatic_follow_notifications)
	READ_PLAYER_SAVE(S, document, "syndimatic_photo_limit", syndimatic_photo_limit)
	READ_PLAYER_SAVE(S, document, "mood_vignette", mood_vignette)
	READ_PLAYER_SAVE(S, document, "action_buttons_hide_on_spawn", action_buttons_hide_on_spawn)
	READ_PLAYER_SAVE(S, document, "action_buttons_screen_locs", action_buttons_screen_locs)
	READ_PLAYER_SAVE(S, document, "be_special", be_special)
	READ_PLAYER_SAVE(S, document, "be_special_stage_disabled", be_special_stage_disabled)
	var/ghost_antag_preferences_initialized
	READ_PLAYER_SAVE(S, document, "ghost_antag_preferences_initialized", ghost_antag_preferences_initialized)
	READ_PLAYER_SAVE(S, document, "antag_opt_in_notice_seen", antag_opt_in_notice_seen)

	//SKYRAT CHANGES BEGIN
	READ_PLAYER_SAVE(S, document, "see_chat_emotes", see_chat_emotes)
	//SKYRAT CHANGES END

	READ_PLAYER_SAVE(S, document, "default_slot", default_slot)
	READ_PLAYER_SAVE(S, document, "chat_toggles", chat_toggles)
	READ_PLAYER_SAVE(S, document, "toggles", toggles)
	READ_PLAYER_SAVE(S, document, "sound_toggles", sound_toggles)
	READ_PLAYER_SAVE(S, document, "custom_colors", custom_colors)
	READ_PLAYER_SAVE(S, document, "deadmin", deadmin)
	READ_PLAYER_SAVE(S, document, "ticket_nickname", ticket_nickname)
	READ_PLAYER_SAVE(S, document, "ghost_form", ghost_form)
	READ_PLAYER_SAVE(S, document, "ghost_orbit", ghost_orbit)
	READ_PLAYER_SAVE(S, document, "ghost_accs", ghost_accs)
	READ_PLAYER_SAVE(S, document, "ghost_others", ghost_others)
	READ_PLAYER_SAVE(S, document, "preferred_map", preferred_map)
	READ_PLAYER_SAVE(S, document, "ignoring", ignoring)
	READ_PLAYER_SAVE(S, document, "hearted_until", hearted_until)
	sync_hearted_pref(src)
	READ_PLAYER_SAVE(S, document, "inquisitive_ghost", inquisitive_ghost)
	health_analyzer_chat = FALSE
	READ_PLAYER_SAVE(S, document, "health_analyzer_chat", health_analyzer_chat)
	health_analyzer_chat = !!health_analyzer_chat
	READ_PLAYER_SAVE(S, document, "uses_glasses_colour", uses_glasses_colour)
	READ_PLAYER_SAVE(S, document, "auto_capitalize_enabled", auto_capitalize_enabled)
	READ_PLAYER_SAVE(S, document, "surgical_disable_radial", surgical_disable_radial) // BLUEMOON ADD
	READ_PLAYER_SAVE(S, document, "neural_interface_visibility", neural_interface_visibility) // BLUEMOON ADD
	READ_PLAYER_SAVE(S, document, "chem_dispenser_classic_view", chem_dispenser_classic_view) // BLUEMOON ADD
	READ_PLAYER_SAVE(S, document, "chem_dispenser_use_reagent_color", chem_dispenser_use_reagent_color) // BLUEMOON ADD
	READ_PLAYER_SAVE(S, document, "chem_dispenser_show_icons", chem_dispenser_show_icons) // BLUEMOON ADD
	READ_PLAYER_SAVE(S, document, "chem_dispenser_alphabetical_sort", chem_dispenser_alphabetical_sort) // BLUEMOON ADD
	READ_PLAYER_SAVE(S, document, "ie_classic_circuit_ui", ie_classic_circuit_ui) // BLUEMOON ADD
	READ_PLAYER_SAVE(S, document, "color_presets_tint", color_presets_tint) // BLUEMOON ADD
	READ_PLAYER_SAVE(S, document, "color_presets_hsv", color_presets_hsv) // BLUEMOON ADD
	READ_PLAYER_SAVE(S, document, "color_presets_matrix", color_presets_matrix) // BLUEMOON ADD
	READ_PLAYER_SAVE(S, document, "clientfps", clientfps)
	READ_PLAYER_SAVE(S, document, "sound_reverb", sound_reverb)
	READ_PLAYER_SAVE(S, document, "sound_volume_master", sound_volume_master)
	READ_PLAYER_SAVE(S, document, "sound_volume_buttons", sound_volume_buttons)
	READ_PLAYER_SAVE(S, document, "sound_volume_midi", sound_volume_midi)
	READ_PLAYER_SAVE(S, document, "sound_volume_ambience", sound_volume_ambience)
	READ_PLAYER_SAVE(S, document, "sound_volume_ship_ambience", sound_volume_ship_ambience)
	READ_PLAYER_SAVE(S, document, "sound_volume_announcements", sound_volume_announcements)
	READ_PLAYER_SAVE(S, document, "sound_volume_bark", sound_volume_bark)
	READ_PLAYER_SAVE(S, document, "sound_volume_prayers", sound_volume_prayers)
	READ_PLAYER_SAVE(S, document, "sound_volume_adminhelp", sound_volume_adminhelp)
	READ_PLAYER_SAVE(S, document, "sound_volume_instruments", sound_volume_instruments)
	READ_PLAYER_SAVE(S, document, "sound_volume_jukeboxes", sound_volume_jukeboxes)
	READ_PLAYER_SAVE(S, document, "sound_volume_personal_jukeboxes", sound_volume_personal_jukeboxes)
	READ_PLAYER_SAVE(S, document, "sound_volume_heretic_dance", sound_volume_heretic_dance)
	READ_PLAYER_SAVE(S, document, "sound_volume_heretic_sky", sound_volume_heretic_sky)
	READ_PLAYER_SAVE(S, document, "sound_volume_emote", sound_volume_emote)
	READ_PLAYER_SAVE(S, document, "sound_volume_mentorhelp", sound_volume_mentorhelp)
	READ_PLAYER_SAVE(S, document, "sound_volume_fax", sound_volume_fax)
	READ_PLAYER_SAVE(S, document, "mentor_toggles", mentor_toggles)
	READ_PLAYER_SAVE(S, document, "parallax", parallax)
	READ_PLAYER_SAVE(S, document, "blink_display", blink_display)
	READ_PLAYER_SAVE(S, document, "ambientocclusion", ambientocclusion)
	READ_PLAYER_SAVE(S, document, "ash_storm_particles", ash_storm_particles)
	READ_PLAYER_SAVE(S, document, "lighting_blur", lighting_blur)
	READ_PLAYER_SAVE(S, document, "visibility_fade", visibility_fade)
	READ_PLAYER_SAVE(S, document, "visibility_transition", visibility_transition)
	READ_PLAYER_SAVE(S, document, "multiz_performance", multiz_performance)
	READ_PLAYER_SAVE(S, document, "multiz_parallax", multiz_parallax)
	READ_PLAYER_SAVE(S, document, "lighting_brightness", lighting_brightness)
	READ_PLAYER_SAVE(S, document, "lighting_lamp_brightness", lighting_lamp_brightness)
	READ_PLAYER_SAVE(S, document, "lighting_bloom_intensity", lighting_bloom_intensity)
	READ_PLAYER_SAVE(S, document, "lighting_quality", lighting_quality)
	READ_PLAYER_SAVE(S, document, "nearsigh_darkening", nearsigh_darkening)
	READ_PLAYER_SAVE(S, document, "auto_fit_viewport", auto_fit_viewport)
	READ_PLAYER_SAVE(S, document, "widescreenpref", widescreenpref)
	READ_PLAYER_SAVE(S, document, "fullscreen", fullscreen)
	READ_PLAYER_SAVE(S, document, "long_strip_menu", long_strip_menu)
	READ_PLAYER_SAVE(S, document, "amplify_department_radio", amplify_department_radio)
	READ_PLAYER_SAVE(S, document, "alt_click_turf_mode", alt_click_turf_mode)
	// не right_click_menu: под ним тест-мерж записал «сразу действие» всем, кто не выбирал
	READ_PLAYER_SAVE(S, document, "right_click_mode", right_click_choice)
	READ_PLAYER_SAVE(S, document, "right_click_notice_seen", right_click_notice_seen)
	READ_PLAYER_SAVE(S, document, "shift_right_click_mode", shift_right_click_choice)
	READ_PLAYER_SAVE(S, document, "context_menu_style", context_menu_style)
	READ_PLAYER_SAVE(S, document, "pixel_size", pixel_size)
	READ_PLAYER_SAVE(S, document, "scaling_method", scaling_method)
	READ_PLAYER_SAVE(S, document, "hud_toggle_flash", hud_toggle_flash)
	READ_PLAYER_SAVE(S, document, "hud_toggle_color", hud_toggle_color)
	READ_PLAYER_SAVE(S, document, "menuoptions", menuoptions)
	READ_PLAYER_SAVE(S, document, "enable_tips", enable_tips)
	READ_PLAYER_SAVE(S, document, "tip_delay", tip_delay)

	// Custom hotkeys
	READ_PLAYER_SAVE(S, document, "key_bindings", key_bindings)
	READ_PLAYER_SAVE(S, document, "modless_key_bindings", modless_key_bindings)

	//citadel code
	READ_PLAYER_SAVE(S, document, "arousable", arousable)
	READ_PLAYER_SAVE(S, document, "sexknotting", sexknotting) // BLUEMOON ADD
	READ_PLAYER_SAVE(S, document, "panel_tab_toggles", panel_tab_toggles)
	READ_PLAYER_SAVE(S, document, "dynamic_window_size", dynamic_window_size)
	READ_PLAYER_SAVE(S, document, "compact_custom_tab", compact_custom_tab)
	READ_PLAYER_SAVE(S, document, "screenshake", screenshake)
	READ_PLAYER_SAVE(S, document, "damagescreenshake", damagescreenshake)
	READ_PLAYER_SAVE(S, document, "autostand", autostand)
	READ_PLAYER_SAVE(S, document, "cit_toggles", cit_toggles)
	READ_PLAYER_SAVE(S, document, "preferred_chaos_level", preferred_chaos_level)
	READ_PLAYER_SAVE(S, document, "auto_ooc", auto_ooc)
	READ_PLAYER_SAVE(S, document, "no_tetris_storage", no_tetris_storage)
	READ_PLAYER_SAVE(S, document, "recoil_screenshake", recoil_screenshake)

	// Splurt
	READ_PLAYER_SAVE(S, document, "disable_combat_cursor", disable_combat_cursor)
	READ_PLAYER_SAVE(S, document, "disable_combat_mouse_lock", disable_combat_mouse_lock)
	READ_PLAYER_SAVE(S, document, "gfluid_blacklist", gfluid_blacklist)

	READ_PLAYER_SAVE(S, document, "smartlink", smartlink)
	READ_PLAYER_SAVE(S, document, "collapse_empty_character_slots", collapse_empty_character_slots)
	READ_PLAYER_SAVE(S, document, "charcreation_theme", charcreation_theme)
	READ_PLAYER_SAVE(S, document, "modern_button_shape", modern_button_shape)
	READ_PLAYER_SAVE(S, document, "modern_custom_enabled", modern_custom_enabled)
	READ_PLAYER_SAVE(S, document, "modern_custom_bg_primary", modern_custom_bg_primary)
	READ_PLAYER_SAVE(S, document, "modern_custom_bg_secondary", modern_custom_bg_secondary)
	READ_PLAYER_SAVE(S, document, "modern_custom_text_primary", modern_custom_text_primary)
	READ_PLAYER_SAVE(S, document, "modern_custom_text_secondary", modern_custom_text_secondary)
	READ_PLAYER_SAVE(S, document, "modern_custom_button_bg", modern_custom_button_bg)
	READ_PLAYER_SAVE(S, document, "modern_custom_button_hover", modern_custom_button_hover)
	READ_PLAYER_SAVE(S, document, "modern_custom_button_active", modern_custom_button_active)
	READ_PLAYER_SAVE(S, document, "modern_custom_button_text", modern_custom_button_text)
	READ_PLAYER_SAVE(S, document, "modern_custom_border_color", modern_custom_border_color)
	READ_PLAYER_SAVE(S, document, "modern_custom_accent_color", modern_custom_accent_color)
	READ_PLAYER_SAVE(S, document, "modern_custom_bg_pattern", modern_custom_bg_pattern)
	READ_PLAYER_SAVE(S, document, "ui_decoration_level", ui_decoration_level)
	READ_PLAYER_SAVE(S, document, "modern_ui_language", modern_ui_language)
	READ_PLAYER_SAVE(S, document, "use_modern_translations", use_modern_translations)
	READ_PLAYER_SAVE(S, document, "new_character_creator", new_character_creator)
	READ_PLAYER_SAVE(S, document, "view_pixelshift", view_pixelshift)

	//favorite outfits
	READ_PLAYER_SAVE(S, document, "favorite_outfits", favorite_outfits)

	var/list/parsed_favs = list()
	for(var/typetext in favorite_outfits)
		var/datum/outfit/path = text2path(typetext)
		if(ispath(path)) //whatever typepath fails this check probably doesn't exist anymore
			parsed_favs += path
	favorite_outfits = uniqueList(parsed_favs)

	//try to fix any outdated data if necessary
	if(needs_update >= 0)
		update_preferences(needs_update, S)		//needs_update = savefile_version if we need an update (positive integer)

	//Sanitize
	ooccolor = sanitize_ooccolor(sanitize_hexcolor(ooccolor, 6, 1, initial(ooccolor)))
	aooccolor = sanitize_ooccolor(sanitize_hexcolor(aooccolor, 6, 1, initial(aooccolor)))
	ooc_nickname = sanitize_ooc_profile_nickname(ooc_nickname)
	ooc_icon = sanitize_inlist(ooc_icon, GLOB.ooc_profile_icons, OOC_PROFILE_DEFAULT_ICON)
	ooc_effect = sanitize_inlist(ooc_effect, GLOB.ooc_profile_effects, "none")
	outline_color = sanitize_hexcolor(outline_color, 6, 1, initial(outline_color))
	outline_enabled = sanitize_integer(outline_enabled, 0, 1, initial(outline_enabled))
	lastchangelog = sanitize_text(lastchangelog, initial(lastchangelog))
	lastchangelog_date = sanitize_changelog_date(lastchangelog_date)
	antag_opt_in_notice_seen = sanitize_integer(antag_opt_in_notice_seen, FALSE, TRUE, FALSE)
	UI_style = sanitize_inlist(UI_style, GLOB.available_ui_styles, GLOB.available_ui_styles[1])
	hotkeys = sanitize_integer(hotkeys, 0, 1, initial(hotkeys))
	chat_on_map = sanitize_integer(chat_on_map, 0, 1, initial(chat_on_map))
	chat_on_map_looc = sanitize_integer(chat_on_map_looc, 0, 1, initial(chat_on_map_looc))
	max_chat_length = sanitize_integer(max_chat_length, 1, CHAT_MESSAGE_MAX_LENGTH, initial(max_chat_length))
	see_chat_non_mob = sanitize_integer(see_chat_non_mob, 0, 1, initial(see_chat_non_mob))
	sanitize_runechat_prefs()
	tgui_fancy = sanitize_integer(tgui_fancy, 0, 1, initial(tgui_fancy))
	tgui_lock = sanitize_integer(tgui_lock, 0, 1, initial(tgui_lock))
	tgui_input_mode	= sanitize_integer(tgui_input_mode, 0, 1, initial(tgui_input_mode))
	tgui_input_verbs	= sanitize_integer(tgui_input_verbs, 0, 1, initial(tgui_input_verbs))
	tgui_large_buttons	= sanitize_integer(tgui_large_buttons, 0, 1, initial(tgui_large_buttons))
	tgui_swapped_buttons	= sanitize_integer(tgui_swapped_buttons, 0, 1, initial(tgui_swapped_buttons))
	tgui_panel_theme = sanitize_inlist(tgui_panel_theme, list("default", "light", "dark"), initial(tgui_panel_theme))
	tgui_panel_state = sanitize_text(tgui_panel_state, initial(tgui_panel_state))
	character_setup_theme = valid_setup_theme(character_setup_theme) ? character_setup_theme : initial(character_setup_theme)
	character_setup_single_view = sanitize_integer(character_setup_single_view, FALSE, TRUE, initial(character_setup_single_view))
	character_setup_appearance_split_view = sanitize_integer(character_setup_appearance_split_view, FALSE, TRUE, initial(character_setup_appearance_split_view))
	character_setup_autosave = sanitize_integer(character_setup_autosave, FALSE, TRUE, initial(character_setup_autosave))
	character_setup_preset_autosave = sanitize_integer(character_setup_preset_autosave, FALSE, TRUE, initial(character_setup_preset_autosave))
	character_slot_name_replace = sanitize_integer(character_slot_name_replace, FALSE, TRUE, initial(character_slot_name_replace))
	var/list/sanitized_vending_layouts = list()
	if(islist(vending_layouts))
		for(var/machine_key in vending_layouts)
			if(!istext(machine_key))
				continue
			var/machine_type = text2path(machine_key)
			if(!(ispath(machine_type, /obj/machinery/vending) || ispath(machine_type, /obj/machinery/smartfridge) || ispath(machine_type, /obj/machinery/equipment_vendor)))
				continue
			if(vending_layouts[machine_key] in list("grid", "list"))
				sanitized_vending_layouts[machine_key] = vending_layouts[machine_key]
	vending_layouts = sanitized_vending_layouts
	if(length(tgui_panel_state) > 16384)
		tgui_panel_state = initial(tgui_panel_state)
	if(!islist(ui_zoom_preferences))
		ui_zoom_preferences = list()
	else
		var/list/sanitized_ui_zoom_preferences = list()
		var/ui_zoom_count = 0
		for(var/ui_zoom_key in ui_zoom_preferences)
			if(ui_zoom_count >= 64)
				break
			if(!istext(ui_zoom_key))
				continue
			var/safe_ui_zoom_key = copytext(ui_zoom_key, 1, 65)
			if(!length(safe_ui_zoom_key))
				continue
			var/safe_ui_zoom_value = ui_zoom_preferences[ui_zoom_key]
			if(isnum(safe_ui_zoom_value))
				safe_ui_zoom_value = round(clamp(safe_ui_zoom_value, 0.5, 2.0), 0.01)
				sanitized_ui_zoom_preferences[safe_ui_zoom_key] = safe_ui_zoom_value
				ui_zoom_count++
		ui_zoom_preferences = sanitized_ui_zoom_preferences
	action_buttons_screen_locs = sanitize_action_button_positions(action_buttons_screen_locs)
	windowflashing = sanitize_integer(windowflashing, 0, 1, initial(windowflashing))
	adminhelp_windowflash = sanitize_integer(adminhelp_windowflash, 0, 1, initial(adminhelp_windowflash))
	windownoise = sanitize_integer(windownoise, 0, 1, initial(windownoise))
	examine_headshots = sanitize_integer(examine_headshots, 0, 1, initial(examine_headshots))
	syndimatic_notifications = sanitize_integer(syndimatic_notifications, FALSE, TRUE, initial(syndimatic_notifications))
	syndimatic_follow_notifications = sanitize_integer(syndimatic_follow_notifications, FALSE, TRUE, initial(syndimatic_follow_notifications))
	syndimatic_photo_limit = sanitize_integer(syndimatic_photo_limit, 0, SYNDIMATIC_TIER_2_LIMIT, initial(syndimatic_photo_limit))
	mood_vignette = sanitize_integer(mood_vignette, 0, 1, initial(mood_vignette))
	action_buttons_hide_on_spawn = sanitize_integer(action_buttons_hide_on_spawn, 0, 1, initial(action_buttons_hide_on_spawn))
	default_slot = sanitize_integer(default_slot, 1, max_save_slots, initial(default_slot))
	toggles = sanitize_integer(toggles, 0, 33554431, initial(toggles))
	sound_toggles = sanitize_integer(sound_toggles, 0, 16777215, initial(sound_toggles))
	custom_colors = sanitize_integer(custom_colors, 0, 16777215, initial(custom_colors))
	deadmin = sanitize_integer(deadmin, 0, 16777215, initial(deadmin))
	clientfps = sanitize_clientfps(clientfps)
	sound_reverb = sanitize_integer(sound_reverb, 0, 1, initial(sound_reverb))
	sound_volume_master = sanitize_integer(sound_volume_master, 0, 100, initial(sound_volume_master))
	sound_volume_buttons = sanitize_integer(sound_volume_buttons, 0, 100, initial(sound_volume_buttons))
	sound_volume_midi = sanitize_integer(sound_volume_midi, 0, 100, initial(sound_volume_midi))
	sound_volume_ambience = sanitize_integer(sound_volume_ambience, 0, 100, initial(sound_volume_ambience))
	sound_volume_ship_ambience = sanitize_integer(sound_volume_ship_ambience, 0, 100, initial(sound_volume_ship_ambience))
	sound_volume_announcements = sanitize_integer(sound_volume_announcements, 0, 100, initial(sound_volume_announcements))
	sound_volume_bark = sanitize_integer(sound_volume_bark, 0, 100, initial(sound_volume_bark))
	sound_volume_prayers = sanitize_integer(sound_volume_prayers, 0, 100, initial(sound_volume_prayers))
	sound_volume_adminhelp = sanitize_integer(sound_volume_adminhelp, 0, 100, initial(sound_volume_adminhelp))
	sound_volume_instruments = sanitize_integer(sound_volume_instruments, 0, 100, initial(sound_volume_instruments))
	sound_volume_jukeboxes = sanitize_integer(sound_volume_jukeboxes, 0, 100, initial(sound_volume_jukeboxes))
	sound_volume_personal_jukeboxes = sanitize_integer(sound_volume_personal_jukeboxes, 0, 100, initial(sound_volume_personal_jukeboxes))
	sound_volume_heretic_dance = sanitize_integer(sound_volume_heretic_dance, 0, 100, initial(sound_volume_heretic_dance))
	sound_volume_heretic_sky = sanitize_integer(sound_volume_heretic_sky, 0, 100, initial(sound_volume_heretic_sky))
	sound_volume_emote = sanitize_integer(sound_volume_emote, 0, 100, initial(sound_volume_emote))
	sound_volume_mentorhelp = sanitize_integer(sound_volume_mentorhelp, 0, 100, initial(sound_volume_mentorhelp))
	sound_volume_fax = sanitize_integer(sound_volume_fax, 0, 100, initial(sound_volume_fax))
	mentor_toggles = sanitize_integer(mentor_toggles, 0, 16777215, initial(mentor_toggles))
	preferred_chaos_level = sanitize_integer(preferred_chaos_level, 0, 3, 2)
	parallax = sanitize_integer(parallax, PARALLAX_DISABLE, PARALLAX_INSANE, null)
	blink_display = sanitize_integer(blink_display, FALSE, TRUE, TRUE)
	ambientocclusion = sanitize_integer(ambientocclusion, 0, 1, initial(ambientocclusion))
	ash_storm_particles = sanitize_integer(ash_storm_particles, FALSE, TRUE, initial(ash_storm_particles))
	lighting_blur = sanitize_integer(lighting_blur, LIGHTING_BLUR_MIN, LIGHTING_BLUR_MAX, LIGHTING_BLUR_DEFAULT)
	visibility_fade = sanitize_integer(visibility_fade, 0, VISIBILITY_FADE_MAX, VISIBILITY_FADE_DEFAULT)
	visibility_transition = sanitize_integer(visibility_transition, 0, VISIBILITY_TRANSITION_MAX, VISIBILITY_TRANSITION_DEFAULT)
	multiz_performance = sanitize_integer(multiz_performance, MULTIZ_PERFORMANCE_DISABLE, MAX_EXPECTED_Z_DEPTH - 1, initial(multiz_performance))
	multiz_parallax = sanitize_integer(multiz_parallax, 0, 1, initial(multiz_parallax))
	lighting_brightness = sanitize_integer(lighting_brightness, LIGHTING_BRIGHTNESS_MIN, LIGHTING_BRIGHTNESS_MAX, LIGHTING_BRIGHTNESS_DEFAULT)
	lighting_lamp_brightness = sanitize_integer(lighting_lamp_brightness, LIGHTING_LAMP_BRIGHTNESS_MIN, LIGHTING_LAMP_BRIGHTNESS_MAX, LIGHTING_LAMP_BRIGHTNESS_DEFAULT)
	lighting_bloom_intensity = sanitize_integer(lighting_bloom_intensity, LIGHTING_BLOOM_INTENSITY_MIN, LIGHTING_BLOOM_INTENSITY_MAX, LIGHTING_BLOOM_INTENSITY_DEFAULT)
	lighting_quality = sanitize_integer(lighting_quality, LIGHTING_QUALITY_FAST, LIGHTING_QUALITY_HIGH, LIGHTING_QUALITY_DEFAULT)
	auto_fit_viewport = sanitize_integer(auto_fit_viewport, 0, 1, initial(auto_fit_viewport))
	widescreenpref = sanitize_integer(widescreenpref, 0, 1, initial(widescreenpref))
	fullscreen = sanitize_integer(fullscreen, 0, 1, initial(fullscreen))
	long_strip_menu = sanitize_integer(long_strip_menu, 0, 1, initial(long_strip_menu))
	amplify_department_radio = sanitize_integer(amplify_department_radio, FALSE, TRUE, initial(amplify_department_radio))
	alt_click_turf_mode = sanitize_integer(alt_click_turf_mode, ALT_CLICK_TURF_ALWAYS, ALT_CLICK_TURF_NEVER, initial(alt_click_turf_mode))
	// не sanitize_integer: переданный null включает его дефолт 0, и невыбравший получает «сразу действие»
	if(!(right_click_choice in list(RIGHT_CLICK_MODE_ACTION, RIGHT_CLICK_MODE_MENU, RIGHT_CLICK_MODE_NATIVE)))
		right_click_choice = null
	right_click_notice_seen = sanitize_integer(right_click_notice_seen, FALSE, TRUE, FALSE)
	if(!(shift_right_click_choice in list(RIGHT_CLICK_MODE_ACTION, RIGHT_CLICK_MODE_MENU, RIGHT_CLICK_MODE_NATIVE)))
		shift_right_click_choice = null
	context_menu_style = sanitize_context_menu_style(context_menu_style)
	pixel_size = sanitize_integer(pixel_size, PIXEL_SCALING_AUTO, PIXEL_SCALING_3X, initial(pixel_size))
	scaling_method = sanitize_text(scaling_method, initial(scaling_method))
	hud_toggle_flash = sanitize_integer(hud_toggle_flash, 0, 1, initial(hud_toggle_flash))
	hud_toggle_color = sanitize_hexcolor(hud_toggle_color, 6, 1, initial(hud_toggle_color))
	ghost_form = sanitize_inlist(ghost_form, GLOB.ghost_forms, initial(ghost_form))
	ghost_orbit = sanitize_inlist(ghost_orbit, GLOB.ghost_orbits, initial(ghost_orbit))
	ghost_accs = sanitize_inlist(ghost_accs, GLOB.ghost_accs_options, GHOST_ACCS_DEFAULT_OPTION)
	ghost_others = sanitize_inlist(ghost_others, GLOB.ghost_others_options, GHOST_OTHERS_DEFAULT_OPTION)
	menuoptions = SANITIZE_LIST(menuoptions)
	be_special = SANITIZE_LIST(be_special)
	// Поэтапные выключения: только известные роли и этапы, без дублей и пустых
	// списков. У старых сейвов поля ещё нет - тогда роль включена на всех этапах.
	be_special_stage_disabled = SANITIZE_LIST(be_special_stage_disabled)
	for(var/disabled_role in be_special_stage_disabled.Copy())
		var/list/disabled_stages = be_special_stage_disabled[disabled_role]
		if(!(disabled_role in GLOB.special_roles) || !islist(disabled_stages))
			be_special_stage_disabled -= disabled_role
			continue
		var/list/valid_stages = list()
		for(var/disabled_stage in disabled_stages)
			if(disabled_stage in list(ANTAG_STAGE_ROUNDSTART, ANTAG_STAGE_MIDROUND, ANTAG_STAGE_LATEJOIN) && !(disabled_stage in valid_stages))
				valid_stages += disabled_stage
		if(length(valid_stages))
			be_special_stage_disabled[disabled_role] = valid_stages
		else
			be_special_stage_disabled -= disabled_role
	if(!ghost_antag_preferences_initialized)
		// Keep old accounts eligible for the same ghost polls on their first load.
		if(ROLE_ALIEN in be_special)
			var/alien_priority = be_special[ROLE_ALIEN]
			be_special[ROLE_NIGHTMARE] = isnull(alien_priority) ? ANTAG_PRIORITY_LOW : alien_priority
		if(ROLE_TRAITOR in be_special)
			var/traitor_priority = be_special[ROLE_TRAITOR]
			be_special[ROLE_FUGITIVE] = isnull(traitor_priority) ? ANTAG_PRIORITY_LOW : traitor_priority
		be_special[ROLE_SWARMER] = ANTAG_PRIORITY_HIGH
		be_special[ROLE_GLITCH] = ANTAG_PRIORITY_HIGH
	screenshake = sanitize_integer(screenshake, 0, 800, initial(screenshake))
	damagescreenshake = sanitize_integer(damagescreenshake, 0, 2, initial(damagescreenshake))
	autostand = sanitize_integer(autostand, 0, 1, initial(autostand))
	cit_toggles = sanitize_integer(cit_toggles, 0, 16777215, initial(cit_toggles))
	panel_tab_toggles = sanitize_integer(panel_tab_toggles, 0, ALL_INTERACTION_MENU_TABS, initial(panel_tab_toggles))
	dynamic_window_size = sanitize_integer(dynamic_window_size, 0, 1, initial(dynamic_window_size))
	compact_custom_tab = sanitize_integer(compact_custom_tab, 0, 1, initial(compact_custom_tab))
	auto_ooc = sanitize_integer(auto_ooc, 0, 1, initial(auto_ooc))
	no_tetris_storage = sanitize_integer(no_tetris_storage, 0, 1, initial(no_tetris_storage))
	recoil_screenshake = sanitize_integer(recoil_screenshake, 0, 800, initial(recoil_screenshake))
	key_bindings = sanitize_islist(key_bindings, list())
	modless_key_bindings = sanitize_islist(modless_key_bindings, list())
	favorite_outfits = SANITIZE_LIST(favorite_outfits)
	podlauncher_presets = SANITIZE_LIST(podlauncher_presets)
	color_presets_tint = sanitize_color_preset_keys(color_presets_tint) // BLUEMOON ADD
	color_presets_hsv = sanitize_color_preset_keys(color_presets_hsv) // BLUEMOON ADD
	color_presets_matrix = sanitize_color_preset_keys(color_presets_matrix) // BLUEMOON ADD
	screentip_color = sanitize_hexcolor(screentip_color, 6, 1, initial(screentip_color))
	screentip_pref = sanitize_inlist(screentip_pref, GLOB.screentip_pref_options, SCREENTIP_PREFERENCE_ENABLED)
	smartlink = sanitize_integer(smartlink, 0, 1, initial(smartlink)) //BLUEMOON ADD

	//SKYRAT CHANGES BEGIN
	see_chat_emotes	= sanitize_integer(see_chat_emotes, 0, 1, initial(see_chat_emotes))
	auto_capitalize_enabled = sanitize_integer(auto_capitalize_enabled, 0, 1, initial(auto_capitalize_enabled))
	//SKYRAT CHANGES END

	//SPLURT CHANGES BEGIN
	gfluid_blacklist = sanitize_islist(gfluid_blacklist, list())

	collapse_empty_character_slots = sanitize_integer(collapse_empty_character_slots, 0, 1, initial(collapse_empty_character_slots))
	charcreation_theme = sanitize_inlist(charcreation_theme, list("classic", "modern", "modern_classic", "modern_purple", "modern_green", "modern_neutral", "modern_custom"), initial(charcreation_theme))
	modern_button_shape = sanitize_inlist(modern_button_shape, list("rect", "soft", "round"), initial(modern_button_shape))
	modern_custom_enabled = sanitize_integer(modern_custom_enabled, 0, 1, initial(modern_custom_enabled))
	modern_custom_bg_primary = sanitize_hexcolor(modern_custom_bg_primary, 6, 0, initial(modern_custom_bg_primary))
	modern_custom_bg_secondary = sanitize_hexcolor(modern_custom_bg_secondary, 6, 0, initial(modern_custom_bg_secondary))
	modern_custom_text_primary = sanitize_hexcolor(modern_custom_text_primary, 6, 0, initial(modern_custom_text_primary))
	modern_custom_text_secondary = sanitize_hexcolor(modern_custom_text_secondary, 6, 0, initial(modern_custom_text_secondary))
	modern_custom_button_bg = sanitize_hexcolor(modern_custom_button_bg, 6, 0, initial(modern_custom_button_bg))
	modern_custom_button_hover = sanitize_hexcolor(modern_custom_button_hover, 6, 0, initial(modern_custom_button_hover))
	modern_custom_button_active = sanitize_hexcolor(modern_custom_button_active, 6, 0, initial(modern_custom_button_active))
	modern_custom_button_text = sanitize_hexcolor(modern_custom_button_text, 6, 0, initial(modern_custom_button_text))
	modern_custom_border_color = sanitize_hexcolor(modern_custom_border_color, 6, 0, initial(modern_custom_border_color))
	modern_custom_accent_color = sanitize_hexcolor(modern_custom_accent_color, 6, 0, initial(modern_custom_accent_color))
	modern_custom_bg_pattern = sanitize_integer(modern_custom_bg_pattern, 0, 1, initial(modern_custom_bg_pattern))
	ui_decoration_level = sanitize_inlist(ui_decoration_level, list("minimal", "standard", "enhanced"), initial(ui_decoration_level))
	modern_ui_language = sanitize_integer(modern_ui_language, 0, 1, initial(modern_ui_language))
	use_modern_translations = sanitize_integer(use_modern_translations, 0, 1, initial(use_modern_translations))
	new_character_creator = sanitize_integer(new_character_creator, 0, 1, initial(new_character_creator))
	//SPLURT CHANGES END

	verify_keybindings_valid()		// one of these days this will runtime and you'll be glad that i put it in a different proc so no one gets their saves wiped

	if(PLAYER_SAVE_VALUE(S, document, "unlockable_loadout"))
		unlockable_loadout_data = safe_json_decode(PLAYER_SAVE_VALUE(S, document, "unlockable_loadout"))
	else
		unlockable_loadout_data = list()


	return document || S

/datum/preferences/proc/verify_keybindings_valid()
	// Sanitize the actual keybinds to make sure they exist.
	for(var/key in key_bindings)
		if(!islist(key_bindings[key]))
			key_bindings -= key
		var/list/binds = key_bindings[key]
		for(var/bind in binds)
			if(!GLOB.keybindings_by_name[bind])
				binds -= bind
		if(!length(binds))
			key_bindings -= key
	// End
	// I hate copypaste but let's do it again but for modless ones
	for(var/key in modless_key_bindings)
		var/bindname = modless_key_bindings[key]
		if(!GLOB.keybindings_by_name[bindname])
			modless_key_bindings -= key
	ensure_default_keybindings_present()

/datum/preferences/proc/ensure_default_keybindings_present()
	var/list/default_keybindings = hotkeys ? GLOB.hotkey_keybinding_list_by_key : GLOB.classic_keybinding_list_by_key
	if(!islist(default_keybindings))
		return

	var/list/present_keybindings = list()
	for(var/key in key_bindings)
		if(!islist(key_bindings[key]))
			continue
		for(var/bindname in key_bindings[key])
			present_keybindings[bindname] = TRUE

	for(var/key in modless_key_bindings)
		var/bindname = modless_key_bindings[key]
		present_keybindings[bindname] = TRUE

	var/list/missing_keybindings = list()
	for(var/key in default_keybindings)
		var/list/default_binds = default_keybindings[key]
		if(!islist(default_binds))
			continue
		for(var/bindname in default_binds)
			if(present_keybindings[bindname])
				continue
			if(!islist(missing_keybindings[bindname]))
				missing_keybindings[bindname] = list()
			missing_keybindings[bindname] += key

	for(var/bindname in missing_keybindings)
		var/list/default_keys = missing_keybindings[bindname]
		for(var/key in default_keys)
			if(!islist(key_bindings[key]))
				key_bindings[key] = list()
			LAZYADD(key_bindings[key], bindname)
		present_keybindings[bindname] = TRUE


/**
 * Чистое решение: что делать с очередной отложенной записью savefile.
 *
 * Общее для полной записи (pref_queue) и для сброса буфера одиночных записей
 * (single_pref_queue): пачку правок склеиваем в одну запись, но переносить её
 * бесконечно нельзя - игрок, который щёлкает настройки чаще окна склейки, иначе не
 * сохраняется до самого логаута.
 *
 * Возвращает PREF_DEFER_ARM / PREF_DEFER_RESCHEDULE / PREF_DEFER_KEEP.
 */
/proc/pref_defer_decision(timer_id, deadline, now)
	if(!timer_id)
		return PREF_DEFER_ARM
	// Сравниваем "deadline > 0", а не только "now >= deadline": незаряженный срок это 0
	// или null, и в обоих случаях "срок истёк" дало бы TRUE. null в DM не равен нулю, но
	// и "null > 0" тоже FALSE, так что одна проверка закрывает оба случая.
	if(deadline > 0 && now >= deadline)
		return PREF_DEFER_KEEP
	return PREF_DEFER_RESCHEDULE

/**
 * Чистит позиции кнопок действий, приехавшие с диска.
 *
 * Ключ - "[имя действия]_[id]", значение - screen_loc или один из SCRN_OBJ_*. Всё это
 * пишет клиент, перетаскивая кнопки по экрану, поэтому и длину строк, и число записей
 * режем: кнопок у моба бывает под сотню, но набивать savefile мусором произвольного
 * размера нельзя. Возвращает НОВЫЙ список, исходный не трогает.
 */
/proc/sanitize_action_button_positions(list/raw_positions)
	var/list/sanitized = list()
	if(!islist(raw_positions))
		return sanitized
	var/kept = 0
	for(var/position_key in raw_positions)
		if(kept >= ACTION_BUTTON_SAVED_POSITIONS_MAX)
			break
		if(!istext(position_key) || !length(position_key))
			continue
		// Ключ - это "[имя]_[id]", по которому load_position() ищет позицию ЦЕЛИКОМ:
		// обрезанный ключ не совпадёт никогда, то есть обрезка равна молчаливой потере.
		// Слишком длинный ключ поэтому выбрасывается, а не режется. Длина в символах,
		// не в байтах: имена действий кириллические, и байтовый copytext резал бы
		// UTF-8 посреди символа.
		if(length_char(position_key) >= ACTION_BUTTON_SAVED_POSITION_LEN)
			continue
		var/safe_value = raw_positions[position_key]
		if(!istext(safe_value))
			continue
		safe_value = copytext_char(safe_value, 1, ACTION_BUTTON_SAVED_POSITION_LEN)
		if(!length(safe_value))
			continue
		sanitized[position_key] = safe_value
		kept++
	return sanitized

/**
 * Кладёт одиночную запись в буфер склейки.
 *
 * Возвращает TRUE, если ключ в буфере уже лежал - то есть эта запись схлопнулась с
 * предыдущей и на диск уйдёт одна вместо двух.
 */
/proc/pref_pending_absorb(list/pending, key, value)
	if(!islist(pending) || !key)
		return FALSE
	// Проверяем наличие КЛЮЧА, а не значение: в префы легально пишется и null, а
	// pending[key] тогда неотличим от отсутствующего ключа.
	. = (key in pending)
	// Обычное присваивание. Индексированная левая часть с оператором вывода (то есть
	// WRITE_FILE по такому списку) скомпилировалась бы в опкод вывода и испортила список.
	pending[key] = value

/// Кладёт один ключ в буфер склейки, весь буфер уходит одной записью в flush_single_prefs.
/// Швабра зовёт это на каждую отмытую плитку, поэтому здесь диск не трогается.
/// immediate = TRUE записывает сразу, мимо склейки.
/// lazy = TRUE не заводит своего сброса: ключ уедет с ближайшей записью, логаутом или ребутом.
/datum/preferences/proc/save_single_pref(key, value, immediate = FALSE, lazy = FALSE)
	if(!path || !key)
		return FALSE
	buffer_single_pref(key, value, lazy && !immediate)
	if(immediate)
		return flush_single_prefs()
	return TRUE

/**
 * Кладёт ключ в буфер склейки и заряжает (или переносит) сброс буфера на диск.
 *
 * Вынесено из save_single_pref отдельным проком, потому что тут нет ни одного похода
 * на диск: юнит-тест гоняет именно эту половину и ничего за собой не оставляет.
 */
/datum/preferences/proc/buffer_single_pref(key, value, lazy = FALSE)
	if(!key)
		return FALSE
	LAZYINITLIST(pending_single_prefs)
	pref_pending_absorb(pending_single_prefs, key, value)
	if(lazy)
		return TRUE
	// Полная запись уже стоит в очереди: она откроет тот же файл и допишет буфер сама
	// (см. хвост save_preferences). Свой таймер тут значил бы ВТОРОЕ открытие savefile
	// на того же игрока - ровно то, от чего мы и уходим.
	if(pref_queue)
		return TRUE
	switch(pref_defer_decision(single_pref_queue, single_pref_queue_deadline, world.time))
		if(PREF_DEFER_KEEP)
			return TRUE
		if(PREF_DEFER_ARM)
			single_pref_queue_deadline = world.time + PREF_SAVE_MAX_DEFER
		if(PREF_DEFER_RESCHEDULE)
			deltimer(single_pref_queue)
	// Одноразовый таймер, а не TIMER_LOOP: deltimer() из колбека лупа - no-op, и перенос
	// сброса перестал бы работать с первой же правки.
	single_pref_queue = addtimer(CALLBACK(src, PROC_REF(flush_single_prefs), TRUE), PREF_SINGLE_SAVE_DEBOUNCE, TIMER_STOPPABLE)
	return TRUE

/// Настройки рунчата из сейва и из окна настроек. Старые сейвы без ключей получают значения по умолчанию.
/datum/preferences/proc/sanitize_runechat_prefs()
	runechat_anim = sanitize_integer(runechat_anim, RUNECHAT_ANIM_NONE, RUNECHAT_ANIM_LAST, initial(runechat_anim))
	runechat_speech_fx = sanitize_integer(runechat_speech_fx, FALSE, TRUE, initial(runechat_speech_fx))
	runechat_lifespan_percent = sanitize_integer(runechat_lifespan_percent, RUNECHAT_LIFESPAN_PERCENT_MIN, RUNECHAT_LIFESPAN_PERCENT_MAX, initial(runechat_lifespan_percent))
	runechat_text_size = sanitize_integer(runechat_text_size, RUNECHAT_SIZE_SMALL, RUNECHAT_SIZE_LARGE, initial(runechat_text_size))
	runechat_font = sanitize_integer(runechat_font, RUNECHAT_FONT_DEFAULT, RUNECHAT_FONT_TINY5, initial(runechat_font))
	runechat_backdrop = sanitize_integer(runechat_backdrop, RUNECHAT_BACKDROP_NONE, RUNECHAT_BACKDROP_PLATE, initial(runechat_backdrop))
	runechat_outline = sanitize_integer(runechat_outline, 0, RUNECHAT_OUTLINE_MAX, initial(runechat_outline))
	runechat_outline_color = sanitize_integer(runechat_outline_color, RUNECHAT_OUTLINE_BLACK, RUNECHAT_OUTLINE_WHITE, initial(runechat_outline_color))
	runechat_opacity = sanitize_integer(runechat_opacity, RUNECHAT_OPACITY_MIN, RUNECHAT_OPACITY_MAX, initial(runechat_opacity))
	runechat_color_mode = sanitize_integer(runechat_color_mode, RUNECHAT_COLOR_NAME, RUNECHAT_COLOR_MUTED, initial(runechat_color_mode))
	runechat_custom_color = sanitize_hexcolor(runechat_custom_color, 6, TRUE, initial(runechat_custom_color))
	runechat_width = sanitize_integer(runechat_width, RUNECHAT_WIDTH_NARROW, RUNECHAT_WIDTH_WIDE, initial(runechat_width))
	runechat_exit = sanitize_integer(runechat_exit, RUNECHAT_EXIT_FADE, RUNECHAT_EXIT_LAST, initial(runechat_exit))
	runechat_stack_limit = sanitize_integer(runechat_stack_limit, RUNECHAT_STACK_UNLIMITED, RUNECHAT_STACK_MAX, initial(runechat_stack_limit))
	runechat_show_whisper = sanitize_integer(runechat_show_whisper, FALSE, TRUE, initial(runechat_show_whisper))
	runechat_show_self = sanitize_integer(runechat_show_self, FALSE, TRUE, initial(runechat_show_self))
	runechat_show_icons = sanitize_integer(runechat_show_icons, FALSE, TRUE, initial(runechat_show_icons))

/// Кладёт в буфер склейки один корневой ключ префов, беря значение из одноимённой переменной
/// датума: звать после присваивания, только для скаляров и ключей без преобразований.
/datum/preferences/proc/save_pref_var(var_name, key)
	if(!path)
		return FALSE
	if(var_name)
		if(var_name in vars)
			return buffer_single_pref(key || var_name, vars[var_name])
		stack_trace("save_pref_var: у префов нет переменной [var_name]")
	return save_preferences(silent = TRUE) ? TRUE : FALSE

/**
 * Дописывает буфер склейки в УЖЕ открытый savefile и опустошает его.
 *
 * Вызывающий обязан держать target.cd на корне: одиночные ключи живут там же, где их
 * пишет save_preferences. Возвращает число записанных ключей.
 */
/datum/preferences/proc/write_pending_single_prefs(savefile/target, datum/player_save_document/document)
	if((!target && !document) || !length(pending_single_prefs))
		return 0
	// Забираем список себе до записи: если по дороге кто-то положит ещё ключ, он обязан
	// попасть в СЛЕДУЮЩИЙ сброс, а не потеряться в этом.
	var/list/pending = pending_single_prefs
	pending_single_prefs = null
	var/written = 0
	for(var/key in pending)
		var/value = pending[key]
		WRITE_PLAYER_SAVE(target, document, key, value)
		written++
	return written

/proc/flush_pending_single_prefs()
	for(var/ckey in GLOB.preferences_datums)
		var/datum/preferences/prefs = GLOB.preferences_datums[ckey]
		if(!istype(prefs))
			continue
		if(length(prefs.pending_single_prefs))
			prefs.flush_single_prefs()
	// Незаконченный перенос без буфера не нужен до следующей правки: закрываем копии .sav.
	for(var/datum/preferences/prefs as anything in GLOB.player_save_migration_queue)
		prefs.player_save_storage?.abort_migration()

/// Префы, чей старый .sav ждёт переноса в JSON.
GLOBAL_LIST_EMPTY(player_save_migration_queue)
GLOBAL_VAR(player_save_migration_timer)

/datum/preferences/proc/queue_player_save_migration()
	GLOB.player_save_migration_queue |= src
	if(!GLOB.player_save_migration_timer)
		GLOB.player_save_migration_timer = addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(process_player_save_migration_queue)), PLAYER_SAVE_MIGRATION_INTERVAL, TIMER_STOPPABLE)

/// Перенос идёт по разделу анкеты в пределах PLAYER_SAVE_MIGRATION_BUDGET за срабатывание:
/// после рестарта мира заходят все сразу, а большой аккаунт целиком морозил мир на секунды.
/proc/process_player_save_migration_queue()
	GLOB.player_save_migration_timer = null
	var/started = TICK_USAGE_REAL
	while(length(GLOB.player_save_migration_queue))
		var/datum/preferences/prefs = GLOB.player_save_migration_queue[1]
		if(QDELETED(prefs))
			GLOB.player_save_migration_queue.Cut(1, 2)
			continue
		var/budget_left = PLAYER_SAVE_MIGRATION_BUDGET - TICK_USAGE_TO_MS(started)
		if(budget_left <= 0)
			break
		var/done = prefs.run_player_save_migration(budget_left)
		if(!done && !prefs.player_save_blocked && prefs.player_save_storage?.migration_active())
			break
		GLOB.player_save_migration_queue.Cut(1, 2)
		// Буфер ждал переноса; теперь это одна запись в документ.
		if(done)
			prefs.flush_single_prefs()
	if(length(GLOB.player_save_migration_queue))
		GLOB.player_save_migration_timer = addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(process_player_save_migration_queue)), PLAYER_SAVE_MIGRATION_INTERVAL, TIMER_STOPPABLE)

/// Сбрасывает буфер склейки одной записью JSON. Зовут таймер buffer_single_pref,
/// разлогин клиента, Destroy датума и ребут мира (flush_pending_single_prefs).
/// allow_defer - перенос старого .sav уходит в очередь, а буфер ждёт его.
/datum/preferences/proc/flush_single_prefs(allow_defer = FALSE)
	if(single_pref_queue)
		deltimer(single_pref_queue)
	// Обнуляем явно: сработавший one-shot оставляет непустой id, и следующая постановка
	// в очередь сверялась бы с протухшим крайним сроком.
	single_pref_queue = null
	single_pref_queue_deadline = 0
	if(!length(pending_single_prefs))
		return FALSE
	if(!path)
		pending_single_prefs = null
		return FALSE
	if(!player_save_exists())
		// Корень без "version" пишется полностью; буфер дописывает сама полная запись
		// (write_pending_single_prefs) и сохраняет его при ошибке.
		return save_preferences(bypass_cooldown = TRUE, silent = TRUE)
	var/keys_written = length(pending_single_prefs)
	var/datum/player_save_json/account/storage = get_player_save_storage()
	if(allow_defer && (storage?.migration_active() || storage?.legacy_only()))
		// Перенос пишет весь аккаунт, а после рестарта мира заходят все сразу.
		queue_player_save_migration()
		return FALSE
	var/blocking_started_ms = blocking_call_start()
	var/datum/player_save_document/document = open_player_document()
	if(!document)
		blocking_call_finish(blocking_started_ms, "JSON (одиночные)", "ключей [keys_written] [parent?.ckey || "?"]")
		return FALSE
	// Файл ниже текущей версии дописывать по ключу нельзя - миграция уходит полной записью.
	var/file_version = document.read("version")
	if(!isnum(file_version) || file_version < SAVEFILE_VERSION_MIN || file_version > SAVEFILE_VERSION_MAX)
		player_save_error("Неподдерживаемая версия старого сохранения")
		blocking_call_finish(blocking_started_ms, "JSON (одиночные)", "неподдерживаемая версия")
		return FALSE
	if(file_version < SAVEFILE_VERSION_MAX || isnull(document.directories))
		// Корень старой версии обновляется полной записью настроек.
		blocking_call_finish(blocking_started_ms, "JSON (одиночные)", "старая версия корня [player_save_ckey()]")
		return save_preferences(bypass_cooldown = TRUE, silent = TRUE)
	var/list/pending_before_write = pending_single_prefs?.Copy()
	try
		for(var/key in pending_before_write)
			document.write(key, pending_before_write[key])
		if(!document.commit())
			player_save_error(document.storage.error)
			blocking_call_finish(blocking_started_ms, "JSON (одиночные)", "ошибка записи")
			return FALSE
	catch(var/exception/failure)
		player_save_error(failure.name)
		blocking_call_finish(blocking_started_ms, "JSON (одиночные)", "ошибка подготовки")
		return FALSE
	pending_single_prefs = null
	blocking_call_finish(blocking_started_ms, "JSON (одиночные)", "ключей [keys_written] [parent?.ckey || "?"]")
	return TRUE

/datum/preferences/proc/write_preferences(bypass_cooldown = FALSE, silent = FALSE, list/patch_context)
	if(!path)
		return FALSE
	if(!bypass_cooldown)
		if(world.time < saveprefcooldown)
			if(istype(parent))
				queue_save_pref(PREF_SAVE_COOLDOWN, silent)
			return FALSE
		COOLDOWN_START(src, saveprefcooldown, PREF_SAVE_COOLDOWN)
	if(pref_queue)
		deltimer(pref_queue)
	// Обнуляем явно: сработавший one-shot оставлял непустой id, и следующая
	// постановка в очередь сверялась бы с протухшим крайним сроком.
	pref_queue = null
	pref_queue_deadline = 0
	// Текущий JSON пишется прямо в документ; модульные писатели получают его результатом.
	var/savefile/S
	var/datum/player_save_document/document
	if(patch_context)
		document = open_player_document()
		if(document)
			if(islist(document.directories))
				patch_context["document"] = document
			else
				document = null
				S = open_player_save("/")
	else
		S = open_player_save("/")
	if(!S && !document)
		// Очередь полной записи уже снята, а буфер одиночных ключей своего таймера не
		// заводил, полагаясь на неё (buffer_single_pref): без перезарядки он долежал бы
		// до логаута. Возвращаем ему собственный сброс.
		if(length(pending_single_prefs) && !single_pref_queue)
			single_pref_queue_deadline = world.time + PREF_SAVE_MAX_DEFER
			single_pref_queue = addtimer(CALLBACK(src, PROC_REF(flush_single_prefs), TRUE), PREF_SINGLE_SAVE_DEBOUNCE, TIMER_STOPPABLE)
		return FALSE
	if(single_pref_queue)
		deltimer(single_pref_queue)
	single_pref_queue = null
	single_pref_queue_deadline = 0
	if(S)
		S.cd = "/"
	write_pending_single_prefs(S, document)

	WRITE_PLAYER_SAVE(S, document, "version", (pending_savefile_version || SAVEFILE_VERSION_MAX))

	WRITE_PLAYER_SAVE(S, document, "show_in_who", show_in_who)

	//general preferences
	WRITE_PLAYER_SAVE(S, document, "ooccolor", ooccolor)
	WRITE_PLAYER_SAVE(S, document, "aooccolor", aooccolor)
	WRITE_PLAYER_SAVE(S, document, "ooc_nickname", ooc_nickname)
	WRITE_PLAYER_SAVE(S, document, "ooc_icon", ooc_icon)
	WRITE_PLAYER_SAVE(S, document, "ooc_effect", ooc_effect)
	WRITE_PLAYER_SAVE(S, document, "lastchangelog", lastchangelog)
	WRITE_PLAYER_SAVE(S, document, "lastchangelog_date", lastchangelog_date)
	WRITE_PLAYER_SAVE(S, document, "UI_style", UI_style)
	WRITE_PLAYER_SAVE(S, document, "outline_enabled", outline_enabled)
	WRITE_PLAYER_SAVE(S, document, "outline_color", outline_color)
	WRITE_PLAYER_SAVE(S, document, "screentip_pref", screentip_pref)
	WRITE_PLAYER_SAVE(S, document, "screentip_color", screentip_color)
	WRITE_PLAYER_SAVE(S, document, "screentip_images", screentip_images)
	WRITE_PLAYER_SAVE(S, document, "hotkeys", hotkeys)
	WRITE_PLAYER_SAVE(S, document, "chat_on_map", chat_on_map)
	WRITE_PLAYER_SAVE(S, document, "chat_on_map_looc", chat_on_map_looc)
	WRITE_PLAYER_SAVE(S, document, "max_chat_length", max_chat_length)
	WRITE_PLAYER_SAVE(S, document, "see_chat_non_mob", see_chat_non_mob)
	WRITE_PLAYER_SAVE(S, document, "runechat_anim", runechat_anim)
	WRITE_PLAYER_SAVE(S, document, "runechat_speech_fx", runechat_speech_fx)
	WRITE_PLAYER_SAVE(S, document, "runechat_lifespan_percent", runechat_lifespan_percent)
	WRITE_PLAYER_SAVE(S, document, "runechat_text_size", runechat_text_size)
	WRITE_PLAYER_SAVE(S, document, "runechat_font", runechat_font)
	WRITE_PLAYER_SAVE(S, document, "runechat_backdrop", runechat_backdrop)
	WRITE_PLAYER_SAVE(S, document, "runechat_outline", runechat_outline)
	WRITE_PLAYER_SAVE(S, document, "runechat_outline_color", runechat_outline_color)
	WRITE_PLAYER_SAVE(S, document, "runechat_opacity", runechat_opacity)
	WRITE_PLAYER_SAVE(S, document, "runechat_color_mode", runechat_color_mode)
	WRITE_PLAYER_SAVE(S, document, "runechat_custom_color", runechat_custom_color)
	WRITE_PLAYER_SAVE(S, document, "runechat_width", runechat_width)
	WRITE_PLAYER_SAVE(S, document, "runechat_exit", runechat_exit)
	WRITE_PLAYER_SAVE(S, document, "runechat_stack_limit", runechat_stack_limit)
	WRITE_PLAYER_SAVE(S, document, "runechat_show_whisper", runechat_show_whisper)
	WRITE_PLAYER_SAVE(S, document, "runechat_show_self", runechat_show_self)
	WRITE_PLAYER_SAVE(S, document, "runechat_show_icons", runechat_show_icons)
	WRITE_PLAYER_SAVE(S, document, "tgui_fancy", tgui_fancy)
	WRITE_PLAYER_SAVE(S, document, "tgui_lock", tgui_lock)
	WRITE_PLAYER_SAVE(S, document, "tgui_input_mode", tgui_input_mode)
	WRITE_PLAYER_SAVE(S, document, "tgui_input_verbs", tgui_input_verbs)
	WRITE_PLAYER_SAVE(S, document, "tgui_large_buttons", tgui_large_buttons)
	WRITE_PLAYER_SAVE(S, document, "tgui_swapped_buttons", tgui_swapped_buttons)
	WRITE_PLAYER_SAVE(S, document, "tgui_panel_theme", tgui_panel_theme)
	WRITE_PLAYER_SAVE(S, document, "tgui_panel_state", tgui_panel_state)
	WRITE_PLAYER_SAVE(S, document, "character_setup_single_view", character_setup_single_view)
	WRITE_PLAYER_SAVE(S, document, "character_setup_appearance_split_view", character_setup_appearance_split_view)
	WRITE_PLAYER_SAVE(S, document, "character_setup_autosave", character_setup_autosave)
	WRITE_PLAYER_SAVE(S, document, "character_setup_preset_autosave", character_setup_preset_autosave)
	WRITE_PLAYER_SAVE(S, document, "character_slot_name_replace", character_slot_name_replace)
	WRITE_PLAYER_SAVE(S, document, "ui_zoom_preferences", ui_zoom_preferences)
	WRITE_PLAYER_SAVE(S, document, "vending_layouts", vending_layouts)
	WRITE_PLAYER_SAVE(S, document, "podlauncher_presets", podlauncher_presets)
	WRITE_PLAYER_SAVE(S, document, "windowflash", windowflashing)
	WRITE_PLAYER_SAVE(S, document, "adminhelp_windowflash", adminhelp_windowflash)
	WRITE_PLAYER_SAVE(S, document, "windownoise", windownoise)
	WRITE_PLAYER_SAVE(S, document, "mood_vignette", mood_vignette)
	WRITE_PLAYER_SAVE(S, document, "action_buttons_hide_on_spawn", action_buttons_hide_on_spawn)
	// Одиночный путь кладёт в буфер уже санитизированный список - пишем тем же видом.
	WRITE_PLAYER_SAVE(S, document, "action_buttons_screen_locs", sanitize_action_button_positions(action_buttons_screen_locs))
	WRITE_PLAYER_SAVE(S, document, "be_special", be_special)
	WRITE_PLAYER_SAVE(S, document, "be_special_stage_disabled", be_special_stage_disabled)
	WRITE_PLAYER_SAVE(S, document, "ghost_antag_preferences_initialized", TRUE)
	WRITE_PLAYER_SAVE(S, document, "antag_opt_in_notice_seen", antag_opt_in_notice_seen)
	WRITE_PLAYER_SAVE(S, document, "default_slot", default_slot)
	WRITE_PLAYER_SAVE(S, document, "toggles", toggles)
	WRITE_PLAYER_SAVE(S, document, "sound_toggles", sound_toggles)
	WRITE_PLAYER_SAVE(S, document, "custom_colors", custom_colors)
	WRITE_PLAYER_SAVE(S, document, "deadmin", deadmin)
	WRITE_PLAYER_SAVE(S, document, "chat_toggles", chat_toggles)
	WRITE_PLAYER_SAVE(S, document, "ghost_form", ghost_form)
	WRITE_PLAYER_SAVE(S, document, "ghost_orbit", ghost_orbit)
	WRITE_PLAYER_SAVE(S, document, "ghost_accs", ghost_accs)
	WRITE_PLAYER_SAVE(S, document, "ghost_others", ghost_others)
	WRITE_PLAYER_SAVE(S, document, "preferred_map", preferred_map)
	WRITE_PLAYER_SAVE(S, document, "ignoring", ignoring)
	WRITE_PLAYER_SAVE(S, document, "hearted_until", (hearted_until > world.realtime ? hearted_until : null))
	WRITE_PLAYER_SAVE(S, document, "inquisitive_ghost", inquisitive_ghost)
	WRITE_PLAYER_SAVE(S, document, "health_analyzer_chat", health_analyzer_chat)
	WRITE_PLAYER_SAVE(S, document, "uses_glasses_colour", uses_glasses_colour)
	WRITE_PLAYER_SAVE(S, document, "auto_capitalize_enabled", auto_capitalize_enabled)
	WRITE_PLAYER_SAVE(S, document, "surgical_disable_radial", surgical_disable_radial) // BLUEMOON ADD
	WRITE_PLAYER_SAVE(S, document, "neural_interface_visibility", neural_interface_visibility) // BLUEMOON ADD
	WRITE_PLAYER_SAVE(S, document, "chem_dispenser_classic_view", chem_dispenser_classic_view) // BLUEMOON ADD
	WRITE_PLAYER_SAVE(S, document, "chem_dispenser_use_reagent_color", chem_dispenser_use_reagent_color) // BLUEMOON ADD
	WRITE_PLAYER_SAVE(S, document, "chem_dispenser_show_icons", chem_dispenser_show_icons) // BLUEMOON ADD
	WRITE_PLAYER_SAVE(S, document, "chem_dispenser_alphabetical_sort", chem_dispenser_alphabetical_sort) // BLUEMOON ADD
	WRITE_PLAYER_SAVE(S, document, "ie_classic_circuit_ui", ie_classic_circuit_ui) // BLUEMOON ADD
	WRITE_PLAYER_SAVE(S, document, "color_presets_tint", color_presets_tint) // BLUEMOON ADD
	WRITE_PLAYER_SAVE(S, document, "color_presets_hsv", color_presets_hsv) // BLUEMOON ADD
	WRITE_PLAYER_SAVE(S, document, "color_presets_matrix", color_presets_matrix) // BLUEMOON ADD
	WRITE_PLAYER_SAVE(S, document, "clientfps", clientfps)
	WRITE_PLAYER_SAVE(S, document, "sound_reverb", sound_reverb)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_master", sound_volume_master)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_buttons", sound_volume_buttons)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_midi", sound_volume_midi)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_ambience", sound_volume_ambience)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_ship_ambience", sound_volume_ship_ambience)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_announcements", sound_volume_announcements)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_bark", sound_volume_bark)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_prayers", sound_volume_prayers)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_adminhelp", sound_volume_adminhelp)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_instruments", sound_volume_instruments)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_jukeboxes", sound_volume_jukeboxes)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_personal_jukeboxes", sound_volume_personal_jukeboxes)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_heretic_dance", sound_volume_heretic_dance)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_heretic_sky", sound_volume_heretic_sky)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_emote", sound_volume_emote)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_mentorhelp", sound_volume_mentorhelp)
	WRITE_PLAYER_SAVE(S, document, "sound_volume_fax", sound_volume_fax)
	WRITE_PLAYER_SAVE(S, document, "mentor_toggles", mentor_toggles)
	WRITE_PLAYER_SAVE(S, document, "parallax", parallax)
	WRITE_PLAYER_SAVE(S, document, "blink_display", blink_display)
	WRITE_PLAYER_SAVE(S, document, "ambientocclusion", ambientocclusion)
	WRITE_PLAYER_SAVE(S, document, "ash_storm_particles", ash_storm_particles)
	WRITE_PLAYER_SAVE(S, document, "lighting_blur", lighting_blur)
	WRITE_PLAYER_SAVE(S, document, "visibility_fade", visibility_fade)
	WRITE_PLAYER_SAVE(S, document, "visibility_transition", visibility_transition)
	WRITE_PLAYER_SAVE(S, document, "multiz_performance", multiz_performance)
	WRITE_PLAYER_SAVE(S, document, "multiz_parallax", multiz_parallax)
	WRITE_PLAYER_SAVE(S, document, "lighting_brightness", lighting_brightness)
	WRITE_PLAYER_SAVE(S, document, "lighting_lamp_brightness", lighting_lamp_brightness)
	WRITE_PLAYER_SAVE(S, document, "lighting_bloom_intensity", lighting_bloom_intensity)
	WRITE_PLAYER_SAVE(S, document, "lighting_quality", lighting_quality)
	WRITE_PLAYER_SAVE(S, document, "nearsigh_darkening", nearsigh_darkening)
	WRITE_PLAYER_SAVE(S, document, "auto_fit_viewport", auto_fit_viewport)
	WRITE_PLAYER_SAVE(S, document, "hud_toggle_flash", hud_toggle_flash)
	WRITE_PLAYER_SAVE(S, document, "hud_toggle_color", hud_toggle_color)
	WRITE_PLAYER_SAVE(S, document, "menuoptions", menuoptions)
	WRITE_PLAYER_SAVE(S, document, "enable_tips", enable_tips)
	WRITE_PLAYER_SAVE(S, document, "tip_delay", tip_delay)

	WRITE_PLAYER_SAVE(S, document, "key_bindings", key_bindings)
	WRITE_PLAYER_SAVE(S, document, "modless_key_bindings", modless_key_bindings)
	WRITE_PLAYER_SAVE(S, document, "favorite_outfits", favorite_outfits)

	//citadel code
	WRITE_PLAYER_SAVE(S, document, "screenshake", screenshake)
	WRITE_PLAYER_SAVE(S, document, "damagescreenshake", damagescreenshake)
	WRITE_PLAYER_SAVE(S, document, "arousable", arousable)
	WRITE_PLAYER_SAVE(S, document, "sexknotting", sexknotting) // BLUEMOON ADD
	WRITE_PLAYER_SAVE(S, document, "panel_tab_toggles", panel_tab_toggles)
	WRITE_PLAYER_SAVE(S, document, "dynamic_window_size", dynamic_window_size)
	WRITE_PLAYER_SAVE(S, document, "compact_custom_tab", compact_custom_tab)
	WRITE_PLAYER_SAVE(S, document, "widescreenpref", widescreenpref)
	WRITE_PLAYER_SAVE(S, document, "fullscreen", fullscreen)
	WRITE_PLAYER_SAVE(S, document, "long_strip_menu", long_strip_menu)
	WRITE_PLAYER_SAVE(S, document, "amplify_department_radio", amplify_department_radio)
	WRITE_PLAYER_SAVE(S, document, "alt_click_turf_mode", alt_click_turf_mode)
	WRITE_PLAYER_SAVE(S, document, "right_click_mode", right_click_choice)
	WRITE_PLAYER_SAVE(S, document, "right_click_notice_seen", right_click_notice_seen)
	WRITE_PLAYER_SAVE(S, document, "shift_right_click_mode", shift_right_click_choice)
	WRITE_PLAYER_SAVE(S, document, "context_menu_style", context_menu_style)
	WRITE_PLAYER_SAVE(S, document, "autostand", autostand)
	WRITE_PLAYER_SAVE(S, document, "cit_toggles", cit_toggles)
	WRITE_PLAYER_SAVE(S, document, "preferred_chaos_level", preferred_chaos_level)
	WRITE_PLAYER_SAVE(S, document, "auto_ooc", auto_ooc)
	WRITE_PLAYER_SAVE(S, document, "no_tetris_storage", no_tetris_storage)
	WRITE_PLAYER_SAVE(S, document, "recoil_screenshake", recoil_screenshake)

	// Splurt
	WRITE_PLAYER_SAVE(S, document, "disable_combat_cursor", disable_combat_cursor)
	WRITE_PLAYER_SAVE(S, document, "disable_combat_mouse_lock", disable_combat_mouse_lock)
	WRITE_PLAYER_SAVE(S, document, "gfluid_blacklist", gfluid_blacklist)

	WRITE_PLAYER_SAVE(S, document, "smartlink", smartlink)
	WRITE_PLAYER_SAVE(S, document, "collapse_empty_character_slots", collapse_empty_character_slots)
	WRITE_PLAYER_SAVE(S, document, "charcreation_theme", charcreation_theme)
	WRITE_PLAYER_SAVE(S, document, "modern_button_shape", modern_button_shape)
	WRITE_PLAYER_SAVE(S, document, "modern_custom_enabled", modern_custom_enabled)
	WRITE_PLAYER_SAVE(S, document, "modern_custom_bg_primary", modern_custom_bg_primary)
	WRITE_PLAYER_SAVE(S, document, "modern_custom_bg_secondary", modern_custom_bg_secondary)
	WRITE_PLAYER_SAVE(S, document, "modern_custom_text_primary", modern_custom_text_primary)
	WRITE_PLAYER_SAVE(S, document, "modern_custom_text_secondary", modern_custom_text_secondary)
	WRITE_PLAYER_SAVE(S, document, "modern_custom_button_bg", modern_custom_button_bg)
	WRITE_PLAYER_SAVE(S, document, "modern_custom_button_hover", modern_custom_button_hover)
	WRITE_PLAYER_SAVE(S, document, "modern_custom_button_active", modern_custom_button_active)
	WRITE_PLAYER_SAVE(S, document, "modern_custom_button_text", modern_custom_button_text)
	WRITE_PLAYER_SAVE(S, document, "modern_custom_border_color", modern_custom_border_color)
	WRITE_PLAYER_SAVE(S, document, "modern_custom_accent_color", modern_custom_accent_color)
	WRITE_PLAYER_SAVE(S, document, "modern_custom_bg_pattern", modern_custom_bg_pattern)
	WRITE_PLAYER_SAVE(S, document, "ui_decoration_level", ui_decoration_level)
	WRITE_PLAYER_SAVE(S, document, "modern_ui_language", modern_ui_language)
	WRITE_PLAYER_SAVE(S, document, "use_modern_translations", use_modern_translations)
	WRITE_PLAYER_SAVE(S, document, "new_character_creator", new_character_creator)
	WRITE_PLAYER_SAVE(S, document, "view_pixelshift", view_pixelshift)
	WRITE_PLAYER_SAVE(S, document, "examine_headshots", examine_headshots)
	WRITE_PLAYER_SAVE(S, document, "syndimatic_notifications", syndimatic_notifications)
	WRITE_PLAYER_SAVE(S, document, "syndimatic_follow_notifications", syndimatic_follow_notifications)
	WRITE_PLAYER_SAVE(S, document, "syndimatic_photo_limit", syndimatic_photo_limit)

	//SKYRAT CHANGES BEGIN
	WRITE_PLAYER_SAVE(S, document, "see_chat_emotes", see_chat_emotes)
	//SKYRAT CHANGES END

	if(length(unlockable_loadout_data))
		WRITE_PLAYER_SAVE(S, document, "unlockable_loadout", safe_json_encode(unlockable_loadout_data))
	else
		WRITE_PLAYER_SAVE(S, document, "unlockable_loadout", safe_json_encode(list()))

	WRITE_PLAYER_SAVE(S, document, "ticket_nickname", ticket_nickname)

	if(parent)
		if(ishuman(parent?.mob))
			var/mob/living/carbon/human/H = parent.mob
			H.set_antag_target_indicator() // Update consent HUD


	return document || S

/datum/preferences/proc/queue_save_pref(save_in, silent)
	if(parent && !silent)
		to_chat(parent, span_notice("Saving preferences in [save_in * 0.1] second\s."))
	if(pref_queue)
		// Крайний срок уже наступил: пусть заряженный таймер отработает, иначе
		// поток правок чаще кулдауна переносит запись бесконечно.
		if(world.time >= pref_queue_deadline)
			return
		deltimer(pref_queue)
	else
		pref_queue_deadline = world.time + PREF_SAVE_MAX_DEFER
	pref_queue = addtimer(CALLBACK(src, PROC_REF(save_preferences), TRUE, silent), save_in, TIMER_STOPPABLE)

/// Частичная копия .sav не записывается, а перенос старых взаимодействий из корня в слот
/// (sand_character_pref_load) пишет сразу: такой слот грузится после переноса аккаунта в JSON.
/datum/preferences/proc/legacy_view_needs_write(savefile/S, slot)
	S.cd = "/character[slot]"
	var/slot_interactions
	if("custom_interactions" in S.dir)
		S["custom_interactions"] >> slot_interactions
	S.cd = "/"
	if(!isnull(slot_interactions))
		return FALSE
	var/migrated
	var/list/root_interactions
	if("custom_interactions_migrated" in S.dir)
		S["custom_interactions_migrated"] >> migrated
	if("custom_interactions" in S.dir)
		S["custom_interactions"] >> root_interactions
	return !migrated && islist(root_interactions)

/datum/preferences/proc/load_character(slot, bypass_cooldown = FALSE, savefile/provided)
	if(!provided)
		if(!path)
			return FALSE
	if(!bypass_cooldown)
		if(world.time < loadcharcooldown) //This is before the check to see if the filepath exists to ensure that BYOND can't get hung up on read attempts when the hard drive is a little slow
			if(istype(parent))
				to_chat(parent, span_warning("Вы слишком быстро загружаете персонажей. Подождите полсекунды и попробуйте снова."))
			return "SLOW THE FUCK DOWN" //the reason this isn't null is to make sure that people don't have their character slots overridden by random chars if they accidentally double-click a slot
		COOLDOWN_START(src, loadcharcooldown, PREF_LOAD_COOLDOWN)
	if(!provided && !player_save_exists())
		return FALSE
	var/savefile/S = provided
	var/datum/player_save_document/document
	var/selected_slot = sanitize_integer(slot || default_slot, 1, max_save_slots, initial(default_slot))
	if(!provided)
		var/datum/player_save_json/account/storage = get_player_save_storage()
		if(storage?.legacy_only())
			// До переноса слот читается из копии .sav без разбора остальных анкет.
			S = storage.legacy_view("/character[selected_slot]")
			if(!S)
				player_save_error(storage.error)
				return FALSE
			if(legacy_view_needs_write(S, selected_slot))
				S = null
	if(!provided && !S)
		var/datum/player_save_document/root = open_player_document()
		if(!root)
			return FALSE
		if(!isnull(root.directories) && ("character[selected_slot]" in root.tree) && player_save_version_status(root.read("version")) == -1)
			var/datum/player_save_json/account/account = root.storage
			var/datum/player_save_character_transaction/transaction = account.character_transaction("character[selected_slot]")
			if(!transaction)
				player_save_error(account.error)
				return FALSE
			document = transaction.character
			root = transaction.root
			// Перенос старых взаимодействий меняет корень и слот одной транзакцией через адаптер.
			if(player_save_version_status(document.read("version")) != -1 || (isnull(document.read("custom_interactions")) && !root.read("custom_interactions_migrated") && islist(root.read("custom_interactions"))))
				document = null
		if(!document)
			S = open_player_save("/character[selected_slot]")
	if(!document && !S)
		return FALSE

	slot = selected_slot
	if(slot != default_slot)
		default_slot = slot
		// Временные префы клиента (голоформа из чужого слота) выбор игрока не перезаписывают.
		if(!provided && (!parent || parent.prefs == src))
			buffer_single_pref("default_slot", slot)

	if(S)
		S.cd = provided ? "/" : "/character[slot]"
	var/needs_update = document ? player_save_version_status(document.read("version")) : savefile_needs_update(S)
	if(needs_update == -2)		//fatal, can't load any data
		return FALSE

	. = TRUE

	features = list(
"mcolor" = "FFFFFF",
"mcolor2" = "FFFFFF",
"mcolor3" = "FFFFFF",
"tail_lizard" = "Smooth",
"snout" = "Round",
"horns" = "None",
"horns_color" = "85615a",
"ears" = "None",
"wings" = "None",
"wings_color" = "FFF",
"insect_fluff_color" = null,
"insect_markings_color" = null,
"frills" = "None",
"deco_wings" = "None",
"spines" = "None",
"legs" = "Plantigrade",
"insect_wings" = "Plain",
"insect_fluff" = "None",
"insect_markings" = "None",
"arachnid_legs" = "Plain",
"arachnid_spinneret" = "Plain",
"arachnid_mandibles" = "Plain",
	"mam_body_markings" = "Plain",
	"allow_emissives" = FALSE,
	"emissive_parts" = list(),
"mam_ears" = "None",
"mam_snouts" = "None",
"mam_tail" = "None",
"mam_tail_animated" = "None",
"xenodorsal" = "None",
"xenohead" = "None",
"xenotail" = "Xenomorph Tail",
"taur" = "None",
"hardsuit_with_tail" = FALSE,
"genitals_use_skintone" = FALSE,
"has_cock" = FALSE,
"cock_shape" = DEF_COCK_SHAPE,
"cock_length" = COCK_SIZE_DEF,
"cock_diameter_ratio" = COCK_DIAMETER_RATIO_DEF,
"cock_dynamic_size" = FALSE,
"cock_sprite_size" = COCK_SPRITE_SIZE_AUTO,
"cock_flaccid_sprite_size" = COCK_SPRITE_SIZE_AUTO,
"cock_erect_sprite_size" = COCK_SPRITE_SIZE_AUTO,
"cock_flaccid_length" = COCK_SIZE_DEF,
"cock_flaccid_width" = COCK_SIZE_DEF * COCK_DIAMETER_RATIO_DEF,
"cock_erect_length" = COCK_SIZE_DEF,
"cock_erect_width" = COCK_SIZE_DEF * COCK_DIAMETER_RATIO_DEF,
"cock_color" = "ffffff",
"cock_taur" = FALSE,
"has_balls" = FALSE,
"balls_color" = "ffffff",
"balls_shape" = DEF_BALLS_SHAPE,
"balls_size" = BALLS_SIZE_DEF,
"balls_cum_rate" = CUM_RATE,
"balls_cum_mult" = CUM_RATE_MULT,
"balls_efficiency" = CUM_EFFICIENCY,
"has_breasts" = FALSE,
"breasts_color" = "ffffff",
"breasts_sprite_variant" = "New",
"breasts_nipples" = FALSE,
"breasts_nipples_color" = "ffffff",
"breasts_size" = BREASTS_SIZE_DEF,
"breasts_shape" = DEF_BREASTS_SHAPE,
"breasts_producing" = FALSE,
"has_vag" = FALSE,
"vag_shape" = DEF_VAGINA_SHAPE,
"vag_color" = "ffffff",
"has_womb" = FALSE,
"has_butt" = FALSE,
"butt_color" = "ffffff",
"butt_size" = BUTT_SIZE_DEF,
"belly_size" = BELLY_SIZE_DEF,
"has_belly" = FALSE,
"belly_color" = "ffffff",
"has_anus" = FALSE,
"anus_color" = "ffffff",
"anus_shape" = DEF_ANUS_SHAPE,
"balls_visibility"   = GEN_VISIBLE_NO_UNDIES,
"breasts_visibility"= GEN_VISIBLE_NO_UNDIES,
"cock_visibility" = GEN_VISIBLE_NO_UNDIES,
"vag_visibility"   = GEN_VISIBLE_NO_UNDIES,
"butt_visibility"  = GEN_VISIBLE_NO_UNDIES,
"belly_visibility" = GEN_VISIBLE_NO_UNDIES,
"anus_visibility" = GEN_VISIBLE_NO_UNDIES,
"breasts_accessible" = FALSE,
"cock_accessible" = FALSE,
"balls_accessible" = FALSE,
"vag_accessible" = FALSE,
"butt_accessible" = FALSE,
"anus_accessible" = FALSE,
"cock_stuffing" = FALSE,
"balls_stuffing" = FALSE,
"vag_stuffing" = FALSE,
"breasts_stuffing" = FALSE,
"butt_stuffing" = FALSE,
"anus_stuffing" = FALSE,
"belly_stuffing" = FALSE,
"breasts_accessible" = FALSE,
"cock_accessible" = FALSE,
"balls_accessible" = FALSE,
"vag_accessible" = FALSE,
"butt_accessible" = FALSE,
"anus_accessible" = FALSE,
"belly_accessible" = FALSE,
"inert_eggs" = FALSE,
"ipc_screen" = "Sunburst",
"ipc_antenna" = "None",
"flavor_text" = "",
"silicon_flavor_text" = "",
"auto_borg_headshot" = TRUE,
"ooc_notes" = "",
"ass_photo" = "",
"meat_type" = "Mammalian",
"body_model" = MALE,
"vox_body_model" = "BlueMoon", // Bluemoon ADD
"vox_body_color" = VOX_BODY_COLOR_DEFAULT, // Bluemoon ADD
"vox_limb_color" = VOX_LIMB_COLOR_DEFAULT, // Bluemoon ADD
"vox_tail_color" = VOX_TAIL_COLOR_DEFAULT, // Bluemoon ADD
"body_size" = RESIZE_DEFAULT_SIZE,
"fuzzy" = FALSE,
"color_scheme" = OLD_CHARACTER_COLORING,
"neckfire" = FALSE,
"neckfire_color" = "ffffff",
	"puddle_slime_fea" = FALSE,
	"slime_independent_hair" = TRUE
	)

	//Species
	var/species_id
	READ_PLAYER_SAVE(S, document, "species", species_id)
	if(species_id)
		if(species_id == "avian" || species_id == "aquatic")
			species_id = "mammal"
		else if(species_id == "moth")
			species_id = "insect"

		// Тот же тип - тот же экземпляр. Датум вида в prefs только читают (.type, .id,
		// mutant_bodyparts), ни один прок его не правит, а mutant_bodyparts собирается из
		// константного GLOB.unlocked_mutant_parts - значит новый экземпляр того же типа
		// неотличим от старого. Инициализатор поля (preferences.dm) уже завёл
		// /datum/species/human, и безусловный new заводил на каждый вход человеком второй
		// экземпляр, который тут же становился мусором. Перепись раунда 10060: 15-21
		// /datum/species/human за 30-минутный интервал при НУЛЕ игроков - ровно по числу
		// попыток подключения.
		var/newtype = GLOB.species_list[species_id]
		if(newtype && (isnull(pref_species) || newtype != pref_species.type))
			pref_species = new newtype


	scars_index = rand(1,5) // WHY

	//Character
	READ_PLAYER_SAVE(S, document, "real_name", real_name)
	READ_PLAYER_SAVE(S, document, "character_slot_name", character_slot_name)
	READ_PLAYER_SAVE(S, document, "syndimatic_character_id", syndimatic_character_id)
	READ_PLAYER_SAVE(S, document, "nameless", nameless)
	READ_PLAYER_SAVE(S, document, "custom_species", custom_species)
	READ_PLAYER_SAVE(S, document, "name_is_always_random", be_random_name)
	READ_PLAYER_SAVE(S, document, "body_is_always_random", be_random_body)
	READ_PLAYER_SAVE(S, document, "gender", gender)
	READ_PLAYER_SAVE(S, document, "body_model", features["body_model"])
	READ_PLAYER_SAVE(S, document, "feature_vox_torso", features["vox_body_model"]) // Bluemoon ADD: Retain the old save key for existing Vox selections.
	READ_PLAYER_SAVE(S, document, "feature_vox_body_color", features["vox_body_color"]) // Bluemoon ADD
	var/saved_vox_limb_color = PLAYER_SAVE_VALUE(S, document, "feature_vox_limb_color") // Bluemoon ADD
	var/had_saved_vox_limb_color = !isnull(saved_vox_limb_color) && saved_vox_limb_color != ""
	if(had_saved_vox_limb_color)
		READ_PLAYER_SAVE(S, document, "feature_vox_limb_color", features["vox_limb_color"])
	var/saved_vox_tail_color = PLAYER_SAVE_VALUE(S, document, "feature_vox_tail_color") // Bluemoon ADD
	var/had_saved_vox_tail_color = !isnull(saved_vox_tail_color) && saved_vox_tail_color != ""
	if(had_saved_vox_tail_color)
		READ_PLAYER_SAVE(S, document, "feature_vox_tail_color", features["vox_tail_color"])
	var/legacy_vox_paradise_tone
	READ_PLAYER_SAVE(S, document, "feature_vox_paradise_skin_tone", legacy_vox_paradise_tone) // Bluemoon legacy: migrated to vox_body_color below.
	READ_PLAYER_SAVE(S, document, "body_size", features["body_size"])
	READ_PLAYER_SAVE(S, document, "character_height", features["character_height"])
	READ_PLAYER_SAVE(S, document, "normalized_size", features["normalized_size"])
	READ_PLAYER_SAVE(S, document, "feature_fuzzy", features["fuzzy"])
	READ_PLAYER_SAVE(S, document, "age", age)
	blood_type = BLOOD_TYPE_RANDOM
	READ_PLAYER_SAVE(S, document, "blood_type", blood_type)
	blood_type = sanitize_inlist(blood_type, GLOB.regular_bloods, BLOOD_TYPE_RANDOM)
	READ_PLAYER_SAVE(S, document, "hair_color", hair_color)
	READ_PLAYER_SAVE(S, document, "facial_hair_color", facial_hair_color)
	READ_PLAYER_SAVE(S, document, "eye_type", eye_type)
	READ_PLAYER_SAVE(S, document, "left_eye_color", left_eye_color)
	READ_PLAYER_SAVE(S, document, "right_eye_color", right_eye_color)
	READ_PLAYER_SAVE(S, document, "blink_enabled", blink_enabled)
	READ_PLAYER_SAVE(S, document, "blink_style", blink_style)
	READ_PLAYER_SAVE(S, document, "blink_speed", blink_speed)
	READ_PLAYER_SAVE(S, document, "eyelid_color", eyelid_color)
	READ_PLAYER_SAVE(S, document, "use_custom_skin_tone", use_custom_skin_tone)
	READ_PLAYER_SAVE(S, document, "skin_tone", skin_tone)
	READ_PLAYER_SAVE(S, document, "hair_style_name", hair_style)
	READ_PLAYER_SAVE(S, document, "facial_style_name", facial_hair_style)
	READ_PLAYER_SAVE(S, document, "grad_style", grad_style)
	READ_PLAYER_SAVE(S, document, "grad_color", grad_color)
	hair_paint = null
	facial_hair_paint = null
	READ_PLAYER_SAVE(S, document, "hair_paint", hair_paint)
	READ_PLAYER_SAVE(S, document, "facial_hair_paint", facial_hair_paint)
	hair_paint = hair_paint_sanitize(hair_paint)
	facial_hair_paint = hair_paint_sanitize(facial_hair_paint, TRUE)
	READ_PLAYER_SAVE(S, document, "underwear", underwear)
	READ_PLAYER_SAVE(S, document, "undie_color", undie_color)
	READ_PLAYER_SAVE(S, document, "undershirt", undershirt)
	READ_PLAYER_SAVE(S, document, "shirt_color", shirt_color)
	READ_PLAYER_SAVE(S, document, "socks", socks)
	READ_PLAYER_SAVE(S, document, "socks_color", socks_color)
	READ_PLAYER_SAVE(S, document, "backbag", backbag)
	READ_PLAYER_SAVE(S, document, "jumpsuit_style", jumpsuit_style)
	READ_PLAYER_SAVE(S, document, "uplink_loc", uplink_spawn_loc)
	READ_PLAYER_SAVE(S, document, "custom_speech_verb", custom_speech_verb)
	READ_PLAYER_SAVE(S, document, "custom_speech_verb_ru", custom_speech_verb_ru)
	READ_PLAYER_SAVE(S, document, "custom_tongue", custom_tongue)
	READ_PLAYER_SAVE(S, document, "feature_mcolor", features["mcolor"])
	READ_PLAYER_SAVE(S, document, "feature_lizard_tail", features["tail_lizard"])
	READ_PLAYER_SAVE(S, document, "feature_lizard_snout", features["snout"])
	READ_PLAYER_SAVE(S, document, "feature_lizard_horns", features["horns"])
	READ_PLAYER_SAVE(S, document, "feature_lizard_frills", features["frills"])
	READ_PLAYER_SAVE(S, document, "feature_lizard_spines", features["spines"])
	READ_PLAYER_SAVE(S, document, "feature_lizard_legs", features["legs"])
	READ_PLAYER_SAVE(S, document, "feature_human_ears", features["ears"])
	READ_PLAYER_SAVE(S, document, "feature_deco_wings", features["deco_wings"])
	READ_PLAYER_SAVE(S, document, "feature_insect_wings", features["insect_wings"])
	READ_PLAYER_SAVE(S, document, "feature_insect_fluff", features["insect_fluff"])
	READ_PLAYER_SAVE(S, document, "feature_insect_markings", features["insect_markings"])
	READ_PLAYER_SAVE(S, document, "feature_arachnid_legs", features["arachnid_legs"])
	READ_PLAYER_SAVE(S, document, "feature_arachnid_spinneret", features["arachnid_spinneret"])
	READ_PLAYER_SAVE(S, document, "feature_arachnid_mandibles", features["arachnid_mandibles"])
	READ_PLAYER_SAVE(S, document, "feature_horns_color", features["horns_color"])
	READ_PLAYER_SAVE(S, document, "feature_wings_color", features["wings_color"])
	READ_PLAYER_SAVE(S, document, "feature_color_scheme", features["color_scheme"])
	READ_PLAYER_SAVE(S, document, "feature_insect_fluff_color", features["insect_fluff_color"])
	READ_PLAYER_SAVE(S, document, "feature_insect_markings_color", features["insect_markings_color"])
	READ_PLAYER_SAVE(S, document, "shriek_type", shriek_type) // BLUEMOON ADD - выбор вида крика для квирка
	READ_PLAYER_SAVE(S, document, "summon_nickname", summon_nickname) // BLUEMOON ADD - выбор прозвища для призываемого
	READ_PLAYER_SAVE(S, document, "phobia_type", phobia_type) // BLUEMOON ADD - выбор фобии для квирка
	READ_PLAYER_SAVE(S, document, "onelife_death_type", onelife_death_type) // BLUEMOON ADD - форма рассыпания для Одной Жизни
	READ_PLAYER_SAVE(S, document, "distant_start_enabled", distant_start_enabled)
	READ_PLAYER_SAVE(S, document, "feature_hardsuit_with_tail", features["hardsuit_with_tail"])
	var/list/saved_hardlight_layers
	READ_PLAYER_SAVE(S, document, "rig_hardlight_layers", saved_hardlight_layers)
	rig_hardlight_layers = list()
	if(islist(saved_hardlight_layers))
		for(var/layer_key in GLOB.rig_hardlight_options)
			if(layer_key in saved_hardlight_layers)
				rig_hardlight_layers += layer_key
	READ_PLAYER_SAVE(S, document, "persistent_scars", persistent_scars)
	READ_PLAYER_SAVE(S, document, "scars1", scars_list["1"])
	READ_PLAYER_SAVE(S, document, "scars2", scars_list["2"])
	READ_PLAYER_SAVE(S, document, "scars3", scars_list["3"])
	READ_PLAYER_SAVE(S, document, "scars4", scars_list["4"])
	READ_PLAYER_SAVE(S, document, "scars5", scars_list["5"])
	var/nif_data
	READ_PLAYER_SAVE(S, document, "nif_persistent_data", nif_data)
	nif_persistent_data = istext(nif_data) ? nif_data : null
	var/limbmodstr
	READ_PLAYER_SAVE(S, document, "modified_limbs", limbmodstr)
	if(length(limbmodstr))
		modified_limbs = safe_json_decode(limbmodstr)
	else
		modified_limbs = list()

	var/organmodstr
	READ_PLAYER_SAVE(S, document, "organ_mods", organmodstr)
	if(length(organmodstr))
		organ_mods = safe_json_decode(organmodstr)
	else
		organ_mods = list()

	var/implantmodstr
	READ_PLAYER_SAVE(S, document, "implant_mods", implantmodstr)
	if(length(implantmodstr))
		implant_mods = safe_json_decode(implantmodstr)
	else
		implant_mods = list()
	sanitize_body_mods()
	drop_locked_body_mods()

	var/tcgcardstr
	READ_PLAYER_SAVE(S, document, "tcg_cards", tcgcardstr)
	if(length(tcgcardstr))
		tcg_cards = safe_json_decode(tcgcardstr)
	else
		tcg_cards = list()

	var/tcgdeckstr
	READ_PLAYER_SAVE(S, document, "tcg_decks", tcgdeckstr)
	if(length(tcgdeckstr))
		tcg_decks = safe_json_decode(tcgdeckstr)
	else
		tcg_decks = list()

	READ_PLAYER_SAVE(S, document, "chosen_limb_id", chosen_limb_id)
	READ_PLAYER_SAVE(S, document, "hide_ckey", hide_ckey) //saved per-character

	//Headshots
	var/list/headshots_temp = list()
	for(var/i = 1, i <= MAX_HEADSHOTS, i++)
		var/postfix = i == 1 ? null : i-1
		headshots_temp += null
		READ_PLAYER_SAVE(S, document, "headshot[postfix]", headshots_temp[i])
	features["headshot_links"] = headshots_temp

	headshots_temp = list()
	for(var/i = 1, i <= MAX_HEADSHOTS_NAKED, i++)
		var/postfix = i == 1 ? null : i-1
		headshots_temp += null
		READ_PLAYER_SAVE(S, document, "headshot_naked[postfix]", headshots_temp[i])
	features["headshot_naked_links"] = headshots_temp
	headshots_temp = list()

	//Custom names
	for(var/custom_name_id in GLOB.preferences_custom_names)
		var/savefile_slot_name = custom_name_id + "_name" //TODO remove this
		READ_PLAYER_SAVE(S, document, savefile_slot_name, custom_names[custom_name_id])

	READ_PLAYER_SAVE(S, document, "preferred_ai_core_display", preferred_ai_core_display)
	READ_PLAYER_SAVE(S, document, "prefered_security_department", prefered_security_department)

	//Jobs
	READ_PLAYER_SAVE(S, document, "joblessrole", joblessrole)

	//Load prefs
	READ_PLAYER_SAVE(S, document, "job_preferences", job_preferences)
	// Отсутствующее поле сейва затирает дефолт list() нулём, а компенсирующие присвоения
	// заперты за current_version < 23 - современный сейв их проходит мимо. Дальше любой
	// .len по этому списку рантаймит, и лобби перестаёт пускать игрока в раунд.
	job_preferences = SANITIZE_LIST(job_preferences)
	READ_PLAYER_SAVE(S, document, "pda_theme", pda_theme)

	// Избранные эмоции
	READ_PLAYER_SAVE(S, document, "custom_emote_panel", custom_emote_panel)
	READ_PLAYER_SAVE(S, document, "custom_emote_groups", custom_emote_groups)
	READ_PLAYER_SAVE(S, document, "custom_emote_chat_order", custom_emote_chat_order)
	custom_emote_chat_panel = null
	custom_emote_sync = FALSE
	READ_PLAYER_SAVE(S, document, "custom_emote_chat_panel", custom_emote_chat_panel)
	READ_PLAYER_SAVE(S, document, "custom_emote_sync", custom_emote_sync)

	//Quirks
	READ_PLAYER_SAVE(S, document, "all_quirks", all_quirks)
	READ_PLAYER_SAVE(S, document, "innate_features", innate_features)
	sanitize_innate_features()
	READ_PLAYER_SAVE(S, document, "species_features", features["species_features"])
	features["species_features"] = sanitize_species_features(features["species_features"])

	READ_PLAYER_SAVE(S, document, "language", language)

	//Records
	READ_PLAYER_SAVE(S, document, "security_records", security_records)
	READ_PLAYER_SAVE(S, document, "medical_records", medical_records)

	//Citadel code
	READ_PLAYER_SAVE(S, document, "feature_genitals_use_skintone", features["genitals_use_skintone"])
	READ_PLAYER_SAVE(S, document, "feature_mcolor2", features["mcolor2"])
	READ_PLAYER_SAVE(S, document, "feature_mcolor3", features["mcolor3"])
	var/saved_markings = PLAYER_SAVE_VALUE(S, document, "feature_mam_body_markings")
	if(!islist(saved_markings))
		saved_markings = safe_json_decode(saved_markings)
	features["mam_body_markings"] = appearance_paint_copy_markings(saved_markings, validate = TRUE)
	READ_PLAYER_SAVE(S, document, "feature_appearance_paint", features["appearance_paint"])
	features["appearance_paint"] = appearance_paint_accessory_records(features["appearance_paint"])
	READ_PLAYER_SAVE(S, document, "feature_wings", features["wings"])
	features["wings"] = sanitize_inlist(features["wings"], GLOB.r_wings_list, "None")
	features["emissive_parts"] = safe_json_decode(PLAYER_SAVE_VALUE(S, document, "feature_emissive_parts"))
	READ_PLAYER_SAVE(S, document, "feature_mam_tail", features["mam_tail"])
	READ_PLAYER_SAVE(S, document, "feature_mam_ears", features["mam_ears"])
	READ_PLAYER_SAVE(S, document, "feature_mam_tail_animated", features["mam_tail_animated"])
	READ_PLAYER_SAVE(S, document, "feature_taur", features["taur"])
	READ_PLAYER_SAVE(S, document, "feature_mam_snouts", features["mam_snouts"])
	READ_PLAYER_SAVE(S, document, "feature_meat", features["meat_type"])
	//Xeno features
	READ_PLAYER_SAVE(S, document, "feature_xeno_tail", features["xenotail"])
	READ_PLAYER_SAVE(S, document, "feature_xeno_dors", features["xenodorsal"])
	READ_PLAYER_SAVE(S, document, "feature_xeno_head", features["xenohead"])
	//cock features
	READ_PLAYER_SAVE(S, document, "feature_has_cock", features["has_cock"])
	READ_PLAYER_SAVE(S, document, "feature_cock_shape", features["cock_shape"])
	READ_PLAYER_SAVE(S, document, "feature_cock_color", features["cock_color"])
	READ_PLAYER_SAVE(S, document, "feature_cock_length", features["cock_length"])
	READ_PLAYER_SAVE(S, document, "feature_cock_diameter_ratio", features["cock_diameter_ratio"]) //Why is this in the features but not a fucking option
	READ_PLAYER_SAVE(S, document, "feature_cock_dynamic_size", features["cock_dynamic_size"])
	READ_PLAYER_SAVE(S, document, "feature_cock_sprite_size", features["cock_sprite_size"])
	READ_PLAYER_SAVE(S, document, "feature_cock_flaccid_sprite_size", features["cock_flaccid_sprite_size"])
	READ_PLAYER_SAVE(S, document, "feature_cock_erect_sprite_size", features["cock_erect_sprite_size"])
	READ_PLAYER_SAVE(S, document, "feature_cock_flaccid_length", features["cock_flaccid_length"])
	READ_PLAYER_SAVE(S, document, "feature_cock_flaccid_width", features["cock_flaccid_width"])
	READ_PLAYER_SAVE(S, document, "feature_cock_erect_length", features["cock_erect_length"])
	READ_PLAYER_SAVE(S, document, "feature_cock_erect_width", features["cock_erect_width"])
	READ_PLAYER_SAVE(S, document, "feature_cock_diameter", features["cock_diameter"])
	READ_PLAYER_SAVE(S, document, "feature_cock_taur", features["cock_taur"])
	READ_PLAYER_SAVE(S, document, "feature_cock_visibility", features["cock_visibility"])
	READ_PLAYER_SAVE(S, document, "feature_cock_accessible", features["cock_accessible"])
	//balls features
	READ_PLAYER_SAVE(S, document, "feature_has_balls", features["has_balls"])
	READ_PLAYER_SAVE(S, document, "feature_balls_color", features["balls_color"])
	READ_PLAYER_SAVE(S, document, "feature_balls_shape", features["balls_shape"])
	READ_PLAYER_SAVE(S, document, "feature_balls_size", features["balls_size"])
	READ_PLAYER_SAVE(S, document, "feature_balls_visibility", features["balls_visibility"])
	READ_PLAYER_SAVE(S, document, "feature_balls_fluid", features["balls_fluid"])
	var/saved_balls_cum_rate
	READ_PLAYER_SAVE(S, document, "feature_balls_cum_rate", saved_balls_cum_rate)
	if(saved_balls_cum_rate)
		features["balls_cum_rate"] = saved_balls_cum_rate
	var/saved_balls_cum_max
	READ_PLAYER_SAVE(S, document, "feature_balls_cum_max", saved_balls_cum_max)
	if(saved_balls_cum_max)
		features["balls_cum_max"] = saved_balls_cum_max
	READ_PLAYER_SAVE(S, document, "feature_balls_accessible", features["balls_accessible"])
	//breasts features
	READ_PLAYER_SAVE(S, document, "feature_has_breasts", features["has_breasts"])
	READ_PLAYER_SAVE(S, document, "feature_breasts_size", features["breasts_size"])
	READ_PLAYER_SAVE(S, document, "feature_breasts_shape", features["breasts_shape"])
	READ_PLAYER_SAVE(S, document, "feature_breasts_color", features["breasts_color"])
	READ_PLAYER_SAVE(S, document, "feature_breasts_sprite_variant", features["breasts_sprite_variant"]) // BLUEMOON ADD
	READ_PLAYER_SAVE(S, document, "feature_breasts_nipples", features["breasts_nipples"]) // BLUEMOON ADD
	READ_PLAYER_SAVE(S, document, "feature_breasts_nipples_color", features["breasts_nipples_color"]) // BLUEMOON ADD
	READ_PLAYER_SAVE(S, document, "feature_breasts_producing", features["breasts_producing"])
	READ_PLAYER_SAVE(S, document, "feature_breasts_fluid", features["breasts_fluid"])
	READ_PLAYER_SAVE(S, document, "feature_breasts_visibility", features["breasts_visibility"])
	READ_PLAYER_SAVE(S, document, "feature_breasts_accessible", features["breasts_accessible"])
	//vagina features
	READ_PLAYER_SAVE(S, document, "feature_has_vag", features["has_vag"])
	READ_PLAYER_SAVE(S, document, "feature_vag_shape", features["vag_shape"])
	READ_PLAYER_SAVE(S, document, "feature_vag_color", features["vag_color"])
	READ_PLAYER_SAVE(S, document, "feature_vag_visibility", features["vag_visibility"])
	READ_PLAYER_SAVE(S, document, "feature_vag_accessible", features["vag_accessible"])
	//womb features
	READ_PLAYER_SAVE(S, document, "feature_has_womb", features["has_womb"])
	READ_PLAYER_SAVE(S, document, "feature_womb_fluid", features["womb_fluid"])
	//butt features
	READ_PLAYER_SAVE(S, document, "feature_has_butt", features["has_butt"])
	READ_PLAYER_SAVE(S, document, "feature_butt_color", features["butt_color"])
	READ_PLAYER_SAVE(S, document, "feature_butt_size", features["butt_size"])
	READ_PLAYER_SAVE(S, document, "feature_butt_visibility", features["butt_visibility"])
	READ_PLAYER_SAVE(S, document, "feature_butt_accessible", features["butt_accessible"])
	//belly features
	READ_PLAYER_SAVE(S, document, "feature_has_belly", features["has_belly"])
	READ_PLAYER_SAVE(S, document, "feature_belly_size", features["belly_size"])
	READ_PLAYER_SAVE(S, document, "feature_belly_color", features["belly_color"])
	READ_PLAYER_SAVE(S, document, "feature_belly_visibility", features["belly_visibility"])
	READ_PLAYER_SAVE(S, document, "feature_belly_accessible", features["belly_accessible"])
	//anus features
	READ_PLAYER_SAVE(S, document, "feature_has_anus", features["has_anus"])
	READ_PLAYER_SAVE(S, document, "feature_anus_color", features["anus_color"])
	READ_PLAYER_SAVE(S, document, "feature_anus_shape", features["anus_shape"])
	READ_PLAYER_SAVE(S, document, "feature_anus_visibility", features["anus_visibility"])
	READ_PLAYER_SAVE(S, document, "feature_anus_accessible", features["anus_accessible"])

	// Flavor texts, Made into a standard.
	READ_PLAYER_SAVE(S, document, "feature_flavor_text", features["flavor_text"])
	READ_PLAYER_SAVE(S, document, "feature_silicon_flavor_text", features["silicon_flavor_text"])
	READ_PLAYER_SAVE(S, document, "feature_auto_borg_headshot", features["auto_borg_headshot"])
	READ_PLAYER_SAVE(S, document, "feature_ooc_notes", features["ooc_notes"])
	READ_PLAYER_SAVE(S, document, "feature_ass_photo", features["ass_photo"])

	//SPLURT edit
	READ_PLAYER_SAVE(S, document, "feature_naked_flavor_text", features["naked_flavor_text"])
	READ_PLAYER_SAVE(S, document, "feature_custom_species_lore", features["custom_species_lore"])
	READ_PLAYER_SAVE(S, document, "feature_neckfire", features["neckfire"])
	READ_PLAYER_SAVE(S, document, "feature_neckfire_color", features["neckfire_color"])
	//end
	//death emote
	READ_PLAYER_SAVE(S, document, "feature_custom_deathgasp", features["custom_deathgasp"]) // BLUEMOON ADD - пользовательский эмоут смерти
	READ_PLAYER_SAVE(S, document, "feature_custom_deathsound", features["custom_deathsound"]) // BLUEMOON ADD - пользовательский эмоут смерти
	READ_PLAYER_SAVE(S, document, "feature_puddle_slime_fea", features["puddle_slime_fea"])
	READ_PLAYER_SAVE(S, document, "feature_slime_independent_hair", features["slime_independent_hair"])
	features["slime_independent_hair"] = isnull(features["slime_independent_hair"]) ? TRUE : (features["slime_independent_hair"] ? TRUE : FALSE)
	READ_PLAYER_SAVE(S, document, "feature_slime_transparency", features["slime_transparency"])
	features["slime_transparency"] = sanitize_slime_transparency(features["slime_transparency"])
	// Barks
	READ_PLAYER_SAVE(S, document, "bark_id", bark_id)
	READ_PLAYER_SAVE(S, document, "bark_speed", bark_speed)
	READ_PLAYER_SAVE(S, document, "bark_pitch", bark_pitch)
	READ_PLAYER_SAVE(S, document, "bark_variance", bark_variance)

	READ_PLAYER_SAVE(S, document, "vore_flags", vore_flags)
	READ_PLAYER_SAVE(S, document, "vore_taste", vore_taste)
	READ_PLAYER_SAVE(S, document, "vore_smell", vore_smell)
	READ_PLAYER_SAVE(S, document, "eating_privacy_global", eating_privacy_global)

	READ_PLAYER_SAVE(S, document, "feature_breasts_stuffing", features["breasts_stuffing"])
	READ_PLAYER_SAVE(S, document, "feature_cock_stuffing", features["cock_stuffing"])
	READ_PLAYER_SAVE(S, document, "feature_balls_stuffing", features["balls_stuffing"])
	READ_PLAYER_SAVE(S, document, "feature_vag_stuffing", features["vag_stuffing"])
	READ_PLAYER_SAVE(S, document, "feature_butt_stuffing", features["butt_stuffing"])
	READ_PLAYER_SAVE(S, document, "feature_belly_stuffing", features["belly_stuffing"])
	READ_PLAYER_SAVE(S, document, "feature_anus_stuffing", features["anus_stuffing"])

	READ_PLAYER_SAVE(S, document, "feature_inert_eggs", features["inert_eggs"])

	if(PLAYER_SAVE_VALUE(S, document, "features_cock_max_length"))
		READ_PLAYER_SAVE(S, document, "features_cock_max_length", features["cock_max_length"])
	if(PLAYER_SAVE_VALUE(S, document, "features_balls_max_size"))
		READ_PLAYER_SAVE(S, document, "features_balls_max_size", features["balls_max_size"])
	if(PLAYER_SAVE_VALUE(S, document, "features_breasts_max_size"))
		READ_PLAYER_SAVE(S, document, "features_breasts_max_size", features["breasts_max_size"])
	if(PLAYER_SAVE_VALUE(S, document, "features_belly_max_size"))
		READ_PLAYER_SAVE(S, document, "features_belly_max_size", features["belly_max_size"])
	if(PLAYER_SAVE_VALUE(S, document, "features_butt_max_size"))
		READ_PLAYER_SAVE(S, document, "features_butt_max_size", features["butt_max_size"])

	if(PLAYER_SAVE_VALUE(S, document, "features_cock_min_length"))
		READ_PLAYER_SAVE(S, document, "features_cock_min_length", features["cock_min_length"])
	if(PLAYER_SAVE_VALUE(S, document, "features_balls_min_size"))
		READ_PLAYER_SAVE(S, document, "features_balls_min_size", features["balls_min_size"])
	if(PLAYER_SAVE_VALUE(S, document, "features_breasts_min_size"))
		READ_PLAYER_SAVE(S, document, "features_breasts_min_size", features["breasts_min_size"])
	if(PLAYER_SAVE_VALUE(S, document, "features_belly_min_size"))
		READ_PLAYER_SAVE(S, document, "features_belly_min_size", features["belly_min_size"])
	if(PLAYER_SAVE_VALUE(S, document, "features_butt_min_size"))
		READ_PLAYER_SAVE(S, document, "features_butt_min_size", features["butt_min_size"])

	if("belly_prefs" in (document ? document.tree : S.dir))
		READ_PLAYER_SAVE(S, document, "belly_prefs", belly_prefs)
	else if(!provided)
		// Старый отдельный JSON читается один раз; последующие записи входят в снимок слота.
		var/char_vr_path = "[vr_path]/character_[default_slot]_v2.json"
		if(fexists(char_vr_path))
			try
				var/list/json_from_file = json_decode(file2text(char_vr_path))
				if(!islist(json_from_file) || !("belly_prefs" in json_from_file))
					throw EXCEPTION("Неполный отдельный JSON персонажа")
				belly_prefs = json_from_file["belly_prefs"]
			catch(var/exception/failure)
				player_save_error("Не удалось прочитать отдельный JSON персонажа: [failure.name]")
				return FALSE

	READ_PLAYER_SAVE(S, document, "alt_titles_preferences", alt_titles_preferences)
	// Загружаем комплект заново, чтобы отсутствующая запись не наследовалась от другого персонажа.
	var/saved_loadout = PLAYER_SAVE_VALUE(S, document, "loadout")
	loadout_data = istext(saved_loadout) ? safe_json_decode(saved_loadout) : list()
	if(!islist(loadout_data))
		loadout_data = list()
	var/preset_slot_key = "SAVE_[LOADOUT_PRESET_SLOT]"
	var/list/working_preset_loadout = loadout_data[preset_slot_key]
	// Старый загрузчик превращал отсутствующий слот в пустой список и сохранял его на диск.
	var/restore_preset_loadout = !islist(working_preset_loadout) || (!length(working_preset_loadout) && !PLAYER_SAVE_VALUE(S, document, "preset_loadout_initialized"))
	// Старый deepCopyList записывал массив предметов как JSON-объект с ключом "/list".
	if(islist(working_preset_loadout) && length(working_preset_loadout) == 1 && working_preset_loadout[1] == "/list")
		restore_preset_loadout = TRUE
	if(istext(saved_loadout))
		for(var/loadout_save_index = LOADOUT_PRESET_SLOT, loadout_save_index <= MAXIMUM_LOADOUT_SAVES, loadout_save_index++)
			var/save_key = "SAVE_[loadout_save_index]"
			var/list/sanitize_entries = loadout_data[save_key]
			if(islist(sanitize_entries) && LAZYLEN(sanitize_entries))
				for(var/list/entry in sanitize_entries)
					for(var/setting in entry)
						switch(setting)
							if(LOADOUT_ITEM)
								if(!ispath(entry[setting]))
									continue
							if(LOADOUT_COLOR)
								if(islist(entry[setting]))
									var/list/colors = entry[setting]
									if(!LAZYLEN(colors))
										entry[setting] = list("#FFFFFF")
									else
										for(var/i in 1 to colors.len)
											var/polychromic = colors[i]
											if(!istext(polychromic))
												if(islist(polychromic))
													var/list/matrix = polychromic
													var/list/default_color
													var/loadout_item_type = entry[LOADOUT_ITEM]
													if(ispath(loadout_item_type) && islist(GLOB.loadout_items))
														for(var/cat in GLOB.loadout_items)
															var/list/subcategories = GLOB.loadout_items[cat]
															if(!islist(subcategories))
																continue
															for(var/subcat in subcategories)
																var/list/items = subcategories[subcat]
																if(!islist(items))
																	continue
																for(var/item_name in items)
																	var/datum/gear/G = items[item_name]
																	if(G?.type == loadout_item_type && length(G.loadout_initial_colors))
																		default_color = G.loadout_initial_colors
																		break
																if(default_color)
																	break
														if(default_color)
															break
													var/source_color = "#FFFFFF"
													if(default_color && i <= length(default_color))
														source_color = default_color[i]
													var/mode = entry[LOADOUT_COLOR_MODE]
													if(mode == COLORMATE_HSV || mode == COLORMATE_MATRIX)
														if(!(length(matrix) >= 9 && length(matrix) <= 12) || !isnum(matrix[1]))
															colors[i] = "#FFFFFF"
													else
														if(length(matrix) >= 9 && length(matrix) <= 12)
															if(!isnum(matrix[1]) || !isnum(matrix[2]) || !isnum(matrix[3]) || !isnum(matrix[4]) || !isnum(matrix[5]) || !isnum(matrix[6]) || !isnum(matrix[7]) || !isnum(matrix[8]) || !isnum(matrix[9]))
																colors[i] = "#FFFFFF"
															else
																var/r_part = hex2num(copytext(source_color, 2, 4)) / 255
																var/g_part = hex2num(copytext(source_color, 4, 6)) / 255
																var/b_part = hex2num(copytext(source_color, 6, 8)) / 255
																var/new_r = round(clamp((r_part * matrix[1] + g_part * matrix[2] + b_part * matrix[3]) * 255, 0, 255))
																var/new_g = round(clamp((r_part * matrix[4] + g_part * matrix[5] + b_part * matrix[6]) * 255, 0, 255))
																var/new_b = round(clamp((r_part * matrix[7] + g_part * matrix[8] + b_part * matrix[9]) * 255, 0, 255))
																colors[i] = rgb(new_r, new_g, new_b)
														else
															colors[i] = "#FFFFFF"
												else
													colors[i] = "#FFFFFF"
											else if(!findtext(polychromic, regex(@"^#[0-9a-fA-F]{6}$")))
												colors[i] = "#FFFFFF"
								else
									entry -= setting

							// Already html_encoded at write time by stripped_input(); re-encoding
							// here double-encodes (& -> &amp; -> &amp;amp;) on every load. Only bound
							// length, and only for text - a malformed savefile could hold a non-text
							// value here, which trim() would choke on.
							if(LOADOUT_CUSTOM_NAME)
								if(istext(entry[setting]))
									entry[setting] = trim(entry[setting], MAX_NAME_LEN)
							if(LOADOUT_CUSTOM_DESCRIPTION)
								if(istext(entry[setting]))
									entry[setting] = trim(entry[setting], 500)

				loadout_data[save_key] = sanitize_entries.Copy()
			else
				loadout_data[save_key] = list()

	//let's remember their last used slot, i'm sure "oops i brought the wrong stuff" will be an issue now
	READ_PLAYER_SAVE(S, document, "loadout_slot", loadout_slot)
	READ_PLAYER_SAVE(S, document, "character_presets", character_presets)
	READ_PLAYER_SAVE(S, document, "active_character_preset", active_character_preset)
	// BLUEMOON ADD - загрузка переключателя лодаута
	READ_PLAYER_SAVE(S, document, "loadout_enabled", loadout_enabled)
	// BLUEMOON ADD END

	//try to fix any outdated data if necessary
	//preference updating will handle saving the updated data for us.
	if(needs_update >= 0)
		update_character(needs_update, S, document)		//needs_update == savefile_version if we need an update (positive integer)

	//Sanitize

	real_name = reject_bad_name(real_name, TRUE)
	character_slot_name = player_save_slot_name(character_slot_name)
	gender = sanitize_gender(gender, TRUE, TRUE)
	features["body_model"] = sanitize_gender(features["body_model"], FALSE, FALSE, gender == FEMALE ? FEMALE : MALE)
	features["vox_body_model"] = resolve_vox_body_model(features["vox_body_model"]) // Bluemoon ADD
	features["vox_body_color"] = sanitize_vox_body_color(features["vox_body_color"]) // Bluemoon ADD
	features["vox_limb_color"] = sanitize_vox_limb_color(features["vox_limb_color"]) // Bluemoon ADD
	features["vox_tail_color"] = sanitize_vox_tail_color(features["vox_tail_color"]) // Bluemoon ADD
	if(features["vox_body_model"] == "Paradise" && features["vox_body_color"] == VOX_BODY_COLOR_DEFAULT) // Bluemoon ADD: Keep the look of old baked Paradise presets.
		var/legacy_vox_color = get_legacy_vox_paradise_tone_color(legacy_vox_paradise_tone)
		if(legacy_vox_color)
			features["vox_body_color"] = legacy_vox_color
	if(features["vox_body_model"] == "Paradise" && !had_saved_vox_limb_color && features["vox_body_color"] != VOX_BODY_COLOR_DEFAULT) // Bluemoon ADD: Старые персонажи красились целиком, поэтому конечности получают тот же цвет.
		features["vox_limb_color"] = features["vox_body_color"]
	if(!real_name)
		real_name = random_unique_name(gender)
	custom_species = reject_bad_name(custom_species, TRUE)
	for(var/custom_name_id in GLOB.preferences_custom_names)
		var/namedata = GLOB.preferences_custom_names[custom_name_id]
		custom_names[custom_name_id] = reject_bad_name(custom_names[custom_name_id],namedata["allow_numbers"])
		if(!custom_names[custom_name_id])
			custom_names[custom_name_id] = get_default_name(custom_name_id)

	nameless = sanitize_integer(nameless, 0, 1, initial(nameless))
	be_random_name = sanitize_integer(be_random_name, 0, 1, initial(be_random_name))
	be_random_body = sanitize_integer(be_random_body, 0, 1, initial(be_random_body))
	features["fuzzy"] = sanitize_integer(features["fuzzy"], 0, 1, initial(features["fuzzy"]))

	hair_style = sanitize_inlist(hair_style, GLOB.hair_styles_list)
	facial_hair_style = sanitize_inlist(facial_hair_style, GLOB.facial_hair_styles_list)
	underwear = sanitize_inlist(underwear, GLOB.underwear_list)
	undershirt = sanitize_inlist(undershirt, GLOB.undershirt_list)
	undie_color = sanitize_hexcolor(undie_color, 6, FALSE, initial(undie_color))
	shirt_color = sanitize_hexcolor(shirt_color, 6, FALSE, initial(shirt_color))
	socks = sanitize_inlist(socks, GLOB.socks_list)
	socks_color = sanitize_hexcolor(socks_color, 6, FALSE, initial(socks_color))
	age = sanitize_integer(age, AGE_MIN, AGE_MAX_INPUT, initial(age))
	hair_color = sanitize_hexcolor(hair_color, 6, FALSE)
	facial_hair_color = sanitize_hexcolor(facial_hair_color, 6, FALSE)
	grad_style = sanitize_inlist(grad_style, GLOB.hair_gradients_list, "None")
	grad_color = sanitize_hexcolor(grad_color, 6, FALSE)
	eye_type = sanitize_inlist(eye_type, GLOB.eye_types, DEFAULT_EYES_TYPE)
	shriek_type = sanitize_inlist(shriek_type, GLOB.shriek_types, SHRIEK_TYPE_GENERIC) // BLUEMOON ADD
	onelife_death_type = sanitize_inlist(onelife_death_type, GLOB.onelife_death_forms, "Пепел") // BLUEMOON ADD
	distant_start_enabled = sanitize_integer(distant_start_enabled, FALSE, TRUE, TRUE)
	//фобия из старого сейва, которой больше нет в пуле, сбрасывается в "случайную",
	//но только когда пул уже собран: игроки переподключаются к серверу задолго до
	//инициализации SStraumas, и проверка по пустому списку стирала живой выбор -
	//навсегда, потому что следующий же save_character писал null на диск
	if(SStraumas)
		phobia_type = SStraumas.sanitize_phobia_type(phobia_type)
	left_eye_color = sanitize_hexcolor(left_eye_color, 6, FALSE)
	right_eye_color = sanitize_hexcolor(right_eye_color, 6, FALSE)
	blink_enabled = sanitize_integer(blink_enabled, FALSE, TRUE, TRUE)
	blink_style = sanitize_inlist(blink_style, GLOB.blink_styles, BLINK_STYLE_NORMAL)
	blink_speed = sanitize_integer(blink_speed, BLINK_SPEED_MIN, BLINK_SPEED_MAX, BLINK_SPEED_NORMAL)
	if(length(eyelid_color))
		eyelid_color = sanitize_hexcolor(eyelid_color, 6, FALSE)
	else
		eyelid_color = ""

	var/static/allow_custom_skintones
	if(isnull(allow_custom_skintones))
		allow_custom_skintones = CONFIG_GET(flag/allow_custom_skintones)
	use_custom_skin_tone = allow_custom_skintones ? sanitize_integer(use_custom_skin_tone, FALSE, TRUE, initial(use_custom_skin_tone)) : FALSE
	if(use_custom_skin_tone)
		skin_tone = sanitize_hexcolor(skin_tone, 6, TRUE, "#FFFFFF")
	else
		skin_tone = sanitize_inlist(skin_tone, GLOB.skin_tones - GLOB.nonstandard_skin_tones, initial(skin_tone))

	features["horns_color"] = sanitize_hexcolor(features["horns_color"], 6, FALSE, "85615a")
	features["wings_color"] = sanitize_hexcolor(features["wings_color"], 6, FALSE, "FFFFFF")
	features["insect_fluff_color"] = sanitize_hexcolor(features["insect_fluff_color"], 6, FALSE, features["wings_color"])
	features["insect_markings_color"] = sanitize_hexcolor(features["insect_markings_color"], 6, FALSE, features["wings_color"])
	backbag = sanitize_inlist(backbag, GLOB.backbaglist, initial(backbag))
	jumpsuit_style = sanitize_inlist(jumpsuit_style, GLOB.jumpsuitlist, initial(jumpsuit_style))
	uplink_spawn_loc = sanitize_inlist(uplink_spawn_loc, GLOB.uplink_spawn_loc_list, initial(uplink_spawn_loc))
	features["mcolor"] = sanitize_hexcolor(features["mcolor"], 6, FALSE)
	features["tail_lizard"] = sanitize_inlist(features["tail_lizard"], GLOB.tails_list_lizard)
	var/loaded_mam_tail = features["mam_tail"] // Bluemoon ADD: Удалённые запечённые варианты Primalis переходят на перекрашиваемый хвост.
	features["mam_tail"] = sanitize_inlist(loaded_mam_tail, GLOB.mam_tails_list, "None")
	if(istype(pref_species, /datum/species/mammal/vox) && !istype(GLOB.mam_tails_list[features["mam_tail"]], /datum/sprite_accessory/tails/mam_tails/vox))
		features["mam_tail"] = resolve_vox_tail_style(loaded_mam_tail)
	features["snout"] = sanitize_inlist(features["snout"], GLOB.snouts_list)
	features["horns"] = sanitize_inlist(features["horns"], GLOB.horns_list)
	features["ears"] = sanitize_inlist(features["ears"], GLOB.ears_list)
	features["frills"] = sanitize_inlist(features["frills"], GLOB.frills_list)
	features["spines"] = sanitize_inlist(features["spines"], GLOB.spines_list)
	features["legs"] = sanitize_inlist(features["legs"], GLOB.legs_list, "Plantigrade")
	features["deco_wings"] = sanitize_inlist(features["deco_wings"], GLOB.deco_wings_list, "None")
	features["insect_fluff"] = sanitize_inlist(features["insect_fluff"], GLOB.insect_fluffs_list)
	features["insect_markings"] = sanitize_inlist(features["insect_markings"], GLOB.insect_markings_list, "None")
	features["insect_wings"] = sanitize_inlist(features["insect_wings"], GLOB.insect_wings_list)
	features["arachnid_legs"] = sanitize_inlist(features["arachnid_legs"], GLOB.arachnid_legs_list, "Plain")
	features["arachnid_spinneret"] = sanitize_inlist(features["arachnid_spinneret"], GLOB.arachnid_spinneret_list, "Plain")
	features["arachnid_mandibles"] = sanitize_inlist(features["arachnid_mandibles"], GLOB.arachnid_mandibles_list, "Plain")
	if(!islist(features["emissive_parts"]))
		features["emissive_parts"] = list()
	else
		var/list/filtered_emissive_parts = list()
		for(var/part in features["emissive_parts"])
			if(part in GLOB.emissive_parts_list)
				filtered_emissive_parts += part
		features["emissive_parts"] = filtered_emissive_parts

	var/static/size_min
	if(!size_min)
		size_min = CONFIG_GET(number/body_size_min)
	var/static/size_max
	if(!size_max)
		size_max = CONFIG_GET(number/body_size_max)
	features["body_size"] = sanitize_num_clamp(features["body_size"], size_min, size_max, RESIZE_DEFAULT_SIZE, 0.0001)
	features["character_height"] = sanitize_inlist(features["character_height"], GLOB.character_height_presets, CHARACTER_HEIGHT_AVERAGE)
	features["normalized_size"] = sanitize_num_clamp(features["normalized_size"], max(size_min, 0.81), min(size_max, 1.2), RESIZE_NORMAL, 0.0001)

	var/static/list/B_sizes
	if(!B_sizes)
		var/list/L = CONFIG_GET(keyed_list/breasts_cups_prefs)
		B_sizes = L.Copy()
	var/static/min_D
	if(!min_D)
		min_D = CONFIG_GET(number/penis_min_inches_prefs)
	var/static/max_D
	if(!max_D)
		max_D = CONFIG_GET(number/penis_max_inches_prefs)
	var/static/min_B
	if(!min_B)
		min_B = CONFIG_GET(number/butt_min_size_prefs)
	var/static/max_B
	if(!max_B)
		max_B = CONFIG_GET(number/butt_max_size_prefs)
	var/static/min_belly
	if(!min_belly)
		min_belly = CONFIG_GET(number/belly_min_size_prefs)
	var/static/max_belly
	if(!max_belly)
		max_belly = CONFIG_GET(number/belly_max_size_prefs)
	var/static/min_diameter_ratio
	if(!min_diameter_ratio)
		min_diameter_ratio = CONFIG_GET(number/diameter_ratio_min_size_prefs)
	var/static/max_diameter_ratio
	if(!max_diameter_ratio)
		max_diameter_ratio = CONFIG_GET(number/diameter_ratio_max_size_prefs)


	var/safe_visibilities = CONFIG_GET(str_list/safe_visibility_toggles)

	features["breasts_size"] = sanitize_inlist(features["breasts_size"], B_sizes, BREASTS_SIZE_DEF)
	features["cock_length"] = sanitize_integer(features["cock_length"], min_D, max_D, COCK_SIZE_DEF)
	features["cock_diameter_ratio"] = sanitize_num_clamp(features["cock_diameter_ratio"], min_diameter_ratio, max_diameter_ratio, COCK_DIAMETER_RATIO_DEF) // BLUEMOON EDIT - sanitize_integer заменён на sanitize_num_clamp, т.к. первый округляет значения, а по условиям округление не подходит
	features["cock_dynamic_size"] = sanitize_integer(features["cock_dynamic_size"], 0, 1, FALSE)
	features["cock_sprite_size"] = sanitize_inlist(features["cock_sprite_size"], GLOB.cock_sprite_sizes, COCK_SPRITE_SIZE_AUTO)
	features["cock_flaccid_sprite_size"] = sanitize_inlist(features["cock_flaccid_sprite_size"], GLOB.cock_sprite_sizes, COCK_SPRITE_SIZE_AUTO)
	features["cock_erect_sprite_size"] = sanitize_inlist(features["cock_erect_sprite_size"], GLOB.cock_sprite_sizes, COCK_SPRITE_SIZE_AUTO)
	features["cock_flaccid_length"] = sanitize_integer(features["cock_flaccid_length"], min_D, max_D, features["cock_length"])
	features["cock_erect_length"] = sanitize_integer(features["cock_erect_length"], min_D, max_D, features["cock_length"])
	features["cock_flaccid_width"] = sanitize_num_clamp(features["cock_flaccid_width"], 0.1, max_D, features["cock_length"] * features["cock_diameter_ratio"])
	features["cock_erect_width"] = sanitize_num_clamp(features["cock_erect_width"], 0.1, max_D, features["cock_length"] * features["cock_diameter_ratio"])
	features["butt_size"] = sanitize_integer(features["butt_size"], min_B, max_B, BUTT_SIZE_DEF)
	features["belly_size"] = sanitize_integer(features["belly_size"], min_belly, max_belly, BELLY_SIZE_DEF)
	features["breasts_shape"] = sanitize_inlist(features["breasts_shape"], GLOB.breasts_shapes_list, DEF_BREASTS_SHAPE)
	features["cock_shape"] = sanitize_inlist(features["cock_shape"], GLOB.cock_shapes_list, DEF_COCK_SHAPE)
	features["balls_shape"] = sanitize_inlist(features["balls_shape"], GLOB.balls_shapes_list, DEF_BALLS_SHAPE)
	features["vag_shape"] = sanitize_inlist(features["vag_shape"], GLOB.vagina_shapes_list, DEF_VAGINA_SHAPE)
	features["anus_shape"] = sanitize_inlist(features["anus_shape"], GLOB.anus_shapes_list, DEF_ANUS_SHAPE)
	features["breasts_color"] = sanitize_hexcolor(features["breasts_color"], 6, FALSE, "FFFFFF")
	features["breasts_sprite_variant"] = sanitize_inlist(features["breasts_sprite_variant"], list("New", "Old"), "New")  // BLUEMOON ADD
	features["breasts_nipples"] = sanitize_integer(features["breasts_nipples"], 0, 1, FALSE)                    // BLUEMOON ADD
	features["breasts_nipples_color"] = sanitize_hexcolor(features["breasts_nipples_color"], 6, FALSE, "FFFFFF") // BLUEMOON ADD
	features["cock_color"] = sanitize_hexcolor(features["cock_color"], 6, FALSE, "FFFFFF")
	features["balls_color"] = sanitize_hexcolor(features["balls_color"], 6, FALSE, "FFFFFF")
	features["vag_color"] = sanitize_hexcolor(features["vag_color"], 6, FALSE, "FFFFFF")
	features["belly_color"] = sanitize_hexcolor(features["belly_color"], 6, FALSE, "FFFFFF")
	features["anus_color"] = sanitize_hexcolor(features["anus_color"], 6, FALSE, "FFFFFF")
	features["breasts_visibility"] = sanitize_inlist(features["breasts_visibility"], safe_visibilities, GEN_VISIBLE_NO_UNDIES)
	features["cock_visibility"] = sanitize_inlist(features["cock_visibility"], safe_visibilities, GEN_VISIBLE_NO_UNDIES)
	features["balls_visibility"] = sanitize_inlist(features["balls_visibility"], safe_visibilities, GEN_VISIBLE_NO_UNDIES)
	features["vag_visibility"] = sanitize_inlist(features["vag_visibility"], safe_visibilities, GEN_VISIBLE_NO_UNDIES)
	features["butt_visibility"] = sanitize_inlist(features["butt_visibility"], safe_visibilities, GEN_VISIBLE_NO_UNDIES)
	features["belly_visibility"] = sanitize_inlist(features["belly_visibility"], safe_visibilities, GEN_VISIBLE_NO_UNDIES)
	features["anus_visibility"] = sanitize_inlist(features["anus_visibility"], safe_visibilities, GEN_VISIBLE_NO_UNDIES)

	custom_speech_verb_ru = sanitize_integer(custom_speech_verb_ru, 0, 1, initial(custom_speech_verb_ru))
	if(!(custom_speech_verb in GLOB.speech_verbs) && !(custom_speech_verb in GLOB.speech_verbs_ru))
		custom_speech_verb = GLOB.speech_verbs[1]
	custom_tongue = sanitize_inlist(custom_tongue, GLOB.roundstart_tongues, "default")

	security_records = istext(security_records) ? security_records : ""
	medical_records = istext(medical_records) ? medical_records : ""

	features["flavor_text"]	= copytext_char(features["flavor_text"], 1, MAX_FLAVOR_LEN)
	features["naked_flavor_text"] = copytext_char(features["naked_flavor_text"], 1, MAX_FLAVOR_LEN) //SPLURT edit
	features["custom_deathgasp"] = copytext_char(features["custom_deathgasp"], 1, MAX_DEATHGASP_LEN) // BLUEMOON ADD - пользовательский эмоут смерти
	features["custom_deathsound"] = copytext_char(features["custom_deathsound"], 1, MAX_DEATHGASP_LEN) // BLUEMOON ADD - пользовательский эмоут смерти
	features["silicon_flavor_text"] = copytext_char(features["silicon_flavor_text"], 1, MAX_FLAVOR_LEN)
	features["auto_borg_headshot"] = sanitize_integer(features["auto_borg_headshot"], FALSE, TRUE, TRUE)
	features["custom_species_lore"] = copytext_char(features["custom_species_lore"], 1, MAX_FLAVOR_LEN) //SPLURT edit
	features["ooc_notes"] = copytext_char(features["ooc_notes"], 1, MAX_FLAVOR_LEN)
	features["ass_photo"] = sanitize_text(features["ass_photo"])

	//Headshots
	features["headshot_links"] = sanitize_islist(features["headshot_links"], list())
	headshots_temp = features["headshot_links"]
	if(headshots_temp.len != MAX_HEADSHOTS)
		if(headshots_temp.len < MAX_HEADSHOTS)
			for(var/i = headshots_temp.len, i+1 <= MAX_HEADSHOTS, i++)
				headshots_temp[i+1] = null
		else
			headshots_temp.Cut(MAX_HEADSHOTS+1)
	for(var/i = 1, i <= headshots_temp.len, i++)
		headshots_temp[i] = sanitize_text(headshots_temp[i])

	features["headshot_naked_links"] = sanitize_islist(features["headshot_naked_links"], list())
	headshots_temp = features["headshot_naked_links"]
	if(headshots_temp.len != MAX_HEADSHOTS_NAKED)
		if(headshots_temp.len < MAX_HEADSHOTS_NAKED)
			for(var/i = headshots_temp.len, i+1 <= MAX_HEADSHOTS_NAKED, i++)
				headshots_temp[i+1] = null
		else
			headshots_temp.Cut(MAX_HEADSHOTS_NAKED+1)
	for(var/i = 1, i <= headshots_temp.len, i++)
		headshots_temp[i] = sanitize_text(headshots_temp[i])

	//load every advanced coloring mode thing in one go
	//THIS MUST BE DONE AFTER ALL FEATURE SAVES OR IT WILL NOT WORK
	for(var/feature in features)
		var/feature_value = features[feature]
		if(feature_value)
			var/ref_list = GLOB.mutant_reference_list[feature]
			if(ref_list)
				var/datum/sprite_accessory/accessory = ref_list[feature_value]
				if(accessory)
					var/mutant_string = accessory.mutant_part_string
					if(!mutant_string)
						if(istype(accessory, /datum/sprite_accessory/mam_body_markings))
							mutant_string = "mam_body_markings"
					var/primary_string = "[mutant_string]_primary"
					var/secondary_string = "[mutant_string]_secondary"
					var/tertiary_string = "[mutant_string]_tertiary"
					if(accessory.color_src == MATRIXED && !accessory.matrixed_sections && feature_value != "None")
						message_admins("Sprite Accessory Failure (loading data): Accessory [accessory.type] is a matrixed item without any matrixed sections set!")
						continue
					if(PLAYER_SAVE_VALUE(S, document, "feature_[primary_string]"))
						READ_PLAYER_SAVE(S, document, "feature_[primary_string]", features[primary_string])
					if(PLAYER_SAVE_VALUE(S, document, "feature_[secondary_string]"))
						READ_PLAYER_SAVE(S, document, "feature_[secondary_string]", features[secondary_string])
					if(PLAYER_SAVE_VALUE(S, document, "feature_[tertiary_string]"))
						READ_PLAYER_SAVE(S, document, "feature_[tertiary_string]", features[tertiary_string])

	// Bluemoon ADD: старые хвосты вокса следовали цвету чешуи или продвинутой раскраске; сохраняем окрас после выделения отдельного цвета хвоста.
	if(istype(pref_species, /datum/species/mammal/vox) && !had_saved_vox_tail_color)
		var/legacy_tail_color
		if(features["color_scheme"] == ADVANCED_CHARACTER_COLORING)
			var/advanced_tail = features["tail_primary"]
			if(istext(advanced_tail) && advanced_tail != "FFFFFF" && advanced_tail != "F8F8F8")
				legacy_tail_color = sanitize_vox_tail_color(advanced_tail)
		if(!legacy_tail_color)
			var/legacy_body_color = get_vox_body_color(features)
			if(legacy_body_color != VOX_BODY_COLOR_DEFAULT)
				legacy_tail_color = legacy_body_color
		if(legacy_tail_color)
			features["vox_tail_color"] = legacy_tail_color
		features -= "tail_primary"

	persistent_scars = sanitize_integer(persistent_scars)
	scars_list["1"] = sanitize_text(scars_list["1"])
	scars_list["2"] = sanitize_text(scars_list["2"])
	scars_list["3"] = sanitize_text(scars_list["3"])
	scars_list["4"] = sanitize_text(scars_list["4"])
	scars_list["5"] = sanitize_text(scars_list["5"])

	bark_id = sanitize_inlist(bark_id, GLOB.bark_list, pick(GLOB.bark_random_list))
	var/datum/bark/bark_path = GLOB.bark_list[bark_id]
	bark_speed = sanitize_num_clamp(bark_speed, initial(bark_path.minspeed), initial(bark_path.maxspeed), initial(bark_speed))
	bark_pitch = sanitize_num_clamp(bark_pitch, initial(bark_path.minpitch), initial(bark_path.maxpitch), BARK_PITCH_RAND(gender))
	bark_variance = sanitize_num_clamp(bark_variance, initial(bark_path.minvariance), initial(bark_path.maxvariance), BARK_VARIANCE_RAND)

	joblessrole = sanitize_integer(joblessrole, 1, 3, initial(joblessrole))
	//Validate job prefs
	for(var/j in job_preferences)
		if(job_preferences["[j]"] != JP_LOW && job_preferences["[j]"] != JP_MEDIUM && job_preferences["[j]"] != JP_HIGH)
			job_preferences -= j

	// Очищаем старые названия эмоций, чтобы их снова можно было переименовать и удалить.
	custom_emote_panel = sanitize_custom_emote_panel(custom_emote_panel)
	custom_emote_groups = sanitize_custom_emote_groups(custom_emote_groups)
	if(isnull(custom_emote_chat_panel))
		// В старых сохранениях обе панели использовали один список.
		custom_emote_chat_panel = list()
		copy_missing_custom_emotes(custom_emote_chat_panel, custom_emote_panel)
	else
		custom_emote_chat_panel = sanitize_custom_emote_panel(custom_emote_chat_panel)
	custom_emote_chat_order = sanitize_custom_emote_chat_order(custom_emote_chat_order, custom_emote_chat_panel)
	custom_emote_sync = sanitize_integer(custom_emote_sync, FALSE, TRUE, FALSE)
	for(var/emote_name in custom_emote_panel)
		var/list/entry = custom_emote_panel[emote_name]
		if(islist(entry) && (entry["group"] == EMOTE_PANEL_UNGROUPED_COLOR_KEY || !(entry["group"] in custom_emote_groups)))
			entry -= "group"

	all_quirks = SANITIZE_LIST(all_quirks)

	language = SANITIZE_LIST(language)

	if(length(language))
		// This line, prevents wiping their languages because the subsystem was not ready
		var/list/all_possible_languages = SSlanguage.initialized ? SSlanguage.languages_by_name : typesof(/datum/language)
		var/list/lang_names
		// Subsystem ready, let's do it with our cached stuff
		if(length(SSlanguage.languages_by_name))
			for(var/language_sanitization in all_possible_languages)
				var/datum/language/language_sanitization_datum = all_possible_languages[language_sanitization]
				// Don't check for existance, at this point, if it doesn't exist, we need a runtime.
				if(!language_sanitization_datum.key)
					continue
				LAZYADD(lang_names, language_sanitization_datum.name)
		// Subsystem NOT ready, let's do it the annoying way.
		else
			for(var/datum/language/language_sanitization as anything in all_possible_languages)
				if(!initial(language_sanitization.key))
					continue
				LAZYADD(lang_names, initial(language_sanitization.name))
		for(var/language_entry in language)
			// Valid language, just ignore it
			if(LAZYFIND(lang_names, language_entry))
				continue
			// Remove the entry if the language does not exist in the codebase
			LAZYREMOVE(language, language_entry)

	vore_flags = sanitize_integer(vore_flags, 0, MAX_VORE_FLAG, 0)
	vore_taste = copytext(vore_taste, 1, MAX_TASTE_LEN)
	vore_smell = copytext(vore_smell, 1, MAX_TASTE_LEN)
	eating_privacy_global = eating_privacy_global ? TRUE : FALSE
	belly_prefs = SANITIZE_LIST(belly_prefs)

	//SPLURT EDIT BEGIN - gregnancy
	READ_PLAYER_SAVE(S, document, "virile", virility)
	READ_PLAYER_SAVE(S, document, "fertile", fertility)
	if(PLAYER_SAVE_VALUE(S, document, "egg_shell"))
		READ_PLAYER_SAVE(S, document, "egg_shell", egg_shell)
	READ_PLAYER_SAVE(S, document, "pregnancy_inflation", pregnancy_inflation)
	READ_PLAYER_SAVE(S, document, "pregnancy_breast_growth", pregnancy_breast_growth)
	//SPLURT EDIT END

	loadout_enabled = sanitize_integer(loadout_enabled, FALSE, TRUE, TRUE) // BLUEMOON ADD

	alt_titles_preferences = SANITIZE_LIST(alt_titles_preferences)
	if(SSjob)
		for(var/datum/job/job in SSjob.occupations)
			if(alt_titles_preferences[job.title])
				if(!(alt_titles_preferences[job.title] in job.alt_titles))
					alt_titles_preferences.Remove(job.title)

	cit_character_pref_load(S, document)

	READ_PLAYER_SAVE(S, document, "split_eye_colors", split_eye_colors)
	READ_PLAYER_SAVE(S, document, "bgstate", bgstate)
	split_eye_colors = sanitize_integer(split_eye_colors, FALSE, TRUE, FALSE)
	if(!(bgstate in bgstate_options))
		bgstate = initial(bgstate)

	if(!sand_character_pref_load(S, !provided, document, needs_update))
		return FALSE

	splurt_character_pref_load(S, document)

	bluemoon_character_pref_load(S, document)
	// Вес и остальные настройки слота уже загружены; версия 87 обновляет все слоты при входе.
	migrate_legacy_body_mods()
	sanitize_character_presets()
	loadout_slot = sanitize_num_clamp(loadout_slot, LOADOUT_PRESET_SLOT, MAXIMUM_LOADOUT_SAVES, active_character_preset ? LOADOUT_PRESET_SLOT : initial(loadout_slot), TRUE)
	if(restore_preset_loadout && active_character_preset)
		var/list/active_preset = character_presets[active_character_preset]
		var/list/restored_preset = list("loadout" = deepCopyList(active_preset["loadout"]))
		clean_character_preset_loadout(restored_preset)
		loadout_data[preset_slot_key] = restored_preset["loadout"]

	load_tattoo_prefs(S, document) // BLUEMOON ADD - загрузка татуировок
	if(!provided)
		character_setup_ui?.record_saved_state()

	if(parent?.prefs == src)
		parent.tgui_panel?.emotes_send_list()

	return document || S

/// Имена персонажей по слотам (null - слот пуст) из индекса корня, без открытия анкет.
/datum/preferences/proc/get_slot_names()
	if(length(slot_names_cache) != max_save_slots && !load_slot_index())
		return null
	return slot_names_cache

/// Названия слотов из того же индекса корня; дальше кэш правится при записи и удалении.
/datum/preferences/proc/get_slot_custom_names()
	if(length(slot_custom_names_cache) != max_save_slots && !load_slot_index())
		return null
	return slot_custom_names_cache

/datum/preferences/proc/load_slot_index()
	var/datum/player_save_json/account/storage = get_player_save_storage()
	if(!storage || player_save_blocked)
		return FALSE
	var/list/index = storage.character_index(max_save_slots)
	if(!islist(index))
		player_save_error(storage.error)
		return FALSE
	var/list/names = new /list(max_save_slots)
	var/list/custom_slot_names = new /list(max_save_slots)
	for(var/slot in 1 to max_save_slots)
		var/list/entry = index["character[slot]"]
		names[slot] = entry?[1]
		if(!names[slot])
			continue
		custom_slot_names[slot] = player_save_slot_name(entry[2])
	slot_names_cache = names
	slot_custom_names_cache = custom_slot_names
	return TRUE

// Создаём независимого персонажа через обычный формат сохранения, чтобы не наследовать данные прежнего слота.
/datum/preferences/proc/create_character(slot)
	if(!path)
		return FALSE
	var/datum/preferences/defaults = new
	defaults.path = path
	var/savefile/template = defaults.save_character(bypass_cooldown = TRUE, silent = TRUE, export = TRUE)
	defaults.path = null
	qdel(defaults)
	if(!template || !load_character(slot, bypass_cooldown = TRUE, provided = template))
		return FALSE
	return save_character(bypass_cooldown = TRUE, silent = TRUE)

/// Публикует удаление в корне, не пересохраняя остальные анкеты.
/// Если удаляется текущий слот, переключается на первый непустой, а вместо последнего создаёт нового.
/datum/preferences/proc/delete_character(slot)
	if(!path || !isnum(slot) || !(slot >= 1 && slot <= max_save_slots) || slot != round(slot))
		return FALSE
	var/datum/player_save_document/root = open_player_document()
	if(!root)
		return FALSE
	var/key = "character[slot]"
	if(!(key in root.tree))
		return FALSE
	var/deleted_name
	if(islist(root.directories))
		var/datum/player_save_json/account/storage = get_player_save_storage()
		// Проверка удаляемого раздела сохраняет согласованный откат при повреждении.
		var/datum/player_save_character_transaction/transaction = storage.character_transaction(key)
		if(!transaction)
			player_save_error(storage.error)
			return FALSE
		deleted_name = transaction.character.read("real_name")
		if(!deleted_name)
			return FALSE
		root = transaction.root
		root.remove(key)
		if(!root.commit())
			player_save_error(storage.error)
			return FALSE
	else
		// Старый монолит сначала переносится целиком с сохранением неизвестных разделов.
		var/savefile/S = open_player_save()
		if(!S)
			return FALSE
		S.cd = "/[key]"
		var/check_name
		S["real_name"] >> check_name
		if(!check_name)
			return FALSE
		S.cd = "/"
		S.dir.Remove(key)
		if(!commit_player_save(S))
			return FALSE
		deleted_name = check_name
	if(slots_joined_as && ("[slot]" in slots_joined_as))
		// Слот по-прежнему учитывается при респавне, но больше не связан с телом удалённого персонажа.
		slots_joined_as["[slot]"] = null
	log_game("Сохранения: [player_save_ckey()] удалил слот [slot] «[deleted_name]».")
	if(char_queue)
		deltimer(char_queue)
	char_queue = null
	char_queue_deadline = 0
	slot_names_cache = null
	slot_custom_names_cache = null

	// Если удалили текущий слот - нужно переключиться на другой
	if(slot == default_slot)
		var/list/names = player_character_names()
		if(!islist(names))
			// Deletion was committed; the editor must still refresh after an index error.
			return TRUE
		var/new_slot = 0
		// Ищем ближайший непустой слот
		for(var/i in 1 to max_save_slots)
			if(i == slot)
				continue
			if(names["character[i]"])
				new_slot = i
				break
		if(new_slot)
			load_character(new_slot, bypass_cooldown = TRUE)
		else
			create_character(1)

	save_preferences(bypass_cooldown = TRUE, silent = TRUE)
	return TRUE

// Открываем нужный слот для записи через JSON или адаптер старого сейва.
/datum/preferences/proc/open_character_save(slot, list/patch_context, existing_only = FALSE)
	var/key = "character[slot]"
	if(patch_context)
		var/datum/player_save_document/root = open_player_document()
		if(!root)
			return null
		if(islist(root.directories))
			var/datum/player_save_json/account/storage = root.storage
			var/datum/player_save_character_transaction/transaction = storage.character_transaction(key)
			if(!transaction)
				player_save_error(storage.error)
				return null
			if(existing_only && !(key in transaction.root.directories))
				return null
			if(length(transaction.character.tree) && player_save_version_status(transaction.character.read("version")) == -2)
				player_save_error("Неподдерживаемая версия слота [slot]; запись заблокирована")
				return null
			patch_context["transaction"] = transaction
			return transaction.character
	var/savefile/S = open_player_save("/[key]")
	if(!S || (existing_only && !(key in S.dir)))
		return null
	S.cd = "/[key]"
	if(length(S.dir) && savefile_needs_update(S) == -2)
		player_save_error("Неподдерживаемая версия слота [slot]; запись заблокирована")
		return null
	return S

/datum/preferences/proc/write_character(bypass_cooldown = FALSE, silent = FALSE, export = FALSE, list/patch_context, update_active_preset = TRUE)
	if(!path && !export)
		return FALSE
	if(!export && !bypass_cooldown)
		if(world.time < savecharcooldown)
			if(istype(parent))
				queue_save_char(PREF_SAVE_COOLDOWN, silent)
			return FALSE
		COOLDOWN_START(src, savecharcooldown, PREF_SAVE_COOLDOWN)
	if(!export)
		if(char_queue)
			deltimer(char_queue)
		char_queue = null
		char_queue_deadline = 0
	var/savefile/S
	var/datum/player_save_document/document
	if(export)
		S = new
	else
		var/target = open_character_save(default_slot, patch_context)
		if(!target)
			return FALSE
		if(istype(target, /datum/player_save_document))
			document = target
		else
			S = target
		// Обновляем только активный пресет при реальном сохранении, без смены выбранного лодаута.
		if(update_active_preset && character_setup_preset_autosave && istext(active_character_preset) && islist(character_presets[active_character_preset]))
			character_presets[active_character_preset] = capture_character_preset()

	WRITE_PLAYER_SAVE(S, document, "version"			, SAVEFILE_VERSION_MAX)	//load_character will sanitize any bad data, so assume up-to-date.)

	//Character
	WRITE_PLAYER_SAVE(S, document, "real_name", real_name)
	WRITE_PLAYER_SAVE(S, document, "character_slot_name", character_slot_name)
	if(!export && !syndimatic_character_id)
		syndimatic_character_id = rustg_generate_uuid_v4()
	WRITE_PLAYER_SAVE(S, document, "syndimatic_character_id", syndimatic_character_id)
	WRITE_PLAYER_SAVE(S, document, "nameless", nameless)
	WRITE_PLAYER_SAVE(S, document, "custom_species", custom_species)
	WRITE_PLAYER_SAVE(S, document, "name_is_always_random", be_random_name)
	WRITE_PLAYER_SAVE(S, document, "body_is_always_random", be_random_body)
	WRITE_PLAYER_SAVE(S, document, "gender", gender)
	WRITE_PLAYER_SAVE(S, document, "body_model", features["body_model"])
	WRITE_PLAYER_SAVE(S, document, "feature_vox_torso", features["vox_body_model"]) // Bluemoon ADD
	WRITE_PLAYER_SAVE(S, document, "feature_vox_body_color", features["vox_body_color"]) // Bluemoon ADD
	WRITE_PLAYER_SAVE(S, document, "feature_vox_limb_color", features["vox_limb_color"]) // Bluemoon ADD
	WRITE_PLAYER_SAVE(S, document, "feature_vox_tail_color", features["vox_tail_color"]) // Bluemoon ADD
	WRITE_PLAYER_SAVE(S, document, "body_size", features["body_size"])
	WRITE_PLAYER_SAVE(S, document, "character_height", features["character_height"])
	WRITE_PLAYER_SAVE(S, document, "normalized_size", features["normalized_size"])
	WRITE_PLAYER_SAVE(S, document, "feature_fuzzy", features["fuzzy"])
	WRITE_PLAYER_SAVE(S, document, "age", age)
	WRITE_PLAYER_SAVE(S, document, "blood_type", blood_type)
	WRITE_PLAYER_SAVE(S, document, "hair_color", hair_color)
	WRITE_PLAYER_SAVE(S, document, "facial_hair_color", facial_hair_color)
	WRITE_PLAYER_SAVE(S, document, "eye_type", eye_type)
	WRITE_PLAYER_SAVE(S, document, "shriek_type", shriek_type) // BLUEMOON ADD
	WRITE_PLAYER_SAVE(S, document, "summon_nickname", summon_nickname) // BLUEMOON ADD
	WRITE_PLAYER_SAVE(S, document, "phobia_type", phobia_type) // BLUEMOON ADD
	WRITE_PLAYER_SAVE(S, document, "onelife_death_type", onelife_death_type) // BLUEMOON ADD
	WRITE_PLAYER_SAVE(S, document, "distant_start_enabled", distant_start_enabled)
	WRITE_PLAYER_SAVE(S, document, "feature_hardsuit_with_tail", features["hardsuit_with_tail"])
	WRITE_PLAYER_SAVE(S, document, "rig_hardlight_layers", rig_hardlight_layers)
	WRITE_PLAYER_SAVE(S, document, "left_eye_color", left_eye_color)
	WRITE_PLAYER_SAVE(S, document, "right_eye_color", right_eye_color)
	WRITE_PLAYER_SAVE(S, document, "blink_enabled", blink_enabled)
	WRITE_PLAYER_SAVE(S, document, "blink_style", blink_style)
	WRITE_PLAYER_SAVE(S, document, "blink_speed", blink_speed)
	WRITE_PLAYER_SAVE(S, document, "eyelid_color", eyelid_color)
	WRITE_PLAYER_SAVE(S, document, "use_custom_skin_tone", use_custom_skin_tone)
	WRITE_PLAYER_SAVE(S, document, "pda_ringtone", pda_ringtone)
	WRITE_PLAYER_SAVE(S, document, "pda_theme", pda_theme)
	WRITE_PLAYER_SAVE(S, document, "skin_tone", skin_tone)
	WRITE_PLAYER_SAVE(S, document, "hair_style_name", hair_style)
	WRITE_PLAYER_SAVE(S, document, "facial_style_name", facial_hair_style)
	WRITE_PLAYER_SAVE(S, document, "grad_style", grad_style)
	WRITE_PLAYER_SAVE(S, document, "grad_color", grad_color)
	WRITE_PLAYER_SAVE(S, document, "hair_paint", hair_paint)
	WRITE_PLAYER_SAVE(S, document, "facial_hair_paint", facial_hair_paint)
	WRITE_PLAYER_SAVE(S, document, "underwear", underwear)
	WRITE_PLAYER_SAVE(S, document, "undie_color", undie_color)
	WRITE_PLAYER_SAVE(S, document, "undershirt", undershirt)
	WRITE_PLAYER_SAVE(S, document, "shirt_color", shirt_color)
	WRITE_PLAYER_SAVE(S, document, "socks", socks)
	WRITE_PLAYER_SAVE(S, document, "socks_color", socks_color)
	WRITE_PLAYER_SAVE(S, document, "backbag", backbag)
	WRITE_PLAYER_SAVE(S, document, "jumpsuit_style", jumpsuit_style)
	WRITE_PLAYER_SAVE(S, document, "uplink_loc", uplink_spawn_loc)
	WRITE_PLAYER_SAVE(S, document, "species", pref_species.id)
	WRITE_PLAYER_SAVE(S, document, "custom_speech_verb", custom_speech_verb)
	WRITE_PLAYER_SAVE(S, document, "custom_speech_verb_ru", custom_speech_verb_ru)
	WRITE_PLAYER_SAVE(S, document, "custom_tongue", custom_tongue)
	WRITE_PLAYER_SAVE(S, document, "bark_id", bark_id)
	WRITE_PLAYER_SAVE(S, document, "bark_speed", bark_speed)
	WRITE_PLAYER_SAVE(S, document, "bark_pitch", bark_pitch)
	WRITE_PLAYER_SAVE(S, document, "bark_variance", bark_variance)

	// records
	WRITE_PLAYER_SAVE(S, document, "security_records"					, security_records)
	WRITE_PLAYER_SAVE(S, document, "medical_records"						, medical_records)

	WRITE_PLAYER_SAVE(S, document, "feature_custom_deathgasp"			, features["custom_deathgasp"]) // BLUEMOON ADD - пользовательский эмоут смерти
	WRITE_PLAYER_SAVE(S, document, "feature_custom_deathsound"			, features["custom_deathsound"]) // BLUEMOON ADD - пользовательский эмоут смерти
	WRITE_PLAYER_SAVE(S, document, "feature_mcolor"						, features["mcolor"])
	WRITE_PLAYER_SAVE(S, document, "feature_lizard_tail"					, features["tail_lizard"])
	WRITE_PLAYER_SAVE(S, document, "feature_lizard_snout"				, features["snout"])
	WRITE_PLAYER_SAVE(S, document, "feature_lizard_horns"				, features["horns"])
	WRITE_PLAYER_SAVE(S, document, "feature_human_ears"					, features["ears"])
	WRITE_PLAYER_SAVE(S, document, "feature_lizard_frills"				, features["frills"])
	WRITE_PLAYER_SAVE(S, document, "feature_lizard_spines"				, features["spines"])
	WRITE_PLAYER_SAVE(S, document, "feature_lizard_legs"					, features["legs"])
	WRITE_PLAYER_SAVE(S, document, "feature_deco_wings"					, features["deco_wings"])
	WRITE_PLAYER_SAVE(S, document, "feature_horns_color"					, features["horns_color"])
	WRITE_PLAYER_SAVE(S, document, "feature_wings_color"					, features["wings_color"])
	WRITE_PLAYER_SAVE(S, document, "feature_insect_fluff_color", features["insect_fluff_color"])
	WRITE_PLAYER_SAVE(S, document, "feature_insect_markings_color", features["insect_markings_color"])
	WRITE_PLAYER_SAVE(S, document, "feature_insect_wings"				, features["insect_wings"])
	WRITE_PLAYER_SAVE(S, document, "feature_insect_fluff"				, features["insect_fluff"])
	WRITE_PLAYER_SAVE(S, document, "feature_insect_markings"				, features["insect_markings"])
	WRITE_PLAYER_SAVE(S, document, "feature_wings", features["wings"])
	WRITE_PLAYER_SAVE(S, document, "feature_appearance_paint", features["appearance_paint"])
	WRITE_PLAYER_SAVE(S, document, "feature_arachnid_legs"				, features["arachnid_legs"])
	WRITE_PLAYER_SAVE(S, document, "feature_arachnid_spinneret"			, features["arachnid_spinneret"])
	WRITE_PLAYER_SAVE(S, document, "feature_arachnid_mandibles"			, features["arachnid_mandibles"])
	WRITE_PLAYER_SAVE(S, document, "feature_meat"						, features["meat_type"])

	WRITE_PLAYER_SAVE(S, document, "feature_has_cock", features["has_cock"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_shape", features["cock_shape"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_color", features["cock_color"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_length", features["cock_length"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_diameter_ratio", features["cock_diameter_ratio"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_dynamic_size", features["cock_dynamic_size"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_sprite_size", features["cock_sprite_size"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_flaccid_sprite_size", features["cock_flaccid_sprite_size"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_erect_sprite_size", features["cock_erect_sprite_size"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_flaccid_length", features["cock_flaccid_length"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_flaccid_width", features["cock_flaccid_width"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_erect_length", features["cock_erect_length"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_erect_width", features["cock_erect_width"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_taur", features["cock_taur"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_visibility", features["cock_visibility"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_accessible", features["cock_accessible"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_stuffing", features["cock_stuffing"])
	WRITE_PLAYER_SAVE(S, document, "feature_cock_accessible", features["cock_accessible"])

	WRITE_PLAYER_SAVE(S, document, "feature_has_balls", features["has_balls"])
	WRITE_PLAYER_SAVE(S, document, "feature_balls_color", features["balls_color"])
	WRITE_PLAYER_SAVE(S, document, "feature_balls_shape", features["balls_shape"])
	WRITE_PLAYER_SAVE(S, document, "feature_balls_size", features["balls_size"])
	WRITE_PLAYER_SAVE(S, document, "feature_balls_visibility", features["balls_visibility"])
	WRITE_PLAYER_SAVE(S, document, "feature_balls_accessible", features["balls_accessible"])
	WRITE_PLAYER_SAVE(S, document, "feature_balls_stuffing", features["balls_stuffing"])
	WRITE_PLAYER_SAVE(S, document, "feature_balls_fluid", features["balls_fluid"])
	WRITE_PLAYER_SAVE(S, document, "feature_balls_cum_rate", features["balls_cum_rate"])
	WRITE_PLAYER_SAVE(S, document, "feature_balls_cum_max", features["balls_cum_max"])
	WRITE_PLAYER_SAVE(S, document, "feature_balls_accessible", features["balls_accessible"])

	WRITE_PLAYER_SAVE(S, document, "feature_has_breasts", features["has_breasts"])
	WRITE_PLAYER_SAVE(S, document, "feature_breasts_size", features["breasts_size"])
	WRITE_PLAYER_SAVE(S, document, "feature_breasts_shape", features["breasts_shape"])
	WRITE_PLAYER_SAVE(S, document, "feature_breasts_color", features["breasts_color"])
	WRITE_PLAYER_SAVE(S, document, "feature_breasts_sprite_variant", features["breasts_sprite_variant"])
	WRITE_PLAYER_SAVE(S, document, "feature_breasts_nipples", features["breasts_nipples"])
	WRITE_PLAYER_SAVE(S, document, "feature_breasts_nipples_color", features["breasts_nipples_color"])
	WRITE_PLAYER_SAVE(S, document, "feature_breasts_fluid", features["breasts_fluid"])
	WRITE_PLAYER_SAVE(S, document, "feature_breasts_producing", features["breasts_producing"])
	WRITE_PLAYER_SAVE(S, document, "feature_breasts_visibility", features["breasts_visibility"])
	WRITE_PLAYER_SAVE(S, document, "feature_breasts_accessible", features["breasts_accessible"])
	WRITE_PLAYER_SAVE(S, document, "feature_breasts_stuffing", features["breasts_stuffing"])
	WRITE_PLAYER_SAVE(S, document, "feature_breasts_accessible", features["breasts_accessible"])

	WRITE_PLAYER_SAVE(S, document, "feature_has_vag", features["has_vag"])
	WRITE_PLAYER_SAVE(S, document, "feature_vag_shape", features["vag_shape"])
	WRITE_PLAYER_SAVE(S, document, "feature_vag_color", features["vag_color"])
	WRITE_PLAYER_SAVE(S, document, "feature_vag_visibility", features["vag_visibility"])
	WRITE_PLAYER_SAVE(S, document, "feature_vag_accessible", features["vag_accessible"])
	WRITE_PLAYER_SAVE(S, document, "feature_vag_stuffing", features["vag_stuffing"])
	WRITE_PLAYER_SAVE(S, document, "feature_vag_accessible", features["vag_accessible"])

	WRITE_PLAYER_SAVE(S, document, "feature_has_womb", features["has_womb"])
	WRITE_PLAYER_SAVE(S, document, "feature_womb_fluid", features["womb_fluid"])

	WRITE_PLAYER_SAVE(S, document, "feature_has_butt", features["has_butt"])
	WRITE_PLAYER_SAVE(S, document, "feature_butt_color", features["butt_color"])
	WRITE_PLAYER_SAVE(S, document, "feature_butt_size", features["butt_size"])
	WRITE_PLAYER_SAVE(S, document, "feature_butt_visibility", features["butt_visibility"])
	WRITE_PLAYER_SAVE(S, document, "feature_butt_accessible", features["butt_accessible"])
	WRITE_PLAYER_SAVE(S, document, "feature_butt_stuffing", features["butt_stuffing"])
	WRITE_PLAYER_SAVE(S, document, "feature_butt_accessible", features["butt_accessible"])

	WRITE_PLAYER_SAVE(S, document, "feature_has_belly", features["has_belly"])
	WRITE_PLAYER_SAVE(S, document, "feature_belly_color", features["belly_color"])
	WRITE_PLAYER_SAVE(S, document, "feature_belly_size", features["belly_size"])
	WRITE_PLAYER_SAVE(S, document, "feature_belly_visibility", features["belly_visibility"])
	WRITE_PLAYER_SAVE(S, document, "feature_belly_stuffing", features["belly_stuffing"])
	WRITE_PLAYER_SAVE(S, document, "feature_belly_accessible", features["belly_accessible"])

	WRITE_PLAYER_SAVE(S, document, "feature_has_anus", features["has_anus"])
	WRITE_PLAYER_SAVE(S, document, "feature_anus_color", features["anus_color"])
	WRITE_PLAYER_SAVE(S, document, "feature_anus_visibility", features["anus_visibility"])
	WRITE_PLAYER_SAVE(S, document, "feature_anus_accessible", features["anus_accessible"])
	WRITE_PLAYER_SAVE(S, document, "feature_anus_shape", features["anus_shape"])
	WRITE_PLAYER_SAVE(S, document, "feature_anus_stuffing", features["anus_stuffing"])

	WRITE_PLAYER_SAVE(S, document, "feature_inert_eggs", features["inert_eggs"])


	WRITE_PLAYER_SAVE(S, document, "features_cock_max_length", features["cock_max_length"])
	WRITE_PLAYER_SAVE(S, document, "features_balls_max_size", features["balls_max_size"])
	WRITE_PLAYER_SAVE(S, document, "features_breasts_max_size", features["breasts_max_size"])
	WRITE_PLAYER_SAVE(S, document, "features_belly_max_size", features["belly_max_size"])
	WRITE_PLAYER_SAVE(S, document, "features_butt_max_size", features["butt_max_size"])

	WRITE_PLAYER_SAVE(S, document, "features_cock_min_length", features["cock_min_length"])
	WRITE_PLAYER_SAVE(S, document, "features_balls_min_size", features["balls_min_size"])
	WRITE_PLAYER_SAVE(S, document, "features_breasts_min_size", features["breasts_min_size"])
	WRITE_PLAYER_SAVE(S, document, "features_belly_min_size", features["belly_min_size"])
	WRITE_PLAYER_SAVE(S, document, "features_butt_min_size", features["butt_min_size"])

	WRITE_PLAYER_SAVE(S, document, "feature_neckfire", features["neckfire"])
	WRITE_PLAYER_SAVE(S, document, "feature_neckfire_color", features["neckfire_color"])
	WRITE_PLAYER_SAVE(S, document, "feature_puddle_slime_fea", features["puddle_slime_fea"])
	WRITE_PLAYER_SAVE(S, document, "feature_slime_independent_hair", !!features["slime_independent_hair"])
	WRITE_PLAYER_SAVE(S, document, "feature_slime_transparency", sanitize_slime_transparency(features["slime_transparency"]))

	WRITE_PLAYER_SAVE(S, document, "alt_titles_preferences", alt_titles_preferences)

	WRITE_PLAYER_SAVE(S, document, "feature_ooc_notes", features["ooc_notes"])
	WRITE_PLAYER_SAVE(S, document, "feature_auto_borg_headshot", features["auto_borg_headshot"])
	WRITE_PLAYER_SAVE(S, document, "feature_ass_photo", features["ass_photo"])

	WRITE_PLAYER_SAVE(S, document, "feature_color_scheme", features["color_scheme"])

	WRITE_PLAYER_SAVE(S, document, "feature_anus_accessible", features["anus_accessible"])

	//save every advanced coloring mode thing in one go
	for(var/feature in features)
		var/feature_value = features[feature]
		if(feature_value)
			var/ref_list = GLOB.mutant_reference_list[feature]
			if(ref_list)
				var/datum/sprite_accessory/accessory = ref_list[feature_value]
				if(accessory)
					var/mutant_string = accessory.mutant_part_string
					if(!mutant_string)
						if(istype(accessory, /datum/sprite_accessory/mam_body_markings))
							mutant_string = "mam_body_markings"
					var/primary_string = "[mutant_string]_primary"
					var/secondary_string = "[mutant_string]_secondary"
					var/tertiary_string = "[mutant_string]_tertiary"
					if(accessory.color_src == MATRIXED && !accessory.matrixed_sections && feature_value != "None")
						message_admins("Sprite Accessory Failure (saving data): Accessory [accessory.type] is a matrixed item without any matrixed sections set!")
						continue
					if(features[primary_string])
						WRITE_PLAYER_SAVE(S, document, "feature_[primary_string]", features[primary_string])
					if(features[secondary_string])
						WRITE_PLAYER_SAVE(S, document, "feature_[secondary_string]", features[secondary_string])
					if(features[tertiary_string])
						WRITE_PLAYER_SAVE(S, document, "feature_[tertiary_string]", features[tertiary_string])

	//Custom names
	for(var/custom_name_id in GLOB.preferences_custom_names)
		var/savefile_slot_name = custom_name_id + "_name" //TODO remove this
		WRITE_PLAYER_SAVE(S, document, savefile_slot_name,custom_names[custom_name_id])

	WRITE_PLAYER_SAVE(S, document, "preferred_ai_core_display"		,  preferred_ai_core_display)
	WRITE_PLAYER_SAVE(S, document, "prefered_security_department"	, prefered_security_department)

	//Jobs
	WRITE_PLAYER_SAVE(S, document, "joblessrole"		, joblessrole)
	//Write prefs
	WRITE_PLAYER_SAVE(S, document, "job_preferences" , job_preferences)
	WRITE_PLAYER_SAVE(S, document, "hide_ckey"		, hide_ckey)

	// Избранные эмоции
	WRITE_PLAYER_SAVE(S, document, "custom_emote_panel"	, custom_emote_panel)
	WRITE_PLAYER_SAVE(S, document, "custom_emote_groups"	, custom_emote_groups)
	WRITE_PLAYER_SAVE(S, document, "custom_emote_chat_order"	, custom_emote_chat_order)
	WRITE_PLAYER_SAVE(S, document, "custom_emote_chat_panel", custom_emote_chat_panel)
	WRITE_PLAYER_SAVE(S, document, "custom_emote_sync", custom_emote_sync)

	//Quirks
	WRITE_PLAYER_SAVE(S, document, "all_quirks"			, all_quirks)
	WRITE_PLAYER_SAVE(S, document, "innate_features", innate_features)
	WRITE_PLAYER_SAVE(S, document, "species_features", sanitize_species_features(features["species_features"]))
	//SKYRAT ADDITION - additional language
	WRITE_PLAYER_SAVE(S, document, "language"			, language)
	//

	WRITE_PLAYER_SAVE(S, document, "vore_flags"				, vore_flags)
	WRITE_PLAYER_SAVE(S, document, "vore_taste"				, vore_taste)
	WRITE_PLAYER_SAVE(S, document, "vore_smell"				, vore_smell)
	WRITE_PLAYER_SAVE(S, document, "belly_prefs"			, belly_prefs)
	WRITE_PLAYER_SAVE(S, document, "eating_privacy_global"	, eating_privacy_global)

	WRITE_PLAYER_SAVE(S, document, "persistent_scars"			, persistent_scars)
	WRITE_PLAYER_SAVE(S, document, "scars1"						, scars_list["1"])
	WRITE_PLAYER_SAVE(S, document, "scars2"						, scars_list["2"])
	WRITE_PLAYER_SAVE(S, document, "scars3"						, scars_list["3"])
	WRITE_PLAYER_SAVE(S, document, "scars4"						, scars_list["4"])
	WRITE_PLAYER_SAVE(S, document, "scars5"						, scars_list["5"])
	WRITE_PLAYER_SAVE(S, document, "nif_persistent_data", nif_persistent_data)
	if(islist(modified_limbs))
		WRITE_PLAYER_SAVE(S, document, "modified_limbs", safe_json_encode(modified_limbs))
	if(islist(organ_mods))
		WRITE_PLAYER_SAVE(S, document, "organ_mods", safe_json_encode(organ_mods))
	if(islist(implant_mods))
		WRITE_PLAYER_SAVE(S, document, "implant_mods", safe_json_encode(implant_mods))
	WRITE_PLAYER_SAVE(S, document, "chosen_limb_id", chosen_limb_id)
	//SPLURT EDIT BEGIN
	WRITE_PLAYER_SAVE(S, document, "virile", virility)
	WRITE_PLAYER_SAVE(S, document, "fertile", fertility)
	WRITE_PLAYER_SAVE(S, document, "egg_shell", egg_shell)
	WRITE_PLAYER_SAVE(S, document, "pregnancy_inflation", pregnancy_inflation)
	WRITE_PLAYER_SAVE(S, document, "pregnancy_breast_growth", pregnancy_breast_growth)

	//Headshots
	var/list/headshots_temp = features["headshot_links"]
	for(var/i = 1, i <= LAZYLEN(headshots_temp), i++)
		var/postfix = i == 1 ? null : i-1
		WRITE_PLAYER_SAVE(S, document, "headshot[postfix]", headshots_temp[i])

	headshots_temp = features["headshot_naked_links"]
	for(var/i = 1, i <= LAZYLEN(headshots_temp), i++)
		var/postfix = i == 1 ? null : i-1
		WRITE_PLAYER_SAVE(S, document, "headshot_naked[postfix]", headshots_temp[i])

	//gear loadout
	if(islist(loadout_data))
		WRITE_PLAYER_SAVE(S, document, "loadout", safe_json_encode(loadout_data))
	else
		WRITE_PLAYER_SAVE(S, document, "loadout", safe_json_encode(list()))
	WRITE_PLAYER_SAVE(S, document, "loadout_slot", loadout_slot)
	WRITE_PLAYER_SAVE(S, document, "preset_loadout_initialized", islist(loadout_data?["SAVE_[LOADOUT_PRESET_SLOT]"]))
	WRITE_PLAYER_SAVE(S, document, "character_presets", character_presets)
	WRITE_PLAYER_SAVE(S, document, "active_character_preset", active_character_preset)
	WRITE_PLAYER_SAVE(S, document, "loadout_enabled", loadout_enabled) // BLUEMOON ADD

	if(length(tcg_cards))
		WRITE_PLAYER_SAVE(S, document, "tcg_cards", safe_json_encode(tcg_cards))
	else
		WRITE_PLAYER_SAVE(S, document, "tcg_cards", safe_json_encode(list()))

	if(length(tcg_decks))
		WRITE_PLAYER_SAVE(S, document, "tcg_decks", safe_json_encode(tcg_decks))
	else
		WRITE_PLAYER_SAVE(S, document, "tcg_decks", safe_json_encode(list()))

	WRITE_PLAYER_SAVE(S, document, "split_eye_colors", split_eye_colors)
	WRITE_PLAYER_SAVE(S, document, "bgstate", bgstate)

	cit_character_pref_save(S, document)

	sand_character_pref_save(S, document)

	splurt_character_pref_save(S, document)

	bluemoon_character_pref_save(S, document)

	save_tattoo_prefs(S, document) // BLUEMOON ADD - сохранение татуировок

	if(parent)
		if(ishuman(parent?.mob))
			var/mob/living/carbon/human/H = parent.mob
			H.set_antag_target_indicator() // Update consent HUD


	return document || S

/// Наносит на тело постоянные шрамы текущего набора и выкидывает из набора не загрузившиеся.
/// Персонаж пишется на диск, только если набор от этого изменился.
/datum/preferences/proc/apply_persistent_scars(mob/living/carbon/human/target)
	var/scar_key = "[scars_index]"
	var/scar_string = scars_list[scar_key]
	if(!persistent_scars || !scar_string)
		return FALSE
	var/valid_scars = ""
	for(var/scar_line in splittext(scar_string, ";"))
		if(target.load_scar(scar_line))
			valid_scars += "[scar_line];"
	if(valid_scars == scar_string)
		return FALSE
	scars_list[scar_key] = valid_scars
	save_character()
	return TRUE

// Пишем только данные смены, чтобы не сохранять за игрока остальные правки анкеты.
/datum/preferences/proc/save_roundend_character(slot, scar_index, mob/living/carbon/human/ending_human, survived)
	var/nif_data
	if(survived)
		var/obj/item/organ/cyberimp/brain/nif/implant = ending_human.getorganslot(ORGAN_SLOT_BRAIN_NIF)
		if(istype(implant) && implant.nif_persistence)
			nif_data = safe_json_encode(implant.get_persistent_data())
	var/is_selected_slot = slot == "[default_slot]"
	var/save_scars = ending_human && ending_human == parent?.mob && (!is_selected_slot || persistent_scars)
	if(!save_scars && is_selected_slot && nif_data == nif_persistent_data)
		return

	var/list/patch_context = list()
	var/target = open_character_save(slot, patch_context, existing_only = TRUE)
	if(!target)
		return
	var/datum/player_save_document/document = istype(target, /datum/player_save_document) ? target : null
	var/savefile/S = document ? null : target

	if(save_scars && !is_selected_slot)
		var/saved_option
		READ_PLAYER_SAVE(S, document, "persistent_scars", saved_option)
		save_scars = sanitize_integer(saved_option)
	var/scar_data
	var/scar_key = "scars[scar_index]"
	var/previous_nif_data
	READ_PLAYER_SAVE(S, document, "nif_persistent_data", previous_nif_data)
	var/changed = previous_nif_data != nif_data
	if(changed)
		WRITE_PLAYER_SAVE(S, document, "nif_persistent_data", nif_data)
	if(save_scars)
		scar_data = ""
		if(survived && ending_human.all_scars)
			// Закрываем раны, чтобы учесть их шрамы.
			for(var/datum/wound/wound as anything in ending_human.all_wounds)
				wound.remove_wound()
			scar_data = ending_human.format_scars() || ""
		var/previous_scars
		READ_PLAYER_SAVE(S, document, scar_key, previous_scars)
		if(previous_scars != scar_data)
			WRITE_PLAYER_SAVE(S, document, scar_key, scar_data)
			changed = TRUE
	if(changed)
		var/datum/player_save_character_transaction/transaction = patch_context["transaction"]
		if(!commit_character_save(S, slot, transaction))
			return
	if(is_selected_slot)
		nif_persistent_data = nif_data
		if(save_scars && scars_list["[scar_index]"] != scar_data)
			var/datum/character_setup/setup = character_setup_ui
			var/setup_was_saved = setup && setup.saved_character_state == setup.character_state()
			scars_list["[scar_index]"] = scar_data
			if(setup_was_saved)
				setup.record_saved_state()

/datum/preferences/proc/queue_save_char(save_in, silent)
	if(parent && !silent)
		to_chat(parent, span_notice("Saving character in [save_in * 0.1] second\s."))
	if(char_queue)
		// См. queue_save_pref: перенос отложенной записи ограничен крайним сроком.
		if(world.time >= char_queue_deadline)
			return
		deltimer(char_queue)
	else
		char_queue_deadline = world.time + PREF_SAVE_MAX_DEFER
	char_queue = addtimer(CALLBACK(src, PROC_REF(save_character), TRUE, silent), save_in, TIMER_STOPPABLE)

#undef SAVEFILE_VERSION_MAX
#undef SAVEFILE_VERSION_MIN

#ifdef TESTING
//DEBUG
//Some crude tools for testing savefiles
//path is the savefile path
/client/verb/savefile_export(path as text)
	var/savefile/S = new /savefile(path)
	S.ExportText("/",file("[path].txt"))
//path is the savefile path
/client/verb/savefile_import(path as text)
	var/savefile/S = new /savefile(path)
	S.ImportText("/",file("[path].txt"))

#endif
