/// Еретик Мора с выбранным путём и знаниями extra на клетке (1, 2).
/datum/unit_test/proc/plague_test_heretic(list/extra)
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_PLAGUE)
	for(var/knowledge_type in extra)
		heretic.gain_knowledge(knowledge_type)
	heretic.owner.current.forceMove(heretic_lead_test_spot(1, 2))
	plague_test_census(heretic.get_knowledge(/datum/eldritch_knowledge/base_plague), 100)
	return heretic

/// Предел носителей считает игроков станции; тестам задаётся готовая перепись.
/datum/unit_test/proc/plague_test_census(datum/eldritch_knowledge/base_plague/plague, crew)
	plague.crew_census = crew
	plague.census_until = INFINITY

/obj/item/radio/headset/plague_test_spy
	var/list/heard = list()

/obj/item/radio/headset/plague_test_spy/talk_into(atom/movable/M, message, channel, list/spans, datum/language/language)
	heard += "[channel]: [message]"
	return ITALICS | REDUCE_RANGE

/datum/unit_test/proc/plague_test_knowledge(datum/antagonist/heretic/heretic)
	return heretic.get_knowledge(/datum/eldritch_knowledge/base_plague)

/datum/unit_test/proc/plague_test_grasp(mob/living/user, atom/target, intent = INTENT_HARM)
	user.a_intent = intent
	var/obj/item/melee/touch_attack/mansus_fist/fist = allocate(/obj/item/melee/touch_attack/mansus_fist)
	fist.afterattack(target, user, TRUE)

/datum/unit_test/proc/plague_test_infective(atom/thing)
	return thing.datum_components?[/datum/component/infective]

/datum/unit_test/proc/plague_test_lancet(mob/living/carbon/human/user)
	var/obj/item/melee/sickly_blade/plague/lancet = allocate(/obj/item/melee/sickly_blade/plague, get_turf(user))
	lancet.wound_bonus = CANT_WOUND
	lancet.bare_wound_bonus = 0
	user.put_in_hands(lancet)
	return lancet

/datum/unit_test/proc/plague_test_stab(mob/living/carbon/human/user, obj/item/melee/sickly_blade/plague/lancet, mob/living/target)
	user.a_intent = INTENT_HARM
	user.adjustStaminaLoss(-user.getStaminaLoss())
	user.stamina_buffer = 100
	lancet.attack(target, user)

/// Хватка заражает человека на стадии 1 скрытно, с Касанием лекаря - на стадии 2, а носителю поднимает стадию до 3.
/datum/unit_test/heretic_plague_grasp/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/mob/living/carbon/human/crew = heretic_lead_test_crew(heretic_lead_test_spot(2, 2))
	plague_test_grasp(user, crew)
	var/datum/disease/heretic_plague/sick = plague.strain_of(crew)
	TEST_ASSERT_NOTNULL(sick, "Хватка заражает человека штаммом еретика.")
	TEST_ASSERT_EQUAL(sick.stage, 1, "Хватка без Касания лекаря даёт стадию 1.")
	TEST_ASSERT(sick.visibility_flags & HIDDEN_SCANNER, "Стадия 1 скрыта от анализатора.")
	TEST_ASSERT(crew in plague.hosts, "Носитель записан в штамм.")
	TEST_ASSERT(!plague.strain_of(user), "Сам еретик не болеет своим штаммом.")
	plague_test_grasp(user, crew)
	TEST_ASSERT_EQUAL(sick.stage, 1, "Без Касания лекаря Хватка стадию не поднимает.")
	heretic.gain_knowledge(/datum/eldritch_knowledge/plague_grasp)
	for(var/expected in list(2, HERETIC_PLAGUE_LANCE_STAGE, HERETIC_PLAGUE_LANCE_STAGE))
		plague_test_grasp(user, crew)
		TEST_ASSERT_EQUAL(sick.stage, expected, "Касание лекаря поднимает стадию на 1, а со стадии [HERETIC_PLAGUE_LANCE_STAGE] вскрывает бубон без роста стадии.")
	var/mob/living/carbon/human/fresh = heretic_lead_test_crew(heretic_lead_test_spot(2, 1))
	plague_test_grasp(user, fresh)
	TEST_ASSERT_EQUAL(plague.strain_of(fresh)?.stage, HERETIC_PLAGUE_GRASP_STAGE, "С Касанием лекаря здоровый заражается сразу на стадии [HERETIC_PLAGUE_GRASP_STAGE], и то же касание стадию ему не поднимает.")
	TEST_ASSERT(!(plague.strain_of(fresh).visibility_flags & HIDDEN_SCANNER), "Со стадии 2 штамм виден анализатору.")

/// Касание лекаря со стадии 3 вскрывает бубон: стадия не растёт, носитель ранен, брызги заражают соседей и поднимают им стадию до 4.
/datum/unit_test/heretic_plague_lance/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic(list(/datum/eldritch_knowledge/plague_grasp))
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/mob/living/carbon/human/host = heretic_lead_test_crew(heretic_lead_test_spot(2, 2))
	var/datum/disease/heretic_plague/sick = plague.infect_host(host, HERETIC_PLAGUE_LANCE_STAGE - 1)
	sick.carrier = TRUE
	var/before = host.getBruteLoss()
	plague_test_grasp(user, host)
	var/grasp_hit = host.getBruteLoss() - before
	TEST_ASSERT_EQUAL(sick.stage, HERETIC_PLAGUE_LANCE_STAGE, "Ниже стадии [HERETIC_PLAGUE_LANCE_STAGE] Касание поднимает стадию, как раньше.")
	TEST_ASSERT_NULL(locate(/obj/effect/temp_visual/heretic_plague/burst) in get_turf(host), "Ниже стадии [HERETIC_PLAGUE_LANCE_STAGE] бубон не вскрывается.")
	var/mob/living/carbon/human/clean = heretic_lead_test_crew(heretic_lead_test_spot(3, 2))
	clean.equip_to_slot_or_del(new /obj/item/clothing/mask/gas(clean), ITEM_SLOT_MASK)
	var/mob/living/carbon/human/sickly = heretic_lead_test_crew(heretic_lead_test_spot(2, 3))
	var/mob/living/carbon/human/grave = heretic_lead_test_crew(heretic_lead_test_spot(3, 3))
	var/mob/living/carbon/human/far = heretic_lead_test_crew(heretic_lead_test_spot(4, 2))
	var/datum/disease/heretic_plague/sickly_sick = plague.infect_host(sickly, 2)
	var/datum/disease/heretic_plague/grave_sick = plague.infect_host(grave, HERETIC_PLAGUE_GRASP_RAISE_CAP)
	for(var/datum/disease/heretic_plague/quiet as anything in list(sickly_sick, grave_sick))
		quiet.carrier = TRUE
	var/mob/living/carbon/human/warded = heretic_lead_test_crew(heretic_lead_test_spot(1, 1))
	TEST_ASSERT(warded.put_in_active_hand(allocate(/obj/item/nullrod)), "Сосед держит нулевой жезл.")
	var/mob/living/carbon/human/suited = heretic_lead_test_crew(heretic_lead_test_spot(1, 3))
	TEST_ASSERT(suited.equip_to_slot_if_possible(allocate(/obj/item/clothing/suit/bio_suit), ITEM_SLOT_OCLOTHING, disable_warning = TRUE), "Сосед надевает биокостюм.")
	before = host.getBruteLoss()
	plague_test_grasp(user, host)
	TEST_ASSERT_EQUAL(sick.stage, HERETIC_PLAGUE_LANCE_STAGE, "Вскрытый бубон стадию не поднимает.")
	TEST_ASSERT(abs(host.getBruteLoss() - before - grasp_hit - HERETIC_PLAGUE_LANCE_BRUTE) < 0.5, "Вскрытый бубон - [HERETIC_PLAGUE_LANCE_BRUTE] ушибов сверх Хватки: [host.getBruteLoss() - before - grasp_hit].")
	TEST_ASSERT_EQUAL(sickly_sick.stage, 3, "Больному соседу брызги поднимают стадию на 1.")
	TEST_ASSERT_EQUAL(grave_sick.stage, HERETIC_PLAGUE_GRASP_RAISE_CAP, "Брызги не поднимают стадию выше [HERETIC_PLAGUE_GRASP_RAISE_CAP].")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_plague/burst) in get_turf(host), "Бубон лопается видно.")
	// Заражение касанием случайно: брызг хватит с запасом.
	for(var/splash in 1 to 10)
		if(plague.strain_of(clean))
			break
		plague.lance_bubo(user, host, sick)
	TEST_ASSERT_EQUAL(plague.strain_of(clean)?.stage, 1, "Брызги заражают соседа на стадии 1, маска не спасает.")
	TEST_ASSERT_NULL(plague.strain_of(warded), "Нулевой жезл бережёт соседа от брызг.")
	TEST_ASSERT_NULL(plague.strain_of(suited), "Биокостюм бережёт соседа от брызг.")
	TEST_ASSERT_NULL(plague.strain_of(far), "Брызги не долетают дальше соседней клетки.")
	TEST_ASSERT_NULL(plague.strain_of(user), "Сам еретик брызгами не болеет.")

/// Иммунных, синтетиков по признаку, слуг и других еретиков мор не берёт; предел носителей растёт с жертвами.
/datum/unit_test/heretic_plague_hosts/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/mob/living/carbon/human/immune = allocate(/mob/living/carbon/human, heretic_lead_test_spot(2, 2))
	ADD_TRAIT(immune, TRAIT_VIRUSIMMUNE, "plague_test")
	TEST_ASSERT_NULL(plague.infect_host(immune), "Иммунного мор не берёт.")
	TEST_ASSERT(findtext(plague.infection_block_reason(immune), "невосприимчиво"), "Еретик видит, что тело не болеет.")
	var/datum/antagonist/heretic/other = allocate_heretic(heretic_lead_test_spot(3, 2))
	TEST_ASSERT_NULL(plague.infect_host(other.owner.current), "Другой еретик не болеет.")
	var/mob/living/carbon/human/corpse = allocate(/mob/living/carbon/human, heretic_lead_test_spot(3, 3))
	corpse.death()
	TEST_ASSERT_NULL(plague.infect_host(corpse), "Мёртвый не заражается.")
	TEST_ASSERT_EQUAL(plague.host_limit(), HERETIC_PLAGUE_HOSTS_BASE, "Без жертв предел носителей базовый.")
	heretic.total_sacrifices = 2
	TEST_ASSERT_EQUAL(plague.host_limit(), HERETIC_PLAGUE_HOSTS_BASE + 2 * HERETIC_PLAGUE_HOSTS_PER_SACRIFICE, "Каждая жертва расширяет предел.")
	heretic.total_sacrifices = 10
	TEST_ASSERT_EQUAL(plague.host_limit(), HERETIC_PLAGUE_HOSTS_MAX, "До вознесения предел не выше [HERETIC_PLAGUE_HOSTS_MAX].")
	plague.ascension_active = TRUE
	TEST_ASSERT_EQUAL(plague.host_limit(), HERETIC_PLAGUE_HOSTS_ASCENDED, "Вознёсшийся держит [HERETIC_PLAGUE_HOSTS_ASCENDED] носителей.")
	plague.ascension_active = FALSE
	heretic.total_sacrifices = 0
	plague_test_census(plague, 5)
	TEST_ASSERT_EQUAL(plague.host_limit(), HERETIC_PLAGUE_HOSTS_MIN, "При малом экипаже предел не ниже [HERETIC_PLAGUE_HOSTS_MIN].")
	plague_test_census(plague, 12)
	TEST_ASSERT_EQUAL(plague.host_limit(), 5, "Предел не выше [HERETIC_PLAGUE_HOSTS_CREW_SHARE * 100]% живого экипажа.")
	plague.ascension_active = TRUE
	TEST_ASSERT_EQUAL(plague.host_limit(), 9, "После вознесения доля экипажа [HERETIC_PLAGUE_HOSTS_ASCENDED_SHARE * 100]%.")
	plague.ascension_active = FALSE
	allocated += new /datum/heretic_test_station_level(run_loc_floor_bottom_left.z)
	plague.census_until = 0
	var/crew_before = plague.station_crew()
	var/mob/living/carbon/human/player = allocate(/mob/living/carbon/human, heretic_lead_test_spot(5, 5))
	player.mock_client = new /datum/client_interface
	var/mob/living/carbon/human/sleeper = allocate(/mob/living/carbon/human, heretic_lead_test_spot(5, 4))
	TEST_ASSERT_EQUAL(plague.station_crew(), crew_before, "Перепись не пересчитывается чаще раза в [HERETIC_PLAGUE_CENSUS_TIME / (1 SECONDS)] секунд.")
	plague.census_until = 0
	TEST_ASSERT_EQUAL(plague.station_crew(), crew_before + 1, "Перепись считает живых игроков на станции, а тело без игрока - нет.")
	player.mock_client = null
	qdel(sleeper)
	plague_test_census(plague, 100)
	var/mob/living/carbon/human/hunted = heretic_lead_test_crew(heretic_lead_test_spot(4, 3))
	TEST_ASSERT_NOTNULL(plague.infect_host(hunted, 1), "Носитель 1 помещается в предел.")
	heretic.set_hunt_target(hunted.mind)
	var/mob/living/carbon/human/weakest = allocate(/mob/living/carbon/human, heretic_lead_test_spot(4, 4))
	TEST_ASSERT_NOTNULL(plague.infect_host(weakest, 2), "Носитель 2 помещается в предел.")
	for(var/index in 3 to HERETIC_PLAGUE_HOSTS_BASE)
		var/mob/living/carbon/human/host = allocate(/mob/living/carbon/human, heretic_lead_test_spot(4, 4))
		TEST_ASSERT_NOTNULL(plague.infect_host(host, 3), "Носитель [index] помещается в предел.")
	var/mob/living/carbon/human/extra = allocate(/mob/living/carbon/human, heretic_lead_test_spot(4, 5))
	TEST_ASSERT(findtext(plague.infection_block_reason(extra), "пределе"), "Еретик видит, что штамм на пределе.")
	extra.ForceContractDisease(plague.strain, TRUE, TRUE)
	TEST_ASSERT_NULL(plague.strain_of(extra), "На пределе и кашель, и кровь носителей не заражают.")
	TEST_ASSERT_NOTNULL(plague.infect_host(extra), "На пределе прямое заражение берёт нового носителя.")
	TEST_ASSERT_NULL(plague.strain_of(weakest), "Вытеснен носитель с наименьшей стадией.")
	TEST_ASSERT(!length(weakest.disease_resistances), "Вытесненный выздоравливает без иммунитета.")
	TEST_ASSERT_NOTNULL(plague.strain_of(hunted), "Цель охоты не вытесняется, даже со стадией ниже.")
	TEST_ASSERT_EQUAL(plague.living_host_count(), HERETIC_PLAGUE_HOSTS_BASE, "Вытеснение держит число носителей в пределе.")
	var/mob/living/carbon/human/dying = plague.hosts[2]
	dying.death()
	var/mob/living/carbon/human/late = allocate(/mob/living/carbon/human, heretic_lead_test_spot(4, 5))
	TEST_ASSERT_NULL(plague.infection_block_reason(late), "Мёртвый носитель место в пределе не держит.")
	plague_test_census(plague, 10)
	var/hosts_before = plague.living_host_count()
	TEST_ASSERT(hosts_before > plague.host_limit(), "Перепись упала: носителей [hosts_before] при пределе [plague.host_limit()].")
	TEST_ASSERT_NOTNULL(plague.infect_host(late), "Сверх предела прямое заражение всё равно меняет слабейшего на нового.")
	TEST_ASSERT_NULL(plague.strain_of(extra), "Вытеснен носитель с наименьшей стадией.")
	TEST_ASSERT_EQUAL(plague.living_host_count(), hosts_before, "Сверх предела обмен один к одному: [plague.living_host_count()] из [hosts_before].")

/// Видимость, тяжесть, бубоны, мухи, осмотр и замедление по стадиям; септический штамм скрыт до стадии 3.
/datum/unit_test/heretic_plague_stages/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, heretic_lead_test_spot(2, 2))
	var/datum/disease/heretic_plague/sick = plague.infect_host(crew)
	var/list/shown = list()
	sick.on_host_overlays(crew, shown)
	TEST_ASSERT_EQUAL(length(shown), 0, "На стадии 1 носитель выглядит здоровым.")
	TEST_ASSERT_EQUAL(sick.hinted_generation, 0, "Скрытой стадии подсказка не положена.")
	sick.set_stage(2)
	TEST_ASSERT(!(sick.visibility_flags & HIDDEN_SCANNER), "Стадия 2 видна анализатору.")
	TEST_ASSERT_EQUAL(sick.hinted_generation, sick.generation, "На видимой стадии носитель один раз узнаёт, что болен и чем лечиться.")
	TEST_ASSERT_EQUAL(sick.severity, DISEASE_SEVERITY_MEDIUM, "Стадия 2 - средняя тяжесть.")
	plague.set_school(HERETIC_PLAGUE_SCHOOL_SEPTIC)
	TEST_ASSERT(sick.visibility_flags & HIDDEN_SCANNER, "Септический штамм скрыт на стадии 2.")
	sick.set_stage(3)
	TEST_ASSERT(!(sick.visibility_flags & HIDDEN_SCANNER), "Септический штамм виден со стадии 3.")
	TEST_ASSERT_EQUAL(sick.severity, DISEASE_SEVERITY_HARMFUL, "Стадия 3 - вредная.")
	shown = list()
	sick.on_host_overlays(crew, shown)
	TEST_ASSERT_EQUAL(length(shown), 2, "На стадии 3 видны бубоны и мухи.")
	TEST_ASSERT(findtext(jointext(crew.examine(heretic.owner.current), " "), "вздутия"), "Осмотр носителя стадии 3 показывает бубоны.")
	TEST_ASSERT(!crew.has_movespeed_modifier(/datum/movespeed_modifier/heretic_plague), "До стадии 4 носитель не замедлен.")
	sick.set_stage(5)
	TEST_ASSERT_EQUAL(sick.severity, DISEASE_SEVERITY_DANGEROUS, "Стадия 5 - опасная.")
	TEST_ASSERT(crew.has_movespeed_modifier(/datum/movespeed_modifier/heretic_plague), "Со стадии 4 носитель замедлен.")
	shown = list()
	sick.on_host_overlays(crew, shown)
	TEST_ASSERT_EQUAL(length(shown), 3, "На стадии 5 добавляется дымка.")
	TEST_ASSERT(!sick.raise_stage(1), "Выше стадии 5 некуда.")
	var/datum/antagonist/heretic/rival = plague_test_heretic()
	var/datum/eldritch_knowledge/base_plague/rival_plague = plague_test_knowledge(rival)
	var/datum/disease/heretic_plague/rival_sick = rival_plague.infect_host(crew, HERETIC_PLAGUE_GRAVE_STAGE)
	TEST_ASSERT_NOTNULL(rival_sick, "Второй еретик Мора заражает того же человека своим штаммом.")
	sick.cure(FALSE)
	TEST_ASSERT(crew.has_movespeed_modifier(/datum/movespeed_modifier/heretic_plague), "Тяжёлая стадия чужого штамма держит замедление.")
	TEST_ASSERT(!(crew in plague.hosts), "Вылеченный выписан из носителей.")
	rival_sick.cure(FALSE)
	TEST_ASSERT(!crew.has_movespeed_modifier(/datum/movespeed_modifier/heretic_plague), "Вылеченный больше не замедлен.")
	var/mob/living/carbon/human/changeling = allocate(/mob/living/carbon/human, heretic_lead_test_spot(3, 3))
	var/datum/disease/heretic_plague/kept = plague.infect_host(changeling, 2)
	plague.hosts -= changeling
	kept.stage_act()
	TEST_ASSERT(changeling in plague.hosts, "Носитель, выпавший из учёта при смене тела, возвращается в него.")
	var/mob/living/carbon/monkey/monkey = changeling.finish_monkeyize(TR_KEEPVIRUS)
	var/datum/disease/heretic_plague/monkey_sick = heretic_plague_of(monkey)
	TEST_ASSERT_NOTNULL(monkey_sick, "Мор переходит на обезьяну вместе с телом.")
	monkey_sick.stage_act()
	TEST_ASSERT_NULL(heretic_plague_of(monkey), "На обезьяне мор не живёт.")
	TEST_ASSERT(!length(monkey.disease_resistances), "Обезьяна выздоравливает без иммунитета.")
	qdel(monkey)

/// Спейсацилин с реагентом штамма лечит и даёт иммунитет; один спейсацилин только замораживает стадию.
/datum/unit_test/heretic_plague_cure/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/datum/disease/heretic_plague/blank = new
	TEST_ASSERT(findtext(blank.cure_text, "анализатор"), "Справка медкомпьютера не выдаёт чужой рецепт, а отсылает к анализатору: [blank.cure_text].")
	qdel(blank)
	var/mob/living/carbon/human/frozen = allocate(/mob/living/carbon/human, heretic_lead_test_spot(2, 2))
	frozen.mock_client = new /datum/client_interface
	var/datum/disease/heretic_plague/stalled = plague.infect_host(frozen, 2)
	frozen.reagents.add_reagent(/datum/reagent/medicine/spaceacillin, 20)
	for(var/tick in 1 to 100)
		stalled.stage_act()
	TEST_ASSERT_EQUAL(stalled.stage, 2, "Спейсацилин не даёт стадии расти.")
	TEST_ASSERT_NOTNULL(plague.strain_of(frozen), "Один спейсацилин мор не лечит.")
	var/left = frozen.reagents.get_reagent_amount(/datum/reagent/medicine/spaceacillin)
	TEST_ASSERT(abs(left - (20 - 100 * HERETIC_PLAGUE_SPACEACILLIN_DRAIN)) < 0.1, "Мор выедает спейсацилин по [HERETIC_PLAGUE_SPACEACILLIN_DRAIN] за тик: осталось [left].")
	frozen.reagents.clear_reagents()
	for(var/tick in 1 to 1000)
		if(stalled.stage > 2)
			break
		stalled.stage_act()
	TEST_ASSERT(stalled.stage > 2, "Без лекарства стадия носителя-игрока растёт.")
	frozen.mock_client = null
	var/mob/living/carbon/human/vacant = allocate(/mob/living/carbon/human, heretic_lead_test_spot(2, 3))
	var/datum/disease/heretic_plague/idle = plague.infect_host(vacant, 2)
	for(var/tick in 1 to 300)
		idle.stage_act()
	TEST_ASSERT_EQUAL(idle.stage, 2, "У тела без игрока стадия не растёт.")
	TEST_ASSERT(findtext(stalled.cure_text, "Spaceacillin") && length(stalled.cures) == 2, "Лекарство - спейсацилин и второй реагент, оба в тексте анализатора.")
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human, heretic_lead_test_spot(3, 2))
	var/datum/disease/heretic_plague/sick = plague.infect_host(patient, 3)
	var/cure_id = sick.GetDiseaseID()
	patient.reagents.add_reagent(/datum/reagent/medicine/spaceacillin, 20)
	patient.reagents.add_reagent(plague.strain.cure_reagent, 20)
	for(var/tick in 1 to 1000)
		if(QDELETED(sick))
			break
		sick.stage_act()
	TEST_ASSERT_NULL(plague.strain_of(patient), "Спейсацилин с реагентом штамма лечат мор.")
	TEST_ASSERT(cure_id in patient.disease_resistances, "Вылеченный получает иммунитет к поколению.")
	patient.reagents.clear_reagents()
	TEST_ASSERT_NULL(plague.infect_host(patient), "Иммунитет не пускает то же поколение.")
	var/old_cure = plague.strain.cure_reagent
	TEST_ASSERT_EQUAL(plague.mutate(), 2, "Мутация даёт второе поколение.")
	TEST_ASSERT(plague.strain.cure_reagent != old_cure, "Мутация меняет второй реагент лекарства.")
	TEST_ASSERT_EQUAL(stalled.generation, 2, "Носитель переходит на новое поколение.")
	TEST_ASSERT(!(old_cure in stalled.cures) && (plague.strain.cure_reagent in stalled.cures), "У носителя меняется лекарство.")
	var/datum/disease/archived = SSdisease.archive_diseases[plague.strain.GetDiseaseID()]
	TEST_ASSERT_EQUAL(archived?.name, "Чёрный мор, штамм II", "PanD.E.M.I.C знает имя нового поколения.")
	TEST_ASSERT_NOTNULL(plague.infect_host(patient), "Иммунитет к прошлому поколению после Мутации не спасает.")

/// Копия штамма держит владельца, номер, поколение и школу; это тот же штамм.
/datum/unit_test/heretic_plague_copy/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	plague.set_school(HERETIC_PLAGUE_SCHOOL_BUBONIC)
	plague.mutate()
	var/datum/disease/heretic_plague/copy = plague.strain.Copy()
	TEST_ASSERT_EQUAL(copy.strain_serial, plague.strain.strain_serial, "Копия - тот же штамм.")
	TEST_ASSERT_EQUAL(copy.owner_ref, plague.strain.owner_ref, "Копия знает владельца.")
	TEST_ASSERT_EQUAL(copy.generation, 2, "Копия того же поколения.")
	TEST_ASSERT_EQUAL(copy.strain_school, HERETIC_PLAGUE_SCHOOL_BUBONIC, "Копия той же школы.")
	TEST_ASSERT_EQUAL(copy.permeability_mod, HERETIC_PLAGUE_BUBONIC_PERMEABILITY, "Бубонная копия заразнее при касании.")
	TEST_ASSERT(copy.IsSame(plague.strain) && copy.GetDiseaseID() == plague.strain.GetDiseaseID(), "Копию не отличить от образца.")
	var/datum/antagonist/heretic/rival = plague_test_heretic()
	var/datum/eldritch_knowledge/base_plague/rival_plague = plague_test_knowledge(rival)
	TEST_ASSERT(!copy.IsSame(rival_plague.strain), "Штаммы разных еретиков различаются.")
	qdel(copy)

/// Мор сам не опускает здоровье ниже порога: добивают приёмы еретика.
/datum/unit_test/heretic_plague_damage_floor/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, heretic_lead_test_spot(2, 2))
	var/datum/disease/heretic_plague/sick = plague.infect_host(crew, 5)
	crew.adjustBruteLoss(crew.health - (HERETIC_PLAGUE_DAMAGE_FLOOR + 5))
	var/health_before = crew.health
	for(var/tick in 1 to 10)
		sick.sicken(20, 20)
		sick.seizure()
	TEST_ASSERT(crew.health < health_before, "Мор ранит носителя до порога.")
	TEST_ASSERT(crew.health >= HERETIC_PLAGUE_DAMAGE_FLOOR, "Урон стадий и приступов останавливается на [HERETIC_PLAGUE_DAMAGE_FLOOR] здоровья: [crew.health].")
	crew.adjustBruteLoss(crew.health - HERETIC_PLAGUE_DAMAGE_FLOOR)
	TEST_ASSERT_EQUAL(sick.sicken(20, 20), 0, "У порога стадии больше не ранят.")
	crew.adjustBruteLoss(crew.health - (HERETIC_PLAGUE_DAMAGE_FLOOR + 2))
	for(var/tick in 1 to 10)
		TEST_ASSERT(sick.fit(HERETIC_PLAGUE_FIT_VOMIT), "Носитель стадии 5 рвёт кровью.")
	TEST_ASSERT(crew.health >= HERETIC_PLAGUE_DAMAGE_FLOOR, "Кровавая рвота не пробивает порог: [crew.health].")
	for(var/tick in 1 to 300)
		sick.symptoms()
	TEST_ASSERT(crew.health >= HERETIC_PLAGUE_DAMAGE_FLOOR, "Все симптомы стадии 5 вместе не пробивают порог: [crew.health].")
	var/mob/living/carbon/human/toxic = allocate(/mob/living/carbon/human, heretic_lead_test_spot(4, 2))
	var/datum/disease/heretic_plague/poisoned = plague.infect_host(toxic, 5)
	toxic.adjustToxLoss(HERETIC_PLAGUE_TOX_CAP - 5)
	var/toxic_brute = toxic.getBruteLoss()
	var/toxic_tox = toxic.getToxLoss()
	poisoned.sicken(0, 20)
	TEST_ASSERT(toxic.getToxLoss() <= HERETIC_PLAGUE_TOX_CAP, "Токсины стадий не доходят до кровавой рвоты: [toxic.getToxLoss()].")
	var/toxic_total = toxic.getBruteLoss() - toxic_brute + toxic.getToxLoss() - toxic_tox
	TEST_ASSERT(toxic_total >= 19.9, "Остаток токсинов уходит в ушибы: всего урона [toxic_total] из 20.")
	ADD_TRAIT(crew, TRAIT_NOHUNGER, "plague_test")
	TEST_ASSERT(!sick.fit(HERETIC_PLAGUE_FIT_VOMIT), "Кому не нужна еда, того не рвёт, и Миазм это не даёт.")
	var/mob/living/carbon/human/septic = allocate(/mob/living/carbon/human, heretic_lead_test_spot(3, 2))
	var/datum/disease/heretic_plague/rot = plague.infect_host(septic, 5)
	var/obj/item/organ/liver/liver = septic.getorganslot(ORGAN_SLOT_LIVER)
	for(var/tick in 1 to 100)
		rot.harm_organ(ORGAN_SLOT_LIVER, 10)
	TEST_ASSERT(liver.damage <= liver.maxHealth * HERETIC_PLAGUE_ORGAN_CAP / 100 + 0.1, "Мор не доводит печень до отказа: [liver.damage] из [liver.maxHealth].")
	ADD_TRAIT(septic, TRAIT_TOXINLOVER, "plague_test")
	var/brute_before = septic.getBruteLoss()
	var/tox_before = septic.getToxLoss()
	rot.sicken(0, 5)
	TEST_ASSERT_EQUAL(septic.getToxLoss(), tox_before, "Тому, кого токсины лечат, мор токсинов не даёт.")
	TEST_ASSERT(septic.getBruteLoss() - brute_before >= 4.9, "Вместо токсинов он получает ушибы.")

/// Пассивной заразы по воздуху нет; кашель носителя глушит его маска и баллон соседа, без защиты он заражает.
/datum/unit_test/heretic_plague_spread/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/mob/living/carbon/human/host = allocate(/mob/living/carbon/human, heretic_lead_test_spot(3, 3))
	var/mob/living/carbon/human/neighbor = allocate(/mob/living/carbon/human, heretic_lead_test_spot(4, 3))
	var/datum/disease/heretic_plague/sick = plague.infect_host(host, 3)
	for(var/tick in 1 to 60)
		sick.spread()
	TEST_ASSERT_NULL(plague.strain_of(neighbor), "Пассивного заражения по воздуху нет.")
	var/obj/item/tank/internals/emergency_oxygen/tank = allocate(/obj/item/tank/internals/emergency_oxygen, neighbor)
	neighbor.internal = tank
	for(var/tick in 1 to 40)
		sick.spread(2)
	TEST_ASSERT_NULL(plague.strain_of(neighbor), "Баллон не пускает кашель.")
	neighbor.internal = null
	var/obj/item/clothing/mask/gas/mask = allocate(/obj/item/clothing/mask/gas)
	TEST_ASSERT(host.equip_to_slot_if_possible(mask, ITEM_SLOT_MASK), "Носитель надевает противогаз.")
	for(var/tick in 1 to 40)
		sick.spread(2)
	TEST_ASSERT_NULL(plague.strain_of(neighbor), "Противогаз носителя глушит его кашель.")
	host.dropItemToGround(mask, TRUE)
	host.reagents.add_reagent(/datum/reagent/medicine/spaceacillin, 10)
	for(var/tick in 1 to 40)
		sick.spread(2)
	TEST_ASSERT_NULL(plague.strain_of(neighbor), "Кашель носителя на спейсацилине не заражает.")
	host.reagents.clear_reagents()
	for(var/tick in 1 to 60)
		if(plague.strain_of(neighbor))
			break
		sick.spread(2)
	TEST_ASSERT_NOTNULL(plague.strain_of(neighbor), "Кашель без защиты заражает соседа.")
	var/datum/antagonist/heretic/rival = plague_test_heretic()
	var/datum/eldritch_knowledge/base_plague/rival_plague = plague_test_knowledge(rival)
	for(var/index in 1 to 5)
		var/mob/living/carbon/human/bystander = allocate(/mob/living/carbon/human, heretic_lead_test_spot(1, 4))
		if(index == 1)
			rival_plague.infect_host(bystander)
		TEST_ASSERT(heretic_plague_breathe_in(bystander, plague.strain), "Без маски и баллона вдох заражает наверняка, даже носителя чужого штамма ([index]).")
	sick.set_stage(5)
	var/turf/window_spot = heretic_lead_test_spot(4, 3)
	neighbor.forceMove(heretic_lead_test_spot(5, 5))
	allocate(/obj/structure/window/fulltile, window_spot)
	TEST_ASSERT(sick.fit(HERETIC_PLAGUE_FIT_BURST), "Бубон лопается.")
	TEST_ASSERT(locate(/obj/effect/decal/cleanable/blood) in heretic_lead_test_spot(2, 3), "Гной брызжет на соседнюю клетку.")
	TEST_ASSERT(!(locate(/obj/effect/decal/cleanable/blood) in window_spot), "За окно гной не летит.")
	var/obj/structure/closet/locker = allocate(/obj/structure/closet, get_turf(host))
	host.forceMove(locker)
	TEST_ASSERT(!sick.fit(HERETIC_PLAGUE_FIT_BURST), "В шкафу бубон не брызжет наружу.")

/// Миазмы: Хватка, Ланцет по носителю, приступ рядом, новый носитель; стерилизация, огонь и смерть их жгут.
/datum/unit_test/heretic_plague_miasma/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	TEST_ASSERT_EQUAL(plague.combat_resource, HERETIC_PLAGUE_START, "Начальный запас Миазм.")
	plague.combat_resource = 0
	var/mob/living/carbon/human/crew = heretic_lead_test_crew(heretic_lead_test_spot(2, 2))
	crew.mock_client = new /datum/client_interface
	var/datum/disease/heretic_plague/sick = plague.infect_host(crew, 3)
	TEST_ASSERT_EQUAL(plague.combat_resource, 1, "Новый носитель с разумом даёт Миазму.")
	var/mob/living/carbon/human/second = heretic_lead_test_crew(heretic_lead_test_spot(2, 3))
	var/datum/disease/heretic_plague/vacant = plague.infect_host(second, 3)
	TEST_ASSERT_EQUAL(plague.combat_resource, 1, "Новые носители дают Миазму не чаще раза в [HERETIC_PLAGUE_HOST_GAIN_GAP / (1 SECONDS)] секунд.")
	TEST_ASSERT(vacant.fit(HERETIC_PLAGUE_FIT_COUGH), "Носитель без игрока тоже кашляет.")
	TEST_ASSERT_EQUAL(plague.combat_resource, 1, "Приступ тела без игрока Миазм не даёт.")
	TEST_ASSERT(sick.fit(HERETIC_PLAGUE_FIT_COUGH), "Носитель кашляет по требованию.")
	TEST_ASSERT_EQUAL(plague.combat_resource, 2, "Приступ носителя рядом даёт Миазму.")
	sick.fit(HERETIC_PLAGUE_FIT_VOMIT)
	TEST_ASSERT_EQUAL(plague.combat_resource, 2, "Приступы дают Миазмы не чаще раза в [HERETIC_PLAGUE_FIT_GAIN_GAP / (1 SECONDS)] секунд.")
	var/obj/item/melee/sickly_blade/plague/lancet = plague_test_lancet(user)
	plague_test_stab(user, lancet, crew)
	TEST_ASSERT_EQUAL(plague.combat_resource, 3, "Ланцет по носителю даёт Миазму.")
	plague_test_stab(user, lancet, crew)
	TEST_ASSERT_EQUAL(plague.combat_resource, 3, "Ланцет даёт Миазмы не чаще раза в [HERETIC_PLAGUE_BLADE_GAIN_GAP / (1 SECONDS)] секунды.")
	var/mob/living/carbon/human/immune = allocate(/mob/living/carbon/human, heretic_lead_test_spot(1, 1))
	ADD_TRAIT(immune, TRAIT_VIRUSIMMUNE, "plague_test")
	plague_test_grasp(user, immune)
	TEST_ASSERT_EQUAL(plague.combat_resource, 4, "Хватка по живому врагу даёт Миазму.")
	var/datum/reagents/spray = new(50)
	spray.add_reagent(/datum/reagent/space_cleaner, 10)
	spray.reaction(user, TOUCH)
	TEST_ASSERT_EQUAL(plague.combat_resource, 4 - HERETIC_PLAGUE_STERILE_DRAIN, "Космоочиститель на теле жжёт Миазмы.")
	TEST_ASSERT_NOTNULL(user.has_status_effect(/datum/status_effect/heretic_plague_sterile), "Стерильность видна значком.")
	plague.gain_combat_resource()
	TEST_ASSERT_EQUAL(plague.combat_resource, 4 - HERETIC_PLAGUE_STERILE_DRAIN, "Стерильное тело Миазмы не копит.")
	spray.reaction(user, TOUCH)
	TEST_ASSERT_EQUAL(plague.combat_resource, 4 - HERETIC_PLAGUE_STERILE_DRAIN, "Повторный плеск в окне стерильности не жжёт снова.")
	qdel(spray)
	plague.sterile_until = 0
	plague.combat_resource = 4
	user.on_fire = TRUE
	plague.on_life(user)
	user.on_fire = FALSE
	TEST_ASSERT_EQUAL(plague.combat_resource, 4 - HERETIC_PLAGUE_STERILE_DRAIN, "Огонь жжёт Миазмы.")
	plague.sterile_until = 0
	heretic.apply_innate_effects(user)
	user.death()
	TEST_ASSERT_EQUAL(plague.combat_resource, 0, "Смерть обнуляет Миазмы.")
	plague.on_host_fit(crew, sick, HERETIC_PLAGUE_FIT_COUGH)
	plague.gain_combat_resource()
	TEST_ASSERT_EQUAL(plague.combat_resource, 0, "Мёртвый еретик Миазмы не копит.")
	crew.mock_client = null

/// Хватка в «Помощи» заражает вещь: налёт вблизи, заражение съевшего и уколотого, предел вещей, уборка и огонь.
/datum/unit_test/heretic_plague_contaminate/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/obj/item/reagent_containers/food/snacks/donut/donut = allocate(/obj/item/reagent_containers/food/snacks/donut, heretic_lead_test_spot(2, 2))
	plague_test_grasp(user, donut, INTENT_HELP)
	TEST_ASSERT(plague.contaminated[donut], "Хватка в «Помощи» заражает еду.")
	TEST_ASSERT_NOTNULL(plague_test_infective(donut), "На еде компонент заразы.")
	var/mob/living/carbon/human/eater = heretic_lead_test_crew(heretic_lead_test_spot(2, 3))
	TEST_ASSERT(findtext(jointext(donut.examine(eater), " "), "налёт"), "Вблизи на заражённой вещи виден налёт.")
	var/mob/living/carbon/human/far = heretic_lead_test_crew(heretic_lead_test_spot(6, 6))
	TEST_ASSERT(!findtext(jointext(donut.examine(far), " "), "налёт"), "Издали налёт не виден.")
	donut.attempt_forcefeed(eater, eater)
	TEST_ASSERT_NOTNULL(plague.strain_of(eater), "Съевший заражённую еду заболевает.")
	SEND_SIGNAL(donut, COMSIG_COMPONENT_CLEAN_ACT, CLEAN_WEAK)
	TEST_ASSERT(!plague.contaminated[donut] && !plague_test_infective(donut), "Уборка снимает заразу с вещи.")
	var/obj/item/reagent_containers/syringe/syringe = allocate(/obj/item/reagent_containers/syringe, heretic_lead_test_spot(2, 2))
	TEST_ASSERT(plague.contaminate(user, syringe), "Шприц можно заразить.")
	var/mob/living/carbon/human/patient = heretic_lead_test_crew(heretic_lead_test_spot(3, 2))
	syringe.pre_attack(patient, user)
	TEST_ASSERT_NOTNULL(plague.strain_of(patient), "Уколотый заражённым шприцем заболевает.")
	var/obj/item/stack/sheet/metal/plate = allocate(/obj/item/stack/sheet/metal, heretic_lead_test_spot(2, 2))
	TEST_ASSERT(!plague.contaminate(user, plate), "Заразить можно только еду, питьё и медицину.")
	var/list/pills = list()
	for(var/index in 1 to HERETIC_PLAGUE_CONTAMINATE_LIMIT)
		var/obj/item/reagent_containers/pill/pill = allocate(/obj/item/reagent_containers/pill, heretic_lead_test_spot(2, 2))
		pills += pill
		TEST_ASSERT(plague.contaminate(user, pill), "Таблетку [index] можно заразить.")
	TEST_ASSERT_EQUAL(length(plague.contaminated), HERETIC_PLAGUE_CONTAMINATE_LIMIT, "Заражённых вещей не больше [HERETIC_PLAGUE_CONTAMINATE_LIMIT].")
	TEST_ASSERT(!plague.contaminated[syringe] && !plague_test_infective(syringe), "Новая заражённая вещь вытесняет старейшую.")
	var/obj/item/reagent_containers/pill/burnt = pills[1]
	burnt.fire_act(1000, 100)
	TEST_ASSERT(!plague.contaminated[burnt] && !plague_test_infective(burnt), "Огонь снимает заразу.")
	var/obj/item/reagent_containers/pill/washed = pills[2]
	var/datum/reagents/spray = new(50)
	spray.add_reagent(/datum/reagent/space_cleaner/sterilizine, 10)
	spray.reaction(washed, TOUCH)
	qdel(spray)
	TEST_ASSERT(!plague.contaminated[washed] && !plague_test_infective(washed), "Стерилизин снимает заразу.")
	qdel(pills[3])
	TEST_ASSERT_EQUAL(length(plague.contaminated), 1, "Удалённая вещь выбывает из счёта.")

/// Чумной выдох бьёт конусом перед еретиком, тратит Миазму и не задевает тех, кто сбоку.
/datum/unit_test/heretic_plague_breath/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/mob/living/carbon/human/ahead = allocate(/mob/living/carbon/human, heretic_lead_test_spot(3, 2))
	var/mob/living/carbon/human/aside = allocate(/mob/living/carbon/human, heretic_lead_test_spot(1, 4))
	user.setDir(EAST)
	var/obj/effect/proc_holder/spell/self/heretic_plague/breath/power = plague.combat_power
	TEST_ASSERT(istype(power), "Кнопка ресурса - Чумной выдох.")
	plague.combat_resource = 0
	TEST_ASSERT(plague.breath_block_reason(user) && !power.can_cast(user, TRUE, TRUE), "Без Миазм кнопка выдоха не нажимается.")
	power.perform(list(user), user = user)
	TEST_ASSERT_EQUAL(ahead.getStaminaLoss(), 0, "Без Миазм выдох не срабатывает.")
	plague.combat_resource = 3
	power.perform(list(user), user = user)
	TEST_ASSERT_EQUAL(plague.combat_resource, 3 - HERETIC_PLAGUE_BREATH_COST, "Выдох стоит [HERETIC_PLAGUE_BREATH_COST] Миазму.")
	TEST_ASSERT(ahead.getStaminaLoss() >= HERETIC_PLAGUE_BREATH_STAMINA, "Стоящий впереди теряет выносливость.")
	TEST_ASSERT_EQUAL(aside.getStaminaLoss(), 0, "Стоящего сбоку выдох не задевает.")
	var/mob/living/carbon/human/host = allocate(/mob/living/carbon/human, heretic_lead_test_spot(2, 2))
	var/datum/disease/heretic_plague/sick = plague.infect_host(host, 1)
	for(var/attempt in 1 to 40)
		plague.combat_resource = 3
		plague.breath(user)
	TEST_ASSERT_EQUAL(sick.stage, HERETIC_PLAGUE_BREATH_RAISE_CAP, "Выдох поднимает стадию носителя до [HERETIC_PLAGUE_BREATH_RAISE_CAP].")
	TEST_ASSERT(heretic_plague_in_cone(get_turf(user), heretic_lead_test_spot(4, 3), EAST, HERETIC_PLAGUE_BREATH_RANGE), "Конус берёт клетку вперёд-вбок.")
	TEST_ASSERT(!heretic_plague_in_cone(get_turf(user), heretic_lead_test_spot(0, 2), EAST, HERETIC_PLAGUE_BREATH_RANGE), "Конус не бьёт назад.")

/// Нулевые пациенты: первое заражение живого игрока в станционном отделе засчитывает отдел один раз.
/datum/unit_test/heretic_plague_deed/Run()
	allocated += new /datum/heretic_test_station_level(run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/turf/ward = heretic_lead_test_spot(4, 2)
	heretic_test_area(ward, /area/cargo/storage)
	var/mob/living/carbon/human/sleeper = heretic_lead_test_crew(ward)
	plague.infect_host(sleeper)
	TEST_ASSERT_EQUAL(heretic.deed.progress, 0, "Тело без игрока отдел не засчитывает.")
	var/mob/living/carbon/human/crew = heretic_lead_test_crew(ward)
	crew.mock_client = new /datum/client_interface
	plague.infect_host(crew)
	TEST_ASSERT_EQUAL(heretic.deed.progress, 1, "Первое заражение игрока продвигает дело.")
	TEST_ASSERT("[/area/cargo/storage]" in heretic.deed.counted_keys, "Засчитан отдел, где он заразился.")
	var/turf/clinic = heretic_lead_test_spot(5, 2)
	heretic_test_area(clinic, /area/medical/medbay/central)
	var/mob/living/carbon/human/rushed = heretic_lead_test_crew(clinic)
	rushed.mock_client = new /datum/client_interface
	plague.infect_host(rushed)
	TEST_ASSERT(!("[/area/medical/medbay/central]" in heretic.deed.counted_keys), "Заражение в паузе дела не засчитано.")
	plague.strain_of(rushed).cure(FALSE)
	heretic.deed.progress_cooldown = 0
	plague.infect_host(rushed)
	TEST_ASSERT("[/area/medical/medbay/central]" in heretic.deed.counted_keys, "Человек, чьё заражение не засчитали, двигает дело позже.")
	heretic.deed.progress_cooldown = 0
	plague.strain_of(crew).cure(FALSE)
	heretic_test_area(ward, /area/science/lab)
	plague.infect_host(crew)
	TEST_ASSERT(!("[/area/science/lab]" in heretic.deed.counted_keys), "Повторное заражение засчитанного человека дело не двигает.")
	crew.mock_client = null
	rushed.mock_client = null

/// Биомонитор сообщает медбею о вспышке один раз за порог и поколение и молчит без слушателей.
/datum/unit_test/heretic_plague_outbreak/Run()
	allocated += new /datum/heretic_test_station_level(run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/obj/machinery/announcement_system/announcer = allocate(/obj/machinery/announcement_system, heretic_lead_test_spot(6, 6))
	announcer.machine_stat = NONE
	qdel(announcer.radio)
	var/obj/item/radio/headset/plague_test_spy/spy = new(announcer)
	announcer.radio = spy
	GLOB.announcement_systems -= announcer
	GLOB.announcement_systems.Insert(1, announcer)
	var/list/sick_crew = list()
	for(var/index in 1 to HERETIC_PLAGUE_OUTBREAK_FIRST)
		var/mob/living/carbon/human/host = allocate(/mob/living/carbon/human, heretic_lead_test_spot(3, 3))
		sick_crew += host
		plague.infect_host(host, index == 1 ? 1 : HERETIC_PLAGUE_VISIBLE_STAGE)
	TEST_ASSERT_EQUAL(plague.visible_host_count(), HERETIC_PLAGUE_OUTBREAK_FIRST - 1, "Скрытая стадия в сводку не идёт.")
	plague.strain_of(sick_crew[1]).set_stage(HERETIC_PLAGUE_VISIBLE_STAGE)
	TEST_ASSERT_EQUAL(length(spy.heard), 0, "Без живых медиков на связи биомонитор молчит.")
	TEST_ASSERT_EQUAL(plague.outbreak_reported, 0, "Несостоявшаяся сводка не считается отправленной.")
	var/mob/living/carbon/human/medic = allocate(/mob/living/carbon/human, heretic_lead_test_spot(6, 5))
	var/obj/item/radio/headset/headset_med/headset = allocate(/obj/item/radio/headset/headset_med, get_turf(medic))
	TEST_ASSERT(medic.equip_to_slot_if_possible(headset, ITEM_SLOT_EARS_LEFT), "Медик надевает гарнитуру медбея.")
	medic.mock_client = new /datum/client_interface
	TEST_ASSERT(plague.check_outbreak(), "С медиком на связи сводка уходит.")
	TEST_ASSERT_EQUAL(length(spy.heard), 1, "Сводка одна.")
	var/report = length(spy.heard) ? spy.heard[1] : ""
	TEST_ASSERT(findtext(report, "[RADIO_CHANNEL_MEDICAL]: ") == 1 && findtext(report, "у [HERETIC_PLAGUE_OUTBREAK_FIRST] членов экипажа") && findtext(report, "анализатор"), "Сводка на медканал называет число больных и анализатор: [report]")
	TEST_ASSERT(!findtext(report, "еретик"), "Сводка не выдаёт еретика.")
	TEST_ASSERT(!plague.check_outbreak(), "Тот же порог второй раз не объявляется.")
	plague.mutate()
	TEST_ASSERT_EQUAL(plague.outbreak_reported, 0, "Мутация взводит сводку заново.")
	plague_test_census(plague, 5)
	TEST_ASSERT(plague.outbreak_thresholds() ~= list(HERETIC_PLAGUE_HOSTS_MIN), "На малой станции порог сводки один и не выше предела носителей.")
	plague_test_census(plague, 100)
	TEST_ASSERT(plague.outbreak_thresholds() ~= list(HERETIC_PLAGUE_OUTBREAK_FIRST, HERETIC_PLAGUE_OUTBREAK_SECOND), "На большой станции порогов два.")
	plague_test_census(plague, 15)
	TEST_ASSERT(plague.outbreak_thresholds() ~= list(HERETIC_PLAGUE_OUTBREAK_FIRST, 6), "Второй порог не выше предела носителей.")
	plague_test_census(plague, 5)
	TEST_ASSERT(plague.check_outbreak(), "На малой станции сводка уходит уже при [HERETIC_PLAGUE_HOSTS_MIN] больных.")
	TEST_ASSERT(!plague.check_outbreak(), "Единственный порог малой станции второй раз не объявляется.")
	medic.mock_client = null

/// Ланцет: рецепт из ножа и шприца, удар по носителю сильнее, текст еретику называет цифры.
/datum/unit_test/heretic_plague_lancet/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	TEST_ASSERT((/obj/item/kitchen/knife in plague.required_atoms) && (/obj/item/reagent_containers/syringe in plague.required_atoms), "Ланцет делают из ножа и шприца.")
	TEST_ASSERT(/obj/item/melee/sickly_blade/plague in plague.result_atoms, "Обряд даёт Ланцет мора.")
	TEST_ASSERT_EQUAL(heretic_ritual_ingredient_name(/obj/item/reagent_containers/syringe), "Шприц", "Шприц назван по-русски.")
	var/obj/effect/eldritch/rune = allocate(/obj/effect/eldritch/big, get_turf(user))
	heretic.gain_knowledge(/datum/eldritch_knowledge/plague_relic)
	for(var/knowledge_type in list(/datum/eldritch_knowledge/base_plague, /datum/eldritch_knowledge/plague_relic))
		var/datum/eldritch_knowledge/recipe = heretic.get_knowledge(knowledge_type)
		recipe.ritual_time = 0
		var/list/ingredients = list()
		for(var/ingredient_type in recipe.required_atoms)
			ingredients += allocate(ingredient_type, get_turf(rune))
		TEST_ASSERT(rune.do_ritual(user, recipe), "Обряд [recipe.name] завершается.")
		for(var/atom/ingredient as anything in ingredients)
			TEST_ASSERT(QDELETED(ingredient), "Обряд [recipe.name] расходует [ingredient.type].")
		for(var/result_type in recipe.result_atoms)
			var/obj/item/product = locate(result_type) in get_turf(rune)
			TEST_ASSERT(product, "Руна создаёт [result_type].")
			qdel(product)
	var/obj/item/melee/sickly_blade/plague/lancet = plague_test_lancet(user)
	var/mob/living/carbon/human/healthy = allocate(/mob/living/carbon/human, heretic_lead_test_spot(2, 2))
	ADD_TRAIT(healthy, TRAIT_VIRUSIMMUNE, "plague_test")
	var/before = healthy.getBruteLoss()
	plague_test_stab(user, lancet, healthy)
	var/plain = healthy.getBruteLoss() - before
	var/mob/living/carbon/human/host = allocate(/mob/living/carbon/human, heretic_lead_test_spot(2, 3))
	plague.infect_host(host)
	before = host.getBruteLoss()
	plague_test_stab(user, lancet, host)
	var/lanced = host.getBruteLoss() - before
	TEST_ASSERT(plain > 0, "Ланцет ранит.")
	TEST_ASSERT(lanced >= plain + HERETIC_PLAGUE_LANCET_HOST_BONUS - 1, "По носителю Ланцет бьёт на [HERETIC_PLAGUE_LANCET_HOST_BONUS] сильнее: [plain] против [lanced].")
	TEST_ASSERT(findtext(jointext(lancet.examine(user), " "), "на [HERETIC_PLAGUE_LANCET_HOST_BONUS] сильнее"), "Еретик видит бонус Ланцета.")

/// Отказ от пути лечит носителей без иммунитета и снимает заразу с вещей.
/datum/unit_test/heretic_plague_release/Run()
	var/datum/antagonist/heretic/heretic = plague_test_heretic()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_plague/plague = plague_test_knowledge(heretic)
	var/mob/living/carbon/human/host = allocate(/mob/living/carbon/human, heretic_lead_test_spot(2, 2))
	plague.infect_host(host, 3)
	var/obj/item/reagent_containers/pill/pill = allocate(/obj/item/reagent_containers/pill, heretic_lead_test_spot(2, 2))
	plague.contaminate(user, pill)
	heretic.release_path(user)
	TEST_ASSERT_NULL(heretic_plague_of(host), "Отказ от пути лечит носителей.")
	TEST_ASSERT(!length(host.disease_resistances), "Носитель выздоравливает без иммунитета.")
	TEST_ASSERT_NULL(plague_test_infective(pill), "Зараза снята с вещей.")
	TEST_ASSERT(!host.has_movespeed_modifier(/datum/movespeed_modifier/heretic_plague), "Замедления не осталось.")

/// Числа в кодексе Мора совпадают с дефайнами механик.
/datum/unit_test/heretic_plague_texts/Run()
	var/list/expected = list(
		/datum/eldritch_knowledge/base_plague = list("на [HERETIC_PLAGUE_LANCET_HOST_BONUS] сильнее", "с шансом [HERETIC_PLAGUE_LANCET_INFECT_CHANCE]%", "не больше [HERETIC_PLAGUE_HOSTS_BASE], +[HERETIC_PLAGUE_HOSTS_PER_SACRIFICE] за каждую жертву, до [HERETIC_PLAGUE_HOSTS_MAX]", "на [HERETIC_PLAGUE_CONTAMINATE_TIME / (1 MINUTES)] минут, до [HERETIC_PLAGUE_CONTAMINATE_LIMIT] вещей", "за [HERETIC_PLAGUE_BREATH_COST] Миазму: конус в [HERETIC_PLAGUE_BREATH_RANGE] клетки, [HERETIC_PLAGUE_BREATH_STAMINA] выносливости", "ниже [HERETIC_PLAGUE_DAMAGE_FLOOR] здоровья", "запас [HERETIC_PLAGUE_START] из [HERETIC_PLAGUE_CAPACITY]", "раза в [HERETIC_PLAGUE_BLADE_GAIN_GAP / (1 SECONDS)] секунды", "в [HERETIC_PLAGUE_FIT_RANGE] клетках", "раза в [HERETIC_PLAGUE_FIT_GAIN_GAP / (1 SECONDS)] секунд", "раза в [HERETIC_PLAGUE_HOST_GAIN_GAP / (1 SECONDS)] секунд", "сжигают [HERETIC_PLAGUE_STERILE_DRAIN] Миазмы и [HERETIC_PLAGUE_STERILE_TIME / (1 SECONDS)] секунд", "до [HERETIC_PLAGUE_ASCENDED_CAPACITY] и сами прибывают раз в [HERETIC_PLAGUE_ASCENDED_REGEN / (1 SECONDS)] секунд", "Выдох [HERETIC_PLAGUE_BREATH_COST], Сквозь трубы [HERETIC_PLAGUE_PIPES_COST] или даром раз в [HERETIC_PLAGUE_PIPES_FREE_COOLDOWN / (1 SECONDS)] секунд, Бред [HERETIC_PLAGUE_FEVER_COST], Мутация [HERETIC_PLAGUE_MUTATION_COST], Поветрие [HERETIC_PLAGUE_MIASMA_COST]", "не больше [HERETIC_PLAGUE_HOSTS_CREW_SHARE * 100]% живых игроков станции и не меньше [HERETIC_PLAGUE_HOSTS_MIN]", "по [replacetext("[HERETIC_PLAGUE_SPACEACILLIN_DRAIN]", ".", ",")] ед. за [SSmobs.wait / (1 SECONDS)] секунды", "пропускает её в [100 - HERETIC_PLAGUE_MASK_BLOCK]%"),
		/datum/eldritch_knowledge/plague_grasp = list("на 1, до [HERETIC_PLAGUE_GRASP_RAISE_CAP]", "на стадии [HERETIC_PLAGUE_GRASP_STAGE]", "Со стадии [HERETIC_PLAGUE_LANCE_STAGE]", "[HERETIC_PLAGUE_LANCE_BRUTE] ушибов"),
		/datum/eldritch_knowledge/spell/plague_pipes = list("за [HERETIC_PLAGUE_PIPES_DASH_COST] Миазмы рвётся до [HERETIC_PLAGUE_PIPES_DASH_RANGE] клеток", "в [HERETIC_PLAGUE_PIPES_RANGE] клетках", "даром раз в [HERETIC_PLAGUE_PIPES_FREE_COOLDOWN / (1 SECONDS)] секунд", "перезарядка [HERETIC_PLAGUE_PIPES_COOLDOWN / (1 SECONDS)] секунд", "с шансом [HERETIC_PLAGUE_PIPES_INFECT_CHANCE]%"),
		/datum/eldritch_knowledge/spell/plague_fever = list("За [HERETIC_PLAGUE_FEVER_COST] Миазмы", "стадии [HERETIC_PLAGUE_FEVER_MIN_STAGE]+ в [HERETIC_PLAGUE_FEVER_RANGE] клетках", "на [HERETIC_PLAGUE_FEVER_TIME / (1 SECONDS)] секунд", "Каждые [HERETIC_PLAGUE_FEVER_COUGH_PERIOD / (1 SECONDS)] секунды", "Перезарядка [HERETIC_PLAGUE_FEVER_COOLDOWN / (1 SECONDS)] секунд", "встряска за [HERETIC_PLAGUE_FEVER_SHAKE_TIME / (1 SECONDS)] секунды", "дальше [HERETIC_PLAGUE_FEVER_BREAK_RANGE] клеток"),
		/datum/eldritch_knowledge/plague_mark = list("на [HERETIC_PLAGUE_MARK_TIME / (1 SECONDS)] секунд", "в [HERETIC_PLAGUE_MARK_RANGE] клетках", "[HERETIC_PLAGUE_MARK_TOX] токсинов и [HERETIC_PLAGUE_MARK_STAMINA] выносливости", "Вскрытие - [HERETIC_PLAGUE_VIVISECT_DAMAGE] урона и падение на [HERETIC_PLAGUE_VIVISECT_KNOCKDOWN / (1 SECONDS)] секунды", "держится [HERETIC_PLAGUE_MARK_HUNT_TIME / (1 SECONDS)] секунд", "Ланцет по носителю +[HERETIC_PLAGUE_BUBONIC_LANCET_BONUS], Вскрытие [HERETIC_PLAGUE_BUBONIC_VIVISECT_DAMAGE]", "Бред [HERETIC_PLAGUE_SEPTIC_FEVER_TIME / (1 SECONDS)] секунд", "до стадии [HERETIC_PLAGUE_SEPTIC_VISIBLE_STAGE]", "раз в [HERETIC_PLAGUE_PNEUMONIC_FIT_GAIN_GAP / (1 SECONDS)] секунды"),
		/datum/eldritch_knowledge/plague_relic = list("в [HERETIC_PLAGUE_MASK_SIGHT] клетках"),
		/datum/eldritch_knowledge/spell/plague_mutation = list("За [HERETIC_PLAGUE_MUTATION_COST] Миазмы", "Перезарядка [HERETIC_PLAGUE_MUTATION_COOLDOWN / (1 SECONDS)] секунд"),
		/datum/eldritch_knowledge/plague_flesh = list("короче на [HERETIC_PLAGUE_FLESH_STUN_CUT]%", "дольше [HERETIC_PLAGUE_FLESH_STUN_THRESHOLD / (1 SECONDS)] секунд", "через [HERETIC_PLAGUE_CORPSE_DELAY / (1 SECONDS)] секунд вздувается", "раз в [HERETIC_PLAGUE_CORPSE_PULSE / (1 SECONDS)] секунд заражает", "через [HERETIC_PLAGUE_CORPSE_LIFETIME / (1 MINUTES)] минут"),
		/datum/eldritch_knowledge/spell/plague_miasma = list("За [HERETIC_PLAGUE_MIASMA_COST] Миазмы", "на [HERETIC_PLAGUE_MIASMA_TIME / (1 SECONDS)] секунд в [HERETIC_PLAGUE_MIASMA_RANGE] клетках", "получает [HERETIC_PLAGUE_MIASMA_BASE_DAMAGE] урона и ещё [HERETIC_PLAGUE_MIASMA_STAGE_DAMAGE] за стадию", "[HERETIC_PLAGUE_MIASMA_CLEAN_TOX] токсинов", "Каждые [HERETIC_PLAGUE_MIASMA_PULSE / (1 SECONDS)] секунды", "[HERETIC_PLAGUE_MIASMA_STAMINA] выносливости", "с шансом [HERETIC_PLAGUE_MIASMA_RAISE_CHANCE]%", "лечите [HERETIC_PLAGUE_MIASMA_HEAL]", "Перезарядка [HERETIC_PLAGUE_MIASMA_COOLDOWN / (1 SECONDS)] секунд", "ещё до [HERETIC_PLAGUE_MECH_CLOG_LINGER / (1 SECONDS)] секунд, ход, оборудование и манипуляторы вдвое медленнее"),
		/datum/eldritch_knowledge/final_eldritch/plague_final = list("Миазмы до [HERETIC_PLAGUE_ASCENDED_CAPACITY], сами прибывают раз в [HERETIC_PLAGUE_ASCENDED_REGEN / (1 SECONDS)] секунд", "носителей до [HERETIC_PLAGUE_HOSTS_ASCENDED], но не больше [HERETIC_PLAGUE_HOSTS_ASCENDED_SHARE * 100]% живых игроков", "В [HERETIC_PLAGUE_GROWTHS] общих отсеках", "раз в [HERETIC_PLAGUE_GROWTH_PULSE / (1 SECONDS)] секунд", "на [HERETIC_PLAGUE_GROWTH_RADIUS] клетки", "слабее на [HERETIC_PLAGUE_SWARM_PROJECTILE_CUT]%", "раз в [HERETIC_PLAGUE_SWARM_HEAL_PERIOD / (1 SECONDS)] секунд", "стадии [HERETIC_PLAGUE_HARVEST_STAGE]+ в [HERETIC_PLAGUE_HARVEST_RANGE] клетках получают [HERETIC_PLAGUE_HARVEST_DAMAGE] урона за стадию, вы лечите [HERETIC_PLAGUE_HARVEST_HEAL] за каждого, до [HERETIC_PLAGUE_HARVEST_HEAL_CAP]", "[HERETIC_PLAGUE_GROWTH_INTEGRITY] прочности", "от [HERETIC_PLAGUE_GROWTH_SPLASH] единиц - [HERETIC_PLAGUE_GROWTH_SPLASH_DAMAGE] урона", "за [HERETIC_PLAGUE_GROWTH_WITHER_TIME / (1 SECONDS)] секунд", "мехи вязнут [HERETIC_PLAGUE_HARVEST_CLOG_TIME / (1 SECONDS)] секунд"),
	)
	for(var/knowledge_type in expected)
		var/datum/eldritch_knowledge/knowledge = new knowledge_type
		var/text = "[knowledge.summary] [jointext(knowledge.details || list(), " ")] [jointext(knowledge.resource_rules || list(), " ")]"
		for(var/fragment in expected[knowledge_type])
			TEST_ASSERT(findtext(text, fragment), "[knowledge_type]: в кодексе есть «[fragment]».")
		qdel(knowledge)
	var/obj/effect/proc_holder/spell/self/heretic_plague/breath/breath = /obj/effect/proc_holder/spell/self/heretic_plague/breath
	for(var/fragment in list("на [HERETIC_PLAGUE_BREATH_RANGE] клетки", "[HERETIC_PLAGUE_BREATH_STAMINA] выносливости", "с шансом [HERETIC_PLAGUE_BREATH_RAISE_CHANCE]%", "не выше [HERETIC_PLAGUE_BREATH_RAISE_CAP]", "Перезарядка [HERETIC_PLAGUE_BREATH_COOLDOWN / (1 SECONDS)] секунд", "биокапюшон - с шансом [100 - HERETIC_PLAGUE_MASK_BLOCK]%"))
		TEST_ASSERT(findtext(initial(breath.desc), fragment), "Описание Чумного выдоха называет «[fragment]».")
	TEST_ASSERT_EQUAL("[heretic_plague_miasma_word(1)] [heretic_plague_miasma_word(2)] [heretic_plague_miasma_word(5)]", "Миазма Миазмы Миазм", "Миазмы склоняются по числу.")

/// Все стейты, звуки и предметы Мора существуют, предметы создаются и удаляются.
/datum/unit_test/heretic_plague_atoms/Run()
	var/list/sheets = list(
		HERETIC_PLAGUE_ICON = list("plague_blade", "plague_mask"),
		HERETIC_PLAGUE_FX_ICON = list("bubo_1", "bubo_2", "host_flies", "host_haze", "breath_cone", "cough_puff", "vomit_splat", "burst", "fever_flies", "fever_swirl", "mark", "vivisect", "pipes_swarm", "pipes_puff", "miasma_swell", "miasma_cloud", "contaminated", "mutation_flash", "harvest", "host_stage_1", "host_stage_2", "host_stage_3", "host_stage_4", "host_stage_5", "plague_p_fly", "plague_p_spore", "plague_p_drip"),
		HERETIC_PLAGUE_LARGE_ICON = list("growth", "growth_burning", "growth_withered"),
		'modular_bluemoon/icons/obj/heretic_plague_mask_worn.dmi' = list("plague_mask"),
		'modular_bluemoon/icons/obj/heretic_robes_plague_worn.dmi' = list("plague_armor", "plague_armor_t"),
		'modular_bluemoon/icons/obj/heretic_hoods_plague_worn.dmi' = list("plague_armor"),
		'modular_bluemoon/icons/obj/heretic_ascension_plague.dmi' = list("plague_aura_back", "plague_aura_front", "plague_aura_glow"),
		'modular_bluemoon/icons/effects/heretic_sky/plague.dmi' = list("presence", "plague_fog_far", "plague_fog_near"),
		'modular_bluemoon/icons/obj/heretic_alerts.dmi' = list("sigil_plague", "plague_hosts", "plague_fever", "plague_growths", "plague_sterile"),
		'modular_bluemoon/icons/obj/heretic_actions.dmi' = list("plague_breath", "plague_pipes", "plague_fever", "plague_strain", "plague_strain_pneumonic", "plague_strain_bubonic", "plague_strain_septic", "plague_mutation", "plague_miasma", "plague_harvest"),
		'modular_bluemoon/icons/obj/heretic_traces.dmi' = list("plague_trace"),
		HERETIC_MANSUS_RULES_ICON = list("plague_fog_warn", "plague_fog"),
	)
	for(var/sheet in sheets)
		var/list/states = icon_states(sheet)
		for(var/state in sheets[sheet])
			TEST_ASSERT(state in states, "Стейт [state] есть в [sheet].")
	for(var/kind in GLOB.heretic_plague_sounds)
		for(var/sound_file in GLOB.heretic_plague_sounds[kind])
			TEST_ASSERT(isfile(sound_file), "Звук Мора [kind] ([sound_file]) включён в ресурсы.")
	for(var/sound_type in list(/datum/sound_effect/heretic_plague_hit, /datum/sound_effect/heretic_plague_grasp, /datum/sound_effect/heretic_plague_cough))
		var/datum/sound_effect/effect = new sound_type
		TEST_ASSERT(length(effect.file_paths) >= 1, "Набор [sound_type] не пуст.")
		qdel(effect)
	var/datum/sound_effect/heretic_plague_hit/hits = new
	TEST_ASSERT(length(hits.file_paths) >= 2, "У Ланцета свой набор звуков удара.")
	qdel(hits)
	var/turf/spot = heretic_lead_test_spot(2, 2)
	for(var/atom_type in list(/obj/item/melee/sickly_blade/plague, /obj/item/clothing/mask/gas/heretic_plague, /obj/item/forbidden_book/plague))
		var/atom/movable/thing = new atom_type(spot)
		TEST_ASSERT(!QDELETED(thing), "[atom_type] создаётся.")
		qdel(thing)
		TEST_ASSERT(QDELETED(thing), "[atom_type] удаляется.")
