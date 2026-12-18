/datum/antagonist/heretic
	name = "Еретик"
	roundend_category = "Heretics"
	antagpanel_category = "Heretic"
	antag_moodlet = /datum/mood_event/heretics
	job_rank = ROLE_HERETIC
	antag_hud_type = ANTAG_HUD_HERETIC
	antag_hud_name = "heretic"
	threat = 10
	var/give_equipment = TRUE
	var/simulated = FALSE
	var/list/researched_knowledge = list()
	var/total_sacrifices = 0
	var/list/sac_targetted = list()		//Which targets did living hearts give them, but they did not sac?
	var/list/actually_sacced = list()	//Which targets did they actually sac?
	var/ascended = FALSE
	var/knowledge_points = HERETIC_STARTING_KNOWLEDGE
	var/side_knowledge_points = HERETIC_STARTING_SIDE_KNOWLEDGE
	var/selected_path
	var/path_stage = 0
	var/role_removed = FALSE
	var/mob/living/innate_body
	var/list/summon_items = list()
	var/datum/weakref/personal_codex

	reminded_times_left = 2 // BLUEMOON ADD

/datum/antagonist/heretic/admin_add(datum/mind/new_owner,mob/admin)
	warn_admin_about_heretic_count(admin)
	give_equipment = TRUE
	new_owner.add_antag_datum(src)
	message_admins("[key_name_admin(admin)] has heresized [key_name_admin(new_owner)].")
	log_admin("[key_name(admin)] has heresized [key_name(new_owner)].")

/datum/antagonist/heretic/greet()
	owner.current.playsound_local(get_turf(owner.current), 'sound/ambience/antag/ecult_op.ogg', 100, FALSE, pressure_affected = FALSE)
	to_chat(owner, span_eldritch_big("Вы — еретик!"))
	to_chat(owner, span_eldritch("Кнопка «Призвать кодекс» кладёт книгу в руку, Z открывает её. Выберите путь: сменить его можно один раз, в первые [DisplayTimeText(HERETIC_PATH_RESET_WINDOW)] после выбора и до первой жертвы. Первые шаги по порядку - в кодексе, глава «Помощь», раздел «Начало»."))
	to_chat(owner, span_notice("Не хотите играть еретиком? В первые [DisplayTimeText(HERETIC_ROLE_ABANDON_WINDOW)] и до первой жертвы от роли можно отказаться в кодексе, глава «Помощь», раздел «Начало»."))
	var/hotkey_help = html_encode(format_ability_hotkey_help(owner.current.client?.prefs))
	to_chat(owner, span_notice(hotkey_help))
	to_chat(owner, span_notice("Мансус защищает еретиков и их слуг от боевой магии друг друга независимо от наличия кодекса. Обычный физический урон эта защита не останавливает, а на полигоне её снимает дуэль. Еретики и их слуги не подходят для подношений. Чужое вознесение не закрывает ваш путь к вознесению."))
	to_chat(owner, span_notice("На старте у вас [HERETIC_STARTING_KNOWLEDGE] очка знаний для развития пути и [HERETIC_STARTING_SIDE_KNOWLEDGE] побочных — для общих знаний и улучшений. Побочных очков хватает на рецепты мантии и глаз после первой платной ступени. Каждый разлом доступен каждому еретику отдельно: чужое исследование не забирает ваши очки."))
	to_chat(owner, span_notice("Начальное число разломов на станции: [HERETIC_INFLUENCE_INITIAL_COUNT]. Затем появляется ещё один каждые [DisplayTimeText(HERETIC_INFLUENCE_INTERVAL)]. Лимит исследований за раунд: [HERETIC_INFLUENCE_LIMIT]. Чередуйте поиск с охотой: живое сердце назначает и отслеживает цель. Охоте годятся только согласные на неё: у их ног слева синее кольцо (только живым), оранжевый прицел или красный круг.Обезвредьте её: свяжите наручниками, оглушите или сбейте с ног. Цель в крите принимается без наручников. Коснитесь её живым сердцем, и круг проступит прямо под телом, или положите сердце рядом с ней на руне и начните Обряд возвращения. Круг удержит жертву на время 8-секундного канала; после Мансуса она вернётся живой, а вы получите два очка знаний и одно побочное. Труп назначенной цели, согласной быть целью убийства, тоже засчитывается, но даёт только одно очко знаний и остаётся на месте. Каждая душа принимается только один раз. У каждого пути есть своё дело вне боя: оно описано в кодексе, даёт очки знаний и пополняет запас силы."))
	owner.announce_objectives()

/datum/antagonist/heretic/on_gain()
	var/mob/living/current = owner.current
	role_gained_at = world.time
	owner.teach_crafting_recipe(/datum/crafting_recipe/heretic/codex)
	owner.special_role = ROLE_HERETIC
	if(ishuman(current))
		forge_primary_objectives()
		for(var/knowledge_type in GLOB.heretic_start_knowledge)
			gain_knowledge(knowledge_type)
	current.log_message("has been converted to the cult of the forgotten ones!", LOG_ATTACK, color="#960000")
	if(!simulated)
		GLOB.reality_smash_track.AddMind(owner)
	START_PROCESSING(SSprocessing,src)
	if(give_equipment)
		equip_cultist()
	return ..()

/datum/antagonist/heretic/on_removal()
	clear_heretic()
	return ..()

/datum/antagonist/heretic/Destroy()
	clear_heretic()
	for(var/knowledge_type in researched_knowledge)
		qdel(researched_knowledge[knowledge_type])
	researched_knowledge.Cut()
	QDEL_NULL(deed)
	QDEL_LIST(objectives)
	return ..()

/datum/antagonist/heretic/proc/clear_heretic()
	if(role_removed)
		return
	role_removed = TRUE
	clear_combat_resource_alert()
	clear_evolution()
	if(innate_body)
		remove_innate_effects(innate_body)
	STOP_PROCESSING(SSprocessing, src)
	if(owner)
		if(!simulated)
			GLOB.reality_smash_track.RemoveMind(owner)
		if(owner.special_role == ROLE_HERETIC)
			owner.special_role = null
	drop_subpath(owner?.current)
	for(var/knowledge_type in researched_knowledge)
		var/datum/eldritch_knowledge/knowledge = researched_knowledge[knowledge_type]
		knowledge.on_lose(owner?.current)
	QDEL_LIST(summon_items)
	qdel(personal_codex?.resolve())
	personal_codex = null
	for(var/obj/item/living_heart/heart as anything in GLOB.living_heart_cache.Copy())
		if(heart.owner_mind == owner)
			qdel(heart)
	var/obj/item/injector = starter_essence?.resolve()
	if(injector && owner?.current && (injector in owner.current.GetAllContents()))
		qdel(injector)
	starter_essence = null
	clear_hunt()
	QDEL_NULL(pocket)
	if(!silent && owner?.current)
		to_chat(owner.current, span_userdanger("Запретные знания покидают ваш разум."))

/datum/antagonist/heretic/on_body_transfer(mob/living/old_body, mob/living/new_body)
	for(var/knowledge_type in researched_knowledge)
		var/datum/eldritch_knowledge/knowledge = researched_knowledge[knowledge_type]
		knowledge.on_body_lose(old_body)
		knowledge.innate?.unbind()
	var/datum/heretic_subpath/chosen = subpath_datum()
	chosen?.on_body_lose(src, old_body)
	. = ..()
	for(var/knowledge_type in researched_knowledge)
		var/datum/eldritch_knowledge/knowledge = researched_knowledge[knowledge_type]
		knowledge.on_body_gain(new_body)
		knowledge.bind_innate(new_body)
	chosen?.on_body_gain(src, new_body)
	update_combat_resource_alert(FALSE, new_body)

/datum/antagonist/heretic/proc/equip_cultist()
	var/mob/living/carbon/H = owner.current
	if(!istype(H))
		return
	
	var/static/list/sm_items = list(
		/obj/item/living_heart,
		/obj/item/forbidden_book,
	)

	// Да, спавн в null, ничего не перепутано
	for(var/path in sm_items)
		var/obj/item/existing = (locate(path) in summon_items) || (locate(path) in H.GetAllContents(path))
		if(existing)
			if(istype(existing, /obj/item/forbidden_book) && !personal_codex?.resolve())
				personal_codex = WEAKREF(existing)
			continue
		var/obj/item/item = new path(null)
		if(istype(item, /obj/item/living_heart))
			var/obj/item/living_heart/heart = item
			heart.bind(owner)
		else if(istype(item, /obj/item/forbidden_book))
			personal_codex = WEAKREF(item)
		summon_items += item
	give_starter_essence(H)

/datum/antagonist/heretic/proc/ecult_give_item(obj/item/item_path, mob/living/carbon/human/H)
	var/static/list/slots = list(
		"рюкзак" = ITEM_SLOT_BACKPACK,
		"левый карман" = ITEM_SLOT_LPOCKET,
		"правый карман" = ITEM_SLOT_RPOCKET
	)

	var/T = new item_path(H)
	var/item_name = initial(item_path.name)
	var/where = H.equip_in_one_of_slots(T, slots, qdel_on_fail = TRUE, critical = TRUE)
	if(!where)
		to_chat(H, "<span class='userdanger'>Не удалось выдать [item_name]. Обратитесь к администратору через F1.</span>")
		return null
	else
		to_chat(H, "<span class='danger'>Вы получаете [item_name]. Место: [where].</span>")
		if(where == "рюкзак")
			SEND_SIGNAL(H.back, COMSIG_TRY_STORAGE_SHOW, H)
		return T

/datum/antagonist/heretic/process()
	if(role_removed || !owner?.current || owner.current.stat == DEAD)
		return

	for(var/X in researched_knowledge)
		var/datum/eldritch_knowledge/EK = researched_knowledge[X]
		EK.on_life(owner.current)
		EK.innate?.tick()

/datum/antagonist/heretic/proc/on_death(mob/living/dying_body)
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(handle_death), dying_body)

/datum/antagonist/heretic/proc/handle_death(mob/living/dying_body)
	if(QDELETED(src) || QDELETED(dying_body))
		return
	for(var/knowledge_type in researched_knowledge.Copy())
		var/datum/eldritch_knowledge/knowledge = researched_knowledge[knowledge_type]
		if(QDELETED(src) || QDELETED(dying_body))
			return
		if(!QDELETED(knowledge))
			knowledge.on_death(dying_body)

/// Returns the heretic's codex whether it is carried or hidden via Summon Codex.
/datum/antagonist/heretic/proc/get_forbidden_book()
	var/mob/living/owner_mob = owner?.current
	if(owner_mob)
		for(var/obj/item/forbidden_book/FB in owner_mob.GetAllContents(/obj/item/forbidden_book))
			return FB
	for(var/obj/item/I in summon_items)
		if(istype(I, /obj/item/forbidden_book))
			return I
	return null

// needs to be refactored to base /datum/antagonist sometime..
/datum/antagonist/heretic/proc/add_objective(datum/objective/O)
	objectives += O

/datum/antagonist/heretic/proc/forge_single_objective(datum/antagonist/heretic/heretic)
	var/datum/objective/protect/protection_objective = new
	protection_objective.owner = heretic.owner
	heretic.add_objective(protection_objective)
	protection_objective.find_target()

/datum/antagonist/heretic/proc/forge_primary_objectives()
	var/datum/objective/sacrifice_ecult/SE = new
	SE.owner = owner
	SE.update_explanation_text()
	objectives += SE
	var/datum/objective/ascend_ecult/ascension = new
	ascension.owner = owner
	ascension.update_explanation_text()
	objectives += ascension

/datum/antagonist/heretic/apply_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/current = mob_override || owner?.current
	if(!current || innate_body == current)
		return
	if(innate_body)
		remove_innate_effects(innate_body)
	innate_body = current
	add_antag_hud(antag_hud_type, antag_hud_name, current)
	var/datum/atom_hud/opt_in_hud = GLOB.huds[DATA_HUD_ANTAG_OPT_IN]
	opt_in_hud.add_hud_to(current)
	handle_clown_mutation(current, "Знания Мансуса помогают преодолеть клоунскую неуклюжесть.")
	current.faction |= "heretics"
	RegisterSignal(current, COMSIG_MOB_DEATH, PROC_REF(on_death))
	RegisterSignal(current, COMSIG_PARENT_QDELETING, PROC_REF(on_innate_body_deleted))
	RegisterSignal(current, COMSIG_HUMAN_MELEE_UNARMED_ATTACK, PROC_REF(on_unarmed_attack))
	RegisterSignal(current, COMSIG_MOB_ITEM_AFTERATTACK, PROC_REF(on_item_afterattack))
	update_combat_resource_alert(FALSE, current)
	update_codex_alert(current)
	heretic_lead_refresh_patina(current)

/datum/antagonist/heretic/remove_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/current = mob_override || innate_body
	if(!current || current != innate_body)
		return
	innate_body = null
	clear_combat_resource_alert(current)
	clear_codex_alert(current)
	remove_antag_hud(antag_hud_type, current)
	var/datum/atom_hud/opt_in_hud = GLOB.huds[DATA_HUD_ANTAG_OPT_IN]
	opt_in_hud.remove_hud_from(current)
	if(owner)
		handle_clown_mutation(current, removing = FALSE)
	current.faction -= "heretics"
	UnregisterSignal(current, list(COMSIG_MOB_DEATH, COMSIG_PARENT_QDELETING, COMSIG_HUMAN_MELEE_UNARMED_ATTACK, COMSIG_MOB_ITEM_AFTERATTACK))
	heretic_lead_refresh_patina_later(current)

/datum/antagonist/heretic/proc/on_innate_body_deleted(mob/living/source)
	SIGNAL_HANDLER
	remove_innate_effects(source)

/datum/antagonist/heretic/proc/on_unarmed_attack(mob/living/source, atom/target)
	SIGNAL_HANDLER
	var/obj/effect/reality_smash/rift = heretic_rift_at(target, source)
	rift?.touch_by(source)

/// Кодекс и хватка исследуют разлом сами, остальные предметы в руке не должны глушить касание.
/datum/antagonist/heretic/proc/on_item_afterattack(mob/living/source, atom/target, mob/user, proximity_flag, click_parameters)
	SIGNAL_HANDLER
	if(!proximity_flag)
		return
	var/obj/item/held = source.get_active_held_item()
	if(istype(held, /obj/item/forbidden_book) || istype(held, /obj/item/melee/touch_attack))
		return
	var/obj/effect/reality_smash/rift = heretic_rift_at(target, source)
	rift?.touch_by(source)

/datum/antagonist/heretic/get_admin_commands()
	. = ..()
	.["Equip"] = CALLBACK(src,PROC_REF(equip_cultist))
	.["Сбросить путь"] = CALLBACK(src, PROC_REF(admin_reset_path))

/datum/antagonist/heretic/roundend_report()
	var/list/parts = list()

	var/cultiewin = TRUE

	parts += printplayer(owner)
	parts += "<b>Душ принято:</b> [total_sacrifices]"
	var/datum/heretic_path/path = GLOB.heretic_paths[selected_path]
	parts += "<b>Путь:</b> [path ? path.name : "не выбран"]. <b>Очков знаний осталось:</b> [knowledge_points], побочных: [side_knowledge_points]"
	if(deed)
		parts += "<b>Дело пути:</b> [deed.name], ступень [deed.tier] из [length(deed.tier_goals)]"

	if(length(objectives))
		var/count = 1
		for(var/o in objectives)
			var/datum/objective/objective = o
			if(objective.check_completion())
				parts += "<b>Цель #[count]</b>: [objective.explanation_text] <span class='greentext'>Выполнена!</span>"
			else if(istype(objective, /datum/objective/ascend_ecult))
				parts += "<b>Цель #[count]</b>: [objective.explanation_text] Не выполнена."
			else
				parts += "<b>Цель #[count]</b>: [objective.explanation_text] <span class='redtext'>Провалена.</span>"
				cultiewin = FALSE
			count++
	if(ascended)
		parts += "<span class='greentext big'>ЕРЕТИК СОВЕРШИЛ ВОЗНЕСЕНИЕ!</span>"
	else
		if(cultiewin)
			parts += "<span class='greentext'>Еретик успешен!</span>"
		else
			parts += "<span class='redtext'>Еретик потерпел неудачу.</span>"

	parts += "<b>Исследованные знания:</b> "

	var/list/knowledge_message = list()
	var/list/knowledge = get_all_knowledge()
	for(var/X in knowledge)
		var/datum/eldritch_knowledge/EK = knowledge[X]
		knowledge_message += "[EK.name]"
	parts += knowledge_message.Join(", ")

	parts += "<b>Цели, назначенные живым сердцем, но не принесённые в жертву:</b>"
	if(!sac_targetted.len)
		parts += "Отсутствуют."
	else
		var/list/target_names = list()
		for(var/target_ref in sac_targetted)
			target_names += sac_targetted[target_ref]
		parts += target_names.Join(", ")
	parts += "<b>Совершённые жертвоприношения:</b>"
	if(!actually_sacced.len)
		parts += "<span class='redtext'>Отсутствуют!</span>"
	else
		parts += actually_sacced.Join(",")

	return parts.Join("<br>")
////////////////
// Knowledge //
////////////////

/datum/antagonist/heretic/proc/gain_knowledge(datum/eldritch_knowledge/EK)
	if(!ispath(EK, /datum/eldritch_knowledge) || get_knowledge(EK))
		return FALSE
	var/datum/eldritch_knowledge/initialized_knowledge = new EK
	researched_knowledge[initialized_knowledge.type] = initialized_knowledge
	initialized_knowledge.combat_resource_owner = WEAKREF(src)
	initialized_knowledge.on_gain(owner?.current)
	refresh_subpath_power()
	update_combat_resource_alert()
	return TRUE

/datum/antagonist/heretic/proc/get_knowledge(wanted)
	return researched_knowledge[wanted]

/datum/antagonist/heretic/proc/get_all_knowledge()
	return researched_knowledge

/datum/antagonist/heretic/threat()
	. = ..()
	for(var/X in researched_knowledge)
		var/datum/eldritch_knowledge/EK = researched_knowledge[X]
		. += EK.cost
	if(ascended)
		. += 20

/datum/antagonist/heretic/antag_panel()
	var/list/parts = list()
	parts += ..()
	var/datum/heretic_path/path = GLOB.heretic_paths[selected_path]
	var/datum/heretic_subpath/chosen = subpath_datum()
	parts += "<b>Путь:</b> [path ? path.name : "не выбран"][chosen ? ", [path.subpath_title]: [chosen.name]" : ""]"
	parts += "<b>Текущие цели живого сердца:</b>"
	if(!hunt_target)
		parts += "Отсутствует."
	else
		parts += hunt_target.current?.real_name || hunt_target.name
	parts += "<b>Принесённые в жертву цели:</b>"
	if(!actually_sacced.len)
		parts += "Отсутствует."
	else
		parts += actually_sacced.Join(",")

	return (parts.Join("<br>") + "<br>")

////////////////
// Objectives //
////////////////

/// Панель антагов показывает поле completed, а не check_completion().
/datum/antagonist/heretic/proc/refresh_objective_completion()
	for(var/datum/objective/objective as anything in objectives)
		if(istype(objective, /datum/objective/sacrifice_ecult) || istype(objective, /datum/objective/ascend_ecult))
			objective.completed = objective.check_completion()

/datum/objective/sacrifice_ecult
	name = "Жертвоприношения"
	target_amount = HERETIC_ASCENSION_SACRIFICES

/datum/objective/sacrifice_ecult/update_explanation_text()
	. = ..()
	explanation_text = "Принесите в жертву [target_amount] разных назначенных душ: на руне трансмутации или касанием живого сердца. Живая цель в крите, без сознания, в наручниках, оглушённая или сбитая с ног даёт 2 очка знаний и 1 побочное, а затем возвращается из Мансуса. Труп назначенной цели засчитывается, только если она согласна быть целью убийства, и даёт лишь 1 очко знаний."

/datum/objective/sacrifice_ecult/check_completion()
	if(!owner)
		return FALSE
	var/datum/antagonist/heretic/cultie = owner.has_antag_datum(/datum/antagonist/heretic)
	if(!cultie)
		return FALSE
	return cultie.total_sacrifices >= target_amount

/datum/objective/ascend_ecult
	name = "Вознесение"

/datum/objective/ascend_ecult/update_explanation_text()
	. = ..()
	explanation_text = "Дополнительная цель: вознеситесь. Принесите [HERETIC_ASCENSION_SACRIFICES] назначенных душ, изучите финал своего пути и завершите обряд с [HERETIC_ASCENSION_BODIES] трупами членов экипажа. Для успеха достаточно выполнить основные цели."

/datum/objective/ascend_ecult/check_completion()
	var/datum/antagonist/heretic/heretic = owner?.has_antag_datum(/datum/antagonist/heretic)
	return heretic?.ascended || completed
