#define PLAYTIME_CKEY_LENGTH 32
#define PLAYTIME_REFRESH_TIMEOUT (10 SECONDS)

/client/proc/copy_tracked_playtime()
	set name = "Copy tracked playtime"
	set category = "Debug.6) Tweak"
	set desc = "Прибавить время из View tracked playtime одного аккаунта к времени другого."

	var/datum/admins/action_holder = holder
	if(IsAdminAdvancedProcCall() || !action_holder?.can_continue_admin_action(src, R_DEBUG))
		return
	var/source_key = tgui_input_text(usr, "С какого аккаунта скопировать время? Введите ckey.", "Копирование времени", max_length = PLAYTIME_CKEY_LENGTH)
	if(!source_key || !action_holder?.can_continue_admin_action(src, R_DEBUG))
		return
	var/target_key = tgui_input_text(usr, "Введите ckey получателя.", "Копирование времени", max_length = PLAYTIME_CKEY_LENGTH)
	if(!target_key || !action_holder?.can_continue_admin_action(src, R_DEBUG))
		return
	return action_holder.copy_tracked_playtime(source_key, target_key)

/datum/admins/proc/copy_tracked_playtime(source_key, target_key)
	var/client/admin = owner
	if(IsAdminAdvancedProcCall() || !can_continue_admin_action(admin, R_DEBUG))
		return FALSE
	var/source_ckey = istext(source_key) ? ckey(source_key) : null
	var/target_ckey = istext(target_key) ? ckey(target_key) : null
	if(!source_ckey || !target_ckey || length(source_ckey) > PLAYTIME_CKEY_LENGTH || length(target_ckey) > PLAYTIME_CKEY_LENGTH || source_ckey == target_ckey)
		to_chat(admin, span_warning("Укажите два разных корректных ckey."), confidential = TRUE)
		return FALSE
	if(!CONFIG_GET(flag/use_exp_tracking))
		to_chat(admin, span_warning("Учёт наигранного времени отключён."), confidential = TRUE)
		return FALSE
	if(tgui_alert(usr, "Прибавить сохранённое время [source_ckey] к времени [target_ckey] по каждой роли? У [source_ckey] время сохранится. Повторное копирование прибавит его ещё раз.", "Копирование времени", list("Скопировать", "Отмена")) != "Скопировать")
		return FALSE
	if(!can_continue_admin_action(admin, R_DEBUG) || IsAdminAdvancedProcCall())
		return FALSE
	if(!SSdbcore.Connect())
		to_chat(admin, span_warning("Нет соединения с базой данных."), confidential = TRUE)
		return FALSE

	var/role_time = format_table_name("role_time")
	var/datum/db_query/copy_query = SSdbcore.NewQuery({"
		INSERT INTO [role_time] (ckey, job, minutes)
		SELECT :target_ckey, original.job, original.minutes
		FROM [role_time] AS original
		WHERE original.ckey = :source_ckey AND original.minutes > 0
		ON DUPLICATE KEY UPDATE minutes = [role_time].minutes + VALUES(minutes)
	"}, list("source_ckey" = source_ckey, "target_ckey" = target_ckey))
	var/admin_name = key_name(admin)
	var/success = copy_query.Execute()
	var/affected = copy_query.affected
	qdel(copy_query)
	if(!success)
		log_admin("[admin_name] не получил подтверждения копирования времени [source_ckey] на [target_ckey] от БД.")
		to_chat(admin, span_warning("Ошибка базы данных. Перед повтором проверьте время получателя."), confidential = TRUE)
		return FALSE
	if(!affected)
		to_chat(admin, span_warning("У [source_ckey] нет сохранённого времени для копирования."), confidential = TRUE)
		return FALSE

	log_admin("[admin_name] скопировал наигранное время [source_ckey] на [target_ckey].")
	if(can_continue_admin_action(admin, R_DEBUG))
		to_chat(admin, span_notice("Время [source_ckey] прибавлено к времени [target_ckey]. Не повторяйте копирование для обновления доступа."), confidential = TRUE)
		refresh_tracked_playtime(target_ckey)
	return TRUE

/client/proc/refresh_tracked_playtime()
	set name = "Refresh tracked playtime"
	set category = "Debug.6) Tweak"
	set desc = "Перечитать время игрока из базы и обновить доступ к профессиям без повторного начисления."

	var/datum/admins/action_holder = holder
	if(IsAdminAdvancedProcCall() || !action_holder?.can_continue_admin_action(src, R_DEBUG))
		return
	var/target_key = tgui_input_text(usr, "Введите ckey игрока на сервере.", "Обновление наигранного времени", max_length = PLAYTIME_CKEY_LENGTH)
	if(!target_key || !action_holder?.can_continue_admin_action(src, R_DEBUG))
		return
	return action_holder.refresh_tracked_playtime(target_key)

/datum/admins/proc/refresh_tracked_playtime(target_key)
	var/client/admin = owner
	if(IsAdminAdvancedProcCall() || !can_continue_admin_action(admin, R_DEBUG))
		return FALSE
	var/target_ckey = istext(target_key) ? ckey(target_key) : null
	if(!target_ckey || length(target_ckey) > PLAYTIME_CKEY_LENGTH)
		to_chat(admin, span_warning("Укажите корректный ckey."), confidential = TRUE)
		return FALSE
	if(!CONFIG_GET(flag/use_exp_tracking))
		to_chat(admin, span_warning("Учёт наигранного времени отключён."), confidential = TRUE)
		return FALSE
	var/client/player = GLOB.directory[target_ckey]
	if(!player)
		to_chat(admin, span_notice("[target_ckey] не в сети. Время загрузится при входе в лобби."), confidential = TRUE)
		return FALSE

	// Начисленные за раунд минуты попадают в prefs.exp до пакетной записи в БД.
	var/deadline = world.time + PLAYTIME_REFRESH_TIMEOUT
	while(player?.prefs?.pending_exp_rows)
		if(world.time >= deadline)
			to_chat(admin, span_warning("Сохранение времени ещё не завершено. Повторите Refresh tracked playtime позже."), confidential = TRUE)
			return FALSE
		stoplag()
		if(!can_continue_admin_action(admin, R_DEBUG))
			return FALSE
	if(!player || GLOB.directory[target_ckey] != player || player.set_exp_from_db() != TRUE)
		if(!can_continue_admin_action(admin, R_DEBUG))
			return FALSE
		if(player && GLOB.directory[target_ckey] == player && LAZYLEN(player.prefs?.unconfirmed_exp_jobs))
			to_chat(admin, span_warning("БД не подтвердила сохранение части времени [target_ckey]. Время в игре осталось без изменений. Сверьте минуты по ролям перед повтором Refresh tracked playtime. Не повторяйте копирование."), confidential = TRUE)
			return FALSE
		to_chat(admin, span_warning("Не удалось обновить время [target_ckey]. Проверьте подключение игрока и базы данных, затем повторите Refresh tracked playtime."), confidential = TRUE)
		return FALSE

	if(!QDELETED(player.prefs.job_menu))
		SStgui.update_uis(player.prefs.job_menu)
	var/mob/dead/new_player/lobby_player = player?.mob
	if(istype(lobby_player) && !QDELETED(lobby_player.job_menu))
		SStgui.update_uis(lobby_player.job_menu)
	if(can_continue_admin_action(admin, R_DEBUG))
		log_admin("[key_name(admin)] обновил наигранное время [target_ckey] из БД.")
		to_chat(admin, span_notice("Время [target_ckey] загружено из БД. Доступ к профессиям учитывает новые данные. Требования к стажу в днях и другие ограничения сохранены."), confidential = TRUE)
	return TRUE

#undef PLAYTIME_REFRESH_TIMEOUT
#undef PLAYTIME_CKEY_LENGTH
