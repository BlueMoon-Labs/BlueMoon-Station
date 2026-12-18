/*!
 * External tgui definitions, such as src_object APIs.
 *
 * Copyright (c) 2020 Aleksej Komarov
 * SPDX-License-Identifier: MIT
 */

/**
 * public
 *
 * Used to open and update UIs.
 * If this proc is not implemented properly, the UI will not update correctly.
 *
 * required user mob The mob who opened/is using the UI.
 * optional ui datum/tgui The UI to be updated, if it exists.
 */
/datum/proc/ui_interact(mob/user, datum/tgui/ui)
	return FALSE // Not implemented.

/**
 * public
 *
 * Causes the UI to update to viewers on the next process.
 * Better than calling SStgui.update if this is callable by the user,
 * since it calls on process rather than instantly which handles spamming.
 */
/datum/proc/ui_update()
	for(var/datum/tgui/ui as anything in SStgui.get_all_open_uis(src))
		ui.needs_update = TRUE

/**
 * public
 *
 * Data to be sent to the UI.
 * This must be implemented for a UI to work.
 *
 * required user mob The mob interacting with the UI.
 *
 * return list Data to be sent to the UI.
 */
/datum/proc/ui_data(mob/user)
	return list() // Not implemented.

/**
 * public
 *
 * Static Data to be sent to the UI.
 *
 * Static data differs from normal data in that it's large data that should be
 * sent infrequently. This is implemented optionally for heavy uis that would
 * be sending a lot of redundant data frequently. Gets squished into one
 * object on the frontend side, but the static part is cached.
 *
 * required user mob The mob interacting with the UI.
 *
 * return list Statuic Data to be sent to the UI.
 */
/datum/proc/ui_static_data(mob/user)
	return list()

/**
 * public
 *
 * Forces an update on static data. Should be done manually whenever something
 * happens to change static data.
 *
 * required user the mob currently interacting with the ui
 * optional ui ui to be updated
 */
/datum/proc/update_static_data(mob/user, datum/tgui/ui)
	if(!ui)
		ui = SStgui.get_open_ui(user, src)
	if(ui)
		ui.send_full_update()

/**
 * public
 *
 * Will force an update on static data for all viewers.
 * Should be done manually whenever something happens to
 * change static data.
 */
/datum/proc/update_static_data_for_all_viewers(force, ignore_cooldown)
	for (var/datum/tgui/window as anything in SStgui.open_uis_by_src[REF(src)])
		window.send_full_update(force = force, ignore_cooldown = ignore_cooldown)

/**
 * public
 *
 * Called on a UI when the UI receieves a href.
 * Think of this as Topic().
 *
 * required action string The action/button that has been invoked by the user.
 * required params list A list of parameters attached to the button.
 *
 * return bool If the user's input has been handled and the UI should update.
 */
/datum/proc/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	SHOULD_CALL_PARENT(TRUE)
	// If UI is not interactive or usr calling Topic is not the UI user, bail.
	if(!ui || ui.status != UI_INTERACTIVE)
		return TRUE
	SEND_SIGNAL(src, COMSIG_UI_ACT, usr, action)

/**
 * public
 *
 * Called on a UI when the UI crashed.
 *
 * required payload list A list of the payload supposed to be set on the regular UI.
 */
/datum/proc/ui_fallback(list/payload)
	SHOULD_CALL_PARENT(TRUE)
	SEND_SIGNAL(src, COMSIG_UI_FALLBACK, usr)

/**
 * public
 *
 * Called on an object when a tgui object is being created, allowing you to
 * push various assets to tgui, for examples spritesheets.
 *
 * return list List of asset datums or file paths.
 */
/datum/proc/ui_assets(mob/user)
	return list()

/**
 * private
 *
 * The UI's host object (usually src_object).
 * This allows modules/datums to have the UI attached to them,
 * and be a part of another object.
 */
/datum/proc/ui_host(mob/user)
	return src // Default src.

/**
 * private
 *
 * The UI's state controller to be used for created uis
 * This is a proc over a var for memory reasons
 */
/datum/proc/ui_state(mob/user)
	var/datum/host = ui_host(user)
	if(host && host != src)
		return host.ui_state(user)
	return GLOB.default_state

/**
 * global
 *
 * Associative list of JSON-encoded shared states that were set by
 * tgui clients.
 */
/datum/var/list/tgui_shared_states

/// Shared state is broadcast to every viewer of the host. Bound its size and
/// reject JavaScript prototype keys and invalid JSON before it reaches them.
/datum/proc/tgui_set_shared_state(key, value)
	if(!istext(key) || !length(key) || length(key) > TGUI_SHARED_STATE_KEY_MAX_LENGTH || (key in list("__proto__", "constructor", "prototype")))
		return FALSE
	if(!istext(value) || length(value) > TGUI_SHARED_STATE_MAX_VALUE_BYTES)
		return FALSE
	if(length(value) && !rustg_json_is_valid(value))
		return FALSE
	var/total_bytes = length(value)
	for(var/stored_key in tgui_shared_states)
		if(stored_key != key)
			total_bytes += length(tgui_shared_states[stored_key])
	LAZYINITLIST(tgui_shared_states)
	if(tgui_shared_states[key] == value)
		return FALSE
	// Evict oldest entries for either limit, so filling the dictionary cannot
	// permanently prevent other viewers from using legitimate interface keys.
	for(var/stored_key in tgui_shared_states.Copy())
		if(total_bytes <= TGUI_SHARED_STATE_MAX_BYTES && ((key in tgui_shared_states) || length(tgui_shared_states) < TGUI_SHARED_STATE_MAX_KEYS))
			break
		if(stored_key == key)
			continue
		total_bytes -= length(tgui_shared_states[stored_key])
		tgui_shared_states -= stored_key
	tgui_shared_states[key] = value
	return TRUE

/// Separate buckets keep handshakes and chunk acknowledgements working while a
/// client exhausts its action budget. The keys are fixed, never client supplied.
/datum/tgui_message_limiter
	var/list/budgets = list()
	var/list/updated = list()

/datum/tgui_message_limiter/proc/allow(type)
	var/bucket = "action"
	var/capacity = TGUI_ACTION_CAPACITY
	var/rate = TGUI_ACTION_RATE
	if(type in list("ready", "ping", "pingReply", "visible", "close", "suspend"))
		bucket = "control"
		capacity = TGUI_CONTROL_CAPACITY
		rate = TGUI_CONTROL_RATE
	else if(type == "payloadChunk")
		bucket = "chunk"
		capacity = TGUI_CHUNK_CAPACITY
		rate = TGUI_CHUNK_RATE
	else if(type == "log")
		bucket = "log"
		capacity = TGUI_LOG_CAPACITY
		rate = TGUI_LOG_RATE
	var/available = isnull(updated[bucket]) ? capacity : min(capacity, budgets[bucket] + max(0, world.time - updated[bucket]) * rate / (1 SECONDS))
	updated[bucket] = world.time
	if(available < 1)
		budgets[bucket] = available
		return FALSE
	budgets[bucket] = available - 1
	return TRUE

/client/var/datum/tgui_message_limiter/tgui_message_limiter

/// Reject malformed fields before logging, JSON parsing or routing a Topic.
/proc/tgui_message_valid(list/message)
	if(!islist(message) || length(message) > TGUI_MESSAGE_MAX_FIELDS || !istext(message["type"]) || !length(message["type"]) || length(message["type"]) > TGUI_MESSAGE_TYPE_MAX_LENGTH)
		return FALSE
	var/total_bytes = 0
	for(var/key in message)
		var/value = message[key]
		if(!istext(key) || length(key) > TGUI_MESSAGE_KEY_MAX_LENGTH || (!istext(value) && !isnull(value)))
			return FALSE
		total_bytes += length(key) + length(value)
		if(total_bytes > TGUI_MESSAGE_MAX_BYTES)
			return FALSE
	return TRUE

/proc/tgui_decode_payload(raw_payload, max_bytes = TGUI_MESSAGE_MAX_BYTES)
	if(!istext(raw_payload) || length(raw_payload) > max_bytes || copytext(trim(raw_payload), 1, 2) != "{")
		return
	try
		var/list/payload = json_decode(raw_payload)
		return islist(payload) ? payload : null
	catch
		return

/**
 * global
 *
 * Tracks open UIs for a user.
 */
/mob/var/list/tgui_open_uis = list()

/**
 * global
 *
 * Tracks open windows for a user.
 */
/client/var/list/tgui_windows = list()

/**
 * global
 *
 * TRUE if cache was reloaded by tgui dev server at least once.
 */
/client/var/tgui_cache_reloaded = FALSE

/**
 * public
 *
 * Called on a UI's object when the UI is closed, not to be confused with
 * client/verb/uiclose(), which closes the ui window
 *
 * ui - the closing /datum/tgui: in Logout user.client is already null, ui.window.client is not
 */
/datum/proc/ui_close(mob/user, datum/tgui/ui)
	SIGNAL_HANDLER

/**
 * verb
 *
 * Called by UIs when they are closed.
 * Must be a verb so winset() can call it.
 *
 * required uiref ref The UI that was closed.
 */
/client/verb/uiclose(window_id as text)
	// Name the verb, and hide it from the user panel.
	set name = "uiclose"
	set hidden = TRUE
	var/mob/user = src?.mob
	if(!user)
		return
	// Close all tgui datums based on window_id.
	SStgui.force_close_window(user, window_id)

/**
 * Middleware for /client/Topic.
 *
 * return bool If TRUE, prevents propagation of the topic call.
 */
/proc/tgui_Topic(href_list)
	// Skip non-tgui topics
	if(!href_list["tgui"])
		return FALSE
	if(!usr?.client || !tgui_message_valid(href_list))
		return TRUE
	var/client/user_client = usr.client
	if(!user_client.tgui_message_limiter)
		user_client.tgui_message_limiter = new
	if(!user_client.tgui_message_limiter.allow(href_list["type"]))
		return TRUE
	var/type = href_list["type"]
	var/log_handshake = CONFIG_GET(flag/emergency_tgui_logging) && TGUI_LOGGED_MESSAGE_TYPE(type)
	if(log_handshake)
		log_tgui(usr,
			"type=[type], window_id=[href_list["window_id"]], has_payload=[!isnull(href_list["payload"])]",
			context = "tgui_Topic/ingress")
	// Unconditionally collect tgui logs
	if(type == "log")
		var/context = href_list["window_id"]
		if (href_list["ns"])
			context += " ([href_list["ns"]])"
		log_tgui(usr, copytext(href_list["message"], 1, TGUI_LOG_MAX_LENGTH + 1),
			context = context)
	// Reload all tgui windows
	if(type == "cacheReloaded")
		if(!check_rights(R_ADMIN) || usr.client.tgui_cache_reloaded)
			return TRUE
		// Mark as reloaded
		usr.client.tgui_cache_reloaded = TRUE
		// Notify windows
		var/list/windows = usr.client.tgui_windows
		for(var/window_id in windows)
			var/datum/tgui_window/window = windows[window_id]
			if (window.status == TGUI_WINDOW_READY)
				window.on_message(type, null, href_list)
		return TRUE
	// Locate window
	var/window_id = href_list["window_id"]
	var/datum/tgui_window/window
	var/status_before
	if(window_id)
		window = usr.client.tgui_windows[window_id]
		if(window)
			status_before = window.status
	if(log_handshake)
		log_tgui(usr,
			"type=[type], window_id=[window_id], window_found=[!!window]",
			context = "tgui_Topic/route",
			window = window)
	if(window_id)
		if(!window)
			log_tgui(usr,
				"Error: Couldn't find the window datum, force closing.",
				context = window_id)
			SStgui.force_close_window(usr, window_id)
			return TRUE
	// Decode payload
	var/payload
	if(href_list["payload"])
		payload = tgui_decode_payload(href_list["payload"])
		if(!islist(payload))
			return TRUE
	// Pass message to window
	if(window)
		if(copytext(type, 1, 5) == "act/")
			if(user_client)
				user_client.last_activity = world.time
		window.on_message(type, payload, href_list)
	if(log_handshake && window)
		log_tgui(usr,
			"type=[type], window_id=[window_id], status_before=[status_before], status_after=[window.status]",
			context = "tgui_Topic/dispatched",
			window = window)
	return TRUE
