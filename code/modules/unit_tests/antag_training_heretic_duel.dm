/// Два учебных еретика в идущей дуэли бьют друг друга способностями; до боя, для постороннего и после боя защита Мансуса на месте.
/datum/unit_test/antag_training_heretic_duel/Run()
	var/datum/antag_training_session/first = allocate_training_session()
	TEST_ASSERT(first.prepare(), "Полигон подготовлен.")
	var/datum/antag_training_session/second = allocate_training_session()
	TEST_ASSERT(second.prepare(first.arena), "Второй еретик вошёл.")
	var/datum/antag_training_session/third = allocate_training_session()
	TEST_ASSERT(third.prepare(first.arena), "Третий еретик вошёл.")
	var/mob/living/carbon/human/challenger = first.current_body
	var/mob/living/carbon/human/rival = second.current_body
	var/mob/living/carbon/human/outsider = third.current_body
	TEST_ASSERT(IS_HERETIC(challenger) && IS_HERETIC(rival) && IS_HERETIC(outsider), "Все участники - еретики.")
	var/obj/effect/proc_holder/spell/pointed/heretic_lunge/lunge = allocate(/obj/effect/proc_holder/spell/pointed/heretic_lunge)
	TEST_ASSERT(!lunge.can_target(rival, challenger, TRUE), "Вне дуэли выпад по еретику не проходит.")
	TEST_ASSERT(findtext(lunge.heretic_failure_reason, "союзник Мансуса") && findtext(lunge.heretic_failure_reason, "дуэль"), "Отказ на полигоне подсказывает дуэль: [lunge.heretic_failure_reason]")
	TEST_ASSERT(!findtext(lunge.heretic_failure_reason, "сохраняет"), "Отказ не обещает иммунитетов в дуэли.")

	TEST_ASSERT(first.request_duel(second), "Создано приглашение.")
	var/datum/antag_training_duel/duel = first.arena.duel
	TEST_ASSERT(!lunge.can_target(rival, challenger, TRUE), "Приглашение защиту не снимает.")
	TEST_ASSERT(findtext(heretic_capture_block_reason(challenger, rival, HERETIC_DUSK_CAPTURE) || "", "Мансус"), "До боя захват еретика не начинается.")
	TEST_ASSERT(duel.accept(second), "Вызов принят.")
	duel.deadline = world.time
	duel.process()
	TEST_ASSERT_EQUAL(duel.phase, "active", "Бой начался.")
	TEST_ASSERT(lunge.can_target(rival, challenger, TRUE), "В дуэли выпад по сопернику проходит: [lunge.heretic_failure_reason]")
	TEST_ASSERT(lunge.can_target(challenger, rival, TRUE), "И в обратную сторону.")
	TEST_ASSERT(heretic_can_affect(challenger, rival, chargecost = 0, notify = FALSE), "Общая проверка боевых эффектов пускает соперника.")
	TEST_ASSERT(!heretic_mansus_ally(challenger, rival), "Соперник по дуэли - не союзник Мансуса.")
	TEST_ASSERT(!findtext(heretic_capture_block_reason(challenger, rival, HERETIC_DUSK_CAPTURE) || "", "Мансус"), "Захваты вроде Хватки тени берут соперника.")
	TEST_ASSERT(heretic_mansus_ally(challenger, outsider), "Посторонний еретик остаётся союзником.")
	TEST_ASSERT(!lunge.can_target(outsider, challenger, TRUE), "Посторонний еретик защищён и во время дуэли.")

	first.heal_self()
	TEST_ASSERT_NULL(first.arena.duel, "Лечение завершает дуэль.")
	TEST_ASSERT(!lunge.can_target(rival, challenger, TRUE), "После дуэли защита вернулась.")
	TEST_ASSERT(heretic_mansus_ally(challenger, rival), "После дуэли соперник снова союзник.")

/// Отказ Сумрака из-за света подсказывает телу полигона тёмный сектор, а за пределами полигона хвоста нет.
/datum/unit_test/antag_training_dark_hint/Run()
	var/datum/antag_training_session/session = allocate_training_session()
	TEST_ASSERT(session.prepare(), "Полигон подготовлен.")
	var/datum/antag_training_sector/dark_sector = session.arena.sectors["dark"]
	TEST_ASSERT_NOTNULL(dark_sector, "На полигоне есть тёмный сектор.")
	TEST_ASSERT(findtext(antag_training_dark_hint(session.current_body), "«[dark_sector.name]»"), "Телу полигона называют тёмный сектор.")
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human)
	TEST_ASSERT_EQUAL(antag_training_dark_hint(crew), "", "Вне полигона подсказки нет.")
