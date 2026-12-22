// NOT THE SAME AS TG! THIS IS BAREMETAL JUST TO MAKE COMSIGS WORK!
SUBSYSTEM_DEF(security_level)
	name = "Security Level"
	can_fire = FALSE // We will control when we fire in this subsystem
	init_order = INIT_ORDER_SECURITY_LEVEL
	/// Currently set security level
	var/datum/security_level/current_security_level

/**
 * Sets a new security level as our current level
 *
 * This is how everything should change the security level.
 *
 * Arguments:
 * * new_level - The new security level that will become our current level
 * * secret_variant_override - For violet/amber/red only: null = random 90% normal / 10% secret (default), FALSE = normal icon/sound, TRUE = secret icon/sound
 */
/datum/controller/subsystem/security_level/proc/pick_secret_alert_variant(secret_variant_override)
	if(isnull(secret_variant_override))
		return !prob(90)
	return secret_variant_override

/datum/controller/subsystem/security_level/proc/get_called_emergency_shuttle()
	var/obj/docking_port/mobile/emergency/emergency_shuttle = SSshuttle.emergency
	if(!emergency_shuttle)
		return null
	if(emergency_shuttle.mode != SHUTTLE_CALL && emergency_shuttle.mode != SHUTTLE_RECALL)
		return null
	return emergency_shuttle

/datum/controller/subsystem/security_level/proc/set_level(new_level, secret_variant_override, bypass_keycard_lock = FALSE, silent_delta = FALSE) // Bluemoon EDIT
	if(!isnum(new_level))
		new_level = SECLEVEL2NUM(new_level)

	var/current_level = isnum(GLOB.security_level) ? GLOB.security_level : SECLEVEL2NUM(GLOB.security_level)
	if(!bypass_keycard_lock && new_level != current_level)
		if(IS_HIGH_SECURITY_LEVEL(current_level) && new_level < SEC_LEVEL_RED)
			return
		if(GLOB.keycard_secured_level && new_level < GLOB.keycard_secured_level)
			return
		if(IS_HIGH_SECURITY_LEVEL(current_level) && IS_HIGH_SECURITY_LEVEL(new_level) && new_level != current_level)
			return

	if(bypass_keycard_lock && GLOB.keycard_secured_level && new_level < GLOB.keycard_secured_level)
		GLOB.keycard_secured_level = 0

	//Will not be announced if you try to set to the same level as it already is
	if(new_level >= SEC_LEVEL_GREEN && new_level <= SEC_LEVEL_DELTA && new_level != GLOB.security_level)
		var/market_key = market_alert_key(current_level, new_level)
		if(market_key)
			SSmarket?.station_event(market_key)
		var/obj/docking_port/mobile/emergency/emergency_shuttle = get_called_emergency_shuttle()
		switch(new_level)
			if(SEC_LEVEL_GREEN)
				announce_security_level_change(SEC_LEVEL_GREEN, CONFIG_GET(string/alert_green), FALSE)
				unset_stationwide_emergency_lighting()
				if(emergency_shuttle)
					if(GLOB.security_level >= SEC_LEVEL_RED)
						emergency_shuttle.modTimer(4)
					else if(GLOB.security_level == SEC_LEVEL_AMBER)
						emergency_shuttle.modTimer(2.5)
					else
						emergency_shuttle.modTimer(1.66)
				GLOB.security_level = SEC_LEVEL_GREEN
				GLOB.keycard_secured_level = 0
				var/obj/machinery/computer/communications/C = locate() in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/communications)
				if(C)
					C.post_status("alert", "greenalert")
				for(var/obj/machinery/firealarm/FA as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/firealarm))
					if(is_station_level(FA.z))
						FA.update_icon()

			if(SEC_LEVEL_BLUE)
				if(GLOB.security_level < SEC_LEVEL_BLUE)
					announce_security_level_change(SEC_LEVEL_BLUE, CONFIG_GET(string/alert_blue_upto), TRUE)
					if(emergency_shuttle)
						emergency_shuttle.modTimer(0.6)
				else
					announce_security_level_change(SEC_LEVEL_BLUE, CONFIG_GET(string/alert_blue_downto), FALSE)
					if(emergency_shuttle)
						if(GLOB.security_level >= SEC_LEVEL_RED)
							emergency_shuttle.modTimer(2.4)
						else
							emergency_shuttle.modTimer(1.5)
				GLOB.security_level = SEC_LEVEL_BLUE
				var/obj/machinery/computer/communications/C = locate() in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/communications)
				if(C)
					C.post_status("alert", "bluealert")
				unset_stationwide_emergency_lighting()
				sound_to_playing_players('sound/misc/alerts/violet.ogg', volume = 50, sound_id = "announcements")
				for(var/obj/machinery/firealarm/FA as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/firealarm))
					if(is_station_level(FA.z))
						FA.update_icon()

			if(SEC_LEVEL_ORANGE)
				if(GLOB.security_level < SEC_LEVEL_ORANGE)
					announce_security_level_change(SEC_LEVEL_ORANGE, CONFIG_GET(string/alert_orange_upto), TRUE)
					if(emergency_shuttle)
						emergency_shuttle.modTimer(0.6)
				else
					announce_security_level_change(SEC_LEVEL_ORANGE, CONFIG_GET(string/alert_orange_downto), FALSE)
					if(emergency_shuttle)
						if(GLOB.security_level >= SEC_LEVEL_RED)
							emergency_shuttle.modTimer(2.4)
						else
							emergency_shuttle.modTimer(1.5)
				GLOB.security_level = SEC_LEVEL_ORANGE
				var/obj/machinery/computer/communications/C = locate() in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/communications)
				if(C)
					C.post_status("alert", "orangealert")
				unset_stationwide_emergency_lighting()
				sound_to_playing_players('sound/misc/alerts/orange.ogg', volume = 50, sound_id = "announcements")
				for(var/obj/machinery/firealarm/FA as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/firealarm))
					if(is_station_level(FA.z))
						FA.update_icon()

			if(SEC_LEVEL_VIOLET)
				if(GLOB.security_level < SEC_LEVEL_VIOLET)
					announce_security_level_change(SEC_LEVEL_VIOLET, CONFIG_GET(string/alert_violet_upto), TRUE)
					if(emergency_shuttle)
						emergency_shuttle.modTimer(0.6)
				else
					announce_security_level_change(SEC_LEVEL_VIOLET, CONFIG_GET(string/alert_violet_downto), FALSE)
					if(emergency_shuttle)
						if(GLOB.security_level >= SEC_LEVEL_RED)
							emergency_shuttle.modTimer(2.4)
						else
							emergency_shuttle.modTimer(1.5)
				GLOB.security_level = SEC_LEVEL_VIOLET
				var/obj/machinery/computer/communications/C = locate() in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/communications)
				var/use_secret = pick_secret_alert_variant(secret_variant_override)
				if(use_secret)
					C?.post_status("alert", "violetalert_secret")
					sound_to_playing_players('sound/misc/alerts/violet_secret.ogg', sound_id = "announcements")
				else
					C?.post_status("alert", "violetalert")
					sound_to_playing_players('sound/misc/alerts/violet.ogg', volume = 50, sound_id = "announcements")
				unset_stationwide_emergency_lighting()
				for(var/obj/machinery/firealarm/FA as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/firealarm))
					if(is_station_level(FA.z))
						FA.update_icon()

			if(SEC_LEVEL_AMBER)
				if(GLOB.security_level < SEC_LEVEL_AMBER)
					announce_security_level_change(SEC_LEVEL_AMBER, CONFIG_GET(string/alert_amber_upto), TRUE)
					if(emergency_shuttle)
						if(GLOB.security_level == SEC_LEVEL_GREEN)
							emergency_shuttle.modTimer(0.4)
						else
							emergency_shuttle.modTimer(0.66)
				else
					announce_security_level_change(SEC_LEVEL_AMBER, CONFIG_GET(string/alert_amber_downto), FALSE)
					if(emergency_shuttle)
						emergency_shuttle.modTimer(1.6)
				GLOB.security_level = SEC_LEVEL_AMBER
				var/obj/machinery/computer/communications/C = locate() in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/communications)
				var/use_secret = pick_secret_alert_variant(secret_variant_override)
				if(use_secret)
					C?.post_status("alert", "amberalert_secret")
					sound_to_playing_players('sound/misc/alerts/amber_secret.ogg', sound_id = "announcements")
				else
					C?.post_status("alert", "amberalert")
					sound_to_playing_players('sound/misc/alerts/amber.ogg', volume = 50, sound_id = "announcements")
				unset_stationwide_emergency_lighting()
				for(var/obj/machinery/firealarm/FA as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/firealarm))
					if(is_station_level(FA.z))
						FA.update_icon()

			if(SEC_LEVEL_RED)
				if(GLOB.security_level < SEC_LEVEL_RED)
					announce_security_level_change(SEC_LEVEL_RED, CONFIG_GET(string/alert_red_upto), TRUE)
					if(emergency_shuttle)
						if(GLOB.security_level == SEC_LEVEL_GREEN)
							emergency_shuttle.modTimer(0.25)
						else if(GLOB.security_level == SEC_LEVEL_BLUE)
							emergency_shuttle.modTimer(0.416)
						else
							emergency_shuttle.modTimer(0.625)
				else
					announce_security_level_change(SEC_LEVEL_RED, CONFIG_GET(string/alert_red_downto), FALSE)
				unset_stationwide_emergency_lighting()
				sound_to_playing_players('sound/misc/alerts/red.ogg', volume = 50, sound_id = "announcements")
				GLOB.security_level = SEC_LEVEL_RED
				var/obj/machinery/computer/communications/C = locate() in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/communications)
				var/use_secret = pick_secret_alert_variant(secret_variant_override)
				if(use_secret)
					C?.post_status("alert", "redalert_secret")
					sound_to_playing_players('sound/misc/alerts/red_secret.ogg', sound_id = "announcements")
				else
					C?.post_status("alert", "redalert")
					sound_to_playing_players('sound/misc/alerts/amber.ogg', volume = 50, sound_id = "announcements")
				for(var/obj/machinery/firealarm/FA as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/firealarm))
					if(is_station_level(FA.z))
						FA.update_icon()

			if(SEC_LEVEL_LAMBDA)
				set_stationwide_emergency_lighting()
				addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(lambda_process)), 10 SECONDS)
				INVOKE_ASYNC(src, PROC_REF(move_shuttle))
				SSblackbox.record_feedback("tally", "security_level_changes", 1, NUM2SECLEVEL(GLOB.security_level))

			if(SEC_LEVEL_GAMMA)
				set_stationwide_emergency_lighting()
				addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(gamma_process)), 10 SECONDS)
				INVOKE_ASYNC(src, PROC_REF(move_shuttle))
				SSblackbox.record_feedback("tally", "security_level_changes", 1, NUM2SECLEVEL(GLOB.security_level))

			if(SEC_LEVEL_EPSILON)
				set_stationwide_emergency_lighting()
				addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(epsilon_process)), 10 SECONDS)
				SSblackbox.record_feedback("tally", "security_level_changes", 1, NUM2SECLEVEL(GLOB.security_level))

			if(SEC_LEVEL_DELTA)
				set_stationwide_emergency_lighting()
				addtimer(CALLBACK(src, PROC_REF(delta_process), secret_variant_override, silent_delta), 10 SECONDS) // Bluemoon EDIT
				SSblackbox.record_feedback("tally", "security_level_changes", 1, NUM2SECLEVEL(GLOB.security_level))

		SEND_SIGNAL(src, COMSIG_SECURITY_LEVEL_CHANGED, new_level)
		SSblackbox.record_feedback("tally", "security_level_changes", 1, NUM2SECLEVEL(GLOB.security_level))
		SSnightshift.check_nightshift()
	else
		return

/// Событие биржи при подъёме кода: красный и тяжелее из-под красного - "red_alert", у дельты своё событие в delta_process().
/datum/controller/subsystem/security_level/proc/market_alert_key(old_level, new_level)
	if(old_level < SEC_LEVEL_RED && new_level >= SEC_LEVEL_RED && new_level != SEC_LEVEL_DELTA)
		return "red_alert"
	return null

/datum/controller/subsystem/security_level/proc/move_shuttle()
	if(!SSshuttle.toggleShuttle("lambda","lambda_away","lambda_station"))
		message_admins("Lambda Armory shuttle was sent to the station")
		log_admin("Lambda Armory shuttle was sent to the station")

/**
 * Called to check/change security level.
 * Checks if the station security level is at least minimum_level, and if not, sets it to that level.
 * Arguments determine if engineering override or maint access is granted.
 * Arguments: min_level: number, eng_access: boolean, maint_access: boolean
*/
/datum/controller/subsystem/security_level/proc/minimum_security_level(min_level = SEC_LEVEL_ORANGE, maint_access = FALSE)
	var/current_level = isnum(GLOB.security_level) ? GLOB.security_level : SECLEVEL2NUM(GLOB.security_level)
	if(current_level < min_level)
		set_level(min_level)

	if(maint_access)
		make_maint_all_access()

/// Returns TRUE if the current station security level is at least min_level.
/datum/controller/subsystem/security_level/proc/security_level_is_at_least(min_level)
	var/current_level = isnum(GLOB.security_level) ? GLOB.security_level : SECLEVEL2NUM(GLOB.security_level)
	return current_level >= min_level

/proc/set_stationwide_emergency_lighting()
	for(var/mob/M in GLOB.player_list)
		var/turf/T = get_turf(M)
		if(!M.client || !is_station_level(T.z))
			continue
		SEND_SOUND(M, sound('sound/effects/powerloss.ogg'))
	for(var/obj/machinery/power/apc/A in GLOB.apcs_list)
		var/area/AR = get_area(A)
		if(!is_station_level(A.z))
			continue
		A.emergency_lights = FALSE
		AR.area_emergency_mode = TRUE
		addtimer(CALLBACK(A, TYPE_PROC_REF(/obj/machinery/power/apc, update), FALSE), rand(5, 10) SECONDS)
	for(var/area/A as anything in GLOB.sortedAreas)
		if(!is_station_level(A.z))
			continue
		for(var/obj/machinery/light/L in A)
			if(A.fire)
				continue
			if(L.status)
				continue
			if(GLOB.security_level in list(SEC_LEVEL_RED, SEC_LEVEL_LAMBDA, SEC_LEVEL_GAMMA, SEC_LEVEL_EPSILON, SEC_LEVEL_DELTA))
				L.fire_mode = TRUE
			L.on = FALSE
			addtimer(CALLBACK(L, TYPE_PROC_REF(/obj/machinery/light, update), FALSE), rand(5, 10) SECONDS)

/proc/unset_stationwide_emergency_lighting()
	for(var/area/A as anything in GLOB.sortedAreas)
		if(!is_station_level(A.z))
			continue
		if(!A.area_emergency_mode)
			continue
		A.area_emergency_mode = FALSE
		for(var/obj/machinery/light/L in A)
			if(A.fire)
				continue
			if(L.status)
				continue
			L.fire_mode = FALSE
			L.emergency_mode = FALSE
			L.on = TRUE
			addtimer(CALLBACK(L, TYPE_PROC_REF(/obj/machinery/light, update), FALSE), rand(5, 10) SECONDS)
	for(var/obj/machinery/power/apc/A in GLOB.apcs_list)
		var/area/AR = get_area(A)
		if(!is_station_level(A.z))
			continue
		A.emergency_lights = TRUE
		AR.area_emergency_mode = FALSE
		addtimer(CALLBACK(A, TYPE_PROC_REF(/obj/machinery/power/apc, update), FALSE), rand(5, 10) SECONDS)

/proc/lambda_process()
	GLOB.security_level = SEC_LEVEL_LAMBDA
	SEND_SIGNAL(SSsecurity_level, COMSIG_SECURITY_LEVEL_CHANGED)
	announce_security_level_change(SEC_LEVEL_LAMBDA, CONFIG_GET(string/alert_lambda), TRUE)
	sound_to_playing_players('modular_bluemoon/kovac_shitcode/sound/lambda_code.ogg', sound_id = "announcements")
	SSnightshift.check_nightshift()
	for(var/obj/machinery/firealarm/FA as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/firealarm))
		if(is_station_level(FA.z))
			FA.update_icon()
	var/obj/docking_port/mobile/emergency/emergency_shuttle = SSsecurity_level.get_called_emergency_shuttle()
	if(emergency_shuttle)
		if(GLOB.security_level < SEC_LEVEL_BLUE)
			emergency_shuttle.modTimer(0.25)
		else if(GLOB.security_level == SEC_LEVEL_BLUE)
			emergency_shuttle.modTimer(0.416)
		else
			emergency_shuttle.modTimer(0.625)
	var/obj/machinery/computer/communications/C = locate() in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/communications)
	if(C)
		C.post_status("alert", "lambdaalert")

/proc/gamma_process()
	GLOB.security_level = SEC_LEVEL_GAMMA
	SEND_SIGNAL(SSsecurity_level, COMSIG_SECURITY_LEVEL_CHANGED)
	announce_security_level_change(SEC_LEVEL_GAMMA, CONFIG_GET(string/alert_gamma), TRUE)
	sound_to_playing_players('sound/misc/alerts/gamma_alert.ogg', sound_id = "announcements")
	SSnightshift.check_nightshift()
	for(var/obj/machinery/firealarm/FA as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/firealarm))
		if(is_station_level(FA.z))
			FA.update_icon()
	var/obj/docking_port/mobile/emergency/emergency_shuttle = SSsecurity_level.get_called_emergency_shuttle()
	if(emergency_shuttle)
		if(GLOB.security_level < SEC_LEVEL_BLUE)
			emergency_shuttle.modTimer(0.25)
		else if(GLOB.security_level == SEC_LEVEL_BLUE)
			emergency_shuttle.modTimer(0.416)
		else
			emergency_shuttle.modTimer(0.625)
	var/obj/machinery/computer/communications/C = locate() in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/communications)
	if(C)
		C.post_status("alert", "gammaalert")

/proc/epsilon_process()
	GLOB.security_level = SEC_LEVEL_EPSILON
	SEND_SIGNAL(SSsecurity_level, COMSIG_SECURITY_LEVEL_CHANGED)
	announce_security_level_change(SEC_LEVEL_EPSILON, CONFIG_GET(string/alert_epsilon), TRUE)
	switch(rand(1,10))
		if(1 to 5)
			sound_to_playing_players('sound/misc/alerts/epsilon_portal.ogg', sound_id = "announcements")
		if(6 to 9)
			sound_to_playing_players('sound/misc/alerts/epsilon_mexica.ogg', sound_id = "announcements")
		if(10)
			sound_to_playing_players('sound/misc/alerts/epsilon_elevator.ogg', sound_id = "announcements")
	SSnightshift.check_nightshift()
	for(var/obj/machinery/firealarm/FA as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/firealarm))
		if(is_station_level(FA.z))
			FA.update_icon()
	var/obj/machinery/computer/communications/C = locate() in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/communications)
	if(C)
		C.post_status("alert", "epsilonalert")

/datum/controller/subsystem/security_level/proc/delta_process(secret_variant_override, silent = FALSE) // Bluemoon EDIT
	GLOB.security_level = SEC_LEVEL_DELTA
	SSmarket?.station_event("delta_alert")
	SEND_SIGNAL(SSsecurity_level, COMSIG_SECURITY_LEVEL_CHANGED)
	// Bluemoon EDIT START
	if(!silent)
		announce_security_level_change(SEC_LEVEL_DELTA, CONFIG_GET(string/alert_delta), TRUE)
	var/obj/machinery/computer/communications/C = locate() in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/communications)
	var/use_secret = pick_secret_alert_variant(secret_variant_override)
	C?.post_status("alert", use_secret ? "deltaalert_secret" : "deltaalert")
	if(!silent)
		sound_to_playing_players(use_secret ? 'sound/misc/alerts/delta_secret.ogg' : 'sound/misc/alerts/delta.ogg', sound_id = "announcements")
	// Bluemoon EDIT END

	SSnightshift.check_nightshift()
	for(var/obj/machinery/firealarm/FA as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/firealarm))
		if(is_station_level(FA.z))
			FA.update_icon()

	var/obj/docking_port/mobile/emergency/emergency_shuttle = SSsecurity_level.get_called_emergency_shuttle()
	if(emergency_shuttle)
		if(GLOB.security_level < SEC_LEVEL_BLUE)
			emergency_shuttle.modTimer(0.25)
		else if(GLOB.security_level == SEC_LEVEL_BLUE)
			emergency_shuttle.modTimer(0.416)
		else
			emergency_shuttle.modTimer(0.625)
