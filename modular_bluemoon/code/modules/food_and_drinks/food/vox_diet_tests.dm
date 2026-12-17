/// Checks ordinary and protected items without requiring a quirk or waiting on the bite timer.
/datum/unit_test/vox_junk_diet/Run() // Bluemoon ADD
	var/mob/living/carbon/human/eater = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	TEST_ASSERT_NULL(eater.GetComponent(/datum/component/vox_junk_diet), "Обычный человек не получает диету воксов.")
	eater.set_species(/datum/species/mammal/vox)
	var/datum/component/vox_junk_diet/diet = eater.GetComponent(/datum/component/vox_junk_diet)
	TEST_ASSERT_NOTNULL(diet, "Вокс получает диету от расы, а не от квирка.")
	eater.nutrition = NUTRITION_LEVEL_STARVING

	var/list/cases = list(
		/obj/item/stock_parts/capacitor = 5,
		/obj/item/stock_parts/manipulator/nano = 15,
		/obj/item/stock_parts/matter_bin/super = 30,
		/obj/item/stock_parts/micro_laser/quadultra = 0,
		/obj/item/stock_parts/cell/vox_spike = 0,
		/obj/item/paper = 4,
		/obj/item/trash/fried_vox = 4,
		/obj/item/cigbutt = 2,
		/obj/item/ammo_casing/spent = 2,
		/obj/item/circuitboard/machine/microwave = 20,
		/obj/item/circuitboard/machine/autolathe/secure = 0,
		/obj/item/circuitboard/computer/borgupload = 0,
		/obj/item/circuitboard/computer/communications = 0,
	)
	for(var/path in cases)
		var/obj/item/sample = allocate(path)
		TEST_ASSERT_EQUAL(diet.get_bite_nutrition(sample), cases[path], "Пищевая ценность [path].")

	var/obj/item/circuitboard/protected = allocate(/obj/item/circuitboard/computer/aiupload)
	TEST_ASSERT(eater.put_in_active_hand(protected), "Тестовая плата помещается в руку.")
	eater.a_intent = INTENT_HELP
	TEST_ASSERT(SEND_SIGNAL(eater, COMSIG_PARENT_ATTACKBY, protected, eater) & COMPONENT_NO_AFTERATTACK, "Клик по себе не пытается съесть аплоуд ИИ.")
	TEST_ASSERT(!diet.consume_bite(eater, protected) && !QDELETED(protected), "Защищённая плата не удаляется и не откусывается.")
	TEST_ASSERT_EQUAL(eater.nutrition, NUTRITION_LEVEL_STARVING, "Защищённая плата не даёт сытости.")
	eater.dropItemToGround(protected)

	var/obj/item/stack/sheet/cardboard/cardboard = allocate(/obj/item/stack/sheet/cardboard, run_loc_floor_bottom_left, 2)
	TEST_ASSERT(eater.put_in_active_hand(cardboard), "Картон помещается в руку.")
	TEST_ASSERT(diet.consume_bite(eater, cardboard), "Вокс может съесть картон.")
	TEST_ASSERT_EQUAL(cardboard.get_amount(), 1, "Укус съедает только одну единицу стопки.")
	eater.dropItemToGround(cardboard)

	var/obj/item/circuitboard/ordinary = allocate(/obj/item/circuitboard/machine/deep_fryer)
	TEST_ASSERT(eater.put_in_active_hand(ordinary), "Обычная плата помещается в руку.")
	for(var/bite in 1 to 2)
		TEST_ASSERT(diet.consume_bite(eater, ordinary) && !QDELETED(ordinary), "Плата остаётся до третьего укуса.")
		TEST_ASSERT_EQUAL(ordinary.vox_bites_taken, bite, "Прогресс укусов хранится на плате.")
	TEST_ASSERT(diet.consume_bite(eater, ordinary) && QDELETED(ordinary), "Третий укус доедает плату.")
	TEST_ASSERT_EQUAL(eater.nutrition, NUTRITION_LEVEL_STARVING + 62, "Сытость начисляется только за успешные укусы.")

	eater.set_species(/datum/species/human)
	TEST_ASSERT_NULL(eater.GetComponent(/datum/component/vox_junk_diet), "После смены расы диета удаляется.")
