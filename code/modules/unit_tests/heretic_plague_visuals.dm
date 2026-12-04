/datum/unit_test/proc/plague_hood_has_beak(mob/living/carbon/human/wearer)
	var/mutable_appearance/hood_overlay = wearer.overlays_standing[HEAD_LAYER]
	if(!hood_overlay)
		return FALSE
	for(var/mutable_appearance/overlay as anything in hood_overlay.overlays)
		if(overlay.icon_state == "plague_mask_hooded" && "[overlay.icon]" == "modular_bluemoon/icons/obj/heretic_plague_mask_worn.dmi")
			return TRUE
	return FALSE

/// Под поднятым капюшоном Мора клюв рисуется поверх шляпы, без капюшона маска сидит на лице обычным слоем.
/datum/unit_test/heretic_plague_hooded_mask/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_PLAGUE)
	var/mob/living/carbon/human/doctor = heretic.owner.current
	var/obj/item/clothing/suit/hooded/cultrobes/eldritch/robe = allocate(/obj/item/clothing/suit/hooded/cultrobes/eldritch)
	var/obj/item/clothing/mask/gas/heretic_plague/beak = allocate(/obj/item/clothing/mask/gas/heretic_plague)
	TEST_ASSERT(beak.hooded_worn_state in icon_states(beak.mob_overlay_icon), "Стейт маски под капюшоном есть в листе маски на лице.")
	TEST_ASSERT(doctor.equip_to_slot_if_possible(robe, ITEM_SLOT_OCLOTHING), "Еретик надевает робу.")
	TEST_ASSERT_EQUAL(robe.robe_path, PATH_PLAGUE, "Роба принимает путь Мора.")
	TEST_ASSERT(doctor.equip_to_slot_if_possible(beak, ITEM_SLOT_MASK), "Еретик надевает маску.")
	var/mutable_appearance/face = doctor.overlays_standing[FACEMASK_LAYER]
	TEST_ASSERT_NOTNULL(face, "Без капюшона маска видна.")
	TEST_ASSERT_EQUAL(face.icon_state, "plague_mask", "Без капюшона на лице обычная маска.")
	TEST_ASSERT_EQUAL(face.layer, -FACEMASK_LAYER, "Без капюшона маска на своём слое.")

	robe.ToggleHood()
	TEST_ASSERT_EQUAL(doctor.head, robe.hood, "Капюшон поднят.")
	TEST_ASSERT_NULL(doctor.overlays_standing[FACEMASK_LAYER], "Под капюшоном обычная маска скрыта.")
	TEST_ASSERT(plague_hood_has_beak(doctor), "Клюв нарисован поверх шляпы капюшона.")

	doctor.dropItemToGround(beak)
	TEST_ASSERT(!plague_hood_has_beak(doctor), "Снятая маска пропадает и из-под шляпы.")
	TEST_ASSERT(doctor.equip_to_slot_if_possible(beak, ITEM_SLOT_MASK), "Маску надевают обратно под капюшон.")
	TEST_ASSERT(plague_hood_has_beak(doctor), "Надетая под капюшон маска сразу видна из-под шляпы.")

	robe.ToggleHood()
	TEST_ASSERT_NULL(doctor.head, "Капюшон опущен.")
	face = doctor.overlays_standing[FACEMASK_LAYER]
	TEST_ASSERT_NOTNULL(face, "После капюшона маска снова видна на лице.")
	TEST_ASSERT_EQUAL(face.icon_state, "plague_mask", "После капюшона на лице снова обычная маска.")

	robe.robe_path = PATH_LEAD
	robe.ToggleHood()
	TEST_ASSERT_EQUAL(doctor.head, robe.hood, "Капюшон чужого пути поднят.")
	TEST_ASSERT(!plague_hood_has_beak(doctor), "Капюшон другого пути клюв поверх себя не рисует.")
	robe.ToggleHood()
	robe.robe_path = PATH_PLAGUE

	doctor.dropItemToGround(beak)
	var/obj/item/clothing/mask/gas/plaguedoctor/station_beak = allocate(/obj/item/clothing/mask/gas/plaguedoctor)
	TEST_ASSERT(doctor.equip_to_slot_if_possible(station_beak, ITEM_SLOT_MASK), "Еретик надевает станционную чумную маску.")
	robe.ToggleHood()
	TEST_ASSERT(!plague_hood_has_beak(doctor), "Станционная маска под капюшоном Мора остаётся скрытой.")

/// Лист Ланцета 48x36 нарисован по телу: в руке только центровка листа, без поправки старых клинков 64x64.
/datum/unit_test/heretic_plague_lancet_inhand/Run()
	var/obj/item/melee/sickly_blade/plague/lancet = allocate(/obj/item/melee/sickly_blade/plague)
	for(var/hand_file in list(lancet.righthand_file, lancet.lefthand_file))
		var/mutable_appearance/held = lancet.build_worn_icon(default_icon_file = hand_file, isinhands = TRUE)
		TEST_ASSERT_EQUAL(held.pixel_x, -8, "Ланцет в руке по горизонтали стоит как на листе: [hand_file].")
		TEST_ASSERT_EQUAL(held.pixel_y, -2, "Ланцет в руке по высоте стоит как на листе, не ниже: [hand_file].")
