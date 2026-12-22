/obj/effect/projector
	name = "fake window projector"
	icon = 'icons/turf/decals.dmi'
	icon_state = "arrows_red"
	invisibility = 100					// Показываем только выбранным зрителям.
	flags_1 = NO_SCREENTIPS_1|BLOCK_FACE_ATOM_1
	color = "#524b7a"
	var/image/projection
	var/projection_state = "stand"		// если null (ну или FALSE), то принимается название для спрайта без приписки и лишних _
	var/list/viewers = list()			// зрители проекции
	var/projection_pixel_y_offset = 0	// офсетт от стандартных штук, надстройка just_in_case
	var/projection_pixel_x_offset = 0	// офсетт от стандартных штук, надстройка just_in_case
	var/list/valid_area = list(/area/hilbertshotelstorage)	// зона в которой мы не показываем проекцию и не удаляемся
	var/projection_icon = 'modular_bluemoon/icons/projection/grass.dmi'
	var/projection_icon_state = "grass"
	var/area/hilbertshotel/own_area
	// Для освещаемого фона с маской укажите PROJECTION_PLANE.
	var/projection_plane = EMISSIVE_BLOCKER_PLANE

/obj/effect/projector/head
	projection_icon = 'modular_bluemoon/icons/projection/rails.dmi'
	projection_icon_state = "rails"

/obj/effect/projector/Initialize(mapload)
	if(istype(get_area(src), /area/hilbertshotel))
		var/area/hilbertshotel/HILBERT = get_area(src)
		own_area = HILBERT
		HILBERT.projectors += src
	update_icon(UPDATE_OVERLAYS)
	return ..()

/obj/effect/projector/update_overlays()
	. = ..()
	// Обновляем ту же картинку в client.images, в том числе при смене состояния поезда.
	if(!projection)
		projection = image(projection_icon, src, layer = ABOVE_MOB_LAYER)
	var/was_masked = PLANE_TO_TRUE(projection.plane) == PROJECTION_PLANE
	projection.icon = projection_icon
	projection.icon_state = "[projection_icon_state][projection_state ? "_[projection_state]" : ""]"
	SET_PLANE(projection, projection_plane, src)
	if(was_masked != (projection_plane == PROJECTION_PLANE))
		for(var/mob/viewer as anything in viewers)
			var/client/recipient = GET_CLIENT(viewer)
			if(recipient && (projection in recipient.images))
				viewer.set_projection_mask_source(src, projection_plane == PROJECTION_PLANE)
	projection.color = color
	projection.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	projection.pixel_x = projection_pixel_x_offset
	projection.pixel_y = projection_pixel_y_offset
	switch(dir)
		if(NORTH)
			projection.pixel_y += 64
			projection.pixel_x -= 352
		if(SOUTH)
			projection.pixel_y -= 224
			projection.pixel_x -= 352
	. += projection

/obj/effect/projector/skyscraper
	anchored = TRUE
	color = null
	projection_icon = 'modular_bluemoon/icons/projection/skyscraper_width.dmi'
	projection_icon_state = "window"
	projection_state = null

/obj/effect/projector/skyscraper/height
	projection_icon = 'modular_bluemoon/icons/projection/skyscraper_height.dmi'

/obj/effect/projector/pomoyka
	anchored = TRUE
	color = null
	projection_icon = 'modular_bluemoon/icons/projection/pomoyka.dmi'
	projection_icon_state = "pomoyka"
	projection_state = null
	projection_plane = PROJECTION_PLANE

/obj/effect/projector/pomoyka/rain
	projection_icon = 'modular_bluemoon/icons/projection/pomoyka_rain.dmi'
	projection_icon_state = "rain"
	alpha = 100
	projection_plane = AREA_PLANE

/area/hilbertshotel
	var/list/projectors = list()

/obj/effect/projector/proc/on_mob_login(mob/viewer, client/recipient)
	SIGNAL_HANDLER
	if(!recipient || !projection)
		return
	recipient.images |= projection
	if(PLANE_TO_TRUE(projection.plane) == PROJECTION_PLANE)
		viewer.set_projection_mask_source(src, TRUE)

/obj/effect/projector/proc/on_mob_logout(mob/viewer, client/recipient)
	SIGNAL_HANDLER
	recipient?.images -= projection
	if(viewer.projection_mask_sources)
		viewer.set_projection_mask_source(src, FALSE)

/obj/effect/projector/proc/AddProjection(mob/viewer)
	if(viewer in viewers)
		return
	if(!projection)
		update_icon(UPDATE_OVERLAYS)
	viewers += viewer
	RegisterSignal(viewer, COMSIG_MOB_CLIENT_LOGIN, PROC_REF(on_mob_login))
	RegisterSignal(viewer, COMSIG_MOB_CLIENT_LOGOUT, PROC_REF(on_mob_logout))
	RegisterSignal(viewer, COMSIG_PARENT_QDELETING, PROC_REF(RemoveProjection))
	on_mob_login(viewer, GET_CLIENT(viewer))

/obj/effect/projector/proc/RemoveProjection(mob/viewer)
	SIGNAL_HANDLER
	if(!(viewer in viewers))
		return
	viewers -= viewer
	UnregisterSignal(viewer, list(COMSIG_MOB_CLIENT_LOGIN, COMSIG_MOB_CLIENT_LOGOUT, COMSIG_PARENT_QDELETING))
	on_mob_logout(viewer, GET_CLIENT(viewer))

/obj/effect/projector/proc/UpdateProjection()
	update_icon(UPDATE_OVERLAYS)

/obj/effect/projector/proc/leave_area()
	for(var/mob/viewer as anything in viewers)
		RemoveProjection(viewer)
	if(own_area)
		own_area.projectors -= src
		own_area = null

/obj/effect/projector/Destroy()
	leave_area()
	viewers = null
	projection = null
	return ..()

/obj/effect/projector/forceMove(atom/destination)
	. = ..()
	var/area/hilbertshotel/current_area = get_area(src)
	if(current_area == own_area)
		return

	leave_area()
	if(istype(current_area))
		own_area = current_area
		current_area.projectors += src
		return

	if(current_area?.type in valid_area)
		return
	// Значит мы не в допустимой для проектора зоне, **ВЗРЫВ**
	qdel(src)

/area/hilbertshotel/Entered(mob/living/L, atom/OldLoc)
	. = ..()
	if(projectors && projectors.len && istype(L))
		if(!L.mind)
			return
		for(var/obj/effect/projector/projector as anything in projectors)
			projector.AddProjection(L)
	//дает игроку эмбиент от шаблона hotel_room_templates.dm
	if(istype(L) && L.client && L.client.prefs.toggles & SOUND_AMBIENCE)
		for(var/list/track as anything in hotel_ambience_tracks)
			SEND_SOUND(L, sound(track["file"], repeat = TRUE, volume = track["volume"], channel = track["channel"]))


/area/hilbertshotel/Exited(mob/living/L)
	. = ..()
	if(istype(L))
		for(var/obj/effect/projector/projector as anything in projectors)
			projector.RemoveProjection(L)
		if(!L.mind)
			return
		L.client?.stop_ambience_channels()
		for(var/list/track as anything in hotel_ambience_tracks) // гасит канал эмбиента
			SEND_SOUND(L, sound(null, channel = track["channel"]))

// Indestructible away mission ladders which link based on a mapped ID and height value rather than X/Y/Z.
/obj/hotel_things/train/fake_door
	name = "door"
	desc = "Очень прочная металлическая лестница."
	icon = 'modular_bluemoon/icons/obj/aesthetics/airlock/airlocks/hatch/centcom.dmi'
	icon_state = "fake_on"
	resistance_flags = INDESTRUCTIBLE
	anchored = TRUE
	var/teleport_x = 0
	var/teleport_y = 0

/obj/hotel_things/train/fake_door/proc/travel(mob/user, is_ghost)
	var/turf/T = locate(src.x + teleport_x, src.y + teleport_y, src.z)
	if(!istype(T))
		return
	if(!is_ghost)
		user.visible_message("[user] goes through the [src].","<span class='notice'>You coming through the [src].</span>")
	var/atom/movable/AM
	if(user.pulling)
		AM = user.pulling
		AM.forceMove(T)
	if(user.buckled && !user.buckled.anchored)
		var/atom/movable/seating = user.buckled
		seating.forceMove(T)
		user.forceMove(T)
		seating.buckle_mob(user, TRUE, TRUE)
	else
		user.forceMove(T)
	if(AM)
		user.start_pulling(AM)

/obj/hotel_things/train/fake_door/proc/use(mob/user, is_ghost=FALSE)
	if(!is_ghost && !in_range(src, user))
		return

	travel(user, is_ghost)

/obj/hotel_things/train/fake_door/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	use(user)

/obj/hotel_things/train/fake_door/attack_paw(mob/user)
	return use(user)

/obj/hotel_things/train/fake_door/attackby(obj/item/W, mob/user, params)
	return use(user)

/obj/hotel_things/train/fake_door/attack_robot(mob/living/silicon/robot/R)
	if(R.Adjacent(src))
		return use(R)

//ATTACK GHOST IGNORING PARENT RETURN VALUE
/obj/hotel_things/train/fake_door/attack_ghost(mob/dead/observer/user)
	use(user, TRUE)
	return ..()

/obj/structure/window/plastitanium/train_fake
	flags_1 = PREVENT_CLICK_UNDER_1 | NODECONSTRUCT_1
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	density = FALSE
	canSmoothWith = list(/obj/effect/glass_smooth, /obj/structure/window/plastitanium/train_fake)

/obj/structure/grille/indestructable/fake
	density = FALSE

/obj/structure/curtain/fake
	alpha = 128
	layer = 3.21

/obj/structure/curtain/fake/update_icon_state()
	switch(open)
		if(TRUE)
			icon_state = replacetext(initial(icon_state), "open", "closed")
		if(FALSE)
			icon_state = replacetext(initial(icon_state), "closed", "open")

/obj/effect/glass_smooth
	invisibility = 100
	icon = 'icons/turf/decals.dmi'
	icon_state = "arrows_red"

/obj/hotel_things/train/console
	name = "Train terminal"
	icon = 'goon/icons/obj/160x160.dmi'
	icon_state = "shuttlecock_syndie"
	layer = 5
	plane = 12
	color = "#777777"
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	flags_1 = NODECONSTRUCT_1
	anchored = TRUE
	var/list/valid_area = list(/area/hilbertshotelstorage)	// зона в которой мы не работает, но и не удаляемся
	var/moving = FALSE
	var/cooldown = 5 MINUTES
	var/cooldown_timer
	var/next_sound

/// Консоль встаёт в SSobj через START_PROCESSING и снимается оттуда только тумблером
/// change_moving(). Свой forceMove при выезде из допустимой зоны делает qdel(src) прямо
/// на ходу движения - подсистема при этом продолжает держать ссылку, и консоль оставалась
/// незакрытым hard delete (прод-раунд 9830).
/obj/hotel_things/train/console/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/hotel_things/train/console/proc/use(mob/user)
	if(!in_range(src, user))
		return
	if(cooldown_timer && world.time < cooldown_timer + cooldown)
		to_chat(user, "<span class='notice'>[src] сейчас перезаряжается, ожидайте.</span>")
		return

	cooldown_timer = world.time
	change_moving(user)

/obj/hotel_things/train/console/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	use(user)

/obj/hotel_things/train/console/attack_paw(mob/user)
	return use(user)

/obj/hotel_things/train/console/attackby(obj/item/W, mob/user, params)
	return use(user)

/obj/hotel_things/train/console/attack_robot(mob/living/silicon/robot/R)
	if(R.Adjacent(src))
		return use(R)

/obj/hotel_things/train/console/proc/change_moving(mob/user)
	var/area/hilbertshotel/HILBERT = get_area(src)
	if(!istype(HILBERT))
		return
	moving = !moving
	for(var/obj/effect/projector/projector in HILBERT.projectors)
		projector.projection_state = moving ? "moving" : "stand"
		projector.UpdateProjection()
	if(moving)
		START_PROCESSING(SSobj, src)
	else
		STOP_PROCESSING(SSobj, src)
		var/area/hilbertshotel/current_area = get_area(src)
		if(!istype(current_area))
			return PROCESS_KILL
		for(var/mob/M in GLOB.player_list)
			if(!M.client)
				continue
			var/area/hilbertshotel/M_area = get_area(M)
			if(!istype(M_area))
				continue
			if(M_area.roomnumber != current_area.roomnumber)
				continue
			M.client?.stop_ambience_channels()

/obj/hotel_things/train/console/forceMove(atom/destination)
	. = ..()
	var/area/hilbertshotel/current_area = get_area(src)
	if(istype(current_area))
		if(moving)
			START_PROCESSING(SSobj, src)
			return

	// istype выше мог не пройти, и тогда current_area здесь null - разыменование типа
	// уронило бы forceMove ещё до проверки зоны.
	if(current_area && (current_area.type in valid_area))
		if(moving)
			STOP_PROCESSING(SSobj, src)
			return

	// Значит мы не в допустимой зоне **ВЗРЫВ**
	qdel(src)

/obj/hotel_things/train/console/process(delta_time)
	if(next_sound > world.time)
		return
	next_sound = world.time + 1 MINUTES + 16 SECONDS
	var/area/hilbertshotel/current_area = get_area(src)
	if(!istype(current_area))
		return PROCESS_KILL
	for(var/mob/M in GLOB.player_list)
		if(!M.client)
			continue
		var/area/hilbertshotel/M_area = get_area(M)
		if(!istype(M_area))
			continue
		if(M_area.roomnumber != current_area.roomnumber)
			continue
		SEND_SOUND(M, sound('modular_bluemoon/sound/ambience/train.ogg', volume = 30, channel = CHANNEL_AMBIENCE))

/obj/effect/light_emitter/train
	set_luminosity = 2
	set_cap = 1
	light_color = COLOR_BLUE
