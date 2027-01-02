// ОРГАНЫ. НУ ПЕЧОНОЧКА ТАМ, СЕРДЕЧКО.
/obj/item/organ/nucleation
	name = "орган нуклеации"
	icon = 'modular_bluemoon/krashly/code/modules/mobs/carbon/nucleation/icons/surgery.dmi'
	desc = "Кристаллизированный орган человека. /red Имеет странное переливающееся свечение."

/obj/item/organ/resonant_crystal
	name = "колеблющийся кристалл"
	icon = 'modular_bluemoon/krashly/code/modules/mobs/carbon/nucleation/icons/surgery.dmi'
	icon_state = "resonant-crystal"

/obj/item/organ/heart/strange_crystal
	name = "странный кристалл"
	icon = 'modular_bluemoon/krashly/code/modules/mobs/carbon/nucleation/icons/surgery.dmi'
	icon_state = "strange-crystal"
	ru_name = "кристаллический резонатор"

/datum/body_modification/organ_heart_strange_crystal
	item_type = /obj/item/organ/heart/strange_crystal
	organ_policy = list(
		"base" = /obj/item/organ/heart/strange_crystal,
		"modifications" = list(/datum/organ_modification/reinforced),
	)

/obj/item/organ/eyes/luminescent_crystal
	name = "люминесцентные глаза"
	icon = 'modular_bluemoon/krashly/code/modules/mobs/carbon/nucleation/icons/surgery.dmi'
	icon_state = "crystal-eyes"
	light_color = "#1C1C00"
	ru_name = "люминесцентные глаза"

/datum/body_modification/organ_eyes_luminescent_crystal
	item_type = /obj/item/organ/eyes/luminescent_crystal
	organ_policy = list(
		"base" = /obj/item/organ/eyes/luminescent_crystal,
		"modifications" = list(/datum/organ_modification/light_filter, /datum/organ_modification/reinforced),
	)

/obj/item/organ/eyes/luminescent_crystal/New()
	set_light(2) // ГЛАЗА СВЕТЯТ КАК БАНКА ПИВА НА МЕНЯ НОЧЬЮ ИЗ ХОЛОДИЛЬНИКА.
	..()

/obj/item/organ/brain/crystal // ДУМАЛКА НУКЛЕАЦИИ.
	name = "кристаллизованный мозг"
	icon = 'modular_bluemoon/krashly/code/modules/mobs/carbon/nucleation/icons/surgery.dmi'
	icon_state = "crystal-brain"

// БОМБЕЗНЫЕ ЧУРКИ.
/datum/species/nucleation
	name = "Nucleation"
	id = SPECIES_NUCLEATION
	inherent_biotypes = MOB_ORGANIC|MOB_HUMANOID
	mutant_bodyparts = list("mcolor" = "F8F8F8", "mcolor2" = "F8F8F8", "mcolor3" = "F8F8F8", "mam_snouts" = "None",  "mam_tail" = "None", "deco_wings" = "None",
						"horns" = "None")
	override_bp_icon = 'modular_bluemoon/krashly/code/modules/mobs/carbon/nucleation/icons/r_nucleation.dmi'

	limbs_id = SPECIES_NUCLEATION
	icon_limbs = 'modular_splurt/icons/mob/human_parts_greyscale.dmi'
	damage_overlay_type = "human" // В ДУШЕ МЫ ХУМАН.
	hair_color = "FFFF00" // ВОЛОСЫ ВСЕГДА САЛЬНО-МОЧЕВОГО ЦВЕТА. ДАДИМ ОТПОР НЕФАРАМ С СИНИМИ ВОЛОСАМИ.


	disliked_food = VEGETABLES // МЫ ТОКСИЧНЫЕ УЕБАНЫ, ЧТО ПИТАЕМСЯ СИЛОЙ СОЛНЦА И РАДИАЦИЕЙ. КАКИНЕ ЕЩЕ ОПРАВДАНИЯ.
	liked_food = TOXIC | MEAT | RAW // ЖРЁМ ВСЯКИЙ КАЛЛ.
	toxic_food = ANTITOXIC

	burnmod = 4 // ГАЙД КАК СДОХНУТЬ ЗА 4 СЕКУНДЫ ОТ ОГНЯ.
	brutemod = 2

	species_traits = list(LIPS,NOBLOOD,HAIR) // НЕТ СИСИК, НЕТ ПИСИК, НЕТ КРОВИ (МЫ ВСЁ ТАКИ ФЭМЭЛИ ФРЕНДЛИ СЕРВЕР), А ТАК ЖЕ НИКАКИХ ПОШЛОСТЕЙ.
	inherent_traits = list(TRAIT_NOBREATH,TRAIT_VIRUSIMMUNE,TRAIT_NOBLEED) // Тот кто это делал, явный дурачок. Поправляем Нюклей, теперь они и правда лечатся от радиации.
	species_signals = list(
		COMSIG_CARBON_REAGENT_DOSE = PROC_REF(on_reagent_dose),
		COMSIG_LIVING_RAD_ACT = PROC_REF(on_external_radiation),
	)

	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain/crystal),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/luminescent_crystal),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue),
			),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver/crystal),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach/crystal),
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart/strange_crystal, regenerates = FALSE),
		),
	)
//
/mob/living/carbon/human/species/nucleation
	race = /datum/species/nucleation

// Реакция на допущенную к обмену дозу предшествует облучению. Саму дозу расходует реагент.
/datum/species/nucleation/proc/on_reagent_dose(mob/living/carbon/human/body, dose_type, datum/reagent/chem)
	SIGNAL_HANDLER
	if(!ishuman(body) || !can_metabolize_reagent(body, COMSIG_CARBON_REAGENT_DOSE, chem))
		return
	if(istype(chem, /datum/reagent/radium))
		heal_from_radiation(body, 3 * REM, 3 * REM, REM)
	else if(istype(chem, /datum/reagent/uranium))
		heal_from_radiation(body, 1.5 * REM, REM)
	else if(istype(chem, /datum/reagent/toxin/polonium))
		heal_from_radiation(body, 2 * REM, REM)

/datum/species/nucleation/proc/heal_from_radiation(mob/living/carbon/human/body, physical, toxins, clone_damage = 0)
	body.adjustBruteLoss(-physical, FALSE)
	if(!is_active_on(body))
		return
	body.adjustFireLoss(-physical, FALSE)
	if(!is_active_on(body))
		return
	body.adjustToxLoss(-toxins, FALSE)
	if(clone_damage && is_active_on(body))
		body.adjustCloneLoss(-clone_damage, FALSE)

// Внешнюю дозу преобразует текущий вид тела, независимо от исходного класса моба.
/datum/species/nucleation/proc/on_external_radiation(mob/living/carbon/human/body, amount)
	SIGNAL_HANDLER
	if(!is_active_on(body))
		return
	amount -= RAD_BACKGROUND_RADIATION
	var/blocked = body.getarmor(null, RAD)
	if(!is_active_on(body))
		return
	if(blocked >= 100)
		return COMPONENT_LIVING_RADIATION_HANDLED
	var/rad_to_add = (amount*RAD_MOB_COEFFICIENT)/max(1, (body.radiation**2)*RAD_OVERDOSE_REDUCTION)
	rad_to_add = rad_to_add * (100 - blocked)/100
	if(rad_to_add > 0)
		body.radiation += rad_to_add
		body.adjustBruteLoss(-min(rad_to_add * 0.7, 2), FALSE)
		if(!is_active_on(body))
			return COMPONENT_LIVING_RADIATION_HANDLED
		body.adjustFireLoss(-min(rad_to_add * 0.7, 2), FALSE)
		if(!is_active_on(body))
			return COMPONENT_LIVING_RADIATION_HANDLED
		body.adjustToxLoss(-min(rad_to_add * 0.5, 1.5), FALSE)
	return COMPONENT_LIVING_RADIATION_HANDLED

// Вид целиком заменяет обычную стадию радиации, в том числе при нулевом запасе.
/datum/species/nucleation/handle_mutations_and_radiation(mob/living/carbon/human/body)
	if(body.radiation <= 0)
		body.radiation = 0
		return TRUE
	var/heal = 1.5
	if(body.radiation > 150)
		heal = 2.5
	else if(body.radiation > 50)
		heal = 2
	heal_from_radiation(body, heal, heal * 0.7, 0.5)
	if(is_active_on(body))
		body.radiation = max(body.radiation - RAD_LOSS_PER_TICK - 1.2, 0)
	return TRUE

/datum/action/innate/ability/shahid // НУ ТИПА ТАКОЙ ЖЕ ВЗРЫВ КАК И ПРИ СМЕРТИ - ТОЛЬКО НАМЕРЕННЫЙ И В ДВА РАЗА СИЛЬНЕЕ.
	name = "Blow yourself up"
	check_flags = AB_CHECK_CONSCIOUS
	button_icon_state = "explosion"
	icon_icon = 'icons/mob/actions/actions.dmi'
	background_icon_state = "bg_alien"
	required_mobility_flags = NONE

/datum/action/innate/ability/shahid/Activate()
	var/mob/living/body = owner
	if(!istype(body) || QDELETED(body) || !IsAvailable())
		return FALSE
	var/turf/position = get_turf(body)
	if(!position)
		return FALSE
	explosion(position, 0, 1, 6, 9, flame_range = 6)
	if(!QDELETED(body))
		qdel(body)
	return TRUE

/datum/species/nucleation/on_species_gain(mob/living/carbon/body, datum/species/old_species, pref_load)
	. = ..()
	set_species_glow(body, 4, 1, "#1C1C00")

/datum/species/nucleation/spec_death(gibbed, mob/living/carbon/human/body)
	if(!is_active_on(body) || body.stat != DEAD)
		return
	var/turf/position = get_turf(body)
	if(position)
		body.visible_message(span_warning("Тело [body] взрывается, оставляя после себя множество микроскопических кристаллов!"))
		explosion(position, 0, 1, 4, 6, flame_range = 5)
	if(is_active_on(body) && body.stat == DEAD)
		qdel(body)

/datum/sprite_accessory/hair/nucleation // ТОП 7 НЕФАРСКИХ СТРИЖЕК ЧТОБ ТЕБЯ ОТПИЗДИЛИ В ПОДВОРОТНЯХ.
	name = "Nucleation Hair 1"
	icon_state = "crystal_s"
	icon = 'modular_bluemoon/krashly/code/modules/mobs/carbon/nucleation/icons/nucleation_face.dmi'
	do_colouration = FALSE
	recommended_species = list(SPECIES_NUCLEATION)

/datum/sprite_accessory/hair/nucleation/betaburns
	name = "Nucleation Hair 2"
	icon_state = "betaburns_s"

/datum/sprite_accessory/hair/nucleation/fallout
	name = "Nucleation Hair 3"
	icon_state = "fallout_s"

/datum/sprite_accessory/hair/nucleation/frission
	name = "Nucleation Hair 4"
	icon_state = "frission_s"

/datum/sprite_accessory/hair/nucleation/gammaray
	name = "Nucleation Hair 5"
	icon_state = "gammaray_s"

/datum/sprite_accessory/hair/nucleation/neutron
	name = "Nucleation Hair 6"
	icon_state = "neutron_s"

/datum/sprite_accessory/hair/nucleation/radical
	name = "Nucleation Hair 7"
	icon_state = "radical_s"
