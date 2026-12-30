/datum/species/skeleton
	name = "Skeleton"
	id = SPECIES_SKELETON
	say_mod = "rattles"
	special_step_sounds = list(FOOTSTEP_SOUND_BONE)
	blacklisted = 0
	sexes = 0
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/skeleton
	species_traits = list(NOBLOOD,NOLIVER,NOSTOMACH,HAS_BONE,NOTRANSSTING)
	inherent_traits = list(TRAIT_NOPULSE,TRAIT_STABLEHEART,TRAIT_NOBREATH,TRAIT_RESISTHIGHPRESSURE,TRAIT_RESISTLOWPRESSURE,TRAIT_NOHUNGER,TRAIT_NOTHIRST,TRAIT_RADIMMUNE,TRAIT_EASYDISMEMBER,TRAIT_LIMBATTACHMENT,TRAIT_NOSOFTCRIT,TRAIT_FAKEDEATH, CAN_BE_OPERATED_WITHOUT_PAIN)
	inherent_biotypes = MOB_MINERAL|MOB_HUMANOID //BLUEMOON EDIT кости без кожи, чистый кальций без плоти, поэтому и MOB_MINERAL
	damage_overlay_type = ""//let's not show bloody wounds or burns over bones.
	disliked_food = NONE
	liked_food = GROSS | MEAT | RAW | DAIRY
	brutemod = 1.25
	burnmod = 0.5

	species_category = SPECIES_CATEGORY_SKELETON //they have their own category that's disassociated from undead, paired with plasmapeople
	wings_icons = SPECIES_WINGS_SKELETAL
	balance_point_values = TRUE
	blacklisted_quirks = list(/datum/quirk/paper_skin)

	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain/bone_marrow),
		),
	)

/datum/species/skeleton/New()
	if(SSholidays.holidays && SSholidays.holidays[HALLOWEEN]) //skeletons are stronger during the spooky season!
		inherent_traits |= list(TRAIT_RESISTHEAT, TRAIT_NOBREATH, TRAIT_PIERCEIMMUNE, TRAIT_FAKEDEATH, TRAIT_RESISTCOLD, TRAIT_RADIMMUNE)
		brutemod = 0.25
		burnmod = 0.25
	..()

/datum/species/skeleton/check_roundstart_eligible()
	if(SSholidays.holidays && SSholidays.holidays[HALLOWEEN])
		return TRUE
	return ..()

/datum/species/skeleton/space
	name = "Spooky Spacey Skeleton"
	id = SPECIES_SKELETON_SPACE
	limbs_id = SPECIES_SKELETON
	blacklisted = 1
	balance_point_values = FALSE
	brutemod = 0.50
	burnmod = 0.50
	inherent_traits = list(TRAIT_RESISTHEAT,TRAIT_NOBREATH,TRAIT_RESISTCOLD,TRAIT_RESISTHIGHPRESSURE,TRAIT_RESISTLOWPRESSURE,TRAIT_RADIMMUNE,TRAIT_PIERCEIMMUNE,TRAIT_NOHUNGER,TRAIT_NOTHIRST,TRAIT_EASYDISMEMBER,TRAIT_LIMBATTACHMENT, TRAIT_FAKEDEATH, TRAIT_CALCIUM_HEALER, CAN_BE_OPERATED_WITHOUT_PAIN)

/datum/species/skeleton/space/check_roundstart_eligible()
	return FALSE
