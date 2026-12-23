/client/proc/reestablish_db_connection()
	set category = "Special Verbs"
	set name = "Reestablish DB Connection"
	if (!CONFIG_GET(flag/sql_enabled))
		to_chat(usr, "<span class='adminnotice'>The Database is not enabled!</span>")
		return

	if (SSdbcore.IsConnected())
		if (!check_rights(R_DEBUG,0))
			tgui_alert(usr, "Соединение с базой уже установлено! Принудительное переподключение доступно только с правом +debug.", "База данных подключена", list("Ok"))
			return
		var/datum/admins/action_holder = holder

		var/reconnect = tgui_alert(usr, "Соединение с базой уже установлено! Если вы уверены, что это не так, можно выполнить принудительное переподключение.", "База данных подключена", list("Force Reconnect", "Cancel"))
		if (reconnect != "Force Reconnect")
			return
		if(!action_holder?.can_continue_admin_action(src, R_DEBUG))
			return

		SSdbcore.Disconnect()
		log_admin("[key_name(usr)] has forced the database to disconnect")
		message_admins("[key_name_admin(usr)] has <b>forced</b> the database to disconnect!")
		SSblackbox.record_feedback("tally", "admin_verb", 1, "Force Reestablished Database Connection") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

	log_admin("[key_name(usr)] is attempting to re-established the DB Connection")
	message_admins("[key_name_admin(usr)] is attempting to re-established the DB Connection")
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Reestablished Database Connection") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

	SSdbcore.failed_connections = 0
	if(!SSdbcore.Connect())
		message_admins("Database connection failed: " + SSdbcore.ErrorMsg())
	else
		message_admins("Database connection re-established")
