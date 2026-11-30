// ===== Мораль стаи и зоны смерти (code/datums/ai/pack_morale.dm) =====

///Пометить жертву гибелью от выстрела: обидчик и свежий обстрел
/proc/ai_morale_test_mark_shot(mob/living/victim, atom/shooter)
	victim.ai_controller.set_blackboard_key(BB_AI_LAST_ATTACKER, shooter)
	victim.ai_controller.blackboard[BB_AI_UNDER_FIRE_UNTIL] = world.time + 5 SECONDS

///2 из 3 стаи убиты на глазах - третий уходит в RETREAT от убийцы и после остывания
///возвращается в бой; сразу снова дрогнуть ему не даёт гистерезис
/datum/unit_test/ai_pack_morale_break_and_recover/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/first = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/second = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/survivor = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 2, origin.z))
	var/mob/living/carbon/human/killer = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y + 4, origin.z))
	var/datum/ai_controller/controller = survivor.ai_controller
	TEST_ASSERT(istype(controller, /datum/ai_controller/hostile_adapter), "Sanity: a plain hostile mob gets a hostile adapter controller")
	var/datum/ai_planning_subtree/hostile_fsm/brain = GLOB.ai_subtrees[/datum/ai_planning_subtree/hostile_fsm]
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, killer)
	controller.blackboard[BB_AI_STATE] = AI_STATE_ENGAGE

	ai_morale_test_mark_shot(first, killer)
	first.death()
	TEST_ASSERT(!controller.pack_morale_broken(), "One loss out of three must not break the pack")

	ai_morale_test_mark_shot(second, killer)
	second.death()
	TEST_ASSERT(controller.pack_morale_broken(), "Losing two out of three within the window must break morale")
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_MORALE_THREAT], killer, "The broken mob must remember whom to flee from")

	var/verdict = brain.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_STATE], AI_STATE_RETREAT, "Broken morale must put a healthy mob into RETREAT")
	TEST_ASSERT_EQUAL(verdict, SUBTREE_RETURN_FINISH_PLANNING, "Morale RETREAT must cut combat planning")
	TEST_ASSERT_EQUAL(controller.morale_flee_key(), BB_AI_MORALE_THREAT, "A broken mob must flee from the killer")
	controller.CancelActions()

	controller.blackboard[BB_AI_MORALE_BROKEN_UNTIL] = world.time - 1
	brain.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_STATE], AI_STATE_ENGAGE, "After the cooldown the mob must return to the fight")
	TEST_ASSERT_NULL(controller.blackboard[BB_AI_MORALE_THREAT], "Recovery must drop the killer reference")
	controller.CancelActions()

	controller.note_ally_death(get_turf(first), killer, FALSE, 1)
	controller.note_ally_death(get_turf(first), killer, FALSE, 1)
	TEST_ASSERT(!controller.pack_morale_broken(), "Fresh losses right after recovery must not re-break morale (hysteresis)")

///Одиночка и пара: смерть чужака рядом и потеря единственного напарника мораль не ломают
/datum/unit_test/ai_pack_morale_lone_mob_steady/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/lone = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/stranger = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/stranger_two = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 3, origin.y + 1, origin.z))
	var/mob/living/carbon/human/killer = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y + 4, origin.z))
	stranger.faction = list("ai_morale_test_strangers")
	stranger_two.faction = list("ai_morale_test_strangers")
	var/datum/ai_controller/controller = lone.ai_controller
	ai_morale_test_mark_shot(stranger, killer)
	stranger.death()
	ai_morale_test_mark_shot(stranger_two, killer)
	stranger_two.death()
	TEST_ASSERT(!controller.pack_morale_broken(), "Deaths of another faction must not touch a lone mob")
	TEST_ASSERT_NULL(controller.morale_losses, "A lone mob must not even count foreign deaths")

	var/mob/living/simple_animal/hostile/partner = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 2, origin.z))
	ai_morale_test_mark_shot(partner, killer)
	partner.death()
	TEST_ASSERT(!controller.pack_morale_broken(), "Losing a single partner is not a pack loss")
	TEST_ASSERT_EQUAL(length(controller.morale_losses), 1, "The partner's death must still be counted")

///Бесстрашные по природе и опт-аут профилей не ломаются вовсе
/datum/unit_test/ai_pack_morale_fearless_opt_out/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/first = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/second = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/undead = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 2, origin.z))
	var/mob/living/carbon/human/killer = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y + 4, origin.z))
	undead.mob_biotypes |= MOB_UNDEAD
	var/datum/ai_controller/controller = undead.ai_controller
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, killer)
	controller.blackboard[BB_AI_STATE] = AI_STATE_ENGAGE
	ai_morale_test_mark_shot(first, killer)
	first.death()
	ai_morale_test_mark_shot(second, killer)
	second.death()
	TEST_ASSERT(!controller.pack_morale_broken(), "Undead must not break")
	TEST_ASSERT_NULL(controller.death_zones, "A fearless mob must not learn death zones either")
	var/datum/ai_planning_subtree/hostile_fsm/brain = GLOB.ai_subtrees[/datum/ai_planning_subtree/hostile_fsm]
	brain.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_STATE], AI_STATE_ENGAGE, "A fearless mob must keep fighting")
	controller.CancelActions()

	var/datum/ai_controller/hostile_adapter/boss/boss_profile
	var/datum/ai_controller/hostile_adapter/terror_spider/terror_profile
	var/datum/ai_controller/hostile_adapter/bee/bee_profile
	TEST_ASSERT(!initial(boss_profile.pack_morale), "Bosses must opt out of pack morale")
	TEST_ASSERT(!initial(terror_profile.pack_morale), "Terror spiders must opt out of pack morale")
	TEST_ASSERT(!initial(bee_profile.pack_morale), "Scenario swarms must opt out of pack morale")

///Клетка, где своего убили дальним огнём, штрафуется у стрелка и у мили-подхода;
///смерть в упор зоны не оставляет; зона протухает
/datum/unit_test/ai_pack_morale_death_zone/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/shooter = allocate(/mob/living/simple_animal/hostile, origin)
	shooter.ranged = TRUE
	shooter.projectiletype = /obj/item/projectile/beam/laser
	var/datum/ai_controller/controller = shooter.ai_controller
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(origin.x + 3, origin.y + 2, origin.z))

	var/mob/living/simple_animal/hostile/meleed = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y + 2, origin.z))
	ai_morale_test_mark_shot(meleed, prey)
	meleed.death()
	TEST_ASSERT(!controller.in_death_zone(get_turf(meleed)), "A point-blank kill is not a ranged death zone")

	var/turf/zone_tile = locate(origin.x + 1, origin.y, origin.z)
	var/mob/living/simple_animal/hostile/victim = allocate(/mob/living/simple_animal/hostile, zone_tile)
	ai_morale_test_mark_shot(victim, prey)
	victim.death()
	TEST_ASSERT(controller.in_death_zone(zone_tile), "A ranged kill must mark the tile for nearby allies")
	var/zone_score = ai_score_fire_tile(shooter, zone_tile, prey, list(), 2, 6)
	var/list/zones = controller.death_zones
	var/zone_expires_at = zones[zone_tile]
	zones[zone_tile] = world.time - 1
	var/expired_score = ai_score_fire_tile(shooter, zone_tile, prey, list(), 2, 6)
	TEST_ASSERT_EQUAL(expired_score - zone_score, AI_DEATH_ZONE_FIRE_PENALTY, "A death zone must cost the fire tile its penalty")
	TEST_ASSERT(!(zone_tile in zones), "An expired zone must be pruned")
	zones[zone_tile] = zone_expires_at

	//мили-подход: свежая зона смерти у цели вытесняет выбранную клетку
	var/datum/ai_planning_subtree/tactical_approach/approach = GLOB.ai_subtrees[/datum/ai_planning_subtree/tactical_approach]
	var/turf/preferred = approach.pick_approach_tile(controller, shooter, prey, TRUE)
	TEST_ASSERT_NOTNULL(preferred, "Sanity: there must be a free approach tile")
	controller.remember_death_zone(preferred)
	var/turf/avoided = approach.pick_approach_tile(controller, shooter, prey, TRUE)
	TEST_ASSERT_NOTNULL(avoided, "An alternative approach tile must exist")
	TEST_ASSERT(avoided != preferred, "The approach must skip the tile where an ally was just shot")

	TEST_ASSERT(controller.in_death_zone(zone_tile), "Sanity: the restored zone is live again")

///Запись о гибели не держит ни убитого, ни убийцу: удалённый убийца снимается с
///блэкборда, а убитый в нём не появляется вовсе
/datum/unit_test/ai_pack_morale_no_dangling_refs/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/first = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/second = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/survivor = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 2, origin.z))
	var/mob/living/carbon/human/killer = new(locate(origin.x + 4, origin.y + 4, origin.z))
	var/datum/ai_controller/controller = survivor.ai_controller
	ai_morale_test_mark_shot(first, killer)
	first.death()
	ai_morale_test_mark_shot(second, killer)
	second.death()
	TEST_ASSERT(controller.pack_morale_broken(), "Sanity: morale must break")
	TEST_ASSERT_NULL(first.ai_controller.blackboard[BB_AI_MORALE_THREAT], "A corpse must not keep a morale threat")
	for(var/key in controller.blackboard)
		var/value = controller.blackboard[key]
		TEST_ASSERT(value != first && value != second, "Blackboard [key] must not reference a dead ally")
		if(islist(value))
			var/list/value_list = value
			TEST_ASSERT(!(first in value_list) && !(second in value_list), "Blackboard list [key] must not reference a dead ally")
	qdel(killer)
	TEST_ASSERT_NULL(controller.blackboard[BB_AI_MORALE_THREAT], "A deleted killer must leave the blackboard")
	for(var/key in controller.blackboard)
		var/value = controller.blackboard[key]
		if(islist(value))
			var/list/value_list = value
			TEST_ASSERT(!(killer in value_list), "Blackboard list [key] must not hold the deleted killer")
