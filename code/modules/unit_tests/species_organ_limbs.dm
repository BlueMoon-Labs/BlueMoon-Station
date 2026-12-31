// Голова донора не должна заменить мозг, находящийся в груди реципиента.
/datum/unit_test/species_organ_head_transplant/Run()
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	var/datum/species/human/variant = new
	variant.set_organ_socket(ORGAN_SLOT_BRAIN, variant.resolve_organ_socket(ORGAN_SLOT_BRAIN).socket, BODY_ZONE_CHEST)
	recipient.set_species(variant)
	recipient.real_name = "Реципиент"
	recipient.mind_initialize()
	var/datum/mind/recipient_mind = recipient.mind
	allocated += recipient_mind
	var/obj/item/organ/brain/chest_brain = recipient.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/bodypart/head/old_head = recipient.get_bodypart(BODY_ZONE_HEAD)
	TEST_ASSERT_NOTNULL(chest_brain, "В груди не появился мозг.")
	old_head.drop_limb()
	TEST_ASSERT(recipient.stat != DEAD && recipient_mind.current == recipient, "Обезглавливание лишило владельца грудного мозга жизни или разума.")
	TEST_ASSERT_NULL(old_head.brain, "Грудной мозг оказался в отделённой голове.")
	var/list/head_overlays = old_head.get_limb_icon(TRUE)
	TEST_ASSERT(length(head_overlays), "Не удалось получить внешний вид отделённой головы.")
	for(var/image/overlay in head_overlays)
		TEST_ASSERT_NOTEQUAL(overlay.icon_state, "debrained", "Голова без мозгового отдела выглядит вскрытой.")

	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
	donor.real_name = "Донор"
	donor.mind_initialize()
	var/datum/mind/donor_mind = donor.mind
	allocated += donor_mind
	var/obj/item/bodypart/head/donor_head = donor.get_bodypart(BODY_ZONE_HEAD)
	var/obj/item/organ/brain/donor_brain = donor.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/organ/eyes/donor_eyes = donor.getorganslot(ORGAN_SLOT_EYES)
	donor_head.drop_limb()
	TEST_ASSERT_NOTNULL(donor_head.brainmob, "Разум донора не перешёл в отделённую голову.")
	TEST_ASSERT_EQUAL(donor_head.brainmob.loc, donor_head, "Мозгомоб остался во вложенном органе.")
	donor_head.attach_limb(recipient)
	TEST_ASSERT_EQUAL(recipient.get_bodypart(BODY_ZONE_HEAD), donor_head, "Голова донора не прижилась.")
	TEST_ASSERT_EQUAL(recipient.getorganslot(ORGAN_SLOT_EYES), donor_eyes, "Совместимые глаза не перешли реципиенту.")
	TEST_ASSERT_EQUAL(recipient.getorganslot(ORGAN_SLOT_BRAIN), chest_brain, "Голова вытеснила мозг из груди.")
	TEST_ASSERT_EQUAL(recipient_mind.current, recipient, "Голова вытеснила разум реципиента.")
	TEST_ASSERT_EQUAL(recipient.real_name, "Реципиент", "Голова заменила имя реципиента.")
	TEST_ASSERT_EQUAL(donor_brain.loc, get_turf(recipient), "Несовместимый мозг не выпал рядом с реципиентом.")
	TEST_ASSERT_EQUAL(donor_brain.brainmob?.mind, donor_mind, "Отвергнутый мозг потерял разум донора.")
	TEST_ASSERT_EQUAL(donor_brain.brainmob?.loc, donor_brain, "Мозгомоб остался в пришитой голове.")
	TEST_ASSERT_EQUAL(donor_mind.current, donor_brain.brainmob, "Разум донора остался в чужом теле.")
	TEST_ASSERT_NULL(donor_head.brainmob, "Пришитая голова удерживает мозгомоба донора.")

// Мозг и глаза в руке должны пережить пришивание и последующее извлечение из отделённой руки.
/datum/unit_test/species_organ_arm_reattachment/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/species/human/variant = new
	variant.set_organ_socket(ORGAN_SLOT_BRAIN, variant.resolve_organ_socket(ORGAN_SLOT_BRAIN).socket, BODY_ZONE_L_ARM)
	variant.set_organ_socket(ORGAN_SLOT_EYES, variant.resolve_organ_socket(ORGAN_SLOT_EYES).socket, BODY_ZONE_L_ARM)
	body.set_species(variant)
	body.mind_initialize()
	var/datum/mind/body_mind = body.mind
	allocated += body_mind
	var/obj/item/bodypart/arm = body.get_bodypart(BODY_ZONE_L_ARM)
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/organ/eyes/eyes = body.getorganslot(ORGAN_SLOT_EYES)
	TEST_ASSERT_NOTNULL(brain, "В руке не появился мозг.")
	TEST_ASSERT_NOTNULL(eyes, "В руке не появились глаза.")
	arm.drop_limb()
	TEST_ASSERT_EQUAL(body.stat, DEAD, "Потеря руки с жизненно важным мозгом не привела к смерти.")
	TEST_ASSERT_EQUAL(brain.loc, arm, "Мозг не перешёл в отделённую руку.")
	TEST_ASSERT_EQUAL(eyes.loc, arm, "Глаза не перешли в отделённую руку.")
	TEST_ASSERT_EQUAL(brain.brainmob?.mind, body_mind, "Отделённый мозг потерял разум.")
	arm.attach_limb(body)
	TEST_ASSERT_EQUAL(body.getorganslot(ORGAN_SLOT_BRAIN), brain, "Пришивание не вернуло мозг.")
	TEST_ASSERT_EQUAL(body.getorganslot(ORGAN_SLOT_EYES), eyes, "Пришивание не вернуло глаза.")
	TEST_ASSERT_EQUAL(body_mind.current, body, "Разум не вернулся в тело при пришивании.")
	TEST_ASSERT_EQUAL(brain.zone, BODY_ZONE_L_ARM, "Пришитый мозг потерял расовую зону.")

	arm.drop_limb()
	var/obj/item/crowbar/other_item = allocate(/obj/item/crowbar, arm)
	arm.drop_organs(body)
	TEST_ASSERT_EQUAL(brain.loc, get_turf(arm), "Вскрытие руки не извлекло мозг.")
	TEST_ASSERT_EQUAL(eyes.loc, get_turf(arm), "Вскрытие руки не извлекло глаза.")
	TEST_ASSERT_EQUAL(brain.brainmob?.mind, body_mind, "При вскрытии руки мозг потерял разум.")
	TEST_ASSERT_EQUAL(other_item.loc, arm, "Вскрытие руки вытолкнуло посторонний предмет.")

// Ручные действия следуют за органами владельца при пересадке и смене состояния тела.
/datum/unit_test/species_manual_organs/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/lungs/old_lungs = body.getorganslot(ORGAN_SLOT_LUNGS)
	var/obj/item/organ/eyes/old_eyes = body.getorganslot(ORGAN_SLOT_EYES)
	var/datum/component/manual_breathing/breathing = body.AddComponent(/datum/component/manual_breathing)
	var/datum/component/manual_blinking/blinking = body.AddComponent(/datum/component/manual_blinking)
	TEST_ASSERT(old_lungs && breathing?.L == old_lungs && (breathing in SSdcs.processing), "Ручное дыхание не подключилось к лёгким.")
	TEST_ASSERT(old_eyes && blinking?.E == old_eyes && (blinking in SSdcs.processing), "Ручное моргание не подключилось к глазам.")
	breathing.last_breath = world.time - breathing.check_every
	old_eyes.Remove(TRUE)
	allocated += old_eyes
	TEST_ASSERT_EQUAL(breathing.last_breath, world.time - breathing.check_every, "Извлечение глаз сбросило интервал дыхания.")
	old_lungs.Remove(TRUE)
	allocated += old_lungs
	TEST_ASSERT(!breathing.L && !(breathing in SSdcs.processing), "При извлечении лёгких ручное дыхание не остановилось.")
	TEST_ASSERT(!blinking.E && !(blinking in SSdcs.processing), "При извлечении глаз ручное моргание не остановилось.")

	var/obj/item/organ/lungs/new_lungs = allocate(/obj/item/organ/lungs)
	var/obj/item/organ/eyes/new_eyes = allocate(/obj/item/organ/eyes)
	new_lungs.Insert(body, TRUE)
	new_eyes.Insert(body, TRUE)
	TEST_ASSERT(breathing.L == new_lungs && (breathing in SSdcs.processing), "Ручное дыхание не возобновилось после пересадки.")
	TEST_ASSERT(blinking.E == new_eyes && (blinking in SSdcs.processing), "Ручное моргание не возобновилось после пересадки.")
	breathing.last_breath = world.time - breathing.check_every - breathing.grace_period - 1
	blinking.last_blink = world.time - blinking.check_every - blinking.grace_period - 1
	body.status_flags |= GODMODE
	breathing.process()
	blinking.process()
	TEST_ASSERT(!new_lungs.damage && !new_eyes.damage && !body.losebreath, "Ручные действия обошли защиту GODMODE.")
	body.status_flags &= ~GODMODE
	breathing.process()
	blinking.process()
	TEST_ASSERT(new_lungs.damage == 1 && body.losebreath == 0.8 && !old_lungs.damage, "Изменились штрафы за пропущенный вдох или повреждены старые лёгкие.")
	TEST_ASSERT(new_eyes.damage == 1 && !old_eyes.damage, "Изменился урон за пропущенное моргание или повреждены старые глаза.")

	body.set_stat(DEAD)
	TEST_ASSERT(!breathing.L && !blinking.E && !(breathing in SSdcs.processing) && !(blinking in SSdcs.processing), "После смерти компоненты остались активны.")
	body.set_stat(UNCONSCIOUS)
	TEST_ASSERT(breathing.L == new_lungs && (breathing in SSdcs.processing) && breathing.last_breath == world.time, "При оживлении не начался новый интервал дыхания.")
	TEST_ASSERT(blinking.E == new_eyes && (blinking in SSdcs.processing) && blinking.last_blink == world.time, "При оживлении не начался новый интервал моргания.")

// Первый слушатель удаляет компоненты, уже попавшие в снимок получателей того же сигнала.
/datum/unit_test/species_manual_organ_signal/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	RegisterSignal(body, COMSIG_MOB_STATCHANGE, PROC_REF(remove_components))
	var/datum/component/manual_breathing/breathing = body.AddComponent(/datum/component/manual_breathing)
	var/datum/component/manual_blinking/blinking = body.AddComponent(/datum/component/manual_blinking)
	TEST_ASSERT((breathing in SSdcs.processing) && (blinking in SSdcs.processing) && HAS_TRAIT(body, TRAIT_PREVENT_BLINK_LOOPS), "Не удалось включить ручные действия.")
	body.set_stat(body.stat == CONSCIOUS ? UNCONSCIOUS : CONSCIOUS)
	UnregisterSignal(body, COMSIG_MOB_STATCHANGE)
	TEST_ASSERT(QDELETED(breathing) && QDELETED(blinking), "Первый слушатель не удалил компоненты.")
	TEST_ASSERT(!breathing.L && !blinking.E, "Запоздалый сигнал вернул удалённым компонентам ссылки на органы.")
	TEST_ASSERT(!(breathing in SSdcs.processing) && !(blinking in SSdcs.processing), "Запоздалый сигнал вернул удалённые компоненты в обработку.")
	TEST_ASSERT(!LAZYFIND(SSdcs.currentrun, breathing) && !LAZYFIND(SSdcs.currentrun, blinking), "Удалённые компоненты остались в текущем проходе обработки.")
	TEST_ASSERT(!HAS_TRAIT(body, TRAIT_PREVENT_BLINK_LOOPS), "После удаления компонента осталось ограничение моргания.")

/datum/unit_test/species_manual_organ_signal/proc/remove_components(mob/living/carbon/body)
	SIGNAL_HANDLER
	qdel(body.GetComponent(/datum/component/manual_breathing))
	qdel(body.GetComponent(/datum/component/manual_blinking))

// Одинаковые зоны имеют разные ID, индексы инвентаря и парные места только у этого экземпляра вида.
/datum/unit_test/proc/allocate_four_arm_body(with_memory = FALSE, variant_type = /datum/species/human)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/species/variant = new variant_type
	variant.limb_additions = list(
		"upper_left" = new /datum/limb_slot(/obj/item/bodypart/l_arm, 3, "upper_right"),
		"upper_right" = new /datum/limb_slot(/obj/item/bodypart/r_arm, 4, "upper_left"),
	)
	if(with_memory)
		variant.set_organ_socket(ORGAN_SLOT_BRAIN, variant.resolve_organ_socket(ORGAN_SLOT_BRAIN).socket, "upper_left")
	body.set_species(variant)
	return body

/datum/unit_test/species_limb_layout/Run()
	var/mob/living/carbon/human/body = allocate_four_arm_body(TRUE)
	var/obj/item/bodypart/hand = body.get_bodypart(BODY_ZONE_L_ARM)
	var/obj/item/bodypart/upper = body.get_bodypart("upper_left")
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	TEST_ASSERT(hand && upper && hand != upper && length(body.held_items) == 4, "Схема не разделила одноимённые руки.")
	TEST_ASSERT(!(brain in hand.get_organs()) && (brain in upper.get_organs()), "Мозг оказался в другой руке с той же зоной.")
	TEST_ASSERT(body.has_brain_in_bodypart("upper_left") && !body.has_brain_in_bodypart(BODY_ZONE_L_ARM), "Попадание привязано к стороне вместо места.")
	body.active_hand_index = 3
	var/obj/item/pen/held = allocate(/obj/item/pen)
	TEST_ASSERT(body.put_in_hand(held, 3), "Новая рука не получила отдельную ячейку инвентаря.")
	hand.drop_limb()
	allocated += hand
	TEST_ASSERT(body.get_active_hand() == upper && body.get_active_held_item() == held && body.stat != DEAD, "Снятие первой руки затронуло вторую.")
	TEST_ASSERT(!body.get_bodypart(BODY_ZONE_L_ARM) && (BODY_ZONE_L_ARM in body.get_missing_limbs()), "Пустое место подменено соседней рукой.")
	TEST_ASSERT(!body.get_empty_held_index_for_side(BODY_ZONE_L_ARM) && !(1 in body.get_empty_held_indexes()), "Отсутствующая рука стала доступна для снаряжения.")
	TEST_ASSERT_EQUAL(body.calculate_emply_hand_slots(), 2, "Число свободных рук включает пустое место или занятый слот.")
	var/list/layout = body.limb_slots.Copy()
	layout["duplicate"] = new /datum/limb_slot(/obj/item/bodypart/l_arm, 3)
	TEST_ASSERT(!body.apply_limb_layout(layout) && body.get_active_hand() == upper, "Два места получили общий индекс инвентаря.")
	TEST_ASSERT(body.apply_limb_layout(body.limb_slots.Copy()) && !body.get_bodypart(BODY_ZONE_L_ARM), "Повторная выдача схемы бесплатно восстановила руку.")
	TEST_ASSERT(hand.attach_limb(body) && body.get_bodypart(BODY_ZONE_L_ARM) == hand, "Утраченная рука не вернулась в своё место.")
	upper.drop_limb()
	allocated += upper
	TEST_ASSERT(brain.loc == upper && body.stat == DEAD && !body.get_active_hand(), "Потеря второй руки оставила мозг или активную кисть у тела.")
	TEST_ASSERT(upper.attach_limb(body) && body.getorganslot(ORGAN_SLOT_BRAIN) == brain && body.get_active_hand() == upper, "Пришивание перепутало вторую руку и обычную.")

/datum/unit_test/species_limb_modules/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	var/obj/item/bodypart/arm = allocate(/obj/item/bodypart/l_arm/robot)
	arm.module_sockets = list(LIMB_SOCKET_AUGMENT = /obj/item/organ/cyberimp/arm, "tools" = /obj/item/organ/cyberimp/arm/toolset, "tracking" = /obj/item/implant/tracking)
	allocated += body.get_bodypart(BODY_ZONE_L_ARM)
	var/obj/item/organ/cyberimp/arm/power_cord/cord = allocate(/obj/item/organ/cyberimp/arm/power_cord)
	var/obj/item/organ/cyberimp/arm/toolset/tools = allocate(/obj/item/organ/cyberimp/arm/toolset)
	tools.set_arm_zone(BODY_ZONE_L_ARM)
	var/obj/item/implant/tracking/tracker = allocate(/obj/item/implant/tracking)
	TEST_ASSERT(cord.Insert(body) && arm.replace_limb(body, TRUE), "Замена штатной руки на совместимый протез не удалась.")
	TEST_ASSERT(arm.module_at(LIMB_SOCKET_AUGMENT) == cord && cord.owner == body, "При замене пропал кабель.")
	TEST_ASSERT(!arm.install_module(tools, "tracking") && !arm.install_module(tools, LIMB_SOCKET_AUGMENT), "Протез принял неподходящий модуль или вытеснил кабель.")
	TEST_ASSERT(arm.install_module(tools, "tools") && arm.install_module(tracker, "tracking"), "Свободные гнёзда не приняли независимые модули.")
	TEST_ASSERT(!arm.install_module(tools, "tools") && body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG) == cord, "Второй модуль перехватил штатную роль.")
	body.adjustAllOrganLoss(2)
	TEST_ASSERT(cord.damage == 2 && tools.damage == 2, "Один из модулей получил чужой урон либо был пропущен.")
	var/obj/item/bodypart/plain = allocate(/obj/item/bodypart/l_arm)
	TEST_ASSERT(!plain.replace_limb(body, TRUE) && arm.owner == body && tracker.imp_in == body, "Неподходящая замена успела снять протез.")
	arm.drop_limb()
	TEST_ASSERT(!body.limb_modules && !tracker.imp_in && cord.loc == arm && tools.loc == arm && tracker.loc == arm, "Отделённая рука оставила связи или потеряла содержимое.")
	body.adjustAllOrganLoss(3)
	TEST_ASSERT(cord.damage == 2 && tools.damage == 2, "Снятый модуль всё ещё слушает предыдущее тело.")
	var/obj/item/bodypart/other = recipient.get_bodypart(BODY_ZONE_L_ARM)
	allocated += other
	other.drop_limb()
	TEST_ASSERT(arm.attach_limb(recipient) && !arm.stored_sockets, "Гнёзда не восстановились при пересадке.")
	TEST_ASSERT(recipient.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG) == cord && arm.module_at("tools") == tools && tracker.imp_in == recipient, "После пересадки перепутаны роли, гнёзда или владелец.")
	qdel(tools)
	qdel(tracker)
	TEST_ASSERT(!arm.module_at("tools") && !arm.module_at("tracking") && arm.module_at(LIMB_SOCKET_AUGMENT) == cord, "Удаление не освободило ровно свои места.")
	qdel(arm)
	TEST_ASSERT(!recipient.limb_modules && !cord.owner && cord.loc == get_turf(recipient), "Удаление протеза оставило подключённый модуль.")

/datum/unit_test/species_paired_mount/Run()
	var/mob/living/carbon/human/body = allocate_four_arm_body()
	var/obj/item/bodypart/left = body.get_bodypart("upper_left")
	var/obj/item/bodypart/right = body.get_bodypart("upper_right")
	var/obj/item/bodypart/lower = body.get_bodypart(BODY_ZONE_L_ARM)
	var/obj/item/organ/cyberimp/arm/mantis_blade/pair = allocate(/obj/item/organ/cyberimp/arm/mantis_blade)
	TEST_ASSERT(right.install_module(pair, LIMB_SOCKET_AUGMENT), "На вторую пару рук не встал парный модуль.")
	TEST_ASSERT(left.module_at(LIMB_SOCKET_AUGMENT) == pair && !body.getorganslot(ORGAN_SLOT_LEFT_ARM_AUG), "Верхняя пара заняла нижнюю руку.")
	body.active_hand_index = 3
	TEST_ASSERT(body.execute_mode(null, 3) && body.get_held_index_of_item(pair.holder) == 3 && body.get_held_index_of_item(pair.holder_offhand) == 4, "Горячая клавиша раскрыла клинки в другой паре рук.")
	pair.Retract(TRUE)
	var/obj/item/pen/pen = allocate(/obj/item/pen)
	TEST_ASSERT(body.put_in_hand(pen, 1), "Не удалось занять нижнюю руку.")
	pair.emp_drop_held_items()
	pair.emp_damage_limbs(20)
	TEST_ASSERT(body.is_holding(pen) && !lower.get_damage() && left.get_damage() && right.get_damage(), "ЭМИ задело другую пару рук.")
	body.adjustAllOrganLoss(3)
	TEST_ASSERT_EQUAL(pair.damage, 3, "Парный модуль получил урон дважды.")
	var/mob/living/carbon/human/doctor = allocate(/mob/living/carbon/human)
	pair.syndicate_implant = FALSE
	var/list/scan = medical_scan_results(doctor, body, TRUE)
	var/list/localization = scan["damageLocalization"]
	TEST_ASSERT_EQUAL(length(localization), 2, "Сканер не различает вторую пару рук.")
	TEST_ASSERT(findtext(localization[1]["name"], "№2") && findtext(localization[2]["name"], "№2"), "Повреждения верхних рук отнесены к нижним.")
	TEST_ASSERT_EQUAL(length(scan["implants"]), 1, "Сканер посчитал парное устройство дважды.")
	pair.syndicate_implant = TRUE
	scan = medical_scan_results(doctor, body, TRUE)
	TEST_ASSERT(!length(scan["implants"]) && !findtext(scan["report"], capitalize(pair.ru_name || pair.name)), "Повреждения раскрыли скрытый модуль.")
	allocated += left
	allocated += right
	left.drop_limb()
	TEST_ASSERT(pair.owner == body && right.module_at(LIMB_SOCKET_AUGMENT) == pair && !pair.Extend(pair.items_list[1]), "Удаление парной руки извлекло модуль или позволило раскрыть его наполовину.")
	TEST_ASSERT(left.attach_limb(body) && left.module_at(LIMB_SOCKET_AUGMENT) == pair, "Не восстановлена вторая точка крепления.")
	right.drop_limb()
	TEST_ASSERT(!body.limb_modules && pair.loc == right && !pair.owner, "Отрыв основной руки не освободил обе точки.")

/datum/unit_test/species_mount_veto/proc/deny(datum/source)
	SIGNAL_HANDLER
	return COMPONENT_DENY_LIMB_MODULE

/datum/unit_test/species_mount_veto/proc/deny_limb(datum/source)
	SIGNAL_HANDLER
	return COMPONENT_NO_ATTACH

/datum/unit_test/species_mount_veto/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/bodypart/old = body.get_bodypart(BODY_ZONE_L_ARM)
	var/obj/item/bodypart/replacement = allocate(/obj/item/bodypart/l_arm/robot)
	var/obj/item/organ/cyberimp/arm/power_cord/cord = allocate(/obj/item/organ/cyberimp/arm/power_cord)
	var/obj/item/organ/cyberimp/arm/mantis_blade/module = allocate(/obj/item/organ/cyberimp/arm/mantis_blade)
	TEST_ASSERT(cord.Insert(body), "Не удалось подготовить занятое гнездо.")
	RegisterSignal(body, COMSIG_CARBON_CHECK_LIMB_MODULE, PROC_REF(deny))
	TEST_ASSERT(!module.Insert(body) && !module.limb_mount && cord.owner == body, "Запрет не сохранил прежний модуль.")
	UnregisterSignal(body, COMSIG_CARBON_CHECK_LIMB_MODULE)
	RegisterSignal(body, COMSIG_CARBON_ATTACH_LIMB, PROC_REF(deny_limb))
	TEST_ASSERT(!replacement.replace_limb(body, TRUE) && old.owner == body && old.module_at(LIMB_SOCKET_AUGMENT) == cord, "Запрет сработал после снятия исходной руки.")
	UnregisterSignal(body, COMSIG_CARBON_ATTACH_LIMB)
	var/datum/limb_mount/plan = module.plan_limb_mount(old, LIMB_SOCKET_AUGMENT)
	TEST_ASSERT(plan?.matches(body, TRUE), "Не удалось запомнить план замены.")
	allocated += old
	TEST_ASSERT(replacement.replace_limb(body, TRUE), "Не удалось установить совместимую руку.")
	TEST_ASSERT(!module.install_limb_module(plan, replace_current = TRUE) && replacement.module_at(LIMB_SOCKET_AUGMENT) == cord, "Устаревший план изменил новый протез.")
	qdel(plan)

/datum/unit_test/species_organ_rollback
	var/obj/item/organ/candidate
	var/obj/item/organ/reentrant

/datum/unit_test/species_organ_rollback/proc/reject(mob/living/carbon/body, obj/item/organ/added)
	SIGNAL_HANDLER
	if(added != candidate)
		return
	added.Remove(TRUE)
	if(reentrant)
		reentrant.Insert(body)

/datum/unit_test/species_organ_rollback/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/original = body.getorganslot(ORGAN_SLOT_LIVER)
	candidate = allocate(/obj/item/organ/liver)
	RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(reject))
	TEST_ASSERT(!candidate.Insert(body, drop_if_replaced = FALSE), "Извлечённый обработчиком орган объявлен установленным.")
	TEST_ASSERT(original.owner == body && body.getorganslot(ORGAN_SLOT_LIVER) == original && candidate.loc == get_turf(body), "Отказ уничтожил оригинал или оставил новый предмет в пустоте.")
	reentrant = allocate(/obj/item/organ/liver)
	allocated += original
	TEST_ASSERT(!candidate.Insert(body, drop_if_replaced = FALSE) && body.getorganslot(ORGAN_SLOT_LIVER) == reentrant, "Возврат вытеснил установленный обработчиком орган.")
	TEST_ASSERT(!QDELETED(original) && !original.owner && original.loc == get_turf(body), "При занятом месте прежний орган не возвращён в мир.")
	reentrant = null
	var/obj/item/bodypart/left = body.get_bodypart(BODY_ZONE_L_LEG)
	var/obj/item/bodypart/right = body.get_bodypart(BODY_ZONE_R_LEG)
	left.module_sockets = list(LIMB_SOCKET_AUGMENT = /obj/item/organ/cyberimp/leg, "reserve" = /obj/item/organ/cyberimp/leg)
	right.module_sockets = left.module_sockets.Copy()
	var/obj/item/organ/first = allocate(/obj/item/organ/cyberimp/leg/lynx_paws)
	var/obj/item/organ/second = allocate(/obj/item/organ/cyberimp/leg/lynx_paws)
	TEST_ASSERT(first.Insert(body) && right.install_module(second, "reserve"), "Не удалось поставить два парных модуля.")
	first.organ_origin = ORGAN_ORIGIN_SPECIES
	candidate = allocate(/obj/item/organ/cyberimp/leg/lynx_paws)
	TEST_ASSERT(!candidate.Insert(body, drop_if_replaced = FALSE) && !candidate.limb_mount, "После отказа остался план замены.")
	TEST_ASSERT(left.module_at(LIMB_SOCKET_AUGMENT) == first && right.module_at(LIMB_SOCKET_AUGMENT) == first && first.organ_origin == ORGAN_ORIGIN_SPECIES, "Не восстановлена пара или происхождение модуля.")
	first.Remove(TRUE)
	TEST_ASSERT(HAS_TRAIT_FROM(body, TRAIT_SILENT_STEP, REF(second)) && !HAS_TRAIT_FROM(body, TRAIT_SILENT_STEP, REF(first)), "Снятие модуля изменило чужой источник тихого шага.")
	second.Remove(TRUE)
	TEST_ASSERT(!HAS_TRAIT(body, TRAIT_SILENT_STEP) && !body.limb_modules, "Последний модуль оставил трейт или связь с ногами.")
	UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
	candidate = null

// На момент отказа второй части ни одна из подготовленных рук ещё не должна принадлежать телу.
/datum/unit_test/species_layout_rejection
	var/list/obj/item/bodypart/candidates = list()

/datum/unit_test/species_layout_rejection/proc/check_candidate(mob/living/carbon/body, obj/item/bodypart/part, special, slot_id)
	SIGNAL_HANDLER
	candidates += part
	if(slot_id == "upper_right")
		return COMPONENT_NO_ATTACH

/datum/unit_test/species_layout_rejection/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/species/previous = body.dna.species
	var/list/original_layout = body.limb_slots
	var/obj/item/bodypart/hand = body.get_bodypart(BODY_ZONE_L_ARM)
	var/obj/item/pen/pen = allocate(/obj/item/pen)
	TEST_ASSERT(body.put_in_hand(pen, 1), "Не удалось занять исходную руку.")
	var/datum/species/human/variant = new
	variant.limb_additions = list(
		"upper_left" = new /datum/limb_slot(/obj/item/bodypart/l_arm, 3, "upper_right"),
		"upper_right" = new /datum/limb_slot(/obj/item/bodypart/r_arm, 4, "upper_left"),
	)
	RegisterSignal(body, COMSIG_CARBON_ATTACH_LIMB, PROC_REF(check_candidate))
	TEST_ASSERT(!body.set_species(variant), "Вид сменился вопреки запрету на вторую руку.")
	TEST_ASSERT_EQUAL(length(candidates), 2, "Запрет не проверен для обеих рук.")
	TEST_ASSERT(QDELETED(candidates[1]) && QDELETED(candidates[2]), "После отказа остались временные части.")
	TEST_ASSERT(previous.is_active_on(body) && body.limb_slots == original_layout && !body.dna.losing_species, "Отказ снял прежний вид или его схему.")
	TEST_ASSERT(body.get_bodypart(BODY_ZONE_L_ARM) == hand && length(body.held_items) == 2 && body.held_items[1] == pen, "Отказ затронул старую руку или её предмет.")
	TEST_ASSERT(!body.get_bodypart("upper_left") && !body.get_bodypart("upper_right") && length(body.bodyparts) == length(original_layout), "Применена часть отклонённой схемы.")
	var/datum/limb_slot/upper = variant.limb_additions["upper_left"]
	upper.hand_index = 1
	TEST_ASSERT(!body.set_species(variant) && length(candidates) == 2 && previous.is_active_on(body), "Повторный индекс попал на согласование установки.")
	upper.hand_index = 3
	UnregisterSignal(body, COMSIG_CARBON_ATTACH_LIMB)
	candidates.Cut()
	TEST_ASSERT(body.set_species(variant) && length(body.bodyparts) == length(original_layout) + 2 && length(body.held_items) == 4, "Нельзя повторно применить исправленную схему.")
	TEST_ASSERT(body.get_bodypart(BODY_ZONE_L_ARM) == hand && body.held_items[1] == pen, "Расширение схемы затронуло общую руку.")

/datum/unit_test/species_layout_reindex/Run()
	var/mob/living/carbon/human/body = allocate_four_arm_body()
	var/obj/item/bodypart/lower = body.get_bodypart(BODY_ZONE_L_ARM)
	var/obj/item/bodypart/upper = allocate(/obj/item/bodypart/l_arm/robot)
	allocated += body.get_bodypart("upper_left")
	TEST_ASSERT(upper.replace_limb(body, TRUE, "upper_left"), "Не удалось установить донорский протез.")
	var/obj/item/pen/first = allocate(/obj/item/pen)
	var/obj/item/crowbar/second = allocate(/obj/item/crowbar)
	TEST_ASSERT(body.put_in_hand(first, 1) && body.put_in_hand(second, 3), "Не удалось заполнить две левые руки.")
	body.active_hand_index = 3
	var/list/layout = body.limb_slots.Copy()
	layout[BODY_ZONE_L_ARM] = new /datum/limb_slot(/obj/item/bodypart/l_arm, 3, BODY_ZONE_R_ARM)
	layout["upper_left"] = new /datum/limb_slot(/obj/item/bodypart/l_arm, 1, "upper_right")
	TEST_ASSERT(body.apply_limb_layout(layout), "Не удалось переставить индексы двух левых рук.")
	TEST_ASSERT(body.hand_bodyparts[3] == lower && body.held_items[3] == first && lower.held_index == 3, "Предмет исходной руки не последовал за ней.")
	TEST_ASSERT(body.active_hand_index == 1 && body.get_active_hand() == upper && body.get_active_held_item() == second, "Выбор руки или второй предмет остался у прежнего индекса.")
	TEST_ASSERT(body.set_species(/datum/species/human), "Не удалось убрать дополнительные места.")
	TEST_ASSERT(!QDELETED(upper) && !upper.owner && upper.loc == get_turf(body) && second.loc == get_turf(body), "Удаление места уничтожило донорскую руку или её предмет.")
	TEST_ASSERT(body.hand_bodyparts[1] == lower && body.held_items[1] == first && length(body.held_items) == 2, "Сокращение схемы потеряло общую руку или её предмет.")

// Идентификаторы назначает только тест. Первая особенность добавляет руку, вторая требует её присутствия.
/datum/innate_feature/test_layout_left/modify_limb_layout(mob/living/carbon/human/body, datum/species/species, list/proposed)
	if(proposed["upper_left"])
		return FALSE
	var/static/datum/limb_slot/left = new /datum/limb_slot(/obj/item/bodypart/l_arm, 3, "upper_right")
	proposed["upper_left"] = left
	return TRUE

/datum/innate_feature/test_layout_right/modify_limb_layout(mob/living/carbon/human/body, datum/species/species, list/proposed)
	if(!proposed["upper_left"] || proposed["upper_right"])
		return FALSE
	var/static/datum/limb_slot/right = new /datum/limb_slot(/obj/item/bodypart/r_arm, 4, "upper_left")
	proposed["upper_right"] = right
	return TRUE

/datum/unit_test/species_layout_features
	var/list/saved_features

/datum/unit_test/species_layout_features/Destroy()
	if(saved_features)
		GLOB.innate_features = saved_features
		saved_features = null
	return ..()

/datum/unit_test/species_layout_features/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/innate_feature/left = allocate(/datum/innate_feature/test_layout_left)
	var/datum/innate_feature/right = allocate(/datum/innate_feature/test_layout_right)
	left.id = "ci_layout_a"
	right.id = "ci_layout_b"
	saved_features = GLOB.innate_features
	GLOB.innate_features = saved_features.Copy()
	GLOB.innate_features[left.id] = left
	GLOB.innate_features[right.id] = right
	var/list/selection = list(right.id, left.id, left.id)
	body.dna.features["innate_features"] = selection
	TEST_ASSERT(body.sync_innate_features(), "Порядок выбора или повтор ID нарушил обработку зависимых особенностей.")
	var/obj/item/bodypart/upper = body.get_bodypart("upper_left")
	TEST_ASSERT(upper && body.get_bodypart("upper_right") && length(body.held_items) == 4, "Особенности не расширили штатную схему человека.")
	TEST_ASSERT(length(body.applied_innate_features) == 2 && selection[1] == right.id && length(selection) == 3, "Подготовка изменила исходный выбор или повторила эффект.")
	TEST_ASSERT(!body.native_limb_slots["upper_left"] && !body.native_limb_slots["upper_right"], "Штатные места моба изменены особенностями.")
	var/obj/item/pen/pen = allocate(/obj/item/pen)
	TEST_ASSERT(body.put_in_hand(pen, 3), "Не удалось занять дополнительную руку.")
	var/list/before = body.limb_slots
	body.dna.features["innate_features"] = list(right.id)
	TEST_ASSERT(!body.sync_innate_features(), "Особенность не смогла отклонить схему без необходимого места.")
	TEST_ASSERT(body.limb_slots == before && (left.id in body.applied_innate_features) && body.held_items[3] == pen, "Отказ изменил действующие особенности или инвентарь.")
	body.dna.features["innate_features"] = list(left.id, right.id)
	TEST_ASSERT(body.sync_innate_features() && body.get_bodypart("upper_left") == upper && body.held_items[3] == pen, "Перестановка выбора заменила занятую руку.")
	var/datum/species/old_species = body.dna.species
	var/datum/species/human/conflict = new
	allocated += conflict
	conflict.limb_additions = list("upper_right" = new /datum/limb_slot(/obj/item/bodypart/r_arm, 4))
	TEST_ASSERT(!body.set_species(conflict) && old_species.is_active_on(body), "Отказ особенности не остановил смену вида.")
	TEST_ASSERT(!conflict.limb_additions["upper_left"] && body.get_bodypart("upper_left") == upper && body.held_items[3] == pen, "Частичная подготовка затронула схему вида или действующее тело.")
	body.dna.features["innate_features"] = list()
	TEST_ASSERT(body.sync_innate_features() && length(body.held_items) == 2 && pen.loc == get_turf(body), "Снятие последней особенности не вернуло обычные руки и предмет.")

/datum/unit_test/species_layout_naga/proc/reject_tail(mob/living/carbon/body, obj/item/bodypart/part, special, slot_id)
	SIGNAL_HANDLER
	if(istype(part, /obj/item/bodypart/l_leg/naga_tail))
		return COMPONENT_NO_ATTACH

/datum/unit_test/species_layout_naga/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.dna.features["taur"] = "Naga"
	body.dna.features["innate_features"] = list(INNATE_NAGA_TAIL)
	var/obj/item/bodypart/left = body.get_bodypart(BODY_ZONE_L_LEG)
	var/obj/item/bodypart/right = body.get_bodypart(BODY_ZONE_R_LEG)
	RegisterSignal(body, COMSIG_CARBON_ATTACH_LIMB, PROC_REF(reject_tail))
	var/accepted = body.sync_innate_features()
	UnregisterSignal(body, COMSIG_CARBON_ATTACH_LIMB)
	TEST_ASSERT(!accepted && !HAS_TRAIT(body, TRAIT_NAGA_ANATOMY) && !(INNATE_NAGA_TAIL in body.applied_innate_features), "Запрет установки оставил признак хвостовой анатомии.")
	TEST_ASSERT(body.get_bodypart(BODY_ZONE_L_LEG) == left && body.get_bodypart(BODY_ZONE_R_LEG) == right, "Отказ установки хвоста заменил прежние ноги.")
	TEST_ASSERT(body.sync_innate_features(), "Не удалось применить схему хвоста.")
	var/obj/item/bodypart/l_leg/naga_tail/tail = body.get_bodypart(BODY_ZONE_L_LEG)
	TEST_ASSERT(istype(tail) && body.get_bodypart(BODY_ZONE_R_LEG) == tail && body.get_num_supporting_limbs(FALSE) == 2, "Хвост не получил обе зоны и полную опору.")
	TEST_ASSERT(get_surgery_zone(body, BODY_ZONE_R_LEG) == BODY_ZONE_L_LEG && !length(body.get_missing_limbs()), "Вторая зона создала лишнее место операции или отсутствующую ногу.")
	tail.receive_damage(brute = 12, wound_bonus = CANT_WOUND, can_dismember = FALSE)
	var/datum/species/human/variant = new
	variant.limb_additions = list("upper_left" = new /datum/limb_slot(/obj/item/bodypart/l_arm, 3))
	TEST_ASSERT(body.set_species(variant) && body.get_bodypart("upper_left"), "Установленный хвост заблокировал изменение других мест.")
	TEST_ASSERT(body.get_bodypart(BODY_ZONE_R_LEG) == tail && tail.brute_dam == 12, "Смена вида пересоздала или вылечила хвост.")
	tail.drop_limb()
	allocated += tail
	TEST_ASSERT(body.set_species(/datum/species/human) && !body.get_bodypart(BODY_ZONE_L_LEG) && !body.get_bodypart(BODY_ZONE_R_LEG), "При смене вида вырос ампутированный хвост.")
	TEST_ASSERT(length(body.get_missing_limbs()) == 1 && get_surgery_zone(body, BODY_ZONE_R_LEG) == BODY_ZONE_L_LEG, "Ампутация разрушила связь зон.")
	TEST_ASSERT(tail.attach_limb(body) && body.get_bodypart(BODY_ZONE_R_LEG) == tail, "Штатное место не приняло возвращённый хвост.")
	body.dna.features["innate_features"] = list()
	TEST_ASSERT(body.sync_innate_features() && !HAS_TRAIT(body, TRAIT_NAGA_ANATOMY) && body.get_num_legs(FALSE) == 2, "При отмене особенности не вернулись обе ноги.")
	TEST_ASSERT(body.get_bodypart(BODY_ZONE_R_LEG) != body.get_bodypart(BODY_ZONE_L_LEG) && tail.loc == get_turf(body), "После снятия остались связанные зоны или пропал пересаженный хвост.")

/datum/unit_test/species_layout_interruption
	var/obj/item/bodypart/prepared
	var/complete_pair = FALSE

/datum/unit_test/species_layout_interruption/proc/remember_part(mob/living/carbon/body, obj/item/bodypart/part, special, slot_id)
	SIGNAL_HANDLER
	if(slot_id == BODY_ZONE_L_ARM)
		prepared = part

/datum/unit_test/species_layout_interruption/proc/invalidate_part(mob/living/carbon/body, obj/item/bodypart/part)
	SIGNAL_HANDLER
	if(!QDELETED(prepared))
		qdel(prepared)

/datum/unit_test/species_layout_interruption/proc/check_pair(mob/living/carbon/body, obj/item/bodypart/part, special, slot_id)
	SIGNAL_HANDLER
	if(slot_id == "upper_left")
		complete_pair = body.hand_bodyparts[3] == part && body.hand_bodyparts[4] && body.hand_bodyparts[4] == body.get_bodypart("upper_right")

/datum/unit_test/species_layout_interruption/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/list/previous = body.limb_slots
	var/list/layout = previous.Copy()
	var/obj/item/bodypart/old = body.get_bodypart(BODY_ZONE_L_ARM)
	var/obj/item/pen/pen = allocate(/obj/item/pen)
	TEST_ASSERT(body.put_in_hand(pen, 1), "Не удалось занять заменяемую руку.")
	layout[BODY_ZONE_L_ARM] = new /datum/limb_slot(/obj/item/bodypart/l_arm/robot, 1, BODY_ZONE_R_ARM)
	RegisterSignal(body, COMSIG_CARBON_ATTACH_LIMB, PROC_REF(remember_part))
	RegisterSignal(body, COMSIG_CARBON_POST_REMOVE_LIMB, PROC_REF(invalidate_part))
	TEST_ASSERT(!body.apply_limb_layout(layout), "Удалённый обработчиком кандидат принят в схему.")
	UnregisterSignal(body, list(COMSIG_CARBON_ATTACH_LIMB, COMSIG_CARBON_POST_REMOVE_LIMB))
	TEST_ASSERT(body.limb_slots == previous && body.hand_bodyparts[1] == old && old.owner == body && old.native_limb && body.held_items[1] == pen, "При прерывании потеряна исходная рука, её происхождение или предмет.")
	layout = previous.Copy()
	layout["upper_left"] = new /datum/limb_slot(/obj/item/bodypart/l_arm, 3, "upper_right")
	layout["upper_right"] = new /datum/limb_slot(/obj/item/bodypart/r_arm, 4, "upper_left")
	RegisterSignal(body, COMSIG_CARBON_POST_ATTACH_LIMB, PROC_REF(check_pair))
	TEST_ASSERT(body.apply_limb_layout(layout) && complete_pair, "При публикации первой руки обработчик не увидел вторую.")
	UnregisterSignal(body, COMSIG_CARBON_POST_ATTACH_LIMB)

/datum/unit_test/species_limb_rewind/Run()
	var/mob/living/carbon/human/body = allocate_four_arm_body()
	var/mob/living/carbon/human/other = allocate_four_arm_body()
	var/obj/item/bodypart/lower = body.limbs_by_id[BODY_ZONE_L_ARM]
	var/obj/item/bodypart/upper = body.limbs_by_id["upper_left"]
	var/obj/item/bodypart/right = body.limbs_by_id["upper_right"]
	right.drop_limb(TRUE)
	allocated += right
	lower.receive_damage(brute = 5, wound_bonus = CANT_WOUND, can_dismember = FALSE)
	upper.receive_damage(burn = 8, wound_bonus = CANT_WOUND, can_dismember = FALSE)
	var/list/snapshot = body.save_bodyparts()
	TEST_ASSERT(right.attach_limb(body, TRUE, "upper_right"), "Не удалось занять пустое место снимка.")
	lower.heal_damage(INFINITY, INFINITY)
	upper.drop_limb(TRUE)
	body.apply_saved_bodyparts(snapshot)
	TEST_ASSERT(body.hand_bodyparts[1] == lower && lower.brute_dam == 5 && !lower.burn_dam, "Снимок перепутал повреждения нижней руки.")
	TEST_ASSERT(body.hand_bodyparts[3] == upper && upper.burn_dam == 8 && !upper.brute_dam, "Снимок не вернул верхнюю руку на прежнее место.")
	TEST_ASSERT(!body.hand_bodyparts[4] && !right.owner && right.loc == get_turf(body), "Снимок потерял пустое место или удалил новый трансплантат.")
	upper.drop_limb(TRUE)
	var/obj/item/bodypart/old = other.limbs_by_id["upper_left"]
	allocated += old
	TEST_ASSERT(upper.replace_limb(other, TRUE, "upper_left"), "Не удалось пересадить руку другому телу.")
	upper.heal_damage(INFINITY, INFINITY)
	qdel(lower)
	body.apply_saved_bodyparts(snapshot)
	var/obj/item/bodypart/recreated = body.hand_bodyparts[1]
	TEST_ASSERT(!QDELETED(recreated) && recreated.brute_dam == 5 && recreated.native_limb, "Уничтоженная штатная рука не восстановлена по снимку.")
	TEST_ASSERT(!body.hand_bodyparts[3] && other.hand_bodyparts[3] == upper && !upper.burn_dam, "Откат забрал или повредил пересаженную руку.")
	body.apply_saved_bodyparts(snapshot)
	TEST_ASSERT(body.hand_bodyparts[1] == recreated && !body.hand_bodyparts[3], "Повторный откат породил ещё одну руку.")
	QDEL_LIST_ASSOC_VAL(snapshot)

// Дубинка поражает органический мозг в голове, сохраняя мозг в другом месте и предметный носитель.
/datum/unit_test/species_baton_brain_location/Run()
	var/obj/item/melee/classic_baton/telescopic/baton = allocate(/obj/item/melee/classic_baton/telescopic)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	TEST_ASSERT_NOTNULL(brain, "У человека отсутствует исходный мозг.")
	TEST_ASSERT_EQUAL(baton.suicide_act(body), BRUTELOSS, "Дубинка не сохранила обычный тип урона.")
	TEST_ASSERT(QDELETED(brain) && !body.getorganslot(ORGAN_SLOT_BRAIN) && !(brain in body.internal_organs), "Удаление мозга оставило орган или его индекс у прежнего владельца.")

	body = allocate(/mob/living/carbon/human)
	var/datum/species/human/variant = new
	variant.set_organ_socket(ORGAN_SLOT_BRAIN, variant.resolve_organ_socket(ORGAN_SLOT_BRAIN).socket, BODY_ZONE_CHEST)
	TEST_ASSERT(body.set_species(variant), "Не удалось переместить мозг в грудь.")
	brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	baton.suicide_act(body)
	TEST_ASSERT(!QDELETED(brain) && brain.owner == body && body.getorganslot(ORGAN_SLOT_BRAIN) == brain, "Удар через нос уничтожил мозг в груди.")

	body = allocate(/mob/living/carbon/human)
	TEST_ASSERT(body.set_species(/datum/species/ipc), "Не удалось создать шасси IPC.")
	var/obj/item/carrier = body.consciousness_carrier
	TEST_ASSERT_NOTNULL(carrier, "Шасси не получило носитель сознания.")
	baton.suicide_act(body)
	TEST_ASSERT(!QDELETED(carrier) && body.consciousness_carrier == carrier && carrier.loc == body, "Удар по голове удалил предметный носитель в груди IPC.")

/datum/unit_test/species_baton_brain_transfer
	var/finished = FALSE
	var/suicide_result

/datum/unit_test/species_baton_brain_transfer/proc/use_baton(obj/item/melee/classic_baton/telescopic/baton, mob/living/carbon/body)
	suicide_result = baton.suicide_act(body)
	finished = TRUE

// Извлечённый во время ожидания мозг уже принадлежит другому телу и не должен удаляться.
/datum/unit_test/species_baton_brain_transfer/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/melee/classic_baton/telescopic/baton = allocate(/obj/item/melee/classic_baton/telescopic)
	allocated += recipient.getorganslot(ORGAN_SLOT_BRAIN)
	INVOKE_ASYNC(src, PROC_REF(use_baton), baton, body)
	TEST_ASSERT(!finished && baton.on, "Дубинка не начала действие с ожиданием.")
	brain.Remove(TRUE)
	TEST_ASSERT(brain.Insert(recipient, TRUE), "Не удалось пересадить мозг во время ожидания.")
	for(var/attempt in 1 to 10)
		if(finished)
			break
		sleep(0.1 SECONDS)
	TEST_ASSERT(finished && suicide_result == BRUTELOSS, "Действие дубинки не завершилось.")
	TEST_ASSERT(!QDELETED(brain) && brain.owner == recipient && recipient.getorganslot(ORGAN_SLOT_BRAIN) == brain, "Отложенное действие удалило мозг у нового владельца.")

// Действие клинка не меняет свойства мозга до удара и не следует за пересаженной головой.
/datum/unit_test/species_blade_head_transfer
	var/finished = FALSE
	var/damage_type

/datum/unit_test/species_blade_head_transfer/proc/start_spin(obj/item/blade, mob/living/carbon/body)
	damage_type = blade.suicide_act(body)
	finished = TRUE

/datum/unit_test/species_blade_head_transfer/Run()
	for(var/blade_type in list(/obj/item/dualsaber, /obj/item/crucible))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
		var/obj/item/bodypart/head/original = body.get_bodypart(BODY_ZONE_HEAD)
		var/obj/item/bodypart/head/replacement = recipient.get_bodypart(BODY_ZONE_HEAD)
		var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
		var/obj/item/organ/brain/other_brain = recipient.getorganslot(ORGAN_SLOT_BRAIN)
		var/obj/item/blade = allocate(blade_type)
		var/datum/component/two_handed/grip = blade.GetComponent(/datum/component/two_handed)
		TEST_ASSERT(body.put_in_active_hand(blade), "Свободная рука не приняла клинок.")
		grip.wield(body)
		TEST_ASSERT(grip.wielded, "Не удалось взять [blade_type] двумя руками.")
		finished = FALSE
		INVOKE_ASYNC(src, PROC_REF(start_spin), blade, body)
		TEST_ASSERT(!finished, "Действие [blade_type] не дошло до ожидания.")
		original.drop_limb(TRUE)
		replacement.drop_limb(TRUE)
		TEST_ASSERT(original.attach_limb(recipient, TRUE) && replacement.attach_limb(body, TRUE), "Не удалось обменять головы во время ожидания.")
		for(var/attempt in 1 to 100)
			if(finished)
				break
			sleep(0.1 SECONDS)
		TEST_ASSERT(finished, "Действие [blade_type] не завершилось после пересадки головы.")
		if(recipient.get_bodypart(BODY_ZONE_HEAD) != original || body.get_bodypart(BODY_ZONE_HEAD) != replacement)
			TEST_FAIL("[blade_type] отделил пересаженную или новую голову.")
		if(!(brain.organ_flags & ORGAN_VITAL) || brain.owner != body || other_brain.owner != recipient)
			TEST_FAIL("[blade_type] изменил владельца или жизненную важность мозга при пересадке головы.")

/datum/unit_test/species_blade_head_transfer/interrupted/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/dualsaber/blade = allocate(/obj/item/dualsaber)
	var/datum/component/two_handed/grip = blade.GetComponent(/datum/component/two_handed)
	TEST_ASSERT(body.put_in_active_hand(blade), "Свободная рука не приняла клинок.")
	grip.wield(body)
	TEST_ASSERT(grip.wielded, "Не удалось взять клинок двумя руками.")
	INVOKE_ASYNC(src, PROC_REF(start_spin), blade, body)
	TEST_ASSERT(!finished, "Ожидание не началось.")
	body.dropItemToGround(blade, TRUE)
	for(var/attempt in 1 to 10)
		if(finished)
			break
		sleep(0.1 SECONDS)
	TEST_ASSERT(finished && damage_type == OXYLOSS, "Прерванное действие не вернуло штатный тип урона.")
	TEST_ASSERT(brain.owner == body && (brain.organ_flags & ORGAN_VITAL), "Прерванное действие сняло с мозга признак жизненно важного органа.")

/datum/unit_test/species_blade_head_transfer/completed/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	var/obj/item/bodypart/head/original = body.get_bodypart(BODY_ZONE_HEAD)
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	allocated += list(person, original)
	var/obj/item/crucible/blade = allocate(/obj/item/crucible)
	var/datum/component/two_handed/grip = blade.GetComponent(/datum/component/two_handed)
	TEST_ASSERT(body.put_in_active_hand(blade), "Рука не приняла клинок.")
	grip.wield(body)
	TEST_ASSERT_EQUAL(blade.suicide_act(body), BRUTELOSS, "Завершённое действие клинка вернуло неверный тип урона.")
	TEST_ASSERT(!original.owner && original.brain == brain && brain.loc == original && (brain.organ_flags & ORGAN_VITAL), "Клинок потерял или изменил мозг отделённой головы.")
	TEST_ASSERT(!body.mind && person.current == original.brainmob && original.brainmob?.mind == person, "В отделённую голову не перешла исходная личность.")

// Воск использует фактическую анатомию, а отказавшие органы чинит до проверки возможности оживления.
/datum/unit_test/species_wax_anatomy_revival/Run()
	for(var/species_type in list(/datum/species/human, /datum/species/ipc, /datum/species/abductor, /datum/species/skeleton))
		var/datum/antagonist/heretic/heretic = allocate_wax_phylactery()
		var/mob/living/carbon/human/body = heretic.owner.current
		TEST_ASSERT(body.set_species(species_type), "Не удалось создать вид [species_type].")
		var/datum/eldritch_knowledge/base_wax/wax = heretic.get_knowledge(/datum/eldritch_knowledge/base_wax)
		var/datum/eldritch_knowledge/final_eldritch/wax_final/final_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/wax_final)
		var/turf/start = get_turf(body)
		var/turf/destination = locate(start.x + 2, start.y + 2, start.z)
		var/obj/item/candle/candle = cast_wax_anchor(wax, body, destination)
		TEST_ASSERT_NOTNULL(candle, "Вид [species_type] не создал свечу-якорь.")
		var/obj/item/carrier = body.get_anatomy_item(ORGAN_SLOT_BRAIN)
		TEST_ASSERT_NOTNULL(carrier, "У вида [species_type] нет носителя сознания.")
		var/obj/item/organ/brain/brain = astype(carrier, /obj/item/organ/brain)
		if(brain)
			brain.setOrganDamage(brain.maxHealth)
			TEST_ASSERT(brain.organ_flags & ORGAN_FAILING, "Не удалось вывести из строя мозг [species_type].")
		body.death()
		TEST_ASSERT(final_knowledge.phylactery_timer, "Смерть [species_type] не запустила возвращение.")
		await_wax_phylactery(final_knowledge)
		TEST_ASSERT(body.stat != DEAD && get_turf(body) == destination && QDELETED(candle), "Анатомия [species_type] помешала возвращению к свече.")
		TEST_ASSERT(body.get_anatomy_item(ORGAN_SLOT_BRAIN) == carrier && !QDELETED(carrier), "Возвращение заменило носитель сознания [species_type].")
		if(brain)
			TEST_ASSERT(!(brain.organ_flags & ORGAN_FAILING) && !brain.brain_death, "Воск не восстановил повреждённый мозг [species_type].")

// Отсутствие лёгких в схеме или временный отказ от дыхания не равны утрате обязательного органа.
/datum/unit_test/species_wax_optional_lungs/Run()
	for(var/uses_trait in list(FALSE, TRUE))
		var/datum/antagonist/heretic/heretic = allocate_wax_phylactery()
		var/mob/living/carbon/human/body = heretic.owner.current
		if(uses_trait)
			ADD_TRAIT(body, TRAIT_NOBREATH, TRAIT_GENERIC)
			var/obj/item/organ/lungs/lungs = body.getorganslot(ORGAN_SLOT_LUNGS)
			lungs.Remove(TRUE)
			allocated += lungs
		else
			var/datum/species/human/variant = new
			variant.set_organ_socket(ORGAN_SLOT_LUNGS, null)
			TEST_ASSERT(body.set_species(variant), "Не удалось создать анатомию без лёгких.")
		var/datum/eldritch_knowledge/base_wax/wax = heretic.get_knowledge(/datum/eldritch_knowledge/base_wax)
		var/datum/eldritch_knowledge/final_eldritch/wax_final/final_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/wax_final)
		var/turf/start = get_turf(body)
		var/turf/destination = locate(start.x + 3, start.y + 2, start.z)
		var/obj/item/candle/candle = cast_wax_anchor(wax, body, destination)
		TEST_ASSERT_NOTNULL(candle, "Не удалось создать свечу для тела без обязательных лёгких.")
		body.death()
		await_wax_phylactery(final_knowledge)
		TEST_ASSERT(body.stat != DEAD && get_turf(body) == destination && QDELETED(candle), "Тело без обязательных лёгких не вернулось к свече.")

// Человеческие сердце и лёгкие остаются обязательными, хотя не помечены ORGAN_VITAL.
/datum/unit_test/species_wax_missing_organs/Run()
	for(var/slot in list(ORGAN_SLOT_HEART, ORGAN_SLOT_LUNGS))
		var/datum/antagonist/heretic/heretic = allocate_wax_phylactery()
		var/mob/living/carbon/human/body = heretic.owner.current
		var/datum/eldritch_knowledge/base_wax/wax = heretic.get_knowledge(/datum/eldritch_knowledge/base_wax)
		var/datum/eldritch_knowledge/final_eldritch/wax_final/final_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/wax_final)
		var/turf/start = get_turf(body)
		var/obj/item/candle/candle = cast_wax_anchor(wax, body, locate(start.x + 2, start.y + 3, start.z))
		TEST_ASSERT_NOTNULL(candle, "Не удалось создать свечу перед извлечением [slot].")
		var/obj/item/organ/organ = body.getorganslot(slot)
		organ.Remove(TRUE)
		allocated += organ
		body.death()
		TEST_ASSERT(final_knowledge.phylactery_timer, "Возвращение без [slot] не было запрошено.")
		await_wax_phylactery(final_knowledge)
		TEST_ASSERT(body.stat == DEAD && get_turf(body) == start, "Воск поднял человеческое тело без [slot].")
		TEST_ASSERT(!QDELETED(candle) && COOLDOWN_FINISHED(final_knowledge, phylactery_cooldown), "Неудачная попытка без [slot] потратила свечу или перезарядку.")
