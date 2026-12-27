// Дополнительные режимы Alter Form стартового слайма из Bubberstation.
/datum/action/innate/ability/humanoid_customization/proc/can_alter_slime(mob/living/carbon/human/slime)
	return !QDELETED(src) && !QDELETED(slime) && owner == slime && slime.client && isstartjelly(slime) && slime.ability_actions[INNATE_ABILITY_HUMANOID_CUSTOMIZATION] == src && !iszombie_infectious(slime) && IsAvailable(silent = TRUE)

/datum/action/innate/ability/humanoid_customization/proc/slime_form_menu(mob/living/carbon/human/slime)
	var/static/list/choices = list(
		"Палитра тела" = "palette", "Цвет глаз" = "Eye Color", "Причёска" = "Hair Style", "Цвет волос и бороды" = "hair",
		"Маркинги" = "markings", "Уши" = "mam_ears", "Морда" = "mam_snouts", "Рога" = "horns", "Жабры" = "frills",
		"Шипы" = "spines", "Хвост" = "Tail", "Крылья" = "Wings", "Таврическое тело" = "Taur body", "Ноги" = "Legs",
		"Размер тела" = "Body Size", "Пол и модель тела" = "Gender & Lewd", "Гениталии" = "Genitals", "Цвет гениталий" = "Genital Color",
		"Форма пениса" = "Penis", "Длина пениса" = "Penis Length", "Толщина пениса" = "width", "Видимость пениса" = "visibility",
		"Таврический вариант пениса" = "taur_mode", "Размер спрайта пениса" = "Размер спрайта пениса", "Форма яичек" = "Testicles",
		"Размер яичек" = "Testicles Size", "Форма вагины" = "Vagina", "Размер груди" = "Breast Size", "Форма груди" = "Breast Shape",
		"Лактация" = "lactation", "Размер ягодиц" = "Butt Size", "Размер живота" = "Belly Size", "Облик персонажа" = "character",
	)
	var/choice = tgui_input_list(slime, "Что изменить?", "Изменение формы", choices)
	if(!choice || !can_alter_slime(slime))
		return
	var/part = choices[choice]
	switch(part)
		if("palette", "hair")
			alter_slime_colors(slime, part == "hair")
		if("markings", "frills", "spines", "horns", "mam_ears", "mam_snouts")
			alter_slime_accessory(slime, part)
		if("width", "taur_mode", "visibility", "lactation")
			alter_slime_organ(slime, part)
		if("character")
			choose_slime_character(slime)
		else
			return part
	return null

/datum/action/innate/ability/humanoid_customization/proc/alter_slime_colors(mob/living/carbon/human/slime, hair_only)
	var/static/list/body_channels = list("Основной" = "mcolor", "Вторичный" = "mcolor2", "Третичный" = "mcolor3", "Все три" = "all")
	var/static/list/hair_channels = list("Волосы", "Борода", "Волосы и борода", "Как у тела")
	var/choice = tgui_input_list(slime, "Что перекрасить?", "Палитра", hair_only ? hair_channels : body_channels)
	if(!choice || !can_alter_slime(slime))
		return
	var/list/features = slime.dna.features
	if(hair_only && choice == "Как у тела")
		features["slime_independent_hair"] = FALSE
		slime.dna.species.hair_color = "mutcolor"
		slime.update_hair()
		return
	var/channel = body_channels[choice]
	var/initial_color = features[channel] || features["mcolor"]
	if(hair_only && !slime.dna.species.hair_color)
		initial_color = choice == "Борода" ? slime.facial_hair_color : slime.hair_color
	var/chosen = tgui_input_color(slime, "Выберите цвет", "Палитра", "#[initial_color]")
	if(!chosen || !can_alter_slime(slime))
		return
	var/new_color = sanitize_hexcolor(chosen, 6)
	if(hair_only)
		if(slime.dna.species.hair_color == "mutcolor")
			slime.hair_color = features["mcolor"]
			slime.facial_hair_color = features["mcolor"]
		features["slime_independent_hair"] = TRUE
		slime.dna.species.hair_color = null
		if(choice != "Борода")
			slime.hair_color = new_color
		if(choice != "Волосы")
			slime.facial_hair_color = new_color
		slime.dna.update_ui_block(DNA_HAIR_COLOR_BLOCK)
		slime.dna.update_ui_block(DNA_FACIAL_HAIR_COLOR_BLOCK)
		slime.update_hair()
		return
	if(CONFIG_GET(flag/character_color_limits) && ReadHSV(RGBtoHSV(chosen))[3] < ReadHSV(MINIMUM_MUTANT_COLOR)[3])
		to_chat(slime, span_warning("Выберите более яркий цвет тела."))
		return
	var/reset = tgui_alert(slime, "Применить палитру к другим частям тела?", "Палитра", list("Нет", "Маркинги", "Части тела", "Всё"))
	if(!reset || !can_alter_slime(slime) || slime.dna.features != features)
		return
	var/static/list/blocks = list("mcolor" = DNA_COLOR_ONE_BLOCK, "mcolor2" = DNA_COLOR_TWO_BLOCK, "mcolor3" = DNA_COLOR_THREE_BLOCK)
	for(var/key in blocks)
		if(channel == key || channel == "all")
			features[key] = new_color
			slime.dna.update_ui_block(blocks[key])
	if(reset == "Маркинги" || reset == "Всё")
		var/list/markings = islist(features["mam_body_markings"]) ? deepCopyList(features["mam_body_markings"]) : list()
		for(var/list/entry in markings)
			if(length(entry) >= 3)
				entry[3] = list("#[features["mcolor"]]", "#[features["mcolor2"]]", "#[features["mcolor3"]]")
		features["mam_body_markings"] = markings
	if(reset == "Части тела" || reset == "Всё")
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
	slime.icon_render_key = null
	slime.update_body()
	slime.update_hair()
	slime.update_body_parts()

/datum/action/innate/ability/humanoid_customization/proc/alter_slime_accessory(mob/living/carbon/human/slime, part)
	var/list/catalogs = list("frills" = GLOB.frills_list, "spines" = GLOB.spines_list, "horns" = GLOB.horns_list, "mam_ears" = GLOB.mam_ears_list, "mam_snouts" = GLOB.mam_snouts_list, "markings" = GLOB.mam_body_markings_list)
	var/list/catalog = catalogs[part]
	var/list/options = list("Убрать" = "None")
	for(var/key in catalog)
		var/datum/sprite_accessory/accessory = catalog[key]
		if(accessory && !accessory.locked && !accessory.ignore && accessory.is_allowed_for(slime.ckey))
			options[accessory.name] = key
	var/choice = tgui_input_list(slime, "Выберите новый вариант", "Изменение формы", options)
	if(!choice || !can_alter_slime(slime) || !(choice in options))
		return
	var/selected = options[choice]
	var/list/features = slime.dna.features
	if(part == "markings")
		var/list/entries = list()
		var/datum/sprite_accessory/mam_body_markings/marking = catalog[selected]
		if(istype(marking))
			for(var/zone in marking.covered_limbs)
				if(GLOB.bodypart_values[zone])
					entries += list(list(text2num(GLOB.bodypart_values[zone]), selected, list("#[features["mcolor"]]", "#[features["mcolor2"]]", "#[features["mcolor3"]]")))
		features["mam_body_markings"] = entries
		slime.icon_render_key = null
	else
		if(part == "horns" && selected != "None")
			var/horn_color = tgui_input_color(slime, "Выберите цвет рогов", "Изменение формы", "#[features["horns_color"]]")
			if(!horn_color || !can_alter_slime(slime))
				return
			features["horns_color"] = sanitize_hexcolor(horn_color, 6)
		features[part] = selected
	slime.update_body()
	slime.update_body_parts()

/datum/action/innate/ability/humanoid_customization/proc/alter_slime_organ(mob/living/carbon/human/slime, part)
	var/list/features = slime.dna.features
	if(part == "lactation")
		var/obj/item/organ/genital/breasts/breasts = slime.getorganslot(ORGAN_SLOT_BREASTS)
		if(!breasts)
			to_chat(slime, span_warning("У вас нет груди."))
			return
		breasts.update_fluid_reserve()
		features["breasts_producing"] = !(breasts.genital_flags & GENITAL_FUID_PRODUCTION)
		if(features["breasts_producing"])
			breasts.genital_flags |= GENITAL_FUID_PRODUCTION | CAN_CLIMAX_WITH | CAN_MASTURBATE_WITH
		else
			breasts.genital_flags &= ~(GENITAL_FUID_PRODUCTION | CAN_CLIMAX_WITH | CAN_MASTURBATE_WITH)
		to_chat(slime, span_notice("Лактация [features["breasts_producing"] ? "включена" : "выключена"]."))
		return
	var/obj/item/organ/genital/penis/organ = slime.getorganslot(ORGAN_SLOT_PENIS)
	if(!organ)
		to_chat(slime, span_warning("У вас нет пениса."))
		return
	switch(part)
		if("taur_mode")
			var/datum/sprite_accessory/genitals/penis/shape = GLOB.cock_shapes_list[organ.shape]
			var/datum/sprite_accessory/taur/taur = GLOB.taur_list[features["taur"]]
			if(!shape?.taur_icon || !(taur?.taur_mode & shape.accepted_taurs))
				to_chat(slime, span_warning("Для этой формы нет подходящего таврического варианта."))
				return
			features["cock_taur"] = !features["cock_taur"]
		if("visibility")
			var/static/list/modes = list("Скрыть полностью" = GEN_VISIBLE_NEVER, "Под бельём" = GEN_VISIBLE_NO_UNDIES, "Под одеждой" = GEN_VISIBLE_NO_CLOTHES, "Всегда виден" = GEN_VISIBLE_ALWAYS)
			var/choice = tgui_input_list(slime, "Выберите режим видимости", "Изменение формы", modes)
			if(!(choice in modes) || !can_alter_slime(slime) || QDELETED(organ) || organ.owner != slime)
				return
			features["cock_visibility"] = modes[choice]
			organ.toggle_visibility(modes[choice])
		if("width")
			var/dynamic = organ.dynamic_size
			var/erect = organ.aroused_state
			var/minimum = dynamic ? 0.1 : CONFIG_GET(number/diameter_ratio_min_size_prefs)
			var/maximum = dynamic ? CONFIG_GET(number/penis_max_inches_prefs) : CONFIG_GET(number/diameter_ratio_max_size_prefs)
			var/current = dynamic ? organ.diameter : organ.diameter_ratio
			var/value = tgui_input_number(slime, dynamic ? "Ширина в текущем состоянии, см" : "Коэффициент диаметра", "Изменение формы", clamp(current, minimum, maximum), maximum, minimum)
			if(!isnum(value) || !can_alter_slime(slime) || QDELETED(organ) || organ.owner != slime || dynamic != organ.dynamic_size)
				return
			value = clamp(value, minimum, maximum)
			if(!dynamic)
				features["cock_diameter_ratio"] = value
				organ.diameter_ratio = value
			else if(erect)
				features["cock_erect_width"] = value
				organ.erect_width = value
			else
				features["cock_flaccid_width"] = value
				organ.flaccid_width = value
			organ.update_size()
	organ.update_appearance()
	slime.update_genitals()

/datum/action/innate/ability/humanoid_customization/proc/valid_slime_target(mob/living/carbon/human/slime, mob/living/carbon/human/target, client/actor, client/recipient)
	return actor && recipient && can_alter_slime(slime) && slime.client == actor && !QDELETED(target) && target.client == recipient && target.stat == CONSCIOUS && target.dna && (target in view(slime))

/datum/action/innate/ability/humanoid_customization/proc/choose_slime_character(mob/living/carbon/human/slime)
	var/client/actor = slime.client
	var/list/targets = list()
	for(var/mob/living/carbon/human/candidate in view(slime))
		if(candidate.client && candidate.stat == CONSCIOUS)
			targets["[length(targets) + 1]. [candidate.examine_shown_name(slime)]"] = candidate
	var/choice = tgui_input_list(slime, "Чей облик изменить? Превращение записывается в журнал администрации. Использовать его ради игрового преимущества запрещено.", "Облик персонажа", targets, timeout = 10 SECONDS)
	if(!choice || !(choice in targets))
		return
	var/mob/living/carbon/human/target = targets[choice]
	var/client/recipient = target?.client
	if(!valid_slime_target(slime, target, actor, recipient))
		return
	var/mob/living/carbon/human/selector = slime
	if(target != slime)
		var/mode = tgui_alert(slime, "Кто выберет персонажа из своих сохранений?", "Источник облика", list("Я", "Другой игрок", "Отмена"), 10 SECONDS)
		if(!(mode in list("Я", "Другой игрок")) || !valid_slime_target(slime, target, actor, recipient))
			return
		if(mode == "Другой игрок")
			selector = target
	var/datum/preferences/source = selector.client.prefs
	var/list/names = source.get_slot_names()
	var/list/slots = list()
	for(var/index in 1 to length(names))
		if(names[index])
			slots["[index]. [names[index]]"] = index
	if(!length(slots))
		to_chat(selector, span_warning("Нет сохранённых персонажей."))
		return
	var/selection = tgui_input_list(selector, "[slime.examine_shown_name(selector)] предлагает сменить облик. Выберите персонажа из своих сохранений.", "Облик персонажа", slots, timeout = 30 SECONDS)
	if(!selection || !(selection in slots) || !valid_slime_target(slime, target, actor, recipient) || selector.client.prefs != source)
		return
	// Отдельный датум по схеме временных префов голоформ. Активный слот игрока не переключается.
	var/datum/preferences/profile = new
	profile.parent = selector.client
	profile.path = source.path
	profile.max_save_slots = source.max_save_slots
	if(!profile.load_character(slots[selection], bypass_cooldown = TRUE) || !valid_slime_target(slime, target, actor, recipient))
		qdel(profile)
		return
	if(!profile.can_apply_slime_form(target))
		to_chat(slime, span_warning("Вид или набор особенностей этого персонажа недоступен для превращения."))
		qdel(profile)
		return
	var/warning = isstartjelly(target) && !istype(profile.pref_species, /datum/species/jelly/roundstartslime) ? " Вы потеряете способность слайма менять форму." : ""
	var/accept = tgui_alert(target, "[slime.examine_shown_name(target)] предлагает превратить вас в [profile.real_name] ([profile.pref_species.name]). Изменятся имя, внешность, вид и особенности. При осмотре будет видно прежнее имя.[warning] Согласны?", "Превращение", list("Нет", "Да"), 10 SECONDS, FALSE)
	if(accept == "Да" && valid_slime_target(slime, target, actor, recipient) && profile.can_apply_slime_form(target))
		var/old_name = target.real_name
		target.visible_message(span_notice("Тело [target] на мгновение теряет форму и приобретает новые очертания."), span_notice("Вы принимаете новый облик."))
		target.apply_slime_character(profile)
		var/log_entry = "[key_name(slime)] изменил облик [key_name(target)] с [old_name] на [target.real_name] в [loc_name(target)]."
		message_admins(log_entry)
		log_game(log_entry)
	qdel(profile)

/datum/preferences/proc/can_apply_slime_form(mob/living/carbon/human/target)
	if(!pref_species || !(pref_species.id in GLOB.roundstart_races) || GLOB.species_list[pref_species.id] != pref_species.type)
		return FALSE
	if(pref_species.whitelisted && !(target.ckey in pref_species.whitelist) && !(target.key in pref_species.whitelist) && !target.client?.holder)
		return FALSE
	var/rank = target.mind?.assigned_role || target.job
	if(!pref_species.qualifies_for_rank(rank, features))
		return FALSE
	// Замена органов разрушает связь Дуллахана с отделённой головой.
	if(HAS_TRAIT(target, TRAIT_DULLAHAN) && pref_species.type != target.dna.species.type)
		return FALSE
	if(!CONFIG_GET(flag/roundstart_traits))
		return TRUE
	if(!can_change_slime_quirks(target) || quirk_balance() < 0 || GetPositiveQuirkCount() > MAX_QUIRKS || SSquirks.check_blacklist_conflicts(all_quirks))
		return FALSE
	var/datum/job/job = rank ? SSjob.GetJob(rank) : null
	var/list/blocked = pref_species.blacklisted_quirks.Copy()
	if(job?.blacklisted_quirks)
		blocked |= job.blacklisted_quirks
	for(var/datum/antagonist/role as anything in target.mind?.antag_datums)
		blocked |= role.blacklisted_quirks
	var/balance = BASE_QUIRK_BALANCE
	for(var/quirk_name in all_quirks)
		var/datum/quirk/quirk_type = SSquirks.quirks[quirk_name]
		if(!quirk_type || (quirk_type in blocked) || (initial(quirk_type.mood_quirk) && CONFIG_GET(flag/disable_human_mood)))
			return FALSE
		balance -= initial(quirk_type.value)
	// Бонусы за ампутации из слота не применяются к существующим конечностям.
	return balance >= 0

/// Этим особенностям нужны стартовые on_spawn/post_add либо у них нет полного remove().
/// Сохраняем существующие эффекты, не выдавая снаряжение и не повторяя старт раунда.
/datum/preferences/proc/can_change_slime_quirks(mob/living/carbon/human/target)
	var/static/list/fixed_quirks = list(
		/datum/quirk/dullahan, /datum/quirk/hydra, /datum/quirk/paraplegic, /datum/quirk/nearsighted,
		/datum/quirk/hypnotic_stupor, /datum/quirk/phobia, /datum/quirk/monophobia, /datum/quirk/depression,
		/datum/quirk/beastspirit, /datum/quirk/bloodfledge, /datum/quirk/werewolf,
		/datum/quirk/family_heirloom, /datum/quirk/longtimer, /datum/quirk/nudist, /datum/quirk/overweight,
		/datum/quirk/nt_employee, /datum/quirk/syndi_employee, /datum/quirk/nt_debt, /datum/quirk/bluemoon_criminal,
		/datum/quirk/sheltered, /datum/quirk/bluemoon_shower_need, /datum/quirk/headpat_hater, /datum/quirk/bluemoon_devourer,
		/datum/quirk/nanites_immunity, /datum/quirk/restorative_nanobots, /datum/quirk/syscleaner,
		/datum/quirk/biogenerator, /datum/quirk/coolant_generator, /datum/quirk/powersaving, /datum/quirk/powersharing,
		/datum/quirk/emp_vulnerability, /datum/quirk/high_quality_maintenance, /datum/quirk/water_vulnerability,
	)
	for(var/datum/quirk/quirk_type as anything in fixed_quirks)
		if(target.has_quirk(quirk_type) != (initial(quirk_type.name) in all_quirks))
			return FALSE
	return TRUE

// Меняем вид на самой цели: при превращении в другой вид исходное действие удаляется.
// copy_to() предназначен для спавна и переносит в том числе личные настройки владельца слота.
/mob/living/carbon/human/proc/apply_slime_character(datum/preferences/profile)
	var/mob/living/carbon/human/target = src
	target.apply_status_effect(/datum/status_effect/slime_transformed)
	if(CONFIG_GET(flag/roundstart_traits))
		// Новый профиль уже проверен. Не восстанавливаем старые особенности при потере вида
		// и не даём балансировке нового вида удалить оставшиеся вместе с несовместимыми.
		dna.species.removed_quirks.Cut()
		for(var/datum/quirk/quirk as anything in roundstart_quirks.Copy())
			if(!(quirk.name in profile.all_quirks))
				qdel(quirk)
	if(dna.species.type != profile.pref_species.type)
		var/list/organ_damage = list()
		for(var/obj/item/organ/organ as anything in internal_organs)
			if(organ.damage > 0 && organ.slot)
				organ_damage[organ.slot] = organ.damage
		var/old_volume = blood_volume
		// Владелец травм не меняется. Отделяем их до Remove/Destroy старого мозга,
		// чтобы сохранить эффекты, сигналы и внутреннее состояние без повторного on_gain().
		var/obj/item/organ/brain/brain = getorganslot(ORGAN_SLOT_BRAIN)
		var/list/traumas = brain?.traumas
		if(length(traumas))
			brain.traumas = list()
		set_species(profile.pref_species.type, icon_update = FALSE)
		if(length(traumas))
			brain = getorganslot(ORGAN_SLOT_BRAIN)
			if(brain)
				for(var/datum/brain_trauma/trauma as anything in traumas)
					trauma.brain = brain
				brain.traumas |= traumas
			else
				QDEL_LIST(traumas)
		if(!(NOBLOOD in dna.species.species_traits))
			blood_volume = old_volume
		for(var/slot in organ_damage)
			if(getorganslot(slot))
				setOrganLoss(slot, organ_damage[slot])
	if(CONFIG_GET(flag/roundstart_traits))
		for(var/quirk_name in profile.all_quirks)
			var/quirk_type = SSquirks.quirks[quirk_name]
			if(quirk_type && !has_quirk(quirk_type))
				add_quirk(quirk_type, spawn_effects = FALSE, spawn_items = FALSE)
	target.real_name = profile.real_name
	target.dna.real_name = profile.real_name
	target.gender = profile.gender
	target.skin_tone = profile.skin_tone
	target.dna.skin_tone_override = profile.use_custom_skin_tone ? profile.skin_tone : null
	target.hair_color = profile.hair_color
	target.facial_hair_color = profile.facial_hair_color
	target.grad_style = profile.grad_style
	target.grad_color = profile.grad_color
	if(isstartjelly(target))
		dna.features["slime_independent_hair"] = !!profile.features["slime_independent_hair"]
		dna.species.hair_color = dna.features["slime_independent_hair"] ? null : "mutcolor"
	var/datum/sprite_accessory/hair = GLOB.hair_styles_list[profile.hair_style]
	var/datum/sprite_accessory/beard = GLOB.facial_hair_styles_list[profile.facial_hair_style]
	target.hair_style = hair && !hair.locked && hair.is_allowed_for(target.ckey) ? profile.hair_style : "Bald"
	target.facial_hair_style = beard && !beard.locked && beard.is_allowed_for(target.ckey) ? profile.facial_hair_style : "Shaved"
	if(!HAS_TRAIT(target, TRAIT_CULT_EYES))
		target.left_eye_color = profile.left_eye_color
		target.right_eye_color = profile.right_eye_color
		target.dna.species.eye_type = profile.eye_type
	var/list/features = target.dna.features
	for(var/key in list("body_model", "mcolor", "mcolor2", "mcolor3", "wings_color", "horns_color"))
		if(profile.features[key])
			features[key] = profile.features[key]
	var/advanced = profile.features["color_scheme"] == ADVANCED_CHARACTER_COLORING
	features["color_scheme"] = advanced ? ADVANCED_CHARACTER_COLORING : OLD_CHARACTER_COLORING
	var/static/list/color_channels = list("primary" = "mcolor", "secondary" = "mcolor2", "tertiary" = "mcolor3")
	for(var/key in list("mam_ears", "mam_snouts", "mam_tail", "taur", "deco_wings", "horns", "frills", "spines"))
		if(!target.dna.species.mutant_bodyparts[key] || (HAS_TRAIT(target, TRAIT_NAGA_ANATOMY) && (key == "mam_tail" || key == "taur")))
			continue
		var/list/catalog = GLOB.mutant_reference_list[key]
		var/datum/sprite_accessory/part = catalog?[profile.features[key]]
		if(!part || part.locked || part.ignore || !part.is_allowed_for(target.ckey) || part.name == "None")
			features[key] = "None"
			continue
		features[key] = part.name
		var/color_part = part.mutant_part_string || key
		if(color_part == "tailwag")
			color_part = "tail"
		for(var/channel in color_channels)
			var/color_key = "[color_part]_[channel]"
			var/color_value = profile.features[color_key]
			features[color_key] = advanced && istext(color_value) && length(color_value) ? sanitize_hexcolor(color_value, 6) : features[color_channels[channel]]
	var/list/markings = list()
	for(var/list/entry in profile.features["mam_body_markings"])
		if(length(entry) < 3)
			continue
		var/datum/sprite_accessory/marking = GLOB.mam_body_markings_list[entry[2]]
		if(marking && !marking.locked && !marking.ignore && marking.is_allowed_for(target.ckey))
			markings += list(deepCopyList(entry))
	features["mam_body_markings"] = markings
	target.dna.update_dna_identity()
	target.icon_render_key = null
	target.update_body()
	target.update_hair()
	target.update_body_parts()
	target.name = target.get_visible_name()

/datum/status_effect/slime_transformed
	id = "slime_transformed"
	alert_type = null
	tick_interval = -1
	var/original_name

/datum/status_effect/slime_transformed/on_apply()
	. = ..()
	if(.)
		original_name = owner.real_name
		RegisterSignal(owner, COMSIG_PARENT_EXAMINE, PROC_REF(examine_form))

/datum/status_effect/slime_transformed/proc/examine_form(mob/living/carbon/human/target, mob/viewer, list/lines, anonymous)
	SIGNAL_HANDLER
	if(!anonymous && original_name != target.real_name && !target.examine_identity_hidden(viewer))
		lines += span_warning("Облик изменён слаймом. Прежнее имя — [html_encode(original_name)].")
