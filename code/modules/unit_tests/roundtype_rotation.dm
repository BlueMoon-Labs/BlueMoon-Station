/// Серия режимов применяется только при онлайне не ниже порога и вне ночного окна, окно может идти через полночь
/datum/unit_test/roundtype_rotation_applies
	requires_full_map = FALSE
	var/list/saved_config

/datum/unit_test/roundtype_rotation_applies/Run()
	saved_config = list(
		"min_players" = CONFIG_GET(number/roundtype_rotation_min_players),
		"night_start" = CONFIG_GET(number/roundtype_rotation_night_start_hour),
		"night_end" = CONFIG_GET(number/roundtype_rotation_night_end_hour),
	)
	CONFIG_SET(number/roundtype_rotation_min_players, 60)
	CONFIG_SET(number/roundtype_rotation_night_start_hour, 22)
	CONFIG_SET(number/roundtype_rotation_night_end_hour, 9)

	TEST_ASSERT(!SSvote.roundtype_rotation_applies(59, 15), "Серия применилась при онлайне 59 из 60")
	TEST_ASSERT(SSvote.roundtype_rotation_applies(60, 15), "Серия не применилась при онлайне ровно 60 днём")
	TEST_ASSERT(!SSvote.roundtype_rotation_applies(80, 22), "Серия применилась в 22, на начале ночного окна")
	TEST_ASSERT(!SSvote.roundtype_rotation_applies(80, 23), "Серия применилась в 23")
	TEST_ASSERT(!SSvote.roundtype_rotation_applies(80, 0), "Серия применилась в полночь")
	TEST_ASSERT(!SSvote.roundtype_rotation_applies(80, 8), "Серия применилась в 8, до конца ночного окна")
	TEST_ASSERT(SSvote.roundtype_rotation_applies(80, 9), "Серия не применилась в 9, когда ночь уже кончилась")
	TEST_ASSERT(SSvote.roundtype_rotation_applies(80, 21), "Серия не применилась в 21, до начала ночи")

	CONFIG_SET(number/roundtype_rotation_night_start_hour, 1)
	CONFIG_SET(number/roundtype_rotation_night_end_hour, 7)
	TEST_ASSERT(!SSvote.roundtype_rotation_applies(80, 3), "Серия применилась внутри окна 1-7")
	TEST_ASSERT(SSvote.roundtype_rotation_applies(80, 0), "Серия не применилась в 0 при окне 1-7")
	TEST_ASSERT(SSvote.roundtype_rotation_applies(80, 7), "Серия не применилась в 7 при окне 1-7")

/datum/unit_test/roundtype_rotation_applies/Destroy()
	if(saved_config)
		CONFIG_SET(number/roundtype_rotation_min_players, saved_config["min_players"])
		CONFIG_SET(number/roundtype_rotation_night_start_hour, saved_config["night_start"])
		CONFIG_SET(number/roundtype_rotation_night_end_hour, saved_config["night_end"])
	return ..()

/// check_combo() видит две одинаковые группы в начале истории режимов
/datum/unit_test/roundtype_rotation_combo
	requires_full_map = FALSE
	var/list/saved_round_types

/datum/unit_test/roundtype_rotation_combo/Run()
	saved_round_types = SSpersistence.saved_round_types

	SSpersistence.saved_round_types = list(ROUNDTYPE_DYNAMIC_MEDIUM, ROUNDTYPE_DYNAMIC_HARD, ROUNDTYPE_EXTENDED)
	TEST_ASSERT_EQUAL(SSvote.check_combo(), ROUNDTYPE_ROTATION_HEAVY, "Medium и Hard подряд не дали тяжёлую серию")

	SSpersistence.saved_round_types = list(ROUNDTYPE_EXTENDED, ROUNDTYPE_DYNAMIC_LIGHT, ROUNDTYPE_DYNAMIC_HARD)
	TEST_ASSERT_EQUAL(SSvote.check_combo(), ROUNDTYPE_ROTATION_LIGHT, "Extended и Light подряд не дали лёгкую серию")

	SSpersistence.saved_round_types = list(ROUNDTYPE_DYNAMIC_MEDIUM, ROUNDTYPE_EXTENDED, ROUNDTYPE_DYNAMIC_HARD)
	TEST_ASSERT(!SSvote.check_combo(), "Серия нашлась там, где группы чередуются")

/datum/unit_test/roundtype_rotation_combo/Destroy()
	SSpersistence.saved_round_types = saved_round_types
	return ..()

/// Без серии или вне полноценного раунда бюллетень полный, в полноценном раунде серия оставляет только другую группу
/datum/unit_test/roundtype_rotation_ballot
	requires_full_map = FALSE

/datum/unit_test/roundtype_rotation_ballot/Run()
	var/list/ballot = SSvote.roundtype_ballot_choices(ROUNDTYPE_ROTATION_HEAVY, FALSE)
	TEST_ASSERT_EQUAL(length(ballot), 2, "Тяжёлая серия сузила бюллетень в неполноценном раунде: [jointext(ballot, ", ")]")
	TEST_ASSERT(ROUNDTYPE_DYNAMIC in ballot, "В неполноценном раунде из бюллетеня пропал [ROUNDTYPE_DYNAMIC]: [jointext(ballot, ", ")]")

	ballot = SSvote.roundtype_ballot_choices(FALSE, TRUE)
	TEST_ASSERT_EQUAL(length(ballot), 2, "Без серии бюллетень сузился: [jointext(ballot, ", ")]")

	ballot = SSvote.roundtype_ballot_choices(ROUNDTYPE_ROTATION_HEAVY, TRUE)
	TEST_ASSERT_EQUAL(length(ballot), 1, "Тяжёлая серия в полноценном раунде не сузила бюллетень: [jointext(ballot, ", ")]")
	TEST_ASSERT_EQUAL(SSvote.get_roundtype_rotation_group(ballot[1]), ROUNDTYPE_ROTATION_LIGHT, "После тяжёлой серии в бюллетене остался [ballot[1]]")

	ballot = SSvote.roundtype_ballot_choices(ROUNDTYPE_ROTATION_LIGHT, TRUE)
	TEST_ASSERT_EQUAL(jointext(ballot, ", "), ROUNDTYPE_DYNAMIC, "После лёгкой серии в бюллетене не один динамик")

/// Неполноценный раунд не двигает историю режимов, полноценный ставит свой тип первым
/datum/unit_test/roundtype_rotation_history
	requires_full_map = FALSE
	var/list/saved_round_types

/datum/unit_test/roundtype_rotation_history/Run()
	saved_round_types = SSpersistence.saved_round_types
	SSpersistence.saved_round_types = list(ROUNDTYPE_DYNAMIC_MEDIUM, ROUNDTYPE_DYNAMIC_HARD, ROUNDTYPE_EXTENDED)

	SSpersistence.RecordRecentRoundType(ROUNDTYPE_DYNAMIC_HARD, FALSE)
	TEST_ASSERT_EQUAL(jointext(SSpersistence.saved_round_types, ","), "[ROUNDTYPE_DYNAMIC_MEDIUM],[ROUNDTYPE_DYNAMIC_HARD],[ROUNDTYPE_EXTENDED]", "Неполноценный раунд записался в историю режимов")

	var/list/original = list(ROUNDTYPE_DYNAMIC_MEDIUM, ROUNDTYPE_DYNAMIC_HARD, ROUNDTYPE_EXTENDED)
	var/list/shifted = SSpersistence.next_recent_round_types(original, ROUNDTYPE_DYNAMIC_LIGHT)
	TEST_ASSERT_EQUAL(jointext(shifted, ","), "[ROUNDTYPE_DYNAMIC_LIGHT],[ROUNDTYPE_DYNAMIC_MEDIUM],[ROUNDTYPE_DYNAMIC_HARD]", "Полноценный раунд не встал первым в историю")
	TEST_ASSERT_EQUAL(jointext(original, ","), "[ROUNDTYPE_DYNAMIC_MEDIUM],[ROUNDTYPE_DYNAMIC_HARD],[ROUNDTYPE_EXTENDED]", "Расчёт новой истории испортил исходный список")

	shifted = SSpersistence.next_recent_round_types(list(), ROUNDTYPE_EXTENDED)
	TEST_ASSERT_EQUAL(jointext(shifted, ","), "[ROUNDTYPE_EXTENDED],,", "Пустая история не дополнилась до трёх записей")

/datum/unit_test/roundtype_rotation_history/Destroy()
	SSpersistence.saved_round_types = saved_round_types
	return ..()

/// Голосование без голосов в полноценном раунде после серии берёт режим из другой группы
/datum/unit_test/roundtype_rotation_no_votes
	requires_full_map = FALSE
	var/list/saved_round_types
	var/saved_counts_for_rotation

/datum/unit_test/roundtype_rotation_no_votes/Run()
	saved_round_types = SSpersistence.saved_round_types
	saved_counts_for_rotation = GLOB.round_counts_for_rotation
	GLOB.round_counts_for_rotation = TRUE

	SSpersistence.saved_round_types = list(ROUNDTYPE_DYNAMIC_MEDIUM, ROUNDTYPE_DYNAMIC_HARD, ROUNDTYPE_EXTENDED)
	var/picked = SSvote.pick_roundtype_without_votes()
	TEST_ASSERT_EQUAL(SSvote.get_roundtype_rotation_group(picked), ROUNDTYPE_ROTATION_LIGHT, "После тяжёлой серии без голосов выбран [picked]")

	SSpersistence.saved_round_types = list(ROUNDTYPE_EXTENDED, ROUNDTYPE_DYNAMIC_LIGHT, ROUNDTYPE_DYNAMIC_MEDIUM)
	picked = SSvote.pick_roundtype_without_votes()
	TEST_ASSERT_EQUAL(SSvote.get_roundtype_rotation_group(picked), ROUNDTYPE_ROTATION_HEAVY, "После лёгкой серии без голосов выбран [picked]")

/datum/unit_test/roundtype_rotation_no_votes/Destroy()
	SSpersistence.saved_round_types = saved_round_types
	GLOB.round_counts_for_rotation = saved_counts_for_rotation
	return ..()

/// Выбор режима в лобби запоминает признаки ротации; после старта раунда они не меняются
/datum/unit_test/roundtype_rotation_eligibility
	requires_full_map = FALSE
	var/list/saved_config
	var/saved_counts_for_rotation
	var/saved_hour_ok
	var/saved_game_state

/datum/unit_test/roundtype_rotation_eligibility/Run()
	saved_config = list(
		"min_players" = CONFIG_GET(number/roundtype_rotation_min_players),
		"night_start" = CONFIG_GET(number/roundtype_rotation_night_start_hour),
		"night_end" = CONFIG_GET(number/roundtype_rotation_night_end_hour),
	)
	saved_counts_for_rotation = GLOB.round_counts_for_rotation
	saved_hour_ok = GLOB.round_rotation_hour_ok
	saved_game_state = SSticker.current_state
	var/current_hour = text2num(time2text(world.timeofday, "hh"))
	CONFIG_SET(number/roundtype_rotation_night_start_hour, (current_hour + 2) % 24)
	CONFIG_SET(number/roundtype_rotation_night_end_hour, (current_hour + 3) % 24)

	SSticker.current_state = GAME_STATE_PREGAME
	CONFIG_SET(number/roundtype_rotation_min_players, 0)
	GLOB.round_counts_for_rotation = FALSE
	GLOB.round_rotation_hour_ok = FALSE
	var/applies = SSvote.update_round_rotation_eligibility()
	var/counted_day = GLOB.round_counts_for_rotation
	CONFIG_SET(number/roundtype_rotation_min_players, 1000)
	SSvote.update_round_rotation_eligibility()
	var/counted_low_pop = GLOB.round_counts_for_rotation
	var/hour_ok_low_pop = GLOB.round_rotation_hour_ok
	SSticker.current_state = saved_game_state
	CONFIG_SET(number/roundtype_rotation_min_players, 0)
	SSvote.update_round_rotation_eligibility()

	TEST_ASSERT(applies, "Днём без порога онлайна ротация не применилась")
	TEST_ASSERT(counted_day, "Выбор режима в лобби не засчитал раунд в ротацию")
	TEST_ASSERT(!counted_low_pop, "Раунд с онлайном ниже порога засчитался в ротацию")
	TEST_ASSERT(hour_ok_low_pop, "Низкий онлайн на старте запретил засчитать раунд по конечному онлайну")
	TEST_ASSERT_EQUAL(GLOB.round_rotation_hour_ok, hour_ok_low_pop, "Признак ночного окна поменялся после старта раунда")
	TEST_ASSERT(!GLOB.round_counts_for_rotation, "Признак ротации поменялся после старта раунда")

/datum/unit_test/roundtype_rotation_eligibility/Destroy()
	if(saved_config)
		CONFIG_SET(number/roundtype_rotation_min_players, saved_config["min_players"])
		CONFIG_SET(number/roundtype_rotation_night_start_hour, saved_config["night_start"])
		CONFIG_SET(number/roundtype_rotation_night_end_hour, saved_config["night_end"])
		GLOB.round_counts_for_rotation = saved_counts_for_rotation
		GLOB.round_rotation_hour_ok = saved_hour_ok
		SSticker.current_state = saved_game_state
	return ..()

/// Раунд идёт в историю ротации по конечному онлайну: низкий старт не мешает, высокий старт не гарантирует
/datum/unit_test/roundtype_rotation_end_population
	requires_full_map = FALSE
	var/saved_min_players
	var/saved_hour_ok

/datum/unit_test/roundtype_rotation_end_population/Run()
	saved_min_players = CONFIG_GET(number/roundtype_rotation_min_players)
	saved_hour_ok = GLOB.round_rotation_hour_ok
	CONFIG_SET(number/roundtype_rotation_min_players, 60)
	GLOB.round_rotation_hour_ok = TRUE

	TEST_ASSERT(!SSvote.round_counts_for_rotation_at_round_end(59), "Раунд засчитался при конечном онлайне 59 из 60")
	TEST_ASSERT(SSvote.round_counts_for_rotation_at_round_end(60), "Раунд не засчитался при конечном онлайне ровно 60")

	GLOB.round_rotation_hour_ok = FALSE
	TEST_ASSERT(!SSvote.round_counts_for_rotation_at_round_end(80), "Ночной раунд засчитался по конечному онлайну")

/datum/unit_test/roundtype_rotation_end_population/Destroy()
	if(!isnull(saved_min_players))
		CONFIG_SET(number/roundtype_rotation_min_players, saved_min_players)
	GLOB.round_rotation_hour_ok = saved_hour_ok
	return ..()

/// Часы ночного окна показываются игрокам по МСК при любом поясе сервера.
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

// Второй тур сохраняет победителя, а уже следующий раунд после Hard/Team-Based принудительно становится Medium.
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
	var/saved_previous_round_type
	var/saved_counts_for_rotation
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
	saved_previous_round_type = SSpersistence.previous_round_type
	saved_counts_for_rotation = GLOB.round_counts_for_rotation
	saved_teambased_multiplier = CONFIG_GET(number/dynamic_teambased_vote_multiplier)

	TEST_ASSERT_NULL(SSvote.mode, "Перед тестом уже идёт голосование [SSvote.mode]")
	SSticker.current_state = GAME_STATE_PREGAME
	SSpersistence.previous_round_type = ""
	CONFIG_SET(number/dynamic_teambased_vote_multiplier, 1)
	// RecordDynamicType не должен писать файл из юнит-теста.
	GLOB.midround_recorded = TRUE

	run_ballot(ROUNDTYPE_DYNAMIC_HARD, 3, 1)
	TEST_ASSERT_EQUAL(GLOB.round_type, ROUNDTYPE_DYNAMIC_HARD, "Победитель второго тура [ROUNDTYPE_DYNAMIC_HARD] подменён на [GLOB.round_type]")
	TEST_ASSERT_EQUAL(GLOB.master_mode, ROUNDTYPE_DYNAMIC_HARD, "Победитель второго тура не передан в master_mode: [GLOB.master_mode]")

	run_ballot(ROUNDTYPE_DYNAMIC_TEAMBASED, 1, 3)
	TEST_ASSERT_EQUAL(GLOB.round_type, ROUNDTYPE_DYNAMIC_TEAMBASED, "Победитель второго тура [ROUNDTYPE_DYNAMIC_TEAMBASED] подменён на [GLOB.round_type]")
	TEST_ASSERT_EQUAL(GLOB.master_mode, ROUNDTYPE_DYNAMIC_TEAMBASED, "Победитель второго тура не передан в master_mode: [GLOB.master_mode]")

	run_ballot(null, 0, 0)
	TEST_ASSERT_EQUAL(GLOB.round_type, ROUNDTYPE_DYNAMIC_MEDIUM, "Второй тур без голосов не откатился на [ROUNDTYPE_DYNAMIC_MEDIUM]: [GLOB.round_type]")
	TEST_ASSERT_EQUAL(GLOB.master_mode, ROUNDTYPE_DYNAMIC_MEDIUM, "Второй тур без голосов не передан в master_mode: [GLOB.master_mode]")

	for(var/previous_round_type in list(ROUNDTYPE_DYNAMIC_HARD, ROUNDTYPE_DYNAMIC_TEAMBASED))
		SSpersistence.previous_round_type = previous_round_type
		for(var/rotation_applies in list(FALSE, TRUE))
			for(var/combo in list(FALSE, ROUNDTYPE_ROTATION_HEAVY, ROUNDTYPE_ROTATION_LIGHT))
				var/list/ballot = SSvote.roundtype_ballot_choices(combo, rotation_applies)
				TEST_ASSERT_EQUAL(length(ballot), 1, "После [previous_round_type] бюллетень не ограничен одним режимом")
				TEST_ASSERT_EQUAL(ballot[1], ROUNDTYPE_DYNAMIC_MEDIUM, "После [previous_round_type] бюллетень не предлагает Medium")
			GLOB.round_counts_for_rotation = rotation_applies
			TEST_ASSERT_EQUAL(SSvote.pick_roundtype_without_votes(), ROUNDTYPE_DYNAMIC_MEDIUM, "После [previous_round_type] выбор без голосов не гарантирует Medium")

		// Даже повторное голосование или старый бюллетень второго тура не должны обходить правило.
		run_ballot(ROUNDTYPE_DYNAMIC_MEDIUM, 3, 1)
		TEST_ASSERT_EQUAL(GLOB.round_type, ROUNDTYPE_DYNAMIC_MEDIUM, "После [previous_round_type] победа Hard не переведена в Medium")
		TEST_ASSERT_EQUAL(GLOB.master_mode, ROUNDTYPE_DYNAMIC_MEDIUM, "После [previous_round_type] master_mode не переведён в Medium")
		run_ballot(ROUNDTYPE_DYNAMIC_MEDIUM, 1, 3)
		TEST_ASSERT_EQUAL(GLOB.round_type, ROUNDTYPE_DYNAMIC_MEDIUM, "Повторное голосование после [previous_round_type] отменило Medium")
		run_ballot(null, 0, 0)
		TEST_ASSERT_EQUAL(GLOB.round_type, ROUNDTYPE_DYNAMIC_MEDIUM, "После [previous_round_type] голосование без голосов отменило Medium")
		TEST_ASSERT_EQUAL(GLOB.master_mode, ROUNDTYPE_DYNAMIC_MEDIUM, "После [previous_round_type] без голосов master_mode не равен Medium")

	SSpersistence.previous_round_type = ROUNDTYPE_DYNAMIC_MEDIUM
	run_ballot(ROUNDTYPE_DYNAMIC_HARD, 3, 1)
	TEST_ASSERT_EQUAL(GLOB.round_type, ROUNDTYPE_DYNAMIC_HARD, "После Medium запрет на Hard не снялся")
	run_ballot(ROUNDTYPE_DYNAMIC_TEAMBASED, 1, 3)
	TEST_ASSERT_EQUAL(GLOB.round_type, ROUNDTYPE_DYNAMIC_TEAMBASED, "После Medium запрет на Team-Based не снялся")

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
	SSpersistence.previous_round_type = saved_previous_round_type
	GLOB.round_counts_for_rotation = saved_counts_for_rotation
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
