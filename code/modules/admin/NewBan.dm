GLOBAL_VAR(CMinutes)
GLOBAL_DATUM(Banlist, /savefile)
GLOBAL_PROTECT(Banlist)

/// A pending ban selects an account and connection, including originally disconnected bodies.
/proc/admin_ban_target_current(mob/target, list/expected)
	if(QDELETED(target) || !islist(expected) || !expected["ckey"] || resolve_mob_ban_ckey(target) != expected["ckey"])
		return FALSE
	if(expected["has_client"] && !expected["client"])
		return FALSE
	return target.client == expected["client"]

/datum/admins/proc/can_continue_new_ban(client/action_client, mob/target, list/expected, protect_disconnected_admins = FALSE)
	if(!can_continue_admin_action(action_client, R_BAN) || !admin_ban_target_current(target, expected) || target.client?.holder)
		return FALSE
	if(protect_disconnected_admins && (GLOB.admin_datums[expected["ckey"]] || GLOB.deadmins[expected["ckey"]]))
		return FALSE
	return TRUE

/// Serialize both stores for one account, without holding the lock during dialogs.
/proc/run_ban_storage_change(ban_ckey, datum/callback/change)
	var/static/list/in_progress = list()
	UNTIL(!in_progress[ban_ckey])
	in_progress[ban_ckey] = TRUE
	try
		. = change.Invoke()
	catch(var/exception/error)
		in_progress -= ban_ckey
		throw error
	in_progress -= ban_ckey

/datum/admins/proc/new_ban_db_confirmation(mob/target, target_ckey)
	var/guest_key = IsGuestKey(target.key || target.mind?.key)
	return SSdbcore.Connect() ? confirm_ban_ckey(target_ckey, guest_key) : "DB Connect issue"

/// Finish all confirmation dialogs before either storage implementation is entered.
/datum/admins/proc/persist_new_ban(client/action_client, mob/target, list/expected, computerid, address, reason, duration, permanent = FALSE, record_ip = TRUE, protect_disconnected_admins = FALSE)
	if(!can_continue_new_ban(action_client, target, expected, protect_disconnected_admins))
		return FALSE
	var/admin_ckey = action_client?.ckey
	var/target_ckey = expected["ckey"]
	var/legacy = CONFIG_GET(flag/ban_legacy_system)
	var/db_result = new_ban_db_confirmation(target, target_ckey)
	if(db_result == "Canceled" || db_result == "Not enough rights" || !can_continue_new_ban(action_client, target, expected, protect_disconnected_admins))
		return FALSE
	if(!legacy && db_result != TRUE)
		return FALSE
	return persist_confirmed_new_ban(action_client, target, expected, computerid, address, reason, duration, permanent, record_ip, protect_disconnected_admins, admin_ckey, legacy, db_result)

/datum/admins/proc/persist_confirmed_new_ban(client/action_client, mob/target, list/expected, computerid, address, reason, duration, permanent, record_ip, protect_disconnected_admins, admin_ckey, legacy, db_result)
	// Loading expires old entries, which takes the same account lock during removal.
	if(!GLOB.Banlist)
		LoadBans()
	. = run_ban_storage_change(expected["ckey"], CALLBACK(src, PROC_REF(persist_new_ban_locked), action_client, target, expected, computerid, address, reason, duration, permanent, record_ip, protect_disconnected_admins, admin_ckey, legacy, db_result))
	if(.)
		// Notes can prompt for an expiry; both ban stores are already consistent.
		create_message("note", expected["ckey"], admin_ckey, permanent ? "Permanently banned - [reason]" : "Banned for [duration] minutes - [reason]", null, null, 0, 0, null, 0, 0, dont_announce_to_events = TRUE)

/// Once the authoritative store accepts a ban, finish it using captured identifiers.
/datum/admins/proc/persist_new_ban_locked(client/action_client, mob/target, list/expected, computerid, address, reason, duration, permanent, record_ip, protect_disconnected_admins, admin_ckey, legacy, db_result)
	if(!can_continue_new_ban(action_client, target, expected, protect_disconnected_admins))
		return FALSE
	var/target_ckey = expected["ckey"]
	var/legacy_ip = permanent && record_ip ? address : null
	if(legacy && !AddBan(target_ckey, computerid, reason, admin_ckey, !permanent, permanent ? 0 : duration, legacy_ip, create_note = FALSE))
		return FALSE
	// SQL is optional after a committed legacy ban; never retarget it after a wait.
	if(!legacy || (db_result == TRUE && can_continue_new_ban(action_client, target, expected, protect_disconnected_admins)))
		db_result = DB_ban_record(permanent ? BANTYPE_PERMA : BANTYPE_TEMP, target, permanent ? -1 : duration, reason, record_ip = record_ip, ckey_confirmed = TRUE)
	if(!legacy && db_result != TRUE)
		return FALSE
	if(!legacy)
		AddBan(target_ckey, computerid, reason, admin_ckey, !permanent, permanent ? 0 : duration, legacy_ip, create_note = FALSE)
	else if(db_result != TRUE)
		log_admin("[admin_ckey]'s legacy ban of [target_ckey] was saved, but its optional SQL copy failed: [db_result].")
	return TRUE


/proc/CheckBan(ckey, id, address)
	if(!GLOB.Banlist)		// if Banlist cannot be located for some reason
		LoadBans()		// try to load the bans
		if(!GLOB.Banlist)	// uh oh, can't find bans!
			return FALSE	// ABORT ABORT ABORT

	. = list()
	var/appeal
	var/bran = CONFIG_GET(string/banappeals)
	if(bran)
		appeal = "\nFor more information on your ban, or to appeal, head to <a href='[bran]'>[bran]</a>"
	GLOB.Banlist.cd = "/base"
	if( "[ckey][id]" in GLOB.Banlist.dir )
		GLOB.Banlist.cd = "[ckey][id]"
		if (GLOB.Banlist["temp"])
			if (!GetExp(GLOB.Banlist["minutes"]))
				ClearTempbans()
				return FALSE
			else
				.["desc"] = "\nReason: [GLOB.Banlist["reason"]]\nExpires: [GetExp(GLOB.Banlist["minutes"])]\nBy: [GLOB.Banlist["bannedby"]] during round ID [GLOB.Banlist["roundid"]][appeal]"
		else
			GLOB.Banlist.cd	= "/base/[ckey][id]"
			.["desc"]	= "\nReason: [GLOB.Banlist["reason"]]\nExpires: <B>PERMANENT</B>\nBy: [GLOB.Banlist["bannedby"]] during round ID [GLOB.Banlist["roundid"]][appeal]"
		.["reason"]	= "ckey/id"
		return .
	else
		for (var/A in GLOB.Banlist.dir)
			GLOB.Banlist.cd = "/base/[A]"
			var/matches
			if( ckey == GLOB.Banlist["key"] )
				matches += "ckey"
			if( id == GLOB.Banlist["id"] )
				if(matches)
					matches += "/"
				matches += "id"
			if( address == GLOB.Banlist["ip"] )
				if(matches)
					matches += "/"
				matches += "ip"

			if(matches)
				if(GLOB.Banlist["temp"])
					if (!GetExp(GLOB.Banlist["minutes"]))
						ClearTempbans()
						return FALSE
					else
						.["desc"] = "\nReason: [GLOB.Banlist["reason"]]\nExpires: [GetExp(GLOB.Banlist["minutes"])]\nBy: [GLOB.Banlist["bannedby"]] during round ID [GLOB.Banlist["roundid"]][appeal]"
				else
					.["desc"] = "\nReason: [GLOB.Banlist["reason"]]\nExpires: <B>PERMENANT</B>\nBy: [GLOB.Banlist["bannedby"]] during round ID [GLOB.Banlist["roundid"]][appeal]"
				.["reason"] = matches
				return .
	return FALSE

/proc/UpdateTime() //No idea why i made this a proc.
	GLOB.CMinutes = (world.realtime / 10) / 60
	return TRUE

/proc/LoadBans()
	if(!CONFIG_GET(flag/ban_legacy_system))
		return

#ifdef UNIT_TESTS
	// The world holds this savefile open all round: parallel test shards each need their own.
	var/banlist_path = "data/unit_tests/[unit_test_shard_subdir()]banlist.bdb"
#else
	var/banlist_path = "data/banlist.bdb"
#endif
	var/banlist_lock_path = "[banlist_path].lk"
	if(fexists(banlist_lock_path))
		fdel(banlist_lock_path)

	try
		GLOB.Banlist = new /savefile(banlist_path)
	catch(var/exception/e)
		stack_trace("LoadBans(): failed to open legacy banlist [banlist_path]: [e]. Recreating savefile.")
		log_admin("Legacy banlist savefile is invalid; attempting to recreate [banlist_path].")
		if(fexists(banlist_lock_path))
			fdel(banlist_lock_path)
		if(fexists(banlist_path))
			var/banlist_backup_path = "[banlist_path].corrupt"
			if(fexists(banlist_backup_path))
				fdel(banlist_backup_path)
			fcopy(banlist_path, banlist_backup_path)
			fdel(banlist_path)
		try
			GLOB.Banlist = new /savefile(banlist_path)
		catch(var/exception/recreate_error)
			stack_trace("LoadBans(): failed to recreate legacy banlist [banlist_path]: [recreate_error]")
			log_admin("Failed to recreate legacy banlist savefile.")
			return FALSE
	log_admin("Loading Banlist")

	if (!length(GLOB.Banlist.dir))
		log_admin("Banlist is empty.")

	if (!GLOB.Banlist.dir.Find("base"))
		log_admin("Banlist missing base dir.")
		GLOB.Banlist.dir.Add("base")
		GLOB.Banlist.cd = "/base"
	else if (GLOB.Banlist.dir.Find("base"))
		GLOB.Banlist.cd = "/base"

	ClearTempbans()
	return TRUE

/proc/ClearTempbans()
	UpdateTime()

	GLOB.Banlist.cd = "/base"
	for (var/A in GLOB.Banlist.dir)
		GLOB.Banlist.cd = "/base/[A]"
		if (!GLOB.Banlist["key"] || !GLOB.Banlist["id"])
			RemoveBan(A)
			log_admin("Invalid Ban.")
			message_admins("Invalid Ban.")
			continue

		if (!GLOB.Banlist["temp"])
			continue
		if (GLOB.CMinutes >= GLOB.Banlist["minutes"])
			RemoveBan(A)

	return TRUE


/proc/AddBan(key, computerid, reason, bannedby, temp, minutes, address, create_note = TRUE)
	if(!GLOB.Banlist)
		LoadBans()
		if(!GLOB.Banlist)
			return FALSE

	var/bantimestamp
	var/ban_ckey = ckey(key)
	if (temp)
		UpdateTime()
		bantimestamp = GLOB.CMinutes + minutes

	GLOB.Banlist.cd = "/base"
	if ( GLOB.Banlist.dir.Find("[ban_ckey][computerid]") )
		to_chat(usr, text("<span class='danger'>Ban already exists.</span>"))
		return FALSE
	else
		GLOB.Banlist.dir.Add("[ban_ckey][computerid]")
		GLOB.Banlist.cd = "/base/[ban_ckey][computerid]"
		WRITE_FILE(GLOB.Banlist["key"], ban_ckey)
		WRITE_FILE(GLOB.Banlist["id"], computerid)
		WRITE_FILE(GLOB.Banlist["ip"], address)
		WRITE_FILE(GLOB.Banlist["reason"], reason)
		WRITE_FILE(GLOB.Banlist["bannedby"], bannedby)
		WRITE_FILE(GLOB.Banlist["temp"], temp)
		WRITE_FILE(GLOB.Banlist["roundid"], GLOB.round_id)
		if (temp)
			WRITE_FILE(GLOB.Banlist["minutes"], bantimestamp)
		if(create_note && !temp)
			create_message("note", key, bannedby, "Permanently banned - [reason]", null, null, 0, 0, null, 0, 0, dont_announce_to_events = TRUE)
		else if(create_note)
			create_message("note", key, bannedby, "Banned for [minutes] minutes - [reason]", null, null, 0, 0, null, 0, 0, dont_announce_to_events = TRUE)

	GLOB.bot_event_sending_que += list(list(
		"type" = "ban",
		"player" = ban_ckey,
		"admin" = bannedby,
		"reason" = reason,
		"banduration" = minutes,
		"bantimestamp" = SQLtime(),
		"round" = GLOB.round_id,
		"temp" = temp
	))

	return TRUE

/// Read only an existing direct legacy entry; never create a directory from an href.
/proc/legacy_ban_entry_snapshot(savefile/banlist, foldername)
	if(!banlist || !istext(foldername) || !length(foldername) || foldername == "." || foldername == ".." || findtext(foldername, "/") || findtext(foldername, "\\"))
		return null
	var/previous_directory = banlist.cd
	banlist.cd = "/"
	if(!("base" in banlist.dir))
		banlist.cd = previous_directory
		return null
	banlist.cd = "/base"
	if(!(foldername in banlist.dir))
		banlist.cd = previous_directory
		return null
	banlist.cd = "/base/[foldername]"
	var/list/entry = list()
	for(var/field in list("key", "id", "ip", "reason", "bannedby", "temp", "minutes", "roundid"))
		entry[field] = banlist[field]
	banlist.cd = previous_directory
	return entry

/proc/legacy_ban_entry_matches(savefile/banlist, foldername, list/expected_entry)
	if(!islist(expected_entry))
		return FALSE
	var/list/current_entry = legacy_ban_entry_snapshot(banlist, foldername)
	if(!current_entry || current_entry.len != expected_entry.len)
		return FALSE
	for(var/field in current_entry)
		if(current_entry[field] != expected_entry[field])
			return FALSE
	return TRUE

/datum/admins/proc/can_continue_legacy_ban(client/action_client, savefile/banlist, foldername, list/expected_entry)
	return can_continue_admin_action(action_client, R_BAN) && banlist == GLOB.Banlist && legacy_ban_entry_matches(banlist, foldername, expected_entry)

/proc/RemoveBan(foldername)
	var/savefile/banlist = GLOB.Banlist
	var/list/entry = legacy_ban_entry_snapshot(banlist, foldername)
	if(!entry)
		return FALSE
	var/client/action_client = usr?.client
	var/datum/admins/action_holder = action_client?.holder
	return run_ban_storage_change(ckey(entry["key"]), CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(remove_ban_locked), foldername, banlist, entry, action_client, action_holder, !!action_holder))

/proc/remove_ban_locked(foldername, savefile/banlist, list/entry, client/action_client, datum/admins/action_holder, requires_authorization)
	if(banlist != GLOB.Banlist || !legacy_ban_entry_matches(banlist, foldername, entry))
		return FALSE
	if(requires_authorization && !action_holder?.can_continue_admin_action(action_client, R_BAN))
		return FALSE
	var/key
	var/id

	GLOB.Banlist.cd = "/base/[foldername]"
	GLOB.Banlist["key"] >> key
	GLOB.Banlist["id"] >> id
	GLOB.Banlist.cd = "/base"

	if (!GLOB.Banlist.dir.Remove(foldername))
		return FALSE

	if(!usr)
		log_admin_private("Ban Expired: [key]")
		message_admins("Ban Expired: [key]")
	else
		ban_unban_log_save("[key_name(usr)] unbanned [key]")
		log_admin_private("[key_name(usr)] unbanned [key]")
		message_admins("[key_name_admin(usr)] unbanned: [key]")
	for (var/A in GLOB.Banlist.dir.Copy())
		GLOB.Banlist.cd = "/base/[A]"
		if (key == GLOB.Banlist["key"] /*|| id == Banlist["id"]*/)
			GLOB.Banlist.cd = "/base"
			GLOB.Banlist.dir.Remove(A)
			continue
	GLOB.Banlist.cd = "/base"

	GLOB.bot_event_sending_que += list(list(
		"type" = "unban",
		"player" = key,
		"admin" = usr ? usr.key : null,
		"round" = GLOB.round_id
	))

	// Finish the local removal before SQL can suspend and other legacy entries change.
	if(usr?.client?.holder)
		usr.client.holder.DB_ban_unban(ckey(key), BANTYPE_ANY_FULLBAN)

	return TRUE

/proc/GetExp(minutes as num)
	UpdateTime()
	var/exp = minutes - GLOB.CMinutes
	if (exp <= 0)
		return FALSE
	else
		var/timeleftstring
		if (exp >= 1440) //1440 = 1 day in minutes
			timeleftstring = "[round(exp / 1440, 0.1)] Days"
		else if (exp >= 60) //60 = 1 hour in minutes
			timeleftstring = "[round(exp / 60, 0.1)] Hours"
		else
			timeleftstring = "[exp] Minutes"
		return timeleftstring

/datum/admins/proc/unbanpanel()
	if(!can_continue_admin_action(owner, R_BAN))
		return
	if(!GLOB.Banlist)
		to_chat(usr, "<span class='danger'>Legacy banlist is not loaded.</span>")
		return

	var/count = 0
	var/dat = ""
	GLOB.Banlist.cd = "/base"
	for (var/A in GLOB.Banlist.dir)
		count++
		GLOB.Banlist.cd = "/base/[A]"
		var/ref		= "[REF(src)]"
		var/key		= GLOB.Banlist["key"]
		var/id		= GLOB.Banlist["id"]
		var/ip		= GLOB.Banlist["ip"]
		var/reason	= GLOB.Banlist["reason"]
		var/by		= GLOB.Banlist["bannedby"]
		var/expiry
		if(GLOB.Banlist["temp"])
			expiry = GetExp(GLOB.Banlist["minutes"])
			if(!expiry)
				expiry = "Removal Pending"
		else
			expiry = "Permaban"

		var/ban_param = url_encode("[key][id]")
		dat += "<tr><td><a href='?src=[ref];[HrefToken()];unbanf=[ban_param]'>(Р) Разбанить</a> <a href='?src=[ref];[HrefToken()];unbane=[ban_param]'>(И) Изменить</a></td><td><b>[html_encode(key)]</b></td><td>[html_encode("[id]")]</td><td>[html_encode(ip)]</td><td>[expiry]</td><td>[html_encode(by)]</td><td>[html_encode(html_decode(reason))]</td></tr>"

	if(!count)
		dat = "<tr><td colspan='7' class='legacy-unban-empty'>No entries in the legacy banlist (data/banlist.bdb). This is normal for a fresh local server.</td></tr>"
	else
		dat = "<thead><tr><th>Actions</th><th>Key</th><th>Computer ID</th><th>IP</th><th>Expires</th><th>Banned by</th><th>Reason</th></tr></thead><tbody>[dat]</tbody>"

	var/html = {"<div class='ban-panel-wrap'><div class='ban-panel-main legacy-unban-main'>"}
	html += "<div class='ban-panel-add-card'><h2>Legacy unban panel</h2>"
	html += "<div class='ban-panel-hint'>Uses the local savefile banlist (<b>data/banlist.bdb</b>), not the SQL <b>ban</b> table. For full DB search/unban, disable <b>ban_legacy_system</b> and connect MySQL.</div>"
	html += "<div style='margin-top:8px;color:#98b0c3;font-size:11px'><b>(U)</b> = Unban &nbsp; <b>(E)</b> = Edit — <span style='color:#6dcc7a'>[count] ban[count == 1 ? "" : "s"]</span></div></div>"
	html += "<table class='legacy-ban-table'>[dat]</table>"
	html += "</div></div>"

	var/datum/browser/popup = new(usr, "unbanp", "Unban Panel", 900, 520)
	popup.add_stylesheet("unbanpanelcss", 'html/admin/unbanpanel.css')
	popup.add_stylesheet("banlookupcss", 'html/admin/banlookup.css')
	popup.set_content(html)
	popup.open(FALSE)

//////////////////////////////////// DEBUG ////////////////////////////////////

/proc/CreateBans()

	UpdateTime()

	var/i
	var/last

	for(i=0, i<1001, i++)
		var/a = pick(1,0)
		var/b = pick(1,0)
		if(b)
			GLOB.Banlist.cd = "/base"
			GLOB.Banlist.dir.Add("trash[i]trashid[i]")
			GLOB.Banlist.cd = "/base/trash[i]trashid[i]"
			WRITE_FILE(GLOB.Banlist["key"], "trash[i]")
		else
			GLOB.Banlist.cd = "/base"
			GLOB.Banlist.dir.Add("[last]trashid[i]")
			GLOB.Banlist.cd = "/base/[last]trashid[i]"
			WRITE_FILE(GLOB.Banlist["key"], last)
		WRITE_FILE(GLOB.Banlist["id"], "trashid[i]")
		WRITE_FILE(GLOB.Banlist["reason"], "Trashban[i].")
		WRITE_FILE(GLOB.Banlist["temp"], a)
		WRITE_FILE(GLOB.Banlist["minutes"], GLOB.CMinutes + rand(1,2000))
		WRITE_FILE(GLOB.Banlist["bannedby"], "trashmin")
		last = "trash[i]"

	GLOB.Banlist.cd = "/base"

/proc/ClearAllBans()
	GLOB.Banlist.cd = "/base"
	for (var/A in GLOB.Banlist.dir)
		RemoveBan(A)
