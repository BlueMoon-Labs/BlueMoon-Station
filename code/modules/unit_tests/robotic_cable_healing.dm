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
