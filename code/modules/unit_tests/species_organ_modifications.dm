/datum/unit_test/species_organ_modifications
	abstract_type = /datum/unit_test/species_organ_modifications

/datum/unit_test/species_organ_modifications/proc/allocate_ipc_body()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	return body

/datum/unit_test/species_organ_modifications/proc/allocate_ipc_preferences(list/implants, list/organs)
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/ipc)
	prefs.implant_mods = implants || list()
	prefs.organ_mods = organs || list()
	return prefs

/datum/unit_test/species_organ_modifications/declared_policies/Run()
	TEST_ASSERT_NULL(GLOB.body_modifications.organs[/obj/item/organ/heart/cybernetic/tier3], "Медицинский протез унаследовал каталог штатного органа.")
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/lizard)
	TEST_ASSERT_NOTNULL(prefs.body_mod_organ_option(ORGAN_SLOT_HEART, "tier2"), "Перенос политики потерял разрешённый медицинский протез рептилии.")
	var/list/organic_heart = prefs.body_mod_organ_option(ORGAN_SLOT_HEART, "organic")
	TEST_ASSERT_EQUAL(organic_heart?["path"], /obj/item/organ/heart, "Вариант медицинской замены потерял точный тип человеческого сердца.")
	prefs.pref_species = allocate(/datum/species/mammal/vox)
	TEST_ASSERT_NULL(prefs.body_mod_organ_option(ORGAN_SLOT_LUNGS, "tier2"), "Политика замен разрешила воксу кислородные лёгкие.")
	var/list/spectre = GLOB.body_modifications.organs[/obj/item/organ/eyes/spectre]
	TEST_ASSERT_NOTNULL(spectre, "Глаза Spectre потеряли явную политику стартовых замен.")
	var/found_replacement = FALSE
	for(var/list/option as anything in spectre["options"])
		if(option["path"] == /obj/item/organ/eyes/robotic)
			found_replacement = TRUE
	TEST_ASSERT(found_replacement, "Удаление видового исключения потеряло медицинскую замену глаз Spectre.")

/datum/unit_test/species_organ_modifications/generated_implants/Run()
	var/list/prices = list(
		"biogenerator" = 2, "power_sharing" = 1, "hide_backpack" = 0, "disrobe" = 0,
		"power_saving" = 2, "coolant_generator" = 2, "backup_power" = 2,
		"genital_fluid" = 0, "breathing_tube" = 1, "lynx_paws" = 1, "reinforced_tendons" = 1,
		"corp_blood_pump" = 4, "razor_claws" = 3, "subdermal_armor" = 6, "reinforced_skeleton" = 6, "nutriment_pump" = 1,
	)
	TEST_ASSERT_EQUAL(length(GLOB.body_modifications.implants), length(prices), "Автоген потерял имплант или открыл унаследованный вариант.")
	for(var/id in prices)
		var/list/option = GLOB.body_modifications.implants[id]
		TEST_ASSERT_NOTNULL(option, "Пропал прежний ID импланта [id].")
		TEST_ASSERT_EQUAL(option["cost"], prices[id], "Изменилась цена импланта [id].")
		var/obj/item/item_type = option["path"]
		var/datum/body_modification/metadata = GLOB.body_modifications.declarations[item_type]
		var/list/declaration = metadata.implant
		TEST_ASSERT_EQUAL(declaration?["path"], item_type, "Имплант унаследовал доступ без явного разрешения.")
		TEST_ASSERT_EQUAL(option["organ"], ispath(item_type, /obj/item/organ), "Автоген неверно выбрал бюджет импланта.")
	var/list/claws = GLOB.body_modifications.implants["razor_claws"]
	TEST_ASSERT_EQUAL(length(claws["paths"]), 2, "Парный набор потерял второй физический имплант.")
	TEST_ASSERT_EQUAL(length(claws["slots"]), 2, "Парный набор не занимает обе руки.")

/datum/unit_test/species_organ_modifications/implant_requirements/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/human)
	TEST_ASSERT(prefs.body_mod_implant_locked(prefs.body_mod_implant_option("biogenerator")), "Биогенератор доступен без аккумуляторного разъёма.")
	TEST_ASSERT(!prefs.body_mod_implant_locked(prefs.body_mod_implant_option("razor_claws")), "Свободные руки человека ошибочно заняты.")
	var/list/conflicts = prefs.body_mod_implant_conflicts("lynx_paws", list("reinforced_tendons" = TRUE, "razor_claws" = TRUE))
	TEST_ASSERT_EQUAL(length(conflicts), 1, "Конфликты по местам перепутали руки и ноги.")
	TEST_ASSERT("reinforced_tendons" in conflicts, "Парные импланты ног не конфликтуют по занимаемым местам.")
	prefs.pref_species = allocate(/datum/species/ipc)
	TEST_ASSERT(!prefs.body_mod_implant_locked(prefs.body_mod_implant_option("biogenerator")), "Аккумуляторный разъём не удовлетворил требование биогенератора.")
	TEST_ASSERT(prefs.body_mod_implant_locked(prefs.body_mod_implant_option("razor_claws")), "Парный набор занял место штатного кабеля.")
	var/list/right_only = list("slots" = list(ORGAN_SLOT_RIGHT_ARM_AUG))
	TEST_ASSERT(!prefs.body_mod_implant_locked(right_only), "Кабель в левой руке заблокировал независимое место справа.")
	TEST_ASSERT(!prefs.body_mod_implant_locked(prefs.body_mod_implant_option("lynx_paws")), "Кабель руки заблокировал ноги.")

/datum/unit_test/species_organ_modifications/implant_preview/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/human)
	prefs.implant_mods = list("lynx_paws" = TRUE, "razor_claws" = TRUE)
	var/list/expected = list(
		ORGAN_SLOT_LEFT_ARM_AUG = BODY_ZONE_L_ARM, ORGAN_SLOT_RIGHT_ARM_AUG = BODY_ZONE_R_ARM,
		ORGAN_SLOT_LEFT_LEG_AUG = BODY_ZONE_L_LEG, ORGAN_SLOT_RIGHT_LEG_AUG = BODY_ZONE_R_LEG,
	)
	for(var/list/row as anything in prefs.build_anatomy_preview())
		if(!(row["slot"] in expected))
			continue
		TEST_ASSERT_EQUAL(row["zone"], expected[row["slot"]], "Предпросмотр парного набора перепутал сторону конечности.")
		expected -= row["slot"]
	TEST_ASSERT(!length(expected), "Предпросмотр потерял одну из опор парных имплантов.")

// Наследник использует штатный протокол ММИ, но не регистрирует новый выбор редактора.
/obj/item/mmi/test_starting_anatomy

/obj/item/mmi/test_starting_anatomy/reject

/obj/item/mmi/test_starting_anatomy/reject/prepare_starting_brain(mob/living/carbon/body)
	return FALSE

/obj/item/mmi/test_starting_anatomy/relocated

/obj/item/mmi/test_starting_anatomy/relocated/prepare_starting_brain(mob/living/carbon/body)
	. = ..()
	forceMove(body.drop_location())

/obj/item/mmi/test_starting_anatomy/reentrant

/obj/item/mmi/test_starting_anatomy/reentrant/prepare_starting_brain(mob/living/carbon/body)
	. = ..()
	var/obj/item/mmi/posibrain/other = new(body, TRUE)
	if(!body.install_consciousness_carrier(other, FALSE) && other.is_unclaimed_in(body))
		qdel(other)

/datum/unit_test/species_organ_modifications/admin_device_protocol/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	body.set_species(/datum/species/ipc)
	var/datum/player_panel/panel = allocate(/datum/player_panel, body)
	allocated += body.remove_consciousness_carrier(FALSE)
	var/obj/item/mmi/carrier = panel.install_anatomy_device(ORGAN_SLOT_BRAIN, /obj/item/mmi/test_starting_anatomy)
	TEST_ASSERT_NOTNULL(carrier, "Админская установка не использовала общий протокол совместимого подтипа ММИ.")
	var/obj/item/organ/brain/brain = carrier.brain
	TEST_ASSERT_NOTNULL(brain, "Админская установка ММИ не подготовила физический мозг.")
	TEST_ASSERT_EQUAL(body.consciousness_carrier, carrier, "Подготовленный ММИ не подключён к телу.")
	TEST_ASSERT_NULL(panel.install_anatomy_device(ORGAN_SLOT_BRAIN, /obj/item/mmi/posibrain), "Админская установка заменила занятый носитель.")
	TEST_ASSERT(body.consciousness_carrier == carrier && carrier.brain == brain && brain.loc == carrier, "Занятый носитель или физический мозг потерян при отказе.")
	allocated += body.remove_consciousness_carrier(FALSE)
	TEST_ASSERT_NULL(panel.install_anatomy_device(ORGAN_SLOT_BRAIN, /obj/item/mmi/test_starting_anatomy/reject), "Админская установка обошла отказ подготовки подтипа ММИ.")
	TEST_ASSERT_NULL(body.consciousness_carrier, "Неподготовленный носитель остался подключён.")
	TEST_ASSERT_NULL(panel.install_anatomy_device(ORGAN_SLOT_BRAIN, /obj/item/mmi/test_starting_anatomy/relocated), "Админская установка забрала перемещённый обработчиком носитель.")
	var/obj/item/mmi/test_starting_anatomy/relocated/moved = locate() in get_turf(body)
	TEST_ASSERT(!QDELETED(moved) && moved.brain, "Отказ установки удалил перемещённый носитель с физическим мозгом.")
	allocated += moved
	TEST_ASSERT_NULL(panel.install_anatomy_device(ORGAN_SLOT_BRAIN, /obj/item/mmi/test_starting_anatomy/reentrant), "Повторный вход не прервал установку в уже занятый разъём.")
	TEST_ASSERT(istype(body.consciousness_carrier, /obj/item/mmi/posibrain), "Повторный вход потерял установленный другим обработчиком носитель.")
	var/datum/component/organ_socket/socket = body.get_organ_socket(ORGAN_SLOT_POWER_CELL)
	allocated += socket.disconnect()
	var/obj/item/device = panel.install_anatomy_device(ORGAN_SLOT_POWER_CELL, /obj/item/stock_parts/cell/high)
	TEST_ASSERT(istype(device, /obj/item/stock_parts/cell/high) && socket.item == device, "Предметная фабрика админской панели не установила совместимую батарею.")
	TEST_ASSERT(!socket.granted_by_species, "Админская деталь получила происхождение штатной детали вида.")
	TEST_ASSERT_NULL(panel.install_anatomy_device(ORGAN_SLOT_POWER_CELL, /obj/item/stock_parts/cell), "Админская установка заменила занятую батарею.")
	TEST_ASSERT_EQUAL(socket.item, device, "Отказ установки потерял прежнюю батарею.")

/datum/unit_test/species_organ_modifications/carrier_protocol/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/datum/organ_socket/consciousness/socket = body.dna.species.resolve_consciousness_socket()
	TEST_ASSERT(socket.replace_starting_item(body, ORGAN_SLOT_BRAIN, /obj/item/mmi/test_starting_anatomy), "Сокет не принял совместимый подтип через общий протокол.")
	var/obj/item/mmi/carrier = body.consciousness_carrier
	TEST_ASSERT_EQUAL(carrier.type, /obj/item/mmi/test_starting_anatomy, "Фабрика создала другой тип носителя.")
	var/obj/item/organ/brain/brain = carrier.brain
	TEST_ASSERT_NOTNULL(brain, "Общий протокол ММИ не подготовил физический мозг.")
	TEST_ASSERT(!socket.replace_starting_item(body, ORGAN_SLOT_BRAIN, /obj/item/mmi/test_starting_anatomy/reject), "Носитель с отказом подготовки был установлен.")
	TEST_ASSERT_EQUAL(body.consciousness_carrier, carrier, "Отказ подготовки заменил прежний носитель.")
	TEST_ASSERT_EQUAL(carrier.brain, brain, "Отказ подготовки пересоздал физический мозг.")
	TEST_ASSERT(socket.replace_starting_item(body, ORGAN_SLOT_BRAIN, /obj/item/mmi/posibrain), "Не удалось вернуться к штатному позитронному носителю.")
	TEST_ASSERT(!QDELETED(carrier) && carrier.brain == brain && brain.loc == carrier, "Замена утилизировала ММИ вместе с органическим мозгом.")
	allocated += carrier
	body.carrier_granted_by_species = FALSE
	var/obj/item/foreign = body.consciousness_carrier
	TEST_ASSERT(!socket.replace_starting_item(body, ORGAN_SLOT_BRAIN, /obj/item/mmi), "Стартовая настройка заменила чужой носитель.")
	TEST_ASSERT_EQUAL(body.consciousness_carrier, foreign, "Неудачная настройка потеряла чужой носитель.")

// Подмена использует штатный интерфейс клиента и не создаёт живое подключение.
/datum/client_interface/organ_modification_test
	var/mob/mob

/datum/client_interface/organ_modification_test/Destroy()
	mob = null
	prefs = null
	return ..()

/datum/unit_test/species_organ_modifications/power_modules/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/ipc)
	var/datum/client_interface/organ_modification_test/fake_client = allocate(/datum/client_interface/organ_modification_test)
	fake_client.mob = allocate(/mob/living/carbon/human)
	prefs.parent = fake_client
	var/datum/character_setup/setup = allocate(/datum/character_setup, prefs)
	var/list/saving = prefs.body_mod_implant_option("power_saving")
	var/list/generator = prefs.body_mod_implant_option("coolant_generator")
	var/original_balance = prefs.quirk_balance()
	setup.toggle_body_implant(list("id" = "power_saving"))
	setup.toggle_body_implant(list("id" = "coolant_generator"))
	setup.toggle_body_implant(list("id" = "backup_power"))
	prefs.parent = null
	TEST_ASSERT(prefs.organ_modification_balance() == ORGAN_MODIFICATION_BUDGET - 6 && prefs.quirk_balance() == original_balance, "Модули используют неверный бюджет или конфликтуют между собой.")
	var/list/missing = list(ORGAN_SLOT_COOLANT_GENERATOR, ORGAN_SLOT_POWER_SAVING, ORGAN_SLOT_BACKUP_POWER)
	for(var/list/row as anything in prefs.build_anatomy_preview())
		if(row["zone"] == BODY_ZONE_CHEST && row["modified"])
			missing -= row["slot"]
	TEST_ASSERT(!length(missing), "Предпросмотр потерял модули грудной клетки.")
	TEST_ASSERT(setup.quirk_lock_reason(/datum/quirk/hungry::name, /datum/quirk/hungry), "Регулятор не блокирует несовместимую особенность.")
	TEST_ASSERT_NULL(setup.quirk_lock_reason(/datum/quirk/hungry::name, /datum/quirk/hungry, list(), list("coolant_generator" = TRUE)), "Пресет унаследовал конфликт текущего слота.")
	prefs.all_quirks = list(/datum/quirk/thirsty::name)
	TEST_ASSERT(prefs.body_mod_implant_locked(saving) && prefs.body_mod_implant_locked(generator), "Старые ограничения совместимости потеряны.")
	prefs.all_quirks.Cut()
	prefs.pref_species.set_organ_socket(ORGAN_SLOT_LUNGS, new /datum/organ_socket/organ(/obj/item/organ/lungs))
	TEST_ASSERT(prefs.body_mod_implant_locked(generator) && !prefs.body_mod_implant_locked(saving), "Каталог приравнял обычные лёгкие к системе охлаждения.")
	prefs.pref_species = allocate(/datum/species/human)
	prefs.sanitize_body_mods()
	TEST_ASSERT(!length(prefs.implant_mods), "Персонажу без разъёма питания оставлены модули шасси.")

/datum/unit_test/species_organ_modifications/organ_placements/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/human)
	var/datum/character_setup/setup = allocate(/datum/character_setup, prefs)
	setup.set_organ_placement(list("slot" = ORGAN_SLOT_BRAIN, "zone" = BODY_ZONE_CHEST))
	setup.set_organ_placement(list("slot" = ORGAN_SLOT_HEART, "zone" = BODY_ZONE_R_LEG))
	setup.set_organ_placement(list("slot" = ORGAN_SLOT_LIVER, "zone" = BODY_ZONE_R_ARM))
	setup.set_organ_placement(list("slot" = -1, "zone" = list()))
	TEST_ASSERT(!length(prefs.organ_placements), "Настройки разрешили чужое гнездо, исключённый орган или недопустимую область.")
	setup.set_organ_placement(list("slot" = ORGAN_SLOT_LIVER, "zone" = BODY_ZONE_PRECISE_GROIN))
	setup.set_organ_placement(list("slot" = ORGAN_SLOT_STOMACH, "zone" = BODY_ZONE_PRECISE_GROIN))
	TEST_ASSERT(prefs.organ_placements[ORGAN_SLOT_LIVER] == BODY_ZONE_PRECISE_GROIN && !prefs.organ_placements[ORGAN_SLOT_STOMACH], "Два органа перенесены в одну область.")
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/liver/liver = body.getorganslot(ORGAN_SLOT_LIVER)
	liver.setOrganDamage(12)
	prefs.apply_prefs_body_mods(body)
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_LIVER) == liver && liver.damage == 12 && liver.zone == BODY_ZONE_PRECISE_GROIN, "Перенос заменил печень, восстановил урон или оставил старое место.")
	TEST_ASSERT_EQUAL(prefs.pref_species.resolve_organ_zone(ORGAN_SLOT_LIVER), BODY_ZONE_CHEST, "Перенос испортил шаблон вида.")
	var/obj/item/bodypart/chest = body.get_bodypart(BODY_ZONE_CHEST)
	TEST_ASSERT(liver.accessible_from_limb(chest, BODY_ZONE_PRECISE_GROIN) && !liver.accessible_from_limb(chest, BODY_ZONE_CHEST), "Перенос не изменил точку доступа для операции.")
	liver.Remove(TRUE)
	TEST_ASSERT(liver.zone == BODY_ZONE_CHEST && liver.can_insert_into_zone(BODY_ZONE_PRECISE_GROIN, body) && !liver.can_insert_into_zone(BODY_ZONE_CHEST, body), "Извлечённая печень унесла с собой место или потеряла новую точку доступа.")
	qdel(liver)
	body.regenerate_organs()
	var/obj/item/organ/liver/restored = body.getorganslot(ORGAN_SLOT_LIVER)
	TEST_ASSERT_EQUAL(restored?.zone, BODY_ZONE_PRECISE_GROIN, "Лечение не использовало индивидуальную схему.")
	setup.set_organ_placement(list("slot" = ORGAN_SLOT_LIVER, "zone" = BODY_ZONE_CHEST))
	TEST_ASSERT(!length(prefs.organ_placements), "Возврат на штатное место не освободил перенос.")
	prefs.organ_placements = list("bad" = BODY_ZONE_L_ARM, ORGAN_SLOT_LIVER = 1, ORGAN_SLOT_APPENDIX = BODY_ZONE_CHEST, ORGAN_SLOT_BACKUP_POWER = BODY_ZONE_R_ARM)
	prefs.sanitize_body_mods()
	TEST_ASSERT(length(prefs.organ_placements) == 1 && prefs.organ_placements[ORGAN_SLOT_APPENDIX] == BODY_ZONE_CHEST, "Загрузка приняла недоступные роли или сбросила разрешённую.")

/datum/unit_test/species_organ_modifications/module_placements/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/ipc)
	prefs.implant_mods = list("backup_power" = TRUE, "power_saving" = TRUE, "coolant_generator" = TRUE)
	var/datum/character_setup/setup = allocate(/datum/character_setup, prefs)
	setup.set_organ_placement(list("slot" = ORGAN_SLOT_BACKUP_POWER, "zone" = BODY_ZONE_R_ARM))
	setup.set_organ_placement(list("slot" = ORGAN_SLOT_POWER_SAVING, "zone" = BODY_ZONE_L_LEG))
	setup.set_organ_placement(list("slot" = ORGAN_SLOT_COOLANT_GENERATOR, "zone" = BODY_ZONE_PRECISE_GROIN))
	TEST_ASSERT(length(prefs.organ_placements) == MAX_ORGAN_RELOCATIONS && !prefs.organ_placements[ORGAN_SLOT_COOLANT_GENERATOR] && prefs.organ_modification_balance() == 0, "Нарушен лимит переносов или бюджет модулей.")
	var/list/preview
	for(var/list/row as anything in prefs.build_anatomy_preview())
		if(row["slot"] == ORGAN_SLOT_BACKUP_POWER)
			preview = row
	TEST_ASSERT(preview?["zone"] == BODY_ZONE_R_ARM && preview["position"] == BODY_ZONE_R_ARM, "Схема не отразила новое место резерва.")
	setup.set_limb_modification(list("zone" = BODY_ZONE_L_LEG, "value" = LOADOUT_LIMB_AMPUTATED))
	setup.set_organ_placement(list("slot" = ORGAN_SLOT_POWER_SAVING, "zone" = BODY_ZONE_L_LEG))
	TEST_ASSERT(!prefs.organ_placements[ORGAN_SLOT_POWER_SAVING], "Ампутированная нога сохранила модуль.")
	prefs.innate_features = list(INNATE_NAGA_TAIL)
	prefs.features["taur"] = "Naga"
	prefs.pref_species.mutant_bodyparts["taur"] = "None"
	prefs.be_random_body = FALSE
	var/list/with_leg = prefs.organ_placement_options(ORGAN_SLOT_POWER_SAVING, prefs.organ_placements)
	TEST_ASSERT(BODY_ZONE_R_LEG in with_leg, "Недоступная из-за ампутации особенность скрыла целую ногу.")
	setup.set_organ_placement(list("slot" = ORGAN_SLOT_POWER_SAVING, "zone" = BODY_ZONE_R_LEG))
	TEST_ASSERT_EQUAL(prefs.organ_placements[ORGAN_SLOT_POWER_SAVING], BODY_ZONE_R_LEG, "Целая нога не приняла модуль при недоступном хвосте.")
	setup.set_limb_modification(list("zone" = BODY_ZONE_L_LEG, "value" = LOADOUT_LIMB_NORMAL))
	TEST_ASSERT(!prefs.organ_placements[ORGAN_SLOT_POWER_SAVING], "Возврат опорного хвоста не освободил перенос в исчезнувшую ногу.")
	setup.set_organ_placement(list("slot" = ORGAN_SLOT_POWER_SAVING, "zone" = BODY_ZONE_R_LEG))
	TEST_ASSERT(!prefs.organ_placements[ORGAN_SLOT_POWER_SAVING], "Хвост получил модуль отсутствующей ноги.")
	prefs.innate_features.Cut()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/brain = body.get_anatomy_item(ORGAN_SLOT_BRAIN)
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	prefs.apply_prefs_body_mods(body)
	var/obj/item/organ/accessory/power_module/backup/backup = body.getorganslot(ORGAN_SLOT_BACKUP_POWER)
	var/obj/item/bodypart/arm = body.get_bodypart(BODY_ZONE_R_ARM)
	TEST_ASSERT(backup && backup.accessible_from_limb(arm, BODY_ZONE_R_ARM) && !backup.can_insert_into_zone(BODY_ZONE_CHEST, body), "Купленный модуль не занял правую руку.")
	TEST_ASSERT(body.get_anatomy_item(ORGAN_SLOT_BRAIN) == brain && body.get_anatomy_item(ORGAN_SLOT_POWER_CELL) == cell, "Перемещение модуля заменило носитель или батарею.")
	backup.on_life(2, 1)
	prefs.apply_prefs_body_mods(body)
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_BACKUP_POWER) == backup && backup.charge == 10 && backup.zone == BODY_ZONE_R_ARM, "Повторная выдача настроек заменила накопитель или потеряла его заряд и адрес.")
	TEST_ASSERT(extract_cell(body, cell) && !body.IsUnconscious(), "Установленный модуль не подхватил нагрузку.")
	allocated += cell
	arm.drop_limb()
	TEST_ASSERT(backup.loc == arm && !backup.owner && body.IsUnconscious(), "Накопитель остался в теле после отделения руки.")
	TEST_ASSERT(arm.attach_limb(body) && body.getorganslot(ORGAN_SLOT_BACKUP_POWER) == backup && backup.charge == 10 && !body.IsUnconscious(), "Пришивание руки не вернуло исходный модуль с зарядом.")
	backup.Remove(TRUE)
	allocated += backup
	body.regenerate_organs()
	TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_BACKUP_POWER) && backup.can_insert_into_zone(BODY_ZONE_R_ARM, body), "Регенерация клонировала резерв или потеряла его адрес.")
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	recipient.set_species(/datum/species/ipc)
	TEST_ASSERT(backup.Insert(recipient) && backup.zone == BODY_ZONE_CHEST && backup.charge == 10, "Пересадка перенесла адрес донора или сбросила заряд.")
	prefs.apply_prefs_body_mods(recipient)
	TEST_ASSERT(recipient.getorganslot(ORGAN_SLOT_BACKUP_POWER) == backup && backup.zone == BODY_ZONE_CHEST && !recipient.dna.species.resolve_organ_socket(ORGAN_SLOT_BACKUP_POWER), "Настройки присвоили чужой трансплантат.")
	backup.Remove(TRUE)
	TEST_ASSERT(backup.Insert(body), "Резерв нельзя вернуть после операции.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(backup.zone == BODY_ZONE_CHEST && !backup.effects_applied, "Несовместимая форма сохранила старый адрес или питание.")

/datum/unit_test/species_organ_modifications/editor_slot_mapping/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/ipc)
	prefs.pref_species.set_organ_socket(ORGAN_SLOT_LEFT_ARM_AUG, null)
	var/datum/client_interface/organ_modification_test/fake_client = allocate(/datum/client_interface/organ_modification_test)
	fake_client.mob = allocate(/mob/living/carbon/human)
	prefs.parent = fake_client
	var/datum/character_setup/setup = allocate(/datum/character_setup, prefs)
	// Ненулевая цена в изолированной копии каталога делает возврат очков наблюдаемым.
	var/list/original_group = GLOB.body_modifications.groups[ORGAN_SLOT_LEFT_ARM_AUG]
	var/list/group = deepCopyList(original_group)
	var/list/cord_option
	for(var/list/option as anything in group["options"])
		if(option["id"] == "cord")
			cord_option = option
			break
	TEST_ASSERT_NOTNULL(cord_option, "Каталог потерял дополнительный зарядный кабель.")
	cord_option["cost"] = ORGAN_MODIFICATION_BUDGET - 1
	GLOB.body_modifications.groups[ORGAN_SLOT_LEFT_ARM_AUG] = group
	prefs.implant_mods = list("razor_claws" = TRUE)
	setup.set_organ_modification(list("slot" = ORGAN_SLOT_LEFT_ARM_AUG, "value" = "cord"))
	var/organ_replaced_set = prefs.organ_mods[ORGAN_SLOT_LEFT_ARM_AUG] == "cord" && !prefs.implant_mods["razor_claws"] && prefs.organ_modification_balance() == 1
	setup.toggle_body_implant(list("id" = "razor_claws"))
	var/set_replaced_organ = !prefs.organ_mods[ORGAN_SLOT_LEFT_ARM_AUG] && prefs.implant_mods["razor_claws"] && prefs.organ_modification_balance() == ORGAN_MODIFICATION_BUDGET - prefs.body_mod_implant_option("razor_claws")["cost"]
	setup.set_organ_modification(list("slot" = ORGAN_SLOT_LEFT_ARM_AUG, "value" = "stock"))
	var/stock_removed_set = !prefs.implant_mods["razor_claws"] && !length(prefs.organ_mods)
	prefs.implant_mods = list("razor_claws" = TRUE)
	cord_option["cost"] = ORGAN_MODIFICATION_BUDGET + 1
	setup.preview_dirty = FALSE
	setup.set_organ_modification(list("slot" = ORGAN_SLOT_LEFT_ARM_AUG, "value" = "cord"))
	var/rejected_without_changes = prefs.implant_mods["razor_claws"] && !length(prefs.organ_mods) && !setup.preview_dirty
	GLOB.body_modifications.groups[ORGAN_SLOT_LEFT_ARM_AUG] = original_group
	prefs.parent = null
	TEST_ASSERT(organ_replaced_set, "Выбор органа не снял парный комплект или не вернул его стоимость.")
	TEST_ASSERT(set_replaced_organ, "Выбор парного комплекта не снял орган из одного из его мест или не вернул стоимость.")
	TEST_ASSERT(stock_removed_set, "Возврат к штатному выбору оставил конфликтующий парный комплект.")
	TEST_ASSERT(rejected_without_changes, "Отказ по бюджету частично изменил выбранную анатомию.")

/datum/unit_test/species_organ_modifications/editor_stock_budget/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/ipc)
	var/datum/client_interface/organ_modification_test/fake_client = allocate(/datum/client_interface/organ_modification_test)
	fake_client.mob = allocate(/mob/living/carbon/human)
	prefs.parent = fake_client
	var/datum/character_setup/setup = allocate(/datum/character_setup, prefs)
	prefs.organ_mods = list(ORGAN_SLOT_POWER_CELL = "basic")
	prefs.implant_mods = list("subdermal_armor" = TRUE, "nutriment_pump" = TRUE)
	var/original_balance = prefs.organ_modification_balance()
	setup.preview_dirty = FALSE
	setup.set_organ_modification(list("slot" = ORGAN_SLOT_POWER_CELL, "value" = "stock"))
	var/stock_cannot_create_deficit = original_balance >= 0 && prefs.organ_mods[ORGAN_SLOT_POWER_CELL] == "basic" && prefs.organ_modification_balance() == original_balance && !setup.preview_dirty
	prefs.implant_mods["reinforced_skeleton"] = TRUE
	original_balance = prefs.organ_modification_balance()
	setup.set_organ_modification(list("slot" = ORGAN_SLOT_POWER_CELL, "value" = "stock"))
	var/stock_cannot_raise_deficit = original_balance < 0 && prefs.organ_mods[ORGAN_SLOT_POWER_CELL] == "basic" && prefs.organ_modification_balance() == original_balance && !setup.preview_dirty
	prefs.implant_mods = list()
	setup.set_organ_modification(list("slot" = ORGAN_SLOT_POWER_CELL, "value" = "stock"))
	var/affordable_stock_allowed = !prefs.organ_mods[ORGAN_SLOT_POWER_CELL] && prefs.organ_modification_balance() == ORGAN_MODIFICATION_BUDGET && setup.preview_dirty
	prefs.parent = null
	TEST_ASSERT(stock_cannot_create_deficit, "Возврат штатной батареи позволил сохранить улучшения, оплаченные её недостатками.")
	TEST_ASSERT(stock_cannot_raise_deficit, "Возврат штатной батареи увеличил уже имеющийся перерасход очков.")
	TEST_ASSERT(affordable_stock_allowed, "Возврат штатной батареи отклонён без перерасхода очков.")

/datum/unit_test/species_organ_modifications/additional_implant_installation/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	TEST_ASSERT_NULL(prefs.body_mod_organ_group(null), "Необязательный слот дополнительного импланта попал в индекс групп.")
	TEST_ASSERT_NULL(prefs.body_mod_organ_group(-1), "Числовой слот попал в позиционный индекс групп.")
	TEST_ASSERT_NULL(prefs.body_mod_organ_group("unknown_slot"), "Неизвестному слоту назначена чужая группа.")
	for(var/implant_id in list("subdermal_armor", "razor_claws"))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		prefs.implant_mods = list()
		prefs.implant_mods[implant_id] = TRUE
		prefs.apply_prefs_body_mods(body)
		var/list/option = prefs.body_mod_implant_option(implant_id)
		for(var/organ_type in option["paths"])
			var/obj/item/organ/organ = body.getorgan(organ_type)
			TEST_ASSERT_NOTNULL(organ, "Дополнительный имплант [organ_type] не установлен без каталожного слота.")
			TEST_ASSERT_EQUAL(organ.owner, body, "Дополнительный имплант не принадлежит целевому телу.")
			TEST_ASSERT_EQUAL(organ.organ_origin, ORGAN_ORIGIN_PREFERENCES, "Потеряно происхождение дополнительного импланта.")

/datum/unit_test/species_organ_modifications/independent_claws
	var/mob/living/carbon/human/recipient

/datum/unit_test/species_organ_modifications/independent_claws/proc/take_left_claw(mob/living/carbon/body, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(istype(organ, /obj/item/organ/cyberimp/arm/razor_claws/left))
		organ.Remove(TRUE)
		organ.Insert(recipient)

/datum/unit_test/species_organ_modifications/independent_claws/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.implant_mods = list("razor_claws" = TRUE)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	recipient = allocate(/mob/living/carbon/human)
	var/obj/item/organ/cyberimp/arm/razor_claws/right = allocate(/obj/item/organ/cyberimp/arm/razor_claws)
	TEST_ASSERT(right.Insert(recipient), "Не удалось занять правую руку трансплантатом.")
	RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(take_left_claw))
	prefs.apply_prefs_body_mods(body)
	UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
	var/obj/item/organ/cyberimp/arm/razor_claws/left/moved = recipient.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG)
	var/obj/item/organ/cyberimp/arm/razor_claws/issued = body.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG)
	TEST_ASSERT(istype(moved) && moved.installed_in(recipient) && moved.organ_origin == ORGAN_ORIGIN_TRANSPLANT, "При выдаче удалены или присвоены когти, пересаженные обработчиком сигнала.")
	TEST_ASSERT(istype(issued) && issued.installed_in(body) && !body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), "Отказ левой руки лишил правую независимого импланта.")
	var/obj/item/bodypart/arm = body.get_bodypart(BODY_ZONE_L_ARM)
	arm.drop_limb()
	prefs.apply_prefs_body_mods(body)
	TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG) && issued.installed_in(body), "Редактор установил когти без руки или пересоздал вторую часть комплекта.")
	TEST_ASSERT(arm.attach_limb(body), "Не удалось вернуть левую руку.")
	prefs.apply_prefs_body_mods(body)
	TEST_ASSERT(istype(body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), /obj/item/organ/cyberimp/arm/razor_claws/left) && issued.installed_in(body), "После возврата руки редактор не дополнил комплект.")
	moved.Remove(TRUE)
	allocated += moved
	prefs.apply_prefs_body_mods(recipient)
	TEST_ASSERT(right.installed_in(recipient) && right.organ_origin == ORGAN_ORIGIN_TRANSPLANT && istype(recipient.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), /obj/item/organ/cyberimp/arm/razor_claws/left), "Редактор затёр правый трансплантат или не установил свободные левые когти.")
	recipient = null

// Старые левые когти могут сменить владельца при восстановлении правой половины комплекта.
/datum/unit_test/species_organ_modifications/independent_claws/transferred_half/take_left_claw(mob/living/carbon/body, obj/item/organ/organ)
	// Запрет сна унаследован от обработчика сигнала.
	if(organ.type != /obj/item/organ/cyberimp/arm/razor_claws)
		return
	var/obj/item/organ/left = body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG)
	if(left)
		..(body, left)

/datum/unit_test/species_organ_modifications/independent_claws/transferred_half/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.implant_mods = list("razor_claws" = TRUE)
	TEST_ASSERT(prefs.apply_prefs_body_mods(body), "Не удалось выдать парные когти.")
	var/obj/item/organ/left = body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG)
	qdel(body.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG))
	recipient = allocate(/mob/living/carbon/human)
	RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(take_left_claw))
	var/complete = prefs.apply_prefs_body_mods(body)
	UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
	TEST_ASSERT(left?.installed_in(recipient) && istype(body.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG), /obj/item/organ/cyberimp/arm/razor_claws), "Пересадка лишила одно из тел оплаченного импланта.")
	TEST_ASSERT(!complete && !body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), "Прежние левые когти продублированы во время установки правых.")
	recipient = null

/datum/unit_test/species_organ_modifications/item_socket_registration/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/species/ipc/form = new
	TEST_ASSERT_NULL(form.resolve_organ_socket(null), "Пустой адрес сокета попал в индекс вида.")
	TEST_ASSERT_NULL(form.resolve_organ_socket(-1), "Числовой адрес сокета прочитал позиционный элемент индекса.")
	form.set_organ_socket(ORGAN_SLOT_POWER_CELL, new /datum/organ_socket/item/cell/equipped/main(/obj/item/stock_parts/cell/high))
	body.set_species(form)
	var/datum/component/organ_socket/component = body.get_organ_socket(ORGAN_SLOT_POWER_CELL)
	TEST_ASSERT_NOTNULL(component, "Регистрация не создала компонент аккумуляторного сокета.")
	var/obj/item/stock_parts/cell/stock = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	TEST_ASSERT(istype(stock, /obj/item/stock_parts/cell/high) && stock.loc == body, "Регистрация не установила штатную батарею из схемы вида.")
	TEST_ASSERT(component.granted_by_species, "Штатная батарея потеряла видимое редактору происхождение.")
	var/obj/item/created = component.create_item(body)
	allocated += created
	TEST_ASSERT(istype(created, /obj/item/stock_parts/cell/high), "Фабрика компонента не вызвала сокет действующего вида.")
	var/obj/item/stock_parts/cell/candidate = allocate(/obj/item/stock_parts/cell)
	TEST_ASSERT(component.accepts(candidate), "Компонент не проверил разрешённое семейство по схеме вида.")
	var/datum/species/ipc/empty_form = new
	empty_form.set_organ_socket(ORGAN_SLOT_POWER_CELL, new /datum/organ_socket/item/cell)
	body.set_species(empty_form)
	component = body.get_organ_socket(ORGAN_SLOT_POWER_CELL)
	TEST_ASSERT_NOTNULL(component, "Пустое предметное гнездо потеряло компонент.")
	TEST_ASSERT_NULL(body.get_anatomy_item(ORGAN_SLOT_POWER_CELL), "Пустое гнездо создало не объявленную в схеме батарею.")
	TEST_ASSERT(component.install(candidate), "Пустое гнездо отказало совместимой физической батарее.")
	TEST_ASSERT_EQUAL(body.get_anatomy_item(ORGAN_SLOT_POWER_CELL), candidate, "Гнездо заменило установленный предмет другим экземпляром.")

/datum/unit_test/species_organ_modifications/item_protocol/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/datum/organ_socket/item/socket = body.dna.species.resolve_organ_socket(ORGAN_SLOT_POWER_CELL)?.socket
	TEST_ASSERT_EQUAL(socket.item_type, /obj/item/stock_parts/cell/super, "Штатная батарея перестала определяться схемой сокета.")
	TEST_ASSERT(socket.replace_starting_item(body, ORGAN_SLOT_POWER_CELL, /obj/item/stock_parts/cell/high), "Общая установка не заменила штатную батарею.")
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	TEST_ASSERT_EQUAL(cell.type, /obj/item/stock_parts/cell/high, "Установлена другая батарея.")
	TEST_ASSERT(!socket.replace_starting_item(body, ORGAN_SLOT_POWER_CELL, /obj/item/stock_parts/cell/infinite), "Общий протокол разрешил стартовую самозарядную батарею.")
	var/datum/component/organ_socket/component = body.get_organ_socket(ORGAN_SLOT_POWER_CELL)
	component.granted_by_species = FALSE
	var/charge = cell.charge
	TEST_ASSERT(!socket.replace_starting_item(body, ORGAN_SLOT_POWER_CELL, /obj/item/stock_parts/cell), "Общая установка заменила стороннюю батарею.")
	TEST_ASSERT(body.get_anatomy_item(ORGAN_SLOT_POWER_CELL) == cell && cell.charge == charge, "Отказ установки потерял физическую батарею или её заряд.")

/datum/unit_test/species_organ_modifications/generated_groups/Run()
	var/datum/body_modification_catalogue/catalogue = allocate(/datum/body_modification_catalogue)
	var/list/tongue_group = catalogue.groups[ORGAN_SLOT_TONGUE]
	TEST_ASSERT_NOTNULL(tongue_group, "Политики речевых органов не создали новую группу языка.")
	TEST_ASSERT_EQUAL(length(catalogue.groups) - 1, 13, "Кроме новой группы языка изменился набор прежних групп.")
	TEST_ASSERT_EQUAL(length(tongue_group["options"]), 1, "Общая группа языка получила видовые улучшения или замены.")
	var/list/tongue_options = tongue_group["options"]
	var/list/tongue_stock = tongue_options[1]
	TEST_ASSERT(tongue_stock["id"] == "stock" && tongue_stock["cost"] == 0 && !tongue_stock["path"] && !tongue_stock["modification"] && !tongue_stock["remove"], "Общий штатный вариант языка подменяет или удаляет физический орган.")
	var/list/brain_group = catalogue.groups[ORGAN_SLOT_BRAIN]
	TEST_ASSERT_NOTNULL(brain_group, "Новые мозговые политики удалили группу ММИ.")
	TEST_ASSERT(brain_group["base"] == /obj/item/mmi && brain_group["socket_type"] == /datum/organ_socket/consciousness, "Новые мозговые политики изменили предметную группу ММИ.")
	var/choice_count = 0
	for(var/slot in catalogue.groups)
		var/list/group = catalogue.groups[slot]
		var/list/seen = list()
		TEST_ASSERT_EQUAL(group["slot"], slot, "Группа попала в чужой слот.")
		for(var/list/option as anything in group["options"])
			if(slot != ORGAN_SLOT_TONGUE)
				choice_count++
			TEST_ASSERT(!seen[option["id"]], "Повторный ID [option["id"]] в группе [slot].")
			seen[option["id"]] = TRUE
			var/obj/item/item_type = option["path"]
			if(!item_type)
				continue
			var/datum/body_modification/metadata = catalogue.declarations[item_type]
			var/list/declaration = metadata.option
			TEST_ASSERT_EQUAL(declaration?["path"], item_type, "Вариант унаследовал доступ к редактору без явного разрешения.")
			if(ispath(item_type, /obj/item/stock_parts/cell))
				var/obj/item/stock_parts/cell/cell_type = item_type
				TEST_ASSERT(!initial(cell_type.self_recharge), "В стартовом каталоге появилась самозарядная батарея.")
	TEST_ASSERT_EQUAL(choice_count, 48, "Изменился набор прежних стартовых вариантов.")
	var/list/tongue_types = list(
		/datum/species/shrimp = /obj/item/organ/tongue/shrimp,
		/datum/species/golem = /obj/item/organ/tongue/golem,
		/datum/species/golem/alloy = /obj/item/organ/tongue/abductor/golem,
	)
	for(var/species_type in tongue_types)
		var/datum/species/form = allocate(species_type)
		var/organ_type = tongue_types[species_type]
		var/list/native_group = catalogue.body_mod_organ_group(ORGAN_SLOT_TONGUE, form)
		TEST_ASSERT_NOTNULL(native_group, "[species_type] потерял каталог штатного речевого органа.")
		TEST_ASSERT(native_group == catalogue.organs[organ_type] && native_group["base"] == form.resolve_organ_type(ORGAN_SLOT_TONGUE), "[species_type] получил каталог чужого речевого органа.")
		TEST_ASSERT(!catalogue.body_mod_organ_locked(ORGAN_SLOT_TONGUE, form), "Штатный речевой орган [species_type] закрыт для собственных улучшений.")
		for(var/list/option as anything in native_group["options"])
			TEST_ASSERT(!option["path"] || option["path"] == organ_type, "Каталог [species_type] разрешил подмену речевого органа другим типом.")
		var/list/reinforced = catalogue.body_mod_organ_option(ORGAN_SLOT_TONGUE, "reinforced", form)
		TEST_ASSERT(reinforced?["path"] == organ_type && reinforced["modification"] == /datum/organ_modification/reinforced, "Укрепление [species_type] не сохраняет штатный тип речевого органа.")
	var/datum/species/human/human_form = allocate(/datum/species/human)
	TEST_ASSERT(catalogue.body_mod_organ_locked(ORGAN_SLOT_TONGUE, human_form), "Человек без явной политики языка получил доступ к чужому видовому каталогу.")
	TEST_ASSERT_NULL(catalogue.body_mod_organ_option(ORGAN_SLOT_TONGUE, "stock", human_form), "Общий штатный вариант разрешил человеку чужой язык.")
	TEST_ASSERT_NULL(catalogue.body_mod_organ_option(ORGAN_SLOT_TONGUE, "reinforced", human_form), "Человек унаследовал улучшение чужого речевого органа.")
	var/list/cell_group = catalogue.groups[ORGAN_SLOT_POWER_CELL]
	var/list/cell_prices = list(
		"stock" = 0, "basic" = -3, "upgraded" = -3, "upgraded_plus" = -2,
		"high" = -2, "high_plus" = -1, "super" = 0, "hyper" = 1, "bluespace" = 2,
	)
	TEST_ASSERT_EQUAL(length(cell_group["options"]), length(cell_prices), "Батареи получили лишние варианты или потеряли допустимые.")
	for(var/list/option as anything in cell_group["options"])
		TEST_ASSERT(option["id"] in cell_prices, "Неизвестная батарея в стартовом каталоге.")
		TEST_ASSERT_EQUAL(option["cost"], cell_prices[option["id"]], "Автоген изменил цену батареи [option["id"]].")
	var/datum/body_modification/metadata = catalogue.declarations[/obj/item/stock_parts/cell]
	var/list/declaration = metadata.group
	TEST_ASSERT_NOTEQUAL(cell_group, declaration, "Сборщик изменяет метаданные исходного типа.")
	TEST_ASSERT_EQUAL(length(declaration["options"]), 1, "Сборка дописала варианты в объявление типа.")
	cell_group["label"] = "Проверка изоляции"
	TEST_ASSERT_NOTEQUAL(GLOB.body_modifications.groups[ORGAN_SLOT_POWER_CELL]["label"], cell_group["label"], "Повторная сборка каталога меняет рабочий глобальный каталог.")

/datum/unit_test/species_organ_modifications/generated_catalogue_group/Run()
	var/datum/body_modification_catalogue/catalogue = allocate(/datum/body_modification_catalogue)
	catalogue.groups -= ORGAN_SLOT_EARS
	var/list/organs = catalogue.build_organ_catalogues()
	var/list/group = catalogue.groups[ORGAN_SLOT_EARS]
	TEST_ASSERT_NOTNULL(group, "Видовой каталог не создал отсутствующую группу редактора.")
	TEST_ASSERT_EQUAL(length(group["options"]), 1, "Общая группа получила модификации первого видового органа.")
	for(var/organ_type in list(/obj/item/organ/ears, /obj/item/organ/ears/cat, /obj/item/organ/ears/teshari))
		var/list/native_catalogue = organs[organ_type]
		var/list/seen = list()
		for(var/list/option as anything in native_catalogue["options"])
			TEST_ASSERT(!seen[option["id"]], "Автоген новой группы повторил штатный ID видового каталога.")
			seen[option["id"]] = TRUE
			TEST_ASSERT(!option["path"] || option["path"] == organ_type, "Новая группа разрешила модификацию чужого типа.")

/datum/unit_test/species_organ_modifications/catalogue_stability/Run()
	TEST_ASSERT_EQUAL(length(GLOB.body_modifications.organs), 91, "Не собраны явные политики штатных органов.")
	var/groups_before = json_encode(GLOB.body_modifications.groups)
	var/organs_before = json_encode(GLOB.body_modifications.organs)
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	for(var/species_type in list(/datum/species/mammal/vox, /datum/species/lizard, /datum/species/human, /datum/species/ipc, /datum/species/skeleton, /datum/species/golem, /datum/species/shrimp, /datum/species/android, /datum/species/synth, /datum/species/abductor))
		prefs.pref_species = allocate(species_type)
		for(var/slot in GLOB.body_modifications.groups)
			var/list/group = prefs.body_mod_organ_group(slot)
			TEST_ASSERT_NOTNULL(group, "Автоген потерял группу [slot] для [species_type].")
			var/list/seen = list()
			for(var/list/option as anything in group["options"])
				TEST_ASSERT(!seen[option["id"]], "Видовой каталог повторно объединил варианты.")
				seen[option["id"]] = TRUE
				prefs.body_mod_organ_option(slot, option["id"])
	TEST_ASSERT_EQUAL(json_encode(GLOB.body_modifications.groups), groups_before, "Чтение предпочтений изменяет общие группы.")
	TEST_ASSERT_EQUAL(json_encode(GLOB.body_modifications.organs), organs_before, "Чтение предпочтений меняет видовые каталоги.")

/datum/unit_test/species_organ_modifications/catalogues/Run()
	for(var/obj/item/organ/organ_type as anything in GLOB.body_modifications.organs)
		var/list/catalogue = GLOB.body_modifications.organs[organ_type]
		var/list/seen = list()
		TEST_ASSERT_EQUAL(catalogue["slot"], initial(organ_type.slot), "Каталог использует чужой слот: [organ_type].")
		for(var/list/option as anything in catalogue["options"])
			TEST_ASSERT(!seen[option["id"]], "Повторный ID [option["id"]] у [organ_type].")
			seen[option["id"]] = TRUE
			if(!option["modification"])
				continue
			TEST_ASSERT(option["cost"] >= 1 && option["cost"] <= 2, "Вариант обходит стартовый бюджет.")
			TEST_ASSERT_EQUAL(option["path"], organ_type, "Вариант подменяет физиологию органа.")
			var/obj/item/organ/organ = allocate(organ_type)
			var/flags_before = organ.organ_flags
			TEST_ASSERT(organ.apply_organ_modification(option["modification"]), "Нельзя применить заявленный вариант [option["id"]] к [organ_type].")
			TEST_ASSERT_EQUAL(organ.type, organ_type, "Вариант заменил тип органа.")
			TEST_ASSERT_EQUAL(organ.organ_flags, flags_before, "Вариант изменил жизненную необходимость, извлекаемость или уязвимость органа.")
			TEST_ASSERT(!organ.apply_organ_modification(option["modification"]), "Повторное применение суммирует улучшения.")
			TEST_ASSERT_NULL(organ.owner, "Подготовка варианта установила орган в тело.")

/datum/unit_test/species_organ_modifications/preferences/Run()
	var/list/cases = list(
		list(/datum/species/human, ORGAN_SLOT_HEART, "reinforced", /obj/item/organ/heart),
		list(/datum/species/lizard, ORGAN_SLOT_LUNGS, "heat_exchange", /obj/item/organ/lungs/lizard),
		list(/datum/species/insect, ORGAN_SLOT_LUNGS, "gas_filter", /obj/item/organ/lungs/tracheal),
		list(/datum/species/arachnid, ORGAN_SLOT_SPINNERET, "economical_weaving", /obj/item/organ/spinneret),
		list(/datum/species/mammal/teshari, ORGAN_SLOT_EARS, "protected_hearing", /obj/item/organ/ears/teshari),
		list(/datum/species/mammal/vox, ORGAN_SLOT_LUNGS, "efficient_breathing", /obj/item/organ/lungs/vox),
		list(/datum/species/ipc, ORGAN_SLOT_LUNGS, "economical_cooling", /obj/item/organ/lungs/ipc),
		list(/datum/species/mammal/protean, ORGAN_SLOT_STOMACH, "material_reserve", /obj/item/organ/stomach/protean),
		list(/datum/species/jelly/roundstartslime, ORGAN_SLOT_LUNGS, "plasma_absorption", /obj/item/organ/lungs/slime),
		list(/datum/species/diona, ORGAN_SLOT_LIVER, "regenerative", /obj/item/organ/liver/diona),
		list(/datum/species/pod, ORGAN_SLOT_STOMACH, "stable_digestion", /obj/item/organ/stomach/pod),
		list(/datum/species/mush, ORGAN_SLOT_STOMACH, "regenerative", /obj/item/organ/stomach/mushroom),
		list(/datum/species/ethereal, ORGAN_SLOT_STOMACH, "economical_bioelectric", /obj/item/organ/stomach/ethereal),
		list(/datum/species/nucleation, ORGAN_SLOT_HEART, "reinforced", /obj/item/organ/heart/strange_crystal),
		list(/datum/species/plasmaman, ORGAN_SLOT_LUNGS, "efficient_breathing", /obj/item/organ/lungs/plasmaman),
		list(/datum/species/golem, ORGAN_SLOT_LIVER, "reinforced", /obj/item/organ/liver/golem),
	)
	for(var/list/entry as anything in cases)
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(entry[1])
		var/obj/item/identity = body.get_anatomy_item(ORGAN_SLOT_BRAIN)
		var/datum/preferences/prefs = allocate(/datum/preferences, null)
		prefs.pref_species = allocate(entry[1])
		var/list/option = prefs.body_mod_organ_option(entry[2], entry[3])
		TEST_ASSERT_NOTNULL(option, "У [entry[1]] нет собственного варианта [entry[3]].")
		prefs.organ_mods = list()
		prefs.organ_mods[entry[2]] = entry[3]
		TEST_ASSERT_EQUAL(prefs.organ_modification_balance(), ORGAN_MODIFICATION_BUDGET - option["cost"], "Цена органа потеряна.")
		prefs.apply_prefs_body_mods(body)
		var/obj/item/organ/organ = body.getorganslot(entry[2])
		TEST_ASSERT(organ?.type == entry[4] && organ.organ_modification == option["modification"], "У [entry[1]] не установлен выбранный видовой вариант.")
		TEST_ASSERT_EQUAL(body.get_anatomy_item(ORGAN_SLOT_BRAIN), identity, "Замена органа затронула носитель личности.")
		prefs.apply_prefs_body_mods(body)
		TEST_ASSERT_EQUAL(body.getorganslot(entry[2]), organ, "Повторное применение пересоздало настроенный экземпляр.")

/datum/unit_test/species_organ_modifications/compatibility/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/mammal/vox)
	TEST_ASSERT_NULL(prefs.body_mod_organ_option(ORGAN_SLOT_LUNGS, "tier3"), "Вокс получил обычные кислородные лёгкие из редактора.")
	var/list/option = prefs.body_mod_organ_option(ORGAN_SLOT_LUNGS, "efficient_breathing")
	TEST_ASSERT_EQUAL(option?["path"], /obj/item/organ/lungs/vox, "Потеряны азотные лёгкие.")
	var/obj/item/organ/lungs/vox/lungs = allocate(/obj/item/organ/lungs/vox)
	var/pressure_before = lungs.safe_breath_min
	TEST_ASSERT(lungs.apply_organ_modification(option["modification"]), "Не применяется азотный вариант.")
	TEST_ASSERT_EQUAL(lungs.breathing_class, BREATH_NITROGEN, "Вариант изменил дыхательный газ вокса.")
	TEST_ASSERT(lungs.safe_breath_min < pressure_before && lungs.gas_min[lungs.breathing_class] == lungs.safe_breath_min && lungs.gas_max[lungs.breathing_class] == lungs.safe_breath_max, "Таблицы дыхания не соответствуют варианту.")
	prefs.organ_mods = list(ORGAN_SLOT_LUNGS = "efficient_breathing")
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/plasmaman)
	var/obj/item/organ/previous = body.getorganslot(ORGAN_SLOT_LUNGS)
	prefs.apply_prefs_body_mods(body)
	TEST_ASSERT_EQUAL(body.getorganslot(ORGAN_SLOT_LUNGS), previous, "Одинаковый ID установил чужую физиологию гостевой роли.")
	prefs.pref_species = allocate(/datum/species/ipc)
	TEST_ASSERT_NULL(prefs.body_mod_organ_option(ORGAN_SLOT_STOMACH, "reinforced"), "IPC получил отсутствующий желудок.")
	prefs.pref_species = allocate(/datum/species/jelly/roundstartslime)
	TEST_ASSERT(prefs.body_mod_organ_locked(ORGAN_SLOT_HEART), "У желе появилось сердце.")
	prefs.pref_species = allocate(/datum/species/diona)
	TEST_ASSERT(prefs.body_mod_organ_locked(ORGAN_SLOT_LUNGS), "Редактор добавил дионе обязательное дыхание.")
	prefs.pref_species = allocate(/datum/species/lizard)
	TEST_ASSERT_NOTNULL(prefs.body_mod_organ_option(ORGAN_SLOT_LUNGS, "tier3"), "Потерян ранее допустимый медицинский протез.")
	prefs.organ_mods = list(ORGAN_SLOT_STOMACH = "economical_refactory")
	prefs.drop_locked_body_mods()
	TEST_ASSERT(!length(prefs.organ_mods), "После смены вида сохранился неизвестный вариант органа.")

/datum/unit_test/species_organ_modifications/guest_budget/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/ipc)
	prefs.organ_mods = list(ORGAN_SLOT_POWER_CELL = "basic")
	prefs.implant_mods = list("subdermal_armor" = TRUE, "lynx_paws" = TRUE, "nutriment_pump" = TRUE)
	TEST_ASSERT(prefs.organ_modification_balance() >= 0, "Комплект со слабой батареей должен помещаться в бюджет IPC.")
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	TEST_ASSERT(prefs.organ_modification_balance(body.dna.species) < 0, "Отсутствующая батарея оплатила улучшения органического тела.")
	prefs.apply_prefs_body_mods(body)
	TEST_ASSERT_NULL(body.getorgan(/obj/item/organ/cyberimp/chest/subdermal_armor), "Сверхбюджетный комплект установлен гостевой роли.")
	body.set_species(/datum/species/ipc)
	var/datum/component/organ_socket/cell/socket = body.get_organ_socket(ORGAN_SLOT_POWER_CELL)
	socket.granted_by_species = FALSE
	prefs.apply_prefs_body_mods(body)
	TEST_ASSERT_NULL(body.getorgan(/obj/item/organ/cyberimp/chest/subdermal_armor), "Неустановленная слабая батарея оплатила улучшения.")

// Поздний обработчик забирает источник скидки, когда последний модуль уже установлен.
/datum/unit_test/species_organ_modifications/late_cell_loss
	var/obj/item/stock_parts/cell/high/claimed
	var/obj/item/organ/last_module
	var/trigger_slot = ORGAN_SLOT_BIOGENERATOR

/datum/unit_test/species_organ_modifications/late_cell_loss/proc/take_cell(mob/living/carbon/body, obj/item/organ/organ)
	SIGNAL_HANDLER
	// Возврат прежней детали тоже посылает сигнал установки, но батарея к этому моменту уже снята.
	if(organ.slot != trigger_slot || claimed)
		return
	last_module = organ
	claimed = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	claimed?.forceMove(run_loc_floor_top_right)

/datum/unit_test/species_organ_modifications/late_cell_loss/proc/apply_with_cell_loss(mob/living/carbon/human/body, datum/preferences/prefs)
	RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(take_cell))
	. = prefs.apply_prefs_body_mods(body)
	UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
	if(!QDELETED(claimed))
		allocated += claimed

/datum/unit_test/species_organ_modifications/late_cell_loss/proc/four_modules()
	return allocate_ipc_preferences(list("backup_power" = TRUE, "power_saving" = TRUE, "coolant_generator" = TRUE, "biogenerator" = TRUE), list(ORGAN_SLOT_POWER_CELL = "high"))

/datum/unit_test/species_organ_modifications/late_cell_loss/Run()
	var/datum/preferences/prefs = four_modules()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	TEST_ASSERT_EQUAL(prefs.organ_modification_balance(body.dna.species), 0, "Комплект должен целиком использовать бюджет и два очка за батарею.")
	var/complete = apply_with_cell_loss(body, prefs)
	TEST_ASSERT(istype(claimed) && claimed.loc == run_loc_floor_top_right && !body.get_anatomy_item(ORGAN_SLOT_POWER_CELL), "Редактор вернул себе или удалил снятую обработчиком батарею.")
	TEST_ASSERT(!complete && QDELETED(last_module) && !body.getorganslot(ORGAN_SLOT_BIOGENERATOR), "После утраты батареи остался четвёртый модуль за пределами бюджета.")
	for(var/slot in list(ORGAN_SLOT_BACKUP_POWER, ORGAN_SLOT_POWER_SAVING, ORGAN_SLOT_COOLANT_GENERATOR))
		var/obj/item/organ/module = body.getorganslot(slot)
		TEST_ASSERT(module?.installed_in(body), "Снята доступная за обычные очки деталь [slot].")
	TEST_ASSERT_EQUAL(length(prefs.implant_mods), 4, "Разовый отказ изменил сохранённый выбор.")
	TEST_ASSERT(prefs.apply_prefs_body_mods(body) && body.getorganslot(ORGAN_SLOT_BIOGENERATOR), "Повторная установка с новой батареей не завершила комплект.")
	TEST_ASSERT_EQUAL(claimed.loc, run_loc_floor_top_right, "Повторная установка забрала чужую батарею.")
	claimed = null
	last_module = null

// При уничтожении уже оплаченной детали освободившихся очков хватает на остаток комплекта.
/datum/unit_test/species_organ_modifications/late_cell_loss/destroyed_grant/take_cell(mob/living/carbon/body, obj/item/organ/organ)
	// Запрет сна задан в родительском обработчике сигнала.
	. = ..()
	if(organ.slot == trigger_slot)
		qdel(body.getorganslot(ORGAN_SLOT_BACKUP_POWER))

/datum/unit_test/species_organ_modifications/late_cell_loss/destroyed_grant/Run()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	var/complete = apply_with_cell_loss(body, four_modules())
	TEST_ASSERT(!complete && !QDELETED(claimed) && !body.get_anatomy_item(ORGAN_SLOT_POWER_CELL) && !body.getorganslot(ORGAN_SLOT_BACKUP_POWER), "Сценарий не лишил тело батареи и резерва.")
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_POWER_SAVING) && body.getorganslot(ORGAN_SLOT_COOLANT_GENERATOR) && last_module?.installed_in(body), "Уничтоженный резерв занял очки и лишил тело доступного биогенератора.")
	claimed = null
	last_module = null

// Ранее выданный модуль записан последним, но уже расходует часть обычного бюджета.
/datum/unit_test/species_organ_modifications/late_cell_loss/previous_grant/Run()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	var/datum/preferences/first = allocate_ipc_preferences(list("biogenerator" = TRUE))
	TEST_ASSERT(first.apply_prefs_body_mods(body), "Не удалось заранее установить биогенератор.")
	var/obj/item/organ/biogenerator/previous = body.getorganslot(ORGAN_SLOT_BIOGENERATOR)
	TEST_ASSERT(istype(previous) && previous.installed_in(body), "Прежняя выдача не оставила биогенератор в теле.")
	var/datum/preferences/prefs = four_modules()
	trigger_slot = ORGAN_SLOT_COOLANT_GENERATOR
	var/complete = apply_with_cell_loss(body, prefs)
	TEST_ASSERT(!complete && !QDELETED(claimed) && claimed.loc == run_loc_floor_top_right && !body.get_anatomy_item(ORGAN_SLOT_POWER_CELL), "Снятие слабой батареи не прервало выдачу.")
	TEST_ASSERT(previous.installed_in(body) && body.getorganslot(ORGAN_SLOT_BACKUP_POWER) && body.getorganslot(ORGAN_SLOT_POWER_SAVING), "Потерян прежний биогенератор или оплаченная часть комплекта.")
	TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_COOLANT_GENERATOR) && QDELETED(last_module), "Прежний биогенератор не учтён в бюджете при утрате батареи.")
	TEST_ASSERT(prefs.apply_prefs_body_mods(body) && previous.installed_in(body) && body.getorganslot(ORGAN_SLOT_COOLANT_GENERATOR), "Повторная выдача не дополнила комплект с прежним биогенератором.")
	claimed = null
	last_module = null

// Чужая деталь занимает место, но за отказ установить собственную очки не списываются.
/datum/unit_test/species_organ_modifications/late_cell_loss/occupied_slot/Run()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	var/obj/item/organ/accessory/power_module/backup/transplant = allocate(/obj/item/organ/accessory/power_module/backup)
	TEST_ASSERT(transplant.Insert(body), "Не удалось занять место резервного аккумулятора.")
	var/complete = apply_with_cell_loss(body, four_modules())
	TEST_ASSERT(!complete && !QDELETED(claimed) && claimed.loc == run_loc_floor_top_right && !body.get_anatomy_item(ORGAN_SLOT_POWER_CELL), "Не удалось снять батарею на последнем модуле.")
	TEST_ASSERT(transplant.installed_in(body) && transplant.organ_origin == ORGAN_ORIGIN_TRANSPLANT, "Редактор удалил или присвоил чужой резерв.")
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_POWER_SAVING) && body.getorganslot(ORGAN_SLOT_COOLANT_GENERATOR) && last_module?.installed_in(body), "Отказ при занятом месте отнял очки у доступного за обычный бюджет биогенератора.")
	claimed = null
	last_module = null

// Отмена замены должна вернуть тот же повреждённый орган. Чужая батарея того же типа скидки не даёт.
/datum/unit_test/species_organ_modifications/conditional_replacement
	var/obj/item/stock_parts/cell/high/plus/replacement
	var/obj/item/stock_parts/cell/high/plus/claimed
	var/obj/item/organ/lungs/ipc/issued

/datum/unit_test/species_organ_modifications/conditional_replacement/proc/exchange_cell(mob/living/carbon/body, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(organ.slot != ORGAN_SLOT_LUNGS || !organ.organ_modification)
		return
	issued = organ
	var/datum/component/organ_socket/cell/socket = body.get_organ_socket(ORGAN_SLOT_POWER_CELL)
	claimed = socket.item
	claimed.forceMove(run_loc_floor_top_right)
	socket.install(replacement)

/datum/unit_test/species_organ_modifications/conditional_replacement/proc/cooling_preferences()
	return allocate_ipc_preferences(organs = list(
		ORGAN_SLOT_POWER_CELL = "high_plus", ORGAN_SLOT_EYES = "light_filter", ORGAN_SLOT_EARS = "protected_hearing",
		ORGAN_SLOT_HEART = "reinforced", ORGAN_SLOT_LIVER = "reinforced", ORGAN_SLOT_LUNGS = "intensive_cooling",
	))

/datum/unit_test/species_organ_modifications/conditional_replacement/Run()
	var/datum/preferences/prefs = cooling_preferences()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	TEST_ASSERT_EQUAL(prefs.organ_modification_balance(body.dna.species), 0, "Нужна замена сверх обычного бюджета на одно очко.")
	var/obj/item/organ/lungs/ipc/original = body.getorganslot(ORGAN_SLOT_LUNGS)
	original.setOrganDamage(7)
	var/obj/item/carrier = body.consciousness_carrier
	replacement = allocate(/obj/item/stock_parts/cell/high/plus, run_loc_floor_bottom_left)
	RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(exchange_cell))
	var/complete = prefs.apply_prefs_body_mods(body)
	UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
	if(!QDELETED(claimed))
		allocated += claimed
	TEST_ASSERT(!complete && !QDELETED(claimed) && claimed.loc == run_loc_floor_top_right && body.get_anatomy_item(ORGAN_SLOT_POWER_CELL) == replacement, "Редактор присвоил чужую батарею или зачёл её как свою.")
	TEST_ASSERT(QDELETED(issued) && original.installed_in(body) && original.organ_origin == ORGAN_ORIGIN_SPECIES && original.damage == 7, "Утеряно состояние штатной системы охлаждения при отмене замены.")
	TEST_ASSERT_EQUAL(body.consciousness_carrier, carrier, "Отмена замены сменила носитель личности.")
	var/obj/item/organ/eyes/eyes = body.getorganslot(ORGAN_SLOT_EYES)
	TEST_ASSERT_EQUAL(eyes.organ_modification, /datum/organ_modification/light_filter, "Отменена оплаченная без скидки оптика.")
	replacement.forceMove(run_loc_floor_bottom_left)
	TEST_ASSERT(prefs.apply_prefs_body_mods(body) && QDELETED(original), "После снятия чужой батареи не удалось подтвердить повторную замену.")
	var/obj/item/organ/lungs/ipc/cooling = body.getorganslot(ORGAN_SLOT_LUNGS)
	TEST_ASSERT(eyes.installed_in(body) && cooling?.organ_modification == /datum/organ_modification/cooling/intensive, "Повторная выдача не сохранила первую часть набора.")
	replacement = null
	claimed = null
	issued = null

// Последнее уведомление об удалении прежнего органа тоже может изменить состояние тела.
/datum/unit_test/species_organ_modifications/conditional_replacement/finalization
	var/mob/living/carbon/human/patient

/datum/unit_test/species_organ_modifications/conditional_replacement/finalization/proc/take_cell(obj/item/organ/original)
	SIGNAL_HANDLER
	claimed = patient.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	claimed?.forceMove(run_loc_floor_top_right)

/datum/unit_test/species_organ_modifications/conditional_replacement/finalization/Run()
	patient = allocate_ipc_body()
	var/datum/preferences/prefs = cooling_preferences()
	var/obj/item/organ/lungs/ipc/original = patient.getorganslot(ORGAN_SLOT_LUNGS)
	original.setOrganDamage(7)
	var/obj/item/carrier = patient.consciousness_carrier
	RegisterSignal(original, COMSIG_PARENT_QDELETING, PROC_REF(take_cell))
	var/complete = prefs.apply_prefs_body_mods(patient)
	if(!QDELETED(original))
		UnregisterSignal(original, COMSIG_PARENT_QDELETING)
	if(!QDELETED(claimed))
		allocated += claimed
	TEST_ASSERT(!QDELETED(claimed) && claimed.loc == run_loc_floor_top_right && !patient.get_anatomy_item(ORGAN_SLOT_POWER_CELL), "При удалении прежнего органа не удалось изъять батарею.")
	TEST_ASSERT(!complete, "Утрата батареи при завершении замены осталась незамеченной.")
	var/obj/item/organ/lungs/ipc/cooling = patient.getorganslot(ORGAN_SLOT_LUNGS)
	TEST_ASSERT(istype(cooling) && cooling.installed_in(patient) && patient.consciousness_carrier == carrier, "Позднее изъятие батареи лишило тело системы охлаждения или сменило носитель личности.")
	TEST_ASSERT(!cooling.organ_modification && cooling.organ_origin == ORGAN_ORIGIN_SPECIES && cooling.damage == 7, "После окончательной утраты скидки осталось улучшение или пропал прежний урон.")
	TEST_ASSERT(cooling.cooling_coolant_drain == initial(cooling.cooling_coolant_drain) && cooling.cooling_rate == initial(cooling.cooling_rate), "После отмены улучшения сохранились его физические множители.")
	TEST_ASSERT(prefs.apply_prefs_body_mods(patient), "Повторная выдача с новой штатно установленной батареей не завершила комплект.")
	patient = null
	claimed = null

// В момент установки обработчик может забрать и скидку, и снятый с тела орган.
/datum/unit_test/species_organ_modifications/conditional_replacement/lost_original
	var/obj/item/organ/lungs/ipc/original
	var/destroy_original

/datum/unit_test/species_organ_modifications/conditional_replacement/lost_original/exchange_cell(mob/living/carbon/body, obj/item/organ/organ)
	. = ..()
	if(organ != issued)
		return
	if(destroy_original)
		qdel(original)
	else
		original.forceMove(run_loc_floor_top_right)

/datum/unit_test/species_organ_modifications/conditional_replacement/lost_original/Run()
	for(var/destroyed in list(FALSE, TRUE))
		var/mob/living/carbon/human/body = allocate_ipc_body()
		var/datum/preferences/prefs = cooling_preferences()
		var/obj/item/carrier = body.consciousness_carrier
		original = body.getorganslot(ORGAN_SLOT_LUNGS)
		original.setOrganDamage(7)
		destroy_original = destroyed
		replacement = allocate(/obj/item/stock_parts/cell/high/plus, run_loc_floor_bottom_left)
		RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(exchange_cell))
		var/complete = prefs.apply_prefs_body_mods(body)
		UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
		if(!QDELETED(claimed))
			allocated += claimed
		if(!QDELETED(original) && !original.owner)
			allocated += original
		TEST_ASSERT(!complete && !QDELETED(claimed) && claimed.loc == run_loc_floor_top_right && body.get_anatomy_item(ORGAN_SLOT_POWER_CELL) == replacement, "При потере прежнего органа не сохранены обе ячейки.")
		TEST_ASSERT(destroyed ? QDELETED(original) : (!QDELETED(original) && original.loc == run_loc_floor_top_right && original.damage == 7), "Отмена затронула унесённый орган.")
		var/obj/item/organ/lungs/ipc/cooling = body.getorganslot(ORGAN_SLOT_LUNGS)
		TEST_ASSERT(istype(cooling) && cooling.installed_in(body) && !cooling.organ_modification && cooling.damage == 7 && cooling.organ_origin == ORGAN_ORIGIN_SPECIES, "Потеря прежнего органа оставила тело без штатного охлаждения или изменила урон.")
		TEST_ASSERT(QDELETED(issued) && body.consciousness_carrier == carrier, "В теле осталось неоплаченное улучшение или изменился носитель личности.")
		issued = null
		original = null
		claimed = null
		replacement = null

// Установка и окончательное удаление исходной детали могут оставить место полностью пустым.
/datum/unit_test/species_organ_modifications/conditional_replacement/lost_original/lost_pair/exchange_cell(mob/living/carbon/body, obj/item/organ/organ)
	. = ..()
	if(organ == issued)
		qdel(organ)

/datum/unit_test/species_organ_modifications/conditional_replacement/finalization/lost_pair/take_cell(obj/item/organ/original)
	. = ..()
	qdel(patient.getorganslot(ORGAN_SLOT_LUNGS))

// Удаление прежнего контура может затронуть только установленный взамен, не снимая скидку.
/datum/unit_test/species_organ_modifications/conditional_replacement/finalization/retained_discount/proc/remove_cooling(obj/item/organ/original)
	SIGNAL_HANDLER
	issued = patient.getorganslot(ORGAN_SLOT_LUNGS)
	qdel(issued)

/datum/unit_test/species_organ_modifications/conditional_replacement/finalization/retained_discount/Run()
	patient = allocate_ipc_body()
	var/datum/preferences/prefs = cooling_preferences()
	var/obj/item/organ/lungs/ipc/original = patient.getorganslot(ORGAN_SLOT_LUNGS)
	original.setOrganDamage(7)
	var/obj/item/carrier = patient.consciousness_carrier
	RegisterSignal(original, COMSIG_PARENT_QDELETING, PROC_REF(remove_cooling))
	var/complete = prefs.apply_prefs_body_mods(patient)
	var/obj/item/organ/lungs/ipc/cooling = patient.getorganslot(ORGAN_SLOT_LUNGS)
	TEST_ASSERT(!complete && QDELETED(original) && QDELETED(issued) && istype(patient.get_anatomy_item(ORGAN_SLOT_POWER_CELL), /obj/item/stock_parts/cell/high/plus), "При удалении двух контуров не сохранена батарея или ошибочно подтверждён заказ.")
	TEST_ASSERT(istype(cooling) && cooling.installed_in(patient) && cooling.organ_origin == ORGAN_ORIGIN_SPECIES && !cooling.organ_modification && cooling.damage == 7, "Сохранённая скидка оставила тело без исправной штатной замены с прежним уроном.")
	TEST_ASSERT(patient.consciousness_carrier == carrier && prefs.apply_prefs_body_mods(patient), "Изменился носитель либо комплект не удалось завершить повторно.")
	patient = null
	issued = null

/datum/unit_test/species_organ_modifications/conditional_replacement/changed_address
	var/mob/living/carbon/human/patient
	var/moved

/datum/unit_test/species_organ_modifications/conditional_replacement/changed_address/proc/return_liver(obj/item/organ/original)
	SIGNAL_HANDLER
	var/datum/species/form = patient.dna.species
	var/datum/organ_slot/place = form.resolve_organ_socket(ORGAN_SLOT_LIVER)
	moved = place.zone == BODY_ZONE_PRECISE_GROIN
	form.set_organ_socket(ORGAN_SLOT_LIVER, place.socket, BODY_ZONE_CHEST, BODY_ZONE_CHEST)
	var/obj/item/organ/liver/liver = patient.getorganslot(ORGAN_SLOT_LIVER)
	liver.apply_species_zone(patient)

/datum/unit_test/species_organ_modifications/conditional_replacement/changed_address/Run()
	patient = allocate_ipc_body()
	var/datum/preferences/prefs = cooling_preferences()
	prefs.organ_placements = list(ORGAN_SLOT_LIVER = BODY_ZONE_PRECISE_GROIN)
	var/obj/item/organ/lungs/ipc/original = patient.getorganslot(ORGAN_SLOT_LUNGS)
	RegisterSignal(original, COMSIG_PARENT_QDELETING, PROC_REF(return_liver))
	var/complete = prefs.apply_prefs_body_mods(patient)
	if(!QDELETED(original))
		UnregisterSignal(original, COMSIG_PARENT_QDELETING)
	var/obj/item/organ/liver/liver = patient.getorganslot(ORGAN_SLOT_LIVER)
	TEST_ASSERT(moved && liver?.zone == BODY_ZONE_CHEST, "Обработчик не вернул уже перенесённую печень в грудь.")
	TEST_ASSERT(!complete, "Изменение положения в конце выдачи не повлияло на отчёт о переносе.")
	TEST_ASSERT(prefs.apply_prefs_body_mods(patient) && liver.installed_in(patient) && liver.zone == BODY_ZONE_PRECISE_GROIN, "Повторная выдача не восстановила место той же печени.")
	patient = null

// Изменение адреса вне текущего выбора тоже может нарушить ограничение одной детали на зону.
/datum/unit_test/species_organ_modifications/conditional_replacement/changed_address/conflict/return_liver(obj/item/organ/original)
	// Запрет сна унаследован от обработчика сигнала.
	var/datum/species/form = patient.dna.species
	var/datum/organ_slot/place = form.resolve_organ_socket(ORGAN_SLOT_BACKUP_POWER)
	var/obj/item/organ/backup = patient.getorganslot(ORGAN_SLOT_BACKUP_POWER)
	moved = form.resolve_organ_zone(ORGAN_SLOT_POWER_SAVING) == BODY_ZONE_L_ARM
	form.set_organ_socket(ORGAN_SLOT_BACKUP_POWER, place.socket, BODY_ZONE_L_ARM, BODY_ZONE_L_ARM)
	backup.apply_species_zone(patient)

/datum/unit_test/species_organ_modifications/conditional_replacement/changed_address/conflict/Run()
	patient = allocate_ipc_body()
	var/datum/preferences/prefs = allocate_ipc_preferences(list("backup_power" = TRUE, "power_saving" = TRUE))
	prefs.organ_placements = list(ORGAN_SLOT_BACKUP_POWER = BODY_ZONE_R_ARM)
	TEST_ASSERT(prefs.apply_prefs_body_mods(patient), "Не удалось перенести резерв в правую руку.")
	prefs.organ_mods = list(ORGAN_SLOT_POWER_CELL = "high_plus", ORGAN_SLOT_EYES = "light_filter", ORGAN_SLOT_LIVER = "reinforced")
	prefs.organ_placements = list(ORGAN_SLOT_POWER_SAVING = BODY_ZONE_L_ARM)
	var/obj/item/organ/original = patient.getorganslot(ORGAN_SLOT_LIVER)
	RegisterSignal(original, COMSIG_PARENT_QDELETING, PROC_REF(return_liver))
	var/complete = prefs.apply_prefs_body_mods(patient)
	if(!QDELETED(original))
		UnregisterSignal(original, COMSIG_PARENT_QDELETING)
	TEST_ASSERT(moved && patient.dna.species.resolve_organ_zone(ORGAN_SLOT_BACKUP_POWER) == BODY_ZONE_L_ARM, "Обработчик не переместил резерв к энергосбережению.")
	TEST_ASSERT(!complete, "Два переноса в левую руку приняты при выдаче.")
	prefs.organ_placements = list(ORGAN_SLOT_POWER_SAVING = BODY_ZONE_R_ARM)
	TEST_ASSERT(prefs.apply_prefs_body_mods(patient), "После устранения конфликта не удалось разнести модули по рукам.")
	patient = null

/datum/unit_test/species_organ_modifications/frozen_selection
	var/datum/preferences/prefs

/datum/unit_test/species_organ_modifications/frozen_selection/proc/change_choice(mob/living/carbon/body, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(organ.slot == ORGAN_SLOT_LUNGS)
		prefs.implant_mods["coolant_generator"] = TRUE
		prefs.organ_placements[ORGAN_SLOT_BACKUP_POWER] = BODY_ZONE_L_ARM

/datum/unit_test/species_organ_modifications/frozen_selection/Run()
	prefs = allocate_ipc_preferences(list("backup_power" = TRUE, "power_saving" = TRUE), list(ORGAN_SLOT_LUNGS = "intensive_cooling"))
	prefs.organ_placements = list(ORGAN_SLOT_BACKUP_POWER = BODY_ZONE_R_ARM)
	var/mob/living/carbon/human/body = allocate_ipc_body()
	RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(change_choice))
	prefs.apply_prefs_body_mods(body)
	UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
	TEST_ASSERT(prefs.organ_modification_balance() < 0 && !body.getorganslot(ORGAN_SLOT_COOLANT_GENERATOR), "Вложенный сигнал расширил уже проверенный комплект.")
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_BACKUP_POWER) && body.getorganslot(ORGAN_SLOT_POWER_SAVING), "Запланированные модули не установлены.")
	var/obj/item/organ/accessory/power_module/backup/backup = body.getorganslot(ORGAN_SLOT_BACKUP_POWER)
	TEST_ASSERT(prefs.organ_placements[ORGAN_SLOT_BACKUP_POWER] == BODY_ZONE_L_ARM && backup.zone == BODY_ZONE_R_ARM, "Изменение выбора во время выдачи перенесло резерв в другую руку или было затёрто.")
	prefs = null

/datum/unit_test/species_organ_modifications/nested_grant
	var/datum/preferences/other_prefs
	var/mob/living/carbon/human/other_body
	var/nested_accepted
	var/other_accepted

/datum/unit_test/species_organ_modifications/nested_grant/proc/apply_other_selection(mob/living/carbon/human/body, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(organ.slot != ORGAN_SLOT_LUNGS)
		return
	nested_accepted = other_prefs.apply_prefs_body_mods(body)
	other_accepted = other_prefs.apply_prefs_body_mods(other_body)

/datum/unit_test/species_organ_modifications/nested_grant/Run()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	var/datum/preferences/prefs = allocate_ipc_preferences(list("backup_power" = TRUE, "power_saving" = TRUE), list(ORGAN_SLOT_LUNGS = "intensive_cooling"))
	other_prefs = allocate_ipc_preferences(list("backup_power" = TRUE, "power_saving" = TRUE, "coolant_generator" = TRUE))
	other_body = allocate_ipc_body()
	TEST_ASSERT(prefs.organ_modification_balance() == 0 && other_prefs.organ_modification_balance() == 0, "Каждый комплект отдельно должен занимать весь бюджет.")
	RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(apply_other_selection))
	var/complete = prefs.apply_prefs_body_mods(body)
	UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
	TEST_ASSERT(other_accepted && other_body.getorganslot(ORGAN_SLOT_COOLANT_GENERATOR), "Вложенная выдача независимому телу не состоялась.")
	TEST_ASSERT(!nested_accepted && !body.getorganslot(ORGAN_SLOT_COOLANT_GENERATOR), "Второй комплект добавил к первому бесплатный генератор хладагента.")
	var/obj/item/organ/lungs/ipc/cooling = body.getorganslot(ORGAN_SLOT_LUNGS)
	TEST_ASSERT(complete && cooling?.organ_modification == /datum/organ_modification/cooling/intensive && body.getorganslot(ORGAN_SLOT_BACKUP_POWER) && body.getorganslot(ORGAN_SLOT_POWER_SAVING), "Второй комплект помешал выполнить исходный заказ.")
	TEST_ASSERT(prefs.apply_prefs_body_mods(body) && cooling.installed_in(body), "После вложенного вызова повторная выдача осталась заблокирована или заменила охлаждение.")
	other_prefs = null
	other_body = null

// Повторная выдача учитывает сохранившиеся части прежнего выбора, даже если их нет в следующем плане.
/datum/unit_test/species_organ_modifications/combined_budget/Run()
	for(var/earlier in list(ORGAN_SLOT_LUNGS, ORGAN_SLOT_POWER_CELL, ORGAN_SLOT_BIOGENERATOR))
		var/mob/living/carbon/human/body = allocate_ipc_body()
		var/datum/preferences/first = allocate_ipc_preferences(list("power_saving" = TRUE, "backup_power" = TRUE))
		switch(earlier)
			if(ORGAN_SLOT_LUNGS)
				first.organ_mods[earlier] = "intensive_cooling"
			if(ORGAN_SLOT_POWER_CELL)
				first.organ_mods[earlier] = "bluespace"
			if(ORGAN_SLOT_BIOGENERATOR)
				first.implant_mods["biogenerator"] = TRUE
		TEST_ASSERT(first.organ_modification_balance() == 0 && first.apply_prefs_body_mods(body), "Не удалось выдать первый комплект с [earlier].")
		var/obj/item/previous = body.get_anatomy_item(earlier)
		var/obj/item/organ/backup = body.getorganslot(ORGAN_SLOT_BACKUP_POWER)
		var/datum/preferences/next = allocate_ipc_preferences(list("backup_power" = TRUE, "power_saving" = TRUE, "coolant_generator" = TRUE))
		TEST_ASSERT(!next.apply_prefs_body_mods(body) && !body.getorganslot(ORGAN_SLOT_COOLANT_GENERATOR), "При повторной выдаче [earlier] не занял очки и позволил потратить восемь из шести.")
		TEST_ASSERT(previous && body.get_anatomy_item(earlier) == previous && backup.installed_in(body), "Отказ затронул ранее выданные детали.")
		qdel(backup)
		next.implant_mods -= "backup_power"
		TEST_ASSERT(next.apply_prefs_body_mods(body) && body.getorganslot(ORGAN_SLOT_COOLANT_GENERATOR) && body.get_anatomy_item(earlier) == previous, "После освобождения двух очков недоступен совместимый комплект.")

// Очки за удешевление освобождаются только после состоявшейся замены.
/datum/unit_test/species_organ_modifications/failed_downgrade/proc/reject_cooling(mob/living/carbon/body, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(organ.slot == ORGAN_SLOT_LUNGS && organ.organ_modification == /datum/organ_modification/cooling/economical)
		qdel(organ)

/datum/unit_test/species_organ_modifications/failed_downgrade/Run()
	for(var/replace_first in list(TRUE, FALSE))
		var/mob/living/carbon/human/body = allocate_ipc_body()
		var/datum/preferences/first = allocate_ipc_preferences(organs = list(ORGAN_SLOT_LUNGS = "intensive_cooling"))
		TEST_ASSERT(first.apply_prefs_body_mods(body), "Не удалось выдать дорогой контур.")
		var/obj/item/organ/cooling = body.getorganslot(ORGAN_SLOT_LUNGS)
		var/list/cheaper = list(ORGAN_SLOT_LUNGS = "economical_cooling")
		var/list/other = list(ORGAN_SLOT_EYES = "light_filter", ORGAN_SLOT_EARS = "protected_hearing")
		var/datum/preferences/next = allocate_ipc_preferences()
		if(replace_first)
			next.organ_mods = cheaper + other
			next.implant_mods["backup_power"] = TRUE
		else
			other[ORGAN_SLOT_HEART] = "reinforced"
			other[ORGAN_SLOT_LIVER] = "reinforced"
			next.organ_mods = other + cheaper
		TEST_ASSERT_EQUAL(next.organ_modification_balance(), 0, "Новый заказ должен занять весь бюджет.")
		RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(reject_cooling))
		var/complete = next.apply_prefs_body_mods(body)
		UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
		var/obj/item/organ/eyes = body.getorganslot(ORGAN_SLOT_EYES)
		var/obj/item/organ/ears = body.getorganslot(ORGAN_SLOT_EARS)
		TEST_ASSERT(!complete && cooling.installed_in(body) && cooling.organ_modification == /datum/organ_modification/cooling/intensive, "При отказе пропал прежний контур.")
		TEST_ASSERT(eyes?.organ_modification && ears?.organ_modification, "Отказ снял доступные за обычный бюджет органы.")
		var/obj/item/organ/liver = body.getorganslot(ORGAN_SLOT_LIVER)
		TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_BACKUP_POWER) && !liver?.organ_modification, "Несостоявшееся удешевление разрешило потратить семь очков из шести.")
		TEST_ASSERT(next.apply_prefs_body_mods(body) && QDELETED(cooling), "После успешной замены очки не освободились.")
		liver = body.getorganslot(ORGAN_SLOT_LIVER)
		TEST_ASSERT(replace_first ? !!body.getorganslot(ORGAN_SLOT_BACKUP_POWER) : !!liver?.organ_modification, "После успешной замены не выдана последняя покупка.")

// При полном бюджете даже первая новая деталь требует возврата за выданный ранее контур.
/datum/unit_test/species_organ_modifications/paid_replacement
	var/obj/item/organ/original

/datum/unit_test/species_organ_modifications/paid_replacement/proc/keep_cooling(mob/living/carbon/body, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(organ.slot == ORGAN_SLOT_LUNGS && !QDELETED(original) && !original.owner)
		original.forceMove(run_loc_floor_top_right)

/datum/unit_test/species_organ_modifications/paid_replacement/Run()
	for(var/claimed in list(FALSE, TRUE))
		var/mob/living/carbon/human/body = allocate_ipc_body()
		var/datum/preferences/prefs = allocate_ipc_preferences(list("backup_power" = TRUE, "power_saving" = TRUE), list(ORGAN_SLOT_LUNGS = "intensive_cooling"))
		TEST_ASSERT(prefs.apply_prefs_body_mods(body), "Не удалось израсходовать шесть очков до замены.")
		original = body.getorganslot(ORGAN_SLOT_LUNGS)
		original.setOrganDamage(7)
		var/obj/item/organ/original_ears = body.getorganslot(ORGAN_SLOT_EARS)
		original_ears.setOrganDamage(7)
		prefs.organ_mods = list(ORGAN_SLOT_EARS = "protected_hearing", ORGAN_SLOT_LUNGS = "economical_cooling")
		if(claimed)
			RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(keep_cooling))
		var/complete = prefs.apply_prefs_body_mods(body)
		if(claimed)
			UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
			allocated += original
		var/obj/item/organ/cooling = body.getorganslot(ORGAN_SLOT_LUNGS)
		var/obj/item/organ/ears = body.getorganslot(ORGAN_SLOT_EARS)
		TEST_ASSERT(body.getorganslot(ORGAN_SLOT_BACKUP_POWER) && body.getorganslot(ORGAN_SLOT_POWER_SAVING), "При замене пропала независимая оплаченная деталь.")
		if(claimed)
			TEST_ASSERT(!complete && original.loc == run_loc_floor_top_right && original.damage == 7, "Переход старой детали к другому владельцу не замечен.")
			TEST_ASSERT(cooling && !cooling.organ_modification && cooling.damage == 7 && !ears?.organ_modification, "Сохранённый платный контур дал очки ещё на две покупки.")
			TEST_ASSERT(ears == original_ears && ears.damage == 7, "При отмене неоплаченной защиты слуха пропал доступный исходный орган.")
		else
			TEST_ASSERT(complete && QDELETED(original) && cooling?.organ_modification == /datum/organ_modification/cooling/economical && ears?.organ_modification, "Корректная замена при полном бюджете не освободила разницу в цене.")
		original = null

// Если прежний контур забрали, незаработанная экономия не оплачивает замену батареи.
/datum/unit_test/species_organ_modifications/paid_replacement/upgrade_cell/Run()
	for(var/claimed in list(FALSE, TRUE))
		var/mob/living/carbon/human/body = allocate_ipc_body()
		var/datum/preferences/prefs = allocate_ipc_preferences(list("backup_power" = TRUE), list(ORGAN_SLOT_LUNGS = "intensive_cooling", ORGAN_SLOT_EARS = "protected_hearing", ORGAN_SLOT_POWER_CELL = "hyper"))
		TEST_ASSERT(prefs.organ_modification_balance() == 0 && prefs.apply_prefs_body_mods(body), "Не удалось выдать исходный набор с платной батареей.")
		original = body.getorganslot(ORGAN_SLOT_LUNGS)
		var/obj/item/stock_parts/cell/previous = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
		previous.use(137)
		var/charge = previous.charge
		prefs.organ_mods[ORGAN_SLOT_LUNGS] = "economical_cooling"
		prefs.organ_mods[ORGAN_SLOT_POWER_CELL] = "bluespace"
		if(claimed)
			RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(keep_cooling))
		var/complete = prefs.apply_prefs_body_mods(body)
		var/obj/item/stock_parts/cell/current = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
		if(claimed)
			UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
			allocated += original
			TEST_ASSERT(!complete && original.loc == run_loc_floor_top_right, "Утрата возврата за контур не прервала покупку.")
			TEST_ASSERT(!QDELETED(previous) && current == previous && previous.loc == body && previous.charge == charge, "При отмене неоплаченного повышения класса потеряна прежняя ячейка или её заряд.")
		else
			TEST_ASSERT(complete && QDELETED(previous) && current?.type == /obj/item/stock_parts/cell/bluespace, "Реальную разницу в цене контура не зачли за новую ячейку.")
		original = null

// Старая батарея вернулась в разъём, но уже переданная новая ячейка тоже стоит очков.
/datum/unit_test/species_organ_modifications/paid_cell/early_transfer
	var/obj/item/stock_parts/cell/issued
	var/mob/living/carbon/human/recipient

/datum/unit_test/species_organ_modifications/paid_cell/early_transfer/proc/take_cell(mob/living/carbon/body, slot, obj/item/previous, obj/item/current)
	SIGNAL_HANDLER
	if(slot != ORGAN_SLOT_POWER_CELL || current?.type != /obj/item/stock_parts/cell/hyper)
		return
	UnregisterSignal(body, COMSIG_CARBON_SOCKET_CHANGED)
	issued = current
	issued.forceMove(run_loc_floor_top_right)
	var/datum/component/organ_socket/target = recipient.get_organ_socket(slot)
	target.install(issued, replace_stock = TRUE)

/datum/unit_test/species_organ_modifications/paid_cell/early_transfer/Run()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	recipient = allocate_ipc_body()
	var/datum/preferences/prefs = allocate_ipc_preferences(list("backup_power" = TRUE), list(ORGAN_SLOT_POWER_CELL = "bluespace"))
	TEST_ASSERT(prefs.organ_modification_balance() == 2 && prefs.apply_prefs_body_mods(body), "Не удалось выдать батарею и резерв до перехвата.")
	var/obj/item/organ/eyes = body.getorganslot(ORGAN_SLOT_EYES)
	var/obj/item/stock_parts/cell/previous = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	previous.use(137)
	var/charge = previous.charge
	prefs.organ_mods = list(ORGAN_SLOT_POWER_CELL = "hyper", ORGAN_SLOT_EYES = "light_filter")
	RegisterSignal(body, COMSIG_CARBON_SOCKET_CHANGED, PROC_REF(take_cell))
	var/complete = prefs.apply_prefs_body_mods(body)
	UnregisterSignal(body, COMSIG_CARBON_SOCKET_CHANGED)
	if(!QDELETED(issued) && issued.loc != recipient)
		allocated += issued
	TEST_ASSERT(!complete && !QDELETED(issued) && issued.loc == recipient && recipient.get_anatomy_item(ORGAN_SLOT_POWER_CELL) == issued, "Получатель не сохранил перехваченную ячейку.")
	TEST_ASSERT(!QDELETED(previous) && previous.charge == charge && body.get_anatomy_item(ORGAN_SLOT_POWER_CELL) == previous, "Разъём не вернул исходную батарею с прежним зарядом.")
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_EYES) == eyes && !eyes.organ_modification, "После передачи батареи выданы семь очков улучшений при бюджете шесть.")
	issued = null
	recipient = null

// При замене платной ячейки унесённый экземпляр не освобождает очки на новый.
/datum/unit_test/species_organ_modifications/paid_cell/proc/keep_original(mob/living/carbon/body, slot, obj/item/previous, obj/item/current)
	SIGNAL_HANDLER
	if(slot == ORGAN_SLOT_POWER_CELL && current?.type == /obj/item/stock_parts/cell/hyper && previous?.type == /obj/item/stock_parts/cell/bluespace)
		previous.forceMove(run_loc_floor_top_right)

/datum/unit_test/species_organ_modifications/paid_cell/Run()
	for(var/claimed in list(FALSE, TRUE))
		var/mob/living/carbon/human/body = allocate_ipc_body()
		var/datum/preferences/prefs = allocate_ipc_preferences(list("backup_power" = TRUE, "power_saving" = TRUE), list(ORGAN_SLOT_POWER_CELL = "bluespace"))
		TEST_ASSERT(prefs.apply_prefs_body_mods(body) && prefs.organ_modification_balance() == 0, "Не удалось выдать платную батарею и два модуля.")
		var/obj/item/stock_parts/cell/previous = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
		previous.use(137)
		var/charge = previous.charge
		prefs.organ_mods[ORGAN_SLOT_POWER_CELL] = "hyper"
		if(claimed)
			RegisterSignal(body, COMSIG_CARBON_SOCKET_CHANGED, PROC_REF(keep_original))
		var/complete = prefs.apply_prefs_body_mods(body)
		if(claimed)
			UnregisterSignal(body, COMSIG_CARBON_SOCKET_CHANGED)
			allocated += previous
		var/obj/item/stock_parts/cell/current = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
		TEST_ASSERT(body.getorganslot(ORGAN_SLOT_BACKUP_POWER) && body.getorganslot(ORGAN_SLOT_POWER_SAVING), "При замене батареи пропал оплаченный модуль.")
		if(claimed)
			TEST_ASSERT(!QDELETED(previous) && previous.loc == run_loc_floor_top_right && previous.charge == charge, "Редактор отобрал исходную батарею или изменил её заряд.")
			TEST_ASSERT(!complete && current?.type == /obj/item/stock_parts/cell/super, "При унесённой исходной батарее не отменена неоплаченная замена.")
		else
			TEST_ASSERT(complete && QDELETED(previous) && current?.type == /obj/item/stock_parts/cell/hyper, "Оплаченная замена батареи не состоялась.")

// Во время последней проверки разъёма даже уже отсоединённый предмет может сменить владельца.
/datum/unit_test/species_organ_modifications/paid_cell/cancellation
	var/obj/item/stock_parts/cell/intercepted

/datum/unit_test/species_organ_modifications/paid_cell/cancellation/keep_original(mob/living/carbon/body, slot, obj/item/previous, obj/item/current)
	. = ..()
	if(slot == ORGAN_SLOT_POWER_CELL && !current && previous?.type == /obj/item/stock_parts/cell/hyper)
		RegisterSignal(previous, COMSIG_ITEM_CHECK_SOCKET, PROC_REF(take_issued))

/datum/unit_test/species_organ_modifications/paid_cell/cancellation/proc/take_issued(obj/item/stock_parts/cell/candidate)
	SIGNAL_HANDLER
	UnregisterSignal(candidate, COMSIG_ITEM_CHECK_SOCKET)
	intercepted = candidate
	candidate.forceMove(run_loc_floor_top_right)
	return NONE

/datum/unit_test/species_organ_modifications/paid_cell/cancellation/Run()
	. = ..()
	if(!QDELETED(intercepted))
		allocated += intercepted
	TEST_ASSERT(!QDELETED(intercepted) && intercepted.loc == run_loc_floor_top_right, "Отмена выдачи удалила ячейку после её перемещения из тела.")
	intercepted = null

// Проверяющий обработчик может унести ячейку уже после переноса внутрь тела.
/datum/unit_test/species_organ_modifications/paid_cell/interrupted_install/proc/check_candidate(mob/living/carbon/body, slot, obj/item/candidate, obj/item/previous)
	SIGNAL_HANDLER
	if(slot == ORGAN_SLOT_POWER_CELL && candidate.loc == body && candidate.type == /obj/item/stock_parts/cell/hyper)
		UnregisterSignal(body, COMSIG_CARBON_CHECK_SOCKET)
		RegisterSignal(candidate, COMSIG_ITEM_CHECK_SOCKET, PROC_REF(take_candidate))

/datum/unit_test/species_organ_modifications/paid_cell/interrupted_install/proc/take_candidate(obj/item/candidate)
	SIGNAL_HANDLER
	UnregisterSignal(candidate, COMSIG_ITEM_CHECK_SOCKET)
	candidate.forceMove(run_loc_floor_top_right)
	return NONE

/datum/unit_test/species_organ_modifications/paid_cell/interrupted_install/Run()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	var/datum/component/organ_socket/cell_socket = body.get_organ_socket(ORGAN_SLOT_POWER_CELL)
	var/obj/item/stock_parts/cell/previous = cell_socket.item
	previous.use(137)
	var/charge = previous.charge
	var/obj/item/stock_parts/cell/candidate = allocate(/obj/item/stock_parts/cell/hyper, run_loc_floor_bottom_left)
	RegisterSignal(body, COMSIG_CARBON_CHECK_SOCKET, PROC_REF(check_candidate))
	var/installed = cell_socket.install(candidate, stock = TRUE, replace_stock = TRUE)
	UnregisterSignal(body, COMSIG_CARBON_CHECK_SOCKET)
	UnregisterSignal(candidate, COMSIG_ITEM_CHECK_SOCKET)
	if(!QDELETED(previous) && previous.loc != body)
		allocated += previous
	TEST_ASSERT(!installed && candidate.loc == run_loc_floor_top_right, "При прерванной проверке ячейку забрали у нового владельца или засчитали установленной.")
	TEST_ASSERT(!QDELETED(previous) && cell_socket.item == previous && previous.loc == body && previous.charge == charge, "Разъём потерял прежнюю ячейку или сохранил ссылку на унесённую при проверке.")

// Удаление прежней батареи происходит после сигнала успешной установки новой.
/datum/unit_test/species_organ_modifications/paid_cell/substitution
	var/datum/component/organ_socket/cell_socket
	var/obj/item/stock_parts/cell/issued
	var/obj/item/stock_parts/cell/other

/datum/unit_test/species_organ_modifications/paid_cell/substitution/proc/exchange(obj/item/stock_parts/cell/previous)
	SIGNAL_HANDLER
	issued = cell_socket.item
	issued?.forceMove(run_loc_floor_top_right)
	cell_socket.install(other, stock = TRUE)

/datum/unit_test/species_organ_modifications/paid_cell/substitution/Run()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	cell_socket = body.get_organ_socket(ORGAN_SLOT_POWER_CELL)
	other = allocate(/obj/item/stock_parts/cell/hyper, run_loc_floor_bottom_left)
	other.use(200)
	var/charge = other.charge
	var/datum/preferences/prefs = allocate_ipc_preferences(organs = list(ORGAN_SLOT_POWER_CELL = "hyper"))
	RegisterSignal(cell_socket.item, COMSIG_PARENT_QDELETING, PROC_REF(exchange))
	var/complete = prefs.apply_prefs_body_mods(body)
	if(!QDELETED(issued))
		allocated += issued
	TEST_ASSERT(issued?.loc == run_loc_floor_top_right && cell_socket.item == other && other.charge == charge, "Подмена затронула чужую ячейку, её заряд или уже выданную батарею.")
	TEST_ASSERT(!complete, "Подменённый во время удаления экземпляр зачтён как выданный редактором.")
	cell_socket = null
	issued = null
	other = null

// Прежние покупки сохраняются, даже если после потери батареи их стоимость превышает обычный бюджет.
/datum/unit_test/species_organ_modifications/late_cell_loss/over_budget/Run()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	var/datum/preferences/prefs = allocate_ipc_preferences(list("backup_power" = TRUE, "power_saving" = TRUE), list(ORGAN_SLOT_POWER_CELL = "high_plus", ORGAN_SLOT_EYES = "light_filter", ORGAN_SLOT_EARS = "protected_hearing"))
	TEST_ASSERT(prefs.apply_prefs_body_mods(body) && prefs.organ_modification_balance() == 0, "Не удалось израсходовать исходные семь очков.")
	var/obj/item/organ/original = body.getorganslot(ORGAN_SLOT_LIVER)
	prefs.organ_mods[ORGAN_SLOT_POWER_CELL] = "high"
	prefs.organ_mods[ORGAN_SLOT_LIVER] = "reinforced"
	trigger_slot = ORGAN_SLOT_LIVER
	TEST_ASSERT(prefs.organ_modification_balance() == 0 && !apply_with_cell_loss(body, prefs) && claimed?.loc == run_loc_floor_top_right, "Потеря скидки не прервала выдачу восьмого очка.")
	var/obj/item/organ/eyes = body.getorganslot(ORGAN_SLOT_EYES)
	var/obj/item/organ/ears = body.getorganslot(ORGAN_SLOT_EARS)
	TEST_ASSERT(eyes?.organ_modification && ears?.organ_modification && body.getorganslot(ORGAN_SLOT_BACKUP_POWER) && body.getorganslot(ORGAN_SLOT_POWER_SAVING), "Отмена затронула прежние покупки.")
	TEST_ASSERT(original.installed_in(body) && QDELETED(last_module), "Прежний комплект оплатил улучшение печени после потери скидки.")
	claimed = null
	last_module = null

// Разницу в цене подтверждённой замены можно потратить и после утраты скидки.
/datum/unit_test/species_organ_modifications/late_cell_loss/savings/Run()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	var/datum/preferences/prefs = allocate_ipc_preferences(list("backup_power" = TRUE, "power_saving" = TRUE), list(ORGAN_SLOT_LUNGS = "intensive_cooling"))
	TEST_ASSERT(prefs.apply_prefs_body_mods(body) && prefs.organ_modification_balance() == 0, "Не удалось выдать первый контур охлаждения.")
	var/obj/item/organ/original = body.getorganslot(ORGAN_SLOT_LIVER)
	prefs.organ_mods = list(ORGAN_SLOT_POWER_CELL = "high_plus", ORGAN_SLOT_LUNGS = "economical_cooling", ORGAN_SLOT_EARS = "protected_hearing", ORGAN_SLOT_LIVER = "reinforced")
	trigger_slot = ORGAN_SLOT_LIVER
	TEST_ASSERT(prefs.organ_modification_balance() == 0 && !apply_with_cell_loss(body, prefs) && claimed?.loc == run_loc_floor_top_right, "Не удалось снять батарею при установке печени.")
	var/obj/item/organ/cooling = body.getorganslot(ORGAN_SLOT_LUNGS)
	var/obj/item/organ/ears = body.getorganslot(ORGAN_SLOT_EARS)
	TEST_ASSERT(original.installed_in(body) && QDELETED(last_module), "Отмена не вернула прежнюю печень.")
	TEST_ASSERT(cooling?.organ_modification == /datum/organ_modification/cooling/economical && ears?.organ_modification, "Потеря скидки отменила доступную за счёт замены защиту слуха.")
	claimed = null
	last_module = null

// Резерв перешёл к получателю ещё внутри Insert(). Его цена сохраняется при утрате скидки.
/datum/unit_test/species_organ_modifications/late_cell_loss/early_transfer
	var/mob/living/carbon/human/recipient
	var/obj/item/organ/transferred

/datum/unit_test/species_organ_modifications/late_cell_loss/early_transfer/take_cell(mob/living/carbon/body, obj/item/organ/organ)
	. = ..()
	if(organ.slot == ORGAN_SLOT_BACKUP_POWER && !transferred)
		transferred = organ
		organ.Remove(TRUE)
		organ.Insert(recipient)

/datum/unit_test/species_organ_modifications/late_cell_loss/early_transfer/Run()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	recipient = allocate_ipc_body()
	var/complete = apply_with_cell_loss(body, four_modules())
	if(!QDELETED(transferred) && !transferred.owner)
		allocated += transferred
	TEST_ASSERT(!complete && transferred?.installed_in(recipient) && !body.getorganslot(ORGAN_SLOT_BACKUP_POWER), "При перехвате резерва редактор потерял орган или вернул его в исходное тело.")
	TEST_ASSERT(claimed?.loc == run_loc_floor_top_right && !body.get_anatomy_item(ORGAN_SLOT_POWER_CELL), "Не удалось снять ячейку при установке последнего модуля.")
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_POWER_SAVING) && body.getorganslot(ORGAN_SLOT_COOLANT_GENERATOR), "Перехват резерва отменил независимо оплаченные модули.")
	TEST_ASSERT(QDELETED(last_module) && !body.getorganslot(ORGAN_SLOT_BIOGENERATOR), "Перехваченный в момент установки резерв не занял очки после потери скидки.")
	claimed = null
	last_module = null
	transferred = null
	recipient = null

// Отмена удаления старого контура оставляет за ним прежнюю цену.
/datum/unit_test/species_organ_modifications/late_cell_loss/cancelled_refund/proc/save_original(obj/item/organ/previous)
	SIGNAL_HANDLER
	UnregisterSignal(previous, COMSIG_PARENT_PREQDELETED)
	previous.forceMove(run_loc_floor_top_right)
	return TRUE

/datum/unit_test/species_organ_modifications/late_cell_loss/cancelled_refund/Run()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	var/datum/preferences/prefs = allocate_ipc_preferences(list("backup_power" = TRUE, "power_saving" = TRUE), list(ORGAN_SLOT_LUNGS = "intensive_cooling"))
	TEST_ASSERT(prefs.apply_prefs_body_mods(body) && prefs.organ_modification_balance() == 0, "Не удалось занять бюджет до замены контура.")
	var/obj/item/organ/previous = body.getorganslot(ORGAN_SLOT_LUNGS)
	previous.setOrganDamage(7)
	var/obj/item/organ/ears = body.getorganslot(ORGAN_SLOT_EARS)
	var/obj/item/organ/liver = body.getorganslot(ORGAN_SLOT_LIVER)
	prefs.organ_mods = list(ORGAN_SLOT_POWER_CELL = "high_plus", ORGAN_SLOT_LUNGS = "economical_cooling", ORGAN_SLOT_EARS = "protected_hearing", ORGAN_SLOT_LIVER = "reinforced")
	trigger_slot = ORGAN_SLOT_LIVER
	RegisterSignal(previous, COMSIG_PARENT_PREQDELETED, PROC_REF(save_original))
	var/complete = apply_with_cell_loss(body, prefs)
	if(!QDELETED(previous))
		UnregisterSignal(previous, COMSIG_PARENT_PREQDELETED)
		if(!previous.owner)
			allocated += previous
	TEST_ASSERT(!complete && claimed?.loc == run_loc_floor_top_right && previous?.loc == run_loc_floor_top_right && previous.damage == 7, "Сценарий не сохранил старый контур при отзыве скидки.")
	TEST_ASSERT(ears.installed_in(body) && liver.installed_in(body) && QDELETED(last_module), "Несостоявшийся возврат очков оплатил дополнительные органы или заменил исходные.")
	var/obj/item/organ/cooling = body.getorganslot(ORGAN_SLOT_LUNGS)
	TEST_ASSERT(cooling?.installed_in(body) && !cooling.organ_modification && cooling.damage == 7, "После отмены удаления прежнего контура не восстановлено штатное охлаждение с исходным уроном.")
	claimed = null
	last_module = null

// До своего шага зарезервированную деталь может получить другое тело.
/datum/unit_test/species_organ_modifications/late_cell_loss/transferred_grant
	var/mob/living/carbon/human/recipient
	var/obj/item/organ/reserved

/datum/unit_test/species_organ_modifications/late_cell_loss/transferred_grant/take_cell(mob/living/carbon/body, obj/item/organ/organ)
	if(organ.slot != trigger_slot)
		return
	if(trigger_slot == ORGAN_SLOT_BIOGENERATOR)
		. = ..()
	reserved.Remove(TRUE)
	reserved.Insert(recipient)

/datum/unit_test/species_organ_modifications/late_cell_loss/transferred_grant/Run()
	for(var/loses_cell in list(TRUE, FALSE))
		var/mob/living/carbon/human/body = allocate_ipc_body()
		recipient = allocate_ipc_body()
		var/datum/preferences/first = allocate_ipc_preferences()
		first.implant_mods[loses_cell ? "backup_power" : "biogenerator"] = TRUE
		TEST_ASSERT(first.apply_prefs_body_mods(body), "Не удалось установить модуль перед повторной выдачей.")
		var/slot = loses_cell ? ORGAN_SLOT_BACKUP_POWER : ORGAN_SLOT_BIOGENERATOR
		reserved = body.getorganslot(slot)
		trigger_slot = loses_cell ? ORGAN_SLOT_BIOGENERATOR : ORGAN_SLOT_BACKUP_POWER
		var/complete = apply_with_cell_loss(body, four_modules())
		TEST_ASSERT(reserved.installed_in(recipient) && !complete && !body.getorganslot(slot), "Живой пересаженный [slot] был присвоен или выдан второй раз за те же очки.")
		if(loses_cell)
			TEST_ASSERT(!QDELETED(claimed) && !body.get_anatomy_item(ORGAN_SLOT_POWER_CELL) && QDELETED(last_module) && !body.getorganslot(ORGAN_SLOT_BIOGENERATOR), "Смена владельца прежнего модуля освободила очки при утрате скидки.")
		else
			TEST_ASSERT(body.get_anatomy_item(ORGAN_SLOT_POWER_CELL) && body.getorganslot(ORGAN_SLOT_COOLANT_GENERATOR), "Потеря прежней детали заблокировала независимые оплаченные части.")
		claimed = null
		last_module = null
		reserved = null
		recipient = null

// Проверяем адреса фактической анатомии при нескольких последовательных выдачах.
/datum/unit_test/species_organ_modifications/combined_placements/Run()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	var/datum/preferences/prefs = allocate_ipc_preferences(list("backup_power" = TRUE, "power_saving" = TRUE, "coolant_generator" = TRUE))
	prefs.organ_placements = list(ORGAN_SLOT_BACKUP_POWER = BODY_ZONE_R_ARM, ORGAN_SLOT_POWER_SAVING = BODY_ZONE_L_LEG)
	TEST_ASSERT(prefs.apply_prefs_body_mods(body), "Не удалось перенести два разных модуля.")
	var/obj/item/organ/backup = body.getorganslot(ORGAN_SLOT_BACKUP_POWER)
	var/obj/item/organ/saver = body.getorganslot(ORGAN_SLOT_POWER_SAVING)
	var/obj/item/organ/generator = body.getorganslot(ORGAN_SLOT_COOLANT_GENERATOR)
	prefs.organ_placements = list(ORGAN_SLOT_COOLANT_GENERATOR = BODY_ZONE_PRECISE_GROIN)
	TEST_ASSERT(!prefs.apply_prefs_body_mods(body) && generator.zone == BODY_ZONE_CHEST, "Повторная выдача разрешила третий перенос.")
	prefs.organ_placements = list(ORGAN_SLOT_POWER_SAVING = BODY_ZONE_R_ARM)
	TEST_ASSERT(!prefs.apply_prefs_body_mods(body) && saver.zone == BODY_ZONE_L_LEG && backup.zone == BODY_ZONE_R_ARM, "В одну область установлены два перенесённых модуля.")
	prefs.organ_placements = list(ORGAN_SLOT_POWER_SAVING = BODY_ZONE_L_ARM)
	TEST_ASSERT(prefs.apply_prefs_body_mods(body) && saver.zone == BODY_ZONE_L_ARM && backup.zone == BODY_ZONE_R_ARM, "Смена места уже перенесённого модуля ошибочно засчитана третьим переносом.")
	prefs.organ_placements = list(ORGAN_SLOT_BACKUP_POWER = BODY_ZONE_L_ARM, ORGAN_SLOT_POWER_SAVING = BODY_ZONE_R_ARM)
	TEST_ASSERT(prefs.apply_prefs_body_mods(body) && saver.zone == BODY_ZONE_R_ARM && backup.zone == BODY_ZONE_L_ARM, "Перестановка между двумя занятыми адресами отклонена.")
	qdel(backup)
	prefs.implant_mods -= "backup_power"
	prefs.organ_placements = list(ORGAN_SLOT_COOLANT_GENERATOR = BODY_ZONE_PRECISE_GROIN)
	TEST_ASSERT(!prefs.apply_prefs_body_mods(body) && generator.zone == BODY_ZONE_CHEST && body.dna.species.resolve_organ_zone(ORGAN_SLOT_BACKUP_POWER) == BODY_ZONE_L_ARM, "Пустой разъём потерял индивидуальный адрес или не учтён в лимите.")

// Съёмный модуль и собственный орган вида делят один лимит индивидуальных мест.
/datum/unit_test/species_organ_modifications/combined_placements/native/Run()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	var/datum/preferences/prefs = allocate_ipc_preferences(list("backup_power" = TRUE, "power_saving" = TRUE))
	prefs.organ_placements = list(ORGAN_SLOT_LIVER = BODY_ZONE_PRECISE_GROIN, ORGAN_SLOT_BACKUP_POWER = BODY_ZONE_R_ARM)
	TEST_ASSERT(prefs.apply_prefs_body_mods(body), "Не удалось перенести печень и резерв.")
	var/obj/item/organ/saver = body.getorganslot(ORGAN_SLOT_POWER_SAVING)
	var/obj/item/organ/liver = body.getorganslot(ORGAN_SLOT_LIVER)
	prefs.organ_placements = list(ORGAN_SLOT_POWER_SAVING = BODY_ZONE_L_ARM)
	TEST_ASSERT(!prefs.apply_prefs_body_mods(body) && saver.zone == BODY_ZONE_CHEST && liver.zone == BODY_ZONE_PRECISE_GROIN, "Перенос штатного органа не вошёл в общий лимит.")

/datum/unit_test/species_organ_modifications/late_module_transfer
	var/mob/living/carbon/human/recipient
	var/obj/item/organ/accessory/power_module/backup/transferred

/datum/unit_test/species_organ_modifications/late_module_transfer/proc/move_first_module(mob/living/carbon/body, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(organ.slot != ORGAN_SLOT_COOLANT_GENERATOR)
		return
	transferred = body.getorganslot(ORGAN_SLOT_BACKUP_POWER)
	transferred?.Remove(TRUE)
	transferred?.Insert(recipient)

/datum/unit_test/species_organ_modifications/late_module_transfer/Run()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	recipient = allocate_ipc_body()
	var/datum/preferences/prefs = allocate_ipc_preferences(list("backup_power" = TRUE, "power_saving" = TRUE, "coolant_generator" = TRUE))
	RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(move_first_module))
	var/complete = prefs.apply_prefs_body_mods(body)
	UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
	if(!QDELETED(transferred) && !transferred.owner)
		allocated += transferred
	TEST_ASSERT(transferred?.installed_in(recipient) && transferred.organ_origin == ORGAN_ORIGIN_TRANSPLANT, "Редактор потерял резерв, пересаженный при выдаче последнего модуля.")
	TEST_ASSERT(!complete && !body.getorganslot(ORGAN_SLOT_BACKUP_POWER), "Выдача пропавшего первого модуля отмечена как успешная.")
	var/obj/item/organ/saving = body.getorganslot(ORGAN_SLOT_POWER_SAVING)
	var/obj/item/organ/generator = body.getorganslot(ORGAN_SLOT_COOLANT_GENERATOR)
	TEST_ASSERT(saving && generator, "Пересадка одного модуля отменила остальные.")
	TEST_ASSERT(prefs.apply_prefs_body_mods(body) && body.getorganslot(ORGAN_SLOT_BACKUP_POWER) && transferred.installed_in(recipient), "Повторная выдача не вернула резерв исходному телу или забрала чужой.")
	TEST_ASSERT(saving.installed_in(body) && generator.installed_in(body), "Повторная выдача заменила уже установленные детали.")
	recipient = null
	transferred = null

/datum/unit_test/species_organ_modifications/missing_placement/proc/drop_arm(mob/living/carbon/body, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(organ.slot != ORGAN_SLOT_POWER_SAVING)
		return
	var/obj/item/bodypart/arm = body.get_bodypart(BODY_ZONE_R_ARM)
	arm?.drop_limb()

/datum/unit_test/species_organ_modifications/missing_placement/Run()
	var/mob/living/carbon/human/body = allocate_ipc_body()
	var/datum/preferences/prefs = allocate_ipc_preferences(list("backup_power" = TRUE, "power_saving" = TRUE))
	prefs.organ_placements = list(ORGAN_SLOT_BACKUP_POWER = BODY_ZONE_R_ARM)
	var/obj/item/bodypart/arm = body.get_bodypart(BODY_ZONE_R_ARM)
	RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(drop_arm))
	var/complete = prefs.apply_prefs_body_mods(body)
	UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
	TEST_ASSERT(!QDELETED(arm) && !arm.owner && !body.get_bodypart(BODY_ZONE_R_ARM), "Обработчик не отделил выбранную руку.")
	TEST_ASSERT(!complete && prefs.organ_placements[ORGAN_SLOT_BACKUP_POWER] == BODY_ZONE_R_ARM, "Перенос на отсутствующую руку отмечен как успешный или выбор сброшен.")
	var/obj/item/organ/accessory/power_module/backup/backup = body.getorganslot(ORGAN_SLOT_BACKUP_POWER)
	TEST_ASSERT(!backup || backup.zone != BODY_ZONE_R_ARM, "Оставшийся в теле резерв привязан к отсутствующей руке.")
	TEST_ASSERT(arm.attach_limb(body) && prefs.apply_prefs_body_mods(body), "После возврата руки редактор не завершил перенос.")
	var/obj/item/organ/accessory/power_module/backup/installed = body.getorganslot(ORGAN_SLOT_BACKUP_POWER)
	TEST_ASSERT(installed?.accessible_from_limb(arm, BODY_ZONE_R_ARM) && (!backup || backup == installed), "Повторный перенос потерял резерв или заменил уже установленный экземпляр.")

/datum/unit_test/species_organ_modifications/physical_state/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	recipient.set_species(/datum/species/ipc)
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/ipc)
	prefs.organ_mods = list(ORGAN_SLOT_LUNGS = "economical_cooling")
	prefs.apply_prefs_body_mods(body)
	var/obj/item/organ/lungs/ipc/cooling = body.getorganslot(ORGAN_SLOT_LUNGS)
	var/drain = cooling.cooling_coolant_drain
	var/rate = cooling.cooling_rate
	TEST_ASSERT(drain < initial(cooling.cooling_coolant_drain) && rate < 1, "Экономия охлаждения не оплачена снижением скорости.")
	cooling.Remove(TRUE)
	TEST_ASSERT(cooling.Insert(recipient), "Не пересаживается физический вариант системы охлаждения.")
	recipient.set_species(/datum/species/ipc)
	TEST_ASSERT_EQUAL(recipient.getorganslot(ORGAN_SLOT_LUNGS), cooling, "Совместимая смена вида уничтожила пересаженный вариант.")
	cooling.fully_heal_organ(TRUE)
	TEST_ASSERT(cooling.cooling_coolant_drain == drain && cooling.cooling_rate == rate, "Админское лечение сбросило настройку детали.")
	TEST_ASSERT(!cooling.apply_organ_modification(/datum/organ_modification/cooling/intensive), "Установленная деталь получила второй вариант.")

/datum/unit_test/species_organ_modifications/resource_conservation/Run()
	var/obj/item/organ/stomach/protean/refactory = allocate(/obj/item/organ/stomach/protean)
	var/material_before = refactory.metal
	TEST_ASSERT(refactory.apply_organ_modification(/datum/organ_modification/refactory/reserve), "Не применяется вместительный рефакторий.")
	TEST_ASSERT_EQUAL(refactory.metal, material_before, "Расширение ёмкости создало материал.")
	TEST_ASSERT(refactory.metal_max > initial(refactory.metal_max), "Ёмкость рефактория не изменилась.")
	var/obj/item/organ/stomach/ethereal/battery = allocate(/obj/item/organ/stomach/ethereal)
	var/charge_before = battery.storage.amount
	var/capacity_before = battery.storage.capacity
	TEST_ASSERT(battery.apply_organ_modification(/datum/organ_modification/bioelectric/rapid), "Не применяется быстрозарядный биоаккумулятор.")
	TEST_ASSERT(battery.storage.amount == charge_before && battery.storage.capacity == capacity_before, "Настройка биоаккумулятора создала заряд или повысила предел перегрузки.")
	TEST_ASSERT(battery.charge_drain > initial(battery.charge_drain) && battery.charger_efficiency > 1, "Ускоренная зарядка не оплачена расходом.")
	var/obj/item/organ/brain/brain = allocate(/obj/item/organ/brain)
	TEST_ASSERT(!brain.apply_organ_modification(/datum/organ_modification/reinforced), "Каталог модифицирует носитель личности.")

/datum/unit_test/species_organ_modifications/spinneret/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/arachnid)
	body.set_nutrition(NUTRITION_LEVEL_FULL)
	var/obj/item/organ/spinneret/gland = body.getorganslot(ORGAN_SLOT_SPINNERET)
	TEST_ASSERT_NOTNULL(gland, "У арахнида нет физической паутинной железы.")
	var/datum/action/innate/spin_cocoon/cocoon = locate() in gland.weaving_actions
	TEST_ASSERT(arachnid_weaving_available(cocoon, body), "Исправная железа не подключена к телу.")
	cocoon.Activate()
	var/deadline = gland.next_cocoon_use
	TEST_ASSERT(!cocoon.web_ready && deadline > world.time, "Плетение обходит восстановление паутины.")
	gland.organ_flags |= ORGAN_FAILING
	TEST_ASSERT(!arachnid_weaving_available(cocoon, body), "Отказавшая железа продолжает плести.")
	gland.organ_flags &= ~ORGAN_FAILING
	gland.Remove(TRUE)
	TEST_ASSERT(QDELETED(cocoon) && !length(cocoon.active_timers) && !length(cocoon.signal_procs), "Извлечённая железа оставила действия, таймеры или выбор цели.")
	TEST_ASSERT(gland.Insert(recipient), "Железа не пересаживается в органическое тело.")
	cocoon = locate() in gland.weaving_actions
	TEST_ASSERT(arachnid_weaving_available(cocoon, recipient) && !cocoon.web_ready && gland.next_cocoon_use == deadline, "Пересадка потеряла функцию или обошла восстановление паутины.")
	TEST_ASSERT_NULL(locate(/datum/action/innate/spin_cocoon) in body.actions, "Старое тело сохранило способность железы.")

/datum/unit_test/species_organ_modifications/sonar/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/mammal/teshari)
	var/obj/item/organ/ears/ears = body.getorganslot(ORGAN_SLOT_EARS)
	ears.Remove(TRUE)
	body.sonar_ping()
	TEST_ASSERT_EQUAL(body.next_sonar_ping, 0, "Сонар сработал без органа слуха.")
	ears.Insert(body)
	ears.organ_flags |= ORGAN_FAILING
	body.sonar_ping()
	TEST_ASSERT_EQUAL(body.next_sonar_ping, 0, "Сонар сработал при отказе органа слуха.")

/datum/unit_test/species_organ_modifications/legacy_synthetic_budget/Run()
	var/list/legacy_modules = list(/datum/quirk/biogenerator::name, /datum/quirk/powersharing::name, "Эффективное Энергопотребление", "Генератор Хладагента")
	for(var/legacy_name in legacy_modules)
		var/datum/preferences/prefs = allocate_ipc_preferences(list("subdermal_armor" = TRUE))
		prefs.all_quirks = list(legacy_name)
		TEST_ASSERT_EQUAL(prefs.organ_modification_balance(), 0, "Исходный комплект должен занимать весь бюджет.")
		var/list/rejected = prefs.migrate_legacy_body_mods(current_version = 98)
		TEST_ASSERT_EQUAL(length(rejected), 1, "Отказ переноса «[legacy_name]» не объяснён игроку.")
		TEST_ASSERT(!length(prefs.all_quirks), "Отклонённый модуль остался активным бесплатным квирком.")
		TEST_ASSERT(prefs.implant_mods["subdermal_armor"] && length(prefs.implant_mods) == 1 && prefs.organ_modification_balance() == 0, "Миграция «[legacy_name]» вытеснила выбранную броню или превысила бюджет.")
		TEST_ASSERT_NULL(prefs.organ_mods[ORGAN_SLOT_LEFT_ARM_AUG], "Отказанный биогенератор изменил выбранный зарядный кабель.")

/datum/unit_test/species_organ_modifications/legacy_synthetic_presets/Run()
	var/datum/preferences/prefs = allocate_ipc_preferences(list("backup_power" = TRUE, "power_saving" = TRUE, "coolant_generator" = TRUE))
	prefs.all_quirks = list(/datum/quirk/powersharing::name)
	prefs.character_presets = list(
		"Free" = list("job_preferences" = list(), "all_quirks" = list(/datum/quirk/biogenerator::name, /datum/quirk/powersharing::name), "loadout" = list()),
		"Full" = list("job_preferences" = list(), "all_quirks" = list(/datum/quirk/biogenerator::name), "implant_mods" = list("subdermal_armor" = TRUE), "loadout" = list()),
	)
	var/list/notices = prefs.update_character(98)
	var/list/free = prefs.character_presets["Free"]
	var/list/full = prefs.character_presets["Full"]
	var/list/free_modules = free["implant_mods"]
	var/list/full_modules = full["implant_mods"]
	TEST_ASSERT_EQUAL(length(notices), 2, "Отказы слота и пресета не сообщены независимо.")
	TEST_ASSERT(prefs.organ_modification_balance() == 0 && !prefs.implant_mods["power_sharing"], "Перенос бесплатного квирка превратил комплект 6/6 в 7/6.")
	TEST_ASSERT(free_modules["biogenerator"] && free_modules["power_sharing"] && length(free_modules) == 2, "Свободный пресет получил ограничения или детали текущего слота.")
	TEST_ASSERT(full_modules["subdermal_armor"] && length(full_modules) == 1, "Миграция вытеснила ранее выбранные детали пресета.")
	var/list/free_organs = free["organ_mods"]
	var/list/full_organs = full["organ_mods"]
	TEST_ASSERT(free_organs[ORGAN_SLOT_LEFT_ARM_AUG] == "none" && !full_organs[ORGAN_SLOT_LEFT_ARM_AUG], "Настройка кабеля изменилась вне успешного переноса биогенератора.")
	free_modules -= "biogenerator"
	prefs.update_character(100)
	free = prefs.character_presets["Free"]
	free_modules = free["implant_mods"]
	TEST_ASSERT(!free_modules["biogenerator"], "Повторная загрузка вернула снятый модуль пресета.")

/datum/unit_test/species_organ_modifications/hidden_quirk_selection/Run()
	var/datum/preferences/prefs = allocate_ipc_preferences(list("subdermal_armor" = TRUE))
	prefs.all_quirks = list(/datum/quirk/biogenerator::name, /datum/quirk/powersharing::name, /datum/quirk/hungry::name)
	var/datum/character_setup/setup = allocate(/datum/character_setup, prefs)
	TEST_ASSERT_EQUAL(setup.quirk_lock_reason(/datum/quirk/powersharing::name, /datum/quirk/powersharing), prefs.character_quirk_lock_reason(/datum/quirk/powersharing::name, /datum/quirk/powersharing), "Редактор и загрузчик используют разные правила скрытого квирка.")
	setup.sanitize_quirks()
	TEST_ASSERT(length(prefs.all_quirks) == 1 && (/datum/quirk/hungry::name in prefs.all_quirks), "Проверка скрытых модулей повредила допустимую особенность.")
	var/mob/living/carbon/human/body = allocate_ipc_body()
	prefs.all_quirks = list(/datum/quirk/biogenerator::name, /datum/quirk/powersharing::name)
	SSquirks.AssignQuirks(body, null, FALSE, preferences_source = prefs)
	TEST_ASSERT(!length(prefs.all_quirks) && !length(body.roundstart_quirks), "Конечная выдача применила недоступный квирк из настроек.")
	body.add_quirk(/datum/quirk/powersharing, FALSE, FALSE)
	TEST_ASSERT_NOTNULL(locate(/datum/quirk/powersharing) in body.roundstart_quirks, "Защита пользовательского выбора запретила прямую ролевую выдачу.")

/datum/unit_test/species_organ_modifications/quirk_sanitization_balance/Run()
	var/datum/preferences/prefs = allocate_ipc_preferences(list("power_saving" = TRUE))
	prefs.body_weight = NAME_WEIGHT_NORMAL
	prefs.modified_limbs = list()
	prefs.all_quirks = list(/datum/quirk/freerunning::name, /datum/quirk/selfaware::name, /datum/quirk/hungry::name, /datum/quirk/powersharing::name, "Unknown negative quirk")
	TEST_ASSERT_EQUAL(prefs.quirk_balance(), 0, "Фикстура должна зависеть от очка отрицательного квирка.")
	prefs.sanitize_character_quirks()
	TEST_ASSERT(length(prefs.all_quirks) == 2 && (/datum/quirk/freerunning::name in prefs.all_quirks) && (/datum/quirk/selfaware::name in prefs.all_quirks), "Санация компенсировала удалённый отрицательный квирк изменением положительного выбора.")
	TEST_ASSERT(prefs.quirk_balance() < 0, "После исключения недоступного отрицательного квирка должен сохраниться дефицит для ручного исправления.")
