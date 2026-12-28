/datum/map_template
	var/name = "Default Template Name"
	var/width = 0				//all these are for SOUTH!
	var/height = 0
	var/zdepth = 1
	var/mappath
	var/loaded = 0 // Times loaded this round
	var/datum/parsed_map/cached_map
	var/keep_cached_map = FALSE
	var/default_annihilate = FALSE
	var/list/ztraits				//zlevel traits for load_new_z

/datum/map_template/New(path = null, rename = null, cache = FALSE)
	if(path)
		mappath = path
	// Без явного кэша размеры читаются лениво при первом использовании: иначе
	// preloadTemplates() разбирает все DMM руин, шаттлов и убежищ на старте.
	if(mappath && (cache || keep_cached_map))
		preload_size(mappath, cache)
	if(rename)
		name = rename

/datum/map_template/Destroy()
	QDEL_NULL(cached_map)
	return ..()

/datum/map_template/proc/preload_size(path = mappath, force_cache = FALSE)
	if(cached_map)
		var/list/cached_bounds = cached_map.parsed_bounds
		if(cached_bounds)
			width = cached_bounds[MAP_MAXX] - cached_bounds[MAP_MINX] + 1
			height = cached_bounds[MAP_MAXY] - cached_bounds[MAP_MINY] + 1
			zdepth = cached_bounds[MAP_MAXZ] - cached_bounds[MAP_MINZ] + 1
		return cached_bounds
	var/datum/parsed_map/parsed = get_cached_parsed_map(file(path))
	var/bounds = parsed?.parsed_bounds
	if(bounds)
		width = bounds[MAP_MAXX] - bounds[MAP_MINX] + 1
		height = bounds[MAP_MAXY] - bounds[MAP_MINY] + 1
		zdepth = bounds[MAP_MAXZ] - bounds[MAP_MINZ] + 1
		if(force_cache || keep_cached_map)
			cached_map = parsed.copy(prepare_cache = FALSE)
			cached_map.template_host = src
	return bounds

/// Ленивая загрузка размеров шаблона перед обращением к width/height/zdepth.
/datum/map_template/proc/ensure_size()
	if(mappath && (!width || !height || !zdepth))
		preload_size(mappath)
	return src

/// Records only the part of a map-loading phase during which the game clock did not
/// advance. A CHECK_TICK-heavy load may take seconds of wall time without freezing
/// clients; that healthy yielding must not be labeled as a synchronous stall.
/datum/map_template/proc/record_synchronous_map_phase(kind, started_ms, started_world_time)
	if(!SStick_spikes || isnull(started_ms))
		return
	var/wall_ms = max(SStick_spikes.now_ms() - started_ms, 0)
	var/game_clock_ms = DS2MS(max(world.time - started_world_time, 0))
	var/stall_ms = ping_server_component(wall_ms, game_clock_ms)
	if(stall_ms >= SStick_spikes.slow_work_threshold_ms)
		SStick_spikes.record_slow_work(kind, "[name] ([mappath]), wall [round(wall_ms, 0.01)]ms", round(stall_ms, 0.01))

/datum/map_template/proc/get_parsed_bounds()
	return preload_size(mappath)

/datum/map_template/proc/get_last_loaded_bounds()
	if(cached_map)
		return cached_map.bounds
	return get_parsed_bounds()

/datum/map_template/proc/get_last_loaded_turf_block()
	if(!cached_map)
		CRASH("Improper use of get_last_loaded_turf_block, no cached_map.")
	var/list/B = cached_map.bounds
	return block(locate(B[MAP_MINX], B[MAP_MINY], B[MAP_MINZ]), locate(B[MAP_MAXX], B[MAP_MAXY], B[MAP_MAXZ]))

/datum/map_template/proc/get_size(orientation = SOUTH)
	ensure_size()
	var/rotate = (orientation & (NORTH|SOUTH)) != NONE
	if(rotate)
		return list(height, width, zdepth)
	return list(width, height, zdepth)

/datum/parsed_map/proc/initTemplateBounds()
	var/list/obj/machinery/atmospherics/atmos_machines = list()
	var/list/obj/structure/cable/cables = list()
	var/list/area/areas = list()

	var/list/turfs = block(	locate(bounds[MAP_MINX], bounds[MAP_MINY], bounds[MAP_MINZ]),
							locate(bounds[MAP_MAXX], bounds[MAP_MAXY], bounds[MAP_MAXZ]))
	var/list/border = block(locate(max(bounds[MAP_MINX]-1, 1),			max(bounds[MAP_MINY]-1, 1),			 bounds[MAP_MINZ]),
							locate(min(bounds[MAP_MAXX]+1, world.maxx),	min(bounds[MAP_MAXY]+1, world.maxy), bounds[MAP_MAXZ])) - turfs
	// Все турфы шаблона идут в общий список атомов одним добавлением списка,
	// а не по одному `atoms += B` на каждый турф.
	var/list/atom/atoms = list()
	atoms += turfs
	// Дедуп зон через ассоциативный список: `areas |= B.loc` это линейный поиск
	// по списку зон на каждый турф шаблона, и на полноразмерном z-уровне он
	// съедает секунды загрузки.
	// Значение - z, на которых у зоны есть клетки шаблона.
	var/list/seen_areas = list()
	for(var/L in turfs)
		var/turf/B = L
		var/area/turf_area = B.loc
		if(turf_area)
			var/list/area_floors = seen_areas[turf_area]
			if(!area_floors)
				area_floors = list()
				seen_areas[turf_area] = area_floors
				areas += turf_area
			area_floors["[B.z]"] = TRUE
		for(var/A in B)
			atoms += A
			if(istype(A, /obj/structure/cable))
				cables += A
				continue
			if(istype(A, /obj/machinery/atmospherics))
				atmos_machines += A
	// Атомы шаблона меняют смежность по одному (окно уже встало, вентилятор ещё нет): перепад судить по готовой геометрии.
	SSair.StartLoadingMap()
	try
		for(var/L in border)
			var/turf/T = L
			T.air_update_turf(TRUE) //calculate adjacent turfs along the border to prevent runtimes

		SSmapping.reg_in_areas_in_z(areas, seen_areas)
		// Декали и спавнеры удаляются в Initialize(): список не должен держать их весь проход загрузки.
		SSatoms.InitializeAtoms(atoms, release_processed = TRUE)
		atoms.Cut()
		SSmachines.setup_template_powernets(cables)
		SSair.setup_template_machinery(atmos_machines)
	catch(var/exception/load_error)
		SSair.StopLoadingMap()
		throw load_error
	SSair.StopLoadingMap()

/// Грузит шаблон новыми z-уровнями, по одному на каждый z в файле, и сцепляет соседние этажи в связку.
/// ztraits - либо один набор на все этажи, либо список наборов по этажам; копия набора у каждого этажа своя.
/datum/map_template/proc/load_new_z(orientation = SOUTH, list/ztraits = src.ztraits, centered = TRUE, link_stack = TRUE)
	// Пометка для чёрного ящика МК. Новый z-уровень - самое дорогое разовое выделение памяти
	// в раунде (сам уровень плюс объекты света, 150-250 МБ), то есть первый подозреваемый,
	// когда процесс умирает об потолок адресного пространства. Шаблоны, которые грузятся в
	// уже существующий уровень, столько не стоят и отдельной пометки не получают.
	var/previous_template = SSmapping.loading_template
	SSmapping.loading_template = name

	// Новый z грузится один раз: разбираем DMM сразу в локальный parsed_map,
	// берём из него размеры и не оставляем большой оригинал в GLOB.cached_maps.
	var/datum/parsed_map/parsed
	if(cached_map)
		ensure_size()
		parsed = cached_map.copy()
	else if(mappath)
		parsed = new /datum/parsed_map(file(mappath))
		if(!parsed?.parsed_bounds)
			SSmapping.loading_template = previous_template
			return FALSE
		var/list/parsed_bounds = parsed.parsed_bounds
		width = parsed_bounds[MAP_MAXX] - parsed_bounds[MAP_MINX] + 1
		height = parsed_bounds[MAP_MAXY] - parsed_bounds[MAP_MINY] + 1
		zdepth = parsed_bounds[MAP_MAXZ] - parsed_bounds[MAP_MINZ] + 1
	else
		ensure_size()
	if(!parsed)
		SSmapping.loading_template = previous_template
		return FALSE

	var/x = centered? max(round((world.maxx - width) / 2), 1) : 1
	var/y = centered? max(round((world.maxy - height) / 2), 1) : 1
	var/depth = max(zdepth, 1)

	var/list/trait_sets = build_z_trait_sets(ztraits, depth)
	var/list/created = list()
	for(var/index in 1 to depth)
		var/level_name = (index == 1) ? name : "[name] [index]"
		created += SSmapping.add_new_zlevel(level_name, trait_sets[index])
	for(var/datum/space_level/level as anything in created)
		level.template_load_complete = FALSE

	var/datum/space_level/first_level = created[1]

	// Пробуждения от смежности копятся до конца initTemplateBounds(): там геометрия готова.
	SSair.StartLoadingMap()
	try
		parsed.load(x, y, first_level.z_value, no_changeturf=(SSatoms.initialized == INITIALIZATION_INSSATOMS), placeOnTop = TRUE, orientation = orientation)
		if(!parsed.bounds)
			SSair.StopLoadingMap()
			SSmapping.loading_template = previous_template
			return FALSE

		if(link_stack)
			link_template_stack(created)

		repopulate_sorted_areas()

		// Инициализация тоже может прерваться исключением: внешний уровень загрузки снимаем в catch.
		parsed.initTemplateBounds()
	catch(var/exception/load_error)
		SSair.StopLoadingMap()
		SSmapping.loading_template = previous_template
		throw load_error
	SSair.StopLoadingMap()
	for(var/datum/space_level/level as anything in created)
		smooth_zlevel(level.z_value)
	log_game("Z-level [name] loaded at [x],[y],[first_level.z_value][depth > 1 ? " (этажей: [depth])" : ""]")
	on_map_loaded(first_level.z_value, parsed.bounds)
	for(var/datum/space_level/level as anything in created)
		level.template_load_complete = TRUE

	SSmapping.loading_template = previous_template
	return first_level

/// Разворачивает ztraits в набор трейтов на каждый этаж. Случаи различает ztraits[1]: у assoc-списка индекс отдаёт ключ, а не список.
/datum/map_template/proc/build_z_trait_sets(list/ztraits, depth)
	. = list()
	if(!length(ztraits))
		for(var/index in 1 to depth)
			. += list(list(ZTRAIT_AWAY = TRUE))
		return

	if(islist(ztraits[1]))
		for(var/index in 1 to depth)
			var/list/level_traits = (index <= length(ztraits)) ? ztraits[index] : ztraits[length(ztraits)]
			. += list(level_traits.Copy())
		return

	for(var/index in 1 to depth)
		. += list(ztraits.Copy())

/// Сцепляет соседние этажи шаблона в связку.
/datum/map_template/proc/link_template_stack(list/created)
	var/list/pairs = list()
	for(var/index in 1 to length(created) - 1)
		pairs += list(list(created[index], created[index + 1]))
	return SSmapping.link_z_level_pairs(pairs)

//Override for custom behavior
/datum/map_template/proc/on_map_loaded(z, list/bounds)
	loaded++

/**
  * Proc to trigger a load at a specific area. Calls on_map_loaded(T.z, loaded_bounds) afterwards.
  *
  * @params
  * * turf/T - Turf to load at
  * * centered - Center at T or load with the bottomright corner being at T
  * * orientation - SOUTH is default, anything else rotates the map to face it with the point of reference being the map itself is facing south by default. Cardinals only, don't be a 4head and put in multiple flags. It won't work or be pretty if you try.
  * * annihilate - Should we destroy stuff in our bounds while loading
  * * force_cache - Should we force the parsed shuttle to cache instead of being GC'd post loading if it wasn't going to be cached by default
  * * rotate_placement_to_orientation - Has no effect if centered. Should we rotate where we load it around the turf we're loading at? Used for stuff like engine submaps when the station is rotated.
  *
  */
/datum/map_template/proc/load(turf/T, centered = FALSE, orientation = SOUTH, annihilate = default_annihilate, force_cache = FALSE, rotate_placement_to_orientation = FALSE, no_changeturf_override = null)
	ensure_size()
	var/old_T = T
	if(centered)
		T = locate(T.x - round(((orientation & (NORTH|SOUTH))? width : height) / 2) , T.y - round(((orientation & (NORTH|SOUTH)) ? height : width) / 2) , T.z) // %180 catches East/West (90,270) rotations on true, North/South (0,180) rotations on false
	else if(rotate_placement_to_orientation && (orientation != SOUTH))
		var/newx = T.x
		var/newy = T.y
		if(orientation == NORTH)
			newx -= width
			newy -= height - 1
		else if(orientation == WEST)
			newy -= width
		else if(orientation == EAST)
			newx -= height - 1
		// eh let's not silently fail.
		if(!ISINRANGE(newx, 1, world.maxx) || !ISINRANGE(newy, 1, world.maxy))
			stack_trace("Warning: Rotation placed a map template load spot ([COORD(T)]) out of bounds of the game world. Clamping to world borders, this might cause issues.")
		T = locate(clamp(newx, 1, world.maxx), clamp(newy, 1, world.maxy), T.z)
	if(!T)
		return
	if(T.x+width-1 > world.maxx)
		return
	if(T.y+height-1 > world.maxy)
		return

	var/list/border = block(locate(max(T.x - 1, 1), max(T.y - 1, 1), T.z),
		locate(min(T.x + width + 1, world.maxx), min(T.y + height + 1, world.maxy), T.z))
	for(var/i in border)
		var/turf/turf_to_disable = i
		turf_to_disable.atmos_adjacent_turfs?.Cut()

	if(annihilate == MAP_TEMPLATE_ANNIHILATE_PRELOAD)
		annihilate_bounds(old_T, centered, orientation)

	// Accept cached maps, but don't save them automatically - we don't want
	// ruins clogging up memory for the whole round.
	var/is_cached = cached_map
	var/datum/parsed_map/parsed = is_cached
	if(!parsed)
		// Sampled only when the parse actually runs: now_ms() is a foreign call,
		// and the cached path would take then discard both samples on every load.
		var/parse_started_ms = SStick_spikes?.now_ms()
		var/parse_started_world_time = world.time
		parsed = get_cached_parsed_map(file(mappath)).copy()
		record_synchronous_map_phase("map parse", parse_started_ms, parse_started_world_time)
	parsed.template_host = src

	var/list/turf_blacklist = list()
	update_blacklist(T, turf_blacklist)

	cached_map = (force_cache || keep_cached_map) ? parsed : is_cached
	if(!parsed.modelCache)
		var/cache_started_ms = SStick_spikes?.now_ms()
		var/cache_started_world_time = world.time
		parsed.build_cache()
		record_synchronous_map_phase("map model cache", cache_started_ms, cache_started_world_time)
	// Пробуждения от смежности копятся до конца initTemplateBounds(): там геометрия готова.
	SSair.StartLoadingMap()
	var/list/bounds
	try
		if(!parsed.load(T.x, T.y, T.z, cropMap=TRUE, no_changeturf=(no_changeturf_override != null ? no_changeturf_override : (SSatoms.initialized == INITIALIZATION_INSSATOMS)), placeOnTop=TRUE, orientation = orientation, annihilate_tiles = (annihilate == MAP_TEMPLATE_ANNIHILATE_LOADING)))
			SSair.StopLoadingMap()
			return
		bounds = parsed.bounds
		if(!bounds)
			SSair.StopLoadingMap()
			return

		if(!SSmapping.loading_ruins) //Will be done manually during mapping ss init
			repopulate_sorted_areas()

		parsed.initTemplateBounds()
	catch(var/exception/load_error)
		SSair.StopLoadingMap()
		throw load_error
	SSair.StopLoadingMap()

	log_game("[name] loaded at [T.x],[T.y],[T.z]")
	on_map_loaded(T.z, parsed.bounds)

	return bounds

/datum/map_template/proc/update_blacklist(turf/T, list/input_blacklist)
	return

//This, get_affected_turfs, and load() calculations for bounds/center can probably be optimized. Later.
/datum/map_template/proc/annihilate_bounds(turf/origin, centered = FALSE, orientation = SOUTH)
	var/deleted_atoms = 0
	log_world("Annihilating objects in map loading location.")
	var/list/turfs_to_clean = get_affected_turfs(origin, centered, orientation)
	if(turfs_to_clean.len)
		var/list/kill_these = list()
		for(var/i in turfs_to_clean)
			var/turf/T = i
			kill_these += T.contents
		for(var/i in kill_these)
			qdel(i)
			CHECK_TICK
			deleted_atoms++
	log_world("Annihilated [deleted_atoms] objects.")

/datum/map_template/proc/post_load()
	return

//for your ever biggening badminnery kevinz000
//❤ - Cyberboss
/proc/load_new_z_level(file, name, orientation, list/ztraits)
	var/datum/map_template/template = new(file, name)
	return template.load_new_z(orientation, ztraits)

/datum/map_template/proc/get_affected_turfs(turf/T, centered = FALSE, orientation = SOUTH)
	ensure_size()
	var/turf/placement = T
	if(centered)
		var/turf/corner = locate(placement.x - round(((orientation & (NORTH|SOUTH))? width : height) / 2), placement.y - round(((orientation & (NORTH|SOUTH))? height : width) / 2), placement.z) // %180 catches East/West (90,270) rotations on true, North/South (0,180) rotations on false
		if(corner)
			placement = corner
	return block(placement, locate(placement.x + ((orientation & (NORTH|SOUTH)) ? width : height) - 1, placement.y + ((orientation & (NORTH|SOUTH))? height : width) - 1, placement.z))
