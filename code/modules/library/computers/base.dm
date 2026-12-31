#define MAX_BOOK_FLAGS	3	// maximum number of times a book can be flagged before being removed from results

/obj/machinery/computer/library
	name = "visitor computer"
	anchored = 1
	density = 1
	icon_keyboard = ""
	icon_screen = "computer_on"
	var/screenstate = 0
	var/page_num = 1
	var/num_pages = 0
	var/num_results = 0
	var/datum/library_query/query = new()
	// Результаты архива обновляются по запросу, а не на каждом такте TGUI.
	var/list/archive_books = list()
	var/archive_loaded = FALSE
	var/archive_request_id = 0
	var/archive_error

	icon = 'icons/obj/library.dmi'
	icon_state = "computer"

/obj/machinery/computer/library/proc/interact_check(var/mob/user)
	if(machine_stat & (BROKEN | NOPOWER))
		return 1

	if(!Adjacent(user))
		if(!issilicon(user) && !isobserver(user))
			user.unset_machine()
			user << browse(null, "window=library")
			return 1

	user.set_machine(src)
	return 0

/obj/machinery/computer/library/proc/get_page(var/page_num, datum/library_query/search_query)
	var/list/sql_params = list()
	var/searchquery = get_search_query(sql_params, search_query)
	var/sql = "SELECT id, author, title, category, ckey, flagged FROM [format_table_name("library")] [searchquery] ORDER BY id LIMIT :lowerlimit, :upperlimit"
	sql_params["lowerlimit"] = (page_num - 1) * LIBRARY_BOOKS_PER_PAGE
	sql_params["upperlimit"] = LIBRARY_BOOKS_PER_PAGE

	var/datum/db_query/select_query = SSdbcore.NewQuery(sql, sql_params)
	if(!select_query.warn_execute())
		qdel(select_query)
		return

	var/list/results = list()
	while(select_query.NextRow())
		var/datum/cachedbook/CB = new()
		CB.LoadFromRow(list(
			"id" = select_query.item[1],
			"author" = select_query.item[2],
			"title" = select_query.item[3],
			"category" = select_query.item[4],
			"ckey" = select_query.item[5],
			"flagged" = text2num(select_query.item[6])
		))
		results += CB
	qdel(select_query)
	return results

/obj/machinery/computer/library/proc/get_search_query(list/sql_params, datum/library_query/search_query)
	if(isnull(search_query))
		search_query = query
	var/searchquery = ""
	var/where = 0
	if(search_query)
		if(search_query.title && search_query.title != "")
			searchquery += " WHERE title LIKE :title"
			sql_params["title"] = "%[search_query.title]%"
			where = 1
		if(search_query.author && search_query.author != "")
			searchquery += " [!where ? "WHERE" : "AND"] author LIKE :author"
			sql_params["author"] = "%[search_query.author]%"
			where = 1
		if(search_query.category && search_query.category != "")
			searchquery += " [!where ? "WHERE" : "AND"] category LIKE :cat"
			sql_params["cat"] = "%[search_query.category]%"
			if(search_query.category == "Fiction")
				searchquery += " AND category NOT LIKE '%Non-Fiction%'"
			where = 1

	searchquery += " [!where ? "WHERE" : "AND"] flagged < [MAX_BOOK_FLAGS]"
	return searchquery

/obj/machinery/computer/library/proc/get_num_results(datum/library_query/search_query)
	var/list/sql_params = list()
	var/searchquery = get_search_query(sql_params, search_query)
	var/sql = "SELECT COUNT(id) FROM [format_table_name("library")] [searchquery]"

	var/datum/db_query/count_query = SSdbcore.NewQuery(sql, sql_params)
	if(!count_query.warn_execute())
		qdel(count_query)
		return

	while(count_query.NextRow())
		var/value = text2num(count_query.item[1])
		qdel(count_query)
		return value
	qdel(count_query)
	return 0

/obj/machinery/computer/library/proc/get_pagelist()
	var/pagelist = "<div class='pages'>"
	var/start = max(1, page_num - 3)
	var/end = min(num_pages, page_num + 3)
	for(var/i = start to end)
		var/dat = "<a href='?src=[UID()];page=[i]'>[i]</a>"
		if(i == page_num)
			dat = "<font size=3><b>[dat]</b></font>"
		if(i != end)
			dat += " "
		pagelist += dat
	pagelist += "</div>"
	return pagelist

/obj/machinery/computer/library/proc/getBookByID(var/id as text)
	return GLOB.library_catalog.getBookByID(id)
