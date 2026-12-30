#define AREA_ERRNONE 0
#define AREA_STATION 1
#define AREA_SPACE 2
#define AREA_SPECIAL 3

/obj/item/areaeditor
	name = "area modification item"
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "blueprints"
	attack_verb = list("attacked", "bapped", "hit")
	var/fluffnotice = "Всё равно никто это не читает!"
	var/in_use = FALSE

/obj/item/areaeditor/attack_self(mob/user)
	add_fingerprint(user)
	ui_interact(user)

/obj/item/areaeditor/ui_interact(mob/user, datum/tgui/ui)
	open_simple_menu(user, ui, name)

/obj/item/areaeditor/ui_data(mob/user)
	var/area/current_area = get_area(user)
	return list("sections" = list(tgui_menu_section(station_name(), list(
		tgui_menu_row("Текущая область", current_area.name, list(tgui_menu_button("Создать или изменить область", "create_area")))
	), "[fluffnotice]\n[get_area_type(current_area) == AREA_SPACE ? "Эта территория ещё не зарегистрирована." : (get_area_type(current_area) == AREA_SPECIAL ? "Эта область не отмечена на чертежах." : "")]")))

/obj/item/areaeditor/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	if(!usr.canUseTopic(src))
		return TRUE
	if(action == "create_area")
		if(in_use)
			return
		in_use = TRUE
		create_area(usr)
		in_use = FALSE
		return TRUE

//Station blueprints!!!
/obj/item/areaeditor/blueprints
	name = "station blueprints"
	desc = "Blueprints of the station. There is a \"Classified\" stamp and several coffee stains on it."
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "blueprints"
	fluffnotice = "Собственность Nanotrasen. Только для руководителей отделов. Хранить в защищённом месте."
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	var/list/image/showing = list()
	var/client/viewing
	var/legend = FALSE	//Viewing the wire legend


/obj/item/areaeditor/blueprints/Destroy()
	clear_viewer()
	return ..()


/obj/item/areaeditor/blueprints/ui_data(mob/user)
	. = ..()
	var/list/rows = list()
	if(!legend)
		var/area/A = get_area(user)
		if(get_area_type(A) == AREA_STATION)
			rows += list(tgui_menu_row("Область", A.name, list(tgui_menu_button("Переименовать", "edit_area"))))
		rows += list(tgui_menu_row("Легенда проводов", null, list(tgui_menu_button("Открыть", "view_legend"))))
		rows += list(tgui_menu_row("Структурные данные", viewing == user.client ? "Показаны" : "Скрыты", list(
			tgui_menu_button("Показать / обновить", "view_blueprints"),
			tgui_menu_button("Скрыть", "hide_blueprints", disabled = viewing != user.client)
		)))
	else
		if(legend == TRUE)
			rows += list(tgui_menu_row("Навигация", null, list(tgui_menu_button("Назад", "exit_legend"))))
			for(var/wireset in GLOB.wire_color_directory)
				rows += list(tgui_menu_row(GLOB.wire_name_directory[wireset], null, list(tgui_menu_button("Посмотреть", "view_wireset", list("wireset" = "[wireset]")))))
		else
			rows += list(tgui_menu_row("Навигация", null, list(tgui_menu_button("Назад", "view_legend"))))
			for(var/wireset in GLOB.wire_color_directory)
				if("[wireset]" != legend)
					continue
				var/list/wire_colors = GLOB.wire_color_directory[wireset]
				for(var/color in wire_colors)
					var/wire_name = wire_colors[color]
					if(!findtext(wire_name, WIRE_DUD_PREFIX))
						rows += list(tgui_menu_row(color, wire_name))
	.["sections"] += list(tgui_menu_section("Чертежи станции", rows))


/obj/item/areaeditor/blueprints/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	if(action == "edit_area")
		if(get_area_type()!=AREA_STATION)
			return
		if(in_use)
			return
		in_use = TRUE
		edit_area()
		in_use = FALSE
	if(action == "exit_legend")
		legend = FALSE;
	if(action == "view_legend")
		legend = TRUE;
	if(action == "view_wireset")
		for(var/wireset in GLOB.wire_color_directory)
			if("[wireset]" == params["wireset"])
				legend = params["wireset"]
				break
	if(action == "view_blueprints")
		set_viewer(usr)
	if(action == "hide_blueprints" && viewing == usr.client)
		clear_viewer(usr)
	return TRUE

/obj/item/areaeditor/blueprints/ui_close(mob/user)
	if(viewing == user.client)
		clear_viewer(user)
	return ..()

/obj/item/areaeditor/blueprints/proc/get_images(turf/T, viewsize)
	. = list()
	for(var/turf/TT in range(viewsize, T))
		if(TT.blueprint_data)
			. += TT.blueprint_data

/obj/item/areaeditor/blueprints/proc/set_viewer(mob/user, message = "")
	if(user && user.client)
		if(viewing)
			clear_viewer()
		viewing = user.client
		// Чертежи лежат на карте с самого старта: ссылка из них на ушедшего клиента стоила бы полного обхода мира.
		RegisterSignal(viewing, COMSIG_PARENT_QDELETING, PROC_REF(on_viewer_deleted))
		showing = get_images(get_turf(user), viewing.view)
		viewing.images |= showing
		if(message)
			to_chat(user, message)

/obj/item/areaeditor/blueprints/proc/clear_viewer(mob/user, message = "")
	if(viewing)
		UnregisterSignal(viewing, COMSIG_PARENT_QDELETING)
		viewing.images -= showing
		viewing = null
	showing.Cut()
	if(message)
		to_chat(user, message)

/obj/item/areaeditor/blueprints/proc/on_viewer_deleted(client/source)
	SIGNAL_HANDLER
	clear_viewer()

/obj/item/areaeditor/blueprints/dropped(mob/user)
	..()
	clear_viewer()
	legend = FALSE



/obj/item/areaeditor/proc/get_area_type(area/A)
	if(!A)
		A = get_area(usr)
	if(A.outdoors)
		return AREA_SPACE
	var/list/SPECIALS = list(
		/area/shuttle,
		/area/admin,
		/area/arrival,
		/area/centcom,
		/area/asteroid,
		/area/tdome,
		/area/wizard_station,
		/area/hilbertshotel,
		/area/hilbertshotelstorage
	)
	for (var/type in SPECIALS)
		if ( istype(A,type) )
			return AREA_SPECIAL
	return AREA_STATION

/obj/item/areaeditor/proc/edit_area()
	var/area/A = get_area(usr)
	var/prevname = "[A.name]"
	var/str = tgui_input_text(usr, "Введите новое название области.", "Переименование области", "", MAX_NAME_LEN, encode = TRUE)
	if(QDELETED(src) || !usr.canUseTopic(src) || get_area(usr) != A || get_area_type(A) != AREA_STATION)
		return
	if(!str || !length(str) || str==prevname) //cancel
		return
	if(length(str) > 50)
		to_chat(usr, "<span class='warning'>The given name is too long.  The area's name is unchanged.</span>")
		return
	set_area_machinery_title(A,str,prevname)
	A.name = str
	if(A.firedoors)
		for(var/D in A.firedoors)
			var/obj/machinery/door/firedoor/FD = D
			FD.CalculateAffectingAreas()
	to_chat(usr, "<span class='notice'>You rename the '[prevname]' to '[str]'.</span>")
	log_game("[key_name(usr)] has renamed [prevname] to [str]")
	A.update_areasize()
	interact()
	return TRUE


/obj/item/areaeditor/proc/set_area_machinery_title(area/A,title,oldtitle)
	if(!oldtitle) // or replacetext goes to infinite loop
		return
	for(var/obj/machinery/airalarm/M in A)
		M.name = replacetext(M.name,oldtitle,title)
	for(var/obj/machinery/power/apc/M in A)
		M.name = replacetext(M.name,oldtitle,title)
	for(var/obj/machinery/atmospherics/components/unary/vent_scrubber/M in A)
		M.name = replacetext(M.name,oldtitle,title)
	for(var/obj/machinery/atmospherics/components/unary/vent_pump/M in A)
		M.name = replacetext(M.name,oldtitle,title)
	for(var/obj/machinery/door/M in A)
		M.name = replacetext(M.name,oldtitle,title)
	//TODO: much much more. Unnamed airlocks, cameras, etc.

//Blueprint Subtypes

/obj/item/areaeditor/blueprints/cyborg
	name = "station schematics"
	desc = "A digital copy of the station blueprints stored in your memory."
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "blueprints"
	fluffnotice = "Интеллектуальная собственность Nanotrasen. Только для инженерных киборгов. Удалить из памяти при покидании станции."
