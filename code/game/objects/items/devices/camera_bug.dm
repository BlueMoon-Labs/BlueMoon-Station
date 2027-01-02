#define DEFAULT_MAP_SIZE 15

/obj/item/camera_bug
	name = "camera bug"
	desc = "For illicit snooping through the camera network."
	icon = 'icons/obj/device.dmi'
	icon_state	= "camera_bug"
	w_class		= WEIGHT_CLASS_TINY
	item_state	= "camera_bug"
	throw_speed	= 4
	throw_range	= 20
	item_flags = NOBLUDGEON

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
	var/list/camera_map_data
	var/camera_map_updated_at = -1
	var/show_departments = FALSE
	// Слабая ссылка сохраняет выбор, не удерживая удалённую камеру.
	var/datum/weakref/last_camera

/obj/item/camera_bug/Initialize(mapload)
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

/obj/item/camera_bug/Destroy()
	if(cam_screen)
		cam_screen.screen_loc = null
		qdel(cam_screen)
	QDEL_NULL(cam_plane_group)
	qdel(cam_background)
	active_camera = null
	last_camera = null
	last_camera_turf = null
	camera_map_data = null
	return ..()

/obj/item/camera_bug/interact(mob/user)
	ui_interact(user)

/obj/item/camera_bug/attack_self(mob/user)
	user.set_machine(src)
	interact(user)

/obj/item/camera_bug/ui_interact(mob/user, datum/tgui/ui)
	// Update UI
	ui = SStgui.try_update_ui(user, src, ui)

	if(!ui && !length(concurrent_users))
		active_camera = camera_console_initial_camera(get_available_cameras(), last_camera)
		last_camera = active_camera ? WEAKREF(active_camera) : null
		last_camera_turf = null

	// Update the camera, showing static if necessary and updating data if the location has moved.
	update_active_camera_screen()

	if(!ui)
		var/turf/device_turf = get_turf(src)
		send_camera_console_map_assets(user, device_turf?.z)
		var/user_ref = REF(user)
		var/is_living = isliving(user)
		// Ghosts shouldn't count towards concurrent users, which produces
		// an audible terminal_on click.
		if(is_living)
			concurrent_users += user_ref
		// Turn on the console
		if(length(concurrent_users) == 1 && is_living)
			playsound(src, 'sound/machines/terminal_on.ogg', 25, FALSE)
		// Register map objects
		user.client.register_map_obj(cam_screen)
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

/obj/item/camera_bug/ui_data()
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

/obj/item/camera_bug/ui_static_data()
	var/list/data = list()
	data["mapRef"] = map_name
	var/turf/device_turf = get_turf(src)
	data["z"] = device_turf?.z
	data["maps"] = camera_console_map_data(device_turf?.z)
	return data

/obj/item/camera_bug/update_minimap_assets(mob/user)
	var/turf/device_turf = get_turf(src)
	send_camera_console_map_assets(user, device_turf?.z)
	return TRUE

/obj/item/camera_bug/ui_act(action, params)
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
		var/turf/device_turf = get_turf(src)
		var/device_z = device_turf?.z
		if(selected_camera && selected_camera.z != device_z && (is_away_level(device_z) || is_away_level(selected_camera.z)))
			selected_camera = null
		if(selected_camera && !antag_training_camera_visible(selected_camera, src))
			selected_camera = null
		active_camera = selected_camera
		last_camera = selected_camera ? WEAKREF(selected_camera) : null
		last_camera_turf = null
		playsound(src, get_sfx("terminal_type"), 25, FALSE)

		update_active_camera_screen()

		return TRUE

/obj/item/camera_bug/proc/update_active_camera_screen()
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

	if(!length(visible_turfs))
		show_camera_static()
		return

	var/list/bbox = get_bbox_of_atoms(visible_turfs)
	if(!bbox)
		show_camera_static()
		return
	var/size_x = bbox[3] - bbox[1] + 1
	var/size_y = bbox[4] - bbox[2] + 1

	cam_screen.vis_contents = visible_turfs
	cam_background.icon_state = "clear"
	cam_background.fill_rect(1, 1, size_x, size_y)

/obj/item/camera_bug/ui_close(mob/user)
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

/obj/item/camera_bug/proc/show_camera_static()
	cam_screen.vis_contents.Cut()
	cam_background.icon_state = "scanline2"
	cam_background.fill_rect(1, 1, DEFAULT_MAP_SIZE, DEFAULT_MAP_SIZE)

// Returns the list of cameras accessible from this computer
/obj/item/camera_bug/proc/get_available_cameras()
	var/list/D = list()
	var/turf/device_turf = get_turf(src)
	var/device_z = device_turf?.z
	var/console_away = is_away_level(device_z)
	for(var/network_name in network)
		var/list/network_cameras = GLOB.cameranet.get_cameras_by_network(network_name)
		for(var/tag in network_cameras)
			var/obj/machinery/camera/C = network_cameras[tag]
			if(C.z != device_z && (console_away || is_away_level(C.z)))
				continue
			if(!antag_training_camera_visible(C, src))
				continue
			D[tag] = C
	return D

/obj/item/camera_bug/integrated_network
	name = "integrated camera view"
	desc = "Подключаемое устройство к общей сети камер интегральных схем для просмотра"
	network = list("integrated")

#undef DEFAULT_MAP_SIZE
