/datum/mentor_ticket_panel
	var/datum/mentor_ticket/selected_ticket
	var/selected_state = MENTOR_TICKET_ACTIVE

/datum/mentor_ticket_panel/Destroy(force, ...)
	selected_ticket = null
	SStgui.close_uis(src)
	return ..()

/datum/mentor_ticket_panel/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "MentorTicketPanel")
		ui.set_autoupdate(TRUE)
		ui.open()

/datum/mentor_ticket_panel/ui_state(mob/user)
	if(user?.client?.can_answer_mentor_tickets())
		return GLOB.always_state
	return GLOB.admin_state

/datum/mentor_ticket_panel/ui_data(mob/user)
	. = list("tickets" = list())
	var/client/viewer = user?.client
	if(!viewer?.can_answer_mentor_tickets())
		return
	.["ckey"] = viewer.ckey
	var/is_admin = check_rights_for(viewer, R_ADMIN)
	.["can_view_history"] = is_admin
	var/list/tickets_data = list()
	for(var/datum/mentor_ticket/ticket as anything in GLOB.mentor_tickets.active_tickets)
		if(ticket.can_access(viewer))
			tickets_data += list(serialize_ticket(ticket, is_admin))
	.["active_count"] = length(tickets_data)
	.["closed_count"] = 0
	.["resolved_count"] = 0
	if(is_admin)
		for(var/datum/mentor_ticket/ticket as anything in GLOB.mentor_tickets.closed_tickets)
			if(ticket.can_access(viewer))
				tickets_data += list(serialize_ticket(ticket, TRUE))
		.["closed_count"] = length(tickets_data) - .["active_count"]
		for(var/datum/mentor_ticket/ticket as anything in GLOB.mentor_tickets.resolved_tickets)
			if(ticket.can_access(viewer))
				tickets_data += list(serialize_ticket(ticket, TRUE))
		.["resolved_count"] = length(tickets_data) - .["active_count"] - .["closed_count"]
	.["tickets"] = tickets_data
	if(selected_ticket?.can_access(viewer))
		.["selected_ticket_ref"] = REF(selected_ticket)
	.["selected_state"] = selected_state
	.["time"] = world.time

/datum/mentor_ticket_panel/proc/serialize_ticket(datum/mentor_ticket/MT, is_admin)
	. = list()
	.["ref"] = REF(MT)
	.["id"] = MT.id
	.["name"] = MT.name
	.["state"] = MT.state
	.["opened_at"] = MT.opened_at
	.["closed_at"] = MT.closed_at
	.["opened_at_text"] = GAMETIMESTAMP("hh:mm:ss", MT.opened_at)
	.["opened_ago_text"] = DisplayTimeText(world.time - MT.opened_at)
	.["closed_at_text"] = MT.closed_at ? GAMETIMESTAMP("hh:mm:ss", MT.closed_at) : null
	.["closed_ago_text"] = MT.closed_at ? DisplayTimeText(world.time - MT.closed_at) : null
	.["close_reason"] = MT.close_reason
	.["initiator_ckey"] = is_admin ? MT.initiator_ckey : null
	.["initiator_key_name"] = is_admin ? MT.initiator_key_name : "Игрок"
	.["can_finish"] = is_admin || (MT.handler && MT.last_responder == MT.handler)
	.["has_initiator"] = !isnull(MT.initiator)
	.["handler"] = MT.handler
	var/list/typing = list()
	for(var/typing_ckey in MT.typing_mentors)
		if(world.time - MT.typing_mentors[typing_ckey] < 5 SECONDS)
			typing += is_admin ? typing_ckey : "Ментор"
		else
			MT.typing_mentors -= typing_ckey
	.["typing_admins"] = typing
	.["initiator_typing"] = (MT.initiator_typing_time != null && world.time - MT.initiator_typing_time < 5 SECONDS)
	.["interactions"] = MT._interactions.Copy()

/datum/mentor_ticket_panel/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	var/client/viewer = usr?.client
	if(!viewer?.can_answer_mentor_tickets())
		return
	if(action == "refresh")
		return TRUE
	if(action == "select_ticket")
		var/ref = params["ref"]
		if(!istext(ref))
			return
		var/datum/mentor_ticket/ticket = locate(ref)
		selected_ticket = istype(ticket) && ticket.can_access(viewer) ? ticket : null
		return TRUE
	if(!selected_ticket?.can_access(viewer) || params["ref"] != REF(selected_ticket))
		return TRUE
	if(action in list("close", "resolve"))
		if(!check_rights_for(viewer, R_ADMIN) && selected_ticket.last_responder != viewer.ckey)
			return TRUE
	switch(action)
		if("send_reply")
			if(!selected_ticket || selected_ticket.state != MENTOR_TICKET_ACTIVE)
				return TRUE
			var/message = params["message"]
			if(!istext(message))
				return TRUE
			message = trim(message)
			if(!message)
				return TRUE
			message = copytext_char(message, 1, MAX_MESSAGE_LEN)
			selected_ticket.reply(viewer, message)
			. = TRUE

		if("reopen")
			if(!selected_ticket || selected_ticket.state == MENTOR_TICKET_ACTIVE)
				return TRUE
			selected_ticket.Reopen()
			. = TRUE

		if("close")
			if(!selected_ticket || selected_ticket.state != MENTOR_TICKET_ACTIVE)
				return TRUE
			selected_ticket.Close()
			. = TRUE

		if("resolve")
			if(!selected_ticket || selected_ticket.state != MENTOR_TICKET_ACTIVE)
				return TRUE
			selected_ticket.Resolve()
			. = TRUE

		if("handle_issue")
			if(!check_rights_for(viewer, R_ADMIN) || selected_ticket.state != MENTOR_TICKET_ACTIVE)
				return TRUE
			selected_ticket.handle_issue()
			. = TRUE

		if("typing_start")
			if(!selected_ticket || selected_ticket.state != MENTOR_TICKET_ACTIVE)
				return TRUE
			selected_ticket.typing_mentors[usr.ckey] = world.time
			. = TRUE

		if("typing_stop")
			if(!selected_ticket)
				return TRUE
			selected_ticket.typing_mentors -= usr.ckey
			. = TRUE

	SStgui.update_uis(src)
