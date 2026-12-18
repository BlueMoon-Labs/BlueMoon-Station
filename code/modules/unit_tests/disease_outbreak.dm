/// Одна вспышка выдаёт нескольким пациентам копии общего активного воздушно-капельного штамма.
/datum/unit_test/disease_outbreak_shared_strain/Run()
	var/list/patients = list()
	for(var/i in 1 to 4)
		patients += allocate(/mob/living/carbon/human)
	var/datum/round_event/disease_outbreak/outbreak = new(FALSE)
	var/infected_count = outbreak.infect_candidates(patients, TRUE, 3)
	outbreak.kill()
	qdel(outbreak)
	TEST_ASSERT_EQUAL(infected_count, 3, "Вспышка не заразила запрошенное число пациентов")
	var/mob/living/carbon/human/first_patient = patients[1]
	var/datum/disease/advance/first_virus = first_patient.diseases[1]
	TEST_ASSERT(istype(first_virus), "Вспышка выдала обычную болезнь вместо усиленного штамма")
	for(var/i in 1 to 3)
		var/mob/living/carbon/human/patient = patients[i]
		TEST_ASSERT_EQUAL(length(patient.diseases), 1, "У пациента неверное число болезней")
		var/datum/disease/advance/virus = patient.diseases[1]
		TEST_ASSERT_EQUAL(virus.GetDiseaseID(), first_virus.GetDiseaseID(), "В одной вспышке разные штаммы")
		TEST_ASSERT_EQUAL(virus.cures[1], first_virus.cures[1], "В одной вспышке разные лекарства")
		TEST_ASSERT(!virus.carrier, "Первый пациент остался бессимптомным носителем")
		TEST_ASSERT_EQUAL(virus.stage, 2, "Болезнь не началась со второй стадии")
		TEST_ASSERT(virus.spread_flags & DISEASE_SPREAD_AIRBORNE, "Усиленный штамм не передаётся по воздуху")
		TEST_ASSERT(virus.properties["resistance"] >= 15 && virus.properties["stage_rate"] >= 8, "Штамм потерял усиления при копировании")
		TEST_ASSERT(length(virus.symptoms) >= 4 && length(virus.symptoms) <= VIRUS_SYMPTOM_LIMIT, "В штамме неверное число симптомов")
		TEST_ASSERT(!virus.strain_data["samosbor"], "Обычная вспышка получила метку заражения самосбором")
		if(i > 1)
			TEST_ASSERT_NOTEQUAL(virus, first_virus, "Пациенты делят один датум болезни")
	var/mob/living/carbon/human/spare_patient = patients[4]
	TEST_ASSERT(!length(spare_patient.diseases), "Вспышка превысила лимит первых пациентов")
	first_virus.cure(FALSE)
	var/mob/living/carbon/human/second_patient = patients[2]
	TEST_ASSERT_EQUAL(length(second_patient.diseases), 1, "Лечение одного пациента удалило болезнь у другого")

/// Иммунитет и неудачные заражения не расходуют число первых пациентов и не обрывают поиск.
/datum/unit_test/disease_outbreak_retries_failed_infections/Run()
	var/mob/living/carbon/human/immune = allocate(/mob/living/carbon/human)
	ADD_TRAIT(immune, TRAIT_VIRUSIMMUNE, TRAIT_SOURCE_UNIT_TESTS)
	var/mob/living/carbon/human/resistant = allocate(/mob/living/carbon/human)
	var/datum/disease/brainrot/probe = new
	resistant.disease_resistances |= probe.GetDiseaseID()
	qdel(probe)
	var/mob/living/carbon/human/already_sick = allocate(/mob/living/carbon/human)
	var/datum/disease/advance/cold/cold = new
	already_sick.ForceContractDisease(cold, FALSE, TRUE)
	var/mob/living/carbon/human/first = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/second = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/spare = allocate(/mob/living/carbon/human)
	var/datum/round_event/disease_outbreak/outbreak = new(FALSE)
	outbreak.virus_type = /datum/disease/brainrot
	var/infected_count = outbreak.infect_candidates(list(immune, resistant, already_sick, first, second, spare), FALSE, 2)
	outbreak.kill()
	qdel(outbreak)
	TEST_ASSERT_EQUAL(infected_count, 2, "Отказ заражения прервал вспышку или израсходовал лимит")
	TEST_ASSERT(!length(immune.diseases) && !length(resistant.diseases), "Вспышка обошла иммунитет")
	TEST_ASSERT_EQUAL(already_sick.diseases[1], cold, "Вспышка подменила существующую болезнь")
	TEST_ASSERT_EQUAL(length(first.diseases), 1, "Поиск не дошёл до первого восприимчивого пациента")
	TEST_ASSERT_EQUAL(length(second.diseases), 1, "Поиск не дошёл до второго восприимчивого пациента")
	var/datum/disease/first_virus = first.diseases[1]
	TEST_ASSERT(istype(first_virus, /datum/disease/brainrot), "Явно заданный тип болезни был подменён")
	TEST_ASSERT(!first_virus.carrier && first_virus.stage == 2, "Обычная болезнь осталась бессимптомной")
	TEST_ASSERT(!length(spare.diseases), "Вспышка заразила лишнего пациента")
