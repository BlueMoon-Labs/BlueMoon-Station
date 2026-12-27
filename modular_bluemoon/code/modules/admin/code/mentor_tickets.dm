GLOBAL_DATUM_INIT(mentor_tickets, /datum/mentor_ticket_manager, new)

/datum/mentor_ticket_manager
	var/list/active_tickets = list()
	var/list/closed_tickets = list()
	var/list/resolved_tickets = list()
	var/list/rated_pairs = list()
	var/list/pending_ratings = list()

/datum/mentor_ticket_manager/Destroy()
	pending_ratings.Cut()
	QDEL_LIST(active_tickets)
	QDEL_LIST(closed_tickets)
	QDEL_LIST(resolved_tickets)
	return ..()

/datum/mentor_ticket_manager/proc/ClientLogout(client/C)
	release_handler(C.ckey)
	for(var/datum/mentor_ticket/owned_ticket as anything in TicketsByCKey(C.ckey))
		if(owned_ticket.initiator == C)
			owned_ticket.initiator = null

/datum/mentor_ticket_manager/proc/release_handler(player_key)
	if(!player_key)
		return
	for(var/datum/mentor_ticket/ticket as anything in active_tickets)
		ticket.typing_mentors -= player_key
		if(ticket.handler == player_key)
			ticket.handler = null
			ticket.AddInteraction("<u>Обращение вернулось в очередь.</u>")

/datum/mentor_ticket_manager/proc/can_rate(datum/mentor_ticket/ticket, player_key)
	if(!ticket || ticket.state == MENTOR_TICKET_ACTIVE || ticket.initiator_ckey != player_key || !ticket.last_responder || ticket.last_responder == player_key || ticket.rated)
		return FALSE
	return !rated_pairs["[player_key]:[ticket.last_responder]"]

/datum/mentor_ticket_manager/proc/rate(datum/mentor_ticket/ticket, client/author, score)
	if(!author || !isnum(score) || score != round(score) || score < 1 || score > MENTOR_MAX_SCORE)
		return
	if(!can_rate(ticket, author.ckey) || !SSplayer_ranks.mentor_controller || IsAdminAdvancedProcCall())
		return
	var/player_key = ticket.last_responder
	ticket.rated = TRUE
	rated_pairs["[author.ckey]:[player_key]"] = TRUE
	var/list/pending = pending_ratings[author.ckey]
	for(var/datum/mentor_ticket/other as anything in pending)
		if(other.last_responder == player_key)
			pending -= other
	var/datum/player_rank_controller/mentor/controller = SSplayer_ranks.mentor_controller
	controller.totals[player_key] += score
	controller.counts[player_key]++
	controller.save_profile(player_key)
	to_chat(author, span_notice("Спасибо! Вы оценили помощь по обращению №[ticket.id] на [score] из [MENTOR_MAX_SCORE]."))

/datum/mentor_ticket_manager/proc/CKey2Ticket(ckey)
	for(var/I in active_tickets)
		var/datum/mentor_ticket/MT = I
		if(MT.initiator_ckey == ckey)
			return MT

/datum/mentor_ticket_manager/proc/TicketsByCKey(ckey)
	. = list()
	for(var/list/ticket_list as anything in list(active_tickets, closed_tickets, resolved_tickets))
		for(var/datum/mentor_ticket/ticket as anything in ticket_list)
			if(ticket.initiator_ckey == ckey)
				. += ticket

/datum/mentor_ticket_manager/proc/TicketByID(id)
	for(var/list/ticket_list as anything in list(active_tickets, closed_tickets, resolved_tickets))
		for(var/datum/mentor_ticket/ticket as anything in ticket_list)
			if(ticket.id == id)
				return ticket

/datum/mentor_ticket_manager/proc/ListInsert(datum/mentor_ticket/new_ticket)
	var/list/ticket_list
	switch(new_ticket.state)
		if(MENTOR_TICKET_ACTIVE)
			ticket_list = active_tickets
		if(MENTOR_TICKET_CLOSED)
			ticket_list = closed_tickets
		if(MENTOR_TICKET_RESOLVED)
			ticket_list = resolved_tickets
		else
			CRASH("Invalid mentor ticket state: [new_ticket.state]")
	var/num_closed = ticket_list.len
	if(num_closed)
		for(var/I in 1 to num_closed)
			var/datum/mentor_ticket/MT = ticket_list[I]
			if(MT.id > new_ticket.id)
				ticket_list.Insert(I, new_ticket)
				return
	ticket_list += new_ticket

/datum/mentor_ticket
	var/id
	var/name
	var/state = MENTOR_TICKET_ACTIVE

	var/opened_at
	var/closed_at
	var/close_reason

	var/client/initiator
	var/initiator_ckey
	var/initiator_key_name

	var/list/_interactions

	var/static/ticket_counter = 0
	var/answered = FALSE

	var/handler
	var/last_responder
	var/rated = FALSE
	var/list/typing_mentors
	var/initiator_typing_time
/datum/mentor_ticket/New(msg, client/C)
	msg = copytext_char(msg, 1, MAX_MESSAGE_LEN)
	if(!msg || !C || !C.mob)
		qdel(src)
		return

	if(GLOB.mentor_tickets?.CKey2Ticket(C.ckey))
		qdel(src)
		return

	id = ++ticket_counter
	opened_at = world.time

	name = length_char(msg) > 27 ? html_encode(copytext_char(msg, 1, 28)) + "..." : html_encode(msg)

	initiator = C
	initiator_ckey = initiator.ckey
	initiator_key_name = CONFIG_GET(flag/mentors_mobname_only) ? "Игрок" : key_name(initiator, FALSE, TRUE)

	_interactions = list()
	typing_mentors = list()

	GLOB.mentor_tickets.active_tickets += src
	MessageNoRecipient(msg)
	log_admin_private("Mentor Ticket #[id]: [key_name(initiator)]: [name]")

	if(!length(mentor_traffic_recipients() - C))
		to_chat(C, "<span class='notice'>Сейчас нет менторов и администраторов онлайн. Ваш вопрос сохранён и будет рассмотрен, как только кто-то из них появится.</span>")

/datum/mentor_ticket/Destroy()
	if(initiator_ckey && GLOB.mentor_tickets.pending_ratings[initiator_ckey])
		GLOB.mentor_tickets.pending_ratings[initiator_ckey] -= src
	initiator = null
	GLOB.mentor_tickets.active_tickets -= src
	GLOB.mentor_tickets.closed_tickets -= src
	GLOB.mentor_tickets.resolved_tickets -= src
	return ..()

/datum/mentor_ticket/proc/AddInteraction(formatted_message)
	_interactions += "[TIME_STAMP("hh:mm:ss", FALSE)]: [formatted_message]"
	for(var/datum/tgui/ui in SStgui.open_uis)
		if(istype(ui.src_object, /datum/mentor_ticket_panel) || istype(ui.src_object, /datum/player_ticket_panel))
			SStgui.update_uis(ui.src_object)

/datum/mentor_ticket/proc/LinkedReplyName(ref_src)
	if(!ref_src)
		ref_src = "[REF(src)]"
	var/link = CONFIG_GET(flag/mentors_mobname_only) && initiator?.mob ? REF(initiator.mob) : initiator_ckey
	return "<A HREF='?_src_=mentor;mentor_msg=[link];[MentorHrefToken(TRUE)]'>[initiator_key_name]</A>"

/datum/mentor_ticket/proc/TicketHref(msg, ref_src, action = "mentorticket")
	if(!ref_src)
		ref_src = "[REF(src)]"
	return "<A HREF='?_src_=holder;[HrefToken(TRUE)];mentorticket=[ref_src];mentorticket_action=[action]'>[msg]</A>"

/datum/mentor_ticket/proc/can_access(client/viewer)
	if(!viewer?.can_answer_mentor_tickets() || viewer.ckey == initiator_ckey)
		return FALSE
	if(check_rights_for(viewer, R_ADMIN))
		return TRUE
	return state == MENTOR_TICKET_ACTIVE && (!handler || handler == viewer.ckey)

/datum/mentor_ticket/proc/notify_rating()
	if(GLOB.mentor_tickets.can_rate(src, initiator_ckey))
		if(!GLOB.mentor_tickets.pending_ratings[initiator_ckey])
			GLOB.mentor_tickets.pending_ratings[initiator_ckey] = list()
		GLOB.mentor_tickets.pending_ratings[initiator_ckey] |= src
		to_chat(initiator, span_notice("Оцените помощь по обращению №[id] во вкладке «Менторы» в Mentorhelp."))

/datum/mentor_ticket/proc/MessageNoRecipient(msg)
	var/encoded_msg = html_encode(copytext_char(msg, 1, MAX_MESSAGE_LEN))
	AddInteraction("<font color='#a855f7'>Игрок: [encoded_msg]</font>")
	for(var/client/recipient in mentor_traffic_recipients())
		if(!can_access(recipient))
			continue
		if((!handler || recipient.ckey == handler) && (recipient.prefs?.mentor_toggles & SOUND_MENTORHELP))
			SEND_SOUND(recipient, sound('sound/effects/mentorhelp.ogg', volume = recipient.prefs.get_sound_volume("mentorhelp")))
		var/label = check_rights_for(recipient, R_ADMIN) ? LinkedReplyName() : "Игрок"
		to_chat(recipient, examine_block("<span class='mentornotice'>Обращение №[id] · [label]: [encoded_msg]</span>"))
	to_chat(initiator, "<span class='mentornotice'>Вопрос менторам: [encoded_msg]</span>")

/datum/mentor_ticket/proc/reply(client/sender, message)
	if(!can_access(sender) || !istext(message) || state != MENTOR_TICKET_ACTIVE || !initiator || sender != usr?.client)
		return
	message = trim(copytext_char(message, 1, MAX_MESSAGE_LEN))
	if(!message || GLOB.say_disabled || !sender.prefs || (sender.prefs.muted & MUTE_ADMINHELP))
		return
	if(jobban_isbanned(sender.mob, "ahelp") || !initiator || sender != usr?.client || !can_access(sender))
		return
	if(!handle_issue() || !initiator || !can_access(sender) || sender.ckey != handler || state != MENTOR_TICKET_ACTIVE)
		return
	if(GLOB.say_disabled || !sender.prefs || (sender.prefs.muted & MUTE_ADMINHELP))
		return
	last_responder = sender.ckey
	typing_mentors -= sender.ckey
	var/encoded = html_encode(message)
	log_mentor("#[id] [sender.ckey] -> [initiator_ckey]: [encoded]")
	if(!answered)
		answered = TRUE
		send2adminchat(initiator_ckey, "[key_name(initiator)] | Ответ на обращение менторам №[id]: [key_name(sender)]")
	AddInteraction("<font color='#a855f7'>Ментор: [encoded]</font>")
	to_chat(initiator, "<span class='mentornotice'><b>Ответ ментора №[id]:</b> [encoded]</span>")
	if(initiator?.prefs?.mentor_toggles & SOUND_MENTORHELP)
		SEND_SOUND(initiator, sound('sound/effects/mentorhelp.ogg', volume = initiator.prefs.get_sound_volume("mentorhelp")))

/datum/mentor_ticket/proc/Close()
	if(state != MENTOR_TICKET_ACTIVE)
		return
	RemoveActive()
	state = MENTOR_TICKET_CLOSED
	if(!close_reason)
		close_reason = "Закрыт"
	GLOB.mentor_tickets.ListInsert(src)
	notify_rating()
	to_chat(initiator, examine_block("<center><span class='mentornotice'>Ваш ментор-тикет был закрыт.</span></center>"))
	AddInteraction("<font color='#a855f7'><u>Закрыт</u> Ментор.</font>")
	var/msg = "Mentor ticket [TicketHref("#[id]")] closed by [key_name_admin(usr)]."
	message_admins(msg, islog = FALSE, prefix = "MENTOR")
	log_admin_private(msg)

/datum/mentor_ticket/proc/Resolve()
	if(state != MENTOR_TICKET_ACTIVE)
		return
	RemoveActive()
	state = MENTOR_TICKET_RESOLVED
	if(!close_reason)
		close_reason = "Решён"
	GLOB.mentor_tickets.ListInsert(src)
	notify_rating()

	AddInteraction("<font color='#4ade80'><u>Обращение решено.</u></font>")
	to_chat(initiator, examine_block("<center><span class='mentornotice'>Ваш ментор-тикет был решён.</span></center>"))
	var/msg = "Mentor ticket [TicketHref("#[id]")] resolved by [key_name_admin(usr)]."
	message_admins(msg, islog = FALSE, prefix = "MENTOR")
	log_admin_private(msg)

/datum/mentor_ticket/proc/handle_issue()
	if(!can_access(usr?.client) || state != MENTOR_TICKET_ACTIVE)
		return FALSE
	if(handler && handler == usr.ckey)
		return TRUE
	if(handler && handler != usr.ckey)
		var/previous_handler = handler
		var/response = tgui_alert(usr, "Тикет уже взят ментором [handler]. Взять всё равно?", "Тикет назначен", list("Да", "Нет"))
		if(response != "Да" || !can_access(usr?.client) || state != MENTOR_TICKET_ACTIVE || handler != previous_handler)
			return FALSE
	if(initiator)
		to_chat(initiator, "<span class='mentornotice'>Ваш ментор-тикет был взят. Пожалуйста, подождите.</span>")
	handler = "[usr.ckey]"
	AddInteraction("<u>Взят ментором</u>")
	var/msg = "Mentor ticket [TicketHref("#[id]")] taken by [key_name_admin(usr)]."
	message_admins(msg, islog = FALSE, prefix = "MENTOR")
	log_admin_private(msg)
	return TRUE

/datum/mentor_ticket/proc/Action(action)
	if(!can_access(usr?.client) || !check_rights(R_ADMIN))
		return
	switch(action)
		if("reply", "mentorticket")
			usr.client.cmd_mentor_pm(initiator || initiator_ckey)
		if("close")
			Close()
		if("resolve")
			Resolve()
		if("handle_issue")
			handle_issue()
		if("reopen")
			Reopen()

/datum/mentor_ticket/proc/RemoveActive()
	if(state != MENTOR_TICKET_ACTIVE)
		return
	closed_at = world.time
	GLOB.mentor_tickets.active_tickets -= src

/datum/mentor_ticket/proc/Reopen()
	if(state == MENTOR_TICKET_ACTIVE)
		to_chat(usr, "<span class='warning'>Этот тикет уже открыт.</span>")
		return
	if(GLOB.mentor_tickets.CKey2Ticket(initiator_ckey))
		to_chat(usr, "<span class='warning'>У этого пользователя уже есть открытый ментор-тикет.</span>")
		return
	GLOB.mentor_tickets.active_tickets += src
	GLOB.mentor_tickets.closed_tickets -= src
	GLOB.mentor_tickets.resolved_tickets -= src
	if(GLOB.mentor_tickets.pending_ratings[initiator_ckey])
		GLOB.mentor_tickets.pending_ratings[initiator_ckey] -= src
	state = MENTOR_TICKET_ACTIVE
	initiator = GLOB.directory[initiator_ckey]
	handler = null
	closed_at = null
	close_reason = null
	AddInteraction("<font color='#c084fc'><u>Переоткрыт ментором</u></font>")
	var/msg = "Mentor ticket [TicketHref("#[id]")] was reopened by [key_name_admin(usr)]."
	message_admins(msg, islog = FALSE, prefix = "MENTOR")
	log_admin_private(msg)
