// Тестовый файл подключается до модуля democracy, поэтому строки здесь буквальные.
#define DEMOCRACY_TEST_FILE "data/democracy_polls.json"

/datum/unit_test/democracy_persistence
	var/list/saved_polls
	var/saved_next_id
	var/had_file

/datum/unit_test/democracy_persistence/New()
	. = ..()
	saved_polls = SSdemocracy.polls.Copy()
	saved_next_id = SSdemocracy.next_poll_id
	had_file = fexists(DEMOCRACY_TEST_FILE)

/datum/unit_test/democracy_persistence/Destroy()
	SSdemocracy.polls = saved_polls
	SSdemocracy.next_poll_id = saved_next_id
	if(!had_file)
		fdel(DEMOCRACY_TEST_FILE)
	return ..()

/// Голосование, голоса и длительность переживают запись/чтение файла.
/datum/unit_test/democracy_persistence/Run()
	var/datum/controller/subsystem/democracy/democracy = SSdemocracy
	fdel(DEMOCRACY_TEST_FILE)
	democracy.polls = list()
	democracy.next_poll_id = 1

	var/datum/democracy_poll/poll = new
	poll.id = 1
	poll.question = "Тест опроса"
	poll.options = list("Да", "Нет")
	poll.votes["tester"] = 2
	poll.creator_ckey = "tester"
	poll.creator_name = "Tester"
	poll.created_realtime = world.realtime
	poll.status = "active"
	poll.duration_type = "realtime"
	poll.duration_ds = 36000
	poll.end_realtime = world.realtime + 36000
	democracy.polls += poll
	democracy.next_poll_id = 2

	democracy.save_polls()
	TEST_ASSERT(fexists(DEMOCRACY_TEST_FILE), "Файл голосований не создан")

	// Повторная запись не должна дописывать второй JSON в конец файла.
	democracy.save_polls()
	var/raw = file2text(DEMOCRACY_TEST_FILE)
	TEST_ASSERT_EQUAL(length(splittext(raw, "{\"next_id\"")), 2, "В файле должен быть ровно один снимок")

	democracy.polls = list()
	democracy.next_poll_id = 1
	democracy.load_polls()
	TEST_ASSERT_EQUAL(length(democracy.polls), 1, "Голосование не восстановлено из файла")

	var/datum/democracy_poll/loaded = democracy.polls[1]
	TEST_ASSERT_EQUAL(loaded.question, "Тест опроса", "Вопрос потерян")
	TEST_ASSERT_EQUAL(loaded.votes["tester"], 2, "Голос потерян")
	TEST_ASSERT_EQUAL(loaded.duration_ds, 36000, "Длительность в децисекундах потеряна")
	TEST_ASSERT(loaded.is_active(), "Активное голосование помечено завершённым")

/datum/unit_test/democracy_live_results/Run()
	var/datum/democracy_poll/poll = allocate(/datum/democracy_poll)
	poll.options = list(sanitize("За & вместе"), "Против", "Воздержаться")
	TEST_ASSERT(poll.register_vote("first", 1), "Первый голос не принят")
	TEST_ASSERT(poll.register_vote("second", 2), "Второй голос не принят")
	TEST_ASSERT(!poll.register_vote("first", 1.5), "Принят нецелый номер варианта")
	TEST_ASSERT(!poll.register_vote("second", 4), "Принят номер несуществующего варианта")
	var/list/admin_data = poll.poll_ui_data(null, TRUE)
	TEST_ASSERT_EQUAL(admin_data["winner"], "ничья: За & вместе, Против", "При равных голосах должна отображаться ничья")

	TEST_ASSERT(poll.register_vote("second", 1), "Не удалось изменить голос")
	admin_data = poll.poll_ui_data(null, TRUE)
	var/list/options = admin_data["options"]
	var/list/leader = options[1]
	var/list/no_votes = options[2]
	TEST_ASSERT_EQUAL(admin_data["voter_count"], 2, "Изменение выбора не должно добавлять голосовавших")
	TEST_ASSERT_EQUAL(admin_data["total_votes"], 2, "Сумма голосов не совпадает с числом голосовавших")
	TEST_ASSERT_EQUAL(admin_data["winner"], "За & вместе", "Лидер не соответствует новому результату")
	TEST_ASSERT_EQUAL(leader["votes"], 2, "Голоса за лидера отображаются неверно")
	TEST_ASSERT_EQUAL(leader["percent"], 100, "Доля голосов за лидера отображается неверно")
	TEST_ASSERT_EQUAL(no_votes["votes"], 0, "Предыдущий вариант сохранил изменённый голос")

	var/list/player_data = poll.poll_ui_data("second")
	var/list/player_options = player_data["options"]
	var/list/selected = player_options[1]
	TEST_ASSERT(selected["selected"], "Игрок не видит свой изменённый голос")
	TEST_ASSERT(!("votes" in selected), "Игроку отправлен счёт активного голосования")

/datum/unit_test/democracy_duplicate_poll/Run()
	var/datum/controller/subsystem/democracy/democracy = allocate(/datum/controller/subsystem/democracy)
	var/datum/democracy_poll/poll = allocate(/datum/democracy_poll)
	poll.question = "Перенести мероприятие?"
	poll.options = list("Да", "Нет")
	democracy.polls += poll

	var/list/option_keys = list("нет" = TRUE, "да" = TRUE)
	TEST_ASSERT_EQUAL(democracy.find_active_duplicate("перенести мероприятие?", option_keys), poll, "Дубликат отличается только регистром и порядком вариантов")
	TEST_ASSERT_NULL(democracy.find_active_duplicate("Перенести мероприятие?", list("нет" = TRUE, "может быть" = TRUE)), "Набор ответов отличается, это не дубликат")
	poll.status = "closed"
	TEST_ASSERT_NULL(democracy.find_active_duplicate(poll.question, option_keys), "Закрытый опрос не мешает опубликовать такой же опрос заново")
