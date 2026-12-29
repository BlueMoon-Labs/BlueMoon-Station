/obj/item/organ/liver/wendigo
	name = "rotten liver"
	desc = "A liver from a wendigo. It looks like a spoiled tomato."
	decay_factor = 0

/obj/item/organ/liver/wendigo/on_life(seconds, times_fired, processed = NONE)
	var/mob/living/carbon/C = owner
	if(istype(C))
		damage = initial(maxHealth)
		if(processed & ORGAN_TICK_METABOLIZED)
			return

		if(filterToxins && !HAS_TRAIT(owner, TRAIT_TOXINLOVER))
			//handle liver toxin filtration
			for(var/datum/reagent/toxin/T in C.reagents.reagent_list)
				var/thisamount = C.reagents.get_reagent_amount(T.type)
				if (thisamount && thisamount <= toxTolerance)
					C.reagents.remove_reagent(T.type, 1)

		C.reagents.metabolize(C, can_overdose=FALSE)
		if(istype(C, /mob/living/carbon/wendigo))
			var/mob/living/carbon/wendigo/A = C
			A.metabolize_hunger()

/obj/item/organ/eyes/night_vision/wendigo
	sight_flags = SEE_MOBS
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
	low_light_cutoff = list(10, 20, 10)
	medium_light_cutoff = list(20, 40, 20)
	high_light_cutoff = list(35, 60, 35)

/obj/item/bodypart/head/wendigo
	dismemberable = FALSE
	max_damage = INFINITY
	animal_origin = WENDIGO_BODYPART

/obj/item/bodypart/chest/wendigo
	dismemberable = FALSE
	max_damage = INFINITY
	animal_origin = WENDIGO_BODYPART

/obj/item/bodypart/l_arm/wendigo
	dismemberable = FALSE
	max_damage = INFINITY
	attack_verb = list("slashed", "clawed", "mauled")
	animal_origin = WENDIGO_BODYPART

/obj/item/bodypart/r_arm/wendigo
	dismemberable = FALSE
	max_damage = INFINITY
	attack_verb = list("slashed", "clawed", "mauled")
	animal_origin = WENDIGO_BODYPART

/obj/item/bodypart/l_leg/wendigo
	dismemberable = FALSE
	max_damage = INFINITY
	attack_verb = list("pounded", "stomped", "stamped", "kicked")
	animal_origin = WENDIGO_BODYPART

/obj/item/bodypart/r_leg/wendigo
	dismemberable = FALSE
	max_damage = INFINITY
	attack_verb = list("pounded", "stomped", "stamped", "kicked")
	animal_origin = WENDIGO_BODYPART
