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

	var/turf/open/turf = locate() in RANGE_TURFS(1, AI)

	// Why the fuck is the station AI completely blocked
	var/turf/where = turf || get_turf(AI)

	// Creating AI shells for the AI.
	for(var/iteration in 1 to free_shells)
		var/mob/living/silicon/robot/shell/roundstart/free_borg = new(where)
		free_borg.TryConnectToAI(AI)

/mob/living/silicon/robot/shell/roundstart
	// Обычная оболочка получает батарею из рамы; стартовая должна появиться уже с ней.
	cell = /obj/item/stock_parts/cell/high
