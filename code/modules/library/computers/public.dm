/obj/machinery/computer/library/public
	name = "visitor computer"

/obj/machinery/computer/library/public/attack_hand(var/mob/user as mob)
	if(..())
		return
	interact(user)

/obj/machinery/computer/library/public/attackby(obj/item/W as obj, mob/user as mob)
	if(default_unfasten_wrench(user, W))
		add_fingerprint(user)
		power_change()
		return
	return ..()

/obj/machinery/computer/library/public/interact(var/mob/user)
	if(interact_check(user))
		return

	var/dat = {"<meta charset="UTF-8">"}
	switch(screenstate)
		if(0)

			dat += {"<h2>Search Settings</h2><br />
				<A href='?src=[UID()];settitle=1'>Filter by Title: [query.title]</A><br />
				<A href='?src=[UID()];setcategory=1'>Filter by Category: [query.category]</A><br />
				<A href='?src=[UID()];setauthor=1'>Filter by Author: [query.author]</A><br />
				<A href='?src=[UID()];search=1'>\[Start Search\]</A><br />"}
		if(1)
			if(!SSdbcore.IsConnected())
				dat += "<font color=red><b>ERROR</b>: Unable to contact External Archive. Please contact your system administrator for assistance.</font><br />"
			else if(num_results == 0)
				dat += "<em>No results found.</em>"
			else
				var/pagelist = get_pagelist()

				dat += pagelist
				dat += {"<form name='pagenum' action='?src=[UID()]' method='get'>
										<input type='hidden' name='src' value='[UID()]'>
										<input type='text' name='pagenum' value='[page_num]' maxlength="5" size="5">
										<input type='submit' value='Jump To Page'>
							</form>"}
				dat += {"<table border=\"0\">
					<tr>
						<td>Author</td>
						<td>Title</td>
						<td>Category</td>
						<td>SS<sup>13</sup>BN</td>
						<td>Controls</td>
					</tr>"}
				for(var/datum/cachedbook/CB in get_page(page_num))
					dat += {"<tr>
						<td>[html_encode(html_decode(CB.author))]</td>
						<td>[html_encode(html_decode(CB.title))]</td>
						<td>[html_encode(html_decode(CB.category))]</td>
						<td>[CB.id]</td>
						<td><A href="?src=[UID()];flag=[CB.id]">\[Flag[CB.flagged ? "ged" : ""]\]</A></td>
					</tr>"}

				dat += "</table><br />[pagelist]"
			dat += "<A href='?src=[UID()];back=1'>\[Go Back\]</A><br />"
	var/datum/browser/B = new /datum/browser(user, "library", "Library Visitor")
	B.set_content(dat)
	B.open()

/obj/machinery/computer/library/public/Topic(href, href_list)
	if(..())
		usr << browse(null, "window=publiclibrary")
		onclose(usr, "publiclibrary")
		return

	if(href_list["pagenum"])
		if(!num_pages)
			page_num = 1
		else
			var/pn = text2num(href_list["pagenum"])
			if(!isnull(pn))
				page_num = clamp(pn, 1, num_pages)

	if(href_list["settitle"])
		var/newtitle = tgui_input_text(usr, "Введите название для поиска:", "Поиск по названию", trim_input = FALSE)
		if(newtitle)
			query.title = sanitize(newtitle)
		else
			query.title = null
	if(href_list["setcategory"])
		var/newcategory = tgui_input_list(usr, "Выберите категорию для поиска:", "Поиск по категории", (list("Any") + GLOB.library_section_names), localize = list("Any"))
		if(newcategory == "Any")
			query.category = null
		else if(newcategory)
			query.category = sanitize(newcategory)
	if(href_list["setauthor"])
		var/newauthor = tgui_input_text(usr, "Введите автора для поиска:", "Поиск по автору", trim_input = FALSE)
		if(newauthor)
			query.author = sanitize(newauthor)
		else
			query.author = null

	if(href_list["page"])
		if(num_pages == 0)
			page_num = 1
		else
			page_num = clamp(text2num(href_list["page"]), 1, num_pages)

	if(href_list["search"])
		num_results = src.get_num_results()
		num_pages = CEILING(num_results/LIBRARY_BOOKS_PER_PAGE, 1)
		page_num = 1

		screenstate = 1

	if(href_list["back"])
		screenstate = 0

	if(href_list["flag"])
		if(!SSdbcore.IsConnected())
			tgui_alert(usr, "Соединение с архивом потеряно. Операция отменена.", null, list("ОК"))
			return
		var/id = href_list["flag"]
		if(id)
			var/datum/cachedbook/B = getBookByID(id)
			if(B)
				if(tgui_input_list(usr, "Отметить книгу «[B.title]» как содержащую неподходящий материал?", "Жалоба на книгу №[B.id]", list("Да", "Нет")) == "Да")
					GLOB.library_catalog.flag_book_by_id(usr, id)

	add_fingerprint(usr)
	updateUsrDialog()
	return
