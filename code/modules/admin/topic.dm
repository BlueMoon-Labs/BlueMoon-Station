/datum/admins/proc/CheckAdminHref(href, href_list)
	var/auth = href_list["admin_token"]
	if(auth && (auth == href_token || auth == GLOB.href_token))
		return TRUE
	var/msg = !auth ? "no" : "a bad"
	message_admins("[key_name_admin(usr)] clicked an href with [msg] authorization key!")
	log_admin_private("[key_name(usr)] clicked an href with [msg] authorization key!")
	if(CONFIG_GET(flag/debug_admin_hrefs))
		log_world("UAH: Rejected admin href from [key_name(usr)] ([length(href)] bytes, [msg] authorization key).")
	return FALSE

/// Keep a transformation dialog bound to its original body and occupant, including disconnects.
/proc/admin_transform_target_current(mob/target, list/expected)
	if(QDELETED(target) || !islist(expected) || expected["target"] != target)
		return FALSE
	var/datum/mind/expected_mind = expected["mind"]
	if(expected["has_mind"] && QDELETED(expected_mind))
		return FALSE
	if(expected["has_client"] && !expected["client"])
		return FALSE
	return target.mind == expected_mind && target.client == expected["client"] && target.ckey == expected["ckey"]

/datum/admins/Topic(href, href_list)
	..()

	if(usr.client != src.owner || !check_rights(0))
		message_admins("[usr.key] has attempted to override the admin panel!")
		log_admin("[key_name(usr)] tried to use the admin panel without authorization.")
		return

	if(!CheckAdminHref(href, href_list))
		return
	var/client/action_client = owner

	if(href_list["makementor"])
		makeMentor(href_list["makementor"])
	else if(href_list["removementor"])
		removeMentor(href_list["removementor"])

	if(href_list["ahelp"])
		if(!check_rights(R_ADMIN, TRUE))
			return

		var/ahelp_ref = href_list["ahelp"]
		var/datum/admin_help/AH = locate(ahelp_ref)
		if(AH)
			// ahelp_silent=1 means "this came from a quick action button (statbrowser ticket card),
			// don't pop the full ticket window over it" — see /datum/admin_help/proc/Action.
			AH.Action(href_list["ahelp_action"], silent_panel = !!href_list["ahelp_silent"])
		else
			to_chat(usr, "Ticket [ahelp_ref] has been deleted!")

	else if(href_list["mentorticket"])
		var/mentorticket_ref = href_list["mentorticket"]
		var/datum/mentor_ticket/MT = locate(mentorticket_ref)
		if(MT)
			MT.Action(href_list["mentorticket_action"])
		else
			to_chat(usr, "Mentor ticket [mentorticket_ref] has been deleted!")

	else if(href_list["ahelp_tickets"])
		GLOB.ahelp_tickets.BrowseTickets(text2num(href_list["ahelp_tickets"]))

	else if(href_list["stickyban"])
		stickyban(href_list["stickyban"],href_list)

	else if(href_list["getplaytimewindow"])
		if(!check_rights(R_ADMIN))
			return
		var/mob/M = locate(href_list["getplaytimewindow"]) in GLOB.mob_list
		if(!M)
			to_chat(usr, "<span class='danger'>ERROR: Mob not found.</span>")
			return
		cmd_show_exp_panel(M.client)

	else if(href_list["makeAntag"])
		if(!check_rights(R_ADMIN))
			return
		if (!SSticker.mode)
			to_chat(usr, "<span class='danger'>Not until the round starts!</span>")
			return
		switch(href_list["makeAntag"])
			if("traitors")
				if(src.makeTraitors())
					message_admins("[key_name_admin(usr)] created a traitor.")
					log_admin("[key_name(usr)] created a traitor.")
				else
					message_admins("[key_name_admin(usr)] tried to create a traitor. Unfortunately, there were no candidates available.")
					log_admin("[key_name(usr)] failed to create a traitor.")
			if("heretics")
				if(src.makeHeretics())
					message_admins("[key_name_admin(usr)] created a heretic.")
					log_admin("[key_name(usr)] created a heretic.")
				else
					message_admins("[key_name_admin(usr)] tried to create a heretic. Unfortunately, there were no candidates available.")
					log_admin("[key_name(usr)] failed to create a heretic.")
			if("changelings")
				if(src.makeChangelings())
					message_admins("[key_name(usr)] created a changeling.")
					log_admin("[key_name(usr)] created a changeling.")
				else
					message_admins("[key_name_admin(usr)] tried to create a changeling. Unfortunately, there were no candidates available.")
					log_admin("[key_name(usr)] failed to create a changeling.")
			// BLUEMOON ADD START
			if("bloodsucker")
				if(src.makeBloodsucker())
					message_admins("[key_name_admin(usr)] created a bloodsucker.")
					log_admin("[key_name(usr)] created a bloodsucker.")
				else
					message_admins("[key_name_admin(usr)] tried to create a bloodsucker. Unfortunately, there were no candidates available.")
					log_admin("[key_name(usr)] failed to create a bloodsucker.")
			// BLUEMOON ADD END
			if("revs")
				if(src.makeRevs())
					message_admins("[key_name(usr)] created a revolution head.")
					log_admin("[key_name(usr)] created a revolution head.")
				else
					message_admins("[key_name_admin(usr)] tried to creat a revolution head. Unfortunately, there were no candidates available.")
					log_admin("[key_name(usr)] failed to create a revolution head.")
			if("cult")
				if(src.makeCult())
					message_admins("[key_name(usr)] created a Nar'Sie cultist.")
					log_admin("[key_name(usr)] started a Nar'Sie cultist.")
				else
					message_admins("[key_name_admin(usr)] tried to creat a Nar'Sie cultist. Unfortunately, there were no candidates available.")
					log_admin("[key_name(usr)] failed to create a Nar'Sie cultist.")
			if("wizard")
				message_admins("[key_name(usr)] is creating a wizard...")
				if(src.makeWizard())
					message_admins("[key_name(usr)] created a wizard.")
					log_admin("[key_name(usr)] created a wizard.")
				else
					message_admins("[key_name_admin(usr)] tried to create a wizard. Unfortunately, there were no candidates available.")
					log_admin("[key_name(usr)] failed to create a wizard.")
			if("nukeops")
				message_admins("[key_name(usr)] is creating a nuke team...")
				if(src.makeNukeTeam())
					message_admins("[key_name(usr)] created a nuke team.")
					log_admin("[key_name(usr)] created a nuke team.")
				else
					message_admins("[key_name_admin(usr)] tried to create a nuke team. Unfortunately, there were not enough candidates available.")
					log_admin("[key_name(usr)] failed to create a nuke team.")
			if("syndicate_ops")
				message_admins("[key_name(usr)] is creating a syndicate team...")
				if(src.makeSyndicateTeam())
					message_admins("[key_name(usr)] created a syndicate team.")
					log_admin("[key_name(usr)] created a syndicate team.")
				else
					message_admins("[key_name_admin(usr)] tried to create a syndicate team. Unfortunately, there were not enough candidates available.")
					log_admin("[key_name(usr)] failed to create a syndicate team.")
			if("slaver")
				message_admins("[key_name(usr)] is creating a slaver trader crew...")
				if(src.makeSlaverTeam())
					message_admins("[key_name(usr)] created a slave trader crew.")
					log_admin("[key_name(usr)] created a slave trader crew.")
				else
					message_admins("[key_name_admin(usr)] tried to create a slave trader crew. Unfortunately, there were not enough candidates available.")
					log_admin("[key_name(usr)] failed to create a slave trader crew.")
			if("ninja")
				message_admins("[key_name(usr)] spawned a ninja.")
				log_admin("[key_name(usr)] spawned a ninja.")
				src.makeSpaceNinja()
			if("aliens")
				message_admins("[key_name(usr)] started an alien infestation.")
				log_admin("[key_name(usr)] started an alien infestation.")
				src.makeAliens()
			if("deathsquad")
				message_admins("[key_name(usr)] is creating a death squad...")
				if(src.makeDeathsquad())
					message_admins("[key_name(usr)] created a death squad.")
					log_admin("[key_name(usr)] created a death squad.")
				else
					message_admins("[key_name_admin(usr)] tried to create a death squad. Unfortunately, there were not enough candidates available.")
					log_admin("[key_name(usr)] failed to create a death squad.")
			if("blob")
				var/strength = tgui_input_number(usr, "Задайте скорость получения ресурсов блобом.", "Скорость получения ресурсов", 1)
				if(!strength)
					return
				message_admins("[key_name(usr)] spawned a blob with base resource gain [strength].")
				log_admin("[key_name(usr)] spawned a blob with base resource gain [strength].")
				new/datum/round_event/ghost_role/blob(TRUE, strength)
			if("centcom")
				message_admins("[key_name(usr)] is creating a CentCom response team...")
				if(src.makeEmergencyresponseteam())
					message_admins("[key_name(usr)] created a CentCom response team.")
					log_admin("[key_name(usr)] created a CentCom response team.")
				else
					message_admins("[key_name_admin(usr)] tried to create a CentCom response team. Unfortunately, there were not enough candidates available.")
					log_admin("[key_name(usr)] failed to create a CentCom response team.")
			if("abductors")
				message_admins("[key_name(usr)] is creating an abductor team...")
				if(src.makeAbductorTeam())
					message_admins("[key_name(usr)] created an abductor team.")
					log_admin("[key_name(usr)] created an abductor team.")
				else
					message_admins("[key_name_admin(usr)] tried to create an abductor team. Unfortunatly there were not enough candidates available.")
					log_admin("[key_name(usr)] failed to create an abductor team.")
			if("clockcult")
				if(src.makeClockCult())
					message_admins("[key_name(usr)] created a Clockwork cultist.")
					log_admin("[key_name(usr)] started a Clockwork cultist.")
				else
					message_admins("[key_name_admin(usr)] tried to start a Clockwork cultist. Unfortunately, there were no candidates available.")
					log_admin("[key_name(usr)] failed to start a Clockwork cultist.")
			if("revenant")
				if(src.makeRevenant())
					message_admins("[key_name(usr)] created a revenant.")
					log_admin("[key_name(usr)] created a revenant.")
				else
					message_admins("[key_name_admin(usr)] tried to create a revenant. Unfortunately, there were no candidates available.")
					log_admin("[key_name(usr)] failed to create a revenant.")
			if("massshooter")
				var/mob/mob_for_role
				if(tgui_alert(usr, "Вы уверены, что собираетесь создать мажорного антагониста \"Массшутер\"?", null, list("Да.", "Ой, я случайно...")) != "Да.")
					return
				var/selection_method = tgui_alert(usr, "Запустить голосование среди призраков или выбрать конкретного?", null, list("Голосование", "Конкретный"))
				if(isnull(selection_method))
					return
				if(selection_method == "Конкретный")
					var/list/cand = get_all_ghost_role_eligible(TRUE, TRUE)
					mob_for_role = tgui_input_list(usr, "Кто?", , cand, null)
					if(QDELETED(mob_for_role) || !isobserver(mob_for_role) || !mob_for_role.client || jobban_isbanned(mob_for_role, "pacifist"))
						to_chat(usr, span_warning("Этот кандидат недоступен для данной роли."))
						return
				if(src.makeMassShooter(mob_for_role))
					message_admins("[key_name(usr)] created a Mass Shooter.[mob_for_role ? " Admin granted role to player <b>[mob_for_role.ckey]</b>" : ""]")
					log_admin("[key_name(usr)] created a Mass Shooter.[mob_for_role ? " Admin granted role to player <b>[mob_for_role.ckey]</b>" : ""]")
				else
					message_admins("[key_name_admin(usr)] tried to create a Mass Shooter. Unfortunately, there were no candidates available.")
					log_admin("[key_name(usr)] failed to create a Mass Shooter.")

//			if("qareen")	Temporary removed. - Gardelin0
//				if(src.makeQareen())
//					message_admins("[key_name(usr)] created a qareen.")
//					log_admin("[key_name(usr)] created a qareen.")
//				else
//				message_admins("[key_name_admin(usr)] tried to create a qareen. Unfortunately, there were no candidates available.")
//					log_admin("[key_name(usr)] failed to create a qareen.")

	else if(href_list["dbsearchckey"] || href_list["dbsearchadmin"] || href_list["dbsearchip"] || href_list["dbsearchcid"])
		var/adminckey = href_list["dbsearchadmin"]
		var/playerckey = href_list["dbsearchckey"]
		var/ip = href_list["dbsearchip"]
		var/cid = href_list["dbsearchcid"]
		var/page = href_list["dbsearchpage"]

		DB_ban_panel(playerckey, adminckey, ip, cid, page)
		return

	else if(href_list["dbbanedit"])
		var/banedit = href_list["dbbanedit"]
		var/banid = text2num(href_list["dbbanid"])
		if(!banedit || !banid)
			return

		DB_ban_edit(banid, banedit)
		return

	else if(href_list["submit_job_unban_sync"])
		if(!check_rights(R_BAN))
			return
		if(!SSdbcore.Connect())
			to_chat(usr, "<span class='danger'>Failed to establish database connection.</span>")
			return
		var/bankey = href_list["dbbanaddkey"]
		if(!bankey)
			to_chat(usr, "<span class='warning'>Укажите Key (игрока).</span>")
			return
		var/banckey = ckey(bankey)
		var/list/flat_roles = get_jobban_flat_roles()
		var/jr_max = text2num(href_list["jr_max"]) || length(flat_roles)
		var/any_unban = FALSE
		for(var/i = 1; i <= jr_max; i++)
			var/was = href_list["was_jr_[i]"]
			var/now_checked = (href_list["jr_[i]"] == "[i]")
			if(was && !now_checked)
				if(i <= length(flat_roles))
					var/role = flat_roles[i]
					DB_ban_unban(banckey, BANTYPE_ANY_JOB, role)
					any_unban = TRUE
		var/client/C = GLOB.directory[banckey]
		if(C)
			jobban_buildcache(C)
		if(any_unban)
			message_admins("[key_name_admin(usr)] removed one or more job bans via SQL panel for [bankey].")
			to_chat(usr, "<span class='adminnotice'>Снятие джоббанов отправлено в БД (см. сообщения об ошибках, если дубликаты записей).</span>")
		else
			to_chat(usr, "<span class='notice'>Нет снятых джоббанов: галочки должны быть сняты с ролей, по которым есть активный джоббан (они подгружаются по Key).</span>")
		var/panel_ckey = href_list["dbsearchckey"] || href_list["dbbanaddkey"]
		DB_ban_panel(panel_ckey, href_list["dbsearchadmin"], href_list["dbsearchip"], href_list["dbsearchcid"], href_list["dbsearchpage"])
		return

	else if(href_list["dbbanaddtype"] && !href_list["submit_job_unban_sync"])
		if(!check_rights(R_BAN))
			return
		var/bantype = text2num(href_list["dbbanaddtype"])
		var/bankey = href_list["dbbanaddkey"]
		var/banckey = ckey(bankey)
		var/banip = href_list["dbbanaddip"]
		var/bancid = href_list["dbbanaddcid"]
		var/banduration = text2num(href_list["dbbaddduration"])
		var/banjob = href_list["dbbanaddjob"]
		var/banreason = href_list["dbbanreason"]
		var/banseverity = href_list["dbbanaddseverity"]

		var/list/jobban_picks = list()
		var/list/flat_roles = get_jobban_flat_roles()
		var/jr_max = text2num(href_list["jr_max"]) || length(flat_roles)
		for(var/i = 1; i <= jr_max; i++)
			if(href_list["jr_[i]"] == "[i]")
				if(i <= length(flat_roles))
					jobban_picks += flat_roles[i]

		var/bantitle = " "
		switch(bantype)
			if(BANTYPE_PERMA)
				bantitle = "Пермаментная Блокировка"
				if(!banckey || !banreason || !banseverity)
					to_chat(usr, "Not enough parameters (Requires ckey, severity, and reason).")
					return
				banduration = null
				banjob = null
			if(BANTYPE_TEMP)
				bantitle = "Блокировка"
				if(!banckey || !banreason || !banduration || !banseverity)
					to_chat(usr, "Not enough parameters (Requires ckey, reason, severity and duration).")
					return
				banjob = null
			if(BANTYPE_JOB_PERMA)
				bantitle = "Пермаментная Блокировка Роли"
				if(!banckey || !banreason || !banseverity)
					to_chat(usr, "Not enough parameters (Requires ckey, severity, and reason).")
					return
				if(!length(jobban_picks) && !banjob)
					to_chat(usr, "Not enough parameters (Requires job from the list or at least one role checkbox).")
					return
				banduration = null
			if(BANTYPE_JOB_TEMP)
				bantitle = "Блокировка Роли"
				if(!banckey || !banreason || !banduration || !banseverity)
					to_chat(usr, "Not enough parameters (Requires ckey, reason, severity and duration).")
					return
				if(!length(jobban_picks) && !banjob)
					to_chat(usr, "Not enough parameters (Requires job from the list or at least one role checkbox).")
					return
			if(BANTYPE_ADMIN_PERMA)
				bantitle = "Пермаментная Блокировка"
				if(!banckey || !banreason || !banseverity)
					to_chat(usr, "Not enough parameters (Requires ckey, severity and reason).")
					return
				banduration = null
				banjob = null
			if(BANTYPE_ADMIN_TEMP)
				bantitle = "Блокировка"
				if(!banckey || !banreason || !banduration || !banseverity)
					to_chat(usr, "Not enough parameters (Requires ckey, severity, reason and duration).")
					return
				banjob = null
			if(BANTYPE_PACIFIST)
				bantitle = "Пацификация"
				if(!banckey || !banreason || !banduration || !banseverity)
					to_chat(usr, "Not enough parameters (Requires ckey, severity, reason and duration).")
					return
				banjob = null

		var/mob/playermob

		for(var/mob/M in GLOB.player_list)
			if(M.ckey == banckey)
				if(!playermob || M.client) // prioritise mobs with a client to stop the 'oops the dead body with no client got forwarded'
					playermob = M

		banreason = "(MANUAL BAN) "+banreason

		if(!playermob)
			if(banip)
				banreason = "[banreason] (CUSTOM IP)"
			if(bancid)
				banreason = "[banreason] (CUSTOM CID)"
		else
			message_admins("Ban process: A mob matching [playermob.key] was found at location [playermob.x], [playermob.y], [playermob.z]. Custom ip and computer id fields replaced with the ip and computer id from the located mob.")

		if(length(jobban_picks) && (bantype == BANTYPE_JOB_PERMA || bantype == BANTYPE_JOB_TEMP))
			var/failed = FALSE
			for(var/job in jobban_picks)
				if(DB_ban_record(bantype, playermob, banduration, banreason, job, bankey, banip, bancid, suppress_feedback = TRUE) != TRUE)
					failed = TRUE
			if(failed)
				to_chat(usr, "<span class='danger'>[length(jobban_picks) > 1 ? "One or more job bans failed to apply." : "Failed to apply ban."]</span>")
				return
			var/jobs_joined = jointext(jobban_picks, ", ")
			to_chat(usr, "<span class='adminnotice'>Ban saved to database.</span>")
			message_admins("[key_name_admin(usr)] has added job ban(s) for [bankey] ([jobs_joined]) with the reason: \"[banreason]\" to the ban database.", 1)
			admin_ticket_log(banckey, "[key_name_admin(usr)] has added job ban(s) for [bankey] ([jobs_joined]) with the reason: \"[banreason]\" to the ban database.")
			create_message("note", bankey, null, "[banreason] (Jobs: [jobs_joined])", null, null, 0, 0, null, 0, banseverity, dont_announce_to_events = TRUE)
			GLOB.bot_event_sending_que += list(list(
				"type" = "ban_a",
				"title" = bantitle,
				"player" = bankey,
				"admin" = usr.key,
				"reason" = banreason,
				"banduration" = banduration,
				"bantimestamp" = SQLtime(),
				"round" = GLOB.round_id,
				"additional_info" = list("ban_type" = bantype, "ban_job" = jobs_joined)
			))
			return

		if(DB_ban_record(bantype, playermob, banduration, banreason, banjob, bankey, banip, bancid) != TRUE)
			to_chat(usr, "<span class='danger'>Failed to apply ban.</span>")
			return
		create_message("note", bankey, null, banreason, null, null, 0, 0, null, 0, banseverity, dont_announce_to_events = TRUE)

		GLOB.bot_event_sending_que += list(list(
			"type" = "ban_a",
			"title" = bantitle,
			"player" = bankey,
			"admin" = usr.key,
			"reason" = banreason,
			"banduration" = banduration,
			"bantimestamp" = SQLtime(),
			"round" = GLOB.round_id,
			"additional_info" = list("ban_type" = bantype, "ban_job" = banjob)
		))

	else if(href_list["editrightsbrowser"])
		edit_admin_permissions(0)

	else if(href_list["editrightsbrowserlog"])
		edit_admin_permissions(1, href_list["editrightstarget"], href_list["editrightsoperation"], href_list["editrightspage"])

	if(href_list["editrightsbrowsermanage"])
		if(!check_rights(R_PERMISSIONS) || !check_rights(R_DBRANKS))
			return
		if(IsAdminAdvancedProcCall())
			return
		if(href_list["editrightschange"])
			change_admin_rank(ckey(href_list["editrightschange"]), href_list["editrightschange"], TRUE)
		else if(href_list["editrightsremove"])
			remove_admin(ckey(href_list["editrightsremove"]), href_list["editrightsremove"], TRUE)
		else if(href_list["editrightsremoverank"])
			remove_rank(href_list["editrightsremoverank"])
		edit_admin_permissions(2)

	else if(href_list["editrights"])
		edit_rights_topic(href_list)

	else if(href_list["gamemode_panel"])
		if(!check_rights(R_ADMIN))
			return
		SSticker.mode.admin_panel()

	else if(href_list["call_shuttle"])
		if(!check_rights(R_ADMIN))
			return


		switch(href_list["call_shuttle"])
			if("1")
				if(EMERGENCY_AT_LEAST_DOCKED)
					return
				SSshuttle.emergency.request()
				log_admin("[key_name(usr)] called the Emergency Shuttle.")
				message_admins("<span class='adminnotice'>[key_name_admin(usr)] called the Emergency Shuttle to the station.</span>")

			if("2")
				if(EMERGENCY_AT_LEAST_DOCKED)
					return
				switch(SSshuttle.emergency.mode)
					if(SHUTTLE_CALL)
						SSshuttle.emergency.cancel()
						log_admin("[key_name(usr)] sent the Emergency Shuttle back.")
						message_admins("<span class='adminnotice'>[key_name_admin(usr)] sent the Emergency Shuttle back.</span>")
					else
						SSshuttle.emergency.cancel()
						log_admin("[key_name(usr)] called the Emergency Shuttle.")
						message_admins("<span class='adminnotice'>[key_name_admin(usr)] called the Emergency Shuttle to the station.</span>")


		href_list["secrets"] = "check_antagonist"

	else if(href_list["edit_shuttle_time"])
		if(!check_rights(R_SERVER))
			return
		var/obj/docking_port/mobile/emergency/shuttle = SSshuttle.emergency
		if(QDELETED(shuttle))
			return
		var/shuttle_mode = shuttle.mode
		var/timer = tgui_input_number(usr, "Введите новое время шаттла в секундах:", "Время шаттла", shuttle.timeLeft())
		if(!timer)
			return
		if(!can_continue_admin_action(action_client, R_SERVER) || QDELETED(shuttle) || SSshuttle.emergency != shuttle || shuttle.mode != shuttle_mode)
			return
		shuttle.setTimer(timer*10)
		log_admin("[key_name(usr)] edited the Emergency Shuttle's timeleft to [timer] seconds.")
		minor_announce("Шаттл эвакуации прибудет через [round(SSshuttle.emergency.timeLeft(600))] минут.")
		message_admins("<span class='adminnotice'>[key_name_admin(usr)] edited the Emergency Shuttle's timeleft to [timer] seconds.</span>")
		href_list["secrets"] = "check_antagonist"
	else if(href_list["trigger_centcom_recall"])
		if(!check_rights(R_ADMIN))
			return

		usr.client.trigger_centcom_recall()

	else if(href_list["toggle_continuous"])
		if(!check_rights(R_ADMIN))
			return
		var/list/continuous = CONFIG_GET(keyed_list/continuous)
		if(!continuous[SSticker.mode.config_tag])
			continuous[SSticker.mode.config_tag] = TRUE
		else
			continuous[SSticker.mode.config_tag] = FALSE

		message_admins("<span class='adminnotice'>[key_name_admin(usr)] toggled the round to [continuous[SSticker.mode.config_tag] ? "continue if all antagonists die" : "end with the antagonists"].</span>")
		check_antagonists()

	else if(href_list["toggle_midround_antag"])
		if(!check_rights(R_ADMIN))
			return

		var/list/midround_antag = CONFIG_GET(keyed_list/midround_antag)
		if(!midround_antag[SSticker.mode.config_tag])
			midround_antag[SSticker.mode.config_tag] = TRUE
		else
			midround_antag[SSticker.mode.config_tag] = FALSE

		message_admins("<span class='adminnotice'>[key_name_admin(usr)] toggled the round to [midround_antag[SSticker.mode.config_tag] ? "use" : "skip"] the midround antag system.</span>")
		check_antagonists()

	else if(href_list["alter_midround_time_limit"])
		if(!check_rights(R_ADMIN))
			return

		var/timer = tgui_input_number(usr, "Введите новое максимальное время.", default = CONFIG_GET(number/midround_antag_time_check))
		if(!timer)
			return
		if(!can_continue_admin_action(action_client, R_ADMIN))
			return
		CONFIG_SET(number/midround_antag_time_check, timer)
		message_admins("<span class='adminnotice'>[key_name_admin(usr)] edited the maximum midround antagonist time to [timer] minutes.</span>")
		check_antagonists()

	else if(href_list["alter_midround_life_limit"])
		if(!check_rights(R_ADMIN))
			return

		var/ratio = tgui_input_number(usr, "Введите новую долю живых игроков.", default = CONFIG_GET(number/midround_antag_life_check) * 100)
		if(!ratio)
			return
		if(!can_continue_admin_action(action_client, R_ADMIN))
			return
		CONFIG_SET(number/midround_antag_life_check, ratio / 100)

		message_admins("<span class='adminnotice'>[key_name_admin(usr)] edited the midround antagonist living crew ratio to [ratio]% alive.</span>")
		check_antagonists()

	else if(href_list["toggle_noncontinuous_behavior"])
		if(!check_rights(R_ADMIN))
			return

		if(!SSticker.mode.round_ends_with_antag_death)
			SSticker.mode.round_ends_with_antag_death = 1
		else
			SSticker.mode.round_ends_with_antag_death = 0

		message_admins("<span class='adminnotice'>[key_name_admin(usr)] edited the midround antagonist system to [SSticker.mode.round_ends_with_antag_death ? "end the round" : "continue as extended"] upon failure.</span>")
		check_antagonists()

	else if(href_list["delay_round_end"])
		if(!check_rights(R_SERVER))
			return
		var/was_delayed = SSticker.delay_end
		var/delay_revision = SSticker.delay_end_revision
		var/delay_notice
		if(!was_delayed)
			delay_notice = tgui_input_text(usr, "Укажите причину задержки завершения раунда.", "Причина задержки раунда", trim_input = FALSE)
			if(isnull(delay_notice))
				return
		if(!can_continue_admin_action(action_client, R_SERVER) || !SSticker.round_end_delay_current(was_delayed, delay_revision))
			return
		SSticker.set_round_end_delay(!was_delayed, delay_notice)
		var/reason = SSticker.delay_end ? "for reason: [SSticker.admin_delay_notice]" : "."//laziness
		var/msg = "[SSticker.delay_end ? "delayed" : "undelayed"] the round end [reason]"
		log_admin("[key_name(usr)] [msg]")
		message_admins("[key_name_admin(usr)] [msg]")
		href_list["secrets"] = "check_antagonist"
		if(SSticker.ready_for_reboot && !SSticker.delay_end) //we undelayed after standard reboot would occur
			SSticker.standard_reboot()

	else if(href_list["end_round"])
		if(!check_rights(R_ADMIN))
			return

		message_admins("<span class='adminnotice'>[key_name_admin(usr)] is considering ending the round.</span>")
		if(tgui_alert(usr, "Это завершит раунд. Вы УВЕРЕНЫ?", "Подтверждение", list("Yes", "No")) == "Yes")
			if(!can_continue_admin_action(action_client, R_ADMIN))
				return
			if(tgui_alert(usr, "Окончательное подтверждение: завершить раунд СЕЙЧАС?", "Подтверждение", list("Yes", "No")) == "Yes")
				if(!can_continue_admin_action(action_client, R_ADMIN))
					return
				message_admins("<span class='adminnotice'>[key_name_admin(usr)] has ended the round.</span>")
				SSticker.force_ending = 1 //Yeah there we go APC destroyed mission accomplished
				return
			else
				message_admins("<span class='adminnotice'>[key_name_admin(usr)] decided against ending the round.</span>")
		else
			message_admins("<span class='adminnotice'>[key_name_admin(usr)] decided against ending the round.</span>")

	else if(href_list["simplemake"])
		if(!check_rights(R_SPAWN))
			return

		var/mob/M = locate(href_list["mob"])
		if(!ismob(M) || QDELETED(M))
			to_chat(usr, "This can only be used on instances of type /mob.")
			return
		var/list/transform_target = list("target" = M, "mind" = M.mind, "client" = M.client, "ckey" = M.ckey, "has_mind" = !!M.mind, "has_client" = !!M.client)
		var/delmob = 0
		switch(tgui_alert(usr, "Удалить прежнего моба?", "Сообщение", list("Да", "Нет", "Отмена")))
			if(null, "Отмена")
				return
			if("Да")
				delmob = 1
		if(!can_continue_admin_action(action_client, R_SPAWN) || !admin_transform_target_current(M, transform_target))
			return
		var/posttransformoutfit
		if(href_list["simplemake"] == "human")
			posttransformoutfit = action_client.robust_dress_shop()
			if(!can_continue_admin_action(action_client, R_SPAWN) || !admin_transform_target_current(M, transform_target))
				return

		log_admin("[key_name(usr)] has used rudimentary transformation on [key_name(M)]. Transforming to [href_list["simplemake"]].; deletemob=[delmob]")
		message_admins("<span class='adminnotice'>[key_name_admin(usr)] has used rudimentary transformation on [key_name_admin(M)]. Transforming to [href_list["simplemake"]].; deletemob=[delmob]</span>")
		switch(href_list["simplemake"])
			if("observer")
				M.change_mob_type( /mob/dead/observer , null, null, delmob )
			if("drone")
				M.change_mob_type( /mob/living/carbon/alien/humanoid/drone , null, null, delmob )
			if("hunter")
				M.change_mob_type( /mob/living/carbon/alien/humanoid/hunter , null, null, delmob )
			if("queen")
				M.change_mob_type( /mob/living/carbon/alien/humanoid/royal/queen , null, null, delmob )
			if("praetorian")
				M.change_mob_type( /mob/living/carbon/alien/humanoid/royal/praetorian , null, null, delmob )
			if("sentinel")
				M.change_mob_type( /mob/living/carbon/alien/humanoid/sentinel , null, null, delmob )
			if("larva")
				M.change_mob_type( /mob/living/carbon/alien/larva , null, null, delmob )
			if("human")
				var/mob/living/carbon/human/newmob = M.change_mob_type( /mob/living/carbon/human , null, null, delmob )
				if(posttransformoutfit && istype(newmob) && !QDELETED(newmob))
					// A self-transformation can move the actor off usr; retain the original client/holder.
					if(!QDELETED(src) && !QDELETED(rank) && action_client && owner == action_client && action_client.holder == src && check_rights_for(action_client, R_SPAWN))
						newmob.equipOutfit(posttransformoutfit)
			if("slime")
				M.change_mob_type( /mob/living/simple_animal/slime , null, null, delmob )
			if("monkey")
				M.change_mob_type( /mob/living/carbon/monkey , null, null, delmob )
			if("robot")
				M.change_mob_type( /mob/living/silicon/robot , null, null, delmob )
			if("cat")
				M.change_mob_type( /mob/living/simple_animal/pet/cat , null, null, delmob )
			if("runtime")
				M.change_mob_type( /mob/living/simple_animal/pet/cat/Runtime , null, null, delmob )
			if("corgi")
				M.change_mob_type( /mob/living/simple_animal/pet/dog/corgi , null, null, delmob )
			if("ian")
				M.change_mob_type( /mob/living/simple_animal/pet/dog/corgi/Ian , null, null, delmob )
			if("pug")
				M.change_mob_type( /mob/living/simple_animal/pet/dog/pug , null, null, delmob )
			if("crab")
				M.change_mob_type( /mob/living/simple_animal/crab , null, null, delmob )
			if("coffee")
				M.change_mob_type( /mob/living/simple_animal/crab/Coffee , null, null, delmob )
			if("parrot")
				M.change_mob_type( /mob/living/simple_animal/parrot , null, null, delmob )
			if("pollyparrot")
				M.change_mob_type( /mob/living/simple_animal/parrot/Polly , null, null, delmob )
			if("constructarmored")
				M.change_mob_type( /mob/living/simple_animal/hostile/construct/armored , null, null, delmob )
			if("constructbuilder")
				M.change_mob_type( /mob/living/simple_animal/hostile/construct/builder , null, null, delmob )
			if("constructwraith")
				M.change_mob_type( /mob/living/simple_animal/hostile/construct/wraith , null, null, delmob )
			if("shade")
				M.change_mob_type( /mob/living/simple_animal/hostile/construct/shade , null, null, delmob )


	/////////////////////////////////////new ban stuff
	else if(href_list["unbanf"])
		if(!check_rights(R_BAN))
			return

		var/banfolder = href_list["unbanf"]
		var/savefile/banlist = GLOB.Banlist
		var/list/ban_entry = legacy_ban_entry_snapshot(banlist, banfolder)
		if(!ban_entry)
			return
		var/key = ban_entry["key"]
		if(tgui_alert(usr, "Снять блокировку с [key]?", "Подтверждение", list("Yes", "No")) == "Yes")
			if(!can_continue_legacy_ban(action_client, banlist, banfolder, ban_entry))
				return
			var/removed = RemoveBan(banfolder)
			if(!can_continue_admin_action(action_client, R_BAN))
				return
			if(!removed)
				tgui_alert(usr, "Эта блокировка уже снята или не существует.", "Ошибка", list("Ok"))
				if(!can_continue_admin_action(action_client, R_BAN))
					return
			unbanpanel()

	else if(href_list["unbane"])
		if(!check_rights(R_BAN))
			return

		UpdateTime()
		var/reason

		var/banfolder = href_list["unbane"]
		var/savefile/banlist = GLOB.Banlist
		var/list/ban_entry = legacy_ban_entry_snapshot(banlist, banfolder)
		if(!ban_entry)
			return
		var/reason2 = ban_entry["reason"]
		var/temp = ban_entry["temp"]
		var/minutes = ban_entry["minutes"]
		var/banned_key = ban_entry["key"]

		var/duration

		var/ban_choice = tgui_alert(usr, "Временно заблокировать [banned_key]?", null, list("Да", "Нет"))
		if(!can_continue_legacy_ban(action_client, banlist, banfolder, ban_entry))
			return
		switch(ban_choice)
			if("Да")
				temp = 1
				var/mins = 0
				if(minutes > GLOB.CMinutes)
					mins = minutes - GLOB.CMinutes
				mins = tgui_input_number(usr, "На какой срок в минутах (по умолчанию 1440)?", "Срок блокировки", mins ? mins : 1440)
				if(!can_continue_legacy_ban(action_client, banlist, banfolder, ban_entry))
					return
				if(!IS_FINITE(mins) || mins <= 0)
					to_chat(usr, "<span class='danger'>[mins] is not a valid duration.</span>")
					return
				minutes = GLOB.CMinutes + mins
				duration = GetExp(minutes)
				reason = tgui_input_text(usr, "Укажите причину блокировки [banned_key].", "Причина", reason2, multiline = TRUE, trim_input = FALSE)
				if(!reason)
					return
			if("Нет")
				temp = 0
				duration = "Perma"
				reason = tgui_input_text(usr, "Укажите причину блокировки [banned_key].", "Причина", reason2, multiline = TRUE, trim_input = FALSE)
				if(!reason)
					return
			else
				return

		if(!can_continue_legacy_ban(action_client, banlist, banfolder, ban_entry))
			return

		log_admin_private("[key_name(usr)] edited [banned_key]'s ban. Reason: [reason] Duration: [duration]")
		ban_unban_log_save("[key_name(usr)] edited [banned_key]'s ban. Reason: [reason] Duration: [duration]")
		message_admins("<span class='adminnotice'>[key_name_admin(usr)] edited [banned_key]'s ban. Reason: [reason] Duration: [duration]</span>")
		GLOB.Banlist.cd = "/base/[banfolder]"
		WRITE_FILE(GLOB.Banlist["reason"], reason)
		WRITE_FILE(GLOB.Banlist["temp"], temp)
		WRITE_FILE(GLOB.Banlist["minutes"], minutes)
		WRITE_FILE(GLOB.Banlist["bannedby"], usr.ckey)
		GLOB.Banlist.cd = "/base"
		unbanpanel()

	/////////////////////////////////////new ban stuff

	else if(href_list["appearanceban"])
		if(!check_rights(R_BAN))
			return
		var/mob/M = locate(href_list["appearanceban"])
		if(!ismob(M))
			to_chat(usr, "This can only be used on instances of type /mob")
			return
		if(!M.ckey)	//sanity
			to_chat(usr, "This mob has no ckey")
			return

		var/target_ckey = M.ckey
		var/target_key = M.key
		var/appearance_banned = jobban_isbanned(M, "appearance")
		if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || M.ckey != target_ckey)
			return

		if(appearance_banned)
			if(tgui_alert(usr, "Снять запрет на изменение внешности?", "Подтверждение", list("Да", "Нет")) != "Да")
				return
			if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || M.ckey != target_ckey)
				return
			var/actor_name = key_name(usr)
			var/actor_admin_name = key_name_admin(usr)
			var/actor_key = action_client.key
			if(DB_ban_unban(target_ckey, BANTYPE_ANY_JOB, "appearance") != TRUE)
				return
			ban_unban_log_save("[actor_name] removed [target_key]'s appearance ban.")
			log_admin_private("[actor_name] removed [target_key]'s appearance ban.")
			jobban_buildcache_for_ckey(target_ckey)
			message_admins("<span class='adminnotice'>[actor_admin_name] removed [html_encode(target_key)]'s appearance ban.</span>")
			var/client/target_client = GLOB.directory[target_ckey]
			to_chat(target_client, "<span class='boldannounce'><BIG>[actor_key] has removed your appearance ban.</BIG></span>")

		else
			if(tgui_alert(usr, "Запретить [target_key] изменять внешность?", null, list("Да", "Нет", "Cancel")) != "Да")
				return
			if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || M.ckey != target_ckey)
				return
			var/reason = tgui_input_text(usr, "Укажите причину.", "Причина", multiline = TRUE, trim_input = FALSE)
			if(!reason || !can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || M.ckey != target_ckey)
				return
			var/severity = tgui_input_list(usr, "Укажите серьёзность заметки или блокировки.", "Серьёзность", list("High", "Medium", "Minor", "None"), localize = TRUE)
			if(!severity || !can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || M.ckey != target_ckey)
				return
			var/actor_name = key_name(usr)
			var/actor_admin_name = key_name_admin(usr)
			var/actor_key = action_client.key
			if(DB_ban_record(BANTYPE_JOB_PERMA, M, -1, reason, "appearance") != TRUE)
				to_chat(usr, "<span class='danger'>Failed to apply ban.</span>")
				return
			ban_unban_log_save("[actor_name] appearance banned [target_key]. reason: [reason]")
			log_admin_private("[actor_name] appearance banned [target_key]. \nReason: [reason]")
			jobban_buildcache_for_ckey(target_ckey)
			if(!can_continue_admin_action(action_client, R_BAN))
				return
			create_message("note", target_key, action_client.ckey, "Appearance banned - [reason]", null, null, 0, 0, null, 0, severity)
			if(!can_continue_admin_action(action_client, R_BAN))
				return
			message_admins("<span class='adminnotice'>[actor_admin_name] appearance banned [html_encode(target_key)].</span>")
			var/client/target_client = GLOB.directory[target_ckey]
			to_chat(target_client, "<span class='boldannounce'><BIG>You have been appearance banned by [actor_key].</BIG></span>")
			to_chat(target_client, "<span class='boldannounce'>The reason is: [reason]</span>")
			to_chat(target_client, "<span class='danger'>Appearance ban can be lifted only upon request.</span>")
			var/bran = CONFIG_GET(string/banappeals)
			if(bran)
				to_chat(target_client, "<span class='danger'>To try to resolve this matter head to [bran]</span>")
			else
				to_chat(target_client, "<span class='danger'>No ban appeals URL has been set.</span>")

	else if(href_list["jobban2"])
		if(!check_rights(R_BAN))
			return
		var/mob/M = locate(href_list["jobban2"])
		if(!ismob(M))
			to_chat(usr, "This can only be used on instances of type /mob.")
			return

		if(!M.ckey)	//sanity
			to_chat(usr, "This mob has no ckey.")
			return

		var/target_ckey = M.ckey
		var/dat = "<head><title>Job-Ban Panel: [key_name(M)]</title></head>"

	/***********************************WARNING!************************************
				      The jobban stuff looks mangled and disgusting
						      But it looks beautiful in-game
						                -Nodrak
	************************************WARNING!***********************************/
		var/counter = 0
//Regular jobs
	//Command (Blue)
		dat += "<table cellpadding='1' cellspacing='0' width='100%'>"
		dat += "<tr align='center' bgcolor='ccccff'><th colspan='[length(GLOB.command_positions)]'><a href='?src=[REF(src)];[HrefToken()];jobban3=commanddept;jobban4=[REF(M)]'>Command Positions</a></th></tr><tr align='center'>"
		for(var/jobPos in GLOB.command_positions)
			if(!jobPos)
				continue
			if(jobban_isbanned(M, jobPos))
				dat += "<td width='15%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'><font color=red>[jobPos]</font></a></td>"
				counter++
			else
				dat += "<td width='15%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'>[jobPos]</a></td>"
				counter++

			if(counter >= 6) //So things dont get squiiiiished!
				dat += "</tr><tr>"
				counter = 0
		dat += "</tr></table>"

	//Security (Red)
		counter = 0
		dat += "<table cellpadding='1' cellspacing='0' width='100%'>"
		dat += "<tr bgcolor='ffddf0'><th colspan='[length(GLOB.security_positions)]'><a href='?src=[REF(src)];[HrefToken()];jobban3=securitydept;jobban4=[REF(M)]'>Security Positions</a></th></tr><tr align='center'>"
		for(var/jobPos in GLOB.security_positions)
			if(!jobPos)
				continue
			if(jobban_isbanned(M, jobPos))
				dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'><font color=red>[jobPos]</font></a></td>"
				counter++
			else
				dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'>[jobPos]</a></td>"
				counter++

			if(counter >= 5) //So things dont get squiiiiished!
				dat += "</tr><tr align='center'>"
				counter = 0
		dat += "</tr></table>"

	//Engineering (Yellow)
		counter = 0
		dat += "<table cellpadding='1' cellspacing='0' width='100%'>"
		dat += "<tr bgcolor='fff5cc'><th colspan='[length(GLOB.engineering_positions)]'><a href='?src=[REF(src)];[HrefToken()];jobban3=engineeringdept;jobban4=[REF(M)]'>Engineering Positions</a></th></tr><tr align='center'>"
		for(var/jobPos in GLOB.engineering_positions)
			if(!jobPos)
				continue
			if(jobban_isbanned(M, jobPos))
				dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'><font color=red>[jobPos]</font></a></td>"
				counter++
			else
				dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'>[jobPos]</a></td>"
				counter++

			if(counter >= 5) //So things dont get squiiiiished!
				dat += "</tr><tr align='center'>"
				counter = 0
		dat += "</tr></table>"

	//Medical (White)
		counter = 0
		dat += "<table cellpadding='1' cellspacing='0' width='100%'>"
		dat += "<tr bgcolor='ffeef0'><th colspan='[length(GLOB.medical_positions)]'><a href='?src=[REF(src)];[HrefToken()];jobban3=medicaldept;jobban4=[REF(M)]'>Medical Positions</a></th></tr><tr align='center'>"
		for(var/jobPos in GLOB.medical_positions)
			if(!jobPos)
				continue
			if(jobban_isbanned(M, jobPos))
				dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'><font color=red>[jobPos]</font></a></td>"
				counter++
			else
				dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'>[jobPos]</a></td>"
				counter++

			if(counter >= 5) //So things dont get squiiiiished!
				dat += "</tr><tr align='center'>"
				counter = 0
		dat += "</tr></table>"

	//Science (Purple)
		counter = 0
		dat += "<table cellpadding='1' cellspacing='0' width='100%'>"
		dat += "<tr bgcolor='e79fff'><th colspan='[length(GLOB.science_positions)]'><a href='?src=[REF(src)];[HrefToken()];jobban3=sciencedept;jobban4=[REF(M)]'>Science Positions</a></th></tr><tr align='center'>"
		for(var/jobPos in GLOB.science_positions)
			if(!jobPos)
				continue
			if(jobban_isbanned(M, jobPos))
				dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'><font color=red>[jobPos]</font></a></td>"
				counter++
			else
				dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'>[jobPos]</a></td>"
				counter++

			if(counter >= 5) //So things dont get squiiiiished!
				dat += "</tr><tr align='center'>"
				counter = 0
		dat += "</tr></table>"

	//Supply (Brown)
		counter = 0
		dat += "<table cellpadding='1' cellspacing='0' width='100%'>"
		dat += "<tr bgcolor='DDAA55'><th colspan='[length(GLOB.supply_positions)]'><a href='?src=[REF(src)];[HrefToken()];jobban3=supplydept;jobban4=[REF(M)]'>Supply Positions</a></th></tr><tr align='center'>"
		for(var/jobPos in GLOB.supply_positions)
			if(!jobPos)
				continue
			if(jobban_isbanned(M, jobPos))
				dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'><font color=red>[jobPos]</font></a></td>"
				counter++
			else
				dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'>[jobPos]</a></td>"
				counter++

			if(counter >= 5) //So things dont get COPYPASTE!
				dat += "</tr><tr align='center'>"
				counter = 0
		dat += "</tr></table>"

	//Civilian (Grey)
		counter = 0
		dat += "<table cellpadding='1' cellspacing='0' width='100%'>"
		dat += "<tr bgcolor='dddddd'><th colspan='[length(GLOB.civilian_positions)]'><a href='?src=[REF(src)];[HrefToken()];jobban3=civiliandept;jobban4=[REF(M)]'>Civilian Positions</a></th></tr><tr align='center'>"
		for(var/jobPos in GLOB.civilian_positions)
			if(!jobPos)
				continue
			if(jobban_isbanned(M, jobPos))
				dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'><font color=red>[jobPos]</font></a></td>"
				counter++
			else
				dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'>[jobPos]</a></td>"
				counter++

			if(counter >= 5) //So things dont get squiiiiished!
				dat += "</tr><tr align='center'>"
				counter = 0
		dat += "</tr></table>"


	//Law (Crimson)
		counter = 0
		dat += "<table cellpadding='1' cellspacing='0' width='100%'>"
		dat += "<tr bgcolor='7e3d48'><th colspan='[length(GLOB.law_positions)]'><a href='?src=[REF(src)];[HrefToken()];jobban3=lawdept;jobban4=[REF(M)]'>Law Positions</a></th></tr><tr align='center'>"
		for(var/jobPos in GLOB.law_positions)
			if(!jobPos)
				continue
			if(jobban_isbanned(M, jobPos))
				dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'><font color=red>[jobPos]</font></a></td>"
				counter++
			else
				dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'>[jobPos]</a></td>"
				counter++

			if(counter >= 5) //So things dont get squiiiiished!
				dat += "</tr><tr align='center'>"
				counter = 0
		dat += "</tr></table>"

	//Non-Human (Green)
		counter = 0
		dat += "<table cellpadding='1' cellspacing='0' width='100%'>"
		dat += "<tr bgcolor='ccffcc'><th colspan='[length(GLOB.nonhuman_positions)]'><a href='?src=[REF(src)];[HrefToken()];jobban3=nonhumandept;jobban4=[REF(M)]'>Non-human Positions</a></th></tr><tr align='center'>"
		for(var/jobPos in GLOB.nonhuman_positions)
			if(!jobPos)
				continue
			if(jobban_isbanned(M, jobPos))
				dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'><font color=red>[jobPos]</font></a></td>"
				counter++
			else
				dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[jobPos];jobban4=[REF(M)]'>[jobPos]</a></td>"
				counter++

			if(counter >= 5) //So things dont get squiiiiished!
				dat += "</tr><tr align='center'>"
				counter = 0

		dat += "</tr></table>"

		//Ghost Roles (light light gray)
		dat += "<table cellpadding='1' cellspacing='0' width='100%'>"
		dat += "<tr bgcolor='eeeeee'><th colspan='5'><a href='?src=[REF(src)];[HrefToken()];jobban3=ghostroles;jobban4=[REF(M)]'>Ghost Roles</a></th></tr><tr align='center'>"

		//pAI
		if(jobban_isbanned(M, ROLE_PAI))
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=pAI;jobban4=[REF(M)]'><font color=red>pAI</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=pAI;jobban4=[REF(M)]'>pAI</a></td>"


		//Drones
		if(jobban_isbanned(M, ROLE_DRONE))
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_DRONE];jobban4=[REF(M)]'><font color=red>Drone</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_DRONE];jobban4=[REF(M)]'>Drone</a></td>"


		//Positronic Brains
		if(jobban_isbanned(M, ROLE_POSIBRAIN))
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_POSIBRAIN];jobban4=[REF(M)]'><font color=red>Posibrain</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_POSIBRAIN];jobban4=[REF(M)]'>Posibrain</a></td>"

		//Sentience Potion Spawn
		if(jobban_isbanned(M, ROLE_SENTIENCE))
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_SENTIENCE];jobban4=[REF(M)]'><font color=red>Sentience Potion Spawn</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_SENTIENCE];jobban4=[REF(M)]'>Sentience Potion Spawn</a></td>"

		//Deathsquad
		if(jobban_isbanned(M, ROLE_DEATHSQUAD))
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_DEATHSQUAD];jobban4=[REF(M)]'><font color=red>Deathsquad</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_DEATHSQUAD];jobban4=[REF(M)]'>Deathsquad</a></td>"

		//Lavaland roles
		if(jobban_isbanned(M, ROLE_LAVALAND))
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_LAVALAND];jobban4=[REF(M)]'><font color=red>Lavaland</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_LAVALAND];jobban4=[REF(M)]'>Lavaland</a></td>"
		// Ghost cafe
		if(jobban_isbanned(M,ROLE_GHOSTCAFE))
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_GHOSTCAFE];jobban4=[REF(M)]'><font color=red>Lavaland</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_GHOSTCAFE];jobban4=[REF(M)]'>Lavaland</a></td>"
		dat += "</tr></table>"

	//Antagonist (Orange)
		var/isbanned_dept = jobban_isbanned(M, ROLE_INTEQ)
		dat += "<table cellpadding='1' cellspacing='0' width='100%'>"
		dat += "<tr bgcolor='ffeeaa'><th colspan='10'><a href='?src=[REF(src)];[HrefToken()];jobban3=Syndicate;jobban4=[REF(M)]'>Antagonist Positions</a> | "
		dat += "<a href='?src=[REF(src)];[HrefToken()];jobban3=teamantags;jobban4=[REF(M)]'>Team Antagonists</a> | "
		dat += "<a href='?src=[REF(src)];[HrefToken()];jobban3=convertantags;jobban4=[REF(M)]'>Conversion Antagonists</a></th></tr><tr align='center'></th>"

		//Traitor
		if(jobban_isbanned(M, ROLE_TRAITOR) || isbanned_dept)
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=traitor;jobban4=[REF(M)]'><font color=red>Traitor</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=traitor;jobban4=[REF(M)]'>Traitor</a></td>"

		//Changeling
		if(jobban_isbanned(M, ROLE_CHANGELING) || isbanned_dept)
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=changeling;jobban4=[REF(M)]'><font color=red>Changeling</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=changeling;jobban4=[REF(M)]'>Changeling</a></td>"

		//Heretic
		if(jobban_isbanned(M, ROLE_HERETIC) || isbanned_dept)
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=heretic;jobban4=[REF(M)]'><font color=red>Heretic</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=heretic;jobban4=[REF(M)]'>Heretic</a></td>"

		//Nuke Operative
		if(jobban_isbanned(M, ROLE_OPERATIVE) || isbanned_dept)
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=operative;jobban4=[REF(M)]'><font color=red>Nuke Operative</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=operative;jobban4=[REF(M)]'>Nuke Operative</a></td>"

		//Revolutionary
		if(jobban_isbanned(M, ROLE_REV) || isbanned_dept)
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=revolutionary;jobban4=[REF(M)]'><font color=red>Revolutionary</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=revolutionary;jobban4=[REF(M)]'>Revolutionary</a></td>"

		//Cultist
		if(jobban_isbanned(M, ROLE_CULTIST) || isbanned_dept)
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=cultist;jobban4=[REF(M)]'><font color=red>Cultist</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=cultist;jobban4=[REF(M)]'>Cultist</a></td>"

		dat += "</tr><tr align='center'>" //So things dont get squished.

		//Servant of Ratvar
		if(jobban_isbanned(M, ROLE_SERVANT_OF_RATVAR) || isbanned_dept)
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=servant of Ratvar;jobban4=[REF(M)]'><font color=red>Servant</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=servant of Ratvar;jobban4=[REF(M)]'>Servant</a></td>"

		//Wizard
		if(jobban_isbanned(M, ROLE_WIZARD) || isbanned_dept)
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=wizard;jobban4=[REF(M)]'><font color=red>Wizard</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=wizard;jobban4=[REF(M)]'>Wizard</a></td>"

		//Abductor
		if(jobban_isbanned(M, ROLE_ABDUCTOR) || isbanned_dept)
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=abductor;jobban4=[REF(M)]'><font color=red>Abductor</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=abductor;jobban4=[REF(M)]'>Abductor</a></td>"

		//Alien
		if(jobban_isbanned(M, ROLE_ALIEN) || isbanned_dept)
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=alien;jobban4=[REF(M)]'><font color=red>Alien</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=alien;jobban4=[REF(M)]'>Alien</a></td>"
		//Gang
		if(jobban_isbanned(M, ROLE_FAMILIES) || isbanned_dept)
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=gang;jobban4=[REF(M)]'><font color=red>Families</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=gang;jobban4=[REF(M)]'>Families</a></td>"
		//Bloodsucker
		if(jobban_isbanned(M, ROLE_BLOODSUCKER) || isbanned_dept)
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=bloodsucker;jobban4=[REF(M)]'><font color=red>Bloodsucker</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=bloodsucker;jobban4=[REF(M)]'>Bloodsucker</a></td>"

		dat += "</tr><tr align='center'>" //So things dont get squished.

		//Slave Trader
		if(jobban_isbanned(M, ROLE_SLAVER) || isbanned_dept)
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=slaver;jobban4=[REF(M)]'><font color=red>Slaver</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=slaver;jobban4=[REF(M)]'>Slaver</a></td>"

		//Blood Brother
		if(jobban_isbanned(M, ROLE_BROTHER) || isbanned_dept)
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_BROTHER];jobban4=[REF(M)]'><font color=red>Blood Brother</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_BROTHER];jobban4=[REF(M)]'>Blood Brother</a></td>"

		//Space Ninja
		if(jobban_isbanned(M, ROLE_NINJA) || isbanned_dept)
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_NINJA];jobban4=[REF(M)]'><font color=red>Space Ninja</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_NINJA];jobban4=[REF(M)]'>Space Ninja</a></td>"

		//HK-47
		if(jobban_isbanned(M, ROLE_HK47) || isbanned_dept)
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_HK47];jobban4=[REF(M)]'><font color=red>HK-47</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_HK47];jobban4=[REF(M)]'>HK-47</a></td>"

	//Other Roles (black)
		dat += "<table cellpadding='1' cellspacing='0' width='100%'>"
		dat += "<tr bgcolor='000000'><th colspan='5'><a href='?src=[REF(src)];[HrefToken()];jobban3=otherroles;jobban4=[REF(M)]' style='color: white;'>Other Roles</a></th></tr><tr align='center'>"

		//Mind Transfer Potion
		if(jobban_isbanned(M, ROLE_MIND_TRANSFER))
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_MIND_TRANSFER];jobban4=[REF(M)]'><font color=red>Mind Transfer Potion</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_MIND_TRANSFER];jobban4=[REF(M)]'>Mind Transfer Potion</a></td>"

		//Respawns
		if(jobban_isbanned(M, ROLE_RESPAWN))
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_RESPAWN];jobban4=[REF(M)]'><font color=red>Respawns</font></a></td>"
		else
			dat += "<td width='20%'><a href='?src=[REF(src)];[HrefToken()];jobban3=[ROLE_RESPAWN];jobban4=[REF(M)]'>Respawns</a></td>"

		dat += "</tr></table>"
		if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || M.ckey != target_ckey)
			return
		var/datum/browser/popup = new(usr, "jobban2", "Job Bans", 800, 450)
		popup.set_content(dat)
		popup.open(FALSE)
		return

	//JOBBAN'S INNARDS
	else if(href_list["jobban3"])
		if(!check_rights(R_BAN))
			return
		var/mob/M = locate(href_list["jobban4"])
		if(!ismob(M))
			to_chat(usr, "This can only be used on instances of type /mob")
			return
		if(!SSjob)
			to_chat(usr, "Jobs subsystem not initialized yet!")
			return
		var/target_ckey = resolve_mob_ban_ckey(M)
		var/target_key = M.key || M.mind?.key || target_ckey
		//get jobs for department if specified, otherwise just return the one job in a list.
		var/list/joblist = list()
		switch(href_list["jobban3"])
			if("commanddept")
				for(var/jobPos in GLOB.command_positions)
					if(!jobPos)
						continue
					joblist += jobPos
			if("securitydept")
				for(var/jobPos in GLOB.security_positions)
					if(!jobPos)
						continue
					joblist += jobPos
			if("engineeringdept")
				for(var/jobPos in GLOB.engineering_positions)
					if(!jobPos)
						continue
					joblist += jobPos
			if("medicaldept")
				for(var/jobPos in GLOB.medical_positions)
					if(!jobPos)
						continue
					joblist += jobPos
			if("sciencedept")
				for(var/jobPos in GLOB.science_positions)
					if(!jobPos)
						continue
					joblist += jobPos
			if("supplydept")
				for(var/jobPos in GLOB.supply_positions)
					if(!jobPos)
						continue
					joblist += jobPos
			if("civiliandept")
				for(var/jobPos in GLOB.civilian_positions)
					if(!jobPos)
						continue
					joblist += jobPos
			if("lawdept")
				for(var/jobPos in GLOB.law_positions)
					if(!jobPos)
						continue
					joblist += jobPos
			if("nonhumandept")
				for(var/jobPos in GLOB.nonhuman_positions)
					if(!jobPos)
						continue
					joblist += jobPos
			if("ghostroles")
				joblist += list(ROLE_PAI, ROLE_POSIBRAIN, ROLE_DRONE , ROLE_DEATHSQUAD, ROLE_LAVALAND, ROLE_SENTIENCE)
			if("teamantags")
				joblist += list(ROLE_OPERATIVE, ROLE_REV, ROLE_CULTIST, ROLE_SERVANT_OF_RATVAR, ROLE_ABDUCTOR, ROLE_ALIEN, ROLE_FAMILIES, ROLE_BROTHER)
			if("convertantags")
				joblist += list(ROLE_REV, ROLE_CULTIST, ROLE_SERVANT_OF_RATVAR, ROLE_ALIEN)
			if("otherroles")
				joblist += list(ROLE_MIND_TRANSFER)
			else
				joblist += href_list["jobban3"]

		//Create a list of unbanned jobs within joblist
		var/list/notbannedlist = list()
		for(var/job in joblist)
			if(!jobban_isbanned(M, job))
				notbannedlist += job

		//Banning comes first
		if(notbannedlist.len) //at least 1 unbanned job exists in joblist so we have stuff to ban.
			var/severity = null
			var/temp_ban = tgui_alert(usr, "Временно заблокировать [M.key]?", null, list("Да", "Нет", "Cancel"))
			if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || resolve_mob_ban_ckey(M) != target_ckey)
				return
			switch(temp_ban)
				if("Да")
					var/mins = tgui_input_number(usr, "На какой срок (в минутах)?", "Срок блокировки", 1440)
					if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || resolve_mob_ban_ckey(M) != target_ckey)
						return
					if(mins <= 0)
						to_chat(usr, "<span class='danger'>[mins] is not a valid duration.</span>")
						return
					var/reason = tgui_input_text(usr, "Укажите причину блокировки [M.key].", "Причина", multiline = TRUE, trim_input = FALSE)
					if(!reason)
						return
					if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || resolve_mob_ban_ckey(M) != target_ckey)
						return
					severity = tgui_input_list(usr, "Укажите серьёзность заметки или блокировки.", "Серьёзность", list("High", "Medium", "Minor", "None"), localize = TRUE)
					if(!severity)
						return
					if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || resolve_mob_ban_ckey(M) != target_ckey)
						return
					var/msg
					for(var/job in notbannedlist)
						if(DB_ban_record(BANTYPE_JOB_TEMP, M, mins, reason, job) != TRUE)
							to_chat(usr, "<span class='danger'>Failed to apply ban.</span>")
							return
						jobban_buildcache_for_ckey(target_ckey)
						if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || resolve_mob_ban_ckey(M) != target_ckey)
							return
						ban_unban_log_save("[key_name(usr)] temp-jobbanned [key_name(M)] from [job] for [mins] minutes. reason: [reason]")
						log_admin_private("[key_name(usr)] temp-jobbanned [key_name(M)] from [job] for [mins] minutes.")
						if(!msg)
							msg = job
						else
							msg += ", [job]"
					if(!can_continue_admin_action(action_client, R_BAN))
						return
					create_message("note", target_key, action_client.ckey, "Banned  from [msg] - [reason]", null, null, 0, 0, null, 0, severity)
					if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || resolve_mob_ban_ckey(M) != target_ckey)
						return
					message_admins("<span class='adminnotice'>[key_name_admin(usr)] banned [key_name_admin(M)] from [msg] for [mins] minutes.</span>")
					to_chat(M, "<span class='boldannounce'><BIG>You have been [((msg == "ooc") || (msg == "appearance") || (msg == "pacifist")) ? "banned" : "jobbanned"] by [usr.client.key] from: [msg == "pacifist" ? "using violence" : msg].</BIG></span>")
					to_chat(M, "<span class='boldannounce'>The reason is: [reason]</span>")
					to_chat(M, "<span class='danger'>This jobban will be lifted in [mins] minutes.</span>")
					href_list["jobban2"] = 1 // lets it fall through and refresh
					return TRUE
				if("Нет")
					var/reason = tgui_input_text(usr, "Укажите причину блокировки [M.key].", "Причина", multiline = TRUE, trim_input = FALSE)
					if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || resolve_mob_ban_ckey(M) != target_ckey)
						return
					severity = tgui_input_list(usr, "Укажите серьёзность заметки или блокировки.", "Серьёзность", list("High", "Medium", "Minor", "None"), localize = TRUE)
					if(!severity)
						return
					if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || resolve_mob_ban_ckey(M) != target_ckey)
						return
					if(reason)
						var/msg
						for(var/job in notbannedlist)
							if(DB_ban_record(BANTYPE_JOB_PERMA, M, -1, reason, job) != TRUE)
								to_chat(usr, "<span class='danger'>Failed to apply ban.</span>")
								return
							jobban_buildcache_for_ckey(target_ckey)
							if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || resolve_mob_ban_ckey(M) != target_ckey)
								return
							ban_unban_log_save("[key_name(usr)] perma-jobbanned [key_name(M)] from [job]. reason: [reason]")
							log_admin_private("[key_name(usr)] perma-banned [key_name(M)] from [job]")
							if(!msg)
								msg = job
							else
								msg += ", [job]"
						if(!can_continue_admin_action(action_client, R_BAN))
							return
						create_message("note", target_key, action_client.ckey, "Banned  from [msg] - [reason]", null, null, 0, 0, null, 0, severity)
						if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || resolve_mob_ban_ckey(M) != target_ckey)
							return
						message_admins("<span class='adminnotice'>[key_name_admin(usr)] banned [key_name_admin(M)] from [msg].</span>")
						to_chat(M, "<span class='boldannounce'><BIG>You have been [((msg == "ooc") || (msg == "appearance") || (msg == "pacifist")) ? "banned" : "jobbanned"] by [usr.client.key] from: [msg == "pacifist" ? "using violence" : msg].</BIG></span>")
						to_chat(M, "<span class='boldannounce'>The reason is: [reason]</span>")
						to_chat(M, "<span class='danger'>Jobban can be lifted only upon request.</span>")
						href_list["jobban2"] = 1 // lets it fall through and refresh
						return TRUE
				if("Cancel")
					return

		//Unbanning joblist
		//all jobs in joblist are banned already OR we didn't give a reason (implying they shouldn't be banned)
		if(joblist.len) //at least 1 banned job exists in joblist so we have stuff to unban.
			var/msg
			for(var/job in joblist)
				if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || resolve_mob_ban_ckey(M) != target_ckey)
					return
				var/reason = jobban_isbanned(M, job)
				if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || resolve_mob_ban_ckey(M) != target_ckey)
					return
				if(!reason)
					continue //skip if it isn't jobbanned anyway
					switch(tgui_alert(usr, "Должность: '[job]'. Причина: '[reason]'. Снять запрет на должность?", "Подтверждение", list("Да", "Нет")))
					if("Да")
						if(!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || resolve_mob_ban_ckey(M) != target_ckey)
							return
						if(DB_ban_unban(target_ckey, BANTYPE_ANY_JOB, job) != TRUE)
							to_chat(usr, "<span class='danger'>Failed to lift the [job] ban.</span>")
							continue
						jobban_buildcache_for_ckey(target_ckey)
						if(!can_continue_admin_action(action_client, R_BAN))
							return
						ban_unban_log_save("[key_name_admin(action_client)] unjobbanned [target_key] from [job]")
						log_admin_private("[key_name_admin(action_client)] unbanned [target_key] from [job]")
						if(!msg)
							msg = job
						else
							msg += ", [job]"
					else
						continue
			if(msg)
				if(!can_continue_admin_action(action_client, R_BAN))
					return
				message_admins("<span class='adminnotice'>[key_name_admin(action_client)] unbanned [target_key] from [msg].</span>")
				var/client/target_client = GLOB.directory[target_ckey]
				if(target_client)
					to_chat(target_client, "<span class='boldannounce'><BIG>You have been un-jobbanned by [action_client.key] from [msg].</BIG></span>")
				href_list["jobban2"] = 1 // lets it fall through and refresh
			return TRUE
		return FALSE //we didn't do anything!

	else if(href_list["boot2"])
		if(!check_rights(R_ADMIN))
			return
		var/mob/M = locate(href_list["boot2"])
		if(ismob(M) && !QDELETED(M) && M.client)
			var/client/target_client = M.client
			if(!check_if_greater_rights_than(M.client))
				to_chat(usr, "<span class='danger'>Error: They have more rights than you do.</span>")
				return
			if(tgui_alert(usr, "Отключить [key_name(M)]?", "Подтверждение", list("Yes", "No")) != "Yes")
				return
			if(!can_continue_admin_action(action_client, R_ADMIN) || QDELETED(M) || !target_client || M.client != target_client)
				return
			if(!check_if_greater_rights_than(target_client))
				to_chat(usr, "<span class='danger'>Error: They have more rights than you do.</span>")
				return
			to_chat(M, "<span class='danger'>You have been kicked from the server by [fakekey ? "an Administrator" : "[action_client.key]"].</span>")
			log_admin("[key_name(usr)] kicked [key_name(M)].")
			message_admins("<span class='adminnotice'>[key_name_admin(usr)] kicked [key_name_admin(M)].</span>")
			qdel(target_client)

	else if(href_list["addmessage"])
		if(!check_rights(R_ADMIN))
			return
		var/target_key = href_list["addmessage"]
		create_message("message", target_key, secret = 0, required_rights = R_ADMIN)

	else if(href_list["addnote"])
		if(!check_rights(R_ADMIN))
			return
		var/target_key = href_list["addnote"]
		create_message("note", target_key, required_rights = R_ADMIN)

	else if(href_list["addwatch"])
		if(!check_rights(R_ADMIN))
			return
		var/target_key = href_list["addwatch"]
		create_message("watchlist entry", target_key, secret = 1, required_rights = R_ADMIN)

	else if(href_list["addmemo"])
		if(!check_rights(R_ADMIN))
			return
		create_message("memo", secret = 0, browse = 1, required_rights = R_ADMIN)

	else if(href_list["addmessageempty"])
		if(!check_rights(R_ADMIN))
			return
		create_message("message", secret = 0, required_rights = R_ADMIN)

	else if(href_list["addnoteempty"])
		if(!check_rights(R_ADMIN))
			return
		create_message("note", required_rights = R_ADMIN)

	else if(href_list["addwatchempty"])
		if(!check_rights(R_ADMIN))
			return
		create_message("watchlist entry", secret = 1, required_rights = R_ADMIN)

	else if(href_list["deletemessage"])
		if(!check_rights(R_ADMIN))
			return
		var/safety = tgui_alert(usr, "Удалить сообщение или заметку?", null, list("Да", "Нет"));
		if(!can_continue_admin_action(action_client, R_ADMIN))
			return
		if (safety == "Да")
			var/message_id = href_list["deletemessage"]
			delete_message(message_id)

	else if(href_list["deletemessageempty"])
		if(!check_rights(R_ADMIN))
			return
		var/safety = tgui_alert(usr, "Удалить сообщение или заметку?", null, list("Да", "Нет"));
		if(!can_continue_admin_action(action_client, R_ADMIN))
			return
		if (safety == "Да")
			var/message_id = href_list["deletemessageempty"]
			delete_message(message_id, browse = TRUE)

	else if(href_list["editmessage"])
		if(!check_rights(R_ADMIN))
			return
		var/message_id = href_list["editmessage"]
		edit_message(message_id)

	else if(href_list["editmessageempty"])
		if(!check_rights(R_ADMIN))
			return
		var/message_id = href_list["editmessageempty"]
		edit_message(message_id, browse = 1)

	else if(href_list["editmessageexpiry"])
		if(!check_rights(R_ADMIN))
			return
		var/message_id = href_list["editmessageexpiry"]
		edit_message_expiry(message_id)

	else if(href_list["editmessageexpiryempty"])
		if(!check_rights(R_ADMIN))
			return
		var/message_id = href_list["editmessageexpiryempty"]
		edit_message_expiry(message_id, browse = 1)

	else if(href_list["editmessageseverity"])
		if(!check_rights(R_ADMIN))
			return
		var/message_id = href_list["editmessageseverity"]
		edit_message_severity(message_id)

	else if(href_list["secretmessage"])
		if(!check_rights(R_ADMIN))
			return
		var/message_id = href_list["secretmessage"]
		toggle_message_secrecy(message_id)

	else if(href_list["searchmessages"])
		if(!check_rights(R_ADMIN))
			return
		var/target = href_list["searchmessages"]
		browse_messages(index = target)

	else if(href_list["nonalpha"])
		if(!check_rights(R_ADMIN))
			return
		var/target = href_list["nonalpha"]
		target = text2num(target)
		browse_messages(index = target)

	else if(href_list["showmessages"])
		if(!check_rights(R_ADMIN))
			return
		var/target = href_list["showmessages"]
		browse_messages(index = target)

	else if(href_list["showmemo"])
		if(!check_rights(R_ADMIN))
			return
		browse_messages("memo")

	else if(href_list["showwatch"])
		if(!check_rights(R_ADMIN))
			return
		browse_messages("watchlist entry")

	else if(href_list["showwatchfilter"])
		if(!check_rights(R_ADMIN))
			return
		browse_messages("watchlist entry", filter = 1)

	else if(href_list["showmessageckey"])
		if(!check_rights(R_ADMIN))
			return
		var/target = href_list["showmessageckey"]
		var/agegate = TRUE
		if (href_list["showall"])
			agegate = FALSE
		browse_messages(target_ckey = target, agegate = agegate)

	else if(href_list["showmessageckeylinkless"])
		var/target = href_list["showmessageckeylinkless"]
		browse_messages(target_ckey = target, linkless = 1)

	else if(href_list["messageedits"])
		if(!check_rights(R_ADMIN))
			return
		var/datum/db_query/query_get_message_edits = SSdbcore.NewQuery(
			"SELECT edits FROM [format_table_name("messages")] WHERE id = :message_id",
			list("message_id" = href_list["messageedits"])
		)
		if(!query_get_message_edits.warn_execute())
			qdel(query_get_message_edits)
			return
		if(!can_continue_admin_action(action_client, R_ADMIN))
			qdel(query_get_message_edits)
			return
		if(query_get_message_edits.NextRow())
			var/edit_log = format_admin_message_text(query_get_message_edits.item[1])
			// The edit log historically stores these two separators alongside the text.
			edit_log = replacetext(edit_log, "&lt;br&gt;", "<br>")
			edit_log = replacetext(edit_log, "&lt;hr&gt;", "<hr>")
			if(!QDELETED(usr))
				var/datum/browser/browser = new(action_client, "Note edits", "Note edits")
				browser.set_content(edit_log)
				browser.open()
		qdel(query_get_message_edits)

	else if(href_list["newban"])
		if(!check_rights(R_BAN))
			return

		var/mob/M = locate(href_list["newban"])
		if(!ismob(M))
			return

		if(M.client && M.client.holder)
			return	//admins cannot be banned. Even if they could, the ban doesn't affect them anyway

		var/list/ban_target = list("ckey" = resolve_mob_ban_ckey(M), "client" = M.client, "has_client" = !!M.client)
		var/target_computerid = M.client?.computer_id || M.computer_id
		var/target_ip = M.client?.address || M.lastKnownIP
		var/client/target_client = M.client
		var/admin_key = action_client.key
		var/admin_ckey = action_client.ckey
		var/actor_log = key_name(action_client)
		var/actor_admin = key_name_admin(action_client)
		var/target_log = key_name(M)
		var/target_admin = key_name_admin(M)
		var/ban_type = tgui_alert(usr, "Временно заблокировать [M.key]?", null, list("Да", "Нет", "Отмена"))
		if(!can_continue_new_ban(action_client, M, ban_target))
			return
		switch(ban_type)
			if("Да")
				var/mins = tgui_input_number(usr, "На какой срок (в минутах)?", "Срок блокировки", 1440)
				if(!can_continue_new_ban(action_client, M, ban_target))
					return
				if(mins <= 0)
					to_chat(usr, "<span class='danger'>[mins] is not a valid duration.</span>")
					return
				var/reason = tgui_input_text(usr, "Укажите причину блокировки [M.key].", "Причина", multiline = TRUE, trim_input = FALSE)
				if(!reason || !can_continue_new_ban(action_client, M, ban_target))
					return
				if(!persist_new_ban(action_client, M, ban_target, target_computerid, target_ip, reason, mins))
					to_chat(usr, "<span class='danger'>Failed to apply ban.</span>")
					return
				ban_unban_log_save("[actor_log] has banned [target_log]. - Reason: [reason] - This will be removed in [mins] minutes.")
				to_chat(target_client, "<span class='boldannounce'><BIG>You have been banned by [admin_key].\nReason: [reason]</BIG></span>")
				to_chat(target_client, "<span class='danger'>This is a temporary ban, it will be removed in [mins] minutes. The round ID is [GLOB.round_id].</span>")
				var/bran = CONFIG_GET(string/banappeals)
				if(bran)
					to_chat(target_client, "<span class='danger'>To try to resolve this matter head to [bran]</span>")
				else
					to_chat(target_client, "<span class='danger'>No ban appeals URL has been set.</span>")
				log_admin_private("[actor_log] has banned [target_log].\nReason: [reason]\nThis will be removed in [mins] minutes.")
				var/msg = "<span class='adminnotice'>[actor_admin] has banned [target_admin].\nReason: [reason]\nThis will be removed in [mins] minutes.</span>"
				message_admins(msg)
				var/datum/admin_help/target_ticket = target_client?.current_ticket
				if(!QDELETED(target_ticket))
					target_ticket.Resolve(actor_admin, actor_ckey = admin_ckey, actor_key = admin_key)
				if(target_client)
					qdel(target_client)
			if("Нет")
				var/reason = tgui_input_text(usr, "Укажите причину блокировки [M.key].", "Причина", multiline = TRUE, trim_input = FALSE)
				if(!reason || !can_continue_new_ban(action_client, M, ban_target))
					return
				var/ip_ban = tgui_alert(usr, "Заблокировать IP-адрес?", null, list("Да", "Нет", "Отмена"))
				if(!(ip_ban in list("Да", "Нет")) || !can_continue_new_ban(action_client, M, ban_target))
					return
				if(!persist_new_ban(action_client, M, ban_target, target_computerid, target_ip, reason, -1, permanent = TRUE, record_ip = ip_ban == "Да"))
					to_chat(usr, "<span class='danger'>Failed to apply ban.</span>")
					return
				to_chat(target_client, "<span class='boldannounce'><BIG>You have been banned by [admin_key].\nReason: [reason]</BIG></span>")
				to_chat(target_client, "<span class='danger'>This is a permanent ban. The round ID is [GLOB.round_id].</span>")
				var/bran = CONFIG_GET(string/banappeals)
				if(bran)
					to_chat(target_client, "<span class='danger'>To try to resolve this matter head to [bran]</span>")
				else
					to_chat(target_client, "<span class='danger'>No ban appeals URL has been set.</span>")
				ban_unban_log_save("[actor_log] has permabanned [target_log]. - Reason: [reason] - This is a permanent ban.")
				log_admin_private("[actor_log] has banned [target_log].\nReason: [reason]\nThis is a permanent ban.")
				var/msg = "<span class='adminnotice'>[actor_admin] has banned [target_admin].\nReason: [reason]\nThis is a permanent ban.</span>"
				message_admins(msg)
				var/datum/admin_help/target_ticket = target_client?.current_ticket
				if(!QDELETED(target_ticket))
					target_ticket.Resolve(actor_admin, actor_ckey = admin_ckey, actor_key = admin_key)
				if(target_client)
					qdel(target_client)
			if("Отмена")
				return

	else if(href_list["mute"])
		if(!check_rights(R_ADMIN))
			return
		cmd_admin_mute(href_list["mute"], text2num(href_list["mute_type"]))

	else if(href_list["c_mode"])
		return HandleCMode()

	else if(href_list["f_secret"])
		return HandleFSecret()

	else if(href_list["f_dynamic_roundstart"])
		if(!check_rights(R_ADMIN))
			return
		if(SSticker?.mode)
			return tgui_alert(usr, "The game has already started.")
		var/roundstart_rules = list()
		for (var/rule in subtypesof(/datum/dynamic_ruleset/roundstart))
			var/datum/dynamic_ruleset/roundstart/newrule = new rule()
			roundstart_rules[newrule.name] = newrule
		var/added_rule = tgui_input_list(usr, "Какой сценарий назначить принудительно? Ограничения угрозы и онлайна будут проигнорированы.", "Принудительный сценарий начала раунда", sort_list(roundstart_rules))
		if (added_rule)
			GLOB.dynamic_forced_roundstart_ruleset += roundstart_rules[added_rule]
			log_admin("[key_name(usr)] set [added_rule] to be a forced roundstart ruleset.")
			message_admins("[key_name(usr)] set [added_rule] to be a forced roundstart ruleset.", 1)
			Game()

	else if(href_list["f_dynamic_roundstart_clear"])
		if(!check_rights(R_ADMIN))
			return
		GLOB.dynamic_forced_roundstart_ruleset = list()
		Game()
		log_admin("[key_name(usr)] cleared the rigged roundstart rulesets. The mode will pick them as normal.")
		message_admins("[key_name(usr)] cleared the rigged roundstart rulesets. The mode will pick them as normal.", 1)

	else if(href_list["f_dynamic_roundstart_remove"])
		if(!check_rights(R_ADMIN))
			return
		var/datum/dynamic_ruleset/roundstart/rule = locate(href_list["f_dynamic_roundstart_remove"])
		GLOB.dynamic_forced_roundstart_ruleset -= rule
		Game()
		log_admin("[key_name(usr)] removed [rule] from the forced roundstart rulesets.")
		message_admins("[key_name(usr)] removed [rule] from the forced roundstart rulesets.", 1)

	else if (href_list["f_dynamic_options"])
		if(!check_rights(R_ADMIN))
			return

		if(SSticker?.mode)
			return tgui_alert(usr, "The game has already started.")

		dynamic_mode_options(usr)

	else if(href_list["director_panel"])
		if(!check_rights(R_ADMIN))
			return

		var/datum/director_panel/panel = new
		panel.ui_interact(usr)
	/* BLUEMOON REMOVAL START - мы используем GLOB.round_type
	else if(href_list["f_dynamic_force_extended"])
		if(!check_rights(R_ADMIN))
			return

		GLOB.dynamic_forced_extended = !GLOB.dynamic_forced_extended
		log_admin("[key_name(usr)] set 'forced_extended' to [GLOB.dynamic_forced_extended].")
		message_admins("[key_name(usr)] set 'forced_extended' to [GLOB.dynamic_forced_extended].")
		dynamic_mode_options(usr)
	/ BLUEMOON REMOVAL END */
	else if(href_list["f_dynamic_no_stacking"])
		if(!check_rights(R_ADMIN))
			return

		GLOB.dynamic_no_stacking = !GLOB.dynamic_no_stacking
		log_admin("[key_name(usr)] set 'no_stacking' to [GLOB.dynamic_no_stacking].")
		message_admins("[key_name(usr)] set 'no_stacking' to [GLOB.dynamic_no_stacking].")
		dynamic_mode_options(usr)
//BLUEMOON ADDITION START
	else if(href_list["f_round_type"])
		if(!check_rights(R_ADMIN))
			return

		var/chosen_type = tgui_input_list(usr, "Выберите вариант динамического режима.", "Тип раунда", list(ROUNDTYPE_DYNAMIC_TEAMBASED, ROUNDTYPE_DYNAMIC_HARD, ROUNDTYPE_DYNAMIC_MEDIUM, ROUNDTYPE_DYNAMIC_LIGHT, ROUNDTYPE_EXTENDED))
		if(!chosen_type)
			return
		GLOB.round_type = chosen_type
		GLOB.master_mode = chosen_type
		SSvote.update_round_rotation_eligibility()

		log_admin("[key_name(usr)] изменяет режим игры на [chosen_type].")
		to_chat(world, "<span class='adminnotice'><b>Выставлен режим [GLOB.master_mode].</b></span>")

		dynamic_mode_options(usr)
//BLUEMOON ADDITION END
	else if(href_list["f_dynamic_stacking_limit"])
		if(!check_rights(R_ADMIN))
			return

		var/stacking_limit = tgui_input_number(usr, "Задайте порог угрозы, после которого разрешены одновременные сценарии завершения раунда.", "Порог совмещения сценариев", null)
		if(isnull(stacking_limit) || !can_continue_admin_action(action_client, R_ADMIN))
			return
		GLOB.dynamic_stacking_limit = stacking_limit
		log_admin("[key_name(usr)] set 'stacking_limit' to [GLOB.dynamic_stacking_limit].")
		message_admins("[key_name(usr)] set 'stacking_limit' to [GLOB.dynamic_stacking_limit].")
		dynamic_mode_options(usr)

	else if(href_list["f_dynamic_forced_threat"])
		if(!check_rights(R_ADMIN))
			return

		if(SSticker?.mode)
			return tgui_alert(usr, "The game has already started.")

		var/new_value = tgui_input_number(usr, "Введите принудительный уровень угрозы для динамического режима.", "Принудительный уровень угрозы")
		if(isnull(new_value) || !can_continue_admin_action(action_client, R_ADMIN) || SSticker?.mode)
			return
		if (new_value > 100)
			return tgui_alert(usr, "The value must be be under 100.")
		GLOB.dynamic_forced_threat_level = new_value

		log_admin("[key_name(usr)] set 'forced_threat_level' to [GLOB.dynamic_forced_threat_level].")
		message_admins("[key_name(usr)] set 'forced_threat_level' to [GLOB.dynamic_forced_threat_level].")
		dynamic_mode_options(usr)

	else if(href_list["c_mode2"])
		if(!check_rights(R_ADMIN|R_SERVER))
			return

		if (SSticker.HasRoundStarted())
			return tgui_alert(usr, "Игра уже началась.", null, list("Ok"))
		GLOB.master_mode = href_list["c_mode2"]
		log_admin("[key_name(usr)] set the mode as [GLOB.master_mode].")
		message_admins("<span class='adminnotice'>[key_name_admin(usr)] set the mode as [GLOB.master_mode].</span>")
		to_chat(world, "<span class='adminnotice'><b>The mode is now: [GLOB.master_mode]</b></span>")
		Game() // updates the main game menu
		SSticker.save_mode(GLOB.master_mode)
		HandleCMode()

	else if(href_list["f_secret2"])
		if(!check_rights(R_ADMIN|R_SERVER))
			return

		if(SSticker.HasRoundStarted())
			return tgui_alert(usr, "Игра уже началась.", null, list("Ok"))
		if(GLOB.master_mode != "secret")
			return tgui_alert(usr, "Режим игры должен быть секретным!", null, list("Ok"))
		GLOB.secret_force_mode = href_list["f_secret2"]
		log_admin("[key_name(usr)] set the forced secret mode as [GLOB.secret_force_mode].")
		message_admins("<span class='adminnotice'>[key_name_admin(usr)] set the forced secret mode as [GLOB.secret_force_mode].</span>")
		Game() // updates the main game menu
		HandleFSecret()

	else if(href_list["monkeyone"])
		if(!check_rights(R_SPAWN))
			return

		var/mob/living/carbon/human/H = locate(href_list["monkeyone"])
		if(!istype(H))
			to_chat(usr, "This can only be used on instances of type /mob/living/carbon/human.")
			return

		log_admin("[key_name(usr)] attempting to monkeyize [key_name(H)].")
		message_admins("<span class='adminnotice'>[key_name_admin(usr)] attempting to monkeyize [key_name_admin(H)].</span>")
		H.monkeyize()

	else if(href_list["humanone"])
		if(!check_rights(R_SPAWN))
			return

		var/mob/living/carbon/monkey/Mo = locate(href_list["humanone"])
		if(!istype(Mo))
			to_chat(usr, "This can only be used on instances of type /mob/living/carbon/monkey.")
			return

		log_admin("[key_name(usr)] attempting to humanize [key_name(Mo)].")
		message_admins("<span class='adminnotice'>[key_name_admin(usr)] attempting to humanize [key_name_admin(Mo)].</span>")
		Mo.humanize()

	else if(href_list["corgione"])
		if(!check_rights(R_SPAWN))
			return

		var/mob/living/carbon/human/H = locate(href_list["corgione"])
		if(!istype(H))
			to_chat(usr, "This can only be used on instances of type /mob/living/carbon/human.")
			return

		log_admin("[key_name(usr)] attempting to corgize [key_name(H)].")
		message_admins("<span class='adminnotice'>[key_name_admin(usr)] attempting to corgize [key_name_admin(H)].</span>")
		H.corgize()


	else if(href_list["forcespeech"])
		if(!check_rights(R_FUN))
			return

		var/mob/M = locate(href_list["forcespeech"])
		if(!ismob(M))
			to_chat(usr, "this can only be used on instances of type /mob.")

		var/speech = tgui_input_text(usr, "Что скажет [key_name(M)]?", "Принудительная речь", "", trim_input = FALSE) // Санитизация выполняется в say().
		if(!speech)
			return
		M.say(speech, forced = "admin speech")
		speech = sanitize(speech) // Nah, we don't trust them
		log_admin("[key_name(usr)] forced [key_name(M)] to say: [speech]")
		message_admins("<span class='adminnotice'>[key_name_admin(usr)] forced [key_name_admin(M)] to say: [speech]</span>")

	else if(href_list["makeeligible"])
		if(!check_rights(R_ADMIN))
			return
		var/mob/M = locate(href_list["makeeligible"])
		if(!ismob(M))
			to_chat(usr, "this can only be used on instances of type /mob.")
		if(M.ckey in GLOB.client_ghost_timeouts)
			GLOB.client_ghost_timeouts -= M.ckey

	else if(href_list["sendtoprison"])
		if(!check_rights(R_ADMIN))
			return

		var/mob/M = locate(href_list["sendtoprison"])
		if(!ismob(M))
			to_chat(usr, "This can only be used on instances of type /mob.")
			return
		if(isAI(M))
			to_chat(usr, "This cannot be used on instances of type /mob/living/silicon/ai.")
			return

		if(tgui_alert(usr, "Отправить [key_name(M)] в тюрьму?", "Сообщение", list("Yes", "No")) != "Yes")
			return

		M.forceMove(pick(GLOB.prisonwarp))
		to_chat(M, "<span class='adminnotice'>You have been sent to Prison!</span>")

		log_admin("[key_name(usr)] has sent [key_name(M)] to Prison!")
		message_admins("[key_name_admin(usr)] has sent [key_name_admin(M)] to Prison!")

	else if(href_list["sendbacktolobby"])
		if(!check_rights(R_ADMIN))
			return

		var/mob/M = locate(href_list["sendbacktolobby"])

		if(!isobserver(M))
			to_chat(usr, "<span class='notice'>You can only send ghost players back to the Lobby.</span>")
			return

		if(!M.client)
			to_chat(usr, "<span class='warning'>[M] doesn't seem to have an active client.</span>")
			return

		if(tgui_alert(usr, "Вернуть [key_name(M)] в лобби?", "Сообщение", list("Yes", "No")) != "Yes")
			return

		log_admin("[key_name(usr)] has sent [key_name(M)] back to the Lobby, removing their respawn restrictions if they existed.")
		message_admins("[key_name(usr)] has sent [key_name(M)] back to the Lobby, removing their respawn restrictions if they existed.")

		var/mob/dead/new_player/NP = new()
		NP.ckey = M.ckey
		qdel(M)
		if(GLOB.preferences_datums[NP.ckey])
			var/datum/preferences/P = GLOB.preferences_datums[NP.ckey]
			P.respawn_restrictions_active = FALSE

	else if(href_list["tdome1"])
		if(!check_rights(R_FUN))
			return

		if(tgui_alert(usr, "Подтвердить?", "Сообщение", list("Yes", "No")) != "Yes")
			return

		var/mob/M = locate(href_list["tdome1"])
		if(!isliving(M))
			to_chat(usr, "This can only be used on instances of type /mob/living.")
			return
		if(isAI(M))
			to_chat(usr, "This cannot be used on instances of type /mob/living/silicon/ai.")
			return
		var/mob/living/L = M

		for(var/obj/item/I in L)
			L.dropItemToGround(I, TRUE)

		L.Unconscious(100)
		sleep(5)
		L.forceMove(pick(GLOB.tdome1))
		spawn(50)
			to_chat(L, "<span class='adminnotice'>You have been sent to the Thunderdome.</span>")
		log_admin("[key_name(usr)] has sent [key_name(L)] to the thunderdome. (Team 1)")
		message_admins("[key_name_admin(usr)] has sent [key_name_admin(L)] to the thunderdome. (Team 1)")

	else if(href_list["tdome2"])
		if(!check_rights(R_FUN))
			return

		if(tgui_alert(usr, "Подтвердить?", "Сообщение", list("Yes", "No")) != "Yes")
			return

		var/mob/M = locate(href_list["tdome2"])
		if(!isliving(M))
			to_chat(usr, "This can only be used on instances of type /mob/living.")
			return
		if(isAI(M))
			to_chat(usr, "This cannot be used on instances of type /mob/living/silicon/ai.")
			return
		var/mob/living/L = M

		for(var/obj/item/I in L)
			L.dropItemToGround(I, TRUE)

		L.Unconscious(100)
		sleep(5)
		L.forceMove(pick(GLOB.tdome2))
		spawn(50)
			to_chat(L, "<span class='adminnotice'>You have been sent to the Thunderdome.</span>")
		log_admin("[key_name(usr)] has sent [key_name(L)] to the thunderdome. (Team 2)")
		message_admins("[key_name_admin(usr)] has sent [key_name_admin(L)] to the thunderdome. (Team 2)")

	else if(href_list["tdomeadmin"])
		if(!check_rights(R_FUN))
			return

		if(tgui_alert(usr, "Подтвердить?", "Сообщение", list("Yes", "No")) != "Yes")
			return

		var/mob/M = locate(href_list["tdomeadmin"])
		if(!isliving(M))
			to_chat(usr, "This can only be used on instances of type /mob/living.")
			return
		if(isAI(M))
			to_chat(usr, "This cannot be used on instances of type /mob/living/silicon/ai.")
			return
		var/mob/living/L = M

		L.Unconscious(100)
		sleep(5)
		L.forceMove(pick(GLOB.tdomeadmin))
		spawn(50)
			to_chat(L, "<span class='adminnotice'>You have been sent to the Thunderdome.</span>")
		log_admin("[key_name(usr)] has sent [key_name(L)] to the thunderdome. (Admin.)")
		message_admins("[key_name_admin(usr)] has sent [key_name_admin(L)] to the thunderdome. (Admin.)")

	else if(href_list["tdomeobserve"])
		if(!check_rights(R_FUN))
			return

		if(tgui_alert(usr, "Подтвердить?", "Сообщение", list("Yes", "No")) != "Yes")
			return

		var/mob/M = locate(href_list["tdomeobserve"])
		if(!isliving(M))
			to_chat(usr, "This can only be used on instances of type /mob/living.")
			return
		if(isAI(M))
			to_chat(usr, "This cannot be used on instances of type /mob/living/silicon/ai.")
			return
		var/mob/living/L = M

		for(var/obj/item/I in L)
			L.dropItemToGround(I, TRUE)

		if(ishuman(L))
			var/mob/living/carbon/human/observer = L
			observer.equip_to_slot_or_del(new /obj/item/clothing/under/suit/black(observer), ITEM_SLOT_ICLOTHING)
			observer.equip_to_slot_or_del(new /obj/item/clothing/shoes/sneakers/black(observer), ITEM_SLOT_FEET)
		L.Unconscious(100)
		sleep(5)
		L.forceMove(pick(GLOB.tdomeobserve))
		spawn(50)
			to_chat(L, "<span class='adminnotice'>You have been sent to the Thunderdome.</span>")
		log_admin("[key_name(usr)] has sent [key_name(L)] to the thunderdome. (Observer.)")
		message_admins("[key_name_admin(usr)] has sent [key_name_admin(L)] to the thunderdome. (Observer.)")

	else if(href_list["revive"])
		if(!check_rights(R_ADMIN))
			return

		var/mob/living/L = locate(href_list["revive"])
		if(!istype(L))
			to_chat(usr, "This can only be used on instances of type /mob/living.")
			return

		L.revive(full_heal = 1, admin_revive = 1)
		message_admins("<span class='danger'>Admin [key_name_admin(usr)] healed / revived [key_name_admin(L)]!</span>")
		log_admin("[key_name(usr)] healed / Revived [key_name(L)].")

	else if(href_list["makeai"])
		if(!check_rights(R_SPAWN))
			return

		var/mob/living/carbon/human/H = locate(href_list["makeai"])
		if(!istype(H))
			to_chat(usr, "This can only be used on instances of type /mob/living/carbon/human.")
			return

		message_admins("<span class='danger'>Admin [key_name_admin(usr)] AIized [key_name_admin(H)]!</span>")
		log_admin("[key_name(usr)] AIized [key_name(H)].")
		H.AIize()

	else if(href_list["makealien"])
		if(!check_rights(R_SPAWN))
			return

		var/mob/living/carbon/human/H = locate(href_list["makealien"])
		if(!istype(H))
			to_chat(usr, "This can only be used on instances of type /mob/living/carbon/human.")
			return

		usr.client.cmd_admin_alienize(H)

	else if(href_list["makeslime"])
		if(!check_rights(R_SPAWN))
			return

		var/mob/living/carbon/human/H = locate(href_list["makeslime"])
		if(!istype(H))
			to_chat(usr, "This can only be used on instances of type /mob/living/carbon/human.")
			return

		usr.client.cmd_admin_slimeize(H)

	else if(href_list["makeblob"])
		if(!check_rights(R_SPAWN))
			return

		var/mob/living/carbon/human/H = locate(href_list["makeblob"])
		if(!istype(H))
			to_chat(usr, "This can only be used on instances of type /mob/living/carbon/human.")
			return

		usr.client.cmd_admin_blobize(H)


	else if(href_list["makerobot"])
		if(!check_rights(R_SPAWN))
			return

		var/mob/living/carbon/human/H = locate(href_list["makerobot"])
		if(!istype(H))
			to_chat(usr, "This can only be used on instances of type /mob/living/carbon/human.")
			return

		usr.client.cmd_admin_robotize(H)

	else if(href_list["makeanimal"])
		if(!check_rights(R_SPAWN))
			return

		var/mob/M = locate(href_list["makeanimal"])
		if(isnewplayer(M))
			to_chat(usr, "This cannot be used on instances of type /mob/dead/new_player.")
			return

		usr.client.cmd_admin_animalize(M)

	else if(href_list["adminplayeropts"])
		var/mob/M = locate(href_list["adminplayeropts"])
		show_player_panel(M)

	else if(href_list["adminplayerobservefollow"])
		if(!isobserver(usr) && !check_rights(R_ADMIN))
			return

		var/atom/movable/AM = locate(href_list["adminplayerobservefollow"])

		var/client/C = usr.client
		if(!isobserver(usr) && !C.admin_ghost())
			return
		var/mob/dead/observer/A = C.mob
		A.ManualFollow(AM)

	else if(href_list["admingetmovable"])
		if(!check_rights(R_ADMIN))
			return

		var/atom/movable/AM = locate(href_list["admingetmovable"])
		if(QDELETED(AM))
			return
		AM.forceMove(get_turf(usr))

	else if(href_list["adminplayerobservecoodjump"])
		if(!isobserver(usr) && !check_rights(R_ADMIN))
			return

		var/x = text2num(href_list["X"])
		var/y = text2num(href_list["Y"])
		var/z = text2num(href_list["Z"])

		var/client/C = usr.client
		if(!isobserver(usr) && !C.admin_ghost())
			return
		sleep(2)
		C.jumptocoord(x,y,z)

	else if(href_list["adminchecklaws"])
		if(!check_rights(R_ADMIN))
			return
		output_ai_laws()

	else if(href_list["admincheckdevilinfo"])
		if(!check_rights(R_ADMIN))
			return
		var/mob/M = locate(href_list["admincheckdevilinfo"])
		output_devil_info(M)

	else if(href_list["adminmoreinfo"])
		var/mob/M = locate(href_list["adminmoreinfo"]) in GLOB.mob_list
		if(!ismob(M))
			to_chat(usr, "This can only be used on instances of type /mob.")
			return

		var/location_description = ""
		var/special_role_description = ""
		var/health_description = ""
		var/gender_description = ""
		var/turf/T = get_turf(M)

		//Location
		if(isturf(T))
			if(isarea(T.loc))
				location_description = "([M.loc == T ? "at coordinates " : "in [M.loc] at coordinates "] [T.x], [T.y], [T.z] in area <b>[T.loc]</b>)"
			else
				location_description = "([M.loc == T ? "at coordinates " : "in [M.loc] at coordinates "] [T.x], [T.y], [T.z])"

		//Job + antagonist
		if(M.mind)
			special_role_description = "Role: <b>[M.mind.assigned_role]</b>; Antagonist: <font color='red'><b>[M.mind.special_role]</b></font>"
		else
			special_role_description = "Role: <i>Mind datum missing</i> Antagonist: <i>Mind datum missing</i>"

		//Health
		if(isliving(M))
			var/mob/living/L = M
			var/status
			switch (M.stat)
				if(CONSCIOUS)
					status = "Alive"
				if(SOFT_CRIT)
					status = "<font color='orange'><b>Dying</b></font>"
				if(UNCONSCIOUS)
					status = "<font color='orange'><b>[L.InCritical() ? "Unconscious and Dying" : "Unconscious"]</b></font>"
				if(DEAD)
					status = "<font color='red'><b>Dead</b></font>"
			health_description = "Status = [status]"
			health_description += "<BR>Oxy: [L.getOxyLoss()] - Tox: [L.getToxLoss()] - Fire: [L.getFireLoss()] - Brute: [L.getBruteLoss()] - Clone: [L.getCloneLoss()] - Brain: [L.getOrganLoss(ORGAN_SLOT_BRAIN)] - Stamina: [L.getStaminaLoss()]"
		else
			health_description = "This mob type has no health to speak of."

		//Gender
		switch(M.gender)
			if(MALE,FEMALE)
				gender_description = "[M.gender]"
			else
				gender_description = "<font color='red'><b>[M.gender]</b></font>"

		var/admininfo = ""
		admininfo += "<center><b>Info про [M.name]:</b></center>"
		admininfo += "<br><b>Mob type</b> = [M.type];<br><b>Gender</b> = [gender_description];<br><b>Damage</b> = [health_description]"
		admininfo += "<br><b>Имена:</b>"
		admininfo += "<br><span style='margin-left:12px;'>Name = <b>[M.name]</b>;</span>"
		admininfo += "<br><span style='margin-left:12px;'>Real_name = [M.real_name];</span>"
		admininfo += "<br><span style='margin-left:12px;'>Mind_name = [M.mind?"[M.mind.name]":""];</span>"
		admininfo += "<br><span style='margin-left:12px;'>Key = <b>[M.key]</b>;</span>"
		admininfo += "<br><b>Location</b> = [location_description];"
		admininfo += "<br>[special_role_description]"
		admininfo += "<br><center>[ADMIN_FULLMONTY_NONAME(M)]</center>"
		to_chat(src.owner, examine_block(admininfo))

	else if(href_list["addjobslot"])
		if(!check_rights(R_ADMIN))
			return

		var/Add = href_list["addjobslot"]

		for(var/datum/job/job in SSjob.occupations)
			if(job.title == Add)
				job.total_positions += 1
				break

		src.manage_free_slots()


	else if(href_list["customjobslot"])
		if(!check_rights(R_ADMIN))
			return

		var/Add = href_list["customjobslot"]

		for(var/datum/job/job in SSjob.occupations)
			if(job.title == Add)
				var/newtime = null
				newtime = tgui_input_number(usr, "Сколько должностных мест требуется?", "Добавление мест", text2num("[newtime]"))
				if(!newtime)
					to_chat(src.owner, "Setting to amount of positions filled for the job")
					job.total_positions = job.current_positions
					break
				job.total_positions = newtime

		src.manage_free_slots()

	else if(href_list["removejobslot"])
		if(!check_rights(R_ADMIN))
			return

		var/Remove = href_list["removejobslot"]

		for(var/datum/job/job in SSjob.occupations)
			if(job.title == Remove && job.total_positions - job.current_positions > 0)
				job.total_positions -= 1
				break

		src.manage_free_slots()

	else if(href_list["unlimitjobslot"])
		if(!check_rights(R_ADMIN))
			return

		var/Unlimit = href_list["unlimitjobslot"]

		for(var/datum/job/job in SSjob.occupations)
			if(job.title == Unlimit)
				job.total_positions = -1
				break

		src.manage_free_slots()

	else if(href_list["limitjobslot"])
		if(!check_rights(R_ADMIN))
			return

		var/Limit = href_list["limitjobslot"]

		for(var/datum/job/job in SSjob.occupations)
			if(job.title == Limit)
				job.total_positions = job.current_positions
				break

		src.manage_free_slots()


	else if(href_list["adminspawncookie"])
		if(!check_rights(R_ADMIN|R_FUN))
			return

		var/mob/living/carbon/human/H = locate(href_list["adminspawncookie"])
		if(!ishuman(H))
			to_chat(usr, "This can only be used on instances of type /mob/living/carbon/human.")
			return
		//let's keep it simple
		//milk to plasmemes and skeletons, meat to lizards, electricity bars to ethereals, cookies to everyone else
		var/cookiealt = /obj/item/reagent_containers/food/snacks/cookie
		if(isskeleton(H))
			cookiealt = /obj/item/reagent_containers/food/condiment/milk
		else if(isplasmaman(H))
			cookiealt = /obj/item/reagent_containers/food/condiment/milk
		else if(isethereal(H))
			cookiealt = /obj/item/reagent_containers/food/snacks/energybar
		else if(islizard(H))
			cookiealt = /obj/item/reagent_containers/food/snacks/meat/slab
		var/obj/item/cookie = new cookiealt(H)
		if(H.put_in_hands(cookie))
			H.update_inv_hands()
		else
			qdel(cookie)
			log_admin("[key_name(H)] has their hands full, so they did not receive their cookie, spawned by [key_name(src.owner)].")
			message_admins("[key_name(H)] has their hands full, so they did not receive their cookie, spawned by [key_name(src.owner)].")
			return

		log_admin("[key_name(H)] got their cookie, spawned by [key_name(src.owner)].")
		message_admins("[key_name(H)] got their cookie, spawned by [key_name(src.owner)].")
		SSblackbox.record_feedback("amount", "admin_cookies_spawned", 1)
		to_chat(H, "<span class='adminnotice'>Your prayers have been answered!! You received the <b>best cookie</b>!</span>")
		SEND_SOUND(H, sound('sound/effects/pray_chaplain.ogg'))

	else if (href_list["adminpopup"])
		if (!check_rights(R_ADMIN))
			return

		var/message = tgui_input_text(owner, "Вместе со всплывающим окном игрок получит сообщение, на которое сможет ответить. Введите его текст.", "Сообщение", trim_input = FALSE)
		if (!message)
			to_chat(owner, span_notice("Popup cancelled."))
			return

		var/client/target = locate(href_list["adminpopup"])
		if (!istype(target))
			to_chat(owner, span_notice("The mob doesn't exist anymore!"))
			return

		give_admin_popup(target, owner, message)

	else if(href_list["adminsmite"])
		if(!check_rights(R_ADMIN|R_FUN))
			return

		var/mob/living/carbon/human/H = locate(href_list["adminsmite"]) in GLOB.mob_list
		if(!H || !istype(H))
			to_chat(usr, "This can only be used on instances of type /mob/living/carbon/human")
			return

		usr.client.smite(H)

	else if(href_list["CentComReply"])
		if(!check_rights(R_ADMIN))
			return

		var/mob/M = locate(href_list["CentComReply"])
		usr.client.cmd_admin_subtle_headset_message(M, RADIO_CHANNEL_CENTCOM)

	else if(href_list["SyndicateReply"])
		if(!check_rights(R_ADMIN))
			return

		var/mob/M = locate(href_list["SyndicateReply"])
		usr.client.cmd_admin_subtle_headset_message(M, RADIO_CHANNEL_SYNDICATE)

//ambition start
	else if(href_list["ObjectiveRequest"])
		if(!check_rights(R_ADMIN))
			return
		var/datum/mind/requesting_mind = locate(href_list["ObjectiveRequest"])
		if(!istype(requesting_mind) || QDELETED(requesting_mind))
			to_chat(usr, "<span class='warning'>This mind reference is no longer valid. It has probably since been destroyed.</span>")
			return
		requesting_mind.do_edit_objectives_ambitions()
		return
//ambition end


	else if(href_list["reject_custom_name"])
		if(!check_rights(R_ADMIN))
			return
		var/obj/item/station_charter/charter = locate(href_list["reject_custom_name"])
		if(istype(charter))
			charter.reject_proposed(usr)
	else if(href_list["approve_custom_name"])
		if(!check_rights(R_ADMIN))
			return
		var/obj/item/station_charter/charter = locate(href_list["approve_custom_name"])
		if(istype(charter))
			charter.allow_pass(usr)
	else if(href_list["jumpto"])
		if(!isobserver(usr) && !check_rights(R_ADMIN))
			return

		var/mob/M = locate(href_list["jumpto"])
		usr.client.jumptomob(M)

	else if(href_list["getmob"])
		if(!check_rights(R_ADMIN))
			return

		if(tgui_alert(usr, "Подтвердить?", "Сообщение", list("Yes", "No")) != "Yes")
			return
		var/mob/M = locate(href_list["getmob"])
		usr.client.Getmob(M)

	else if(href_list["sendmob"])
		if(!check_rights(R_ADMIN))
			return

		var/mob/M = locate(href_list["sendmob"])
		usr.client.sendmob(M)

	else if(href_list["narrateto"])
		if(!check_rights(R_ADMIN))
			return

		var/mob/M = locate(href_list["narrateto"])
		usr.client.cmd_admin_direct_narrate(M)

	else if(href_list["subtlemessage"])
		if(!check_rights(R_ADMIN))
			return

		var/mob/M = locate(href_list["subtlemessage"])
		usr.client.cmd_admin_subtle_headset_message(M)

	else if(href_list["individuallog"])
		if(!check_rights(R_ADMIN))
			return

		var/mob/M = locate(href_list["individuallog"]) in GLOB.mob_list
		if(!ismob(M))
			to_chat(usr, "This can only be used on instances of type /mob.")
			return

		var/datum/log_viewer/LV = new(M)
		LV.ui_interact(usr)
	else if(href_list["languagemenu"])
		if(!check_rights(R_ADMIN))
			return

		var/mob/M = locate(href_list["languagemenu"]) in GLOB.mob_list
		if(!ismob(M))
			to_chat(usr, "This can only be used on instances of type /mob.")
			return
		M.get_language_holder().open_language_menu(usr)

	else if(href_list["traitor"])
		if(!check_rights(R_ADMIN))
			return

		if(!SSticker.HasRoundStarted())
			tgui_alert(usr, "Игра ещё не началась!", null, list("Ok"))
			return

		var/mob/M = locate(href_list["traitor"])
		if(!ismob(M))
			var/datum/mind/D = M
			if(!istype(D))
				to_chat(usr, "This can only be used on instances of type /mob and /mind")
				return
			else
				D.traitor_panel()
		else
			show_traitor_panel(M)

	else if(href_list["borgpanel"])
		if(!check_rights(R_ADMIN))
			return

		var/mob/M = locate(href_list["borgpanel"])
		if(!iscyborg(M))
			to_chat(usr, "This can only be used on cyborgs")
		else
			open_borgopanel(M)

	else if(href_list["initmind"])
		if(!check_rights(R_ADMIN))
			return
		var/mob/M = locate(href_list["initmind"])
		if(!ismob(M) || M.mind)
			to_chat(usr, "This can only be used on instances on mindless mobs")
			return
		M.mind_initialize()

	else if(href_list["portals_panel"])
		usr.client.portals_panel()
		return

	else if(href_list["spawn_panel"])
		if(!check_rights(R_SPAWN))
			return
		if(!spawn_panel_instance)
			spawn_panel_instance = new /datum/spawnpanel(usr)
		spawn_panel_instance.ui_interact(usr)
		return

	else if(href_list["dupe_marked_datum"])
		if(!check_rights(R_SPAWN))
			return
		return DuplicateObject(marked_datum, perfectcopy=1, newloc=get_turf(usr))

	else if(href_list["ac_view_wanted"])            //Admin newscaster Topic() stuff be here
		if(!check_rights(R_ADMIN))
			return
		src.admincaster_screen = 18                 //The ac_ prefix before the hrefs stands for AdminCaster.
		src.access_news_network()

	else if(href_list["ac_set_channel_name"])
		if(!check_rights(R_ADMIN))
			return
		src.admincaster_feed_channel.channel_name = stripped_input(usr, "Provide a Feed Channel Name.", "Network Channel Handler", "")
		src.access_news_network()

	else if(href_list["ac_set_channel_lock"])
		if(!check_rights(R_ADMIN))
			return
		src.admincaster_feed_channel.locked = !src.admincaster_feed_channel.locked
		src.access_news_network()

	else if(href_list["ac_submit_new_channel"])
		if(!check_rights(R_ADMIN))
			return
		var/check = 0
		for(var/datum/news/feed_channel/FC in GLOB.news_network.network_channels)
			if(FC.channel_name == src.admincaster_feed_channel.channel_name)
				check = 1
				break
		if(src.admincaster_feed_channel.channel_name == "" || src.admincaster_feed_channel.channel_name == "\[REDACTED\]" || check )
			src.admincaster_screen=7
		else
			var/choice = tgui_alert(usr, "Подтвердите создание новостного канала.", "Управление новостными каналами", list("Confirm", "Cancel"))
			if(choice=="Confirm")
				GLOB.news_network.CreateFeedChannel(src.admincaster_feed_channel.channel_name, src.admin_signature, src.admincaster_feed_channel.locked, 1)
				SSblackbox.record_feedback("tally", "newscaster_channels", 1, src.admincaster_feed_channel.channel_name)
				log_admin("[key_name(usr)] created command feed channel: [src.admincaster_feed_channel.channel_name]!")
				src.admincaster_screen=5
		src.access_news_network()

	else if(href_list["ac_set_channel_receiving"])
		if(!check_rights(R_ADMIN))
			return
		var/list/available_channels = list()
		for(var/datum/news/feed_channel/F in GLOB.news_network.network_channels)
			available_channels += F.channel_name
		var/channel_name = tgui_input_list(usr, "Выберите новостной канал-получатель.", "Управление новостными каналами", available_channels)
		if(isnull(channel_name) || !can_continue_admin_action(action_client, R_ADMIN) || QDELETED(src.admincaster_feed_channel))
			return
		src.admincaster_feed_channel.channel_name = adminscrub(channel_name)
		src.access_news_network()

	else if(href_list["ac_set_new_message"])
		if(!check_rights(R_ADMIN))
			return
		src.admincaster_feed_message.body = adminscrub(stripped_input(usr, "Write your Feed story.", "Network Channel Handler", ""))
		src.access_news_network()

	else if(href_list["ac_submit_new_message"])
		if(!check_rights(R_ADMIN))
			return
		if(src.admincaster_feed_message.returnBody(-1) =="" || src.admincaster_feed_message.returnBody(-1) =="\[REDACTED\]" || src.admincaster_feed_channel.channel_name == "" )
			src.admincaster_screen = 6
		else
			GLOB.news_network.SubmitArticle(src.admincaster_feed_message.returnBody(-1), src.admin_signature, src.admincaster_feed_channel.channel_name, null, 1)
			SSblackbox.record_feedback("amount", "newscaster_stories", 1)
			src.admincaster_screen=4

		for(var/obj/machinery/newscaster/NEWSCASTER in GLOB.allCasters)
			NEWSCASTER.newsAlert(src.admincaster_feed_channel.channel_name)

		log_admin("[key_name(usr)] submitted a feed story to channel: [src.admincaster_feed_channel.channel_name]!")
		src.access_news_network()

	else if(href_list["ac_create_channel"])
		if(!check_rights(R_ADMIN))
			return
		src.admincaster_screen=2
		src.access_news_network()

	else if(href_list["ac_create_feed_story"])
		if(!check_rights(R_ADMIN))
			return
		src.admincaster_screen=3
		src.access_news_network()

	else if(href_list["ac_menu_censor_story"])
		if(!check_rights(R_ADMIN))
			return
		src.admincaster_screen=10
		src.access_news_network()

	else if(href_list["ac_menu_censor_channel"])
		if(!check_rights(R_ADMIN))
			return
		src.admincaster_screen=11
		src.access_news_network()

	else if(href_list["ac_menu_wanted"])
		if(!check_rights(R_ADMIN))
			return
		var/already_wanted = 0
		if(GLOB.news_network.wanted_issue.active)
			already_wanted = 1

		if(already_wanted)
			src.admincaster_wanted_message.criminal  = GLOB.news_network.wanted_issue.criminal
			src.admincaster_wanted_message.body = GLOB.news_network.wanted_issue.body
		src.admincaster_screen = 14
		src.access_news_network()

	else if(href_list["ac_set_wanted_name"])
		if(!check_rights(R_ADMIN))
			return
		src.admincaster_wanted_message.criminal = adminscrub(stripped_input(usr, "Provide the name of the Wanted person.", "Network Security Handler", ""))
		src.access_news_network()

	else if(href_list["ac_set_wanted_desc"])
		if(!check_rights(R_ADMIN))
			return
		src.admincaster_wanted_message.body = adminscrub(stripped_input(usr, "Provide the a description of the Wanted person and any other details you deem important.", "Network Security Handler", ""))
		src.access_news_network()

	else if(href_list["ac_submit_wanted"])
		if(!check_rights(R_ADMIN))
			return
		var/input_param = text2num(href_list["ac_submit_wanted"])
		if(src.admincaster_wanted_message.criminal == "" || src.admincaster_wanted_message.body == "")
			src.admincaster_screen = 16
		else
			var/choice = tgui_alert(usr, "Подтвердите [(input_param==1) ? "создание" : "изменение"] объявления о розыске.", "Управление розыском", list("Confirm", "Cancel"))
			if(choice=="Confirm")
				if(input_param==1)          //If input_param == 1 we're submitting a new wanted issue. At 2 we're just editing an existing one. See the else below
					GLOB.news_network.submitWanted(admincaster_wanted_message.criminal, admincaster_wanted_message.body, admin_signature, null, 1, 1)
					src.admincaster_screen = 15
				else
					GLOB.news_network.submitWanted(admincaster_wanted_message.criminal, admincaster_wanted_message.body, admin_signature)
					src.admincaster_screen = 19
				log_admin("[key_name(usr)] issued a Station-wide Wanted Notification for [src.admincaster_wanted_message.criminal]!")
		src.access_news_network()

	else if(href_list["ac_cancel_wanted"])
		if(!check_rights(R_ADMIN))
			return
		var/choice = tgui_alert(usr, "Подтвердите удаление объявления о розыске.", "Управление розыском", list("Confirm", "Cancel"))
		if(choice=="Confirm")
			GLOB.news_network.deleteWanted()
			src.admincaster_screen=17
		src.access_news_network()

	else if(href_list["ac_censor_channel_author"])
		if(!check_rights(R_ADMIN))
			return
		var/datum/news/feed_channel/FC = locate(href_list["ac_censor_channel_author"])
		FC.toggleCensorAuthor()
		src.access_news_network()

	else if(href_list["ac_censor_channel_story_author"])
		if(!check_rights(R_ADMIN))
			return
		var/datum/news/feed_message/MSG = locate(href_list["ac_censor_channel_story_author"])
		MSG.toggleCensorAuthor()
		src.access_news_network()

	else if(href_list["ac_censor_channel_story_body"])
		if(!check_rights(R_ADMIN))
			return
		var/datum/news/feed_message/MSG = locate(href_list["ac_censor_channel_story_body"])
		MSG.toggleCensorBody()
		src.access_news_network()

	else if(href_list["ac_pick_d_notice"])
		if(!check_rights(R_ADMIN))
			return
		var/datum/news/feed_channel/FC = locate(href_list["ac_pick_d_notice"])
		src.admincaster_feed_channel = FC
		src.admincaster_screen=13
		src.access_news_network()

	else if(href_list["ac_toggle_d_notice"])
		if(!check_rights(R_ADMIN))
			return
		var/datum/news/feed_channel/FC = locate(href_list["ac_toggle_d_notice"])
		FC.toggleCensorDclass()
		src.access_news_network()

	else if(href_list["ac_view"])
		if(!check_rights(R_ADMIN))
			return
		src.admincaster_screen=1
		src.access_news_network()

	else if(href_list["ac_setScreen"]) //Brings us to the main menu and resets all fields~
		if(!check_rights(R_ADMIN))
			return
		src.admincaster_screen = text2num(href_list["ac_setScreen"])
		if (src.admincaster_screen == 0)
			if(src.admincaster_feed_channel)
				src.admincaster_feed_channel = new /datum/news/feed_channel
			if(src.admincaster_feed_message)
				src.admincaster_feed_message = new /datum/news/feed_message
			if(admincaster_wanted_message)
				admincaster_wanted_message = new /datum/news/wanted_message
		src.access_news_network()

	else if(href_list["ac_show_channel"])
		if(!check_rights(R_ADMIN))
			return
		var/datum/news/feed_channel/FC = locate(href_list["ac_show_channel"])
		src.admincaster_feed_channel = FC
		src.admincaster_screen = 9
		src.access_news_network()

	else if(href_list["ac_pick_censor_channel"])
		if(!check_rights(R_ADMIN))
			return
		var/datum/news/feed_channel/FC = locate(href_list["ac_pick_censor_channel"])
		src.admincaster_feed_channel = FC
		src.admincaster_screen = 12
		src.access_news_network()

	else if(href_list["gc_queue_refresh"])
		if(!check_rights(R_DEBUG))
			return
		usr.client?.cmd_display_gc_queue()

	else if(href_list["gc_health_refresh"])
		if(!check_rights(R_DEBUG))
			return
		usr.client?.cmd_gc_health_panel()

	else if(href_list["gc_health_help"])
		if(!check_rights(R_DEBUG))
			return
		usr.client?.cmd_gc_health_help()

	else if(href_list["gc_reftrack_mode"])
		if(!check_rights(R_DEBUG))
			return
		var/new_reftrack_mode = clamp(text2num(href_list["gc_reftrack_mode"]), GC_REFTRACK_OFF, GC_REFTRACK_ALL)
		SSgarbage.reftrack_mode = new_reftrack_mode
		message_admins("[key_name_admin(usr)] переключил режим авто-скана ссылок GC на [new_reftrack_mode] ([new_reftrack_mode == GC_REFTRACK_OFF ? "выкл" : new_reftrack_mode == GC_REFTRACK_FLAGGED ? "помеченные типы" : "все warnfail"]).")
		log_admin("[key_name(usr)] переключил режим авто-скана ссылок GC на [new_reftrack_mode]")
		usr.client?.cmd_gc_health_panel()

	else if(href_list["gc_toggle_notify"])
		if(!check_rights(R_DEBUG))
			return
		var/client/toggler = usr.client
		if(toggler)
			toggler.gc_leak_notify = !toggler.gc_leak_notify
			log_admin("[key_name(usr)] [toggler.gc_leak_notify ? "включил" : "выключил"] GC leak notify для себя")
		usr.client?.cmd_gc_health_panel()


	else if(href_list["gc_type_detail"])
		if(!check_rights(R_DEBUG))
			return
		usr.client?.cmd_gc_type_detail(href_list["gc_type_detail"])

	else if(href_list["gc_unsuspend"])
		if(!check_rights(R_DEBUG))
			return
		var/gc_unsuspend_return = href_list["gc_return"]
		var/type_path = text2path(href_list["gc_unsuspend"])
		if(type_path)
			var/datum/qdel_item/I = SSgarbage.GetItem(type_path)
			if(I)
				I.qdel_flags &= ~QDEL_ITEM_SUSPENDED_FOR_LAG
				I.qdel_flags &= ~QDEL_ITEM_ADMINS_WARNED
				I.hard_deletes_over_threshold = 0
				log_admin("[key_name(usr)] снял суспенд GC для [href_list["gc_unsuspend"]]")
				message_admins("[key_name_admin(usr)] снял суспенд GC для [href_list["gc_unsuspend"]]")
		if(gc_unsuspend_return == "detail")
			usr.client?.cmd_gc_type_detail(href_list["gc_unsuspend"])
		else
			usr.client?.cmd_gc_health_panel()

	else if(href_list["gc_fast_reftrack"])
		if(!check_rights(R_DEBUG))
			return
		var/gc_fast_reftrack_return = href_list["gc_return"]
		var/type_path = text2path(href_list["gc_fast_reftrack"])
		if(type_path)
			var/datum/qdel_item/I = SSgarbage.GetOrCreateItem(type_path)
			if(I)
				I.qdel_flags ^= QDEL_ITEM_FAST_REFTRACK
				log_admin("[key_name(usr)] переключил fast-ref для [href_list["gc_fast_reftrack"]]: [(I.qdel_flags & QDEL_ITEM_FAST_REFTRACK) ? "вкл" : "откл"]")
				message_admins("[key_name_admin(usr)] переключил fast-ref для [href_list["gc_fast_reftrack"]]: [(I.qdel_flags & QDEL_ITEM_FAST_REFTRACK) ? "вкл" : "откл"]")
		if(gc_fast_reftrack_return == "health")
			usr.client?.cmd_gc_health_panel()
		else
			usr.client?.cmd_gc_type_detail(href_list["gc_fast_reftrack"])

	else if(href_list["gc_skip_refscan"])
		if(!check_rights(R_DEBUG))
			return
		var/gc_skip_refscan_return = href_list["gc_return"]
		var/type_path = text2path(href_list["gc_skip_refscan"])
		if(type_path)
			var/datum/qdel_item/I = SSgarbage.GetOrCreateItem(type_path)
			if(I)
				I.qdel_flags ^= QDEL_ITEM_SKIP_REFSCAN
				log_admin("[key_name(usr)] переключил skip-refscan для [href_list["gc_skip_refscan"]]: [(I.qdel_flags & QDEL_ITEM_SKIP_REFSCAN) ? "вкл" : "откл"]")
				message_admins("[key_name_admin(usr)] переключил skip-refscan для [href_list["gc_skip_refscan"]]: [(I.qdel_flags & QDEL_ITEM_SKIP_REFSCAN) ? "вкл" : "откл"]")
		if(gc_skip_refscan_return == "health")
			usr.client?.cmd_gc_health_panel()
		else
			usr.client?.cmd_gc_type_detail(href_list["gc_skip_refscan"])

	else if(href_list["ac_refresh"])
		if(!check_rights(R_ADMIN))
			return
		src.access_news_network()

	else if(href_list["ac_set_signature"])
		if(!check_rights(R_ADMIN))
			return
		var/signature = tgui_input_text(usr, "Укажите желаемую подпись.", "Подпись в сети", "", trim_input = FALSE)
		if(isnull(signature) || !can_continue_admin_action(action_client, R_ADMIN))
			return
		src.admin_signature = adminscrub(signature)
		src.access_news_network()

	else if(href_list["ac_del_comment"])
		if(!check_rights(R_ADMIN))
			return
		var/datum/news/feed_comment/FC = locate(href_list["ac_del_comment"])
		var/datum/news/feed_message/FM = locate(href_list["ac_del_comment_msg"])
		FM.comments -= FC
		qdel(FC)
		src.access_news_network()

	else if(href_list["ac_lock_comment"])
		if(!check_rights(R_ADMIN))
			return
		var/datum/news/feed_message/FM = locate(href_list["ac_lock_comment"])
		FM.locked ^= 1
		src.access_news_network()

	else if(href_list["check_antagonist"])
		if(!check_rights(R_ADMIN))
			return
		usr.client.check_antagonists()

	else if(href_list["kick_all_from_lobby"])
		if(!check_rights(R_ADMIN))
			return
		if(SSticker.IsRoundInProgress())
			var/afkonly = text2num(href_list["afkonly"])
			if(tgui_alert(usr, "Отключить всех [afkonly ? "неактивных " : ""]игроков из лобби?", "Сообщение", list("Yes", "Cancel")) != "Yes")
				to_chat(usr, "Kick clients from lobby aborted")
				return
			var/list/listkicked = kick_clients_in_lobby("<span class='danger'>You were kicked from the lobby by [usr.client.holder.fakekey ? "an Administrator" : "[usr.client.key]"].</span>", afkonly)

			var/strkicked = ""
			for(var/name in listkicked)
				strkicked += "[name], "
			message_admins("[key_name_admin(usr)] has kicked [afkonly ? "all AFK" : "all"] clients from the lobby. [length(listkicked)] clients kicked: [strkicked ? strkicked : "--"]")
			log_admin("[key_name(usr)] has kicked [afkonly ? "all AFK" : "all"] clients from the lobby. [length(listkicked)] clients kicked: [strkicked ? strkicked : "--"]")
		else
			to_chat(usr, "You may only use this when the game is running.")

	else if(href_list["create_outfit"])
		if(!check_rights(R_ADMIN))
			return

		var/datum/outfit/O = new /datum/outfit
		//swap this for js dropdowns sometime
		O.name = href_list["outfit_name"]
		O.uniform = text2path(href_list["outfit_uniform"])
		O.shoes = text2path(href_list["outfit_shoes"])
		O.gloves = text2path(href_list["outfit_gloves"])
		O.suit = text2path(href_list["outfit_suit"])
		O.head = text2path(href_list["outfit_head"])
		O.back = text2path(href_list["outfit_back"])
		O.mask = text2path(href_list["outfit_mask"])
		O.glasses = text2path(href_list["outfit_glasses"])
		O.r_hand = text2path(href_list["outfit_r_hand"])
		O.l_hand = text2path(href_list["outfit_l_hand"])
		O.suit_store = text2path(href_list["outfit_s_store"])
		O.l_pocket = text2path(href_list["outfit_l_pocket"])
		O.r_pocket = text2path(href_list["outfit_r_pocket"])
		O.id = text2path(href_list["outfit_id"])
		O.belt = text2path(href_list["outfit_belt"])
		O.ears = text2path(href_list["outfit_ears"])

		GLOB.custom_outfits.Add(O)
		message_admins("[key_name(usr)] created \"[O.name]\" outfit!")

	else if(href_list["set_selfdestruct_code"])
		if(!check_rights(R_ADMIN))
			return
		var/code = random_nukecode()
		for(var/obj/machinery/nuclearbomb/selfdestruct/SD in GLOB.nuke_list)
			SD.r_code = code
		message_admins("[key_name_admin(usr)] has set the self-destruct \
			code to \"[code]\".")

	else if(href_list["add_station_goal"])
		if(!check_rights(R_ADMIN))
			return
		var/list/type_choices = typesof(/datum/station_goal)
		var/picked = tgui_input_list(usr, "Выберите тип цели станции.", items = type_choices)
		if(!picked)
			return
		var/datum/station_goal/G = new picked()
		if(picked == /datum/station_goal)
			var/newname = tgui_input_text(usr, "Введите название цели:", trim_input = FALSE)
			if(!newname)
				return
			G.name = newname
			var/description = tgui_input_text(usr, "Введите текст сообщения Центрального командования:", multiline = TRUE, trim_input = FALSE)
			if(!description)
				return
			G.report_message = description
		message_admins("[key_name(usr)] created \"[G.name]\" station goal.")
		SSticker.mode.station_goals += G
		modify_goals()

	else if(href_list["viewruntime"])
		var/datum/error_viewer/error_viewer = locate(href_list["viewruntime"])
		if(!istype(error_viewer))
			to_chat(usr, span_warning("Эта запись рантайма больше не существует."))
			return
		if(href_list["viewruntime_export"])
			if(href_list["viewruntime_export"] != "txt")
				return
			error_viewer.export_to(owner, href_list["viewruntime_export_mode"] || "detailed")
			return

		if(href_list["viewruntime_backto"])
			error_viewer.show_to(owner, locate(href_list["viewruntime_backto"]), href_list["viewruntime_linear"])
		else
			error_viewer.show_to(owner, null, href_list["viewruntime_linear"])

	else if(href_list["viewgcfailure_worldscan"])
		var/datum/gc_failure_viewer/gc_failure_entry/entry = locate(href_list["viewgcfailure_worldscan"])
		if(!istype(entry))
			to_chat(usr, span_warning("GC failure entry больше не существует."))
			return
		INVOKE_ASYNC(entry, TYPE_PROC_REF(/datum/gc_failure_viewer/gc_failure_entry, trigger_world_scan), owner, null)

	else if(href_list["viewgcfailure_refcount"])
		var/datum/gc_failure_viewer/gc_failure_entry/entry = locate(href_list["viewgcfailure_refcount"])
		if(!istype(entry))
			to_chat(usr, span_warning("GC failure entry больше не существует."))
			return
		if(!entry.datum_ref)
			to_chat(usr, span_warning("Нет ссылки на объект."))
			return
		var/datum/refcount_target = entry.resolve_target()
		if(isnull(refcount_target))
			to_chat(usr, span_notice("[entry.type_path]: объект уже собран или удалён."))
			return
		to_chat(usr, span_notice("[entry.type_path]: внешних ссылок сейчас: [EXTERNAL_REFCOUNT(refcount_target)]."))

	else if(href_list["viewgcfailure_refscan"])
		var/datum/gc_failure_viewer/gc_failure_entry/entry = locate(href_list["viewgcfailure_refscan"])
		if(!istype(entry))
			to_chat(usr, span_warning("GC failure entry больше не существует."))
			return
		if(!entry.datum_ref)
			to_chat(usr, span_warning("Нет ссылки на объект для сканирования."))
			return
		var/response = tgui_alert(usr, "Сканирование ссылок пройдёт по всем GLOB-переменным, подсистемам и соседним объектам. Это может вызвать лаг на несколько секунд. Продолжить?", "Сканирование ссылок", list("Да", "Нет"))
		if(response != "Да")
			return
		var/datum/D = entry.resolve_target()
		if(!D)
			to_chat(usr, span_warning("Объект больше не существует, сканирование невозможно."))
			return
		entry.build_reference_info(D)
		entry.show_to(owner)

	else if(href_list["viewgcfailure"])
		var/datum/gc_failure_viewer/viewer = locate(href_list["viewgcfailure"])
		if(!istype(viewer))
			to_chat(usr, "<span class='warning'>That GC failure viewer no longer exists.</span>")
			return

		if(href_list["viewgcfailure_backto"])
			viewer.show_to(owner, locate(href_list["viewgcfailure_backto"]), href_list["viewgcfailure_linear"])
		else
			viewer.show_to(owner, null, href_list["viewgcfailure_linear"])

	else if(href_list["showrelatedacc"])
		if(!check_rights(R_ADMIN))
			return
		var/client/C = locate(href_list["client"]) in GLOB.clients
		var/thing_to_check
		if(href_list["showrelatedacc"] == "cid")
			thing_to_check = C.related_accounts_cid
		else
			thing_to_check = C.related_accounts_ip
		thing_to_check = splittext(thing_to_check, ", ")


		var/list/dat = list("Related accounts by [uppertext(href_list["showrelatedacc"])]:")
		dat += thing_to_check

		var/datum/browser/popup = new(usr, "related_[C]", "Related Accounts", 420, 300)
		popup.set_content(dat.Join("<br>"))
		popup.open(FALSE)

	else if(href_list["centcomlookup"])
		if(!check_rights(R_ADMIN))
			return

		if(!CONFIG_GET(string/centcom_ban_db))
			to_chat(usr, span_warning("Centcom Galactic Ban DB is disabled!"))
			return

		var/ckey = href_list["centcomlookup"]

		// Make the request
		var/datum/http_request/request = new()
		request.prepare(RUSTG_HTTP_METHOD_GET, "[CONFIG_GET(string/centcom_ban_db)]/[ckey]", "", "")
		request.begin_async()
		UNTIL(request.is_complete() || !usr)
		if (!usr)
			return
		var/datum/http_response/response = request.into_response()

		var/list/bans

		var/list/dat = list("<meta http-equiv='Content-Type' content='text/html; charset=utf-8'><body>")

		if(response.errored)
			dat += "<br>Failed to connect to CentCom."
		else if(response.status_code != 200)
			dat += "<br>Failed to connect to CentCom. Status code: [response.status_code]"
		else
			if(response.body == "[]")
				dat += "<center><b>0 bans detected for [ckey]</b></center>"
			else
				bans = json_decode(response.body)

				//Ignore bans from non-whitelisted sources, if a whitelist exists
				var/list/valid_sources
				if(CONFIG_GET(string/centcom_source_whitelist))
					valid_sources = splittext(CONFIG_GET(string/centcom_source_whitelist), ",")
					dat += "<center><b>Bans detected for [ckey]</b></center>"
				else
					//Ban count is potentially inaccurate if they're using a whitelist
					dat += "<center><b>[bans.len] ban\s detected for [ckey]</b></center>"

				for(var/list/ban in bans)
					if(valid_sources && !(ban["sourceName"] in valid_sources))
						continue
					dat += "<b>Server: </b> [sanitize(ban["sourceName"])]<br>"
					dat += "<b>RP Level: </b> [sanitize(ban["sourceRoleplayLevel"])]<br>"
					dat += "<b>Type: </b> [sanitize(ban["type"])]<br>"
					dat += "<b>Banned By: </b> [sanitize(ban["bannedBy"])]<br>"
					dat += "<b>Reason: </b> [sanitize(ban["reason"])]<br>"
					dat += "<b>Datetime: </b> [sanitize(ban["bannedOn"])]<br>"
					var/expiration = ban["expires"]
					dat += "<b>Expires: </b> [expiration ? "[sanitize(expiration)]" : "Permanent"]<br>"
					if(ban["type"] == "job")
						dat += "<b>Jobs: </b> "
						var/list/jobs = ban["jobs"]
						dat += sanitize(jobs.Join(", "))
						dat += "<br>"
					dat += "<hr>"

		dat += "<br></body>"
		var/datum/browser/popup = new(usr, "centcomlookup-[ckey]", "Central Command Galactic Ban Database", 700, 600)
		popup.center_title = TRUE
		popup.set_content(dat.Join())
		popup.open(0)

	else if(href_list["modantagrep"])
		if(!check_rights(R_ADMIN))
			return

		var/mob/M = locate(href_list["mob"]) in GLOB.mob_list
		var/client/C = M.client
		usr.client.cmd_admin_mod_antag_rep(C, href_list["modantagrep"])
		show_player_panel(M)

	else if(href_list["slowquery"])
		if(!check_rights(R_ADMIN))
			return
		var/answer = href_list["slowquery"]
		if(answer == "yes")
			log_query_debug("[usr.key] | Reported a server hang")
			if(tgui_alert(usr, "Вы только что использовали административные команды?", "Отчёт о зависании сервера", list("Yes", "No")) == "Yes")
				var/response = tgui_input_text(usr, "Что вы только что делали?", "Отчёт о зависании сервера", trim_input = FALSE)
				if(response)
					log_query_debug("[usr.key] | [response]")
		else if(answer == "no")
			log_query_debug("[usr.key] | Reported no server hang")
	else if(href_list["del_tag"])
		if(!check_rights(R_ADMIN))
			return
		var/datum/datum_to_remove = locate(href_list["del_tag"])
		if(!datum_to_remove)
			return
		return remove_tagged_datum(datum_to_remove)

	else if(href_list["show_tags"])
		if(!check_rights(R_ADMIN))
			return
		return display_tags()

	else if(href_list["clear_tags"])
		if(!check_rights(R_ADMIN))
			return
		return clear_tags()

	else if(href_list["mark_datum"])
		if(!check_rights(R_ADMIN))
			return
		var/datum/datum_to_mark = locate(href_list["mark_datum"])
		if(!datum_to_mark)
			return
		return usr.client?.mark_datum(datum_to_mark)

	else if(href_list["show_paper"])
		if(!check_rights(R_ADMIN))
			return

		var/obj/item/paper/paper_to_show = locate(href_list["show_paper"])
		if(!paper_to_show)
			return
		paper_to_show.ui_interact(usr)

	else if(href_list["movepod"])
		if(!check_rights(R_ADMIN))
			return
		var/shuttle_id = href_list["shuttle_id"]
		var/destination = href_list["destination"]
		if(!shuttle_id || !destination)
			to_chat(usr, "<span class='warning'>No shuttle or destination specified.</span>")
			return
		var/obj/docking_port/mobile/M = SSshuttle.getShuttle(shuttle_id)
		if(!istype(M, /obj/docking_port/mobile/pod))
			to_chat(usr, "<span class='warning'>Invalid or missing escape pod.</span>")
			return
		switch(SSshuttle.moveShuttle(shuttle_id, destination, 0))
			if(0)
				message_admins("[key_name_admin(usr)] moved the Escape Pod ([shuttle_id]) to [destination].")
				log_admin("[key_name(usr)] moved the Escape Pod ([shuttle_id]) to [destination].")
			if(1)
				to_chat(usr, "<span class='warning'>Invalid destination for escape pod.</span>")
			else
				to_chat(usr, "<span class='warning'>Unable to move escape pod.</span>")

/datum/admins/proc/HandleCMode()
	if(!check_rights(R_ADMIN))
		return

	if(SSticker.HasRoundStarted())
		return tgui_alert(usr, "Игра уже началась.", null, list("Ok"))
	var/dat = {"<B>What mode do you wish to play?</B><HR>"}
	for(var/mode in config.modes)
		dat += {"<A href='?src=[REF(src)];[HrefToken()];c_mode2=[mode]'>[config.mode_names[mode]]</A><br>"}
	dat += {"<A href='?src=[REF(src)];[HrefToken()];c_mode2=secret'>Secret</A><br>"}
	dat += {"<A href='?src=[REF(src)];[HrefToken()];c_mode2=random'>Random</A><br>"}
	dat += {"Now: [GLOB.master_mode]"}
	var/datum/browser/popup = new(usr, "c_mode", "Change Game Mode")
	popup.set_content(dat)
	popup.open(FALSE)

/datum/admins/proc/HandleFSecret()
	if(!check_rights(R_ADMIN))
		return

	if(SSticker.HasRoundStarted())
		return tgui_alert(usr, "Игра уже началась.", null, list("Ok"))
	if(GLOB.master_mode != "secret")
		return tgui_alert(usr, "Режим игры должен быть секретным!", null, list("Ok"))
	var/dat = {"<B>What game mode do you want to force secret to be? Use this if you want to change the game mode, but want the players to believe it's secret. This will only work if the current game mode is secret.</B><HR>"}
	for(var/mode in config.modes)
		dat += {"<A href='?src=[REF(src)];[HrefToken()];f_secret2=[mode]'>[config.mode_names[mode]]</A><br>"}
	dat += {"<A href='?src=[REF(src)];[HrefToken()];f_secret2=secret'>Random (default)</A><br>"}
	dat += {"Now: [GLOB.secret_force_mode]"}
	var/datum/browser/popup = new(usr, "f_secret", "Force Secret Mode")
	popup.set_content(dat)
	popup.open(FALSE)

/datum/admins/proc/makeMentor(ckey)
	if(!usr.client)
		return
	if (!check_rights(0))
		return
	ckey = ckey(ckey)
	if(!ckey)
		return
	var/client/C = GLOB.directory[ckey]
	if(C)
		if(check_rights_for(C, R_ADMIN,0))
			to_chat(usr, span_danger("Выбранный клиент является администратором. Нельзя назначить его ментором."))
			return
	if(GLOB.mentor_datums[ckey])
		to_chat(usr, span_danger("[ckey] уже является ментором."))
		return
	if(!SSplayer_ranks.add_player_to_group(usr.client, ckey, "mentor"))
		return
	message_admins("[key_name_admin(usr)] выдал [ckey] права ментора.")
	log_admin_private("[key_name(usr)] выдал [ckey] права ментора.")
	to_chat(usr, span_adminnotice("Права ментора выданы."))

/datum/admins/proc/removeMentor(ckey)
	if(!usr.client)
		return
	if (!check_rights(0))
		return
	ckey = ckey(ckey)
	if(!ckey)
		return
	var/client/C = GLOB.directory[ckey]
	if(C)
		if(check_rights_for(C, R_ADMIN,0))
			to_chat(usr, span_danger("Выбранный клиент является администратором, а не ментором. Нельзя снять с него права ментора."))
			return
	if(!GLOB.mentor_datums[ckey])
		to_chat(usr, span_danger("[ckey] не является ментором."))
		return
	if(!SSplayer_ranks.remove_player_from_group(usr.client, ckey, "mentor"))
		return
	message_admins("[key_name_admin(usr)] снял с [ckey] права ментора.")
	log_admin_private("[key_name(usr)] снял с [ckey] права ментора.")
	to_chat(usr, span_adminnotice("Права ментора сняты."))
