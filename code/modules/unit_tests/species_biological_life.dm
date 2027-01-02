/datum/unit_test/species_biological_life
	abstract_type = /datum/unit_test/species_biological_life

/datum/unit_test/species_biological_life/jelly_recovery_reentry
	abstract_type = /datum/unit_test/species_biological_life/jelly_recovery_reentry
	var/interruption_signal = COMSIG_CARBON_UPDATEHEALTH
	var/recovery_started = FALSE
	var/changes = 0
	var/blood_after_change
	var/nutrition_after_change
	var/limbs_after_change

/datum/unit_test/species_biological_life/jelly_recovery_reentry/health

/datum/unit_test/species_biological_life/jelly_recovery_reentry/nutrition
	interruption_signal = COMSIG_CARBON_ADJUST_NUTRITION

/datum/unit_test/species_biological_life/jelly_recovery_reentry/proc/on_recovery(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	recovery_started = TRUE

/datum/unit_test/species_biological_life/jelly_recovery_reentry/proc/change_form(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	if(!recovery_started)
		return
	UnregisterSignal(body, interruption_signal)
	body.set_species(/datum/species/human)
	changes++
	body.blood_volume = BLOOD_VOLUME_BAD / 2
	body.nutrition = NUTRITION_LEVEL_WELL_FED
	blood_after_change = body.blood_volume
	nutrition_after_change = body.nutrition
	limbs_after_change = length(body.bodyparts)
	if(interruption_signal == COMSIG_CARBON_ADJUST_NUTRITION)
		return COMPONENT_NUTRITION_BLOCKED

/datum/unit_test/species_biological_life/jelly_recovery_reentry/Run()
	for(var/full_cycle in list(FALSE, TRUE))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(/datum/species/jelly)
		// Малокровие делает остаточное списание желе наблюдаемым после сигнала питания.
		var/datum/quirk/blooddeficiency/deficiency = allocate(/datum/quirk/blooddeficiency, body, FALSE, FALSE)
		TEST_ASSERT(body.has_quirk(/datum/quirk/blooddeficiency) && deficiency.quirk_holder == body, "Не удалось подготовить малокровие контрольного желе.")
		body.blood_volume = interruption_signal == COMSIG_CARBON_UPDATEHEALTH ? 0 : BLOOD_VOLUME_BAD / 2
		body.integrating_blood = 0
		body.nutrition = NUTRITION_LEVEL_WELL_FED
		var/changes_before = changes
		recovery_started = FALSE
		RegisterSignal(body, COMSIG_CARBON_BLOOD_RECOVERY, PROC_REF(on_recovery))
		RegisterSignal(body, interruption_signal, PROC_REF(change_form))
		if(full_cycle)
			TEST_ASSERT(!body.BiologicalLife(2, 1), "После смены формы внутри восстановления желе старый биологический цикл завершился успешно.")
		else
			body.dispatch_life_function(COMSIG_CARBON_BLOOD_RECOVERY, 2, 1)
		UnregisterSignal(body, COMSIG_CARBON_BLOOD_RECOVERY)
		UnregisterSignal(body, interruption_signal)
		TEST_ASSERT(recovery_started && changes == changes_before + 1 && is_species(body, /datum/species/human), "Восстановление желе не выполнило однократную смену вида внутри [interruption_signal].")
		TEST_ASSERT_EQUAL(body.blood_volume, blood_after_change, "Прежнее желе изменило кровь новой формы после [interruption_signal].")
		TEST_ASSERT_EQUAL(body.nutrition, nutrition_after_change, "Прежнее желе потратило питание новой формы после [interruption_signal].")
		TEST_ASSERT_EQUAL(length(body.bodyparts), limbs_after_change, "Прежнее желе поглотило конечность новой формы после [interruption_signal].")

/datum/biology/carbon/test_stage_registration
	var/list/stage_calls = list()

/datum/biology/carbon/test_stage_registration/process_organ_stage(mob/living/body, stage, delta_time, times_fired, datum/biological_tick/tick)
	stage_calls[stage]++
	return ..()

/datum/unit_test/species_biological_life/empty_stages/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/biology/carbon/test_stage_registration/biology = allocate(/datum/biology/carbon/test_stage_registration)
	var/datum/biological_tick/tick = allocate(/datum/biological_tick, body)
	TEST_ASSERT(biology.run_biological_tick(body, 2, 1, tick), "Пустая необязательная стадия прервала биологический цикл.")
	TEST_ASSERT(!biology.stage_calls[COMSIG_CARBON_BRAIN_TRAUMAS], "Координатор вызвал пустую стадию травм без подписчиков и обработчика отсутствия.")
	var/datum/unit_test_signal_listener/observer = allocate(/datum/unit_test_signal_listener)
	observer.RegisterSignal(body, COMSIG_CARBON_BRAIN_TRAUMAS, TYPE_PROC_REF(/datum/unit_test_signal_listener, receive))
	TEST_ASSERT(biology.run_biological_tick(body, 2, 2, tick), "Подключение необязательной стадии прервало биологический цикл.")
	TEST_ASSERT_EQUAL(biology.stage_calls[COMSIG_CARBON_BRAIN_TRAUMAS], 1, "Новый подписчик не включил стадию на следующем цикле.")
	observer.UnregisterSignal(body, COMSIG_CARBON_BRAIN_TRAUMAS)
	TEST_ASSERT(biology.run_biological_tick(body, 2, 3, tick), "Отключение необязательной стадии прервало биологический цикл.")
	TEST_ASSERT_EQUAL(biology.stage_calls[COMSIG_CARBON_BRAIN_TRAUMAS], 1, "После снятия подписчика пустая стадия продолжила вызываться.")

#define TEST_SINGLE_LIFE_STAGE "test_single_life_function"

/obj/item/organ/test_single_life_function
	name = "test single life function"
	slot = "test_single_life_function"
	life_functions = list(TEST_SINGLE_LIFE_STAGE = PROC_REF(perform))
	var/ready = TRUE
	var/answer = 17
	var/calls = 0
	var/readiness_action
	var/perform_action
	var/nested_result
	var/datum/last_subject
	var/last_seconds
	var/last_fire

/obj/item/organ/test_single_life_function/can_perform_life_function(mob/living/carbon/body, function_signal, datum/subject)
	switch(readiness_action)
		if("remove")
			Remove(TRUE)
			return TRUE
		if("unregister")
			UnregisterSignal(body, TEST_SINGLE_LIFE_STAGE)
			return TRUE
		if("delete")
			qdel(src)
			return TRUE
		if("delete_body")
			qdel(body)
			return TRUE
		if("layout")
			body.dna.species.set_organ_socket(ORGAN_SLOT_APPENDIX, null)
			return TRUE
		if("nested")
			readiness_action = null
			nested_result = body.dispatch_life_function(function_signal, 2, 5, LIFE_FUNCTION_QUERY, subject)
	return ready && ..()

/obj/item/organ/test_single_life_function/proc/perform(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/subject)
	calls++
	last_subject = subject
	last_seconds = delta_time
	last_fire = times_fired
	if(perform_action == "unregister")
		UnregisterSignal(body, TEST_SINGLE_LIFE_STAGE)
	return answer

/obj/item/organ/test_single_life_function/proc/offer_dynamic(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/life_function/request, datum/subject)
	SIGNAL_HANDLER
	request.offer(src, PROC_REF(perform_dynamic), slot)

/obj/item/organ/test_single_life_function/proc/perform_dynamic(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/subject)
	return 29

/obj/item/organ/test_single_life_function/Destroy()
	last_subject = null
	return ..()

// Один и тот же контракт выполняется напрямую и через рассылку с независимым наблюдателем.
/datum/unit_test/species_biological_life/single_function/Run()
	for(var/with_observer in list(FALSE, TRUE))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		var/obj/item/organ/test_single_life_function/organ = allocate(/obj/item/organ/test_single_life_function)
		var/datum/unit_test_signal_listener/observer = allocate(/datum/unit_test_signal_listener)
		TEST_ASSERT(organ.Insert(body), "Не удалось установить исполнителя жизненной функции.")
		if(with_observer)
			observer.RegisterSignal(body, TEST_SINGLE_LIFE_STAGE, TYPE_PROC_REF(/datum/unit_test_signal_listener, receive))
		var/datum/life_function/previous_request = body.life_request
		TEST_ASSERT(body.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 3, LIFE_FUNCTION_CHECK, observer) && !organ.calls, "Пассивная проверка выполнила функцию или потеряла исполнителя.")
		TEST_ASSERT_EQUAL(body.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 3, LIFE_FUNCTION_QUERY, observer), 17, "Запрос потерял ответ единственного исполнителя.")
		TEST_ASSERT(organ.calls == 1 && organ.last_subject == observer && organ.last_seconds == 2 && organ.last_fire == 3, "Исполнитель получил неверные аргументы или повторный вызов.")
		organ.answer = FALSE
		TEST_ASSERT(!body.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 4, LIFE_FUNCTION_FILTER) && organ.calls == 2, "Фильтр потерял отрицательный результат исполнителя.")
		organ.ready = FALSE
		TEST_ASSERT(!body.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 4, LIFE_FUNCTION_CHECK) && organ.calls == 2, "Неготовый исполнитель прошёл пассивную проверку.")
		organ.ready = TRUE
		organ.answer = 17
		organ.readiness_action = "nested"
		TEST_ASSERT_EQUAL(body.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 6, LIFE_FUNCTION_QUERY, observer), 17, "Вложенная проверка испортила внешний ответ.")
		TEST_ASSERT(organ.nested_result == 17 && organ.calls == 4 && organ.last_fire == 6, "Вложенная функция потеряла отдельный вызов или аргументы.")
		if(!with_observer)
			TEST_ASSERT(body.life_request == previous_request && !body.nested_life_request, "Декларативный одиночный вызов создал промежуточную заявку.")
		organ.signal_enabled = FALSE
		TEST_ASSERT(!body.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 7, LIFE_FUNCTION_CHECK), "Отключённый исполнитель продолжил работу.")
		organ.signal_enabled = TRUE
		organ.perform_action = "unregister"
		TEST_ASSERT_NULL(body.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 8, LIFE_FUNCTION_QUERY), "Ответ сохранился после снятия подписки в исполнителе.")
		TEST_ASSERT_EQUAL(organ.calls, 5, "Самоотключение повторило или потеряло вызов.")
		organ.RegisterSignal(body, TEST_SINGLE_LIFE_STAGE, TYPE_PROC_REF(/obj/item/organ/test_single_life_function, offer_dynamic))
		TEST_ASSERT_EQUAL(body.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 9, LIFE_FUNCTION_QUERY), 29, "Декларация перехватила заменённый динамический обработчик.")
		organ.Remove(TRUE)
		TEST_ASSERT(!body.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 10, LIFE_FUNCTION_CHECK), "Извлечённый исполнитель сохранил функцию.")

/datum/unit_test/species_biological_life/single_function_interrupted/Run()
	for(var/with_observer in list(FALSE, TRUE))
		for(var/action in list("remove", "unregister", "delete", "delete_body", "layout"))
			var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
			var/obj/item/organ/test_single_life_function/organ = allocate(/obj/item/organ/test_single_life_function)
			TEST_ASSERT(organ.Insert(body), "Не удалось подготовить прерываемого исполнителя.")
			if(with_observer)
				var/datum/unit_test_signal_listener/observer = allocate(/datum/unit_test_signal_listener)
				observer.RegisterSignal(body, TEST_SINGLE_LIFE_STAGE, TYPE_PROC_REF(/datum/unit_test_signal_listener, receive))
			organ.readiness_action = action
			TEST_ASSERT_NULL(body.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 1, LIFE_FUNCTION_QUERY), "Прерванный запрос [action] вернул ответ.")
			TEST_ASSERT_EQUAL(organ.calls, 0, "Исполнитель отработал после прерывания [action] в проверке готовности.")

// Смена единственного исполнителя, конкуренция и пересадка используют актуальные регистрации тела.
/datum/unit_test/species_biological_life/registered_functions/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	var/obj/item/organ/test_single_life_function/first = allocate(/obj/item/organ/test_single_life_function)
	var/obj/item/organ/test_single_life_function/second = allocate(/obj/item/organ/test_single_life_function)
	first.slot = "test_a"
	second.slot = "test_b"
	second.answer = 23
	first.life_functions = first.life_functions.Copy()
	TEST_ASSERT(first.Insert(body) && second.Insert(body), "Не удалось установить конкурирующих исполнителей.")
	TEST_ASSERT_EQUAL(body.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 1, LIFE_FUNCTION_QUERY), 17, "Конкуренция деклараций изменила приоритет мест.")
	first.Remove(TRUE)
	TEST_ASSERT_EQUAL(body.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 2, LIFE_FUNCTION_QUERY), 23, "После извлечения победителя оставшаяся декларация потеряна.")
	TEST_ASSERT(first.Insert(recipient), "Не удалось пересадить исполнителя другому телу.")
	TEST_ASSERT_EQUAL(recipient.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 3, LIFE_FUNCTION_QUERY), 17, "Пересадка потеряла процедуру исполнителя.")
	first.life_functions[TEST_SINGLE_LIFE_STAGE] = TYPE_PROC_REF(/obj/item/organ/test_single_life_function, perform_dynamic)
	TEST_ASSERT_EQUAL(recipient.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 4, LIFE_FUNCTION_QUERY), 29, "Привязка сохранила устаревшую процедуру декларации.")
	TEST_ASSERT_EQUAL(body.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 5, LIFE_FUNCTION_QUERY), 23, "Пересадка изменила независимого исполнителя прежнего тела.")
	second.Remove(TRUE)
	first.Remove(TRUE)
	TEST_ASSERT(!body.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 6, LIFE_FUNCTION_CHECK) && !recipient.dispatch_life_function(TEST_SINGLE_LIFE_STAGE, 2, 6, LIFE_FUNCTION_CHECK), "После извлечения последнего исполнителя сохранилась функция.")
	TEST_ASSERT(!body.life_function_bindings?[TEST_SINGLE_LIFE_STAGE] && !recipient.life_function_bindings?[TEST_SINGLE_LIFE_STAGE], "Извлечение сохранило декларации удалённых исполнителей.")

/datum/unit_test/species_biological_life/registered_stage_interrupted/Run()
	for(var/with_observer in list(FALSE, TRUE))
		for(var/action in list("remove", "unregister", "delete", "delete_body", "layout"))
			var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
			var/obj/item/organ/test_single_life_function/organ = allocate(/obj/item/organ/test_single_life_function)
			TEST_ASSERT(organ.Insert(body), "Не удалось установить исполнителя органной стадии.")
			if(with_observer)
				var/datum/unit_test_signal_listener/observer = allocate(/datum/unit_test_signal_listener)
				observer.RegisterSignal(body, TEST_SINGLE_LIFE_STAGE, TYPE_PROC_REF(/datum/unit_test_signal_listener, receive))
			var/datum/biological_tick/tick = allocate(/datum/biological_tick, body)
			organ.readiness_action = action
			GLOB.default_carbon_biology.process_organ_stage(body, TEST_SINGLE_LIFE_STAGE, 2, 1, tick)
			TEST_ASSERT_EQUAL(organ.calls, 0, "Органная стадия исполнила функцию после прерывания [action].")

#undef TEST_SINGLE_LIFE_STAGE

#define TEST_ABSENT_ORGAN_SLOT "test_biological_absent_organ"
#define TEST_ABSENT_ORGAN_STAGE "test_biological_absent_stage"
#define TEST_ABSENT_ORGAN_CALLED "test_biological_absent_called"

/obj/item/organ/test_absent_biological_life
	name = "test absent biological organ"
	slot = TEST_ABSENT_ORGAN_SLOT
	processes_on_life = FALSE
	absence_stage = TEST_ABSENT_ORGAN_STAGE
	absence_handler = /obj/item/organ/test_absent_biological_life/proc/process_absence

/obj/item/organ/test_absent_biological_life/on_life(seconds, times_fired, processed = NONE)
	return

/obj/item/organ/test_absent_biological_life/proc/process_absence(mob/living/carbon/body, seconds, times_fired, function_signal, datum/biological_tick/tick)
	SEND_SIGNAL(body, TEST_ABSENT_ORGAN_CALLED, src, tick)

/datum/unit_test/species_biological_life/liver_failure/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/liver/liver = body.getorganslot(ORGAN_SLOT_LIVER)
	TEST_ASSERT_NOTNULL(liver, "У контрольного человека отсутствует печень.")
	var/datum/biological_tick/tick = allocate(/datum/biological_tick, body)
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_LIVER_FAILURE, 2, 1, tick)
	TEST_ASSERT_EQUAL(body.getToxLoss(), 0, "Исправная установленная печень вызвала недостаточность.")
	liver.organ_flags |= ORGAN_FAILING
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_LIVER_FAILURE, 2, 2, tick)
	TEST_ASSERT_EQUAL(body.getToxLoss(), 4, "Отказавшая установленная печень должна наносить ровно 4 токсического урона за стадию.")
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_LIVER_FAILURE, 2, 3, tick)
	TEST_ASSERT_EQUAL(body.getToxLoss(), 8, "Физический обработчик недостаточности пропущен либо продублирован обработчиком отсутствия.")
	liver.Remove(TRUE)
	allocated += liver
	TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_LIVER), "Не удалось извлечь контрольную печень.")
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_LIVER_FAILURE, 2, 4, tick)
	TEST_ASSERT_EQUAL(body.getToxLoss(), 12, "Отсутствующая штатная печень не дала ровно 4 токсического урона.")
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_LIVER_FAILURE, 2, 5, tick)
	TEST_ASSERT_EQUAL(body.getToxLoss(), 16, "Обработчик отсутствия печени должен работать на каждой стадии.")

/datum/unit_test/species_biological_life/liver_failure_guards/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/liver/liver = body.getorganslot(ORGAN_SLOT_LIVER)
	TEST_ASSERT_NOTNULL(liver, "У контрольного человека отсутствует печень.")
	liver.organ_flags |= ORGAN_FAILING
	var/datum/biological_tick/tick = allocate(/datum/biological_tick, body)
	ADD_TRAIT(body, TRAIT_STABLELIVER, TRAIT_SOURCE_UNIT_TESTS)
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_LIVER_FAILURE, 2, 1, tick)
	TEST_ASSERT_EQUAL(body.getToxLoss(), 0, "Стабильная печень не защитила от недостаточности установленного органа.")
	liver.Remove(TRUE)
	allocated += liver
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_LIVER_FAILURE, 2, 2, tick)
	TEST_ASSERT_EQUAL(body.getToxLoss(), 0, "Стабильная печень не защитила при отсутствии органа.")
	REMOVE_TRAIT(body, TRAIT_STABLELIVER, TRAIT_SOURCE_UNIT_TESTS)
	tick.processed |= ORGAN_TICK_METABOLIZED
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_LIVER_FAILURE, 2, 3, tick)
	TEST_ASSERT_EQUAL(body.getToxLoss(), 0, "Замещённый обмен веществ не подавил повторную обработку отсутствующей печени.")
	TEST_ASSERT(liver.Insert(body), "Не удалось вернуть отказавшую печень.")
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_LIVER_FAILURE, 2, 4, tick)
	TEST_ASSERT_EQUAL(body.getToxLoss(), 0, "Замещённый обмен веществ не подавил физический обработчик отказавшей печени.")
	liver.Remove(TRUE)
	tick.processed = NONE
	body.dna.species.set_organ_socket(ORGAN_SLOT_LIVER, null)
	var/datum/biological_tick/without_liver = allocate(/datum/biological_tick, body)
	TEST_ASSERT(!body.dna.species.resolve_organ_type(ORGAN_SLOT_LIVER), "Контрольная анатомия по-прежнему требует печень.")
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_LIVER_FAILURE, 2, 5, without_liver)
	TEST_ASSERT_EQUAL(body.getToxLoss(), 0, "Анатомия без печени получила чужую недостаточность.")
	TEST_ASSERT(liver.Insert(body) && (liver.organ_flags & ORGAN_FAILING), "Не удалось пересадить отказавшую печень телу без штатной печени.")
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_LIVER_FAILURE, 2, 6, without_liver)
	TEST_ASSERT_EQUAL(body.getToxLoss(), 0, "Отказ пересаженной печени вызвал недостаточность у тела, которому она не требуется.")
	liver.Remove(TRUE)

/datum/unit_test/species_biological_life/absent_organ_contract
	var/absence_calls = 0
	var/non_null_sources = 0
	var/valid_calls = 0

/datum/unit_test/species_biological_life/absent_organ_contract/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	RegisterSignal(body, TEST_ABSENT_ORGAN_CALLED, PROC_REF(observe_absence))
	var/datum/biological_tick/original = allocate(/datum/biological_tick, body)
	GLOB.default_carbon_biology.process_organ_stage(body, TEST_ABSENT_ORGAN_STAGE, 2, 1, original)
	TEST_ASSERT_EQUAL(absence_calls, 0, "Обработчик типа запущен без его сокета в анатомии тела.")
	var/datum/organ_socket/organ/socket = allocate(/datum/organ_socket/organ, /obj/item/organ/test_absent_biological_life)
	body.dna.species.set_organ_socket(TEST_ABSENT_ORGAN_SLOT, socket, BODY_ZONE_CHEST)
	TEST_ASSERT(!original.valid(), "Изменение индивидуальной анатомии не инвалидировало старый тик.")
	GLOB.default_carbon_biology.process_organ_stage(body, TEST_ABSENT_ORGAN_STAGE, 2, 2, original)
	TEST_ASSERT_EQUAL(absence_calls, 0, "Старый тик обработал отсутствующий орган новой анатомии.")
	var/datum/biological_tick/current = allocate(/datum/biological_tick, body)
	var/organs_before = length(body.internal_organs)
	var/list/functions = body.dna.species.absent_organ_functions[TEST_ABSENT_ORGAN_STAGE]
	TEST_ASSERT(functions?[TEST_ABSENT_ORGAN_SLOT] == /obj/item/organ/test_absent_biological_life/proc/process_absence, "Индекс анатомии потерял статический обработчик отсутствия органа. Индекс: [json_encode(body.dna.species.absent_organ_functions)].")
	GLOB.default_carbon_biology.process_organ_stage(body, TEST_ABSENT_ORGAN_STAGE, 2, 3, current)
	TEST_ASSERT_EQUAL(absence_calls, 1, "Обработчик отсутствия должен вызываться ровно один раз.")
	TEST_ASSERT_EQUAL(non_null_sources, 0, "Обработчик отсутствия должен вызываться с src = null.")
	TEST_ASSERT_EQUAL(valid_calls, 1, "Обработчик отсутствия получил неактуальный ожидаемый слот.")
	TEST_ASSERT(length(body.internal_organs) == organs_before && !body.get_anatomy_item(TEST_ABSENT_ORGAN_SLOT), "Обработка отсутствия установила подставной физический орган.")
	var/obj/item/organ/test_absent_biological_life/installed = allocate(/obj/item/organ/test_absent_biological_life)
	TEST_ASSERT(installed.Insert(body), "Не удалось занять контрольный сокет настоящим органом.")
	GLOB.default_carbon_biology.process_organ_stage(body, TEST_ABSENT_ORGAN_STAGE, 2, 4, current)
	TEST_ASSERT_EQUAL(absence_calls, 1, "Занятый физическим органом сокет обрабатывается как отсутствующий.")
	installed.Remove(TRUE)
	body.dna.species.set_organ_socket(TEST_ABSENT_ORGAN_SLOT, null)
	GLOB.default_carbon_biology.process_organ_stage(body, TEST_ABSENT_ORGAN_STAGE, 2, 5, current)
	var/datum/biological_tick/without_slot = allocate(/datum/biological_tick, body)
	GLOB.default_carbon_biology.process_organ_stage(body, TEST_ABSENT_ORGAN_STAGE, 2, 6, without_slot)
	TEST_ASSERT_EQUAL(absence_calls, 1, "Удаление сокета сохранило обработчик прежней анатомии.")

/datum/unit_test/species_biological_life/absent_organ_contract/proc/observe_absence(mob/living/carbon/body, obj/item/organ/source, datum/biological_tick/tick)
	SIGNAL_HANDLER
	absence_calls++
	if(source)
		non_null_sources++
	if(tick.body == body && tick.valid_organ_context(null, TEST_ABSENT_ORGAN_SLOT))
		valid_calls++

/datum/unit_test/species_biological_life/heart_failure/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/heart/heart = body.getorganslot(ORGAN_SLOT_HEART)
	TEST_ASSERT_NOTNULL(heart, "У контрольного человека отсутствует сердце.")
	var/datum/biological_tick/tick = allocate(/datum/biological_tick, body)
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_HEARTBEAT, 2, 1, tick)
	TEST_ASSERT(body.getOxyLoss() == 0 && body.getBruteLoss() == 0, "Работающее сердце нанесло урон остановки кровообращения.")
	heart.Stop()
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_HEARTBEAT, 2, 2, tick)
	TEST_ASSERT(body.getOxyLoss() == 8 && abs(body.getBruteLoss() - 2) < 0.0001, "Остановленное сердце должно наносить ровно 8 кислородного и 2 физического урона.")
	heart.Remove(TRUE)
	allocated += heart
	TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_HEART), "Не удалось извлечь остановленное сердце.")
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_HEARTBEAT, 2, 3, tick)
	TEST_ASSERT(body.getOxyLoss() == 16 && abs(body.getBruteLoss() - 4) < 0.0001, "Отсутствующее штатное сердце должно однократно наносить тот же урон.")
	ADD_TRAIT(body, TRAIT_STABLEHEART, TRAIT_SOURCE_UNIT_TESTS)
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_HEARTBEAT, 2, 4, tick)
	TEST_ASSERT(body.getOxyLoss() == 16 && abs(body.getBruteLoss() - 4) < 0.0001, "Стабильное кровообращение не защитило от отсутствия сердца.")
	REMOVE_TRAIT(body, TRAIT_STABLEHEART, TRAIT_SOURCE_UNIT_TESTS)
	body.set_species(/datum/species/skeleton)
	var/datum/biological_tick/skeleton_tick = allocate(/datum/biological_tick, body)
	var/oxy_before = body.getOxyLoss()
	var/brute_before = body.getBruteLoss()
	TEST_ASSERT(!body.dna.species.resolve_organ_type(ORGAN_SLOT_HEART) && !body.needs_heart(), "Контрольный скелет неожиданно нуждается в сердце.")
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_HEARTBEAT, 2, 5, skeleton_tick)
	TEST_ASSERT(body.getOxyLoss() == oxy_before && body.getBruteLoss() == brute_before, "Вид без сердца получил последствия его отсутствия.")

/datum/unit_test/species_biological_life/heart_context_change
	var/interruptions = 0

/datum/unit_test/species_biological_life/heart_context_change/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/heart/heart = body.getorganslot(ORGAN_SLOT_HEART)
	TEST_ASSERT_NOTNULL(heart, "У контрольного человека отсутствует сердце.")
	heart.Stop()
	RegisterSignal(body, COMSIG_CARBON_CIRCULATORY_FAILURE, PROC_REF(change_species))
	var/datum/biological_tick/tick = allocate(/datum/biological_tick, body)
	GLOB.default_carbon_biology.process_organ_stage(body, COMSIG_CARBON_HEARTBEAT, 2, 1, tick)
	TEST_ASSERT(interruptions == 1 && istype(body.dna.species, /datum/species/human/felinid), "Слушатель остановки кровообращения не сменил вид.")
	TEST_ASSERT(!tick.valid(), "Смена вида внутри стадии не инвалидировала исходный тик.")
	TEST_ASSERT_EQUAL(body.getOxyLoss(), 8, "До смены вида не выполнена исходная стадия кислородного урона.")
	TEST_ASSERT_EQUAL(body.getBruteLoss(), 0, "Старый обработчик сердца нанёс физический урон после смены вида.")

/datum/unit_test/species_biological_life/heart_context_change/proc/change_species(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/life_function/request)
	SIGNAL_HANDLER
	interruptions++
	body.set_species(/datum/species/human/felinid)

#undef TEST_ABSENT_ORGAN_SLOT
#undef TEST_ABSENT_ORGAN_STAGE
#undef TEST_ABSENT_ORGAN_CALLED

// Одиночный слушатель подключает второго на вложенный запрос. Его снятие не меняет уже начатую рассылку.
/datum/unit_test/species_biological_life/dispatch_listeners
	var/datum/unit_test_signal_listener/observer
	var/stage = "test_life_listeners"
	var/nested_result
	var/completed = 0

/datum/unit_test/species_biological_life/dispatch_listeners/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	observer = allocate(/datum/unit_test_signal_listener)
	observer.RegisterSignal(body, stage, TYPE_PROC_REF(/datum/unit_test_signal_listener, receive))
	observer.signal_enabled = FALSE
	TEST_ASSERT(!body.dispatch_life_function(stage, 2, 1) && !observer.calls, "Вызван отключённый одиночный слушатель.")
	observer.signal_enabled = TRUE
	TEST_ASSERT(!body.dispatch_life_function(stage, 2, 2) && observer.calls == 1, "Наблюдение без предложения ошибочно заменило функцию.")
	observer.UnregisterSignal(body, stage)
	RegisterSignal(body, stage, PROC_REF(offer))
	TEST_ASSERT(body.dispatch_life_function(stage, 2, 3, LIFE_FUNCTION_CHECK, observer) && !completed, "Проверка готовности вызвала действие или потеряла предложение.")
	TEST_ASSERT_EQUAL(body.dispatch_life_function(stage, 2, 4, LIFE_FUNCTION_QUERY, observer), 4, "Внешняя заявка потеряла свои аргументы.")
	TEST_ASSERT(nested_result == 5 && observer.calls == 2 && completed == 2, "При снятии второго слушателя изменился снимок вложенной рассылки.")
	TEST_ASSERT(body.dispatch_life_function(stage, 2, 6, LIFE_FUNCTION_QUERY, observer) == 6 && observer.calls == 2 && completed == 3, "После снятия второго слушателя нарушена одиночная рассылка.")
	UnregisterSignal(body, stage)
	TEST_ASSERT(!body.dispatch_life_function(stage, 2, 7) && completed == 3, "Запрос без слушателей повторил последнюю функцию.")
	observer = null

/datum/unit_test/species_biological_life/dispatch_listeners/proc/offer(mob/living/body, delta_time, times_fired, function_signal, datum/life_function/request, datum/subject)
	SIGNAL_HANDLER
	if(delta_time != 2 || function_signal != stage || subject != observer)
		return
	request.offer(src, PROC_REF(perform), stage)
	if(times_fired == 4)
		observer.RegisterSignal(body, stage, TYPE_PROC_REF(/datum/unit_test_signal_listener, receive))
		nested_result = body.dispatch_life_function(stage, 2, 5, LIFE_FUNCTION_QUERY, observer)
	else if(times_fired == 5)
		observer.UnregisterSignal(body, stage)

/datum/unit_test/species_biological_life/dispatch_listeners/proc/perform(mob/living/body, delta_time, times_fired, function_signal, datum/subject)
	completed++
	return times_fired

/datum/unit_test/species_biological_life/nested_requests
	var/outer_signal = "test_life_outer"
	var/inner_signal = "test_life_inner"
	var/list/requests = list()
	var/datum/life_function/outer
	var/inside = FALSE
	var/remove_body = FALSE
	var/completed = 0

/datum/unit_test/species_biological_life/nested_requests/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	RegisterSignals(body, list(outer_signal, inner_signal), PROC_REF(offer))
	for(var/index in 1 to 8)
		TEST_ASSERT_EQUAL(body.dispatch_life_function(outer_signal, 2, index, LIFE_FUNCTION_QUERY), 17, "Вложенная заявка испортила ответ внешнего исполнителя.")
	TEST_ASSERT_EQUAL(completed, 8, "При вложенной проверке потеряны или продублированы заявки.")
	TEST_ASSERT_EQUAL(length(requests), 2, "Повторный вложенный вызов каждый раз создаёт новую заявку.")
	for(var/datum/life_function/request as anything in requests)
		TEST_ASSERT(!QDELETED(request) && !request.collecting && !length(request.offers), "Свободная заявка сохраняет исполнителя или уже удалена.")
	remove_body = TRUE
	TEST_ASSERT_NULL(body.dispatch_life_function(outer_signal, 2, 9, LIFE_FUNCTION_QUERY), "Удалённое во вложенном вызове тело вернуло ответ.")
	TEST_ASSERT(QDELETED(body) && completed == 8, "Внешняя функция выполнилась после удаления тела.")
	for(var/datum/life_function/request as anything in requests)
		TEST_ASSERT(QDELETED(request) && !length(request.offers), "Активная заявка пережила владельца или удерживает исполнителей.")
	requests.Cut()
	outer = null

/datum/unit_test/species_biological_life/nested_requests/proc/offer(mob/living/body, delta_time, times_fired, function_signal, datum/life_function/request)
	SIGNAL_HANDLER
	requests |= request
	if(function_signal == outer_signal)
		outer = request
		request.offer(src, PROC_REF(perform), "outer", check = PROC_REF(ready))
	else if(request != outer && inside)
		request.offer(src, PROC_REF(perform), "inner")

/datum/unit_test/species_biological_life/nested_requests/proc/ready(mob/living/body)
	inside = TRUE
	var/result = body.dispatch_life_function(inner_signal, 2, 1, LIFE_FUNCTION_QUERY)
	inside = FALSE
	return result == 11 || remove_body

/datum/unit_test/species_biological_life/nested_requests/proc/perform(mob/living/body, delta_time, times_fired, function_signal)
	if(function_signal == inner_signal)
		if(remove_body)
			qdel(body)
		return 11
	completed++
	return 17

/datum/unit_test/species_biological_life/dispatch_layout_change
	var/change_context = FALSE
	var/lose_species = FALSE
	var/performed = 0
	var/stage = "test_biological_dispatch_layout"

/datum/unit_test/species_biological_life/dispatch_layout_change/losing_species
	lose_species = TRUE

/datum/unit_test/species_biological_life/dispatch_layout_change/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	RegisterSignal(body, stage, PROC_REF(offer_function))
	var/datum/biological_tick/control = allocate(/datum/biological_tick, body)
	GLOB.default_carbon_biology.process_organ_stage(body, stage, 2, 1, control)
	TEST_ASSERT(performed == 1 && body.getToxLoss() == 7, "Контрольный провайдер не выполнил функцию при неизменном контексте.")
	var/datum/dna/original_dna = body.dna
	var/datum/species/original_species = original_dna.species
	var/list/original_layout = original_species.organ_layout
	var/datum/biological_tick/interrupted = allocate(/datum/biological_tick, body)
	change_context = TRUE
	GLOB.default_carbon_biology.process_organ_stage(body, stage, 2, 2, interrupted)
	var/was_losing_species = original_dna.losing_species
	var/tick_invalidated = !interrupted.valid()
	// Восстанавливаем временную фазу до проверок, чтобы ранний выход не мешал очистке тела.
	original_dna.losing_species = FALSE
	TEST_ASSERT(body.dna == original_dna && original_dna.species == original_species, "Контрольное прерывание неожиданно заменило ДНК или экземпляр вида.")
	if(lose_species)
		TEST_ASSERT(was_losing_species && original_species.organ_layout == original_layout, "Не удалось изолированно войти в фазу снятия вида.")
	else
		TEST_ASSERT(!was_losing_species && original_species.organ_layout != original_layout && !original_species.resolve_organ_type(ORGAN_SLOT_APPENDIX), "Слушатель не изменил только анатомическую схему.")
	TEST_ASSERT(tick_invalidated, "Изменение контекста при сборе предложений не инвалидировало исходный тик.")
	TEST_ASSERT_EQUAL(performed, 1, "Диспетчер выполнил провайдера после изменения контекста при сборе предложений.")
	TEST_ASSERT_EQUAL(body.getToxLoss(), 7, "Провайдер прежнего контекста успел нанести урон до возврата в биологическую стадию.")
	change_context = FALSE
	var/datum/biological_tick/current = allocate(/datum/biological_tick, body)
	GLOB.default_carbon_biology.process_organ_stage(body, stage, 2, 3, current)
	TEST_ASSERT(performed == 2 && body.getToxLoss() == 14, "Отменённая заявка заблокировала следующий запрос с актуальным контекстом.")

/datum/unit_test/species_biological_life/dispatch_layout_change/proc/offer_function(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/life_function/request)
	SIGNAL_HANDLER
	request.offer(src, PROC_REF(perform_function), "test_dispatch_layout")
	if(!change_context)
		return
	if(lose_species)
		body.dna.losing_species = TRUE
	else
		body.dna.species.set_organ_socket(ORGAN_SLOT_APPENDIX, null)

/datum/unit_test/species_biological_life/dispatch_layout_change/proc/perform_function(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/subject)
	performed++
	body.adjustToxLoss(7, TRUE, TRUE)

// Во время проверки готовности ссылка на вид ещё может существовать после его удаления.
/datum/unit_test/species_biological_life/dispatch_deleted_species
	var/performed = 0

/datum/unit_test/species_biological_life/dispatch_deleted_species/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/species/installed = body.dna.species
	var/datum/species/temporary = new /datum/species/human
	var/stage = "test_biological_dispatch_deleted_species"
	RegisterSignal(body, stage, PROC_REF(offer_function))
	// Изолируем удаление от смены ДНК, схемы и подписок настоящего вида.
	body.dna.species = temporary
	var/datum/biological_tick/tick = allocate(/datum/biological_tick, body)
	GLOB.default_carbon_biology.process_organ_stage(body, stage, 2, 1, tick)
	var/interrupted = QDELETED(temporary) && body.dna.species == temporary && !tick.valid()
	body.dna.species = installed
	if(!QDELETED(temporary))
		qdel(temporary)
	TEST_ASSERT(interrupted, "Проверка не удалила вид с сохранением исходной ссылки.")
	TEST_ASSERT_EQUAL(performed, 0, "Функция удалённого вида выполнилась после проверки готовности.")

/datum/unit_test/species_biological_life/dispatch_deleted_species/proc/offer_function(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/life_function/request)
	SIGNAL_HANDLER
	request.offer(src, PROC_REF(perform_function), "test_deleted_species", check = PROC_REF(delete_species))

/datum/unit_test/species_biological_life/dispatch_deleted_species/proc/delete_species(mob/living/carbon/body, function_signal, datum/subject)
	qdel(body.dna.species)
	return TRUE

/datum/unit_test/species_biological_life/dispatch_deleted_species/proc/perform_function(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/subject)
	performed++

/datum/unit_test/species_biological_life/physical_layout_change
	var/completed = 0

/datum/unit_test/species_biological_life/physical_layout_change/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	RegisterSignal(body, COMSIG_CARBON_POST_PHYSICAL_LIFE, PROC_REF(on_complete))
	TEST_ASSERT(body.PhysicalLife(2, 1) && completed == 1, "Не завершилась контрольная физическая стадия.")
	RegisterSignal(body, COMSIG_LIVING_PHYSICAL_LIFE, PROC_REF(change_layout))
	var/list/previous = body.dna.species.organ_layout
	var/finished = body.PhysicalLife(2, 2)
	TEST_ASSERT(previous != body.dna.species.organ_layout, "Слушатель не изменил схему органов.")
	TEST_ASSERT(!finished && completed == 1, "После смены анатомии продолжилась физическая стадия старой схемы.")
	UnregisterSignal(body, COMSIG_LIVING_PHYSICAL_LIFE)
	TEST_ASSERT(body.PhysicalLife(2, 3) && completed == 2, "Новая схема не получила следующую физическую стадию.")

/datum/unit_test/species_biological_life/physical_layout_change/proc/change_layout(mob/living/carbon/body)
	SIGNAL_HANDLER
	body.dna.species.set_organ_socket(ORGAN_SLOT_APPENDIX, null)

/datum/unit_test/species_biological_life/physical_layout_change/proc/on_complete(mob/living/carbon/body)
	SIGNAL_HANDLER
	completed++

/obj/item/organ/test_biological_life
	name = "test biological organ"
	slot = "test_biological_life"
	healing_factor = STANDARD_ORGAN_HEALING
	decay_factor = STANDARD_ORGAN_DECAY
	var/list/life_ticks = list()
	var/list/processed_ticks = list()
	var/death_ticks = 0

/obj/item/organ/test_biological_life/on_life(seconds, times_fired, processed = NONE)
	life_ticks += times_fired
	processed_ticks["[times_fired]"] = processed
	return ..()

/obj/item/organ/test_biological_life/on_death(seconds, times_fired)
	death_ticks++
	return ..()

// Болезни и раны работают и после смерти. Проглоченные предметы обрабатываются только при жизни.
/mob/living/carbon/human/biology_stage_spy
	var/list/observed_stages = list()
	var/die_during_diseases = FALSE

/mob/living/carbon/human/biology_stage_spy/handle_diseases()
	observed_stages += "diseases"
	. = ..()
	if(die_during_diseases)
		death()

/mob/living/carbon/human/biology_stage_spy/handle_wounds()
	observed_stages += "wounds"
	return ..()

/mob/living/carbon/human/biology_stage_spy/handle_stomach()
	observed_stages += "stomach"
	return ..()

/mob/living/carbon/human/biology_stage_spy/handle_block_parry(seconds = 1)
	// У тестового тела нет предмета с параметрами блока. Проверяем только вход и длительность.
	observed_stages += "block-[seconds]"

/datum/unit_test/species_biological_life/conditional_stages/Run()
	var/mob/living/carbon/human/biology_stage_spy/body = allocate(/mob/living/carbon/human/biology_stage_spy)
	var/datum/disease/disease = allocate(/datum/disease)
	disease.infectivity = 0
	body.diseases += disease
	var/datum/wound/wound = allocate(/datum/wound)
	LAZYADD(body.all_wounds, wound)
	var/obj/item/pen/swallowed = allocate(/obj/item/pen, body)
	body.add_to_stomach(swallowed)
	body.combat_flags |= COMBAT_FLAG_ACTIVE_BLOCKING
	var/live = body.BiologicalLife(2, 1)
	body.combat_flags &= ~COMBAT_FLAG_ACTIVE_BLOCKING
	TEST_ASSERT(live && body.observed_stages.Join(",") == "diseases,wounds,stomach,block-2", "Изменились порядок или длительность активных стадий.")
	body.observed_stages.Cut()
	body.die_during_diseases = TRUE
	TEST_ASSERT(!body.BiologicalLife(2, 2) && body.stat == DEAD && body.observed_stages.Join(",") == "diseases,wounds", "При смерти на стадии болезней потеряна обработка раны или продолжены живые стадии.")
	body.diseases -= disease
	LAZYREMOVE(body.all_wounds, wound)
	body.observed_stages.Cut()
	TEST_ASSERT(!body.BiologicalLife(2, 3) && !length(body.observed_stages), "Пустые стадии возобновили живой цикл после смерти.")

/datum/unit_test/species_biological_life/foreign_tick/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	var/datum/biological_tick/tick = allocate(/datum/biological_tick, other)
	TEST_ASSERT(!GLOB.default_living_biology.run_biological_tick(body, 2, 1, tick), "Общая физиология приняла снимок другого тела.")
	TEST_ASSERT(!GLOB.default_carbon_biology.run_biological_tick(body, 2, 1, tick), "Органная стадия приняла снимок другого тела.")
	TEST_ASSERT(tick.valid() && tick.body == other && !tick.processed, "Отклонение чужого вызова изменило исходный снимок.")

/datum/unit_test/species_biological_life/stage_order
	var/list/stages = list()
	var/tick_reference

/datum/unit_test/species_biological_life/stage_order/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	RegisterSignals(body, list(COMSIG_CARBON_METABOLISM, COMSIG_LIVING_HANDLE_BREATHING), PROC_REF(offer_stage))
	RegisterSignal(body, COMSIG_CARBON_ORGAN_LIFE, PROC_REF(observe_organs))
	TEST_ASSERT(body.BiologicalLife(2, body.life_periodic_phase), "Обычный биологический тик оборвался.")
	TEST_ASSERT(tick_reference && !istype(locate(tick_reference), /datum/biological_tick), "После выхода из биологического цикла осталась сильная ссылка на снимок тика.")
	TEST_ASSERT_EQUAL(length(stages), 3, "Биологическая стадия была пропущена или выполнена повторно.")
	TEST_ASSERT_EQUAL(stages[1], COMSIG_CARBON_METABOLISM, "Обмен веществ должен предшествовать органной стадии и дыханию.")
	TEST_ASSERT_EQUAL(stages[2], COMSIG_CARBON_ORGAN_LIFE, "Органы должны обрабатываться после замены обмена веществ и до дыхания.")
	TEST_ASSERT_EQUAL(stages[3], COMSIG_LIVING_HANDLE_BREATHING, "Дыхание запустилось до органной стадии.")

/datum/unit_test/species_biological_life/stage_order/proc/offer_stage(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/life_function/request)
	SIGNAL_HANDLER
	request.offer(src, PROC_REF(record_stage), "test_biological_order", LIFE_PRIORITY_SPECIES)

/datum/unit_test/species_biological_life/stage_order/proc/record_stage(mob/living/carbon/body, delta_time, times_fired, function_signal)
	stages += function_signal

/datum/unit_test/species_biological_life/stage_order/proc/observe_organs(mob/living/carbon/body, seconds_per_tick, times_fired, datum/biological_tick/tick)
	SIGNAL_HANDLER
	tick_reference = REF(tick)
	stages += COMSIG_CARBON_ORGAN_LIFE

// Поздний слушатель уже входит в снимок DCS, когда ранний меняет контекст тела.
/datum/unit_test/species_biological_life/context_change
	abstract_type = /datum/unit_test/species_biological_life/context_change
	var/replace_dna = FALSE
	var/datum/dna/replacement
	var/completed_stages = 0

/datum/unit_test/species_biological_life/context_change/species

/datum/unit_test/species_biological_life/context_change/dna
	replace_dna = TRUE

/datum/unit_test/species_biological_life/context_change/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/dna/original_dna = body.dna
	if(replace_dna)
		replacement = allocate(/datum/dna)
		QDEL_NULL(replacement.species)
		replacement.species = original_dna.species
		replacement.delete_species = FALSE
	RegisterSignal(body, COMSIG_CARBON_ORGAN_LIFE, PROC_REF(change_context))
	RegisterSignal(body, COMSIG_CARBON_POST_ORGAN_LIFE, PROC_REF(observe_completion))
	var/obj/item/organ/test_biological_life/organ = allocate(/obj/item/organ/test_biological_life)
	TEST_ASSERT(organ.Insert(body), "Не удалось установить поздний орган.")
	var/times_fired = body.life_periodic_phase
	var/life_result = body.BiologicalLife(2, times_fired)
	// Подмена проверяет идентичность ДНК без переноса владения видом в тестовую копию.
	if(replace_dna)
		body.dna = original_dna
	TEST_ASSERT(!life_result, "Старый биологический тик продолжился после смены контекста.")
	TEST_ASSERT_EQUAL(completed_stages, 0, "Завершающая стадия органов получила снимок прежнего тела.")
	TEST_ASSERT_EQUAL(length(organ.life_ticks), 0, "Поздний орган получил тик прежней ДНК или вида.")
	TEST_ASSERT(organ.installed_in(body), "Смена контекста потеряла пересаженный орган.")
	body.BiologicalLife(2, times_fired + 2)
	TEST_ASSERT_EQUAL(length(organ.life_ticks), 1, "После смены контекста орган не вернулся к обработке со следующего тика.")
	TEST_ASSERT_EQUAL(completed_stages, 1, "Завершающая стадия не восстановилась со следующего тика.")

/datum/unit_test/species_biological_life/context_change/proc/observe_completion(mob/living/carbon/body, seconds_per_tick, times_fired, datum/biological_tick/tick)
	SIGNAL_HANDLER
	completed_stages++

/datum/unit_test/species_biological_life/context_change/proc/change_context(mob/living/carbon/body, seconds_per_tick, times_fired, datum/biological_tick/tick)
	SIGNAL_HANDLER
	UnregisterSignal(body, COMSIG_CARBON_ORGAN_LIFE)
	if(replace_dna)
		body.dna = replacement
	else
		body.set_species(/datum/species/human)

/datum/unit_test/species_biological_life/transplant_during_broadcast
	var/mob/living/carbon/recipient
	var/obj/item/organ/test_biological_life/transplant
	var/obj/item/organ/test_biological_life/replacement
	var/transferred = FALSE
	var/replaced = FALSE

/datum/unit_test/species_biological_life/transplant_during_broadcast/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	recipient = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
	transplant = allocate(/obj/item/organ/test_biological_life)
	replacement = allocate(/obj/item/organ/test_biological_life)
	RegisterSignal(body, COMSIG_CARBON_ORGAN_LIFE, PROC_REF(move_organ))
	TEST_ASSERT(transplant.Insert(body), "Не удалось подготовить орган к пересадке.")
	var/times_fired = body.life_periodic_phase
	body.BiologicalLife(2, times_fired)
	TEST_ASSERT(transferred && replaced, "Пересадка или установка замены внутри рассылки не удалась.")
	TEST_ASSERT(!length(transplant.life_ticks) && !length(replacement.life_ticks), "Извлечённый либо только что установленный орган получил старый снимок тика.")
	TEST_ASSERT(!transplant.signal_procs?[body]?[COMSIG_CARBON_ORGAN_LIFE] && !transplant.signal_procs?[body]?[COMSIG_CARBON_ORGAN_DECAY], "После пересадки остались подписки на прежнее тело.")
	body.BiologicalLife(2, times_fired + 2)
	recipient.BiologicalLife(2, recipient.life_periodic_phase)
	TEST_ASSERT_EQUAL(length(replacement.life_ticks), 1, "Замена не получила следующий тик своего тела.")
	TEST_ASSERT_EQUAL(length(transplant.life_ticks), 1, "Пересаженный орган пропустил тик реципиента или получил лишний тик донора.")

/datum/unit_test/species_biological_life/transplant_during_broadcast/proc/move_organ(mob/living/carbon/body, seconds_per_tick, times_fired, datum/biological_tick/tick)
	SIGNAL_HANDLER
	UnregisterSignal(body, COMSIG_CARBON_ORGAN_LIFE)
	transplant.Remove(TRUE)
	transferred = transplant.Insert(recipient)
	replaced = replacement.Insert(body)

/datum/unit_test/species_biological_life/reentrant_context
	var/inside_nested_tick = FALSE
	var/datum/biological_tick/outer_tick
	var/outer_before
	var/outer_after
	var/nested_processed
	var/distinct_contexts = FALSE
	var/nested_completed = FALSE

/datum/unit_test/species_biological_life/reentrant_context/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	RegisterSignal(body, COMSIG_CARBON_METABOLISM, PROC_REF(offer_metabolism))
	RegisterSignal(body, COMSIG_CARBON_ORGAN_LIFE, PROC_REF(enter_nested_tick))
	var/obj/item/organ/test_biological_life/organ = allocate(/obj/item/organ/test_biological_life)
	TEST_ASSERT(organ.Insert(body), "Не удалось установить наблюдающий орган.")
	var/times_fired = body.life_periodic_phase
	TEST_ASSERT(body.BiologicalLife(2, times_fired) && nested_completed, "Вложенный либо внешний биологический тик оборвался.")
	TEST_ASSERT(distinct_contexts, "Повторный вход переиспользовал контекст внешнего тика.")
	TEST_ASSERT_EQUAL(outer_before, ORGAN_TICK_METABOLIZED, "Внешний тик не сохранил результат замены обмена веществ.")
	TEST_ASSERT_EQUAL(outer_after, outer_before, "Вложенный тик изменил маску обработки внешнего тика.")
	TEST_ASSERT_EQUAL(nested_processed, NONE, "Вложенный тик унаследовал обработку обмена веществ внешнего тика.")
	TEST_ASSERT_EQUAL(length(organ.life_ticks), 2, "Орган пропустил вложенный или внешний тик либо получил повторную рассылку.")
	TEST_ASSERT_EQUAL(organ.processed_ticks["[times_fired]"], ORGAN_TICK_METABOLIZED, "Позднему органу внешнего тика передана чужая маска.")
	TEST_ASSERT_EQUAL(organ.processed_ticks["[times_fired + 2]"], NONE, "Орган вложенного тика получил маску внешнего тика.")

/datum/unit_test/species_biological_life/reentrant_context/proc/offer_metabolism(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/life_function/request)
	SIGNAL_HANDLER
	if(!inside_nested_tick)
		request.offer(src, PROC_REF(replace_metabolism), "test_biological_reentry")

/datum/unit_test/species_biological_life/reentrant_context/proc/replace_metabolism(mob/living/carbon/body, delta_time, times_fired, function_signal)
	return

/datum/unit_test/species_biological_life/reentrant_context/proc/enter_nested_tick(mob/living/carbon/body, seconds_per_tick, times_fired, datum/biological_tick/tick)
	SIGNAL_HANDLER
	if(inside_nested_tick)
		distinct_contexts = tick != outer_tick
		nested_processed = tick.processed
		return
	outer_tick = tick
	outer_before = tick.processed
	inside_nested_tick = TRUE
	nested_completed = body.BiologicalLife(seconds_per_tick / 2, times_fired + 2)
	inside_nested_tick = FALSE
	outer_after = tick.processed
	outer_tick = null

/datum/unit_test/species_biological_life/carbon_without_dna/Run()
	var/mob/living/carbon/alien/body = allocate(/mob/living/carbon/alien)
	TEST_ASSERT_NULL(body.has_dna(), "Контрольный ксеноморф неожиданно получил ДНК.")
	var/obj/item/organ/test_biological_life/organ = allocate(/obj/item/organ/test_biological_life)
	TEST_ASSERT(organ.Insert(body), "Не удалось установить орган в тело без ДНК.")
	organ.setOrganDamage(10)
	var/times_fired = body.life_periodic_phase
	TEST_ASSERT(body.BiologicalLife(2, times_fired), "Базовая биология прервала живой тик тела без ДНК.")
	TEST_ASSERT(length(organ.life_ticks) == 1 && organ.damage < 10, "У тела без ДНК не работает жизненный цикл установленного органа.")
	body.death()
	var/damage_before = organ.damage
	body.BiologicalLife(2, times_fired + 2)
	TEST_ASSERT(organ.death_ticks == 1 && organ.damage > damage_before, "Органы тела без ДНК не разлагаются после смерти.")
	TEST_ASSERT_EQUAL(length(organ.life_ticks), 1, "Мёртвое тело без ДНК продолжило живую стадию органов.")

/datum/unit_test/species_biological_life/preserved_corpse/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/test_biological_life/organ = allocate(/obj/item/organ/test_biological_life)
	TEST_ASSERT(organ.Insert(body), "Не удалось установить орган для проверки распада.")
	body.death()
	var/times_fired = body.life_periodic_phase
	body.BiologicalLife(2, times_fired)
	TEST_ASSERT(organ.death_ticks == 1 && organ.damage > 0, "Контрольный труп не обрабатывает распад органов.")
	for(var/preservative in list(/datum/reagent/toxin/formaldehyde, /datum/reagent/preservahyde))
		body.reagents.add_reagent(preservative, 5)
		var/damage_before = organ.damage
		body.BiologicalLife(2, times_fired += 2)
		TEST_ASSERT(organ.death_ticks == 1 && organ.damage == damage_before, "Консервант [preservative] пропустил посмертный тик органов.")
		body.reagents.del_reagent(preservative)
	body.BiologicalLife(2, times_fired + 2)
	TEST_ASSERT_EQUAL(organ.death_ticks, 2, "После удаления консервантов распад органов не возобновился.")

/datum/brain_trauma/test_biological_life
	name = "Test Biological Trauma"
	gain_text = null
	lose_text = null
	random_gain = FALSE
	var/life_ticks = 0

/datum/brain_trauma/test_biological_life/on_life()
	life_ticks++
	return ..()

/datum/unit_test/species_biological_life/brain_effects
	var/brain_events = 0

/datum/unit_test/species_biological_life/brain_effects/proc/count_brain_events(mob/living/carbon/body, category, event_type)
	SIGNAL_HANDLER
	if(category == "brain_damage" && event_type == /datum/mood_event/brain_damage)
		brain_events++

/datum/unit_test/species_biological_life/brain_effects/Run()
	for(var/species_type in list(/datum/species/ipc, /datum/species/ipc/hk))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.set_species(species_type)
		var/obj/item/mmi/posibrain/core = body.consciousness_carrier
		TEST_ASSERT(istype(core) && !core.brain, "У [species_type] нет штатного позитронного носителя.")
		var/datum/component/mood/mood = body.GetComponent(/datum/component/mood) || body.AddComponent(/datum/component/mood)
		RegisterSignal(body, COMSIG_ADD_MOOD_EVENT, PROC_REF(count_brain_events))
		var/datum/biological_tick/tick = allocate(/datum/biological_tick, body)
		brain_events = 0
		body.setOrganLoss(ORGAN_SLOT_BRAIN, 30)
		SEND_SIGNAL(body, COMSIG_CARBON_BRAIN_EFFECTS, 2, 1, tick)
		TEST_ASSERT(brain_events == 1 && mood.mood_events["brain_damage"], "У [species_type] повреждённый позитронный мозг не вызвал ровно один эффект на пороге повреждения.")
		body.setOrganLoss(ORGAN_SLOT_BRAIN, 29)
		SEND_SIGNAL(body, COMSIG_CARBON_BRAIN_EFFECTS, 2, 2, tick)
		TEST_ASSERT(brain_events == 1 && !mood.mood_events["brain_damage"], "После ремонта [species_type] сохранил симптомы повреждения мозга.")
		body.setOrganLoss(ORGAN_SLOT_BRAIN, 30)
		SEND_SIGNAL(body, COMSIG_CARBON_BRAIN_EFFECTS, 2, 3, tick)
		TEST_ASSERT_EQUAL(body.remove_consciousness_carrier(FALSE), core, "Не удалось извлечь позитронный мозг [species_type].")
		allocated += core
		TEST_ASSERT(brain_events == 2 && !mood.mood_events["brain_damage"], "Отключение повреждённого носителя [species_type] не убрало его эффект.")
		TEST_ASSERT(body.install_consciousness_carrier(core, FALSE), "Не удалось вернуть позитронный мозг [species_type].")
		SEND_SIGNAL(body, COMSIG_CARBON_BRAIN_EFFECTS, 2, 4, tick)
		TEST_ASSERT_EQUAL(brain_events, 3, "Повторная установка позитронного мозга [species_type] потеряла или удвоила эффект.")
		TEST_ASSERT_EQUAL(body.remove_consciousness_carrier(FALSE), core, "Не удалось освободить разъём [species_type].")
		var/obj/item/mmi/device = allocate(/obj/item/mmi)
		var/datum/component/consciousness_carrier/interface = device.GetComponent(/datum/component/consciousness_carrier)
		TEST_ASSERT(interface.prepare_starting_item(body) && body.install_consciousness_carrier(device, FALSE), "Не удалось установить ММИ с органическим мозгом в [species_type].")
		body.setOrganLoss(ORGAN_SLOT_BRAIN, 30)
		SEND_SIGNAL(body, COMSIG_CARBON_BRAIN_EFFECTS, 2, 5, tick)
		TEST_ASSERT(brain_events == 4 && mood.mood_events["brain_damage"], "Вложенный мозг [species_type] пропустил эффект или продублировал его вместе с ММИ.")
		TEST_ASSERT_EQUAL(body.remove_consciousness_carrier(FALSE), device, "Не удалось отключить ММИ [species_type].")
		TEST_ASSERT_NULL(mood.mood_events["brain_damage"], "После отключения ММИ [species_type] сохранился эффект вложенного мозга.")

/datum/unit_test/species_biological_life/nonhuman_brain_effects/Run()
	var/mob/living/carbon/human/control = allocate(/mob/living/carbon/human)
	var/datum/component/mood/control_mood = control.GetComponent(/datum/component/mood) || control.AddComponent(/datum/component/mood)
	var/datum/biological_tick/control_tick = allocate(/datum/biological_tick, control)
	control.setOrganLoss(ORGAN_SLOT_BRAIN, 30)
	SEND_SIGNAL(control, COMSIG_CARBON_BRAIN_EFFECTS, 2, 1, control_tick)
	TEST_ASSERT_NOTNULL(control_mood.mood_events["brain_damage"], "Установленный в тело человека мозг не вызвал симптом на пороге повреждения.")
	var/mob/living/carbon/alien/body = allocate(/mob/living/carbon/alien)
	var/datum/component/mood/mood = body.GetComponent(/datum/component/mood) || body.AddComponent(/datum/component/mood)
	var/datum/biological_tick/tick = allocate(/datum/biological_tick, body)
	body.setOrganLoss(ORGAN_SLOT_BRAIN, 30)
	TEST_ASSERT_EQUAL(body.getOrganLoss(ORGAN_SLOT_BRAIN), 30, "Не удалось повредить мозг контрольного ксеноморфа.")
	SEND_SIGNAL(body, COMSIG_CARBON_BRAIN_EFFECTS, 2, 1, tick)
	TEST_ASSERT_NULL(mood.mood_events["brain_damage"], "Ксеноморф получил человеческие симптомы повреждения мозга.")

/datum/unit_test/species_biological_life/trauma_subscription/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/brain/brain = body.get_trauma_brain()
	TEST_ASSERT(brain && !length(brain.traumas), "У контрольного тела нет здорового мозга.")
	TEST_ASSERT(!body.comp_lookup?[COMSIG_CARBON_BRAIN_TRAUMAS], "Мозг без травм вызывает пустой опрос исполнителей каждый тик.")
	var/obj/item/organ/test_physiology_core/core = allocate(/obj/item/organ/test_physiology_core)
	TEST_ASSERT(core.Insert(body), "Не удалось установить альтернативного исполнителя.")
	body.dispatch_life_function(COMSIG_CARBON_BRAIN_TRAUMAS, 2, 1)
	TEST_ASSERT_EQUAL(core.calls[COMSIG_CARBON_BRAIN_TRAUMAS], 1, "Без травм тела потеряна сторонняя функция.")
	var/datum/brain_trauma/test_biological_life/first = body.gain_trauma(/datum/brain_trauma/test_biological_life)
	var/datum/brain_trauma/unit_test_counter/second = body.gain_trauma(/datum/brain_trauma/unit_test_counter)
	TEST_ASSERT(first && second, "Не удалось выдать две независимые травмы.")
	body.dispatch_life_function(COMSIG_CARBON_BRAIN_TRAUMAS, 2, 2)
	TEST_ASSERT(core.calls[COMSIG_CARBON_BRAIN_TRAUMAS] == 2 && !first.life_ticks && !second.life_ticks, "Мозг отобрал приоритет у действующего органа или продублировал его работу.")
	core.organ_flags |= ORGAN_FAILING
	body.dispatch_life_function(COMSIG_CARBON_BRAIN_TRAUMAS, 2, 3)
	TEST_ASSERT(first.life_ticks == 1 && second.life_ticks == 1, "При отказе исполнителя мозг не обработал каждую травму ровно раз.")
	qdel(first)
	body.dispatch_life_function(COMSIG_CARBON_BRAIN_TRAUMAS, 2, 4)
	TEST_ASSERT_EQUAL(second.life_ticks, 2, "Удаление первой травмы отключило оставшуюся.")
	qdel(second)
	core.organ_flags &= ~ORGAN_FAILING
	body.dispatch_life_function(COMSIG_CARBON_BRAIN_TRAUMAS, 2, 5)
	TEST_ASSERT_EQUAL(core.calls[COMSIG_CARBON_BRAIN_TRAUMAS], 3, "Лечение последней травмы сняло чужую подписку.")
	core.Remove(TRUE)
	TEST_ASSERT(!body.comp_lookup?[COMSIG_CARBON_BRAIN_TRAUMAS], "После лечения последней травмы остался пустой обработчик.")

/datum/unit_test/species_biological_life/trauma_transfer/Run()
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
	var/datum/brain_trauma/test_biological_life/trauma = donor.gain_trauma(/datum/brain_trauma/test_biological_life)
	TEST_ASSERT_NOTNULL(trauma, "Не удалось подготовить перенос травмы.")
	var/obj/machinery/self_actualization_device/device = allocate(/obj/machinery/self_actualization_device)
	var/list/detached = device.detach_traumas(donor)
	allocated |= trauma
	TEST_ASSERT(!donor.comp_lookup?[COMSIG_CARBON_BRAIN_TRAUMAS] && !trauma.owner, "Снятие травм оставило обработчик на доноре.")
	device.restore_traumas(recipient, detached)
	recipient.dispatch_life_function(COMSIG_CARBON_BRAIN_TRAUMAS, 2, 1)
	TEST_ASSERT(trauma.life_ticks == 1 && trauma.owner == recipient, "Восстановленная устройством травма потеряла тик нового владельца.")
	var/obj/item/organ/brain/brain = recipient.get_trauma_brain()
	TEST_ASSERT(brain.Remove(TRUE, TRUE) == recipient, "Не удалось извлечь мозг после восстановления травмы.")
	allocated |= brain
	TEST_ASSERT(!recipient.comp_lookup?[COMSIG_CARBON_BRAIN_TRAUMAS] && !trauma.owner, "Извлечённый мозг сохранил подписку или владельца травмы.")
	TEST_ASSERT(brain.Insert(donor, special = TRUE, no_id_transfer = TRUE, drop_if_replaced = FALSE), "Не удалось пересадить мозг с травмой.")
	donor.dispatch_life_function(COMSIG_CARBON_BRAIN_TRAUMAS, 2, 2)
	TEST_ASSERT(trauma.life_ticks == 2 && trauma.owner == donor, "После пересадки потерян или удвоен тик травмы.")
	qdel(brain)
	TEST_ASSERT(QDELETED(trauma) && !donor.comp_lookup?[COMSIG_CARBON_BRAIN_TRAUMAS], "Удалённый мозг оставил травму или её обработчик.")

/datum/unit_test/species_biological_life/failing_brain_trauma/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/organ/brain/brain = body.get_trauma_brain()
	var/datum/brain_trauma/test_biological_life/trauma = body.gain_trauma(/datum/brain_trauma/test_biological_life)
	TEST_ASSERT_NOTNULL(trauma, "Не удалось подготовить травму установленного мозга.")
	// Защита оставляет тело живым при отказе мозга и изолирует проверку уже приобретённой травмы.
	body.status_flags |= GODMODE
	brain.organ_flags |= ORGAN_FAILING
	var/times_fired = body.life_periodic_phase
	body.BiologicalLife(2, times_fired)
	TEST_ASSERT_EQUAL(trauma.life_ticks, 1, "Отказ мозга остановил уже приобретённую травму.")
	brain.organ_flags |= ORGAN_SYNTHETIC_EMP
	body.BiologicalLife(2, times_fired + 2)
	TEST_ASSERT_EQUAL(trauma.life_ticks, 2, "ЭМИ остановило уже приобретённую травму мозга.")

/datum/unit_test/species_biological_life/linked_brain_trauma/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.set_species(/datum/species/ipc)
	var/obj/item/spare = body.remove_consciousness_carrier(FALSE)
	TEST_ASSERT_NOTNULL(spare, "Не удалось освободить разъём шасси.")
	allocated += spare
	var/obj/item/mmi/device = allocate(/obj/item/mmi)
	var/datum/component/consciousness_carrier/interface = device.GetComponent(/datum/component/consciousness_carrier)
	TEST_ASSERT(interface.prepare_starting_item(body) && body.install_consciousness_carrier(device, FALSE), "Не удалось подготовить и установить ММИ с физическим мозгом.")
	var/obj/item/organ/brain/brain = device.brain
	TEST_ASSERT(brain.linked_body == body && !brain.owner && brain.loc == device, "ММИ не подключил вложенный мозг к шасси.")
	TEST_ASSERT(!body.comp_lookup?[COMSIG_CARBON_BRAIN_TRAUMAS], "ММИ подключил обработчик травм пустого мозга.")
	var/datum/brain_trauma/test_biological_life/trauma = brain.gain_trauma(/datum/brain_trauma/test_biological_life)
	TEST_ASSERT_NOTNULL(trauma, "Не удалось подготовить травму вложенного мозга.")
	var/times_fired = body.life_periodic_phase
	body.BiologicalLife(2, times_fired)
	TEST_ASSERT(trauma.life_ticks == 1 && trauma.owner == body, "Вложенный мозг не получил обработку травмы своего шасси.")
	TEST_ASSERT_EQUAL(body.remove_consciousness_carrier(FALSE), device, "Не удалось извлечь ММИ с травмой.")
	TEST_ASSERT(!brain.linked_body && !trauma.owner, "После извлечения травма сохранила связь с прежним телом.")
	TEST_ASSERT(!body.comp_lookup?[COMSIG_CARBON_BRAIN_TRAUMAS], "Извлечённый ММИ остался подписан на прежнее шасси.")
	body.BiologicalLife(2, times_fired + 2)
	TEST_ASSERT_EQUAL(trauma.life_ticks, 1, "Извлечённый ММИ продолжил получать тик прежнего тела.")
	TEST_ASSERT(body.install_consciousness_carrier(device, FALSE) && body.revive(), "Не удалось вернуть ММИ и оживить шасси.")
	body.BiologicalLife(2, times_fired + 4)
	TEST_ASSERT(trauma.life_ticks == 2 && trauma.owner == body, "После повторной установки потеряна травма вложенного мозга или удвоен её тик.")
	qdel(trauma)
	TEST_ASSERT(!body.comp_lookup?[COMSIG_CARBON_BRAIN_TRAUMAS] && body.get_trauma_brain() == brain, "Лечение в ММИ оставило пустую подписку или отключило сам мозг.")

/datum/unit_test/species_biological_life/interrupted_alien_burst
	abstract_type = /datum/unit_test/species_biological_life/interrupted_alien_burst
	var/interruption = "transplant"

/datum/unit_test/species_biological_life/interrupted_alien_burst/transplant

/datum/unit_test/species_biological_life/interrupted_alien_burst/egg_deleted
	interruption = "egg_deleted"

/datum/unit_test/species_biological_life/interrupted_alien_burst/host_deleted
	interruption = "host_deleted"

/datum/unit_test/species_biological_life/interrupted_alien_burst/Run()
	var/mob/living/carbon/human/host = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
	var/mob/dead/observer/ghost = allocate(/mob/dead/observer)
	var/obj/item/organ/body_egg/alien_embryo/embryo = allocate(/obj/item/organ/body_egg/alien_embryo)
	embryo.Insert(host, special = TRUE)
	TEST_ASSERT(embryo.installed_in(host), "Не удалось подготовить вылупление эмбриона.")
	// Реальная фаза после выбора призрака выполняется до своего первого сна без опроса игроков.
	INVOKE_ASYNC(embryo, TYPE_PROC_REF(/obj/item/organ/body_egg/alien_embryo, burst_from_host), host, ghost, FALSE)
	var/mob/living/carbon/alien/larva/larva = locate() in get_turf(host)
	TEST_ASSERT_NOTNULL(larva, "Фаза вылупления не создала личинку до анимации.")
	allocated += larva
	TEST_ASSERT(larva.mob_transforming && larva.invisibility == INVISIBILITY_MAXIMUM, "Контрольная личинка не вошла в ожидающую анимацию.")
	var/host_brute = host.getBruteLoss()
	var/recipient_brute = recipient.getBruteLoss()
	switch(interruption)
		if("transplant")
			embryo.Remove(TRUE)
			embryo.Insert(recipient, special = TRUE)
			TEST_ASSERT(embryo.installed_in(recipient), "Пересадка эмбриона во время анимации не удалась.")
		if("egg_deleted")
			qdel(embryo)
		if("host_deleted")
			qdel(host)
	sleep(1 SECONDS)
	TEST_ASSERT(!QDELETED(larva) && !larva.mob_transforming && !larva.invisibility, "Прерывание вылупления оставило уже созданную личинку скрытой или в состоянии превращения.")
	TEST_ASSERT(QDELETED(embryo), "Уже создавшее личинку яйцо осталось доступно для повторного вылупления.")
	TEST_ASSERT_EQUAL(recipient.getBruteLoss(), recipient_brute, "Вылупление повредило новое тело после пересадки.")
	if(!QDELETED(host))
		TEST_ASSERT_EQUAL(host.getBruteLoss(), host_brute, "Прерванное вылупление повредило исходное тело.")

// Воздух меняется только на выделенной framework арене и восстанавливается даже после TEST_ASSERT.
/datum/unit_test/species_biological_life/breathing
	abstract_type = /datum/unit_test/species_biological_life/breathing
	var/turf/open/breathing_turf
	var/datum/gas_mixture/saved_air

/datum/unit_test/species_biological_life/breathing/New()
	. = ..()
	breathing_turf = run_loc_floor_bottom_left
	if(istype(breathing_turf) && breathing_turf.air)
		saved_air = new
		saved_air.copy_from(breathing_turf.air)

/datum/unit_test/species_biological_life/breathing/Destroy()
	if(!QDELETED(breathing_turf) && breathing_turf.air && !QDELETED(saved_air))
		breathing_turf.air.copy_from(saved_air)
	QDEL_NULL(saved_air)
	breathing_turf = null
	return ..()

/datum/unit_test/species_biological_life/breathing/alien_without_lungs/Run()
	TEST_ASSERT(istype(breathing_turf) && breathing_turf.air && saved_air, "Не удалось сохранить воздух выделенной тестовой арены.")
	var/mob/living/carbon/alien/larva/body = allocate(/mob/living/carbon/alien/larva, breathing_turf)
	TEST_ASSERT_NULL(body.has_dna(), "Контрольная личинка неожиданно получила ДНК.")
	TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_LUNGS), "Контрольная личинка неожиданно получила лёгкие.")
	TEST_ASSERT(body.getPlasma() > 0 && body.usePlasma(body.getPlasma()), "Не удалось освободить сосуд личинки для вдыхаемой плазмы.")
	body.life_periodic_phase = 0
	var/growth_before = body.amount_grown
	seed_turf_air(breathing_turf, list(GAS_PLASMA = 10), T20C)
	var/plasma_before = breathing_turf.air.get_moles(GAS_PLASMA)
	for(var/times_fired in 1 to 7)
		body.handle_breathing(times_fired)
	TEST_ASSERT(body.getPlasma() == 0 && body.amount_grown == growth_before, "Личинка без клиента вдохнула раньше восьмого такта.")
	TEST_ASSERT_EQUAL(breathing_turf.air.get_moles(GAS_PLASMA), plasma_before, "Пропущенные вдохи изменили газ тестовой арены.")
	// Общая стадия исключает пассивное пополнение сосуда, которое тоже вызывает рост личинки.
	var/datum/biological_tick/tick = allocate(/datum/biological_tick, body)
	TEST_ASSERT(GLOB.default_living_biology.run_biological_tick(body, 2, 8, tick), "Общий биологический цикл прервал дыхание ксеноморфа без ДНК.")
	TEST_ASSERT(body.getPlasma() > 0 && breathing_turf.air.get_moles(GAS_PLASMA) < plasma_before, "Общий цикл не передал плазму из атмосферы в физический сосуд личинки без лёгких.")
	TEST_ASSERT_EQUAL(body.amount_grown, growth_before + 1, "Реальный вдох плазмы не вызвал ровно один шаг роста личинки.")
	var/stored_plasma = body.getPlasma()
	body.handle_breathing(16)
	TEST_ASSERT(body.getPlasma() > stored_plasma && body.amount_grown == growth_before + 2, "Прямой API дыхания потерял базовый путь тела без ДНК и лёгких.")

/datum/unit_test/species_biological_life/breathing/human_without_lungs/Run()
	TEST_ASSERT(istype(breathing_turf) && breathing_turf.air && saved_air, "Не удалось сохранить воздух выделенной тестовой арены.")
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, breathing_turf)
	var/obj/item/organ/lungs/lungs = body.getorganslot(ORGAN_SLOT_LUNGS)
	TEST_ASSERT_NOTNULL(lungs, "У контрольного человека отсутствуют лёгкие.")
	TEST_ASSERT(lungs.Remove(TRUE) == body, "Не удалось извлечь контрольные лёгкие.")
	allocated += lungs
	body.life_periodic_phase = 0
	seed_turf_air(breathing_turf, list(GAS_O2 = MOLES_O2STANDARD, GAS_N2 = MOLES_N2STANDARD), T20C)
	for(var/times_fired in 1 to 7)
		body.handle_breathing(times_fired)
	TEST_ASSERT(body.getOxyLoss() == 0 && !body.failed_last_breath, "Утрата лёгких изменила частоту первой попытки вдоха без клиента.")
	TEST_ASSERT(body.BiologicalLife(2, 8), "Утрата лёгких прервала живой биологический цикл.")
	TEST_ASSERT_EQUAL(body.getOxyLoss(), HUMAN_MAX_OXYLOSS + 1, "Отсутствующие штатные лёгкие не дали ровно один такт удушья.")
	TEST_ASSERT(body.failed_last_breath, "Неудачный вдох без лёгких не включил немедленную повторную попытку.")
	TEST_ASSERT(body.BiologicalLife(2, 9), "Повторная попытка вдоха прервала живой биологический цикл.")
	TEST_ASSERT_EQUAL(body.getOxyLoss(), 2 * (HUMAN_MAX_OXYLOSS + 1), "После неудачного вдоха тело ждёт очередной период или дублирует урон.")
	body.dna.species.set_organ_socket(ORGAN_SLOT_LUNGS, null)
	var/oxy_before = body.getOxyLoss()
	TEST_ASSERT(body.BiologicalLife(2, 16), "Индивидуальная анатомия без лёгких прервала биологический цикл.")
	body.handle_breathing(24)
	TEST_ASSERT_EQUAL(body.getOxyLoss(), oxy_before, "Анатомия без предусмотренных лёгких получила последствия утраты чужого органа.")
	body.failed_last_breath = FALSE
	body.clear_alert("not_enough_oxy")
	body.check_breath(null)
	TEST_ASSERT_EQUAL(body.getOxyLoss(), oxy_before, "Прямой вызов проверки вдоха вызвал удушье у тела, которому лёгкие не требуются.")
	TEST_ASSERT(!body.failed_last_breath && !body.alerts["not_enough_oxy"], "Проверка вдоха без штатных лёгких включила повторную попытку или предупреждение об удушье.")
