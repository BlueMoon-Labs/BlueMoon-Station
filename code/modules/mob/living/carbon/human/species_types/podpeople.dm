/datum/species/pod
	// A mutation caused by a human being ressurected in a revival pod. These regain health in light, and begin to wither in darkness.
	name = "Anthropomorphic Plant"
	id = SPECIES_POD
	default_color = "59CE00"
	species_traits = list(MUTCOLORS,EYECOLOR,CAN_SCAR,HAS_FLESH,HAS_BONE)
	attack_verb = "claw"
	attack_sound = 'sound/weapons/slice.ogg'
	miss_sound = 'sound/weapons/slashmiss.ogg'
	burnmod = 1.25
	heatmod = 1.5
	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/plant
	exotic_blood_color = BLOOD_COLOR_PLANT
	disliked_food = MEAT | DAIRY
	liked_food = VEGETABLES | FRUIT | GRAIN
	species_language_holder = /datum/language_holder/sylvan
	languagewhitelist = list("Sylvan") //Skyrat change - species language whitelist

	species_category = SPECIES_CATEGORY_PLANT

	allowed_limb_ids = list("pod","mush")
	inherent_factions = list("plants", "vines")
	inherent_elements = list(list(/datum/element/stackable/photosynthesis))
	species_signals = list(COMSIG_CARBON_POST_BIOLOGY = PROC_REF(on_plant_life))
	reagent_reactions = list(/datum/reagent/toxin/plantbgone = PROC_REF(metabolize_pesticide))

	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue),
			),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart/pod),
			ORGAN_SLOT_LUNGS = new /datum/organ_socket/organ(/obj/item/organ/lungs/pod),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/pod),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/pod),
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_APPENDIX = new /datum/organ_socket/organ(/obj/item/organ/appendix),
			),
		),
	)
// Увядание заменяет обычный тик вида. Свет обрабатывается независимо от него.
/datum/species/proc/on_plant_life(mob/living/carbon/human/body, delta_time, times_fired)
	SIGNAL_HANDLER
	if(is_active_on(body) && body.stat != DEAD && body.nutrition < NUTRITION_LEVEL_STARVING + 50)
		body.take_overall_damage(2, 0)

/datum/species/pod/on_hit(obj/item/projectile/P, mob/living/carbon/human/H)
	switch(P.type)
		if(/obj/item/projectile/energy/floramut)
			if(prob(15))
				H.rad_act(rand(30,80))
				H.DefaultCombatKnockdown(100)
				H.visible_message("<span class='warning'>[H] writhes in pain as [H.ru_ego()] vacuoles boil.</span>", "<span class='userdanger'>You writhe in pain as your vacuoles boil!</span>", "<span class='italics'>You hear the crunching of leaves.</span>")
				if(prob(80))
					H.easy_randmut(NEGATIVE+MINOR_NEGATIVE)
				else
					H.easy_randmut(POSITIVE)
				H.domutcheck()
			else
				H.adjustFireLoss(rand(5,15))
				H.show_message("<span class='userdanger'>The radiation beam singes you!</span>")
		if(/obj/item/projectile/energy/florayield)
			H.adjust_nutrition(30, NUTRITION_LEVEL_FULL)
		if(/obj/item/projectile/energy/florarevolution)
			H.show_message("<span class='notice'>The radiation beam leaves you feeling disoriented!</span>")
			H.Dizzy(15)
			H.emote("flip")
			H.emote("spin")

/datum/species/pod/pseudo_weak
	name = "Anthropomorphic Plant"
	id = SPECIES_POD_WEAK
	species_traits = list(EYECOLOR,HAIR,FACEHAIR,LIPS,MUTCOLORS,CAN_SCAR,HAS_FLESH,HAS_BONE)
	mutant_bodyparts = list("mcolor" = "FFFFFF","mcolor2" = "FFFFFF","mcolor3" = "FFFFFF", "mam_snouts" = "Husky", "mam_tail" = "Husky", "mam_ears" = "Husky", "mam_body_markings" = list(), "taur" = "None", "legs" = "Normal Legs")
	limbs_id = SPECIES_POD
	inherent_elements = list(list(/datum/element/stackable/photosynthesis, -0.2, -0.2, -0.7, -1, 3))

	tail_type = "mam_tail"
	wagging_type = "mam_waggingtail"
