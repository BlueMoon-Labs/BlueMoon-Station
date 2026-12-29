/datum/species/android
	name = "Android"
	id = SPECIES_ANDROID
	say_mod = "states"
	species_traits = list(NOBLOOD,NOGENITALS,NOAROUSAL,ROBOTIC_LIMBS)
	inherent_traits = list(TRAIT_RESISTHEAT,TRAIT_NOBREATH,TRAIT_RESISTHIGHPRESSURE,TRAIT_RESISTLOWPRESSURE,TRAIT_RADIMMUNE,TRAIT_NOFIRE,TRAIT_PIERCEIMMUNE,TRAIT_NOHUNGER,TRAIT_NOTHIRST,TRAIT_LIMBATTACHMENT, TRAIT_ROBOTIC_ORGANISM, TRAIT_VIRUSIMMUNE) // BLUEMOON CHANGES - убрана защита от холода, добавлена защита от вирусов
	inherent_biotypes = MOB_ROBOTIC|MOB_HUMANOID
	meat = null
	gib_types = /obj/effect/gibspawner/robot
	damage_overlay_type = "synth"
	mutanttongue = /obj/item/organ/tongue/robot
	species_language_holder = /datum/language_holder/synthetic
	limbs_id = SPECIES_SYNTH
	SPECIES_POSIBRAIN
	organ_zones = list(ORGAN_SLOT_BRAIN = BODY_ZONE_HEAD)
	organ_sockets = list(ORGAN_SLOT_POWER_CELL = /datum/component/organ_socket/cell)
	species_category = SPECIES_CATEGORY_ROBOT
	wings_icons = SPECIES_WINGS_ROBOT

/datum/species/android/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	attach_synth_interface(C)
	. = ..()
	if(is_active_on(C))
		give_synth_system(C)

/datum/species/android/on_species_loss(mob/living/carbon/human/C, datum/species/new_species, pref_load)
	clear_synth_system(C)
	detach_synth_interface(C)
	. = ..()

/datum/species/android/spec_updatehealth(mob/living/carbon/human/H)
	clear_synth_clone_damage(H)
