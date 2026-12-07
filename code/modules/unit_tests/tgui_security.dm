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
	for(var/non_web in list(null, "", "example.invalid", "ftp://example.invalid", "https:///report", "https://example.invalid/with spaces", "https://example.invalid/\n"))
		TEST_ASSERT(!is_browser_web_link(non_web), "The external link handler requires a complete HTTP(S) URL")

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
