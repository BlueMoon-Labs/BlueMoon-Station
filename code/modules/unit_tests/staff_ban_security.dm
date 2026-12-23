/datum/unit_test/database_ban_writes_recheck_session/Run()
	var/source = read_source_file("code/modules/admin/DB_ban/functions.dm")
	for(var/proc_name in list("DB_ban_record", "DB_ban_unban", "DB_ban_edit", "DB_ban_unban_by_id"))
		var/body = _extract_proc_body(source, "/datum/admins/proc/[proc_name](", "\n/datum/")
		var/snapshot = findtext(body, "var/client/action_client = owner")
		var/guard = findtext(body, "!can_continue_admin_action(action_client, R_BAN)", snapshot)
		var/query = findtext(body, "SSdbcore.NewQuery(")
		TEST_ASSERT(snapshot && guard > snapshot && query > guard, "[proc_name] must bind its initiating client and current holder before querying")
	var/list/cases = list(
		list("confirm_ban_ckey", "query_add_ban_get_ckey.NextRow()", "return TRUE"),
		list("confirm_ban_ckey", "tgui_alert(usr,", "return TRUE"),
		list("DB_ban_record", "query_check_adminban_amt.warn_execute()", "var/datum/db_query/query_add_ban ="),
		list("DB_ban_unban", "qdel(query_unban_get_id)", "return DB_ban_unban_by_id("),
		list("DB_ban_edit", "query_edit_ban_get_details.warn_execute()", "var/e_key ="),
		list("DB_ban_edit", "value = tgui_input_text(", "var/datum/db_query/query_edit_ban_reason ="),
		list("DB_ban_edit", "value = tgui_input_number(", "var/datum/db_query/query_edit_ban_duration ="),
		list("DB_ban_edit", "if(tgui_alert(", "DB_ban_unban_by_id("),
		list("DB_ban_unban_by_id", "qdel(query_unban_get_ckey)", "var/sql_update ="),
	)
	for(var/list/test_case in cases)
		var/body = _extract_proc_body(source, "/datum/admins/proc/[test_case[1]](", "\n/datum/")
		var/wait = findtext(body, test_case[2])
		var/guard = findtext(body, "!can_continue_admin_action(action_client, R_BAN)", wait)
		var/refusal = findtext(body, "return", guard)
		var/effect = findtext(body, test_case[3], wait)
		TEST_ASSERT(wait && guard > wait && refusal > guard && effect > refusal, "[test_case[1]] must stop before its next write or dispatch when the original session loses ban rights")
	var/record = _extract_proc_body(source, "/datum/admins/proc/DB_ban_record(", "\n/datum/")
	TEST_ASSERT(findtext(record, "if(!forced_holder && !can_continue_admin_action(action_client, R_BAN))"), "The existing external forced-holder route keeps its separate caller authorization")
	var/unban = _extract_proc_body(source, "/datum/admins/proc/DB_ban_unban_by_id(", "\n/datum/")
	TEST_ASSERT(findtext(unban, "var/actor_key = action_client.key") && findtext(unban, "\"admin\" = actor_key") && !findtext(unban, "usr.key"), "An unban audit event must retain its original actor across SQL and cache waits")

/datum/unit_test/appearance_ban_keeps_account_after_waits/Run()
	var/source = read_source_file("code/modules/admin/topic.dm")
	var/body = _extract_proc_body(source, "\n\telse if(href_list\[\"appearanceban\"\])", "\n\telse if(")
	var/snapshot = findtext(body, "var/target_ckey = M.ckey")
	var/lookup = findtext(body, "jobban_isbanned(M, \"appearance\")")
	TEST_ASSERT(snapshot && lookup > snapshot, "The target account must be captured before a ban lookup can wait")
	var/list/cases = list(
		list("jobban_isbanned(", "if(appearance_banned)"),
		list("if(tgui_alert(usr, \"Снять запрет на изменение внешности?", "if(DB_ban_unban("),
		list("if(tgui_alert(usr, \"Запретить ", "var/reason = tgui_input_text("),
		list("var/reason = tgui_input_text(", "var/severity = tgui_input_list("),
		list("var/severity = tgui_input_list(", "if(DB_ban_record("),
	)
	for(var/list/test_case in cases)
		var/wait = findtext(body, test_case[1])
		var/guard = findtext(body, "!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || M.ckey != target_ckey", wait)
		var/refusal = findtext(body, "return", guard)
		var/effect = findtext(body, test_case[2], wait)
		TEST_ASSERT(wait && guard > wait && refusal > guard && effect > refusal, "Every appearance-ban lookup or dialog must recheck the actor and original target account")
	var/addition = findtext(body, "if(DB_ban_record(")
	var/cache_refresh = findtext(body, "jobban_buildcache_for_ckey(target_ckey)", addition)
	var/guard = findtext(body, "!can_continue_admin_action(action_client, R_BAN)", cache_refresh)
	var/note = findtext(body, "create_message(\"note\", target_key, action_client.ckey,", guard)
	TEST_ASSERT(addition && cache_refresh > addition && guard > cache_refresh && note > guard, "The follow-up note needs current ban permission after the committed ban and cache refresh")
	TEST_ASSERT(!findtext(body, "usr.client.key") && !findtext(body, "create_message(\"note\", M.key"), "Delayed feedback and notes cannot use a replaced actor or body occupant")
	TEST_ASSERT(findtext(body, "DB_ban_unban(target_ckey, BANTYPE_ANY_JOB, \"appearance\") != TRUE"), "A failed SQL unban must not be reported as a successful appearance unban")
	TEST_ASSERT(findtext(body, "var/client/target_client = GLOB.directory\[target_ckey\]"), "Committed-ban feedback must address the selected account's current connection")
	for(var/write in list("if(DB_ban_record(", "if(DB_ban_unban("))
		var/write_start = findtext(body, write)
		var/audit = findtext(body, "ban_unban_log_save(", write_start)
		var/private_log = findtext(body, "log_admin_private(", audit)
		var/completion = copytext(body, write_start, private_log)
		TEST_ASSERT(write_start && audit > write_start && private_log > audit && !findtext(completion, "!can_continue_admin_action("), "A successful appearance ban or unban must retain both audit logs after its actor loses permission")

/datum/unit_test/jobban_panel_rechecks_session/Run()
	var/source = read_source_file("code/modules/admin/topic.dm")
	var/panel = _extract_proc_body(source, "\n\telse if(href_list\[\"jobban2\"\])", "\n\telse if(")
	var/snapshot = findtext(panel, "var/target_ckey = M.ckey")
	var/last_lookup = findtext(panel, "jobban_isbanned(M, ROLE_RESPAWN)")
	var/guard = findtext(panel, "!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || M.ckey != target_ckey", snapshot)
	var/browse = findtext(panel, "popup.open(FALSE)")
	TEST_ASSERT(snapshot && last_lookup > snapshot && guard > last_lookup && browse > guard, "The job-ban panel must not be issued after its SQL-backed lookups if the actor or selected account changed")

/datum/unit_test/jobban_changes_recheck_actor_and_target/Run()
	var/source = read_source_file("code/modules/admin/topic.dm")
	var/body = _extract_proc_body(source, "\n\telse if(href_list\[\"jobban3\"\])", "\n\telse if(")
	var/guard_text = "!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || resolve_mob_ban_ckey(M) != target_ckey"
	var/snapshot = findtext(body, "var/target_ckey = resolve_mob_ban_ckey(M)")
	var/key_snapshot = findtext(body, "var/target_key = M.key")
	var/role_lists = findtext(body, "switch(href_list")
	TEST_ASSERT(snapshot && key_snapshot && role_lists > key_snapshot, "Job-ban changes must capture the selected account before building role lists")
	var/list/cases = list(
		list("var/temp_ban = tgui_alert(", "switch(temp_ban)"),
		list("var/mins = tgui_input_number(", "if(mins <= 0)"),
		list("DB_ban_record(BANTYPE_JOB_TEMP", "ban_unban_log_save("),
		list("DB_ban_record(BANTYPE_JOB_PERMA", "ban_unban_log_save("),
		list("switch(tgui_alert(", "if(DB_ban_unban("),
	)
	for(var/list/test_case in cases)
		var/wait = findtext(body, test_case[1])
		var/guard = findtext(body, guard_text, wait)
		var/refusal = findtext(body, "return", guard)
		var/effect = findtext(body, test_case[2], wait)
		TEST_ASSERT(wait && guard > wait && refusal > guard && effect > refusal, "[test_case[1]] must stop before its next effect when the actor or selected account changed")
	// Проверяем обе ветки отдельно: проверка постоянного бана не должна находиться в следующей операции.
	for(var/branch_header in list("\n\t\t\t\tif(\"Да\")", "\n\t\t\t\tif(\"Нет\")"))
		var/branch = _extract_proc_body(body, branch_header, "\n\t\t\t\tif(")
		for(var/list/test_case in list(list("var/reason = tgui_input_text(", "severity = tgui_input_list("), list("severity = tgui_input_list(", "var/msg")))
			var/wait = findtext(branch, test_case[1])
			var/guard = findtext(branch, guard_text, wait)
			var/refusal = findtext(branch, "return", guard)
			var/effect = findtext(branch, test_case[2], wait)
			TEST_ASSERT(wait && guard > wait && refusal > guard && effect > refusal, "Причина и серьёзность каждого типа должностного бана должны повторно проверять исходного администратора и выбранный аккаунт до следующего диалога или действия")
	var/unban_call = findtext(body, "if(DB_ban_unban(target_ckey, BANTYPE_ANY_JOB, job) != TRUE)")
	var/unban_log = findtext(body, "ban_unban_log_save(", unban_call)
	TEST_ASSERT(unban_call && unban_log > unban_call, "A job unban must be logged only after the SQL operation reports success")
	TEST_ASSERT(findtext(body, "create_message(\"note\", target_key, action_client.ckey,") && !findtext(body, "create_message(\"note\", M.key") && !findtext(body, "DB_ban_unban(M.ckey"), "Delayed notes and unbans cannot use the body occupant captured at the start")

/datum/unit_test/admin_message_writes_recheck_session/Run()
	var/source = read_source_file("code/modules/admin/sql_message_system.dm")
	for(var/proc_name in list("delete_message", "edit_message", "edit_message_expiry", "edit_message_severity", "toggle_message_secrecy"))
		var/body = _extract_proc_body(source, "/proc/[proc_name](", "\n/proc/")
		var/snapshot = findtext(body, "var/datum/admins/action_holder = action_client?.holder")
		var/guard = findtext(body, "!action_holder?.can_continue_admin_action(action_client, R_ADMIN)", snapshot)
		var/query = findtext(body, "SSdbcore.NewQuery(")
		TEST_ASSERT(snapshot && guard > snapshot && query > guard, "[proc_name] must bind its original holder and client before querying")
	var/list/cases = list(
		list("delete_message", "qdel(query_find_del_message)", "var/datum/db_query/query_del_message ="),
		list("edit_message", "query_find_edit_message.warn_execute()", "var/type ="),
		list("edit_message", "var/new_text = tgui_input_text(", "var/datum/db_query/query_edit_message ="),
		list("edit_message_expiry", "query_find_edit_expiry_message.warn_execute()", "var/type ="),
		list("edit_message_expiry", "var/expire_time = tgui_input_text(", "if(expire_time =="),
		list("edit_message_expiry", "qdel(query_validate_expire_time_edit)\n\t\tif(", "var/datum/db_query/query_edit_message_expiry ="),
		list("edit_message_severity", "query_find_edit_note_severity.warn_execute()", "var/type ="),
		list("edit_message_severity", "var/new_severity = tgui_input_list(", "var/datum/db_query/query_edit_note_severity ="),
		list("toggle_message_secrecy", "query_find_message_secret.warn_execute()", "var/type ="),
	)
	for(var/list/test_case in cases)
		var/body = _extract_proc_body(source, "/proc/[test_case[1]](", "\n/proc/")
		var/wait = findtext(body, test_case[2])
		var/guard = findtext(body, "!action_holder?.can_continue_admin_action(action_client, R_ADMIN)", wait)
		var/refusal = findtext(body, "return", guard)
		var/effect = findtext(body, test_case[3], wait)
		TEST_ASSERT(wait && guard > wait && refusal > guard && effect > refusal, "[test_case[1]] must recheck its original staff session after each read or dialog before continuing")
	var/topic_source = read_source_file("code/modules/admin/topic.dm")
	for(var/action in list("deletemessage", "deletemessageempty"))
		var/body = _extract_proc_body(topic_source, "\n\telse if(href_list\[\"[action]\"\])", "\n\telse if(")
		var/prompt = findtext(body, "var/safety = tgui_alert(")
		var/guard = findtext(body, "!can_continue_admin_action(action_client, R_ADMIN)", prompt)
		var/refusal = findtext(body, "return", guard)
		var/dispatch = findtext(body, "delete_message(", prompt)
		TEST_ASSERT(prompt && guard > prompt && refusal > guard && dispatch > refusal, "The delete confirmation must keep its initiating staff session before dispatch")

/datum/unit_test/admin_message_creation_keeps_staff_session/Run()
	var/topic_source = read_source_file("code/modules/admin/topic.dm")
	for(var/action in list("addmessage", "addnote", "addwatch", "addmemo", "addmessageempty", "addnoteempty", "addwatchempty"))
		var/body = _extract_proc_body(topic_source, "\n\telse if(href_list\[\"[action]\"\])", "\n\telse if(")
		TEST_ASSERT(findtext(body, "required_rights = R_ADMIN"), "Every interactive staff message creator must request current admin authorization")
	var/source = read_source_file("code/modules/admin/sql_message_system.dm")
	var/body = _extract_proc_body(source, "/proc/create_message(", "\n/proc/")
	TEST_ASSERT(findtext(body, "required_rights = 0)"), "Fully supplied system notes must preserve their caller authorization")
	var/list/cases = list(
		list("var/new_key = tgui_input_text(", "var/new_ckey ="),
		list("query_find_ckey.warn_execute()", "if(!query_find_ckey.NextRow())"),
		list("if(tgui_alert(", "target_ckey = new_ckey"),
		list("qdel(query_find_ckey)\n\t\tif(", "target_ckey = new_ckey"),
		list("text = tgui_input_text(", "if(isnull(secret))"),
		list("switch(tgui_alert(", "if(isnull(expiry))"),
		list("var/set_expiry = tgui_alert(", "if(set_expiry =="),
		list("var/expire_time = tgui_input_text(", "var/datum/db_query/query_validate_expire_time ="),
		list("qdel(query_validate_expire_time)\n\tif(", "if(type == \"note\""),
		list("note_severity = tgui_input_list(", "var/datum/db_query/query_create_message ="),
	)
	for(var/list/test_case in cases)
		var/wait = findtext(body, test_case[1])
		var/guard = findtext(body, "required_rights && !action_holder?.can_continue_admin_action(action_client, required_rights)", wait)
		var/refusal = findtext(body, "return", guard)
		var/effect = findtext(body, test_case[2], wait)
		TEST_ASSERT(wait && guard > wait && refusal > guard && effect > refusal, "Interactive message creation must stop after each wait if its original staff session lost permission")

/datum/unit_test/admin_message_views_recheck_session/Run()
	var/source = read_source_file("code/modules/admin/sql_message_system.dm")
	var/predicate = _extract_proc_body(source, "/proc/can_continue_message_browse(", "\n/proc/")
	TEST_ASSERT(findtext(predicate, "usr.client != action_client") && findtext(predicate, "if(own_account)") && findtext(predicate, "action_holder?.can_continue_admin_action(action_client, R_SENSITIVE)"), "Message views must keep their original client and sensitive-data holder while retaining own-account access")
	var/body = _extract_proc_body(source, "/proc/browse_messages(", "\n/proc/")
	TEST_ASSERT(findtext(body, "var/own_account = action_client && target_ckey == action_client.ckey"), "Own-account permission must be derived from the original client and requested account")
	for(var/query_name in list("query_get_type_messages", "query_get_messages", "query_get_message_key", "query_list_messages"))
		var/wait = findtext(body, "[query_name].warn_execute()")
		var/guard = findtext(body, "!can_continue_message_browse(action_client, action_holder, own_account)", wait)
		var/cleanup = findtext(body, "qdel([query_name])", guard)
		var/refusal = findtext(body, "return", cleanup)
		var/read = findtext(body, "[query_name].NextRow()", wait)
		TEST_ASSERT(wait && guard > wait && cleanup > guard && refusal > cleanup && read > refusal, "[query_name] must release its query and stop after a revoked session before reading results")
	var/content = findtext(body, "browser.set_content(")
	var/final_guard = findtext(body, "!can_continue_message_browse(action_client, action_holder, own_account)", content)
	var/open = findtext(body, "browser.open()", content)
	TEST_ASSERT(content && final_guard > content && open > final_guard && findtext(body, "new(action_client, \"Note panel\"") && findtext(body, "notes_assets.send(action_client)"), "The final note window and assets must belong to the captured client and pass a final authorization check")
	TEST_ASSERT(findtext(body, "if(linkless && secret)"), "The existing own-note view must continue to hide secret rows")
	var/topic_source = read_source_file("code/modules/admin/topic.dm")
	var/history = _extract_proc_body(topic_source, "\n\telse if(href_list\[\"messageedits\"\])", "\n\telse if(")
	var/wait = findtext(history, "query_get_message_edits.warn_execute()")
	var/guard = findtext(history, "!can_continue_admin_action(action_client, R_ADMIN)", wait)
	var/cleanup = findtext(history, "qdel(query_get_message_edits)", guard)
	var/read = findtext(history, "query_get_message_edits.NextRow()", wait)
	TEST_ASSERT(wait && guard > wait && cleanup > guard && read > cleanup && findtext(history, "new(action_client, \"Note edits\""), "Edit history must retain its original current admin session after SQL and bind the browser to that client")

/datum/unit_test/admin_ban_target_keeps_account/Run()
	var/mob/target = allocate(/mob)
	var/datum/mind/target_mind = allocate(/datum/mind)
	target.mind = target_mind
	target_mind.key = "UnitBanTarget"
	var/list/expected = list("ckey" = "unitbantarget", "client" = null, "has_client" = FALSE)
	TEST_ASSERT(admin_ban_target_current(target, expected), "An originally disconnected body's selected mind account remains bannable")
	target_mind.key = "UnitReplacement"
	TEST_ASSERT(!admin_ban_target_current(target, expected), "A replacement account must invalidate a pending ban")
	target_mind.key = "UnitBanTarget"
	expected["has_client"] = TRUE
	TEST_ASSERT(!admin_ban_target_current(target, expected), "A cleared original client reference cannot become an originally disconnected target")
	expected["has_client"] = FALSE
	target.mind = null
	TEST_ASSERT(!admin_ban_target_current(target, expected), "Losing the selected account must invalidate the pending ban")
	TEST_ASSERT(!admin_ban_target_current(null, expected) && !admin_ban_target_current(target, null), "Missing bodies and snapshots must fail")

/datum/unit_test/new_ban_dialogs_keep_actor_and_target/Run()
	var/base_source = read_source_file("code/modules/admin/NewBan.dm")
	var/helper = _extract_proc_body(base_source, "/datum/admins/proc/can_continue_new_ban(", "\n/proc/")
	TEST_ASSERT(findtext(helper, "can_continue_admin_action(action_client, R_BAN)") && findtext(helper, "admin_ban_target_current(target, expected)") && findtext(helper, "target.client?.holder") && findtext(helper, "protect_disconnected_admins &&"), "Ban continuations must keep the original session, selected account and existing target protections")
	var/topic_source = read_source_file("code/modules/admin/topic.dm")
	var/topic_handler = _extract_proc_body(topic_source, "/datum/admins/Topic(", "\n/datum/")
	var/list/bodies = list(
		_extract_proc_body(topic_source, "\n\telse if(href_list\[\"newban\"\])", "\n\telse if("),
		read_source_file("modular_splurt/code/modules/admin/NewBan.dm"),
	)
	for(var/body in bodies)
		var/snapshot = findtext(body, "var/list/ban_target = list(")
		var/prompt = findtext(body, "var/ban_type =")
		var/actor_source = body == bodies[1] ? topic_handler : body
		var/actor_snapshot = findtext(actor_source, "var/client/action_client = owner")
		var/actor_prompt = findtext(actor_source, "var/ban_type =")
		TEST_ASSERT(snapshot && prompt > snapshot && actor_snapshot && actor_prompt > actor_snapshot && findtext(body, "var/target_computerid =") && findtext(body, "var/target_ip ="), "Both ban routes must capture the actor, account, connection and identifiers before the first dialog")
		var/type_prompt = findtext(body, "var/ban_type = tgui_alert(")
		var/type_guard = findtext(body, "!can_continue_new_ban(action_client, M, ban_target", type_prompt)
		var/type_refusal = findtext(body, "return", type_guard)
		var/type_dispatch = findtext(body, "switch(ban_type)", type_prompt)
		TEST_ASSERT(type_prompt && type_guard > type_prompt && type_refusal > type_guard && type_dispatch > type_refusal, "Выбор типа бана должен повторно проверять исходного администратора и выбранный аккаунт до перехода к ветке")
		TEST_ASSERT(_count_occurrences(body, "persist_new_ban(") == 2, "Both temporary and permanent branches must use the authoritative-store helper")
		TEST_ASSERT(!findtext(body, "qdel(M.client)") && findtext(body, "qdel(target_client)"), "A late ban disconnect may only delete the captured original connection")
		for(var/branch_header in list(body == bodies[1] ? "\n\t\t\tif(\"Да\")" : "\n\t\tif(\"Temporary\")", body == bodies[1] ? "\n\t\t\tif(\"Нет\")" : "\n\t\tif(\"Permanent\")"))
			var/branch_start = findtext(body, branch_header)
			var/branch = _extract_proc_body(body, branch_header, body == bodies[1] ? "\n\t\t\tif(" : "\n\t\tif(")
			var/permanent = findtext(branch_header, body == bodies[1] ? "Нет" : "Permanent")
			var/ip_prompt = body == bodies[1] ? "var/ip_ban = tgui_alert(" : "var/ip_choice = tgui_alert("
			var/list/cases = list(list("var/reason = tgui_input_text(", permanent ? ip_prompt : "persist_new_ban("))
			if(permanent)
				cases += list(list(ip_prompt, "persist_new_ban("))
			else
				cases += list(list("var/mins = tgui_input_number(", "if(mins <= 0)"))
			for(var/list/test_case in cases)
				var/wait = findtext(branch, test_case[1])
				var/guard = findtext(branch, "!can_continue_new_ban(action_client, M, ban_target", wait)
				var/refusal = findtext(branch, "return", guard)
				var/effect = findtext(branch, test_case[2], wait)
				TEST_ASSERT(wait && guard > wait && refusal > guard && effect > refusal, "Каждый диалог временного или постоянного бана, включая выбор IP-бана, должен повторно проверять исходного администратора и аккаунт в своей ветке до следующего диалога или записи")
			var/persist = findtext(branch, "if(!persist_new_ban(")
			var/feedback = findtext(branch, "ban_unban_log_save(", persist)
			var/resolve = findtext(branch, "target_ticket.Resolve(actor_admin, actor_ckey = admin_ckey, actor_key = admin_key)", persist)
			var/ticket_snapshot = findtext(branch, "var/datum/admin_help/target_ticket = target_client?.current_ticket", persist)
			var/disconnect = findtext(branch, "qdel(target_client)", resolve)
			var/completion = copytext(branch, feedback, disconnect)
			TEST_ASSERT(branch_start && persist && feedback > persist && resolve > persist && disconnect > resolve, "Подтверждённый бан должен завершать журналирование, тикет и отключение исходного клиента в собственной ветке")
			TEST_ASSERT(ticket_snapshot > persist && resolve > ticket_snapshot, "Each accepted ban must resolve the original client's current ticket, including tickets opened during the dialog")
			TEST_ASSERT(!findtext(completion, "can_continue_new_ban(") && !findtext(completion, "usr.client") && !findtext(completion, "usr.key"), "Accepted bans must finish independently of the editor after all SQL and ticket waits")
	var/persistence = _extract_proc_body(base_source, "/datum/admins/proc/persist_new_ban(", "\n/proc/")
	var/storage = _extract_proc_body(base_source, "/datum/admins/proc/persist_new_ban_locked(", "\n/proc/")
	TEST_ASSERT(findtext(storage, "if(legacy && !AddBan(") && findtext(storage, "if(!legacy && db_result != TRUE)"), "Legacy mode requires savefile persistence; SQL mode requires successful SQL persistence")
	TEST_ASSERT(findtext(persistence, "var/admin_ckey = action_client?.ckey") && findtext(persistence, "var/target_ckey = expected\[\"ckey\"\]"), "Completion must use actor and target identifiers captured before persistence")
	TEST_ASSERT(findtext(storage, "record_ip = record_ip") && findtext(storage, "permanent && record_ip ? address : null"), "The IP-ban choice must reach both storage implementations")
	TEST_ASSERT(findtext(storage, "ckey_confirmed = TRUE") && _count_occurrences(storage, "create_note = FALSE") == 2 && !findtext(storage, "create_message("), "Neither storage operation may reopen a dialog while the account lock is held")
	var/db_source = read_source_file("code/modules/admin/DB_ban/functions.dm")
	var/record = _extract_proc_body(db_source, "/datum/admins/proc/DB_ban_record(", "\n/datum/")
	TEST_ASSERT(findtext(record, "\"ip\" = record_ip ? ip : \"0.0.0.0\""), "Declining an IP ban must not save the target address in SQL")

/datum/admins/unit_test_ban_confirmation
	var/confirmation_result = "Canceled"
	var/legacy_writes = 0
	var/sql_writes = 0

/datum/admins/unit_test_ban_confirmation/can_continue_new_ban(client/action_client, mob/target, list/expected, protect_disconnected_admins = FALSE)
	return TRUE // Model an authorized session independently of a live network client.

/datum/admins/unit_test_ban_confirmation/new_ban_db_confirmation(mob/target, target_ckey)
	return confirmation_result

/datum/admins/unit_test_ban_confirmation/persist_confirmed_new_ban(client/action_client, mob/target, list/expected, computerid, address, reason, duration, permanent, record_ip, protect_disconnected_admins, admin_ckey, legacy, db_result)
	legacy_writes++
	sql_writes++
	return TRUE

/datum/unit_test/new_ban_cancellation_prevents_persistence/Run()
	var/datum/admins/unit_test_ban_confirmation/editor = allocate(/datum/admins/unit_test_ban_confirmation, null, null, FALSE, FALSE, TRUE)
	var/list/expected = list("ckey" = "unitbancancel")
	var/was_legacy = CONFIG_GET(flag/ban_legacy_system)
	CONFIG_SET(flag/ban_legacy_system, TRUE)
	var/canceled = editor.persist_new_ban(null, null, expected, "123", "192.0.2.1", "unit reason", 10)
	var/canceled_legacy_writes = editor.legacy_writes
	var/canceled_sql_writes = editor.sql_writes
	editor.confirmation_result = TRUE
	var/accepted = editor.persist_new_ban(null, null, expected, "123", "192.0.2.1", "unit reason", 10)
	CONFIG_SET(flag/ban_legacy_system, was_legacy)
	TEST_ASSERT(!canceled, "An authorized session declining an unknown ckey must fail before entering persistence")
	TEST_ASSERT_EQUAL(canceled_legacy_writes, 0, "Declining confirmation must never reach legacy storage with a valid session")
	TEST_ASSERT_EQUAL(canceled_sql_writes, 0, "Declining confirmation must never reach SQL storage with a valid session")
	TEST_ASSERT(accepted, "The same authorized session must be able to persist a confirmed ban")
	TEST_ASSERT_EQUAL(editor.legacy_writes, 1, "Only the confirmed ban may reach legacy storage")
	TEST_ASSERT_EQUAL(editor.sql_writes, 1, "Only the confirmed ban may reach SQL storage")

/datum/unit_test/ban_storage_changes_are_serialized
	var/list/events = list()
	var/removal_finished = FALSE

/datum/unit_test/ban_storage_changes_are_serialized/proc/write_stores()
	events += "legacy"
	INVOKE_ASYNC(src, PROC_REF(queue_removal))
	stoplag()
	events += "sql"
	return TRUE

/datum/unit_test/ban_storage_changes_are_serialized/proc/queue_removal()
	run_ban_storage_change("unitbanlock", CALLBACK(src, PROC_REF(remove_stores)))
	removal_finished = TRUE

/datum/unit_test/ban_storage_changes_are_serialized/proc/remove_stores()
	events += "unban"
	return TRUE

/datum/unit_test/ban_storage_changes_are_serialized/proc/failing_change()
	throw EXCEPTION("unit-test ban storage failure")

/datum/unit_test/ban_storage_changes_are_serialized/Run()
	TEST_ASSERT(run_ban_storage_change("unitbanlock", CALLBACK(src, PROC_REF(write_stores))), "A ban must write both stores")
	UNTIL(removal_finished)
	TEST_ASSERT_EQUAL(jointext(events, ","), "legacy,sql,unban", "An unban queued during a SQL wait must run after both stores accept the ban")
	var/caught = FALSE
	try
		run_ban_storage_change("unitbanlock", CALLBACK(src, PROC_REF(failing_change)))
	catch
		caught = TRUE
	TEST_ASSERT(caught, "Storage exceptions must propagate to the caller")
	TEST_ASSERT(run_ban_storage_change("unitbanlock", CALLBACK(src, PROC_REF(remove_stores))), "A failed storage operation must release the account lock")
	var/source = read_source_file("code/modules/admin/NewBan.dm")
	var/addition = _extract_proc_body(source, "/datum/admins/proc/persist_confirmed_new_ban(", "\n/proc/")
	var/removal = _extract_proc_body(source, "/proc/RemoveBan(", "\n/proc/")
	TEST_ASSERT(findtext(addition, "run_ban_storage_change(expected\[\"ckey\"\]") && findtext(removal, "run_ban_storage_change(ckey(entry\[\"key\"\])"), "Ban writes and legacy unbans must use the same per-account lock")

/datum/unit_test/job_unban_refreshes_selected_account/Run()
	var/source = read_source_file("code/modules/admin/topic.dm")
	var/jobban = _extract_proc_body(source, "\n\telse if(href_list\[\"jobban3\"\])", "\n\telse if(")
	var/start = findtext(jobban, "//Unbanning joblist")
	var/body = copytext(jobban, start)
	var/unban = findtext(body, "DB_ban_unban(target_ckey, BANTYPE_ANY_JOB, job)")
	var/cache = findtext(body, "jobban_buildcache_for_ckey(target_ckey)", unban)
	var/delivery = findtext(body, "var/client/target_client = GLOB.directory\[target_ckey\]", cache)
	TEST_ASSERT(start && unban && cache > unban && delivery > cache && findtext(body, "to_chat(target_client,") && findtext(body, "\[target_key\]"), "Committed job unbans must refresh and notify the saved account even if the body occupant changed during SQL")
	TEST_ASSERT(!findtext(body, "key_name(M)") && !findtext(body, "key_name_admin(M)") && !findtext(body, "M.client") && !findtext(body, "to_chat(M,"), "Delayed job-unban logs, cache and feedback must not resolve the current body occupant")
	var/lookup = findtext(body, "var/reason = jobban_isbanned(M, job)")
	var/guard = findtext(body, "!can_continue_admin_action(action_client, R_BAN) || QDELETED(M) || resolve_mob_ban_ckey(M) != target_ckey", lookup)
	var/confirmation = findtext(body, "switch(tgui_alert(", lookup)
	TEST_ASSERT(lookup && guard > lookup && confirmation > guard, "A subsequent job-unban lookup must revalidate the selected account before prompting")

/datum/unit_test/jobban_cache_follows_committed_writes/Run()
	var/source = read_source_file("code/modules/admin/topic.dm")
	var/body = _extract_proc_body(source, "\n\telse if(href_list\[\"jobban3\"\])", "\n\telse if(")
	for(var/operation in list("DB_ban_record(BANTYPE_JOB_TEMP", "DB_ban_record(BANTYPE_JOB_PERMA", "DB_ban_unban(target_ckey, BANTYPE_ANY_JOB, job)"))
		var/write = findtext(body, operation)
		var/cache = findtext(body, "jobban_buildcache_for_ckey(target_ckey)", write)
		var/session_guard = findtext(body, "!can_continue_admin_action(action_client, R_BAN)", write)
		TEST_ASSERT(write && cache > write && session_guard > cache, "An accepted [operation] must refresh the selected account before any post-SQL session refusal")
