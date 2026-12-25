/// Оснащает существующие точки входа ИИ перед созданием персонажей.
/proc/setup_station_ai_infrastructure()
	var/list/starts = list()
	for(var/obj/effect/landmark/start/ai/start in GLOB.start_landmarks_list)
		var/turf/home = get_turf(start)
		if(home && is_station_level(home.z))
			starts[home] = start
	for(var/turf/home as anything in starts)
		var/obj/effect/landmark/start/ai/start = starts[home]
		if(!ai_cable_supported_turf(home))
			log_mapping("Нейросеть ИИ: неподходящая площадка ядра [AREACOORD(home)].")
			continue
		ai_prepare_core_walkway(home)
		var/turf/server_turf
		for(var/obj/machinery/ai/server_cabinet/server as anything in GLOB.server_cabinets)
			if(length(ai_find_cable_path(home, get_turf(server))) > 1)
				server_turf = get_turf(server)
				break
		if(!server_turf)
			var/area/core_room = get_area(home)
			var/nearest_distance = INFINITY
			for(var/turf/candidate in core_room)
				if(starts[candidate] || !ai_equipment_floor(candidate, allow_catwalk = TRUE))
					continue
				var/distance = get_dist(home, candidate)
				if(!isfloorturf(candidate))
					distance += world.maxx + world.maxy // Предпочитаем обычный пол, если он есть в отсеке.
				if(distance >= nearest_distance || length(ai_find_cable_path(home, candidate)) < 2)
					continue
				nearest_distance = distance
				server_turf = candidate
			if(server_turf)
				new /obj/machinery/ai/server_cabinet/prefilled(server_turf)
		if(!server_turf || !ai_lay_cable_path(home, server_turf))
			log_mapping("Нейросеть ИИ: нет места для стартового сервера рядом с [AREACOORD(home)].")
			continue
		if(!(locate(/obj/machinery/ai_floor_cooler) in home))
			new /obj/machinery/ai_floor_cooler(home)
		if(!(locate(/obj/machinery/ai_floor_cooler) in server_turf))
			new /obj/machinery/ai_floor_cooler(server_turf)
		if(!start.primary_ai && !(locate(/obj/machinery/ai/data_core) in home))
			new /obj/machinery/ai/data_core(home)
		ai_install_coordinator(home, starts)
	if(!length(starts))
		return
	var/list/upload_areas = list(/area/ai_monitored/turret_protected/ai_upload, /area/science/robotics, /area/science/research)
	ai_spawn_station_equipment(/obj/machinery/computer/ai_control_console, upload_areas)
	ai_spawn_station_equipment(/obj/machinery/computer/ai_resource_distribution, upload_areas)
	ai_spawn_station_equipment(/obj/machinery/computer/ai_server_console, list(/area/science/robotics, /area/science/research) + upload_areas[1])
	ai_spawn_station_equipment(/obj/machinery/computer/ai_overclocking, list(/area/science/robotics, /area/science/research))
	SSai_networks.rebuild()

/proc/ai_install_coordinator(turf/home, list/starts)
	var/area/room = get_area(home)
	for(var/obj/machinery/ai/master_subcontroller/existing in room)
		if(ai_lay_cable_path(home, get_turf(existing)))
			return
	var/turf/best
	var/best_distance = INFINITY
	for(var/turf/tile in room)
		if(starts[tile] || !ai_equipment_floor(tile, allow_catwalk = TRUE))
			continue
		var/distance = get_dist(home, tile)
		if(distance < best_distance && length(ai_find_cable_path(home, tile)) > 1)
			best = tile
			best_distance = distance
	if(best && ai_lay_cable_path(home, best))
		new /obj/machinery/ai/master_subcontroller(best)
	else
		log_mapping("Нейросеть ИИ: нет места для координатора у [AREACOORD(home)].")

/proc/ai_equipment_floor(turf/tile, allow_catwalk = FALSE)
	if(!is_station_level(tile.z) || !(isfloorturf(tile) || (allow_catwalk && ai_cable_supported_turf(tile))))
		return FALSE
	for(var/atom/movable/obstacle in tile)
		if(obstacle.density || ismachinery(obstacle))
			return FALSE
	return TRUE

/proc/ai_spawn_station_equipment(machine_type, list/area_types)
	for(var/obj/machinery/machine as anything in SSmachines.get_machines_by_type_and_subtypes(machine_type))
		if(is_station_level(machine.z))
			return
	for(var/area_type in area_types)
		var/turf/fallback
		for(var/turf/candidate as anything in get_area_turfs(area_type, subtypes = TRUE))
			if(!ai_equipment_floor(candidate))
				continue
			if(!fallback)
				fallback = candidate
			for(var/direction in GLOB.cardinals)
				if(istype(get_step(candidate, direction), /turf/closed/wall))
					new machine_type(candidate)
					return
		if(fallback)
			new machine_type(fallback)
			return
	log_mapping("Нейросеть ИИ: нет места для [machine_type].")

/** Проверяет, поддерживает ли клетка оптоволоконный кабель, включая мостки над открытым пространством. */
/proc/ai_cable_supported_turf(turf/tile)
	return isfloorturf(tile) || (istype(tile, /turf/open/openspace) && ((locate(/obj/structure/lattice/catwalk) in tile) || (locate(/obj/structure/transport/linear) in tile)))

/** Готовит короткий проход от площадки ядра, сохраняя открытое пространство под мостками. */
/proc/ai_prepare_core_walkway(turf/home)
	if(!ai_cable_supported_turf(home))
		return FALSE
	var/list/queue = list(home)
	var/list/distance = list()
	distance[home] = 0
	var/list/previous = list()
	for(var/index = 1; index <= length(queue); index++)
		var/turf/current = queue[index]
		for(var/direction in GLOB.cardinals)
			var/turf/tile = get_step(current, direction)
			if(!tile || get_area(tile) != get_area(home) || !isnull(distance[tile]))
				continue
			if(ai_cable_supported_turf(tile))
				while(current != home)
					qdel(locate(/obj/structure/lattice) in current)
					new /obj/structure/lattice/catwalk(current)
					current = previous[current]
				return TRUE
			if(!istype(tile, /turf/open/openspace) || distance[current] >= 2)
				continue
			var/blocked = FALSE
			for(var/atom/movable/obstacle in tile)
				if(obstacle.density)
					blocked = TRUE
					break
			if(blocked)
				continue
			distance[tile] = distance[current] + 1
			previous[tile] = current
			queue += tile
	return FALSE

/obj/structure/lattice/catwalk/Destroy(force)
	var/turf/tile = get_turf(src)
	if(istype(tile, /turf/open/openspace))
		for(var/obj/structure/ai_ethernet/cable in tile)
			qdel(cable)
	return ..()

/** Ищет проходимый маршрут между start и destination для стартовой нейропроводки. */
/proc/ai_find_cable_path(turf/start, turf/destination)
	if(!ai_cable_supported_turf(start) || !ai_cable_supported_turf(destination) || start.z != destination.z || get_area(start) != get_area(destination) || length(ai_cables_on_tile(start)) > 1)
		return list()
	var/list/queue = list(start)
	var/list/visited = list()
	visited[start] = TRUE
	var/list/previous = list()
	for(var/index = 1; index <= length(queue); index++)
		var/turf/current = queue[index]
		if(current == destination)
			var/list/path = list()
			while(current)
				path.Insert(1, current)
				current = previous[current]
			return path
		for(var/direction in GLOB.cardinals)
			var/turf/neighbor = get_step(current, direction)
			if(!ai_cable_supported_turf(neighbor) || get_area(neighbor) != get_area(start) || visited[neighbor] || length(ai_cables_on_tile(neighbor)) > 1)
				continue
			visited[neighbor] = TRUE
			previous[neighbor] = current
			queue += neighbor
	return list()

/** Прокладывает кабель по найденному маршруту, создавая только необходимые концы и развилки. */
/proc/ai_lay_cable_path(turf/start, turf/destination)
	var/list/path = ai_find_cable_path(start, destination)
	if(length(path) < 2 || length(ai_cables_on_tile(start)) > 1)
		return FALSE
	for(var/index in 1 to length(path))
		var/turf/tile = path[index]
		var/ports = NONE
		if(index > 1)
			ports |= get_dir(tile, path[index - 1])
		if(index < length(path))
			ports |= get_dir(tile, path[index + 1])
		var/obj/structure/ai_ethernet/cable = locate() in tile
		if(cable)
			cable.set_ports(cable.ports | ports)
		else
			new /obj/structure/ai_ethernet(tile, ports)
	return TRUE

/** Отводит тепло из атмосферы стартового отсека оборудования ИИ. */
/obj/machinery/ai_floor_cooler
	name = "напольный охладитель ИИ"
	desc = "Электрическая охлаждающая решётка для оборудования ИИ. Целевая температура воздуха — 0 °C. Требует атмосферы и питания от ЛКП. Сервисная панель открывается отвёрткой."
	icon = 'icons/obj/pipes_n_cables/atmos.dmi'
	icon_state = "vent0"
	density = FALSE
	anchored = TRUE
	layer = LOW_OBJ_LAYER
	use_power = ACTIVE_POWER_USE
	active_power_usage = 500
	circuit = /obj/item/circuitboard/machine/ai_floor_cooler

/obj/machinery/ai_floor_cooler/Initialize(mapload)
	. = ..()
	SSair.start_processing_machine(src)

/obj/machinery/ai_floor_cooler/Destroy()
	SSair.stop_processing_machine(src)
	return ..()

/obj/machinery/ai_floor_cooler/process_atmos()
	if(!is_operational || !anchored || panel_open)
		return
	var/turf/open/home = get_turf(src)
	if(!istype(home))
		return
	var/datum/gas_mixture/air = home.return_air()
	if(!air || air.total_moles() < 10 || air.temperature <= AI_FLOOR_COOLER_TARGET)
		return
	var/heat_capacity = air.heat_capacity()
	if(heat_capacity <= 0)
		return
	air.temperature = max(AI_FLOOR_COOLER_TARGET, air.temperature - (40 KILO JOULES) / heat_capacity)
	home.air_update_turf(FALSE, FALSE)

/obj/machinery/ai_floor_cooler/screwdriver_act(mob/living/user, obj/item/tool)
	return default_deconstruction_screwdriver(user, icon_state, icon_state, tool) ? ITEM_INTERACT_SUCCESS : ITEM_INTERACT_BLOCKING

/obj/machinery/ai_floor_cooler/crowbar_act(mob/living/user, obj/item/tool)
	return default_deconstruction_crowbar(tool) ? ITEM_INTERACT_SUCCESS : ITEM_INTERACT_BLOCKING

/** Плата для сборки охладителя отсека ИИ штатными инструментами. */
/obj/item/circuitboard/machine/ai_floor_cooler
	name = "AI Floor Cooling Unit"
	build_path = /obj/machinery/ai_floor_cooler
	req_components = list(/obj/item/stock_parts/capacitor = 2, /obj/item/stock_parts/micro_laser = 1, /obj/item/stack/cable_coil = 2)

/** Открывает изготовление платы охладителя отсека ИИ. */
/datum/design/board/ai_floor_cooler
	id = "ai_floor_cooler"
	name = "AI Floor Cooling Unit"
	build_path = /obj/item/circuitboard/machine/ai_floor_cooler
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_ENGINEERING
