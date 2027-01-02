/datum/unit_test/species_anatomy
	abstract_type = /datum/unit_test/species_anatomy

/datum/unit_test/species_anatomy/layout_contract/Run()
	for(var/datum/species/species_type as anything in subtypesof(/datum/species))
		var/datum/species/form = allocate(species_type)
		TEST_ASSERT(islist(form.organ_layout), "У [species_type] отсутствует полная схема органов.")
		for(var/slot in form.organ_slots())
			var/datum/organ_slot/place = form.resolve_organ_socket(slot)
			var/datum/organ_socket/socket = place.socket
			TEST_ASSERT(istype(socket) && place.limb_id && (place.zone in BODY_ZONE_LIST_ALL || place.zone == "abstract"), "Сокет [species_type] в роли [slot] не имеет корректного физического адреса.")
			TEST_ASSERT(!socket.item_type || ispath(socket.item_type, /obj/item), "Штатный предмет [species_type] в роли [slot] не является путём предмета.")
			TEST_ASSERT(!socket.item_type || socket.accepts_type(socket.item_type), "Сокет [species_type] не принимает свой штатный предмет в роли [slot].")
			if(istype(socket, /datum/organ_socket/consciousness))
				TEST_ASSERT(slot == ORGAN_SLOT_BRAIN && !form.resolve_organ_type(slot), "Носитель сознания [species_type] конфликтует с органной ролью [slot].")

/datum/unit_test/species_anatomy/nested_layout/Run()
	var/datum/species/human/original = allocate(/datum/species/human)
	var/datum/species/human/copied = allocate(/datum/species/human)
	var/datum/species/human/prototype = GLOB.species_datums[SPECIES_HUMAN]
	var/datum/organ_slot/mouth = original.resolve_organ_socket(ORGAN_SLOT_TONGUE)
	var/datum/organ_slot/eyes = original.resolve_organ_socket(ORGAN_SLOT_EYES)
	TEST_ASSERT(mouth.limb_id == BODY_ZONE_HEAD && mouth.zone == BODY_ZONE_PRECISE_MOUTH, "Вложенный рот потерял принадлежность голове или точную зону доступа.")
	TEST_ASSERT(eyes.limb_id == BODY_ZONE_HEAD && eyes.zone == BODY_ZONE_PRECISE_EYES, "Вложенные глаза потеряли принадлежность голове или точную зону доступа.")
	copied.copy_properties_from(original)
	copied.set_organ_socket(ORGAN_SLOT_TONGUE, mouth.socket, BODY_ZONE_CHEST)
	TEST_ASSERT(copied.resolve_organ_socket(ORGAN_SLOT_TONGUE).limb_id == BODY_ZONE_CHEST && copied.resolve_organ_zone(ORGAN_SLOT_TONGUE) == BODY_ZONE_CHEST, "Изменение копии не перестроило физический адрес сокета.")
	TEST_ASSERT(original.resolve_organ_zone(ORGAN_SLOT_TONGUE) == BODY_ZONE_PRECISE_MOUTH && prototype.resolve_organ_zone(ORGAN_SLOT_TONGUE) == BODY_ZONE_PRECISE_MOUTH, "Изменение копии затронуло исходную схему или эталон вида.")
	copied.set_organ_socket(ORGAN_SLOT_TONGUE, null)
	TEST_ASSERT(!copied.resolve_organ_socket(ORGAN_SLOT_TONGUE) && copied.resolve_organ_socket(ORGAN_SLOT_EYES), "Удаление листа затронуло соседний сокет.")
	TEST_ASSERT(original.resolve_organ_socket(ORGAN_SLOT_TONGUE) == mouth, "Копия инвалидировала индекс исходного вида.")

/datum/unit_test/species_anatomy/vital_index/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/control = allocate(/mob/living/carbon/human)
	var/datum/species/form = body.dna.species
	var/list/original = form.organ_layout
	var/list/control_slots = control.dna.species.get_vital_organ_slots()
	var/list/slots = form.get_vital_organ_slots()
	TEST_ASSERT(slots[ORGAN_SLOT_BRAIN] == /obj/item/organ/brain && body.has_vital_organs(TRUE), "В индексе человека отсутствует тип обязательного мозга.")
	form.set_organ_socket(ORGAN_SLOT_BRAIN, new /datum/organ_socket/consciousness/posibrain)
	var/list/changed = form.get_vital_organ_slots()
	TEST_ASSERT(changed != slots && !(ORGAN_SLOT_BRAIN in changed) && !body.has_vital_organs(TRUE), "Смена схемы оставила прежний тип мозга или засчитала его вместо отсутствующего носителя.")
	form.organ_layout = original
	var/list/restored = form.get_vital_organ_slots()
	TEST_ASSERT(restored != changed && restored[ORGAN_SLOT_BRAIN] == /obj/item/organ/brain && body.has_vital_organs(TRUE), "Возврат корня схемы не пересобрал жизненно важные роли.")
	TEST_ASSERT(control.dna.species.get_vital_organ_slots() == control_slots && control_slots[ORGAN_SLOT_BRAIN] == /obj/item/organ/brain && control.has_vital_organs(TRUE), "Изменение схемы затронуло индекс второго тела.")

/datum/unit_test/species_anatomy/accepted_types/Run()
	var/list/allowed = list(/obj/item/mmi, /obj/item/test_memory_crystal)
	var/datum/organ_socket/consciousness/socket = allocate(/datum/organ_socket/consciousness, /obj/item/mmi/posibrain, FALSE, allowed)
	allowed.Cut()
	TEST_ASSERT(socket.accepts_type(/obj/item/mmi/posibrain) && socket.accepts_type(/obj/item/test_memory_crystal), "Список совместимости потерял семейство, его подтип или независимую копию списка.")
	TEST_ASSERT(!socket.accepts_type(/obj/item/pen) && !socket.accepts_type(/datum/species), "Список совместимости принял посторонний предмет или путь не предмета.")
	var/datum/organ_socket/consciousness/closed = allocate(/datum/organ_socket/consciousness, /obj/item/mmi/posibrain, FALSE, list())
	TEST_ASSERT(!closed.accepts_type(/obj/item/mmi/posibrain), "Пустой список разрешил штатный тип вопреки явному запрету.")
	var/datum/organ_socket/consciousness/default_socket = allocate(/datum/organ_socket/consciousness, /obj/item/mmi)
	TEST_ASSERT(default_socket.accepts_type(/obj/item/mmi/posibrain) && !default_socket.accepts_type(/obj/item/test_memory_crystal), "Неявная совместимость перестала следовать штатному типу.")

/datum/unit_test/species_anatomy/alternate_carrier/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/species/human/form = new
	form.set_organ_socket(ORGAN_SLOT_BRAIN, new /datum/organ_socket/consciousness/posibrain(accepted_types = list(/obj/item/mmi, /obj/item/test_memory_crystal)))
	body.set_species(form)
	var/obj/item/mmi/posibrain/stock = body.consciousness_carrier
	TEST_ASSERT(istype(stock), "Сокет с несколькими семействами не создал штатный позитронный мозг.")
	TEST_ASSERT(body.remove_consciousness_carrier(FALSE) == stock, "Штатный носитель не извлекается.")
	allocated += stock
	var/obj/item/pen/incompatible = allocate(/obj/item/pen)
	TEST_ASSERT(!body.install_consciousness_carrier(incompatible, FALSE) && !body.consciousness_carrier, "Несовместимый предмет занял место сознания.")
	var/obj/item/test_memory_crystal/crystal = allocate(/obj/item/test_memory_crystal)
	TEST_ASSERT(body.install_consciousness_carrier(crystal, FALSE) && crystal.connected, "Второе разрешённое семейство не подключилось через собственный жизненный цикл.")
	TEST_ASSERT(body.remove_consciousness_carrier(FALSE) == crystal && !crystal.connected, "Извлечение альтернативного носителя сохранило подключение.")
	TEST_ASSERT(body.install_consciousness_carrier(stock, FALSE) && body.consciousness_carrier == stock, "Разрешённый подтип ММИ не установился после альтернативного носителя.")

/datum/unit_test/species_anatomy/device_choice_compatibility/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences)
	prefs.pref_species = allocate(/datum/species/ipc)
	prefs.pref_species.set_organ_socket(ORGAN_SLOT_BRAIN, new /datum/organ_socket/consciousness/posibrain(accepted_types = list(/obj/item/mmi/posibrain)))
	TEST_ASSERT(!prefs.body_mod_organ_locked(ORGAN_SLOT_BRAIN) && prefs.body_mod_organ_option(ORGAN_SLOT_BRAIN, "positronic"), "Ограничение одним подтипом заблокировало совместимый выбор в редакторе.")
	TEST_ASSERT(!prefs.body_mod_organ_option(ORGAN_SLOT_BRAIN, "mmi"), "Редактор предложил ММИ за пределами списка совместимости.")
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/species/ipc/form = new
	form.copy_properties_from(prefs.pref_species)
	body.set_species(form)
	var/datum/player_panel/panel = allocate(/datum/player_panel, body)
	var/list/choices = panel.anatomy_device_options()[ORGAN_SLOT_BRAIN]
	TEST_ASSERT_EQUAL(length(choices), 1, "Админская панель не отфильтровала несовместимые носители.")
	TEST_ASSERT_EQUAL(choices[1]["path"], "/obj/item/mmi/posibrain", "Админская панель оставила несовместимый тип вместо позитронного мозга.")

/datum/unit_test/species_anatomy/relocated_item_socket/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/stock_parts/cell/battery = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	allocated += battery
	battery.charge = 123
	var/obj/item/bodypart/arm = body.get_bodypart(BODY_ZONE_R_ARM)
	allocated += arm
	arm.drop_limb()
	var/datum/species/ipc/form = new
	form.set_organ_socket(ORGAN_SLOT_POWER_CELL, form.resolve_organ_socket(ORGAN_SLOT_POWER_CELL).socket, BODY_ZONE_R_ARM)
	body.set_species(form)
	TEST_ASSERT(!body.get_anatomy_item(ORGAN_SLOT_POWER_CELL) && !QDELETED(battery) && battery.loc == get_turf(body) && battery.charge == 123, "Перенос сокета в отсутствующую руку оставил подключённую батарею, удалил её или изменил заряд.")
	TEST_ASSERT(arm.attach_limb(body) && body.get_organ_socket(ORGAN_SLOT_POWER_CELL).install(battery), "Батарея не устанавливается в перенесённый сокет после возврата руки.")
	TEST_ASSERT(body.get_anatomy_item(ORGAN_SLOT_POWER_CELL) == battery && battery.charge == 123, "Перенесённый сокет создал или зарядил другой экземпляр батареи.")

/datum/unit_test/species_anatomy/right_arm_cord/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/doctor = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	TEST_ASSERT(!body.dna.species.resolve_organ_socket(ORGAN_SLOT_RIGHT_ARM_AUG), "В штатной схеме неожиданно появился второй зарядник.")
	var/obj/item/organ/cyberimp/arm/power_cord/cord = body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG)
	TEST_ASSERT(istype(cord), "Тело не получило штатный левый зарядник.")
	allocated += cord
	cord.Remove(TRUE)
	cord.forceMove(get_turf(body))
	var/obj/item/screwdriver/tool = allocate(/obj/item/screwdriver)
	cord.screwdriver_act(doctor, tool)
	TEST_ASSERT(cord.slot == ORGAN_SLOT_RIGHT_ARM_AUG && cord.can_insert_into_zone(BODY_ZONE_R_ARM, body), "Отвёртка не перенастроила зарядник для правой руки.")
	cord.setOrganDamage(7)
	var/obj/item/bodypart/right = body.get_bodypart(BODY_ZONE_R_ARM)
	TEST_ASSERT(right.install_module(cord, LIMB_SOCKET_AUGMENT), "Правое физическое гнездо отказало из-за отсутствия зарядника в штатном дереве.")
	body.set_species(/datum/species/ipc)
	body.regenerate_organs()
	TEST_ASSERT(right.module_at(LIMB_SOCKET_AUGMENT) == cord && cord.owner == body && cord.damage == 7 && cord.zone == BODY_ZONE_R_ARM, "Смена вида переместила, заменила или вылечила правый зарядник.")
	TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), "Смена вида или лечение скопировали извлечённый штатный зарядник.")
	TEST_ASSERT(SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_CORD, "Правый зарядник не подключил функцию зарядки к телу.")

/datum/unit_test/species_anatomy/hearing_traits/Run()
	for(var/form in list(/datum/species/human, /datum/species/ipc, /datum/species/skeleton))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(form)
		TEST_ASSERT(body.can_hear(), "Штатная анатомия [form] не обеспечивает слух.")
		ADD_TRAIT(body, TRAIT_DEAF, src)
		TEST_ASSERT(!body.can_hear(), "[form] слышит после выдачи глухоты до первого Life органа.")
		ADD_TRAIT(body, TRAIT_DEAF, "independent_hearing_test")
		REMOVE_TRAIT(body, TRAIT_DEAF, src)
		TEST_ASSERT(!body.can_hear(), "[form] потерял глухоту другого источника.")
		REMOVE_TRAIT(body, TRAIT_DEAF, "independent_hearing_test")
		TEST_ASSERT(body.can_hear(), "[form] не восстановил слух сразу после снятия последнего источника глухоты.")
		var/obj/item/organ/ears/ears = body.getorganslot(ORGAN_SLOT_EARS)
		if(ears)
			ears.deaf = 2
			ADD_TRAIT(body, TRAIT_DEAF, src)
			REMOVE_TRAIT(body, TRAIT_DEAF, src)
			TEST_ASSERT(!body.can_hear() && ears.deaf == 2, "Снятие общей глухоты вылечило независимую временную глухоту [form].")
			ears.restoreEars()
			TEST_ASSERT(body.can_hear(), "Восстановление слухового органа [form] не вернуло слух.")
		else
			var/obj/item/organ/brain/bone_marrow/marrow = body.getorganslot(ORGAN_SLOT_BRAIN)
			TEST_ASSERT(istype(marrow) && body.can_hear(), "Слух через физический костный мозг утрачен.")

/datum/unit_test/species_anatomy/skeleton_senses/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/skeleton)
	var/obj/item/organ/brain/bone_marrow/marrow = body.getorganslot(ORGAN_SLOT_BRAIN)
	TEST_ASSERT(istype(marrow), "Скелет не получил физический костный мозг.")
	TEST_ASSERT_EQUAL(length(body.internal_organs), 1, "Скелет сохранил обычные внутренние органы.")
	TEST_ASSERT(!body.needs_heart() && !body.requires_heart_for_revival(), "Скелет требует отсутствующее сердце.")
	TEST_ASSERT(body.can_hear() && body.get_total_tint() < TINT_BLIND && body.could_speak_language(/datum/language/common), "Костный мозг не обеспечивает зрение, слух и речь.")
	TEST_ASSERT(body.get_eye_protection() < 1 && body.get_ear_protection() < 1, "Отсутствие отдельных глаз и ушей дало полную защиту от вспышек и звука.")
	var/list/speech = list()
	speech.len = SPEECH_LANGUAGE
	speech[SPEECH_MESSAGE] = "gdntke"
	speech[SPEECH_LANGUAGE] = /datum/language/common
	body.handle_tongueless_speech(body, speech)
	TEST_ASSERT_EQUAL(speech[SPEECH_MESSAGE], "gdntke", "Скелет говорит с искажением от отсутствующего языка.")
	ADD_TRAIT(body, TRAIT_DEAF, REF(src))
	TEST_ASSERT(!body.can_hear(), "Костный мозг обошёл глухоту.")
	REMOVE_TRAIT(body, TRAIT_DEAF, REF(src))
	TEST_ASSERT(body.soundbang_act() > 0 && !body.can_hear(), "Звуковой удар не оглушил восприятие костного мозга.")
	marrow.fully_heal_organ(TRUE)
	TEST_ASSERT(body.can_hear(), "Лечение костного мозга не сняло временную глухоту.")
	marrow.setOrganDamage(marrow.maxHealth)
	TEST_ASSERT(!body.has_vital_organs(TRUE) && !body.can_hear() && body.get_total_tint() >= TINT_BLIND && !body.could_speak_language(/datum/language/common), "Отказ костного мозга сохранил его функции.")

/datum/unit_test/species_anatomy/skeleton_identity/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/skeleton)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/organ/brain/bone_marrow/marrow = body.getorganslot(ORGAN_SLOT_BRAIN)
	marrow.Remove()
	allocated += marrow
	TEST_ASSERT(body.stat == DEAD && marrow.brainmob?.mind == person && !body.mind, "Извлечение костного мозга не сохранило физическую личность или не остановило тело.")
	TEST_ASSERT(!body.can_hear() && !(SEND_SIGNAL(body, COMSIG_CARBON_QUERY_SENSE, ORGAN_SLOT_EYES) & COMPONENT_SENSE_AVAILABLE), "После извлечения остались функции органа.")
	body.regenerate_organs()
	TEST_ASSERT_EQUAL(length(body.internal_organs), 0, "Обычное лечение создало костный мозг или обычные органы.")
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	recipient.set_species(/datum/species/skeleton/space)
	TEST_ASSERT(marrow.Insert(recipient), "Физический костный мозг не пересаживается в другое костное тело.")
	TEST_ASSERT(recipient.mind == person && person.current == recipient && !marrow.brainmob && recipient.getorganslot(ORGAN_SLOT_BRAIN) == marrow, "Пересадка костного мозга потеряла личность.")
	TEST_ASSERT(recipient.can_hear() && recipient.get_total_tint() < TINT_BLIND, "Пересадка не подключила функции органа к новому телу.")
	recipient.set_species(/datum/species/skeleton)
	TEST_ASSERT_EQUAL(recipient.getorganslot(ORGAN_SLOT_BRAIN), marrow, "Совместимая смена костного вида заменила физическую личность.")

/datum/unit_test/species_anatomy/skeleton_metabolism/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/skeleton)
	body.reagents.add_reagent(/datum/reagent/consumable/sugar, 10)
	var/before = body.reagents.get_reagent_amount(/datum/reagent/consumable/sugar)
	TEST_ASSERT(body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 2, 1), "Костный мозг не обрабатывает реагенты без печени.")
	var/after = body.reagents.get_reagent_amount(/datum/reagent/consumable/sugar)
	TEST_ASSERT(after > 0 && after < before, "Реагент без печени застрял навсегда или был удалён целиком.")
	var/obj/item/organ/liver/liver = allocate(/obj/item/organ/liver)
	TEST_ASSERT(liver.Insert(body), "Не удалось проверить сторонний трансплантат.")
	TEST_ASSERT(!body.dispatch_life_function(COMSIG_CARBON_METABOLISM, 2, 2), "Костный мозг удвоил метаболизм установленной печени.")
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/skeleton)
	var/list/anatomy = list()
	for(var/list/row as anything in prefs.build_anatomy_preview())
		anatomy[row["slot"]] = row
	TEST_ASSERT(anatomy[ORGAN_SLOT_BRAIN], "Редактор потерял костномозговой носитель.")
	for(var/slot in list(ORGAN_SLOT_EYES, ORGAN_SLOT_EARS, ORGAN_SLOT_TONGUE, ORGAN_SLOT_LIVER, ORGAN_SLOT_STOMACH))
		TEST_ASSERT(!anatomy[slot], "Редактор добавил скелету отсутствующий орган [slot].")
		TEST_ASSERT(prefs.body_mod_organ_locked(slot), "Редактор разрешил модифицировать отсутствующий у скелета орган [slot].")

/datum/unit_test/species_anatomy/synthetic_preview/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences, null)
	prefs.pref_species = allocate(/datum/species/ipc)
	var/list/anatomy = list()
	for(var/list/row as anything in prefs.build_anatomy_preview())
		anatomy[row["slot"]] = row
	TEST_ASSERT(anatomy[ORGAN_SLOT_BRAIN], "Редактор потерял съёмный носитель сознания вне списка органов.")
	TEST_ASSERT(anatomy[ORGAN_SLOT_POWER_CELL], "Редактор потерял аккумулятор в предметном разъёме.")
	var/list/stock = prefs.body_mod_organ_option(ORGAN_SLOT_POWER_CELL, "super")
	TEST_ASSERT_EQUAL(anatomy[ORGAN_SLOT_POWER_CELL]["name"], stock["label"], "Штатная батарея отличается от каталога или дважды показывает ёмкость.")
	prefs.pref_species = allocate(/datum/species/spectrebot)
	var/datum/character_setup/setup = allocate(/datum/character_setup, prefs)
	var/list/tab = setup.build_modifications_data()
	for(var/list/row as anything in tab["anatomy"])
		TEST_ASSERT(row["slot"] != ORGAN_SLOT_POWER_CELL, "Редактор принял совместимую с пустым разъёмом батарею за установленную.")
	var/stock_label
	for(var/list/group as anything in tab["organs"])
		if(group["slot"] == ORGAN_SLOT_POWER_CELL)
			for(var/list/option as anything in group["options"])
				if(option["id"] == group["selected"])
					stock_label = option["label"]
	TEST_ASSERT_EQUAL(stock_label, "Пустой разъём", "Штатный выбор пустого разъёма обещает готовую батарею.")
	prefs.organ_mods[ORGAN_SLOT_POWER_CELL] = "high"
	var/list/chosen = prefs.body_mod_organ_option(ORGAN_SLOT_POWER_CELL, "high")
	var/list/installed
	for(var/list/row as anything in prefs.build_anatomy_preview())
		if(row["slot"] == ORGAN_SLOT_POWER_CELL)
			installed = row
	TEST_ASSERT(installed?["modified"] && installed["name"] == chosen["label"], "Редактор не показал выбранную батарею в исходно пустом гнезде или повторил её ёмкость.")

/datum/unit_test/species_anatomy/battery_signals/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/stock_parts/cell/battery = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	TEST_ASSERT(istype(battery) && !isorgan(battery) && !body.getorganslot(ORGAN_SLOT_POWER_CELL), "Батарея перестала быть обычным предметом.")
	battery.charge = 321
	var/datum/power_report/report = new(body)
	TEST_ASSERT(report.device == battery && report.charge == 321, "Сигнал уровня заряда не видит установленную батарею.")
	qdel(report)
	SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, 10, FALSE, battery)
	TEST_ASSERT_EQUAL(battery.charge, 331, "Сигнал пополнения не зарядил аккумулятор.")
	SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, -5, FALSE, battery)
	TEST_ASSERT_EQUAL(battery.charge, 326, "Сигнал расхода не снял заряд аккумулятора.")
	var/datum/component/organ_socket/socket = body.get_organ_socket(ORGAN_SLOT_POWER_CELL)
	TEST_ASSERT(socket.disconnect() == battery, "Батарея не извлекается из разъёма.")
	allocated += battery
	battery.forceMove(get_turf(body))
	TEST_ASSERT(socket.install(battery) && battery.charge == 326, "Повторная установка изменила предмет или его заряд.")

/datum/unit_test/species_anatomy/vv_anatomy_sockets/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/datum/component/organ_socket/socket = body.get_organ_socket(ORGAN_SLOT_POWER_CELL)
	var/obj/item/stock_parts/cell/battery = socket.item
	var/list/options = body.anatomy_debug_options()
	var/found = FALSE
	for(var/label in options)
		if(options[label] == socket)
			found = findtext(label, ORGAN_SLOT_POWER_CELL) && findtext(label, battery.name)
	TEST_ASSERT(found, "VV не показывает батарейный разъём с установленной батареей.")
	TEST_ASSERT(socket.disconnect() == battery, "Не удалось освободить батарейный разъём.")
	allocated += battery
	options = body.anatomy_debug_options()
	found = FALSE
	for(var/label in options)
		if(options[label] == socket)
			found = findtext(label, ORGAN_SLOT_POWER_CELL) && findtext(label, "пустой разъём")
	TEST_ASSERT(found, "Пустой батарейный разъём исчез из VV.")

/datum/unit_test/species_anatomy/admin_device_heal/Run()
	for(var/form in list(/datum/species/ipc, /datum/species/android))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(form)
		body.mind_initialize()
		var/datum/mind/person = body.mind
		allocated += person
		var/datum/component/organ_socket/socket = body.get_organ_socket(ORGAN_SLOT_POWER_CELL)
		var/obj/item/stock_parts/cell/battery = allocate(/obj/item/stock_parts/cell/high)
		TEST_ASSERT(socket.install(battery, replace_stock = TRUE), "Не удалось установить донорскую батарею.")
		var/obj/item/mmi/posibrain/core = body.consciousness_carrier
		var/obj/item/organ/synthetic_radio/module = allocate(/obj/item/organ/synthetic_radio)
		TEST_ASSERT(module.Insert(body), "Не удалось пересадить радиомодуль.")
		var/obj/item/radio/internal/synthetic/radio = module.radio
		var/obj/item/encryptionkey/key = allocate(/obj/item/encryptionkey, body)
		radio.keyslots += key
		radio.recalculateChannels()
		battery.charge = 0
		battery.obj_integrity = 1
		module.setOrganDamage(module.maxHealth)
		radio.start_jamming()
		body.setOrganLoss(ORGAN_SLOT_BRAIN, BRAIN_DAMAGE_DEATH)
		body.fully_heal()
		TEST_ASSERT_EQUAL(battery.charge, 0, "Медицинское полное лечение зарядило батарею.")
		TEST_ASSERT(radio.is_jammed(), "Медицинское лечение сняло временные радиопомехи.")
		body.setOrganLoss(ORGAN_SLOT_BRAIN, BRAIN_DAMAGE_DEATH)
		module.setOrganDamage(module.maxHealth)
		module.organ_flags |= ORGAN_SYNTHETIC_EMP
		module.emp_damage = module.damage
		body.status_flags |= GODMODE
		TEST_ASSERT(body.revive(full_heal = TRUE, admin_revive = TRUE), "Админское оживление не восстановило шасси.")
		TEST_ASSERT(body.stat != DEAD && body.can_be_revived(), "После оживления шасси осталось неработоспособным.")
		TEST_ASSERT(body.get_anatomy_item(ORGAN_SLOT_POWER_CELL) == battery && battery.charge == battery.maxcharge && battery.obj_integrity == battery.max_integrity, "Админское восстановление не зарядило и не отремонтировало ту же батарею.")
		TEST_ASSERT(body.consciousness_carrier == core && core.obj_integrity == core.max_integrity, "Позитронный мозг заменён или остался повреждённым.")
		TEST_ASSERT(body.getorganslot(ORGAN_SLOT_SYNTH_RADIO) == module && !module.damage && !(module.organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP)) && !module.emp_damage, "Пересаженный радиомодуль не восстановлен на месте.")
		TEST_ASSERT(module.radio == radio && !radio.has_interference() && (key in radio.keyslots) && key.loc == body, "Остались радиопомехи либо потеряны радио и его ключи.")
		TEST_ASSERT(body.mind == person && person.current == body && !core.brainmob, "Восстановление перенесло или скопировало личность.")
		TEST_ASSERT(SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SUPPLIED, "После зарядки не обновилось питание тела.")
		var/obj/item/stock_parts/cell/spare = allocate(/obj/item/stock_parts/cell, body)
		spare.charge = 3
		battery.charge = 1
		body.fully_heal(admin_revive = TRUE)
		TEST_ASSERT(battery.charge == battery.maxcharge && spare.charge == 3, "Повторное восстановление пропустило установленную батарею или зарядило свободную.")
		TEST_ASSERT(socket.disconnect() == battery, "Батарея не извлекается после восстановления.")
		battery.forceMove(get_turf(body))
		battery.charge = 2
		body.fully_heal(admin_revive = TRUE)
		TEST_ASSERT_EQUAL(battery.charge, 2, "Снятая батарея получила лечение прежнего тела.")

/datum/unit_test/species_anatomy/admin_mmi_heal/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/datum/preferences/prefs = allocate(/datum/preferences)
	prefs.pref_species = allocate(/datum/species/ipc)
	prefs.organ_mods = list(ORGAN_SLOT_BRAIN = "mmi")
	prefs.apply_prefs_body_mods(body)
	var/obj/item/mmi/core = body.consciousness_carrier
	TEST_ASSERT(core?.brain && core.brainmob, "Не установлен ММИ с мозгом.")
	var/obj/item/organ/brain/brain = core.brain
	var/mob/living/brain/resident = core.brainmob
	core.obj_integrity = 1
	brain.setOrganDamage(brain.maxHealth)
	brain.brain_death = TRUE
	brain.organ_flags |= ORGAN_SYNTHETIC_EMP
	resident.emp_damage = 20
	resident.adjustOxyLoss(300)
	resident.death()
	body.status_flags |= GODMODE
	var/revived = body.revive(full_heal = TRUE, admin_revive = TRUE)
	TEST_ASSERT(revived, "Админское оживление не восстановило ММИ: body=[body.stat], core=[core.is_core_functional()], brain_damage=[brain.damage], brain_dead=[brain.brain_death], brain_flags=[brain.organ_flags], resident=[resident.stat], resident_health=[resident.health], resident_oxy=[resident.getOxyLoss()].")
	TEST_ASSERT(body.consciousness_carrier == core && core.brain == brain && core.brainmob == resident && core.loc == body, "Восстановление заменило или потеряло ММИ, мозг либо внутреннего моба.")
	TEST_ASSERT(!brain.damage && !brain.brain_death && !(brain.organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP)) && core.obj_integrity == core.max_integrity, "У ММИ остались повреждения или отказ органического мозга.")
	TEST_ASSERT(resident.stat != DEAD && !resident.emp_damage && resident.getOxyLoss() == 0 && core.is_core_functional(), "Внутренний моб мозга не восстановился.")
	TEST_ASSERT(person.current == body && body.mind == person && !resident.mind && !resident.key && brain.linked_body == body, "Восстановление изменило личность или нейроинтерфейс.")

/datum/unit_test/species_anatomy/admin_cell_emp_recovery/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/stock_parts/cell/battery = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	SEND_SIGNAL(body, COMSIG_CARBON_POWER_EMP, 1)
	TEST_ASSERT(battery.charge < battery.maxcharge, "ЭМИ не разрядило батарею для проверки восстановления.")
	body.fully_heal(admin_revive = TRUE)
	TEST_ASSERT_EQUAL(battery.charge, battery.maxcharge, "Админское восстановление не зарядило батарею после ЭМИ.")
	sleep(2 SECONDS)
	TEST_ASSERT_EQUAL(battery.charge, battery.maxcharge, "Отложенный разряд от старого ЭМИ пережил админское восстановление.")

/datum/unit_test/species_anatomy/admin_organic_heal/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/eyes/eyes = allocate(/obj/item/organ/eyes)
	TEST_ASSERT(eyes.Insert(body), "Не удалось пересадить глаза.")
	body.set_nutrition(0)
	eyes.setOrganDamage(eyes.maxHealth)
	body.adjustOxyLoss(300)
	body.death()
	TEST_ASSERT(body.revive(full_heal = TRUE, admin_revive = TRUE), "Админское оживление не восстановило органика.")
	TEST_ASSERT(body.stat != DEAD && body.nutrition >= NUTRITION_LEVEL_FED && body.getOxyLoss() == 0, "У органика остались голод или смертельный урон.")
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_EYES) == eyes && !eyes.damage && eyes.owner == body, "Пересаженные глаза потеряны или не вылечены.")

/datum/unit_test/species_anatomy/mind_transfer_deleting_source/proc/delete_source(datum/mind/person, mob/destination, mob/source)
	SIGNAL_HANDLER
	qdel(source)

/datum/unit_test/species_anatomy/mind_transfer_deleting_source/Run()
	for(var/allow_deletion in list(FALSE, TRUE))
		var/mob/living/carbon/human/source = allocate(/mob/living/carbon/human)
		var/mob/living/carbon/human/destination = allocate(/mob/living/carbon/human)
		source.mind_initialize()
		var/datum/mind/person = source.mind
		allocated += person
		RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(delete_source))
		person.transfer_to(destination, allow_deleting_source = allow_deletion)
		UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
		TEST_ASSERT(!destination.mind && person.current != destination, "Разрешение штатного восстановления пропустило удаление источника обработчиком переноса.")

/datum/unit_test/species_anatomy/organ_budget_choices/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences)
	prefs.pref_species = allocate(/datum/species/human)
	TEST_ASSERT(prefs.body_mod_organ_locked(ORGAN_SLOT_BRAIN), "Человеку предложен съёмный мозг шасси.")
	TEST_ASSERT(prefs.body_mod_organ_locked(ORGAN_SLOT_POWER_CELL), "Человеку предложен аккумулятор без разъёма.")
	prefs.pref_species = allocate(/datum/species/ipc)
	TEST_ASSERT(!prefs.body_mod_organ_locked(ORGAN_SLOT_BRAIN), "IPC не может выбрать тип мозга.")
	TEST_ASSERT(!prefs.body_mod_organ_locked(ORGAN_SLOT_POWER_CELL), "IPC не может выбрать батарею.")
	var/list/group = prefs.body_mod_organ_group(ORGAN_SLOT_POWER_CELL)
	for(var/list/option as anything in group["options"])
		var/obj/item/stock_parts/cell/cell_type = option["path"]
		if(cell_type)
			TEST_ASSERT(!initial(cell_type.self_recharge), "В редакторе доступна самозарядная батарея.")
	var/quirk_points = prefs.quirk_balance()
	prefs.organ_mods[ORGAN_SLOT_POWER_CELL] = "basic"
	TEST_ASSERT(prefs.organ_modification_balance() > ORGAN_MODIFICATION_BUDGET, "Слабая батарея не вернула очки органов.")
	TEST_ASSERT_EQUAL(prefs.quirk_balance(), quirk_points, "Выбор батареи изменил очки квирков.")
	prefs.organ_mods[ORGAN_SLOT_POWER_CELL] = "bluespace"
	TEST_ASSERT(prefs.organ_modification_balance() < ORGAN_MODIFICATION_BUDGET, "Блюспейс-батарея не расходует очки органов.")
	TEST_ASSERT_NULL(prefs.body_mod_organ_option(ORGAN_SLOT_POWER_CELL, "infinite"), "Неизвестный ID батареи принят сервером.")
	prefs.pref_species = allocate(/datum/species/human)
	TEST_ASSERT_NULL(prefs.body_mod_organ_option(ORGAN_SLOT_POWER_CELL, "bluespace"), "После смены расы остался доступен список батарей.")
	prefs.implant_mods = list("razor_claws" = TRUE)
	prefs.features["has_cock"] = TRUE
	var/list/preview = prefs.build_anatomy_preview()
	var/list/slots = list()
	for(var/list/row as anything in preview)
		TEST_ASSERT(!slots[row["slot"]], "Предпросмотр дублирует заменённый орган.")
		slots[row["slot"]] = row
	TEST_ASSERT(slots[ORGAN_SLOT_RIGHT_ARM_AUG] && slots[ORGAN_SLOT_LEFT_ARM_AUG], "Предпросмотр не показал обе пары когтей.")
	TEST_ASSERT(slots[ORGAN_SLOT_PENIS], "Предпросмотр потерял выбранный в редакторе орган.")

/datum/unit_test/species_anatomy/preference_devices/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/mmi/posibrain/stock = body.consciousness_carrier
	allocated += stock
	body.mind_initialize()
	allocated += body.mind
	var/datum/mind/person = body.mind
	var/datum/preferences/prefs = allocate(/datum/preferences)
	prefs.pref_species = allocate(/datum/species/ipc)
	prefs.organ_mods = list(ORGAN_SLOT_BRAIN = "mmi", ORGAN_SLOT_POWER_CELL = "high")
	prefs.apply_prefs_body_mods(body)
	var/obj/item/mmi/core = body.consciousness_carrier
	TEST_ASSERT(core?.type == /obj/item/mmi && core.brain && core.brainmob, "Редактор не установил ММИ с живым органическим мозгом.")
	TEST_ASSERT(QDELETED(stock), "Редактор оставил свободный штатный позитронный мозг после замены на ММИ.")
	allocated += core
	var/obj/item/organ/brain/organic_brain = core.brain
	var/mob/living/brain/resident = core.brainmob
	TEST_ASSERT(body.mind == person && person.current == body && !core.brainmob.mind, "Замена штатного ядра перенесла или скопировала личность.")
	var/obj/item/stock_parts/cell/battery = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	TEST_ASSERT(battery?.type == /obj/item/stock_parts/cell/high && battery.charge == battery.maxcharge, "Выбранная батарея не установлена полностью заряженной.")
	prefs.apply_prefs_body_mods(body)
	TEST_ASSERT(body.consciousness_carrier == core && body.get_anatomy_item(ORGAN_SLOT_POWER_CELL) == battery, "Повторное применение настроек заменило те же детали.")
	var/list/anatomy = body.installed_anatomy()
	TEST_ASSERT(anatomy[ORGAN_SLOT_BRAIN] == core && anatomy[ORGAN_SLOT_POWER_CELL] == battery, "Физический список не включает ММИ и батарею.")
	TEST_ASSERT_EQUAL(body.anatomy_location(ORGAN_SLOT_BRAIN, core), ru_parse_zone(BODY_ZONE_CHEST), "ММИ IPC показан в голове вместо груди.")
	prefs.organ_mods = list(ORGAN_SLOT_BRAIN = "positronic", ORGAN_SLOT_POWER_CELL = "bluespace")
	prefs.apply_prefs_body_mods(body)
	TEST_ASSERT(istype(body.consciousness_carrier, /obj/item/mmi/posibrain) && istype(body.get_anatomy_item(ORGAN_SLOT_POWER_CELL), /obj/item/stock_parts/cell/bluespace), "Обновление настроек не заменило ранее выданные редактором детали.")
	TEST_ASSERT(!QDELETED(core) && core.loc == body.drop_location(), "Обновление выбора удалило ММИ или потеряло само устройство.")
	TEST_ASSERT(core.brain == organic_brain && core.brainmob == resident && !resident.mind, "Замена ММИ не сохранила его органический мозг или создала вторую личность.")
	TEST_ASSERT(QDELETED(battery), "Обновление выбора оставило заменённую штатную батарею.")
	TEST_ASSERT(person.current == body && body.mind == person, "Обновление выбора изменило личность тела.")
	var/obj/item/mmi/posibrain/replacement = body.consciousness_carrier
	body.set_species(/datum/species/human)
	TEST_ASSERT(QDELETED(replacement), "Смена вида оставила свободный штатный позитронный мозг.")
	body.set_species(/datum/species/ipc)
	prefs.organ_mods = list(ORGAN_SLOT_BRAIN = "mmi")
	prefs.apply_prefs_body_mods(body)
	core = body.consciousness_carrier
	TEST_ASSERT(core?.type == /obj/item/mmi && core.brain && core.brainmob, "Перед сменой вида не установлен стартовый ММИ.")
	allocated += core
	organic_brain = core.brain
	resident = core.brainmob
	var/datum/component/consciousness_carrier/connection = body.get_consciousness_component()
	TEST_ASSERT(body.carrier_granted_by_species && organic_brain.linked_body == body, "Стартовый ММИ не подключён к телу как штатная деталь.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(!QDELETED(core) && core.loc == body.drop_location(), "Смена вида удалила стартовый ММИ или оставила его внутри тела.")
	TEST_ASSERT(!QDELETED(organic_brain) && core.brain == organic_brain && organic_brain.loc == core && !organic_brain.owner && !organic_brain.linked_body, "Смена вида потеряла физический мозг ММИ или его отключение.")
	TEST_ASSERT(!QDELETED(resident) && core.brainmob == resident && resident.loc == core && resident.container == core && !resident.mind, "Смена вида потеряла моба мозга ММИ или создала вторую личность.")
	TEST_ASSERT(!body.consciousness_carrier && !body.carrier_granted_by_species && !connection.body, "Смена вида оставила подключение снятого ММИ.")
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_BRAIN) && body.mind == person && person.current == body, "Смена вида не восстановила мозг человека или изменила личность тела.")

/datum/unit_test/species_anatomy/preference_device_rollback
	var/obj/item/mmi/rejected
	var/take_candidate = FALSE

/datum/unit_test/species_anatomy/preference_device_rollback/proc/reject_candidate(obj/item/mmi/stock, mob/living/carbon/body)
	SIGNAL_HANDLER
	for(var/obj/item/mmi/device in body.contents)
		if(device == stock)
			continue
		rejected = device
		allocated += device
		if(take_candidate)
			device.forceMove(run_loc_floor_top_right)
		else
			device.brainmob.suiciding = TRUE
		return

/datum/unit_test/species_anatomy/preference_device_rollback/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences)
	prefs.pref_species = allocate(/datum/species/ipc)
	for(var/taken in list(FALSE, TRUE))
		take_candidate = taken
		rejected = null
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(/datum/species/ipc)
		body.mind_initialize()
		var/datum/mind/person = body.mind
		allocated += person
		var/obj/item/mmi/posibrain/stock = body.consciousness_carrier
		allocated += stock
		RegisterSignal(stock, COMSIG_ITEM_CARRIER_UNBOUND, PROC_REF(reject_candidate))
		var/accepted = prefs.apply_anatomy_device(body, body.dna.species, ORGAN_SLOT_BRAIN, list("path" = /obj/item/mmi))
		UnregisterSignal(stock, COMSIG_ITEM_CARRIER_UNBOUND)
		TEST_ASSERT(!accepted && rejected, "Редактор подтвердил замену отклонённым или изъятым прибором.")
		if(taken)
			TEST_ASSERT(!QDELETED(rejected) && rejected.loc == run_loc_floor_top_right, "Редактор забрал или удалил изъятый обработчиком ММИ.")
		else
			TEST_ASSERT(QDELETED(rejected), "Отказ установки ММИ оставил созданный редактором прибор.")
		TEST_ASSERT(!QDELETED(stock) && body.consciousness_carrier == stock && stock.loc == body && body.carrier_granted_by_species, "Отказ установки не восстановил прежний носитель и его происхождение.")
		TEST_ASSERT(person.current == body && body.mind == person && !stock.brainmob, "Откат замены изменил личность тела или оставил второго получателя.")

/datum/unit_test/species_anatomy/preference_device_claim
	var/occupy_stock = FALSE
	var/datum/mind/resident

/datum/unit_test/species_anatomy/preference_device_claim/proc/claim_stock(obj/item/mmi/stock, mob/living/carbon/body)
	SIGNAL_HANDLER
	if(occupy_stock)
		if(!stock.brainmob)
			stock.disconnect_from_chassis(body, FALSE)
		stock.brainmob.mind_initialize()
		resident = stock.brainmob.mind
		allocated += resident
	else
		stock.forceMove(run_loc_floor_top_right)

/datum/unit_test/species_anatomy/preference_device_claim/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences)
	prefs.pref_species = allocate(/datum/species/ipc)
	for(var/occupied in list(FALSE, TRUE))
		occupy_stock = occupied
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(/datum/species/ipc)
		var/obj/item/mmi/posibrain/stock = body.consciousness_carrier
		allocated += stock
		RegisterSignal(stock, COMSIG_ITEM_CARRIER_UNBOUND, PROC_REF(claim_stock))
		var/accepted = prefs.apply_anatomy_device(body, body.dna.species, ORGAN_SLOT_BRAIN, list("path" = /obj/item/mmi))
		UnregisterSignal(stock, COMSIG_ITEM_CARRIER_UNBOUND)
		TEST_ASSERT(accepted && body.consciousness_carrier?.type == /obj/item/mmi, "Занятие снятого носителя помешало установке нового.")
		TEST_ASSERT(!QDELETED(stock) && stock.loc == (occupied ? body.drop_location() : run_loc_floor_top_right), "Редактор удалил или вернул себе изъятый обработчиком носитель.")
		if(occupied)
			TEST_ASSERT(stock.brainmob?.mind == resident && resident.current == stock.brainmob, "Редактор потерял личность, занявшую снятый носитель.")

/datum/unit_test/species_anatomy/preference_device_claim/species_change/Run()
	for(var/occupied in list(FALSE, TRUE))
		occupy_stock = occupied
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		TEST_ASSERT(body.set_species(/datum/species/ipc), "Не удалось создать IPC.")
		body.mind_initialize()
		var/datum/mind/person = body.mind
		var/obj/item/mmi/posibrain/stock = body.consciousness_carrier
		allocated += list(person, stock)
		RegisterSignal(stock, COMSIG_ITEM_CARRIER_UNBOUND, PROC_REF(claim_stock))
		TEST_ASSERT(body.set_species(/datum/species/human), "Смена вида прервалась при освобождении штатного носителя.")
		UnregisterSignal(stock, COMSIG_ITEM_CARRIER_UNBOUND)
		TEST_ASSERT(body.mind == person && person.current == body && !body.consciousness_carrier, "Смена вида перенесла личность исходного тела в снятый носитель.")
		TEST_ASSERT(!QDELETED(stock) && stock.loc == (occupied ? body.drop_location() : run_loc_floor_top_right), "Смена вида присвоила или уничтожила занятый обработчиком носитель.")
		if(occupied)
			TEST_ASSERT(resident && resident != person && stock.brainmob?.mind == resident && resident.current == stock.brainmob, "Смена вида потеряла вторую личность.")

/datum/unit_test/species_anatomy/adaptive_organs/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/adaptive_gland/night_vision/gland = allocate(/obj/item/organ/adaptive_gland/night_vision)
	ADD_TRAIT(body, TRAIT_NIGHT_VISION, "unit_test_external")
	TEST_ASSERT(gland.Insert(body), "Дополнительная железа не установилась.")
	TEST_ASSERT(HAS_TRAIT_FROM(body, TRAIT_NIGHT_VISION, REF(gland)), "Железа не включила собственный источник зрения.")
	gland.setOrganDamage(gland.maxHealth)
	TEST_ASSERT(!HAS_TRAIT_FROM(body, TRAIT_NIGHT_VISION, REF(gland)) && HAS_TRAIT(body, TRAIT_NIGHT_VISION), "Отказ не снял свой эффект или снял внешний.")
	gland.setOrganDamage(0)
	TEST_ASSERT(HAS_TRAIT_FROM(body, TRAIT_NIGHT_VISION, REF(gland)), "Ремонт не восстановил работу органа.")
	gland.Remove(TRUE)
	TEST_ASSERT(!HAS_TRAIT_FROM(body, TRAIT_NIGHT_VISION, REF(gland)) && HAS_TRAIT(body, TRAIT_NIGHT_VISION), "Извлечение затронуло внешний источник свойства.")
	REMOVE_TRAIT(body, TRAIT_NIGHT_VISION, "unit_test_external")

/datum/unit_test/species_anatomy/complete_organ_scan/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/list/scan = request_medical_scan(null, body, MEDICAL_SCAN_HEALTH, TRUE)
	TEST_ASSERT_NOTNULL(scan, "Сканер не создал снимок.")
	var/list/organs = scan["organs"]
	TEST_ASSERT(length(organs) >= length(body.internal_organs), "Сканер не показал здоровые органы.")
	for(var/list/row as anything in organs)
		TEST_ASSERT(length(row["location"]), "В строке органа не указано расположение.")

/datum/unit_test/species_anatomy/synthetic_quirk_migration/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences)
	prefs.pref_species = allocate(/datum/species/ipc)
	prefs.all_quirks = list(/datum/quirk/biogenerator::name, /datum/quirk/powersharing::name)
	prefs.migrate_synthetic_body_mods()
	TEST_ASSERT(!length(prefs.all_quirks) && prefs.implant_mods["biogenerator"] && prefs.implant_mods["power_sharing"], "Старые квирки не перенесены в физические модули.")
	TEST_ASSERT_EQUAL(prefs.organ_mods[ORGAN_SLOT_LEFT_ARM_AUG], "none", "Миграция не сохранила прежнее отсутствие кабеля.")
	prefs.implant_mods -= "biogenerator"
	prefs.migrate_synthetic_body_mods()
	TEST_ASSERT(!prefs.implant_mods["biogenerator"], "Повторная загрузка вернула снятый игроком модуль.")

/datum/unit_test/species_anatomy/independent_modification_budgets/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences)
	prefs.pref_species = allocate(/datum/species/human)
	prefs.body_weight = NAME_WEIGHT_NORMAL
	prefs.modified_limbs = list()
	prefs.all_quirks = list(/datum/quirk/freerunning::name, /datum/quirk/empath::name, /datum/quirk/jolly::name, "Глаза с Повышенной Светимостью", "Трубка для Горлового Дыхания")
	prefs.migrate_legacy_body_mods()
	TEST_ASSERT_EQUAL(prefs.organ_mods[ORGAN_SLOT_EYES], "glow", "Недостаток очков особенностей помешал перенести глаза в отдельный органный бюджет.")
	TEST_ASSERT(prefs.implant_mods["breathing_tube"], "Дыхательная трубка потеряна при переносе из особенностей.")
	TEST_ASSERT_EQUAL(prefs.organ_modifications_cost(), 2, "Миграция использовала старые цены или смешала бюджеты.")
	TEST_ASSERT(prefs.quirk_balance() < 0, "Сценарий должен превышать бюджет особенностей.")
	prefs.implant_mods["hide_backpack"] = TRUE
	prefs.GetQuirkBalance(null)
	TEST_ASSERT(!length(prefs.all_quirks), "Некорректный набор особенностей не сброшен.")
	TEST_ASSERT_EQUAL(prefs.organ_mods[ORGAN_SLOT_EYES], "glow", "Сброс особенностей стёр независимый выбор органов.")
	TEST_ASSERT(prefs.implant_mods["breathing_tube"] && prefs.implant_mods["hide_backpack"], "Сброс особенностей стёр органный или бесплатный имплант.")
	TEST_ASSERT_EQUAL(prefs.quirk_balance(), BASE_QUIRK_BALANCE, "Сброс не восстановил бюджет особенностей.")
	prefs.pref_species = allocate(/datum/species/ipc)
	prefs.organ_mods = list(ORGAN_SLOT_BRAIN = "mmi")
	prefs.implant_mods = list("backup_power" = TRUE, "hide_backpack" = TRUE, "disrobe" = TRUE)
	var/datum/character_setup/setup = allocate(/datum/character_setup, prefs)
	setup.set_organ_placement(list("slot" = ORGAN_SLOT_BACKUP_POWER, "zone" = BODY_ZONE_R_ARM))
	// Имитируем дефицит очков особенностей, не меняя исходное объявление импланта.
	var/list/original = prefs.body_mod_implant_option("disrobe")
	var/list/paid = original.Copy()
	paid["cost"] = BASE_QUIRK_BALANCE + 1
	GLOB.body_modifications.implants["disrobe"] = paid
	setup.quirk_reset()
	GLOB.body_modifications.implants["disrobe"] = original
	TEST_ASSERT(!prefs.implant_mods["disrobe"] && prefs.implant_mods["hide_backpack"], "Ручной сброс не различает платные и бесплатные импланты.")
	TEST_ASSERT(prefs.organ_mods[ORGAN_SLOT_BRAIN] == "mmi" && prefs.implant_mods["backup_power"] && prefs.organ_placements[ORGAN_SLOT_BACKUP_POWER] == BODY_ZONE_R_ARM, "Ручной сброс стёр выбор носителя, резерв или его расположение.")

/datum/unit_test/species_anatomy/legacy_modification_budget_limits/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences)
	prefs.pref_species = allocate(/datum/species/human)
	prefs.all_quirks = list("Глаза с Повышенной Светимостью")
	prefs.implant_mods = list("corp_blood_pump" = TRUE, "lynx_paws" = TRUE)
	TEST_ASSERT_EQUAL(prefs.organ_modifications_cost(), ORGAN_MODIFICATION_BUDGET - 1, "Набор должен оставлять одно очко органов.")
	prefs.migrate_legacy_body_mods()
	TEST_ASSERT_EQUAL(prefs.organ_mods[ORGAN_SLOT_EYES], "glow", "Миграция не использовала текущую цену светящейся оптики.")
	TEST_ASSERT_EQUAL(prefs.organ_modification_balance(), 0, "Миграция нарушила органный бюджет.")
	prefs.organ_mods = list()
	prefs.implant_mods["nutriment_pump"] = TRUE
	prefs.all_quirks = list("Глаза с Повышенной Светимостью")
	prefs.migrate_legacy_body_mods()
	TEST_ASSERT_EQUAL(prefs.organ_mods[ORGAN_SLOT_EYES], "robotic", "При исчерпанном бюджете не выбран бесплатный базовый протез.")
	prefs.organ_mods = list()
	prefs.implant_mods["breathing_tube"] = TRUE
	prefs.all_quirks = list("Глаза с Повышенной Светимостью")
	prefs.migrate_legacy_body_mods()
	TEST_ASSERT_NULL(prefs.organ_mods[ORGAN_SLOT_EYES], "Миграция выдала орган сверх бюджета.")
	prefs.implant_mods = list()
	prefs.organ_mods = list(ORGAN_SLOT_EYES = "robotic")
	prefs.all_quirks = list("Глаза с Повышенной Светимостью")
	prefs.implant_mods["kiroshi_optics"] = TRUE
	prefs.migrate_legacy_body_mods()
	TEST_ASSERT_EQUAL(prefs.organ_mods[ORGAN_SLOT_EYES], "robotic", "Миграция перезаписала явный выбор глаз.")
	prefs.pref_species = allocate(/datum/species/lizard/ashwalker)
	prefs.organ_mods = list()
	prefs.all_quirks = list("Глаза с Повышенной Светимостью")
	prefs.migrate_legacy_body_mods()
	TEST_ASSERT_NULL(prefs.organ_mods[ORGAN_SLOT_EYES], "Миграция обошла каталог вида и заменила особое ночное зрение.")

/datum/unit_test/species_anatomy/socket_surgery/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	patient.set_species(/datum/species/ipc)
	var/obj/item/core = patient.consciousness_carrier
	var/obj/item/stock_parts/cell/battery = patient.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	allocated += battery
	var/charge = battery.charge
	var/obj/item/hemostat/tool = allocate(/obj/item/hemostat)
	user.put_in_active_hand(tool)
	var/datum/surgery/organ_manipulation/mechanic/surgery = allocate(/datum/surgery/organ_manipulation/mechanic, patient, BODY_ZONE_CHEST, patient.get_bodypart(BODY_ZONE_CHEST))
	var/datum/surgery_step/manipulate_organs/step = allocate(/datum/surgery_step/manipulate_organs)
	step.current_type = "extract"
	step.socket_device = battery
	step.device_slot = ORGAN_SLOT_POWER_CELL
	step.selected_socket = patient.get_organ_socket(ORGAN_SLOT_POWER_CELL)
	step.socket_form = patient.dna.species
	TEST_ASSERT(step.success(user, patient, BODY_ZONE_CHEST, tool, surgery), "Хирургия не извлекла батарею из груди.")
	TEST_ASSERT_NULL(patient.get_anatomy_item(ORGAN_SLOT_POWER_CELL), "После извлечения батарея осталась в разъёме.")
	TEST_ASSERT(patient.consciousness_carrier == core && battery.charge == charge && !QDELETED(battery), "Извлечение батареи изменило ядро, заряд или удалило предмет.")
	user.dropItemToGround(battery, TRUE)
	user.dropItemToGround(tool, TRUE)
	user.put_in_active_hand(battery)
	TEST_ASSERT_NOTEQUAL(step.preop(user, patient, BODY_ZONE_CHEST, battery, surgery), -1, "Хирургия отказалась вставлять батарею обратно.")
	TEST_ASSERT(step.success(user, patient, BODY_ZONE_CHEST, battery, surgery), "Повторная установка батареи не завершилась.")
	TEST_ASSERT_EQUAL(patient.get_anatomy_item(ORGAN_SLOT_POWER_CELL), battery, "Установлена другая батарея.")
	user.put_in_active_hand(tool)
	step.current_type = "extract"
	step.socket_device = battery
	step.device_slot = ORGAN_SLOT_POWER_CELL
	step.selected_socket = patient.get_organ_socket(ORGAN_SLOT_POWER_CELL)
	step.socket_form = patient.dna.species
	patient.set_species(/datum/species/human)
	TEST_ASSERT(!step.success(user, patient, BODY_ZONE_CHEST, tool, surgery), "Устаревшая операция извлекла батарею после смены тела.")

/datum/unit_test/species_anatomy/radio_surgery/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	patient.set_species(/datum/species/ipc)
	var/obj/item/organ/synthetic_radio/module = patient.getorganslot(ORGAN_SLOT_SYNTH_RADIO)
	allocated += module
	TEST_ASSERT(module?.zone == BODY_ZONE_HEAD, "Штатное радио находится не в голове.")
	var/obj/item/hemostat/tool = allocate(/obj/item/hemostat)
	user.put_in_active_hand(tool)
	var/datum/surgery/organ_manipulation/mechanic/surgery = allocate(/datum/surgery/organ_manipulation/mechanic, patient, BODY_ZONE_HEAD, patient.get_bodypart(BODY_ZONE_HEAD))
	var/datum/surgery_step/manipulate_organs/step = allocate(/datum/surgery_step/manipulate_organs)
	step.current_type = "extract"
	step.I = module
	TEST_ASSERT(step.success(user, patient, BODY_ZONE_HEAD, tool, surgery), "Радиомодуль нельзя извлечь операцией на голове.")
	TEST_ASSERT(!module.owner && !module.radio && !(SEND_SIGNAL(patient, COMSIG_CARBON_RADIO_CAPABILITIES) & COMPONENT_RADIO_INSTALLED), "Снятое радио продолжает обслуживать прежнее тело.")
	user.dropItemToGround(module, TRUE)
	user.dropItemToGround(tool, TRUE)
	user.put_in_active_hand(module)
	TEST_ASSERT_NOTEQUAL(step.preop(user, patient, BODY_ZONE_HEAD, module, surgery), -1, "Радиомодуль нельзя вернуть в голову.")
	TEST_ASSERT(step.success(user, patient, BODY_ZONE_HEAD, module, surgery), "Повторная установка радио не завершилась.")
	TEST_ASSERT(module.owner == patient && (SEND_SIGNAL(patient, COMSIG_CARBON_RADIO_CAPABILITIES) & COMPONENT_RADIO_INSTALLED), "Радио не восстановилось после операции.")

/datum/unit_test/species_anatomy/ipc_regrowth/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	patient.set_species(/datum/species/ipc)
	var/obj/item/organ/heart/heart = patient.getorganslot(ORGAN_SLOT_HEART)
	var/obj/item/organ/lungs/lungs = patient.getorganslot(ORGAN_SLOT_LUNGS)
	TEST_ASSERT(istype(heart, /obj/item/organ/heart/ipc), "У IPC при создании должна быть помпа.")
	TEST_ASSERT(istype(lungs, /obj/item/organ/lungs/ipc), "У IPC при создании должны быть вспомогательные лёгкие.")
	qdel(heart)
	qdel(lungs)

	TEST_ASSERT(patient.regenerate_organs(only_one = TRUE), "Лечение не восстановило первый отсутствующий орган IPC.")
	TEST_ASSERT(istype(patient.getorganslot(ORGAN_SLOT_LUNGS), /obj/item/organ/lungs/ipc), "Вместо лёгких IPC восстановлены обычные лёгкие.")
	TEST_ASSERT_NULL(patient.getorganslot(ORGAN_SLOT_HEART), "За один приём восстановлено два органа.")
	patient.regenerate_organs()
	TEST_ASSERT(istype(patient.getorganslot(ORGAN_SLOT_HEART), /obj/item/organ/heart/ipc), "Вместо помпы восстановлено обычное сердце.")
	TEST_ASSERT_NULL(patient.getorganslot(ORGAN_SLOT_APPENDIX), "У IPC появился аппендикс.")
	TEST_ASSERT(!patient.regenerate_organs(only_one = TRUE), "Повторное лечение целого тела не должно расходовать препарат.")

/datum/unit_test/species_anatomy/diona_change/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	patient.set_species(/datum/species/diona)
	TEST_ASSERT_NULL(patient.getorganslot(ORGAN_SLOT_APPENDIX), "Диона сохранила человеческий аппендикс или его неработающую растительную имитацию.")
	qdel(patient.getorganslot(ORGAN_SLOT_HEART))
	patient.regenerate_organs()
	TEST_ASSERT(istype(patient.getorganslot(ORGAN_SLOT_HEART), /obj/item/organ/heart/diona), "Лечение не восстановило сердце дионы.")
	TEST_ASSERT_NULL(patient.getorganslot(ORGAN_SLOT_LUNGS), "У недышащей дионы появились лёгкие.")

	patient.set_species(/datum/species/human)
	var/obj/item/organ/appendix/appendix = patient.getorganslot(ORGAN_SLOT_APPENDIX)
	TEST_ASSERT_EQUAL(appendix?.type, /obj/item/organ/appendix, "Возвращение в человека не восстановило его штатный аппендикс.")
	patient.set_species(/datum/species/human)
	TEST_ASSERT_EQUAL(patient.getorganslot(ORGAN_SLOT_APPENDIX), appendix, "Повторное применение вида заменило совместимый аппендикс.")

/datum/unit_test/species_anatomy/nonhuman_appendix/Run()
	var/list/forms = typesof(/datum/species/jelly) | typesof(/datum/species/nucleation) | typesof(/datum/species/insect) | typesof(/datum/species/fly) | typesof(/datum/species/arachnid) | typesof(/datum/species/diona) | typesof(/datum/species/pod) | typesof(/datum/species/mush)
	var/datum/disease/appendicitis/condition = allocate(/datum/disease/appendicitis)
	var/datum/preferences/prefs = allocate(/datum/preferences)
	for(var/form_type in forms)
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(form_type)
		TEST_ASSERT(!body.dna.species.resolve_organ_socket(ORGAN_SLOT_APPENDIX) && !body.getorganslot(ORGAN_SLOT_APPENDIX), "[form_type] получил аппендикс из прежней человеческой формы или полной схемы подвида.")
		TEST_ASSERT(!body.CanContractDisease(condition), "[form_type] подвержен аппендициту без аппендикса.")
		var/obj/item/organ/liver/filter = body.getorganslot(ORGAN_SLOT_LIVER)
		TEST_ASSERT_NOTNULL(filter, "У [form_type] пропал действующий химический орган вместе с аппендиксом.")
		qdel(filter)
		body.regenerate_organs()
		TEST_ASSERT(body.getorganslot(ORGAN_SLOT_LIVER) && !body.getorganslot(ORGAN_SLOT_APPENDIX), "Лечение [form_type] не вернуло химический орган или создало аппендикс.")
		body.set_species(form_type)
		TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_APPENDIX), "Повторная выдача [form_type] создала аппендикс.")
		prefs.pref_species = allocate(form_type)
		for(var/list/row as anything in prefs.build_anatomy_preview())
			TEST_ASSERT(row["slot"] != ORGAN_SLOT_APPENDIX, "Редактор показывает [form_type] отсутствующий аппендикс.")
		if(istype(body.dna.species, /datum/species/arachnid))
			TEST_ASSERT(istype(body.getorganslot(ORGAN_SLOT_SPINNERET), /obj/item/organ/spinneret), "Удаление аппендикса затронуло соседнюю паутинную железу.")
	var/mob/living/carbon/human/control = allocate(/mob/living/carbon/human)
	TEST_ASSERT(control.getorganslot(ORGAN_SLOT_APPENDIX) && control.CanContractDisease(condition), "Человеческий рудимент или его заболевание исчезли вместе с нечеловеческими имитациями.")

/datum/unit_test/species_anatomy/foreign_appendix/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/jelly/roundstartslime)
	var/obj/item/organ/appendix/transplant = allocate(/obj/item/organ/appendix)
	transplant.Insert(body)
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_APPENDIX) == transplant && transplant.owner == body, "Не удалось установить сторонний орган для проверки сохранности трансплантата.")
	transplant.setOrganDamage(7)
	body.set_species(/datum/species/jelly/roundstartslime)
	body.regenerate_organs()
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_APPENDIX) == transplant && transplant.owner == body && transplant.damage == 7, "Новая штатная анатомия удалила, заменила или вылечила сторонний трансплантат.")
	transplant.Remove(TRUE)
	body.regenerate_organs()
	TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_APPENDIX) && !QDELETED(transplant), "После извлечения стороннего органа лечение создало его копию или удалило исходный предмет.")

/datum/unit_test/species_anatomy/transplant_repair/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/obj/item/organ/heart/transplant = allocate(/obj/item/organ/heart/cybernetic)
	transplant.Insert(patient, drop_if_replaced = FALSE)
	transplant.setOrganDamage(transplant.maxHealth)
	TEST_ASSERT(transplant.organ_flags & ORGAN_FAILING, "Тестовое сердце должно отказать до лечения.")
	qdel(patient.getorganslot(ORGAN_SLOT_LIVER))

	TEST_ASSERT(patient.regenerate_organs(only_one = TRUE), "Лечение не устранило отказ трансплантата.")
	TEST_ASSERT(!(transplant.organ_flags & ORGAN_FAILING), "Отказавший орган нужно лечить до восстановления отсутствующих.")
	TEST_ASSERT_NULL(patient.getorganslot(ORGAN_SLOT_LIVER), "За один приём починен трансплантат и восстановлена печень.")
	patient.regenerate_organs()
	TEST_ASSERT_NOTNULL(patient.getorganslot(ORGAN_SLOT_LIVER), "Полное лечение не восстановило печень.")
	TEST_ASSERT_EQUAL(patient.getorganslot(ORGAN_SLOT_HEART), transplant, "Лечение заменило установленный трансплантат.")

/datum/unit_test/species_anatomy/organ_locations/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/species/human/variant = new
	variant.set_organ_socket(ORGAN_SLOT_BRAIN, variant.resolve_organ_socket(ORGAN_SLOT_BRAIN).socket, BODY_ZONE_CHEST)
	variant.set_organ_socket(ORGAN_SLOT_LIVER, variant.resolve_organ_socket(ORGAN_SLOT_LIVER).socket, BODY_ZONE_L_ARM)
	body.set_species(variant)
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	TEST_ASSERT_EQUAL(brain?.zone, BODY_ZONE_CHEST, "Тело не переместило обычный мозг в грудь.")
	TEST_ASSERT(!body.brain_in_head() && (brain in body.getorganszone(BODY_ZONE_CHEST)), "У мозга сохранилась неверная зона доступа.")
	var/obj/item/organ/liver/donor = allocate(/obj/item/organ/liver)
	TEST_ASSERT(donor.can_insert_into_zone(BODY_ZONE_L_ARM, body), "Хирургия не учла зону реципиента.")
	TEST_ASSERT(!donor.can_insert_into_zone(BODY_ZONE_CHEST, body), "Пересадка разрешена по зоне донора.")
	donor.Insert(body, drop_if_replaced = FALSE)
	TEST_ASSERT_EQUAL(body.get_organ_in_bodypart(ORGAN_SLOT_LIVER, BODY_ZONE_L_ARM), donor, "Пересаженная печень оказалась вне руки.")
	donor.Remove(TRUE)
	TEST_ASSERT_EQUAL(donor.zone, BODY_ZONE_CHEST, "После извлечения у донора осталась зона реципиента.")
	var/obj/item/bodypart/arm = body.get_bodypart(BODY_ZONE_L_ARM)
	arm.drop_limb()
	body.regenerate_organs()
	TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_LIVER), "Лечение вырастило печень в отсутствующей руке.")
	arm.attach_limb(body)
	body.regenerate_organs()
	TEST_ASSERT_NOTNULL(body.get_organ_in_bodypart(ORGAN_SLOT_LIVER, BODY_ZONE_L_ARM), "После возвращения руки печень не восстановилась.")
	var/datum/species/human/copied = allocate(/datum/species/human)
	copied.copy_properties_from(variant)
	copied.set_organ_socket(ORGAN_SLOT_BRAIN, copied.resolve_organ_socket(ORGAN_SLOT_BRAIN).socket, BODY_ZONE_HEAD)
	TEST_ASSERT_EQUAL(variant.resolve_organ_zone(ORGAN_SLOT_BRAIN), BODY_ZONE_CHEST, "Изменение копии затронуло исходный вид.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(body.brain_in_head(), "После возврата к человеку мозг остался в груди.")

/datum/unit_test/species_anatomy/ipc_posibrain/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/mmi/posibrain/core = body.consciousness_carrier
	TEST_ASSERT_NOTNULL(core, "IPC не получил позитронный мозг.")
	TEST_ASSERT_EQUAL(body.get_anatomy_item(ORGAN_SLOT_BRAIN), core, "Слот разума не указывает на реальный предмет.")
	TEST_ASSERT_EQUAL(body.get_anatomy_zone(ORGAN_SLOT_BRAIN), BODY_ZONE_CHEST, "Позитронный мозг установлен вне торса.")
	TEST_ASSERT(istype(body.get_anatomy_item(ORGAN_SLOT_POWER_CELL), /obj/item/stock_parts/cell/super), "Слот питания не указывает на батарею.")
	TEST_ASSERT_EQUAL(body.get_anatomy_zone(ORGAN_SLOT_POWER_CELL), BODY_ZONE_CHEST, "Батарея установлена вне торса.")
	TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_BRAIN), "В IPC остался орган мозга.")
	TEST_ASSERT(core.is_occupied() && !core.brainmob && !(core in GLOB.poi_list), "Установленный мозг доступен как отдельная роль.")
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 30)
	body.set_species(/datum/species/ipc/hk/hk50)
	TEST_ASSERT_EQUAL(body.consciousness_carrier, core, "Смена модели подменила ядро.")
	var/obj/item/bodypart/head/head = body.get_bodypart(BODY_ZONE_HEAD)
	head.drop_limb()
	TEST_ASSERT(body.stat != DEAD && body.consciousness_carrier == core && person.current == body, "При отделении головы шасси потеряло разум.")
	head.attach_limb(body)
	TEST_ASSERT_EQUAL(body.remove_consciousness_carrier(), core, "Извлечение не вернуло исходное ядро.")
	allocated += core
	TEST_ASSERT_EQUAL(body.stat, DEAD, "Шасси без ядра продолжает жить.")
	TEST_ASSERT_EQUAL(person.current, core.brainmob, "Разум остался в пустом шасси.")
	TEST_ASSERT_EQUAL(core.brainmob?.container, core, "Носитель личности потерял связь с ядром.")
	body.regenerate_organs()
	body.set_species(/datum/species/ipc)
	TEST_ASSERT(!body.consciousness_carrier && !body.can_be_revived(), "Смена модели или лечение создали дубликат ядра.")
	var/obj/item/organ/brain/foreign_brain = allocate(/obj/item/organ/brain)
	foreign_brain.Insert(body)
	TEST_ASSERT_NULL(foreign_brain.owner, "Органический мозг занял разъём IPC.")
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	surgeon.put_in_active_hand(core)
	var/datum/surgery/organ_manipulation/mechanic/procedure = allocate(/datum/surgery/organ_manipulation/mechanic, body, BODY_ZONE_CHEST, body.get_bodypart(BODY_ZONE_CHEST))
	var/datum/surgery_step/manipulate_organs/step = allocate(/datum/surgery_step/manipulate_organs)
	TEST_ASSERT_EQUAL(step.preop(surgeon, body, BODY_ZONE_HEAD, core, procedure), -1, "Ядро можно вставить через голову.")
	TEST_ASSERT_NOTEQUAL(step.preop(surgeon, body, BODY_ZONE_CHEST, core, procedure), -1, "Ядро нельзя подключить через торс.")
	TEST_ASSERT(step.success(surgeon, body, BODY_ZONE_CHEST, core, procedure), "Хирургическая установка ядра не удалась.")
	TEST_ASSERT_EQUAL(person.current, body, "Личность не вернулась из ядра в шасси.")
	TEST_ASSERT_EQUAL(body.getOrganLoss(ORGAN_SLOT_BRAIN), 30, "Перестановка предмета сбросила повреждения.")
	TEST_ASSERT(!core.brainmob && body.can_be_revived(), "В шасси остался второй разум или недоступна реанимация.")
	body.setOrganLoss(ORGAN_SLOT_BRAIN, BRAIN_DAMAGE_DEATH)
	TEST_ASSERT(!body.can_be_revived(), "Неисправный позитронный мозг позволил реанимацию.")
	body.setOrganLoss(ORGAN_SLOT_BRAIN, 0)
	TEST_ASSERT(body.can_be_revived(), "После ремонта позитронного мозга недоступна реанимация.")
	body.set_species(/datum/species/human)
	TEST_ASSERT_EQUAL(person.current, body, "Смена вида забрала личность вместе с оборудованием.")
	TEST_ASSERT(!body.consciousness_carrier && core.loc == get_turf(body), "При смене вида исчезло пересаженное ядро.")
	TEST_ASSERT_NOTNULL(body.getorganslot(ORGAN_SLOT_BRAIN), "Человек не получил биологический мозг.")

/datum/unit_test/species_anatomy/ipc_integrity/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/mmi/posibrain/core = body.consciousness_carrier
	TEST_ASSERT_EQUAL(core.obj_integrity, 250, "У позитронного мозга отсутствует запас прочности для ремонта.")
	core.take_damage(20, sound_effect = FALSE)
	TEST_ASSERT_EQUAL(body.getOrganLoss(ORGAN_SLOT_BRAIN), 20, "Урон предмета не учтён в слоте разума.")
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 1, 20.375)
	TEST_ASSERT_EQUAL(core.obj_integrity, 229.625, "Внутренний урон вышел за дробный предел.")
	body.status_flags |= GODMODE
	core.take_damage(250, sound_effect = FALSE)
	body.setOrganLoss(ORGAN_SLOT_BRAIN, 250)
	body.status_flags &= ~GODMODE
	TEST_ASSERT(!QDELETED(core) && core.obj_integrity == 229.625 && body.stat != DEAD, "Урон установленного предмета прошёл через защиту.")
	body.setOrganLoss(ORGAN_SLOT_BRAIN, 199.999)
	TEST_ASSERT(core.is_core_functional() && body.stat != DEAD, "Ядро отказало до достижения порога.")
	body.setOrganLoss(ORGAN_SLOT_BRAIN, BRAIN_DAMAGE_DEATH)
	TEST_ASSERT(body.stat == DEAD && !body.can_be_revived() && core.obj_integrity == 50, "Потерян дробный переход через порог отказа.")
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 49.75)
	TEST_ASSERT(!QDELETED(core) && core.obj_integrity == 0.25, "Ремонтопригодное ядро уничтожено раньше времени.")
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, -60)
	TEST_ASSERT(body.stat == DEAD && body.can_be_revived() && core.obj_integrity == 60.25, "Ремонт не восстановил предмет или сам оживил шасси.")
	TEST_ASSERT(body.revive(), "После ремонта шасси не запускается.")
	body.setOrganLoss(ORGAN_SLOT_BRAIN, 199)
	core.take_damage(1, sound_effect = FALSE)
	TEST_ASSERT(body.stat == DEAD && !core.is_core_functional() && core.obj_integrity == 50, "Прямой удар не отключил шасси при отказе.")
	TEST_ASSERT_EQUAL(body.remove_consciousness_carrier(), core, "Отказавшее ядро нельзя снять для ремонта.")
	allocated += core
	TEST_ASSERT(!LAZYACCESS(core.comp_lookup, COMSIG_OBJ_BREAK) && !LAZYACCESS(core.comp_lookup, COMSIG_ATOM_TAKE_DAMAGE), "Снятое ядро сохранило связь с защитой или отказом тела.")
	body.status_flags |= GODMODE
	core.take_damage(1, sound_effect = FALSE)
	body.status_flags &= ~GODMODE
	TEST_ASSERT(core.obj_integrity == 49 && core.brainmob?.mind == person, "Вне тела повреждения или личность потеряны.")
	TEST_ASSERT(body.install_consciousness_carrier(core), "Не удалось установить неисправный предмет для ремонта.")
	TEST_ASSERT(!body.can_be_revived() && body.getOrganLoss(ORGAN_SLOT_BRAIN) == 201, "Повторная установка сбросила отказ.")
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 49)
	TEST_ASSERT(QDELETED(core) && !body.consciousness_carrier && !LAZYACCESS(body.comp_lookup, COMSIG_CARBON_BRAIN_DAMAGE), "При 250 урона в шасси остался предмет или его обработчик.")
	body.setOrganLoss(ORGAN_SLOT_BRAIN, 0)
	body.regenerate_organs()
	TEST_ASSERT(!body.consciousness_carrier && !body.can_be_revived() && body.mind == person && person.current == body, "Ремонт воссоздал уничтоженное ядро или потерял личность.")

/datum/unit_test/species_anatomy/ipc_posibrain_loss/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/mmi/posibrain/core = body.consciousness_carrier
	core.forceMove(get_turf(body))
	TEST_ASSERT(!body.consciousness_carrier && body.stat == DEAD, "Принудительное перемещение оставило работающее ядро.")
	TEST_ASSERT(core.brainmob?.mind == person && person.current == core.brainmob && !body.mind, "При перемещении личность не перешла в ядро.")
	TEST_ASSERT(body.install_consciousness_carrier(core), "Не удалось подключить выпавшее ядро.")
	body.revive()
	TEST_ASSERT_NOTEQUAL(body.stat, DEAD, "Возврат ядра не позволил запустить шасси.")
	qdel(core)
	body.BiologicalLife(2, 1)
	TEST_ASSERT(!body.consciousness_carrier && body.stat == DEAD && !body.can_be_revived(), "При уничтожении ядра шасси сохранило возможность жить.")
	TEST_ASSERT(body.mind == person && person.current == body, "При удалении установленного ядра потеряна личность владельца.")
	TEST_ASSERT_NULL(LAZYACCESS(body.comp_lookup, COMSIG_CARBON_BRAIN_DAMAGE), "Уничтоженное ядро осталось подписано на урон.")

/datum/unit_test/species_anatomy/blocked_extraction/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/mmi/posibrain/core = body.consciousness_carrier
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	var/obj/item/mmi/posibrain/result = body.remove_consciousness_carrier()
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT_NULL(result, "При запрете переноса удалось извлечь ядро.")
	TEST_ASSERT(body.stat != DEAD, "Отмена извлечения убила пациента до переноса личности.")
	TEST_ASSERT_EQUAL(person.current, body, "При отказе извлечения тело потеряло личность.")
	TEST_ASSERT_EQUAL(body.consciousness_carrier, core, "При отказе извлечения шасси потеряло ядро.")
	TEST_ASSERT(core.loc == body && !core.brainmob && body.can_be_revived(), "Отказ переноса оставил дубликат личности или отключённое ядро.")
	body.BiologicalLife(2, 1)
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 1.5)
	TEST_ASSERT(body.stat != DEAD && body.mind == person && core.read_core_damage() == 1.5, "Отмена извлечения нарушила работу шасси на следующем тике.")

/datum/unit_test/species_anatomy/proc/block_transfer()
	SIGNAL_HANDLER
	return COMPONENT_STOP_MIND_TRANSFER

/datum/unit_test/species_anatomy/blocked_brain_insert/Run()
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	donor.mind_initialize()
	var/datum/mind/person = donor.mind
	allocated += person
	var/obj/item/organ/brain/brain = donor.getorganslot(ORGAN_SLOT_BRAIN)
	brain.Remove()
	brain.forceMove(get_turf(donor))
	allocated += brain
	var/mob/living/brain/resident = brain.brainmob
	TEST_ASSERT(resident?.mind == person && person.current == resident, "Мозг донора не получил личность.")
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
	var/obj/item/organ/brain/original = patient.getorganslot(ORGAN_SLOT_BRAIN)
	var/original_origin = original.organ_origin
	patient.mind_initialize()
	var/datum/mind/patient_person = patient.mind
	allocated += patient_person
	RegisterSignal(patient_person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	for(var/attempt in 1 to 2)
		TEST_ASSERT(!brain.Insert(patient, drop_if_replaced = FALSE), "Запрет переноса разума пациента не остановил замену мозга.")
		TEST_ASSERT(original.owner == patient && original.organ_origin == original_origin && patient.getorganslot(ORGAN_SLOT_BRAIN) == original, "При отказе пациент потерял свой мозг.")
		TEST_ASSERT(patient.mind == patient_person && patient_person.current == patient && patient.stat != DEAD, "Отказ замены лишил пациента разума или жизни.")
		TEST_ASSERT(brain.loc == get_turf(patient) && brain.brainmob == resident && resident.mind == person && person.current == resident, "Отказ замены затронул донора.")
	UnregisterSignal(patient_person, COMSIG_PRE_MIND_TRANSFER)
	original.Remove(TRUE)
	allocated += original
	TEST_ASSERT(original.brainmob?.mind == patient_person && !patient.mind, "После снятия запрета разум пациента не перешёл в его мозг.")
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	var/inserted = brain.Insert(patient)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!inserted && !brain.owner && !patient.getorganslot(ORGAN_SLOT_BRAIN), "Отменённая установка оставила мозг в теле.")
	TEST_ASSERT(brain.loc == get_turf(patient) && brain.brainmob == resident && resident.loc == brain, "Отказ установки потерял мозг или его содержимое.")
	TEST_ASSERT(person.current == resident && resident.mind == person && !patient.mind, "Запрет переноса уничтожил личность донора.")
	TEST_ASSERT(brain.Insert(patient), "После отказа пересадку нельзя повторить.")
	TEST_ASSERT(person.current == patient && patient.mind == person && !brain.brainmob && QDELETED(resident), "При повторной установке личность не перешла из мозга в тело.")
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	brain.Remove()
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!brain.brainmob && person.current == patient && patient.mind == person, "После запрета переноса при извлечении осталась ложная личность.")
	TEST_ASSERT(!original.Insert(patient), "Занятый мозг вытеснил оставшегося в теле владельца пустого слота.")
	TEST_ASSERT(patient.mind == person && person.current == patient && !patient.getorganslot(ORGAN_SLOT_BRAIN), "Отказ вставки изменил владельца тела или оставил в нём мозг.")
	TEST_ASSERT(original.brainmob?.mind == patient_person && patient_person.current == original.brainmob && original.loc == get_turf(patient), "Повторная вставка в занятое тело потеряла донора.")

/datum/unit_test/species_anatomy/brain_insert_changed_carrier
	var/obj/item/organ/brain/transplanted
	var/mob/living/brain/replacement_resident
	var/change_contents = FALSE

/datum/unit_test/species_anatomy/brain_insert_changed_carrier/Run()
	for(var/mode in 1 to 3)
		var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
		donor.mind_initialize()
		var/datum/mind/person = donor.mind
		allocated += person
		transplanted = donor.getorganslot(ORGAN_SLOT_BRAIN)
		transplanted.Remove(TRUE)
		transplanted.forceMove(get_turf(donor))
		allocated += transplanted
		var/mob/living/brain/resident = transplanted.brainmob
		var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
		change_contents = mode == 2
		replacement_resident = change_contents ? allocate(/mob/living/brain, transplanted) : null
		var/transfer_signal = mode == 3 ? COMSIG_MIND_TRANSFER : COMSIG_PRE_MIND_TRANSFER
		RegisterSignal(person, transfer_signal, PROC_REF(change_carrier))
		var/inserted = transplanted.Insert(patient)
		UnregisterSignal(person, transfer_signal)
		TEST_ASSERT(!inserted && !patient.mind && !patient.getorganslot(ORGAN_SLOT_BRAIN), "Изменённый сигналом носитель завершил пересадку в режиме [mode].")
		TEST_ASSERT(!QDELETED(resident) && resident.loc == transplanted && resident.mind == person && person.current == resident, "Изменение носителя уничтожило или перенесло личность в режиме [mode].")
		TEST_ASSERT(transplanted.brainmob == (change_contents ? replacement_resident : resident), "Установка затронула подменённое содержимое в режиме [mode].")
		// Подмена принадлежит обработчику; возвращаем указатель перед очисткой тестового носителя.
		transplanted.brainmob = resident
	transplanted = null
	replacement_resident = null

/datum/unit_test/species_anatomy/brain_insert_changed_carrier/proc/change_carrier()
	SIGNAL_HANDLER
	if(change_contents)
		transplanted.brainmob = replacement_resident
		return
	// При завершающем сигнале Remove сам возвращает личность в физический мозг.
	transplanted.Remove(TRUE)
	transplanted.forceMove(run_loc_floor_bottom_left)

/datum/preferences/test_character_creation_failure
	var/nif_applied = FALSE

/datum/preferences/test_character_creation_failure/copy_to(mob/living/carbon/human/character, icon_updates = 1, roundstart_checks = TRUE, initial_spawn = FALSE, force_random_name = FALSE)
	return FALSE

/datum/preferences/test_character_creation_failure/apply_persistent_nif(mob/living/carbon/human/target)
	nif_applied = TRUE

/datum/unit_test/species_anatomy/lobby_creation_failure/Run()
	var/datum/preferences/test_character_creation_failure/prefs = allocate(/datum/preferences/test_character_creation_failure)
	var/mob/dead/new_player/lobby = allocate(/mob/dead/new_player)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	lobby.spawning = TRUE
	lobby.ready = PLAYER_READY_TO_PLAY
	TEST_ASSERT(!lobby.prepare_character_body(body, prefs), "Отказ copy_to не остановил подготовку персонажа.")
	TEST_ASSERT(!prefs.nif_applied, "После отказа комплектации продолжилась выдача NIF.")
	lobby.cancel_character_creation(body)
	TEST_ASSERT(QDELETED(body) && !lobby.spawning && lobby.ready == PLAYER_NOT_READY && !lobby.new_character, "Отмена не удалила пустую оболочку или оставила лобби заблокированным.")
	var/mob/living/carbon/human/occupied = allocate(/mob/living/carbon/human)
	occupied.mind_initialize()
	allocated += occupied.mind
	lobby.cancel_character_creation(occupied)
	TEST_ASSERT(!QDELETED(occupied) && occupied.mind, "Отмена уничтожила уже занятую сторонним обработчиком оболочку.")

/datum/unit_test/species_anatomy/lobby_mind_transfer/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences)
	var/mob/dead/new_player/lobby = allocate(/mob/dead/new_player)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/mind/person = allocate(/datum/mind)
	lobby.mind = person
	person.set_current(lobby)
	person.active = TRUE
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	TEST_ASSERT(!lobby.prepare_character_mind(body, prefs), "Лобби приняло отказанный перенос разума за успех.")
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(lobby.mind == person && person.current == lobby && person.active && !body.mind, "Отказ изменил владельца или активность разума.")
	TEST_ASSERT(!person.original_character && !length(prefs.slots_joined_as) && !lobby.new_character, "Отказ опубликовал исходное тело или факт входа.")
	TEST_ASSERT(lobby.prepare_character_mind(body, prefs), "После снятия запрета нельзя повторить перенос.")
	TEST_ASSERT(body.mind == person && person.current == body && !lobby.mind && !person.active, "Успех не передал разум в подготовленное тело.")
	TEST_ASSERT(lobby.new_character == body && person.original_character?.resolve() == body && length(prefs.slots_joined_as), "Подтверждённый перенос не опубликовал тело и слот.")

/datum/unit_test/species_anatomy/lobby_transfer_retry/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences)
	var/mob/dead/new_player/lobby = allocate(/mob/dead/new_player)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/mind/person = allocate(/datum/mind)
	lobby.mind = person
	person.set_current(lobby)
	TEST_ASSERT(lobby.prepare_character_mind(body, prefs), "Не удалось подготовить перенос для проверки повторного входа.")
	lobby.spawning = TRUE
	lobby.ready = PLAYER_READY_TO_PLAY
	TEST_ASSERT(!lobby.transfer_character(TRUE), "Вход без клиента ошибочно завершился успешно.")
	TEST_ASSERT(!lobby.spawning && lobby.ready == PLAYER_NOT_READY, "Отказ без клиента заблокировал повторный вход из лобби.")
	TEST_ASSERT(lobby.new_character == body && !QDELETED(body) && body.mind == person && person.current == body, "Отказ без клиента потерял подготовленное тело или личность.")
	qdel(body)
	lobby.spawning = TRUE
	lobby.ready = PLAYER_READY_TO_PLAY
	TEST_ASSERT(!lobby.transfer_character(TRUE), "Вход в удалённое тело ошибочно завершился успешно.")
	TEST_ASSERT(!lobby.new_character && !lobby.spawning && lobby.ready == PLAYER_NOT_READY, "Отказ удалённого тела оставил устаревшую ссылку или заблокированное лобби.")

/datum/unit_test/species_anatomy/occupied_decoy/Run()
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	donor.mind_initialize()
	var/datum/mind/person = donor.mind
	allocated += person
	var/obj/item/organ/brain/brain = donor.getorganslot(ORGAN_SLOT_BRAIN)
	brain.Remove(TRUE)
	allocated += brain
	var/mob/living/brain/resident = brain.brainmob
	var/mob/living/carbon/human/host = allocate(/mob/living/carbon/human)
	host.mind_initialize()
	var/datum/mind/host_person = host.mind
	allocated += host_person
	var/datum/antagonist/changeling/antag = new
	antag.silent = TRUE
	antag.give_objectives = FALSE
	host_person.add_antag_datum(antag)
	TEST_ASSERT(brain.Insert(host, drop_if_replaced = FALSE) && brain.decoy_override && brain.brainmob == resident, "Генокрад не сохранил личность в пересаженном мозге.")
	host.set_species(/datum/species/ipc)
	TEST_ASSERT(!QDELETED(brain) && !brain.owner && brain.loc == get_turf(host), "Смена вида уничтожила занятый мозг генокрада.")
	TEST_ASSERT(resident.mind == person && person.current == resident && resident.loc == brain, "Смена вида лишила донора личности.")
	TEST_ASSERT(host.mind == host_person && host_person.current == host && host.consciousness_carrier, "Смена вида потеряла личность генокрада.")

/datum/unit_test/species_anatomy/keep_organs/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/golem/adamantine)
	var/obj/item/organ/resonator = body.getorganslot(ORGAN_SLOT_ADAMANTINE_RESONATOR)
	var/obj/item/organ/voice = body.getorganslot(ORGAN_SLOT_VOICE)
	TEST_ASSERT(resonator?.organ_origin == ORGAN_ORIGIN_SPECIES && voice?.organ_origin == ORGAN_ORIGIN_SPECIES, "Голем не получил штатные органы.")
	voice.Remove(TRUE)
	voice.Insert(body, TRUE)
	TEST_ASSERT(voice.owner == body && voice.organ_origin != ORGAN_ORIGIN_SPECIES, "Повторная установка не отделила трансплантат от штатных органов.")

	var/mob/living/carbon/monkey/temporary = body.finish_monkeyize(TR_KEEPORGANS)
	TEST_ASSERT_NOTNULL(temporary, "Превращение голема не создало временное тело.")
	allocated += temporary
	TEST_ASSERT(temporary.getorganslot(ORGAN_SLOT_ADAMANTINE_RESONATOR) == resonator && resonator.organ_origin == ORGAN_ORIGIN_SPECIES, "Временное тело потеряло штатный резонатор или его источник.")
	TEST_ASSERT(temporary.getorganslot(ORGAN_SLOT_VOICE) == voice && voice.organ_origin != ORGAN_ORIGIN_SPECIES, "Временное тело заменило или присвоило трансплантат.")
	var/mob/living/carbon/human/restored = temporary.humanize(TR_KEEPORGANS)
	TEST_ASSERT_NOTNULL(restored, "Не удалось вернуть голема из временной формы.")
	allocated += restored
	TEST_ASSERT(restored.getorganslot(ORGAN_SLOT_ADAMANTINE_RESONATOR) == resonator && resonator.organ_origin == ORGAN_ORIGIN_SPECIES, "Обратное превращение потеряло штатный резонатор или его источник.")
	restored.set_species(/datum/species/human)
	TEST_ASSERT(QDELETED(resonator) && !restored.getorganslot(ORGAN_SLOT_ADAMANTINE_RESONATOR), "После смены вида остался штатный резонатор голема.")
	TEST_ASSERT(restored.getorganslot(ORGAN_SLOT_VOICE) == voice && voice.organ_origin != ORGAN_ORIGIN_SPECIES, "Смена вида удалила или присвоила трансплантат.")

/datum/unit_test/species_anatomy/discard_generated_organs/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/list/generated = body.internal_organs.Copy()
	TEST_ASSERT(length(generated), "Новое тело не получило временных органов.")
	body.discard_transformation_organs()
	for(var/obj/item/organ/organ as anything in generated)
		TEST_ASSERT(QDELETED(organ), "Временный орган [organ] остался без владельца после подготовки тела.")
	TEST_ASSERT(!length(body.internal_organs) && !length(body.internal_organs_slot), "Перед переносом остались занятые слоты.")

/datum/unit_test/species_anatomy/rejected_organ/Run()
	var/mob/living/carbon/human/source = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human)
	var/datum/species/human/empty = new
	empty.organ_layout = list()
	target.set_species(empty)
	var/obj/item/organ/brain/brain = source.getorganslot(ORGAN_SLOT_BRAIN)
	allocated += brain
	source.transfer_transformation_organs(target)
	TEST_ASSERT(!QDELETED(brain) && !brain.owner && brain.loc == run_loc_floor_bottom_left, "Непринятый мозг исчез при переносе в тело без слота.")
	TEST_ASSERT(!source.getorganslot(ORGAN_SLOT_BRAIN) && !target.getorganslot(ORGAN_SLOT_BRAIN), "После отказа осталась привязка мозга к телу.")

/datum/unit_test/species_anatomy/keep_implants/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/implant/tracking/tracker = allocate(/obj/item/implant/tracking)
	var/obj/item/implant/storage/storage = allocate(/obj/item/implant/storage)
	TEST_ASSERT(tracker.implant(body, null, TRUE) && storage.implant(body, null, TRUE), "Не удалось установить пару обычных имплантов.")
	var/obj/item/storage/bluespace_pocket/pocket = storage.pocket
	var/obj/item/pen/pen = allocate(/obj/item/pen, pocket)
	var/obj/item/implant/spell/spell_implant = allocate(/obj/item/implant/spell)
	var/obj/effect/proc_holder/spell/targeted/dominate/power = allocate(/obj/effect/proc_holder/spell/targeted/dominate)
	spell_implant.spell = power
	TEST_ASSERT(spell_implant.implant(body, null, TRUE), "Не удалось установить имплант заклинания.")
	var/mob/living/carbon/monkey/temporary = body.finish_monkeyize(TR_KEEPIMPLANTS)
	TEST_ASSERT_NOTNULL(temporary, "Не удалось создать временное тело с имплантами.")
	allocated += temporary
	TEST_ASSERT(tracker.imp_in == temporary && storage.imp_in == temporary && length(temporary.implants) == 3, "Превращение потеряло имплант или оставило прежнего владельца.")
	TEST_ASSERT(storage.pocket == pocket && pocket.loc == temporary && pen.loc == pocket, "Превращение потеряло содержимое импланта.")
	TEST_ASSERT(spell_implant.imp_in == temporary && !QDELETED(power) && (power in temporary.mob_spell_list) && power.action.owner == temporary, "Превращение уничтожило заклинание физического импланта.")
	var/mob/living/carbon/human/restored = temporary.humanize(TR_KEEPIMPLANTS)
	TEST_ASSERT_NOTNULL(restored, "Обратное превращение с имплантами не создало тело.")
	allocated += restored
	TEST_ASSERT(restored.getImplant(tracker.type) == tracker && tracker.imp_in == restored, "Обратное превращение потеряло маяк.")
	TEST_ASSERT(spell_implant.imp_in == restored && !QDELETED(power) && (power in restored.mob_spell_list) && power.action.owner == restored, "Обратное превращение потеряло то же заклинание.")
	TEST_ASSERT(restored.getImplant(storage.type) == storage && storage.imp_in == restored && storage.pocket == pocket && pocket.loc == restored && pen.loc == pocket, "Обратное превращение заменило имплант или его содержимое.")

/datum/unit_test/species_anatomy/transformation_mounts/Run()
	var/mob/living/carbon/human/source = allocate_four_arm_body()
	var/mob/living/carbon/human/target = allocate_four_arm_body()
	var/obj/item/bodypart/left = source.get_bodypart("upper_left")
	var/obj/item/bodypart/right = source.get_bodypart("upper_right")
	var/obj/item/bodypart/new_left = target.get_bodypart("upper_left")
	var/obj/item/bodypart/new_right = target.get_bodypart("upper_right")
	left.module_sockets = left.module_sockets.Copy()
	left.module_sockets["tracker"] = /obj/item/implant/tracking
	new_left.module_sockets = left.module_sockets.Copy()
	var/obj/item/implant/tracking/tracker = allocate(/obj/item/implant/tracking)
	var/obj/item/organ/cyberimp/arm/mantis_blade/pair = allocate(/obj/item/organ/cyberimp/arm/mantis_blade)
	TEST_ASSERT(left.install_module(tracker, "tracker") && right.install_module(pair, LIMB_SOCKET_AUGMENT), "Не удалось установить модули в верхние руки.")
	target.discard_transformation_organs()
	source.transfer_transformation_organs(target)
	source.transfer_transformation_implants(target)
	TEST_ASSERT(!source.limb_modules && !length(source.implants), "Прежнее тело сохранило ссылки на перенесённые модули.")
	TEST_ASSERT(tracker.imp_in == target && new_left.module_at("tracker") == tracker, "Потерян адрес дополнительного гнезда импланта.")
	TEST_ASSERT(pair.owner == target && new_left.module_at(LIMB_SOCKET_AUGMENT) == pair && new_right.module_at(LIMB_SOCKET_AUGMENT) == pair, "Парный модуль потерял один из двух адресов или переместился на нижние руки.")
	TEST_ASSERT(pair.limb_mount.primary_id == "upper_right" && pair.limb_mount.paired_id == "upper_left", "Превращение поменяло местами основную и вторичную опоры.")
	TEST_ASSERT(!target.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG) && !target.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG), "Верхняя пара заняла штатные роли нижних рук.")
	// У обычных рук совпадают зоны и гнёзда, но нет прежних адресов верхней пары.
	var/mob/living/carbon/human/ordinary = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
	var/obj/item/bodypart/lower = ordinary.get_bodypart(BODY_ZONE_L_ARM)
	lower.module_sockets = new_left.module_sockets.Copy()
	ordinary.discard_transformation_organs()
	target.transfer_transformation_organs(ordinary)
	target.transfer_transformation_implants(ordinary)
	TEST_ASSERT(!target.limb_modules && !ordinary.limb_modules, "Превращение в обычное тело сохранило или подменило адреса модулей.")
	TEST_ASSERT(!QDELETED(pair) && !pair.owner && !pair.limb_mount && pair.loc == get_turf(ordinary), "Парный модуль исчез или перешёл на другую пару рук.")
	TEST_ASSERT(!QDELETED(tracker) && !tracker.imp_in && !tracker.limb_mount && tracker.loc == get_turf(ordinary), "Маяк переместился из верхнего гнезда в нижнее.")

/datum/unit_test/species_anatomy/rejected_implant/Run()
	var/mob/living/carbon/human/source = allocate_four_arm_body()
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
	var/obj/item/bodypart/upper = source.get_bodypart("upper_left")
	upper.module_sockets = list("tracker" = /obj/item/implant/tracking)
	var/obj/item/implant/tracking/tracker = allocate(/obj/item/implant/tracking)
	var/obj/item/implant/blocked = allocate(/obj/item/implant)
	TEST_ASSERT(blocked.implant(source, null, TRUE) && upper.install_module(tracker, "tracker"), "Не удалось подготовить импланты к отказу переноса.")
	RegisterSignal(blocked, COMSIG_IMPLANT_IMPLANTING, PROC_REF(block_implant))
	source.transfer_transformation_implants(target)
	UnregisterSignal(blocked, COMSIG_IMPLANT_IMPLANTING)
	TEST_ASSERT(!source.limb_modules && !length(source.implants) && !length(target.implants), "После отказа остались записи имплантов в теле.")
	TEST_ASSERT(!QDELETED(tracker) && !tracker.imp_in && !tracker.limb_mount && tracker.loc == get_turf(target), "Предмет из отсутствующего гнезда потерян или установлен без опоры.")
	TEST_ASSERT(!QDELETED(blocked) && !blocked.imp_in && blocked.loc == get_turf(target), "При запрете повторной установки имплант не вернулся в мир.")

/datum/unit_test/species_anatomy/rejected_implant/proc/block_implant()
	SIGNAL_HANDLER
	return COMPONENT_STOP_IMPLANTING

/datum/unit_test/species_anatomy/ipc_transformation/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/mmi/posibrain/core = body.consciousness_carrier
	var/obj/item/mmi/device = allocate(/obj/item/mmi)
	device.brain = new(device)
	var/obj/item/organ/brain/stock = device.brain
	device.transfer_identity(body)
	TEST_ASSERT(device.brain == stock && !device.brainmob?.mind && body.mind == person, "ММИ подменил штатный мозг или забрал личность при копировании.")
	var/obj/item/crowbar/tool = allocate(/obj/item/crowbar)
	body.put_in_active_hand(tool)
	var/mob/living/new_body = body.corgize()
	TEST_ASSERT_NOTNULL(new_body, "Превращение шасси не создало новое тело.")
	allocated += new_body
	TEST_ASSERT(person.current == new_body && new_body.mind == person, "При сбросе вещей разум перешёл в ядро вместо нового тела.")
	TEST_ASSERT(QDELETED(body) && QDELETED(core) && tool.loc == get_turf(new_body), "После превращения осталась штатная деталь или пропал предмет из руки.")

/datum/unit_test/species_anatomy/ipc_transplant/Run()
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	donor.set_species(/datum/species/ipc)
	donor.mind_initialize()
	var/datum/mind/person = donor.mind
	allocated += person
	var/obj/item/mmi/posibrain/core = donor.remove_consciousness_carrier()
	TEST_ASSERT_NOTNULL(core, "У донора не удалось извлечь ядро.")
	allocated += core
	var/mob/living/brain/resident = core.brainmob
	TEST_ASSERT(resident?.mind == person && person.current == resident && !donor.mind, "После извлечения личность не перешла в ядро.")
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
	recipient.set_species(/datum/species/ipc/hk/hk50)
	TEST_ASSERT(!recipient.install_consciousness_carrier(core), "Ядро вытеснило установленную деталь.")
	var/obj/item/mmi/posibrain/spare = recipient.remove_consciousness_carrier(FALSE)
	TEST_ASSERT_NOTNULL(spare, "Не удалось освободить разъём реципиента.")
	allocated += spare
	TEST_ASSERT(!recipient.install_consciousness_carrier(core, FALSE), "Служебная установка допустила потерю личности.")
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	var/installed = recipient.install_consciousness_carrier(core)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!installed && !recipient.consciousness_carrier && !recipient.mind, "При отказе установки в шасси осталась связь с ядром.")
	TEST_ASSERT(core.loc == get_turf(recipient) && core.brainmob == resident && resident.container == core && resident.loc == core, "При отмене потеряны ядро или его содержимое.")
	TEST_ASSERT(core.is_occupied() && resident.mind == person && person.current == resident, "После отказа ядро утратило владельца.")
	TEST_ASSERT_NULL(LAZYACCESS(recipient.comp_lookup, COMSIG_CARBON_BRAIN_DAMAGE), "После отмены осталась подписка на урон.")
	TEST_ASSERT(recipient.install_consciousness_carrier(core), "После отмены не удалось повторить пересадку.")
	donor.BiologicalLife(2, 1)
	recipient.BiologicalLife(2, 1)
	TEST_ASSERT(person.current == recipient && recipient.mind == person && !donor.mind && QDELETED(resident), "Пересадка оставила вторую личность или потеряла первую.")
	var/list/spawners = GLOB.mob_spawners[initial(core.name)]
	TEST_ASSERT(!core.brainmob && core.is_occupied() && !(core in GLOB.poi_list) && !LAZYFIND(spawners, core), "Установленный предмет доступен как отдельная роль.")
	TEST_ASSERT_EQUAL(LAZYACCESS(recipient.comp_lookup, COMSIG_CARBON_BRAIN_DAMAGE), recipient.get_consciousness_component(), "После пересадки ожидается один обработчик урона.")
	donor.adjustOrganLoss(ORGAN_SLOT_BRAIN, 5)
	recipient.adjustOrganLoss(ORGAN_SLOT_BRAIN, 2.5)
	TEST_ASSERT_EQUAL(core.read_core_damage(), 2.5, "Урон прошлого владельца или повторный запрос дошёл до ядра.")
	TEST_ASSERT_EQUAL(recipient.remove_consciousness_carrier(), core, "После пересадки нельзя извлечь ядро.")
	TEST_ASSERT(donor.install_consciousness_carrier(core), "Не удалось вернуть ядро донору.")
	TEST_ASSERT(person.current == donor && donor.mind == person && !recipient.mind && !core.brainmob, "Личность не вернулась в исходное тело.")
	TEST_ASSERT_NULL(LAZYACCESS(recipient.comp_lookup, COMSIG_CARBON_BRAIN_DAMAGE), "После возврата ядра осталась подписка на прежнее шасси.")
	var/mob/living/brain/empty = spare.brainmob
	var/original_name = empty.real_name
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	TEST_ASSERT(!spare.transfer_identity(donor), "Позитронный мозг проигнорировал запрет роботизации.")
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(spare.brainmob == empty && empty.real_name == original_name && !spare.is_occupied() && person.current == donor, "При отказе роботизации изменились личность или имя пустого ядра.")

/datum/unit_test/species_anatomy/ipc_blocked_loss/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/species/ipc/variant = new
	variant.set_organ_socket(ORGAN_SLOT_BRAIN, variant.resolve_organ_socket(ORGAN_SLOT_BRAIN).socket, BODY_ZONE_L_ARM)
	body.set_species(variant)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/mmi/posibrain/core = body.consciousness_carrier
	allocated += core
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	core.forceMove(run_loc_floor_top_right)
	TEST_ASSERT(core.loc == run_loc_floor_top_right && !body.consciousness_carrier && body.stat == DEAD, "Принудительное перемещение оставило ядро в шасси.")
	TEST_ASSERT(body.mind == person && person.current == body && !core.brainmob?.mind, "При физической потере личность должна остаться в теле.")
	TEST_ASSERT(body.install_consciousness_carrier(core) && body.revive(), "Пустое ядро не вернулось к владельцу.")
	var/obj/item/bodypart/arm = body.get_bodypart(BODY_ZONE_L_ARM)
	arm.drop_limb()
	allocated += arm
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	body.BiologicalLife(2, 2)
	TEST_ASSERT(core.loc == arm && !body.consciousness_carrier && body.stat == DEAD && !body.can_be_revived(), "При отрыве руки с ядром шасси сохранило связь.")
	TEST_ASSERT(person.current == body && body.mind == person && !core.brainmob?.mind, "При отрыве руки запрет переноса не сохранил личность в теле.")
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	other.set_species(/datum/species/ipc)
	other.mind_initialize()
	var/datum/mind/other_person = other.mind
	allocated += other_person
	var/obj/item/mmi/posibrain/other_core = other.remove_consciousness_carrier()
	TEST_ASSERT_NOTNULL(other_core, "Не удалось извлечь ядро второго владельца.")
	allocated += other_core
	arm.attach_limb(body)
	TEST_ASSERT_EQUAL(body.consciousness_carrier, core, "Пришитая рука не вернула исходное ядро.")
	TEST_ASSERT_EQUAL(body.remove_consciousness_carrier(FALSE), core, "Возврат руки не восстановил соединение с ядром.")
	TEST_ASSERT(!body.install_consciousness_carrier(other_core), "Наличие свободного слота позволило вытеснить личность пациента.")
	var/original_role = other_person.assigned_role
	TEST_ASSERT(!other_core.transfer_identity(body) && other_person.assigned_role == original_role, "Роботизация изменила роль владельца занятого ядра.")
	TEST_ASSERT(body.mind == person && person.current == body && other_core.brainmob?.mind == other_person && other_person.current == other_core.brainmob, "Отказ установки затронул одну из личностей.")

/datum/unit_test/species_anatomy/ipc_connection_cleanup/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/mmi/posibrain/core = body.consciousness_carrier
	allocated += core
	core.moveToNullspace()
	TEST_ASSERT(body.stat == DEAD && !body.consciousness_carrier && !body.carrier_granted_by_species, "Уход ядра в nullspace не разорвал связь.")
	TEST_ASSERT(person.current == body && !core.brainmob?.mind, "Игрок переместился в недоступное ядро.")
	TEST_ASSERT(body.install_consciousness_carrier(core) && body.revive(), "Повторное подключение ядра не восстановило шасси.")
	var/datum/component/consciousness_carrier/original = body.get_consciousness_component()
	TEST_ASSERT(!QDELETED(original), "До отключения предмет потерял компонент.")
	qdel(original)
	body.BiologicalLife(2, 2)
	TEST_ASSERT(!QDELETED(core) && core.loc == get_turf(body) && !core.brainmob?.mind, "После удаления компонента предмет остался недоступен.")
	TEST_ASSERT(body.stat == DEAD && !body.can_be_revived() && body.mind == person && person.current == body, "Удаление компонента нарушило состояние тела или личности.")
	TEST_ASSERT_NULL(LAZYACCESS(body.comp_lookup, COMSIG_CARBON_BRAIN_DAMAGE), "Удалённый компонент удерживает подписку.")
	TEST_ASSERT(body.create_consciousness_carrier(), "Разъём остался занят удалённым компонентом.")
	var/obj/item/replacement = body.consciousness_carrier
	var/datum/component/consciousness_carrier/connection = body.get_consciousness_component()
	TEST_ASSERT(!QDELETED(connection) && connection.body == body, "У нового предмета отсутствует связь с телом.")
	qdel(body)
	TEST_ASSERT(QDELETED(replacement) && QDELETED(connection) && !connection.body, "После удаления тела осталась связь с установленным предметом.")
	TEST_ASSERT(!person.current && !QDELETED(core), "Удалённое тело осталось владельцем разума или забрало свободный предмет.")

/datum/unit_test/species_anatomy/blocked_transformation/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/core = body.consciousness_carrier
	var/obj/item/stock_parts/cell/battery = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	TEST_ASSERT_NOTNULL(battery, "Перед превращением в шасси нет батареи.")
	var/original_charge = battery.charge
	var/obj/item/bodypart/arm = body.get_bodypart(BODY_ZONE_L_ARM)
	var/obj/item/crowbar/tool = allocate(/obj/item/crowbar)
	body.put_in_active_hand(tool)
	var/old_invisibility = body.invisibility
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	var/mob/result = body.corgize()
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	if(result)
		allocated += result
	TEST_ASSERT_NULL(result, "Запрещённое превращение вернуло новое тело.")
	TEST_ASSERT(!QDELETED(body) && person.current == body && body.mind == person, "Отмена превращения забрала тело или личность.")
	TEST_ASSERT(!body.mob_transforming && body.invisibility == old_invisibility && body.stat != DEAD, "После отказа шасси осталось заблокировано.")
	TEST_ASSERT(body.consciousness_carrier == core && core.loc == body && body.get_anatomy_item(ORGAN_SLOT_POWER_CELL) == battery, "После отказа шасси потеряло детали.")
	TEST_ASSERT(battery.loc == body && battery.charge == original_charge && (SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SUPPLIED), "При отмене нарушено подключение батареи или изменился заряд.")
	TEST_ASSERT(body.get_bodypart(BODY_ZONE_L_ARM) == arm && body.get_active_held_item() == tool, "Отказ снял руку или выбросил предмет.")

/datum/unit_test/species_anatomy/blocked_primate_change/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/bodypart/chest/chest = body.get_bodypart(BODY_ZONE_CHEST)
	var/obj/item/crowbar/tool = allocate(/obj/item/crowbar, body)
	TEST_ASSERT(chest.bind_cavity_item(tool), "Не удалось поместить предмет в полость груди.")
	var/flags = TR_KEEPORGANS | TR_KEEPITEMS | TR_KEEPIMPLANTS | TR_KEEPSE
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	var/mob/failed = body.finish_monkeyize(flags)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	if(failed)
		allocated += failed
	TEST_ASSERT_NULL(failed, "Запрет переноса не остановил превращение в обезьяну.")
	TEST_ASSERT(!QDELETED(body) && !body.mob_transforming && person.current == body && body.mind == person, "Отказ забрал исходное тело.")
	TEST_ASSERT(brain.owner == body && chest.cavity_item == tool && tool.loc == body, "При отмене извлечён мозг или предмет из грудной клетки.")
	var/mob/living/carbon/monkey/temporary = body.finish_monkeyize(flags)
	TEST_ASSERT_NOTNULL(temporary, "После отмены нельзя повторить превращение.")
	allocated += temporary
	var/old_invisibility = temporary.invisibility
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	failed = temporary.humanize(flags)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	if(failed)
		allocated += failed
	TEST_ASSERT_NULL(failed, "Запрет переноса не остановил возврат в человека.")
	TEST_ASSERT(!QDELETED(temporary) && !temporary.mob_transforming && temporary.invisibility == old_invisibility, "После отказа обезьяна потеряла тело или осталась невидимой.")
	TEST_ASSERT(person.current == temporary && temporary.mind == person && brain.owner == temporary && tool.loc == temporary, "Отказ обратного превращения нарушил владение телом.")

/datum/unit_test/species_anatomy/keep_devices/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/core = body.consciousness_carrier
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(ORGAN_SLOT_POWER_CELL)
	cell.charge = 127
	body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 3.5)
	var/obj/item/clothing/head/helmet/stray = allocate(/obj/item/clothing/head/helmet, get_turf(body))
	var/obj/item/bodypart/chest/chest = body.get_bodypart(BODY_ZONE_CHEST)
	var/obj/item/pen/hidden = allocate(/obj/item/pen, body)
	TEST_ASSERT(chest.bind_cavity_item(hidden), "Не удалось заполнить полость.")
	var/flags = TR_KEEPORGANS | TR_KEEPDAMAGE | TR_KEEPITEMS
	var/mob/living/carbon/monkey/temporary = body.finish_monkeyize(flags)
	TEST_ASSERT_NOTNULL(temporary, "Превращение шасси не создало временное тело.")
	allocated += temporary
	TEST_ASSERT(temporary.consciousness_carrier == core && core.loc == temporary && temporary.getOrganLoss(ORGAN_SLOT_BRAIN) == 3.5, "Превращение заменило или повторно повредило ядро.")
	TEST_ASSERT(temporary.get_anatomy_item(ORGAN_SLOT_POWER_CELL) == cell && cell.loc == temporary && cell.charge == 127, "Превращение заменило источник или изменило заряд.")
	TEST_ASSERT(temporary.mind == person && person.current == temporary && !temporary.getorganslot(ORGAN_SLOT_BRAIN), "Временная форма потеряла разум или получила лишний мозг.")
	TEST_ASSERT(extract_cell(temporary, cell), "Не удалось снять батарею во временной форме.")
	allocated += cell
	var/mob/living/carbon/human/restored = temporary.humanize(flags)
	TEST_ASSERT_NOTNULL(restored, "Не удалось вернуть обесточенное шасси.")
	allocated += restored
	TEST_ASSERT(restored.consciousness_carrier == core && restored.carrier_granted_by_species && core.loc == restored && person.current == restored && restored.mind == person, "Обратный переход потерял ядро, его происхождение или личность.")
	TEST_ASSERT(!restored.get_anatomy_item(ORGAN_SLOT_POWER_CELL) && cell.loc == get_turf(restored) && !(SEND_SIGNAL(restored, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SUPPLIED), "После обратного перехода появился бесплатный источник.")
	TEST_ASSERT(stray.loc == get_turf(restored), "Превращение надело предмет с пола.")
	chest = restored.get_bodypart(BODY_ZONE_CHEST)
	TEST_ASSERT(chest.cavity_item == hidden && hidden.loc == restored, "Второе превращение потеряло предмет из полости.")
	hidden.forceMove(get_turf(restored))
	TEST_ASSERT_NULL(chest.cavity_item, "После превращения полость не отслеживает перемещение содержимого.")

/datum/unit_test/species_anatomy/claimed_destination
	var/mob/living/carbon/claimed

/datum/unit_test/species_anatomy/claimed_destination/proc/occupy(datum/mind/person, mob/living/carbon/target)
	SIGNAL_HANDLER
	claimed = target
	claimed.mind_initialize()

/datum/unit_test/species_anatomy/claimed_destination/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/brain = body.get_anatomy_item(ORGAN_SLOT_BRAIN)
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(occupy))
	var/mob/result = body.finish_monkeyize(TR_KEEPORGANS | TR_KEEPITEMS)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!QDELETED(claimed) && claimed.mind && claimed.mind != person && claimed.mind.current == claimed, "Обработчик получил временную форму, но её удалили или вытеснили владельца.")
	allocated += claimed
	allocated += claimed.mind
	TEST_ASSERT(!result && !body.mob_transforming && body.mind == person && person.current == body, "Занятая цель не остановила превращение.")
	TEST_ASSERT(body.get_anatomy_item(ORGAN_SLOT_BRAIN) == brain && claimed.get_anatomy_item(ORGAN_SLOT_BRAIN) && claimed.get_anatomy_item(ORGAN_SLOT_BRAIN) != brain, "При отказе пострадал один из мозгов.")
	claimed = null

/datum/unit_test/species_anatomy/blocked_ai/Run()
	var/obj/structure/ai_core/deactivated/frame = allocate(/obj/structure/ai_core/deactivated)
	var/obj/item/mmi/device = frame.core_mmi
	var/mob/living/brain/resident = new(device)
	device.brainmob = resident
	resident.container = device
	resident.set_stat(CONSCIOUS)
	resident.remove_from_dead_mob_list()
	resident.add_to_alive_mob_list()
	resident.mind_initialize()
	var/datum/mind/person = resident.mind
	allocated += person
	var/datum/ai_laws/frame_laws = frame.laws
	var/datum/ai_laws/device_laws = device.laws
	var/before = length(GLOB.ai_list)
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	var/accepted = frame.ai_structure_to_mob()
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!accepted && !QDELETED(frame) && frame.core_mmi == device && device.has_resident(resident, frame), "Отказ создания ИИ уничтожил каркас или ММИ.")
	TEST_ASSERT(!QDELETED(frame_laws) && frame.laws == frame_laws && !QDELETED(device_laws) && device.laws == device_laws, "Отказ создания ИИ передал или удалил один из сводов законов.")
	TEST_ASSERT(!person.has_ever_been_ai && person.current == resident && resident.mind == person && length(GLOB.ai_list) == before, "При отказе появился ИИ или была изменена личность.")

/datum/unit_test/species_anatomy/displaced_mmi/proc/move_source(datum/mind/person, mob/new_body, mob/living/brain/origin)
	SIGNAL_HANDLER
	origin.container.forceMove(run_loc_floor_top_right)

/datum/unit_test/species_anatomy/displaced_mmi/Run()
	var/obj/machinery/synth_constructor/machine = allocate(/obj/machinery/synth_constructor)
	var/mob/living/carbon/human/shell = allocate(/mob/living/carbon/human)
	shell.set_species(/datum/species/ipc)
	var/obj/item/stock = shell.consciousness_carrier
	var/obj/item/mmi/device = allocate(/obj/item/mmi, machine)
	machine.cognitive_core_part = device
	device.brain = new(device)
	var/mob/living/brain/resident = new(device)
	resident.set_stat(CONSCIOUS)
	resident.remove_from_dead_mob_list()
	resident.add_to_alive_mob_list()
	device.brainmob = resident
	resident.container = device
	resident.mind_initialize()
	var/datum/mind/person = resident.mind
	allocated += person
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(move_source))
	var/accepted = machine.install_cognitive_core(shell)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!accepted && !shell.mind && shell.consciousness_carrier == stock && !shell.get_consciousness_component().changing_connection, "Изъятый во время переноса ММИ изменил шасси или оставил блокировку.")
	TEST_ASSERT(device.has_resident(resident, run_loc_floor_top_right) && resident.mind == person && person.current == resident && !machine.cognitive_core_part, "После изъятия ММИ некорректно восстановлены место или личность.")

/datum/unit_test/species_anatomy/implant_conflict/Run()
	var/mob/living/carbon/human/source = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
	var/obj/item/implant/storage/first = allocate(/obj/item/implant/storage)
	var/obj/item/implant/storage/second = allocate(/obj/item/implant/storage)
	TEST_ASSERT(first.implant(source, null, TRUE) && second.implant(target, null, TRUE), "Не удалось установить карманы.")
	var/obj/item/storage/bluespace_pocket/pocket = first.pocket
	var/obj/item/pen/pen = allocate(/obj/item/pen, pocket)
	var/datum/component/storage/storage = second.pocket.GetComponent(/datum/component/storage)
	var/size = storage.max_items
	source.transfer_transformation_implants(target)
	TEST_ASSERT(!QDELETED(first) && !first.imp_in && first.loc == get_turf(target) && first.pocket == pocket && pocket.loc == first && pen.loc == pocket, "При конфликте потерялся предмет, карман или его содержимое.")
	TEST_ASSERT(target.getImplant(second.type) == second && storage.max_items == size && second.pocket.loc == target, "Чужой карман увеличился при отказе переноса.")
	TEST_ASSERT(first.implant(source, null, TRUE) && first.pocket == pocket && pocket.loc == source && pen.loc == pocket, "Сохранённый карман нельзя поставить обратно.")
	TEST_ASSERT(first.removed(source, TRUE) && !first.pocket && pen.loc == get_turf(source), "При обычном извлечении содержимое не выгрузилось на пол.")

/datum/unit_test/species_anatomy/implant_veto/proc/deny(datum/source, list/arguments, obj/item/implant/incoming)
	SIGNAL_HANDLER
	return COMPONENT_STOP_IMPLANTING | COMPONENT_DELETE_NEW_IMPLANT | COMPONENT_DELETE_OLD_IMPLANT

/datum/unit_test/species_anatomy/implant_veto/proc/redirect(obj/item/implant/device)
	SIGNAL_HANDLER
	device.forceMove(run_loc_floor_top_right)

/datum/unit_test/species_anatomy/implant_veto/Run()
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human)
	var/obj/item/implant/uplink/receiver = allocate(/obj/item/implant/uplink)
	var/obj/item/implant/uplink/precharged/incoming = allocate(/obj/item/implant/uplink/precharged)
	var/obj/item/implant/tracking/guard = allocate(/obj/item/implant/tracking)
	TEST_ASSERT(receiver.implant(target, null, TRUE) && guard.implant(target, null, TRUE), "Не удалось подготовить аплинк и проверяющий имплант.")
	var/datum/component/uplink/first = receiver.GetComponent(/datum/component/uplink)
	var/datum/component/uplink/second = incoming.GetComponent(/datum/component/uplink)
	var/old_balance = first.telecrystals
	var/payment = second.telecrystals
	RegisterSignal(guard, COMSIG_IMPLANT_OTHER, PROC_REF(deny))
	TEST_ASSERT(!incoming.implant(target, null, TRUE), "Запрет последнего слушателя не отменил слияние.")
	UnregisterSignal(guard, COMSIG_IMPLANT_OTHER)
	TEST_ASSERT(!QDELETED(incoming) && !incoming.imp_in && first.telecrystals == old_balance && second.telecrystals == payment && guard.imp_in == target, "При запрете потерян предмет или продублированы кристаллы.")
	TEST_ASSERT(incoming.implant(target, null, TRUE) && QDELETED(incoming) && first.telecrystals == old_balance + payment, "Подтверждённый перевод должен пройти ровно один раз.")
	var/obj/item/bodypart/arm = target.get_bodypart(BODY_ZONE_L_ARM)
	arm.module_sockets = list("test" = /obj/item/implant/tracking)
	guard.removed(target, TRUE)
	RegisterSignal(guard, COMSIG_IMPLANT_IMPLANTING, PROC_REF(redirect))
	TEST_ASSERT(!arm.install_module(guard, "test") && !guard.imp_in && !guard.limb_mount && guard.loc == run_loc_floor_top_right, "Установка перетянула предмет из нового места.")
	UnregisterSignal(guard, COMSIG_IMPLANT_IMPLANTING)
	TEST_ASSERT(arm.install_module(guard, "test"), "Отказ оставил гнездо или имплант заблокированным.")
	RegisterSignal(guard, COMSIG_IMPLANT_REMOVING, PROC_REF(redirect))
	guard.detach_limb_module(target, arm)
	TEST_ASSERT(!guard.imp_in && !guard.limb_mount && !arm.module_at("test") && guard.loc == run_loc_floor_top_right, "Ампутация перетянула уже забранный предмет.")

/datum/unit_test/species_anatomy/interrupted_change/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/old_invisibility = body.invisibility
	var/datum/callback/validate = body.begin_primate_transformation()
	body.set_species(/datum/species/ipc)
	var/obj/item/core = body.consciousness_carrier
	TEST_ASSERT(!body.finish_monkeyize(TR_KEEPORGANS, old_invisibility, validate) && body.consciousness_carrier == core && !body.mob_transforming && body.invisibility == old_invisibility, "Смена вида во время анимации не отменила превращение.")
	validate = body.begin_primate_transformation()
	body.death()
	TEST_ASSERT(!body.finish_monkeyize(TR_KEEPORGANS, old_invisibility, validate) && body.stat == DEAD && body.mind == person && !body.mob_transforming && body.invisibility == old_invisibility, "Смерть за время анимации потеряла исходное тело.")

/datum/unit_test/species_anatomy/blocked_polymorph/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/crowbar/tool = allocate(/obj/item/crowbar)
	body.put_in_active_hand(tool)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/mob/living/carbon/monkey/temporary = allocate(/mob/living/carbon/monkey, body.loc)
	body.mob_transforming = TRUE
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	TEST_ASSERT(!finish_polymorph(body, temporary, person) && QDELETED(temporary) && !body.mob_transforming && body.get_active_held_item() == tool && body.mind == person, "Отклонённое заклинание потеряло владельца или экипировку.")
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	body.turn_into_pickle()
	var/mob/living/simple_animal/pickle/form = person.current
	TEST_ASSERT(istype(form) && form.original_body == body && body.loc == form, "Временная форма не удержала исходное тело.")
	allocated += form
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	form.turn_into_pickle()
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!QDELETED(form) && person.current == form && body.loc == form && form.original_body == body, "При отказе обратного превращения потеряна одна из форм.")
	form.turn_into_pickle()
	TEST_ASSERT(QDELETED(form) && person.current == body && body.mind == person && body.get_active_held_item() == tool, "Повторный возврат не восстановил тело и вещи.")

/datum/unit_test/species_anatomy/mmi_identity/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/brain/organ = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/mmi/device = allocate(/obj/item/mmi)
	var/obj/item/organ/brain/stock = new(device)
	device.brain = stock
	TEST_ASSERT(device.transfer_identity(body) && device.brain == organ && organ.loc == device && !organ.owner && QDELETED(stock), "ММИ не получил физический мозг свободного тела.")
	TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_BRAIN) && device.has_resident(device.brainmob, device.loc) && (organ.organ_flags & ORGAN_FROZEN), "Мозг ММИ остался с прежними связями или без заморозки.")

/datum/unit_test/species_anatomy/organ_sources/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/liver/donor = allocate(/obj/item/organ/liver/cybernetic/tier2)
	var/obj/item/organ/brain/brain = allocate(/obj/item/organ/brain)
	TEST_ASSERT(donor.Insert(body, drop_if_replaced = FALSE) && brain.Insert(body, no_id_transfer = TRUE, drop_if_replaced = FALSE), "Не удалось пересадить печень и мозг.")
	donor.setOrganDamage(7)
	brain.setOrganDamage(13)
	body.set_species(/datum/species/human)
	TEST_ASSERT(donor.owner == body && donor.damage == 7 && brain.owner == body && brain.damage == 13, "Повторная выдача вида заменила или вылечила совместимый трансплантат.")
	var/datum/preferences/prefs = allocate(/datum/preferences)
	prefs.pref_species = new /datum/species/human
	prefs.organ_mods = list(ORGAN_SLOT_LIVER = "tier3", ORGAN_SLOT_HEART = "cyber")
	prefs.apply_prefs_body_mods(body)
	var/obj/item/organ/heart/pump = body.getorganslot(ORGAN_SLOT_HEART)
	TEST_ASSERT(donor.owner == body && donor.organ_origin == ORGAN_ORIGIN_TRANSPLANT, "Настройки присвоили киберпечень из того же каталога.")
	TEST_ASSERT(istype(pump, /obj/item/organ/heart/cybernetic) && pump.organ_origin == ORGAN_ORIGIN_PREFERENCES, "Не установлено выбранное сердце.")
	body.set_species(/datum/species/human)
	prefs.apply_prefs_body_mods(body)
	TEST_ASSERT_EQUAL(body.getorganslot(ORGAN_SLOT_HEART), pump, "Повторная выдача настроек создала второе сердце.")
	prefs.organ_mods[ORGAN_SLOT_HEART] = "tier2"
	prefs.apply_prefs_body_mods(body)
	TEST_ASSERT(QDELETED(pump) && istype(body.getorganslot(ORGAN_SLOT_HEART), /obj/item/organ/heart/cybernetic/tier2), "Не удалось заменить ранее выданную модификацию.")
	allocated += body.getorganslot(ORGAN_SLOT_HEART)
	body.set_species(/datum/species/ipc)
	TEST_ASSERT(!QDELETED(donor) && donor.loc == get_turf(body) && !donor.owner && brain.loc == get_turf(body), "При переходе на шасси исчезли несовместимые трансплантаты.")
	TEST_ASSERT(istype(body.getorganslot(ORGAN_SLOT_LIVER), /obj/item/organ/liver/ipc) && body.consciousness_carrier, "В новом шасси отсутствует орган или носитель.")

/datum/unit_test/species_anatomy/optional_roles/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/dwarf)
	var/obj/item/organ/dwarfgland/gland = body.getorganslot(ORGAN_SLOT_DWARF_GLAND)
	TEST_ASSERT(istype(gland) && gland.organ_origin == ORGAN_ORIGIN_SPECIES, "Железа карлика не получила собственную роль.")
	gland.Remove(TRUE)
	allocated += gland
	body.set_species(/datum/species/dwarf)
	body.regenerate_organs()
	TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_DWARF_GLAND), "Лечение или повторный выбор вида скопировали дополнительную железу.")
	TEST_ASSERT(gland.Insert(body), "Не удалось вернуть извлечённый орган.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(gland.owner == body && gland.organ_origin == ORGAN_ORIGIN_TRANSPLANT, "Смена вида отняла пересаженную железу.")
	body.dna.features["mam_tail"] = "None"
	body.dna.features["mam_ears"] = "None"
	body.set_species(/datum/species/human/felinid, pref_load = TRUE)
	TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_TAIL) && !istype(body.getorganslot(ORGAN_SLOT_EARS), /obj/item/organ/ears/cat), "Предпочтения фелинида принудительно заменены.")
	body.set_species(/datum/species/human/felinid)
	var/obj/item/organ/ears/ears = body.getorganslot(ORGAN_SLOT_EARS)
	TEST_ASSERT(istype(ears, /obj/item/organ/ears/cat) && ears.organ_origin == ORGAN_ORIGIN_SPECIES && istype(body.getorganslot(ORGAN_SLOT_TAIL), /obj/item/organ/tail/cat), "Превращение не создало штатные органы фелинида.")
	body.set_species(/datum/species/ipc)
	TEST_ASSERT(istype(body.getorganslot(ORGAN_SLOT_EARS), /obj/item/organ/ears/ipc) && !body.getorganslot(ORGAN_SLOT_TAIL), "После фелинида изменена схема следующего вида.")

/datum/unit_test/species_anatomy/clone_mounts/Run()
	var/mob/living/carbon/human/body = allocate_four_arm_body()
	var/obj/machinery/clonepod/pod = allocate(/obj/machinery/clonepod)
	var/obj/item/bodypart/left = body.get_bodypart("upper_left")
	var/obj/item/bodypart/right = body.get_bodypart("upper_right")
	var/obj/item/organ/cyberimp/arm/mantis_blade/pair = allocate(/obj/item/organ/cyberimp/arm/mantis_blade)
	TEST_ASSERT(right.install_module(pair, LIMB_SOCKET_AUGMENT), "Не удалось установить клинки на вторую пару рук.")
	pair.organ_origin = ORGAN_ORIGIN_PREFERENCES
	var/obj/item/organ/liver/liver = body.getorganslot(ORGAN_SLOT_LIVER)
	var/obj/item/bodypart/lower = body.get_bodypart(BODY_ZONE_R_ARM)
	lower.drop_limb()
	allocated += lower
	body.forceMove(pod)
	pod.occupant = body
	TEST_ASSERT(pod.maim_clone(body) && (left in pod.unattached_flesh) && (right in pod.unattached_flesh) && (pair in pod.unattached_flesh), "Капсула не сохранила обе верхние руки и парный модуль.")
	TEST_ASSERT((liver.organ_flags & ORGAN_FROZEN) && !pod.restore_flesh(body, pair) && !pair.owner && pair.loc == pod, "Капсула потеряла орган, пока ждали руки.")
	TEST_ASSERT(pod.restore_flesh(body, right) && !pod.restore_flesh(body, pair), "Клинки установились на неполную пару.")
	TEST_ASSERT(pod.finish_flesh(body) && !length(pod.unattached_flesh), "Ускоренное завершение потеряло часть или орган.")
	TEST_ASSERT(body.get_bodypart("upper_left") == left && body.get_bodypart("upper_right") == right && left.native_limb && right.native_limb && !body.get_bodypart(BODY_ZONE_R_ARM), "Перепутаны ID или происхождение рук.")
	TEST_ASSERT(left.module_at(LIMB_SOCKET_AUGMENT) == pair && right.module_at(LIMB_SOCKET_AUGMENT) == pair && pair.organ_origin == ORGAN_ORIGIN_PREFERENCES, "Не восстановлены оба физических адреса клинков или их источник.")
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_LIVER) == liver && liver.organ_origin == ORGAN_ORIGIN_SPECIES && !(liver.organ_flags & ORGAN_FROZEN), "Печень заменена, потеряла источник или осталась замороженной.")
	var/count = 0
	for(var/obj/item/organ/liver/installed in body.internal_organs)
		count++
	TEST_ASSERT_EQUAL(count, 1, "Выдана лишняя печень.")

/datum/unit_test/species_anatomy/clone_storage/Run()
	var/mob/living/carbon/human/body = allocate_four_arm_body(TRUE)
	var/obj/machinery/clonepod/pod = allocate(/obj/machinery/clonepod)
	var/obj/item/bodypart/upper = body.get_bodypart("upper_left")
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/organ/liver/donor = allocate(/obj/item/organ/liver/cybernetic)
	var/obj/item/organ/eyes/eyes = body.getorganslot(ORGAN_SLOT_EYES)
	allocated += eyes
	TEST_ASSERT(donor.Insert(body, drop_if_replaced = FALSE), "Не удалось установить донорскую печень.")
	body.forceMove(pod)
	pod.occupant = body
	TEST_ASSERT(pod.maim_clone(body) && upper.owner == body && brain.owner == body && body.has_brain_in_bodypart("upper_left"), "Капсула отделила часть с носителем сознания.")
	var/datum/organ_placement/saved = pod.unattached_flesh[eyes]
	TEST_ASSERT(saved && (eyes.organ_flags & ORGAN_FROZEN), "Снимок извлечённого органа не создан.")
	eyes.forceMove(get_turf(pod))
	TEST_ASSERT(QDELETED(saved) && !(eyes in pod.unattached_flesh) && !(eyes.organ_flags & ORGAN_FROZEN), "После извлечения сохранился снимок или заморозка.")
	var/obj/item/organ/liver/replacement = allocate(/obj/item/organ/liver)
	TEST_ASSERT(replacement.Insert(body) && pod.finish_flesh(body), "Ошибка при занятом слоте.")
	TEST_ASSERT(replacement.owner == body && !donor.owner && donor.loc == get_turf(pod), "Капсула вытеснила новую печень или потеряла старую.")
	ADD_TRAIT(body, TRAIT_NOBREATH, CLONING_POD_TRAIT)
	ADD_TRAIT(body, TRAIT_NOBREATH, REF(src))
	body.forceMove(get_turf(pod))
	TEST_ASSERT(!pod.occupant && !pod.clone_form && !length(pod.unattached_flesh) && !QDELETED(eyes), "При внешнем выходе потерян предмет или осталась связь с телом.")
	TEST_ASSERT(!HAS_TRAIT_FROM(body, TRAIT_NOBREATH, CLONING_POD_TRAIT) && HAS_TRAIT_FROM(body, TRAIT_NOBREATH, REF(src)), "При выходе снят чужой эффект или оставлен эффект капсулы.")

/datum/unit_test/species_anatomy/clone_rejection/Run()
	var/obj/machinery/clonepod/pod = allocate(/obj/machinery/clonepod)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/species/human/empty = new
	empty.organ_layout = list()
	TEST_ASSERT(body.set_species(empty), "Не установлена пустая схема.")
	body.discard_transformation_organs()
	ADD_TRAIT(body, TRAIT_NODISMEMBER, REF(src))
	body.forceMove(pod)
	pod.occupant = body
	TEST_ASSERT(pod.maim_clone(body) && !pod.flesh_number && length(pod.update_overlays()) && pod.finish_flesh(body), "Ошибка отрисовки или завершения тела без заготовок.")
	var/mob/living/carbon/human/source = allocate(/mob/living/carbon/human/econ_test_patient)
	source.mind_initialize()
	var/datum/mind/person = source.mind
	allocated += person
	source.set_stat(DEAD)
	pod.clonemind = person
	TEST_ASSERT(pod.can_transfer_clone(body, person, source), "Тестовый пациент не допущен до переноса.")
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	TEST_ASSERT(!pod.transfer_clone(body, person, source) && !body.mind && person.current == source && source.mind == person, "Запрет переноса отнял личность у исходного пациента.")
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	pod.attempting = TRUE
	pod.cancel_growth(body)
	TEST_ASSERT(QDELETED(body) && !pod.occupant && !pod.clonemind && !pod.attempting && !pod.clone_form, "После отказа остались свободная форма или блокировка капсулы.")

/datum/unit_test/species_anatomy/organ_tasks
	var/completed = 0

/datum/unit_test/species_anatomy/organ_tasks/proc/count_completion()
	completed++

/datum/unit_test/species_anatomy/organ_tasks/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/heart/gland/heal/gland = allocate(/obj/item/organ/heart/gland/heal)
	TEST_ASSERT(gland.Insert(body, special = TRUE, drop_if_replaced = FALSE), "Не удалось подключить железу.")
	var/datum/organ_task/old = gland.while_installed(CALLBACK(src, PROC_REF(count_completion)), 1 MINUTES)
	var/timer = old.timer_id
	gland.Remove(TRUE)
	TEST_ASSERT(QDELETED(old) && isnull(timeleft(timer)) && !gland.while_installed(CALLBACK(src, PROC_REF(count_completion)), 0), "Снятая железа сохранила или приняла таймер.")
	TEST_ASSERT(gland.Insert(body, special = TRUE), "Повторная установка железы отклонена.")
	var/datum/organ_task/conditional = gland.while_installed(CALLBACK(src, PROC_REF(count_completion)), 1 MINUTES, body.dna.species)
	var/datum/organ_task/independent = gland.while_installed(CALLBACK(src, PROC_REF(count_completion)), 1 MINUTES)
	body.set_species(/datum/species/human)
	TEST_ASSERT(QDELETED(conditional) && !QDELETED(independent) && gland.owner == body, "Смена вида не разделила зависимые от формы и независимые задачи.")
	timer = independent.timer_id
	independent.invoke_work()
	TEST_ASSERT(completed == 1 && QDELETED(independent) && isnull(timeleft(timer)), "Задача выполнена повторно или осталась зарегистрированной.")
	var/datum/organ_task/last = gland.while_installed(CALLBACK(src, PROC_REF(count_completion)), 1 MINUTES)
	qdel(body)
	TEST_ASSERT(QDELETED(last) && completed == 1, "Удаление тела оставило задачу.")

/datum/unit_test/species_anatomy/gland_repair/proc/deny_chest(mob/living/carbon/body, obj/item/bodypart/part, special, id)
	SIGNAL_HANDLER
	if(id == BODY_ZONE_CHEST)
		return COMPONENT_NO_ATTACH

/datum/unit_test/species_anatomy/gland_repair/Run()
	var/mob/living/carbon/human/body = allocate_four_arm_body()
	var/obj/item/organ/heart/gland/heal/gland = allocate(/obj/item/organ/heart/gland/heal)
	TEST_ASSERT(gland.Insert(body, special = TRUE, drop_if_replaced = FALSE), "Не удалось подключить лечебную железу.")
	var/obj/item/bodypart/upper = body.get_bodypart("upper_left")
	var/obj/item/bodypart/lower = body.get_bodypart(BODY_ZONE_L_ARM)
	var/datum/limb_slot/place = body.limb_slots["upper_left"]
	gland.finish_replace_limb(body, "upper_left", place)
	TEST_ASSERT(body.get_bodypart("upper_left") == upper && upper.owner == body, "Запоздалое восстановление вытеснило занятую руку.")
	upper.drop_limb()
	allocated += upper
	gland.finish_replace_limb(body, "upper_left", place)
	TEST_ASSERT(body.get_bodypart("upper_left")?.held_index == 3 && body.get_bodypart(BODY_ZONE_L_ARM) == lower, "Железа перепутала две левые руки.")
	var/obj/item/bodypart/chest = body.get_bodypart(BODY_ZONE_CHEST)
	RegisterSignal(body, COMSIG_CARBON_ATTACH_LIMB, PROC_REF(deny_chest))
	gland.replace_chest(body, chest)
	UnregisterSignal(body, COMSIG_CARBON_ATTACH_LIMB)
	TEST_ASSERT(!QDELETED(chest) && chest.owner == body && body.get_bodypart(BODY_ZONE_CHEST) == chest, "При запрете замены железа уничтожила грудь.")
	var/datum/species/human/limited = new
	limited.organ_layout = list(BODY_ZONE_HEAD = list(ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain)), BODY_ZONE_CHEST = list(ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart)))
	body.set_species(limited)
	body.blood_volume = BLOOD_VOLUME_OKAY - 1
	gland.activate()
	TEST_ASSERT(!body.getorganslot(ORGAN_SLOT_LIVER) && !body.getorganslot(ORGAN_SLOT_LUNGS) && !body.getorganslot(ORGAN_SLOT_EYES) && body.blood_volume == BLOOD_VOLUME_NORMAL, "Отсутствующие в схеме роли блокируют лечение или выданы заново.")

/datum/unit_test/species_anatomy/quantum_gland/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/partner = allocate(/mob/living/carbon/human)
	var/obj/item/organ/heart/gland/quantum/gland = allocate(/obj/item/organ/heart/gland/quantum)
	ADD_TRAIT(body, TRAIT_NO_TELEPORT, REF(src))
	TEST_ASSERT(gland.Insert(body, TRUE, FALSE) && gland.entangle(partner), "Не удалось связать два тела.")
	gland.active_mind_control = TRUE
	gland.show_order(partner, "Проверка")
	gland.pending_swap.invoke_work()
	TEST_ASSERT(!gland.pending_swap && gland.entangled_mob == partner, "Железа потеряла адресата действующего приказа.")
	gland.clear_mind_control()
	TEST_ASSERT(!gland.entangled_mob && !partner.alerts["mind_control_[REF(gland)]"] && gland.entangle(partner), "После приказа осталась старая связь.")
	gland.active_mind_control = TRUE
	gland.clear_mind_control()
	TEST_ASSERT(gland.entangled_mob == partner && !QDELETED(gland.pending_swap), "Окончание приказа отменило ожидающий обмен.")
	var/datum/organ_task/old = gland.pending_swap
	qdel(partner)
	TEST_ASSERT(QDELETED(old) && !gland.entangled_mob && !gland.pending_swap, "Удалённый участник оставил связь и таймер.")
	partner = allocate(/mob/living/carbon/human)
	TEST_ASSERT(gland.entangle(partner), "Повторная связь не создана.")
	gland.active_mind_control = TRUE
	gland.show_order(partner, "Проверка")
	old = gland.pending_swap
	gland.Remove(TRUE)
	TEST_ASSERT(QDELETED(old) && !gland.entangled_mob && !partner.alerts["mind_control_[REF(gland)]"], "Извлечённая железа сохранила приказ или связь.")

/datum/unit_test/species_anatomy/organ_preferences/proc/reject_liver(mob/living/carbon/body, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(istype(organ, /obj/item/organ/liver/cybernetic))
		organ.Remove(TRUE)

/datum/unit_test/species_anatomy/organ_preferences/Run()
	var/datum/preferences/prefs = allocate(/datum/preferences)
	prefs.pref_species = new /datum/species/human
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	prefs.custom_speech_verb_ru = TRUE
	TEST_ASSERT(prefs.apply_organ_mod(body, body.dna.species, /obj/item/organ/tongue/lizard, ORGAN_SLOT_TONGUE), "Редактор не установил раздвоенный язык.")
	var/obj/item/organ/tongue/lizard/tongue = body.getorganslot(ORGAN_SLOT_TONGUE)
	TEST_ASSERT(istype(tongue) && body.dna.species.say_mod == "шипит", "Язык не получил выбранный русский глагол.")
	tongue.setOrganDamage(3)
	prefs.custom_speech_verb_ru = FALSE
	TEST_ASSERT(prefs.apply_organ_mod(body, body.dna.species, tongue.type, ORGAN_SLOT_TONGUE), "Повторная настройка языка отклонена.")
	TEST_ASSERT(tongue.installed_in(body) && tongue.damage == 3 && body.dna.species.say_mod == "hisses", "Изменение глагола заменило язык, вылечило его или потеряло явный выбор английского.")
	prefs.custom_speech_verb_ru = TRUE
	prefs.apply_organ_mod(body, body.dna.species, tongue.type, ORGAN_SLOT_TONGUE)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	tongue.Remove(TRUE)
	TEST_ASSERT(tongue.Insert(recipient, drop_if_replaced = FALSE) && recipient.dna.species.say_mod == "hisses", "Хирургическая пересадка перенесла настройку речи донора.")
	TEST_ASSERT(!prefs.apply_organ_mod(recipient, recipient.dna.species, tongue.type, ORGAN_SLOT_TONGUE) && recipient.dna.species.say_mod == "hisses", "Редактор изменил речь чужого трансплантата.")
	var/obj/item/organ/liver/original = body.getorganslot(ORGAN_SLOT_LIVER)
	RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(reject_liver))
	TEST_ASSERT(!prefs.apply_organ_mod(body, body.dna.species, /obj/item/organ/liver/cybernetic, ORGAN_SLOT_LIVER), "Редактор подтвердил отклонённую модификацию.")
	UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
	TEST_ASSERT(original.owner == body && original.organ_origin == ORGAN_ORIGIN_SPECIES && body.getorganslot(ORGAN_SLOT_LIVER) == original, "Отказ модификации уничтожил штатный орган или изменил его происхождение.")
	var/obj/item/organ/cyberimp/arm/power_cord/cord = allocate(/obj/item/organ/cyberimp/arm/power_cord)
	TEST_ASSERT(cord.Insert(body), "Не удалось занять левую руку.")
	prefs.implant_mods = list("razor_claws" = TRUE)
	prefs.apply_prefs_body_mods(body)
	var/obj/item/organ/cyberimp/arm/razor_claws/right = body.getorganslot(ORGAN_SLOT_RIGHT_ARM_AUG)
	prefs.apply_prefs_body_mods(body)
	TEST_ASSERT(istype(right) && right.owner == body && right.organ_origin == ORGAN_ORIGIN_PREFERENCES && cord.owner == body && body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG) == cord, "Выдача двух независимых когтей затёрла занятую руку или пересоздала свободную.")
	prefs.implant_mods = list()
	prefs.organ_mods = list(ORGAN_SLOT_EYES = "glow")
	var/mob/living/carbon/human/guest = allocate(/mob/living/carbon/human)
	guest.set_species(/datum/species/lizard/ashwalker)
	var/obj/item/organ/eyes/eyes = guest.getorganslot(ORGAN_SLOT_EYES)
	prefs.apply_prefs_body_mods(guest)
	TEST_ASSERT(istype(eyes, /obj/item/organ/eyes/night_vision) && eyes.owner == guest, "Профиль человека заменил особые глаза пеплохода.")
	var/datum/species/human/limited = new
	limited.organ_layout = list()
	guest.set_species(limited)
	prefs.apply_prefs_body_mods(guest)
	TEST_ASSERT(!guest.getorganslot(ORGAN_SLOT_EYES) && !prefs.apply_organ_mod(guest, limited, /obj/item/organ/eyes, ORGAN_SLOT_EYES), "Настройки создали роль, которой нет в схеме.")

/datum/unit_test/species_anatomy/borg_mmi/proc/take_device(datum/mind/person, mob/destination, mob/living/silicon/robot/borg)
	SIGNAL_HANDLER
	borg.mmi.forceMove(run_loc_floor_top_right)

/datum/unit_test/species_anatomy/borg_mmi/proc/try_again(datum/mind/person, mob/destination, mob/living/silicon/robot/borg)
	SIGNAL_HANDLER
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	if(borg.cyborg_deconstruct())
		TEST_FAIL("Разборка повторно вошла в себя из сигнала переноса.")

/datum/unit_test/species_anatomy/borg_mmi/Run()
	var/mob/living/silicon/robot/borg = allocate(/mob/living/silicon/robot)
	borg.mind_initialize()
	var/datum/mind/person = borg.mind
	allocated += person
	var/obj/item/mmi/device = borg.mmi
	var/mob/living/brain/resident = device.brainmob
	var/obj/item/organ/brain/original = device.brain
	var/obj/item/stock_parts/cell/power_cell = borg.cell
	var/atom/output = borg.drop_location()
	var/original_stat = resident.stat
	var/datum/component/consciousness_carrier/carrier = device.GetComponent(/datum/component/consciousness_carrier)
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	var/accepted = borg.cyborg_deconstruct()
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!accepted && !QDELETED(borg) && !borg.mob_transforming && !carrier.changing_connection, "Отказ при разборке удалил корпус или оставил его заблокированным.")
	TEST_ASSERT(person.current == borg && borg.mind == person && !resident.mind && resident.stat == original_stat, "Отказ переместил личность или активировал мозг.")
	TEST_ASSERT(device.has_resident(resident, borg) && borg.mmi == device && device.brain == original && borg.cell == power_cell && power_cell.loc == borg, "После отказа пропал ММИ, мозг или батарея.")
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(take_device))
	accepted = borg.cyborg_deconstruct()
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!accepted && !borg.mmi && !borg.mob_transforming && !carrier.changing_connection && person.current == borg && !resident.mind, "Разборка использовала изъятый ММИ.")
	TEST_ASSERT(device.has_resident(resident, run_loc_floor_top_right) && device.brain == original && original.loc == device, "Разборка отобрала перемещённый прибор или его мозг.")
	TEST_ASSERT(device.dock_in_silicon(borg), "Уцелевший ММИ нельзя вернуть в прежний корпус.")
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(try_again))
	TEST_ASSERT(borg.cyborg_deconstruct(), "Исправный киборг не разбирается после снятия запрета.")
	TEST_ASSERT(QDELETED(borg) && !QDELETED(power_cell) && power_cell.loc == output && device.has_resident(resident, output), "Успешная разборка не вернула батарею и исходный ММИ.")
	TEST_ASSERT(device.brain == original && original.loc == device && resident.mind == person && person.current == resident && resident.stat == CONSCIOUS, "При разборке подменили мозг или потеряли личность.")

/datum/unit_test/species_anatomy/borg_positronic/Run()
	var/mob/living/silicon/robot/borg = allocate(/mob/living/silicon/robot)
	QDEL_NULL(borg.mmi)
	var/obj/item/mmi/posibrain/device = allocate(/obj/item/mmi/posibrain, run_loc_floor_bottom_left, TRUE)
	TEST_ASSERT(device.dock_in_silicon(borg), "Позитронный мозг не подключается к киборгу без органического мозга.")
	QDEL_NULL(device.laws)
	device.laws = new /datum/ai_laws/ghost_role_custom()
	device.laws.add_inherent_law("Сохрани этот свод.")
	var/datum/ai_laws/program = device.laws
	borg.load_mmi_laws(device)
	TEST_ASSERT(borg.laws != program && borg.laws.owner == borg && !program.owner && borg.laws.inherent[1] == program.inherent[1], "Киборг и ММИ делят один изменяемый свод.")
	borg.mind_initialize()
	var/datum/mind/person = borg.mind
	allocated += person
	var/mob/living/brain/resident = device.brainmob
	var/atom/output = borg.drop_location()
	TEST_ASSERT_EQUAL(borg.dump_into_mmi(), device, "Выброс потерял ссылку на ММИ после выхода предмета из корпуса.")
	TEST_ASSERT(!borg.mmi && !borg.mind && person.current == resident && device.has_resident(resident, output) && !device.brain, "Позитронному мозгу подменили содержимое.")
	qdel(borg)
	TEST_ASSERT(!QDELETED(program) && device.laws == program && program.inherent[1] == "Сохрани этот свод.", "Удаление корпуса уничтожило программирование ММИ.")
	device.deconstruct()
	TEST_ASSERT(!QDELETED(device) && person.current == resident, "Штатная разборка уничтожила занятый позитронный мозг.")

/datum/unit_test/species_anatomy/borg_destruction/Run()
	var/mob/living/silicon/robot/borg = allocate(/mob/living/silicon/robot)
	borg.mind_initialize()
	var/datum/mind/person = borg.mind
	allocated += person
	var/obj/item/mmi/device = borg.mmi
	var/mob/living/brain/resident = device.brainmob
	var/atom/output = borg.drop_location()
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	borg.death(TRUE)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(device.has_resident(resident, output) && !borg.mmi && device.brain?.loc == device, "Разрушение корпуса поглотило уцелевший ММИ после отказа переноса.")
	TEST_ASSERT(person.current == borg && !resident.mind && borg.stat == DEAD, "Принудительное разрушение обошло запрет переноса или отменило гибель.")

/datum/unit_test/species_anatomy/ai_mmi_roundtrip/Run()
	var/obj/structure/ai_core/deactivated/frame = allocate(/obj/structure/ai_core/deactivated)
	var/obj/item/mmi/device = frame.core_mmi
	var/obj/item/organ/brain/original = device.brain
	var/mob/living/brain/resident = new(device)
	resident.container = device
	device.brainmob = resident
	resident.set_stat(CONSCIOUS)
	resident.remove_from_dead_mob_list()
	resident.add_to_alive_mob_list()
	resident.mind_initialize()
	var/datum/mind/person = resident.mind
	allocated += person
	var/datum/dna/stored/genes = resident.stored_dna
	original.setOrganDamage(13)
	TEST_ASSERT(frame.ai_structure_to_mob(), "Не удалось подключить готовый ММИ к ядру ИИ.")
	var/mob/living/silicon/ai/core = person.current
	TEST_ASSERT(istype(core) && QDELETED(frame) && core.mmi == device && device.has_resident(resident, core) && !resident.mind, "После включения ИИ исходный ММИ потерян или занят вторым разумом.")
	allocated += core
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	var/obj/structure/ai_core/deactivated/result = core.ai_mob_to_structure()
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!result && !QDELETED(core) && !core.mob_transforming && core.mmi == device && device.loc == core && person.current == core, "При запрете отключения потеряны ядро, личность или устройство.")
	result = core.ai_mob_to_structure()
	TEST_ASSERT(!QDELETED(result) && QDELETED(core) && result.core_mmi == device && device.has_resident(resident, result), "В выключенном ядре появился новый ММИ вместо исходного.")
	allocated += result
	TEST_ASSERT(original.loc == device && device.brain == original && original.damage == 13 && resident.stored_dna == genes && resident.mind == person && person.current == resident, "При возврате потеряны орган, ДНК, повреждения или личность.")
	device.forceMove(run_loc_floor_top_right)
	qdel(result)
	TEST_ASSERT(device.has_resident(resident, run_loc_floor_top_right) && person.current == resident, "Старый каркас уничтожил вынутый носитель.")

/datum/unit_test/species_anatomy/silicon_docking/proc/swap_organ(datum/mind/person, mob/living/silicon/host, mob/living/brain/resident)
	SIGNAL_HANDLER
	var/obj/item/mmi/device = resident.container
	device.brain = new(device)

/datum/unit_test/species_anatomy/silicon_docking/proc/remove_host(datum/mind/person, mob/living/silicon/host, mob/living/brain/resident)
	SIGNAL_HANDLER
	qdel(host)

/datum/unit_test/species_anatomy/silicon_docking/Run()
	var/obj/item/robot_suit/frame = allocate(/obj/item/robot_suit)
	var/mob/living/silicon/robot/borg = allocate(/mob/living/silicon/robot, run_loc_floor_bottom_left, frame)
	TEST_ASSERT(!borg.mmi && !borg.cell, "Рама получила лишний ММИ или батарею до подтверждения сборки.")
	var/obj/item/mmi/device = allocate(/obj/item/mmi)
	device.transfer_identity(borg)
	var/obj/item/organ/brain/original = device.brain
	var/mob/living/brain/resident = device.brainmob
	resident.set_stat(CONSCIOUS)
	resident.remove_from_dead_mob_list()
	resident.add_to_alive_mob_list()
	resident.mind_initialize()
	var/datum/mind/person = resident.mind
	allocated += person
	var/atom/holder = device.loc
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(swap_organ))
	var/accepted = device.dock_in_silicon(borg, TRUE)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!accepted && device.has_resident(resident, holder) && !borg.mmi && !borg.mind && person.current == resident && device.brain != original, "После подмены физического органа перенос прошёл или был отобран новый мозг.")
	var/obj/item/organ/brain/replacement = device.brain
	device.brain = original
	qdel(replacement)
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(remove_host))
	accepted = device.dock_in_silicon(borg, TRUE)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!accepted && QDELETED(borg) && device.has_resident(resident, run_loc_floor_bottom_left) && person.current == resident && device.brain == original, "Удаление получателя уничтожило ММИ или личность.")
	borg = allocate(/mob/living/silicon/robot, run_loc_floor_bottom_left, frame)
	TEST_ASSERT(device.dock_in_silicon(borg, TRUE) && person.current == borg && borg.mmi == device && !resident.mind, "Повторная установка уцелевшего ММИ невозможна.")
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	other.mind_initialize()
	allocated += other.mind
	TEST_ASSERT(!other.mind.try_transfer_from(other, resident) && !resident.mind && other.mind && other.mind.current == other, "Во вложенный моб мозга вошла вторая личность.")
	original.organ_flags |= ORGAN_FAILING
	TEST_ASSERT(borg.dump_into_mmi() == device && person.current == resident && resident.stat == DEAD && !device.brain_check(require_client = FALSE), "Разборка оживила неисправный биологический мозг.")
	TEST_ASSERT(!device.signal_procs?[resident], "У свободного устройства осталась подписка на вход в шасси.")

/datum/unit_test/species_anatomy/silicon_failed_core/Run()
	var/mob/living/silicon/robot/borg = allocate(/mob/living/silicon/robot)
	QDEL_NULL(borg.mmi)
	var/obj/item/mmi/posibrain/device = allocate(/obj/item/mmi/posibrain, run_loc_floor_bottom_left, TRUE)
	TEST_ASSERT(device.dock_in_silicon(borg), "Не установлен позитронный мозг.")
	borg.mind_initialize()
	var/datum/mind/person = borg.mind
	allocated += person
	device.obj_integrity = device.max_integrity * device.integrity_failure
	TEST_ASSERT(borg.dump_into_mmi() == device && device.brainmob.stat == DEAD && person.current == device.brainmob && !device.is_core_intact(), "Выброс ошибочно оживил отключённую матрицу или потерял личность.")
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	donor.mind_initialize()
	allocated += donor.mind
	var/mob/living/silicon/ai/core = allocate(/mob/living/silicon/ai, run_loc_floor_bottom_left, null, donor)
	var/obj/item/mmi/stock = core.mmi
	TEST_ASSERT(istype(stock, /obj/item/mmi/posibrain) && stock.loc == core, "У обычного ИИ нет физического носителя.")
	stock.forceMove(run_loc_floor_top_right)
	TEST_ASSERT(!core.ai_mob_to_structure() && !QDELETED(core) && !core.mmi && core.mind && stock.loc == run_loc_floor_top_right, "После изъятия носителя разборка создала второй экземпляр.")

/datum/unit_test/species_anatomy/regenerative_life_reentry
	var/changes = 0
	var/brute_after_change
	var/toxins_after_change
	var/oxygen_after_change

/datum/unit_test/species_anatomy/regenerative_life_reentry/proc/replace_form(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	UnregisterSignal(body, COMSIG_CARBON_UPDATEHEALTH)
	body.set_species(/datum/species/human)
	changes++
	brute_after_change = body.getBruteLoss()
	toxins_after_change = body.getToxLoss()
	oxygen_after_change = body.getOxyLoss()

/datum/unit_test/species_anatomy/regenerative_life_reentry/Run()
	for(var/wetness in list(0, 4))
		var/mob/living/carbon/human/breathless = allocate(/mob/living/carbon/human)
		breathless.set_species(/datum/species/jelly)
		var/datum/species/jelly/old_jelly = breathless.dna.species
		ADD_TRAIT(breathless, TRAIT_NOBREATH, src)
		breathless.adjustBruteLoss(20)
		breathless.setOxyLoss(5, FALSE)
		breathless.losebreath = 7
		breathless.wet_stacks = wetness
		breathless.blood_volume = BLOOD_VOLUME_NORMAL
		var/changes_before = changes
		RegisterSignal(breathless, COMSIG_CARBON_UPDATEHEALTH, PROC_REF(replace_form))
		old_jelly.run_species_life(breathless)
		TEST_ASSERT(is_species(breathless, /datum/species/human) && changes == changes_before + 1, "Родительский spec_life не вызвал однократную смену вида при сбросе кислородного урона.")
		TEST_ASSERT(breathless.getBruteLoss() == brute_after_change && breathless.wet_stacks == wetness && breathless.losebreath == 7, "Желе продолжило регенерацию, высыхание или сброс дыхания после вложенной смены вида в родителе.")

	for(var/form_type in list(/datum/species/jelly, /datum/species/golem/alloy))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(form_type)
		var/datum/species/form = body.dna.species
		body.adjustBruteLoss(20)
		body.setToxLoss(10, forced = TRUE)
		body.setOxyLoss(10, FALSE)
		body.blood_volume = BLOOD_VOLUME_NORMAL
		var/changes_before = changes
		RegisterSignal(body, COMSIG_CARBON_UPDATEHEALTH, PROC_REF(replace_form))
		form.run_species_life(body)
		TEST_ASSERT(is_species(body, /datum/species/human) && changes == changes_before + 1, "Не выполнена однократная смена вида при регенерации [form_type].")
		TEST_ASSERT(body.getToxLoss() == toxins_after_change && body.getOxyLoss() == oxygen_after_change, "[form_type] продолжил лечение токсинов или кислородного урона после смены вида внутри лечения тканей.")
		form.run_species_life(body)
		TEST_ASSERT(body.getBruteLoss() == brute_after_change && body.getToxLoss() == toxins_after_change && body.getOxyLoss() == oxygen_after_change, "Прежний экземпляр [form_type] продолжил лечить уже чужое тело.")

/datum/unit_test/species_anatomy/diona_feeding/Run()
	var/mob/living/simple_animal/diona_nymph/nymph = allocate(/mob/living/simple_animal/diona_nymph)
	// Квантование реагентов до 0.001 оставляет погрешность float; допуск меньше этого кванта.
	var/nutrition_tolerance = 0.0001
	var/list/cases = list(
		list("reagents" = list(/datum/reagent/consumable/nutriment = 6), "nutrition" = 12),
		list("reagents" = list(/datum/reagent/consumable/nutriment/vitamin = 4), "nutrition" = 8),
		list("reagents" = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/water = 5), "nutrition" = 10),
		list("reagents" = list(/datum/reagent/consumable/nutriment = 0.75, /datum/reagent/consumable/nutriment/vitamin = 0.125, /datum/reagent/water = 5), "nutrition" = 1.75),
		list("reagents" = list(/datum/reagent/water = 5), "nutrition" = 2),
		list("reagents" = list(), "nutrition" = 2),
	)
	for(var/list/feeding_case as anything in cases)
		var/obj/item/reagent_containers/food/snacks/grown/apple/plant = allocate(/obj/item/reagent_containers/food/snacks/grown/apple)
		plant.reagents.clear_reagents()
		var/list/ingredients = feeding_case["reagents"]
		for(var/reagent_type in ingredients)
			plant.reagents.add_reagent(reagent_type, ingredients[reagent_type])
		nymph.set_nutrition(0)
		nymph.consume_plant(plant)
		var/expected_nutrition = feeding_case["nutrition"]
		TEST_ASSERT(abs(nymph.nutrition - expected_nutrition) < nutrition_tolerance, "Питание нимфы не соответствует объёму питательных реагентов: ожидалось [expected_nutrition], получено [nymph.nutrition], отклонение [nymph.nutrition - expected_nutrition].")
		TEST_ASSERT(QDELETED(plant), "Съеденное растение сохранилось и позволяет повторное питание.")
	var/obj/item/reagent_containers/food/snacks/grown/apple/last_plant = allocate(/obj/item/reagent_containers/food/snacks/grown/apple)
	last_plant.reagents.clear_reagents()
	last_plant.reagents.add_reagent(/datum/reagent/consumable/nutriment, 10)
	nymph.set_nutrition(499)
	nymph.consume_plant(last_plant)
	TEST_ASSERT_EQUAL(nymph.nutrition, 500, "Последняя порция должна довести нимфу до порога роста без переполнения.")
	TEST_ASSERT(QDELETED(last_plant), "Последняя порция питания не была израсходована.")
	var/obj/item/reagent_containers/food/snacks/grown/apple/refused_plant = allocate(/obj/item/reagent_containers/food/snacks/grown/apple)
	var/remaining_volume = refused_plant.reagents.total_volume
	nymph.consume_plant(refused_plant)
	TEST_ASSERT(!QDELETED(refused_plant) && refused_plant.reagents.total_volume == remaining_volume && nymph.nutrition == 500, "Сытая нимфа потратила корм или превысила запас для роста.")

/datum/unit_test/species_anatomy/teshari_nested_gain/proc/change_again(mob/living/carbon/human/body, datum/species/gained)
	SIGNAL_HANDLER
	if(istype(gained, /datum/species/mammal/teshari))
		body.set_species(/datum/species/human)

/datum/unit_test/species_anatomy/teshari_nested_gain/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.setMaxHealth(120)
	RegisterSignal(body, COMSIG_SPECIES_GAIN, PROC_REF(change_again))
	body.set_species(/datum/species/mammal/teshari)
	UnregisterSignal(body, COMSIG_SPECIES_GAIN)
	TEST_ASSERT(is_species(body, /datum/species/human), "Вложенный переход не вернул человеческий вид.")
	TEST_ASSERT_EQUAL(body.maxHealth, 120, "Завершённый вложенный переход получил ограничение здоровья отменённого тешари.")
	TEST_ASSERT(!body.has_movespeed_modifier(/datum/movespeed_modifier/teshari), "Отменённый тешари оставил ускорение новому виду.")
	TEST_ASSERT(!(/mob/living/carbon/human/proc/sonar_ping in body.verbs) && !(/mob/living/carbon/human/proc/hide in body.verbs), "Отменённый переход выдал человеку команды тешари.")

/datum/unit_test/species_anatomy/sonar_lifecycle/proc/begin_tracking(mob/living/carbon/human/body)
	var/atom/movable/screen/sonar_ping/marker = allocate(/atom/movable/screen/sonar_ping)
	body.track_sonar_markers(list(marker), body.getorganslot(ORGAN_SLOT_EARS), body.x, body.y, body.z)
	return marker

/datum/unit_test/species_anatomy/sonar_lifecycle/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/mammal/teshari)
	var/obj/item/organ/ears/ears = body.getorganslot(ORGAN_SLOT_EARS)
	var/atom/movable/screen/sonar_ping/marker = begin_tracking(body)
	var/update_timer = body.sonar_update_timer
	var/cleanup_timer = body.sonar_cleanup_timer
	ADD_TRAIT(body, TRAIT_DEAF, src)
	TEST_ASSERT(QDELETED(marker) && !body.sonar_markers && !body.sonar_ears_ref && !body.sonar_update_timer && !body.sonar_cleanup_timer, "Глухота не завершила сеанс сонара и не освободила его ресурсы.")
	TEST_ASSERT(isnull(timeleft(update_timer)) && isnull(timeleft(cleanup_timer)), "Глухота оставила активные таймеры сонара.")
	body.next_sonar_ping = 0
	body.sonar_ping()
	TEST_ASSERT_EQUAL(body.next_sonar_ping, 0, "Глухота до следующего Life не блокирует новый сеанс сонара.")
	REMOVE_TRAIT(body, TRAIT_DEAF, src)
	marker = begin_tracking(body)
	allocated += ears
	ears.Remove(TRUE)
	TEST_ASSERT(QDELETED(marker) && !body.sonar_markers && !body.sonar_ears_ref, "Извлечение слухового органа не завершило сеанс.")
	body.sonar_ping()
	TEST_ASSERT_EQUAL(body.next_sonar_ping, 0, "Отсутствие ушей не блокирует новый сеанс сонара.")
	TEST_ASSERT(ears.Insert(body, special = TRUE), "Не удалось вернуть слуховой орган после проверки извлечения.")
	ears.deaf = 2
	body.sonar_ping()
	TEST_ASSERT_EQUAL(body.next_sonar_ping, 0, "Временная глухота не блокирует сонар.")
	ears.restoreEars()
	body.sonar_ping()
	TEST_ASSERT(body.next_sonar_ping > world.time, "Восстановленный слуховой орган не позволяет снова пользоваться сонаром.")
	marker = begin_tracking(body)
	body.death()
	TEST_ASSERT(QDELETED(marker) && !body.sonar_markers, "Смерть не сняла маркеры сонара.")
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	other.set_species(/datum/species/mammal/teshari)
	marker = begin_tracking(other)
	SEND_SIGNAL(other, COMSIG_MOB_LOGOUT)
	TEST_ASSERT(QDELETED(marker) && !other.sonar_markers, "Выход клиента не снял маркеры сонара.")
	marker = begin_tracking(other)
	other.set_species(/datum/species/human)
	TEST_ASSERT(QDELETED(marker) && !other.sonar_markers, "Смена вида не завершила сеанс сонара.")
	TEST_ASSERT(!other.signal_procs?[other]?[COMSIG_LIVING_DEATH] && !other.signal_procs?[other]?[SIGNAL_TRAIT(TRAIT_DEAF)], "После завершения сонара остались его подписки.")
	marker = begin_tracking(other)
	qdel(other)
	TEST_ASSERT(QDELETED(marker), "Удаление тела оставило маркер сонара.")

/datum/unit_test/species_anatomy/diona_evolution/Run()
	var/mob/living/simple_animal/diona_nymph/nymph = allocate(/mob/living/simple_animal/diona_nymph)
	nymph.mind_initialize()
	var/datum/mind/person = nymph.mind
	allocated += person
	nymph.donors = list("A", "B", "C")
	nymph.set_nutrition(1000)
	nymph.get_language_holder().grant_language(/datum/language/draconic, ALL, LANGUAGE_ATOM)
	var/obj/item/storage/backpack/bag = allocate(/obj/item/storage/backpack)
	TEST_ASSERT(nymph.put_in_hands(bag), "Не удалось подготовить предмет в руке нимфы.")
	var/mob/living/carbon/human/host = allocate(/mob/living/carbon/human)
	host.set_species(/datum/species/diona)
	TEST_ASSERT(nymph.do_merge(host), "Нимфа не вошла в гештальт перед ростом.")
	var/alert_id = "nymph screen alert-[REF(nymph)]"
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	TEST_ASSERT(!nymph.evolve(), "Запрет переноса не остановил рост.")
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!QDELETED(nymph) && !nymph.mob_transforming && nymph.mind == person && person.current == nymph, "Отказ забрал личность или заблокировал нимфу.")
	TEST_ASSERT(nymph.loc == host && host.alerts[alert_id] && bag.loc == nymph && length(nymph.donors) == 3, "Отмена вывела нимфу из гештальта либо выбросила вещи или прогресс.")
	TEST_ASSERT(nymph.evolve(), "Повторная попытка роста после отказа не удалась.")
	var/mob/living/carbon/human/adult = person.current
	TEST_ASSERT(istype(adult) && adult != host && isdiona(adult), "Разум не перешёл в отдельную взрослую диону.")
	allocated += adult
	TEST_ASSERT(QDELETED(nymph) && !host.alerts[alert_id] && bag.loc == adult, "После роста осталось старое тело, его уведомление или потерялся рюкзак.")
	TEST_ASSERT(LANGUAGE_MIND in adult.get_language_holder().spoken_languages[/datum/language/draconic], "Выученный язык не закрепился за разумом взрослой дионы.")

/datum/unit_test/species_anatomy/diona_death/Run()
	var/mob/living/carbon/human/host = allocate(/mob/living/carbon/human)
	host.set_species(/datum/species/diona/pod)
	host.mind_initialize()
	var/datum/mind/person = host.mind
	allocated += person
	var/mob/living/simple_animal/diona_nymph/guest = allocate(/mob/living/simple_animal/diona_nymph)
	TEST_ASSERT(guest.do_merge(host), "Нимфа не вошла в диоморфа перед смертью.")
	var/turf/position = get_turf(host)
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	host.death()
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!QDELETED(host) && host.stat == DEAD && !host.mob_transforming && person.current == host && host.mind == person, "Запрет распада уничтожил гештальт или отделил личность.")
	TEST_ASSERT(guest.loc == host && !(locate(/mob/living/simple_animal/diona_nymph) in position), "При отказе распада отделилась вложенная или временная нимфа.")
	SEND_SIGNAL(host, COMSIG_CARBON_POST_DEATH, FALSE)
	var/count = 0
	for(var/mob/living/simple_animal/diona_nymph/child in position)
		if(child != guest)
			count++
			allocated += child
	TEST_ASSERT(guest.loc == position && count >= 2 && count <= 3, "Распад потерял гостя или нарушил число дочерних нимф.")
	TEST_ASSERT(istype(person.current, /mob/living/simple_animal/diona_nymph) && person.current != guest && person.current.mind == person && !host.mind, "Разум перешёл в чужую нимфу или остался на старом теле.")

/datum/unit_test/species_anatomy/replicapod/Run()
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	donor.mind_initialize()
	var/datum/mind/person = donor.mind
	allocated += person
	donor.add_faction("plants")
	donor.grant_factions(src, "slime")
	var/list/sample = donor.get_blood_data()
	var/list/features = donor.dna.features.Copy()
	features -= "mcolor"
	sample["features"] = features
	var/obj/machinery/hydroponics/constructable/tray = allocate(/obj/machinery/hydroponics/constructable)
	var/obj/item/seeds/replicapod/seed = allocate(/obj/item/seeds/replicapod, tray)
	tray.myseed = seed
	tray.harvest = TRUE
	seed.reagents.add_reagent(/datum/reagent/blood, 1, sample)
	TEST_ASSERT(seed.ready_for_harvest(tray) && seed.mind_ref?.resolve() == person, "Семя не получило образец в созревшем лотке.")
	TEST_ASSERT(!seed.eligible_source(person, donor), "Репликапод разрешил забрать разум из живого тела.")
	TEST_ASSERT(("plants" in seed.factions) && !("slime" in seed.factions), "Проба крови потеряла постоянную фракцию или запомнила временную.")
	var/mob/living/carbon/human/body = seed.create_pod_body(tray.loc)
	TEST_ASSERT(!QDELETED(body), "Подготовка растительного тела прервалась.")
	allocated += body
	TEST_ASSERT(istype(body.dna.species, /datum/species/pod) && !body.mind && !body.key && body.real_name == donor.real_name, "Личность заняла тело до завершения подготовки формы или потеряно имя.")
	TEST_ASSERT(body.dna.features["mcolor"] == body.dna.species.default_color && !seed.features["mcolor"] && !features["mcolor"], "Цвет растения изменил исходные признаки крови.")
	body.add_faction(seed.factions)
	body.set_species(/datum/species/human)
	TEST_ASSERT(("plants" in body.faction) && !("vines" in body.faction), "При снятии формы потеряны постоянные права или сохранились временные.")
	donor.death()
	TEST_ASSERT(seed.eligible_source(person, donor), "Образец перестал принадлежать умершему донору.")
	TEST_ASSERT(person.try_transfer_from(donor, body), "Не удалось сменить тело донора.")
	TEST_ASSERT(!seed.eligible_source(person, donor) && !seed.eligible_source(person, body), "Прежняя проба забирает разум из нового живого тела.")
	var/obj/item/seeds/wheat/other = allocate(/obj/item/seeds/wheat, tray)
	tray.myseed = other
	TEST_ASSERT(!length(seed.harvest_userless()) && tray.harvest && tray.myseed == other && !QDELETED(other), "Сбор прежнего семени израсходовал подменённое растение.")
	seed.forceMove(get_turf(tray))
	TEST_ASSERT(!seed.signal_procs?[tray]?[COMSIG_ATOM_ORBIT_BEGIN] && !seed.signal_procs?[tray]?[COMSIG_ATOM_ORBIT_END], "У снятого семени остались подписки на лоток.")

/datum/unit_test/species_anatomy/brain_snapshot
	var/mob/living/brain/substitute
	var/mob/living/brain/abandoned

/datum/unit_test/species_anatomy/brain_snapshot/proc/replace_recipient(mob/living/carbon/body, obj/item/organ/brain/brain, mob/living/brain/recipient)
	SIGNAL_HANDLER
	abandoned = recipient
	brain.brainmob = substitute

/datum/unit_test/species_anatomy/brain_snapshot/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	allocated += brain
	substitute = allocate(/mob/living/brain, brain)
	RegisterSignal(body, COMSIG_CARBON_BRAIN_SNAPSHOT, PROC_REF(replace_recipient))
	brain.Remove(TRUE)
	UnregisterSignal(body, COMSIG_CARBON_BRAIN_SNAPSHOT)
	TEST_ASSERT(body.mind == person && person.current == body && brain.brainmob == substitute && !substitute.mind && !QDELETED(substitute), "Обработчик снимка подменил получателя разума.")
	TEST_ASSERT(abandoned && QDELETED(abandoned), "После отмены остался временный получатель.")
	abandoned = null
	substitute = null

/datum/unit_test/species_anatomy/brain_snapshot/installed_source_change/proc/uninstall_source(mob/living/carbon/body, obj/item/organ/brain/brain, mob/living/brain/recipient)
	SIGNAL_HANDLER
	abandoned = recipient
	brain.Remove(TRUE, TRUE)
	brain.forceMove(run_loc_floor_top_right)

/datum/unit_test/species_anatomy/brain_snapshot/installed_source_change/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	allocated += brain
	RegisterSignal(body, COMSIG_CARBON_BRAIN_SNAPSHOT, PROC_REF(uninstall_source))
	brain.transfer_identity(body)
	UnregisterSignal(body, COMSIG_CARBON_BRAIN_SNAPSHOT)
	TEST_ASSERT(body.mind == person && person.current == body, "Снимок перенёс личность после изменения связи установленного мозга с телом.")
	TEST_ASSERT(!brain.owner && brain.loc == run_loc_floor_top_right && !brain.brainmob, "Отмена переноса затёрла новое местоположение мозга или оставила временного получателя.")
	TEST_ASSERT(abandoned && QDELETED(abandoned), "После изменения владельца мозга остался временный получатель.")
	abandoned = null

/datum/unit_test/species_anatomy/xeno_evolution/Run()
	var/mob/living/carbon/alien/humanoid/drone/body = allocate(/mob/living/carbon/alien/humanoid/drone, run_loc_floor_bottom_left)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/pen/swallowed = allocate(/obj/item/pen, body)
	body.add_to_stomach(swallowed)
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	TEST_ASSERT_NULL(body.alien_evolve(/mob/living/carbon/alien/humanoid/royal/praetorian), "Запрет переноса проигнорирован.")
	TEST_ASSERT(!QDELETED(body) && body.mind == person && person.current == body && !body.mob_transforming, "Отказ удалил дрона или заблокировал повторную попытку.")
	TEST_ASSERT(swallowed.loc == body && (swallowed in body.stomach_contents), "Отказ вытащил предмет из желудка дрона.")
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	var/mob/living/carbon/alien/humanoid/royal/praetorian/next_body = body.alien_evolve(/mob/living/carbon/alien/humanoid/royal/praetorian)
	TEST_ASSERT(istype(next_body) && QDELETED(body) && next_body.mind == person && person.current == next_body, "Новая каста не приняла исходную личность.")
	allocated += next_body
	TEST_ASSERT(swallowed.loc == next_body && (swallowed in next_body.stomach_contents), "При успешной эволюции потерян проглоченный предмет.")

/datum/unit_test/species_anatomy/temporary_form/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/effect/proc_holder/spell/targeted/shapeshift/spell = allocate(/obj/effect/proc_holder/spell/targeted/shapeshift)
	var/obj/effect/proc_holder/spell/targeted/shapeshift/other = allocate(/obj/effect/proc_holder/spell/targeted/shapeshift)
	spell.shapeshift_type = /mob/living/simple_animal/pet/dog/corgi
	body.AddSpell(spell)
	person.AddSpell(other)
	body.adjustBruteLoss(10)
	var/damage = body.getBruteLoss()
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	TEST_ASSERT(!spell.cast(list(body), body), "Вход проигнорировал запрет переноса.")
	TEST_ASSERT(body.loc == run_loc_floor_bottom_left && !body.mob_transforming && body.mind == person && spell.granted_to(body), "При отказе потеряны исходное тело или способность.")
	TEST_ASSERT_EQUAL(body.getBruteLoss(), damage, "Отменённый вход вылечил тело.")
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	var/obj/shapeshift_holder/holder = spell.cast(list(body), body)
	TEST_ASSERT(istype(holder) && body.loc == holder && body.mob_transforming, "Облик не сохранил исходное тело.")
	var/mob/living/shape = holder.shape
	allocated += shape
	var/datum/soullink/link = holder.slink
	TEST_ASSERT(shape.mind == person && person.current == shape && spell.granted_to(shape) && !(spell in person.spell_list), "Личность или способность не перешли к облику.")
	TEST_ASSERT(!other.cast(list(shape), shape), "Чужое заклинание вернуло тело другого источника.")
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	TEST_ASSERT(!spell.Restore(shape), "Запрет возврата проигнорирован.")
	TEST_ASSERT(!QDELETED(shape) && shape.mind == person && body.loc == holder && holder.slink == link && !QDELETED(link) && spell.granted_to(shape), "Отказ уничтожил форму или связь с телом.")
	TEST_ASSERT_EQUAL(body.getBruteLoss(), damage, "Отменённый возврат изменил здоровье тела.")
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(spell.Restore(shape), "Повторный возврат после снятия запрета не сработал.")
	TEST_ASSERT(body.mind == person && !body.mob_transforming && spell.granted_to(body) && other.granted_to(body), "При возврате потеряна личность или одна из способностей.")
	TEST_ASSERT(QDELETED(link) && QDELETED(holder) && QDELETED(shape), "Сохранились временные ссылки после возврата.")

/datum/unit_test/species_anatomy/temporary_form_loss/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	body.set_species(/datum/species/vampire)
	var/obj/effect/proc_holder/spell/targeted/shapeshift/bat/bat = locate() in body.mob_spell_list
	var/obj/effect/proc_holder/spell/targeted/shapeshift/bat/other = allocate(/obj/effect/proc_holder/spell/targeted/shapeshift/bat)
	body.AddSpell(other)
	TEST_ASSERT_NOTNULL(bat, "У вампира нет превращения.")
	var/obj/shapeshift_holder/holder = bat.cast(list(body), body)
	TEST_ASSERT_NOTNULL(holder, "Вампир не смог превратиться.")
	var/mob/living/shape = holder.shape
	allocated += shape
	body.set_species(/datum/species/human)
	TEST_ASSERT(bat.granted_to(shape) && bat.remove_on_restore && other.granted_to(body), "Смена вида отняла возможность возврата или чужое заклинание.")
	TEST_ASSERT(bat.Restore(shape) && QDELETED(bat) && other.granted_to(body) && !(bat in body.mob_spell_list), "Способности двух источников смешались при возврате.")
	var/datum/quirk/beastspirit/quirk = new(body, FALSE)
	quirk.post_add()
	var/obj/effect/proc_holder/spell/targeted/shapeshift/beast/beast = quirk.ability
	var/datum/action/innate/beastchange/choice = quirk.appearance_choice
	var/obj/effect/proc_holder/spell/targeted/shapeshift/beast/separate = allocate(/obj/effect/proc_holder/spell/targeted/shapeshift/beast)
	body.AddSpell(separate)
	var/mob/living/carbon/human/next_body = allocate(/mob/living/carbon/human)
	quirk.transfer_mob(next_body)
	TEST_ASSERT(choice.owner == next_body && beast.granted_to(next_body) && !(beast in body.mob_spell_list), "Перенос квирка оставил способность прежнему телу.")
	qdel(quirk)
	TEST_ASSERT(QDELETED(choice) && QDELETED(beast) && separate.granted_to(body) && !(beast in next_body.mob_spell_list), "Квирк снял чужое действие или оставил свои кнопки.")

/datum/unit_test/species_anatomy/temporary_form_cleanup/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/effect/proc_holder/spell/targeted/shapeshift/slimeform/spell = allocate(/obj/effect/proc_holder/spell/targeted/shapeshift/slimeform)
	spell.remove_on_restore = TRUE
	person.AddSpell(spell)
	var/obj/shapeshift_holder/holder = spell.cast(list(body), body)
	TEST_ASSERT_NOTNULL(holder, "Не удалось принять облик слайма.")
	var/mob/living/shape = holder.shape
	allocated += shape
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	qdel(shape)
	TEST_ASSERT(!QDELETED(shape) && !QDELETED(holder) && person.current == shape && spell.granted_to(shape), "Отказ возврата при удалении формы потерял личность или действие.")
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	qdel(shape)
	TEST_ASSERT(person.current == body && QDELETED(shape) && QDELETED(holder) && QDELETED(spell) && !(spell in person.spell_list), "При удалении временного слайма осталось одноразовое заклинание или потерян разум.")
	var/obj/effect/proc_holder/spell/targeted/shapeshift/second = allocate(/obj/effect/proc_holder/spell/targeted/shapeshift)
	second.shapeshift_type = /mob/living/simple_animal/pet/dog/corgi
	second.die_with_shapeshifted_form = FALSE
	body.AddSpell(second)
	holder = second.cast(list(body), body)
	TEST_ASSERT_NOTNULL(holder, "Повторный вход не создал форму.")
	shape = holder.shape
	allocated += shape
	shape.death()
	TEST_ASSERT(person.current == body && body.stat != DEAD && body.getStaminaLoss() > 0 && QDELETED(holder), "Гибель временного облика должна оглушить прежнее тело без его гибели.")

/datum/unit_test/species_anatomy/temporary_form_caster_deleted/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/effect/proc_holder/spell/targeted/shapeshift/spell = allocate(/obj/effect/proc_holder/spell/targeted/shapeshift)
	var/obj/effect/proc_holder/spell/targeted/shapeshift/other = allocate(/obj/effect/proc_holder/spell/targeted/shapeshift)
	spell.shapeshift_type = /mob/living/simple_animal/pet/dog/corgi
	body.AddSpell(spell)
	person.AddSpell(other)
	var/obj/shapeshift_holder/holder = spell.cast(list(body), body)
	TEST_ASSERT_NOTNULL(holder, "Не удалось подготовить удаление исходного тела.")
	var/mob/living/shape = holder.shape
	allocated += shape
	var/datum/soullink/shapeshift/link = holder.slink
	TEST_ASSERT(body.loc == holder && holder.loc == shape && link?.source == holder && spell.granted_to(shape) && other.granted_to(shape), "Форма не получила тело, связь или способности.")
	qdel(body)
	for(var/attempt in 1 to 5)
		if(QDELETED(holder))
			break
		sleep(world.tick_lag)
	TEST_ASSERT(QDELETED(body) && !body.loc && QDELETED(holder) && !holder.loc && QDELETED(link) && !link.source, "Удаление исходного тела не завершило очистку держателя и связи.")
	TEST_ASSERT(!QDELETED(shape) && shape.loc == run_loc_floor_bottom_left && shape.mind == person && person.current == shape, "Удаление исходного тела потеряло занятую форму или её личность.")
	TEST_ASSERT(QDELETED(spell) && !(spell in shape.mob_spell_list) && other.granted_to(shape), "При удалении тела перепутаны способности тела и разума.")

/datum/unit_test/species_anatomy/temporary_form_holder_deleted/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/effect/proc_holder/spell/targeted/shapeshift/spell = allocate(/obj/effect/proc_holder/spell/targeted/shapeshift)
	spell.shapeshift_type = /mob/living/simple_animal/pet/dog/corgi
	body.AddSpell(spell)
	var/obj/shapeshift_holder/holder = spell.cast(list(body), body)
	TEST_ASSERT_NOTNULL(holder, "Не удалось подготовить удаление держателя облика.")
	var/mob/living/shape = holder.shape
	allocated += shape
	var/datum/soullink/shapeshift/link = holder.slink
	TEST_ASSERT(body.loc == holder && holder.loc == shape && link?.source == holder && shape.mind == person && person.current == shape && spell.granted_to(shape), "Перед удалением держателя исходное тело или личность не перешли к форме.")
	qdel(holder)
	for(var/attempt in 1 to 5)
		if(QDELETED(shape))
			break
		sleep(world.tick_lag)
	TEST_ASSERT(!QDELETED(body) && body.loc == run_loc_floor_bottom_left && !body.mob_transforming && body.mind == person && person.current == body && spell.granted_to(body), "Удаление держателя не вернуло тело, личность или способность.")
	TEST_ASSERT(QDELETED(holder) && !holder.loc && QDELETED(link) && !link.source && QDELETED(shape) && !shape.loc, "При удалении держателя осталась пустая форма или временная связь.")

/datum/unit_test/species_anatomy/temporary_form_interrupted
	var/tried_holder = FALSE
	var/tried_bodies = FALSE

/datum/unit_test/species_anatomy/temporary_form_interrupted/proc/delete_holder(datum/mind/person, mob/living/target)
	SIGNAL_HANDLER
	if(!istype(target.loc, /obj/shapeshift_holder))
		return
	tried_holder = TRUE
	qdel(target.loc)

/datum/unit_test/species_anatomy/temporary_form_interrupted/proc/delete_bodies(datum/mind/person, mob/living/target, mob/living/previous)
	SIGNAL_HANDLER
	tried_bodies = TRUE
	qdel(previous)
	qdel(target)

/datum/unit_test/species_anatomy/temporary_form_interrupted/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/effect/proc_holder/spell/targeted/shapeshift/spell = allocate(/obj/effect/proc_holder/spell/targeted/shapeshift)
	spell.shapeshift_type = /mob/living/simple_animal/pet/dog/corgi
	body.AddSpell(spell)
	var/obj/shapeshift_holder/holder = spell.cast(list(body), body)
	TEST_ASSERT_NOTNULL(holder, "Не удалось подготовить прерывание возврата.")
	var/mob/living/shape = holder.shape
	allocated += shape
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(delete_holder))
	RegisterSignal(person, COMSIG_MIND_TRANSFER, PROC_REF(delete_bodies))
	qdel(holder)
	UnregisterSignal(person, list(COMSIG_PRE_MIND_TRANSFER, COMSIG_MIND_TRANSFER))
	TEST_ASSERT(tried_holder && tried_bodies, "Вложенное удаление не дошло до обоих этапов переноса.")
	TEST_ASSERT(!QDELETED(body) && body.loc == run_loc_floor_bottom_left && !body.mob_transforming && body.mind == person && person.current == body && spell.granted_to(body), "Вложенное удаление во время возврата потеряло тело, личность или способность.")
	TEST_ASSERT(QDELETED(holder) && QDELETED(shape) && !holder.loc && !shape.loc, "После вложенного удаления остались держатель или пустая форма.")

/datum/unit_test/species_anatomy/temporary_form_displaced/Run()
	// Выход из Мансуса перемещает исходное тело и новую форму прямо в обработчике переноса разума.
	var/list/fixture = make_mansus_fixture()
	var/mob/living/carbon/human/body = fixture["victim"]
	var/datum/mind/person = fixture["soul"]
	var/datum/heretic_mansus_visit/visit = fixture["visit"]
	var/turf/destination = visit.return_turf
	var/obj/effect/proc_holder/spell/targeted/shapeshift/spell = allocate(/obj/effect/proc_holder/spell/targeted/shapeshift)
	spell.shapeshift_type = /mob/living/simple_animal/pet/dog/corgi
	body.AddSpell(spell)
	var/obj/shapeshift_holder/holder = spell.cast(list(body), body)
	var/mob/living/shape = person.current
	if(!QDELETED(shape) && shape != body)
		allocated += shape
	TEST_ASSERT(QDELETED(visit) && !QDELETED(shape) && shape != body && shape.mind == person && shape.loc == destination, "Переход в новую форму не завершил посещение Мансуса с сохранением разума.")
	TEST_ASSERT(!QDELETED(holder) && holder.shape == shape && holder.loc == shape && body.loc == holder && body.mob_transforming && spell.granted_to(shape), "Высадка на общем тайле разорвала связь временной формы с телом или лишила её возврата.")
	TEST_ASSERT(spell.Restore(shape) && body.mind == person && person.current == body && body.loc == destination && !body.mob_transforming && spell.granted_to(body), "После выхода из Мансуса не удалось вернуться в исходное тело.")
	TEST_ASSERT(QDELETED(holder) && QDELETED(shape), "После возврата из Мансуса остались держатель или временная форма.")

/datum/unit_test/species_anatomy/temporary_form_reclaimed/proc/occupy_shape(datum/mind/person, mob/living/target, mob/living/previous)
	SIGNAL_HANDLER
	if(!QDELETED(previous) && !previous.mind)
		previous.mind_initialize()
		allocated += previous.mind

/datum/unit_test/species_anatomy/temporary_form_reclaimed/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/effect/proc_holder/spell/targeted/shapeshift/spell = allocate(/obj/effect/proc_holder/spell/targeted/shapeshift)
	spell.shapeshift_type = /mob/living/simple_animal/pet/dog/corgi
	body.AddSpell(spell)
	var/obj/shapeshift_holder/holder = spell.cast(list(body), body)
	TEST_ASSERT_NOTNULL(holder, "Не удалось подготовить смену владельца освобождаемой формы.")
	var/mob/living/shape = holder.shape
	allocated += shape
	RegisterSignal(person, COMSIG_MIND_TRANSFER, PROC_REF(occupy_shape))
	qdel(shape)
	UnregisterSignal(person, COMSIG_MIND_TRANSFER)
	TEST_ASSERT(!QDELETED(shape) && shape.mind && shape.mind != person && shape.mind.current == shape && shape.loc == run_loc_floor_bottom_left, "Возврат уничтожил форму, занятую новым владельцем.")
	TEST_ASSERT(!QDELETED(body) && body.mind == person && person.current == body && body.loc == run_loc_floor_bottom_left && !body.mob_transforming, "Новая личность формы заперла прежнего владельца в держателе.")
	TEST_ASSERT(QDELETED(holder) && spell.granted_to(body) && !(spell in shape.mob_spell_list), "Прежняя связь или способность осталась у нового владельца формы.")

/datum/unit_test/species_anatomy/temporary_form_nullspace/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/effect/proc_holder/spell/targeted/shapeshift/spell = allocate(/obj/effect/proc_holder/spell/targeted/shapeshift)
	spell.shapeshift_type = /mob/living/simple_animal/pet/dog/corgi
	body.AddSpell(spell)
	var/obj/shapeshift_holder/holder = spell.cast(list(body), body)
	TEST_ASSERT_NOTNULL(holder, "Не удалось подготовить возврат вне карты.")
	var/mob/living/shape = holder.shape
	allocated += shape
	shape.moveToNullspace()
	qdel(holder)
	TEST_ASSERT(!QDELETED(holder) && !QDELETED(body) && body.loc == holder && body.mob_transforming && !get_turf(shape) && shape.mind == person && person.current == shape && spell.granted_to(shape), "Без тайла обычное удаление держателя потеряло тело или возможность повторить возврат.")
	shape.forceMove(run_loc_floor_top_right)
	TEST_ASSERT(spell.Restore(shape) && QDELETED(holder) && QDELETED(shape) && body.loc == run_loc_floor_top_right && body.mind == person && spell.granted_to(body), "После появления тайла повторный возврат не восстановил тело.")
	holder = spell.cast(list(body), body)
	TEST_ASSERT_NOTNULL(holder, "Не удалось подготовить принудительное удаление вне карты.")
	shape = holder.shape
	allocated += shape
	shape.moveToNullspace()
	qdel(holder, force = TRUE)
	TEST_ASSERT(QDELETED(holder) && !QDELETED(body) && !body.loc && !body.mob_transforming && spell.granted_to(body), "Принудительная очистка вне карты уничтожила сохранённое тело или его способность.")
	TEST_ASSERT(!QDELETED(shape) && shape.mind == person && person.current == shape && !(spell in shape.mob_spell_list), "Принудительное удаление держателя перепутало владельцев разума и способности.")

/datum/unit_test/species_anatomy/corgium/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/clothing/head/collectable/chef/hat = allocate(/obj/item/clothing/head/collectable/chef)
	TEST_ASSERT(body.equip_to_slot_if_possible(hat, ITEM_SLOT_HEAD), "Не удалось надеть шляпу перед превращением.")
	body.reagents.add_reagent(/datum/reagent/corgium, 10)
	var/datum/reagent/corgium/dose = body.reagents.get_reagent(/datum/reagent/corgium)
	TEST_ASSERT_NOTNULL(dose, "Не удалось создать дозу препарата.")
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	dose.on_mob_metabolize(body)
	TEST_ASSERT(body.head == hat && hat.loc == body && person.current == body && !body.mob_transforming, "Отказ превращения снял шляпу или отнял тело.")
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	dose.on_mob_metabolize(body)
	var/obj/shapeshift_holder/corgium/holder = body.loc
	TEST_ASSERT(istype(holder), "Препарат не создал держатель облика.")
	var/mob/living/simple_animal/pet/dog/corgi/dog = holder.shape
	allocated += dog
	TEST_ASSERT(!body.head && dog.inventory_head == hat && hat.loc == dog && person.current == dog, "Шляпа или личность осталась у исходного тела.")
	var/datum/weakref/old_dose = WEAKREF(dose)
	body.reagents.remove_reagent(dose.type, INFINITY)
	body.reagents.add_reagent(/datum/reagent/corgium, 3)
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	holder.expire(old_dose)
	TEST_ASSERT(holder.retry?.owner == dog && dog.inventory_head == hat && person.current == dog && body.loc == holder, "После запрета нет повторного возврата из корги.")
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	var/datum/action/innate/return_to_body/retry = holder.retry
	retry.Activate()
	TEST_ASSERT(QDELETED(retry) && QDELETED(dog) && QDELETED(holder) && body.mind == person && !body.mob_transforming, "Повторный возврат из корги не освободил временные объекты.")
	TEST_ASSERT(body.head == hat && hat.loc == body && body.reagents.has_reagent(/datum/reagent/corgium, 3), "Потеряна шляпа или удалена чужая доза.")
