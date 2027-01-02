/obj/machinery/computer/objective
	name = "консоль заданий"
	desc = "Консоль, которая загружает список свежих заданий от Центрального Командования."
	icon_screen = "bounty"
	icon_keyboard = "tech_key"
	light_color = LIGHT_COLOR_ORANGE
	req_access = list( )

/obj/machinery/computer/objective/Initialize(mapload, obj/item/circuitboard/C)
	. = ..()
	GLOB.objective_computers += src

/obj/machinery/computer/objective/Destroy()
	GLOB.objective_computers -= src
	. = ..()

/obj/machinery/computer/objective/ui_state(mob/user)
	return GLOB.default_state

/obj/machinery/computer/objective/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Objective")
		ui.open()

/obj/machinery/computer/objective/ui_data(mob/user)
	return list(
		"completions" = SSorbits.expedition_completions,
		"pending_rewards" = length(SSorbits.pending_expedition_rewards),
	)

/obj/machinery/computer/objective/ui_static_data(mob/user)
	var/list/data = list()
	data["contract_limit"] = SSorbits.max_contracts_per_tier
	data["difficulties"] = list()
	for(var/datum/expedition_difficulty/difficulty as anything in SSorbits.expedition_difficulties)
		data["difficulties"] += list(list(
			"level" = difficulty.level,
			"title" = difficulty.title,
			"required_completions" = difficulty.required_completions,
			"completions" = difficulty.completions,
			"unlocked" = difficulty.is_unlocked(),
			"enemy_counts" = difficulty.enemy_counts,
			"reward" = difficulty.reward_description,
			"bonus_description" = difficulty.bonus_description,
		))
	data["possible_objectives"] = list()
	for(var/datum/orbital_objective/objective as anything in SSorbits.possible_objectives)
		data["possible_objectives"] += list(objective.ui_details())
	data["active_objectives"] = list()
	for(var/datum/orbital_objective/objective as anything in SSorbits.active_objectives)
		data["active_objectives"] += list(objective.ui_details())
	return data

/datum/orbital_objective/proc/ui_details()
	var/datum/expedition_difficulty/difficulty = SSorbits.expedition_difficulties[difficulty_level]
	var/list/cards = list()
	for(var/department_id in reward_cards)
		var/list/details = difficulty.department_details[department_id]
		cards += list(list("id" = department_id, "title" = details["title"], "icon" = details["icon"]))
	var/list/selected_department = difficulty.department_details[reward_department]
	var/datum/space_level/mission_level
	if(LAZYLEN(linked_beacon?.linked_z_level))
		mission_level = linked_beacon.linked_z_level[1]
	return list(
		"name" = name,
		"id" = id,
		"mission_type" = mission_type,
		"mission_icon" = mission_icon,
		"is_active" = (src in SSorbits.active_objectives),
		"is_generated" = !!objective_z_level,
		"is_generating" = mission_level?.generating,
		"beacon_name" = linked_beacon?.name,
		"station_name" = station_name,
		"difficulty_level" = difficulty_level,
		"signal_type" = planned_generator?.signal_name || "Неопознанный сигнал",
		"signal_theme" = replacetext("[planned_generator?.type]", "/datum/generator_settings/", ""),
		"target_count" = target_count,
		"target_description" = target_description,
		"description" = get_text(),
		"spawned_enemy_counts" = spawned_enemy_counts,
		"enemy_profiles" = planned_generator?.expedition_compositions,
		"planet_biome" = planned_biome?.biome_id,
		"biome_name" = planned_biome?.display_name,
		"reward_cards" = cards,
		"reward_department" = reward_department,
		"reward_department_title" = LAZYACCESS(selected_department, "title"),
	)

/obj/machinery/computer/objective/ui_act(action, params)
	. = ..()
	if(.)
		return
	if(!allowed(usr))
		to_chat(usr, span_warning("Доступ запрещён."))
		return
	if(action != "assign" && action != "remove" && action != "select_reward")
		return
	var/objective_id = params["id"]
	if(!isnum(objective_id) || objective_id < 0 || objective_id != round(objective_id))
		return
	for(var/datum/orbital_objective/objective as anything in SSorbits.possible_objectives + SSorbits.active_objectives)
		if(objective.id != objective_id)
			continue
		if(action == "assign")
			say(SSorbits.assign_objective(src, objective, params["difficulty"]))
		else if(action == "select_reward")
			say(SSorbits.select_objective_reward(src, objective, params["department"]))
		else
			// Отмена посреди спящего генератора оставила бы его с удалённым заданием.
			if(LAZYLEN(objective.linked_beacon?.linked_z_level))
				var/datum/space_level/mission_level = objective.linked_beacon.linked_z_level[1]
				if(mission_level.generating)
					say("Сектор ещё формируется. Дождитесь завершения генерации перед отменой контракта.")
					return TRUE
			objective.remove_objective()
		return TRUE
