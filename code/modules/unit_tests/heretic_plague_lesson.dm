/// Урок Мора проходит восемь шагов настоящими действиями: заражение Хваткой, выдох, кашель носителя, бред и укол медика, трубы, космоочиститель и заражённая вещь.
/datum/unit_test/heretic_plague_lesson/Run()
	allocate(/datum/heretic_test_station_level, run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/mob/living/carbon/human/target = heretic_lead_test_crew(heretic_lead_test_spot(3, 2))
	var/datum/heretic_path_lesson/plague/lesson = new(null, plague, user, target)
	allocated += lesson
	var/datum/eldritch_knowledge/spell/plague_fever/fever_k = heretic.get_knowledge(/datum/eldritch_knowledge/spell/plague_fever)
	var/datum/eldritch_knowledge/spell/plague_pipes/pipes_k = heretic.get_knowledge(/datum/eldritch_knowledge/spell/plague_pipes)
	TEST_ASSERT(fever_k && pipes_k && heretic.get_knowledge(/datum/eldritch_knowledge/plague_grasp), "Урок открывает Касание лекаря, трубы и бред.")
	TEST_ASSERT(findtext(lesson.hint, "Шаг 1 из 8"), "Подсказка - первый шаг урока.")
	plague_test_grasp(user, target)
	TEST_ASSERT_EQUAL(plague.strain_of(target)?.stage, HERETIC_PLAGUE_GRASP_STAGE, "Хватка с Касанием лекаря заражает на стадии [HERETIC_PLAGUE_GRASP_STAGE].")
	TEST_ASSERT_EQUAL(lesson.stage, 2, "Заражение открывает выдох.")
	user.setDir(EAST)
	TEST_ASSERT(plague.breath(user), "Выдох урока: [plague.breath_block_reason(user)]")
	TEST_ASSERT_EQUAL(lesson.stage, 3, "Выдох открывает приступ носителя.")
	TEST_ASSERT_EQUAL(plague.combat_resource, 0, "На шаге приступа Миазмы на нуле.")
	TEST_ASSERT(!plague.in_training(), "Вне сеанса полигона учебная мишень без игрока Миазм не даёт.")
	TEST_ASSERT(wait_for_var(lesson, NAMEOF(lesson, stage), 4, 8 SECONDS), "Мишень раскашлялась, и шаг приступа засчитан.")
	TEST_ASSERT_NULL(fever_k.start_fever(user, target), "Бред урока начат.")
	TEST_ASSERT(wait_for_var(lesson, NAMEOF(lesson, stage), 5, 3 SECONDS), "Бред открывает укол медика.")
	// Выходу нужно не меньше HERETIC_PLAGUE_PIPES_MIN_RANGE клеток по прямой: на маленькой арене они есть только из угла.
	user.forceMove(heretic_lead_test_spot(-1, -1))
	TEST_ASSERT(wait_for_var(lesson, NAMEOF(lesson, stage), 6, 8 SECONDS), "Учебный медик срывает бред уколом.")
	TEST_ASSERT(target.reagents.has_reagent(/datum/reagent/medicine/spaceacillin), "В крови мишени спейсацилин.")
	TEST_ASSERT_NULL(target.has_status_effect(/datum/status_effect/heretic_plague_fever), "Мишень больше не бредит.")
	var/mob/living/carbon/human/medic = lesson.helper_ref?.resolve()
	TEST_ASSERT_EQUAL(medic?.real_name, "Учебный медик", "Рядом стоит учебный медик.")
	TEST_ASSERT_EQUAL(length(lesson.vents), 2, "Урок ставит две решётки.")
	var/datum/weakref/exit_ref = lesson.vents[2]
	var/obj/machinery/atmospherics/components/unary/exit = exit_ref.resolve()
	var/turf/exit_spot = get_turf(exit)
	TEST_ASSERT(get_dist(user, exit) >= HERETIC_PLAGUE_PIPES_MIN_RANGE, "Урок ставит выход не ближе [HERETIC_PLAGUE_PIPES_MIN_RANGE] клеток: [get_dist(user, exit)].")
	TEST_ASSERT_NULL(pipes_k.start_pipes(user, exit), "Сквозь трубы урока: [pipes_k.pipes_block_reason(user, exit)]")
	TEST_ASSERT(wait_for_var(lesson, NAMEOF(lesson, stage), 7, HERETIC_PLAGUE_PIPES_ENTER_TIME + HERETIC_PLAGUE_PIPES_TRAVEL_TIME + 3 SECONDS), "Вылет из решётки открывает стерилизацию.")
	TEST_ASSERT_EQUAL(get_turf(user), exit_spot, "Ученик вылетел из второй решётки.")
	TEST_ASSERT(wait_for_var(lesson, NAMEOF(lesson, stage), 8, 6 SECONDS), "Космоочиститель медика засчитывает стерилизацию.")
	TEST_ASSERT(plague.sterile_until > world.time && plague.combat_resource == plague.combat_resource_max - HERETIC_PLAGUE_STERILE_DRAIN, "Космоочиститель сжёг [HERETIC_PLAGUE_STERILE_DRAIN] Миазмы: [plague.combat_resource].")
	var/obj/item/reagent_containers/food/snacks/donut/donut = locate() in range(1, user)
	TEST_ASSERT_NOTNULL(donut, "Урок кладёт пончик рядом.")
	plague_test_grasp(user, donut, INTENT_HELP)
	TEST_ASSERT(plague.contaminated[donut], "Пончик заражён.")
	TEST_ASSERT(lesson.finished(), "Урок пройден.")
	TEST_ASSERT(findtext(lesson.hint, "PanD.E.M.I.C"), "Итог урока - ответ экипажа.")
	var/list/atom/movable/props = list()
	for(var/datum/weakref/prop_ref as anything in lesson.props)
		props += prop_ref.resolve()
	TEST_ASSERT(medic in props, "Медик - реквизит урока.")
	qdel(lesson)
	for(var/atom/movable/prop as anything in props)
		TEST_ASSERT(QDELETED(prop), "Реквизит [prop] убирается вместе с уроком.")
	TEST_ASSERT_NULL(plague.contaminated[donut], "Удалённый пончик больше не числится заражённым.")

/datum/plague_test_fit_probe
	var/datum/eldritch_knowledge/base_plague/plague
	var/list/resources = list()

/datum/plague_test_fit_probe/New(datum/eldritch_knowledge/base_plague/plague)
	src.plague = plague
	RegisterSignal(plague, COMSIG_HERETIC_PLAGUE_FIT, PROC_REF(on_fit))

/datum/plague_test_fit_probe/Destroy()
	UnregisterSignal(plague, COMSIG_HERETIC_PLAGUE_FIT)
	plague = null
	return ..()

/datum/plague_test_fit_probe/proc/on_fit(datum/source, mob/living/host, kind)
	SIGNAL_HANDLER
	resources += plague.combat_resource

/// На настоящем полигоне приступ мишени без игрока кормит Миазмами, и шаг приступа называет уже пополненный запас.
/datum/unit_test/heretic_plague_lesson_training/Run()
	var/datum/antag_training_session/session = allocate_training_session()
	TEST_ASSERT(session.prepare(), "Полигон подготовлен.")
	var/mob/dead/observer/observer = allocate(/mob/dead/observer)
	observer.ckey = "unit_test_plague_lesson"
	TEST_ASSERT(session.connect(observer), "Призрак входит на полигон.")
	TEST_ASSERT(session.prepare_path(PATH_PLAGUE, 1), "Подготовлен путь Мора.")
	session.arena.next_spawn_at = 0
	TEST_ASSERT(session.start_practice("plague"), "Урок Мора начинается.")
	var/datum/heretic_path_lesson/plague/lesson = session.path_lesson
	var/datum/eldritch_knowledge/base_plague/plague = lesson?.base_ref?.resolve()
	var/mob/living/carbon/human/target = lesson?.target_ref?.resolve()
	var/mob/living/student = session.current_body
	TEST_ASSERT(plague && ishuman(target) && !GET_CLIENT(target), "Урок держит штамм и мишень без игрока.")
	TEST_ASSERT_EQUAL(plague.plague_body, student, "Тело сеанса - тело Мора.")
	TEST_ASSERT(plague.in_training(), "Еретик Мора на полигоне.")
	TEST_ASSERT_NOTNULL(plague.infect_host(target, 2), "Мишень - носитель.")
	student.forceMove(get_turf(target))
	var/datum/plague_test_fit_probe/probe = new(plague)
	lesson.set_stage(3)
	TEST_ASSERT(wait_for_var(lesson, NAMEOF(lesson, stage), 4, 8 SECONDS), "Мишень раскашлялась, и шаг приступа засчитан.")
	TEST_ASSERT(length(probe.resources), "Приступ мишени замечен.")
	TEST_ASSERT_EQUAL(length(probe.resources) ? probe.resources[1] : null, 1, "Шаг приступа видит уже пополненную Миазму.")
	qdel(probe)
	session.stop_practice()
	session.finish(FALSE)
	TEST_ASSERT(!plague.in_training(), "После сеанса полигона учебных поблажек нет.")
