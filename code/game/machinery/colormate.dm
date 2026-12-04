#define COLORMATE_TINT 1
#define COLORMATE_HSV 2
#define COLORMATE_MATRIX 3

/// color_presets_* are nested: list(item_type = list(preset_name = value)). The
/// inner keys are user-entered preset names, so clean control characters out of
/// them on load - otherwise a control-character name makes a preset permanently
/// unselectable and undeletable through the UI. Mirrors sanitize_custom_emote_panel.
/proc/sanitize_color_preset_keys(list/presets)
	if(!islist(presets))
		return list()
	for(var/item_type in presets)
		presets[item_type] = sanitize_assoc_keys(presets[item_type])
	return presets

/obj/machinery/gear_painter
	name = "\improper Color Mate"
	desc = "A machine to give your apparel a fresh new color!"
	icon = 'icons/obj/vending.dmi'
	icon_state = "colormate"
	// light_mask = "colormate-light-mask"
	density = TRUE
	anchored = TRUE
	circuit = /obj/item/circuitboard/machine/colormate
	var/atom/movable/inserted
	var/activecolor = "#FFFFFF"
	var/list/color_matrix_last = list(
		1, 0, 0,
		0, 1, 0,
		0, 0, 1,
		0, 0, 0
	)
	var/active_mode = COLORMATE_HSV

	var/build_hue = 0
	var/build_sat = 1
	var/build_val = 1
	/// Allow holder'd mobs
	var/allow_mobs = TRUE
	/// Minimum lightness for normal mode
	var/const/minimum_normal_lightness = 50
	/// Minimum lightness for matrix mode, tested using 4 test colors of full red, green, blue, white.
	var/const/minimum_matrix_lightness = 75
	/// Minimum matrix tests that must pass for something to be considered a valid color (see above)
	var/const/minimum_matrix_tests = 2
	var/list/allowed_types = list(
			/obj/item/clothing,
			/obj/item/storage/backpack,
			/obj/item/storage/belt,
			/obj/item/storage/wallet,
			)
	/// Temporary messages
	var/temp_message = ""
	/// Кэш кадров для tgui и подписи входов, по которым они собраны. Окно Color Mate
	/// автообновляется, и раньше каждый ui_data снимал два getFlatIcon с предмета и
	/// дважды гонял icon2base64 (запись в savefile) - по 100-200 мс на каждый тик
	/// открытого окна. Кадр предмета зависит только от предмета и его цвета; кадр
	/// превью - ещё и от режима с его параметрами.
	var/sprite_cache_base64
	var/sprite_cache_signature
	var/preview_cache_base64
	var/preview_cache_signature

/obj/machinery/gear_painter/update_icon_state()
	if(panel_open)
		icon_state = "colormate_open"
	else if(!is_operational())
		icon_state = "colormate_off"
	else if(inserted)
		icon_state = "colormate_active"
	else
		icon_state = "colormate"

/obj/machinery/gear_painter/Destroy()
	if(inserted) //please i beg you do not drop nulls
		inserted.forceMove(drop_location())
	return ..()

/obj/machinery/gear_painter/attackby(obj/item/I, mob/living/user)
	if(inserted)
		to_chat(user, "<span class='warning'>The machine is already loaded.</span>")
		return
	if(default_deconstruction_screwdriver(user, "colormate_open", "colormate", I))
		return
	if(default_deconstruction_crowbar(I))
		return
	if(default_unfasten_wrench(user, I, 40))
		return
	if(user.a_intent == INTENT_HARM)
		return ..()
	if(allow_mobs && istype(I, /obj/item/clothing/head/mob_holder))
		var/obj/item/clothing/head/mob_holder/H = I
		var/mob/victim = H.held_mob
		if(!user.transferItemToLoc(I, src))
			to_chat(user, "<span class='warning'>[I] is stuck to your hand!</span>")
			return
		if(!QDELETED(H))
			H.release()

		insert_mob(victim, user)
		SStgui.update_uis(src)

	if(is_type_in_list(I, allowed_types) && is_operational())
		if(!user.transferItemToLoc(I, src))
			to_chat(user, "<span class='warning'>[I] is stuck to your hand!</span>")
			return
		if(QDELETED(I))
			return
		user.visible_message("<span class='notice'>[user] inserts [I] into [src]'s receptable.</span>")

		inserted = I
		update_icon()
		SStgui.update_uis(src)

	else
		return ..()

/obj/machinery/gear_painter/proc/insert_mob(mob/victim, mob/user)
	if(inserted)
		return
	if(user)
		visible_message("<span class='warning'>[user] stuffs [victim] into [src]!</span>")
	inserted = victim
	inserted.forceMove(src)

/obj/machinery/gear_painter/AllowDrop()
	return FALSE

/obj/machinery/gear_painter/handle_atom_del(atom/movable/AM)
	if(AM == inserted)
		inserted = null
	return ..()

/obj/machinery/gear_painter/AltClick(mob/user)
	. = ..()
	drop_item()

/obj/machinery/gear_painter/proc/drop_item()
	if(!usr.CanReach(src))
		return
	if(!inserted)
		return
	to_chat(usr, "<span class='notice'>You remove [inserted] from [src]</span>")
	var/mob/living/user = usr

	// мобы теперь падают в руку, а не на пол
	if(ismob(inserted))
		var/mob/victim = inserted
		inserted = null
		update_icon()
		SStgui.update_uis(src)
		if(istype(user))
			var/obj/item/clothing/head/mob_holder/H = new(drop_location(), victim, user)
			user.put_in_hands(H)
		else
			victim.forceMove(drop_location())
		return

	inserted.forceMove(drop_location())
	if(isobj(inserted) && istype(user))
		user.put_in_hands(inserted)
	inserted = null
	update_icon()
	SStgui.update_uis(src)

/obj/machinery/gear_painter/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Colormate", src.name)
		ui.set_autoupdate(FALSE) //This might be a bit intensive, better to not update it every few ticks
		ui.open()

/obj/machinery/gear_painter/ui_data(mob/user)
	. = list()
	.["activemode"] = active_mode
	.["matrixcolors"] = list(
			"rr" = color_matrix_last[1],
			"rg" = color_matrix_last[2],
			"rb" = color_matrix_last[3],
			"gr" = color_matrix_last[4],
			"gg" = color_matrix_last[5],
			"gb" = color_matrix_last[6],
			"br" = color_matrix_last[7],
			"bg" = color_matrix_last[8],
			"bb" = color_matrix_last[9],
			"cr" = color_matrix_last[10],
			"cg" = color_matrix_last[11],
			"cb" = color_matrix_last[12]
			)
	.["buildhue"] = build_hue
	.["buildsat"] = build_sat
	.["buildval"] = build_val
	.["temp_message"] = temp_message

	.["item"] = null
	.["presets_tint"] = null
	.["presets_hsv"] = null
	.["presets_matrix"] = null

	if(!inserted)
		return

	.["item"] = list(
		"name" = inserted.name,
		"sprite" = get_sprite_base64(),
		"preview" = get_preview_base64(),
	)

	var/datum/preferences/prefs = user?.client?.prefs
	if(!prefs)
		return

	var/t = inserted.type
	.["presets_tint"]   = assoc_to_keys(prefs.color_presets_tint[t]   || null)
	.["presets_hsv"]    = assoc_to_keys(prefs.color_presets_hsv[t]    || null)
	.["presets_matrix"] = assoc_to_keys(prefs.color_presets_matrix[t] || null)

/obj/machinery/gear_painter/ui_act(action, params)
	. = ..()
	if(.)
		return
	var/mob/user = usr
	if(action == "insert")
		user.ClickOn(src) // Чутка лениво, но... Кто хочет, может прописать отдельный прок
		return TRUE
	if(!inserted)
		return
	switch(action)
		if("switch_modes")
			active_mode = text2num(params["mode"])
			return TRUE
		if("choose_color")
			var/chosen_color = tgui_input_color(usr, "Choose a color: ", "Colormate color picking", activecolor)
			if(chosen_color)
				activecolor = chosen_color
			return TRUE
		if("paint")
			do_paint(usr)
			return TRUE
		if("drop")
			temp_message = ""
			drop_item()
			return TRUE
		if("clear")
			inserted.remove_atom_colour(FIXED_COLOUR_PRIORITY)
			playsound(src, 'sound/effects/spray3.ogg', 50, 1)
			return TRUE
		if("set_matrix_color")
			color_matrix_last[params["color"]] = params["value"]
			return TRUE
		if("set_hue")
			build_hue = clamp(text2num(params["buildhue"]), 0, 360)
			return TRUE
		if("set_sat")
			build_sat = clamp(text2num(params["buildsat"]), -10, 10)
			return TRUE
		if("set_val")
			build_val = clamp(text2num(params["buildval"]), -10, 10)
			return TRUE
		if("preset_select", "preset_save", "preset_delete")
			if(!inserted || !user?.client?.prefs)
				return

			var/datum/preferences/prefs = user.client.prefs
			var/preset_name = strip_control_chars(params["name"])

			// Сопоставляем режим (имя поля в prefs, лист пресетов для inserted.type)
			var/presets_field
			var/list/presets

			switch(active_mode)
				if(COLORMATE_TINT)
					presets_field = "color_presets_tint"
					presets = prefs.color_presets_tint[inserted.type]
				if(COLORMATE_HSV)
					presets_field = "color_presets_hsv"
					presets = prefs.color_presets_hsv[inserted.type]
				if(COLORMATE_MATRIX)
					presets_field = "color_presets_matrix"
					presets = prefs.color_presets_matrix[inserted.type]
				else
					return

			switch(action)
				if("preset_select")
					if(!presets || !preset_name)
						return

					var/list/value = presets[preset_name]
					switch(active_mode)
						if(COLORMATE_TINT)
							if(!istext(value)) // тут value не лист
								return
							activecolor = value
						if(COLORMATE_HSV)
							build_hue = value["hue"]
							build_sat = value["sat"]
							build_val = value["val"]
						if(COLORMATE_MATRIX)
							color_matrix_last = value.Copy()

				if("preset_save")
					// гарантируем существование контейнера пресетов
					if(!presets)
						prefs.vars[presets_field][inserted.type] = list()
						presets = prefs.vars[presets_field][inserted.type]

					// если имя пустое ИЛИ имя занято и выбрал "создать новый" = спрашиваем новое
					if(!preset_name || (presets[preset_name] && tgui_alert(user, "Пресет уже существует, желаете изменить?", "Сохранение пресета", list("Создать новый", "Изменить")) == "Создать новый"))
						var/const/max_length_name = 40
						preset_name = tgui_input_text(user, "Впишите название ([max_length_name] символов)", "Сохранение пресета", max_length = max_length_name, multiline = FALSE, encode = TRUE)
					if(!preset_name)
						return

					switch(active_mode)
						if(COLORMATE_TINT)
							presets[preset_name] = activecolor
						if(COLORMATE_HSV)
							presets[preset_name] = list("hue" = build_hue, "sat" = build_sat, "val" = build_val)
						if(COLORMATE_MATRIX)
							presets[preset_name] = color_matrix_last.Copy()

					prefs.save_preferences()
				if("preset_delete")
					if(!presets || !preset_name)
						return
					presets -= preset_name
					prefs.save_preferences()

			return TRUE

/obj/machinery/gear_painter/proc/do_paint(mob/user)
	var/color_to_use
	switch(active_mode)
		if(COLORMATE_TINT)
			color_to_use = activecolor
		if(COLORMATE_MATRIX)
			color_to_use = rgb_construct_color_matrix(
							text2num(color_matrix_last[1]),
							text2num(color_matrix_last[2]),
							text2num(color_matrix_last[3]),
							text2num(color_matrix_last[4]),
							text2num(color_matrix_last[5]),
							text2num(color_matrix_last[6]),
							text2num(color_matrix_last[7]),
							text2num(color_matrix_last[8]),
							text2num(color_matrix_last[9]),
							text2num(color_matrix_last[10]),
							text2num(color_matrix_last[11]),
							text2num(color_matrix_last[12])
							)
		if(COLORMATE_HSV)
			color_to_use = color_matrix_hsv(build_hue, build_sat, build_val)
			color_matrix_last = color_to_use
	if(!color_to_use || !check_valid_color(color_to_use, user))
		to_chat(user, "<span class='notice'>Invalid color.</span>")
		return FALSE
	inserted.add_atom_colour(color_to_use, FIXED_COLOUR_PRIORITY)
	playsound(src, 'sound/effects/spray3.ogg', 50, 1)
	return TRUE


/// Подпись предмета для кэша кадров: сам предмет и его текущий цвет (строка или матрица).
/obj/machinery/gear_painter/proc/get_item_signature()
	var/color_text = islist(inserted.color) ? jointext(inserted.color, ",") : "[inserted.color]"
	return "[REF(inserted)]|[color_text]"

/// Подпись превью: предмет плюс параметры АКТИВНОГО режима. color_matrix_last в
/// HSV-режиме выводится из hue/sat/val прямо внутри build_preview, поэтому в подпись
/// идут исходные ползунки, а не производная матрица - иначе первый кадр после смены
/// ползунка собирался бы дважды.
/obj/machinery/gear_painter/proc/get_preview_signature()
	var/mode_text
	switch(active_mode)
		if(COLORMATE_TINT)
			mode_text = activecolor
		if(COLORMATE_HSV)
			mode_text = "[build_hue],[build_sat],[build_val]"
		if(COLORMATE_MATRIX)
			mode_text = jointext(color_matrix_last, ",")
	return "[get_item_signature()]|[active_mode]|[mode_text]"

/obj/machinery/gear_painter/proc/get_sprite_base64()
	var/signature = get_item_signature()
	if(!isnull(sprite_cache_signature) && sprite_cache_signature == signature)
		return sprite_cache_base64
	sprite_cache_base64 = icon2base64(getFlatIcon(inserted, defdir = SOUTH, no_anim = TRUE))
	sprite_cache_signature = signature
	return sprite_cache_base64

/obj/machinery/gear_painter/proc/get_preview_base64()
	var/signature = get_preview_signature()
	if(!isnull(preview_cache_signature) && preview_cache_signature == signature)
		return preview_cache_base64
	preview_cache_base64 = icon2base64(build_preview())
	preview_cache_signature = signature
	return preview_cache_base64

/// Produces the preview image of the item, used in the UI, the way the color is not stacking is a sin.
/obj/machinery/gear_painter/proc/build_preview()
	if(inserted) //sanity
		var/list/cm
		switch(active_mode)
			if(COLORMATE_MATRIX)
				cm = rgb_construct_color_matrix(
							text2num(color_matrix_last[1]),
							text2num(color_matrix_last[2]),
							text2num(color_matrix_last[3]),
							text2num(color_matrix_last[4]),
							text2num(color_matrix_last[5]),
							text2num(color_matrix_last[6]),
							text2num(color_matrix_last[7]),
							text2num(color_matrix_last[8]),
							text2num(color_matrix_last[9]),
							text2num(color_matrix_last[10]),
							text2num(color_matrix_last[11]),
							text2num(color_matrix_last[12])
							)
				if(!check_valid_color(cm, usr))
					return getFlatIcon(inserted, defdir=SOUTH, no_anim=TRUE)

			if(COLORMATE_TINT)
				if(!check_valid_color(activecolor, usr))
					return getFlatIcon(inserted, defdir=SOUTH, no_anim=TRUE)

			if(COLORMATE_HSV)
				cm = color_matrix_hsv(build_hue, build_sat, build_val)
				color_matrix_last = cm
				if(!check_valid_color(cm, usr))
					return getFlatIcon(inserted, defdir=SOUTH, no_anim=TRUE)

		var/cur_color = inserted.color
		inserted.color = null
		inserted.color = (active_mode == COLORMATE_TINT ? activecolor : cm)
		var/icon/preview = getFlatIcon(inserted, defdir=SOUTH, no_anim=TRUE)
		inserted.color = cur_color
		temp_message = ""

		. = preview

/obj/machinery/gear_painter/proc/check_valid_color(list/cm, mob/user)
	if(!islist(cm))		// normal
		var/list/HSV = ReadHSV(RGBtoHSV(cm))
		if(HSV[3] < minimum_normal_lightness)
			temp_message = "[cm] is too dark (Minimum lightness: [minimum_normal_lightness])"
			return FALSE
		return TRUE
	else	// matrix
		// We test using full red, green, blue, and white
		// A predefined number of them must pass to be considered valid
		var/passed = 0
#define COLORTEST(thestring, thematrix) passed += (ReadHSV(RGBtoHSV(RGBMatrixTransform(thestring, thematrix)))[3] >= minimum_matrix_lightness)
		COLORTEST("FF0000", cm)
		COLORTEST("00FF00", cm)
		COLORTEST("0000FF", cm)
		COLORTEST("FFFFFF", cm)
#undef COLORTEST
		if(passed < minimum_matrix_tests)
			temp_message = "Matrix is too dark. (passed [passed] out of [minimum_matrix_tests] required tests. Minimum lightness: [minimum_matrix_lightness])."
			return FALSE
		return TRUE
