// ===== Уход от взведённых гранат =====

///Взвод через attack_self держащего гранату и бросок под ноги: так её взводит игрок
/proc/ai_hazard_test_arm(obj/item/grenade/grenade, mob/living/carbon/human/thrower)
	thrower.put_in_hands(grenade)
	grenade.attack_self(thrower)
	thrower.dropItemToGround(grenade)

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

///Две гранаты: моб уходит от ближней не в радиус второй - ни свежим выбором,
///ни старым тайлом ухода
/datum/unit_test/ai_hazard_avoidance_two_grenades/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y + 2, origin.z))
	var/mob/living/carbon/human/thrower = allocate(/mob/living/carbon/human, locate(origin.x + 1, origin.y + 2, origin.z))
	var/datum/ai_controller/unit_test_hunter/controller = new(pawn)
	var/datum/ai_planning_subtree/hazard_avoidance/dodger = GLOB.ai_subtrees[/datum/ai_planning_subtree/hazard_avoidance]
	var/list/noticed = list()
	controller.blackboard[BB_AI_HAZARD_NOTICED] = noticed
	var/obj/item/grenade/near_grenade = allocate(/obj/item/grenade)
	near_grenade.ex_light = 1
	near_grenade.det_time = 30 SECONDS
	ai_hazard_test_arm(near_grenade, thrower)
	noticed[REF(near_grenade)] = world.time
	var/near_radius = near_grenade.ai_hazard_radius() + AI_HAZARD_MARGIN
	dodger.SelectBehaviors(controller, 0.5)
	var/turf/first_escape = controller.blackboard[BB_AI_HAZARD_TILE]
	TEST_ASSERT_NOTNULL(first_escape, "Sanity: the pawn must run from the near grenade")

	var/turf/far_turf = locate(origin.x + 5, origin.y + 2, origin.z)
	thrower.forceMove(far_turf)
	var/obj/item/grenade/far_grenade = allocate(/obj/item/grenade)
	far_grenade.ex_light = 1
	far_grenade.det_time = 40 SECONDS
	ai_hazard_test_arm(far_grenade, thrower)
	thrower.forceMove(locate(origin.x - 1, origin.y - 1, origin.z))
	noticed = controller.blackboard[BB_AI_HAZARD_NOTICED]
	noticed[REF(far_grenade)] = world.time
	var/far_radius = far_grenade.ai_hazard_radius() + AI_HAZARD_MARGIN
	TEST_ASSERT(get_dist(pawn, far_turf) > far_radius, "Sanity: the pawn stands outside the far grenade's blast")
	TEST_ASSERT(get_dist(first_escape, far_turf) <= far_radius, "Sanity: the old escape tile lies in the far grenade's blast")

	controller.CancelActions()
	dodger.SelectBehaviors(controller, 0.5)
	var/turf/escape = controller.blackboard[BB_AI_HAZARD_TILE]
	TEST_ASSERT_NOTNULL(escape, "The pawn must still run from the near grenade")
	TEST_ASSERT(get_dist(escape, near_grenade) > near_radius && get_dist(escape, far_turf) > far_radius, "A stored escape tile inside another blast must be replaced")

	controller.CancelActions()
	controller.clear_blackboard_key(BB_AI_HAZARD_TILE)
	dodger.SelectBehaviors(controller, 0.5)
	escape = controller.blackboard[BB_AI_HAZARD_TILE]
	TEST_ASSERT_NOTNULL(escape, "A fresh pick must find a way out")
	TEST_ASSERT(get_dist(escape, near_grenade) > near_radius && get_dist(escape, far_turf) > far_radius, "A fresh escape tile must lie outside every noticed blast")

	controller.CancelActions()
	qdel(near_grenade)
	qdel(far_grenade)
	qdel(controller)

/datum/ai_controller/unit_test_hunter/hazard
	planning_subtrees = list(
		/datum/ai_planning_subtree/hazard_avoidance,
		/datum/ai_planning_subtree/ranged_skirmish,
		/datum/ai_planning_subtree/hostile_melee/melee_only,
	)

///Взведённая граната лежит у ног бросившего, моб уже отреагировал на неё
/proc/ai_hazard_test_live_grenade(mob/living/carbon/human/thrower, datum/ai_controller/controller)
	var/obj/item/grenade/grenade = new(get_turf(thrower))
	grenade.ex_light = 1
	grenade.det_time = 30 SECONDS
	ai_hazard_test_arm(grenade, thrower)
	var/list/noticed = list()
	noticed[REF(grenade)] = world.time
	controller.blackboard[BB_AI_HAZARD_NOTICED] = noticed
	return grenade

///Реестр знает только гранаты, которые ранят мобов: флешка, дым и уборка - нет
/datum/unit_test/ai_hazard_avoidance_only_harmful/Run()
	var/mob/living/carbon/human/thrower = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/obj/item/grenade/flashbang/flashbang = allocate(/obj/item/grenade/flashbang)
	var/obj/item/grenade/smokebomb/smoke = allocate(/obj/item/grenade/smokebomb)
	var/obj/item/grenade/chem_grenade/cleaner/cleaner = allocate(/obj/item/grenade/chem_grenade/cleaner)
	var/obj/item/grenade/chem_grenade/facid/acid = allocate(/obj/item/grenade/chem_grenade/facid)
	var/obj/item/grenade/frag/frag = allocate(/obj/item/grenade/frag)
	var/obj/item/grenade/stingbang/shred/shredbang = allocate(/obj/item/grenade/stingbang/shred)
	TEST_ASSERT_EQUAL(flashbang.ai_hazard_radius(), 0, "Rubber stingballs of a flashbang do not hurt mobs")
	TEST_ASSERT_EQUAL(smoke.ai_hazard_radius(), 0, "Smoke does not hurt mobs")
	TEST_ASSERT_EQUAL(cleaner.ai_hazard_radius(), 0, "Cleaning foam does not hurt mobs")
	TEST_ASSERT(acid.ai_hazard_radius() > 0, "Acid foam hurts mobs")
	TEST_ASSERT(frag.ai_hazard_radius() >= frag.shrapnel_radius, "Real shrapnel hurts within its radius")
	TEST_ASSERT(shredbang.ai_hazard_radius() > 0, "Shredding pellets hurt mobs")
	flashbang.det_time = 30 SECONDS
	ai_hazard_test_arm(flashbang, thrower)
	TEST_ASSERT(flashbang.active, "Sanity: the flashbang is armed")
	TEST_ASSERT(isnull(GLOB.ai_hazards.detonate_at[flashbang]), "A harmless grenade must stay out of the registry")

///Граната в руке не видна: игрок с взведённой гранатой в кулаке стаю не расталкивает
/datum/unit_test/ai_hazard_avoidance_ignores_held/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 1, origin.z))
	var/mob/living/carbon/human/thrower = allocate(/mob/living/carbon/human, origin)
	var/datum/ai_controller/unit_test_hunter/controller = new(pawn)
	var/obj/item/grenade/grenade = allocate(/obj/item/grenade)
	grenade.ex_light = 1
	grenade.det_time = 30 SECONDS
	thrower.put_in_hands(grenade)
	grenade.attack_self(thrower)
	TEST_ASSERT(GLOB.ai_hazards.detonate_at[grenade], "Sanity: the armed grenade is registered")
	var/datum/ai_planning_subtree/hazard_avoidance/dodger = GLOB.ai_subtrees[/datum/ai_planning_subtree/hazard_avoidance]
	dodger.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_NULL(controller.blackboard[BB_AI_HAZARD_NOTICED], "A grenade in a hand must not be noticed")
	thrower.dropItemToGround(grenade)
	dodger.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_NOTNULL(controller.blackboard[BB_AI_HAZARD_NOTICED], "A dropped grenade is noticed")
	qdel(grenade)
	qdel(controller)

///За радиусом бой не стоит: цель тоже за радиусом - мили бьёт как обычно, цель
///внутри вплотную - бьёт с места, стрелок стреляет из-за радиуса
/datum/unit_test/ai_hazard_avoidance_fights_outside/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/carbon/human/thrower = allocate(/mob/living/carbon/human, origin)
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 3, origin.y + 1, origin.z))
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(origin.x + 3, origin.y + 2, origin.z))
	var/datum/ai_controller/unit_test_hunter/hazard/controller = new(pawn)
	var/obj/item/grenade/grenade = ai_hazard_test_live_grenade(thrower, controller)
	var/danger_radius = grenade.ai_hazard_radius() + AI_HAZARD_MARGIN
	TEST_ASSERT(get_dist(pawn, grenade) > danger_radius && get_dist(prey, grenade) > danger_radius, "Sanity: both stand outside the blast")
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, prey)
	controller.SelectBehaviors(0.5)
	TEST_ASSERT(controller.current_behaviors[GET_AI_BEHAVIOR(/datum/ai_behavior/hostile_melee_attack)], "Outside the blast the pawn must keep hitting its target")
	controller.CancelActions()

	prey.forceMove(locate(origin.x + 2, origin.y + 1, origin.z))
	TEST_ASSERT(get_dist(prey, grenade) <= danger_radius, "Sanity: the prey stands inside the blast")
	controller.SelectBehaviors(0.5)
	TEST_ASSERT(controller.current_behaviors[GET_AI_BEHAVIOR(/datum/ai_behavior/hostile_melee_attack/stationary)], "A target inside the blast is hit from where the pawn stands")
	TEST_ASSERT(!controller.current_behaviors[GET_AI_BEHAVIOR(/datum/ai_behavior/hostile_melee_attack)], "The pawn must not step into the blast after its target")
	controller.CancelActions()

	pawn.ranged = TRUE
	pawn.projectiletype = /obj/item/projectile/beam/laser
	pawn.forceMove(locate(origin.x + 3, origin.y + 3, origin.z))
	prey.forceMove(locate(origin.x + 1, origin.y + 1, origin.z))
	controller.SelectBehaviors(0.5)
	TEST_ASSERT(controller.current_behaviors[GET_AI_BEHAVIOR(/datum/ai_behavior/ranged_skirmish)], "A shooter outside the blast fires at a target inside it")
	TEST_ASSERT(!controller.current_behaviors[GET_AI_BEHAVIOR(/datum/ai_behavior/reposition_for_shot)], "The shooter must not reposition into the blast")
	controller.CancelActions()
	qdel(grenade)
	qdel(controller)

///Цель за радиусом по ту сторону гранаты: прямая к ней идёт сквозь взрыв - мили
///ждёт за радиусом, а не идёт напролом
/datum/unit_test/ai_hazard_avoidance_no_path_through_blast/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/carbon/human/thrower = allocate(/mob/living/carbon/human, locate(origin.x + 2, origin.y + 2, origin.z))
	var/mob/living/simple_animal/hostile/pawn = allocate(/mob/living/simple_animal/hostile, locate(origin.x - 1, origin.y + 2, origin.z))
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(origin.x + 5, origin.y + 2, origin.z))
	var/datum/ai_controller/unit_test_hunter/hazard/controller = new(pawn)
	var/obj/item/grenade/grenade = ai_hazard_test_live_grenade(thrower, controller)
	var/danger_radius = grenade.ai_hazard_radius() + AI_HAZARD_MARGIN
	TEST_ASSERT(get_dist(pawn, grenade) == danger_radius + 1 && get_dist(prey, grenade) == danger_radius + 1, "Sanity: both stand just outside the blast on opposite sides")
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, prey)
	controller.SelectBehaviors(0.5)
	TEST_ASSERT(!controller.current_behaviors[GET_AI_BEHAVIOR(/datum/ai_behavior/hostile_melee_attack)], "The pawn must not walk to its target through the blast")
	controller.CancelActions()

	prey.forceMove(locate(origin.x - 1, origin.y - 1, origin.z))
	controller.SelectBehaviors(0.5)
	TEST_ASSERT(controller.current_behaviors[GET_AI_BEHAVIOR(/datum/ai_behavior/hostile_melee_attack)], "Sanity: a target on a clear side is chased as usual")
	controller.CancelActions()
	qdel(grenade)
	qdel(controller)

/mob/living/simple_animal/hostile/unit_test_hazard_mute
	mob_biotypes = MOB_ORGANIC|MOB_HUMANOID
	var/emotes = 0

/mob/living/simple_animal/hostile/unit_test_hazard_mute/emote(act, m_type, message, intentional, message_override)
	emotes++

/mob/living/simple_animal/hostile/syndicate/unit_test_hazard_talker
	var/emotes = 0

/mob/living/simple_animal/hostile/syndicate/unit_test_hazard_talker/emote(act, m_type, message, intentional, message_override)
	emotes++

///Гуманоид, заметив гранату, предупреждает своих, и свой рядом за углом узнаёт о ней
///без своей LOS; вслух кричат только говорящие, зверь не предупреждает, одна граната -
///одно предупреждение
/datum/unit_test/ai_hazard_avoidance_shout/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/carbon/human/thrower = allocate(/mob/living/carbon/human, origin)
	var/mob/living/simple_animal/hostile/beast = allocate(/mob/living/simple_animal/hostile, locate(origin.x, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/unit_test_hazard_mute/trooper = allocate(/mob/living/simple_animal/hostile/unit_test_hazard_mute, locate(origin.x + 1, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/syndicate/unit_test_hazard_talker/talker = allocate(/mob/living/simple_animal/hostile/syndicate/unit_test_hazard_talker, locate(origin.x + 1, origin.y + 2, origin.z))
	var/mob/living/simple_animal/hostile/hidden = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y, origin.z))
	allocate(/obj/effect/ai_unit_test_opaque_blocker, locate(origin.x + 1, origin.y, origin.z))
	beast.mob_biotypes &= ~MOB_HUMANOID
	var/datum/ai_controller/unit_test_hunter/hazard/talker_controller = new(talker)
	var/datum/ai_controller/unit_test_hunter/hazard/beast_controller = new(beast)
	var/datum/ai_controller/unit_test_hunter/hazard/trooper_controller = new(trooper)
	var/datum/ai_controller/unit_test_hunter/hazard/hidden_controller = new(hidden)
	var/obj/item/grenade/grenade = allocate(/obj/item/grenade)
	grenade.ex_light = 1
	grenade.det_time = 30 SECONDS
	ai_hazard_test_arm(grenade, thrower)
	TEST_ASSERT(!can_see(hidden, get_turf(grenade), 7), "Sanity: the hidden ally cannot see the grenade")
	var/datum/ai_planning_subtree/hazard_avoidance/dodger = GLOB.ai_subtrees[/datum/ai_planning_subtree/hazard_avoidance]

	dodger.SelectBehaviors(beast_controller, 0.5)
	TEST_ASSERT(!GLOB.ai_hazards.shouted[grenade], "A beast does not shout")
	TEST_ASSERT_NULL(hidden_controller.blackboard[BB_AI_HAZARD_NOTICED], "Without a shout the hidden ally knows nothing")

	dodger.SelectBehaviors(trooper_controller, 0.5)
	TEST_ASSERT(GLOB.ai_hazards.shouted[grenade], "A humanoid that spots a grenade warns its pack")
	TEST_ASSERT_EQUAL(trooper.emotes, 0, "A humanoid that cannot talk warns its pack without words")
	var/list/hidden_noticed = hidden_controller.blackboard[BB_AI_HAZARD_NOTICED]
	TEST_ASSERT(hidden_noticed && !isnull(hidden_noticed[REF(grenade)]), "An ally near the shouter learns of the grenade without its own sight")
	TEST_ASSERT_EQUAL(hidden_controller.blackboard[BB_AI_HAZARD_SHOUT_AT], world.time, "Those who heard the shout do not shout again")

	dodger.SelectBehaviors(talker_controller, 0.5)
	TEST_ASSERT_EQUAL(talker.emotes, 0, "A grenade already shouted about must not be shouted about again")

	qdel(grenade)
	TEST_ASSERT(!GLOB.ai_hazards.shouted[grenade], "A deleted grenade leaves the shout list")
	var/obj/item/grenade/second_grenade = allocate(/obj/item/grenade)
	second_grenade.ex_light = 1
	second_grenade.det_time = 30 SECONDS
	ai_hazard_test_arm(second_grenade, thrower)
	dodger.SelectBehaviors(talker_controller, 0.5)
	TEST_ASSERT_EQUAL(talker.emotes, 1, "A talking humanoid shouts the warning out loud")

	qdel(second_grenade)
	qdel(beast_controller)
	qdel(trooper_controller)
	qdel(hidden_controller)
	qdel(talker_controller)
