/datum/shuttle_event/simple_spawner/imp
	name = "Импы гиперпространства"
	spawning_list = list(/mob/living/simple_animal/imp = 12)
	spawning_flags = SHUTTLE_EVENT_HIT_SHUTTLE
	event_probability = 40
	spawn_probability_per_process = 10
	activation_fraction = 0.2
	remove_from_list_when_spawned = TRUE
	self_destruct_when_empty = TRUE
	spawns_per_spawn = 12

/datum/shuttle_event/simple_spawner/imp/start_up_event(evacuation_duration)
	. = ..()
	if(length(spawning_turfs_hit))
		shuffle_inplace(spawning_turfs_hit)

/datum/shuttle_event/simple_spawner/imp/get_spawn_turf()
	if(!length(spawning_turfs_hit))
		return null
	return pick(spawning_turfs_hit)
