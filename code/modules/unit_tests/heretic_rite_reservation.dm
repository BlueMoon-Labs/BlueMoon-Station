/// Резерв отпускает тело, которое тащил сам исполнитель: его шаг тело не сдвигает. Чужой буксир резерв не трогает.
/datum/unit_test/heretic_rite_drag_release/Run()
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/obj/effect/eldritch/rune = allocate(/obj/effect/eldritch/big, center)
	var/mob/living/carbon/human/dragger = allocate(/mob/living/carbon/human, get_step(center, EAST))
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, center)
	body.stat = DEAD
	dragger.start_pulling(body, supress_message = TRUE)
	TEST_ASSERT(body.pulledby == dragger, "Тело можно взять на буксир.")
	TEST_ASSERT(rune.reserve_atoms(list(body), dragger), "Руна резервирует тело.")
	TEST_ASSERT_NULL(body.pulledby, "Резерв отпускает тащимое тело.")
	TEST_ASSERT_NULL(dragger.pulling, "У тащившего больше ничего нет на буксире.")
	var/turf/step_to = get_step(dragger, EAST)
	dragger.Move(step_to)
	TEST_ASSERT_EQUAL(dragger.loc, step_to, "Отпустивший шагнул в сторону.")
	TEST_ASSERT(!rune.ritual_interrupted, "Шаг отпустившего не двигает тело и не срывает обряд.")
	rune.release_atoms()

	var/mob/living/carbon/human/officer = allocate(/mob/living/carbon/human, get_step(center, WEST))
	var/mob/living/carbon/human/guarded = allocate(/mob/living/carbon/human, center)
	guarded.stat = DEAD
	officer.start_pulling(guarded, supress_message = TRUE)
	TEST_ASSERT(guarded.pulledby == officer, "Офицер тащит тело.")
	TEST_ASSERT(rune.reserve_atoms(list(guarded), dragger), "Руна резервирует тело в чужих руках.")
	TEST_ASSERT(guarded.pulledby == officer, "Резерв не выбивает тело из рук чужого.")
	officer.stop_pulling()
	rune.release_atoms()

/// Срыв обряда называет сдвинутый компонент и того, кто его тащил или поднял, если исполнитель его видит.
/datum/unit_test/heretic_rite_interrupt_names_cause/Run()
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/obj/effect/eldritch/rune = allocate(/obj/effect/eldritch/big, center)
	var/mob/living/carbon/human/mover = allocate(/mob/living/carbon/human, get_step(center, EAST))
	mover.name = "Таскун"
	var/mob/living/carbon/human/performer = allocate(/mob/living/carbon/human, get_step(center, WEST))
	rune.ritual_user = performer
	var/obj/item/pen/dragged = allocate(/obj/item/pen, center)
	TEST_ASSERT(rune.reserve_atoms(list(dragged)), "Руна резервирует ручку.")
	mover.start_pulling(dragged, supress_message = TRUE)
	TEST_ASSERT(dragged.pulledby == mover, "Ручку можно тащить.")
	var/turf/step_to = get_step(mover, EAST)
	mover.Move(step_to)
	TEST_ASSERT_EQUAL(mover.loc, step_to, "Тащивший шагнул в сторону.")
	TEST_ASSERT(dragged.loc != center, "Ручка уехала следом.")
	var/reason = rune.ritual_interrupt_reason
	TEST_ASSERT(findtext(reason, "Компонент") && findtext(reason, dragged.name), "Срыв называет компонент: [reason]")
	TEST_ASSERT(findtext(reason, "тащит Таскун"), "Срыв называет, кто тащит: [reason]")
	mover.stop_pulling()
	rune.release_atoms()

	rune.ritual_user = performer
	var/obj/item/pen/taken = allocate(/obj/item/pen, center)
	TEST_ASSERT(rune.reserve_atoms(list(taken)), "Руна резервирует вторую ручку.")
	mover.put_in_hands(taken)
	reason = rune.ritual_interrupt_reason
	TEST_ASSERT(findtext(reason, "Таскун") && findtext(reason, "поднят"), "Срыв называет, кто поднял компонент: [reason]")
	rune.release_atoms()

	rune.ritual_user = performer
	performer.become_blind("heretic_rite_test")
	var/obj/item/pen/unseen = allocate(/obj/item/pen, center)
	TEST_ASSERT(rune.reserve_atoms(list(unseen)), "Руна резервирует третью ручку.")
	mover.put_in_hands(unseen)
	reason = rune.ritual_interrupt_reason
	TEST_ASSERT(findtext(reason, "кто-то") && !findtext(reason, "Таскун"), "Невидимого исполнителю виновника срыв не называет: [reason]")
	performer.cure_blind("heretic_rite_test")
	rune.release_atoms()

	var/obj/item/pen/vanished = allocate(/obj/item/pen, center)
	TEST_ASSERT(rune.reserve_atoms(list(vanished)), "Руна резервирует четвёртую ручку.")
	vanished.moveToNullspace()
	reason = rune.ingredient_change_reason(vanished)
	TEST_ASSERT(findtext(reason, "исчез") && !findtext(reason, "убран"), "Компонент вне мира исчез, а не убран: [reason]")
	rune.release_atoms()

/// Фраза о чужом обряде звучит, только если подходящий компонент рядом действительно занят другой руной.
/datum/unit_test/heretic_rite_foreign_reservation_note/Run()
	allocate(/datum/heretic_test_station_level, run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	var/mob/living/user = heretic.owner.current
	heretic.selected_path = PATH_BLADE
	heretic.total_sacrifices = HERETIC_ASCENSION_SACRIFICES
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/obj/effect/eldritch/rune = allocate(/obj/effect/eldritch/big, center)
	var/datum/eldritch_knowledge/final_eldritch/blade_final/finale = allocate(/datum/eldritch_knowledge/final_eldritch/blade_final)
	heretic.researched_knowledge[finale.type] = finale
	var/reason = rune.recipe_failure_reason(finale, user)
	TEST_ASSERT(findtext(reason, "Не хватает свободных компонентов"), "Без тел руна называет нехватку: [reason]")
	TEST_ASSERT(!findtext(reason, "другого незавершённого"), "Без занятых компонентов о чужом обряде ни слова: [reason]")
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, get_step(center, NORTH))
	body.last_mind = allocate_mind()
	body.stat = DEAD
	var/obj/effect/eldritch/other_rune = allocate(/obj/effect/eldritch/big, get_step(get_step(center, NORTH), NORTH))
	TEST_ASSERT(other_rune.reserve_atoms(list(body)), "Соседняя руна занимает тело.")
	reason = rune.recipe_failure_reason(finale, user)
	TEST_ASSERT(findtext(reason, "другого незавершённого"), "Занятое соседней руной тело объясняется: [reason]")
	other_rune.release_atoms()

/// На полигоне отказ финального обряда подсказывает, что ещё одно подходящее тело лежит в нескольких клетках.
/datum/unit_test/heretic_rite_simulated_far_body/Run()
	allocate(/datum/heretic_test_station_level, run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	var/mob/living/user = heretic.owner.current
	heretic.selected_path = PATH_BLADE
	heretic.total_sacrifices = HERETIC_ASCENSION_SACRIFICES
	heretic.simulated = TRUE
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/obj/effect/eldritch/rune = allocate(/obj/effect/eldritch/big, center)
	var/datum/eldritch_knowledge/final_eldritch/blade_final/finale = allocate(/datum/eldritch_knowledge/final_eldritch/blade_final)
	heretic.researched_knowledge[finale.type] = finale
	for(var/body_index in 1 to HERETIC_ASCENSION_BODIES - 1)
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, center)
		body.stat = DEAD
	var/mob/living/carbon/human/far_body = allocate(/mob/living/carbon/human, locate(center.x + 3, center.y, center.z))
	far_body.last_mind = allocate_mind()
	far_body.stat = DEAD
	var/reason = rune.recipe_failure_reason(finale, user)
	TEST_ASSERT(findtext(reason, "лежит в 3 клетках"), "Отказ называет расстояние до тела: [reason]")
	TEST_ASSERT(findtext(reason, "подходящих тел: [HERETIC_ASCENSION_BODIES - 1]"), "Счёт тел у руны остаётся: [reason]")
	heretic.simulated = FALSE
	reason = rune.recipe_failure_reason(finale, user)
	TEST_ASSERT(!findtext(reason, "клетках"), "На станции расстояние до тел не подсказывается: [reason]")
