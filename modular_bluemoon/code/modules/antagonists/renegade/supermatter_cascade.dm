#define RENEGADE_CASCADE_RIFT_START_DELAY (5 SECONDS)
#define RENEGADE_CASCADE_SHUTTLE_DELAY (2 SECONDS)
#define RENEGADE_CASCADE_EXTRA_MASS_MIN 4
#define RENEGADE_CASCADE_EXTRA_MASS_MAX 6
#define RENEGADE_CASCADE_MASS_MIN_DISTANCE 30
#define RENEGADE_CASCADE_END_STAGE_DELAY (25 SECONDS)

GLOBAL_DATUM_INIT(renegade_supermatter_cascade, /datum/renegade_supermatter_cascade, new)

/datum/renegade_supermatter_cascade
	var/active = FALSE
	var/datum/weakref/evacuation_rift_ref
	var/datum/weakref/emergency_shuttle_ref
	var/emergency_shuttle_mode
	var/emergency_shuttle_time_remaining = 0
	var/emergency_shuttle_last_timer_length = 0
	var/emergency_shuttle_had_timer = FALSE
	var/changed_emergency_shuttle_state = FALSE

/datum/renegade_supermatter_cascade/proc/start(turf/crystal_turf)
	if(active || !crystal_turf || !is_station_level(crystal_turf.z))
		return FALSE
	active = TRUE
	SSsecurity_level.set_level(SEC_LEVEL_DELTA)
	make_maint_all_access()
	for(var/obj/machinery/light/light as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/light))
		if(!is_station_level(light.z))
			continue
		if(prob(35))
			INVOKE_ASYNC(light, TYPE_PROC_REF(/obj/machinery/light, break_light_tube))
		else
			light.flicker(5 SECONDS)
	for(var/mob/player as anything in GLOB.player_list)
		SEND_SOUND(player, 'sound/effects/supermatter.ogg')
		if(isliving(player) && !isdead(player))
			var/mob/living/living_player = player
			to_chat(player, span_bolddanger("Всё вокруг вибрирует от мощной энергии. Это не сулит ничего хорошего."))
			SEND_SIGNAL(living_player, COMSIG_ADD_MOOD_EVENT, "delam", /datum/mood_event/delam)
	priority_announce(
		"На станции началось резонансное расслоение СМ. Пространство и гравитация нестабильны. Эвакуация обычным путём вскоре станет невозможной.",
		"Аварийный протокол СМ",
		'sound/misc/airraid.ogg',
		has_important_message = TRUE,
	)
	INVOKE_ASYNC(src, PROC_REF(run_cascade), crystal_turf)
	return TRUE

/datum/renegade_supermatter_cascade/proc/run_cascade(turf/crystal_turf)
	sleep(RENEGADE_CASCADE_SHUTTLE_DELAY)
	if(QDELETED(src) || !active)
		return
	emergency_shuttle_mode = SSshuttle.emergency.mode
	emergency_shuttle_ref = WEAKREF(SSshuttle.emergency)
	emergency_shuttle_had_timer = !!SSshuttle.emergency.timer
	emergency_shuttle_time_remaining = emergency_shuttle_had_timer ? max(0, SSshuttle.emergency.timer - world.time) : 0
	emergency_shuttle_last_timer_length = SSshuttle.emergency.last_timer_length
	changed_emergency_shuttle_state = emergency_shuttle_mode != SHUTTLE_ESCAPE && emergency_shuttle_mode != SHUTTLE_ENDGAME
	SSshuttle.registerHostileEnvironment(src)
	if(changed_emergency_shuttle_state)
		SSshuttle.emergency.mode = SHUTTLE_STRANDED
		SSshuttle.emergency.timer = null
	priority_announce(
		"Обнаружен сбой навигации аварийного шаттла. Связь потеряна, отправка эвакуации приостановлена.",
		"Система аварийного шаттла",
		'sound/misc/announce_dig.ogg',
		has_important_message = TRUE,
	)
	sleep(RENEGADE_CASCADE_RIFT_START_DELAY)
	if(QDELETED(src) || !active)
		return
	var/list/rift_spawn_turfs = list()
	for(var/atom/spawn_point as anything in GLOB.generic_event_spawns)
		var/turf/spawn_turf = get_turf(spawn_point)
		if(spawn_turf && is_station_level(spawn_turf.z) && !spawn_turf.density)
			rift_spawn_turfs += spawn_turf
	var/turf/rift_turf = length(rift_spawn_turfs) ? pick(rift_spawn_turfs) : get_safe_rift_fallback(crystal_turf)
	if(!rift_turf)
		INVOKE_ASYNC(src, TYPE_PROC_REF(/datum/renegade_supermatter_cascade, end_cascade))
		return
	var/obj/cascade_portal/rift = new(rift_turf)
	evacuation_rift_ref = WEAKREF(rift)
	RegisterSignal(rift, COMSIG_PARENT_QDELETING, PROC_REF(on_rift_deleting))
	priority_announce(
		"Эвакуация на шаттле невозможна. Открылся разлом эвакуации в районе [get_area_name(rift)]. Покиньте станцию через него.",
		"Аварийный протокол СМ",
		'sound/misc/airraid.ogg',
		has_important_message = TRUE,
	)
	new /obj/crystal_mass(crystal_turf)
	var/list/extra_mass_spawns = list()
	for(var/atom/spawn_point as anything in GLOB.generic_event_spawns)
		var/turf/spawn_turf = get_turf(spawn_point)
		if(!spawn_turf || !is_station_level(spawn_turf.z) || get_dist(spawn_turf, rift) < RENEGADE_CASCADE_MASS_MIN_DISTANCE)
			continue
		extra_mass_spawns |= spawn_turf
	var/mass_count = min(rand(RENEGADE_CASCADE_EXTRA_MASS_MIN, RENEGADE_CASCADE_EXTRA_MASS_MAX), length(extra_mass_spawns))
	for(var/index in 1 to mass_count)
		new /obj/crystal_mass(pick_n_take(extra_mass_spawns))

/datum/renegade_supermatter_cascade/proc/on_rift_deleting(obj/cascade_portal/source)
	SIGNAL_HANDLER
	if(evacuation_rift_ref != source.weak_reference)
		return
	evacuation_rift_ref = null
	INVOKE_ASYNC(src, TYPE_PROC_REF(/datum/renegade_supermatter_cascade, end_cascade))

/datum/renegade_supermatter_cascade/proc/get_safe_rift_fallback(turf/crystal_turf)
	for(var/turf/candidate in orange(1, crystal_turf))
		if(candidate.density || locate(/obj/crystal_mass) in candidate || locate(/obj/cascade_portal) in candidate)
			continue
		return candidate
	return null

/datum/renegade_supermatter_cascade/proc/end_cascade()
	restore_emergency_shuttle_state()
	priority_announce(
		"Разлом эвакуации разрушен. Спасательная операция больше невозможна.",
		"Аварийный протокол СМ",
		'sound/misc/airraid.ogg',
		has_important_message = TRUE,
	)
	sleep(RENEGADE_CASCADE_END_STAGE_DELAY)
	priority_announce(
		"Зафиксированы кристаллические очаги после резонансного сдвига. Кристаллическая масса быстро распространяется по станции.",
		"Наблюдательная служба Нанотрейзен",
		'sound/misc/airraid.ogg',
		has_important_message = TRUE,
	)
	sleep(RENEGADE_CASCADE_END_STAGE_DELAY)
	priority_announce("Все попытки эвакуации прекращены. Оставшимся на станции — прощайте.", "Центральное командование")
	if(SSshuttle.emergency.mode == SHUTTLE_ESCAPE)
		minor_announce("Резервный маршрут рассчитан. До прибытия шаттла: 15 секунд.", "Аварийный шаттл", TRUE)
		SSshuttle.emergency.setTimer(15 SECONDS)
		return
	sleep(10 SECONDS)
	SSticker.news_report = SUPERMATTER_CASCADE
	SSticker.force_ending = TRUE

/datum/renegade_supermatter_cascade/proc/restore_emergency_shuttle_state()
	if(!SSshuttle)
		return
	var/was_hostile_environment = !!SSshuttle.hostileEnvironments[src]
	var/obj/docking_port/mobile/emergency/original_shuttle = emergency_shuttle_ref?.resolve()
	if(changed_emergency_shuttle_state && original_shuttle && SSshuttle.emergency == original_shuttle)
		SSshuttle.emergency.mode = emergency_shuttle_mode
		if(emergency_shuttle_had_timer)
			SSshuttle.emergency.setTimer(emergency_shuttle_time_remaining)
		else
			SSshuttle.emergency.timer = null
		SSshuttle.emergency.last_timer_length = emergency_shuttle_last_timer_length
	if(was_hostile_environment)
		SSshuttle.clearHostileEnvironment(src)
	else
		SSshuttle.checkHostileEnvironment()
	changed_emergency_shuttle_state = FALSE
	emergency_shuttle_had_timer = FALSE
	emergency_shuttle_time_remaining = 0
	emergency_shuttle_last_timer_length = 0
	emergency_shuttle_ref = null

/datum/renegade_supermatter_cascade/Destroy()
	var/obj/cascade_portal/rift = evacuation_rift_ref?.resolve()
	if(rift && !QDELETED(rift))
		UnregisterSignal(rift, COMSIG_PARENT_QDELETING)
	evacuation_rift_ref = null
	restore_emergency_shuttle_state()
	return ..()

/obj/cascade_portal
	name = "Bluespace Rift"
	desc = "Пространство внутри разлома дрожит и распадается на светящиеся фрагменты."
	icon = 'icons/effects/effects.dmi'
	icon_state = "rift"
	anchored = TRUE
	density = TRUE
	appearance_flags = LONG_GLIDE
	light_color = COLOR_RED
	light_power = 0.7
	light_range = 15
	move_resist = INFINITY
	pixel_x = -96
	pixel_y = -96
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF | FREEZE_PROOF
	var/list/arrival_turfs

/obj/cascade_portal/Initialize(mapload)
	. = ..()
	arrival_turfs = list()
	for(var/turf/arrival_turf as anything in get_area_turfs(/area/centcom/evac))
		if(is_safe_turf(arrival_turf))
			arrival_turfs += arrival_turf
	message_admins("Разлом СМ создан в районе [get_area_name(src)].")
	log_game("Разлом резонансного каскада создан в районе [get_area_name(src)].")
	investigate_log("Разлом резонансного каскада создан.", INVESTIGATE_SUPERMATTER)

/obj/cascade_portal/Bumped(atom/movable/hit_object)
	if(!QDELETED(hit_object))
		consume(hit_object)
	return ..()

/obj/cascade_portal/proc/consume(atom/movable/consumed_object)
	if(isliving(consumed_object))
		if(!length(arrival_turfs))
			to_chat(consumed_object, span_warning("Разлом не находит безопасного места для эвакуации."))
			return FALSE
		consumed_object.visible_message(
			span_danger("[consumed_object] исчезает в ослепительной вспышке внутри разлома!"),
			span_userdanger("Мощный синий свет окутывает вас, и вы падаете на холодный пол по другую сторону разлома."),
			span_hear("Вы слышите резкий треск пространственного искажения."),
		)
		var/list/available_arrivals = arrival_turfs.Copy()
		var/turf/arrival_turf
		while(length(available_arrivals))
			arrival_turf = pick_n_take(available_arrivals)
			if(is_safe_turf(arrival_turf))
				break
			arrival_turf = null
		if(!arrival_turf)
			return FALSE
		var/mob/living/evacuee = consumed_object
		message_admins("[key_name_admin(evacuee)] эвакуирован через разлом СМ в [ADMIN_VERBOSEJMP(src)].")
		investigate_log("[key_name(evacuee)] эвакуирован через разлом.", INVESTIGATE_SUPERMATTER)
		evacuee.forceMove(arrival_turf)
		evacuee.Paralyze(10 SECONDS)
		evacuee.adjustBruteLoss(30)
		evacuee.flash_act(1, TRUE, TRUE)
		new /obj/effect/particle_effect/sparks(arrival_turf)
		playsound(arrival_turf, 'sound/effects/sparks1.ogg', 50, TRUE)
		return TRUE
	if(isitem(consumed_object))
		consumed_object.visible_message(span_danger("[consumed_object] ударяется о разлом и исчезает в его глубине."))
		qdel(consumed_object)
		return TRUE
	return FALSE

/obj/cascade_portal/Destroy()
	arrival_turfs = null
	return ..()

/obj/crystal_mass
	name = "crystal mass"
	desc = "Пульсирующая кристаллическая структура разрастается, раскалываясь и скрежеща при каждом движении."
	icon = 'icons/obj/supermatter.dmi'
	icon_state = "sm"
	density = TRUE
	anchored = TRUE
	opacity = FALSE
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF | FREEZE_PROOF
	light_power = 1
	light_range = 5
	light_color = COLOR_VIVID_YELLOW
	move_resist = INFINITY
	var/list/available_dirs = list(NORTH, SOUTH, EAST, WEST, UP, DOWN)
	var/next_growth_time = 0

/obj/crystal_mass/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)
	playsound(src, 'sound/effects/supermatter.ogg', 45, TRUE)

/obj/crystal_mass/process(delta_time)
	if(world.time < next_growth_time)
		return
	if(!length(available_dirs))
		return PROCESS_KILL
	next_growth_time = world.time + rand(0, 3 SECONDS)
	var/direction = pick_n_take(available_dirs)
	var/turf/next_turf = get_step_multiz(src, direction)
	if(!next_turf || locate(/obj/crystal_mass) in next_turf)
		return
	for(var/atom/movable/checked_atom as anything in next_turf.contents.Copy())
		if(QDELETED(checked_atom))
			continue
		if(isliving(checked_atom))
			var/mob/living/living_victim = checked_atom
			if(living_victim.incorporeal_move || living_victim.status_flags & GODMODE)
				continue
			living_victim.visible_message(
				span_danger("Кристаллическая масса накрывает [living_victim]. Тело вспыхивает и кристаллизуется изнутри!"),
				span_userdanger("Кристаллическая масса ударяет вас в грудь. Ослепительный свет заполняет зрение."),
			)
			living_victim.dust(force = TRUE)
		else if(istype(checked_atom, /obj/cascade_portal) || isitem(checked_atom))
			qdel(checked_atom)
	new /obj/crystal_mass(next_turf)

/obj/crystal_mass/singularity_act()
	return

/obj/crystal_mass/attack_tk(mob/user)
	if(!iscarbon(user))
		return
	var/mob/living/carbon/telekinetic = user
	to_chat(telekinetic, span_userdanger("Масса слишком плотная для телекинеза."))
	telekinetic.ghostize()
	var/obj/item/organ/brain/brain = locate(/obj/item/organ/brain) in telekinetic.internal_organs
	if(brain)
		brain.Remove()
		qdel(brain)
	return COMPONENT_CANCEL_ATTACK_CHAIN

/obj/crystal_mass/Destroy()
	STOP_PROCESSING(SSobj, src)
	available_dirs = null
	return ..()

#undef RENEGADE_CASCADE_RIFT_START_DELAY
#undef RENEGADE_CASCADE_SHUTTLE_DELAY
#undef RENEGADE_CASCADE_EXTRA_MASS_MIN
#undef RENEGADE_CASCADE_EXTRA_MASS_MAX
#undef RENEGADE_CASCADE_MASS_MIN_DISTANCE
#undef RENEGADE_CASCADE_END_STAGE_DELAY
