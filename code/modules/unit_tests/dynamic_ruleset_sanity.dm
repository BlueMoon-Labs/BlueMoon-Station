/// Verifies that roundstart dynamic rulesets are setup properly without external configuration.
/datum/unit_test/dynamic_roundstart_ruleset_sanity

/datum/unit_test/dynamic_roundstart_ruleset_sanity/Run()
	for (var/_ruleset in subtypesof(/datum/dynamic_ruleset/roundstart))
		var/datum/dynamic_ruleset/roundstart/ruleset = _ruleset

		var/has_scaling_cost = initial(ruleset.scaling_cost)
		var/is_lone = initial(ruleset.flags) & (LONE_RULESET | HIGH_IMPACT_RULESET)

		if (has_scaling_cost && is_lone)
			TEST_FAIL("[ruleset] has a scaling_cost, but is also a lone/highlander ruleset.")
		else if (!has_scaling_cost && !is_lone)
			TEST_FAIL("[ruleset] has no scaling cost, but is also not a lone/highlander ruleset.")

/// Verifies that dynamic rulesets have unique antag_flag.
/datum/unit_test/dynamic_unique_antag_flags

/datum/unit_test/dynamic_unique_antag_flags/Run()
	var/list/known_antag_flags = list()

	for (var/datum/dynamic_ruleset/ruleset as anything in subtypesof(/datum/dynamic_ruleset))
		if (isnull(initial(ruleset.antag_datum)))
			continue

		var/antag_flag = initial(ruleset.antag_flag)

		if (isnull(antag_flag))
			TEST_FAIL("[ruleset] has a null antag_flag!")
			continue

		// Подтип, унаследовавший флаг от родительского правила (клоун-опы от ядерщиков),
		// намеренно берёт кандидатов из того же пула предпочтений и конкурентом ему не является.
		var/datum/dynamic_ruleset/parent_ruleset = type2parent(ruleset)
		if (ispath(parent_ruleset, /datum/dynamic_ruleset) && initial(parent_ruleset.antag_flag) == antag_flag)
			continue

		if (antag_flag in known_antag_flags)
			TEST_FAIL("[ruleset] has a non-unique antag_flag [antag_flag] (used by [known_antag_flags[antag_flag]])!")
			continue

		known_antag_flags[antag_flag] = ruleset

/// Проверяет выдачу нескольких еретиков с учётом кандидатов, бюджета и нормы одного на двадцать игроков.
/datum/unit_test/dynamic_heretics_scaling/Run()
	var/datum/game_mode/dynamic/test_mode = allocate(/datum/game_mode/dynamic)
	var/list/cases = list(list(20, 1, 1), list(20, 8, 1), list(60, 3, 3), list(60, 8, 3))
	for(var/list/test_case as anything in cases)
		test_mode.roundstart_pop_ready = test_case[1]
		var/candidate_count = test_case[2]
		var/datum/dynamic_ruleset/roundstart/heretics/rule = allocate(/datum/dynamic_ruleset/roundstart/heretics)
		rule.mode = test_mode
		for(var/candidate_index in 1 to candidate_count)
			var/mob/living/carbon/human/candidate = allocate(/mob/living/carbon/human)
			candidate.mind_initialize()
			rule.candidates += candidate

		var/expected_count = test_case[3]
		var/scaling_cost = rule.scale_up(test_mode.roundstart_pop_ready, candidate_count)
		TEST_ASSERT_EQUAL(rule.scaled_times, expected_count - 1, "Онлайн [test_case[1]], кандидатов [candidate_count]: масштабирование учитывает кандидатов и норму на онлайн")
		TEST_ASSERT_EQUAL(scaling_cost, (expected_count - 1) * rule.scaling_cost, "Бюджет должен списываться только за доступные дополнительные роли")
		TEST_ASSERT(rule.pre_execute(test_mode.roundstart_pop_ready), "Выдача ролей должна завершиться успешно")
		TEST_ASSERT_EQUAL(length(rule.assigned), expected_count, "Должно выдаваться ожидаемое число еретиков")
		for(var/datum/mind/assigned_mind as anything in rule.assigned)
			TEST_ASSERT_EQUAL(assigned_mind.special_role, ROLE_HERETIC, "Каждый выбранный кандидат должен получить роль еретика")

// Фиксированная пятёрка доступна только тяжёлым профилям и не складывается с обычными еретиками.
/datum/unit_test/dynamic_heretic_quintet/Run()
	var/datum/game_mode/dynamic/test_mode = allocate(/datum/game_mode/dynamic)
	var/datum/dynamic_ruleset/roundstart/heretics/ordinary = allocate(/datum/dynamic_ruleset/roundstart/heretics)
	var/datum/dynamic_ruleset/roundstart/heretics/quintet/rule = allocate(/datum/dynamic_ruleset/roundstart/heretics/quintet)
	rule.mode = test_mode
	TEST_ASSERT_EQUAL(length(rule.required_round_type), 2, "Пятёрка разрешена ровно в двух профилях")
	for(var/round_type in list(ROUNDTYPE_DYNAMIC_TEAMBASED, ROUNDTYPE_DYNAMIC_HARD))
		var/datum/director_profile/profile = director_profile_for(round_type)
		allocated += profile
		TEST_ASSERT(round_type in rule.required_round_type, "Пятёрка доступна в [round_type]")
		TEST_ASSERT(rule.cost <= profile.roundstart_budget_min, "Стартовый бюджет [round_type] покрывает пятёрку")
		TEST_ASSERT(rule.acceptable(30, test_mode.estimate_display_threat(profile.roundstart_budget_min, profile.base_drip)), "Пятёрка проходит порог угрозы профиля при 30 готовых игроках")
	TEST_ASSERT(!rule.acceptable(29, 100), "Ниже 30 готовых пятёрка не выпадает")
	TEST_ASSERT(test_mode.check_blocking(ordinary.blocking_rules, list(rule)), "Обычные еретики блокируются уже выбранной пятёркой")
	TEST_ASSERT(test_mode.check_blocking(rule.blocking_rules, list(ordinary)), "Пятёрка блокируется уже выбранными обычными еретиками")
	TEST_ASSERT_EQUAL(rule.antag_flag, ordinary.antag_flag, "Пятёрка использует обычное согласие на еретика")
	TEST_ASSERT_EQUAL(rule.antag_datum, ordinary.antag_datum, "Каждый получает обычную роль еретика")
	TEST_ASSERT(rule.weight > 0 && rule.enabled && !rule.admin_only, "Пятёрка участвует в естественном выборе")

	for(var/candidate_count in list(4, 5, 7))
		var/datum/dynamic_ruleset/roundstart/heretics/quintet/attempt = allocate(/datum/dynamic_ruleset/roundstart/heretics/quintet)
		attempt.mode = test_mode
		for(var/index in 1 to candidate_count)
			var/mob/living/carbon/human/candidate = allocate(/mob/living/carbon/human)
			candidate.mind_initialize()
			allocated += candidate.mind
			attempt.candidates += candidate
		attempt.scale_up(30, 20)
		TEST_ASSERT_EQUAL(attempt.scaled_times, 0, "Пятёрка не масштабируется")
		if(candidate_count < 5)
			TEST_ASSERT(!attempt.ready(30), "Четырёх кандидатов недостаточно")
			TEST_ASSERT(!attempt.pre_execute(30), "Недостаток кандидатов не приводит к частичному назначению")
			TEST_ASSERT_EQUAL(length(attempt.assigned), 0, "При отказе никто не выбран")
			for(var/mob/candidate as anything in attempt.candidates)
				TEST_ASSERT_NULL(candidate.mind.special_role, "Отказ не меняет роль кандидата")
			continue
		TEST_ASSERT(attempt.ready(30), "Пять и более кандидатов позволяют выбрать пятёрку")
		TEST_ASSERT(attempt.pre_execute(30), "Назначение пятёрки завершается успешно")
		TEST_ASSERT_EQUAL(length(attempt.assigned), 5, "Выбрано ровно пять разных разумов")
		TEST_ASSERT_EQUAL(length(attempt.candidates), candidate_count - 5, "Лишние кандидаты не затронуты")
		for(var/datum/mind/assigned_mind as anything in attempt.assigned)
			TEST_ASSERT_EQUAL(assigned_mind.special_role, ROLE_HERETIC, "Выбранный кандидат назначен еретиком")

/// Проверяет, что малф проходит пороги Medium при 15 готовых игроках и минимальной угрозе профиля.
/datum/unit_test/dynamic_malf_medium_reachable/Run()
	var/datum/game_mode/dynamic/test_mode = allocate(/datum/game_mode/dynamic)
	var/datum/director_profile/medium/profile = allocate(/datum/director_profile/medium)
	var/datum/dynamic_ruleset/roundstart/malf/rule = allocate(/datum/dynamic_ruleset/roundstart/malf)
	rule.mode = test_mode
	var/medium_min_threat = test_mode.estimate_display_threat(profile.roundstart_budget_min, profile.base_drip)
	TEST_ASSERT(ROUNDTYPE_DYNAMIC_MEDIUM in rule.required_round_type, "Малф должен быть разрешён в Medium")
	TEST_ASSERT(profile.roundstart_budget_min >= rule.cost, "Минимальный roundstart-бюджет Medium должен покрывать цену малфа")
	TEST_ASSERT(rule.acceptable(15, medium_min_threat), "Малф должен проходить порог при 15 готовых и угрозе [medium_min_threat]")
	TEST_ASSERT(!rule.acceptable(14, 100), "Ниже 15 готовых малф выпадать не должен")
