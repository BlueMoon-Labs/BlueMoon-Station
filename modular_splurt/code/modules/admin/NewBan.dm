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
	var/client/target_client = M.client
	var/admin_key = action_client.key
	var/admin_ckey = action_client.ckey
	var/actor_log = key_name(action_client)
	var/actor_admin = key_name_admin(action_client)
	var/target_log = key_name(M)
	var/target_admin = key_name_admin(M)

	var/ban_type = tgui_alert(usr, "Ban type", buttons = list("Temporary", "Permanent", "Cancel"))
	if(!can_continue_new_ban(action_client, M, ban_target, TRUE))
		return
	switch(ban_type)
		if("Temporary")
			var/mins = tgui_input_number(usr, "На какой срок (в минутах)?", "Срок блокировки", 1440)
			if(!can_continue_new_ban(action_client, M, ban_target, TRUE))
				return
			if(mins <= 0)
				to_chat(usr, "<span class='danger'>[mins] is not a valid duration.</span>")
				return
			var/reason = tgui_input_text(usr, "Укажите причину блокировки [display_key].", "Причина", multiline = TRUE, trim_input = FALSE)
			if(!reason || !can_continue_new_ban(action_client, M, ban_target, TRUE))
				return
			if(!persist_new_ban(action_client, M, ban_target, target_computerid, target_ip, reason, mins, protect_disconnected_admins = TRUE))
				to_chat(usr, "<span class='danger'>Failed to apply ban.</span>")
				return
			ban_unban_log_save("[actor_log] has banned [target_log]. - Reason: [reason] - This will be removed in [mins] minutes.")
			if(target_client)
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
			GLOB.bot_event_sending_que += list(list(
				"type" = "ban_a",
				"title" = "Блокировка",
				"player" = display_key,
				"admin" = admin_key,
				"reason" = reason,
				"banduration" = mins,
				"bantimestamp" = SQLtime(),
				"round" = GLOB.round_id,
				"additional_info" = list()
			))
			if(target_client)
				qdel(target_client)
		if("Permanent")
			var/reason = tgui_input_text(usr, "Укажите причину блокировки [display_key].", "Причина", multiline = TRUE, trim_input = FALSE)
			if(!reason || !can_continue_new_ban(action_client, M, ban_target, TRUE))
				return
			var/ip_ban = FALSE
			var/ip_choice = tgui_alert(usr, "Заблокировать IP-адрес?", null, list("Да", "Нет", "Отмена"))
			if(!can_continue_new_ban(action_client, M, ban_target, TRUE))
				return
			switch(ip_choice)
				if("Да")
					ip_ban = TRUE
				if("Нет")
					ip_ban = FALSE
				else
					return
			if(!persist_new_ban(action_client, M, ban_target, target_computerid, target_ip, reason, -1, permanent = TRUE, record_ip = ip_ban, protect_disconnected_admins = TRUE))
				to_chat(usr, "<span class='danger'>Failed to apply ban.</span>")
				return
			if(target_client)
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
			GLOB.bot_event_sending_que += list(list(
				"type" = "ban_a",
				"title" = "Пермаментная Блокировка",
				"player" = display_key,
				"admin" = admin_key,
				"reason" = reason,
				"banduration" = null,
				"bantimestamp" = SQLtime(),
				"round" = GLOB.round_id,
				"additional_info" = list()
			))
			if(target_client)
				qdel(target_client)
