/datum/surgery/advanced/robot_brainwashing
	name = "Reprogramming"
	desc = "Хирургическая процедура, при которой директивы жестко встраиваются в логические программы пациента, что делает их абсолютным приоритетом. Их можно удалить с помощью имплантата mindshield."
	target_organ_slot = ORGAN_SLOT_BRAIN
	requires_bodypart_type = BODYPART_ROBOTIC
	steps = list(/datum/surgery_step/mechanic_open,
	/datum/surgery_step/open_hatch,
	/datum/surgery_step/mechanic_unwrench,
	/datum/surgery_step/prepare_electronics,
	/datum/surgery_step/brainwash/reprogram,
	/datum/surgery_step/mechanic_wrench,
	/datum/surgery_step/mechanic_close)

	is_healing = FALSE // BLUEMOON ADD
	icon = 'icons/mob/screen_alert.dmi'
	icon_state = "hypnosis"
	radial_priority = SURGERY_RADIAL_PRIORITY_OTHER_FIRST

/datum/surgery/advanced/robot_brainwashing/can_start(mob/user, mob/living/carbon/target, obj/item/tool, limb_id)
	if(!..())
		return FALSE
	return !!target.get_anatomy_item(ORGAN_SLOT_BRAIN)

/datum/surgery_step/brainwash/reprogram
	name = "Перепрограммировать"
	implements = list(TOOL_MULTITOOL = 85, TOOL_HEMOSTAT = 50, TOOL_WIRECUTTER = 35, /obj/item/stack/packageWrap = 35, /obj/item/stack/cable_coil = 15, /obj/item/card/emag = 100)
	preop_sound = null
	success_sound = null
	failure_sound = null
	subject = "логические контуры"
	directive = "В вашем сознании появилась новая директива. Вы должны подчиниться!"

/datum/surgery_step/brainwash/reprogram/log_directive(mob/user, mob/living/carbon/target)
	message_admins("[ADMIN_LOOKUPFLW(user)] surgically synth-brainwashed [ADMIN_LOOKUPFLW(target)] with the objective '[objective]'.")
	log_game("[key_name(user)] surgically synth-brainwashed [key_name(target)] with the objective '[objective]'.")
