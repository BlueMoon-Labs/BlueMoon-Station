// ===== Упреждение AI-стрелков =====
//
// Стрелок стоит у западного края пола, цель - у восточного и идёт на север.
// Шаги цели пишутся в трекер вручную с явным world.time: в тестах время не идёт.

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
	var/listeners = watched.comp_lookup?[COMSIG_MOVABLE_MOVED]
	TEST_ASSERT(listeners != held && !(islist(listeners) && (held in listeners)), "A deleted tracker must stop listening to the target")
