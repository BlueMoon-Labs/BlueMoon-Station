/datum/species/mammal
	name = "Anthropomorph"
	id = SPECIES_MAMMAL
	default_color = "4B4B4B"
	species_traits = list(MUTCOLORS,EYECOLOR,LIPS,HAIR,FACEHAIR,HORNCOLOR,WINGCOLOR,HAS_FLESH,HAS_BONE)
	inherent_biotypes = MOB_ORGANIC|MOB_HUMANOID|MOB_BEAST
	mutant_bodyparts = list("mcolor" = "FFFFFF","mcolor2" = "FFFFFF","mcolor3" = "FFFFFF", "mam_snouts" = "Husky", "mam_tail" = "Husky", "mam_ears" = "Husky", "deco_wings" = "None",
						 "mam_body_markings" = list(), "taur" = "None", "horns" = "None", "legs" = "Plantigrade", "meat_type" = "Mammalian",
						 "xenohead" = "None", "xenodorsal" = "None")
	attack_verb = "claw"
	attack_sound = 'sound/weapons/slash.ogg'
	miss_sound = 'sound/weapons/slashmiss.ogg'
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/mammal
	liked_food = MEAT | FRIED
	disliked_food = TOXIC

	tail_type = "mam_tail"
	wagging_type = "mam_waggingtail"
	ass_image = 'icons/ass/assfluffy.png'
	species_category = SPECIES_CATEGORY_FURRY

	allowed_limb_ids = list("mammal","aquatic","avian","sergal","sergal2")

/datum/species/mammal/native_leg_style(mob/living/carbon/human/body)
	. = ..()
	if(!. && (mutant_bodyparts["limbs_id"] == "sergal" || mutant_bodyparts["limbs_id"] == "sergal2"))
		return "digitigrade"

/datum/species/mammal/synthetic
	name = "Synthetic Anthropomorph"
	id = SPECIES_MAMMAL_SYNTHETIC

	species_traits = list(MUTCOLORS,NOTRANSSTING,EYECOLOR,LIPS,HAIR,FACEHAIR,ROBOTIC_LIMBS,HAS_FLESH,HAS_BONE,WINGCOLOR,HORNCOLOR)
	inherent_traits = SPECIES_IPC_TRAITS
	inherent_biotypes = MOB_ROBOTIC|MOB_HUMANOID|MOB_BEAST
	meat = /datum/species/ipc::meat
	gib_types = SPECIES_IPC_GIB_TYPES
	punchdamagelow = /datum/species/ipc::punchdamagelow
	minimal_damage_threshold = /datum/species/ipc::minimal_damage_threshold
	coldmod = /datum/species/ipc::coldmod
	heatmod = /datum/species/ipc::heatmod
	cold_offset = SYNTH_COLD_OFFSET
	blacklisted_quirks = SPECIES_IPC_BLACKLISTED_QUIRKS
	balance_point_values = TRUE
	exotic_bloodtype = /datum/species/ipc::exotic_bloodtype
	exotic_blood_color = BLOOD_COLOR_OIL
	species_category = SPECIES_CATEGORY_ROBOT
	wings_icons = SPECIES_WINGS_ROBOT

	organ_layout = list(
		BODY_ZONE_HEAD = list(
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/ipc),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears/ipc),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/robot/ipc),
			),
			ORGAN_SLOT_SYNTH_RADIO = new /datum/organ_socket/organ(/obj/item/organ/synthetic_radio, regenerates = FALSE),
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/consciousness/posibrain,
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart/ipc),
			ORGAN_SLOT_LUNGS = new /datum/organ_socket/organ(/obj/item/organ/lungs/ipc),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/ipc),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/ipc),
			ORGAN_SLOT_POWER_CELL = new /datum/organ_socket/item/cell/equipped,
		),
		BODY_ZONE_L_ARM = list(
			ORGAN_SLOT_LEFT_ARM_AUG = new /datum/organ_socket/organ(/obj/item/organ/cyberimp/arm/power_cord, regenerates = FALSE),
		),
	)
/datum/species/mammal/synthetic/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	attach_synth_interface(C)
	. = ..()
	if(is_active_on(C))
		give_synth_system(C)

/datum/species/mammal/synthetic/on_species_loss(mob/living/carbon/human/C, datum/species/new_species, pref_load)
	clear_synth_system(C)
	detach_synth_interface(C)
	return ..()

/datum/species/mammal/synthetic/spec_updatehealth(mob/living/carbon/human/H)
	clear_synth_clone_damage(H)

