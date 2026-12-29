/obj/item/disk/surgery/brainwashing
	name = "Brainwashing Surgery Disk"
	desc = "Диск содержит инструкции о том, как внушить приказ мозгу, делая его основной целью пациента."
	surgeries = list(
	/datum/surgery/advanced/brainwashing,
	/datum/surgery/advanced/robot_brainwashing)

/datum/surgery/advanced/brainwashing
	name = "Brainwashing"
	desc = "Хирургическая процедура, которая непосредственно внедряет директиву в мозг пациента, делая ее абсолютным приоритетом. Ее можно устранить с помощью имплантата mindshield."
	steps = list(
	/datum/surgery_step/incise,
	/datum/surgery_step/retract_skin,
	/datum/surgery_step/saw,
	/datum/surgery_step/clamp_bleeders,
	/datum/surgery_step/brainwash,
	/datum/surgery_step/close)

	target_mobtypes = list(/mob/living/carbon/human)
	target_organ_slot = ORGAN_SLOT_BRAIN
	is_healing = FALSE // BLUEMOON ADD
	icon = 'icons/mob/screen_alert.dmi'
	icon_state = "hypnosis"
	radial_priority = SURGERY_RADIAL_PRIORITY_OTHER_FIRST

//	special_surgery_traits = list(OPERATION_MUST_BE_PERFORMED_AWAKE) // BLUEMOON ADD - операции на мозги проводятся, когда пациент находится в сознаии

/datum/surgery/advanced/brainwashing/can_start(mob/user, mob/living/carbon/target, obj/item/tool, limb_id)
	if(!..())
		return FALSE
	var/obj/item/organ/brain/B = target.getorganslot(ORGAN_SLOT_BRAIN)
	if(!B)
		return FALSE
	return TRUE

/datum/surgery_step/brainwash
	name = "Промыть Мозги"
	implements = list(TOOL_HEMOSTAT = 85, TOOL_WIRECUTTER = 50, /obj/item/stack/packageWrap = 35, /obj/item/stack/cable_coil = 15)
	time = 200
	preop_sound = 'sound/surgery/hemostat1.ogg'
	success_sound = 'sound/surgery/hemostat1.ogg'
	failure_sound = 'sound/surgery/organ2.ogg'
	var/objective
	var/datum/weakref/selected_mind
	var/subject = "мозг"
	var/directive = "Навязчивая мысль захватывает ваше сознание. Вы должны подчиниться!"

/datum/surgery_step/brainwash/selection_valid(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/datum/mind/patient_mind = selected_mind?.resolve()
	return patient_mind && !QDELETED(target) && patient_mind == target.mind && patient_mind.current == target \
		&& !QDELETED(surgery) && surgery.target == target && surgery.has_current_target()

/datum/surgery_step/brainwash/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(QDELETED(target.mind) || target.mind.current != target)
		to_chat(user, span_warning("Сознание пациента не отвечает."))
		return -1
	selected_mind = WEAKREF(target.mind)
	objective = tgui_input_text(user, "Выберите цель, которая отпечатается в сознании пациента.", surgery.name, "", MAX_MESSAGE_LEN, TRUE, TRUE)
	if(!objective || QDELETED(src) || QDELETED(user) || QDELETED(tool) || !selection_valid(user, target, target_zone, tool, surgery))
		return -1
	if(!user.Adjacent(target) || user.get_active_held_item() != tool)
		return -1
	display_results(user, target, span_notice("Вы начинаете внедрять директиву в [subject] [target]."),
		"[user] начинает восстанавливать [subject] [target].", "[user] начинает оперировать [target].")

/datum/surgery_step/brainwash/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(!objective || !selection_valid(user, target, target_zone, tool, surgery))
		return FALSE
	if(HAS_TRAIT(target, TRAIT_MINDSHIELD))
		to_chat(user, span_warning("Устройство в теле пациента тихо жужжит и стирает директиву."))
		return FALSE
	display_results(user, target, span_notice("Вы внедряете директиву в [subject] [target]."),
		"[user] успешно восстанавливает [subject] [target]!", "[user] завершает операцию на [target].")
	to_chat(target, span_userdanger(directive))
	brainwash(target, objective)
	log_directive(user, target)
	return TRUE

/datum/surgery_step/brainwash/proc/log_directive(mob/user, mob/living/carbon/target)
	message_admins("[ADMIN_LOOKUPFLW(user)] surgically brainwashed [ADMIN_LOOKUPFLW(target)] with the objective '[objective]'.")
	user.log_message("has brainwashed [key_name(target)] with the objective '[objective]' using brainwashing surgery.", LOG_ATTACK, target = target)
	target.log_message("has been brainwashed with the objective '[objective]' by [key_name(user)] using brainwashing surgery.", LOG_VICTIM, log_globally=FALSE, target = user)
	log_game("[key_name(user)] surgically brainwashed [key_name(target)] with the objective '[objective]'.")

/datum/surgery_step/brainwash/failure(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(!selection_valid(user, target, target_zone, tool, surgery))
		return FALSE
	display_results(user, target, span_warning("Вы повреждаете [subject] пациента!"),
		span_warning("[user] повреждает [subject] [target]!"), "[user] завершает операцию на [target].")
	target.adjustOrganLoss(ORGAN_SLOT_BRAIN, 40)
	return ..()
