/datum/species/mush //mush mush codecuck
	name = "Anthropomorphic Mushroom"
	id = SPECIES_MUSHROOM
	mutant_bodyparts = list("caps" = "Round")

	fixed_mut_color = "DBBF92"
	hair_color = "FF4B19" //cap color, spot color uses eye color
	nojumpsuit = TRUE

	say_mod = "poofs" //what does a mushroom sound like
	species_traits = list(MUTCOLORS, NOEYES, NO_UNDERWEAR,HAS_FLESH,HAS_BONE,EYECOLOR,LIPS,HAIR,FACEHAIR,HORNCOLOR,WINGCOLOR)
	inherent_traits = list(TRAIT_NOBREATH)
	speedmod = 1.5 //faster than golems but not by much

	punchdamagelow = 2
	punchdamagehigh = 12 //still better than humans
	punchstunthreshold = 10

	no_equip = list(ITEM_SLOT_MASK, ITEM_SLOT_OCLOTHING, ITEM_SLOT_GLOVES, ITEM_SLOT_FEET, ITEM_SLOT_ICLOTHING)

	burnmod = 1.25
	heatmod = 1.5

	species_category = SPECIES_CATEGORY_PLANT

	languagewhitelist = list("Mushroom") //Skyrat change - species language whitelist
	species_language_holder = /datum/language_holder/mushroom
	inherent_factions = list("mushroom")
	species_signals = list(COMSIG_MOB_ON_NEW_MIND = PROC_REF(on_new_mind))
	reagent_reactions = list(/datum/reagent/toxin/plantbgone/weedkiller = PROC_REF(metabolize_pesticide))
	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/night_vision/mushroom),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue),
			),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart/mushroom),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/mushroom),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/mushroom),
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_APPENDIX = new /datum/organ_socket/organ(/obj/item/organ/appendix),
			),
		),
	)
	var/tmp/datum/martial_art/mushpunch/mush

/datum/species/mush/on_species_gain(mob/living/carbon/C, datum/species/old_species)
	. = ..()
	if(!ishuman(C) || !is_active_on(C) || !QDELETED(mush))
		return
	var/mob/living/carbon/human/H = C
	if(!H.dna.features["caps"])
		H.dna.features["caps"] = "Round"
		handle_mutant_bodyparts(H)
		if(!is_active_on(H))
			return
	mush = new()
	mush.teach(H, TRUE)

/datum/species/mush/proc/on_new_mind(mob/living/carbon/human/owner)
	SIGNAL_HANDLER
	if(!is_active_on(owner) || QDELETED(mush))
		return
	mush.teach(owner, TRUE)

/datum/species/mush/on_species_loss(mob/living/carbon/C)
	. = ..()
	if(!QDELETED(mush))
		mush.remove(C)
	QDEL_NULL(mush)

/datum/species/mush/handle_mutant_bodyparts(mob/living/carbon/human/H, forced_colour, block_recursive_calls = FALSE, edit_part, list/editable)
	forced_colour = FALSE
	return ..()
