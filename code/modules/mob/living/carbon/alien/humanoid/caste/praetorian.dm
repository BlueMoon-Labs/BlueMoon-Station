/mob/living/carbon/alien/humanoid/royal/praetorian
	name = "alien praetorian"
	caste = "p"
	maxHealth = 280
	health = 280
	icon = 'icons/Xeno/castes/praetorian.dmi'
	icon_state = "Praetorian Walking"
	meleeSlashSAPower = 50

/datum/movespeed_modifier/alien_praetorian_speed
	multiplicative_slowdown = 0.5

/mob/living/carbon/alien/humanoid/royal/praetorian/Initialize(mapload)
	real_name = name
	AddSpell(new /obj/effect/proc_holder/spell/aoe_turf/repulse/xeno(src))
	AddAbility(new /obj/effect/proc_holder/alien/royal/praetorian/evolve())
	. = ..()
	add_movespeed_modifier(/datum/movespeed_modifier/alien_praetorian_speed)

/mob/living/carbon/alien/humanoid/royal/praetorian/create_internal_organs()
	internal_organs += new /obj/item/organ/alien/plasmavessel/large
	internal_organs += new /obj/item/organ/alien/resinspinner
	internal_organs += new /obj/item/organ/alien/acid
	internal_organs += new /obj/item/organ/alien/neurotoxin
	..()

/obj/effect/proc_holder/alien/royal/praetorian/evolve
	name = "Evolve"
	desc = "Produce an internal egg sac capable of spawning children. Only one queen can exist at a time. Costs 450 Plasma."
	plasma_cost = 450

	action_icon_state = "alien_evolve_praetorian"

/obj/effect/proc_holder/alien/royal/praetorian/evolve/fire(mob/living/carbon/alien/humanoid/user)
	if(!can_lead_hive(user))
		return FALSE
	if(get_alien_type(/mob/living/carbon/alien/humanoid/royal/queen, user))
		to_chat(user, span_notice("В улье уже есть живая королева!"))
		return FALSE
	var/caste = IS_XENO_MAID_ROUND ? /mob/living/carbon/alien/humanoid/royal/queen/maid : /mob/living/carbon/alien/humanoid/royal/queen
	return !!user.alien_evolve(caste, CALLBACK(src, PROC_REF(can_lead_hive), user, TRUE))
