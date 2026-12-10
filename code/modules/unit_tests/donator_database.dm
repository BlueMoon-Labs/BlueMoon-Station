/// DB role changes must revoke old tiers without modifying the legacy config lists.
/datum/unit_test/donator_database_groups
	var/saved_enabled
	var/list/saved_roles
	var/list/saved_groups

/datum/unit_test/donator_database_groups/Run()
	saved_enabled = CONFIG_GET(flag/sql_donators)
	saved_roles = GLOB.donator_db_roles
	saved_groups = GLOB.donators_by_group
	CONFIG_SET(flag/sql_donators, TRUE)
	var/key = "zzdonatordatabaseprobe"
	TEST_ASSERT(!(key in TIER_1_DONATORS) && !(key in TIER_2_DONATORS) && !(key in TIER_3_DONATORS), "Probe must not have legacy grants")
	var/list/legacy_subscribers = TIER_1_DONATORS
	var/list/legacy_sponsors = TIER_2_DONATORS
	legacy_subscribers = legacy_subscribers.Copy()
	legacy_sponsors = legacy_sponsors.Copy()
	GLOB.donator_db_roles = list()
	GLOB.donator_db_roles[key] = "sponsor"
	regenerate_donator_grouping_list()
	TEST_ASSERT(is_donator_group(key, DONATOR_GROUP_TIER_1), "Sponsor must inherit subscriber access")
	TEST_ASSERT(is_donator_group(key, DONATOR_GROUP_TIER_2), "Sponsor must receive T2")
	TEST_ASSERT(!is_donator_group(key, DONATOR_GROUP_TIER_3), "Paid roles must not grant T3")
	GLOB.donator_db_roles[key] = "sub"
	regenerate_donator_grouping_list()
	TEST_ASSERT(is_donator_group(key, DONATOR_GROUP_TIER_1), "Downgrade must retain subscriber access")
	TEST_ASSERT(!is_donator_group(key, DONATOR_GROUP_TIER_2), "Downgrade must revoke sponsor access")
	GLOB.donator_db_roles = list()
	regenerate_donator_grouping_list()
	TEST_ASSERT(!is_donator_group(key, DONATOR_GROUP_TIER_1), "A replacement DB snapshot must remove stale grants")
	TEST_ASSERT_EQUAL(length(TIER_1_DONATORS ^ legacy_subscribers), 0, "DB grants must not alter T1 config")
	TEST_ASSERT_EQUAL(length(TIER_2_DONATORS ^ legacy_sponsors), 0, "DB grants must not alter T2 config")
	for(var/legacy_key in legacy_sponsors)
		TEST_ASSERT(is_donator_group(legacy_key, DONATOR_GROUP_TIER_2), "Reload must preserve legacy sponsor grants")
	GLOB.donator_db_roles[key] = "sponsor"
	CONFIG_SET(flag/sql_donators, FALSE)
	regenerate_donator_grouping_list()
	TEST_ASSERT(!is_donator_group(key, DONATOR_GROUP_TIER_1), "Disabling DB roles must ignore their cached grants")

/datum/unit_test/donator_database_groups/Destroy()
	if(!isnull(saved_roles))
		GLOB.donator_db_roles = saved_roles
		GLOB.donators_by_group = saved_groups
		CONFIG_SET(flag/sql_donators, saved_enabled)
	return ..()

/// Reject malformed commands before any database access or cache mutation.
/datum/unit_test/donator_database_command/Run()
	var/datum/tgs_chat_command/donator/command = allocate(/datum/tgs_chat_command/donator)
	var/datum/tgs_chat_user/sender = allocate(/datum/tgs_chat_user)
	TEST_ASSERT(command.admin_only, "Donator management must be restricted to TGS admins")
	var/list/roles_before = GLOB.donator_db_roles.Copy()
	var/list/groups_before = GLOB.donators_by_group
	for(var/params in list("", "add", "add probe", "add probe sponsor extra", "remove", "remove probe extra", "reload extra", "unknown probe"))
		var/datum/tgs_message_content/response = command.Run(sender, params)
		TEST_ASSERT_EQUAL(response.text, command.help_text, "Malformed syntax must return usage")
		qdel(response)
	var/datum/tgs_message_content/invalid_role = command.Run(sender, "  add\tprobe   admin  ")
	TEST_ASSERT(findtext(invalid_role.text, "sub") && findtext(invalid_role.text, "sponsor"), "Unknown roles must be rejected even with extra whitespace")
	qdel(invalid_role)
	var/datum/tgs_message_content/invalid_key = command.Run(sender, "add ... sponsor")
	TEST_ASSERT(findtext(invalid_key.text, "ckey"), "Empty normalized keys must be rejected")
	qdel(invalid_key)
	TEST_ASSERT_EQUAL(length(GLOB.donator_db_roles ^ roles_before), 0, "Rejected commands must not change cached roles")
	TEST_ASSERT(GLOB.donators_by_group == groups_before, "Rejected commands must not regenerate permissions")
