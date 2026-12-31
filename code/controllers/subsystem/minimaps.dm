SUBSYSTEM_DEF(minimaps)
	name = "Minimaps"
	flags = SS_NO_FIRE
	// Спрайты должны получить сглаживание до построения миникарты.
	init_order = INIT_ORDER_ICON_SMOOTHING - 1
	var/list/station_minimaps = list()
	var/datum/minimap_group/station_minimap = null
	/// Идёт фоновая или синхронная сборка миникарт.
	var/building = FALSE
	/// Сборка уже запрошена (в фоне или синхронно в тестах).
	var/build_requested = FALSE
	/// Текущая сборка идёт в фоне и должна уступать тик по своему бюджету.
	var/background_build = FALSE

/datum/controller/subsystem/minimaps/Initialize()
	if(!CONFIG_GET(flag/minimaps_enabled))
		to_chat(world, span_boldwarning("Генерация миникарт отключена."))
		return ..()
#ifdef UNIT_TESTS
	build_requested = TRUE
	build_minimaps()
#else
	RegisterSignal(SSticker, COMSIG_TICKER_ROUND_STARTING, PROC_REF(on_round_start))
#endif
	// В обычном мире сборка переносится в фон по старту раунда (on_round_start).
	return ..()

/// Запускает фоновую сборку миникарт по старту раунда, без сна в обработчике сигнала.
/datum/controller/subsystem/minimaps/proc/on_round_start()
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(start_background_build_after_round_start))

/datum/controller/subsystem/minimaps/proc/start_background_build_after_round_start()
	UNTIL(SSticker.current_state == GAME_STATE_PLAYING)
	start_background_build()

/// Запускает фоновую сборку миникарт по старту раунда.
/datum/controller/subsystem/minimaps/proc/start_background_build()
	if(!CONFIG_GET(flag/minimaps_enabled) || build_requested || building)
		return
	build_requested = TRUE
	background_build = TRUE
	INVOKE_ASYNC(src, PROC_REF(build_minimaps))

/datum/controller/subsystem/minimaps/proc/build_minimaps()
	building = TRUE
	try
		build_minimaps_inner()
	catch(var/exception/build_error)
		building = FALSE
		background_build = FALSE
		throw build_error
	building = FALSE
	background_build = FALSE

/datum/controller/subsystem/minimaps/proc/build_minimaps_inner()
	var/datum/asset/simple/nanomaps/nanomaps = get_asset_datum(/datum/asset/simple/nanomaps)
	var/list/station_maps = list()
	var/list/station_sources = list()
	var/list/map_files = islist(SSmapping.config.map_file) ? SSmapping.config.map_file : list(SSmapping.config.map_file)
	for(var/map_file in map_files)
		var/list/file_maps = nanomaps.map_data["[SSmapping.config.map_path]/[map_file]"]
		if(file_maps)
			station_maps += file_maps
			station_sources += read_source_features("_maps/[SSmapping.config.map_path]/[map_file]")
	// Собираем список локально и публикуем целиком: игроки не должны видеть половину этажей.
	var/list/built_maps = list()
	for(var/z in SSmapping.levels_by_trait(ZTRAIT_STATION))
		var/station_index = SSmapping.z_to_station_z_index["[z]"]
		var/list/stack = SSmapping.get_connected_levels(z)
		// В LOWMEMORYMODE PNG не собираются: остаётся старая раскраска зон.
		if(!station_index || station_index > length(station_maps))
			log_mapping("Для станционного z=[z] не найдена миникарта NanoMap, строится схема зон.")
			built_maps += new /datum/minimap(z, name = "Этаж [stack.Find(z)]", autocrop = FALSE, area_colors = TRUE)
			continue
		var/list/map_data = station_maps[station_index]
		var/datum/asset_cache_item/map_asset = nanomaps.assets[map_data["asset"]]
		built_maps += new /datum/minimap(z, x2 = map_data["width"], y2 = map_data["height"], name = "Этаж [stack.Find(z)]", autocrop = FALSE, source_icon = map_asset.resource, area_colors = TRUE, source_tiles = station_sources[station_index])

	// Общая рамка: этажи одной станции совпадают по координатам и масштабу
	var/crop_x1 = world.maxx
	var/crop_y1 = world.maxy
	var/crop_x2 = 1
	var/crop_y2 = 1
	for(var/datum/minimap/floor_map as anything in built_maps)
		if(floor_map.minx > floor_map.maxx)
			continue
		crop_x1 = min(crop_x1, floor_map.minx)
		crop_y1 = min(crop_y1, floor_map.miny)
		crop_x2 = max(crop_x2, floor_map.maxx)
		crop_y2 = max(crop_y2, floor_map.maxy)
	if(crop_x1 > crop_x2)
		crop_x1 = 1
		crop_y1 = 1
		crop_x2 = world.maxx
		crop_y2 = world.maxy
	for(var/datum/minimap/floor_map as anything in built_maps)
		floor_map.finalize(crop_x1, crop_y1, crop_x2, crop_y2)

	var/datum/minimap_group/group = new(built_maps, "Карта станции")
	station_minimaps = built_maps
	station_minimap = group
	if(length(station_minimaps) && SStgui && length(SStgui.open_uis))
		INVOKE_ASYNC(src, PROC_REF(notify_ui_consumers))

/// Список ассетов всех этажей станции для интерфейсов с миникартой.
/datum/controller/subsystem/minimaps/proc/map_asset_names()
	var/list/map_assets = list()
	for(var/datum/minimap/floor_map as anything in station_minimaps)
		map_assets += "minimap-[floor_map.id].png"
		if(floor_map.department_map_icon)
			map_assets += "minimap-[floor_map.id]-departments.png"
	return map_assets

/// Досылает новые ассеты миникарт и обновляет статические данные уже открытых интерфейсов.
/datum/controller/subsystem/minimaps/proc/notify_ui_consumers()
	if(!SStgui)
		return
	for(var/datum/tgui/ui as anything in SStgui.open_uis.Copy())
		notify_ui_consumer(ui)

// Досылка нужна и окну, которое зарегистрировалось уже после публикации карт.
/datum/controller/subsystem/minimaps/proc/notify_ui_consumer(datum/tgui/ui)
	if(!station_minimap || QDELETED(ui) || !ui.can_send_update())
		return
	var/datum/source = ui.src_object
	var/mob/user = ui.user
	ui.process_status()
	if(ui.status < UI_UPDATE || !source.update_minimap_assets(user))
		return
	user?.client?.browse_queue_flush()
	if(QDELETED(ui) || !ui.can_send_update() || ui.src_object != source || ui.user != user)
		return
	// Отправка ресурсов могла уступить тик, за это время доступ мог исчезнуть.
	ui.process_status()
	if(ui.status < UI_UPDATE)
		return
	if(ui.initialized)
		ui.send_full_update(force = TRUE, ignore_cooldown = TRUE)
	else
		ui.update_on_ready = TRUE

/// Обновляет ассеты миникарт в открытом интерфейсе потребителя.
/datum/proc/update_minimap_assets(mob/user)
	return FALSE

// Дополняем статический NanoMap геометрией того же DMM, без пещер и шаттлов другого запуска.
/datum/controller/subsystem/minimaps/proc/read_source_features(map_path)
	var/slice_started = TICK_USAGE_REAL
	// Только читаем DMM для геометрии миникарты; в общем кэше его держать незачем.
	var/datum/parsed_map/parsed = new /datum/parsed_map(file(map_path))
	var/list/models = parsed.build_cache()
	var/list/floors = list()
	for(var/datum/grid_set/grid as anything in parsed.gridSets)
		floors.len = max(length(floors), grid.zcrd)
		if(!floors[grid.zcrd])
			floors[grid.zcrd] = list()
		var/list/tiles = floors[grid.zcrd]
		var/y = grid.ycrd
		for(var/line in grid.gridLines)
			var/x = grid.xcrd
			for(var/position in 1 to length(line) step parsed.key_len)
				var/list/model = models[copytext(line, position, position + parsed.key_len)]
				tiles["[x],[y]"] = model
				x++
				y--
		slice_started = minimap_build_yield(slice_started)
	qdel(parsed)
	return floors
