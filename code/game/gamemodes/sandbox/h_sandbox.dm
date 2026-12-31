GLOBAL_VAR_INIT(hsboxspawn, TRUE)

/mob/proc/CanBuild()
	QDEL_NULL(sandbox)
	sandbox = new /datum/hSB
	sandbox.owner = ckey
	if(client.holder)
		sandbox.admin = TRUE
	add_verb(src, /mob/proc/sandbox_panel)

/mob/proc/sandbox_panel()
	set name = "Sandbox Panel"
	if(sandbox)
		sandbox.update()

/datum/hSB
	var/owner
	var/admin = FALSE
	var/static/list/spawn_forbidden = list(
		/obj/item/tk_grab, /obj/item/implant, /obj/item/assembly, /obj/item/onetankbomb,
		/obj/item/modular_computer/pda/silicon, /obj/item/small_delivery, /obj/item/projectile,
		/obj/item/borg/sight, /obj/item/borg/stun, /obj/item/robot_module
	)
	var/static/list/spawn_paths = list(
		/obj/item/clothing/mask/gas, /obj/item/tank/internals/emergency_oxygen/double,
		/obj/item/flashlight, /obj/item/storage/toolbox/mechanical, /obj/item/lightreplacer,
		/obj/item/storage/firstaid/regular, /obj/item/stack/cable_coil, /obj/item/stock_parts/cell/hyper,
		/obj/item/stock_parts/cell/infinite, /obj/item/rcd_ammo,
		/obj/structure/reagent_dispensers/fueltank, /obj/structure/reagent_dispensers/watertank,
		/mob/living/simple_animal/bot/cleanbot, /mob/living/simple_animal/bot/floorbot,
		/mob/living/simple_animal/bot/medbot, /obj/machinery/portable_atmospherics/canister/oxygen,
		/obj/machinery/portable_atmospherics/canister/air
	)
	var/static/list/admin_spawn_paths = list(
		/obj/machinery/portable_atmospherics/canister/toxins,
		/obj/machinery/portable_atmospherics/canister/carbon_dioxide,
		/obj/machinery/portable_atmospherics/canister/nitrogen,
		/obj/machinery/portable_atmospherics/canister/nitrous_oxide
	)

/datum/hSB/proc/update()
	ui_interact(usr)

/datum/hSB/ui_interact(mob/user, datum/tgui/ui)
	open_simple_menu(user, ui, "Песочница")

/datum/hSB/ui_status(mob/user, datum/ui_state/state)
	return user?.client && user.ckey == owner && user.sandbox == src ? UI_INTERACTIVE : UI_CLOSE

/datum/hSB/ui_data(mob/user)
	var/list/rows = list(
		tgui_menu_row("Снаряжение", null, list(tgui_menu_button("Снарядиться для космоса", "hsbsuit"), tgui_menu_button("ID с полным доступом", "hsbaaid"))),
		tgui_menu_row("Строительство", null, list(tgui_menu_button("RCD", "hsbrcd"), tgui_menu_button("Создать шлюз", "hsbairlock"), tgui_menu_button("Скруббер", "hsbscrubber"))),
		tgui_menu_row("Материалы: по 50 листов", null, list(tgui_menu_button("Дерево", "hsbwood"), tgui_menu_button("Металл", "hsbmetal"), tgui_menu_button("Пласталь", "hsbplasteel"), tgui_menu_button("Стекло", "hsbglass"), tgui_menu_button("Армостекло", "hsbrglass"))),
		tgui_menu_row("Каталоги", null, list(tgui_menu_button("Одежда", "catalog", list("category" = "clothing")), tgui_menu_button("Ёмкости с реагентами", "catalog", list("category" = "reagents")), tgui_menu_button("Другие предметы", "catalog", list("category" = "other"))))
	)
	for(var/obj/path as anything in spawn_paths)
		rows += list(tgui_menu_row(initial(path.name), null, list(tgui_menu_button("Создать", "spawn", list("path" = "[path]")))))
	var/list/sections = list(tgui_menu_section("Песочница", rows, GLOB.hsboxspawn ? null : "Администрация отключила создание предметов из каталогов и RCD."))
	if(admin && check_rights_for(user.client, R_ADMIN))
		var/list/admin_rows = list(tgui_menu_row("Ограничения", null, list(tgui_menu_button("Создание предметов", "hsbtobj"), tgui_menu_button("Автозакрытие каталога", "hsbtac"))))
		for(var/obj/path as anything in admin_spawn_paths)
			admin_rows += list(tgui_menu_row(initial(path.name), null, list(tgui_menu_button("Создать", "spawn", list("path" = "[path]")))))
		sections += list(tgui_menu_section("Администрирование песочницы", admin_rows))
	return list("sections" = sections)

/datum/hSB/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..() || !usr?.client || usr.ckey != owner || usr.sandbox != src)
		return
	switch(action)
		if("hsbtobj", "hsbtac")
			if(!admin || !check_rights_for(usr.client, R_ADMIN))
				return
			if(action == "hsbtobj")
				GLOB.hsboxspawn = !GLOB.hsboxspawn
				to_chat(world, span_boldannounce("Песочница: [usr.key] [GLOB.hsboxspawn ? "разрешает" : "запрещает"] создание предметов."))
			else
				CONFIG_SET(flag/sandbox_autoclose, !CONFIG_GET(flag/sandbox_autoclose))
		if("spawn")
			var/path = text2path(params["path"])
			if(!(path in spawn_paths) && !(admin && check_rights_for(usr.client, R_ADMIN) && (path in admin_spawn_paths)))
				return
			if(path == /obj/item/rcd_ammo && !GLOB.hsboxspawn)
				return
			new path(usr.loc)
		if("catalog")
			var/category = params["category"]
			if(!(category in list("clothing", "reagents", "other")) || !GLOB.hsboxspawn)
				return
			var/list/choices
			switch(category)
				if("clothing")
					choices = subtypesof(/obj/item/clothing)
				if("reagents")
					choices = subtypesof(/obj/item/reagent_containers)
				if("other")
					choices = subtypesof(/obj/item) - typesof(/obj/item/clothing) - typesof(/obj/item/reagent_containers)
			for(var/forbidden in spawn_forbidden)
				choices -= typesof(forbidden)
			var/keep_open = TRUE
			while(keep_open)
				var/path = tgui_input_list(usr, "Выберите предмет для создания.", "Каталог песочницы", choices)
				if(!path || QDELETED(src) || !GLOB.hsboxspawn || usr?.ckey != owner || usr.sandbox != src || !(path in choices))
					return
				new path(usr.loc)
				keep_open = !CONFIG_GET(flag/sandbox_autoclose)
		if("hsbsuit")
			var/mob/living/carbon/human/P = usr
			if(!istype(P))
				return
			if(P.wear_suit)
				P.wear_suit.forceMove(P.drop_location())
				P.wear_suit.layer = initial(P.wear_suit.layer)
				P.wear_suit.plane = initial(P.wear_suit.plane)
				P.wear_suit = null
			P.wear_suit = new /obj/item/clothing/suit/space(P)
			P.wear_suit.layer = ABOVE_HUD_LAYER
			P.wear_suit.plane = ABOVE_HUD_PLANE
			P.update_inv_wear_suit()
			if(P.head)
				P.head.forceMove(P.drop_location())
				P.head.layer = initial(P.head.layer)
				P.head.plane = initial(P.head.plane)
				P.head = null
			P.head = new /obj/item/clothing/head/helmet/space(P)
			P.head.layer = ABOVE_HUD_LAYER
			P.head.plane = ABOVE_HUD_PLANE
			P.update_inv_head()
			if(P.wear_mask)
				P.wear_mask.forceMove(P.drop_location())
				P.wear_mask.layer = initial(P.wear_mask.layer)
				P.wear_mask.plane = initial(P.wear_mask.plane)
				P.wear_mask = null
			P.wear_mask = new /obj/item/clothing/mask/gas(P)
			P.wear_mask.layer = ABOVE_HUD_LAYER
			P.wear_mask.plane = ABOVE_HUD_PLANE
			P.update_inv_wear_mask()
			if(P.back)
				P.back.forceMove(P.drop_location())
				P.back.layer = initial(P.back.layer)
				P.back.plane = initial(P.back.plane)
				P.back = null
			P.back = new /obj/item/tank/jetpack/oxygen(P)
			P.back.layer = ABOVE_HUD_LAYER
			P.back.plane = ABOVE_HUD_PLANE
			P.update_inv_back()
			P.internal = P.back
		if("hsbscrubber")
			var/obj/machinery/portable_atmospherics/scrubber/scrubber = new(usr.loc)
			scrubber.volume_rate = 50 * ONE_ATMOSPHERE
			scrubber.on = TRUE
			scrubber.update_icon()
		if("hsbrglass")
			new /obj/item/stack/sheet/rglass(usr.loc, 50)
		if("hsbmetal")
			new /obj/item/stack/sheet/metal(usr.loc, 50)
		if("hsbplasteel")
			new /obj/item/stack/sheet/plasteel(usr.loc, 50)
		if("hsbglass")
			new /obj/item/stack/sheet/glass(usr.loc, 50)
		if("hsbwood")
			new /obj/item/stack/sheet/mineral/wood(usr.loc, 50)
		if("hsbaaid")
			var/obj/item/card/id/gold/card = new(usr.loc)
			card.registered_name = usr.real_name
			card.assignment = "Sandbox"
			card.access = get_all_accesses()
			card.update_label()
		if("hsbrcd")
			if(GLOB.hsboxspawn)
				new /obj/item/construction/rcd/combat(usr.loc)
		if("hsbairlock")
			new /datum/airlock_maker(usr.loc)
	return TRUE
