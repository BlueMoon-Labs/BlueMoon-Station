/// Одна мышь персонажа не везёт, стая из пяти везёт; тяжёлого стая не держит, сверхтяжёлый её давит.
/datum/unit_test/mouse_swarm_carries_rider

/datum/unit_test/mouse_swarm_carries_rider/proc/add_mouse()
	var/mob/living/simple_animal/mouse/mouse = allocate(/mob/living/simple_animal/mouse)
	// мышь не убредает из радиуса сбора стаи, пока тест её ждёт
	mouse.stop_automated_movement = TRUE
	return mouse

/datum/unit_test/mouse_swarm_carries_rider/Run()
	var/mob/living/carbon/human/rider = allocate(/mob/living/carbon/human)
	var/mob/living/simple_animal/mouse/host = add_mouse()
	var/list/mice = list(host)

	host.MouseDrop_T(rider, rider)
	TEST_ASSERT_NULL(rider.buckled, "Одна мышь увезла персонажа")

	for(var/i in 1 to 4)
		mice += add_mouse()
	host.MouseDrop_T(rider, rider)
	TEST_ASSERT_EQUAL(rider.buckled, host, "Стая из пяти мышей не подняла персонажа")
	TEST_ASSERT_NOTNULL(host.GetComponent(/datum/component/mouse_swarm_mount), "Остальные мыши не встали под седока")

	host.unbuckle_mob(rider, TRUE)
	TEST_ASSERT_NULL(host.GetComponent(/datum/component/mouse_swarm_mount), "Стая не распалась, когда седок слез")

	rider.mob_weight = MOB_WEIGHT_HEAVY
	host.MouseDrop_T(rider, rider)
	TEST_ASSERT_NULL(rider.buckled, "Тяжёлый персонаж оседлал стаю мышей")
	for(var/mob/living/simple_animal/mouse/mouse as anything in mice)
		TEST_ASSERT_EQUAL(mouse.stat, CONSCIOUS, "Мышь, разбежавшаяся из-под тяжёлого, пострадала")
		// разбежавшиеся мыши снова у ног седока
		mouse.forceMove(get_turf(rider))

	rider.mob_weight = MOB_WEIGHT_HEAVY_SUPER
	host.MouseDrop_T(rider, rider)
	TEST_ASSERT_NULL(rider.buckled, "Сверхтяжёлый персонаж оседлал стаю мышей")
	for(var/mob/living/simple_animal/mouse/mouse as anything in mice)
		TEST_ASSERT(QDELETED(mouse), "Сверхтяжёлый не раздавил мышь стаи")

/// Седок на звере сидит, а не лежит: лёжа он ехал бы на полной скорости мимо пуль.
/datum/unit_test/mount_keeps_rider_upright

/datum/unit_test/mount_keeps_rider_upright/Run()
	var/mob/living/simple_animal/pet/dog/corgi/mount = allocate(/mob/living/simple_animal/pet/dog/corgi)
	mount.can_buckle = TRUE
	mount.tame = TRUE
	var/mob/living/carbon/human/rider = allocate(/mob/living/carbon/human)
	rider.update_size(0.3)
	rider.set_resting(TRUE, TRUE)
	TEST_ASSERT(rider.lying, "test premise: отдыхающий персонаж должен лежать")

	mount.MouseDrop_T(rider, rider)
	TEST_ASSERT_EQUAL(rider.buckled, mount, "test premise: седок должен оседлать корги")
	TEST_ASSERT(!rider.lying, "Седок лежит на спине зверя")
	TEST_ASSERT(rider.density, "Седок на звере не плотный и пропускает пули")

/// Труп скакуна, который не удаляется, сбрасывает седока, а не служит ему щитом.
/datum/unit_test/dead_mount_drops_rider

/datum/unit_test/dead_mount_drops_rider/Run()
	var/mob/living/simple_animal/pet/dog/corgi/mount = allocate(/mob/living/simple_animal/pet/dog/corgi)
	mount.can_buckle = TRUE
	mount.tame = TRUE
	var/mob/living/carbon/human/rider = allocate(/mob/living/carbon/human)
	rider.update_size(0.3)

	mount.MouseDrop_T(rider, rider)
	TEST_ASSERT_EQUAL(rider.buckled, mount, "test premise: седок должен оседлать корги")
	mount.adjustBruteLoss(mount.maxHealth * 2)
	TEST_ASSERT_EQUAL(mount.stat, DEAD, "test premise: корги должен умереть")
	TEST_ASSERT(!QDELETED(mount), "test premise: труп корги должен остаться")
	TEST_ASSERT_NULL(rider.buckled, "Седок остался на трупе скакуна")
	mount.MouseDrop_T(rider, rider)
	TEST_ASSERT_NULL(rider.buckled, "На труп скакуна удалось сесть повторно")

/// Без рук транспорт не водят: ни безрукий персонаж, ни мышь.
/datum/unit_test/vehicle_needs_driver_arms

/datum/unit_test/vehicle_needs_driver_arms/proc/try_drive(obj/vehicle/ridden/vehicle, mob/living/driver)
	var/turf/start = get_turf(vehicle)
	vehicle.MouseDrop_T(driver, driver)
	TEST_ASSERT_EQUAL(driver.buckled, vehicle, "test premise: [driver] должен сесть на [vehicle]")
	vehicle.relaymove(driver, EAST)
	return get_turf(vehicle) != start

/datum/unit_test/vehicle_needs_driver_arms/Run()
	// Каждый на своём ряду: уехавший спидбайк не должен загородить дорогу следующему
	var/turf/row = run_loc_floor_bottom_left
	var/mob/living/carbon/human/armed = allocate(/mob/living/carbon/human, row)
	var/obj/vehicle/ridden/space/speedbike/bike = allocate(/obj/vehicle/ridden/space/speedbike, row)
	TEST_ASSERT(try_drive(bike, armed), "test premise: персонаж с руками должен уехать на спидбайке")

	row = get_step(row, NORTH)
	var/mob/living/carbon/human/armless = allocate(/mob/living/carbon/human, row)
	for(var/zone in list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM))
		var/obj/item/bodypart/arm = armless.get_bodypart(zone)
		arm.drop_limb()
		qdel(arm)
	TEST_ASSERT_EQUAL(armless.get_num_arms(), 0, "test premise: у персонажа не должно остаться рук")
	var/obj/vehicle/ridden/space/speedbike/armless_bike = allocate(/obj/vehicle/ridden/space/speedbike, row)
	TEST_ASSERT(!try_drive(armless_bike, armless), "Безрукий персонаж уехал на спидбайке")

	row = get_step(row, NORTH)
	var/mob/living/simple_animal/mouse/mouse = allocate(/mob/living/simple_animal/mouse, row)
	var/obj/vehicle/ridden/space/speedbike/mouse_bike = allocate(/obj/vehicle/ridden/space/speedbike, row)
	TEST_ASSERT(!try_drive(mouse_bike, mouse), "Мышь уехала на спидбайке")

/// Картонный танк водит тот, у кого есть руки; мышь внутри не рулит.
/datum/unit_test/cardboard_tank_needs_driver_arms
	var/area/test_area
	var/saved_gravity

/datum/unit_test/cardboard_tank_needs_driver_arms/Run()
	// На резервационном z нет гравитации, а танк без неё не едет вовсе
	test_area = get_area(run_loc_floor_bottom_left)
	saved_gravity = test_area.has_gravity
	test_area.has_gravity = STANDARD_GRAVITY
	var/obj/vehicle/sealed/cardboard_tank/tank = allocate(/obj/vehicle/sealed/cardboard_tank)
	var/turf/start = get_turf(tank)
	var/mob/living/simple_animal/mouse/mouse = allocate(/mob/living/simple_animal/mouse)
	tank.mob_enter(mouse)
	TEST_ASSERT(tank.is_driver(mouse), "test premise: мышь должна сесть за руль танка")
	tank.relaymove(mouse, EAST)
	TEST_ASSERT_EQUAL(get_turf(tank), start, "Мышь уехала на картонном танке")

	tank.mob_exit(mouse)
	var/mob/living/carbon/human/driver = allocate(/mob/living/carbon/human)
	tank.mob_enter(driver)
	TEST_ASSERT(tank.is_driver(driver), "test premise: персонаж должен сесть за руль танка")
	tank.relaymove(driver, EAST)
	TEST_ASSERT(get_turf(tank) != start, "Персонаж с руками не смог поехать на картонном танке")

/datum/unit_test/cardboard_tank_needs_driver_arms/Destroy()
	if(test_area)
		test_area.has_gravity = saved_gravity
	return ..()

// CI: зелье не тратится издали, на занятом или уже быстром транспорте; улучшение одноразовое.
/datum/unit_test/vehicle_speed_potion_limits/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/vehicle/ridden/scooter/vehicle = allocate(/obj/vehicle/ridden/scooter)
	var/datum/component/riding/riding = vehicle.GetComponent(/datum/component/riding)
	var/initial_delay = riding.vehicle_move_delay
	var/obj/item/slimepotion/speed/potion = allocate(/obj/item/slimepotion/speed)

	potion.afterattack(vehicle, user, FALSE)
	TEST_ASSERT(!QDELETED(potion), "Зелье потратилось при нанесении издали")
	TEST_ASSERT_EQUAL(riding.vehicle_move_delay, initial_delay, "Транспорт ускорился издали")
	TEST_ASSERT_EQUAL(riding.speed_potion_move_delay, INFINITY, "Ускорение зелья применилось издали")

	TEST_ASSERT(vehicle.buckle_mob(user), "Персонаж не сел на самокат для проверки зелья")
	potion.afterattack(vehicle, user, TRUE)
	TEST_ASSERT(!QDELETED(potion), "Зелье потратилось на занятый транспорт")
	TEST_ASSERT_EQUAL(riding.vehicle_move_delay, initial_delay, "Занятый транспорт ускорился")
	TEST_ASSERT_EQUAL(riding.speed_potion_move_delay, INFINITY, "Занятый транспорт получил ускорение зелья")
	TEST_ASSERT(!(vehicle.obj_flags & SPEED_POTION_EFFECT), "Занятый транспорт получил отметку улучшения")

	vehicle.unbuckle_mob(user)
	potion.afterattack(vehicle, user, TRUE)
	TEST_ASSERT(QDELETED(potion), "Зелье не израсходовалось на подходящий транспорт")
	TEST_ASSERT(vehicle.obj_flags & SPEED_POTION_EFFECT, "Транспорт не получил отметку улучшения")
	var/expected_delay = round(CONFIG_GET(number/movedelay/run_delay) * 0.85, 0.01)
	TEST_ASSERT_EQUAL(riding.speed_potion_move_delay, expected_delay, "Зелье не привязало скорость к базовому бегу")
	TEST_ASSERT_EQUAL(riding.vehicle_move_delay, initial_delay, "Зелье перезаписало базовую скорость транспорта")
	TEST_ASSERT_EQUAL(riding.get_step_cost(FALSE), max(world.tick_lag, expected_delay), "Улучшение не изменило фактическую задержку шага")

	var/obj/item/slimepotion/speed/second_potion = allocate(/obj/item/slimepotion/speed)
	second_potion.afterattack(vehicle, user, TRUE)
	TEST_ASSERT(!QDELETED(second_potion), "Зелье потратилось на повторное улучшение")
	TEST_ASSERT_EQUAL(riding.speed_potion_move_delay, expected_delay, "Повторное улучшение изменило скорость")

	var/obj/vehicle/ridden/space/speedbike/fast_vehicle = allocate(/obj/vehicle/ridden/space/speedbike)
	second_potion.afterattack(fast_vehicle, user, TRUE)
	TEST_ASSERT(!QDELETED(second_potion), "Зелье потратилось на уже быстрый спидбайк")
	TEST_ASSERT(!(fast_vehicle.obj_flags & SPEED_POTION_EFFECT), "Спидбайк получил бесполезное улучшение")

// CI: ввод направления и обновление деталей не сбрасывают улучшение колёсного транспорта.
/datum/unit_test/vehicle_speed_potion_survives_speed_recalculation/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/expected_delay = round(CONFIG_GET(number/movedelay/run_delay) * 0.85, 0.01)
	for(var/vehicle_type in list(/obj/vehicle/ridden/wheelchair, /obj/vehicle/ridden/wheelchair/motorized, /obj/vehicle/ridden/secway))
		var/obj/vehicle/ridden/vehicle = allocate(vehicle_type)
		var/datum/component/riding/riding = vehicle.GetComponent(/datum/component/riding)
		var/obj/item/slimepotion/speed/potion = allocate(/obj/item/slimepotion/speed)
		if(istype(vehicle, /obj/vehicle/ridden/wheelchair))
			potion.afterattack(vehicle, user, TRUE)
			TEST_ASSERT(!QDELETED(potion), "Зелье потратилось на кресло с нулевой задержкой")
		if(istype(vehicle, /obj/vehicle/ridden/wheelchair/motorized))
			var/obj/vehicle/ridden/wheelchair/motorized/motorized = vehicle
			motorized.power_cell = allocate(/obj/item/stock_parts/cell/high, motorized)
		if(istype(vehicle, /obj/vehicle/ridden/secway))
			vehicle.inserted_key = allocate(/obj/item/key/security, vehicle)

		TEST_ASSERT(vehicle.buckle_mob(user), "Персонаж не сел на транспорт перед пересчётом скорости")
		vehicle.relaymove(user, EAST)
		vehicle.unbuckle_mob(user)
		potion.afterattack(vehicle, user, TRUE)
		TEST_ASSERT(QDELETED(potion), "Зелье не ускорило транспорт после первого ввода направления")
		TEST_ASSERT(vehicle.buckle_mob(user), "Персонаж не сел на улучшенный транспорт")
		vehicle.relaymove(user, EAST)
		TEST_ASSERT_EQUAL(riding.get_step_cost(FALSE), max(world.tick_lag, expected_delay), "Ввод направления сбросил ускорение зелья")
		TEST_ASSERT_EQUAL(riding.get_step_cost(TRUE), max(world.tick_lag, expected_delay * SQRT_2), "Диагональный шаг потерял ускорение зелья")
		if(istype(vehicle, /obj/vehicle/ridden/wheelchair/motorized))
			var/obj/vehicle/ridden/wheelchair/motorized/motorized = vehicle
			motorized.refresh_parts()
			TEST_ASSERT_EQUAL(riding.get_step_cost(FALSE), max(world.tick_lag, expected_delay), "Обновление деталей сбросило ускорение зелья")
		if(istype(vehicle, /obj/vehicle/ridden/secway))
			var/obj/vehicle/ridden/secway/secway = vehicle
			secway.chargespeed = expected_delay / 2
			user.combat_flags |= COMBAT_FLAG_SPRINT_TOGGLED
			vehicle.relaymove(user, EAST)
			user.combat_flags &= ~COMBAT_FLAG_SPRINT_TOGGLED
			TEST_ASSERT_EQUAL(riding.get_step_cost(FALSE), max(world.tick_lag, secway.chargespeed), "Зелье замедлило более быстрый режим транспорта")
		vehicle.unbuckle_mob(user)

// CI: подбор и повторное размещение скейта сохраняют скорость, цвет и одноразовость зелья.
/datum/unit_test/skateboard_speed_potion_survives_pickup/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/vehicle/ridden/scooter/skateboard/board = allocate(/obj/vehicle/ridden/scooter/skateboard)
	var/datum/component/riding/riding = board.GetComponent(/datum/component/riding)
	var/initial_delay = riding.vehicle_move_delay
	var/obj/item/slimepotion/speed/potion = allocate(/obj/item/slimepotion/speed)
	potion.afterattack(board, user, TRUE)
	TEST_ASSERT(QDELETED(potion), "Зелье не израсходовалось на самодельный скейт")
	var/expected_delay = round(CONFIG_GET(number/movedelay/run_delay) * 0.85, 0.01)
	var/obj/item/slimepotion/speed/second_potion = allocate(/obj/item/slimepotion/speed)
	for(var/cycle in 1 to 2)
		usr = user
		board.MouseDrop(user)
		usr = null
		TEST_ASSERT(QDELETED(board), "Скейт не превратился в переносимый предмет")
		var/obj/item/melee/skateboard/item_board = locate(/obj/item/melee/skateboard) in user.held_items
		TEST_ASSERT_NOTNULL(item_board, "Подобранный скейт не оказался в руках")
		allocated += item_board
		TEST_ASSERT_EQUAL(item_board.board_move_delay, initial_delay, "Подбор потерял базовую скорость доски")
		TEST_ASSERT_EQUAL(item_board.speed_potion_move_delay, expected_delay, "Подбор потерял ускорение зелья")
		TEST_ASSERT(item_board.obj_flags & SPEED_POTION_EFFECT, "Переносимая доска потеряла отметку улучшения")
		TEST_ASSERT_EQUAL(item_board.atom_colours?[FIXED_COLOUR_PRIORITY], "#FF0000", "Переносимая доска потеряла цвет зелья")

		item_board.attack_self(user)
		TEST_ASSERT(QDELETED(item_board), "Размещение не удалило переносимую доску")
		board = user.buckled
		TEST_ASSERT(istype(board), "Персонаж не сел на повторно размещённый скейт")
		allocated += board
		riding = board.GetComponent(/datum/component/riding)
		TEST_ASSERT_EQUAL(riding.vehicle_move_delay, initial_delay, "Размещение изменило базовую скорость доски")
		TEST_ASSERT_EQUAL(riding.speed_potion_move_delay, expected_delay, "Initialize сбросил улучшение доски")
		TEST_ASSERT_EQUAL(riding.get_step_cost(FALSE), max(world.tick_lag, expected_delay), "Размещённый скейт потерял ускорение")
		TEST_ASSERT(board.obj_flags & SPEED_POTION_EFFECT, "Размещённый скейт потерял отметку улучшения")
		TEST_ASSERT_EQUAL(board.atom_colours?[FIXED_COLOUR_PRIORITY], "#FF0000", "Размещённый скейт потерял цвет зелья")
		user.toggle_move_intent()
		TEST_ASSERT_EQUAL(riding.get_step_cost(FALSE), max(world.tick_lag, expected_delay + riding.walk_move_delay), "Зелье отменило замедление безопасной езды")
		user.toggle_move_intent()
		board.unbuckle_mob(user)
		second_potion.afterattack(board, user, TRUE)
		TEST_ASSERT(!QDELETED(second_potion), "После переноса удалось повторно улучшить скейт")

// CI: ходьба действительно замедляет доску, но не меняет её базовую скорость и не вызывает аварий.
/datum/unit_test/skateboard_walk_mode_and_crash_cooldown/Run()
	var/obj/vehicle/ridden/scooter/skateboard/board = allocate(/obj/vehicle/ridden/scooter/skateboard)
	var/obj/vehicle/ridden/scooter/skateboard/pro/pro_board = allocate(/obj/vehicle/ridden/scooter/skateboard/pro)
	var/obj/vehicle/ridden/scooter/skateboard/hoverboard/hoverboard = allocate(/obj/vehicle/ridden/scooter/skateboard/hoverboard)
	var/datum/component/riding/riding = board.GetComponent(/datum/component/riding)
	var/datum/component/riding/pro_riding = pro_board.GetComponent(/datum/component/riding)
	var/datum/component/riding/hover_riding = hoverboard.GetComponent(/datum/component/riding)
	TEST_ASSERT_EQUAL(riding.vehicle_move_delay, 1.5, "Самодельный скейт не получил задержку /tg")
	TEST_ASSERT_EQUAL(pro_riding.vehicle_move_delay, 1, "Профессиональный скейт потерял свою скорость")
	TEST_ASSERT_EQUAL(hover_riding.vehicle_move_delay, 1, "Ховерборд потерял свою скорость")

	var/mob/living/carbon/human/rider = allocate(/mob/living/carbon/human)
	TEST_ASSERT(board.buckle_mob(rider), "Персонаж не сел на скейт")
	for(var/cycle in 1 to 3)
		rider.toggle_move_intent()
		TEST_ASSERT(abs(riding.get_step_cost(FALSE) - max(world.tick_lag, 2.1)) < 0.001, "Режим ходьбы неверно замедляет скейт")
		TEST_ASSERT(abs(riding.get_step_cost(TRUE) - max(world.tick_lag, 2.1 * SQRT_2)) < 0.001, "Безопасная езда неверно учитывает диагональ")
		rider.toggle_move_intent()
		TEST_ASSERT_EQUAL(riding.get_step_cost(FALSE), max(world.tick_lag, 1.5), "После переключения режима осталось лишнее замедление")
	TEST_ASSERT_EQUAL(riding.vehicle_move_delay, 1.5, "Переключения режима изменили базовую скорость скейта")

	var/obj/structure/closet/obstacle = allocate(/obj/structure/closet, get_step(run_loc_floor_bottom_left, EAST))
	rider.toggle_move_intent()
	board.Bump(obstacle)
	TEST_ASSERT_EQUAL(rider.buckled, board, "Безопасное столкновение сбросило седока")
	TEST_ASSERT_EQUAL(rider.getStaminaLoss(), 0, "Безопасное столкновение потратило стамину")

	rider.toggle_move_intent()
	board.Bump(obstacle)
	TEST_ASSERT_EQUAL(rider.buckled, board, "Одно столкновение с препятствием сбросило свежего седока")
	var/stamina_after_crash = rider.getStaminaLoss()
	TEST_ASSERT(stamina_after_crash > 0, "Быстрое столкновение не потратило стамину")
	board.Bump(obstacle)
	TEST_ASSERT_EQUAL(rider.buckled, board, "Повторный Bump обошёл задержку между авариями")
	TEST_ASSERT_EQUAL(rider.getStaminaLoss(), stamina_after_crash, "Повторный Bump повторно потратил стамину")

// CI: крит и смерть сбрасывают седока даже с неподвижного транспорта.
/datum/unit_test/vehicle_critical_rider_dismount/Run()
	for(var/vehicle_type in list(/obj/vehicle/ridden/scooter, /obj/vehicle/ridden/lavaboat/dragon/gladiator, /obj/vehicle/ridden/wheelchair))
		var/obj/vehicle/ridden/vehicle = allocate(vehicle_type)
		var/mob/living/carbon/human/rider = allocate(/mob/living/carbon/human)
		TEST_ASSERT(vehicle.buckle_mob(rider), "Персонаж не сел на [vehicle_type]")
		rider.adjustBruteLoss(rider.maxHealth - rider.crit_threshold + 1)
		TEST_ASSERT(rider.health <= rider.crit_threshold, "Персонаж не попал в крит")
		TEST_ASSERT_NULL(rider.buckled, "Крит не сбросил седока с неподвижного транспорта")
		TEST_ASSERT(!vehicle.is_occupant(rider), "Седок остался в списке пассажиров")
		TEST_ASSERT_EQUAL(rider.pixel_x, 0, "После высадки остался сдвиг по X")
		TEST_ASSERT_EQUAL(rider.pixel_y, 0, "После высадки остался сдвиг по Y")

	var/obj/vehicle/ridden/scooter/vehicle = allocate(/obj/vehicle/ridden/scooter)
	var/mob/living/carbon/human/dying = allocate(/mob/living/carbon/human)
	TEST_ASSERT(vehicle.buckle_mob(dying), "Персонаж не сел перед проверкой смерти")
	dying.death()
	TEST_ASSERT_NULL(dying.buckled, "Мёртвый седок остался на транспорте")

// CI: отказ в посадке оглушённого пассажира не делает пустое моторизованное кресло плотным.
/datum/unit_test/motorized_wheelchair_rejected_rider_density/Run()
	var/obj/vehicle/ridden/wheelchair/motorized/chair = allocate(/obj/vehicle/ridden/wheelchair/motorized)
	var/mob/living/carbon/human/rider = allocate(/mob/living/carbon/human)
	TEST_ASSERT(!chair.density, "Пустое кресло изначально плотное")
	TEST_ASSERT(chair.buckle_mob(rider), "Здоровый пассажир не сел в кресло")
	TEST_ASSERT_EQUAL(rider.buckled, chair, "Здоровый пассажир не остался в кресле")
	TEST_ASSERT(chair.density, "Занятое кресло не стало плотным")
	chair.unbuckle_mob(rider)
	TEST_ASSERT(!chair.density, "После высадки пустое кресло осталось плотным")
	rider.Stun(1 MINUTES)
	chair.buckle_mob(rider, force = TRUE)
	TEST_ASSERT_NULL(rider.buckled, "Оглушённый пассажир остался в кресле после попытки посадки")
	TEST_ASSERT(!chair.is_occupant(rider), "Отклонённый пассажир остался в списке пассажиров")
	TEST_ASSERT(!chair.density, "После отказа в посадке пустое кресло стало плотным")

// CI: все виды оглушения высаживают пассажира, но не неудачная попытка оглушить и не обычное замедление.
/datum/unit_test/vehicle_stunned_rider_dismount/Run()
	var/obj/vehicle/ridden/scooter/vehicle = allocate(/obj/vehicle/ridden/scooter)
	var/list/statuses = list(STATUS_EFFECT_STUN, STATUS_EFFECT_KNOCKDOWN, STATUS_EFFECT_IMMOBILIZED, STATUS_EFFECT_PARALYZED, STATUS_EFFECT_DAZED, STATUS_EFFECT_UNCONSCIOUS, STATUS_EFFECT_SLEEPING, STATUS_EFFECT_STAGGERED)
	for(var/status_type in statuses)
		var/mob/living/carbon/human/rider = allocate(/mob/living/carbon/human)
		TEST_ASSERT(vehicle.buckle_mob(rider), "Седок не сел перед [status_type]")
		rider.apply_status_effect(status_type, 1 MINUTES, FALSE)
		TEST_ASSERT_NULL(rider.buckled, "[status_type] не высадил пассажира при отключённом обновлении подвижности")
		TEST_ASSERT(!vehicle.is_occupant(rider), "После [status_type] остался пассажир в списке")
		TEST_ASSERT_EQUAL(rider.pixel_x, 0, "После [status_type] остался сдвиг по X")
		TEST_ASSERT_EQUAL(rider.pixel_y, 0, "После [status_type] остался сдвиг по Y")
	var/mob/living/carbon/human/immune = allocate(/mob/living/carbon/human)
	TEST_ASSERT(vehicle.buckle_mob(immune), "Не сел седок для проверки иммунитета")
	ADD_TRAIT(immune, TRAIT_STUNIMMUNE, "unit_test")
	immune.Stun(1 MINUTES)
	TEST_ASSERT_EQUAL(immune.buckled, vehicle, "Иммунитет к стану не защитил от высадки")
	REMOVE_TRAIT(immune, TRAIT_STUNIMMUNE, "unit_test")
	immune.Stun(0)
	TEST_ASSERT_EQUAL(immune.buckled, vehicle, "Нулевой стан высадил пассажира")
	immune.apply_status_effect(STATUS_EFFECT_SLOWED, 1 MINUTES, 1)
	TEST_ASSERT_EQUAL(immune.buckled, vehicle, "Обычное замедление высадило пассажира")
	immune.Stun(1 MINUTES)
	TEST_ASSERT_NULL(immune.buckled, "Применённый через Stun стан не высадил пассажира")
	var/mob/living/carbon/human/exhausted = allocate(/mob/living/carbon/human)
	TEST_ASSERT(vehicle.buckle_mob(exhausted), "Не сел седок для проверки стамина-крита")
	exhausted.adjustStaminaLoss(STAMINA_CRIT + 1)
	exhausted.update_stamina()
	TEST_ASSERT(exhausted.combat_flags & COMBAT_FLAG_HARD_STAMCRIT, "Не наступил стамина-крит")
	TEST_ASSERT_NULL(exhausted.buckled, "Стамина-крит не высадил пассажира")

// CI: скорость доски гладиатора на станции составляет 40% от скорости вне станции.
/datum/unit_test/gladiator_surfboard_station_speed
	var/datum/space_level/test_level
	var/list/previous_traits

/datum/unit_test/gladiator_surfboard_station_speed/Destroy()
	if(test_level)
		test_level.traits = previous_traits
	return ..()

/datum/unit_test/gladiator_surfboard_station_speed/Run()
	var/obj/vehicle/ridden/lavaboat/dragon/gladiator/board = allocate(/obj/vehicle/ridden/lavaboat/dragon/gladiator)
	var/datum/component/riding/riding = board.GetComponent(/datum/component/riding)
	test_level = SSmapping.get_level(board.z)
	previous_traits = test_level.traits
	test_level.traits = previous_traits.Copy()
	test_level.traits[ZTRAIT_STATION] = FALSE
	var/cardinal_cost = riding.get_step_cost(FALSE)
	var/diagonal_cost = riding.get_step_cost(TRUE)
	test_level.traits[ZTRAIT_STATION] = TRUE
	TEST_ASSERT(abs(riding.get_step_cost(FALSE) - cardinal_cost / 0.4) < 0.001, "На станции неверная скорость прямого шага")
	TEST_ASSERT(abs(riding.get_step_cost(TRUE) - diagonal_cost / 0.4) < 0.001, "На станции неверная скорость диагонального шага")
	test_level.traits[ZTRAIT_STATION] = FALSE
	TEST_ASSERT_EQUAL(riding.get_step_cost(FALSE), cardinal_cost, "При выезде со станции скорость не восстановилась")
	TEST_ASSERT_EQUAL(riding.get_step_cost(TRUE), diagonal_cost, "При выезде со станции диагональная скорость не восстановилась")

// CI: при наезде на персонажа падает даже свежий седок устойчивого ховерборда.
/datum/unit_test/skateboard_collision_drops_rider/Run()
	var/obj/vehicle/ridden/scooter/skateboard/hoverboard/board = allocate(/obj/vehicle/ridden/scooter/skateboard/hoverboard)
	var/mob/living/carbon/human/rider = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, EAST))
	TEST_ASSERT(board.buckle_mob(rider), "Персонаж не сел на ховерборд")
	board.Bump(victim)
	TEST_ASSERT_NULL(rider.buckled, "Наезд на персонажа не сбросил свежего седока")
	TEST_ASSERT(rider.IsKnockdown(), "Слетевший седок не был сбит с ног")
	TEST_ASSERT(victim.IsKnockdown(), "Наезд не сбил пострадавшего с ног")
