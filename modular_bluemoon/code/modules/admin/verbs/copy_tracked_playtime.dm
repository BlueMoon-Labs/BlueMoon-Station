#define PLAYTIME_CKEY_LENGTH 32
#define PLAYTIME_REFRESH_TIMEOUT (10 SECONDS)

/client/proc/copy_tracked_playtime()
	set name = "Copy tracked playtime"
	set category = "Debug.6) Tweak"
	set desc = "Перенести время по ролям и дату первого входа на сервер или только дату."

	var/datum/admins/action_holder = holder
	if(IsAdminAdvancedProcCall() || !action_holder?.can_continue_admin_action(src, R_DEBUG))
		return
	var/source_key = tgui_input_text(usr, "Введите ckey исходного аккаунта.", "Копирование времени", max_length = PLAYTIME_CKEY_LENGTH)
	if(!source_key || !action_holder?.can_continue_admin_action(src, R_DEBUG))
		return
	var/target_key = tgui_input_text(usr, "Введите ckey получателя.", "Копирование времени", max_length = PLAYTIME_CKEY_LENGTH)
	if(!target_key || !action_holder?.can_continue_admin_action(src, R_DEBUG))
		return
	return action_holder.copy_tracked_playtime(source_key, target_key)

/datum/admins/proc/copy_tracked_playtime(source_key, target_key, date_only = FALSE)
	var/client/admin = owner
	if(IsAdminAdvancedProcCall() || !can_continue_admin_action(admin, R_DEBUG))
		return FALSE
	var/source_ckey = istext(source_key) ? ckey(source_key) : null
	var/target_ckey = istext(target_key) ? ckey(target_key) : null
	if(!source_ckey || !target_ckey || length(source_ckey) > PLAYTIME_CKEY_LENGTH || length(target_ckey) > PLAYTIME_CKEY_LENGTH || source_ckey == target_ckey)
		to_chat(admin, span_warning("Укажите два разных корректных ckey."), confidential = TRUE)
		return FALSE
	if(!SSdbcore.Connect())
		to_chat(admin, span_warning("Нет соединения с базой данных."), confidential = TRUE)
		return FALSE

	var/player_table = format_table_name("player")
	var/list/accounts = list("source_ckey" = source_ckey, "target_ckey" = target_ckey)
	var/datum/db_query/dates = SSdbcore.NewQuery({"
		SELECT original.firstseen, original.firstseen_round_id, recipient.firstseen, recipient.firstseen_round_id
		FROM [player_table] AS original
		JOIN [player_table] AS recipient ON recipient.ckey = :target_ckey
		WHERE original.ckey = :source_ckey
	"}, accounts)
	var/read_success = dates.Execute()
	var/list/previous = read_success && dates.NextRow() ? dates.item : null
	qdel(dates)
	if(!can_continue_admin_action(admin, R_DEBUG) || IsAdminAdvancedProcCall())
		return FALSE
	if(!previous)
		to_chat(admin, span_warning(read_success ? "Оба аккаунта должны хотя бы раз войти на сервер. Проверьте ckey." : "Не удалось получить даты первого входа из базы данных."), confidential = TRUE)
		return FALSE

	var/list/options = list("Только дата", "Отмена")
	var/prompt = "Первый вход [source_ckey] — [previous[1]], [target_ckey] — [previous[3]]. У [target_ckey] останется более ранняя дата. Исходный аккаунт не изменится."
	if(!date_only && CONFIG_GET(flag/use_exp_tracking))
		options.Insert(1, "Время и дата")
		prompt += "\n\n«Время и дата» прибавит минуты по каждой роли. Если часы уже переносили, выберите «Только дата», чтобы не начислить их повторно."
	var/choice = tgui_alert(usr, prompt, "Копирование времени", options)
	if(!can_continue_admin_action(admin, R_DEBUG) || IsAdminAdvancedProcCall())
		return FALSE
	if(!(choice in options) || choice == "Отмена")
		return FALSE
	if(!SSdbcore.Connect())
		to_chat(admin, span_warning("Нет соединения с базой данных."), confidential = TRUE)
		return FALSE
	date_only = choice == "Только дата"
	var/admin_name = key_name(admin)
	if(!date_only)
		if(!CONFIG_GET(flag/use_exp_tracking))
			return FALSE
		var/role_time = format_table_name("role_time")
		var/datum/db_query/copy_query = SSdbcore.NewQuery({"
			INSERT INTO [role_time] (ckey, job, minutes)
			SELECT :target_ckey, original.job, original.minutes
			FROM [role_time] AS original
			WHERE original.ckey = :source_ckey AND original.minutes > 0
			ON DUPLICATE KEY UPDATE minutes = [role_time].minutes + VALUES(minutes)
		"}, accounts)
		var/success = copy_query.Execute()
		var/affected = copy_query.affected
		qdel(copy_query)
		if(!success)
			log_admin("[admin_name] не получил подтверждения копирования времени [source_ckey] на [target_ckey] от БД.")
			to_chat(admin, span_warning("Ошибка базы данных. Перед повтором проверьте время получателя."), confidential = TRUE)
			return FALSE
		if(!affected)
			to_chat(admin, span_warning("У [source_ckey] нет сохранённого времени. Для переноса стажа выберите «Только дата»."), confidential = TRUE)
			return FALSE
		log_admin("[admin_name] скопировал наигранное время [source_ckey] на [target_ckey].")
		if(!can_continue_admin_action(admin, R_DEBUG) || IsAdminAdvancedProcCall())
			return FALSE
		to_chat(admin, span_notice("Минуты [source_ckey] начислены [target_ckey]. Не повторяйте копирование часов."), confidential = TRUE)

	// Условие проверяется в самой БД, чтобы параллельный перенос не уменьшил стаж.
	var/datum/db_query/date_query = SSdbcore.NewQuery({"
		UPDATE [player_table] AS recipient
		JOIN [player_table] AS original ON original.ckey = :source_ckey
		SET recipient.firstseen = original.firstseen, recipient.firstseen_round_id = original.firstseen_round_id
		WHERE recipient.ckey = :target_ckey AND recipient.firstseen > original.firstseen
	"}, accounts)
	var/date_success = date_query.Execute()
	var/date_changed = date_query.affected
	qdel(date_query)
	if(!date_success)
		log_admin("[admin_name] не получил подтверждения переноса даты первого входа [source_ckey] на [target_ckey].")
		to_chat(admin, span_warning("Не удалось подтвердить перенос даты. Повторите операцию в режиме «Только дата»."), confidential = TRUE)
		return FALSE
	if(date_changed)
		log_admin("[admin_name] перенёс дату первого входа [source_ckey] ([previous[1]], раунд [previous[2]]) на [target_ckey] (было [previous[3]], раунд [previous[4]]).")
	if(can_continue_admin_action(admin, R_DEBUG))
		to_chat(admin, span_notice(date_changed ? "Дата первого входа [target_ckey] перенесена." : "У [target_ckey] уже такая же или более ранняя дата первого входа."), confidential = TRUE)
		refresh_tracked_playtime(target_ckey, date_only)
	return TRUE

/client/proc/refresh_tracked_playtime()
	set name = "Refresh tracked playtime"
	set category = "Debug.6) Tweak"
	set desc = "Перечитать время по ролям и дату первого входа из базы без повторного начисления."

	var/datum/admins/action_holder = holder
	if(IsAdminAdvancedProcCall() || !action_holder?.can_continue_admin_action(src, R_DEBUG))
		return
	var/target_key = tgui_input_text(usr, "Введите ckey игрока на сервере.", "Обновление наигранного времени", max_length = PLAYTIME_CKEY_LENGTH)
	if(!target_key || !action_holder?.can_continue_admin_action(src, R_DEBUG))
		return
	return action_holder.refresh_tracked_playtime(target_key)

/datum/admins/proc/refresh_tracked_playtime(target_key, date_only = FALSE)
	var/client/admin = owner
	if(IsAdminAdvancedProcCall() || !can_continue_admin_action(admin, R_DEBUG))
		return FALSE
	var/target_ckey = istext(target_key) ? ckey(target_key) : null
	if(!target_ckey || length(target_ckey) > PLAYTIME_CKEY_LENGTH)
		to_chat(admin, span_warning("Укажите корректный ckey."), confidential = TRUE)
		return FALSE
	if(!CONFIG_GET(flag/use_exp_tracking))
		date_only = TRUE
	var/client/player = GLOB.directory[target_ckey]
	if(!player)
		to_chat(admin, span_notice("[target_ckey] не в сети. Данные загрузятся при следующем входе."), confidential = TRUE)
		return FALSE

	// Начисленные за раунд минуты попадают в prefs.exp до пакетной записи в БД.
	var/deadline = world.time + PLAYTIME_REFRESH_TIMEOUT
	while(!date_only && player?.prefs?.pending_exp_rows)
		if(world.time >= deadline)
			to_chat(admin, span_warning("Сохранение времени ещё не завершено. Повторите Refresh tracked playtime позже."), confidential = TRUE)
			return FALSE
		stoplag()
		if(!can_continue_admin_action(admin, R_DEBUG))
			return FALSE
	if(!player || GLOB.directory[target_ckey] != player || (!date_only && player.set_exp_from_db() != TRUE))
		if(!can_continue_admin_action(admin, R_DEBUG))
			return FALSE
		if(player && GLOB.directory[target_ckey] == player && LAZYLEN(player.prefs?.unconfirmed_exp_jobs))
			to_chat(admin, span_warning("БД не подтвердила сохранение части времени [target_ckey]. Время в игре осталось без изменений. Сверьте минуты по ролям перед повтором Refresh tracked playtime. Не повторяйте копирование."), confidential = TRUE)
			return FALSE
		to_chat(admin, span_warning("Не удалось обновить время [target_ckey]. Проверьте подключение игрока и базы данных, затем повторите Refresh tracked playtime."), confidential = TRUE)
		return FALSE
	if(!date_only)
		player.refresh_job_menus()

	if(!can_continue_admin_action(admin, R_DEBUG) || IsAdminAdvancedProcCall())
		return FALSE
	if(!player || GLOB.directory[target_ckey] != player)
		to_chat(admin, span_warning("Подключение [target_ckey] изменилось. Повторите Refresh tracked playtime."), confidential = TRUE)
		return FALSE
	if(!SSdbcore.Connect())
		to_chat(admin, span_warning("Не удалось загрузить дату первого входа. Повторите Refresh tracked playtime после восстановления связи с БД."), confidential = TRUE)
		return FALSE
	var/previous_date = player.player_join_date
	var/datum/db_query/age_query = SSdbcore.NewQuery(
		"SELECT firstseen, DATEDIFF(NOW(), firstseen) FROM [format_table_name("player")] WHERE ckey = :ckey",
		list("ckey" = target_ckey)
	)
	var/list/age_data = age_query.Execute() && age_query.NextRow() ? age_query.item : null
	qdel(age_query)
	if(!can_continue_admin_action(admin, R_DEBUG))
		return FALSE
	if(!age_data || !player || GLOB.directory[target_ckey] != player || QDELETED(player.prefs) || player.player_join_date != previous_date)
		to_chat(admin, span_warning("Не удалось обновить стаж [target_ckey]. Повторите Refresh tracked playtime."), confidential = TRUE)
		return FALSE
	player.player_join_date = age_data[1]
	player.apply_job_age(text2num(age_data[2]))
	var/job_age = player.player_age
	player.refresh_job_menus()
	if(can_continue_admin_action(admin, R_DEBUG))
		log_admin("[key_name(admin)] обновил [date_only ? "стаж" : "время и стаж"] [target_ckey] из БД.")
		to_chat(admin, span_notice("Доступ к профессиям [target_ckey] обновлён. Стаж для ролей — [job_age] [ru_plural(job_age, "день", "дня", "дней")]."), confidential = TRUE)
	return TRUE

#undef PLAYTIME_REFRESH_TIMEOUT
#undef PLAYTIME_CKEY_LENGTH
