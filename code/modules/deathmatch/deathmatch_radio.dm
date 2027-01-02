// Team callout implants for TDM.
//
// Modelled on the security hailer: one action button, one radial menu, three
// fixed phrases with the current callout zone filled in. Unlike a station
// headset the radio is issued by the lobby on a frequency unique to that match,
// so two TDM lobbies can run at once without hearing each other, and Terrorists
// can never hear Counter-Terrorists (or the other way round).
//
// The zone name comes from the area the wearer is standing in, not from a
// hardcoded list of coordinates: see the /area/deathmatch/tdm/de_dust2/* types
// in deathmatch_mapping.dm.

/datum/action/item_action/deathmatch_callout
	name = "Командная рация"
	desc = "Отправить союзникам сообщение с названием текущей зоны."
	icon_icon = 'icons/mob/actions/actions.dmi'
	button_icon_state = "dispatch"

/obj/item/implant/radio/deathmatch
	name = "TDM team radio implant"
	desc = "Внутренняя рация с тремя быстрыми сообщениями о зоне."
	actions_types = list(/datum/action/item_action/deathmatch_callout)
	/// Set by the lobby before implanting. 0 is only a safety fallback.
	var/frequency = 0
	var/callout_cooldown = 2 SECONDS
	var/last_callout = 0

/obj/item/implant/radio/deathmatch/implant(mob/living/target, mob/user, silent = FALSE)
	. = ..()
	if(!.)
		return
	if(!istype(radio))
		return
	if(frequency)
		radio.set_frequency(frequency)
	radio.freqlock = TRUE
	radio.listening = TRUE
	radio.canhear_range = 0
	radio.name = "TDM team radio"

/obj/item/implant/radio/deathmatch/ui_action_click(mob/user, action)
	report(user)

/obj/item/implant/radio/deathmatch/proc/report(mob/living/user)
	if(!istype(user) || isnull(radio))
		return FALSE
	if(world.time < last_callout + callout_cooldown)
		to_chat(user, span_warning("Рация ещё перезаряжается."))
		return FALSE

	var/zone = zone_name(user)
	var/list/options = list()
	var/image/callout_icon = image(icon = 'icons/mob/actions/actions.dmi', icon_state = "dispatch")
	options["Помогите пушить [zone]"] = callout_icon
	options["Враг на [zone]"] = callout_icon
	options["Иду на [zone]"] = callout_icon

	var/selection = show_radial_menu(user, user, options, radius = 36)
	if(!selection)
		return FALSE
	last_callout = world.time
	radio.talk_into(user, selection)
	return TRUE

/// The area's name is the callout shown in chat. replacetext() is a safety net
/// for an area named from a type path rather than one of the callout types.
/obj/item/implant/radio/deathmatch/proc/zone_name(atom/movable/user)
	var/zone = get_area_name(user)
	if(!zone)
		return "неизвестной зоне"
	return replacetext(zone, "_", " ")

/obj/item/implant/radio/deathmatch/terror
	name = "Terrorist radio implant"
	desc = "Командная рация террористов: союзники слышат только вас."

/obj/item/implant/radio/deathmatch/counter_terror
	name = "Counter-Terrorist radio implant"
	desc = "Командная рация контр-террористов: союзники слышат только вас."

#define TDM_RADAR_SCALE 3
#define TDM_RADAR_DOT_RADIUS 3
#define TDM_RADAR_MARGIN 2
#define TDM_RADAR_COLS 25
#define TDM_RADAR_ROWS 21
#define TDM_RADAR_PADDING 3
#define TDM_RADAR_CACHE_LIMIT 256
#define TDM_RADAR_CAPTION 16
#define TDM_RADAR_PING_TIME (1 SECONDS)

// Схема общая для матча. Координаты отсчитываются от границ загруженного шаблона:
// на тех же этажах ВР могут одновременно идти другие матчи.
/datum/tdm_radar
	var/list/bounds
	var/icon/background
	var/icon/dot
	var/icon/upper_dot
	var/list/contacts = list()
	var/list/sections = list()

/datum/tdm_radar/New(list/arena_bounds)
	. = ..()
	bounds = arena_bounds
	// Один пиксель на клетку. До отправки в HUD увеличиваем только вырезку вокруг игрока.
	var/width = bounds[MAP_MAXX] - bounds[MAP_MINX] + 1
	var/height = bounds[MAP_MAXY] - bounds[MAP_MINY] + 1
	background = icon('html/blank.png')
	background.Scale(width, height)
	// Верхние проходы светлее, лестницы и площадки выделены золотистым.
	for(var/level in bounds[MAP_MINZ] to bounds[MAP_MAXZ])
		var/turf/start = locate(bounds[MAP_MINX], bounds[MAP_MINY], level)
		var/turf/finish = locate(bounds[MAP_MAXX], bounds[MAP_MAXY], level)
		for(var/turf/open/floor/tile in block(start, finish))
			var/tile_color = level == bounds[MAP_MINZ] ? "#566775" : "#97acb6"
			if(istype(tile.loc, /area/deathmatch/tdm/plant_a) || istype(tile.loc, /area/deathmatch/tdm/plant_b))
				tile_color = "#b58b53"
			if((locate(/obj/structure/ladder) in tile) || (locate(/obj/structure/stairs) in tile))
				tile_color = "#ffe3a4"
			var/x = tile.x - bounds[MAP_MINX] + 1
			var/y = tile.y - bounds[MAP_MINY] + 1
			background.DrawBox(tile_color, x, y, x, y)

	// Чёрная обводка сохраняет контраст на обоих этажах. Штрих сверху обозначает второй этаж.
	dot = icon('html/blank.png')
	dot.Scale(6, 9)
	dot.DrawBox("#000000", 1, 2, 6, 5)
	dot.DrawBox("#000000", 2, 1, 5, 6)
	dot.DrawBox("#ffffff", 2, 3, 5, 4)
	dot.DrawBox("#ffffff", 3, 2, 4, 5)
	upper_dot = icon(dot)
	upper_dot.DrawBox("#000000", 1, 7, 6, 9)
	upper_dot.DrawBox("#ffffff", 2, 8, 5, 8)

/datum/tdm_radar/Destroy()
	end_round()
	bounds = null
	background = null
	sections = null
	dot = null
	upper_dot = null
	return ..()

/datum/tdm_radar/proc/map_section(map_x, map_y, cols, rows)
	var/key = "[map_x]:[map_y]:[cols]:[rows]"
	var/icon/section = sections[key]
	if(section)
		return section
	var/left = map_x - round(cols / 2) + 1
	var/bottom = map_y - round(rows / 2) + 1
	section = icon(background)
	// За краем арены Crop оставляет прозрачные поля, центр при этом не смещается.
	section.Crop(left, bottom, left + cols - 1, bottom + rows - 1)
	section.Scale(cols * TDM_RADAR_SCALE, rows * TDM_RADAR_SCALE)
	if(length(sections) >= TDM_RADAR_CACHE_LIMIT)
		sections.Cut(1, 2)
	sections[key] = section
	return section

/datum/tdm_radar/proc/start_round(list/players)
	for(var/datum/deathmatch_player/player as anything in players)
		var/mob/living/body = player?.vr_body
		if(QDELETED(body) || !body.client || body.stat == DEAD || player.is_observer || player.is_eliminated || !player.team)
			continue
		contacts[body] = new /datum/tdm_contact(src, body, player.team)
	// К моменту подключения экранов уже известны обе команды целиком.
	for(var/mob/living/body as anything in contacts)
		var/datum/tdm_contact/contact = contacts[body]
		contact.attach_map(body)
	RegisterSignal(SSdcs, COMSIG_GLOB_GUN_FIRED, PROC_REF(on_gunshot))

/datum/tdm_radar/proc/end_round()
	UnregisterSignal(SSdcs, COMSIG_GLOB_GUN_FIRED)
	QDEL_LIST_ASSOC_VAL(contacts)

/datum/tdm_radar/proc/on_gunshot(datum/source, obj/item/gun/gun, mob/living/shooter)
	SIGNAL_HANDLER
	if(!shooter)
		return
	var/datum/tdm_contact/contact = contacts[shooter]
	contact?.reveal_position()

/atom/movable/screen/tdm_minimap
	icon = null
	layer = HUD_LAYER
	// Иначе BYOND добавляет поля ко всей карте по размеру иконки на крайней клетке HUD.
	appearance_flags = APPEARANCE_UI | TILE_BOUND
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	maptext_height = TDM_RADAR_CAPTION
	maptext_y = 2
	var/atom/movable/screen/tdm_viewport/viewport
	var/cols
	var/rows
	var/list/markers = list()

/atom/movable/screen/tdm_viewport
	icon = null
	layer = HUD_LAYER + 0.25
	appearance_flags = APPEARANCE_UI | TILE_BOUND
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/atom/movable/screen/tdm_minimap/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	viewport = new
	vis_contents += viewport
	var/frame_width = TDM_RADAR_COLS * TDM_RADAR_SCALE + 2 * TDM_RADAR_PADDING
	var/frame_height = TDM_RADAR_ROWS * TDM_RADAR_SCALE + 2 * TDM_RADAR_PADDING + TDM_RADAR_CAPTION
	var/icon/frame = icon('html/blank.png')
	frame.Scale(frame_width, frame_height)
	frame.DrawBox("#697780", 1, 1, frame_width, frame_height)
	frame.DrawBox("#101820ed", 2, 2, frame_width - 1, frame_height - 1)
	icon = frame
	maptext_width = frame_width
	// Сдвигаем саму точку привязки внутрь экрана. Справа оставляем колонку оповещений.
	var/right = frame_width + 6
	var/top = frame_height + 4
	var/tiles_x = CEILING(right / world.icon_size, 1)
	var/tiles_y = CEILING(top / world.icon_size, 1)
	screen_loc = "EAST-[tiles_x]:[tiles_x * world.icon_size - right],NORTH-[tiles_y - 1]:[tiles_y * world.icon_size - top]"

/atom/movable/screen/tdm_minimap/Destroy()
	QDEL_LIST_ASSOC_VAL(markers)
	QDEL_NULL(viewport)
	return ..()

// Размер рамки постоянный при смене обзора и прицеливании.
/atom/movable/screen/tdm_minimap/proc/resize(list/view_size)
	cols = min(2 * (round(view_size[1] / 2) + TDM_RADAR_MARGIN) + 1, TDM_RADAR_COLS)
	rows = min(2 * (round(view_size[2] / 2) + TDM_RADAR_MARGIN) + 1, TDM_RADAR_ROWS)
	viewport.pixel_x = TDM_RADAR_PADDING + (TDM_RADAR_COLS - cols) * TDM_RADAR_SCALE / 2
	viewport.pixel_y = TDM_RADAR_PADDING + TDM_RADAR_CAPTION + (TDM_RADAR_ROWS - rows) * TDM_RADAR_SCALE / 2

/atom/movable/screen/tdm_dot
	icon = null
	layer = HUD_LAYER + 1
	appearance_flags = APPEARANCE_UI | TILE_BOUND
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

// Текущие координаты видят только владелец и союзники. У противников отдельная
// метка, которая хранит исключительно место последнего бега или выстрела.
/datum/tdm_contact
	var/datum/tdm_radar/radar
	var/mob/living/body
	var/team
	var/datum/hud/panel_hud
	var/atom/movable/screen/tdm_minimap/panel
	var/map_x
	var/map_y
	var/ping_x
	var/ping_y
	var/ping_level
	var/area/zone
	var/level
	var/ping_until = 0
	var/ping_timer

/datum/tdm_contact/New(datum/tdm_radar/owner, mob/living/fighter, fighter_team)
	. = ..()
	radar = owner
	body = fighter
	team = fighter_team
	RegisterSignal(body, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	RegisterSignal(body, COMSIG_MOB_HUD_CREATED, PROC_REF(attach_map))
	RegisterSignal(body, COMSIG_MOB_CLIENT_CHANGE_VIEW, PROC_REF(on_view_changed))
	RegisterSignal(body, list(COMSIG_MOB_DEATH, COMSIG_MOB_CLIENT_LOGOUT, COMSIG_PARENT_QDELETING), PROC_REF(on_departure))

/datum/tdm_contact/Destroy()
	if(ping_timer)
		deltimer(ping_timer)
		ping_timer = null
	radar.contacts -= body
	QDEL_NULL(panel)
	panel_hud = null
	for(var/mob/living/other as anything in radar.contacts)
		var/datum/tdm_contact/viewer = radar.contacts[other]
		if(viewer.panel)
			var/atom/movable/screen/tdm_dot/marker = viewer.panel.markers[src]
			viewer.panel.vis_contents -= marker
			viewer.panel.markers -= src
			qdel(marker)
	zone = null
	body = null
	radar = null
	return ..()

/datum/tdm_contact/proc/on_departure()
	SIGNAL_HANDLER
	qdel(src)

// HUD также может самостоятельно удалить панель при смене интерфейса.
/datum/tdm_contact/proc/on_panel_deleted(atom/movable/screen/tdm_minimap/source)
	SIGNAL_HANDLER
	panel_hud?.infodisplay -= source
	body.client?.screen -= source
	for(var/mob/observer as anything in body.observers)
		observer.client?.screen -= source
	panel = null
	panel_hud = null

/datum/tdm_contact/proc/attach_map(mob/living/source)
	SIGNAL_HANDLER
	if(QDELETED(src))
		return
	QDEL_NULL(panel)
	panel_hud = source.hud_used
	if(!panel_hud || !source.client)
		update_position()
		return
	panel = new(null, panel_hud)
	RegisterSignal(panel, COMSIG_PARENT_QDELETING, PROC_REF(on_panel_deleted))
	panel.resize(getviewsize(source.client.view))
	for(var/mob/living/other as anything in radar.contacts)
		var/datum/tdm_contact/contact = radar.contacts[other]
		var/atom/movable/screen/tdm_dot/marker = new
		panel.markers[contact] = marker
		panel.vis_contents += marker
		if(contact == src)
			marker.layer = HUD_LAYER + 3
		else if(contact.team == team)
			marker.color = "#46ff70"
		else
			marker.color = "#ff4141"
			marker.layer = HUD_LAYER + 2
	panel_hud.infodisplay += panel
	if(panel_hud.hud_version != HUD_STYLE_NOHUD)
		body.client.screen += panel
	zone = null
	update_position()

/datum/tdm_contact/proc/on_view_changed(mob/living/source, client/viewer, list/old_view, list/new_view)
	SIGNAL_HANDLER
	if(!panel || (old_view[1] == new_view[1] && old_view[2] == new_view[2]))
		return
	panel.resize(new_view)
	update_position()

/datum/tdm_contact/proc/on_moved(mob/living/source, atom/old_loc, movement_dir, forced)
	SIGNAL_HANDLER
	// Другой обработчик этого же перемещения мог уже завершить сеанс ВР.
	if(QDELETED(src) || old_loc == body.loc)
		return
	update_position()
	if(forced || !isturf(old_loc) || !isturf(body.loc) || body.m_intent != MOVE_INTENT_RUN)
		return
	if(body.buckled || body.throwing || !CHECK_MOBILITY(body, MOBILITY_STAND) || (body.movement_type & (FLYING | VENTCRAWLING)))
		return
	reveal_position()

/datum/tdm_contact/proc/update_position()
	var/turf/tile = get_turf(body)
	var/list/bounds = radar.bounds
	if(!tile || tile.x < bounds[MAP_MINX] || tile.x > bounds[MAP_MAXX] \
		|| tile.y < bounds[MAP_MINY] || tile.y > bounds[MAP_MAXY] \
		|| tile.z < bounds[MAP_MINZ] || tile.z > bounds[MAP_MAXZ])
		zone = null
		if(panel)
			panel.alpha = 0
		update_viewers(FALSE)
		return
	if(zone != tile.loc || level != tile.z)
		zone = tile.loc
		level = tile.z
		if(panel)
			panel.alpha = 255
			var/label = html_encode(replacetext(zone.name, "_", " "))
			if(istype(zone, /area/deathmatch/tdm/plant_a))
				label = "Точка A"
			else if(istype(zone, /area/deathmatch/tdm/plant_b))
				label = "Точка B"
			panel.maptext = MAPTEXT("<div style='text-align:center;color:#ffffff;font-size:9px'>[label] · [level - bounds[MAP_MINZ] + 1] эт.</div>")
	map_x = tile.x - bounds[MAP_MINX]
	map_y = tile.y - bounds[MAP_MINY]
	if(panel)
		panel.viewport.icon = radar.map_section(map_x, map_y, panel.cols, panel.rows)
		for(var/datum/tdm_contact/contact as anything in panel.markers)
			update_marker(contact)
	update_viewers(FALSE)

// При движении меняется только своя метка у союзников. Враги получают снимок при шуме.
/datum/tdm_contact/proc/update_viewers(enemies)
	for(var/mob/living/other as anything in radar.contacts)
		var/datum/tdm_contact/viewer = radar.contacts[other]
		if(viewer != src && viewer.panel && viewer.zone && (viewer.team != team) == enemies)
			viewer.update_marker(src)

/datum/tdm_contact/proc/update_marker(datum/tdm_contact/contact)
	var/atom/movable/screen/tdm_dot/marker = panel.markers[contact]
	var/enemy = contact.team != team
	if(enemy ? contact.ping_until <= world.time : !contact.zone)
		marker.icon = null
		return
	var/dx = (enemy ? contact.ping_x : contact.map_x) - map_x
	var/dy = (enemy ? contact.ping_y : contact.map_y) - map_y
	if(abs(dx) > round(panel.cols / 2) || abs(dy) > round(panel.rows / 2))
		marker.icon = null
		return
	var/marker_level = enemy ? contact.ping_level : contact.level
	marker.icon = marker_level == radar.bounds[MAP_MINZ] ? radar.dot : radar.upper_dot
	marker.pixel_x = TDM_RADAR_PADDING + round(TDM_RADAR_COLS * TDM_RADAR_SCALE / 2) + dx * TDM_RADAR_SCALE - TDM_RADAR_DOT_RADIUS
	var/offset_y = round(TDM_RADAR_ROWS * TDM_RADAR_SCALE / 2) + dy * TDM_RADAR_SCALE - TDM_RADAR_DOT_RADIUS
	// Штрих верхнего этажа тоже должен оставаться внутри рамки.
	marker.pixel_y = TDM_RADAR_PADDING + TDM_RADAR_CAPTION + min(offset_y, TDM_RADAR_ROWS * TDM_RADAR_SCALE + TDM_RADAR_PADDING - radar.dot.Height() - 1)

/datum/tdm_contact/proc/reveal_position()
	if(!zone || body.stat == DEAD || !body.client)
		return
	var/changed = ping_until <= world.time || ping_x != map_x || ping_y != map_y || ping_level != level
	ping_x = map_x
	ping_y = map_y
	ping_level = level
	ping_until = world.time + TDM_RADAR_PING_TIME
	if(changed)
		update_viewers(TRUE)
	if(!ping_timer)
		ping_timer = addtimer(CALLBACK(src, PROC_REF(expire_ping)), TDM_RADAR_PING_TIME, TIMER_STOPPABLE)

/datum/tdm_contact/proc/expire_ping()
	if(world.time < ping_until)
		ping_timer = addtimer(CALLBACK(src, PROC_REF(expire_ping)), ping_until - world.time, TIMER_STOPPABLE)
		return
	ping_timer = null
	update_viewers(TRUE)

#undef TDM_RADAR_SCALE
#undef TDM_RADAR_DOT_RADIUS
#undef TDM_RADAR_MARGIN
#undef TDM_RADAR_COLS
#undef TDM_RADAR_ROWS
#undef TDM_RADAR_CACHE_LIMIT
#undef TDM_RADAR_PADDING
#undef TDM_RADAR_CAPTION
#undef TDM_RADAR_PING_TIME
