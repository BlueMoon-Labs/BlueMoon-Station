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
	var/mob/living/carbon/body = owner
	if(!installed_in(body))
		return
	var/available = can_apply_effects(body)
	if(!installed_in(body))
		return
	if(!available)
		if(effects_applied)
			remove_effects(body)
	else if(!effects_applied)
		apply_effects(body)

/obj/item/organ/accessory/proc/can_apply_effects(mob/living/carbon/body)
	SHOULD_NOT_SLEEP(TRUE)
	return !(organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP))

/obj/item/organ/accessory/proc/apply_effects(mob/living/carbon/body)
	SHOULD_CALL_PARENT(TRUE)
	effects_applied = TRUE
	if(ishuman(body) && (hunger_multiplier != 1 || thirst_multiplier != 1))
		var/mob/living/carbon/human/human = body
		modified_physiology = human.physiology
		if(modified_physiology)
			modified_physiology.set_modifier(src, "accessory", list("hunger_mod" = hunger_multiplier, "thirst_mod" = thirst_multiplier))
	for(var/trait in granted_traits)
		if(!effects_applied || QDELETED(src) || owner != body)
			return
		ADD_TRAIT(body, trait, REF(src))

/obj/item/organ/accessory/proc/remove_effects(mob/living/carbon/body)
	SHOULD_CALL_PARENT(TRUE)
	effects_applied = FALSE
	if(!QDELETED(modified_physiology))
		modified_physiology.remove_modifier(src, "accessory")
	modified_physiology = null
	for(var/trait in granted_traits)
		REMOVE_TRAIT(body, trait, REF(src))

// Модификатор принадлежит детали. Замена ячейки или работа от резерва не переносят его на батарею.
/obj/item/organ/accessory/power_module
	name = "power module"
	desc = "Съёмный модуль энергосистемы синтетического шасси."
	icon_state = "chest_implant"
	status = ORGAN_ROBOTIC
	organ_flags = ORGAN_SYNTHETIC
	installed_signals = list(
		COMSIG_CARBON_POWER_ROUTED = PROC_REF(on_power_change),
		COMSIG_SPECIES_GAIN = PROC_REF(on_power_change),
		COMSIG_SPECIES_LOSS = PROC_REF(on_power_change),
	)

/obj/item/organ/accessory/power_module/can_apply_effects(mob/living/carbon/body)
	return ..() && ishuman(body) && body.dna?.species?.is_active_on(body) && (SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SOCKET)

/obj/item/organ/accessory/power_module/proc/on_power_change(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(body == owner)
		refresh_effects()

/obj/item/organ/accessory/power_module/clear_emp_damage()
	. = ..()
	refresh_effects()

/obj/item/organ/accessory/power_module/backup
	name = "backup power unit"
	desc = "Накапливает до 2 000 GQ, забирая по 5 GQ в секунду из основной батареи. Автоматически питает шасси, когда батарея разряжена или снята. Изначально пуст."
	slot = ORGAN_SLOT_BACKUP_POWER
	ru_name = "резервный аккумулятор"
	ru_name_capital = "Резервный аккумулятор"
	processes_on_life = TRUE
	organ_life_stage = COMSIG_CARBON_POST_ORGAN_LIFE
	var/charge = 0
	var/capacity = 2000
	var/charge_rate = 5

/datum/body_modification/organ_backup_power
	item_type = /obj/item/organ/accessory/power_module/backup
	placement_zones = ORGAN_PLACEMENT_COMPACT
	implant = list(
		"id" = "backup_power", "label" = "Резервный аккумулятор", "cost" = 2,
		"desc" = /obj/item/organ/accessory/power_module/backup::desc,
		"path" = /obj/item/organ/accessory/power_module/backup,
		"requires" = list(ORGAN_SLOT_POWER_CELL = /datum/organ_socket/item/cell),
	)

/obj/item/organ/accessory/power_module/backup/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ORGAN_RECEIVE_RESERVE, PROC_REF(receive_charge))

/obj/item/organ/accessory/power_module/backup/apply_effects(mob/living/carbon/body)
	..()
	RegisterSignal(body, COMSIG_CARBON_POWER_SOURCES, PROC_REF(offer_power))
	RegisterSignal(body, COMSIG_CARBON_POWER_REPORT, PROC_REF(report_power))
	if(charge > 0)
		refresh_power_sources(body)

/obj/item/organ/accessory/power_module/backup/remove_effects(mob/living/carbon/body)
	UnregisterSignal(body, list(COMSIG_CARBON_POWER_SOURCES, COMSIG_CARBON_POWER_REPORT))
	..()
	if(charge > 0)
		refresh_power_sources(body)

// Пустой модуль не вытесняет общий запас шасси без установленной ячейки.
/obj/item/organ/accessory/power_module/backup/proc/offer_power(mob/living/carbon/body, datum/power_sources/choices)
	SIGNAL_HANDLER
	if(charge > 0 && can_supply(body))
		choices.offer_supply(src, slot, PROC_REF(supply_level), PROC_REF(discharge), POWER_SOURCE_BACKUP)

/obj/item/organ/accessory/power_module/backup/proc/report_power(mob/living/carbon/body, datum/power_report/report)
	SIGNAL_HANDLER
	if(!QDELETED(report) && can_supply(body))
		report.reserve_percent = round(100 * charge / capacity, 1)

/obj/item/organ/accessory/power_module/backup/proc/can_supply(mob/living/carbon/body)
	return effects_applied && installed_in(body) && !(organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP))

/obj/item/organ/accessory/power_module/backup/proc/supply_level(mob/living/carbon/body)
	if(can_supply(body))
		return charge > 0 ? clamp(round(charge / capacity * NUTRITION_LEVEL_FULL, 1), 1, NUTRITION_LEVEL_FULL) : 0

/obj/item/organ/accessory/power_module/backup/proc/discharge(mob/living/carbon/body, datum/requester, amount, exact)
	if(amount >= 0 || charge <= 0 || (exact && charge < -amount) || !can_supply(body))
		return COMPONENT_POWER_REJECTED
	charge = max(0, charge + amount)
	if(!charge)
		refresh_power_sources(body)
	return COMPONENT_POWER_TRANSFERRED

/obj/item/organ/accessory/power_module/backup/on_life(seconds, times_fired, processed = NONE)
	if(charge >= capacity || seconds <= 0 || !can_supply(owner) || owner.stat == DEAD)
		return
	SEND_SIGNAL(owner, COMSIG_CARBON_CHARGE_RESERVE, src, min(capacity - charge, charge_rate * seconds))

/obj/item/organ/accessory/power_module/backup/proc/receive_charge(obj/item/organ/recipient, mob/living/carbon/body, amount)
	SIGNAL_HANDLER
	if(!isnum(amount) || amount <= 0 || amount > capacity - charge || !can_supply(body) || body.stat == DEAD)
		return COMPONENT_POWER_REJECTED
	. = COMPONENT_POWER_TRANSFERRED
	if(!charge)
		. |= COMPONENT_POWER_SOURCE_ADDED
	charge += amount

/obj/item/organ/accessory/power_module/power_saving
	name = "power regulator"
	desc = "Снижает постоянный расход энергии шасси на 40%. Не влияет на разовые затраты устройств."
	slot = ORGAN_SLOT_POWER_SAVING
	ru_name = "модуль энергосбережения"
	ru_name_capital = "Модуль энергосбережения"
	hunger_multiplier = 0.6

/datum/body_modification/organ_power_saving
	item_type = /obj/item/organ/accessory/power_module/power_saving
	placement_zones = ORGAN_PLACEMENT_COMPACT
	implant = list(
		"id" = "power_saving", "label" = "Энергосбережение", "cost" = 2,
		"desc" = /obj/item/organ/accessory/power_module/power_saving::desc,
		"path" = /obj/item/organ/accessory/power_module/power_saving,
		"requires" = list(ORGAN_SLOT_POWER_CELL = /datum/organ_socket/item/cell),
		"incompatible_quirks" = list(/datum/quirk/thirsty::name, /datum/quirk/hungry::name),
	)

/obj/item/organ/accessory/power_module/coolant_generator
	name = "coolant generator"
	desc = "При исправной системе охлаждения вода восполняет в пять раз больше хладагента. Повышает постоянный расход энергии на 15%."
	slot = ORGAN_SLOT_COOLANT_GENERATOR
	ru_name = "генератор хладагента"
	ru_name_capital = "Генератор хладагента"
	hunger_multiplier = 1.15
	life_functions = list(COMSIG_CARBON_WATER_RECOVERY = PROC_REF(water_recovery))

/datum/body_modification/organ_coolant_generator
	item_type = /obj/item/organ/accessory/power_module/coolant_generator
	placement_zones = ORGAN_PLACEMENT_TORSO
	implant = list(
		"id" = "coolant_generator", "label" = "Генератор хладагента", "cost" = 2,
		"desc" = /obj/item/organ/accessory/power_module/coolant_generator::desc,
		"path" = /obj/item/organ/accessory/power_module/coolant_generator,
		"requires" = list(ORGAN_SLOT_POWER_CELL = /datum/organ_socket/item/cell, ORGAN_SLOT_LUNGS = /obj/item/organ/lungs/ipc),
		"incompatible_quirks" = list(/datum/quirk/thirsty::name),
	)

/obj/item/organ/accessory/power_module/coolant_generator/proc/water_recovery(mob/living/carbon/body)
	SHOULD_NOT_SLEEP(TRUE)
	if(!effects_applied || !installed_in(body))
		return null
	var/cooling = SEND_SIGNAL(body, COMSIG_CARBON_COOLING_STATUS)
	if((cooling & COOLING_INSTALLED) && !(cooling & COOLING_FAILED) && effects_applied && installed_in(body))
		return 5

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
