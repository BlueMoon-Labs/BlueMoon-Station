/// Вариант-проба: считает вызовы хуков, не держа ссылок на мобов.
/datum/heretic_subpath/unit_test_probe
	name = "Проба"
	choice_text = "Проба: вариант для теста"
	choice_state = "ash_sub_choose"
	chosen_text = "Вы выбираете пробу."
	choose_sound = 'modular_bluemoon/sound/heretic/ash_rekindle.ogg'
	codex_text = "Проба."
	var/chosen_calls = 0
	var/lost_calls = 0
	var/last_lost_body
	var/last_lose_body
	var/last_gain_body

/datum/heretic_subpath/unit_test_probe/on_chosen(datum/antagonist/heretic/heretic, mob/living/user)
	chosen_calls++

/datum/heretic_subpath/unit_test_probe/on_lost(datum/antagonist/heretic/heretic, mob/living/body)
	lost_calls++
	last_lost_body = body ? REF(body) : null

/datum/heretic_subpath/unit_test_probe/on_body_lose(datum/antagonist/heretic/heretic, mob/living/body)
	last_lose_body = REF(body)

/datum/heretic_subpath/unit_test_probe/on_body_gain(datum/antagonist/heretic/heretic, mob/living/body)
	last_gain_body = REF(body)

/// Развилки 16 старых путей: по три варианта, уникальные id, ступень своего пути, иконки и подписи в лимитах.
/datum/unit_test/heretic_subpaths_registry/Run()
	var/list/old_paths = list(PATH_ASH, PATH_RUST, PATH_FLESH, PATH_VOID, PATH_BLADE, PATH_MOON, PATH_COSMIC, PATH_LOCK, PATH_TIDE, PATH_GLASS, PATH_BLOOD, PATH_ECHO, PATH_SAND, PATH_WAX, PATH_SPIRIT, PATH_DANCE)
	var/list/seen_ids = list()
	for(var/path_id in GLOB.heretic_paths)
		var/datum/heretic_path/path = GLOB.heretic_paths[path_id]
		if(!(path_id in old_paths))
			TEST_ASSERT(!path.subpath_knowledge && !length(GLOB.heretic_subpaths[path_id]), "Путь [path_id] со своей развилкой не переведён на общий каркас.")
			continue
		TEST_ASSERT(path.subpath_knowledge in path.knowledge, "Ступень развилки [path.subpath_knowledge] - знание пути [path_id].")
		TEST_ASSERT(path.subpath_title && path.subpath_button, "У развилки пути [path_id] есть название и кнопка.")
		TEST_ASSERT(icon_exists(HERETIC_SUBPATH_ICON, path.subpath_choose_state), "Стейт кнопки [path.subpath_choose_state] есть в иконках развилок.")
		var/list/options = path.subpath_options()
		TEST_ASSERT_EQUAL(length(options), 3, "У пути [path_id] три варианта развилки.")
		var/last_order = -1
		for(var/datum/heretic_subpath/option as anything in options)
			TEST_ASSERT(option.id && !(option.id in seen_ids), "Id варианта [option.type] уникален.")
			seen_ids += option.id
			TEST_ASSERT_EQUAL(option.path_id, path_id, "Вариант [option.id] лежит в своём пути.")
			TEST_ASSERT(option.order > last_order, "Варианты пути [path_id] идут по order.")
			last_order = option.order
			TEST_ASSERT_EQUAL(heretic_subpath_datum(option.id), option, "Вариант [option.id] находится по id.")
			TEST_ASSERT(option.name && option.chosen_text, "У варианта [option.id] есть имя и текст выбора.")
			TEST_ASSERT(option.choice_text && length_char(option.choice_text) <= HERETIC_SUBPATH_CHOICE_LIMIT, "Подпись [option.id] в меню не пуста и не длиннее [HERETIC_SUBPATH_CHOICE_LIMIT]: [length_char(option.choice_text)].")
			TEST_ASSERT(option.codex_text && length_char(option.codex_text) <= HERETIC_SUBPATH_CODEX_LIMIT, "Строка кодекса [option.id] не пуста и не длиннее [HERETIC_SUBPATH_CODEX_LIMIT]: [length_char(option.codex_text)].")
			TEST_ASSERT(icon_exists(HERETIC_SUBPATH_ICON, option.choice_state), "Стейт [option.choice_state] есть в иконках развилок.")
			TEST_ASSERT(!option.choose_sound || isfile(option.choose_sound), "Звук выбора [option.id] - файл.")
		var/list/codex = path.subpath_codex_data()
		TEST_ASSERT_EQUAL(codex["stage"], path.knowledge.Find(path.subpath_knowledge), "Кодекс называет ступень развилки пути [path_id].")
		TEST_ASSERT_EQUAL(length(codex["options"]), 3, "Кодекс показывает три варианта пути [path_id].")
	TEST_ASSERT_EQUAL(length(GLOB.heretic_subpaths), length(old_paths), "Развилки есть только у старых путей.")

/// Кнопка со ступени, один выбор до сброса пути, хуки варианта при выборе, смене тела, сбросе и потере роли.
/datum/unit_test/heretic_subpath_choice
	var/datum/heretic_subpath/unit_test_probe/probe

/datum/unit_test/heretic_subpath_choice/Run()
	probe = new
	probe.id = "unit_test_probe"
	probe.path_id = PATH_ASH
	GLOB.heretic_subpaths[PATH_ASH] += probe
	var/datum/heretic_path/path = GLOB.heretic_paths[PATH_ASH]
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_ASH)
	var/mob/living/carbon/human/user = heretic.owner.current
	TEST_ASSERT(findtext(heretic.choose_subpath(user, HERETIC_SUBPATH_ASH_PYRE), "Маска безумия"), "До ступени развилки выбора нет.")
	TEST_ASSERT_NULL(heretic.subpath, "Отказ ничего не записал.")
	TEST_ASSERT(QDELETED(heretic.subpath_power), "До ступени кнопки нет.")
	TEST_ASSERT_EQUAL(heretic.subpath_state(), "", "До ступени кодекс о развилке молчит.")
	heretic.gain_knowledge(path.subpath_knowledge)
	var/obj/effect/proc_holder/spell/power = heretic.subpath_power
	TEST_ASSERT(!QDELETED(power) && (power in user.mind.spell_list), "Ступень развилки даёт кнопку выбора.")
	TEST_ASSERT_EQUAL(power.name, path.subpath_button, "Кнопка названа по развилке пути.")
	TEST_ASSERT_EQUAL(power.action_icon_state, path.subpath_choose_state, "Кнопка со значком развилки пути.")
	var/list/spells = list()
	heretic.collect_combat_spells(spells)
	TEST_ASSERT(power in spells, "Кнопка выбора среди способностей кодекса.")
	TEST_ASSERT(heretic.ability_hotkey_types.Find(power.type), "Кнопка выбора на горячей клавише.")
	TEST_ASSERT(findtext(heretic.subpath_state(), "ещё не выбрана"), "Кодекс напоминает о выборе.")
	TEST_ASSERT(findtext(heretic.choose_subpath(user, HERETIC_SUBPATH_RUST_GARDEN), "нет"), "Вариант чужого пути не выбрать.")
	var/mob/living/heretic_sound_listener/ear = allocate_sound_listener(get_step(user, EAST))
	TEST_ASSERT_NULL(heretic.choose_subpath(user, probe.id), "Вариант своего пути выбирается.")
	TEST_ASSERT(!("[probe.choose_sound]" in ear.heard), "Звук выбора развилки слышит только сам еретик.")
	TEST_ASSERT(heretic.subpath_is(probe.id) && !heretic.subpath_is(HERETIC_SUBPATH_ASH_PYRE), "subpath_is узнаёт выбранный вариант.")
	TEST_ASSERT_EQUAL(heretic_subpath_of(user), probe.id, "heretic_subpath_of читает выбор по телу.")
	var/datum/eldritch_knowledge/base = heretic.get_knowledge(path.knowledge[1])
	TEST_ASSERT(base.subpath_is(probe.id), "Знание пути видит выбор владельца.")
	TEST_ASSERT_EQUAL(probe.chosen_calls, 1, "Выбор вызывает on_chosen один раз.")
	TEST_ASSERT(QDELETED(power) && !(power in user.mind.spell_list), "Кнопка уходит после выбора.")
	TEST_ASSERT(findtext(heretic.choose_subpath(user, HERETIC_SUBPATH_ASH_PYRE), "до конца раунда"), "Второй выбор отклонён.")
	TEST_ASSERT(heretic.subpath_is(probe.id), "Выбор не сменился.")
	TEST_ASSERT_EQUAL(heretic.subpath_state(), "[path.subpath_title]: [probe.name].", "Кодекс называет выбранный вариант.")
	TEST_ASSERT(findtext(heretic.antag_panel(), probe.name), "Панель антага показывает вариант.")
	heretic.refresh_subpath_power()
	TEST_ASSERT(QDELETED(heretic.subpath_power), "Кнопка не возвращается после выбора.")
	var/mob/living/carbon/human/new_body = allocate(/mob/living/carbon/human, heretic_lead_test_spot(4, 4))
	heretic.owner.transfer_to(new_body)
	TEST_ASSERT_EQUAL(probe.last_lose_body, REF(user), "Вариант снимается со старого тела.")
	TEST_ASSERT_EQUAL(probe.last_gain_body, REF(new_body), "Вариант ложится на новое тело.")
	TEST_ASSERT(heretic.subpath_is(probe.id), "Выбор переходит в новое тело.")
	heretic.release_path(new_body)
	TEST_ASSERT_NULL(heretic.subpath, "Сброс пути снимает выбор.")
	TEST_ASSERT_EQUAL(probe.lost_calls, 1, "Сброс пути вызывает on_lost.")
	TEST_ASSERT_EQUAL(probe.last_lost_body, REF(new_body), "on_lost получает текущее тело.")
	TEST_ASSERT(heretic.research_knowledge(path.knowledge[1], new_body), "Путь выбирается заново.")
	TEST_ASSERT_NULL(heretic.subpath, "После сброса развилка свободна.")

	var/datum/antagonist/heretic/leaving = allocate_deed_heretic(PATH_ASH)
	var/mob/living/carbon/human/leaving_body = leaving.owner.current
	leaving.gain_knowledge(path.subpath_knowledge)
	TEST_ASSERT_NULL(leaving.choose_subpath(leaving_body, probe.id), "Второй еретик выбирает пробу.")
	leaving.owner.remove_antag_datum(/datum/antagonist/heretic)
	TEST_ASSERT_EQUAL(probe.lost_calls, 2, "Потеря роли вызывает on_lost.")
	TEST_ASSERT_NULL(leaving.subpath, "Потеря роли снимает выбор.")

	var/datum/antagonist/heretic/real = allocate_deed_heretic(PATH_ASH)
	real.gain_knowledge(path.subpath_knowledge)
	TEST_ASSERT_NULL(real.choose_subpath(real.owner.current, HERETIC_SUBPATH_ASH_PYRE), "Настоящий вариант выбирается.")
	TEST_ASSERT(real.subpath_is(HERETIC_SUBPATH_ASH_PYRE), "Выбран Пал.")

/datum/unit_test/heretic_subpath_choice/Destroy()
	if(probe)
		GLOB.heretic_subpaths[PATH_ASH] -= probe
		QDEL_NULL(probe)
	return ..()
