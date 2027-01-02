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
	desc = "Praetorian"
	plasma_cost = 450

	action_icon_state = "alien_evolve_drone"

/obj/effect/proc_holder/alien/evolve/maid
	name = "Evolve to Maid Queen"
	desc = "Become the Maid Queen of the hive. Only one queen can exist at a time. Maid Queens cannot lay eggs. Costs 450 Plasma."
	action_icon_state = "alien_evolve_drone"

/obj/effect/proc_holder/alien/evolve/fire(mob/living/carbon/alien/humanoid/user)
	if(!can_lead_hive(user))
		return FALSE
	if(!isturf(user.loc))
		to_chat(user, span_notice("Здесь эволюция невозможна!"))
		return FALSE
	if(get_alien_type(/mob/living/carbon/alien/humanoid/royal, user))
		to_chat(user, span_notice("В улье уже есть королева или преторианец!"))
		return FALSE
	var/caste = /mob/living/carbon/alien/humanoid/royal/praetorian
	if(istype(user, /mob/living/carbon/alien/humanoid/drone/maid) && IS_XENO_MAID_ROUND)
		caste = /mob/living/carbon/alien/humanoid/royal/queen/maid
	return !!user.alien_evolve(caste, CALLBACK(src, PROC_REF(can_lead_hive), user, TRUE))
