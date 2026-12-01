/// Переправа в намерении разоружения сохраняет душу и подготовленную жатву без обновления их бюджета.
/datum/unit_test/heretic_spirit_crossing_preserves_soul/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_step)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_reap)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/spell/spirit_step/step_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_step)
	var/datum/eldritch_knowledge/spell/spirit_reap/reap_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_reap)
	var/turf/destination = get_step(get_step(get_step(get_step(user, EAST), EAST), EAST), EAST)
	var/mob/living/victim = allocate(/mob/living/carbon/human, destination)
	victim.mind = allocate_mind()
	victim.mind.current = victim
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
	TEST_ASSERT_NOTNULL(soul, "Создана душа для дальней переправы.")
	victim.forceMove(get_step(get_step(victim, NORTH), NORTH))
	soul.tick()
	TEST_ASSERT(soul.drained > 0, "Душа уже израсходовала часть истощения.")
	TEST_ASSERT(soul.arm(reap_knowledge, 25), "Жатва подготовлена до переправы.")
	var/expiry = soul.duration
	var/drained = soul.drained
	var/reap_at = soul.reap_at
	var/obj/structure/heretic_spirit_soul/anchor = soul.anchor
	var/obj/effect/proc_holder/spell/pointed/heretic_spirit/step/spell = step_knowledge.granted_spell
	user.a_intent = INTENT_DISARM
	TEST_ASSERT(spell.can_target(anchor, user, TRUE), "Душа доступна для дальней переправы.")
	spell.cast(list(anchor), user)
	TEST_ASSERT_EQUAL(get_turf(user), destination, "Перевозчик достиг души.")
	TEST_ASSERT(!QDELETED(soul) && !QDELETED(anchor), "Выбранный режим сохраняет душу.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 2, "Обол потрачен, награды за сбор нет.")
	TEST_ASSERT_EQUAL(soul.duration, expiry, "Срок души не обновился.")
	TEST_ASSERT_EQUAL(soul.drained, drained, "Израсходованное истощение не восстановилось.")
	TEST_ASSERT_EQUAL(soul.reap_at, reap_at, "Предупреждение жатвы не перезапущено.")
	anchor.attack_hand(victim)
	TEST_ASSERT(!QDELETED(soul), "Жертва не возвращает душу издалека.")
	victim.forceMove(destination)
	TEST_ASSERT(QDELETED(soul) && QDELETED(anchor), "Возврат жертвы по-прежнему отменяет сохранённую душу и жатву.")

/// Разлучение сразу ранит через реальную способность и не возвращает душу до движения.
/datum/unit_test/heretic_spirit_opening/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/obj/effect/proc_holder/spell/pointed/heretic_spirit/sever/spell = spirit.combat_power
	TEST_ASSERT(spell.can_target(victim, user, TRUE), "Живая цель доступна без подготовки.")
	spell.cast(list(victim), user)
	TEST_ASSERT(abs(victim.getBruteLoss() - 20) <= DAMAGE_PRECISION, "Разлучение сразу наносит 20 ушибов.")
	TEST_ASSERT(abs(victim.getStaminaLoss() - 15) <= DAMAGE_PRECISION, "Первый удар сразу истощает выносливость.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 2, "Способность тратит один обол.")
	var/datum/status_effect/heretic_spirit/separated/soul = victim.has_status_effect(/datum/status_effect/heretic_spirit/separated)
	TEST_ASSERT_NOTNULL(soul, "Жертва получает связь.")
	TEST_ASSERT_EQUAL(get_turf(soul.anchor), get_turf(victim), "Душа остаётся на клетке поражённого тела.")
	soul.tick()
	TEST_ASSERT(!QDELETED(soul), "Первый такт не гасит неподвижную душу.")
	TEST_ASSERT_EQUAL(soul.drained, 0, "Тело возле души не получает постоянное истощение.")
	var/obj/blocker = allocate(/obj, get_turf(victim))
	blocker.density = TRUE
	TEST_ASSERT(!spell.can_target(victim, user, TRUE), "Преграда закрывает выбор цели.")
	TEST_ASSERT(!spirit.sever(user, victim), "Прямой вызов тоже учитывает преграду.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 2, "Отклонённое применение не расходует запас.")

/// Возврат и касание отменяют связь без дополнительного урона телу.
/datum/unit_test/heretic_spirit_return/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/turf/origin = get_turf(victim)
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
	var/obj/structure/heretic_spirit_soul/anchor = soul.anchor
	victim.forceMove(get_step(origin, NORTH))
	TEST_ASSERT(!QDELETED(soul), "Первый отход сохраняет связь.")
	victim.forceMove(origin)
	TEST_ASSERT(QDELETED(soul) && QDELETED(anchor), "Возврат сразу гасит обе стороны связи.")
	soul = spirit.separate(victim, spirit)
	anchor = soul.anchor
	anchor.attack_hand(victim)
	TEST_ASSERT(QDELETED(soul) && QDELETED(anchor), "Свою душу можно вернуть касанием без движения.")
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "Контрмера не ранит тело.")
	TEST_ASSERT_EQUAL(length(spirit.souls), 0, "Список знания освобождается.")

/// Истощение имеет общий предел, а повторное отделение не обновляет срок и бюджет.
/datum/unit_test/heretic_spirit_drain_budget/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
	var/expiry = soul.duration
	victim.forceMove(get_step(get_step(victim, NORTH), NORTH))
	for(var/index in 1 to 30)
		soul.tick()
	TEST_ASSERT_EQUAL(soul.drained, 25, "Долгая связь расходует не больше 25 выносливости.")
	TEST_ASSERT(abs(victim.getStaminaLoss() - 25) <= DAMAGE_PRECISION, "Фактическое истощение совпадает с бюджетом.")
	TEST_ASSERT_EQUAL(spirit.separate(victim, spirit), soul, "Повторное отделение сохраняет тот же статус.")
	TEST_ASSERT_EQUAL(soul.duration, expiry, "Повторное отделение не продлевает срок.")
	soul.tick()
	TEST_ASSERT(abs(victim.getStaminaLoss() - 25) <= DAMAGE_PRECISION, "Повторное отделение не возвращает бюджет.")
	heretic.gain_knowledge(/datum/eldritch_knowledge/spirit_relic)
	var/datum/eldritch_knowledge/spirit_relic/purse = heretic.get_knowledge(/datum/eldritch_knowledge/spirit_relic)
	TEST_ASSERT_EQUAL(spirit.combat_resource_max, 6, "Кошель фонаря сразу даёт вместимость 6.")
	purse.passive_level = 3
	purse.on_passive_upgrade(user)
	TEST_ASSERT_EQUAL(soul.drain_limit, 25, "Улучшение не усиливает существующую связь.")
	qdel(soul)
	soul = spirit.separate(victim, spirit)
	TEST_ASSERT_EQUAL(soul.drain_limit, 40, "Новая связь получает улучшенный предел.")
	TEST_ASSERT_EQUAL(spirit.combat_resource_max, 8, "Улучшение расширяет вместимость.")

/// Удары по силуэту не передают раны; разрушение, жезл, стена и защита рвут связь.
/datum/unit_test/heretic_spirit_counterplay/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/obj/item/nullrod/rod = allocate(/obj/item/nullrod)
	var/obj/item/melee/sickly_blade/spirit/blade = allocate(/obj/item/melee/sickly_blade/spirit)
	for(var/scenario in list("blade", "destroy", "nullrod", "wall", "magic", "container", "anchor_container", "victim_death"))
		var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
		var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
		var/obj/structure/heretic_spirit_soul/anchor = soul.anchor
		var/obj/blocker
		if(scenario == "blade")
			victim.forceMove(get_step(victim, NORTH))
			anchor.attackby(blade, user)
			TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "Крюк не переносит урон с души на тело.")
			qdel(anchor)
		if(scenario == "destroy")
			anchor.take_damage(100, BRUTE, MELEE)
		if(scenario == "nullrod")
			anchor.attackby(rod, victim)
		if(scenario == "wall")
			blocker = allocate(/obj, get_turf(victim))
			blocker.density = TRUE
			soul.tick()
		if(scenario == "magic")
			victim.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 3)
			soul.tick()
		if(scenario == "container")
			var/obj/item/storage/box/container = allocate(/obj/item/storage/box, get_turf(victim))
			victim.forceMove(container)
		if(scenario == "anchor_container")
			var/obj/item/storage/box/container = allocate(/obj/item/storage/box, get_turf(victim))
			anchor.forceMove(container)
		if(scenario == "victim_death")
			victim.stat = DEAD
			soul.tick()
		TEST_ASSERT(QDELETED(soul) && QDELETED(anchor), "Контрмера [scenario] убирает душу и статус.")
		TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "Контрмера [scenario] не ранит тело.")
		QDEL_NULL(blocker)
		qdel(victim)

/// Жатва оставляет первый урон, предупреждает и наносит второй удар: полный вдали от души, ослабленный рядом с ней.
/datum/unit_test/heretic_spirit_reaping/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_reap)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/spell/spirit_reap/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_reap)
	var/obj/effect/proc_holder/spell/pointed/heretic_spirit/reap/spell = knowledge.granted_spell
	for(var/retreat in list(FALSE, TRUE))
		var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
		spell.cast(list(victim), user)
		TEST_ASSERT(abs(victim.getBruteLoss() - 22) <= DAMAGE_PRECISION, "Жатва полезна сразу без прежней души.")
		var/datum/status_effect/heretic_spirit/separated/soul = victim.has_status_effect(/datum/status_effect/heretic_spirit/separated)
		TEST_ASSERT(soul.anchor.reaping && soul.anchor.reap_hook, "Над душой занесён крюк.")
		TEST_ASSERT(abs(soul.reap_at - world.time - 2 SECONDS) <= world.tick_lag, "Жертва получает две секунды на ответ.")
		TEST_ASSERT(!soul.finish_reap(), "Ранний вызов не обходит предупреждение.")
		TEST_ASSERT(!soul.arm(knowledge, 100), "Повторная подготовка не меняет урон и срок.")
		if(retreat)
			victim.forceMove(get_step(get_step(victim, NORTH), NORTH))
		var/obj/structure/heretic_spirit_soul/anchor = soul.anchor
		var/expiry = soul.duration
		soul.drained = soul.drain_limit
		soul.reap_at = world.time
		TEST_ASSERT(soul.finish_reap(), "Второй удар попадает при целой связи [retreat ? "вдали от души" : "рядом с душой"].")
		TEST_ASSERT(abs(victim.getBruteLoss() - (retreat ? 47 : 37)) <= DAMAGE_PRECISION, "Второй удар наносит [retreat ? 25 : 15] ушибов.")
		TEST_ASSERT(!QDELETED(soul) && !QDELETED(anchor), "После Жатвы остаётся душа для продолжения боя.")
		TEST_ASSERT_EQUAL(soul.duration, expiry, "Долгая связь сохраняет прежний срок.")
		TEST_ASSERT_EQUAL(soul.drained, soul.drain_limit, "Жатва не восстанавливает запас истощения.")
		TEST_ASSERT(!anchor.reaping && !anchor.reap_hook, "Предупреждение о Жатве погасло.")
		TEST_ASSERT(!soul.finish_reap(), "Завершённый удар нельзя повторить.")
		soul.tick()
		TEST_ASSERT(abs(victim.getBruteLoss() - (retreat ? 47 : 37)) <= DAMAGE_PRECISION, "Следующая обработка не повторяет удар.")
		TEST_ASSERT(soul.arm(knowledge, 25), "Следующая способность может подготовить новую Жатву сохранённой души.")
		TEST_ASSERT(!soul.finish_reap(), "Новая Жатва тоже требует полного предупреждения.")
		qdel(victim)
	TEST_ASSERT_EQUAL(spirit.combat_resource, 3, "Жатва доступна без затрат оболов.")

/// Поздняя Жатва дожидается удара и оставляет время на сбор без обновления истощения.
/datum/unit_test/heretic_spirit_late_reap/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	for(var/knowledge_type in list(/datum/eldritch_knowledge/base_spirit, /datum/eldritch_knowledge/spell/spirit_reap, /datum/eldritch_knowledge/spirit_mark, /datum/eldritch_knowledge/spirit_relic))
		heretic.gain_knowledge(knowledge_type)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/spirit_mark/mark_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spirit_mark)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	victim.mind = allocate_mind()
	victim.mind.current = victim
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
	soul.duration = world.time + 0.5 SECONDS
	soul.drained = soul.drain_limit
	TEST_ASSERT(spirit.reap(user, victim), "Жатва использует истекающую душу.")
	TEST_ASSERT_EQUAL(victim.has_status_effect(/datum/status_effect/heretic_spirit/separated), soul, "Жатва сохраняет существующую душу.")
	TEST_ASSERT(soul.duration >= soul.reap_at, "Связь дожидается назначенного удара.")
	sleep(1 SECONDS)
	soul.process()
	TEST_ASSERT(!QDELETED(soul) && soul.reap_at, "Истёкший первоначальный срок не отменяет предупреждение и не ускоряет удар.")
	sleep(1.5 SECONDS)
	soul.process()
	TEST_ASSERT(!QDELETED(soul) && !soul.reap_at, "Второй удар срабатывает после предупреждения.")
	TEST_ASSERT(abs(victim.getBruteLoss() - 37) <= DAMAGE_PRECISION, "Поздняя Жатва наносит оба удара.")
	TEST_ASSERT(soul.duration > world.time + 3 SECONDS, "После попадания осталось время на продолжение комбинации.")
	TEST_ASSERT_EQUAL(soul.drained, soul.drain_limit, "Продление не восстанавливает истощение.")
	mark_knowledge.on_eldritch_blade(victim, user, TRUE)
	TEST_ASSERT(abs(victim.getBruteLoss() - 43) <= DAMAGE_PRECISION, "После Жатвы крюк получает бонус по сохранённой связи.")
	var/obj/item/heretic_path_relic/spirit/relic = allocate(/obj/item/heretic_path_relic/spirit)
	relic.creator = WEAKREF(user.mind)
	relic.knowledge_ref = WEAKREF(heretic.get_knowledge(/datum/eldritch_knowledge/spirit_relic))
	user.put_in_hands(relic)
	user.adjustBruteLoss(20)
	TEST_ASSERT(relic.beckon(user), "Фонарь собирает душу после завершённой Жатвы.")
	TEST_ASSERT(QDELETED(soul), "Сбор завершает продлённую связь.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 4, "Сохранённая душа приносит обол.")
	TEST_ASSERT(abs(user.getBruteLoss() - 8) <= DAMAGE_PRECISION, "Сбор фонарём лечит 12 урона после Жатвы.")

/// Новая Жатва меняет источник подготовки, а сохранённая душа по-прежнему разрывается и истекает.
/datum/unit_test/heretic_spirit_reap_followup/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	for(var/knowledge_type in list(/datum/eldritch_knowledge/base_spirit, /datum/eldritch_knowledge/spell/spirit_reap, /datum/eldritch_knowledge/spell/spirit_bell))
		heretic.gain_knowledge(knowledge_type)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/spell/spirit_reap/reap_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_reap)
	for(var/scenario in list("touch", "return", "expire", "knowledge"))
		var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
		var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
		TEST_ASSERT(soul.arm(reap_knowledge, 25), "Жатва подготовлена на душе от базового знания.")
		soul.reap_at = world.time
		TEST_ASSERT(soul.finish_reap(), "Жатва оставляет живую душу.")
		switch(scenario)
			if("touch")
				soul.anchor.attack_hand(victim)
			if("return")
				var/turf/origin = get_turf(victim)
				victim.forceMove(get_step(victim, NORTH))
				victim.forceMove(origin)
			if("expire")
				soul.duration = world.time - 1
				soul.process()
			if("knowledge")
				TEST_ASSERT(spirit.ring(user), "Звон продолжает комбинацию после Жатвы.")
				TEST_ASSERT(soul.reap_at > world.time && !soul.finish_reap(), "Звон заново предупреждает о втором ударе.")
				qdel(reap_knowledge)
				TEST_ASSERT(!QDELETED(soul), "Старая подготовка больше не удерживает связь.")
				qdel(heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_bell))
		TEST_ASSERT(QDELETED(soul), "Способ разрыва [scenario] действует после Жатвы.")
		qdel(victim)

/// Антимагия отвергает выбор и прямой удар, а массовый звон расходует один заряд.
/datum/unit_test/heretic_spirit_antimagic/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_reap)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_bell)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/datum/component/anti_magic/protection = victim.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 4)
	var/obj/effect/proc_holder/spell/pointed/heretic_spirit/sever/spell = spirit.combat_power
	TEST_ASSERT(!spell.can_target(victim, user, TRUE), "Выбор защищённой цели отклоняется.")
	TEST_ASSERT(!spirit.sever(user, victim), "Прямое разлучение тоже учитывает антимагию.")
	TEST_ASSERT(!spirit.reap(user, victim), "Жатва не обходит антимагию.")
	TEST_ASSERT_EQUAL(protection.charges, 4, "Отклонённые направленные действия не тратят заряды.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 3, "Отказ не тратит оболы.")
	var/datum/eldritch_knowledge/spell/spirit_bell/bell_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_bell)
	bell_knowledge.granted_spell.cast(list(user), user)
	TEST_ASSERT_EQUAL(protection.charges, 3, "Реальный массовый звон тратит один заряд защиты.")
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "Защита поглощает первый удар.")
	TEST_ASSERT(!victim.has_status_effect(/datum/status_effect/heretic_spirit/separated), "Защищённый не получает душу.")
	TEST_ASSERT_EQUAL(user.getBruteLoss(), 0, "Звон не ранит самого перевозчика.")

/// Собственный крюк сохраняет душу и Жатву, а чужое оружие по-прежнему разрывает связь.
/datum/unit_test/heretic_spirit_own_hook/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_reap)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/obj/item/melee/sickly_blade/spirit/hook = allocate(/obj/item/melee/sickly_blade/spirit)
	TEST_ASSERT(spirit.reap(user, victim), "Жатва подготовлена.")
	var/datum/status_effect/heretic_spirit/separated/soul = victim.has_status_effect(/datum/status_effect/heretic_spirit/separated)
	var/obj/structure/heretic_spirit_soul/anchor = soul.anchor
	victim.forceMove(get_step(victim, NORTH))
	var/expiry = soul.duration
	var/reap_at = soul.reap_at
	var/resource_before = spirit.combat_resource
	anchor.attackby(hook, user)
	TEST_ASSERT(!QDELETED(anchor) && !QDELETED(soul), "Свой крюк не разрушает связь.")
	TEST_ASSERT_EQUAL(anchor.obj_integrity, anchor.max_integrity, "Своя душа не повреждена.")
	TEST_ASSERT_EQUAL(soul.reap_at, reap_at, "Подготовленная Жатва не отменяется и не откладывается.")
	TEST_ASSERT_EQUAL(soul.duration, expiry, "Подсказка не продлевает душу.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, resource_before, "За подсказку не выдаётся обол.")
	TEST_ASSERT(abs(victim.getBruteLoss() - 22) <= DAMAGE_PRECISION, "Клик не добавляет урона телу.")
	anchor.attackby(hook, victim)
	TEST_ASSERT(QDELETED(anchor) && QDELETED(soul), "Жертва может разрушить душу тем же оружием.")
	TEST_ASSERT(abs(victim.getBruteLoss() - 22) <= DAMAGE_PRECISION, "Контрмера не ранит тело.")

/// Причины отказа отличают союзника, душу, контейнер, преграду и антимагию без затрат ресурса.
/datum/unit_test/heretic_spirit_target_feedback/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/obj/effect/proc_holder/spell/pointed/heretic_spirit/sever/spell = spirit.combat_power
	var/datum/antagonist/heretic/ally = allocate_heretic(get_step(user, NORTH))
	TEST_ASSERT(!spell.can_target(ally.owner.current, user, TRUE), "Боевой эффект не действует на другого еретика.")
	TEST_ASSERT(findtext(spell.heretic_failure_reason, "союзник Мансуса"), "Отказ прямо называет союзника.")
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
	TEST_ASSERT(!spell.can_target(soul.anchor, user, TRUE), "Целью выбирается тело, а не душа.")
	TEST_ASSERT(findtext(spell.heretic_failure_reason, "тело живого противника"), "Подсказка объясняет выбор тела.")
	TEST_ASSERT(!spell.can_target(get_step(user, SOUTH), user, TRUE), "Пол не подходит целью.")
	TEST_ASSERT(findtext(spell.heretic_failure_reason, "на пол") && !findtext(spell.heretic_failure_reason, "силуэт"), "Клик по полу объясняется полом, а не душой.")
	var/obj/item/storage/box/box = allocate(/obj/item/storage/box, get_turf(victim))
	victim.forceMove(box)
	TEST_ASSERT(!spell.can_target(victim, user, TRUE), "Контейнер защищает цель.")
	TEST_ASSERT(findtext(spell.heretic_failure_reason, "контейнера"), "Подсказка указывает контейнер.")
	victim.forceMove(get_step(user, EAST))
	var/obj/blocker = allocate(/obj, get_turf(victim))
	blocker.density = TRUE
	TEST_ASSERT(!spell.can_target(victim, user, TRUE), "Преграда закрывает цель.")
	TEST_ASSERT(findtext(spell.heretic_failure_reason, "преград"), "Подсказка указывает преграду.")
	qdel(blocker)
	var/datum/component/anti_magic/protection = victim.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 3)
	TEST_ASSERT(!spell.can_target(victim, user, TRUE), "Антимагия закрывает цель.")
	TEST_ASSERT_EQUAL(spell.heretic_failure_reason, "Цель защищена от магии.", "Подсказка указывает антимагию.")
	TEST_ASSERT_EQUAL(protection.charges, 3, "Проверки не расходуют защиту.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 3, "Проверки не расходуют оболы.")
	qdel(protection)
	TEST_ASSERT(spell.can_target(victim, user, TRUE), "Освобождённая цель доступна.")
	TEST_ASSERT_NULL(spell.heretic_failure_reason, "Успешная проверка убирает старую причину.")

/// Жатва пишет один итог с фактическим уроном или причиной отмены, включая смертельное попадание.
/datum/unit_test/heretic_spirit_reap_logging/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_reap)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	for(var/scenario in list("hit", "lethal", "stay", "touch", "destroy", "return"))
		var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
		user.logging[num2text(LOG_ATTACK)] = list()
		TEST_ASSERT(spirit.reap(user, victim), "Первый удар создаёт душу.")
		var/datum/status_effect/heretic_spirit/separated/soul = victim.has_status_effect(/datum/status_effect/heretic_spirit/separated)
		var/obj/structure/heretic_spirit_soul/anchor = soul.anchor
		switch(scenario)
			if("hit", "lethal")
				victim.forceMove(get_step(get_step(victim, NORTH), NORTH))
				if(scenario == "lethal")
					victim.setToxLoss(victim.getToxLoss() + victim.health - (HEALTH_THRESHOLD_DEAD + 5), forced = TRUE)
					TEST_ASSERT(victim.stat != DEAD && abs(victim.health - (HEALTH_THRESHOLD_DEAD + 5)) <= DAMAGE_PRECISION, "Цель жива и находится в пяти единицах здоровья от смерти.")
				soul.reap_at = world.time
				soul.finish_reap()
			if("stay")
				soul.reap_at = world.time
				soul.finish_reap()
			if("touch")
				anchor.attack_hand(victim)
			if("destroy")
				anchor.take_damage(100, BRUTE, MELEE)
			if("return")
				victim.forceMove(get_step(victim, NORTH))
				victim.forceMove(get_turf(anchor))
		if(scenario == "hit" || scenario == "stay")
			TEST_ASSERT(!QDELETED(soul), "Попадание по живому оставляет связь.")
			qdel(soul)
		TEST_ASSERT(QDELETED(soul), "Сценарий [scenario] завершает связь без повторного итога Жатвы.")
		var/list/attack_log = user.logging[num2text(LOG_ATTACK)]
		TEST_ASSERT_EQUAL(length(attack_log), 2, "Есть начальный удар и ровно один итог [scenario].")
		var/list/result = attack_log[2]
		if(scenario == "hit" || scenario == "lethal")
			TEST_ASSERT(findtext(result["what"], "второй удар: 25 ушибов"), "Попадание пишет фактический урон [scenario].")
			if(scenario == "lethal")
				TEST_ASSERT_EQUAL(victim.stat, DEAD, "Второй удар действительно смертелен.")
		else if(scenario == "stay")
			TEST_ASSERT(findtext(result["what"], "второй удар: 15 ушибов"), "Цель у своей души получает ослабленный удар.")
		else
			var/list/reasons = list("touch" = "цель коснулась", "destroy" = "душа разрушена", "return" = "цель вернулась")
			TEST_ASSERT(findtext(result["what"], reasons[scenario]), "Отмена пишет причину [scenario].")
		qdel(victim)

/// Плата ограничена общей задержкой, разумной целью и конечным запасом.
/datum/unit_test/heretic_spirit_harvest/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	victim.mind = allocate_mind()
	victim.mind.current = victim
	user.adjustStaminaLoss(30)
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
	TEST_ASSERT(spirit.collect(user, soul), "Сбор души разумного врага выдаёт плату.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 4, "Одна душа даёт один обол.")
	TEST_ASSERT(abs(user.getStaminaLoss() - 15) <= DAMAGE_PRECISION, "Сбор восстанавливает 15 выносливости.")
	soul = spirit.separate(victim, spirit)
	TEST_ASSERT(!spirit.collect(user, soul), "Повторный сбор в задержке не выдаёт плату.")
	TEST_ASSERT(QDELETED(soul), "Собранная без платы душа всё равно исчезает.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 4, "Быстрый повтор не копит оболы.")
	COOLDOWN_RESET(spirit, spirit_harvest)
	TEST_ASSERT(spirit.collect(user, spirit.separate(victim, spirit)), "По завершении задержки плата снова доступна.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 5, "Вместимость достигнута.")
	COOLDOWN_RESET(spirit, spirit_harvest)
	spirit.collect(user, spirit.separate(victim, spirit))
	TEST_ASSERT_EQUAL(spirit.combat_resource, 5, "Запас не переполняется.")
	var/mob/living/animal = allocate(/mob/living/simple_animal/mouse, get_step(user, NORTH))
	COOLDOWN_RESET(spirit, spirit_harvest)
	TEST_ASSERT(!spirit.collect(user, spirit.separate(animal, spirit)), "Животное не производит оболы.")
	spirit.combat_resource = 0
	for(var/index in 1 to 4)
		COOLDOWN_RESET(spirit, spirit_recovery)
		spirit.on_life(user)
	TEST_ASSERT_EQUAL(spirit.combat_resource, 2, "Ожидание возвращает только два обола.")

/// Переправа проверяет диагональные преграды и ограничения тела.
/datum/unit_test/heretic_spirit_crossing_collision/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_step)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/turf/origin = get_turf(user)
	var/turf/destination = get_step(user, NORTHEAST)
	var/datum/eldritch_knowledge/spell/spirit_step/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_step)
	var/obj/effect/proc_holder/spell/pointed/heretic_spirit/step/spell = knowledge.granted_spell
	var/obj/blocker = allocate(/obj, get_step(user, EAST))
	blocker.density = TRUE
	TEST_ASSERT(!spell.can_target(destination, user, TRUE), "Диагональный угол закрывает выбор.")
	TEST_ASSERT(!spirit.cross(user, destination), "Прямое перемещение не срезает угол.")
	qdel(blocker)
	user.anchored = TRUE
	TEST_ASSERT(!spirit.cross(user, destination), "Закреплённое тело не перемещается.")
	user.anchored = FALSE
	var/obj/structure/bed/bed = allocate(/obj/structure/bed, origin)
	user.buckled = bed
	TEST_ASSERT(!spirit.cross(user, destination), "Пристёгнутое тело не перемещается.")
	user.buckled = null
	ADD_TRAIT(user, TRAIT_NO_TELEPORT, TRAIT_GENERIC)
	TEST_ASSERT(!spirit.cross(user, destination), "Запрет телепортации действует.")
	REMOVE_TRAIT(user, TRAIT_NO_TELEPORT, TRAIT_GENERIC)
	TEST_ASSERT_EQUAL(spirit.combat_resource, 3, "Отказы не тратят оболы.")
	user.adjustStaminaLoss(20)
	TEST_ASSERT(spell.can_target(destination, user, TRUE), "Свободная клетка доступна.")
	spell.cast(list(destination), user)
	TEST_ASSERT_EQUAL(get_turf(user), destination, "Реальная способность перемещает тело.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 2, "Успешная переправа стоит один обол.")
	TEST_ASSERT(abs(user.getStaminaLoss() - 5) <= DAMAGE_PRECISION, "Переправа восстанавливает 15 выносливости.")

/// Своя душа расширяет дальность переправы и собирается после прибытия.
/datum/unit_test/heretic_spirit_crossing_soul/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_step)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/turf/destination = get_step(get_step(get_step(get_step(user, EAST), EAST), EAST), EAST)
	var/mob/living/victim = allocate(/mob/living/carbon/human, destination)
	victim.mind = allocate_mind()
	victim.mind.current = victim
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
	TEST_ASSERT_NOTNULL(soul, "Дальняя душа создана.")
	victim.forceMove(get_step(victim, NORTH))
	var/obj/structure/heretic_spirit_soul/anchor = soul.anchor
	TEST_ASSERT(spirit.cross(user, anchor), "Собственная душа даёт дальнюю переправу.")
	TEST_ASSERT_EQUAL(get_turf(user), destination, "Перевозчик достигает души.")
	TEST_ASSERT(QDELETED(soul) && QDELETED(anchor), "Прибытие собирает душу.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 3, "Плата за душу компенсирует стоимость перехода.")

/// Фонарь перемещает только души, лечит с общим пределом и требует своего владельца.
/datum/unit_test/heretic_spirit_lantern/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spirit_relic)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/obj/item/heretic_path_relic/spirit/relic = allocate(/obj/item/heretic_path_relic/spirit)
	relic.creator = WEAKREF(user.mind)
	relic.knowledge_ref = WEAKREF(heretic.get_knowledge(/datum/eldritch_knowledge/spirit_relic))
	user.put_in_hands(relic)
	user.adjustBruteLoss(8)
	user.adjustFireLoss(12)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(get_step(user, EAST), EAST))
	victim.mind = allocate_mind()
	victim.mind.current = victim
	var/turf/body_position = get_turf(victim)
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
	TEST_ASSERT(!relic.beckon(victim), "Посторонний не пользуется фонарём.")
	TEST_ASSERT(relic.beckon(user), "Фонарь подтягивает и собирает душу.")
	TEST_ASSERT_EQUAL(get_turf(victim), body_position, "Тело не сдвинулось вместе с душой.")
	TEST_ASSERT(QDELETED(soul), "Собранная душа освобождает жертву.")
	TEST_ASSERT(abs(user.getBruteLoss() + user.getFireLoss() - 8) <= DAMAGE_PRECISION, "Суммарно вылечено ровно 12 урона.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 4, "Фонарь выдаёт обычную плату.")
	TEST_ASSERT(!relic.beckon(user), "Перезарядка предотвращает повтор.")
	COOLDOWN_RESET(relic, relic_cooldown)
	spirit.separate(victim, spirit)
	TEST_ASSERT(relic.beckon(user), "Душу можно убрать и в задержке платы.")
	TEST_ASSERT(abs(user.getBruteLoss() + user.getFireLoss() - 8) <= DAMAGE_PRECISION, "Задержка платы предотвращает повторное лечение.")

/// Смерть, смена тела, удаление роли и знания убирают души, метки и способности.
/datum/unit_test/heretic_spirit_lifecycle/Run()
	for(var/scenario in list("death", "transfer", "role", "knowledge", "base"))
		var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
		heretic.selected_path = PATH_SPIRIT
		var/mob/living/user = heretic.owner.current
		heretic.apply_innate_effects(user)
		heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
		heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_reap)
		heretic.gain_knowledge(/datum/eldritch_knowledge/spirit_mark)
		var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
		var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
		spirit.reap(user, victim)
		var/datum/status_effect/heretic_spirit/separated/soul = victim.has_status_effect(/datum/status_effect/heretic_spirit/separated)
		var/obj/structure/heretic_spirit_soul/anchor = soul.anchor
		var/datum/status_effect/eldritch/spirit/mark = victim.apply_status_effect(/datum/status_effect/eldritch/spirit, spirit)
		var/obj/effect/proc_holder/spell/old_power = spirit.combat_power
		if(scenario == "death")
			user.stat = DEAD
			spirit.on_death(user)
			TEST_ASSERT_EQUAL(spirit.combat_resource, 0, "Смерть обнуляет оболы.")
		if(scenario == "transfer")
			var/mob/living/new_body = allocate(/mob/living/carbon/human, get_step(user, NORTH))
			heretic.owner.transfer_to(new_body)
			TEST_ASSERT(QDELETED(old_power), "Старая способность удаляется при переселении.")
			TEST_ASSERT_EQUAL(spirit.spirit_body, new_body, "Знание привязано к новому телу.")
			TEST_ASSERT(!spirit.can_use(user) && spirit.can_use(new_body), "Старое тело теряет права.")
		if(scenario == "role")
			qdel(heretic)
		if(scenario == "knowledge")
			qdel(heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_reap))
			qdel(heretic.get_knowledge(/datum/eldritch_knowledge/spirit_mark))
			TEST_ASSERT(!spirit.reap(user, victim), "Удалённое знание не позволяет создать новую жатву.")
		if(scenario == "base")
			qdel(spirit)
		TEST_ASSERT(QDELETED(soul) && QDELETED(anchor), "Сценарий [scenario] убирает обе стороны связи.")
		TEST_ASSERT(QDELETED(mark), "Сценарий [scenario] убирает внешнюю метку.")
		qdel(victim)
		qdel(heretic)

/// Число душ ограничено, а предел расстояния и удаление знания подготовки очищают связи.
/datum/unit_test/heretic_spirit_limits/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, SOUTHWEST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_reap)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/status_effect/heretic_spirit/separated/first_soul
	for(var/index in 1 to 4)
		var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
		var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
		if(index == 1)
			first_soul = soul
	TEST_ASSERT(QDELETED(first_soul), "Четвёртая душа заменяет самую раннюю.")
	TEST_ASSERT_EQUAL(length(spirit.souls), 3, "Одновременно существуют только три души.")
	var/datum/status_effect/heretic_spirit/separated/armed = spirit.souls[1]
	var/datum/eldritch_knowledge/spell/spirit_reap/required = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_reap)
	TEST_ASSERT(armed.arm(required, 25), "Жатва использует душу от другого знания.")
	qdel(required)
	TEST_ASSERT(QDELETED(armed), "Удаление знания подготовки гасит чужую по происхождению душу.")
	var/datum/status_effect/heretic_spirit/separated/distant = spirit.souls[1]
	var/mob/living/distant_body = distant.owner
	distant_body.forceMove(get_step(run_loc_floor_top_right, NORTHEAST))
	TEST_ASSERT(get_dist(user, distant_body) > 5, "Цель действительно вышла из дальности.")
	TEST_ASSERT(QDELETED(distant), "Переход дальше пяти клеток сразу рвёт связь.")

/// Хватка, метка и серебро крюка из Метки Духа используют одну связь без продления её бюджета.
/datum/unit_test/heretic_spirit_grasp_mark_blade/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	for(var/knowledge_type in list(/datum/eldritch_knowledge/base_spirit, /datum/eldritch_knowledge/spirit_grasp, /datum/eldritch_knowledge/spirit_mark))
		heretic.gain_knowledge(knowledge_type)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/spirit_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/spirit_grasp)
	var/datum/eldritch_knowledge/spirit_mark/mark_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spirit_mark)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	TEST_ASSERT(grasp.on_mansus_grasp(victim, user, TRUE), "Хватка отделяет душу.")
	var/datum/status_effect/heretic_spirit/separated/soul = victim.has_status_effect(/datum/status_effect/heretic_spirit/separated)
	mark_knowledge.on_mansus_grasp(victim, user, TRUE)
	var/datum/status_effect/eldritch/spirit/old_mark = victim.has_status_effect(/datum/status_effect/eldritch/spirit)
	mark_knowledge.on_mansus_grasp(victim, user, TRUE)
	TEST_ASSERT(QDELETED(old_mark), "Повторная метка удаляет старую.")
	TEST_ASSERT_EQUAL(length(spirit.marks), 1, "Старые метки не копятся.")
	var/datum/status_effect/eldritch/spirit/mark = victim.has_status_effect(/datum/status_effect/eldritch/spirit)
	mark.on_effect()
	TEST_ASSERT(abs(victim.getBruteLoss() - 8) <= DAMAGE_PRECISION, "Метка добавляет восемь ушибов.")
	TEST_ASSERT_EQUAL(victim.has_status_effect(/datum/status_effect/heretic_spirit/separated), soul, "Детонация сохраняет прежнюю связь.")
	mark_knowledge.on_eldritch_blade(victim, user, TRUE)
	mark_knowledge.on_eldritch_blade(victim, user, TRUE)
	TEST_ASSERT(abs(victim.getBruteLoss() - 14) <= DAMAGE_PRECISION, "Крюк добавляет шесть ушибов один раз за задержку.")
	COOLDOWN_RESET(mark_knowledge, spirit_blade)
	mark_knowledge.on_eldritch_blade(victim, user, TRUE)
	TEST_ASSERT(abs(victim.getBruteLoss() - 20) <= DAMAGE_PRECISION, "После задержки крюк снова добавляет шесть ушибов.")
	qdel(grasp)
	TEST_ASSERT(QDELETED(soul), "Удаление источника хватки гасит её душу.")

/// Вознесение открывает бесплатный массовый рейс, расширяет запас и снимается вместе с эффектами.
/datum/unit_test/heretic_spirit_ascension/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/final_eldritch/spirit_final)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/final_eldritch/spirit_final/final_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/spirit_final)
	TEST_ASSERT(!spirit.ring(user, TRUE), "Знание обряда без завершения не открывает рейс.")
	final_knowledge.finished = TRUE
	heretic.ascended = TRUE
	final_knowledge.on_body_gain(user)
	var/datum/eldritch_knowledge/spirit_relic/purse = allocate(/datum/eldritch_knowledge/spirit_relic)
	TEST_ASSERT(spirit.combat_resource_max > purse.passive_values[length(purse.passive_values)], "Вознесение поднимает кошель выше лучшего улучшения: [spirit.combat_resource_max].")
	TEST_ASSERT(findtext(jointext(final_knowledge.details, " "), "[spirit.combat_resource_max] оболов в кошеле"), "Кодекс вознесения называет кошель.")
	spirit.combat_resource = 3
	COOLDOWN_RESET(spirit, spirit_recovery)
	spirit.on_life(user)
	TEST_ASSERT_EQUAL(spirit.combat_resource, 4, "Вознесённый восстанавливает оболы выше обычного предела.")
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/obj/effect/proc_holder/spell/self/heretic_spirit/crown/spell = allocate(/obj/effect/proc_holder/spell/self/heretic_spirit/crown)
	spell.cast(list(user), user)
	TEST_ASSERT(abs(victim.getBruteLoss() - 30) <= DAMAGE_PRECISION, "Последний рейс сразу наносит 30 ушибов.")
	var/datum/status_effect/heretic_spirit/separated/soul = victim.has_status_effect(/datum/status_effect/heretic_spirit/separated)
	TEST_ASSERT_EQUAL(soul.reap_damage, 40, "Вознесённая жатва имеет усиленный второй удар.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 4, "Вознесённая способность бесплатна.")
	final_knowledge.on_body_lose(user)
	TEST_ASSERT(QDELETED(soul), "Утрата вознесения убирает подготовленную жатву.")
	TEST_ASSERT(!spirit.ascension_active, "Флаг вознесения снят.")
	TEST_ASSERT(!spirit.ring(user, TRUE), "Повторный рейс после утраты вознесения запрещён.")

/// Дело засчитывает обол на трупе в новом отделе и оставляет след; кровать и живой не в счёт, тот же отдел повторно не идёт, а пауза дела не тратит обол.
/datum/unit_test/heretic_spirit_deed/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	var/mob/living/carbon/human/user = heretic.owner.current
	allocated += new /datum/heretic_test_station_level(user.z)
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	user.a_intent = INTENT_HELP
	var/obj/structure/bed/bed = allocate(/obj/structure/bed, get_step(user, NORTH))
	TEST_ASSERT(!spirit.on_mansus_grasp(bed, user, TRUE), "Кровать больше не идёт в дело пути.")
	var/mob/living/carbon/human/living = allocate(/mob/living/carbon/human, get_step(get_step(user, NORTH), NORTH))
	TEST_ASSERT(!spirit.on_mansus_grasp(living, user, TRUE), "Живому обол не кладут.")
	var/mob/living/carbon/human/corpse = allocate(/mob/living/carbon/human, get_step(user, EAST))
	corpse.death()
	COOLDOWN_START(heretic.deed, progress_cooldown, HERETIC_DEED_COOLDOWN)
	TEST_ASSERT(!spirit.on_mansus_grasp(corpse, user, TRUE), "Во время паузы обол в новом отделе не кладётся.")
	TEST_ASSERT(findtext(spirit.grasp_failure_reason, "Слишком быстро"), "Отказ называет паузу: [spirit.grasp_failure_reason]")
	TEST_ASSERT_NULL(heretic_craft_on(corpse, "spirit_obol"), "Тело осталось без обола.")
	COOLDOWN_RESET(heretic.deed, progress_cooldown)
	TEST_ASSERT(spirit.on_mansus_grasp(corpse, user, TRUE), "Обол на трупе выполняет дело пути.")
	TEST_ASSERT_EQUAL(heretic.deed.progress, 1, "Дело продвигается один раз.")
	var/obj/effect/decal/cleanable/heretic_trace/trace = locate() in get_turf(corpse)
	TEST_ASSERT_NOTNULL(trace, "На полу остаётся видимый след.")
	allocated += trace
	TEST_ASSERT_EQUAL(trace.icon_state, "trace_spirit", "След рисует отпечаток ладьи Духа.")
	var/mob/living/carbon/human/neighbour = allocate(/mob/living/carbon/human, get_step(get_step(user, EAST), EAST))
	neighbour.death()
	TEST_ASSERT(spirit.on_mansus_grasp(neighbour, user, TRUE), "В зачтённом отделе пауза оболу не мешает.")
	TEST_ASSERT_EQUAL(heretic.deed.progress, 1, "Тот же отдел повторно не считается.")
	var/turf/morgue = locate(user.x + 2, user.y + 2, user.z)
	heretic_test_area(morgue, /area/unit_test_spirit_morgue)
	var/mob/living/carbon/human/stranger = allocate(/mob/living/carbon/human, morgue)
	stranger.death()
	COOLDOWN_RESET(heretic.deed, progress_cooldown)
	TEST_ASSERT(spirit.place_obol(user, stranger), "Обол в новом отделе ложится.")
	TEST_ASSERT_EQUAL(length(heretic.deed.counted_keys), 2, "Новый отдел засчитан.")

/area/unit_test_spirit_morgue
	name = "Spirit Morgue Test Room"
	requires_power = FALSE

/// Душа под хозяином пропускает клики, а удар крюком и рука перевозчика по ней достаются лежащему телу.
/datum/unit_test/heretic_spirit_soul_click_through/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/obj/item/melee/sickly_blade/spirit/hook = allocate(/obj/item/melee/sickly_blade/spirit)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
	var/obj/structure/heretic_spirit_soul/anchor = soul.anchor
	TEST_ASSERT_EQUAL(anchor.mouse_opacity, MOUSE_OPACITY_TRANSPARENT, "Душа под хозяином не перехватывает клики.")
	victim.Paralyze(10 SECONDS)
	TEST_ASSERT_EQUAL(victim.body_position, LYING_DOWN, "Цель лежит на своей душе.")
	user.a_intent = INTENT_HARM
	hook.melee_attack_chain(user, anchor)
	TEST_ASSERT(victim.getBruteLoss() > 0, "Удар крюком по душе под телом ранит тело.")
	TEST_ASSERT(!QDELETED(soul) && !QDELETED(anchor), "Удар по телу не собирает и не разбивает душу.")
	user.a_intent = INTENT_HELP
	anchor.attack_hand(user)
	TEST_ASSERT(!QDELETED(soul), "Рука перевозчика достаётся телу, а не собирает душу под ним.")
	victim.forceMove(get_step(victim, NORTH))
	TEST_ASSERT_EQUAL(anchor.mouse_opacity, MOUSE_OPACITY_OPAQUE, "Оставленную телом душу снова можно выбрать.")

/// Удар крюком по связанному телу даёт обол раз в 6 секунд, а взрыв метки приносит ещё один.
/datum/unit_test/heretic_spirit_combat_income/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spirit_mark)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/spirit_mark/mark_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spirit_mark)
	var/obj/item/melee/sickly_blade/spirit/hook = allocate(/obj/item/melee/sickly_blade/spirit)
	hook.force = 5
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	user.a_intent = INTENT_HARM
	spirit.combat_resource = 0
	hook.attack(victim, user)
	TEST_ASSERT(victim.getBruteLoss() > 0, "Крюк ранит цель.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 0, "Удар по телу без связи оболов не даёт.")
	TEST_ASSERT_NOTNULL(spirit.separate(victim, spirit), "Связь создана.")
	hook.attack(victim, user)
	TEST_ASSERT_EQUAL(spirit.combat_resource, 1, "Удар по связанному телу даёт обол.")
	hook.attack(victim, user)
	TEST_ASSERT_EQUAL(spirit.combat_resource, 1, "Повторный удар в пределах 6 секунд обол не даёт.")
	mark_knowledge.on_mansus_grasp(victim, user, TRUE)
	TEST_ASSERT_NOTNULL(victim.has_status_effect(/datum/status_effect/eldritch/spirit), "Метка поставлена.")
	hook.attack(victim, user)
	TEST_ASSERT_NULL(victim.has_status_effect(/datum/status_effect/eldritch/spirit), "Крюк взрывает метку.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 2, "Взрыв метки даёт обол даже в задержке удара.")
	COOLDOWN_RESET(spirit, spirit_hook_income)
	hook.attack(victim, user)
	TEST_ASSERT_EQUAL(spirit.combat_resource, 3, "После задержки удар снова даёт обол.")

/// Переправа укорачивает дальнюю клетку до трёх, встаёт рядом с занятым телом и собирает душу под хозяином.
/datum/unit_test/heretic_spirit_crossing_landing/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTH))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_step)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/spell/spirit_step/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_step)
	var/obj/effect/proc_holder/spell/pointed/heretic_spirit/step/spell = knowledge.granted_spell
	var/turf/origin = get_turf(user)
	var/turf/far_floor = locate(origin.x + 5, origin.y, origin.z)
	TEST_ASSERT(spell.can_target(far_floor, user, TRUE), "Дальняя клетка пола доступна для укороченного перехода.")
	spell.cast(list(far_floor), user)
	TEST_ASSERT_EQUAL(get_turf(user), locate(origin.x + 3, origin.y, origin.z), "Переход укорочен до трёх клеток по линии.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 2, "Укороченный переход стоит один обол.")
	user.forceMove(origin)
	var/mob/living/enemy = allocate(/mob/living/carbon/human, locate(origin.x + 2, origin.y, origin.z))
	TEST_ASSERT(spell.can_target(enemy, user, TRUE), "Тело врага подходит целью перехода.")
	spell.cast(list(enemy), user)
	TEST_ASSERT_EQUAL(get_turf(user), locate(origin.x + 1, origin.y, origin.z), "Перевозчик встаёт рядом с телом со своей стороны.")
	qdel(enemy)
	user.forceMove(origin)
	spirit.combat_resource = 3
	var/mob/living/victim = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y, origin.z))
	victim.mind = allocate_mind()
	victim.mind.current = victim
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
	TEST_ASSERT(spell.can_target(victim, user, TRUE), "Тело на своей душе даёт дальний переход к ней.")
	spell.cast(list(victim), user)
	TEST_ASSERT_EQUAL(get_turf(user), locate(origin.x + 3, origin.y, origin.z), "Перевозчик встаёт рядом с хозяином души.")
	TEST_ASSERT(QDELETED(soul), "Душа под телом собрана по прибытии.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 3, "Плата за душу возвращает потраченный обол.")
	user.forceMove(origin)
	var/obj/blocker = allocate(/obj, locate(origin.x + 2, origin.y, origin.z))
	blocker.density = TRUE
	TEST_ASSERT(!spell.can_target(get_turf(blocker), user, TRUE), "Плотный предмет на месте прибытия останавливает переход.")
	TEST_ASSERT(findtext(spell.heretic_failure_reason, "плотным предметом"), "Отказ называет занятое место.")
	TEST_ASSERT(!spirit.cross(user, get_turf(blocker)), "Прямой вызов тоже не проходит сквозь предмет.")
	TEST_ASSERT_EQUAL(get_turf(user), origin, "Отказ не перемещает перевозчика.")

/// Переправа переносит лежащую жертву, которую тащит перевозчик, и сохраняет захват; запрет телепортации и стоящих не трогает.
/datum/unit_test/heretic_spirit_crossing_passenger/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTH))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_step)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/spell/spirit_step/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_step)
	var/obj/effect/proc_holder/spell/pointed/heretic_spirit/step/spell = knowledge.granted_spell
	var/turf/origin = get_turf(user)
	var/turf/destination = locate(origin.x + 3, origin.y, origin.z)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(origin, WEST))
	victim.Paralyze(30 SECONDS)
	user.start_pulling(victim)
	TEST_ASSERT_EQUAL(user.pulling, victim, "Перевозчик тащит жертву.")
	user.setGrabState(GRAB_AGGRESSIVE)
	spell.cast(list(destination), user)
	TEST_ASSERT_EQUAL(get_turf(user), destination, "Перевозчик переправился.")
	TEST_ASSERT_EQUAL(get_dist(victim, user), 1, "Жертва оказалась рядом с местом прибытия.")
	TEST_ASSERT_EQUAL(user.pulling, victim, "Захват сохранён.")
	TEST_ASSERT_EQUAL(user.grab_state, GRAB_AGGRESSIVE, "Сила захвата не сбрасывается.")
	ADD_TRAIT(victim, TRAIT_NO_TELEPORT, TRAIT_GENERIC)
	var/turf/victim_turf = get_turf(victim)
	spell.cast(list(origin), user)
	TEST_ASSERT_EQUAL(get_turf(user), origin, "Перевозчик вернулся без жертвы.")
	TEST_ASSERT_EQUAL(get_turf(victim), victim_turf, "Запрет телепортации оставляет жертву на месте.")
	var/mob/living/bystander = allocate(/mob/living/carbon/human, get_step(origin, SOUTH))
	user.start_pulling(bystander)
	TEST_ASSERT_EQUAL(user.pulling, bystander, "Перевозчик тащит стоящего.")
	var/turf/bystander_turf = get_turf(bystander)
	spell.cast(list(destination), user)
	TEST_ASSERT_EQUAL(get_turf(user), destination, "Переправа без пассажира всё равно проходит.")
	TEST_ASSERT_EQUAL(get_turf(bystander), bystander_turf, "Стоящего на ногах Переправа не переносит.")

/// Стол не закрывает линию Духа, окно поперёк линии и полное окно закрывают, окно вдоль линии — нет.
/datum/unit_test/heretic_spirit_line_obstacles/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTH))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/obj/effect/proc_holder/spell/pointed/heretic_spirit/sever/spell = spirit.combat_power
	var/turf/middle = get_step(get_step(user, EAST), EAST)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(get_step(middle, EAST), EAST))
	var/obj/structure/table/table = allocate(/obj/structure/table, middle)
	TEST_ASSERT(spell.can_target(victim, user, TRUE), "Стол между перевозчиком и целью не закрывает линию.")
	spell.cast(list(victim), user)
	TEST_ASSERT(abs(victim.getBruteLoss() - 20) <= DAMAGE_PRECISION, "Разлучение через стол ранит цель.")
	TEST_ASSERT_NOTNULL(victim.has_status_effect(/datum/status_effect/heretic_spirit/separated), "Связь через стол держится.")
	qdel(table)
	var/obj/structure/window/side_window = allocate(/obj/structure/window, middle, NORTH)
	TEST_ASSERT(spirit.line_clear(user, victim), "Окно вдоль линии её не закрывает.")
	qdel(side_window)
	var/obj/structure/window/facing_window = allocate(/obj/structure/window, middle, EAST)
	TEST_ASSERT(!spirit.line_clear(user, victim), "Окно поперёк линии её закрывает.")
	qdel(facing_window)
	var/obj/structure/window/fulltile/full_window = allocate(/obj/structure/window/fulltile, middle)
	TEST_ASSERT(!spirit.line_clear(user, victim), "Полное окно закрывает линию.")
	qdel(full_window)
/// Недостаток оболов останавливает звон до оплаты и объясняется при прямом вызове.
/datum/unit_test/heretic_spirit_bell_failure_feedback/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_bell)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/spell/spirit_bell/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_bell)
	var/obj/effect/proc_holder/spell/self/heretic_spirit/bell/bell = knowledge.granted_spell
	spirit.combat_resource = 1
	bell.charge_counter = bell.charge_max
	TEST_ASSERT(!bell.can_cast(user, FALSE, TRUE), "Одного обола недостаточно для звона.")
	TEST_ASSERT(findtext(bell.heretic_failure_reason, "сейчас 1"), "Отказ показывает имеющийся запас.")
	bell.charge_counter = 0
	bell.cast(list(user), user)
	TEST_ASSERT(findtext(bell.heretic_failure_reason, "нужны 2 обола"), "Прямой вызов тоже объясняет стоимость.")
	TEST_ASSERT_EQUAL(bell.charge_counter, bell.charge_max, "Отказ возвращает перезарядку.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 1, "Отказ не расходует оставшийся обол.")

/datum/unit_test/proc/spirit_ferry_victim(turf/place, with_mind = TRUE) as /mob/living/carbon/human
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, place)
	if(with_mind)
		victim.mind = allocate_mind()
		victim.mind.current = victim
	return victim

/// Вознёсшийся Дух проходит сквозь людей и столы и при потере тела снимает только добавленные флаги прохода.
/datum/unit_test/heretic_spirit_ferryman_passage/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(run_loc_floor_bottom_left)
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/final_eldritch/spirit_final)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/final_eldritch/spirit_final/finale = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/spirit_final)
	var/flags_before = user.pass_flags
	finale.finished = TRUE
	heretic.ascended = TRUE
	finale.on_body_gain(user)
	TEST_ASSERT((user.pass_flags & PASSMOB) && (user.pass_flags & PASSTABLE), "Вознесение Духа даёт проход сквозь существ и столы.")
	TEST_ASSERT(HAS_TRAIT(user, TRAIT_PASSTABLE), "Проход над столами учтён общим счётчиком.")
	var/turf/start = run_loc_floor_bottom_left
	var/turf/crowded = get_step(start, EAST)
	var/mob/living/carbon/human/blocker = allocate(/mob/living/carbon/human, crowded)
	TEST_ASSERT(user.Move(crowded, EAST), "Перевозчик проходит сквозь человека.")
	TEST_ASSERT_EQUAL(blocker.loc, crowded, "Человек остаётся на месте, обмена нет.")
	var/obj/structure/table/table = allocate(/obj/structure/table, get_step(crowded, EAST))
	TEST_ASSERT(user.Move(get_turf(table), EAST), "Перевозчик проходит сквозь стол.")
	finale.on_body_lose(user)
	TEST_ASSERT_EQUAL(user.pass_flags, flags_before, "Потеря тела возвращает прежние флаги прохода.")
	user.pass_flags |= PASSTABLE
	finale.on_body_gain(user)
	finale.on_body_lose(user)
	TEST_ASSERT(user.pass_flags & PASSTABLE, "Свой проход над столами не снимается вместе с вознесением.")
	TEST_ASSERT(!(user.pass_flags & PASSMOB), "Добавленный проход сквозь существ снят.")
	user.pass_flags &= ~PASSTABLE
	REMOVE_TRAIT(user, TRAIT_PASSTABLE, INNATE_TRAIT)
	finale.on_body_gain(user)
	passtable_on(user, "spirit_test")
	finale.on_body_lose(user)
	TEST_ASSERT(user.pass_flags & PASSTABLE, "Чужой источник прохода над столами переживает конец вознесения.")
	passtable_off(user, "spirit_test")
	TEST_ASSERT(!(user.pass_flags & PASSTABLE), "Без источников проход над столами снят.")

/// Смерть человека рядом с вознёсшимся Духом платит 2 обола и лечит 20; дальние, без разума, защищённые от магии и союзники не платят.
/datum/unit_test/heretic_spirit_ferryman_toll/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(run_loc_floor_bottom_left)
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/final_eldritch/spirit_final)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/final_eldritch/spirit_final/finale = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/spirit_final)
	finale.finished = TRUE
	heretic.ascended = TRUE
	finale.on_body_gain(user)
	var/datum/component/heretic_spirit_ferryman/ferryman = user.GetComponent(/datum/component/heretic_spirit_ferryman)
	TEST_ASSERT_NOTNULL(ferryman, "Вознесение Духа делает героя перевозчиком.")
	TEST_ASSERT_EQUAL(ferryman.ferry_range, HERETIC_SPIRIT_FERRY_RANGE, "Плату собирают в семи клетках.")
	var/turf/start = run_loc_floor_bottom_left
	spirit.combat_resource = 0
	user.adjustBruteLoss(40, forced = TRUE)
	var/brute_before = user.getBruteLoss()
	var/mob/living/carbon/human/crew = spirit_ferry_victim(get_step(start, EAST))
	crew.death()
	TEST_ASSERT_EQUAL(spirit.combat_resource, HERETIC_SPIRIT_FERRY_OBOLS, "Смерть члена экипажа рядом даёт 2 обола.")
	TEST_ASSERT(abs(brute_before - user.getBruteLoss() - HERETIC_SPIRIT_FERRY_HEAL) <= DAMAGE_PRECISION, "Смерть рядом лечит 20 урона.")
	spirit.combat_resource = 0
	ferryman.ferry_range = 3
	spirit_ferry_victim(locate(start.x + 4, start.y, start.z)).death()
	TEST_ASSERT_EQUAL(spirit.combat_resource, 0, "Смерть дальше радиуса не платит.")
	ferryman.ferry_range = HERETIC_SPIRIT_FERRY_RANGE
	spirit_ferry_victim(get_step(start, NORTH), with_mind = FALSE).death()
	TEST_ASSERT_EQUAL(spirit.combat_resource, 0, "Тело без разума не платит.")
	var/mob/living/carbon/human/warded = spirit_ferry_victim(get_step(start, NORTHEAST))
	var/datum/component/anti_magic/ward = warded.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 5)
	warded.death()
	TEST_ASSERT_EQUAL(spirit.combat_resource, 0, "Смерть защищённого от магии не платит.")
	TEST_ASSERT_EQUAL(ward.charges, 5, "Проверка защиты не тратит заряды.")
	var/mob/living/carbon/human/foiled = spirit_ferry_victim(locate(start.x + 1, start.y + 2, start.z))
	foiled.AddComponent(/datum/component/anti_magic, FALSE, FALSE, TRUE, null, 5)
	foiled.death()
	TEST_ASSERT_EQUAL(spirit.combat_resource, HERETIC_SPIRIT_FERRY_OBOLS, "Защита от телепатии, как у шапочки из фольги, плату не отменяет.")
	spirit.combat_resource = 0
	var/datum/antagonist/heretic/ally = allocate_heretic(locate(start.x + 2, start.y + 2, start.z))
	ally.owner.current.death()
	TEST_ASSERT_EQUAL(spirit.combat_resource, 0, "Смерть другого еретика не платит.")
	var/list/examine_lines = list()
	SEND_SIGNAL(user, COMSIG_PARENT_EXAMINE, crew, examine_lines)
	TEST_ASSERT(findtext(jointext(examine_lines, " "), "семи клетках"), "Осмотр называет радиус сбора платы.")
	finale.on_body_lose(user)
	TEST_ASSERT_NULL(user.GetComponent(/datum/component/heretic_spirit_ferryman), "Потеря тела снимает перевозчика.")
	spirit_ferry_victim(locate(start.x + 3, start.y + 1, start.z)).death()
	TEST_ASSERT_EQUAL(spirit.combat_resource, 0, "Без вознесения смерть рядом не платит.")

/datum/unit_test/proc/ascend_spirit_ferryman(turf/place)
	var/datum/antagonist/heretic/heretic = allocate_heretic(place)
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/final_eldritch/spirit_final)
	var/datum/eldritch_knowledge/final_eldritch/spirit_final/finale = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/spirit_final)
	finale.finished = TRUE
	heretic.ascended = TRUE
	finale.on_body_gain(heretic.owner.current)
	return heretic

/// Шаг сквозь человека или стол оставляет полупрозрачный шлейф и огоньки; пустая клетка проходом не считается.
/datum/unit_test/heretic_spirit_passage_visuals/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = ascend_spirit_ferryman(start)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/component/heretic_spirit_ferryman/ferryman = user.GetComponent(/datum/component/heretic_spirit_ferryman)
	TEST_ASSERT(!ferryman.passing_through(user), "На пустой клетке герой ни сквозь что не проходит.")
	var/turf/crowded = get_step(start, EAST)
	allocate(/mob/living/carbon/human, crowded)
	TEST_ASSERT(user.Move(crowded, EAST), "Перевозчик проходит сквозь человека, как раньше.")
	TEST_ASSERT(ferryman.passing_through(user), "Клетка с человеком - проход сквозь него.")
	TEST_ASSERT_NULL(locate(/obj/effect/temp_visual/heretic_vfx/ghost) in start, "Без зрителей рядом шлейф не рисуется.")
	var/obj/structure/table/table = allocate(/obj/structure/table, get_step(crowded, EAST))
	TEST_ASSERT(user.Move(get_turf(table), EAST), "Перевозчик проходит сквозь стол, как раньше.")
	TEST_ASSERT(ferryman.passing_through(user), "Клетка со столом - тоже проход.")
	TEST_ASSERT(ferryman.stepped_through(user, crowded), "Шаг на соседнюю клетку сквозь стол оставляет шлейф.")
	TEST_ASSERT(!ferryman.stepped_through(user, start), "Прыжок через клетку на стол - перенос, а не проход сквозь него.")
	var/list/before = list_vfx_bursts(get_turf(user))
	ferryman.show_passage(crowded, EAST)
	var/obj/effect/temp_visual/heretic_vfx/ghost/trail = locate() in crowded
	TEST_ASSERT_NOTNULL(trail, "Шлейф остаётся там, откуда герой шагнул.")
	TEST_ASSERT(trail.glow in trail.vis_contents, "Шлейф светится в темноте.")
	TEST_ASSERT(trail.mouse_opacity == MOUSE_OPACITY_TRANSPARENT, "Шлейф не мешает кликам.")
	var/obj/effect/temp_visual/heretic_vfx/burst/wisps = find_vfx_burst(get_turf(user), /particles/heretic_ascension/spirit/passage, before)
	TEST_ASSERT_NOTNULL(wisps, "Сквозь пройденное поднимаются огоньки.")
	user.alpha = 100
	ferryman.show_passage(start, EAST)
	var/obj/effect/temp_visual/heretic_vfx/ghost/pale_trail = locate() in start
	TEST_ASSERT(trail.peak_alpha > pale_trail?.peak_alpha, "Полупрозрачный герой оставляет шлейф бледнее: [trail.peak_alpha] и [pale_trail?.peak_alpha].")
	TEST_ASSERT_EQUAL(pale_trail?.peak_alpha, round(trail.peak_alpha * 100 / 255), "Шлейф бледнеет в той же доле, что и герой.")
	user.alpha = 255
	TEST_ASSERT(wait_for_qdeleted(trail) && wait_for_qdeleted(wisps, 3 SECONDS), "Шлейф и огоньки гаснут.")

/// Смерть рядом с перевозчиком: душа летит из тела в героя и гаснет в нём бледной вспышкой; плата прежняя.
/datum/unit_test/heretic_spirit_toll_visuals/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = ascend_spirit_ferryman(start)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	spirit.combat_resource = 0
	user.adjustBruteLoss(40, forced = TRUE)
	var/brute_before = user.getBruteLoss()
	var/turf/death_turf = locate(start.x + 3, start.y + 1, start.z)
	var/mob/living/carbon/human/crew = spirit_ferry_victim(death_turf)
	var/list/lights_before = list()
	for(var/obj/effect/dummy/lighting_obj/light in start)
		lights_before += light
	crew.death()
	TEST_ASSERT_EQUAL(spirit.combat_resource, HERETIC_SPIRIT_FERRY_OBOLS, "Смерть рядом платит 2 обола, как раньше.")
	TEST_ASSERT(abs(brute_before - user.getBruteLoss() - HERETIC_SPIRIT_FERRY_HEAL) <= DAMAGE_PRECISION, "Смерть рядом лечит 20, как раньше.")
	TEST_ASSERT_NOTNULL(user.get_filter(HERETIC_VFX_PULSE_FILTER), "Плата вспыхивает на герое в миг смерти.")
	var/obj/effect/abstract/heretic_spirit_toll_soul/soul = locate() in user.vis_contents
	TEST_ASSERT_NOTNULL(soul, "Душа летит к перевозчику.")
	TEST_ASSERT_EQUAL(soul.from_x, 3 * world.icon_size, "Душа вылетает из тела умершего.")
	TEST_ASSERT_EQUAL(soul.from_y, world.icon_size, "Душа вылетает из тела умершего.")
	TEST_ASSERT(soul.glow && (soul.glow in soul.vis_contents), "Душа светится в темноте.")
	TEST_ASSERT_EQUAL(soul.icon, crew.icon, "Летит бледная копия умершего.")
	var/obj/effect/abstract/heretic_vfx_glow/glow = soul.glow
	TEST_ASSERT(wait_for_qdeleted(soul, 2 SECONDS), "Душа долетает и гаснет.")
	TEST_ASSERT(!(soul in user.vis_contents), "Долетевшая душа не остаётся на герое.")
	TEST_ASSERT(QDELETED(glow), "Свечение души гаснет вместе с ней.")
	var/flashes = 0
	for(var/obj/effect/dummy/lighting_obj/light in start)
		if(!(light in lights_before))
			flashes++
	TEST_ASSERT(flashes > 0, "Душа гаснет в герое бледной вспышкой.")

/// Последний рейс: звон и свет фонаря, бледная волна, души по спирали к перевозчику, земля дрожит; урон прежний, пустые клетки не вспыхивают.
/datum/unit_test/heretic_spirit_last_voyage_visuals/Run()
	var/turf/start = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = ascend_spirit_ferryman(start)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/turf/victim_turf = locate(start.x + 2, start.y, start.z)
	var/turf/empty_turf = locate(start.x, start.y + 2, start.z)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, victim_turf)
	var/list/before = list_vfx_bursts(start)
	TEST_ASSERT(spirit.ring(user, TRUE), "Последний рейс звучит.")
	TEST_ASSERT(abs(victim.getBruteLoss() - 30) <= DAMAGE_PRECISION, "Первый удар прежний: 30 ушибов.")
	TEST_ASSERT(abs(victim.getStaminaLoss() - 25) <= DAMAGE_PRECISION, "Выносливость прежняя: 25.")
	var/obj/effect/temp_visual/heretic_vfx/shockwave/wave = locate() in start
	TEST_ASSERT_NOTNULL(wave, "От перевозчика идёт бледная волна.")
	var/obj/effect/temp_visual/heretic_vfx/converge/spiral = locate() in start
	TEST_ASSERT_NOTNULL(spiral, "Души по спирали стягиваются к перевозчику.")
	var/obj/effect/temp_visual/heretic_vfx/burst/souls = find_vfx_burst(start, /particles/heretic_ascension/spirit, before)
	TEST_ASSERT_NOTNULL(souls, "Души вырываются вспышкой.")
	TEST_ASSERT_NOTNULL(user.get_filter(HERETIC_VFX_RAYS_FILTER), "Фонарь перевозчика светит лучами.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_spirit/burst) in victim_turf, "Задетый враг вспыхивает.")
	TEST_ASSERT_NULL(locate(/obj/effect/temp_visual/heretic_spirit/burst) in empty_turf, "Пустые клетки не вспыхивают по одной.")
	TEST_ASSERT(wait_for_qdeleted(wave) && wait_for_qdeleted(spiral, 3 SECONDS), "Волна и спираль гаснут.")

/datum/unit_test/heretic_spirit_visual_types_create_and_destroy/Run()
	for(var/thing_type in list(/obj/effect/abstract/heretic_spirit_toll_soul, /obj/effect/temp_visual/heretic_spirit/soul_return, /obj/effect/temp_visual/heretic_spirit/thread_snap, /obj/effect/ebeam/heretic_spirit_thread, /obj/effect/abstract/heretic_spirit_echo))
		var/atom/movable/thing = new thing_type(run_loc_floor_bottom_left)
		qdel(thing)
		TEST_ASSERT(QDELETED(thing), "[thing_type] удаляется без ошибок.")

/// Нить связи: протягивается при разлучении, тянется за телом и душой, натягивается вдали и стягивается перед Жатвой; такт без перемен её не перерисовывает.
/datum/unit_test/heretic_spirit_thread/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_reap)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/spell/spirit_reap/reap_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_reap)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/turf/soul_turf = get_turf(victim)
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
	var/datum/beam/heretic_spirit_thread/thread = soul.thread
	TEST_ASSERT_NOTNULL(thread, "Разлучение протягивает нить.")
	TEST_ASSERT(thread.origin == soul.anchor && thread.target == victim, "Нить связывает душу с телом.")
	TEST_ASSERT_EQUAL(length(thread.elements), 0, "Пока тело стоит на душе, нить не видна.")
	victim.forceMove(get_step(soul_turf, NORTH))
	TEST_ASSERT_EQUAL(length(thread.elements), 1, "Шаг от души вытягивает нить на клетку.")
	TEST_ASSERT_EQUAL(thread.icon_state, "spirit_thread", "Рядом с душой нить спокойна.")
	var/obj/effect/ebeam/segment = thread.elements[1]
	TEST_ASSERT(segment.layer > MOB_LAYER && segment.layer < soul.anchor.layer, "Нить идёт поверх толпы и под силуэтом души.")
	TEST_ASSERT(length(segment.overlays), "Нить светится в темноте.")
	victim.forceMove(get_step(get_step(soul_turf, NORTH), NORTH))
	TEST_ASSERT_EQUAL(length(thread.elements), 2, "Нить тянется за телом.")
	TEST_ASSERT_EQUAL(thread.icon_state, "spirit_thread_taut", "Вдали от души нить натянута.")
	var/list/segments = thread.elements.Copy()
	soul.tick()
	soul.tick()
	for(var/obj/effect/ebeam/drawn as anything in segments)
		TEST_ASSERT(!QDELETED(drawn) && (drawn in thread.elements), "Такт без перемен не пересоздаёт нить.")
	TEST_ASSERT(soul.arm(reap_knowledge, 25), "Жатва готовится.")
	TEST_ASSERT_EQUAL(thread.icon_state, "spirit_thread_reap", "Перед Жатвой нить стягивается.")
	soul.reap_at = world.time
	TEST_ASSERT(soul.finish_reap(), "Жатва бьёт по целой нити.")
	TEST_ASSERT_EQUAL(thread.icon_state, "spirit_thread_taut", "После удара нить снова натянута.")
	var/obj/structure/heretic_spirit_soul/anchor = soul.anchor
	anchor.forceMove(get_step(soul_turf, NORTH))
	TEST_ASSERT_EQUAL(thread.origin_oldloc, get_turf(anchor), "Нить идёт от сдвинутой души.")
	TEST_ASSERT_EQUAL(thread.icon_state, "spirit_thread", "Душа рядом с телом - нить снова спокойна.")
	victim.forceMove(get_step(get_turf(victim), EAST))
	TEST_ASSERT_EQUAL(length(thread.elements), 2, "По диагонали нить из полного и обрезанного отрезка.")
	var/obj/effect/ebeam/head = thread.elements[1]
	var/obj/effect/ebeam/tail = thread.elements[2]
	TEST_ASSERT(head.icon != tail.icon, "Последний отрезок обрезан у тела.")
	segments = thread.elements.Copy()
	victim.forceMove(get_turf(anchor))
	TEST_ASSERT(QDELETED(soul) && QDELETED(thread), "Возврат души убирает нить.")
	for(var/obj/effect/ebeam/drawn as anything in segments)
		TEST_ASSERT(QDELETED(drawn) && isnull(drawn.owner), "Отрезки нити удалены.")
	TEST_ASSERT_EQUAL(EXTERNAL_REFCOUNT(thread), 0, "Удалённую нить никто не держит.")

/// Конец связи удаляет нить при любом исходе; обрыв рвёт её с разлётом, возврат и истёкший срок возвращают душу в тело, душа в руке перевозчика уходит без обрыва.
/datum/unit_test/heretic_spirit_thread_endings/Run()
	var/list/returns = list("touch", "expire")
	var/list/snaps = list("destroy", "nullrod", "death", "ferryman_death", "collect", "sever_limit")
	for(var/scenario in returns + snaps + list("body_deleted", "seize"))
		var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
		heretic.selected_path = PATH_SPIRIT
		heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
		heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_hold)
		var/mob/living/carbon/human/user = heretic.owner.current
		var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
		var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
		var/turf/soul_turf = get_turf(victim)
		var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
		var/obj/structure/heretic_spirit_soul/anchor = soul.anchor
		victim.forceMove(get_step(soul_turf, NORTH))
		var/turf/body_turf = get_turf(victim)
		var/datum/beam/heretic_spirit_thread/thread = soul.thread
		var/list/segments = thread.elements.Copy()
		TEST_ASSERT(length(segments), "[scenario]: нить протянута до обрыва.")
		var/datum/status_effect/heretic_spirit_hold/hold
		switch(scenario)
			if("touch")
				anchor.attack_hand(victim)
			if("expire")
				soul.duration = world.time - 1
				soul.process()
			if("destroy")
				anchor.take_damage(100, BRUTE, MELEE)
			if("nullrod")
				anchor.attackby(allocate(/obj/item/nullrod), victim)
			if("death")
				victim.death()
			if("ferryman_death")
				user.stat = DEAD
				spirit.on_death(user)
			if("collect")
				spirit.collect(user, soul)
			if("sever_limit")
				for(var/index in 1 to 10)
					if(QDELETED(soul))
						break
					spirit.separate(allocate(/mob/living/carbon/human, get_step(user, NORTH)), spirit)
			if("body_deleted")
				qdel(victim)
			if("seize")
				hold = seize_spirit_soul(spirit, user, victim)
		TEST_ASSERT(QDELETED(soul) && QDELETED(anchor) && QDELETED(thread), "[scenario]: связь и нить удалены.")
		for(var/obj/effect/ebeam/drawn as anything in segments)
			TEST_ASSERT(QDELETED(drawn) && isnull(drawn.loc), "[scenario]: отрезки нити сняты с карты.")
		TEST_ASSERT_EQUAL(EXTERNAL_REFCOUNT(thread), 0, "[scenario]: удалённую нить никто не держит.")
		var/obj/effect/temp_visual/heretic_spirit/soul_return/homecoming = locate() in body_turf
		var/obj/effect/temp_visual/heretic_spirit/thread_snap/snap = locate() in body_turf
		if(scenario in returns)
			TEST_ASSERT(homecoming && !snap, "[scenario]: душа возвращается в тело без обрыва.")
			TEST_ASSERT(homecoming.from_x == 0 && homecoming.from_y == (soul_turf.y - body_turf.y) * world.icon_size, "[scenario]: душа летит с места, где стояла.")
		else if(scenario in snaps)
			TEST_ASSERT(snap && !homecoming, "[scenario]: связь рвётся, а не возвращается.")
			var/datum/beam/heretic_spirit_thread/fracture = snap.fracture
			TEST_ASSERT(fracture?.icon_state == "spirit_thread_snap" && length(fracture.elements) == 1, "[scenario]: рвётся нить от души до тела.")
			var/list/shards = fracture.elements.Copy()
			if(scenario == "destroy")
				TEST_ASSERT(wait_for_qdeleted(snap), "[scenario]: обрыв гаснет сам.")
			else
				qdel(snap)
			TEST_ASSERT(QDELETED(fracture), "[scenario]: обрывки нити убраны вместе с обрывом.")
			for(var/obj/effect/ebeam/shard as anything in shards)
				TEST_ASSERT(QDELETED(shard), "[scenario]: обрывки сняты с карты.")
			TEST_ASSERT_EQUAL(EXTERNAL_REFCOUNT(fracture), 0, "[scenario]: обрывки никто не держит.")
		else
			TEST_ASSERT(!homecoming && !snap, "[scenario]: ни возврата, ни обрыва.")
		if(scenario == "seize")
			TEST_ASSERT_NOTNULL(hold, "Душа ушла в руку перевозчика.")
			hold.release("проверка")
			TEST_ASSERT(QDELETED(hold), "Душа отпущена.")
			var/obj/effect/temp_visual/heretic_spirit/soul_return/released = locate() in body_turf
			TEST_ASSERT_NOTNULL(released, "Отпущенная душа возвращается в тело.")
			TEST_ASSERT(released.from_x == (user.x - victim.x) * world.icon_size && released.from_y == (user.y - victim.y) * world.icon_size, "Душа летит из руки перевозчика.")
		for(var/obj/effect/temp_visual/heretic_spirit/leftover in body_turf)
			qdel(leftover)
		if(!QDELETED(victim))
			qdel(victim)
		qdel(heretic)

/datum/unit_test/proc/spirit_corpse(turf/place, with_mind = FALSE) as /mob/living/carbon/human
	var/mob/living/carbon/human/corpse = allocate(/mob/living/carbon/human, place)
	if(with_mind)
		corpse.mind = allocate_mind()
		corpse.mind.current = corpse
	corpse.death()
	return corpse

/// Обол на глаза: до трёх оболов, новый вытесняет старый; улика видна экипажу, нулевой жезл снимает обол, смерть и смена тела еретика оболы не трогают, удаление базы снимает все.
/datum/unit_test/heretic_spirit_obol_craft/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/list/corpses = list()
	for(var/index in 1 to HERETIC_SPIRIT_OBOL_LIMIT + 1)
		corpses += spirit_corpse(get_step(user, EAST))
	var/mob/living/carbon/human/first = corpses[1]
	user.a_intent = INTENT_HARM
	TEST_ASSERT(!spirit.on_mansus_grasp(first, user, TRUE), "Вне «Помощи» обол не кладётся.")
	TEST_ASSERT(findtext(spirit.grasp_failure_reason, "Помощь"), "Отказ подсказывает намерение: [spirit.grasp_failure_reason]")
	user.a_intent = INTENT_HELP
	TEST_ASSERT(spirit.on_mansus_grasp(first, user, TRUE), "Обол лёг на глаза трупа.")
	TEST_ASSERT_NOTNULL(heretic_craft_on(first, "spirit_obol"), "Обол - ремесло на теле.")
	TEST_ASSERT(!spirit.on_mansus_grasp(first, user, TRUE), "Второй обол на то же тело не ложится.")
	TEST_ASSERT(findtext(spirit.grasp_failure_reason, "уже лежит"), "Отказ объясняет, что обол уже лежит.")
	for(var/index in 2 to HERETIC_SPIRIT_OBOL_LIMIT + 1)
		TEST_ASSERT(spirit.on_mansus_grasp(corpses[index], user, TRUE), "Обол [index] лёг.")
	TEST_ASSERT_NULL(heretic_craft_on(first, "spirit_obol"), "Новый обол вытеснил самый старый.")
	TEST_ASSERT_EQUAL(length(spirit.obols), HERETIC_SPIRIT_OBOL_LIMIT, "Держатся три обола.")
	TEST_ASSERT(findtext(spirit.combat_resource_state(), "[HERETIC_SPIRIT_OBOL_LIMIT] из [HERETIC_SPIRIT_OBOL_LIMIT]"), "Состояние запаса считает оболы на глазах: [spirit.combat_resource_state()]")
	var/mob/living/carbon/human/second = corpses[2]
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, get_step(user, NORTH))
	TEST_ASSERT(findtext(jointext(second.examine(crew), " "), "монеты"), "Экипаж видит монеты на глазах трупа.")
	var/obj/item/nullrod/rod = allocate(/obj/item/nullrod)
	crew.put_in_hands(rod)
	rod.melee_attack_chain(crew, second)
	TEST_ASSERT_NULL(heretic_craft_on(second, "spirit_obol"), "Нулевой жезл снимает обол.")
	TEST_ASSERT(!(second in spirit.obols), "Знание забывает снятый обол.")
	user.stat = DEAD
	spirit.on_death(user)
	user.stat = CONSCIOUS
	var/mob/living/carbon/human/third = corpses[3]
	TEST_ASSERT_NOTNULL(heretic_craft_on(third, "spirit_obol"), "Смерть еретика обол не снимает.")
	var/mob/living/carbon/human/new_body = allocate(/mob/living/carbon/human, get_step(user, NORTHEAST))
	heretic.owner.transfer_to(new_body)
	TEST_ASSERT_NOTNULL(heretic_craft_on(third, "spirit_obol"), "Смена тела обол не снимает.")
	qdel(corpses[4])
	TEST_ASSERT_EQUAL(length(spirit.obols), 1, "Удалённое тело уходит из списка оболов.")
	qdel(spirit)
	TEST_ASSERT_NULL(heretic_craft_on(third, "spirit_obol"), "Удаление базы снимает оставшиеся оболы.")

/// Последний миг читается из лога атак тела после настоящего удара ножом: кто последним ранил (имя по внешности), чем, когда и где; схвативший без урона не считается, без записей смерть тихая.
/datum/unit_test/heretic_spirit_obol_last_moment/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/carbon/human/quiet = spirit_corpse(get_step(user, EAST))
	TEST_ASSERT(findtext(spirit.last_moment(quiet), "смерть пришла тихо"), "Без записей смерть тихая: [spirit.last_moment(quiet)]")
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, NORTH))
	var/mob/living/carbon/human/killer = allocate(/mob/living/carbon/human, get_step(user, NORTHEAST))
	var/mob/living/carbon/human/orderly = allocate(/mob/living/carbon/human, get_step(get_step(user, NORTH), NORTH))
	var/obj/item/kitchen/knife/knife = allocate(/obj/item/kitchen/knife)
	killer.name = "Человек в противогазе"
	orderly.name = "Санитар"
	killer.put_in_hands(knife)
	killer.a_intent = INTENT_HARM
	knife.melee_attack_chain(killer, victim)
	TEST_ASSERT(victim.getBruteLoss() > 0, "Нож ранил жертву.")
	log_combat(orderly, victim, "хватает")
	victim.death()
	var/text = spirit.last_moment(victim)
	TEST_ASSERT(findtext(text, killer.name), "Назван ранивший по внешности: [text]")
	TEST_ASSERT(!findtext(text, orderly.name), "Схвативший без урона не назван: [text]")
	TEST_ASSERT(findtext(text, knife.name), "Названо оружие: [text]")
	TEST_ASSERT(findtext(text, get_area_name(victim, TRUE)), "Названо место: [text]")
	TEST_ASSERT(findtext(text, "только что"), "Названо время: [text]")
	var/list/entries = victim.logging[num2text(LOG_VICTIM)]
	for(var/list/entry as anything in entries)
		entry["timestamp"] -= 2 MINUTES
	text = spirit.last_moment(victim)
	TEST_ASSERT(findtext(text, "2 минуты назад"), "Время называется давностью: [text]")
	TEST_ASSERT_EQUAL(spirit.log_weapon("has been shot by ckey/(Стрелок) при помощи \[pistol bullet\] (NEWHP: 40)"), "pistol bullet", "Снаряд в квадратных скобках тоже называется.")

/// Призрак тела с оболом 5 минут шепчет только положившему обол: глагол выдаётся и снимается, шёпот пишется в лог, чужой призрак, истёкший срок и снятый обол не пропускают шёпот.
/datum/unit_test/heretic_spirit_obol_whisper/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/carbon/human/corpse = spirit_corpse(get_step(user, EAST), with_mind = TRUE)
	var/mob/dead/observer/ghost = allocate(/mob/dead/observer, get_turf(corpse))
	ghost.mind = corpse.mind
	var/whisper_verb = /mob/dead/observer/proc/heretic_spirit_whisper
	user.a_intent = INTENT_HELP
	TEST_ASSERT(spirit.on_mansus_grasp(corpse, user, TRUE), "Обол лёг на глаза.")
	TEST_ASSERT(!(whisper_verb in ghost.verbs), "Призраку без клиента шёпот не открывается.")
	spirit.open_whisper(corpse, ghost)
	TEST_ASSERT(whisper_verb in ghost.verbs, "Призрак тела получил шёпот.")
	TEST_ASSERT_NOTNULL(ghost.alerts["heretic_spirit_obol"], "Призрак видит значок обола, по которому шепчут и указывают.")
	TEST_ASSERT(abs(spirit.obols[corpse] - world.time - HERETIC_SPIRIT_WHISPER_TIME) < 1, "Шёпот открыт на 5 минут.")
	var/mob/dead/observer/stranger = allocate(/mob/dead/observer, get_turf(corpse))
	TEST_ASSERT(!spirit.deliver_whisper(stranger, "Я тоже хочу"), "Чужой призрак не шепчет.")
	ghost.logging[num2text(LOG_SAY)] = list()
	TEST_ASSERT(spirit.deliver_whisper(ghost, "Меня убил повар"), "Шёпот доставлен еретику.")
	var/list/say_log = ghost.logging[num2text(LOG_SAY)]
	var/list/last_entry = length(say_log) ? say_log[length(say_log)] : null
	TEST_ASSERT(last_entry && findtext(last_entry["what"], "Меня убил повар"), "Шёпот записан в лог.")
	TEST_ASSERT(!spirit.deliver_whisper(ghost, "Ещё раз"), "Шёпот сразу следом не доходит.")
	TEST_ASSERT(findtext(spirit.whisper_failure, "Слишком часто"), "Отказ называет паузу: [spirit.whisper_failure]")
	spirit.whisper_ready[corpse] = world.time
	TEST_ASSERT(spirit.deliver_whisper(ghost, "Ещё раз"), "После паузы шёпот снова доходит.")
	spirit.obols[corpse] = world.time
	TEST_ASSERT(!spirit.deliver_whisper(ghost, "Поздно"), "После срока шёпот не доходит.")
	TEST_ASSERT(findtext(spirit.whisper_failure, "вышло"), "Отказ называет истёкший срок: [spirit.whisper_failure]")
	spirit.open_whisper(corpse, ghost)
	qdel(heretic_craft_on(corpse, "spirit_obol"))
	TEST_ASSERT(!(whisper_verb in ghost.verbs), "Снятый обол закрывает шёпот.")
	TEST_ASSERT_NULL(ghost.alerts["heretic_spirit_obol"], "Снятый обол убирает значок.")
	TEST_ASSERT(!spirit.deliver_whisper(ghost, "После"), "Без обола шёпот не доходит.")

/// Одна кнопка «Притянуть душу» вместо смещения и удержания: её даёт «Душа на ладони», а «Удержать душу» своей кнопки не даёт; кнопка активна и без отделённой души, а клик мимо тела и души объясняет, куда целиться.
/datum/unit_test/heretic_spirit_soul_buttons/Run()
	var/datum/antagonist/heretic/heretic = spirit_hold_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/spell/spirit_hold/hold_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_hold)
	var/datum/eldritch_knowledge/spirit_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/spirit_grasp)
	var/obj/effect/proc_holder/spell/pull = grasp.granted_spell
	TEST_ASSERT(istype(pull, /obj/effect/proc_holder/spell/pointed/heretic_spirit/hold), "«Душа на ладони» даёт «Притянуть душу».")
	TEST_ASSERT_NULL(hold_knowledge.granted_spell, "«Удержать душу» не добавляет вторую кнопку.")
	var/buttons = 0
	for(var/obj/effect/proc_holder/spell/spell as anything in user.mind.spell_list)
		if(istype(spell, /obj/effect/proc_holder/spell/pointed/heretic_spirit/hold))
			buttons++
	TEST_ASSERT_EQUAL(buttons, 1, "У души одна кнопка.")
	TEST_ASSERT(pull.can_cast(user, FALSE, TRUE), "Без отделённой души кнопка активна: по телу она отделит душу сама.")
	TEST_ASSERT(!pull.can_target(get_step(user, WEST), user, TRUE), "Клик по пустому полу не принимается.")
	TEST_ASSERT(findtext(pull.heretic_failure_reason, "по телу"), "Отказ объясняет, что целиться надо в тело или душу: [pull.heretic_failure_reason]")
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
	TEST_ASSERT(pull.can_cast(user, FALSE, TRUE), "С отделённой душой кнопка активна.")
	qdel(soul)

/datum/unit_test/proc/spirit_hold_heretic()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spirit_grasp)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_hold)
	return heretic

/datum/unit_test/proc/spirit_pull_spell(datum/antagonist/heretic/heretic) as /obj/effect/proc_holder/spell/pointed/heretic_spirit/hold
	var/datum/eldritch_knowledge/spirit_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/spirit_grasp)
	return grasp?.granted_spell

/datum/unit_test/proc/seize_spirit_soul(datum/eldritch_knowledge/base_spirit/spirit, mob/living/user, mob/living/victim)
	spirit.separate(victim, spirit)
	spirit.seize_soul(user, victim)
	return victim.has_status_effect(/datum/status_effect/heretic_spirit_hold)

/// Удержать душу берёт свою отделённую душу рядом с еретиком; дальняя, без души, без свободной руки, под антимагией и в наручниках - отказ; через секунду тело пустеет на 12 секунд и готово к обряду, а душа лежит в руке.
/datum/unit_test/heretic_spirit_hold/Run()
	var/datum/antagonist/heretic/heretic = spirit_hold_heretic()
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_incorporeal)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/obj/effect/proc_holder/spell/pointed/heretic_spirit/hold/spell = spirit_pull_spell(heretic)
	TEST_ASSERT(istype(spell), "Знание выдаёт «Притянуть душу».")
	TEST_ASSERT_EQUAL(spell.charge_max, HERETIC_SPIRIT_PULL_COOLDOWN, "Рывок души перезаряжается 6 секунд.")
	var/turf/origin = get_turf(user)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	TEST_ASSERT(findtext(spirit.hold_block_reason(user, victim), "отделённ"), "Без отделённой души захвата нет: [spirit.hold_block_reason(user, victim)]")
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
	user.forceMove(get_step(origin, WEST))
	TEST_ASSERT(findtext(spirit.hold_block_reason(user, soul.anchor), "рядом"), "Душу в двух клетках рукой не взять.")
	user.forceMove(origin)
	TEST_ASSERT_NULL(spirit.hold_block_reason(user, soul.anchor), "Соседняя своя душа годится.")
	victim.forceMove(get_step(get_step(origin, EAST), NORTH))
	TEST_ASSERT_NULL(spirit.hold_block_reason(user, victim), "Тело, чья душа рядом, тоже годится.")
	TEST_ASSERT(spell.can_target(victim, user, TRUE), "Способность принимает клик по телу.")
	var/datum/component/anti_magic/protection = victim.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 5)
	TEST_ASSERT(findtext(spirit.hold_block_reason(user, soul.anchor), "защищена от магии"), "Антимагия спасает цель.")
	TEST_ASSERT_EQUAL(protection.charges, 5, "Проверка не тратит заряды антимагии.")
	qdel(protection)
	var/obj/item/pen/left = allocate(/obj/item/pen)
	var/obj/item/pen/right = allocate(/obj/item/pen)
	user.put_in_hands(left)
	user.put_in_hands(right)
	TEST_ASSERT(findtext(spirit.hold_block_reason(user, soul.anchor), "Освободите руку"), "Душу держат в свободной руке.")
	user.dropItemToGround(right)
	user.handcuffed = allocate(/obj/item/restraints/handcuffs, user)
	user.update_handcuffed()
	TEST_ASSERT(findtext(spirit.hold_block_reason(user, soul.anchor), "наручниках"), "Скованный еретик не берёт душу.")
	user.uncuff()
	var/started = world.time
	TEST_ASSERT(spirit.grab_soul(user, soul.anchor), "Перевозчик тянется к душе.")
	TEST_ASSERT_NULL(victim.has_status_effect(/datum/status_effect/heretic_spirit_hold), "Секунду душа только тянется к руке.")
	var/list/budget = new_wait_budget(3 SECONDS, "удержание души")
	while(!victim.has_status_effect(/datum/status_effect/heretic_spirit_hold))
		if(!wait_budget_tick(budget))
			break
	var/datum/status_effect/heretic_spirit_hold/hold = victim.has_status_effect(/datum/status_effect/heretic_spirit_hold)
	TEST_ASSERT_NOTNULL(hold, "Душа в руке перевозчика.")
	TEST_ASSERT(world.time - started >= HERETIC_SPIRIT_HOLD_TELEGRAPH - world.tick_lag, "Захват ждёт секунду: [world.time - started] дс.")
	var/remaining = hold.duration - world.time
	TEST_ASSERT(remaining <= HERETIC_SPIRIT_HOLD_DURATION + 1 && remaining > HERETIC_SPIRIT_HOLD_DURATION - 2 SECONDS, "Удержание до 12 секунд: осталось [remaining] дс.")
	TEST_ASSERT(QDELETED(soul), "Отделённая душа ушла в руку.")
	TEST_ASSERT(istype(hold.soul_item) && (hold.soul_item in user.held_items), "Душа лежит в руке еретика.")
	TEST_ASSERT_EQUAL(spell.charge_max, HERETIC_SPIRIT_HOLD_COOLDOWN, "После захвата кнопка перезаряжается 40 секунд.")
	TEST_ASSERT(victim.IsParalyzed(), "Пустое тело не двигается.")
	TEST_ASSERT(heretic.hunt_target_ready(victim), "Пустое тело готово к обряду.")
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, get_step(origin, NORTH))
	TEST_ASSERT(findtext(jointext(victim.examine(crew), " "), "пуст"), "Окружающие видят пустое тело.")
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human, get_step(origin, NORTHEAST))
	var/datum/status_effect/heretic_spirit/separated/other_soul = spirit.separate(other, spirit)
	TEST_ASSERT(findtext(spirit.hold_block_reason(user, other_soul.anchor), "уже держите"), "Вторую душу не взять.")
	TEST_ASSERT(!spirit.become_incorporeal(user), "С чужой душой в руке бесплотным не стать.")
	TEST_ASSERT(findtext(spirit.incorporeal_failure_reason, "держите"), "Отказ называет душу в руке: [spirit.incorporeal_failure_reason]")
	qdel(other_soul)
	hold.held_since = world.time - HERETIC_SPIRIT_HOLD_DURATION
	hold.soul_item.attack_self(user)
	TEST_ASSERT(QDELETED(hold), "Отпущенная душа возвращается.")
	TEST_ASSERT(!victim.IsParalyzed(), "Тело снова двигается.")
	var/datum/status_effect/heretic_capture_immunity/immunity = capture_immunity(victim, "spirit_hold")
	TEST_ASSERT(immunity && abs(immunity.duration - world.time - HERETIC_CAPTURE_IMMUNITY) < 1, "После захвата минута невосприимчивости.")
	TEST_ASSERT(findtext(heretic_capture_block_reason(user, victim, "sand"), "другого захвата"), "И 15 секунд к любому захвату.")
	var/datum/status_effect/heretic_spirit/separated/again = spirit.separate(victim, spirit)
	TEST_ASSERT(findtext(spirit.hold_block_reason(user, again.anchor), "приходит в себя"), "Повторное удержание ждёт минуту.")

/// Душа возвращается от удара 15+ по еретику, оглушения, выпущенной души, жезла по телу или еретику, смерти тела, начала обряда, конца срока и смерти еретика; после каждого - невосприимчивость.
/datum/unit_test/heretic_spirit_hold_breaks/Run()
	var/datum/antagonist/heretic/heretic = spirit_hold_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/turf/victim_spot = get_step(user, EAST)
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, get_step(user, NORTH))
	var/obj/item/nullrod/rod = allocate(/obj/item/nullrod)
	crew.put_in_hands(rod)
	for(var/method in list("удар", "оглушение", "душу выпустили", "жезл по телу", "жезл по еретику", "смерть тела", "обряд", "срок", "еретик погиб"))
		var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, victim_spot)
		var/datum/status_effect/heretic_spirit_hold/hold = seize_spirit_soul(spirit, user, victim)
		TEST_ASSERT_NOTNULL(hold, "Душа взята ([method]).")
		var/obj/item/soul_item = hold.soul_item
		switch(method)
			if("удар")
				user.adjustBruteLoss(HERETIC_SPIRIT_HOLD_BREAK_DAMAGE - 1)
				TEST_ASSERT(!QDELETED(hold), "Удар слабее 15 не возвращает душу.")
				sleep(world.tick_lag)
				user.adjustBruteLoss(HERETIC_SPIRIT_HOLD_BREAK_DAMAGE - 1)
				TEST_ASSERT(!QDELETED(hold), "Слабые удары в разные тики не складываются.")
				sleep(world.tick_lag)
				user.adjustBruteLoss(HERETIC_SPIRIT_HOLD_BREAK_DAMAGE)
			if("оглушение")
				user.Knockdown(2 SECONDS)
				hold.tick()
			if("душу выпустили")
				user.dropItemToGround(soul_item)
			if("жезл по телу")
				rod.melee_attack_chain(crew, victim)
			if("жезл по еретику")
				rod.melee_attack_chain(crew, user)
			if("смерть тела")
				victim.death()
			if("обряд")
				SEND_SIGNAL(victim, COMSIG_LIVING_HERETIC_SACRIFICE_STARTING)
			if("срок")
				hold.duration = world.time
				hold.restraint.duration = world.time
				TEST_ASSERT(wait_for_qdeleted(hold, 1 SECONDS), "Срок удержания истёк.")
			if("еретик погиб")
				spirit.on_death(user)
		TEST_ASSERT(QDELETED(hold), "Душа вернулась: [method].")
		TEST_ASSERT(QDELETED(soul_item), "Душа исчезла из руки: [method].")
		if(victim.stat != DEAD)
			TEST_ASSERT(!victim.IsParalyzed(), "Тело снова двигается: [method].")
		TEST_ASSERT_NOTNULL(capture_immunity(victim, "spirit_hold"), "После захвата невосприимчивость: [method].")
		TEST_ASSERT_NULL(spirit.soul_hold, "Знание забыло душу: [method].")
		user.fully_heal()
		user.SetKnockdown(0)
		user.set_resting(FALSE, TRUE)
		spirit.combat_resource = 3
		qdel(victim)

/// Бесплотность 3 секунды: работает в чужом захвате и вырывает из него, пули и удары проходят сквозь еретика, он проходит сквозь людей и столы и бежит быстрее; удар и заклинание пропадают и возвращают плоть, клик по полу - нет; в наручниках отказ; перезарядка 60 секунд.
/datum/unit_test/heretic_spirit_incorporeal/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_heretic(start)
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_incorporeal)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_bell)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/spell/spirit_incorporeal/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_incorporeal)
	var/obj/effect/proc_holder/spell/self/heretic_spirit/incorporeal/spell = knowledge.granted_spell
	TEST_ASSERT(istype(spell), "Знание выдаёт Бесплотность.")
	TEST_ASSERT_EQUAL(spell.charge_max, HERETIC_SPIRIT_INCORPOREAL_COOLDOWN, "Перезарядка 60 секунд.")
	var/flags_before = user.pass_flags
	var/alpha_before = user.alpha
	var/mob/living/carbon/human/grabber = allocate(/mob/living/carbon/human, locate(start.x, start.y + 1, start.z))
	grabber.start_pulling(user)
	grabber.setGrabState(GRAB_AGGRESSIVE)
	TEST_ASSERT(user.incapacitated(), "Агрессивный захват сковывает еретика.")
	TEST_ASSERT(spell.can_cast(user, FALSE, TRUE), "Бесплотность доступна в чужой хватке.")
	TEST_ASSERT(spirit.become_incorporeal(user), "Еретик становится бесплотным.")
	var/datum/status_effect/heretic_spirit_incorporeal/effect = user.has_status_effect(/datum/status_effect/heretic_spirit_incorporeal)
	TEST_ASSERT(effect && abs(effect.duration - world.time - HERETIC_SPIRIT_INCORPOREAL_DURATION) < 1, "Бесплотность длится 3 секунды.")
	TEST_ASSERT_NULL(user.pulledby, "Бесплотного не удержать.")
	grabber.start_pulling(user)
	TEST_ASSERT_NULL(user.pulledby, "Бесплотного не схватить заново.")
	TEST_ASSERT(!spirit.become_incorporeal(user), "Бесплотность не накладывается дважды.")
	TEST_ASSERT(user.has_movespeed_modifier(/datum/movespeed_modifier/heretic_spirit_incorporeal), "Бесплотный бежит быстрее.")
	TEST_ASSERT(user.alpha < alpha_before, "Бесплотный полупрозрачен.")
	var/mob/living/carbon/human/shooter = allocate(/mob/living/carbon/human, locate(start.x + 3, start.y, start.z))
	var/obj/item/projectile/bullet/bullet = blade_test_shot(shooter, user)
	bullet.damage = 20
	TEST_ASSERT_EQUAL(user.bullet_act(bullet, BODY_ZONE_CHEST), BULLET_ACT_FORCE_PIERCE, "Пуля проходит сквозь бесплотного.")
	var/obj/item/storage/toolbox/toolbox = allocate(/obj/item/storage/toolbox)
	shooter.forceMove(locate(start.x + 1, start.y, start.z))
	shooter.put_in_hands(toolbox)
	shooter.a_intent = INTENT_HARM
	toolbox.melee_attack_chain(shooter, user)
	TEST_ASSERT_EQUAL(user.getBruteLoss(), 0, "Ни пуля, ни ящик не ранят бесплотного.")
	TEST_ASSERT(!QDELETED(effect), "Чужие удары бесплотность не рвут.")
	var/turf/crowded = locate(start.x + 1, start.y, start.z)
	TEST_ASSERT(user.Move(crowded, EAST), "Бесплотный проходит сквозь человека.")
	var/obj/structure/table/table = allocate(/obj/structure/table, locate(start.x + 2, start.y, start.z))
	TEST_ASSERT(user.Move(get_turf(table), EAST), "Бесплотный проходит сквозь стол.")
	var/obj/item/kitchen/knife/knife = allocate(/obj/item/kitchen/knife)
	user.put_in_hands(knife)
	user.a_intent = INTENT_HARM
	user.CommonClickOn(shooter, "left=1")
	TEST_ASSERT(QDELETED(effect), "Попытка удара возвращает плоть.")
	TEST_ASSERT_EQUAL(shooter.getBruteLoss(), 0, "Удар бесплотного пропадает.")
	TEST_ASSERT_EQUAL(user.pass_flags, flags_before, "Флаги прохода возвращены.")
	TEST_ASSERT(!HAS_TRAIT_FROM(user, TRAIT_PASSTABLE, "heretic_spirit_incorporeal"), "Проход над столами снят.")
	TEST_ASSERT(!user.has_movespeed_modifier(/datum/movespeed_modifier/heretic_spirit_incorporeal), "Ускорение снято.")
	TEST_ASSERT_EQUAL(user.alpha, alpha_before, "Прозрачность возвращена.")
	user.dropItemToGround(knife)
	user.a_intent = INTENT_HELP
	TEST_ASSERT(spirit.become_incorporeal(user), "Бесплотность снова доступна при прямом вызове.")
	effect = user.has_status_effect(/datum/status_effect/heretic_spirit_incorporeal)
	user.CommonClickOn(get_step(user, NORTH), "left=1")
	TEST_ASSERT(!QDELETED(effect), "Клик по полу бесплотность не рвёт.")
	var/datum/eldritch_knowledge/spell/spirit_bell/bell_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_bell)
	var/obj/effect/proc_holder/spell/self/heretic_spirit/bell/bell = bell_knowledge.granted_spell
	spirit.combat_resource = 3
	bell.Trigger(user, FALSE)
	TEST_ASSERT(QDELETED(effect), "Попытка заклинания возвращает плоть.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 3, "Звон не состоялся: оболы целы.")
	TEST_ASSERT_EQUAL(shooter.getBruteLoss(), 0, "Звон никого не ударил.")
	TEST_ASSERT_EQUAL(bell.charge_counter, bell.charge_max, "Перезарядка звона не началась.")
	var/obj/effect/proc_holder/spell/targeted/touch/mansus_grasp/grasp = allocate(/obj/effect/proc_holder/spell/targeted/touch/mansus_grasp)
	TEST_ASSERT(grasp.ChargeHand(user), "Хватка в руке.")
	TEST_ASSERT(spirit.become_incorporeal(user), "Бесплотность с Хваткой в руке.")
	effect = user.has_status_effect(/datum/status_effect/heretic_spirit_incorporeal)
	user.CommonClickOn(shooter, "left=1")
	TEST_ASSERT(QDELETED(effect), "Хватка по живому возвращает плоть.")
	TEST_ASSERT_EQUAL(shooter.getBruteLoss(), 0, "Хватка бесплотного пропадает.")
	TEST_ASSERT_NOTNULL(grasp.attached_hand, "Пропавшая Хватка не тратит заряд.")
	user.CommonClickOn(shooter, "left=1")
	TEST_ASSERT(shooter.getBruteLoss() > 0, "Во плоти та же Хватка попадает.")
	TEST_ASSERT(spirit.become_incorporeal(user), "Бесплотность снова доступна.")
	effect = user.has_status_effect(/datum/status_effect/heretic_spirit_incorporeal)
	effect.duration = world.time
	TEST_ASSERT(wait_for_qdeleted(effect, 1 SECONDS), "Бесплотность кончается по сроку.")
	grabber.forceMove(locate(user.x, user.y + 1, user.z))
	grabber.start_pulling(user)
	TEST_ASSERT_EQUAL(user.pulledby, grabber, "После срока еретика снова можно схватить.")
	grabber.stop_pulling()
	user.handcuffed = allocate(/obj/item/restraints/handcuffs, user)
	user.update_handcuffed()
	TEST_ASSERT(!spirit.become_incorporeal(user), "В наручниках Бесплотность недоступна.")
	TEST_ASSERT(findtext(spirit.incorporeal_failure_reason, "наручниках"), "Отказ называет наручники: [spirit.incorporeal_failure_reason]")
	TEST_ASSERT(!spell.can_cast(user, FALSE, TRUE), "Кнопка в наручниках не срабатывает.")
	user.uncuff()
	var/flags_plain = user.pass_flags
	TEST_ASSERT(spirit.become_incorporeal(user), "Бесплотность перед вознесением.")
	effect = user.has_status_effect(/datum/status_effect/heretic_spirit_incorporeal)
	var/datum/component/heretic_spirit_ferryman/ferryman = user.AddComponent(/datum/component/heretic_spirit_ferryman, spirit)
	effect.end("проверка")
	TEST_ASSERT(user.pass_flags & PASSMOB, "Конец Бесплотности не отнимает у перевозчика проход сквозь людей.")
	qdel(ferryman)
	TEST_ASSERT_EQUAL(user.pass_flags, flags_plain, "Без обоих источников флаги прохода прежние.")

/// Удержать душу на третьей ступени, Переправа на четвёртой, Бесплотность на пятой, Метка Духа на шестой, Фонарь с Кошелём на восьмой; цены при знаниях.
/datum/unit_test/heretic_spirit_layout/Run()
	var/datum/heretic_path/path = GLOB.heretic_paths[PATH_SPIRIT]
	TEST_ASSERT_EQUAL(path.knowledge[3], /datum/eldritch_knowledge/spell/spirit_hold, "Удержать душу на третьей ступени.")
	TEST_ASSERT_EQUAL(path.knowledge[4], /datum/eldritch_knowledge/spell/spirit_step, "Переправа на четвёртой ступени.")
	var/datum/eldritch_knowledge/first_capture = path.knowledge[2]
	var/datum/eldritch_knowledge/capture = path.knowledge[3]
	TEST_ASSERT(initial(first_capture.cost) + initial(capture.cost) <= HERETIC_STARTING_KNOWLEDGE, "Захват по карману со стартовыми очками.")
	TEST_ASSERT_EQUAL(path.knowledge[5], /datum/eldritch_knowledge/spell/spirit_incorporeal, "Бесплотность на пятой ступени.")
	TEST_ASSERT_EQUAL(path.knowledge[6], /datum/eldritch_knowledge/spirit_mark, "Метка Духа на шестой ступени.")
	TEST_ASSERT_EQUAL(path.knowledge[8], /datum/eldritch_knowledge/spirit_relic, "Фонарь на восьмой ступени.")
	var/datum/eldritch_knowledge/hold = allocate(/datum/eldritch_knowledge/spell/spirit_hold)
	var/datum/eldritch_knowledge/incorporeal = allocate(/datum/eldritch_knowledge/spell/spirit_incorporeal)
	var/datum/eldritch_knowledge/mark = allocate(/datum/eldritch_knowledge/spirit_mark)
	TEST_ASSERT_EQUAL(hold.cost, 2, "Захват стоит 2.")
	TEST_ASSERT_EQUAL(incorporeal.cost, 2, "Уход стоит 2.")
	TEST_ASSERT_EQUAL(mark.cost, 2, "Метка стоит 2.")
	var/datum/eldritch_knowledge/spirit_relic/relic = allocate(/datum/eldritch_knowledge/spirit_relic)
	TEST_ASSERT_EQUAL(relic.cost, 1, "Фонарь стоит 1.")
	TEST_ASSERT_EQUAL(jointext(relic.passive_values, "/"), "6/7/8", "Кошель утонувших качается в Фонаре.")

/// Тексты Духа называют числа из правил.
/datum/unit_test/heretic_spirit_texts/Run()
	var/datum/heretic_path/path = GLOB.heretic_paths[PATH_SPIRIT]
	var/datum/eldritch_knowledge/base_spirit/base = allocate(/datum/eldritch_knowledge/base_spirit)
	for(var/fragment in list("[HERETIC_SPIRIT_OBOL_LIMIT] обол", "[HERETIC_SPIRIT_WHISPER_TIME / (1 MINUTES)] минут", "«Помощи»"))
		TEST_ASSERT(findtext(base.desc, fragment), "Описание базы называет «[fragment]».")
	var/datum/eldritch_knowledge/hold = allocate(/datum/eldritch_knowledge/spell/spirit_hold)
	var/obj/effect/proc_holder/spell/pointed/heretic_spirit/hold/hold_spell = /obj/effect/proc_holder/spell/pointed/heretic_spirit/hold
	for(var/fragment in list("[HERETIC_SPIRIT_HOLD_DURATION / (1 SECONDS)] секунд", "[HERETIC_SPIRIT_HOLD_BREAK_DAMAGE]+", "[HERETIC_SPIRIT_HOLD_COOLDOWN / (1 SECONDS)] секунд", "[HERETIC_SPIRIT_HOLD_TELEGRAPH / (1 SECONDS)] секунд", "растолкать за [HERETIC_CAPTURE_SHAKE_TIME / (1 SECONDS)] секунды", "за [HERETIC_POCKET_PULL_TIME / (1 SECONDS)] секунд"))
		TEST_ASSERT(findtext(hold.desc, fragment), "Описание Удержать душу называет «[fragment]».")
		TEST_ASSERT(findtext(initial(hold_spell.hold_desc), fragment), "Кнопка Удержать душу называет «[fragment]».")
	var/datum/eldritch_knowledge/final_eldritch/spirit_final/finale = allocate(/datum/eldritch_knowledge/final_eldritch/spirit_final)
	for(var/fragment in list("[HERETIC_SPIRIT_FERRY_RANGE] клетках", "[HERETIC_SPIRIT_FERRY_OBOLS] обола", "Причал", "втрое"))
		TEST_ASSERT(findtext(finale.desc, fragment), "Вознесение называет «[fragment]».")
	var/obj/structure/heretic_spirit_mooring/mooring_type = /obj/structure/heretic_spirit_mooring
	TEST_ASSERT(findtext(initial(mooring_type.desc), "втрое"), "Причал при осмотре называет нулевой жезл.")
	var/datum/eldritch_knowledge/spirit_relic/relic = allocate(/datum/eldritch_knowledge/spirit_relic)
	TEST_ASSERT(findtext(relic.desc, "до дна"), "Фонарь описывает плату Кошеля.")
	var/datum/eldritch_knowledge/incorporeal = allocate(/datum/eldritch_knowledge/spell/spirit_incorporeal)
	var/obj/effect/proc_holder/spell/incorporeal_spell = /obj/effect/proc_holder/spell/self/heretic_spirit/incorporeal
	for(var/fragment in list("[HERETIC_SPIRIT_INCORPOREAL_DURATION / (1 SECONDS)] секунд", "[HERETIC_SPIRIT_INCORPOREAL_COOLDOWN / (1 SECONDS)] секунд"))
		TEST_ASSERT(findtext(incorporeal.desc, fragment), "Описание Бесплотности называет «[fragment]».")
		TEST_ASSERT(findtext(initial(incorporeal_spell.desc), fragment), "Кнопка Бесплотности называет «[fragment]».")
	var/datum/eldritch_knowledge/mark = allocate(/datum/eldritch_knowledge/spirit_mark)
	for(var/fragment in list("[HERETIC_SPIRIT_BLADE_BONUS] ушиб", "[HERETIC_SPIRIT_BLADE_COOLDOWN / (1 SECONDS)] секунд"))
		TEST_ASSERT(findtext(mark.desc, fragment), "Описание Метки Духа называет «[fragment]».")
	TEST_ASSERT(findtext(path.capture_summary, "[HERETIC_SPIRIT_HOLD_DURATION / (1 SECONDS)] секунд"), "Модель пути называет срок захвата.")
	TEST_ASSERT(findtext(path.escape_summary, "[HERETIC_SPIRIT_INCORPOREAL_DURATION / (1 SECONDS)] секунд"), "Модель пути называет срок ухода.")
	var/datum/heretic_deed/spirit/deed = allocate(/datum/heretic_deed/spirit)
	TEST_ASSERT(findtext(deed.desc, "отдел"), "Дело называет отделы.")
	TEST_ASSERT(findtext(deed.hint, "[HERETIC_SPIRIT_WHISPER_TIME / (1 MINUTES)] минут"), "Подсказка дела называет срок шёпота.")

/// Хоткей Бесплотности срабатывает в агрессивном захвате и вырывает из него.
/datum/unit_test/heretic_spirit_incorporeal_hotkey/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/basic)
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_incorporeal)
	var/mob/living/carbon/human/user = heretic.owner.current
	heretic.collect_combat_spells(list())
	var/slot = heretic.ability_hotkey_types.Find(/obj/effect/proc_holder/spell/self/heretic_spirit/incorporeal)
	TEST_ASSERT(slot, "У Бесплотности есть слот горячей клавиши.")
	var/mob/living/carbon/human/grabber = allocate(/mob/living/carbon/human, get_step(user, NORTH))
	grabber.start_pulling(user)
	grabber.setGrabState(GRAB_AGGRESSIVE)
	TEST_ASSERT(user.activate_ability_hotkey(slot), "Хоткей Бесплотности обработан.")
	TEST_ASSERT_NOTNULL(user.has_status_effect(/datum/status_effect/heretic_spirit_incorporeal), "В захвате хоткей делает еретика бесплотным.")
	TEST_ASSERT_NULL(user.pulledby, "Бесплотность разрывает захват.")

/// Дверь Духа: своя удержанная душа цели охоты в руке сама уводит пустое тело рядом в изнанку за секунду, что бы ни лежало во второй руке, и остаётся в руке; без удержания, с чужой душой и вдали от тела - нет; сердце по-прежнему предлагает ту же дверь; одна «Помощь» душу не возвращает, 2 секунды растолкать - возвращают.
/datum/unit_test/heretic_spirit_pocket_door/Run()
	allocated += new /datum/heretic_test_station_level(run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = spirit_hold_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/turf/origin = get_turf(user)
	var/turf/spot = get_step(user, EAST)
	var/mob/living/carbon/human/victim = allocate_hunt_victim(heretic, spot)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human, get_step(user, NORTH))
	var/obj/item/storage/toolbox/toolbox = allocate(/obj/item/storage/toolbox, origin)
	TEST_ASSERT_NULL(spirit.pocket_door(user, victim), "Без удержанной души двери нет.")
	var/datum/status_effect/heretic_spirit_hold/hold = seize_spirit_soul(spirit, user, other)
	TEST_ASSERT_NOTNULL(hold, "В руке душа другого человека.")
	TEST_ASSERT_NULL(spirit.pocket_door(user, victim), "Чужая душа в руке цель не переправляет.")
	TEST_ASSERT(!spirit.ferry_body(user, victim), "Чужой душой тело цели не увести.")
	hold.release("проверка")
	TEST_ASSERT(user.put_in_hands(toolbox), "Вторая рука занята ящиком.")
	hold = seize_spirit_soul(spirit, user, victim)
	TEST_ASSERT_NOTNULL(hold, "Душа цели охоты в руке.")
	var/list/door = spirit.pocket_door(user, victim)
	TEST_ASSERT_NOTNULL(door, "Душа в руке открывает дверь и с занятой второй рукой: сердце коснётся тела той же дверью.")
	TEST_ASSERT_EQUAL(door["name"], "за реку", "Дверь подписана.")
	TEST_ASSERT_EQUAL(door["time"], HERETIC_POCKET_PULL_TIME, "Переправа занимает [HERETIC_POCKET_PULL_TIME / (1 SECONDS)] с.")
	user.forceMove(get_step(origin, WEST))
	TEST_ASSERT_NULL(spirit.pocket_door(user, victim), "Вдали от тела двери нет.")
	TEST_ASSERT(!spirit.ferry_body(user, victim), "Вдали от тела душой его не увести.")
	user.forceMove(origin)
	TEST_ASSERT(spirit.ferry_body(user, victim), "Душа в руке уводит своё тело в изнанку.")
	TEST_ASSERT(heretic.pocket_holds(victim), "Тело в изнанке.")
	TEST_ASSERT(!QDELETED(hold) && (hold.soul_item in user.held_items), "Душа остаётся в руке и в изнанке.")
	heretic.pocket.collapse("проверка")
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, get_step(victim, SOUTH))
	victim.help_shake_act(crew)
	TEST_ASSERT(!QDELETED(hold) && victim.IsParalyzed(), "Одна «Помощь» душу не возвращает.")
	TEST_ASSERT(LAZYFIND(crew.do_afters, victim), "«Помощь» начинает расталкивать пустое тело.")
	TEST_ASSERT(wait_for_qdeleted(hold, HERETIC_CAPTURE_SHAKE_TIME * 2), "Две секунды растолкать возвращают душу.")
	TEST_ASSERT(!victim.IsParalyzed(), "Растолканное тело снова двигается.")

/// Выходы Духа: свои тела с оболом на станции, на соседней с телом клетке, где разрешены телепорты; чужой и снятый обол - нет.
/datum/unit_test/heretic_spirit_pocket_exits/Run()
	allocated += new /datum/heretic_test_station_level(run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/turf/origin = get_turf(user)
	var/datum/antagonist/heretic/rival = allocate_deed_heretic(PATH_SPIRIT)
	var/datum/eldritch_knowledge/base_spirit/rival_spirit = rival.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/carbon/human/corpse = spirit_corpse(locate(origin.x + 3, origin.y + 2, origin.z))
	var/mob/living/carbon/human/foreign = spirit_corpse(locate(origin.x + 1, origin.y + 4, origin.z))
	var/turf/sealed = get_step(corpse, NORTH)
	heretic_test_area(sealed, /area/unit_test_moon_noteleport)
	TEST_ASSERT_EQUAL(length(spirit.pocket_exits(user)), 0, "Без оболов выходов нет.")
	TEST_ASSERT(spirit.place_obol(user, corpse), "Свой обол лёг: [spirit.grasp_failure_reason]")
	TEST_ASSERT(rival_spirit.place_obol(rival.owner.current, foreign), "Чужой обол лёг: [rival_spirit.grasp_failure_reason]")
	var/list/exits = spirit.pocket_exits(user)
	TEST_ASSERT_EQUAL(length(exits), 1, "Выход - только своё тело с оболом.")
	for(var/label in exits)
		var/turf/exit = exits[label]
		TEST_ASSERT(findtext(label, "Обол - "), "Выход подписан оболом и отделом: [label]")
		TEST_ASSERT_EQUAL(get_dist(exit, corpse), 1, "Выход на соседней с телом клетке: [label]")
		TEST_ASSERT(heretic_pocket_landable(exit), "Выход - свободный пол: [label]")
		TEST_ASSERT(exit != sealed && heretic_pocket_exit_allowed(exit), "Соседняя клетка без телепортов пропущена: [label]")
	var/listed = FALSE
	for(var/label in heretic.pocket_exits(user))
		if(findtext(label, "Обол - "))
			listed = TRUE
	TEST_ASSERT(listed, "Изнанка предлагает выход к оболу.")
	qdel(heretic_craft_on(corpse, "spirit_obol"))
	TEST_ASSERT_EQUAL(length(spirit.pocket_exits(user)), 0, "Снятый обол больше не выход.")

/// В агрессивном захвате Бесплотность называет настоящую причину отказа: для способности, доступной в захвате, хватка не причина.
/datum/unit_test/heretic_spirit_grabbed_refusal_reason/Run()
	var/datum/antagonist/heretic/heretic = spirit_hold_heretic()
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_incorporeal)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_bell)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/spell/spirit_incorporeal/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_incorporeal)
	var/obj/effect/proc_holder/spell/self/heretic_spirit/incorporeal/spell = knowledge.granted_spell
	var/datum/eldritch_knowledge/spell/spirit_bell/bell_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_bell)
	var/obj/effect/proc_holder/spell/self/heretic_spirit/bell/bell = bell_knowledge.granted_spell
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	TEST_ASSERT_NOTNULL(seize_spirit_soul(spirit, user, victim), "Душа в руке.")
	var/mob/living/carbon/human/grabber = allocate(/mob/living/carbon/human, get_step(user, NORTH))
	grabber.start_pulling(user)
	grabber.setGrabState(GRAB_AGGRESSIVE)
	TEST_ASSERT(user.incapacitated(), "Агрессивный захват сковывает еретика.")
	TEST_ASSERT(!spell.can_cast(user, FALSE, TRUE), "С душой в руке Бесплотность недоступна.")
	TEST_ASSERT(findtext(spell.heretic_failure_reason, "душу"), "Отказ называет душу в руке, а не хватку: [spell.heretic_failure_reason]")
	TEST_ASSERT(!bell.can_cast(user, FALSE, TRUE), "Звон в захвате недоступен.")
	TEST_ASSERT(findtext(bell.heretic_failure_reason, "не можете действовать"), "Способность без работы в захвате называет хватку: [bell.heretic_failure_reason]")

/// Бесплотный удар предметом по двери, машине или соседней стене пропадает и возвращает плоть; пустая рука в «Вреде» открывает дверь, а дальний клик по стене и игрушка, уложенная в кровать, плоть не возвращают.
/datum/unit_test/heretic_spirit_incorporeal_objects/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_heretic(start)
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_incorporeal)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/obj/machinery/door/airlock/door = allocate(/obj/machinery/door/airlock, locate(start.x + 1, start.y, start.z))
	door.machine_stat &= ~NOPOWER
	var/obj/machinery/space_heater/heater = allocate(/obj/machinery/space_heater, locate(start.x, start.y + 1, start.z))
	var/obj/structure/bed/bed = allocate(/obj/structure/bed, locate(start.x, start.y - 1, start.z))
	var/turf/wall = locate(start.x - 2, start.y, start.z)
	TEST_ASSERT(isclosedturf(wall), "За полом резервации стоит стена.")
	var/obj/item/kitchen/knife/knife = allocate(/obj/item/kitchen/knife)
	user.put_in_hands(knife)
	user.a_intent = INTENT_HARM
	var/door_integrity = door.obj_integrity
	TEST_ASSERT(spirit.become_incorporeal(user), "Еретик бесплотен.")
	var/datum/status_effect/heretic_spirit_incorporeal/effect = user.has_status_effect(/datum/status_effect/heretic_spirit_incorporeal)
	user.CommonClickOn(door, "left=1")
	TEST_ASSERT(QDELETED(effect), "Удар ножом по двери возвращает плоть.")
	TEST_ASSERT_EQUAL(door.obj_integrity, door_integrity, "Удар бесплотного по двери пропадает.")
	TEST_ASSERT(spirit.become_incorporeal(user), "Бесплотность перед дальним кликом по стене.")
	effect = user.has_status_effect(/datum/status_effect/heretic_spirit_incorporeal)
	user.CommonClickOn(wall, "left=1")
	TEST_ASSERT(!QDELETED(effect), "Клик ножом по стене через клетку плоть не возвращает.")
	user.forceMove(locate(start.x - 1, start.y, start.z))
	user.CommonClickOn(wall, "left=1")
	TEST_ASSERT(QDELETED(effect), "Удар ножом по соседней стене возвращает плоть.")
	user.dropItemToGround(knife)
	user.forceMove(start)
	user.a_intent = INTENT_HELP
	var/obj/item/storage/toolbox/toolbox = allocate(/obj/item/storage/toolbox)
	user.put_in_hands(toolbox)
	var/heater_integrity = heater.obj_integrity
	TEST_ASSERT(spirit.become_incorporeal(user), "Бесплотность перед ударом по машине.")
	effect = user.has_status_effect(/datum/status_effect/heretic_spirit_incorporeal)
	user.CommonClickOn(heater, "left=1")
	TEST_ASSERT(QDELETED(effect), "Удар ящиком по машине и в «Помощи» возвращает плоть.")
	TEST_ASSERT_EQUAL(heater.obj_integrity, heater_integrity, "Удар бесплотного по машине пропадает.")
	user.dropItemToGround(toolbox)
	var/obj/item/toy/plush/carpplushie/plush = allocate(/obj/item/toy/plush/carpplushie)
	user.put_in_hands(plush)
	TEST_ASSERT(spirit.become_incorporeal(user), "Бесплотность перед укладкой игрушки.")
	effect = user.has_status_effect(/datum/status_effect/heretic_spirit_incorporeal)
	user.CommonClickOn(bed, "left=1")
	TEST_ASSERT_EQUAL(plush.loc, bed.loc, "Игрушка уложена в кровать.")
	TEST_ASSERT(!QDELETED(effect), "Игрушка в кровати плоть не возвращает.")
	user.a_intent = INTENT_HARM
	user.CommonClickOn(door, "left=1")
	TEST_ASSERT(!QDELETED(effect), "Пустая рука в «Вреде» у двери плоть не возвращает.")
	var/list/budget = new_wait_budget(2 SECONDS, "бесплотный открывает дверь")
	while(door.density)
		if(!wait_budget_tick(budget))
			break
	TEST_ASSERT(!door.density, "Бесплотный открывает дверь рукой.")
	qdel(effect)

/// Удаление тела посреди удержания души и удаление бесплотного еретика проходят без рантайма и снимают оба состояния.
/datum/unit_test/heretic_spirit_hold_victim_deleted/Run()
	var/datum/antagonist/heretic/heretic = spirit_hold_heretic()
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_incorporeal)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/datum/status_effect/heretic_spirit_hold/hold = seize_spirit_soul(spirit, user, victim)
	TEST_ASSERT_NOTNULL(hold, "Душа в руке.")
	var/datum/status_effect/restraint = hold.restraint
	var/obj/item/soul_item = hold.soul_item
	TEST_ASSERT(victim.IsParalyzed(), "Пустое тело не двигается.")
	qdel(victim)
	TEST_ASSERT(QDELETED(hold) && QDELETED(restraint), "Удаление тела снимает удержание и паралич.")
	TEST_ASSERT(QDELETED(soul_item), "Душа исчезает из руки.")
	TEST_ASSERT_NULL(spirit.soul_hold, "Знание забывает удержание.")
	var/datum/antagonist/heretic/ghost = spirit_hold_heretic()
	ghost.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_incorporeal)
	var/mob/living/carbon/human/ghost_body = ghost.owner.current
	var/datum/eldritch_knowledge/base_spirit/ghost_spirit = ghost.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	TEST_ASSERT(ghost_spirit.become_incorporeal(ghost_body), "Второй еретик бесплотен.")
	var/datum/status_effect/heretic_spirit_incorporeal/effect = ghost_body.has_status_effect(/datum/status_effect/heretic_spirit_incorporeal)
	qdel(ghost_body)
	TEST_ASSERT(QDELETED(effect), "Удалённый бесплотный еретик не оставляет состояния.")

/// Паралич пустого тела, продлённый чужим Paralyze, переживает конец удержания души, а свой - уходит вместе с ним.
/datum/unit_test/heretic_spirit_hold_foreign_paralyze/Run()
	var/datum/antagonist/heretic/heretic = spirit_hold_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/datum/status_effect/heretic_spirit_hold/hold = seize_spirit_soul(spirit, user, victim)
	TEST_ASSERT_NOTNULL(hold, "Душа в руке.")
	var/datum/status_effect/restraint = hold.restraint
	victim.Paralyze(HERETIC_SPIRIT_HOLD_DURATION * 2)
	TEST_ASSERT(restraint.duration > hold.duration, "Чужой Paralyze продлил паралич удержания.")
	SEND_SIGNAL(victim, COMSIG_LIVING_HERETIC_CAPTURE_SHAKEN)
	TEST_ASSERT(QDELETED(hold), "Растолканное тело возвращает душу.")
	TEST_ASSERT(!QDELETED(restraint) && victim.IsParalyzed(), "Продлённый чужим оглушением паралич остаётся.")
	qdel(restraint)
	for(var/datum/status_effect/heretic_capture_immunity/immunity as anything in victim.has_status_effect_list(/datum/status_effect/heretic_capture_immunity))
		qdel(immunity)
	hold = seize_spirit_soul(spirit, user, victim)
	TEST_ASSERT_NOTNULL(hold, "Душа снова в руке.")
	restraint = hold.restraint
	SEND_SIGNAL(victim, COMSIG_LIVING_HERETIC_CAPTURE_SHAKEN)
	TEST_ASSERT(QDELETED(hold) && QDELETED(restraint) && !victim.IsParalyzed(), "Непродлённый паралич уходит вместе с удержанием.")

/// Пустое тело в руке перевозчика немо: ни голосом, ни по рации не позвать; вернувшаяся душа снова говорит.
/datum/unit_test/heretic_spirit_hold_mutes/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/datum/eldritch_knowledge/base_spirit/spirit = allocate(/datum/eldritch_knowledge/base_spirit)
	var/datum/status_effect/heretic_spirit_hold/hold = victim.apply_status_effect(/datum/status_effect/heretic_spirit_hold, user, spirit)
	TEST_ASSERT_NOTNULL(hold, "Душа в руке перевозчика.")
	TEST_ASSERT(HAS_TRAIT(victim, TRAIT_MUTE), "Пустое тело немо.")
	TEST_ASSERT(!victim.can_speak_vocal(), "Пустое тело не может говорить.")
	qdel(hold)
	TEST_ASSERT(!HAS_TRAIT(victim, TRAIT_MUTE), "Вернувшаяся душа снова говорит.")

/datum/unit_test/proc/spirit_has_overlay_state(atom/target, state)
	for(var/mutable_appearance/overlay as anything in target.overlays)
		if(overlay.icon_state == state)
			return TRUE
	return FALSE

/// Душа - бледная копия жертвы без глаз и губ: тот же облик и одежда, полупрозрачна, колышется, ноги тают, светится в темноте.
/datum/unit_test/heretic_spirit_soul_look/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/face = 0
	for(var/mutable_appearance/overlay as anything in victim.overlays)
		if(overlay.layer == -BODY_LAYER)
			face++
	TEST_ASSERT(face, "У жертвы на лице есть глаза.")
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
	var/obj/structure/heretic_spirit_soul/anchor = soul.anchor
	TEST_ASSERT_EQUAL(anchor.icon, victim.icon, "Душа повторяет облик тела.")
	TEST_ASSERT(length(anchor.overlays), "Душа одета, как тело.")
	for(var/mutable_appearance/overlay as anything in anchor.overlays)
		TEST_ASSERT(overlay.layer != -BODY_LAYER, "У души стёрто лицо.")
	TEST_ASSERT(findtext(anchor.name, victim.real_name), "Душа подписана именем хозяина.")
	TEST_ASSERT(anchor.alpha < 255, "Душа полупрозрачная: [anchor.alpha].")
	TEST_ASSERT(!isnull(anchor.color), "Душа выкрашена бледными чернилами: [json_encode(anchor.color)], у тела [json_encode(victim.color)].")
	TEST_ASSERT(!anchor.density, "Душа не загораживает проход.")
	TEST_ASSERT_EQUAL(PLANE_TO_TRUE(anchor.plane), GAME_PLANE, "Душа рисуется на игровой плоскости, а не под полом.")
	var/matrix/shape = anchor.transform
	TEST_ASSERT(shape.e > 1, "Душа вытянута вверх.")
	TEST_ASSERT(anchor.get_filter("heretic_spirit_soul_wave") && anchor.get_filter("heretic_spirit_soul_fade"), "Душа колышется, а ноги тают в туман.")
	TEST_ASSERT(anchor.glow && (anchor.glow in anchor.vis_contents), "Душа светится в темноте.")
	TEST_ASSERT_NOTEQUAL(anchor.render_target, victim.render_target, "Душа не перехватывает цель отрисовки тела.")
	TEST_ASSERT("spirit_soul_fade" in icon_states('modular_bluemoon/icons/obj/heretic_spirit_effects.dmi'), "Маска тающих ног нарисована.")
	var/obj/effect/abstract/heretic_vfx_glow/glow = anchor.glow
	qdel(soul)
	TEST_ASSERT(QDELETED(anchor) && QDELETED(glow), "Погасшая душа уносит свечение.")

/// Подсказки жертве Духа короткие: значки состояний и предупреждения не длиннее 250 знаков.
/datum/unit_test/heretic_spirit_victim_hints/Run()
	for(var/alert_type in list(/atom/movable/screen/alert/status_effect/heretic_spirit, /atom/movable/screen/alert/status_effect/heretic_spirit_hold))
		var/atom/movable/screen/alert/alert = alert_type
		TEST_ASSERT(length_char(initial(alert.desc)) <= 250, "[alert_type]: подсказка [length_char(initial(alert.desc))] знаков.")
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_reap)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	victim.logging[num2text(LOG_ATTACK)] = list()
	TEST_ASSERT(spirit.reap(user, victim), "Жатва ударила.")
	for(var/obj/structure/heretic_spirit_soul/anchor in get_turf(victim))
		TEST_ASSERT(length_char(anchor.desc) <= 250, "Осмотр души короткий: [length_char(anchor.desc)] знаков.")

/// Обол кладёт серебряные монеты на глаза трупа; нулевой жезл снимает их вместе с оболом.
/datum/unit_test/heretic_spirit_obol_coins/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/carbon/human/corpse = spirit_corpse(get_step(user, EAST))
	TEST_ASSERT("spirit_obol_eyes" in icon_states('modular_bluemoon/icons/obj/heretic_spirit_effects.dmi'), "Монеты нарисованы.")
	TEST_ASSERT(!spirit_has_overlay_state(corpse, "spirit_obol_eyes"), "До обола глаза открыты.")
	TEST_ASSERT(spirit.place_obol(user, corpse), "Обол лёг: [spirit.grasp_failure_reason]")
	TEST_ASSERT(spirit_has_overlay_state(corpse, "spirit_obol_eyes"), "На глазах трупа лежат монеты.")
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, get_step(user, NORTH))
	var/obj/item/nullrod/rod = allocate(/obj/item/nullrod)
	crew.put_in_hands(rod)
	rod.melee_attack_chain(crew, corpse)
	TEST_ASSERT_NULL(heretic_craft_on(corpse, "spirit_obol"), "Нулевой жезл снял обол.")
	TEST_ASSERT(!spirit_has_overlay_state(corpse, "spirit_obol_eyes"), "Монеты сняты вместе с оболом.")

/// «Притянуть душу» тянет дальнюю душу к вам, но не на вашу клетку, а соседнюю берёт в руку; рывок перезаряжается 6 секунд, захват - 40.
/datum/unit_test/heretic_spirit_pull_button/Run()
	var/datum/antagonist/heretic/heretic = spirit_hold_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/obj/effect/proc_holder/spell/pointed/heretic_spirit/hold/spell = spirit_pull_spell(heretic)
	var/turf/origin = get_turf(user)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, locate(origin.x + 2, origin.y, origin.z))
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
	var/turf/soul_spot = get_turf(soul.anchor)
	TEST_ASSERT(spell.can_target(soul.anchor, user, TRUE), "Душу в двух клетках можно притянуть: [spell.heretic_failure_reason]")
	spell.cast(list(soul.anchor), user)
	TEST_ASSERT(soul.shifted, "Душа притянута.")
	TEST_ASSERT_EQUAL(get_dist(user, soul.anchor), 1, "Душа встала рядом, а не на клетку перевозчика.")
	TEST_ASSERT_EQUAL(get_dist(soul_spot, soul.anchor), 1, "Из двух клеток душа сдвинулась на одну.")
	TEST_ASSERT_EQUAL(spell.charge_max, HERETIC_SPIRIT_PULL_COOLDOWN, "Рывок перезаряжается 6 секунд.")
	TEST_ASSERT(spell.can_target(soul.anchor, user, TRUE), "Соседнюю душу та же кнопка берёт в руку: [spell.heretic_failure_reason]")
	spell.cast(list(soul.anchor), user)
	var/list/budget = new_wait_budget(3 SECONDS, "душа в руке")
	while(!victim.has_status_effect(/datum/status_effect/heretic_spirit_hold))
		if(!wait_budget_tick(budget))
			break
	var/datum/status_effect/heretic_spirit_hold/hold = victim.has_status_effect(/datum/status_effect/heretic_spirit_hold)
	TEST_ASSERT_NOTNULL(hold, "Притянутая душа взята в руку.")
	TEST_ASSERT_EQUAL(spell.charge_max, HERETIC_SPIRIT_HOLD_COOLDOWN, "После захвата кнопка перезаряжается 40 секунд.")
	hold?.release("проверка")

/// «Притянуть душу» по живому телу без души сама отделяет её за обол, без урона, и сразу тянет; вплотную со «Удержать душу» берёт её в руку. Без обола, вплотную без «Удержать душу», у чужой души, союзника и под антимагией - отказ без траты.
/datum/unit_test/heretic_spirit_pull_separates/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spirit_grasp)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/obj/effect/proc_holder/spell/pointed/heretic_spirit/hold/spell = spirit_pull_spell(heretic)
	var/turf/origin = get_turf(user)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, locate(origin.x + 3, origin.y, origin.z))
	spirit.combat_resource = 0
	TEST_ASSERT(!spell.can_target(victim, user, TRUE), "Без обола душу кнопкой не отделить.")
	TEST_ASSERT(findtext(spell.heretic_failure_reason, "обол"), "Отказ называет обол: [spell.heretic_failure_reason]")
	spirit.combat_resource = 2
	TEST_ASSERT(spell.can_target(victim, user, TRUE), "По телу без души кнопка готова: [spell.heretic_failure_reason]")
	spell.cast(list(victim), user)
	var/datum/status_effect/heretic_spirit/separated/soul = victim.has_status_effect(/datum/status_effect/heretic_spirit/separated)
	TEST_ASSERT_NOTNULL(soul, "Кнопка отделила душу.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 1, "Отделение кнопкой стоит обол.")
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "Отделение кнопкой не ранит.")
	TEST_ASSERT(soul?.shifted, "Отделённая душа сразу притянута.")
	TEST_ASSERT_EQUAL(get_dist(origin, soul?.anchor), 1, "Душа сдвинулась к перевозчику.")
	var/mob/living/carbon/human/close = allocate(/mob/living/carbon/human, locate(origin.x, origin.y + 1, origin.z))
	TEST_ASSERT(!spell.can_target(close, user, TRUE), "Вплотную без «Удержать душу» душу некуда тянуть.")
	TEST_ASSERT(findtext(spell.heretic_failure_reason, "Удержать душу"), "Отказ называет знание захвата: [spell.heretic_failure_reason]")
	spell.cast(list(close), user)
	TEST_ASSERT_NULL(close.has_status_effect(/datum/status_effect/heretic_spirit/separated), "Отказ не отделяет душу.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 1, "Отказ не тратит обол.")
	var/mob/living/carbon/human/warded = allocate(/mob/living/carbon/human, locate(origin.x + 2, origin.y + 2, origin.z))
	var/datum/component/anti_magic/protection = warded.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 5)
	TEST_ASSERT(!spell.can_target(warded, user, TRUE), "Антимагия не даёт отделить душу.")
	TEST_ASSERT(findtext(spell.heretic_failure_reason, "защищена от магии"), "Отказ называет антимагию: [spell.heretic_failure_reason]")
	TEST_ASSERT_EQUAL(protection.charges, 5, "Проверка не тратит заряды антимагии.")
	var/datum/antagonist/heretic/ally = allocate_heretic(locate(origin.x + 2, origin.y + 1, origin.z))
	TEST_ASSERT(!spell.can_target(ally.owner.current, user, TRUE), "Душу союзника Мансуса не отделить.")
	var/datum/antagonist/heretic/rival = allocate_heretic(locate(origin.x + 4, origin.y + 3, origin.z))
	rival.selected_path = PATH_SPIRIT
	rival.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/base_spirit/rival_spirit = rival.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/carbon/human/claimed = allocate(/mob/living/carbon/human, locate(origin.x + 3, origin.y + 3, origin.z))
	TEST_ASSERT_NOTNULL(rival_spirit.separate(claimed, rival_spirit), "Соперник отделил душу.")
	TEST_ASSERT(!spell.can_target(claimed, user, TRUE), "Чужую отделённую душу не перехватить.")
	TEST_ASSERT(findtext(spell.heretic_failure_reason, "друг"), "Отказ называет чужого перевозчика: [spell.heretic_failure_reason]")
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_hold)
	TEST_ASSERT(spell.can_target(close, user, TRUE), "Со «Удержать душу» соседнее тело годится: [spell.heretic_failure_reason]")
	spell.cast(list(close), user)
	TEST_ASSERT_EQUAL(spirit.combat_resource, 0, "Отделение вплотную тоже стоит обол.")
	var/list/budget = new_wait_budget(3 SECONDS, "душа соседа в руке")
	while(!close.has_status_effect(/datum/status_effect/heretic_spirit_hold))
		if(!wait_budget_tick(budget))
			break
	var/datum/status_effect/heretic_spirit_hold/hold = close.has_status_effect(/datum/status_effect/heretic_spirit_hold)
	TEST_ASSERT_NOTNULL(hold, "Вплотную одна кнопка отделяет душу и берёт её в руку.")
	hold?.release("проверка")

/// Пустое тело: стеклянные глаза, блёклые краски и нить от руки перевозчика к телу, которая тянется за ним; в руке видно, чья душа; возврат снимает всё.
/datum/unit_test/heretic_spirit_empty_body/Run()
	var/datum/antagonist/heretic/heretic = spirit_hold_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	TEST_ASSERT("spirit_hollow_eyes" in icon_states('modular_bluemoon/icons/obj/heretic_spirit_effects.dmi'), "Стеклянные глаза нарисованы.")
	var/datum/status_effect/heretic_spirit_hold/hold = seize_spirit_soul(spirit, user, victim)
	TEST_ASSERT_NOTNULL(hold, "Душа в руке.")
	TEST_ASSERT(spirit_has_overlay_state(victim, "spirit_hollow_eyes"), "Глаза пустого тела стеклянные.")
	TEST_ASSERT_NOTNULL(victim.get_filter("heretic_spirit_hollow"), "Краски уходят из тела.")
	var/datum/beam/heretic_spirit_thread/thread = hold.thread
	TEST_ASSERT(thread?.origin == user && thread.target == victim, "Нить тянется от руки перевозчика к телу.")
	TEST_ASSERT(findtext(hold.soul_item.name, victim.real_name), "В руке видно, чья это душа.")
	TEST_ASSERT_EQUAL(hold.soul_item.icon, victim.icon, "Душа в руке - копия хозяина.")
	user.forceMove(get_step(get_step(user, WEST), WEST))
	TEST_ASSERT(length(thread.elements) >= 2, "Нить тянется за перевозчиком.")
	hold.release("проверка")
	TEST_ASSERT(QDELETED(thread), "Возврат души убирает нить.")
	TEST_ASSERT(!spirit_has_overlay_state(victim, "spirit_hollow_eyes"), "Глаза снова живые.")
	TEST_ASSERT_NULL(victim.get_filter("heretic_spirit_hollow"), "Краски вернулись.")

/// Призрак под оболом указывает живого рядом с собой: перевозчик чует направление 30 секунд, цель охоты - минуту; раз в минуту; защищённого от магии след не выдаёт; без обола указывать нельзя.
/datum/unit_test/heretic_spirit_ghost_point/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/turf/origin = get_turf(user)
	var/mob/living/carbon/human/corpse = spirit_corpse(get_step(user, EAST), with_mind = TRUE)
	var/mob/dead/observer/ghost = allocate(/mob/dead/observer, get_turf(corpse))
	ghost.mind = corpse.mind
	var/point_verb = /mob/dead/observer/proc/heretic_spirit_point
	TEST_ASSERT(spirit.place_obol(user, corpse), "Обол лёг: [spirit.grasp_failure_reason]")
	spirit.open_whisper(corpse, ghost)
	TEST_ASSERT(point_verb in ghost.verbs, "Призрак под оболом может указывать.")
	var/mob/living/carbon/human/stranger = spirit_ferry_victim(locate(origin.x + 3, origin.y, origin.z))
	var/list/choices = spirit.point_choices(ghost)
	var/listed = FALSE
	for(var/label in choices)
		TEST_ASSERT(choices[label] != user, "Перевозчика самому себе не указывают.")
		if(choices[label] == stranger)
			listed = TRUE
	TEST_ASSERT(listed, "Живой рядом с призраком есть в списке.")
	TEST_ASSERT(spirit.deliver_point(ghost, stranger), "Указание дошло: [spirit.point_failure]")
	var/datum/status_effect/heretic_lead/lead = user.has_status_effect(/datum/status_effect/heretic_lead)
	TEST_ASSERT_NOTNULL(lead, "Перевозчик чует указанного.")
	TEST_ASSERT(abs(lead.duration - world.time - HERETIC_SPIRIT_LEAD_TIME) < 1, "След держится 30 секунд.")
	TEST_ASSERT_EQUAL(lead.linked_alert?.icon_state, "spirit_lead_close", "Значок показывает близкого человека.")
	TEST_ASSERT_EQUAL(lead.linked_alert?.dir, EAST, "Значок смотрит в его сторону.")
	TEST_ASSERT(lead.linked_alert?.icon_state in icon_states(lead.linked_alert.icon), "Значок указания нарисован.")
	TEST_ASSERT(!spirit.deliver_point(ghost, stranger), "Сразу второй раз указать нельзя.")
	TEST_ASSERT(findtext(spirit.point_failure, "через"), "Отказ называет паузу: [spirit.point_failure]")
	heretic.set_hunt_target(stranger.mind)
	spirit.point_ready[corpse] = world.time
	TEST_ASSERT(spirit.deliver_point(ghost, stranger), "Цель охоты тоже указывается.")
	lead = user.has_status_effect(/datum/status_effect/heretic_lead)
	TEST_ASSERT(abs(lead.duration - world.time - HERETIC_SPIRIT_LEAD_HUNT_TIME) < 1, "Цель охоты перевозчик чует минуту.")
	user.remove_status_effect(/datum/status_effect/heretic_lead)
	var/datum/component/anti_magic/ward = stranger.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 5)
	spirit.point_ready[corpse] = world.time
	TEST_ASSERT(spirit.deliver_point(ghost, stranger), "Указание на защищённого тратит попытку.")
	TEST_ASSERT_NULL(user.has_status_effect(/datum/status_effect/heretic_lead), "Защита от магии прячет след.")
	TEST_ASSERT_EQUAL(ward.charges, 5, "Проверка защиты не тратит заряды.")
	qdel(ward)
	qdel(heretic_craft_on(corpse, "spirit_obol"))
	TEST_ASSERT(!(point_verb in ghost.verbs), "Снятый обол закрывает указания.")
	spirit.point_ready -= corpse
	TEST_ASSERT(!spirit.deliver_point(ghost, stranger), "Без обола указать нельзя.")

/// Заупокойный звон расходится одной бледной волной от перевозчика: вспыхивают только задетые враги, пустые клетки нет.
/datum/unit_test/heretic_spirit_toll_wave/Run()
	var/turf/start = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = allocate_heretic(start)
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_bell)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/turf/victim_turf = locate(start.x + 2, start.y, start.z)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, victim_turf)
	spirit.combat_resource = 3
	TEST_ASSERT(spirit.ring(user), "Звон звучит.")
	TEST_ASSERT(abs(victim.getBruteLoss() - 20) <= DAMAGE_PRECISION, "Урон звона прежний: 20 ушибов.")
	var/waves = 0
	for(var/obj/effect/temp_visual/heretic_vfx/shockwave/wave in start)
		waves++
	TEST_ASSERT_EQUAL(waves, 1, "От перевозчика идёт одна волна.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_spirit/burst) in victim_turf, "Задетый враг вспыхивает.")
	var/bursts = 0
	for(var/turf/tile in range(3, start))
		if(tile != victim_turf && (locate(/obj/effect/temp_visual/heretic_spirit/burst) in tile))
			bursts++
	TEST_ASSERT_EQUAL(bursts, 0, "Пустые клетки не вспыхивают.")

/// Бесплотный колышется туманом, пока длится Бесплотность; вернувшаяся плоть снимает это.
/datum/unit_test/heretic_spirit_incorporeal_haze/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(run_loc_floor_bottom_left)
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_incorporeal)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	TEST_ASSERT(spirit.become_incorporeal(user), "Еретик бесплотен.")
	TEST_ASSERT_NOTNULL(user.get_filter("heretic_spirit_phase"), "Бесплотный колышется.")
	var/datum/status_effect/heretic_spirit_incorporeal/effect = user.has_status_effect(/datum/status_effect/heretic_spirit_incorporeal)
	effect.end("проверка")
	TEST_ASSERT_NULL(user.get_filter("heretic_spirit_phase"), "Плоть вернулась.")

/// Урок Духа проходит пять шагов по настоящим действиям: душа отделена и притянута одной кнопкой, жатва, душа в руке, спасение, обол.
/datum/unit_test/heretic_spirit_lesson/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/turf/origin = get_turf(user)
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human, locate(origin.x + 2, origin.y, origin.z))
	var/datum/heretic_spirit_lesson/lesson = new(null, spirit, user, target)
	allocated += lesson
	TEST_ASSERT(heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_hold) && heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_reap), "Урок открывает Удержание и Жатву.")
	TEST_ASSERT(findtext(lesson.hint, "Притянуть"), "Первый шаг - кнопка души: [lesson.hint]")
	var/obj/effect/proc_holder/spell/pointed/heretic_spirit/hold/pull = spirit_pull_spell(heretic)
	pull.cast(list(target), user)
	TEST_ASSERT_EQUAL(lesson.stage, 2, "Отделённая и притянутая одной кнопкой душа открывает Жатву.")
	var/datum/status_effect/heretic_spirit/separated/soul = target.has_status_effect(/datum/status_effect/heretic_spirit/separated)
	TEST_ASSERT(soul?.arm(heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_reap), 25), "Жатва занесена.")
	soul.reap_at = world.time
	TEST_ASSERT(soul.finish_reap(), "Второй удар Жатвы.")
	TEST_ASSERT_EQUAL(lesson.stage, 3, "Жатва открывает захват.")
	TEST_ASSERT(spirit.seize_soul(user, target), "Душа в руке: [spirit.hold_block_reason(user, target)]")
	TEST_ASSERT_EQUAL(lesson.stage, 5, "Без полигона спасение пропускается, захват открывает обол.")
	var/datum/status_effect/heretic_spirit_hold/hold = target.has_status_effect(/datum/status_effect/heretic_spirit_hold)
	hold.release("проверка")
	TEST_ASSERT_EQUAL(lesson.stage, 5, "Возврат души не пропускает обол.")
	var/mob/living/carbon/human/corpse = spirit_corpse(get_step(user, NORTH))
	TEST_ASSERT(spirit.place_obol(user, corpse), "Обол лёг: [spirit.grasp_failure_reason]")
	TEST_ASSERT(lesson.finished(), "Урок пройден.")
	TEST_ASSERT_EQUAL(length(lesson.steps()), 5, "В уроке пять шагов.")

/// Метка Духа лежит поверх тела, а не под ним.
/datum/unit_test/heretic_spirit_mark_over_body/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spirit_mark)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/datum/status_effect/eldritch/spirit/mark = victim.apply_status_effect(/datum/status_effect/eldritch/spirit, spirit)
	TEST_ASSERT_NOTNULL(mark, "Метка Духа легла.")
	TEST_ASSERT(mark.marked_underlay.layer > MOB_LAYER, "Метка Духа рисуется поверх тела: слой [mark.marked_underlay.layer].")
	TEST_ASSERT(mark.effect_sprite in icon_states(mark.effect_sprite_icon), "Рисунок метки есть в листе.")

/// Душа в руке перевозчика видна в руке: у неё есть рисунок для обеих рук.
/datum/unit_test/heretic_spirit_soul_inhand/Run()
	var/datum/antagonist/heretic/heretic = spirit_hold_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/datum/status_effect/heretic_spirit_hold/hold = seize_spirit_soul(spirit, user, victim)
	TEST_ASSERT_NOTNULL(hold, "Душа в руке.")
	var/obj/item/heretic_spirit_soul/soul = hold.soul_item
	TEST_ASSERT(soul.item_state in icon_states(soul.lefthand_file), "Душа видна в левой руке.")
	TEST_ASSERT(soul.item_state in icon_states(soul.righthand_file), "Душа видна в правой руке.")
	hold.release("проверка")

/area/unit_test_spirit_kitchen
	name = "Spirit Kitchen Test Room"
	requires_power = FALSE

/area/unit_test_spirit_genetics
	name = "Spirit Genetics Test Room"
	requires_power = FALSE

/area/unit_test_spirit_bar
	name = "Spirit Bar Test Room"
	requires_power = FALSE

/// Дело Духа идёт без убийств людей: мёртвая мартышка, тело в морге и пол, где недавно умерли, засчитывают отдел; одно тело идёт в дело раз, а машины и остывший след - нет.
/datum/unit_test/heretic_spirit_deed_sources/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	var/mob/living/carbon/human/user = heretic.owner.current
	allocated += new /datum/heretic_test_station_level(user.z)
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	user.a_intent = INTENT_HELP
	var/turf/origin = get_turf(user)
	var/turf/kitchen = get_step(origin, EAST)
	heretic_test_area(kitchen, /area/unit_test_spirit_kitchen)
	var/mob/living/carbon/monkey/monkey = allocate(/mob/living/carbon/monkey, kitchen)
	monkey.death()
	TEST_ASSERT(spirit.on_mansus_grasp(monkey, user, TRUE), "Обол ложится на мёртвую мартышку: [spirit.grasp_failure_reason]")
	TEST_ASSERT_EQUAL(length(heretic.deed.counted_keys), 1, "Мёртвая мартышка засчитывает отдел.")
	COOLDOWN_RESET(heretic.deed, progress_cooldown)
	TEST_ASSERT(!spirit.on_mansus_grasp(kitchen, user, TRUE), "След смерти тела, уже принятого оболом, второй раз не идёт.")
	TEST_ASSERT(findtext(spirit.grasp_failure_reason, "уже принял"), "Отказ называет принятую смерть: [spirit.grasp_failure_reason]")
	var/turf/genetics = get_step(kitchen, EAST)
	heretic_test_area(genetics, /area/unit_test_spirit_genetics)
	var/mob/living/simple_animal/chicken/machine = allocate(/mob/living/simple_animal/chicken, genetics)
	machine.mob_biotypes = MOB_ROBOTIC
	machine.death()
	TEST_ASSERT(!spirit.on_mansus_grasp(machine, user, TRUE), "Машине обол не кладут.")
	TEST_ASSERT(!spirit.on_mansus_grasp(genetics, user, TRUE), "Смерть машины не оставляет холодного следа.")
	var/mob/living/simple_animal/chicken/tiny = allocate(/mob/living/simple_animal/chicken, genetics)
	tiny.mob_size = MOB_SIZE_TINY
	tiny.death()
	TEST_ASSERT(!spirit.on_mansus_grasp(tiny, user, TRUE), "Мелочи мельче кошки обол не кладут.")
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human, genetics)
	patient.death()
	var/turf/ward = locate(origin.x + 4, origin.y + 4, origin.z)
	patient.forceMove(ward)
	TEST_ASSERT(spirit.on_mansus_grasp(genetics, user, TRUE), "Пол, где недавно умерли, засчитывает отдел, хотя тело унесли: [spirit.grasp_failure_reason]")
	TEST_ASSERT_EQUAL(length(heretic.deed.counted_keys), 2, "Холодный след засчитал отдел.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/decal/cleanable/heretic_trace) in genetics, "След дела остаётся на том полу.")
	COOLDOWN_RESET(heretic.deed, progress_cooldown)
	TEST_ASSERT(!spirit.on_mansus_grasp(genetics, user, TRUE), "Прочитанный след исчезает.")
	TEST_ASSERT(spirit.on_mansus_grasp(patient, user, TRUE), "Обол на унесённое тело ложится: [spirit.grasp_failure_reason]")
	TEST_ASSERT_EQUAL(length(heretic.deed.counted_keys), 2, "Тело, чья смерть уже зачтена, дело не продвигает.")
	var/turf/bar = locate(origin.x, origin.y + 2, origin.z)
	heretic_test_area(bar, /area/unit_test_spirit_bar)
	var/obj/structure/bodycontainer/morgue/morgue = allocate(/obj/structure/bodycontainer/morgue, bar)
	var/mob/living/carbon/human/stored = spirit_corpse(bar)
	stored.forceMove(morgue)
	COOLDOWN_RESET(heretic.deed, progress_cooldown)
	TEST_ASSERT(spirit.on_mansus_grasp(morgue, user, TRUE), "Обол ложится на тело в закрытом морге: [spirit.grasp_failure_reason]")
	TEST_ASSERT_NOTNULL(heretic_craft_on(stored, "spirit_obol"), "Монеты легли на тело в морге.")
	TEST_ASSERT_EQUAL(length(heretic.deed.counted_keys), 3, "Тело в морге засчитывает отдел.")
	var/turf/cold = locate(origin.x + 3, origin.y + 3, origin.z)
	var/mob/living/carbon/human/old = spirit_corpse(cold)
	old.forceMove(ward)
	var/list/old_mark = spirit.death_marks[cold]
	TEST_ASSERT_NOTNULL(old_mark, "Смерть человека оставила холодный след.")
	old_mark["until"] = world.time
	COOLDOWN_RESET(heretic.deed, progress_cooldown)
	TEST_ASSERT(!spirit.on_mansus_grasp(cold, user, TRUE), "Остывший след не засчитывается.")
	TEST_ASSERT(findtext(spirit.grasp_failure_reason, "остыл"), "Отказ называет остывший след: [spirit.grasp_failure_reason]")

/// Взрыв Метки Духа крюком бросает душу за спину перевозчика: связь цела и натянута, душа считается притянутой, и её сразу можно взять в руку.
/datum/unit_test/heretic_spirit_mark_yank/Run()
	var/datum/antagonist/heretic/heretic = spirit_hold_heretic()
	heretic.gain_knowledge(/datum/eldritch_knowledge/spirit_mark)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/spirit_mark/mark_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spirit_mark)
	var/obj/item/melee/sickly_blade/spirit/hook = allocate(/obj/item/melee/sickly_blade/spirit)
	hook.force = 5
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	TEST_ASSERT(mark_knowledge.on_mansus_grasp(victim, user, TRUE), "Метка поставлена.")
	TEST_ASSERT_NULL(victim.has_status_effect(/datum/status_effect/heretic_spirit/separated), "Сама метка душу не отделяет.")
	user.a_intent = INTENT_HARM
	hook.attack(victim, user)
	TEST_ASSERT_NULL(victim.has_status_effect(/datum/status_effect/eldritch/spirit), "Крюк взорвал метку.")
	var/datum/status_effect/heretic_spirit/separated/soul = victim.has_status_effect(/datum/status_effect/heretic_spirit/separated)
	TEST_ASSERT_NOTNULL(soul, "Взрыв метки отделил душу.")
	TEST_ASSERT_EQUAL(get_turf(soul.anchor), get_step(user, WEST), "Душа упала за спину перевозчика.")
	TEST_ASSERT(soul.shifted, "Вырванная душа считается притянутой.")
	TEST_ASSERT(soul.validate_link(), "Связь с телом цела.")
	TEST_ASSERT_NULL(spirit.hold_block_reason(user, soul.anchor), "Душу сразу можно взять в руку: [spirit.hold_block_reason(user, soul.anchor)]")

/// Кошель утонувших: связь разумного врага, истощённая до дна, роняет обол один раз; без Кошеля и у тела без разума платы нет.
/datum/unit_test/heretic_spirit_purse_toll/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(run_loc_floor_bottom_left)
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/carbon/human/victim = spirit_ferry_victim(get_step(origin, EAST))
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(victim, spirit)
	victim.forceMove(locate(origin.x + 3, origin.y, origin.z))
	spirit.combat_resource = 0
	soul.drained = soul.drain_limit - 1
	soul.tick()
	TEST_ASSERT_EQUAL(soul.drained, soul.drain_limit, "Связь истощена до дна.")
	TEST_ASSERT_EQUAL(spirit.combat_resource, 0, "Без Кошеля истощённая связь не платит.")
	qdel(soul)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spirit_relic)
	soul = spirit.separate(victim, spirit)
	TEST_ASSERT_NOTNULL(soul, "Новая связь.")
	victim.forceMove(locate(origin.x + 3, origin.y + 2, origin.z))
	soul.drained = soul.drain_limit - 1
	soul.tick()
	TEST_ASSERT_EQUAL(spirit.combat_resource, 1, "Кошель берёт обол с истощённой до дна связи.")
	soul.tick()
	TEST_ASSERT_EQUAL(spirit.combat_resource, 1, "С одной связи Кошель берёт один обол.")
	var/mob/living/carbon/human/mindless = spirit_ferry_victim(get_step(origin, NORTH), with_mind = FALSE)
	var/datum/status_effect/heretic_spirit/separated/empty = spirit.separate(mindless, spirit)
	mindless.forceMove(locate(origin.x, origin.y + 2, origin.z))
	empty.drained = empty.drain_limit - 1
	empty.tick()
	TEST_ASSERT_EQUAL(spirit.combat_resource, 1, "Тело без разума Кошелю не платит.")

/// Кнопка души зовётся «Притянуть душу», пока захват не изучен; «Удержать душу» меняет имя и описание на панели, утрата знания возвращает прежние.
/datum/unit_test/heretic_spirit_pull_rename/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(get_step(run_loc_floor_bottom_left, NORTHEAST))
	heretic.selected_path = PATH_SPIRIT
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_spirit)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spirit_grasp)
	var/obj/effect/proc_holder/spell/pointed/heretic_spirit/hold/pull = spirit_pull_spell(heretic)
	var/hold_fragment = "[HERETIC_SPIRIT_HOLD_DURATION / (1 SECONDS)] секунд"
	TEST_ASSERT_EQUAL(pull.name, "Притянуть душу", "До захвата кнопка только тянет.")
	TEST_ASSERT(!findtext(pull.desc, hold_fragment), "До захвата описание не обещает пустое тело.")
	TEST_ASSERT(findtext(pull.desc, "Удержать душу"), "Описание называет знание, которое добавит захват.")
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_hold)
	TEST_ASSERT_EQUAL(pull.name, "Притянуть или взять душу", "После захвата кнопка зовётся по-новому.")
	TEST_ASSERT(findtext(pull.desc, hold_fragment), "Описание кнопки называет срок пустого тела.")
	TEST_ASSERT_EQUAL(pull.action?.name, pull.name, "Подпись на панели обновилась.")
	TEST_ASSERT_EQUAL(pull.action?.desc, pull.desc, "Подсказка на панели обновилась.")
	var/datum/eldritch_knowledge/spell/spirit_hold/hold_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_hold)
	hold_knowledge.on_lose(heretic.owner.current)
	heretic.researched_knowledge -= hold_knowledge.type
	qdel(hold_knowledge)
	TEST_ASSERT_EQUAL(pull.name, "Притянуть душу", "Утрата захвата возвращает прежнее имя.")
	TEST_ASSERT_EQUAL(pull.action?.name, pull.name, "Подпись на панели вернулась.")

/// Вознесение Духа ставит под героем Причал: пока он горит, оболы идут быстро, а призраки проявляются на стороне экипажа или перевозчика; жезл и призраки у берега ломают его быстрее, разбитый Причал гасит плату и не встаёт снова.
/datum/unit_test/heretic_spirit_mooring/Run()
	var/turf/center = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = ascend_spirit_ferryman(center)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/final_eldritch/spirit_final/finale = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/spirit_final)
	var/obj/structure/heretic_spirit_mooring/mooring = spirit.mooring
	TEST_ASSERT_NOTNULL(mooring, "Вознесение ставит Причал.")
	TEST_ASSERT_EQUAL(get_turf(mooring), center, "Причал встаёт там, где герой вознёсся.")
	TEST_ASSERT(spirit.moored(), "Причал горит.")
	TEST_ASSERT_EQUAL(mooring.max_integrity, HERETIC_SPIRIT_MOORING_INTEGRITY, "Прочность Причала из правил.")
	var/mob/dead/observer/shore = allocate(/mob/dead/observer, get_step(center, NORTH))
	var/mob/dead/observer/ferry = allocate(/mob/dead/observer, run_loc_floor_bottom_left)
	TEST_ASSERT(mooring.manifest(shore, HERETIC_SPIRIT_GHOST_SHORE), "Призрак проявляется на стороне экипажа.")
	TEST_ASSERT_EQUAL(shore.invisibility, 0, "Проявившийся призрак виден живым.")
	TEST_ASSERT_EQUAL(shore.mouse_opacity, MOUSE_OPACITY_TRANSPARENT, "Силуэт не перехватывает клики живых.")
	TEST_ASSERT(mooring.manifest(ferry, HERETIC_SPIRIT_GHOST_FERRY), "Призрак проявляется на стороне перевозчика.")
	TEST_ASSERT(/mob/dead/observer/proc/heretic_spirit_point in ferry.verbs, "Слуга перевозчика может указывать живых.")
	TEST_ASSERT(!(/mob/dead/observer/proc/heretic_spirit_point in shore.verbs), "Призрак у берега перевозчику не служит.")
	TEST_ASSERT_NOTNULL(ferry.alerts["heretic_spirit_obol"], "У слуги перевозчика есть значок.")
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, EAST))
	TEST_ASSERT(spirit.deliver_point(ferry, crew), "Слуга указывает живого без обола: [spirit.point_failure]")
	TEST_ASSERT_NOTNULL(user.has_status_effect(/datum/status_effect/heretic_lead), "Перевозчик чует указанного.")
	TEST_ASSERT(!spirit.deliver_point(shore, crew), "Призрак у берега перевозчику не указывает.")
	TEST_ASSERT(spirit.deliver_whisper(ferry, "Повар в баре"), "Слуга шепчет перевозчику: [spirit.whisper_failure]")
	TEST_ASSERT(abs(mooring.hand_multiplier() - (1 + HERETIC_SPIRIT_MOORING_HAND_BONUS)) < 0.01, "Призрак у берега помогает экипажу ломать фонарь.")
	var/obj/item/nullrod/rod = allocate(/obj/item/nullrod)
	var/mob/living/carbon/human/chaplain = allocate(/mob/living/carbon/human, get_step(center, SOUTH))
	var/before = mooring.obj_integrity
	mooring.attackby(rod, chaplain)
	var/expected = max(rod.force, 10) * HERETIC_SPIRIT_MOORING_NULLROD_MULT * (1 + HERETIC_SPIRIT_MOORING_HAND_BONUS)
	TEST_ASSERT(abs(before - mooring.obj_integrity - expected) < 0.5, "Жезл бьёт втрое, призрак у берега добавляет: [before - mooring.obj_integrity] из [expected].")
	mooring.take_damage(mooring.max_integrity * 2, BRUTE, MELEE)
	TEST_ASSERT(QDELETED(mooring), "Разбитый Причал исчезает.")
	TEST_ASSERT(spirit.mooring_broken, "Причал помечен разбитым.")
	TEST_ASSERT(!spirit.moored(), "Без Причала плата погасла.")
	TEST_ASSERT_EQUAL(shore.invisibility, GLOB.observer_default_invisibility, "Призрак снова незрим.")
	TEST_ASSERT(!(/mob/dead/observer/proc/heretic_spirit_point in ferry.verbs), "Слуга больше не служит.")
	TEST_ASSERT_NULL(ferry.alerts["heretic_spirit_obol"], "Значок слуги снят.")
	spirit.combat_resource = 0
	spirit_ferry_victim(get_step(center, EAST)).death()
	TEST_ASSERT_EQUAL(spirit.combat_resource, 0, "Без Причала смерть рядом не платит.")
	spirit.combat_resource = 3
	COOLDOWN_RESET(spirit, spirit_recovery)
	spirit.on_life(user)
	TEST_ASSERT_EQUAL(spirit.combat_resource, 3, "Без Причала оболы сверх двух сами не идут.")
	finale.on_body_lose(user)
	finale.on_body_gain(user)
	TEST_ASSERT_NULL(spirit.mooring, "Разбитый Причал не встаёт снова.")

/// Смерть перевозчика гасит целый Причал вместе с проявившимися призраками, а оживление ставит его снова под героем.
/datum/unit_test/heretic_spirit_mooring_lifecycle/Run()
	var/datum/antagonist/heretic/heretic = ascend_spirit_ferryman(run_loc_floor_bottom_left)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/final_eldritch/spirit_final/finale = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/spirit_final)
	var/obj/structure/heretic_spirit_mooring/first = spirit.mooring
	TEST_ASSERT_NOTNULL(first, "Причал стоит.")
	var/mob/dead/observer/ghost = allocate(/mob/dead/observer, get_step(user, NORTH))
	first.manifest(ghost, HERETIC_SPIRIT_GHOST_SHORE)
	finale.on_body_lose(user)
	TEST_ASSERT(QDELETED(first), "Без вознёсшегося тела Причал гаснет.")
	TEST_ASSERT(!spirit.mooring_broken, "Погасший Причал не считается разбитым.")
	TEST_ASSERT_EQUAL(ghost.invisibility, GLOB.observer_default_invisibility, "Призраки снова незримы.")
	var/turf/elsewhere = locate(user.x + 3, user.y + 3, user.z)
	user.forceMove(elsewhere)
	finale.on_body_gain(user)
	TEST_ASSERT_NOTNULL(spirit.mooring, "Оживший перевозчик ставит Причал снова.")
	TEST_ASSERT_EQUAL(get_turf(spirit.mooring), elsewhere, "Новый Причал встаёт под героем.")

/// Проявившегося видно только у фонаря; слуг не больше четырёх, недавно умерший слугой не станет; «Ваш Причал» видит только хозяин; Причал полигона не зовёт призраков раунда.
/datum/unit_test/heretic_spirit_mooring_rules/Run()
	var/turf/center = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = ascend_spirit_ferryman(center)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/obj/structure/heretic_spirit_mooring/mooring = spirit.mooring
	TEST_ASSERT_NOTNULL(mooring, "Причал стоит.")
	TEST_ASSERT(mooring in GLOB.heretic_spirit_moorings, "Причал раунда зовёт призраков.")
	var/mob/dead/observer/ghost = allocate(/mob/dead/observer, get_step(center, NORTH))
	TEST_ASSERT(mooring.manifest(ghost, HERETIC_SPIRIT_GHOST_SHORE), "Призрак проявился.")
	TEST_ASSERT_EQUAL(ghost.invisibility, 0, "У фонаря призрак виден живым.")
	ghost.forceMove(locate(center.x > 40 ? center.x - 30 : center.x + 30, center.y, center.z))
	TEST_ASSERT_EQUAL(ghost.invisibility, GLOB.observer_default_invisibility, "Вдали от фонаря призрак снова незрим.")
	ghost.forceMove(get_step(center, NORTH))
	TEST_ASSERT_EQUAL(ghost.invisibility, 0, "Вернувшись к фонарю, призрак снова виден.")
	var/mob/living/carbon/human/fresh = spirit_corpse(get_step(center, SOUTH), with_mind = TRUE)
	var/mob/dead/observer/avenger = allocate(/mob/dead/observer, get_step(center, EAST))
	avenger.mind = fresh.mind
	TEST_ASSERT(!mooring.manifest(avenger, HERETIC_SPIRIT_GHOST_FERRY), "Только что умерший не служит перевозчику.")
	TEST_ASSERT(mooring.manifest(avenger, HERETIC_SPIRIT_GHOST_SHORE), "У берега недавно умерший стоять может.")
	var/servants = 0
	var/list/players = list()
	for(var/index in 1 to 5)
		var/mob/dead/observer/servant = allocate(/mob/dead/observer, get_step(center, WEST))
		servant.mind = allocate_mind()
		servant.mind.key = "spiritservanttest[index]"
		var/datum/client_interface/spirit_player/player = new
		player.mob = servant
		players[ckey(servant.mind.key)] = player
		GLOB.directory[ckey(servant.mind.key)] = player
		if(mooring.manifest(servant, HERETIC_SPIRIT_GHOST_FERRY))
			servants++
	for(var/player_key in players)
		GLOB.directory -= player_key
	TEST_ASSERT_EQUAL(servants, 4, "Слуг у перевозчика не больше четырёх.")
	TEST_ASSERT_EQUAL(servants, HERETIC_SPIRIT_FERRY_SERVANT_LIMIT, "Предел слуг взят из правил.")
	var/datum/eldritch_knowledge/final_eldritch/spirit_final/finale = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/spirit_final)
	TEST_ASSERT(findtext(jointext(finale.details, " "), "До [HERETIC_SPIRIT_FERRY_SERVANT_LIMIT] призраков, умерших больше [HERETIC_SPIRIT_FERRY_GRACE / (1 MINUTES)] минут"), "Кодекс называет предел слуг и паузу после смерти из правил.")
	var/datum/antagonist/heretic/rival = allocate_heretic(get_step(center, SOUTHWEST))
	TEST_ASSERT(!findtext(jointext(mooring.examine(rival.owner.current), " "), "Ваш Причал"), "Чужому еретику Причал не «ваш».")
	TEST_ASSERT(findtext(jointext(mooring.examine(user), " "), "Ваш Причал"), "Хозяин узнаёт свой Причал.")
	spirit.unmoor()
	heretic.simulated = TRUE
	var/obj/structure/heretic_spirit_mooring/training = spirit.moor(user, FALSE)
	TEST_ASSERT_NOTNULL(training, "Причал полигона стоит.")
	TEST_ASSERT(!(training in GLOB.heretic_spirit_moorings), "Причал полигона не зовёт призраков раунда.")
	TEST_ASSERT_NULL(training.offer_timer, "Причал полигона не рассылает приглашений.")

/// Холодный след виден перевозчику, Хватка мимо него подсказывает, что след рядом; смерть вне станции следа не оставляет, а обол там дело не продвигает.
/datum/unit_test/heretic_spirit_death_mark_hint/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	user.a_intent = INTENT_HELP
	var/turf/origin = get_turf(user)
	var/turf/far = locate(origin.x + 3, origin.y + 3, origin.z)
	var/mob/living/carbon/human/outsider = spirit_corpse(far, with_mind = TRUE)
	TEST_ASSERT_NULL(spirit.death_marks[far], "Смерть вне станции следа не оставляет.")
	TEST_ASSERT(spirit.place_obol(user, outsider), "Обол ложится и вне станции: [spirit.grasp_failure_reason]")
	TEST_ASSERT_EQUAL(heretic.deed.progress, 0, "Вне станции обол дело не продвигает.")
	allocated += new /datum/heretic_test_station_level(origin.z)
	var/turf/cold = locate(origin.x + 3, origin.y, origin.z)
	heretic_test_area(cold, /area/unit_test_spirit_kitchen)
	spirit_corpse(cold, with_mind = TRUE)
	var/list/mark = spirit.death_marks[cold]
	TEST_ASSERT_NOTNULL(mark, "Смерть на станции оставила след.")
	var/image/trail = mark ? mark["image"] : null
	TEST_ASSERT(istype(trail) && trail.loc == cold, "У следа есть картинка для перевозчика.")
	var/turf/beside = get_step(cold, WEST)
	TEST_ASSERT(!spirit.on_mansus_grasp(beside, user, TRUE), "Хватка мимо следа его не читает.")
	TEST_ASSERT(findtext(spirit.grasp_failure_reason, "рядом"), "Отказ подсказывает, что след рядом: [spirit.grasp_failure_reason]")
	TEST_ASSERT(spirit.on_mansus_grasp(cold, user, TRUE), "Хватка по следу его читает: [spirit.grasp_failure_reason]")
	TEST_ASSERT_NULL(spirit.death_marks[cold], "Прочитанный след убран.")

/// Смерть на полигоне не оставляет следов настоящему перевозчику, а учебный видит следы только полигона.
/datum/unit_test/heretic_spirit_death_mark_training_side/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/turf/origin = get_turf(user)
	allocated += new /datum/heretic_test_station_level(origin.z)
	var/turf/kitchen = locate(origin.x + 3, origin.y, origin.z)
	heretic_test_area(kitchen, /area/unit_test_spirit_kitchen)
	var/turf/arena = locate(origin.x + 3, origin.y + 3, origin.z)
	heretic_test_area(arena, /area/antag_training)
	spirit_corpse(arena, with_mind = TRUE)
	TEST_ASSERT_NULL(spirit.death_marks[arena], "Смерть на полигоне не оставляет следа настоящему перевозчику.")
	var/mob/living/carbon/human/outsider = spirit_corpse(get_step(arena, WEST), with_mind = TRUE)
	heretic_test_area(get_turf(outsider), /area/antag_training)
	TEST_ASSERT(spirit.place_obol(user, outsider), "Обол ложится и на полигоне: [spirit.grasp_failure_reason]")
	TEST_ASSERT_EQUAL(heretic.deed.progress, 0, "Тело на полигоне не продвигает дело настоящего перевозчика.")
	heretic.simulated = TRUE
	spirit_corpse(kitchen, with_mind = TRUE)
	TEST_ASSERT_NULL(spirit.death_marks[kitchen], "Учебный перевозчик не получает следов станции.")
	var/turf/second_arena = locate(origin.x + 2, origin.y + 3, origin.z)
	heretic_test_area(second_arena, /area/antag_training)
	spirit_corpse(second_arena, with_mind = TRUE)
	TEST_ASSERT_NOTNULL(spirit.death_marks[second_arena], "Учебный перевозчик видит след смерти на полигоне.")

/// Заглушка игрока: экран с картинками и моб, в котором он сидит.
/datum/client_interface/spirit_player
	var/list/images = list()
	var/mob/mob

/// Следы смерти снимаются с экрана игрока, который вышел из тела, и при их уборке после ухода.
/datum/unit_test/heretic_spirit_death_mark_logout/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/turf/origin = get_turf(user)
	allocated += new /datum/heretic_test_station_level(origin.z)
	var/turf/cold = locate(origin.x + 3, origin.y, origin.z)
	heretic_test_area(cold, /area/unit_test_spirit_kitchen)
	spirit_corpse(cold, with_mind = TRUE)
	var/list/mark = spirit.death_marks[cold]
	TEST_ASSERT_NOTNULL(mark, "Смерть на станции оставила след.")
	var/image/trail = mark["image"]
	var/viewer_key = "spiritmarkviewertest"
	var/datum/client_interface/spirit_player/viewer = new
	viewer.images += trail
	GLOB.directory[viewer_key] = viewer
	spirit.marks_viewer_ckey = viewer_key
	SEND_SIGNAL(user, COMSIG_MOB_CLIENT_LOGOUT, viewer)
	var/hidden_on_logout = !(trail in viewer.images)
	viewer.images += trail
	spirit.marks_viewer_ckey = viewer_key
	spirit.drop_death_mark(cold)
	var/hidden_on_drop = !(trail in viewer.images)
	GLOB.directory -= viewer_key
	TEST_ASSERT(hidden_on_logout, "Вышедший из тела игрок больше не видит следов.")
	TEST_ASSERT(hidden_on_drop, "Убранный след снимается с экрана игрока, даже если он уже не в теле.")

/// Слуги без игрока не занимают места у перевозчика; умерший недавно не служит, даже если тела уже нет.
/datum/unit_test/heretic_spirit_ferry_servants_present/Run()
	var/turf/center = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = ascend_spirit_ferryman(center)
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/obj/structure/heretic_spirit_mooring/mooring = spirit.mooring
	TEST_ASSERT_NOTNULL(mooring, "Причал стоит.")
	for(var/index in 1 to HERETIC_SPIRIT_FERRY_SERVANT_LIMIT)
		var/mob/dead/observer/absent = allocate(/mob/dead/observer, get_step(center, WEST))
		TEST_ASSERT(mooring.manifest(absent, HERETIC_SPIRIT_GHOST_FERRY), "Призрак встаёт слугой: [mooring.manifest_failure]")
	var/mob/dead/observer/newcomer = allocate(/mob/dead/observer, get_step(center, WEST))
	newcomer.mind = allocate_mind()
	TEST_ASSERT(mooring.manifest(newcomer, HERETIC_SPIRIT_GHOST_FERRY), "Ушедшие из игры слуги места не занимают: [mooring.manifest_failure]")
	var/mob/living/carbon/human/gibbed = allocate(/mob/living/carbon/human, get_step(center, SOUTH))
	gibbed.mind = allocate_mind()
	gibbed.mind.current = gibbed
	gibbed.mind.key = "spiritferrygracetest"
	gibbed.death()
	gibbed.mind.current = null
	var/mob/dead/observer/avenger = allocate(/mob/dead/observer, get_step(center, EAST))
	avenger.mind = gibbed.mind
	TEST_ASSERT(!mooring.manifest(avenger, HERETIC_SPIRIT_GHOST_FERRY), "Только что умерший без тела не служит перевозчику.")
	TEST_ASSERT(findtext(mooring.manifest_failure, "умерли"), "Отказ называет паузу после смерти: [mooring.manifest_failure]")
	avenger.mind = null

/// Пока перевозчик тянет душу, от него к ней натянута своя леска; рывок её убирает, а не рисует Переправу.
/datum/unit_test/heretic_spirit_pull_line/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spirit_grasp)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/turf/origin = get_turf(user)
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human, locate(origin.x + 3, origin.y, origin.z))
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(target, spirit)
	TEST_ASSERT_NOTNULL(soul, "Душа отделена.")
	INVOKE_ASYNC(spirit, TYPE_PROC_REF(/datum/eldritch_knowledge/base_spirit, shift_soul), user, soul.anchor)
	TEST_ASSERT_NOTNULL(soul.pull_line, "Перевозчик натянул леску к душе.")
	TEST_ASSERT_EQUAL(soul.pull_line.icon_state, "spirit_pull_line", "Леска рисуется своим стейтом.")
	TEST_ASSERT("spirit_pull_line" in icon_states('modular_bluemoon/icons/obj/heretic_spirit_effects.dmi'), "Рисунок лески есть в листе.")
	TEST_ASSERT_NULL(locate(/obj/effect/temp_visual/heretic_spirit/step) in range(HERETIC_SPIRIT_HOLD_REACH + 2, user), "Рывок души не рисует Переправу.")
	TEST_ASSERT(wait_for_var(soul, NAMEOF(soul, shifted), TRUE, 3 SECONDS), "Душа притянута: [spirit.shift_failure]")
	TEST_ASSERT_NULL(soul.pull_line, "После рывка леска убрана.")

/datum/unit_test/proc/allocate_spirit_subpath(id)
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_SPIRIT)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/spirit_step)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spirit_relic)
	if(id)
		var/failure = heretic.choose_subpath(heretic.owner.current, id)
		if(failure)
			TEST_FAIL("Вариант [id] не выбран: [failure]")
	return heretic

/// Фонарь: сбор с 5 клеток лечит 20, Маяк в «Разоружить» тянет душу к себе, прочь от тела; жезл гасит Маяк; без варианта всё прежнее.
/datum/unit_test/heretic_spirit_subpath_lantern/Run()
	var/datum/antagonist/heretic/plain_heretic = allocate_spirit_subpath(null)
	var/datum/eldritch_knowledge/base_spirit/plain = plain_heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	TEST_ASSERT_EQUAL(plain.lantern_reach(), HERETIC_SPIRIT_LANTERN_REACH, "Без варианта фонарь достаёт как прежде.")
	TEST_ASSERT(plain.lantern_heal() < HERETIC_SPIRIT_LANTERN_SUB_HEAL, "Без варианта фонарь лечит как прежде.")
	var/datum/antagonist/heretic/heretic = allocate_spirit_subpath(HERETIC_SUBPATH_SPIRIT_LANTERN)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/obj/item/heretic_path_relic/spirit/relic = allocate(/obj/item/heretic_path_relic/spirit)
	relic.creator = WEAKREF(user.mind)
	relic.knowledge_ref = WEAKREF(heretic.get_knowledge(/datum/eldritch_knowledge/spirit_relic))
	user.put_in_hands(relic)
	var/turf/origin = get_turf(user)
	user.adjustBruteLoss(30)
	var/mob/living/carbon/human/near = spirit_ferry_victim(locate(origin.x + 2, origin.y, origin.z))
	var/datum/status_effect/heretic_spirit/separated/soul = spirit.separate(near, spirit)
	TEST_ASSERT(relic.beckon(user), "Фонарь подтягивает и собирает душу.")
	TEST_ASSERT(QDELETED(soul), "Соседняя душа собрана.")
	TEST_ASSERT(abs(user.getBruteLoss() - (30 - HERETIC_SPIRIT_LANTERN_SUB_HEAL)) <= DAMAGE_PRECISION, "Сбор фонарём Фонаря лечит 20: [user.getBruteLoss()]")
	COOLDOWN_RESET(relic, relic_cooldown)
	var/mob/living/carbon/human/far = spirit_ferry_victim(locate(origin.x + HERETIC_SPIRIT_LANTERN_SUB_REACH, origin.y, origin.z))
	soul = spirit.separate(far, spirit)
	TEST_ASSERT(relic.beckon(user), "Фонарь Фонаря достаёт душу в 5 клетках.")
	TEST_ASSERT_EQUAL(get_dist(soul.anchor, user), HERETIC_SPIRIT_LANTERN_SUB_REACH - 1, "Дальняя душа шагнула ближе.")
	QDEL_NULL(soul)
	COOLDOWN_RESET(relic, relic_cooldown)
	user.a_intent = INTENT_DISARM
	TEST_ASSERT(relic.attack_self(user), "Фонарь в «Разоружить» ставит Маяк.")
	var/obj/structure/heretic_spirit_beacon/beacon = spirit.beacon
	TEST_ASSERT(beacon && beacon.loc == origin, "Маяк стоит под ногами перевозчика.")
	TEST_ASSERT(!QDELETED(relic) && user.is_holding(relic), "Фонарь остаётся в руке.")
	var/mob/living/carbon/human/victim = spirit_ferry_victim(locate(origin.x + 4, origin.y, origin.z))
	soul = spirit.separate(victim, spirit)
	var/before = get_dist(soul.anchor, beacon)
	TEST_ASSERT_EQUAL(beacon.pull_souls(), 1, "Маяк тянет одну душу.")
	TEST_ASSERT(!soul.shifted && soul.beckoned, "Маяк не отнимает «Притянуть душу».")
	TEST_ASSERT_EQUAL(get_dist(soul.anchor, beacon), before - 1, "Душа шагнула к Маяку.")
	TEST_ASSERT(get_dist(soul.anchor, victim) > 0 && !QDELETED(soul), "Душа отходит от тела, связь цела.")
	var/obj/item/nullrod/rod = allocate(/obj/item/nullrod)
	var/mob/living/carbon/human/priest = allocate(/mob/living/carbon/human, locate(origin.x, origin.y + 1, origin.z))
	beacon.attackby(rod, priest)
	TEST_ASSERT(QDELETED(beacon) && !spirit.beacon, "Нулевой жезл гасит Маяк.")
	plain_heretic.owner.current.put_in_hands(relic)
	TEST_ASSERT(!relic.place_beacon(plain_heretic.owner.current), "Без Фонаря Маяка нет.")

/// Весло: Переправа с пленником на 4 клетки, два заряда подряд, секунду после неё пули проходят насквозь, а удары - нет.
/datum/unit_test/heretic_spirit_subpath_oar/Run()
	var/datum/antagonist/heretic/heretic = allocate_spirit_subpath(HERETIC_SUBPATH_SPIRIT_OAR)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	var/datum/eldritch_knowledge/spell/spirit_step/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/spirit_step)
	var/obj/effect/proc_holder/spell/pointed/heretic_spirit/step/spell = knowledge.granted_spell
	spirit.combat_resource = spirit.combat_resource_max
	user.forceMove(locate(run_loc_floor_bottom_left.x + 1, run_loc_floor_bottom_left.y + 1, run_loc_floor_bottom_left.z))
	var/turf/origin = get_turf(user)
	var/turf/far = locate(origin.x + HERETIC_SPIRIT_OAR_STEP_RANGE, origin.y, origin.z)
	TEST_ASSERT_EQUAL(spirit.crossing_destination(user, far), locate(origin.x + HERETIC_SPIRIT_OAR_STEP_RANGE - 1, origin.y, origin.z), "Без пленника Переправа Весла прежней длины.")
	var/mob/living/carbon/human/captive = allocate(/mob/living/carbon/human, get_step(origin, WEST))
	captive.Paralyze(30 SECONDS)
	user.start_pulling(captive)
	TEST_ASSERT_EQUAL(spirit.crossing_destination(user, far), far, "С пленником Переправа Весла идёт на 4 клетки.")
	spell.charge_counter = 0
	spell.cast(list(far), user)
	TEST_ASSERT_EQUAL(get_turf(user), far, "Перевозчик переправился с пленником.")
	TEST_ASSERT_EQUAL(get_dist(captive, user), 1, "Пленник рядом.")
	TEST_ASSERT_EQUAL(spell.charge_counter, spell.charge_max, "Второй заряд Весла: кнопка сразу готова.")
	TEST_ASSERT(abs(spirit.oar_spare_at - world.time - HERETIC_SPIRIT_OAR_CHARGE) < 1, "Второй заряд вернётся через 12 секунд.")
	TEST_ASSERT_NOTNULL(user.has_status_effect(/datum/status_effect/heretic_spirit_shoal), "После Переправы - Отмель.")
	var/mob/living/carbon/human/shooter = allocate(/mob/living/carbon/human, locate(far.x - 3, far.y + 1, far.z))
	var/obj/item/projectile/bullet/bullet = blade_test_shot(shooter, user)
	bullet.damage = 20
	TEST_ASSERT_EQUAL(user.bullet_act(bullet, BODY_ZONE_CHEST), BULLET_ACT_FORCE_PIERCE, "На Отмели пуля проходит насквозь.")
	TEST_ASSERT_EQUAL(user.getBruteLoss(), 0, "Пуля не ранит.")
	var/obj/item/storage/toolbox/toolbox = allocate(/obj/item/storage/toolbox)
	shooter.forceMove(get_step(user, NORTH))
	shooter.put_in_hands(toolbox)
	shooter.a_intent = INTENT_HARM
	toolbox.melee_attack_chain(shooter, user)
	TEST_ASSERT(user.getBruteLoss() > 0, "Удар на Отмели проходит.")
	user.stop_pulling()
	spell.charge_counter = 0
	var/turf/back = locate(origin.x + 1, origin.y, origin.z)
	spell.cast(list(back), user)
	TEST_ASSERT_EQUAL(get_turf(user), back, "Вторая Переправа подряд.")
	TEST_ASSERT_EQUAL(spell.charge_counter, 0, "После двух Переправ кнопка уходит на перезарядку.")
	TEST_ASSERT(!spell.can_cast(user, FALSE, TRUE), "Третьей Переправы сразу нет.")
	var/datum/status_effect/heretic_spirit_shoal/shoal = user.has_status_effect(/datum/status_effect/heretic_spirit_shoal)
	TEST_ASSERT(wait_for_qdeleted(shoal, HERETIC_SPIRIT_SHOAL_TIME + 1 SECONDS), "Отмель держится секунду.")
	var/datum/antagonist/heretic/plain_heretic = allocate_spirit_subpath(null)
	var/datum/eldritch_knowledge/base_spirit/plain = plain_heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	TEST_ASSERT(!plain.use_oar_spare(), "Без Весла второго заряда нет.")
	TEST_ASSERT_EQUAL(plain.passenger_step_range(), HERETIC_SPIRIT_OAR_STEP_RANGE - 1, "Без Весла пленник едет на 3 клетки.")

/// Монета: пять оболов, призраки чаще, след смерти 15 минут; обол и след ведут к тому, кто ранил последним, - ножом или пулей, по записи обола, не к новому телу игрока, не к союзнику и не по ране старше 5 минут; след охоты цел.
/datum/unit_test/heretic_spirit_subpath_coin/Run()
	var/datum/antagonist/heretic/plain_heretic = allocate_spirit_subpath(null)
	var/datum/eldritch_knowledge/base_spirit/plain = plain_heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	TEST_ASSERT_EQUAL(plain.obol_limit(), HERETIC_SPIRIT_OBOL_LIMIT, "Без варианта оболов прежнее число.")
	TEST_ASSERT_EQUAL(plain.point_cooldown(), HERETIC_SPIRIT_POINT_COOLDOWN, "Без варианта призраки указывают как прежде.")
	var/datum/antagonist/heretic/heretic = allocate_spirit_subpath(HERETIC_SUBPATH_SPIRIT_COIN)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_spirit/spirit = heretic.get_knowledge(/datum/eldritch_knowledge/base_spirit)
	TEST_ASSERT_EQUAL(spirit.point_cooldown(), HERETIC_SPIRIT_COIN_POINT_COOLDOWN, "Призраки Монеты указывают раз в 30 секунд.")
	TEST_ASSERT_EQUAL(spirit.death_mark_time(), HERETIC_SPIRIT_COIN_DEATH_MARK_TIME, "След смерти Монеты держится 15 минут.")
	var/turf/origin = get_turf(user)
	var/mob/living/carbon/human/killer = spirit_ferry_victim(locate(origin.x + 4, origin.y + 3, origin.z))
	killer.ckey = "unit_test_spirit_coin_killer"
	user.a_intent = INTENT_HELP
	var/list/corpses = list()
	for(var/index in 1 to HERETIC_SPIRIT_COIN_OBOL_LIMIT)
		corpses += spirit_corpse(get_step(user, EAST))
	for(var/index in 1 to HERETIC_SPIRIT_COIN_OBOL_LIMIT)
		TEST_ASSERT(spirit.on_mansus_grasp(corpses[index], user, TRUE), "Обол [index] лёг.")
	TEST_ASSERT_EQUAL(length(spirit.obols), HERETIC_SPIRIT_COIN_OBOL_LIMIT, "Держатся пять оболов.")
	TEST_ASSERT(corpses[1] in spirit.obols, "Пятый обол не вытесняет первый.")
	TEST_ASSERT_NULL(user.has_status_effect(/datum/status_effect/heretic_lead/coin), "Без раны следа нет.")
	var/mob/living/carbon/human/prey = spirit_ferry_victim(locate(origin.x + 1, origin.y + 3, origin.z))
	user.apply_status_effect(/datum/status_effect/heretic_lead, prey, HERETIC_SPIRIT_LEAD_HUNT_TIME, "Указание призрака", "Призрак указал на [prey.name]")
	var/mob/living/carbon/human/victim = spirit_ferry_victim(get_step(user, EAST), FALSE)
	var/obj/item/kitchen/knife/knife = allocate(/obj/item/kitchen/knife)
	var/turf/killer_spot = get_turf(killer)
	killer.forceMove(get_step(victim, EAST))
	killer.put_in_hands(knife)
	killer.a_intent = INTENT_HARM
	knife.melee_attack_chain(killer, victim)
	TEST_ASSERT(victim.getBruteLoss() > 0, "Нож ранил жертву.")
	killer.forceMove(killer_spot)
	victim.death()
	TEST_ASSERT(spirit.on_mansus_grasp(victim, user, TRUE), "Шестой обол лёг.")
	TEST_ASSERT(!(corpses[1] in spirit.obols), "Шестой обол вытесняет первый.")
	var/datum/status_effect/heretic_lead/lead = user.has_status_effect(/datum/status_effect/heretic_lead/coin)
	TEST_ASSERT_NOTNULL(lead, "Обол Монеты вешает след к ранившему ножом.")
	TEST_ASSERT_EQUAL(lead.quarry(), killer, "След ведёт к тому, кто ранил последним.")
	TEST_ASSERT(abs(lead.duration - world.time - HERETIC_SPIRIT_COIN_LEAD_TIME) < 1, "След держится 60 секунд.")
	var/datum/status_effect/heretic_lead/hunt_lead = user.has_status_effect(/datum/status_effect/heretic_lead)
	TEST_ASSERT_EQUAL(hunt_lead?.quarry(), prey, "След Монеты не затирает след призрака к цели охоты.")
	user.remove_status_effect(/datum/status_effect/heretic_lead/coin)
	var/mob/living/carbon/human/new_body = spirit_ferry_victim(locate(origin.x + 3, origin.y + 3, origin.z))
	new_body.real_name = "Другое тело"
	var/killer_key = killer.ckey
	killer.ckey = null
	new_body.ckey = killer_key
	var/datum/weakref/body_ref = spirit.killer_ref(victim)
	TEST_ASSERT_EQUAL(body_ref?.resolve(), killer.mind, "Монета помнит ранившее тело, а не новое тело того же игрока.")
	new_body.ckey = null
	killer.ckey = killer_key
	for(var/list/entry as anything in victim.logging[num2text(LOG_VICTIM)])
		entry["timestamp"] -= HERETIC_SPIRIT_COIN_BLOW_AGE + 1 SECONDS
	TEST_ASSERT_NULL(spirit.killer_ref(victim), "Рана старше 5 минут до смерти следа не даёт.")
	var/mob/living/carbon/human/ally = plain_heretic.owner.current
	var/mob/living/carbon/human/ally_victim = spirit_ferry_victim(locate(origin.x + 3, origin.y + 1, origin.z), FALSE)
	var/obj/item/kitchen/knife/ally_knife = allocate(/obj/item/kitchen/knife)
	ally.forceMove(get_step(ally_victim, EAST))
	ally.put_in_hands(ally_knife)
	ally.a_intent = INTENT_HARM
	ally_knife.melee_attack_chain(ally, ally_victim)
	ally_victim.death()
	var/datum/weakref/ally_ref = spirit.killer_ref(ally_victim)
	TEST_ASSERT_EQUAL(ally_ref?.resolve(), ally.mind, "Обол знает и союзника.")
	TEST_ASSERT(!spirit.coin_lead(user, ally_ref), "К союзнику по Мансусу Монета не ведёт.")
	if(!(locate(/datum/heretic_test_station_level) in allocated))
		allocated += new /datum/heretic_test_station_level(run_loc_floor_bottom_left.z)
	var/mob/living/carbon/human/fresh = spirit_ferry_victim(locate(origin.x + 2, origin.y + 2, origin.z), FALSE)
	var/mob/living/carbon/human/shooter = spirit_ferry_victim(locate(origin.x + 2, origin.y + 4, origin.z))
	var/obj/item/projectile/bullet/bullet = blade_test_shot(shooter, fresh)
	bullet.damage = 20
	fresh.bullet_act(bullet, BODY_ZONE_CHEST)
	TEST_ASSERT(fresh.getBruteLoss() > 0, "Пуля ранила жертву.")
	var/turf/place = get_turf(fresh)
	spirit.on_any_death(null, fresh, FALSE)
	var/list/mark = spirit.death_marks[place]
	TEST_ASSERT_NOTNULL(mark, "Смерть на станции оставляет холодный след.")
	TEST_ASSERT(abs(mark["until"] - world.time - HERETIC_SPIRIT_COIN_DEATH_MARK_TIME) < 1, "След Монеты держится 15 минут.")
	var/datum/weakref/killer_ref = mark["killer"]
	TEST_ASSERT_EQUAL(killer_ref?.resolve(), shooter.mind, "След помнит стрелка.")
	TEST_ASSERT(spirit.coin_lead(user, killer_ref), "След ведёт к стрелку.")
	user.remove_status_effect(/datum/status_effect/heretic_lead/coin)
	var/datum/component/anti_magic/ward = shooter.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 5)
	TEST_ASSERT(!spirit.coin_lead(user, killer_ref), "Защита от магии прячет стрелка.")
	TEST_ASSERT_EQUAL(ward.charges, 5, "Проверка защиты не тратит заряды.")
	qdel(ward)
	TEST_ASSERT_NULL(plain.killer_ref(fresh), "Без Монеты убийца не запоминается.")
	TEST_ASSERT(!plain.coin_lead(plain_heretic.owner.current, killer_ref), "Без Монеты следа нет.")
	heretic.release_path(user)
	TEST_ASSERT(length(spirit.obols) <= HERETIC_SPIRIT_OBOL_LIMIT, "Сброс пути возвращает прежний предел оболов.")
	killer.ckey = null
