/datum/unit_test/amputation/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)

	TEST_ASSERT_EQUAL(length(patient.get_missing_limbs()), 0, "Patient is somehow missing limbs before surgery")

	var/datum/surgery/amputation/surgery = new(patient, BODY_ZONE_R_ARM, patient.get_bodypart(BODY_ZONE_R_ARM))

	var/datum/surgery_step/sever_limb/sever_limb = new
	sever_limb.success(user, patient, BODY_ZONE_R_ARM, null, surgery)

	TEST_ASSERT_EQUAL(length(patient.get_missing_limbs()), 1, "Patient did not lose any limbs")
	TEST_ASSERT_EQUAL(patient.get_missing_limbs()[1], BODY_ZONE_R_ARM, "Patient is missing a limb that isn't the one we operated on")

/datum/unit_test/brain_surgery/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	patient.gain_trauma_type(BRAIN_TRAUMA_MILD, TRAUMA_RESILIENCE_SURGERY)
	patient.setOrganLoss(ORGAN_SLOT_BRAIN, 20)

	TEST_ASSERT(patient.has_trauma_type(), "Patient does not have any traumas, despite being given one")

	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)

	var/datum/surgery_step/fix_brain/fix_brain = new
	fix_brain.success(user, patient)

	TEST_ASSERT(!patient.has_trauma_type(), "Patient kept their brain trauma after brain surgery")
	TEST_ASSERT(patient.getOrganLoss(ORGAN_SLOT_BRAIN) < 20, "Patient did not heal their brain damage after brain surgery")

/datum/unit_test/surgery_organ_locations/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	var/datum/surgery/brain_surgery/brain_repair = allocate(/datum/surgery/brain_surgery)
	var/datum/surgery/eye_surgery/eye_repair = allocate(/datum/surgery/eye_surgery)
	var/datum/surgery_step/fix_eyes/eye_step = allocate(/datum/surgery_step/fix_eyes)
	TEST_ASSERT(brain_repair.can_operate_at(patient, BODY_ZONE_HEAD), "У человека мозг должен быть доступен через голову.")
	TEST_ASSERT(eye_repair.can_operate_at(patient, BODY_ZONE_PRECISE_EYES), "Операция на глазах должна требовать точного доступа.")
	TEST_ASSERT(!eye_repair.can_operate_at(patient, BODY_ZONE_HEAD), "Общий доступ к голове не должен давать доступ к глазам.")

	var/datum/species/human/variant = new
	variant.set_organ_socket(ORGAN_SLOT_BRAIN, variant.resolve_organ_socket(ORGAN_SLOT_BRAIN).socket, BODY_ZONE_CHEST)
	variant.set_organ_socket(ORGAN_SLOT_EYES, variant.resolve_organ_socket(ORGAN_SLOT_EYES).socket, BODY_ZONE_L_ARM)
	patient.set_species(variant)
	TEST_ASSERT(brain_repair.can_operate_at(patient, BODY_ZONE_CHEST), "Операция на перемещённом мозге недоступна на груди.")
	TEST_ASSERT(!brain_repair.can_operate_at(patient, BODY_ZONE_HEAD), "Операция на грудном мозге осталась доступна через голову.")
	TEST_ASSERT(eye_repair.can_operate_at(patient, BODY_ZONE_L_ARM), "Операция на перемещённых глазах недоступна на руке.")
	TEST_ASSERT(!eye_repair.can_operate_at(patient, BODY_ZONE_PRECISE_EYES), "Старый доступ к глазам остался активен после их переноса.")
	eye_step.failure(surgeon, patient, BODY_ZONE_L_ARM)
	TEST_ASSERT_EQUAL(patient.getOrganLoss(ORGAN_SLOT_BRAIN), 0, "Неудачная операция на руке задела мозг в груди.")

/datum/unit_test/surgery_organ_access/proc/block_surgery(mob/living/carbon/patient, slot, operation, datum/surgery/procedure, target_zone)
	SIGNAL_HANDLER
	if(slot == ORGAN_SLOT_BRAIN && operation == BRAIN_OP_SURGERY && istype(procedure, /datum/surgery/brain_surgery) && target_zone == BODY_ZONE_HEAD)
		return COMPONENT_SURGERY_BLOCKED
	if(slot == ORGAN_SLOT_EYES && operation == NONE && istype(procedure, /datum/surgery/eye_surgery) && target_zone == BODY_ZONE_PRECISE_EYES)
		return COMPONENT_SURGERY_BLOCKED

/datum/unit_test/surgery_organ_access/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	surgeon.mind_initialize()
	allocated += surgeon.mind
	var/obj/item/surgical_drapes/drapes = allocate(/obj/item/surgical_drapes)
	patient.Unconscious(10 SECONDS)
	var/datum/surgery/brain_surgery/procedure = allocate(/datum/surgery/brain_surgery, patient, BODY_ZONE_HEAD, patient.get_bodypart(BODY_ZONE_HEAD))
	var/datum/surgery/robot_brain_surgery/repair = allocate(/datum/surgery/robot_brain_surgery)
	var/datum/surgery/eye_surgery/eyes = allocate(/datum/surgery/eye_surgery)
	var/list/offered = get_available_surgeries(drapes, patient, surgeon, BODY_ZONE_HEAD)
	TEST_ASSERT(istype(offered[procedure.name], /datum/surgery/brain_surgery), "Меню не предлагает операцию на обычном мозге.")
	TEST_ASSERT(!repair.can_start(surgeon, patient, drapes), "Обычный мозг допускает ремонт синтетического ядра.")
	TEST_ASSERT(eyes.can_start(surgeon, patient, drapes), "Для операции на глазах потребовалось дополнительное разрешение.")
	TEST_ASSERT(procedure.validate_target(surgeon), "Мозг не подтвердил допуск к начатой операции.")

	// Запрет появляется уже после выбора, при этом предмет и часть тела остаются прежними.
	RegisterSignal(patient, COMSIG_CARBON_CHECK_SURGERY, PROC_REF(block_surgery))
	offered = get_available_surgeries(drapes, patient, surgeon, BODY_ZONE_HEAD)
	TEST_ASSERT_NULL(offered[procedure.name], "В меню осталась запрещённая операция.")
	TEST_ASSERT(!procedure.can_start(surgeon, patient, drapes), "Разрешение мозга перекрыло запрет другого обработчика при запуске.")
	TEST_ASSERT(!eyes.can_start(surgeon, patient, drapes), "Запрет не подействовал на обычный слот без специального требования.")
	TEST_ASSERT(!procedure.validate_target(surgeon) && QDELETED(procedure), "Прежний допуск сохранился после запрета операции.")
	UnregisterSignal(patient, COMSIG_CARBON_CHECK_SURGERY)
	TEST_ASSERT(eyes.can_start(surgeon, patient, drapes), "Запрет сохранился после снятия обработчика.")

/datum/unit_test/surgery_emergency_reboot_mmi/Run()
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	var/obj/item/surgical_drapes/drapes = allocate(/obj/item/surgical_drapes)
	var/obj/item/multitool/tool = allocate(/obj/item/multitool)
	var/datum/surgery/emergency_reboot/prototype = allocate(/datum/surgery/emergency_reboot)
	var/datum/surgery_step/force_reboot/step = allocate(/datum/surgery_step/force_reboot)
	var/datum/preferences/prefs = allocate(/datum/preferences)
	prefs.pref_species = allocate(/datum/species/ipc)
	prefs.organ_mods = list(ORGAN_SLOT_BRAIN = "mmi")
	for(var/patient_type in list(/mob/living/carbon/human, /mob/living/carbon/human/econ_test_patient))
		var/mob/living/carbon/human/patient = allocate(patient_type)
		patient.set_species(/datum/species/ipc)
		prefs.apply_prefs_body_mods(patient)
		var/obj/item/mmi/core = patient.consciousness_carrier
		TEST_ASSERT(core?.type == /obj/item/mmi && core.brain && core.brainmob, "IPC не получил ММИ с органическим мозгом.")
		allocated += core
		var/obj/item/organ/brain/original = core.brain
		var/mob/living/brain/resident = core.brainmob
		var/medical_revival_allowed = patient.is_antag_training_patient()
		if(medical_revival_allowed)
			patient.mind_initialize()
			allocated += patient.mind
		var/datum/mind/person = patient.mind
		patient.death()
		TEST_ASSERT(!patient.client && patient.stat == DEAD && !!patient.can_be_medically_revived() == medical_revival_allowed, "Не подготовлен мёртвый IPC с нужным допуском к реанимации.")
		var/list/chest_surgeries = get_available_surgeries(drapes, patient, surgeon, BODY_ZONE_CHEST)
		var/list/head_surgeries = get_available_surgeries(drapes, patient, surgeon, BODY_ZONE_HEAD)
		TEST_ASSERT(istype(chest_surgeries[prototype.name], /datum/surgery/emergency_reboot), "Перезапуск IPC с ММИ отсутствует в меню операций на груди без подключённого игрока.")
		TEST_ASSERT_NULL(head_surgeries[prototype.name], "Перезапуск грудного ММИ предлагается через голову.")
		var/datum/surgery/emergency_reboot/procedure = allocate(/datum/surgery/emergency_reboot, patient, BODY_ZONE_CHEST, patient.get_bodypart(BODY_ZONE_CHEST))
		TEST_ASSERT(!QDELETED(procedure) && procedure.validate_target(surgeon), "Не удалось начать перезапуск установленного ММИ.")
		TEST_ASSERT_EQUAL(!!step.success(surgeon, patient, BODY_ZONE_CHEST, tool, procedure), medical_revival_allowed, "Перезапуск не соблюдает медицинский допуск к возвращению сознания.")
		TEST_ASSERT_EQUAL(patient.stat != DEAD, medical_revival_allowed, "Итоговое состояние IPC не соответствует результату перезапуска.")
		TEST_ASSERT(patient.consciousness_carrier == core && core.brain == original && original.linked_body == patient && core.brainmob == resident && !resident.mind && patient.mind == person, "Перезапуск подменил ММИ, органический мозг или личность.")
		TEST_ASSERT(procedure.validate_target(surgeon), "После перезапуска нельзя закончить операцию на прежнем ММИ.")
		if(medical_revival_allowed)
			TEST_ASSERT(!prototype.can_start(surgeon, patient, drapes), "Живому IPC без взлома предлагается экстренный перезапуск.")
			continue
		patient.mind_initialize()
		allocated += patient.mind
		TEST_ASSERT(!patient.can_be_medically_revived() && prototype.can_start(surgeon, patient, drapes), "Отсутствие игрока у сохранённой личности снова скрыло перезапуск.")

/datum/unit_test/surgery_ipc_core_replacement/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	surgeon.mind_initialize()
	allocated += surgeon.mind
	var/obj/item/surgical_drapes/drapes = allocate(/obj/item/surgical_drapes)
	patient.set_species(/datum/species/ipc)
	TEST_ASSERT(patient.supports_brain_operation(BRAIN_OP_REPAIR) && patient.supports_brain_operation(BRAIN_OP_REBOOT), "Позитронный мозг не поддерживает ремонт или перезагрузку.")
	TEST_ASSERT(!patient.supports_brain_operation(BRAIN_OP_SURGERY), "Позитронному мозгу доступна операция на органическом мозге.")
	patient.Unconscious(10 SECONDS)
	var/list/chest_surgeries = get_available_surgeries(drapes, patient, surgeon, BODY_ZONE_CHEST)
	var/list/head_surgeries = get_available_surgeries(drapes, patient, surgeon, BODY_ZONE_HEAD)
	var/datum/surgery/robot_brain_surgery/procedure = allocate(/datum/surgery/robot_brain_surgery, patient, BODY_ZONE_CHEST, patient.get_bodypart(BODY_ZONE_CHEST))
	TEST_ASSERT(istype(chest_surgeries[procedure.name], /datum/surgery/robot_brain_surgery), "Ремонт ядра IPC не предлагается на груди.")
	TEST_ASSERT_NULL(head_surgeries[procedure.name], "Ремонт ядра IPC предлагается на голове.")
	TEST_ASSERT(procedure.validate_target(surgeon), "Ремонт установленного ядра неожиданно отменён.")

	var/obj/item/core = patient.remove_consciousness_carrier(FALSE)
	TEST_ASSERT(istype(core, /obj/item/mmi/posibrain), "Не удалось извлечь позитронный мозг из IPC.")
	allocated += core
	TEST_ASSERT(!procedure.can_operate_at(patient, BODY_ZONE_CHEST), "Доступен ремонт пустого отсека IPC.")
	TEST_ASSERT(!procedure.can_start(surgeon, patient, drapes) && !patient.supports_brain_operation(BRAIN_OP_REPAIR), "Снятое ядро продолжает разрешать ремонт.")
	var/datum/surgery/organ_manipulation/mechanic/head_procedure = allocate(/datum/surgery/organ_manipulation/mechanic, patient, BODY_ZONE_HEAD, patient.get_bodypart(BODY_ZONE_HEAD))
	var/datum/surgery_step/manipulate_organs/step = allocate(/datum/surgery_step/manipulate_organs)
	var/obj/item/hemostat/hemostat = allocate(/obj/item/hemostat)
	var/obj/item/wrench/wrench = allocate(/obj/item/wrench)
	surgeon.put_in_active_hand(core)
	TEST_ASSERT_EQUAL(step.get_implement_type(core), /obj/item/organ, "До начала операции не распознаётся предмет с компонентом.")
	// Неверная зона останавливает шаг до ожидания, но предмет должен распознаться как носитель.
	TEST_ASSERT(step.try_op(surgeon, patient, BODY_ZONE_HEAD, core, head_procedure), "Отказ пересадки не перехватил действие предмета.")
	TEST_ASSERT(!patient.consciousness_carrier && surgeon.get_active_held_item() == core, "Получилось установить носитель через голову.")
	TEST_ASSERT_EQUAL(step.carrier, core, "Хирургический этап не распознал предмет с компонентом носителя.")
	TEST_ASSERT_EQUAL(step.carrier_name, "позитронный мозг", "Вместо названия предмета IPC хирург видит внутреннее обозначение.")
	TEST_ASSERT(!(core.type in step.implements), "Шаг разрешил установку всех предметов одного типа.")
	TEST_ASSERT_EQUAL(step.get_implement_type(hemostat), TOOL_HEMOSTAT, "Регистрация носителя перехватила зажим.")
	TEST_ASSERT_NULL(step.get_implement_type(wrench), "Этап манипуляции перехватил инструмент следующего этапа.")
	TEST_ASSERT(patient.create_consciousness_carrier(), "Не удалось заменить позитронный мозг.")
	surgeon.zone_selected = BODY_ZONE_CHEST
	procedure.next_step(surgeon, INTENT_HELP)
	TEST_ASSERT(QDELETED(procedure), "Старая операция продолжилась на новом ядре.")
	TEST_ASSERT(!(procedure in patient.surgeries), "Прерванная операция блокирует хирургический доступ к ядру.")

/datum/unit_test/head_transplant/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/alice = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/bob = allocate(/mob/living/carbon/human)

	alice.fully_replace_character_name(null, "Alice")
	bob.fully_replace_character_name(null, "Bob")

	var/obj/item/bodypart/head/alices_head = alice.get_bodypart(BODY_ZONE_HEAD)
	alices_head.drop_limb()

	var/obj/item/bodypart/head/bobs_head = bob.get_bodypart(BODY_ZONE_HEAD)
	bobs_head.drop_limb()

	TEST_ASSERT_EQUAL(alice.get_bodypart(BODY_ZONE_HEAD), null, "Alice still has a head after dismemberment")
	TEST_ASSERT_EQUAL(alice.get_visible_name(), "Неизвестный", "Alice's head was dismembered, but their identity is still visible")
	TEST_ASSERT_NULL(alice.getorganslot(ORGAN_SLOT_BRAIN), "В теле остался мозг после отделения содержащей его головы.")
	TEST_ASSERT_NOTNULL(bobs_head.brain, "Мозг донора не перешёл в отделённую голову.")

	TEST_ASSERT_EQUAL(bobs_head.real_name, "Bob", "Bob's head does not remember that it is from Bob")

	// Put Bob's head onto Alice's body
	var/datum/surgery_step/replace_limb/add_prosthetic/add_prosthetic = new
	user.put_in_active_hand(bobs_head)
	var/datum/surgery/prosthetic_replacement/replacement = allocate(/datum/surgery/prosthetic_replacement, alice, BODY_ZONE_HEAD)
	TEST_ASSERT_NOTEQUAL(add_prosthetic.preop(user, alice, BODY_ZONE_HEAD, bobs_head, replacement), -1, "Не удалось подготовить донорскую голову.")
	TEST_ASSERT(add_prosthetic.success(user, alice, BODY_ZONE_HEAD, bobs_head, replacement), "Пересадка головы не удалась.")

	TEST_ASSERT(!isnull(alice.get_bodypart(BODY_ZONE_HEAD)), "Alice has no head after prosthetic replacement")
	TEST_ASSERT_EQUAL(alice.get_visible_name(), "Bob", "Bob's head was transplanted onto Alice's body, but their name is not Bob")
/*
i couldn't actually find anything in the parts of the code it's calling preventing two surgeries, so it's probably somewhere else
/datum/unit_test/multiple_surgeries/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/patient_zero = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/patient_one = allocate(/mob/living/carbon/human)

	var/obj/item/scalpel/scalpel = allocate(/obj/item/scalpel)

	var/datum/surgery_step/incise/surgery_step = new
	var/datum/surgery/organ_manipulation/surgery_for_zero = new

	INVOKE_ASYNC(surgery_step, TYPE_PROC_REF(/datum/surgery_step, initiate), user, patient_zero, BODY_ZONE_CHEST, scalpel, surgery_for_zero)
	sleep(1)
	TEST_ASSERT(surgery_for_zero.step_in_progress, "Surgery on patient zero was not initiated")

	var/datum/surgery/organ_manipulation/surgery_for_one = new


	// Without waiting for the incision to complete, try to start a new surgery
	TEST_ASSERT(!surgery_step.initiate(user, patient_one, BODY_ZONE_CHEST, scalpel, surgery_for_one), "Was allowed to start a second surgery without the rod of asclepius")
	TEST_ASSERT(!surgery_for_one.step_in_progress, "Surgery for patient one is somehow in progress, despite not initiating")

	user.apply_status_effect(STATUS_EFFECT_HIPPOCRATIC_OATH)
	INVOKE_ASYNC(surgery_step, TYPE_PROC_REF(/datum/surgery_step, initiate), user, patient_one, BODY_ZONE_CHEST, scalpel, surgery_for_one)
	TEST_ASSERT(surgery_for_one.step_in_progress, "Surgery on patient one was not initiated, despite having rod of asclepius")
*/

/datum/unit_test/tend_wounds/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	patient.take_overall_damage(100, 100)

	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)

	// Test that tending wounds actually lowers damage
	var/datum/surgery_step/heal/brute/basic/basic_brute_heal = new
	basic_brute_heal.success(user, patient, BODY_ZONE_CHEST)
	TEST_ASSERT(patient.getBruteLoss() < 100, "Tending brute wounds didn't lower brute damage ([patient.getBruteLoss()])")

	var/datum/surgery_step/heal/burn/basic/basic_burn_heal = new
	basic_burn_heal.success(user, patient, BODY_ZONE_CHEST)
	TEST_ASSERT(patient.getFireLoss() < 100, "Tending burn wounds didn't lower burn damage ([patient.getFireLoss()])")

	// Test that wearing clothing lowers heal amount
	var/mob/living/carbon/human/naked_patient = allocate(/mob/living/carbon/human)
	naked_patient.take_overall_damage(100)

	var/mob/living/carbon/human/clothed_patient = allocate(/mob/living/carbon/human)
	clothed_patient.equipOutfit(/datum/outfit/job/doctor, TRUE)
	clothed_patient.take_overall_damage(100)

	basic_brute_heal.success(user, naked_patient, BODY_ZONE_CHEST)
	basic_brute_heal.success(user, clothed_patient, BODY_ZONE_CHEST)

	TEST_ASSERT(naked_patient.getBruteLoss() < clothed_patient.getBruteLoss(), "Naked patient did not heal more from wounds tending than a clothed patient")

/datum/unit_test/surgery_sites/proc/change_plan(mob/living/patient, datum/surgery/operation, list/steps)
	SIGNAL_HANDLER
	if(operation.operated_limb_id == "upper_left")
		steps.Insert(1, /datum/surgery_step/clamp_bleeders)

/datum/unit_test/surgery_sites/Run()
	var/mob/living/carbon/human/patient = allocate_four_arm_body()
	var/mob/living/carbon/human/other = allocate_four_arm_body()
	var/obj/item/bodypart/lower = patient.get_bodypart(BODY_ZONE_L_ARM)
	var/obj/item/bodypart/upper = patient.get_bodypart("upper_left")
	var/datum/surgery/organ_manipulation/soft/prototype = locate(/datum/surgery/organ_manipulation/soft) in GLOB.surgeries_list
	var/list/choices = surgery_limb_choices(patient, BODY_ZONE_L_ARM)
	TEST_ASSERT(length(choices) == 2 && choices[choices[1]] != choices[choices[2]], "Две левые руки объединены в один пункт меню.")
	RegisterSignal(patient, COMSIG_MOB_SURGERY_PLAN, PROC_REF(change_plan))
	var/datum/surgery/first = allocate(prototype.type, patient, BODY_ZONE_L_ARM, lower)
	var/datum/surgery/second = allocate(prototype.type, patient, BODY_ZONE_L_ARM, upper)
	var/datum/surgery/control = allocate(prototype.type, other, BODY_ZONE_L_ARM, other.get_bodypart("upper_left"))
	TEST_ASSERT(first.has_current_target() && second.has_current_target() && first.operated_bodypart != second.operated_bodypart, "Операции не разделили доступ к двум рукам.")
	TEST_ASSERT(second.steps[1] == /datum/surgery_step/clamp_bleeders && length(second.steps) == length(first.steps) + 1, "Индивидуальный план не изменился.")
	TEST_ASSERT(first.steps[1] == /datum/surgery_step/incise && prototype.steps[1] == first.steps[1] && control.steps[1] == first.steps[1], "Правка плана изменила другую руку, образец или пациента.")
	UnregisterSignal(patient, COMSIG_MOB_SURGERY_PLAN)
	allocated += upper
	upper.drop_limb()
	TEST_ASSERT(QDELETED(second) && !QDELETED(first) && first.has_current_target(), "Потеря дополнительной руки отменила соседний разрез либо оставила старый.")
	var/obj/item/bodypart/donor = other.get_bodypart("upper_left")
	allocated += donor
	donor.drop_limb()
	var/datum/surgery/prosthetic_replacement/replacement = allocate(/datum/surgery/prosthetic_replacement)
	var/datum/surgery_site/site = allocate(/datum/surgery_site, replacement, patient, BODY_ZONE_L_ARM, "upper_left")
	TEST_ASSERT(!site.part && site.matches(replacement, patient, BODY_ZONE_L_ARM) && !site.matches(replacement, other, BODY_ZONE_L_ARM), "Пустое место не привязано к конкретному пациенту.")
	var/datum/surgery/empty = allocate(replacement.type, patient, BODY_ZONE_L_ARM, null, "upper_left")
	TEST_ASSERT(empty.has_current_target() && donor.attach_limb(patient, FALSE, "upper_left"), "Не удалось занять выбранное пустое место.")
	TEST_ASSERT(QDELETED(empty) && !site.matches(replacement, patient, BODY_ZONE_L_ARM) && first.has_current_target(), "Установка протеза не отменила только его собственный снимок.")
	var/datum/surgery/stale = new /datum/surgery/organ_manipulation/soft(patient, BODY_ZONE_L_ARM, upper, "upper_left")
	TEST_ASSERT(QDELETED(stale) && length(patient.surgeries) == 1, "Конструктор молча выбрал заменённую конечность.")

/datum/unit_test/surgery_signal_cancellation/proc/invalidate_plan(mob/living/carbon/patient, datum/surgery/operation, list/steps)
	SIGNAL_HANDLER
	operation.operated_bodypart = patient.get_bodypart(BODY_ZONE_R_ARM)

/datum/unit_test/surgery_signal_cancellation/proc/delete_operation(mob/living/patient, datum/surgery/operation)
	SIGNAL_HANDLER
	qdel(operation)

/datum/unit_test/surgery_signal_cancellation/proc/delete_patient(mob/living/patient)
	SIGNAL_HANDLER
	qdel(patient)

/datum/unit_test/surgery_signal_cancellation/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/obj/item/bodypart/arm = patient.get_bodypart(BODY_ZONE_L_ARM)
	RegisterSignal(patient, COMSIG_MOB_SURGERY_PLAN, PROC_REF(invalidate_plan))
	var/datum/surgery/operation = new /datum/surgery/amputation(patient, BODY_ZONE_L_ARM, arm)
	TEST_ASSERT(QDELETED(operation) && !length(patient.surgeries), "Подмена конечности при подготовке плана зарегистрировала операцию.")
	UnregisterSignal(patient, COMSIG_MOB_SURGERY_PLAN)
	RegisterSignal(patient, COMSIG_MOB_SURGERY_STARTED, PROC_REF(delete_operation))
	operation = new /datum/surgery/amputation(patient, BODY_ZONE_L_ARM, arm)
	TEST_ASSERT(QDELETED(operation) && !length(patient.surgeries), "Снятая при старте операция осталась на пациенте.")
	UnregisterSignal(patient, COMSIG_MOB_SURGERY_STARTED)
	RegisterSignal(patient, COMSIG_MOB_SURGERY_PLAN, PROC_REF(delete_patient))
	operation = new /datum/surgery/amputation(patient, BODY_ZONE_L_ARM, arm)
	TEST_ASSERT(QDELETED(patient) && QDELETED(operation), "Удаление пациента во время планирования оставило незарегистрированную операцию.")

/datum/unit_test/surgery_click_cancellation/proc/change_zone(mob/living/patient, datum/surgery/operation, mob/user)
	SIGNAL_HANDLER
	user.zone_selected = BODY_ZONE_HEAD

/datum/unit_test/surgery_click_cancellation/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	patient.set_resting(TRUE, TRUE)
	surgeon.zone_selected = BODY_ZONE_L_ARM
	var/datum/surgery/operation = allocate(/datum/surgery/organ_manipulation/soft, patient, BODY_ZONE_L_ARM, patient.get_bodypart(BODY_ZONE_L_ARM))
	var/obj/item/implanter/injector = allocate(/obj/item/implanter)
	var/obj/item/implant/tracking/tracker = allocate(/obj/item/implant/tracking, injector)
	injector.imp = tracker
	TEST_ASSERT(surgeon.put_in_active_hand(injector), "Не удалось подготовить имплантер.")
	var/initial_step = operation.steps.Find(/datum/surgery_step/manipulate_organs)
	operation.status = initial_step
	TEST_ASSERT(continue_surgery(patient, surgeon, INTENT_HELP), "Несовместимый имплантер перешёл к обычной инъекции.")
	TEST_ASSERT(!operation.step_in_progress && operation.status == initial_step && injector.imp == tracker && !tracker.imp_in, "Отмена изменила шаг или израсходовала имплант.")
	var/datum/surgery_step/step = allocate(/datum/surgery_step/manipulate_organs)
	RegisterSignal(patient, COMSIG_MOB_CHECK_SURGERY, PROC_REF(change_zone))
	TEST_ASSERT(!step.can_resume(surgeon, patient, BODY_ZONE_L_ARM, injector, operation, initial_step), "Разрешение пережило смену зоны в обработчике допуска.")
	UnregisterSignal(patient, COMSIG_MOB_CHECK_SURGERY)
	TEST_ASSERT(!continue_surgery(patient, surgeon, INTENT_HELP), "Операция перехватила действие на другой зоне.")

/datum/unit_test/surgery_slime_site/Run()
	var/mob/living/simple_animal/slime/slime = allocate(/mob/living/simple_animal/slime)
	var/mob/living/simple_animal/slime/other = allocate(/mob/living/simple_animal/slime)
	slime.death()
	other.death()
	var/datum/surgery/core_removal/prototype = allocate(/datum/surgery/core_removal)
	var/datum/surgery_site/site = allocate(/datum/surgery_site, prototype, slime, BODY_ZONE_HEAD)
	TEST_ASSERT(site.matches(prototype, slime, BODY_ZONE_HEAD) && !site.matches(prototype, other, BODY_ZONE_HEAD) && !site.matches(prototype, slime, BODY_ZONE_CHEST), "Доступ к ядру слайма не сохранил пациента и зону.")
	var/datum/surgery/core_removal/operation = allocate(prototype.type, slime, BODY_ZONE_HEAD)
	TEST_ASSERT(operation.has_current_target() && !operation.operated_limb_id && !operation.lying_required, "Для операции на слайме понадобилась конечность углеродного тела.")
	slime.revive()
	TEST_ASSERT(!operation.has_current_target(), "После оживления слайма остался доступ к ядру.")

/datum/unit_test/surgery_after_wait
	var/checks = 0

/datum/unit_test/surgery_after_wait/proc/revoke(mob/living/patient, datum/surgery/operation)
	SIGNAL_HANDLER
	if(operation.step_in_progress && ++checks == 2)
		return COMPONENT_CANCEL_SURGERY

/datum/unit_test/surgery_after_wait/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/surgeon = allocate_minded_human()
	patient.set_resting(TRUE, TRUE)
	surgeon.zone_selected = BODY_ZONE_L_ARM
	var/obj/item/bodypart/arm = patient.get_bodypart(BODY_ZONE_L_ARM)
	var/datum/surgery/operation = allocate(/datum/surgery/augmentation, patient, BODY_ZONE_L_ARM, arm)
	var/obj/item/stack/sheet/metal/stock = allocate(/obj/item/stack/sheet/metal, surgeon, 5)
	TEST_ASSERT(surgeon.put_in_active_hand(stock), "Не удалось подготовить металл.")
	operation.steps = list(/datum/surgery_step/add_plating)
	var/datum/surgery_step/add_plating/step = allocate(/datum/surgery_step/add_plating)
	step.time = 0
	RegisterSignal(patient, COMSIG_MOB_CHECK_SURGERY, PROC_REF(revoke))
	TEST_ASSERT(step.try_op(surgeon, patient, BODY_ZONE_L_ARM, stock, operation), "Отказ после ожидания не поглотил клик.")
	TEST_ASSERT(checks == 2 && QDELETED(operation) && !length(patient.surgeries), "После ожидания не перепроверен допуск к вмешательству.")
	TEST_ASSERT(stock.amount == 5 && !arm.get_damage(), "Отмена после ожидания списала металл или нанесла штраф за провал.")
	UnregisterSignal(patient, COMSIG_MOB_CHECK_SURGERY)
	stock.use(1)
	TEST_ASSERT(!step.success(surgeon, patient, BODY_ZONE_L_ARM, stock, operation) && stock.amount == 4, "Четырёх листов хватило вместо пяти.")

/datum/unit_test/surgery_synthtissue/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	var/obj/item/organ/liver = patient.getorganslot(ORGAN_SLOT_LIVER)
	var/datum/surgery/operation = allocate(/datum/surgery/graft_synthtissue, patient, BODY_ZONE_CHEST, patient.get_bodypart(BODY_ZONE_CHEST))
	var/datum/surgery_step/graft_synthtissue/step = allocate(/datum/surgery_step/graft_synthtissue)
	var/obj/item/hemostat/tool = allocate(/obj/item/hemostat)
	patient.reagents.add_reagent(/datum/reagent/synthtissue, 10)
	var/datum/reagent/synthtissue/tissue = patient.reagents.get_reagent(/datum/reagent/synthtissue)
	tissue.data["grown_volume"] = 80
	liver.setOrganDamage(30)
	step.chosen_organ = liver
	TEST_ASSERT(step.selection_valid(surgeon, patient, BODY_ZONE_CHEST, tool, operation) && tissue.volume == 10, "Проверка выбора израсходовала ткань.")
	liver.Remove(TRUE)
	allocated += liver
	TEST_ASSERT(!step.consume_attempt(surgeon, patient, tool, operation) && tissue.volume == 10, "Снятый орган израсходовал синтетическую ткань.")
	TEST_ASSERT(liver.Insert(patient, TRUE), "Не удалось вернуть орган.")
	TEST_ASSERT(step.consume_attempt(surgeon, patient, tool, operation) && !patient.reagents.has_reagent(/datum/reagent/synthtissue), "Не списана последняя доза ткани.")
	TEST_ASSERT(step.success(surgeon, patient, BODY_ZONE_CHEST, tool, operation) && liver.damage == 12, "Изменена формула восстановления органа.")
	TEST_ASSERT(!step.consume_attempt(surgeon, patient, tool, operation), "Повторное вмешательство не потребовало новой дозы.")

/datum/unit_test/surgery_cardioversion/proc/deny_power(obj/item/shockpaddles/paddles, mob/user)
	SIGNAL_HANDLER
	return COMPONENT_DEFIB_STOP

/datum/unit_test/surgery_cardioversion/proc/refuse_revival(mob/living/patient)
	SIGNAL_HANDLER
	ADD_TRAIT(patient, TRAIT_NOCLONE, REF(src))

/datum/unit_test/surgery_cardioversion/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/econ_test_patient)
	var/mob/living/carbon/human/surgeon = allocate_minded_human()
	patient.mind_initialize()
	patient.death()
	surgeon.a_intent = INTENT_HELP
	surgeon.zone_selected = BODY_ZONE_CHEST
	var/datum/surgery/operation = allocate(/datum/surgery/cardioversion, patient, BODY_ZONE_CHEST, patient.get_bodypart(BODY_ZONE_CHEST))
	TEST_ASSERT(!QDELETED(operation) && operation.operated_organ?.resolve() == patient.getorganslot(ORGAN_SLOT_HEART), "Разрез не закреплён за сердцем пациента.")
	operation.status = operation.steps.Find(/datum/surgery_step/ventricular_electrotherapy)
	var/datum/surgery_step/ventricular_electrotherapy/step = allocate(/datum/surgery_step/ventricular_electrotherapy)
	var/obj/item/defibrillator/unit = allocate(/obj/item/defibrillator/loaded)
	var/obj/item/shockpaddles/paddles = unit.paddles
	var/charge = unit.cell.charge
	TEST_ASSERT(step.preop(surgeon, patient, BODY_ZONE_CHEST, paddles, operation) == -1, "Подготовка прошла без захвата электродов.")
	paddles.wielded = TRUE
	paddles.busy = TRUE
	TEST_ASSERT(!paddles.ready_for_use(surgeon), "Один комплект подключился к двум пациентам.")
	paddles.busy = FALSE
	paddles.cooldown = TRUE
	TEST_ASSERT(!paddles.ready_for_use(surgeon), "Подготовка прошла во время перезарядки.")
	paddles.cooldown = FALSE
	unit.cell.charge = 0
	TEST_ASSERT(!paddles.ready_for_use(surgeon), "Разряженную ячейку не перепроверили.")
	unit.cell.charge = charge
	RegisterSignal(paddles, COMSIG_DEFIBRILLATOR_CHECK, PROC_REF(deny_power))
	TEST_ASSERT(!paddles.ready_for_use(surgeon), "Электроды проигнорировали запрет модуля.")
	UnregisterSignal(paddles, COMSIG_DEFIBRILLATOR_CHECK)
	surgeon.a_intent = INTENT_DISARM
	TEST_ASSERT(step.preop(surgeon, patient, BODY_ZONE_CHEST, paddles, operation) == -1 && unit.cell.charge == charge, "Нелечебное намерение привело к разряду.")
	surgeon.a_intent = INTENT_HELP
	TEST_ASSERT(step.preop(surgeon, patient, BODY_ZONE_CHEST, paddles, operation) != -1 && step.attempt.current(), "Не удалось начать кардиоверсию.")
	var/obj/item/organ/old_heart = patient.getorganslot(ORGAN_SLOT_HEART)
	var/obj/item/organ/heart/new_heart = allocate(/obj/item/organ/heart)
	TEST_ASSERT(new_heart.Insert(patient, TRUE), "Подмена сердца не удалась.")
	allocated += old_heart
	TEST_ASSERT(!step.attempt.current() && !operation.has_current_target(), "Подмена сердца не прервала старую попытку.")
	TEST_ASSERT(!step.success(surgeon, patient, BODY_ZONE_CHEST, paddles, operation) && unit.cell.charge == charge && !paddles.busy, "Прерванный шаг израсходовал заряд или оставил электроды занятыми.")
	var/datum/resuscitation/attempt = allocate(/datum/resuscitation, patient)
	RegisterSignal(patient, COMSIG_LIVING_REVIVE, PROC_REF(refuse_revival))
	TEST_ASSERT(!attempt.restart() && patient.stat == DEAD, "Поздний отказ реанимации был засчитан как успех.")
	UnregisterSignal(patient, COMSIG_LIVING_REVIVE)
	REMOVE_TRAIT(patient, TRAIT_NOCLONE, REF(src))
	TEST_ASSERT(!attempt.failure_reason(DEFIB_TIME_LIMIT * 10, 0) && attempt.restart() && patient.stat != DEAD, "Общий путь реанимации не вернул жизнеспособного пациента.")
	TEST_ASSERT(!attempt.restart(), "Один разряд повторно оживил живого пациента.")

/datum/unit_test/surgery_contents/Run()
	var/mob/living/carbon/human/patient = allocate_four_arm_body()
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	var/datum/surgery_step/manipulate_organs/step = allocate(/datum/surgery_step/manipulate_organs)
	var/datum/surgery/operation = allocate(/datum/surgery/organ_manipulation, patient, BODY_ZONE_CHEST)
	var/obj/item/organ_storage/bag = allocate(/obj/item/organ_storage)
	var/obj/item/organ/liver/original = patient.getorganslot(ORGAN_SLOT_LIVER)
	var/obj/item/organ/liver/first = allocate(/obj/item/organ/liver, bag)
	TEST_ASSERT(surgeon.put_in_active_hand(bag) && step.preop(surgeon, patient, BODY_ZONE_CHEST, bag, operation) != -1, "Не удалось выбрать печень в сумке.")
	first.forceMove(get_turf(surgeon))
	var/obj/item/organ/liver/second = allocate(/obj/item/organ/liver, bag)
	TEST_ASSERT(!step.success(surgeon, patient, BODY_ZONE_CHEST, bag, operation) && second.loc == bag && original.owner == patient, "Подмена содержимого сумки не отменила шаг.")
	TEST_ASSERT(step.preop(surgeon, patient, BODY_ZONE_CHEST, bag, operation) != -1 && first.Insert(patient), "Не удалась контрольная пересадка.")
	allocated += original
	TEST_ASSERT(!step.success(surgeon, patient, BODY_ZONE_CHEST, bag, operation) && first.owner == patient && second.loc == bag, "Подмена органа в теле не отменила шаг.")
	surgeon.dropItemToGround(bag)
	var/obj/item/bodypart/arm = patient.get_bodypart("upper_left")
	arm.module_sockets = list(LIMB_SOCKET_AUGMENT = /obj/item/organ/cyberimp/arm, "tracker" = /obj/item/implant/tracking)
	var/datum/surgery/access = allocate(/datum/surgery/organ_manipulation/soft, patient, BODY_ZONE_L_ARM, arm)
	var/obj/item/implanter/injector = allocate(/obj/item/implanter)
	var/obj/item/implant/tracking/tracker = allocate(/obj/item/implant/tracking, injector)
	injector.imp = tracker
	TEST_ASSERT(surgeon.put_in_active_hand(injector) && step.preop(surgeon, patient, BODY_ZONE_L_ARM, injector, access) != -1, "Не удалось выбрать модуль имплантера.")
	var/datum/limb_mount/old_plan = step.mount_plan
	tracker.forceMove(get_turf(surgeon))
	injector.imp = allocate(/obj/item/implant/tracking, injector)
	TEST_ASSERT(!step.success(surgeon, patient, BODY_ZONE_L_ARM, injector, access) && !tracker.imp_in && injector.imp.loc == injector && !arm.module_at("tracker"), "Подмена импланта выполнила установку.")
	surgeon.dropItemToGround(injector)
	var/obj/item/organ/cyberimp/arm/mantis_blade/blades = allocate(/obj/item/organ/cyberimp/arm/mantis_blade)
	TEST_ASSERT(surgeon.put_in_active_hand(blades) && step.preop(surgeon, patient, BODY_ZONE_L_ARM, blades, access) != -1, "Не удалось выбрать парные гнёзда.")
	TEST_ASSERT(QDELETED(old_plan), "После нового выбора остался план имплантера.")
	var/obj/item/bodypart/other = patient.get_bodypart("upper_right")
	allocated += other
	other.drop_limb()
	var/obj/item/bodypart/replacement = allocate(/obj/item/bodypart/r_arm)
	TEST_ASSERT(replacement.attach_limb(patient, FALSE, "upper_right"), "Не удалось заменить вторую опору.")
	TEST_ASSERT(access.has_current_target() && !step.success(surgeon, patient, BODY_ZONE_L_ARM, blades, access), "Подмена второй опоры не отменила установку.")
	TEST_ASSERT(surgeon.is_holding(blades) && !patient.limb_modules, "Предмет исчез из руки или подключился к телу.")
	var/datum/limb_mount/pair_plan = step.mount_plan
	qdel(step)
	TEST_ASSERT(QDELETED(pair_plan), "Удаление шага оставило временный план пары.")

/datum/unit_test/surgery_cavity/proc/refuse_transfer(obj/item/item)
	SIGNAL_HANDLER
	return TRUE

/datum/unit_test/surgery_cavity/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	var/obj/item/bodypart/chest/chest = patient.get_bodypart(BODY_ZONE_CHEST)
	var/datum/surgery/operation = allocate(/datum/surgery/cavity_implant, patient, BODY_ZONE_CHEST, chest)
	var/datum/surgery_step/handle_cavity/step = allocate(/datum/surgery_step/handle_cavity)
	var/obj/item/pen/pen = allocate(/obj/item/pen)
	TEST_ASSERT(surgeon.put_in_active_hand(pen) && step.preop(surgeon, patient, BODY_ZONE_CHEST, pen, operation) != -1, "Не удалось подготовить имплантацию.")
	RegisterSignal(pen, COMSIG_MOB_ITEM_DROPPING, PROC_REF(refuse_transfer))
	TEST_ASSERT(!step.success(surgeon, patient, BODY_ZONE_CHEST, pen, operation) && !chest.cavity_item && surgeon.is_holding(pen), "Полость присвоила оставшийся в руке предмет.")
	UnregisterSignal(pen, COMSIG_MOB_ITEM_DROPPING)
	TEST_ASSERT(step.success(surgeon, patient, BODY_ZONE_CHEST, pen, operation) && chest.cavity_item == pen && pen.loc == patient, "Предмет не попал в полость.")
	TEST_ASSERT(step.preop(surgeon, patient, BODY_ZONE_CHEST, null, operation) != -1, "Не удалось начать извлечение.")
	pen.forceMove(get_turf(patient))
	var/obj/item/pen/other = allocate(/obj/item/pen, patient)
	TEST_ASSERT(!chest.cavity_item && chest.bind_cavity_item(other), "Внешнее перемещение сохранило занятую полость.")
	TEST_ASSERT(!step.success(surgeon, patient, BODY_ZONE_CHEST, null, operation) && chest.cavity_item == other, "Шаг извлёк подменённый предмет.")
	qdel(other)
	TEST_ASSERT(!chest.cavity_item && !QDELETED(pen), "Удаление предмета не освободило полость.")

/datum/unit_test/surgery_healing/proc/reject_healing(obj/item/bodypart/limb)
	SIGNAL_HANDLER
	return COMPONENT_LIMB_HEAL_BLOCKED

/datum/unit_test/surgery_healing/Run()
	var/mob/living/carbon/human/patient = allocate_four_arm_body()
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	var/obj/item/bodypart/arm = patient.get_bodypart("upper_left")
	var/datum/surgery/operation = allocate(/datum/surgery/healing/brute/basic, patient, BODY_ZONE_CHEST)
	var/datum/surgery_step/heal/heal = allocate(/datum/surgery_step/heal/brute/basic)
	arm.brute_dam = 3
	ADD_TRAIT(patient, TRAIT_NONATURALHEAL, BLOODSUCKER_TRAIT)
	TEST_ASSERT(heal.should_repeat(surgeon, patient, null, operation), "Собственный источник вампира помешал лечению.")
	ADD_TRAIT(patient, TRAIT_NONATURALHEAL, REF(src))
	TEST_ASSERT(!heal.should_repeat(surgeon, patient, null, operation) && !heal.success(surgeon, patient, BODY_ZONE_CHEST, null, operation), "Второй источник запрета лечения не учтён.")
	REMOVE_TRAIT(patient, TRAIT_NONATURALHEAL, REF(src))
	REMOVE_TRAIT(patient, TRAIT_NONATURALHEAL, BLOODSUCKER_TRAIT)
	arm.change_bodypart_status(BODYPART_HYBRID, FALSE, TRUE)
	TEST_ASSERT(!heal.should_repeat(surgeon, patient, null, operation), "Гибридная рука без разрешения доступна органической обработке.")
	var/datum/component/protean_limb/cover = arm.AddComponent(/datum/component/protean_limb)
	RegisterSignal(arm, COMSIG_BODYPART_CHECK_HEALING, PROC_REF(reject_healing))
	TEST_ASSERT(!heal.success(surgeon, patient, BODY_ZONE_CHEST, null, operation) && arm.brute_dam == 3, "Разрешение компонента обошло запрет лечения.")
	UnregisterSignal(arm, COMSIG_BODYPART_CHECK_HEALING)
	TEST_ASSERT(heal.success(surgeon, patient, BODY_ZONE_CHEST, null, operation) && !arm.brute_dam && !heal.should_repeat(surgeon, patient, null, operation), "Лечение не остановилось после последней раны.")
	qdel(cover)
	arm.change_bodypart_status(BODYPART_ROBOTIC, FALSE, TRUE)
	arm.burn_dam = 3
	var/datum/surgery_step/robot_heal/repair = allocate(/datum/surgery_step/robot_heal/basic)
	var/obj/item/stack/cable_coil/cable = allocate(/obj/item/stack/cable_coil, surgeon, 2)
	repair.implement_type = repair.get_implement_type(cable)
	RegisterSignal(arm, COMSIG_BODYPART_CHECK_HEALING, PROC_REF(reject_healing))
	TEST_ASSERT(!repair.success(surgeon, patient, BODY_ZONE_CHEST, cable, null) && cable.amount == 2, "Недоступная часть израсходовала кабель.")
	UnregisterSignal(arm, COMSIG_BODYPART_CHECK_HEALING)
	TEST_ASSERT(repair.success(surgeon, patient, BODY_ZONE_CHEST, cable, null) && !arm.burn_dam && cable.amount == 1, "Ремонт выбрал чужую руку или дважды списал кабель.")
	TEST_ASSERT(!repair.should_repeat(surgeon, patient, cable, null) && !repair.success(surgeon, patient, BODY_ZONE_CHEST, cable, null) && cable.amount == 1, "Ремонт повторился без повреждений.")
	var/obj/item/bodypart/chest = patient.get_bodypart(BODY_ZONE_CHEST)
	var/obj/item/stack/medical/gauze/roll = allocate(/obj/item/stack/medical/gauze, surgeon, 1)
	roll.sanitization = 8
	roll.absorption_capacity = 12
	TEST_ASSERT(chest.apply_gauze(roll), "Не удалось наложить первую повязку.")
	var/obj/item/stack/medical/gauze/previous = chest.current_gauze
	TEST_ASSERT(previous != roll && !QDELETED(previous) && previous.sanitization == 8 && previous.absorption_capacity == 12, "Последняя единица потеряла свойства перевязочного материала.")
	var/obj/item/robot_module/module = allocate(/obj/item/robot_module)
	var/obj/item/stack/medical/gauze/cyborg/supply = allocate(/obj/item/stack/medical/gauze/cyborg, module, 5)
	supply.source.energy = supply.cost - 1
	TEST_ASSERT(!chest.apply_gauze(supply) && chest.current_gauze == previous && !QDELETED(previous), "Неоплаченная повязка заменила прежнюю.")

/datum/unit_test/surgery_committed
	var/completed = 0

/datum/unit_test/surgery_committed/proc/close_access(mob/living/patient, datum/surgery/operation)
	SIGNAL_HANDLER
	completed++
	qdel(operation)

/datum/unit_test/surgery_committed/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/surgeon = allocate_minded_human()
	var/obj/item/hemostat/tool = allocate(/obj/item/hemostat)
	TEST_ASSERT(surgeon.put_in_active_hand(tool), "Не удалось взять зажим.")
	surgeon.zone_selected = BODY_ZONE_CHEST
	patient.set_resting(TRUE, TRUE)
	ADD_TRAIT(patient, CAN_BE_OPERATED_WITHOUT_PAIN, REF(src))
	var/obj/item/bodypart/arm = patient.get_bodypart(BODY_ZONE_L_ARM)
	arm.brute_dam = 30
	var/datum/surgery/operation = allocate(/datum/surgery/healing/brute/basic, patient, BODY_ZONE_CHEST)
	operation.status = operation.steps.Find(/datum/surgery_step/heal/brute/basic)
	operation.success_multiplier = 1
	var/datum/surgery_step/step = operation.get_surgery_step()
	allocated += step
	step.time = 0
	RegisterSignal(patient, COMSIG_MOB_SURGERY_STEP_SUCCESS, PROC_REF(close_access))
	TEST_ASSERT(step.try_op(surgeon, patient, BODY_ZONE_CHEST, tool, operation), "Успех с удалением операции не поглотил действие.")
	TEST_ASSERT(completed == 1 && QDELETED(operation) && arm.brute_dam > 0 && arm.brute_dam < 30, "Удалённая операция повторилась или не применила первый шаг.")
	UnregisterSignal(patient, COMSIG_MOB_SURGERY_STEP_SUCCESS)
	REMOVE_TRAIT(patient, CAN_BE_OPERATED_WITHOUT_PAIN, REF(src))

// Сама голова и её мозг остаются прежними, пока хирург работает уже с другим сознанием.
/datum/unit_test/surgery_mind/Run()
	var/mob/living/carbon/human/patient = allocate_minded_human()
	var/mob/living/carbon/human/other = allocate_minded_human()
	var/mob/living/carbon/human/destination = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	var/obj/item/hemostat/tool = allocate(/obj/item/hemostat)
	var/datum/surgery/operation = allocate(/datum/surgery/advanced/brainwashing, patient, BODY_ZONE_HEAD, patient.get_bodypart(BODY_ZONE_HEAD))
	var/datum/surgery_step/brainwash/step = allocate(/datum/surgery_step/brainwash)
	step.objective = "Контрольная директива"
	step.selected_mind = WEAKREF(patient.mind)
	TEST_ASSERT(step.selection_valid(surgeon, patient, BODY_ZONE_HEAD, tool, operation), "Исходное сознание не прошло проверку.")
	TEST_ASSERT(patient.mind.try_transfer_from(patient, destination) && other.mind.try_transfer_from(other, patient), "Не удалась контрольная смена личности.")
	TEST_ASSERT(operation.has_current_target() && !step.selection_valid(surgeon, patient, BODY_ZONE_HEAD, tool, operation), "Смена разума не отменила выбор при том же мозге.")
	TEST_ASSERT(!step.success(surgeon, patient, BODY_ZONE_HEAD, tool, operation), "Директива перешла новой личности.")
	step.failure(surgeon, patient, BODY_ZONE_HEAD, tool, operation)
	TEST_ASSERT_EQUAL(patient.getOrganLoss(ORGAN_SLOT_BRAIN), 0, "Отменённое вмешательство повредило мозг.")

/datum/unit_test/surgery_necrotic_revival/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	var/datum/species/human/variant = new
	variant.set_organ_socket(ORGAN_SLOT_BRAIN, variant.resolve_organ_socket(ORGAN_SLOT_BRAIN).socket, BODY_ZONE_CHEST)
	patient.set_species(variant)
	var/datum/surgery/advanced/necrotic_revival/procedure = allocate(/datum/surgery/advanced/necrotic_revival, patient, BODY_ZONE_CHEST, patient.get_bodypart(BODY_ZONE_CHEST))
	var/datum/surgery_step/bionecrosis/step = allocate(/datum/surgery_step/bionecrosis)
	TEST_ASSERT(!QDELETED(procedure) && procedure.can_operate_at(patient, BODY_ZONE_CHEST) && !procedure.can_operate_at(patient, BODY_ZONE_HEAD) && procedure.validate_target(surgeon), "Разрез не совпал с реальным местом мозга.")
	var/obj/item/organ/infection/other = implant_infection(patient, /obj/item/organ/infection/undead)
	TEST_ASSERT(other && !step.selection_valid(surgeon, patient, BODY_ZONE_CHEST, null, procedure), "После ожидания этап не заметил занятое место.")
	TEST_ASSERT(!step.success(surgeon, patient, BODY_ZONE_CHEST, null, procedure) && other.installed_in(patient), "Бионекроз вытеснил чужой орган.")
	other.remove_from_host(patient)
	var/obj/item/organ/brain/replacement = allocate(/obj/item/organ/brain)
	TEST_ASSERT(replacement.Insert(patient, TRUE, TRUE, FALSE), "Не удалось подменить мозг.")
	TEST_ASSERT(!step.success(surgeon, patient, BODY_ZONE_CHEST, null, procedure) && !patient.getorganslot(ORGAN_SLOT_ZOMBIE), "Старая операция затронула другой мозг.")
	TEST_ASSERT(!procedure.validate_target(surgeon) && QDELETED(procedure), "Прежний разрез остался активным.")
	procedure = allocate(/datum/surgery/advanced/necrotic_revival, patient, BODY_ZONE_CHEST, patient.get_bodypart(BODY_ZONE_CHEST))
	TEST_ASSERT(step.success(surgeon, patient, BODY_ZONE_CHEST, null, procedure), "Первичное вмешательство не сработало.")
	var/obj/item/organ/infection/romerol/infection = patient.getorganslot(ORGAN_SLOT_ZOMBIE)
	TEST_ASSERT(istype(infection) && infection.zone == BODY_ZONE_CHEST && procedure.validate_target(surgeon), "После успеха недоступно закрытие разреза либо орган попал в голову.")
