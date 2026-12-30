#define COORDINATOR_LOG_LIMIT 64

/obj/machinery/ai/master_subcontroller
	name = "координатор ИИ"
	desc = "Сервер управления доступом ИИ к помещениям станции. Подключается к оптоволокну под корпусом. Для настройки на месте нужен доступ научного руководителя или капитана."
	icon = 'modular_bluemoon/ai_overhaul/icons/telecomms.dmi'
	icon_state = "hub"
	anchored = TRUE
	use_power = IDLE_POWER_USE
	idle_power_usage = 500
	circuit = /obj/item/circuitboard/machine/ai_master_subcontroller
	req_one_access = list(ACCESS_RD, ACCESS_CAPTAIN)
	interaction_flags_machine = INTERACT_MACHINE_SET_MACHINE
	var/online = TRUE
	var/list/enabled_areas = list()
	// Для каждого нового запрета создаём отдельную метку допуска к открытым окнам.
	var/list/denied_areas = list()
	var/list/events = list()

/obj/machinery/ai/master_subcontroller/Initialize(mapload)
	. = ..()
	update_appearance()

/obj/machinery/ai/master_subcontroller/update_icon_state()
	. = ..()
	icon_state = panel_open ? "hub_o" : "hub"
	if(!online || (machine_stat & (NOPOWER|BROKEN|EMPED)))
		icon_state += "_off"

/obj/machinery/ai/master_subcontroller/update_overlays()
	. = ..()
	. += mutable_appearance(icon, online && !(machine_stat & (NOPOWER|BROKEN|EMPED)) ? "coordinator_monitor" : "coordinator_monitor_off")

/obj/machinery/ai/master_subcontroller/Destroy()
	enabled_areas.Cut()
	denied_areas.Cut()
	return ..()

/** Проверяет готовность запитанного и закреплённого координатора. */
/obj/machinery/ai/master_subcontroller/proc/available()
	return online && anchored && !panel_open && !(machine_stat & (BROKEN | NOPOWER | EMPED)) && isturf(loc) && !!network_cable()

/** Проверяет, разрешены ли совместные команды в указанном помещении. */
/obj/machinery/ai/master_subcontroller/proc/covers(area/target)
	return available() && (!target || (target in enabled_areas))

/** Разрешает настройку зон только человеку с физическим доступом и правами. */
/obj/machinery/ai/master_subcontroller/proc/local_operator(mob/user)
	if(QDELETED(src) || QDELETED(user) || !ishuman(user) || !user.Adjacent(src) || user.incapacitated())
		return FALSE
	var/mob/living/carbon/human/operator = user
	return !operator.getorganslot("brain_ai_link")

/obj/machinery/ai/master_subcontroller/proc/authorized_operator(mob/user)
	if(!local_operator(user))
		return FALSE
	var/mob/living/carbon/human/operator = user
	return check_access(operator.get_active_held_item()) || check_access(operator.wear_id) || check_access(operator.wear_neck)

/obj/machinery/ai/master_subcontroller/proc/can_configure(mob/user)
	return authorized_operator(user) && can_interact(user) && !(machine_stat & EMPED)

/obj/machinery/ai/master_subcontroller/proc/record_audit(mob/actor, message)
	events.Insert(1, "[worldtime2text()] · [actor.name] · [message]")
	if(length(events) > COORDINATOR_LOG_LIMIT)
		events.Cut(COORDINATOR_LOG_LIMIT + 1)
	log_game("[key_name(actor)] · [message] · [AREACOORD(src)]")

/obj/machinery/ai/master_subcontroller/can_select_network_cable(mob/living/user, obj/item/tool)
	return ..() && authorized_operator(user)

/obj/machinery/ai/master_subcontroller/multitool_act(mob/living/user, obj/item/tool)
	if(!can_configure(user))
		balloon_alert(user, "нужен доступ РД или капитана!")
		return ITEM_INTERACT_BLOCKING
	ui_interact(user)
	return ITEM_INTERACT_SUCCESS

/obj/machinery/ai/master_subcontroller/ui_status(mob/user, datum/ui_state/state)
	return can_configure(user) ? ..() : UI_CLOSE

/obj/machinery/ai/master_subcontroller/ui_interact(mob/user, datum/tgui/ui)
	if(!can_configure(user))
		balloon_alert(user, "нужен доступ РД или капитана!")
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		send_camera_console_map_assets(user, z)
		record_audit(user, "Вход в систему")
		ui = new(user, src, "AiCoordinator", name)
		ui.open()

/obj/machinery/ai/master_subcontroller/proc/managed_zones(single_id)
	var/list/zones = list()
	for(var/area/zone in GLOB.sortedAreas)
		if(single_id && REF(zone) != single_id)
			continue
		if(istype(zone, /area/space) || !ai_same_debug_environment(src, zone))
			continue
		var/turf/tile = locate(/turf) in zone
		if(tile && (zone == get_area(src) || is_station_level(tile.z)))
			zones[REF(zone)] = zone
			if(single_id)
				break
	return zones

/obj/machinery/ai/master_subcontroller/proc/department(area/zone)
	var/static/list/groups = list(
		/area/command = "Командование",
		/area/security = "СБ",
		/area/medical = "Медицина",
		/area/science = "Наука",
		/area/engineering = "Инженерия",
		/area/cargo = "Снабжение",
		/area/service = "Сервис",
		/area/maintenance = "Техтоннели",
		/area/hallway = "Коридоры",
		/area/ai_monitored = "ИИ",
		/area/shuttle = "Шаттлы",
		/area/commons = "Общие помещения",
	)
	for(var/group in groups)
		if(istype(zone, group))
			return groups[group]
	return "Прочее"

/obj/machinery/ai/master_subcontroller/ui_static_data(mob/user)
	var/list/maps = list()
	var/list/zones = managed_zones()
	var/list/rooms = list()
	for(var/id in zones)
		var/area/zone = zones[id]
		rooms += list(list("id" = id, "name" = zone.name, "group" = department(zone)))
	for(var/datum/minimap/floor_map as anything in SSminimaps.station_minimaps)
		if(!is_station_level(z))
			break
		var/list/stack = SSmapping.get_connected_levels(floor_map.z_level)
		var/list/floor_data = floor_map.get_ui_data(stack.Find(floor_map.z_level))
		var/list/metadata = floor_map.get_area_ui_data()
		floor_data["areas"] = list("image" = metadata["image"])
		floor_data["refs"] = floor_map.color_area_refs
		maps += list(floor_data)
	return list("maps" = maps, "z" = z, "rooms" = rooms)

/obj/machinery/ai/master_subcontroller/update_minimap_assets(mob/user)
	if(!can_configure(user))
		return FALSE
	send_camera_console_map_assets(user, z)
	return TRUE

/obj/machinery/ai/master_subcontroller/ui_data(mob/user)
	var/list/modes = list()
	for(var/area/zone as anything in enabled_areas)
		modes[REF(zone)] = "root"
	for(var/area/zone as anything in denied_areas)
		modes[REF(zone)] = "deny"
	return list("online" = online, "connected" = available(), "modes" = modes, "events" = events)

/obj/machinery/ai/master_subcontroller/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..() || !can_configure(ui.user))
		return FALSE
	if(action == "power")
		online = !online
		update_appearance()
		record_audit(ui.user, online ? "Координатор включён" : "Координатор выключен")
		return TRUE
	var/mode = params["mode"]
	var/static/list/mode_names = list("standard" = "Стандарт", "root" = "Root", "deny" = "Запрет")
	if(action != "set" || !istext(mode) || !mode_names[mode])
		return FALSE
	var/scope = params["scope"]
	var/selection = params["selection"]
	if(!(scope in list("room", "group", "all")) || !istext(selection))
		return FALSE
	var/list/zones = managed_zones(scope == "room" ? selection : null)
	var/changed = 0
	var/label
	for(var/id in zones)
		var/area/zone = zones[id]
		if((scope == "room" && id != selection) || (scope == "group" && department(zone) != selection))
			continue
		var/current_mode = denied_areas[zone] ? "deny" : ((zone in enabled_areas) ? "root" : "standard")
		if(current_mode == mode)
			continue
		label = scope == "all" ? "Вся станция" : (scope == "group" ? department(zone) : zone.name)
		if(mode == "deny")
			denied_areas[zone] ||= list()
		else
			denied_areas -= zone
		if(mode == "root")
			enabled_areas |= zone
		else
			enabled_areas -= zone
		changed++
	if(!changed)
		return FALSE
	record_audit(ui.user, "[label] → [mode_names[mode]]. Изменено зон: [changed].")
	return TRUE

/obj/machinery/ai/master_subcontroller/screwdriver_act(mob/living/user, obj/item/tool)
	if(!local_operator(user))
		return ITEM_INTERACT_BLOCKING
	return default_deconstruction_screwdriver(user, "hub_o", "hub", tool) ? ITEM_INTERACT_SUCCESS : ITEM_INTERACT_BLOCKING

/obj/machinery/ai/master_subcontroller/crowbar_act(mob/living/user, obj/item/tool)
	if(!local_operator(user))
		return ITEM_INTERACT_BLOCKING
	return default_deconstruction_crowbar(tool) ? ITEM_INTERACT_SUCCESS : ITEM_INTERACT_BLOCKING

/obj/machinery/ai/master_subcontroller/examine(mob/user)
	. = ..()
	if(!online)
		. += span_notice("Координатор выключен. Настройки сохранены.")
	else
		. += span_notice("[available() ? "Координатор работает" : "Координатор недоступен: проверьте питание, панель, болты и оптоволоконный кабель"].")
	. += span_notice("Root: [length(enabled_areas)]. Запрет: [length(denied_areas)]. Для настройки нажмите на монитор пустой рукой или мультитулом.")

// В одной сети запрет любого работающего координатора имеет приоритет над Root.
/mob/living/silicon/ai/proc/find_subcontroller(area/target, check_denial = FALSE)
	RETURN_TYPE(/obj/machinery/ai/master_subcontroller)
	if(control_disabled || stat == DEAD || !istype(loc, /obj/machinery/ai/data_core))
		return null
	SSai_networks.rebuild()
	var/obj/machinery/ai/data_core/host = loc
	if(!host.ai_network || !host.has_power() || (host.machine_stat & (BROKEN | EMPED)))
		return null
	var/obj/machinery/ai/master_subcontroller/grant
	for(var/obj/machinery/ai/master_subcontroller/controller in host.ai_network.nodes)
		if(target && controller.denied_areas[target] && controller.available())
			return check_denial ? controller : null
		if(!check_denial && controller.covers(target))
			grant = controller
			if(!target)
				break
	return grant

// Метка привязана к одному окну и конкретному запрету, без ссылок на игровые объекты.
/datum/tgui/var/list/coordinator_access

/mob/living/silicon/ai/proc/coordinator_session_valid(datum/tgui/ui)
	if(istype(ui.src_object, /obj/machinery/ai/master_subcontroller))
		return FALSE
	var/obj/machinery/target = ui.src_object
	var/area/zone = get_area(target)
	var/obj/machinery/ai/master_subcontroller/controller = find_subcontroller(zone, TRUE)
	if(!controller || controller.denied_areas[zone] == ui.coordinator_access)
		return TRUE
	to_chat(src, span_warning("Доступ ограничен. Подключитесь к устройству заново."))
	ui.close()
	return FALSE

/mob/living/silicon/ai/proc/coordinator_attempt_valid(obj/machinery/target, obj/machinery/ai/master_subcontroller/controller, area/zone, list/permit)
	return client && !QDELETED(target) && !QDELETED(controller) && !control_disabled && get_area(target) == zone && controller.denied_areas[zone] == permit && controller.available() && can_see(target)

/mob/living/silicon/ai/proc/wait_for_coordinator(obj/machinery/target, obj/machinery/ai/master_subcontroller/controller)
	if(DOING_INTERACTION_WITH_TARGET(src, target) || !client || incapacitated() || !can_see(target))
		return FALSE
	var/area/zone = get_area(target)
	var/list/permit = controller.denied_areas[zone]
	var/delay = istype(target, /obj/machinery/door) ? 10 SECONDS : 60 SECONDS
	controller.record_audit(src, "Попытка взлома: [target.name] в зоне «[zone.name]» ([target.x], [target.y], [target.z]) · [delay / (1 SECONDS)] с")
	to_chat(src, span_warning("Запрет координатора. Взлом [target.name] займёт [delay / (1 SECONDS)] с. Попытка записана в журнал аудита."))
	if(!do_after(src, delay, target, timed_action_flags = IGNORE_HELD_ITEM, extra_checks = CALLBACK(src, PROC_REF(coordinator_attempt_valid), target, controller, zone, permit), show_cog = FALSE))
		return FALSE
	return coordinator_attempt_valid(target, controller, zone, permit) && find_subcontroller(zone, TRUE) == controller && can_interact_with(target)

/mob/living/silicon/ai/proc/access_machine(atom/target)
	if(istype(target, /obj/machinery/ai/master_subcontroller))
		return
	var/obj/machinery/ai/master_subcontroller/controller
	if(ismachinery(target))
		controller = find_subcontroller(get_area(target), TRUE)
	if(!controller)
		return target.attack_ai(src)
	var/list/permit = controller.denied_areas[get_area(target)]
	if(!wait_for_coordinator(target, controller))
		return
	. = target.attack_ai(src)
	if(!QDELETED(target) && !QDELETED(src))
		var/datum/tgui/ui = SStgui.get_open_ui(src, target)
		if(ui)
			ui.coordinator_access = permit

#undef COORDINATOR_LOG_LIMIT

/** Плата для сборки координатора ИИ штатными инструментами. */
/obj/item/circuitboard/machine/ai_master_subcontroller
	name = "Master Subcontroller"
	build_path = /obj/machinery/ai/master_subcontroller
	req_components = list(/obj/item/stock_parts/capacitor = 2, /obj/item/stock_parts/matter_bin = 1, /obj/item/stack/cable_coil = 5)

/** Открывает изготовление платы координатора ИИ. */
/datum/design/board/ai_master_subcontroller
	id = "ai_master_subcontroller"
	name = "Master Subcontroller"
	desc = "Настраиваемый координатор совместных операций ИИ."
	build_path = /obj/item/circuitboard/machine/ai_master_subcontroller
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE
