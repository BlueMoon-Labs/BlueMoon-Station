/obj/machinery/quantum_server
	name = "quantum server"

	circuit = /obj/item/circuitboard/machine/quantum_server
	density = TRUE
	desc = "Громоздкая вычислительная машина, предназначенная для создания виртуальных доменов."
	icon = 'icons/obj/machines/bitrunning.dmi'
	base_icon_state = "qserver"
	icon_state = "qserver"
	var/capacitor_coefficient = 1
	var/datum/lazy_template/virtual_domain/generated_domain
	var/domain_randomized = FALSE
	var/domain_completed = FALSE
	var/is_ready = TRUE
	var/glitch_chance = 0.2
	var/list/datum/weakref/avatar_connection_refs = list()
	var/list/datum/weakref/mutation_candidate_refs = list()
	var/list/datum/weakref/spawned_threat_refs = list()
	var/list/datum/weakref/domain_boss_refs = list()
	var/list/obj/structure/hololadder/hololadders = list()
	var/multiplayer_bonus = 1.1
	var/nohit_bonus = 0.8
	var/points = 0
	var/retries_spent = 0
	var/scanner_tier = 1
	var/server_cooldown_time = 2 MINUTES
	var/servo_bonus = 0
	var/threat = 0
	var/threat_prob_max = 15
	var/list/turf/exit_turfs = list()
	/// Клетки приёма груза текущего домена; турфы резервации переживают её освобождение вместе с сигналами
	var/list/turf/goal_turfs = list()
	var/broadcasting = FALSE
	var/obj/effect/mob_spawn/human/virtual_domain/hostile_ghost_spawner
	var/list/turf/hostile_ghost_turfs = list()
	var/list/turf/hostile_ghost_anchors = list()
	var/hostile_ghost_alert_timer
	var/hostile_ghost_alert_category
	var/hostile_ghost_spawns_left = 0
	var/list/mob/camera/hostile_domain_spawn/hostile_spawn_cameras = list()
	COOLDOWN_DECLARE(broadcast_toggle_cd)

/obj/machinery/quantum_server/Initialize(mapload)
	. = ..()
	avatar_connection_refs = list()
	mutation_candidate_refs = list()
	spawned_threat_refs = list()
	domain_boss_refs = list()
	exit_turfs = list()
	goal_turfs = list()
	hostile_ghost_turfs = list()
	hostile_ghost_anchors = list()
	hostile_spawn_cameras = list()
	hololadders = list()
	register_context()
	RegisterSignals(src, list(COMSIG_MACHINERY_BROKEN, COMSIG_MACHINERY_POWER_LOST), PROC_REF(on_broken))
	RegisterSignal(src, COMSIG_QDELETING, PROC_REF(on_delete))

/obj/machinery/quantum_server/Destroy(force)
	if(generated_domain)
		scrub_vdom()
	else
		release_goal_turfs()
		clear_hostile_ghost_spawner()

	mutation_candidate_refs.Cut()
	spawned_threat_refs.Cut()
	domain_boss_refs.Cut()
	avatar_connection_refs.Cut()
	exit_turfs.Cut()
	goal_turfs.Cut()
	hostile_ghost_turfs.Cut()
	hostile_ghost_anchors.Cut()
	hostile_spawn_cameras.Cut()
	hololadders.Cut()
	generated_domain = null
	return ..()

/obj/machinery/quantum_server/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = NONE
	if(isnull(held_item))
		return

	if(held_item.tool_behaviour == TOOL_SCREWDRIVER)
		context[SCREENTIP_CONTEXT_LMB] = "[panel_open ? "Закрыть" : "Открыть"] панель"
		return CONTEXTUAL_SCREENTIP_SET
	else if(held_item.tool_behaviour == TOOL_CROWBAR && panel_open)
		context[SCREENTIP_CONTEXT_LMB] = "Разобрать"
		return CONTEXTUAL_SCREENTIP_SET

/obj/machinery/quantum_server/examine(mob/user)
	. = ..()

	. += span_infoplain("Требует много энергии. Обеспечьте достаточное питание.")

	. += span_notice("Панель обслуживания можно [EXAMINE_HINT("открутить")] и [panel_open ? "закрыть" : "открыть"].")
	if(panel_open)
		. += span_notice("Корпус можно [EXAMINE_HINT("поддеть")] и разобрать.")

	var/upgraded = FALSE
	if(capacitor_coefficient < 1)
		. += span_infoplain("- Система охлаждения сокращает перезарядку на [(1 - capacitor_coefficient) * 100]%.")
		upgraded = TRUE

	if(servo_bonus > 0.2)
		. += span_infoplain("- Манипуляторы увеличивают награду на [servo_bonus * 100]%.")
		. += span_infoplain("- Травмы при аварийном отключении снижены на [servo_bonus * 100]%.")
		upgraded = TRUE

	if(!upgraded)
		. += span_notice("Производительность неоптимальна. Улучшенные компоненты откроют данные домена, сократят перезарядку и увеличат награду.")

	if(!is_ready)
		. += span_notice("Идёт охлаждение. Подождите немного.")

	if(isobserver(user) && (obj_flags & EMAGGED))
		. += span_notice("Тревожные огни мигают красным. Сервер был взломан.")

/obj/machinery/quantum_server/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()

	if(obj_flags & EMAGGED)
		return

	obj_flags |= EMAGGED
	glitch_chance *= 2
	threat_prob_max *= 2

	add_overlay(mutable_appearance('icons/obj/machines/bitrunning.dmi', "emag_overlay"))
	balloon_alert(user, "система взломана...")
	playsound(src, 'sound/effects/sparks1.ogg', 35, vary = TRUE)

/obj/machinery/quantum_server/update_appearance(updates)
	if(isnull(generated_domain) || !is_operational)
		set_light(l_on = FALSE)
		return ..()

	set_light(l_range = 2, l_power = 1.5, l_color = is_ready ? LIGHT_COLOR_BABY_BLUE : LIGHT_COLOR_FIRE, l_on = TRUE)
	return ..()

/obj/machinery/quantum_server/update_icon_state()
	if(isnull(generated_domain) || !is_operational)
		icon_state = base_icon_state
		return ..()

	icon_state = "[base_icon_state]_[is_ready ? "on" : "off"]"
	return ..()

/obj/machinery/quantum_server/base_item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/bitrunning_debug))
		balloon_alert(user, "*голосом хакера* я внутри")
		obj_flags |= EMAGGED
		glitch_chance = 0.5
		capacitor_coefficient = 0.1
		points = 100
		SStgui.update_uis(src)
		update_appearance()
		return ITEM_INTERACT_SUCCESS

	return ..()

/obj/machinery/quantum_server/crowbar_act(mob/living/user, obj/item/crowbar)
	. = NONE
	if(!is_ready)
		balloon_alert(user, "он раскалён!")
		return ITEM_INTERACT_FAILURE
	if(length(get_active_avatar_connections()))
		balloon_alert(user, "все клиенты должны отключиться!")
		return ITEM_INTERACT_FAILURE
	if(default_deconstruction_crowbar(crowbar))
		return ITEM_INTERACT_SUCCESS

/obj/machinery/quantum_server/screwdriver_act(mob/living/user, obj/item/screwdriver)
	. = NONE
	if(!is_ready)
		balloon_alert(user, "он раскалён!")
		return ITEM_INTERACT_FAILURE
	if(default_deconstruction_screwdriver(user, "[base_icon_state]_panel", base_icon_state, screwdriver))
		return ITEM_INTERACT_SUCCESS

/obj/machinery/quantum_server/RefreshParts()
	var/capacitor_rating = 1.15
	var/obj/item/stock_parts/capacitor/cap = locate(/obj/item/stock_parts/capacitor) in component_parts
	if(cap)
		capacitor_rating -= cap.rating * 0.15

	capacitor_coefficient = capacitor_rating

	var/obj/item/stock_parts/scanning_module/scanner = locate(/obj/item/stock_parts/scanning_module) in component_parts
	if(scanner)
		scanner_tier = scanner.rating

	var/servo_rating = 0
	for(var/obj/item/stock_parts/manipulator/servo in component_parts)
		servo_rating += servo.rating * 0.1

	servo_bonus = servo_rating

	SEND_SIGNAL(src, COMSIG_MACHINERY_REFRESH_PARTS)
	return ..()

/obj/machinery/quantum_server/proc/start_broadcasting_network(network)
	set_network_broadcast_status(network, TRUE)

/obj/machinery/quantum_server/proc/stop_broadcasting_network(network)
	set_network_broadcast_status(network, FALSE)

/obj/machinery/quantum_server/proc/set_network_broadcast_status(network, status)
	if(isnull(network))
		return

	for(var/obj/machinery/computer/security/telescreen/entertainment/monitor in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/security/telescreen/entertainment))
		if(QDELETED(monitor))
			continue
		if(isnull(monitor.network))
			monitor.network = list()
		else if(!islist(monitor.network))
			monitor.network = list(monitor.network)
		if(status)
			if(!(network in monitor.network))
				monitor.network += network
			monitor.notify(TRUE)
		else if(network in monitor.network)
			monitor.network -= network
			monitor.notify(FALSE)

#define GRADE_D "D"
#define GRADE_C "C"
#define GRADE_B "B"
#define GRADE_A "A"
#define GRADE_S "S"

/obj/machinery/quantum_server/proc/calculate_rewards()
	var/rewards_base = 0.8

	if(domain_randomized)
		rewards_base += 0.2

	rewards_base += servo_bonus

	rewards_base += (length(spawned_threat_refs) * 2)

	rewards_base += get_multiplayer_bonus()

	rewards_base += get_nohit_bouns()

	return rewards_base

/obj/machinery/quantum_server/proc/get_multiplayer_bonus()
	var/total = 0
	var/multiplayer = FALSE
	for(var/datum/component/avatar_connection/connection as anything in get_active_avatar_connections())
		if(multiplayer)
			total += multiplayer_bonus
		multiplayer = TRUE
	return total

/obj/machinery/quantum_server/proc/get_nohit_bouns()
	if(isnull(generated_domain) || (generated_domain.domain_flags & DOMAIN_NO_NOHIT_BONUS))
		return 0

	var/total = 0
	for(var/datum/component/avatar_connection/connection as anything in get_active_avatar_connections())
		if(connection.nohit)
			total += nohit_bonus
	return total

/obj/machinery/quantum_server/proc/generate_loot(obj/cache, obj/machinery/byteforge/chosen_forge)
	domain_completed = TRUE
	var/turf/fallback_turf = get_turf(chosen_forge) || get_turf(src)
	SSblackbox.record_feedback("tally", "bitrunning_domain_primary_completed", 1, generated_domain.key)
	for(var/mob/person in cache.contents)
		SEND_SIGNAL(person, COMSIG_BITRUNNER_CACHE_SEVER)

	spark_at_location(cache)
	// Сигнал отправляем до удаления: обработчики ещё могут обратиться к ящику.
	SEND_SIGNAL(src, COMSIG_BITRUNNER_DOMAIN_COMPLETE, cache, generated_domain.reward_points)
	qdel(cache)

	points += generated_domain.reward_points
	award_cargo_budget()
	playsound(src, 'sound/machines/terminal_success.ogg', 30, vary = TRUE)

	var/bonus = calculate_rewards()

	var/time_difference = world.time - generated_domain.start_time
	var/grade = grade_completion(time_difference)

	var/obj/structure/closet/crate/secure/bitrunning/decrypted/reward_cache = new(src, generated_domain, bonus)

	var/obj/item/paper/certificate = new(reward_cache)
	certificate.add_raw_text(get_completion_certificate(time_difference, grade))
	certificate.name = "certificate of domain completion"
	certificate.update_appearance()
	reward_cache.set_manifest(certificate)

	if(can_generate_tech_disk(grade))
		SSblackbox.record_feedback("tally", "bitrunning_bepis_rewarded", 1, generated_domain.key)
		new /obj/item/disk/tech_disk/major(reward_cache)
		generated_domain.disk_reward_spawned = TRUE

	if(QDELETED(chosen_forge))
		reward_cache.forceMove(fallback_turf || get_turf(src))
	else
		chosen_forge.start_to_spawn(reward_cache)
	return TRUE

/obj/machinery/quantum_server/proc/get_cargo_budget_reward()
	if(isnull(generated_domain))
		return 0
	if(generated_domain.cost >= BITRUNNER_COST_EXTREME)
		return BITRUNNER_CARGO_BUDGET_HIGH
	switch(generated_domain.difficulty)
		if(BITRUNNER_DIFFICULTY_MEDIUM)
			return BITRUNNER_CARGO_BUDGET_MEDIUM
		if(BITRUNNER_DIFFICULTY_HIGH)
			return BITRUNNER_CARGO_BUDGET_HIGH
	return BITRUNNER_CARGO_BUDGET_LOW

/obj/machinery/quantum_server/proc/award_cargo_budget()
	var/datum/bank_account/department/cargo = SSeconomy.get_dep_account(ACCOUNT_CAR)
	if(isnull(cargo))
		return
	var/reward = get_cargo_budget_reward()
	if(reward <= 0)
		return
	cargo.credit(reward, ECON_CONTRACT, null, "Битранинг: [generated_domain.name]")

/obj/machinery/quantum_server/proc/generate_secondary_loot(obj/curiosity, obj/machinery/byteforge/chosen_forge)
	SSblackbox.record_feedback("tally", "bitrunning_domain_secondary_completed", 1, generated_domain.key)
	spark_at_location(curiosity)
	qdel(curiosity)

	var/turf/reward_turf = get_turf(chosen_forge) || get_turf(src)
	var/obj/item/storage/lockbox/bitrunning/decrypted/reward_curiosity = new(reward_turf, generated_domain)

	if(QDELETED(chosen_forge))
		reward_curiosity.forceMove(reward_turf)
	else
		chosen_forge.start_to_spawn(reward_curiosity)
	return TRUE

/obj/machinery/quantum_server/proc/get_completion_certificate(time_difference, grade)
	var/base_points = generated_domain.reward_points
	if(domain_randomized)
		base_points -= 1

	var/bonuses = calculate_rewards()

	var/domain_threats = length(spawned_threat_refs)

	var/completion_time = "### Время прохождения: [DisplayTimeText(time_difference)]\n"

	var/completion_grade = "\n---\n\n# Оценка: [grade]"

	var/text = "# Certificate of Domain Completion\n\n---\n\n"

	text += "### [generated_domain.name][domain_randomized ? " (Случайный)" : ""]\n"
	text += "- **Сложность:** [generated_domain.difficulty]\n"
	text += "- **Угрозы:** [domain_threats]\n"
	text += "- **Базовая награда:** [base_points][domain_randomized ? " +1" : ""]\n"
	text += "- **Бюджет карго:** +[get_cargo_budget_reward()]\n\n"
	text += "- **Общий бонус:** [bonuses]x\n\n"

	if(bonuses <= 1)
		text += completion_time
		text += completion_grade
		return text

	text += "### Бонусы\n"
	if(domain_randomized)
		text += "- **Случайный домен:** + 0.2\n"

	var/mp_bonus = get_multiplayer_bonus()
	if(mp_bonus)
		text += "- **Мультиплеер:** + [mp_bonus]\n"

	var/nohit_bonus = get_nohit_bouns()
	if(nohit_bonus)
		text += "- **Без урона:** + [nohit_bonus]\n"

	if(domain_threats > 0)
		text += "- **Угрозы:** + [domain_threats * 2]\n"

	var/servo_rating = servo_bonus

	if(servo_rating > 0.2)
		text += "- **Компоненты:** + [servo_rating]\n"

	text += completion_time
	text += completion_grade

	return text

/obj/machinery/quantum_server/proc/can_generate_tech_disk(grade)
	if(generated_domain.disk_reward_spawned)
		return FALSE

	if(!LAZYLEN(SSresearch.techweb_nodes_experimental))
		return FALSE

	var/static/list/passing_grades = list()
	if(!passing_grades.len)
		passing_grades = list(GRADE_A,GRADE_S)

	return  generated_domain.difficulty >= BITRUNNER_DIFFICULTY_MEDIUM && (grade in passing_grades)

/obj/machinery/quantum_server/proc/grade_completion(completion_time)
	var/score = length(spawned_threat_refs) * 5
	score += generated_domain.reward_points

	var/base = generated_domain.difficulty + 1
	var/time_score = 1

	if(completion_time <= 1 MINUTES)
		time_score = 10
	else if(completion_time <= 2 MINUTES)
		time_score = 5
	else if(completion_time <= 5 MINUTES)
		time_score = 3
	else if(completion_time <= 10 MINUTES)
		time_score = 2
	else
		time_score = 1

	score += time_score * base

	threat += score

	switch(score)
		if(1 to 4)
			return GRADE_D
		if(5 to 7)
			return GRADE_C
		if(8 to 10)
			return GRADE_B
		if(11 to 13)
			return GRADE_A
		else
			return GRADE_S

#undef GRADE_D
#undef GRADE_C
#undef GRADE_B
#undef GRADE_A
#undef GRADE_S

/// Возвращает только живые подключения и попутно чистит мёртвые ссылки.
/obj/machinery/quantum_server/proc/get_active_avatar_connections()
	var/list/datum/component/avatar_connection/active = list()

	for(var/datum/weakref/connection_ref as anything in avatar_connection_refs.Copy())
		var/datum/component/avatar_connection/connection = connection_ref.resolve()
		if(isnull(connection) || QDELETED(connection) || connection.disconnecting)
			avatar_connection_refs -= connection_ref
			continue
		active += connection

	return active

/obj/machinery/quantum_server/proc/begin_shutdown(mob/user)
	if(isnull(generated_domain) || !is_ready)
		return

	var/list/datum/component/avatar_connection/connections = get_active_avatar_connections()
	if(!length(connections))
		balloon_alert_to_viewers("отключение домена...")
		playsound(src, 'sound/machines/terminal_off.ogg', 40, vary = TRUE)
		if(!domain_completed)
			points = max(0, points - 1)
		SStgui.update_uis(src)
		reset()
		return

	balloon_alert_to_viewers("оповещение клиентов...")
	playsound(src, 'sound/machines/terminal_alert.ogg', 100, vary = TRUE)
	user.visible_message(
		span_danger("[user] начинает отключать сервер!"),
		span_notice("Вы начинаете отключать клиентов..."),
		span_danger("Слышна лихорадочная работа по клавиатуре."),
	)

	SEND_SIGNAL(src, COMSIG_BITRUNNER_SHUTDOWN_ALERT, user)

	if(!do_after(user, 20 SECONDS, src))
		return
	if(!is_ready || QDELETED(src))
		return

	if(!domain_completed)
		points = max(0, points - 1)
	SStgui.update_uis(src)
	reset()

/obj/machinery/quantum_server/proc/cold_boot_map(map_key, was_random_selection)
	if(!is_ready)
		return FALSE

	if(isnull(map_key))
		balloon_alert_to_viewers("домен не указан!")
		return FALSE

	if(generated_domain)
		balloon_alert_to_viewers("сначала остановите текущий домен!")
		return FALSE

	if(length(get_active_avatar_connections()))
		balloon_alert_to_viewers("все клиенты должны отключиться!")
		return FALSE

	domain_randomized = was_random_selection
	is_ready = FALSE
	retries_spent = 0
	exit_turfs.Cut()
	clear_hostile_ghost_spawner()
	playsound(src, 'sound/machines/terminal_processing.ogg', 30, 2)

	if(!load_domain(map_key) || !load_map_items() || !load_mob_segments())
		balloon_alert_to_viewers("инициализация не удалась!")
		scrub_vdom()
		domain_randomized = FALSE
		is_ready = TRUE
		return FALSE

	// Фиксируем способ выбора домена для статистики.
	var/selection_type

	if(was_random_selection)
		selection_type = "random selection"
	else
		if(generated_domain.can_view_name(scanner_tier, points))
			selection_type = "full information"
		else
			selection_type = "redacted information"
	SSblackbox.record_feedback("nested tally", "bitrunning_domain_loaded", 1, list(selection_type, map_key))

	is_ready = TRUE
	generated_domain.start_time = world.time

	var/spawn_chance = clamp((threat * glitch_chance), 5, threat_prob_max)
	if(prob(spawn_chance))
		setup_glitch()

	if(QDELETED(src) || !is_ready || isnull(generated_domain))
		return FALSE

	playsound(src, 'sound/machines/terminal_insert_disc.ogg', 30, vary = TRUE)
	balloon_alert_to_viewers("домен загружен.")
	points -= generated_domain.cost
	use_power = ACTIVE_POWER_USE
	update_appearance()

	if(broadcasting)
		start_broadcasting_network(BITRUNNER_CAMERA_NET)

	if(generated_domain.announce_to_ghosts)
		setup_hostile_ghost_spawner()

	return TRUE

/obj/machinery/quantum_server/proc/load_domain(map_key)
	for(var/datum/lazy_template/virtual_domain/available in SSbitrunning.all_domains)
		if(map_key == available.key && points >= available.cost)
			generated_domain = new available.type
			break

	if(!generated_domain)
		return FALSE

	RegisterSignal(generated_domain, COMSIG_LAZY_TEMPLATE_LOADED, PROC_REF(on_template_loaded))
	generated_domain.lazy_load()

	for(var/datum/turf_reservation/reservation as anything in generated_domain.reservations)
		if(length(reservation.reserved_turfs))
			var/turf/domain_turf = reservation.reserved_turfs[1]
			var/domain_z = domain_turf ? domain_turf.z : 0
			if(domain_z)
				var/domain_z_key = "[domain_z]"
				if(!(domain_z_key in GLOB.virtual_domain_z_levels))
					GLOB.virtual_domain_z_levels[domain_z_key] = 0
				GLOB.virtual_domain_z_levels[domain_z_key] += 1

	return TRUE

// Снимок нужен, поскольку обработчики удаляют метки по ходу обхода.
/obj/machinery/quantum_server/proc/domain_landmarks()
	. = list()
	for(var/datum/turf_reservation/reservation as anything in generated_domain?.reservations)
		if(!QDELETED(reservation) && length(reservation.reservation_landmarks))
			. += reservation.reservation_landmarks
	for(var/obj/effect/landmark/contained as anything in GLOB.contained_landmarks)
		if(!QDELETED(contained) && is_turf_in_domain(get_turf(contained)))
			. += contained

/obj/machinery/quantum_server/proc/load_map_items()
	release_goal_turfs()
	var/turf/cache_turfs = list()
	var/turf/curiosity_turfs = list()

	for(var/obj/effect/landmark/bitrunning/thing in domain_landmarks())
		if(QDELETED(thing))
			continue
		var/turf/landmark_turf = get_turf(thing)
		if(isnull(landmark_turf) || !is_turf_in_domain(landmark_turf))
			continue

		if(istype(thing, /obj/effect/landmark/bitrunning/hololadder_spawn))
			exit_turfs += landmark_turf
			qdel(thing)
			continue

		if(istype(thing, /obj/effect/landmark/bitrunning/cache_goal_turf))
			register_goal_turf(landmark_turf)
			qdel(thing)
			continue

		if(istype(thing, /obj/effect/landmark/bitrunning/cache_spawn))
			cache_turfs += landmark_turf
			qdel(thing)
			continue

		if(istype(thing, /obj/effect/landmark/bitrunning/curiosity_spawn))
			curiosity_turfs += landmark_turf
			qdel(thing)
			continue

		if(istype(thing, /obj/effect/landmark/bitrunning/loot_signal))
			landmark_turf.AddComponent(/datum/component/bitrunning_points, generated_domain)
			qdel(thing)
			continue

		if(istype(thing, /obj/effect/landmark/bitrunning/permanent_exit))
			exit_turfs += landmark_turf
			qdel(thing)

			hololadders += new /obj/structure/hololadder(landmark_turf, src)

	if(!length(exit_turfs))
		stack_trace("Не удалось найти клетки выхода в сгенерированном домене.")
		return FALSE
	// Модульные домены могут иметь только выход в сейфхаусе — доставляем ящик туда.
	if(!length(goal_turfs))
		register_goal_turf(exit_turfs[1])
	if(!length(goal_turfs))
		stack_trace("Не удалось найти клетки отправки в сгенерированном домене.")
		return FALSE
	if(!attempt_spawn_cache(cache_turfs))
		return FALSE

	while(length(curiosity_turfs))
		var/turf/picked_turf = attempt_spawn_curiosity(curiosity_turfs)
		if(!picked_turf)
			break
		generated_domain.secondary_loot_generated += 1
		curiosity_turfs -= picked_turf

	return TRUE

/obj/machinery/quantum_server/proc/register_goal_turf(turf/tile)
	if(isnull(tile) || (tile in goal_turfs))
		return
	goal_turfs += tile
	RegisterSignal(tile, COMSIG_ATOM_ENTERED, PROC_REF(on_goal_turf_entered))
	RegisterSignal(tile, COMSIG_ATOM_EXAMINE, PROC_REF(on_goal_turf_examined))

/obj/machinery/quantum_server/proc/release_goal_turfs()
	for(var/turf/tile as anything in goal_turfs)
		UnregisterSignal(tile, list(COMSIG_ATOM_ENTERED, COMSIG_ATOM_EXAMINE))
	goal_turfs.Cut()

/obj/machinery/quantum_server/proc/reset(fast = FALSE)
	is_ready = FALSE
	domain_completed = FALSE

	sever_connections()
	clear_hostile_ghost_spawner()
	purge_domain_ghost_roles()

	if(!fast)
		addtimer(CALLBACK(src, PROC_REF(scrub_vdom)), 15 SECONDS, TIMER_UNIQUE|TIMER_STOPPABLE)
	else
		scrub_vdom()

	addtimer(CALLBACK(src, PROC_REF(cool_off)), ROUND_UP(server_cooldown_time * capacitor_coefficient), TIMER_UNIQUE|TIMER_STOPPABLE|TIMER_DELETE_ME)
	update_appearance()

	use_power = IDLE_POWER_USE
	domain_randomized = FALSE
	retries_spent = 0

	stop_broadcasting_network(BITRUNNER_CAMERA_NET)

/obj/machinery/quantum_server/proc/purge_domain_ghost_roles()
	if(generated_domain)
		for(var/obj/effect/mob_spawn/human/virtual_domain/spawner as anything in generated_domain.ghost_spawners)
			qdel(spawner)
		generated_domain.ghost_spawners.Cut()

	for(var/datum/weakref/threat_ref as anything in spawned_threat_refs)
		var/mob/living/threat = threat_ref?.resolve()
		if(isnull(threat) || QDELETED(threat))
			continue
		to_chat(threat, span_userdanger("Домен выгружается. Ваша гостевая роль удалена."))
		if(threat.client && !threat.GetComponent(/datum/component/temporary_body))
			threat.ghostize(can_reenter_corpse = FALSE)
		qdel(threat)
	spawned_threat_refs.Cut()

/obj/machinery/quantum_server/proc/purge_domain_creatures()
	purge_domain_ghost_roles()

	for(var/datum/weakref/creature_ref as anything in mutation_candidate_refs)
		var/mob/living/creature = creature_ref?.resolve()
		if(isnull(creature) || QDELETED(creature))
			continue
		qdel(creature)
	mutation_candidate_refs.Cut()

	for(var/datum/weakref/boss_ref as anything in domain_boss_refs)
		var/mob/living/boss = boss_ref?.resolve()
		if(isnull(boss) || QDELETED(boss))
			continue
		qdel(boss)
	domain_boss_refs.Cut()

/obj/machinery/quantum_server/proc/purge_domain_landmarks()
	if(!generated_domain)
		return
	for(var/obj/effect/landmark/landmark as anything in domain_landmarks())
		if(!QDELETED(landmark) && is_turf_in_domain(get_turf(landmark)))
			qdel(landmark)

/obj/machinery/quantum_server/proc/scrub_vdom()
	var/start_tick = world.time
	var/start_usage = TICK_USAGE_REAL
	var/domain_type = generated_domain?.type
	sever_connections()
	clear_hostile_ghost_spawner()
	var/disconnected = TICK_USAGE_REAL
	purge_domain_creatures()
	var/creatures_removed = TICK_USAGE_REAL
	purge_domain_landmarks()
	var/landmarks_removed = TICK_USAGE_REAL
	SEND_SIGNAL(src, COMSIG_BITRUNNER_DOMAIN_SCRUBBED)

	var/datum/lazy_template/virtual_domain/loaded_domain = generated_domain

	if(loaded_domain)
		loaded_domain.ghost_spawn_anchors.Cut()
		loaded_domain.disk_reward_spawned = FALSE
		loaded_domain.secondary_loot_generated = 0

		for(var/datum/turf_reservation/reservation as anything in loaded_domain.reservations)
			if(length(reservation.reserved_turfs))
				var/turf/domain_turf = reservation.reserved_turfs[1]
				var/domain_z = domain_turf ? domain_turf.z : 0
				var/domain_z_key = "[domain_z]"
				if(domain_z_key in GLOB.virtual_domain_z_levels)
					var/domain_z_count = GLOB.virtual_domain_z_levels[domain_z_key]
					if(domain_z_count <= 1)
						GLOB.virtual_domain_z_levels -= domain_z_key
					else
						GLOB.virtual_domain_z_levels[domain_z_key] = domain_z_count - 1

	for(var/obj/structure/hololadder/ladder as anything in hololadders)
		qdel(ladder)
	hololadders.Cut()

	avatar_connection_refs.Cut()
	exit_turfs.Cut()
	release_goal_turfs()
	generated_domain = null
	mutation_candidate_refs.Cut()
	spawned_threat_refs.Cut()
	domain_boss_refs.Cut()

	var/before_release = TICK_USAGE_REAL
	qdel(loaded_domain, TRUE)
	// Между тиками счётчик сбрасывается. Фоновая очистка клеток в этот замер не входит.
	if(world.time != start_tick || !SStick_spikes)
		return
	var/end_usage = TICK_USAGE_REAL
	var/cost_ms = TICK_DELTA_TO_MS(end_usage - start_usage)
	if(cost_ms < SStick_spikes.slow_work_threshold_ms)
		return
	var/report = "[domain_type], мс: отключение [round(TICK_DELTA_TO_MS(disconnected - start_usage), 0.1)], " \
		+ "мобы [round(TICK_DELTA_TO_MS(creatures_removed - disconnected), 0.1)], метки [round(TICK_DELTA_TO_MS(landmarks_removed - creatures_removed), 0.1)], " \
		+ "сигналы и объекты [round(TICK_DELTA_TO_MS(before_release - landmarks_removed), 0.1)], удаление домена [round(TICK_DELTA_TO_MS(end_usage - before_release), 0.1)]"
	SStick_spikes.record_slow_work("битран", report, cost_ms)

/obj/machinery/quantum_server/proc/setup_hostile_ghost_spawner()
	clear_hostile_ghost_spawner()

	if(!generated_domain || !generated_domain.announce_to_ghosts)
		return

	var/spawner_path = generated_domain.ghost_spawner_type
	if(!spawner_path || !ispath(spawner_path, /obj/effect/mob_spawn/human/virtual_domain))
		return

	var/limit = generated_domain.ghost_spawn_limit || 4
	if(limit <= 0)
		return
	hostile_ghost_spawns_left = limit

	var/obj/effect/mob_spawn/human/virtual_domain/spawner = new spawner_path(get_turf(src))
	var/old_spawner_key = spawner.job_description ? spawner.job_description : spawner.name
	var/list/old_spawner_list = GLOB.mob_spawners[old_spawner_key]
	if(old_spawner_list)
		old_spawner_list -= spawner
		if(!length(old_spawner_list))
			GLOB.mob_spawners -= old_spawner_key
	spawner.name = "hostile domain entity"
	spawner.mob_name = "a hostile domain entity"
	spawner.job_description = "Hostile Domain Entity"
	LAZYADD(GLOB.mob_spawners[spawner.job_description], spawner)
	spawner.dynamic_domain_spawn = TRUE
	spawner.dynamic_server = src
	spawner.dynamic_domain = generated_domain
	spawner.permanent = TRUE
	spawner.uses = limit
	spawner.skip_reentry_check = TRUE
	spawner.icon = 'icons/effects/bitrunning.dmi'
	spawner.icon_state = "glitch"
	spawner.invisibility = INVISIBILITY_ABSTRACT
	spawner.density = FALSE

	hostile_ghost_spawner = spawner
	hostile_ghost_alert_category = "bitrunning_hostile_ghost_[REF(src)]"
	generated_domain.ghost_spawners += spawner

	RegisterSignal(spawner, COMSIG_GHOSTROLE_SPAWNED, PROC_REF(on_threat_created))

	build_hostile_ghost_turfs()
	if(!length(hostile_ghost_turfs) && !length(hostile_ghost_anchors))
		clear_hostile_ghost_spawner()
		return
	sync_hostile_ghost_spawner_uses()
	refresh_hostile_ghost_alert(TRUE)
	hostile_ghost_alert_timer = addtimer(CALLBACK(src, PROC_REF(refresh_hostile_ghost_alert)), 10 SECONDS, TIMER_STOPPABLE|TIMER_LOOP)

/obj/machinery/quantum_server/proc/begin_hostile_ghost_spawn_selection(mob/dead/observer/ghost, obj/effect/mob_spawn/human/virtual_domain/spawner)
	if(QDELETED(ghost) || !ghost.client || QDELETED(spawner))
		return FALSE
	if(jobban_isbanned(ghost, spawner.banType))
		to_chat(ghost, span_warning("Вы забанены на эту роль."))
		return FALSE
	if(!generated_domain || !generated_domain.announce_to_ghosts)
		return FALSE
	if(hostile_ghost_spawns_left <= 0 || spawner.uses <= 0)
		return FALSE

	var/turf/start_turf = get_hostile_ghost_spawn_turf()
	// Домены с разделением fog of war не должны уходить на exit/goal/турф сервера,
	// если в разрешённой зоне обороны не осталось ни якорей, ни клеток.
	if(isnull(start_turf) && generated_domain.ghost_spawn_zone_restricted && !length(hostile_ghost_anchors) && !length(hostile_ghost_turfs))
		to_chat(ghost, span_warning("Сейчас нет подходящего места для появления."))
		return FALSE
	if(isnull(start_turf) && length(hostile_ghost_anchors))
		start_turf = pick(hostile_ghost_anchors)
	else if(isnull(start_turf) && length(hostile_ghost_turfs))
		start_turf = pick(hostile_ghost_turfs)
	else if(isnull(start_turf) && length(exit_turfs))
		start_turf = exit_turfs[1]
	else if(isnull(start_turf) && length(goal_turfs))
		start_turf = goal_turfs[1]
	else if(isnull(start_turf))
		start_turf = get_turf(src)
	if(!start_turf)
		to_chat(ghost, span_warning("Не удалось начать выбор места появления."))
		return FALSE
	if(!is_turf_in_domain(start_turf) && length(hostile_ghost_turfs))
		start_turf = pick(hostile_ghost_turfs)

	var/mob/camera/hostile_domain_spawn/camera = new(start_turf, src, spawner)
	camera.original_ghost = ghost
	hostile_spawn_cameras += camera
	ghost.transfer_ckey(camera)

	var/atom/movable/screen/alert/bitrunning/hostile_spawn_cancel/cancel_alert = camera.throw_alert("hostile_spawn_cancel", /atom/movable/screen/alert/bitrunning/hostile_spawn_cancel, override = TRUE, place_first = TRUE)
	if(cancel_alert)
		var/mutable_appearance/alert_overlay = mutable_appearance('icons/effects/bitrunning.dmi', "redshift")
		alert_overlay.layer = FLOAT_LAYER
		alert_overlay.plane = FLOAT_PLANE
		cancel_alert.cut_overlays()
		cancel_alert.add_overlay(alert_overlay)

	to_chat(camera, span_notice("Выбери место появления. Двигай камеру и кликни по свободному полу вне безопасной зоны, цели, выхода и груза и не ближе 6 тайлов к живым игрокам. Красная иконка справа сверху отменяет выбор."))
	return TRUE

/obj/machinery/quantum_server/proc/clear_hostile_ghost_spawner()
	if(length(hostile_spawn_cameras))
		for(var/mob/camera/hostile_domain_spawn/camera as anything in hostile_spawn_cameras.Copy())
			if(camera.spawning)
				continue
			camera.cancel_selection()

	if(hostile_ghost_alert_timer)
		deltimer(hostile_ghost_alert_timer)
		hostile_ghost_alert_timer = null

	if(hostile_ghost_alert_category)
		for(var/mob/dead/observer/ghost in GLOB.player_list)
			ghost.clear_alert(hostile_ghost_alert_category, TRUE)
		hostile_ghost_alert_category = null

	if(generated_domain && hostile_ghost_spawner)
		generated_domain.ghost_spawners -= hostile_ghost_spawner

	QDEL_NULL(hostile_ghost_spawner)
	hostile_ghost_turfs.Cut()
	hostile_ghost_anchors.Cut()
	hostile_ghost_spawns_left = 0

/obj/machinery/quantum_server/proc/take_hostile_ghost_spawn_slot()
	if(hostile_ghost_spawns_left <= 0)
		return FALSE
	hostile_ghost_spawns_left -= 1
	sync_hostile_ghost_spawner_uses()
	return TRUE

/obj/machinery/quantum_server/proc/release_hostile_ghost_spawn_slot()
	hostile_ghost_spawns_left += 1
	sync_hostile_ghost_spawner_uses()

/obj/machinery/quantum_server/proc/sync_hostile_ghost_spawner_uses()
	if(!hostile_ghost_spawner || QDELETED(hostile_ghost_spawner))
		return
	hostile_ghost_spawner.uses = max(0, hostile_ghost_spawns_left)

/obj/machinery/quantum_server/proc/hostile_ghost_spawns_exhausted()
	if(hostile_ghost_spawns_left > 0)
		sync_hostile_ghost_spawner_uses()
		return
	clear_hostile_ghost_spawner()

/obj/machinery/quantum_server/proc/build_hostile_ghost_turfs()
	hostile_ghost_turfs.Cut()
	hostile_ghost_anchors.Cut()

	if(!generated_domain)
		return

	for(var/turf/anchor as anything in generated_domain.ghost_spawn_anchors)
		if(!QDELETED(anchor) && isopenturf(anchor) && is_turf_in_domain(anchor))
			var/area/anchor_area = get_area(anchor)
			if(anchor_area && (anchor_area.area_flags & VIRTUAL_SAFE_AREA))
				continue
			if(generated_domain.ghost_spawn_zone_restricted && (!anchor_area || !(anchor_area.area_flags & VIRTUAL_GHOST_SPAWN_ALLOWED)))
				continue
			if(istype(anchor, /turf/open/space) || istype(anchor, /turf/open/openspace) || istype(anchor, /turf/open/lava) || istype(anchor, /turf/open/chasm) || istype(anchor, /turf/open/water))
				continue
			hostile_ghost_anchors += anchor

	for(var/datum/turf_reservation/reservation as anything in generated_domain.reservations)
		var/list/bottom_left_coords = reservation.bottom_left_coords
		var/list/top_right_coords = reservation.top_right_coords
		if(!length(bottom_left_coords) || !length(top_right_coords))
			continue
		var/turf/bottom_left = locate(bottom_left_coords[1], bottom_left_coords[2], bottom_left_coords[3])
		var/turf/top_right = locate(top_right_coords[1], top_right_coords[2], top_right_coords[3])
		if(!bottom_left || !top_right)
			continue
		for(var/turf/tile as anything in block(bottom_left, top_right))
			var/area/tile_area = get_area(tile)
			if(!tile_area || !(tile_area.area_flags & VIRTUAL_AREA) || (tile_area.area_flags & VIRTUAL_SAFE_AREA))
				continue
			if(generated_domain.ghost_spawn_zone_restricted && !(tile_area.area_flags & VIRTUAL_GHOST_SPAWN_ALLOWED))
				continue
			if(!isopenturf(tile))
				continue
			if(istype(tile, /turf/open/space) || istype(tile, /turf/open/openspace) || istype(tile, /turf/open/lava) || istype(tile, /turf/open/chasm) || istype(tile, /turf/open/water))
				continue
			hostile_ghost_turfs += tile

/obj/machinery/quantum_server/proc/get_hostile_ghost_spawn_turf()
	if(length(hostile_ghost_anchors))
		var/list/turf/anchor_candidates = hostile_ghost_anchors.Copy()
		shuffle_inplace(anchor_candidates)
		for(var/turf/anchor as anything in anchor_candidates)
			if(is_hostile_ghost_spawn_turf_valid(anchor))
				return anchor

	if(!length(hostile_ghost_turfs))
		return null

	for(var/i in 1 to 40)
		var/turf/candidate = pick(hostile_ghost_turfs)
		if(is_hostile_ghost_spawn_turf_valid(candidate))
			return candidate

	for(var/turf/candidate as anything in hostile_ghost_turfs)
		if(is_hostile_ghost_spawn_turf_valid(candidate))
			return candidate

	return null

/obj/machinery/quantum_server/proc/is_turf_in_domain(turf/candidate)
	if(!candidate || QDELETED(candidate) || !generated_domain)
		return FALSE
	var/datum/turf_reservation/owner = SSmapping.used_turfs[candidate]
	if(owner)
		return owner in generated_domain.reservations
	for(var/datum/turf_reservation/reservation as anything in generated_domain.reservations)
		var/list/bottom_left_coords = reservation.bottom_left_coords
		var/list/top_right_coords = reservation.top_right_coords
		if(!length(bottom_left_coords) || !length(top_right_coords))
			continue
		if(candidate.z != bottom_left_coords[3])
			continue
		if(candidate.x < bottom_left_coords[1] || candidate.x > top_right_coords[1])
			continue
		if(candidate.y < bottom_left_coords[2] || candidate.y > top_right_coords[2])
			continue
		return TRUE
	return FALSE

/obj/machinery/quantum_server/proc/is_hostile_ghost_spawn_turf_valid(turf/candidate)
	return isnull(get_hostile_ghost_spawn_error(candidate))

/obj/machinery/quantum_server/proc/get_hostile_ghost_spawn_error(turf/candidate)
	if(!candidate || QDELETED(candidate))
		return "клетка недоступна"
	if(!isopenturf(candidate))
		return "это не открытый пол"
	if(istype(candidate, /turf/open/space) || istype(candidate, /turf/open/openspace) || istype(candidate, /turf/open/lava) || istype(candidate, /turf/open/chasm) || istype(candidate, /turf/open/water))
		return "это опасная поверхность"

	var/area/tile_area = get_area(candidate)
	if(!tile_area || !(tile_area.area_flags & VIRTUAL_AREA))
		return "это не зона домена"
	if(tile_area.area_flags & VIRTUAL_SAFE_AREA)
		return "это безопасная зона"
	if(generated_domain && generated_domain.ghost_spawn_zone_restricted && !(tile_area.area_flags & VIRTUAL_GHOST_SPAWN_ALLOWED))
		return "вне зоны обороны"

	if(candidate.is_blocked_turf(TRUE) && !(candidate in hostile_ghost_anchors))
		return "клетка занята объектом"
	if(!is_turf_in_domain(candidate))
		return "клетка вне домена"

	for(var/turf/goal_turf as anything in goal_turfs)
		if(get_dist(candidate, goal_turf) <= 7)
			return "слишком близко к цели"
	for(var/turf/exit_turf as anything in exit_turfs)
		if(get_dist(candidate, exit_turf) <= 5)
			return "слишком близко к выходу"

	for(var/obj/structure/closet/crate/secure/bitrunning/crate in range(5, candidate))
		return "слишком близко к грузу"
	for(var/obj/item/storage/lockbox/bitrunning/lockbox in range(5, candidate))
		return "слишком близко к грузу"

	for(var/mob/living/player in GLOB.player_list)
		if(!player.client || player.stat == DEAD)
			continue
		if(player.z != candidate.z)
			continue
		if(get_dist(candidate, player) <= 6)
			return "слишком близко к живому игроку"

	return null

/obj/machinery/quantum_server/proc/refresh_hostile_ghost_alert(announce = FALSE)
	if(!generated_domain || !hostile_ghost_spawner || QDELETED(hostile_ghost_spawner) || !hostile_ghost_alert_category)
		return

	var/message = "В домене \"[generated_domain.name]\" доступна враждебная роль: [hostile_ghost_spawner.mob_name]. Нажмите на иконку, чтобы присоединиться."
	var/mutable_appearance/alert_overlay = mutable_appearance('icons/effects/bitrunning.dmi', "glitch")
	alert_overlay.layer = FLOAT_LAYER
	alert_overlay.plane = FLOAT_PLANE

	for(var/mob/dead/observer/ghost in GLOB.player_list)
		if(!ghost.client)
			continue
		if(announce)
			to_chat(ghost, "<span class='ghostalert'>[message]</span>")
			window_flash(ghost.client)

		var/atom/movable/screen/alert/notify_action/alert = ghost.throw_alert(hostile_ghost_alert_category, /atom/movable/screen/alert/notify_action, override = TRUE, place_first = TRUE)
		if(!alert || alert.target == hostile_ghost_spawner)
			continue
		if(ghost.client.prefs?.UI_style)
			alert.icon = ui_style2icon(ghost.client.prefs.UI_style)
		alert.name = "Виртуальный домен"
		alert.desc = message
		alert.action = NOTIFY_ATTACK
		alert.target = hostile_ghost_spawner
		alert.cut_overlays()
		alert.add_overlay(alert_overlay)

/obj/machinery/quantum_server/proc/materialize_hostile_ghost(mob/living/spawned)
	if(QDELETED(spawned))
		return

	var/turf/spawn_turf = get_turf(spawned)
	if(!spawn_turf)
		return
	var/mutable_appearance/transform_scanline = mutable_appearance('modular_splurt/icons/effects/effects.dmi', "transform_effect", color = "#00E5FF")

	var/obj/effect/overlay/materialization = new(spawn_turf)
	materialization.icon = null
	materialization.icon_state = null
	materialization.layer = MOB_LAYER
	materialization.plane = spawned.plane
	materialization.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	materialization.transformation_animation(spawned, time = 3 SECONDS, transform_overlay = transform_scanline, reset_after = TRUE, replace_icon = FALSE)

	spawned.Immobilize(3 SECONDS, ignore_canstun = TRUE)
	spawned.alpha = 0
	addtimer(CALLBACK(src, PROC_REF(finish_hostile_ghost_materialization), spawned, materialization), 3 SECONDS)

	do_sparks(5, FALSE, spawn_turf)
	playsound(spawn_turf, 'sound/effects/phasein.ogg', 60, TRUE)

/obj/machinery/quantum_server/proc/finish_hostile_ghost_materialization(mob/living/spawned, atom/movable/materialization)
	if(!QDELETED(materialization))
		materialization.alpha = 0
		qdel(materialization)
	if(QDELETED(spawned))
		return
	spawned.alpha = 255


/obj/machinery/quantum_server/proc/attempt_spawn_cache(list/possible_turfs)
	if(!length(possible_turfs))
		return TRUE

	shuffle_inplace(possible_turfs)
	var/turf/chosen_turf
	for(var/turf/candidate as anything in possible_turfs)
		var/turf/candidate_turf = validate_turf(candidate)
		if(!isnull(candidate_turf) && is_turf_in_domain(candidate_turf))
			chosen_turf = candidate_turf
			break

	if(isnull(chosen_turf))
		return FALSE

	new /obj/structure/closet/crate/secure/bitrunning/encrypted(chosen_turf)
	return TRUE

/obj/machinery/quantum_server/proc/attempt_spawn_curiosity(list/possible_turfs)
	if(!length(possible_turfs))
		return FALSE

	if(generated_domain.secondary_loot_generated >= counterlist_sum(generated_domain.secondary_loot))
		return FALSE

	shuffle_inplace(possible_turfs)
	var/turf/chosen_turf
	for(var/turf/candidate as anything in possible_turfs)
		var/turf/candidate_turf = validate_turf(candidate)
		if(!isnull(candidate_turf) && is_turf_in_domain(candidate_turf))
			chosen_turf = candidate_turf
			// validate_turf мог вернуть соседнюю клетку; исходную всё равно убираем,
			// иначе цикл в load_map_items будет выбирать её повторно.
			possible_turfs -= candidate
			break

	if(isnull(chosen_turf))
		return null

	new /obj/item/storage/lockbox/bitrunning/encrypted(chosen_turf)
	return chosen_turf

/obj/machinery/quantum_server/proc/generate_avatar(turf/destination, datum/outfit/netsuit, datum/preferences/prefs, load_loadout = FALSE, appearance_only = FALSE)
	var/mob/living/carbon/human/avatar = new(destination)

	if(!isnull(prefs) && !isnull(prefs.pref_species))
		if(appearance_only)
			prefs.copy_appearance_to(avatar)
		else
			prefs.copy_to(avatar, initial_spawn = TRUE)
	ADD_TRAIT(avatar, TRAIT_CANNOT_CRYSTALIZE, "Bitrunning")
	avatar.make_virtual_mob()
	var/outfit_path = generated_domain.forced_outfit || netsuit
	var/datum/outfit/to_wear = new outfit_path()

	to_wear.belt = /obj/item/bitrunning_host_monitor
	to_wear.ears = null
	to_wear.glasses = null
	to_wear.gloves = null
	to_wear.l_pocket = null
	to_wear.r_pocket = null
	to_wear.suit_store = null

	avatar.equipOutfit(to_wear, visualsOnly = TRUE)

	if(!generated_domain.forced_outfit)
		for(var/obj/thing in avatar.held_items)
			qdel(thing)

	if(load_loadout && !isnull(prefs))
		SSjob.equip_loadout(null, avatar, bypass_prereqs = TRUE, can_drop = TRUE, preferences_source = prefs)

	if(isnull(avatar.wear_suit))
		var/obj/item/clothing/suit/armor/vest/vest = new(get_turf(avatar))
		if(!avatar.equip_to_slot_if_possible(vest, ITEM_SLOT_OCLOTHING))
			qdel(vest)

	var/obj/item/clothing/under/avatar_uniform = avatar.w_uniform
	if(istype(avatar_uniform))
		avatar_uniform.sensor_flags = NONE
		avatar_uniform.has_sensor = NO_SENSORS
		avatar_uniform.sensor_mode = SENSOR_OFF
		avatar_uniform.sensor_mode_intended = SENSOR_OFF
		avatar_uniform.refresh_wearer_sensors()

	var/obj/item/storage/backpack/bag = avatar.back
	if(istype(bag))
		new /obj/item/storage/box/survival(bag)
		new /obj/item/stack/medical/mesa_tactical(bag)
		new /obj/item/flashlight(bag)
		if(!istype(avatar.belt, /obj/item/bitrunning_host_monitor))
			new /obj/item/bitrunning_host_monitor(bag)

	var/obj/item/card/id/outfit_id = avatar.wear_id
	if(outfit_id)
		outfit_id.registered_account = new /datum/bank_account(avatar.real_name)
		outfit_id.registered_name = avatar.real_name
		outfit_id.assignment = "Bit Avatar"
		outfit_id.special_assignment = "bitavatar"
		outfit_id.update_label()

	avatar.AddComponent( \
		/datum/component/simple_bodycam, \
		camera_name = "bitrunner bodycam", \
		c_tag = "Avatar [avatar.real_name]", \
		network = BITRUNNER_CAMERA_NET, \
		emp_proof = TRUE, \
	)

	return avatar

/obj/machinery/quantum_server/proc/load_mob_segments()
	if(!length(generated_domain.mob_modules))
		return TRUE

	var/current_index = 1
	shuffle_inplace(generated_domain.mob_modules)

	for(var/obj/effect/landmark/bitrunning/mob_segment/landmark in domain_landmarks())
		if(QDELETED(landmark))
			continue
		if(!is_turf_in_domain(get_turf(landmark)))
			continue

		var/path
		if(generated_domain.modular_unique_mobs)
			if(current_index > length(generated_domain.mob_modules))
				stack_trace("vdom: mobs segments are set to unique, but there are more landmarks than available segments")
				return FALSE
			path = generated_domain.mob_modules[current_index]
			current_index += 1
		else
			path = pick(generated_domain.mob_modules)

		var/datum/modular_mob_segment/segment = new path()
		var/list/mob_spawns = landmark.spawn_mobs(get_turf(landmark), segment)
		if(length(mob_spawns))
			mutation_candidate_refs += mob_spawns
			for(var/datum/weakref/spawn_ref as anything in mob_spawns)
				var/mob/living/spawned_mob = spawn_ref.resolve()
				if(spawned_mob && !QDELETED(spawned_mob))
					soften_domain_mob(spawned_mob)
					spawned_mob.AddComponent(/datum/component/virtual_entity, src)

		qdel(landmark)
		qdel(segment)

	return TRUE

/obj/machinery/quantum_server/proc/stock_gear(mob/living/carbon/human/avatar, mob/living/carbon/human/neo, datum/lazy_template/virtual_domain/generated_domain)
	var/domain_forbids_flags = generated_domain.domain_flags

	var/import_ban = list()
	var/disk_ban = list()
	if(domain_forbids_flags & DOMAIN_FORBIDS_ITEMS)
		import_ban += "провезённое цифровое снаряжение"
		disk_ban += "предметы"
	if(domain_forbids_flags & DOMAIN_FORBIDS_ABILITIES)
		import_ban += "импортированные способности"
		disk_ban += "силы"

	if(length(import_ban))
		to_chat(neo, span_warning("Этот домен запрещает использование [english_list(import_ban)]; внешне загруженные [english_list(disk_ban)] не будут выданы!"))

	var/return_flags = NONE
	for(var/obj/item/disk/bitrunning/disk in neo.GetAllContents(/obj/item/disk/bitrunning))
		return_flags |= disk.load_onto_avatar(neo, avatar, domain_forbids_flags)

	if(return_flags & BITRUNNER_GEAR_LOAD_FAILED)
		to_chat(neo, span_warning("Один из внешних источников данных не смог загрузиться. Проверьте пересекающиеся или неактивные диски."))
	if(return_flags & BITRUNNER_GEAR_LOAD_BLOCKED)
		to_chat(neo, span_warning("Один из внешних источников данных заблокирован. Проверьте ограничения домена."))

/obj/machinery/quantum_server/proc/on_broken(datum/source)
	SIGNAL_HANDLER

	sever_connections()

/obj/machinery/quantum_server/proc/on_delete(datum/source)
	SIGNAL_HANDLER

	sever_connections()

	if(generated_domain)
		scrub_vdom()

	if(is_ready)
		return
	// Если сервер удаляют во время перезарядки, плату нужно изъять.
	var/obj/item/circuitboard/machine/quantum_server/circuit = locate(/obj/item/circuitboard/machine/quantum_server) in contents
	if(circuit)
		qdel(circuit)

/obj/machinery/quantum_server/proc/on_goal_turf_entered(datum/source, atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	SIGNAL_HANDLER

	var/obj/machinery/byteforge/chosen_forge = get_random_nearby_forge()
	if(QDELETED(chosen_forge))
		return

	if((obj_flags & EMAGGED) && isliving(arrived))
		var/mob/living/creature = arrived

		if(!creature.mind?.has_antag_datum(/datum/antagonist/bitrunning_glitch, check_subtypes = TRUE))
			return

		INVOKE_ASYNC(src, PROC_REF(station_spawn), arrived, chosen_forge)
		return

	if(istype(arrived, /obj/structure/closet/crate/secure/bitrunning/encrypted))
		generate_loot(arrived, chosen_forge)
		return

	if(istype(arrived, /obj/item/storage/lockbox/bitrunning/encrypted))
		generate_secondary_loot(arrived, chosen_forge)
		return

/obj/machinery/quantum_server/proc/on_goal_turf_examined(datum/source, mob/examiner, list/examine_text)
	SIGNAL_HANDLER

	examine_text += span_info("Под вашим взглядом пол едва пульсирует потоками закодированных данных.")
	examine_text += span_info("Похоже, это часть места, предназначенного для получения зашифрованных грузов.")

/obj/machinery/quantum_server/proc/soften_domain_mob(mob/living/creature)
	if(QDELETED(creature) || !isliving(creature))
		return

	var/is_boss = istype(creature, /mob/living/simple_animal/hostile/megafauna)
	var/difficulty = generated_domain?.difficulty || 0
	var/health_factor = is_boss ? 0.3 + difficulty * 0.1 : 0.55
	var/min_health = is_boss ? 250 : 20
	var/new_max_health = max(min_health, round(creature.maxHealth * health_factor))
	if(creature.maxHealth > new_max_health)
		creature.maxHealth = new_max_health
		creature.health = min(creature.health, new_max_health)
		creature.updatehealth()

	if(!istype(creature, /mob/living/simple_animal/hostile))
		return

	var/mob/living/simple_animal/hostile/hostile = creature
	var/damage_factor = is_boss ? 0.6 : 0.7
	hostile.melee_damage_lower = round(hostile.melee_damage_lower * damage_factor)
	hostile.melee_damage_upper = max(hostile.melee_damage_lower, round(hostile.melee_damage_upper * damage_factor))

	if(is_boss)
		hostile.obj_damage = round(hostile.obj_damage * 0.5)
		hostile.armour_penetration = min(hostile.armour_penetration, 10)
		hostile.ranged_cooldown_time = round(hostile.ranged_cooldown_time * 1.5)
	else if(hostile.ranged)
		hostile.ranged_cooldown_time = round(hostile.ranged_cooldown_time * 1.25)

/obj/machinery/quantum_server/proc/on_template_loaded(datum/lazy_template/source, list/created_atoms)
	SIGNAL_HANDLER

	var/list/spawners_to_remove = list()

	for(var/thing in created_atoms)
		if(isliving(thing))
			var/mob/living/creature = thing

			if(istype(creature, /mob/living/simple_animal/hostile/megafauna))
				var/mob/living/simple_animal/hostile/megafauna/boss = creature
				boss.make_virtual_megafauna(src)
				domain_boss_refs.Add(WEAKREF(creature))
			else
				mutation_candidate_refs.Add(WEAKREF(creature))

			soften_domain_mob(creature)
			creature.AddComponent(/datum/component/virtual_entity, src)
			continue

		if(istype(thing, /obj/effect/mob_spawn/human/virtual_domain))
			if(generated_domain.announce_to_ghosts)
				var/turf/anchor = get_turf(thing)
				if(anchor && isopenturf(anchor))
					generated_domain.ghost_spawn_anchors += anchor
				spawners_to_remove += thing
				continue
			generated_domain.ghost_spawners += thing
			RegisterSignal(thing, COMSIG_GHOSTROLE_SPAWNED, PROC_REF(on_threat_created))
			continue

	UnregisterSignal(source, COMSIG_LAZY_TEMPLATE_LOADED)

	generated_domain.setup_domain(created_atoms)

	for(var/obj/effect/mob_spawn/human/virtual_domain/spawner as anything in spawners_to_remove)
		qdel(spawner)

/obj/machinery/quantum_server/proc/on_threat_created(datum/source, mob/living/threat)
	SIGNAL_HANDLER

	if(QDELETED(threat))
		return
	add_threats(threat)
	register_domain_death(threat)

/obj/machinery/quantum_server/proc/register_domain_death(mob/living/spawned)
	if(!generated_domain?.death_points)
		return
	RegisterSignal(spawned, COMSIG_LIVING_DEATH, PROC_REF(on_domain_creature_death))

/obj/machinery/quantum_server/proc/on_domain_creature_death(datum/source, gibbed)
	SIGNAL_HANDLER

	if(generated_domain)
		generated_domain.add_points(1)

/obj/machinery/quantum_server/proc/add_threats(mob/living/threat)
	spawned_threat_refs.Add(WEAKREF(threat))
	SEND_SIGNAL(src, COMSIG_BITRUNNER_THREAT_CREATED)
	threat.AddComponent(/datum/component/virtual_entity, src)

/obj/machinery/quantum_server/proc/get_antagonist_role()
	var/static/list/glitch_roles
	if(isnull(glitch_roles))
		glitch_roles = subtypesof(/datum/antagonist/bitrunning_glitch)
	var/list/available = list()

	for(var/datum/antagonist/bitrunning_glitch/subtype as anything in glitch_roles)
		if(threat >= initial(subtype.threat))
			available += subtype

	if(!length(available))
		return
	shuffle_inplace(available)
	var/datum/antagonist/bitrunning_glitch/chosen = pick(available)

	threat -= initial(chosen.threat) * 0.5

	return chosen

/obj/machinery/quantum_server/proc/get_mutation_target()
	// Список уже перемешан в validate_mutation_candidates, поэтому берём первый живой.
	for(var/datum/weakref/target_ref as anything in mutation_candidate_refs)
		var/mob/living/resolved = target_ref?.resolve()
		if(!isnull(resolved) && !QDELETED(resolved))
			return resolved

	return null

/obj/machinery/quantum_server/proc/remove_threat(mob/living/threat)
	spawned_threat_refs.Remove(WEAKREF(threat))

/obj/machinery/quantum_server/proc/setup_glitch(datum/antagonist/bitrunning_glitch/forced_role)
	if(!validate_mutation_candidates())
		return

	var/mob/living/mutation_target = get_mutation_target()
	if(isnull(mutation_target))
		return

	var/datum/antagonist/bitrunning_glitch/chosen_role = forced_role || get_antagonist_role()
	if(isnull(chosen_role))
		return

	var/atom/thing = mutation_target
	thing.create_digital_aura()

	var/role_name = initial(chosen_role.name)
	var/list/mob/candidates = pollCandidatesForMob(
		"<span class='ooc'>В виртуальном домене появляется временная роль антагониста.</span>\
		\n<span class='boldnotice'>По завершении вы вернётесь в прежнее тело.</span>\
		\nРоль: [role_name]",
		ROLE_GLITCH,
		null,
		ROLE_GLITCH,
		20 SECONDS,
		mutation_target,
		POLL_IGNORE_GLITCH,
		priority_check = FALSE,
	)
	var/mob/chosen_one = length(candidates) ? pick(candidates) : null
	return spawn_glitch(chosen_role, mutation_target, chosen_one)

/obj/machinery/quantum_server/proc/spawn_glitch(datum/antagonist/bitrunning_glitch/chosen_role, mob/living/mutation_target, mob/dead/observer/ghost)
	if(QDELETED(mutation_target) || isnull(chosen_role))
		return

	if(QDELETED(src) || isnull(ghost) || isnull(generated_domain) || !is_ready || !is_operational)
		var/atom/thing = mutation_target
		thing.remove_digital_aura()
		return

	var/role_name = initial(chosen_role.name)

	var/mob/living/new_mob
	switch(role_name)
		if(ROLE_NETGUARDIAN)
			new_mob = new /mob/living/simple_animal/hostile/netguardian(mutation_target.loc)
		else
			new_mob = new /mob/living/carbon/human(mutation_target.loc)

	mutation_target.gib()

	var/datum/mind/ghost_mind = ghost.mind
	new_mob.ckey = ghost.ckey

	if(ghost_mind)
		new_mob.AddComponent(/datum/component/temporary_body, ghost_mind, ghost_mind.current, TRUE)

	var/datum/mind/antag_mind = new_mob.mind
	antag_mind.add_antag_datum(chosen_role)
	antag_mind.assigned_role = ROLE_GLITCH

	playsound(new_mob, 'sound/magic/Ethereal_Exit.ogg', 50, vary = TRUE)
	message_admins("[ADMIN_LOOKUPFLW(new_mob)] стал виртуальным антагонистом по событию.")

	add_threats(new_mob)
	return new_mob

/obj/machinery/quantum_server/proc/station_spawn(mob/living/antag, obj/machinery/byteforge/chosen_forge)
	if(QDELETED(antag) || QDELETED(chosen_forge) || QDELETED(src))
		return

	antag.balloon_alert(antag, "сканирование...")
	chosen_forge.setup_particles(angry = TRUE)
	SEND_SIGNAL(src, COMSIG_BITRUNNER_STATION_SPAWN)

	var/timeout = 2 SECONDS
	if(!ishuman(antag))
		timeout = 10 SECONDS

	if(!do_after(antag, timeout) || QDELETED(chosen_forge) || QDELETED(antag) || QDELETED(src) || !is_ready || !is_operational)
		if(!QDELETED(chosen_forge))
			chosen_forge.setup_particles()
		return

	var/datum/component/glitch/effect = antag.AddComponent(/datum/component/glitch, \
		server = src, \
		forge = chosen_forge, \
	)

	if(QDELETED(effect) || QDELETED(chosen_forge) || QDELETED(antag) || QDELETED(src) || !is_ready || !is_operational)
		if(!QDELETED(chosen_forge))
			chosen_forge.setup_particles()
		if(!QDELETED(effect))
			qdel(effect)
		return

	chosen_forge.flicker(angry = TRUE)
	if(!do_after(antag, 1 SECONDS) || QDELETED(chosen_forge) || QDELETED(antag) || QDELETED(src) || !is_ready || !is_operational)
		if(!QDELETED(chosen_forge))
			chosen_forge.setup_particles()
		if(!QDELETED(effect))
			qdel(effect)
		return

	chosen_forge.flash()

	if(QDELETED(effect) || !effect.activate())
		if(!QDELETED(chosen_forge))
			chosen_forge.setup_particles()
		if(!QDELETED(effect))
			qdel(effect)
		return

	if(ishuman(antag))
		reset_equipment(antag)

	var/datum/antagonist/antag_datum = antag.mind?.has_antag_datum(/datum/antagonist/bitrunning_glitch)
	if(istype(antag_datum))
		antag_datum.show_in_check_antagonists = TRUE

	var/datum/component/temp_body = antag.GetComponent(/datum/component/temporary_body)
	if(temp_body)
		qdel(temp_body)

	do_teleport(antag, get_turf(chosen_forge), forced = TRUE, asoundin = 'sound/magic/Ethereal_Enter.ogg', asoundout = 'sound/magic/Ethereal_Exit.ogg', channel = TELEPORT_CHANNEL_QUANTUM)

/obj/machinery/quantum_server/proc/validate_mutation_candidates()
	var/list/datum/weakref/valid_refs = list()
	for(var/datum/weakref/creature_ref as anything in mutation_candidate_refs)
		var/mob/living/creature = creature_ref?.resolve()
		if(isnull(creature) || QDELETED(creature) || creature.mind)
			continue
		valid_refs += creature_ref

	mutation_candidate_refs = valid_refs

	if(!length(mutation_candidate_refs))
		return FALSE

	shuffle_inplace(mutation_candidate_refs)

	return TRUE

#define MAX_DISTANCE 4

/obj/machinery/quantum_server/proc/cool_off()
	is_ready = TRUE
	update_appearance()
	balloon_alert_to_viewers("перезарядка завершена")

/obj/machinery/quantum_server/proc/get_avatar_data()
	var/list/hosted_avatars = list()

	for(var/datum/component/avatar_connection/connection as anything in get_active_avatar_connections())
		var/mob/living/creature = connection.parent
		var/mob/living/pilot = connection.old_body_ref?.resolve()
		if(QDELETED(creature))
			continue
		if(QDELETED(pilot))
			pilot = null

		hosted_avatars += list(list(
			"health" = creature.health,
			"name" = creature.name,
			"pilot" = pilot,
			"brute" = creature.getBruteLoss(),
			"burn" = creature.getFireLoss(),
			"tox" = creature.getToxLoss(),
			"oxy" = creature.getOxyLoss(),
		))

	return hosted_avatars

/obj/machinery/quantum_server/proc/get_avatar_destination() as /atom
	if(!length(exit_turfs))
		return

	var/turf/exit_tile
	for(var/turf/dest_turf in exit_turfs)
		if(!locate(/obj/structure/hololadder) in dest_turf)
			exit_tile = dest_turf
			break

	// Все выходы уже заняты голограммами — переиспользуем один из них.
	// Иначе после нескольких подключений сервер навсегда отвечал "нет пропускной способности".
	if(isnull(exit_tile))
		return pick(exit_turfs)

	var/obj/structure/hololadder/wayout = new(exit_tile, src)
	if(isnull(wayout))
		return

	hololadders += wayout
	retries_spent += 1

	return wayout

/obj/machinery/quantum_server/proc/get_random_nearby_forge()
	var/list/nearby_forges = list()

	for(var/obj/machinery/byteforge/forge in oview(MAX_DISTANCE, src))
		if(!QDELETED(forge))
			nearby_forges += forge

	if(!length(nearby_forges))
		return null
	return pick(nearby_forges)

/obj/machinery/quantum_server/proc/get_random_domain_id()
	if(points < 1)
		return

	var/list/random_domains = list()

	for(var/datum/lazy_template/virtual_domain/available as anything in SSbitrunning.all_domains)
		var/init_cost = available.cost

		if(!(available.domain_flags & DOMAIN_TEST_ONLY) && \
			init_cost <= points && \
			init_cost > BITRUNNER_COST_NONE && \
			init_cost < BITRUNNER_COST_EXTREME \
		)
			random_domains.Add(available)

	if(!length(random_domains))
		return
	shuffle_inplace(random_domains)
	var/datum/lazy_template/virtual_domain/selected = pick(random_domains)

	return selected.key

/obj/machinery/quantum_server/proc/reset_equipment(mob/living/carbon/human/person)
	for(var/obj/item in person.get_equipped_items(TRUE))
		qdel(item)

	var/datum/antagonist/bitrunning_glitch/antag_datum = locate(/datum/antagonist/bitrunning_glitch) in person.mind?.antag_datums
	if(isnull(antag_datum?.preview_outfit))
		return

	person.equipOutfit(antag_datum.preview_outfit)

	antag_datum.fix_agent_id(FALSE)

/obj/machinery/quantum_server/proc/sever_connections()
	if(isnull(generated_domain) || !length(get_active_avatar_connections()))
		return

	SEND_SIGNAL(src, COMSIG_BITRUNNER_QSRV_SEVER)

/obj/machinery/quantum_server/proc/spark_at_location(obj/cache)
	playsound(cache, 'sound/magic/blink.ogg', 50, vary = TRUE)
	do_sparks(5, FALSE, get_turf(cache))

/obj/machinery/quantum_server/proc/start_new_connection(mob/living/carbon/human/neo, datum/outfit/netsuit) as /mob/living/carbon/human
	if(isnull(generated_domain))
		return
	var/atom/entry_atom = get_avatar_destination()
	if(isnull(entry_atom))
		return
	var/datum/preferences/pref
	var/load_loadout = FALSE
	var/appearance_only = FALSE
	var/obj/item/disk/bitrunning/prefs/prefdisk
	for(var/obj/item/disk/bitrunning/prefs/candidate in neo.GetAllContents(/obj/item/disk/bitrunning/prefs))
		if(candidate.loaded_preference)
			prefdisk = candidate
			break
	if(isnull(prefdisk))
		prefdisk = locate(/obj/item/disk/bitrunning/prefs) in neo.GetAllContents()

	if(prefdisk)
		load_loadout = prefdisk.include_loadout
		appearance_only = prefdisk.appearance_only
		var/datum/preferences/loaded_pref = prefdisk.loaded_preference
		if(!QDELETED(loaded_pref))
			pref = loaded_pref
	var/mob/living/carbon/new_avatar = generate_avatar(get_turf(entry_atom), netsuit, prefs = pref, load_loadout = load_loadout, appearance_only = appearance_only)
	if(!isnull(new_avatar) && generated_domain?.death_points)
		RegisterSignal(new_avatar, COMSIG_LIVING_DEATH, PROC_REF(on_domain_creature_death))

	return new_avatar

/obj/machinery/quantum_server/proc/toggle_broadcast()
	if(!COOLDOWN_FINISHED(src, broadcast_toggle_cd))
		return FALSE

	broadcasting = !broadcasting

	if(generated_domain)
		COOLDOWN_START(src, broadcast_toggle_cd, 5 SECONDS)
		set_network_broadcast_status(BITRUNNER_CAMERA_NET, broadcasting)
	return TRUE

/obj/machinery/quantum_server/proc/validate_turf(turf/chosen_turf)
	if(isnull(chosen_turf))
		return null

	if(!chosen_turf.is_blocked_turf())
		return chosen_turf

	for(var/turf/tile in get_adjacent_open_turfs(chosen_turf))
		if(!tile.is_blocked_turf())
			return tile

	return null

#undef MAX_DISTANCE
