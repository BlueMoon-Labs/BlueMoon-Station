// ===== Тактика боссов =====
//
// Полоса дистанции легиона, флаги записей таблицы атак, отказ от способностей
// по беспомощной цели и от трупа, пока рядом живой враг.

///Легион держит дистанцию: жертва в двух клетках - шаг назад, а не мили.
///Рывок обнуляет retreat_distance - тогда план идёт в мили.
/datum/unit_test/ai_boss_legion_keeps_distance/Run()
	var/turf/mid_west = locate(run_loc_floor_bottom_left.x + 1, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	var/mob/living/simple_animal/hostile/megafauna/legion/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/legion, mid_west)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(mid_west.x + 2, mid_west.y, mid_west.z))
	var/datum/ai_controller/hostile_adapter/boss/controller = boss_mob.ai_controller
	TEST_ASSERT(istype(controller), "Sanity: legion must be on the boss profile")
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, prey)
	controller.blackboard[BB_AI_STATE] = AI_STATE_ENGAGE
	boss_mob.ranged_cooldown = world.time + 1 MINUTES

	var/datum/ai_behavior/melee = GET_AI_BEHAVIOR(/datum/ai_behavior/hostile_melee_attack)
	var/datum/ai_behavior/backstep = GET_AI_BEHAVIOR(/datum/ai_behavior/step_away)
	controller.SelectBehaviors(0.5)
	TEST_ASSERT(controller.planned_behaviors[backstep], "A prey two tiles away must make the legion step back")
	TEST_ASSERT(!controller.planned_behaviors[melee], "The legion must not walk into melee while its distance band is active")
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_MIN_DISTANCE], boss_mob.retreat_distance, "The band must come from the live retreat_distance")
	controller.CancelActions()

	//рывок: полоса снята, но мувер стоит - легион крутится, бросается и кусает только рядом
	boss_mob.target = prey
	boss_mob.charge_target()
	controller.SelectBehaviors(0.5)
	TEST_ASSERT(!controller.planned_behaviors[backstep], "A charging legion must not back off")
	TEST_ASSERT(controller.planned_behaviors[melee], "A charging legion bites whoever ends up next to it")
	TEST_ASSERT(!boss_mob.can_ai_controller_move(), "A charging legion must not walk: the spin and throw are its vulnerable window")
	controller.CancelActions()

///Зажатый вплотную босс с полосой бьёт в упор и прорывается, а легаси-OpenFire
///в обход колоды способностей не зовёт
/datum/unit_test/ai_boss_pinned_breaks_away/Run()
	var/mob/living/simple_animal/hostile/megafauna/legion/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/legion, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, EAST))
	var/datum/ai_controller/hostile_adapter/boss/controller = boss_mob.ai_controller
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, prey)
	boss_mob.ranged_cooldown = 0
	boss_mob.recovery_time = 0

	var/datum/ai_planning_subtree/hostile_melee/boss/melee_subtree = GLOB.ai_subtrees[/datum/ai_planning_subtree/hostile_melee/boss]
	melee_subtree.SelectBehaviors(controller, 0.5)
	TEST_ASSERT(!controller.planned_behaviors[GET_AI_BEHAVIOR(/datum/ai_behavior/hostile_melee_attack)], "The boss melee subtree must stay out while the band is active")

	var/datum/ai_planning_subtree/hostile_break_away/boss/breaker = GLOB.ai_subtrees[/datum/ai_planning_subtree/hostile_break_away/boss]
	var/verdict = breaker.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_EQUAL(verdict, SUBTREE_RETURN_FINISH_PLANNING, "A pinned boss must finish planning on the break-away")
	var/datum/ai_behavior/point_blank_shot/boss/blaster = GET_AI_BEHAVIOR(/datum/ai_behavior/point_blank_shot/boss)
	TEST_ASSERT(controller.planned_behaviors[blaster], "A pinned boss must fight back point-blank")

	var/result = blaster.perform(0.5, controller, BB_AI_CURRENT_TARGET)
	TEST_ASSERT(result & AI_BEHAVIOR_SUCCEEDED, "The point-blank strike must land")
	TEST_ASSERT(boss_mob.ranged_cooldown <= world.time, "A table boss must not fire the legacy OpenFire past its ability deck")
	TEST_ASSERT(prey.getBruteLoss() > 0, "The point-blank strike must be a real melee hit")
	controller.CancelActions()

///Флаги записей: без флагов счёт прежний; AOE ценит толпу, GAP_CLOSER - уходящую
///цель, POINT_BLANK работает только рядом, NEEDS_LANE - по открытой линии
/datum/unit_test/ai_boss_attack_flags/Run()
	var/mob/living/simple_animal/hostile/megafauna/legion/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/legion, run_loc_floor_bottom_left)
	var/turf/near_turf = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z)
	var/turf/far_turf = locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, near_turf)
	var/datum/ai_controller/hostile_adapter/boss/controller = boss_mob.ai_controller

	var/datum/boss_attack/plain = new("plain", null, 1 SECONDS, 10)
	var/datum/boss_attack/aoe = new("aoe", null, 1 SECONDS, 10, null, null, null, null, null, BOSS_ATTACK_AOE)
	var/datum/boss_attack/gap = new("gap", null, 1 SECONDS, 10, null, null, null, null, null, BOSS_ATTACK_GAP_CLOSER)
	var/datum/boss_attack/point_blank = new("point blank", null, 1 SECONDS, 10, null, null, null, null, null, BOSS_ATTACK_POINT_BLANK)
	var/datum/boss_attack/lane = new("lane", null, 1 SECONDS, 10, null, null, null, null, null, BOSS_ATTACK_NEEDS_LANE)

	TEST_ASSERT_EQUAL(aoe.score(boss_mob, prey), 10, "An AoE against a lone target must keep its plain weight")
	allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 1, run_loc_floor_bottom_left.y + 1, run_loc_floor_bottom_left.z))
	allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z))
	controller.blackboard[BB_AI_THREAT_CACHE_AT] = null
	TEST_ASSERT_EQUAL(aoe.score(boss_mob, prey), 10 + 2 * AI_BOSS_AOE_BONUS_PER_ENEMY, "An AoE must gain for every extra live enemy nearby")
	TEST_ASSERT_EQUAL(plain.score(boss_mob, prey), 10, "An unflagged entry must keep its plain weight")

	var/datum/ai_planning_subtree/boss_ability_selection/selector = GLOB.ai_subtrees[/datum/ai_planning_subtree/boss_ability_selection]
	selector.track_target_motion(controller, boss_mob, prey)
	TEST_ASSERT_EQUAL(gap.score(boss_mob, prey), 10, "A gap closer must not gain against a standing close target")
	prey.forceMove(far_turf)
	selector.track_target_motion(controller, boss_mob, prey)
	TEST_ASSERT_EQUAL(gap.score(boss_mob, prey), 10 + AI_BOSS_GAP_CLOSER_BONUS, "A gap closer must gain against a retreating target")
	TEST_ASSERT_EQUAL(plain.score(boss_mob, prey), 10, "An unflagged entry must ignore the target's motion")
	prey.forceMove(near_turf)
	selector.track_target_motion(controller, boss_mob, prey)
	TEST_ASSERT_EQUAL(gap.score(boss_mob, prey), 10, "A gap closer must lose the bonus once the target closes in")

	prey.forceMove(far_turf)
	TEST_ASSERT(!point_blank.is_available(boss_mob, prey), "A point-blank entry must be unavailable three tiles away")
	prey.forceMove(get_step(run_loc_floor_bottom_left, EAST))
	TEST_ASSERT(point_blank.is_available(boss_mob, prey), "A point-blank entry must be available next to the boss")
	TEST_ASSERT_EQUAL(point_blank.score(boss_mob, prey), 10 + AI_BOSS_POINT_BLANK_BONUS, "A point-blank entry must gain against an adjacent target")

	prey.forceMove(far_turf)
	TEST_ASSERT(lane.is_available(boss_mob, prey), "A lane entry must be available over an open line")
	var/obj/effect/ai_unit_test_opaque_blocker/blocker = allocate(/obj/effect/ai_unit_test_opaque_blocker, near_turf)
	TEST_ASSERT(!lane.is_available(boss_mob, prey), "A lane entry must be unavailable behind an opaque blocker")
	TEST_ASSERT(plain.is_available(boss_mob, prey), "An unflagged entry must ignore the lane")
	qdel(blocker)

	prey.death()
	TEST_ASSERT(!aoe.is_available(boss_mob, prey), "An AoE must not be wasted on a corpse")
	TEST_ASSERT(!lane.is_available(boss_mob, prey), "A projectile must not be wasted on a corpse")
	TEST_ASSERT(plain.is_available(boss_mob, prey), "An unflagged entry must keep the old corpse rules")

///Селектор не тратит способность на беспомощную цель, пока рядом живой враг
/datum/unit_test/ai_boss_selector_skips_helpless/Run()
	var/mob/living/simple_animal/hostile/megafauna/legion/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/legion, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	var/mob/living/carbon/human/fighter = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 1, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z))
	var/datum/ai_controller/hostile_adapter/boss/controller = boss_mob.ai_controller
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, prey)
	boss_mob.ranged_cooldown = 0
	prey.death()

	var/datum/ai_planning_subtree/boss_ability_selection/selector = GLOB.ai_subtrees[/datum/ai_planning_subtree/boss_ability_selection]
	selector.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_NULL(controller.blackboard[BB_AI_BOSS_CHOSEN_ATTACK], "A corpse must not draw an ability while a live enemy stands nearby")

	qdel(fighter)
	controller.blackboard[BB_AI_THREAT_CACHE_AT] = null
	selector.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_NOTNULL(controller.blackboard[BB_AI_BOSS_CHOSEN_ATTACK], "With nobody else around the old ability rules must apply")
	controller.CancelActions()

///Скорер босса бросает труп ради живого обидчика; без живых врагов труп
///снова законная цель
/datum/unit_test/ai_boss_scorer_drops_corpse/Run()
	var/mob/living/simple_animal/hostile/megafauna/legion/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/legion, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/corpse = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, EAST))
	var/mob/living/carbon/human/attacker = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z))
	var/datum/ai_controller/hostile_adapter/boss/controller = boss_mob.ai_controller
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_TARGET_SCORER], /datum/target_scorer/boss, "A scavenging boss must use the boss scorer")
	boss_mob.add_enemy(corpse)
	boss_mob.add_enemy(attacker)
	corpse.death()
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, corpse)

	var/datum/ai_behavior/find_potential_targets/finder = GET_AI_BEHAVIOR(/datum/ai_behavior/find_potential_targets)
	controller.blackboard[BB_AI_TARGET_REFRESH_AT] = 0
	finder.perform(0.5, controller, BB_AI_CURRENT_TARGET, BB_AI_TARGETING_STRATEGY, BB_AI_TARGET_HIDING_LOCATION)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_CURRENT_TARGET], attacker, "The boss must leave a corpse for a live enemy")
	TEST_ASSERT(!COOLDOWN_FINISHED(controller, boss_corpse_shun_emote), "Turning from the corpse to the living must be announced")

	qdel(attacker)
	controller.blackboard[BB_AI_THREAT_CACHE_AT] = null
	controller.blackboard[BB_AI_TARGET_REFRESH_AT] = 0
	controller.blackboard[BB_AI_ROUTE_RETRY_AT] = null
	finder.perform(0.5, controller, BB_AI_CURRENT_TARGET, BB_AI_TARGETING_STRATEGY, BB_AI_TARGET_HIDING_LOCATION)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_CURRENT_TARGET], corpse, "After the fight the corpse must be a valid target again")

///Эмоут «бросает тело» - только про тело рядом: цель снята, тело далеко, новая
///живая цель эмоута не даёт
/datum/unit_test/ai_boss_corpse_shun_needs_body_near/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/megafauna/legion/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/legion, origin)
	var/mob/living/carbon/human/corpse = allocate(/mob/living/carbon/human, get_step(origin, EAST))
	var/mob/living/carbon/human/fresh = allocate(/mob/living/carbon/human, locate(origin.x + 1, origin.y + 2, origin.z))
	var/datum/ai_controller/hostile_adapter/boss/controller = boss_mob.ai_controller
	corpse.death()
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, corpse)
	controller.clear_blackboard_key(BB_AI_CURRENT_TARGET)
	controller.blackboard[BB_AI_AGGRO_RANGE] = 2
	corpse.forceMove(locate(origin.x + 4, origin.y + 4, origin.z))
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, fresh)
	TEST_ASSERT(COOLDOWN_FINISHED(controller, boss_corpse_shun_emote), "A boss must not announce leaving a body that lies out of its sight")

	controller.clear_blackboard_key(BB_AI_CURRENT_TARGET)
	corpse.forceMove(get_step(origin, EAST))
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, corpse)
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, fresh)
	TEST_ASSERT(!COOLDOWN_FINISHED(controller, boss_corpse_shun_emote), "Sanity: leaving a body at its feet is announced")

///Тело игрока без клиента - беспомощная цель: способность не тратится,
///скорер уводит босса к тому, кто дерётся
/datum/unit_test/ai_boss_skips_unattended_body/Run()
	var/mob/living/simple_animal/hostile/megafauna/legion/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/legion, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/sleeper = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, EAST))
	var/mob/living/carbon/human/attacker = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z))
	sleeper.mind_initialize()
	var/datum/ai_controller/hostile_adapter/boss/controller = boss_mob.ai_controller
	boss_mob.add_enemy(sleeper)
	boss_mob.add_enemy(attacker)
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, sleeper)
	boss_mob.ranged_cooldown = 0

	var/datum/ai_planning_subtree/boss_ability_selection/selector = GLOB.ai_subtrees[/datum/ai_planning_subtree/boss_ability_selection]
	selector.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_NULL(controller.blackboard[BB_AI_BOSS_CHOSEN_ATTACK], "A body without a player must not draw an ability while a live enemy stands nearby")
	controller.CancelActions()

	var/datum/ai_behavior/find_potential_targets/finder = GET_AI_BEHAVIOR(/datum/ai_behavior/find_potential_targets)
	controller.blackboard[BB_AI_TARGET_REFRESH_AT] = 0
	finder.perform(0.5, controller, BB_AI_CURRENT_TARGET, BB_AI_TARGETING_STRATEGY, BB_AI_TARGET_HIDING_LOCATION)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_CURRENT_TARGET], attacker, "The boss must leave a body without a player for a live enemy")

///Враг без сознания - не живой враг: способность не бережётся ради него
/datum/unit_test/ai_boss_unconscious_enemy_not_live/Run()
	var/mob/living/simple_animal/hostile/megafauna/legion/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/legion, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	var/mob/living/carbon/human/fighter = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 1, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z))
	var/datum/ai_controller/hostile_adapter/boss/controller = boss_mob.ai_controller
	boss_mob.add_enemy(fighter)
	fighter.set_stat(UNCONSCIOUS)
	prey.death()
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, prey)
	boss_mob.ranged_cooldown = 0
	TEST_ASSERT(!controller.boss_live_enemy_near(prey), "An unconscious enemy must not count as a live one")

	var/datum/ai_planning_subtree/boss_ability_selection/selector = GLOB.ai_subtrees[/datum/ai_planning_subtree/boss_ability_selection]
	selector.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_NOTNULL(controller.blackboard[BB_AI_BOSS_CHOSEN_ATTACK], "An unconscious enemy must not hold the boss's abilities back")
	controller.CancelActions()

///Цель без сознания уступает живому врагу и в скорере, и до каданса пересчёта
/datum/unit_test/ai_boss_rescores_unconscious_target/Run()
	var/mob/living/simple_animal/hostile/megafauna/legion/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/legion, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/sleeper = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, EAST))
	var/mob/living/carbon/human/attacker = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z))
	var/datum/ai_controller/hostile_adapter/boss/controller = boss_mob.ai_controller
	boss_mob.add_enemy(sleeper)
	boss_mob.add_enemy(attacker)
	sleeper.set_stat(UNCONSCIOUS)
	var/datum/ai_behavior/find_potential_targets/finder = GET_AI_BEHAVIOR(/datum/ai_behavior/find_potential_targets)

	controller.blackboard[BB_AI_TARGET_REFRESH_AT] = 0
	controller.blackboard[BB_AI_ROUTE_RETRY_AT] = null
	finder.perform(0.5, controller, BB_AI_CURRENT_TARGET, BB_AI_TARGETING_STRATEGY, BB_AI_TARGET_HIDING_LOCATION)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_CURRENT_TARGET], attacker, "The scorer must put an unconscious body below a live enemy")

	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, sleeper)
	controller.blackboard[BB_AI_TARGET_REFRESH_AT] = world.time + 1 MINUTES
	finder.perform(0.5, controller, BB_AI_CURRENT_TARGET, BB_AI_TARGETING_STRATEGY, BB_AI_TARGET_HIDING_LOCATION)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_CURRENT_TARGET], attacker, "An unconscious target must not hold the boss until the next refresh while a live enemy is near")
