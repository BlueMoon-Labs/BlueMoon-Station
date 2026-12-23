/mob/living/carbon/alien/humanoid/drone
	name = "alien drone"
	caste = "d"
	maxHealth = 250
	health = 250
	icon = 'icons/Xeno/castes/drone.dmi'
	icon_state = "Drone Walking"
	meleeKnockdownPower = 80
	pixel_x = -11

/mob/living/carbon/alien/humanoid/drone/maid
	name = "Xeno Maid"
	icon_state = "Drone Walking"
	caste = "m"
	has_fine_manipulation = 1
	initial_language_holder = /datum/language_holder

/mob/living/carbon/alien/humanoid/drone/maid/Initialize(mapload)
	AddAbility(new/obj/effect/proc_holder/alien/evolve/maid(null))
	. = ..(/mob/living/carbon/alien/humanoid)

/mob/living/carbon/alien/humanoid/drone/Initialize(mapload)
	AddAbility(new/obj/effect/proc_holder/alien/evolve(null))
	. = ..()

/mob/living/carbon/alien/humanoid/drone/create_internal_organs()
	internal_organs += new /obj/item/organ/alien/plasmavessel/large
	internal_organs += new /obj/item/organ/alien/resinspinner
	internal_organs += new /obj/item/organ/alien/acid
	..()

/obj/effect/proc_holder/alien/evolve
	name = "Evolve to Praetorian"
	desc = "Преторианец"
	plasma_cost = 450

	action_icon_state = "alien_evolve_drone"

/obj/effect/proc_holder/alien/evolve/maid
	name = "Evolve to Maid Queen"
	desc = "Станьте королевой-горничной улья. Одновременно может существовать только одна королева. Королевы-горничные не могут откладывать яйца. Стоит 450 плазмы."
	action_icon_state = "alien_evolve_drone"

/obj/effect/proc_holder/alien/evolve/fire(mob/living/carbon/alien/humanoid/user)
	var/obj/item/organ/alien/hivenode/node = user.getorgan(/obj/item/organ/alien/hivenode)
	if(!node) //Players are Murphy's Law. We may not expect there to ever be a living xeno with no hivenode, but they _WILL_ make it happen.
		to_chat(user, "<span class='danger'>Without the hivemind, you can't possibly hold the responsibility of leadership!</span>")
		return FALSE
	if(node.recent_queen_death)
		to_chat(user, "<span class='danger'>Your thoughts are still too scattered to take up the position of leadership.</span>")
		return FALSE

	if(!isturf(user.loc))
		to_chat(user, "<span class='notice'>You can't evolve here!</span>")
		return FALSE
	if(!get_alien_type(/mob/living/carbon/alien/humanoid/royal, user))
		if(istype(user, /mob/living/carbon/alien/humanoid/drone/maid) && IS_XENO_MAID_ROUND)
			var/mob/living/carbon/alien/humanoid/royal/queen/maid/new_maid_queen = new (user.loc)
			user.alien_evolve(new_maid_queen)
			return TRUE
		var/mob/living/carbon/alien/humanoid/royal/praetorian/new_xeno = new (user.loc)
		user.alien_evolve(new_xeno)
		return TRUE
	else
		to_chat(user, "<span class='notice'>We already have a living royal!</span>")
		return FALSE
