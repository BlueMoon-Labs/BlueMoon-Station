/datum/surgery/robot_brain_surgery
	name = "Reset posibrain logic (Brain surgery)"
	desc = "Восстанавливает штатную логику поведения и матрицу личности синтетика."
	steps = list(
	/datum/surgery_step/mechanic_open,
	/datum/surgery_step/mechanic_unwrench,
	/datum/surgery_step/pry_off_plating,
	/datum/surgery_step/prepare_electronics,
	/datum/surgery_step/fix_robot_brain,
	/datum/surgery_step/mechanic_close)

	target_mobtypes = list(/mob/living/carbon/human, /mob/living/carbon/monkey)
	target_organ_slot = ORGAN_SLOT_BRAIN
	requires_bodypart_type = 0
	icon_state = "posibrain-ipc"
	radial_priority = SURGERY_RADIAL_PRIORITY_HEAL_STATIC
	required_organ_operation = BRAIN_OP_REPAIR

/datum/surgery_step/fix_robot_brain
	name = "Отремонтировать Пози-Мозг"
	implements = list(TOOL_MULTITOOL = 100, TOOL_HEMOSTAT = 35, TOOL_SCREWDRIVER = 15)
	time = 120 //long and complicated

/datum/surgery_step/fix_robot_brain/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	display_results(user, target, span_notice("Вы начинаете восстанавливать матрицу личности [target]."),
		"[user] начинает восстанавливать матрицу личности [target].",
		"[user] начинает ремонтировать [target].")

/datum/surgery_step/fix_robot_brain/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	display_results(user, target, span_notice("Вы восстанавливаете матрицу личности [target]."),
		"[user] успешно восстанавливает матрицу личности [target].",
		"[user] заканчивает ремонт [target].")
	if(target.mind && target.mind.has_antag_datum(/datum/antagonist/brainwashed))
		target.mind.remove_antag_datum(/datum/antagonist/brainwashed)
	target.setOrganLoss(ORGAN_SLOT_BRAIN, target.getOrganLoss(ORGAN_SLOT_BRAIN) - 60)	//we set damage in this case in order to clear the "failing" flag
	target.cure_all_traumas(TRAUMA_RESILIENCE_LOBOTOMY) //Lobotomy tier fix cause you can't clone this!
	return TRUE

/datum/surgery_step/fix_robot_brain/failure(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(target.get_anatomy_item(ORGAN_SLOT_BRAIN))
		display_results(user, target, span_warning("Из-за ошибки вы ещё сильнее повреждаете матрицу личности [target]!"),
			span_warning("[user] ошибается и повреждает матрицу личности [target]!"),
			"[user] заканчивает ремонт [target].")
		target.adjustOrganLoss(ORGAN_SLOT_BRAIN, 60)
		target.gain_trauma_type(BRAIN_TRAUMA_SEVERE, TRAUMA_RESILIENCE_LOBOTOMY)
		..()
	else
		user.visible_message(span_warning("[user] прерывает ремонт [target]."), span_warning("В отсеке больше нечего ремонтировать."))
	return FALSE
