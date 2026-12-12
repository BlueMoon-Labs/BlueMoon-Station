/datum/unit_test/admin_portal_routes/Run()
	var/turf/first = run_loc_floor_bottom_left
	var/turf/second = get_step(first, EAST)
	var/turf/third = get_step(second, EAST)
	for(var/mode in list("one_way", "pair", "ring", "random"))
		var/datum/admin_portal_network/network = allocate(/datum/admin_portal_network)
		var/list/points = mode == "one_way" || mode == "pair" ? list(first, second) : list(first, second, third)
		TEST_ASSERT(network.open(points, mode, 0, "Тест", "unit test", force_teleport = TRUE), "Не создана сеть [mode]")
		var/obj/effect/portal/admin/entrance = network.portals[1]
		if(mode == "one_way")
			TEST_ASSERT_EQUAL(length(network.portals), 1, "Односторонний проход создал обратный портал")
		else if(mode == "random")
			TEST_ASSERT(entrance.get_link_target_turf() in list(second, third), "Случайная сеть выбрала собственный вход или чужую точку")
		else
			TEST_ASSERT_EQUAL(entrance.get_link_target_turf(), second, "Неверный первый переход [mode]")
			var/obj/effect/portal/admin/last = network.portals[length(network.portals)]
			TEST_ASSERT_EQUAL(last.get_link_target_turf(), first, "Не замкнута сеть [mode]")
		var/obj/item/toy/crayon/traveler = allocate(/obj/item/toy/crayon, first)
		TEST_ASSERT(entrance.teleport(traveler), "Не сработал переход [mode]")
		if(mode == "random")
			TEST_ASSERT(get_turf(traveler) in list(second, third), "Случайный переход не достиг выхода")
		else
			TEST_ASSERT_EQUAL(get_turf(traveler), second, "Прибытие вызвало повторный переход [mode]")
		var/list/created_portals = network.portals.Copy()
		qdel(entrance)
		TEST_ASSERT(QDELETED(network), "Удаление входа не закрыло сеть [mode]")
		TEST_ASSERT(!(network in GLOB.admin_portal_networks), "Удалённая сеть осталась в реестре")
		for(var/obj/effect/portal/admin/portal as anything in created_portals)
			TEST_ASSERT(QDELETED(portal), "Остался портал удалённой сети [mode]")
			TEST_ASSERT_NULL(portal.network, "Удалённый портал удерживает сеть")

/datum/unit_test/admin_portal_single_use/Run()
	var/turf/first = run_loc_floor_bottom_left
	var/turf/second = get_step(first, EAST)
	var/datum/admin_portal_network/network = allocate(/datum/admin_portal_network)
	TEST_ASSERT(network.open(list(first, second), "pair", 0, "Тест", "unit test", force_teleport = TRUE, new_single_use = TRUE), "Не создан одноразовый проход")
	var/obj/effect/portal/admin/entrance = network.portals[1]
	var/obj/item/toy/crayon/traveler = allocate(/obj/item/toy/crayon, first)
	TEST_ASSERT(entrance.teleport(traveler), "Одноразовый проход не перенёс предмет")
	TEST_ASSERT_EQUAL(get_turf(traveler), second, "Одноразовый проход перенёс не к выходу")
	TEST_ASSERT(QDELETED(network), "Одноразовая сеть не закрылась после успешного прохода")

/datum/unit_test/admin_portal_validation/Run()
	var/datum/admin_portal_network/network = allocate(/datum/admin_portal_network)
	var/turf/first = run_loc_floor_bottom_left
	var/turf/second = get_step(first, EAST)
	TEST_ASSERT(!network.open(list(first, first), "pair", 0, "Тест", "unit test"), "Приняты совпадающие точки")
	TEST_ASSERT(!network.open(list(first, second), "invalid", 0, "Тест", "unit test"), "Принята неизвестная схема")
	TEST_ASSERT(!network.open(list(first, second), "pair", -1, "Тест", "unit test"), "Принято отрицательное время жизни")
	TEST_ASSERT(!network.open(list(first), "pair", 0, "Тест", "unit test"), "Принята пара с одной точкой")
	TEST_ASSERT(!(network in GLOB.admin_portal_networks), "Ошибочное создание зарегистрировало сеть")

/datum/unit_test/admin_portal_spawn_delivery/Run()
	var/turf/destination = run_loc_floor_bottom_left
	var/obj/effect/admin_portal_staging/staging = allocate(/obj/effect/admin_portal_staging, destination)
	var/obj/effect/portal/admin_spawn/portal = allocate(/obj/effect/portal/admin_spawn, destination, 0, null, FALSE, destination)
	var/obj/item/toy/crayon/delivery = allocate(/obj/item/toy/crayon, staging)
	var/obj/item/toy/crayon/bystander = allocate(/obj/item/toy/crayon, get_step(destination, EAST))
	TEST_ASSERT(!portal.teleport(bystander), "Портал доставки переместил посторонний предмет")
	TEST_ASSERT(portal.teleport(delivery, TRUE), "Портал доставки не вывел предмет из временного контейнера")
	TEST_ASSERT_EQUAL(delivery.loc, destination, "Доставка не оказалась на выбранной клетке")
	qdel(staging)
	TEST_ASSERT(!QDELETED(delivery), "Очистка контейнера удалила доставленный предмет")
