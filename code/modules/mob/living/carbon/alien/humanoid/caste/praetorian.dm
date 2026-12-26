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
	desc = "Создайте внутренний яичный мешок, способный порождать детей. Одновременно может существовать только одна королева. Стоит 450 Плазмы."
	plasma_cost = 450

	action_icon_state = "alien_evolve_praetorian"

/obj/effect/proc_holder/alien/royal/praetorian/evolve/fire(mob/living/carbon/alien/humanoid/user)
	var/obj/item/organ/alien/hivenode/node = user.getorgan(/obj/item/organ/alien/hivenode)
	if(!node) //Just in case this particular Praetorian gets violated and kept by the RD as a replacement for Lamarr.
		to_chat(user, "<span class='danger'>Without the hivemind, you would be unfit to rule as queen!</span>")
		return FALSE
	if(node.recent_queen_death)
		to_chat(user, "<span class='danger'>You are still too burdened with guilt to evolve into a queen.</span>")
		return FALSE
	if(!get_alien_type(/mob/living/carbon/alien/humanoid/royal/queen, user))
		var/mob/living/carbon/alien/humanoid/royal/queen/new_xeno
		if(IS_XENO_MAID_ROUND)
			new_xeno = new /mob/living/carbon/alien/humanoid/royal/queen/maid(user.loc)
		else
			new_xeno = new /mob/living/carbon/alien/humanoid/royal/queen(user.loc)
		user.alien_evolve(new_xeno)
		return TRUE
	else
		to_chat(user, "<span class='notice'>We already have an alive queen.</span>")
		return FALSE
