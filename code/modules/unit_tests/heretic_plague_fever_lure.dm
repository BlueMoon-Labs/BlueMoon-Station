/// Еретик Мора с септическим штаммом и Бредом.
/datum/unit_test/proc/plague_test_septic_heretic()
	var/datum/antagonist/heretic/heretic = plague_test_heretic(list(/datum/eldritch_knowledge/spell/plague_fever, /datum/eldritch_knowledge/plague_mark))
	var/datum/eldritch_knowledge/plague_mark/mark_k = heretic.get_knowledge(/datum/eldritch_knowledge/plague_mark)
	mark_k.choose_strain(heretic.owner.current, HERETIC_PLAGUE_SCHOOL_SEPTIC)
	return heretic

/// Носитель стадии 1 на spot, сразу в жару приманки.
/datum/unit_test/proc/plague_test_lured(datum/eldritch_knowledge/base_plague/plague, datum/eldritch_knowledge/spell/plague_fever/fever_k, turf/spot)
	var/mob/living/carbon/human/victim = heretic_lead_test_crew(spot)
	plague.infect_host(victim, 1)
	victim.apply_status_effect(/datum/status_effect/heretic_plague_fever_lure, plague, fever_k)
	return victim

/// Септический Бред на носителе стадии 1 не валит: тот бредёт к еретику и бормочет, а сердце его не берёт.
/datum/unit_test/heretic_plague_fever_lure/Run()
	var/datum/antagonist/heretic/heretic = plague_test_septic_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/datum/eldritch_knowledge/spell/plague_fever/fever_k = heretic.get_knowledge(/datum/eldritch_knowledge/spell/plague_fever)
	TEST_ASSERT_EQUAL(plague.strain.strain_school, HERETIC_PLAGUE_SCHOOL_SEPTIC, "Штамм септический.")
	var/turf/start = heretic_lead_test_spot(5, 2)
	var/mob/living/carbon/human/victim = heretic_lead_test_crew(start)
	plague.infect_host(victim, 1)
	plague.combat_resource = HERETIC_PLAGUE_CAPACITY
	var/obj/effect/proc_holder/spell/pointed/heretic_plague/fever/fever_spell = locate() in user.mind.spell_list
	TEST_ASSERT(fever_spell?.can_target(victim, user, TRUE), "Септический Бред принимает носителя стадии 1: [fever_k.fever_block_reason(user, victim)]")
	fever_spell.perform(list(victim), user = user)
	TEST_ASSERT_EQUAL(plague.combat_resource, HERETIC_PLAGUE_CAPACITY - HERETIC_PLAGUE_FEVER_COST, "Жар стоит как Бред.")
	TEST_ASSERT(heretic_lead_test_wait(CALLBACK(victim, TYPE_PROC_REF(/mob/living, has_status_effect), /datum/status_effect/heretic_plague_fever_lure), 2 SECONDS, "жар ведёт"), "После телеграфа жар ведёт носителя стадии 1.")
	TEST_ASSERT_NULL(victim.has_status_effect(/datum/status_effect/heretic_plague_fever), "Носителя в инкубации Бред не валит.")
	TEST_ASSERT(!victim.IsKnockdown() && !victim.lying, "Ведомый жаром стоит на ногах.")
	TEST_ASSERT(isturf(victim.loc) && victim.x < start.x && victim.y == start.y, "Жар сразу делает шаг к еретику: [victim.x],[victim.y].")
	TEST_ASSERT(HAS_TRAIT(victim, TRAIT_MOBILITY_NOMOVE), "Пока жар ведёт, сам носитель не уходит.")
	TEST_ASSERT(!HAS_TRAIT(victim, TRAIT_HERETIC_CAPTURE_HOLD), "Жар - не захват.")
	var/datum/status_effect/heretic_plague_fever_lure/lure = victim.has_status_effect(/datum/status_effect/heretic_plague_fever_lure)
	TEST_ASSERT(lure in fever_k.lures, "Знание держит свой жар.")
	victim.say("Помогите, меня зовут")
	TEST_ASSERT(victim.last_words && !findtext(victim.last_words, "Помогите"), "Ведомый жаром бормочет бессвязное: [victim.last_words]")
	var/x_before = victim.x
	lure.tick()
	TEST_ASSERT(victim.x < x_before || get_dist(victim, user) <= 1, "Каждый тик - шаг к еретику.")
	while(get_dist(victim, user) > 1 && lure.steps_left > 0)
		x_before = victim.x
		lure.tick()
		if(victim.x == x_before)
			break
	TEST_ASSERT(get_dist(victim, user) >= 1 && isturf(victim.loc), "Жар подводит вплотную, но не на клетку еретика.")
	TEST_ASSERT(lure.steps_left >= 0 && lure.steps_left < HERETIC_PLAGUE_FEVER_LURE_STEPS, "Шаги считаются: осталось [lure.steps_left].")
	lure.steps_left = 0
	user.forceMove(heretic_lead_test_spot(0, 4))
	var/turf/stalled = get_turf(victim)
	lure.tick()
	TEST_ASSERT(get_turf(victim) == stalled, "После [HERETIC_PLAGUE_FEVER_LURE_STEPS] шагов жар больше не ведёт.")
	user.forceMove(get_step(victim, WEST))
	TEST_ASSERT_NULL(fever_k.pocket_door(user, victim), "Сердце не уводит носителя в инкубации.")
	TEST_ASSERT(findtext(fever_k.fever_block_reason(user, victim), "жару"), "Второй жар на ту же цель не наложить: [fever_k.fever_block_reason(user, victim)]")
	qdel(lure)
	TEST_ASSERT(!HAS_TRAIT(victim, TRAIT_MOBILITY_NOMOVE), "Конец жара возвращает ноги.")
	TEST_ASSERT(!length(fever_k.lures), "Знание не держит кончившийся жар.")
	victim.say("Помогите, меня зовут")
	TEST_ASSERT(findtext(victim.last_words, "Помогите"), "Конец жара возвращает речь: [victim.last_words]")
	var/mob/living/carbon/human/ripe = heretic_lead_test_crew(heretic_lead_test_spot(4, 4))
	plague.infect_host(ripe, HERETIC_PLAGUE_FEVER_MIN_STAGE)
	plague.combat_resource = HERETIC_PLAGUE_CAPACITY
	TEST_ASSERT_NULL(fever_k.start_fever(user, ripe), "Бред начат на стадии [HERETIC_PLAGUE_FEVER_MIN_STAGE].")
	TEST_ASSERT(heretic_lead_test_wait(CALLBACK(ripe, TYPE_PROC_REF(/mob/living, has_status_effect), /datum/status_effect/heretic_plague_fever), 2 SECONDS, "септический бред"), "Со стадии [HERETIC_PLAGUE_FEVER_MIN_STAGE] септический Бред валит, как прежде.")
	TEST_ASSERT_NULL(ripe.has_status_effect(/datum/status_effect/heretic_plague_fever_lure), "Свалённого жар не ведёт.")

/// Жар не ведёт связанного, схваченного, лежащего, не шагает в космос и сквозь закрытую дверь; срывается встряской, жезлом, лекарством и отходом еретика.
/datum/unit_test/heretic_plague_fever_lure_safety/Run()
	allocated += new /datum/heretic_test_station_level(run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = plague_test_septic_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/datum/eldritch_knowledge/spell/plague_fever/fever_k = heretic.get_knowledge(/datum/eldritch_knowledge/spell/plague_fever)
	var/turf/cuffed_spot = heretic_lead_test_spot(4, 2)
	var/mob/living/carbon/human/cuffed = heretic_lead_test_crew(cuffed_spot)
	cuffed.handcuffed = allocate(/obj/item/restraints/handcuffs, cuffed)
	cuffed.update_handcuffed()
	plague.infect_host(cuffed, 1)
	var/datum/status_effect/heretic_plague_fever_lure/cuffed_lure = cuffed.apply_status_effect(/datum/status_effect/heretic_plague_fever_lure, plague, fever_k)
	cuffed_lure?.tick()
	TEST_ASSERT(get_turf(cuffed) == cuffed_spot, "Скованного жар не ведёт.")
	qdel(cuffed_lure)
	cuffed.uncuff()
	var/mob/living/carbon/human/grabber = heretic_lead_test_crew(heretic_lead_test_spot(5, 3))
	grabber.start_pulling(cuffed, supress_message = TRUE)
	var/datum/status_effect/heretic_plague_fever_lure/pulled_lure = cuffed.apply_status_effect(/datum/status_effect/heretic_plague_fever_lure, plague, fever_k)
	pulled_lure?.tick()
	TEST_ASSERT(get_turf(cuffed) == cuffed_spot, "Того, кого тащат, жар не ведёт.")
	qdel(pulled_lure)
	grabber.stop_pulling()
	cuffed.Knockdown(10 SECONDS)
	var/datum/status_effect/heretic_plague_fever_lure/lying_lure = cuffed.apply_status_effect(/datum/status_effect/heretic_plague_fever_lure, plague, fever_k)
	lying_lure?.tick()
	TEST_ASSERT(get_turf(cuffed) == cuffed_spot, "Лежащего жар не ведёт.")
	qdel(lying_lure)
	qdel(cuffed)
	var/turf/gap = heretic_lead_test_spot(3, 2)
	var/gap_type = gap.type
	gap = gap.ChangeTurf(/turf/open/space)
	var/mob/living/carbon/human/edge = plague_test_lured(plague, fever_k, cuffed_spot)
	var/datum/status_effect/heretic_plague_fever_lure/edge_lure = edge.has_status_effect(/datum/status_effect/heretic_plague_fever_lure)
	edge_lure?.tick()
	var/turf/edge_turf = get_turf(edge)
	gap = gap.ChangeTurf(gap_type)
	TEST_ASSERT(edge_turf == cuffed_spot, "Жар не шагает в космос и не огибает его по диагонали: [edge_turf?.x],[edge_turf?.y].")
	qdel(edge_lure)
	qdel(edge)
	var/obj/machinery/door/airlock/door = allocate(/obj/machinery/door/airlock, gap)
	var/mob/living/carbon/human/knocker = plague_test_lured(plague, fever_k, cuffed_spot)
	TEST_ASSERT(get_turf(knocker) != gap, "Жар не ведёт сквозь закрытую дверь.")
	qdel(knocker)
	qdel(door)
	var/mob/living/carbon/human/rodded = plague_test_lured(plague, fever_k, heretic_lead_test_spot(4, 4))
	var/obj/item/nullrod/rod = allocate(/obj/item/nullrod)
	var/mob/living/carbon/human/helper = heretic_lead_test_crew(heretic_lead_test_spot(5, 5))
	rodded.attackby(rod, helper)
	TEST_ASSERT_NULL(rodded.has_status_effect(/datum/status_effect/heretic_plague_fever_lure), "Нулевой жезл срывает жар.")
	TEST_ASSERT(!HAS_TRAIT(rodded, TRAIT_MOBILITY_NOMOVE), "Сорванный жар возвращает ноги.")
	var/mob/living/carbon/human/shaken = plague_test_lured(plague, fever_k, heretic_lead_test_spot(4, 0))
	helper.forceMove(get_step(shaken, EAST))
	shaken.help_shake_act(helper)
	TEST_ASSERT_NULL(shaken.has_status_effect(/datum/status_effect/heretic_plague_fever_lure), "Встряска срывает жар.")
	var/mob/living/carbon/human/dosed = plague_test_lured(plague, fever_k, heretic_lead_test_spot(5, 0))
	var/datum/status_effect/heretic_plague_fever_lure/dosed_lure = dosed.has_status_effect(/datum/status_effect/heretic_plague_fever_lure)
	dosed.reagents.add_reagent(/datum/reagent/medicine/spaceacillin, 5)
	dosed_lure.tick()
	TEST_ASSERT(QDELETED(dosed_lure), "Спейсацилин в крови срывает жар.")
	var/mob/living/carbon/human/left = plague_test_lured(plague, fever_k, heretic_lead_test_spot(5, 1))
	var/datum/status_effect/heretic_plague_fever_lure/left_lure = left.has_status_effect(/datum/status_effect/heretic_plague_fever_lure)
	var/turf/home = get_turf(user)
	var/turf/far = locate(left.x + HERETIC_PLAGUE_FEVER_BREAK_RANGE + 3, left.y, left.z) || locate(left.x - HERETIC_PLAGUE_FEVER_BREAK_RANGE - 3, left.y, left.z)
	user.forceMove(far)
	left_lure.tick()
	user.forceMove(home)
	TEST_ASSERT(QDELETED(left_lure), "Отход еретика дальше [HERETIC_PLAGUE_FEVER_BREAK_RANGE] клеток срывает жар.")
	var/mob/living/carbon/human/plain = heretic_lead_test_crew(heretic_lead_test_spot(2, 4))
	var/datum/antagonist/heretic/other = plague_test_heretic(list(/datum/eldritch_knowledge/spell/plague_fever))
	var/datum/eldritch_knowledge/base_plague/other_plague = plague_test_knowledge(other)
	var/datum/eldritch_knowledge/spell/plague_fever/other_fever = other.get_knowledge(/datum/eldritch_knowledge/spell/plague_fever)
	other_plague.infect_host(plain, 1)
	TEST_ASSERT(findtext(other_fever.fever_block_reason(other.owner.current, plain), "инкубации"), "Без септического штамма Бред по-прежнему ждёт стадии [HERETIC_PLAGUE_FEVER_MIN_STAGE].")

/// Взведённые «Сквозь трубы» обводят только годные решётки выхода и снимают обводку; отказ называет ближайшую годную решётку.
/datum/unit_test/heretic_plague_pipes_hints/Run()
	allocated += new /datum/heretic_test_station_level(run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = plague_test_heretic(list(/datum/eldritch_knowledge/spell/plague_pipes))
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/spell/plague_pipes/pipes_k = heretic.get_knowledge(/datum/eldritch_knowledge/spell/plague_pipes)
	var/obj/effect/proc_holder/spell/pointed/heretic_plague/pipes/pipes_spell = locate() in user.mind.spell_list
	user.forceMove(heretic_lead_test_spot(0, 2))
	var/obj/machinery/atmospherics/components/unary/vent_pump/entry = allocate(/obj/machinery/atmospherics/components/unary/vent_pump, heretic_lead_test_spot(0, 1))
	var/obj/machinery/atmospherics/components/unary/vent_scrubber/exit = allocate(/obj/machinery/atmospherics/components/unary/vent_scrubber, heretic_lead_test_spot(5, 5))
	var/obj/machinery/atmospherics/components/unary/vent_pump/near_vent = allocate(/obj/machinery/atmospherics/components/unary/vent_pump, heretic_lead_test_spot(3, 2))
	var/obj/machinery/atmospherics/components/unary/vent_pump/welded = allocate(/obj/machinery/atmospherics/components/unary/vent_pump, heretic_lead_test_spot(5, 0))
	welded.welded = TRUE
	var/list/candidates = pipes_k.exit_candidates(user)
	TEST_ASSERT(exit in candidates, "Решётка в [HERETIC_PLAGUE_PIPES_MIN_RANGE]-[HERETIC_PLAGUE_PIPES_RANGE] клетках - годный выход.")
	TEST_ASSERT(!(near_vent in candidates) && !(welded in candidates) && !(entry in candidates), "Близкая, заваренная и входная решётки не выход.")
	plague_test_aim(pipes_spell, user)
	pipes_spell.on_activation(user)
	pipes_spell.on_activation(user)
	TEST_ASSERT_EQUAL(length(pipes_spell.hint_images), length(candidates), "По одной обводке на годную решётку, повторный выбор не удваивает.")
	for(var/image/hint as anything in pipes_spell.hint_images)
		TEST_ASSERT(hint.loc == get_turf(exit), "Обводка стоит на годной решётке.")
	user.forceMove(heretic_lead_test_spot(2, 4))
	TEST_ASSERT(!length(pipes_spell.hint_images), "Отошёл от решётки входа - уходить некуда, обводка снята.")
	user.forceMove(heretic_lead_test_spot(0, 2))
	TEST_ASSERT_EQUAL(length(pipes_spell.hint_images), 1, "Вернулся к решётке - обводка снова видна.")
	pipes_spell.remove_ranged_ability()
	TEST_ASSERT(!length(pipes_spell.hint_images) && !pipes_spell.hinted_user, "Опущенная рука снимает обводку и не держит еретика.")
	var/miss = pipes_k.pipes_block_reason(user, heretic_lead_test_spot(0, 5))
	TEST_ASSERT(findtext(miss, "Укажите") && findtext(miss, GLOB.heretic_mansus_directions["[get_dir(user, exit)]"]) && findtext(miss, "в [get_dist(user, exit)] клетках ([get_area_name(exit, TRUE)])"), "Промах называет ближайшую годную решётку и её отсек: [miss]")
	var/near_miss = pipes_k.pipes_block_reason(user, near_vent)
	TEST_ASSERT(findtext(near_miss, "ближе") && findtext(near_miss, "в [get_dist(user, exit)] клетках"), "Отказ по близкой решётке тоже подсказывает годную: [near_miss]")
	qdel(exit)
	var/none = pipes_k.pipes_block_reason(user, heretic_lead_test_spot(0, 5))
	TEST_ASSERT(findtext(none, "в [HERETIC_PLAGUE_PIPES_MIN_RANGE]-[HERETIC_PLAGUE_PIPES_RANGE] клетках подходящих решёток нет"), "Без годных решёток отказ так и говорит: [none]")
	plague_test_aim(pipes_spell, user)
	pipes_spell.on_activation(user)
	TEST_ASSERT(!length(pipes_spell.hint_images), "Без годных решёток обводки нет.")
	pipes_spell.remove_ranged_ability()

/// Подставной клиент: у тестовых мобов настоящего нет, а обводка живёт в client.images.
/datum/heretic_test_hint_viewer
	var/list/images = list()

/// Игрок вышел из тела или тело удалено - обводка снимается с того клиента, которому её показали, и клиент не держится.
/datum/unit_test/heretic_plague_pipes_hints_viewer_gone/Run()
	allocated += new /datum/heretic_test_station_level(run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = plague_test_heretic(list(/datum/eldritch_knowledge/spell/plague_pipes))
	var/mob/living/carbon/human/user = heretic.owner.current
	var/obj/effect/proc_holder/spell/pointed/heretic_plague/pipes/pipes_spell = locate() in user.mind.spell_list
	user.forceMove(heretic_lead_test_spot(0, 2))
	allocate(/obj/machinery/atmospherics/components/unary/vent_pump, heretic_lead_test_spot(0, 1))
	allocate(/obj/machinery/atmospherics/components/unary/vent_scrubber, heretic_lead_test_spot(5, 5))
	var/datum/heretic_test_hint_viewer/viewer = new
	plague_test_aim(pipes_spell, user)
	pipes_spell.on_activation(user)
	TEST_ASSERT(length(pipes_spell.hint_images), "Обводка показана.")
	viewer.images += pipes_spell.hint_images
	pipes_spell.hinted_client = viewer
	SEND_SIGNAL(user, COMSIG_MOB_LOGOUT)
	TEST_ASSERT(!length(viewer.images), "Вышедший игрок не уносит обводку на призрака: [length(viewer.images)]")
	TEST_ASSERT(!pipes_spell.hinted_client && !pipes_spell.hinted_user && !length(pipes_spell.hint_images), "После выхода спелл не держит ни клиента, ни тела, ни образов.")
	pipes_spell.on_activation(user)
	viewer.images += pipes_spell.hint_images
	pipes_spell.hinted_client = viewer
	pipes_spell.remove_ranged_ability()
	TEST_ASSERT(!length(viewer.images) && !pipes_spell.hinted_client, "Опущенная рука снимает обводку с клиента.")
	pipes_spell.on_activation(user)
	viewer.images += pipes_spell.hint_images
	pipes_spell.hinted_client = viewer
	qdel(user)
	TEST_ASSERT(!length(viewer.images), "Удалённое тело не оставляет обводку у клиента: [length(viewer.images)]")
	TEST_ASSERT(!pipes_spell.hinted_client && !length(pipes_spell.hint_images), "После удаления тела спелл не держит ни клиента, ни образов.")

/// Носитель стадии 1 с записью чата на spot, в жару приманки; с ssd_key - отключившийся игрок.
/datum/unit_test/proc/plague_test_probe_lured(datum/eldritch_knowledge/base_plague/plague, datum/eldritch_knowledge/spell/plague_fever/fever_k, turf/spot, ssd_key)
	var/mob/living/carbon/human/echo_chat_probe/victim = allocate(/mob/living/carbon/human/echo_chat_probe, spot)
	victim.mind_initialize()
	if(ssd_key)
		victim.key = ssd_key
	plague.infect_host(victim, 1)
	victim.apply_status_effect(/datum/status_effect/heretic_plague_fever_lure, plague, fever_k)
	return victim

/// Жар не ведёт в огонь и в поле сдерживания, даже углом диагонали, и ведомый шарахается вслух один раз за жар.
/datum/unit_test/heretic_plague_fever_lure_hazard/Run()
	var/datum/antagonist/heretic/heretic = plague_test_septic_heretic()
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/datum/eldritch_knowledge/spell/plague_fever/fever_k = heretic.get_knowledge(/datum/eldritch_knowledge/spell/plague_fever)
	var/turf/start = heretic_lead_test_spot(5, 2)
	var/turf/danger = heretic_lead_test_spot(4, 2)
	var/obj/effect/hotspot/fire = allocate(/obj/effect/hotspot, danger)
	var/mob/living/carbon/human/echo_chat_probe/victim = plague_test_probe_lured(plague, fever_k, start)
	var/datum/status_effect/heretic_plague_fever_lure/lure = victim.has_status_effect(/datum/status_effect/heretic_plague_fever_lure)
	TEST_ASSERT_NOTNULL(lure, "Жар наложен.")
	TEST_ASSERT(locate(/obj/effect/hotspot) in danger, "Огонь горит на пути.")
	lure.tick()
	TEST_ASSERT(get_turf(victim) == start, "Жар не ведёт в огонь и не огибает его по диагонали через огонь: [victim.x],[victim.y].")
	TEST_ASSERT_EQUAL(victim.count_shown("шарахаются от огня"), 1, "Ведомый шарахается от огня, и сказано это один раз.")
	qdel(fire)
	var/obj/machinery/field/containment/field = allocate(/obj/machinery/field/containment, danger)
	lure.tick()
	TEST_ASSERT(get_turf(victim) == start, "Жар не ведёт в поле сдерживания: [victim.x],[victim.y].")
	TEST_ASSERT(!victim.count_shown("шарахаются от силового поля"), "Второй раз за жар ведомый не кричит о шараханье.")
	qdel(field)
	lure.tick()
	TEST_ASSERT(victim.x == start.x - 1 && victim.y == start.y, "Без опасности жар ведёт снова: [victim.x],[victim.y].")

/// Отключившегося игрока жар не ведёт, вернувшегося - ведёт.
/datum/unit_test/heretic_plague_fever_lure_ssd/Run()
	var/datum/antagonist/heretic/heretic = plague_test_septic_heretic()
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/datum/eldritch_knowledge/spell/plague_fever/fever_k = heretic.get_knowledge(/datum/eldritch_knowledge/spell/plague_fever)
	var/turf/start = heretic_lead_test_spot(5, 2)
	var/mob/living/carbon/human/echo_chat_probe/victim = plague_test_probe_lured(plague, fever_k, start, "unit_test_plague_lure_ssd")
	var/datum/status_effect/heretic_plague_fever_lure/lure = victim.has_status_effect(/datum/status_effect/heretic_plague_fever_lure)
	TEST_ASSERT_NOTNULL(lure, "Жар наложен.")
	lure.tick()
	TEST_ASSERT(get_turf(victim) == start, "Отключившегося игрока жар не ведёт: [victim.x],[victim.y].")
	victim.mock_client = new /datum/client_interface()
	lure.tick()
	victim.mock_client = null
	TEST_ASSERT(victim.x == start.x - 1 && victim.y == start.y, "Вернувшегося игрока жар ведёт: [victim.x],[victim.y].")

/// Застряв на половине диагонали, ведомый засчитывает шаг и не делает второго за тот же тик.
/datum/unit_test/heretic_plague_fever_lure_partial_step/Run()
	var/datum/antagonist/heretic/heretic = plague_test_septic_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/datum/eldritch_knowledge/spell/plague_fever/fever_k = heretic.get_knowledge(/datum/eldritch_knowledge/spell/plague_fever)
	user.forceMove(heretic_lead_test_spot(1, 0))
	var/mob/living/carbon/human/victim = heretic_lead_test_crew(heretic_lead_test_spot(4, 3))
	plague.infect_host(victim, 1)
	var/datum/heretic_test_second_step_block/block = new
	block.RegisterSignal(victim, COMSIG_MOVABLE_PRE_MOVE, TYPE_PROC_REF(/datum/heretic_test_second_step_block, on_pre_move))
	var/datum/status_effect/heretic_plague_fever_lure/lure = victim.apply_status_effect(/datum/status_effect/heretic_plague_fever_lure, plague, fever_k)
	block.UnregisterSignal(victim, COMSIG_MOVABLE_PRE_MOVE)
	TEST_ASSERT_NOTNULL(lure, "Жар наложен.")
	TEST_ASSERT(get_turf(victim) == heretic_lead_test_spot(4, 2), "Застряв на половине диагонали, ведомый не делает второго шага за тик: [victim.x],[victim.y].")
	TEST_ASSERT_EQUAL(lure.steps_left, HERETIC_PLAGUE_FEVER_LURE_STEPS - 1, "Половина диагонали засчитана одним шагом.")

/// Исчез лекарь мора - ведомый узнаёт, что ноги снова слушаются.
/datum/unit_test/heretic_plague_fever_lure_holder_gone/Run()
	var/datum/antagonist/heretic/heretic = plague_test_septic_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/datum/eldritch_knowledge/spell/plague_fever/fever_k = heretic.get_knowledge(/datum/eldritch_knowledge/spell/plague_fever)
	var/mob/living/carbon/human/echo_chat_probe/victim = plague_test_probe_lured(plague, fever_k, heretic_lead_test_spot(5, 4))
	var/datum/status_effect/heretic_plague_fever_lure/lure = victim.has_status_effect(/datum/status_effect/heretic_plague_fever_lure)
	TEST_ASSERT_NOTNULL(lure, "Жар наложен.")
	lure.on_holder_deleted(user)
	TEST_ASSERT(QDELETED(lure), "Исчез лекарь - жар кончился.")
	TEST_ASSERT_EQUAL(victim.count_shown("ноги снова слушаются"), 1, "Ведомый узнаёт, что ноги снова слушаются.")

/// Блокирует вторую половину диагонального шага: моб застревает на угловой клетке.
/datum/heretic_test_second_step_block

/datum/heretic_test_second_step_block/proc/on_pre_move(atom/movable/source, atom/newloc)
	SIGNAL_HANDLER
	if(source.moving_diagonally == SECOND_DIAG_STEP)
		return COMPONENT_MOVABLE_BLOCK_PRE_MOVE
	return NONE
