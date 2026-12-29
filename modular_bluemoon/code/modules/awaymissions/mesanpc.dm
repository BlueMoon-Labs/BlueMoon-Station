// =============================================================================
// NEGOTIATIONS RADIO
// Radio system for dialogue interactions with players
// =============================================================================

/obj/machinery/negotiations_radio
	name = "negotiations radio"
	desc = "An old radio."
	icon = 'modular_bluemoon/icons/obj/urbanism/urbanism.dmi'
	icon_state = "radiohecu"
	resistance_flags = INDESTRUCTIBLE
	anchored = TRUE
	density = TRUE
	var/list/negotiation_sounds = list(
		'modular_bluemoon/sound/creatures/mesa/hecuchatter/chatter1.ogg',
		'modular_bluemoon/sound/creatures/mesa/hecuchatter/chatter2.ogg',
		'modular_bluemoon/sound/creatures/mesa/hecuchatter/chatter3.ogg',
		'modular_bluemoon/sound/creatures/mesa/hecuchatter/chatter4.ogg',
		'modular_bluemoon/sound/creatures/mesa/hecuchatter/chatter6.ogg',
		'modular_bluemoon/sound/creatures/mesa/hecuchatter/chatter7.ogg',
		'modular_bluemoon/sound/creatures/mesa/hecuchatter/chatter8.ogg',
		'modular_bluemoon/sound/creatures/mesa/hecuchatter/chatter9.ogg'
	)
	var/next_play_time = 0
	var/detection_range = 7
	var/next_detection_time = 0
	var/detection_cooldown = 30 SECONDS
	var/dialogue_active = FALSE
	var/dialogue_step = 0
	var/datum/weakref/current_interactor
	var/dialogue_last_interaction = 0
	var/dialogue_idle_timeout = 60 SECONDS
	var/blastdoor_id = null
	var/next_interaction_time = 0
	var/dialogue_completed = FALSE
	var/can_skip_dialogue = TRUE
	var/list/dialogue_lines = list(
		"НАКОНЕЦ-ТО! Я устал ждать помощи.",
		"Если не будете брыкаться, помогу. Проблема следующая:",
		"Я не могу добраться до комнаты управления из-за туррелей и ставней...",
		"..Но хорошая новость",
		"Доступ к шлюзам перед вами у меня есть. Но вот к проходу дальше, увы, туррели расстреляют",
		"Но если вы попадете в основную комнату управления и отключите туррели - я открою ставни и отключу их",
		"...И делайте это скорее, у меня тут... Скажем так, образовалась пробелма ввиде моего коллеги"
	)
	var/list/alert_phrases = list(
		"ЭЙ!? ЕСТЬ ТУТ КТО?",
		"Я ВАС ЧЕРЕЗ КАМЕРУ ВИЖУ, ОТВЕТЬТЕ!",
		"КТО-ТО ЕСТЬ? ЭТО ВЫ?",
		"ОТВЕЧАЙТЕ! Я ЗНАЮ ЧТО ВЫ ТАМ!",
		"НЕ ПРЯЧЬТЕСЬ, Я ВАС ВИЖУ!"
	)

/obj/machinery/negotiations_radio/Initialize()
	. = ..()
	next_detection_time = world.time + detection_cooldown
	next_interaction_time = 0
	START_PROCESSING(SSobj, src)

/obj/machinery/negotiations_radio/process()
	if(dialogue_active && dialogue_should_end())
		end_dialogue()

	if(dialogue_active || dialogue_completed)
		return

	if(world.time >= next_detection_time)
		detect_players()

	if(world.time >= next_play_time && !dialogue_active)
		icon_state = "radiohecu_talking"
		var/sound_to_play = pick(negotiation_sounds)
		playsound(src, sound_to_play, 70, FALSE, 7, 3)
		addtimer(CALLBACK(src, PROC_REF(reset_icon)), 2 SECONDS)
		next_play_time = world.time + rand(10 SECONDS, 25 SECONDS)

/obj/machinery/negotiations_radio/proc/get_current_interactor()
	if(!current_interactor)
		return null
	return current_interactor.resolve()

/obj/machinery/negotiations_radio/proc/is_current_interactor(mob/user)
	return user && get_current_interactor() == user

/obj/machinery/negotiations_radio/proc/dialogue_should_end()
	var/mob/interactor = get_current_interactor()
	if(!interactor || QDELETED(interactor) || !interactor.client || interactor.stat == DEAD)
		return TRUE
	return world.time >= dialogue_last_interaction + dialogue_idle_timeout

/obj/machinery/negotiations_radio/proc/detect_players()
	if(!src)
		return

	if(world.time < next_detection_time)
		return

	var/turf/T = get_turf(src)
	if(!T)
		return

	for(var/mob/living/M in range(detection_range, T))
		if(!M)
			continue
		if(iscarbon(M) || ishuman(M))
			play_alert_phrase()
			next_detection_time = world.time + detection_cooldown
			return

/obj/machinery/negotiations_radio/proc/play_alert_phrase()
	if(!src)
		return

	icon_state = "radiohecu_talking"
	var/phrase = pick(alert_phrases)
	say(phrase, language = /datum/language/modular_sand/solcommon)
	playsound(src, 'sound/machines/chime.ogg', 70, FALSE, 7, 3)
	addtimer(CALLBACK(src, PROC_REF(reset_icon)), 3 SECONDS)

/obj/machinery/negotiations_radio/proc/reset_icon()
	icon_state = initial(icon_state)

/obj/machinery/negotiations_radio/attack_hand(mob/user)
	if(!user || !src)
		return

	if(dialogue_active && dialogue_should_end())
		end_dialogue()

	if(dialogue_completed)
		to_chat(user, span_warning("Радио больше не отвечает."))
		return

	if(world.time < next_interaction_time)
		to_chat(user, span_warning("Подождите немного перед следующим взаимодействием."))
		return

	if(dialogue_active)
		if(is_current_interactor(user))
			dialogue_last_interaction = world.time
			if(dialogue_step == dialogue_lines.len)
				confirm_action(user)
			else
				advance_dialogue(user)
		else
			to_chat(user, span_warning("Радио уже занято другим разговором!"))
		return

	start_dialogue(user)

/obj/machinery/negotiations_radio/AltClick(mob/user)
	if(!user || !src || !can_skip_dialogue || dialogue_completed)
		return

	if(dialogue_active && !is_current_interactor(user))
		to_chat(user, span_warning("Радио уже занято другим разговором!"))
		return

	// Jump straight to the end of the transmission and run its result.
	dialogue_active = TRUE
	dialogue_step = dialogue_lines.len
	current_interactor = WEAKREF(user)
	dialogue_last_interaction = world.time
	to_chat(user, span_notice("Вы прокручиваете передачу..."))
	confirm_action(user)

/obj/machinery/negotiations_radio/proc/start_dialogue(mob/user)
	if(!user || !src)
		return

	dialogue_active = TRUE
	dialogue_step = 0
	current_interactor = WEAKREF(user)
	dialogue_last_interaction = world.time
	next_interaction_time = world.time + 1 SECONDS
	to_chat(user, span_notice("Вы нажимаете на кнопку радио..."))
	advance_dialogue(user)

/obj/machinery/negotiations_radio/proc/advance_dialogue(mob/user)
	if(!user || !src)
		return

	if(dialogue_step < dialogue_lines.len)
		dialogue_step++
		next_interaction_time = world.time + 2 SECONDS
		var/line = dialogue_lines[dialogue_step]
		icon_state = "radiohecu_talking"
		say(line, language = /datum/language/modular_sand/solcommon)
		playsound(src, 'sound/machines/chime.ogg', 70, FALSE, 7, 3)
		addtimer(CALLBACK(src, PROC_REF(reset_icon)), 3 SECONDS)

		if(dialogue_step == dialogue_lines.len)
			addtimer(CALLBACK(src, PROC_REF(show_interaction_prompt), user), 4 SECONDS)
	else
		end_dialogue()

/obj/machinery/negotiations_radio/proc/show_interaction_prompt(mob/user)
	if(!user || !src || !is_current_interactor(user) || !user.client || user.stat == DEAD)
		return

	user.visible_message(span_notice("[user] готов нажать на радио."), span_notice("Вы готовы нажать на радио."))
	to_chat(user, span_boldnotice("Нажмите на радио чтобы подтвердить действие."))

/obj/machinery/negotiations_radio/proc/end_dialogue()
	if(!src)
		return

	dialogue_active = FALSE
	dialogue_step = 0
	current_interactor = null
	dialogue_last_interaction = 0

/obj/machinery/negotiations_radio/proc/confirm_action(mob/user)
	if(!user || !src)
		return

	if(!dialogue_active || !is_current_interactor(user))
		return

	dialogue_completed = TRUE
	end_dialogue()

// Возвращает list(doors_found, doors_opened): открытие shut-значение
// (airlock.open() даёт FALSE на болтах/без питания) не должно считаться
// успехом - иначе диалог завершался навсегда, а проход так и не открывался.
/obj/machinery/negotiations_radio/proc/open_blastdoors()
	if(!src || !blastdoor_id)
		return list(0, 0)

	var/doors_found = 0
	var/doors_opened = 0

	for(var/obj/machinery/door/poddoor/D in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/door/poddoor))
		if(D && D.id == blastdoor_id)
			doors_found++
			if(D.open())
				doors_opened++

	for(var/obj/machinery/door/window/brigdoor/W in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/door/window/brigdoor))
		if(W && W.id == blastdoor_id)
			doors_found++
			if(W.open())
				doors_opened++

	for(var/obj/machinery/door/airlock/A in GLOB.airlocks)
		if(A && A.id_tag == blastdoor_id)
			doors_found++
			if(A.open())
				doors_opened++

	if(doors_found)
		visible_message(span_notice("Шлюзы с ID [blastdoor_id] открылись ([doors_opened]/[doors_found])!"))
	else
		visible_message(span_warning("Не удалось найти шлюзы с ID [blastdoor_id]!"))
	return list(doors_found, doors_opened)

// FALSE только когда двери с заданным ID существуют, но ни одна не открылась
// (болты локдауна, нет питания). Тогда confirm_action не завершает диалог и
// игрок может повторить подтверждение после снятия блокировки. Отсутствие
// дверей с ID - мисконфиг, диалог завершаем как раньше.
/obj/machinery/negotiations_radio/proc/doors_ready_or_warn(mob/user)
	var/list/result = open_blastdoors()
	if(!blastdoor_id || !result[1] || result[2])
		return TRUE
	to_chat(user, span_warning("Шлюзы с ID [blastdoor_id] не открылись - они заблокированы. Попробуйте ещё раз позже."))
	return FALSE

/obj/machinery/negotiations_radio/Destroy()
	STOP_PROCESSING(SSobj, src)
	current_interactor = null
	dialogue_last_interaction = 0
	return ..()

// =============================================================================
// DOOR CONTROL RADIO
// Radio subtype for controlling blast doors
// =============================================================================

/obj/machinery/negotiations_radio/door_control
	name = "door control radio"
	desc = "A radio for controlling blast doors."
	blastdoor_id = "main_entrance"

/obj/machinery/negotiations_radio/door_control/Initialize(mapload)
	. = ..()
	// Override dialogue for door control
	dialogue_lines = list(
		"НАКОНЕЦ-ТО! Я устал ждать помощи.",
		"Если не будете брыкаться, помогу. Проблема следующая:",
		"Я не могу добраться до комнаты управления из-за туррелей и ставней...",
		"..Но хорошая новость",
		"Доступ к шлюзам перед вами у меня есть. Но вот к проходу дальше, увы, туррели расстреляют",
		"Но если вы попадете в основную комнату управления и отключите туррели - я открою ставни и отключу их",
		"...И делайте это скорее, у меня тут... Скажем так, образовалась пробелма ввиде моего коллеги"
	)

/obj/machinery/negotiations_radio/door_control/confirm_action(mob/user)
	if(!user || !src)
		return

	if(!dialogue_active || !is_current_interactor(user))
		return

	next_interaction_time = world.time + 2 SECONDS
	say("Шлюзы открыл! Деактивируете туррели - возвращаетесь к открывшемуся проходу и продолжаете путь", language = /datum/language/modular_sand/solcommon)
	icon_state = "radiohecu_talking"
	playsound(src, 'sound/machines/chime.ogg', 70, FALSE, 7, 3)
	addtimer(CALLBACK(src, PROC_REF(reset_icon)), 3 SECONDS)

	if(!doors_ready_or_warn(user))
		return
	dialogue_completed = TRUE
	end_dialogue()

// =============================================================================
// BOMBARDMENT CAMERA SYSTEM
// Invisible indestructible cameras for bombardment zone
// =============================================================================

/obj/machinery/camera/bombardment
	name = "bombardment camera"
	desc = "A military camera for bombardment targeting."
	anchored = TRUE
	density = FALSE
	icon_state = "camera"
	use_power = FALSE
	idle_power_usage = 0
	active_power_usage = 0
	network = list("bombardment")
	c_tag = "bombardment"
	alpha = 0 // Invisible
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF | FREEZE_PROOF

/obj/machinery/camera/bombardment/Initialize(mapload)
	. = ..()
	// Ensure network is set correctly
	network = list("bombardment")

// =============================================================================
// BOMBARDMENT CONTROL CONSOLE
// =============================================================================

/obj/machinery/negotiations_radio/bombardment
	name = "tactical radio"
	desc = "A military radio for calling in air support."
	icon_state = "radiohecu"
	var/console_enabled = FALSE
	var/obj/machinery/computer/camera_advanced/bombardment/linked_console = null
	var/list/bombardment_alert_phrases = list(
		"Чарли, приказ НЕМЕДЛЕННО выйти на связь",
		"Приём, Есть кто на связи?",
		"ЭЙ. Или ВЫ отвечаете или джет УЛЕТАЕТ обратно на базу"
	)
	var/list/bombardment_dialogue_lines = list(
		"Приём. Говорит Пеликан-1. Меня слышно?",
		"Скоро мы покидаем воздушное пространство черной мезы на дозаправку.",
		"...Советую сворачивать удочки тоже, ситуация вышла из под контроля",
		"...Если вам всё ещё нужна помощь",
		"Я могу подсобить вам 500 килограмовым подарком для инопланетных ублюдков",
		"...Отметьте по очереди цели для последующей бомбардировки",
		"Имейте ввиду - топливо у меня НЕ бесконечное.",
		"...Да спасёт нас демократия"
	)
	var/bombardment_active = FALSE

/obj/machinery/negotiations_radio/bombardment/Initialize()
	. = ..()
	dialogue_lines = bombardment_dialogue_lines
	alert_phrases = bombardment_alert_phrases

	// Auto-link to nearby console if not already linked
	if(!linked_console)
		for(var/obj/machinery/computer/camera_advanced/bombardment/console in range(10, src))
			if(!console.linked_radio)
				linked_console = console
				console.linked_radio = src
				break

/obj/machinery/negotiations_radio/bombardment/proc/enable_console()
	if(!src)
		return

	console_enabled = TRUE
	if(linked_console)
		linked_console.enabled = TRUE
		linked_console.linked_radio = src
		linked_console.icon_screen = linked_console.base_icon_screen // Restore powered icon
		linked_console.update_appearance() // Update visual appearance
		linked_console.set_light(1) // Enable light
		visible_message(span_notice("Консоль бомбардировки активирована!"))

/obj/machinery/negotiations_radio/bombardment/proc/trigger_bombardment(turf/target_turf)
	if(!src || !target_turf)
		return

	bombardment_active = TRUE
	if(linked_console)
		linked_console.balloon_alert_to_viewers("Начало бомбардировки", null)

	say("Вижу цель. ОТОЙДИТЕ ОТ ЗОНЫ БОМБАРДИРОВКИ!!!", language = /datum/language/modular_sand/solcommon)
	icon_state = "radiohecu_talking"
	playsound(src, 'sound/machines/chime.ogg', 70, FALSE, 7, 3)
	addtimer(CALLBACK(src, PROC_REF(reset_icon)), 3 SECONDS)

	addtimer(CALLBACK(src, PROC_REF(drop_bombs), target_turf), 6 SECONDS)
	if(istype(get_area(target_turf), /area/awaymission/ihategordon))
		var/datum/ai_director/zombie_mission/director = GLOB.zombie_director
		if(director)
			addtimer(CALLBACK(director, TYPE_PROC_REF(/datum/ai_director/zombie_mission, trigger_horde)), 1 SECONDS)
		else
			log_world("[src] Cannot trigger infected horde for bombardment: zombie director is not initialized.")

/obj/machinery/negotiations_radio/bombardment/proc/drop_bombs(turf/target_turf)
	if(!src || !target_turf)
		return

	drop_single_bomb(target_turf)

/obj/machinery/negotiations_radio/bombardment/proc/drop_single_bomb(turf/drop_turf)
	if(!src || !drop_turf)
		return

	playsound(drop_turf, 'sound/weapons/mortar_long_whistle.ogg', 80, TRUE)

	var/obj/structure/closet/supplypod/centcompod/pod = new(null, STYLE_MISSILE)
	pod.name = "tactical bombardment pod"
	pod.desc = "A high-explosive tactical bombardment pod."
	pod.explosionSize = list(0, 3, 3, 5)
	pod.effectMissile = TRUE
	pod.damage = 100
	pod.effectGib = TRUE
	new /obj/effect/pod_landingzone(drop_turf, pod)

	bombardment_active = FALSE

/obj/machinery/negotiations_radio/bombardment/proc/announce_out_of_fuel()
	if(!src)
		return

	say("Говорит пеликан-1. Топливо на критично низком уровне. Улетаю на базу", language = /datum/language/modular_sand/solcommon)
	icon_state = "radiohecu_talking"
	playsound(src, 'sound/machines/chime.ogg', 70, FALSE, 7, 3)
	addtimer(CALLBACK(src, PROC_REF(reset_icon)), 3 SECONDS)

	if(linked_console)
		linked_console.enabled = FALSE
		visible_message(span_warning("Консоль бомбардировки отключена!"))

/obj/machinery/negotiations_radio/bombardment/proc/announce_ready()
	if(!src)
		return

	say("Пеликан-1 на связи. Готов к следующему залпу, когда будете готовы", language = /datum/language/modular_sand/solcommon)
	icon_state = "radiohecu_talking"
	playsound(src, 'sound/machines/chime.ogg', 70, FALSE, 7, 3)
	addtimer(CALLBACK(src, PROC_REF(reset_icon)), 3 SECONDS)

/obj/machinery/negotiations_radio/bombardment/confirm_action(mob/user)
	if(!user || !src)
		return

	if(!dialogue_active || !is_current_interactor(user))
		return

	next_interaction_time = world.time + 2 SECONDS
	say("Координаты приняты. Консоль бомбардировки активирована.", language = /datum/language/modular_sand/solcommon)
	icon_state = "radiohecu_talking"
	playsound(src, 'sound/machines/chime.ogg', 70, FALSE, 7, 3)
	addtimer(CALLBACK(src, PROC_REF(reset_icon)), 3 SECONDS)

	enable_console()
	dialogue_completed = TRUE
	end_dialogue()

/obj/machinery/negotiations_radio/bombardment/Destroy()
	if(linked_console)
		linked_console.linked_radio = null
		linked_console = null
	return ..()

// =============================================================================
// BOMBARDMENT CAMERA CONSOLE
// Camera console restricted to bombardment zone with target marking
// =============================================================================

/obj/machinery/computer/camera_advanced/bombardment
	name = "bombardment control console"
	desc = "A military console for designating airstrike targets."
	icon_screen = "tactical"
	icon_keyboard = "tech_key"
	light_color = LIGHT_COLOR_RED
	var/enabled = FALSE
	var/area/restricted_area = /area/awaymission/ihategordon/outsideofmesa/bombardment
	var/next_mark_time = 0
	var/mark_cooldown = 10 SECONDS
	var/datum/action/innate/bombardment_mark/mark_action = /datum/action/innate/bombardment_mark
	var/charges_remaining = 10
	var/obj/machinery/negotiations_radio/bombardment/linked_radio = null
	jump_action = null // Disable jump to camera
	networks = list("bombardment") // Use bombardment camera network
	var/base_icon_screen = "tactical" // Store base icon state

/obj/machinery/computer/camera_advanced/bombardment/Initialize()
	. = ..()
	base_icon_screen = icon_screen // Store initial icon state
	if(mark_action)
		actions += new mark_action(src)

	// Auto-link to nearby radio if not already linked
	if(!linked_radio)
		for(var/obj/machinery/negotiations_radio/bombardment/radio in range(10, src))
			if(!radio.linked_console)
				linked_radio = radio
				radio.linked_console = src
				break

	// Set initial visual state to disabled
	if(!enabled)
		icon_screen = "tactical_off"
		set_light(0) // Disable light when not enabled

	// Add z-level restriction to keep eye in bombardment zone
	var/turf/myturf = get_turf(src)
	if(myturf)
		z_lock = list(myturf.z)

/obj/machinery/computer/camera_advanced/bombardment/Destroy()
	if(linked_radio)
		linked_radio.linked_console = null
		linked_radio = null
	return ..()

/obj/machinery/computer/camera_advanced/bombardment/GrantActions(mob/living/user)
	..(user)

/obj/machinery/computer/camera_advanced/bombardment/can_use(mob/user)
	if(!enabled)
		to_chat(user, span_warning("Консоль не активирована. Свяжитесь с тактическим радио."))
		return FALSE
	return ..()

/obj/machinery/computer/camera_advanced/bombardment/CreateEye()
	var/mob/camera/aiEye/remote/bombardment/bombardment_eye = new(get_turf(src))
	eyeobj = bombardment_eye
	bombardment_eye.origin = src
	bombardment_eye.console_origin = src
	bombardment_eye.visible_icon = TRUE
	bombardment_eye.icon = 'icons/mob/cameramob.dmi'
	bombardment_eye.icon_state = "generic_camera"

/obj/machinery/computer/camera_advanced/bombardment/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	if(!enabled)
		to_chat(user, span_warning("Консоль не активирована. Свяжитесь с тактическим радио."))
		return
	..()

/mob/camera/aiEye/remote/bombardment
	name = "Bombardment Camera Eye"
	visible_icon = TRUE
	icon = 'icons/mob/cameramob.dmi'
	icon_state = "generic_camera"
	var/obj/machinery/computer/camera_advanced/bombardment/console_origin

/mob/camera/aiEye/remote/bombardment/setLoc(turf/destination)
	if(!console_origin || !console_origin.enabled)
		return
	var/area/new_area = get_area(destination)
	if(new_area && istype(new_area, console_origin.restricted_area))
		return ..()
	return

/datum/action/innate/bombardment_mark
	name = "Mark Target"
	icon_icon = 'icons/mob/actions/actions_mecha.dmi'
	button_icon_state = "mech_zoom_off"
	var/obj/machinery/computer/camera_advanced/bombardment/target_console

/datum/action/innate/bombardment_mark/Activate()
	if(!owner || !isliving(owner))
		return
	var/mob/living/L = owner
	var/mob/camera/aiEye/remote/remote_eye = L.remote_control
	if(!istype(remote_eye, /mob/camera/aiEye/remote/bombardment))
		return
	var/mob/camera/aiEye/remote/bombardment/bombardment_eye = remote_eye
	target_console = bombardment_eye.console_origin

	if(!target_console)
		return

	if(target_console.charges_remaining <= 0)
		to_chat(owner, span_warning("Заряды израсходованы!"))
		return

	if(world.time < target_console.next_mark_time)
		var/remaining = (target_console.next_mark_time - world.time) / 10
		to_chat(owner, span_warning("Перезарядка: [remaining] секунд."))
		return

	var/turf/target_turf = get_turf(bombardment_eye)
	if(!target_turf)
		return

	var/area/target_area = get_area(target_turf)
	if(!istype(target_area, target_console.restricted_area))
		to_chat(owner, span_warning("Цель должна быть в зоне бомбардировки!"))
		return

	target_console.next_mark_time = world.time + target_console.mark_cooldown
	target_console.charges_remaining--

	to_chat(owner, span_notice("Transit location designated. Осталось зарядов: [target_console.charges_remaining]"))
	playsound(target_console, 'sound/machines/ping.ogg', 50, TRUE)

	new /obj/effect/temp_visual/target_marker(target_turf)

	if(target_console.linked_radio && !target_console.linked_radio.bombardment_active)
		target_console.linked_radio.trigger_bombardment(target_turf)
		// Schedule radio announcement when cooldown ends - только если
		// заряды ещё есть: на последнем выстреле «система готова»
		// противоречила бы announce_out_of_fuel.
		if(target_console.charges_remaining > 0)
			addtimer(CALLBACK(target_console.linked_radio, TYPE_PROC_REF(/obj/machinery/negotiations_radio/bombardment, announce_ready)), target_console.mark_cooldown)

	if(target_console.charges_remaining <= 0 && target_console.linked_radio)
		addtimer(CALLBACK(target_console.linked_radio, TYPE_PROC_REF(/obj/machinery/negotiations_radio/bombardment, announce_out_of_fuel)), 15 SECONDS)

// =============================================================================
// TARGET MARKER EFFECT
// Visual marker for bombardment targets
// =============================================================================

/obj/effect/temp_visual/target_marker
	name = "target marker"
	icon = 'icons/effects/effects.dmi'
	icon_state = "explosion"
	duration = 10 SECONDS
	color = COLOR_RED

// =============================================================================
// TRUCK RADIO
// Radio for truck event with distress calls and dialogue
// =============================================================================

/obj/machinery/negotiations_radio/truck
	name = "truck radio"
	desc = "A military radio for emergency communications."
	icon_state = "radiohecu"
	var/list/truck_alert_phrases = list(
		"Приём? У меня тут огромные проблемы.. Помогите!",
		"Эй!? Чарли тут? Срочно ответьте!",
		"Они уже ломятся! Ответьте скорее!"
	)
	var/list/truck_dialogue_lines = list(
		"ПАРНИ! Кто бы там ни был!",
		"Мне нужно СРОЧНО активировать генератор. Без него я не смогу заправить тачку",
		"Просто продержитесь и дайте мне немного времени! Я вас заберу!"
	)

/obj/machinery/negotiations_radio/truck/Initialize()
	. = ..()
	dialogue_lines = truck_dialogue_lines
	alert_phrases = truck_alert_phrases

// =============================================================================
// HECU SQUAD RADIO
// Radio for HECU squad with tactical briefing and door control
// =============================================================================

/obj/machinery/negotiations_radio/hecusquad
	name = "HECU squad radio"
	desc = "A military radio for HECU squad communications."
	icon_state = "radiohecu"
	var/list/hecusquad_alert_phrases = list(
		"Отряд браво! Вы на связи?",
		"Разбившиеся на оспри, откликнитесь!",
		"Выжившие после крушения, ответьте!"
	)
	var/list/hecusquad_dialogue_lines = list(
		"Прекрасно. нам поступила информация о возможных выживших внутри комплекса!",
		"Прошу. ПОЛНОСТЬЮ дослушайте меня. Важной информации будет много. В частности у меня есть планировка горячей точки ниже",
		"Я НЕ КОМАНДИР. Нашего убили.",
		"Так что распоряжайтесь с гражданскими по ситуации. Помните о вторженцах",
		"Насчёт вашей эвакуации. Все выходы перекрыты. Вертушку на эвакуацию отправить НЕ ВЫЙДЕТ",
		"Действуйте по ситуации. Обратитесь к лидеру и сделайте объявление в консоль коммуникации",
		"ТОЛЬКО У ВАС есть возможность объявить высшему командованию и всему комплексу о вашем решении",
		"... Насчёт плана. Настоятельно рекомендую распределить бойцов по следующим флангам",
		"Слева идут офисы охраны с красными шлюзами. Остерегайтесь узких пространств",
		"По середине идёт прямая дорога. Если решите пойти в лоб на захватчиков.",
		"Справа тоже идут здания, предназначенные для исследований. Остерегайтесь взрывоопасных конструкций",
		"Все фланги пересекаются ПО СЕРЕДИНЕ. Там образовывается некий перекрёсток. Советуется добраться туда и обустроить оборону",
		"Не забывайте про планы отступления и срезы. не чурайтесь разбирать некоторые окна и использовать туннели",
		"Удачи вам, парни. Надеюсь, мы сможем вас достать"
	)

/obj/machinery/negotiations_radio/hecusquad/Initialize()
	. = ..()
	dialogue_lines = hecusquad_dialogue_lines
	alert_phrases = hecusquad_alert_phrases

/obj/machinery/negotiations_radio/hecusquad/confirm_action(mob/user)
	if(!user || !src)
		return

	if(!dialogue_active || !is_current_interactor(user))
		return

	next_interaction_time = world.time + 2 SECONDS
	say("Всем удачи. Мы на связи.", language = /datum/language/modular_sand/solcommon)
	icon_state = "radiohecu_talking"
	playsound(src, 'sound/machines/chime.ogg', 70, FALSE, 7, 3)
	addtimer(CALLBACK(src, PROC_REF(reset_icon)), 3 SECONDS)

	if(!doors_ready_or_warn(user))
		return
	dialogue_completed = TRUE
	end_dialogue()

// =============================================================================
// SCIENCE SQUAD RADIO
// Radio for science squad (placeholder for future dialogue)
// =============================================================================

/obj/machinery/negotiations_radio/scisquad
	name = "science squad radio"
	desc = "A radio for science squad communications."
	icon_state = "radiohecu"
	var/list/scisquad_alert_phrases = list(
		"Приём? Меня слышит кто нибудь?...",
		"Пааарни! Я не могу больше сидеть в этой будке!"
	)
	var/list/scisquad_dialogue_lines = list(
		"Вот вы где! Я Коллин Грэй",
		"Это же... Без разницы. Мы ещё встретимся",
		"...Вы же ведь в оружейной всё ещё сидите, да? Собирайте пушки и выдвигайтесь на поверхность.",
		"По моим свидетельствам крупные конвои военных частично успели эвакуироваться. Но недавно над моей головой яростно пролетел горящий оспри",
		"..Понимаете, о чём я? Что бы там не случилось - вас встретят или орды пришельцев или израненные в усмерть военные",
		"...А может и нет. Кто его знает? Тем не менее. Я ОБЯЗАН рассказать вам планировку комплекса через который вы пройдёте",
		"Слева идут офисы охраны с красными шлюзами. Остерегайтесь узких пространств",
		"По середине идёт прямая дорога. Если решите пойти в лоб на захватчиков.",
		"Справа тоже идут здания, предназначенные для исследований. Остерегайтесь взрывоопасных конструкций",
		"Все фланги пересекаются ПО СЕРЕДИНЕ. Там образовывается некий перекрёсток. Советуется добраться туда и обустроить оборону",
		"Не забывайте про планы отступления и срезы. не чурайтесь разбирать некоторые окна и использовать туннели",
		"Если у вас выйдет пробится ко мне или договорится с теми кто там есть - буду ждать вас у моста. А вот какой мост... Поймёте сами"
	)

/obj/machinery/negotiations_radio/scisquad/Initialize()
	. = ..()
	dialogue_lines = scisquad_dialogue_lines
	alert_phrases = scisquad_alert_phrases

/obj/machinery/negotiations_radio/scisquad/confirm_action(mob/user)
	if(!user || !src)
		return

	if(!dialogue_active || !is_current_interactor(user))
		return

	next_interaction_time = world.time + 2 SECONDS
	say("Собирайтесь и выдвигайтесь. Жду вас у моста.", language = /datum/language/modular_sand/solcommon)
	icon_state = "radiohecu_talking"
	playsound(src, 'sound/machines/chime.ogg', 70, FALSE, 7, 3)
	addtimer(CALLBACK(src, PROC_REF(reset_icon)), 3 SECONDS)

	if(!doors_ready_or_warn(user))
		return
	dialogue_completed = TRUE
	end_dialogue()

// =============================================================================
// FUEL RADIO
// Radio for the survivor who can open the route to the warehouses
// =============================================================================

/obj/machinery/negotiations_radio/fuel
	name = "fuel radio"
	desc = "A radio for communications with a survivor in the fuel booth."
	icon_state = "radiohecu"
	can_skip_dialogue = FALSE
	var/list/fuel_alert_phrases = list(
		"Подойдите сюда!",
		"ЭЭЙ! Это Грэй!!!",
		"Я тут!!! Подойдите!!!"
	)
	var/list/fuel_dialogue_lines = list(
		"Как рад, что вижу вас. За меня не беспокойтесь. Я через люк сбегу в безопасные техтоннели. А там уже уеду с парнями",
		"...Я не могу открыть ставни моста. Удивлю вас, но генераторы чёрной мезы можно заправлять батареями ХЭВ костюма.",
		"Где-то.. Ах да... Вам придётся спуститься... ГЛУБОКО. Я не был в основных атриумах и не могу сказать точное положение дел.",
		"У меня хватает энергии в будке только что-бы открыть вам ход к складам. Там стопроцентно будут батареи."
	)

/obj/machinery/negotiations_radio/fuel/Initialize()
	. = ..()
	dialogue_lines = fuel_dialogue_lines
	alert_phrases = fuel_alert_phrases

/obj/machinery/negotiations_radio/fuel/confirm_action(mob/user)
	if(!user || !src)
		return

	if(!dialogue_active || !is_current_interactor(user))
		return

	next_interaction_time = world.time + 2 SECONDS
	say("Давайте, друзья! Задницами шевелите! Я уже вам оказываю услугу, открывая ход дальше!", language = /datum/language/modular_sand/solcommon)
	icon_state = "radiohecu_talking"
	playsound(src, 'sound/machines/chime.ogg', 70, FALSE, 7, 3)
	addtimer(CALLBACK(src, PROC_REF(reset_icon)), 3 SECONDS)

	// Без открытого прохода не завершаем диалог и не выдаём награды -
	// игрок сможет подтвердить снова после снятия блокировки дверей.
	if(!doors_ready_or_warn(user))
		return
	var/batteries_spawned = 0
	for(var/obj/effect/landmark/urbanism_battery_spawn/landmark in GLOB.landmarks_list)
		if(!istype(get_area(landmark), /area/awaymission/ihategordon))
			continue
		if(landmark.spawn_battery())
			batteries_spawned++

	if(!batteries_spawned)
		log_world("[src] Fuel radio conversation ended, but no batteries spawned; check battery landmarks.")
		to_chat(user, span_warning("Не удалось найти места для батарей. Сообщите администрации."))
	else
		visible_message(span_notice("На точках снабжения появились батареи ([batteries_spawned])."))

	var/generator_found = FALSE
	// Генераторы сами регистрируются в GLOB.urbanism_generators -
	// скан for(... in world) здесь не нужен.
	if(GLOB.urbanism_generators)
		for(var/obj/structure/urbanism_generator/fuel/F in GLOB.urbanism_generators)
			if(!F || QDELETED(F))
				continue
			if(!istype(get_area(F), /area/awaymission/ihategordon))
				continue
			generator_found = TRUE
			F.start_fuel_generator()

	if(!generator_found)
		log_world("[src] Fuel radio conversation ended, but no fuel generator was found in the mission area.")
		to_chat(user, span_warning("Не удалось найти топливный генератор. Сообщите администрации."))

	dialogue_completed = TRUE
	end_dialogue()
