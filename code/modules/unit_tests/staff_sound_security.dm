/datum/unit_test/sound_emitter_rechecks_editor/Run()
	var/source = read_source_file("code/modules/admin/sound_emitter.dm")
	var/guard = _extract_proc_body(source, "/obj/effect/sound_emitter/proc/can_edit_emitter(", "\n/obj/")
	TEST_ASSERT(guard && findtext(guard, "QDELETED(src)") && findtext(guard, "QDELETED(user)") && findtext(guard, "user.client != requester"), "An emitter dialog must retain its object, user, and original connection")
	TEST_ASSERT(findtext(guard, "check_rights_for(requester, R_SOUNDS)"), "The original connection must still have sound permission")
	var/body = _extract_proc_body(source, "/obj/effect/sound_emitter/Topic(", "\n/obj/")
	var/requester = findtext(body, "var/client/requester = user.client")
	var/list/actions = list(
		"edit_label" = list("stripped_input(", "maptext = MAPTEXT(new_label)"),
		"edit_sound_file" = list("var/new_file = input(", "sound_file = new_file"),
		"edit_volume" = list("var/new_volume = tgui_input_number(", "sound_volume = new_volume"),
		"edit_mode" = list("new_mode = tgui_input_list(", "motus_operandi = mode_list\[new_mode\]"),
		"edit_range" = list("new_range = tgui_input_list(", "emitter_range = range_list\[new_range\]"),
		"edit_radius" = list("var/new_radius = tgui_input_number(", "play_radius = new_radius"),
	)
	for(var/action in actions)
		var/list/markers = actions[action]
		var/action_start = findtext(body, "if(href_list\[\"[action]\"\])")
		var/action_end = findtext(body, "\n\tif(", action_start + 1)
		var/branch = copytext(body, action_start, action_end)
		var/dialogue = findtext(branch, markers[1])
		var/recheck = findtext(branch, "!can_edit_emitter(user, requester)", dialogue)
		var/effect = findtext(branch, markers[2], dialogue)
		var/refusal = findtext(branch, "return", recheck)
		TEST_ASSERT(requester && action_start > requester && action_end > action_start && dialogue && recheck > dialogue && effect > recheck && refusal > recheck && refusal < effect, "[action]: повторная проверка исходного редактора должна находиться в той же ветке между диалогом и изменением излучателя")
	var/final_guard = findtext(body, "\n\tif(!can_edit_emitter(user, requester))\n\t\treturn")
	var/play = findtext(body, "activate(user)")
	TEST_ASSERT(final_guard && play > final_guard, "Playback must reject a revoked editor after any earlier prompt")
	var/refresh = findtext(body, "edit_emitter(user)")
	TEST_ASSERT(final_guard && refresh > final_guard, "Panel refresh must reject a revoked editor after any earlier prompt")
