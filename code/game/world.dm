#define RESTART_COUNTER_PATH "data/round_counter.txt"

GLOBAL_VAR(restart_counter)

/// VmSize на входе в /world/New(), в мегабайтах; null - замер недоступен (Windows, /proc).
/// Всё, что было потрачено до этой отметки, - это .dmb, типовые таблицы и глобалки DM.
GLOBAL_VAR(world_new_entry_vsz_mb)

GLOBAL_VAR(topic_status_lastcache)
GLOBAL_LIST(topic_status_cache)

//This happens after the Master subsystem new(s) (it's a global datum)
//So subsystems globals exist, but are not initialised

/world/New()
	// Первая строка DM во всём раунде. Замер ЗДЕСЬ отрезает то, что уже потрачено до неё -
	// загрузку .dmb, типовые таблицы и инициализацию глобальных переменных DM, - от всего,
	// что делает мир дальше. По внешнему стенду (раунд 10108) это 696 МБ, около четверти
	// базы, и внутрь этой цифры никто ни разу не заглядывал: до /world/New() поставить метку
	// в DM негде в принципе. Логировать сразу нельзя (GLOB.world_runtime_log ещё null, а
	// world.log до SetupLogs() смотрит не в раунд), поэтому число едет в глобалку, а печатает
	// его SStime_track.log_process_memory_environment().
	GLOB.world_new_entry_vsz_mb = get_process_memory_mb()?["vsz"]
	var/dll = GetConfig("env", "AUXTOOLS_DEBUG_DLL")
	if (dll)
		LIBCALL(dll, "auxtools_init")()
		enable_debugging()

#ifdef USE_BYOND_TRACY
	#warn USE_BYOND_TRACY is enabled
	init_byond_tracy()
#endif

	world.Profile(PROFILE_START)
	log_world("World loaded at [TIME_STAMP("hh:mm:ss", FALSE)]!")

	GLOB.config_error_log = GLOB.world_manifest_log = GLOB.world_pda_log = GLOB.world_job_debug_log = GLOB.sql_error_log = GLOB.world_href_log = GLOB.world_runtime_log = GLOB.world_attack_log = GLOB.world_game_log = "data/logs/config_error.[GUID()].log" //temporary file used to record errors with loading config, moved to log directory once logging is set bl

	log_world("World loaded at [TIME_STAMP("hh:mm:ss", FALSE)]!")

	make_datum_references_lists()	//initialises global lists for referencing frequently used datums (so that we only ever do it once)

	GLOB.harddel_log = GLOB.world_game_log

	GLOB.revdata = new

	InitTgs()

	config.Load(params[OVERRIDE_CONFIG_DIRECTORY_PARAMETER])

	load_admins()
	//load_mentors() BLUEMOON EDIT

	//SetupLogs depends on the RoundID, so lets check
	//DB schema and set RoundID if we can
	SSdbcore.CheckSchemaVersion()
	SSdbcore.SetRoundID()
	SetupLogs()

	var/verb_scan_started = REALTIMEOFDAY
	GLOB.max_verb_proc_id = scan_verb_proc_ids()
	log_world("Вербы: самый большой id проца [GLOB.max_verb_proc_id] из [MAX_VERB_PROC_ID], не вызываются: [length(GLOB.uncallable_verbs)], обход [(REALTIMEOFDAY - verb_scan_started) * 100] мс")

#ifndef USE_CUSTOM_ERROR_HANDLER
	world.log = file("[GLOB.log_directory]/dd.log")
#else
	if (TgsAvailable())
		world.log = file("[GLOB.log_directory]/dd.log") //not all runtimes trigger world/Error, so this is the only way to ensure we can see all of them.
#endif

	LoadVerbs(/datum/verbs/menu)

	GLOB.timezoneOffset = text2num(time2text(0,"hh")) * 36000

	if(fexists(RESTART_COUNTER_PATH))
		GLOB.restart_counter = text2num(trim(file2text(RESTART_COUNTER_PATH)))
		fdel(RESTART_COUNTER_PATH)

	fdel(PERSONAL_MUSIC_BOX_UPLOAD_DIR)

	if(NO_INIT_PARAMETER in params)
		return

	LoadBans()
	if(CONFIG_GET(flag/sql_donators))
		load_donators_from_db()
	initialize_global_loadout_items()
	initialize_global_whitelist_cache()
	reload_custom_roundstart_items_list()//Cit change - loads donator items. Remind me to remove when I port over bay's loadout system

	// Читается до Master.Initialize(): инициализация подсистем сама начинает переписывать
	// чёрный ящик, и улика прошлого запуска пропала бы, не попав в лог.
	mc_state_report_previous()

	Master.Initialize(10, FALSE, TRUE)

	#ifdef UNIT_TESTS
	HandleTestRun()
	#endif

/world/proc/InitTgs()
	TgsNew(new /datum/tgs_event_handler/impl, TGS_SECURITY_TRUSTED)
	GLOB.revdata.load_tgs_info()

/world/proc/HandleTestRun()
	//trigger things to run the whole process
	Master.sleep_offline_after_initializations = FALSE
	SSticker.start_immediately = TRUE
	CONFIG_SET(number/round_end_countdown, 0)
	var/datum/callback/cb
#ifdef UNIT_TESTS
	// Unit tests exercise Dynamic/Director state and must not depend on an
	// unattended lobby vote picking the right mode. force_gamemode also marks
	// the vote as complete, so ticker can enter setup immediately.
	SSticker.force_gamemode("dynamic")
	cb = CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(RunUnitTestsWhenReady))
	SSticker.OnRoundstart(cb)
#else
	cb = VARSET_CALLBACK(SSticker, force_ending, TRUE)
	SSticker.OnRoundstart(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(_addtimer), cb, 10 SECONDS))
#endif

/world/proc/SetupLogs()
	var/override_dir = params[OVERRIDE_LOG_DIRECTORY_PARAMETER]
	if(!override_dir)
		var/realtime = world.realtime
		var/texttime = time2text(realtime, "YYYY/MM/DD")
		GLOB.log_directory = "data/logs/[texttime]/round-"
		GLOB.picture_logging_prefix = "L_[time2text(realtime, "YYYYMMDD")]_"
		GLOB.picture_log_directory = "data/picture_logs/[texttime]/round-"
		if(GLOB.round_id)
			GLOB.log_directory += "[GLOB.round_id]"
			GLOB.picture_logging_prefix += "R_[GLOB.round_id]_"
			GLOB.picture_log_directory += "[GLOB.round_id]"
		else
			var/timestamp = replacetext(TIME_STAMP("hh:mm:ss", FALSE), ":", ".")
			GLOB.log_directory += "[timestamp]"
			GLOB.picture_log_directory += "[timestamp]"
			GLOB.picture_logging_prefix += "T_[timestamp]_"
	else
		GLOB.log_directory = "data/logs/[override_dir]"
		GLOB.picture_logging_prefix = "O_[override_dir]_"
		GLOB.picture_log_directory = "data/picture_logs/[override_dir]"

	GLOB.world_game_log = "[GLOB.log_directory]/game.log"
	GLOB.world_suspicious_login_log = "[GLOB.log_directory]/suspicious_logins.log"
	GLOB.world_mecha_log = "[GLOB.log_directory]/mecha.log"
	GLOB.world_virus_log = "[GLOB.log_directory]/virus.log"
	GLOB.world_asset_log = "[GLOB.log_directory]/asset.log"
	GLOB.world_attack_log = "[GLOB.log_directory]/attack.log"
	GLOB.world_victim_log = "[GLOB.log_directory]/victim.log"
	GLOB.world_econ_log = "[GLOB.log_directory]/econ.log"
	GLOB.world_hfr_log = "[GLOB.log_directory]/hfr.log"
	GLOB.world_grief_log = "[GLOB.log_directory]/grief.log"
	GLOB.world_pda_log = "[GLOB.log_directory]/pda.log"
	GLOB.world_telecomms_log = "[GLOB.log_directory]/telecomms.log"
	GLOB.world_manifest_log = "[GLOB.log_directory]/manifest.log"
	GLOB.world_href_log = "[GLOB.log_directory]/hrefs.log"
	GLOB.sql_error_log = "[GLOB.log_directory]/sql.log"
	GLOB.world_qdel_log = "[GLOB.log_directory]/qdel.log"
	GLOB.world_map_error_log = "[GLOB.log_directory]/map_errors.log"
	GLOB.world_runtime_log = "[GLOB.log_directory]/runtime.log"
	GLOB.query_debug_log = "[GLOB.log_directory]/query_debug.log"
	GLOB.world_job_debug_log = "[GLOB.log_directory]/job_debug.log"
	GLOB.world_paper_log = "[GLOB.log_directory]/paper.log"
	GLOB.tgui_log = "[GLOB.log_directory]/tgui.log"
	GLOB.subsystem_log = "[GLOB.log_directory]/subsystem.log"
	GLOB.reagent_log = "[GLOB.log_directory]/reagents.log"
	GLOB.world_crafting_log = "[GLOB.log_directory]/crafting.log"
	GLOB.click_log = "[GLOB.log_directory]/click.log"
	GLOB.admin_log = "[GLOB.log_directory]/admin_log.log"
	GLOB.uplink_log = "[GLOB.log_directory]/uplink.log"

#ifdef UNIT_TESTS
	GLOB.test_log = "[GLOB.log_directory]/tests.log"
	start_log(GLOB.test_log)
#endif
#ifdef TESTING
	GLOB.ai_trace_log = "[GLOB.log_directory]/ai_trace.log"
	start_log(GLOB.ai_trace_log)
#endif
	GLOB.harddel_log = "[GLOB.log_directory]/harddels.log"
	start_log(GLOB.harddel_log)
	start_log(GLOB.world_game_log)
	start_log(GLOB.world_attack_log)
	start_log(GLOB.world_pda_log)
	start_log(GLOB.world_telecomms_log)
	start_log(GLOB.world_manifest_log)
	start_log(GLOB.world_href_log)
	start_log(GLOB.world_qdel_log)
	start_log(GLOB.world_runtime_log)
	start_log(GLOB.world_job_debug_log)
	start_log(GLOB.tgui_log)
	start_log(GLOB.subsystem_log)
	start_log(GLOB.reagent_log)
	start_log(GLOB.world_crafting_log)
	start_log(GLOB.click_log)
	start_log(GLOB.world_hfr_log)
	start_log(GLOB.world_grief_log)

	var/latest_changelog = file("[global.config.directory]/../html/changelogs/archive/" + time2text(world.timeofday, "YYYY-MM") + ".yml")
	GLOB.changelog_hash = fexists(latest_changelog) ? md5(latest_changelog) : 0 //for telling if the changelog has changed recently
	GLOB.changelog_latest_date = changelog_latest_entry_date()
	if(fexists(GLOB.config_error_log))
		fcopy(GLOB.config_error_log, "[GLOB.log_directory]/config_error.log")
		fdel(GLOB.config_error_log)

	if(GLOB.round_id)
		log_game("Round ID: [GLOB.round_id]")

	// This was printed early in startup to the world log and config_error.log,
	// but those are both private, so let's put the commit info in the runtime
	// log which is ultimately public.
	log_runtime(GLOB.revdata.get_log_message())

/world/Topic(T, addr, master, key)
	TGS_TOPIC	//redirect to server tools if necessary

	var/static/datum/topic_request_cache/request_cache = new
	var/list/response = list()

	if(length(T) > CONFIG_GET(number/topic_max_size))
		response["statuscode"] = 413
		response["response"] = "Payload too large"
		return json_encode(response)

	var/logging = CONFIG_GET(flag/log_world_topic)
	var/topic_decoded = rustg_url_decode(T)
	if(!rustg_json_is_valid(topic_decoded))
		if(logging)
			log_topic("Rejected invalid JSON ([length(topic_decoded)] bytes), from:[addr]")
		// Fallback check for spacestation13.com requests
		if(topic_decoded == "status")
			return list2params(list("players" = length(GLOB.clients)))
		response["statuscode"] = 400
		response["response"] = "Bad Request - Invalid JSON format"
		return json_encode(response)

	// Корректные JSON-скаляры и массивы не являются объектами запроса API.
	if(copytext(trim(topic_decoded), 1, 2) != "{")
		response["statuscode"] = 400
		response["response"] = "Bad Request - Expected a JSON object"
		return json_encode(response)
	var/list/params
	try
		params = json_decode(topic_decoded)
	catch
		response["statuscode"] = 400
		response["response"] = "Bad Request - Invalid JSON object"
		return json_encode(response)
	if(!islist(params))
		response["statuscode"] = 400
		response["response"] = "Bad Request - Expected a JSON object"
		return json_encode(response)
	for(var/field in list("query", "auth", "source"))
		if(!istext(params[field]) || !length(params[field]) || length(params[field]) > TOPIC_PARAM_MAX_LENGTH)
			response["statuscode"] = 400
			response["response"] = "Bad Request - Invalid [field]"
			return json_encode(response)
	var/req_id = params["req_id"]
	if(!isnull(req_id) && ((!istext(req_id) && !isnum(req_id)) || !length("[req_id]") || length("[req_id]") > TOPIC_REQUEST_ID_MAX_LENGTH))
		response["statuscode"] = 400
		response["response"] = "Bad Request - Invalid request ID"
		return json_encode(response)
	params["addr"] = addr
	var/query = params["query"]
	var/auth = params["auth"]
	var/source = params["source"]

	if(logging)
		var/list/censored_params = params.Copy()
		censored_params["auth"] = "<redacted>"
		log_topic("\"[json_encode(censored_params)]\", from:[addr], master:[master], key:[key]")

	response["req_id"] = req_id

	if(!source)
		response["statuscode"] = 400
		response["response"] = "Bad Request - No source specified"
		return json_encode(response)

	if(!query)
		response["statuscode"] = 400
		response["response"] = "Bad Request - No endpoint specified"
		return json_encode(response)

	if(!LAZYACCESS(GLOB.topic_tokens["[auth]"], "[query]"))
		response["statuscode"] = 401
		response["response"] = "Unauthorized - Bad auth"
		return json_encode(response)

	var/datum/world_topic/command = GLOB.topic_commands["[query]"]
	if(!command)
		response["statuscode"] = 501
		response["response"] = "Not Implemented"
		return json_encode(response)

	// Только запросы с допустимым токеном занимают место в ограниченном кэше повторов.
	if(!isnull(req_id))
		var/reservation = request_cache.reserve(addr, auth, "[req_id]")
		if(reservation != TOPIC_REQUEST_RESERVED)
			response["statuscode"] = reservation == TOPIC_REQUEST_DUPLICATE ? 202 : 503
			response["response"] = reservation == TOPIC_REQUEST_DUPLICATE ? "Bad Request - Already handled" : "Service Unavailable - Request cache busy"
			return json_encode(response)

	// Запросы к БД могут приостанавливать обработчик: данные ответа у каждого запроса свои.
	var/command_type = command.type
	command = new command_type()
	if(command.CheckParams(params))
		if(!isnull(req_id))
			request_cache.finish(addr, auth, "[req_id]", retry_safe = TRUE)
	else
		try
			command.Execute(params)
		catch(var/exception/error)
			// A runtime may follow a partial mutation. Release the active slot,
			// but retain duplicate protection instead of retrying blindly.
			if(!isnull(req_id))
				request_cache.finish(addr, auth, "[req_id]")
			qdel(command)
			throw error
		if(!isnull(req_id))
			request_cache.finish_command(addr, auth, "[req_id]", command)
	response["statuscode"] = command.statuscode
	response["response"] = command.response
	response["data"] = command.data
	qdel(command)
	return json_encode(response)

/world/proc/AnnouncePR(announcement, list/payload)
	var/static/list/PRcounts = list()	//PR id -> number of times announced this round
	var/id = "[payload["pull_request"]["id"]]"
	if(!PRcounts[id])
		PRcounts[id] = 1
	else
		++PRcounts[id]
		if(PRcounts[id] > PR_ANNOUNCEMENTS_PER_ROUND)
			return

	var/final_composed = "<span class='announce'>PR: [announcement]</span>"
	for(var/client/C in GLOB.clients)
		C.AnnouncePR(final_composed)

/world/proc/FinishTestRun()
	set waitfor = FALSE
	var/list/fail_reasons
	if(GLOB)
		if(GLOB.total_runtimes != 0)
			fail_reasons = list("Total runtimes: [GLOB.total_runtimes]")
#ifdef UNIT_TESTS
		if(GLOB.failed_any_test)
			LAZYADD(fail_reasons, "Unit Tests failed!")
#endif
		if(!GLOB.log_directory)
			LAZYADD(fail_reasons, "Missing GLOB.log_directory!")
	else
		fail_reasons = list("Missing GLOB!")
	if(!fail_reasons)
		text2file("Success!", "[GLOB.log_directory]/clean_run.lk")
	else
		log_world("Test run failed!\n[fail_reasons.Join("\n")]")
	sleep(0)	//yes, 0, this'll let Reboot finish and prevent byond memes
	qdel(src)	//shut it down

/world/Reboot(reason = 0, fast_track = FALSE)
	// Таймеры сброса после ребута не фиерят - буферы одиночных префов сбрасываем здесь.
	flush_pending_single_prefs()
	if (reason || fast_track) //special reboot, do none of the normal stuff
		if(SSreplay?.recording)
			SSreplay.Shutdown()
		if (usr)
			log_admin("[key_name(usr)] Has requested an immediate world restart via client side debugging tools")
			message_admins("[key_name_admin(usr)] Has requested an immediate world restart via client side debugging tools")
		to_chat(world, "<span class='boldannounce'>Rebooting World immediately due to host request.</span>")
	else
		to_chat(world, "<span class='boldannounce'>Rebooting world...</span>")
		Master.Shutdown()	//run SS shutdowns
	// Ребут по чужой воле (BYOND "Out of resources!") - это краш, а не завершение раунда:
	// ни пометки в GracefulEnding.json, ни метки в чёрном ящике, иначе улику некому будет
	// предъявить. Админский Hardest Restart и клиентский дебаг-рестарт сюда не попадают:
	// причину обрыва взводит только обработчик ошибки.
	if(!GLOB?.mc_state_death_cause)
		SSpersistence.RecordGracefulEnding() // BLUEMOON ADD - система запоминает, успешно ли завершился прошлый раунд, или крашнулся
	// Петля МК на пути reason/fast_track остаётся живой (Master.Shutdown() не звался) и
	// продолжает писать сводку, пока TgsReboot() спит на world.Export. Замораживаем запись,
	// иначе метка штатного завершения будет затёрта снимком и старт отчитается ложным крахом.
	if(Master)
		Master.state_snapshot_frozen = TRUE
	mc_state_mark_clean("world.Reboot(reason = [reason], fast_track = [fast_track])")

	TgsReboot()

	#ifdef UNIT_TESTS
	FinishTestRun()
	return
	#endif

	if(TgsAvailable())
		var/do_hard_reboot
		// check the hard reboot counter
		var/ruhr = CONFIG_GET(number/rounds_until_hard_restart)
		switch(ruhr)
			if(-1)
				do_hard_reboot = FALSE
			if(0)
				do_hard_reboot = TRUE
			else
				if(GLOB.restart_counter >= ruhr)
					do_hard_reboot = TRUE
				else
					text2file("[++GLOB.restart_counter]", RESTART_COUNTER_PATH)
					do_hard_reboot = FALSE

		if(do_hard_reboot)
			log_world("World hard rebooted at [TIME_STAMP("hh:mm:ss", FALSE)]")
			shutdown_logging() // See comment below.
			var/debug_server = world.GetConfig("env", "AUXTOOLS_DEBUG_DLL")
			if (debug_server)
				LIBCALL(debug_server, "auxtools_shutdown")()
			TgsEndProcess()
			return ..()

	log_world("World rebooted at [TIME_STAMP("hh:mm:ss", FALSE)]")
	shutdown_logging() // Past this point, no logging procs can be used, at risk of data loss.
	var/debug_server = world.GetConfig("env", "AUXTOOLS_DEBUG_DLL")
	if (debug_server)
		LIBCALL(debug_server, "auxtools_shutdown")()
	..()

/world/Del()
	if(Master)
		Master.state_snapshot_frozen = TRUE
	mc_state_mark_clean("world.Del")
	shutdown_logging() // makes sure the thread is closed before end, else we terminate
	var/debug_server = world.GetConfig("env", "AUXTOOLS_DEBUG_DLL")
	if (debug_server)
		LIBCALL(debug_server, "auxtools_shutdown")()
	..()

/world/proc/update_status()
	. = ""
	if(!config)
		status = "<b>SERVER LOADING OR BROKEN.</b> (18+)"
		return

	game_state = (CONFIG_GET(number/extreme_popcap) && GLOB.clients.len >= CONFIG_GET(number/extreme_popcap))

	// ---Hub title---
	var/servername = CONFIG_GET(string/servername)
	var/stationname = station_name()
	var/defaultstation = CONFIG_GET(string/stationname)
	if(servername || stationname != defaultstation)
		. += (servername ? "<b>[servername]" : "<b>")
		. += (stationname != defaultstation ? "[servername ? " &#8212; " : ""][SSmapping?.config?.map_name || "Station"]</b>\] " : "</b>\] ")

	var/communityname = CONFIG_GET(string/communityshortname)
	var/communitylink = CONFIG_GET(string/communitylink)
	if(communityname)
		. += (communitylink ? "(<a href=\"[communitylink]\">[communityname]</a>) " : "([communityname]) ")

	var/popcap = max(CONFIG_GET(number/extreme_popcap), CONFIG_GET(number/hard_popcap), CONFIG_GET(number/soft_popcap))
	if(popcap)
		. += "([GLOB.clients.len]/[popcap]) "

	. += "(18+)<br>" //This is obligatory forr obvious reasons.

	// ---Hub body---
	var/tagline = (CONFIG_GET(flag/usetaglinestrings) ? pick(GLOB.server_taglines) : CONFIG_GET(string/servertagline))
	if(tagline)
		. += "[tagline]<br>"

	// ---Hub footer---
	. += "\["
	if(SSmapping.config)
		. += "[SSmapping.config.map_name], "
	if(NUM2SECLEVEL(GLOB.security_level))
		. += "[NUM2SECLEVEL(GLOB.security_level)] alert, "

	. += "[get_total_player_count()] playing"

	status = .

/world/proc/update_hub_visibility(new_visibility)
	if(new_visibility == GLOB.hub_visibility)
		return
	GLOB.hub_visibility = new_visibility
	if(GLOB.hub_visibility)
		hub_password = "kMZy3U5jJHSiBQjr"
	else
		hub_password = "SORRYNOPASSWORD"

/world/proc/incrementMaxZ()
	maxz++
	SSmobs.MaxZChanged()
	SSidlenpcpool.MaxZChanged()
	SSmachines.MaxZChanged() //BLUEMOON ADD счётчик бс майнеров на z уровне
	world.refresh_atmos_grid()

/// Auxtools atmos
/world/proc/refresh_atmos_grid()

/world/proc/change_fps(new_value = 20)
	if(new_value <= 0)
		CRASH("change_fps() called with [new_value] new_value.")
	if(fps == new_value)
		return //No change required.

	fps = new_value
	on_tickrate_change()


/world/proc/change_tick_lag(new_value = 0.5)
	if(new_value <= 0)
		CRASH("change_tick_lag() called with [new_value] new_value.")
	if(tick_lag == new_value)
		return //No change required.

	tick_lag = new_value
	on_tickrate_change()


/world/proc/on_tickrate_change()
	SStimer?.reset_buckets()
	// Цена шага выравнивается по тику, а тик только что сменился - самое время
	// сказать, если конфиг движения с новой сеткой не согласуется.
	movement_audit_config_delays()
	// Пол скорости AI-погони тоже кратен тику: fps из конфига применяется ПОСЛЕ
	// инициализации подсистем (master.dm), и без пересчёта здесь GLOB держал бы
	// значение, испечённое на старом tick_lag.
	update_ai_pursuit_speed_floor()

/world/proc/init_byond_tracy()
	var/library

	switch (system_type)
		if (MS_WINDOWS)
			library = "prof.dll"
		if (UNIX)
			library = "libprof.so"
		else
			CRASH("Unsupported platform: [system_type]")

	var/init_result = call_ext(library, "init")("block")
	if (init_result != "0")
		CRASH("Error initializing byond-tracy: [init_result]")
