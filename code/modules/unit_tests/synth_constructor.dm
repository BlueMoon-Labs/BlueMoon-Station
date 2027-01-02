/datum/unit_test/synth_constructor_hardware/proc/prepare_constructor()
	var/obj/machinery/synth_constructor/constructor = allocate(/obj/machinery/synth_constructor)
	constructor.loaded_parts[BODY_ZONE_HEAD] = allocate(/obj/item/bodypart/head/robot/ipc, constructor)
	constructor.loaded_parts[BODY_ZONE_CHEST] = allocate(/obj/item/bodypart/chest/robot/ipc, constructor)
	constructor.loaded_parts["heart"] = allocate(/obj/item/organ/heart/ipc, constructor)
	constructor.loaded_parts["lungs"] = allocate(/obj/item/organ/lungs/ipc, constructor)
	constructor.loaded_parts["liver"] = allocate(/obj/item/organ/liver/ipc, constructor)
	constructor.loaded_parts["eyes"] = allocate(/obj/item/organ/eyes/ipc, constructor)
	constructor.loaded_parts["ears"] = allocate(/obj/item/organ/ears/ipc, constructor)
	constructor.loaded_parts["tongue"] = allocate(/obj/item/organ/tongue/robot/ipc, constructor)
	constructor.stored_metal = constructor.material_capacity
	constructor.stored_glass = constructor.material_capacity
	constructor.stored_plastic = constructor.material_capacity
	constructor.set_machine_stat(0)
	return constructor

// Сборка с загруженным мозгом и аккумулятором должна сохранить оба предмета и личность.
/datum/unit_test/synth_constructor_hardware/Run()
	var/obj/machinery/synth_constructor/constructor = prepare_constructor()
	TEST_ASSERT_EQUAL(length(constructor.get_required_assembly_problems()), 0, "Штатная сборка IPC не требует отдельного желудка, ядра или аккумулятора.")

	var/obj/item/mmi/posibrain/core = allocate(/obj/item/mmi/posibrain, constructor, TRUE)
	core.brainmob = new(core)
	core.brainmob.container = core
	core.brainmob.mind_initialize()
	var/datum/mind/resident = core.brainmob.mind
	allocated += resident
	constructor.cognitive_core_part = core
	var/obj/item/stock_parts/cell/cell = allocate(/obj/item/stock_parts/cell/super, constructor)
	cell.charge = round(cell.maxcharge / 3)
	var/initial_charge = cell.charge
	constructor.loaded_cell = cell
	TEST_ASSERT(constructor.start_assembly(null, "Test IPC", constructor.get_default_screen()), "Конструктор не начал сборку.")
	TEST_ASSERT(constructor.finish_assembly(constructor.active_assembly), "Конструктор не завершил сборку.")
	var/mob/living/carbon/human/assembled = astype(resident.current, /mob/living/carbon/human)
	TEST_ASSERT_NOTNULL(assembled, "Сборка не перенесла сознание в IPC.")
	allocated += assembled
	TEST_ASSERT_EQUAL(assembled.consciousness_carrier, core, "Конструктор подменил позитронный мозг.")
	TEST_ASSERT(!assembled.carrier_granted_by_species, "Загруженное ядро ошибочно помечено как выданное видом.")
	TEST_ASSERT_EQUAL(core.loc, assembled, "Позитронный мозг не установлен в шасси.")
	TEST_ASSERT_NULL(core.brainmob, "После переноса в мозге остался второй носитель личности.")
	TEST_ASSERT_EQUAL(assembled.get_anatomy_item(ORGAN_SLOT_POWER_CELL), cell, "Конструктор подменил батарею.")
	TEST_ASSERT_EQUAL(cell.charge, initial_charge, "Сборка изменила заряд батареи.")
	TEST_ASSERT_NULL(assembled.getorganslot(ORGAN_SLOT_BRAIN), "В шасси появился орган-обёртка мозга.")
	TEST_ASSERT_NULL(assembled.getorganslot(ORGAN_SLOT_STOMACH), "В шасси появился орган-обёртка батареи.")
	TEST_ASSERT_NULL(constructor.cognitive_core_part, "Конструктор сохранил ссылку на установленный мозг.")
	TEST_ASSERT_NULL(constructor.loaded_cell, "Конструктор сохранил ссылку на установленную батарею.")
	TEST_ASSERT_EQUAL(length(assembled.bodyparts), 2, "Без загруженных рук и ног шасси получило лишние конечности.")
	var/capabilities = SEND_SIGNAL(assembled, COMSIG_LIVING_POWER_CAPABILITIES)
	TEST_ASSERT(!(capabilities & POWER_CAP_CORD) && !assembled.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), "На отсутствующей руке остался кабель.")
	TEST_ASSERT(capabilities & POWER_CAP_CABLE, "Отсутствующая рука лишила батарею возможности принять внешнее питание.")

/datum/unit_test/synth_constructor_hardware/modules/Run()
	var/obj/machinery/synth_constructor/constructor = prepare_constructor()
	var/obj/item/bodypart/arm = allocate(/obj/item/bodypart/l_arm/robot, constructor)
	var/obj/item/organ/generator = allocate(/obj/item/organ/biogenerator, constructor)
	constructor.loaded_parts[BODY_ZONE_L_ARM] = arm
	constructor.loaded_parts["stomach"] = generator
	var/obj/item/organ/cyberimp/arm/right = allocate(/obj/item/organ/cyberimp/arm/flash, constructor)
	var/obj/item/organ/cyberimp/arm/left = allocate(/obj/item/organ/cyberimp/arm/flash, constructor)
	left.set_arm_zone(BODY_ZONE_L_ARM)
	var/obj/item/implant/tracking/tracker = allocate(/obj/item/implant/tracking, constructor)
	constructor.loaded_implants = list(right, left, tracker)
	TEST_ASSERT_EQUAL(length(constructor.get_missing_optional_parts()), 3, "Предупреждение не совпадает с комплектацией.")
	TEST_ASSERT(constructor.start_assembly(null, "Test IPC", constructor.get_default_screen()), "Не удалось начать сборку с одной рукой.")
	TEST_ASSERT(constructor.finish_assembly(constructor.active_assembly), "Не удалось собрать шасси с одной рукой.")
	var/mob/living/carbon/human/shell = arm.owner
	TEST_ASSERT_NOTNULL(shell, "Конструктор не установил загруженную руку.")
	allocated += shell
	var/obj/effect/mob_spawn/human/synth_shell/spawner = locate() in get_turf(shell)
	TEST_ASSERT(spawner?.target_shell == shell && spawner.can_latejoin(), "Сборка без загруженного ядра не создала доступную роль.")
	allocated += spawner
	TEST_ASSERT_EQUAL(shell.get_bodypart(BODY_ZONE_L_ARM), arm, "Установлена другая рука.")
	TEST_ASSERT(!shell.get_bodypart(BODY_ZONE_R_ARM) && !shell.get_bodypart(BODY_ZONE_R_LEG) && !shell.get_bodypart(BODY_ZONE_L_LEG), "Шасси получило незагруженные конечности.")
	TEST_ASSERT_EQUAL(shell.getorganslot(ORGAN_SLOT_BIOGENERATOR), generator, "Биогенератор не установлен.")
	TEST_ASSERT(istype(shell.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), /obj/item/organ/cyberimp/arm/power_cord), "Генератор или имплант вытеснил кабель.")
	TEST_ASSERT(tracker.imp_in == shell && !(tracker in constructor.loaded_implants), "Совместимый имплант не установлен.")
	TEST_ASSERT(right.loc == constructor && !right.owner && (right in constructor.loaded_implants), "Имплант отсутствующей руки потерян.")
	TEST_ASSERT(left.loc == constructor && !left.owner && (left in constructor.loaded_implants), "Имплант занятой руки потерян.")

/datum/unit_test/synth_constructor_hardware/cancellation/Run()
	var/obj/machinery/synth_constructor/constructor = prepare_constructor()
	constructor.panel_open = TRUE
	TEST_ASSERT(!constructor.start_assembly(), "Сборка началась с открытой панелью.")
	constructor.panel_open = FALSE
	TEST_ASSERT(constructor.start_assembly(), "Не удалось начать сборку.")
	var/datum/synth_assembly/first = constructor.active_assembly
	TEST_ASSERT(!constructor.start_assembly() && constructor.active_assembly == first, "Второй запуск подменил заказ.")
	constructor.set_machine_stat(NOPOWER)
	TEST_ASSERT(QDELETED(first) && !constructor.active_assembly && !constructor.start_assembly(), "Отключение питания не остановило сборку.")
	constructor.set_machine_stat(0)
	TEST_ASSERT(constructor.start_assembly(), "Не удалось перезапустить сборку после восстановления питания.")
	var/datum/synth_assembly/second = constructor.active_assembly
	TEST_ASSERT(!constructor.finish_assembly(first) && constructor.active_assembly == second, "Старый таймер завершил новый заказ.")
	var/obj/item/heart = constructor.loaded_parts["heart"]
	heart.forceMove(run_loc_floor_bottom_left)
	TEST_ASSERT(!constructor.active_assembly && !constructor.loaded_parts["heart"] && !constructor.start_assembly(), "После изъятия насоса остался устаревший заказ.")
	heart.forceMove(constructor)
	constructor.loaded_parts["heart"] = heart
	var/obj/item/bodypart/head/head = constructor.loaded_parts[BODY_ZONE_HEAD]
	var/obj/item/mmi/posibrain/foreign = allocate(/obj/item/mmi/posibrain, head, TRUE)
	TEST_ASSERT(!constructor.start_assembly(), "Допущена сборка с посторонним носителем внутри головы.")
	foreign.forceMove(constructor)
	constructor.cognitive_core_part = foreign
	TEST_ASSERT(constructor.start_assembly(), "Исправный комплект не принят повторно.")
	var/datum/synth_assembly/last = constructor.active_assembly
	var/turf/output = get_turf(constructor)
	qdel(constructor)
	TEST_ASSERT(QDELETED(last) && foreign.loc == output && head.loc == output && heart.loc == output, "Удаление машины не сохранило предметы или оставило активный заказ.")

/datum/unit_test/synth_constructor_hardware/rollback/proc/block_transfer()
	SIGNAL_HANDLER
	return COMPONENT_STOP_MIND_TRANSFER

/datum/unit_test/synth_constructor_hardware/rollback/Run()
	for(var/core_type in list(/obj/item/mmi, /obj/item/mmi/posibrain))
		var/obj/machinery/synth_constructor/constructor = prepare_constructor()
		var/obj/item/mmi/core
		if(core_type == /obj/item/mmi)
			core = allocate(core_type, constructor)
			core.brain = new(core)
		else
			core = allocate(core_type, constructor, TRUE)
		core.brainmob = new(core)
		core.brainmob.container = core
		core.brainmob.set_stat(CONSCIOUS)
		core.brainmob.mind_initialize()
		var/obj/item/organ/brain/original = core.brain
		var/mob/living/brain/occupant = core.brainmob
		var/datum/mind/resident = occupant.mind
		allocated += resident
		constructor.cognitive_core_part = core
		var/obj/item/stock_parts/cell/cell = allocate(/obj/item/stock_parts/cell/super, constructor)
		cell.charge = round(cell.maxcharge / 3)
		var/stored_charge = cell.charge
		constructor.loaded_cell = cell
		var/list/parts = constructor.loaded_parts.Copy()
		var/obj/item/bodypart/head/head = parts[BODY_ZONE_HEAD]
		var/head_name = head.name
		RegisterSignal(resident, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
		TEST_ASSERT(constructor.start_assembly(), "Не удалось начать сборку с [core_type].")
		TEST_ASSERT(!constructor.finish_assembly(constructor.active_assembly), "Конструктор проигнорировал запрет переноса из [core_type].")
		UnregisterSignal(resident, COMSIG_PRE_MIND_TRANSFER)
		TEST_ASSERT(!constructor.active_assembly && !constructor.assemblies_built, "Неудачный заказ зачтён или не отменён.")
		TEST_ASSERT(constructor.stored_metal == constructor.material_capacity && constructor.stored_glass == constructor.material_capacity && constructor.stored_plastic == constructor.material_capacity, "При отмене списаны материалы.")
		TEST_ASSERT(core.loc == constructor && constructor.cognitive_core_part == core && core.brainmob == occupant && resident.current == occupant && occupant.loc == core && occupant.container == core, "Отмена нарушила владение [core_type] или личностью.")
		TEST_ASSERT(cell.loc == constructor && constructor.loaded_cell == cell && cell.charge == stored_charge, "Отмена изменила ячейку или её заряд.")
		TEST_ASSERT_EQUAL(head.name, head_name, "Возвращённая голова получила имя временной оболочки.")
		for(var/id in parts)
			var/obj/item/part = parts[id]
			TEST_ASSERT(constructor.loaded_parts[id] == part && part.loc == constructor, "После отказа потеряна деталь [id].")
		TEST_ASSERT(constructor.start_assembly(null, "Test IPC") && constructor.finish_assembly(constructor.active_assembly), "Повторная сборка после отмены не прошла.")
		var/mob/living/carbon/human/shell = astype(resident.current, /mob/living/carbon/human)
		TEST_ASSERT(shell && shell.get_anatomy_item(ORGAN_SLOT_POWER_CELL) == cell && constructor.assemblies_built == 1, "Сборка после отмены потеряла личность или батарею.")
		TEST_ASSERT(shell.consciousness_carrier == core && core.loc == shell && !constructor.cognitive_core_part, "После отмены конструктор подменил [core_type].")
		if(original)
			TEST_ASSERT(core.brain == original && original.loc == core && core.has_resident(occupant, shell) && !occupant.mind, "Сборка подменила мозг или оставила второго владельца.")
		allocated += shell

/datum/unit_test/synth_constructor_mmi/Run()
	var/obj/machinery/synth_constructor/constructor = allocate(/obj/machinery/synth_constructor)
	var/mob/living/carbon/human/shell = allocate(/mob/living/carbon/human)
	shell.set_species(/datum/species/ipc/hk/hk50)
	var/obj/item/stock_core = shell.consciousness_carrier
	TEST_ASSERT(istype(stock_core, /obj/item/mmi/posibrain), "Шасси HK не получило штатный позитронный мозг.")
	var/obj/item/mmi/mmi = allocate(/obj/item/mmi, constructor)
	constructor.cognitive_core_part = mmi
	TEST_ASSERT(!constructor.install_cognitive_core(shell), "Пустой ММИ ошибочно принят за позитронный мозг.")
	TEST_ASSERT_EQUAL(shell.consciousness_carrier, stock_core, "Отказ установки удалил штатное ядро.")
	mmi.brain = new(mmi)
	mmi.brainmob = new(mmi)
	mmi.brainmob.container = mmi
	mmi.brainmob.mind_initialize()
	var/mob/living/brain/occupant = mmi.brainmob
	var/datum/dna/stored/original_dna = occupant.stored_dna
	var/obj/item/organ/brain/original = mmi.brain
	TEST_ASSERT(!constructor.install_cognitive_core(shell), "ММИ с мёртвым мозгом допущен к сборке.")
	occupant.set_stat(CONSCIOUS)
	original.brain_death = TRUE
	TEST_ASSERT(!constructor.cognitive_core_can_be_assembled(mmi), "Конструктор обошёл необратимое повреждение мозга.")
	original.brain_death = FALSE
	original.setOrganDamage(14.5)
	TEST_ASSERT(!constructor.cognitive_core_spawns_ghost_role(mmi), "Обычный ММИ предложен призраку.")
	var/datum/mind/resident = mmi.brainmob.mind
	allocated += resident
	RegisterSignal(resident, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	TEST_ASSERT(!constructor.install_cognitive_core(shell), "Конструктор проигнорировал запрет переноса личности.")
	UnregisterSignal(resident, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT_EQUAL(shell.consciousness_carrier, stock_core, "При отмене переноса шасси потеряло штатный мозг.")
	TEST_ASSERT(shell.carrier_granted_by_species, "После отмены переноса потерян признак штатного носителя.")
	TEST_ASSERT_EQUAL(constructor.cognitive_core_part, mmi, "При отмене переноса потерян ММИ.")
	TEST_ASSERT_EQUAL(resident.current, mmi.brainmob, "При отмене переноса ММИ потерял личность.")
	TEST_ASSERT_EQUAL(mmi.brainmob.loc, mmi, "После отмены переноса носитель личности остался вне ММИ.")
	TEST_ASSERT_EQUAL(mmi.brainmob.container, mmi, "После отмены переноса не восстановлена связь с ММИ.")
	TEST_ASSERT(constructor.install_cognitive_core(shell), "Не удалось перенести сознание из ММИ.")
	TEST_ASSERT_EQUAL(resident.current, shell, "Оболочка не получила личность из ММИ.")
	TEST_ASSERT(shell.consciousness_carrier == mmi && mmi.loc == shell && !shell.carrier_granted_by_species, "ММИ подменён штатным предметом.")
	TEST_ASSERT(QDELETED(stock_core) && !constructor.cognitive_core_part && !shell.getorganslot(ORGAN_SLOT_BRAIN), "Сборка оставила второй мозг или ссылку в лотке.")
	TEST_ASSERT(mmi.has_resident(occupant, shell) && !occupant.mind && mmi.brain == original && original.loc == mmi && !original.owner && original.linked_body == shell, "ММИ потерял вложенный орган или его подключение.")
	TEST_ASSERT(!mmi.eject_brain() && !mmi.transfer_identity(shell), "Подключённый ММИ позволил вынуть мозг или подменить ДНК.")
	TEST_ASSERT(shell.has_brain_in_bodypart(BODY_ZONE_CHEST) && shell.get_brain_name() == "ММИ с мозгом", "Установленный ММИ не распознан в груди.")
	TEST_ASSERT(shell.supports_brain_operation(BRAIN_OP_SURGERY) && shell.supports_brain_operation(BRAIN_OP_REBOOT) && !shell.supports_brain_operation(BRAIN_OP_REPAIR) && !shell.supports_brain_operation(BRAIN_OP_NECROSIS), "ММИ получил лишние операции или потерял доступ к лечению мозга.")
	var/integrity = mmi.obj_integrity
	shell.adjustAllOrganLoss(0.75)
	TEST_ASSERT(original.damage == 15.25 && shell.getOrganLoss(ORGAN_SLOT_BRAIN) == 15.25 && mmi.obj_integrity == integrity, "Массовый урон затронул корпус или дважды повредил мозг.")
	shell.status_flags |= GODMODE
	shell.adjustOrganLoss(ORGAN_SLOT_BRAIN, 30)
	mmi.take_damage(10, sound_effect = FALSE)
	shell.status_flags &= ~GODMODE
	TEST_ASSERT(original.damage == 15.25 && mmi.obj_integrity == integrity, "Защита не распространилась на мозг или ММИ.")
	var/datum/brain_trauma/unit_test_counter/trauma = shell.gain_trauma(/datum/brain_trauma/unit_test_counter, TRAUMA_RESILIENCE_ABSOLUTE)
	TEST_ASSERT(trauma?.brain == original && trauma.owner == shell, "Травма не связана с мозгом в интерфейсе.")
	shell.dispatch_life_function(COMSIG_CARBON_BRAIN_TRAUMAS, 2, 1)
	TEST_ASSERT_EQUAL(trauma.life_ticks, 1, "Травма мозга в ММИ не получила ровно один вызов Life.")
	var/list/scan = request_medical_scan(shell, shell, MEDICAL_SCAN_BRIEF)
	TEST_ASSERT_EQUAL(scan["brainDamage"], original.damage, "Краткий опрос не получил повреждения мозга.")
	scan = medical_scan_results(shell, shell, TRUE)
	var/rows = 0
	for(var/list/entry as anything in scan["organs"])
		if(entry["name"] == shell.get_brain_name() && entry["damage"] == original.damage)
			rows++
	TEST_ASSERT(rows == 1 && findtext(scan["report"], trauma.scan_desc), "Полный отчёт потерял травму, подменил или удвоил ММИ.")
	RegisterSignal(resident, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	TEST_ASSERT_NULL(shell.remove_consciousness_carrier(), "Запрет извлечения ММИ проигнорирован.")
	UnregisterSignal(resident, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(shell.consciousness_carrier == mmi && resident.current == shell && !occupant.mind && trauma.owner == shell, "Отмена извлечения разорвала сопряжение с ММИ.")
	for(var/species_type in list(/datum/species/android, /datum/species/spectrebot, /datum/species/synthliz, /datum/species/mammal/synthetic, /datum/species/ipc))
		shell.set_species(species_type)
		var/zone = species_type == /datum/species/ipc ? BODY_ZONE_CHEST : BODY_ZONE_HEAD
		TEST_ASSERT(shell.has_brain_in_bodypart(zone) && shell.consciousness_carrier == mmi && mmi.brain == original && original.damage == 15.25 && resident.current == shell, "Смена на [species_type] потеряла ММИ, его место, повреждения или личность.")
	TEST_ASSERT(shell.remove_consciousness_carrier() == mmi && !shell.mind && resident.current == occupant && occupant.mind == resident, "Извлечение не вернуло управление тому же мозгу.")
	TEST_ASSERT(!original.linked_body && !trauma.owner && !shell.get_trauma_brain() && !LAZYACCESS(shell.comp_lookup, COMSIG_CARBON_QUERY_TRAUMA_BRAIN), "Снятый ММИ сохранил подписки или действие травмы.")
	TEST_ASSERT(occupant.stored_dna == original_dna && mmi.brain == original && original.loc == mmi && (original.organ_flags & ORGAN_FROZEN), "Извлечение заменило ДНК или вынуло мозг из ММИ.")
	TEST_ASSERT(shell.install_consciousness_carrier(mmi) && resident.current == shell && trauma.owner == shell, "Повторная установка не восстановила личность и травмы.")
	TEST_ASSERT(shell.remove_consciousness_carrier() == mmi && mmi.eject_brain(), "Мозг нельзя извлечь отдельно после отключения ММИ.")
	allocated += original
	TEST_ASSERT(!mmi.brain && !mmi.brainmob && original.brainmob == occupant && occupant.loc == original && !occupant.container && resident.current == occupant && !(original.organ_flags & ORGAN_FROZEN), "Разборка ММИ потеряла мозг или его личность.")

/datum/unit_test/synth_constructor_mmi/proc/block_transfer()
	SIGNAL_HANDLER
	return COMPONENT_STOP_MIND_TRANSFER

/datum/unit_test/synth_constructor_vacant_shell/Run()
	var/obj/machinery/synth_constructor/constructor = allocate(/obj/machinery/synth_constructor)
	var/mob/living/carbon/human/shell = allocate(/mob/living/carbon/human)
	shell.set_species(/datum/species/ipc)
	var/obj/item/mmi/posibrain/core = allocate(/obj/item/mmi/posibrain, constructor, TRUE)
	constructor.cognitive_core_part = core
	TEST_ASSERT(constructor.install_cognitive_core(shell), "Пустой позитронный мозг не установлен.")
	TEST_ASSERT_EQUAL(shell.consciousness_carrier, core, "Конструктор потерял пустой позитронный мозг.")
	var/obj/effect/mob_spawn/human/synth_shell/spawner = allocate(/obj/effect/mob_spawn/human/synth_shell)
	spawner.target_shell = shell
	TEST_ASSERT(spawner.can_latejoin(), "Оболочка с пустым ядром недоступна призракам.")
	shell.remove_consciousness_carrier(FALSE)
	TEST_ASSERT(!spawner.can_latejoin(), "Оболочка без ядра осталась доступной призракам.")
	TEST_ASSERT(shell.install_consciousness_carrier(core), "Не удалось вернуть пустое ядро.")
	shell.mind_initialize()
	allocated += shell.mind
	TEST_ASSERT(!spawner.can_latejoin(), "Призрак может занять оболочку с отключившимся игроком.")

/datum/unit_test/synth_constructor_failed_core/Run()
	var/obj/machinery/synth_constructor/constructor = allocate(/obj/machinery/synth_constructor)
	var/mob/living/carbon/human/shell = allocate(/mob/living/carbon/human)
	shell.set_species(/datum/species/ipc)
	var/obj/item/stock = shell.consciousness_carrier
	var/obj/item/mmi/posibrain/core = allocate(/obj/item/mmi/posibrain, constructor, TRUE)
	constructor.cognitive_core_part = core
	TEST_ASSERT(constructor.cognitive_core_can_be_assembled(core), "Исправный предмет не принят до сборки.")
	core.brainmob = new(core)
	core.brainmob.container = core
	TEST_ASSERT(core.ghost_click_label(null), "Исправный свободный мозг недоступен в меню призрака.")
	core.take_damage(BRAIN_DAMAGE_DEATH, sound_effect = FALSE)
	TEST_ASSERT_NULL(core.ghost_click_label(null), "Меню предлагает призраку неисправный мозг.")
	TEST_ASSERT(!constructor.cognitive_core_can_be_assembled(core) && !constructor.install_cognitive_core(shell), "Конструктор принял отказавшее ядро.")
	TEST_ASSERT(core.loc == constructor && constructor.cognitive_core_part == core && shell.consciousness_carrier == stock, "Отказ сборки переместил загруженное или штатное ядро.")
	core.take_damage(50, sound_effect = FALSE)
	TEST_ASSERT(QDELETED(core), "Прямой урон не уничтожил исчерпавшую прочность деталь.")

/datum/unit_test/synth_constructor_mmi/surgery
	var/obj/item/crowbar/tool

/datum/unit_test/synth_constructor_mmi/surgery/proc/remove_tool()
	SIGNAL_HANDLER
	QDEL_NULL(tool)

/datum/unit_test/synth_constructor_mmi/surgery/Run()
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	patient.set_species(/datum/species/android)
	var/obj/item/stock = patient.remove_consciousness_carrier(FALSE)
	allocated += stock
	donor.mind_initialize()
	var/datum/mind/person = donor.mind
	allocated += person
	var/obj/item/organ/brain/organ = donor.getorganslot(ORGAN_SLOT_BRAIN)
	organ.Remove(TRUE)
	allocated += organ
	var/mob/living/brain/resident = organ.brainmob
	var/obj/item/mmi/device = allocate(/obj/item/mmi)
	TEST_ASSERT(surgeon.put_in_active_hand(organ) && device.load_brain(organ, surgeon), "Не удалось поместить извлечённый мозг в ММИ.")
	TEST_ASSERT(device.contains_resident(resident) && !organ.brainmob && resident.stat == CONSCIOUS && resident.mind == person && (resident in GLOB.alive_mob_list), "ММИ не активировал прежнего владельца мозга.")
	var/datum/surgery/organ_manipulation/mechanic/procedure = allocate(/datum/surgery/organ_manipulation/mechanic, patient, BODY_ZONE_HEAD, patient.get_bodypart(BODY_ZONE_HEAD))
	var/datum/surgery_step/manipulate_organs/step = allocate(/datum/surgery_step/manipulate_organs)
	TEST_ASSERT(surgeon.put_in_active_hand(device) && step.preop(surgeon, patient, BODY_ZONE_HEAD, device, procedure) != -1, "ММИ нельзя установить через голову андроида.")
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	var/success = step.success(surgeon, patient, BODY_ZONE_HEAD, device, procedure)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!success && surgeon.is_holding(device) && device.brain == organ && resident.mind == person && !patient.consciousness_carrier, "При запрете установки хирург потерял ММИ или пациента.")
	TEST_ASSERT(step.preop(surgeon, patient, BODY_ZONE_HEAD, device, procedure) != -1 && step.success(surgeon, patient, BODY_ZONE_HEAD, device, procedure), "Повторная установка не прошла.")
	TEST_ASSERT(patient.mind == person && patient.get_trauma_brain() == organ && !resident.mind, "Личность или травмы не подключены к пациенту.")
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	other.mind_initialize()
	var/datum/mind/stranger = other.mind
	allocated += stranger
	TEST_ASSERT(!stranger.try_transfer_from(other, resident) && stranger.current == other && !resident.mind, "Подключённый мозг принял вторую личность.")
	tool = allocate(/obj/item/crowbar)
	TEST_ASSERT(surgeon.put_in_active_hand(tool), "Не удалось взять инструмент.")
	step.carrier = device
	step.current_type = "extract"
	step.carrier_name = patient.get_brain_name()
	step.remember_carrier(patient, patient.get_consciousness_component())
	TEST_ASSERT(step.selection_valid(surgeon, patient, BODY_ZONE_HEAD, tool, procedure), "Не удалось выбрать установленный ММИ.")
	TEST_ASSERT(person.try_transfer_from(patient, donor), "Не удалось изменить владельца шасси во время операции.")
	TEST_ASSERT(!step.success(surgeon, patient, BODY_ZONE_HEAD, tool, procedure) && patient.consciousness_carrier == device && person.current == donor, "При смене личности старая операция извлекла ММИ.")
	TEST_ASSERT(person.try_transfer_from(donor, patient), "Не удалось вернуть личность пациента.")
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(remove_tool))
	success = step.success(surgeon, patient, BODY_ZONE_HEAD, tool, procedure)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!success && !tool && patient.consciousness_carrier == device && person.current == patient && organ.linked_body == patient, "Извлечение завершилось после потери инструмента.")
	patient.status_flags |= GODMODE
	organ.applyOrganDamage(20)
	patient.status_flags &= ~GODMODE
	TEST_ASSERT_EQUAL(organ.damage, 0, "Прямой урон мозга обошёл защиту владельца.")
	patient.setOrganLoss(ORGAN_SLOT_BRAIN, BRAIN_DAMAGE_DEATH)
	TEST_ASSERT(patient.stat == DEAD && !patient.can_be_revived() && organ.brain_death, "Отказ вложенного мозга не остановил шасси.")
	patient.setOrganLoss(ORGAN_SLOT_BRAIN, 0)
	TEST_ASSERT(!organ.brain_death && patient.can_be_revived(), "Лечение мозга в ММИ не вернуло возможность реанимации.")
	device.deconstruct()
	TEST_ASSERT(QDELETED(device) && !patient.consciousness_carrier && !organ.linked_body && organ.loc == get_turf(patient), "Разборка не вернула орган на пол.")
	TEST_ASSERT(organ.brainmob == resident && resident.loc == organ && resident.mind == person && resident.stat == DEAD && !(resident in GLOB.alive_mob_list), "После разборки личность осталась в прежнем теле или списке живых.")

/datum/unit_test/synth_constructor_mmi/displaced_brain/proc/take_brain(datum/mind/person, mob/destination, mob/living/brain/resident)
	SIGNAL_HANDLER
	resident.container.brain.forceMove(run_loc_floor_top_right)

/datum/unit_test/synth_constructor_mmi/displaced_brain/Run()
	var/obj/machinery/synth_constructor/machine = allocate(/obj/machinery/synth_constructor)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/stock = body.consciousness_carrier
	var/obj/item/mmi/device = allocate(/obj/item/mmi, machine)
	machine.cognitive_core_part = device
	var/obj/item/organ/brain/organ = allocate(/obj/item/organ/brain, device)
	device.brain = organ
	var/mob/living/brain/resident = new(device)
	device.brainmob = resident
	resident.container = device
	resident.set_stat(CONSCIOUS)
	resident.mind_initialize()
	var/datum/mind/person = resident.mind
	allocated += person
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(take_brain))
	var/installed = machine.install_cognitive_core(body)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!installed && body.consciousness_carrier == stock && !body.mind && body.stat != DEAD, "Исчезновение вложенного органа повредило исходную оболочку.")
	TEST_ASSERT(!device.brain && !device.brainmob && device.loc == machine && organ.loc == run_loc_floor_top_right, "Отмена установки перехватила чужой орган.")
	qdel(device)
	TEST_ASSERT(!QDELETED(organ) && organ.brainmob == resident && resident.loc == organ && !resident.container && person.current == resident, "Удаление пустого ММИ уничтожило извлечённый мозг или его личность.")

/datum/unit_test/synth_constructor_mmi/content_loss/Run()
	for(var/lost_part in list("brain", "resident", "moved"))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(/datum/species/ipc)
		allocated += body.remove_consciousness_carrier(FALSE)
		var/obj/item/mmi/device = allocate(/obj/item/mmi)
		var/obj/item/organ/brain/organ = allocate(/obj/item/organ/brain, device)
		device.brain = organ
		var/mob/living/brain/resident = new(device)
		device.brainmob = resident
		resident.container = device
		resident.set_stat(CONSCIOUS)
		resident.mind_initialize()
		var/datum/mind/person = resident.mind
		allocated += person
		TEST_ASSERT(body.install_consciousness_carrier(device), "Не удалось установить ММИ перед потерей [lost_part].")
		switch(lost_part)
			if("brain")
				qdel(organ)
				TEST_ASSERT(!device.brain && !device.brainmob && QDELETED(resident), "После уничтожения мозга осталась пустая оболочка личности.")
			if("resident")
				qdel(resident)
				TEST_ASSERT(!device.brainmob && device.brain == organ && !organ.linked_body && device.eject_brain(), "Потеря моба мозга заблокировала извлечение органа.")
			if("moved")
				organ.forceMove(run_loc_floor_top_right)
				TEST_ASSERT(!device.brain && !device.brainmob && !organ.linked_body && organ.brainmob == resident && !resident.mind && resident.loc == organ, "Принудительно извлечённый мозг не сохранил своего моба.")
		TEST_ASSERT(body.stat == DEAD && !body.consciousness_carrier && !body.get_trauma_brain() && device.loc == get_turf(body), "Потеря [lost_part] не разорвала связь с шасси.")
		TEST_ASSERT(!QDELETED(person) && person.current == body && body.mind == person, "При потере [lost_part] утрачена личность.")
