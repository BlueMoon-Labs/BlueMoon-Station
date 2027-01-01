// Navigation beacon for AI robots
// No longer exists on the radio controller, it is managed by a global list.

/obj/machinery/navbeacon

	icon = 'icons/obj/objects.dmi'
	icon_state = "navbeacon0-f"
	name = "navigation beacon"
	desc = "Радиомаяк, используемый для навигации ботов."
	level = 1		// underfloor
	layer = WIRE_TERMINAL_LAYER
	max_integrity = 500
	armor_type = /datum/armor/navbeacon

	var/open = FALSE		// true if cover is open
	var/locked = TRUE		// true if controls are locked
	var/freq = FREQ_NAV_BEACON
	var/location = ""	// location response text
	var/list/codes		// assoc. list of transponder codes
	var/codes_txt = ""	// codes as set on map: "tag1;tag2" or "tag1=value;tag2=value"

	req_one_access = list(ACCESS_ENGINE, ACCESS_ROBOTICS)

/obj/machinery/navbeacon/Initialize(mapload)
	. = ..()

	set_codes()

	glob_lists_register(init=TRUE)

	var/turf/T = loc
	hide(T.turf_flags & TURF_INTACT)

/obj/machinery/navbeacon/Destroy()
	glob_lists_deregister()
	return ..()

/obj/machinery/navbeacon/onTransitZ(old_z, new_z)
	if (GLOB.navbeacons["[old_z]"])
		GLOB.navbeacons["[old_z]"] -= src
	if (GLOB.navbeacons["[new_z]"])
		GLOB.navbeacons["[new_z]"] += src
	..()

// set the transponder codes assoc list from codes_txt
/obj/machinery/navbeacon/proc/set_codes()
	if(!codes_txt)
		return

	codes = new()

	var/list/entries = splittext(codes_txt, ";")	// entries are separated by semicolons

	for(var/e in entries)
		var/index = findtext(e, "=")		// format is "key=value"
		if(index)
			var/key = copytext(e, 1, index)
			var/val = copytext(e, index + length(e[index]))
			codes[key] = val
		else
			codes[e] = "1"

/obj/machinery/navbeacon/proc/glob_lists_deregister()
	if (GLOB.navbeacons["[z]"])
		GLOB.navbeacons["[z]"] -= src //Remove from beacon list, if in one.
	GLOB.deliverybeacons -= src
	GLOB.deliverybeacontags -= location

///Registers the navbeacon to the global beacon lists
/obj/machinery/navbeacon/proc/glob_lists_register(init=FALSE)
	if(!init)
		glob_lists_deregister()
	if(!codes)
		return
	if(codes["patrol"])
		if(!GLOB.navbeacons["[z]"])
			GLOB.navbeacons["[z]"] = list()
		GLOB.navbeacons["[z]"] += src //Register with the patrol list!
	if(codes["delivery"])
		GLOB.deliverybeacons += src
		GLOB.deliverybeacontags += location


// called when turf state changes
// hide the object if turf is intact
/obj/machinery/navbeacon/hide(intact)
	invisibility = intact ? INVISIBILITY_MAXIMUM : 0
	update_icon()

// update the icon_state
/obj/machinery/navbeacon/update_icon_state()
	var/state="navbeacon[open]"

	if(invisibility)
		icon_state = "[state]-f"	// if invisible, set icon to faded version
									// in case revealed by T-scanner
	else
		icon_state = "[state]"

/obj/machinery/navbeacon/attackby(obj/item/I, mob/user, params)
	var/turf/T = loc
	if(T.turf_flags & TURF_INTACT)
		return		// prevent intraction when T-scanner revealed

	if(I.tool_behaviour == TOOL_SCREWDRIVER)
		open = !open

		user.visible_message("[user] [open ? "opens" : "closes"] the beacon's cover.", "<span class='notice'>You [open ? "open" : "close"] the beacon's cover.</span>")

		update_icon()

	else if (istype(I, /obj/item/card/id)||istype(I, /obj/item/modular_computer/pda))
		if(open)
			if (src.allowed(user))
				src.locked = !src.locked
				to_chat(user, "<span class='notice'>Controls are now [src.locked ? "locked" : "unlocked"].</span>")
			else
				to_chat(user, "<span class='danger'>Доступ запрещён.</span>")
			updateDialog()
		else
			to_chat(user, "<span class='warning'>You must open the cover first!</span>")
	else
		return ..()

/obj/machinery/navbeacon/attack_ai(mob/user)
	interact(user, 1)

/obj/machinery/navbeacon/attack_paw()
	return

/obj/machinery/navbeacon/ui_interact(mob/user, datum/tgui/ui)
	var/ai = isAI(user)
	var/turf/T = loc
	if(T.turf_flags & TURF_INTACT)
		return		// prevent intraction when T-scanner revealed

	if(!open && !ai)	// can't alter controls if not open, unless you're an AI
		to_chat(user, "<span class='warning'>The beacon's control cover is closed!</span>")
		return


	open_simple_menu(user, ui, "Навигационный маяк")

/obj/machinery/navbeacon/ui_data(mob/user)
	var/list/rows = list(
		tgui_menu_row("Местоположение", html_decode(location || "Не задано"), list(tgui_menu_button("Изменить", "location", disabled = locked || !open))),
		tgui_menu_row("Коды транспондера", null, list(tgui_menu_button("Добавить", "add", disabled = locked || !open)))
	)
	for(var/key in codes)
		rows += list(tgui_menu_row(html_decode(key), html_decode(codes[key]), list(
			tgui_menu_button("Изменить", "edit", list("code" = key), locked || !open),
			tgui_menu_button("Удалить", "delete", list("code" = key), locked || !open)
		)))
	return list("sections" = list(tgui_menu_section("Настройка маяка", rows, locked ? "Проведите ID-картой, чтобы разблокировать управление." : null)))

/obj/machinery/navbeacon/proc/can_edit_beacon(mob/user)
	var/turf/floor = loc
	return isturf(floor) && !(floor.turf_flags & TURF_INTACT) && open && !locked && can_interact(user) && user.canUseTopic(src)

/obj/machinery/navbeacon/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..() || !can_edit_beacon(usr))
		return
	if(action == "location")
		var/new_location = tgui_input_text(usr, "Введите новое местоположение.", "Навигационный маяк", location, MAX_MESSAGE_LEN, encode = TRUE)
		if(new_location && !QDELETED(src) && can_edit_beacon(usr))
			location = new_location
			return TRUE
	var/code_key = params["code"]
	if(action == "delete" && istext(code_key) && (code_key in codes))
		codes -= code_key
		return TRUE
	if(action != "add" && action != "edit")
		return
	if(action == "edit" && (!istext(code_key) || !(code_key in codes)))
		return
	var/old_value = istext(code_key) ? codes[code_key] : null
	var/new_key = tgui_input_text(usr, "Введите ключ кода транспондера.", "Навигационный маяк", code_key, encode = TRUE)
	if(!new_key || QDELETED(src) || !can_edit_beacon(usr))
		return
	var/new_value = tgui_input_text(usr, "Введите значение кода транспондера.", "Навигационный маяк", old_value, encode = TRUE)
	if(!new_value || QDELETED(src) || !can_edit_beacon(usr))
		return
	if(action == "edit")
		if(!(code_key in codes) || codes[code_key] != old_value)
			return
		codes -= code_key
	codes[new_key] = new_value
	return TRUE
