/// Вне своей стихии облик копит Сумрак вдвое медленнее, а не стоит.
/datum/unit_test/heretic_dusk_slow_gather/Run()
	var/datum/eldritch_knowledge/base_dusk/dusk = allocate_dusk()
	dusk_light(dusk.dusk_body, 0)
	dusk_tick(dusk)
	TEST_ASSERT(dusk.can_gather() && !dusk.gather_fast(), "Лик в тени копит, но медленно.")
	dusk.combat_resource = 0
	COOLDOWN_RESET(dusk, gather)
	var/start = world.time
	var/period = HERETIC_DUSK_GATHER_TIME * HERETIC_DUSK_SLOW_GATHER * 3
	for(var/elapsed = 0; elapsed < period; elapsed += HERETIC_DUSK_LIGHT_CHECK)
		dusk.gather_tick(start + elapsed)
	TEST_ASSERT_EQUAL(dusk.combat_resource, 3, "За [period / (1 SECONDS)] секунд вне стихии копится единица на каждые [HERETIC_DUSK_GATHER_TIME * HERETIC_DUSK_SLOW_GATHER / (1 SECONDS)] секунд.")
	var/atom/movable/screen/alert/heretic_resource/indicator = dusk.dusk_body.alerts["heretic_path_resource"]
	TEST_ASSERT(findtext(indicator.desc, "вдвое медленнее"), "Подсказка значка называет медленное копление: [indicator.desc]")

/// Хватка Мансуса в Крыле гасит фонарик в руке и КПК в слоте карты и не даёт их зажечь; в Лике свет не трогает.
/datum/unit_test/heretic_dusk_grasp_douse/Run()
	var/datum/eldritch_knowledge/base_dusk/dusk = allocate_dusk()
	var/mob/living/carbon/human/user = dusk.dusk_body
	var/mob/living/carbon/human/crew = heretic_lead_test_crew(heretic_lead_test_spot(2, 2))
	dusk_lit_torch(crew)
	var/obj/item/flashlight/torch = crew.get_active_held_item()
	var/obj/item/modular_computer/pda/pda = allocate(/obj/item/modular_computer/pda, get_turf(crew))
	if(!crew.w_uniform)
		crew.equip_to_slot_or_del(allocate(/obj/item/clothing/under/color/grey, get_turf(crew)), ITEM_SLOT_ICLOTHING)
	if(crew.wear_id)
		qdel(crew.wear_id)
	crew.equip_to_slot_if_possible(pda, ITEM_SLOT_ID, disable_warning = TRUE)
	TEST_ASSERT_EQUAL(crew.wear_id, pda, "КПК в слоте карты.")
	TEST_ASSERT(pda.toggle_flashlight() && pda.light_on, "КПК светит.")
	TEST_ASSERT(dusk.on_mansus_grasp(crew, user, TRUE), "Хватка в Лике действует.")
	TEST_ASSERT(torch.on && pda.light_on, "Хватка в Лике свет не гасит.")
	dusk.set_form(HERETIC_DUSK_FORM_WING)
	TEST_ASSERT(dusk.on_mansus_grasp(crew, user, TRUE), "Хватка в Крыле действует.")
	TEST_ASSERT(!torch.on && HAS_TRAIT(torch, TRAIT_MOD_DISRUPTED), "Хватка Крыла гасит фонарик и запирает его.")
	TEST_ASSERT(!pda.light_on && HAS_TRAIT(pda, TRAIT_MOD_DISRUPTED), "Хватка Крыла гасит КПК в слоте карты.")
	TEST_ASSERT(!pda.toggle_flashlight() && !pda.light_on, "Погашенный КПК не зажечь.")

/// Хватка по своей заговорённой лампе гасит её в любом намерении, повторная зажигает; чужую лампу вне «Помощи» не заговорить.
/datum/unit_test/heretic_dusk_own_lamp_snuff/Run()
	var/datum/eldritch_knowledge/base_dusk/dusk = allocate_dusk()
	var/mob/living/carbon/human/user = dusk.dusk_body
	var/obj/machinery/light/small/lamp = allocate(/obj/machinery/light/small, heretic_lead_test_spot(2, 2))
	lamp.on = TRUE
	var/obj/machinery/light/small/other = allocate(/obj/machinery/light/small, heretic_lead_test_spot(3, 2))
	user.a_intent = INTENT_HARM
	TEST_ASSERT(!dusk.on_mansus_grasp(other, user, TRUE), "Вне «Помощи» лампу не заговорить.")
	TEST_ASSERT(findtext(dusk.grasp_failure_reason, "свою заговорённую"), "Отказ подсказывает, что свою лампу Хватка гасит: [dusk.grasp_failure_reason]")
	user.a_intent = INTENT_HELP
	TEST_ASSERT(dusk.on_mansus_grasp(lamp, user, TRUE), "Лампа заговорена: [dusk.grasp_failure_reason]")
	lamp.on = TRUE
	user.a_intent = INTENT_HARM
	TEST_ASSERT(dusk.on_mansus_grasp(lamp, user, TRUE), "Хватка гасит свою лампу: [dusk.grasp_failure_reason]")
	TEST_ASSERT(!lamp.on, "Своя лампа погасла.")
	TEST_ASSERT_EQUAL(length(dusk.lamps), 1, "Погашенная лампа остаётся заговорённой.")
	TEST_ASSERT(dusk.on_mansus_grasp(lamp, user, TRUE) || !lamp.has_power(), "Повторная Хватка зажигает лампу: [dusk.grasp_failure_reason]")
	TEST_ASSERT(lamp.on == lamp.has_power(), "Лампа горит, если в отсеке есть свет.")

/// Без своей лампы Лик на свету бьёт лучом сам: ближе и слабее; в тени и издалека - нет.
/datum/unit_test/heretic_dusk_self_beam/Run()
	var/datum/eldritch_knowledge/base_dusk/dusk = allocate_dusk(1, 2)
	var/mob/living/carbon/human/user = dusk.dusk_body
	user.setDir(EAST)
	var/mob/living/carbon/human/victim = heretic_lead_test_crew(heretic_lead_test_spot(1 + HERETIC_DUSK_SELF_BEAM_RANGE, 2))
	dusk_light_all(0)
	dusk_tick(dusk)
	var/reason = dusk.beam_block_reason(user, victim, FALSE)
	TEST_ASSERT(findtext(reason, "Без лампы Лик бьёт лучом сам"), "В тени без лампы Луч не бьёт и подсказывает про свет: [reason]")
	dusk_light_all(1)
	dusk_tick(dusk)
	dusk.combat_resource = HERETIC_DUSK_CAPACITY
	var/burn = victim.getFireLoss()
	TEST_ASSERT(dusk.lamp_beam(user, victim), "Лик на свету бьёт лучом сам: [dusk.dusk_failure]")
	TEST_ASSERT(abs(victim.getFireLoss() - burn - HERETIC_DUSK_SELF_BEAM_DAMAGE) < 0.5, "Луч самого Лика слабее лампы: [victim.getFireLoss() - burn].")
	TEST_ASSERT_EQUAL(dusk.combat_resource, HERETIC_DUSK_CAPACITY - 1, "Луч Лика стоит единицу Сумрака.")
	victim.forceMove(heretic_lead_test_spot(2 + HERETIC_DUSK_SELF_BEAM_RANGE, 2))
	TEST_ASSERT(dusk.beam_block_reason(user, victim, FALSE), "Дальше [HERETIC_DUSK_SELF_BEAM_RANGE] клеток Лик сам не достаёт.")

/// Свет в лицо Крылу гасит ему зрение, но даёт единицу Сумрака не чаще раза в HERETIC_DUSK_TORCH_DRINK_GAP.
/datum/unit_test/heretic_dusk_torch_feeds_wing/Run()
	var/datum/eldritch_knowledge/base_dusk/dusk = allocate_dusk()
	var/mob/living/carbon/human/crew = heretic_lead_test_crew(heretic_lead_test_spot(3, 2))
	dusk.set_form(HERETIC_DUSK_FORM_WING)
	dusk_light_all(0)
	dusk_tick(dusk)
	dusk.combat_resource = 0
	TEST_ASSERT(dusk.snuff_sight(crew), "Свет в лицо гасит зрение Крыла.")
	TEST_ASSERT_EQUAL(dusk.combat_resource, 1, "Свет в лицо даёт единицу Сумрака.")
	dusk.sight_snuffed_until = 0
	TEST_ASSERT(dusk.snuff_sight(crew), "Повторный свет снова гасит зрение.")
	TEST_ASSERT_EQUAL(dusk.combat_resource, 1, "Чаще раза в [HERETIC_DUSK_TORCH_DRINK_GAP / (1 SECONDS)] секунд свет Сумрак не даёт.")
