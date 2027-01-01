/// Браузер всех серверных логов в data/logs/.
/client/proc/getserverlogs()
	set name = "Get Server Logs"
	set desc = "Просмотр/получение файлов журналов."
	set category = "Admin.Game"

	open_log_viewer(list())

/// Браузер логов текущего раунда.
/client/proc/getcurrentlogs()
	set name = "Get Current Logs"
	set desc = "Просмотр/получение файлов журналов текущего раунда."
	set category = "Admin.Game"

	open_log_viewer(admin_log_segments_for_current_round())
