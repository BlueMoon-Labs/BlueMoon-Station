/datum/surgery/cardioversion
	name = "Emergency Cardioversion Induction"
	desc = "Хирургическая шоковая процедура, используемая для экстренного запуска сердца. Способна запустить, даже сердце пораженное некрозом. Разряд электричества так-же стимулирует мозг, заставляя его заработать, даже при некрозе."
	steps = list(/datum/surgery_step/incise, /datum/surgery_step/retract_skin, /datum/surgery_step/saw, /datum/surgery_step/clamp_bleeders,
				 /datum/surgery_step/incise_heart, /datum/surgery_step/ventricular_electrotherapy, /datum/surgery_step/close)
	target_organ_slot = ORGAN_SLOT_HEART
	requires_bodypart_type = BODYPART_ORGANIC
	special_surgery_traits = list(OPERATION_NEED_FULL_ANESTHETIC) // BLUEMOON ADD - операция требует, чтобы пациент находился без сознания
	icon = 'icons/obj/defibrillators.dmi'
	icon_state = "syndiepaddles1"
	radial_priority = SURGERY_RADIAL_PRIORITY_HEAL_EMERGENCY

/datum/surgery/cardioversion/can_start(mob/user, mob/living/patient, obj/item/tool, limb_id)
	. = ..()
	if(!.)
		return .
	if(patient.stat != DEAD || !patient.can_be_medically_revived())
		. = FALSE

/datum/surgery_step/ventricular_electrotherapy
	name = "Желудочковая Электротерапия"
	implements = list(/obj/item/shockpaddles = 90, /obj/item/defibrillator = 75, /obj/item/inducer = 55, /obj/item/stock_parts/cell = 25) //Just because the idea of a new player using the whole magine to defib is hillarious to me
	time = 5 SECONDS
	repeatable = TRUE
	var/datum/resuscitation/attempt
	var/applying_paddles = FALSE

/datum/surgery_step/ventricular_electrotherapy/Destroy()
	QDEL_NULL(attempt)
	return ..()

/datum/surgery_step/ventricular_electrotherapy/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(target.stat != DEAD || !target.can_be_medically_revived())
		return -1
	if(istype(tool, /obj/item/shockpaddles))
		var/obj/item/shockpaddles/paddles = tool
		if(user.a_intent != INTENT_HELP || !paddles.ready_for_use(user))
			return -1
	QDEL_NULL(attempt)
	attempt = new(target)
	display_results(user, target, span_notice("Вы готовите [tool] для прямой стимуляции сердца [target]."),
		"[user] готовится приложить [tool] к сердцу [target].",
		"[user] готовит [tool] к работе.")
	target.notify_ghost_cloning("Вам проводят экстренную кардиоверсию. Вернитесь в тело, если хотите ожить!", source = target)
	playsound(target, 'sound/machines/defib_charge.ogg', 75, FALSE)

/datum/surgery_step/ventricular_electrotherapy/selection_valid(mob/user, mob/living/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(!attempt?.current() || attempt.patient != target || target.stat != DEAD || !target.can_be_medically_revived())
		return FALSE
	if(istype(tool, /obj/item/shockpaddles))
		var/obj/item/shockpaddles/paddles = tool
		return user.a_intent == INTENT_HELP && paddles.ready_for_use(user, applying_paddles)
	return TRUE

/datum/surgery_step/ventricular_electrotherapy/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(!selection_valid(user, target, target_zone, tool, surgery))
		return FALSE
	var/expected_status = surgery.status
	display_results(user, target, span_notice("Вы прикладываете [tool] к сердцу [target] и готовитесь дать разряд."),
		"[user] прикладывает [tool] к сердцу [target].", "")
	if(istype(tool, /obj/item/shockpaddles))
		var/obj/item/shockpaddles/paddles = tool
		var/datum/callback/check = CALLBACK(src, PROC_REF(prepare_pulse), user, target, target_zone, tool, surgery, expected_status)
		applying_paddles = TRUE
		. = paddles.do_help(target, user, check)
		applying_paddles = FALSE
		qdel(check)
		return
	if(!do_after(user, 5 SECONDS, target = target) || !prepare_pulse(user, target, target_zone, tool, surgery, expected_status, TRUE))
		return FALSE
	var/reason = attempt.failure_reason(DEFIB_TIME_LIMIT * 10, round(world.time - target.timeofdeath))
	if(reason || !attempt.restart())
		to_chat(user, span_warning("Разряд не помог. [reason || "Тело не может поддерживать жизнь."]"))
		playsound(target, 'sound/machines/defib_failed.ogg', 50, FALSE)
		return FALSE
	target.visible_message(span_notice("После разряда сердечный ритм [target] выравнивается."))
	playsound(target, 'sound/machines/defib_success.ogg', 50, FALSE)
	target.mind?.revival_handle_memory("ghetto defibrillation")
	log_combat(user, target, "revived", "Emergency Cardioversion Induction")
	return TRUE

// Электроды вызывают проверку после каждого ожидания. Стимуляция происходит один раз перед разрядом.
/datum/surgery_step/ventricular_electrotherapy/proc/prepare_pulse(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery, expected_status, final_stage)
	SHOULD_CALL_PARENT(TRUE)
	if(!can_resume(user, target, target_zone, tool, surgery, expected_status))
		return FALSE
	if(!final_stage)
		return TRUE
	playsound(target, 'sound/machines/defib_zap.ogg', 75, TRUE, -1)
	playsound(target, "bodyfall", 50, TRUE)
	target.adjustBruteLoss(10)
	if(!attempt?.current() || QDELETED(surgery))
		return FALSE
	var/static/list/stimulation = list(ORGAN_SLOT_HEART = 15, ORGAN_SLOT_BRAIN = 5)
	SEND_SIGNAL(target, COMSIG_CARBON_STIMULATE_ORGANS, 0, stimulation)
	if(!attempt?.current() || QDELETED(surgery))
		return FALSE
	target.electrocute_act(0, tool, 1, SHOCK_ILLUSION)
	return attempt?.current() && !QDELETED(surgery) && surgery.has_current_target() && target.stat == DEAD

/datum/surgery_step/ventricular_electrotherapy/failure(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	. = ..()
	playsound(target, 'sound/machines/defib_zap.ogg', 75, TRUE, -1)
	playsound(target, "bodyfall", 50, TRUE)
	display_results(user, target, span_warning("Ошибочный разряд проходит через тело пациента!"),
		span_warning("[user] ошибается, и тело [target] дёргается от разряда!"),
		span_warning("Тело [target] дёргается от разряда!"))
	target.electrocute_act(25, tool, 1, SHOCK_ILLUSION)
	target.adjustFireLoss(10)
	target.emote("flip")
	if(attempt?.current())
		target.adjustOrganLoss(ORGAN_SLOT_HEART, 10)
