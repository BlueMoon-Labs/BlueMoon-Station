/mob/living/silicon/ai/shell_emote_probe
	var/list/received_emotes = list()
	var/camera_emotes = 0

/mob/living/silicon/ai/shell_emote_probe/receive_emote(atom/movable/speaker, message, raw_message, message_type, alt_message, alt_type, chat_popup = TRUE, allow_relay = TRUE)
	received_emotes += list(list("speaker" = speaker, "message" = message, "raw_message" = raw_message, "popup" = chat_popup))

/mob/living/silicon/ai/shell_emote_probe/relay_emote(mob/living/speaker, emote_message)
	camera_emotes++

/mob/living/silicon/robot/shell/emote_probe
	var/list/received_messages = list()

/mob/living/silicon/robot/shell/emote_probe/show_message(msg, type, alt_msg, alt_type)
	received_messages += msg

/datum/unit_test/ai_shell_emotes/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	donor.mind_initialize()
	var/mob/living/silicon/ai/shell_emote_probe/core = allocate(/mob/living/silicon/ai/shell_emote_probe, run_loc_floor_top_right, null, donor)
	// Keep the core outside the message recipients; its eye remains at the shell.
	core.moveToNullspace()
	var/mob/living/silicon/robot/shell/emote_probe/shell = allocate(/mob/living/silicon/robot/shell/emote_probe, origin)
	shell.lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
	shell.set_connected_ai(core)
	core.connected_robots |= shell
	core.current = shell.builtInCamera
	var/mob/living/carbon/human/speaker = allocate(/mob/living/carbon/human, get_step(origin, EAST))
	var/mob/living/carbon/human/other_target = allocate(/mob/living/carbon/human, origin)

	TEST_ASSERT(shell.can_relay_shell_emote(core, speaker), "ИИ может наблюдать эмоуты через камеру своего корпуса.")
	speaker.emote("me", message = "машет рукой")
	TEST_ASSERT_EQUAL(length(core.received_emotes), 1, "Обычный эмоут передаётся через корпус один раз.")
	var/list/received = core.received_emotes[1]
	TEST_ASSERT_EQUAL(received["speaker"], speaker, "Рунчат привязан к автору эмоута.")
	TEST_ASSERT_EQUAL(received["raw_message"], "машет рукой", "Передаётся текст для рунчата без имени и обёртки чата.")
	TEST_ASSERT(received["popup"], "У обычного эмоута разрешён рунчат.")
	core.received_emotes.Cut()
	speaker.visible_message("Только рядом", runechat_popup = TRUE, rune_msg = "Локальный жест", visible_message_flags = LOCAL_ONLY_MESSAGE)
	TEST_ASSERT_EQUAL(length(core.received_emotes), 0, "LOCAL_ONLY_MESSAGE запрещает передачу из корпуса в ядро.")

	core.received_emotes.Cut()
	speaker.emote("subtler", message = "поправляет воротник")
	TEST_ASSERT_EQUAL(length(core.received_emotes), 1, "Соседний Subtler виден через свой корпус.")
	speaker.forceMove(get_step(get_step(origin, EAST), EAST))
	core.received_emotes.Cut()
	speaker.emote("subtler", message = "дальний скрытый жест")
	TEST_ASSERT_EQUAL(length(core.received_emotes), 0, "Subtler через два тайла не передаётся.")
	speaker.forceMove(get_step(origin, EAST))

	speaker.emote("subtler_target", message = list("text" = "адресный жест", "target" = other_target))
	TEST_ASSERT_EQUAL(length(core.received_emotes), 0, "Адресный эмоут другому персонажу не передаётся ИИ.")
	speaker.emote("subtler_target", message = list("text" = "жест корпусу", "target" = shell))
	TEST_ASSERT_EQUAL(length(core.received_emotes), 1, "Адресный эмоут корпусу получает наблюдающий ИИ.")

	core.received_emotes.Cut()
	core.current = null
	core.eyeobj.forceMove(origin)
	core.eyeobj.active_cameras |= shell.builtInCamera
	core.camera_emotes = 0
	speaker.emote("me", message = "кивает")
	TEST_ASSERT_EQUAL(length(core.received_emotes), 1, "Наблюдение глазом с позиции камеры корпуса передаёт эмоут один раз.")
	TEST_ASSERT_EQUAL(core.camera_emotes, 0, "Общая ретрансляция камер не дублирует эмоут корпуса.")
	var/mob/living/silicon/robot/shell/emote_probe/second_shell = allocate(/mob/living/silicon/robot/shell/emote_probe, origin)
	second_shell.lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
	second_shell.set_connected_ai(core)
	core.eyeobj.active_cameras |= second_shell.builtInCamera
	core.received_emotes.Cut()
	speaker.emote("me", message = "жест рядом с двумя корпусами")
	TEST_ASSERT_EQUAL(length(core.received_emotes), 1, "Два корпуса на одном тайле не дублируют эмоут.")
	second_shell.set_connected_ai(null)
	core.current = shell.builtInCamera

	shell.builtInCamera.status = FALSE
	TEST_ASSERT(!shell.can_relay_shell_emote(core, speaker), "Выключенная камера не передаёт эмоуты.")
	shell.builtInCamera.status = TRUE
	core.control_disabled = TRUE
	TEST_ASSERT(!shell.can_relay_shell_emote(core, speaker), "Отключённое удалённое управление блокирует ретрансляцию.")
	core.control_disabled = FALSE
	var/saved_camera_range = shell.builtInCamera.view_range
	shell.builtInCamera.view_range = 0
	TEST_ASSERT(!shell.can_relay_shell_emote(core, speaker), "Эмоут за пределами обзора камеры не передаётся.")
	shell.builtInCamera.view_range = saved_camera_range
	speaker.invisibility = INVISIBILITY_MAXIMUM
	TEST_ASSERT(!shell.can_relay_shell_emote(core, speaker), "Невидимого автора камера корпуса не раскрывает.")
	speaker.invisibility = initial(speaker.invisibility)
	core.current = core.builtInCamera
	TEST_ASSERT(!shell.can_relay_shell_emote(core, speaker), "Просмотр другой камеры прекращает ретрансляцию корпуса.")
	core.current = shell.builtInCamera
	var/obj/structure/closet/closed_closet = allocate(/obj/structure/closet, origin)
	TEST_ASSERT(!closed_closet.opened, "Тестовый шкаф закрыт.")
	shell.forceMove(closed_closet)
	// A closed container must not serve as a camera into the room outside.
	TEST_ASSERT(!shell.can_relay_shell_emote(core, speaker), "Из закрытого контейнера эмоуты снаружи не передаются.")
	shell.forceMove(origin)
	shell.deployed = TRUE
	TEST_ASSERT(!shell.can_relay_shell_emote(core, speaker), "Управляемый корпус не пересылает эмоуты обратно в ядро.")
	shell.received_messages.Cut()
	speaker.emote("subtler", message = "жест управляющему корпусом")
	TEST_ASSERT_EQUAL(length(shell.received_messages), 1, "Управляемый корпус получает соседний Subtler напрямую.")
	shell.deployed = FALSE
	shell.set_connected_ai(null)
	TEST_ASSERT(!shell.can_relay_shell_emote(core, speaker), "Чужой или отвязанный корпус не передаёт эмоуты ИИ.")
