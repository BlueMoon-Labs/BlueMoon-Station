// ===== "Ударил - отскочил" мили-охотника =====

/datum/ai_controller/unit_test_hunter/hit_and_run
	planning_subtrees = list(
		/datum/ai_planning_subtree/melee_hit_and_run,
		/datum/ai_planning_subtree/hostile_melee,
	)

///Настоящий удар: мили-поведение доходит до perform вплотную к жертве и взводит свой кулдаун
/proc/ai_hit_run_test_strike(datum/ai_controller/controller, mob/living/prey)
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, prey)
	controller.queue_behavior(/datum/ai_behavior/hostile_melee_attack, BB_AI_CURRENT_TARGET)
	controller.process(0.5)

///После удара моб отходит, пока идёт кулдаун, и к его концу возвращается к цели
/datum/unit_test/ai_hit_and_run_backs_off_and_returns/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/turf/pawn_turf = locate(origin.x + 2, origin.y + 2, origin.z)
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, pawn_turf)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, get_step(pawn_turf, EAST))
	var/datum/ai_controller/unit_test_hunter/hit_and_run/controller = new(pawn)
	var/datum/ai_behavior/melee = GET_AI_BEHAVIOR(/datum/ai_behavior/hostile_melee_attack)
	var/datum/ai_behavior/step_away = GET_AI_BEHAVIOR(/datum/ai_behavior/step_away)

	ai_hit_run_test_strike(controller, prey)
	TEST_ASSERT(pawn.in_melee, "Sanity: the pawn must have struck in melee")
	TEST_ASSERT(controller.behavior_cooldowns[melee] - world.time >= 2 * controller.movement_delay + AI_HIT_RUN_RETURN_SLACK, "Sanity: the melee cooldown must leave a window for one step out and back")

	controller.SelectBehaviors(0.5)
	TEST_ASSERT(controller.current_behaviors[step_away], "After a hit on a standing human the pawn must step back")
	TEST_ASSERT(!controller.current_behaviors[melee], "While backing off the pawn must not keep pressing the attack")
	TEST_ASSERT(get_dist(controller.current_movement_target, prey) > 1, "The back-off step must lead away from the target")

	controller.blackboard[BB_AI_HIT_RUN_RETURN_AT] = world.time
	controller.SelectBehaviors(0.5)
	TEST_ASSERT(!controller.current_behaviors[step_away], "At the end of the window the pawn stops backing off")
	TEST_ASSERT(controller.current_behaviors[melee], "At the end of the window the pawn returns to its target")
	TEST_ASSERT(controller.current_movement_target == prey, "The return must head for the target")

	controller.CancelActions()
	qdel(controller)

///Против лежачего, в углу, против стрелка и внутри кольца стаи отскока нет
/datum/unit_test/ai_hit_and_run_holds_ground/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/turf/center = locate(origin.x + 2, origin.y + 2, origin.z)
	check_holds(center, get_step(center, EAST), "knocked_down")
	check_holds(center, get_step(center, EAST), "cornered")
	check_holds(center, get_step(center, EAST), "ranged")
	check_holds(center, get_step(center, EAST), "ring")

/datum/unit_test/ai_hit_and_run_holds_ground/proc/check_holds(turf/pawn_turf, turf/prey_turf, situation)
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, pawn_turf)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, prey_turf)
	var/datum/ai_controller/unit_test_hunter/hit_and_run/controller = new(pawn)
	var/list/props = list()
	switch(situation)
		if("knocked_down")
			prey.Knockdown(10 SECONDS)
		if("cornered")
			for(var/direction in list(NORTHWEST, WEST, SOUTHWEST))
				props += allocate(/obj/effect/ai_unit_test_dense_blocker, get_step(pawn_turf, direction))
		if("ranged")
			prey.put_in_hands(allocate(/obj/item/gun/ballistic/automatic/pistol))
		if("ring")
			for(var/direction in list(NORTH, EAST))
				var/mob/living/simple_animal/hostile/ally = allocate(/mob/living/simple_animal/hostile, get_step(prey_turf, direction))
				props += new /datum/ai_controller/unit_test_hunter(ally)
				props += ally

	ai_hit_run_test_strike(controller, prey)
	var/struck = pawn.in_melee
	controller.SelectBehaviors(0.5)
	var/backed_off = controller.current_behaviors[GET_AI_BEHAVIOR(/datum/ai_behavior/step_away)]
	var/kite_streak = controller.blackboard[BB_AI_KITE_PINNED_STREAK]
	var/kept_on_target = controller.current_behaviors[GET_AI_BEHAVIOR(/datum/ai_behavior/hostile_melee_attack)]

	controller.CancelActions()
	qdel(controller)
	QDEL_LIST(props)
	qdel(pawn)
	qdel(prey)

	TEST_ASSERT(struck, "Sanity ([situation]): the pawn must have struck in melee")
	TEST_ASSERT(!backed_off, "The pawn must not back off ([situation])")
	TEST_ASSERT(!kite_streak, "A back-off that cannot be made must not feed the kite escalation ([situation])")
	TEST_ASSERT(kept_on_target, "The pawn must stay on its target ([situation])")
