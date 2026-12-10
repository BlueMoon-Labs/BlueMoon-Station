/datum/ticket_stats
	var/client/admin_client
	var/list/last_query_result = list()
	var/last_error_message = ""
	var/is_loading = FALSE

/datum/ticket_stats/New(client/admin)
	. = ..()
	admin_client = admin

/datum/ticket_stats/Destroy(force, ...)
	admin_client = null
	SStgui.close_uis(src)
	return ..()

/datum/ticket_stats/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if (!ui)
		ui = new(user, src, "AdminTicketStats")
		ui.open()

/datum/ticket_stats/ui_state(mob/user)
	return GLOB.admin_state

/datum/ticket_stats/ui_static_data(mob/user)
	. = list()

	var/current_time = world.timeofday
	var/current_year = text2num(time2text(current_time, "YYYY"))
	var/current_month = text2num(time2text(current_time, "MM"))

	.["current_year"] = current_year
	.["current_month"] = current_month
	.["current_date"] = time2text(current_time, "YYYY-MM-DD")

	var/month_start = "[current_year]-[add_leading(num2text(current_month), 2, "0")]-01"
	var/days_in_month = 31
	if(current_month == 2)
		// Leap year calculation: divisible by 4, but not by 100, unless also divisible by 400
		days_in_month = ((current_year % 4 == 0 && current_year % 100 != 0) || (current_year % 400 == 0)) ? 29 : 28
	else if(current_month == 4 || current_month == 6 || current_month == 9 || current_month == 11)
		days_in_month = 30
	var/month_end = "[current_year]-[add_leading(num2text(current_month), 2, "0")]-[add_leading(num2text(days_in_month), 2, "0")]"

	.["default_start_date"] = month_start
	.["default_end_date"] = month_end

	.["available_columns"] = list(
		list("key" = "Total_tickets", "name" = "Total Tickets"),
		list("key" = "Ticket_replies", "name" = "Ticket Replies"),
		list("key" = "Rejected_count", "name" = "Rejected"),
		list("key" = "Resolved_count", "name" = "Resolved"),
		list("key" = "Closed_count", "name" = "Closed"),
		list("key" = "IC_Issue_count", "name" = "IC Issues"),
		list("key" = "Interaction_count", "name" = "Interaction")
	)

	.["grouping_options"] = list(
		list("key" = "none", "name" = "No Grouping"),
		list("key" = "day", "name" = "By Day"),
		list("key" = "month", "name" = "By Month")
	)

	var/list/admin_list = list()
	if(SSdbcore.IsConnected())
		var/datum/db_query/admin_query = SSdbcore.NewQuery("SELECT DISTINCT ckey FROM [format_table_name("admin")] WHERE rank != 'NEW ADMIN' ORDER BY ckey")
		if(admin_query.warn_execute())
			while(admin_query.NextRow())
				admin_list += admin_query.item[1]
		qdel(admin_query)
	.["admin_list"] = admin_list

/datum/ticket_stats/ui_data(mob/user)
	. = list()
	.["loading"] = is_loading
	.["stats_data"] = last_query_result
	.["error_message"] = last_error_message

/datum/ticket_stats/ui_act(action, params, datum/tgui/ui)
	. = ..()
	if(.)
		return

	var/client/admin_client = usr?.client
	if(!check_rights_for(admin_client, R_ADMIN))
		return

	switch(action)
		if("fetch_stats")
			if(is_loading)
				return TRUE

			is_loading = TRUE
			SStgui.update_uis(src)

			log_admin("[admin_client.ckey] requested ticket stats with params: [json_encode(params)]")
			var/result = fetch_ticket_statistics(params)

			is_loading = FALSE
			if(result["error"])
				last_error_message = result["error"]
				last_query_result = list()
				log_admin("Ticket stats error: [result["error"]]")
			else if(result["success"])
				last_query_result = result["data"] || list()
				last_error_message = ""
				log_admin("Ticket stats success: [length(result["data"])] rows returned")
			SStgui.update_uis(src)
			return TRUE

/datum/ticket_stats/proc/fetch_ticket_statistics(list/params)
	if(!SSdbcore.IsConnected())
		return list("error" = "Database not connected")

	var/start_date = params["start_date"] || ""
	var/end_date = params["end_date"] || ""
	var/admin_filter = params["admin_filter"] || params["admin_name"] || ""
	var/grouping = params["grouping"] || "none"
	var/list/selected_columns = params["selected_columns"] || params["columns"] || list()
	var/sort_column = params["sort_column"] || "admin_name"
	var/sort_order = params["sort_order"] || "ASC"

	if(!istext(start_date) || !istext(end_date) || !length(start_date) || !length(end_date))
		return list("error" = "Start and end dates are required")
	if(!istext(admin_filter) || !islist(selected_columns) || !istext(sort_column) || !istext(sort_order))
		return list("error" = "Некорректные фильтры отчёта")

	return generate_report(start_date, end_date, admin_filter, grouping, selected_columns, sort_column, sort_order)

/datum/ticket_stats/proc/sql_order_clause(sort_column, sort_order, grouping)
	var/order_dir = (sort_order == "DESC") ? "DESC" : "ASC"
	var/list/whitelist_none = list(
		"admin_name" = "admin_name",
		"admin_rank" = "admin_rank",
		"Total_tickets" = "Total_tickets",
		"Ticket_replies" = "Ticket_replies",
		"Rejected_count" = "Rejected_count",
		"Resolved_count" = "Resolved_count",
		"Closed_count" = "Closed_count",
		"IC_Issue_count" = "IC_Issue_count",
		"Interaction_count" = "Interaction_count",
	)
	var/list/whitelist_grouped = whitelist_none.Copy()
	whitelist_grouped["period_group"] = "period_group"

	var/list/allowed = (grouping == "none") ? whitelist_none : whitelist_grouped
	var/sql_col = allowed[sort_column]
	if(!sql_col)
		sql_col = (grouping == "none") ? "admin_name" : "period_group"

	if(grouping == "none")
		return " ORDER BY [sql_col] [order_dir], admin_name ASC, admin_rank ASC"
	if(sql_col == "period_group")
		return " ORDER BY period_group [order_dir], admin_name ASC, admin_rank ASC"
	if(sql_col == "admin_name" || sql_col == "admin_rank")
		return " ORDER BY [sql_col] [order_dir], period_group ASC"
	return " ORDER BY [sql_col] [order_dir], period_group ASC, admin_name ASC, admin_rank ASC"

/datum/ticket_stats/proc/generate_report(start_date, end_date, admin_filter = "", grouping = "none", selected_columns = list(), sort_column = "admin_name", sort_order = "ASC")
	if(length(start_date) <= 10)
		start_date += " 00:00:00"
	if(length(end_date) <= 10)
		end_date += " 23:59:59"

	if(!length(selected_columns))
		return list("error" = "No columns selected")

	var/main_query = ""
	var/list/query_args = list("start_date" = start_date, "end_date" = end_date)
	var/date_condition = "t.timestamp BETWEEN :start_date AND :end_date"
	var/admin_condition = ""
	if(length(admin_filter))
		admin_condition = " AND a.ckey LIKE :admin_filter"
		query_args["admin_filter"] = "%[admin_filter]%"

	if(grouping == "none")
				// Optimized query without grouping using single JOIN
		main_query = "SELECT a.ckey AS admin_name, a.rank AS admin_rank, "
		main_query += "CAST(COALESCE(SUM(CASE WHEN t.action IN ('Rejected', 'Resolved', 'Closed', 'IC Issue') THEN 1 ELSE 0 END), 0) AS UNSIGNED) AS Total_tickets, "
		main_query += "CAST(COALESCE(SUM(CASE WHEN t.action = 'Reply' THEN 1 ELSE 0 END), 0) AS UNSIGNED) AS Ticket_replies, "
		main_query += "CAST(COALESCE(SUM(CASE WHEN t.action = 'Rejected' THEN 1 ELSE 0 END), 0) AS UNSIGNED) AS Rejected_count, "
		main_query += "CAST(COALESCE(SUM(CASE WHEN t.action = 'Resolved' THEN 1 ELSE 0 END), 0) AS UNSIGNED) AS Resolved_count, "
		main_query += "CAST(COALESCE(SUM(CASE WHEN t.action = 'Closed' THEN 1 ELSE 0 END), 0) AS UNSIGNED) AS Closed_count, "
		main_query += "CAST(COALESCE(SUM(CASE WHEN t.action = 'IC Issue' THEN 1 ELSE 0 END), 0) AS UNSIGNED) AS IC_Issue_count, "
		main_query += "CAST(COALESCE(SUM(CASE WHEN t.action = 'Interaction' THEN 1 ELSE 0 END), 0) AS UNSIGNED) AS Interaction_count "
		main_query += "FROM [format_table_name("admin")] a LEFT JOIN [format_table_name("ticket")] t ON CAST(t.sender AS CHAR) = CAST(a.ckey AS CHAR) AND [date_condition] "
		main_query += "WHERE a.rank != 'NEW ADMIN'[admin_condition]"

		main_query += " GROUP BY a.ckey, a.rank"
		main_query += sql_order_clause(sort_column, sort_order, grouping)

	else
		// Optimized query with grouping using single JOIN
		var/period_field = ""
		switch(grouping)
			if("day")
				period_field = "DATE_FORMAT(t.timestamp, '%Y-%m-%d')"
			if("month")
				period_field = "DATE_FORMAT(t.timestamp, '%Y-%m')"
			else
				return list("error" = "Некорректная группировка отчёта")

		main_query = "SELECT [period_field] AS period_group, a.ckey AS admin_name, a.rank AS admin_rank, "
		main_query += "CAST(COALESCE(SUM(CASE WHEN t.action IN ('Rejected', 'Resolved', 'Closed', 'IC Issue') THEN 1 ELSE 0 END), 0) AS UNSIGNED) AS Total_tickets, "
		main_query += "CAST(COALESCE(SUM(CASE WHEN t.action = 'Reply' THEN 1 ELSE 0 END), 0) AS UNSIGNED) AS Ticket_replies, "
		main_query += "CAST(COALESCE(SUM(CASE WHEN t.action = 'Rejected' THEN 1 ELSE 0 END), 0) AS UNSIGNED) AS Rejected_count, "
		main_query += "CAST(COALESCE(SUM(CASE WHEN t.action = 'Resolved' THEN 1 ELSE 0 END), 0) AS UNSIGNED) AS Resolved_count, "
		main_query += "CAST(COALESCE(SUM(CASE WHEN t.action = 'Closed' THEN 1 ELSE 0 END), 0) AS UNSIGNED) AS Closed_count, "
		main_query += "CAST(COALESCE(SUM(CASE WHEN t.action = 'IC Issue' THEN 1 ELSE 0 END), 0) AS UNSIGNED) AS IC_Issue_count, "
		main_query += "CAST(COALESCE(SUM(CASE WHEN t.action = 'Interaction' THEN 1 ELSE 0 END), 0) AS UNSIGNED) AS Interaction_count "
		main_query += "FROM [format_table_name("admin")] a LEFT JOIN [format_table_name("ticket")] t ON CAST(t.sender AS CHAR) = CAST(a.ckey AS CHAR) AND [date_condition] "
		main_query += "WHERE a.rank != 'NEW ADMIN'[admin_condition]"

		main_query += " GROUP BY [period_field], a.ckey, a.rank"
		main_query += " HAVING period_group IS NOT NULL"
		main_query += sql_order_clause(sort_column, sort_order, grouping)

	var/datum/db_query/query = SSdbcore.NewQuery(main_query, query_args)

	if(!query.warn_execute())
		qdel(query)
		return list("error" = "Не удалось выполнить запрос к базе данных")

	var/list/results = list()
	while(query.NextRow())
		var/list/row = list()
		var/column_index = 1

		if(grouping != "none")
			row["period_group"] = query.item[column_index++]

		row["admin_name"] = query.item[column_index++]
		row["admin_rank"] = query.item[column_index++]

				// Get all columns in fixed order
		var/list/all_columns = list("Total_tickets", "Ticket_replies", "Rejected_count", "Resolved_count", "Closed_count", "IC_Issue_count", "Interaction_count")

		for(var/column in all_columns)
			var/raw_value = query.item[column_index++]
			var/numeric_value = text2num("[raw_value]") || 0
			if(column in selected_columns)
				row[column] = numeric_value

		results += list(row)

	qdel(query)
	return list("success" = TRUE, "data" = results, "grouping" = grouping)

/client/proc/show_admin_ticket_stats()
	set category = "Admin"
	set name = "Show Admin tickets Stats"

	if(!check_rights(R_ADMIN))
		return

	var/datum/ticket_stats/ui = new(usr)
	ui.ui_interact(usr)
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Show Admin Ticket Stats")
