#define BOOKCASE_UNANCHORED 0
#define BOOKCASE_ANCHORED 1
#define BOOKCASE_FINISHED 2

/* Library Items
 *
 * Contains:
 *		Bookcase
 *		Book
 *		Barcode Scanner
 */

/*
 * Bookcase
 */

/obj/structure/bookcase
	name = "bookcase"
	icon = 'icons/obj/bookcase.dmi'
	icon_state = "caseempty-0"
	desc = "Прекрасное место для хранения знаний."
	anchored = FALSE
	density = TRUE
	shadow_weight = 0.5
	opacity = FALSE
	resistance_flags = FLAMMABLE
	max_integrity = 200
	armor_type = /datum/armor/wood_and_bamboo
	var/state = BOOKCASE_UNANCHORED
	/// When enabled, books_to_load number of random books will be generated for this bookcase when first interacted with.
	var/load_random_books = FALSE
	/// The category of books to pick from when populating random books.
	var/random_category = null
	/// How many random books to generate.
	var/books_to_load = 0

/obj/structure/bookcase/examine(mob/user)
	. = ..()
	if(!anchored)
		. += "<span class='notice'>The <i>bolts</i> on the bottom are unsecured.</span>"
		if(!opacity)
			. += "<span class='notice'>There's space for a <i>wooden</i> back panel.</span>"
	else
		. += "<span class='notice'>It's secured in place with <b>bolts</b>.</span>"
	switch(state)
		if(BOOKCASE_UNANCHORED)
			. += "<span class='notice'>There's a <b>small crack</b> visible on the back panel.</span>"
		if(BOOKCASE_ANCHORED)
			. += "<span class='notice'>There's space inside for a <i>wooden</i> shelf.</span>"
		if(BOOKCASE_FINISHED)
			. += "<span class='notice'>There's a <b>small crack</b> visible on the shelf.</span>"

/obj/structure/bookcase/Initialize(mapload)
	. = ..()
	if(!mapload)
		return
	set_anchored(TRUE)
	state = BOOKCASE_FINISHED
	for(var/obj/item/I in loc)
		if(!isbook(I))
			continue
		I.forceMove(src)
	update_icon()

/obj/structure/bookcase/set_anchored(anchorvalue)
	. = ..()
	if(isnull(.))
		return
	state = anchorvalue
	if(!anchorvalue) //in case we were vareditted or uprooted by a hostile mob, ensure we drop all our books instead of having them disappear till we're rebuild.
		var/atom/Tsec = drop_location()
		for(var/obj/I in contents)
			if(!isbook(I))
				continue
			I.forceMove(Tsec)
	update_icon()

/obj/structure/bookcase/attackby(obj/item/I, mob/user, params)
	switch(state)
		if(BOOKCASE_UNANCHORED)
			if(I.tool_behaviour == TOOL_WRENCH)
				if(I.use_tool(src, user, 20, volume=50))
					to_chat(user, "<span class='notice'>You wrench the frame into place.</span>")
					set_anchored(TRUE)
			else if(I.tool_behaviour == TOOL_CROWBAR)
				if(I.use_tool(src, user, 20, volume=50))
					to_chat(user, "<span class='notice'>You pry the frame apart.</span>")
					deconstruct(TRUE)
			else if(istype(I, /obj/item/stack/sheet/mineral/wood) && !opacity)
				var/obj/item/stack/sheet/mineral/wood/W = I
				W.use(1)
				to_chat(user, "<span class='notice'>You add a back panel.</span>")
				opacity = TRUE
				update_icon()

		if(BOOKCASE_ANCHORED)
			if(istype(I, /obj/item/stack/sheet/mineral/wood))
				var/obj/item/stack/sheet/mineral/wood/W = I
				if(W.get_amount() >= 2)
					W.use(2)
					to_chat(user, "<span class='notice'>You add a shelf.</span>")
					state = BOOKCASE_FINISHED
					update_icon()
			else if(I.tool_behaviour == TOOL_WRENCH)
				I.play_tool_sound(src, 100)
				to_chat(user, "<span class='notice'>You unwrench the frame.</span>")
				set_anchored(FALSE)

		if(BOOKCASE_FINISHED)
			var/datum/component/storage/STR = I.GetComponent(/datum/component/storage)
			if(isbook(I))
				if(!user.transferItemToLoc(I, src))
					return
				update_icon()
			else if(STR)
				for(var/obj/item/T in I.contents)
					if(istype(T, /obj/item/book) || istype(T, /obj/item/spellbook))
						STR.remove_from_storage(T, src)
				to_chat(user, "<span class='notice'>You empty \the [I] into \the [src].</span>")
				update_icon()
			else if(istype(I, /obj/item/pen))
				if(!user.can_write(I))
					to_chat(user, "<span class='notice'>You scribble illegibly on the side of [src]!</span>")
					return
				var/newname = stripped_input(user, "What would you like to title this bookshelf?")
				if(!user.canUseTopic(src, BE_CLOSE))
					return
				if(!newname)
					return
				else
					name = "bookcase ([sanitize(newname)])"
			else if(I.tool_behaviour == TOOL_CROWBAR)
				if(contents.len)
					to_chat(user, "<span class='warning'>You need to remove the books first!</span>")
				else
					I.play_tool_sound(src, 100)
					to_chat(user, "<span class='notice'>You pry the shelf out.</span>")
					new /obj/item/stack/sheet/mineral/wood(drop_location(), 2)
					state = BOOKCASE_ANCHORED
					update_icon()
			else
				return ..()


/obj/structure/bookcase/on_attack_hand(mob/living/user)
	if(!istype(user))
		return
	if(load_random_books)
		create_random_books(books_to_load, src, FALSE, random_category)
		load_random_books = FALSE
	if(contents.len)
		var/list/object_choices = list()
		for(var/obj/object in sortNames(contents.Copy()))
			object_choices += object
		var/obj/item/book/choice = tgui_input_list(user, "Какую книгу вы хотите взять с полки?", "Выбор книги", object_choices)
		if(choice)
			if(!(user.mobility_flags & MOBILITY_USE) || user.stat != CONSCIOUS || !in_range(loc, user))
				return
			if(ishuman(user))
				if(!user.get_active_held_item())
					user.put_in_hands(choice)
			else
				choice.forceMove(drop_location())
			update_icon()


/obj/structure/bookcase/deconstruct(disassembled = TRUE)
	var/atom/Tsec = drop_location()
	new /obj/item/stack/sheet/mineral/wood(Tsec, opacity ? 4 : 3)
	for(var/obj/item/I in contents)
		if(!isbook(I))
			continue
		I.forceMove(Tsec)
	return ..()


/obj/structure/bookcase/update_icon_state()
	if(state == BOOKCASE_UNANCHORED || state == BOOKCASE_ANCHORED)
		icon_state = "caseempty-[opacity]"
		return
	icon_state = "case-[opacity]"

/obj/structure/bookcase/update_overlays()
	. = ..()
	if(state != BOOKCASE_FINISHED)
		return
	var/amount = contents.len
	if(load_random_books)
		amount += books_to_load
	if(amount)
		. += "book-[clamp(amount, 1, 6)]"

/obj/structure/bookcase/manuals/engineering
	name = "engineering manuals bookcase"

/obj/structure/bookcase/manuals/engineering/opacity
	opacity = TRUE
	icon_state = "case-1"

/obj/structure/bookcase/manuals/engineering/Initialize(mapload)
	. = ..()
	new /obj/item/book/manual/wiki/engineering_construction(src)
	new /obj/item/book/manual/wiki/engineering_hacking(src)
	new /obj/item/book/manual/wiki/engineering_guide(src)
	new /obj/item/book/manual/wiki/engineering_singulo_tesla(src)
	new /obj/item/book/manual/wiki/robotics_cyborgs(src)
	update_icon()


/obj/structure/bookcase/manuals/research_and_development
	name = "\improper R&D manuals bookcase"

/obj/structure/bookcase/manuals/research_and_development/opacity
	opacity = TRUE
	icon_state = "case-1"

/obj/structure/bookcase/manuals/research_and_development/Initialize(mapload)
	. = ..()
	new /obj/item/book/manual/wiki/research_and_development(src)
	update_icon()

/obj/structure/bookcase/manuals/medical
	name = "medical manuals bookcase"

/obj/structure/bookcase/manuals/medical/opacity
	opacity = TRUE
	icon_state = "case-1"

/obj/structure/bookcase/manuals/medical/Initialize(mapload)
	. = ..()
	new /obj/item/book/manual/wiki/medical_cloning(src)
	update_icon()

/*
 * Book
 */
/obj/item/book
	name = "book"
	icon = 'icons/obj/library.dmi'
	icon_state ="book"
	desc = "Раскройте её, вдохните запах страниц и узнайте что-то новое."
	throw_speed = 1
	throw_range = 5
	w_class = WEIGHT_CLASS_NORMAL	 //upped to three because books are, y'know, pretty big. (and you could hide them inside eachother recursively forever)
	attack_verb = list("bashed", "whacked", "educated")
	resistance_flags = FLAMMABLE
	drop_sound = 'sound/items/handling/book_drop.ogg'
	pickup_sound = 'sound/items/handling/book_pickup.ogg'
	var/dat				//Actual page content
	var/due_date = 0	//Game time in 1/10th seconds
	var/author			//Who wrote the thing, can be changed by pen or PC. It is not automatically assigned
	var/unique = FALSE	//false - Normal book, true - Should not be treated as normal book, unable to be copied, unable to be modified
	var/title			//The real name of the book.
	var/window_size = null // Specific window size for the book, i.e: "1920x1080", Size x Width
	 // Prevent ordering of this book. (0=no, 1=yes, 2=emag only)
	var/forbidden = 0
	/// Book DRM. If this var is TRUE, it cannot be scanned and re-uploaded
	var/has_drm = FALSE

/obj/item/book/attack_self(mob/user)
	if(!user.can_read(src))
		return
	if(dat && (!istype(src, /obj/item/book/manual) || !unique))
		ui_interact(user)
		user.visible_message(span_notice("[user] открывает книгу «[html_encode(html_decode(title || name))]» и начинает читать."))
		return
	if(dat)
		var/book_w = 0
		var/book_h = 0
		if(window_size)
			var/list/size_parts = splittext(window_size, "x")
			if(length(size_parts) >= 2)
				book_w = text2num(size_parts[1])
				book_h = text2num(size_parts[2])
		var/datum/browser/popup = new(user, "book", title || "Book", book_w, book_h)
		var/book_style = "<body style ='background-color: #dddddd'>"
		book_style += "<TT style='color: black'><I>Penned by [author].</I></TT><BR>"
		book_style += "<uiContent style='color: black'>[dat]</uiContent></body>"
		popup.set_content("[book_style]")
		popup.open()
		user.visible_message("<span class='notice'>[user] opens a book titled \"[title]\" and begins reading intently.</span>")
		// SEND_SIGNAL(user, COMSIG_ADD_MOOD_EVENT, "book_nerd", /datum/mood_event/book_nerd)
	else
		to_chat(user, "<span class='notice'>This book is completely blank!</span>")

/obj/item/book/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(ui)
		ui.send_full_update()
		return
	ui = new(user, src, "LibraryBook", html_decode(title || name))
	ui.open()

/obj/item/book/ui_static_data(mob/user)
	return list(
		"title" = html_decode(title || name),
		"author" = author ? html_decode(author) : null,
		"content" = dat,
	)

/obj/item/book/proc/library_preview(mob/user)
	return library_book_preview(user, title || name, author, dat)


/obj/item/book/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/pen))
		if(user.is_blind())
			to_chat(user, "<span class='warning'>As you are trying to write on the book, you suddenly feel very stupid!</span>")
			return
		if(unique)
			to_chat(user, "<span class='warning'>These pages don't seem to take the ink well! Looks like you can't modify it.</span>")
			return
		var/literate = user.is_literate()
		if(!literate)
			to_chat(user, "<span class='notice'>You scribble illegibly on the cover of [src]!</span>")
			return
		var/choice = tgui_input_list(usr, "Что вы хотите изменить?", "Редактирование книги", list("Title", "Contents", "Author", "Cancel"), localize = TRUE)
		if(!user.canUseTopic(src, BE_CLOSE, literate))
			return
		switch(choice)
			if("Title")
				var/newtitle = tgui_input_text(usr, "Write a new title:", "Book Labelling", max_length = MAX_NAME_LEN, encode = TRUE)
				if(!user.canUseTopic(src, BE_CLOSE, literate))
					return
				if(!newtitle)
					to_chat(user, "<span class='warning'>That title is invalid.</span>")
					return

				name = newtitle
				title = newtitle
				return

			if("Contents")
				var/content = tgui_input_text(usr, "Write your book's contents:", "Book contents", max_length = MAX_PAPER_LENGTH, multiline = TRUE, encode = TRUE, prevent_enter = TRUE)
				if(!user.canUseTopic(src, BE_CLOSE, literate))
					return
				if(!content)
					to_chat(user, "<span class='warning'>The content is invalid.</span>")
					return

				dat += replacetext(content, "\n", "<BR>") + "<br>"
				return

			if("Author")
				var/newauthor = tgui_input_text(usr, "Write the author's name:", "Book Author", max_length = MAX_NAME_LEN, encode = TRUE)
				if(!user.canUseTopic(src, BE_CLOSE, literate))
					return
				if(!newauthor)
					to_chat(user, "<span class='warning'>The name is invalid.</span>")
					return

				author = newauthor
				return
			else
				return

	else if(istype(I, /obj/item/barcodescanner))
		var/obj/item/barcodescanner/scanner = I
		if(!scanner.computer)
			to_chat(user, "<span class='alert'>[I]'s screen flashes: 'No associated computer found!'</span>")
		else
			switch(scanner.mode)
				if(0)
					scanner.book = src
					to_chat(user, "<span class='notice'>[I]'s screen flashes: 'Book stored in buffer.'</span>")
				if(1)
					scanner.book = src
					scanner.computer.buffer_book = name
					to_chat(user, "<span class='notice'>[I]'s screen flashes: 'Book stored in buffer. Book title stored in associated computer buffer.'</span>")
				if(2)
					scanner.book = src
					for(var/datum/borrowbook/b in scanner.computer.checkouts)
						if(b.bookname == name)
							scanner.computer.checkouts.Remove(b)
							to_chat(user, "<span class='notice'>[I]'s screen flashes: 'Book stored in buffer. Book has been checked in.'</span>")
							return
					to_chat(user, "<span class='notice'>[I]'s screen flashes: 'Book stored in buffer. No active check-out record found for current title.'</span>")
				if(3)
					scanner.book = src
					for(var/obj/item/book in scanner.computer.inventory)
						if(book == src)
							to_chat(user, "<span class='alert'>[I]'s screen flashes: 'Book stored in buffer. Title already present in inventory, aborting to avoid duplicate entry.'</span>")
							return
					scanner.computer.inventory.Add(src)
					to_chat(user, "<span class='notice'>[I]'s screen flashes: 'Book stored in buffer. Title added to general inventory.'</span>")

	else if(istype(I, /obj/item/kitchen/knife) || I.tool_behaviour == TOOL_WIRECUTTER)
		if(flags_1 & HOLOGRAM_1)
			to_chat(user, span_warning("Голографическую книгу нельзя вырезать."))
			return
		to_chat(user, "<span class='notice'>You begin to carve out [title]...</span>")
		if(do_after(user, 30, target = src))
			to_chat(user, "<span class='notice'>You carve out the pages from [title]! You didn't want to read it anyway.</span>")
			var/obj/item/storage/book/B = new
			B.name = src.name
			B.title = src.title
			B.icon_state = src.icon_state
			if(user.is_holding(src))
				qdel(src)
				user.put_in_hands(B)
				return
			else
				B.forceMove(drop_location())
				qdel(src)
				return
		return
	else
		..()


/*
 * Barcode Scanner
 */
/obj/item/barcodescanner
	name = "barcode scanner"
	icon = 'icons/obj/library.dmi'
	icon_state ="scanner"
	desc = "Потрясающий инструмент, если вам нужно отсканировать штрих-код."
	throw_speed = 3
	throw_range = 5
	w_class = WEIGHT_CLASS_TINY
	var/obj/machinery/computer/library/checkout/computer // Associated computer - Modes 1 to 3 use this
	var/obj/item/book/book			//Currently scanned book
	var/mode = 0							//0 - Scan only, 1 - Scan and Set Buffer, 2 - Scan and Attempt to Check In, 3 - Scan and Attempt to Add to Inventory

/obj/item/barcodescanner/attack_self(mob/user)
	mode += 1
	if(mode > 3)
		mode = 0
	to_chat(user, "[src] Status Display:")
	var/modedesc
	switch(mode)
		if(0)
			modedesc = "Scan book to local buffer."
		if(1)
			modedesc = "Scan book to local buffer and set associated computer buffer to match."
		if(2)
			modedesc = "Scan book to local buffer, attempt to check in scanned book."
		if(3)
			modedesc = "Scan book to local buffer, attempt to add book to general inventory."
		else
			modedesc = "ERROR"
	to_chat(user, " - Mode [mode] : [modedesc]")
	if(computer)
		to_chat(user, "<font color=green>Computer has been associated with this unit.</font>")
	else
		to_chat(user, "<font color=red>No associated computer found. Only local scans will function properly.</font>")
	to_chat(user, "\n")


#undef BOOKCASE_UNANCHORED
#undef BOOKCASE_ANCHORED
#undef BOOKCASE_FINISHED
