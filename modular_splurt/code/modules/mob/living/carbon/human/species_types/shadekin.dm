/datum/species/mammal/shadekin
	name = "Shadekin"
	id = SPECIES_SHADEKIN
	say_mod = "mars"
	species_signals = list(COMSIG_MOB_SAY = PROC_REF(on_styled_speech))
	eye_type = "shadekin"
	mutant_bodyparts = list("mcolor" = "FFFFFF", "mcolor2" = "FFFFFF", "mcolor3" = "FFFFFF", "mam_tail" = "Shadekin", "mam_ears" = "Shadekin", "deco_wings" = "None",
						"taur" = "None", "horns" = "None", "legs" = "Plantigrade", "meat_type" = "Mammalian",
						"mam_snouts" = "None", "mam_body_markings" = list()) // BLUEMOON CHANES - убран хвост, добавленны ноги; BLUEMOON ADD - доступны морды и разметка тела
	allowed_limb_ids = list("mammal","aquatic","avian","shadekin")
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/shadekin
	override_bp_icon = DEFAULT_BODYPART_ICON_ORGANIC
	species_language_holder = /datum/language_holder/shadekin // BLUEMOON ADD - язык Marish

/datum/species/mammal/shadekin/on_species_gain(mob/living/carbon/C, datum/species/old_species)
	. = ..()
	if(is_active_on(C))
		C.set_active_language(/datum/language/marish)

/datum/species/mammal/shadekin/style_speech(list/speech_args, imitated = FALSE)
	if(!imitated)
		speech_args[SPEECH_SPANS] |= SPAN_SHADEKINVOICE
