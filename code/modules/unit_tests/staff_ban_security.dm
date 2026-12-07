/datum/unit_test/database_ban_writes_recheck_session/Run()
	var/source = read_source_file("code/modules/admin/DB_ban/functions.dm")
	for(var/proc_name in list("DB_ban_record", "DB_ban_unban", "DB_ban_edit", "DB_ban_unban_by_id"))
		var/body = _extract_proc_body(source, "/datum/admins/proc/[proc_name](", "\n/datum/")
		var/snapshot = findtext(body, "var/client/action_client = owner")
		var/guard = findtext(body, "!can_continue_admin_action(action_client, R_BAN)", snapshot)
		var/query = findtext(body, "SSdbcore.NewQuery(")
		TEST_ASSERT(snapshot && guard > snapshot && query > guard, "[proc_name] must bind its initiating client and current holder before querying")
	var/list/cases = list(
		list("DB_ban_record", "query_add_ban_get_ckey.NextRow()", "var/a_key"),
		list("DB_ban_record", "alert(usr,", "var/a_key"),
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
		list("if(alert(\"Remove appearance ban?", "if(DB_ban_unban("),
		list("if(alert(\"Appearance ban ", "var/reason = input("),
		list("var/reason = input(", "var/severity = input("),
		list("var/severity = input(", "if(DB_ban_record("),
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
