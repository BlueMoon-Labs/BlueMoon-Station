/datum/unit_test/tgui_security/Run()
	TEST_ASSERT(islist(tgui_decode_payload("{\"amount\":1}")), "Объект действия разбирается")
	for(var/raw in list("null", "1", "\"text\"", "\[\]", "{broken"))
		TEST_ASSERT_NULL(tgui_decode_payload(raw), "Некорректная структура не доходит до обработчика: [raw]")
	var/large_text = jointext(new /list(TGUI_MESSAGE_MAX_BYTES + 2), "x")
	TEST_ASSERT_NULL(tgui_decode_payload("{\"text\":\"[large_text]\"}"), "Обычный Topic не обходит лимит размера через JSON")
	var/list/message = list("tgui" = "1", "type" = "act/test", "payload" = "{}", "window_id" = "tgui-window-1")
	TEST_ASSERT(tgui_message_valid(message), "Обычное сообщение принимается")
	message["payload"] = list()
	TEST_ASSERT(!tgui_message_valid(message), "Списки в полях href отвергаются до маршрутизации")
	message["payload"] = "{}"
	message["panel_state"] = large_text
	TEST_ASSERT(!tgui_message_valid(message), "Лимит учитывает поля вне payload")
	message = list("type" = jointext(new /list(TGUI_MESSAGE_TYPE_MAX_LENGTH + 1), "t"))
	TEST_ASSERT(tgui_message_valid(message), "Точная граница длины типа принимается")
	message["type"] += "t"
	TEST_ASSERT(!tgui_message_valid(message), "Превышение длины типа отвергается")
	message = list("type" = "act/test")
	var/long_key = jointext(new /list(TGUI_MESSAGE_KEY_MAX_LENGTH + 1), "k")
	message[long_key] = "value"
	TEST_ASSERT(tgui_message_valid(message), "Точная граница длины ключа принимается")
	message["[long_key]k"] = "value"
	TEST_ASSERT(!tgui_message_valid(message), "Превышение длины ключа отвергается")
	message = list("type" = "act/test")
	for(var/i in 1 to TGUI_MESSAGE_MAX_FIELDS - 1)
		message["field[i]"] = "0"
	TEST_ASSERT(tgui_message_valid(message), "Точное число полей принимается")
	message["overflow"] = "0"
	TEST_ASSERT(!tgui_message_valid(message), "Лишнее поле отвергается")

/datum/unit_test/tgui_message_flood_limit/Run()
	var/datum/tgui_message_limiter/limiter = allocate(/datum/tgui_message_limiter)
	for(var/i in 1 to TGUI_ACTION_CAPACITY)
		TEST_ASSERT(limiter.allow("act/test"), "Начальный запас действий не теряется")
	TEST_ASSERT(!limiter.allow("act/other"), "Все действия одного клиента делят лимит")
	TEST_ASSERT(limiter.allow("ready"), "Флуд действий не блокирует загрузку окна")
	TEST_ASSERT(limiter.allow("ping"), "Флуд действий не блокирует heartbeat")
	TEST_ASSERT(limiter.allow("payloadChunk"), "Передача частей имеет собственный запас")
	for(var/i in 1 to TGUI_LOG_CAPACITY)
		TEST_ASSERT(limiter.allow("log"), "Начальный запас сообщений диагностики принимается")
	TEST_ASSERT(!limiter.allow("log"), "Диагностический лог ограничен отдельно")
	limiter.updated["action"] = world.time - 1 SECONDS
	TEST_ASSERT(limiter.allow("act/test"), "Бюджет восстанавливается со временем")
	for(var/i in 1 to 100)
		limiter.allow("unknown-[i]")
	TEST_ASSERT_EQUAL(length(limiter.budgets), 4, "Неизвестные типы не создают неограниченный словарь лимитов")

/datum/unit_test/tgui_shared_state_limits/Run()
	var/datum/host = allocate(/datum)
	TEST_ASSERT(host.tgui_set_shared_state("tab", "1"), "Обычное состояние сохраняется")
	TEST_ASSERT(!host.tgui_set_shared_state("tab", "{broken"), "Повреждённый JSON не ломает интерфейсы остальных зрителей")
	TEST_ASSERT_EQUAL(host.tgui_shared_states["tab"], "1", "Отклонённая запись не меняет состояние")
	for(var/key in list("__proto__", "constructor", "prototype"))
		TEST_ASSERT(!host.tgui_set_shared_state(key, "{}"), "Ключ прототипа запрещён: [key]")
	TEST_ASSERT(host.tgui_set_shared_state("tab", ""), "Пустое значение сохраняет протокол сброса в undefined")
	host.tgui_shared_states.Cut()
	for(var/i in 1 to TGUI_SHARED_STATE_MAX_KEYS)
		TEST_ASSERT(host.tgui_set_shared_state("key[i]", "0"), "Ключ в пределах лимита сохраняется")
	TEST_ASSERT(host.tgui_set_shared_state("category", "0"), "Рабочий ключ категории восстанавливается после заполнения")
	TEST_ASSERT_EQUAL(length(host.tgui_shared_states), TGUI_SHARED_STATE_MAX_KEYS, "Вытеснение сохраняет предел числа ключей")
	TEST_ASSERT(!("key1" in host.tgui_shared_states), "Самая старая запись вытеснена")
	TEST_ASSERT(host.tgui_set_shared_state("key2", "1"), "Существующий ключ можно менять при полном словаре")
	host.tgui_shared_states.Cut()
	var/full_value = json_encode(jointext(new /list(TGUI_SHARED_STATE_MAX_VALUE_BYTES - 1), "x"))
	TEST_ASSERT_EQUAL(length(full_value), TGUI_SHARED_STATE_MAX_VALUE_BYTES, "Проверяется точная граница размера значения")
	var/full_entries = TGUI_SHARED_STATE_MAX_BYTES / TGUI_SHARED_STATE_MAX_VALUE_BYTES
	for(var/i in 1 to full_entries)
		TEST_ASSERT(host.tgui_set_shared_state("key[i]", full_value), "Состояние в пределах общего объёма принимается")
	TEST_ASSERT(!host.tgui_set_shared_state("oversized", "[full_value] "), "Превышение размера одного значения отвергается до вытеснения")
	TEST_ASSERT_EQUAL(length(host.tgui_shared_states), full_entries, "Неверная запись не вытесняет значения")
	TEST_ASSERT(host.tgui_set_shared_state("category", "0"), "Предел общего объёма также допускает восстановление")
	TEST_ASSERT(!("key1" in host.tgui_shared_states), "Вытеснена старая запись для освобождения байтов")
	var/total_bytes = 0
	for(var/key in host.tgui_shared_states)
		total_bytes += length(host.tgui_shared_states[key])
	TEST_ASSERT(total_bytes <= TGUI_SHARED_STATE_MAX_BYTES, "Общий объём остаётся ограниченным")

/datum/unit_test/tgui_action_owner/Run()
	var/mob/living/carbon/human/owner = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	var/datum/tgui_security_test_host/host = allocate(/datum/tgui_security_test_host)
	var/datum/tgui/ui = new(owner, host, "SecurityTest")
	host.send_as(other, ui, "act/test", list())
	TEST_ASSERT_EQUAL(host.actions, 0, "Чужой mob не выполняет действие от имени владельца UI")
	host.send_as(owner, ui, "act/test", "scalar")
	TEST_ASSERT_EQUAL(host.actions, 0, "Скаляр не передаётся в ui_act")
	host.send_as(owner, ui, "act/test", list())
	TEST_ASSERT_EQUAL(host.actions, 1, "Действие владельца выполняется")
	host.access_status = UI_UPDATE
	ui.status = UI_INTERACTIVE
	host.send_as(owner, ui, "act/test", list())
	TEST_ASSERT_EQUAL(host.actions, 1, "Потеря доступа перепроверяется перед действием")
	host.send_as(owner, ui, "setSharedState", null, list("key" = "tab", "value" = "1"))
	TEST_ASSERT_NULL(host.tgui_shared_states, "Состояние не меняется после потери доступа")
	host.access_status = UI_INTERACTIVE
	host.send_as(other, ui, "setSharedState", null, list("key" = "tab", "value" = "1"))
	TEST_ASSERT_NULL(host.tgui_shared_states, "Чужой mob не меняет общее состояние")
	host.send_as(owner, ui, "setSharedState", null, list("key" = "tab", "value" = "1"))
	TEST_ASSERT_EQUAL(host.tgui_shared_states["tab"], "1", "Владелец с доступом меняет состояние")
	qdel(ui)

/datum/tgui_security_test_host
	var/actions = 0
	var/access_status = UI_INTERACTIVE

/datum/tgui_security_test_host/ui_status(mob/user, datum/ui_state/state)
	return access_status

/datum/tgui_security_test_host/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	actions++
	return TRUE

/datum/tgui_security_test_host/proc/send_as(mob/actor, datum/tgui/ui, type, payload, list/href_list = list())
	usr = actor
	ui.on_message(type, payload, href_list)
	usr = null

/datum/unit_test/tgui_telemetry_validation/Run()
	var/list/valid = list("ckey" = "test", "address" = "127.0.0.1", "computer_id" = "123")
	TEST_ASSERT(islist(tgui_telemetry_connections(list("connections" = list(valid)))), "Корректная история принимается")
	TEST_ASSERT_NULL(tgui_telemetry_connections("scalar"), "Скаляр вместо объекта отвергается")
	TEST_ASSERT_NULL(tgui_telemetry_connections(list("connections" = "scalar")), "Скаляр вместо истории отвергается")
	TEST_ASSERT_NULL(tgui_telemetry_connections(list("connections" = list("scalar"))), "Скаляр вместо строки истории отвергается")
	var/list/bad = valid.Copy()
	bad["ckey"] = list("bad")
	TEST_ASSERT_NULL(tgui_telemetry_connections(list("connections" = list(bad))), "Списки не доходят до world.IsBanned")
	TEST_ASSERT_NULL(tgui_telemetry_connections(list("connections" = new /list(6))), "Лимит числа записей проверяется до обхода")
	var/datum/tgui_panel/panel = allocate(/datum/tgui_panel/telemetry_security_test)
	panel.analyze_telemetry(null)
	TEST_ASSERT_NULL(panel.telemetry_analyzed_at, "Незапрошенная телеметрия игнорируется")
	panel.telemetry_requested_at = world.time
	panel.analyze_telemetry(null)
	TEST_ASSERT(!isnull(panel.telemetry_analyzed_at), "Даже некорректный ответ расходует единственное окно анализа")

/datum/tgui_panel/telemetry_security_test/New()
	window = new /datum/tgui_window/telemetry_security_test
	window.subscribe(src, PROC_REF(on_message))

/datum/tgui_window/telemetry_security_test/New()
	id = "telemetry-security-test"

/datum/unit_test/tgui_chunk_dispatch/Run()
	var/datum/tgui_window/window = allocate(/datum/tgui_window/telemetry_security_test)
	TEST_ASSERT(!window.create_oversized_payload("control", "cacheReloaded", 1), "Transport controls cannot be forwarded through a chunk payload")
	TEST_ASSERT(window.create_oversized_payload("panel", "panel/state_set", 1), "Panel settings still support chunking")
	TEST_ASSERT(window.create_oversized_payload("action", "act/test", 1), "UI actions still support chunking")
	window.release_lock()
	TEST_ASSERT_EQUAL(length(window.oversized_payloads), 0, "Releasing a UI must discard its unfinished transfers")
	TEST_ASSERT(window.create_oversized_payload("old", "act/test", 1), "A window may accept a transfer before a new UI takes its lock")
	window.acquire_lock(null)
	TEST_ASSERT_EQUAL(length(window.oversized_payloads), 0, "An attached UI must not inherit previous transfers")

/datum/unit_test/browser_link_scheme/Run()
	TEST_ASSERT(is_browser_web_link("https://example.invalid/records?q=1"), "HTTPS links with a query can open in a browser")
	TEST_ASSERT(is_browser_web_link("HTTP://example.invalid:8080/"), "HTTP links and ports remain supported")
	for(var/non_web in list(null, "", "example.invalid", "ftp://example.invalid", "https:///report", "https://example.invalid/with spaces", "https://example.invalid/\n", "https://example.invalid/[ascii2text(13)]", "https://example.invalid/\t"))
		TEST_ASSERT(!is_browser_web_link(non_web), "Браузер принял некорректную ссылку: [json_encode(non_web)]")

/datum/unit_test/legacy_zoom_uses_topic_rate_limits/Run()
	var/source = read_source_file("code/modules/client/client_procs.dm")
	var/body = _extract_proc_body(source, "/client/Topic(href, href_list, hsrc)", "\n/client/")
	TEST_ASSERT_NOTNULL(body, "The legacy Topic handler must be readable")
	var/minute_limit = findtext(body, "topiclimiter\[MINUTE_COUNT\] > mtl")
	var/second_limit = findtext(body, "topiclimiter\[SECOND_COUNT\] > stl")
	var/legacy_zoom = findtext(body, {"href_list\["legacy_zoom_set"\]"})
	var/statbrowser_zoom = findtext(body, {"href_list\["statbrowser_zoom_save"\]"})
	TEST_ASSERT(minute_limit && second_limit && min(legacy_zoom, statbrowser_zoom) > max(minute_limit, second_limit), "Both zoom settings must be behind the configured legacy Topic limits")

/datum/unit_test/asset_preload_requires_filename_hash_map/Run()
	TEST_ASSERT_NULL(asset_cache_parse_preload("{"), "Reject an unreadable asset inventory")
	TEST_ASSERT_NULL(asset_cache_parse_preload("\[\]"), "The inventory must be an associative object")
	var/hash = md5("asset fixture")
	var/list/received = asset_cache_parse_preload(json_encode(list(
		"preview.png" = hash,
		"entry.JS" = hash,
		"page.html" = hash,
		"nested.png" = list(hash),
		"invalid.png" = "unknown",
	)))
	TEST_ASSERT_EQUAL(length(received), 1, "Only the data asset with a valid MD5 can seed the cache")
	TEST_ASSERT_EQUAL(received["preview.png"], hash, "The saved MD5 still enables deduplication of data assets")

/datum/unit_test/asset_inventory_roundtrips_within_budget/Run()
	var/list/assets = list()
	var/hash = md5("asset fixture")
	for(var/i in 1 to 2000)
		assets["preview-[i].png"] = hash
	TEST_ASSERT(length(json_encode(assets)) > ASSET_CACHE_PRELOAD_MAX_LENGTH, "The fixture must exceed the old saved-inventory limit")
	var/saved = asset_cache_inventory_json(assets)
	TEST_ASSERT(length(saved) <= ASSET_CACHE_PRELOAD_MAX_LENGTH, "The writer must obey the reader's byte budget")
	var/list/received = asset_cache_parse_preload(saved)
	TEST_ASSERT(length(received) && length(received) < length(assets), "A large inventory must preserve a readable subset instead of being discarded in full")
	TEST_ASSERT_EQUAL(received["preview-1.png"], hash, "Cached assets in the saved subset still avoid retransmission")
	TEST_ASSERT_EQUAL(asset_cache_inventory_json(received), saved, "The saved subset must survive repeated logins without losing more entries")

/datum/unit_test/tgui_prompt_untrusted_answers/Run()
	var/mob/user = allocate(/mob)
	var/datum/tgui_input_text/text_input = allocate(/datum/tgui_input_text, user, "Текст", "Заголовок", "", 10, FALSE, FALSE, 0)
	var/datum/tgui/text_ui = new(user, text_input, "TextInputModal")
	allocated += text_ui
	text_ui.status = UI_INTERACTIVE
	for(var/invalid_text in list(null, 123, list("текст")))
		text_input.ui_act("submit", list("entry" = invalid_text), text_ui)
		TEST_ASSERT_NULL(text_input.entry, "Ответ другого типа не должен попадать в текстовый диалог")
		TEST_ASSERT(!text_input.closed, "Некорректный ответ не должен закрывать диалог")
	text_input.ui_act("submit", list("entry" = "  Текст  "), text_ui)
	TEST_ASSERT_EQUAL(text_input.entry, "Текст", "Корректный текст проходит штатную санитизацию")
	text_ui.status = UI_INTERACTIVE
	text_input.ui_act("submit", list("entry" = "Подмена"), text_ui)
	TEST_ASSERT_EQUAL(text_input.entry, "Текст", "Повторная отправка не изменяет закрытый диалог")

	var/datum/tgui_input_number/number_input = allocate(/datum/tgui_input_number, user, "Число", "Заголовок", 1, 10, 0, 0, TRUE)
	var/datum/tgui/number_ui = new(user, number_input, "NumberInputModal")
	allocated += number_ui
	number_ui.status = UI_INTERACTIVE
	for(var/invalid_number in list(null, "1", list(1), -1, 11, INFINITY, -INFINITY))
		number_input.ui_act("submit", list("entry" = invalid_number), number_ui)
		TEST_ASSERT_NULL(number_input.entry, "Некорректное число не принимается и не вызывает runtime")
		TEST_ASSERT(!number_input.closed, "Некорректное число не закрывает диалог")
	number_input.ui_act("submit", list("entry" = 3.75), number_ui)
	TEST_ASSERT_EQUAL(number_input.entry, 3, "Клиент не может обойти серверное округление")

	var/datum/tgui_list_input/list_input = allocate(/datum/tgui_list_input, user, "Выбор", "Заголовок", list("первый", "второй"), null, 0)
	var/datum/tgui/list_ui = new(user, list_input, "ListInputModal")
	allocated += list_ui
	list_ui.status = UI_INTERACTIVE
	for(var/invalid_entry in list(null, 1, list("первый"), "чужой вариант"))
		list_input.ui_act("submit", list("entry" = invalid_entry), list_ui)
		TEST_ASSERT_NULL(list_input.choice, "Список отвергает неверный тип и неизвестный пункт")
	list_input.ui_act("submit", list("entry" = "первый"), list_ui)
	TEST_ASSERT_EQUAL(list_input.choice, "первый", "Известный пункт списка принимается")
	list_input.ui_act("submit", list("entry" = "второй"), list_ui)
	TEST_ASSERT_EQUAL(list_input.choice, "первый", "Закрытый список не принимает повторный выбор")

	var/datum/tgui_alert/alert_input = allocate(/datum/tgui_alert, user, "Текст", "Заголовок", list("Yes", "No"), 0, TRUE)
	var/datum/tgui/alert_ui = new(user, alert_input, "AlertModal")
	allocated += alert_ui
	alert_ui.status = UI_INTERACTIVE
	for(var/invalid_button in list(null, 1, list("Да"), "Yes", "чужая кнопка"))
		alert_input.ui_act("choose", list("choice" = invalid_button), alert_ui)
		TEST_ASSERT_NULL(alert_input.choice, "Подтверждение принимает только показанные подписи кнопок")
	alert_input.ui_act("choose", list("choice" = "Да"), alert_ui)
	TEST_ASSERT_EQUAL(alert_input.choice, "Yes", "Русская кнопка возвращает исходное значение")
	alert_input.ui_act("choose", list("choice" = "Нет"), alert_ui)
	TEST_ASSERT_EQUAL(alert_input.choice, "Yes", "Повторный ответ не меняет подтверждение")

	var/datum/tgui_checkbox_input/checkbox_input = allocate(/datum/tgui_checkbox_input, user, "Выбор", "Заголовок", list("а", "б"), 1, 2, 0)
	var/datum/tgui/checkbox_ui = new(user, checkbox_input, "CheckboxInput")
	allocated += checkbox_ui
	checkbox_ui.status = UI_INTERACTIVE
	for(var/invalid_selection in list("а", list("чужой вариант"), list("а", "а")))
		checkbox_input.ui_act("submit", list("entry" = invalid_selection), checkbox_ui)
		TEST_ASSERT_NULL(checkbox_input.choices, "Выбор ограничен уникальными пунктами исходного списка")
		TEST_ASSERT(!checkbox_input.closed, "Поддельный выбор не закрывает диалог")
	checkbox_input.ui_act("submit", list("entry" = list("а" = "поддельное значение")), checkbox_ui)
	TEST_ASSERT_EQUAL(length(checkbox_input.choices), 1, "Корректный пункт принимается")
	TEST_ASSERT_NULL(checkbox_input.choices["а"], "Значения ассоциативного списка клиента не передаются вызывающему")

/datum/unit_test/tgui_prompt_localized_values/Run()
	var/datum/tgui_list_input/localized = allocate(/datum/tgui_list_input, null, "Выбор", "Заголовок", list("High", "None"), "High", 0, TRUE)
	TEST_ASSERT_EQUAL(localized.default, "Высокая", "Начальный выбор переводится вместе с подписью")
	TEST_ASSERT_EQUAL(localized.items_map["Высокая"], "High", "Перевод не меняет значение для базы данных")
	var/datum/tgui_list_input/names = allocate(/datum/tgui_list_input, null, "Выбор", "Заголовок", list("High", "None"), "High", 0)
	TEST_ASSERT_EQUAL(names.items[1], "High", "Имена и названия без явного перевода сохраняются")
	var/datum/tgui_list_input/mixed = allocate(/datum/tgui_list_input, null, "Выбор", "Заголовок", list("none", "High"), "none", 0, list("none"))
	TEST_ASSERT_EQUAL(mixed.items[1], "нет", "Служебный пункт смешанного списка переводится")
	TEST_ASSERT_EQUAL(mixed.items[2], "High", "Имя игрока в смешанном списке не переводится")
	var/datum/tgui_list_input/collisions = allocate(/datum/tgui_list_input, null, "Выбор", "Заголовок", list("Yes", "Да", "Да (2)"), "Yes", 0, TRUE)
	TEST_ASSERT_EQUAL(length(collisions.items), 3, "Совпавшие подписи не теряют варианты")
	TEST_ASSERT_NOTEQUAL(collisions.items[1], collisions.items[2], "Совпавшие подписи получают разные ключи")
	TEST_ASSERT_EQUAL(collisions.items_map[collisions.items[1]], "Yes", "Первый исходный ответ сохранён")
	TEST_ASSERT_EQUAL(collisions.items_map[collisions.items[2]], "Да", "Второй исходный ответ сохранён")
	TEST_ASSERT_NOTEQUAL(collisions.items[2], collisions.items[3], "Готовый суффикс дубликата не перезаписывает предыдущий ответ")
	TEST_ASSERT_EQUAL(collisions.items_map[collisions.items[3]], "Да (2)", "Ответ с готовым суффиксом сохранён")
	var/datum/tgui_alert/alert = allocate(/datum/tgui_alert, null, "Текст", "Заголовок", list("Yes", "Cancel"), 0, TRUE)
	TEST_ASSERT_EQUAL(alert.buttons[1], "Да", "Кнопка подтверждения отображается по-русски")
	TEST_ASSERT_EQUAL(alert.button_values["Да"], "Yes", "Подпись кнопки не меняет контракт ответа")
