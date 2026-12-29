#define SLIME_ALTER_FORM_ICON 'modular_bluemoon/icons/mob/actions/slime_alter_form.dmi'
#define SLIME_ACTION_ICON 'icons/mob/actions/actions_slime.dmi'
#define SLIME_HYDROPHOBIA_TRAIT "slime_hydrophobia_action"

// Способности и статус-эффекты расы слаймов, перенесённые из WhiteMoon-Station.

/datum/action/innate/alter_form
	name = "Alter Form"
	desc = "Изменить внешность и физиологию слайма."
	check_flags = AB_CHECK_CONSCIOUS
	button_icon_state = "alter_form"
	icon_icon = SLIME_ALTER_FORM_ICON
	background_icon_state = "bg_alien"
	var/slime_restricted = TRUE
	var/shapeshift_text = "сосредоточенно замирает, и тело начинает течь и меняться."
	var/bodycolours_icon
	var/dna_icon
	var/hair_icon
	var/markings_icon
	var/primarycolour_icon
	var/secondarycolour_icon
	var/tertiarycolour_icon
	var/allcolours_icon
	var/facialhair_icon
	var/haircolour_icon

/datum/action/innate/alter_form/proc/generate_radial_icons()
	bodycolours_icon = image(icon = SLIME_ALTER_FORM_ICON, icon_state = "slime_rainbow")
	dna_icon = image(icon = SLIME_ALTER_FORM_ICON, icon_state = "dna")
	hair_icon = image(icon = SLIME_ALTER_FORM_ICON, icon_state = "scissors")
	markings_icon = image(icon = SLIME_ALTER_FORM_ICON, icon_state = "rainbow_spraycan")
	primarycolour_icon = image(icon = SLIME_ALTER_FORM_ICON, icon_state = "slime_red")
	secondarycolour_icon = image(icon = SLIME_ALTER_FORM_ICON, icon_state = "slime_green")
	tertiarycolour_icon = image(icon = SLIME_ALTER_FORM_ICON, icon_state = "slime_blue")
	allcolours_icon = image(icon = SLIME_ALTER_FORM_ICON, icon_state = "slime_rainbow")
	facialhair_icon = image(icon = SLIME_ALTER_FORM_ICON, icon_state = "straight_razor")
	haircolour_icon = image(icon = SLIME_ALTER_FORM_ICON, icon_state = "rainbow_spraycan")

/datum/action/innate/alter_form/New(Target)
	. = ..()
	generate_radial_icons()

/datum/action/innate/alter_form/unrestricted
	slime_restricted = FALSE

/datum/action/innate/alter_form/Activate()
	var/mob/living/carbon/human/alterer = owner
	if(!ishuman(alterer))
		return
	if(slime_restricted && !isjellyperson(alterer))
		return
	if(iszombie_infectious(alterer))
		to_chat(alterer, span_warning("Вы не можете менять форму, будучи зомби."))
		return
	alterer.visible_message(span_notice("[alterer] [shapeshift_text]"), span_notice("Вы сосредоточенно замираете, меняя форму тела..."))
	change_form(alterer)

/datum/action/innate/alter_form/proc/can_alter(mob/living/carbon/human/alterer)
	return !QDELETED(src) && !QDELETED(alterer) && ishuman(alterer) && owner == alterer && IsAvailable(silent = TRUE) && !iszombie_infectious(alterer) && (!slime_restricted || isjellyperson(alterer))

/datum/action/innate/alter_form/proc/change_form(mob/living/carbon/human/alterer)
	var/selected = show_radial_menu(
		alterer,
		alterer,
		list(
			"Цвет тела" = bodycolours_icon,
			"ДНК" = dna_icon,
			"Причёска" = hair_icon,
			"Маркинги" = markings_icon,
		),
		tooltips = TRUE,
	)
	if(!selected || !can_alter(alterer))
		return
	switch(selected)
		if("Цвет тела")
			alter_colours(alterer)
		if("ДНК")
			alter_dna(alterer)
		if("Причёска")
			alter_hair(alterer)
		if("Маркинги")
			alter_markings(alterer)

/datum/action/innate/alter_form/proc/alter_colours(mob/living/carbon/human/alterer)
	var/choice = show_radial_menu(
		alterer,
		alterer,
		list(
			"Основной" = primarycolour_icon,
			"Вторичный" = secondarycolour_icon,
			"Третичный" = tertiarycolour_icon,
			"Все" = allcolours_icon,
		),
		tooltips = TRUE,
	)
	if(!choice)
		return
	var/color_target
	if(choice == "Основной" || choice == "Все")
		color_target = "mcolor"
	else if(choice == "Вторичный")
		color_target = "mcolor2"
	else if(choice == "Третичный")
		color_target = "mcolor3"
	else
		return
	if(!can_alter(alterer))
		return
	var/list/features = alterer.dna.features
	var/new_colour = tgui_input_color(alterer, "Выберите новый цвет тела:", "Изменение формы", "#[features[color_target] || features["mcolor"]]")
	if(!new_colour || !can_alter(alterer))
		return
	var/sanitized = sanitize_hexcolor(new_colour, 6)
	if(CONFIG_GET(flag/character_color_limits) && (color_target == "mcolor" || choice == "Все") && ReadHSV(RGBtoHSV(new_colour))[3] < ReadHSV(MINIMUM_MUTANT_COLOR)[3])
		to_chat(alterer, span_warning("Цвет недостаточно яркий для тела слайма."))
		return
	var/reset_markings_choice = tgui_alert(alterer, "Обновить цвета маркингов под новую палитру?", "Изменение формы", list("Да", "Нет"))
	if(isnull(reset_markings_choice) || !can_alter(alterer))
		return
	var/reset_parts_choice = tgui_alert(alterer, "Обновить цвета частей тела под новую палитру?", "Изменение формы", list("Да", "Нет"))
	if(isnull(reset_parts_choice) || !can_alter(alterer))
		return
	var/hair_choice = tgui_alert(alterer, "Перекрасить волосы и бороду в новый цвет?", "Изменение формы", list("Волосы", "Борода", "Оба", "Нет"))
	if(isnull(hair_choice) || !can_alter(alterer) || alterer.dna.features != features)
		return
	var/reset_markings = reset_markings_choice == "Да"
	var/reset_parts = reset_parts_choice == "Да"
	if(choice == "Все")
		features["mcolor"] = sanitized
		features["mcolor2"] = sanitized
		features["mcolor3"] = sanitized
		alterer.dna.update_ui_block(DNA_COLOR_ONE_BLOCK)
		alterer.dna.update_ui_block(DNA_COLOR_TWO_BLOCK)
		alterer.dna.update_ui_block(DNA_COLOR_THREE_BLOCK)
	else
		features[color_target] = sanitized
		switch(color_target)
			if("mcolor")
				alterer.dna.update_ui_block(DNA_COLOR_ONE_BLOCK)
			if("mcolor2")
				alterer.dna.update_ui_block(DNA_COLOR_TWO_BLOCK)
			if("mcolor3")
				alterer.dna.update_ui_block(DNA_COLOR_THREE_BLOCK)
	if(reset_markings)
		var/list/markings = islist(features["mam_body_markings"]) ? deepCopyList(features["mam_body_markings"]) : list()
		for(var/list/entry in markings)
			if(length(entry) >= 3)
				entry[3] = list("#[features["mcolor"]]", "#[features["mcolor2"]]", "#[features["mcolor3"]]")
		features["mam_body_markings"] = markings
	if(reset_parts)
		for(var/key in features)
			if(!istext(key))
				continue
			if(copytext(key, -length("_primary")) == "_primary")
				features[key] = features["mcolor"]
			else if(copytext(key, -length("_secondary")) == "_secondary")
				features[key] = features["mcolor2"]
			else if(copytext(key, -length("_tertiary")) == "_tertiary")
				features[key] = features["mcolor3"]
		features["horns_color"] = features["mcolor"]
		features["wings_color"] = features["mcolor"]
	if(hair_choice in list("Волосы", "Борода", "Оба"))
		alterer.dna.features["slime_independent_hair"] = TRUE
		alterer.dna.species.hair_color = null
		if(hair_choice in list("Волосы", "Оба"))
			alterer.hair_color = sanitized
			alterer.dna.update_ui_block(DNA_HAIR_COLOR_BLOCK)
		if(hair_choice in list("Борода", "Оба"))
			alterer.facial_hair_color = sanitized
			alterer.dna.update_ui_block(DNA_FACIAL_HAIR_COLOR_BLOCK)
	alterer.icon_render_key = null
	alterer.update_body()
	alterer.update_hair()
	alterer.update_body_parts()

/datum/action/innate/alter_form/proc/alter_hair(mob/living/carbon/human/alterer)
	var/target_hair = show_radial_menu(
		alterer,
		alterer,
		list(
			"Волосы" = hair_icon,
			"Борода" = facialhair_icon,
			"Цвет волос" = haircolour_icon,
		),
		tooltips = TRUE,
	)
	if(!target_hair || !can_alter(alterer))
		return
	switch(target_hair)
		if("Волосы")
			var/list/tabs = list("hair")
			if(alterer.gender == MALE)
				tabs += "facial"
			open_live_hair_style_picker(alterer, alterer, alterer, tabs, CALLBACK(src, PROC_REF(apply_hair_style), alterer), allow_color_without_spray = TRUE)
		if("Борода")
			open_live_hair_style_picker(alterer, alterer, alterer, list("facial"), CALLBACK(src, PROC_REF(apply_hair_style), alterer), allow_color_without_spray = TRUE)
		if("Цвет волос")
			var/hair_area = tgui_alert(alterer, "Что перекрасить?", "Цвет волос и бороды", list("Волосы", "Борода", "Оба"))
			if(!hair_area || !can_alter(alterer))
				return
			var/new_hair_color = tgui_input_color(alterer, "Выберите новый цвет волос:", "Цвет волос и бороды", "#[sanitize_hexcolor(alterer.hair_color)]")
			if(!new_hair_color || !can_alter(alterer))
				return
			var/sanitized = sanitize_hexcolor(new_hair_color, 6)
			alterer.dna.features["slime_independent_hair"] = TRUE
			alterer.dna.species.hair_color = null
			if(hair_area in list("Волосы", "Оба"))
				alterer.hair_color = sanitized
				alterer.dna.update_ui_block(DNA_HAIR_COLOR_BLOCK)
			if(hair_area in list("Борода", "Оба"))
				alterer.facial_hair_color = sanitized
				alterer.dna.update_ui_block(DNA_FACIAL_HAIR_COLOR_BLOCK)
			alterer.update_hair()
			alterer.update_body_parts()

/datum/action/innate/alter_form/proc/apply_hair_style(mob/living/carbon/human/alterer, new_style, tab)
	if(!can_alter(alterer))
		return FALSE
	if(tab == "facial")
		if(alterer.gender != MALE)
			return FALSE
		alterer.facial_hair_style = new_style
		alterer.dna.update_ui_block(DNA_FACIAL_HAIR_STYLE_BLOCK)
	else
		alterer.hair_style = new_style
		alterer.dna.update_ui_block(DNA_HAIR_STYLE_BLOCK)
	if(alterer.gender != MALE)
		alterer.facial_hair_style = "Shaved"
	alterer.update_hair()
	alterer.update_body_parts()
	return TRUE

/datum/action/innate/alter_form/proc/alter_dna(mob/living/carbon/human/alterer)
	var/list/key_list = list("Размер тела", "Пол", "Гениталии", "Мутантные части")
	var/choice = tgui_input_list(alterer, "Что изменить в ДНК?", "Изменение формы", key_list)
	if(!choice || !can_alter(alterer))
		return
	switch(choice)
		if("Размер тела")
			alter_body_size(alterer)
		if("Пол")
			alter_gender(alterer)
		if("Гениталии")
			alter_genitals(alterer)
		if("Мутантные части")
			alter_parts(alterer)
	if(!can_alter(alterer))
		return
	alterer.icon_render_key = null
	alterer.update_body_parts()

/datum/action/innate/alter_form/proc/alter_body_size(mob/living/carbon/human/alterer)
	if(alterer.GetComponent(/datum/component/size_normalized))
		to_chat(alterer, span_warning("Нормализатор не позволяет менять общий размер тела."))
		return
	var/min_size = CONFIG_GET(number/body_size_min)
	var/max_size = CONFIG_GET(number/body_size_max)
	if(min_size >= max_size)
		return
	var/current_size = clamp(alterer.dna.features["body_size"] * 100, min_size * 100, max_size * 100)
	var/new_size = tgui_input_number(alterer, "Выберите желаемый размер спрайта: ([min_size * 100]-[max_size * 100]%).\nВнимание: это может исказить внешний вид и влияет на скорость и здоровье.", "Изменение размера", current_size, max_size * 100, min_size * 100)
	if(!new_size || !can_alter(alterer))
		return
	var/chosen_size = clamp(new_size * 0.01, min_size, max_size)
	var/diff = abs(chosen_size - get_size(alterer))
	if(!diff)
		return
	var/time_to_use = diff * 40
	to_chat(alterer, span_warning("Вам потребуется [time_to_use] секунд, чтобы изменить размер."))
	if(do_after(alterer, time_to_use SECONDS, target = alterer) && can_alter(alterer))
		alterer.update_size(chosen_size)

/datum/action/innate/alter_form/proc/alter_gender(mob/living/carbon/human/alterer)
	var/new_gender = tgui_input_list(alterer, "Выберите пол:", "Изменение пола", list("Мужской", "Женский", "Множественный", "Бесполый"))
	if(!new_gender || !can_alter(alterer))
		return
	switch(new_gender)
		if("Мужской")
			alterer.gender = MALE
		if("Женский")
			alterer.gender = FEMALE
		if("Множественный")
			alterer.gender = PLURAL
		if("Бесполый")
			alterer.gender = NEUTER
	var/physique = tgui_input_list(alterer, "Какое телосложение выбрать?", "Изменение телосложения", list("Мужское", "Женское", "Не менять"))
	if(!can_alter(alterer))
		return
	if(physique == "Мужское")
		alterer.dna.features["body_model"] = MALE
	else if(physique == "Женское")
		alterer.dna.features["body_model"] = FEMALE
	alterer.dna.update_ui_block(DNA_GENDER_BLOCK)
	alterer.icon_render_key = null
	alterer.update_body()
	alterer.update_body_parts()
	alterer.update_mutations_overlay()

/datum/action/innate/alter_form/proc/alter_genitals(mob/living/carbon/human/alterer)
	var/list/genital_list = list()
	if(alterer.getorganslot(ORGAN_SLOT_BREASTS))
		genital_list += list("Лактация груди", "Размер груди", "Форма груди")
	if(alterer.getorganslot(ORGAN_SLOT_PENIS))
		genital_list += list("Форма пениса", "Длина пениса", "Размер спрайта пениса")
	if(alterer.getorganslot(ORGAN_SLOT_TESTICLES))
		genital_list += list("Форма яичек", "Размер яичек")
	if(alterer.getorganslot(ORGAN_SLOT_VAGINA))
		genital_list += "Форма влагалища"
	if(alterer.getorganslot(ORGAN_SLOT_ANUS))
		genital_list += "Форма ануса"
	if(alterer.getorganslot(ORGAN_SLOT_BUTT))
		genital_list += list("Размер ягодиц")
	if(alterer.getorganslot(ORGAN_SLOT_BELLY))
		genital_list += list("Размер живота")
	if(!length(genital_list))
		to_chat(alterer, span_warning("У вас нет изменяемых гениталий."))
		return
	var/choice = tgui_input_list(alterer, "Что изменить?", "Изменение гениталий", genital_list)
	if(!choice || !can_alter(alterer) || !(choice in genital_list))
		return
	var/list/features = alterer.dna.features
	switch(choice)
		if("Форма груди")
			alter_genital_shape(alterer, ORGAN_SLOT_BREASTS, "breasts_shape")
		if("Форма пениса")
			alter_genital_shape(alterer, ORGAN_SLOT_PENIS, "cock_shape")
		if("Форма яичек")
			alter_genital_shape(alterer, ORGAN_SLOT_TESTICLES, "balls_shape")
		if("Форма влагалища")
			alter_genital_shape(alterer, ORGAN_SLOT_VAGINA, "vag_shape")
		if("Форма ануса")
			alter_genital_shape(alterer, ORGAN_SLOT_ANUS, "anus_shape")
		if("Лактация груди")
			var/obj/item/organ/genital/breasts/breasts = alterer.getorganslot(ORGAN_SLOT_BREASTS)
			if(!breasts)
				return
			breasts.update_fluid_reserve()
			features["breasts_producing"] = !(breasts.genital_flags & GENITAL_FUID_PRODUCTION)
			if(features["breasts_producing"])
				breasts.genital_flags |= GENITAL_FUID_PRODUCTION | CAN_CLIMAX_WITH | CAN_MASTURBATE_WITH
			else
				breasts.genital_flags &= ~(GENITAL_FUID_PRODUCTION | CAN_CLIMAX_WITH | CAN_MASTURBATE_WITH)
			to_chat(alterer, span_notice("Лактация [features["breasts_producing"] ? "включена" : "выключена"]."))
		if("Размер груди")
			var/new_size = tgui_input_list(alterer, "Выберите размер груди:", "Изменение гениталий", CONFIG_GET(keyed_list/breasts_cups_prefs))
			if(!new_size || !can_alter(alterer))
				return
			features["breasts_size"] = new_size
			for(var/obj/item/organ/genital/breasts/old_breasts in alterer.internal_organs)
				qdel(old_breasts)
			alterer.update_genitals()
			alterer.give_genital(/obj/item/organ/genital/breasts)
			alterer.apply_overlay()
		if("Длина пениса")
			var/min_length = CONFIG_GET(number/penis_min_inches_prefs)
			var/max_length = CONFIG_GET(number/penis_max_inches_prefs)
			var/new_length = tgui_input_number(alterer, "Длина пениса в сантиметрах:\n([min_length]-[max_length])", "Изменение гениталий", features["cock_length"], max_length, min_length)
			if(!new_length || !can_alter(alterer))
				return
			features["cock_length"] = clamp(round(new_length), min_length, max_length)
			for(var/obj/item/organ/genital/penis/old_penis in alterer.internal_organs)
				qdel(old_penis)
			alterer.update_genitals()
			alterer.give_genital(/obj/item/organ/genital/penis)
			alterer.apply_overlay()
		if("Размер спрайта пениса")
			alter_penis_sprite_size(alterer)
		if("Размер яичек")
			var/min_size = BALLS_SIZE_MIN
			var/max_size = BALLS_SIZE_NEW_MAX
			var/new_size = tgui_input_number(alterer, "Размер яичек:\n([min_size]-[max_size])", "Изменение гениталий", features["balls_size"], max_size, min_size)
			if(!new_size || !can_alter(alterer))
				return
			features["balls_size"] = clamp(round(new_size), min_size, max_size)
			var/obj/item/organ/genital/testicles/testicles = alterer.getorganslot(ORGAN_SLOT_TESTICLES)
			if(testicles)
				testicles.size = features["balls_size"]
				testicles.update_size()
				testicles.update_appearance()
			alterer.update_genitals()
			alterer.apply_overlay()
		if("Размер ягодиц")
			var/min_size = CONFIG_GET(number/butt_min_size_prefs)
			var/max_size = CONFIG_GET(number/butt_max_size_prefs)
			var/new_size = tgui_input_number(alterer, "Размер ягодиц:\n([min_size]-[max_size])", "Изменение гениталий", features["butt_size"], max_size, min_size)
			if(!new_size || !can_alter(alterer))
				return
			features["butt_size"] = clamp(round(new_size), min_size, max_size)
			for(var/obj/item/organ/genital/butt/old_butt in alterer.internal_organs)
				qdel(old_butt)
			alterer.update_genitals()
			alterer.apply_overlay()
			alterer.give_genital(/obj/item/organ/genital/butt)
		if("Размер живота")
			var/min_size = CONFIG_GET(number/belly_min_size_prefs)
			var/max_size = CONFIG_GET(number/belly_max_size_prefs)
			var/new_size = tgui_input_number(alterer, "Размер живота:\n([min_size]-[max_size])", "Изменение гениталий", features["belly_size"], max_size, min_size)
			if(!new_size || !can_alter(alterer))
				return
			features["belly_size"] = clamp(round(new_size), min_size, max_size)
			for(var/obj/item/organ/genital/belly/old_belly in alterer.internal_organs)
				qdel(old_belly)
			alterer.update_genitals()
			alterer.apply_overlay()
			alterer.give_genital(/obj/item/organ/genital/belly)

/datum/action/innate/alter_form/proc/alter_genital_shape(mob/living/carbon/human/alterer, slot, feature)
	var/obj/item/organ/genital/organ = alterer.getorganslot(slot)
	if(!istype(organ) || QDELETED(organ))
		return
	var/user_key = alterer.ckey
	var/list/features = alterer.dna.features
	var/list/catalog = genital_sprite_lists()[slot]
	var/list/options = list()
	for(var/shape in catalog)
		var/datum/sprite_accessory/accessory = catalog[shape]
		if(istype(accessory) && !accessory.locked && !accessory.ignore && accessory.is_allowed_for(user_key))
			options += shape
	var/new_shape = tgui_input_list(alterer, "Выберите форму:", "Изменение гениталий", options, organ.shape)
	if(!new_shape || !(new_shape in options) || !can_alter(alterer))
		return
	if(!alterer.client || alterer.ckey != user_key || alterer.dna?.features != features)
		return
	if(QDELETED(organ) || alterer.getorganslot(slot) != organ || new_shape == organ.shape)
		return
	features[feature] = new_shape
	organ.shape = new_shape
	organ.update_appearance()
	if(organ.genital_flags & UPDATE_OWNER_APPEARANCE)
		alterer.update_genitals()

/datum/action/innate/alter_form/proc/alter_penis_sprite_size(mob/living/carbon/human/alterer)
	var/obj/item/organ/genital/penis/penis = alterer.getorganslot(ORGAN_SLOT_PENIS)
	if(!penis)
		return
	var/feature = "cock_sprite_size"
	var/current_size = penis.sprite_size
	if(penis.dynamic_size)
		var/state = tgui_alert(alterer, "Для какого состояния изменить размер спрайта?", "Изменение гениталий", list("Спокойное", "Возбуждённое"))
		if(!state || !can_alter(alterer))
			return
		if(state == "Возбуждённое")
			feature = "cock_erect_sprite_size"
			current_size = penis.erect_sprite_size
		else
			feature = "cock_flaccid_sprite_size"
			current_size = penis.flaccid_sprite_size
	var/list/profile = penis.get_sprite_size_profile(penis.dynamic_size ? (feature == "cock_erect_sprite_size") : null)
	if(!islist(profile))
		return
	var/list/options = profile["options"]
	if(!islist(options) || !length(options))
		return
	var/list/labels = profile["size_labels"]
	var/default_size = (labels && labels[current_size]) || COCK_SPRITE_SIZE_AUTO
	var/new_size = tgui_input_list(alterer, "Выберите размер спрайта пениса.", "Изменение гениталий", options, default_size)
	if(isnull(new_size) || !can_alter(alterer) || QDELETED(penis) || alterer.getorganslot(ORGAN_SLOT_PENIS) != penis)
		return
	if(!(new_size in options))
		return
	alterer.dna.features[feature] = new_size
	penis.get_sprite_size_features(alterer.dna.features)
	penis.update_appearance()
	alterer.update_genitals()

/datum/action/innate/alter_form/proc/alter_parts(mob/living/carbon/human/alterer)
	var/static/list/part_labels = list(
		"Уши" = "mam_ears",
		"Морда" = "mam_snouts",
		"Хвост" = "mam_tail",
		"Таврическое тело" = "taur",
		"Крылья" = "deco_wings",
		"Рога" = "horns",
		"Жабры" = "frills",
		"Шипы" = "spines",
		"Ноги" = "legs",
	)
	var/chosen_label = tgui_input_list(alterer, "Что изменить?", "Мутантные части", part_labels)
	if(!chosen_label || !can_alter(alterer) || !(chosen_label in part_labels))
		return
	var/key = part_labels[chosen_label]
	if(!(key in alterer.dna.species.mutant_bodyparts))
		return
	var/list/options = list()
	if(key == "legs")
		var/static/list/leg_choices = list(
			"Обычные ноги" = "Plantigrade",
			"Цифроградные ноги" = "Digitigrade",
			"Птичьи ноги" = "Avian",
		)
		options = leg_choices.Copy()
	else
		var/list/catalog = GLOB.mutant_reference_list[key]
		if(!catalog)
			return
		var/naga_anatomy = HAS_TRAIT(alterer, TRAIT_NAGA_ANATOMY)
		if(key == "mam_tail" && naga_anatomy)
			to_chat(alterer, span_warning("Опорный хвост нельзя заменить декоративным. Выберите другой вариант тела Naga."))
			return
		if(!(key == "taur" && naga_anatomy))
			options["Убрать"] = "None"
		for(var/catalog_key in catalog)
			var/datum/sprite_accessory/accessory = catalog[catalog_key]
			if(!istype(accessory) || accessory.locked || accessory.ignore || !accessory.is_allowed_for(alterer.ckey))
				continue
			if(key == "taur" && naga_anatomy && !istype(accessory, /datum/sprite_accessory/taur/naga))
				continue
			options[accessory.name] = catalog_key
	var/choice = tgui_input_list(alterer, "Выберите новый вариант:", "Мутантные части", options)
	if(!choice || !can_alter(alterer) || !(choice in options))
		return
	var/list/features = alterer.dna.features
	var/selected = options[choice]
	if(HAS_TRAIT(alterer, TRAIT_NAGA_ANATOMY))
		if(key == "mam_tail")
			return
		if(key == "taur" && !istype(GLOB.taur_list[selected], /datum/sprite_accessory/taur/naga))
			return
	if(key == "legs")
		features[key] = selected
		alterer.dna.species.mutant_bodyparts[key] = selected
		if(selected == "Digitigrade" || selected == "Avian")
			alterer.dna.species.species_traits |= DIGITIGRADE
			alterer.Digitigrade_Leg_Swap(FALSE)
		else
			alterer.dna.species.species_traits -= DIGITIGRADE
			alterer.Digitigrade_Leg_Swap(TRUE)
	else
		if(key == "horns" && selected != "None")
			var/horn_color = tgui_input_color(alterer, "Выберите цвет рогов:", "Мутантные части", "#[features["horns_color"] || features["mcolor"]]")
			if(!horn_color || !can_alter(alterer))
				return
			features["horns_color"] = sanitize_hexcolor(horn_color, 6)
		features[key] = selected
		if(key == "mam_tail" && selected != "None")
			features["taur"] = "None"
		else if(key == "taur" && selected != "None")
			features["mam_tail"] = "None"
	alterer.icon_render_key = null
	alterer.update_body()
	alterer.update_body_parts()

/datum/action/innate/alter_form/proc/alter_markings(mob/living/carbon/human/alterer)
	var/list/candidates = list("Убрать" = "None")
	for(var/key in GLOB.mam_body_markings_list)
		var/datum/sprite_accessory/mam_body_markings/marking = GLOB.mam_body_markings_list[key]
		if(istype(marking) && !marking.locked && !marking.ignore && marking.is_allowed_for(alterer.ckey))
			candidates[marking.name] = key
	var/chosen = tgui_input_list(alterer, "Выберите набор маркингов:", "Изменение формы", candidates)
	if(!chosen || !can_alter(alterer) || !(chosen in candidates))
		return
	var/selected = candidates[chosen]
	var/list/features = alterer.dna.features
	var/list/entries = list()
	if(selected != "None")
		var/datum/sprite_accessory/mam_body_markings/marking = GLOB.mam_body_markings_list[selected]
		if(istype(marking))
			for(var/zone in marking.covered_limbs)
				if(GLOB.bodypart_values[zone])
					entries += list(list(text2num(GLOB.bodypart_values[zone]), selected, list("#[features["mcolor"]]", "#[features["mcolor2"]]", "#[features["mcolor3"]]")))
	features["mam_body_markings"] = entries
	alterer.icon_render_key = null
	alterer.update_body()
	alterer.update_body_parts()

// --- Очищение слайма ---

/datum/action/innate/slime_washing
	name = "Toggle Slime Cleaning"
	desc = "Покрыть мембрану плёнкой, впитывающей грязь с вас, одежды и пола под ногами."
	check_flags = AB_CHECK_CONSCIOUS
	button_icon_state = "slimeheal"
	icon_icon = SLIME_ACTION_ICON
	background_icon_state = "bg_alien"
	var/next_use = 0

/datum/action/innate/slime_washing/Activate()
	var/mob/living/carbon/human/H = owner
	if(!ishuman(H) || H.stat == DEAD || world.time < next_use)
		return
	next_use = world.time + 1 SECONDS
	if(H.has_status_effect(/datum/status_effect/slime_washing))
		H.remove_status_effect(/datum/status_effect/slime_washing)
		H.visible_message(span_notice("Внешняя мембрана [H] возвращается в норму, больше не впитывая грязь."), span_notice("Ваша внешняя мембрана возвращается в норму, грязь больше не очищается."))
		return
	H.apply_status_effect(/datum/status_effect/slime_washing)
	H.visible_message(span_purple("На внешней мембране [H] появляется переливающаяся плёнка, впитывающая грязь во внутренний слой!"), span_purple("Ваша внешняя мембрана покрывается переливающейся плёнкой, впитывающей грязь с вас, одежды и пола под ногами."))

/datum/status_effect/slime_washing
	id = "slime_washing"
	alert_type = null
	status_type = STATUS_EFFECT_UNIQUE
	tick_interval = 10
	examine_text = "Внешняя оболочка цели втягивает грязь, и та растворяется внутри тела."

/datum/status_effect/slime_washing/tick()
	if(!ishuman(owner))
		return
	var/mob/living/carbon/human/H = owner
	H.clean_blood()
	H.wash_cream()
	H.clear_fingerprints()
	H.remove_atom_colour(WASHABLE_COLOUR_PRIORITY)
	SEND_SIGNAL(H, COMSIG_COMPONENT_CLEAN_ACT, CLEAN_MEDIUM)
	var/list/worn_items = list(H.head, H.wear_mask, H.glasses, H.ears, H.wear_suit, H.w_uniform, H.gloves, H.shoes, H.belt, H.back)
	if(H.held_items)
		for(var/obj/item/held as anything in H.held_items)
			worn_items += held
	for(var/obj/item/worn as anything in worn_items)
		if(QDELETED(worn))
			continue
		SEND_SIGNAL(worn, COMSIG_COMPONENT_CLEAN_ACT, CLEAN_MEDIUM)
		worn.clean_blood()
		worn.clear_fingerprints()
		worn.remove_atom_colour(WASHABLE_COLOUR_PRIORITY)
		worn.extinguish()
	var/covered = (H.wear_suit?.body_parts_covered || 0) | (H.w_uniform?.body_parts_covered || 0) | (H.shoes?.body_parts_covered || 0)
	if(covered & FEET)
		return
	var/turf/open/open_turf = get_turf(H)
	if(istype(open_turf))
		open_turf.clean_blood()
		open_turf.clear_fingerprints()
		open_turf.remove_atom_colour(WASHABLE_COLOUR_PRIORITY)
		SEND_SIGNAL(open_turf, COMSIG_COMPONENT_CLEAN_ACT, CLEAN_MEDIUM)
		for(var/obj/effect/decal/cleanable/C in open_turf)
			qdel(C)
		if(prob(5))
			H.adjust_nutrition(rand(5, 25))

// --- Гидрофобия ---

/datum/movespeed_modifier/status_effect/slime_hydrophobia
	multiplicative_slowdown = 1.5

/datum/action/innate/slime_hydrophobia
	name = "Toggle Hydrophobia"
	desc = "Выработать маслянистый слой на мембране, отталкивающий воду ценой большей вязкости."
	check_flags = AB_CHECK_CONSCIOUS
	button_icon_state = "slimepuddle"
	icon_icon = SLIME_ACTION_ICON
	background_icon_state = "bg_alien"
	var/next_use = 0

/datum/action/innate/slime_hydrophobia/Activate()
	var/mob/living/carbon/human/H = owner
	if(!ishuman(H) || H.stat == DEAD || world.time < next_use)
		return
	next_use = world.time + 1 MINUTES
	if(H.has_status_effect(/datum/status_effect/slime_hydrophobia))
		REMOVE_TRAIT(H, TRAIT_SLIME_HYDROPHOBIA, SLIME_HYDROPHOBIA_TRAIT)
		H.remove_status_effect(/datum/status_effect/slime_hydrophobia)
		H.visible_message(span_purple("Внешняя мембрана [H] возвращается в норму, втягивая маслянистый слой!"), span_purple("Ваша внешняя мембрана возвращается в норму, и вода снова становится опасной."))
		return
	ADD_TRAIT(H, TRAIT_SLIME_HYDROPHOBIA, SLIME_HYDROPHOBIA_TRAIT)
	H.apply_status_effect(/datum/status_effect/slime_hydrophobia)
	H.visible_message(span_purple("На внешней мембране [H] появляется маслянистый слой, делающий тело более вязким!"), span_purple("Ваша внешняя мембрана покрывается маслянистым слоем, защищающим от воды ценой большей вязкости."))

/datum/status_effect/slime_hydrophobia
	id = "slime_hydrophobia"
	alert_type = null
	status_type = STATUS_EFFECT_UNIQUE
	examine_text = "Тело цели покрыто маслянистым слоем, с которого скатывается вода."

/datum/status_effect/slime_hydrophobia/on_apply()
	. = ..()
	if(.)
		owner.add_movespeed_modifier(/datum/movespeed_modifier/status_effect/slime_hydrophobia, update = TRUE)

/datum/status_effect/slime_hydrophobia/on_remove()
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/status_effect/slime_hydrophobia, update = TRUE)
	REMOVE_TRAIT(owner, TRAIT_SLIME_HYDROPHOBIA, SLIME_HYDROPHOBIA_TRAIT)
	return ..()

// --- Сигнал ядра ---

/datum/action/innate/core_signal
	name = "Toggle Core Signal"
	desc = "Настроить микросхему в ядре, чтобы оно передавало GPS-сигнал после извлечения."
	check_flags = AB_CHECK_CONSCIOUS
	icon_icon = 'modular_bluemoon/icons/obj/slime_surgery.dmi'
	button_icon_state = "slime_core"
	background_icon_state = "bg_alien"
	var/slime_restricted = TRUE

/datum/action/innate/core_signal/Activate()
	var/mob/living/carbon/human/slime = owner
	if(!ishuman(slime) || (slime_restricted && !isjellyperson(slime)))
		return
	var/obj/item/organ/brain/slime/core = slime.getorganslot(ORGAN_SLOT_BRAIN)
	if(!istype(core))
		to_chat(slime, span_warning("У вас нет ядра слайма."))
		return
	if(core.gps_active)
		to_chat(slime, span_notice("Вы отключаете электромагнитный сигнал ядра, и GPS-приёмники перестанут его видеть после извлечения."))
		core.gps_active = FALSE
	else
		to_chat(slime, span_notice("Вы настраиваете электромагнитный сигнал ядра, чтобы GPS-приёмники видели его после извлечения."))
		core.gps_active = TRUE

#undef SLIME_ALTER_FORM_ICON
#undef SLIME_ACTION_ICON
#undef SLIME_HYDROPHOBIA_TRAIT
