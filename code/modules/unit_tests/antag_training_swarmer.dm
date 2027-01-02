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

/datum/unit_test/swarmer_class_carrier
	var/change = "accepted"
	var/triggered = FALSE
	var/nested_result = FALSE
	var/nested_signal = FALSE
	var/obj/structure/swarmer/core/core
	var/obj/item/mmi/carrier

/datum/unit_test/swarmer_class_carrier/Destroy()
	core = null
	carrier = null
	return ..()

/datum/unit_test/swarmer_class_carrier/proc/change_transfer(datum/mind/person, mob/living/simple_animal/hostile/swarmer/destination, mob/living/simple_animal/hostile/swarmer/source)
	SIGNAL_HANDLER
	allocated |= destination
	if(triggered)
		nested_signal = TRUE
		return COMPONENT_STOP_MIND_TRANSFER
	triggered = TRUE
	switch(change)
		if("blocked")
			return COMPONENT_STOP_MIND_TRANSFER
		if("carrier")
			carrier.forceMove(run_loc_floor_top_right)
		if("destination")
			destination.forceMove(run_loc_floor_top_right)
		if("source")
			source.forceMove(run_loc_floor_top_right)
		if("occupied")
			destination.mind_initialize()
			allocated |= destination.mind
		if("reentrant")
			nested_result = core.swap_class(source, /mob/living/simple_animal/hostile/swarmer/generalist)
		if("carrier_motion", "carrier_motion_stolen")
			RegisterSignal(carrier, COMSIG_MOVABLE_MOVED, PROC_REF(interrupt_carrier_motion))

/datum/unit_test/swarmer_class_carrier/proc/interrupt_carrier_motion(datum/source)
	SIGNAL_HANDLER
	var/mob/living/simple_animal/hostile/swarmer/generalist/destination = carrier.loc
	if(!istype(destination))
		return
	if(change == "carrier_motion")
		destination.forceMove(run_loc_floor_top_right)
	else
		carrier.forceMove(run_loc_floor_top_right)

/datum/unit_test/swarmer_class_carrier/Run()
	var/datum/team/swarmer_team/team = allocate(/datum/team/swarmer_team)
	team.training = TRUE
	core = allocate(/obj/structure/swarmer/core, run_loc_floor_bottom_left, team)
	var/mob/living/simple_animal/hostile/swarmer/basic/body = allocate(/mob/living/simple_animal/hostile/swarmer/basic, run_loc_floor_bottom_left, team)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated |= person
	carrier = allocate(/obj/item/mmi, body)
	carrier.brain = new(carrier)
	carrier.brainmob = new(carrier)
	carrier.brainmob.container = carrier
	carrier.brainmob.set_stat(CONSCIOUS)
	body.mmi = carrier
	var/obj/item/organ/brain/original = carrier.brain
	var/mob/living/brain/resident = carrier.brainmob
	var/metal_before = team.metallic_resources
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(change_transfer))
	var/result = core.swap_class(body, /mob/living/simple_animal/hostile/swarmer/generalist)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	UnregisterSignal(carrier, COMSIG_MOVABLE_MOVED)
	allocated |= team.bodies
	TEST_ASSERT(triggered, "Смена корпуса не дошла до предварительного сигнала.")
	TEST_ASSERT(!QDELETED(carrier) && carrier.brain == original && !QDELETED(original) && original.loc == carrier && carrier.brainmob == resident && !QDELETED(resident) && resident.loc == carrier, "Смена корпуса заменила или уничтожила ММИ, мозг либо его моба.")
	TEST_ASSERT(!resident.mind && !resident.key && !resident.client, "Смена корпуса продублировала личность в ММИ.")
	if(change == "accepted" || change == "reentrant")
		var/mob/living/simple_animal/hostile/swarmer/generalist/replacement = person.current
		TEST_ASSERT(result && istype(replacement) && replacement.mind == person && QDELETED(body), "Успешная смена не передала личность в единственный новый корпус.")
		TEST_ASSERT(replacement.mmi == carrier && carrier.loc == replacement, "Новый корпус не получил исходный физический ММИ.")
		TEST_ASSERT_EQUAL(team.metallic_resources, metal_before - replacement.swap_resource_cost, "Цена успешной смены списана неверно.")
		TEST_ASSERT(!nested_result && !nested_signal, "Повторный вход начал вторую смену корпуса.")
		return
	TEST_ASSERT(!result && !QDELETED(body) && body.mind == person && person.current == body, "Отказ смены удалил исходный корпус или забрал личность.")
	TEST_ASSERT_EQUAL(team.metallic_resources, metal_before, "Отказ смены израсходовал металл.")
	TEST_ASSERT(!body.mob_transforming, "После отказа осталась блокировка смены корпуса.")
	if(change == "carrier" || change == "carrier_motion_stolen")
		TEST_ASSERT_EQUAL(carrier.loc, run_loc_floor_top_right, "Отказ забрал ММИ у внешнего обработчика.")
		TEST_ASSERT_NULL(body.mmi, "После внешнего перемещения корпус сохранил устаревшую ссылку на ММИ.")
	else
		TEST_ASSERT(body.mmi == carrier && carrier.loc == body, "Отказ не сохранил ММИ в исходном корпусе.")
	for(var/mob/living/simple_animal/hostile/swarmer/remaining as anything in team.bodies)
		TEST_ASSERT(remaining == body || (change == "occupied" && remaining.mind && remaining.mind != person), "После отказа осталась свободная заготовка корпуса.")

/datum/unit_test/swarmer_class_carrier/blocked
	change = "blocked"

/datum/unit_test/swarmer_class_carrier/carrier
	change = "carrier"

/datum/unit_test/swarmer_class_carrier/destination
	change = "destination"

/datum/unit_test/swarmer_class_carrier/source
	change = "source"

/datum/unit_test/swarmer_class_carrier/occupied
	change = "occupied"

/datum/unit_test/swarmer_class_carrier/reentrant
	change = "reentrant"

/datum/unit_test/swarmer_class_carrier/carrier_motion
	change = "carrier_motion"

/datum/unit_test/swarmer_class_carrier/carrier_motion_stolen
	change = "carrier_motion_stolen"

/datum/unit_test/swarmer_class_carrier/training_blocked
	change = "blocked"

/datum/unit_test/swarmer_class_carrier/training_blocked/Run()
	var/datum/antag_training_session/session = allocate_training_session(/datum/antag_training_program/creature/swarmer)
	TEST_ASSERT(session.prepare(), "Подготовлен полигон свармеров.")
	var/mob/living/simple_animal/hostile/swarmer/body = session.current_body
	var/datum/antag_training_program/creature/swarmer/program = session.program
	var/datum/team/swarmer_team/team = body.team
	core = team.swarmer_core
	var/metal_before = team.metallic_resources
	RegisterSignal(body.mind, COMSIG_PRE_MIND_TRANSFER, PROC_REF(change_transfer))
	var/result = core.swap_class(body, /mob/living/simple_animal/hostile/swarmer/generalist)
	UnregisterSignal(session.avatar_mind, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(triggered && !result && !QDELETED(body), "Отказ учебной смены удалил исходный корпус.")
	TEST_ASSERT(session.current_body == body && program.body_ref?.resolve() == body && session.avatar_mind.current == body, "Отказ учебной смены привязал сеанс или программу к заготовке.")
	TEST_ASSERT_EQUAL(team.metallic_resources, metal_before, "Отказ учебной смены израсходовал ресурсы роя.")

// Проверяем настоящий путь пересборки, включая сигналы до передачи личности и при движении ММИ.
/datum/unit_test/swarmer_borg_carrier
	var/change = "accepted"
	var/triggered = FALSE
	var/nested_signal = FALSE
	var/mob/living/simple_animal/hostile/swarmer/attacker
	var/obj/item/mmi/carrier

/datum/unit_test/swarmer_borg_carrier/Destroy()
	attacker = null
	carrier = null
	return ..()

/datum/unit_test/swarmer_borg_carrier/proc/change_transfer(datum/mind/person, mob/living/simple_animal/hostile/swarmer/destination, mob/living/silicon/robot/source)
	SIGNAL_HANDLER
	allocated |= destination
	if(triggered)
		nested_signal = TRUE
		return COMPONENT_STOP_MIND_TRANSFER
	triggered = TRUE
	switch(change)
		if("blocked")
			return COMPONENT_STOP_MIND_TRANSFER
		if("carrier")
			carrier.forceMove(run_loc_floor_top_right)
		if("source")
			source.forceMove(run_loc_floor_top_right)
		if("source_deleted")
			qdel(source)
		if("destination")
			destination.forceMove(run_loc_floor_top_right)
		if("destination_deleted")
			qdel(destination)
		if("occupied")
			destination.mind_initialize()
			allocated |= destination.mind
		if("core")
			attacker.team.swarmer_core = null
		if("reentrant")
			INVOKE_ASYNC(attacker, TYPE_PROC_REF(/mob/living/simple_animal/hostile/swarmer, try_convert), source)
		if("carrier_motion", "carrier_motion_stolen", "carrier_motion_deleted")
			RegisterSignal(carrier, COMSIG_MOVABLE_MOVED, PROC_REF(interrupt_carrier_motion))

/datum/unit_test/swarmer_borg_carrier/proc/interrupt_carrier_motion(datum/source)
	SIGNAL_HANDLER
	var/mob/living/simple_animal/hostile/swarmer/combat/destination = carrier.loc
	if(!istype(destination))
		return
	if(change == "carrier_motion")
		destination.forceMove(run_loc_floor_top_right)
	else if(change == "carrier_motion_deleted")
		qdel(destination)
	else
		carrier.forceMove(run_loc_floor_top_right)

/datum/unit_test/swarmer_borg_carrier/Run()
	var/datum/team/swarmer_team/team = allocate(/datum/team/swarmer_team)
	team.training = TRUE
	allocate(/obj/structure/swarmer/core, run_loc_floor_bottom_left, team)
	attacker = allocate(/mob/living/simple_animal/hostile/swarmer/basic, run_loc_floor_bottom_left, team)
	// Ускоряем только ожидание тестового моба, сам игровой путь остаётся прежним.
	attacker.cached_multiplicative_actions_slowdown = 0
	var/mob/living/silicon/robot/body = allocate(/mob/living/silicon/robot, run_loc_floor_bottom_left)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated |= person
	carrier = body.mmi
	TEST_ASSERT_NOTNULL(carrier, "Исходный борг не получил штатный ММИ.")
	var/obj/item/organ/brain/original = carrier.brain
	var/mob/living/brain/resident = carrier.brainmob
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(change_transfer))
	attacker.try_convert(body)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	UnregisterSignal(carrier, COMSIG_MOVABLE_MOVED)
	allocated |= team.bodies
	TEST_ASSERT(triggered, "Пересборка не дошла до предварительного сигнала.")
	TEST_ASSERT(!QDELETED(carrier) && carrier.brain == original && !QDELETED(original) && original.loc == carrier && carrier.brainmob == resident && !QDELETED(resident) && resident.loc == carrier, "Пересборка заменила или уничтожила ММИ, мозг либо его моба.")
	TEST_ASSERT(!resident.mind && !resident.key && !resident.client, "Пересборка продублировала личность в ММИ.")
	if(change == "accepted" || change == "reentrant")
		var/mob/living/simple_animal/hostile/swarmer/combat/replacement = person.current
		TEST_ASSERT(istype(replacement) && replacement.mind == person && QDELETED(body), "Пересборка не передала личность в единственный новый корпус.")
		TEST_ASSERT(replacement.mmi == carrier && carrier.loc == replacement, "Новый корпус не получил исходный физический ММИ.")
		TEST_ASSERT(person.has_antag_datum(/datum/antagonist/swarmer), "Успешная пересборка не выдала роль роя.")
		TEST_ASSERT(!nested_signal, "Повторный вход начал вторую пересборку.")
		return
	if(change == "source_deleted")
		TEST_ASSERT(QDELETED(body) && !person.current && carrier.loc == run_loc_floor_bottom_left, "Внешнее уничтожение источника потеряло носитель или создало управляемую заготовку.")
		TEST_ASSERT_EQUAL(length(team.bodies), 1, "После уничтожения источника осталась заготовка.")
		return
	TEST_ASSERT(!QDELETED(body) && body.mind == person && person.current == body, "Отказ пересборки удалил исходного борга или забрал личность.")
	TEST_ASSERT(!body.mob_transforming, "После отказа осталась блокировка пересборки.")
	TEST_ASSERT(!person.has_antag_datum(/datum/antagonist/swarmer), "Отказ пересборки выдал роль роя.")
	if(change == "carrier_motion_deleted")
		TEST_ASSERT_NULL(body.mmi, "Борг сохранил ссылку на ММИ, выпущенный уничтоженной заготовкой.")
		TEST_ASSERT_EQUAL(carrier.loc, run_loc_floor_bottom_left, "Уничтоженная заготовка не выпустила исходный ММИ.")
	else if(change == "carrier" || change == "carrier_motion_stolen")
		TEST_ASSERT_EQUAL(carrier.loc, run_loc_floor_top_right, "Отказ забрал ММИ у внешнего обработчика.")
		TEST_ASSERT_NULL(body.mmi, "После внешнего перемещения борг сохранил устаревшую ссылку на ММИ.")
	else
		TEST_ASSERT(body.mmi == carrier && carrier.loc == body, "Отказ не вернул ММИ в исходного борга.")
	for(var/mob/living/simple_animal/hostile/swarmer/remaining as anything in team.bodies)
		TEST_ASSERT(remaining == attacker || (change == "occupied" && remaining.mind && remaining.mind != person), "После отказа осталась свободная заготовка корпуса.")

/datum/unit_test/swarmer_borg_carrier/blocked
	change = "blocked"

/datum/unit_test/swarmer_borg_carrier/carrier
	change = "carrier"

/datum/unit_test/swarmer_borg_carrier/source
	change = "source"

/datum/unit_test/swarmer_borg_carrier/source_deleted
	change = "source_deleted"

/datum/unit_test/swarmer_borg_carrier/destination
	change = "destination"

/datum/unit_test/swarmer_borg_carrier/destination_deleted
	change = "destination_deleted"

/datum/unit_test/swarmer_borg_carrier/occupied
	change = "occupied"

/datum/unit_test/swarmer_borg_carrier/core
	change = "core"

/datum/unit_test/swarmer_borg_carrier/reentrant
	change = "reentrant"

/datum/unit_test/swarmer_borg_carrier/carrier_motion
	change = "carrier_motion"

/datum/unit_test/swarmer_borg_carrier/carrier_motion_stolen
	change = "carrier_motion_stolen"

/datum/unit_test/swarmer_borg_carrier/carrier_motion_deleted
	change = "carrier_motion_deleted"

/datum/unit_test/swarmer_borg_carrier/waiting_carrier/Run()
	var/datum/team/swarmer_team/team = allocate(/datum/team/swarmer_team)
	team.training = TRUE
	allocate(/obj/structure/swarmer/core, run_loc_floor_bottom_left, team)
	attacker = allocate(/mob/living/simple_animal/hostile/swarmer/basic, run_loc_floor_bottom_left, team)
	var/mob/living/silicon/robot/body = allocate(/mob/living/silicon/robot, run_loc_floor_bottom_left)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated |= person
	carrier = body.mmi
	var/obj/item/organ/brain/original = carrier.brain
	var/mob/living/brain/resident = carrier.brainmob
	var/timer = addtimer(CALLBACK(src, PROC_REF(interrupt_wait)), 1, TIMER_STOPPABLE)
	attacker.try_convert(body)
	deltimer(timer)
	allocated |= team.bodies
	TEST_ASSERT(triggered && !QDELETED(body) && body.mind == person && person.current == body, "Потеря ММИ во время ожидания не отменила пересборку.")
	TEST_ASSERT(!body.mob_transforming && !body.mmi, "Прерванное ожидание оставило блокировку или устаревший ММИ.")
	TEST_ASSERT(!QDELETED(carrier) && carrier.loc == run_loc_floor_top_right && carrier.brain == original && carrier.brainmob == resident, "Прерванное ожидание потеряло внешний ММИ или его содержимое.")
	TEST_ASSERT_EQUAL(length(team.bodies), 1, "Во время прерванного ожидания создан лишний корпус.")

/datum/unit_test/swarmer_borg_carrier/waiting_carrier/proc/interrupt_wait()
	triggered = TRUE
	carrier.forceMove(run_loc_floor_top_right)

/datum/unit_test/swarmer_borg_carrier/donor/Run()
	var/datum/team/swarmer_team/team = allocate(/datum/team/swarmer_team)
	team.training = TRUE
	allocate(/obj/structure/swarmer/core, run_loc_floor_bottom_left, team)
	attacker = allocate(/mob/living/simple_animal/hostile/swarmer/basic, run_loc_floor_bottom_left, team)
	attacker.cached_multiplicative_actions_slowdown = 0
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	donor.mind_initialize()
	donor.get_language_holder().grant_language(/datum/language/draconic, ALL, LANGUAGE_MIND)
	var/datum/mind/person = donor.mind
	allocated |= person
	var/obj/item/organ/brain/original = donor.getorganslot(ORGAN_SLOT_BRAIN)
	original.Remove()
	var/mob/living/brain/resident = original.brainmob
	TEST_ASSERT(resident?.mind == person, "Извлечение не передало личность донорскому мозгу.")
	var/datum/dna/donor_dna = resident.stored_dna
	var/donor_name = resident.real_name
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	carrier = allocate(/obj/item/mmi, run_loc_floor_bottom_left)
	surgeon.put_in_hands(original)
	TEST_ASSERT(carrier.load_brain(original, surgeon), "ММИ не принял донорский мозг.")
	var/mob/living/silicon/robot/body = allocate(/mob/living/silicon/robot, run_loc_floor_bottom_left)
	var/obj/item/mmi/stock = body.mmi
	allocated |= stock
	stock.forceMove(run_loc_floor_bottom_left)
	TEST_ASSERT(carrier.dock_in_silicon(body, transfer_identity = TRUE), "ММИ не запустил борга с донорской личностью.")
	TEST_ASSERT(attacker.try_convert(body), "Борг с донорским мозгом не пересобран.")
	var/mob/living/simple_animal/hostile/swarmer/combat/replacement = person.current
	allocated |= replacement
	TEST_ASSERT(istype(replacement) && replacement.mmi == carrier && carrier.loc == replacement && QDELETED(body), "Пересборка потеряла борга, ММИ или личность донора.")
	qdel(replacement)
	TEST_ASSERT(!QDELETED(carrier) && carrier.loc == run_loc_floor_bottom_left && carrier.brain == original && original.loc == carrier && carrier.brainmob == resident && resident.loc == carrier, "Возврат после пересборки заменил донорский ММИ, мозг или его моба.")
	TEST_ASSERT(person.current == resident && resident.mind == person && resident.stored_dna == donor_dna && resident.real_name == donor_name, "Возврат потерял личность, ДНК или имя донора.")
	TEST_ASSERT(LANGUAGE_MIND in resident.get_language_holder().spoken_languages[/datum/language/draconic], "Возврат потерял выученный язык донора.")

// Принудительное удаление корпуса отдельно от добровольного переноса.
/datum/unit_test/swarmer_destroy_carrier
	var/change = "accepted"
	var/triggered = FALSE
	var/obj/item/mmi/carrier

/datum/unit_test/swarmer_destroy_carrier/Destroy()
	carrier = null
	return ..()

/datum/unit_test/swarmer_destroy_carrier/proc/change_transfer(datum/mind/person, mob/destination, mob/source)
	SIGNAL_HANDLER
	triggered = TRUE
	switch(change)
		if("blocked")
			return COMPONENT_STOP_MIND_TRANSFER
		if("carrier")
			carrier.forceMove(run_loc_floor_top_right)
		if("occupied_signal")
			destination.mind_initialize()
			allocated |= destination.mind
		if("brain")
			carrier.brain.forceMove(run_loc_floor_top_right)

/datum/unit_test/swarmer_destroy_carrier/Run()
	var/datum/team/swarmer_team/team = allocate(/datum/team/swarmer_team)
	team.training = TRUE
	var/mob/living/simple_animal/hostile/swarmer/body = allocate(/mob/living/simple_animal/hostile/swarmer/basic, run_loc_floor_bottom_left, team)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated |= person
	body.add_datum_if_not_exist()
	carrier = allocate(/obj/item/mmi, body)
	carrier.brain = new(carrier)
	carrier.brainmob = new(carrier)
	carrier.brainmob.container = carrier
	carrier.brainmob.set_stat(CONSCIOUS)
	body.mmi = carrier
	var/obj/item/organ/brain/original = carrier.brain
	var/mob/living/brain/resident = carrier.brainmob
	if(change == "occupied")
		resident.mind_initialize()
		allocated |= resident.mind
	if(change == "stale")
		carrier.forceMove(run_loc_floor_top_right)
	var/datum/mind/resident_person = resident.mind
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(change_transfer))
	qdel(body)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(QDELETED(body), "Принудительное уничтожение не удалило корпус.")
	TEST_ASSERT(!QDELETED(carrier) && !QDELETED(original) && !QDELETED(resident), "Уничтожение корпуса удалило ММИ, исходный мозг или его моба.")
	if(change == "brain")
		TEST_ASSERT(triggered && original.loc == run_loc_floor_top_right && original.brainmob == resident && resident.loc == original, "Извлечение мозга в сигнале не сохранило исходный мозг и его моба.")
	else
		TEST_ASSERT(carrier.brain == original && original.loc == carrier && carrier.brainmob == resident && resident.loc == carrier, "Уничтожение корпуса заменило содержимое ММИ.")
	if(change != "occupied" && change != "stale")
		TEST_ASSERT(triggered, "Уничтожение не дошло до предварительного сигнала возврата.")
	if(change == "accepted")
		TEST_ASSERT(triggered && person.current == resident && resident.mind == person, "Уничтожение не вернуло личность в исходный ММИ.")
	else
		TEST_ASSERT_NULL(person.current, "Небезопасный возврат оставил личность в неверном носителе.")
	if(change == "occupied")
		TEST_ASSERT(resident.mind == resident_person && resident_person.current == resident, "Уничтожение вытеснило чужую личность.")
	if(change == "occupied_signal")
		TEST_ASSERT(resident.mind && resident.mind != person && resident.mind.current == resident, "Уничтожение вытеснило личность, занявшую получателя в сигнале.")
	TEST_ASSERT_EQUAL(carrier.loc, (change == "carrier" || change == "stale") ? run_loc_floor_top_right : run_loc_floor_bottom_left, "Уничтожение забрало внешний ММИ или не выпустило собственный.")
	TEST_ASSERT(!person.has_antag_datum(/datum/antagonist/swarmer), "Личность уничтоженного корпуса сохранила роль роя.")

/datum/unit_test/swarmer_destroy_carrier/blocked
	change = "blocked"

/datum/unit_test/swarmer_destroy_carrier/carrier
	change = "carrier"

/datum/unit_test/swarmer_destroy_carrier/occupied
	change = "occupied"

/datum/unit_test/swarmer_destroy_carrier/occupied_signal
	change = "occupied_signal"

/datum/unit_test/swarmer_destroy_carrier/brain
	change = "brain"

/datum/unit_test/swarmer_destroy_carrier/stale
	change = "stale"
