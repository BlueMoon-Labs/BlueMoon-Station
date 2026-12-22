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

// Только разница видимости между шагами. Сама карта и её объекты сюда не попадают.
/atom/movable/screen/plane_master/rendering_plate/visibility_transition
	name = "visibility transition"
	plane = VISIBILITY_TRANSITION_PLANE
	render_target = VISIBILITY_TRANSITION_TARGET
	offsetting_flags = BLOCKS_PLANE_OFFSETTING
	appearance_flags = PLANE_MASTER | NO_CLIENT_COLOR
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

// Источники храним у зрителя, чтобы замена HUD не теряла уже показанные проекции.
/mob/var/tmp/list/projection_mask_sources

/mob/proc/set_projection_mask_source(atom/source, enabled)
	var/was_active = !!LAZYLEN(projection_mask_sources)
	if(enabled)
		LAZYOR(projection_mask_sources, REF(source))
	else
		LAZYREMOVE(projection_mask_sources, REF(source))
	if(was_active == !!LAZYLEN(projection_mask_sources))
		return
	var/atom/movable/screen/plane_master/rendering_plate/visibility/visibility = hud_used?.get_plane_master(BLACKNESS_PLANE)
	visibility?.set_projection_mask(enabled)

// BYOND рисует скрытые тайлы с SEE_BLACKNESS на нулевой плоскости независимо от этажа.
/atom/movable/screen/plane_master/rendering_plate/visibility
	name = "blackness plane master"
	plane = BLACKNESS_PLANE
	render_target = BLACKNESS_PLANE_RENDER_TARGET
	offsetting_flags = BLOCKS_PLANE_OFFSETTING
	appearance_flags = PLANE_MASTER | NO_CLIENT_COLOR
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/fade_level = 0
	var/transition_level = 0
	var/list/step_masks
	var/list/last_visible
	var/turf/last_origin
	var/last_view
	var/last_step_time
	var/view_radius_x
	var/view_radius_y
	var/list/last_cell_revisions
	var/last_sight
	var/last_dark_range
	var/last_see_invisible
	var/last_see_infrared
	var/use_projection_mask = FALSE

/atom/movable/screen/plane_master/rendering_plate/visibility/backdrop(mob/mymob)
	if(!home?.use_render_plates || !isliving(mymob))
		return
	var/datum/preferences/prefs = viewer_prefs(mymob)
	var/level = prefs?.visibility_fade || 0
	var/transition = prefs?.visibility_transition || 0
	if(!level && !transition)
		if(fade_level || transition_level)
			detach_viewer(mymob)
			fade_level = 0
			transition_level = 0
			remove_filter(list("visibility_blur", "visibility_alpha"))
			sync_to_viewer(home.active_offset)
		return

	RegisterSignal(mymob, COMSIG_MOB_UPDATE_SIGHT, PROC_REF(sync_blackness), override = TRUE)
	RegisterSignal(mymob, COMSIG_MOB_CLIENT_LOGOUT, PROC_REF(detach_viewer), override = TRUE)
	if(transition)
		RegisterSignal(mymob, COMSIG_MOB_CLIENT_MOVE, PROC_REF(on_step), override = TRUE)
		RegisterSignal(mymob, COMSIG_MOB_BUCKLED_MOVED, PROC_REF(on_ride), override = TRUE)
		RegisterSignal(mymob, COMSIG_MOB_CLIENT_CHANGE_VIEW, PROC_REF(clear_transition), override = TRUE)
	else if(transition_level)
		stop_transition(mymob)
	sync_blackness(mymob)
	if(fade_level == level && transition_level == transition)
		set_projection_mask(!!LAZYLEN(mymob.projection_mask_sources))
		return
	use_projection_mask = !!LAZYLEN(mymob.projection_mask_sources)
	fade_level = level
	transition_level = transition
	// Без анимации оставляем прежнюю обработку прямо на плоскости BYOND.
	if(transition_level)
		remove_filter(list("visibility_blur", "visibility_alpha"))
	else
		add_filter("visibility_blur", 0, gauss_blur_filter(level * VISIBILITY_FADE_RADIUS_STEP))
		add_filter("visibility_alpha", 1, color_matrix_filter(shadow_gain()))
	if(length(relays))
		var/atom/movable/screen/render_plane_relay/current = relays[1]
		apply_shadow_filters(current)
	sync_to_viewer(home.active_offset)

// На прямой границе после размытия альфа около 0,5.
/atom/movable/screen/plane_master/rendering_plate/visibility/proc/shadow_gain()
	var/gain = 2 + fade_level * 0.5
	return list(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,gain, 0,0,0,0)

/atom/movable/screen/plane_master/rendering_plate/visibility/proc/set_projection_mask(enabled)
	if(use_projection_mask == enabled)
		return
	use_projection_mask = enabled
	if(length(relays))
		apply_shadow_filters(relays[1])

// Маску применяем последней, иначе visibility_cover снова закроет проекцию.
/atom/movable/screen/plane_master/rendering_plate/visibility/proc/apply_shadow_filters(atom/movable/screen/render_plane_relay/shadow)
	var/projection_mask
	if(use_projection_mask)
		projection_mask = filter(type = "alpha", name = "visibility_projection", render_source = OFFSET_RENDER_TARGET(PROJECTION_RENDER_TARGET, PLANE_TO_OFFSET(shadow.plane)), flags = MASK_INVERSE)
	if(!transition_level)
		shadow.filters = projection_mask ? list(projection_mask) : null
		return
	// Чёрный возвращает тень на открывшиеся тайлы, белый вычитает её на закрывшихся.
	// По мере исчезновения маски результат A - R сходится к текущей черноте BYOND.
	var/list/effects = list(
		filter(type = "layer", name = "visibility_step", render_source = OFFSET_RENDER_TARGET(VISIBILITY_TRANSITION_TARGET, 0), blend_mode = BLEND_OVERLAY),
		filter(type = "color", color = list(0,0,0,-1, 0,0,0,0, 0,0,0,0, 0,0,0,1, 0,0,0,0)),
	)
	if(fade_level)
		effects += filter(type = "blur", name = "visibility_blur", size = fade_level * VISIBILITY_FADE_RADIUS_STEP)
		effects += filter(type = "color", color = shadow_gain())
	effects += filter(type = "layer", name = "visibility_cover", render_source = render_target, color = COLOR_BLACK, blend_mode = BLEND_OVERLAY)
	if(projection_mask)
		effects += projection_mask
	shadow.filters = effects

// Ограничиваем стоимость зума и размер общего кэша смещений. Обычный обзор меньше.
#define VISIBILITY_MASK_RADIUS 15
#define VISIBILITY_MASK_WIDTH (2 * VISIBILITY_MASK_RADIUS + 1)
#define VISIBILITY_MASK_CACHE_TIME (0.5 SECONDS)

// Тайлы одного шага затухают вместе. Знак начальной альфы задаёт открытие (+) или закрытие (-).
/image/visibility_step
	plane = VISIBILITY_TRANSITION_PLANE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	appearance_flags = NO_CLIENT_COLOR | KEEP_TOGETHER
	var/list/tiles
	var/started
	var/duration

/atom/movable/screen/plane_master/rendering_plate/visibility/proc/visible_tiles(mob/viewer, turf/origin, view_size)
	// Для прежней позиции нужен глаз с теми же параметрами. Общий GLOB.dview_mob
	// всегда видит в темноте, поэтому его состояние здесь не меняем.
	var/mob/eye = viewer
	if(origin != viewer.loc)
		var/static/mob/dview/previous_eye = new
		previous_eye.sight = viewer.sight
		previous_eye.see_in_dark = viewer.see_in_dark
		previous_eye.see_invisible = viewer.see_invisible
		previous_eye.see_infrared = viewer.see_infrared
		previous_eye.loc = origin
		eye = previous_eye
	var/list/tiles = list()
	for(var/turf/tile in view(view_size, eye))
		tiles[tile] = TRUE
	if(eye != viewer)
		eye.loc = null
	return tiles

/atom/movable/screen/plane_master/rendering_plate/visibility/proc/same_vision(mob/viewer)
	return last_sight == viewer.sight && last_dark_range == viewer.see_in_dark \
		&& last_see_invisible == viewer.see_invisible && last_see_infrared == viewer.see_infrared

/atom/movable/screen/plane_master/rendering_plate/visibility/proc/can_reuse_tiles(mob/viewer, turf/old_loc)
	if(!last_visible || last_origin != old_loc || world.time - last_step_time > VISIBILITY_MASK_CACHE_TIME || !same_vision(viewer))
		return FALSE
	// При отсутствии сетки безопаснее пересчитать обе позиции.
	if(!length(last_cell_revisions))
		return FALSE
	for(var/datum/spatial_grid_cell/cell as anything in last_cell_revisions)
		if(cell.visibility_revision != last_cell_revisions[cell])
			return FALSE
	return TRUE

// При обычном шаге меняется только одна ось. Пока оба края остаются в тех же
// ячейках, проверенный список версий можно оставить и для следующего шага.
/atom/movable/screen/plane_master/rendering_plate/visibility/proc/same_grid_window(turf/origin)
	if(origin.x != last_origin.x)
		if(GET_SPATIAL_INDEX(origin.x - view_radius_x) != GET_SPATIAL_INDEX(last_origin.x - view_radius_x) \
			|| GET_SPATIAL_INDEX(origin.x + view_radius_x) != GET_SPATIAL_INDEX(last_origin.x + view_radius_x))
			return FALSE
	if(origin.y != last_origin.y)
		if(GET_SPATIAL_INDEX(origin.y - view_radius_y) != GET_SPATIAL_INDEX(last_origin.y - view_radius_y) \
			|| GET_SPATIAL_INDEX(origin.y + view_radius_y) != GET_SPATIAL_INDEX(last_origin.y + view_radius_y))
			return FALSE
	return TRUE

// Сигнал клиента приходит один раз и для диагонали. Не обходим карту на тиках без шага.
/atom/movable/screen/plane_master/rendering_plate/visibility/proc/on_step(mob/viewer, client/player, direction, destination, atom/old_loc)
	SIGNAL_HANDLER
	if(!viewer.buckled)
		update_transition(viewer, old_loc)

/atom/movable/screen/plane_master/rendering_plate/visibility/proc/on_ride(mob/viewer, atom/old_loc)
	SIGNAL_HANDLER
	update_transition(viewer, old_loc)

/atom/movable/screen/plane_master/rendering_plate/visibility/proc/update_transition(mob/viewer, atom/old_loc)
	var/client/player = viewer.client
	if(!transition_level || !(viewer.sight & SEE_BLACKNESS) || viewer.loc == old_loc || viewer.stat == DEAD || (player?.eye && player.eye != viewer))
		return
	if(!isturf(old_loc) || !isturf(viewer.loc) || old_loc.z != viewer.z || get_dist(old_loc, viewer) != 1)
		clear_transition(viewer)
		return
	var/datum/client_interface/viewer_client = GET_CLIENT(viewer)
	if(!viewer_client)
		return
	var/view_size = viewer_client.view
	if(last_origin && (last_origin != old_loc || last_view != view_size))
		clear_transition(viewer)
	if(last_view != view_size)
		var/list/size = getviewsize(view_size)
		view_radius_x = round(size[1] / 2)
		view_radius_y = round(size[2] / 2)
		last_view = view_size
	if(view_radius_x > VISIBILITY_MASK_RADIUS || view_radius_y > VISIBILITY_MASK_RADIUS)
		return

	var/turf/origin = viewer.loc
	var/list/previous = last_visible
	var/reuse = can_reuse_tiles(viewer, old_loc)
	if(!reuse)
		previous = visible_tiles(viewer, old_loc, view_size)
		last_sight = viewer.sight
		last_dark_range = viewer.see_in_dark
		last_see_invisible = viewer.see_invisible
		last_see_infrared = viewer.see_infrared
	if(!reuse || !same_grid_window(origin))
		last_cell_revisions = SSspatial_grid.get_cells_in_bounds(origin, view_radius_x, view_radius_y)
		for(var/datum/spatial_grid_cell/cell as anything in last_cell_revisions)
			last_cell_revisions[cell] = cell.visibility_revision
	last_visible = visible_tiles(viewer, origin, view_size)
	last_origin = origin
	last_step_time = world.time
	SSspatial_grid.visibility_cache_until = world.time + VISIBILITY_MASK_CACHE_TIME

	update_masks(player, origin, old_loc, previous)

/atom/movable/screen/plane_master/rendering_plate/visibility/proc/update_masks(client/player, turf/origin, turf/old_loc, list/previous)
	var/list/next_tiles
	for(var/turf/tile as anything in (previous ^ last_visible))
		// Вход и выход из прямоугольника экрана сами по себе не меняют линию обзора.
		if(abs(tile.x - origin.x) > view_radius_x || abs(tile.y - origin.y) > view_radius_y || abs(tile.x - old_loc.x) > view_radius_x || abs(tile.y - old_loc.y) > view_radius_y)
			continue
		LAZYSET(next_tiles, tile, last_visible[tile] ? 255 : -255)

	// Пересчёт обзора после открытия двери отменяет только те участки, где видимость изменилась.
	var/duration = transition_level * VISIBILITY_TRANSITION_STEP
	var/image/visibility_step/available
	for(var/image/visibility_step/mask as anything in step_masks)
		if(!mask.tiles || world.time >= mask.started + mask.duration)
			mask.tiles = null
			available = mask
			continue
		var/remaining = 1 - (world.time - mask.started) / mask.duration
		var/combine = next_tiles && mask.started == world.time && mask.duration == duration
		var/old_count = length(mask.tiles)
		for(var/turf/tile as anything in mask.tiles)
			var/strength = mask.tiles[tile]
			if(abs(tile.x - origin.x) > view_radius_x || abs(tile.y - origin.y) > view_radius_y || (strength > 0) != !!previous[tile])
				mask.tiles -= tile
				continue
			if(next_tiles && next_tiles[tile])
				// При развороте знак меняется. Дополнение до 255 сохраняет текущую тень.
				next_tiles[tile] += round(strength * remaining, 1)
				if(!next_tiles[tile])
					next_tiles -= tile
				mask.tiles -= tile
				continue
			if(combine)
				next_tiles[tile] = strength
		if(combine || !length(mask.tiles))
			mask.tiles = null
			mask.overlays = null
			available = mask
		else if(old_count != length(mask.tiles) || !last_visible[mask.loc])
			mask.rebuild(origin)
	if(!length(next_tiles))
		return

	// Переиспользуем закончившиеся маски. На каждый момент начала нужна одна анимация клиента.
	if(!available)
		available = new
		LAZYADD(step_masks, available)
		if(player)
			player.images += available
	available.tiles = next_tiles
	available.started = world.time
	available.duration = duration
	available.rebuild(origin)
	animate(available, alpha = 255, time = 0, flags = ANIMATION_END_NOW)
	animate(alpha = 0, time = duration, easing = LINEAR_EASING)

/image/visibility_step/proc/rebuild(turf/origin)
	// Палитры общие. В маску игрока кладём снимок с его текущей прозрачностью.
	var/static/list/opening[VISIBILITY_MASK_WIDTH * VISIBILITY_MASK_WIDTH]
	var/static/list/closing[VISIBILITY_MASK_WIDTH * VISIBILITY_MASK_WIDTH]
	var/list/changes = list()
	for(var/turf/tile as anything in tiles)
		var/dx = tile.x - origin.x
		var/dy = tile.y - origin.y
		var/index = (dy + VISIBILITY_MASK_RADIUS) * VISIBILITY_MASK_WIDTH + dx + VISIBILITY_MASK_RADIUS + 1
		var/strength = tiles[tile]
		var/list/palette = strength > 0 ? opening : closing
		var/mutable_appearance/patch = palette[index]
		if(!patch)
			patch = mutable_appearance('icons/effects/alphacolors.dmi', "", color = strength > 0 ? COLOR_BLACK : COLOR_WHITE, pixel_x = dx * PIXELS, pixel_y = dy * PIXELS)
			palette[index] = patch
		patch.alpha = abs(strength)
		changes += patch.appearance

	// Привязка к турфу сохраняет положение маски при скольжении камеры.
	loc = origin
	overlays = changes

#undef VISIBILITY_MASK_RADIUS
#undef VISIBILITY_MASK_WIDTH
#undef VISIBILITY_MASK_CACHE_TIME

/atom/movable/screen/plane_master/rendering_plate/visibility/proc/clear_transition(mob/viewer)
	SIGNAL_HANDLER
	last_visible = null
	last_origin = null
	last_cell_revisions = null
	if(step_masks && viewer?.client)
		viewer.client.images -= step_masks
	QDEL_LIST(step_masks)
	step_masks = null

/atom/movable/screen/plane_master/rendering_plate/visibility/proc/stop_transition(mob/viewer)
	UnregisterSignal(viewer, list(COMSIG_MOB_CLIENT_MOVE, COMSIG_MOB_BUCKLED_MOVED, COMSIG_MOB_CLIENT_CHANGE_VIEW))
	clear_transition(viewer)

/atom/movable/screen/plane_master/rendering_plate/visibility/Destroy()
	clear_transition(home?.our_hud?.mymob)
	return ..()

/atom/movable/screen/plane_master/rendering_plate/visibility/proc/sync_blackness(mob/viewer)
	SIGNAL_HANDLER
	// Зрение сквозь стены, слепота и удалённые камеры управляют видимостью сами.
	if(viewer.stat == DEAD || (viewer.sight & (BLACKNESS_CUTTING | BLIND | SEE_PIXELS)) || (viewer.client?.eye && viewer.client.eye != viewer))
		viewer.sight &= ~SEE_BLACKNESS
		clear_transition(viewer)
		return
	viewer.sight |= SEE_BLACKNESS
	if(last_visible && !same_vision(viewer))
		clear_transition(viewer)

/atom/movable/screen/plane_master/rendering_plate/visibility/proc/detach_viewer(mob/viewer)
	SIGNAL_HANDLER
	UnregisterSignal(viewer, list(COMSIG_MOB_UPDATE_SIGHT, COMSIG_MOB_CLIENT_LOGOUT))
	stop_transition(viewer)
	set_projection_mask(FALSE)
	viewer.sight &= ~SEE_BLACKNESS

/atom/movable/screen/plane_master/rendering_plate/visibility/hide_from(mob/oldmob)
	if((fade_level || transition_level) && oldmob)
		detach_viewer(oldmob)
	return ..()

/atom/movable/screen/plane_master/rendering_plate/visibility/sync_to_viewer(viewer_offset)
	. = ..()
	var/world_plane = GET_NEW_PLANE(RENDER_PLANE_GAME_WORLD, viewer_offset)
	if(length(relays))
		var/atom/movable/screen/render_plane_relay/current = relays[1]
		if((fade_level || transition_level) && current.plane == world_plane)
			return
		remove_relay_from(current.plane)
	if(fade_level || transition_level)
		// После бликов ламп, до реплик рунчата.
		relay_layer_bias = GET_NEW_PLANE(LIGHTING_LAMPS_GLARE, viewer_offset) - plane + 0.25
		add_relay_to(world_plane, BLEND_OVERLAY)
		apply_shadow_filters(get_relay_to(world_plane))
