// Another smoke effect
/obj/effect/temp_visual/mook_dust/robot
	icon = 'modular_bluemoon/icons/effects/tallrobot_effects.dmi'
	icon_state = "impact_cloud"
	color = "#a9a9a93c"

/obj/effect/temp_visual/mook_dust/robot/table
	color = "#ffffffc2"
	pixel_y = -8
	layer = ABOVE_MOB_LAYER

/mob/living/silicon/robot/set_resting(new_resting, silent = FALSE, updating = TRUE)
	. = ..()
	if(.) // в . мы передаём состояние до изменения состояния в проке, тоесть в данном случае мы проверяем, что изначально мы не сидели (TRUE тоесть)
		return
	if(new_resting && !silent && module?.hasrest)
		var/turf/sit_pos = get_turf(src)
		var/obj/structure/table/tabled = locate(/obj/structure/table) in sit_pos
		if(!tabled)
			new /obj/effect/temp_visual/mook_dust/robot(sit_pos)
			playsound(src, 'modular_bluemoon/sound/effects/robot_sit.ogg', 25, TRUE)
		else
			new /obj/effect/temp_visual/mook_dust/robot/table(sit_pos)
			playsound(src, 'modular_bluemoon/sound/effects/robot_bump.ogg', 50, TRUE)

#define AI_SHELL_CONNECTION_DURATION (2 SECONDS)
#define AI_SHELL_INDICATOR_OFFSET 16

/mob/living/silicon/robot
	var/mutable_appearance/shell_connection_overlay
	var/shell_connection_state
	var/shell_connection_timer

/mob/living/silicon/robot/set_ssd_indicator(state)
	. = ..(shell ? FALSE : state)
	update_shell_connection_indicator()

/mob/living/silicon/robot/proc/show_shell_connection(connecting)
	if(!shell || stat == DEAD)
		return
	shell_connection_state = connecting ? "connect" : "disconnect"
	shell_connection_timer = addtimer(CALLBACK(src, PROC_REF(finish_shell_connection)), AI_SHELL_CONNECTION_DURATION, TIMER_STOPPABLE | TIMER_UNIQUE | TIMER_OVERRIDE)
	update_shell_connection_indicator()

/mob/living/silicon/robot/proc/finish_shell_connection()
	shell_connection_timer = null
	shell_connection_state = null
	update_shell_connection_indicator()

/mob/living/silicon/robot/proc/update_shell_connection_indicator()
	if(shell_connection_overlay)
		cut_overlay(shell_connection_overlay)
		shell_connection_overlay = null
	if(!shell || stat == DEAD)
		if(shell_connection_timer)
			deltimer(shell_connection_timer)
			shell_connection_timer = null
		shell_connection_state = null
		return

	var/indicator_state = shell_connection_state
	if(!indicator_state && !deployed)
		indicator_state = "waiting"
	if(!indicator_state)
		return

	// Original pixel art for BlueMoon; animated frames are stored in the DMI.
	shell_connection_overlay = mutable_appearance('modular_bluemoon/icons/mob/ai_shell_connection.dmi', indicator_state, FLY_LAYER, appearance_flags = RESET_COLOR, pixel_y = AI_SHELL_INDICATOR_OFFSET)
	add_overlay(shell_connection_overlay)

#undef AI_SHELL_CONNECTION_DURATION
#undef AI_SHELL_INDICATOR_OFFSET

/mob/living/silicon/robot/proc/can_relay_shell_emote(mob/living/silicon/ai/viewer, atom/movable/speaker)
	if(!shell || deployed || stat == DEAD || !isturf(loc) || QDELETED(viewer) || QDELETED(speaker) || viewer != connected_ai)
		return FALSE
	if(viewer.stat != CONSCIOUS || viewer.control_disabled || viewer.deployed_shell || viewer.training_origin != training_origin)
		return FALSE
	if(QDELETED(builtInCamera) || !builtInCamera.can_use() || wires.is_cut(WIRE_CAMERA))
		return FALSE
	var/turf/speaker_turf = get_turf(speaker)
	var/turf/shell_turf = get_turf(src)
	if(!speaker_turf || !shell_turf || speaker_turf.z != shell_turf.z || get_dist(speaker_turf, shell_turf) > DEFAULT_MESSAGE_RANGE)
		return FALSE
	if(speaker.invisibility > see_invisible || !(speaker_turf in builtInCamera.get_visible_turfs()))
		return FALSE
	if(viewer.current)
		return viewer.current == builtInCamera && (!viewer.client || viewer.client.eye == builtInCamera)
	var/mob/camera/aiEye/eye = viewer.eyeobj
	if(QDELETED(eye) || get_turf(eye) != shell_turf || !(builtInCamera in eye.active_cameras))
		return FALSE
	if(viewer.client && viewer.client.eye != eye)
		return FALSE
	// Camera selection moves the eye to its turf. Pick one shell if several share that turf.
	for(var/mob/living/silicon/robot/other_shell as anything in viewer.connected_robots)
		if(other_shell == src)
			break
		if(other_shell.shell && !other_shell.deployed && other_shell.stat != DEAD && other_shell.connected_ai == viewer && get_turf(other_shell) == shell_turf && other_shell.builtInCamera?.can_use() && (other_shell.builtInCamera in eye.active_cameras))
			return FALSE
	return speaker_turf in eye.get_visible_turfs()

/mob/living/silicon/robot/receive_emote(atom/movable/speaker, message, raw_message, message_type, alt_message, alt_type, chat_popup = TRUE, allow_relay = TRUE)
	. = ..()
	if(!allow_relay || !can_relay_shell_emote(connected_ai, speaker))
		return
	if((message_type & MSG_VISUAL) && is_blind())
		return
	if((message_type & MSG_AUDIBLE) && !can_hear())
		return
	connected_ai.receive_emote(speaker, message, raw_message, message_type, alt_message, alt_type, chat_popup)
