/datum/unit_test/testing_build_keeps_proccall_protection/Run()
	var/previous_count = GLOB.AdminProcCallCount
	var/mob/previous_usr = usr
	usr = null
	GLOB.AdminProcCallCount = 1
	var/detected = IsAdminAdvancedProcCall(include_unattributed = TRUE)
	GLOB.AdminProcCallCount = 0
	var/false_positive = IsAdminAdvancedProcCall(include_unattributed = TRUE)
	usr = 0
	GLOB.AdminProcCallCount = 1
	var/numeric_detected = IsAdminAdvancedProcCall(include_unattributed = TRUE)
	var/numeric_background = IsAdminAdvancedProcCall()
	GLOB.AdminProcCallCount = previous_count
	usr = previous_usr
	TEST_ASSERT(detected && !false_positive, "ProcCall detection must work in release and TESTING builds")
	TEST_ASSERT(numeric_detected && !numeric_background, "Numeric background usr must not crash or bypass unattributed ProcCall detection")
	TEST_ASSERT_NULL(text2path("/client/verb/changerank"), "A testing build must not expose an unchecked rank-changing verb to players")
	TEST_ASSERT_NULL(text2path("/client/verb/changerights"), "A testing build must not expose an unchecked rights-changing verb to players")

/datum/unit_test/admin_engine_role_revoked_without_owner/Run()
	var/datum/admins/admin = allocate(/datum/admins, null, null, FALSE, FALSE, TRUE)
	admin.target = "unitsecurityenginerole"
	var/previous_role = world.GetConfig("admin", admin.target)
	world.SetConfig("APP/admin", admin.target, "role=admin")
	var/granted_role = world.GetConfig("admin", admin.target)
	admin.disassociate()
	var/revoked_role = world.GetConfig("admin", admin.target)
	world.SetConfig("APP/admin", admin.target, previous_role)
	TEST_ASSERT(granted_role, "The fixture must initially have engine admin access")
	TEST_ASSERT_NULL(revoked_role, "Removing an offline holder must revoke engine admin access")

/datum/unit_test/admin_engine_role_tracks_active_holder/Run()
	var/source = read_source_file("code/modules/admin/holder2.dm")
	var/constructor = _extract_proc_body(source, "/datum/admins/New(", "\n/datum/")
	TEST_ASSERT(!findtext(constructor, "world.SetConfig("), "Loading an offline or deadmined rank must not grant engine access")
	var/associate = _extract_proc_body(source, "/datum/admins/proc/associate(", "\n/datum/")
	TEST_ASSERT(findtext(associate, "owner.sync_admin_debug_access()") > findtext(associate, "owner.holder = src"), "Readmin and rank changes must synchronize engine access with the newly active holder")
	var/sync = _extract_proc_body(source, "/client/proc/sync_admin_debug_access(", "\n/datum/")
	TEST_ASSERT(findtext(sync, "holder.owner == src") && findtext(sync, "holder.target == ckey") && findtext(sync, "!holder.deadmined") && findtext(sync, "check_rights_for(src, R_DEBUG)"), "Only the current active owner with debug rights can receive engine access")
	source = read_source_file("code/modules/admin/admin_ranks.dm")
	var/reload = _extract_proc_body(source, "/proc/load_admins(", "\n/proc/")
	TEST_ASSERT(findtext(reload, "C.holder?.disassociate()"), "Reloading admins must invalidate old owners and engine access together")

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
	CONFIG_SET(flag/debug_admin_hrefs, TRUE)
	var/list/missing_actions = list()
	var/list/wrong_actions = list()
	var/list/valid_actions = list()
	for(var/action in list("mentor_msg", "mentor_follow", "mentor_unfollow"))
		var/list/link = list()
		link[action] = "unit-target"
		missing_actions += mentor_href_action(link, mentor) || "blocked"
		link["mentor_token"] = "invalid"
		wrong_actions += mentor_href_action(link, mentor) || "blocked"
		link["mentor_token"] = mentor.href_token
		valid_actions += mentor_href_action(link, mentor)
	var/player_reply = mentor_href_action(list("mentor_msg" = "unit-target", "mentor_token" = GLOB.mentor_href_token), null)
	CONFIG_SET(flag/debug_admin_hrefs, debug_was_enabled)
	TEST_ASSERT_EQUAL(jointext(missing_actions, ","), "blocked,blocked,blocked", "Mentor action dispatch must reject missing tokens even with debug logging")
	TEST_ASSERT_EQUAL(jointext(wrong_actions, ","), "blocked,blocked,blocked", "Mentor action dispatch must reject wrong tokens even with debug logging")
	TEST_ASSERT_EQUAL(jointext(valid_actions, ","), "mentor_msg,mentor_follow,mentor_unfollow", "Valid local tokens must reach each mentor action")
	TEST_ASSERT_EQUAL(player_reply, "mentor_msg", "An ordinary player's broadcast-token reply must reach the PM action")
	var/source = read_source_file("modular_citadel/code/modules/client/client_procs.dm")
	var/dispatch = _extract_proc_body(source, "/client/proc/citadel_client_procs(", "\n/client/")
	TEST_ASSERT(findtext(dispatch, "var/action = mentor_href_action(href_list, mentor_datum)") && findtext(dispatch, "if(action == \"mentor_msg\")"), "Client Topic dispatch must use the authorized action")
	source = read_source_file("modular_bluemoon/code/modules/admin/code/mentor_tickets.dm")
	var/reply_link = _extract_proc_body(source, "/datum/mentor_ticket/proc/LinkedReplyName(", "\n/datum/")
	TEST_ASSERT(findtext(reply_link, "MentorHrefToken(TRUE)"), "Ticket reply links must include a token valid for their recipient")

/datum/unit_test/callproc_rechecks_debug_after_input/Run()
	var/source = read_source_file("code/modules/admin/callproc/callproc.dm")
	for(var/verb_name in list("callproc_blocking", "callproc_datum"))
		var/body = _extract_proc_body(source, "/client/proc/[verb_name](")
		TEST_ASSERT_NOTNULL(body, "The staff verb implementation must be readable")
		var/arguments_input = findtext(body, "get_callproc_args()")
		var/snapshot = findtext(body, "var/datum/admins/action_holder = holder")
		var/recheck = findtext(body, "!action_holder?.can_continue_admin_action(src, R_DEBUG)", arguments_input)
		var/dispatch = findtext(body, "WrapAdminProcCall(", arguments_input)
		TEST_ASSERT(snapshot && arguments_input > snapshot && recheck > arguments_input && dispatch > recheck, "Only the originating holder and client with current R_DEBUG can call a proc after the input")
	source = read_source_file("code/modules/admin/view_variables/get_variables.dm")
	var/retval_branch = _extract_proc_body(source, "\n\t\tif(VV_PROCCALL_RETVAL)", "\n\t\tif(")
	var/retval_guard = findtext(retval_branch, "if(!length(get_retval))")
	TEST_ASSERT(retval_guard && findtext(retval_branch, "get_retval\[1\]") > retval_guard, "A cancelled proc call must not index an empty result list")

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
		list("edit_rights_topic", "use_db = tgui_alert(", "if(task != \"add\")"),
		list("add_admin", "admin_key = tgui_input_text(", "if(use_db)"),
		list("remove_admin", "tgui_alert(", "run_admin_permission_change("),
		list("change_admin_rank", "var/new_rank = tgui_input_list(", "if(new_rank == \"*New Rank*\")"),
		list("change_admin_rank", "\n\t\tnew_rank = tgui_input_text(", "R = rank_names\[new_rank\]"),
		list("change_admin_flags", "var/new_flags = input_bitfield(", "var/new_exclude_flags = input_bitfield("),
		list("change_admin_flags", "var/new_exclude_flags = input_bitfield(", "var/new_can_edit_flags = input_bitfield("),
		list("change_admin_flags", "var/new_can_edit_flags = input_bitfield(", "run_admin_permission_change("),
		list("remove_rank", "tgui_alert(", "run_admin_permission_change("),
	)
	for(var/list/test_case in cases)
		var/body = _extract_proc_body(source, "/datum/admins/proc/[test_case[1]](", "\n/datum/")
		var/dialogue = findtext(body, test_case[2])
		var/recheck = findtext(body, "!can_edit_permissions(", dialogue)
		var/effect = findtext(body, test_case[3], dialogue)
		var/refusal = findtext(body, "return", recheck)
		TEST_ASSERT(dialogue && recheck > dialogue && effect > recheck && refusal > recheck && refusal < effect, "[test_case[1]] must revalidate the editor before continuing after a dialog")

/datum/unit_test/admin_rank_assignment_stays_within_delegation/Run()
	var/datum/admin_rank/editor = allocate(/datum/admin_rank, "unit rank editor", R_PERMISSIONS | R_ADMIN, 0, R_ADMIN | R_PERMISSIONS)
	var/datum/admin_rank/candidate = allocate(/datum/admin_rank, "unit assignable rank", R_ADMIN, 0, R_ADMIN)
	TEST_ASSERT(admin_can_assign_rank(editor, candidate), "An editor can assign both rights and edit rights within its edit mask")
	candidate.can_edit_rights |= R_DEBUG
	TEST_ASSERT(!admin_can_assign_rank(editor, candidate), "A candidate cannot delegate flags the editor cannot edit")
	candidate.can_edit_rights = R_ADMIN
	candidate.rights |= R_DEBUG
	TEST_ASSERT(!admin_can_assign_rank(editor, candidate), "An editor cannot assign a candidate with more active rights than its edit mask")
	candidate.rights = R_ADMIN
	editor.can_edit_rights = 0
	TEST_ASSERT(!admin_can_assign_rank(editor, candidate), "A previously selectable rank must be rejected after the editor loses its edit mask")
	TEST_ASSERT(!admin_can_assign_rank(editor, null), "A stale or missing rank cannot be assigned")
	var/datum/admin_rank/default_rank = allocate(/datum/admin_rank, "unit default rank")
	editor.can_edit_rights = R_ADMIN
	TEST_ASSERT(!admin_can_assign_rank(editor, default_rank), "New ranks must also be checked after their constructor grants default rights")

/datum/unit_test/admin_rank_identity_matches_storage/Run()
	var/datum/admin_rank/existing = allocate(/datum/admin_rank, "Unit Existing Rank", R_ADMIN, R_BAN, R_PERMISSIONS)
	var/list/ranks = list(existing)
	TEST_ASSERT(!admin_rank_name_available("Unit Existing Rank", ranks), "The whole registry reserves an existing name")
	TEST_ASSERT(!admin_rank_name_available("unit existing rank", ranks), "Names differing only by case cannot create another rank")
	TEST_ASSERT(!admin_rank_name_available(" Unit New Rank", ranks), "Ambiguous surrounding whitespace is rejected")
	TEST_ASSERT(!admin_rank_name_available("Unit\nNew Rank", ranks), "A new rank name cannot contain control characters")
	TEST_ASSERT(!admin_rank_name_available("Unit[ascii2text(13)]New Rank", ranks) && !admin_rank_name_available("Unit\tNew Rank", ranks), "CR and TAB are also forbidden inside a rank name")
	TEST_ASSERT(!admin_rank_name_available(repeat_string(33, "a"), ranks), "A new name must fit the existing SQL column")
	TEST_ASSERT(admin_rank_name_available("Unit New Rank", ranks), "A distinct ordinary name remains available")
	TEST_ASSERT(admin_rank_matches_permissions(existing, R_ADMIN, R_BAN, R_PERMISSIONS), "SQL flags must describe the selected rank")
	TEST_ASSERT(!admin_rank_matches_permissions(existing, R_ADMIN | R_DEBUG, R_BAN, R_PERMISSIONS), "The same name with different SQL rights is not the selected rank")
	TEST_ASSERT(!admin_rank_matches_permissions(existing, R_ADMIN, R_BAN, R_PERMISSIONS | R_DEBUG), "SQL edit rights are part of rank identity")
	TEST_ASSERT(admin_rank_permissions_current(existing, R_ADMIN, R_BAN, R_PERMISSIONS), "The exact local snapshot matches the original rank")
	existing.can_edit_rights |= R_ADMIN
	TEST_ASSERT(!admin_rank_permissions_current(existing, R_ADMIN, R_BAN, R_PERMISSIONS), "Even another locally allowed mask is a change from the checked snapshot")
	var/datum/admin_rank/default_rank = allocate(/datum/admin_rank, "unit stored default", 0)
	TEST_ASSERT(admin_rank_matches_permissions(default_rank, 0, 0, 0), "Legacy zero flags are interpreted exactly like the rank loader's constructor")
	default_rank.include_rights = 0
	default_rank.rights = 0
	TEST_ASSERT(admin_rank_permissions_current(default_rank, 0, 0, 0), "An exact local zero snapshot is valid without constructor normalization")
	TEST_ASSERT(!admin_rank_matches_permissions(default_rank, 0, 0, 0), "A local zero rank differs from SQL zero flags that reload with default rights")

/datum/unit_test/admin_rank_assignment_checks_storage_before_apply/Run()
	var/source = read_source_file("code/modules/admin/permissionedit.dm")
	var/body = _extract_proc_body(source, "/datum/admins/proc/change_admin_rank_locked(", "\n/datum/")
	body = _extract_proc_body(source, "/datum/admins/proc/change_admin_rank(", "\n/datum/") + body
	var/dialogue = findtext(body, "new_rank = tgui_input_list(")
	var/checked = findtext(body, "!admin_can_assign_rank(rank, R)", dialogue)
	var/persisted = findtext(body, "!persist_admin_rank(", checked)
	var/rechecked = findtext(body, "!admin_permission_target_current(admin_ckey, D, expected_rank)", persisted)
	var/published = findtext(body, "GLOB.admin_ranks |= R")
	var/applied = findtext(body, "D.rank = R")
	TEST_ASSERT(dialogue && checked > dialogue && persisted > checked && rechecked > persisted && published > rechecked && applied > published, "Assignment must validate the selected rank, persist it, and recheck the target before publishing or applying it")
	TEST_ASSERT(findtext(body, "!use_db && (!can_edit_admin_target(", persisted), "Only an uncommitted temporary assignment still depends on the editor after persistence")
	TEST_ASSERT(findtext(body, "creating_rank ? (!(R in GLOB.admin_ranks) && !admin_rank_name_available(new_rank)) : !(R in GLOB.admin_ranks)"), "The final validation must recheck the current registry while retaining a recovered SQL rank")
	var/storage = _extract_proc_body(source, "/datum/admins/proc/persist_admin_rank(", "\n/datum/")
	TEST_ASSERT(findtext(body, "!persist_admin_rank(admin_ckey, admin_key, R, creating_rank, new_rank, checked_flags, checked_exclude_flags, checked_can_edit_flags, D, expected_rank)"), "The persistence helper must receive the original checked name, masks and target")
	TEST_ASSERT(findtext(storage, "SELECT `rank`, flags, exclude_flags, can_edit_flags") && findtext(storage, "query_rank_in_db.item\[1\] == new_rank && admin_rank_matches_permissions("), "Persistent assignment and resumption must verify the stored name and every permission mask")
	TEST_ASSERT(findtext(storage, "AND r.flags = :flags AND r.exclude_flags = :exclude_flags AND r.can_edit_flags = :can_edit_flags"), "The SQL assignment must be conditional on the checked permission masks")
	TEST_ASSERT(findtext(storage, "unchanged ? query_change_rank.NextRow() : query_change_rank.affected == 1"), "Both an unchanged valid assignment and a conditional update must have a confirmed result")
	TEST_ASSERT(findtext(storage, "VALUES (:new_rank, :flags, :exclude_flags, :can_edit_flags)"), "New SQL ranks must store the checked masks instead of different default permissions")

/datum/unit_test/admin_permission_target_keeps_identity/Run()
	var/target_key = "unitpermissiontarget"
	var/datum/admins/target = allocate(/datum/admins, null, null, FALSE, FALSE, TRUE)
	var/datum/admin_rank/target_rank = allocate(/datum/admin_rank, "unit target rank", R_ADMIN)
	target.target = target_key
	target.rank = target_rank
	var/list/active = list()
	active[target_key] = target
	var/list/inactive = list()
	TEST_ASSERT(admin_permission_target_current(target_key, target, target_rank, active, inactive), "The current active target remains valid")
	TEST_ASSERT(!admin_permission_target_current(target_key, null, null, active, inactive), "An add or management action cannot ignore an existing holder")
	active.Cut()
	inactive[target_key] = target
	TEST_ASSERT(admin_permission_target_current(target_key, target, target_rank, active, inactive), "A deadmined holder is still the same registered target")
	var/datum/admins/replacement = allocate(/datum/admins, null, null, FALSE, FALSE, TRUE)
	replacement.target = target_key
	replacement.rank = target_rank
	active[target_key] = replacement
	TEST_ASSERT(!admin_permission_target_current(target_key, target, target_rank, active, inactive), "Conflicting or replacement holders invalidate an old dialog")
	inactive.Cut()
	TEST_ASSERT(!admin_permission_target_current(target_key, target, target_rank, active, inactive), "A replacement invalidates the previous holder even with the same rank")
	active[target_key] = target
	target.rank = allocate(/datum/admin_rank, "unit replacement rank", R_ADMIN)
	TEST_ASSERT(!admin_permission_target_current(target_key, target, target_rank, active, inactive), "A changed target rank invalidates the old dialog")
	TEST_ASSERT(admin_permission_target_current(target_key, target, target_rank, active, inactive, check_rank = FALSE), "An accepted removal must still recognize its original holder after a rank change")
	active[target_key] = replacement
	TEST_ASSERT(!admin_permission_target_current(target_key, target, target_rank, active, inactive, check_rank = FALSE), "An accepted removal must never remove a replacement holder")
	active.Cut()
	TEST_ASSERT(!admin_permission_target_current(target_key, target, target_rank, active, inactive), "A removed holder cannot be edited through an old dialog")
	TEST_ASSERT(admin_permission_target_current(target_key, null, null, active, inactive), "A genuinely new key remains available for adding an admin")
	TEST_ASSERT(!admin_permission_target_current("", null, null, active, inactive), "An empty key cannot create a holder")

/datum/unit_test/admin_permission_target_rechecks_hierarchy/Run()
	var/source = read_source_file("code/modules/admin/permissionedit.dm")
	var/guard = _extract_proc_body(source, "/datum/admins/proc/can_edit_admin_target(", "\n/datum/")
	TEST_ASSERT(findtext(guard, "!admin_permission_target_current(admin_ckey, D, expected_rank)") && findtext(guard, "!check_if_greater_rights_than_holder(D)"), "The action guard requires current target identity and hierarchy")
	TEST_ASSERT(findtext(guard, "CONFIG_GET(flag/protect_legacy_admins)") && findtext(guard, "CONFIG_GET(flag/protect_legacy_ranks)"), "Target validation must preserve legacy protections")
	for(var/proc_name in list("change_admin_rank", "remove_admin"))
		var/body = _extract_proc_body(source, "/datum/admins/proc/[proc_name](", "\n/datum/")
		var/resolved = findtext(body, "D = GLOB.admin_datums\[admin_ckey\]")
		var/target_check = findtext(body, "!can_edit_admin_target(", resolved)
		var/dialogue = findtext(body, proc_name == "remove_admin" ? "tgui_alert(" : "var/new_rank = tgui_input_list(")
		var/recheck = findtext(body, "!can_edit_admin_target(", dialogue)
		var/effect = findtext(body, proc_name == "remove_admin" ? "run_admin_permission_change(" : "R = rank_names\[new_rank\]", dialogue)
		TEST_ASSERT(resolved && target_check > resolved && dialogue > target_check && recheck > dialogue && effect > recheck, "[proc_name] must resolve the real holder and revalidate the target after input")
	var/flags = _extract_proc_body(source, "/datum/admins/proc/change_admin_flags(", "\n/datum/")
	for(var/prompt in list("var/new_flags = input_bitfield(", "var/new_exclude_flags = input_bitfield(", "var/new_can_edit_flags = input_bitfield("))
		var/dialogue = findtext(flags, prompt)
		var/recheck = findtext(flags, "!can_edit_admin_target(", dialogue)
		var/effect = findtext(flags, prompt == "var/new_can_edit_flags = input_bitfield(" ? "run_admin_permission_change(" : "\n\tvar/", dialogue + 1)
		TEST_ASSERT(dialogue && recheck > dialogue && effect > recheck, "Each bitfield dialog must recheck the current target before proceeding")
	var/add = _extract_proc_body(source, "/datum/admins/proc/add_admin(", "\n/")
	TEST_ASSERT(findtext(add, "!can_edit_admin_target(., existing_admin, expected_rank, use_db, \"rank\")"), "A supplied key must not bypass checks against an existing holder")

/datum/unit_test/admin_permission_flags_use_current_edit_mask/Run()
	var/datum/admin_rank/editor = allocate(/datum/admin_rank, "unit flags editor", R_PERMISSIONS | R_ADMIN, 0, R_BAN | R_DEBUG)
	var/datum/admin_rank/target = allocate(/datum/admin_rank, "unit flags target", R_ADMIN | R_DEBUG, R_DEBUG, R_ADMIN)
	TEST_ASSERT(admin_permission_flags_allowed(editor, target, target.include_rights | R_BAN, target.exclude_rights, target.can_edit_rights), "A currently editable flag can be added")
	TEST_ASSERT(admin_permission_flags_allowed(editor, target, target.include_rights, 0, target.can_edit_rights), "A currently editable exclude flag can be removed")
	editor.can_edit_rights = R_BAN
	TEST_ASSERT(!admin_permission_flags_allowed(editor, target, target.include_rights, 0, target.can_edit_rights), "A previously editable exclude flag becomes locked when the editor's mask shrinks")
	TEST_ASSERT(!admin_permission_flags_allowed(editor, target, target.include_rights | R_BAN, target.exclude_rights, target.can_edit_rights | R_DEBUG), "A stale form cannot grant newly locked edit rights")
	TEST_ASSERT(!admin_permission_flags_allowed(editor, target, 0, target.exclude_rights, target.can_edit_rights), "Existing locked include flags cannot be removed")
	TEST_ASSERT(admin_permission_flags_allowed(editor, target, target.include_rights, target.exclude_rights, target.can_edit_rights), "Locked fields may be preserved unchanged")
	editor.can_edit_rights = R_EVERYTHING
	TEST_ASSERT(admin_permission_flags_allowed(editor, target, 0, 0, 0), "Clearing every flag is allowed by the domain check for a fully authorized editor")

/datum/unit_test/admin_permission_flags_preserve_checked_masks/Run()
	var/source = read_source_file("code/modules/admin/permissionedit.dm")
	var/body = _extract_proc_body(source, "/datum/admins/proc/change_admin_flags_locked(", "\n/datum/")
	body = _extract_proc_body(source, "/datum/admins/proc/change_admin_flags(", "\n/datum/") + body
	var/dialogue = findtext(body, "var/new_can_edit_flags = input_bitfield(")
	var/checked = findtext(body, "!admin_permission_flags_allowed(rank, expected_rank, new_flags, new_exclude_flags, new_can_edit_flags)", dialogue)
	var/write = findtext(body, "var/datum/db_query/query_change_rank_flags =")
	var/result = findtext(body, "query_change_rank_flags.affected == 1", write)
	var/applied = findtext(body, "var/list/applied_ranks = apply_committed_admin_flags(", result)
	var/audit = findtext(body, "query_change_rank_flags_log.warn_execute()", applied)
	TEST_ASSERT(dialogue && checked > dialogue && write > checked && result > write && applied > result && audit > applied, "Flag changes must authorize before SQL and reconcile the accepted change before the audit query can wait")
	var/completion = copytext(body, result, findtext(body, "\n\telse\n", result))
	TEST_ASSERT(!findtext(completion, "can_edit_admin_target(") && !findtext(completion, "admin_permission_flags_allowed("), "A committed flag change must finish after its editor disconnects or loses permissions")
	TEST_ASSERT(findtext(body, "AND flags = :old_flags AND exclude_flags = :old_exclude_flags AND can_edit_flags = :old_can_edit_flags"), "The SQL write must reject a changed stored rank")
	TEST_ASSERT(findtext(body, "query_change_rank_flags.affected == 1"), "A rejected conditional update must not change live permissions")
	var/apply_body = _extract_proc_body(source, "/proc/apply_committed_admin_flags(", "\n/datum/")
	TEST_ASSERT(!findtext(apply_body, "new_flags &=") && findtext(apply_body, "R.include_rights = new_flags"), "Computing effective rights must preserve the checked include mask")
	TEST_ASSERT(findtext(completion, "var/client/C = A.owner") && !findtext(completion, "GLOB.directory"), "Refreshing changed verbs must not reactivate a deadmined holder")
	var/zero_guard = findtext(body, "if(!new_flags)")
	TEST_ASSERT(zero_guard && zero_guard < write, "A permanent zero mask must not silently reload as legacy default rights")
	var/local_mask = findtext(body, "new_rank.include_rights = new_flags")
	var/local_apply = findtext(body, "D.rank = new_rank")
	TEST_ASSERT(local_mask && local_apply > local_mask && findtext(body, "new_rank.rights = new_flags & ~new_exclude_flags"), "A temporary zero mask must be applied explicitly before associating the replacement rank")

/datum/unit_test/committed_admin_flags_preserve_newer_changes/Run()
	var/old_flags = R_ADMIN | R_BAN
	var/datum/admin_rank/changed = allocate(/datum/admin_rank, "unit committed rank", R_DEBUG)
	var/datum/admin_rank/current = allocate(/datum/admin_rank, "unit committed rank", old_flags, 0, R_BAN)
	var/datum/admin_rank/renamed = allocate(/datum/admin_rank, "unit renamed rank", old_flags, 0, R_BAN)
	var/new_flags = R_ADMIN | R_SERVER
	// No client or editor is required to reconcile a write that SQL already accepted.
	var/list/applied = apply_committed_admin_flags(list(changed, current, renamed), "unit committed rank", old_flags, 0, R_BAN, new_flags, R_SERVER, R_ADMIN)
	TEST_ASSERT_EQUAL(applied.len, 1, "A changed sibling must not prevent reconciling the unchanged rank")
	TEST_ASSERT(current in applied, "Only the unchanged original rank is updated")
	TEST_ASSERT_EQUAL(current.rights, R_ADMIN, "A committed revocation takes effect without an editor session")
	TEST_ASSERT_EQUAL(current.include_rights, new_flags, "Included rights retain the checked mask")
	TEST_ASSERT_EQUAL(current.exclude_rights, R_SERVER, "Excluded rights are applied separately")
	TEST_ASSERT_EQUAL(current.can_edit_rights, R_ADMIN, "Delegated permissions also follow the accepted write")
	TEST_ASSERT_EQUAL(changed.rights, R_DEBUG, "A newer local change cannot be overwritten")
	TEST_ASSERT_EQUAL(renamed.rights, old_flags, "A renamed rank cannot inherit an older write")
	applied = apply_committed_admin_flags(list(current), "unit committed rank", old_flags, 0, R_BAN, new_flags, R_SERVER, R_ADMIN)
	TEST_ASSERT_EQUAL(applied.len, 0, "Repeating an old completion cannot apply its stale snapshot again")

/datum/unit_test/admin_rank_deletion_checks_permissions_and_holders/Run()
	var/datum/admin_rank/editor = allocate(/datum/admin_rank, "unit deletion editor", R_PERMISSIONS | R_DBRANKS, 0, R_ADMIN)
	TEST_ASSERT(admin_can_delete_rank(editor, R_ADMIN, 0, 0), "An editor can delete an unused rank within its edit mask")
	TEST_ASSERT(!admin_can_delete_rank(editor, R_ADMIN | R_DEBUG, 0, 0), "A non-editable active flag must prevent rank deletion")
	TEST_ASSERT(!admin_can_delete_rank(editor, R_ADMIN, 0, R_DEBUG), "A non-editable delegation flag must also prevent deletion")
	TEST_ASSERT(!admin_can_delete_rank(editor, 0, 0, 0), "Legacy SQL zero flags have default rights and are not an empty rank")
	var/datum/admin_rank/target_rank = allocate(/datum/admin_rank, "Unit Delete Rank", R_ADMIN)
	var/datum/admins/holder = allocate(/datum/admins, null, null, FALSE, FALSE, TRUE)
	holder.rank = target_rank
	var/list/holders = list()
	holders["unitdeletiontarget"] = holder
	TEST_ASSERT(!admin_rank_unused_locally("Unit Delete Rank", holders, list()), "A temporary holder prevents deletion even if no SQL assignment exists")
	holder.deadmined = TRUE
	TEST_ASSERT(!admin_rank_unused_locally("Unit Delete Rank", holders, list()), "A deadmined holder still holds the rank")
	TEST_ASSERT(!admin_rank_unused_locally("unit delete rank", list(), list(target_rank)), "Protected ranks are matched by name rather than comparing a string to datums")
	TEST_ASSERT(admin_rank_unused_locally("Unit Delete Rank", list(), list()), "An unused unprotected rank remains removable")

/datum/unit_test/admin_rank_deletion_is_conditional/Run()
	var/source = read_source_file("code/modules/admin/permissionedit.dm")
	var/body = _extract_proc_body(source, "/datum/admins/proc/remove_rank(", "\n/datum/")
	var/dialogue = findtext(body, "tgui_alert(")
	var/lock = findtext(body, "run_admin_permission_change(null,", dialogue)
	TEST_ASSERT(dialogue && lock > dialogue && findtext(body, "list(admin_rank)"), "Rank deletion must take the assignment lock after its dialog")
	body = _extract_proc_body(source, "/datum/admins/proc/remove_rank_locked(", "\n/datum/")
	var/checked = findtext(body, "!can_remove_rank(admin_rank, flags, exclude_flags, can_edit_flags)")
	var/write = findtext(body, "DELETE r FROM", checked)
	TEST_ASSERT(checked && write > checked, "Deletion must recheck permissions, protection and holders under the assignment lock")
	TEST_ASSERT(findtext(body, "LEFT JOIN") && findtext(body, "a.ckey IS NULL"), "The DELETE statement must test current SQL assignments rather than an earlier SELECT")
	TEST_ASSERT(findtext(body, "AND r.flags = :flags AND r.exclude_flags = :exclude_flags AND r.can_edit_flags = :can_edit_flags"), "The DELETE must reject a changed stored rank")
	var/result = findtext(body, "query_remove_rank.affected == 1")
	var/refusal = findtext(body, "if(!removed)", result)
	var/cleanup = findtext(body, "GLOB.admin_ranks -= R")
	TEST_ASSERT(result > write && refusal > result && cleanup > refusal, "Only a confirmed deletion may remove the unused local cache")
	var/guard = _extract_proc_body(source, "/datum/admins/proc/can_remove_rank(", "\n/datum/")
	var/local_guard = _extract_proc_body(source, "/proc/admin_rank_deletion_current(", "\n/datum/")
	TEST_ASSERT(findtext(guard, "!admin_can_delete_rank(") && findtext(guard, "return admin_rank_deletion_current(") && findtext(local_guard, "!admin_rank_unused_locally("), "Deletion requires both permission and live-holder invariants")
	var/cleanup_guard = findtext(body, "if(admin_rank_deletion_current(", refusal)
	TEST_ASSERT(cleanup_guard > refusal && cleanup > cleanup_guard, "Accepted deletion must clean its cache even after its editor disconnects")

/datum/unit_test/admin_database_targets_obey_hierarchy/Run()
	var/datum/admin_rank/editor = allocate(/datum/admin_rank, "unit stored target editor", R_PERMISSIONS | R_DBRANKS | R_ADMIN)
	var/list/stored = list("exists" = TRUE, "rank" = "unit stored target", "rank_exists" = TRUE, "flags" = R_ADMIN, "exclude_flags" = 0)
	var/list/local_ranks = list()
	TEST_ASSERT(admin_can_manage_db_target(editor, stored, FALSE, local_ranks), "A subordinate SQL target remains editable without a live holder")
	stored["flags"] = editor.rights
	TEST_ASSERT(!admin_can_manage_db_target(editor, stored, FALSE, local_ranks), "An equal SQL rank must receive the same hierarchy protection as an equal live holder")
	TEST_ASSERT(admin_can_manage_db_target(editor, stored, TRUE, local_ranks), "The existing self-edit exception is preserved")
	stored["flags"] |= R_DEBUG
	TEST_ASSERT(!admin_can_manage_db_target(editor, stored, FALSE, local_ranks), "An absent holder cannot hide a stronger SQL rank")
	stored["exclude_flags"] = R_DEBUG | R_DBRANKS
	TEST_ASSERT(admin_can_manage_db_target(editor, stored, FALSE, local_ranks), "Stored excluded flags do not count as effective rights")
	stored["flags"] = 0
	stored["exclude_flags"] = 0
	editor.rights = R_DEFAULT
	TEST_ASSERT(!admin_can_manage_db_target(editor, stored, FALSE, local_ranks), "SQL zero flags must use the loader's default rights rather than imply no permissions")
	editor.rights = R_EVERYTHING
	TEST_ASSERT(admin_can_manage_db_target(editor, stored, FALSE, local_ranks), "The existing full-rights hierarchy exception is preserved")
	stored["flags"] = "invalid"
	TEST_ASSERT(!admin_can_manage_db_target(editor, stored, FALSE, local_ranks), "An unreadable mask must not be accepted even by a full-rights editor")
	stored["rank_exists"] = FALSE
	TEST_ASSERT(admin_can_manage_db_target(editor, stored, FALSE, local_ranks), "Management can still repair an assignment whose rank does not exist")
	var/datum/admin_rank/override_rank = allocate(/datum/admin_rank, "Unit Stored Target", R_EVERYTHING)
	local_ranks += override_rank
	editor.rights = R_PERMISSIONS | R_DBRANKS | R_ADMIN
	TEST_ASSERT(!admin_can_manage_db_target(editor, stored, FALSE, local_ranks), "A text-rank override must protect a target even without a SQL rank row")
	override_rank.rights = editor.rights
	TEST_ASSERT(!admin_can_manage_db_target(editor, stored, FALSE, local_ranks), "An equal text-rank override must also preserve strict hierarchy")
	override_rank.rights = R_EVERYTHING
	editor.rights = R_EVERYTHING
	TEST_ASSERT(admin_can_manage_db_target(editor, stored, FALSE, local_ranks), "Full rights retain the local-override hierarchy exception")
	editor.rights = R_PERMISSIONS | R_DBRANKS | R_ADMIN
	override_rank.name = "Unit Stored Target "
	stored["rank_exists"] = TRUE
	stored["flags"] = R_ADMIN
	TEST_ASSERT(!admin_can_manage_db_target(editor, stored, FALSE, local_ranks), "Lower SQL flags cannot conceal a stronger local override or its case/space alias")
	TEST_ASSERT(admin_can_manage_db_target(editor, stored, TRUE, local_ranks), "Self-edit remains valid for text-rank overrides")
	override_rank.rights = R_ADMIN
	TEST_ASSERT(admin_can_manage_db_target(editor, stored, FALSE, local_ranks), "An editable local override and SQL rank remain manageable")
	stored["rank"] = null
	TEST_ASSERT(!admin_can_manage_db_target(editor, stored, FALSE, local_ranks), "A malformed assignment name must stop management")
	stored["rank"] = ""
	stored["rank_exists"] = FALSE
	TEST_ASSERT(admin_can_manage_db_target(editor, stored, FALSE, local_ranks), "An empty dangling rank name must remain repairable")
	stored["rank_exists"] = TRUE
	stored["flags"] = R_EVERYTHING
	TEST_ASSERT(!admin_can_manage_db_target(editor, stored, FALSE, local_ranks), "An existing empty-name SQL rank must retain its hierarchy protection")
	stored["exists"] = FALSE
	TEST_ASSERT(!admin_can_manage_db_target(editor, stored, FALSE, local_ranks) && !admin_can_manage_db_target(editor, null, FALSE, local_ranks), "Missing assignments and failed reads are not permissionless targets")

/datum/unit_test/admin_database_target_writes_check_snapshot/Run()
	var/source = read_source_file("code/modules/admin/permissionedit.dm")
	var/removal = _extract_proc_body(source, "/datum/admins/proc/remove_admin_locked(", "\n/datum/")
	removal = _extract_proc_body(source, "/datum/admins/proc/remove_admin(", "\n/datum/") + removal
	var/dialogue = findtext(removal, "tgui_alert(")
	var/checked = findtext(removal, "!admin_can_manage_db_target(rank, stored, D == src)", dialogue)
	var/write = findtext(removal, "DELETE a FROM", checked)
	TEST_ASSERT(dialogue && checked > dialogue && write > checked, "Removal must recheck the stored hierarchy after confirmation and before writing")
	TEST_ASSERT(findtext(removal, "a.`rank` = :old_rank") && findtext(removal, "r.`rank` IS NULL") && findtext(removal, "r.flags = :flags AND r.exclude_flags = :exclude_flags AND r.can_edit_flags = :can_edit_flags"), "Removal must reject a changed assignment, changed rank masks or newly repaired rank")
	var/storage = _extract_proc_body(source, "/datum/admins/proc/persist_admin_rank(", "\n/datum/")
	var/read = findtext(storage, "stored = read_admin_db_target(admin_ckey)")
	var/authorize = findtext(storage, "!admin_can_manage_db_target(rank, stored, D == src)", read)
	var/new_rank = findtext(storage, "query_rank_in_db =", authorize)
	TEST_ASSERT(read && authorize > read && new_rank > authorize, "A stored target must be authorized before preparing its replacement rank")
	TEST_ASSERT(findtext(storage, "if(!stored || !can_edit_admin_target("), "A read error must stop assignment instead of falling through to creation")
	var/old_masks = "AND old_r.flags = :old_flags AND old_r.exclude_flags = :old_exclude_flags AND old_r.can_edit_flags = :old_can_edit_flags"
	var/first_condition = findtext(storage, old_masks)
	TEST_ASSERT(first_condition && findtext(storage, old_masks, first_condition + 1), "Both repeated assignment and UPDATE must check all old SQL masks")

/datum/unit_test/admin_removal_commits_before_live_changes/Run()
	var/source = read_source_file("code/modules/admin/permissionedit.dm")
	var/body = _extract_proc_body(source, "/datum/admins/proc/remove_admin_locked(", "\n/datum/")
	var/write = findtext(body, "query_remove_admin.warn_execute()")
	var/result = findtext(body, "query_remove_admin.affected == 1", write)
	var/refusal = findtext(body, "if(!removed)", result)
	var/recheck = findtext(body, "admin_permission_target_current(admin_ckey, D, expected_rank, check_rank = !use_db)", refusal)
	var/remove_live = findtext(body, "GLOB.admin_datums -= admin_ckey")
	var/disassociate = findtext(body, "D.disassociate()")
	TEST_ASSERT(write && result > write && refusal > result && recheck > refusal && remove_live > recheck && disassociate > remove_live, "Only an accepted SQL removal may revoke the original holder, regardless of its changed rank")
	var/completion = copytext(body, result, remove_live)
	TEST_ASSERT(!findtext(completion, "can_edit_admin_target(") && !findtext(completion, "admin_can_manage_db_target("), "An accepted removal must revoke the original holder even if its editor disconnects")
	var/actor = findtext(body, "var/editor_address = owner.address")
	TEST_ASSERT(actor && actor < write && !findtext(body, "usr.client.address"), "Self-removal and disconnected editors must use the actor saved before waiting")
	TEST_ASSERT(findtext(body, "if(!logged)") && findtext(body, "database audit insert for removal"), "A separate audit failure must leave a local record of the accepted removal")
	var/audit = findtext(body, "query_add_rank_log.warn_execute()", disassociate)
	TEST_ASSERT(audit > disassociate && !findtext(copytext(body, recheck, audit), "if(!admin_permission_target_current"), "Replacing the live holder must not skip auditing a committed DELETE")

/datum/unit_test/admin_permissions_panel_rechecks_session/Run()
	var/source = read_source_file("code/modules/admin/permissionedit.dm")
	var/body = _extract_proc_body(source, "/datum/admins/proc/edit_admin_permissions(", "\n/datum/")
	var/editor = findtext(body, "var/client/editor = owner")
	var/entry_guard = findtext(body, "if(!can_edit_permissions())")
	TEST_ASSERT(editor && entry_guard && entry_guard < editor, "The panel must capture its authorized original client before any SQL wait")
	for(var/query_name in list("query_count_admin_logs", "query_search_admin_logs", "query_check_admin_errors", "query_check_unused_rank"))
		var/refusal = "if(![query_name].warn_execute() || !can_edit_permissions() || owner != editor)\n\t\t\tqdel([query_name])\n\t\t\treturn"
		TEST_ASSERT(findtext(body, refusal), "[query_name] must release its query and stop when the initiating session or current rights have changed")
	var/final_guard = findtext(body, "if(QDELETED(usr) || !can_edit_permissions() || owner != editor)\n\t\treturn")
	var/delivery = findtext(body, "usr << browse(")
	TEST_ASSERT(final_guard && delivery > final_guard, "Only the original client with current permission may receive the completed panel")

/datum/unit_test/admin_reload_rejects_advanced_proccall/Run()
	var/source = read_source_file("code/modules/admin/admin_ranks.dm")
	var/body = _extract_proc_body(source, "/proc/load_admins(", "\n/proc/")
	var/guard = findtext(body, "if(IsAdminAdvancedProcCall())")
	var/first_mutation = findtext(body, "GLOB.admin_datums.Cut()")
	TEST_ASSERT(guard && first_mutation > guard, "An advanced ProcCall must be rejected before admin registries are cleared")

/datum/unit_test/admin_addition_defers_database_assignment/Run()
	var/source = read_source_file("code/modules/admin/permissionedit.dm")
	var/add = _extract_proc_body(source, "/datum/admins/proc/add_admin(", "\n/datum/")
	TEST_ASSERT(findtext(add, "SELECT 1 FROM") && findtext(add, "!can_edit_admin_target("), "Choosing a new key must still reject an existing stored or live target")
	TEST_ASSERT(!findtext(add, "INSERT INTO") && !findtextEx(add, "NEW ADMIN"), "Choosing or cancelling a rank must not create a placeholder staff assignment")
	var/storage = _extract_proc_body(source, "/datum/admins/proc/persist_admin_rank(", "\n/datum/")
	TEST_ASSERT(!findtext(storage, "add_admin("), "Persisting a RAM-only target must not create an intermediate unchecked assignment")

/datum/unit_test/admin_addition_inserts_checked_rank/Run()
	var/source = read_source_file("code/modules/admin/permissionedit.dm")
	var/storage = _extract_proc_body(source, "/datum/admins/proc/persist_admin_rank(", "\n/datum/")
	var/insertion = findtext(storage, "INSERT INTO \[format_table_name(\"admin\")\] (ckey, `rank`)")
	var/selected = findtext(storage, "SELECT :admin_ckey, r.`rank`", insertion)
	var/masks = findtext(storage, "AND r.flags = :flags AND r.exclude_flags = :exclude_flags AND r.can_edit_flags = :can_edit_flags", selected)
	var/absence = findtext(storage, "AND NOT EXISTS (SELECT 1 FROM", masks)
	var/execute = findtext(storage, "query_change_rank.warn_execute()", absence)
	TEST_ASSERT(insertion && selected > insertion && masks > selected && absence > masks && execute > absence, "A new assignment must atomically choose the checked SQL rank and require an unused key")
	var/result = findtext(storage, "unchanged ? query_change_rank.NextRow() : query_change_rank.affected == 1", execute)
	var/refusal = findtext(storage, "if(!changed)", result)
	var/audit = findtext(storage, "var/log_operation = admin_exists ? \"change admin rank\" : \"add admin\"", refusal)
	TEST_ASSERT(result > execute && refusal > result && audit > refusal, "Only one accepted assignment may be reported and audited as a new admin")

/datum/unit_test/admin_action_continuation_keeps_session/Run()
	var/source = read_source_file("code/modules/admin/holder2.dm")
	var/body = _extract_proc_body(source, "/datum/admins/proc/can_continue_admin_action(", "\n/datum/")
	TEST_ASSERT_NOTNULL(body, "The suspended-action authorization helper must be readable")
	for(var/condition in list("QDELETED(src)", "QDELETED(rank)", "!action_client", "owner != action_client", "usr?.client != action_client", "action_client.holder != src"))
		TEST_ASSERT(findtext(body, condition), "A suspended action must reject a changed or missing session: [condition]")
	TEST_ASSERT(findtext(body, "return check_rights_for(action_client, rights_required)"), "The action must use the initiating client's current permission flags")

/datum/admins/unit_test_permission_lock
	var/list/lock_events = list()

/datum/admins/unit_test_permission_lock/can_edit_permissions(use_db = FALSE)
	return TRUE

/datum/admins/unit_test_permission_lock/proc/inner_change()
	lock_events += "inner"
	return TRUE

/datum/admins/unit_test_permission_lock/proc/outer_change()
	lock_events += "outer"
	var/overlapped = run_admin_permission_change("unitlocktarget", CALLBACK(src, PROC_REF(inner_change)))
	lock_events += overlapped ? "overlapped" : "blocked"
	lock_events += "completed"
	return TRUE

/datum/admins/unit_test_permission_lock/proc/failing_change()
	throw EXCEPTION("unit-test permission change failure")

/datum/unit_test/admin_permission_changes_are_serialized/Run()
	var/datum/admins/unit_test_permission_lock/editor = allocate(/datum/admins/unit_test_permission_lock, null, null, FALSE, FALSE, TRUE)
	TEST_ASSERT(editor.run_admin_permission_change("unitlocktarget", CALLBACK(editor, TYPE_PROC_REF(/datum/admins/unit_test_permission_lock, outer_change))), "The first target change must complete")
	TEST_ASSERT_EQUAL(jointext(editor.lock_events, ","), "outer,blocked,completed", "A competing change cannot enter before the first operation finishes")
	TEST_ASSERT(editor.run_admin_permission_change("unitlocktarget", CALLBACK(editor, TYPE_PROC_REF(/datum/admins/unit_test_permission_lock, inner_change))), "The target lock must be released after normal completion")
	var/caught = FALSE
	try
		editor.run_admin_permission_change("unitlocktarget", CALLBACK(editor, TYPE_PROC_REF(/datum/admins/unit_test_permission_lock, failing_change)))
	catch
		caught = TRUE
	TEST_ASSERT(caught, "The operation's exception must propagate")
	TEST_ASSERT(editor.run_admin_permission_change("unitlocktarget", CALLBACK(editor, TYPE_PROC_REF(/datum/admins/unit_test_permission_lock, inner_change))), "An exception must not leave the target locked")
	var/source = read_source_file("code/modules/admin/permissionedit.dm")
	for(var/operation in list("change_admin_rank", "change_admin_flags", "remove_admin"))
		var/entry = _extract_proc_body(source, "/datum/admins/proc/[operation](", "\n/datum/")
		TEST_ASSERT(findtext(entry, "run_admin_permission_change(admin_ckey,") && findtext(entry, "PROC_REF([operation]_locked)"), "Every target mutation must use the same lock through SQL and live completion")
		var/locked = _extract_proc_body(source, "/datum/admins/proc/[operation]_locked(", "\n/datum/")
		TEST_ASSERT(!findtext(locked, "input(") && !findtext(locked, "alert(") && !findtext(locked, "input_bitfield(") && !findtext(locked, "tgui_input_"), "Операция под блокировкой изменения прав не должна открывать нативные, TGUI- или битовые диалоги")
		TEST_ASSERT(findtext(locked, "!can_edit_admin_target("), "The locked operation must revalidate the target snapshot after input")

/datum/admins/unit_test_permission_lock/proc/shared_rank_change()
	lock_events += "assignment"
	var/overlapped = run_admin_permission_change("unitlockother", CALLBACK(src, PROC_REF(inner_change)), list("UNIT SHARED RANK"))
	lock_events += overlapped ? "overlapped" : "blocked"
	var/independent = run_admin_permission_change("unitlockother", CALLBACK(src, PROC_REF(inner_change)), list("unit unrelated rank"))
	lock_events += independent ? "independent" : "blocked"
	return TRUE

/datum/unit_test/admin_permission_shared_ranks_are_serialized/Run()
	var/datum/admins/unit_test_permission_lock/editor = allocate(/datum/admins/unit_test_permission_lock, null, null, FALSE, FALSE, TRUE)
	TEST_ASSERT(editor.run_admin_permission_change("unitlocktarget", CALLBACK(editor, TYPE_PROC_REF(/datum/admins/unit_test_permission_lock, shared_rank_change)), list("unit shared rank")), "An assignment must hold its selected rank until live completion")
	TEST_ASSERT_EQUAL(jointext(editor.lock_events, ","), "assignment,blocked,inner,independent", "Changing the same rank through another holder must be blocked, while unrelated ranks remain editable")
	var/caught = FALSE
	try
		editor.run_admin_permission_change("unitlocktarget", CALLBACK(editor, TYPE_PROC_REF(/datum/admins/unit_test_permission_lock, failing_change)), list("unit shared rank"))
	catch
		caught = TRUE
	TEST_ASSERT(caught, "The shared-rank operation's exception must propagate")
	TEST_ASSERT(editor.run_admin_permission_change("unitlockother", CALLBACK(editor, TYPE_PROC_REF(/datum/admins/unit_test_permission_lock, inner_change)), list("unit shared rank")), "An exception must release shared-rank locks for other holders")
	var/source = read_source_file("code/modules/admin/permissionedit.dm")
	var/assignment = _extract_proc_body(source, "/datum/admins/proc/change_admin_rank(", "\n/datum/")
	var/flags = _extract_proc_body(source, "/datum/admins/proc/change_admin_flags(", "\n/datum/")
	TEST_ASSERT(findtext(assignment, "list(expected_rank?.name, new_rank)") && findtext(flags, "list(expected_rank.name)"), "Rank assignment and mask edits must acquire the same shared-rank lock")

/datum/unit_test/admin_rank_creation_remains_recoverable/Run()
	var/source = read_source_file("code/modules/admin/permissionedit.dm")
	var/storage = _extract_proc_body(source, "/datum/admins/proc/persist_admin_rank(", "\n/datum/")
	var/insert = findtext(storage, "query_add_rank.warn_execute()")
	var/register = findtext(storage, "GLOB.admin_ranks |= R", insert)
	var/audit = findtext(storage, "query_add_rank_log.warn_execute()", register)
	var/assignment = findtext(storage, "query_change_rank.warn_execute()", audit)
	TEST_ASSERT(insert && register > insert && audit > register && assignment > audit, "A saved rank must become selectable before either audit or assignment can fail")
	var/resume = findtext(storage, "var/matches_rank = query_rank_in_db.item\[1\] == new_rank && admin_rank_matches_permissions(")
	TEST_ASSERT(resume && resume < insert, "Resuming an existing SQL rank must verify its name and all masks")
	var/locked_assignment = _extract_proc_body(source, "/datum/admins/proc/change_admin_rank_locked(", "\n/datum/")
	TEST_ASSERT(findtext(locked_assignment, "if(creating_rank && !(R in GLOB.admin_ranks))"), "Failed assignment must preserve a rank that SQL already accepted and registered")

/datum/unit_test/round_control_dialogs_recheck_permissions/Run()
	// legacy выбирает маршрут Topic, а не нативный диалог: оба обработчика используют TGUI.
	for(var/legacy in list(TRUE, FALSE))
		var/source = read_source_file(legacy ? "code/modules/admin/topic.dm" : "code/modules/admin/check_antagonists.dm")
		var/handler = _extract_proc_body(source, legacy ? "/datum/admins/Topic(" : "/datum/check_antagonists_ui/ui_act(", "\n/datum/")
		TEST_ASSERT(findtext(handler, legacy ? "var/client/action_client = owner" : "var/client/action_client = usr.client"), "Every handler must capture the initiating client before prompting")
		if(!legacy)
			TEST_ASSERT(findtext(handler, "var/datum/admins/action_holder = action_client.holder"), "The tgui action must also retain the original holder")
		var/guard_prefix = legacy ? "!can_continue_admin_action" : "!action_holder?.can_continue_admin_action"
		var/list/cases = list(
			list("edit_shuttle_time", "tgui_input_number(", "shuttle.setTimer(", "R_SERVER"),
			list("alter_midround_time_limit", "tgui_input_number(", "CONFIG_SET(number/midround_antag_time_check,", "R_ADMIN"),
			list("alter_midround_life_limit", "tgui_input_number(", "CONFIG_SET(number/midround_antag_life_check,", "R_ADMIN"),
			list("delay_round_end", "tgui_input_text(", "SSticker.set_round_end_delay(", "R_SERVER"),
			list("end_round", legacy ? "if(tgui_alert(usr, \"This will" : "if(tgui_alert(usr, \"Это завершит", legacy ? "if(tgui_alert(usr, \"Final Confirmation" : "if(tgui_alert(usr, \"Окончательное", "R_ADMIN"),
			list("end_round", legacy ? "if(tgui_alert(usr, \"Final Confirmation" : "if(tgui_alert(usr, \"Окончательное", "SSticker.force_ending =", "R_ADMIN"),
		)
		for(var/list/test_case in cases)
			var/action = test_case[1]
			var/header = legacy ? "\n\telse if(href_list\[\"[action]\"\])" : "\n\t\tif(\"[action]\")"
			var/branch = _extract_proc_body(handler, header, legacy ? "\n\telse if(" : "\n\t\tif(")
			TEST_ASSERT_NOTNULL(branch, "The [action] action must be readable")
			var/prompt = findtext(branch, test_case[2])
			var/recheck = findtext(branch, "[guard_prefix](action_client, [test_case[4]])", prompt)
			var/refusal = findtext(branch, "return", recheck)
			var/effect = findtext(branch, test_case[3], prompt)
			TEST_ASSERT(prompt && recheck > prompt && refusal > recheck && effect > refusal, "[action] must stop on revoked permissions before its next dialog or state change")

/datum/unit_test/round_control_dialogs_preserve_state/Run()
	for(var/legacy in list(TRUE, FALSE))
		var/source = read_source_file(legacy ? "code/modules/admin/topic.dm" : "code/modules/admin/check_antagonists.dm")
		var/shuttle_header = legacy ? "\n\telse if(href_list\[\"edit_shuttle_time\"\])" : "\n\t\tif(\"edit_shuttle_time\")"
		var/delay_header = legacy ? "\n\telse if(href_list\[\"delay_round_end\"\])" : "\n\t\tif(\"delay_round_end\")"
		var/next_branch = legacy ? "\n\telse if(" : "\n\t\tif("
		var/shuttle = _extract_proc_body(source, shuttle_header, next_branch)
		var/prompt = findtext(shuttle, "tgui_input_number(")
		var/recheck = findtext(shuttle, "SSshuttle.emergency != shuttle || shuttle.mode != shuttle_mode", prompt)
		var/effect = findtext(shuttle, "shuttle.setTimer(", recheck)
		TEST_ASSERT(prompt && recheck > prompt && effect > recheck && findtext(shuttle, "QDELETED(shuttle)", prompt), "An old shuttle dialog must not change another shuttle or a later phase")
		var/delay = _extract_proc_body(source, delay_header, next_branch)
		TEST_ASSERT(!findtext(delay, "SSticker.admin_delay_notice = input(") && !findtext(delay, "SSticker.admin_delay_notice = tgui_input_text("), "The prompt must store its unaccepted result locally")
		var/revision_snapshot = findtext(delay, "var/delay_revision = SSticker.delay_end_revision")
		var/state_check = findtext(delay, "!SSticker.round_end_delay_current(was_delayed, delay_revision)")
		var/delay_write = findtext(delay, "SSticker.set_round_end_delay(!was_delayed, delay_notice)")
		TEST_ASSERT(revision_snapshot && state_check > revision_snapshot && delay_write > state_check, "A stale delay dialog cannot write a reason or toggle newer round state")
	var/datum/controller/subsystem/ticker/ticker = allocate(/datum/controller/subsystem/ticker)
	var/was_delayed = ticker.delay_end
	var/revision = ticker.delay_end_revision
	TEST_ASSERT(ticker.round_end_delay_current(was_delayed, revision), "A dialog without intervening changes remains valid")
	ticker.set_round_end_delay(TRUE, "newer reason")
	ticker.set_round_end_delay(FALSE, null)
	TEST_ASSERT_EQUAL(ticker.delay_end, was_delayed, "The on/off cycle restores the original boolean")
	TEST_ASSERT(!ticker.round_end_delay_current(was_delayed, revision), "The old dialog must still be rejected after an on/off cycle")
	TEST_ASSERT(ticker.round_end_delay_current(ticker.delay_end, ticker.delay_end_revision), "A fresh dialog remains usable after the cycle")

/datum/unit_test/admin_transform_target_keeps_occupant/Run()
	var/mob/target = allocate(/mob)
	var/mob/other = allocate(/mob)
	var/list/expected = list("target" = target, "mind" = null, "client" = null, "ckey" = target.ckey, "has_mind" = FALSE, "has_client" = FALSE)
	TEST_ASSERT(admin_transform_target_current(target, expected), "An unchanged NPC remains a valid transformation target")
	TEST_ASSERT(!admin_transform_target_current(other, expected), "A different body cannot substitute for the original target")
	expected["ckey"] = "unitotheroccupant"
	TEST_ASSERT(!admin_transform_target_current(target, expected), "A changed target key invalidates the dialog")
	expected["ckey"] = target.ckey
	var/datum/mind/first_mind = allocate(/datum/mind)
	var/datum/mind/second_mind = allocate(/datum/mind)
	target.mind = first_mind
	expected["mind"] = first_mind
	expected["has_mind"] = TRUE
	TEST_ASSERT(admin_transform_target_current(target, expected), "The original occupant remains valid")
	target.mind = second_mind
	TEST_ASSERT(!admin_transform_target_current(target, expected), "A replacement mind must not inherit an old transformation dialog")
	target.mind = null
	TEST_ASSERT(!admin_transform_target_current(target, expected), "An occupant leaving invalidates the old target")
	expected["mind"] = null
	TEST_ASSERT(!admin_transform_target_current(target, expected), "A cleared reference must not turn a deleted original mind into an NPC snapshot")
	expected["has_mind"] = FALSE
	expected["has_client"] = TRUE
	TEST_ASSERT(!admin_transform_target_current(target, expected), "A cleared original client reference must reject a disconnected target")
	TEST_ASSERT(!admin_transform_target_current(null, expected) && !admin_transform_target_current(target, null), "Absent targets and snapshots must be rejected")

/datum/unit_test/simplemake_rechecks_actor_and_target/Run()
	var/source = read_source_file("code/modules/admin/topic.dm")
	var/body = _extract_proc_body(source, "\n\telse if(href_list\[\"simplemake\"\])", "\n\telse if(")
	var/snapshot = findtext(body, "var/list/transform_target = list(")
	var/confirmation = findtext(body, "switch(tgui_alert(")
	TEST_ASSERT(snapshot && confirmation > snapshot, "The transformation must capture the body and occupant before its first dialog")
	var/list/cases = list(
		list("switch(tgui_alert(", "var/posttransformoutfit"),
		list("posttransformoutfit = action_client.robust_dress_shop()", "log_admin("),
	)
	for(var/list/test_case in cases)
		var/prompt = findtext(body, test_case[1])
		var/guard = findtext(body, "!can_continue_admin_action(action_client, R_SPAWN) || !admin_transform_target_current(M, transform_target)", prompt)
		var/refusal = findtext(body, "return", guard)
		var/effect = findtext(body, test_case[2], prompt)
		TEST_ASSERT(prompt && guard > prompt && refusal > guard && effect > refusal, "Every transformation prompt must recheck current spawn permission and the original occupant")
	var/transform = findtext(body, "var/mob/living/carbon/human/newmob = M.change_mob_type(")
	var/live_result = findtext(body, "!QDELETED(newmob)", transform)
	var/equipment_guard = findtext(body, "owner == action_client && action_client.holder == src && check_rights_for(action_client, R_SPAWN)", live_result)
	var/equip = findtext(body, "newmob.equipOutfit(", equipment_guard)
	TEST_ASSERT(transform && live_result > transform && equipment_guard > live_result && equip > equipment_guard, "Equipping after a possibly suspended self-transformation must recheck the original holder and client without relying on the old usr body")

/datum/unit_test/admin_permission_assets_use_client/Run()
	var/source = read_source_file("code/modules/admin/permissionedit.dm")
	var/body = _extract_proc_body(source, "/datum/admins/proc/edit_rights_topic(", "\n/datum/")
	TEST_ASSERT(findtext(body, "permissions_assets.send(owner)") && !findtext(body, "permissions_assets.send(src)"), "The permission editor must send assets to its client rather than pass an admin datum to the transport")

/datum/unit_test/mentor_unfollow_uses_client_context/Run()
	var/source = read_source_file("modular_citadel/code/modules/mentor/follow.dm")
	var/body = _extract_proc_body(source, "/client/proc/mentor_unfollow(", "\n/client/")
	TEST_ASSERT(findtext(body, "mob?.reset_perspective()") && !findtext(body, "usr.reset_perspective()"), "Unfollowing during staff disassociation must reset the receiving client's view even when a different actor or no usr initiated it")
	TEST_ASSERT(findtext(body, "key_name(src)") && !findtext(body, "key_name(usr)"), "The unfollow audit must identify the client whose follow state is removed")
	TEST_ASSERT(findtext(body, "mentor_datum.set_following(null)"), "The original follow-state cleanup must remain in place")

/datum/unit_test/admin_kick_rechecks_session_and_target/Run()
	var/source = read_source_file("code/modules/admin/topic.dm")
	var/body = _extract_proc_body(source, "\n\telse if(href_list\[\"boot2\"\])", "\n\telse if(")
	var/snapshot = findtext(body, "var/client/target_client = M.client")
	var/prompt = findtext(body, "if(tgui_alert(usr,")
	var/guard = findtext(body, "!can_continue_admin_action(action_client, R_ADMIN) || QDELETED(M) || !target_client || M.client != target_client", prompt)
	var/refusal = findtext(body, "return", guard)
	var/hierarchy = findtext(body, "!check_if_greater_rights_than(target_client)", refusal)
	var/notice = findtext(body, "to_chat(M,", hierarchy)
	var/disconnect = findtext(body, "qdel(target_client)", notice)
	TEST_ASSERT(snapshot && prompt > snapshot && guard > prompt && refusal > guard && hierarchy > refusal && notice > hierarchy && disconnect > notice, "A kick confirmation must retain the original client and recheck the actor and target's current hierarchy before notification or disconnect")
	TEST_ASSERT(!findtext(body, "qdel(M.client)"), "A replacement body occupant cannot inherit a pending kick")

/datum/unit_test/server_debug_dialogs_recheck_session/Run()
	var/source = read_source_file("code/modules/admin/verbs/fps.dm")
	var/body = _extract_proc_body(source, "/client/proc/set_server_fps(")
	var/snapshot = findtext(body, "var/datum/admins/action_holder = holder")
	var/prompt = findtext(body, "var/new_fps = round(tgui_input_number(")
	var/input_guard = findtext(body, "!action_holder?.can_continue_admin_action(src, R_DEBUG)", prompt)
	var/input_refusal = findtext(body, "return", input_guard)
	var/confirmation = findtext(body, "if(tgui_alert(src,", prompt)
	var/final_guard = findtext(body, "!action_holder?.can_continue_admin_action(src, R_DEBUG)", confirmation)
	var/final_refusal = findtext(body, "return", final_guard)
	var/audit_message = findtext(body, "var/msg =", confirmation)
	var/config_write = findtext(body, "CONFIG_SET(number/fps, new_fps)")
	var/world_write = findtext(body, "world.fps = new_fps")
	TEST_ASSERT(snapshot && prompt > snapshot && input_guard > prompt && input_refusal > input_guard && confirmation > input_refusal && final_guard > confirmation && final_refusal > final_guard && audit_message > final_refusal && config_write > audit_message && world_write > config_write, "Changing server FPS must keep the original debug session after input and confirmation before audit or mutation")
	source = read_source_file("code/modules/admin/verbs/reestablish_db_connection.dm")
	body = _extract_proc_body(source, "/client/proc/reestablish_db_connection(")
	snapshot = findtext(body, "var/datum/admins/action_holder = holder")
	confirmation = findtext(body, "var/reconnect = tgui_alert(")
	final_guard = findtext(body, "!action_holder?.can_continue_admin_action(src, R_DEBUG)", confirmation)
	final_refusal = findtext(body, "return", final_guard)
	var/disconnect = findtext(body, "SSdbcore.Disconnect()")
	TEST_ASSERT(snapshot && confirmation > snapshot && final_guard > confirmation && final_refusal > final_guard && disconnect > final_refusal, "A forced database reconnect must recheck its original debug session before disconnecting the pool")

/datum/unit_test/staff_chat_prompts_recheck_session/Run()
	var/list/cases = list(
		list("code/modules/admin/verbs/adminsay.dm", "/client/proc/cmd_admin_say(", "var/list/pinged_admin_clients ="),
		list("modular_bluemoon/code/modules/admin/verbs/loud_say.dm", "/client/proc/cmd_loud_admin_say(", "GLOB.bot_asay_sending_que +="),
		list("code/modules/admin/verbs/deadsay.dm", "/client/proc/dsay(", "if (handle_spam_prevention("),
	)
	for(var/list/test_case in cases)
		var/source = read_source_file(test_case[1])
		var/body = _extract_proc_body(source, test_case[2])
		var/snapshot = findtext(body, "var/datum/admins/action_holder = holder")
		var/tgui_prompt = findtext(body, "message = tgui_input_text(")
		var/stripped_prompt = findtext(body, "message = stripped_input(")
		var/guard = findtext(body, "!action_holder?.can_continue_admin_action(src, 0) || !mob", stripped_prompt)
		var/refusal = findtext(body, "return", guard)
		var/effect = findtext(body, test_case[3], stripped_prompt)
		TEST_ASSERT(snapshot && tgui_prompt > snapshot && stripped_prompt > tgui_prompt && guard > stripped_prompt && refusal > guard && effect > refusal, "Администраторский чат должен повторно проверять исходного holder после прямого TGUI-ввода и обёртки stripped_input до уведомлений, очередей и отправки")
	var/deadsay = read_source_file("code/modules/admin/verbs/deadsay.dm")
	var/prompt = findtext(deadsay, "message = stripped_input(")
	var/mute_check = findtext(deadsay, "(prefs.muted & MUTE_DEADCHAT)", prompt)
	var/logging = findtext(deadsay, "mob.log_talk(", prompt)
	TEST_ASSERT(prompt && mute_check > prompt && logging > mute_check, "A mute imposed during the Dsay prompt must take effect before the message is logged or delivered")

/datum/unit_test/legacy_ban_dialog_keeps_entry/Run()
	var/savefile/banlist = new
	banlist.cd = "/base/unitban123"
	var/list/entry = list("key" = "unitban", "id" = "123", "ip" = "192.0.2.1", "reason" = "unit reason", "bannedby" = "unitadmin", "temp" = 1, "minutes" = 100, "roundid" = 1)
	for(var/field in entry)
		WRITE_FILE(banlist[field], entry[field])
	banlist.cd = "/"
	var/list/snapshot = legacy_ban_entry_snapshot(banlist, "unitban123")
	TEST_ASSERT_NOTNULL(snapshot, "An existing synthetic legacy ban must have a snapshot")
	TEST_ASSERT_EQUAL(banlist.cd, "/", "Reading a snapshot must restore the shared savefile cursor")
	TEST_ASSERT(legacy_ban_entry_matches(banlist, "unitban123", snapshot), "An unchanged ban remains editable")
	for(var/field in entry)
		banlist.cd = "/base/unitban123"
		WRITE_FILE(banlist[field], "changed")
		TEST_ASSERT(!legacy_ban_entry_matches(banlist, "unitban123", snapshot), "A changed [field] must invalidate an old dialog")
		WRITE_FILE(banlist[field], entry[field])
	banlist.cd = "/base"
	banlist.dir.Remove("unitban123")
	TEST_ASSERT(!legacy_ban_entry_matches(banlist, "unitban123", snapshot), "Removing a ban must invalidate a pending edit")
	TEST_ASSERT(!legacy_ban_entry_snapshot(banlist, "missing"), "Reading a missing ban must fail")
	TEST_ASSERT(!("missing" in banlist.dir) && !("unitban123" in banlist.dir), "Validation must not recreate a missing or removed entry")
	for(var/invalid_folder in list(".", "..", "base/child", "base\\child", ""))
		TEST_ASSERT(!legacy_ban_entry_snapshot(banlist, invalid_folder), "Only an existing direct legacy entry can be selected")
	TEST_ASSERT(!legacy_ban_entry_snapshot(null, "unitban123") && !legacy_ban_entry_matches(banlist, "unitban123", null), "Missing savefiles and snapshots must be rejected")

/datum/unit_test/legacy_ban_dialogs_recheck_permissions/Run()
	var/source = read_source_file("code/modules/admin/topic.dm")
	var/list/cases = list(
		list("unbanf", "if(tgui_alert(", "var/removed = RemoveBan("),
		list("unbane", "var/ban_choice = tgui_alert(", "switch(ban_choice)"),
		list("unbane", "mins = tgui_input_number(", "if(!IS_FINITE(mins)"),
		list("unbane", "duration = GetExp(minutes)", "log_admin_private("),
		list("unbane", "duration = \"Perma\"", "log_admin_private("),
	)
	for(var/list/test_case in cases)
		var/branch = _extract_proc_body(source, "\n\telse if(href_list\[\"[test_case[1]]\"\])", "\n\telse if(")
		var/prompt = findtext(branch, test_case[2])
		if(test_case[2] == "duration = GetExp(minutes)" || test_case[2] == "duration = \"Perma\"")
			prompt = findtext(branch, "reason = tgui_input_text(", prompt)
		var/guard = findtext(branch, "!can_continue_legacy_ban(action_client, banlist, banfolder, ban_entry)", prompt)
		var/refusal = findtext(branch, "return", guard)
		var/effect = findtext(branch, test_case[3], prompt)
		TEST_ASSERT(prompt && guard > prompt && refusal > guard && effect > refusal, "Every legacy ban dialog must recheck the original session and entry before continuing")
	var/legacy_source = read_source_file("code/modules/admin/NewBan.dm")
	var/guard_body = _extract_proc_body(legacy_source, "/datum/admins/proc/can_continue_legacy_ban(", "\n/proc/")
	TEST_ASSERT(findtext(guard_body, "can_continue_admin_action(action_client, R_BAN)") && findtext(guard_body, "banlist == GLOB.Banlist") && findtext(guard_body, "legacy_ban_entry_matches("), "Legacy actions require current ban permission, the same savefile and the original record")
	var/removal = _extract_proc_body(legacy_source, "/proc/remove_ban_locked(", "\n/proc/")
	var/local_cleanup = findtext(removal, "for (var/A in GLOB.Banlist.dir.Copy())")
	var/local_event = findtext(removal, "GLOB.bot_event_sending_que +=", local_cleanup)
	var/sql = findtext(removal, ".DB_ban_unban(")
	TEST_ASSERT(local_cleanup && local_event > local_cleanup && sql > local_event, "Legacy removal and its event must finish before SQL can suspend")
	var/panel = _extract_proc_body(legacy_source, "/datum/admins/proc/unbanpanel(", "\n/proc/")
	TEST_ASSERT(findtext(panel, "!can_continue_admin_action(owner, R_BAN)"), "The panel may only disclose legacy entries to its current authorized owner")
	TEST_ASSERT(findtext(panel, "\[HrefToken()\];unbanf=") && findtext(panel, "\[HrefToken()\];unbane="), "Both legacy panel actions must include the normal admin href token")
