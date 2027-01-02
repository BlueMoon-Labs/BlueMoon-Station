/mob/living/carbon/alien/humanoid/death(gibbed)
	if(stat == DEAD)
		return

	. = ..()

	update_mobility()
	update_icons()
	status_flags |= CANPUSH

//When the alien queen dies, all others must pay the price for letting her die.
/mob/living/carbon/alien/humanoid/royal/queen/death(gibbed)
	if(stat == DEAD)
		return

	for(var/mob/living/carbon/C in GLOB.alive_mob_list)
		if(C == src || C.training_origin != training_origin) //Not on ourselves, and only within the same hive.
			continue
		SEND_SIGNAL(C, COMSIG_CARBON_QUEEN_DIED, src)

	return ..()
