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
	data["difficulties"] = list()
	for(var/datum/expedition_difficulty/difficulty as anything in SSorbits.expedition_difficulties)
		data["difficulties"] += list(list(
			"level" = difficulty.level,
			"title" = difficulty.title,
			"required_completions" = difficulty.required_completions,
			"enemy_counts" = difficulty.enemy_counts,
			"reward" = difficulty.reward_description,
			"bonus_chance" = difficulty.bonus_chance,
		))
	data["possible_objectives"] = list()
	for(var/datum/orbital_objective/objective as anything in SSorbits.possible_objectives)
		data["possible_objectives"] += list(objective.ui_details())
	data["selected_objective"] = null
	if(SSorbits.current_objective)
		data["selected_objective"] = SSorbits.current_objective.ui_details()
	return data

/datum/orbital_objective/proc/ui_details()
	return list(
		"name" = name,
		"id" = id,
		"mission_type" = mission_type,
		"difficulty_level" = difficulty_level,
		"signal_type" = planned_generator?.signal_name || "Неопознанный сигнал",
		"target_count" = target_count,
		"target_description" = target_description,
		"description" = get_text(),
		"spawned_enemy_counts" = spawned_enemy_counts,
		"enemy_profiles" = planned_generator?.expedition_compositions,
		"planet_biome" = planned_biome?.biome_id,
		"biome_name" = planned_biome?.display_name,
	)

/obj/machinery/computer/objective/ui_act(action, params)
	. = ..()
	if(.)
		return
	if(!allowed(usr))
		to_chat(usr, span_warning("Доступ запрещён."))
		return
	switch(action)
		if("assign")
			var/obj_id = params["id"]
			var/difficulty_level = params["difficulty"]
			if(!isnum(obj_id) || !isnum(difficulty_level))
				return
			for(var/datum/orbital_objective/objective as anything in SSorbits.possible_objectives)
				if(objective.id == obj_id)
					say(SSorbits.assign_objective(src, objective, difficulty_level))
					return TRUE
		if("remove")
			if(SSorbits.current_objective)
				SSorbits.current_objective.remove_objective()
			return TRUE
		else
			return
