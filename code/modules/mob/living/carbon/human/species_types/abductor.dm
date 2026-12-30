/datum/species/abductor
	name = "Abductor"
	id = SPECIES_ABDUCTOR
	limbs_id = SPECIES_ABDUCTOR
	say_mod = "gibbers"
	sexes = FALSE
	species_traits = list(NOBLOOD,NOEYES,HAS_FLESH,HAS_BONE)
	inherent_traits = list(TRAIT_VIRUSIMMUNE,TRAIT_CHUNKYFINGERS,TRAIT_NOHUNGER,TRAIT_NOTHIRST,TRAIT_NOBREATH)
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/abductor
	species_category = SPECIES_CATEGORY_ALIEN
	ass_image = 'icons/ass/assgrey.png'
	wings_icons = SPECIES_WINGS_ROBOT
	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/abductor),
			),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach),
		),
	)
	var/tmp/abductor_hud_granted = FALSE

/datum/species/abductor/on_species_gain(mob/living/carbon/C, datum/species/old_species)
	. = ..()
	if(!is_active_on(C) || abductor_hud_granted)
		return
	abductor_hud_granted = TRUE
	var/datum/atom_hud/abductor_hud = GLOB.huds[DATA_HUD_ABDUCTOR]
	abductor_hud.add_hud_to(C)

/datum/species/abductor/on_species_loss(mob/living/carbon/C)
	. = ..()
	if(!abductor_hud_granted)
		return
	abductor_hud_granted = FALSE
	var/datum/atom_hud/abductor_hud = GLOB.huds[DATA_HUD_ABDUCTOR]
	abductor_hud.remove_hud_from(C)
