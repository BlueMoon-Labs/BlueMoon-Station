/datum/unit_test/dullahan_neckfire_lifecycle/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	body.AddComponent(/datum/component/dullahan)
	TEST_ASSERT(body.stat != DEAD && body.getorganslot(ORGAN_SLOT_BRAIN) == brain && brain.owner == body && !QDELETED(brain), "Отделение головы дуллахана извлекло или уничтожило исходный мозг.")
	TEST_ASSERT(body.mind == person && person.current == body, "Отделение головы дуллахана перенесло или потеряло личность.")
	for(var/slot in list(ORGAN_SLOT_BRAIN, ORGAN_SLOT_EYES, ORGAN_SLOT_TONGUE, ORGAN_SLOT_EARS))
		var/obj/item/organ/organ = body.getorganslot(slot)
		TEST_ASSERT(organ?.owner == body && organ.zone == "abstract" && !organ.installed_limb_id(body) && !body.anatomy_limb_id(slot), "Абстрактный орган [slot] ушёл с головой или сохранил физическую привязку к ней.")
	var/datum/component/neckfire/fire = body.AddComponent(/datum/component/neckfire, "FFAA00")
	TEST_ASSERT(fire && fire.neck_act?.owner == body && !body.get_bodypart(BODY_ZONE_HEAD), "Безголовое тело не получило действие шейного огня.")
	fire.neck_act.Trigger()
	var/datum/action/neckfire/previous_action = fire.neck_act
	var/obj/effect/dummy/luminescent_glow/previous_light = fire.glowth
	TEST_ASSERT(fire.is_glowing && fire.glow_enabled && previous_light?.loc == body, "Не удалось включить свечение шейного огня.")
	body.death()
	TEST_ASSERT(QDELETED(previous_action) && QDELETED(previous_light) && !fire.neck_act && !fire.glowth && !fire.is_glowing, "Смерть оставила активные действие или источник света.")
	brain.setOrganDamage(brain.maxHealth)
	TEST_ASSERT(!body.revive() && body.stat == DEAD && !fire.neck_act && !fire.glowth, "Отказ оживления преждевременно вернул шейный огонь.")
	brain.fully_heal_organ()
	TEST_ASSERT(body.revive(full_heal = TRUE) && !body.get_bodypart(BODY_ZONE_HEAD), "Реанимация не восстановила безголовое тело.")
	TEST_ASSERT(fire.neck_act?.owner == body && fire.is_glowing && fire.glowth?.loc == body && fire.glowth != previous_light, "Успешная реанимация не вернула действие и выбранное свечение.")
	previous_action = fire.neck_act
	previous_light = fire.glowth
	fire.lit(fire.color)
	TEST_ASSERT(fire.neck_act == previous_action && fire.glowth == previous_light && body.AddComponent(/datum/component/neckfire, "FFAA00") == fire, "Повторная активация создала второе действие, источник света или компонент.")
	var/fire_overlay_count = 0
	for(var/mutable_appearance/overlay as anything in body.overlays)
		if(overlay.icon == fire.neck_fire.icon && overlay.icon_state == "neckfire")
			fire_overlay_count++
	TEST_ASSERT_EQUAL(fire_overlay_count, 1, "Повторное добавление компонента удалило или продублировало видимый шейный огонь.")
	var/action_count = 0
	for(var/datum/action/neckfire/action in body.actions)
		action_count += (action.owner == body)
	TEST_ASSERT_EQUAL(action_count, 1, "После реанимации появился дубль действия шейного огня.")
	fire.neck_act.Trigger()
	TEST_ASSERT(!fire.glow_enabled && !fire.is_glowing && !fire.glowth, "Не удалось отключить восстановленное свечение.")
	body.death()
	TEST_ASSERT(body.revive(full_heal = TRUE) && fire.neck_act?.owner == body && !fire.glowth && !fire.is_glowing, "Повторная реанимация потеряла действие или сбросила выключенное свечение.")

/datum/unit_test/dullahan_neckfire_cleanup/Run()
	for(var/removal in list("quirk", "anatomy", "trait", "effect", "body"))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.dna.features["neckfire"] = TRUE
		body.dna.features["neckfire_color"] = "FFAA00"
		var/datum/quirk/dullahan/quirk = allocate(/datum/quirk/dullahan, body, FALSE)
		quirk.post_add()
		var/datum/component/dullahan/anatomy = body.GetComponent(/datum/component/dullahan)
		var/datum/component/neckfire/fire = body.GetComponent(/datum/component/neckfire)
		TEST_ASSERT(fire?.neck_act && anatomy, "Квирк не создал анатомию и шейный огонь.")
		fire.neck_act.Trigger()
		var/datum/action/neckfire/action = fire.neck_act
		var/obj/effect/dummy/luminescent_glow/glow = fire.glowth
		switch(removal)
			if("quirk")
				qdel(quirk)
			if("anatomy")
				qdel(anatomy)
			if("trait")
				REMOVE_TRAITS_IN(body, "dullahan_component")
			if("effect")
				qdel(fire)
			if("body")
				qdel(body)
		TEST_ASSERT(QDELETED(fire) && QDELETED(action) && QDELETED(glow) && !fire.signal_procs?[body], "Удаление [removal] оставило шейный огонь, действие, свет или подписки.")
		if(!QDELETED(body))
			body.death()
			body.revive(full_heal = TRUE)
			TEST_ASSERT(!body.GetComponent(/datum/component/neckfire) && !(locate(/datum/action/neckfire) in body.actions), "Удалённый шейный огонь вернулся после реанимации.")

/datum/unit_test/protean_folded_interfaces/Run()
	var/mob/living/carbon/human/protean/human = allocate(/mob/living/carbon/human/protean)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(human)
	var/obj/item/organ/brain/protean/brain = human.getorganslot(ORGAN_SLOT_BRAIN)
	TEST_ASSERT_NOTNULL(suit, "Protean получает собственный MOD")
	TEST_ASSERT(istype(brain), "Protean получает собственное ядро")
	brain.transform_delay = 0
	brain.transform_animation = 0
	brain.go_into_suit()
	for(var/attempt in 1 to 5)
		if(!brain.transform_user)
			break
		sleep(world.tick_lag)
	TEST_ASSERT_EQUAL(human.loc, suit, "Превращение перемещает Protean внутрь MOD")
	TEST_ASSERT(HAS_TRAIT(human, TRAIT_HANDS_BLOCKED), "Свёрнутая форма не получает доступ к физическим действиям")
	for(var/action_type in list(/datum/action/protean/ui, /datum/action/protean/pda, /datum/action/protean/transform))
		var/datum/action/ability = locate(action_type) in human.actions
		TEST_ASSERT_NOTNULL(ability, "Выдано действие [action_type]")
		TEST_ASSERT(ability.IsAvailable(), "Действие [action_type] доступно внутри MOD без рук")
	TEST_ASSERT_EQUAL(suit.ui_state(human), GLOB.protean_internal_state, "MOD использует состояние встроенного интерфейса")
	TEST_ASSERT_EQUAL(suit.integrated_pda.ui_state(human), GLOB.protean_internal_state, "ПДА использует состояние встроенного интерфейса")
	var/datum/action/innate/synth_system/system = locate() in human.actions
	TEST_ASSERT_NOTNULL(system, "Выдан системный монитор")
	TEST_ASSERT_EQUAL(system.ui_state(human), GLOB.protean_internal_state, "Системный монитор не требует свободных рук")
	var/obj/item/modular_computer/synth_internal/computer = system.ensure_virtual_computer()
	var/datum/computer_file/program/messenger/messenger = suit.integrated_pda.find_file_by_name("nt_messenger")
	TEST_ASSERT_NOTNULL(messenger, "Во встроенном ПДА установлена программа сообщений")
	TEST_ASSERT_EQUAL(messenger.ui_state(human), GLOB.protean_internal_state, "Программа ПДА сохраняет состояние встроенного интерфейса")
	var/datum/computer_file/program/program = allocate(/datum/computer_file/program)
	program.computer = computer
	TEST_ASSERT_EQUAL(program.ui_state(human), GLOB.protean_internal_state, "Приложения системного монитора также доступны без рук")
	var/mob/living/carbon/human/protean/other = allocate(/mob/living/carbon/human/protean)
	TEST_ASSERT_EQUAL(suit.integrated_pda.ui_status(other, suit.integrated_pda.ui_state(other)), UI_CLOSE, "Чужой Protean не получает доступ к ПДА")
	brain.leave_modsuit()
	for(var/attempt in 1 to 5)
		if(!brain.transform_user)
			break
		sleep(world.tick_lag)
	TEST_ASSERT(!brain.transform_user && human.back == suit && suit.wearer == human && isturf(human.loc), "При выходе из MOD не восстановилась носимая форма.")
	TEST_ASSERT(!human.remote_control && !(human in GLOB.protean_listeners) && !HAS_TRAIT_FROM(human, TRAIT_HANDS_BLOCKED, PROTEAN_TRAIT), "После выхода остались управление MOD или эффекты свёрнутой формы.")
	TEST_ASSERT(HAS_TRAIT_FROM(suit, TRAIT_NODROP, PROTEAN_TRAIT) && brain.installed_in(human), "При выходе потеряно ядро или крепление MOD.")

/datum/unit_test/protean_fold_blocked/proc/refuse_drop()
	SIGNAL_HANDLER
	return TRUE

/datum/unit_test/protean_fold_blocked/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	var/obj/item/organ/brain/protean/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(body)
	var/previous_visibility = body.invisibility
	TEST_ASSERT(body.back == suit && suit.wearer == body && HAS_TRAIT_FROM(suit, TRAIT_NODROP, PROTEAN_TRAIT), "Встроенный MOD не закреплён за контрольным телом.")
	RegisterSignal(suit, COMSIG_MOB_ITEM_DROPPING, PROC_REF(refuse_drop))
	brain.go_into_suit(TRUE)
	UnregisterSignal(suit, COMSIG_MOB_ITEM_DROPPING)
	TEST_ASSERT(body.back == suit && suit.loc == body && body.loc != suit && !brain.transform_user && body.invisibility == previous_visibility, "Прерванное сворачивание не вернуло тело и MOD в исходное состояние.")
	TEST_ASSERT(!HAS_TRAIT_FROM(body, TRAIT_HANDS_BLOCKED, PROTEAN_TRAIT) && !(body in GLOB.protean_listeners), "После отказа снять MOD остались блокировка рук или подписка свёрнутой формы.")
	TEST_ASSERT(HAS_TRAIT_FROM(suit, TRAIT_NODROP, PROTEAN_TRAIT), "При отказе снять MOD пропало закрепление костюма за телом.")
	RegisterSignal(suit, COMSIG_MOB_ITEM_DROPPING, PROC_REF(refuse_drop))
	var/datum/species/mammal/protean/form = body.dna.species
	TEST_ASSERT(!form.prepare_outfit(body) && body.back == suit && suit.loc == body, "Выдача экипировки продолжилась после отказа снять встроенный MOD.")
	body.death()
	var/deadline = world.time + 5 SECONDS
	while(brain.retreat_timer_id && world.time < deadline)
		sleep(world.tick_lag)
	TEST_ASSERT(body.stat == DEAD && brain.dead && !brain.retreat_timer_id, "После смерти не отработала аварийная попытка сворачивания.")
	TEST_ASSERT(body.back == suit && HAS_TRAIT_FROM(suit, TRAIT_NODROP, PROTEAN_TRAIT) && !brain.transform_user && body.invisibility == previous_visibility, "Срыв аварийного сворачивания оставил тело невидимым или открепил MOD.")
	TEST_ASSERT(!HAS_TRAIT_FROM(body, TRAIT_HANDS_BLOCKED, PROTEAN_TRAIT) && !(body in GLOB.protean_listeners), "При аварийной отмене остались эффекты свёрнутой формы.")

/datum/unit_test/protean_refactory_capacity/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(body)
	var/obj/item/organ/stomach/protean/factory = body.getorganslot(ORGAN_SLOT_STOMACH)
	var/stock_capacity = suit.core.max_charge_amount()
	var/stock_charge = suit.get_charge()
	factory.Remove(TRUE)
	allocated += factory
	TEST_ASSERT(factory.apply_organ_modification(/datum/organ_modification/refactory/reserve), "Не установлена модификация запаса металла.")
	TEST_ASSERT(factory.Insert(body, special = TRUE), "Не возвращён расширенный рефакторий.")
	TEST_ASSERT_EQUAL(suit.get_charge(), stock_charge, "Расширение рефактория создало металл.")
	TEST_ASSERT(suit.core.max_charge_amount() > stock_capacity, "MOD не видит расширенную ёмкость рефактория.")
	suit.core.add_charge(suit.core.max_charge_amount())
	TEST_ASSERT(factory.metal == factory.metal_max && suit.get_charge_percent() == 100, "Полный модифицированный рефакторий не соответствует 100% MOD.")
	factory.Remove(TRUE)
	TEST_ASSERT(!suit.get_charge() && !suit.get_charge_percent() && !suit.core.add_charge(1), "MOD использовал извлечённый рефакторий.")
	var/obj/item/organ/stomach/protean/stock = allocate(/obj/item/organ/stomach/protean)
	TEST_ASSERT(stock.Insert(body, special = TRUE) && suit.core.max_charge_amount() == stock_capacity, "После замены MOD сохранил ёмкость предыдущего рефактория.")

/datum/unit_test/protean_refactory_transfer
	var/mob/living/carbon/human/protean/recipient

/datum/unit_test/protean_refactory_transfer/proc/transfer(mob/living/carbon/body)
	SIGNAL_HANDLER
	UnregisterSignal(body, COMSIG_CARBON_UPDATEHEALTH)
	var/obj/item/organ/stomach/protean/factory = body.getorganslot(ORGAN_SLOT_STOMACH)
	factory.Remove(TRUE)
	factory.Insert(recipient, special = TRUE, drop_if_replaced = FALSE)

/datum/unit_test/protean_refactory_transfer/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	recipient = allocate(/mob/living/carbon/human/protean)
	var/obj/item/organ/stomach/protean/factory = body.getorganslot(ORGAN_SLOT_STOMACH)
	factory.metal = 0
	RegisterSignal(body, COMSIG_CARBON_UPDATEHEALTH, PROC_REF(transfer))
	factory.handle_metabolism(2)
	TEST_ASSERT(factory.installed_in(recipient), "Не удалось пересадить рефакторий во время обработки голода.")
	TEST_ASSERT(!recipient.has_movespeed_modifier(/datum/movespeed_modifier/protean_starvation) && !body.has_movespeed_modifier(/datum/movespeed_modifier/protean_starvation), "Эффект голода старого тика остался на доноре или перешёл к реципиенту.")
	factory.handle_metabolism(2)
	TEST_ASSERT(recipient.has_movespeed_modifier(/datum/movespeed_modifier/protean_starvation), "Новый владелец не получил собственный эффект голода.")
	var/mob/living/carbon/human/donor = recipient
	recipient = body
	recipient.blood_volume = BLOOD_VOLUME_NORMAL - 50
	var/previous_blood = recipient.blood_volume
	factory.metal = factory.metal_max
	donor.adjustBruteLoss(10, forced = TRUE, only_organic = FALSE)
	var/previous_damage = donor.getBruteLoss()
	RegisterSignal(donor, COMSIG_CARBON_UPDATEHEALTH, PROC_REF(transfer))
	factory.handle_metabolism(2)
	TEST_ASSERT(factory.installed_in(recipient) && donor.getBruteLoss() < previous_damage, "Рефакторий не был пересажен после ремонта.")
	TEST_ASSERT_EQUAL(recipient.blood_volume, previous_blood, "Пересадка продолжила восстановление крови в новом теле.")
	TEST_ASSERT(factory.metal < factory.metal_max - factory.metal_max / PROTEAN_METABOLISM_RATE * 2, "Восстановление повреждений при пересадке обошлось бесплатно.")

/datum/unit_test/protean_orchestrator/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/organ/stomach/protean/factory = body.getorganslot(ORGAN_SLOT_STOMACH)
	factory.metal = 0
	factory.handle_metabolism(2)
	var/datum/movespeed_modifier/protean_starvation/starvation = body.has_movespeed_modifier(/datum/movespeed_modifier/protean_starvation)
	TEST_ASSERT_NOTNULL(starvation, "Не удалось создать независимое замедление от голода.")
	var/obj/item/organ/heart/protean/orchestrator = body.getorganslot(ORGAN_SLOT_HEART)
	orchestrator.Remove(TRUE)
	allocated += orchestrator
	core.handle_orchestrator(body.getorganslot(ORGAN_SLOT_HEART))
	var/datum/movespeed_modifier/protean_slowdown/slowdown = body.has_movespeed_modifier(/datum/movespeed_modifier/protean_slowdown)
	TEST_ASSERT_EQUAL(slowdown?.multiplicative_slowdown, PROTEAN_STARVATION_SLOWDOWN, "Без оркестратора изменилась сила замедления.")
	// Сравниваем абсолютный срок. Вычитание дробного world.time из срока в DM может округлить остаток.
	TEST_ASSERT_EQUAL(core.orchestrator_cooldown, world.time + PROTEAN_ORGAN_WARNING_TIME, "Без оркестратора изменился период проверки.")
	COOLDOWN_RESET(core, orchestrator_cooldown)
	core.handle_orchestrator(body.getorganslot(ORGAN_SLOT_HEART))
	TEST_ASSERT(body.has_movespeed_modifier(/datum/movespeed_modifier/protean_slowdown) == slowdown && slowdown.multiplicative_slowdown == PROTEAN_STARVATION_SLOWDOWN, "Повторная проверка создала новое замедление или усилила прежнее.")
	TEST_ASSERT(orchestrator.Insert(body, special = TRUE), "Не удалось вернуть оркестратор.")
	core.handle_orchestrator(orchestrator)
	TEST_ASSERT(body.has_movespeed_modifier(/datum/movespeed_modifier/protean_slowdown) == slowdown, "Возврат оркестратора досрочно снял замедление.")
	core.remove_for_transformation()
	allocated += core
	TEST_ASSERT(!core.owner && !body.has_movespeed_modifier(/datum/movespeed_modifier/protean_slowdown), "После извлечения ядра на теле осталось его замедление.")
	TEST_ASSERT(body.has_movespeed_modifier(/datum/movespeed_modifier/protean_starvation) == starvation && COOLDOWN_FINISHED(core, orchestrator_cooldown), "Извлечение ядра сняло замедление рефактория или сохранило период старой установки.")

/datum/unit_test/protean_orchestrator/transfer
	var/mob/living/carbon/human/protean/recipient

/datum/unit_test/protean_orchestrator/transfer/proc/transfer_core(mob/living/carbon/body)
	SIGNAL_HANDLER
	UnregisterSignal(body, list(COMSIG_LIVING_STATUS_KNOCKDOWN, COMSIG_CARBON_UPDATEHEALTH))
	var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	core.remove_for_transformation()
	core.Insert(recipient, special = TRUE, no_id_transfer = TRUE, drop_if_replaced = FALSE)

/datum/unit_test/protean_orchestrator/transfer/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	recipient = allocate(/mob/living/carbon/human/protean)
	var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/organ/heart/protean/orchestrator = body.getorganslot(ORGAN_SLOT_HEART)
	orchestrator.Remove(TRUE)
	allocated += orchestrator
	RegisterSignal(body, COMSIG_LIVING_STATUS_KNOCKDOWN, PROC_REF(transfer_core))
	core.handle_orchestrator(body.getorganslot(ORGAN_SLOT_HEART))
	TEST_ASSERT(core.installed_in(recipient) && istype(recipient.getorganslot(ORGAN_SLOT_HEART), /obj/item/organ/heart/protean), "Не удалось пересадить ядро в тело с исправным оркестратором.")
	TEST_ASSERT(!recipient.has_movespeed_modifier(/datum/movespeed_modifier/protean_slowdown) && !body.has_movespeed_modifier(/datum/movespeed_modifier/protean_slowdown), "Ядро продолжило накладывать замедление после пересадки во время падения.")
	TEST_ASSERT(COOLDOWN_FINISHED(core, orchestrator_cooldown), "Старый вызов запустил задержку проверки оркестратора у нового владельца.")
	recipient = null

/datum/unit_test/protean_orchestrator/transfer/refactory/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	recipient = allocate(/mob/living/carbon/human/protean)
	var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/organ/stomach/protean/factory = body.getorganslot(ORGAN_SLOT_STOMACH)
	factory.Remove(TRUE)
	allocated += factory
	var/damage = body.getBruteLoss()
	RegisterSignal(body, COMSIG_CARBON_UPDATEHEALTH, PROC_REF(transfer_core))
	core.handle_refactory(body.getorganslot(ORGAN_SLOT_STOMACH))
	TEST_ASSERT(core.installed_in(recipient) && body.getBruteLoss() > damage && !recipient.getBruteLoss(), "Пересадка ядра при разрушении наномассы изменила получателя урона.")
	TEST_ASSERT(COOLDOWN_FINISHED(core, refactory_cooldown), "Новому владельцу ядра достался отсчёт предупреждения о чужом рефактории.")
	recipient = null

/datum/unit_test/protean_module_failure/Run()
	for(var/fault in list(ORGAN_FAILING, ORGAN_SYNTHETIC_EMP))
		var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
		var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
		var/obj/item/organ/stomach/protean/factory = body.getorganslot(ORGAN_SLOT_STOMACH)
		var/obj/item/organ/heart/protean/orchestrator = body.getorganslot(ORGAN_SLOT_HEART)
		if(fault == ORGAN_FAILING)
			factory.setOrganDamage(factory.maxHealth)
			orchestrator.setOrganDamage(orchestrator.maxHealth)
		else
			factory.organ_flags |= ORGAN_SYNTHETIC_EMP
			orchestrator.organ_flags |= ORGAN_SYNTHETIC_EMP
		var/damage = body.getBruteLoss()
		core.handle_refactory(factory)
		TEST_ASSERT(body.getBruteLoss() > damage, "Отказавший рефакторий продолжил поддерживать целостность наномассы.")
		core.handle_orchestrator(orchestrator)
		var/datum/movespeed_modifier/protean_slowdown/slowdown = body.has_movespeed_modifier(/datum/movespeed_modifier/protean_slowdown)
		TEST_ASSERT(slowdown?.multiplicative_slowdown == PROTEAN_STARVATION_SLOWDOWN, "Отказавший оркестратор не ограничил движение.")
		factory.fully_heal_organ()
		orchestrator.fully_heal_organ()
		damage = body.getBruteLoss()
		core.handle_refactory(factory)
		TEST_ASSERT_EQUAL(body.getBruteLoss(), damage, "После ремонта рефактория наномасса продолжила разрушаться.")
		COOLDOWN_RESET(core, orchestrator_cooldown)
		core.handle_orchestrator(orchestrator)
		TEST_ASSERT(!body.has_movespeed_modifier(/datum/movespeed_modifier/protean_slowdown), "Ремонт оркестратора не восстановил движение.")
		core.transform_animation = 0
		core.go_into_suit(TRUE)
		sleep(world.tick_lag)
		var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(body)
		TEST_ASSERT(body.loc == suit, "Не удалось свернуться для проверки сохранённого режима покоя.")
		factory.organ_flags |= fault
		orchestrator.organ_flags |= fault
		damage = body.getBruteLoss()
		COOLDOWN_RESET(core, orchestrator_cooldown)
		core.handle_refactory(factory)
		core.handle_orchestrator(orchestrator)
		TEST_ASSERT(body.getBruteLoss() == damage && !body.has_movespeed_modifier(/datum/movespeed_modifier/protean_slowdown), "Отказы модулей нарушили покой внутри собственного MOD.")

/datum/unit_test/protean_module_failure/transfer
	var/mob/living/carbon/human/protean/recipient
	var/module_slot = ORGAN_SLOT_HEART

/datum/unit_test/protean_module_failure/transfer/proc/transfer_module(mob/living/carbon/body)
	SIGNAL_HANDLER
	UnregisterSignal(body, list(COMSIG_LIVING_STATUS_KNOCKDOWN, COMSIG_CARBON_UPDATEHEALTH))
	var/obj/item/organ/module = body.getorganslot(module_slot)
	module.Remove(TRUE)
	module.Insert(recipient, special = TRUE)

/datum/unit_test/protean_module_failure/transfer/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	recipient = allocate(/mob/living/carbon/human/protean)
	var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/organ/heart/protean/orchestrator = body.getorganslot(module_slot)
	orchestrator.setOrganDamage(orchestrator.maxHealth)
	RegisterSignal(body, COMSIG_LIVING_STATUS_KNOCKDOWN, PROC_REF(transfer_module))
	core.handle_orchestrator(orchestrator)
	TEST_ASSERT(orchestrator.installed_in(recipient), "Не удалось пересадить отказавший оркестратор во время падения.")
	TEST_ASSERT(!body.has_movespeed_modifier(/datum/movespeed_modifier/protean_slowdown) && !recipient.has_movespeed_modifier(/datum/movespeed_modifier/protean_slowdown), "Старая проверка модуля оставила замедление после пересадки.")
	TEST_ASSERT(COOLDOWN_FINISHED(core, orchestrator_cooldown), "Пересадка модуля не отменила старый отсчёт проверки.")
	recipient = null

/datum/unit_test/protean_module_failure/transfer/refactory/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	recipient = allocate(/mob/living/carbon/human/protean)
	module_slot = ORGAN_SLOT_STOMACH
	var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/organ/stomach/protean/factory = body.getorganslot(module_slot)
	factory.organ_flags |= ORGAN_SYNTHETIC_EMP
	RegisterSignal(body, COMSIG_CARBON_UPDATEHEALTH, PROC_REF(transfer_module))
	core.handle_refactory(factory)
	TEST_ASSERT(factory.installed_in(recipient) && body.getBruteLoss() > 0 && !recipient.getBruteLoss(), "Пересадка отказавшего рефактория изменила получателя урона.")
	TEST_ASSERT(COOLDOWN_FINISHED(core, refactory_cooldown), "После пересадки рефактория продолжилась старая проверка.")
	recipient = null

/datum/unit_test/protean_module_failure/revival/Run()
	for(var/fault in list(ORGAN_FAILING, ORGAN_SYNTHETIC_EMP))
		var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
		var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
		var/obj/item/organ/stomach/protean/factory = body.getorganslot(ORGAN_SLOT_STOMACH)
		core.dead = TRUE
		body.death()
		if(fault == ORGAN_FAILING)
			factory.setOrganDamage(factory.maxHealth)
		else
			factory.organ_flags |= ORGAN_SYNTHETIC_EMP
		core.revive_timer()
		TEST_ASSERT(!core.repair_task?.resolve(), "Неработоспособный рефакторий запустил восстановление тела.")
		core.revive()
		TEST_ASSERT(body.stat == DEAD && core.dead && (factory.organ_flags & fault), "Оживление бесплатно отремонтировало отказавший рефакторий.")
		factory.fully_heal_organ()
		core.revive_timer()
		TEST_ASSERT(core.repair_task?.resolve(), "После ремонта рефакторий не принял новую задачу восстановления.")
		var/datum/organ_task/task = core.repair_task.resolve()
		if(fault == ORGAN_FAILING)
			factory.setOrganDamage(factory.maxHealth)
		else
			factory.organ_flags |= ORGAN_SYNTHETIC_EMP
		task.invoke_work()
		sleep(world.tick_lag)
		TEST_ASSERT(body.stat == DEAD && core.dead && !core.repair_task?.resolve(), "Отказ рефактория после начала ремонта не остановил оживление.")
		factory.fully_heal_organ()
		TEST_ASSERT(!factory.damage && !(factory.organ_flags & fault), "Ремонт не устранил причину отказа рефактория.")
		core.revive()
		TEST_ASSERT(body.stat != DEAD && !core.dead, "Исправный рефакторий не восстановил тело после устранения отказа.")

/datum/unit_test/protean_trait_immunities/Run()
	var/mob/living/carbon/human/protean/human = allocate(/mob/living/carbon/human/protean)
	var/obj/item/bodypart/arm = human.get_bodypart(BODY_ZONE_L_ARM)
	arm.receive_damage(brute = 15, wound_bonus = 1000, can_dismember = FALSE)
	arm.force_wound_upwards(/datum/wound/blunt/critical)
	TEST_ASSERT(arm.brute_dam > 0, "Защита от ран не должна блокировать физический урон.")
	TEST_ASSERT(!length(arm.wounds) && !length(human.all_wounds), "Протеан получил рану.")

	human.reagents.add_reagent(/datum/reagent/toxin, 5)
	var/datum/reagent/toxin/poison = human.reagents.get_reagent(/datum/reagent/toxin)
	TEST_ASSERT_NOTNULL(poison, "Токсин не попал в организм протеана.")
	poison.on_mob_life(human)
	TEST_ASSERT_EQUAL(human.getToxLoss(), 0, "Обычный токсин отравил протеана.")
	TEST_ASSERT(!human.apply_damage(5, TOX), "Заблокированный урон засчитан как попадание.")
	human.setToxLoss(10)
	TEST_ASSERT_EQUAL(human.getToxLoss(), 0, "Прямая установка обошла иммунитет к токсинам.")
	human.setToxLoss(10, forced = TRUE)
	human.adjustToxLoss(-2)
	TEST_ASSERT(human.getToxLoss() > 0 && human.getToxLoss() < 10, "Иммунитет помешал принудительной установке урона или лечению.")

	TEST_ASSERT(!human.has_genes(), "Геном протеана доступен сканеру.")
	TEST_ASSERT(!human.dna.mutation_in_sequence(RACEMUT), "У протеана доступен ген превращения в обезьяну.")
	human.dna.add_mutation(XRAY, MUT_EXTRA)
	TEST_ASSERT_NULL(human.dna.get_mutation(XRAY), "Протеан получил дополнительную мутацию.")
	human.set_species(/datum/species/human)
	TEST_ASSERT(human.has_genes(), "Геном остался недоступен после смены вида.")
	var/previous_tox = human.getToxLoss()
	poison.on_mob_life(human)
	TEST_ASSERT(human.getToxLoss() > previous_tox, "После смены вида обычный токсин по-прежнему не наносит урон.")

/datum/unit_test/geneless_trait_lifecycle/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	patient.dna.add_mutation(XRAY, MUT_EXTRA)
	TEST_ASSERT_NOTNULL(patient.dna.get_mutation(XRAY), "Контрольная мутация не появилась.")
	ADD_TRAIT(patient, TRAIT_GENELESS, TRAIT_SOURCE_UNIT_TESTS)
	TEST_ASSERT_NULL(patient.dna.get_mutation(XRAY), "Выдача трейта оставила активную мутацию.")
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_XRAY_VISION), "После отключения гена сохранилось рентгеновское зрение.")
	var/obj/item/dnainjector/timed/hulk/injector = allocate(/obj/item/dnainjector/timed/hulk)
	var/radiation_before = patient.radiation
	TEST_ASSERT(!injector.inject(patient, patient), "Временный инъектор сработал без генома.")
	TEST_ASSERT_EQUAL(patient.radiation, radiation_before, "Заблокированная инъекция облучила пациента.")
	patient.dna.add_mutation(TK, MUT_OTHER)
	TEST_ASSERT_NOTNULL(patient.dna.get_mutation(TK), "Защита заблокировала телекинез модуля MOD.")
	patient.dna.remove_mutation(TK)
	REMOVE_TRAIT(patient, TRAIT_GENELESS, TRAIT_SOURCE_UNIT_TESTS)
	TEST_ASSERT(patient.dna.mutation_in_sequence(RACEMUT), "Снятие трейта не вернуло доступ к последовательности ДНК.")

/datum/unit_test/toxin_immunity_damage_types/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	ADD_TRAIT(patient, TRAIT_TOXIMMUNE, TRAIT_SOURCE_UNIT_TESTS)
	patient.adjustToxLoss(5, toxins_type = TOX_OMNI)
	TEST_ASSERT_EQUAL(patient.getToxLoss(), 0, "Универсальный токсический урон обошёл защиту органика.")
	ADD_TRAIT(patient, TRAIT_TOXINLOVER, TRAIT_SOURCE_UNIT_TESTS)
	var/blood_before = patient.blood_volume
	patient.adjustToxLoss(-5)
	TEST_ASSERT_EQUAL(patient.getToxLoss(), 0, "Инверсия лечения обошла иммунитет к токсинам.")
	TEST_ASSERT_EQUAL(patient.blood_volume, blood_before, "Заблокированный урон уменьшил объём крови.")
	ADD_TRAIT(patient, TRAIT_ROBOTIC_ORGANISM, TRAIT_SOURCE_UNIT_TESTS)
	patient.adjustToxLoss(5, toxins_type = TOX_SYSCORRUPT)
	TEST_ASSERT(patient.getToxLoss(TOX_SYSCORRUPT) > 0, "Защита от токсинов заблокировала повреждение систем.")

/datum/unit_test/wound_immunity_lifecycle/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/obj/item/bodypart/arm = patient.get_bodypart(BODY_ZONE_R_ARM)
	arm.force_wound_upwards(/datum/wound/blunt/severe)
	TEST_ASSERT(length(patient.all_wounds), "Контрольный перелом не появился.")
	ADD_TRAIT(patient, TRAIT_NEVER_WOUNDED, TRAIT_SOURCE_UNIT_TESTS)
	TEST_ASSERT(!length(arm.wounds) && !length(patient.all_wounds), "После выдачи защиты остался перелом.")
	var/datum/wound/blunt/severe/fracture = allocate(/datum/wound/blunt/severe)
	fracture.apply_wound(arm, silent = TRUE)
	arm.painless_wound_roll(WOUND_BLUNT, 30, 1000, 0)
	TEST_ASSERT(!length(arm.wounds) && !length(patient.all_wounds), "Прямое наложение раны или дробь обошли защиту.")
	REMOVE_TRAIT(patient, TRAIT_NEVER_WOUNDED, TRAIT_SOURCE_UNIT_TESTS)
	arm.force_wound_upwards(/datum/wound/blunt/severe)
	TEST_ASSERT(length(patient.all_wounds), "Защита продолжает действовать после снятия трейта.")
	arm.drop_limb()
	ADD_TRAIT(patient, TRAIT_NEVER_WOUNDED, TRAIT_SOURCE_UNIT_TESTS)
	arm.attach_limb(patient)
	TEST_ASSERT_EQUAL(arm.owner, patient, "Не удалось присоединить руку с переломом.")
	TEST_ASSERT(!length(arm.wounds) && !length(patient.all_wounds), "Перелом вернулся через пришитую конечность.")

/datum/unit_test/protean_genetic_damage/Run()
	var/mob/living/carbon/human/protean/human = allocate(/mob/living/carbon/human/protean)
	var/initial_health = human.health
	var/obj/item/held_item = allocate(/obj/item)
	TEST_ASSERT_EQUAL(human.stat, CONSCIOUS, "Protean начинает проверку в сознании")
	TEST_ASSERT(human.put_in_hands(held_item), "Protean держит предмет перед получением урона")
	human.apply_damage(20, CLONE)
	TEST_ASSERT_EQUAL(human.getCloneLoss(), 0, "Наниты не накапливают генетический урон через apply_damage")
	TEST_ASSERT_EQUAL(human.health, initial_health, "Генетический урон не уменьшает здоровье Protean")
	human.setCloneLoss(human.maxHealth * 2)
	TEST_ASSERT_EQUAL(human.getCloneLoss(), 0, "Прямая установка генетического урона очищается при обычном обновлении здоровья")
	TEST_ASSERT_EQUAL(human.health, initial_health, "Прямая установка генетического урона не уменьшает здоровье Protean")
	TEST_ASSERT_EQUAL(human.stat, CONSCIOUS, "Прямая установка генетического урона не лишает Protean сознания")
	TEST_ASSERT(human.is_holding(held_item), "Генетический урон не заставляет Protean выронить предмет")
	human.setCloneLoss(human.maxHealth * 2, updating_health = FALSE)
	human.updatehealth()
	TEST_ASSERT_EQUAL(human.getCloneLoss(), 0, "Пересчёт здоровья очищает ранее накопленный генетический урон")
	TEST_ASSERT_EQUAL(human.health, initial_health, "Накопленный генетический урон не уменьшает здоровье при пересчёте")
	TEST_ASSERT_EQUAL(human.stat, CONSCIOUS, "Очистка накопленного генетического урона не лишает Protean сознания")
	TEST_ASSERT(human.is_holding(held_item), "Очистка накопленного генетического урона не заставляет выронить предмет")

/datum/unit_test/protean_genetic_damage_godmode/Run()
	var/mob/living/carbon/human/protean/human = allocate(/mob/living/carbon/human/protean)
	var/initial_health = human.health
	human.setCloneLoss(human.maxHealth * 2, updating_health = FALSE)
	human.status_flags |= GODMODE
	human.updatehealth()
	TEST_ASSERT_EQUAL(human.getCloneLoss(), 0, "Пересчёт здоровья очищает накопленный генетический урон даже при GODMODE")
	TEST_ASSERT_EQUAL(human.health, initial_health, "Очистка генетического урона при GODMODE сохраняет здоровье")
	human.status_flags &= ~GODMODE

	var/mob/living/carbon/human/ordinary_human = allocate(/mob/living/carbon/human)
	ordinary_human.setCloneLoss(20, updating_health = FALSE)
	ordinary_human.status_flags |= GODMODE
	ordinary_human.updatehealth()
	TEST_ASSERT_EQUAL(ordinary_human.getCloneLoss(), 20, "GODMODE не очищает генетический урон у других рас")
	ordinary_human.setCloneLoss(0)
	TEST_ASSERT_EQUAL(ordinary_human.getCloneLoss(), 20, "GODMODE по-прежнему блокирует обычный сброс генетического урона")
	ordinary_human.setCloneLoss(40)
	TEST_ASSERT_EQUAL(ordinary_human.getCloneLoss(), 20, "GODMODE по-прежнему блокирует увеличение генетического урона")
	ordinary_human.setCloneLoss(0, forced = TRUE)
	TEST_ASSERT_EQUAL(ordinary_human.getCloneLoss(), 0, "Явный forced по-прежнему разрешает сброс урона при GODMODE")
	ordinary_human.status_flags &= ~GODMODE

/datum/unit_test/protean_tongue_ph
	var/speech_count = 0

/datum/unit_test/protean_tongue_ph/Run()
	var/mob/living/carbon/human/protean/human = allocate(/mob/living/carbon/human/protean)
	var/datum/reagents/drink = allocate(/datum/reagents)
	drink.add_reagent(/datum/reagent/water, 10)
	RegisterSignal(human, COMSIG_MOB_SAY, PROC_REF(on_speech))
	human.last_taste_time = world.time - 10 SECONDS
	TEST_ASSERT(human.taste(drink), "Protean пробует напиток")
	TEST_ASSERT_EQUAL(speech_count, 0, "Обычное питьё не заставляет Protean объявлять pH")
	var/obj/item/organ/tongue/cybernetic/protean/tongue = human.getorganslot(ORGAN_SLOT_TONGUE)
	tongue.emp_act(PROTEAN_EMP_THRESHOLD)
	TEST_ASSERT_EQUAL(speech_count, 0, "ЭМИ не возвращает принудительные объявления pH у Protean")
	var/obj/item/organ/tongue/cybernetic/ordinary_tongue = allocate(/obj/item/organ/tongue/cybernetic)
	ordinary_tongue.Insert(human, special = TRUE, drop_if_replaced = FALSE)
	human.last_taste_time = world.time - 10 SECONDS
	TEST_ASSERT(human.taste(drink), "Обычный киберъязык также пробует напиток")
	TEST_ASSERT_EQUAL(speech_count, 1, "У обычного киберъязыка объявление pH сохраняется")
	UnregisterSignal(human, COMSIG_MOB_SAY)

/datum/unit_test/protean_tongue_ph/proc/on_speech(datum/source, list/speech_args)
	SIGNAL_HANDLER
	speech_count++

/datum/unit_test/protean_assimilation/proc/reject_core(mob/living/carbon/body, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(istype(organ, /obj/item/organ/brain/protean))
		organ.remove_for_transformation()

/datum/unit_test/protean_assimilation/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	var/datum/species/mammal/protean/form = body.dna.species
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(body)
	var/obj/item/organ/brain/protean/old_core = body.getorganslot(ORGAN_SLOT_BRAIN)
	old_core.remove_for_transformation()
	allocated += old_core
	var/obj/item/organ/brain/donor = allocate(/obj/item/organ/brain)
	TEST_ASSERT(donor.Insert(body, special = TRUE), "Чужой мозг не принят для ассимиляции.")
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	RegisterSignal(body, COMSIG_MOB_ORGAN_ADD, PROC_REF(reject_core))
	TEST_ASSERT(!form.assimilate_organ(body, donor), "Отклонённое ядро принято за установленное.")
	UnregisterSignal(body, COMSIG_MOB_ORGAN_ADD)
	TEST_ASSERT(donor.owner == body && !donor.brainmob && body.mind == person && person.current == body && !form.assimilating, "Откат не вернул мозг или переместил личность.")
	TEST_ASSERT(!LAZYACCESS(donor.comp_lookup, COMSIG_ORGAN_REMOVED), "Возврат мозга повторно запустил отклонённую ассимиляцию.")
	TEST_ASSERT(form.assimilate_organ(body, donor) && QDELETED(donor), "Повторная попытка ассимиляции не заменила мозг.")
	var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	TEST_ASSERT(istype(core) && core != old_core && !core.brainmob && body.mind == person && person.current == body && get_protean_modsuit(body) == suit, "Замена мозга изменила MOD или владельца личности.")
	var/obj/item/organ/heart/foreign = allocate(/obj/item/organ/heart)
	TEST_ASSERT(foreign.Insert(body, drop_if_replaced = FALSE), "Не удалось установить чужое сердце.")
	foreign.Remove(TRUE)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	TEST_ASSERT(foreign.Insert(other, drop_if_replaced = FALSE) && !form.assimilate_organ(body, foreign) && foreign.owner == other, "Старая форма поглотила пересаженный орган.")
	TEST_ASSERT(!form.can_assimilate(body, core), "Наниты пытаются поглотить собственное ядро.")
	var/obj/item/organ/eyes/eyes = allocate(/obj/item/organ/eyes)
	TEST_ASSERT(eyes.Insert(body, drop_if_replaced = FALSE) && LAZYACCESS(eyes.comp_lookup, COMSIG_ORGAN_REMOVED), "Ассимиляция глаз не была отложена.")
	var/mob/living/carbon/human/protean/control = allocate(/mob/living/carbon/human/protean)
	var/obj/item/organ/eyes/control_eyes = allocate(/obj/item/organ/eyes)
	TEST_ASSERT(control_eyes.Insert(control, drop_if_replaced = FALSE), "Не удалось начать контрольную ассимиляцию.")
	body.set_species(/datum/species/human)
	TEST_ASSERT(eyes.installed_in(body) && !LAZYACCESS(eyes.comp_lookup, COMSIG_ORGAN_REMOVED), "Потеря вида не отменила обработку уже принятых глаз.")
	for(var/attempt in 1 to 15)
		if(QDELETED(control_eyes))
			break
		sleep(0.2 SECONDS)
	TEST_ASSERT(QDELETED(control_eyes) && istype(control.getorganslot(ORGAN_SLOT_EYES), /obj/item/organ/eyes/protean), "Контрольная ассимиляция не завершилась.")
	TEST_ASSERT(eyes.installed_in(body) && foreign.installed_in(other), "Старый таймер изменил органы после потери вида или пересадки.")

/datum/unit_test/protean_repair_layout/Run()
	var/mob/living/carbon/human/body = allocate_four_arm_body(FALSE, /datum/species/mammal/protean)
	var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	TEST_ASSERT(body.supports_brain_operation(BRAIN_OP_REPAIR) && !body.supports_brain_operation(BRAIN_OP_REBOOT), "Ремонт ядра Protean должен быть доступен отдельно от перезагрузки IPC.")
	TEST_ASSERT(istype(core) && core.limb_cache["upper_left"] && core.limb_cache[BODY_ZONE_L_ARM], "Кэш объединяет две левые руки.")
	var/obj/item/bodypart/primary = body.get_bodypart(BODY_ZONE_L_ARM)
	var/obj/item/bodypart/extra = body.get_bodypart("upper_left")
	primary.drop_limb(TRUE)
	extra.drop_limb(TRUE)
	allocated += primary
	allocated += extra
	TEST_ASSERT(core.has_repairable_damage(body) && core.rebuild_limbs(body), "Восстановление не обнаружило обе потерянные руки.")
	var/obj/item/bodypart/restored_primary = body.get_bodypart(BODY_ZONE_L_ARM)
	var/obj/item/bodypart/restored_extra = body.get_bodypart("upper_left")
	TEST_ASSERT(restored_primary && restored_extra && restored_primary != restored_extra && restored_primary.held_index == 1 && restored_extra.held_index == 3, "Ремонт объединил руки или изменил их индексы.")
	var/obj/item/organ/eyes/robotic/transplant = allocate(/obj/item/organ/eyes/robotic)
	TEST_ASSERT(transplant.Insert(body), "Не удалось установить совместимые донорские глаза.")
	transplant.setOrganDamage(10)
	TEST_ASSERT(core.rebuild_organs(body) && body.getorganslot(ORGAN_SLOT_EYES) == transplant && !transplant.damage, "Ремонт уничтожил донорский орган или оставил повреждение.")

/datum/unit_test/protean_revive_interrupted/proc/remove_core(mob/living/carbon/body)
	SIGNAL_HANDLER
	var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	core?.Remove(TRUE)

/datum/unit_test/protean_revive_interrupted/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	core.dead = TRUE
	body.death()
	RegisterSignal(body, COMSIG_LIVING_REVIVE, PROC_REF(remove_core))
	core.revive()
	allocated += core
	TEST_ASSERT(core.dead && !core.owner && !core.repair_task?.resolve() && !core.retreat_timer_id && !core.retreat_animation_timer_id, "Прерванное оживление пометило снятое ядро живым или оставило таймер.")

/datum/unit_test/protean_revive_before_retreat/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/organ/stomach/protean/factory = body.getorganslot(ORGAN_SLOT_STOMACH)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(body)
	var/turf/origin = get_turf(body)
	var/metal = factory.metal
	body.death()
	var/timer = core.retreat_timer_id
	TEST_ASSERT(body.stat == DEAD && timer && !core.dead, "Смерть не поставила отложенное сворачивание в очередь.")
	TEST_ASSERT(body.revive(full_heal = TRUE, admin_revive = TRUE), "Не удалось оживить Protean до сворачивания.")
	TEST_ASSERT(isnull(timeleft(timer)) && !core.retreat_timer_id, "Оживление оставило таймер предыдущей смерти в очереди.")
	sleep(world.tick_lag)
	TEST_ASSERT(body.stat != DEAD && core.installed_in(body) && !core.dead && !core.transform_user && !core.retreat_animation_timer_id, "Таймер предыдущей смерти пометил живое ядро погибшим или не завершился.")
	TEST_ASSERT(body.loc == origin && body.back == suit && suit.wearer == body && !body.remote_control, "После оживления прошлый таймер переместил тело в MOD.")
	TEST_ASSERT(!HAS_TRAIT_FROM(body, TRAIT_HANDS_BLOCKED, PROTEAN_TRAIT) && !(body in GLOB.protean_listeners), "После оживления появились эффекты свёрнутой формы.")
	TEST_ASSERT(!QDELETED(factory) && factory.installed_in(body) && factory.metal == metal, "Оживление до сворачивания не сохранило фабрику и запас металла.")
	// Отмена старого перехода не должна мешать сворачиванию при следующей смерти.
	body.death()
	TEST_ASSERT(core.retreat_timer_id && core.retreat_timer_id != timer, "При повторной смерти не назначено новое сворачивание.")
	var/deadline = world.time + 5 SECONDS
	while((core.retreat_timer_id || core.transform_user) && world.time < deadline)
		sleep(world.tick_lag)
	TEST_ASSERT(body.stat == DEAD && core.installed_in(body) && core.dead && body.loc == suit && !core.transform_user && !core.retreat_animation_timer_id, "Повторная смерть не завершила сворачивание того же ядра в исходный MOD.")
	TEST_ASSERT(QDELETED(factory) && !body.getorganslot(ORGAN_SLOT_STOMACH), "Повторная смерть не разрушила фабрику после завершения сворачивания.")

/datum/unit_test/protean_revive_during_retreat/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/organ/stomach/protean/factory = body.getorganslot(ORGAN_SLOT_STOMACH)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(body)
	var/obj/item/mod/module/storage/storage = locate() in suit.modules
	var/obj/item/tool = allocate(/obj/item/screwdriver)
	TEST_ASSERT(storage?.mod_storage.handle_item_insertion(tool, TRUE) && tool.loc == suit, "Не удалось положить предмет во встроенный MOD.")
	var/previous_visibility = body.invisibility
	var/metal = factory.metal
	body.death()
	var/deadline = world.time + 5 SECONDS
	while(body.loc != suit && world.time < deadline)
		sleep(world.tick_lag)
	var/timer = core.retreat_animation_timer_id
	TEST_ASSERT(body.stat == DEAD && body.loc == suit && core.dead && core.transform_user == body && timer, "Аварийное сворачивание не дошло до анимации.")
	body.health = HEALTH_THRESHOLD_DEAD
	TEST_ASSERT(!body.revive() && body.stat == DEAD && core.dead && core.retreat_animation_timer_id == timer && !isnull(timeleft(timer)), "Неудачная попытка оживления прервала сворачивание погибшего Protean.")
	var/remaining = timeleft(timer)
	TEST_ASSERT(body.revive(full_heal = TRUE, admin_revive = TRUE), "Не удалось оживить Protean во время сворачивания.")
	TEST_ASSERT(isnull(timeleft(timer)) && !core.retreat_animation_timer_id, "Успешное оживление не отменило завершение анимации.")
	// Проверяем и продолжение старой анимации, даже если оживление уже сняло блокировку.
	sleep(remaining + world.tick_lag)
	TEST_ASSERT(body.stat != DEAD && core.installed_in(body) && !core.dead && !core.transform_user && !core.retreat_timer_id, "Оживление во время сворачивания оставило ядро неактивным.")
	TEST_ASSERT(body.invisibility == previous_visibility && body.loc == suit && body.remote_control == suit && get_protean_modsuit(body) == suit, "После оживления потеряны видимость или управление собственным MOD.")
	TEST_ASSERT(body.mind == person && person.current == body && storage.mod == suit && (storage in suit.modules) && tool.loc == suit, "Оживление изменило владельца тела или потеряло содержимое MOD.")
	TEST_ASSERT(!QDELETED(factory) && factory.installed_in(body) && factory.metal == metal, "Старая анимация уничтожила фабрику или запас металла уже живого Protean.")

/datum/unit_test/protean_mod_storage
	var/body_moved = FALSE

/datum/unit_test/protean_mod_storage/proc/on_move()
	SIGNAL_HANDLER
	body_moved = TRUE

/datum/unit_test/protean_mod_storage/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	body.mind_initialize()
	var/datum/mind/person = body.mind
	allocated += person
	var/mob/living/carbon/human/installer = allocate(/mob/living/carbon/human)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(body)
	var/obj/item/mod/control/pre_equipped/standard/other = allocate(/obj/item/mod/control/pre_equipped/standard)
	var/obj/item/mod/module/storage/original = locate() in suit.modules
	var/obj/item/mod/module/storage/incoming = locate() in other.modules
	var/obj/item/mod/module/flashlight/lamp = locate() in other.modules
	var/obj/item/tool = allocate(/obj/item/screwdriver)
	var/obj/item/cargo = allocate(/obj/item/wrench)
	TEST_ASSERT(original?.mod_storage.handle_item_insertion(tool, TRUE) && incoming?.mod_storage.handle_item_insertion(cargo, TRUE), "Не удалось заполнить оба хранилища.")
	var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/organ/stomach/protean/factory = body.getorganslot(ORGAN_SLOT_STOMACH)
	var/metal = factory.metal
	core.transform_animation = 0
	core.go_into_suit(TRUE)
	sleep(world.tick_lag)
	TEST_ASSERT(body.loc == suit && body.remote_control == suit && installer.put_in_active_hand(other), "Не удалось свернуть тело или взять внешний MOD.")
	RegisterSignal(body, COMSIG_MOVABLE_MOVED, PROC_REF(on_move))
	TEST_ASSERT(suit.assimilate_modsuit(installer, other), "Ассимиляция совместимого MOD отклонена.")
	TEST_ASSERT(suit.stored_modsuit == other && !other.loc && !original.mod && (original in suit.cached_modules) && incoming.mod == suit && lamp.mod == suit, "Поглощение потеряло модуль или не сохранило исходное хранилище.")
	TEST_ASSERT(tool.loc == suit && cargo.loc == suit, "Ассимиляция потеряла содержимое одного из MOD.")
	TEST_ASSERT(suit.unassimilate_modsuit(installer, TRUE), "Разделение костюмов не удалось.")
	TEST_ASSERT(original.mod == suit && incoming.mod == other && lamp.mod == other && !suit.stored_modsuit && !length(suit.cached_modules) && !length(suit.native_modules), "После разделения модули не вернулись в свои MOD.")
	TEST_ASSERT(tool.loc == suit && cargo.loc == suit && original.mod_storage && installer.is_holding(other), "После разделения пропали вещи, доступ к ним или извлечённый костюм.")
	TEST_ASSERT(!body_moved && body.loc == suit && body.remote_control == suit && (body in GLOB.protean_listeners), "При смене хранилища MOD перекладывает свёрнутое тело как вещь.")
	TEST_ASSERT(core.installed_in(body) && factory.installed_in(body) && factory.metal == metal && body.mind == person && person.current == body, "Смена хранилища изменила носитель личности или ресурс рефактория.")

/datum/unit_test/protean_outfit
	var/removed_count = 0
	var/obj/item/storage/backpack/occupant

/datum/unit_test/protean_outfit/proc/on_removed(mob/living/user, obj/item/item)
	SIGNAL_HANDLER
	if(istype(item, /obj/item/mod/control/pre_equipped/standard))
		removed_count++

/datum/unit_test/protean_outfit/proc/on_slot_cleared(mob/living/carbon/human/user, obj/item/item, slot)
	SIGNAL_HANDLER
	if(slot == ITEM_SLOT_BACK)
		UnregisterSignal(user, COMSIG_HUMAN_SLOT_CLEARED)
		user.equip_to_slot_if_possible(occupant, ITEM_SLOT_BACK)

/datum/unit_test/protean_outfit/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	var/datum/species/mammal/protean/form = body.dna.species
	var/obj/item/mod/control/pre_equipped/protean/suit = form.prepare_outfit(body)
	var/obj/item/storage/backpack/bag = allocate(/obj/item/storage/backpack)
	var/obj/item/tool = allocate(/obj/item/screwdriver)
	tool.forceMove(bag)
	TEST_ASSERT(suit && body.equip_to_slot_if_possible(bag, ITEM_SLOT_BACK), "Не удалось выдать должностной рюкзак.")
	form.finish_outfit(body, suit)
	TEST_ASSERT(body.back == suit && suit.wearer == body && QDELETED(bag) && tool.loc == suit, "Рюкзак не отдал вещи в собственный MOD.")
	var/obj/item/mod/control/pre_equipped/standard/other = allocate(/obj/item/mod/control/pre_equipped/standard)
	var/obj/item/cargo = allocate(/obj/item/wrench)
	cargo.forceMove(other)
	TEST_ASSERT(form.prepare_outfit(body) == suit && body.equip_to_slot_if_possible(other, ITEM_SLOT_BACK), "Не удалось выдать должностной MOD.")
	RegisterSignal(body, COMSIG_MOB_UNEQUIPPED_ITEM, PROC_REF(on_removed))
	form.finish_outfit(body, suit)
	TEST_ASSERT(removed_count == 1 && body.back == suit && suit.stored_modsuit == other && !other.loc, "Должностной MOD не усвоен или дважды снят с тела.")
	TEST_ASSERT(tool.loc == suit && cargo.loc == suit, "При переодевании потеряны вещи из старого или нового хранилища.")
	TEST_ASSERT(suit.unassimilate_modsuit(body) && body.is_holding(other) && body.back == suit, "Владелец не смог извлечь должностной MOD.")
	TEST_ASSERT(form.prepare_outfit(body) == suit, "Встроенный MOD не освободил спину.")
	bag = allocate(/obj/item/storage/backpack)
	occupant = allocate(/obj/item/storage/backpack)
	tool.forceMove(bag)
	TEST_ASSERT(body.equip_to_slot_if_possible(bag, ITEM_SLOT_BACK), "Не удалось подготовить замену при снятии рюкзака.")
	RegisterSignal(body, COMSIG_HUMAN_SLOT_CLEARED, PROC_REF(on_slot_cleared))
	form.finish_outfit(body, suit)
	TEST_ASSERT(body.back == occupant && body.is_holding(bag) && tool.loc == bag, "При занятии спины обработчиком замена вытеснена или снятый рюкзак потерян.")

/datum/unit_test/protean_mod_destroy/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(body)
	var/obj/item/mod/control/pre_equipped/standard/other = allocate(/obj/item/mod/control/pre_equipped/standard)
	var/obj/item/mod/module/storage/storage = locate() in other.modules
	var/obj/item/mod/module/flashlight/lamp = locate() in other.modules
	var/obj/item/tool = allocate(/obj/item/wrench)
	TEST_ASSERT(storage?.mod_storage.handle_item_insertion(tool, TRUE) && body.put_in_active_hand(other) && suit.assimilate_modsuit(body, other), "Не удалось подготовить поглощённый MOD.")
	TEST_ASSERT(lamp?.mod == suit && storage.mod == suit && tool.loc == suit, "Модули и вещь не перешли во встроенный корпус.")
	qdel(suit)
	TEST_ASSERT(!QDELETED(other) && get_turf(other) == get_turf(body), "Удаление встроенного MOD потеряло внешнюю оболочку.")
	TEST_ASSERT(!QDELETED(lamp) && lamp.mod == other && !QDELETED(storage) && storage.mod == other && storage.mod_storage, "Удаление встроенного корпуса уничтожило чужие модули.")
	TEST_ASSERT(!QDELETED(tool) && get_turf(tool) == get_turf(body), "Вещь из хранилища исчезла при удалении корпуса.")
	var/obj/item/mod/control/pre_equipped/protean/restored = get_protean_modsuit(body)
	TEST_ASSERT(!QDELETED(restored) && restored != suit && body.back == restored && restored.get_protean() == body, "Живое тело не получило новый собственный корпус.")

/datum/unit_test/protean_mod_nullspace/proc/fold(mob/living/carbon/human/protean/body)
	body.mind_initialize()
	allocated += body.mind
	var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(body)
	core.transform_animation = 0
	core.go_into_suit(TRUE)
	sleep(world.tick_lag)
	if(body.loc != suit || body.remote_control != suit)
		return null
	suit.moveToNullspace()
	return suit

/datum/unit_test/protean_mod_nullspace/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	var/obj/item/mod/control/pre_equipped/protean/suit = fold(body)
	TEST_ASSERT(!QDELETED(suit) && !suit.loc && body.loc == suit, "Не удалось подготовить свёрнутый MOD вне карты.")
	var/datum/mind/person = body.mind
	var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	qdel(suit)
	TEST_ASSERT(QDELETED(suit) && !QDELETED(body) && !body.loc && body.stat == DEAD, "Уничтожение MOD вне карты должно оставить тело погибшего Protean.")
	TEST_ASSERT(core.installed_in(body) && core.dead && !body.getorganslot(ORGAN_SLOT_STOMACH) && body.mind == person && person.current == body, "После разрушения MOD потерялись ядро или личность либо сохранилась фабрика.")
	TEST_ASSERT(!body.remote_control && !(body in GLOB.protean_listeners), "У погибшего осталось управление уничтоженным MOD.")

/datum/unit_test/protean_mod_nullspace/species_loss/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	var/obj/item/mod/control/pre_equipped/protean/suit = fold(body)
	TEST_ASSERT(!QDELETED(suit) && !suit.loc && body.loc == suit, "Не удалось подготовить смену вида внутри MOD вне карты.")
	var/datum/mind/person = body.mind
	TEST_ASSERT(body.set_species(/datum/species/human) && !QDELETED(body) && !body.loc && body.stat != DEAD, "Смена вида внутри MOD вне карты потеряла живое тело.")
	TEST_ASSERT(QDELETED(suit) && !body.remote_control && !(body in GLOB.protean_listeners), "Смена вида вне карты сохранила MOD или его управление.")
	TEST_ASSERT(body.mind == person && person.current == body, "Смена вида внутри MOD изменила владельца тела.")

/datum/unit_test/protean_refactory_install
	var/mob/living/carbon/human/protean/patient
	var/obj/item/organ/stomach/protean/other

/datum/unit_test/protean_refactory_install/proc/occupy_slot(mob/living/user, obj/item/item)
	SIGNAL_HANDLER
	UnregisterSignal(user, COMSIG_MOB_UNEQUIPPED_ITEM)
	other.Insert(patient, special = TRUE)

/datum/unit_test/protean_refactory_install/Run()
	patient = allocate(/mob/living/carbon/human/protean)
	var/mob/living/carbon/human/installer = allocate(/mob/living/carbon/human)
	var/obj/item/organ/brain/protean/core = patient.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(patient)
	core.transform_animation = 0
	core.go_into_suit(TRUE)
	sleep(world.tick_lag)
	core.dead = TRUE
	patient.death()
	qdel(patient.getorganslot(ORGAN_SLOT_STOMACH))
	suit.toggle_state(MOD_OPEN)
	var/obj/item/organ/stomach/protean/replacement = allocate(/obj/item/organ/stomach/protean)
	other = allocate(/obj/item/organ/stomach/protean)
	TEST_ASSERT(patient.loc == suit && suit.is_open() && core.can_repair() && installer.put_in_active_hand(replacement), "Не удалось подготовить ремонт свёрнутого тела.")
	RegisterSignal(installer, COMSIG_MOB_UNEQUIPPED_ITEM, PROC_REF(occupy_slot))
	suit.install_refactory(replacement, installer)
	TEST_ASSERT(other.installed_in(patient) && !core.repair_task?.resolve(), "После занятия слота чужим обработчиком операция заменила его орган или запустила восстановление.")
	TEST_ASSERT(!replacement.owner && installer.is_holding(replacement), "Отменённая операция не вернула свободный рефакторий в руки.")
	other.Remove(TRUE)
	suit.install_refactory(replacement, installer)
	TEST_ASSERT(replacement.installed_in(patient) && core.repair_task?.resolve(), "Штатная установка в освободившийся слот не запустила ремонт.")
	var/datum/organ_task/first = core.repair_task.resolve()
	var/first_timer = first.timer_id
	replacement.Remove(TRUE)
	TEST_ASSERT(QDELETED(first) && isnull(timeleft(first_timer)) && !core.repair_task?.resolve(), "Снятие рефактория оставило активным старое восстановление.")
	TEST_ASSERT(replacement.Insert(patient, special = TRUE), "Рефакторий не вернулся после отмены ремонта.")
	core.revive_timer()
	var/datum/organ_task/second = core.repair_task?.resolve()
	TEST_ASSERT(!QDELETED(second) && second != first, "Повторная установка продолжила прежний ремонт.")
	core.Remove(TRUE)
	allocated += core
	TEST_ASSERT(QDELETED(second) && !core.repair_task?.resolve(), "При извлечении ядра остался таймер восстановления.")
	patient = null
	other = null

/datum/unit_test/protean_refactory_install/failed/Run()
	patient = allocate(/mob/living/carbon/human/protean)
	var/mob/living/carbon/human/installer = allocate(/mob/living/carbon/human)
	var/obj/item/organ/brain/protean/core = patient.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(patient)
	var/obj/item/organ/stomach/protean/failed = patient.getorganslot(ORGAN_SLOT_STOMACH)
	core.transform_animation = 0
	core.go_into_suit(TRUE)
	sleep(world.tick_lag)
	core.dead = TRUE
	patient.death()
	suit.toggle_state(MOD_OPEN)
	failed.setOrganDamage(failed.maxHealth)
	var/old_metal = failed.metal
	var/obj/item/organ/stomach/protean/replacement = allocate(/obj/item/organ/stomach/protean)
	var/new_metal = replacement.metal
	TEST_ASSERT(patient.loc == suit && suit.is_open() && installer.put_in_active_hand(replacement), "Не удалось подготовить замену неисправного рефактория.")
	suit.install_refactory(replacement, installer)
	TEST_ASSERT(replacement.installed_in(patient) && core.repair_task?.resolve(), "Замена неисправного рефактория через панель MOD не запустила восстановление.")
	allocated += failed
	TEST_ASSERT(!QDELETED(failed) && !failed.owner && failed.loc && failed.metal == old_metal && replacement.metal == new_metal, "Замена потеряла старый рефакторий или изменила запас металла.")
	core.cancel_repair()
	replacement.organ_flags |= ORGAN_SYNTHETIC_EMP
	TEST_ASSERT(installer.put_in_active_hand(failed), "Не удалось взять повреждённый модуль для проверки отказа.")
	suit.install_refactory(failed, installer)
	TEST_ASSERT(replacement.installed_in(patient) && !core.repair_task?.resolve() && installer.is_holding(failed), "Панель приняла неисправную замену или возобновила ремонт отключённого модуля.")
	patient = null

/datum/unit_test/protean_refactory_install/replaced_during_wait/proc/replace_slot()
	other.Insert(patient, special = TRUE)

/datum/unit_test/protean_refactory_install/replaced_during_wait/Run()
	patient = allocate(/mob/living/carbon/human/protean)
	var/mob/living/carbon/human/installer = allocate(/mob/living/carbon/human)
	var/obj/item/organ/brain/protean/core = patient.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(patient)
	var/obj/item/organ/stomach/protean/failed = patient.getorganslot(ORGAN_SLOT_STOMACH)
	core.transform_animation = 0
	core.go_into_suit(TRUE)
	sleep(world.tick_lag)
	core.dead = TRUE
	patient.death()
	suit.toggle_state(MOD_OPEN)
	failed.organ_flags |= ORGAN_SYNTHETIC_EMP
	allocated += failed
	var/obj/item/organ/stomach/protean/replacement = allocate(/obj/item/organ/stomach/protean)
	other = allocate(/obj/item/organ/stomach/protean)
	TEST_ASSERT(patient.loc == suit && suit.is_open() && installer.put_in_active_hand(replacement), "Не удалось подготовить проверку устаревшей замены рефактория.")
	addtimer(CALLBACK(src, PROC_REF(replace_slot)), 1 SECONDS)
	suit.install_refactory(replacement, installer)
	TEST_ASSERT(other.installed_in(patient) && installer.is_holding(replacement) && !core.repair_task?.resolve(), "Завершение старого ожидания вытеснило новый рефакторий или запустило чужой ремонт.")
	TEST_ASSERT(!QDELETED(failed) && !failed.owner && failed.loc, "Прерванная замена потеряла исходный рефакторий.")
	patient = null
	other = null

/datum/unit_test/protean_mass_forms/Run()
	var/mob/living/carbon/human/protean/body = allocate(/mob/living/carbon/human/protean)
	var/datum/species/mammal/protean/form = body.dna.species
	var/datum/action/innate/ability/slime_blobform/protean/puddle = locate() in form.form_abilities
	var/obj/item/organ/stomach/protean/factory = body.getorganslot(ORGAN_SLOT_STOMACH)
	var/obj/item/organ/brain/protean/core = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(body)
	var/resistance = body.physiology.damage_resistance
	factory.metal = factory.metal_max
	body.blood_volume = BLOOD_VOLUME_NORMAL
	factory.handle_metabolism(2)
	var/normal_cost = factory.metal_max - factory.metal
	TEST_ASSERT(normal_cost > 0 && puddle.IsAvailable(), "Нет базового расхода или недоступно превращение.")
	puddle.in_transformation_duration = 0
	puddle.out_transformation_duration = 0
	puddle.Activate()
	TEST_ASSERT(puddle.is_puddle && body.physiology.damage_resistance == resistance + PROTEAN_PUDDLE_DAMAGE_RESISTANCE, "В форме лужи нет штатной защиты.")
	var/metal = factory.metal
	factory.handle_metabolism(2)
	TEST_ASSERT(abs(metal - factory.metal - normal_cost * PROTEAN_PUDDLE_METABOLISM_FACTOR) < 0.0001, "Лужа расходует неверное количество металла.")
	puddle.set_beast_form("cat")
	TEST_ASSERT(body.physiology.damage_resistance == resistance - PROTEAN_BEAST_DAMAGE_VULNERABILITY && body.has_movespeed_modifier(/datum/movespeed_modifier/protean_beastform), "Эффекты лужи и зверя смешались.")
	metal = factory.metal
	factory.handle_metabolism(2)
	TEST_ASSERT(abs(metal - factory.metal - normal_cost * PROTEAN_BEAST_METABOLISM_FACTOR) < 0.0001, "Зверь расходует неверное количество металла.")
	puddle.detransform()
	TEST_ASSERT(!puddle.is_puddle && body.physiology.damage_resistance == resistance && !body.has_movespeed_modifier(/datum/movespeed_modifier/protean_beastform), "При возврате в гуманоидную форму остались эффекты зверя.")
	TEST_ASSERT(core.installed_in(body) && factory.installed_in(body) && body.back == suit && get_protean_modsuit(body) == suit, "При превращениях заменились органы или корпус.")
