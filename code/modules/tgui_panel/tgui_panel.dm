/*!
 * Copyright (c) 2020 Aleksej Komarov
 * SPDX-License-Identifier: MIT
 */

/// Сколько панель ждёт ответа клиента на winget dpi, прежде чем принять масштаб по умолчанию.
#define TGUI_PANEL_DPI_WAIT (3 SECONDS)

/**
 * tgui_panel datum
 * Hosts tgchat and other nice features.
 */
/datum/tgui_panel
	var/client/client
	var/datum/tgui_window/window
	var/broken = FALSE
	var/initialized_at
	/// world.time последнего сообщения от панели.
	var/last_message_at = 0
	/// Страница грузится заново: до её ready чат идёт и в старый output, даже если старая страница ещё отвечает.
	var/reloading = FALSE
	/// world.time, раньше которого панель не зовём записать историю чата.
	var/next_history_save_offer = 0

/datum/tgui_panel/New(client/client)
	src.client = client
	window = new(client, "browseroutput")
	window.subscribe(src, PROC_REF(on_message))

/datum/tgui_panel/Del()
	window.unsubscribe(src)
	window.close()
	return ..()

/**
 * public
 *
 * TRUE if panel is initialized and ready to receive messages.
 */
/datum/tgui_panel/proc/is_ready()
	return !broken && window.is_ready()

/// Панель готова, показана, не упала с ошибкой и не молчит, пока DS-путь (ds_alive) отвечает: чат игрок видит в ней.
/datum/tgui_panel/proc/delivers_chat(ds_alive)
	if(!is_ready() || reloading || window.fatally_errored)
		return FALSE
	return !ds_alive || !silent()

/// От панели нет сообщений дольше TGUI_PANEL_SILENT_LIMIT.
/datum/tgui_panel/proc/silent()
	return world.time - last_message_at > TGUI_PANEL_SILENT_LIMIT

/// Зовёт панель записать историю чата, пока игрок без ввода, не чаще раза в CHAT_HISTORY_SAVE_EVERY. TRUE - позвали.
/datum/tgui_panel/proc/offer_history_save()
	if(!client || reloading || !is_ready() || window.fatally_errored || world.time < next_history_save_offer)
		return FALSE
	if(world.time - client.last_activity < CHAT_HISTORY_SAVE_IDLE)
		return FALSE
	next_history_save_offer = world.time + CHAT_HISTORY_SAVE_EVERY
	window.send_message("chat/saveIdle")
	return TRUE

/**
 * public
 *
 * Initializes tgui panel.
 */
/datum/tgui_panel/proc/initialize(force = FALSE)
	set waitfor = FALSE
	reloading = TRUE
	// Minimal sleep to defer initialization to after client constructor
	sleep(1)
	initialized_at = world.time
	// Perform a clean initialization
	window.initialize(assets = list(
		get_asset_datum(/datum/asset/simple/tgui_panel),
	))
	window.send_asset(get_asset_datum(/datum/asset/simple/namespaced/fontawesome))
	window.send_asset(get_asset_datum(/datum/asset/simple/namespaced/tgfont))
	window.send_asset(get_asset_datum(/datum/asset/spritesheet_batched/chat))
	// Other setup
	request_telemetry()
	addtimer(CALLBACK(src, PROC_REF(on_initialize_timed_out)), 5 SECONDS)

/**
 * private
 *
 * Called when initialization has timed out.
 */
/datum/tgui_panel/proc/on_initialize_timed_out()
	// Currently does nothing but sending a message to old chat.
	SEND_TEXT(client, "<span class=\"userdanger\">Failed to load fancy chat, click <a href='?src=[REF(src)];reload_tguipanel=1'>HERE</a> to attempt to reload it.</span>")

/**
 * private
 *
 * Callback for handling incoming tgui messages.
 */
/datum/tgui_panel/proc/on_message(type, payload, href_list)
	last_message_at = world.time
	if(type == "ping")
		var/list/metrics = ping_payload_take_metrics(payload)
		if(islist(metrics) && client)
			client.get_ping_diag().record_browser(metrics["loopLag"], metrics["fps"], metrics["hidden"], metrics["rtt"], metrics["chatMessages"])
		return FALSE
	if(type == "ready")
		// Масштаб окна панель получает один раз, здесь, а dpi едет отдельным winget - ждём его ответа.
		var/dpi_deadline = world.time + TGUI_PANEL_DPI_WAIT
		UNTIL(!client || client.window_scaling_resolved || world.time > dpi_deadline)
		if(QDELETED(src) || !client)
			reloading = FALSE
			return FALSE
		broken = FALSE
		// Switch to new UI now that the panel is actually loaded.
		// Respects the user's explicit choice to use legacy chat.
		if(!client.use_legacy_chat)
			winset(client, "legacy_output_selector", "left=output_browser")
		reloading = FALSE
		window.send_message("update", list(
			"config" = list(
				"client" = list(
					"ckey" = client.ckey,
					"address" = client.address,
					"computer_id" = client.computer_id,
				),
				"window" = list(
					"fancy" = FALSE,
					"locked" = FALSE,
					"scale" = client.get_window_scaling(),
				),
			),
		))
		var/theme = "default"
		if(client?.prefs?.tgui_panel_theme in list("default", "light", "dark"))
			theme = client.prefs.tgui_panel_theme
		window.send_message("panel/theme", list(
			"theme" = theme,
		))
		// Restore saved panel state (chat tabs, filters, settings)
		if(client?.prefs?.tgui_panel_state && length(client.prefs.tgui_panel_state) > 2)
			window.send_message("panel/state", list(
				"state" = client.prefs.tgui_panel_state,
			))
		return TRUE
	if(type == "panel/state_set")
		// State JSON is sent as a direct href parameter (not inside payload)
		// to avoid double-JSON-encoding that inflates the topic URL size.
		var/state_json = href_list?["panel_state"]
		// Fallback: legacy payload path for backward compatibility
		if(!state_json && islist(payload))
			state_json = payload["state"]
		// Чанками приходит само состояние без обёртки: на руках разобранный список, исходная строка - в href_list
		if(!state_json && islist(payload) && payload["v"])
			state_json = href_list?["payload"]
		if(!istext(state_json) || length(state_json) > 16384)
			if(client && istext(state_json))
				window.send_message("panel/state_error", list("reason" = "too_large", "size" = length(state_json)))
			return TRUE
		if(client?.prefs && client.prefs.tgui_panel_state != state_json)
			client.prefs.tgui_panel_state = state_json
			client.prefs.save_single_pref("tgui_panel_state", state_json)
		return TRUE
	if(type == "panel/theme_set")
		var/theme
		if(islist(payload))
			theme = payload["theme"]
		if(!istext(theme) && islist(href_list))
			theme = href_list["theme"]
		if(theme in list("default", "light", "dark"))
			if(client?.prefs && client.prefs.tgui_panel_theme != theme)
				client.prefs.tgui_panel_theme = theme
				client.prefs.save_single_pref("tgui_panel_theme", theme)
		return TRUE
	if(type == "audio/setAdminMusicVolume")
		if(client && islist(payload) && isnum(payload["volume"]) && payload["volume"] >= 0 && payload["volume"] <= 1)
			client.admin_music_volume = payload["volume"]
		return TRUE
	if(type == "telemetry")
		analyze_telemetry(payload)
		return TRUE

/**
 * public
 *
 * Sends a round restart notification.
 */
/datum/tgui_panel/proc/send_roundrestart()
	window.send_message("roundrestart")

#undef TGUI_PANEL_DPI_WAIT
