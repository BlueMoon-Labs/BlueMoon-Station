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

#define TDM_RADAR_SCALE 2
#define TDM_RADAR_PADDING 4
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

/datum/tdm_radar/New(list/arena_bounds)
	. = ..()
	bounds = arena_bounds
	var/width = (bounds[MAP_MAXX] - bounds[MAP_MINX] + 1) * TDM_RADAR_SCALE + 2 * TDM_RADAR_PADDING
	var/height = (bounds[MAP_MAXY] - bounds[MAP_MINY] + 1) * TDM_RADAR_SCALE + 2 * TDM_RADAR_PADDING + TDM_RADAR_CAPTION
	background = icon('html/blank.png')
	background.Scale(width, height)
	background.DrawBox("#697780", 1, 1, width, height)
	background.DrawBox("#101820ed", 2, 2, width - 1, height - 1)
	background.DrawBox("#293540", 2, TDM_RADAR_CAPTION, width - 1, TDM_RADAR_CAPTION)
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
			var/x = TDM_RADAR_PADDING + (tile.x - bounds[MAP_MINX]) * TDM_RADAR_SCALE + 1
			var/y = TDM_RADAR_PADDING + (tile.y - bounds[MAP_MINY]) * TDM_RADAR_SCALE + TDM_RADAR_CAPTION + 1
			background.DrawBox(tile_color, x, y, x + TDM_RADAR_SCALE - 1, y + TDM_RADAR_SCALE - 1)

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
	dot = null
	upper_dot = null
	return ..()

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
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	maptext_height = TDM_RADAR_CAPTION
	maptext_y = 2

/atom/movable/screen/tdm_dot
	icon = null
	layer = HUD_LAYER + 1
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

// Текущие координаты видят только владелец и союзники. У противников отдельная
// метка, которая хранит исключительно место последнего бега или выстрела.
/datum/tdm_contact
	var/datum/tdm_radar/radar
	var/mob/living/body
	var/team
	var/datum/hud/panel_hud
	var/atom/movable/screen/tdm_minimap/panel
	var/atom/movable/screen/tdm_dot/self_dot
	var/atom/movable/screen/tdm_dot/ally_dot
	var/atom/movable/screen/tdm_dot/enemy_dot
	var/area/zone
	var/level
	var/ping_until = 0
	var/ping_timer

/datum/tdm_contact/New(datum/tdm_radar/owner, mob/living/fighter, fighter_team)
	. = ..()
	radar = owner
	body = fighter
	team = fighter_team
	self_dot = new
	self_dot.layer = HUD_LAYER + 3
	ally_dot = new
	ally_dot.color = "#46ff70"
	enemy_dot = new
	enemy_dot.color = "#ff4141"
	enemy_dot.layer = HUD_LAYER + 2
	RegisterSignal(body, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	RegisterSignal(body, COMSIG_MOB_HUD_CREATED, PROC_REF(attach_map))
	RegisterSignal(body, list(COMSIG_MOB_DEATH, COMSIG_MOB_CLIENT_LOGOUT, COMSIG_PARENT_QDELETING), PROC_REF(on_departure))

/datum/tdm_contact/Destroy()
	if(ping_timer)
		deltimer(ping_timer)
		ping_timer = null
	radar.contacts -= body
	QDEL_NULL(panel)
	panel_hud = null
	QDEL_NULL(self_dot)
	QDEL_NULL(ally_dot)
	QDEL_NULL(enemy_dot)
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
	panel.icon = radar.background
	panel.maptext_width = radar.background.Width()
	// Оставляем справа место под колонку оповещений и индикаторов здоровья.
	panel.screen_loc = "EAST:[-radar.background.Width() - 6],NORTH:[world.icon_size - radar.background.Height() - 4]"
	for(var/mob/living/other as anything in radar.contacts)
		var/datum/tdm_contact/contact = radar.contacts[other]
		if(contact == src)
			panel.vis_contents += self_dot
		else if(contact.team == team)
			panel.vis_contents += contact.ally_dot
		else
			panel.vis_contents += contact.enemy_dot
	panel_hud.infodisplay += panel
	if(panel_hud.hud_version != HUD_STYLE_NOHUD)
		body.client.screen += panel
	zone = null
	update_position()

/datum/tdm_contact/proc/on_moved(mob/living/source, atom/old_loc, movement_dir, forced)
	SIGNAL_HANDLER
	// Другой обработчик этого же перемещения мог уже завершить сеанс ВР.
	if(QDELETED(src))
		return
	update_position()
	if(forced || old_loc == body.loc || !isturf(old_loc) || !isturf(body.loc) || body.m_intent != MOVE_INTENT_RUN)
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
		self_dot.icon = null
		ally_dot.icon = null
		zone = null
		if(panel)
			panel.maptext = null
		return
	if(zone != tile.loc || level != tile.z)
		zone = tile.loc
		level = tile.z
		self_dot.icon = level == bounds[MAP_MINZ] ? radar.dot : radar.upper_dot
		ally_dot.icon = self_dot.icon
		if(panel)
			var/label = html_encode(replacetext(zone.name, "_", " "))
			panel.maptext = MAPTEXT("<div style='text-align:center;color:#ffffff;font-size:10px'>[label] · [level - bounds[MAP_MINZ] + 1] эт.</div>")
	self_dot.pixel_x = TDM_RADAR_PADDING + (tile.x - bounds[MAP_MINX]) * TDM_RADAR_SCALE - 2
	self_dot.pixel_y = TDM_RADAR_PADDING + (tile.y - bounds[MAP_MINY]) * TDM_RADAR_SCALE + TDM_RADAR_CAPTION - 2
	ally_dot.pixel_x = self_dot.pixel_x
	ally_dot.pixel_y = self_dot.pixel_y

/datum/tdm_contact/proc/reveal_position()
	if(!zone || body.stat == DEAD || !body.client)
		return
	enemy_dot.icon = self_dot.icon
	enemy_dot.pixel_x = self_dot.pixel_x
	enemy_dot.pixel_y = self_dot.pixel_y
	ping_until = world.time + TDM_RADAR_PING_TIME
	if(!ping_timer)
		ping_timer = addtimer(CALLBACK(src, PROC_REF(expire_ping)), TDM_RADAR_PING_TIME, TIMER_STOPPABLE)

/datum/tdm_contact/proc/expire_ping()
	if(world.time < ping_until)
		ping_timer = addtimer(CALLBACK(src, PROC_REF(expire_ping)), ping_until - world.time, TIMER_STOPPABLE)
		return
	ping_timer = null
	enemy_dot.icon = null

#undef TDM_RADAR_SCALE
#undef TDM_RADAR_PADDING
#undef TDM_RADAR_CAPTION
#undef TDM_RADAR_PING_TIME
