/// Тесты цепочки радиационного заражения.
/// Перф-инвариант: вторичное заражение (от волны) не должно порождать новое заражение -
/// иначе цепь "волна -> предмет -> волна" самоподдерживается быстрее полураспада, и комната
/// с сильным источником (реактор) превращается в вечный фонтан волн и компонентов.
/datum/unit_test/radiation_contamination

/datum/unit_test/radiation_contamination/proc/collect_rad_waves()
	var/list/waves = list()
	for(var/datum/thing in SSradiation.processing)
		if(istype(thing, /datum/radiation_wave))
			waves += thing
	return waves

/datum/unit_test/radiation_contamination/Run()
	var/turf/spot = run_loc_floor_bottom_left
	var/obj/item/wrench/first = new(spot)
	var/obj/item/wrench/second = new(spot)
	var/list/spawned_waves = list()

	// 1. Волна с can_contaminate=FALSE облучает, но не заражает
	var/datum/radiation_wave/no_contam_wave = new(first, NORTH, 1000, RAD_DISTANCE_COEFFICIENT, FALSE)
	spawned_waves += no_contam_wave
	no_contam_wave.radiate(list(second), 1000)
	TEST_ASSERT_NULL(second.GetComponent(/datum/component/radioactive), "Волна с can_contaminate=FALSE заразила предмет")

	// 2. Заражающая волна создаёт компонент, и этот компонент сам НЕ заражающий
	var/datum/radiation_wave/contam_wave = new(first, NORTH, 1000, RAD_DISTANCE_COEFFICIENT, TRUE)
	spawned_waves += contam_wave
	contam_wave.radiate(list(second), 1000)
	var/datum/component/radioactive/contamination = second.GetComponent(/datum/component/radioactive)
	TEST_ASSERT_NOTNULL(contamination, "Волна с can_contaminate=TRUE не заразила предмет")
	var/expected_strength = (1000 - RAD_MINIMUM_CONTAMINATION) * RAD_CONTAMINATION_STR_COEFFICIENT
	TEST_ASSERT_EQUAL(contamination.strength, expected_strength, "Сила вторичного заражения посчитана неверно")
	TEST_ASSERT(!contamination.can_contaminate, "Вторичное заражение от волны снова заражающее: цепь волн самоподдерживается")

	// 3. Повторная волна послабее не сбрасывает силу вниз и не включает заражаемость
	contam_wave.radiate(list(second), 500)
	TEST_ASSERT_EQUAL(contamination.strength, expected_strength, "Повторное заражение слабее сбросило силу вниз")
	TEST_ASSERT(!contamination.can_contaminate, "Повторное заражение включило заражаемость обратно")

	// 4. radiation_pulse пробрасывает can_contaminate в создаваемые волны
	var/list/waves_before = collect_rad_waves()
	radiation_pulse(first, 1000, RAD_DISTANCE_COEFFICIENT, FALSE, FALSE)
	var/list/created = collect_rad_waves() - waves_before
	TEST_ASSERT_EQUAL(length(created), 4, "Пульс 1000 не создал 4 волны (создано [length(created)])")
	for(var/datum/radiation_wave/wave as anything in created)
		TEST_ASSERT(!wave.can_contaminate, "radiation_pulse не пробросил can_contaminate=FALSE в волну")
	spawned_waves += created

	// 5. Пульс слабее порога заражения волн не создаёт вообще
	waves_before = collect_rad_waves()
	radiation_pulse(first, RAD_MINIMUM_CONTAMINATION - 100)
	TEST_ASSERT_EQUAL(length(collect_rad_waves() - waves_before), 0, "Пульс ниже RAD_MINIMUM_CONTAMINATION создал волны")

	// Уборка: волны сами по себе, компоненты уйдут с предметами
	for(var/datum/radiation_wave/wave as anything in spawned_waves)
		qdel(wave)
	qdel(first)
	qdel(second)

/// Радиоактивные предметы с работающим свечением освобождаются без harddel.
/datum/unit_test/radioactive_parent_gc
	parent_type = /datum/unit_test/gc_rewrite_base

/datum/unit_test/radioactive_parent_gc/proc/create_and_delete(source_type)
	var/atom/movable/source = new source_type(run_loc_floor_bottom_left)
	if(istype(source, /obj/item/stock_parts/cell))
		var/obj/item/stock_parts/cell/cell = source
		cell.process()
	var/datum/component/radioactive/contamination = source.GetComponent(/datum/component/radioactive)
	TEST_ASSERT_NOTNULL(contamination, "У [source_type] нет радиоактивного компонента")
	contamination.glow_loop(source)
	qdel(source)

/datum/unit_test/radioactive_parent_gc/Run()
	configure_immediate_gc()
	var/list/source_types = list(/obj/item/nuke_core, /obj/item/fuel_rod/plutonium, /obj/item/stock_parts/cell/bluespacereactor, /obj/structure/reagent_dispensers/urbanismbarrel/radium)
	for(var/source_type in source_types)
		create_and_delete(source_type)
	run_gc_fire_cycles(3, yield_for_gc = TRUE)
	for(var/source_type in source_types)
		var/datum/qdel_item/item = SSgarbage.GetOrCreateItem(source_type)
		TEST_ASSERT_EQUAL(item.hard_deletes, 0, "[source_type] потребовал harddel")
		TEST_ASSERT_EQUAL(item.failures, 0, "[source_type] остался жив после qdel")

/// Живые волна и загрязнение не удерживают удалённый источник излучения.
/datum/unit_test/radioactive_source_gc
	parent_type = /datum/unit_test/gc_rewrite_base
	var/obj/item/contaminated
	var/datum/radiation_wave/wave

/datum/unit_test/radioactive_source_gc/proc/create_and_delete_source()
	var/obj/item/wrench/source = new(run_loc_floor_bottom_left)
	contaminated = allocate(/obj/item)
	wave = new(source, NORTH, 1000, RAD_DISTANCE_COEFFICIENT, TRUE)
	STOP_PROCESSING(SSradiation, wave)
	wave.radiate(list(contaminated), 1000)
	TEST_ASSERT_NOTNULL(contaminated.GetComponent(/datum/component/radioactive), "Волна не заразила предмет")
	var/datum/component/radioactive/contamination = contaminated.GetComponent(/datum/component/radioactive)
	TEST_ASSERT_EQUAL(contamination.source_name, "[source]", "Имя источника должно сохраниться для лога")
	qdel(source)

/datum/unit_test/radioactive_source_gc/Run()
	configure_immediate_gc()
	create_and_delete_source()
	run_gc_fire_cycles(3, yield_for_gc = TRUE)
	var/datum/qdel_item/item = SSgarbage.GetOrCreateItem(/obj/item/wrench)
	TEST_ASSERT_EQUAL(item.hard_deletes, 0, "Волна или загрязнение удерживают источник")
	TEST_ASSERT_EQUAL(item.failures, 0, "Источник остался жив после qdel")
	qdel(wave)
	wave = null
	contaminated = null

/datum/station_trait/radiation_contamination/unit_test
	trait_to_give = null
	trait_flags = STATION_TRAIT_ABSTRACT

/area/hallway/reactor_leak_test
	requires_power = FALSE
	dynamic_lighting = DYNAMIC_LIGHTING_DISABLED

/area/reactor_leak_test_room
	requires_power = FALSE
	dynamic_lighting = DYNAMIC_LIGHTING_DISABLED

/// Коридорные точки на карте входят в общий лимит, а свободные комнаты всё равно получают груз.
/datum/unit_test/radiation_trait_hallway_limit
	var/datum/turf_reservation/test_reservation
	var/datum/space_level/test_level
	var/list/previous_level_traits
	var/datum/station_trait/radiation_contamination/leak

/datum/unit_test/radiation_trait_hallway_limit/Destroy()
	if(previous_level_traits)
		test_level.traits = previous_level_traits
	if(!QDELETED(leak))
		leak.revert()
	QDEL_NULL(test_reservation)
	return ..()

/datum/unit_test/radiation_trait_hallway_limit/Run()
	// За стеновым кордоном: восемь колонок коридора и одна колонка комнаты по семь клеток.
	test_reservation = SSmapping.RequestBlockReservation(11, 9, border_type_override = /turf/closed/wall)
	TEST_ASSERT_NOTNULL(test_reservation, "Для проверки лимита нужна отдельная арена")
	var/list/corner = test_reservation.bottom_left_coords
	test_level = SSmapping.get_level(corner[3])
	previous_level_traits = test_level.traits
	test_level.traits = previous_level_traits.Copy()
	test_level.traits[ZTRAIT_STATION] = TRUE

	var/area/hallway/reactor_leak_test/hallway = new
	var/area/reactor_leak_test_room/room = new
	allocated += list(hallway, room)
	for(var/turf/open/space/tile in test_reservation.reserved_turfs)
		var/turf/site = tile.ChangeTurf(/turf/open/floor/plasteel)
		var/area/destination = (site.x == corner[1] + 1) ? room : hallway
		destination.contents += site

	var/turf/landmark_site = locate(corner[1] + 2, corner[2] + 1, corner[3])
	var/obj/effect/landmark/event_spawn/mark = allocate(/obj/effect/landmark/event_spawn, landmark_site)
	leak = new /datum/station_trait/radiation_contamination/unit_test
	leak.scatter_contamination(list(mark), list(hallway.type, room.type))

	var/list/sources_by_area = list()
	for(var/datum/weakref/source_ref as anything in leak.contamination_atoms)
		var/obj/source = source_ref.resolve()
		if(source && !istype(source, /obj/item/nuke_core_container))
			sources_by_area[get_area(source)] += 1
	TEST_ASSERT(locate(/obj/structure/reagent_dispensers/urbanismbarrel/radium/reactor_leak) in landmark_site, "Событие должно разместить источник в точке карты")
	TEST_ASSERT_EQUAL(sources_by_area[hallway], 48, "Точка карты и дополнительный груз должны вместе уложиться в лимит коридоров")
	TEST_ASSERT_EQUAL(sources_by_area[room], 7, "После заполнения коридоров груз должен попасть в комнату")

/// Черта заражения не удерживает удалённые предметы до своей отмены.
/datum/unit_test/radiation_trait_payload_gc
	parent_type = /datum/unit_test/gc_rewrite_base
	var/datum/station_trait/radiation_contamination/trait

/datum/unit_test/radiation_trait_payload_gc/proc/delete_payloads()
	var/list/source_types = list()
	for(var/datum/weakref/source_ref as anything in trait.contamination_atoms)
		var/obj/source = source_ref.resolve()
		source_types += source.type
		qdel(source)
	return source_types

/datum/unit_test/radiation_trait_payload_gc/Run()
	configure_immediate_gc()
	trait = new /datum/station_trait/radiation_contamination/unit_test
	for(var/payload in 0 to 6)
		var/turf/site = payload == 1 ? run_loc_floor_top_right : run_loc_floor_bottom_left
		trait.spawn_contamination_payload(site, payload)
	TEST_ASSERT_EQUAL(length(trait.contamination_atoms), 8, "Черта должна учитывать все источники и контейнер ядра")
	var/list/source_types = delete_payloads()
	run_gc_fire_cycles(3, yield_for_gc = TRUE)
	for(var/source_type in source_types)
		var/datum/qdel_item/item = SSgarbage.GetOrCreateItem(source_type)
		TEST_ASSERT_EQUAL(item.hard_deletes, 0, "Черта удерживает [source_type]")
		TEST_ASSERT_EQUAL(item.failures, 0, "Предмет черты [source_type] не освободился")
	qdel(trait)
	trait = null

/// Отмена черты удаляет оставшиеся предметы и пропускает уже удалённые.
/datum/unit_test/radiation_trait_revert/Run()
	var/datum/station_trait/radiation_contamination/trait = allocate(/datum/station_trait/radiation_contamination/unit_test)
	for(var/payload in 0 to 6)
		var/turf/site = payload == 1 ? run_loc_floor_top_right : run_loc_floor_bottom_left
		trait.spawn_contamination_payload(site, payload)
	var/list/sources = list()
	for(var/datum/weakref/source_ref as anything in trait.contamination_atoms)
		sources += source_ref.resolve()
	qdel(sources[1])
	trait.revert()
	for(var/atom/source as anything in sources)
		TEST_ASSERT(QDELETED(source), "Отмена черты не удалила [source.type]")
	TEST_ASSERT_EQUAL(length(trait.contamination_atoms), 0, "Отмена черты должна очистить список")
	TEST_ASSERT(!(locate(/obj/item/reactor_leak_sample) in run_loc_floor_top_right), "Отмена черты не должна создавать образец отходов")

/// Груз с утечки принимается обычным снабжением, в том числе ядро в защитном контейнере.
/datum/unit_test/radiation_trait_cargo/Run()
	var/datum/station_trait/radiation_contamination/trait = allocate(/datum/station_trait/radiation_contamination/unit_test)
	var/obj/effect/decal/nuclear_waste/waste = trait.spawn_contamination_payload(run_loc_floor_top_right, 1)
	TEST_ASSERT_NOTNULL(waste, "Подтёк должен появиться на свободном полу")
	waste.clear_waste()
	TEST_ASSERT(QDELETED(waste), "При сборе подтёк должен исчезнуть")
	var/obj/item/reactor_leak_sample/sample = locate() in run_loc_floor_top_right
	TEST_ASSERT_NOTNULL(sample, "После уборки должен остаться образец для экспорта")
	allocated += sample

	var/turf/site = run_loc_floor_bottom_left
	var/obj/barrel = trait.spawn_contamination_payload(site, 0)
	TEST_ASSERT_NOTNULL(barrel, "Бочка должна появиться на свободном полу")
	TEST_ASSERT(!barrel.anchored, "Радиевую бочку нужно доставить на шаттл снабжения")
	var/obj/item/nuke_core/core = trait.spawn_contamination_payload(site, 2)
	TEST_ASSERT_NOTNULL(core, "Ядро должно появиться на свободном полу")
	var/datum/component/radioactive/core_radiation = core.GetComponent(/datum/component/radioactive)
	TEST_ASSERT_NOTNULL(core_radiation, "Ядро из груза должно излучать радиацию")
	TEST_ASSERT_EQUAL(core_radiation.strength, 2400, "У ядра из груза должна быть повышенная радиоактивность")
	var/obj/item/nuke_core_container/nt/container = locate() in site
	TEST_ASSERT_NOTNULL(container, "Рядом с ядром должен лежать защитный контейнер")
	TEST_ASSERT(container.load(core), "Контейнер должен принимать ядро из реакторного груза")
	var/obj/cell = trait.spawn_contamination_payload(site, 3)
	var/obj/plutonium_rod = trait.spawn_contamination_payload(site, 4)
	var/datum/component/radioactive/rod_radiation = plutonium_rod?.GetComponent(/datum/component/radioactive)
	TEST_ASSERT_NOTNULL(rod_radiation, "Плутониевый стержень из груза должен излучать радиацию")
	TEST_ASSERT_EQUAL(rod_radiation.strength, 3000, "У плутониевого стержня из груза должна быть повышенная радиоактивность")
	var/obj/uranium_rod = trait.spawn_contamination_payload(site, 5)
	var/obj/fragment = trait.spawn_contamination_payload(site, 6)
	var/datum/component/radioactive/fragment_radiation = fragment?.GetComponent(/datum/component/radioactive)
	TEST_ASSERT_NOTNULL(fragment_radiation, "Обломок защитного экрана должен излучать радиацию")
	var/list/cargo_items = list(barrel, container, cell, plutonium_rod, uranium_rod, fragment, sample)
	var/list/expected_values = list(125, 160, 60, 125, 125, 75, 40)
	for(var/index in 1 to length(cargo_items))
		var/obj/cargo = cargo_items[index]
		TEST_ASSERT_NOTNULL(cargo, "Все типы груза должны появиться на полу")
		var/datum/export_report/report = export_item_and_contents(cargo, EXPORT_CARGO, dry_run = TRUE)
		var/cargo_value = econ_export_report_value(report)
		qdel(report)
		TEST_ASSERT_EQUAL(cargo_value, expected_values[index], "[cargo] должен приниматься по тарифу утилизации реакторного груза")

	for(var/supply_type in list(/obj/item/broom/liquidator, /obj/item/tank/internals/doubleoxygen, /obj/item/tank/internals/plasmamandouble))
		var/obj/supply = allocate(supply_type)
		var/datum/export_report/report = export_item_and_contents(supply, EXPORT_CARGO, dry_run = TRUE)
		var/supply_value = econ_export_report_value(report)
		qdel(report)
		TEST_ASSERT(supply_value > 0, "[supply] должен приниматься обычным снабжением")
	trait.revert()

/// Россыпь заражённых предметов не глушит волны двигателя: кап волн действует только на пульсы заражения.
/datum/unit_test/radiation_cap_spares_direct_sources

/datum/unit_test/radiation_cap_spares_direct_sources/Run()
	var/obj/item/wrench/source = allocate(/obj/item/wrench, run_loc_floor_bottom_left)
	var/list/fillers = list()
	for(var/i in 1 to RAD_MAX_PROCESSING + 1)
		var/datum/filler = new
		fillers += filler
		SSradiation.processing += filler
	var/list/waves_before = SSradiation.processing.Copy()
	radiation_pulse(source, 1000)
	var/list/direct_waves = SSradiation.processing - waves_before
	var/direct_count = length(direct_waves)
	SSradiation.processing -= fillers
	QDEL_LIST(fillers)
	QDEL_LIST(direct_waves)
	TEST_ASSERT_EQUAL(direct_count, 4, "Двести с лишним заражённых предметов в processing заглушили волны прямого источника")

	var/saved_waves = SSradiation.active_waves
	SSradiation.active_waves = RAD_MAX_PROCESSING
	waves_before = SSradiation.processing.Copy()
	radiation_pulse(source, 1000, from_contamination = TRUE)
	var/list/contamination_waves = SSradiation.processing - waves_before
	radiation_pulse(source, 1000)
	var/list/engine_waves = SSradiation.processing - waves_before - contamination_waves
	var/contamination_count = length(contamination_waves)
	var/engine_count = length(engine_waves)
	SSradiation.active_waves = saved_waves + contamination_count + engine_count
	QDEL_LIST(contamination_waves)
	QDEL_LIST(engine_waves)
	TEST_ASSERT_EQUAL(contamination_count, 0, "Пульс заражённого предмета создал волны сверх капа")
	TEST_ASSERT_EQUAL(engine_count, 4, "Кап волн заглушил прямой источник")
