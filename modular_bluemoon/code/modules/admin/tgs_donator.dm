/datum/tgs_chat_command/donator
	name = "donator"
	help_text = "donator add <ckey> <sub|sponsor> | donator remove <ckey> | donator reload"
	admin_only = TRUE

/datum/tgs_chat_command/donator/Run(datum/tgs_chat_user/sender, params)
	if(IsAdminAdvancedProcCall())
		return new /datum/tgs_message_content("Команда недоступна через вызов процедур.")
	var/list/parts = list()
	for(var/part in splittext(replacetext(params || "", "\t", " "), " "))
		if(length(part))
			parts += part
	if(!length(parts))
		return new /datum/tgs_message_content(help_text)
	var/action = lowertext(parts[1])
	if(!(action in list("add", "remove", "reload")))
		return new /datum/tgs_message_content(help_text)
	var/expected_parts = action == "add" ? 3 : (action == "remove" ? 2 : 1)
	if(length(parts) != expected_parts)
		return new /datum/tgs_message_content(help_text)
	var/key
	var/role
	if(action != "reload")
		key = ckey(parts[2])
		if(!length(key) || length(key) > 32)
			return new /datum/tgs_message_content("Неверный ckey: требуется от 1 до 32 символов после нормализации.")
	if(action == "add")
		role = lowertext(parts[3])
		if(role != "sub" && role != "sponsor")
			return new /datum/tgs_message_content("Допустимые роли: sub (подписчик), sponsor (спонсор).")
	if(!CONFIG_GET(flag/sql_donators) || !CONFIG_GET(flag/sql_enabled))
		return new /datum/tgs_message_content("Включите SQL_ENABLED и SQL_DONATORS в конфиге сервера.")
	if(GLOB.donator_db_busy)
		return new /datum/tgs_message_content("Другая операция с донатерами ещё выполняется. Повторите команду позже.")
	if(action == "reload")
		if(!load_donators_from_db())
			return new /datum/tgs_message_content("Не удалось загрузить донатеров из БД. Предыдущие права сохранены; подробности в SQL-логе.")
		log_admin("TGS donator: [sender.friendly_name] (id [sender.id]) reloaded DB roles.")
		return new /datum/tgs_message_content("Роли донатеров перезагружены из БД: [length(GLOB.donator_db_roles)] записей.")

	GLOB.donator_db_busy = TRUE
	if(!SSdbcore.Connect())
		GLOB.donator_db_busy = FALSE
		return new /datum/tgs_message_content("Нет соединения с БД. Права не изменены.")
	var/datum/db_query/query
	if(action == "add")
		query = SSdbcore.NewQuery({"
			INSERT INTO [format_table_name("donator")] (ckey, `role`, manager, manager_id)
			VALUES (:ckey, :role, :manager, :manager_id)
			ON DUPLICATE KEY UPDATE `role` = VALUES(`role`), manager = VALUES(manager), manager_id = VALUES(manager_id)
		"}, list("ckey" = key, "role" = role, "manager" = copytext_char(sender.friendly_name, 1, 256), "manager_id" = copytext_char("[sender.id]", 1, 256)))
	else
		query = SSdbcore.NewQuery("DELETE FROM [format_table_name("donator")] WHERE ckey = :ckey", list("ckey" = key))
	var/success = query.Execute()
	qdel(query)
	if(!success)
		GLOB.donator_db_busy = FALSE
		return new /datum/tgs_message_content("Ошибка записи в БД. Кэш прав не изменён; проверьте SQL-лог и выполните donator reload после восстановления связи.")
	if(action == "add")
		GLOB.donator_db_roles[key] = role
	else
		GLOB.donator_db_roles -= key
	GLOB.donator_db_busy = FALSE
	regenerate_donator_grouping_list()
	log_admin("TGS donator: [sender.friendly_name] (id [sender.id]) [action] [key][role ? " role [role]" : ""].")
	if(action == "add")
		return new /datum/tgs_message_content("Для `[key]` сохранена роль `[role]`. Права обновлены в текущем раунде.")
	return new /datum/tgs_message_content("Запись `[key]` удалена из БД, права обновлены. Отдельные права из donator.txt остаются действительными.")
