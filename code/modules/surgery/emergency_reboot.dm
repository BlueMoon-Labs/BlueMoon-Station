//Emergency Reboot: A surgery that allows for revival of Synthetics without the need for a defib. Doesn't all all the organs like the Revival surgery though.

/datum/surgery/emergency_reboot
	name = "Emergency Reboot"
	desc = "Запускает экстренную перезагрузку синтетика, если его тело способно поддерживать работу систем."
	target_organ_slot = ORGAN_SLOT_BRAIN
	requires_bodypart_type = 0 // У живого взломанного синтетика отсек с ядром может быть органическим.
	steps = list(/datum/surgery_step/mechanic_open, /datum/surgery_step/open_hatch, /datum/surgery_step/mechanic_unwrench, /datum/surgery_step/force_reboot, /datum/surgery_step/mechanic_wrench, /datum/surgery_step/mechanic_close)
	icon = 'modular_bluemoon/phenyamomota/icon/obj/tools.dmi'
	icon_state = "multitool_wiring"
	radial_priority = SURGERY_RADIAL_PRIORITY_HEAL_EMERGENCY
	required_organ_operation = BRAIN_OP_REBOOT

/datum/surgery/emergency_reboot/check_organ_operation(mob/living/carbon/patient, operation = required_organ_operation)
	// Для устранения взлома у живой цели и закрытия разреза не требуется оживление.
	if(patient.stat != DEAD)
		return ..(patient, NONE)
	return ..()

/datum/surgery/emergency_reboot/can_start(mob/user, mob/living/carbon/target, obj/item/tool, limb_id)
	if(!..())
		return FALSE
	var/datum/status_effect/malf_protocol_breach/protocol_breach = target.has_status_effect(/datum/status_effect/malf_protocol_breach)
	if(protocol_breach && target.stat != DEAD)
		return HAS_TRAIT(target, TRAIT_ROBOTIC_ORGANISM) && (target.stat == UNCONSCIOUS || target.restrained())

	if(target.stat != DEAD)
		return FALSE
	// Допуск сознания проверяется в revive(), чтобы отсутствие игрока не скрывало операцию.
	if(!HAS_TRAIT(target, TRAIT_ROBOTIC_ORGANISM))
		return FALSE
	var/obj/item/bodypart/brain_part = get_target_bodypart(target, target.get_anatomy_zone(ORGAN_SLOT_BRAIN))
	return !!brain_part?.is_robotic_limb()

/datum/surgery_step/force_reboot
	name = "Инициировать Перезагрузку Системы"
	implements = list(TOOL_MULTITOOL = 100, /obj/item/borg/upgrade/restart = 100)
	time = 100

/datum/surgery_step/force_reboot/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	display_results(user, target, span_notice("Вы готовитесь перезагрузить системы [target]."),
		"[user] готовится перезагрузить системы [target] с помощью [tool].",
		"[user] готовится перезагрузить системы [target] с помощью [tool].")
	if(target.has_status_effect(/datum/status_effect/malf_protocol_breach) && target.stat != DEAD)
		return
	target.notify_ghost_cloning("Кто-то пытается перезагрузить ваши системы! Вернитесь в тело, если хотите ожить.", source = target)

/datum/surgery_step/force_reboot/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	display_results(user, target, span_notice("Вы запускаете перезагрузку систем [target]."),
		"[user] запускает перезагрузку систем [target].",
		"[user] запускает перезагрузку систем [target].")
	var/datum/status_effect/malf_protocol_breach/protocol_breach = target.has_status_effect(/datum/status_effect/malf_protocol_breach)
	if(protocol_breach && target.stat != DEAD)
		protocol_breach.clear_hack(user)
		target.visible_message("[user] успешно восстанавливает системы [target].")
		return TRUE

	target.adjustOxyLoss(-50, 0)
	target.updatehealth()
	if(target.revive(medical_revive = TRUE))
		target.visible_message("Индикаторы [target] снова загораются!")
		target.emote("ping")
		if(protocol_breach)
			protocol_breach.clear_hack(user)
		// BLUEMOON EDIT START - изменение памяти после смерти
		target.mind?.revival_handle_memory("force reboot")
		// BLUEMOON EDIT END
		return TRUE
	else
		target.visible_message("Индикаторы [target] несколько раз мигают и снова гаснут...")
		return FALSE

/datum/surgery_step/force_reboot/failure(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	. = ..()
	display_results(user, target, span_warning("Системы [target] не отвечают на попытку перезагрузки."),
		"[user] пытается перезагрузить системы [target] без видимого результата.",
		"[user] пытается перезагрузить системы [target] без видимого результата.")
	target.adjustOrganLoss(ORGAN_SLOT_BRAIN, 15, 199)
