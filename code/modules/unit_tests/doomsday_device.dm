// Bluemoon ADD
/datum/unit_test/doomsday_device
	var/datum/space_level/test_level
	var/list/previous_traits
	var/list/previous_chat_capture

/datum/unit_test/doomsday_device/Destroy()
	if(test_level)
		test_level.traits = previous_traits
	GLOB.unit_test_chat_capture = previous_chat_capture
	return ..()

/datum/unit_test/doomsday_device/Run()
	previous_chat_capture = GLOB.unit_test_chat_capture
	var/turf/station_spot = run_loc_floor_bottom_left
	var/turf/prone_spot = get_step(station_spot, EAST)
	var/turf/off_station_spot = locate(1, 1, 1)
	TEST_ASSERT(!is_station_level(off_station_spot.z), "Контрольная цель находится вне станции.")
	test_level = SSmapping.get_level(station_spot.z)
	previous_traits = test_level.traits
	test_level.traits = previous_traits.Copy()
	test_level.traits[ZTRAIT_STATION] = TRUE

	var/obj/machinery/doomsday_device/device = allocate(/obj/machinery/doomsday_device, station_spot)
	var/mob/living/carbon/human/organic = allocate(/mob/living/carbon/human, station_spot)
	var/mob/living/carbon/human/prone_organic = allocate(/mob/living/carbon/human, prone_spot)
	prone_organic.Knockdown(1 MINUTES)
	TEST_ASSERT(prone_organic.lying, "Вторая цель лежит до гиба.")
	var/mob/living/carbon/human/ipc = allocate(/mob/living/carbon/human, station_spot)
	ipc.set_species(/datum/species/ipc)
	var/mob/living/silicon/robot/cyborg = allocate(/mob/living/silicon/robot, station_spot)
	var/mob/living/simple_animal/drone/drone = allocate(/mob/living/simple_animal/drone, station_spot)
	var/mob/living/carbon/human/off_station = allocate(/mob/living/carbon/human, off_station_spot)

	device.start()
	var/datum/effect_system/spark_spread/sparks = device.sparks
	TEST_ASSERT_NOTNULL(sparks, "При запуске создаётся система искр.")
	TEST_ASSERT_EQUAL(sparks.effect_type, /obj/effect/particle_effect/sparks, "Устройство выпускает настоящие искры.")
	TEST_ASSERT(sparks.location == station_spot && sparks.total_effects > 0, "Первая вспышка появляется на клетке устройства.")
	var/first_burst = sparks.total_effects
	device.process()
	TEST_ASSERT_EQUAL(sparks.total_effects, first_burst, "До истечения интервала новая вспышка не создаётся.")
	device.next_sparks = world.time
	device.process()
	TEST_ASSERT(device.sparks == sparks && sparks.total_effects > first_burst, "По истечении интервала система выпускает новую вспышку.")
	var/list/recipients = list(organic, ipc, cyborg, drone, off_station)
	GLOB.unit_test_chat_capture = list()
	device.announce_biological_warning(61, recipients)
	for(var/threshold in list(60, 45, 30, 15, 5))
		device.announce_biological_warning(threshold, recipients)
		device.announce_biological_warning(threshold, recipients)
	var/list/organic_messages = list()
	for(var/list/entry as anything in GLOB.unit_test_chat_capture)
		if(!(entry[1] in recipients))
			continue
		TEST_ASSERT_EQUAL(entry[1], organic, "Предупреждения получает только органика на станции.")
		TEST_ASSERT(findtext(entry[2], "class='userdanger'"), "Текст предупреждения крупный.")
		organic_messages += entry[2]
	TEST_ASSERT_EQUAL(length(organic_messages), 5, "Все пять предупреждений отправлены ровно по разу.")
	TEST_ASSERT(findtext(organic_messages[1], "лёгкое покалывание") && findtext(organic_messages[5], "никогда не существовало"), "Первое и последнее предупреждения идут в правильном порядке.")
	device.next_biological_warning = 1
	GLOB.unit_test_chat_capture.Cut()
	device.announce_biological_warning(10, list(organic))
	TEST_ASSERT_EQUAL(length(GLOB.unit_test_chat_capture), 1, "Сокращение таймера не дублирует пропущенные фразы.")
	GLOB.unit_test_chat_capture = previous_chat_capture

	var/list/rebooting = device.apply_extermination_wave(list(organic, prone_organic, drone, cyborg, off_station, ipc))
	TEST_ASSERT(QDELETED(organic) && QDELETED(prone_organic), "Волна гибает стоящую и лежащую органику.")
	TEST_ASSERT((locate(/obj/effect/temp_visual/gib_animation) in station_spot), "Стоящая цель проигрывает анимацию гиба.")
	TEST_ASSERT((locate(/obj/effect/temp_visual/gib_animation) in prone_spot), "Лежащая цель тоже проигрывает анимацию гиба.")
	TEST_ASSERT(!QDELETED(cyborg) && cyborg.stat != DEAD && !QDELETED(drone) && drone.stat != DEAD, "Киборг и дрон не гибаются.")
	TEST_ASSERT(!QDELETED(off_station) && off_station.stat != DEAD, "Моб вне станции не гибается.")
	TEST_ASSERT(!QDELETED(ipc) && ipc.stat != DEAD && ipc.lying, "IPC выживает и падает на пол.")
	TEST_ASSERT(length(rebooting) == 1 && rebooting[1] == ipc, "Взламываются только IPC.")
	TEST_ASSERT(abs(ipc.AmountKnockdown() - 5 SECONDS) <= world.tick_lag, "IPC падает на пять секунд.")
	TEST_ASSERT_NULL(ipc.has_status_effect(/datum/status_effect/malf_protocol_breach), "Сразу после волны взлом ещё не завершён.")

	// Имитируем истечение пятисекундного падения без ожидания реального времени.
	ipc.SetKnockdown(0, ignore_canstun = TRUE)
	device.finish_ipc_reboot(rebooting, "Test AI")
	var/datum/status_effect/malf_protocol_breach/breach = ipc.has_status_effect(/datum/status_effect/malf_protocol_breach)
	TEST_ASSERT_NOTNULL(breach, "По окончании перезагрузки применяется штатный взлом.")
	TEST_ASSERT_EQUAL(breach.master_name, "Test AI", "Взлом сохраняет имя ИИ.")
	TEST_ASSERT(!ipc.IsKnockdown() && !ipc.IsUnconscious(), "Штатный взлом не продлевает падение после перезагрузки.")

	var/list/style = priority_announcement_style("ЭКСТРЕННОЕ СООБЩЕНИЕ!", "doomsday")
	TEST_ASSERT_EQUAL(style["header"], "Угроза экстерминации", "Раундовый анонс не раскрывает источник угрозы.")
	qdel(device)
	TEST_ASSERT(QDELETED(sparks), "Удаление устройства удаляет систему искр.")

/obj/machinery/doomsday_device/cancellation_probe
	var/list/announcements

/obj/machinery/doomsday_device/cancellation_probe/announce_cancellation()
	announcements += name

/datum/unit_test/doomsday_device_cancellation/Run()
	var/list/announcements = list()
	var/obj/machinery/doomsday_device/cancellation_probe/unarmed = allocate(/obj/machinery/doomsday_device/cancellation_probe)
	var/obj/machinery/doomsday_device/cancellation_probe/cancelled = allocate(/obj/machinery/doomsday_device/cancellation_probe)
	var/obj/machinery/doomsday_device/cancellation_probe/fired = allocate(/obj/machinery/doomsday_device/cancellation_probe)
	unarmed.announcements = announcements
	cancelled.announcements = announcements
	fired.announcements = announcements
	cancelled.name = "cancelled device"
	cancelled.start()
	fired.start()
	fired.apply_extermination_wave(list())
	// При штатном отключении ядра timing снимается до удаления устройства.
	cancelled.timing = FALSE
	var/previous_state = SSticker.current_state
	SSticker.current_state = GAME_STATE_PLAYING
	qdel(unarmed)
	qdel(cancelled)
	qdel(fired)
	SSticker.current_state = previous_state
	TEST_ASSERT_EQUAL(length(announcements), 1, "Анонс отправляется только один раз.")
	TEST_ASSERT_EQUAL(announcements[1], "cancelled device", "Анонс отправляет только отменённое до волны устройство.")
