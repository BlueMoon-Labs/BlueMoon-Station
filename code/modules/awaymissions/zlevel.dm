/proc/gateway_destination_name_for_z(z)
	var/datum/space_level/level = SSmapping.get_level(z)
	return level?.name || AWAY_MISSION_NAME

/proc/away_map_display_name(map_path)
	var/name = map_path
	var/slash = findtext(name, "/")
	while(slash)
		name = copytext(name, slash + 1)
		slash = findtext(name, "/")
	var/dot = findtext(name, ".dmm")
	if(dot)
		name = copytext(name, 1, dot)
	return name

/proc/createRandomZlevel(name = AWAY_MISSION_NAME, list/traits = list(ZTRAIT_AWAY = TRUE), list/potential_levels = GLOB.potential_away_levels)
	if(GLOB.random_zlevels_generated[name])
		stack_trace("[name] level already generated.")
		return
	if(!length(potential_levels))
		if(name == VIRT_REALITY_NAME)
			log_world("VR: нет доступных карт для загрузки.")
			return
		stack_trace("No potential [name] level to load has been found.")
		return

	var/start_time = REALTIMEOFDAY
	var/map = pick(potential_levels)
	var/is_away = (name == AWAY_MISSION_NAME)
	var/is_vr = (name == VIRT_REALITY_NAME)
	if(is_away)
		name = away_map_display_name(map)
	var/z_value
	if(is_away)
		// Away идёт через штатный путь миссии и map_template/load_new_z(),
		// чтобы SSatoms, SSair и SSlighting увидели атомы нового z-уровня.
		z_value = load_away_mission(map, level_name = name, ztraits = traits, centered = TRUE)
	else
		// traits только именованным: третий позиционный у load_new_z_level - это ориентация.
		var/datum/space_level/level = load_new_z_level(map, name, ztraits = traits)
		z_value = level?.z_value
	if(!z_value)
		INIT_ANNOUNCE("Failed to load [name]! map filepath: [map]!")
		return
	INIT_ANNOUNCE("Loaded [name] in [(REALTIMEOFDAY - start_time)/10]s!")
	GLOB.random_zlevels_generated[name] = TRUE
	if(is_vr)
		GLOB.roundstart_vr_loaded = TRUE
	else if(is_away)
		GLOB.roundstart_away_loaded = TRUE
	return z_value

/// Загружает случайную away-миссию: в фоне по старту раунда или резервно при обращении к вратам.
/proc/ensure_away_mission_loaded()
	if(!CONFIG_GET(flag/roundstart_away))
		return FALSE
#ifdef LOWMEMORYMODE
	return FALSE
#else
	while(TRUE)
		if(GLOB.roundstart_away_loaded)
			return TRUE
		if(GLOB.random_zlevel_loading)
			UNTIL(!GLOB.random_zlevel_loading)
			continue
		// Загрузка уступает тик, поэтому второй вызов во время неё обязан дождаться
		// окончания и только потом решать, можно ли обновлять интерфейс.
		GLOB.random_zlevel_loading = TRUE
		var/loaded
		try
			loaded = createRandomZlevel()
		catch(var/exception/run_error)
			GLOB.random_zlevel_loading = FALSE
			GLOB.roundstart_away_loaded = FALSE
			throw run_error
		if(!loaded)
			GLOB.roundstart_away_loaded = FALSE
		GLOB.random_zlevel_loading = FALSE
		return loaded ? TRUE : FALSE
#endif

/// Загружает VR-уровень по первому вхождению в VR-кровать, а не на старте раунда.
/proc/ensure_vr_level_loaded()
	if(!CONFIG_GET(flag/roundstart_vr))
		return FALSE
#ifdef LOWMEMORYMODE
	return FALSE
#else
	while(TRUE)
		if(GLOB.roundstart_vr_loaded)
			return TRUE
		if(GLOB.random_zlevel_loading)
			UNTIL(!GLOB.random_zlevel_loading)
			continue
		GLOB.random_zlevel_loading = TRUE
		to_chat(world, span_boldannounce("Загрузка виртуальной реальности..."))
		var/loaded
		try
			loaded = createRandomZlevel(VIRT_REALITY_NAME, list(ZTRAIT_AWAY = TRUE, ZTRAIT_VR = TRUE), GLOB.potential_vr_levels)
		catch(var/exception/run_error)
			GLOB.random_zlevel_loading = FALSE
			GLOB.roundstart_vr_loaded = FALSE
			throw run_error
		if(!loaded)
			GLOB.roundstart_vr_loaded = FALSE
		else
			to_chat(world, span_boldannounce("Виртуальная реальность загружена."))
		GLOB.random_zlevel_loading = FALSE
		return loaded ? TRUE : FALSE
#endif

/proc/load_away_mission(mission_file, existing_z = null, level_name = null, list/ztraits = null, centered = FALSE)
	var/datum/map_template/away_mission = new(mission_file, level_name)
	if(existing_z)
		away_mission.load(locate(1, 1, existing_z), centered = FALSE)
		return existing_z

	var/datum/space_level/level = away_mission.load_new_z(ztraits = ztraits, centered = centered)
	return level?.z_value

/obj/effect/landmark/awaystart
	name = "away mission spawn"
	desc = "Randomly picked away mission spawn points."
	var/id
	var/delay = TRUE // If the generated destination should be delayed by configured gateway delay

/obj/effect/landmark/awaystart/Initialize(mapload)
	. = ..()
	var/turf/spawn_turf = get_turf(src)
	var/datum/gateway_destination/point/current
	for(var/datum/gateway_destination/possible as anything in GLOB.gateway_destinations)
		if(!istype(possible, /datum/gateway_destination/point))
			continue
		var/datum/gateway_destination/point/point_destination = possible
		if(point_destination.id == id)
			current = point_destination
			break
	if(!current)
		current = new
		current.id = id
		if(delay)
			current.wait = CONFIG_GET(number/gateway_delay)
		GLOB.gateway_destinations += current
	if(!id)
		current.name = gateway_destination_name_for_z(spawn_turf.z)
	current.target_turfs += get_turf(src)
	sync_away_gateway_calibration_wait(spawn_turf.z)

/obj/effect/landmark/awaystart/nodelay
	delay = FALSE

/// Away /gateway/away destinations must respect the same calibration delay as awaystarts on that z-level.
/proc/sync_away_gateway_calibration_wait(z)
	if(!z)
		return
	var/wait = CONFIG_GET(number/gateway_delay)
	for(var/datum/gateway_destination/possible as anything in GLOB.gateway_destinations)
		if(!istype(possible, /datum/gateway_destination/point))
			continue
		var/datum/gateway_destination/point/point_destination = possible
		var/found = FALSE
		for(var/turf/T as anything in point_destination.target_turfs)
			if(T?.z == z)
				wait = point_destination.wait
				found = TRUE
				break
		if(found)
			break
	for(var/datum/gateway_destination/possible_gateway as anything in GLOB.gateway_destinations)
		if(!istype(possible_gateway, /datum/gateway_destination/gateway))
			continue
		var/datum/gateway_destination/gateway/GD = possible_gateway
		var/obj/machinery/gateway/G = GD.target_gateway
		if(!G || G.z != z)
			continue
		GD.wait = wait

/proc/generateMapList(filename, skip_missing = FALSE)
	. = list()
	var/list/Lines = world.file2list(filename)

	if(!Lines.len)
		return
	for (var/t in Lines)
		if (!t)
			continue

		t = trim(t)
		if (length(t) == 0)
			continue
		else if (t[1] == "#")
			continue

		var/pos = findtext(t, " ")
		var/name = null

		if (pos)
			name = lowertext(copytext(t, 1, pos))

		else
			name = lowertext(t)

		if (!name)
			continue

		// Старые vr_config могут ссылаться на удалённые встроенные карты.
		// Не фильтруем по каталогу: существующие пользовательские карты допустимы.
		if(skip_missing && !fexists(t))
			log_world("Пропущена отсутствующая карта из [filename]: [t]")
			continue
		. += t
