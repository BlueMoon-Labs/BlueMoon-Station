// ===== Sand-боссы и обездвиживание =====
//
// Спецприёмы не спят внутри Move (его зовёт мувер контроллера), фазы
// обездвиживания гасят мувер хуком без роста провалов пути, приёмы
// выбираются по дистанции до цели.

///Тест с ходьбой: резервный z без гравитации. Гравитацию и свой контроллер-мувер
///Destroy возвращает при любом исходе Run()
/datum/unit_test/ai_boss_walk
	abstract_type = /datum/unit_test/ai_boss_walk
	var/area/gravity_area
	var/saved_gravity
	var/datum/ai_controller/test_controller

/datum/unit_test/ai_boss_walk/proc/force_gravity()
	gravity_area = get_area(run_loc_floor_bottom_left)
	saved_gravity = gravity_area.has_gravity
	gravity_area.has_gravity = TRUE

/datum/unit_test/ai_boss_walk/Destroy()
	if(!QDELETED(test_controller))
		qdel(test_controller)
	test_controller = null
	if(gravity_area)
		gravity_area.has_gravity = saved_gravity
		gravity_area = null
	return ..()

/datum/unit_test/ai_boss_walk/sand_frozen_phases_hold_mover/Run()
	force_gravity()
	var/turf/goal = locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z)

	var/mob/living/simple_animal/hostile/megafauna/sif/sif = allocate(/mob/living/simple_animal/hostile/megafauna/sif)
	check_frozen(sif, goal, "Sif mid-rush", "charging")
	qdel(sif)

	var/mob/living/simple_animal/hostile/megafauna/gladiator/gladiator = allocate(/mob/living/simple_animal/hostile/megafauna/gladiator)
	check_frozen(gladiator, goal, "A stunned gladiator", "stunned")
	check_frozen(gladiator, goal, "A spinning gladiator", "speen")
	qdel(gladiator)

	var/mob/living/simple_animal/hostile/megafauna/rogueprocess/rogue = allocate(/mob/living/simple_animal/hostile/megafauna/rogueprocess)
	check_frozen(rogue, goal, "Rogue Process mid-special", "special")
	qdel(rogue)

	var/mob/living/simple_animal/hostile/megafauna/wendigo/wendigo = allocate(/mob/living/simple_animal/hostile/megafauna/wendigo)
	check_frozen(wendigo, goal, "A stomping wendigo", "can_move", FALSE, TRUE)
	qdel(wendigo)

	var/mob/living/simple_animal/hostile/megafauna/blood_drunk_miner/miner = allocate(/mob/living/simple_animal/hostile/megafauna/blood_drunk_miner)
	check_frozen(miner, goal, "A dashing blood-drunk miner", "dashing")
	qdel(miner)

	var/mob/living/simple_animal/hostile/megafauna/king/king = allocate(/mob/living/simple_animal/hostile/megafauna/king)
	check_frozen(king, goal, "The king casting an earthquake", "stop_automated_movement")
	qdel(king)

///Замороженная фаза держит луп мувера живым и не копит провалов пути; после
///фазы босс идёт по тому же лупу
/datum/unit_test/ai_boss_walk/sand_frozen_phases_hold_mover/proc/check_frozen(mob/living/simple_animal/hostile/boss, turf/goal, label, freeze_var, frozen_value = TRUE, free_value = FALSE)
	var/turf/start = run_loc_floor_bottom_left
	boss.forceMove(start)
	boss.vars[freeze_var] = frozen_value
	var/datum/ai_controller/controller = boss.ai_controller
	TEST_ASSERT_NOTNULL(controller, "Sanity: [label] must have an AI controller")
	controller.set_ai_status(AI_STATUS_ON)
	controller.ai_movement.start_moving_towards(controller, goal, 0)
	var/datum/move_loop/loop = boss.move_packet?.existing_loops[SSai_movement]
	TEST_ASSERT_NOTNULL(loop, "Sanity: [label] must get a controller move loop")
	controller.pathing_attempts = 0
	for(var/i in 1 to 3)
		loop.process()
		TEST_ASSERT(!QDELETED(loop), "[label]: a frozen phase must pause the mover loop, not drop it (step [i])")
	TEST_ASSERT_EQUAL(get_turf(boss), start, "[label] must not be walked by the controller")
	TEST_ASSERT_EQUAL(controller.pathing_attempts, 0, "[label]: a frozen phase must not count as pathing failures")
	TEST_ASSERT(!boss.can_ai_controller_move(), "[label] must refuse controller movement")

	boss.vars[freeze_var] = free_value
	TEST_ASSERT(boss.can_ai_controller_move(), "[label] must walk again once the phase is over")
	loop.process()
	TEST_ASSERT_EQUAL(boss.move_packet?.existing_loops[SSai_movement], loop, "[label] must go on with the same mover loop")
	TEST_ASSERT(get_turf(boss) != start, "[label] must step toward the goal once the phase is over")
	controller.ai_movement.stop_moving_towards(controller)
	controller.set_ai_status(AI_STATUS_OFF)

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

///Прыжок за спину целится туда, где цель стоит после дыма, а не до него
/datum/unit_test/ai_boss_sand_gladiator_teleport_follows_target

/datum/unit_test/ai_boss_sand_gladiator_teleport_follows_target/Run()
	var/mob/living/simple_animal/hostile/megafauna/gladiator/gladiator = allocate(/mob/living/simple_animal/hostile/megafauna/gladiator)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 4, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	prey.setDir(EAST)
	gladiator.toggle_ai(AI_OFF)
	INVOKE_ASYNC(gladiator, TYPE_PROC_REF(/mob/living/simple_animal/hostile/megafauna/gladiator, teleport), prey)
	prey.forceMove(locate(prey.x, prey.y + 3, prey.z))
	prey.setDir(NORTH)
	sleep(5)
	TEST_ASSERT_EQUAL(get_turf(gladiator), get_step(prey, SOUTH), "The gladiator must land behind the target where it stands after the smoke")

///Отход самого гладиатора от стоящей цели - не уход цели
/datum/unit_test/ai_boss_sand_gladiator_own_retreat_not_leaving

/datum/unit_test/ai_boss_sand_gladiator_own_retreat_not_leaving/Run()
	var/mob/living/simple_animal/hostile/megafauna/gladiator/gladiator = allocate(/mob/living/simple_animal/hostile/megafauna/gladiator, locate(run_loc_floor_bottom_left.x + 1, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	gladiator.toggle_ai(AI_OFF)
	gladiator.target_leaving(prey)
	gladiator.forceMove(run_loc_floor_bottom_left)
	TEST_ASSERT(!gladiator.target_leaving(prey), "A gladiator stepping back from a standing target must not see it leaving")
	prey.forceMove(get_step(prey, EAST))
	TEST_ASSERT(gladiator.target_leaving(prey), "A target stepping away must count as leaving")
	TEST_ASSERT(!gladiator.target_leaving(prey), "A target that stopped must not count as leaving")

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

#define GLADIATOR_LEAVING_PICKS 400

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
	var/list/holding_picks = leaving_picks(gladiator, prey, 0)
	TEST_ASSERT(!holding_picks[GLADIATOR_ATTACK_KNIVES], "A target holding its distance must not draw the knives")
	var/list/fleeing_picks = leaving_picks(gladiator, prey, 1)
	var/knives_share = fleeing_picks[GLADIATOR_ATTACK_KNIVES] / GLADIATOR_LEAVING_PICKS
	TEST_ASSERT(knives_share >= 0.25 && knives_share <= 0.45, "The knives must keep their legacy [GLADIATOR_KNIVES_CHANCE_PHASE_THREE]% chance on a fleeing target, got [knives_share * 100]%")
	TEST_ASSERT_EQUAL(fleeing_picks[GLADIATOR_ATTACK_KNIVES] + fleeing_picks[GLADIATOR_ATTACK_TELEPORT], GLADIATOR_LEAVING_PICKS, "In the third phase a fleeing target draws only the knives or the teleport")

	gladiator.forceMove(locate(prey.x - 2, prey.y, prey.z))
	var/list/close_leaving_picks = leaving_picks(gladiator, prey, 1)
	TEST_ASSERT(!close_leaving_picks[GLADIATOR_ATTACK_KNIVES], "A close target must not draw the knives even when backing off")

///Сколько раз выпал каждый приём по цели, которая с прошлого выбора отошла на step клеток
/datum/unit_test/ai_boss_sand_gladiator_picks_attack_by_distance/proc/leaving_picks(mob/living/simple_animal/hostile/megafauna/gladiator/gladiator, atom/prey, step)
	. = list()
	var/turf/prey_turf = get_turf(prey)
	var/turf/previous_turf = locate(prey_turf.x - step, prey_turf.y, prey_turf.z)
	for(var/i in 1 to GLADIATOR_LEAVING_PICKS)
		gladiator.watched_target_ref = REF(prey)
		gladiator.watched_target_turf = previous_turf
		var/attack = gladiator.pick_ranged_attack(prey)
		.[attack] += 1

#undef GLADIATOR_LEAVING_PICKS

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

///Красный отлив волны уходит и после волны, и после сорванного приёма
/datum/unit_test/ai_boss_sand_rogue_shockwave_tint_fades

/datum/unit_test/ai_boss_sand_rogue_shockwave_tint_fades/Run()
	var/mob/living/simple_animal/hostile/megafauna/rogueprocess/rogue = allocate(/mob/living/simple_animal/hostile/megafauna/rogueprocess)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + ROGUE_PLASMA_MIN_DIST, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	rogue.toggle_ai(AI_OFF)
	rogue.anger_modifier = 0
	TEST_ASSERT_EQUAL(rogue.pick_ranged_attack(prey), ROGUE_ATTACK_AIMED_SHOCKWAVE, "Sanity: a close target at low anger draws the aimed shockwave")

	INVOKE_ASYNC(rogue, TYPE_PROC_REF(/mob/living/simple_animal/hostile/megafauna/rogueprocess, OpenFire), prey)
	TEST_ASSERT(rogue.color != initial(rogue.color), "Sanity: the shockwave must be telegraphed with a tint")
	prey.moveToNullspace()
	sleep(5)
	TEST_ASSERT_EQUAL(rogue.color, initial(rogue.color), "A shockwave cut short must not leave Rogue Process tinted")

	prey.forceMove(locate(run_loc_floor_bottom_left.x + ROGUE_PLASMA_MIN_DIST, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	INVOKE_ASYNC(rogue, TYPE_PROC_REF(/mob/living/simple_animal/hostile/megafauna/rogueprocess, OpenFire), prey)
	sleep(5)
	TEST_ASSERT_EQUAL(rogue.color, initial(rogue.color), "The tint must fade once the shockwave is launched")

///BDM: рывок к дальней цели кончается выстрелом с места приземления
/datum/unit_test/ai_boss_sand_miner_dash_ends_with_shot
	var/turf/shot_from
	var/turf/landing_turf

/datum/unit_test/ai_boss_sand_miner_dash_ends_with_shot/Run()
	var/mob/living/simple_animal/hostile/megafauna/blood_drunk_miner/miner = allocate(/mob/living/simple_animal/hostile/megafauna/blood_drunk_miner, locate(run_loc_floor_bottom_left.x - 1, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 5, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	miner.target = prey
	miner.dash_cooldown = 0
	miner.ranged_cooldown = 0
	//edit - линтер ругается и мешает. Исправьте позже
	//var/start_time = world.time
	var/start_dist = get_dist(miner, prey)
	TEST_ASSERT(start_dist > 4, "Sanity: the target must start beyond kinetic accelerator range (MINER_DASH_RANGE)")

	var/turf/start_turf = get_turf(miner)
	RegisterSignal(miner, COMSIG_PROJECTILE_BEFORE_FIRE, PROC_REF(on_miner_fire))
	miner.dash_attack()
	sleep(5)
	UnregisterSignal(miner, COMSIG_PROJECTILE_BEFORE_FIRE)
	TEST_ASSERT(get_dist(miner, prey) < start_dist, "The dash must bring the miner closer to the target")
	TEST_ASSERT_NOTNULL(shot_from, "The miner must fire the kinetic accelerator after landing the dash")
	TEST_ASSERT(shot_from != start_turf, "The shot must not leave from the tile the dash started on")
	TEST_ASSERT_EQUAL(shot_from, landing_turf, "The shot must leave from the tile the miner landed on")

/datum/unit_test/ai_boss_sand_miner_dash_ends_with_shot/proc/on_miner_fire(mob/living/simple_animal/hostile/megafauna/blood_drunk_miner/miner, obj/item/projectile/shot)
	SIGNAL_HANDLER
	shot_from = shot.starting
	landing_turf = get_turf(miner)

///Рывок, начатый шагом мувера контроллера, вытесняет его луп; конец рывка
///возвращает луп в очередь ровно один раз - иначе Sif ходил бы вдвое быстрее
/datum/unit_test/ai_boss_walk/sand_sif_rush_keeps_single_mover_loop/Run()
	force_gravity()
	var/mob/living/simple_animal/hostile/megafauna/sif/sif = allocate(/mob/living/simple_animal/hostile/megafauna/sif, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, locate(run_loc_floor_bottom_left.x + 4, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	var/datum/ai_controller/unit_test_mover/controller = new(sif)
	test_controller = controller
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
	TEST_ASSERT_EQUAL(sif.color, initial(sif.color), "The growl tint must fade once Sif spins")

///Цель потеряна за рык: вращения нет, отлив уходит
/datum/unit_test/ai_boss_sand_sif_spin_cancelled_on_lost_target

/datum/unit_test/ai_boss_sand_sif_spin_cancelled_on_lost_target/Run()
	var/mob/living/simple_animal/hostile/megafauna/sif/sif = allocate(/mob/living/simple_animal/hostile/megafauna/sif)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, EAST))
	sif.toggle_ai(AI_OFF)
	sif.target = prey
	INVOKE_ASYNC(sif, TYPE_PROC_REF(/mob/living/simple_animal/hostile/megafauna/sif, special))
	TEST_ASSERT(sif.color != initial(sif.color), "Sanity: the growl must tint Sif")
	sif.LoseTarget()
	sleep(SIF_SPIN_TELEGRAPH_TIME + 1)
	TEST_ASSERT(!sif.spinning, "Sif must not spin once the target of the growl is lost")
	TEST_ASSERT_EQUAL(sif.color, initial(sif.color), "A cancelled growl must not leave Sif tinted")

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

///Второе землетрясение поверх ждущего не начинается и не снимает стойку раньше времени
/datum/unit_test/ai_boss_sand_king_single_earthquake

/datum/unit_test/ai_boss_sand_king_single_earthquake/Run()
	var/mob/living/simple_animal/hostile/megafauna/king/phase2/king = allocate(/mob/living/simple_animal/hostile/megafauna/king/phase2)
	king.toggle_ai(AI_OFF)
	INVOKE_ASYNC(king, TYPE_PROC_REF(/mob/living/simple_animal/hostile/megafauna/king/phase2, cast_earthquake))
	TEST_ASSERT(king.stop_automated_movement, "Sanity: the king must stand still while casting")
	var/marks = count_marks(king)
	TEST_ASSERT(marks > 0, "Sanity: the cast must outline the earthquake")
	INVOKE_ASYNC(king, TYPE_PROC_REF(/mob/living/simple_animal/hostile/megafauna/king/phase2, cast_earthquake))
	TEST_ASSERT_EQUAL(count_marks(king), marks, "A second earthquake must not start over a pending one")
	sleep(3)
	TEST_ASSERT(king.stop_automated_movement, "The pending earthquake must keep the king in place")

	king.forceMove(get_step(king, NORTH))
	sleep(3)
	TEST_ASSERT(!king.stop_automated_movement, "A broken cast must let the king walk again")
	TEST_ASSERT(!king.earthquake_casting, "A broken cast must allow the next one")
	TEST_ASSERT_EQUAL(count_marks(king), 0, "A broken cast must clear its ring")

/datum/unit_test/ai_boss_sand_king_single_earthquake/proc/count_marks(atom/center)
	. = 0
	for(var/obj/effect/temp_visual/telegraphing/boss_area/mark in range(KING_EARTHQUAKE_RING_RADIUS + 1, center))
		.++
