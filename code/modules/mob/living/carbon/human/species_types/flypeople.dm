/datum/species/fly
	name = "Anthropomorphic Fly"
	id = SPECIES_FLY
	say_mod = "buzzes"
	species_traits = list(NOEYES,HAS_FLESH,HAS_BONE)
	inherent_biotypes = MOB_ORGANIC|MOB_HUMANOID|MOB_BUG
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/fly
	disliked_food = null
	liked_food = GROSS
	exotic_bloodtype = "BUG"
	exotic_blood_color = BLOOD_COLOR_BUG
	species_category = SPECIES_CATEGORY_INSECT
	wings_icons = SPECIES_WINGS_INSECT
	reagent_family_reactions = list(
		/datum/reagent/toxin/pestkiller = PROC_REF(metabolize_pesticide),
		/datum/reagent/consumable = PROC_REF(reject_food),
	)
	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/fly),
			),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart/insect),
			ORGAN_SLOT_LUNGS = new /datum/organ_socket/organ(/obj/item/organ/lungs/tracheal),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/fly),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/fly),
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_APPENDIX = new /datum/organ_socket/organ(/obj/item/organ/appendix),
			),
		),
	)


/datum/species/fly/proc/reject_food(mob/living/carbon/human/body, delta_time, times_fired, function_signal, datum/reagent/consumable/chem)
	if(chem.nutriment_factor <= 0)
		return FALSE
	var/turf/position = get_turf(body)
	body.vomit(0, FALSE, FALSE, 2, TRUE)
	if(QDELETED(body))
		return TRUE
	var/obj/effect/decal/cleanable/vomit/puddle = locate() in position
	if(puddle && !QDELETED(chem) && !QDELETED(body.reagents) && chem.holder == body.reagents)
		body.reagents.trans_id_to(puddle, chem.type, chem.volume)
	playsound(position, 'sound/effects/splat.ogg', 50, TRUE)
	body.visible_message(span_danger("[body] рвёт на пол!"), span_userdanger("Вас рвёт на пол!"))
	return TRUE

/datum/species/fly/check_weakness(obj/item/weapon, mob/living/attacker)
	if(istype(weapon, /obj/item/melee/flyswatter))
		return 29 //Flyswatters deal 30x damage to flypeople.
	return FALSE
