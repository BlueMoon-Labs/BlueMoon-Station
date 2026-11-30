// ===== Sand-боссы и обездвиживание =====
//
// Спецприёмы не спят внутри Move (его зовёт мувер контроллера), фазы
// обездвиживания гасят мувер хуком без роста провалов пути, приёмы
// выбираются по дистанции до цели.

///Гоняет мувер контроллера steps шагов к goal; возвращает прирост провалов пути или -1 без лупа
/proc/ai_boss_sand_failed_steps(mob/living/simple_animal/hostile/boss, atom/goal, steps = 3)
	var/datum/ai_controller/controller = boss.ai_controller
	if(!controller)
		return -1
	controller.set_ai_status(AI_STATUS_ON)
	controller.ai_movement.start_moving_towards(controller, goal, 0)
	var/datum/move_loop/loop = boss.move_packet?.existing_loops[SSai_movement]
	if(!loop)
		controller.set_ai_status(AI_STATUS_OFF)
		return -1
	controller.pathing_attempts = 0
	for(var/i in 1 to steps)
		if(QDELETED(loop))
			break
		loop.process()
	. = controller.pathing_attempts
	controller.ai_movement.stop_moving_towards(controller)
	controller.set_ai_status(AI_STATUS_OFF)

/datum/unit_test/ai_boss_sand_frozen_phases_hold_mover

/datum/unit_test/ai_boss_sand_frozen_phases_hold_mover/Run()
	var/turf/goal = locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z)

	var/mob/living/simple_animal/hostile/megafauna/sif/sif = allocate(/mob/living/simple_animal/hostile/megafauna/sif)
	sif.charging = TRUE
	check_frozen(sif, goal, "Sif mid-rush")
	qdel(sif)

	var/mob/living/simple_animal/hostile/megafauna/gladiator/gladiator = allocate(/mob/living/simple_animal/hostile/megafauna/gladiator)
	gladiator.stunned = TRUE
	check_frozen(gladiator, goal, "A stunned gladiator")
	gladiator.stunned = FALSE
	gladiator.speen = TRUE
	check_frozen(gladiator, goal, "A spinning gladiator")
	qdel(gladiator)

	var/mob/living/simple_animal/hostile/megafauna/rogueprocess/rogue = allocate(/mob/living/simple_animal/hostile/megafauna/rogueprocess)
	rogue.special = TRUE
	check_frozen(rogue, goal, "Rogue Process mid-special")
	qdel(rogue)

	var/mob/living/simple_animal/hostile/megafauna/wendigo/wendigo = allocate(/mob/living/simple_animal/hostile/megafauna/wendigo)
	wendigo.can_move = FALSE
	check_frozen(wendigo, goal, "A stomping wendigo")
	qdel(wendigo)

	var/mob/living/simple_animal/hostile/megafauna/blood_drunk_miner/miner = allocate(/mob/living/simple_animal/hostile/megafauna/blood_drunk_miner)
	miner.dashing = TRUE
	check_frozen(miner, goal, "A dashing blood-drunk miner")
	qdel(miner)

	var/mob/living/simple_animal/hostile/megafauna/king/king = allocate(/mob/living/simple_animal/hostile/megafauna/king)
	king.stop_automated_movement = TRUE
	check_frozen(king, goal, "The king casting an earthquake")
	king.stop_automated_movement = FALSE
	TEST_ASSERT(king.can_ai_controller_move(), "The king must walk again once the cast is over")
	qdel(king)

/datum/unit_test/ai_boss_sand_frozen_phases_hold_mover/proc/check_frozen(mob/living/simple_animal/hostile/boss, turf/goal, label)
	boss.forceMove(run_loc_floor_bottom_left)
	var/failures = ai_boss_sand_failed_steps(boss, goal)
	TEST_ASSERT(failures != -1, "Sanity: [label] must get a controller move loop")
	TEST_ASSERT_EQUAL(get_turf(boss), run_loc_floor_bottom_left, "[label] must not be walked by the controller")
	TEST_ASSERT_EQUAL(failures, 0, "[label]: a frozen phase must not count as pathing failures")
	TEST_ASSERT(!boss.can_ai_controller_move(), "[label] must refuse controller movement")

///Рывок Sif из Move уходит в async: Move не спит
/datum/unit_test/ai_boss_sand_sif_special_does_not_sleep_move

/datum/unit_test/ai_boss_sand_sif_special_does_not_sleep_move/Run()
	var/mob/living/simple_animal/hostile/megafauna/sif/sif = allocate(/mob/living/simple_animal/hostile/megafauna/sif)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 4, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	sif.target = prey
	sif.currentPower = 100

	var/start_time = world.time
	sif.Move(get_step(sif, NORTH), NORTH)
	TEST_ASSERT_EQUAL(world.time, start_time, "Sif's special must not sleep inside Move()")
	TEST_ASSERT(sif.charging, "A full power bar must start the rush at a distant target")
	TEST_ASSERT(!sif.can_ai_controller_move(), "The controller must stand still while Sif rushes")

///Sif: рывок по дальней цели, вращение по ближней
/datum/unit_test/ai_boss_sand_sif_picks_special_by_distance

/datum/unit_test/ai_boss_sand_sif_picks_special_by_distance/Run()
	var/mob/living/simple_animal/hostile/megafauna/sif/sif = allocate(/mob/living/simple_animal/hostile/megafauna/sif)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 4, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))

	TEST_ASSERT_EQUAL(sif.pick_special(), SIF_SPECIAL_SPIN, "Without a target Sif must spin in place")
	sif.target = prey
	TEST_ASSERT_EQUAL(sif.pick_special(), SIF_SPECIAL_RUSH, "A distant target must draw the rush")
	prey.forceMove(locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	TEST_ASSERT_EQUAL(sif.pick_special(), SIF_SPECIAL_SPIN, "A close target must draw the spin")

///Конец рывка гладиатора (из Move и из Bump) не спит
/datum/unit_test/ai_boss_sand_gladiator_discharge_does_not_sleep

/datum/unit_test/ai_boss_sand_gladiator_discharge_does_not_sleep/Run()
	var/mob/living/simple_animal/hostile/megafauna/gladiator/gladiator = allocate(/mob/living/simple_animal/hostile/megafauna/gladiator)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))

	gladiator.charging = TRUE
	gladiator.chargetiles = gladiator.chargerange - 1
	var/start_time = world.time
	gladiator.Move(get_step(gladiator, NORTH), NORTH)
	TEST_ASSERT_EQUAL(world.time, start_time, "Running out of charge must not sleep inside Move()")
	TEST_ASSERT(gladiator.stunned && !gladiator.charging, "An exhausted charge must leave the gladiator stunned")

	gladiator.stunned = FALSE
	gladiator.charging = TRUE
	gladiator.Bump(prey)
	TEST_ASSERT_EQUAL(world.time, start_time, "A charge hit must not sleep inside Bump()")
	TEST_ASSERT(gladiator.stunned, "A charge hit must stun the gladiator")

///Телепорт гладиатора не встаёт на тайл с живым
/datum/unit_test/ai_boss_sand_gladiator_teleport_skips_occupied_turf

/datum/unit_test/ai_boss_sand_gladiator_teleport_skips_occupied_turf/Run()
	var/mob/living/simple_animal/hostile/megafauna/gladiator/gladiator = allocate(/mob/living/simple_animal/hostile/megafauna/gladiator)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 4, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	prey.setDir(EAST)
	var/turf/behind = get_step(prey, WEST)
	var/mob/living/carbon/human/guard = allocate(/mob/living/carbon/human, behind)

	gladiator.teleport(prey)
	TEST_ASSERT(get_turf(gladiator) != behind, "The gladiator must not teleport onto [guard] standing behind the target")

	guard.forceMove(run_loc_floor_top_right)
	gladiator.forceMove(run_loc_floor_bottom_left)
	gladiator.teleport(prey)
	TEST_ASSERT_EQUAL(get_turf(gladiator), behind, "With the way clear the gladiator must appear right behind the target")
	gladiator.teleport(prey)
	TEST_ASSERT_EQUAL(get_turf(gladiator), behind, "A gladiator already behind the target must not count himself as a blocker and jump away")

///Оглушённый после рывка гладиатор не бьёт: это окно уязвимости
/datum/unit_test/ai_boss_sand_gladiator_stunned_does_not_strike

/datum/unit_test/ai_boss_sand_gladiator_stunned_does_not_strike/Run()
	var/mob/living/simple_animal/hostile/megafauna/gladiator/gladiator = allocate(/mob/living/simple_animal/hostile/megafauna/gladiator)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, EAST))
	gladiator.target = prey
	gladiator.recovery_time = 0
	gladiator.ranged_cooldown = world.time + 1 MINUTES
	gladiator.stunned = TRUE
	gladiator.AttackingTarget()
	TEST_ASSERT_EQUAL(prey.getBruteLoss(), 0, "A gladiator stunned by his own charge must not strike")
	gladiator.stunned = FALSE
	gladiator.speen = TRUE
	gladiator.AttackingTarget()
	TEST_ASSERT_EQUAL(prey.getBruteLoss(), 0, "A spinning gladiator must not land an extra melee hit")

///Гладиатор: шансы легаси-OpenFire, а рывок вплотную и ножи по стоящей или
///близкой цели заменяет прыжок за спину
/datum/unit_test/ai_boss_sand_gladiator_picks_attack_by_distance

/datum/unit_test/ai_boss_sand_gladiator_picks_attack_by_distance/Run()
	var/mob/living/simple_animal/hostile/megafauna/gladiator/gladiator = allocate(/mob/living/simple_animal/hostile/megafauna/gladiator)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	var/turf/far_turf = locate(run_loc_floor_bottom_left.x + 5, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z)

	gladiator.phase = 1
	var/list/close_picks = list()
	for(var/i in 1 to 30)
		close_picks |= gladiator.pick_ranged_attack(prey)
	TEST_ASSERT(!(GLADIATOR_ATTACK_CHARGE in close_picks), "A target two tiles away must never draw the shield charge")

	prey.forceMove(far_turf)
	var/list/far_picks = list()
	for(var/i in 1 to 30)
		far_picks |= gladiator.pick_ranged_attack(prey)
	TEST_ASSERT(GLADIATOR_ATTACK_CHARGE in far_picks, "A distant target must draw the shield charge")
	TEST_ASSERT(!(GLADIATOR_ATTACK_SPIN in far_picks), "The spin must not be wasted on a target out of its reach")

	gladiator.phase = 3
	TEST_ASSERT(!(GLADIATOR_ATTACK_KNIVES in leaving_picks(gladiator, prey, 0)), "A target holding its distance must not draw the knives")
	var/list/fleeing_picks = leaving_picks(gladiator, prey, 1)
	TEST_ASSERT(GLADIATOR_ATTACK_KNIVES in fleeing_picks, "A distant target moving away must draw the knives")
	TEST_ASSERT(GLADIATOR_ATTACK_TELEPORT in fleeing_picks, "The knives keep their legacy 35% chance, not every pick")

	gladiator.forceMove(locate(prey.x - 2, prey.y, prey.z))
	TEST_ASSERT(!(GLADIATOR_ATTACK_KNIVES in leaving_picks(gladiator, prey, 1)), "A close target must not draw the knives even when backing off")

///Выборы по цели, которая с прошлого выбора отошла на step клеток
/datum/unit_test/ai_boss_sand_gladiator_picks_attack_by_distance/proc/leaving_picks(mob/living/simple_animal/hostile/megafauna/gladiator/gladiator, atom/prey, step)
	. = list()
	for(var/i in 1 to 40)
		gladiator.watched_target_ref = REF(prey)
		gladiator.watched_target_dist = get_dist(gladiator, prey) - step
		. |= gladiator.pick_ranged_attack(prey)

///Rogue Process: вплотную не выбирает плазму, волна бьёт в сторону цели
/datum/unit_test/ai_boss_sand_rogue_picks_attack_by_distance

/datum/unit_test/ai_boss_sand_rogue_picks_attack_by_distance/Run()
	var/mob/living/simple_animal/hostile/megafauna/rogueprocess/rogue = allocate(/mob/living/simple_animal/hostile/megafauna/rogueprocess)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	var/static/list/plasma_attacks = list(ROGUE_ATTACK_PLASMA_VOLLEY, ROGUE_ATTACK_PLASMA_BURST, ROGUE_ATTACK_PLASMA_CARDINALS)

	var/list/close_picks = list()
	for(var/anger in list(0, 30, 60))
		rogue.anger_modifier = anger
		for(var/i in 1 to 30)
			close_picks |= rogue.pick_ranged_attack(prey)
	for(var/attack in plasma_attacks)
		TEST_ASSERT(!(attack in close_picks), "A target within [ROGUE_PLASMA_MIN_DIST] tiles must never draw [attack]")

	prey.forceMove(locate(run_loc_floor_bottom_left.x + 5, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	rogue.anger_modifier = 0
	var/list/far_picks = list()
	for(var/i in 1 to 30)
		far_picks |= rogue.pick_ranged_attack(prey)
	TEST_ASSERT(ROGUE_ATTACK_PLASMA_VOLLEY in far_picks, "A distant target must still draw the plasma volley")

	rogue.setDir(EAST)
	prey.forceMove(locate(rogue.x, rogue.y + 3, rogue.z))
	TEST_ASSERT_EQUAL(rogue.shockwave_dir(prey), NORTH, "The shockwave must go toward the target, not where the boss faces")

///BDM: рывок к дальней цели кончается выстрелом с места приземления
/datum/unit_test/ai_boss_sand_miner_dash_ends_with_shot

/datum/unit_test/ai_boss_sand_miner_dash_ends_with_shot/Run()
	var/mob/living/simple_animal/hostile/megafauna/blood_drunk_miner/miner = allocate(/mob/living/simple_animal/hostile/megafauna/blood_drunk_miner, locate(run_loc_floor_bottom_left.x - 1, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 5, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	miner.target = prey
	miner.dash_cooldown = 0
	miner.ranged_cooldown = 0
	var/start_time = world.time
	var/start_dist = get_dist(miner, prey)
	TEST_ASSERT(start_dist > 4, "Sanity: the target must start beyond kinetic accelerator range (MINER_DASH_RANGE)")

	miner.dash_attack()
	sleep(5)
	TEST_ASSERT(get_dist(miner, prey) < start_dist, "The dash must bring the miner closer to the target")
	TEST_ASSERT(miner.ranged_cooldown > start_time, "The miner must fire the kinetic accelerator after landing the dash")

///Рывок, начатый шагом мувера контроллера, вытесняет его луп; конец рывка
///возвращает луп в очередь ровно один раз - иначе Sif ходил бы вдвое быстрее
/datum/unit_test/ai_boss_sand_sif_rush_keeps_single_mover_loop

/datum/unit_test/ai_boss_sand_sif_rush_keeps_single_mover_loop/Run()
	var/area/test_area = get_area(run_loc_floor_bottom_left)
	var/saved_gravity = test_area.has_gravity
	test_area.has_gravity = TRUE
	var/mob/living/simple_animal/hostile/megafauna/sif/sif = allocate(/mob/living/simple_animal/hostile/megafauna/sif, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 4, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	var/datum/ai_controller/unit_test_mover/controller = new(sif)
	var/datum/ai_movement/hybrid/mover = SSai_movement.movement_types[/datum/ai_movement/hybrid]
	mover.start_moving_towards(controller, prey, 1)
	var/datum/move_loop/loop = SSmove_manager.processing_on(sif, SSai_movement)
	TEST_ASSERT_NOTNULL(loop, "Sanity: the mover must start a loop")
	SSai_movement.dequeue_loop(loop)
	sif.target = prey
	sif.currentPower = 100

	//шаг через сам сабсистем: возврат в очередь делает pour_bucket, а не process()
	SSai_movement.pour_bucket(list(-1, list(loop)))
	TEST_ASSERT(sif.charging, "Sanity: the mover step must start the rush")
	var/datum/move_loop/charge_loop = SSmove_manager.processing_on(sif, SSmovement)
	TEST_ASSERT_NOTNULL(charge_loop, "Sanity: the rush must run its own loop")
	qdel(charge_loop)

	var/entries = 0
	for(var/bucket_time in SSai_movement.buckets)
		for(var/datum/move_loop/queued as anything in SSai_movement.buckets[bucket_time])
			if(queued == loop)
				entries++
	TEST_ASSERT_EQUAL(entries, 1, "After the rush the mover loop must be queued exactly once")
	test_area.has_gravity = saved_gravity

///Перед вращением Sif рычит и краснеет: есть окно отскочить
/datum/unit_test/ai_boss_sand_sif_spin_telegraph

/datum/unit_test/ai_boss_sand_sif_spin_telegraph/Run()
	var/mob/living/simple_animal/hostile/megafauna/sif/sif = allocate(/mob/living/simple_animal/hostile/megafauna/sif)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, EAST))
	sif.target = prey
	INVOKE_ASYNC(sif, TYPE_PROC_REF(/mob/living/simple_animal/hostile/megafauna/sif, special))
	TEST_ASSERT(!sif.spinning, "Sif must not spin before the growl")
	TEST_ASSERT(sif.color != initial(sif.color), "The growl must tint Sif")
	sleep(SIF_SPIN_TELEGRAPH_TIME + 1)
	TEST_ASSERT(sif.spinning, "After the growl Sif must spin")

///Бабблгам под ИИ ныряет в кровь только к дальней цели и выходит из неё целиком
/datum/unit_test/ai_boss_sand_bubblegum_warps_only_far

/datum/unit_test/ai_boss_sand_bubblegum_warps_only_far/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/turf/close_turf = locate(start.x + BUBBLEGUM_AI_WARP_MIN_DIST - 1, start.y, start.z)
	var/turf/far_turf = locate(start.x + BUBBLEGUM_AI_WARP_MIN_DIST + 1, start.y, start.z)
	var/mob/living/simple_animal/hostile/megafauna/bubblegum/boss_mob = allocate(/mob/living/simple_animal/hostile/megafauna/bubblegum, start)
	boss_mob.toggle_ai(AI_OFF)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, close_turf)
	var/obj/effect/decal/cleanable/blood/home_pool = allocate(/obj/effect/decal/cleanable/blood, start)
	var/obj/effect/decal/cleanable/blood/prey_pool = allocate(/obj/effect/decal/cleanable/blood, close_turf)
	home_pool.bloodiness = 50
	prey_pool.bloodiness = 50
	boss_mob.target = prey

	boss_mob.ai_ability_prelude()
	TEST_ASSERT_EQUAL(boss_mob.loc, start, "A close target must not draw the blood warp")

	prey.forceMove(far_turf)
	prey_pool.forceMove(far_turf)
	boss_mob.ai_ability_prelude()
	TEST_ASSERT_EQUAL(boss_mob.loc, far_turf, "A distant target must draw the blood warp")
	TEST_ASSERT_EQUAL(boss_mob.alpha, initial(boss_mob.alpha), "Bubblegum must come out of the blood fully visible")
	sleep(1 SECONDS)

///Каст землетрясения короля коз очерчен кольцом по краю поражения
/datum/unit_test/ai_boss_sand_king_earthquake_ring

/datum/unit_test/ai_boss_sand_king_earthquake_ring/Run()
	var/mob/living/simple_animal/hostile/megafauna/king/king = allocate(/mob/living/simple_animal/hostile/megafauna/king)
	var/turf/center = get_turf(king)
	var/list/ring = king.mark_earthquake_ring()
	TEST_ASSERT(length(ring) >= 8, "The earthquake must outline its reach, got [length(ring)] marks")
	for(var/obj/effect/temp_visual/telegraphing/boss_area/mark as anything in ring)
		var/dx = mark.x - center.x
		var/dy = mark.y - center.y
		TEST_ASSERT_EQUAL(round(sqrt(dx * dx + dy * dy)), KING_EARTHQUAKE_RING_RADIUS, "Every mark must sit on the edge of the earthquake")
	QDEL_LIST(ring)
