/datum/job/ai/after_spawn(mob/living/silicon/ai/AI, client/player_client, latejoin)
	. = ..()
	setup_silicon_law_prefs(AI, player_client)

	if(latejoin)
		return

	spawn_roundstart_shells(AI)

/datum/job/ai/proc/spawn_roundstart_shells(mob/living/silicon/ai/AI)
	var/free_shells = CONFIG_GET(number/roundstart_ai_shells)
	if(!free_shells)
		return

	// На некоторых станциях между ядром и свободным полом стоит стеклянная дверь.
	var/turf/core_turf = get_turf(AI)
	var/list/spawn_turfs = list()
	for(var/turf/open/candidate in spiral_range_turfs(2, core_turf, orange = TRUE))
		if(candidate.loc != core_turf.loc || candidate.is_blocked_turf())
			continue
		if(!isfloorturf(candidate) && !(locate(/obj/structure/lattice/catwalk) in candidate))
			continue
		spawn_turfs += candidate
		if(length(spawn_turfs) >= free_shells)
			break

	// Даже в тесной камере выдаём все настроенные оболочки.
	if(!length(spawn_turfs))
		spawn_turfs += core_turf
	for(var/iteration in 1 to free_shells)
		var/turf/where = spawn_turfs[WRAP(iteration, 1, length(spawn_turfs) + 1)]
		var/mob/living/silicon/robot/shell/roundstart/free_borg = new(where)
		free_borg.TryConnectToAI(AI)

/mob/living/silicon/robot/shell/roundstart
	// Обычная оболочка получает батарею из рамы; стартовая должна появиться уже с ней.
	cell = /obj/item/stock_parts/cell/high
