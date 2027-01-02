/// Смертельный для носителя удар по аватару отключает его, но не удаляет тело посреди собственного apply_damage.
/datum/unit_test/bitrunning_avatar_lethal_hit_defers_delete

/datum/unit_test/bitrunning_avatar_lethal_hit_defers_delete/Run()
	var/obj/machinery/quantum_server/server = allocate(/obj/machinery/quantum_server)
	var/obj/machinery/netpod/pod = allocate(/obj/machinery/netpod, get_step(run_loc_floor_bottom_left, EAST))
	for(var/obj/machinery/machine as anything in list(server, pod))
		machine.machine_stat = NONE
		machine.set_is_operational(TRUE)

	var/mob/living/carbon/human/old_body = allocate(/mob/living/carbon/human)
	old_body.mind_initialize()
	var/mob/living/carbon/human/avatar = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, NORTH))
	avatar.mind_initialize()
	avatar.AddComponent(/datum/component/avatar_connection, old_mind = old_body.mind, old_body = old_body, server = server, pod = pod, help_text = "", copy_body = FALSE)
	TEST_ASSERT_NOTNULL(avatar.GetComponent(/datum/component/avatar_connection), "Аватар должен подключиться")

	var/obj/item/bodypart/leg = avatar.get_bodypart(BODY_ZONE_L_LEG)
	avatar.apply_damage(old_body.health + old_body.maxHealth + 10, BRUTE, leg)

	TEST_ASSERT_NULL(avatar.GetComponent(/datum/component/avatar_connection), "Смертельный для носителя удар должен отключить аватара")
	TEST_ASSERT(!QDELETED(avatar), "Аватар не должен удаляться посреди собственного apply_damage")
	TEST_ASSERT_NOTNULL(avatar.dna, "У аватара до конца удара должна оставаться dna")

	for(var/i in 1 to 20)
		if(QDELETED(avatar))
			break
		sleep(world.tick_lag)
	TEST_ASSERT(QDELETED(avatar), "Отключённый аватар должен удалиться на следующем тике")

// Возврат из битрана повторно выдаёт действия исходному телу через transfer_to().
/datum/unit_test/bitrunning_cosglow_preserves_settings/Run()
	var/mob/living/carbon/human/old_body = allocate(/mob/living/carbon/human)
	old_body.mind_initialize()
	var/datum/quirk/cosglow/cosmetic = allocate(/datum/quirk/cosglow, old_body)
	var/datum/action/body_glow/cosmetic/glow = cosmetic.glow
	TEST_ASSERT_NOTNULL(glow, "Косметический источник должен выдать действие подсветки")
	TEST_ASSERT_EQUAL(glow.glow_intensity, 48, "Начальная яркость подсветки сохраняется")
	var/filter_id = "glow-[REF(glow)]"
	glow.glow_color = "#317ac4"
	glow.glow_range = 3

	for(var/intensity in list(0, 127, 255))
		glow.glow_intensity = intensity
		old_body.mind.transfer_to(old_body, force_key_move = TRUE)
		TEST_ASSERT_EQUAL(glow.owner, old_body, "Подсветка остаётся у исходного тела")
		TEST_ASSERT_EQUAL(glow.glow_color, "#317ac4", "Возврат из битрана сохраняет цвет подсветки")
		TEST_ASSERT_EQUAL(glow.glow_range, 3, "Возврат из битрана сохраняет радиус подсветки")
		TEST_ASSERT_EQUAL(glow.glow_intensity, intensity, "Возврат из битрана сохраняет яркость, включая отключённую подсветку")
		if(!intensity)
			TEST_ASSERT_NULL(old_body.get_filter(filter_id), "Нулевая яркость остаётся отключённой после возврата")
		else
			TEST_ASSERT_EQUAL(old_body.filter_data[filter_id]["color"], "#317ac4" + num2hex(intensity, 2), "Контур использует сохранённую яркость")
			TEST_ASSERT_EQUAL(old_body.filter_data[filter_id]["size"], 3, "Контур использует сохранённый радиус")

	glow.Remove(old_body)
	TEST_ASSERT_NULL(old_body.get_filter(filter_id), "Снятие действия убирает контур с прежнего владельца")
	glow.Grant(old_body)
	TEST_ASSERT_EQUAL(glow.glow_intensity, 255, "Повторная выдача действия сохраняет яркость")
	TEST_ASSERT_EQUAL(old_body.filter_data[filter_id]["color"], "#317ac4" + num2hex(255, 2), "Повторная выдача восстанавливает цвет и яркость контура")
	TEST_ASSERT_EQUAL(old_body.filter_data[filter_id]["size"], 3, "Повторная выдача восстанавливает радиус контура")
	glow.Grant(null)
	TEST_ASSERT_NULL(old_body.get_filter(filter_id), "Выдача без владельца безопасно снимает контур")

/datum/unit_test/bitrunning_protean_damage/proc/create_connection()
	var/obj/machinery/quantum_server/server = allocate(/obj/machinery/quantum_server)
	var/obj/machinery/netpod/pod = allocate(/obj/machinery/netpod, get_step(run_loc_floor_bottom_left, EAST))
	for(var/obj/machinery/machine as anything in list(server, pod))
		machine.machine_stat = NONE
		machine.set_is_operational(TRUE)
	var/mob/living/carbon/human/protean/old_body = allocate(/mob/living/carbon/human/protean)
	old_body.mind_initialize()
	old_body.forceMove(pod)
	pod.occupant = old_body
	pod.state_open = FALSE
	var/mob/living/carbon/human/avatar = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, NORTH))
	avatar.mind_initialize()
	return avatar.AddComponent(/datum/component/avatar_connection, old_mind = old_body.mind, old_body = old_body, server = server, pod = pod, help_text = "", copy_body = FALSE)

/datum/unit_test/bitrunning_protean_damage/Run()
	var/datum/component/avatar_connection/connection = create_connection()
	TEST_ASSERT_NOTNULL(connection, "Protean подключается к аватару")
	var/mob/living/carbon/human/protean/old_body = connection.old_body_ref.resolve()
	var/mob/living/carbon/human/avatar = connection.parent
	connection.linked_damage_multiplier = 1
	avatar.apply_damage(10, CLONE)
	TEST_ASSERT_EQUAL(old_body.getCloneLoss(), 0, "Связанный генетический урон не остаётся у Protean")
	var/initial_health = old_body.health
	// Этот удар смертелен для Protean, но ещё не достигает обычного порога -maxHealth.
	avatar.apply_damage(initial_health - HEALTH_THRESHOLD_FULLCRIT + 1, BRUTE, BODY_ZONE_CHEST)
	TEST_ASSERT_NULL(avatar.GetComponent(/datum/component/avatar_connection), "Соединение разрывается до схлопывания Protean")
	TEST_ASSERT_EQUAL(old_body.health, initial_health, "Смертельный связанный удар не передаётся телу в капсуле")
	TEST_ASSERT(old_body.stat != DEAD, "Protean остаётся жив после аварийного отключения")
	TEST_ASSERT_NOTNULL(old_body.getorganslot(ORGAN_SLOT_STOMACH), "Отключение не уничтожает рефактори")
	TEST_ASSERT(old_body.getOrganLoss(ORGAN_SLOT_BRAIN) > 0, "Аварийное отключение сохраняет штатный штраф повреждением мозга")

/datum/unit_test/bitrunning_protean_avatar_death
	parent_type = /datum/unit_test/bitrunning_protean_damage

/datum/unit_test/bitrunning_protean_avatar_death/Run()
	var/datum/component/avatar_connection/connection = create_connection()
	TEST_ASSERT_NOTNULL(connection, "Protean подключается к аватару")
	var/mob/living/carbon/human/protean/old_body = connection.old_body_ref.resolve()
	var/mob/living/carbon/human/avatar = connection.parent
	avatar.death()
	TEST_ASSERT_NULL(avatar.GetComponent(/datum/component/avatar_connection), "Смерть аватара завершает сеанс")
	sleep(world.tick_lag)
	TEST_ASSERT(old_body.stat != DEAD, "Первая смерть аватара не убивает Protean в капсуле")
	TEST_ASSERT_EQUAL(old_body.getCloneLoss(), 0, "Смерть аватара не оставляет генетический урон")
	TEST_ASSERT_NOTNULL(old_body.getorganslot(ORGAN_SLOT_STOMACH), "Смерть аватара не уничтожает рефактори")
	TEST_ASSERT(old_body.getOrganLoss(ORGAN_SLOT_BRAIN) > 0, "Смерть аватара сохраняет штатный штраф повреждением мозга")
