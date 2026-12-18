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

///Свежая зона смерти на закэшированной огневой позиции сразу сбивает её
/datum/unit_test/ai_pack_morale_death_zone_resets_fire_tile/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/shooter = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 1, origin.z))
	shooter.ranged = TRUE
	shooter.projectiletype = /obj/item/projectile/beam/laser
	var/datum/ai_controller/controller = shooter.ai_controller
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y + 3, origin.z))
	var/list/threats = list(prey)
	var/turf/chosen = controller.best_reposition_tile(prey, threats, TRUE, 2, 6)
	TEST_ASSERT_NOTNULL(chosen, "Sanity: the shooter must have a fire tile")
	TEST_ASSERT_EQUAL(controller.best_reposition_tile(prey, threats, TRUE, 2, 6), chosen, "Sanity: an unchanged fight reuses the cached tile")
	controller.remember_death_zone(chosen)
	TEST_ASSERT(controller.best_reposition_tile(prey, threats, TRUE, 2, 6) != chosen, "A fresh death zone on the cached fire tile must move the shooter off it")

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

///Расходные призывы - не потери: хайвлорд, на глазах которого истекли шесть его брудов,
///не дрогнет, и сами бруды друг за друга не пугаются
/datum/unit_test/ai_pack_morale_expendable_brood/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/asteroid/hivelord/hivelord = allocate(/mob/living/simple_animal/hostile/asteroid/hivelord, locate(origin.x + 2, origin.y + 2, origin.z))
	var/datum/ai_controller/controller = hivelord.ai_controller
	TEST_ASSERT(controller?.pack_morale_capable(), "Sanity: a hivelord itself feels pack morale")
	var/list/broods = list()
	for(var/offset_x in 1 to 3)
		broods += allocate(/mob/living/simple_animal/hostile/asteroid/hivelordbrood, locate(origin.x + offset_x, origin.y + 1, origin.z))
		broods += allocate(/mob/living/simple_animal/hostile/asteroid/hivelordbrood/legion, locate(origin.x + offset_x, origin.y + 3, origin.z))
	for(var/mob/living/brood as anything in broods)
		brood.death()
	TEST_ASSERT(!controller.pack_morale_broken(), "Expiring broods must not break their hivelord")
	TEST_ASSERT_NULL(controller.morale_losses, "Expendable summons must not even count as losses")

///Карп заряженного разлома космодракона - призыв, а не стая: мораль ему чужая
/datum/unit_test/ai_pack_morale_rift_carp/Run()
	var/obj/structure/carp_rift/rift = allocate(/obj/structure/carp_rift, run_loc_floor_bottom_left)
	var/mob/living/simple_animal/hostile/carp/wild = allocate(/mob/living/simple_animal/hostile/carp, run_loc_floor_top_right)
	TEST_ASSERT(wild.ai_controller?.pack_morale_capable(), "Sanity: a wild carp feels pack morale")
	var/mob/living/simple_animal/hostile/carp/rift_carp = rift.spawn_charged_carp()
	TEST_ASSERT_NOTNULL(rift_carp.ai_controller, "Sanity: a rift carp has its AI")
	TEST_ASSERT(!rift_carp.ai_controller.pack_morale_capable(), "A carp from a charged rift must opt out of pack morale")
	qdel(rift_carp)

///Смерть за стеной не видна: спрятанные не ломаются и не раздувают стаю тем, кто
///видел; эмоут показывает только тот, кто реально отходит от цели
/datum/unit_test/ai_pack_morale_needs_sight/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/first = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/second = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 2, origin.z))
	var/mob/living/simple_animal/hostile/watcher = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/idle_watcher = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y + 2, origin.z))
	for(var/offset_y in 0 to 4)
		allocate(/obj/effect/ai_unit_test_opaque_blocker, locate(origin.x + 3, origin.y + offset_y, origin.z))
	var/list/hidden = list()
	hidden += allocate(/mob/living/simple_animal/hostile, locate(origin.x + 4, origin.y, origin.z))
	hidden += allocate(/mob/living/simple_animal/hostile, locate(origin.x + 4, origin.y + 2, origin.z))
	var/mob/living/carbon/human/killer = allocate(/mob/living/carbon/human, locate(origin.x, origin.y + 4, origin.z))
	var/datum/ai_controller/watcher_controller = watcher.ai_controller
	var/datum/ai_controller/idle_controller = idle_watcher.ai_controller
	watcher_controller.set_blackboard_key(BB_AI_CURRENT_TARGET, killer)
	for(var/mob/living/hider as anything in hidden)
		TEST_ASSERT(!can_see(hider, get_turf(first), AI_MORALE_ALERT_RANGE) && !can_see(hider, get_turf(second), AI_MORALE_ALERT_RANGE), "Sanity: [hider] must not see the deaths")

	ai_morale_test_mark_shot(first, killer)
	first.death()
	ai_morale_test_mark_shot(second, killer)
	second.death()
	for(var/mob/living/hider as anything in hidden)
		TEST_ASSERT_NULL(hider.ai_controller.morale_losses, "A death behind a wall must stay unknown")
	TEST_ASSERT(watcher_controller.pack_morale_broken(), "Allies behind a wall must not count as the living pack of those who saw")
	TEST_ASSERT(idle_controller.pack_morale_broken(), "Sanity: the idle watcher breaks too")
	TEST_ASSERT_NOTNULL(watcher_controller.blackboard[BB_AI_MORALE_EMOTE_AT], "The mob that actually retreats from its target shows the break")
	TEST_ASSERT_NULL(idle_controller.blackboard[BB_AI_MORALE_EMOTE_AT], "A mob without a target does not retreat and must not show the break")

///Убийца умер - бежать от его трупа незачем, отход идёт от своей цели
/datum/unit_test/ai_pack_morale_dead_killer/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/survivor = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 1, origin.z))
	var/mob/living/carbon/human/killer = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y + 4, origin.z))
	var/datum/ai_controller/controller = survivor.ai_controller
	controller.note_ally_death(get_turf(survivor), killer, FALSE, 1)
	controller.note_ally_death(get_turf(survivor), killer, FALSE, 1)
	TEST_ASSERT(controller.pack_morale_broken(), "Sanity: morale must break")
	TEST_ASSERT_EQUAL(controller.morale_flee_key(), BB_AI_MORALE_THREAT, "Sanity: a living killer is the threat")
	killer.death()
	TEST_ASSERT_EQUAL(controller.morale_flee_key(), BB_AI_CURRENT_TARGET, "A dead killer is no longer worth fleeing from")

///Настоящий выстрел: снаряд убийцы через bullet_act помечает обидчика и обстрел, и
///зона смерти ложится створом от жертвы к стрелку, не доходя до него
/datum/unit_test/ai_pack_morale_projectile_lane/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/victim = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/survivor = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 3, origin.z))
	var/mob/living/carbon/human/killer = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y + 1, origin.z))
	var/datum/ai_controller/controller = survivor.ai_controller
	var/obj/item/projectile/bullet/shot = allocate(/obj/item/projectile/bullet, get_turf(killer))
	shot.firer = killer
	shot.damage = victim.maxHealth * 10
	victim.bullet_act(shot)
	TEST_ASSERT_EQUAL(victim.stat, DEAD, "Sanity: the shot must kill")
	TEST_ASSERT(controller.in_death_zone(locate(origin.x + 1, origin.y + 1, origin.z)), "A ranged kill must mark the death tile")
	TEST_ASSERT(controller.in_death_zone(locate(origin.x + 2, origin.y + 1, origin.z)), "The zone must extend along the line of fire")
	TEST_ASSERT(controller.in_death_zone(locate(origin.x + 3, origin.y + 1, origin.z)), "The zone must cover the lane up to the shooter")
	TEST_ASSERT(!controller.in_death_zone(get_turf(killer)), "The shooter's own tile is not part of the lane")
	TEST_ASSERT(!controller.in_death_zone(locate(origin.x + 1, origin.y + 2, origin.z)), "Tiles off the line of fire stay clean")

///Пал вожак - заметно крепче всех в стае - и это две потери; рядовой - одна
/datum/unit_test/ai_pack_morale_leader_weighs_double/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/leader = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y + 2, origin.z))
	var/mob/living/simple_animal/hostile/grunt = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y + 3, origin.z))
	var/mob/living/simple_animal/hostile/watcher = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 1, origin.y + 1, origin.z))
	allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y + 1, origin.z))
	allocate(/mob/living/simple_animal/hostile, locate(origin.x + 3, origin.y + 1, origin.z))
	leader.maxHealth = watcher.maxHealth * AI_MORALE_LEADER_HEALTH_MULT * 2
	leader.health = leader.maxHealth
	var/datum/ai_controller/controller = watcher.ai_controller

	grunt.death()
	TEST_ASSERT_EQUAL(length(controller.morale_losses), 1, "A rank-and-file death is one loss")
	controller.morale_losses = null
	leader.death()
	TEST_ASSERT_EQUAL(length(controller.morale_losses), AI_MORALE_LEADER_LOSS_WEIGHT, "The death of the clearly strongest weighs as two losses")

///Сломленный бежит к ближайшему несломленному своему подальше от убийцы, добежав -
///передаёт ему убийцу, а по концу слома возвращается в бой
/datum/unit_test/ai_pack_morale_rally_to_ally/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/survivor = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/ally = allocate(/mob/living/simple_animal/hostile, origin)
	var/mob/living/carbon/human/killer = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y + 4, origin.z))
	var/datum/ai_controller/controller = survivor.ai_controller
	var/datum/ai_controller/ally_controller = ally.ai_controller
	var/datum/ai_planning_subtree/hostile_fsm/brain = GLOB.ai_subtrees[/datum/ai_planning_subtree/hostile_fsm]
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, killer)
	controller.blackboard[BB_AI_STATE] = AI_STATE_ENGAGE
	controller.note_ally_death(get_turf(survivor), killer, FALSE, 1)
	controller.note_ally_death(get_turf(survivor), killer, FALSE, 1)
	TEST_ASSERT(controller.pack_morale_broken(), "Sanity: morale must break")

	brain.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_STATE], AI_STATE_RETREAT, "A broken mob retreats")
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_MORALE_RALLY], ally, "A broken mob must fall back to the nearest steady ally")
	TEST_ASSERT(!controller.current_behaviors[GET_AI_BEHAVIOR(/datum/ai_behavior/run_away_from_target/retreat)], "With an ally to fall back to the mob does not run blindly")
	controller.CancelActions()

	survivor.forceMove(get_step(ally, NORTHEAST))
	brain.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_EQUAL(ally_controller.blackboard[BB_AI_CONTACT_TARGET], killer, "Reaching the ally must hand it the killer")
	controller.CancelActions()

	controller.blackboard[BB_AI_MORALE_BROKEN_UNTIL] = world.time - 1
	brain.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_STATE], AI_STATE_ENGAGE, "After the break the mob returns to the fight")
	TEST_ASSERT_NULL(controller.blackboard[BB_AI_MORALE_RALLY], "Recovery must release the rally point")
	controller.CancelActions()
	ally_controller.CancelActions()

///Сломить мораль выжившего: две потери на глазах, убийца в цели
/proc/ai_morale_test_break(mob/living/survivor, mob/living/killer)
	var/datum/ai_controller/controller = survivor.ai_controller
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, killer)
	controller.blackboard[BB_AI_STATE] = AI_STATE_ENGAGE
	controller.note_ally_death(get_turf(survivor), killer, FALSE, 1)
	controller.note_ally_death(get_turf(survivor), killer, FALSE, 1)
	return controller.pack_morale_broken()

///Своего за стеной сломленный не видит и к нему не бежит
/datum/unit_test/ai_pack_morale_rally_needs_sight/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/survivor = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y, origin.z))
	allocate(/mob/living/simple_animal/hostile, origin)
	allocate(/obj/effect/ai_unit_test_opaque_blocker, locate(origin.x + 1, origin.y, origin.z))
	var/mob/living/carbon/human/killer = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y + 3, origin.z))
	var/datum/ai_controller/controller = survivor.ai_controller
	var/datum/ai_planning_subtree/hostile_fsm/brain = GLOB.ai_subtrees[/datum/ai_planning_subtree/hostile_fsm]
	TEST_ASSERT(ai_morale_test_break(survivor, killer), "Sanity: morale must break")
	brain.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_NULL(controller.blackboard[BB_AI_MORALE_RALLY], "An ally behind a wall must not be a rally point")
	TEST_ASSERT(controller.current_behaviors[GET_AI_BEHAVIOR(/datum/ai_behavior/run_away_from_target/retreat)], "Without a visible ally the broken mob runs away")
	controller.CancelActions()

///Свой за спиной убийцы - не точка сбора: бежать к нему значит бежать мимо убийцы
/datum/unit_test/ai_pack_morale_rally_not_past_threat/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/survivor = allocate(/mob/living/simple_animal/hostile, origin)
	allocate(/mob/living/simple_animal/hostile, locate(origin.x + 4, origin.y + 4, origin.z))
	var/mob/living/carbon/human/killer = allocate(/mob/living/carbon/human, locate(origin.x + 3, origin.y, origin.z))
	var/datum/ai_controller/controller = survivor.ai_controller
	var/datum/ai_planning_subtree/hostile_fsm/brain = GLOB.ai_subtrees[/datum/ai_planning_subtree/hostile_fsm]
	TEST_ASSERT(ai_morale_test_break(survivor, killer), "Sanity: morale must break")
	brain.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_NULL(controller.blackboard[BB_AI_MORALE_RALLY], "An ally on the far side of the killer must not be a rally point")
	TEST_ASSERT(controller.current_behaviors[GET_AI_BEHAVIOR(/datum/ai_behavior/run_away_from_target/retreat)], "The broken mob runs away from the killer instead")
	controller.CancelActions()

///Свой, к которому уже бежит сломленный, ушёл в сторону убийцы - точку сбора бросают
/datum/unit_test/ai_pack_morale_rally_drops_ally_past_threat/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/survivor = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/ally = allocate(/mob/living/simple_animal/hostile, origin)
	var/mob/living/carbon/human/killer = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y + 4, origin.z))
	var/datum/ai_controller/controller = survivor.ai_controller
	var/datum/ai_planning_subtree/hostile_fsm/brain = GLOB.ai_subtrees[/datum/ai_planning_subtree/hostile_fsm]
	TEST_ASSERT(ai_morale_test_break(survivor, killer), "Sanity: morale must break")
	brain.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_MORALE_RALLY], ally, "Sanity: the visible ally is the rally point")
	controller.CancelActions()

	ally.forceMove(locate(origin.x + 4, origin.y, origin.z))
	TEST_ASSERT(get_dist(ally, killer) > AI_MORALE_RALLY_PANIC_RANGE, "Sanity: the ally does not stand next to the killer")
	brain.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_NULL(controller.blackboard[BB_AI_MORALE_RALLY], "Running to an ally that moved towards the killer means running past the killer")
	TEST_ASSERT(controller.current_behaviors[GET_AI_BEHAVIOR(/datum/ai_behavior/run_away_from_target/retreat)], "The broken mob runs away instead")
	controller.CancelActions()

///Путь к своему закрыт (окно, решётка): исчерпанный маршрут или топтание на месте
///снимают точку сбора до конца слома, а цель не трогают
/datum/unit_test/ai_pack_morale_rally_blocked_path/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/survivor = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/ally = allocate(/mob/living/simple_animal/hostile, origin)
	var/mob/living/carbon/human/killer = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y + 4, origin.z))
	var/datum/ai_controller/controller = survivor.ai_controller
	var/datum/ai_planning_subtree/hostile_fsm/brain = GLOB.ai_subtrees[/datum/ai_planning_subtree/hostile_fsm]
	var/datum/ai_behavior/flee = GET_AI_BEHAVIOR(/datum/ai_behavior/run_away_from_target/retreat)
	TEST_ASSERT(ai_morale_test_break(survivor, killer), "Sanity: morale must break")
	brain.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_MORALE_RALLY], ally, "Sanity: the visible ally is the rally point")

	controller.on_pathing_attempts_exhausted()
	TEST_ASSERT_NULL(controller.blackboard[BB_AI_MORALE_RALLY], "An unreachable rally point must be dropped")
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_CURRENT_TARGET], killer, "A failed run to the ally must not demote the target")
	controller.CancelActions()
	brain.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_NULL(controller.blackboard[BB_AI_MORALE_RALLY], "A dropped rally is not retried until the break ends")
	TEST_ASSERT(controller.current_behaviors[flee], "After a failed rally the mob runs away")
	controller.CancelActions()

	controller.blackboard[BB_AI_MORALE_RALLY_BANNED_UNTIL] = null
	brain.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_MORALE_RALLY], ally, "Sanity: the rally point is picked again")
	for(var/plan in 1 to AI_MORALE_RALLY_STALL_PLANS)
		controller.CancelActions()
		brain.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_NULL(controller.blackboard[BB_AI_MORALE_RALLY], "A mob stuck on its way to the ally must drop the rally point")
	TEST_ASSERT(controller.current_behaviors[flee], "A mob stuck on its way to the ally runs away instead")
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_CURRENT_TARGET], killer, "Being stuck must not cost the mob its target")
	controller.CancelActions()

///Свита игрока-антага не бежит: крысы короля, а рядом с игроком своей фракции - любая стая
/datum/unit_test/ai_pack_morale_player_retinue/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/rat/rat = allocate(/mob/living/simple_animal/hostile/rat, locate(origin.x + 1, origin.y + 1, origin.z))
	TEST_ASSERT(!rat.ai_controller?.pack_morale_capable(), "The rat king's rats must opt out of pack morale")

	var/mob/living/simple_animal/hostile/first = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/second = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 3, origin.y + 1, origin.z))
	var/mob/living/simple_animal/hostile/survivor = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 2, origin.y + 2, origin.z))
	var/mob/living/simple_animal/hostile/leader = allocate(/mob/living/simple_animal/hostile, locate(origin.x + 3, origin.y + 3, origin.z))
	var/mob/living/carbon/human/killer = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y + 4, origin.z))
	leader.mock_client = new /datum/client_interface()
	ai_morale_test_mark_shot(first, killer)
	first.death()
	ai_morale_test_mark_shot(second, killer)
	second.death()
	leader.mock_client = null
	TEST_ASSERT(!survivor.ai_controller.pack_morale_broken(), "A pack led by a player of its faction must not break")
	TEST_ASSERT_NULL(survivor.ai_controller.morale_losses, "Deaths in a player-led pack must not be counted")
