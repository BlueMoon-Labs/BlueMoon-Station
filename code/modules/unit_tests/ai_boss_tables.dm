// ===== Таблицы атак боссов против их реальных sand-версий =====

///Глаурунг не летает: в таблице нет пустых свупов, зато есть его струя огня
/datum/unit_test/ai_boss_table_glaurung_composition/Run()
	var/mob/living/simple_animal/hostile/megafauna/dragon/glaurung/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/dragon/glaurung)
	var/datum/ai_controller/hostile_adapter/boss/controller = boss_mob.ai_controller
	TEST_ASSERT(istype(controller), "Sanity: Glaurung must be on the boss profile")

	var/list/no_op_procs = list(
		TYPE_PROC_REF(/mob/living/simple_animal/hostile/megafauna/dragon, ai_meteor_swoop),
		TYPE_PROC_REF(/mob/living/simple_animal/hostile/megafauna/dragon, ai_plain_swoop),
		TYPE_PROC_REF(/mob/living/simple_animal/hostile/megafauna/dragon, ai_triple_swoop),
	)
	var/stream_entries = 0
	for(var/datum/boss_attack/entry as anything in controller.blackboard[BB_AI_BOSS_ATTACKS])
		TEST_ASSERT(!(entry.attack_proc in no_op_procs), "Glaurung cannot fly, so '[entry.name]' would be an empty pick")
		if(entry.attack_proc == TYPE_PROC_REF(/mob/living/simple_animal/hostile/megafauna/dragon/glaurung, fire_stream))
			stream_entries++
			TEST_ASSERT_EQUAL(entry.cooldown_time, boss_mob.ranged_cooldown_time, "The fire stream must keep the legacy OpenFire pace")
	TEST_ASSERT_EQUAL(stream_entries, 1, "Glaurung's table must contain its fire stream exactly once")

///Селектор реально выбирает и исполняет струю: огонь доходит до цели по линии
/datum/unit_test/ai_boss_table_glaurung_stream_fires/Run()
	var/mob/living/simple_animal/hostile/megafauna/dragon/glaurung/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/dragon/glaurung, run_loc_floor_bottom_left)
	var/turf/prey_turf = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, prey_turf)
	var/datum/ai_controller/hostile_adapter/boss/controller = boss_mob.ai_controller
	controller.set_blackboard_key(BB_AI_CURRENT_TARGET, prey)
	boss_mob.ranged_cooldown = 0

	var/datum/boss_attack/stream_entry
	for(var/datum/boss_attack/entry as anything in controller.blackboard[BB_AI_BOSS_ATTACKS])
		if(entry.attack_proc == TYPE_PROC_REF(/mob/living/simple_animal/hostile/megafauna/dragon/glaurung, fire_stream))
			stream_entry = entry
		else
			entry.next_use_time = world.time + 10 MINUTES
	TEST_ASSERT_NOTNULL(stream_entry, "Sanity: Glaurung's table must contain the fire stream")

	var/datum/ai_planning_subtree/boss_ability_selection/selector = GLOB.ai_subtrees[/datum/ai_planning_subtree/boss_ability_selection]
	selector.SelectBehaviors(controller, 0.5)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_AI_BOSS_CHOSEN_ATTACK], stream_entry, "The selector must pick the fire stream")

	var/datum/ai_behavior/boss_use_attack/executor = GET_AI_BEHAVIOR(/datum/ai_behavior/boss_use_attack)
	var/verdict = executor.perform(0.5, controller, BB_AI_BOSS_CHOSEN_ATTACK, BB_AI_CURRENT_TARGET)
	TEST_ASSERT(verdict & AI_BEHAVIOR_SUCCEEDED, "Executing the fire stream must succeed")
	sleep(1 SECONDS)
	TEST_ASSERT(prey.getFireLoss() > 0, "The fire stream must actually burn the target in its line")
	controller.CancelActions()

///Sand-бабблгам: без слотерлингов, брызги к рывкам 1:3, рывки по фазам здоровья
/datum/unit_test/ai_boss_table_bubblegum_composition/Run()
	var/mob/living/simple_animal/hostile/megafauna/bubblegum/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/bubblegum)
	var/datum/ai_controller/hostile_adapter/boss/controller = boss_mob.ai_controller
	TEST_ASSERT(istype(controller), "Sanity: Bubblegum must be on the boss profile")

	var/list/by_name = list()
	for(var/datum/boss_attack/entry as anything in controller.blackboard[BB_AI_BOSS_ATTACKS])
		TEST_ASSERT(entry.attack_proc != TYPE_PROC_REF(/mob/living/simple_animal/hostile/megafauna/bubblegum, slaughterlings), "The sand Bubblegum has no slaughterlings")
		by_name[entry.name] = entry
	TEST_ASSERT_EQUAL(length(by_name), 3, "Bubblegum's table must hold spray, charge and triple charge only")
	var/datum/boss_attack/spray = by_name["blood spray"]
	var/datum/boss_attack/charge = by_name["charge"]
	var/datum/boss_attack/triple = by_name["triple charge"]
	TEST_ASSERT(spray && charge && triple, "Bubblegum's table must hold spray, charge and triple charge")
	TEST_ASSERT_EQUAL(charge.min_health_frac, 0.5, "A single charge belongs to the upper half of health")
	TEST_ASSERT_EQUAL(triple.max_health_frac, 0.5, "A triple charge belongs to the lower half of health")
	//цель вплотную: бонус рывка за дистанцию не в счёт
	TEST_ASSERT_EQUAL(charge.score(boss_mob, boss_mob), spray.score(boss_mob, boss_mob) * 3, "Charges must win three picks out of four, as in the sand OpenFire")
	TEST_ASSERT_EQUAL(triple.score(boss_mob, boss_mob), spray.score(boss_mob, boss_mob) * 3, "Triple charges must win three picks out of four, as in the sand OpenFire")

///Прелюдия способности бьёт руками из крови под целью, как шапка sand OpenFire
/datum/unit_test/ai_boss_table_bubblegum_prelude_bloodsmacks/Run()
	var/mob/living/simple_animal/hostile/megafauna/bubblegum/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/bubblegum, run_loc_floor_bottom_left)
	var/turf/prey_turf = locate(run_loc_floor_bottom_left.x + 4, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z)
	allocate(/mob/living/carbon/human, prey_turf)
	allocate(/obj/effect/decal/cleanable/blood, prey_turf)

	boss_mob.ai_ability_prelude()
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/bubblegum_hands) in prey_turf, "The prelude must bloodsmack a target standing in blood")
	sleep(1 SECONDS)

///Во время варпа бабблгам стоит, а мувер ИИ не копит провалы пути
/datum/unit_test/ai_boss_bubblegum_warp_holds_still/Run()
	var/area/test_area = get_area(run_loc_floor_bottom_left)
	var/saved_gravity = test_area.has_gravity
	test_area.has_gravity = TRUE
	var/turf/start = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/megafauna/bubblegum/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/bubblegum, start)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(start.x + 4, start.y, start.z))
	var/datum/ai_controller/unit_test_mover/controller = new(boss_mob)
	var/datum/ai_movement/hybrid/mover = SSai_movement.movement_types[/datum/ai_movement/hybrid]
	mover.start_moving_towards(controller, prey, 1)
	var/datum/move_loop/has_target/loop = SSmove_manager.processing_on(boss_mob, SSai_movement)
	TEST_ASSERT_NOTNULL(loop, "Sanity: the mover must start a loop")
	hold_move_loop(loop)
	var/attempts_before = controller.pathing_attempts

	boss_mob.warping = TRUE
	TEST_ASSERT(!boss_mob.can_ai_controller_move(), "A warping Bubblegum must refuse controller movement")
	loop.process()
	TEST_ASSERT_EQUAL(boss_mob.loc, start, "A warping Bubblegum must not take a mover step")
	TEST_ASSERT(!step(boss_mob, EAST), "A warping Bubblegum must refuse a direct Move")
	TEST_ASSERT_EQUAL(boss_mob.loc, start, "A refused Move must leave Bubblegum in place")
	TEST_ASSERT_EQUAL(controller.pathing_attempts, attempts_before, "Waiting out a warp is not a pathing failure")

	boss_mob.warping = FALSE
	loop.process()
	TEST_ASSERT_EQUAL(boss_mob.loc, get_step(start, EAST), "After the warp Bubblegum must step again")
	TEST_ASSERT_EQUAL(controller.pathing_attempts, attempts_before, "A successful step must not count as a pathing failure")

	mover.stop_moving_towards(controller)
	qdel(controller)
	test_area.has_gravity = saved_gravity

///Сам варп держит флаг ровно на время погружения в кровь
/datum/unit_test/ai_boss_bubblegum_warp_flag/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/turf/prey_turf = locate(start.x + 4, start.y, start.z)
	var/mob/living/simple_animal/hostile/megafauna/bubblegum/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/bubblegum, start)
	boss_mob.toggle_ai(AI_OFF)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, prey_turf)
	allocate(/obj/effect/decal/cleanable/blood, start)
	allocate(/obj/effect/decal/cleanable/blood, prey_turf)
	boss_mob.GiveTarget(prey)

	INVOKE_ASYNC(boss_mob, TYPE_PROC_REF(/mob/living/simple_animal/hostile/megafauna/bubblegum, blood_warp))
	TEST_ASSERT(boss_mob.warping, "Bubblegum must be flagged as warping while sunk into blood")
	sleep(1 SECONDS)
	TEST_ASSERT(!boss_mob.warping, "The warp flag must clear once Bubblegum springs back out")
	TEST_ASSERT(boss_mob.loc != start, "Sanity: the warp must have moved Bubblegum")

///Колосс отвечает «You can't dodge» на любой из двух отражающих стилей, а не только на оба сразу
/datum/unit_test/ai_boss_table_colossus_enrage_martial/Run()
	var/mob/living/simple_animal/hostile/megafauna/colossus/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/colossus, run_loc_floor_bottom_left)
	var/datum/boss_attack/enrage_entry
	for(var/datum/boss_attack/entry as anything in boss_mob.ai_controller.blackboard[BB_AI_BOSS_ATTACKS])
		if(istype(entry, /datum/boss_attack/colossus_enrage))
			enrage_entry = entry
	TEST_ASSERT_NOTNULL(enrage_entry, "Sanity: the colossus table must hold the enrage entry")

	var/turf/prey_turf = locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z)
	for(var/style_type in list(/datum/martial_art/the_sleeping_carp, /datum/martial_art/the_rising_bass))
		var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, prey_turf)
		prey.mind_initialize()
		TEST_ASSERT(!boss_mob.enrage(prey), "A plain human must not enrage the colossus")
		var/datum/martial_art/style = new style_type()
		TEST_ASSERT(style.teach(prey), "Sanity: [style_type] must be taught")
		TEST_ASSERT(boss_mob.enrage(prey), "[style_type] alone must enrage the colossus")
		TEST_ASSERT(enrage_entry.is_available(boss_mob, prey), "The enrage entry must open against [style_type]")
		style.remove(prey)
		qdel(prey)
