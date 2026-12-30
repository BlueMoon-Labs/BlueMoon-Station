/obj/structure/door_assembly
	var/datum/airlock_maker/maker

/obj/structure/door_assembly/on_attack_hand()
	. = ..()
	if(.)
		return
	if(maker)
		maker.interact()

/datum/airlock_maker
	var/obj/structure/door_assembly/linked
	var/list/access_used = list()
	var/require_all = TRUE
	var/paintjob = "none"
	var/glassdoor = FALSE
	var/doorname = "airlock"
	var/owner_ckey
	var/static/list/paint_names = list("none" = "Стандартный", "engineering" = "Инженерный", "atmos" = "Атмосферный", "security" = "Служба безопасности", "command" = "Командование", "medical" = "Медицинский", "research" = "Исследовательский", "mining" = "Шахтёрский", "maintenance" = "Технический", "external" = "Внешний", "highsecurity" = "Повышенная защита")
	var/static/list/paint_paths = list(
		"none" = /obj/machinery/door/airlock,
		"engineering" = /obj/machinery/door/airlock/engineering,
		"atmos" = /obj/machinery/door/airlock/atmos,
		"security" = /obj/machinery/door/airlock/security,
		"command" = /obj/machinery/door/airlock/command,
		"medical" = /obj/machinery/door/airlock/medical,
		"research" = /obj/machinery/door/airlock/research,
		"mining" = /obj/machinery/door/airlock/mining,
		"maintenance" = /obj/machinery/door/airlock/maintenance,
		"external" = /obj/machinery/door/airlock/external,
		"highsecurity" = /obj/machinery/door/airlock/highsecurity
	)
	var/static/list/glass_paths = list(
		"none" = /obj/machinery/door/airlock/glass,
		"engineering" = /obj/machinery/door/airlock/engineering/glass,
		"atmos" = /obj/machinery/door/airlock/atmos/glass,
		"security" = /obj/machinery/door/airlock/security/glass,
		"command" = /obj/machinery/door/airlock/command/glass,
		"medical" = /obj/machinery/door/airlock/medical/glass,
		"research" = /obj/machinery/door/airlock/research/glass,
		"mining" = /obj/machinery/door/airlock/mining/glass
	)

/datum/airlock_maker/New(atom/target_loc)
	linked = new(target_loc)
	linked.maker = src
	linked.anchored = FALSE
	owner_ckey = usr?.ckey
	RegisterSignal(linked, COMSIG_PARENT_QDELETING, PROC_REF(on_model_deleted))
	interact()

/datum/airlock_maker/Destroy()
	if(linked)
		UnregisterSignal(linked, COMSIG_PARENT_QDELETING)
		linked.maker = null
		QDEL_NULL(linked)
	return ..()

/datum/airlock_maker/proc/on_model_deleted(datum/source)
	SIGNAL_HANDLER
	linked = null
	qdel(src)

/datum/airlock_maker/proc/interact()
	ui_interact(usr)

/datum/airlock_maker/ui_interact(mob/user, datum/tgui/ui)
	open_simple_menu(user, ui, "Конструктор шлюза")

/datum/airlock_maker/ui_host(mob/user)
	return linked

/datum/airlock_maker/ui_status(mob/user, datum/ui_state/state)
	if(QDELETED(linked) || !user?.client || user.ckey != owner_ckey || !user.sandbox || !linked.Adjacent(user))
		return UI_CLOSE
	return user.shared_ui_interaction(linked)

/datum/airlock_maker/ui_data(mob/user)
	var/list/access_rows = list(tgui_menu_row("Все перечисленные доступы", require_all ? "Требуются" : "Достаточно одного", list(tgui_menu_button("Переключить", "reqall"))))
	for(var/access in get_all_accesses())
		access_rows += list(tgui_menu_row(get_access_desc(access), null, list(tgui_menu_button("Выбрать", "access", list("access" = access), selected = (access in access_used)))))
	var/list/paint_buttons = list()
	for(var/option in paint_paths)
		paint_buttons += list(tgui_menu_button(paint_names[option], "paint", list("paint" = option), selected = option == paintjob))
	return list("sections" = list(
		tgui_menu_section("Параметры шлюза", list(
			tgui_menu_row("Название", doorname, list(tgui_menu_button("Изменить", "rename"))),
			tgui_menu_row("Оформление", null, paint_buttons),
			tgui_menu_row("Стекло", glassdoor ? "Да" : "Нет", list(tgui_menu_button("Переключить", "glass"))),
			tgui_menu_row("Строительство", null, list(tgui_menu_button("Завершить", "done"), tgui_menu_button("Отменить и удалить модель", "cancel")))
		), "Переместите модель шлюза в нужное место перед завершением строительства."),
		tgui_menu_section("Требуемый доступ", access_rows)
	))

/datum/airlock_maker/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..() || ui_status(usr, state) != UI_INTERACTIVE)
		return
	switch(action)
		if("rename")
			var/new_name = tgui_input_text(usr, "Введите название шлюза.", "Название шлюза", doorname, MAX_NAME_LEN, encode = TRUE)
			if(new_name && !QDELETED(src) && ui_status(usr, state) == UI_INTERACTIVE)
				doorname = new_name
		if("access")
			if(params["access"] in get_all_accesses())
				access_used ^= params["access"]
		if("reqall")
			require_all = !require_all
		if("paint")
			if(params["paint"] in paint_paths)
				paintjob = params["paint"]
		if("glass")
			glassdoor = !glassdoor
		if("cancel")
			qdel(src)
			return TRUE
		if("done")
			var/turf/target_loc = linked.loc
			if(!isturf(target_loc))
				return
			var/target_type = glassdoor ? glass_paths[paintjob] : null
			if(!target_type)
				target_type = paint_paths[paintjob]
			var/obj/machinery/door/door = new target_type(target_loc)
			door.name = doorname
			if(require_all)
				door.req_access = access_used.Copy()
				door.req_one_access = null
			else
				door.req_access = null
				door.req_one_access = access_used.Copy()
			qdel(src)
	return TRUE
