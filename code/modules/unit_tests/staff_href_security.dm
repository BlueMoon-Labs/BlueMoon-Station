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
