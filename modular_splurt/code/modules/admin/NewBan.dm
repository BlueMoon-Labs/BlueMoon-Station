/datum/admins/proc/newBan(mob/M)
	if(!check_rights(R_BAN))
		return
	var/client/action_client = owner

	if(!ismob(M))
		to_chat(usr, "<span class='danger'>Invalid mob.</span>")
		return

	var/target_ckey = resolve_mob_ban_ckey(M)
	if(!target_ckey)
		to_chat(usr, "<span class='danger'>Cannot resolve this player's ckey (no client, mind, or stored ckey). Open their panel before they ghost out, or use the Banning Panel.</span>")
		return

	if(GLOB.admin_datums[target_ckey] || GLOB.deadmins[target_ckey])
		to_chat(usr, "<span class='danger'>Error: You cannot ban admins!</span>")
		return

	var/display_key = M.key || M.mind?.key || target_ckey
	var/list/ban_target = list("ckey" = target_ckey, "client" = M.client, "has_client" = !!M.client)
	var/target_computerid = M.client?.computer_id || M.computer_id
	var/target_ip = M.client?.address || M.lastKnownIP

	var/ban_type = tgui_alert(usr, "Ban type", buttons = list("Temporary", "Permanent", "Cancel"))
	if(!can_continue_new_ban(action_client, M, ban_target, TRUE))
		return
	switch(ban_type)
		if("Temporary")
			var/mins = input(usr,"How long (in minutes)?","Ban time",1440) as num|null
			if(!can_continue_new_ban(action_client, M, ban_target, TRUE))
				return
			if(mins <= 0)
				to_chat(usr, "<span class='danger'>[mins] is not a valid duration.</span>")
				return
			var/reason = input(usr,"Please State Reason For Banning [display_key].","Reason") as message|null
			if(!reason || !can_continue_new_ban(action_client, M, ban_target, TRUE))
				return
			if(DB_ban_record(BANTYPE_TEMP, M, mins, reason) != TRUE)
				to_chat(usr, "<span class='danger'>Failed to apply ban.</span>")
				return
			if(!can_continue_new_ban(action_client, M, ban_target, TRUE))
				return
			AddBan(target_ckey, target_computerid, reason, action_client.ckey, 1, mins)
			if(!can_continue_new_ban(action_client, M, ban_target, TRUE))
				return
			ban_unban_log_save("[key_name(usr)] has banned [key_name(M)]. - Reason: [reason] - This will be removed in [mins] minutes.")
			if(M.client)
				to_chat(M, "<span class='boldannounce'><BIG>You have been banned by [usr.client.key].\nReason: [reason]</BIG></span>")
				to_chat(M, "<span class='danger'>This is a temporary ban, it will be removed in [mins] minutes. The round ID is [GLOB.round_id].</span>")
				var/bran = CONFIG_GET(string/banappeals)
				if(bran)
					to_chat(M, "<span class='danger'>To try to resolve this matter head to [bran]</span>")
				else
					to_chat(M, "<span class='danger'>No ban appeals URL has been set.</span>")
			log_admin_private("[key_name(usr)] has banned [key_name(M)].\nReason: [reason]\nThis will be removed in [mins] minutes.")
			var/msg = "<span class='adminnotice'>[key_name_admin(usr)] has banned [key_name_admin(M)].\nReason: [reason]\nThis will be removed in [mins] minutes.</span>"
			message_admins(msg)
			var/datum/admin_help/AH = M.client?.current_ticket
			if(AH)
				AH.Resolve()
			if(!can_continue_new_ban(action_client, M, ban_target, TRUE))
				return
			GLOB.bot_event_sending_que += list(list(
				"type" = "ban_a",
				"title" = "Блокировка",
				"player" = display_key,
				"admin" = usr.key,
				"reason" = reason,
				"banduration" = mins,
				"bantimestamp" = SQLtime(),
				"round" = GLOB.round_id,
				"additional_info" = list()
			))
			if(ban_target["client"])
				qdel(ban_target["client"])
		if("Permanent")
			var/reason = input(usr,"Please State Reason For Banning [display_key].","Reason") as message|null
			if(!reason || !can_continue_new_ban(action_client, M, ban_target, TRUE))
				return
			var/ip_ban = FALSE
			var/ip_choice = alert(usr,"IP ban?",,"Да","Нет","Cancel")
			if(!can_continue_new_ban(action_client, M, ban_target, TRUE))
				return
			switch(ip_choice)
				if("Да")
					ip_ban = TRUE
				if("Нет")
					ip_ban = FALSE
				else
					return
			if(DB_ban_record(BANTYPE_PERMA, M, -1, reason) != TRUE)
				to_chat(usr, "<span class='danger'>Failed to apply ban.</span>")
				return
			if(!can_continue_new_ban(action_client, M, ban_target, TRUE))
				return
			if(ip_ban)
				AddBan(target_ckey, target_computerid, reason, action_client.ckey, 0, 0, target_ip)
			else
				AddBan(target_ckey, target_computerid, reason, action_client.ckey, 0, 0)
			if(!can_continue_new_ban(action_client, M, ban_target, TRUE))
				return
			if(M.client)
				to_chat(M, "<span class='boldannounce'><BIG>You have been banned by [usr.client.key].\nReason: [reason]</BIG></span>")
				to_chat(M, "<span class='danger'>This is a permanent ban. The round ID is [GLOB.round_id].</span>")
				var/bran = CONFIG_GET(string/banappeals)
				if(bran)
					to_chat(M, "<span class='danger'>To try to resolve this matter head to [bran]</span>")
				else
					to_chat(M, "<span class='danger'>No ban appeals URL has been set.</span>")
			ban_unban_log_save("[key_name(usr)] has permabanned [key_name(M)]. - Reason: [reason] - This is a permanent ban.")
			log_admin_private("[key_name(usr)] has banned [key_name(M)].\nReason: [reason]\nThis is a permanent ban.")
			var/msg = "<span class='adminnotice'>[key_name_admin(usr)] has banned [key_name_admin(M)].\nReason: [reason]\nThis is a permanent ban.</span>"
			message_admins(msg)
			var/datum/admin_help/AH = M.client?.current_ticket
			if(AH)
				AH.Resolve()
			if(!can_continue_new_ban(action_client, M, ban_target, TRUE))
				return
			GLOB.bot_event_sending_que += list(list(
				"type" = "ban_a",
				"title" = "Пермаментная Блокировка",
				"player" = display_key,
				"admin" = usr.key,
				"reason" = reason,
				"banduration" = null,
				"bantimestamp" = SQLtime(),
				"round" = GLOB.round_id,
				"additional_info" = list()
			))
			if(ban_target["client"])
				qdel(ban_target["client"])
