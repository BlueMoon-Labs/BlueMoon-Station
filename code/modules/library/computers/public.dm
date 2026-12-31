/obj/machinery/computer/library/public
	name = "visitor computer"

/obj/machinery/computer/library/public/attack_hand(mob/user)
	if(..())
		return
	interact(user)

/obj/machinery/computer/library/public/attackby(obj/item/W, mob/user, params)
	if(default_unfasten_wrench(user, W))
		add_fingerprint(user)
		power_change()
		return
	return ..()

/obj/machinery/computer/library/public/interact(mob/user)
	if(interact_check(user))
		return
	ui_interact(user)

/obj/machinery/computer/library/public/ui_interact(mob/user, datum/tgui/ui)
	open_simple_menu(user, ui, "Библиотечный каталог")

/obj/machinery/computer/library/public/ui_data(mob/user)
	var/list/filters = list(
		tgui_menu_row("Название", html_decode(query.title || "Любое"), list(tgui_menu_button("Изменить", "settitle"))),
		tgui_menu_row("Автор", html_decode(query.author || "Любой"), list(tgui_menu_button("Изменить", "setauthor"))),
		tgui_menu_row("Категория", query.category || "Любая", list(tgui_menu_button("Изменить", "setcategory"))),
		tgui_menu_row("Поиск", "Найдено: [num_results]", list(tgui_menu_button("Искать", "search")))
	)
	var/list/results = list(tgui_menu_row("Страница", "[page_num] / [max(1, num_pages)]", list(
		tgui_menu_button("Назад", "page", list("value" = page_num - 1), page_num <= 1),
		tgui_menu_button("Перейти к странице", "jump"),
		tgui_menu_button("Далее", "page", list("value" = page_num + 1), page_num >= num_pages)
	)))
	for(var/list/book as anything in archive_books)
		results += list(tgui_menu_row(book["title"], "[book["author"]]; [book["category"]]; SS¹³BN: [book["id"]]", list(tgui_menu_button(book["flagged"] ? "Отмечена" : "Пожаловаться", "flag", list("id" = book["id"])))))
	return list("sections" = list(
		tgui_menu_section("Параметры поиска", filters),
		tgui_menu_section("Результаты", results, archive_error || (!archive_loaded ? "Задайте параметры и начните поиск." : null))
	))

/obj/machinery/computer/library/public/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..() || !can_interact(usr) || !usr.canUseTopic(src))
		return
	var/mob/user = usr
	switch(action)
		if("settitle", "setauthor")
			var/value = tgui_input_text(user, action == "settitle" ? "Введите название для поиска." : "Введите автора для поиска.", "Библиотечный каталог", action == "settitle" ? html_decode(query.title) : html_decode(query.author))
			if(isnull(value) || QDELETED(src) || !can_interact(user) || !user.canUseTopic(src))
				return
			if(action == "settitle")
				query.title = sanitize(value)
			else
				query.author = sanitize(value)
		if("setcategory")
			var/category = tgui_input_list(user, "Выберите категорию.", "Библиотечный каталог", list("Any") + GLOB.library_section_names, localize = list("Any"))
			if(!category || QDELETED(src) || !can_interact(user) || !user.canUseTopic(src))
				return
			query.category = category == "Any" ? null : category
		if("search")
			refresh_archive(1)
		if("page", "jump")
			var/page = action == "jump" ? tgui_input_number(user, "Номер страницы:", "Библиотечный каталог", page_num, max(1, num_pages), 1) : params["value"]
			if(!isnum(page) || QDELETED(src) || !can_interact(user) || !user.canUseTopic(src))
				return
			refresh_archive(clamp(round(page), 1, max(1, num_pages)))
		if("flag")
			if(!archive_connected())
				return
			var/datum/cachedbook/book = getBookByID(params["id"])
			if(!istype(book) || book.programmatic)
				return
			if(tgui_alert(user, "Пожаловаться на содержимое книги «[html_decode(book.title)]»?", "Жалоба на книгу", list("Да", "Нет")) != "Да")
				return
			if(QDELETED(src) || !can_interact(user) || !user.canUseTopic(src) || !archive_connected())
				return
			GLOB.library_catalog.flag_book_by_id(user, book.id)
			refresh_archive()
	return TRUE
