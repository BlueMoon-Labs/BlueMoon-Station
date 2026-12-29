//Subtype of human
/datum/species/human/felinid
	name = "Felinid"
	id = SPECIES_FELINID
	limbs_id = SPECIES_HUMAN

	mutant_bodyparts = list("mcolor" = "FFFFFF", "mcolor2" = "FFFFFF","mcolor3" = "FFFFFF","mam_tail" = "Cat", "mam_ears" = "Cat", "deco_wings" = "None", "mam_body_markings" = list())

	mutanttongue = /obj/item/organ/tongue/feline
	mutantears = /obj/item/organ/ears/cat
	mutanttail = /obj/item/organ/tail/cat

	liked_food = JUNKFOOD | MEAT | SEAFOOD
	disliked_food = GROSS | RAW

	tail_type = "mam_tail"
	wagging_type = "mam_waggingtail"
	species_category = SPECIES_CATEGORY_FURRY
	ass_image = 'icons/ass/asscat.png'
	family_heirlooms = list(/obj/item/toy/cattoy)
	species_language_holder = /datum/language_holder/felinid

/datum/species/human/felinid/on_species_gain(mob/living/carbon/C, datum/species/old_species, pref_load)
	if(ishuman(C))
		if(!pref_load)
			if(C.dna.features["mam_tail"] == "None")
				C.dna.features["mam_tail"] = "Cat"
			if(C.dna.features["mam_ears"] == "None")
				C.dna.features["mam_ears"] = "Cat"
		// Конкретный набор определяем до общей выдачи, включая повторное применение того же экземпляра.
		mutantears = C.dna.features["mam_ears"] == "Cat" ? initial(mutantears) : /obj/item/organ/ears
		mutanttail = C.dna.features["mam_tail"] == "Cat" ? initial(mutanttail) : null
	return ..()

/proc/mass_purrbation()
	for(var/M in GLOB.mob_list)
		if(ishumanbasic(M))
			purrbation_apply(M)
		CHECK_TICK

/proc/mass_remove_purrbation()
	for(var/M in GLOB.mob_list)
		if(ishumanbasic(M))
			purrbation_remove(M)
		CHECK_TICK

/proc/purrbation_toggle(mob/living/carbon/human/H, silent = FALSE)
	if(!ishumanbasic(H))
		return
	if(!iscatperson(H))
		purrbation_apply(H, silent)
		. = TRUE
	else
		purrbation_remove(H, silent)
		. = FALSE

/proc/purrbation_apply(mob/living/carbon/human/H, silent = FALSE)
	if(!ishuman(H) || iscatperson(H))
		return
	H.set_species(/datum/species/human/felinid)

	if(!silent)
		to_chat(H, "Something is nya~t right.")
		playsound(get_turf(H), 'sound/effects/meow1.ogg', 50, 1, -1)

/proc/purrbation_remove(mob/living/carbon/human/H, silent = FALSE)
	if(!ishuman(H) || !iscatperson(H))
		return

	H.set_species(/datum/species/human)

	if(!silent)
		to_chat(H, "You are no longer a cat.")
