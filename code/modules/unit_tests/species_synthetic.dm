// При переходах между шасси сохраняется внешний источник интерфейса, а управление IPC выдаётся только штатному IPC.
/datum/unit_test/species_synthetic_lifecycle/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/component/neural_interface/interface = body.LoadComponent(/datum/component/neural_interface)
	interface.AddSource(TRAIT_SOURCE_UNIT_TESTS)

	for(var/species_type in list(/datum/species/mammal/synthetic, /datum/species/synthliz, /datum/species/ipc, /datum/species/ipc/hk/hk50, /datum/species/ipc))
		body.set_species(species_type)
		TEST_ASSERT_EQUAL(body.GetComponent(/datum/component/neural_interface), interface, "[species_type] заменил действующий нейроинтерфейс.")
		TEST_ASSERT("SPECIES" in interface.sources, "[species_type] не подключил нейроинтерфейс.")
		TEST_ASSERT_NOTNULL(body.get_anatomy_item(ORGAN_SLOT_POWER_CELL), "[species_type] не получил батарею.")
		var/obj/item/organ/synthetic_radio/module = body.getorganslot(ORGAN_SLOT_SYNTH_RADIO)
		TEST_ASSERT_NOTNULL(module?.radio, "[species_type] не получил радио.")
		TEST_ASSERT(module.radio.organ == module && (SEND_SIGNAL(body, COMSIG_CARBON_RADIO_CAPABILITIES) & COMPONENT_RADIO_INSTALLED), "[species_type] использует чужой радиомодуль.")
		var/monitors = 0
		for(var/datum/action/innate/synth_system/monitor in body.actions)
			monitors++
		TEST_ASSERT_EQUAL(monitors, 1, "[species_type] должен иметь ровно один системный монитор.")
		var/is_standard_ipc = species_type == /datum/species/ipc
		TEST_ASSERT_EQUAL(!!(locate(/datum/action/innate/monitor_change) in body.actions), is_standard_ipc, "[species_type] получил неверный доступ к смене экрана.")
		TEST_ASSERT_EQUAL(!!(locate(/datum/action/innate/ipc_designation) in body.actions), is_standard_ipc, "[species_type] получил неверный доступ к смене обозначения.")
		TEST_ASSERT_EQUAL(HAS_TRAIT(body, TRAIT_EASYDISMEMBER), !ispath(species_type, /datum/species/ipc/hk), "[species_type] получил неверную прочность конечностей.")
		TEST_ASSERT(HAS_TRAIT(body, CAN_BE_OPERATED_WITHOUT_PAIN), "[species_type] потерял безболезненные операции.")
		var/thirst_traits = 0
		for(var/trait in body.dna.species.inherent_traits)
			if(trait == TRAIT_NOTHIRST)
				thirst_traits++
		TEST_ASSERT_EQUAL(thirst_traits, 1, "[species_type] должен получать невосприимчивость к жажде ровно один раз.")

	var/obj/item/encryptionkey/key = allocate(/obj/item/encryptionkey/headset_eng, body)
	var/obj/item/organ/synthetic_radio/radio_module = body.getorganslot(ORGAN_SLOT_SYNTH_RADIO)
	radio_module.radio.keyslots += key
	body.set_species(/datum/species/human)
	TEST_ASSERT_NULL(body.get_anatomy_item(ORGAN_SLOT_POWER_CELL), "После смены вида осталась батарея.")
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_CARBON_RADIO_CAPABILITIES) & COMPONENT_RADIO_INSTALLED), "После смены вида осталось встроенное радио.")
	TEST_ASSERT_EQUAL(key.loc, get_turf(body), "При снятии радиомодуля ключ должен выпасть на пол.")
	TEST_ASSERT_NULL(locate(/datum/action/innate/synth_system) in body.actions, "После смены вида остался системный монитор.")
	TEST_ASSERT_NULL(locate(/datum/action/innate/monitor_change) in body.actions, "Человек унаследовал смену экрана IPC.")
	TEST_ASSERT_NULL(locate(/datum/action/innate/ipc_designation) in body.actions, "Человек унаследовал смену обозначения IPC.")
	TEST_ASSERT_EQUAL(body.GetComponent(/datum/component/neural_interface), interface, "Смена вида удалила чужой нейроинтерфейс.")
	TEST_ASSERT(TRAIT_SOURCE_UNIT_TESTS in interface.sources, "Смена вида удалила сторонний источник нейроинтерфейса.")
	TEST_ASSERT(!("SPECIES" in interface.sources), "Расовый источник нейроинтерфейса не снят.")
	interface.RemoveSource(TRAIT_SOURCE_UNIT_TESTS)

/datum/unit_test/proc/extract_cell(mob/living/carbon/body, obj/item/expected)
	var/datum/component/organ_socket/socket = body.get_organ_socket(ORGAN_SLOT_POWER_CELL)
	if(socket?.item != expected || socket.disconnect() != expected)
		return FALSE
	expected.forceMove(body.drop_location())
	return TRUE

/datum/unit_test/species_ipc_power/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	body.regenerate_organs()
	TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_STOMACH), "Лечение добавило IPC желудок вместо ячейки.")
	var/obj/item/stock_parts/cell/original = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	TEST_ASSERT_NOTNULL(original, "У IPC нет штатной батареи.")
	TEST_ASSERT((SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_CABLE), "Для подключения кабеля IPC потребовался желудок.")
	var/initial_charge = original.charge
	TEST_ASSERT(body.dispatch_life_function(COMSIG_CARBON_DIGESTION, 2, body.life_periodic_phase), "Шасси не перехватило расход энергии.")
	TEST_ASSERT(original.charge < initial_charge, "Питание IPC не расходует заряд настоящей батареи.")

	var/remaining_charge = original.charge
	TEST_ASSERT(extract_cell(body, original), "Извлечение батареи не удалось.")
	TEST_ASSERT_EQUAL(original.loc, get_turf(body), "Извлечённая ячейка осталась внутри тела.")
	TEST_ASSERT_EQUAL(original.charge, remaining_charge, "При извлечении изменился заряд.")
	TEST_ASSERT(body.IsUnconscious(), "Штатный IPC без источников питания должен отключиться.")
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_CABLE), "Кабель подключился к пустому разъёму.")
	body.set_nutrition(NUTRITION_LEVEL_FULL)
	body.adjust_nutrition(15)
	TEST_ASSERT_EQUAL(body.nutrition, 0, "Прямая запись создала заряд без ячейки.")
	SEND_SIGNAL(body, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 10, 0)
	TEST_ASSERT_EQUAL(body.nutrition, 0, "Станция зарядила тело без батареи.")
	TEST_ASSERT(body.get_organ_socket(ORGAN_SLOT_POWER_CELL)?.install(original), "Не удалось вернуть ту же ячейку.")
	TEST_ASSERT(!body.IsUnconscious(), "При возврате заряженной ячейки IPC не проснулся.")
	original.forceMove(get_turf(body))
	TEST_ASSERT_NULL(body.get_anatomy_item(ORGAN_SLOT_POWER_CELL), "Принудительное перемещение не освободило разъём.")
	qdel(original)

	var/obj/item/stock_parts/cell/replacement = allocate(/obj/item/stock_parts/cell/super/empty)
	TEST_ASSERT(body.get_organ_socket(ORGAN_SLOT_POWER_CELL)?.install(replacement), "Не удалось установить пустую батарею.")
	TEST_ASSERT(body.IsUnconscious(), "Пустая ячейка не должна питать шасси.")
	body.set_nutrition(NUTRITION_LEVEL_FULL)
	TEST_ASSERT_EQUAL(body.nutrition, 0, "Прямая запись восполнила запас при разряженной ячейке.")
	SEND_SIGNAL(body, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 10, 0)
	TEST_ASSERT_EQUAL(replacement.charge, SYNTH_GQ_PER_NUTRITION, "Зарядный сигнал не дошёл до батареи ровно один раз.")
	TEST_ASSERT(!body.IsUnconscious(), "Зарядка не включила шасси.")
	body.set_species(/datum/species/ipc/hk/hk50)
	TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_STOMACH), "У HK остался орган-обёртка.")
	TEST_ASSERT_EQUAL(body.get_anatomy_item(ORGAN_SLOT_POWER_CELL), replacement, "Смена модели произвольно заменила установленную ячейку.")
	TEST_ASSERT_EQUAL(replacement.charge, SYNTH_GQ_PER_NUTRITION, "Смена модели сбросила заряд ячейки.")
	var/obj/item/organ/biogenerator/generator = allocate(/obj/item/organ/biogenerator)
	generator.Insert(body)
	var/charge_before = replacement.charge
	SEND_SIGNAL(body, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 10, 0)
	TEST_ASSERT_EQUAL(replacement.charge - charge_before, SYNTH_GQ_PER_NUTRITION * generator.charge_multiplier, "Биогенератор изменил число обработчиков зарядки.")
	qdel(replacement)
	TEST_ASSERT_NULL(body.get_anatomy_item(ORGAN_SLOT_POWER_CELL), "Уничтоженная батарея осталась подключена.")
	TEST_ASSERT_EQUAL(body.nutrition, 0, "При уничтожении батареи остался запас энергии.")
	qdel(generator)
	TEST_ASSERT(body.IsUnconscious(), "Снятие биогенератора запустило шасси без батареи.")

	body.set_species(/datum/species/ipc)
	TEST_ASSERT_NULL(body.get_anatomy_item(ORGAN_SLOT_POWER_CELL), "Смена модели создала бесплатную батарею.")
	TEST_ASSERT(body.IsUnconscious(), "Шасси без батареи включилось при смене модели.")
	body.set_species(/datum/species/synthliz)
	TEST_ASSERT(!body.IsUnconscious(), "При смене вида сохранилось отключение старого тела.")
	TEST_ASSERT(istype(body.getorganslot(ORGAN_SLOT_STOMACH), /obj/item/organ/stomach/ipc), "У ящера-синтетика изменилась прежняя схема питания.")
	var/obj/item/stock_parts/cell/active_cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	active_cell.charge = 0
	SEND_SIGNAL(body, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 10, 0)
	TEST_ASSERT_EQUAL(active_cell.charge, SYNTH_GQ_PER_NUTRITION, "Смена вида оставила двойную зарядку.")

/datum/unit_test/species_power_socket/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	var/datum/species/human/variant = new
	variant.set_organ_socket(ORGAN_SLOT_POWER_CELL, new /datum/organ_socket/item/cell/equipped/main, BODY_ZONE_CHEST)
	body.set_species(variant)
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	TEST_ASSERT(!isrobotic(body) && !QDELETED(cell) && (SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_CABLE), "Самостоятельной схеме питания потребовались признаки IPC.")
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_STOMACH), "Подключение внешнего питания удалило штатный желудок.")
	var/obj/item/apc_powercord/cord = allocate(/obj/item/apc_powercord)
	var/datum/power_connection/connection = allocate(/datum/power_connection, body)
	var/initial_charge = cell.charge
	TEST_ASSERT(connection.exchange(cord, -2), "Кабель не смог запросить питание.")
	TEST_ASSERT_EQUAL(cell.charge, initial_charge - 2 * SYNTH_GQ_PER_NUTRITION, "Запрос списал неверное количество энергии.")
	TEST_ASSERT(connection.exchange(cord, 0.5), "Кабель не смог вернуть часть энергии.")
	TEST_ASSERT_EQUAL(cell.charge, initial_charge - 1.5 * SYNTH_GQ_PER_NUTRITION, "Потеряна дробная часть заряда.")
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, cord, -initial_charge, TRUE) & COMPONENT_POWER_TRANSFERRED), "Ячейка согласилась отдать больше остатка.")
	TEST_ASSERT_EQUAL(cell.charge, initial_charge - 1.5 * SYNTH_GQ_PER_NUTRITION, "Отказ точного списания изменил остаток.")
	TEST_ASSERT(body.dispatch_life_function(COMSIG_CARBON_DIGESTION, 2, body.life_periodic_phase), "Схема не перехватила расход через общий сигнал.")
	var/remaining = cell.charge
	TEST_ASSERT(extract_cell(body, cell), "Не удалось освободить разъём.")
	TEST_ASSERT(!other.get_organ_socket(ORGAN_SLOT_POWER_CELL)?.install(cell), "Тело без разъёма приняло ячейку.")
	other.set_species(/datum/species/spectrebot)
	TEST_ASSERT_NULL(other.get_anatomy_item(ORGAN_SLOT_POWER_CELL), "Spectre получил незапрошенную стартовую батарею.")
	TEST_ASSERT(other.get_organ_socket(ORGAN_SLOT_POWER_CELL)?.install(cell), "Новая схема не приняла извлечённую ячейку.")
	TEST_ASSERT(!connection.exchange(cord, -1) && !connection.refresh(), "Прежнее подключение приняло пересаженную батарею.")
	SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, cord, -10, TRUE)
	SEND_SIGNAL(body, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 10, 0)
	TEST_ASSERT_EQUAL(cell.charge, remaining, "Старое тело изменило заряд после пересадки.")
	other.adjust_nutrition(-1)
	TEST_ASSERT_EQUAL(cell.charge, remaining - SYNTH_GQ_PER_NUTRITION, "Новый владелец не управляет батареей.")
	other.set_species(/datum/species/human)
	allocated += cell
	TEST_ASSERT_EQUAL(cell.loc, get_turf(other), "Смена вида уничтожила стороннюю ячейку.")
	TEST_ASSERT_NULL(other.GetComponent(/datum/component/power_supply), "Контроллер остался после снятия всех источников.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(!body.IsUnconscious() && !body.GetComponent(/datum/component/power_supply), "Исходное тело осталось отключённым после смены вида.")

// У тестового органа свой физический запас. Кабель и станция к нему не подключаются.
/obj/item/organ/test_capacitor
	name = "test capacitor"
	slot = "test_capacitor_a"
	organ_flags = ORGAN_SYNTHETIC
	var/energy = 0
	var/discharges = 0

/obj/item/organ/test_capacitor/Insert(mob/living/carbon/body, special = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(. && !QDELETED(src) && owner == body)
		RegisterSignal(body, COMSIG_CARBON_POWER_SOURCES, PROC_REF(offer_power))
		refresh_power_sources(body)

/obj/item/organ/test_capacitor/Remove(special = FALSE)
	var/mob/living/carbon/body = owner
	if(body)
		UnregisterSignal(body, COMSIG_CARBON_POWER_SOURCES)
	. = ..()
	refresh_power_sources(body)

/obj/item/organ/test_capacitor/proc/offer_power(mob/living/carbon/body, datum/power_sources/choices)
	SIGNAL_HANDLER
	if(!QDELETED(src) && owner == body)
		choices.offer_supply(src, slot, PROC_REF(supply_level), PROC_REF(discharge))

/obj/item/organ/test_capacitor/proc/supply_level(mob/living/carbon/body)
	if(owner == body && !(organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP)))
		return energy / SYNTH_GQ_PER_NUTRITION

/obj/item/organ/test_capacitor/proc/discharge(mob/living/carbon/body, datum/requester, amount, exact)
	if(!supply_level(body) || amount >= 0 || (exact && energy < -amount))
		return COMPONENT_POWER_REJECTED
	discharges++
	energy = max(0, energy + amount)
	return COMPONENT_POWER_TRANSFERRED

/obj/item/organ/test_capacitor/proc/accumulate(amount)
	var/mob/living/carbon/body = owner
	if(QDELETED(body) || amount <= 0 || isnull(supply_level(body)))
		return FALSE
	var/result = SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, -amount, TRUE)
	if(!(result & COMPONENT_POWER_TRANSFERRED) || (result & COMPONENT_POWER_REJECTED) || QDELETED(src) || body != owner)
		return FALSE
	energy += amount
	SEND_SIGNAL(body, COMSIG_CARBON_POWER_UPDATED)
	return TRUE

/datum/unit_test/species_backup_power/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	var/datum/power_connection/connection = allocate(/datum/power_connection, body)
	var/obj/item/organ/test_capacitor/backup = allocate(/obj/item/organ/test_capacitor)
	TEST_ASSERT(backup.Insert(body), "Не удалось подключить тестовый конденсатор.")
	var/initial_charge = cell.charge
	var/stored = 4 * SYNTH_GQ_PER_NUTRITION
	TEST_ASSERT(backup.accumulate(stored), "Резерв не получил энергию от основного поставщика.")
	TEST_ASSERT_EQUAL(cell.charge, initial_charge - stored, "Пополнение резерва не списало заявленное количество с ячейки.")
	TEST_ASSERT_EQUAL(backup.energy, stored, "Резерв не сохранил полученную энергию.")
	TEST_ASSERT(extract_cell(body, cell), "Не удалось снять штатный источник.")
	TEST_ASSERT(!body.IsUnconscious() && body.nutrition == 4, "Извлечение ячейки отключило тело с независимым питанием.")
	var/capabilities = SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES)
	TEST_ASSERT((capabilities & POWER_CAP_SUPPLIED) && (capabilities & POWER_CAP_RESERVE) && !(capabilities & POWER_CAP_CABLE), "Автономная работа смешана с разрешением внешней зарядки.")
	var/mob/living/carbon/human/doctor = allocate(/mob/living/carbon/human)
	var/list/scan = medical_scan_results(doctor, body, TRUE)
	TEST_ASSERT(findtext(scan["report"], "Батарея не установлена.") && findtext(scan["report"], "Тело работает от резерва."), "Сканер приравнял пустой разъём к отсутствию питания.")
	TEST_ASSERT(!connection.refresh() && !backup.accumulate(1), "Старая привязка сохранилась или накопитель зарядился сам от себя.")
	body.set_nutrition(NUTRITION_LEVEL_FULL)
	body.adjust_nutrition(5)
	SEND_SIGNAL(body, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 10, 0)
	TEST_ASSERT(body.nutrition == 4 && backup.energy == stored && !backup.discharges, "Внешний источник изменил закрытый резерв.")
	body.adjust_nutrition(-1)
	TEST_ASSERT(backup.discharges == 1 && backup.energy == stored - SYNTH_GQ_PER_NUTRITION, "Одно потребление вызвало неверное списание.")
	TEST_ASSERT_EQUAL(cell.charge, initial_charge - stored, "Продолжился расход извлечённой батареи.")
	var/obj/item/stock_parts/cell/empty = allocate(/obj/item/stock_parts/cell/super/empty)
	TEST_ASSERT(body.get_organ_socket(ORGAN_SLOT_POWER_CELL)?.install(empty), "Не установилась пустая ячейка.")
	TEST_ASSERT(!body.IsUnconscious() && body.nutrition == 3, "Пустая ячейка вытеснила работающий резерв.")
	var/datum/power_connection/new_connection = allocate(/datum/power_connection, body)
	TEST_ASSERT(new_connection.level == 0 && new_connection.storage == empty && !connection.refresh(), "Кабель получил уровень резерва или сменил предмет после ожидания.")
	SEND_SIGNAL(body, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 10, 0)
	TEST_ASSERT(empty.charge == SYNTH_GQ_PER_NUTRITION && body.nutrition == empty.nutrition_level(), "Зарядка не вернула приоритет основной ячейке.")
	TEST_ASSERT(SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, -SYNTH_GQ_PER_NUTRITION, TRUE) & COMPONENT_POWER_TRANSFERRED, "Не удалось разрядить основную ячейку.")
	TEST_ASSERT(!empty.charge && backup.discharges == 1 && !body.IsUnconscious() && body.nutrition == 3, "Переход на резерв после разрядки повторил расход или вызвал обморок.")
	backup.organ_flags |= ORGAN_SYNTHETIC_EMP
	SEND_SIGNAL(body, COMSIG_CARBON_POWER_UPDATED)
	TEST_ASSERT(body.IsUnconscious() && !body.nutrition, "Тело осталось включённым при отказе последнего источника.")
	backup.organ_flags &= ~ORGAN_SYNTHETIC_EMP
	SEND_SIGNAL(body, COMSIG_CARBON_POWER_UPDATED)
	TEST_ASSERT(!body.IsUnconscious() && body.nutrition == 3, "Восстановление резерва без заряженной батареи не включило тело.")
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	other.set_species(/datum/species/ipc/hk/hk50)
	var/obj/item/stock_parts/cell/other_cell = other.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	TEST_ASSERT(extract_cell(other, other_cell), "Не удалось снять ячейку HK.")
	allocated += other_cell
	backup.Remove(TRUE)
	TEST_ASSERT(body.IsUnconscious() && backup.Insert(other) && !other.IsUnconscious(), "Перенос резерва не переключил владельца питания.")
	SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, -1, TRUE)
	TEST_ASSERT_EQUAL(backup.energy, stored - SYNTH_GQ_PER_NUTRITION, "Прежнее тело продолжило тратить чужой запас.")
	other.adjust_nutrition(-3)
	TEST_ASSERT(other.IsUnconscious() && !backup.energy && backup.discharges == 2, "Исчерпание резерва не отключило нового владельца.")
	var/datum/status_effect/incapacitating/unconscious/independent = other.Unconscious(2 SECONDS, TRUE, TRUE)
	var/independent_expiration = independent?.expiration_by_source?[TRAIT_GENERIC]
	TEST_ASSERT(other.get_organ_socket(ORGAN_SLOT_POWER_CELL)?.install(cell), "Не удалось вернуть питание извлечённой ячейкой.")
	TEST_ASSERT(independent_expiration && other.IsUnconscious() == independent && independent.duration == independent_expiration, "Возврат питания снял чужой обморок или сохранил собственный срок.")

/datum/unit_test/species_backup_accumulator/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	var/obj/item/organ/accessory/power_module/backup/backup = allocate(/obj/item/organ/accessory/power_module/backup)
	TEST_ASSERT(backup.Insert(body) && !backup.charge, "Модуль не установлен или получил бесплатную энергию.")
	var/initial_charge = cell.charge
	RegisterSignal(body, COMSIG_LIVING_POWER_CAPABILITIES, PROC_REF(block_charge))
	backup.on_life(2, 1)
	UnregisterSignal(body, COMSIG_LIVING_POWER_CAPABILITIES)
	TEST_ASSERT(!backup.charge && cell.charge == initial_charge, "Резерв обошёл запрет зарядки.")
	SEND_SIGNAL(body, COMSIG_CARBON_CHARGE_RESERVE, backup, backup.capacity + 1)
	TEST_ASSERT(!backup.charge && cell.charge == initial_charge, "Отказ при переполнении не вернул заряд в исходную ячейку.")
	RegisterSignal(body, COMSIG_CARBON_CHECK_POWER, PROC_REF(unplug_cell))
	backup.on_life(2, 1)
	TEST_ASSERT(!body.get_anatomy_item(ORGAN_SLOT_POWER_CELL) && cell.charge == initial_charge && !backup.charge, "Ячейка зарядила резерв после отключения во время запроса.")
	TEST_ASSERT(body.get_organ_socket(ORGAN_SLOT_POWER_CELL)?.install(cell), "Возврат основной ячейки после прерванной зарядки не удался.")
	backup.on_life(2, 1)
	TEST_ASSERT(backup.charge == 10 && cell.charge == initial_charge - 10, "Подзарядка не перенесла 5 GQ за секунду из ячейки.")
	backup.on_life(1000, 2)
	backup.on_life(1, 3)
	TEST_ASSERT(backup.charge == backup.capacity && cell.charge == initial_charge - backup.capacity, "Полный накопитель продолжил заряжаться или нарушил баланс GQ.")
	var/datum/power_report/report = allocate(/datum/power_report, body)
	TEST_ASSERT(report.reserve_percent == 100 && report.device == cell, "Диагностика не видит заряженный резерв рядом с батареей.")
	body.adjust_nutrition(-1)
	TEST_ASSERT(backup.charge == backup.capacity && cell.charge == initial_charge - backup.capacity - SYNTH_GQ_PER_NUTRITION, "Расход шасси не отдан основной батарее.")
	SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, -cell.charge, TRUE)
	TEST_ASSERT(!cell.charge && !body.IsUnconscious() && (SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_RESERVE), "Шасси не переключилось на резерв.")
	body.adjust_nutrition(-1)
	var/remaining = backup.capacity - SYNTH_GQ_PER_NUTRITION
	backup.on_life(2, 4)
	TEST_ASSERT_EQUAL(backup.charge, remaining, "Модуль неверно списал энергию или зарядился от себя.")
	backup.setOrganDamage(backup.maxHealth)
	TEST_ASSERT(body.IsUnconscious(), "Сломанный резерв оставил шасси включённым.")
	backup.setOrganDamage(0)
	TEST_ASSERT(!body.IsUnconscious() && backup.charge == remaining, "Ремонт не вернул резерв или изменил физический заряд.")
	SEND_SIGNAL(body, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 10, 0)
	SEND_SIGNAL(body, COMSIG_CARBON_POWER_DEVICE, src)
	TEST_ASSERT(cell.charge == SYNTH_GQ_PER_NUTRITION - 1 && backup.charge == remaining, "Зарядка не вернула приоритет ячейке.")
	TEST_ASSERT(extract_cell(body, cell), "Не удалось извлечь ячейку.")
	allocated += cell
	backup.on_life(2, 5)
	TEST_ASSERT(!body.IsUnconscious() && backup.charge == remaining, "Резерв потребил энергию без ячейки.")
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	recipient.set_species(/datum/species/ipc/hk/hk50)
	var/obj/item/stock_parts/cell/other = recipient.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	backup.Remove(TRUE)
	TEST_ASSERT(body.IsUnconscious() && backup.Insert(recipient) && backup.charge == remaining, "Пересадка не отключила донора или потеряла заряд.")
	other.charge = 3
	backup.on_life(2, 6)
	TEST_ASSERT(!other.charge && backup.charge == remaining + 3 && !recipient.IsUnconscious(), "Остаток меньше шага зарядки пропал или отключил шасси.")
	SEND_SIGNAL(recipient, COMSIG_CARBON_TRANSFER_POWER, src, -backup.charge, TRUE)
	TEST_ASSERT(!backup.charge && recipient.IsUnconscious(), "Полный разряд не отключил шасси.")
	other.give(100)
	RegisterSignal(recipient, COMSIG_CARBON_CHECK_POWER, PROC_REF(detach))
	backup.on_life(2, 7)
	TEST_ASSERT(!backup.owner && !backup.charge && other.charge == 100, "Снятие внутри проверки потратило энергию или зарядило чужой модуль.")
	var/mob/living/carbon/human/spectre = allocate(/mob/living/carbon/human)
	spectre.set_species(/datum/species/spectrebot)
	spectre.set_nutrition(NUTRITION_LEVEL_FULL / 2)
	TEST_ASSERT(backup.Insert(spectre), "Spectre не принял пустой резервный модуль.")
	backup.on_life(2, 8)
	var/datum/power_report/shared = allocate(/datum/power_report, spectre)
	TEST_ASSERT(!shared.device && shared.shared_percent == 50 && shared.reserve_percent == 0 && !backup.charge, "Пустой аккумулятор скрыл или израсходовал внутренний запас Spectre.")
	cell.charge = 3
	TEST_ASSERT(spectre.get_organ_socket(ORGAN_SLOT_POWER_CELL)?.install(cell), "Не удалось установить батарею Spectre.")
	backup.on_life(2, 9)
	TEST_ASSERT(!cell.charge && backup.charge == 3 && !spectre.IsUnconscious(), "Первая порция заряда не включила пустой резерв при исчерпании ячейки.")
	TEST_ASSERT(extract_cell(spectre, cell) && !spectre.IsUnconscious(), "Снятие пустой ячейки отключило Spectre с заряженным резервом.")
	SEND_SIGNAL(spectre, COMSIG_CARBON_TRANSFER_POWER, src, -3, TRUE)
	TEST_ASSERT(!backup.charge && !spectre.nutrition && spectre.IsUnconscious(), "Разряд резерва оставил копию его заряда в общем запасе.")
	spectre.adjust_nutrition(10)
	SEND_SIGNAL(spectre, COMSIG_CARBON_POWER_UPDATED)
	TEST_ASSERT(!spectre.IsUnconscious() && !backup.charge && spectre.nutrition == 10, "Внутреннее питание не восстановилось после разряда съёмного накопителя.")

// Последний запуск принудительно снимает оба бакета: все 80 секунд должны дойти до резерва.
/datum/unit_test/species_backup_life_time/Run()
	for(var/outer_phase in 0 to 3)
		for(var/organ_phase in 0 to 1)
			check_phases(outer_phase, organ_phase)

/datum/unit_test/species_backup_life_time/proc/check_phases(outer_phase, organ_phase)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	body.environment_processing_immune = TRUE
	body.life_stagger_phase = outer_phase
	body.life_periodic_phase = organ_phase
	var/obj/item/organ/accessory/power_module/backup/backup = allocate(/obj/item/organ/accessory/power_module/backup)
	TEST_ASSERT(backup.Insert(body), "Не удалось установить резерв для фаз [outer_phase]/[organ_phase].")
	var/turf/location = get_turf(body)
	var/mob/living/carbon/human/player_mob = allocate(/mob/living/carbon/human, locate(1, 1, location.z))
	TEST_ASSERT(ssmobs_bucket_register_far_player(body, player_mob), "Не удалось задать дальний Life.")
	for(var/times_fired in 1 to 39)
		if(body.life_next_fire <= times_fired)
			body.Life(2, times_fired)
	// При возвращении к игроку остаток времени меньше четырёх секунд тоже обязан обработаться.
	body.life_next_fire = 0
	body.life_stagger_phase = 0
	body.life_periodic_phase = 0
	body.Life(2, 40)
	ssmobs_bucket_unregister_far_player(body, player_mob)
	TEST_ASSERT_EQUAL(backup.charge, 400, "За 80 секунд фазы [outer_phase]/[organ_phase] дали [backup.charge] GQ вместо 400.")
	TEST_ASSERT_EQUAL(body.organ_life_time_debt, 0, "После обработки последнего интервала остался долг органной стадии.")

/datum/unit_test/species_backup_irregular_time/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	body.life_periodic_phase = 0
	var/obj/item/organ/accessory/power_module/backup/backup = allocate(/obj/item/organ/accessory/power_module/backup)
	TEST_ASSERT(backup.Insert(body), "Не удалось установить резерв для нерегулярного интервала.")
	body.BiologicalLife(2, 1)
	TEST_ASSERT_EQUAL(backup.charge, 0, "Органный бакет не сохранил короткий отложенный интервал.")
	body.BiologicalLife(3, 3)
	TEST_ASSERT_EQUAL(backup.charge, 25, "Нечётная фаза заблокировала накопленные пять секунд или повторно умножила их.")
	body.BiologicalLife(1, 4)
	TEST_ASSERT_EQUAL(backup.charge, 30, "Короткий фазовый тик потерял секунду или учёл её дважды.")

/datum/unit_test/species_backup_accumulator/proc/block_charge(mob/living/carbon/body)
	SIGNAL_HANDLER
	return POWER_CAP_BLOCKED

/datum/unit_test/species_backup_accumulator/proc/unplug_cell(mob/living/carbon/body, datum/requester, amount, exact, obj/item/stock_parts/cell/cell)
	SIGNAL_HANDLER
	UnregisterSignal(body, COMSIG_CARBON_CHECK_POWER)
	extract_cell(body, cell)

/datum/unit_test/species_backup_accumulator/proc/detach(mob/living/carbon/body, obj/item/organ/requester)
	SIGNAL_HANDLER
	UnregisterSignal(body, COMSIG_CARBON_CHECK_POWER)
	requester.Remove(TRUE)

/datum/unit_test/species_power_module_order/Run()
	var/saver = /obj/item/organ/accessory/power_module/power_saving
	var/generator = /obj/item/organ/accessory/power_module/coolant_generator
	var/reserve = /obj/item/organ/accessory/power_module/backup
	var/list/orders = list(
		list(saver, generator, reserve), list(saver, reserve, generator),
		list(generator, saver, reserve), list(generator, reserve, saver),
		list(reserve, saver, generator), list(reserve, generator, saver),
	)
	for(var/list/order as anything in orders)
		check_order(order)

/datum/unit_test/species_power_module_order/proc/check_order(list/order)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	var/datum/component/mood/mood = body.GetComponent(/datum/component/mood)
	if(mood)
		mood.sanity = SANITY_DISTURBED
	body.satiety = 0
	var/datum/reagent/water/water = allocate(/datum/reagent/water)
	body.blood_volume = BLOOD_VOLUME_NORMAL / 2
	body.integrating_blood = 0
	water.on_mob_life(body)
	var/normal = body.integrating_blood
	var/before = cell.charge
	body.dna.species.consume_nutrition(body)
	var/stock_cost = before - cell.charge
	TEST_ASSERT(stock_cost > 0 && normal > 0, "У штатного IPC нет расхода заряда или восстановления от воды.")
	// Все одиночные модули и пары встречаются среди первых шагов шести перестановок.
	for(var/module_type in order)
		var/obj/item/organ/accessory/power_module/module = allocate(module_type)
		TEST_ASSERT(module.Insert(body), "Не удалось установить [module_type] в порядке [order.Join(", ")].")
		var/has_generator = !!body.getorganslot(ORGAN_SLOT_COOLANT_GENERATOR)
		var/has_saver = !!body.getorganslot(ORGAN_SLOT_POWER_SAVING)
		var/expected_ratio = has_generator ? (has_saver ? 0.69 : 1.15) : (has_saver ? 0.6 : 1)
		before = cell.charge
		body.dna.species.consume_nutrition(body)
		var/spent = before - cell.charge
		TEST_ASSERT(abs(spent - stock_cost * expected_ratio) < 0.01, "После [module_type] потрачено [spent] GQ при штатных [stock_cost] GQ и коэффициенте [expected_ratio].")
		body.integrating_blood = 0
		water.on_mob_life(body)
		TEST_ASSERT_EQUAL(body.integrating_blood, normal * (has_generator ? 5 : 1), "После [module_type] неверное восстановление от воды.")

	var/obj/item/organ/accessory/power_module/backup/backup = body.getorganslot(ORGAN_SLOT_BACKUP_POWER)
	var/datum/biological_tick/tick = allocate(/datum/biological_tick, body)
	before = cell.charge
	GLOB.default_carbon_biology.process_organs(body, 2, 1, tick)
	TEST_ASSERT(backup.charge == 10 && cell.charge == before - 10, "Неверная передача в резерв при порядке [order.Join(", ")].")
	SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, -cell.charge, TRUE)
	SEND_SIGNAL(body, COMSIG_CARBON_POWER_DEVICE, src)
	TEST_ASSERT(!cell.charge && backup.charge == 9 && !body.IsUnconscious(), "После разрядки ячейки резерв не оплатил устройство ровно один раз.")
	TEST_ASSERT(extract_cell(body, cell), "Не удалось отключить основную ячейку.")
	allocated += cell
	GLOB.default_carbon_biology.process_organs(body, 2, 2, tick)
	TEST_ASSERT(backup.charge == 9 && !body.IsUnconscious(), "Снятие батареи отключило шасси или позволило резерву зарядиться от себя.")
	cell.give(100)
	TEST_ASSERT(body.get_organ_socket(ORGAN_SLOT_POWER_CELL)?.install(cell), "Не удалось вернуть основную ячейку.")
	SEND_SIGNAL(body, COMSIG_CARBON_POWER_DEVICE, src)
	GLOB.default_carbon_biology.process_organs(body, 2, 3, tick)
	TEST_ASSERT(backup.charge == 19 && cell.charge == 89, "После возврата ячейки не восстановились приоритет питания и зарядка резерва.")
	backup.Remove(TRUE)
	TEST_ASSERT(!backup.signal_procs?[body]?[COMSIG_CARBON_POST_ORGAN_LIFE], "Снятый резерв остался подписан на завершение тика.")
	GLOB.default_carbon_biology.process_organs(body, 2, 4, tick)
	TEST_ASSERT(backup.charge == 19 && cell.charge == 89, "Снятый резерв продолжил заряжаться.")
	TEST_ASSERT(backup.Insert(body), "Резерв не вернулся в шасси после извлечения.")
	GLOB.default_carbon_biology.process_organs(body, 2, 5, tick)
	TEST_ASSERT(backup.charge == 29 && cell.charge == 79, "При повторной установке резерв пропустил зарядку или получил её дважды.")

// При почти пустой ячейке в этом же тике приходят энергия из пищи и запрос на зарядку резерва.
/datum/unit_test/species_power_generation_order/Run()
	var/processor = ORGAN_SLOT_LIVER
	var/converter = ORGAN_SLOT_BIOGENERATOR
	var/reserve = ORGAN_SLOT_BACKUP_POWER
	var/list/orders = list(
		list(processor, converter, reserve), list(processor, reserve, converter),
		list(converter, processor, reserve), list(converter, reserve, processor),
		list(reserve, processor, converter), list(reserve, converter, processor),
	)
	for(var/list/order as anything in orders)
		check_generation(order)

/datum/unit_test/species_power_generation_order/proc/check_generation(list/order)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	var/obj/item/organ/liver/ipc/processor = body.getorganslot(ORGAN_SLOT_LIVER)
	var/obj/item/organ/biogenerator/converter = allocate(/obj/item/organ/biogenerator)
	var/obj/item/organ/accessory/power_module/backup/backup = allocate(/obj/item/organ/accessory/power_module/backup)
	processor.Remove(TRUE)
	allocated += processor
	var/list/parts = list(ORGAN_SLOT_LIVER = processor, ORGAN_SLOT_BIOGENERATOR = converter, ORGAN_SLOT_BACKUP_POWER = backup)
	for(var/slot in order)
		var/obj/item/organ/part = parts[slot]
		TEST_ASSERT(part.Insert(body), "Не удалось установить [slot] в порядке [order.Join(", ")].")
	SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, 1 - cell.charge, TRUE)
	TEST_ASSERT(cell.charge == 1 && !backup.charge && !body.IsUnconscious(), "Не удалось подготовить последний 1 GQ в ячейке.")
	body.reagents.add_reagent(/datum/reagent/consumable/nutriment, 1)
	TEST_ASSERT(body.BiologicalLife(1, body.life_periodic_phase), "Тик с преобразованием пищи прерван.")
	// Процессор перерабатывает одну дозу в 2 единицы питания. Первый GQ уходит на шасси.
	var/generated = 2 * SYNTH_GQ_PER_NUTRITION * 1.25
	TEST_ASSERT(!body.IsUnconscious() && cell.charge + backup.charge == generated, "При порядке [order.Join(", ")] получено [cell.charge] + [backup.charge] GQ вместо [generated] GQ.")
	TEST_ASSERT_EQUAL(backup.charge, 5, "При порядке [order.Join(", ")] резерв не получил порцию энергии за переданную секунду.")

/datum/unit_test/species_biogenerator_failure/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	var/obj/item/organ/biogenerator/converter = allocate(/obj/item/organ/biogenerator)
	var/datum/reagent/consumable/food = allocate(/datum/reagent/consumable)
	TEST_ASSERT(converter.Insert(body), "Не установлен биогенератор для проверки отказа.")
	SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, -cell.charge, TRUE)
	for(var/level in list(0.5, 1, 0))
		converter.setOrganDamage(level * converter.maxHealth)
		check_converter(body, cell, food, level < 1)
	converter.organ_flags |= ORGAN_SYNTHETIC_EMP
	check_converter(body, cell, food, FALSE)
	converter.emp_act(1)
	TEST_ASSERT(HAS_TRAIT_FROM(body, TRAIT_NO_PROCESS_FOOD, SPECIES_TRAIT), "При отказе от ЭМИ видовой запрет питания не вернулся.")
	converter.clear_emp_damage()
	check_converter(body, cell, food, TRUE)

/datum/unit_test/species_biogenerator_failure/proc/check_converter(mob/living/carbon/human/body, obj/item/stock_parts/cell/cell, datum/reagent/consumable/food, working)
	var/before = cell.charge
	SEND_SIGNAL(body, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 10, 0)
	var/gain = cell.charge - before
	TEST_ASSERT_EQUAL(gain, SYNTH_GQ_PER_NUTRITION * (working ? 1.25 : 1), "Неверный коэффициент внешней зарядки при исправности биогенератора [working].")
	TEST_ASSERT_EQUAL(!is_reagent_processing_invalid(food, body), working, "Пригодность пищи не соответствует состоянию биогенератора.")

/datum/unit_test/species_biogenerator_pump/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	var/obj/item/organ/biogenerator/converter = allocate(/obj/item/organ/biogenerator)
	var/obj/item/organ/cyberimp/chest/nutriment/pump = allocate(/obj/item/organ/cyberimp/chest/nutriment)
	TEST_ASSERT(converter.Insert(body) && pump.Insert(body), "Не установлены биогенератор и питательный насос.")
	SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, 1000 - cell.charge, TRUE)
	TEST_ASSERT(cell.charge == 1000 && body.nutrition <= pump.hunger_threshold, "Не удалось подготовить шасси к работе насоса.")
	converter.setOrganDamage(converter.maxHealth)
	pump.on_life(2, 1)
	TEST_ASSERT(!pump.synthesizing && cell.charge == 1000, "Насос восполнил питание при сломанном биогенераторе.")
	TEST_ASSERT(HAS_TRAIT_FROM(body, TRAIT_NO_PROCESS_FOOD, SPECIES_TRAIT), "Поломка не вернула видовой запрет питания.")
	converter.Remove(TRUE)
	TEST_ASSERT(converter.Insert(body) && HAS_TRAIT_FROM(body, TRAIT_NO_PROCESS_FOOD, SPECIES_TRAIT), "Повторная установка сломанного биогенератора разрешила питание.")
	ADD_TRAIT(body, TRAIT_NO_PROCESS_FOOD, TRAIT_SOURCE_UNIT_TESTS)
	converter.fully_heal_organ(TRUE)
	TEST_ASSERT(!HAS_TRAIT_FROM(body, TRAIT_NO_PROCESS_FOOD, SPECIES_TRAIT) && HAS_TRAIT_FROM(body, TRAIT_NO_PROCESS_FOOD, TRAIT_SOURCE_UNIT_TESTS), "Ремонт изменил чужое ограничение или оставил видовой запрет.")
	REMOVE_TRAIT(body, TRAIT_NO_PROCESS_FOOD, TRAIT_SOURCE_UNIT_TESTS)
	pump.on_life(2, 2)
	TEST_ASSERT(pump.synthesizing && cell.charge > 1000, "Насос не возобновил питание после ремонта.")
	converter.Remove(TRUE)
	TEST_ASSERT(HAS_TRAIT_FROM(body, TRAIT_NO_PROCESS_FOOD, SPECIES_TRAIT), "Извлечение отремонтированного модуля не вернуло ограничение.")

/datum/unit_test/species_biogenerator_emp/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	var/obj/item/organ/biogenerator/converter = allocate(/obj/item/organ/biogenerator)
	var/obj/item/organ/accessory/power_module/backup/backup = allocate(/obj/item/organ/accessory/power_module/backup)
	TEST_ASSERT(converter.Insert(body) && backup.Insert(body), "Не установлены преобразователь и резерв.")
	backup.on_life(2, 1)
	var/before = cell.charge
	TEST_ASSERT(before > 0 && backup.charge == 10, "Не подготовлены оба физических источника.")
	// Ячейка получает собственный импульс на этапе COMSIG_CARBON_POWER_EMP.
	converter.emp_act(1)
	if(cell.charge != before)
		TEST_FAIL("ЭМИ биогенератора дополнительно списал [before - cell.charge] GQ с основной ячейки.")
	TEST_ASSERT(extract_cell(body, cell), "Не удалось извлечь ячейку после импульса.")
	allocated += cell
	converter.emp_act(1)
	TEST_ASSERT(backup.charge == 10 && !body.IsUnconscious(), "ЭМИ биогенератора опустошил подключённый резерв.")

/datum/unit_test/species_biogenerator_shared_reserve/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/spectrebot)
	var/obj/item/organ/stomach/ipc/stomach = body.getorganslot(ORGAN_SLOT_STOMACH)
	var/obj/item/organ/biogenerator/converter = allocate(/obj/item/organ/biogenerator)
	TEST_ASSERT(istype(stomach) && converter.Insert(body), "Не подготовлен общий запас с двумя органами.")
	body.set_nutrition(NUTRITION_LEVEL_FULL / 2)
	converter.emp_act(1)
	TEST_ASSERT_EQUAL(body.nutrition, NUTRITION_LEVEL_FULL / 2, "Дополнительный орган вызвал вторую утечку общего запаса.")
	stomach.emp_act(1)
	TEST_ASSERT_EQUAL(body.nutrition, NUTRITION_LEVEL_FULL / 2 - 50, "Штатный накопитель не списал 50 единиц общего запаса.")
	stomach.Remove(TRUE)
	allocated += stomach
	TEST_ASSERT(SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_RESERVE, "Биогенератор не принял роль отсутствующего штатного накопителя.")
	converter.setOrganDamage(converter.maxHealth)
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_RESERVE), "Сломанный биогенератор продолжил предлагать общий запас.")
	converter.setOrganDamage(0)
	converter.emp_act(1)
	TEST_ASSERT_EQUAL(body.nutrition, NUTRITION_LEVEL_FULL / 2 - 100, "После ремонта биогенератор не принял ЭМИ как единственный накопитель.")

/datum/unit_test/species_power_module_damage/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/datum/component/mood/mood = body.GetComponent(/datum/component/mood)
	if(mood)
		mood.sanity = SANITY_DISTURBED
	body.satiety = 0
	body.blood_volume = BLOOD_VOLUME_NORMAL / 2
	body.integrating_blood = 0
	var/datum/reagent/water/water = allocate(/datum/reagent/water)
	water.on_mob_life(body)
	var/normal = body.integrating_blood
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	var/before = cell.charge
	body.dna.species.consume_nutrition(body)
	var/stock_cost = before - cell.charge
	TEST_ASSERT(stock_cost > 0 && normal > 0, "Не измерены базовые расход энергии и восстановление от воды.")
	var/obj/item/organ/accessory/power_module/power_saving/saver = allocate(/obj/item/organ/accessory/power_module/power_saving)
	var/obj/item/organ/accessory/power_module/coolant_generator/generator = allocate(/obj/item/organ/accessory/power_module/coolant_generator)
	var/obj/item/organ/accessory/power_module/backup/backup = allocate(/obj/item/organ/accessory/power_module/backup)
	for(var/obj/item/organ/part as anything in list(saver, generator, backup))
		TEST_ASSERT(part.Insert(body), "Не установлен модуль [part] для проверки повреждений.")
		part.setOrganDamage(part.maxHealth / 2)
	check_output(body, water, stock_cost * 0.69, normal * 5, 10)
	saver.setOrganDamage(saver.maxHealth)
	check_output(body, water, stock_cost * 1.15, normal * 5, 10)
	generator.setOrganDamage(generator.maxHealth)
	check_output(body, water, stock_cost, normal, 10)
	backup.setOrganDamage(backup.maxHealth)
	saver.setOrganDamage(0)
	check_output(body, water, stock_cost * 0.6, normal, 0)
	TEST_ASSERT_EQUAL(backup.charge, 30, "Отказ резерва уничтожил или создал заряд.")
	backup.setOrganDamage(0)
	generator.setOrganDamage(0)
	check_output(body, water, stock_cost * 0.69, normal * 5, 10)

/datum/unit_test/species_power_module_damage/proc/check_output(mob/living/carbon/human/body, datum/reagent/water/water, expected_cost, expected_recovery, expected_transfer)
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	var/obj/item/organ/accessory/power_module/backup/backup = body.getorganslot(ORGAN_SLOT_BACKUP_POWER)
	var/before = cell.charge
	var/stored = backup.charge
	body.dna.species.consume_nutrition(body)
	backup.on_life(2, 1)
	var/spent = before + stored - cell.charge - backup.charge
	TEST_ASSERT(abs(spent - expected_cost) < 0.01, "Шасси потратило [spent] GQ вместо [expected_cost] GQ.")
	TEST_ASSERT_EQUAL(backup.charge - stored, expected_transfer, "Неверная скорость подзарядки повреждённого резерва.")
	body.integrating_blood = 0
	water.on_mob_life(body)
	TEST_ASSERT_EQUAL(body.integrating_blood, expected_recovery, "Восстановление хладагента не соответствует состоянию генератора.")

/datum/unit_test/species_power_module_emp/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	var/obj/item/organ/accessory/power_module/backup/backup = allocate(/obj/item/organ/accessory/power_module/backup)
	var/obj/item/organ/accessory/power_module/power_saving/saver = allocate(/obj/item/organ/accessory/power_module/power_saving)
	var/obj/item/organ/accessory/power_module/coolant_generator/generator = allocate(/obj/item/organ/accessory/power_module/coolant_generator)
	TEST_ASSERT(backup.Insert(body) && saver.Insert(body) && generator.Insert(body), "Не собран комплект для проверки ЭМИ.")
	SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, 1010 - cell.charge, TRUE)
	backup.on_life(2, 1)
	TEST_ASSERT(cell.charge == 1000 && backup.charge == 10, "Не удалось подготовить независимые запасы энергии.")
	var/normal = body.physiology.hunger_mod
	// Раздельные этапы воздействия исключают случайные повреждения прочих органов и оглушение от самого удара.
	SEND_SIGNAL(body, COMSIG_CARBON_PRE_ORGAN_EMP, 1)
	SEND_SIGNAL(body, COMSIG_CARBON_POWER_EMP, 1)
	TEST_ASSERT(abs(body.physiology.hunger_mod - normal * 5) < 0.001, "Защита от ЭМИ заменила модификаторы шасси.")
	// Мгновенная потеря 40%, затем первая доля утечки до 10% от остатка.
	TEST_ASSERT(cell.charge >= 540 && cell.charge < 600 && backup.charge == 10, "ЭМИ нарушило изоляцию источников или размер списания: [cell.charge] и [backup.charge] GQ.")
	var/after_emp = cell.charge
	TEST_ASSERT(extract_cell(body, cell), "Не удалось отсоединить затронутую ЭМИ ячейку.")
	allocated += cell
	SEND_SIGNAL(body, COMSIG_CARBON_POWER_EMP, 1)
	TEST_ASSERT(cell.charge == after_emp && backup.charge == 10 && !body.IsUnconscious(), "Разряд пустого гнезда затронул резерв или извлечённую ячейку.")
	SEND_SIGNAL(body, COMSIG_CARBON_POWER_DEVICE, src)
	TEST_ASSERT_EQUAL(backup.charge, 9, "После ЭМИ временная защита умножила разовый расход устройства.")

// Один и тот же запас в 1 000 GQ при нейтральной сытости. Резерв перераспределяет заряд, но не добавляет циклов.
/datum/unit_test/species_power_autonomy/Run()
	var/saver = /obj/item/organ/accessory/power_module/power_saving
	var/generator = /obj/item/organ/accessory/power_module/coolant_generator
	for(var/with_backup in list(FALSE, TRUE))
		check_discharge(list(), with_backup, 55)
		check_discharge(list(saver), with_backup, 91)
		check_discharge(list(generator), with_backup, 48)
		check_discharge(list(saver, generator), with_backup, 79)

/datum/unit_test/species_power_autonomy/proc/check_discharge(list/modules, with_backup, expected_cycles)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	var/datum/component/mood/mood = body.GetComponent(/datum/component/mood)
	if(mood)
		mood.sanity = SANITY_DISTURBED
	body.satiety = 0
	if(with_backup)
		modules += /obj/item/organ/accessory/power_module/backup
	for(var/module_type in modules)
		var/obj/item/organ/accessory/power_module/module = allocate(module_type)
		TEST_ASSERT(module.Insert(body), "Не установлен [module_type] для проверки автономности.")
	var/obj/item/organ/accessory/power_module/backup/backup = body.getorganslot(ORGAN_SLOT_BACKUP_POWER)
	SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, 1000 - cell.charge, TRUE)
	TEST_ASSERT(cell.charge == 1000 && !backup?.charge && !body.IsUnconscious(), "Не удалось задать одинаковый начальный заряд.")
	var/used_backup = FALSE
	for(var/cycle in 1 to expected_cycles)
		body.dna.species.consume_nutrition(body)
		if(backup)
			var/remaining = cell.charge + backup.charge
			backup.on_life(2, cycle)
			TEST_ASSERT(abs(cell.charge + backup.charge - remaining) < 0.001, "Передача в резерв изменила запас энергии на цикле [cycle].")
			if(!cell.charge && backup.charge > 0)
				used_backup = TRUE
		TEST_ASSERT_EQUAL(!!body.IsUnconscious(), cycle == expected_cycles, "Неверный момент отключения: [cycle] из [expected_cycles], модули: [modules.Join(", ")].")
	TEST_ASSERT(!cell.charge && !backup?.charge && used_backup == with_backup, "После разряда осталась энергия или не было перехода на резерв.")

/datum/unit_test/species_power_priority/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	var/obj/item/organ/test_capacitor/first = allocate(/obj/item/organ/test_capacitor)
	var/obj/item/organ/test_capacitor/second = allocate(/obj/item/organ/test_capacitor)
	second.slot = "test_capacitor_b"
	TEST_ASSERT(second.Insert(body) && first.Insert(body), "Не удалось установить два независимых источника.")
	TEST_ASSERT(first.accumulate(10) && second.accumulate(10), "Не удалось зарядить оба резерва.")
	TEST_ASSERT(extract_cell(body, cell), "Не удалось снять ячейку перед проверкой приоритетов.")
	allocated += cell
	TEST_ASSERT(SEND_SIGNAL(body, COMSIG_CARBON_POWER_DEVICE, src) & COMPONENT_POWER_TRANSFERRED, "Встроенный потребитель остался без питания.")
	TEST_ASSERT(first.energy == 9 && second.energy == 10, "Приоритет источников зависел от порядка установки.")
	var/datum/component/power_supply/supply = body.GetComponent(/datum/component/power_supply)
	var/datum/power_source/secondary
	for(var/datum/power_source/offer as anything in supply.sources.outputs)
		if(offer.device == second)
			secondary = offer
			break
	TEST_ASSERT_NOTNULL(secondary, "Второй конденсатор не предложил своё питание.")
	TEST_ASSERT(supply.transfer(body, src, -1, TRUE, secondary) & COMPONENT_POWER_REJECTED, "Явная передача в обход приоритета списала энергию со второго конденсатора.")
	TEST_ASSERT(first.energy == 9 && second.energy == 10, "Отклонённый расход изменил запас конденсаторов.")
	// Дополнительная заявка со спорным адресом исключает обе привязки первого слота.
	supply.sources.offer_supply(second, first.slot, TYPE_PROC_REF(/obj/item/organ/test_capacitor, supply_level), TYPE_PROC_REF(/obj/item/organ/test_capacitor, discharge))
	SEND_SIGNAL(body, COMSIG_CARBON_POWER_UPDATED)
	TEST_ASSERT(supply.sources.select_output(body) == secondary && body.nutrition == second.energy / SYNTH_GQ_PER_NUTRITION, "Показания шасси или выбор поставщика учитывают конфликтующий слот.")
	second.Remove(TRUE)
	TEST_ASSERT(second.Insert(body), "Повторное подключение не удалось.")
	SEND_SIGNAL(body, COMSIG_CARBON_POWER_DEVICE, src)
	TEST_ASSERT(first.energy == 8 && second.energy == 10, "После перестановки сменился порядок расхода.")
	RegisterSignal(body, COMSIG_CARBON_CHECK_POWER, PROC_REF(unplug))
	var/result = SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, -1, TRUE)
	TEST_ASSERT((result & COMPONENT_POWER_REJECTED) && !first.owner && first.energy == 8 && second.energy == 10, "Подмена внутри проверки списала энергию старого или нового источника.")
	TEST_ASSERT(!body.IsUnconscious(), "Переключение между исправными источниками вызвало обморок.")
	var/datum/status_effect/incapacitating/unconscious/other = body.Unconscious(12 SECONDS, TRUE, TRUE)
	var/expiration = other.duration
	qdel(second)
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SUPPLIED), "Удалённый накопитель продолжает питать тело.")
	TEST_ASSERT(body.get_organ_socket(ORGAN_SLOT_POWER_CELL)?.install(cell), "Возврат питания не удался.")
	TEST_ASSERT(other == body.IsUnconscious() && other.duration == expiration, "Запуск шасси изменил срок чужого обморока.")

/datum/unit_test/species_power_priority/proc/unplug(mob/living/carbon/body, datum/requester, amount, exact, obj/item/organ/test_capacitor/target)
	SIGNAL_HANDLER
	UnregisterSignal(body, COMSIG_CARBON_CHECK_POWER)
	if(istype(target))
		target.Remove(TRUE)

// Считаем вызовы самой перерисовки, не добавляя батарее подписку на обновление иконки.
/obj/item/stock_parts/cell/test_power_indicator
	maxcharge = 1000
	var/redraws = 0

/obj/item/stock_parts/cell/test_power_indicator/update_icon(updates = ALL)
	redraws++
	return ..()

/datum/unit_test/species_power_cell_indicator
	var/notifications = 0

/datum/unit_test/species_power_cell_indicator/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/stock_parts/cell/test_power_indicator/cell = allocate(/obj/item/stock_parts/cell/test_power_indicator)
	TEST_ASSERT(body.get_organ_socket(ORGAN_SLOT_POWER_CELL)?.install(cell, replace_stock = TRUE), "Не установлена батарея для проверки индикатора.")
	// Ровно на порогах 98%, 6% и 1% уже отображается более высокий уровень.
	check_indicator(body, cell, 980, "cell-o2", 0)
	check_indicator(body, cell, 979, "cell-o1", 1)
	check_indicator(body, cell, 60, "cell-o1", 0)
	check_indicator(body, cell, 59, "cell-o1_blink", 1)
	check_indicator(body, cell, 10, "cell-o1_blink", 0)
	check_indicator(body, cell, 9, null, 1)
	check_indicator(body, cell, 0, null, 0)
	check_indicator(body, cell, 10, "cell-o1_blink", 1)
	check_indicator(body, cell, 60, "cell-o1", 1)
	check_indicator(body, cell, 980, "cell-o2", 1)
	check_indicator(body, cell, 981, "cell-o2", 0)
	// Предыдущая запись миновала перерисовку, а следующий расход не пересекает порог.
	cell.charge = 700
	check_indicator(body, cell, 699, "cell-o1", 1)
	RegisterSignal(cell, COMSIG_ATOM_UPDATED_ICON, PROC_REF(on_updated_icon))
	check_indicator(body, cell, 698, "cell-o1", 1)
	UnregisterSignal(cell, COMSIG_ATOM_UPDATED_ICON)
	TEST_ASSERT_EQUAL(notifications, 1, "Подписчик не получил обычное обновление иконки.")
	check_indicator(body, cell, 697, "cell-o1", 0)
	// Экипировка и снятие предмета меняют флаг его блокера даже внутри одного диапазона заряда.
	cell.blocks_emissive = EMISSIVE_BLOCK_GENERIC
	cell.update_icon()
	var/original_flags = cell.appearance_flags
	check_blocker(cell)
	cell.appearance_flags = original_flags ^ NO_CLIENT_COLOR
	check_indicator(body, cell, 696, "cell-o1", 1)
	check_blocker(cell)
	check_indicator(body, cell, 695, "cell-o1", 0)
	cell.appearance_flags = original_flags
	check_indicator(body, cell, 694, "cell-o1", 1)
	check_blocker(cell)
	check_indicator(body, cell, 693, "cell-o1", 0)

/datum/unit_test/species_power_cell_indicator/proc/check_blocker(obj/item/stock_parts/cell/cell)
	var/blockers = 0
	for(var/mutable_appearance/overlay as anything in cell.overlays)
		if(overlay.icon_state != cell.icon_state)
			continue
		blockers++
		TEST_ASSERT_EQUAL(overlay.appearance_flags & NO_CLIENT_COLOR, cell.appearance_flags & NO_CLIENT_COLOR, "При [cell.charge] GQ блокер не повторил флаг ячейки. Флаги слоя [overlay.appearance_flags], предмета [cell.appearance_flags].")
	TEST_ASSERT_EQUAL(blockers, 1, "При [cell.charge] GQ ожидался один блокер. Режим [cell.blocks_emissive], слои [overlays2text(cell.overlays)].")

/datum/unit_test/species_power_cell_indicator/proc/on_updated_icon(obj/item/stock_parts/cell/cell)
	SIGNAL_HANDLER
	notifications++

/datum/unit_test/species_power_cell_indicator/proc/check_indicator(mob/living/carbon/body, obj/item/stock_parts/cell/test_power_indicator/cell, target, expected_state, expected_redraws)
	var/before = cell.redraws
	var/result = SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, target - cell.charge, TRUE)
	TEST_ASSERT((result & COMPONENT_POWER_TRANSFERRED) && cell.charge == target, "Не удалось установить [target] GQ штатным обменом.")
	var/indicator
	for(var/mutable_appearance/overlay as anything in cell.overlays)
		if(overlay.icon_state in list("cell-o2", "cell-o1", "cell-o1_blink"))
			TEST_ASSERT_NULL(indicator, "При [target] GQ на батарее сразу два индикатора.")
			indicator = overlay.icon_state
	TEST_ASSERT_EQUAL(indicator, expected_state, "Неверное отображение [target] GQ на батарее.")
	TEST_ASSERT_EQUAL(cell.redraws - before, expected_redraws, "Лишняя или пропущенная перерисовка при [target] GQ.")

/datum/unit_test/species_power_cell_custom_indicator/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/stock_parts/cell/microfusion/cell = allocate(/obj/item/stock_parts/cell/microfusion)
	TEST_ASSERT(body.get_organ_socket(ORGAN_SLOT_POWER_CELL)?.install(cell, replace_stock = TRUE), "Не установлена ячейка с собственным индикатором.")
	// У микротермоядерной ячейки первый огонёк виден даже ниже одного процента.
	SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, 1, TRUE)
	TEST_ASSERT_EQUAL(cell.charge, 1, "Зарядка особой ячейки прервана.")
	TEST_ASSERT(iconstate2appearance(cell.icon, "cell-o1") in cell.overlays, "При малом заряде особая ячейка потеряла собственный индикатор.")
	SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, cell.maxcharge - cell.charge, TRUE)
	TEST_ASSERT((iconstate2appearance(cell.icon, "cell-o2") in cell.overlays) && !(iconstate2appearance(cell.icon, "cell-o1") in cell.overlays), "Полная особая ячейка не переключила индикатор.")

// Имитирует отказ оборудования на последнем этапе, когда обе стороны уже согласовали обмен.
/obj/item/stock_parts/cell/test_reject_charge
	name = "test charge sink"
	start_charged = FALSE

/obj/item/stock_parts/cell/test_reject_charge/give(amount)
	return FALSE

/datum/unit_test/species_power_exchange/Run()
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	donor.set_species(/datum/species/ipc)
	recipient.set_species(/datum/species/ipc)
	var/obj/item/organ/biogenerator/generator = allocate(/obj/item/organ/biogenerator)
	TEST_ASSERT(generator.Insert(donor), "Не удалось установить преобразователь отправителя.")
	var/obj/item/stock_parts/cell/source = donor.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	var/obj/item/stock_parts/cell/target = recipient.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	var/obj/item/organ/cyberimp/arm/power_cord/module = donor.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG)
	var/obj/item/apc_powercord/cord = locate() in module
	module.Extend(cord)
	var/datum/power_connection/from = allocate(/datum/power_connection, donor, cord)
	var/datum/power_connection/destination = allocate(/datum/power_connection, recipient)
	TEST_ASSERT(from.refresh() && destination.refresh(), "Не установилось соединение с накопителями.")
	TEST_ASSERT(!destination.prepare(src, 1), "Полный накопитель согласился принять заряд.")
	// Оставляем свободную ёмкость, чтобы ограничение maxcharge не скрыло повторную конвертацию возврата.
	source.use(5 * SYNTH_GQ_PER_NUTRITION)
	SEND_SIGNAL(donor, COMSIG_CARBON_POWER_UPDATED)
	var/original = source.charge
	var/obj/item/stock_parts/cell/broken = allocate(/obj/item/stock_parts/cell/test_reject_charge)
	var/datum/power_exchange/withdrawal = from.prepare(cord, -2)
	var/datum/power_exchange/deposit = allocate(/datum/power_exchange)
	deposit.storage = broken
	deposit.requester = cord
	TEST_ASSERT(withdrawal && broken.prepare_exchange(deposit, 100), "Не удалось сформировать заявку на выдачу энергии.")
	TEST_ASSERT_EQUAL(source.charge, original, "Согласование потратило энергию до согласия второй стороны.")
	TEST_ASSERT(!withdrawal.send_to(deposit) && withdrawal.committed && deposit.committed, "Не воспроизведён отказ получателя после успешного списания.")
	TEST_ASSERT(!broken.charge && source.charge == original, "Возврат потерял заряд или повторно применил коэффициент генератора.")
	qdel(withdrawal)
	target.use(4 * SYNTH_GQ_PER_NUTRITION)
	SEND_SIGNAL(recipient, COMSIG_CARBON_POWER_UPDATED)
	var/before = target.charge
	withdrawal = from.prepare(cord, -2)
	deposit = destination.prepare(src, 2)
	TEST_ASSERT(withdrawal && deposit, "Второй обмен не был согласован.")
	RegisterSignal(recipient, COMSIG_LIVING_POWER_CAPABILITIES, PROC_REF(veto))
	TEST_ASSERT(!withdrawal.send_to(deposit) && !withdrawal.committed, "Запрет после подготовки не остановил списание.")
	SEND_SIGNAL(recipient, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 10, 0)
	TEST_ASSERT(source.charge == original && target.charge == before, "Запрет допускает передачу через станцию или кабель.")
	UnregisterSignal(recipient, COMSIG_LIVING_POWER_CAPABILITIES)
	TEST_ASSERT(withdrawal.send_to(deposit) && !withdrawal.send_to(deposit), "Одну пару заявок использовали дважды или не зачислили заряд.")
	TEST_ASSERT(source.charge == original - 2 * SYNTH_GQ_PER_NUTRITION && target.charge == before + 2 * SYNTH_GQ_PER_NUTRITION, "Обмен между телами списал или зачислил неверную величину.")
	qdel(withdrawal)
	qdel(deposit)
	withdrawal = from.prepare(cord, -1)
	module.Retract(TRUE)
	TEST_ASSERT(withdrawal && !withdrawal.commit() && !from.refresh(), "Отозванный кабель сохранил право списания.")
	qdel(withdrawal)

/datum/unit_test/species_power_exchange/proc/veto(mob/living/body)
	SIGNAL_HANDLER
	return POWER_CAP_BLOCKED

/datum/unit_test/species_thermal_regulation/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/thermal_regulation/standard = thermal_regulation_for(body)
	TEST_ASSERT(isnull(standard.coolant_level(body)), "Обычная кровь получила возможности гидравлического контура.")
	TEST_ASSERT_EQUAL(standard.temperature_delta(300, 288, 0.5, 2, 1), 2, "Нарушено сохранение тепла при охлаждении.")
	TEST_ASSERT_EQUAL(standard.temperature_delta(300, 330, 0.5, 2, 1), 4, "Нарушен прогрев холодного тела.")
	TEST_ASSERT_EQUAL(standard.temperature_delta(320, 350, 0.5, -3, 1), -1, "Нарушен теплообмен перегретого тела в жаре.")
	TEST_ASSERT(abs(standard.temperature_delta(BODYTEMP_NORMAL + 6, BODYTEMP_NORMAL - 6, 0.5, -3, 0.5) + 3) < 0.001, "Охлаждение перегретого тела не учло изоляцию и эффективность.")
	TEST_ASSERT_EQUAL(standard.temperature_delta(300, 3000, 1, 0, 1), BODYTEMP_HEATING_MAX, "Нарушен предел нагрева за один тик.")
	TEST_ASSERT_EQUAL(standard.temperature_delta(1000, 20, 1, 0, 1), BODYTEMP_COOLING_MAX, "Нарушен предел охлаждения за один тик.")
	var/previous_hunger = body.physiology.hunger_mod
	ADD_TRAIT(body, TRAIT_ROBOTIC_ORGANISM, TRAIT_SOURCE_UNIT_TESTS)
	ADD_TRAIT(body, TRAIT_ROBOTIC_ORGANISM, REF(src))
	var/datum/component/synthetic_physiology/chassis = body.GetComponent(/datum/component/synthetic_physiology)
	var/datum/thermal_regulation/model = thermal_regulation_for(body)
	TEST_ASSERT(chassis && istype(model, /datum/thermal_regulation/hydraulic), "Не подключилась модель шасси.")
	TEST_ASSERT(SEND_SIGNAL(body, COMSIG_CARBON_PHYSIOLOGY_HUD) & PHYSIOLOGY_HUD_COOLANT, "Не предложен индикатор охлаждения.")
	body.blood_volume = BLOOD_VOLUME_NORMAL
	var/obj/item/organ/lungs/ipc/cooler = allocate(/obj/item/organ/lungs/ipc)
	var/obj/item/organ/lungs/original = body.getorganslot(ORGAN_SLOT_LUNGS)
	TEST_ASSERT(cooler.Insert(body), "Не удалось установить систему охлаждения.")
	allocated += original
	cooler.ui_action_click(body)
	TEST_ASSERT(SEND_SIGNAL(body, COMSIG_CARBON_COOLING_STATUS, cooler) & COOLING_ACTIVE, "Не удалось включить установленный охладитель.")
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_CARBON_COOLING_STATUS, original) & COOLING_INSTALLED), "Диагностика выдала данные соседнего органа.")
	body.bodytemperature = BODYTEMP_HEAT_DAMAGE_LIMIT + 50
	cooler.on_life(2, 1)
	TEST_ASSERT(body.blood_volume < BLOOD_VOLUME_NORMAL && body.bodytemperature < BODYTEMP_HEAT_DAMAGE_LIMIT + 50, "Активный контур не отвёл тепло или не израсходовал жидкость.")
	cooler.organ_flags |= ORGAN_SYNTHETIC_EMP
	var/remaining = body.blood_volume
	cooler.on_life(2, 2)
	TEST_ASSERT(!cooler.is_cooling && body.blood_volume == remaining && (SEND_SIGNAL(body, COMSIG_CARBON_COOLING_STATUS) & COOLING_FAILED), "При отказе продолжился расход жидкости.")
	cooler.organ_flags &= ~ORGAN_SYNTHETIC_EMP
	cooler.ui_action_click(body)
	cooler.Remove(TRUE)
	TEST_ASSERT(!cooler.is_cooling && !(SEND_SIGNAL(body, COMSIG_CARBON_COOLING_STATUS) & COOLING_INSTALLED), "Извлечённый охладитель остался активен.")
	SEND_SIGNAL(body, COMSIG_CARBON_PRE_ORGAN_EMP, 1)
	SEND_SIGNAL(body, COMSIG_CARBON_PRE_ORGAN_EMP, 1)
	TEST_ASSERT_EQUAL(body.physiology.hunger_mod, previous_hunger * 5, "Защита не включилась или применила множитель дважды.")
	body.AddElement(/datum/element/empprotection, EMP_PROTECT_CONTENTS)
	REMOVE_TRAIT(body, TRAIT_ROBOTIC_ORGANISM, REF(src))
	TEST_ASSERT(body.GetComponent(/datum/component/synthetic_physiology) == chassis && thermal_regulation_for(body) == model, "Снятие одного источника отключило действующую физиологию.")
	REMOVE_TRAIT(body, TRAIT_ROBOTIC_ORGANISM, TRAIT_SOURCE_UNIT_TESTS)
	TEST_ASSERT(QDELETED(chassis) && thermal_regulation_for(body) == standard, "Прежняя модель осталась после снятия последнего источника.")
	TEST_ASSERT_EQUAL(body.physiology.hunger_mod, previous_hunger, "Защита оставила дополнительный расход после отключения шасси.")
	TEST_ASSERT(SEND_SIGNAL(body, COMSIG_ATOM_EMP_ACT, 1) & EMP_PROTECT_CONTENTS, "Снятие временного щита уничтожило независимую защиту.")
	body.RemoveElement(/datum/element/empprotection, EMP_PROTECT_CONTENTS)
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_ATOM_EMP_ACT, 1) & EMP_PROTECT_CONTENTS), "Снятый щит всё ещё защищает содержимое.")
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_CARBON_PHYSIOLOGY_HUD) & PHYSIOLOGY_HUD_COOLANT), "Обычному телу остался индикатор охлаждения.")

/datum/unit_test/species_biogenerator/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/synthliz)
	var/obj/item/organ/stomach/ipc/stomach = body.getorganslot(ORGAN_SLOT_STOMACH)
	var/obj/item/organ/cyberimp/arm/power_cord/cord = body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG)
	TEST_ASSERT(istype(cord) && cord.organ_origin == ORGAN_ORIGIN_SPECIES && istype(stomach), "Не создана штатная комплектация.")
	var/datum/quirk/biogenerator/quirk = allocate(/datum/quirk/biogenerator, body)
	var/obj/item/organ/biogenerator/generator = body.getorganslot(ORGAN_SLOT_BIOGENERATOR)
	TEST_ASSERT(istype(generator) && generator.organ_origin == ORGAN_ORIGIN_QUIRK, "Схема квирка не выдала биогенератор.")
	TEST_ASSERT_EQUAL(body.getorganslot(ORGAN_SLOT_STOMACH), stomach, "Квирк заменил желудок.")
	SEND_SIGNAL(body, COMSIG_CARBON_INITIAL_QUIRKS, list())
	TEST_ASSERT_EQUAL(body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), cord, "Выдача вне создания персонажа отняла кабель.")
	SEND_SIGNAL(body, COMSIG_CARBON_INITIAL_QUIRKS, list(quirk))
	TEST_ASSERT(QDELETED(cord) && !body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), "Стартовый квирк оставил штатный кабель.")
	var/datum/reagent/consumable/food = allocate(/datum/reagent/consumable)
	TEST_ASSERT(!is_reagent_processing_invalid(food, body), "Генератор не разрешил переработку пищи.")
	ADD_TRAIT(body, TRAIT_NO_PROCESS_FOOD, TRAIT_SOURCE_UNIT_TESTS)
	TEST_ASSERT(is_reagent_processing_invalid(food, body), "Генератор обошёл независимый запрет на питание.")
	REMOVE_TRAIT(body, TRAIT_NO_PROCESS_FOOD, TRAIT_SOURCE_UNIT_TESTS)
	var/obj/item/stock_parts/cell/active_cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	active_cell.charge = 0
	SEND_SIGNAL(body, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 10, 0)
	TEST_ASSERT_EQUAL(active_cell.charge, SYNTH_GQ_PER_NUTRITION * generator.charge_multiplier, "Два органа дважды обработали зарядку.")
	qdel(quirk)
	TEST_ASSERT(QDELETED(generator) && !body.quirk_organ_grants && !body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), "После снятия квирка остался генератор или вернулся кабель.")
	TEST_ASSERT(HAS_TRAIT_FROM(body, TRAIT_NO_PROCESS_FOOD, SPECIES_TRAIT) && body.getorganslot(ORGAN_SLOT_STOMACH) == stomach, "Снятие квирка нарушило штатное питание.")
	var/obj/item/organ/cyberimp/arm/power_cord/transplant = allocate(/obj/item/organ/cyberimp/arm/power_cord)
	transplant.Insert(body)
	quirk = allocate(/datum/quirk/biogenerator, body)
	generator = body.getorganslot(ORGAN_SLOT_BIOGENERATOR)
	SEND_SIGNAL(body, COMSIG_CARBON_INITIAL_QUIRKS, list(quirk))
	TEST_ASSERT_EQUAL(body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), transplant, "Квирк уничтожил чужой кабель.")
	generator.Remove()
	allocated += generator
	body.regenerate_organs()
	TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_BIOGENERATOR), "Лечение скопировало извлечённый генератор.")
	active_cell.charge = 0
	SEND_SIGNAL(body, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, 10, 0)
	TEST_ASSERT_EQUAL(active_cell.charge, SYNTH_GQ_PER_NUTRITION, "Извлечённый генератор увеличил зарядку.")
	generator.Insert(body)
	qdel(quirk)
	TEST_ASSERT(generator.owner == body && transplant.owner == body && stomach.owner == body, "Снятие квирка удалило одну из пересаженных деталей.")
	TEST_ASSERT(!is_reagent_processing_invalid(food, body), "Установленный вручную генератор не работает без квирка.")

// Только тестовый подтип участвует в пользовательском выборе; прежний квирк остаётся скрытым.
/datum/quirk/biogenerator/test_initial_power
	name = "Initial power test"
	character_setup_available = TRUE

/datum/unit_test/species_initial_power/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/datum/preferences/preferences = allocate(/datum/preferences)
	preferences.all_quirks = list(SSquirks.quirk_name_by_path(/datum/quirk/biogenerator/test_initial_power))
	SSquirks.AssignQuirks(body, null, TRUE, preferences_source = preferences)
	var/obj/item/organ/cord = body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG)
	TEST_ASSERT(cord && body.getorganslot(ORGAN_SLOT_BIOGENERATOR), "Повторная загрузка настроек убрала штатный кабель.")
	SSquirks.AssignQuirks(body, null, TRUE, preferences_source = preferences, creating_character = TRUE)
	TEST_ASSERT_EQUAL(body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), cord, "При выдаче стороннего набора сработал старый квирк.")
	body.remove_quirk(/datum/quirk/biogenerator/test_initial_power)
	SSquirks.AssignQuirks(body, null, TRUE, preferences_source = preferences, creating_character = TRUE)
	TEST_ASSERT(QDELETED(cord) && body.getorganslot(ORGAN_SLOT_BIOGENERATOR), "Стартовая выдача из настроек не заменила штатный кабель.")
	var/obj/item/organ/radio = body.getorganslot(ORGAN_SLOT_SYNTH_RADIO)
	body.set_species(/datum/species/ipc/hk/hk50)
	TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), "Совместимая модель вернула штатный кабель.")
	TEST_ASSERT_EQUAL(body.getorganslot(ORGAN_SLOT_SYNTH_RADIO), radio, "Смена модели заменила совместимый радиомодуль.")
	body.remove_quirk(/datum/quirk/biogenerator/test_initial_power)
	TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG) && !body.getorganslot(ORGAN_SLOT_BIOGENERATOR), "При снятии стартового квирка вернулся кабель или остался генератор.")

/datum/unit_test/species_station_power/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/machinery/recharge_station/station = allocate(/obj/machinery/recharge_station)
	station.close_machine(body)
	TEST_ASSERT_EQUAL(station.use_power, IDLE_POWER_USE, "Станция запросила активное питание без потребителя.")
	station.open_machine()
	RegisterSignal(body, COMSIG_LIVING_POWER_CAPABILITIES, PROC_REF(request_power))
	station.close_machine(body)
	TEST_ASSERT_EQUAL(station.use_power, ACTIVE_POWER_USE, "Станция проигнорировала независимый источник сигнала.")
	station.open_machine()
	TEST_ASSERT_EQUAL(station.use_power, IDLE_POWER_USE, "После выхода потребителя станция осталась активной.")
	UnregisterSignal(body, COMSIG_LIVING_POWER_CAPABILITIES)
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_STATION_ACTIVE), "Снятая подписка осталась активной.")

/datum/unit_test/species_station_power/proc/request_power(mob/living/body)
	SIGNAL_HANDLER
	return POWER_CAP_STATION_ACTIVE

/datum/unit_test/species_head_posibrain/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/android)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/mmi/posibrain/core = body.consciousness_carrier
	TEST_ASSERT(istype(core) && body.brain_in_head() && !body.getorganslot(ORGAN_SLOT_BRAIN), "У Android должен быть единственный позитронный мозг в голове.")
	TEST_ASSERT_NULL(body.get_anatomy_item(ORGAN_SLOT_POWER_CELL), "Android получил незапрошенную штатную ячейку.")
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 12)
	body.set_species(/datum/species/spectrebot)
	TEST_ASSERT(body.consciousness_carrier == core && body.brain_in_head() && body.getOrganLoss(ORGAN_SLOT_BRAIN) == 12, "Spectre не сохранил положение и повреждения мозга.")
	TEST_ASSERT(body.supports_brain_operation(BRAIN_OP_REPAIR) && body.supports_brain_operation(BRAIN_OP_REBOOT), "Мозг в голове не разрешает ремонт и перезагрузку.")
	var/obj/item/bodypart/head/head = body.get_bodypart(BODY_ZONE_HEAD)
	head.drop_limb()
	TEST_ASSERT(!body.consciousness_carrier && core.loc == head && person.current == core.brainmob, "Позитронный мозг не ушёл вместе с головой Spectre.")
	head.attach_limb(body)
	TEST_ASSERT(body.consciousness_carrier == core && person.current == body && !core.brainmob, "Пришивание не вернуло личность в тело.")
	body.set_species(/datum/species/ipc)
	TEST_ASSERT(body.consciousness_carrier == core && body.has_brain_in_bodypart(BODY_ZONE_CHEST), "У совместимого шасси деталь не сменила зону.")

/datum/unit_test/species_coolant_generator/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/organ/cooler = body.getorganslot(ORGAN_SLOT_LUNGS)
	var/obj/item/organ/generator = allocate(/obj/item/organ/accessory/power_module/coolant_generator)
	var/datum/reagent/water/water = allocate(/datum/reagent/water)
	body.blood_volume = BLOOD_VOLUME_NORMAL / 2
	body.integrating_blood = 0
	water.on_mob_life(body)
	var/normal = body.integrating_blood
	TEST_ASSERT(normal > 0 && generator.Insert(body), "Не получено базовое восстановление от воды или не установлен генератор.")
	body.integrating_blood = 0
	water.on_mob_life(body)
	TEST_ASSERT_EQUAL(body.integrating_blood, 5 * normal, "Установленный генератор не усилил восстановление от воды ровно в пять раз.")
	for(var/obj/item/organ/part as anything in list(cooler, generator))
		part.setOrganDamage(part.maxHealth)
		body.integrating_blood = 0
		water.on_mob_life(body)
		TEST_ASSERT_EQUAL(body.integrating_blood, normal, "Отказ [part] не отключил выработку хладагента.")
		part.setOrganDamage(0)
		body.integrating_blood = 0
		water.on_mob_life(body)
		TEST_ASSERT_EQUAL(body.integrating_blood, 5 * normal, "Ремонт [part] не восстановил выработку хладагента.")
		part.Remove(TRUE)
		body.integrating_blood = 0
		water.on_mob_life(body)
		TEST_ASSERT_EQUAL(body.integrating_blood, normal, "Извлечённый [part] всё ещё участвует в выработке хладагента.")
		TEST_ASSERT(part.Insert(body), "Не удалось вернуть [part] в шасси.")

/datum/unit_test/species_power_sharing/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	other.set_species(/datum/species/synthliz)
	var/base_cost = body.physiology.hunger_mod
	var/other_cost = other.physiology.hunger_mod
	var/datum/quirk/powersharing/source = allocate(/datum/quirk/powersharing, body)
	var/obj/item/organ/accessory/power_module/power_sharing/module = body.getorganslot(ORGAN_SLOT_POWER_SHARING)
	TEST_ASSERT(istype(module) && (SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SHARING), "Квирк не подключил раздачу энергии.")
	TEST_ASSERT_EQUAL(body.physiology.hunger_mod, base_cost * 1.05, "Изменился расход при раздаче энергии.")
	module.setOrganDamage(module.maxHealth)
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SHARING) && !HAS_TRAIT(body, TRAIT_BLUEMOON_POWERSHARING), "Сломанный модуль сохранил раздачу энергии.")
	TEST_ASSERT_EQUAL(body.physiology.hunger_mod, base_cost, "Отказавший модуль продолжил увеличивать расход.")
	module.setOrganDamage(0)
	TEST_ASSERT((SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SHARING) && HAS_TRAIT(body, TRAIT_BLUEMOON_POWERSHARING), "Ремонт не восстановил раздачу энергии.")
	module.organ_flags |= ORGAN_SYNTHETIC_EMP
	module.refresh_effects()
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SHARING) && !HAS_TRAIT(body, TRAIT_BLUEMOON_POWERSHARING), "ЭМИ-отказ оставил модуль активным.")
	TEST_ASSERT_EQUAL(body.physiology.hunger_mod, base_cost, "После ЭМИ остался модификатор расхода.")
	module.clear_emp_damage()
	TEST_ASSERT((SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SHARING) && HAS_TRAIT(body, TRAIT_BLUEMOON_POWERSHARING), "Восстановление после ЭМИ не включило модуль.")
	TEST_ASSERT_EQUAL(body.physiology.hunger_mod, base_cost * 1.05, "Восстановление продублировало модификатор расхода.")
	body.set_species(/datum/species/ipc/hk/hk50)
	TEST_ASSERT_EQUAL(body.physiology.hunger_mod, base_cost * 1.05, "Смена шасси наложила расход дважды.")
	source.transfer_mob(other)
	TEST_ASSERT_EQUAL(body.physiology.hunger_mod, base_cost, "На прежнем теле сохранился дополнительный расход.")
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SHARING), "Прежний владелец сохранил раздачу энергии.")
	TEST_ASSERT(module.owner == other && (SEND_SIGNAL(other, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SHARING), "Модуль не перешёл вместе с квирком.")
	TEST_ASSERT_EQUAL(other.physiology.hunger_mod, other_cost * 1.05, "Новый владелец не получил дополнительный расход.")
	module.Remove(TRUE)
	module.Insert(body)
	qdel(source)
	TEST_ASSERT(module.owner == body && other.physiology.hunger_mod == other_cost, "Удаление квирка нарушило пересадку модуля.")
	qdel(module)
	TEST_ASSERT_EQUAL(body.physiology.hunger_mod, base_cost, "После удаления модуля остался дополнительный расход.")

/datum/unit_test/species_transplanted_radio/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/organ/synthetic_radio/module = allocate(/obj/item/organ/synthetic_radio)
	module.Insert(body, TRUE, FALSE)
	var/obj/item/radio/internal/synthetic/radio = module.radio
	var/obj/item/encryptionkey/key = allocate(/obj/item/encryptionkey/headset_eng, body)
	radio.keyslots += key
	body.set_species(/datum/species/human)
	TEST_ASSERT(module.owner == body && module.radio == radio && (SEND_SIGNAL(body, COMSIG_CARBON_RADIO_CAPABILITIES) & COMPONENT_RADIO_INSTALLED) && (key in radio.keyslots), "Смена вида забрала пересаженный радиомодуль или его ключи.")
	module.Remove(TRUE)
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_CARBON_RADIO_CAPABILITIES) & COMPONENT_RADIO_INSTALLED) && key.loc == get_turf(body), "Снятие радиомодуля не освободило оборудование.")
