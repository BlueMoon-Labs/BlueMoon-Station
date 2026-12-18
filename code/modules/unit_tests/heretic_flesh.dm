/datum/unit_test/proc/flesh_latch_heretic()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_FLESH)
	heretic.gain_knowledge(/datum/eldritch_knowledge/flesh_grasp)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/touch_of_madness)
	return heretic

/datum/unit_test/proc/await_flesh_latch(mob/living/victim, max_wait = 2 SECONDS)
	var/list/budget = new_wait_budget(max_wait, "хватка слуги на [victim]")
	while(!victim.has_status_effect(/datum/status_effect/heretic_flesh_latch))
		if(!wait_budget_tick(budget))
			break
	return victim.has_status_effect(/datum/status_effect/heretic_flesh_latch)

/datum/unit_test/proc/flesh_clear_immunity(mob/living/victim)
	for(var/datum/status_effect/heretic_capture_immunity/immunity as anything in victim.has_status_effect_list(/datum/status_effect/heretic_capture_immunity))
		qdel(immunity)

/datum/unit_test/proc/flesh_touch(obj/effect/proc_holder/spell/targeted/touch/mad_touch/spell, mob/living/user, mob/living/victim)
	spell.charge_counter = 0
	spell.ChargeHand(user)
	spell.attached_hand.afterattack(victim, user, TRUE)

/datum/unit_test/proc/flesh_rune_reserve(obj/effect/eldritch/rune, atom/movable/ingredient)
	GLOB.heretic_ritual_reservations[ingredient] = rune
	rune.reserved_atoms += ingredient
	rune.reserved_locations[ingredient] = ingredient.loc

/// Захват Плоти приходит на третьей ступени Касанием безумия, девятая ступень просит две души, у хватки своя защёлка.
/datum/unit_test/heretic_flesh_path_order/Run()
	var/datum/heretic_path/path = GLOB.heretic_paths[PATH_FLESH]
	var/capture_stage = 0
	for(var/stage in 1 to length(path.knowledge))
		var/datum/eldritch_knowledge/knowledge = path.knowledge[stage]
		if(initial(knowledge.role) == HERETIC_ROLE_CAPTURE)
			capture_stage = stage
	TEST_ASSERT(capture_stage >= 2 && capture_stage <= 4, "Захват Плоти на 2-4 ступени, а не на [capture_stage].")
	TEST_ASSERT_EQUAL(path.knowledge[capture_stage], /datum/eldritch_knowledge/spell/touch_of_madness, "Захват - Касание безумия.")
	var/datum/eldritch_knowledge/ninth = path.knowledge[9]
	TEST_ASSERT_EQUAL(initial(ninth.sacs_needed), HERETIC_PENULTIMATE_SACRIFICES, "Девятая ступень просит две души.")
	var/obj/effect/proc_holder/spell/targeted/touch/mad_touch/madness = /obj/effect/proc_holder/spell/targeted/touch/mad_touch
	TEST_ASSERT_EQUAL(initial(madness.charge_max), HERETIC_FLESH_MADNESS_COOLDOWN, "Касание перезаряжается как захват.")
	TEST_ASSERT_EQUAL(GLOB.heretic_capture_latch_sounds[HERETIC_FLESH_CAPTURE], 'modular_bluemoon/sound/heretic/capture/flesh_latch.ogg', "У хватки слуги своя защёлка.")

/// Касание сбивает цель, гуль в 3 клетках прыгает к ней и держит 10 секунд: цель обездвижена, экипаж её не утащит, сердце уводит её издалека; нулевой жезл рвёт жилы, после - невосприимчивость.
/datum/unit_test/heretic_flesh_latch/Run()
	allocated += new /datum/heretic_test_station_level(run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = flesh_latch_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_flesh/flesh = heretic.get_knowledge(/datum/eldritch_knowledge/base_flesh)
	var/datum/eldritch_knowledge/flesh_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/flesh_grasp)
	var/datum/eldritch_knowledge/spell/touch_of_madness/madness = heretic.get_knowledge(/datum/eldritch_knowledge/spell/touch_of_madness)
	var/turf/spot = get_step(user, EAST)
	var/mob/living/carbon/human/victim = allocate_hunt_victim(heretic, spot)
	var/mob/living/carbon/human/ghoul = oldpath_servant(heretic, grasp, /datum/antagonist/heretic_monster/ghoul, locate(spot.x + HERETIC_FLESH_LATCH_REACH, spot.y, spot.z))
	flesh_touch(madness.granted_spell, user, victim)
	TEST_ASSERT(victim.IsKnockdown(), "Касание сбивает цель.")
	TEST_ASSERT_NULL(victim.has_status_effect(/datum/status_effect/heretic_flesh_latch), "Пока жилы летят, цель ещё не держат.")
	var/datum/status_effect/heretic_flesh_latch/latch = await_flesh_latch(victim)
	TEST_ASSERT_NOTNULL(latch, "Гуль в 3 клетках вцепляется в сбитую цель.")
	TEST_ASSERT_EQUAL(latch.servant, ghoul, "Держит именно гуль.")
	TEST_ASSERT(get_dist(ghoul, victim) <= 1, "Гуль прыгнул к цели.")
	var/remaining = latch.duration - world.time
	TEST_ASSERT(remaining < HERETIC_FLESH_LATCH_DURATION + 1 && remaining > HERETIC_FLESH_LATCH_DURATION - 1 SECONDS, "Хватка держит 10 секунд: осталось [remaining] дс.")
	TEST_ASSERT(victim.IsParalyzed(), "Удержанная цель не двигается.")
	TEST_ASSERT(HAS_TRAIT(victim, TRAIT_HERETIC_CAPTURE_HOLD), "Хватка слуги - захват: цель можно растолкать.")
	TEST_ASSERT_EQUAL(victim.heretic_capture_mark?.path_id, PATH_FLESH, "Метка захвата в чернилах Плоти.")
	TEST_ASSERT(latch.binding in victim.vis_contents, "Жилы видны на цели.")
	TEST_ASSERT(latch.sinew, "Жила тянется от слуги к цели.")
	TEST_ASSERT(heretic.hunt_target_ready(victim), "Удержанная цель готова к обряду.")
	user.forceMove(locate(spot.x, spot.y + 4, spot.z))
	TEST_ASSERT_NOTNULL(flesh.pocket_door(user, victim), "Слуга держит, и сердце уводит цель издалека.")
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, get_step(spot, NORTH))
	crew.start_pulling(victim)
	TEST_ASSERT(crew.pulling != victim, "Удержанную цель экипаж не утащит.")
	var/obj/item/nullrod/rod = allocate(/obj/item/nullrod)
	crew.put_in_hands(rod)
	var/obj/effect/abstract/heretic_vfx_attached/binding = latch.binding
	rod.melee_attack_chain(crew, victim)
	TEST_ASSERT(QDELETED(latch), "Нулевой жезл рвёт жилы.")
	TEST_ASSERT(!victim.IsParalyzed(), "Освобождённая цель снова может двигаться.")
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "Жезл не бьёт удержанную цель.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_flesh_tear) in get_turf(victim), "Порванные жилы видны.")
	TEST_ASSERT(wait_for_qdeleted(binding), "Жилы снимаются с цели.")
	TEST_ASSERT(findtext(heretic_capture_block_reason(user, victim, HERETIC_FLESH_CAPTURE), "приходит в себя"), "После хватки цель к ней невосприимчива.")

/// Хватку срывают оглушённый, скованный, оттащенный и убитый слуга, «растолкать», нулевой жезл по слуге и острое на «Помощи» за 2 секунды; удар на «Вреде» жилы не режет.
/datum/unit_test/heretic_flesh_latch_breaks/Run()
	var/datum/antagonist/heretic/heretic = flesh_latch_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_flesh/flesh = heretic.get_knowledge(/datum/eldritch_knowledge/base_flesh)
	var/datum/eldritch_knowledge/flesh_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/flesh_grasp)
	var/turf/spot = get_step(user, EAST)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, spot)
	var/mob/living/carbon/human/ghoul = oldpath_servant(heretic, grasp, /datum/antagonist/heretic_monster/ghoul, get_step(spot, EAST))
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, get_step(spot, NORTH))
	var/datum/status_effect/heretic_flesh_latch/latch = victim.apply_status_effect(/datum/status_effect/heretic_flesh_latch, flesh, user, ghoul)
	TEST_ASSERT_NOTNULL(latch, "Гуль держит цель.")
	TEST_ASSERT(latch in flesh.latches, "Знание помнит хватку.")
	ghoul.Paralyze(5 SECONDS)
	latch.tick()
	TEST_ASSERT(QDELETED(latch), "Оглушённый слуга разжимает хватку.")
	TEST_ASSERT(!(latch in flesh.latches), "Знание забывает снятую хватку.")
	ghoul.SetParalyzed(0)
	flesh_clear_immunity(victim)
	latch = victim.apply_status_effect(/datum/status_effect/heretic_flesh_latch, flesh, user, ghoul)
	oldpath_door_cuff(ghoul)
	latch.tick()
	TEST_ASSERT(QDELETED(latch), "Скованный слуга разжимает хватку.")
	ghoul.uncuff()
	flesh_clear_immunity(victim)
	latch = victim.apply_status_effect(/datum/status_effect/heretic_flesh_latch, flesh, user, ghoul)
	ghoul.forceMove(locate(spot.x + 2, spot.y, spot.z))
	TEST_ASSERT(QDELETED(latch), "Оттащенный слуга выпускает цель.")
	ghoul.forceMove(get_step(spot, EAST))
	flesh_clear_immunity(victim)
	latch = victim.apply_status_effect(/datum/status_effect/heretic_flesh_latch, flesh, user, ghoul)
	SEND_SIGNAL(victim, COMSIG_LIVING_HERETIC_CAPTURE_SHAKEN, crew)
	TEST_ASSERT(QDELETED(latch), "Растолканная цель выходит из хватки.")
	flesh_clear_immunity(victim)
	latch = victim.apply_status_effect(/datum/status_effect/heretic_flesh_latch, flesh, user, ghoul)
	var/obj/item/nullrod/rod = allocate(/obj/item/nullrod)
	crew.put_in_hands(rod)
	crew.forceMove(get_step(ghoul, NORTH))
	rod.melee_attack_chain(crew, ghoul)
	TEST_ASSERT(QDELETED(latch), "Нулевой жезл по слуге рвёт жилы.")
	crew.forceMove(get_step(spot, NORTH))
	crew.dropItemToGround(rod)
	flesh_clear_immunity(victim)
	latch = victim.apply_status_effect(/datum/status_effect/heretic_flesh_latch, flesh, user, ghoul)
	var/obj/item/kitchen/knife/knife = allocate(/obj/item/kitchen/knife)
	crew.put_in_hands(knife)
	crew.a_intent = INTENT_HARM
	knife.melee_attack_chain(crew, victim)
	TEST_ASSERT(!QDELETED(latch), "Удар ножом на «Вреде» жилы не режет.")
	victim.fully_heal()
	crew.a_intent = INTENT_HELP
	knife.melee_attack_chain(crew, victim)
	TEST_ASSERT(!QDELETED(latch), "Жилы режутся не сразу.")
	TEST_ASSERT(wait_for_qdeleted(latch, HERETIC_FLESH_LATCH_CUT_TIME + 1 SECONDS), "Нож на «Помощи» срезает жилы за 2 секунды.")
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "Срезая жилы, цель не ранят.")
	flesh_clear_immunity(victim)
	latch = victim.apply_status_effect(/datum/status_effect/heretic_flesh_latch, flesh, user, ghoul)
	ghoul.death()
	TEST_ASSERT(QDELETED(latch), "Смерть слуги снимает хватку.")

/// Без слуги рядом касание только валит; слуга, сбитый пока жилы летят, не вцепляется, а касание возвращается через 10 секунд.
/datum/unit_test/heretic_flesh_latch_refund/Run()
	var/datum/antagonist/heretic/heretic = flesh_latch_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/flesh_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/flesh_grasp)
	var/datum/eldritch_knowledge/spell/touch_of_madness/madness = heretic.get_knowledge(/datum/eldritch_knowledge/spell/touch_of_madness)
	var/obj/effect/proc_holder/spell/targeted/touch/mad_touch/spell = madness.granted_spell
	var/turf/spot = get_step(user, EAST)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, spot)
	flesh_touch(spell, user, victim)
	TEST_ASSERT(victim.IsKnockdown(), "Без слуги касание всё равно валит.")
	TEST_ASSERT(!HAS_TRAIT(victim, TRAIT_HERETIC_CAPTURE_HOLD), "Без слуги держать некому.")
	var/mob/living/carbon/human/ghoul = oldpath_servant(heretic, grasp, /datum/antagonist/heretic_monster/ghoul, locate(spot.x + 2, spot.y, spot.z))
	var/turf/ghoul_spot = get_turf(ghoul)
	flesh_touch(spell, user, victim)
	ghoul.Paralyze(5 SECONDS)
	var/list/budget = new_wait_budget(HERETIC_FLESH_LATCH_TELEGRAPH + 1 SECONDS, "возврат касания")
	while(spell.charge_counter < spell.charge_max - HERETIC_FLESH_LATCH_RETRY)
		if(!wait_budget_tick(budget))
			break
	TEST_ASSERT(spell.charge_counter >= spell.charge_max - HERETIC_FLESH_LATCH_RETRY, "Сорванная хватка возвращает касание через 10 секунд: [spell.charge_counter] из [spell.charge_max].")
	TEST_ASSERT(spell.charge_counter < spell.charge_max, "Касание возвращается не мгновенно.")
	TEST_ASSERT_NULL(victim.has_status_effect(/datum/status_effect/heretic_flesh_latch), "Сбитый слуга не вцепляется.")
	TEST_ASSERT_EQUAL(get_turf(ghoul), ghoul_spot, "Сбитый слуга не прыгает.")
	TEST_ASSERT_NULL(heretic_capture_block_reason(user, victim, HERETIC_FLESH_CAPTURE), "Несостоявшаяся хватка не даёт невосприимчивости.")

/// Повторное касание продлевает фобию, а не добавляет вторую.
/datum/unit_test/heretic_flesh_madness_phobia/Run()
	var/datum/antagonist/heretic/heretic = flesh_latch_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/spell/touch_of_madness/madness = heretic.get_knowledge(/datum/eldritch_knowledge/spell/touch_of_madness)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	flesh_touch(madness.granted_spell, user, victim)
	flesh_touch(madness.granted_spell, user, victim)
	var/obj/item/organ/brain/brain = victim.getorganslot(ORGAN_SLOT_BRAIN)
	TEST_ASSERT_EQUAL(length(brain.traumas), 1, "Две фобии от двух касаний не копятся.")
	var/datum/status_effect/heretic_flesh_phobia/phobia = victim.has_status_effect(/datum/status_effect/heretic_flesh_phobia)
	TEST_ASSERT_NOTNULL(phobia, "Фобия держится как состояние.")
	qdel(phobia)
	TEST_ASSERT_EQUAL(length(brain.traumas), 0, "Конец состояния снимает фобию.")

/// Без отклика духов гуль встаёт пустым: тратит биомассу, бьётся в судорогах, идёт за хозяином, бьёт цель Живого шва и того, кто ранит хозяина.
/datum/unit_test/heretic_flesh_soulless_ghoul/Run()
	var/datum/antagonist/heretic/heretic = flesh_latch_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_flesh/flesh = heretic.get_knowledge(/datum/eldritch_knowledge/base_flesh)
	var/datum/eldritch_knowledge/flesh_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/flesh_grasp)
	var/datum/eldritch_knowledge/flesh_grasp/ghost_poll_probe/probe = allocate(/datum/eldritch_knowledge/flesh_grasp/ghost_poll_probe)
	heretic.researched_knowledge[probe.type] = probe
	var/mob/living/carbon/human/corpse = allocate(/mob/living/carbon/human, get_step(user, EAST))
	corpse.death()
	flesh.combat_resource = 2
	TEST_ASSERT(probe.on_mansus_grasp(corpse, user, TRUE), "Хватка зовёт духов.")
	TEST_ASSERT(corpse.stat != DEAD, "Без отклика тело всё равно встаёт.")
	TEST_ASSERT_EQUAL(flesh.combat_resource, 1, "Пустой гуль стоит одну биомассу.")
	TEST_ASSERT_NOTNULL(corpse.mind?.has_antag_datum(/datum/antagonist/heretic_monster/ghoul), "Пустое тело - гуль еретика.")
	allocated += corpse.mind
	var/datum/component/heretic_flesh_puppet/puppet = corpse.GetComponent(/datum/component/heretic_flesh_puppet)
	TEST_ASSERT_NOTNULL(puppet, "Пустым гулем правит голод.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_flesh_husk/rise) in get_turf(corpse), "Подъём виден судорогой.")
	TEST_ASSERT(!COOLDOWN_FINISHED(probe, servant_poll_cooldown), "Пустой опрос ставит паузу перед следующим.")
	var/mob/living/carbon/human/second = allocate(/mob/living/carbon/human, get_step(user, NORTH))
	second.death()
	probe.last_poll_body = null
	TEST_ASSERT(probe.on_mansus_grasp(second, user, TRUE), "Пока духи молчат, тело встаёт сразу.")
	TEST_ASSERT_NULL(probe.last_poll_body, "Во время паузы духов не зовут.")
	TEST_ASSERT(second.stat != DEAD, "Второй пустой гуль поднят.")
	allocated += second.mind
	STOP_PROCESSING(SSfastprocess, puppet)
	var/datum/component/heretic_flesh_puppet/second_puppet = second.GetComponent(/datum/component/heretic_flesh_puppet)
	STOP_PROCESSING(SSfastprocess, second_puppet)
	var/list/examine_text = corpse.examine(user)
	TEST_ASSERT(findtext(jointext(examine_text, " "), "Пустой слуга"), "Хозяин видит, что слуга пустой.")
	corpse.forceMove(get_step(user, EAST))
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, locate(user.x + 3, user.y, user.z))
	grasp.granted_spell.cast(list(victim), user)
	TEST_ASSERT_EQUAL(puppet.prey_ref?.resolve(), victim, "Живой шов задаёт цель пустому слуге.")
	var/damage = victim.getBruteLoss()
	puppet.plan_path(victim)
	for(var/attempt in 1 to 12)
		COOLDOWN_RESET(puppet, step_cooldown)
		COOLDOWN_RESET(puppet, attack_cooldown)
		puppet.process()
		if(victim.getBruteLoss() > damage)
			break
	TEST_ASSERT(corpse.Adjacent(victim), "Пустой слуга дошёл до цели.")
	TEST_ASSERT(victim.getBruteLoss() > damage, "Пустой слуга бьёт цель шва.")
	puppet.prey_ref = null
	var/mob/living/carbon/human/attacker = allocate(/mob/living/carbon/human, get_step(user, SOUTH))
	puppet.process()
	SEND_SIGNAL(user, COMSIG_LIVING_ATTACKER_SET, attacker)
	TEST_ASSERT_EQUAL(puppet.prey_ref?.resolve(), attacker, "Пустой слуга бросается на того, кто ранит хозяина.")
	probe.release_flesh_servants()
	heretic.researched_knowledge -= probe.type
	puppet.process()
	TEST_ASSERT(QDELETED(puppet), "Потеря знания отпускает пустого слугу.")

/// Без отклика пророк встаёт пустым у руны; во время паузы духов не зовут, даже если кто-то готов откликнуться.
/datum/unit_test/heretic_flesh_soulless_summon/Run()
	var/datum/antagonist/heretic/heretic = flesh_latch_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/summon/raw_prophet/ghost_poll_probe/probe = allocate(/datum/eldritch_knowledge/summon/raw_prophet/ghost_poll_probe)
	heretic.researched_knowledge[probe.type] = probe
	var/turf/rune_turf = get_step(user, EAST)
	var/obj/effect/eldritch/rune = allocate(/obj/effect/eldritch, rune_turf)
	var/obj/item/paper/ingredient = allocate(/obj/item/paper, rune_turf)
	flesh_rune_reserve(rune, ingredient)
	TEST_ASSERT_NULL(probe.recipe_block_reason(user), "Пауза духов не запрещает обряд.")
	TEST_ASSERT(probe.on_finished_recipe(user, list(ingredient), rune_turf), "Без отклика пророк встаёт пустым.")
	var/mob/living/simple_animal/hostile/eldritch/raw_prophet/prophet = locate() in rune_turf
	TEST_ASSERT_NOTNULL(prophet, "Пророк стоит у руны.")
	allocated += prophet
	TEST_ASSERT_NULL(prophet.key, "У пустого пророка нет игрока.")
	TEST_ASSERT_NOTNULL(prophet.GetComponent(/datum/component/heretic_flesh_puppet), "Пустым пророком правит голод.")
	TEST_ASSERT_EQUAL(prophet.AIStatus, AI_OFF, "Свой ИИ пророка не включается.")
	TEST_ASSERT_EQUAL(length(probe.flesh_servants), 1, "Пустой пророк в свите.")
	TEST_ASSERT(!COOLDOWN_FINISHED(probe, servant_poll_cooldown), "Пустой опрос ставит паузу.")
	probe.poll_result = list(user)
	TEST_ASSERT(probe.on_finished_recipe(user, list(ingredient), rune_turf), "Во время паузы второй пророк тоже встаёт.")
	var/mob/living/simple_animal/hostile/eldritch/raw_prophet/second
	for(var/mob/living/simple_animal/hostile/eldritch/raw_prophet/candidate in rune_turf)
		if(candidate != prophet)
			second = candidate
	TEST_ASSERT_NOTNULL(second, "Второй пророк стоит у руны.")
	allocated += second
	TEST_ASSERT_NOTNULL(second.GetComponent(/datum/component/heretic_flesh_puppet), "Во время паузы духов не зовут: пророк пустой.")
	heretic.researched_knowledge -= probe.type

/// Хватка на «Разоружении» за 2 секунды вынимает из трупа один орган, кроме мозга; вскрытое тело второй раз не открыть, и экипаж это видит.
/datum/unit_test/heretic_flesh_excise/Run()
	var/datum/antagonist/heretic/heretic = flesh_latch_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_flesh/flesh = heretic.get_knowledge(/datum/eldritch_knowledge/base_flesh)
	var/datum/eldritch_knowledge/flesh_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/flesh_grasp)
	var/turf/spot = get_step(user, EAST)
	var/mob/living/carbon/human/corpse = allocate(/mob/living/carbon/human, spot)
	corpse.death()
	user.a_intent = INTENT_DISARM
	flesh.combat_resource = 2
	TEST_ASSERT(!grasp.on_mansus_grasp(corpse, user, TRUE), "На «Разоружении» хватка не поднимает гуля.")
	var/organs_before = length(corpse.internal_organs)
	var/started = world.time
	TEST_ASSERT(flesh.on_mansus_grasp(corpse, user, TRUE), "Хватка на «Разоружении» вскрывает труп.")
	TEST_ASSERT(world.time - started >= HERETIC_FLESH_EXCISE_TIME - 1, "Вскрытие занимает 2 секунды.")
	TEST_ASSERT_EQUAL(length(corpse.internal_organs), organs_before - 1, "Из трупа вынут ровно один орган.")
	var/obj/item/organ/taken = locate() in spot
	TEST_ASSERT_NOTNULL(taken, "Орган лежит на полу.")
	allocated += taken
	TEST_ASSERT(!(taken.organ_flags & ORGAN_VITAL), "Мозг хватка не трогает.")
	TEST_ASSERT_NOTNULL(corpse.getorganslot(ORGAN_SLOT_BRAIN), "Мозг остаётся в теле.")
	TEST_ASSERT_EQUAL(flesh.combat_resource, 2, "Вскрытие не тратит биомассу.")
	TEST_ASSERT(findtext(jointext(corpse.examine(allocate(/mob/living/carbon/human, run_loc_floor_top_right)), " "), "стянуты живыми жилами"), "Экипаж видит вскрытое тело.")
	TEST_ASSERT(!flesh.on_mansus_grasp(corpse, user, TRUE), "Второй раз тело не вскрыть.")
	TEST_ASSERT(findtext(flesh.grasp_failure_reason, "уже вскрыто"), "Отказ объясняет причину: [flesh.grasp_failure_reason]")
	var/mob/living/carbon/human/living = allocate(/mob/living/carbon/human, get_step(user, NORTH))
	var/living_organs = length(living.internal_organs)
	TEST_ASSERT(!flesh.on_mansus_grasp(living, user, TRUE), "Живого хватка не вскрывает.")
	TEST_ASSERT_EQUAL(length(living.internal_organs), living_organs, "У живого органы на месте.")

/// Иссекающая сталь срезает лоскут биомассы только со сбитой или удержанной цели и не чаще раза в 20 секунд.
/datum/unit_test/heretic_flesh_flay/Run()
	var/datum/antagonist/heretic/heretic = flesh_latch_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	heretic.gain_knowledge(/datum/eldritch_knowledge/flesh_blade_upgrade)
	var/datum/eldritch_knowledge/base_flesh/flesh = heretic.get_knowledge(/datum/eldritch_knowledge/base_flesh)
	var/datum/eldritch_knowledge/flesh_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/flesh_grasp)
	var/datum/eldritch_knowledge/flesh_blade_upgrade/steel = heretic.get_knowledge(/datum/eldritch_knowledge/flesh_blade_upgrade)
	var/turf/spot = get_step(user, EAST)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, spot)
	flesh.combat_resource = 0
	steel.on_eldritch_blade(victim, user, TRUE)
	TEST_ASSERT_EQUAL(flesh.combat_resource, 0, "Со стоящей цели лоскут не срезать.")
	TEST_ASSERT(victim.getBruteLoss() > 0, "Клинок по-прежнему добавляет ушибы.")
	victim.Knockdown(5 SECONDS)
	steel.on_eldritch_blade(victim, user, TRUE)
	TEST_ASSERT_EQUAL(flesh.combat_resource, 1, "Со сбитой цели клинок срезает лоскут биомассы.")
	steel.on_eldritch_blade(victim, user, TRUE)
	TEST_ASSERT_EQUAL(flesh.combat_resource, 1, "Второй лоскут - не раньше чем через 20 секунд.")
	COOLDOWN_RESET(steel, flay_cooldown)
	victim.SetKnockdown(0)
	var/mob/living/carbon/human/ghoul = oldpath_servant(heretic, grasp, /datum/antagonist/heretic_monster/ghoul, get_step(spot, EAST))
	victim.apply_status_effect(/datum/status_effect/heretic_flesh_latch, flesh, user, ghoul)
	steel.on_eldritch_blade(victim, user, TRUE)
	TEST_ASSERT_EQUAL(flesh.combat_resource, 2, "С удержанной слугой цели лоскут тоже срезается.")

/// Ползун сшивается видимо и с собственным телом; Живой шов, Сшивание, метка и хватка слуги рисуются своими стейтами.
/datum/unit_test/heretic_flesh_visuals/Run()
	var/datum/antagonist/heretic/heretic = flesh_latch_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_flesh/flesh = heretic.get_knowledge(/datum/eldritch_knowledge/base_flesh)
	flesh.combat_resource = flesh.combat_resource_max
	var/turf/spot = get_step(user, EAST)
	var/obj/item/organ/heart/organ = allocate(/obj/item/organ/heart, spot)
	TEST_ASSERT(flesh.grow_fleshling(user, organ), "Ползун сшит.")
	var/mob/living/simple_animal/heretic_fleshling/crawler = flesh.fleshling
	allocated += crawler
	STOP_PROCESSING(SSfastprocess, crawler)
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_flesh_knit) in spot, "Сшивание ползуна видно.")
	TEST_ASSERT_EQUAL(crawler.icon, 'modular_bluemoon/icons/mob/heretic_flesh_mobs.dmi', "У ползуна своё тело, а не пророк.")
	TEST_ASSERT(crawler.icon_state in icon_states(crawler.icon), "Стейт ползуна нарисован.")
	var/list/fx_states = icon_states('modular_bluemoon/icons/obj/heretic_flesh_fx.dmi')
	for(var/state in list("tendon", "flesh_mark", "latch_bind", "flesh_stitch", "madness_flash", "flesh_shift_unravel", "flesh_shift_knit"))
		TEST_ASSERT(state in fx_states, "Стейт [state] нарисован.")
	var/list/large_states = icon_states('modular_bluemoon/icons/obj/heretic_flesh_effects.dmi')
	for(var/state in list("crawler_knit", "crawler_unravel", "latch_tear", "flesh_rupture"))
		TEST_ASSERT(state in large_states, "Стейт [state] нарисован.")
	var/datum/status_effect/eldritch/flesh/mark = /datum/status_effect/eldritch/flesh
	TEST_ASSERT_EQUAL(initial(mark.effect_sprite_icon), 'modular_bluemoon/icons/obj/heretic_flesh_fx.dmi', "Метка Плоти рисуется своим сердцем.")
	var/obj/effect/proc_holder/spell/pointed/heretic_flesh_stitch/stitch = /obj/effect/proc_holder/spell/pointed/heretic_flesh_stitch
	var/obj/effect/proc_holder/spell/self/heretic_power/flesh/mend = /obj/effect/proc_holder/spell/self/heretic_power/flesh
	TEST_ASSERT(initial(stitch.action_icon_state) != initial(mend.action_icon_state), "У Живого шва и Сшивания разные значки.")
	qdel(crawler)
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_flesh_unravel) in spot, "Распад ползуна виден.")

/// Хватка Плоти звучит своим набором влажных хватов, а не раной tg.
/datum/unit_test/heretic_flesh_grasp_sounds/Run()
	var/datum/eldritch_knowledge/base_flesh/flesh = allocate(/datum/eldritch_knowledge/base_flesh)
	TEST_ASSERT_EQUAL(flesh.grasp_sound, HERETIC_FLESH_GRASP_SFX, "Хватка Плоти берёт звук из набора.")
	var/datum/sound_effect/grasp = GLOB.sfx_datum_by_key[HERETIC_FLESH_GRASP_SFX]
	TEST_ASSERT_NOTNULL(grasp, "Набор хватки Плоти зарегистрирован.")
	TEST_ASSERT(length(grasp?.file_paths) >= 2, "В наборе несколько хватов.")
	var/list/seen = list()
	for(var/sound_file in grasp?.file_paths)
		TEST_ASSERT(findtext("[sound_file]", "modular_bluemoon/sound/heretic/flesh_grasp") == 1, "[sound_file] - свой хват Плоти.")
		TEST_ASSERT(!seen["[sound_file]"], "[sound_file] не повторяется в наборе.")
		seen["[sound_file]"] = TRUE

/// Слуги Плоти проходят сквозь стены клубком жил: свой переход, свои рисунки и звуки, без пепла.
/datum/unit_test/heretic_flesh_servant_shift/Run()
	for(var/servant_type in list(/mob/living/simple_animal/hostile/eldritch/raw_prophet, /mob/living/simple_animal/hostile/eldritch/stalker))
		var/mob/living/simple_animal/hostile/eldritch/servant = allocate(servant_type, run_loc_floor_bottom_left)
		var/flesh_shift = FALSE
		for(var/spell_type in servant.spells_to_add)
			TEST_ASSERT(!ispath(spell_type, /obj/effect/proc_holder/spell/targeted/ethereal_jaunt/shift/ash), "[servant_type] не ходит пеплом.")
			if(ispath(spell_type, /obj/effect/proc_holder/spell/targeted/ethereal_jaunt/shift/flesh))
				flesh_shift = TRUE
		TEST_ASSERT(flesh_shift, "[servant_type] проходит сквозь стены клубком жил.")
	var/obj/effect/proc_holder/spell/targeted/ethereal_jaunt/shift/flesh/shift = allocate(/obj/effect/proc_holder/spell/targeted/ethereal_jaunt/shift/flesh)
	TEST_ASSERT_EQUAL(shift.action_icon_state, "flesh_shift", "Кнопка перехода слуг - своя, не пепельная.")
	for(var/visual_type in list(shift.jaunt_in_type, shift.jaunt_out_type))
		TEST_ASSERT(ispath(visual_type, /obj/effect/temp_visual/dir_setting/flesh_shift), "[visual_type] - рисунок Плоти.")
		var/obj/effect/temp_visual/visual = visual_type
		TEST_ASSERT(initial(visual.icon_state) in icon_states(initial(visual.icon)), "[visual_type] нарисован.")
	var/mob/living/carbon/human/walker = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/mob/living/heretic_sound_listener/ear = allocate_sound_listener(get_turf(walker))
	shift.play_sound("enter", walker)
	shift.play_sound("exit", walker)
	TEST_ASSERT("[file('modular_bluemoon/sound/heretic/flesh_shift_unravel.ogg')]" in ear.heard, "Распад слуги слышен.")
	TEST_ASSERT("[file('modular_bluemoon/sound/heretic/flesh_shift_knit.ogg')]" in ear.heard, "Сшивание слуги слышно.")
	for(var/ash_sound in list("[file('modular_bluemoon/sound/heretic/ash_shift_in.ogg')]", "[file('modular_bluemoon/sound/heretic/ash_shift_out.ogg')]"))
		TEST_ASSERT(!(ash_sound in ear.heard), "Переход слуги не звучит пеплом.")

/// Над головой жертвы Касания безумия вспыхивает пурпурный надлом и гаснет.
/datum/unit_test/heretic_flesh_madness_flash/Run()
	var/datum/antagonist/heretic/heretic = flesh_latch_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/spell/touch_of_madness/madness = heretic.get_knowledge(/datum/eldritch_knowledge/spell/touch_of_madness)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	flesh_touch(madness.granted_spell, user, victim)
	var/obj/effect/abstract/heretic_vfx_attached/flash
	for(var/obj/effect/abstract/heretic_vfx_attached/visual in victim.vis_contents)
		if(visual.icon_state == "madness_flash")
			flash = visual
	TEST_ASSERT_NOTNULL(flash, "Над жертвой вспыхивает надлом безумия.")
	TEST_ASSERT(flash?.icon_state in icon_states(flash?.icon), "Надлом нарисован.")
	TEST_ASSERT(flash?.pixel_y > 0, "Надлом висит над головой.")
	TEST_ASSERT(wait_for_qdeleted(flash, 2 SECONDS), "Надлом гаснет.")

/// Тело лопается при сбросе облика и выплёвывается при возврате со своими звуками, слышными вокруг.
/datum/unit_test/heretic_flesh_shed_sounds/Run()
	var/turf/place = run_loc_floor_bottom_left
	var/mob/living/heretic_sound_listener/ear = allocate_sound_listener(place)
	var/mob/living/simple_animal/hostile/eldritch/armsy/prime/head = allocate(/mob/living/simple_animal/hostile/eldritch/armsy/prime, place, FALSE)
	heretic_flesh_shed_fx(head, null)
	TEST_ASSERT("[file('modular_bluemoon/sound/heretic/flesh_shed.ogg')]" in ear.heard, "Разрыв тела слышен вокруг.")
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, place)
	heretic_flesh_expel_fx(body, list())
	TEST_ASSERT("[file('modular_bluemoon/sound/heretic/flesh_expel.ogg')]" in ear.heard, "Выплюнутое тело слышно вокруг.")

/// Пустой гуль и пророк вдвое слабее и зовут призраков; вселившаяся душа возвращает слуге полную силу, а ушедшая - снова делает его пустым.
/datum/unit_test/heretic_flesh_hollow_servant/Run()
	var/datum/antagonist/heretic/heretic = flesh_latch_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_flesh/flesh = heretic.get_knowledge(/datum/eldritch_knowledge/base_flesh)
	var/datum/eldritch_knowledge/flesh_grasp/ghost_poll_probe/probe = allocate(/datum/eldritch_knowledge/flesh_grasp/ghost_poll_probe)
	heretic.researched_knowledge[probe.type] = probe
	var/mob/living/carbon/human/corpse = allocate(/mob/living/carbon/human, get_step(user, EAST))
	corpse.death()
	flesh.combat_resource = 2
	var/list/saved_notes = GLOB.unit_test_ghost_notifications
	GLOB.unit_test_ghost_notifications = list()
	var/raised = probe.on_mansus_grasp(corpse, user, TRUE)
	var/list/notes = GLOB.unit_test_ghost_notifications
	GLOB.unit_test_ghost_notifications = saved_notes
	TEST_ASSERT(raised, "Хватка поднимает пустого гуля.")
	allocated += corpse.mind
	var/datum/antagonist/heretic_monster/ghoul/role = corpse.mind.has_antag_datum(/datum/antagonist/heretic_monster/ghoul)
	var/datum/component/heretic_flesh_puppet/puppet = corpse.GetComponent(/datum/component/heretic_flesh_puppet)
	TEST_ASSERT_NOTNULL(puppet, "Гуль без души пустой.")
	STOP_PROCESSING(SSfastprocess, puppet)
	TEST_ASSERT_EQUAL(corpse.maxHealth, round(role.health_cap * HERETIC_FLESH_HOLLOW_RATIO), "Пустой гуль вдвое слабее гуля с душой.")
	TEST_ASSERT(length(notes) == 1 && findtext(notes[1], "пустой слуга"), "Призраков зовут вселиться в пустого слугу: [english_list(notes)]")
	TEST_ASSERT(!role.show_in_roundend, "Пустой гуль не числится игроком.")
	SEND_SIGNAL(corpse, COMSIG_MOB_LOGIN)
	TEST_ASSERT(!QDELETED(puppet) && !puppet.hollow, "Вошедшая душа отпускает голод, но тело ещё помнит хозяина.")
	TEST_ASSERT_EQUAL(corpse.maxHealth, role.health_cap, "Гуль с душой встаёт в полную силу.")
	TEST_ASSERT(role.show_in_roundend, "Гуль с душой числится игроком.")
	TEST_ASSERT(!findtext(jointext(corpse.examine(user), " "), "Пустой слуга"), "Слуга с душой не выглядит пустым.")
	corpse.key = "unit_test_flesh_servant"
	GLOB.unit_test_ghost_notifications = list()
	var/mob/dead/observer/ghost = corpse.ghostize(TRUE)
	TEST_ASSERT(!puppet.hollow && puppet.abandon_timer, "Тело проверяют после ответа игрока, а не в момент сигнала.")
	deltimer(puppet.abandon_timer)
	puppet.left_body()
	notes = GLOB.unit_test_ghost_notifications
	GLOB.unit_test_ghost_notifications = saved_notes
	if(ghost)
		ghost.key = null
		allocated += ghost
	STOP_PROCESSING(SSfastprocess, puppet)
	TEST_ASSERT(puppet.hollow, "Душа вышла из слуги: голод снова правит телом.")
	TEST_ASSERT_EQUAL(corpse.maxHealth, round(role.health_cap * HERETIC_FLESH_HOLLOW_RATIO), "Брошенный слуга снова вдвое слабее.")
	TEST_ASSERT(length(notes) == 1 && findtext(notes[1], "пустой слуга"), "Призраков снова зовут в брошенного слугу: [english_list(notes)]")
	corpse.key = "unit_test_flesh_servant"
	TEST_ASSERT(puppet.body_free(), "Ключ отключившегося игрока не мешает призраку вселиться.")
	SEND_SIGNAL(corpse, COMSIG_MOB_LOGIN)
	TEST_ASSERT(!puppet.hollow, "Вернувшаяся душа снова поднимает слугу в полную силу.")
	SEND_SIGNAL(corpse, COMSIG_MOB_LOGOUT)
	TEST_ASSERT(!puppet.hollow && puppet.abandon_timer, "Отключившемуся игроку дают время вернуться.")
	puppet.left_body()
	STOP_PROCESSING(SSfastprocess, puppet)
	TEST_ASSERT(puppet.hollow, "Не вернулся - слуга снова пустой.")
	SEND_SIGNAL(corpse, COMSIG_MOB_LOGIN)
	probe.release_flesh_servants()
	corpse.key = "unit_test_flesh_servant"
	ghost = corpse.ghostize(TRUE)
	corpse.key = null
	deltimer(puppet.abandon_timer)
	puppet.left_body()
	if(ghost)
		ghost.key = null
		allocated += ghost
	TEST_ASSERT(QDELETED(puppet), "Отпущенный из свиты слуга не становится пустым снова.")
	heretic.researched_knowledge -= probe.type
	var/datum/eldritch_knowledge/summon/raw_prophet/ghost_poll_probe/summon = allocate(/datum/eldritch_knowledge/summon/raw_prophet/ghost_poll_probe)
	heretic.researched_knowledge[summon.type] = summon
	var/turf/rune_turf = get_step(user, NORTH)
	var/obj/effect/eldritch/rune = allocate(/obj/effect/eldritch, rune_turf)
	var/obj/item/paper/ingredient = allocate(/obj/item/paper, rune_turf)
	flesh_rune_reserve(rune, ingredient)
	TEST_ASSERT(summon.on_finished_recipe(user, list(ingredient), rune_turf), "Пророк встаёт пустым.")
	var/mob/living/simple_animal/hostile/eldritch/raw_prophet/prophet = locate() in rune_turf
	allocated += prophet
	var/datum/component/heretic_flesh_puppet/prophet_puppet = prophet.GetComponent(/datum/component/heretic_flesh_puppet)
	STOP_PROCESSING(SSfastprocess, prophet_puppet)
	TEST_ASSERT_EQUAL(prophet.maxHealth, round(initial(prophet.maxHealth) * HERETIC_FLESH_HOLLOW_RATIO), "Пустой пророк вдвое слабее.")
	TEST_ASSERT_EQUAL(prophet.melee_damage_upper, round(initial(prophet.melee_damage_upper) * HERETIC_FLESH_HOLLOW_RATIO), "Пустой пророк бьёт вдвое слабее.")
	SEND_SIGNAL(prophet, COMSIG_MOB_LOGIN)
	TEST_ASSERT(!prophet_puppet.hollow, "Душа отпускает пустого пророка.")
	TEST_ASSERT_EQUAL(prophet.maxHealth, initial(prophet.maxHealth), "Пророк с душой в полную силу.")
	TEST_ASSERT_EQUAL(prophet.melee_damage_upper, initial(prophet.melee_damage_upper), "Пророк с душой бьёт в полную силу.")
	heretic.researched_knowledge -= summon.type

/// Слуга с душой под присмотром голода: отменённый «Ghost» и админский призрак его не пустят, ушедший игрок оставляет пустого, а раненое тело от пустоты не падает.
/datum/unit_test/heretic_flesh_servant_soul_leaves/Run()
	var/datum/antagonist/heretic/heretic = flesh_latch_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_flesh/flesh = heretic.get_knowledge(/datum/eldritch_knowledge/base_flesh)
	var/datum/eldritch_knowledge/flesh_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/flesh_grasp)
	var/mob/living/carbon/human/corpse = allocate(/mob/living/carbon/human, get_step(user, EAST))
	corpse.death()
	corpse.mind_initialize()
	allocated += corpse.mind
	corpse.mock_client = new /datum/client_interface()
	corpse.key = "unit_test_flesh_soul"
	flesh.combat_resource = 1
	TEST_ASSERT(grasp.raise_ghoul(user, corpse), "Гуль встаёт с душой.")
	var/datum/antagonist/heretic_monster/ghoul/role = corpse.mind.has_antag_datum(/datum/antagonist/heretic_monster/ghoul)
	var/datum/component/heretic_flesh_puppet/puppet = corpse.GetComponent(/datum/component/heretic_flesh_puppet)
	TEST_ASSERT_NOTNULL(puppet, "Гуль с душой тоже опустеет, если игрок уйдёт.")
	TEST_ASSERT(!puppet.hollow && !(puppet in SSfastprocess.processing), "Пока в теле игрок, голод им не водит.")
	TEST_ASSERT_EQUAL(corpse.maxHealth, role.health_cap, "Гуль с душой в полную силу.")
	SEND_SIGNAL(corpse, COMSIG_MOB_GHOSTIZE, FALSE, FALSE, 0, FALSE)
	TEST_ASSERT(!puppet.hollow, "Нажатый «Ghost» не пустит слугу до ответа игрока.")
	deltimer(puppet.abandon_timer)
	puppet.left_body()
	TEST_ASSERT(!puppet.hollow, "Игрок отменил выход и остался в полном теле.")
	corpse.mock_client = null
	corpse.key = "@unit_test_flesh_soul"
	SEND_SIGNAL(corpse, COMSIG_MOB_GHOSTIZE, TRUE, FALSE, FALSE)
	SEND_SIGNAL(corpse, COMSIG_MOB_LOGOUT)
	deltimer(puppet.abandon_timer)
	puppet.left_body()
	TEST_ASSERT(!puppet.hollow && !puppet.body_free(), "Тело вышедшего призраком администратора не отдают духам.")
	corpse.key = "unit_test_flesh_soul"
	corpse.adjustBruteLoss(role.health_cap * 0.6)
	var/damage = corpse.maxHealth - corpse.health
	puppet.left_body()
	STOP_PROCESSING(SSfastprocess, puppet)
	corpse.key = null
	TEST_ASSERT(puppet.hollow, "Ушедший игрок оставляет пустого слугу.")
	TEST_ASSERT(corpse.stat != DEAD && corpse.health > HEALTH_THRESHOLD_CRIT, "Раненый слуга не падает от пустоты: [corpse.health] из [corpse.maxHealth] при [damage] урона.")
	TEST_ASSERT_EQUAL(corpse.maxHealth, CEILING(damage, 1) + 1, "Предел здоровья опустевшего слуги чуть выше полученного урона.")
	SEND_SIGNAL(corpse, COMSIG_MOB_LOGIN)
	TEST_ASSERT_EQUAL(corpse.maxHealth, role.health_cap, "Вернувшаяся душа возвращает полную силу.")
	var/datum/eldritch_knowledge/summon/raw_prophet/summon = allocate(/datum/eldritch_knowledge/summon/raw_prophet)
	var/mob/living/simple_animal/hostile/eldritch/raw_prophet/prophet = allocate(/mob/living/simple_animal/hostile/eldritch/raw_prophet, get_step(user, NORTH))
	summon.summon_ensouled(prophet, heretic)
	var/datum/component/heretic_flesh_puppet/prophet_puppet = prophet.GetComponent(/datum/component/heretic_flesh_puppet)
	TEST_ASSERT(prophet_puppet && !prophet_puppet.hollow, "Призванный с душой пророк тоже под присмотром голода.")
	TEST_ASSERT_EQUAL(prophet.maxHealth, initial(prophet.maxHealth), "Пророк с душой в полную силу.")

/// Сбросить кожу: за биомассу и секунду еретик меняется местами со слугой даже из чужой хватки, оставляя кожу со своей кровью; оглушение срывает уход.
/datum/unit_test/heretic_flesh_shed_skin/Run()
	var/datum/antagonist/heretic/heretic = flesh_latch_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_flesh/flesh = heretic.get_knowledge(/datum/eldritch_knowledge/base_flesh)
	var/datum/eldritch_knowledge/flesh_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/flesh_grasp)
	var/obj/effect/proc_holder/spell/pointed/heretic_flesh_shed/shed = flesh.shed_spell
	TEST_ASSERT_NOTNULL(shed, "У Плоти свой уход.")
	TEST_ASSERT(shed in user.mind.spell_list, "Уход выдан еретику.")
	for(var/fact in list("в [HERETIC_FLESH_SHED_RANGE] клетках", "За [HERETIC_FLESH_SHED_COST] биомассу", "Перезарядка [HERETIC_FLESH_SHED_COOLDOWN / (1 SECONDS)] секунд"))
		TEST_ASSERT(findtext(shed.desc, fact), "Описание ухода называет «[fact]».")
	var/turf/origin = get_turf(user)
	var/mob/living/carbon/human/ghoul = oldpath_servant(heretic, grasp, /datum/antagonist/heretic_monster/ghoul, locate(origin.x + 3, origin.y + 2, origin.z))
	var/turf/ghoul_spot = get_turf(ghoul)
	flesh.combat_resource = 0
	TEST_ASSERT(!shed.can_target(ghoul, user, TRUE), "Без биомассы кожу не сбросить.")
	flesh.combat_resource = HERETIC_FLESH_SHED_COST
	TEST_ASSERT(shed.can_target(ghoul, user, TRUE), "Слуга в пределах досягаем.")
	oldpath_door_cuff(ghoul)
	TEST_ASSERT(!shed.can_target(ghoul, user, TRUE), "В скованного слугу не уйти.")
	ghoul.uncuff()
	oldpath_door_cuff(user)
	TEST_ASSERT(!shed.can_target(user, user, TRUE), "В наручниках кожу не сбросить.")
	user.uncuff()
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, get_step(origin, NORTH))
	crew.start_pulling(user)
	TEST_ASSERT_EQUAL(user.pulledby, crew, "Экипаж держит еретика.")
	user.ranged_ability = shed
	user.click_intercept = shed
	shed.ranged_ability_user = user
	shed.active = TRUE
	var/started = world.time
	shed.InterceptClickOn(user, "", user)
	TEST_ASSERT(world.time - started >= HERETIC_FLESH_SHED_CHANNEL - 1, "Уход занимает секунду: [world.time - started] дс.")
	TEST_ASSERT_EQUAL(get_turf(user), ghoul_spot, "Указав на себя, еретик уходит в своего слугу.")
	TEST_ASSERT_EQUAL(get_turf(ghoul), origin, "Слуга встаёт на место еретика.")
	TEST_ASSERT(crew.pulling != user, "Хватка экипажа остаётся с пустой кожей.")
	var/obj/effect/decal/cleanable/heretic_flesh_skin/skin = locate() in origin
	TEST_ASSERT_NOTNULL(skin, "На старом месте лежит сброшенная кожа.")
	TEST_ASSERT(skin?.icon_state in icon_states(skin?.icon), "Кожа нарисована.")
	TEST_ASSERT(skin?.blood_DNA?[user.dna.unique_enzymes], "Кровь на коже выдаёт еретика криминалисту.")
	TEST_ASSERT_EQUAL(flesh.combat_resource, 0, "Уход стоит биомассу.")
	TEST_ASSERT(shed.charge_counter < shed.charge_max, "Уход уходит на перезарядку.")
	flesh.combat_resource = HERETIC_FLESH_SHED_COST
	var/turf/second_origin = get_turf(user)
	INVOKE_ASYNC(flesh, TYPE_PROC_REF(/datum/eldritch_knowledge/base_flesh, shed_skin), user, ghoul)
	user.Paralyze(3 SECONDS)
	var/list/budget = new_wait_budget(HERETIC_FLESH_SHED_CHANNEL + 1 SECONDS, "сорванный уход")
	while(!flesh.shed_failure)
		if(!wait_budget_tick(budget))
			break
	TEST_ASSERT_EQUAL(get_turf(user), second_origin, "Оглушённый еретик остаётся на месте.")
	TEST_ASSERT_EQUAL(flesh.combat_resource, HERETIC_FLESH_SHED_COST, "Сорванный уход не тратит биомассу.")
	TEST_ASSERT(findtext(flesh.shed_failure, "оглушени"), "Отказ объясняет причину: [flesh.shed_failure]")

/// Значок биомассы называет, что хватка сделает на текущем намерении; значок свиты считает слуг и пропадает без них.
/datum/unit_test/heretic_flesh_intent_and_retinue/Run()
	var/datum/antagonist/heretic/heretic = flesh_latch_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_flesh/flesh = heretic.get_knowledge(/datum/eldritch_knowledge/base_flesh)
	var/datum/eldritch_knowledge/flesh_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/flesh_grasp)
	user.a_intent = INTENT_DISARM
	flesh.on_life(user)
	var/atom/movable/screen/alert/resource = user.alerts["heretic_path_resource"]
	TEST_ASSERT_NOTNULL(resource, "Значок биомассы показан.")
	TEST_ASSERT(findtext(resource?.name, "вскрывает"), "На «Разоружении» значок говорит о вскрытии: [resource?.name]")
	TEST_ASSERT(findtext(resource?.desc, "шьёт ползуна"), "На «Разоружении» описание говорит о ползуне: [resource?.desc]")
	user.a_intent = INTENT_HELP
	flesh.on_life(user)
	TEST_ASSERT(findtext(resource?.name, "поднимает"), "Смена намерения меняет подпись: [resource?.name]")
	TEST_ASSERT(findtext(resource?.desc, "поднимает гуля"), "На «Помощи» описание говорит о гуле: [resource?.desc]")
	TEST_ASSERT_NULL(user.alerts[HERETIC_FLESH_RETINUE_ALERT], "Без слуг значка свиты нет.")
	var/mob/living/carbon/human/ghoul = oldpath_servant(heretic, grasp, /datum/antagonist/heretic_monster/ghoul, get_step(user, EAST))
	var/atom/movable/screen/alert/heretic_flesh_retinue/retinue = user.alerts[HERETIC_FLESH_RETINUE_ALERT]
	TEST_ASSERT_NOTNULL(retinue, "Новый слуга показывает значок свиты.")
	TEST_ASSERT(findtext(retinue?.maptext, "1/[heretic.servant_limit()]"), "Значок считает слуг: [retinue?.maptext]")
	TEST_ASSERT(retinue?.icon_state in icon_states(retinue?.icon), "Значок свиты нарисован.")
	TEST_ASSERT(findtext(retinue?.desc, ghoul.name), "Описание свиты называет слугу: [retinue?.desc]")
	ghoul.death()
	var/list/budget = new_wait_budget(2 SECONDS, "значок свиты после смерти слуги")
	while(user.alerts[HERETIC_FLESH_RETINUE_ALERT])
		if(!wait_budget_tick(budget))
			break
	TEST_ASSERT_NULL(user.alerts[HERETIC_FLESH_RETINUE_ALERT], "Без живых слуг значок свиты пропадает.")

/datum/unit_test/proc/flesh_subpath_heretic(id)
	var/datum/antagonist/heretic/heretic = flesh_latch_heretic()
	heretic.gain_knowledge(/datum/eldritch_knowledge/summon/raw_prophet)
	var/reason = heretic.choose_subpath(heretic.owner.current, id)
	TEST_ASSERT(!reason, "Процессия [id] не выбрана: [reason]")
	return heretic

/// Свора: свита до 5, ползун живёт 150 секунд и отходит на 12 клеток, взрыв Метки Плоти бросает ползуна на цель; без Своры взрыв слуг не трогает.
/datum/unit_test/heretic_flesh_subpath_pack/Run()
	var/datum/antagonist/heretic/plain = flesh_latch_heretic()
	var/mob/living/carbon/human/plain_user = plain.owner.current
	var/datum/eldritch_knowledge/base_flesh/plain_flesh = plain.get_knowledge(/datum/eldritch_knowledge/base_flesh)
	var/turf/spot = locate(plain_user.x + 2, plain_user.y, plain_user.z)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, locate(plain_user.x, plain_user.y + 2, plain_user.z))
	var/mob/living/simple_animal/heretic_fleshling/plain_crawler = allocate(/mob/living/simple_animal/heretic_fleshling, spot, plain, plain.get_knowledge(/datum/eldritch_knowledge/flesh_grasp))
	plain_flesh.fleshling = plain_crawler
	TEST_ASSERT_EQUAL(plain.servant_limit(), 4, "Без процессии свита до 4.")
	TEST_ASSERT_EQUAL(plain_crawler.lifetime, 90 SECONDS, "Без Своры ползун живёт 90 секунд.")
	plain_flesh.on_mark_detonated(plain_user, victim)
	TEST_ASSERT_NULL(plain_crawler.prey_ref?.resolve(), "Без Своры взрыв метки не натравливает ползуна.")
	plain_flesh.fleshling = null
	qdel(plain_crawler)

	var/datum/antagonist/heretic/heretic = flesh_subpath_heretic(HERETIC_SUBPATH_FLESH_PACK)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_flesh/flesh = heretic.get_knowledge(/datum/eldritch_knowledge/base_flesh)
	TEST_ASSERT_EQUAL(heretic.servant_limit(), HERETIC_FLESH_PACK_SERVANT_LIMIT, "Свора держит до 5 слуг.")
	var/mob/living/simple_animal/heretic_fleshling/crawler = allocate(/mob/living/simple_animal/heretic_fleshling, spot, heretic, heretic.get_knowledge(/datum/eldritch_knowledge/flesh_grasp))
	flesh.fleshling = crawler
	TEST_ASSERT_EQUAL(crawler.lifetime, HERETIC_FLESH_PACK_FLESHLING_LIFETIME, "Ползун Своры живёт 150 секунд.")
	TEST_ASSERT_EQUAL(crawler.leash, HERETIC_FLESH_PACK_FLESHLING_LEASH, "Ползун Своры отходит до 12 клеток.")
	TEST_ASSERT(findtext(crawler.desc, "[HERETIC_FLESH_PACK_FLESHLING_LEASH] клеток"), "Описание ползуна называет поводок: [crawler.desc]")
	TEST_ASSERT(crawler.expires_at - world.time > 120 SECONDS, "Срок ползуна считается от 150 секунд.")
	flesh.combat_resource = 0
	flesh.on_mark_detonated(user, victim)
	TEST_ASSERT_EQUAL(crawler.prey_ref?.resolve(), victim, "Взрыв Метки Плоти бросает ползуна на цель.")
	TEST_ASSERT_EQUAL(flesh.combat_resource, 1, "Взрыв по-прежнему даёт биомассу.")
	flesh.fleshling = null

/// Мясник: свита до 2, биомассы до 6, Сшивание лечит 20 и закрывает рану, кожа уходит в чужой труп в 5 клетках - еретик там, труп на его месте.
/datum/unit_test/heretic_flesh_subpath_butcher/Run()
	var/datum/antagonist/heretic/heretic = flesh_latch_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_flesh/flesh = heretic.get_knowledge(/datum/eldritch_knowledge/base_flesh)
	var/turf/origin = get_turf(user)
	var/turf/corpse_spot = locate(origin.x + 5, origin.y, origin.z)
	var/mob/living/carbon/human/corpse = allocate(/mob/living/carbon/human, corpse_spot)
	corpse.death()
	flesh.combat_resource = HERETIC_FLESH_SHED_COST
	TEST_ASSERT_NULL(flesh.shed_target(user, corpse), "Без Мясника в чужой труп не уйти.")
	heretic.gain_knowledge(/datum/eldritch_knowledge/summon/raw_prophet)
	TEST_ASSERT_NULL(heretic.choose_subpath(user, HERETIC_SUBPATH_FLESH_BUTCHER), "Мясник выбирается.")
	TEST_ASSERT_EQUAL(heretic.servant_limit(), HERETIC_FLESH_BUTCHER_SERVANT_LIMIT, "Мясник держит до 2 слуг.")
	TEST_ASSERT_EQUAL(flesh.combat_resource_max, HERETIC_FLESH_BUTCHER_RESOURCE_MAX, "Биомассы до 6.")
	var/datum/wound/slash/moderate/wound = new
	wound.apply_wound(user.get_bodypart(BODY_ZONE_CHEST), silent = TRUE)
	TEST_ASSERT(length(user.all_wounds), "Еретик ранен.")
	user.adjustBruteLoss(30)
	var/brute_before = user.getBruteLoss()
	var/obj/effect/proc_holder/spell/self/heretic_power/flesh/mend = flesh.combat_power || allocate(/obj/effect/proc_holder/spell/self/heretic_power/flesh)
	mend.activate_power(user, flesh)
	TEST_ASSERT_EQUAL(user.getBruteLoss(), brute_before - HERETIC_FLESH_BUTCHER_MEND_HEAL, "Сшивание Мясника лечит 20 ушибов.")
	TEST_ASSERT(!length(user.all_wounds), "Сшивание Мясника закрывает худшую рану.")
	TEST_ASSERT_EQUAL(flesh.shed_target(user, corpse), corpse, "Мясник уходит в чужой труп в 5 клетках.")
	TEST_ASSERT_EQUAL(flesh.shed_target(user, user), corpse, "Указав на себя, Мясник уходит в дальний труп.")
	TEST_ASSERT(flesh.shed_skin(user, corpse), "Кожа сброшена в труп.")
	TEST_ASSERT_EQUAL(get_turf(user), corpse_spot, "Еретик вылезает из трупа.")
	TEST_ASSERT_EQUAL(get_turf(corpse), origin, "Труп лежит на месте еретика.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/decal/cleanable/heretic_flesh_skin) in origin, "Кожа-улика остаётся.")
	TEST_ASSERT_EQUAL(flesh.combat_resource, 0, "Уход стоит биомассу.")
	heretic.release_path(user)
	TEST_ASSERT_EQUAL(heretic.servant_limit(), 4, "Сброс пути возвращает свиту до 4.")

/// Ловчий: Касание перезаряжается 35 секунд, слуга в 5 клетках вцепляется и держит 14 секунд, Живой шов подтаскивает пойманного со слугой на 2 клетки, хватка держится.
/datum/unit_test/heretic_flesh_subpath_hunter/Run()
	allocated += new /datum/heretic_test_station_level(run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = flesh_subpath_heretic(HERETIC_SUBPATH_FLESH_HUNTER)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_flesh/flesh = heretic.get_knowledge(/datum/eldritch_knowledge/base_flesh)
	var/datum/eldritch_knowledge/flesh_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/flesh_grasp)
	var/datum/eldritch_knowledge/spell/touch_of_madness/madness = heretic.get_knowledge(/datum/eldritch_knowledge/spell/touch_of_madness)
	TEST_ASSERT_EQUAL(madness.granted_spell.charge_max, HERETIC_FLESH_HUNTER_MADNESS_COOLDOWN, "Касание Ловчего перезаряжается 35 секунд.")
	TEST_ASSERT_EQUAL(flesh.door_range(), HERETIC_FLESH_HUNTER_DOOR_RANGE, "Ловчий уводит из 9 клеток.")
	var/turf/home = get_turf(user)
	var/turf/spot = locate(home.x, home.y + 1, home.z)
	var/mob/living/carbon/human/victim = allocate_hunt_victim(heretic, spot)
	var/mob/living/carbon/human/ghoul = oldpath_servant(heretic, grasp, /datum/antagonist/heretic_monster/ghoul, locate(spot.x + HERETIC_FLESH_HUNTER_LATCH_REACH, spot.y, spot.z))
	flesh_touch(madness.granted_spell, user, victim)
	var/datum/status_effect/heretic_flesh_latch/latch = await_flesh_latch(victim)
	TEST_ASSERT_NOTNULL(latch, "Слуга в 5 клетках вцепляется в цель Ловчего.")
	TEST_ASSERT_EQUAL(latch?.servant, ghoul, "Держит именно гуль.")
	var/remaining = round(latch.duration - world.time, 0.1)
	TEST_ASSERT(remaining > HERETIC_FLESH_HUNTER_LATCH_DURATION - 1 SECONDS && remaining <= HERETIC_FLESH_HUNTER_LATCH_DURATION, "Хватка Ловчего держит 14 секунд: осталось [remaining] дс.")
	user.forceMove(locate(spot.x, spot.y + 4, spot.z))
	var/distance_before = get_dist(user, victim)
	var/obj/effect/proc_holder/spell/pointed/heretic_flesh_stitch/stitch = grasp.granted_spell
	stitch.cast(list(victim), user)
	TEST_ASSERT_EQUAL(get_dist(user, victim), distance_before - HERETIC_FLESH_HUNTER_DRAG_STEPS, "Живой шов подтаскивает пойманного на 2 клетки.")
	TEST_ASSERT(!QDELETED(latch) && victim.has_status_effect(/datum/status_effect/heretic_flesh_latch) == latch, "Хватка после подтягивания держится.")
	TEST_ASSERT(get_dist(ghoul, victim) <= 1, "Слуга идёт за пойманным.")
	var/datum/heretic_subpath/flesh/hunter/option = heretic_subpath_datum(HERETIC_SUBPATH_FLESH_HUNTER)
	option.on_lost(heretic, user)
	TEST_ASSERT_EQUAL(madness.granted_spell.charge_max, HERETIC_FLESH_MADNESS_COOLDOWN, "Снятый Ловчий возвращает перезарядку Касания.")

/// Живой шов Ловчего по клику не тащит пойманного в провал: пойманный стоит у края, хватка цела.
/datum/unit_test/heretic_flesh_subpath_hunter_hazard/Run()
	allocated += new /datum/heretic_test_station_level(run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = flesh_subpath_heretic(HERETIC_SUBPATH_FLESH_HUNTER)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/flesh_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/flesh_grasp)
	var/datum/eldritch_knowledge/spell/touch_of_madness/madness = heretic.get_knowledge(/datum/eldritch_knowledge/spell/touch_of_madness)
	var/turf/home = get_turf(user)
	var/turf/spot = locate(home.x, home.y + 1, home.z)
	var/mob/living/carbon/human/victim = allocate_hunt_victim(heretic, spot)
	oldpath_servant(heretic, grasp, /datum/antagonist/heretic_monster/ghoul, locate(spot.x + HERETIC_FLESH_HUNTER_LATCH_REACH, spot.y, spot.z))
	flesh_touch(madness.granted_spell, user, victim)
	var/datum/status_effect/heretic_flesh_latch/latch = await_flesh_latch(victim)
	TEST_ASSERT_NOTNULL(latch, "Слуга вцепляется в цель Ловчего.")
	user.forceMove(locate(spot.x, spot.y + 3, spot.z))
	var/turf/gap = locate(spot.x, spot.y + 1, spot.z)
	var/original_type = gap.type
	gap = gap.ChangeTurf(/turf/open/openspace/unit_test_survives_no_bottom, flags = CHANGETURF_INHERIT_AIR)
	var/obj/effect/proc_holder/spell/pointed/heretic_flesh_stitch/stitch = grasp.granted_spell
	plague_test_aim(stitch, user)
	stitch.InterceptClickOn(user, "", victim)
	var/turf/victim_turf = get_turf(victim)
	var/latch_kept = !QDELETED(latch) && victim.has_status_effect(/datum/status_effect/heretic_flesh_latch) == latch
	gap.ChangeTurf(original_type, flags = CHANGETURF_INHERIT_AIR)
	TEST_ASSERT_EQUAL(victim_turf, spot, "Живой шов не тащит пойманного в провал.")
	TEST_ASSERT(latch_kept, "Хватка у края провала держится.")
