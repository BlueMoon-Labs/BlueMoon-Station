/proc/mentor_pm_allowed(sender_is_mentor, recipient_is_mentor, recipient_dementored)
	return (sender_is_mentor || recipient_is_mentor) && !(recipient_is_mentor && recipient_dementored)

// Старые ссылки на ответ доступны администраторам только в рамках открытого обращения.
/client/proc/cmd_mentor_pm(whom, msg)
	if(!check_rights_for(src, R_ADMIN) || !can_answer_mentor_tickets())
		return
	var/client/recipient
	if(ismob(whom))
		var/mob/target = whom
		recipient = target.client
	else if(istext(whom))
		recipient = GLOB.directory[whom]
	else if(istype(whom, /client))
		recipient = whom
	if(!recipient)
		return
	var/datum/mentor_ticket/ticket = GLOB.mentor_tickets.CKey2Ticket(recipient.ckey)
	if(!ticket?.can_access(src))
		return
	if(!msg)
		msg = tgui_input_text(src, "Сообщение:", "Ответ на обращение №[ticket.id]")
	if(msg && recipient && check_rights_for(src, R_ADMIN) && ticket?.initiator == recipient)
		ticket.reply(src, msg)
