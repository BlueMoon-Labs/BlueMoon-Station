// Дополнительные органы дают эффект только на время исправной установки, независимо от происхождения.
/obj/item/organ/accessory
	name = "accessory gland"
	desc = "Дополнительная железа, регулирующая работу организма."
	icon_state = "appendix"
	organ_flags = ORGAN_NO_SPOIL
	processes_on_life = FALSE
	var/list/granted_traits
	var/hunger_multiplier = 1
	var/thirst_multiplier = 1
	var/datum/physiology/modified_physiology
	var/effects_applied = FALSE

/obj/item/organ/accessory/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ORGAN_REMOVED, PROC_REF(on_detach))

/obj/item/organ/accessory/on_life(seconds, times_fired, processed)
	return

/obj/item/organ/accessory/Insert(mob/living/carbon/body, special, drop_if_replaced)
	. = ..()
	if(!. || owner != body || QDELETED(src))
		return FALSE
	refresh_effects()
	return !QDELETED(src) && !QDELETED(body) && owner == body

/obj/item/organ/accessory/proc/on_detach()
	SIGNAL_HANDLER
	if(effects_applied)
		remove_effects(owner)

/obj/item/organ/accessory/check_damage_thresholds()
	var/was_failing = organ_flags & ORGAN_FAILING
	. = ..()
	if(was_failing != (organ_flags & ORGAN_FAILING))
		refresh_effects()

/obj/item/organ/accessory/proc/refresh_effects()
	if(QDELETED(owner) || QDELETED(src) || owner.getorganslot(slot) != src)
		return
	if(organ_flags & ORGAN_FAILING)
		if(effects_applied)
			remove_effects(owner)
	else if(!effects_applied)
		apply_effects(owner)

/obj/item/organ/accessory/proc/apply_effects(mob/living/carbon/body)
	SHOULD_CALL_PARENT(TRUE)
	effects_applied = TRUE
	if(ishuman(body) && (hunger_multiplier != 1 || thirst_multiplier != 1))
		var/mob/living/carbon/human/human = body
		modified_physiology = human.physiology
		if(modified_physiology)
			modified_physiology.hunger_mod *= hunger_multiplier
			modified_physiology.thirst_mod *= thirst_multiplier
	for(var/trait in granted_traits)
		if(!effects_applied || QDELETED(src) || owner != body)
			return
		ADD_TRAIT(body, trait, REF(src))

/obj/item/organ/accessory/proc/remove_effects(mob/living/carbon/body)
	SHOULD_CALL_PARENT(TRUE)
	effects_applied = FALSE
	if(!QDELETED(modified_physiology))
		modified_physiology.hunger_mod /= hunger_multiplier
		modified_physiology.thirst_mod /= thirst_multiplier
	modified_physiology = null
	for(var/trait in granted_traits)
		REMOVE_TRAIT(body, trait, REF(src))

// Для прежних ежесекундных эффектов сохраняем период SSquirks и паузу после смерти.
// Снятие происходит до того, как базовый Remove() передаст свободный предмет SSobj.
/obj/item/organ/accessory/periodic/apply_effects(mob/living/carbon/body)
	. = ..()
	if(effects_applied && owner == body && !QDELETED(src))
		START_PROCESSING(SSquirks, src)

/obj/item/organ/accessory/periodic/remove_effects(mob/living/carbon/body)
	STOP_PROCESSING(SSquirks, src)
	return ..()

/obj/item/organ/accessory/periodic/on_death(seconds, times_fired)
	if(!owner)
		return ..()

/obj/item/organ/accessory/periodic/process(seconds_per_tick, times_fired)
	if(!owner)
		return ..()
	if(effects_applied && !QDELETED(owner) && owner.stat != DEAD)
		process_body(owner)

/obj/item/organ/accessory/periodic/proc/process_body(mob/living/carbon/body)
	SHOULD_NOT_SLEEP(TRUE)

/obj/item/organ/accessory/periodic/brain_tumor
	name = "cerebral tumor"
	desc = "Новообразование, которое постепенно повреждает носитель сознания."
	icon_state = "blacktumor"
	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_BRAIN_TUMOR
	associated_slot = ORGAN_SLOT_BRAIN

/obj/item/organ/accessory/periodic/brain_tumor/process_body(mob/living/carbon/body)
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 0.2)

// Учитываем уже обработанную дозу. Тип передаётся по значению, так как реагент мог закончиться.
/obj/item/organ/accessory/periodic/diet
	associated_slot = ORGAN_SLOT_STOMACH
	installed_signals = list(
		COMSIG_CARBON_REAGENT_PROCESSED = PROC_REF(on_processed_dose),
		COMSIG_CARBON_NUTRITION_RULES = PROC_REF(on_nutrition_rules),
	)
	var/list/nutrition_by_family

/obj/item/organ/accessory/periodic/diet/process_body(mob/living/carbon/body)
	body.adjust_nutrition(-0.09)

/obj/item/organ/accessory/periodic/diet/proc/on_processed_dose(mob/living/carbon/body, dose_type)
	SIGNAL_HANDLER
	if(!effects_applied || !installed_in(body))
		return
	for(var/family in nutrition_by_family)
		if(ispath(dose_type, family))
			body.adjust_nutrition(nutrition_by_family[family])
			return

/obj/item/organ/accessory/periodic/diet/proc/on_nutrition_rules(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(effects_applied && installed_in(body))
		return nutrition_rules(body)

/obj/item/organ/accessory/periodic/diet/proc/nutrition_rules(mob/living/carbon/body)
	return NUTRITION_SKIP_FULL_MOOD
