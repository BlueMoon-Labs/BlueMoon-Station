/datum/job/cyborg/after_spawn(mob/living/silicon/robot/R, client/player_client, latejoin)
	. = ..()
	if(!istype(R))
		return

	// К началу смены оба синтетика уже получили свои законы и управление.
	SSticker.OnRoundstart(CALLBACK(R, TYPE_PROC_REF(/mob/living/silicon/robot, connect_job_cyborg)))
