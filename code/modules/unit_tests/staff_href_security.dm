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
