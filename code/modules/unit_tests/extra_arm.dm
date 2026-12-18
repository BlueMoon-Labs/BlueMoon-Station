/datum/unit_test/extra_arm_limit/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	for(var/expected_hands in 3 to 4)
		var/obj/item/extra_arm/installer = allocate(/obj/item/extra_arm)
		installer.attack_self(patient)
		TEST_ASSERT_EQUAL(length(patient.held_items), expected_hands, "Установщик должен добавлять одну руку до предела в четыре руки")
		TEST_ASSERT_EQUAL(length(patient.hand_bodyparts), expected_hands, "Для дополнительной руки должна появиться конечность")
		TEST_ASSERT(QDELETED(installer), "Успешно использованный установщик должен расходоваться")

	var/obj/item/extra_arm/spare_installer = allocate(/obj/item/extra_arm)
	for(var/attempt in 1 to 3)
		spare_installer.attack_self(patient)
		TEST_ASSERT_EQUAL(length(patient.held_items), 4, "Повторное использование не должно добавлять пятую руку")
		TEST_ASSERT_EQUAL(length(patient.hand_bodyparts), 4, "Отказ в установке не должен добавлять конечности")
		TEST_ASSERT(!QDELETED(spare_installer), "При достижении предела установщик не должен расходоваться")

	// Потеря руки не уменьшает число слотов и не позволяет обойти ограничение.
	var/obj/item/bodypart/extra_hand = patient.hand_bodyparts[4]
	extra_hand.drop_limb()
	TEST_ASSERT_NULL(patient.hand_bodyparts[4], "Дополнительная рука должна быть ампутирована перед проверкой ограничения")
	spare_installer.attack_self(patient)
	TEST_ASSERT_EQUAL(length(patient.held_items), 4, "Ампутация не должна позволять обойти предел рук")
	TEST_ASSERT(!QDELETED(spare_installer), "Неудачная установка после ампутации не должна расходовать установщик")

	// Персонажи, уже получившие больше четырёх рук, также не могут добавить ещё одну.
	patient.change_number_of_hands(5)
	spare_installer.attack_self(patient)
	TEST_ASSERT_EQUAL(length(patient.held_items), 5, "Установщик не должен добавлять руки сверх уже превышенного предела")
	TEST_ASSERT(!QDELETED(spare_installer), "Установщик не должен расходоваться при превышенном пределе")
