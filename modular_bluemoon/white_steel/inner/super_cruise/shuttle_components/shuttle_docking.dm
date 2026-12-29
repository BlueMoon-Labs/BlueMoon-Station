
/obj/machinery/computer/shuttle_flight
	var/mob/camera/aiEye/remote/eyeobj
	var/mob/living/current_user = null
	var/list/actions = list()
	//WHITE-STEEL FIX: кастомный off-экшен - базовый /datum/action/innate/camera_off
	//жёстко кастит origin к /obj/machinery/computer/camera_advanced, а наша консоль
	///- /shuttle_flight к нему не относится, поэтому кнопка "отключиться" падала бы в рантайм.
	var/datum/action/innate/camera_off/supercruise/off_action = new
	var/datum/action/innate/supercruise_docker_rotate/rotate_action = new
	var/datum/action/innate/supercruise_docker_place/place_action = new
	var/shuttlePortId = ""
	var/shuttlePortName = "Выбрать место стыковки"
	var/obj/docking_port/stationary/my_port //the custom docking port placed by this console
	var/obj/docking_port/mobile/shuttle_port //the mobile docking port of the connected shuttle
	var/view_range = 0
	var/list/whitelist_turfs = list(
		/turf/open/space,
		/turf/open/openspace,
		/turf/open/floor/plating/lavaland_baseturf,
		/turf/open/floor/plating/asteroid,
		/turf/open/lava,
		/turf/open/floor/plating/beach/sand/exoplanet,
		/turf/open/floor/grass/exoplanet,
		/turf/open/floor/plating/ice/smooth,
	)
	var/designate_time = 50
	var/turf/designating_target_loc
	var/datum/action/innate/camera_jump/supercruise_shuttle_docker/docker_action = new

/obj/machinery/computer/shuttle_flight/Initialize(mapload, obj/item/circuitboard/C)
	. = ..()
	//WHITE-STEEL FIX: раньше Initialize/Destroy были объявлены ДВАЖДЫ - здесь и в
	//shuttle_console.dm. DreamMaker оставляет только последнее объявление (а файл
	//shuttle_console.dm подключается ВЫШЕ в tgstation.dme), поэтому валидные док-порты
	//и shuttlePortId не инициализировались. Теперь объявление одно, здесь.
	valid_docks = params2list(possible_destinations)
	if(shuttleId)
		shuttlePortId = "[shuttleId]_custom"
	else
		var/static/i = 0
		shuttlePortId = "unlinked_shuttle_console_[i++]"
	GLOB.navigation_computers += src
	whitelist_turfs = typecacheof(whitelist_turfs)

/obj/machinery/computer/shuttle_flight/on_unset_machine(mob/M)
	if(M && M == current_user)
		remove_eye_control(M)

/obj/machinery/computer/shuttle_flight/Destroy()
	if(current_user)
		remove_eye_control(current_user)
	if(eyeobj)
		QDEL_NULL(eyeobj)
	QDEL_LIST(actions)
	current_user = null
	SSorbits.open_orbital_maps -= SStgui.get_all_open_uis(src)
	if(shuttleObject)
		shuttleObject.controlling_computer = null
		set_shuttle_object(null)
	. = ..()
	GLOB.navigation_computers -= src

/obj/machinery/computer/shuttle_flight/proc/GrantActions(mob/living/user)
	if(QDELETED(off_action))
		off_action = new
	if(QDELETED(rotate_action))
		rotate_action = new
	if(QDELETED(place_action))
		place_action = new
	if(QDELETED(docker_action))
		docker_action = new
	for(var/datum/action/granted as anything in list(off_action, rotate_action, place_action, docker_action))
		granted.target = user
		granted.Grant(user)
		actions += granted
		// Кнопка удаляется вместе с телом оператора, а переменная консоли держала бы её
		RegisterSignal(granted, COMSIG_PARENT_QDELETING, PROC_REF(forget_action), override = TRUE)

/obj/machinery/computer/shuttle_flight/proc/forget_action(datum/action/source)
	SIGNAL_HANDLER
	actions -= source
	if(off_action == source)
		off_action = null
	if(rotate_action == source)
		rotate_action = null
	if(place_action == source)
		place_action = null
	if(docker_action == source)
		docker_action = null

/obj/machinery/computer/shuttle_flight/proc/forget_port(datum/source)
	SIGNAL_HANDLER
	if(my_port == source)
		my_port = null

// У шаттла и станции две консоли с одним shuttlePortId. После защиты портов от
// z-clear старый порт больше не исчезает вместе с руиной, поэтому перед стыковкой
// убираем дубликаты: иначе getDock() возвращает самый старый порт на прошлой руине.
/obj/machinery/computer/shuttle_flight/proc/clear_stale_custom_ports()
	for(var/obj/docking_port/stationary/stale_port in SSshuttle.stationary.Copy())
		if(stale_port == my_port || stale_port.shuttle_id != shuttlePortId)
			continue
		stale_port.delete_after = TRUE
		stale_port.shuttle_id = null
		stale_port.name = "Старый [stale_port.name]"
		// Занятый порт удалится при отлёте пристыкованного шаттла. Свободный можно
		// удалить сразу; его Destroy() сам очистит previous/destination у шаттлов.
		if(!stale_port.get_docked())
			qdel(stale_port, TRUE)

/obj/machinery/computer/shuttle_flight/proc/CreateEye()
	shuttle_port = SSshuttle.getShuttle(shuttleId)
	if(QDELETED(shuttle_port))
		shuttle_port = null
		return

	eyeobj = new /mob/camera/aiEye/remote/supercruise_docker(null, src)
	var/mob/camera/aiEye/remote/supercruise_docker/the_eye = eyeobj
	the_eye.setDir(shuttle_port.dir)
	var/turf/origin = locate(shuttle_port.x, shuttle_port.y, shuttle_port.z)
	for(var/V in shuttle_port.shuttle_areas)
		var/area/A = V
		for(var/turf/T in A)
			if(T.get_virtual_z_level() != origin.get_virtual_z_level())
				continue
			var/image/I = image('icons/effects/alphacolors.dmi', origin, "red")
			var/x_off = T.x - origin.x
			var/y_off = T.y - origin.y
			I.loc = locate(origin.x + x_off, origin.y + y_off, origin.z) //we have to set this after creating the image because it might be null, and images created in nullspace are immutable.
			I.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
			the_eye.placement_images[I] = list(x_off, y_off)

/obj/machinery/computer/shuttle_flight/proc/give_eye_control(mob/user)
	if(!isliving(user) || !user.client)
		return
	if(!eyeobj)
		CreateEye()
		if(!eyeobj)
			return
	GrantActions(user)
	current_user = user
	eyeobj.eye_user = user
	eyeobj.name = "Camera Eye ([user.name])"
	//WHITE-STEEL FIX: set_machine() сам зовёт unset_machine(), если машина уже была этой
	//консолью, а тот - on_unset_machine() -> remove_eye_control(). Так как current_user
	//выставлен чуть выше, remove_eye_control() снимал ТОЛЬКО ЧТО выданные экшены и
	//обнулял оператора: игрок оставался в камере без единой кнопки (в том числе
	//"отключиться") и не мог выйти, а место стыковки не ставилось, т.к.
	//placeLandingSpot() выходит по `!current_user`. Взаимодействие с консолью
	//(INTERACT_MACHINE_SET_MACHINE) уже сделало machine == src - не дёргаем повторно.
	if(user.machine != src)
		user.set_machine(src)
	user.remote_control = eyeobj
	user.reset_perspective(eyeobj)
	eyeobj.setLoc(eyeobj.loc)
	user.client.view_size.supress()
	if(!QDELETED(user) && user.client)
		var/mob/camera/aiEye/remote/supercruise_docker/the_eye = eyeobj
		var/list/to_add = list()
		if(the_eye.placement_images)
			to_add += the_eye.placement_images
		if(the_eye.placed_images)
			to_add += the_eye.placed_images
		if(shuttleObject && !shuttleObject.stealth)
			to_add += SSshuttle.hidden_shuttle_turf_images

		user.client.images += to_add
		user.client.view_size.setTo(view_range)

/obj/machinery/computer/shuttle_flight/remove_eye_control(mob/user)
	//WHITE-STEEL FIX: обнуляем оператора ДО unset_machine().
	//Иначе user.unset_machine() зовёт on_unset_machine(), тот видит M == current_user
	//и снова вызывает remove_eye_control() - бесконечная рекурсия ("Maximum recursion
	//level reached"), из-за которой консоль зависает, стыковка не завершается,
	//а сама консоль перестаёт удаляться (qdel loop).
	current_user = null
	if(user && !QDELETED(user))
		for(var/V in actions)
			var/datum/action/A = V
			if(A)
				A.Remove(user)
	actions.Cut()
	if(eyeobj)
		if(istype(eyeobj) && eyeobj.visibleCameraChunks)
			for(var/V in eyeobj.visibleCameraChunks)
				var/datum/camerachunk/C = V
				if(C)
					C.remove(eyeobj)
		if(user && !QDELETED(user) && user.client)
			user.reset_perspective(null)
			if(eyeobj.visible_icon && eyeobj.user_image)
				user.client.images -= eyeobj.user_image
			user.client.view_size.unsupress()
		eyeobj.eye_user = null
	if(user && !QDELETED(user))
		if(user.remote_control == eyeobj)
			user.remote_control = null
		user.unset_machine()
	playsound(src, 'sound/machines/terminal_off.ogg', 25, FALSE)
	if(user && !QDELETED(user) && user.client && eyeobj)
		var/mob/camera/aiEye/remote/supercruise_docker/the_eye = eyeobj
		var/list/to_remove = list()
		if(the_eye.placement_images)
			to_remove += the_eye.placement_images
		if(the_eye.placed_images)
			to_remove += the_eye.placed_images
		if(shuttleObject && !shuttleObject.stealth)
			to_remove += SSshuttle.hidden_shuttle_turf_images
		user.client.images -= to_remove
		user.client.view_size.resetToDefault()

/obj/machinery/computer/shuttle_flight/proc/placeLandingSpot()
	if(designating_target_loc || !current_user)
		return

	if(QDELETED(shuttleObject))
		to_chat(usr, span_warning("Шаттл уже пристыкован."))
		return

	var/mob/camera/aiEye/remote/supercruise_docker/the_eye = eyeobj
	var/landing_clear = checkLandingSpot()
	if(designate_time && (landing_clear != SHUTTLE_DOCKER_BLOCKED))
		to_chat(current_user, span_warning("Начинаем стыковку, подождите [DisplayTimeText(designate_time)]..."))
		designating_target_loc = the_eye.loc
		//WHITE-STEEL PORT: target обязан быть валидным атомом - NONE давал прогресс-бар на null-цели.
		var/wait_completed = do_after(current_user, designate_time, designating_target_loc, TRUE, CALLBACK(src, .proc/canDesignateTarget))
		designating_target_loc = null
		if(!current_user)
			return
		if(!wait_completed)
			to_chat(current_user, span_warning("Операция отменена."))
			return
		landing_clear = checkLandingSpot()

	if(landing_clear != SHUTTLE_DOCKER_LANDING_CLEAR)
		switch(landing_clear)
			if(SHUTTLE_DOCKER_BLOCKED)
				to_chat(current_user, span_warning("Неправильная локация."))
			if(SHUTTLE_DOCKER_BLOCKED_BY_HIDDEN_PORT)
				to_chat(current_user, span_warning("Неизвестный объект в зоне высадки. Выберите другое место."))
		return

	///Make one use port that deleted after fly off, to don't lose info that need on to properly fly off.
	if(my_port)
		UnregisterSignal(my_port, COMSIG_PARENT_QDELETING)
		my_port.delete_after = TRUE
		my_port.shuttle_id = null
		my_port.name = "Старый [my_port.name]"
		my_port = null

	if(!my_port)
		my_port = new()
		if(my_port.registered)
			my_port.unregister()
		my_port.name = shuttlePortName
		my_port.shuttle_id = shuttlePortId
		my_port.height = shuttle_port.height
		my_port.width = shuttle_port.width
		my_port.dheight = shuttle_port.dheight
		my_port.dwidth = shuttle_port.dwidth
		my_port.hidden = shuttle_port.hidden
		my_port.register(TRUE)
		RegisterSignal(my_port, COMSIG_PARENT_QDELETING, PROC_REF(forget_port))
	my_port.setDir(the_eye.dir)
	my_port.forceMove(locate(eyeobj.x, eyeobj.y, eyeobj.z))
	clear_stale_custom_ports()

	if(current_user.client)
		current_user.client.images -= the_eye.placed_images

	QDEL_LIST(the_eye.placed_images)

	for(var/V in the_eye.placement_images)
		var/image/I = V
		var/image/newI = image('icons/effects/alphacolors.dmi', the_eye.loc, "blue")
		newI.loc = I.loc //It is highly unlikely that any landing spot including a null tile will get this far, but better safe than sorry.
		newI.layer = ABOVE_OPEN_TURF_LAYER
		newI.plane = 0
		newI.mouse_opacity = 0
		the_eye.placed_images += newI

	//Go to destination
	var/obj/docking_port/mobile/M = SSshuttle.getShuttle(shuttleId)
	switch(SSshuttle.moveShuttle(shuttleId, shuttlePortId, 1))
		if(0)
			remove_eye_control(usr)
			QDEL_NULL(shuttleObject)
			//Hold the shuttle in the docking position until ready.
			M.setTimer(INFINITY)
			say("Ожидайте...")
			INVOKE_ASYNC(src, .proc/unfreeze_shuttle, M, SSmapping.get_level(eyeobj.z))
		if(1)
			to_chat(usr, span_warning("Неправильный шаттл запрошен."))
		else
			to_chat(usr, span_notice("Не понимаю."))

	return TRUE

/obj/machinery/computer/shuttle_flight/proc/canDesignateTarget()
	if(!designating_target_loc || !current_user || (eyeobj.loc != designating_target_loc) || (machine_stat & (NOPOWER|BROKEN)) )
		return FALSE
	return TRUE

/obj/machinery/computer/shuttle_flight/proc/rotateLandingSpot()
	var/mob/camera/aiEye/remote/supercruise_docker/the_eye = eyeobj
	var/list/image_cache = the_eye.placement_images
	the_eye.setDir(turn(the_eye.dir, -90))
	for(var/i in 1 to image_cache.len)
		var/image/pic = image_cache[i]
		var/list/coords = image_cache[pic]
		var/Tmp = coords[1]
		coords[1] = coords[2]
		coords[2] = -Tmp
		pic.loc = locate(the_eye.x + coords[1], the_eye.y + coords[2], the_eye.z)
	checkLandingSpot()

/obj/machinery/computer/shuttle_flight/proc/checkLandingSpot()
	var/mob/camera/aiEye/remote/supercruise_docker/the_eye = eyeobj
	var/turf/eyeturf = get_turf(the_eye)
	if(!eyeturf)
		return SHUTTLE_DOCKER_BLOCKED
	if(!eyeturf.z)
		return SHUTTLE_DOCKER_BLOCKED

	. = SHUTTLE_DOCKER_LANDING_CLEAR
	var/list/bounds = shuttle_port.return_coords(the_eye.x, the_eye.y, the_eye.dir)
	var/list/overlappers = SSshuttle.get_dock_overlap(bounds[1], bounds[2], bounds[3], bounds[4], the_eye.z)
	var/list/image_cache = the_eye.placement_images
	for(var/i in 1 to image_cache.len)
		var/image/I = image_cache[i]
		var/list/coords = image_cache[I]
		var/turf/T = locate(eyeturf.x + coords[1], eyeturf.y + coords[2], eyeturf.z)
		I.loc = T
		switch(checkLandingTurf(T, overlappers))
			if(SHUTTLE_DOCKER_LANDING_CLEAR)
				I.icon_state = "green"
			if(SHUTTLE_DOCKER_BLOCKED_BY_HIDDEN_PORT)
				I.icon_state = "green"
				if(. == SHUTTLE_DOCKER_LANDING_CLEAR)
					. = SHUTTLE_DOCKER_BLOCKED_BY_HIDDEN_PORT
			else
				I.icon_state = "red"
				. = SHUTTLE_DOCKER_BLOCKED

/obj/machinery/computer/shuttle_flight/proc/checkLandingTurf(turf/T, list/overlappers)
	// Too close to the map edge is never allowed
	if(!T || T.x <= 10 || T.y <= 10 || T.x >= world.maxx - 10 || T.y >= world.maxy - 10)
		return SHUTTLE_DOCKER_BLOCKED
	// If it's one of our shuttle areas assume it's ok to be there
	if(shuttle_port.shuttle_areas[T.loc])
		return SHUTTLE_DOCKER_LANDING_CLEAR
	. = SHUTTLE_DOCKER_LANDING_CLEAR
	// See if the turf is hidden from us
	var/list/hidden_turf_info
	if(!shuttleObject.stealth)
		hidden_turf_info = SSshuttle.hidden_shuttle_turfs[T]
		if(hidden_turf_info)
			. = SHUTTLE_DOCKER_BLOCKED_BY_HIDDEN_PORT

	if(length(whitelist_turfs))
		var/turf_type = hidden_turf_info ? hidden_turf_info[2] : T.type
		if(!is_type_in_typecache(turf_type, whitelist_turfs))
			return SHUTTLE_DOCKER_BLOCKED

	// Checking for overlapping dock boundaries
	for(var/i in 1 to overlappers.len)
		var/obj/docking_port/port = overlappers[i]
		if(port == my_port)
			continue
		var/port_hidden = !shuttleObject.stealth && port.hidden
		//WHITE-STEEL FIX: get_dock_overlap() отдаёт прямоугольник [x_min, y_min, x_max, y_max]
		//(см. get_rect_overlap), а не списки координат. Из-за индексации overlap[1] как списка
		//сыпался рантайм "bad index" и проверка перекрытия доков не работала вовсе.
		var/list/overlap = overlappers[port]
		if(T.x >= overlap[1] && T.x <= overlap[3] && T.y >= overlap[2] && T.y <= overlap[4])
			if(port_hidden)
				. = SHUTTLE_DOCKER_BLOCKED_BY_HIDDEN_PORT
			else
				return SHUTTLE_DOCKER_BLOCKED

/obj/machinery/computer/shuttle_flight/proc/update_hidden_docking_ports(list/remove_images, list/add_images)
	if(!shuttleObject?.stealth && current_user && current_user.client)
		current_user.client.images -= remove_images
		current_user.client.images += add_images

/obj/machinery/computer/shuttle_flight/connect_to_shuttle(obj/docking_port/mobile/port, obj/docking_port/stationary/dock, idnum, override=FALSE)
	if(port && (shuttleId == initial(shuttleId) || override))
		shuttleId = port.shuttle_id
		shuttlePortId = "[shuttleId]_custom"

/mob/camera/aiEye/remote/supercruise_docker
	visible_icon = FALSE
	use_static = FALSE
	var/list/placement_images = list()
	var/list/placed_images = list()

/mob/camera/aiEye/remote/supercruise_docker/Initialize(mapload, obj/machinery/computer/camera_advanced/origin)
	src.origin = origin
	return ..()

/mob/camera/aiEye/remote/supercruise_docker/setLoc(T, force_update = FALSE)
	..()
	var/obj/machinery/computer/shuttle_flight/console = origin
	console.checkLandingSpot()

/mob/camera/aiEye/remote/supercruise_docker/update_remote_sight(mob/living/user)
	user.sight = BLIND|SEE_TURFS
	user.lighting_alpha = LIGHTING_PLANE_ALPHA_INVISIBLE
	user.sync_lighting_plane_alpha()
	return TRUE

/datum/action/innate/supercruise_docker_rotate
	name = "Поворот"
	icon_icon = 'icons/mob/actions/actions_mecha.dmi'
	button_icon_state = "mech_cycle_equip_off"

/datum/action/innate/supercruise_docker_rotate/Activate()
	if(QDELETED(target) || !isliving(target))
		return
	var/mob/living/C = target
	var/mob/camera/aiEye/remote/remote_eye = C.remote_control
	var/obj/machinery/computer/shuttle_flight/origin = remote_eye.origin
	origin.rotateLandingSpot()

//WHITE-STEEL PORT: уникальный путь - нельзя переиспользовать /datum/action/innate/shuttledocker_place,
//иначе мы затирали рабочее действие базовой консоли навигации (navigation_computer.dm) и обычные шаттлы переставали стыковаться.
/datum/action/innate/supercruise_docker_place
	name = "Установка"
	icon_icon = 'icons/mob/actions/actions_mecha.dmi'
	button_icon_state = "mech_zoom_off"

/datum/action/innate/supercruise_docker_place/Activate()
	if(QDELETED(target) || !isliving(target))
		return
	var/mob/living/C = target
	var/mob/camera/aiEye/remote/remote_eye = C.remote_control
	var/obj/machinery/computer/shuttle_flight/origin = remote_eye.origin
	origin.placeLandingSpot(target)

//WHITE-STEEL FIX: рабочая кнопка "отключиться от камер" для консоли /shuttle_flight.
//Наследник базового camera_off, но без каста origin к /camera_advanced (наша консоль -
///obj/machinery/computer/shuttle_flight, а не камера-адвансед), иначе Activate() падал.
/datum/action/innate/camera_off/supercruise
	name = "Отключиться от камер"

/datum/action/innate/camera_off/supercruise/Activate()
	if(QDELETED(target) || !isliving(target))
		return
	var/mob/living/C = target
	var/mob/camera/aiEye/remote/supercruise_docker/eye = C.remote_control
	if(!istype(eye))
		return
	var/obj/machinery/computer/shuttle_flight/console = eye.origin
	if(istype(console))
		console.remove_eye_control(C)

//WHITE-STEEL PORT: уникальный путь - нельзя переиспользовать /datum/action/innate/camera_jump/shuttle_docker,
//иначе мы затирали рабочее действие базовой консоли навигации (navigation_computer.dm).
/datum/action/innate/camera_jump/supercruise_shuttle_docker
	name = "Прыгнуть к зоне"
	button_icon_state = "camera_jump"

/datum/action/innate/camera_jump/supercruise_shuttle_docker/Activate()
	if(QDELETED(target) || !isliving(target))
		return
	var/mob/living/C = target
	var/mob/camera/aiEye/remote/remote_eye = C.remote_control
	var/obj/machinery/computer/shuttle_flight/console = remote_eye.origin

	if(QDELETED(console.shuttleObject) || !console.shuttleObject.docking_target)
		return

	playsound(console, 'sound/machines/terminal_prompt_deny.ogg', 25, 0)

	var/list/L = list()
	for(var/V in SSshuttle.stationary)
		if(!V)
			stack_trace("SSshuttle.stationary have null entry!")
			continue
		var/obj/docking_port/stationary/S = V
		if(console.shuttleObject.docking_target.z_in_contents(S.z) && (S.shuttle_id in console.valid_docks))
			L["(L.len)[S.name]"] = S

	playsound(console, 'sound/machines/terminal_prompt.ogg', 25, FALSE)
	var/selected = input("Куда?", "Зоны", null) as null|anything in L
	if(QDELETED(src) || QDELETED(target) || !isliving(target))
		return
	playsound(src, "terminal_type", 25, 0)
	if(selected)
		var/turf/T = get_turf(L[selected])
		if(T)
			playsound(console, 'sound/machines/terminal_prompt_confirm.ogg', 25, 0)
			remote_eye.setLoc(T)
			to_chat(target, span_notice("Прыгаем к [selected]."))
			C.overlay_fullscreen("flash", /atom/movable/screen/fullscreen/flash)
			C.clear_fullscreen("flash", 3)
	else
		playsound(console, 'sound/machines/terminal_prompt_deny.ogg', 25, 0)

