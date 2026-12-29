#define PLANETARY_CONTRACT_CHANCE 50
#define INITIAL_CONTRACTS_PER_TIER 3
#define MAX_CONTRACTS_PER_TIER 6
#define EXPEDITION_REWARD_CARD_COUNT 3

//WHITE-STEEL PORT: subsystem/orbits
//BLUEMOON ADAPTATION: verb localization kept; send_update exists in bluemoon tgui.

PROCESSING_SUBSYSTEM_DEF(orbits)
	name = "Орбиты"
	flags = SS_KEEP_TIMING
	init_order = INIT_ORDER_ORBITS
	priority = FIRE_PRIORITY_ORBITS
	wait = ORBITAL_UPDATE_RATE

	//The primary orbital map.
	var/list/orbital_maps = list()

	var/datum/orbital_map_tgui/orbital_map_tgui = new()

	var/initial_objective_beacons = 3
	var/initial_asteroids = 6

	var/orbits_setup = FALSE

	var/list/datum/orbital_objective/possible_objectives = list()

	var/list/datum/orbital_objective/active_objectives = list()
	// Начальный набор выдаётся один раз при открытии тира, отмена ждёт обычного пополнения.
	var/list/seeded_objective_tiers = list()
	var/max_contracts_per_tier = MAX_CONTRACTS_PER_TIER


	var/list/datum/ruin_event/ruin_events = list()

	var/list/runnable_events

	var/event_probability = 60

	//key = port_id
	//value = orbital shuttle object
	var/list/assoc_shuttles = list()

	//Key = port_id
	//value = world time of next launch
	var/list/interdicted_shuttles = list()

	var/next_objective_time = 0

	//Research disks
	var/list/research_disks = list()

	//WHITE-STEEL PORT: node_id исследовательских дисков, которые уже выпадали.
	//Нужен, чтобы один и тот же диск не генерировался повторно на других миссиях (без дубликатов).
	var/list/generated_research_nodes = list()

	var/list/datum/tgui/open_orbital_maps = list()

	//The station
	var/datum/orbital_object/station_instance

	//Ruin level count
	var/ruin_levels = 0
	// Прогресс общий для Авангарда и сбрасывается с началом новой смены.
	var/expedition_completions = 0
	var/list/datum/expedition_difficulty/expedition_difficulties = list()
	var/list/datum/expedition_reward/pending_expedition_rewards = list()

/datum/controller/subsystem/processing/orbits/Initialize(start_timeofday)
	. = ..()
	setup_event_list()
	expedition_difficulties = list(
		new /datum/expedition_difficulty(),
		new /datum/expedition_difficulty/medium(),
		new /datum/expedition_difficulty/hard(),
		new /datum/expedition_difficulty/extreme(),
	)
	//Create the main orbital map.
	orbital_maps[PRIMARY_ORBITAL_MAP] = new /datum/orbital_map()

/datum/controller/subsystem/processing/orbits/proc/setup_event_list()
	runnable_events = list()
	for(var/ruin_event in subtypesof(/datum/ruin_event))
		var/datum/ruin_event/instanced = new ruin_event()
		runnable_events[instanced] = instanced.probability

/datum/controller/subsystem/processing/orbits/proc/get_event()
	if(!event_probability)
		return null
	// Свой экземпляр на руину: общий держал удалённый маяк в linked_z и делил счётчики тиков
	var/datum/ruin_event/template = pickweight(runnable_events)
	return template ? new template.type : null

/datum/controller/subsystem/processing/orbits/proc/post_load_init()
	for(var/map_key in orbital_maps)
		var/datum/orbital_map/orbital_map = orbital_maps[map_key]
		//WHITE-STEEL PORT: у bluemoon центр карты (phobos) создаётся в
		//SSmapping.InitializeDefaultZLevels. Страховка на случай, если маппинг
		//не создал центр — иначе set_orbitting_around_body(null) и круиз падают.
		if(!orbital_map.center)
			new /datum/orbital_object/z_linked/phobos()
		orbital_map.post_setup()
	orbits_setup = TRUE
	//WHITE-STEEL FIX: пул свободных z-уровней, чтобы при облёте объекты брали уровни из него, а не плодили новые.
	//Засевается в фоне: уровни нужны только при облёте, а засев держал старт раунда (на Layenia до шести минут).
	INVOKE_ASYNC(SSzclear, TYPE_PROC_REF(/datum/controller/subsystem/zclear, seed_initial_pool))
	//Create initial ruins
	for(var/i in 1 to initial_objective_beacons)
		new /datum/orbital_object/z_linked/beacon/ruin()
	//Create asteroid belt
	for(var/i in 1 to initial_asteroids)
		new /datum/orbital_object/z_linked/beacon/ruin/asteroid()
	//Create some derelict station
	//new /datum/orbital_object/z_linked/habitable()
	refresh_objectives(TRUE)
	next_objective_time = world.time + rand(30 SECONDS, 5 MINUTES)

/datum/controller/subsystem/processing/orbits/fire(resumed)
	if(resumed)
		. = ..()
		if(MC_TICK_CHECK)
			return
		//Update UIs
		for(var/datum/tgui/tgui as() in open_orbital_maps)
			tgui?.send_update()
	//Check creating objectives / missions.
	if(orbits_setup && next_objective_time < world.time)
		refresh_objectives()
		next_objective_time = world.time + rand(30 SECONDS, 5 MINUTES)
	// Проверка может завершить или удалить именно этот контракт, не затрагивая остальные.
	for(var/datum/orbital_objective/objective as anything in active_objectives.Copy())
		if(QDELETED(objective) || !objective.reward_department)
			continue
		if(objective.check_failed())
			objective.remove_objective()
		else if(!QDELETED(objective))
			objective.handle_mission_shuttle()
	//Process events
	for(var/datum/ruin_event/ruin_event as() in ruin_events)
		if(!ruin_event.update())
			ruin_events.Remove(ruin_event)
	//Do processing.
	if(!resumed)
		. = ..()
		if(MC_TICK_CHECK)
			return
		//Update UIs
		for(var/datum/tgui/tgui as() in open_orbital_maps)
			tgui?.send_update()

/mob/dead/observer/verb/open_orbit_ui()
	set name = "Show orbit"
	set category = "Ghost"
	SSorbits.orbital_map_tgui.ui_interact(src)

//WHITE-STEEL FIX: учёт открытых карт орбиты для периодического обновления.
//tgui зовёт ui_close() как src_object.ui_close(user) — БЕЗ самого интерфейса, поэтому
//старый код (SSorbits.open_orbital_maps -= tgui) всегда вычитал null и копил мёртвые
///datum/tgui "OrbitalMap" (утечка 60+ за раунд). Снимаем интерфейс из списка сигналом
//на его qdel, который срабатывает при любом пути закрытия (окно, логаут, удаление
//консоли или глазного датума наблюдателя).
/datum/controller/subsystem/processing/orbits/proc/track_orbital_map_ui(datum/tgui/ui)
	if(QDELETED(ui))
		return
	open_orbital_maps |= ui
	RegisterSignal(ui, COMSIG_PARENT_QDELETING, TYPE_PROC_REF(/datum/controller/subsystem/processing/orbits, untrack_orbital_map_ui), override = TRUE)

/datum/controller/subsystem/processing/orbits/proc/untrack_orbital_map_ui(datum/tgui/ui)
	SIGNAL_HANDLER
	open_orbital_maps -= ui

/datum/controller/subsystem/processing/orbits/proc/count_objectives_for_tier(difficulty_level)
	var/count = 0
	for(var/datum/orbital_objective/objective as anything in possible_objectives + active_objectives)
		if(objective.difficulty_level == difficulty_level)
			count++
	return count

/datum/controller/subsystem/processing/orbits/proc/refresh_objectives(seed_only = FALSE)
	var/changed = FALSE
	for(var/datum/expedition_difficulty/difficulty as anything in expedition_difficulties)
		if(!difficulty.is_unlocked())
			continue
		var/tier_key = "[difficulty.level]"
		var/count = count_objectives_for_tier(difficulty.level)
		var/target_count = seeded_objective_tiers[tier_key] ? min(count + !seed_only, max_contracts_per_tier) : INITIAL_CONTRACTS_PER_TIER
		while(count < target_count)
			if(!create_objective(difficulty.level))
				break
			count++
			changed = TRUE
		seeded_objective_tiers[tier_key] = TRUE
	if(changed)
		update_objective_computers()

/datum/controller/subsystem/processing/orbits/proc/create_objective(difficulty_level = 1)
	if(!isnum(difficulty_level) || difficulty_level != round(difficulty_level) || difficulty_level < 1 || difficulty_level > length(expedition_difficulties))
		return
	var/datum/expedition_difficulty/difficulty = expedition_difficulties[difficulty_level]
	if(!difficulty.is_unlocked() || count_objectives_for_tier(difficulty_level) >= max_contracts_per_tier)
		return
	var/static/list/valid_objectives = list(
		/datum/orbital_objective/recover_blackbox = 3,
		/datum/orbital_objective/nuclear_bomb = 1,
		/datum/orbital_objective/artifact = 1,
		// Отключены из реестра миссий авангарда: больше не попадают в случайный выбор.
		// /datum/orbital_objective/vip_recovery = 1,
		// /datum/orbital_objective/headhunt = 1
	)

	// Сначала предлагаем разные задачи, а не три одинаковых чёрных ящика.
	var/list/unrepresented_types = valid_objectives.Copy()
	for(var/datum/orbital_objective/existing as anything in possible_objectives + active_objectives)
		if(existing.difficulty_level == difficulty_level)
			unrepresented_types -= existing.type
	var/chosen = pickweight(length(unrepresented_types) ? unrepresented_types : valid_objectives)
	if(!chosen)
		return
	var/datum/orbital_objective/objective = new chosen()
	objective.difficulty_level = difficulty_level
	objective.planned_generator = pick_generator_settings()
	if(prob(PLANETARY_CONTRACT_CHANCE))
		objective.planned_biome = pick_exoplanet_biome()
	possible_objectives += objective
	return objective

/datum/controller/subsystem/processing/orbits/proc/assign_objective(objective_computer, datum/orbital_objective/objective, difficulty_level)
	if(QDELETED(objective) || !possible_objectives.Find(objective))
		return "Задание недоступно."
	if(isnull(difficulty_level))
		difficulty_level = objective.difficulty_level
	if(!isnum(difficulty_level) || difficulty_level != round(difficulty_level) || difficulty_level < 1 || difficulty_level > length(expedition_difficulties))
		return "Неизвестная сложность задания."
	if(difficulty_level != objective.difficulty_level)
		return "Тир контракта нельзя изменить."
	var/datum/expedition_difficulty/difficulty = expedition_difficulties[difficulty_level]
	if(!difficulty.is_unlocked())
		return "Этот тир ещё не открыт. Требуется успешных миссий тира [difficulty_level - 1]: [difficulty.required_completions]."
	active_objectives += objective
	possible_objectives.Remove(objective)
	var/list/available_departments = list()
	for(var/department_id in difficulty.department_reward_pools)
		available_departments += department_id
	objective.reward_cards = list()
	var/card_count = min(EXPEDITION_REWARD_CARD_COUNT, length(available_departments))
	for(var/index in 1 to card_count)
		objective.reward_cards += pick_n_take(available_departments)
	update_objective_computers()
	return "Контракт подтверждён. Выберите одну из трёх карточек снабжения."

/datum/controller/subsystem/processing/orbits/proc/select_objective_reward(objective_computer, datum/orbital_objective/objective, department_id)
	if(QDELETED(objective) || !(objective in active_objectives) || objective.reward_department)
		return "Выбор награды недоступен."
	var/datum/expedition_difficulty/difficulty = expedition_difficulties[objective.difficulty_level]
	if(!istext(department_id) || !(department_id in objective.reward_cards) || !(department_id in difficulty.department_reward_pools))
		return "Эта карточка не была предложена."
	// Фиксируем выбор до on_assign(), который может приостановить выполнение.
	objective.reward_department = department_id
	objective.snapshot_expedition_crew()
	objective.on_assign(objective_computer)
	if(QDELETED(objective) || !(objective in active_objectives))
		return "Контракт отменён."
	objective.generate_attached_beacon()
	update_objective_computers()
	return "Задание выбрано, успехов."

// Миссию определяет сектор, а не последнее нажатие кнопки на общей консоли.
/datum/controller/subsystem/processing/orbits/proc/find_objective_for_z(z_level)
	if(!z_level)
		return null
	for(var/datum/orbital_objective/objective as anything in active_objectives)
		if(!QDELETED(objective) && objective.objective_z_level == z_level)
			return objective
	return null

/datum/controller/subsystem/processing/orbits/proc/record_expedition_success(datum/orbital_objective/objective)
	var/datum/expedition_difficulty/difficulty = expedition_difficulties[objective.difficulty_level]
	pending_expedition_rewards += new /datum/expedition_reward(objective)
	pending_expedition_rewards += new /datum/expedition_reward(objective, TRUE)
	expedition_completions++
	difficulty.completions++
	refresh_objectives(TRUE)
	priority_announce("Экспедиция «[objective.name]» (сложность [difficulty.title]) успешно завершена. Награда поставлена в очередь бесплатной доставки ближайшим шаттлом снабжения. Успешных экспедиций за смену: [expedition_completions].", "Координационный центр экспедиций")

/datum/controller/subsystem/processing/orbits/proc/update_objective_computers()
	for(var/obj/machinery/computer/objective/computer as() in GLOB.objective_computers)
		computer.update_static_data_for_all_viewers()

/*
 * Returns the base data of what is required for
 * OrbitalMapSvg to function.
 *
 * This will display the base map, additional shuttle/weapons functionality
 * can be appended to the returned data list in ui_data.
 *
 * This exists to normalise the ui_data between different consoles that use the orbital
 * map interface and to prevent repeating code.
 */
/datum/controller/subsystem/processing/orbits/proc/get_orbital_map_base_data(
		//The map to generate the data from.
		datum/orbital_map/showing_map,
		//The reference of the user (REF(user))
		user_ref,
		//Can we see stealthed objects?
		see_stealthed = FALSE,
		//Our attached orbital object (Overrides stealth)
		datum/orbital_object/attached_orbital_object = null,
	)
	var/data = list()
	data["update_index"] = SSorbits.times_fired
	data["map_objects"] = list()
	//Fetch the active single instances
	//Get the objects
	for(var/zone in showing_map.collision_zone_bodies)
		for(var/datum/orbital_object/object as() in showing_map.collision_zone_bodies[zone])
			if(!object)
				continue
			//we can't see it, unless we are stealth too
			if(attached_orbital_object)
				if(object != attached_orbital_object && (object.stealth && !attached_orbital_object.stealth))
					continue
			else if(!see_stealthed && object.stealth)
				continue
			//Transmit map data about non single-instanced objects.
			data["map_objects"] += list(list(
				"id" = object.unique_id,
				"name" = object.name,
				"position_x" = object.position.x,
				"position_y" = object.position.y,
				"velocity_x" = object.velocity.x,
				"velocity_y" = object.velocity.y,
				"radius" = object.radius,
				"render_mode" = object.render_mode,
				"planet_biome" = object.planet_biome,
				"priority" = object.priority,
			))
	return data

#undef PLANETARY_CONTRACT_CHANCE
#undef INITIAL_CONTRACTS_PER_TIER
#undef MAX_CONTRACTS_PER_TIER
#undef EXPEDITION_REWARD_CARD_COUNT
