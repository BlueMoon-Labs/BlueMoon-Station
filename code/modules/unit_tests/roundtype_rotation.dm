/datum/unit_test/roundtype_rotation_history
	requires_full_map = FALSE

/datum/unit_test/roundtype_rotation_history/Run()
	var/list/original = list(ROUNDTYPE_DYNAMIC_MEDIUM, ROUNDTYPE_DYNAMIC_HARD, ROUNDTYPE_EXTENDED)
	var/list/shifted = SSpersistence.next_recent_round_types(original, ROUNDTYPE_DYNAMIC_LIGHT)
	TEST_ASSERT_EQUAL(jointext(shifted, ","), "[ROUNDTYPE_DYNAMIC_LIGHT],[ROUNDTYPE_DYNAMIC_MEDIUM],[ROUNDTYPE_DYNAMIC_HARD]", "Полноценный раунд не встал первым в историю")
	TEST_ASSERT_EQUAL(jointext(original, ","), "[ROUNDTYPE_DYNAMIC_MEDIUM],[ROUNDTYPE_DYNAMIC_HARD],[ROUNDTYPE_EXTENDED]", "Расчёт новой истории испортил исходный список")

	shifted = SSpersistence.next_recent_round_types(list(), ROUNDTYPE_EXTENDED)
	TEST_ASSERT_EQUAL(jointext(shifted, ","), "[ROUNDTYPE_EXTENDED],,", "Пустая история не дополнилась до трёх записей")

	var/list/maps = list("BoxStation", "MetaStation")
	var/list/streaks = list()
	for(var/round_index in 1 to 4)
		streaks = SSpersistence.next_vote_streaks(streaks, maps, "MetaStation")
	TEST_ASSERT_EQUAL(streaks["BoxStation"], 4, "Не учтены четыре поражения карты")
	var/list/next = SSpersistence.next_vote_streaks(streaks, maps, "BoxStation")
	TEST_ASSERT_EQUAL(next["BoxStation"], -1, "Победившая карта сохранила бонус")
	TEST_ASSERT_EQUAL(next["MetaStation"], 1, "Проигравшая карта сохранила штраф")
	TEST_ASSERT_EQUAL(streaks["BoxStation"], 4, "Переголосование изменило исходную историю")
	next = SSpersistence.next_vote_streaks(next, list("BoxStation"), "BoxStation")
	TEST_ASSERT_EQUAL(next["MetaStation"], 1, "Карта получила бонус вне бюллетеня")

// Пересчёт серверного часа в МСК при разных часовых поясах.
/datum/unit_test/roundtype_rotation_msk_hours
	var/saved_offset

/datum/unit_test/roundtype_rotation_msk_hours/Run()
	saved_offset = GLOB.timezoneOffset
	GLOB.timezoneOffset = 0
	TEST_ASSERT_EQUAL(server_hour_to_msk(22), 1, "22 по UTC это 1 по МСК")
	TEST_ASSERT_EQUAL(server_hour_to_msk(9), 12, "9 по UTC это 12 по МСК")
	GLOB.timezoneOffset = MSK_UTC_OFFSET_HOURS HOURS
	TEST_ASSERT_EQUAL(server_hour_to_msk(22), 22, "Сервер в МСК не должен сдвигать часы")
	TEST_ASSERT_EQUAL(server_hour_to_msk(0), 0, "Сервер в МСК не должен сдвигать полночь")
	GLOB.timezoneOffset = 5 HOURS
	TEST_ASSERT_EQUAL(server_hour_to_msk(1), 23, "1 по UTC+5 это 23 по МСК предыдущих суток")

/datum/unit_test/roundtype_rotation_msk_hours/Destroy()
	if(!isnull(saved_offset))
		GLOB.timezoneOffset = saved_offset
	return ..()

/datum/unit_test/roundtype_hard_team_runoff
	requires_full_map = FALSE
	var/saved_game_state
	var/saved_time_left
	var/saved_round_type
	var/saved_master_mode
	var/saved_midround_recorded
	var/saved_vote_system
	var/saved_question
	var/saved_display_votes
	var/list/saved_choices
	var/list/saved_voted
	var/saved_hard_team_ballot
	var/list/saved_pending_runoff
	var/list/saved_runoff_streaks
	var/saved_teambased_multiplier

/datum/unit_test/roundtype_hard_team_runoff/Run()
	saved_game_state = SSticker.current_state
	saved_time_left = SSticker.timeLeft
	saved_round_type = GLOB.round_type
	saved_master_mode = GLOB.master_mode
	saved_midround_recorded = GLOB.midround_recorded
	saved_vote_system = SSvote.vote_system
	saved_question = SSvote.question
	saved_display_votes = SSvote.display_votes
	saved_choices = SSvote.choices.Copy()
	saved_voted = SSvote.voted.Copy()
	saved_hard_team_ballot = SSvote.roundtype_hard_team_runoff_ballot
	saved_pending_runoff = SSpersistence.pending_runoff_streaks
	saved_runoff_streaks = SSpersistence.runoff_streaks
	SSpersistence.runoff_streaks = list()
	saved_teambased_multiplier = CONFIG_GET(number/dynamic_teambased_vote_multiplier)

	TEST_ASSERT_NULL(SSvote.mode, "Перед тестом уже идёт голосование [SSvote.mode]")
	SSticker.current_state = GAME_STATE_PREGAME
	CONFIG_SET(number/dynamic_teambased_vote_multiplier, 1)
	// RecordDynamicType не должен писать файл из юнит-теста.
	GLOB.midround_recorded = TRUE

	run_ballot(ROUNDTYPE_DYNAMIC_HARD, 3, 1)
	TEST_ASSERT_EQUAL(GLOB.round_type, ROUNDTYPE_DYNAMIC_HARD, "Победитель второго тура [ROUNDTYPE_DYNAMIC_HARD] подменён на [GLOB.round_type]")
	TEST_ASSERT_EQUAL(GLOB.master_mode, ROUNDTYPE_DYNAMIC_HARD, "Победитель второго тура не передан в master_mode: [GLOB.master_mode]")

	SSpersistence.runoff_streaks = SSpersistence.pending_runoff_streaks
	run_ballot(ROUNDTYPE_DYNAMIC_HARD, 3, 1)
	SSpersistence.runoff_streaks = SSpersistence.pending_runoff_streaks
	// После двух побед Hard получает 4 × 0,5, а Team-Based — 2 × 1,5.
	run_ballot(ROUNDTYPE_DYNAMIC_TEAMBASED, 4, 2)
	TEST_ASSERT_EQUAL(SSpersistence.pending_runoff_streaks[ROUNDTYPE_DYNAMIC_TEAMBASED], -1, "Победа не сбросила накопленный бонус")
	TEST_ASSERT_EQUAL(GLOB.round_type, ROUNDTYPE_DYNAMIC_TEAMBASED, "Победитель второго тура [ROUNDTYPE_DYNAMIC_TEAMBASED] подменён на [GLOB.round_type]")
	TEST_ASSERT_EQUAL(GLOB.master_mode, ROUNDTYPE_DYNAMIC_TEAMBASED, "Победитель второго тура не передан в master_mode: [GLOB.master_mode]")

	run_ballot(null, 0, 0)
	TEST_ASSERT_EQUAL(GLOB.round_type, ROUNDTYPE_DYNAMIC_MEDIUM, "Второй тур без голосов не откатился на [ROUNDTYPE_DYNAMIC_MEDIUM]: [GLOB.round_type]")
	TEST_ASSERT_EQUAL(GLOB.master_mode, ROUNDTYPE_DYNAMIC_MEDIUM, "Второй тур без голосов не передан в master_mode: [GLOB.master_mode]")

// Отыгрывает бюллетень второго тура Hard/Team-Based с указанным числом голосов.
/datum/unit_test/roundtype_hard_team_runoff/proc/run_ballot(expected_winner, hard_votes, team_votes)
	SSvote.mode = "roundtype"
	SSvote.vote_system = PLURALITY_VOTING
	SSvote.display_votes = SHOW_RESULTS|SHOW_WINNER
	SSvote.question = "Тестовый второй тур"
	SSvote.choices = list()
	SSvote.choices.Add(ROUNDTYPE_DYNAMIC_HARD)
	SSvote.choices.Add(ROUNDTYPE_DYNAMIC_TEAMBASED)
	// Как submit_vote(): счётчики лежат в ассоциациях по названию режима.
	SSvote.choices[ROUNDTYPE_DYNAMIC_HARD] += hard_votes
	SSvote.choices[ROUNDTYPE_DYNAMIC_TEAMBASED] += team_votes
	SSvote.voted = list()
	SSvote.roundtype_hard_team_runoff_ballot = TRUE
	TEST_ASSERT_EQUAL(SSvote.result(), expected_winner, "result() вернул не того победителя второго тура")

/datum/unit_test/roundtype_hard_team_runoff/Destroy()
	if(SSvote.mode)
		SSvote.reset()
	SSticker.current_state = saved_game_state
	SSticker.timeLeft = saved_time_left
	GLOB.round_type = saved_round_type
	GLOB.master_mode = saved_master_mode
	GLOB.midround_recorded = saved_midround_recorded
	SSvote.vote_system = saved_vote_system
	SSvote.question = saved_question
	SSvote.display_votes = saved_display_votes
	SSvote.choices = saved_choices
	SSvote.voted = saved_voted
	SSvote.roundtype_hard_team_runoff_ballot = saved_hard_team_ballot
	SSpersistence.pending_runoff_streaks = saved_pending_runoff
	SSpersistence.runoff_streaks = saved_runoff_streaks
	CONFIG_SET(number/dynamic_teambased_vote_multiplier, saved_teambased_multiplier)
	return ..()

/// Сохранённый master_mode конкретной вариации подтягивает round_type на старте раунда
/datum/unit_test/roundtype_master_mode_sync
	requires_full_map = FALSE
	var/saved_round_type
	var/saved_master_mode

/datum/unit_test/roundtype_master_mode_sync/Run()
	saved_round_type = GLOB.round_type
	saved_master_mode = GLOB.master_mode

	GLOB.round_type = ROUNDTYPE_DYNAMIC_MEDIUM
	GLOB.master_mode = ROUNDTYPE_DYNAMIC_HARD
	SSticker.sync_round_type_from_master_mode()
	TEST_ASSERT_EQUAL(GLOB.round_type, ROUNDTYPE_DYNAMIC_HARD, "master_mode [ROUNDTYPE_DYNAMIC_HARD] не подтянул round_type: [GLOB.round_type]")

	GLOB.round_type = ROUNDTYPE_DYNAMIC_MEDIUM
	GLOB.master_mode = ROUNDTYPE_DYNAMIC_TEAMBASED
	SSticker.sync_round_type_from_master_mode()
	TEST_ASSERT_EQUAL(GLOB.round_type, ROUNDTYPE_DYNAMIC_TEAMBASED, "master_mode [ROUNDTYPE_DYNAMIC_TEAMBASED] не подтянул round_type: [GLOB.round_type]")

	GLOB.round_type = ROUNDTYPE_DYNAMIC_HARD
	GLOB.master_mode = ROUNDTYPE_DYNAMIC
	SSticker.sync_round_type_from_master_mode()
	TEST_ASSERT_EQUAL(GLOB.round_type, ROUNDTYPE_DYNAMIC_MEDIUM, "master_mode [ROUNDTYPE_DYNAMIC] не нормализован в [ROUNDTYPE_DYNAMIC_MEDIUM]: [GLOB.round_type]")

	GLOB.round_type = ROUNDTYPE_DYNAMIC_MEDIUM
	GLOB.master_mode = "traitor"
	SSticker.sync_round_type_from_master_mode()
	TEST_ASSERT_EQUAL(GLOB.round_type, ROUNDTYPE_DYNAMIC_MEDIUM, "Нединамический master_mode сбил round_type на [GLOB.round_type]")

/datum/unit_test/roundtype_master_mode_sync/Destroy()
	GLOB.round_type = saved_round_type
	GLOB.master_mode = saved_master_mode
	return ..()
