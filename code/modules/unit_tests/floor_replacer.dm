/datum/unit_test/floor_replacer_storage/Run()
	var/obj/item/storage/floor_replacer/replacer = allocate(/obj/item/storage/floor_replacer, run_loc_floor_bottom_left)
	var/datum/component/storage/concrete/stack/storage = replacer.GetComponent(/datum/component/storage)
	for(var/index in 1 to 5)
		var/obj/item/stack/tile/tiles = allocate(/obj/item/stack/tile/plasteel, null, 60)
		TEST_ASSERT(SEND_SIGNAL(replacer, COMSIG_TRY_STORAGE_INSERT, tiles, null, TRUE), "Не удалось загрузить стопку [index]")
	TEST_ASSERT_EQUAL(storage.total_stack_amount(), 300, "Укладчик должен вмещать 300 плиток")
	TEST_ASSERT_EQUAL(length(replacer.contents), 5, "Одинаковые стопки не должны скрываться друг за другом")
	var/obj/item/stack/tile/extra = allocate(/obj/item/stack/tile/plasteel, null, 1)
	TEST_ASSERT(!SEND_SIGNAL(replacer, COMSIG_TRY_STORAGE_INSERT, extra, null, TRUE), "Нельзя загрузить 301-ю плитку")
	var/list/data = replacer.ui_data(null)
	var/list/stacks = data["stacks"]
	TEST_ASSERT_EQUAL(length(stacks), 5, "Интерфейс должен показывать каждую стопку")
	var/obj/item/stack/tile/first = replacer.find_tiles()
	TEST_ASSERT(replacer.use_tiles(60), "Не удалось израсходовать первую стопку")
	TEST_ASSERT(QDELETED(first), "Пустая стопка должна удаляться")
	var/obj/item/stack/tile/next = replacer.find_tiles()
	TEST_ASSERT(!QDELETED(next) && next != first, "Укладчик должен автоматически выбирать следующую подходящую стопку")
	TEST_ASSERT_EQUAL(storage.total_stack_amount(), 240, "Переход между стопками не должен менять расход")
	TEST_ASSERT(SEND_SIGNAL(replacer, COMSIG_TRY_STORAGE_INSERT, extra, null, TRUE), "После расхода плиток должно освобождаться место")

/datum/unit_test/floor_replacer_metal/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/obj/item/storage/floor_replacer/replacer = allocate(/obj/item/storage/floor_replacer, run_loc_floor_bottom_left)
	var/datum/component/storage/concrete/stack/storage = replacer.GetComponent(/datum/component/storage)
	var/obj/item/stack/sheet/metal/metal = allocate(/obj/item/stack/sheet/metal, null, 50)
	TEST_ASSERT(user.put_in_active_hand(metal, forced = TRUE), "Не удалось выдать металл")
	replacer.attackby(metal, user)
	TEST_ASSERT_EQUAL(storage.total_stack_amount(), 200, "Один лист должен давать четыре плитки")
	var/obj/item/stack/sheet/metal/second = allocate(/obj/item/stack/sheet/metal, null, 50)
	TEST_ASSERT(user.put_in_active_hand(second, forced = TRUE), "Не удалось выдать вторую стопку металла")
	replacer.attackby(second, user)
	TEST_ASSERT_EQUAL(storage.total_stack_amount(), 300, "Переработка не должна превышать вместимость")
	TEST_ASSERT_EQUAL(second.get_amount(), 25, "Неиспользованные листы должны оставаться в руке")
	replacer.attackby(second, user)
	TEST_ASSERT_EQUAL(second.get_amount(), 25, "Полный укладчик не должен поглощать металл")

/datum/unit_test/floor_replacer_terrain/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/obj/item/storage/floor_replacer/replacer = allocate(/obj/item/storage/floor_replacer, run_loc_floor_bottom_left)
	var/obj/item/stack/tile/tiles = allocate(/obj/item/stack/tile/plasteel, null, 20)
	TEST_ASSERT(SEND_SIGNAL(replacer, COMSIG_TRY_STORAGE_INSERT, tiles, null, TRUE), "Не удалось загрузить плитку")
	var/turf/target = get_step(run_loc_floor_bottom_left, EAST)
	var/target_x = target.x
	var/target_y = target.y
	var/target_z = target.z
	target = target.ChangeTurf(/turf/open/floor/plating)
	TEST_ASSERT(replacer.replace_floor(target, user), "Укладка на обшивку должна работать")
	TEST_ASSERT_EQUAL(tiles.get_amount(), 19, "Укладка на обшивку стоит одну плитку")
	target = locate(target_x, target_y, target_z)
	TEST_ASSERT(istype(target, /turf/open/floor/plasteel), "Должен появиться выбранный пол")
	TEST_ASSERT(!replacer.replace_floor(target, user), "Повторная укладка того же покрытия не должна тратить плитку")
	replacer.selected_style = /obj/item/stack/tile/plasteel/dark
	TEST_ASSERT(replacer.replace_floor(target, user), "Замена существующего покрытия должна работать")
	TEST_ASSERT_EQUAL(tiles.get_amount(), 18, "Замена стоит одну плитку")
	target = locate(target_x, target_y, target_z)
	TEST_ASSERT(istype(target, /turf/open/floor/plasteel/dark), "Должен появиться выбранный вариант покрытия")
	target = target.ChangeTurf(/turf/open/floor/plating/asteroid)
	TEST_ASSERT(replacer.replace_floor(target, user), "Укладка на грунт должна работать")
	TEST_ASSERT_EQUAL(tiles.get_amount(), 16, "Обшивка и покрытие на грунте стоят две плитки")
	target = locate(target_x, target_y, target_z)
	target = target.ChangeTurf(/turf/open/space)
	TEST_ASSERT(!replacer.replace_floor(target, user), "В пустом космосе нельзя создавать пол")
	var/obj/structure/lattice/support = allocate(/obj/structure/lattice, target)
	TEST_ASSERT(replacer.replace_floor(target, user), "На решётке в космосе можно создавать пол")
	TEST_ASSERT(QDELETED(support), "Решётка должна расходоваться на создание обшивки")
	TEST_ASSERT_EQUAL(tiles.get_amount(), 14, "На решётке расходуются две плитки")
	target = locate(target_x, target_y, target_z)
	target = target.ChangeTurf(/turf/open/floor/engine)
	TEST_ASSERT(!replacer.replace_floor(target, user), "Усиленный пол нельзя снимать укладчиком")
	TEST_ASSERT_EQUAL(tiles.get_amount(), 14, "Отказ не должен расходовать плитку")
	target = target.ChangeTurf(/turf/open/floor/plating/dirt)
	TEST_ASSERT(replacer.replace_floor(target, user), "Укладка на обычный грунт должна работать")
	TEST_ASSERT_EQUAL(tiles.get_amount(), 12, "Обшивка и покрытие на обычном грунте стоят две плитки")
	target = locate(target_x, target_y, target_z)
	TEST_ASSERT(istype(target, /turf/open/floor/plasteel/dark), "На обычном грунте должен появиться выбранный пол")
	TEST_ASSERT(!replacer.replace_floor(target, user), "Повторная укладка на покрытый грунт не должна тратить плитку")
	TEST_ASSERT_EQUAL(tiles.get_amount(), 12, "Совпадающий пол на грунте не должен расходовать плитку")

/datum/unit_test/floor_replacer_color
	var/tile_type = /obj/item/stack/tile/plasteel
	var/stock_color
	var/expected_color

/datum/unit_test/floor_replacer_color/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/obj/item/storage/floor_replacer/replacer = allocate(/obj/item/storage/floor_replacer, run_loc_floor_bottom_left)
	TEST_ASSERT(user.put_in_active_hand(replacer, forced = TRUE), "Не удалось выдать укладчик")
	var/obj/item/stack/tile/tiles = allocate(tile_type, null, 10)
	if(stock_color)
		tiles.add_atom_colour(stock_color, WASHABLE_COLOUR_PRIORITY)
	TEST_ASSERT(SEND_SIGNAL(replacer, COMSIG_TRY_STORAGE_INSERT, tiles, null, TRUE), "Не удалось загрузить плитку")
	var/turf/target = get_step(run_loc_floor_bottom_left, EAST)
	var/target_x = target.x
	var/target_y = target.y
	var/target_z = target.z
	target = target.ChangeTurf(/turf/open/floor/plating)
	TEST_ASSERT(replacer.replace_floor(target, user), "Укладка с исходным цветом должна работать")
	target = locate(target_x, target_y, target_z)
	TEST_ASSERT_EQUAL(target.atom_colours?[FIXED_COLOUR_PRIORITY], expected_color, "Пол должен получать исходный цвет покрытия")
	TEST_ASSERT(!replacer.replace_floor(target, user), "Совпадающий исходный цвет не должен вызывать замену пола")
	TEST_ASSERT_EQUAL(tiles.get_amount(), 9, "Совпадающее покрытие не должно расходовать плитку")
	replacer.tile_color = "#52B4E9"
	TEST_ASSERT(replacer.replace_floor(target, user), "Пользовательский цвет должен применяться к покрытию")
	target = locate(target_x, target_y, target_z)
	TEST_ASSERT_EQUAL(target.atom_colours?[FIXED_COLOUR_PRIORITY], "#52B4E9", "Пол должен получать пользовательский цвет")
	TEST_ASSERT(!replacer.replace_floor(target, user), "Совпадающий пользовательский цвет не должен вызывать замену пола")
	TEST_ASSERT_EQUAL(tiles.get_amount(), 8, "Окрашивание должно расходовать ровно одну плитку")
	var/datum/tgui/ui = allocate(/datum/tgui, user, replacer, "FloorReplacer")
	ui.status = UI_INTERACTIVE
	usr = user
	var/reset = replacer.ui_act("reset_color", list(), ui)
	usr = null
	TEST_ASSERT(reset, "Действие сброса цвета должно выполняться")
	TEST_ASSERT_NULL(replacer.tile_color, "Сброс должен убирать пользовательский цвет")
	TEST_ASSERT(replacer.replace_floor(target, user), "После сброса окрашенный пол должен заменяться")
	target = locate(target_x, target_y, target_z)
	TEST_ASSERT_EQUAL(target.atom_colours?[FIXED_COLOUR_PRIORITY], expected_color, "После сброса должен восстанавливаться исходный цвет покрытия")
	TEST_ASSERT(!replacer.replace_floor(target, user), "Повторная укладка после сброса не должна менять пол")
	TEST_ASSERT_EQUAL(tiles.get_amount(), 7, "Восстановление исходного цвета должно расходовать ровно одну плитку")

/datum/unit_test/floor_replacer_color/painted_stock
	stock_color = "#EFB341"
	expected_color = "#EFB341"

/datum/unit_test/floor_replacer_color/colored_type
	tile_type = /obj/item/stack/tile/fairygrass/red
	expected_color = "#ff3333"

/datum/unit_test/floor_replacer_decals/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/obj/item/storage/floor_replacer/replacer = allocate(/obj/item/storage/floor_replacer, run_loc_floor_bottom_left)
	var/obj/item/stack/tile/tiles = allocate(/obj/item/stack/tile/plasteel, null, 10)
	TEST_ASSERT(SEND_SIGNAL(replacer, COMSIG_TRY_STORAGE_INSERT, tiles, null, TRUE), "Не удалось загрузить плитку")
	var/obj/item/floor_replacer_upgrade/decals/disk = allocate(/obj/item/floor_replacer_upgrade/decals, null)
	TEST_ASSERT(user.put_in_active_hand(disk, forced = TRUE), "Не удалось выдать диск")
	replacer.attackby(disk, user)
	TEST_ASSERT(QDELETED(disk), "Установленный диск должен расходоваться")
	replacer.find_tiles()
	replacer.selected_style = /obj/item/stack/tile/plasteel/dark
	var/turf/target = get_step(run_loc_floor_bottom_left, EAST)
	var/target_x = target.x
	var/target_y = target.y
	var/target_z = target.z
	target = target.ChangeTurf(/turf/open/floor/plating)
	target = target.PlaceOnTop(/turf/open/floor/plasteel)
	target.AddElement(/datum/element/decal, 'icons/turf/decals.dmi', "tile_corner", NORTH, CLEAN_GOD, "#52B4E9", TURF_DECAL_LAYER, "Тестовая разметка", 110, FALSE, 2, -3)
	target.AddElement(/datum/element/decal, 'icons/turf/decals.dmi', "warningline", WEST, CLEAN_STRONG, "#EFB341", TURF_DECAL_LAYER)
	var/list/before = list()
	SEND_SIGNAL(target, COMSIG_TURF_GET_DECALS, before)
	TEST_ASSERT_EQUAL(length(before), 2, "Снимок должен включать обе декали")
	TEST_ASSERT(replacer.replace_floor(target, user), "Замена пола с диском сохранения должна работать")
	target = locate(target_x, target_y, target_z)
	var/list/after = list()
	SEND_SIGNAL(target, COMSIG_TURF_GET_DECALS, after)
	TEST_ASSERT_EQUAL(length(after), 2, "Диск должен сохранять все декоративные элементы")
	for(var/index in 1 to length(before))
		var/list/old_decal = before[index]
		var/list/new_decal = after[index]
		TEST_ASSERT_EQUAL(length(old_decal), length(new_decal), "Число свойств декали изменилось")
		for(var/argument in 1 to length(old_decal))
			TEST_ASSERT_EQUAL(old_decal[argument], new_decal[argument], "Диск изменил свойство [argument] декали [index]")
	replacer.upgrades = NONE
	replacer.selected_style = /obj/item/stack/tile/plasteel/white
	TEST_ASSERT(replacer.replace_floor(target, user), "Обычная замена пола должна работать")
	target = locate(target_x, target_y, target_z)
	var/list/without_disk = list()
	SEND_SIGNAL(target, COMSIG_TURF_GET_DECALS, without_disk)
	TEST_ASSERT_EQUAL(length(without_disk), 0, "Без диска прежние декали должны удаляться")

/datum/unit_test/floor_replacer_area
	var/area_dimension = 3

/datum/unit_test/floor_replacer_area/Run()
	// Резервация может наследовать основание космоса. Готовим пригодный для укладки настил.
	var/turf/last_tile = locate(run_loc_floor_bottom_left.x + area_dimension - 1, run_loc_floor_bottom_left.y + area_dimension - 1, run_loc_floor_bottom_left.z)
	for(var/turf/tile in block(run_loc_floor_bottom_left, last_tile))
		tile.ChangeTurf(/turf/open/floor/plating)
	var/offset = round((area_dimension - 1) / 2)
	var/turf/center = locate(run_loc_floor_bottom_left.x + offset, run_loc_floor_bottom_left.y + offset, run_loc_floor_bottom_left.z)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, center)
	user.see_in_dark = 8
	var/obj/item/storage/floor_replacer/replacer = allocate(/obj/item/storage/floor_replacer, center)
	var/obj/item/stack/tile/tiles = allocate(/obj/item/stack/tile/plasteel, null, 60)
	TEST_ASSERT(SEND_SIGNAL(replacer, COMSIG_TRY_STORAGE_INSERT, tiles, null, TRUE), "Не удалось загрузить плитку")
	var/disk_type = area_dimension == 3 ? /obj/item/floor_replacer_upgrade/area_3 : /obj/item/floor_replacer_upgrade/area_6
	var/obj/item/floor_replacer_upgrade/disk = allocate(disk_type, null)
	TEST_ASSERT(user.put_in_active_hand(disk, forced = TRUE), "Не удалось выдать диск области")
	replacer.attackby(disk, user)
	TEST_ASSERT(QDELETED(disk), "Диск области должен устанавливаться")
	TEST_ASSERT(user.put_in_active_hand(replacer, forced = TRUE), "Не удалось выдать укладчик")
	replacer.find_tiles()
	replacer.selected_style = /obj/item/stack/tile/plasteel/dark
	replacer.area_size = area_dimension
	TEST_ASSERT(replacer.CheckAttackCooldown(user, center), "Кулдаун не должен блокировать первый клик")
	replacer.afterattack(center, user, TRUE)
	var/datum/component/storage/concrete/stack/storage = replacer.GetComponent(/datum/component/storage)
	TEST_ASSERT_EQUAL(storage.total_stack_amount(), 60 - area_dimension * area_dimension, "Область [area_dimension]×[area_dimension] должна расходовать ровно одну плитку на клетку")
	var/changed = 0
	for(var/turf/open/floor/plasteel/dark/floor in range(4, center))
		changed++
	TEST_ASSERT_EQUAL(changed, area_dimension * area_dimension, "Клик должен менять ровно выбранную площадь")

/datum/unit_test/floor_replacer_area/six
	area_dimension = 6
