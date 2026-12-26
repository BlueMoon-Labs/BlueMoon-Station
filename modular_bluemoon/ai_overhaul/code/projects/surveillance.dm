/** Находит заданную по имени цель только при её доступности для камер ИИ. */
/datum/ai_project/camera_tracker
	name = "Отслеживание цели камерами"
	description = "Рекуррентные нейронные сети LSTM позволяют автоматически замечать, когда выбранный человек появляется в поле зрения камер."
	research_cost = 2500
	ram_required = 3
	research_requirements = list(/datum/ai_project/examine_humans)
	category = AI_PROJECT_SURVEILLANCE

/datum/ai_project/camera_tracker/run_project(force_run = FALSE)
	. = ..(force_run)
	if(!.)
		return .
	ai.can_track_camera_target = TRUE
	add_verb(ai, /mob/living/silicon/ai/proc/choose_camera_target)
	to_chat(ai, span_notice("Программа отслеживания цели камерами запущена. Команда «Цель наблюдения камер» доступна в разделе AI Commands."))

/datum/ai_project/camera_tracker/stop()
	ai.can_track_camera_target = FALSE
	ai.clear_camera_memory_track()
	remove_verb(ai, /mob/living/silicon/ai/proc/choose_camera_target)
	return ..()

/mob/living/silicon/ai
	/// Разрешает автоматическое наблюдение при работающем проекте памяти камер.
	var/can_track_camera_target = FALSE
	/// Полное имя цели, заданное самим ИИ.
	var/camera_memory_target
	/// Секунды с предыдущего поиска цели в поле зрения камер.
	var/camera_memory_elapsed_seconds = 0
	/// Цель, которую выбрала программа памяти камер, без захвата ручного отслеживания.
	var/datum/weakref/camera_memory_tracked_ref

// Statbrowser вызывает команду по ASCII-имени, русская подпись остаётся в AI Commands.
/mob/living/silicon/ai/verb/ai_camera_target()
	set name = "AI Camera Target"
	set hidden = TRUE
	choose_camera_target()

/mob/living/silicon/ai/proc/choose_camera_target()
	set name = "Цель наблюдения камер"
	set desc = "Отслеживать появление человека в поле зрения камер."
	set category = "AI Commands"
	if(usr != src || !client || incapacitated() || control_disabled)
		return
	if(!can_track_camera_target)
		to_chat(src, span_warning("Сначала запустите программу отслеживания цели камерами."))
		return
	var/client/operator = client
	var/target_name = tgui_input_text(src, "Полное имя; оставьте пустым, чтобы снять отслеживание:", "Память камер", camera_memory_target, MAX_NAME_LEN)
	if(QDELETED(src) || !client || client != operator || incapacitated() || control_disabled || !can_track_camera_target || !istext(target_name) || length_char(target_name) > MAX_NAME_LEN)
		return
	set_camera_memory_target(target_name)

/** Меняет цель программы, снимает прежнее отслеживание и сразу ищет цель на камерах. */
/mob/living/silicon/ai/proc/set_camera_memory_target(target_name)
	clear_camera_memory_track()
	camera_memory_target = trim(target_name)
	camera_memory_elapsed_seconds = 0
	if(!length(camera_memory_target))
		to_chat(src, span_notice("Наблюдение за целью снято."))
		return
	if(cameraFollow)
		cameraFollow = null
		tracking = FALSE
	if(!try_camera_memory_track())
		to_chat(src, span_notice("Ожидаю появления «[html_encode(camera_memory_target)]» в поле зрения камер."))

/** Снимает только отслеживание, начатое программой памяти камер. */
/mob/living/silicon/ai/proc/clear_camera_memory_track()
	var/mob/living/previous_target = camera_memory_tracked_ref?.resolve()
	if(previous_target && cameraFollow == previous_target)
		cameraFollow = null
		tracking = FALSE
	camera_memory_tracked_ref = null

/** Раз в три секунды ищет видимую камерам цель, не раскрывая недоступных персонажей. */
/mob/living/silicon/ai/proc/process_camera_memory(seconds_per_tick)
	if(!can_track_camera_target || !length(camera_memory_target) || control_disabled)
		return
	camera_memory_elapsed_seconds += seconds_per_tick
	if(camera_memory_elapsed_seconds < 3)
		return
	camera_memory_elapsed_seconds = 0
	if(cameraFollow)
		var/mob/living/tracked = cameraFollow
		if(!QDELETED(tracked) && tracked.can_track(src))
			return
		// Старое отслеживание больше не должно удерживать цель вне камер.
		cameraFollow = null
		tracking = FALSE
	try_camera_memory_track()

/** Ищет цель по имени и запускает отслеживание только при её видимости камерами. */
/mob/living/silicon/ai/proc/try_camera_memory_track()
	if(!can_track_camera_target || !length(camera_memory_target) || control_disabled || cameraFollow)
		return FALSE
	for(var/mob/living/target as anything in GLOB.alive_mob_list)
		if(!camera_memory_name_matches(target) || !target.can_track(src))
			continue
		to_chat(src, span_notice("Цель «[target.get_visible_name()]» обнаружена камерами. Начинаю отслеживание."))
		ai_actual_track(target)
		if(cameraFollow == target)
			camera_memory_tracked_ref = WEAKREF(target)
			return TRUE
	return FALSE

/** Сопоставляет введённое полное имя с именем или реальным именем цели без учёта регистра. */
/mob/living/silicon/ai/proc/camera_memory_name_matches(mob/living/target)
	var/needle = lowertext(camera_memory_target)
	if(lowertext(target.name) == needle || lowertext(target.get_visible_name()) == needle)
		return TRUE
	var/mob/living/carbon/human/human = target
	return istype(human) && lowertext(human.real_name) == needle
