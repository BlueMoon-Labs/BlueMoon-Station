/datum/unit_test/proc/training_target_of(datum/antag_training_session/session, template_id = "human", zone_id = "pve")
	var/mob/living/carbon/human/target = session.arena.spawn_creature(template_id, zone_id, FALSE, session)
	return target

/datum/unit_test/proc/training_age_corpse(mob/living/body)
	if(body.stat != DEAD)
		body.death()
	body.timeofdeath = world.time - ANTAG_TRAINING_DEAD_TARGET_GRACE - 1

/// Свою цель хозяин удаляет из пульта, где бы ни лежал её труп, но не вместе с человеком внутри.
/datum/unit_test/antag_training_target_delete_anywhere/Run()
	var/list/sessions = training_squad_sessions(2)
	TEST_ASSERT(length(sessions) == 2, "Два участника на полигоне.")
	var/datum/antag_training_session/owner = sessions[1]
	var/datum/antag_training_session/stranger = sessions[2]
	var/datum/antag_training_arena/arena = owner.arena
	var/mob/living/carbon/human/corpse = training_target_of(owner)
	TEST_ASSERT_NOTNULL(corpse, "Цель создана.")
	corpse.death()
	corpse.moveToNullspace()
	TEST_ASSERT(!arena.owns_area(get_area(corpse)), "Труп пропал с полигона.")
	var/list/entry = antag_training_target_entry(owner, corpse)
	TEST_ASSERT(entry && entry["can_manage"], "Пульт даёт хозяину удалить вынесенный труп.")
	training_squad_act(owner, "target_delete", list("id" = REF(corpse)))
	TEST_ASSERT(QDELETED(corpse), "Хозяин удаляет свою мёртвую цель вне полигона.")

	var/mob/living/carbon/human/foreign = training_target_of(stranger)
	foreign.death()
	training_squad_act(owner, "target_delete", list("id" = REF(foreign)))
	TEST_ASSERT(!QDELETED(foreign), "Чужую цель пульт не удаляет.")

	var/obj/structure/closet/box = new(arena.zones["pve"]["target"])
	TEST_ASSERT(arena.claim_target(box, owner), "Шкаф учтён как цель.")
	stranger.current_body.forceMove(box)
	training_squad_act(owner, "target_delete", list("id" = REF(box)))
	TEST_ASSERT(!QDELETED(box) && !QDELETED(stranger.current_body), "Цель с участником внутри не удаляется.")
	stranger.current_body.forceMove(arena.entry_turf)
	training_squad_act(owner, "target_delete", list("id" = REF(box)))
	TEST_ASSERT(QDELETED(box), "Пустую цель-объект хозяин удаляет.")

/datum/unit_test/proc/antag_training_target_entry(datum/antag_training_session/session, atom/target)
	for(var/list/entry as anything in session.ui_data(session.current_body)["targets"])
		if(entry["id"] == REF(target))
			return entry

/// Залежавшиеся мёртвые цели уступают место новой, начиная со старой; занятые и живые остаются.
/datum/unit_test/antag_training_dead_targets_free_room/Run()
	var/datum/antag_training_session/session = allocate_training_session()
	TEST_ASSERT(session.prepare(), "Полигон должен подготовиться.")
	var/datum/antag_training_arena/arena = session.arena
	var/datum/antagonist/heretic/heretic = IS_HERETIC(session.avatar)
	var/mob/living/carbon/human/alive = training_target_of(session)
	var/list/corpses = list()
	for(var/index in 2 to ANTAG_TRAINING_TARGET_LIMIT)
		var/mob/living/carbon/human/corpse = training_target_of(session, "corpse")
		TEST_ASSERT_NOTNULL(corpse, "Учебный труп [index] создан.")
		corpses += corpse
	TEST_ASSERT_EQUAL(length(arena.targets), ANTAG_TRAINING_TARGET_LIMIT, "Лимит заполнен.")
	TEST_ASSERT_NULL(training_target_of(session), "Свежие трупы держат лимит.")
	TEST_ASSERT(!session.ui_data(session.current_body)["target_room"], "Пульт показывает, что места нет.")

	var/mob/living/carbon/human/hunted = corpses[1]
	var/mob/living/carbon/human/dragged = corpses[2]
	var/mob/living/carbon/human/oldest = corpses[3]
	for(var/mob/living/carbon/human/corpse as anything in corpses)
		training_age_corpse(corpse)
	oldest.timeofdeath -= 1 SECONDS
	hunted.timeofdeath -= 2 SECONDS
	dragged.timeofdeath -= 2 SECONDS
	heretic.set_hunt_target(hunted.mind)
	dragged.forceMove(get_step(session.current_body, EAST))
	session.current_body.start_pulling(dragged, supress_message = TRUE)
	TEST_ASSERT(session.ui_data(session.current_body)["target_room"], "Залежавшиеся трупы освобождают место.")

	antag_training_console_act(session, allocate(/datum/tgui, session.current_body, session, "AntagTraining"), "spawn", list("id" = "human", "zone" = "pve"))
	TEST_ASSERT(QDELETED(oldest), "Первым уходит самый старый незанятый труп.")
	TEST_ASSERT_EQUAL(length(arena.targets), ANTAG_TRAINING_TARGET_LIMIT, "Новая цель встала на его место.")
	TEST_ASSERT(!QDELETED(alive) && !QDELETED(hunted) && !QDELETED(dragged), "Живая цель, цель охоты и тело в руках остаются.")
	for(var/mob/living/carbon/human/corpse as anything in corpses - list(oldest, hunted, dragged))
		TEST_ASSERT(!QDELETED(corpse), "Лишние трупы не удаляются.")

/// Кнопка «Убрать моих мёртвых» снимает только свои незанятые трупы, а при полном лимите пульт объясняет причину.
/datum/unit_test/antag_training_clear_own_dead_targets/Run()
	var/list/sessions = training_squad_sessions(2)
	TEST_ASSERT(length(sessions) == 2, "Два участника на полигоне.")
	var/datum/antag_training_session/owner = sessions[1]
	var/datum/antag_training_session/stranger = sessions[2]
	var/mob/living/carbon/human/alive = training_target_of(owner)
	var/mob/living/carbon/human/first_dead = training_target_of(owner, "corpse")
	var/mob/living/carbon/human/second_dead = training_target_of(owner)
	second_dead.death()
	var/mob/living/carbon/human/on_rune = training_target_of(owner, "corpse")
	var/obj/effect/eldritch/big/rune = new(get_turf(on_rune))
	TEST_ASSERT(rune.reserve_atoms(list(on_rune)), "Руна держит тело.")
	var/mob/living/carbon/human/foreign = training_target_of(stranger, "corpse")
	TEST_ASSERT_EQUAL(owner.ui_data(owner.current_body)["dead_mine"], 2, "Пульт считает свои незанятые трупы.")
	training_squad_act(owner, "target_clear_dead")
	TEST_ASSERT(QDELETED(first_dead) && QDELETED(second_dead), "Свои мёртвые цели убраны.")
	TEST_ASSERT(!QDELETED(alive) && !QDELETED(on_rune) && !QDELETED(foreign), "Живая цель, тело на руне и чужой труп остаются.")
	TEST_ASSERT_EQUAL(owner.ui_data(owner.current_body)["dead_mine"], 0, "Убирать больше нечего.")
	rune.release_atoms()
	qdel(rune)

	var/datum/antag_training_arena/arena = owner.arena
	while(arena.has_target_room(1, owner))
		TEST_ASSERT(arena.claim_target(new /obj/item/pen(arena.entry_turf), owner), "Свободное место принимает цель.")
	owner.last_feedback = null
	training_squad_act(owner, "spawn", list("id" = "human", "zone" = "pve"))
	TEST_ASSERT(findtext(owner.last_feedback, "[ANTAG_TRAINING_TARGET_LIMIT]"), "Отказ при полном лимите называет предел: [owner.last_feedback].")
