// ===== Упреждение AI-стрелков =====
//
// Стрелок стоит у западного края пола, цель - у восточного и идёт на север.
// Шаги цели для расчёта скорости пишутся в трекер вручную с явным world.time: в тестах
// время не идёт. Путь сигнала перемещения проверяют отдельные тесты настоящими шагами.

/datum/unit_test/ai_aim_prediction
	abstract_type = /datum/unit_test/ai_aim_prediction
	var/mob/living/simple_animal/hostile/pawn
	var/mob/living/carbon/human/prey
	var/datum/ai_controller/unit_test_hunter/controller
	var/datum/ai_aim_tracker/tracker

/datum/unit_test/ai_aim_prediction/proc/floor_turf(dx, dy)
	return locate(run_loc_floor_bottom_left.x + dx, run_loc_floor_bottom_left.y + dy, run_loc_floor_bottom_left.z)

/datum/unit_test/ai_aim_prediction/proc/setup_shooter()
	pawn = allocate(/mob/living/simple_animal/hostile)
	pawn.ranged = TRUE
	pawn.projectiletype = /obj/item/projectile/bullet
	pawn.projectilesound = 'sound/weapons/laser.ogg'
	prey = allocate(/mob/living/carbon/human, floor_turf(4, 2))
	controller = new(pawn)
	controller.ai_aim_lead = TRUE
	pawn.forceMove(floor_turf(0, 2))
	tracker = controller.ai_aim_track(prey)

///Шаги цели по столбцу x = 4: список пар (dy, сколько дс назад); цель встаёт на последний
/datum/unit_test/ai_aim_prediction/proc/walk_prey(list/steps)
	var/list/last_step = steps[length(steps)]
	prey.forceMove(floor_turf(4, last_step[1]))
	tracker.samples = null
	for(var/list/step_info as anything in steps)
		tracker.record(floor_turf(4, step_info[1]), world.time - step_info[2])

/datum/unit_test/ai_aim_prediction/proc/teardown_shooter()
	pawn.mock_client = null
	qdel(controller)
	controller = null
	tracker = null
	pawn = null
	prey = null

/datum/unit_test/ai_aim_prediction/standing_target/Run()
	setup_shooter()
	TEST_ASSERT_EQUAL(pawn.ai_choose_aim(prey, pawn.projectiletype, 1), prey, "A target that never moved must be shot directly")
	walk_prey(list(list(1, 20), list(2, 18)))
	TEST_ASSERT_EQUAL(pawn.ai_choose_aim(prey, pawn.projectiletype, 1), prey, "A target that stopped long ago must be shot directly")
	teardown_shooter()

/datum/unit_test/ai_aim_prediction/leads_straight_runner/Run()
	setup_shooter()
	walk_prey(list(list(0, 4), list(1, 2), list(2, 0)))
	var/turf/predicted = pawn.ai_predict_aim_turf(prey, pawn.projectiletype, 1)
	TEST_ASSERT_NOTNULL(predicted, "A target running in a straight line must get a lead point")
	TEST_ASSERT_EQUAL(predicted.x, prey.x, "The lead must stay on the target's line of travel")
	TEST_ASSERT(predicted.y > prey.y, "The lead must be ahead of the target, got y [predicted.y] for target y [prey.y]")
	TEST_ASSERT(get_dist(predicted, prey) <= AI_AIM_LEAD_MAX_TILES, "The lead must respect the cap")
	TEST_ASSERT_EQUAL(pawn.ai_choose_aim(prey, pawn.projectiletype, 1), predicted, "A clear lane to the lead point must be used")
	TEST_ASSERT_NULL(pawn.ai_predict_aim_turf(prey, /obj/item/projectile/beam/emitter/hitscan, 1), "Hitscan needs no lead")
	teardown_shooter()

/datum/unit_test/ai_aim_prediction/reversal_breaks_lead/Run()
	setup_shooter()
	walk_prey(list(list(2, 4), list(3, 2), list(2, 0)))
	TEST_ASSERT_EQUAL(pawn.ai_choose_aim(prey, pawn.projectiletype, 1), prey, "A sharp reversal must spoil the lead instead of predicting the new heading")
	teardown_shooter()

/datum/unit_test/ai_aim_prediction/blocked_lead_falls_back/Run()
	setup_shooter()
	walk_prey(list(list(0, 4), list(1, 2), list(2, 0)))
	var/turf/predicted = pawn.ai_predict_aim_turf(prey, pawn.projectiletype, 1)
	TEST_ASSERT_NOTNULL(predicted, "Setup: the runner must get a lead point")
	allocate(/obj/effect/ai_unit_test_dense_blocker, floor_turf(3, 3))
	TEST_ASSERT(pawn.CheckRangedFireLane(predicted), "Setup: the wall must cut the lane to the lead point")
	TEST_ASSERT(!pawn.CheckRangedFireLane(prey), "Setup: the lane to the target itself must stay open")
	TEST_ASSERT_EQUAL(pawn.ai_choose_aim(prey, pawn.projectiletype, 1), prey, "A wall on the lead lane must fall back to a direct shot")
	teardown_shooter()

/datum/unit_test/ai_aim_prediction/player_shooter_no_lead/Run()
	setup_shooter()
	walk_prey(list(list(0, 4), list(1, 2), list(2, 0)))
	pawn.mock_client = new /datum/client_interface
	TEST_ASSERT_EQUAL(pawn.ai_choose_aim(prey, pawn.projectiletype, 1), prey, "A player-controlled mob must aim where the player clicked")
	pawn.mock_client = null
	controller.ai_aim_lead = FALSE
	TEST_ASSERT_EQUAL(pawn.ai_choose_aim(prey, pawn.projectiletype, 1), prey, "A profile without lead must shoot directly")
	teardown_shooter()

///Настоящий выстрел снарядом и гильзой: летит в точку упреждения, original остаётся целью
/datum/unit_test/ai_aim_prediction/shot_keeps_original/Run()
	setup_shooter()
	walk_prey(list(list(0, 4), list(1, 2), list(2, 0)))
	var/obj/item/projectile/shot = pawn.shoot_with_projectile(prey, pawn.projectiletype)
	TEST_ASSERT_NOTNULL(shot, "The projectile shot must be fired")
	TEST_ASSERT_EQUAL(shot.original, prey, "A led projectile must keep the target as its original")
	TEST_ASSERT(shot.original_angle < 85, "A led projectile must fly ahead of an eastern target running north, angle [shot.original_angle]")
	qdel(shot)

	pawn.casingtype = /obj/item/ammo_casing/c10mm
	pawn.shoot_with_projectile(prey, pawn.projectiletype)
	var/obj/item/projectile/casing_shot
	for(var/datum/weakref/shot_ref as anything in SSprojectiles.projectile_queue + SSprojectiles.projectile_new_queue)
		var/obj/item/projectile/candidate = shot_ref.resolve()
		if(candidate?.firer == pawn)
			casing_shot = candidate
	TEST_ASSERT_NOTNULL(casing_shot, "The casing shot must be fired")
	TEST_ASSERT_EQUAL(casing_shot.original, prey, "A led casing shot must keep the target as its original")
	TEST_ASSERT(casing_shot.original_angle < 85, "A led casing shot must fly ahead of the target, angle [casing_shot.original_angle]")
	TEST_ASSERT_NULL(pawn.ai_aim_restore_target, "The casing restore hook must release the target")
	qdel(casing_shot)
	for(var/obj/item/ammo_casing/spent in floor_turf(0, 2))
		qdel(spent)
	teardown_shooter()

///Трекер снимается с цели вместе с контроллером
/datum/unit_test/ai_aim_prediction/tracker_cleanup/Run()
	setup_shooter()
	TEST_ASSERT_EQUAL(tracker.tracked, prey, "Setup: the tracker must follow the target")
	var/datum/ai_aim_tracker/held = tracker
	var/mob/living/carbon/human/watched = prey
	teardown_shooter()
	TEST_ASSERT(QDELETED(held), "The tracker must be deleted with its controller")
	TEST_ASSERT_NULL(held.tracked, "A deleted tracker must drop the target")
	TEST_ASSERT(!ai_aim_test_listens(watched, held), "A deleted tracker must stop listening to the target")

/proc/ai_aim_test_listens(datum/target, datum/listener)
	var/listeners = target.comp_lookup?[COMSIG_MOVABLE_MOVED]
	return listeners == listener || (islist(listeners) && (listener in listeners))

///Союзник или плотный предмет на самой клетке упреждения: стреляем в цель
/datum/unit_test/ai_aim_prediction/blocked_lead_turf/Run()
	setup_shooter()
	walk_prey(list(list(0, 4), list(1, 2), list(2, 0)))
	var/turf/predicted = pawn.ai_predict_aim_turf(prey, pawn.projectiletype, 1)
	TEST_ASSERT_NOTNULL(predicted, "Setup: the runner must get a lead point")
	var/mob/living/simple_animal/hostile/ally = allocate(/mob/living/simple_animal/hostile, predicted)
	TEST_ASSERT(pawn.faction_check_mob(ally), "Setup: the mob on the lead point must be an ally")
	TEST_ASSERT_EQUAL(pawn.ai_choose_aim(prey, pawn.projectiletype, 1), prey, "An ally standing on the lead point must not be shot at")
	qdel(ally)
	var/obj/effect/ai_unit_test_dense_blocker/door = allocate(/obj/effect/ai_unit_test_dense_blocker, predicted)
	TEST_ASSERT_EQUAL(pawn.ai_choose_aim(prey, pawn.projectiletype, 1), prey, "A solid object on the lead point must fall back to a direct shot")
	qdel(door)
	TEST_ASSERT_EQUAL(pawn.ai_choose_aim(prey, pawn.projectiletype, 1), predicted, "A free lead point must be used again")
	teardown_shooter()

///Шаги приходят сигналом перемещения; смена и удаление цели снимают подписку
/datum/unit_test/ai_aim_prediction/tracker_follows_real_steps/Run()
	setup_shooter()
	TEST_ASSERT_EQUAL(length(tracker.samples), AI_AIM_SAMPLE_SIZE, "Setup: tracking must start from the target's turf")
	prey.forceMove(floor_turf(4, 3))
	prey.forceMove(floor_turf(4, 4))
	TEST_ASSERT_EQUAL(length(tracker.samples), 3 * AI_AIM_SAMPLE_SIZE, "Real steps of the target must reach the tracker")
	TEST_ASSERT(tracker.last_sample_is(floor_turf(4, 4)), "The last real step must be the newest sample")

	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human, floor_turf(3, 0))
	controller.ai_aim_track(other)
	TEST_ASSERT_EQUAL(tracker.tracked, other, "Retargeting must follow the new target")
	TEST_ASSERT(!ai_aim_test_listens(prey, tracker), "Retargeting must stop listening to the old target")
	prey.forceMove(floor_turf(4, 3))
	TEST_ASSERT(tracker.last_sample_is(floor_turf(3, 0)), "Steps of the old target must not reach the new history")

	qdel(other)
	TEST_ASSERT_NULL(tracker.tracked, "A deleted target must be dropped")
	TEST_ASSERT_NULL(tracker.samples, "A deleted target must leave no history")
	teardown_shooter()

///Давно не стрелявший трекер бросает цель на её следующем шаге
/datum/unit_test/ai_aim_prediction/idle_tracker_lets_go/Run()
	setup_shooter()
	tracker.last_aim_at = world.time - AI_AIM_TRACK_IDLE_TIMEOUT - 1
	prey.forceMove(floor_turf(4, 3))
	TEST_ASSERT_NULL(tracker.tracked, "A tracker nobody aims with must drop the target")
	TEST_ASSERT(!ai_aim_test_listens(prey, tracker), "A dropped target must not be listened to")
	teardown_shooter()

///Хитскан трекер не заводит вовсе
/datum/unit_test/ai_aim_prediction/hitscan_no_tracker/Run()
	pawn = allocate(/mob/living/simple_animal/hostile, floor_turf(0, 2))
	prey = allocate(/mob/living/carbon/human, floor_turf(4, 2))
	controller = new(pawn)
	controller.ai_aim_lead = TRUE
	TEST_ASSERT_EQUAL(pawn.ai_choose_aim(prey, /obj/item/projectile/beam/emitter/hitscan, 1), prey, "Hitscan must be aimed at the target")
	TEST_ASSERT_NULL(controller.aim_tracker, "Hitscan must not start watching the target")
	teardown_shooter()

///Потеря цели и смерть стрелка снимают трекер у настоящего адаптера
/datum/unit_test/ai_aim_prediction/adapter_releases_tracker/Run()
	var/mob/living/simple_animal/hostile/shooter = allocate(/mob/living/simple_animal/hostile, floor_turf(0, 2))
	var/mob/living/carbon/human/runner = allocate(/mob/living/carbon/human, floor_turf(4, 2))
	var/datum/ai_controller/hostile_adapter/adapter = new(shooter)
	adapter.set_blackboard_key(BB_AI_CURRENT_TARGET, runner)
	var/datum/ai_aim_tracker/watcher = adapter.ai_aim_track(runner)
	adapter.clear_blackboard_key(BB_AI_CURRENT_TARGET)
	TEST_ASSERT_NULL(watcher.tracked, "Losing the target must stop watching it")
	TEST_ASSERT(!ai_aim_test_listens(runner, watcher), "A lost target must not be listened to")

	adapter.set_blackboard_key(BB_AI_CURRENT_TARGET, runner)
	adapter.ai_aim_track(runner)
	TEST_ASSERT_EQUAL(watcher.tracked, runner, "Setup: the tracker must follow the target again")
	shooter.death()
	TEST_ASSERT_NULL(watcher.tracked, "A dead shooter must stop watching its target")
	TEST_ASSERT(!ai_aim_test_listens(runner, watcher), "A dead shooter must not listen to the target")
	qdel(adapter)

///Под огнём ошибка выноса шире, но в тех же границах
/datum/unit_test/ai_aim_prediction/suppression_spoils_lead/Run()
	setup_shooter()
	var/datum/ai_temperament/temperament = controller.get_temperament()
	var/calm_bound = AI_AIM_LEAD_JITTER * temperament.aim_error_mult
	var/calm_worst = 0
	for(var/i in 1 to 200)
		calm_worst = max(calm_worst, abs(pawn.ai_roll_aim_error() - 1))
	TEST_ASSERT(calm_worst <= calm_bound + 0.001, "A calm shooter must stay within its jitter, got [calm_worst]")
	controller.blackboard[BB_AI_UNDER_FIRE_UNTIL] = world.time + 5 SECONDS
	var/suppressed_worst = 0
	for(var/i in 1 to 200)
		var/factor = pawn.ai_roll_aim_error()
		TEST_ASSERT(factor >= AI_AIM_LEAD_FACTOR_MIN && factor <= AI_AIM_LEAD_FACTOR_MAX, "Suppression must keep the factor caps, got [factor]")
		suppressed_worst = max(suppressed_worst, abs(factor - 1))
	TEST_ASSERT(suppressed_worst > calm_bound, "A shooter under fire must miss the lead wider, worst [suppressed_worst]")
	TEST_ASSERT(suppressed_worst <= calm_bound * AI_AIM_SUPPRESSED_ERROR_MULT + 0.001, "Suppression must widen the jitter only by its multiplier, worst [suppressed_worst]")
	teardown_shooter()

///Перед выстрелом с упреждением стрелок поворачивается к точке выноса
/datum/unit_test/ai_aim_prediction/faces_lead_point/Run()
	setup_shooter()
	pawn.forceMove(floor_turf(2, 0))
	walk_prey(list(list(0, 4), list(1, 2), list(2, 0)))
	var/turf/predicted = pawn.ai_predict_aim_turf(prey, pawn.projectiletype, 1)
	TEST_ASSERT_NOTNULL(predicted, "Setup: the runner must get a lead point")
	var/lead_dir = ai_aim_test_facing(pawn, predicted)
	TEST_ASSERT(lead_dir != ai_aim_test_facing(pawn, prey), "Setup: facing the lead point must differ from facing the target")
	pawn.setDir(SOUTH)
	TEST_ASSERT_EQUAL(pawn.ai_choose_aim(prey, pawn.projectiletype, 1), predicted, "Setup: the lead point must be used")
	TEST_ASSERT_EQUAL(pawn.dir, lead_dir, "A leading shooter must face the lead point")
	teardown_shooter()

///Направление, которое даёт face_atom
/proc/ai_aim_test_facing(atom/viewer, atom/seen)
	var/dx = seen.x - viewer.x
	var/dy = seen.y - viewer.y
	if(abs(dx) < abs(dy))
		return dy > 0 ? NORTH : SOUTH
	return dx > 0 ? EAST : WEST
