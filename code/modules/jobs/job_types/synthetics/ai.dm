/datum/job/ai
	title = "AI"
	flag = AI_JF
	auto_deadmin_role_flags = DEADMIN_POSITION_SILICON
	department_flag = ENGSEC
	faction = "Station"
	total_positions = 1
	spawn_positions = 1
	selection_color = "#ccffcc"
	supervisors = "your laws"
	req_admin_notify = TRUE
	minimal_player_age = 30
	exp_requirements = 180
	exp_type = EXP_TYPE_CREW
	exp_type_department = EXP_TYPE_SILICON
	display_order = JOB_DISPLAY_ORDER_AI
	allow_bureaucratic_error = FALSE
	departments = DEPARTMENT_BITFLAG_SILICON
	random_spawns_possible = FALSE
	var/do_special_check = TRUE
	threat = 5
	considered_combat_role = TRUE

	starting_modifiers = list(/datum/skill_modifier/job/level/wiring/basic)

/datum/job/ai/equip(mob/living/carbon/human/H, visualsOnly, announce, latejoin, datum/outfit/outfit_override, client/preference_source = null)
	if(visualsOnly)
		return
	. = H.AIize(latejoin,preference_source)

/datum/job/ai/after_spawn(mob/H, client/C, latejoin)
	. = ..()
	if(latejoin)
		var/obj/machinery/ai/data_core/destination = find_latejoin_network_core()
		if(destination)
			H.forceMove(destination)
	if(latejoin && !istype(H.loc, /obj/machinery/ai/data_core))
		var/obj/structure/ai_core/latejoin_inactive/lateJoinCore
		for(var/obj/structure/ai_core/latejoin_inactive/P in GLOB.latejoin_ai_cores)
			if(P.is_available())
				lateJoinCore = P
				GLOB.latejoin_ai_cores -= P
				break
		if(lateJoinCore)
			lateJoinCore.available = FALSE
			H.forceMove(lateJoinCore.loc)
			qdel(lateJoinCore)
	var/mob/living/silicon/ai/AI = H
	AI.initialize_decentralized_ai()
	AI.apply_pref_name("ai", C)			//If this runtimes oh well jobcode is fucked.
	AI.set_core_display_icon(null, C)

	// На старте штатные киборги подключатся сами после передачи управления.
	if(latejoin || SSticker.current_state == GAME_STATE_SETTING_UP)
		for(var/mob/living/silicon/robot/R in GLOB.silicon_mobs)
			if(R.connected_ai)
				continue
			if(R.waiting_for_initial_ai)
				if(latejoin)
					R.connect_job_cyborg()
			else if(!latejoin)
				R.TryConnectToAI()

	if(latejoin)
		announce(AI)

/datum/job/ai/override_latejoin_spawn()
	return TRUE

/datum/job/ai/proc/find_latejoin_network_core()
	for(var/obj/effect/landmark/start/ai/spawn_point in GLOB.start_landmarks_list)
		var/obj/machinery/ai/data_core/destination = spawn_point.free_network_core()
		if(destination)
			return destination
	for(var/obj/machinery/ai/data_core/core as anything in GLOB.data_cores)
		if(QDELETED(core) || !core.released_for_latejoin)
			continue
		// На стартовых точках доступность определяет только сама точка, в том числе для триумвирата.
		if(locate(/obj/effect/landmark/start/ai) in core.loc)
			continue
		if(is_safe_ai_latejoin_location(core) && core.can_accept_latejoin())
			return core

/datum/job/ai/special_check_latejoin(client/C)
	if(!do_special_check || find_latejoin_network_core())
		return TRUE
	for(var/i in GLOB.latejoin_ai_cores)
		var/obj/structure/ai_core/latejoin_inactive/LAI = i
		if(istype(LAI))
			if(LAI.is_available())
				return TRUE
	return FALSE

/datum/job/ai/announce(mob/living/silicon/ai/AI)
	. = ..()
	SSticker.OnRoundstart(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(minor_announce), "ИИ [AI] загружен в свободное ядро в [AREACOORD(AI)]."))

/datum/job/ai/config_check()
	return CONFIG_GET(flag/allow_ai)

