///Костыль: морда уже нарисована на голове. // Bluemoon EDIT: Хвост вынесен в модуль спрайтов вокса.
/datum/sprite_accessory/snouts/mam_snouts/vox
	name = "Vox"
	icon_state = "vox_snout"
	color_src = MUTCOLORS
	icon = 'modular_bluemoon/kovac_shitcode/icons/species/vox_body.dmi'
	recommended_species = list("vox")

///Внутренние органы вокса. Дыхание с помощью азота
//////////////////////////////////////////////////////////////////////////////////

/obj/item/organ/lungs/vox
	name = "vox lungs"
	desc = "A regular Vox usually needs nitrogen instead of oxygen."
	icon_state = "vox_lungs"
	vox_origin = TRUE // Bluemoon ADD
	breathing_class = BREATH_NITROGEN
	safe_breath_max = 50 // Bluemoon EDIT: Station air has ~80 kPa nitrogen; regulated tank gas at 17 kPa is safe.
	maxHealth = INFINITY
	ru_name = "азотные лёгкие вокса"

/datum/body_modification/organ_lungs_vox
	item_type = /obj/item/organ/lungs/vox
	organ_policy = list(
		"base" = /obj/item/organ/lungs/vox,
		"modifications" = list(/datum/organ_modification/breathing),
	)

/obj/item/organ/tongue/vox
	name = "vox tongue"
	desc = "Generic Vox tongue."
	icon_state = "vox_tongue"
	vox_origin = TRUE // Bluemoon ADD
	say_mod = "shrieks"
	taste_sensitivity = 101
	maxHealth = 75
	initial_accents = list(/datum/accent/bird)

/obj/item/organ/heart/vox
	name = "vox heart"
	desc = "Vox hearts are placed in groin."
	icon_state = "vox_heart"
	vox_origin = TRUE // Bluemoon ADD
	zone = BODY_ZONE_PRECISE_GROIN
	ru_name = "сердце вокса"

/datum/body_modification/organ_heart_vox
	item_type = /obj/item/organ/heart/vox
	organ_policy = list(
		"base" = /obj/item/organ/heart/vox,
		"modifications" = list(/datum/organ_modification/reinforced, /datum/organ_modification/regenerative),
	)

/obj/item/organ/liver/vox
	name = "vox liver"
	icon_state = "vox_liver"
	vox_origin = TRUE // Bluemoon ADD
	ru_name = "печень вокса"

/datum/body_modification/organ_liver_vox
	item_type = /obj/item/organ/liver/vox
	organ_policy = list(
		"base" = /obj/item/organ/liver/vox,
		"modifications" = list(/datum/organ_modification/filtration, /datum/organ_modification/reinforced),
	)

/obj/item/organ/stomach/vox
	name = "vox stomach"
	icon_state = "vox_stomach"
	vox_origin = TRUE // Bluemoon ADD
	ru_name = "желудок вокса"

/datum/body_modification/organ_stomach_vox
	item_type = /obj/item/organ/stomach/vox
	organ_policy = list(
		"base" = /obj/item/organ/stomach/vox,
		"modifications" = list(/datum/organ_modification/digestion, /datum/organ_modification/reinforced),
	)

/obj/item/organ/brain/vox
	name = "cortical stack"
	desc = "What is this?"
	icon = 'icons/obj/surgery.dmi'
	icon_state = "stack"
	vox_origin = TRUE // Bluemoon ADD

//Собственно раса
/////////////////////////////////////////////////////////////////////////////////
/datum/species/mammal/vox
	name = "Vox"
	id = SPECIES_VOX
	inherent_biotypes = MOB_ROBOTIC|MOB_ORGANIC|MOB_HUMANOID|MOB_REPTILE // Их биология гибридна
	say_mod = "говорит"
	eye_type = "vox"
	mutant_bodyparts = list("mcolor" = "F8F8F8", "mcolor2" = "F8F8F8", "mcolor3" = "F8F8F8", "mam_snouts" = "Vox",  "mam_tail" = "Vox", "deco_wings" = "None",
						"horns" = "None", "legs" = "Digitigrade", "taur" = "None", "meat_type" = "Mammalian", "mam_body_markings" = list()) // Bluemoon EDIT: Enable taur bodies in the Vox editor.
	limb_additions = list(BODY_ZONE_TAIL = new /datum/limb_slot(/obj/item/bodypart/vox_tail, allowed_type = /obj/item/bodypart/vox_tail, report_missing = FALSE))
	allowed_limb_ids = null
	allow_custom_body_size = TRUE // Bluemoon ADD

	limbs_id = SPECIES_VOX
	icon_limbs = 'modular_splurt/icons/mob/human_parts_greyscale.dmi'
	damage_overlay_type = "vox"

	attack_verb = "claw"
	attack_sound = 'sound/weapons/slash.ogg'
	miss_sound = 'sound/weapons/slashmiss.ogg'

	tail_type = "mam_tail"
	species_category = SPECIES_CATEGORY_FURRY
	//sexes = 0
	breathid = "n2"

	meat = /obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/vox // Bluemoon ADD

	disliked_food = null
	liked_food = GROSS | TOXIC | MEAT | RAW // Пофиг чё жрать, хоть от мусора кайфуйте

	icon_eyes = 'modular_splurt/icons/mob/clothing/species/vox/eyes.dmi'
	icon_head = 'icons/mob/clothing/head_vox.dmi'
	icon_mask = 'icons/mob/clothing/mask_vox.dmi'

	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain/vox),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/vox),
			),
		),
		BODY_ZONE_CHEST = list(
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart/vox),
			),
			ORGAN_SLOT_LUNGS = new /datum/organ_socket/organ(/obj/item/organ/lungs/vox),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/vox),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/vox),
		),
	)
//Вокс получает пиздюлей сильнее
	burnmod = 1.1
	heatmod = 1.1
	brutemod = 1.1
//Но и лапками дерёт морды в кровь
	punchdamagelow = 5
	punchdamagehigh = 10
	punchstunthreshold = 10
	punchwoundbonus = 3
	punch_bare_wound_bonus = 5 // Bluemoon ADD: Let natural claws score a cut on a healthy, unprotected limb.

	//languagewhitelist = list("Vox-Pidgin")
	no_equip = list() // Bluemoon EDIT: Разрешаем перчатки и развёртывание рукавиц MOD.
	species_language_holder = /datum/language_holder/vox // Воксы изначально знают свой язык

	species_traits = list(HAS_BONE,HAS_FLESH,EYECOLOR,LIPS,HAIR,FACEHAIR,NOAROUSAL) // Bluemoon EDIT
	inherent_traits = list(TRAIT_RESISTCOLD,TRAIT_STABLEHEART,TRAIT_STABLELIVER,TRAIT_EASYDISMEMBER,TRAIT_SILENT_STEP,TRAIT_DNC_ORDER) //Сердце и печень не гниют, устойчивость к холоду, тихий шаг. Вдобавок к минусам выше - конечности проще отрываются
///25.08.2023 - убрана защита от космоса, но не баланса ради - воксов тупо невозможно содержать в местах навроде пермабрига. В компенсанцию снижены множителя урона по воксам.

	ass_image = 'icons/ass/asslizard.png'

	species_signals = list(
		COMSIG_CARBON_SURVIVAL_ITEM = PROC_REF(survival_item),
		COMSIG_CARBON_REMOVE_LIMB = PROC_REF(mark_limb_donor),
		COMSIG_MOB_ORGAN_REMOVE = PROC_REF(mark_organ_donor),
	)

/datum/species/mammal/vox/proc/survival_item(mob/living/carbon/body, purpose, category, default_type, list/choices)
	SIGNAL_HANDLER
	if(!is_active_on(body))
		return
	switch(category)
		if(/obj/item/clothing/mask)
			if(default_type == /obj/item/clothing/mask/breath || (purpose == SURVIVAL_OUTFIT && !default_type))
				choices |= /obj/item/clothing/mask/vox
		if(/obj/item/tank/internals)
			if(purpose == SURVIVAL_PRESSURE)
				choices |= /obj/item/tank/internals/emergency_nitrogen/double
			else if(purpose == SURVIVAL_BOX || purpose == SURVIVAL_SPARE || purpose == SURVIVAL_OUTFIT)
				choices |= /obj/item/tank/internals/emergency_nitrogen

// Фритюрница распознаёт и пересаженные части, у которых нет собственных спрайтов вокса.
/datum/species/mammal/vox/proc/mark_limb_donor(mob/living/carbon/body, obj/item/bodypart/part)
	SIGNAL_HANDLER
	if(is_active_on(body) && !QDELETED(part) && part.owner == body)
		part.vox_origin = TRUE

/datum/species/mammal/vox/proc/mark_organ_donor(mob/living/carbon/body, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(is_active_on(body) && !QDELETED(organ))
		organ.vox_origin = TRUE

//Форсим стандартные цвета, кривые ноги и морду.
/datum/species/mammal/vox/on_species_gain(mob/living/carbon/human/C, datum/species/old_species)
	C.dna.features["mam_tail"] = resolve_vox_tail_style(C.dna.features["mam_tail"]) // Bluemoon EDIT
	if(C.dna.features["legs"] != "Digitigrade")
		C.dna.features["legs"] = "Digitigrade"
	if(C.dna.features["mam_snouts"] != "Vox")
		C.dna.features["mam_snouts"] = "Vox"
		for(var/obj/item/bodypart/leggie in C.bodyparts)
			if(leggie.body_zone == BODY_ZONE_L_LEG || leggie.body_zone == BODY_ZONE_R_LEG)
				leggie.update_limb(FALSE, C)
	C.dna.features["mcolor"] = "F8F8F8"
	C.dna.features["mcolor2"] = "F8F8F8"
	C.dna.features["mcolor3"] = "F8F8F8"

	C.update_body()

	C.AddComponent(/datum/component/vox_junk_diet) // Bluemoon ADD
	return ..()

/datum/species/mammal/vox/on_species_loss(mob/living/carbon/C, datum/species/new_species, pref_load) // Bluemoon EDIT
	qdel(C.GetComponent(/datum/component/vox_junk_diet)) // Bluemoon ADD
	return ..()

/datum/species/mammal/vox/get_unarmed_attack_sharpness(mob/living/carbon/human/user, attack_verb) // Bluemoon ADD
	if(attack_verb != ATTACK_EFFECT_CLAW || user.gloves)
		return SHARP_NONE
	var/obj/item/bodypart/arm = user.get_active_hand()
	return arm && !arm.disabled && arm.is_organic_limb() ? SHARP_EDGED : SHARP_NONE

/datum/species/mammal/vox/visible_accessory(mob/living/carbon/human/body, part, tauric)
	if((part == "mam_tail" || part == "tail_lizard" || part == "waggingtail_lizard" || part == wagging_type) && !body.get_bodypart(BODY_ZONE_TAIL))
		return
	return ..()

/datum/species/mammal/vox/accessory_primary_color(mob/living/carbon/human/body, part, color_key, advanced)
	if(part == "tail")
		return get_vox_tail_color(body.dna.features, advanced)
	return ..()

/datum/species/mammal/vox/can_wag_tail(mob/living/carbon/human/H) // Bluemoon ADD
	return H?.get_bodypart(BODY_ZONE_TAIL) && ..()

/datum/species/mammal/vox/start_wagging_tail(mob/living/carbon/human/H) // Bluemoon ADD
	// Mood effects can request a wag without going through the emote.
	if(can_wag_tail(H))
		return ..()

/datum/species/mammal/vox/random_name(gender,unique,lastname)
	if(unique)
		return random_unique_vox_name()

	var/randname = vox_name()

	if(lastname)
		randname += " [lastname]"

	return randname

/proc/random_unique_vox_name(attempts_to_find_unique_name=10)
	for(var/i in 1 to attempts_to_find_unique_name)
		. = capitalize(vox_name())

		if(!findname(.))
			break

/proc/vox_name()
	return "[pick(GLOB.vox_names)]"

////////////////////////////////////////////////////////////////////////////////

/mob/living/carbon/human/species/mammal/vox
	race = /datum/species/mammal/vox



///Далее идут предметы и прочий стаф
/////////////////////////////////////////////////////////////////////////////////
/*
 * Nitrogen tank
 */
/obj/item/tank/internals/emergency_nitrogen
	name = "nitrogen tank"
	desc = "A bit extended capacity tank for nitrogen breathing species"
	icon_state = "nitrogen"
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BELT
	w_class = WEIGHT_CLASS_SMALL
	force = 4
	distribute_pressure = TANK_DEFAULT_RELEASE_PRESSURE
	volume = 6


/obj/item/tank/internals/emergency_nitrogen/populate_gas()
	air_contents.set_moles(GAS_N2, (3*ONE_ATMOSPHERE)*volume/(R_IDEAL_GAS_EQUATION*T20C))
	return

/obj/item/tank/internals/emergency_nitrogen/empty/populate_gas()
	return


///////////////////////////////////////////////////////////////////

/obj/item/tank/internals/emergency_nitrogen/double
	name = "double nitrogen tank"
	desc = "Two combined red tanks for nitrogen breathing species"
	icon_state = "nitrogen_double"
	force = 6
	volume = 7


/obj/item/tank/internals/emergency_nitrogen/populate_gas()
	air_contents.set_moles(GAS_N2, (6*ONE_ATMOSPHERE)*volume/(R_IDEAL_GAS_EQUATION*T20C))
	return

/obj/item/tank/internals/emergency_nitrogen/empty/populate_gas()
	return


/////////////

/obj/item/tank/internals/emergency_nitrogen_ext
	name = "extended nitrogen tank"
	desc = "Huge tank for nitrogen breathing species"
	icon_state = "nitrogen_ext"
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BELT
	force = 4
	distribute_pressure = TANK_DEFAULT_RELEASE_PRESSURE
	volume = 12
	w_class = WEIGHT_CLASS_NORMAL


/obj/item/tank/internals/emergency_nitrogen_ext/populate_gas()
	air_contents.set_moles(GAS_N2, (3*ONE_ATMOSPHERE)*volume/(R_IDEAL_GAS_EQUATION*T20C))
	return

/obj/item/tank/internals/emergency_nitrogen_ext/empty/populate_gas()
	return

////////////////////////////////////////

/datum/sprite_accessory/hair/vox_afro
	name = "Vox Afro"
	icon_state = "hair_vox_afro"
	icon = 'modular_bluemoon/kovac_shitcode/icons/hair.dmi'
	recommended_species = list("Vox")

/datum/sprite_accessory/hair/vox_afro/vox_crestedquills
	name = "Vox Crestedquills"
	icon_state = "hair_vox_crestedquills"

/datum/sprite_accessory/hair/zoey/vox_emperorquills
	name = "Vox Emperorquills"
	icon_state = "hair_vox_emperorquills"

/datum/sprite_accessory/hair/vox_afro/vox_horns
	name = "Vox Horns"
	icon_state = "hair_vox_horns"

/datum/sprite_accessory/hair/vox_afro/vox_keelquills
	name = "Vox Keelquills"
	icon_state = "hair_vox_keelquills"

/datum/sprite_accessory/hair/vox_afro/vox_keetquills
	name = "Vox Keetquills"
	icon_state = "hair_vox_keetquillss"

/datum/sprite_accessory/hair/vox_afro/vox_kingly
	name = "Vox Kingly"
	icon_state = "hair_vox_kingly"

/datum/sprite_accessory/hair/vox_afro/vox_mohawk
	name = "Vox Mohawk"
	icon_state = "hair_vox_mohawk"

/datum/sprite_accessory/hair/vox_afro/vox_nights
	name = "Vox Nights"
	icon_state = "hair_vox_nights"

/datum/sprite_accessory/hair/vox_afro/vox_razorclipped
	name = "Vox Razorclipped"
	icon_state = "hair_vox_razorclipped"

/datum/sprite_accessory/hair/vox_afro/vox_razor
	name = "Vox Razor"
	icon_state = "hair_vox_razor"

/datum/sprite_accessory/hair/vox_afro/vox_shortquills
	name = "Vox Shortquills"
	icon_state = "hair_vox_shortquills"

/datum/sprite_accessory/hair/vox_afro/vox_tielquills
	name = "Vox Tielquills"
	icon_state = "hair_vox_tielquills"

/datum/sprite_accessory/hair/vox_afro/vox_yasu
	name = "Vox Yasu"
	icon_state = "hair_vox_yasu"

/datum/sprite_accessory/hair/vox_afro/vox_surf
	name = "Vox Surf"
	icon_state = "vox_surf"

/datum/sprite_accessory/hair/vox_afro/vox_cropped
	name = "Vox Cropped"
	icon_state = "vox_cropped"

/datum/sprite_accessory/hair/vox_afro/vox_rows
	name = "Vox Rows"
	icon_state = "vox_rows"

/datum/sprite_accessory/hair/vox_afro/vox_pony
	name = "Vox Pony"
	icon_state = "vox_pony"

/datum/sprite_accessory/hair/vox_afro/vox_mange
	name = "Vox Mange"
	icon_state = "vox_mange"

/datum/sprite_accessory/hair/vox_afro/vox_ruffhawk
	name = "Vox Ruffhawk"
	icon_state = "vox_ruffhawk"
