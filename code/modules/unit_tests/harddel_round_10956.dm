/// Удаление огня разрывает цикл с держателем дыма и ссылку турфа.
/datum/unit_test/turf_fire_smoke_cleanup/Run()
	var/turf/open/floor = run_loc_floor_bottom_left
	var/obj/effect/abstract/turf_fire/magical/fire = allocate(/obj/effect/abstract/turf_fire/magical, floor)
	var/obj/effect/abstract/fire_smoke_holder/smoke = fire.fire_smoke_holder
	TEST_ASSERT_NOTNULL(smoke, "Огонь создаёт держатель дыма.")
	TEST_ASSERT_EQUAL(smoke.host, fire, "Дым привязан к огню.")
	qdel(fire)
	TEST_ASSERT(QDELETED(smoke), "Удаление огня удаляет дым.")
	TEST_ASSERT_NULL(smoke.host, "Дым не удерживает удалённый огонь.")
	TEST_ASSERT_NULL(fire.fire_smoke_holder, "Огонь не удерживает удалённый дым.")
	TEST_ASSERT_NULL(fire.open_turf, "Огонь освобождает турф.")
	TEST_ASSERT_NULL(floor.turf_fire, "Турф освобождает огонь.")
	TEST_ASSERT(!(fire in SSturf_fire.processing), "Огонь снят с обработки.")

/// Прямое удаление держателя освобождает поле живого носителя и vis_contents.
/datum/unit_test/fire_smoke_direct_cleanup/Run()
	var/obj/item/crowbar/host = allocate(/obj/item/crowbar)
	var/obj/effect/abstract/fire_smoke_holder/smoke = host.attach_fire_smoke()
	TEST_ASSERT(smoke in host.vis_contents, "Дым добавлен в vis_contents.")
	qdel(smoke)
	TEST_ASSERT_NULL(host.fire_smoke_holder, "Живой носитель освобождает удалённый держатель.")
	TEST_ASSERT_NULL(smoke.host, "Держатель освобождает живого носителя.")
	TEST_ASSERT(!(smoke in host.vis_contents), "Удалённый дым снят с vis_contents.")
	var/obj/effect/abstract/fire_smoke_holder/replacement = host.attach_fire_smoke()
	TEST_ASSERT_NOTNULL(replacement, "После удаления дыма создаётся новый держатель.")
	host.remove_fire_smoke()
	TEST_ASSERT(QDELETED(replacement), "Штатное отключение удаляет новый держатель.")

/// Второй огонь, отклонённый Initialize, не обнуляет ссылку на первый.
/datum/unit_test/turf_fire_duplicate_keeps_owner/Run()
	var/turf/open/floor = run_loc_floor_bottom_left
	var/obj/effect/abstract/turf_fire/magical/fire = allocate(/obj/effect/abstract/turf_fire/magical, floor)
	var/obj/effect/abstract/turf_fire/magical/duplicate = new(floor)
	TEST_ASSERT(QDELETED(duplicate), "Второй огонь отклоняется.")
	TEST_ASSERT_EQUAL(floor.turf_fire, fire, "Удаление дубликата сохраняет первый огонь.")

/// Удаление связанных врат освобождает оба направления, bumper и предпросмотр.
/datum/unit_test/gateway_link_cleanup/Run()
	var/obj/machinery/gateway/away/first = allocate(/obj/machinery/gateway/away)
	var/obj/machinery/gateway/away/second = allocate(/obj/machinery/gateway/away, get_step(run_loc_floor_bottom_left, EAST))
	var/datum/gateway_destination/gateway/first_destination = first.destination
	var/datum/gateway_destination/gateway/second_destination = second.destination
	var/atom/movable/screen/map_view/gateway_port/preview = first.portal_visuals
	first.activate(second_destination)
	var/obj/effect/gateway_portal_bumper/bumper = first.portal
	TEST_ASSERT_EQUAL(second.target, first_destination, "Врата образуют обратное соединение.")
	qdel(first)
	TEST_ASSERT_NULL(second.target, "Вторые врата освобождают удалённое назначение.")
	TEST_ASSERT(QDELETED(first_destination), "Назначение удалённых врат удаляется.")
	TEST_ASSERT_NULL(first_destination.target_gateway, "Назначение не удерживает врата.")
	TEST_ASSERT(!(first_destination in GLOB.gateway_destinations), "Назначение снято с глобального списка.")
	TEST_ASSERT(QDELETED(bumper), "Bumper удаляется вместе с вратами.")
	TEST_ASSERT_NULL(preview.our_destination, "Предпросмотр освобождает чужое назначение.")

/// Неоткрывшаяся панель глобального монитора не удерживает моба и источник.
/datum/unit_test/crewmonitor_failed_open_cleanup/Run()
	var/mob/dead/new_player/user = allocate(/mob/dead/new_player)
	var/obj/item/sensor_device/device = allocate(/obj/item/sensor_device)
	GLOB.crewmonitor.show(user, device)
	TEST_ASSERT(!(user in GLOB.crewmonitor.ui_sources), "Монитор без клиента сохраняет ссылку на моба лобби.")

/// Удалённая лужа освобождает турф, группу, огневую и испарительную очереди.
/datum/unit_test/liquid_turf_cleanup/Run()
	var/turf/floor = run_loc_floor_bottom_left
	floor.add_liquid(/datum/reagent/water, 10, no_react = TRUE)
	var/obj/effect/abstract/liquid_turf/liquid = floor.liquids
	TEST_ASSERT_NOTNULL(liquid, "Создана лужа.")
	SSliquids.evaporation_queue[floor] = TRUE
	SSliquids.processing_fire[floor] = TRUE
	qdel(liquid, TRUE)
	TEST_ASSERT_NULL(floor.liquids, "Турф освобождает лужу.")
	TEST_ASSERT_NULL(liquid.my_turf, "Лужа освобождает турф.")
	TEST_ASSERT_NULL(floor.lgroup, "Турф снят с группы.")
	TEST_ASSERT(!(floor in SSliquids.evaporation_queue), "Испарительная очередь очищена.")
	TEST_ASSERT(!(floor in SSliquids.processing_fire), "Огневая очередь очищена.")
	TEST_ASSERT(!length(liquid.signal_procs), "Лужа освобождает все сигнальные регистрации.")

/// Моб лобби без клиента не создаёт вечное ожидание ответа age gate.
/datum/unit_test/age_gate_without_client/Run()
	var/mob/dead/new_player/user = allocate(/mob/dead/new_player)
	TEST_ASSERT_NULL(user.age_gate(), "Проверка возраста без клиента немедленно отменяется.")

/// Проверка реальной собираемости, без локальных сильных ссылок на огонь/дым.
/datum/unit_test/fire_smoke_soft_gc
	parent_type = /datum/unit_test/harddel_9813_base

/datum/unit_test/fire_smoke_soft_gc/proc/create_and_delete_fire()
	var/obj/effect/abstract/turf_fire/magical/fire = new(run_loc_floor_bottom_left)
	var/list/records = list(
		target_record(fire, "огонь после удаления"),
		target_record(fire.fire_smoke_holder, "дым удалённого огня"),
	)
	qdel(fire)
	return records

/datum/unit_test/fire_smoke_soft_gc/Run()
	begin_isolated_gc()
	var/list/records = create_and_delete_fire()
	run_gc_fire_cycles(2, yield_for_gc = TRUE)
	for(var/list/record as anything in records)
		assert_soft_collected(record)
