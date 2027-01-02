/// Ножной имплант занимает оба слота ног, виден хирургии обеих ног и освобождает оба слота при извлечении.
/datum/unit_test/dual_leg_implant_slots/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/obj/item/organ/cyberimp/leg/tendons/implant = allocate(/obj/item/organ/cyberimp/leg/tendons)

	TEST_ASSERT(implant.can_insert_into_zone(BODY_ZONE_L_LEG), "Имплант нельзя установить в левую ногу")
	TEST_ASSERT(implant.can_insert_into_zone(BODY_ZONE_R_LEG), "Имплант нельзя установить в правую ногу")
	TEST_ASSERT(implant.occupies_zone(BODY_ZONE_L_LEG), "Имплант не считается находящимся в левой ноге")
	TEST_ASSERT(implant.occupies_zone(BODY_ZONE_R_LEG), "Имплант не считается находящимся в правой ноге")

	implant.prepare_insert(patient, BODY_ZONE_L_LEG)
	implant.Insert(patient)

	TEST_ASSERT_EQUAL(patient.getorganslot(ORGAN_SLOT_LEFT_LEG_AUG), implant, "Имплант не занял левый слот ноги")
	TEST_ASSERT_EQUAL(patient.getorganslot(ORGAN_SLOT_RIGHT_LEG_AUG), implant, "Имплант не занял правый слот ноги")
	TEST_ASSERT(implant in patient.getorganszone(BODY_ZONE_L_LEG), "Имплант не виден хирургии левой ноги")
	TEST_ASSERT(implant in patient.getorganszone(BODY_ZONE_R_LEG), "Имплант не виден хирургии правой ноги")
	TEST_ASSERT_EQUAL(implant.zone, BODY_ZONE_L_LEG, "Имплант не перестроился под левую ногу")

	var/datum/component/jump/jump = patient.GetComponent(/datum/component/jump)
	TEST_ASSERT_NOTNULL(jump, "У пациента нет компонента прыжка")
	TEST_ASSERT_EQUAL(jump.air_jumps, 1, "Имплант не дал второй прыжок")
	TEST_ASSERT_EQUAL(jump.leap_distance, 3, "Имплант не увеличил длину прыжка")

	implant.Remove()
	TEST_ASSERT_NULL(patient.getorganslot(ORGAN_SLOT_LEFT_LEG_AUG), "Левый слот не освободился при извлечении")
	TEST_ASSERT_NULL(patient.getorganslot(ORGAN_SLOT_RIGHT_LEG_AUG), "Правый слот не освободился при извлечении")
	TEST_ASSERT_EQUAL(jump.air_jumps, 0, "Имплант не убрал второй прыжок")
	TEST_ASSERT_EQUAL(jump.leap_distance, 2, "Имплант не вернул обычную длину прыжка")

	// Пассивный имплант Lynx Paws даёт бесшумные шаги и снимает их при извлечении.
	var/obj/item/organ/cyberimp/leg/lynx_paws/paws = allocate(/obj/item/organ/cyberimp/leg/lynx_paws)
	paws.Insert(patient)
	TEST_ASSERT(HAS_TRAIT(patient, TRAIT_SILENT_STEP), "Lynx Paws не дал бесшумные шаги")
	paws.Remove()
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_SILENT_STEP), "Lynx Paws не снял бесшумные шаги")

	// Обычный (не двойной) ножной имплант занимает только свою ногу.
	var/obj/item/organ/cyberimp/leg/single_test/single = allocate(/obj/item/organ/cyberimp/leg/single_test)
	single.prepare_insert(patient, BODY_ZONE_R_LEG)
	single.Insert(patient)
	TEST_ASSERT_EQUAL(patient.getorganslot(ORGAN_SLOT_RIGHT_LEG_AUG), single, "Обычный имплант не занял правую ногу")
	TEST_ASSERT_NULL(patient.getorganslot(ORGAN_SLOT_LEFT_LEG_AUG), "Обычный имплант занял вторую ногу")
	single.Remove()

// Усиленные сухожилия разрешают ровно один дополнительный прыжок в воздухе.
/datum/unit_test/leg_implant_double_jump
	var/air_jumps_checked = FALSE

/datum/unit_test/leg_implant_double_jump/Run()
	var/mob/living/carbon/human/jumper = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/obj/item/organ/cyberimp/leg/tendons/implant = allocate(/obj/item/organ/cyberimp/leg/tendons)
	TEST_ASSERT(implant.Insert(jumper), "Усиленные сухожилия не установились")
	var/datum/component/jump/leap = jumper.GetComponent(/datum/component/jump)
	TEST_ASSERT_NOTNULL(leap, "У пациента нет компонента прыжка")

	leap.do_jump(jumper)
	TEST_ASSERT(HAS_TRAIT(jumper, TRAIT_JUMPING), "Первый прыжок не начался")
	TEST_ASSERT_EQUAL(leap.jumps_performed, 1, "Первый прыжок не учтён")
	TEST_ASSERT(TIMER_COOLDOWN_CHECK(jumper, JUMP_COMPONENT_COOLDOWN), "Первый прыжок не запустил откат")

	// SStimer добавляет таймер в хвост того же бакета за end_cooldown. На COMSIG_CD_STOP индекс ещё занят.
	addtimer(CALLBACK(src, PROC_REF(check_air_jump), jumper, leap), leap.jump_cooldown)
	TEST_ASSERT(wait_for_var(src, NAMEOF(src, air_jumps_checked), TRUE), "Не дождались проверки прыжков в воздухе")
	TEST_ASSERT(wait_for_var(leap, NAMEOF(leap, jumps_performed), 0), "Счётчик прыжков не сбросился")
	TEST_ASSERT(!QDELETED(jumper), "Прыгун удалён до приземления")
	TEST_ASSERT(!HAS_TRAIT(jumper, TRAIT_JUMPING), "Двойной прыжок не завершился")

/datum/unit_test/leg_implant_double_jump/proc/check_air_jump(mob/living/carbon/human/jumper, datum/component/jump/leap, extra_attempt = FALSE)
	air_jumps_checked = TRUE
	TEST_ASSERT(!QDELETED(jumper) && !QDELETED(leap) && leap.parent == jumper, "До повторного прыжка потерян прыгун или компонент")
	TEST_ASSERT(!TIMER_COOLDOWN_CHECK(jumper, JUMP_COMPONENT_COOLDOWN), "Откат не завершился до повторной попытки")
	TEST_ASSERT(HAS_TRAIT(jumper, TRAIT_JUMPING), "Прыжок закончился раньше времени")
	leap.do_jump(jumper)
	if(extra_attempt)
		TEST_ASSERT_EQUAL(leap.jumps_performed, 2, "Имплант разрешил третий прыжок в воздухе")
		TEST_ASSERT(!TIMER_COOLDOWN_CHECK(jumper, JUMP_COMPONENT_COOLDOWN), "Лишняя попытка запустила откат")
		return
	TEST_ASSERT_EQUAL(leap.jumps_performed, 2, "Второй прыжок в воздухе не сработал")
	TEST_ASSERT(TIMER_COOLDOWN_CHECK(jumper, JUMP_COMPONENT_COOLDOWN), "Второй прыжок не запустил откат")
	air_jumps_checked = FALSE
	addtimer(CALLBACK(src, PROC_REF(check_air_jump), jumper, leap, TRUE), leap.jump_cooldown)

/obj/item/organ/cyberimp/leg/single_test
	occupies_both_legs = FALSE

// CI: усиленные лодыжки не запускают рывок в космосе, в том числе от ЭМИ; с пола рывок сохраняется.
/datum/unit_test/fortified_ankles_no_space_launch/Run()
	var/turf/start_floor = run_loc_floor_bottom_left
	var/turf/start_space = run_loc_floor_top_right.ChangeTurf(/turf/open/space)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, start_space)
	var/obj/item/organ/cyberimp/leg/ankles/implant = allocate(/obj/item/organ/cyberimp/leg/ankles)
	implant.Insert(user)
	implant.ui_action_click(user)
	TEST_ASSERT_NULL(user.throwing, "Усиленные лодыжки оттолкнулись от космоса")
	TEST_ASSERT_EQUAL(user.loc, start_space, "Рывок лодыжек переместил персонажа в космосе")
	TEST_ASSERT_EQUAL(implant.recharging_time, 0, "Отказ рывка в космосе запустил перезарядку")
	implant.emp_self_activate(80)
	TEST_ASSERT_NULL(user.throwing, "ЭМИ позволил лодыжкам оттолкнуться от космоса")
	TEST_ASSERT_EQUAL(implant.recharging_time, 0, "Самоактивация в космосе запустила перезарядку")
	user.forceMove(start_floor)
	user.setDir(EAST)
	implant.ui_action_click(user)
	TEST_ASSERT(implant.recharging_time > world.time, "Усиленные лодыжки перестали работать с пола")
	TEST_ASSERT(user.throwing || user.loc != start_floor, "Лодыжки не запустили рывок с пола")
	user.throwing?.finalize(FALSE)

// CI: все варианты джамп-бутсов требуют некосмический тайл для старта, но работают с пола.
/datum/unit_test/jump_boots_no_space_launch/Run()
	var/turf/start_floor = run_loc_floor_bottom_left
	var/turf/start_space = run_loc_floor_top_right.ChangeTurf(/turf/open/space)
	for(var/boots_type in typesof(/obj/item/clothing/shoes/bhop))
		var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, start_space)
		var/obj/item/clothing/shoes/bhop/boots = allocate(boots_type, user)
		TEST_ASSERT(user.equip_to_slot_if_possible(boots, ITEM_SLOT_FEET), "Не удалось надеть [boots_type]")
		boots.ui_action_click(user)
		TEST_ASSERT_NULL(user.throwing, "[boots_type] оттолкнулись от космоса")
		TEST_ASSERT_EQUAL(user.loc, start_space, "[boots_type] переместили персонажа в космосе")
		TEST_ASSERT_EQUAL(boots.recharging_time, 0, "Отказ [boots_type] в космосе запустил перезарядку")
		user.forceMove(start_floor)
		user.setDir(EAST)
		boots.ui_action_click(user)
		TEST_ASSERT(boots.recharging_time > world.time, "[boots_type] перестали работать с пола")
		TEST_ASSERT(user.throwing || user.loc != start_floor, "[boots_type] не запустили рывок с пола")
		user.throwing?.finalize(FALSE)
		qdel(user)

// CI: перековка джамп-бутсов не возвращает возможность оттолкнуться от космоса.
/datum/unit_test/forged_jump_boots_no_space_launch/Run()
	var/turf/start_floor = run_loc_floor_bottom_left
	var/turf/start_space = run_loc_floor_top_right.ChangeTurf(/turf/open/space)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, start_space)
	var/obj/item/clothing/shoes/bhop/source_boots = allocate(/obj/item/clothing/shoes/bhop)
	var/obj/item/clothing/shoes/forge/boots = allocate(/obj/item/clothing/shoes/forge, user)
	boots.configure(source = source_boots)
	TEST_ASSERT(boots.bhop_enabled, "Перековка не перенесла ускоритель джамп-бутсов")
	TEST_ASSERT(user.equip_to_slot_if_possible(boots, ITEM_SLOT_FEET), "Не удалось надеть перекованные джамп-бутсы")
	boots.ui_action_click(user)
	TEST_ASSERT_NULL(user.throwing, "Перекованные джамп-бутсы оттолкнулись от космоса")
	TEST_ASSERT_EQUAL(boots.recharging_time, 0, "Отказ перекованных ботинок запустил перезарядку")
	user.forceMove(start_floor)
	user.setDir(EAST)
	TEST_ASSERT(boots.ui_action_click(user), "Перекованные джамп-бутсы перестали работать с пола")
	TEST_ASSERT(user.throwing || user.loc != start_floor, "Перекованные джамп-бутсы не запустили рывок с пола")
	user.throwing?.finalize(FALSE)
