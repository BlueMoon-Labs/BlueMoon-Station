//shows a list of clients we could send PMs to, then forwards our choice to cmd_Mentor_pm
/client/proc/cmd_mentor_pm_panel()
	set category = "Mentor"
	set name = "Mentor PM"
	if(!is_mentor())
		to_chat(src, "<span class='danger'>Error: Mentor-PM-Panel: Only Mentors and Admins may use this command.</span>")
		return
	var/list/client/targets[0]
	for(var/client/T)
		targets["[T]"] = T

	var/list/sorted = sort_list(targets)
	var/target = tgui_input_list(src, "Кому отправить сообщение?", "Сообщение наставнику", sorted, null)
	cmd_mentor_pm(targets[target],null)
	SSblackbox.record_feedback("tally", "Mentor_verb", 1, "APM") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!


//takes input from cmd_mentor_pm_context, cmd_Mentor_pm_panel or /client/Topic and sends them a PM.
/// At least one party must be a mentor; mentors can opt out of incoming mentor PMs.
/proc/mentor_pm_allowed(sender_is_mentor, recipient_is_mentor, recipient_dementored)
	return (sender_is_mentor || recipient_is_mentor) && !(recipient_is_mentor && recipient_dementored)

//Fetching a message if needed. src is the sender and C is the target client
/client/proc/cmd_mentor_pm(whom, msg)
	var/client/C
	if(ismob(whom))
		var/mob/M = whom
		C = M.client
	else if(istext(whom))
		C = GLOB.directory[whom]
	else if(istype(whom,/client))
		C = whom
	if(!C)
		if(is_mentor())	to_chat(src, "<span class='danger'>Error: Mentor-PM: Client not found.</span>")
		else		mentorhelp(msg)	//Mentor we are replying to left. Mentorhelp instead(check below)
		return

	if(!mentor_pm_allowed(is_mentor(), C.is_mentor(), C.dementored))
		to_chat(src, span_warning("Получатель недоступен для менторских сообщений. Сообщение не отправлено."))
		return
	if(is_mentor(whom))
		to_chat(mentor_traffic_recipients(), "<span class='mentornotice'><font color='purple'>[src] has started replying to [whom]'s mhelp.</font></span>")

	//get message text, limit it's length.and clean/escape html
	if(!msg)
		msg = tgui_input_text(src, "Сообщение:", "Личное сообщение", trim_input = FALSE)

		if(!msg)
			if (is_mentor(whom))
				to_chat(mentor_traffic_recipients(), "<span class='mentornotice'><span class='purple'>[src] has stopped their reply to [whom]'s mhelp.</span></span>")
			return

		if(!C)
			if(is_mentor())
				to_chat(src, "<span class='danger'>Error: Mentor-PM: Client not found.</span>")
				return
			else
				mentorhelp(msg)	//Mentor we are replying to has vanished, Mentorhelp instead (how the fuck does this work?let's hope it works,shrug)
				return

	// The input can sleep while either party loses staff access or opts out.
	if(!mentor_pm_allowed(is_mentor(), C.is_mentor(), C.dementored))
		to_chat(src, span_warning("Получатель недоступен для менторских сообщений. Сообщение не отправлено."))
		return

	msg = sanitize(copytext_char(msg, 1, MAX_MESSAGE_LEN))
	if(!msg)
		if (is_mentor(whom))
			to_chat(mentor_traffic_recipients(), "<span class='mentornotice'><span class='purple'>[src] has stopped their reply to [whom]'s mhelp.</span></span>")
		return
	log_mentor("Mentor PM: [key_name(src)]->[key_name(C)]: [msg]")

	// Это либо гиперкостыль вселенских масштабов либо просто стандартная логика, на решение вопроса с админами-менторами у меня ушли сутки :(
	var/datum/mentor_ticket/related_ticket
	related_ticket = GLOB.mentor_tickets?.CKey2Ticket(C.ckey)
	if(!related_ticket)
		related_ticket = GLOB.mentor_tickets?.CKey2Ticket(src.ckey)
	if(related_ticket)
		related_ticket.AddInteraction("<font color='#a855f7'><b>[is_mentor() ? "Ментор" : related_ticket.initiator_key_name]</b>: [html_encode(msg)]</font>")

	msg = emoji_parse(msg)
	if(C.prefs?.mentor_toggles & SOUND_MENTORHELP)
		var/mentor_vol = C.prefs?.get_sound_volume("mentorhelp")
		SEND_SOUND(C, sound('sound/effects/mentorhelp.ogg', volume = mentor_vol))
	if(C.is_mentor())
		if(is_mentor()) //both are mentors
			to_chat(C, "<span class='mentornotice'><span class='purple'>Ментор PM от <b>[key_name_mentor(src, C, TRUE, TRUE)]</b>: [msg]</span></span>")
			to_chat(src, "<span class='mentornotice'><span class='blue'>Ментор PM для <b>[key_name_mentor(C, C, TRUE, TRUE)]</b>: [msg]</span></span>")

		else		//recipient is a mentor but sender is not
			to_chat(C, "<span class='mentornotice'><span class='purple'>Ответ PM от <b>[key_name_mentor(src, C, TRUE, TRUE)]</b>: [msg]</span></span>")
			to_chat(src, "<span class='mentornotice'><span class='pink'>Ментор PM для <b>Ментор</b>: [msg]</span></span>")

	else
		if(is_mentor())	//sender is a mentor but recipient is not.
			to_chat(C, "<span class='mentornotice'><span class='purple'>Ментор PM от <b>Ментор</b>: [msg]</span></span>")
			to_chat(src, "<span class='mentornotice'><span class='pink'>Ментор PM для <b>[key_name_mentor(C, C, TRUE, TRUE)]</b>: [msg]</span></span>")

	//we don't use message_Mentors here because the sender/receiver might get it too
	for(var/client/X in mentor_traffic_recipients())
		if(X.key!=key && X.key!=C.key)	//check client/X is an Mentor and isn't the sender or recipient
			var/show_char = !X.holder
			to_chat(X, "<span class='mentornotice'><B><span class='pink'>Mentor PM: [key_name_mentor(src, X, FALSE, show_char)]-&gt;[key_name_mentor(C, X, FALSE, show_char)]:</span></B> <span class='blue'>[msg]</span></span>") //inform X
