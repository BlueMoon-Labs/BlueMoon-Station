/client/proc/cmd_mentor_dementor()
	set category = "Mentor"
	set name = "Dementor"
	if(!can_answer_mentor_tickets())
		return
	// Флаг, а не только выход из GLOB.mentors: админы получают менторский
	// трафик через GLOB.admins, и без флага Dementor для них не работал.
	dementored = TRUE
	remove_mentor_verbs()
	if (/client/proc/mentor_unfollow in verbs)
		mentor_unfollow()
	GLOB.mentors -= src
	GLOB.mentor_tickets.release_handler(ckey)
	add_verb(src, /client/proc/cmd_mentor_rementor)
	to_chat(src, "<span class='mentornotice'>Вы больше не получаете менторские уведомления. Верните их вербом Rementor.</span>", confidential = TRUE)

/client/proc/cmd_mentor_rementor()
	set category = "Mentor"
	set name = "Rementor"
	if(!ckey || !SSplayer_ranks.mentor_controller || SSplayer_ranks.mentor_controller.blocked[ckey])
		to_chat(src, span_warning("Администрация запретила вам принимать обращения."))
		return
	dementored = FALSE
	if(is_mentor())
		add_mentor_verbs()
	else
		add_verb(src, list(/client/proc/cmd_mentor_dementor, /client/proc/open_mentor_ticket_panel))
		GLOB.mentors |= src
	remove_verb(src, /client/proc/cmd_mentor_rementor)
	to_chat(src, "<span class='mentornotice'>Менторские уведомления снова включены.</span>", confidential = TRUE)
