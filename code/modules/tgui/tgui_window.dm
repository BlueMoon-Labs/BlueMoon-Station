/*!
 * Copyright (c) 2020 Aleksej Komarov
 * SPDX-License-Identifier: MIT
 */

/// Порт локального dev-сервера tgui (см. tgui/scripts/vite-dev.cjs). Должен совпадать с серверным.
#define TGUI_DEV_SERVER_PORT 3000

/// Тип скин-контрола по id окна: "BROWSER", "WINDOW" и так далее. Задан скин-файлом
/// и в пределах одного подключения не меняется, а winexists - это round-trip до
/// клиента на каждое открытие окна tgui. Спрашиваем один раз за сессию, об окнах пула - никогда.
/client/var/list/tgui_window_control_types = list()

/datum/tgui_window
	var/id
	var/client/client
	var/pooled
	var/pool_index
	var/is_browser = FALSE
	var/status = TGUI_WINDOW_CLOSED
	var/locked = FALSE
	var/visible = FALSE
	var/datum/tgui/locked_by
	var/datum/subscriber_object
	var/subscriber_delegate
	var/fatally_errored = FALSE
	var/message_queue
	var/sent_assets = list()
	// Vars passed to initialize proc (and saved for later)
	var/initial_fancy
	var/initial_assets
	var/initial_inline_html
	var/initial_inline_js
	var/initial_inline_css

	var/list/oversized_payloads = list()
	/// One completed transfer stays available for an acknowledgement retry in this window session.
	var/list/last_completed_payload

/**
 * public
 *
 * Create a new tgui window.
 *
 * required client /client
 * required id string A unique window identifier.
 */
/datum/tgui_window/New(client/client, id, pooled = FALSE)
	src.id = id
	src.client = client
	src.client.tgui_windows[id] = src
	src.pooled = pooled
	if(pooled)
		src.pool_index = TGUI_WINDOW_INDEX(id)

/**
 * public
 *
 * Initializes the window with a fresh page. Puts window into the "loading"
 * state. You can begin sending messages right after initializing. Messages
 * will be put into the queue until the window finishes loading.
 *
 * optional inline_assets list List of assets to inline into the html.
 * optional inline_html string Custom HTML to inject.
 * optional fancy bool If TRUE, will hide the window titlebar.
 */
/datum/tgui_window/proc/initialize(
		fancy = FALSE,
		assets = list(),
		inline_html = "",
		inline_js = "",
		inline_css = "")
	if(CONFIG_GET(flag/emergency_tgui_logging))
		log_tgui(client, "[id]/initialize ([src])")
	if(!client)
		return
	src.initial_fancy = fancy
	src.initial_assets = assets
	src.initial_inline_html = inline_html
	src.initial_inline_js = inline_js
	src.initial_inline_css = inline_css
	status = TGUI_WINDOW_LOADING
	fatally_errored = FALSE
	// Build window options
	var/options = "file=[id].html;can_minimize=0;auto_format=0;"
	// Pooled tgui windows are revealed by frontend after geometry is applied.
	// Keep them hidden at browse() time to avoid a first-frame flash.
	if(pooled)
		options += "is-visible=0;size=400x600;"
	// Remove titlebar and resize handles for a fancy window
	if(fancy)
		options += "titlebar=0;can_resize=0;"
	else
		options += "titlebar=1;can_resize=1;"
	// Generate page html
	var/html = SStgui.basehtml
	html = replacetextEx(html, "\[tgui:windowId]", id)
	// Inject inline assets
	var/inline_assets_str = ""
	var/first_js_url = null
	// dev hot-reload: ip берётся из конфига, иначе из env (его выставляет DEV launch-конфиг VS Code)
	var/dev_server_ip = CONFIG_GET(string/tgui_dev_server_ip)
	if(!length(dev_server_ip))
		dev_server_ip = world.GetConfig("env", "TGUI_DEV_SERVER_IP")
	for(var/datum/asset/asset in assets)
		var/mappings = asset.get_url_mappings()
		for(var/name in mappings)
			var/url = tgui_resolve_asset_url(name, mappings[name], dev_server_ip)
			// Not encoding since asset strings are considered safe
			if(copytext(name, -4) == ".css")
				inline_assets_str += "Byond.loadCss('[url]', true);\n"
			else if(copytext(name, -3) == ".js")
				inline_assets_str += "Byond.loadJs('[url]', true);\n"
				if(isnull(first_js_url))
					first_js_url = url
		asset.send(client)
	var/assets_placeholder_before = !!findtext(html, "<!-- tgui:assets -->")
	var/assets_placeholder_before_lf = !!findtext(html, "<!-- tgui:assets -->\n")
	var/assets_placeholder_before_crlf = FALSE
	if(findtext(html, "<!-- tgui:assets -->[ascii2text(13)]\n"))
		assets_placeholder_before_crlf = TRUE
	if(length(inline_assets_str))
		inline_assets_str = "<script>\n" + inline_assets_str + "</script>\n"
	// 516 migration: handle either LF or CRLF template line endings.
	html = replacetextEx(html, "<!-- tgui:assets -->\n", inline_assets_str)
	html = replacetextEx(html, "<!-- tgui:assets -->", inline_assets_str)
	var/assets_placeholder_after = !!findtext(html, "<!-- tgui:assets -->")
	var/first_js_url_display = first_js_url || "<none>"
	if(CONFIG_GET(flag/emergency_tgui_logging))
		log_tgui(client,
			"[id]/initialize assets_count=[length(assets)] inline_assets_chars=[length(inline_assets_str)] first_js_url=[first_js_url_display] placeholder_before=[assets_placeholder_before] lf=[assets_placeholder_before_lf] crlf=[assets_placeholder_before_crlf] placeholder_after=[assets_placeholder_after]",
			window = src)
	// Inject inline HTML
	if (inline_html)
		html = replacetextEx(html, "<!-- tgui:inline-html -->", inline_html)
		html = replacetextEx(html, "<!-- tgui:html -->", inline_html)
	// Inject inline JS
	if (inline_js)
		inline_js = "<script>\n[inline_js]\n</script>"
		html = replacetextEx(html, "<!-- tgui:inline-js -->", inline_js)
		html = replacetextEx(html, "<!-- tgui:js -->", inline_js)
	// Inject inline CSS
	if (inline_css)
		inline_css = "<style>\n[inline_css]\n</style>"
		html = replacetextEx(html, "<!-- tgui:inline-css -->", inline_css)
		html = replacetextEx(html, "<!-- tgui:css -->", inline_css)
	// Open the window
	client << browse(html, "window=[id];[options]")
	// BYOND 516 can occasionally present an initial frame despite browse options.
	// Force pooled windows hidden immediately; frontend will reveal when ready.
	if(pooled && istype(client))
		winset(client, id, "is-visible=0")
	is_browser = is_skin_browser()
	// вопрос скину мог усыпить прок - клиент за это время успевает отвалиться
	if(!istype(client))
		return
	if(CONFIG_GET(flag/emergency_tgui_logging))
		var/primary_target = get_primary_output_target()
		var/secondary_target = get_secondary_output_target()
		var/mirror_output = CONFIG_GET(flag/emergency_tgui_mirror_output)
		log_tgui(client,
			"[id]/initialize is_browser=[is_browser], primary_target=[primary_target], secondary_target=[secondary_target], mirror_output=[mirror_output]",
			window = src)
	// Instruct the client to signal UI when the window is closed.
	if(!is_browser && istype(client)) // BLUEMOON EDIT - sanity check
		winset(client, id, "on-close=\"uiclose [id]\"")

/// Окна пула создаёт browse(), в скине их нет. Вопрос о них усыплял initialize() с захваченным
/// окном до ответа скина, и клиент, который молчит (реконнект, зависший WebView2), съедал весь пул.
/datum/tgui_window/proc/is_skin_browser()
	if(pooled)
		return FALSE
	return query_control_type() == "BROWSER"

/// Тип контрола по id: "BROWSER", "MAIN" и так далее. Спит до ответа скина.
/datum/tgui_window/proc/query_control_type()
	if(!istype(client))
		return
	var/win_type = client.tgui_window_control_types[id]
	if(win_type)
		return win_type
	win_type = tracked_winexists(client, id)
	// Пустой ответ означает "контрола нет"; такое не кэшируем, чтобы окно,
	// созданное позже, определилось правильно
	if(istype(client) && length(win_type))
		client.tgui_window_control_types[id] = win_type
	return win_type

/datum/tgui_window/proc/get_primary_output_target()
	return is_browser ? "[id]:update" : "[id].browser:update"

/datum/tgui_window/proc/get_secondary_output_target()
	return is_browser ? "[id].browser:update" : "[id]:update"

/datum/tgui_window/proc/get_output_targets()
	var/list/targets = list(get_primary_output_target())
	// Opt-in diagnostics only: mirror updates to the alternate output channel.
	if(CONFIG_GET(flag/emergency_tgui_mirror_output))
		targets += get_secondary_output_target()
	return targets

/datum/tgui_window/proc/send_output_message(message)
	if(!client)
		return
	for(var/target in get_output_targets())
		client << output(message, target)

/**
 * public
 *
 * Checks if the window is ready to receive data.
 *
 * return bool
 */
/datum/tgui_window/proc/is_ready()
	return status == TGUI_WINDOW_READY

/**
 * public
 *
 * Checks if the window can be sanely suspended.
 *
 * return bool
 */
/datum/tgui_window/proc/can_be_suspended()
	return !fatally_errored \
		&& pooled \
		&& pool_index > 0 \
		&& pool_index <= TGUI_WINDOW_SOFT_LIMIT \
		&& status == TGUI_WINDOW_READY

/**
 * public
 *
 * Acquire the window lock. Pool will not be able to provide this window
 * to other UIs for the duration of the lock.
 *
 * Can be given an optional tgui datum, which will be automatically
 * subscribed to incoming messages via the on_message proc.
 *
 * optional ui /datum/tgui
 */
/datum/tgui_window/proc/acquire_lock(datum/tgui/ui)
	drop_oversized_payloads()
	locked = TRUE
	locked_by = ui

/**
 * public
 *
 * Release the window lock.
 */
/datum/tgui_window/proc/release_lock()
	drop_oversized_payloads()
	// Clean up assets sent by tgui datum which requested the lock
	if(locked)
		sent_assets = list()
	locked = FALSE
	locked_by = null

/**
 * public
 *
 * Subscribes the datum to consume window messages on a specified proc.
 *
 * Note, that this supports only one subscriber, because code for that
 * is simpler and therefore faster. If necessary, this can be rewritten
 * to support multiple subscribers.
 */
/datum/tgui_window/proc/subscribe(datum/object, delegate)
	subscriber_object = object
	subscriber_delegate = delegate

/**
 * public
 *
 * Unsubscribes the datum. Do not forget to call this when cleaning up.
 */
/datum/tgui_window/proc/unsubscribe(datum/object)
	subscriber_object = null
	subscriber_delegate = null

/**
 * public
 *
 * Close the UI.
 *
 * optional can_be_suspended bool
 */
/datum/tgui_window/proc/close(can_be_suspended = TRUE, logout = FALSE)
	if(!client)
		return
	if(can_be_suspended && can_be_suspended())
		#ifdef TGUI_DEBUGGING
			log_tgui(client, "[id]/close: suspending")
		#endif
		visible = FALSE
		status = TGUI_WINDOW_READY
		send_message("suspend")
		// You would think that BYOND would null out client or make it stop passing istypes or, y'know, ANYTHING during
		// logout, but nope! It appears to be perfectly valid to call winset by every means we can measure in Logout,
		// and yet it causes a bad client runtime. To avoid that happening, we just have to know if we're in Logout or
		// not.
		if(!logout && client && !isnewplayer(client.mob)) // BLUEMOON EDIT - для new_player в лобби не сбрасываем фокус, иначе bm_lobby_browser перестаёт работать
			winset(client, null, "mapwindow.map.focus=true")
		return
	if(CONFIG_GET(flag/emergency_tgui_logging))
		log_tgui(client, "[id]/close")
	release_lock()
	visible = FALSE
	status = TGUI_WINDOW_CLOSED
	message_queue = null
	// Do not close the window to give user some time
	// to read the error message.
	if(!fatally_errored)
		client << browse(null, "window=[id]")
		if(!logout && istype(client) && !isnewplayer(client.mob)) // BLUEMOON EDIT - sanity check + не сбрасываем фокус для new_player в лобби
			winset(client, null, "mapwindow.map.focus=true")

/**
 * public
 *
 * Sends a message to tgui window.
 *
 * required type string Message type
 * required payload list Message payload
 * optional force bool Send regardless of the ready status.
 */
/datum/tgui_window/proc/send_message(type, payload, force)
	if(!client)
		return
	send_built_message(type, payload, TGUI_CREATE_MESSAGE(type, payload), force)

/// Отправка уже собранного сообщения type. payload нужен только для предупреждения о размере.
/datum/tgui_window/proc/send_built_message(type, payload, message, force)
	if(!client)
		return
	var/message_length = length(message)
	note_tgui_traffic("[locked_by?.interface || id]/[type]", message_length)
	warn_on_oversized_payload(type, payload, message_length)
	// Place into queue if window is still loading
	if(!force && status != TGUI_WINDOW_READY)
		if(!message_queue)
			message_queue = list()
		message_queue += list(message)
		return
	send_output_message(message)

/**
 * private
 *
 * Жалуется в лог на слишком тяжёлое сообщение - по разу на интерфейс за раунд.
 *
 * Собранное сообщение живёт в памяти сразу в трёх видах (json, url_encode, склейка),
 * и на многомегабайтной нагрузке это запрос непрерывного куска у 32-битного процесса:
 * DreamDaemon умирает без рантайма прямо на сборке (раунды 9941, 9948, меню крафта на
 * 3.4 МБ и книга рецептов диспенсера на 0.9 МБ). Ловим следующего такого раньше, чем он
 * положит раунд.
 */
/datum/tgui_window/proc/warn_on_oversized_payload(type, payload, message_length)
	if(message_length < TGUI_PAYLOAD_WARNING_SIZE)
		return
	var/list/config = islist(payload) ? payload["config"] : null
	var/interface_name = islist(config) ? config["interface"] : null
	var/warning_key = "[interface_name || "?"]/[type]"
	var/static/list/warned_payloads = list()
	if(warned_payloads[warning_key])
		return
	warned_payloads[warning_key] = TRUE
	log_tgui(client,
		"нагрузка [warning_key] весит [num2text(message_length, 12)] Б - такие сообщения просят у процесса непрерывный кусок памяти и способны уронить мир на сборке",
		window = src)

/**
 * public
 *
 * Sends a raw payload to tgui window.
 *
 * required message string JSON+urlencoded blob to send.
 * optional force bool Send regardless of the ready status.
 */
/datum/tgui_window/proc/send_raw_message(message, force)
	if(!client)
		return
	// Place into queue if window is still loading
	if(!force && status != TGUI_WINDOW_READY)
		if(!message_queue)
			message_queue = list()
		message_queue += list(message)
		return
	send_output_message(message)

/**
 * public
 *
 * Makes an asset available to use in tgui.
 *
 * required asset datum/asset
 *
 * return bool - TRUE if any assets had to be sent to the client
 */
/datum/tgui_window/proc/send_asset(datum/asset/asset)
	if(!client || !asset)
		return
	sent_assets |= list(asset)
	. = asset.send(client)
	if(istype(asset, /datum/asset/spritesheet))
		var/datum/asset/spritesheet/spritesheet = asset
		send_message("asset/stylesheet", spritesheet.css_filename())
	else if(istype(asset, /datum/asset/spritesheet_batched))
		// Без этого css батчёвого листа в окно не уезжает вовсе: файл зарегистрирован
		// в транспорте, но <link> в документ вставляет именно это сообщение, и все
		// спрайты остаются пустыми прямоугольниками.
		var/datum/asset/spritesheet_batched/batched_spritesheet = asset
		send_message("asset/stylesheet", batched_spritesheet.css_filename())
	send_raw_message(asset.get_serialized_url_mappings())

/datum/tgui_window/proc/send_lazy_interface_asset()
	if(!client || !locked || !locked_by || locked_by.closing || QDELETED(locked_by) || locked_by.window != src)
		return FALSE
	if(!locked_by.user || locked_by.user.client != client)
		return FALSE
	var/datum/asset/lazy_asset = get_tgui_lazy_asset(locked_by.interface)
	if(!lazy_asset)
		return FALSE
	if(lazy_asset in sent_assets)
		// Повтор присылает только сопоставление URL: файл уже в кэше клиента.
		send_raw_message(lazy_asset.get_serialized_url_mappings())
	else
		send_asset(lazy_asset)
	return TRUE

/**
 * private
 *
 * Sends queued messages if the queue wasn't empty.
 */
/datum/tgui_window/proc/flush_message_queue()
	if(!client || !message_queue)
		return
	var/queue_len = length(message_queue)
	if(CONFIG_GET(flag/emergency_tgui_logging))
		log_tgui(client,
			"[id]/flush_message_queue queue_len=[queue_len], status=[status]",
			window = src)
	for(var/message in message_queue)
		send_output_message(message)
	message_queue = null

/**
 * private
 *
 * Callback for handling incoming tgui messages.
 */
/datum/tgui_window/proc/on_message(type, payload, href_list)
	var/log_handshake = CONFIG_GET(flag/emergency_tgui_logging) && TGUI_LOGGED_MESSAGE_TYPE(type)
	if(log_handshake)
		log_tgui(client,
			"[id]/on_message type=[type], status_before=[status], queue_len=[length(message_queue)]",
			window = src)
	// Свежая страница не продолжит чужие передачи, а недокачанные держали бы её слоты ещё 30 с.
	if(type == "ready")
		drop_oversized_payloads()
	// Status can be READY if user has refreshed the window.
	if(type == "ready" && status == TGUI_WINDOW_READY)
		// Resend the assets
		for(var/asset in sent_assets)
			send_asset(asset)
	// Mark this window as fatally errored which prevents it from
	// being suspended.
	if(type == "log" && href_list["fatal"])
		fatally_errored = TRUE
	if(type == "lazyInterface")
		send_lazy_interface_asset()
	// Mark window as ready since we received this message from somewhere
	if(status != TGUI_WINDOW_READY)
		status = TGUI_WINDOW_READY
		flush_message_queue()
	// Pass message to UI that requested the lock
	if(locked && locked_by)
		var/prevent_default = locked_by.on_message(type, payload, href_list)
		if(prevent_default)
			return
	// Pass message to the subscriber
	else if(subscriber_object)
		var/prevent_default = call(
			subscriber_object,
			subscriber_delegate)(type, payload, href_list)
		if(prevent_default)
			return
	// If not locked, handle these message types
	switch(type)
		if("ping")
			send_message("pingReply", payload)
		if("visible")
			visible = TRUE
			SEND_SIGNAL(src, COMSIG_TGUI_WINDOW_VISIBLE, client)
		if("suspend")
			close(can_be_suspended = TRUE)
		if("close")
			close(can_be_suspended = FALSE)
		if("openLink")
			var/url = href_list["url"]
			if(is_browser_web_link(url))
				client << link(url)
		if("cacheReloaded")
			// Reinitialize
			initialize(
				fancy = initial_fancy,
				assets = initial_assets,
				inline_html = initial_inline_html,
				inline_js = initial_inline_js,
				inline_css = initial_inline_css)
			// Resend the assets
			for(var/asset in sent_assets)
				send_asset(asset)
		if("oversizedPayloadRequest")
			if(!islist(payload))
				return
			var/payload_id = payload["id"]
			var/chunk_count = payload["chunkCount"]
			// null <= лимит истинно, и передача без числа частей собиралась на первом же чанке
			if(!istext(payload_id) || !length(payload_id) || length(payload_id) > 64 || !istext(payload["type"]) || !isnum(chunk_count) || chunk_count < 1 || chunk_count != round(chunk_count))
				log_tgui(client, "[id]/on_message malformed oversized payload request", window = src)
				return
			// WebView2 повторяет топики. Отказ на дубль снимал у клиента очередь уже идущей передачи.
			var/list/existing_payload = oversized_payloads[payload_id]
			if(existing_payload && existing_payload["type"] == payload["type"] && existing_payload["count"] == chunk_count)
				send_message("oversizePayloadResponse", list("allow" = TRUE, "id" = payload_id))
				return
			var/max_chunk_count = CONFIG_GET(number/tgui_max_chunk_count)
			var/permit_payload = chunk_count <= max_chunk_count
			// Настройки панели сохраняются в фоне, игрок ничего не вводил - отказ только в лог.
			var/notify_user = payload["type"] != "panel/state_set"
			// Отказ больше не молчит. Раньше сервер просто отвечал allow = FALSE, клиент
			// выбрасывал очередь без единого слова, и для игрока это выглядело как "окно висит,
			// сервер не принимает" - ровно так выглядел упёршийся в лимит JSON интегральной
			// сборки, и разобраться было нечем.
			if(!permit_payload)
				log_tgui(client, "[id]/on_message payload rejected: [chunk_count] chunks over limit [max_chunk_count]", window = src)
				if(notify_user)
					to_chat(client, span_warning("Введённый текст слишком велик для передачи: [chunk_count] частей при лимите [max_chunk_count]. Сократите текст."))
			else
				permit_payload = create_oversized_payload(payload_id, payload["type"], chunk_count)
				if(!permit_payload)
					log_tgui(client, "[id]/on_message payload rejected: too many concurrent payloads or duplicate id", window = src)
					if(notify_user)
						to_chat(client, span_warning("Сервер уже собирает другой большой ввод. Подождите несколько секунд и повторите."))
			send_message("oversizePayloadResponse", list("allow" = permit_payload, "id" = payload_id))
		if("payloadChunk")
			if(!islist(payload))
				return
			var/payload_id = payload["id"]
			var/chunk_index = payload["index"]
			if(append_payload_chunk(payload_id, payload["chunk"], chunk_index))
				send_message("acknowlegePayloadChunk", list("id" = payload_id, "index" = chunk_index))
			else
				send_message("payloadDropped", list("id" = payload_id))
	if(log_handshake)
		log_tgui(client,
			"[id]/on_message done type=[type], status_after=[status], queue_len=[length(message_queue)], fatally_errored=[fatally_errored]",
			window = src)

/datum/tgui_window/proc/create_oversized_payload(payload_id, message_type, chunk_count)
	if(!istext(payload_id) || !length(payload_id) || length(payload_id) > 64 || !istext(message_type) || length(message_type) > TGUI_MESSAGE_TYPE_MAX_LENGTH)
		return FALSE
	// Only actions and saved panel state use chunks; transport controls go through tgui_Topic.
	if(message_type != "panel/state_set" && (copytext(message_type, 1, 5) != "act/" || length(message_type) <= 4))
		return FALSE
	if(!isnum(chunk_count) || chunk_count < 1 || chunk_count != round(chunk_count) || chunk_count > CONFIG_GET(number/tgui_max_chunk_count))
		return FALSE
	// Limit concurrent in-flight payloads to prevent memory exhaustion
	if(length(oversized_payloads) >= 3)
		return FALSE
	if(oversized_payloads[payload_id])
		stack_trace("Attempted to create oversized tgui payload with duplicate ID.")
		return FALSE
	if(last_completed_payload?["id"] == payload_id)
		last_completed_payload = null
	oversized_payloads[payload_id] = list(
		"type" = message_type,
		"count" = chunk_count,
		"chunks" = list(),
		"timer" = arm_oversized_payload_timeout(payload_id),
	)
	return TRUE

// Do NOT use TIMER_UNIQUE|TIMER_OVERRIDE: each new CALLBACK() has a different hash,
// so those flags would not deduplicate timers — they would just accumulate.
// Store the timer ID explicitly and use deltimer() before each reset.
/datum/tgui_window/proc/arm_oversized_payload_timeout(payload_id)
	return addtimer(CALLBACK(src, PROC_REF(expire_oversized_payload), payload_id), 30 SECONDS, TIMER_STOPPABLE)

/// chunk_index - номер чанка с единицы. Повтор уже принятого чанка подтверждается без записи:
/// WebView2 умеет доставить топик дважды, а дубль в склейке ломал JSON всей передачи.
/datum/tgui_window/proc/append_payload_chunk(payload_id, chunk, chunk_index)
	if(!istext(payload_id) || !length(payload_id) || length(payload_id) > 64 || !isnum(chunk_index) || chunk_index < 1 || chunk_index != round(chunk_index))
		return FALSE
	var/list/oversized_payload = oversized_payloads[payload_id]
	if(!oversized_payload)
		// The browser may repeat the final chunk while waiting for its acknowledgement.
		return last_completed_payload?["id"] == payload_id && last_completed_payload["index"] == chunk_index && last_completed_payload["chunk"] == chunk
	var/list/chunks = oversized_payload["chunks"]
	if(isnum(chunk_index) && chunk_index <= length(chunks))
		return TRUE
	// Клиент режет чанк по 900 символов URL-кодировки, в байтах он не длиннее. Без потолка
	// лимит на число частей не ограничивал память под склейку.
	if(!istext(chunk) || length(chunk) > TGUI_PAYLOAD_CHUNK_MAX_BYTES || (isnum(chunk_index) && chunk_index != length(chunks) + 1))
		log_tgui(client, "[id]/payload [payload_id] dropped: chunk [chunk_index] after [length(chunks)], [length(chunk)] bytes", window = src)
		remove_oversized_payload(payload_id)
		return FALSE
	chunks += chunk
	if(length(chunks) < oversized_payload["count"])
		deltimer(oversized_payload["timer"])
		oversized_payload["timer"] = arm_oversized_payload_timeout(payload_id)
		return TRUE
	var/message_type = oversized_payload["type"]
	var/final_payload = chunks.Join("")
	remove_oversized_payload(payload_id)
	var/list/decoded_payload = tgui_decode_payload(final_payload, CONFIG_GET(number/tgui_max_chunk_count) * TGUI_PAYLOAD_CHUNK_MAX_BYTES)
	if(!islist(decoded_payload))
		log_tgui(client, "[id]/payload [payload_id] is not valid JSON, [length(final_payload)] chars", window = src)
		return FALSE
	last_completed_payload = list("id" = payload_id, "index" = chunk_index, "chunk" = chunk)
	on_message(message_type, decoded_payload, list("type" = message_type, "payload" = final_payload, "tgui" = TRUE, "window_id" = id))
	return TRUE

/datum/tgui_window/proc/remove_oversized_payload(payload_id)
	var/list/oversized_payload = oversized_payloads[payload_id]
	if(oversized_payload)
		deltimer(oversized_payload["timer"])
	oversized_payloads -= payload_id

/datum/tgui_window/proc/drop_oversized_payloads()
	last_completed_payload = null
	while(length(oversized_payloads))
		remove_oversized_payload(oversized_payloads[1])

/// Клиент не узнавал о брошенной передаче и держал её очередь до конца раунда.
/datum/tgui_window/proc/expire_oversized_payload(payload_id)
	var/list/oversized_payload = oversized_payloads[payload_id]
	if(!oversized_payload)
		return
	var/list/chunks = oversized_payload["chunks"]
	log_tgui(client, "[id]/payload [payload_id] timed out: [length(chunks)] of [oversized_payload["count"]] chunks", window = src)
	oversized_payloads -= payload_id
	send_message("payloadDropped", list("id" = payload_id))

// Возвращает URL для загрузки tgui-ассета. Если задан dev_server_ip,
// бандлы (js/css главного tgui, панели и ленивых интерфейсов) перенаправляются
// на dev-сервер для hot-reload; остальные ассеты возвращаются без изменений.
/proc/tgui_resolve_asset_url(name, url, dev_server_ip)
	if(!length(dev_server_ip))
		return url
	if((name in list("tgui.bundle.js", "tgui.bundle.css", \
		"tgui-panel.bundle.js", "tgui-panel.bundle.css")) \
		|| (copytext(name, 1, 11) == "tgui.lazy." && copytext(name, -10) == ".bundle.js"))
		return "http://[dev_server_ip]:[TGUI_DEV_SERVER_PORT]/[name]"
	return url
