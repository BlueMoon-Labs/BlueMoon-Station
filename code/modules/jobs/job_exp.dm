GLOBAL_LIST_EMPTY(exp_to_update)
GLOBAL_PROTECT(exp_to_update)

/// Ассоциативное множество "командование плюс ИИ". Раньше это выражение собиралось
/// как GLOB.command_positions | list("AI") в четырёх местах, и каждое из них
/// аллоцировало новый список - а зовут их из цикла по всем работам в LateChoices.
/// Строится лениво: GLOB.command_positions на момент инициализации глобалок может
/// быть ещё не заполнен, а к первому обращению отсюда - уже гарантированно да
/proc/get_command_or_ai_positions()
	var/static/list/command_or_ai
	if(!command_or_ai)
		command_or_ai = list()
		for(var/position in GLOB.command_positions)
			command_or_ai[position] = TRUE
		command_or_ai["AI"] = TRUE
	return command_or_ai

// Procs
/datum/job/proc/required_playtime_remaining(client/C)
	if(!C)
		return FALSE
	if(!CONFIG_GET(flag/use_exp_tracking))
		return FALSE
	if(!SSdbcore.Connect())
		return FALSE
	if(!exp_requirements || !exp_type)
		return FALSE
	if(!job_is_xp_locked(src.title))
		return FALSE
	if(CONFIG_GET(flag/use_exp_restrictions_admin_bypass) && check_rights_for(C,R_ADMIN))
		return FALSE
	var/isexempt = C.prefs.db_flags & DB_FLAG_EXEMPT
	if(isexempt)
		return FALSE
	var/my_exp = C.calc_exp_type(get_exp_req_type())
	var/job_requirement = get_exp_req_amount()
	if(my_exp >= job_requirement)
		return FALSE
	else
		return (job_requirement - my_exp)

/datum/job/proc/get_exp_req_amount()
	if(get_command_or_ai_positions()[title])
		var/uerhh = CONFIG_GET(number/use_exp_restrictions_heads_hours)
		if(uerhh)
			return uerhh * 60
	return exp_requirements

/datum/job/proc/get_exp_req_type()
	if(get_command_or_ai_positions()[title])
		if(CONFIG_GET(flag/use_exp_restrictions_heads_department) && exp_type_department)
			return exp_type_department
	return exp_type

/proc/job_is_xp_locked(jobtitle)
	var/is_command = get_command_or_ai_positions()[jobtitle]
	if(!CONFIG_GET(flag/use_exp_restrictions_heads) && is_command)
		return FALSE
	if(!CONFIG_GET(flag/use_exp_restrictions_other) && !is_command)
		return FALSE
	return TRUE

/client/proc/calc_exp_type(exptype)
	//список только читается - копия была чистой аллокацией на каждый вызов,
	//а вызывают это по разу на каждую работу при открытии окна выбора
	var/list/explist = prefs.exp
	var/amount = 0
	var/list/typelist = GLOB.exp_jobsmap[exptype]
	if(!typelist)
		return -1
	for(var/job in typelist["titles"])
		var/record = explist[job]
		if(record)
			amount += record
	return amount

// todo: port tgui exp
/client/proc/get_exp_report()
	if(!CONFIG_GET(flag/use_exp_tracking))
		return "Отслеживание наигранного времени отключено в настройках сервера."
	var/list/play_records = prefs.exp
	if(!play_records.len)
		set_exp_from_db()
		play_records = prefs.exp
		if(!play_records.len)
			return "Для [key] нет записей о наигранном времени."
	var/return_text = list()
	return_text += "<UL>"
	var/list/exp_data = list()
	for(var/category in SSjob.name_occupations)
		if(play_records[category])
			exp_data[category] = text2num(play_records[category])
		else
			exp_data[category] = 0
	for(var/category in GLOB.exp_specialmap)
		if(category == EXP_TYPE_SPECIAL || category == EXP_TYPE_ANTAG)
			if(GLOB.exp_specialmap[category])
				for(var/innercat in GLOB.exp_specialmap[category])
					if(play_records[innercat])
						exp_data[innercat] = text2num(play_records[innercat])
					else
						exp_data[innercat] = 0
		else
			if(play_records[category])
				exp_data[category] = text2num(play_records[category])
			else
				exp_data[category] = 0
	if(prefs.db_flags & DB_FLAG_EXEMPT)
		return_text += "<LI>Освобождение от требований (все профессии автоматически доступны)</LI>"

	for(var/dep in exp_data)
		if(exp_data[dep] > 0)
			if(exp_data[EXP_TYPE_LIVING] > 0)
				var/percentage = num2text(round(exp_data[dep]/exp_data[EXP_TYPE_LIVING]*100))
				return_text += "<LI>[dep] [get_exp_format(exp_data[dep])] ([percentage]%)</LI>"
			else
				return_text += "<LI>[dep] [get_exp_format(exp_data[dep])] </LI>"
	if(CONFIG_GET(flag/use_exp_restrictions_admin_bypass) && check_rights_for(src,R_ADMIN))
		return_text += "<LI>Администратор (все профессии автоматически доступны)</LI>"
	return_text += "</UL>"
	var/list/jobs_locked = list()
	var/list/jobs_unlocked = list()
	for(var/datum/job/job in SSjob.occupations)
		if(job.exp_requirements && job.exp_type)
			if(!job_is_xp_locked(job.title))
				continue
			else if(!job.required_playtime_remaining(mob.client))
				jobs_unlocked += job.title
			else
				var/xp_req = job.get_exp_req_amount()
				jobs_locked += "[job.title] [get_exp_format(text2num(calc_exp_type(job.get_exp_req_type())))] / [get_exp_format(xp_req)] по категории [job.get_exp_req_type()]"
	if(jobs_unlocked.len)
		return_text += "<BR><BR>Доступные профессии:<UL><LI>"
		return_text += jobs_unlocked.Join("</LI><LI>")
		return_text += "</LI></UL>"
	if(jobs_locked.len)
		return_text += "<BR><BR>Недоступные профессии:<UL><LI>"
		return_text += jobs_locked.Join("</LI><LI>")
		return_text += "</LI></UL>"
	return return_text

/client/proc/get_exp_living(pure_numeric = FALSE)
	if(!prefs.exp || !prefs.exp[EXP_TYPE_LIVING])
		return pure_numeric ? 0 : "Нет данных"
	var/exp_living = text2num(prefs.exp[EXP_TYPE_LIVING])
	return pure_numeric ? exp_living : get_exp_format(exp_living)

/proc/get_exp_format(expnum)
	if(expnum > 60)
		return num2text(round(expnum / 60)) + " ч"
	else if(expnum > 0)
		return num2text(expnum) + " мин"
	else
		return "0 ч"

// Состояние записи остаётся вместе с exp при переподключении игрока.
/datum/preferences/var/tmp/pending_exp_rows = 0
/datum/preferences/var/tmp/list/unconfirmed_exp_jobs

/datum/controller/subsystem/blackbox/proc/update_exp_db()
	set waitfor = FALSE
	var/list/old_minutes = GLOB.exp_to_update
	if(!length(old_minutes))
		return
	GLOB.exp_to_update = null
	var/saved = SSdbcore.MassInsert(format_table_name("role_time"), old_minutes, duplicate_key = "ON DUPLICATE KEY UPDATE minutes = minutes + VALUES(minutes)")
	for(var/list/record as anything in old_minutes)
		var/datum/preferences/player_prefs = GLOB.preferences_datums[record["ckey"]]
		if(QDELETED(player_prefs) || !player_prefs.pending_exp_rows)
			continue
		player_prefs.pending_exp_rows--
		// При потере ответа БД повторная отправка может удвоить начисление.
		if(!saved)
			LAZYSET(player_prefs.unconfirmed_exp_jobs, record["job"], TRUE)

// Запоздалый ответ БД не должен затереть более свежую загрузку или начисление.
/client/var/exp_revision = 0

/client/proc/set_exp_from_db()
	if(IsAdminAdvancedProcCall() || !CONFIG_GET(flag/use_exp_tracking) || QDELETED(prefs) || prefs.pending_exp_rows)
		return -1
	if(!SSdbcore.Connect())
		return -1
	var/read_revision = ++exp_revision
	var/datum/db_query/exp_read = SSdbcore.NewQuery(
		"SELECT job, minutes FROM [format_table_name("role_time")] WHERE ckey = :ckey",
		list("ckey" = ckey)
	)
	if(!exp_read.Execute(async = TRUE) || !src || GLOB.directory[ckey] != src || QDELETED(prefs) || read_revision != exp_revision)
		qdel(exp_read)
		return -1
	var/list/play_records = list()
	while(exp_read.NextRow())
		play_records[exp_read.item[1]] = text2num(exp_read.item[2])
	qdel(exp_read)

	for(var/rtype in SSjob.name_occupations)
		if(!play_records[rtype])
			play_records[rtype] = 0
	for(var/rtype in GLOB.exp_specialmap)
		if(!play_records[rtype])
			play_records[rtype] = 0

	// Успех следующего пакета не подтверждает предыдущий. Сверяем каждую затронутую роль.
	if(LAZYLEN(prefs.unconfirmed_exp_jobs))
		for(var/job in prefs.unconfirmed_exp_jobs)
			if(play_records[job] != prefs.exp[job])
				return -1
		prefs.unconfirmed_exp_jobs = null
	prefs.exp = play_records
	return TRUE

//updates player db flags
/client/proc/update_flag_db(newflag, state = FALSE)

	if(!SSdbcore.Connect())
		return -1

	if(!set_db_player_flags())
		return -1

	if((prefs.db_flags & newflag) && !state)
		prefs.db_flags &= ~newflag
	else
		prefs.db_flags |= newflag

	var/datum/db_query/flag_update = SSdbcore.NewQuery(
		"UPDATE [format_table_name("player")] SET flags=:flags WHERE ckey=:ckey",
		list("flags" = "[prefs.db_flags]", "ckey" = ckey)
	)

	if(!flag_update.Execute())
		qdel(flag_update)
		return -1
	qdel(flag_update)


/client/proc/update_exp_list(minutes, announce_changes = FALSE)
	if(!isnum(minutes))
		return -1
	// Метадоллары: не зависят от БД и use_exp_tracking (раньше при их отключении начисление пропадало полностью).
	SSmetadollars?.on_living_tick(src, minutes)

	if(!CONFIG_GET(flag/use_exp_tracking))
		return -1
	if(!SSdbcore.Connect())
		return -1
	var/list/play_records = list()
	if(holder && !holder.deadmined)
		play_records[EXP_TYPE_ADMIN] += minutes
		if(announce_changes)
			to_chat(src, span_notice("Начислено [minutes] [ru_plural(minutes, "минута", "минуты", "минут")] Admin EXP!"))

	if(isliving(mob))
		if(mob.stat != DEAD)
			var/rolefound = FALSE
			play_records[EXP_TYPE_LIVING] += minutes
			if(announce_changes)
				to_chat(src, span_notice("Начислено [minutes] [ru_plural(minutes, "минута", "минуты", "минут")] Living EXP!"))
			if(mob.mind.assigned_role)
				for(var/job in SSjob.name_occupations)
					if(mob.mind.assigned_role == job)
						rolefound = TRUE
						play_records[job] += minutes
						if(announce_changes)
							to_chat(src, span_notice("Начислено [minutes] [ru_plural(minutes, "минута", "минуты", "минут")] [job] EXP!"))
				if(!rolefound)
					for(var/role in GLOB.exp_specialmap[EXP_TYPE_SPECIAL])
						if(mob.mind.assigned_role == role)
							rolefound = TRUE
							play_records[role] += minutes
							if(announce_changes)
								to_chat(mob, span_notice("Начислено [minutes] [ru_plural(minutes, "минута", "минуты", "минут")] [role] EXP!"))
				if(mob.mind.special_role && !(mob.mind.datum_flags & DF_VAR_EDITED))
					var/trackedrole = mob.mind.special_role
					play_records[trackedrole] += minutes
					if(announce_changes)
						to_chat(src, span_notice("Начислено [minutes] [ru_plural(minutes, "минута", "минуты", "минут")] [trackedrole] EXP!"))
			if(!rolefound)
				play_records["Unknown"] += minutes
		else
			play_records[EXP_TYPE_GHOST] += minutes
			if(announce_changes)
				to_chat(src, span_notice("Начислено [minutes] [ru_plural(minutes, "минута", "минуты", "минут")] Ghost EXP!"))
	else if(isobserver(mob))
		play_records[EXP_TYPE_GHOST] += minutes
		if(announce_changes)
			to_chat(src, span_notice("Начислено [minutes] [ru_plural(minutes, "минута", "минуты", "минут")] Ghost EXP!"))
	for(var/jtype in play_records)
		var/jvalue = play_records[jtype]
		if (!jvalue)
			continue
		if (!isnum(jvalue))
			CRASH("invalid job value [jtype]:[jvalue]")
		LAZYINITLIST(GLOB.exp_to_update)
		GLOB.exp_to_update.Add(list(list(
			"job" = jtype,
			"ckey" = ckey,
			"minutes" = jvalue)))
		prefs.pending_exp_rows++
		prefs.exp[jtype] += jvalue
		exp_revision++
	addtimer(CALLBACK(SSblackbox, TYPE_PROC_REF(/datum/controller/subsystem/blackbox, update_exp_db)),20,TIMER_OVERRIDE|TIMER_UNIQUE)


//ALWAYS call this at beginning to any proc touching player flags, or your database admin will probably be mad
/client/proc/set_db_player_flags()
	if(!SSdbcore.Connect())
		return FALSE

	var/datum/db_query/flags_read = SSdbcore.NewQuery(
		"SELECT flags FROM [format_table_name("player")] WHERE ckey=:ckey",
		list("ckey" = ckey)
	)

	if(!flags_read.Execute(async = TRUE))
		qdel(flags_read)
		return FALSE

	if(flags_read.NextRow())
		prefs.db_flags = text2num(flags_read.item[1])
	else if(isnull(prefs.db_flags))
		prefs.db_flags = 0	//This PROBABLY won't happen, but better safe than sorry.
	qdel(flags_read)
	return TRUE
