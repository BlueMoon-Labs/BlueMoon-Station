/datum/unit_test/surgery_panel_lifecycle/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/obj/item/bodypart/arm = patient.get_bodypart(BODY_ZONE_L_ARM)
	arm.change_bodypart_status(BODYPART_ROBOTIC, TRUE, TRUE)
	var/datum/surgery/operation = allocate(/datum/surgery/organ_manipulation/mechanic/soft, patient, BODY_ZONE_L_ARM, arm)
	var/datum/surgery_step/open_hatch/hatch = allocate(/datum/surgery_step/open_hatch)
	operation.update_incision(hatch.incision_stage)
	var/list/panels = patient.overlays_standing[LOWER_MEDICINE_LAYER]
	TEST_ASSERT_EQUAL(length(panels), 1, "На протезе нет открытой панели.")
	var/image/panel = panels[1]
	TEST_ASSERT_EQUAL(panel.icon, 'modular_bluemoon/icons/mob/human/service_panels.dmi', "На протезе появился органический разрез.")
	TEST_ASSERT_EQUAL(panel.icon_state, "human_l_arm_open", "Панель открылась не на левой руке.")
	var/datum/surgery_step/mechanic_close/close_panel = allocate(/datum/surgery_step/mechanic_close)
	operation.update_incision(close_panel.incision_stage)
	TEST_ASSERT_NULL(patient.overlays_standing[LOWER_MEDICINE_LAYER], "После сборки осталась открытая панель.")

/datum/unit_test/wound_overlay_lifecycle/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	var/obj/item/bodypart/arm = patient.get_bodypart(BODY_ZONE_R_ARM)
	var/datum/wound/blunt/critical/fracture = allocate(/datum/wound/blunt/critical)
	fracture.apply_wound(arm, silent = TRUE)
	check_injury(patient, "human_r_arm_fracture")
	var/datum/wound/slash/moderate/cut = allocate(/datum/wound/slash/moderate)
	cut.apply_wound(arm, silent = TRUE)
	check_injury(patient, "human_r_arm_fracture")

	var/datum/surgery/operation = allocate(/datum/surgery/repair_bone_compound, patient, BODY_ZONE_R_ARM, arm)
	surgeon.zone_selected = BODY_ZONE_R_ARM
	patient.set_resting(TRUE, TRUE)
	operation.success_multiplier = 2
	ADD_TRAIT(patient, CAN_BE_OPERATED_WITHOUT_PAIN, TRAIT_SOURCE_UNIT_TESTS)
	var/datum/surgery_step/incise/incision = allocate(/datum/surgery_step/incise)
	incision.time = 0
	incision.initiate(surgeon, patient, BODY_ZONE_R_ARM, null, operation, try_to_fail = TRUE)
	TEST_ASSERT_NULL(patient.overlays_standing[LOWER_MEDICINE_LAYER], "Неудачный этап оставил разрез.")
	check_injury(patient, "human_r_arm_fracture")
	incision.initiate(surgeon, patient, BODY_ZONE_R_ARM, null, operation)
	check_injury(patient, "human_r_arm_incision", LOWER_MEDICINE_LAYER)
	var/datum/surgery_step/clamp_bleeders/clamp_step = allocate(/datum/surgery_step/clamp_bleeders)
	clamp_step.time = 0
	clamp_step.initiate(surgeon, patient, BODY_ZONE_R_ARM, null, operation)
	check_injury(patient, "human_r_arm_incision", LOWER_MEDICINE_LAYER)
	var/datum/surgery_step/retract_skin/retract = allocate(/datum/surgery_step/retract_skin)
	retract.time = 0
	retract.initiate(surgeon, patient, BODY_ZONE_R_ARM, null, operation)
	check_injury(patient, "human_r_arm_open", LOWER_MEDICINE_LAYER)
	patient.regenerate_icons()
	check_injury(patient, "human_r_arm_open", LOWER_MEDICINE_LAYER)
	check_injury(patient, "human_r_arm_fracture")
	qdel(operation)
	TEST_ASSERT_NULL(patient.overlays_standing[LOWER_MEDICINE_LAYER], "Отмена операции оставила разрез.")
	check_injury(patient, "human_r_arm_fracture")
	qdel(fracture)
	check_injury(patient, "human_r_arm_slash")
	qdel(cut)
	TEST_ASSERT_NULL(patient.overlays_standing[DAMAGE_LAYER], "После лечения остался спрайт травмы.")

/datum/unit_test/wound_overlay_lifecycle/proc/check_injury(mob/living/carbon/human/patient, expected_state, layer_index = DAMAGE_LAYER)
	var/list/images = patient.overlays_standing[layer_index]
	TEST_ASSERT_EQUAL(length(images), 1, "Ожидался один спрайт травмы [expected_state].")
	var/image/injury = images[1]
	TEST_ASSERT_EQUAL(injury.icon_state, expected_state, "Неверная травма на правой руке.")
	TEST_ASSERT(icon_exists(injury.icon, expected_state), "В DMI нет состояния [expected_state].")

/// This test is used to make sure a flesh-and-bone base human can suffer all the types of wounds, and that suffering more severe wounds removes and replaces the lesser wound. Also tests that [/mob/living/carbon/proc/fully_heal] removes all wounds
/datum/unit_test/test_human_base/Run()
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)

	/// the limbs have no wound resistance like the chest and head do, so let's go with the r_arm
	var/obj/item/bodypart/tested_part = victim.get_bodypart(BODY_ZONE_R_ARM)
	/// In order of the wound types we're trying to inflict, what sharpness do we need to deal them?
	var/list/sharps = list(SHARP_NONE, SHARP_EDGED, SHARP_POINTY, SHARP_NONE)
	/// Since burn wounds need burn damage, duh
	var/list/dam_types = list(BRUTE, BRUTE, BRUTE, BURN)

	var/i = 1
	var/list/iter_test_wound_list

	for(iter_test_wound_list in list(list(/datum/wound/blunt/moderate, /datum/wound/blunt/severe, /datum/wound/blunt/critical),\
										list(/datum/wound/slash/moderate, /datum/wound/slash/severe, /datum/wound/slash/critical),\
										list(/datum/wound/pierce/moderate, /datum/wound/pierce/severe, /datum/wound/pierce/critical),\
										list(/datum/wound/burn/moderate, /datum/wound/burn/severe, /datum/wound/burn/critical)))

		TEST_ASSERT_EQUAL(length(victim.all_wounds), 0, "Patient is somehow wounded before test")
		var/datum/wound/iter_test_wound
		var/threshold_penalty = 0

		for(iter_test_wound in iter_test_wound_list)
			var/threshold = initial(iter_test_wound.threshold_minimum) - threshold_penalty // just enough to guarantee the next tier of wound, given the existing wound threshold penalty
			if(dam_types[i] == BRUTE)
				tested_part.receive_damage(WOUND_MINIMUM_DAMAGE, 0, wound_bonus = threshold, sharpness=sharps[i])
			else if(dam_types[i] == BURN)
				tested_part.receive_damage(0, WOUND_MINIMUM_DAMAGE, wound_bonus = threshold, sharpness=sharps[i])

			TEST_ASSERT(length(victim.all_wounds), "Patient has no wounds when one wound is expected. Severity: [initial(iter_test_wound.severity)]")
			TEST_ASSERT_EQUAL(length(victim.all_wounds), 1, "Patient has more than one wound when only one is expected. Severity: [initial(iter_test_wound.severity)]")
			var/datum/wound/actual_wound = victim.all_wounds[1]
			TEST_ASSERT_EQUAL(actual_wound.type, iter_test_wound, "Patient has wound of incorrect severity. Expected: [initial(iter_test_wound.name)] Got: [actual_wound]")
			threshold_penalty = actual_wound.threshold_penalty
		i++
		victim.fully_heal(TRUE) // should clear all wounds between types


/// Полный отказ после отключения цепей должен лечиться даже без операции.
/datum/unit_test/synthetic_wiring_field_repair/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	patient.set_species(/datum/species/mammal/synthetic)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, EAST))
	user.zone_selected = BODY_ZONE_L_ARM
	user.a_intent = INTENT_HELP
	var/obj/item/bodypart/arm = patient.get_bodypart(user.zone_selected)
	var/datum/wound/burn/critical/wiring = new
	wiring.apply_wound(arm, silent = TRUE)
	TEST_ASSERT(!QDELETED(wiring) && wiring.synthetic_mode, "Синтетик должен получить отказ проводки.")
	wiring.base_treat_time = 0
	wiring.strikes_to_lose_limb = 0
	wiring.short_circuit_risk = WOUND_INFECTION_CRITICAL
	wiring.disabling = TRUE
	arm.update_disabled()
	TEST_ASSERT(findtext(wiring.get_scanner_description(user), "Замена проводки"), "При отключении сканер должен предлагать ремонт.")

	var/obj/item/stack/cable_coil/partial = allocate(/obj/item/stack/cable_coil, user, 2)
	TEST_ASSERT(user.put_in_active_hand(partial), "Короткий моток в руке.")
	patient.attackby(partial, user)
	TEST_ASSERT(QDELETED(partial) && wiring.exposed_wiring > 0, "Короткий моток даёт только частичный ремонт.")
	var/obj/item/stack/medical/nanogel/gel = allocate(/obj/item/stack/medical/nanogel, user, 2)
	TEST_ASSERT(user.put_in_active_hand(gel), "Наногель в руке.")
	patient.attackby(gel, user)
	TEST_ASSERT_EQUAL(gel.amount, 2, "До замены проводки гель не расходуется.")
	user.dropItemToGround(gel)
	var/obj/item/stack/cable_coil/coil = allocate(/obj/item/stack/cable_coil, user, 5)
	TEST_ASSERT(user.put_in_active_hand(coil), "Второй моток в руке.")
	patient.attackby(coil, user)
	TEST_ASSERT_EQUAL(coil.amount, 1, "Для полного отказа нужно суммарно шесть единиц кабеля.")
	user.dropItemToGround(coil)
	TEST_ASSERT(user.put_in_active_hand(gel), "Наногель снова в руке.")
	patient.attackby(gel, user)
	patient.attackby(gel, user)
	TEST_ASSERT_EQUAL(gel.amount, 1, "Повторное нажатие не расходует вторую дозу.")
	for(var/tick in 1 to 10)
		patient.handle_wounds()
	TEST_ASSERT(QDELETED(wiring) && !arm.get_wound_type(/datum/wound/burn) && !length(patient.all_wounds), "Наногель должен снять отказ проводки за десять тиков.")
	TEST_ASSERT(!arm.disabled, "После ремонта здоровая рука снова работает.")

/datum/unit_test/synthetic_wiring_surgery/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	patient.set_species(/datum/species/mammal/synthetic)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human)
	surgeon.mind_initialize()
	surgeon.zone_selected = BODY_ZONE_R_ARM
	var/obj/item/bodypart/arm = patient.get_bodypart(surgeon.zone_selected)
	arm.receive_damage(burn = 30, wound_bonus = CANT_WOUND)
	var/datum/wound/burn/severe/initial_wiring = new
	initial_wiring.apply_wound(arm, silent = TRUE)
	var/datum/wound/burn/severe/other = new
	other.apply_wound(patient.get_bodypart(BODY_ZONE_L_ARM), silent = TRUE)
	patient.Paralyze(10 SECONDS)
	var/obj/item/surgical_drapes/drapes = allocate(/obj/item/surgical_drapes)
	var/list/available = get_available_surgeries(drapes, patient, surgeon, surgeon.zone_selected)
	var/datum/surgery/debride/biomech/prototype = locate(/datum/surgery/debride/biomech) in GLOB.surgeries_list
	TEST_ASSERT(prototype && available[prototype.name] == prototype, "Замена проводки доступна без органической инфекции.")
	var/datum/surgery/debride/biomech/operation = allocate(prototype.type, patient, surgeon.zone_selected, arm)
	operation.status = operation.steps.Find(/datum/surgery_step/replace_wires)
	TEST_ASSERT(operation.status, "Операция должна включать замену проводки.")
	var/datum/surgery_step/replace_wires/step = operation.get_surgery_step()
	allocated += step
	var/obj/item/stack/cable_coil/coil = allocate(/obj/item/stack/cable_coil, surgeon, 6)
	TEST_ASSERT(surgeon.put_in_active_hand(coil), "Моток в руке хирурга.")
	TEST_ASSERT(step.tool_check(surgeon, coil), "Кабеля достаточно в начале этапа.")
	var/datum/wound/burn/critical/wiring = initial_wiring.replace_wound(/datum/wound/burn/critical)
	TEST_ASSERT(QDELETED(initial_wiring) && !QDELETED(wiring), "За время операции повреждение усилилось до полного отказа.")
	coil.use(2)
	TEST_ASSERT(!step.success(surgeon, patient, surgeon.zone_selected, coil, operation), "Если кабеля больше не хватает, операция не проходит.")
	TEST_ASSERT(operation.operated_wound == wiring && wiring.attached_surgery == operation, "Операция должна продолжиться на новой травме.")
	TEST_ASSERT(!QDELETED(wiring) && coil.amount == 4, "Неудачная замена сохраняет и травму, и остаток кабеля.")
	coil.add(2)
	TEST_ASSERT(step.success(surgeon, patient, surgeon.zone_selected, coil, operation), "Замена проводки должна завершиться успешно.")
	TEST_ASSERT_EQUAL(arm.burn_dam, 0, "Операция устраняет и глубокий ожог выбранной руки.")
	TEST_ASSERT_EQUAL(coil.amount, 1, "Операция расходует пять единиц кабеля.")
	TEST_ASSERT(QDELETED(wiring) && !prototype.can_start(surgeon, patient, drapes), "Повторная операция на исправной руке недоступна.")
	TEST_ASSERT(other in patient.all_wounds, "Операция не должна затрагивать вторую руку.")

/datum/unit_test/synthetic_wiring_surgery_residual_burn/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	patient.set_species(/datum/species/mammal/synthetic)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, EAST))
	surgeon.zone_selected = BODY_ZONE_CHEST
	surgeon.a_intent = INTENT_HELP
	var/obj/item/bodypart/chest = patient.get_bodypart(BODY_ZONE_CHEST)
	chest.burn_dam = 100
	chest.update_threshhold_state()
	var/datum/wound/burn/critical/wiring = new
	wiring.apply_wound(chest, silent = TRUE)
	TEST_ASSERT(!QDELETED(wiring) && chest.threshhold_burn_passed, "Полный отказ проводки при глубоком ожоге груди.")
	var/datum/surgery/debride/biomech/operation = allocate(/datum/surgery/debride/biomech, patient, surgeon.zone_selected, chest)
	var/datum/surgery_step/replace_wires/step = allocate(/datum/surgery_step/replace_wires)
	var/obj/item/stack/cable_coil/coil = allocate(/obj/item/stack/cable_coil, surgeon, 8)
	TEST_ASSERT(surgeon.put_in_active_hand(coil), "Моток в руке хирурга.")
	TEST_ASSERT(step.success(surgeon, patient, surgeon.zone_selected, coil, operation), "Проводка заменена.")
	qdel(operation)
	TEST_ASSERT_EQUAL(chest.burn_dam, 25, "После пяти единиц кабеля остаётся 25 единиц ожога.")
	chest.update_threshhold_state()
	TEST_ASSERT(QDELETED(wiring) && !chest.threshhold_burn_passed, "При пересчёте остаточный ожог не требует наногеля.")
	patient.attackby(coil, surgeon)
	TEST_ASSERT_EQUAL(chest.burn_dam, 0, "Обычный кабель должен устранить остаток ожога без наногеля.")
	TEST_ASSERT_EQUAL(coil.amount, 1, "На операцию и остаточные ожоги потрачено семь единиц кабеля.")
	chest.receive_damage(burn = 40, wound_bonus = CANT_WOUND)
	TEST_ASSERT(chest.threshhold_burn_passed, "Новый глубокий ожог снова требует ремонта внутренних цепей.")


/// This test is used for making sure species with bones but no flesh (skeletons, plasmamen) can only suffer BONE_WOUNDS, and nothing tagged with FLESH_WOUND (it's possible to require both)
/datum/unit_test/test_human_bone/Run()
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)

	/// the limbs have no wound resistance like the chest and head do, so let's go with the r_arm
	var/obj/item/bodypart/tested_part = victim.get_bodypart(BODY_ZONE_R_ARM)
	/// In order of the wound types we're trying to inflict, what sharpness do we need to deal them?
	var/list/sharps = list(SHARP_NONE, SHARP_EDGED, SHARP_POINTY, SHARP_NONE)
	/// Since burn wounds need burn damage, duh
	var/list/dam_types = list(BRUTE, BRUTE, BRUTE, BURN)

	var/i = 1
	var/list/iter_test_wound_list
	victim.dna.species.species_traits &= HAS_FLESH // take away the base human's flesh (ouchie!) ((not actually ouchie, this just affects their wounds and dismemberment handling))

	for(iter_test_wound_list in list(list(/datum/wound/blunt/moderate, /datum/wound/blunt/severe, /datum/wound/blunt/critical),\
										list(/datum/wound/slash/moderate, /datum/wound/slash/severe, /datum/wound/slash/critical),\
										list(/datum/wound/pierce/moderate, /datum/wound/pierce/severe, /datum/wound/pierce/critical),\
										list(/datum/wound/burn/moderate, /datum/wound/burn/severe, /datum/wound/burn/critical)))

		TEST_ASSERT_EQUAL(length(victim.all_wounds), 0, "Patient is somehow wounded before test")
		var/datum/wound/iter_test_wound
		var/threshold_penalty = 0

		for(iter_test_wound in iter_test_wound_list)
			var/threshold = initial(iter_test_wound.threshold_minimum) - threshold_penalty // just enough to guarantee the next tier of wound, given the existing wound threshold penalty
			if(dam_types[i] == BRUTE)
				tested_part.receive_damage(WOUND_MINIMUM_DAMAGE, 0, wound_bonus = threshold, sharpness=sharps[i])
			else if(dam_types[i] == BURN)
				tested_part.receive_damage(0, WOUND_MINIMUM_DAMAGE, wound_bonus = threshold, sharpness=sharps[i])

			// so if we just tried to deal a flesh wound, make sure we didn't actually suffer it. We may have suffered a bone wound instead, but we just want to make sure we don't have a flesh wound
			if(initial(iter_test_wound.wound_flags) & FLESH_WOUND)
				if(!length(victim.all_wounds)) // not having a wound is good news
					continue
				else // we have to check that it's actually a bone wound and not the intended wound type
					TEST_ASSERT_EQUAL(length(victim.all_wounds), 1, "Patient has more than one wound when only one is expected. Severity: [initial(iter_test_wound.severity)]")
					var/datum/wound/actual_wound = victim.all_wounds[1]
					TEST_ASSERT((actual_wound.wound_flags & ~FLESH_WOUND), "Patient has flesh wound despite no HAS_FLESH flag, expected either no wound or bone wound. Offending wound: [actual_wound]")
					threshold_penalty = actual_wound.threshold_penalty
			else // otherwise if it's a bone wound, check that we have it per usual
				TEST_ASSERT(length(victim.all_wounds), "Patient has no wounds when one wound is expected. Severity: [initial(iter_test_wound.severity)]")
				TEST_ASSERT_EQUAL(length(victim.all_wounds), 1, "Patient has more than one wound when only one is expected. Severity: [initial(iter_test_wound.severity)]")
				var/datum/wound/actual_wound = victim.all_wounds[1]
				TEST_ASSERT_EQUAL(actual_wound.type, iter_test_wound, "Patient has wound of incorrect severity. Expected: [initial(iter_test_wound.name)] Got: [actual_wound]")
				threshold_penalty = actual_wound.threshold_penalty
		i++
		victim.fully_heal(TRUE) // should clear all wounds between types
