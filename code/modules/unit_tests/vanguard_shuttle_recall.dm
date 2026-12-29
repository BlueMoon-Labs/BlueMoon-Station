// Удалённый вызов и круиз не должны оставлять живого участника даже без текущего задания.
/datum/unit_test/vanguard_shuttle_recall
	var/datum/orbital_objective/saved_objective
	var/datum/space_level/test_level
	var/datum/orbital_object/z_linked/saved_orbital_body
	var/datum/orbital_object/z_linked/beacon/ruin/interdiction/test_beacon
	var/obj/docking_port/mobile/test_shuttle
	var/obj/docking_port/stationary/home_port
	var/datum/orbital_objective/test_objective
	var/list/saved_mobile_ids
	var/list/saved_stationary_ids

/datum/unit_test/vanguard_shuttle_recall/Run()
	saved_objective = SSorbits.current_objective
	SSorbits.current_objective = null
	test_level = SSmapping.get_level(run_loc_floor_bottom_left.z)
	saved_orbital_body = test_level.orbital_body
	test_beacon = new()
	test_level.orbital_body = test_beacon
	saved_mobile_ids = SSshuttle.assoc_mobile.Copy()
	saved_stationary_ids = SSshuttle.assoc_stationary.Copy()
	test_shuttle = allocate(/obj/docking_port/mobile, run_loc_floor_bottom_left)
	test_shuttle.register()
	test_shuttle.shuttle_id = "exploration"
	test_shuttle.shuttle_areas = list()
	home_port = allocate(/obj/docking_port/stationary, run_loc_floor_top_right)
	var/mob/living/carbon/human/crew_member = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	crew_member.mind_initialize()
	TEST_ASSERT_NULL(crew_member.client, "Проверка должна учитывать участника без подключённого клиента")

	TEST_ASSERT(test_shuttle.expedition_crew_left_behind(), "Живой участник вне шаттла не обнаружен без текущего задания")
	TEST_ASSERT_EQUAL(test_shuttle.request(home_port), 2, "Удалённый вызов принят при оставшемся участнике")
	TEST_ASSERT_EQUAL(test_shuttle.mode, SHUTTLE_IDLE, "Отказ в вызове изменил режим шаттла")
	TEST_ASSERT_NULL(test_shuttle.destination, "Заблокированный вызов назначил пункт назначения")
	TEST_ASSERT_NULL(test_shuttle.enter_supercruise(), "Круиз запущен при оставшемся участнике")

	// Вложенное местоположение не должно скрывать участника от проверки уровня.
	var/obj/structure/closet/container = allocate(/obj/structure/closet, run_loc_floor_bottom_left)
	crew_member.forceMove(container)
	TEST_ASSERT(test_shuttle.expedition_crew_left_behind(), "Участник внутри контейнера не обнаружен")
	crew_member.forceMove(run_loc_floor_bottom_left)

	// Все на борту: вызов разрешён. Выход после вызова должен остановить вход в транзит.
	test_shuttle.shuttle_areas[get_area(crew_member)] = TRUE
	TEST_ASSERT(!test_shuttle.expedition_crew_left_behind(), "Участник на борту блокирует запуск")
	test_shuttle.request(home_port)
	TEST_ASSERT_EQUAL(test_shuttle.mode, SHUTTLE_IGNITING, "Вызов с участником на борту не запустил прогрев")
	TEST_ASSERT_EQUAL(test_shuttle.destination, home_port, "Принятый вызов не назначил пункт назначения")
	test_shuttle.shuttle_areas.Cut()
	test_shuttle.enterTransit()
	TEST_ASSERT_EQUAL(test_shuttle.mode, SHUTTLE_IDLE, "Шаттл не отменил отлёт после выхода участника во время прогрева")
	TEST_ASSERT_EQUAL(test_shuttle.z, test_level.z_value, "Шаттл покинул уровень с живым участником")

	crew_member.stat = DEAD
	TEST_ASSERT(test_shuttle.canMove(), "Погибший участник блокирует возврат шаттла")
	crew_member.stat = CONSCIOUS
	test_shuttle.shuttle_id = "unit_test_other_shuttle"
	TEST_ASSERT(test_shuttle.canMove(), "Защита экспедиции затронула посторонний шаттл")
	test_shuttle.shuttle_id = "exploration"

	test_level.orbital_body = null
	test_objective = new()
	test_objective.objective_z_level = test_level.z_value
	SSorbits.current_objective = test_objective
	TEST_ASSERT(!test_shuttle.canMove(), "На уровне активной миссии проверка не сработала без привязки к маяку")
	// На базе можно отправить спасательный рейс, даже если на старой миссии ещё есть люди.
	test_objective.objective_z_level = test_level.z_value + 1
	TEST_ASSERT(test_shuttle.canMove(), "Участник на базе блокирует отправку спасательного рейса")

/datum/unit_test/vanguard_shuttle_recall/Destroy()
	SSorbits.current_objective = saved_objective
	saved_objective = null
	if(test_objective)
		test_objective.objective_z_level = 0
	QDEL_NULL(test_objective)
	if(test_level)
		test_level.orbital_body = saved_orbital_body
	test_level = null
	saved_orbital_body = null
	if(test_beacon)
		QDEL_NULL(test_beacon.ruin_event)
	QDEL_NULL(test_beacon)
	// Порты отказываются удаляться без force, поэтому очищаем их до штатной уборки allocate().
	if(test_shuttle)
		qdel(test_shuttle, force = TRUE)
		test_shuttle = null
	if(home_port)
		qdel(home_port, force = TRUE)
		home_port = null
	if(saved_mobile_ids)
		SSshuttle.assoc_mobile = saved_mobile_ids
		saved_mobile_ids = null
	if(saved_stationary_ids)
		SSshuttle.assoc_stationary = saved_stationary_ids
		saved_stationary_ids = null
	return ..()
