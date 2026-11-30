/// Carp pass by or through the shuttle during hyperspace (tg-style CARPTIDE)
/datum/shuttle_event/simple_spawner/carp
	name = "Косяк карпов (опасно!)"
	event_probability = 15
	activation_fraction = 0.2
	spawning_list = list(/mob/living/simple_animal/hostile/carp = 12, /mob/living/simple_animal/hostile/carp/megacarp = 3)
	spawning_flags = SHUTTLE_EVENT_HIT_SHUTTLE | SHUTTLE_EVENT_MISS_SHUTTLE
	spawn_probability_per_process = 20
	remove_from_list_when_spawned = TRUE
	self_destruct_when_empty = TRUE

/datum/shuttle_event/simple_spawner/carp/friendly
	name = "Косяк карпов (безобидно)"
	event_probability = 70
	activation_fraction = 0.1
	spawning_list = list(/mob/living/simple_animal/hostile/carp/shuttle_passive = 1)
	spawning_flags = SHUTTLE_EVENT_HIT_SHUTTLE | SHUTTLE_EVENT_MISS_SHUTTLE
	/// Was 2 @ 100% every SS shuttle tick — hundreds of mobs per flight and MC stalls (DEFCON).
	spawns_per_spawn = 1
	spawn_probability_per_process = 35
	remove_from_list_when_spawned = FALSE
	var/hit_the_shuttle_chance = 40
	/// Stop spawning after this many carps; otherwise the event never ends and can freeze MC.
	var/spawns_done = 0
	var/max_spawns_total = 36

/datum/shuttle_event/simple_spawner/carp/friendly/event_process()
	if(spawns_done >= max_spawns_total)
		return SHUTTLE_EVENT_CLEAR
	return ..()

/datum/shuttle_event/simple_spawner/carp/friendly/spawn_movable(spawn_type)
	if(spawns_done >= max_spawns_total)
		return
	if(..(spawn_type))
		spawns_done++

/datum/shuttle_event/simple_spawner/carp/friendly/start_up_event(evacuation_duration)
	. = ..()
	// Spread picks so the school doesn't all share one turf / one row feel every tick.
	if(length(spawning_turfs_hit))
		shuffle_inplace(spawning_turfs_hit)
	if(length(spawning_turfs_miss))
		shuffle_inplace(spawning_turfs_miss)

/datum/shuttle_event/simple_spawner/carp/friendly/get_spawn_turf()
	var/list/L = prob(hit_the_shuttle_chance) ? spawning_turfs_hit : spawning_turfs_miss
	if(!length(L))
		L = spawning_turfs_hit + spawning_turfs_miss
	if(!length(L))
		return null
	return pick(L)

/datum/shuttle_event/simple_spawner/carp/friendly/personal_space_invader
	name = "Косяк карпов (толкаются в шаттле)"
	event_probability = 60
	activation_fraction = 0.45
	hit_the_shuttle_chance = 100

/datum/shuttle_event/simple_spawner/carp/magic
	name = "Волшебные карпы (опасно!)"
	event_probability = 50
	activation_fraction = 0.2
	spawning_list = list(
		/mob/living/simple_animal/hostile/carp/ranged = 10,
		/mob/living/simple_animal/hostile/carp/ranged/chaos = 4,
	)
	spawning_flags = SHUTTLE_EVENT_HIT_SHUTTLE | SHUTTLE_EVENT_MISS_SHUTTLE
	spawn_probability_per_process = 18
	remove_from_list_when_spawned = TRUE
	self_destruct_when_empty = TRUE

/datum/shuttle_event/simple_spawner/carp/boarding
	name = "Космические карпы (игроки)"
	spawning_flags = SHUTTLE_EVENT_HIT_SHUTTLE
	event_probability = 20
	spawn_probability_per_process = 10
	activation_fraction = 0.4
	spawns_per_spawn = 9

/datum/shuttle_event/simple_spawner/carp/boarding/New(obj/docking_port/mobile/port)
	. = ..()
	var/static/list/carp_weights = list(
		/mob/living/simple_animal/hostile/carp = 10,
		/mob/living/simple_animal/hostile/carp/megacarp = 2,
		/mob/living/simple_animal/hostile/carp/ranged = 2,
		/mob/living/simple_animal/hostile/carp/ranged/chaos = 1,
	)
	spawning_list = list()
	for(var/i in 1 to spawns_per_spawn)
		var/spawn_type = pickweight(carp_weights)
		spawning_list[spawn_type] = (spawning_list[spawn_type] || 0) + 1
