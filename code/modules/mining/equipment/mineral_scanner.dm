/**********************Mining Scanners**********************/
/obj/item/mining_scanner
	desc = "Сканер, проверяющий окружающую породу на наличие полезных минералов; его также можно использовать для остановки детонации гибтонита."
	name = "manual mining scanner"
	icon = 'icons/obj/device.dmi'
	icon_state = "miningmanual"
	item_state = "analyzer"
	lefthand_file = 'icons/mob/inhands/equipment/tools_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/tools_righthand.dmi'
	w_class = WEIGHT_CLASS_SMALL
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BELT
	var/cooldown = 35
	var/current_cooldown = 0
	var/range = 7

/obj/item/mining_scanner/attack_self(mob/user)
	if(!user.client)
		return
	if(current_cooldown <= world.time)
		current_cooldown = world.time + cooldown
		mineral_scan_pulse(get_turf(user), range, user)

//Debug item to identify all ore spread quickly
/obj/item/mining_scanner/admin

/obj/item/mining_scanner/admin/attack_self(mob/user)
	for(var/turf/closed/mineral/M in world)
		if(M.scan_state)
			M.icon_state = M.scan_state
	qdel(src)

/obj/item/t_scanner/adv_mining_scanner
	desc = "Сканер, который автоматически проверяет окружающую породу на наличие полезных минералов; его также можно использовать для остановки детонации гибтонита. У этой модели увеличен радиус действия."
	name = "advanced automatic mining scanner"
	icon_state = "adv_mining0"
	item_state = "analyzer"
	lefthand_file = 'icons/mob/inhands/equipment/tools_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/tools_righthand.dmi'
	w_class = WEIGHT_CLASS_SMALL
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BELT
	var/cooldown = 35
	var/current_cooldown = 0
	var/range = 7

/obj/item/t_scanner/adv_mining_scanner/lesser
	name = "automatic mining scanner"
	desc = "Сканер, который автоматически проверяет окружающую породу на наличие полезных минералов; его также можно использовать для остановки детонации гибтонита."
	icon_state = "mining0"
	range = 4
	cooldown = 50

/obj/item/t_scanner/adv_mining_scanner/scan()
	if(current_cooldown <= world.time)
		current_cooldown = world.time + cooldown
		var/mob/holder = src
		while(holder && !ismob(holder))
			holder = holder.loc
		mineral_scan_pulse(get_turf(src), range, holder)

/proc/mineral_scan_pulse(turf/T, range = world.view, mob/scanner_user = null)
	var/list/minerals = list()
	for(var/turf/closed/mineral/M in range(range, T))
		if(M.scan_state)
			minerals += M
	if(!length(minerals))
		return

	// Определяем наблюдателей один раз на импульс. Владелец может находиться внутри техники.
	var/list/anchors = list()
	if(isliving(scanner_user) && GET_CLIENT(scanner_user) && can_see_buried_ore(scanner_user))
		anchors[GET_CLIENT(scanner_user)] = get_turf(scanner_user)
	for(var/mob/living/viewer in range(range, T))
		var/client/recipient = GET_CLIENT(viewer)
		if(recipient && viewer != scanner_user && can_see_buried_ore(viewer))
			anchors[recipient] = get_turf(viewer)

	for(var/turf/closed/mineral/M as anything in minerals)
		var/obj/effect/temp_visual/mining_overlay/old_overlay = locate(/obj/effect/temp_visual/mining_overlay) in M
		if(old_overlay)
			qdel(old_overlay)
		var/obj/effect/temp_visual/mining_overlay/overlay = new(M)
		overlay.icon_state = M.scan_state
		for(var/client/recipient as anything in anchors)
			overlay.show_buried_ore(recipient, anchors[recipient])

/proc/can_see_buried_ore(mob/living/viewer)
	if(!viewer)
		return FALSE
	if(viewer.sight & SEE_TURFS)
		return TRUE
	if(HAS_TRAIT(viewer, TRAIT_MESON_VISION))
		return TRUE
	if(iscarbon(viewer))
		var/mob/living/carbon/C = viewer
		if(istype(C.glasses, /obj/item/clothing/glasses/material/mining))
			return TRUE
	return FALSE

/obj/effect/temp_visual/mining_overlay
	plane = HIGH_GAME_PLANE
	layer = FLASH_LAYER
	icon = 'icons/effects/ore_visuals.dmi'
	appearance_flags = 0 //to avoid having TILE_BOUND in the flags, so that the 480x480 icon states let you see it no matter where you are
	duration = 35
	pixel_x = -224
	pixel_y = -224
	/// weakref клиента -> его картинка руды
	var/list/buried_ore_images

/obj/effect/temp_visual/mining_overlay/Initialize(mapload)
	. = ..()
	animate(src, alpha = 0, time = duration, easing = EASE_IN)

/obj/effect/temp_visual/mining_overlay/Destroy()
	for(var/datum/weakref/client_ref as anything in buried_ore_images)
		var/client/C = client_ref.resolve()
		C?.images -= buried_ore_images[client_ref]
	buried_ore_images = null
	return ..()

// BYOND может не отрисовать image на скрытой скале. Привязываем метку к тайлу
// под наблюдателем в момент импульса, чтобы она оставалась на жиле при движении.
/obj/effect/temp_visual/mining_overlay/proc/show_buried_ore(client/recipient, turf/anchor)
	if(!anchor || anchor.z != z)
		return
	var/image/marker = image(icon, anchor, icon_state, layer)
	marker.pixel_x = pixel_x + (x - anchor.x) * world.icon_size
	marker.pixel_y = pixel_y + (y - anchor.y) * world.icon_size
	marker.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM
	marker.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	marker.plane = plane
	recipient.images += marker
	var/datum/weakref/client_ref = WEAKREF(recipient)
	LAZYSET(buried_ore_images, client_ref, marker)
	animate(marker, alpha = 0, time = duration, easing = EASE_IN)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(remove_image_from_client), marker, client_ref), duration, TIMER_CLIENT_TIME)
