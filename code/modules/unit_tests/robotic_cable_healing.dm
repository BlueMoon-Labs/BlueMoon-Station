/datum/unit_test/robotic_cable_healing_reusable/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	patient.set_species(/datum/species/mammal/synthetic)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, EAST))
	user.zone_selected = BODY_ZONE_L_ARM
	var/obj/item/bodypart/arm = patient.get_bodypart(user.zone_selected)
	TEST_ASSERT(arm?.is_robotic_limb(), "Предпосылка: у синтетика роботизированная рука.")

	var/obj/item/stack/cable_coil/cable = allocate(/obj/item/stack/cable_coil, user, 5)
	TEST_ASSERT(user.put_in_active_hand(cable), "Предпосылка: провода в активной руке ремонтирующего.")
	var/initial_amount = cable.amount

	for(var/repair_cycle in 1 to 2)
		arm.receive_damage(burn = 10, wound_bonus = CANT_WOUND)
		TEST_ASSERT(arm.burn_dam > 0 && arm.burn_dam <= 15, "Предпосылка: ожог устраняется за один шаг ремонта.")
		cable.attack(patient, user)
		var/deadline = world.time + 5 SECONDS
		UNTIL(!cable.robotic_healing_in_process || world.time > deadline)
		TEST_ASSERT(!cable.robotic_healing_in_process, "Цикл [repair_cycle]: автоматический ремонт не завершился.")
		TEST_ASSERT_EQUAL(arm.burn_dam, 0, "Цикл [repair_cycle]: ожоги должны быть устранены тем же мотком.")
		TEST_ASSERT_EQUAL(cable.amount, initial_amount - repair_cycle, "Цикл [repair_cycle]: расходуется один провод, повторная проверка здоровой руки бесплатна.")

	cable.attack(patient, user)
	TEST_ASSERT(!cable.robotic_healing_in_process, "Попытка ремонта здоровой руки не должна блокировать моток.")
	TEST_ASSERT_EQUAL(cable.amount, initial_amount - 2, "Попытка ремонта здоровой руки не должна расходовать провода.")

/// Обычный ожог без травмы проходит через обработчики предметов, включая проверки медицинского стека.
/datum/unit_test/robotic_chest_deep_burn/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	patient.set_species(/datum/species/mammal/synthetic)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, EAST))
	user.zone_selected = BODY_ZONE_CHEST
	user.a_intent = INTENT_HELP
	var/obj/item/bodypart/chest = patient.get_bodypart(BODY_ZONE_CHEST)
	chest.receive_damage(burn = 40, wound_bonus = CANT_WOUND)
	TEST_ASSERT(chest.threshhold_burn_passed && !length(patient.all_wounds), "Глубокий ожог груди без отдельной травмы.")
	var/obj/item/stack/cable_coil/coil = allocate(/obj/item/stack/cable_coil, user, 6)
	TEST_ASSERT(user.put_in_active_hand(coil), "Кабель в руке.")
	coil.melee_attack_chain(user, patient)
	TEST_ASSERT_EQUAL(chest.burn_dam, chest.threshhold_passed_mindamage, "Моток устраняет внешние ожоги до порога внутренних повреждений.")
	var/remaining = coil.amount
	patient.attackby(coil, user)
	TEST_ASSERT_EQUAL(coil.amount, remaining, "На пороге кабель больше не расходуется.")
	user.dropItemToGround(coil)
	var/obj/item/stack/medical/nanogel/gel = allocate(/obj/item/stack/medical/nanogel/one, user)
	gel.other_delay = 0
	TEST_ASSERT(user.put_in_active_hand(gel), "Наногель в руке.")
	patient.attackby(gel, user)
	TEST_ASSERT(!chest.threshhold_burn_passed && QDELETED(gel), "Последняя доза наногеля снимает блокировку обычного ожога.")
	TEST_ASSERT(user.put_in_active_hand(coil), "Тот же моток снова в руке.")
	patient.attackby(coil, user)
	TEST_ASSERT_EQUAL(chest.burn_dam, 0, "После наногеля моток полностью устраняет ожог груди.")
	TEST_ASSERT_EQUAL(coil.amount, remaining - 1, "Остаточный ожог потребовал одну единицу кабеля.")

/datum/unit_test/robotic_chest_burn_with_wiring_failure/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	patient.set_species(/datum/species/mammal/synthetic)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, EAST))
	user.zone_selected = BODY_ZONE_CHEST
	user.a_intent = INTENT_HELP
	var/obj/item/bodypart/chest = patient.get_bodypart(BODY_ZONE_CHEST)
	chest.receive_damage(burn = 40, wound_bonus = CANT_WOUND)
	var/datum/wound/burn/critical/wiring = new
	wiring.apply_wound(chest, silent = TRUE)
	TEST_ASSERT(!QDELETED(wiring) && wiring.synthetic_mode, "Полный отказ проводки на груди.")
	wiring.base_treat_time = 0
	var/obj/item/stack/cable_coil/coil = allocate(/obj/item/stack/cable_coil, user, 8)
	TEST_ASSERT(user.put_in_active_hand(coil), "Кабель в руке.")
	coil.melee_attack_chain(user, patient)
	TEST_ASSERT_EQUAL(chest.burn_dam, chest.threshhold_passed_mindamage, "Замена проводки одновременно устраняет внешние ожоги груди.")
	TEST_ASSERT_EQUAL(coil.amount, 2, "Ожоги и проводка не требуют двойного расхода кабеля.")
	user.dropItemToGround(coil)
	var/obj/item/stack/medical/nanogel/gel = allocate(/obj/item/stack/medical/nanogel, user, 2)
	TEST_ASSERT(user.put_in_active_hand(gel), "Наногель в руке.")
	patient.attackby(gel, user)
	TEST_ASSERT(wiring.nanogel_active && !chest.threshhold_burn_passed && gel.amount == 1, "Одна доза восстанавливает цепи и открывает доступ к остаточному ожогу.")
	user.dropItemToGround(gel)
	TEST_ASSERT(user.put_in_active_hand(coil), "Тот же моток снова в руке.")
	patient.attackby(coil, user)
	TEST_ASSERT_EQUAL(chest.burn_dam, 0, "Работающий наногель не перехватывает ремонт ожога мотком.")
	TEST_ASSERT_EQUAL(coil.amount, 1, "Повторная замена проводки не требуется.")

/datum/unit_test/robotic_burn_with_hydraulics/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	patient.set_species(/datum/species/mammal/synthetic)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, EAST))
	user.zone_selected = BODY_ZONE_L_ARM
	user.a_intent = INTENT_HELP
	var/obj/item/bodypart/arm = patient.get_bodypart(user.zone_selected)
	arm.receive_damage(burn = 30, wound_bonus = CANT_WOUND)
	var/datum/wound/blunt/severe/hydraulics = new
	hydraulics.apply_wound(arm, silent = TRUE)
	TEST_ASSERT(!QDELETED(hydraulics), "Повреждение гидравлики на обожжённой руке.")
	hydraulics.base_treat_time = 0
	var/obj/item/stack/cable_coil/coil = allocate(/obj/item/stack/cable_coil, user, 4)
	TEST_ASSERT(user.put_in_active_hand(coil), "Кабель в руке.")
	patient.attackby(coil, user)
	TEST_ASSERT_EQUAL(arm.burn_dam, arm.threshhold_passed_mindamage, "Гидравлика не перехватывает ремонт ожогов кабелем.")
	user.dropItemToGround(coil)
	var/obj/item/stack/medical/nanogel/gel = allocate(/obj/item/stack/medical/nanogel, user, 3)
	gel.other_delay = 0
	TEST_ASSERT(user.put_in_active_hand(gel), "Наногель в руке.")
	patient.attackby(gel, user)
	TEST_ASSERT(hydraulics.nano_gelled, "Первая доза нанесена на гидравлику.")
	patient.attackby(gel, user)
	TEST_ASSERT(!arm.threshhold_burn_passed && gel.amount == 1, "Обработанная гидравлика не блокирует нанесение геля на ожог.")
