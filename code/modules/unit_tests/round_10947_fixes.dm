/// Background ignition must finish even when no player verb established usr.
/datum/unit_test/candle_background_ignition/Run()
	var/obj/item/candle/candle = allocate(/obj/item/candle)
	var/obj/item/hothands/igniter = allocate(/obj/item/hothands)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/previous_usr = usr
	usr = null
	candle.attackby(igniter, user)
	usr = previous_usr
	TEST_ASSERT(candle.lit, "Background ignition must light the candle")
	TEST_ASSERT(candle.light_range > 0, "Ignition must reach the light update after displaying its message")
	TEST_ASSERT(candle in SSobj.processing, "A lit candle must enter processing")

/datum/unit_test/empty_recorder_fire/Run()
	var/obj/item/taperecorder/empty/recorder = allocate(/obj/item/taperecorder/empty)
	TEST_ASSERT_NULL(recorder.mytape, "The test requires an empty recorder")
	recorder.fire_act(373.15, 0)

/// Invalid destinations must not detach the current body or send signals to null.
/datum/unit_test/mind_transfer_missing_destination/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.mind_initialize()
	var/datum/mind/mind = body.mind
	TEST_ASSERT_EQUAL(mind.transfer_to(null, TRUE), FALSE, "A missing destination must be rejected")
	TEST_ASSERT_EQUAL(mind.current, body, "A rejected transfer must preserve the current body")
	TEST_ASSERT_EQUAL(body.mind, mind, "A rejected transfer must preserve the body's mind")
	var/mob/living/carbon/human/deleted_body = allocate(/mob/living/carbon/human)
	qdel(deleted_body)
	TEST_ASSERT_EQUAL(mind.transfer_to(deleted_body, TRUE), FALSE, "A deleted destination must be rejected")
	TEST_ASSERT_EQUAL(mind.current, body, "A deleted destination must not detach the current body")

/// Config spelling must resolve to the exact tag consumed by the game mode.
/datum/unit_test/extended_config_keys/Run()
	var/list/entry_types = list(
		/datum/config_entry/keyed_list/probability,
		/datum/config_entry/keyed_list/chaos_level,
		/datum/config_entry/keyed_list/min_pop,
		/datum/config_entry/keyed_list/max_pop,
		/datum/config_entry/keyed_list/continuous,
		/datum/config_entry/keyed_list/midround_antag,
		/datum/config_entry/keyed_list/force_antag_count,
	)
	for(var/entry_type in entry_types)
		var/datum/config_entry/keyed_list/entry = config.entries_by_type[entry_type]
		var/list/current_value = entry.config_entry_value
		var/list/previous_value = current_value.Copy()
		var/is_flag = entry.value_mode == VALUE_MODE_FLAG
		var/accepted = entry.ValidateAndSet(is_flag ? "EXTENDED" : "EXTENDED 0")
		current_value = entry.config_entry_value
		var/list/result = current_value.Copy()
		var/rejected = !entry.ValidateAndSet(is_flag ? "nonexistent_mode" : "nonexistent_mode 1")
		entry.config_entry_value = previous_value
		TEST_ASSERT(accepted && rejected, "[entry_type] must accept Extended and reject unknown modes")
		TEST_ASSERT("Extended" in result, "[entry_type] must use the registered tag, not its lowercased spelling")
		TEST_ASSERT_EQUAL(result["Extended"], is_flag ? TRUE : 0, "[entry_type] must preserve flag and zero-valued settings")
	var/datum/config_entry/keyed_list/respawn_chaos_gamemodes/respawn_entry = CONFIG_GET_ENTRY(keyed_list/respawn_chaos_gamemodes)
	var/list/respawn_modes = respawn_entry.config_entry_value
	var/list/previous_respawn_modes = respawn_modes.Copy()
	var/respawn_accepted = respawn_entry.ValidateAndSet("EXTENDED")
	var/respawn_blocked = respawn_entry.config_entry_value["extended"]
	respawn_entry.config_entry_value = previous_respawn_modes
	TEST_ASSERT(respawn_accepted && respawn_blocked, "Respawn bans must accept Extended and retain their lowercase lookup keys")

/// Exercise the real cooldown path without connecting to an external database.
/datum/unit_test/sql_failure_cooldown/Run()
	var/previous_enabled = CONFIG_GET(flag/sql_enabled)
	var/previous_failures = SSdbcore.failed_connections
	var/previous_timeout = SSdbcore.failed_connection_timeout
	var/previous_error = SSdbcore.last_error
	var/previous_cache = SSdbcore.connected_cache
	var/previous_expiry = SSdbcore.connected_cache_expires_at
	CONFIG_SET(flag/sql_enabled, FALSE)
	SSdbcore.failed_connections = 0
	SSdbcore.failed_connection_timeout = 0
	SSdbcore.connected_cache = TRUE
	SSdbcore.connected_cache_expires_at = world.time + 1 MINUTES
	for(var/i in 1 to 6)
		SSdbcore.ReportConnectionFailure("unit test: unavailable database")
	var/cache_invalidated = !SSdbcore.connected_cache && !SSdbcore.connected_cache_expires_at
	var/retry_at = SSdbcore.failed_connection_timeout
	var/blocked = !SSdbcore.Connect()
	var/retained_count = SSdbcore.failed_connections
	SSdbcore.failed_connection_timeout = world.time - 1
	SSdbcore.Connect()
	var/reset_after_expiry = !SSdbcore.failed_connections && !SSdbcore.failed_connection_timeout
	CONFIG_SET(flag/sql_enabled, previous_enabled)
	SSdbcore.failed_connections = previous_failures
	SSdbcore.failed_connection_timeout = previous_timeout
	SSdbcore.last_error = previous_error
	SSdbcore.connected_cache = previous_cache
	SSdbcore.connected_cache_expires_at = previous_expiry
	TEST_ASSERT(cache_invalidated, "A connection failure must immediately invalidate the cached online state")
	TEST_ASSERT(blocked && retained_count == 6 && retry_at > world.time, "Six failures must start a cooldown and preserve the failure count until it expires")
	TEST_ASSERT(reset_after_expiry, "The first retry after cooldown expiry must reset the failure window")

/// Supply an observer without requiring a real connected test client.
/mob/living/carbon/human/temporary_body_test
	var/mob/dead/observer/test_ghost

/mob/living/carbon/human/temporary_body_test/ghostize(can_reenter_corpse = TRUE, special = FALSE, penalize = FALSE, voluntary = FALSE, cryo = FALSE)
	return test_ghost

/datum/unit_test/temporary_body_missing_original/Run()
	var/datum/mind/original_mind = allocate_mind()
	var/mob/living/carbon/human/temporary_body_test/body = allocate(/mob/living/carbon/human/temporary_body_test)
	var/mob/dead/observer/ghost = allocate(/mob/dead/observer)
	body.test_ghost = ghost
	var/datum/component/temporary_body/component = body.AddComponent(/datum/component/temporary_body, original_mind, null)
	component.on_parent_destroy()
	TEST_ASSERT_EQUAL(ghost.mind, original_mind, "The observer must retain the original mind when its body is gone")
	TEST_ASSERT_NULL(original_mind.current, "A missing original body must leave the player as an observer")
	TEST_ASSERT_NULL(component.old_mind_ref, "Death followed by deletion must not return the same mind twice")
	component.on_parent_destroy()
