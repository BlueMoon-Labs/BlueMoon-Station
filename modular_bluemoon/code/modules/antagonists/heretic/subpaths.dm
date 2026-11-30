/// Развилки старых путей: id пути -> варианты по order.
GLOBAL_LIST_INIT(heretic_subpaths, init_heretic_subpaths())

/proc/init_heretic_subpaths()
	var/list/by_path = list()
	for(var/datum/heretic_subpath/subpath_type as anything in subtypesof(/datum/heretic_subpath))
		if(!initial(subpath_type.id))
			continue
		var/datum/heretic_subpath/option = new subpath_type
		var/list/options = by_path[option.path_id]
		if(!options)
			options = list()
			by_path[option.path_id] = options
		var/index = 1
		while(index <= length(options))
			var/datum/heretic_subpath/placed = options[index]
			if(placed.order > option.order)
				break
			index++
		options.Insert(index, option)
	return by_path

/proc/heretic_subpath_datum(id)
	RETURN_TYPE(/datum/heretic_subpath)
	if(!id)
		return null
	for(var/path_id in GLOB.heretic_subpaths)
		for(var/datum/heretic_subpath/option as anything in GLOB.heretic_subpaths[path_id])
			if(option.id == id)
				return option
	return null

/// Id выбранного варианта развилки у еретика в этом теле или null.
/proc/heretic_subpath_of(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	return heretic?.subpath

/// Вариант развилки старого пути: выбирается один раз на ступени subpath_knowledge и держится до сброса пути. Датум один на раунд для всех еретиков - своё состояние вариант держит в знаниях или роли.
/datum/heretic_subpath
	var/id
	/// id пути из GLOB.heretic_paths.
	var/path_id
	var/order = 0
	var/name
	/// Подпись варианта в радиальном меню выбора.
	var/choice_text
	var/choice_state
	/// Что теперь умеет еретик, ему одному при выборе.
	var/chosen_text
	var/choose_sound
	var/codex_text

/// Вариант выбран; user - тело, в котором его выбрали.
/datum/heretic_subpath/proc/on_chosen(datum/antagonist/heretic/heretic, mob/living/user)
	return

/// Вариант снят сбросом пути или потерей роли; body может быть null.
/datum/heretic_subpath/proc/on_lost(datum/antagonist/heretic/heretic, mob/living/body)
	return

/datum/heretic_subpath/proc/on_body_gain(datum/antagonist/heretic/heretic, mob/living/body)
	return

/datum/heretic_subpath/proc/on_body_lose(datum/antagonist/heretic/heretic, mob/living/body)
	return

/datum/heretic_path
	/// Знание ступени, на которой открывается развилка; null - развилки нет.
	var/subpath_knowledge
	var/subpath_title
	/// Имя кнопки выбора.
	var/subpath_button
	var/subpath_choose_state

/datum/heretic_path/proc/subpath_options()
	return GLOB.heretic_subpaths[id] || list()

/datum/heretic_path/proc/subpath_codex_data()
	if(!subpath_knowledge)
		return null
	var/datum/eldritch_knowledge/stage = subpath_knowledge
	var/list/options = list()
	for(var/datum/heretic_subpath/option as anything in subpath_options())
		options += list(list("id" = option.id, "name" = option.name, "text" = option.codex_text))
	return list(
		"title" = subpath_title,
		"button" = subpath_button,
		"stage_id" = "[subpath_knowledge]",
		"stage_name" = initial(stage.name),
		"stage" = knowledge.Find(subpath_knowledge),
		"options" = options,
	)

/datum/antagonist/heretic
	/// Id выбранного варианта развилки пути или null.
	var/subpath
	var/obj/effect/proc_holder/spell/self/heretic_subpath_choice/subpath_power

/datum/antagonist/heretic/proc/subpath_is(id)
	return !isnull(subpath) && subpath == id

/datum/antagonist/heretic/proc/subpath_datum()
	RETURN_TYPE(/datum/heretic_subpath)
	return heretic_subpath_datum(subpath)

/datum/antagonist/heretic/proc/subpath_path()
	RETURN_TYPE(/datum/heretic_path)
	var/datum/heretic_path/path = GLOB.heretic_paths[selected_path]
	return path?.subpath_knowledge ? path : null

/datum/antagonist/heretic/proc/subpath_block_reason(mob/living/user)
	if(role_removed || !user || user.mind != owner || IS_HERETIC(user) != src)
		return "Способность недоступна вашему пути или текущему телу."
	var/datum/heretic_path/path = subpath_path()
	if(!path)
		return "У вашего пути нет такой развилки."
	var/datum/heretic_subpath/chosen = subpath_datum()
	if(chosen)
		return "[path.subpath_title]: уже выбрано «[chosen.name]», сменить можно только сбросом пути."
	if(!get_knowledge(path.subpath_knowledge))
		var/datum/eldritch_knowledge/stage = path.subpath_knowledge
		return "[path.subpath_title] открывается со ступенью «[initial(stage.name)]»."
	if(heretic_incapacitated(user, TRUE))
		return "Вы не можете действовать: дождитесь окончания оглушения или освободитесь."
	return null

/// Радиальное меню, затем подтверждение; null - выбрано, иначе причина отказа.
/datum/antagonist/heretic/proc/open_subpath_menu(mob/living/user)
	var/reason = subpath_block_reason(user)
	if(reason)
		return reason
	var/datum/heretic_path/path = subpath_path()
	var/list/choices = list()
	var/list/ids = list()
	for(var/datum/heretic_subpath/option as anything in path.subpath_options())
		choices[option.choice_text] = image(icon = HERETIC_SUBPATH_ICON, icon_state = option.choice_state)
		ids[option.choice_text] = option.id
	var/choice = show_radial_menu(user, user, choices, tooltips = TRUE)
	var/datum/heretic_subpath/picked = choice ? heretic_subpath_datum(ids[choice]) : null
	if(!picked || tgui_alert(user, "«[picked.name]» выбирается один раз: сменить выбор можно только сбросом пути. Выбрать?", path.subpath_title, list("Выбрать", "Подумать")) != "Выбрать")
		return "[path.subpath_title] не выбрано: кнопка «[path.subpath_button]» подождёт."
	return choose_subpath(user, picked.id)

/// Один выбор на раунд; null - выбрано, иначе причина отказа.
/datum/antagonist/heretic/proc/choose_subpath(mob/living/user, id)
	var/reason = subpath_block_reason(user)
	if(reason)
		return reason
	var/datum/heretic_path/path = subpath_path()
	var/datum/heretic_subpath/chosen = heretic_subpath_datum(id)
	if(!chosen || chosen.path_id != path.id)
		return "Такого варианта у вашего пути нет."
	subpath = chosen.id
	refresh_subpath_power()
	chosen.on_chosen(src, user)
	if(chosen.choose_sound)
		playsound(user, chosen.choose_sound, 50, TRUE, SILENCED_SOUND_EXTRARANGE)
	user.visible_message(span_notice("[user] на миг замирает, будто к чему-то прислушивается."), span_eldritch(chosen.chosen_text), vision_distance = COMBAT_MESSAGE_RANGE)
	log_game("[key_name(user)] выбирает «[chosen.name]» ([chosen.id]) на развилке пути [path.id] в [AREACOORD(user)].")
	var/datum/eldritch_knowledge/base_knowledge = get_knowledge(path.knowledge[1])
	base_knowledge?.lesson_event("subpath", user, chosen.id)
	heretic_path_lesson_notice(user, lowertext(path.id))
	update_combat_resource_alert(FALSE, user)
	refresh_book_ui()
	return null

/// Кнопка выбора есть, пока ступень развилки изучена, а вариант не выбран.
/datum/antagonist/heretic/proc/refresh_subpath_power()
	var/datum/heretic_path/path = subpath_path()
	if(role_removed || !owner || !path || subpath || !get_knowledge(path.subpath_knowledge))
		QDEL_NULL(subpath_power)
		return
	if(!QDELETED(subpath_power))
		return
	subpath_power = new(null, path)
	owner.AddSpell(subpath_power)

/// Снимает выбранный вариант и кнопку: сброс пути и потеря роли.
/datum/antagonist/heretic/proc/drop_subpath(mob/living/body)
	var/datum/heretic_subpath/chosen = subpath_datum()
	subpath = null
	QDEL_NULL(subpath_power)
	if(chosen)
		chosen.on_lost(src, body)
		log_game("[key_name(owner)] теряет вариант развилки «[chosen.name]» ([chosen.id]).")

/// Строка развилки для кодекса; пусто до ступени.
/datum/antagonist/heretic/proc/subpath_state()
	var/datum/heretic_path/path = subpath_path()
	if(!path)
		return ""
	var/datum/heretic_subpath/chosen = subpath_datum()
	if(chosen)
		return "[path.subpath_title]: [chosen.name]."
	if(!get_knowledge(path.subpath_knowledge))
		return ""
	return "[path.subpath_title] ещё не выбрано: кнопка «[path.subpath_button]»."

/datum/eldritch_knowledge/proc/subpath_is(id)
	var/datum/antagonist/heretic/heretic = combat_resource_owner?.resolve()
	return !QDELETED(heretic) && !heretic.role_removed && heretic.get_knowledge(type) == src && heretic.subpath_is(id)

/obj/effect/proc_holder/spell/self/heretic_subpath_choice
	name = "Выбрать развилку"
	clothes_req = FALSE
	invocation_type = "none"
	heretic_stun_check = TRUE
	usable_while_grabbed = TRUE
	charge_max = 1 SECONDS
	action_icon = HERETIC_SUBPATH_ICON
	action_icon_state = "ash_sub_choose"
	action_background_icon_state = "bg_ecult"

/obj/effect/proc_holder/spell/self/heretic_subpath_choice/Initialize(mapload, datum/heretic_path/path)
	if(path?.subpath_knowledge)
		name = path.subpath_button
		action_icon_state = path.subpath_choose_state
		var/list/names = list()
		var/list/texts = list()
		for(var/datum/heretic_subpath/option as anything in path.subpath_options())
			names += option.name
			texts += option.choice_text + "."
		desc = "[path.subpath_title]: выбор один на раунд, сменить его можно только сбросом пути. [jointext(texts, " ")]"
		summary = "Один раз и до сброса пути: [english_list(names, and_text = " или ")]."
	return ..()

/obj/effect/proc_holder/spell/self/heretic_subpath_choice/can_cast(mob/user, skipcharge, silent)
	if(!..())
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/reason = heretic ? heretic.subpath_block_reason(user) : "Способность недоступна вашему пути или текущему телу."
	return heretic_check(user, !reason, silent, reason)

/obj/effect/proc_holder/spell/self/heretic_subpath_choice/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/reason = heretic ? heretic.open_subpath_menu(user) : "Способность недоступна вашему пути или текущему телу."
	if(reason)
		heretic_revert_cast(user, reason)

/datum/heretic_path/ash
	subpath_knowledge = /datum/eldritch_knowledge/mad_mask
	subpath_title = "Пепелище"
	subpath_button = "Выбрать пепелище"
	subpath_choose_state = "ash_sub_choose"

/datum/heretic_path/rust
	subpath_knowledge = /datum/eldritch_knowledge/rust_mark
	subpath_title = "Ржа"
	subpath_button = "Выбрать ржу"
	subpath_choose_state = "rust_sub_choose"

/datum/heretic_path/flesh
	subpath_knowledge = /datum/eldritch_knowledge/summon/raw_prophet
	subpath_title = "Процессия"
	subpath_button = "Выбрать процессию"
	subpath_choose_state = "flesh_sub_choose"

/datum/heretic_path/void
	subpath_knowledge = /datum/eldritch_knowledge/void_mark
	subpath_title = "Стужа"
	subpath_button = "Выбрать стужу"
	subpath_choose_state = "void_sub_choose"

/datum/heretic_path/blade
	subpath_knowledge = /datum/eldritch_knowledge/blade_disarm
	subpath_title = "Школа клинка"
	subpath_button = "Выбрать школу клинка"
	subpath_choose_state = "blade_sub_choose"

/datum/heretic_path/moon
	subpath_knowledge = /datum/eldritch_knowledge/moon_shroud
	subpath_title = "Фаза"
	subpath_button = "Выбрать фазу"
	subpath_choose_state = "moon_sub_choose"

/datum/heretic_path/cosmic
	subpath_knowledge = /datum/eldritch_knowledge/cosmic_expansion
	subpath_title = "Созвездие"
	subpath_button = "Выбрать созвездие"
	subpath_choose_state = "cosmic_sub_choose"

/datum/heretic_path/lock
	subpath_knowledge = /datum/eldritch_knowledge/spell/lock_release
	subpath_title = "Ключ привратника"
	subpath_button = "Выбрать ключ"
	subpath_choose_state = "lock_sub_choose"

/datum/heretic_path/tide
	subpath_knowledge = /datum/eldritch_knowledge/tide_bell
	subpath_title = "Течение"
	subpath_button = "Выбрать течение"
	subpath_choose_state = "tide_sub_choose"

/datum/heretic_path/glass
	subpath_knowledge = /datum/eldritch_knowledge/glass_temper
	subpath_title = "Огранка"
	subpath_button = "Выбрать огранку"
	subpath_choose_state = "glass_sub_choose"

/datum/heretic_path/blood
	subpath_knowledge = /datum/eldritch_knowledge/blood_vigor
	subpath_title = "Договор"
	subpath_button = "Выбрать договор"
	subpath_choose_state = "blood_sub_choose"

/datum/heretic_path/echo
	subpath_knowledge = /datum/eldritch_knowledge/spell/echo_voice
	subpath_title = "Партия"
	subpath_button = "Выбрать партию"
	subpath_choose_state = "echo_sub_choose"

/datum/heretic_path/sand
	subpath_knowledge = /datum/eldritch_knowledge/sand_haste
	subpath_title = "Колба"
	subpath_button = "Выбрать колбу"
	subpath_choose_state = "sand_sub_choose"

/datum/heretic_path/wax
	subpath_knowledge = /datum/eldritch_knowledge/wax_temper
	subpath_title = "Фитиль"
	subpath_button = "Выбрать фитиль"
	subpath_choose_state = "wax_sub_choose"

/datum/heretic_path/spirit
	subpath_knowledge = /datum/eldritch_knowledge/spirit_relic
	subpath_title = "Снасть перевозчика"
	subpath_button = "Выбрать снасть"
	subpath_choose_state = "spirit_sub_choose"

/datum/heretic_path/dance
	subpath_knowledge = /datum/eldritch_knowledge/dance_heart
	subpath_title = "Амплуа"
	subpath_button = "Выбрать амплуа"
	subpath_choose_state = "dance_sub_choose"
