/// Сколько держится экстренная проекция на голопадах.
#define AI_HOLO_BROADCAST_DURATION (15 SECONDS)
/// Дальность, на которой слышно голограмму у голопада.
#define AI_HOLO_BROADCAST_RANGE 7

/** Открывает заряжаемую способность экстренного оповещения через все голопады станции. */
/datum/ai_project/emergency_holo_broadcast
	name = "Экстренное голооповещение"
	description = "ИИ проецирует себя на всех свободных голопадах станции и зачитывает экстренное сообщение. Занятые вызовом и защищённые голопады не перехватываются."
	research_cost = 500
	ram_required = 0
	can_be_run = FALSE
	category = AI_PROJECT_MISC
	ability_path = /datum/action/innate/ai/holo_emergency_broadcast
	ability_recharge_cost = 250

/datum/ai_project/emergency_holo_broadcast/finish()
	add_ability(/datum/action/innate/ai/holo_emergency_broadcast)

/** Отправляет экстренный текст на все свободные голопады своей станции. */
/datum/action/innate/ai/holo_emergency_broadcast
	name = "Экстренное голооповещение"
	desc = "Проецирует вас на всех свободных голопадах станции и зачитывает экстренное сообщение."
	button_icon_state = "emergency_lights"
	uses = 1
	max_uses = 1
	auto_use_uses = FALSE
	/// Время жизни проекции; вынесено для проверок и настройки.
	var/broadcast_duration = AI_HOLO_BROADCAST_DURATION

/datum/action/innate/ai/holo_emergency_broadcast/IsAvailable(silent = FALSE)
	if(!uses)
		if(!silent && owner)
			to_chat(owner, span_warning("Экстренное голооповещение не имеет зарядов. Дождитесь перезарядки через нейронную панель."))
		return FALSE
	. = ..()
	if(QDELETED(owner_AI) || owner_AI.control_disabled || owner_AI.incapacitated() || !owner_AI.in_network_core())
		if(!silent && owner && !QDELETED(owner_AI))
			to_chat(owner, span_warning("Экстренное голооповещение доступно только ИИ в рабочем ядре с включённым управлением."))
		return FALSE
	return .

/datum/action/innate/ai/holo_emergency_broadcast/adjust_uses(amt, silent)
	uses = clamp(uses + amt, 0, max_uses)
	UpdateButtons()

/datum/action/innate/ai/holo_emergency_broadcast/Activate()
	if(!IsAvailable(TRUE))
		to_chat(owner, span_warning("Экстренное голооповещение доступно только ИИ в рабочем ядре с включённым управлением."))
		return
	var/input = tgui_input_text(owner, "Напишите экстренное сообщение для голопад-оповещения.", "Экстренное голооповещение", multiline = TRUE, max_length = MAX_MESSAGE_LEN)
	if(!input || QDELETED(owner_AI) || !IsAvailable(TRUE))
		return
	var/message = trim(copytext_char(sanitize(input), 1, MAX_MESSAGE_LEN))
	if(!length(message))
		return
	var/datum/language/language = owner_AI.get_selected_language()
	message = owner_AI.treat_message(message, language)
	if(!length(message))
		return

	var/datum/ai_holo_broadcast/broadcast = new(owner_AI, message, language, broadcast_duration)
	if(!length(broadcast.holograms))
		to_chat(owner, span_warning("Не найдено свободных голопадов для экстренного оповещения."))
		qdel(broadcast)
		return

	owner_AI.log_talk(message, LOG_SAY, tag = "emergency holopad broadcast")
	message_admins("[ADMIN_LOOKUPFLW(owner_AI)] made an emergency holopad broadcast: [message]")
	adjust_uses(-1)
	to_chat(owner, span_notice("Экстренное голооповещение передано. Затронуто голопадов: [length(broadcast.holograms)]."))

/** Временная проекция ИИ на всех свободных голопадах и общее экстренное сообщение. */
/datum/ai_holo_broadcast
	/// ИИ, чья голограмма и голос передаются на голопады.
	var/mob/living/silicon/ai/speaker
	/// Текст, который зачитывает каждая проекция.
	var/message
	/// Созданные голограммы для единовременной очистки.
	var/list/holograms = list()

/datum/ai_holo_broadcast/New(mob/living/silicon/ai/speaker, message, datum/language/language, duration = AI_HOLO_BROADCAST_DURATION)
	if(QDELETED(speaker) || !length(message))
		return
	src.speaker = speaker
	src.message = message
	var/list/spans = speaker.get_speech_spans(language, MODE_HOLOPAD)

	for(var/obj/machinery/holopad/pad as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/holopad))
		if(!eligible(pad))
			continue
		var/obj/effect/overlay/holo_pad_hologram/hologram = new(pad.loc)
		hologram.icon = speaker.holo_icon
		hologram.color = speaker.hologram_color
		hologram.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
		hologram.layer = FLY_LAYER
		hologram.set_anchored(TRUE)
		hologram.name = "[speaker.name] (голограмма)"
		hologram.set_light(2)
		playsound(pad, 'sound/machines/ping.ogg', 100)
		pad.visible_message(span_notice("Голограмма [speaker.name] разворачивается над голопадом."))
		speaker.send_speech(message, AI_HOLO_BROADCAST_RANGE, hologram, "robot", spans, language, MODE_HOLOPAD)
		holograms += hologram

	if(!length(holograms))
		return
	RegisterSignal(speaker, COMSIG_PARENT_QDELETING, PROC_REF(speaker_deleted))
	addtimer(CALLBACK(src, PROC_REF(finish)), duration)

/** Отбирает исправные свободные голопады своей станции, не занятые вызовом или записью. */
/datum/ai_holo_broadcast/proc/eligible(obj/machinery/holopad/pad)
	return free_pad(pad) && ai_supported_location(pad) && ai_same_debug_environment(pad, speaker)

/** Проверяет питание, защищённость и занятость голопада без привязки к станции. */
/datum/ai_holo_broadcast/proc/free_pad(obj/machinery/holopad/pad)
	if(QDELETED(pad) || !pad.on_network || pad.secure || !pad.is_operational())
		return FALSE
	if(pad.replay_mode || pad.record_mode || pad.outgoing_call)
		return FALSE
	return !LAZYLEN(pad.masters) && !LAZYLEN(pad.holo_calls)

/** Немедленно снимает все проекции, если ИИ удалили во время оповещения. */
/datum/ai_holo_broadcast/proc/speaker_deleted(datum/source)
	SIGNAL_HANDLER
	finish()

/** Завершает оповещение и освобождает проекции. */
/datum/ai_holo_broadcast/proc/finish()
	if(QDELING(src))
		return
	qdel(src)

/datum/ai_holo_broadcast/Destroy()
	if(!QDELETED(speaker))
		UnregisterSignal(speaker, COMSIG_PARENT_QDELETING)
	for(var/obj/effect/overlay/holo_pad_hologram/hologram as anything in holograms)
		qdel(hologram)
	holograms.Cut()
	speaker = null
	return ..()

#undef AI_HOLO_BROADCAST_DURATION
#undef AI_HOLO_BROADCAST_RANGE
