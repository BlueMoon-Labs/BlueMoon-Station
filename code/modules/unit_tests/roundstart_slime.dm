/datum/unit_test/roundstart_slime
	abstract_type = /datum/unit_test/roundstart_slime

/datum/unit_test/roundstart_slime/species_change/Run()
	var/mob/living/carbon/human/slime = allocate(/mob/living/carbon/human)
	slime.set_species(/datum/species/jelly/roundstartslime)
	TEST_ASSERT(isstartjelly(slime), "Стартовый слайм должен проходить проверку вида.")
	TEST_ASSERT_NOTNULL(slime.dna.species.organ_layout, "Стартовый слайм должен использовать явную схему.")
	TEST_ASSERT(slime.has_vital_organs(TRUE), "Штатное ядро стартового слайма не распознано.")
	TEST_ASSERT(!slime.needs_heart() && !slime.undergoing_cardiac_arrest(), "Слайму не нужно сердце.")
	slime.regenerate_organs()
	TEST_ASSERT_NULL(slime.getorganslot(ORGAN_SLOT_HEART), "У стартового слайма не должно быть сердца.")
	TEST_ASSERT(istype(slime.getorganslot(ORGAN_SLOT_BRAIN), /obj/item/organ/brain/slime), "Ядро слайма должно быть органом мозга.")
	TEST_ASSERT(istype(slime.getorganslot(ORGAN_SLOT_TONGUE), /obj/item/organ/tongue/jelly), "Язык слайма должен быть желейным.")
	TEST_ASSERT(istype(slime.getorganslot(ORGAN_SLOT_EYES), /obj/item/organ/eyes/roundstartslime), "Глазки слайма должны быть фотосенсорными.")
	TEST_ASSERT(istype(slime.getorganslot(ORGAN_SLOT_EARS), /obj/item/organ/ears/jelly), "Слуховые тельца слайма должны находиться в груди.")
	TEST_ASSERT(slime.intercept_zImpact(list(slime)) & FALL_INTERCEPTED, "Слайм должен мягко приземляться.")
	TEST_ASSERT(isnull(slime.ability_actions[INNATE_ABILITY_HUMANOID_CUSTOMIZATION]), "Старое меню смены формы не должно выдаваться слайму.")
	slime.set_species(/datum/species/human)
	TEST_ASSERT(!isstartjelly(slime) && slime.needs_heart() && slime.getorganslot(ORGAN_SLOT_HEART), "У человека должно быть сердце.")

/datum/unit_test/roundstart_slime/proc/block_transfer()
	SIGNAL_HANDLER
	return COMPONENT_STOP_MIND_TRANSFER

/datum/unit_test/roundstart_slime/core_recovery/Run()
	var/mob/living/carbon/human/slime = allocate(/mob/living/carbon/human)
	slime.set_species(/datum/species/jelly/roundstartslime)
	slime.mind_initialize()
	var/datum/mind/person = slime.mind
	allocated += person
	var/obj/item/organ/brain/slime/core = slime.getorganslot(ORGAN_SLOT_BRAIN)
	allocated += core
	var/original_origin = core.organ_origin
	var/obj/item/clothing/mask/breath/mask = allocate(/obj/item/clothing/mask/breath)
	slime.equip_to_slot(mask, ITEM_SLOT_MASK)
	core.gps_active = TRUE
	slime.set_stat(DEAD)
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	var/ejected = core.core_ejection(slime)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!ejected && !QDELETED(slime) && slime.stat == DEAD && slime.wear_mask == mask, "Запрет переноса уничтожил тело или сбросил его снаряжение.")
	TEST_ASSERT(core.owner == slime && slime.getorganslot(ORGAN_SLOT_BRAIN) == core && core.organ_origin == original_origin, "При отказе тело потеряло штатное ядро.")
	TEST_ASSERT(!core.core_ejected && !core.brainmob && person.current == slime && slime.mind == person, "Отказ выброса нарушил связь личности с телом.")
	TEST_ASSERT(core.core_ejection(slime), "После снятия запрета ядро не удалось извлечь.")
	var/mob/living/brain/resident = core.brainmob
	TEST_ASSERT(QDELETED(slime) && core.core_ejected && !core.owner && core.loc == run_loc_floor_bottom_left && mask.loc == core.loc, "Оболочка не распалась или потеряла вещи.")
	TEST_ASSERT(resident?.mind == person && person.current == resident && resident.loc == core, "После распада личность не перешла в ядро.")
	var/datum/component/gps/beacon = core.GetComponent(/datum/component/gps)
	TEST_ASSERT_NOTNULL(beacon, "При выбросе не включился маяк.")
	core.setOrganDamage(5)
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	var/regenerated = core.regenerate()
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!regenerated && !QDELETED(core) && !core.owner && core.loc == run_loc_floor_bottom_left, "После отмены восстановления ядро недоступно.")
	TEST_ASSERT(core.brainmob == resident && resident.mind == person && person.current == resident && resident.loc == core, "При отмене восстановления потеряна личность.")
	TEST_ASSERT(core.damage == 5 && core.gps_active && core.GetComponent(/datum/component/gps) == beacon, "Отказ восстановления вылечил ядро или отключил маяк.")
	for(var/mob/living/carbon/human/leftover in run_loc_floor_bottom_left)
		TEST_ASSERT(QDELETED(leftover), "При отмене восстановления осталось лишнее тело.")
	TEST_ASSERT(core.regenerate(), "Восстановление нельзя повторить после снятия запрета.")
	var/mob/living/carbon/human/restored = core.owner
	TEST_ASSERT(istype(restored) && isstartjelly(restored), "Ядро не подключено к восстановленному слайму.")
	allocated += restored
	var/datum/species/restored_species = restored.dna.species
	for(var/signal in restored_species.body_signal_handlers)
		TEST_ASSERT(restored_species.signal_procs?[restored]?[signal], "Копирование ДНК оборвало подписку восстановленного вида на [signal].")
	TEST_ASSERT(restored.mind == person && person.current == restored && !core.brainmob && QDELETED(resident), "Личность не перешла из ядра в новое тело.")
	TEST_ASSERT(!core.damage && !core.core_ejected && !core.gps_active && QDELETED(beacon), "Успешное восстановление не сбросило состояние ядра.")
	TEST_ASSERT(length(restored.bodyparts) == 1 && restored.get_bodypart(BODY_ZONE_CHEST), "После восстановления должен остаться только торс.")

/datum/unit_test/roundstart_slime/stale_ejection/Run()
	var/mob/living/carbon/human/slime = allocate(/mob/living/carbon/human)
	slime.set_species(/datum/species/jelly/roundstartslime)
	var/obj/item/organ/brain/slime/core = slime.getorganslot(ORGAN_SLOT_BRAIN)
	slime.set_stat(DEAD)
	slime.set_stat(CONSCIOUS)
	TEST_ASSERT(!core.core_ejection(slime) && !QDELETED(slime) && core.owner == slime, "Запоздалый выброс уничтожил ожившего слайма.")
	slime.set_stat(DEAD)
	core.Remove(special = TRUE)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
	recipient.set_species(/datum/species/jelly/roundstartslime)
	TEST_ASSERT(core.Insert(recipient, special = TRUE, drop_if_replaced = FALSE), "Не удалось пересадить ядро до отложенного выброса.")
	TEST_ASSERT(!core.core_ejection(slime) && !QDELETED(slime) && core.owner == recipient && !core.core_ejected, "Старый вызов затронул прежнее тело или пересаженное ядро.")

/datum/unit_test/roundstart_slime/head_regrowth/Run()
	var/mob/living/carbon/human/slime = allocate(/mob/living/carbon/human)
	slime.set_species(/datum/species/jelly/roundstartslime)
	var/obj/item/organ/tongue/original_tongue = slime.getorganslot(ORGAN_SLOT_TONGUE)
	var/obj/item/bodypart/head/head = slime.get_bodypart(BODY_ZONE_HEAD)
	head.drop_limb()
	qdel(head)
	TEST_ASSERT(slime.regenerate_limb(BODY_ZONE_HEAD), "Голова слайма должна отрасти.")
	TEST_ASSERT_EQUAL(slime.getorganslot(ORGAN_SLOT_TONGUE), original_tongue, "Регенерация не должна заменять сохранившийся желейный язык.")

	slime.dna.species.set_organ_socket(ORGAN_SLOT_TONGUE, new /datum/organ_socket/organ(/obj/item/organ/tongue/lizard), BODY_ZONE_HEAD, BODY_ZONE_PRECISE_MOUTH)
	var/obj/item/organ/tongue/lizard/custom_tongue = new
	custom_tongue.Insert(slime, drop_if_replaced = FALSE)
	head = slime.get_bodypart(BODY_ZONE_HEAD)
	head.drop_limb()
	qdel(head)
	TEST_ASSERT_NULL(slime.getorganslot(ORGAN_SLOT_TONGUE), "Ящерский язык должен отделиться вместе с головой.")
	slime.blood_volume = BLOOD_VOLUME_NORMAL
	var/datum/action/innate/ability/limb_regrowth/regrowth = slime.ability_actions[INNATE_ABILITY_LIMB_REGROWTH]
	regrowth.Activate()
	TEST_ASSERT(slime.get_bodypart(BODY_ZONE_HEAD), "Способность слайма должна восстановить голову.")
	TEST_ASSERT(istype(slime.getorganslot(ORGAN_SLOT_TONGUE), /obj/item/organ/tongue/lizard), "Вместе с головой должен отрасти выбранный язык.")
	TEST_ASSERT(slime.can_speak_language(/datum/language/common), "После регенерации слайм должен снова говорить на общегалактическом.")
	var/list/scan = medical_scan_results(slime, slime)
	TEST_ASSERT_EQUAL(length(scan["missingOrgans"]), 0, "Анализатор не должен сообщать об отсутствии языка или сердца у восстановившегося слайма.")

/datum/unit_test/roundstart_slime/jelly_volume/Run()
	var/mob/living/carbon/human/slime = allocate(/mob/living/carbon/human)
	slime.set_species(/datum/species/jelly/roundstartslime)
	slime.blood_volume = BLOOD_VOLUME_NORMAL - 5
	slime.nutrition = NUTRITION_LEVEL_FED
	var/old_nutrition = slime.nutrition
	slime.handle_blood(1, 1)
	TEST_ASSERT(slime.blood_volume > BLOOD_VOLUME_NORMAL - 5, "Слайм должен восстанавливать желе при достаточном питании.")
	TEST_ASSERT_EQUAL(slime.nutrition, old_nutrition, "Восстановление желе до безопасного порога не должно тратить питание.")
	slime.blood_volume = BLOOD_VOLUME_BAD - 1
	slime.nutrition = 0
	slime.handle_blood(1, 2)
	TEST_ASSERT(length(slime.get_missing_limbs()) > 0, "При нехватке желе слайм должен втягивать конечность.")
	slime.blood_volume = BLOOD_VOLUME_NORMAL
	slime.nutrition = NUTRITION_LEVEL_FED
	var/obj/item/clothing/mask/breath/mask = allocate(/obj/item/clothing/mask/breath)
	var/obj/item/tank/internals/plasma/tank = allocate(/obj/item/tank/internals/plasma)
	slime.equip_to_slot(mask, ITEM_SLOT_MASK)
	slime.put_in_hands(tank)
	slime.internal = tank
	var/before_breath = slime.blood_volume
	slime.breathe()
	TEST_ASSERT(slime.blood_volume > before_breath, "Вдыхание плазмы должно восполнять запас желе.")

/datum/unit_test/roundstart_slime/silver_slices/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/reagent_containers/food/snacks/pizza/margherita/pizza = allocate(/obj/item/reagent_containers/food/snacks/pizza/margherita)
	var/obj/item/reagent_containers/food/snacks/pizzaslice/margherita/slice = allocate(pizza.slice_path)
	ADD_TRAIT(pizza, TRAIT_FOOD_SILVER, INNATE_TRAIT)
	slice.OnCreatedFromProcessing(user, null, list(TOOL_PROCESSING_AMOUNT = pizza.slices_num), pizza)
	TEST_ASSERT(HAS_TRAIT(slice, TRAIT_FOOD_SILVER), "Порция должна наследовать признак еды из серебряного экстракта.")

/datum/unit_test/roundstart_slime/limb_mass
	var/obj/item/storage/box/receiver

/datum/unit_test/roundstart_slime/limb_mass/proc/claim_part(mob/living/carbon/body, obj/item/bodypart/part)
	SIGNAL_HANDLER
	part.forceMove(receiver)

/datum/unit_test/roundstart_slime/limb_mass/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/jelly/roundstartslime)
	var/datum/species/jelly/form = body.dna.species
	body.blood_volume = BLOOD_VOLUME_NORMAL
	var/obj/item/bodypart/arm = body.get_bodypart(BODY_ZONE_L_ARM)
	var/obj/item/bodypart/leg = body.get_bodypart(BODY_ZONE_L_LEG)
	allocated += list(arm, leg)
	TEST_ASSERT(arm.drop_limb() && body.blood_volume == BLOOD_VOLUME_NORMAL - 60, "При обычной потере руки нужно потерять ровно 60 желе.")
	TEST_ASSERT(leg.drop_limb(voluntary = TRUE) && body.blood_volume == BLOOD_VOLUME_NORMAL - 60, "Добровольное снятие отняло желе.")
	leg = body.get_bodypart(BODY_ZONE_R_LEG)
	var/obj/item/pen/pen = allocate(/obj/item/pen)
	pen.forceMove(leg)
	TEST_ASSERT(form.consume_limb(body) && QDELETED(leg) && pen.loc == get_turf(body), "Поглощение последней опоры уничтожило её содержимое.")
	TEST_ASSERT_EQUAL(body.blood_volume, BLOOD_VOLUME_NORMAL - 40, "Поглощение не вернуло 20 желе или повторно применило штраф.")
	receiver = allocate(/obj/item/storage/box)
	arm = body.get_bodypart(BODY_ZONE_R_ARM)
	RegisterSignal(body, COMSIG_CARBON_POST_REMOVE_LIMB, PROC_REF(claim_part))
	TEST_ASSERT(!form.consume_limb(body) && arm.loc == receiver && !QDELETED(arm), "Перехваченную часть нельзя поглотить.")
	TEST_ASSERT_EQUAL(body.blood_volume, BLOOD_VOLUME_NORMAL - 40, "Перехваченная часть принесла желе.")
	UnregisterSignal(body, COMSIG_CARBON_POST_REMOVE_LIMB)
	receiver = null

/datum/unit_test/roundstart_slime/protected_core/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/species/jelly/form = new
	form.limb_additions = list("upper_left" = new /datum/limb_slot(/obj/item/bodypart/l_arm, 3))
	form.set_organ_socket(ORGAN_SLOT_BRAIN, form.resolve_organ_socket(ORGAN_SLOT_BRAIN).socket, "upper_left")
	TEST_ASSERT(body.set_species(form), "Не удалось собрать слайма с ядром в третьей руке.")
	var/obj/item/bodypart/protected = body.get_bodypart("upper_left")
	var/obj/item/organ/brain/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	TEST_ASSERT(protected && (core in protected.get_organs()), "Ядро не попало в указанное место.")
	for(var/i in 1 to 4)
		TEST_ASSERT(form.consume_limb(body), "Слайм не поглотил одну из свободных конечностей.")
	var/volume = body.blood_volume
	TEST_ASSERT(!form.consume_limb(body) && body.blood_volume == volume, "Слайм получил желе за носитель сознания.")
	TEST_ASSERT(body.get_bodypart("upper_left") == protected && protected.owner == body && core.owner == body, "Вместе с последней рукой поглощено ядро.")

/datum/unit_test/roundstart_slime/claimed_limb/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/bodypart/arm = body.get_bodypart(BODY_ZONE_L_ARM)
	ADD_TRAIT(body, TRAIT_ONELIFE, TRAIT_SOURCE_UNIT_TESTS)
	arm.detaching = TRUE
	var/removed = arm.drop_limb()
	arm.detaching = FALSE
	TEST_ASSERT(!removed && !QDELETED(arm) && arm.owner == body && body.get_bodypart(BODY_ZONE_L_ARM) == arm, "Вложенное снятие уничтожило установленную руку при одной жизни.")
	REMOVE_TRAIT(body, TRAIT_ONELIFE, TRAIT_SOURCE_UNIT_TESTS)
	var/datum/component/protean_limb/cover = arm.AddComponent(/datum/component/protean_limb)
	TEST_ASSERT(SEND_SIGNAL(arm, COMSIG_BODYPART_CHECK_DISMEMBER, body, BRUTE, FALSE) & COMPONENT_LIMB_NO_BLEED, "Покрытие не сообщило об отсутствии кровотечения.")
	qdel(cover)
	TEST_ASSERT(!(SEND_SIGNAL(arm, COMSIG_BODYPART_CHECK_DISMEMBER, body, BRUTE, FALSE) & COMPONENT_LIMB_NO_BLEED), "Снятое покрытие защитило обычную конечность.")

/datum/unit_test/roundstart_slime/body_group/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/jelly/slime)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	person.active = TRUE
	var/datum/species/jelly/slime/form = body.dna.species
	var/datum/slime_body_group/group = form.body_group
	var/mob/living/carbon/human/imitation = allocate(/mob/living/carbon/human)
	TEST_ASSERT(body.dna.transfer_identity(imitation) && !group.contains_body(imitation) && !group.move_mind(body, imitation), "Копия ДНК присоединилась к связанным телам без деления.")
	body.blood_volume = BLOOD_VOLUME_SLIME_SPLIT
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	var/divided = form.slime_split.make_dupe()
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!divided && person.current == body && length(group.bodies) == 1 && !group.transferring && !form.slime_split.prepared_body, "Отказ деления оставил копию или заблокировал действие.")
	TEST_ASSERT_EQUAL(body.blood_volume, BLOOD_VOLUME_SLIME_SPLIT, "Отмена деления списала массу.")
	TEST_ASSERT(form.slime_split.make_dupe(), "Деление после отмены не завершилось.")
	var/mob/living/carbon/human/spare = person.current
	allocated += spare
	TEST_ASSERT(spare != body && !body.mind && group.contains_body(spare) && group.contains_body(body) && length(group.bodies) == 2, "Новая копия не вошла в исходную группу.")
	TEST_ASSERT_EQUAL(body.blood_volume, BLOOD_VOLUME_SLIME_SPLIT * 0.45, "Деление не сохранило 45% массы старого тела.")
	TEST_ASSERT(group.can_receive(body) && !group.can_receive(spare) && group.ui_host(spare) == spare, "Неверно определено свободное тело после деления.")
	var/list/data = group.ui_data(spare)
	TEST_ASSERT_EQUAL(length(data["bodies"]), 2, "Интерфейс потерял одноимённую копию.")
	body.mind_initialize()
	var/datum/mind/intruder = body.mind
	allocated += intruder
	intruder.active = TRUE
	data = group.ui_data(body)
	TEST_ASSERT(!group.ui_host(body) && !length(data["bodies"]) && !group.can_receive(body) && !group.move_mind(spare, body), "Посторонний получил доступ к группе или его вытеснили.")
	TEST_ASSERT(intruder.try_transfer_from(body, imitation) && group.move_mind(spare, body), "Не удалось вернуться в освободившееся тело.")
	spare.set_stat(UNCONSCIOUS)
	TEST_ASSERT(!group.move_mind(body, spare) && person.current == body, "Переход в бессознательную копию разрешён.")
	spare.set_stat(CONSCIOUS)
	body.set_stat(DEAD)
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	form.spec_death(FALSE, body)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(person.current == body && !spare.mind && !group.transferring, "Автоматический переход проигнорировал запрет.")
	form.spec_death(FALSE, body)
	TEST_ASSERT(person.current == spare && !body.mind && group.ui_host(spare) == spare, "После смерти не выбрано единственное свободное тело.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(!group.contains_body(body) && !group.move_mind(spare, body) && length(group.bodies) == 1, "Смена вида оставила доступ к старому телу.")
	qdel(spare)
	TEST_ASSERT(QDELETED(group) && !group.bodies && !group.controller, "После удаления последнего тела остались ссылки группы.")

/datum/unit_test/roundstart_slime/split_race
	var/mob/living/carbon/human/claimed

/datum/unit_test/roundstart_slime/split_race/proc/claim_copy(datum/mind/person, mob/living/carbon/human/target)
	SIGNAL_HANDLER
	claimed = target
	target.mind_initialize()

/datum/unit_test/roundstart_slime/split_race/proc/change_form(datum/mind/person, mob/living/carbon/human/target)
	SIGNAL_HANDLER
	target.set_species(/datum/species/human)

/datum/unit_test/roundstart_slime/split_race/proc/change_source(datum/mind/person, mob/living/carbon/human/target)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/body = person.current
	body.set_species(/datum/species/human)

/datum/unit_test/roundstart_slime/split_race/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/jelly/slime)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	person.active = TRUE
	var/datum/species/jelly/slime/form = body.dna.species
	body.blood_volume = BLOOD_VOLUME_SLIME_SPLIT
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(claim_copy))
	var/divided = form.slime_split.make_dupe()
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!divided && !QDELETED(claimed) && claimed.mind && claimed.mind != person && claimed.mind.current == claimed, "Отмена деления удалила занятую копию.")
	allocated += claimed
	allocated += claimed.mind
	TEST_ASSERT(!form.body_group.contains_body(claimed) && body.mind == person && body.blood_volume == BLOOD_VOLUME_SLIME_SPLIT, "Занятая копия получила доступ к группе или забрала массу.")
	claimed = null
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(change_form))
	divided = form.slime_split.make_dupe()
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!divided && person.current == body && !form.body_group.transferring && length(form.body_group.bodies) == 1 && body.blood_volume == BLOOD_VOLUME_SLIME_SPLIT, "Смена вида копии во время перехода не отменила деление.")
	var/datum/slime_body_group/group = form.body_group
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(change_source))
	divided = form.slime_split.make_dupe()
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!divided && person.current == body && body.mind == person && QDELETED(group) && !group.bodies, "При уходе исходной формы личность попала в копию или сохранилась пустая группа.")

/datum/unit_test/roundstart_slime/clone_group/Run()
	var/mob/living/carbon/human/source = allocate(/mob/living/carbon/human/econ_test_patient)
	source.set_species(/datum/species/jelly/slime)
	source.mind_initialize()
	var/datum/mind/person = source.mind
	allocated += person
	person.active = TRUE
	var/datum/species/jelly/slime/record = source.dna.species
	var/datum/slime_body_group/group = record.body_group
	source.blood_volume = BLOOD_VOLUME_SLIME_SPLIT
	TEST_ASSERT(record.slime_split.make_dupe(), "Не удалось создать запасное тело для проверки клона.")
	var/mob/living/carbon/human/spare = person.current
	allocated += spare
	TEST_ASSERT(group.move_mind(spare, source), "Разум не вернулся в исходное тело.")
	var/obj/machinery/clonepod/pod = allocate(/obj/machinery/clonepod)
	var/mob/living/carbon/human/clone = allocate(/mob/living/carbon/human)
	TEST_ASSERT(source.dna.transfer_identity(clone) && !group.contains_body(clone), "Заготовка клона получила прежнюю группу до переноса.")
	clone.forceMove(pod)
	pod.occupant = clone
	pod.clone_form = clone.dna.species
	pod.clonemind = person
	source.dna.delete_species = FALSE
	source.set_species(/datum/species/human)
	source.dna.delete_species = TRUE
	allocated += record
	TEST_ASSERT(!record.body_group && record.recorded_group?.resolve() == group, "Запись сканера не сохранила слабую ссылку на живую группу.")
	source.set_stat(DEAD)
	RegisterSignal(person, COMSIG_PRE_MIND_TRANSFER, PROC_REF(block_transfer))
	var/transferred = pod.transfer_clone(clone, person, source, record)
	UnregisterSignal(person, COMSIG_PRE_MIND_TRANSFER)
	TEST_ASSERT(!transferred && !group.contains_body(clone) && person.current == source, "Отклонённый клон получил доступ к группе.")
	TEST_ASSERT(pod.transfer_clone(clone, person, source, record) && group.contains_body(clone) && person.current == clone, "При подтверждённом клонировании группа не восстановлена.")
	clone.forceMove(get_turf(pod))
	TEST_ASSERT(group.move_mind(clone, spare) && person.current == spare, "Клон не может перейти в сохранённую копию.")

/datum/unit_test/roundstart_slime/extract_socket/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_CARBON_ENERGIZED_JELLY) & COMPONENT_JELLY_ABSORBED), "Обычный человек поглотил заряженное желе.")
	body.set_species(/datum/species/jelly/luminescent)
	var/datum/species/jelly/luminescent/form = body.dna.species
	var/datum/component/organ_socket/socket = body.get_organ_socket(ORGAN_SLOT_SLIME_EXTRACT)
	var/obj/item/slime_extract/yellow/extract = allocate(/obj/item/slime_extract/yellow)
	TEST_ASSERT(socket && body.put_in_active_hand(extract), "Не удалось подготовить гнездо экстракта.")
	extract.Uses = 0
	TEST_ASSERT(!form.integrate_extract.Activate() && !socket.item && body.get_active_held_item() == extract, "Потраченный экстракт занял место или исчез из руки.")
	extract.Uses = 1
	TEST_ASSERT(form.integrate_extract.Activate() && socket.item == extract && !body.is_holding(extract) && form.extract_minor.IsAvailable(), "Установленный экстракт остался в руке или недоступен.")
	TEST_ASSERT(form.integrate_extract.Activate() && !socket.item && body.get_active_held_item() == extract, "Извлечение не вернуло тот же предмет.")
	TEST_ASSERT(form.integrate_extract.Activate() && body.put_in_active_hand(extract) && !socket.item && !form.extract_major.IsAvailable(), "Экипировка внутри того же тела оставила за предметом гнездо.")
	TEST_ASSERT(form.integrate_extract.Activate(), "Повторная установка экстракта не удалась.")
	var/obj/item/storage/box/box = allocate(/obj/item/storage/box)
	extract.forceMove(box)
	TEST_ASSERT(!socket.item && !form.extract_minor.Activate() && extract.loc == box, "Предмет в другой ёмкости по-прежнему управляется телом.")
	TEST_ASSERT(socket.install(extract), "Свободное гнездо не принимает экстракт.")
	extract.moveToNullspace()
	TEST_ASSERT(!socket.item && !form.extract_major.IsAvailable(), "Перенос в nullspace сохранил встроенный экстракт.")
	TEST_ASSERT(socket.install(extract) && form.extract_minor.Activate(), "Не удалось усилить свечение.")
	var/expiry = form.extract_cooldown
	TEST_ASSERT(expiry == world.time + 1 MINUTES && form.glow_timer && form.glow_intensity == 5 && !form.extract_major.IsAvailable(), "Неверная длительность, сила или общий откат света.")
	TEST_ASSERT((SEND_SIGNAL(body, COMSIG_CARBON_ENERGIZED_JELLY) & COMPONENT_JELLY_ABSORBED) && form.extract_cooldown == expiry - 2 SECONDS, "Желе не сократило откат или обработано дважды.")
	qdel(extract)
	TEST_ASSERT(!socket.item && form.glow_timer && !form.extract_minor.IsAvailable(), "Удалённый предмет остался в гнезде или снял уже выданный эффект.")
	var/obj/item/slime_extract/adamantine/crystal = allocate(/obj/item/slime_extract/adamantine)
	form.extract_cooldown = 0
	body.brc_mitigation += 7
	var/old_mitigation = body.brc_mitigation
	var/old_armor = form.armor
	TEST_ASSERT(socket.install(crystal) && form.extract_minor.Activate() && form.armor_timer, "Экстракт не установил временную защиту.")
	qdel(crystal)
	TEST_ASSERT(!socket.item && form.armor == old_armor + 25 && body.brc_mitigation == old_mitigation + 30 && !form.harden(body), "Повторное затвердевание сложилось с первым или удаление кристалла сняло защиту.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(QDELETED(socket) && !form.armor_timer && !form.hardened_body && !form.glow_timer && !form.glow && form.armor == old_armor, "Старая форма удерживает таймер, гнездо или усиление.")
	TEST_ASSERT_EQUAL(body.brc_mitigation, old_mitigation, "Снятие защиты изменило постороннее сопротивление.")
	TEST_ASSERT(!(SEND_SIGNAL(body, COMSIG_CARBON_ENERGIZED_JELLY) & COMPONENT_JELLY_ABSORBED), "Подписка на желе пережила смену вида.")

/datum/unit_test/roundstart_slime/extract_interrupted/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/jelly/luminescent)
	var/datum/species/jelly/luminescent/form = body.dna.species
	var/obj/item/slime_extract/green/extract = allocate(/obj/item/slime_extract/green)
	TEST_ASSERT(body.put_in_active_hand(extract) && form.integrate_extract.Activate(), "Не удалось установить зелёный экстракт.")
	INVOKE_ASYNC(form.extract_minor, TYPE_PROC_REF(/datum/action/innate/use_extract, Activate))
	TEST_ASSERT(form.extract_check && LAZYFIND(body.do_afters, body), "Длительное превращение не началось.")
	form.extract_cooldown = 0
	TEST_ASSERT(!form.extract_major.Activate() && length(body.do_afters) == 1, "Повторный запрос запустил второе превращение.")
	TEST_ASSERT(form.integrate_extract.Activate() && form.integrate_extract.Activate() && !form.extract_check, "Переустановка того же экстракта сохранила старый запрос.")
	TEST_ASSERT(wait_for_var(body, NAMEOF(body, do_afters), null) && body.dna.species == form && form.extract_minor.IsAvailable(), "Повторная установка не прервала первое ожидание.")
	INVOKE_ASYNC(form.extract_minor, TYPE_PROC_REF(/datum/action/innate/use_extract, Activate))
	TEST_ASSERT(form.extract_check && LAZYFIND(body.do_afters, body), "Повторная активация не началась.")
	body.set_species(/datum/species/jelly/stargazer)
	TEST_ASSERT(wait_for_var(body, NAMEOF(body, do_afters), null) && !form.extract_check && istype(body.dna.species, /datum/species/jelly/stargazer), "Старая активация затронула новый вид.")
	TEST_ASSERT(extract.loc == get_turf(body) && (SEND_SIGNAL(body, COMSIG_CARBON_ENERGIZED_JELLY) & COMPONENT_JELLY_ABSORBED), "У альтернативной формы потерян общий ответ на желе или оставлен экстракт.")
