/datum/unit_test/world_topic_request_validation/Run()
	for(var/payload in list("null", "1", "\"text\"", "\[\]", "{\"query\":\[\],\"auth\":\"anonymous\",\"source\":\"test\"}", "{\"query\":\"ping\",\"auth\":\[\],\"source\":\"test\"}"))
		var/list/response = json_decode(world.Topic(url_encode(payload), "127.0.0.1"))
		TEST_ASSERT_EQUAL(response["statuscode"], 400, "Неправильный запрос должен отклоняться: [payload]")
	var/list/valid = list("query" = "ping", "auth" = "anonymous", "source" = "security-test")
	var/list/response = json_decode(world.Topic(url_encode(json_encode(valid)), "127.0.0.1"))
	TEST_ASSERT_EQUAL(response["statuscode"], 200, "Анонимный ping доступен без идентификатора запроса")
	valid["source"] = jointext(new /list(TOPIC_PARAM_MAX_LENGTH + 1), "x")
	valid["req_id"] = jointext(new /list(TOPIC_REQUEST_ID_MAX_LENGTH + 1), "i")
	response = json_decode(world.Topic(url_encode(json_encode(valid)), "127.0.0.1"))
	TEST_ASSERT_EQUAL(response["statuscode"], 200, "Точные границы параметра и ID принимаются")
	valid["req_id"] += "i"
	response = json_decode(world.Topic(url_encode(json_encode(valid)), "127.0.0.1"))
	TEST_ASSERT_EQUAL(response["statuscode"], 400, "Превышение длины ID отвергается")
	valid["req_id"] = null
	valid["source"] += "x"
	response = json_decode(world.Topic(url_encode(json_encode(valid)), "127.0.0.1"))
	TEST_ASSERT_EQUAL(response["statuscode"], 400, "Превышение длины параметра отвергается")

/datum/unit_test/tgs_topic_rejects_invalid_objects/Run()
	var/datum/tgs_api/v5/api = new
	allocated += api
	for(var/json in list("null", "1", "text", "\[\]"))
		TEST_ASSERT_EQUAL(json_encode(api.ProcessRawTopic(json, TRUE)), json_encode(api.TopicResponse("Expected a topic parameters object!")), "Non-object TGS data is rejected")
	TEST_ASSERT_EQUAL(json_encode(api.ProcessRawTopic("{", TRUE)), json_encode(api.TopicResponse("Invalid topic parameters JSON!")), "Malformed JSON returns an error without echoing the input")
	var/list/no_identifier = api.ProcessRawTopic("{}", TRUE)
	TEST_ASSERT(findtext(json_encode(no_identifier), "accessIdentifier"), "An unset configured access identifier must not authorize an empty request")

/datum/unit_test/world_topic_replay_cache/Run()
	var/datum/topic_request_cache/cache = allocate(/datum/topic_request_cache)
	TEST_ASSERT_EQUAL(cache.max_entries, TOPIC_CACHE_MAX_ENTRIES, "Лимит кэша соответствует контракту")
	cache.max_entries = 3
	TEST_ASSERT_EQUAL(cache.reserve("local", "one", "id"), TOPIC_REQUEST_RESERVED, "Первый запрос принимается")
	TEST_ASSERT_EQUAL(cache.reserve("local", "one", "id"), TOPIC_REQUEST_DUPLICATE, "Активный запрос не выполняется повторно")
	TEST_ASSERT_EQUAL(cache.reserve("local", "two", "id"), TOPIC_REQUEST_RESERVED, "Токены имеют независимые ID")
	TEST_ASSERT_EQUAL(cache.reserve("other", "one", "id"), TOPIC_REQUEST_RESERVED, "Адреса имеют независимые ID")
	TEST_ASSERT_EQUAL(cache.reserve("local", "one", "new"), TOPIC_REQUEST_CACHE_FULL, "Заполненный активными запросами кэш отказывает без вытеснения")
	cache.finish("local", "two", "id")
	TEST_ASSERT_EQUAL(cache.reserve("local", "one", "new"), TOPIC_REQUEST_RESERVED, "Вытесняется только завершённый запрос")
	TEST_ASSERT_EQUAL(cache.reserve("local", "one", "id"), TOPIC_REQUEST_DUPLICATE, "Новые запросы не вытеснили активный бан")
	TEST_ASSERT_EQUAL(length(cache.requests) + length(cache.pending), cache.max_entries, "Оба состояния делят один предел памяти")
	cache.finish("local", "one", "new", retry_safe = TRUE)
	TEST_ASSERT_EQUAL(cache.reserve("local", "one", "new"), TOPIC_REQUEST_RESERVED, "Ошибка проверки параметров разрешает повтор")
	cache.finish("local", "one", "new", retry_safe = TRUE)
	cache.lifetime = -1
	TEST_ASSERT_EQUAL(cache.reserve("local", "one", "id"), TOPIC_REQUEST_DUPLICATE, "Активный запрос не истекает по TTL")
	cache.finish("local", "one", "id")
	TEST_ASSERT_EQUAL(cache.reserve("local", "one", "id"), TOPIC_REQUEST_RESERVED, "TTL завершённого запроса считается после finish")
	cache.finish("local", "one", "id", retry_safe = TRUE)
	cache.lifetime = TOPIC_CACHE_LIFETIME
	var/datum/world_topic/command = allocate(/datum/world_topic)
	command.statuscode = 500
	command.retry_safe = TRUE
	cache.reserve("local", "one", "retry")
	cache.finish_command("local", "one", "retry", command)
	TEST_ASSERT_EQUAL(cache.reserve("local", "one", "retry"), TOPIC_REQUEST_RESERVED, "Ошибка до записи разрешает повтор")
	command.retry_safe = FALSE
	cache.finish_command("local", "one", "retry", command)
	TEST_ASSERT_EQUAL(cache.reserve("local", "one", "retry"), TOPIC_REQUEST_DUPLICATE, "Ошибка после возможной записи не разрешает повтор")
	cache.reserve("local", "one", "success")
	command.retry_safe = TRUE
	command.statuscode = 200
	cache.finish_command("local", "one", "success", command)
	TEST_ASSERT_EQUAL(cache.reserve("local", "one", "success"), TOPIC_REQUEST_DUPLICATE, "Успешная команда не выполняется повторно")

/datum/unit_test/world_topic_endpoint_validation/Run()
	var/datum/world_topic/certify/certify = allocate(/datum/world_topic/certify)
	TEST_ASSERT(!certify.CheckParams(list("identifier" = "test-token", "discord_id" = "123456789012345678")), "Discord snowflake принимается как точная десятичная строка")
	TEST_ASSERT(topic_valid_discord_id(TOPIC_DISCORD_ID_MAX_VALUE), "Максимальный BIGINT текущей SQL-схемы не теряет точность")
	for(var/value in list(123, list("123"), "123\n", "-1", "1e18", "", "0", "0123", "9223372036854775808", "18446744073709551615", "99999999999999999999", "123456789012345678901"))
		TEST_ASSERT(certify.CheckParams(list("identifier" = "test-token", "discord_id" = value)), "Неоднозначный Discord ID отвергается")
	TEST_ASSERT(certify.CheckParams(list("identifier" = list("bad"), "discord_id" = "123")), "Списки не доходят до параметров SQL")
	var/datum/world_topic/send_info/send = allocate(/datum/world_topic/send_info)
	var/list/message = list("author" = "<img src=x onerror=alert(1)>", "message" = "<script>alert(2)</script>")
	TEST_ASSERT(!send.CheckParams(list("data" = list("ooc" = list(message)))), "Корректная структура сообщения принимается")
	for(var/admin in list(FALSE, TRUE))
		var/line = topic_bot_chat_line(message, admin)
		TEST_ASSERT(!findtext(line, "<img") && !findtext(line, "<script"), "Ник и сообщение не внедряют HTML в чат")
		TEST_ASSERT(findtext(line, "&lt;img"), "Имя автора экранировано")
	TEST_ASSERT(send.CheckParams(list("data" = list("ooc" = "not-a-list"))), "Канал-скаляр отвергается")
	TEST_ASSERT(send.CheckParams(list("data" = list("ooc" = list("not-an-object")))), "Сообщение-скаляр отвергается")
	TEST_ASSERT(send.CheckParams(list("data" = list("admin" = list(list("author" = list("bad"), "message" = "text"))))), "Автор-список отвергается")
	var/list/messages = list()
	for(var/i in 1 to TOPIC_MESSAGES_MAX_COUNT)
		messages += list(message.Copy())
	TEST_ASSERT(!send.CheckParams(list("data" = list("ooc" = messages))), "Лимит корректных сообщений принимается")
	messages += list(message.Copy())
	TEST_ASSERT(send.CheckParams(list("data" = list("ooc" = messages))), "Лимит плюс одно корректное сообщение отвергается")
	message["author"] = jointext(new /list(TOPIC_AUTHOR_MAX_LENGTH + 1), "a")
	message["message"] = jointext(new /list(TOPIC_MESSAGE_MAX_LENGTH + 1), "m")
	TEST_ASSERT(!send.CheckParams(list("data" = list("ooc" = list(message)))), "Границы длины автора и сообщения принимаются")
	message["author"] += "a"
	TEST_ASSERT(send.CheckParams(list("data" = list("ooc" = list(message)))), "Превышение длины автора отвергается")
	message["author"] = "author"
	message["message"] += "m"
	TEST_ASSERT(send.CheckParams(list("data" = list("ooc" = list(message)))), "Превышение длины сообщения отвергается")

/datum/unit_test/world_topic_ban_validation/Run()
	var/datum/world_topic/ban/ban = allocate(/datum/world_topic/ban)
	var/list/ban_data = list("ckey" = "test", "admin_id" = "123456789012345678", "reason" = "test reason", "bantype" = "1", "duration" = "60")
	TEST_ASSERT(!ban.CheckParams(list("ckey" = "test", "ban_data" = ban_data)), "Текстовые числовые параметры старого бота поддерживаются")
	TEST_ASSERT(ban.CheckParams(list("ckey" = "other", "ban_data" = ban_data)), "Разные цели запроса и тела бана отвергаются")
	for(var/field in list("ckey", "admin_id", "reason", "bantype", "duration", "severity"))
		var/list/bad = ban_data.Copy()
		bad[field] = list("bad")
		TEST_ASSERT(ban.CheckParams(list("ckey" = "test", "ban_data" = bad)), "Вложенный список вместо [field] отвергается до SQL и HTML")
	for(var/jobs in list("Captain", list(list("Captain"))))
		var/list/bad = ban_data.Copy()
		bad["job"] = jobs
		TEST_ASSERT(ban.CheckParams(list("ckey" = "test", "ban_data" = bad)), "Некорректный или чрезмерный список ролей отвергается")
	ban_data["bantype"] = 1
	ban_data["duration"] = 60
	ban_data["job"] = list("Captain")
	TEST_ASSERT(!ban.CheckParams(list("ckey" = "test", "ban_data" = ban_data)), "Числовые параметры и обычный список ролей поддерживаются")
	var/list/jobs = list()
	for(var/i in 1 to TOPIC_JOBS_MAX_COUNT)
		jobs += "valid-role-[i]"
	ban_data["job"] = jobs
	TEST_ASSERT(!ban.CheckParams(list("ckey" = "test", "ban_data" = ban_data)), "Лимит корректных ролей принимается")
	jobs += "another-valid-role"
	TEST_ASSERT(ban.CheckParams(list("ckey" = "test", "ban_data" = ban_data)), "Лимит плюс одна корректная роль отвергается")
	ban_data["job"] = null
	ban_data["admin_id"] = 123456
	TEST_ASSERT(ban.CheckParams(list("ckey" = "test", "ban_data" = ban_data)), "Числовой admin_id явно запрещён контрактом")
	ban_data["admin_id"] = "123456"
	ban_data["reason"] = jointext(new /list(TOPIC_REASON_MAX_LENGTH + 1), "r")
	TEST_ASSERT(!ban.CheckParams(list("ckey" = "test", "ban_data" = ban_data)), "Точная граница причины принимается")
	ban_data["reason"] += "r"
	TEST_ASSERT(ban.CheckParams(list("ckey" = "test", "ban_data" = ban_data)), "Превышение длины причины отвергается")

/datum/world_topic/unit_test_link_mutation
	var/datum/world_topic/unit_test_link_mutation/competing
	var/runs = 0
	var/fail = FALSE

/datum/world_topic/unit_test_link_mutation/Run(list/input)
	runs++
	if(competing)
		competing.Execute(input)
	if(fail)
		throw EXCEPTION("unit-test Discord mutation failure")
	statuscode = 200

/datum/unit_test/world_topic_link_mutations_are_serialized/Run()
	var/datum/world_topic/unit_test_link_mutation/first = allocate(/datum/world_topic/unit_test_link_mutation)
	var/datum/world_topic/unit_test_link_mutation/second = allocate(/datum/world_topic/unit_test_link_mutation)
	first.key = "decertify_ckey"
	second.key = "certify"
	first.competing = second
	first.Execute(list())
	TEST_ASSERT_EQUAL(second.statuscode, 503, "Подтверждение не должно пересекаться с чтением и удалением привязок")
	TEST_ASSERT_EQUAL(second.runs, 0, "Конкурентная команда не должна начинать запись")
	TEST_ASSERT(second.retry_safe, "Команду, не начавшую запись, можно повторить")
	second.Execute(list())
	TEST_ASSERT_EQUAL(second.runs, 1, "После завершения блокировка освобождена")
	first.competing = null
	first.fail = TRUE
	var/caught = FALSE
	try
		first.Execute(list())
	catch
		caught = TRUE
	TEST_ASSERT(caught, "Ошибка команды должна передаваться вызывающему")
	second.Execute(list())
	TEST_ASSERT_EQUAL(second.runs, 2, "Ошибка не должна оставлять блокировку привязок занятой")
	var/source = read_source_file("modular_bluemoon/code/datums/world_topic.dm")
	var/body = _extract_proc_body(source, "/datum/world_topic/decertify_by_ckey/Run(", "\n/datum/")
	var/delete_query = "\"DELETE FROM \[format_table_name(\"discord_links\")\] WHERE ckey = :ckey AND discord_id IS NOT NULL\""
	TEST_ASSERT(findtext(body, delete_query), "Снятие привязки по ckey удаляет все подтверждённые записи и сохраняет новые неподтверждённые токены")
	var/world_source = read_source_file("code/game/world.dm")
	TEST_ASSERT(findtext(world_source, "command.Execute(params)") && !findtext(world_source, "command.Run(params)"), "Внешний API обязан использовать блокировку для всех изменений привязок")
