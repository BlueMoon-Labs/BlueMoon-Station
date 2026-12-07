/datum/unit_test/staff_href_tokens/Run()
	var/datum/admins/admin = new(forced_holder = TRUE)
	allocated += admin
	admin.href_token = "unit-test-admin-token"
	var/datum/mentors/mentor = allocate(/datum/mentors, "securityhrefunitfixture")
	mentor.href_token = "unit-test-mentor-token"

	var/debug_was_enabled = CONFIG_GET(flag/debug_admin_hrefs)
	CONFIG_SET(flag/debug_admin_hrefs, TRUE)
	var/admin_missing = admin.CheckAdminHref("", list())
	var/admin_wrong = admin.CheckAdminHref("", list("admin_token" = "invalid"))
	var/mentor_missing = mentor.CheckMentorHREF("", list())
	var/mentor_wrong = mentor.CheckMentorHREF("", list("mentor_token" = "invalid"))
	CONFIG_SET(flag/debug_admin_hrefs, debug_was_enabled)

	TEST_ASSERT(!admin_missing && !admin_wrong, "Debug logging must not authorize an admin href")
	TEST_ASSERT(!mentor_missing && !mentor_wrong, "Debug logging must not authorize a mentor href")
	TEST_ASSERT(admin.CheckAdminHref("", list("admin_token" = admin.href_token)), "The holder's admin token remains valid")
	TEST_ASSERT(admin.CheckAdminHref("", list("admin_token" = GLOB.href_token)), "Broadcast admin links remain valid")
	TEST_ASSERT(mentor.CheckMentorHREF("", list("mentor_token" = mentor.href_token)), "The holder's mentor token remains valid")
	TEST_ASSERT(mentor.CheckMentorHREF("", list("mentor_token" = GLOB.mentor_href_token)), "Broadcast mentor links remain valid")

/datum/unit_test/callproc_rechecks_debug_after_input/Run()
	var/source = read_source_file("code/modules/admin/callproc/callproc.dm")
	for(var/verb_name in list("callproc_blocking", "callproc_datum"))
		var/body = _extract_proc_body(source, "/client/proc/[verb_name](")
		TEST_ASSERT_NOTNULL(body, "The staff verb implementation must be readable")
		var/arguments_input = findtext(body, "get_callproc_args()")
		var/recheck = findtext(body, "usr?.client != src || !check_rights_for(src, R_DEBUG)", arguments_input)
		var/dispatch = findtext(body, "WrapAdminProcCall(", arguments_input)
		TEST_ASSERT(arguments_input && recheck > arguments_input && dispatch > recheck, "Only the originating client with current R_DEBUG can call a proc after the input")

/datum/unit_test/permissions_management_requires_database_rights/Run()
	var/source = read_source_file("code/modules/admin/topic.dm")
	var/branch_start = findtext(source, "\n\tif(href_list\[\"editrightsbrowsermanage\"\])")
	var/branch_end = findtext(source, "\n\telse if(href_list\[\"editrights\"\])", branch_start)
	TEST_ASSERT(branch_start && branch_end > branch_start, "The permissions management action must be readable")
	var/branch = copytext(source, branch_start, branch_end)
	var/permissions_guard = findtext(branch, "!check_rights(R_PERMISSIONS)")
	var/database_guard = findtext(branch, "!check_rights(R_DBRANKS)")
	var/proccall_guard = findtext(branch, "if(IsAdminAdvancedProcCall())\n\t\t\treturn")
	for(var/operation in list("change_admin_rank(", "remove_admin(", "remove_rank("))
		var/dispatch = findtext(branch, operation)
		TEST_ASSERT(dispatch && permissions_guard && database_guard && proccall_guard && permissions_guard < dispatch && database_guard < dispatch && proccall_guard < dispatch, "Every permanent management operation requires both permission flags before dispatch")
	TEST_ASSERT(findtext(branch, "if(!check_rights(R_PERMISSIONS) || !check_rights(R_DBRANKS))\n\t\t\treturn"), "Permission flags must be required separately because check_rights accepts any requested flag")

/datum/unit_test/permission_bitfield_preserves_locked_flags/Run()
	var/current = R_PERMISSIONS | R_AUTOLOGIN
	var/allowed = R_SOUNDS
	var/list/selected = list("SOUNDS" = "1", "DEBUG" = "1", "DBRANKS" = "1", "not-a-flag" = "1")
	TEST_ASSERT_EQUAL(bitfield_input_value("admin_flags", selected, current, allowed), current | R_SOUNDS, "Submitted flags cannot grant locked rights or remove existing locked rights")
	TEST_ASSERT_EQUAL(bitfield_input_value("admin_flags", list(), current | R_SOUNDS, allowed), current, "An editable flag can still be cleared")
	TEST_ASSERT_EQUAL(bitfield_input_value("admin_flags", selected, current, 0), current, "An empty edit mask preserves every flag")
	TEST_ASSERT_EQUAL(bitfield_input_value("admin_flags", selected, current), R_SOUNDS | R_DEBUG | R_DBRANKS, "An unrestricted bitfield picker retains its existing behavior")
	TEST_ASSERT_EQUAL(bitfield_input_value("admin_flags", list(), current, R_EVERYTHING), 0, "An unrestricted editor can clear all known flags")
	TEST_ASSERT_EQUAL(bitfield_input_value("admin_flags", list(1, 2), current, allowed), current, "Numeric form keys cannot address the flag table by position")
	var/source = read_source_file("code/datums/browser.dm")
	var/body = _extract_proc_body(source, "/proc/input_bitfield(", "\n/proc/")
	TEST_ASSERT(findtext(body, "return bitfield_input_value(bitfield, result\[\"values\"\], current_value, allowed_edit_list)"), "The modal result must pass through the server's locked-bit validation")

/datum/unit_test/permission_dialogs_recheck_editor/Run()
	var/source = read_source_file("code/modules/admin/permissionedit.dm")
	var/guard = _extract_proc_body(source, "/datum/admins/proc/can_edit_permissions(", "\n/datum/")
	TEST_ASSERT(guard && findtext(guard, "usr?.client != owner") && findtext(guard, "owner.holder != src"), "Dialogs require the initiating holder's current owner")
	TEST_ASSERT(findtext(guard, "!check_rights_for(owner, R_PERMISSIONS)") && findtext(guard, "use_db && !check_rights_for(owner, R_DBRANKS)"), "The editor must retain every right required by the operation")
	var/list/cases = list(
		list("edit_rights_topic", "alert(", "if(task != \"add\")"),
		list("add_admin", "input(", "if(use_db)"),
		list("remove_admin", "alert(", "GLOB.admin_datums -="),
		list("change_admin_rank", "var/new_rank = input(", "if(new_rank == \"*New Rank*\")"),
		list("change_admin_rank", "\n\t\tnew_rank = input(", "R = rank_names\[new_rank\]"),
		list("change_admin_flags", "var/new_flags = input_bitfield(", "var/new_exclude_flags = input_bitfield("),
		list("change_admin_flags", "var/new_exclude_flags = input_bitfield(", "var/new_can_edit_flags = input_bitfield("),
		list("change_admin_flags", "var/new_can_edit_flags = input_bitfield(", "var/m1 ="),
		list("remove_rank", "alert(", "var/m1 ="),
	)
	for(var/list/test_case in cases)
		var/body = _extract_proc_body(source, "/datum/admins/proc/[test_case[1]](", "\n/datum/")
		var/dialogue = findtext(body, test_case[2])
		var/recheck = findtext(body, "!can_edit_permissions(", dialogue)
		var/effect = findtext(body, test_case[3], dialogue)
		var/refusal = findtext(body, "return", recheck)
		TEST_ASSERT(dialogue && recheck > dialogue && effect > recheck && refusal > recheck && refusal < effect, "[test_case[1]] must revalidate the editor before continuing after a dialog")
