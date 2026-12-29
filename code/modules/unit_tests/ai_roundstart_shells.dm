/datum/unit_test/ai_roundstart_shells/proc/block_transfer()
	SIGNAL_HANDLER
	return COMPONENT_STOP_MIND_TRANSFER

/datum/unit_test/ai_roundstart_shells/Run()
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	donor.mind_initialize()
	var/turf/center = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	var/mob/living/silicon/ai/core = allocate(/mob/living/silicon/ai, center, null, donor)
	core.requires_power = NONE
	// В тесной камере все соседние клетки ядра могут быть заняты.
	for(var/direction as anything in GLOB.alldirs)
		allocate(/obj/structure/closet/crate, get_step(center, direction))
	var/datum/mind/ai_mind = core.mind
	var/datum/job/ai/job = allocate(/datum/job/ai)
	var/list/shells_before = GLOB.available_ai_shells.Copy()
	var/saved_shell_count = CONFIG_GET(number/roundstart_ai_shells)
	CONFIG_SET(number/roundstart_ai_shells, 2)
	job.spawn_roundstart_shells(core)
	CONFIG_SET(number/roundstart_ai_shells, saved_shell_count)
	var/list/new_shells = GLOB.available_ai_shells - shells_before
	allocated += new_shells

	TEST_ASSERT_EQUAL(length(new_shells), 2, "Стартовые оболочки регистрируются в количестве, заданном конфигурацией.")
	var/list/spawn_turfs = list()
	for(var/mob/living/silicon/robot/shell as anything in new_shells)
		var/turf/spot = get_turf(shell)
		TEST_ASSERT_EQUAL(get_dist(core, shell), 2, "Оболочка появляется за занятыми клетками рядом с ядром.")
		TEST_ASSERT(!spot.is_blocked_turf(ignore_atoms = list(shell)), "Место оболочки свободно от препятствий и других боргов.")
		spawn_turfs |= spot
		TEST_ASSERT(shell.shell && !shell.deployed, "Новый борг является свободной оболочкой ИИ.")
		TEST_ASSERT_EQUAL(shell.connected_ai, core, "Оболочка привязана к своему ИИ.")
		TEST_ASSERT(shell in core.connected_robots, "ИИ знает о своей оболочке.")
		TEST_ASSERT(shell.cell?.charge > 0, "Стартовая оболочка появляется с заряженной батареей.")
		TEST_ASSERT_NULL(shell.mmi, "У оболочки нет мозга обычного киборга.")
		TEST_ASSERT(locate(/obj/item/borg/upgrade/ai) in shell.upgrades, "В оболочке установлен модуль B.O.R.I.S.")
		TEST_ASSERT_EQUAL(shell.shell_connection_overlay?.icon_state, "waiting", "Пустая оболочка показывает загрузку.")
		shell.set_ssd_indicator(TRUE)
		TEST_ASSERT(!(GLOB.ssd_indicator.appearance in shell.overlays), "Оболочка не показывает обычный SSD-индикатор.")

	TEST_ASSERT_EQUAL(length(spawn_turfs), 2, "При наличии места оболочки появляются на разных клетках.")
	var/mob/living/silicon/robot/shell = new_shells[1]
	var/original_name = shell.real_name
	var/obj/item/encryptionkey/original_key = new /obj/item/encryptionkey/headset_eng(shell.radio)
	shell.radio.keyslot = original_key
	shell.radio.recalculateChannels()
	shell.radio.channels[RADIO_CHANNEL_ENGINEERING] = FALSE
	var/original_transmission = shell.radio.subspace_transmission
	core.radio.make_syndie()
	core.radio.set_frequency(FREQ_ENGINEERING)
	var/datum/speech_manner/manner = GLOB.speech_manners["nervous"]
	core.set_speech_manner(manner, silent = TRUE)
	core.speech_manner_ckey = "shell-test"
	RegisterSignal(ai_mind, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	shell.attack_ai(core)
	UnregisterSignal(ai_mind, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(ai_mind.current == core && core.mind == ai_mind && !core.deployed_shell && !core.mob_transforming, "Отказ подключения оставил ядро занятым или без личности.")
	TEST_ASSERT(!shell.mind && !shell.deployed && !shell.mainframe && !shell.undeployment_action.owner && shell.real_name == original_name, "Оболочка изменилась до подтверждения переноса.")
	TEST_ASSERT(shell.shell_connection_overlay?.icon_state == "waiting" && !shell.shell_connection_timer, "При запрещённом входе запущена анимация подключения.")
	TEST_ASSERT(core.speech_manner == manner && !shell.speech_manner, "Запрещённый вход изменил манеру речи.")
	shell.attack_ai(core)
	TEST_ASSERT_EQUAL(core.deployed_shell, shell, "ИИ может войти в стартовую оболочку кликом по боргу.")
	TEST_ASSERT_EQUAL(ai_mind.current, shell, "Разум ИИ перенесён в оболочку.")
	TEST_ASSERT(shell.deployed && shell.mainframe == core, "Оболочка управляется своим ИИ.")
	TEST_ASSERT(CHECK_MOBILITY(shell, MOBILITY_MOVE), "После подключения ИИ может двигаться в оболочке.")
	TEST_ASSERT(shell.radio.keyslot == original_key && !QDELETED(original_key) && shell.radio.syndie_freq == FREQ_SYNDICATE, "Подключение ИИ заменило физический ключ или не дало его временную частоту.")
	TEST_ASSERT(shell.radio.channels == core.radio.channels && shell.radio.channels[RADIO_CHANNEL_SYNDICATE], "Оболочка не использует текущие переключатели каналов ИИ.")
	TEST_ASSERT(shell.speech_manner == manner && shell.speech_manner_ckey == "shell-test" && !core.speech_manner, "Успешный вход потерял манеру речи или её владельца.")
	TEST_ASSERT_EQUAL(shell.radio.frequency, core.radio.frequency, "Оболочка не унаследовала частоту ИИ.")
	shell.radio.channels[RADIO_CHANNEL_SYNDICATE] = FALSE
	TEST_ASSERT(!core.radio.channels[RADIO_CHANNEL_SYNDICATE], "Переключатель канала оболочки не сохранился у ИИ.")
	shell.radio.recalculateChannels()
	TEST_ASSERT(!shell.radio.channels[RADIO_CHANNEL_SYNDICATE], "Пересчёт каналов рабочего модуля сбросил переключатель ИИ.")
	shell.radio.set_frequency(FREQ_SCIENCE)
	var/turf/start = get_turf(shell)
	for(var/turf/open/floor/destination in get_adjacent_open_turfs(shell))
		if(!destination.is_blocked_turf())
			shell.Move(destination, get_dir(shell, destination))
			break
	TEST_ASSERT(get_turf(shell) != start, "Оболочка может выехать со стартовой клетки.")
	TEST_ASSERT_EQUAL(shell.shell_connection_overlay?.icon_state, "connect", "При входе ИИ показывается подключение Wi-Fi.")
	shell.update_icons()
	TEST_ASSERT(shell.shell_connection_overlay.appearance in shell.overlays, "Обновление спрайта сохраняет анимацию подключения.")
	var/animation_deadline = world.time + 5 SECONDS
	UNTIL(!shell.shell_connection_timer || world.time >= animation_deadline)
	TEST_ASSERT_NULL(shell.shell_connection_timer, "Анимация подключения завершается вовремя.")
	TEST_ASSERT_NULL(shell.shell_connection_overlay, "После подключения значок скрывается.")
	var/obj/item/stock_parts/cell/power_cell = shell.cell
	RegisterSignal(ai_mind, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	var/disconnected = shell.undeploy()
	var/dismantled = shell.cyborg_deconstruct()
	var/reset = shell.ResetModule()
	UnregisterSignal(ai_mind, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!disconnected && !dismantled && !reset && !QDELETED(shell) && !shell.mob_transforming && !core.mob_transforming, "Отказ возврата разрешил разборку, сброс или оставил блокировку.")
	TEST_ASSERT(ai_mind.current == shell && shell.mind == ai_mind && shell.deployed && shell.mainframe == core && core.deployed_shell == shell, "При отказе выхода нарушена связь с ядром.")
	TEST_ASSERT(shell.cell == power_cell && shell.undeployment_action.owner == shell && !core.redeploy_action.owner && !shell.shell_connection_overlay, "При отказе выхода преждевременно сняты детали, действия или переключена индикация.")
	TEST_ASSERT(shell.speech_manner == manner && !core.speech_manner && core.radio.frequency == FREQ_ENGINEERING, "Отказ выхода изменил речь или радиочастоту ядра.")
	TEST_ASSERT(shell.undeploy(), "После снятия запрета не удаётся вернуться в ядро.")
	TEST_ASSERT_EQUAL(ai_mind.current, core, "ИИ может вернуться из оболочки в ядро.")
	TEST_ASSERT(!shell.deployed && !core.deployed_shell, "Выход освобождает оболочку.")
	TEST_ASSERT(core.speech_manner == manner && core.speech_manner_ckey == "shell-test" && !shell.speech_manner, "Возврат потерял манеру речи или её владельца.")
	TEST_ASSERT(core.radio.frequency == FREQ_SCIENCE && !core.radio.channels[RADIO_CHANNEL_SYNDICATE], "Возврат не сохранил настройки рации из оболочки.")
	TEST_ASSERT_EQUAL(shell.shell_connection_overlay?.icon_state, "disconnect", "При выходе ИИ показывается отключение Wi-Fi.")
	TEST_ASSERT(shell.radio.keyslot == original_key && original_key.loc == shell.radio && !shell.radio.syndie_freq && !shell.radio.syndie, "При выходе осталась временная частота или пропал ключ киборга.")
	TEST_ASSERT(!(RADIO_CHANNEL_SYNDICATE in shell.radio.secure_radio_connections) && (RADIO_CHANNEL_ENGINEERING in shell.radio.channels) && !shell.radio.channels[RADIO_CHANNEL_ENGINEERING] && shell.radio.subspace_transmission == original_transmission, "При выходе потеряны местные настройки или осталась подписка ИИ.")
	core.redeploy_action.Trigger()
	TEST_ASSERT_EQUAL(shell.shell_connection_overlay?.icon_state, "connect", "Быстрое возвращение заменяет анимацию отключения.")
	shell.undeploy()
	animation_deadline = world.time + 5 SECONDS
	UNTIL(!shell.shell_connection_timer || world.time >= animation_deadline)
	TEST_ASSERT_NULL(shell.shell_connection_timer, "Анимация отключения завершается вовремя.")
	TEST_ASSERT_EQUAL(shell.shell_connection_overlay?.icon_state, "waiting", "После выхода оболочка снова показывает загрузку.")
	shell.update_icons()
	TEST_ASSERT(shell.shell_connection_overlay.appearance in shell.overlays, "Обновление спрайта сохраняет значок загрузки.")

	CONFIG_SET(number/roundstart_ai_shells, 0)
	job.spawn_roundstart_shells(core)
	CONFIG_SET(number/roundstart_ai_shells, saved_shell_count)
	TEST_ASSERT_EQUAL(length(GLOB.available_ai_shells), length(shells_before) + length(new_shells), "При отключённой настройке дополнительные оболочки не создаются.")

	shell.death()
	TEST_ASSERT_NULL(shell.shell_connection_overlay, "Разрушенная оболочка не показывает загрузку.")
	var/mob/living/silicon/robot/other_shell = new_shells[2]
	core.deploy_action.Trigger()
	TEST_ASSERT_EQUAL(ai_mind.current, other_shell, "Кнопка управления сразу подключает ИИ к единственной рабочей оболочке.")
	other_shell.undeploy()
	other_shell.show_shell_connection(TRUE)
	other_shell.revert_shell()
	TEST_ASSERT(other_shell.braintype == initial(other_shell.braintype) && other_shell.get_standard_name(), "После снятия BORIS оболочка без ММИ не получает обычное имя.")
	core.deploy_to_shell(other_shell)
	TEST_ASSERT_EQUAL(ai_mind.current, core, "После снятия BORIS подключиться к боргу нельзя.")
	TEST_ASSERT_NULL(other_shell.shell_connection_overlay, "Снятие BORIS убирает значок оболочки.")
	TEST_ASSERT_NULL(other_shell.shell_connection_timer, "Снятие BORIS отменяет анимацию подключения.")
	TEST_ASSERT(GLOB.ssd_indicator.appearance in other_shell.overlays, "Обычный киборг после снятия BORIS снова использует SSD-индикатор.")

/datum/unit_test/ai_shunt_return/proc/block_transfer()
	SIGNAL_HANDLER
	return COMPONENT_STOP_MIND_TRANSFER

/datum/unit_test/ai_job_cyborg_initialization/Run()
	var/mob/living/silicon/robot/job_borg = allocate(/mob/living/silicon/robot, run_loc_floor_bottom_left, null, TRUE)
	TEST_ASSERT(job_borg.waiting_for_initial_ai && !job_borg.lawupdate, "Стартовый киборг должен ожидать подтверждения синхронизации законов.")
	TEST_ASSERT(job_borg.cell && job_borg.mmi, "Признак профессии ошибочно принят за раму инициализации.")
	var/obj/item/robot_suit/frame = allocate(/obj/item/robot_suit)
	var/mob/living/silicon/robot/frame_borg = allocate(/mob/living/silicon/robot, run_loc_floor_bottom_left, frame)
	TEST_ASSERT(!frame_borg.waiting_for_initial_ai && !frame_borg.cell && !frame_borg.mmi, "Рама ошибочно принята за признак профессии или получила лишние детали.")

/datum/unit_test/ai_shunt_return/Run()
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	donor.mind_initialize()
	var/mob/living/silicon/ai/core = allocate(/mob/living/silicon/ai, run_loc_floor_bottom_left, null, donor)
	core.requires_power = NONE
	var/datum/mind/person = core.mind
	allocated += person
	var/obj/item/mmi/carrier = core.mmi
	var/obj/machinery/power/apc/apc = allocate(/obj/machinery/power/apc)
	var/mob/living/silicon/ai/copy = allocate(/mob/living/silicon/ai, apc, core.laws, core)
	copy.parent = core
	copy.requires_power = NONE
	core.shunted = TRUE
	apc.occupier = copy
	TEST_ASSERT(person.current == copy && !core.mind, "Личность не перешла в копию APC.")
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	TEST_ASSERT(!apc.malfvacate() && !QDELETED(copy) && copy.loc == apc && apc.occupier == copy && person.current == copy && core.shunted, "Отказ возврата удалил занятую копию или изменил ядро.")
	TEST_ASSERT(core.mmi == carrier && carrier.loc == core, "Возврат переместил физический носитель основного ядра.")
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(apc.malfvacate() && person.current == core && core.mind == person && !core.shunted && !apc.occupier && QDELETED(copy), "Повторный разрешённый возврат не завершился.")
	copy = allocate(/mob/living/silicon/ai, apc, core.laws, core)
	copy.parent = core
	copy.requires_power = NONE
	core.shunted = TRUE
	apc.occupier = copy
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	qdel(apc)
	TEST_ASSERT(!QDELETED(copy) && copy.loc != apc && person.current == copy && copy.mind == person && core.mmi == carrier, "Разрушение APC уничтожило занятую копию после запрета возврата.")
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)

/datum/unit_test/ai_shunt_entry
	abstract_type = /datum/unit_test/ai_shunt_entry
	var/change
	var/triggered = FALSE
	var/nested_attempt = FALSE
	var/obj/machinery/power/apc/controller
	var/mob/living/silicon/ai/core
	var/mob/living/silicon/ai/other_occupier

/datum/unit_test/ai_shunt_entry/Destroy()
	controller = null
	core = null
	other_occupier = null
	return ..()

/datum/unit_test/ai_shunt_entry/proc/change_transfer(datum/mind/person, mob/living/silicon/ai/destination, mob/source)
	SIGNAL_HANDLER
	if(triggered)
		nested_attempt = TRUE
		return
	triggered = TRUE
	switch(change)
		if("blocked")
			return COMPONENT_STOP_MIND_TRANSFER
		if("occupied")
			other_occupier = allocate(/mob/living/silicon/ai/spawned, controller)
			other_occupier.requires_power = NONE
			controller.occupier = other_occupier
		if("deleted")
			qdel(controller)
		if("revoked")
			core.can_shunt = FALSE
		if("moved")
			controller.forceMove(run_loc_floor_bottom_left)
		if("destination")
			destination.forceMove(run_loc_floor_bottom_left)
		if("reentrant")
			controller.malfoccupy(core)

/datum/unit_test/ai_shunt_entry/Run()
	var/turf/site = find_walkable_station_turf()
	TEST_ASSERT(site, "Для проверки входа в ЛКП нужна клетка станции.")
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	donor.mind_initialize()
	core = allocate(/mob/living/silicon/ai, run_loc_floor_bottom_left, null, donor)
	core.requires_power = NONE
	var/datum/mind/person = core.mind
	allocated += person
	var/obj/item/mmi/carrier = core.mmi
	var/datum/ai_laws/original_laws = core.laws
	controller = allocate(/obj/machinery/power/apc, site)
	var/list/previous_bodies = GLOB.ai_list.Copy()
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(change_transfer))
	controller.malfoccupy(core)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	allocated |= GLOB.ai_list - previous_bodies
	TEST_ASSERT(triggered, "Попытка входа не дошла до предварительного сигнала.")
	TEST_ASSERT(core.mmi == carrier && carrier.loc == core && !QDELETED(carrier), "Вход в ЛКП переместил или заменил физический ММИ.")
	TEST_ASSERT(core.laws == original_laws && !QDELETED(original_laws), "Попытка входа повредила законы исходного ядра.")
	TEST_ASSERT(QDELETED(controller) || !controller.transfer_in_progress, "После входа или отказа осталась блокировка переноса.")
	if(change == "accepted" || change == "reentrant")
		var/mob/living/silicon/ai/copy = controller.occupier
		TEST_ASSERT(!nested_attempt, "Повторный вход из предварительного сигнала начал второй перенос.")
		TEST_ASSERT(!QDELETED(copy) && copy.loc == controller && copy.parent == core && core.shunted, "Успешный вход не связал копию, ЛКП и основное ядро.")
		TEST_ASSERT(person.current == copy && copy.mind == person && !core.mind && !copy.mmi, "После входа нарушена единственность личности или создан второй ММИ.")
		TEST_ASSERT(copy.laws != original_laws && copy.laws.owner == copy, "Копия ЛКП разделяет программу законов с основным ядром.")
		TEST_ASSERT(controller.malfvacate() && person.current == core && !controller.occupier && !core.shunted, "После входа невозможно вернуться в исходное ядро.")
		return
	TEST_ASSERT(person.current == core && core.mind == person && !core.shunted, "Отменённый вход забрал личность или пометил ядро покинутым.")
	TEST_ASSERT(QDELETED(controller) || controller.occupier == other_occupier, "Отменённый вход перезаписал занятую копию ЛКП.")

/datum/unit_test/ai_shunt_entry/accepted
	change = "accepted"

/datum/unit_test/ai_shunt_entry/blocked
	change = "blocked"

/datum/unit_test/ai_shunt_entry/occupied
	change = "occupied"

/datum/unit_test/ai_shunt_entry/deleted
	change = "deleted"

/datum/unit_test/ai_shunt_entry/revoked
	change = "revoked"

/datum/unit_test/ai_shunt_entry/moved
	change = "moved"

/datum/unit_test/ai_shunt_entry/destination
	change = "destination"

/datum/unit_test/ai_shunt_entry/reentrant
	change = "reentrant"
