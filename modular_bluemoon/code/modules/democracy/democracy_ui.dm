/**
 * TGUI frontends for democracy polls.
 *
 * Players get a window that can open automatically once per round.
 * Admins get a separate management panel with live results.
 */

GLOBAL_DATUM_INIT(democracy_admin_state, /datum/ui_state/democracy_admin_state, new)

/datum/ui_state/democracy_admin_state/can_use_topic(src_object, mob/user)
	if(check_rights_for(user.client, R_ADMIN|R_DEBUG))
		return UI_INTERACTIVE
	return UI_CLOSE

/datum/player_details
	/// Сохраняется при перезаходах и сбрасывается вместе с миром при смене раунда.
	var/democracy_panel_shown = FALSE

/client
	var/datum/democracy_panel/democracy_panel
	var/datum/democracy_admin_panel/democracy_admin_panel

/client/proc/get_democracy_panel()
	if(!democracy_panel)
		democracy_panel = new
	return democracy_panel

/client/proc/get_democracy_admin_panel()
	if(!democracy_admin_panel)
		democracy_admin_panel = new
	return democracy_admin_panel

/datum/democracy_window
	var/interface_name
	var/opening = FALSE

/datum/democracy_window/ui_interact(mob/user, datum/tgui/ui)
	if(!user?.client || opening)
		return FALSE
	if(SStgui.try_update_ui(user, src, ui))
		return TRUE
	// TGUI регистрирует окно после загрузки, поэтому до этого его нельзя найти через try_update_ui().
	var/datum/tgui/new_ui = new(user, src, interface_name)
	opening = TRUE
	try
		. = new_ui.open()
	catch(var/exception/error)
		opening = FALSE
		if(!QDELETED(new_ui))
			new_ui.close(can_be_suspended = FALSE)
		throw error
	opening = FALSE
	if(!.)
		qdel(new_ui)

/datum/democracy_panel
	parent_type = /datum/democracy_window
	interface_name = "Democracy"

/datum/democracy_panel/ui_state(mob/user)
	return GLOB.always_state

/datum/democracy_panel/ui_interact(mob/user, datum/tgui/ui)
	. = ..()
	var/datum/player_details/details = user?.client?.player_details
	if(. && details && !details.democracy_panel_shown && length(SSdemocracy.get_active_polls()))
		details.democracy_panel_shown = TRUE

/datum/democracy_panel/ui_data(mob/user)
	return SSdemocracy.player_ui_data(user)

/datum/democracy_panel/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	var/mob/user = ui.user
	if(!user?.client)
		return FALSE

	switch(action)
		if("vote")
			var/poll_id = text2num("[params["poll"]]")
			var/option = text2num("[params["option"]]")
			return SSdemocracy.submit_vote(user, poll_id, option)
		if("refresh")
			return TRUE

/datum/democracy_admin_panel
	parent_type = /datum/democracy_window
	interface_name = "DemocracyAdmin"
	var/message = ""
	var/message_type = "info"

/datum/democracy_admin_panel/ui_state(mob/user)
	return GLOB.democracy_admin_state

/datum/democracy_admin_panel/ui_data(mob/user)
	var/list/data = SSdemocracy.admin_ui_data(user)
	data["message"] = message
	data["message_type"] = message_type
	return data

/datum/democracy_admin_panel/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	var/mob/user = ui.user
	var/client/C = user?.client
	if(!C || !check_rights_for(C, R_ADMIN|R_DEBUG))
		return FALSE

	switch(action)
		if("create")
			var/list/result = SSdemocracy.create_poll(
				user,
				params["question"],
				params["options"],
				params["duration_type"],
				params["amount"],
				params["unit"],
			)
			message = result["message"]
			message_type = result["ok"] ? "good" : "bad"
			return TRUE

		if("close")
			var/datum/democracy_poll/poll = SSdemocracy.find_poll(text2num("[params["poll"]]"))
			if(!poll)
				message = "Голосование не найдено."
				message_type = "bad"
				return TRUE
			if(SSdemocracy.close_poll(poll, C.key, "закрыто администратором"))
				message = "Голосование завершено, результаты перенесены в архив."
				message_type = "good"
			else
				message = "Не удалось завершить голосование."
				message_type = "bad"
			return TRUE

		if("delete")
			var/datum/democracy_poll/poll = SSdemocracy.find_poll(text2num("[params["poll"]]"))
			if(!poll)
				message = "Голосование не найдено."
				message_type = "bad"
				return TRUE
			if(poll.status == DEMOCRACY_STATUS_ACTIVE)
				message = "Сначала завершите голосование, затем удалите его из архива."
				message_type = "bad"
				return TRUE
			SSdemocracy.delete_poll(poll, user)
			message = "Голосование удалено из архива."
			message_type = "good"
			return TRUE

		if("clear_message")
			message = ""
			return TRUE

		if("refresh")
			return TRUE

/mob/verb/democracy()
	set category = "OOC"
	set name = "Democracy"
	set desc = "Открыть активные демократические голосования."

	if(!client)
		return
	var/datum/democracy_panel/panel = client.get_democracy_panel()
	panel.ui_interact(src)

/client/proc/democracy_admin()
	set category = "Admin.Events"
	set name = "Democracy Panel"

	if(!check_rights(R_ADMIN|R_DEBUG))
		return

	var/datum/democracy_admin_panel/panel = get_democracy_admin_panel()
	panel.ui_interact(mob)
