/// Поли для тестов не читает и не изменяет память настоящего станционного питомца.
/mob/living/simple_animal/parrot/Polly/player_controls_test
	var/possession_requested = FALSE

/mob/living/simple_animal/parrot/Polly/player_controls_test/Read_Memory()
	return

/mob/living/simple_animal/parrot/Polly/player_controls_test/Write_Memory(dead)
	return FALSE

/mob/living/simple_animal/parrot/Polly/player_controls_test/ghost_possess_animal(mob/user)
	possession_requested = TRUE

/// Обработка клика до вселения не должна обращаться к отсутствующему у попугая dna.
/datum/unit_test/parrot_ghost_click/Run()
	var/mob/living/simple_animal/parrot/Polly/player_controls_test/bird = allocate(/mob/living/simple_animal/parrot/Polly/player_controls_test)
	var/mob/dead/observer/ghost = allocate(/mob/dead/observer)
	bird.do_ass_slap(ghost)
	bird.attack_ghost(ghost)
	TEST_ASSERT(bird.possession_requested, "Клик призрака по свободному Поли не дошёл до предложения вселиться")
	TEST_ASSERT_EQUAL(bird.ghost_click_label(ghost), "Вселиться", "Меню Поли не предлагает вселение")

/// Отдых складывает крылья, подъём возвращает полёт, смерть сохраняет спрайт трупа.
/datum/unit_test/parrot_resting_sprite/Run()
	var/mob/living/simple_animal/parrot/bird = allocate(/mob/living/simple_animal/parrot)
	TEST_ASSERT(/mob/living/proc/lay_down in bird.verbs, "У попугая нет команды отдыха")
	bird.set_resting(TRUE, TRUE)
	TEST_ASSERT_EQUAL(bird.icon_state, bird.icon_sit, "Отдыхающий попугай продолжает махать крыльями")
	bird.set_resting(FALSE, TRUE)
	TEST_ASSERT_EQUAL(bird.icon_state, bird.icon_living, "Вставший попугай не вернулся к полёту")
	bird.death()
	bird.update_mobility()
	TEST_ASSERT_EQUAL(bird.icon_state, bird.icon_dead, "Обновление подвижности заменило спрайт мёртвого попугая")

/// Посадка на плечо сохраняется при шаге носителя, занятое плечо и дальние цели недоступны.
/datum/unit_test/parrot_shoulder_perch/Run()
	var/mob/living/simple_animal/parrot/Polly/player_controls_test/bird = allocate(/mob/living/simple_animal/parrot/Polly/player_controls_test)
	var/mob/living/simple_animal/parrot/other_bird = allocate(/mob/living/simple_animal/parrot)
	var/mob/living/carbon/human/carrier = allocate(/mob/living/carbon/human)
	TEST_ASSERT(bird.perch_on_human(carrier), "Поли не смог сесть на свободное плечо")
	TEST_ASSERT_EQUAL(bird.buckled, carrier, "Посадка не закрепила Поли на носителе")
	TEST_ASSERT_EQUAL(bird.icon_state, bird.icon_sit, "На плече Поли продолжает лететь")
	var/shoulder_x = bird.pixel_x
	TEST_ASSERT_EQUAL(bird.pixel_y, 9, "Поли сидит ниже плеча")
	TEST_ASSERT(!other_bird.perch_on_human(carrier), "Второй попугай занял уже занятое плечо")

	TEST_ASSERT(carrier.Move(get_step(carrier, NORTH), NORTH), "Носитель не смог сделать шаг с Поли")
	TEST_ASSERT_EQUAL(bird.buckled, carrier, "Поли слетел с плеча при шаге носителя")
	TEST_ASSERT_EQUAL(bird.loc, carrier.loc, "Поли не переместился вместе с носителем")
	TEST_ASSERT_EQUAL(bird.icon_state, bird.icon_sit, "Шаг носителя сбросил сидячий спрайт Поли")
	TEST_ASSERT_EQUAL(bird.pixel_x, shoulder_x, "Шаг носителя сместил Поли с плеча по X")
	TEST_ASSERT_EQUAL(bird.pixel_y, 9, "Шаг носителя сместил Поли с плеча по Y")
	carrier.setDir(EAST)
	TEST_ASSERT_EQUAL(bird.icon_state, bird.icon_sit, "Поворот носителя сбросил сидячий спрайт Поли")
	TEST_ASSERT_EQUAL(bird.pixel_x, shoulder_x, "Поворот носителя сместил Поли с плеча по X")
	TEST_ASSERT_EQUAL(bird.pixel_y, 9, "Поворот носителя сместил Поли с плеча по Y")
	carrier.unbuckle_mob(bird, TRUE)
	TEST_ASSERT_NULL(bird.buckled, "Поли не смог покинуть плечо")
	TEST_ASSERT_EQUAL(bird.pixel_x, initial(bird.pixel_x), "После снятия с плеча осталось смещение по X")
	TEST_ASSERT_EQUAL(bird.pixel_y, initial(bird.pixel_y), "После снятия с плеча осталось смещение по Y")
	TEST_ASSERT(bird.Move(get_step(bird, EAST), EAST), "Слезший с плеча Поли не смог двигаться")
	TEST_ASSERT_EQUAL(bird.icon_state, bird.icon_living, "Слезший с плеча Поли не вернулся к полёту")
	carrier.forceMove(run_loc_floor_top_right)
	TEST_ASSERT(!bird.perch_on_human(carrier), "Поли телепортировался на плечо далёкого носителя")
