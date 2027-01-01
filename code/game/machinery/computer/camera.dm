#define DEFAULT_MAP_SIZE 15

/obj/machinery/computer/security
	name = "security camera console"
	desc = "Используется для просмотра камер станции и их состояния на карте."
	icon_screen = "cameras"
	icon_keyboard = "security_key"
	circuit = /obj/item/circuitboard/computer/security
	light_color = LIGHT_COLOR_RED
	interaction_flags_machine = INTERACT_MACHINE_ALLOW_SILICON | INTERACT_MACHINE_SET_MACHINE

	var/list/network = list("ss13")
	var/obj/machinery/camera/active_camera
	/// The turf where the camera was last updated.
	var/turf/last_camera_turf
	var/list/concurrent_users = list()

	// Stuff needed to render the map
	var/map_name
	var/atom/movable/screen/map_view/cam_screen
	var/datum/plane_master_group/popup/cam_plane_group
	var/atom/movable/screen/background/cam_background
	// Общий для зрителей снимок содержит только значения, без ссылок на камеры.
	var/list/camera_map_data
	var/camera_map_updated_at = -1
	var/show_departments = FALSE
	// Слабая ссылка сохраняет выбор, не удерживая удалённую камеру.
	var/datum/weakref/last_camera

/obj/machinery/computer/security/Initialize(mapload)
	. = ..()
	// Map name has to start and end with an A-Z character,
	// and definitely NOT with a square bracket or even a number.
	// I wasted 6 hours on this. :agony:
	map_name = "camera_console_[REF(src)]_map"
	// Convert networks to lowercase
	for(var/i in network)
		network -= i
		network += lowertext(i)
	// Initialize map objects
	cam_screen = new
	cam_screen.name = "screen"
	cam_screen.assigned_map = map_name
	cam_screen.del_on_map_removal = FALSE
	cam_screen.screen_loc = "[map_name]:1,1"
	cam_background = new
	cam_background.assigned_map = map_name
	cam_background.del_on_map_removal = FALSE

/obj/machinery/computer/security/Destroy()
	if(cam_screen)
		cam_screen.screen_loc = null
		qdel(cam_screen)
	QDEL_NULL(cam_plane_group)
	qdel(cam_background)
	camera_map_data = null
	active_camera = null
	last_camera = null
	last_camera_turf = null
	return ..()

/obj/machinery/computer/security/connect_to_shuttle(obj/docking_port/mobile/port, obj/docking_port/stationary/dock, idnum, override=FALSE)
	for(var/i in network)
		network -= i
		network += "[idnum][i]"

/// Сеть консоли живёт только в её типе, поэтому сборка из фрейма всегда давала
/// заводской набор. Читаем настройку с платы - её задают мультитулом и она же
/// запоминается при разборке.
/obj/machinery/computer/security/on_construction()
	. = ..()
	var/obj/item/circuitboard/computer/security/board = circuit
	if(istype(board))
		board.configure_machine(src)

/// Разбор обязан оставить в плате ту сеть, на которой консоль работала, иначе
/// собранный обратно монитор смотрит в пустоту.
/obj/machinery/computer/security/on_deconstruction()
	. = ..()
	var/obj/item/circuitboard/computer/security/board = circuit
	if(istype(board))
		board.network = network?.Copy()

/obj/machinery/computer/security/ui_interact(mob/user, datum/tgui/ui)
	// Update UI
	ui = SStgui.try_update_ui(user, src, ui)

	if(!ui && !length(concurrent_users))
		active_camera = camera_console_initial_camera(get_available_cameras(), last_camera)
		last_camera = active_camera ? WEAKREF(active_camera) : null
		last_camera_turf = null

	// Update the camera, showing static if necessary and updating data if the location has moved.
	update_active_camera_screen()

	if(!ui)
		send_camera_console_map_assets(user, z)
		var/user_ref = REF(user)
		var/is_living = isliving(user)
		// Ghosts shouldn't count towards concurrent users, which produces
		// an audible terminal_on click.
		if(is_living)
			concurrent_users += user_ref
		// Turn on the console
		if(length(concurrent_users) == 1 && is_living)
			playsound(src, 'sound/machines/terminal_on.ogg', 25, FALSE)
			use_power(active_power_usage)
		// Register map objects
		user.client.register_map_obj(cam_screen)
		//Стопка строится при первом открытии: у большинства консолей окно не открывают за раунд.
		if(!cam_plane_group)
			cam_plane_group = new /datum/plane_master_group/popup(PLANE_GROUP_POPUP_WINDOW(src), map_name)
		for(var/plane_key in cam_plane_group.plane_masters)
			var/atom/movable/screen/plane_master/plane = cam_plane_group.plane_masters[plane_key]
			plane.refresh_backdrop(user)
		cam_plane_group.register_to_client(user.client)
		user.client.register_map_obj(cam_background)
		// Open UI
		ui = new(user, src, "CameraConsole", name)
		ui.open()

/obj/machinery/computer/security/ui_data()
	var/list/data = list()
	data["network"] = network
	data["show_departments"] = show_departments
	// Не пересобираем одинаковые данные для каждого зрителя в одном цикле TGUI.
	if(isnull(camera_map_data) || world.time >= camera_map_updated_at + 1 SECONDS)
		camera_map_updated_at = world.time
		camera_map_data = camera_console_camera_data(get_available_cameras())
	data["cameras"] = camera_map_data
	data["activeCamera"] = null
	if(!QDELETED(active_camera))
		data["activeCamera"] = list(
			name = active_camera.c_tag,
			status = active_camera.can_use(),
		)
	return data

/obj/machinery/computer/security/ui_static_data()
	var/list/data = list()
	data["mapRef"] = map_name
	data["z"] = z
	data["maps"] = camera_console_map_data(z)
	return data

/obj/machinery/computer/security/ui_act(action, params)
	. = ..()
	if(.)
		return

	if(action == "toggle_departments")
		show_departments = !show_departments
		return TRUE

	if(action == "switch_camera")
		var/c_tag = params["name"]
		//точечный поиск по кэшу сетей вместо пересборки всего списка на каждый клик
		var/obj/machinery/camera/selected_camera
		for(var/network_name in network)
			var/list/network_cameras = GLOB.cameranet.get_cameras_by_network(network_name)
			selected_camera = network_cameras?[c_tag]
			if(selected_camera)
				break
		if(selected_camera && selected_camera.z != z && (is_away_level(z) || is_away_level(selected_camera.z)))
			selected_camera = null //фильтр away-уровней, как в get_available_cameras
		if(selected_camera && !antag_training_camera_visible(selected_camera, src))
			selected_camera = null
		active_camera = selected_camera
		last_camera = selected_camera ? WEAKREF(selected_camera) : null
		last_camera_turf = null
		playsound(src, get_sfx("terminal_type"), 25, FALSE)

		update_active_camera_screen()

		return TRUE

/obj/machinery/computer/security/proc/update_active_camera_screen()
	// Show static if can't use the camera
	if(QDELETED(active_camera) || !active_camera?.can_use())
		show_camera_static()
		return

	var/list/visible_turfs = list()

	// Need to get camera's location or it
	var/cam_location = get_atom_on_turf(active_camera)

	// If we're not forcing an update for some reason and the cameras are in the same location,
	// we don't need to update anything.
	// Most security cameras will end here as they're not moving.
	var/newturf = get_turf(cam_location)
	if(last_camera_turf == newturf && !isemptylist(cam_screen.vis_contents))
		return

	// Cameras that get here are moving, and are likely attached to some moving atom such as cyborgs.
	last_camera_turf = get_turf(cam_location)

	var/list/visible_things = active_camera.isXRay() ? range(active_camera.view_range, cam_location) : view(active_camera.view_range, cam_location)

	if(istype(active_camera.loc, /obj/item/integrated_circuit/output/video_camera))
		visible_things = view(active_camera.view_range, newturf)

	for(var/turf/visible_turf in visible_things)
		visible_turfs += visible_turf

	// Guard: if no turfs are visible (camera in nullspace, just deleted, etc.) – show static
	if(!length(visible_turfs))
		show_camera_static()
		return

	var/list/bbox = get_bbox_of_atoms(visible_turfs)
	// Guard: bbox can be null if the list is empty or contains no atoms with valid coords
	if(!bbox)
		show_camera_static()
		return
	var/size_x = bbox[3] - bbox[1] + 1
	var/size_y = bbox[4] - bbox[2] + 1

	cam_screen.vis_contents = visible_turfs
	cam_background.icon_state = "clear"
	cam_background.fill_rect(1, 1, size_x, size_y)

/obj/machinery/computer/security/ui_close(mob/user)
	var/user_ref = REF(user)
	var/is_living = isliving(user)
	// Living creature or not, we remove you anyway.
	concurrent_users -= user_ref
	// Unregister map objects
	cam_plane_group?.unregister_from_client(user?.client)
	user?.client?.clear_map(map_name)
	// Turn off the console
	if(length(concurrent_users) == 0 && is_living)
		active_camera = null
		last_camera_turf = null
		cam_screen.vis_contents.Cut()
		playsound(src, 'sound/machines/terminal_off.ogg', 25, FALSE)
		use_power(0)

/obj/machinery/computer/security/proc/show_camera_static()
	cam_screen.vis_contents.Cut()
	cam_background.icon_state = "scanline2"
	cam_background.fill_rect(1, 1, DEFAULT_MAP_SIZE, DEFAULT_MAP_SIZE)

// Returns the list of cameras accessible from this computer
/obj/machinery/computer/security/proc/get_available_cameras()
	var/list/D = list()
	var/console_away = is_away_level(z)
	for(var/network_name in network)
		var/list/network_cameras = GLOB.cameranet.get_cameras_by_network(network_name)
		for(var/tag in network_cameras)
			var/obj/machinery/camera/C = network_cameras[tag]
			if(C.z != z && (console_away || is_away_level(C.z)))//if on away mission, can only receive feed from same z_level cameras
				continue
			if(!antag_training_camera_visible(C, src))
				continue
			D[tag] = C
	return D

// SECURITY MONITORS

/obj/machinery/computer/security/wooden_tv
	name = "security camera monitor"
	desc = "Старый телевизор, подключенный к сети камер станции."
	icon_state = "television"
	icon_keyboard = null
	icon_screen = "detective_tv"
	pass_flags = PASSTABLE
	unique_icon = TRUE

/obj/machinery/computer/security/mining
	name = "outpost camera console"
	desc = "Используется для доступа к различным камерам на аванпосте."
	icon_screen = "mining"
	icon_keyboard = "mining_key"
	network = list("mine", "auxbase")
	circuit = /obj/item/circuitboard/computer/mining

/obj/machinery/computer/security/research
	name = "research camera console"
	desc = "Используется для доступа к различным камерам научного отдела."
	network = list("rd")
	circuit = /obj/item/circuitboard/computer/research

/obj/machinery/computer/security/hos
	name = "\improper Head of Security's camera console"
	desc = "Специальная консоль безопасности с дополнительным доступом к сети трудового лагеря."
	network = list("ss13", "labor")
	circuit = null

/obj/machinery/computer/security/labor
	name = "labor camp monitoring"
	desc = "Используется для доступа к различным камерам трудового лагеря."
	network = list("labor")
	circuit = null

/obj/machinery/computer/security/qm
	name = "\improper Quartermaster's camera console"
	desc = "Консоль с доступом к сетям камер шахты, вспомогательной базы и хранилища."
	network = list("mine", "auxbase", "vault")
	circuit = null

// TELESCREENS

/obj/machinery/computer/security/telescreen
	name = "\improper Telescreen"
	desc = "Используется для просмотра пустой арены."
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "telescreen"
	icon_keyboard = null
	layer = SIGN_LAYER
	network = list("thunder")
	density = FALSE
	circuit = null
	light_power = 0
	unique_icon = TRUE

/obj/machinery/computer/security/telescreen/update_icon_state()
	icon_state = initial(icon_state)
	if(machine_stat & BROKEN)
		icon_state += "b"

/obj/machinery/computer/security/telescreen/entertainment
	name = "entertainment monitor"
	desc = "Блин, надеюсь, эти штуки ловят Лунное ТВ..."
	icon = 'icons/obj/status_display.dmi'
	icon_state = "entertainment_blank"
	network = list("thunder")
	density = FALSE
	circuit = null
	interaction_flags_atom = NONE  // interact() is called by BigClick()
	var/icon_state_off = "entertainment_blank"
	var/icon_state_on = "entertainment"

/obj/machinery/computer/security/telescreen/entertainment/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_CLICK, PROC_REF(BigClick))

// Bypass clickchain to allow humans to use the telescreen from a distance
/obj/machinery/computer/security/telescreen/entertainment/proc/BigClick()
	SIGNAL_HANDLER

	INVOKE_ASYNC(src, TYPE_PROC_REF(/atom, interact), usr)

/obj/machinery/computer/security/telescreen/entertainment/proc/notify(on)
	if(on && icon_state == icon_state_off)
		say(pick(
			"Feats of bravery live now at the thunderdome!",
			"Two enter, one leaves! Tune in now!",
			"Violence like you've never seen it before!",
			"Spears! Camera! Action! LIVE NOW!"))
		icon_state = icon_state_on
	else
		icon_state = icon_state_off

/obj/machinery/computer/security/telescreen/rd
	name = "\improper Research Director's telescreen"
	desc = "Позволяет научному руководителю наблюдать за ИИ и своими подручными, не покидая безопасного кабинета."
	network = list("rd", "aicore", "aiupload", "minisat", "xeno", "test")

/obj/machinery/computer/security/telescreen/circuitry
	name = "research telescreen"
	desc = "Телеэкран с доступом к сети камер исследовательского отдела."
	network = list("rd")

/obj/machinery/computer/security/telescreen/ce
	name = "\improper Chief Engineer's telescreen"
	desc = "Используется для наблюдения за двигателем, телекоммуникациями и мини-спутником."
	network = list("engine", "singularity", "tcomms", "minisat")

/obj/machinery/computer/security/telescreen/cmo
	name = "\improper Chief Medical Officer's telescreen"
	desc = "Телеэкран с доступом к сети камер медотсека."
	network = list("medbay")

/obj/machinery/computer/security/telescreen/vault
	name = "vault monitor"
	desc = "Телеэкран, который подключается к сети камер хранилища."
	network = list("vault")

/obj/machinery/computer/security/telescreen/toxins
	name = "bomb test site monitor"
	desc = "Телеэкран, подключаемый к камере испытательного полигона."
	network = list("toxins")

/obj/machinery/computer/security/telescreen/engine
	name = "engine monitor"
	desc = "Телеэкран, который подключается к сети камер двигателя."
	network = list("engine")

/obj/machinery/computer/security/telescreen/turbine
	name = "turbine monitor"
	desc = "Телеэкран, подключаемый к камере турбины."
	network = list("turbine")

/obj/machinery/computer/security/telescreen/interrogation
	name = "interrogation room monitor"
	desc = "Телеэкран, подключаемый к камере в комнате для допросов."
	network = list("interrogation")

/obj/machinery/computer/security/telescreen/prison
	name = "prison monitor"
	desc = "Телеэкран, подключаемый к сети камер пермабрига."
	network = list("prison")

/obj/machinery/computer/security/telescreen/auxbase
	name = "auxiliary base monitor"
	desc = "Телеэкран, подключаемый к камере вспомогательной базы."
	network = list("auxbase")

/obj/machinery/computer/security/telescreen/minisat
	name = "minisat monitor"
	desc = "Телеэкран, который подключается к сети камер мини-спутника."
	network = list("minisat")

/obj/machinery/computer/security/telescreen/aiupload
	name = "\improper AI upload monitor"
	desc = "Телеэкран, подключённый к сети камер комнаты загрузки законов ИИ."
	network = list("aiupload")

// Subtype that connects to shuttles.
/obj/machinery/computer/security/shuttle
	circuit = /obj/item/circuitboard/computer/security/shuttle

/obj/machinery/computer/security/shuttle/connect_to_shuttle(obj/docking_port/mobile/port, obj/docking_port/stationary/dock, idnum, override=FALSE)
	for(var/i in network)
		network -= i
		network += "[idnum][i]"

// Общие данные карты для стационарных и переносных устройств просмотра камер.
/proc/camera_console_map_data(z_level)
	var/list/maps = list()
	for(var/datum/minimap/floor_map as anything in SSminimaps.station_minimaps)
		if(is_away_level(z_level) && floor_map.z_level != z_level)
			continue
		var/list/stack = SSmapping.get_connected_levels(floor_map.z_level)
		maps += list(floor_map.get_ui_data(stack.Find(floor_map.z_level)))
	return maps

/proc/send_camera_console_map_assets(mob/user, z_level)
	var/list/map_assets = list()
	for(var/datum/minimap/floor_map as anything in SSminimaps.station_minimaps)
		if(is_away_level(z_level) && floor_map.z_level != z_level)
			continue
		map_assets += "minimap-[floor_map.id].png"
		if(floor_map.department_map_icon)
			map_assets += "minimap-[floor_map.id]-departments.png"
	SSassets.transport.send_assets(user, map_assets)

/obj/machinery/computer/security/update_minimap_assets(mob/user)
	send_camera_console_map_assets(user, z)
	return TRUE

/proc/camera_console_camera_data(list/cameras)
	var/list/data = list()
	for(var/tag in cameras)
		var/obj/machinery/camera/camera = cameras[tag]
		if(QDELETED(camera))
			continue
		var/turf/camera_turf = get_turf(camera)
		data += list(list(
			name = camera.c_tag,
			status = camera.can_use(),
			x = camera_turf?.x,
			y = camera_turf?.y,
			z = camera_turf?.z,
		))
	return data

// Последний выбор восстанавливается только среди камер, разрешённых этому устройству.
/proc/camera_console_initial_camera(list/cameras, datum/weakref/last_camera)
	var/obj/machinery/camera/previous_camera = last_camera?.resolve()
	if(!QDELETED(previous_camera) && cameras[previous_camera.c_tag] == previous_camera)
		return previous_camera
	var/obj/machinery/camera/fallback_camera
	for(var/tag in sort_list(cameras))
		var/obj/machinery/camera/camera = cameras[tag]
		if(QDELETED(camera))
			continue
		if(!fallback_camera)
			fallback_camera = camera
		if(camera.can_use())
			return camera
	return fallback_camera

#undef DEFAULT_MAP_SIZE
