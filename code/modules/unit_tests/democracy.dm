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
