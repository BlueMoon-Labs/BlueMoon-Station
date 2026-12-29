// Тело посетителя кафе не рассыпается после переноса ключа в VR-аватар.
/datum/unit_test/vr_sleeper_catatonia_session/Run()
	var/datum/element/dusts_on_catatonia/element = SSdcs.GetElement(list(/datum/element/dusts_on_catatonia))
	for(var/exit_method in list("quit", "death", "delete"))
		var/obj/machinery/vr_sleeper/sleeper = allocate(/obj/machinery/vr_sleeper)
		var/mob/living/carbon/human/visitor = allocate_minded_human()
		var/datum/mind/original_mind = visitor.mind
		var/player_key = "unit_test_vr_catatonia_[exit_method]"
		visitor.key = player_key
		sleeper.close_machine(visitor)
		visitor.AddElement(/datum/element/dusts_on_catatonia)
		sleeper.new_player(visitor, run_loc_floor_top_right, null)
		var/mob/living/avatar = sleeper.vr_mob
		TEST_ASSERT_NOTNULL(avatar, "Капсула создала VR-аватар ([exit_method]).")
		allocated += avatar
		allocated += avatar.mind
		var/datum/component/virtual_reality/session = avatar.GetComponent(/datum/component/virtual_reality)
		TEST_ASSERT_NOTNULL(session, "У аватара есть VR-сеанс ([exit_method]).")
		TEST_ASSERT(!visitor.key && avatar.key == player_key, "Ключ перенесён в аватар ([exit_method]).")
		TEST_ASSERT_EQUAL(visitor.audiovisual_redirect, avatar, "Исходное тело связано с аватаром ([exit_method]).")
		TEST_ASSERT_NULL(visitor.get_ghost(), "У посетителя в VR нет призрака с правом возврата ([exit_method]).")

		element.process()
		TEST_ASSERT(!QDELETED(visitor) && visitor.stat != DEAD, "Исходное тело пережило проход очистки во время VR ([exit_method]).")
		TEST_ASSERT_EQUAL(avatar.key, player_key, "Очистка не выбросила игрока из VR ([exit_method]).")
		TEST_ASSERT_EQUAL(visitor.loc, sleeper, "Исходное тело осталось в капсуле ([exit_method]).")
		TEST_ASSERT_EQUAL(original_mind.current, visitor, "VR не изменил постоянную связь разума с телом ([exit_method]).")

		switch(exit_method)
			if("quit")
				session.quit()
			if("death")
				avatar.death()
			if("delete")
				qdel(avatar)
		TEST_ASSERT_EQUAL(visitor.key, player_key, "Завершение сеанса вернуло игрока в исходное тело ([exit_method]).")
		TEST_ASSERT_NULL(visitor.audiovisual_redirect, "Связь с аватаром снята после возврата ([exit_method]).")
		element.process()
		TEST_ASSERT(!QDELETED(visitor) && visitor.stat != DEAD, "Вернувшийся посетитель не рассыпается ([exit_method]).")
		visitor.RemoveElement(/datum/element/dusts_on_catatonia)
		visitor.key = null
		qdel(sleeper)

// Пустая VR-капсула и ссылка на удалённый аватар не защищают брошенное тело от очистки.
/datum/unit_test/vr_sleeper_catatonia_abandoned/Run()
	var/datum/element/dusts_on_catatonia/element = SSdcs.GetElement(list(/datum/element/dusts_on_catatonia))
	for(var/stale_redirect in list(FALSE, TRUE))
		var/obj/machinery/vr_sleeper/sleeper = allocate(/obj/machinery/vr_sleeper)
		var/mob/living/carbon/human/visitor = allocate_minded_human()
		sleeper.close_machine(visitor)
		if(stale_redirect)
			var/mob/living/carbon/human/avatar = allocate_minded_human()
			qdel(avatar)
			visitor.audiovisual_redirect = avatar
		visitor.AddElement(/datum/element/dusts_on_catatonia)
		element.process()
		TEST_ASSERT_EQUAL(visitor.stat, DEAD, "Брошенное тело рассыпается, если активного VR-сеанса нет.")
		TEST_ASSERT(wait_for_qdeleted(visitor, 2 SECONDS), "Брошенное тело удаляется после анимации распыления.")
