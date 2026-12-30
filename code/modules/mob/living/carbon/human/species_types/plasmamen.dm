#define PLASMAMAN_IGNITION_OXYGEN 1

/datum/species/plasmaman
	name = "Plasmaman"
	id = SPECIES_PLASMAMAN
	say_mod = "rattles"
	examine_color = "#800080"
	species_signals = list(
		COMSIG_MOB_SAY = PROC_REF(on_styled_speech),
		COMSIG_CARBON_POST_BIOLOGY = PROC_REF(on_atmosphere),
		COMSIG_LIVING_EXTINGUISHED = PROC_REF(on_extinguished),
		COMSIG_CARBON_REAGENT_DOSE = PROC_REF(on_reagent_dose),
		COMSIG_CARBON_REAGENT_PROCESSED = PROC_REF(on_processed_dose),
		COMSIG_CARBON_SURVIVAL_ITEM = PROC_REF(survival_item),
		COMSIG_CARBON_OUTFIT_EQUIPPED = PROC_REF(on_outfit_equipped),
	)
	sexes = 0
	meat = /obj/item/stack/sheet/mineral/plasma
	species_traits = list(NOBLOOD,NOTRANSSTING,HAS_BONE,MUTCOLORS,EYECOLOR,LIPS,HAIR,FACEHAIR,HORNCOLOR,WINGCOLOR)
	inherent_traits = list(TRAIT_RESISTCOLD,TRAIT_RADIMMUNE,TRAIT_NOHUNGER,TRAIT_NOTHIRST,TRAIT_CALCIUM_HEALER)
	inherent_biotypes = MOB_HUMANOID|MOB_MINERAL
	dangerous_existence = 1 //So so much
	blacklisted = 1 //See above
	burnmod = 1.5
	heatmod = 1.5
	breathid = "tox"
	damage_overlay_type = ""//let's not show bloody wounds or burns over bones.
	disliked_food = FRUIT
	liked_food = VEGETABLES
	outfit_important_for_life = /datum/outfit/plasmaman
	languagewhitelist = list("Calcic") //Skyrat change - species language whitelist

	species_category = SPECIES_CATEGORY_SKELETON
	wings_icons = SPECIES_WINGS_SKELETAL

	ass_image = 'icons/ass/assplasma.png'
	balance_point_values = TRUE
	blacklisted_quirks = list(/datum/quirk/paper_skin)
	// Горение самих костей обходит термозащиту одежды.
	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/bone/plasmaman),
			),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_LUNGS = new /datum/organ_socket/organ(/obj/item/organ/lungs/plasmaman),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/plasmaman),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/plasmaman),
		),
	)

	var/internal_fire = FALSE

/datum/species/plasmaman/style_speech(list/speech_args, imitated = FALSE)
	if(!imitated)
		speech_args[SPEECH_SPANS] |= SPAN_PLASMAVOICE

// Эта форма заменяет обычную обработку после сердцебиения целиком.
/datum/species/plasmaman/proc/on_atmosphere(mob/living/carbon/human/body, delta_time, times_fired)
	SIGNAL_HANDLER
	if(!ishuman(body) || !is_active_on(body) || body.stat == DEAD)
		return
	var/obj/item/clothing/under/plasmaman/uniform = body.w_uniform
	var/obj/item/clothing/suit = body.wear_suit
	var/obj/item/clothing/helmet = body.head
	var/head_sealed = HAS_TRAIT(body, TRAIT_HEAD_ATMOS_SEALED)
	var/sealed = istype(suit) && (suit.clothing_flags & STOPSPRESSUREDAMAGE) && (head_sealed || (istype(helmet) && (helmet.clothing_flags & STOPSPRESSUREDAMAGE)))
	if(sealed || (istype(uniform) && (head_sealed || istype(helmet, /obj/item/clothing/head/helmet/space/plasmaman))))
		if(!body.fire_stacks)
			internal_fire = FALSE
		else if(istype(uniform))
			uniform.Extinguish(body)
			internal_fire = FALSE
	else
		var/datum/gas_mixture/environment = body.loc?.return_air()
		if(!is_active_on(body) || body.stat == DEAD)
			return
		if(environment && environment.get_moles(GAS_O2) >= PLASMAMAN_IGNITION_OXYGEN)
			body.adjust_fire_stacks(0.5)
			if(!is_active_on(body) || body.stat == DEAD)
				return
			var/ignited = body.IgniteMob()
			if(!is_active_on(body))
				return
			internal_fire = body.on_fire
			if(ignited && internal_fire)
				body.visible_message(span_danger("Тело [body] вспыхивает при контакте с атмосферой!"), span_userdanger("Ваше тело вспыхивает при контакте с атмосферой!"))
	if(is_active_on(body))
		body.update_fire()

/datum/species/plasmaman/proc/on_extinguished(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(is_active_on(body))
		internal_fire = FALSE

/datum/species/plasmaman/handle_fire(mob/living/carbon/human/body, no_protection = FALSE)
	return ..(body, no_protection || internal_fire)

/datum/species/plasmaman/on_species_loss(mob/living/carbon/human/body, datum/species/new_species, pref_load)
	internal_fire = FALSE
	return ..()

/datum/species/plasmaman/proc/on_reagent_dose(mob/living/carbon/body, dose_type, datum/reagent/chem)
	SIGNAL_HANDLER
	if(is_active_on(body) && ispath(dose_type, /datum/reagent/hypernoblium))
		body.apply_status_effect(/datum/status_effect/hypernob_protection)

/datum/species/plasmaman/proc/on_processed_dose(mob/living/carbon/body, dose_type)
	SIGNAL_HANDLER
	if(is_active_on(body) && ispath(dose_type, /datum/reagent/blackpowder))
		body.hallucination += 5

/datum/species/plasmaman/proc/survival_item(mob/living/carbon/body, purpose, category, default_type, list/choices)
	SIGNAL_HANDLER
	if(!is_active_on(body))
		return
	if(purpose == SURVIVAL_PRESSURE)
		switch(category)
			if(/obj/item/tank/internals)
				choices |= /obj/item/tank/internals/plasmaman/full
			if(/obj/item/clothing/under)
				choices |= /obj/item/clothing/under/plasmaman
			if(/obj/item/clothing/head)
				choices |= /obj/item/clothing/head/helmet/space/plasmaman
	else if(category == /obj/item/tank/internals && (purpose == SURVIVAL_BOX || purpose == SURVIVAL_SPARE))
		choices |= /obj/item/tank/internals/plasmaman/belt

/datum/species/plasmaman/before_equip_job(datum/job/job, mob/living/carbon/human/body, visualsOnly = FALSE)
	if(is_active_on(body))
		body.equipOutfit(job?.plasma_outfit || outfit_important_for_life, visualsOnly)
	return FALSE

/datum/species/plasmaman/proc/on_outfit_equipped(mob/living/carbon/human/body, datum/outfit/outfit, visuals_only, nested, obj/item/issued_left, obj/item/issued_right)
	SIGNAL_HANDLER
	if(visuals_only || !ishuman(body) || !is_active_on(body) || !istype(outfit, /datum/outfit/plasmaman))
		return
	for(var/obj/item/tank/tank in list(issued_right, issued_left))
		if(QDELETED(tank) || tank.loc != body || !body.has_hand_for_held_index(body.get_held_index_of_item(tank)))
			continue
		if(tank.air_contents?.get_moles(GAS_PLASMA) > 0)
			body.internal = tank
			body.update_action_buttons_icon()
			return

/datum/species/plasmaman/random_name(gender,unique,lastname)
	if(unique)
		return random_unique_plasmaman_name()

	var/randname = plasmaman_name()

	if(lastname)
		randname += " [lastname]"

	return randname

#undef PLASMAMAN_IGNITION_OXYGEN
