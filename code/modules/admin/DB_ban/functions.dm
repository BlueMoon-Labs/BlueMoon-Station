#define MAX_ADMIN_BANS_PER_ADMIN 1
#define MAX_ADMIN_BANS_PER_HEADMIN 3

//Either pass the mob you wish to ban in the 'banned_mob' attribute, or the banckey, banip and bancid variables. If both are passed, the mob takes priority! If a mob is not passed, banckey is the minimum that needs to be passed! banip and bancid are optional.
/datum/admins/proc/DB_ban_record(bantype, mob/banned_mob, duration = -1, reason, job = "", bankey = null, banip = null, bancid = null, forced_holder = FALSE, suppress_feedback = FALSE, record_ip = TRUE, ckey_confirmed = FALSE)

	var/client/action_client = owner
	if(!forced_holder && !can_continue_admin_action(action_client, R_BAN))
		return "Not enough rights"

	if(!SSdbcore.Connect())
		to_chat(src, "<span class='danger'>Failed to establish database connection.</span>")
		return "DB Connect issue"

	var/bantype_pass = 0
	var/bantype_str
	var/maxadminbancheck	//Used to limit the number of active bans of a certein type that each admin can give. Used to protect against abuse or mutiny.
	var/announceinirc		//When set, it announces the ban in irc. Intended to be a way to raise an alarm, so to speak.
	var/blockselfban		//Used to prevent the banning of yourself.
	var/kickbannedckey		//Defines whether this proc should kick the banned person, if they are connected (if banned_mob is defined).
							//some ban types kick players after this proc passes (tempban, permaban), but some are specific to db_ban, so
							//they should kick within this proc.
	switch(bantype)
		if(BANTYPE_PERMA)
			bantype_str = "PERMABAN"
			duration = -1
			bantype_pass = 1
			blockselfban = 1
		if(BANTYPE_TEMP)
			bantype_str = "TEMPBAN"
			bantype_pass = 1
			blockselfban = 1
		if(BANTYPE_JOB_PERMA)
			bantype_str = "JOB_PERMABAN"
			duration = -1
			bantype_pass = 1
		if(BANTYPE_JOB_TEMP)
			bantype_str = "JOB_TEMPBAN"
			bantype_pass = 1
		if(BANTYPE_ADMIN_PERMA)
			bantype_str = "ADMIN_PERMABAN"
			duration = -1
			bantype_pass = 1
			maxadminbancheck = 1
			announceinirc = 1
			blockselfban = 1
			kickbannedckey = 1
		if(BANTYPE_ADMIN_TEMP)
			bantype_str = "ADMIN_TEMPBAN"
			bantype_pass = 1
			maxadminbancheck = 1
			announceinirc = 1
			blockselfban = 1
			kickbannedckey = 1
		if(BANTYPE_PACIFIST)
			bantype_str = "PACIFICATION_BAN"
			bantype_pass = 1
	if( !bantype_pass )
		return "Wrong ban type"
	if( !istext(reason) )
		return "Not given reason"
	if( !isnum(duration) )
		return "Not given duration"

	var/ckey
	var/computerid
	var/ip

	if(ismob(banned_mob))
		ckey = banned_mob.ckey
		bankey = banned_mob.key
		if(!ckey && banned_mob.mind?.key)
			ckey = ckey(banned_mob.mind.key)
			bankey = banned_mob.mind.key
		if(!ckey)
			return "No ckey"
		if(banned_mob.client)
			computerid = banned_mob.client.computer_id
			ip = banned_mob.client.address
		else
			computerid = banned_mob.computer_id
			ip = banned_mob.lastKnownIP
	else if(bankey)
		ckey = ckey(bankey)
		computerid = bancid
		ip = banip

	var/had_banned_mob = banned_mob != null
	var/client/banned_client = banned_mob?.client
	var/guest_check_key = had_banned_mob && (banned_mob.key || banned_mob.mind?.key)
	var/banned_mob_guest_key = guest_check_key && IsGuestKey(guest_check_key)
	banned_mob = null
	if(!ckey_confirmed)
		var/confirmation = confirm_ban_ckey(bankey, banned_mob_guest_key, forced_holder)
		if(confirmation != TRUE)
			return confirmation
	if(!forced_holder && !can_continue_admin_action(action_client, R_BAN))
		return "Not enough rights"

	var/a_key
	var/a_ckey
	var/a_computerid
	var/a_ip

	if(istype(owner))
		a_key = owner.key
		a_ckey = owner.ckey
		a_computerid = owner.computer_id
		a_ip = owner.address

	if(forced_holder)
		a_key = "DISCORD BAN PASSTHRU"
		a_ckey = "DISCORD BAN PASSTHRU"
		a_computerid = "0"
		a_ip = "0.0.0.0"

	if(blockselfban)
		if(a_ckey == ckey)
			to_chat(usr, "<span class='danger'>You cannot apply this ban type on yourself.</span>")
			return "Self ban restricted"

	var/who
	for(var/client/C in GLOB.clients)
		if(!who)
			who = "[C]"
		else
			who += ", [C]"

	var/adminwho
	for(var/client/C in GLOB.admins)
		if(!adminwho)
			adminwho = "[C]"
		else
			adminwho += ", [C]"

	if(maxadminbancheck)
		var/datum/db_query/query_check_adminban_amt = SSdbcore.NewQuery({"
			SELECT count(id) AS num FROM [format_table_name("ban")]
			WHERE (a_ckey = :a_ckey) AND (bantype = 'ADMIN_PERMABAN'  OR (bantype = 'ADMIN_TEMPBAN' AND expiration_time > Now())) AND isnull(unbanned)
			"}, list("a_ckey" = a_ckey))
		if(!query_check_adminban_amt.warn_execute())
			qdel(query_check_adminban_amt)
			return "Failed DB admin ban amt run"
		if(query_check_adminban_amt.NextRow())
			var/adm_bans = text2num(query_check_adminban_amt.item[1])
			var/max_bans = MAX_ADMIN_BANS_PER_ADMIN
			if (check_rights(R_PERMISSIONS, FALSE))
				max_bans = MAX_ADMIN_BANS_PER_HEADMIN
			if(adm_bans >= max_bans)
				to_chat(usr, "<span class='danger'>You already logged [max_bans] admin ban(s) or more. Do not abuse this function!</span>")
				qdel(query_check_adminban_amt)
				return "Overlimit admin bans"
		qdel(query_check_adminban_amt)
	if(!computerid)
		computerid = "0"
	if(!ip)
		ip = "0.0.0.0"
	if(!forced_holder && !can_continue_admin_action(action_client, R_BAN))
		return "Not enough rights"
	var/actor_name = key_name_admin(usr)
	var/datum/db_query/query_add_ban = SSdbcore.NewQuery({"
		INSERT INTO [format_table_name("ban")] (`bantime`,`server_ip`,`server_port`,`round_id`,`bantype`,`reason`,`job`,`duration`,`expiration_time`,`ckey`,`computerid`,`ip`,`a_ckey`,`a_computerid`,`a_ip`,`who`,`adminwho`)
		VALUES (Now(), INET_ATON(:internet_address), :port, :round_id, :bantype_str, :reason, :job, :duration, Now() + INTERVAL :expiration_time MINUTE, :ckey, :computerid, INET_ATON(:ip), :a_ckey, :a_computerid, INET_ATON(:a_ip), :who, :adminwho)
		"}, list("internet_address" = world.internet_address ? world.internet_address : 0,
		"port" = world.port, "round_id" = GLOB.round_id, "bantype_str" = bantype_str, "reason" = reason,
		"job" = job, "duration" = duration ? "[duration]":"0", "expiration_time" = (duration > 0) ? duration : 0,
		"ckey" = ckey, "computerid" = computerid, "ip" = record_ip ? ip : "0.0.0.0",
		"a_ckey" = a_ckey, "a_computerid" = a_computerid, "a_ip" = a_ip, "who" = who, "adminwho" = adminwho
		))
	if(!query_add_ban.warn_execute())
		qdel(query_add_ban)
		return "Failed to add ban"
	qdel(query_add_ban)
	if(appearance_paint_ban_role(job) && (bantype == BANTYPE_JOB_PERMA || (bantype == BANTYPE_JOB_TEMP && duration > 0)))
		refresh_appearance_paint_bans(ckey, job, duration, reason)
	var/datum/admin_help/AH = null
	if(!suppress_feedback)
		to_chat(usr, "<span class='adminnotice'>Ban saved to database.</span>")
		var/msg = "[actor_name] has added a [bantype_str] for [html_encode(bankey)] [(job)?"([html_encode(job)])":""] [(duration > 0)?"([duration] minutes)":""] with the reason: \"[html_encode(reason)]\" to the ban database."
		message_admins(msg,1)
		AH = admin_ticket_log(ckey, msg)

	if(announceinirc)
		send2adminchat("BAN ALERT","[a_key] applied a [bantype_str] on [bankey]")
	//splurt edit
	if(((bantype_str == "PACIFICATION_BAN") || (job == "pacifist")) && banned_client?.mob)
		ADD_TRAIT(banned_client.mob, TRAIT_PACIFISM, "pacification ban")
	//

	if(kickbannedckey)
		if(AH)
			AH.Resolve()	//with prejudice
		if(banned_client && banned_client.ckey == ckey)
			qdel(banned_client)
	return TRUE

/// Ask before either ban store is written; a committed legacy ban must never prompt again.
/datum/admins/proc/confirm_ban_ckey(bankey, guest_key = FALSE, forced_holder = FALSE)
	var/client/action_client = owner
	if(!forced_holder && !can_continue_admin_action(action_client, R_BAN))
		return "Not enough rights"
	var/datum/db_query/query_add_ban_get_ckey = SSdbcore.NewQuery({"
		SELECT 1
		FROM [format_table_name("player")]
		WHERE ckey = :ckey"},
		list("ckey" = ckey(bankey)))
	if(!query_add_ban_get_ckey.warn_execute())
		qdel(query_add_ban_get_ckey)
		return "Failed DB get key"
	var/seen_before = query_add_ban_get_ckey.NextRow()
	qdel(query_add_ban_get_ckey)
	if(!forced_holder && !can_continue_admin_action(action_client, R_BAN))
		return "Not enough rights"
	if(!seen_before && !guest_key && !forced_holder)
		if(alert(usr, "[bankey] has not been seen before, are you sure you want to create a ban for them?", "Unknown ckey", "Yes", "No", "Cancel") != "Yes")
			return "Canceled"
	if(!forced_holder && !can_continue_admin_action(action_client, R_BAN))
		return "Not enough rights"
	return TRUE

/datum/admins/proc/DB_ban_unban(ckey, bantype, job = "")

	var/client/action_client = owner
	if(!can_continue_admin_action(action_client, R_BAN))
		return

	var/bantype_str
	if(bantype)
		var/bantype_pass = 0
		switch(bantype)
			if(BANTYPE_PERMA)
				bantype_str = "PERMABAN"
				bantype_pass = 1
			if(BANTYPE_TEMP)
				bantype_str = "TEMPBAN"
				bantype_pass = 1
			if(BANTYPE_JOB_PERMA)
				bantype_str = "JOB_PERMABAN"
				bantype_pass = 1
			if(BANTYPE_JOB_TEMP)
				bantype_str = "JOB_TEMPBAN"
				bantype_pass = 1
			if(BANTYPE_ADMIN_PERMA)
				bantype_str = "ADMIN_PERMABAN"
				bantype_pass = 1
			if(BANTYPE_ADMIN_TEMP)
				bantype_str = "ADMIN_TEMPBAN"
				bantype_pass = 1
			if(BANTYPE_ANY_FULLBAN)
				bantype_str = "ANY"
				bantype_pass = 1
			if(BANTYPE_ANY_JOB)
				bantype_str = "ANYJOB"
				bantype_pass = 1
			if(BANTYPE_PACIFIST)
				bantype_str = "PACIFICATION_BAN"
				bantype_pass = 1
		if( !bantype_pass )
			return

	var/bantype_sql
	if(bantype_str == "ANY")
		bantype_sql = "(bantype = 'PERMABAN' OR (bantype = 'TEMPBAN' AND expiration_time > Now() ) )"
	else if(bantype_str == "ANYJOB")
		bantype_sql = "(bantype = 'JOB_PERMABAN' OR (bantype = 'JOB_TEMPBAN' AND expiration_time > Now() ) )"
	else
		bantype_sql = "bantype = '[bantype_str]'"
	var/sql = "SELECT id FROM [format_table_name("ban")] WHERE ckey = :ckey AND [bantype_sql] AND (unbanned is null OR unbanned = false)"
	var/list/sql_args = list("ckey" = ckey)
	if(job)
		sql += " AND job = :job"
		sql_args["job"] = job

	if(!SSdbcore.Connect())
		return

	var/ban_id
	var/ban_number = 0 //failsafe

	var/datum/db_query/query_unban_get_id = SSdbcore.NewQuery(sql, sql_args)
	if(!query_unban_get_id.warn_execute())
		qdel(query_unban_get_id)
		return
	while(query_unban_get_id.NextRow())
		ban_id = query_unban_get_id.item[1]
		ban_number++;
	qdel(query_unban_get_id)

	if(ban_number == 0)
		to_chat(usr, "<span class='danger'>Database update failed due to no bans fitting the search criteria. If this is not a legacy ban you should contact the database admin.</span>")
		return

	if(ban_number > 1)
		to_chat(usr, "<span class='danger'>Database update failed due to multiple bans fitting the search criteria. Note down the ckey, job and current time and contact the database admin.</span>")
		return

	if(istext(ban_id))
		ban_id = text2num(ban_id)
	if(!isnum(ban_id))
		to_chat(usr, "<span class='danger'>Database update failed due to a ban ID mismatch. Contact the database admin.</span>")
		return

	if(!can_continue_admin_action(action_client, R_BAN))
		return
	return DB_ban_unban_by_id(ban_id)

/datum/admins/proc/DB_ban_edit(banid = null, param = null)

	var/client/action_client = owner
	if(!can_continue_admin_action(action_client, R_BAN))
		return

	if(!IS_FINITE(banid) || banid <= 0 || round(banid) != banid || !istext(param))
		to_chat(usr, "Cancelled")
		return

	var/datum/db_query/query_edit_ban_get_details = SSdbcore.NewQuery(
		"SELECT IFNULL((SELECT byond_key FROM [format_table_name("player")] WHERE [format_table_name("player")].ckey = [format_table_name("ban")].ckey), ckey), duration, reason, job FROM [format_table_name("ban")] WHERE id = :id",
		list("id" = banid)
	)
	if(!query_edit_ban_get_details.warn_execute())
		qdel(query_edit_ban_get_details)
		return

	if(!can_continue_admin_action(action_client, R_BAN))
		qdel(query_edit_ban_get_details)
		return
	var/e_key = action_client.key	//Editing admin key
	var/actor_name = key_name_admin(usr)
	var/p_key				//(banned) Player key
	var/duration			//Old duration
	var/reason				//Old reason
	var/job

	if(query_edit_ban_get_details.NextRow())
		p_key = query_edit_ban_get_details.item[1]
		duration = query_edit_ban_get_details.item[2]
		reason = query_edit_ban_get_details.item[3]
		job = query_edit_ban_get_details.item[4]
	else
		to_chat(usr, "Invalid ban id. Contact the database admin")
		qdel(query_edit_ban_get_details)
		return
	qdel(query_edit_ban_get_details)

	var/value

	switch(param)
		if("reason")
			if(!value)
				value = tgui_input_text(usr, "Insert the new reason for [p_key]'s ban", "New Reason", reason)
				if(!value)
					to_chat(usr, "Cancelled")
					return

			if(!can_continue_admin_action(action_client, R_BAN))
				return
			var/edit = "- [e_key] changed ban reason from \"[reason]\" to \"[value]\"\n"
			var/datum/db_query/query_edit_ban_reason = SSdbcore.NewQuery(
				"UPDATE [format_table_name("ban")] SET reason = :reason, edits = CONCAT(edits, :edit) WHERE id = :id",
				list("reason" = value, "edit" = edit, "id" = banid)
			)
			if(!query_edit_ban_reason.warn_execute())
				qdel(query_edit_ban_reason)
				return
			qdel(query_edit_ban_reason)
			message_admins("[actor_name] has edited a ban for [html_encode(p_key)]'s reason from [html_encode(reason)] to [html_encode(value)]")
		if("duration")
			if(!value)
				value = tgui_input_number(usr, "Insert the new duration (in minutes) for [p_key]'s ban", "New Duration", duration)
				if(!IS_FINITE(value) || !value)
					to_chat(usr, "Cancelled")
					return

			if(!can_continue_admin_action(action_client, R_BAN))
				return
			var/edit = "- [e_key] changed ban duration from [duration] to [value]\n"
			var/datum/db_query/query_edit_ban_duration = SSdbcore.NewQuery(
				"UPDATE [format_table_name("ban")] SET duration = :duration, edits = CONCAT(edits, :edit), expiration_time = DATE_ADD(bantime, INTERVAL :duration MINUTE) WHERE id = :id",
				list("duration" = value, "edit" = edit, "id" = banid)
			)
			if(!query_edit_ban_duration.warn_execute())
				qdel(query_edit_ban_duration)
				return
			qdel(query_edit_ban_duration)
			message_admins("[actor_name] has edited a ban for [html_encode(p_key)]'s duration from [html_encode("[duration]")] to [value]")
		if("unban")
			if(tgui_alert(usr, "Unban [p_key]?", "Unban?", list("Yes", "No")) == "Yes")
				if(!can_continue_admin_action(action_client, R_BAN))
					return
				DB_ban_unban_by_id(banid)
				return
			else
				to_chat(usr, "Cancelled")
				return
		else
			to_chat(usr, "Cancelled")
			return
	if(appearance_paint_ban_role(job))
		refresh_appearance_paint_bans(ckey(p_key))

/datum/admins/proc/DB_ban_unban_by_id(id)

	var/client/action_client = owner
	if(!can_continue_admin_action(action_client, R_BAN))
		return

	var/sql = "SELECT IFNULL((SELECT byond_key FROM [format_table_name("player")] WHERE [format_table_name("player")].ckey = [format_table_name("ban")].ckey), ckey), job FROM [format_table_name("ban")] WHERE id = :id"

	if(!SSdbcore.Connect())
		return

	var/ban_number = 0 //failsafe

	var/p_key
	var/job
	var/datum/db_query/query_unban_get_ckey = SSdbcore.NewQuery(sql, list("id" = id))
	if(!query_unban_get_ckey.warn_execute())
		qdel(query_unban_get_ckey)
		return
	while(query_unban_get_ckey.NextRow())
		p_key = query_unban_get_ckey.item[1]
		job = query_unban_get_ckey.item[2]
		ban_number++;
	qdel(query_unban_get_ckey)

	if(ban_number == 0)
		to_chat(usr, "<span class='danger'>Database update failed due to a ban id not being present in the database.</span>")
		return

	if(ban_number > 1)
		to_chat(usr, "<span class='danger'>Database update failed due to multiple bans having the same ID. Contact the database admin.</span>")
		return

	if(!can_continue_admin_action(action_client, R_BAN))
		return

	var/unban_ckey = action_client.ckey
	var/unban_computerid = action_client.computer_id
	var/unban_ip = action_client.address
	var/actor_key = action_client.key
	var/actor_name = key_name_admin(usr)

	var/sql_update = "UPDATE [format_table_name("ban")] SET unbanned = 1, unbanned_datetime = Now(), unbanned_ckey = :ckey, unbanned_computerid = :computerid, unbanned_ip = INET_ATON(:ip) WHERE id = :id"
	var/datum/db_query/query_unban = SSdbcore.NewQuery(sql_update, list("ckey" = unban_ckey, "computerid" = unban_computerid, "ip" = unban_ip, "id" = id))
	if(!query_unban.warn_execute())
		qdel(query_unban)
		return
	qdel(query_unban)
	SSdismissal_terms?.on_ban_lifted(id) // BLUEMOON ADD - синхронизация сроков отстранения системы увольнения
	if(appearance_paint_ban_role(job))
		refresh_appearance_paint_bans(ckey(p_key))
	message_admins("[actor_name] has lifted [html_encode(p_key)]'s ban.")

	GLOB.bot_event_sending_que += list(list(
		"type" = "unban_a",
		"title" = "Разбан",
		"player" = p_key,
		"admin" = actor_key,
		"round" = GLOB.round_id,
	))
	return TRUE

/client/proc/DB_ban_panel()
	set category = "Admin.Player Interaction"
	set name = "Banning & Unbanning"
	set desc = "SQL ban lookup, custom ban, job role grid (WhiteMoon-style)"

	if(!holder)
		return

	holder.DB_ban_panel()


/datum/admins/proc/DB_ban_panel(playerckey, adminckey, ip, cid, page = 0)
	if(!usr.client)
		return

	if(!check_rights(R_BAN))
		return

	var/datum/ban_panel/panel = new(playerckey, adminckey, ip, cid, page)
	panel.ui_interact(usr)
