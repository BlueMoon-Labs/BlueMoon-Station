/// Передача и пересчёт болезни не должны терять усиления или смешивать её с обычным штаммом.
/datum/unit_test/samosbor_disease_generation/Run()
	for(var/iteration in 1 to 16)
		var/count = 4 + iteration % 3
		var/datum/disease/advance/random/samosbor/virus = new(TRUE, count)
		TEST_ASSERT_EQUAL(length(virus.symptoms), count, "Самосбор получил неверное число симптомов")
		var/has_dangerous_symptom = FALSE
		var/list/seen_types = list()
		for(var/datum/symptom/symptom as anything in virus.symptoms)
			TEST_ASSERT(symptom.severity >= 1, "Вредная болезнь получила полезный симптом [symptom.name]")
			TEST_ASSERT(!seen_types[symptom.type], "Симптом [symptom.name] выпал дважды")
			seen_types[symptom.type] = TRUE
			if(symptom.severity >= 4)
				has_dangerous_symptom = TRUE
		TEST_ASSERT(has_dangerous_symptom, "Генератор не гарантировал тяжёлый симптом")
		var/original_id = virus.GetDiseaseID()
		var/datum/disease/advance/transmitted = virus.Copy()
		qdel(virus)
		transmitted.Refresh()
		TEST_ASSERT_EQUAL(transmitted.GetDiseaseID(), original_id, "Передача или Refresh() изменили штамм")
		TEST_ASSERT(transmitted.strain_data["samosbor"], "Переданная болезнь потеряла происхождение")
		TEST_ASSERT(transmitted.properties["resistance"] >= 15, "Копия потеряла стойкость для приступов кашля")
		TEST_ASSERT(transmitted.properties["stage_rate"] >= 8, "Копия потеряла скорость стадий")
		TEST_ASSERT(transmitted.properties["transmittable"] >= 8, "Копия потеряла заразность")
		var/datum/disease/advance/ordinary = transmitted.Copy()
		ordinary.property_minimums = list()
		ordinary.Refresh()
		TEST_ASSERT_NOTEQUAL(ordinary.GetDiseaseID(), original_id, "Обычная и усиленная болезни делят архив и иммунитет")
		qdel(ordinary)
		qdel(transmitted)

/// Перцовый эффект проверяется на открытом лице, отдельно закрытых глазах/рте и полной защите.
/datum/unit_test/samosbor_pepperspray_effects/Run()
	var/datum/reagent/consumable/condensedcapsaicin/pepper = GLOB.chemical_reagents_list[/datum/reagent/consumable/condensedcapsaicin]
	var/datum/reagent/samosbor/mist = GLOB.chemical_reagents_list[/datum/reagent/samosbor]
	for(var/protection in 0 to 3)
		var/mob/living/carbon/human/expected = allocate(/mob/living/carbon/human)
		var/mob/living/carbon/human/actual = allocate(/mob/living/carbon/human)
		for(var/mob/living/carbon/human/victim as anything in list(expected, actual))
			if(protection & 1)
				var/obj/item/clothing/mask/breath/mask = allocate(/obj/item/clothing/mask/breath)
				mask.flags_cover = MASKCOVERSMOUTH
				victim.equip_to_slot_if_possible(mask, ITEM_SLOT_MASK)
			if(protection & 2)
				var/obj/item/clothing/glasses/glasses = allocate(/obj/item/clothing/glasses)
				glasses.flash_protect = 2
				victim.equip_to_slot_if_possible(glasses, ITEM_SLOT_EYES)
		pepper.reaction_mob(expected, TOUCH, 5)
		mist.reaction_mob(actual, TOUCH, 5)
		TEST_ASSERT_EQUAL(actual.eye_blind, expected.eye_blind, "Ослепление отличается от перцовки при защите [protection]")
		TEST_ASSERT_EQUAL(actual.eye_blurry, expected.eye_blurry, "Размытие отличается от перцовки при защите [protection]")
		TEST_ASSERT_EQUAL(actual.confused, expected.confused, "Спутанность отличается от перцовки при защите [protection]")
		TEST_ASSERT_EQUAL(actual.damageoverlaytemp, expected.damageoverlaytemp, "Эффект боли отличается от перцовки при защите [protection]")
		TEST_ASSERT(abs(actual.AmountParalyzed() - expected.AmountParalyzed()) <= world.tick_lag, "Паралич отличается от перцовки")
		TEST_ASSERT(!length(actual.diseases), "Касание тумана заразило без вдыхания")

/// Заражает именно вдыхание: защита, баллон, отсутствие дыхания и иммунитет учитываются отдельно.
/datum/unit_test/samosbor_smoke_infection/Run()
	var/obj/effect/particle_effect/smoke/chem/samosbor/smoke = allocate(/obj/effect/particle_effect/smoke/chem/samosbor)
	smoke.reagents.add_reagent(/datum/reagent/samosbor, 100)
	var/mob/living/carbon/human/exposed = allocate(/mob/living/carbon/human)
	TEST_ASSERT(smoke.smoke_mob(exposed), "Незащищённый человек не вдохнул дым")
	TEST_ASSERT_EQUAL(length(exposed.diseases), 1, "Вдох не заразил одной болезнью")
	var/datum/disease/infection = exposed.diseases[1]
	TEST_ASSERT(infection.strain_data["samosbor"], "Вдох выдал обычную болезнь")
	exposed.smoke_delay = 0
	smoke.smoke_mob(exposed)
	TEST_ASSERT_EQUAL(length(exposed.diseases), 1, "Повторный вдох выдал дополнительный штамм")

	var/mob/living/carbon/human/masked = allocate(/mob/living/carbon/human)
	var/obj/item/clothing/mask/gas/mask = allocate(/obj/item/clothing/mask/gas)
	masked.equip_to_slot_if_possible(mask, ITEM_SLOT_MASK)
	TEST_ASSERT(!smoke.smoke_mob(masked) && !length(masked.diseases), "Противогаз не защитил от заражения дымом")
	var/mob/living/carbon/human/tanked = allocate(/mob/living/carbon/human)
	tanked.internal = allocate(/obj/item/tank/internals/oxygen)
	TEST_ASSERT(!smoke.smoke_mob(tanked) && !length(tanked.diseases), "Внутренний баллон не защитил от заражения")
	var/mob/living/carbon/human/not_breathing = allocate(/mob/living/carbon/human)
	ADD_TRAIT(not_breathing, TRAIT_NOBREATH, TRAIT_SOURCE_UNIT_TESTS)
	TEST_ASSERT(!smoke.smoke_mob(not_breathing) && !length(not_breathing.diseases), "Не дышащий человек заразился")
	var/mob/living/carbon/human/immune = allocate(/mob/living/carbon/human)
	ADD_TRAIT(immune, TRAIT_VIRUSIMMUNE, TRAIT_SOURCE_UNIT_TESTS)
	smoke.smoke_mob(immune)
	TEST_ASSERT(!length(immune.diseases), "Дым обошёл иммунитет к вирусам")

/// Пороги из описания кашля должны работать и сбрасываться после изменения болезни.
/datum/unit_test/samosbor_cough_thresholds/Run()
	var/datum/disease/advance/flu/virus = new
	var/datum/symptom/cough/cough = virus.symptoms[1]
	virus.spread_flags = DISEASE_SPREAD_BLOOD | DISEASE_SPREAD_AIRBORNE
	var/original_spread = virus.spread_flags
	virus.properties["resistance"] = 10
	virus.properties["stage_rate"] = 5
	virus.properties["transmittable"] = 6
	cough.Start(virus)
	TEST_ASSERT_EQUAL(cough.power, 1, "Кашель роняет предметы до стойкости 11")
	TEST_ASSERT(!cough.infective, "Кашель заражает до заразности 7")
	TEST_ASSERT_EQUAL(virus.spread_flags, original_spread, "Проверка кашля изменила пути передачи болезни")
	virus.properties["resistance"] = 11
	cough.Start(virus)
	TEST_ASSERT_EQUAL(cough.power, 1.5, "Стойкость 11 не усилила кашель")
	virus.properties["resistance"] = 15
	virus.properties["stage_rate"] = 6
	virus.properties["transmittable"] = 7
	cough.Start(virus)
	TEST_ASSERT_EQUAL(cough.power, 2, "Стойкость 15 не включила приступы кашля")
	TEST_ASSERT_EQUAL(cough.symptom_delay_max, 10, "Скорость стадий 6 не ускорила кашель")
	TEST_ASSERT(cough.infective, "Заразность 7 не включила передачу кашлем")
	virus.properties["resistance"] = 10
	virus.properties["stage_rate"] = 5
	virus.properties["transmittable"] = 6
	cough.Start(virus)
	TEST_ASSERT_EQUAL(cough.power, 1, "Ослабленный вирус сохранил приступы кашля")
	TEST_ASSERT_EQUAL(cough.symptom_delay_max, 15, "Ослабленный вирус сохранил частый кашель")
	TEST_ASSERT(!cough.infective, "Ослабленный вирус сохранил передачу кашлем")
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	var/obj/item/screwdriver/tool = allocate(/obj/item/screwdriver)
	TEST_ASSERT(victim.put_in_active_hand(tool), "Не удалось выдать предмет для проверки кашля")
	virus.infect(victim, make_copy = FALSE)
	virus.stage = 4
	cough.next_activation = 0
	cough.Activate(virus)
	TEST_ASSERT_EQUAL(victim.get_active_held_item(), tool, "Кашель выбил предмет до стойкости 11")
	virus.properties["resistance"] = 11
	cough.Start(virus)
	cough.next_activation = 0
	cough.Activate(virus)
	TEST_ASSERT_EQUAL(tool.loc, get_turf(victim), "При стойкости 11 кашель не выбил мелкий предмет")
	qdel(virus)
