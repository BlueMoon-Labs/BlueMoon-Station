// ===== Уход от взведённых гранат =====

///Взвод через attack_self держащего гранату: так её взводит игрок
/proc/ai_hazard_test_arm(obj/item/grenade/grenade, mob/living/carbon/human/thrower)
	thrower.put_in_hands(grenade)
	grenade.attack_self(thrower)

///Моб в радиусе видит гранату, выжидает реакцию, уходит за радиус и пережидает там;
///после удаления гранаты ключи блэкборда и реестр чистятся
/datum/unit_test/ai_hazard_avoidance_flees/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/turf/pawn_turf = locate(origin.x + 1, origin.y + 1, origin.z)
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, pawn_turf)
	var/mob/living/carbon/human/thrower = allocate(/mob/living/carbon/human, origin)
	var/datum/ai_controller/unit_test_hunter/controller = new(pawn)
	var/obj/item/grenade/grenade = allocate(/obj/item/grenade)
	grenade.ex_light = 1
	grenade.det_time = 30 SECONDS
	ai_hazard_test_arm(grenade, thrower)
	TEST_ASSERT(grenade.active, "Sanity: attack_self must arm the grenade")
	TEST_ASSERT(GLOB.ai_hazards.detonate_at[grenade] > world.time, "An armed grenade must be registered with its detonation time")
	var/danger_radius = grenade.ai_hazard_radius() + AI_HAZARD_MARGIN
	TEST_ASSERT(get_dist(pawn_turf, origin) <= danger_radius, "Sanity: the pawn starts inside the blast radius")

	var/datum/ai_planning_subtree/hazard_avoidance/dodger = GLOB.ai_subtrees[/datum/ai_planning_subtree/hazard_avoidance]
	var/datum/ai_behavior/retreat = GET_AI_BEHAVIOR(/datum/ai_behavior/hold_covering_position/hazard_retreat)
	var/verdict = dodger.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_NOTEQUAL(verdict, SUBTREE_RETURN_FINISH_PLANNING, "The pawn must not bolt before its reaction delay")
	var/list/noticed = controller.blackboard[BB_AI_HAZARD_NOTICED]
	TEST_ASSERT_EQUAL(length(noticed), 1, "A visible grenade in the blast radius must be noticed")

	noticed[REF(grenade)] = world.time
	verdict = dodger.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_EQUAL(verdict, SUBTREE_RETURN_FINISH_PLANNING, "Escaping a grenade must preempt the rest of the plan")
	TEST_ASSERT(controller.current_behaviors[retreat], "The pawn must run from the grenade")
	var/turf/escape = controller.current_movement_target
	TEST_ASSERT(isturf(escape), "The retreat must target a tile")
	TEST_ASSERT(get_dist(escape, origin) > danger_radius, "The escape tile must lie outside the blast radius")

	controller.CancelActions()
	pawn.forceMove(escape)
	verdict = dodger.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_EQUAL(verdict, SUBTREE_RETURN_FINISH_PLANNING, "Out of the radius the pawn waits for the blast instead of walking back in")
	TEST_ASSERT_NULL(controller.blackboard[BB_AI_HAZARD_TILE], "Safe outside the radius, the escape tile is released")
	TEST_ASSERT(!controller.current_behaviors[retreat], "Safe outside the radius, the pawn does not run further")

	qdel(grenade)
	TEST_ASSERT(isnull(GLOB.ai_hazards.detonate_at[grenade]), "A deleted grenade must leave the registry")
	verdict = dodger.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_NOTEQUAL(verdict, SUBTREE_RETURN_FINISH_PLANNING, "With the grenade gone the pawn goes back to its fight")
	TEST_ASSERT_NULL(controller.blackboard[BB_AI_HAZARD_NOTICED], "Noticed grenades must be forgotten once deleted")

	qdel(controller)

///Граната дальше радиуса или за непрозрачной преградой не замечается
/datum/unit_test/ai_hazard_avoidance_ignores_far_or_hidden/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/carbon/human/thrower = allocate(/mob/living/carbon/human, origin)
	var/mob/living/simple_animal/hostile/far_pawn = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 4, origin.y + 4, origin.z))
	var/mob/living/simple_animal/hostile/hidden_pawn = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y, origin.z))
	allocate(/obj/effect/ai_unit_test_opaque_blocker, locate(origin.x + 1, origin.y, origin.z))
	var/datum/ai_controller/unit_test_hunter/far_controller = new(far_pawn)
	var/datum/ai_controller/unit_test_hunter/hidden_controller = new(hidden_pawn)
	var/obj/item/grenade/grenade = allocate(/obj/item/grenade)
	grenade.ex_light = 1
	grenade.det_time = 30 SECONDS
	ai_hazard_test_arm(grenade, thrower)
	var/danger_radius = grenade.ai_hazard_radius() + AI_HAZARD_MARGIN
	TEST_ASSERT(get_dist(far_pawn, origin) > danger_radius, "Sanity: the far pawn stands outside the blast radius")
	TEST_ASSERT(get_dist(hidden_pawn, origin) <= danger_radius, "Sanity: the hidden pawn stands inside the blast radius")

	var/datum/ai_planning_subtree/hazard_avoidance/dodger = GLOB.ai_subtrees[/datum/ai_planning_subtree/hazard_avoidance]
	TEST_ASSERT_NOTEQUAL(dodger.SelectBehaviors(far_controller, 0.5), SUBTREE_RETURN_FINISH_PLANNING, "A grenade out of range must not change the plan")
	TEST_ASSERT_NULL(far_controller.blackboard[BB_AI_HAZARD_NOTICED], "A grenade out of range must not be noticed")
	TEST_ASSERT_NOTEQUAL(dodger.SelectBehaviors(hidden_controller, 0.5), SUBTREE_RETURN_FINISH_PLANNING, "A grenade behind cover must not change the plan")
	TEST_ASSERT_NULL(hidden_controller.blackboard[BB_AI_HAZARD_NOTICED], "A grenade behind an opaque blocker must not be noticed")

	qdel(grenade)
	qdel(far_controller)
	qdel(hidden_controller)

///Не успеть выбежать до взрыва - не дёргаться
/datum/unit_test/ai_hazard_avoidance_no_futile_run/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 1, origin.z))
	var/mob/living/carbon/human/thrower = allocate(/mob/living/carbon/human, origin)
	var/datum/ai_controller/unit_test_hunter/controller = new(pawn)
	controller.movement_delay = 20 SECONDS
	var/obj/item/grenade/grenade = allocate(/obj/item/grenade)
	grenade.ex_light = 1
	grenade.det_time = 30 SECONDS
	ai_hazard_test_arm(grenade, thrower)

	var/datum/ai_planning_subtree/hazard_avoidance/dodger = GLOB.ai_subtrees[/datum/ai_planning_subtree/hazard_avoidance]
	dodger.SelectBehaviors(controller, 0.5)
	var/list/noticed = controller.blackboard[BB_AI_HAZARD_NOTICED]
	TEST_ASSERT_EQUAL(length(noticed), 1, "Sanity: the grenade is noticed")
	noticed[REF(grenade)] = world.time
	TEST_ASSERT_NOTEQUAL(dodger.SelectBehaviors(controller, 0.5), SUBTREE_RETURN_FINISH_PLANNING, "A run that cannot beat the fuse must not be started")
	TEST_ASSERT(!controller.current_behaviors[GET_AI_BEHAVIOR(/datum/ai_behavior/hold_covering_position/hazard_retreat)], "A pawn too slow to escape keeps fighting")

	qdel(grenade)
	qdel(controller)
