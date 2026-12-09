/* Library circulation, archive and printing terminal. */
/obj/machinery/computer/library/checkout
	name = "Check-In/Out Computer"
	icon = 'icons/obj/library.dmi'
	icon_state = "computer"
	anchored = TRUE
	density = TRUE
	var/buffer_book
	var/buffer_mob
	var/upload_category = "Fiction"
	var/list/checkouts = list()
	var/list/inventory = list()
	var/checkoutperiod = 5 // Minutes
	var/obj/machinery/libraryscanner/scanner
	var/bibledelay = FALSE
	/// Archive results are fetched on demand, never on each TGUI update.
	var/list/archive_books = list()
	var/archive_loaded = FALSE
	/// Only the newest request may publish its page and result counts.
	var/archive_request_id = 0
	var/archive_error
	var/datum/cachedbook/preview_book
	var/notice

/obj/machinery/computer/library/checkout/attack_hand(mob/user)
	if(..())
		return
	interact(user)

/obj/machinery/computer/library/checkout/interact(mob/user)
	ui_interact(user)

/obj/machinery/computer/library/checkout/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "LibraryCheckout", "Управление библиотекой")
		ui.open()

/obj/machinery/computer/library/checkout/ui_static_data(mob/user)
	var/list/manuals = list()
	for(var/id in GLOB.library_catalog.cached_books)
		var/datum/cachedbook/book = GLOB.library_catalog.cached_books[id]
		if(!book.programmatic || book.path == /obj/item/book/manual/random)
			continue
		manuals += list(list("id" = book.id, "title" = html_decode(book.title), "forbidden" = book.forbidden))
	return list("categories" = GLOB.library_section_names - "Any", "manuals" = manuals)

/obj/machinery/computer/library/checkout/ui_data(mob/user)
	var/list/books = list()
	for(var/obj/item/book/book in inventory)
		books += list(list("ref" = REF(book), "title" = html_decode(book.name), "author" = html_decode(book.author || "Неизвестен")))
	var/list/loans = list()
	for(var/datum/borrowbook/loan in checkouts)
		loans += list(list(
			"ref" = REF(loan),
			"title" = html_decode(loan.bookname),
			"recipient" = html_decode(loan.mobname),
			"taken" = round((world.time - loan.getdate) / (1 MINUTES)),
			"due" = round((loan.duedate - world.time) / (1 MINUTES)),
			"overdue" = world.time >= loan.duedate
		))
	find_scanner()
	return list(
		"inventory" = books,
		"checkouts" = loans,
		"book" = html_decode(buffer_book || ""),
		"recipient" = html_decode(buffer_mob || ""),
		"period" = checkoutperiod,
		"checkout_date" = round(world.time / (1 MINUTES), 0.1),
		"due_date" = round(world.time / (1 MINUTES) + checkoutperiod, 0.1),
		"connected" = SSdbcore.IsConnected(),
		"archive_loaded" = archive_loaded,
		"archive_error" = archive_error,
		"archive_books" = archive_books,
		"page" = page_num,
		"pages" = num_pages,
		"results" = num_results,
		"search_title" = html_decode(query.title || ""),
		"search_author" = html_decode(query.author || ""),
		"search_category" = query.category || "Any",
		"scanner" = !!scanner,
		"scan" = scanner?.cache ? scanner.cache.library_preview(user) : null,
		"upload_category" = upload_category,
		"preview" = preview_book ? library_book_preview(user, preview_book.title, preview_book.author, preview_book.content) : null,
		"emagged" = !!(obj_flags & EMAGGED),
		"printing" = bibledelay,
		"admin" = check_rights_for(user.client, R_ADMIN),
		"notice" = notice
	)

/obj/machinery/computer/library/checkout/proc/find_scanner()
	if(!QDELETED(scanner) && get_dist(src, scanner) <= 9 && scanner.z == z)
		return
	scanner = null
	for(var/obj/machinery/libraryscanner/nearby in range(9, src))
		scanner = nearby
		break

/obj/machinery/computer/library/checkout/proc/archive_connected()
	return SSdbcore.IsConnected()

/obj/machinery/computer/library/checkout/proc/refresh_archive(requested_page)
	var/request_id = ++archive_request_id
	if(isnull(requested_page))
		requested_page = page_num
	// Keep both SQL queries on the same filters while other actions can yield.
	var/datum/library_query/search_query = new()
	search_query.title = query.title
	search_query.author = query.author
	search_query.category = query.category
	archive_books = list()
	archive_loaded = FALSE
	archive_error = null
	if(!archive_connected())
		archive_error = "Нет связи с внешним архивом. Повторите поиск после подключения."
		return
	var/result_count = get_num_results(search_query)
	if(request_id != archive_request_id)
		return
	if(isnull(result_count))
		archive_error = "Не удалось загрузить архив. Повторите поиск."
		return
	var/page_count = CEILING(result_count / LIBRARY_BOOKS_PER_PAGE, 1)
	requested_page = clamp(requested_page, 1, max(1, page_count))
	var/list/page_books = get_page(requested_page, search_query)
	if(request_id != archive_request_id)
		return
	if(isnull(page_books) || !archive_connected())
		archive_error = "Не удалось загрузить архив. Повторите поиск."
		return
	var/list/books = list()
	for(var/datum/cachedbook/book in page_books)
		books += list(list(
			"id" = book.id, "title" = html_decode(book.title), "author" = html_decode(book.author),
			"category" = book.category, "ckey" = ckey(book.ckey), "flagged" = book.flagged
		))
	archive_books = books
	num_results = result_count
	num_pages = page_count
	page_num = requested_page
	archive_loaded = TRUE

/obj/machinery/computer/library/checkout/ui_act(action, list/params, datum/tgui/ui)
	if(..())
		return
	var/mob/user = ui.user
	add_fingerprint(user)
	switch(action)
		if("set_book")
			buffer_book = sanitize(copytext(params["value"], 1, MAX_MESSAGE_LEN))
		if("set_recipient")
			buffer_mob = sanitize(copytext(params["value"], 1, MAX_NAME_LEN))
		if("set_period")
			var/period = text2num("[params["value"]]")
			if(isnull(period))
				return
			checkoutperiod = clamp(round(period), 1, 60)
		if("checkout")
			if(!length(buffer_book) || !length(buffer_mob))
				return
			var/datum/borrowbook/loan = new()
			loan.bookname = buffer_book
			loan.mobname = buffer_mob
			loan.getdate = world.time
			loan.duedate = world.time + checkoutperiod MINUTES
			checkouts += loan
			notice = "Выдача книги зарегистрирована."
		if("checkin")
			var/datum/borrowbook/loan = locate(params["ref"]) in checkouts
			if(!loan)
				return
			checkouts -= loan
			qdel(loan)
		if("remove_inventory")
			var/obj/item/book/book = locate(params["ref"]) in inventory
			if(!book)
				return
			inventory -= book
		if("search")
			query.title = sanitize(copytext(params["title"], 1, MAX_MESSAGE_LEN))
			query.author = sanitize(copytext(params["author"], 1, MAX_NAME_LEN))
			query.category = params["category"] in GLOB.library_section_names ? params["category"] : null
			if(query.category == "Any")
				query.category = null
			refresh_archive(1)
		if("page")
			var/page = text2num("[params["value"]]")
			if(isnull(page))
				return
			refresh_archive(clamp(round(page), 1, max(1, num_pages)))
		if("preview", "order")
			var/id = params["id"]
			if(action == "order" && !id)
				id = tgui_input_number(user, "Введите SS¹³BN книги:", "Заказ книги", min_value = 1)
				if(!id || !ui || ui.status != UI_INTERACTIVE)
					return
			var/datum/cachedbook/book = get_printable_book(id)
			if(!book)
				return
			if(action == "preview")
				preview_book = book
			else
				print_book(book)
		if("close_preview")
			preview_book = null
		if("flag")
			if(!SSdbcore.IsConnected())
				return
			var/datum/cachedbook/book = getBookByID(params["id"])
			if(!istype(book) || book.programmatic)
				return
			if(tgui_alert(user, "Пожаловаться на недопустимое содержимое книги «[html_decode(book.title)]»?", "Жалоба на книгу", list("Да", "Нет")) != "Да")
				return
			if(!ui || ui.status != UI_INTERACTIVE)
				return
			GLOB.library_catalog.flag_book_by_id(user, book.id)
			refresh_archive()
		if("delete", "delete_author")
			if(!check_rights_for(user.client, R_ADMIN) || !SSdbcore.IsConnected())
				return
			var/datum/cachedbook/book = getBookByID(params["id"])
			if(!istype(book) || book.programmatic)
				return
			var/author_ckey = ckey(book.ckey)
			var/prompt = action == "delete" ? "Удалить книгу «[html_decode(book.title)]»?" : "Удалить все книги игрока [author_ckey]?"
			if(tgui_alert(user, "[prompt] Это действие необратимо.", "Удаление из архива", list("Удалить", "Отмена")) != "Удалить")
				return
			if(!check_rights_for(user.client, R_ADMIN) || !ui || ui.status != UI_INTERACTIVE)
				return
			var/sql = action == "delete" ? "DELETE FROM [format_table_name("library")] WHERE id=:id" : "DELETE FROM [format_table_name("library")] WHERE ckey=:ckey"
			var/list/sql_params = action == "delete" ? list("id" = text2num(book.id)) : list("ckey" = author_ckey)
			var/datum/db_query/delete_query = SSdbcore.NewQuery(sql, sql_params)
			if(!delete_query.warn_execute())
				qdel(delete_query)
				return
			var/affected = delete_query.affected
			qdel(delete_query)
			// Invalidate cached content as well as the visible search results.
			for(var/cached_id in GLOB.library_catalog.cached_books.Copy())
				var/datum/cachedbook/cached = GLOB.library_catalog.cached_books[cached_id]
				if(!cached.programmatic && ((action == "delete" && "[cached.id]" == "[book.id]") || (action == "delete_author" && ckey(cached.ckey) == author_ckey)))
					GLOB.library_catalog.cached_books -= cached_id
			preview_book = null
			log_admin("LIBRARY: [key_name(user)] deleted [affected] book(s), action=[action], id=[book.id], author=[author_ckey].")
			message_admins("[key_name_admin(user)] удалил книги из библиотеки: [affected] шт., автор [author_ckey].")
			refresh_archive()
		if("set_upload_category")
			if(!(params["value"] in GLOB.library_section_names) || params["value"] == "Any")
				return
			upload_category = params["value"]
		if("set_upload_author")
			find_scanner()
			if(!scanner?.cache)
				return
			scanner.cache.author = sanitize(copytext(params["value"], 1, MAX_NAME_LEN))
		if("upload")
			find_scanner()
			var/obj/item/book/book = scanner?.cache
			if(!book || book.has_drm || !SSdbcore.IsConnected())
				return
			// Snapshot the reviewed content before the confirmation dialog yields.
			var/title = book.title || book.name
			var/author = book.author || "Неизвестен"
			var/content = book.dat
			var/category = upload_category
			if(tgui_alert(user, "Загрузить «[html_decode(title)]» в общий архив?", "Загрузка книги", list("Загрузить", "Отмена")) != "Загрузить")
				return
			if(!ui || ui.status != UI_INTERACTIVE || !SSdbcore.IsConnected())
				return
			var/datum/db_query/upload_query = SSdbcore.NewQuery({"
				INSERT INTO [format_table_name("library")] (author, title, content, category, ckey, flagged, datetime, round_id_created)
				VALUES (:author, :title, :content, :category, :ckey, 0, Now(), :round_id)"}, list(
				"author" = author, "title" = title, "content" = content, "category" = category,
				"round_id" = GLOB.round_id, "ckey" = user.ckey
			))
			if(!upload_query.warn_execute())
				qdel(upload_query)
				return
			qdel(upload_query)
			log_admin("[key_name(user)] uploaded the book titled [title], [length(content)] characters in length")
			message_admins("[key_name_admin(user)] has uploaded the book titled [html_encode(html_decode(title))], [length(content)] characters in length")
			notice = "Книга загружена в архив."
			archive_loaded = FALSE
			archive_request_id++
		if("print_bible")
			if(bibledelay)
				return
			var/obj/item/storage/book/bible/bible = new(loc)
			if(GLOB.bible_icon_state && GLOB.bible_item_state)
				bible.icon_state = GLOB.bible_icon_state
				bible.item_state = GLOB.bible_item_state
				bible.name = GLOB.bible_name
				bible.deity_name = GLOB.deity
			start_print_cooldown(6 SECONDS)
		if("forbidden_lore")
			if(!(obj_flags & EMAGGED))
				return
			if(tgui_alert(user, "EldritchArtifacts Inc. не несёт ответственности за потерю рассудка. Открыть хранилище запретных знаний?", "Хранилище запретных знаний", list("Открыть", "Отмена")) != "Открыть")
				return
			if(!ui || ui.status != UI_INTERACTIVE || !(obj_flags & EMAGGED))
				return
			new /obj/item/melee/cultblade/dagger(loc)
			to_chat(user, span_warning("Ваш разум едва выдерживает секунды, проведённые в хранилище. На столе лежит странный кинжал. Вы не помните, откуда он взялся."))
			user.visible_message("[user] несколько мгновений смотрит на пустой экран, застыв от ужаса. Придя в себя, [user] выглядит заметно старше.")
		else
			return FALSE
	return TRUE

/obj/machinery/computer/library/checkout/proc/get_printable_book(id)
	if(!id)
		return
	var/datum/cachedbook/cached = GLOB.library_catalog.cached_books["[id]"]
	if(!cached?.programmatic && !SSdbcore.IsConnected())
		notice = "Нет связи с внешним архивом."
		return
	var/datum/cachedbook/book = getBookByID(id)
	if(!istype(book) || book.path == /obj/item/book/manual/random)
		notice = "Книга не найдена."
		return
	if(book.forbidden == 1 || (book.forbidden == 2 && !(obj_flags & EMAGGED)))
		notice = "Печать этой книги запрещена."
		return
	return book

/obj/machinery/computer/library/checkout/proc/print_book(datum/cachedbook/book)
	if(bibledelay)
		return
	start_print_cooldown(book.programmatic ? 2 SECONDS : 6 SECONDS)
	make_external_book(book)

/obj/machinery/computer/library/checkout/proc/start_print_cooldown(delay)
	bibledelay = TRUE
	addtimer(VARSET_CALLBACK(src, bibledelay, FALSE), delay)

/obj/machinery/computer/library/checkout/emag_act(mob/user)
	. = ..()
	if(obj_flags & EMAGGED)
		return
	log_admin("[key_name(user)] emagged [src] at [AREACOORD(src)]")
	obj_flags |= EMAGGED
	to_chat(user, span_notice("Вы снимаете ограничения на печать библиотечного компьютера."))
	SStgui.update_uis(src)
	return TRUE

/obj/machinery/computer/library/checkout/attackby(obj/item/item, mob/user)
	if(default_unfasten_wrench(user, item))
		add_fingerprint(user)
		power_change()
		return
	if(istype(item, /obj/item/barcodescanner))
		add_fingerprint(user)
		var/obj/item/barcodescanner/barcode = item
		barcode.computer = src
		to_chat(user, span_notice("[barcode] теперь привязан к [src]."))
		audible_message("[src] издаёт короткий тихий сигнал.", hearing_distance = 2)
		return TRUE
	return ..()

/obj/machinery/computer/library/checkout/proc/make_external_book(datum/cachedbook/newbook)
	if(!newbook || !newbook.id)
		return
	var/obj/item/book/book = new newbook.path(loc)
	if(!newbook.programmatic)
		book.title = html_encode(html_decode(newbook.title))
		book.author = html_encode(html_decode(newbook.author))
		book.name = "Book: [book.title]"
		book.dat = newbook.content
		book.icon_state = "book[rand(1,16)]"
		book.has_drm = TRUE
	visible_message("Принтер [src] гудит и выдаёт готовую книгу в переплёте. Как ему это удалось?")
