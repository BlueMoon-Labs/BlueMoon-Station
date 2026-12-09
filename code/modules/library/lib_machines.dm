#define LIBRARY_BOOKS_PER_PAGE 25

GLOBAL_DATUM_INIT(library_catalog, /datum/library_catalog, new())
GLOBAL_LIST_INIT(library_section_names, list("Any", "Fiction", "Non-Fiction", "Adult", "Reference", "Religion"))

/*
 * Borrowbook datum
 */
/datum/borrowbook // Datum used to keep track of who has borrowed what when and for how long.
	var/bookname
	var/mobname
	var/getdate
	var/duedate

/*
 * Cachedbook datum
 */
/datum/cachedbook // Datum used to cache the SQL DB books locally in order to achieve a performance gain.
	var/id
	var/title
	var/author
	var/ckey // ADDED 24/2/2015 - N3X
	var/category
	var/content
	var/programmatic=0                // Is the book programmatically added to the catalog?
	var/forbidden=0
	var/path = /obj/item/book // Type path of the book to generate
	var/flagged = 0

/// Match can_read() without sending chat messages on every UI update.
/proc/library_book_preview(mob/user, title, author, content)
	var/readable = user && !user.is_blind() && user.is_literate()
	return list(
		"title" = html_decode(title),
		"author" = html_decode(author || "Неизвестен"),
		"content" = readable ? (content || "") : "",
		"readable" = readable
	)

/datum/cachedbook/proc/LoadFromRow(var/list/row)
	id = row["id"]
	author = row["author"]
	title = row["title"]
	category = row["category"]
	ckey = row["ckey"]
	flagged = row["flagged"]
	if("content" in row)
		content = row["content"]
	programmatic=0

// Builds a SQL statement
/datum/library_query
	var/author
	var/category
	var/title

// So we can have catalogs of books that are programmatic, and ones that aren't.
/datum/library_catalog
	var/list/cached_books = list()

/datum/library_catalog/New()
	var/newid=1
	for(var/typepath in subtypesof(/obj/item/book/manual))
		var/obj/item/book/B = new typepath(null)
		var/datum/cachedbook/CB = new()
		CB.forbidden = B.forbidden
		CB.title = B.name
		CB.author = B.author
		CB.programmatic=1
		CB.path=typepath
		CB.id = "M[newid]"
		newid++
		cached_books["[CB.id]"]=CB

/datum/library_catalog/proc/flag_book_by_id(mob/user, id)
	var/global/books_flagged_this_round[0]

	if("[id]" in cached_books)
		var/datum/cachedbook/CB = cached_books["[id]"]
		if(CB.programmatic)
			to_chat(user, "<span class='danger'>That book cannot be flagged in the system, as it does not actually exist in the database.</span>")
			return

	if("[id]" in books_flagged_this_round)
		to_chat(user, "<span class='danger'>This book has already been flagged this shift.</span>")
		return

	books_flagged_this_round["[id]"] = 1
	message_admins("[key_name_admin(user)] has flagged book #[html_encode("[id]")] as inappropriate.")

	var/datum/db_query/query = SSdbcore.NewQuery("UPDATE [format_table_name("library")] SET flagged = flagged + 1 WHERE id=:id", list(
		"id" = text2num(id)
	))
	if(!query.warn_execute())
		qdel(query)
		return
	qdel(query)

/datum/library_catalog/proc/rmBookByID(mob/user, id)
	if("[id]" in cached_books)
		var/datum/cachedbook/CB = cached_books["[id]"]
		if(CB.programmatic)
			to_chat(user, "<span class='danger'>That book cannot be removed from the system, as it does not actually exist in the database.</span>")
			return

	var/datum/db_query/query = SSdbcore.NewQuery("DELETE FROM [format_table_name("library")] WHERE id=:id", list(
		"id" = text2num(id)
	))
	if(!query.warn_execute())
		qdel(query)
		return
	qdel(query)

/datum/library_catalog/proc/getBookByID(id)
	if("[id]" in cached_books)
		return cached_books["[id]"]

	var/datum/db_query/query = SSdbcore.NewQuery("SELECT id, author, title, content, category, ckey, flagged FROM [format_table_name("library")] WHERE id=:id", list(
		"id" = text2num(id)
	))
	if(!query.warn_execute())
		qdel(query)
		return

	var/list/results=list()
	while(query.NextRow())
		var/datum/cachedbook/CB = new()
		CB.LoadFromRow(list(
			"id"      =query.item[1],
			"author"  =query.item[2],
			"title"   =query.item[3],
			"content" =query.item[4],
			"category"=query.item[5],
			"ckey"    =query.item[6],
			"flagged" =query.item[7]
		))
		results += CB
		cached_books["[id]"]=CB
		qdel(query)
		return CB
	qdel(query)
	return results

/** Scanner **/
/obj/machinery/libraryscanner
	name = "Scanner Control Interface"
	icon = 'icons/obj/library.dmi'
	icon_state = "bigscanner"
	anchored = 1
	density = 1
	var/obj/item/book/cache		// Last scanned book

/obj/machinery/libraryscanner/attackby(obj/item/I, mob/user)
	if(default_unfasten_wrench(user, I))
		add_fingerprint(user)
		power_change()
		return
	if(istype(I, /obj/item/book))
		// NT with those pesky DRM schemes
		var/obj/item/book/B = I
		if(B.has_drm)
			say("Copyrighted material detected. Scanner is unable to copy book to memory.")
			return FALSE
		add_fingerprint(user)
		if(!user.transferItemToLoc(I, src))
			return FALSE
		SStgui.update_uis(src)
		return TRUE
	else
		return ..()

/obj/machinery/libraryscanner/attack_hand(mob/user)
	if(istype(user,/mob/dead))
		to_chat(user, "<span class='danger'>Nope.</span>")
		return
	add_fingerprint(user)
	interact(user)

/obj/machinery/libraryscanner/interact(mob/user)
	ui_interact(user)

/obj/machinery/libraryscanner/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "LibraryScanner", "Библиотечный сканер")
		ui.open()

/obj/machinery/libraryscanner/ui_data(mob/user)
	var/list/books = list()
	for(var/obj/item/book/book in contents)
		books += html_decode(book.title || book.name)
	return list("books" = books, "scan" = cache ? cache.library_preview(user) : null)

/obj/machinery/libraryscanner/ui_act(action, params, datum/tgui/ui)
	if(..())
		return
	switch(action)
		if("scan")
			for(var/obj/item/book/book in contents)
				if(book.has_drm)
					continue
				cache = book
				break
		if("clear")
			cache = null
		if("eject")
			for(var/obj/item/book/book in contents)
				book.forceMove(get_turf(src))
		else
			return FALSE
	add_fingerprint(ui.user)
	return TRUE


/*
 * Book binder
 */
/obj/machinery/bookbinder
	name = "Book Binder"
	icon = 'icons/obj/library.dmi'
	icon_state = "binder"
	anchored = 1
	density = 1
	var/checking_var = TRUE

/obj/machinery/bookbinder/attackby(obj/item/I, mob/user)
	var/obj/item/paper/P = I
	if(default_unfasten_wrench(user, I))
		add_fingerprint(user)
		power_change()
		return
	if(istype(P))
		add_fingerprint(user)
		user.transferItemToLoc(P, src)
		user.visible_message("[user] loads some paper into [src].", "You load some paper into [src].")
		src.visible_message("[src] begins to hum as it warms up its printing drums.")
		playsound(src, 'sound/effects/printer.ogg', 50, FALSE)
		sleep(rand(50,150))
		playsound(loc, 'sound/machines/synth_yes.ogg', 30 , TRUE)
		src.visible_message("[src] whirs as it prints and binds a new book.")
		var/obj/item/book/b = new(loc)
		for(var/datum/paper_input/line in P.raw_text_inputs)
			b.dat += replacetext(line.to_raw_html(), "\n", "<BR>") + "<br>"
		b.name = "Print Job #[rand(100, 999)]"
		b.icon_state = "book[rand(1,16)]"
		qdel(P)
		return 1
	else
		return ..()
