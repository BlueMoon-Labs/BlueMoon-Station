/datum/unit_test/species_organ_modifications
	abstract_type = /datum/unit_test/species_organ_modifications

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
	TEST_ASSERT_EQUAL(length(catalogue.groups), 13, "Потеряна группа или наследование создало лишние группы.")
	var/choice_count = 0
	for(var/slot in catalogue.groups)
		var/list/group = catalogue.groups[slot]
		var/list/seen = list()
		TEST_ASSERT_EQUAL(group["slot"], slot, "Группа попала в чужой слот.")
		for(var/list/option as anything in group["options"])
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
	TEST_ASSERT_EQUAL(length(GLOB.body_modifications.organs), 75, "Не собраны явные политики штатных органов.")
	var/groups_before = json_encode(GLOB.body_modifications.groups)
	var/organs_before = json_encode(GLOB.body_modifications.organs)
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	for(var/species_type in list(/datum/species/mammal/vox, /datum/species/lizard, /datum/species/human, /datum/species/ipc, /datum/species/skeleton))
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
