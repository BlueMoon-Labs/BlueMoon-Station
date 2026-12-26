/client/proc/edit_admin_permissions()
	set category = "Admin"
	set name = "Permissions Panel"
	set desc = "Изменение разрешений администратора"
	if(!check_rights(R_PERMISSIONS))
		return
	usr.client.holder.edit_admin_permissions()

/datum/admins/proc/edit_admin_permissions(action, target, operation, page)
	if(!can_edit_permissions())
		return
	var/client/editor = owner
	var/list/output = list("<link rel='stylesheet' type='text/css' href='panels.css'><a href='?_src_=holder;[HrefToken()];editrightsbrowser=1'>\[Permissions\]</a>")
	if(action)
		output += " | <a href='?_src_=holder;[HrefToken()];editrightsbrowserlog=1;editrightspage=0'>\[Log\]</a> | <a href='?_src_=holder;[HrefToken()];editrightsbrowsermanage=1'>\[Management\]</a><hr style='background:#000000; border:0; height:3px'>"
	else
		output += "<br><a href='?_src_=holder;[HrefToken()];editrightsbrowserlog=1;editrightspage=0'>\[Log\]</a><br><a href='?_src_=holder;[HrefToken()];editrightsbrowsermanage=1'>\[Management\]</a>"
	if(action == 1)
		var/logcount = 0
		var/logssperpage = 20
		var/pagecount = 0
		page = text2num(page)
		var/datum/db_query/query_count_admin_logs = SSdbcore.NewQuery(
			"SELECT COUNT(id) FROM [format_table_name("admin_log")] WHERE (:target IS NULL OR adminckey = :target) AND (:operation IS NULL OR operation = :operation)",
			list("target" = target, "operation" = operation)
		)
		if(!query_count_admin_logs.warn_execute() || !can_edit_permissions() || owner != editor)
			qdel(query_count_admin_logs)
			return
		if(query_count_admin_logs.NextRow())
			logcount = text2num(query_count_admin_logs.item[1])
		qdel(query_count_admin_logs)
		if(logcount > logssperpage)
			var/target_param = url_encode(target || "")
			var/operation_param = url_encode(operation || "")
			output += "<br><b>Page: </b>"
			while(logcount > 0)
				output += "|<a href='?_src_=holder;[HrefToken()];editrightsbrowserlog=1;editrightstarget=[target_param];editrightsoperation=[operation_param];editrightspage=[pagecount]'>[pagecount == page ? "<b>\[[pagecount]\]</b>" : "\[[pagecount]\]"]</a>"
				logcount -= logssperpage
				pagecount++
			output += "|"
		var/datum/db_query/query_search_admin_logs = SSdbcore.NewQuery({"
			SELECT
				datetime,
				round_id,
				IFNULL((SELECT byond_key FROM [format_table_name("player")] WHERE ckey = adminckey), adminckey),
				operation,
				IF(ckey IS NULL, target, byond_key),
				log
			FROM [format_table_name("admin_log")]
			LEFT JOIN [format_table_name("player")] ON target = ckey
			WHERE (:target IS NULL OR ckey = :target) AND (:operation IS NULL OR operation = :operation)
			ORDER BY datetime DESC
			LIMIT :skip, :take
		"}, list("target" = target, "operation" = operation, "skip" = logssperpage * page, "take" = logssperpage))
		if(!query_search_admin_logs.warn_execute() || !can_edit_permissions() || owner != editor)
			qdel(query_search_admin_logs)
			return
		while(query_search_admin_logs.NextRow())
			var/datetime = query_search_admin_logs.item[1]
			var/round_id = query_search_admin_logs.item[2]
			var/admin_key  = query_search_admin_logs.item[3]
			operation = query_search_admin_logs.item[4]
			target = query_search_admin_logs.item[5]
			var/log = query_search_admin_logs.item[6]
			output += "<p style='margin:0px'><b>[datetime] | Round ID [round_id] | Admin [html_encode(admin_key)] | Operation [html_encode(operation)] on [html_encode(target)]</b><br>[html_encode(log)]</p><hr style='background:#000000; border:0; height:3px'>"
		qdel(query_search_admin_logs)
	if(action == 2)
		output += "<h3>Admin ckeys with invalid ranks</h3>"
		var/datum/db_query/query_check_admin_errors = SSdbcore.NewQuery("SELECT IFNULL((SELECT byond_key FROM [format_table_name("player")] WHERE [format_table_name("player")].ckey = [format_table_name("admin")].ckey), ckey), [format_table_name("admin")].`rank` FROM [format_table_name("admin")] LEFT JOIN [format_table_name("admin_ranks")] ON [format_table_name("admin_ranks")].`rank` = [format_table_name("admin")].`rank` WHERE [format_table_name("admin_ranks")].`rank` IS NULL")
		if(!query_check_admin_errors.warn_execute() || !can_edit_permissions() || owner != editor)
			qdel(query_check_admin_errors)
			return
		while(query_check_admin_errors.NextRow())
			var/admin_key = query_check_admin_errors.item[1]
			var/admin_rank = query_check_admin_errors.item[2]
			var/admin_param = url_encode(admin_key)
			output += "[html_encode(admin_key)] has non-existent rank [html_encode(admin_rank)] | <a href='?_src_=holder;[HrefToken()];editrightsbrowsermanage=1;editrightschange=[admin_param]'>\[Change Rank\]</a> | <a href='?_src_=holder;[HrefToken()];editrightsbrowsermanage=1;editrightsremove=[admin_param]'>\[Remove\]</a>"
			output += "<hr style='background:#000000; border:0; height:1px'>"
		qdel(query_check_admin_errors)
		output += "<h3>Unused ranks</h3>"
		var/datum/db_query/query_check_unused_rank = SSdbcore.NewQuery("SELECT [format_table_name("admin_ranks")].`rank`, flags, exclude_flags, can_edit_flags FROM [format_table_name("admin_ranks")] LEFT JOIN [format_table_name("admin")] ON [format_table_name("admin")].`rank` = [format_table_name("admin_ranks")].`rank` WHERE [format_table_name("admin")].`rank` IS NULL")
		if(!query_check_unused_rank.warn_execute() || !can_edit_permissions() || owner != editor)
			qdel(query_check_unused_rank)
			return
		while(query_check_unused_rank.NextRow())
			var/admin_rank = query_check_unused_rank.item[1]
			output += {"Rank [html_encode(admin_rank)] is not held by any admin | <a href='?_src_=holder;[HrefToken()];editrightsbrowsermanage=1;editrightsremoverank=[url_encode(admin_rank)]'>\[Remove\]</a>
			<br>Permissions: [rights2text(text2num(query_check_unused_rank.item[2])," ")]
			<br>Denied: [rights2text(text2num(query_check_unused_rank.item[3])," ", "-")]
			<br>Allowed to edit: [rights2text(text2num(query_check_unused_rank.item[4])," ", "*")]
			<hr style='background:#000000; border:0; height:1px'>"}
		qdel(query_check_unused_rank)
	else if(!action)
		output += {"
		<head>
		<meta http-equiv='Content-Type' content='text/html; charset=utf-8'>
		<title>Permissions Panel</title>
		<script type='text/javascript' src='search.js'></script>
		</head>
		<body onload='selectTextField();updateSearch();'>
		<div id='main'><table id='searchable' cellspacing='0'>
		<tr class='title'>
		<th style='width:150px;'>CKEY <a class='small' href='?src=[REF(src)];[HrefToken()];editrights=add'>\[+\]</a></th>
		<th style='width:125px;'>RANK</th>
		<th style='width:40%;'>PERMISSIONS</th>
		<th style='width:20%;'>DENIED</th>
		<th style='width:40%;'>ALLOWED TO EDIT</th>
		</tr>
		"}
		for(var/adm_ckey in GLOB.admin_datums+GLOB.deadmins)
			var/datum/admins/D = GLOB.admin_datums[adm_ckey]
			if(!D)
				D = GLOB.deadmins[adm_ckey]
				if (!D)
					continue
			var/deadminlink = ""
			if(D.owner)
				adm_ckey = D.owner.key
			if (D.deadmined)
				deadminlink = " <a class='small' href='?src=[REF(src)];[HrefToken()];editrights=activate;key=[adm_ckey]'>\[RA\]</a>"
			else
				deadminlink = " <a class='small' href='?src=[REF(src)];[HrefToken()];editrights=deactivate;key=[adm_ckey]'>\[DA\]</a>"
			output += "<tr>"
			output += "<td style='text-align:center;'>[adm_ckey]<br>[deadminlink]<a class='small' href='?src=[REF(src)];[HrefToken()];editrights=remove;key=[adm_ckey]'>\[-\]</a><a class='small' href='?src=[REF(src)];[HrefToken()];editrights=sync;key=[adm_ckey]'>\[SYNC TGDB\]</a></td>"
			output += "<td><a href='?src=[REF(src)];[HrefToken()];editrights=rank;key=[adm_ckey]'>[html_encode(D.rank.name)]</a></td>"
			output += "<td><a class='small' href='?src=[REF(src)];[HrefToken()];editrights=permissions;key=[adm_ckey]'>[rights2text(D.rank.include_rights," ")]</a></td>"
			output += "<td><a class='small' href='?src=[REF(src)];[HrefToken()];editrights=permissions;key=[adm_ckey]'>[rights2text(D.rank.exclude_rights," ", "-")]</a></td>"
			output += "<td><a class='small' href='?src=[REF(src)];[HrefToken()];editrights=permissions;key=[adm_ckey]'>[rights2text(D.rank.can_edit_rights," ", "*")]</a></td>"
			output += "</tr>"
		output += "</table></div><div id='top'><b>Search:</b> <input type='text' id='filter' value='' style='width:70%;' onkeyup='updateSearch();'></div></body>"
	if(QDELETED(usr) || !can_edit_permissions() || owner != editor)
		return
	usr << browse("<!DOCTYPE html><html>[jointext(output, "")]</html>","window=editrights;size=1000x650")

/// Permission dialogs belong to the initiating holder and require its current rights.
/datum/admins/proc/can_edit_permissions(use_db = FALSE)
	if(QDELETED(src) || !owner || usr?.client != owner || owner.holder != src)
		return FALSE
	if(IsAdminAdvancedProcCall() || !check_rights_for(owner, R_PERMISSIONS))
		return FALSE
	if(use_db && !check_rights_for(owner, R_DBRANKS))
		return FALSE
	return TRUE

/// An open dialog must still address the same registered holder and rank.
/proc/admin_permission_target_current(admin_ckey, datum/admins/expected, datum/admin_rank/expected_rank, list/active_admins, list/inactive_admins, check_rank = TRUE)
	if(!istext(admin_ckey) || !length(admin_ckey) || ckey(admin_ckey) != admin_ckey)
		return FALSE
	if(isnull(active_admins))
		active_admins = GLOB.admin_datums
	if(isnull(inactive_admins))
		inactive_admins = GLOB.deadmins
	var/datum/admins/current = active_admins[admin_ckey]
	var/datum/admins/inactive = inactive_admins[admin_ckey]
	if(current && inactive && current != inactive)
		return FALSE
	if(!current)
		current = inactive
	if(current != expected)
		return FALSE
	if(!expected)
		return isnull(expected_rank)
	return !QDELETED(expected) && expected.target == admin_ckey && (!check_rank || (!QDELETED(expected_rank) && expected.rank == expected_rank))

/// Lock only persistence and live completion, including shared ranks and audit waits.
/datum/admins/proc/run_admin_permission_change(admin_ckey, datum/callback/change, list/rank_names)
	if(!can_edit_permissions())
		return FALSE
	var/static/list/in_progress = list()
	var/list/lock_keys = list("admin:[admin_ckey]")
	for(var/rank_name in rank_names)
		if(istext(rank_name))
			lock_keys |= "rank:[lowertext(trim(rank_name))]"
	for(var/lock_key in lock_keys)
		if(in_progress[lock_key])
			to_chat(usr, span_warning("Изменение прав этого администратора или ранга уже выполняется. Повторите попытку после его завершения."), confidential = TRUE)
			return FALSE
	for(var/lock_key in lock_keys)
		in_progress[lock_key] = TRUE
	try
		. = change.Invoke()
	catch(var/exception/error)
		in_progress -= lock_keys
		throw error
	in_progress -= lock_keys

/datum/admins/proc/can_edit_admin_target(admin_ckey, datum/admins/D, datum/admin_rank/expected_rank, use_db, operation)
	if(!can_edit_permissions(use_db) || !admin_permission_target_current(admin_ckey, D, expected_rank))
		return FALSE
	if(!check_if_greater_rights_than_holder(D))
		return FALSE
	if(!CONFIG_GET(flag/admin_legacy_system))
		if(operation == "rank" && CONFIG_GET(flag/protect_legacy_admins) && (admin_ckey in GLOB.protected_admins))
			return FALSE
		if(operation == "permissions" && CONFIG_GET(flag/protect_legacy_ranks) && (expected_rank in GLOB.protected_ranks))
			return FALSE
	return TRUE

/datum/admins/proc/edit_rights_topic(list/href_list)
	if(!check_rights(R_PERMISSIONS))
		message_admins("[key_name_admin(usr)] attempted to edit admin permissions without sufficient rights.")
		log_admin("[key_name(usr)] attempted to edit admin permissions without sufficient rights.")
		return
	if(IsAdminAdvancedProcCall())
		to_chat(usr, "<span class='admin prefix'>Admin Edit blocked: Advanced ProcCall detected.</span>", confidential = TRUE)
		return
	var/datum/asset/permissions_assets = get_asset_datum(/datum/asset/simple/permissions)
	permissions_assets.send(owner)
	var/admin_key = href_list["key"]
	var/admin_ckey = ckey(admin_key)
	var/datum/admins/D = GLOB.admin_datums[admin_ckey]
	if(!D)
		D = GLOB.deadmins[admin_ckey]
	var/use_db
	var/task = href_list["editrights"]
	var/skip
	var/legacy_only
	if(task == "activate" || task == "deactivate" || task == "sync")
		skip = TRUE
	if(!CONFIG_GET(flag/admin_legacy_system) && CONFIG_GET(flag/protect_legacy_admins) && task == "rank")
		if(admin_ckey in GLOB.protected_admins)
			to_chat(usr, "<span class='admin prefix'>Editing the rank of this admin is blocked by server configuration.</span>", confidential = TRUE)
			return
	if(!CONFIG_GET(flag/admin_legacy_system) && CONFIG_GET(flag/protect_legacy_ranks) && task == "permissions")
		if(D?.rank in GLOB.protected_ranks)
			to_chat(usr, "<span class='admin prefix'>Editing the flags of this rank is blocked by server configuration.</span>", confidential = TRUE)
			return
	if(CONFIG_GET(flag/load_legacy_ranks_only) && (task == "add" || task == "rank" || task == "permissions"))
		to_chat(usr, "<span class='admin prefix'>Database rank loading is disabled, only temporary changes can be made to a rank's permissions and permanently creating a new rank is blocked.</span>", confidential = TRUE)
		legacy_only = TRUE
	if(check_rights(R_DBRANKS, FALSE))
		if(!skip)
			if(!SSdbcore.Connect())
				to_chat(usr, "<span class='danger'>Unable to connect to database, changes are temporary only.</span>", confidential = TRUE)
				use_db = FALSE
			else
				use_db = tgui_alert(usr, "Постоянные изменения сохраняются в базе для следующих раундов. Временные действуют только в текущем раунде.", "Постоянно или временно?", list("Permanent", "Temporary", "Cancel"))
				if(isnull(use_db) || use_db == "Cancel")
					return
				if(use_db == "Permanent")
					use_db = TRUE
				else
					use_db = FALSE
			if(!can_edit_permissions(use_db))
				return
	if(task != "add")
		D = GLOB.admin_datums[admin_ckey]
		if(!D)
			D = GLOB.deadmins[admin_ckey]
		if(!D)
			return
		if((task != "sync") && !check_if_greater_rights_than_holder(D))
			message_admins("[key_name_admin(usr)] attempted to change the rank of [admin_key] without sufficient rights.")
			log_admin("[key_name(usr)] attempted to change the rank of [admin_key] without sufficient rights.")
			return
	switch(task)
		if("add")
			admin_ckey = add_admin(admin_ckey, admin_key, use_db)
			if(!admin_ckey)
				return
			change_admin_rank(admin_ckey, admin_key, use_db, null, legacy_only)
		if("remove")
			remove_admin(admin_ckey, admin_key, use_db, D)
		if("rank")
			change_admin_rank(admin_ckey, admin_key, use_db, D, legacy_only)
		if("permissions")
			change_admin_flags(admin_ckey, admin_key, use_db, D, legacy_only)
		if("activate")
			force_readmin(admin_key, D)
		if("deactivate")
			force_deadmin(admin_key, D)
		if("sync")
			sync_lastadminrank(admin_ckey, admin_key, D)
	edit_admin_permissions()

/// Choose an unused key; persist_admin_rank creates its assignment with the checked rank.
/datum/admins/proc/add_admin(admin_ckey, admin_key, use_db, datum/admins/existing_admin)
	if(!can_edit_permissions(use_db))
		return FALSE
	if(admin_ckey)
		. = admin_ckey
	else
		admin_key = tgui_input_text(usr, "Введите логин нового администратора.", "Логин администратора", trim_input = FALSE)
		. = ckey(admin_key)
	if(!. || !can_edit_permissions(use_db))
		return FALSE
	var/datum/admin_rank/expected_rank = existing_admin?.rank
	if(!can_edit_admin_target(., existing_admin, expected_rank, use_db, "rank"))
		to_chat(usr, span_warning("The target or your permission to edit it has changed. Refresh the permissions panel."), confidential = TRUE)
		return FALSE
	if(use_db)
		//if an admin exists without a datum they won't be caught by the above
		var/datum/db_query/query_admin_in_db = SSdbcore.NewQuery(
			"SELECT 1 FROM [format_table_name("admin")] WHERE ckey = :ckey",
			list("ckey" = .)
		)
		if(!query_admin_in_db.warn_execute())
			qdel(query_admin_in_db)
			return FALSE
		if(query_admin_in_db.NextRow())
			qdel(query_admin_in_db)
			to_chat(usr, "<span class='danger'>[admin_key] already listed in admin database. Check the Management tab if they don't appear in the list of admins.</span>", confidential = TRUE)
			return FALSE
		qdel(query_admin_in_db)
		if(!can_edit_admin_target(., existing_admin, expected_rank, use_db, "rank"))
			return FALSE

/// Apply the existing strict rights hierarchy to the stored target as well as its live holder.
/proc/admin_can_manage_db_target(datum/admin_rank/editor, list/stored, is_self = FALSE, list/local_ranks)
	if(QDELETED(editor) || !islist(stored) || !stored["exists"])
		return FALSE
	if(!istext(stored["rank"]))
		return FALSE
	if(isnull(local_ranks))
		local_ranks = GLOB.admin_ranks
	// Text ranks override SQL masks at load time, even when no SQL rank row exists.
	for(var/datum/admin_rank/local_rank in local_ranks)
		if(lowertext(trim(local_rank.name)) != lowertext(trim(stored["rank"])))
			continue
		if(QDELETED(local_rank))
			return FALSE
		if(!is_self && editor.rights != R_EVERYTHING && (editor.rights == local_rank.rights || (editor.rights & local_rank.rights) != local_rank.rights))
			return FALSE
	// A truly dangling assignment remains repairable through Management.
	if(!stored["rank_exists"])
		return TRUE
	var/flags = stored["flags"]
	var/exclude_flags = stored["exclude_flags"]
	if(!isnum(flags) || !isnum(exclude_flags))
		return FALSE
	var/stored_rights = (flags ? flags : R_DEFAULT) & ~exclude_flags
	if(is_self || editor.rights == R_EVERYTHING)
		return TRUE
	return editor.rights != stored_rights && (editor.rights & stored_rights) == stored_rights

/// Read both the assignment and the permissions that a later SQL rank load would grant.
/datum/admins/proc/read_admin_db_target(admin_ckey)
	if(!can_edit_permissions(TRUE))
		return
	var/datum/db_query/query_target = SSdbcore.NewQuery({"
		SELECT a.`rank`, r.`rank`, r.flags, r.exclude_flags, r.can_edit_flags
		FROM [format_table_name("admin")] AS a
		LEFT JOIN [format_table_name("admin_ranks")] AS r ON r.`rank` = a.`rank`
		WHERE a.ckey = :admin_ckey
	"}, list("admin_ckey" = admin_ckey))
	if(!query_target.warn_execute())
		qdel(query_target)
		return
	var/list/stored = list("exists" = FALSE)
	if(query_target.NextRow())
		stored = list("exists" = TRUE, "rank" = query_target.item[1], "rank_exists" = !isnull(query_target.item[2]), "flags" = text2num(query_target.item[3]), "exclude_flags" = text2num(query_target.item[4]), "can_edit_flags" = text2num(query_target.item[5]))
	qdel(query_target)
	return stored

/datum/admins/proc/remove_admin(admin_ckey, admin_key, use_db, datum/admins/D)
	if(!can_edit_permissions(use_db))
		return
	if(!D)
		D = GLOB.admin_datums[admin_ckey]
		if(!D)
			D = GLOB.deadmins[admin_ckey]
	var/datum/admin_rank/expected_rank = D?.rank
	if(!can_edit_admin_target(admin_ckey, D, expected_rank, use_db, "remove"))
		return
	var/list/stored
	if(use_db)
		stored = read_admin_db_target(admin_ckey)
		if(!can_edit_admin_target(admin_ckey, D, expected_rank, use_db, "remove") || !admin_can_manage_db_target(rank, stored, D == src))
			return
	if(tgui_alert(usr, "Удалить администратора [admin_ckey]?", "Подтверждение удаления", list("Удалить", "Отмена")) != "Удалить")
		return
	if(!can_edit_permissions(use_db) || !can_edit_admin_target(admin_ckey, D, expected_rank, use_db, "remove"))
		return
	return run_admin_permission_change(admin_ckey, CALLBACK(src, PROC_REF(remove_admin_locked), admin_ckey, admin_key, use_db, D, expected_rank, stored))

/datum/admins/proc/remove_admin_locked(admin_ckey, admin_key, use_db, datum/admins/D, datum/admin_rank/expected_rank, list/stored)
	if(!can_edit_permissions(use_db))
		return
	if(!can_edit_admin_target(admin_ckey, D, expected_rank, use_db, "remove"))
		return
	var/editor_ckey = owner.ckey
	var/editor_address = owner.address
	var/m1 = "[key_name_admin(usr)] removed [admin_key] from the admins list [use_db ? "permanently" : "temporarily"]"
	var/m2 = "[key_name(usr)] removed [admin_key] from the admins list [use_db ? "permanently" : "temporarily"]"
	if(use_db)
		if(!admin_can_manage_db_target(rank, stored, D == src))
			return
		var/datum/db_query/query_remove_admin = SSdbcore.NewQuery({"
			DELETE a FROM [format_table_name("admin")] AS a
			LEFT JOIN [format_table_name("admin_ranks")] AS r ON r.`rank` = a.`rank`
			WHERE a.ckey = :ckey AND a.`rank` = :old_rank
			AND ((:rank_exists = 0 AND r.`rank` IS NULL) OR (:rank_exists = 1
			AND r.flags = :flags AND r.exclude_flags = :exclude_flags AND r.can_edit_flags = :can_edit_flags))
		"}, list("ckey" = admin_ckey, "old_rank" = stored["rank"], "rank_exists" = stored["rank_exists"], "flags" = stored["flags"], "exclude_flags" = stored["exclude_flags"], "can_edit_flags" = stored["can_edit_flags"]))
		if(!query_remove_admin.warn_execute())
			qdel(query_remove_admin)
			return
		var/removed = query_remove_admin.affected == 1
		qdel(query_remove_admin)
		if(!removed)
			to_chat(usr, span_warning("No stored admin was removed. Refresh the permissions panel."), confidential = TRUE)
			return
		// The write succeeded even if the session or live holder changed during SQL.
		log_admin("[editor_ckey] removed [admin_ckey] from the admin database.")
	// Complete the accepted removal even if its editor disconnected; preserve a newer holder.
	if(admin_permission_target_current(admin_ckey, D, expected_rank, check_rank = !use_db))
		GLOB.admin_datums -= admin_ckey
		GLOB.deadmins -= admin_ckey
		if(D)
			D.disassociate()
		message_admins(m1)
		log_admin(m2)
	else if(!use_db)
		return
	if(use_db)
		var/datum/db_query/query_add_rank_log = SSdbcore.NewQuery({"
			INSERT INTO [format_table_name("admin_log")] (datetime, round_id, adminckey, adminip, operation, target, log)
			VALUES (:time, :round_id, :adminckey, INET_ATON(:adminip), 'remove admin', :admin_ckey, CONCAT('Admin removed: ', :admin_ckey))
		"}, list("time" = SQLtime(), "round_id" = "[GLOB.round_id]", "adminckey" = editor_ckey, "adminip" = editor_address, "admin_ckey" = admin_ckey))
		var/logged = query_add_rank_log.warn_execute()
		qdel(query_add_rank_log)
		if(!logged)
			log_admin("[editor_ckey]'s database audit insert for removal of [admin_ckey] failed.")
		// A replacement holder must not have its displayed rank reset by this old removal.
		if(admin_permission_target_current(admin_ckey, null, null))
			sync_lastadminrank(admin_ckey, admin_key)

/datum/admins/proc/force_readmin(admin_key, datum/admins/D)
	if(!D || !D.deadmined)
		return
	if(!can_edit_admin_target(ckey(admin_key), D, D.rank, FALSE, "activate"))
		return
	D.activate()
	message_admins("[key_name_admin(usr)] forcefully readmined [admin_key]")
	log_admin("[key_name(usr)] forcefully readmined [admin_key]")

/datum/admins/proc/force_deadmin(admin_key, datum/admins/D)
	if(!D || D.deadmined)
		return
	if(!can_edit_admin_target(ckey(admin_key), D, D.rank, FALSE, "deactivate"))
		return
	message_admins("[key_name_admin(usr)] forcefully deadmined [admin_key]")
	log_admin("[key_name(usr)] forcefully deadmined [admin_key]")
	D.deactivate() //after logs so the deadmined admin can see the message.

/datum/admins/proc/auto_deadmin()
	to_chat(owner, "<span class='interface'>You are now a normal player.</span>", confidential = TRUE)
	var/old_owner = owner
	deactivate()
	message_admins("[old_owner] deadmined via auto-deadmin config.")
	log_admin("[old_owner] deadmined via auto-deadmin config.")
	return TRUE

/proc/admin_can_assign_rank(datum/admin_rank/editor, datum/admin_rank/candidate)
	if(QDELETED(editor) || QDELETED(candidate))
		return FALSE
	var/granted_rights = candidate.rights | candidate.can_edit_rights
	return (granted_rights & editor.can_edit_rights) == granted_rights

/// Check all local names, including ranks omitted from the editor's selection list.
/proc/admin_rank_name_available(rank_name, list/ranks)
	if(!istext(rank_name) || !length(rank_name) || rank_name != trim(rank_name) || rank_name != strip_control_chars(rank_name) || findtext(rank_name, "\n") || findtext(rank_name, ascii2text(13)) || findtext(rank_name, "\t") || length_char(rank_name) > 32 || rank_name == "*New Rank*")
		return FALSE
	if(isnull(ranks))
		ranks = GLOB.admin_ranks
	for(var/datum/admin_rank/existing in ranks)
		if(lowertext(trim(existing.name)) == lowertext(rank_name))
			return FALSE
	return TRUE

/proc/admin_rank_permissions_current(datum/admin_rank/candidate, flags, exclude_flags, can_edit_flags)
	if(QDELETED(candidate) || !isnum(flags) || !isnum(exclude_flags) || !isnum(can_edit_flags))
		return FALSE
	return candidate.include_rights == flags && candidate.exclude_rights == exclude_flags && candidate.can_edit_rights == can_edit_flags && candidate.rights == (flags & ~exclude_flags)

/// Match the permissions that load_admin_ranks/New will actually load from SQL.
/proc/admin_rank_matches_permissions(datum/admin_rank/candidate, flags, exclude_flags, can_edit_flags)
	if(!isnum(flags))
		return FALSE
	var/loaded_flags = flags ? flags : R_DEFAULT
	return admin_rank_permissions_current(candidate, loaded_flags, exclude_flags, can_edit_flags)

/proc/admin_permission_flags_allowed(datum/admin_rank/editor, datum/admin_rank/target_rank, new_flags, new_exclude_flags, new_can_edit_flags)
	if(QDELETED(editor) || QDELETED(target_rank) || !isnum(new_flags) || !isnum(new_exclude_flags) || !isnum(new_can_edit_flags))
		return FALSE
	var/changed_flags = (target_rank.include_rights ^ new_flags) | (target_rank.exclude_rights ^ new_exclude_flags) | (target_rank.can_edit_rights ^ new_can_edit_flags)
	return !(changed_flags & ~editor.can_edit_rights)

/datum/admins/proc/change_admin_rank(admin_ckey, admin_key, use_db, datum/admins/D, legacy_only)
	if(!can_edit_permissions(use_db))
		return
	if(!D)
		D = GLOB.admin_datums[admin_ckey]
		if(!D)
			D = GLOB.deadmins[admin_ckey]
	var/datum/admin_rank/expected_rank = D?.rank
	if(!can_edit_admin_target(admin_ckey, D, expected_rank, use_db, "rank"))
		return
	var/datum/admin_rank/R
	var/list/rank_names = list()
	var/creating_rank = FALSE
	if(!use_db || (use_db && !legacy_only))
		rank_names += "*New Rank*"
	for(R in GLOB.admin_ranks)
		if(admin_can_assign_rank(rank, R))
			rank_names[R.name] = R
	var/new_rank = tgui_input_list(usr, "Выберите ранг.", "Новый ранг", rank_names)
	if(!can_edit_permissions(use_db))
		return
	if(new_rank == "*New Rank*")
		creating_rank = TRUE
		new_rank = tgui_input_text(usr, "Введите новый ранг.", "Новый собственный ранг", trim_input = FALSE)
	if(!new_rank || !can_edit_permissions(use_db))
		return
	if(!can_edit_admin_target(admin_ckey, D, expected_rank, use_db, "rank"))
		return
	R = rank_names[new_rank]
	if(creating_rank)
		if(!admin_rank_name_available(new_rank))
			to_chat(usr, span_warning("That rank name is already used or is invalid. Select an existing rank from the list."), confidential = TRUE)
			return
		if(D)
			R = new(new_rank, D.rank.include_rights, D.rank.exclude_rights, D.rank.can_edit_rights)
		else
			R = new(new_rank) //blank new admin_rank
	if(!admin_can_assign_rank(rank, R) || (!creating_rank && !(R in GLOB.admin_ranks)))
		if(creating_rank)
			qdel(R)
		return
	var/checked_flags = R.include_rights
	var/checked_exclude_flags = R.exclude_rights
	var/checked_can_edit_flags = R.can_edit_rights
	. = run_admin_permission_change(admin_ckey, CALLBACK(src, PROC_REF(change_admin_rank_locked), admin_ckey, admin_key, use_db, D, expected_rank, R, creating_rank, new_rank, checked_flags, checked_exclude_flags, checked_can_edit_flags), list(expected_rank?.name, new_rank))
	if(creating_rank && !QDELETED(R) && !(R in GLOB.admin_ranks))
		qdel(R)

/datum/admins/proc/change_admin_rank_locked(admin_ckey, admin_key, use_db, datum/admins/D, datum/admin_rank/expected_rank, datum/admin_rank/R, creating_rank, new_rank, checked_flags, checked_exclude_flags, checked_can_edit_flags)
	if(!can_edit_admin_target(admin_ckey, D, expected_rank, use_db, "rank") || !admin_can_assign_rank(rank, R) || !admin_rank_permissions_current(R, checked_flags, checked_exclude_flags, checked_can_edit_flags) || R.name != new_rank)
		return
	var/m1 = "[key_name_admin(usr)] изменил ранг администратора [admin_key] на [html_encode(new_rank)] ([use_db ? "постоянно" : "временно"])"
	var/m2 = "[key_name(usr)] изменил ранг администратора [admin_key] на [new_rank] ([use_db ? "постоянно" : "временно"])"
	if(use_db && !persist_admin_rank(admin_ckey, admin_key, R, creating_rank, new_rank, checked_flags, checked_exclude_flags, checked_can_edit_flags, D, expected_rank))
		if(creating_rank && !(R in GLOB.admin_ranks))
			qdel(R)
		return
	var/rank_unchanged = !QDELETED(R) && R.name == new_rank && admin_rank_permissions_current(R, checked_flags, checked_exclude_flags, checked_can_edit_flags)
	// A committed assignment is no longer conditional on the editor's session.
	if((!use_db && (!can_edit_admin_target(admin_ckey, D, expected_rank, use_db, "rank") || !admin_can_assign_rank(rank, R))) || !admin_permission_target_current(admin_ckey, D, expected_rank) || !rank_unchanged || (creating_rank ? (!(R in GLOB.admin_ranks) && !admin_rank_name_available(new_rank)) : !(R in GLOB.admin_ranks)))
		if(creating_rank && !(R in GLOB.admin_ranks))
			qdel(R)
		return
	if(creating_rank)
		GLOB.admin_ranks |= R
	if(D) //they were previously an admin
		D.disassociate() //existing admin needs to be disassociated
		D.rank = R //set the admin_rank as our rank
		var/client/C = GLOB.directory[admin_ckey]
		D.associate(C)
	else
		D = new(R, admin_ckey, TRUE) //new admin
	message_admins(m1)
	log_admin(m2)

/// Persist only the exact rank permissions checked by the editor, including across SQL waits.
/datum/admins/proc/persist_admin_rank(admin_ckey, admin_key, datum/admin_rank/R, creating_rank, new_rank, checked_flags, checked_exclude_flags, checked_can_edit_flags, datum/admins/D, datum/admin_rank/expected_rank)
	if(!can_edit_admin_target(admin_ckey, D, expected_rank, TRUE, "rank") || !admin_can_assign_rank(rank, R) || !admin_rank_permissions_current(R, checked_flags, checked_exclude_flags, checked_can_edit_flags) || R.name != new_rank)
		return FALSE
	var/editor_ckey = owner.ckey
	var/editor_address = owner.address
	// Read failures must not be confused with a genuinely absent assignment.
	var/list/stored = read_admin_db_target(admin_ckey)
	if(!stored || !can_edit_admin_target(admin_ckey, D, expected_rank, TRUE, "rank"))
		return FALSE
	var/admin_exists = stored["exists"]
	if(admin_exists && !admin_can_manage_db_target(rank, stored, D == src))
		return FALSE
	var/old_rank = stored?["rank"]
	var/datum/db_query/query_rank_in_db = SSdbcore.NewQuery(
		"SELECT `rank`, flags, exclude_flags, can_edit_flags FROM [format_table_name("admin_ranks")] WHERE `rank` = :new_rank",
		list("new_rank" = new_rank)
	)
	if(!query_rank_in_db.warn_execute())
		qdel(query_rank_in_db)
		return FALSE
	var/db_flags = checked_flags
	var/db_exclude_flags = checked_exclude_flags
	var/db_can_edit_flags = checked_can_edit_flags
	if(query_rank_in_db.NextRow())
		db_flags = text2num(query_rank_in_db.item[2])
		db_exclude_flags = text2num(query_rank_in_db.item[3])
		db_can_edit_flags = text2num(query_rank_in_db.item[4])
		var/matches_rank = query_rank_in_db.item[1] == new_rank && admin_rank_matches_permissions(R, db_flags, db_exclude_flags, db_can_edit_flags)
		qdel(query_rank_in_db)
		if(!matches_rank)
			to_chat(usr, span_warning("The database rank differs from the selected rank. Refresh the permissions panel."), confidential = TRUE)
			return FALSE
		if(creating_rank && admin_rank_name_available(new_rank))
			// Resume a prior accepted INSERT only after checking every stored mask.
			GLOB.admin_ranks |= R
	else
		qdel(query_rank_in_db)
		if(!can_edit_admin_target(admin_ckey, D, expected_rank, TRUE, "rank") || !admin_can_assign_rank(rank, R) || !admin_rank_permissions_current(R, checked_flags, checked_exclude_flags, checked_can_edit_flags) || R.name != new_rank || !admin_rank_matches_permissions(R, db_flags, db_exclude_flags, db_can_edit_flags))
			return FALSE
		var/datum/db_query/query_add_rank = SSdbcore.NewQuery({"
			INSERT INTO [format_table_name("admin_ranks")] (`rank`, flags, exclude_flags, can_edit_flags)
			VALUES (:new_rank, :flags, :exclude_flags, :can_edit_flags)
		"}, list("new_rank" = new_rank, "flags" = db_flags, "exclude_flags" = db_exclude_flags, "can_edit_flags" = db_can_edit_flags))
		if(!query_add_rank.warn_execute())
			qdel(query_add_rank)
			return FALSE
		qdel(query_add_rank)
		// An accepted SQL rank remains selectable if assignment or audit later fails.
		if(creating_rank && admin_rank_name_available(new_rank))
			GLOB.admin_ranks |= R
		var/datum/db_query/query_add_rank_log = SSdbcore.NewQuery({"
			INSERT INTO [format_table_name("admin_log")] (datetime, round_id, adminckey, adminip, operation, target, log)
			VALUES (:time, :round_id, :adminckey, INET_ATON(:adminip), 'add rank', :new_rank, CONCAT('New rank added: ', :new_rank))
		"}, list("time" = SQLtime(), "round_id" = "[GLOB.round_id]", "adminckey" = editor_ckey, "adminip" = editor_address, "new_rank" = new_rank))
		if(!query_add_rank_log.warn_execute())
			qdel(query_add_rank_log)
			log_admin("[editor_ckey] added database rank [new_rank], but its database audit insert failed. The rank remains available for retry.")
			return FALSE
		qdel(query_add_rank_log)
	if(!can_edit_admin_target(admin_ckey, D, expected_rank, TRUE, "rank") || !admin_can_assign_rank(rank, R) || !admin_rank_permissions_current(R, checked_flags, checked_exclude_flags, checked_can_edit_flags) || R.name != new_rank || !admin_rank_matches_permissions(R, db_flags, db_exclude_flags, db_can_edit_flags))
		return FALSE
	if(!can_edit_admin_target(admin_ckey, D, expected_rank, TRUE, "rank") || !admin_can_assign_rank(rank, R) || !admin_rank_permissions_current(R, checked_flags, checked_exclude_flags, checked_can_edit_flags) || R.name != new_rank)
		return FALSE
	if(admin_exists && !admin_can_manage_db_target(rank, stored, D == src))
		return FALSE
	// A repeated assignment is a checked read; UPDATE's affected count can be zero for a no-op.
	var/unchanged = admin_exists && old_rank == new_rank
	var/assignment_sql
	if(!admin_exists)
		assignment_sql = {"
			INSERT INTO [format_table_name("admin")] (ckey, `rank`)
			SELECT :admin_ckey, r.`rank` FROM [format_table_name("admin_ranks")] AS r
			WHERE r.`rank` = :new_rank
			AND r.flags = :flags AND r.exclude_flags = :exclude_flags AND r.can_edit_flags = :can_edit_flags
			AND NOT EXISTS (SELECT 1 FROM [format_table_name("admin")] AS a WHERE a.ckey = :admin_ckey)
		"}
	else if(unchanged)
		assignment_sql = {"
			SELECT 1 FROM [format_table_name("admin")] AS a
			INNER JOIN [format_table_name("admin_ranks")] AS r ON r.`rank` = :new_rank
			LEFT JOIN [format_table_name("admin_ranks")] AS old_r ON old_r.`rank` = a.`rank`
			WHERE a.ckey = :admin_ckey AND a.`rank` = :old_rank
			AND r.flags = :flags AND r.exclude_flags = :exclude_flags AND r.can_edit_flags = :can_edit_flags
			AND ((:old_rank_exists = 0 AND old_r.`rank` IS NULL) OR (:old_rank_exists = 1
			AND old_r.flags = :old_flags AND old_r.exclude_flags = :old_exclude_flags AND old_r.can_edit_flags = :old_can_edit_flags))
		"}
	else
		assignment_sql = {"
			UPDATE [format_table_name("admin")] AS a
			INNER JOIN [format_table_name("admin_ranks")] AS r ON r.`rank` = :new_rank
			LEFT JOIN [format_table_name("admin_ranks")] AS old_r ON old_r.`rank` = a.`rank`
			SET a.`rank` = r.`rank`
			WHERE a.ckey = :admin_ckey AND a.`rank` = :old_rank
			AND r.flags = :flags AND r.exclude_flags = :exclude_flags AND r.can_edit_flags = :can_edit_flags
			AND ((:old_rank_exists = 0 AND old_r.`rank` IS NULL) OR (:old_rank_exists = 1
			AND old_r.flags = :old_flags AND old_r.exclude_flags = :old_exclude_flags AND old_r.can_edit_flags = :old_can_edit_flags))
		"}
	var/list/assignment_args = list("new_rank" = new_rank, "admin_ckey" = admin_ckey, "flags" = db_flags, "exclude_flags" = db_exclude_flags, "can_edit_flags" = db_can_edit_flags)
	if(admin_exists)
		assignment_args += list("old_rank" = old_rank, "old_rank_exists" = stored["rank_exists"], "old_flags" = stored["flags"], "old_exclude_flags" = stored["exclude_flags"], "old_can_edit_flags" = stored["can_edit_flags"])
	var/datum/db_query/query_change_rank = SSdbcore.NewQuery(assignment_sql, assignment_args)
	if(!query_change_rank.warn_execute())
		qdel(query_change_rank)
		return FALSE
	var/changed = unchanged ? query_change_rank.NextRow() : query_change_rank.affected == 1
	qdel(query_change_rank)
	if(!changed)
		to_chat(usr, span_warning("No database rank was changed. Refresh the permissions panel."), confidential = TRUE)
		return FALSE
	var/log_operation = admin_exists ? "change admin rank" : "add admin"
	var/log_message = admin_exists ? "Rank of [admin_ckey] changed from [old_rank] to [new_rank]" : "New admin added: [admin_ckey] with rank [new_rank]"
	var/datum/db_query/query_change_rank_log = SSdbcore.NewQuery({"
		INSERT INTO [format_table_name("admin_log")] (datetime, round_id, adminckey, adminip, operation, target, log)
		VALUES (:time, :round_id, :adminckey, INET_ATON(:adminip), :operation, :target, :log)
	"}, list("time" = SQLtime(), "round_id" = "[GLOB.round_id]", "adminckey" = editor_ckey, "adminip" = editor_address, "target" = admin_ckey, "operation" = log_operation, "log" = log_message))
	var/logged = query_change_rank_log.warn_execute()
	qdel(query_change_rank_log)
	// SQL has already accepted the change even if its separate audit insert fails.
	log_admin("[editor_ckey]: [log_message][logged ? "" : " (database audit insert failed)"].")
	return TRUE

/// Complete an accepted SQL update without its editor; do not overwrite a newer local change.
/proc/apply_committed_admin_flags(list/affected_ranks, rank_name, expected_flags, expected_exclude_flags, expected_can_edit_flags, new_flags, new_exclude_flags, new_can_edit_flags)
	. = list()
	if(IsAdminAdvancedProcCall())
		return
	for(var/datum/admin_rank/R in affected_ranks)
		if(QDELETED(R) || R.name != rank_name || !admin_rank_permissions_current(R, expected_flags, expected_exclude_flags, expected_can_edit_flags))
			continue
		R.rights = new_flags & ~new_exclude_flags
		R.exclude_rights = new_exclude_flags
		R.include_rights = new_flags
		R.can_edit_rights = new_can_edit_flags
		. += R

/datum/admins/proc/change_admin_flags(admin_ckey, admin_key, use_db, datum/admins/D, legacy_only)
	if(!can_edit_permissions(use_db))
		return
	var/datum/admin_rank/expected_rank = D?.rank
	if(!D || !can_edit_admin_target(admin_ckey, D, expected_rank, use_db, "permissions"))
		return
	var/expected_flags = expected_rank.include_rights
	var/expected_exclude_flags = expected_rank.exclude_rights
	var/expected_can_edit_flags = expected_rank.can_edit_rights
	var/new_flags = input_bitfield(usr, "Включаемые права", "admin_flags", D.rank.include_rights, 350, 590, allowed_edit_list = usr.client.holder.rank.can_edit_rights, message = "[use_db ? "Изменение затронет ВСЕХ администраторов с этим рангом." : "Изменение затронет только администратора [html_encode(admin_key)]."]")
	if(isnull(new_flags) || !can_edit_permissions(use_db))
		return
	if(!can_edit_admin_target(admin_ckey, D, expected_rank, use_db, "permissions") || !admin_rank_permissions_current(expected_rank, expected_flags, expected_exclude_flags, expected_can_edit_flags))
		return
	var/new_exclude_flags = input_bitfield(usr, "Исключаемые права", "admin_flags", D.rank.exclude_rights, 350, 670, "red", usr.client.holder.rank.can_edit_rights, "Включённые здесь права будут исключены из ранга. Исключённые права имеют приоритет над включёнными.<br>[use_db ? "Изменение затронет ВСЕХ администраторов с этим рангом." : "Изменение затронет только администратора [html_encode(admin_key)]."]")
	if(isnull(new_exclude_flags) || !can_edit_permissions(use_db))
		return
	if(!can_edit_admin_target(admin_ckey, D, expected_rank, use_db, "permissions") || !admin_rank_permissions_current(expected_rank, expected_flags, expected_exclude_flags, expected_can_edit_flags))
		return
	var/new_can_edit_flags = input_bitfield(usr, "Редактируемые права", "admin_flags", D.rank.can_edit_rights, 350, 710, allowed_edit_list = usr.client.holder.rank.can_edit_rights, message = "Это права, которые администратор с этим рангом сможет изменять в панели управления правами. Нельзя назначить ранг с правами, отсутствующими в этом списке.<br>[use_db ? "Изменение затронет ВСЕХ администраторов с этим рангом." : "Изменение затронет только администратора [html_encode(admin_key)]."]")
	if(isnull(new_can_edit_flags) || !can_edit_permissions(use_db))
		return
	if(!can_edit_admin_target(admin_ckey, D, expected_rank, use_db, "permissions") || !admin_rank_permissions_current(expected_rank, expected_flags, expected_exclude_flags, expected_can_edit_flags) || !admin_permission_flags_allowed(rank, expected_rank, new_flags, new_exclude_flags, new_can_edit_flags))
		return
	if(new_flags == expected_flags && new_exclude_flags == expected_exclude_flags && new_can_edit_flags == expected_can_edit_flags)
		return
	return run_admin_permission_change(admin_ckey, CALLBACK(src, PROC_REF(change_admin_flags_locked), admin_ckey, admin_key, use_db, D, legacy_only, expected_rank, expected_flags, expected_exclude_flags, expected_can_edit_flags, new_flags, new_exclude_flags, new_can_edit_flags), list(expected_rank.name))

/datum/admins/proc/change_admin_flags_locked(admin_ckey, admin_key, use_db, datum/admins/D, legacy_only, datum/admin_rank/expected_rank, expected_flags, expected_exclude_flags, expected_can_edit_flags, new_flags, new_exclude_flags, new_can_edit_flags)
	if(!can_edit_admin_target(admin_ckey, D, expected_rank, use_db, "permissions") || !admin_rank_permissions_current(expected_rank, expected_flags, expected_exclude_flags, expected_can_edit_flags) || !admin_permission_flags_allowed(rank, expected_rank, new_flags, new_exclude_flags, new_can_edit_flags))
		return
	var/persistent = use_db && !legacy_only
	var/m1 = "[key_name_admin(usr)] изменил права [persistent ? "ранга [html_encode(D.rank.name)] постоянно" : "администратора [admin_key] временно"]"
	var/m2 = "[key_name(usr)] изменил права [persistent ? "ранга [D.rank.name] постоянно" : "администратора [admin_key] временно"]"
	if(persistent)
		if(!new_flags)
			to_chat(usr, span_warning("These flags would reload with different permissions. Use a temporary change."), confidential = TRUE)
			return
		var/editor_ckey = owner.ckey
		var/editor_address = owner.address
		var/rank_name = D.rank.name
		var/list/affected_ranks = list(expected_rank)
		for(var/datum/admin_rank/R in GLOB.admin_ranks)
			if(R.name == rank_name)
				affected_ranks |= R
		for(var/datum/admin_rank/R in affected_ranks)
			if(!admin_rank_permissions_current(R, expected_flags, expected_exclude_flags, expected_can_edit_flags))
				return
			if(!CONFIG_GET(flag/admin_legacy_system) && CONFIG_GET(flag/protect_legacy_ranks) && (R in GLOB.protected_ranks))
				return
		var/old_flags
		var/old_exclude_flags
		var/old_can_edit_flags
		var/datum/db_query/query_get_rank_flags = SSdbcore.NewQuery(
			"SELECT `rank`, flags, exclude_flags, can_edit_flags FROM [format_table_name("admin_ranks")] WHERE `rank` = :rank_name",
			list("rank_name" = rank_name)
		)
		if(!query_get_rank_flags.warn_execute())
			qdel(query_get_rank_flags)
			return
		if(!query_get_rank_flags.NextRow())
			qdel(query_get_rank_flags)
			return
		var/stored_name = query_get_rank_flags.item[1]
		old_flags = text2num(query_get_rank_flags.item[2])
		old_exclude_flags = text2num(query_get_rank_flags.item[3])
		old_can_edit_flags = text2num(query_get_rank_flags.item[4])
		qdel(query_get_rank_flags)
		if(stored_name != rank_name || !admin_rank_matches_permissions(expected_rank, old_flags, old_exclude_flags, old_can_edit_flags))
			return
		if(!can_edit_admin_target(admin_ckey, D, expected_rank, use_db, "permissions") || !admin_rank_permissions_current(expected_rank, expected_flags, expected_exclude_flags, expected_can_edit_flags) || !admin_permission_flags_allowed(rank, expected_rank, new_flags, new_exclude_flags, new_can_edit_flags))
			return
		for(var/datum/admin_rank/R in affected_ranks)
			if(!admin_rank_permissions_current(R, expected_flags, expected_exclude_flags, expected_can_edit_flags))
				return
		var/datum/db_query/query_change_rank_flags = SSdbcore.NewQuery(
			"UPDATE [format_table_name("admin_ranks")] SET flags = :new_flags, exclude_flags = :new_exclude_flags, can_edit_flags = :new_can_edit_flags WHERE `rank` = :rank_name AND flags = :old_flags AND exclude_flags = :old_exclude_flags AND can_edit_flags = :old_can_edit_flags",
			list("new_flags" = new_flags, "new_exclude_flags" = new_exclude_flags, "new_can_edit_flags" = new_can_edit_flags, "rank_name" = rank_name, "old_flags" = old_flags, "old_exclude_flags" = old_exclude_flags, "old_can_edit_flags" = old_can_edit_flags)
		)
		if(!query_change_rank_flags.warn_execute())
			qdel(query_change_rank_flags)
			return
		var/changed = query_change_rank_flags.affected == 1
		qdel(query_change_rank_flags)
		if(!changed)
			return
		// Reconcile live permissions before the separate audit query can suspend again.
		var/list/applied_ranks = apply_committed_admin_flags(affected_ranks, rank_name, expected_flags, expected_exclude_flags, expected_can_edit_flags, new_flags, new_exclude_flags, new_can_edit_flags)
		for(var/i in GLOB.admin_datums+GLOB.deadmins)
			var/datum/admins/A = GLOB.admin_datums[i]
			if(!A)
				A = GLOB.deadmins[i]
			if(QDELETED(A) || !(A.rank in applied_ranks))
				continue
			// Updating a deadmined rank must not reactivate its holder.
			var/client/C = A.owner
			if(C)
				A.disassociate()
				A.associate(C)
		var/log_message = "Permissions of [rank_name] changed from[rights2text(old_flags," ")][rights2text(old_exclude_flags," ", "-")][rights2text(old_can_edit_flags," ", "*")] to[rights2text(new_flags," ")][rights2text(new_exclude_flags," ", "-")][rights2text(new_can_edit_flags," ", "*")]"
		var/datum/db_query/query_change_rank_flags_log = SSdbcore.NewQuery({"
			INSERT INTO [format_table_name("admin_log")] (datetime, round_id, adminckey, adminip, operation, target, log)
			VALUES (:time, :round_id, :adminckey, INET_ATON(:adminip), 'change rank flags', :rank_name, :log)
		"}, list("time" = SQLtime(), "round_id" = "[GLOB.round_id]", "adminckey" = editor_ckey, "adminip" = editor_address, "rank_name" = rank_name, "log" = log_message))
		var/logged = query_change_rank_flags_log.warn_execute()
		qdel(query_change_rank_flags_log)
		log_admin("[editor_ckey] changed database flags for [rank_name][logged ? "" : " (database audit insert failed)"].")
	else
		var/datum/admin_rank/new_rank = D.rank
		if(!findtext(D.rank.name, "([admin_ckey])"))
			new_rank = new("[D.rank.name]([admin_ckey])")
			// This clone belongs to one ckey and is not added to GLOB.admin_ranks.
		D.disassociate()
		new_rank.rights = new_flags & ~new_exclude_flags
		new_rank.include_rights = new_flags
		new_rank.exclude_rights = new_exclude_flags
		new_rank.can_edit_rights = new_can_edit_flags
		D.rank = new_rank
		var/client/C = GLOB.directory[admin_ckey] //find the client with the specified ckey (if they are logged in)
		D.associate(C) //link up with the client and add verbs
	message_admins(m1)
	log_admin(m2)

/// The management list omits temporary holders; deletion must still respect them.
/proc/admin_rank_unused_locally(rank_name, list/holders, list/protected_ranks)
	if(!istext(rank_name) || !length(rank_name))
		return FALSE
	var/normalized_name = lowertext(trim(rank_name))
	for(var/datum/admin_rank/R in protected_ranks)
		if(lowertext(trim(R.name)) == normalized_name)
			return FALSE
	for(var/admin_ckey in holders)
		var/datum/admins/D = holders[admin_ckey]
		if(!QDELETED(D) && !QDELETED(D.rank) && lowertext(trim(D.rank.name)) == normalized_name)
			return FALSE
	return TRUE

/proc/admin_can_delete_rank(datum/admin_rank/editor, flags, exclude_flags, can_edit_flags)
	if(QDELETED(editor) || !isnum(flags) || !isnum(exclude_flags) || !isnum(can_edit_flags))
		return FALSE
	var/loaded_flags = flags ? flags : R_DEFAULT
	var/controlled_rights = (loaded_flags & ~exclude_flags) | can_edit_flags
	return (controlled_rights & editor.can_edit_rights) == controlled_rights

/datum/admins/proc/can_remove_rank(rank_name, flags, exclude_flags, can_edit_flags)
	if(!can_edit_permissions(TRUE) || CONFIG_GET(flag/load_legacy_ranks_only) || !admin_can_delete_rank(rank, flags, exclude_flags, can_edit_flags))
		return FALSE
	return admin_rank_deletion_current(rank_name, flags, exclude_flags, can_edit_flags)

/// Local cache cleanup after an accepted deletion depends on current holders, not its editor.
/proc/admin_rank_deletion_current(rank_name, flags, exclude_flags, can_edit_flags)
	var/list/protected = list()
	if(!CONFIG_GET(flag/admin_legacy_system) && CONFIG_GET(flag/protect_legacy_ranks))
		protected = GLOB.protected_ranks
	if(!admin_rank_unused_locally(rank_name, GLOB.admin_datums + GLOB.deadmins, protected))
		return FALSE
	for(var/datum/admin_rank/R in GLOB.admin_ranks)
		if(lowertext(trim(R.name)) != lowertext(trim(rank_name)))
			continue
		if(R.name != rank_name || !admin_rank_matches_permissions(R, flags, exclude_flags, can_edit_flags))
			return FALSE
	return TRUE

/datum/admins/proc/remove_rank(admin_rank)
	if(!istext(admin_rank) || !length(admin_rank) || !can_edit_permissions(TRUE) || CONFIG_GET(flag/load_legacy_ranks_only))
		return
	var/datum/db_query/query_rank = SSdbcore.NewQuery(
		"SELECT `rank`, flags, exclude_flags, can_edit_flags FROM [format_table_name("admin_ranks")] WHERE `rank` = :admin_rank",
		list("admin_rank" = admin_rank)
	)
	if(!query_rank.warn_execute())
		qdel(query_rank)
		return
	if(!query_rank.NextRow())
		qdel(query_rank)
		return
	var/stored_name = query_rank.item[1]
	var/flags = text2num(query_rank.item[2])
	var/exclude_flags = text2num(query_rank.item[3])
	var/can_edit_flags = text2num(query_rank.item[4])
	qdel(query_rank)
	if(stored_name != admin_rank || !can_remove_rank(admin_rank, flags, exclude_flags, can_edit_flags))
		to_chat(usr, span_warning("This rank is protected, in use, or outside your current edit permissions."), confidential = TRUE)
		return
	if(tgui_alert(usr, "Удалить ранг [admin_rank]?", "Подтверждение удаления", list("Удалить", "Отмена")) != "Удалить")
		return
	if(!can_edit_permissions(TRUE))
		return
	return run_admin_permission_change(null, CALLBACK(src, PROC_REF(remove_rank_locked), admin_rank, flags, exclude_flags, can_edit_flags), list(admin_rank))

/datum/admins/proc/remove_rank_locked(admin_rank, flags, exclude_flags, can_edit_flags)
	if(!can_remove_rank(admin_rank, flags, exclude_flags, can_edit_flags))
		return
	var/editor_ckey = owner.ckey
	var/editor_address = owner.address
	var/m1 = "[key_name_admin(usr)] удалил ранг [html_encode(admin_rank)] навсегда"
	var/m2 = "[key_name(usr)] удалил ранг [admin_rank] навсегда"
	var/datum/db_query/query_remove_rank = SSdbcore.NewQuery({"
		DELETE r FROM [format_table_name("admin_ranks")] AS r
		LEFT JOIN [format_table_name("admin")] AS a ON a.`rank` = r.`rank`
		WHERE r.`rank` = :admin_rank AND a.ckey IS NULL
		AND r.flags = :flags AND r.exclude_flags = :exclude_flags AND r.can_edit_flags = :can_edit_flags
	"}, list("admin_rank" = admin_rank, "flags" = flags, "exclude_flags" = exclude_flags, "can_edit_flags" = can_edit_flags))
	if(!query_remove_rank.warn_execute())
		qdel(query_remove_rank)
		return
	var/removed = query_remove_rank.affected == 1
	qdel(query_remove_rank)
	if(!removed)
		to_chat(usr, span_warning("No rank was removed. It may have changed or become assigned; refresh the permissions panel."), confidential = TRUE)
		return
	// Remove the unused local cache entry so a later assignment cannot recreate it.
	if(admin_rank_deletion_current(admin_rank, flags, exclude_flags, can_edit_flags))
		for(var/datum/admin_rank/R in GLOB.admin_ranks.Copy())
			if(R.name == admin_rank)
				GLOB.admin_ranks -= R
				GLOB.protected_ranks -= R
				qdel(R)
	var/datum/db_query/query_remove_rank_log = SSdbcore.NewQuery({"
		INSERT INTO [format_table_name("admin_log")] (datetime, round_id, adminckey, adminip, operation, target, log)
		VALUES (:time, :round_id, :adminckey, INET_ATON(:adminip), 'remove rank', :admin_rank, CONCAT('Rank removed: ', :admin_rank))
	"}, list("time" = SQLtime(), "round_id" = "[GLOB.round_id]", "adminckey" = editor_ckey, "adminip" = editor_address, "admin_rank" = admin_rank))
	var/logged = query_remove_rank_log.warn_execute()
	qdel(query_remove_rank_log)
	message_admins(m1)
	log_admin("[m2][logged ? "" : " (database audit insert failed)"].")

/datum/admins/proc/sync_lastadminrank(admin_ckey, admin_key, datum/admins/D)
	var/sqlrank = "Player"
	if (D)
		sqlrank = D.rank.name
	var/datum/db_query/query_sync_lastadminrank = SSdbcore.NewQuery(
		"UPDATE [format_table_name("player")] SET lastadminrank = :rank WHERE ckey = :ckey",
		list("rank" = sqlrank, "ckey" = admin_ckey)
	)
	if(!query_sync_lastadminrank.warn_execute())
		qdel(query_sync_lastadminrank)
		return
	qdel(query_sync_lastadminrank)
	to_chat(usr, "<span class='admin'>Sync of [admin_key] successful.</span>", confidential = TRUE)
