/datum/player_ticket_panel
	/// Вкладка, с которой открывается окно: "admin" или "mentor".
	var/initial_tab = "admin"

/datum/player_ticket_panel/New(client/owner, initial_tab)
	. = ..()
	if(initial_tab)
		src.initial_tab = initial_tab

/datum/player_ticket_panel/Destroy(force, ...)
	SStgui.close_uis(src)
	return ..()

/datum/player_ticket_panel/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "PlayerTicketPanel")
		ui.set_autoupdate(TRUE)
		ui.open()

/datum/player_ticket_panel/ui_state(mob/user)
	return GLOB.always_state

/datum/player_ticket_panel/ui_static_data(mob/user)
	return list("initial_tab" = initial_tab)

/datum/player_ticket_panel/ui_data(mob/user)
	. = list()

	var/datum/admin_help/AH = GLOB.ahelp_tickets.CKey2ActiveTicket(user.ckey)
	.["has_ticket"] = !isnull(AH)
	if(AH)
		.["ticket"] = serialize_ticket(AH, user)

	var/datum/mentor_ticket/MT = GLOB.mentor_tickets?.CKey2Ticket(user.ckey)
	.["has_mentor_ticket"] = !isnull(MT)
	if(MT)
		.["mentor_ticket"] = serialize_mentor_ticket(MT, user)
		.["can_finish_mentor_ticket"] = !!MT.last_responder
	var/datum/player_rank_controller/mentor/controller = SSplayer_ranks.mentor_controller
	if(!controller || !user.ckey)
		return
	.["mentor_rating"] = controller.rating_text(user.ckey)
	.["mentor_blocked"] = !!controller.blocked[user.ckey]
	.["mentoring"] = !!user.client?.can_answer_mentor_tickets()
	var/list/pending = list()
	for(var/datum/mentor_ticket/ticket as anything in GLOB.mentor_tickets.pending_ratings[user.ckey])
		if(GLOB.mentor_tickets.can_rate(ticket, user.ckey))
			pending += list(list("id" = ticket.id, "question" = ticket.name))
	.["pending_ratings"] = pending

/datum/player_ticket_panel/proc/serialize_ticket(datum/admin_help/AH, mob/user)
	. = list()
	.["ref"] = REF(AH)
	.["id"] = AH.id
	.["name"] = AH.name
	.["state"] = AH.state
	.["opened_at"] = AH.opened_at
	.["opened_at_text"] = GAMETIMESTAMP("hh:mm:ss", AH.opened_at)
	.["opened_ago_text"] = DisplayTimeText(world.time - AH.opened_at)
	.["close_reason"] = AH.close_reason
	.["initiator_ckey"] = AH.initiator_ckey
	.["handler"] = AH.handler
	.["initiator_typing"] = (AH.initiator_typing_time != null && world.time - AH.initiator_typing_time < 5 SECONDS)
	if(!.["initiator_typing"] && AH.initiator_ckey)
		var/client/C = GLOB.directory[AH.initiator_ckey]
		if(C?.reply_modal_open)
			.["initiator_typing"] = TRUE
	var/list/typing = list()
	for(var/typing_ckey in AH.typing_admins)
		if(world.time - AH.typing_admins[typing_ckey] < 5 SECONDS)
			typing += get_admin_nickname(typing_ckey)
		else
			var/client/C = GLOB.directory[typing_ckey]
			if(C?.reply_modal_open)
				typing += get_admin_nickname(typing_ckey)
			else
				AH.typing_admins -= typing_ckey
	.["typing_admins"] = typing
	.["interactions"] = anonymize_interactions(AH._interactions)

/datum/player_ticket_panel/proc/anonymize_interactions(list/interactions)
	var/list/ckey_map = list()
	var/next_id = 0
	. = list()

	for(var/text in interactions)
		// Процедура замены сикея на так называемого админ_1
		var/regex/bold_rgx = regex("<b>(\\w+)</b>", "g")
		while(bold_rgx.Find(text))
			var/content = bold_rgx.group[1]
			if(!findtext(content, " ") && !findtext(content, "(") && !findtext(content, "&"))
				if(!ckey_map[content])
					var/nickname
					var/client/C = GLOB.directory[content]
					if(C?.prefs?.ticket_nickname)
						nickname = C.prefs.ticket_nickname
					if(nickname)
						ckey_map[content] = nickname
					else
						next_id++
						ckey_map[content] = "админ_[next_id]"

		// Реплейс
		for(var/ckey in ckey_map)
			text = replacetext(text, "<b>[ckey]</b>", "<b>[ckey_map[ckey]]</b>")

		// Убираем
		var/regex/end_u_rgx = regex("(&lt;/u&gt;|</u>) \\w+", "g")
		text = end_u_rgx.Replace(text, "$1")

		. += text

/datum/player_ticket_panel/proc/get_admin_nickname(ckey) // Так называемая система ников Педаль с огромными сиськами
	var/client/C = GLOB.directory[ckey]
	if(C?.prefs?.ticket_nickname && length(C.prefs.ticket_nickname))
		return C.prefs.ticket_nickname
	return "админ"

/datum/player_ticket_panel/proc/serialize_mentor_ticket(datum/mentor_ticket/MT, mob/user)
	. = list()
	.["ref"] = REF(MT)
	.["id"] = MT.id
	.["name"] = MT.name
	.["state"] = MT.state
	.["opened_at_text"] = GAMETIMESTAMP("hh:mm:ss", MT.opened_at)
	.["opened_ago_text"] = DisplayTimeText(world.time - MT.opened_at)
	.["close_reason"] = MT.close_reason
	.["initiator_ckey"] = MT.initiator_ckey
	.["handler"] = MT.handler ? "Ментор" : null
	.["initiator_typing"] = (MT.initiator_typing_time != null && world.time - MT.initiator_typing_time < 5 SECONDS)
	if(!.["initiator_typing"] && MT.initiator_ckey)
		var/client/C = GLOB.directory[MT.initiator_ckey]
		if(C?.reply_modal_open)
			.["initiator_typing"] = TRUE
	var/list/typing = list()
	for(var/typing_ckey in MT.typing_mentors)
		if(world.time - MT.typing_mentors[typing_ckey] < 5 SECONDS)
			typing += "Ментор"
		else
			var/client/C = GLOB.directory[typing_ckey]
			if(C?.reply_modal_open)
				typing += "Ментор"
			else
				MT.typing_mentors -= typing_ckey
	.["typing_admins"] = typing
	.["interactions"] = MT._interactions.Copy()

/datum/player_ticket_panel/proc/can_send_ticket_message(mob/user, mentor_ticket)
	var/client/sender = user?.client
	if(!sender?.prefs)
		return FALSE
	if(GLOB.say_disabled)
		to_chat(user, "<span class='danger'>Речь отключена администратором.</span>")
		return FALSE
	if(sender.prefs.muted & MUTE_ADMINHELP)
		to_chat(user, "<span class='danger'>Ошибка: Вы не можете отправлять сообщения в тикеты (мут).</span>")
		return FALSE
	if((mentor_ticket || !sender.holder) && jobban_isbanned(user, "ahelp"))
		to_chat(user, "<span class='danger'>Вам запрещено использовать ахелп.</span>")
		return FALSE
	// A database lookup may have slept while the session or mute state changed.
	return !QDELETED(user) && user.client == sender && sender.prefs && !GLOB.say_disabled && !(sender.prefs.muted & MUTE_ADMINHELP)

/datum/player_ticket_panel/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	switch(action)
		if("start_mentoring")
			if(SSplayer_ranks.mentor_controller && !usr.client.can_answer_mentor_tickets())
				usr.client.cmd_mentor_rementor()
			return TRUE
		if("stop_mentoring")
			usr.client.cmd_mentor_dementor()
			return TRUE
		if("mentor_queue")
			usr.client.open_mentor_ticket_panel()
			return TRUE
		if("finish_mentor_ticket")
			var/datum/mentor_ticket/ticket = GLOB.mentor_tickets.CKey2Ticket(usr.ckey)
			if(ticket?.last_responder && ticket.id == params["id"])
				ticket.Resolve()
			return TRUE
		if("rate_mentor")
			if(isnum(params["id"]))
				GLOB.mentor_tickets.rate(GLOB.mentor_tickets.TicketByID(params["id"]), usr.client, params["score"])
			return TRUE
		if("create_ticket")
			var/message = params["message"]
			var/type = params["type"]
			if(!istext(message) || !istext(type))
				return TRUE
			message = trim(message)
			if(!message)
				return TRUE
			if(!can_send_ticket_message(usr, type == "mentor"))
				return TRUE
			if(type == "mentor")
				if(GLOB.mentor_tickets?.CKey2Ticket(usr.client.ckey))
					to_chat(usr, "<span class='warning'>У вас уже есть открытый ментор-тикет.</span>")
					return TRUE
				new /datum/mentor_ticket(message, usr.client)
			else
				if(GLOB.ahelp_tickets.CKey2ActiveTicket(usr.client.ckey))
					to_chat(usr, "<span class='warning'>У вас уже есть открытый тикет.</span>")
					return TRUE
				new /datum/admin_help(message, usr.client, FALSE)
			. = TRUE

		if("send_message")
			var/message = params["message"]
			var/ref = params["ref"]
			var/type = params["type"]
			if(!istext(message) || !istext(ref))
				return TRUE
			message = trim(message)
			if(!message)
				return TRUE
			if(!can_send_ticket_message(usr, type == "mentor"))
				return TRUE
			if(type == "mentor")
				var/datum/mentor_ticket/MT = locate(ref)
				if(MT && MT.state == MENTOR_TICKET_ACTIVE && MT.initiator_ckey == usr.client.ckey)
					MT.MessageNoRecipient(message)
			else
				var/datum/admin_help/AH = locate(ref)
				if(AH && AH.state == AHELP_ACTIVE && AH.initiator_ckey == usr.client.ckey)
					AH.MessageNoRecipient(message)
			. = TRUE

		if("typing_start")
			var/ref = params["ref"]
			var/type = params["type"]
			if(type == "mentor")
				var/datum/mentor_ticket/MT = locate(ref)
				if(MT && MT.initiator_ckey == usr.client.ckey)
					MT.initiator_typing_time = world.time
			else
				var/datum/admin_help/AH = locate(ref)
				if(AH && AH.initiator_ckey == usr.client.ckey)
					AH.initiator_typing_time = world.time
			. = TRUE

		if("typing_stop")
			var/ref = params["ref"]
			var/type = params["type"]
			if(type == "mentor")
				var/datum/mentor_ticket/MT = locate(ref)
				if(MT && MT.initiator_ckey == usr.client.ckey)
					MT.initiator_typing_time = null
			else
				var/datum/admin_help/AH = locate(ref)
				if(AH && AH.initiator_ckey == usr.client.ckey)
					AH.initiator_typing_time = null
			. = TRUE

		if("refresh")
			. = TRUE

	SStgui.update_uis(src)
