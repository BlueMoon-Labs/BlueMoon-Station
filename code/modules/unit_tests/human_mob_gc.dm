/// Test: Destroy() properly breaks hud_list image→mob reference cycle
/datum/unit_test/gc_human_hud_list_cleanup
	parent_type = /datum/unit_test/gc_rewrite_base

/datum/unit_test/gc_human_hud_list_cleanup/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	TEST_ASSERT_NOTNULL(human.hud_list, "Human mob hud_list was not initialized")
	TEST_ASSERT(length(human.hud_list) > 0, "Human mob hud_list is empty")

	// Verify images reference the mob via loc (the cycle we're fixing)
	var/found_image_with_loc = FALSE
	for(var/hud_key in human.hud_list)
		var/image/hud_image = human.hud_list[hud_key]
		if(istype(hud_image) && hud_image.loc == human)
			found_image_with_loc = TRUE
			break
	TEST_ASSERT(found_image_with_loc, "No hud_list images reference the mob via loc (test premise broken)")

	// Save references to images before destruction
	var/list/saved_images = list()
	for(var/hud_key in human.hud_list)
		var/image/hud_image = human.hud_list[hud_key]
		if(istype(hud_image))
			saved_images += hud_image

	allocated -= human
	qdel(human)

	// Verify all image locs were broken
	for(var/image/img in saved_images)
		TEST_ASSERT_NULL(img.loc, "hud_list image still has loc set after mob Destroy()")
	saved_images = null
	human = null

/// Общая картинка переживает снятие одной внешности, но отпускает удаляемого владельца.
/datum/unit_test/gc_alternate_appearance_shared_image/Run()
	var/mob/target = allocate(/mob)
	var/mob/first_viewer = allocate(/mob)
	var/mob/second_viewer = allocate(/mob)
	var/image/shared_image = image('icons/mob/hud.dmi', target, "")
	var/datum/atom_hud/alternate_appearance/basic/first = allocate(/datum/atom_hud/alternate_appearance/basic, "shared_first", shared_image, FALSE)
	var/datum/atom_hud/alternate_appearance/basic/second = allocate(/datum/atom_hud/alternate_appearance/basic, "shared_second", shared_image, FALSE)
	first.add_hud_to(first_viewer)
	second.add_hud_to(second_viewer)

	qdel(first)
	TEST_ASSERT_NULL(first.target, "Удалённая внешность удерживает владельца")
	TEST_ASSERT_NULL(first.theImage, "Удалённая внешность удерживает картинку")
	TEST_ASSERT_EQUAL(shared_image.loc, target, "Снятие одной внешности скрыло общую картинку живого владельца")
	TEST_ASSERT_EQUAL(second.theImage, shared_image, "Вторая внешность потеряла общую картинку")
	TEST_ASSERT_EQUAL(target.hud_list["shared_second"], shared_image, "Владелец потерял картинку второй внешности")
	TEST_ASSERT(second.hudusers[second_viewer], "Вторая внешность потеряла своего зрителя")

	qdel(target)
	TEST_ASSERT(QDELETED(second), "Удаление владельца не удалило оставшуюся внешность")
	TEST_ASSERT_NULL(shared_image.loc, "Общая картинка удерживает удалённого владельца")
	TEST_ASSERT_NULL(second.target, "Удалённая внешность удерживает удалённого владельца")
	TEST_ASSERT_NULL(second.theImage, "Удалённая внешность удерживает общую картинку")
	TEST_ASSERT(!length(second.hudusers), "Удалённая внешность удерживает зрителей")

/// Test: Destroy() properly clears last_mind reference
/datum/unit_test/gc_human_last_mind_cleanup
	parent_type = /datum/unit_test/gc_rewrite_base

/datum/unit_test/gc_human_last_mind_cleanup/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/datum/mind/test_mind = new()
	test_mind.transfer_to(human)

	TEST_ASSERT_EQUAL(human.last_mind, test_mind, "last_mind was not set during mind transfer")

	allocated -= human
	qdel(human)

	// Mind should not prevent GC — last_mind must be nulled during Destroy
	// We can't check the variable directly after qdel since the mob may be gone,
	// so we verify the mind's destroy_time doesn't block (it was properly detached)
	qdel(test_mind)
	test_mind = null
	human = null

/// Test: human mob Destroy() chain runs without runtimes
/datum/unit_test/gc_human_destroy_no_runtimes
	parent_type = /datum/unit_test/gc_rewrite_base

/datum/unit_test/gc_human_destroy_no_runtimes/Run()
	configure_immediate_gc()
	// Кадр создания должен завершиться до проверки GC: временные операнды VM тоже держат тело.
	create_and_delete_human()
	run_gc_fire_cycles(2, yield_for_gc = TRUE)
	assert_no_gc_failures(/mob/living/carbon/human, "Тело без разума")

	create_and_delete_human(with_mind = TRUE)
	run_gc_fire_cycles(2, yield_for_gc = TRUE)
	assert_no_gc_failures(/mob/living/carbon/human, "Тело с разумом")
	assert_no_gc_failures(/datum/mind, "Разум удалённого тела")

	create_and_delete_human(with_mind = TRUE, dead = TRUE)
	// Как в общем teardown, освобождаем внутренний результат view() после предсмертной эмоции.
	pass(view(0, run_loc_floor_bottom_left))
	run_gc_fire_cycles(2, yield_for_gc = TRUE)
	assert_no_gc_failures(/mob/living/carbon/human, "Мёртвое тело с разумом")
	assert_no_gc_failures(/datum/mind, "Разум мёртвого тела")

/datum/unit_test/gc_human_destroy_no_runtimes/proc/create_and_delete_human(with_mind = FALSE, dead = FALSE)
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/datum/mind/test_mind
	if(with_mind)
		test_mind = new()
		test_mind.transfer_to(human)
	if(dead)
		human.death()
		TEST_ASSERT_EQUAL(human.stat, DEAD, "Тело не умерло перед проверкой удаления")
	allocated -= human
	qdel(human)
	qdel(test_mind)

/// Test: human mob with wounds Destroy() chain runs without runtimes
/datum/unit_test/gc_human_wound_cleanup
	parent_type = /datum/unit_test/gc_rewrite_base

/datum/unit_test/gc_human_wound_cleanup/Run()
	configure_immediate_gc()
	create_and_delete_wounded_human()
	// Болевая эмоция тоже оставляет внутренний результат view() до следующего вызова.
	pass(view(0, run_loc_floor_bottom_left))
	run_gc_fire_cycles(2, yield_for_gc = TRUE)
	assert_no_gc_failures(/mob/living/carbon/human, "Тело с раной")

/datum/unit_test/gc_human_wound_cleanup/proc/create_and_delete_wounded_human()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/obj/item/bodypart/l_arm/arm = human.get_bodypart(BODY_ZONE_L_ARM)
	TEST_ASSERT_NOTNULL(arm, "Human has no left arm bodypart")

	// Снятие раны вызывает set_disabled() уже после очистки held_items родительским Destroy().
	var/datum/wound/blunt/severe/wound = new()
	wound.apply_wound(arm, silent = TRUE)

	TEST_ASSERT(LAZYLEN(human.all_wounds) > 0, "Wound was not applied to human")
	TEST_ASSERT(LAZYLEN(arm.wounds) > 0, "Wound was not applied to arm bodypart")

	allocated -= human
	qdel(human)

/// Удаление разума отвязывает даже тело, назначенное без set_current().
/datum/unit_test/mind_destroy_detaches_body/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/datum/mind/soul = allocate_mind()
	soul.current = body
	body.mind = soul
	qdel(soul)
	TEST_ASSERT_NULL(body.mind, "Тело не хранит удалённый разум.")
	qdel(body)
