/// Плита - plane master, принимающий картинку других плоскостей через реле: так этаж и его свет сходятся внутри плиты.

/// Экранный объект, а не голое движимое: client.register_map_obj() читает assigned_map, которого у /atom/movable нет.
/atom/movable/screen/render_plane_relay
	screen_loc = "CENTER"
	layer = -1
	plane = 0
	vis_flags = NONE
	appearance_flags = PASS_MOUSE | NO_CLIENT_COLOR | KEEP_TOGETHER
	//Реле принадлежат мастеру, а не карте: clear_map() их удалять не должен.
	del_on_map_removal = FALSE

/atom/movable/screen/plane_master/rendering_plate
	name = "rendering plate"
	multiz_scaled = FALSE
	appearance_flags = PLANE_MASTER

/atom/movable/screen/plane_master/rendering_plate/transparent
	name = "transparent plate"
	plane = RENDER_PLANE_TRANSPARENT
	//Приехавшая снизу картинка - содержимое мира нашего этажа: вне плиты её закроет наша же темнота.
	render_relay_planes = list(RENDER_PLANE_GAME_WORLD)
	color = list(0.9,0,0,0, 0,0.9,0,0, 0,0,0.9,0, 0,0,0,1, 0,0,0,0)

/atom/movable/screen/plane_master/rendering_plate/game_world
	name = "game world plate"
	plane = RENDER_PLANE_GAME_WORLD
	blend_mode = BLEND_OVERLAY
	render_relay_planes = list(RENDER_PLANE_MASTER)
	wants_world_distortion = TRUE

/atom/movable/screen/plane_master/rendering_plate/master
	name = "master plate"
	plane = RENDER_PLANE_MASTER
	render_relay_planes = list()

/atom/movable/screen/plane_master/rendering_plate/master/Initialize(mapload, datum/hud/hud_owner, datum/plane_master_group/home, offset = 0)
	. = ..()
	sync_to_viewer(0)

/// Плита либо рисуется игроку, либо уезжает наверх, но не одновременно. Смещение растёт вниз, поэтому этаж выше - это offset - 1.
/atom/movable/screen/plane_master/rendering_plate/master/sync_to_viewer(viewer_offset)
	. = ..()
	var/upward_plane = offset ? GET_NEW_PLANE(RENDER_PLANE_TRANSPARENT, offset - 1) : null
	if(offset == viewer_offset)
		if(upward_plane)
			remove_relay_from(upward_plane)
		add_relay_to(RENDER_PLANE_SCREEN)
		return
	remove_relay_from(RENDER_PLANE_SCREEN)
	if(upward_plane)
		add_relay_to(upward_plane)

/atom/movable/screen/plane_master/rendering_plate/screen
	name = "screen plate"
	plane = RENDER_PLANE_SCREEN
	offsetting_flags = BLOCKS_PLANE_OFFSETTING
	render_relay_planes = list()

// BYOND рисует скрытые тайлы с SEE_BLACKNESS на нулевой плоскости независимо от этажа.
/atom/movable/screen/plane_master/rendering_plate/visibility
	name = "blackness plane master"
	plane = BLACKNESS_PLANE
	render_target = BLACKNESS_PLANE_RENDER_TARGET
	offsetting_flags = BLOCKS_PLANE_OFFSETTING
	appearance_flags = PLANE_MASTER | NO_CLIENT_COLOR
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/fade_level = 0

/atom/movable/screen/plane_master/rendering_plate/visibility/backdrop(mob/mymob)
	if(!home?.use_render_plates || !isliving(mymob))
		return
	var/datum/preferences/prefs = viewer_prefs(mymob)
	var/level = prefs?.visibility_fade || 0
	if(!level)
		if(fade_level)
			detach_viewer(mymob)
			fade_level = 0
			remove_filter(list("visibility_blur", "visibility_alpha"))
			sync_to_viewer(home.active_offset)
		return

	RegisterSignal(mymob, COMSIG_MOB_UPDATE_SIGHT, PROC_REF(sync_blackness), override = TRUE)
	RegisterSignal(mymob, COMSIG_MOB_CLIENT_LOGOUT, PROC_REF(detach_viewer), override = TRUE)
	sync_blackness(mymob)
	if(fade_level == level)
		return
	fade_level = level
	// Размываем саму черноту. На прямой границе альфа после размытия около 0.5,
	// поэтому усиливаем её, чтобы скрытая сторона оставалась чёрной.
	var/gain = 2 + level * 0.5
	add_filter("visibility_blur", 0, gauss_blur_filter(level * VISIBILITY_FADE_RADIUS_STEP))
	add_filter("visibility_alpha", 1, color_matrix_filter(list(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,gain, 0,0,0,0)))
	sync_to_viewer(home.active_offset)

/atom/movable/screen/plane_master/rendering_plate/visibility/proc/sync_blackness(mob/viewer)
	SIGNAL_HANDLER
	// Зрение сквозь стены, слепота и удалённые камеры управляют видимостью сами.
	if(viewer.stat == DEAD || (viewer.sight & (BLACKNESS_CUTTING | BLIND | SEE_PIXELS)) || (viewer.client?.eye && viewer.client.eye != viewer))
		viewer.sight &= ~SEE_BLACKNESS
		return
	viewer.sight |= SEE_BLACKNESS

/atom/movable/screen/plane_master/rendering_plate/visibility/proc/detach_viewer(mob/viewer)
	SIGNAL_HANDLER
	UnregisterSignal(viewer, list(COMSIG_MOB_UPDATE_SIGHT, COMSIG_MOB_CLIENT_LOGOUT))
	viewer.sight &= ~SEE_BLACKNESS

/atom/movable/screen/plane_master/rendering_plate/visibility/hide_from(mob/oldmob)
	if(fade_level && oldmob)
		detach_viewer(oldmob)
	return ..()

/atom/movable/screen/plane_master/rendering_plate/visibility/sync_to_viewer(viewer_offset)
	. = ..()
	var/world_plane = GET_NEW_PLANE(RENDER_PLANE_GAME_WORLD, viewer_offset)
	if(length(relays))
		var/atom/movable/screen/render_plane_relay/current = relays[1]
		if(fade_level && current.plane == world_plane)
			return
		remove_relay_from(current.plane)
	if(fade_level)
		// После бликов ламп, до реплик рунчата.
		relay_layer_bias = GET_NEW_PLANE(LIGHTING_LAMPS_GLARE, viewer_offset) - plane + 0.25
		add_relay_to(world_plane, BLEND_OVERLAY)
