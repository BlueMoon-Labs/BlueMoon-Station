/datum/admins/proc/open_shuttlepanel()
	set category = "Admin.Shuttles"
	set name = "Shuttle Manipulator"
	set desc = "Открывает пользовательский интерфейс манипулятора шаттла."

	if(!check_rights(R_ADMIN))
		return

	SSshuttle.ui_interact(usr)


/obj/docking_port/mobile/proc/admin_fly_shuttle(mob/user)
	var/client/action_client = user?.client
	var/datum/admins/action_holder = action_client?.holder
	if(!action_holder?.can_continue_admin_action(action_client, R_ADMIN))
		return
	var/list/options = list()

	for(var/port in SSshuttle.stationary)
		if (istype(port, /obj/docking_port/stationary/transit))
			continue  // please don't do this
		var/obj/docking_port/stationary/S = port
		if (canDock(S) == SHUTTLE_CAN_DOCK)
			options[S.name || S.shuttle_id] = S

	options += "--------"
	options += "Infinite Transit"
	options += "Delete Shuttle"
	options += "Into The Sunset (delete & greentext 'escape')"

	var/selection = tgui_input_list(user, "Куда отправить [name || shuttle_id]?", "Отправка шаттла", options, localize = list("Infinite Transit", "Delete Shuttle", "Into The Sunset (delete & greentext 'escape')"))
	if(!selection || QDELETED(src) || !action_holder?.can_continue_admin_action(action_client, R_ADMIN))
		return

	switch(selection)
		if("Infinite Transit")
			destination = null
			mode = SHUTTLE_IGNITING
			setTimer(ignitionTime)

		if("Delete Shuttle")
			if(tgui_alert(user, "Удалить [name || shuttle_id]?", "Удаление шаттла", list("Cancel", "Really!")) != "Really!")
				return
			if(QDELETED(src) || !action_holder?.can_continue_admin_action(action_client, R_ADMIN))
				return
			jumpToNullSpace()

		if("Into The Sunset (delete & greentext 'escape')")
			if(tgui_alert(user, "Удалить [name || shuttle_id] и засчитать цели побега?", "Удаление шаттла", list("Cancel", "Really!")) != "Really!")
				return
			if(QDELETED(src) || !action_holder?.can_continue_admin_action(action_client, R_ADMIN))
				return
			intoTheSunset()

		else
			var/obj/docking_port/stationary/target_port = options[selection]
			if(!QDELETED(target_port) && canDock(target_port) == SHUTTLE_CAN_DOCK)
				request(target_port)

/obj/docking_port/mobile/emergency/admin_fly_shuttle(mob/user)
	return  // use the existing verbs for this

/obj/docking_port/mobile/arrivals/admin_fly_shuttle(mob/user)
	var/client/action_client = user?.client
	var/datum/admins/action_holder = action_client?.holder
	if(!action_holder?.can_continue_admin_action(action_client, R_ADMIN))
		return
	switch(tgui_alert(user, "Отправить шаттл прибытия один раз или изменить его пункт назначения?", "Отправка шаттла", list("Fly", "Retarget", "Cancel")))
		if(null, "Cancel")
			return
		if("Fly")
			return ..()

	if(QDELETED(src) || !action_holder?.can_continue_admin_action(action_client, R_ADMIN))
		return
	var/list/options = list()

	for(var/port in SSshuttle.stationary)
		if (istype(port, /obj/docking_port/stationary/transit))
			continue  // please don't do this
		var/obj/docking_port/stationary/S = port
		if (canDock(S) == SHUTTLE_CAN_DOCK)
			options[S.name || S.shuttle_id] = S

	var/selection = tgui_input_list(user, "Выберите новый пункт прибытия:", "Отправка шаттла", options)
	if(!selection || QDELETED(src) || !action_holder?.can_continue_admin_action(action_client, R_ADMIN))
		return
	var/obj/docking_port/stationary/new_target = options[selection]
	if(!QDELETED(new_target) && canDock(new_target) == SHUTTLE_CAN_DOCK)
		target_dock = new_target
		destination = target_dock

