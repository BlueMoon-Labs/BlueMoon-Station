/// Admin-selectable: occupies a slot in the admin queue / random roll with no effect (useful to dilute random events).
/datum/shuttle_event/hyperspace_nothing
	name = "Ничего"
	event_probability = 90

/datum/shuttle_event/hyperspace_nothing/event_process()
	if(!active)
		if(world.time < activate_at)
			return FALSE
		active = TRUE
	return SHUTTLE_EVENT_CLEAR

/datum/shuttle_event/simple_spawner/inteq_raid
	name = "Оперативники ИнтеКью (автостоп по гиперпространству)"
	admin_forceable = TRUE
	spawning_list = list(/mob/living/simple_animal/hostile/inteq/ranged/smg/space/stormtrooper = 3)
	spawning_flags = SHUTTLE_EVENT_HIT_SHUTTLE
	event_probability = 10
	spawn_probability_per_process = 5
	activation_fraction = 0.2
	remove_from_list_when_spawned = TRUE
	self_destruct_when_empty = TRUE
	spawns_per_spawn = 3
	var/raid_announced = FALSE

/datum/shuttle_event/simple_spawner/inteq_raid/post_spawn(atom/movable/spawnee)
	. = ..()
	if(raid_announced)
		return
	raid_announced = TRUE
	// Налёт ИнтеКью направлен на эвакуационный шаттл — увеличиваем его таймер на 120 секунд.
	// Берём emergency shuttle напрямую (надёжнее, чем через port события), с фоллбэком на
	// поиск через область порта на случай, если SSshuttle.emergency ещё не назначен.
	var/obj/docking_port/mobile/emergency/emergency = SSshuttle.emergency
	var/obj/docking_port/mobile/S = emergency
	if(!S && port)
		var/area/A = get_area(port)
		S = A ? SSshuttle.get_containing_shuttle(A) : null
	if(S && !emergency?.swarmer_evacuation)
		S.setTimer(S.timeLeft(1) + 120 SECONDS)
	priority_announce(
		"Перехвачен сигнал: к аварийному шаттлу сближается десант ИнтеКью. Зафиксирована попытка угона - шаттл пытаются украсть.",
		null,
		"shuttledock",
		"Priority",
	)
