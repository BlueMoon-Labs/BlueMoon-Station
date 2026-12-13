#define ADMIN_PORTAL_MAX_POINTS 16
#define ADMIN_PORTAL_MAX_NETWORKS 50
#define ADMIN_PORTAL_MAX_LIFETIME 3600

GLOBAL_LIST_EMPTY(admin_portal_networks)

/client/proc/portals_panel()
	set name = "Portals"
	set category = "Admin.Game"
	set desc = "Создание порталов и управление порталами."
	if(!check_rights(R_SPAWN))
		return
	if(!holder.portal_panel_instance)
		holder.portal_panel_instance = new
	holder.portal_panel_instance.ui_interact(mob)

/datum/admin_portal_panel
	var/list/points = list()
	var/mode = "pair"
	var/lifetime = 60
	var/portal_name = "Порталы"
	var/mech_sized = FALSE
	var/force_teleport = FALSE
	var/single_use = FALSE
	var/message = ""
	var/datum/weakref/picking_client
	var/static/list/modes = list("one_way", "pair", "ring", "random")

/datum/admin_portal_panel/Destroy()
	stop_picking()
	points = null
	return ..()

/datum/admin_portal_panel/ui_state(mob/user)
	return GLOB.admin_state

/datum/admin_portal_panel/ui_status(mob/user, datum/ui_state/state)
	if(!check_rights_for(user?.client, R_SPAWN) || user.client.holder.portal_panel_instance != src)
		return UI_CLOSE
	return UI_INTERACTIVE

/datum/admin_portal_panel/ui_interact(mob/user, datum/tgui/ui)
	if(!check_rights_for(user?.client, R_SPAWN) || user.client.holder.portal_panel_instance != src)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AdminPortals", "Порталы")
		ui.open()

/datum/admin_portal_panel/ui_close(mob/user)
	stop_picking()
	return ..()

/datum/admin_portal_panel/ui_data(mob/user)
	var/list/point_data = list()
	for(var/list/coordinates as anything in points)
		var/turf/point = locate(coordinates[1], coordinates[2], coordinates[3])
		point_data += list(list("x" = coordinates[1], "y" = coordinates[2], "z" = coordinates[3], "area" = point ? "[get_area(point)]" : "Недоступно"))
	var/list/networks = list()
	for(var/datum/admin_portal_network/network as anything in GLOB.admin_portal_networks)
		networks += list(list(
			"id" = REF(network),
			"name" = network.name,
			"creator" = network.creator,
			"mode" = network.mode,
			"count" = length(network.portals),
			"remaining" = network.expires_at ? max(0, round((network.expires_at - world.time) / (1 SECONDS))) : null,
		))
	var/client/picker = picking_client?.resolve()
	return list(
		"points" = point_data,
		"mode" = mode,
		"lifetime" = lifetime,
		"name" = portal_name,
		"mech_sized" = mech_sized,
		"force_teleport" = force_teleport,
		"single_use" = single_use,
		"picking" = picker?.click_intercept == src,
		"message" = message,
		"networks" = networks,
		"max_points" = ADMIN_PORTAL_MAX_POINTS,
		"max_lifetime" = ADMIN_PORTAL_MAX_LIFETIME,
		"max_x" = world.maxx,
		"max_y" = world.maxy,
		"max_z" = world.maxz,
	)

/datum/admin_portal_panel/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	var/mob/user = ui.user
	if(!check_rights_for(user?.client, R_SPAWN) || user.client.holder.portal_panel_instance != src)
		return FALSE
	message = ""
	switch(action)
		if("settings")
			if(params["mode"] in modes)
				mode = params["mode"]
			if(isnum(params["lifetime"]))
				lifetime = clamp(round(params["lifetime"]), 0, ADMIN_PORTAL_MAX_LIFETIME)
			if(istext(params["name"]))
				portal_name = sanitize(copytext_char(params["name"], 1, MAX_NAME_LEN))
			if(isnum(params["mech_sized"]))
				mech_sized = !!params["mech_sized"]
			if(isnum(params["force_teleport"]))
				force_teleport = !!params["force_teleport"]
			if(isnum(params["single_use"]))
				single_use = !!params["single_use"]
		if("add_here")
			add_point(get_turf(user))
		if("add_marked")
			var/atom/marked = user.client.holder.marked_datum
			add_point(isatom(marked) ? get_turf(marked) : null)
		if("add_coordinates")
			var/x = params["x"]
			var/y = params["y"]
			var/z = params["z"]
			if(!isnum(x) || !isnum(y) || !isnum(z) || x != round(x) || y != round(y) || z != round(z))
				return FALSE
			if(x < 1 || x > world.maxx || y < 1 || y > world.maxy || z < 1 || z > world.maxz)
				return FALSE
			add_point(locate(x, y, z))
		if("pick")
			var/client/picker = picking_client?.resolve()
			if(picker?.click_intercept == src)
				stop_picking()
			else if(user.client.click_intercept)
				message = "Сначала отключите другой режим выбора кликом (например, прицел Spawn Panel)."
			else
				picking_client = WEAKREF(user.client)
				user.client.click_intercept = src
		if("remove_point", "move_point")
			var/index = params["index"]
			if(!isnum(index) || index != round(index) || index < 1 || index > length(points))
				return FALSE
			if(action == "remove_point")
				points.Cut(index, index + 1)
			else
				var/direction = params["direction"]
				if(!(direction in list(-1, 1)) || index + direction < 1 || index + direction > length(points))
					return FALSE
				points.Swap(index, index + direction)
		if("clear")
			points.Cut()
		if("create")
			if(length(GLOB.admin_portal_networks) >= ADMIN_PORTAL_MAX_NETWORKS)
				message = "Достигнут лимит активных сетей порталов. Закройте ненужные сети."
				return TRUE
			var/list/turfs = list()
			for(var/list/coordinates as anything in points)
				var/turf/point = locate(coordinates[1], coordinates[2], coordinates[3])
				if(!isturf(point))
					message = "Одна из точек больше недоступна. Удалите её и выберите заново."
					return TRUE
				turfs += point
			var/datum/admin_portal_network/network = new
			if(!network.open(turfs, mode, lifetime, portal_name, key_name(user), mech_sized, force_teleport, single_use))
				qdel(network)
				message = "Нужны разные свободные клетки: ровно две для пары или одностороннего прохода, от двух для кольца или сети."
				return TRUE
			stop_picking()
			var/list/locations = list()
			for(var/turf/point as anything in turfs)
				locations += AREACOORD(point)
			log_admin("[key_name(user)] created portal network [REF(network)] ([mode], lifetime [lifetime]s, mechs [mech_sized], forced [force_teleport], single use [single_use]): [jointext(locations, "; ")]")
			message_admins("[key_name_admin(user)] создал порталы «[portal_name]» ([mode]): [jointext(locations, "; ")].")
			message = "Порталы созданы."
		if("close_network", "jump")
			if(!istext(params["id"]))
				return FALSE
			var/datum/admin_portal_network/network = locate(params["id"]) in GLOB.admin_portal_networks
			if(QDELETED(network))
				return FALSE
			if(action == "close_network")
				log_admin("[key_name(user)] closed portal network [REF(network)] ([network.name], creator [network.creator])")
				message_admins("[key_name_admin(user)] закрыл порталы «[network.name]».")
				qdel(network)
			else
				if(!check_rights_for(user.client, R_ADMIN))
					return FALSE
				var/obj/effect/portal/admin/portal = network.portals[1]
				var/turf/destination = get_turf(portal)
				if(!destination)
					return FALSE
				log_admin("[key_name(user)] jumped to portal network [REF(network)] at [AREACOORD(destination)]")
				network.in_transit += user
				user.forceMove(destination)
				network.in_transit -= user
		else
			return FALSE
	return TRUE

/datum/admin_portal_panel/proc/add_point(turf/point)
	if(!isturf(point) || point.density || point.is_transition_turf())
		message = "Выберите клетку без стены и без перехода между уровнями."
		return FALSE
	if(length(points) >= ADMIN_PORTAL_MAX_POINTS)
		message = "Достигнут лимит точек."
		return FALSE
	for(var/list/coordinates as anything in points)
		if(coordinates[1] == point.x && coordinates[2] == point.y && coordinates[3] == point.z)
			message = "Эта точка уже добавлена."
			return FALSE
	points += list(list(point.x, point.y, point.z))
	return TRUE

/datum/admin_portal_panel/proc/stop_picking()
	var/client/picker = picking_client?.resolve()
	if(picker?.click_intercept == src)
		picker.click_intercept = null
	picking_client = null

/datum/admin_portal_panel/proc/InterceptClickOn(mob/user, params, atom/target)
	var/list/modifiers = params2list(params)
	if(modifiers["right"] || modifiers["context_menu"])
		return FALSE
	if(user?.client != picking_client?.resolve() || !check_rights_for(user?.client, R_SPAWN) || user.client.holder.portal_panel_instance != src)
		stop_picking()
		return TRUE
	message = ""
	add_point(get_turf(target))
	SStgui.update_uis(src)
	return TRUE

/datum/admin_portal_network
	var/name
	var/creator
	var/mode
	var/expires_at = 0
	var/list/portals = list()
	var/single_use = FALSE
	// Guard the whole transfer, including nested Crossed callbacks at the destination.
	var/list/in_transit = list()

/datum/admin_portal_network/proc/open(list/points, new_mode, lifetime, new_name, new_creator, mech_sized = FALSE, force_teleport = FALSE, new_single_use = FALSE)
	if(length(portals) || !(new_mode in list("one_way", "pair", "ring", "random")))
		return FALSE
	if(!isnum(lifetime) || lifetime < 0 || lifetime > ADMIN_PORTAL_MAX_LIFETIME || length(points) < 2 || length(points) > ADMIN_PORTAL_MAX_POINTS)
		return FALSE
	if((new_mode == "one_way" || new_mode == "pair") && length(points) != 2)
		return FALSE
	var/list/unique_points = list()
	for(var/turf/point as anything in points)
		if(!isturf(point) || point.density || point.is_transition_turf() || (point in unique_points) || (locate(/obj/effect/portal) in point))
			return FALSE
		unique_points += point
	name = new_name || "Порталы"
	creator = new_creator
	mode = new_mode
	single_use = new_single_use
	var/entrance_count = mode == "one_way" ? 1 : length(points)
	for(var/index in 1 to entrance_count)
		var/obj/effect/portal/admin/portal = new(points[index])
		portal.network = src
		portal.mech_sized = mech_sized
		portal.force_teleport = force_teleport
		portal.hard_target = mode == "one_way" ? points[2] : null
		portals += portal
	GLOB.admin_portal_networks += src
	if(lifetime)
		expires_at = world.time + lifetime * (1 SECONDS)
		QDEL_IN(src, lifetime * (1 SECONDS))
	return TRUE

/datum/admin_portal_network/Destroy()
	GLOB.admin_portal_networks -= src
	for(var/obj/effect/portal/admin/portal as anything in portals)
		portal.network = null
	QDEL_LIST(portals)
	in_transit.Cut()
	return ..()

/obj/effect/admin_portal_staging
	invisibility = INVISIBILITY_ABSTRACT
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/effect/portal/admin_spawn
	hardlinked = FALSE
	teleport_channel = TELEPORT_CHANNEL_FREE
	force_teleport = TRUE

/obj/effect/portal/admin_spawn/teleport(atom/movable/movable, force = FALSE)
	if(force)
		return ..()
	return FALSE

/obj/effect/portal/admin_spawn/Destroy()
	hard_target = null
	return ..()

/obj/effect/portal/admin
	hardlinked = FALSE
	var/datum/admin_portal_network/network

/obj/effect/portal/admin/Destroy()
	var/datum/admin_portal_network/old_network = network
	network = null
	if(!QDELETED(old_network))
		old_network.portals -= src
		qdel(old_network)
	hard_target = null
	return ..()

/obj/effect/portal/admin/get_link_target_turf()
	if(QDELETED(network))
		return
	if(network.mode == "one_way")
		return hard_target
	var/index = network.portals.Find(src)
	if(!index || length(network.portals) < 2)
		return
	var/obj/effect/portal/admin/destination
	if(network.mode == "random")
		destination = pick(network.portals - src)
	else
		destination = network.portals[index % length(network.portals) + 1]
	return get_turf(destination)

/obj/effect/portal/admin/Crossed(atom/movable/movable, oldloc, force_stop = FALSE)
	// Arrival at another entrance must not immediately trigger the next hop.
	if(!QDELETED(network))
		if(movable in network.in_transit)
			return
		for(var/obj/effect/portal/admin/portal in get_turf(oldloc))
			if(portal.network == network)
				return
	return ..()

/obj/effect/portal/admin/teleport(atom/movable/movable, force = FALSE)
	var/datum/admin_portal_network/current_network = network
	if(QDELETED(movable) || QDELETED(current_network) || (movable in current_network.in_transit))
		return FALSE
	current_network.in_transit += movable
	. = ..()
	current_network.in_transit -= movable
	if(. && !QDELETED(current_network) && current_network.single_use)
		qdel(current_network)

#undef ADMIN_PORTAL_MAX_POINTS
#undef ADMIN_PORTAL_MAX_NETWORKS
#undef ADMIN_PORTAL_MAX_LIFETIME
