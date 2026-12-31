// Тренировка использует отдельное ядро и общие ресурсы нового роя.
/datum/unit_test/antag_training_swarmer/Run()
	var/datum/antag_training_session/session = allocate_training_session(/datum/antag_training_program/creature/swarmer)
	TEST_ASSERT(session.prepare(), "Подготовлен полигон свармеров.")
	var/datum/antag_training_program/creature/swarmer/program = session.program
	var/mob/living/simple_animal/hostile/swarmer/body = session.current_body
	var/datum/team/swarmer_team/team = body.team
	TEST_ASSERT(team?.training && team.swarmer_core, "Дрон входит в учебный рой с ядром.")
	TEST_ASSERT_EQUAL(team.metallic_resources, 150, "У учебного ядра есть стартовый металл.")
	TEST_ASSERT(program.handle_choice(session, body, "Материалы"), "Пульт выдаёт материалы.")
	var/obj/item/stack/sheet/metal/metal = locate() in range(1, body)
	TEST_ASSERT_NOTNULL(metal, "Металл появился около дрона.")
	var/sheet_count = metal.amount
	body.extract_resources(metal)
	TEST_ASSERT_EQUAL(metal.amount, sheet_count - 3, "Дрон перерабатывает три листа за действие.")
	TEST_ASSERT_EQUAL(team.metallic_resources, 153, "Металл поступил в общее хранилище.")
	TEST_ASSERT(team.swarmer_core.swap_class(body, /mob/living/simple_animal/hostile/swarmer/generalist), "Дрон может сменить корпус через ядро.")
	var/mob/living/simple_animal/hostile/swarmer/generalist/replacement = session.avatar_mind.current
	TEST_ASSERT(istype(replacement) && replacement.team == team, "Смена корпуса сохраняет рой и разум участника.")
	TEST_ASSERT_EQUAL(session.current_body, replacement, "Учебный сеанс использует новый корпус свармера.")
	TEST_ASSERT_EQUAL(team.metallic_resources, 133, "Цена корпуса списана с общего счёта.")

// Свармер строит под собой, но другие существа, мебель и машины по-прежнему мешают.
/datum/unit_test/antag_training_swarmer_build/Run()
	var/datum/antag_training_session/session = allocate_training_session(/datum/antag_training_program/creature/swarmer)
	TEST_ASSERT(session.prepare(), "Подготовлен полигон свармеров.")
	var/mob/living/simple_animal/hostile/swarmer/body = session.current_body
	TEST_ASSERT(body.team.swarmer_core.swap_class(body, /mob/living/simple_animal/hostile/swarmer/rover), "Дрон меняет корпус на ровер для мгновенной установки ловушки.")
	body = session.current_body
	var/datum/antag_training_arena/arena = session.arena
	var/turf/build_spot = arena.zones["pve"]["spawn"]
	body.forceMove(build_spot)
	var/datum/action/cooldown/swarmer/build/trap/build_action = locate() in body.swarmer_actions
	TEST_ASSERT_NOTNULL(build_action, "У ровера есть действие строительства ловушки.")
	TEST_ASSERT(arena.construction_error(build_spot, session), "Обычная установка не разрешает строить на клетке с существом.")
	TEST_ASSERT(build_action.turf_build_checks(body, list(build_spot)), "Сам строитель не блокирует свою клетку.")
	var/metal_before = body.team.metallic_resources
	for(var/obstacle_type in list(/mob/living/carbon/human, /obj/structure/table, /obj/machinery/recharger))
		var/atom/movable/obstacle = allocate(obstacle_type, build_spot)
		TEST_ASSERT(!build_action.Activate(), "Препятствие [obstacle_type] блокирует строительство под свармером.")
		TEST_ASSERT_EQUAL(body.team.metallic_resources, metal_before, "Неудачная постройка не расходует металл.")
		qdel(obstacle)
	var/datum/action/cooldown/swarmer/build/transport_hub/hub_action = locate() in body.swarmer_actions
	TEST_ASSERT_NOTNULL(hub_action, "У ровера есть действие строительства хаба с задержкой.")
	INVOKE_ASYNC(hub_action, TYPE_PROC_REF(/datum/action/cooldown/swarmer/build/transport_hub, Activate))
	TEST_ASSERT(body in body.do_afters, "Ровер начал строительство хаба и ожидает его завершения.")
	TEST_ASSERT_EQUAL(body.team.metallic_resources, metal_before - hub_action.action_cost, "Металл списан до ожидания строительства.")
	var/mob/living/carbon/human/late_obstacle = allocate(/mob/living/carbon/human, build_spot)
	TEST_ASSERT(wait_for_var(body.team, "metallic_resources", metal_before, hub_action.build_time + 5 SECONDS), "Появившееся во время строительства существо отменяет постройку с возвратом металла.")
	TEST_ASSERT_NULL(locate(/obj/structure/swarmer/transport_hub) in build_spot, "Хаб не появился поверх другого существа.")
	qdel(late_obstacle)
	var/obj/structure/swarmer/trap/structure = build_action.Activate()
	TEST_ASSERT(istype(structure), "Ровер действительно построил ловушку.")
	TEST_ASSERT_EQUAL(get_turf(structure), build_spot, "Ловушка появилась на клетке строителя.")
	TEST_ASSERT_EQUAL(body.team.metallic_resources, metal_before - build_action.action_cost, "Стоимость постройки списана с учебного роя.")
	TEST_ASSERT_EQUAL(structure.training_owner?.resolve(), session, "Постройка принадлежит учебному сеансу.")
	TEST_ASSERT(WEAKREF(structure) in arena.placed_structures, "Арена учитывает постройку для лимитов и очистки.")
	TEST_ASSERT(!build_action.Activate(), "Нельзя повторно строить поверх существующей постройки.")

/datum/unit_test/antag_training_swarmer_isolated/Run()
	var/datum/team/swarmer_team/round_team = allocate(/datum/team/swarmer_team)
	round_team.training = TRUE
	allocate(/obj/structure/swarmer/core, run_loc_floor_bottom_left, round_team)
	var/datum/antag_training_session/session = allocate_training_session(/datum/antag_training_program/creature/swarmer)
	TEST_ASSERT(session.prepare(), "Подготовлен полигон свармеров.")
	var/mob/living/simple_animal/hostile/swarmer/body = session.current_body
	TEST_ASSERT(body.team != round_team, "Учебный рой отделён от раундового.")
	TEST_ASSERT(body.team.adjust_metal(-20), "Учебный рой расходует свои ресурсы.")
	TEST_ASSERT_EQUAL(round_team.metallic_resources, 150, "Расход на полигоне не меняет запас раундового роя.")

/datum/unit_test/antag_training_swarmer_others/Run()
	var/datum/antag_training_session/session = allocate_training_session(/datum/antag_training_program/creature/swarmer)
	TEST_ASSERT(session.prepare(), "Подготовлен полигон свармеров.")
	var/mob/living/simple_animal/hostile/swarmer/body = session.current_body
	var/obj/item/stack/sheet/metal/foreign_metal = allocate(/obj/item/stack/sheet/metal, run_loc_floor_bottom_left)
	TEST_ASSERT(body.training_consume_refusal(foreign_metal), "Свармер полигона не может переработать предмет снаружи.")
