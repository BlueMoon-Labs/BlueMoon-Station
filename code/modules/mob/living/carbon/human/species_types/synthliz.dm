/datum/species/synthliz
	name = "Synthetic Lizardperson"
	id = SPECIES_SYNTH_LIZARD
	say_mod = "beeps"
	default_color = "00FF00"
	species_traits = list(MUTCOLORS,NOTRANSSTING,EYECOLOR,LIPS,HAIR,ROBOTIC_LIMBS,HAS_FLESH,HAS_BONE)
	inherent_traits = SPECIES_IPC_TRAITS
	inherent_biotypes = MOB_ROBOTIC|MOB_HUMANOID
	mutant_bodyparts = list("ipc_antenna" = "Synthetic Lizard - Antennae","mam_tail" = "Synthetic Lizard", "mam_snouts" = "Synthetic Lizard - Snout", "legs" = "Digitigrade", "mam_body_markings" = "Synthetic Lizard - Plates", "taur" = "None")
	meat = /datum/species/ipc::meat
	gib_types = SPECIES_IPC_GIB_TYPES
	punchdamagelow = /datum/species/ipc::punchdamagelow
	minimal_damage_threshold = /datum/species/ipc::minimal_damage_threshold
	coldmod = /datum/species/ipc::coldmod
	heatmod = /datum/species/ipc::heatmod
	cold_offset = SYNTH_COLD_OFFSET
	blacklisted_quirks = SPECIES_IPC_BLACKLISTED_QUIRKS
	balance_point_values = TRUE
	SPECIES_IPC_ORGANS
	exotic_bloodtype = /datum/species/ipc::exotic_bloodtype
	exotic_blood_color = BLOOD_COLOR_OIL
	languagewhitelist = list("Encoded Audio Language")
	tail_type = "mam_tail"
	wagging_type = "mam_waggingtail"
	species_category = SPECIES_CATEGORY_ROBOT
	wings_icons = SPECIES_WINGS_ROBOT
	family_heirlooms = list(/obj/item/stock_parts/cell/family)

/datum/species/synthliz/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	attach_synth_interface(C)
	. = ..()
	if(is_active_on(C))
		give_synth_system(C)

/datum/species/synthliz/on_species_loss(mob/living/carbon/human/C, datum/species/new_species, pref_load)
	clear_synth_system(C)
	detach_synth_interface(C)
	return ..()

/datum/species/synthliz/spec_updatehealth(mob/living/carbon/human/H)
	clear_synth_clone_damage(H)
