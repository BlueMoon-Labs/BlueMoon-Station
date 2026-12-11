/datum/world_topic
	/// query key
	var/key

	/// can be used with anonymous authentication
	var/anonymous = FALSE

	var/list/required_params = list()
	var/list/list_params = list()
	var/statuscode
	var/response
	var/data
	/// Opt in only before a mutation attempt; failed writes may have taken effect.
	var/retry_safe = FALSE

/datum/world_topic/proc/CheckParams(list/params)
	var/list/missing_params = list()
	var/errorcount = 0

	for(var/param in required_params)
		if(!params[param])
			errorcount++
			missing_params += param

	if(errorcount)
		statuscode = 400
		response = "Bad Request - Missing parameters"
		data = missing_params
		return errorcount
	for(var/param in required_params)
		var/value = params[param]
		if((param in list_params) ? !islist(value) : (!istext(value) || length(value) > TOPIC_PARAM_MAX_LENGTH))
			statuscode = 400
			response = "Bad Request - Invalid [param]"
			return TRUE
	if(("discord_id" in required_params) && !topic_valid_discord_id(params["discord_id"]))
		statuscode = 400
		response = "Bad Request - Invalid Discord ID"
		return TRUE

/proc/topic_valid_discord_id(value)
	if(!istext(value) || !length(value) || length(value) > TOPIC_DISCORD_ID_MAX_LENGTH || copytext(value, 1, 2) == "0")
		return FALSE
	var/static/regex/non_decimal = regex(@"[^0-9]")
	if(non_decimal.Find(value))
		return FALSE
	// The current schema stores snowflakes in signed BIGINT. Compare decimal
	// digits to its limit without rounding the ID through a BYOND float.
	var/max_id = TOPIC_DISCORD_ID_MAX_VALUE
	if(length(value) > length(max_id))
		return FALSE
	if(length(value) == length(max_id))
		for(var/i in 1 to length(max_id))
			var/difference = text2ascii(value, i) - text2ascii(max_id, i)
			if(difference)
				return difference < 0
	return TRUE

/// Serialize link mutations across their SQL waits, including the read/delete pair.
/// The pool cannot pin a transaction to a connection; never issue BEGIN on it.
/datum/world_topic/proc/Execute(list/input)
	var/static/discord_links_busy = FALSE
	if(!(key in list("certify", "certify_ckey", "decertify_ckey", "decertify_discord_id")))
		return Run(input)
	if(discord_links_busy)
		retry_safe = TRUE
		statuscode = 503
		response = "Discord links are being updated. Retry later."
		return
	discord_links_busy = TRUE
	try
		. = Run(input)
	catch(var/exception/error)
		discord_links_busy = FALSE
		throw error
	discord_links_busy = FALSE

/datum/world_topic/proc/Run(list/input)
	// Always returns true; actual details in statuscode, response and data variables
	return TRUE

// API INFO TOPICS

/datum/world_topic/api_get_authed_functions
	key = "api_get_authed_functions"
	anonymous = TRUE

/datum/world_topic/api_get_authed_functions/Run(list/input)
	. = ..()
	var/list/functions = GLOB.topic_tokens[input["auth"]]
	if(functions)
		statuscode = 200
		response = "Authorized functions retrieved"
		data = functions
	else
		statuscode = 401
		response = "Unauthorized - No functions found"
		data = null

// TOPICS

/datum/world_topic/ping
	key = "ping"
	anonymous = TRUE

/datum/world_topic/ping/Run(list/input)
	. = ..()
	statuscode = 200
	response = "Pong!"
	data = length(GLOB.clients)

/datum/world_topic/status
	key = "status"
	anonymous = TRUE

/datum/world_topic/status/Run(list/input)
	. = ..()

	data = list()

	data["mode"] = GLOB.master_mode

	data["round_id"] = null
	if(GLOB.round_id)
		data["round_id"] = GLOB.round_id

	data["enter"] = GLOB.enter_allowed

	data["map_name"] = null
	if(SSmapping.config)
		data["map_name"] = SSmapping.config.map_name

	data["players"] = length(GLOB.clients)

	data["revision"] = GLOB.revdata.commit
	data["revision_date"] = GLOB.revdata.date

	data["round_duration"] = world.time - SSticker.round_start_time

	statuscode = 200
	response = "Status retrieved"

/datum/world_topic/status/authed
	key = "status_authed"
	anonymous = FALSE

/datum/world_topic/status/authed/Run(list/input)
	. = ..()

	var/list/adm = get_admin_counts()
	var/list/presentmins = adm["present"]
	var/list/afkmins = adm["afk"]
	data["admins"] = length(presentmins) + length(afkmins)
	data["gamestate"] = SSticker.current_state

	//Time dilation stats.
	data["time_dilation_current"] = SStime_track.time_dilation_current
	data["time_dilation_avg"] = SStime_track.time_dilation_avg
	data["time_dilation_avg_slow"] = SStime_track.time_dilation_avg_slow
	data["time_dilation_avg_fast"] = SStime_track.time_dilation_avg_fast

	data["mcpu"] = world.map_cpu
	data["cpu"] = world.cpu

/datum/world_topic/certify
	key = "certify"
	required_params = list("identifier", "discord_id")

/datum/world_topic/certify/Run(list/input)
	retry_safe = TRUE
	data = list()

	statuscode = 500
	response = "Something went wrong, address issues."

	var/discord_id = input["discord_id"]

	var/datum/discord_link_record/player_link = SSdiscord.find_discord_link_by_token(input["identifier"])
	if(!player_link)
		statuscode = 500
		response = "Database query failed"
		return

	var/datum/discord_link_record/player_link_timebound = SSdiscord.find_discord_link_by_token(input["identifier"], TRUE)
	if(!player_link_timebound)
		statuscode = 501
		response = "Authentication timed out."
		return

	if(player_link.discord_id)
		statuscode = 503
		response = "Player already authenticated."
		return

	var/datum/discord_link_record/id_player_link = SSdiscord.find_discord_link_by_discord_id(discord_id)
	if(id_player_link)
		statuscode = 504
		response = "Discord ID already verified."
		return

	var/datum/db_query/query = SSdbcore.NewQuery(
		"UPDATE [format_table_name("discord_links")] SET valid = 1, discord_id = :discord_id WHERE one_time_token = :token AND ckey = :ckey AND discord_id IS NULL AND timestamp >= NOW() - INTERVAL 4 HOUR",
		list("discord_id" = discord_id, "token" = input["identifier"], "ckey" = player_link_timebound.ckey)
	)
	retry_safe = FALSE
	var/success = query.Execute()
	var/updated = query.affected
	qdel(query)
	if(!success)
		response = "Database query failed"
		return
	if(!updated)
		statuscode = 409
		response = "Authentication token expired or already used."
		return

	statuscode = 200
	response = "Successfully certified."

/datum/world_topic/certify_by_ckey
	key = "certify_ckey"
	required_params = list("ckey", "discord_id")

/datum/world_topic/certify_by_ckey/Run(list/input)
	retry_safe = TRUE
	data = list()

	statuscode = 500
	response = "Something went wrong, address issues."

	var/discord_id = input["discord_id"]

	var/datum/discord_link_record/player_link = SSdiscord.find_discord_link_by_ckey(input["ckey"])
	if(player_link && player_link.discord_id)
		statuscode = 503
		response = "Player already authenticated."
		return

	var/datum/discord_link_record/id_player_link = SSdiscord.find_discord_link_by_discord_id(discord_id)
	if(id_player_link)
		statuscode = 504
		response = "Discord ID already verified."
		return

	var/datum/db_query/query
	if(player_link)
		query = SSdbcore.NewQuery(
			"UPDATE [format_table_name("discord_links")] SET valid = 1, discord_id = :discord_id WHERE ckey = :ckey AND discord_id IS NULL",
			list("discord_id" = discord_id, "ckey" = input["ckey"])
		)
	else
		query = SSdbcore.NewQuery(
			"INSERT INTO [format_table_name("discord_links")] (ckey, discord_id, valid) VALUES (:ckey, :discord_id, 1)",
			list("ckey" = input["ckey"], "discord_id" = discord_id)
		)

	retry_safe = FALSE
	var/success = query.Execute()
	var/updated = query.affected
	qdel(query)
	if(!success)
		response = "Database query failed"
		return
	if(!updated)
		statuscode = 409
		response = "Player already authenticated."
		return

	statuscode = 200
	response = "Successfully certified."

/datum/world_topic/decertify_by_ckey
	key = "decertify_ckey"
	required_params = list("ckey")

/datum/world_topic/decertify_by_ckey/Run(list/input)
	retry_safe = TRUE
	data = list()

	statuscode = 500
	response = "Something went wrong, address issues."

	var/datum/db_query/lookup = SSdbcore.NewQuery(
		"SELECT CAST(discord_id AS CHAR(25)), ckey FROM [format_table_name("discord_links")] WHERE ckey = :ckey AND discord_id IS NOT NULL ORDER BY timestamp DESC",
		list("ckey" = input["ckey"])
	)
	if(!lookup.Execute())
		qdel(lookup)
		response = "Database lookup failed."
		return
	if(!lookup.NextRow())
		qdel(lookup)
		statuscode = 501
		response = "No linked Discord."
		return
	var/discord_id = lookup.item[1]
	var/player_ckey = lookup.item[2]
	qdel(lookup)

	// Execute holds the mutation lock: a new confirmed link cannot appear here.
	// Leave unconfirmed tokens alone, including ones created while the SELECT slept.
	var/datum/db_query/query = SSdbcore.NewQuery(
		"DELETE FROM [format_table_name("discord_links")] WHERE ckey = :ckey AND discord_id IS NOT NULL",
		list("ckey" = player_ckey)
	)
	retry_safe = FALSE
	var/success = query.Execute()
	var/removed = query.affected
	qdel(query)
	if(!success)
		response = "Database query failed"
		return
	if(!removed)
		statuscode = 409
		response = "Discord link changed during decertification."
		return

	data["discord_id"] = discord_id
	data["ckey"] = player_ckey
	statuscode = 200
	response = "Decertification successful."

/datum/world_topic/decertify_by_discord_id
	key = "decertify_discord_id"
	required_params = list("discord_id")

/datum/world_topic/decertify_by_discord_id/Run(list/input)
	retry_safe = TRUE
	data = list()

	statuscode = 500
	response = "Something went wrong, address issues."

	var/discord_id = input["discord_id"]

	var/datum/discord_link_record/player_link = SSdiscord.find_discord_link_by_discord_id(discord_id)
	if(!player_link)
		statuscode = 500
		response = "Database lookup failed."
		return

	var/datum/db_query/query = SSdbcore.NewQuery(
		"DELETE FROM [format_table_name("discord_links")] WHERE ckey = :ckey AND discord_id = :discord_id",
		list("ckey" = player_link.ckey, "discord_id" = discord_id)
	)
	retry_safe = FALSE
	var/success = query.Execute()
	var/removed = query.affected
	qdel(query)
	if(!success)
		response = "Database query failed"
		return
	if(!removed)
		statuscode = 409
		response = "Discord link changed during decertification."
		return

	data["discord_id"] = player_link.discord_id
	data["ckey"] = player_link.ckey
	statuscode = 200
	response = "Decertification successful."

/datum/world_topic/lookup_discord_id
	key = "lookup_discord_id"
	required_params = list("discord_id")

/datum/world_topic/lookup_discord_id/Run(list/input)
	data = list()

	statuscode = 500
	response = "Something went wrong, address issues."

	var/discord_id = input["discord_id"]

	var/datum/discord_link_record/player_link = SSdiscord.find_discord_link_by_discord_id(discord_id)
	if(!player_link)
		statuscode = 501
		response = "No linked Discord."
		return

	data["ckey"] = player_link.ckey
	data["discord_id"] = player_link.discord_id
	if(input["additional"])
		request_additional_data(data)
	statuscode = 200
	response = "Lookup successful."

/datum/world_topic/ban
	key = "ban_ckey"
	required_params = list("ckey", "ban_data")
	list_params = list("ban_data")
	var/datum/admins/our_solution

/datum/world_topic/ban/New()
	our_solution = new (forced_holder = TRUE)

/datum/world_topic/ban/Destroy()
	QDEL_NULL(our_solution)
	return ..()

/datum/world_topic/ban/CheckParams(list/params)
	if(..())
		return TRUE
	var/list/ban_data = params["ban_data"]
	var/valid = istext(ban_data["ckey"]) && length(ban_data["ckey"]) && length(ban_data["ckey"]) <= TOPIC_CKEY_MAX_LENGTH && ban_data["ckey"] == ckey(ban_data["ckey"]) && ban_data["ckey"] == params["ckey"]
	valid = valid && istext(ban_data["reason"]) && length(ban_data["reason"]) && length(ban_data["reason"]) <= TOPIC_REASON_MAX_LENGTH
	valid = valid && topic_valid_discord_id(ban_data["admin_id"])
	for(var/field in list("bantype", "duration"))
		var/value = ban_data[field]
		if(istext(value) && length(value) <= TOPIC_NUMBER_MAX_LENGTH)
			value = text2num(value)
		if(!isnum(value) || !IS_FINITE(value))
			valid = FALSE
	if(!isnull(ban_data["severity"]) && !(ban_data["severity"] in list("None", "Minor", "Medium", "High")))
		valid = FALSE
	if(!isnull(ban_data["job"]))
		var/list/jobs = ban_data["job"]
		if(!islist(jobs) || length(jobs) > TOPIC_JOBS_MAX_COUNT)
			valid = FALSE
		else
			for(var/job in jobs)
				if(!istext(job) || !length(job) || length(job) > TOPIC_JOB_MAX_LENGTH)
					valid = FALSE
	if(!valid)
		statuscode = 400
		response = "Bad Request - Invalid ban data"
		return TRUE

/datum/world_topic/ban/Run(list/input)
	data = list()

	statuscode = 500
	response = "Something went wrong, address issues."

	var/list/ban_data = input["ban_data"]
	if(!islist(ban_data))
		statuscode = 400
		response = "Bad Request - Invalid ban data"
		return
	// Make sure we got NUMBERS
	ban_data = ban_data.Copy()
	if(istext(ban_data["bantype"]))
		ban_data["bantype"] = text2num(ban_data["bantype"])
	if(istext(ban_data["duration"]))
		ban_data["duration"] = text2num(ban_data["duration"])
	var/mob/playermob
	for(var/mob/M in GLOB.player_list)
		if(M.ckey == ban_data["ckey"])
			if(!playermob || M.client) // prioritise mobs with a client to stop the 'oops the dead body with no client got forwarded'
				playermob = M

	if(ban_data["job"])
		var/list/joblist = list()
		for(var/name in ban_data["job"])
			switch (name)
				if("commanddept")
					joblist += GLOB.command_positions
				if("securitydept")
					joblist += GLOB.security_positions
				if("engineeringdept")
					joblist += GLOB.engineering_positions
				if("medicaldept")
					joblist += GLOB.medical_positions
				if("sciencedept")
					joblist += GLOB.science_positions
				if("supplydept")
					joblist += GLOB.supply_positions
				if("civiliandept")
					joblist += GLOB.civilian_positions
				if("lawdept")
					joblist += GLOB.law_positions
				if("nonhumandept")
					joblist += GLOB.nonhuman_positions
				if("ghostroles")
					joblist += list(ROLE_PAI, ROLE_POSIBRAIN, ROLE_DRONE , ROLE_DEATHSQUAD, ROLE_LAVALAND, ROLE_SENTIENCE)
				if("teamantags")
					joblist += list(ROLE_OPERATIVE, ROLE_REV, ROLE_CULTIST, ROLE_SERVANT_OF_RATVAR, ROLE_ABDUCTOR, ROLE_ALIEN, ROLE_FAMILIES)
				if("convertantags")
					joblist += list(ROLE_REV, ROLE_CULTIST, ROLE_SERVANT_OF_RATVAR, ROLE_ALIEN)
				if("otherroles")
					joblist += list(ROLE_MIND_TRANSFER)
				else
					joblist += name

		var/list/notbannedlist = list()
		if(playermob)
			for(var/job in joblist)
				if(!jobban_isbanned(playermob, job))
					notbannedlist += job
		else
			notbannedlist = joblist

		if(!length(notbannedlist))
			return

		var/ban_time_text = ban_data["duration"] > 0 ? "for [ban_data["duration"]] minutes" : " permamently"
		var/msg
		for(var/job in notbannedlist)
			var/result_of_run = our_solution.DB_ban_record(ban_data["bantype"], playermob, ban_data["duration"], ban_data["reason"], job, ban_data["ckey"], forced_holder = TRUE)
			if(result_of_run != TRUE)
				statuscode = 501
				response = result_of_run ? result_of_run : "Failed to apply ban."
				return
			if(playermob?.client)
				jobban_buildcache(playermob.client)
			ban_unban_log_save("[ban_data["admin_id"]] (DISCORD ID) jobbanned [ban_data["ckey"]] from [job] [ban_time_text]. reason: [ban_data["reason"]]")
			log_admin_private("[ban_data["admin_id"]] (DISCORD ID) jobbanned [ban_data["ckey"]] from [job] [ban_time_text].")
			if(!msg)
				msg = job
			else
				msg += ", [job]"
		create_message("note", ban_data["ckey"], null, "Banned  from [msg] - [ban_data["reason"]]", null, null, 0, 0, null, 0, ban_data["severity"] || "None", dont_announce_to_events = TRUE)
		var/safe_jobs = html_encode(msg)
		message_admins("<span class='adminnotice'>[ban_data["admin_id"]] (DISCORD ID) banned [ban_data["ckey"]] from [safe_jobs] [ban_time_text].</span>")
		if(playermob)
			to_chat(playermob, "<span class='boldannounce'><BIG>You have been jobbanned by [ban_data["admin_id"]] (DISCORD ID) from: [safe_jobs]\n[ban_time_text].</BIG></span>")
			to_chat(playermob, "<span class='boldannounce'>The reason is: [html_encode(ban_data["reason"])]</span>")

		GLOB.bot_event_sending_que += list(list(
			"type" = "ban_a",
			"title" = ban_data["duration"] > 0 ? "Блокировка Роли" : "Пермаментная Блокировка Роли",
			"player" = ban_data["ckey"],
			"admin" = ban_data["admin_id"],
			"reason" = ban_data["reason"],
			"banduration" = ban_data["duration"] > 0 ? ban_data["duration"] : null,
			"bantimestamp" = SQLtime(),
			"round" = GLOB.round_id,
			"additional_info" = list("ban_job" = msg)
		))

	else
		var/result_of_run = our_solution.DB_ban_record(ban_data["bantype"], playermob, ban_data["duration"], ban_data["reason"], null, ban_data["ckey"], forced_holder = TRUE)
		if(result_of_run != TRUE)
			statuscode = 501
			response = result_of_run ? result_of_run : "Failed to apply ban."
			return
		var/ban_time_text = ban_data["duration"] > 0 ? "For [ban_data["duration"]] minutes." : "This is a permanent ban."
		ban_unban_log_save("[ban_data["admin_id"]] (DISCORD ID) has banned [ban_data["ckey"]].\nReason: [ban_data["reason"]]\n[ban_time_text]")
		log_admin_private("[ban_data["admin_id"]] (DISCORD ID) has banned [ban_data["ckey"]].\nReason: [ban_data["reason"]]\n[ban_time_text]")
		create_message("note", ban_data["ckey"], null, ban_data["reason"], null, null, 0, 0, null, 0, ban_data["severity"] || "None", dont_announce_to_events = TRUE)
		if(playermob)
			qdel(playermob.client)

		GLOB.bot_event_sending_que += list(list(
			"type" = "ban_a",
			"title" = ban_data["duration"] > 0 ? "Блокировка" : "Пермаментная Блокировка",
			"player" = ban_data["ckey"],
			"admin" = ban_data["admin_id"],
			"reason" = ban_data["reason"],
			"banduration" = ban_data["duration"] > 0 ? ban_data["duration"] : null,
			"bantimestamp" = SQLtime(),
			"round" = GLOB.round_id,
			"additional_info" = list()
		))

	statuscode = 200
	response = "Ban successful."

/datum/world_topic/lookup_ckey
	key = "lookup_ckey"
	required_params = list("ckey")

/datum/world_topic/lookup_ckey/Run(list/input)
	data = list()

	statuscode = 500
	response = "Something went wrong, address issues."

	var/datum/db_query/query_player_ckey = SSdbcore.NewQuery({"
		SELECT ckey
		FROM [format_table_name("player")]
		WHERE ckey LIKE :ckey"},
		list("ckey" = input["ckey"])
	)

	var/seen_before
	if(query_player_ckey.warn_execute())
		seen_before = query_player_ckey.NextRow()

	var/datum/discord_link_record/player_link = SSdiscord.find_discord_link_by_ckey(input["ckey"])
	if(!player_link && !seen_before)
		statuscode = 501
		response = "Not found player."
		qdel(query_player_ckey)
		return

	data["ckey"] = player_link ? player_link.ckey : query_player_ckey.item[1]
	data["discord_id"] = player_link ? player_link.discord_id : FALSE
	qdel(query_player_ckey)
	if(input["additional"])
		request_additional_data(data)
	statuscode = 200
	response = "Lookup successful."

/proc/request_additional_data(list/data)
	//BANS
	var/datum/db_query/query_search_bans = SSdbcore.NewQuery({"
		SELECT id, bantime, bantype, reason, job, duration, expiration_time, IFNULL((SELECT byond_key FROM [format_table_name("player")] WHERE [format_table_name("player")].ckey = [format_table_name("ban")].ckey), ckey), IFNULL((SELECT byond_key FROM [format_table_name("player")] WHERE [format_table_name("player")].ckey = [format_table_name("ban")].a_ckey), a_ckey), unbanned, IFNULL((SELECT byond_key FROM [format_table_name("player")] WHERE [format_table_name("player")].ckey = [format_table_name("ban")].unbanned_ckey), unbanned_ckey), unbanned_datetime, edits, round_id
		FROM [format_table_name("ban")]
		WHERE ckey = :ckey ORDER BY bantime"}, list("ckey" = data["ckey"]))
	if(query_search_bans.Execute())
		data["bans"] = list()
		while(query_search_bans.NextRow())
			if(query_search_bans.item[10])
				continue

			data["bans"] += list(list(
				"bantime" = query_search_bans.item[2],
				"bantype"  = query_search_bans.item[3],
				"reason" = query_search_bans.item[4],
				"job" = query_search_bans.item[5],
				"duration" = query_search_bans.item[6],
				"expiration" = query_search_bans.item[7],
				"round_id" = query_search_bans.item[14]
			))
	qdel(query_search_bans)

	//NOTES
	var/datum/db_query/query_get_messages = SSdbcore.NewQuery({"
		SELECT
			IFNULL((SELECT byond_key FROM [format_table_name("player")] WHERE ckey = adminckey), adminckey),
			text,
			timestamp,
			IFNULL((SELECT byond_key FROM [format_table_name("player")] WHERE ckey = lasteditor), lasteditor)
		FROM [format_table_name("messages")]
		WHERE type = :type
		AND deleted = 0
		AND (expire_timestamp > NOW() OR expire_timestamp IS NULL)
		AND targetckey = :targetckey)
	"}, list("targetckey" = data["ckey"]))
	if(query_get_messages.Execute())
		data["notes"] = list()
		while(query_get_messages.NextRow())
			data["notes"] += list(list(
				"admin_key" = query_get_messages.item[1],
				"text" = query_get_messages.item[2],
				"timestamp" = query_get_messages.item[3],
				"editor_key" = query_get_messages.item[4]
			))
	qdel(query_get_messages)

	var/datum/db_query/exp_read = SSdbcore.NewQuery(
		"SELECT job, minutes FROM [format_table_name("role_time")] WHERE ckey = :ckey",
		list("ckey" = data["ckey"])
	)
	if(exp_read.Execute())
		var/list/play_records = list()
		data["playtimes"] = play_records
		while(exp_read.NextRow())
			play_records[exp_read.item[1]] = text2num(exp_read.item[2])
	qdel(exp_read)

GLOBAL_LIST_EMPTY(bot_event_sending_que)
GLOBAL_LIST_EMPTY(bot_ooc_sending_que)
GLOBAL_LIST_EMPTY(bot_asay_sending_que)
GLOBAL_LIST_EMPTY(jobban_bot_batch_global)

/datum/world_topic/receive_info
	key = "receive_info"

/datum/world_topic/receive_info/Run(list/input)
	data = list()
	if(!length(GLOB.bot_event_sending_que) && !length(GLOB.bot_ooc_sending_que) && !length(GLOB.bot_asay_sending_que))
		statuscode = 501
		response = "No events pool."
		return

	//Yeah, we can use /datum/http_request, but nuh... it's less fun.
	data["events"] = GLOB.bot_event_sending_que
	data["ooc"] = GLOB.bot_ooc_sending_que
	data["admin"] = GLOB.bot_asay_sending_que
	GLOB.bot_event_sending_que = list()
	GLOB.bot_ooc_sending_que = list()
	GLOB.bot_asay_sending_que = list()
	statuscode = 200
	response = "Events sent."

/datum/world_topic/send_info
	key = "send_info"
	required_params = list("data")
	list_params = list("data")

/datum/world_topic/send_info/CheckParams(list/params)
	if(..())
		return TRUE
	var/list/bot_data = params["data"]
	for(var/channel in list("ooc", "admin"))
		if(isnull(bot_data[channel]))
			continue
		var/list/messages = bot_data[channel]
		if(!islist(messages) || length(messages) > TOPIC_MESSAGES_MAX_COUNT)
			statuscode = 400
			response = "Bad Request - Invalid message channel"
			return TRUE
		for(var/list/message as anything in messages)
			if(!islist(message) || !istext(message["author"]) || !length(message["author"]) || length(message["author"]) > TOPIC_AUTHOR_MAX_LENGTH || !istext(message["message"]) || length(message["message"]) > TOPIC_MESSAGE_MAX_LENGTH)
				statuscode = 400
				response = "Bad Request - Invalid message"
				return TRUE

/proc/topic_bot_chat_line(list/message, admin = FALSE)
	var/author = html_encode(message["author"])
	var/text = sanitize(message["message"])
	if(admin)
		return "<span class='adminsay'><span class='prefix'>DISCORD ADMIN:</span> <EM>[author]</EM>: <span class='message linkify'>[text]</span></span>"
	return "<span class='ooc'><span class='prefix'>DISCORD OOC:</span> <EM>[author]:</EM> <span class='message linkify'>[text]</span></span>"

/datum/world_topic/send_info/Run(list/input)
	data = list()

	var/list/bot_data = input["data"]
	if(!istype(bot_data) || !length(bot_data))
		statuscode = 403
		response = "Wrong data"
		return

	if(bot_data["ooc"])
		for(var/list/data in bot_data["ooc"])
			var/msg = topic_bot_chat_line(data)
			for(var/client/C in GLOB.clients)
				if(C.prefs.chat_toggles & CHAT_OOC)
					to_chat(C, msg)

	if(bot_data["admin"])
		for(var/list/data in bot_data["admin"])
			to_chat(GLOB.admins, topic_bot_chat_line(data, TRUE), confidential = TRUE)

	statuscode = 200
	response = "Events received."
