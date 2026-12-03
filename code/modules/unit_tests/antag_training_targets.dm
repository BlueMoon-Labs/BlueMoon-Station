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

/// Труп без разума при уборке проверяется по всем участникам, даже если среди них нет еретика.
/datum/unit_test/antag_training_mindless_corpse_reclaim/Run()
	var/list/sessions = training_squad_sessions(2)
	TEST_ASSERT(length(sessions) == 2, "Два участника на полигоне.")
	var/datum/antag_training_session/first = sessions[1]
	var/datum/antag_training_arena/arena = first.arena
	var/mob/living/carbon/human/corpse = training_target_of(first)
	TEST_ASSERT_NOTNULL(corpse, "Цель создана.")
	QDEL_NULL(corpse.mind)
	training_age_corpse(corpse)
	TEST_ASSERT(!arena.target_in_use(corpse, TRUE), "Ничей труп без разума можно убрать.")
	var/datum/antag_training_session/last = arena.members[length(arena.members)]
	last.practice_target = WEAKREF(corpse)
	TEST_ASSERT(arena.target_in_use(corpse, TRUE), "Мишень последнего участника не убирается.")
	last.practice_target = null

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
	on_rune.forceMove(owner.arena.zones["laboratory"]["target"])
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

/// «Человек с пистолетом» держит учебный пистолет полигона: его берёт Сглаз ствола, он считается для Мгновения и уходит вместе с целью.
/datum/unit_test/antag_training_armed_target/Run()
	var/datum/antag_training_session/session = allocate_training_session()
	TEST_ASSERT(session.prepare(), "Полигон должен подготовиться.")
	TEST_ASSERT(session.prepare_path(PATH_LEAD, 1), "Подготовлен путь Свинца.")
	var/datum/antag_training_arena/arena = session.arena
	var/mob/living/carbon/human/gunman = training_target_of(session, "armed", "range")
	TEST_ASSERT_NOTNULL(gunman, "Цель с пистолетом создана.")
	var/obj/item/gun/ballistic/gun = locate() in gunman.held_items
	TEST_ASSERT_NOTNULL(gun, "Пистолет в руке цели.")
	TEST_ASSERT(heretic_lead_armed(gunman), "Цель вооружена для Мгновения.")
	var/datum/antagonist/heretic/heretic = IS_HERETIC(session.current_body)
	var/datum/eldritch_knowledge/base_lead/lead = heretic.get_knowledge(/datum/eldritch_knowledge/base_lead)
	TEST_ASSERT_EQUAL(length(lead.hex_guns(gunman)), 1, "Сглаз ствола берёт пистолет цели.")
	lead.school = HERETIC_LEAD_SCHOOL_GUNSLINGER
	var/standoff_reason = lead.standoff_block_reason(session.current_body)
	TEST_ASSERT(findtext(standoff_reason, "«[GLOB.antag_training_creatures["armed"]["name"]]»") && findtext(standoff_reason, "«Стреляет»"), "Отказ Мгновения на полигоне ведёт к стреляющим целям: [standoff_reason]")
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human)
	TEST_ASSERT_EQUAL(antag_training_shooter_hint(crew), "", "Вне полигона подсказки о стрелках нет.")
	var/armed_name = "«[GLOB.antag_training_creatures["armed"]["name"]]»"
	var/no_target_reason = lead.hex_block_reason(session.current_body, null)
	TEST_ASSERT(findtext(no_target_reason, armed_name) && !findtext(no_target_reason, "«Стреляет»"), "Сглаз без цели на полигоне ведёт к цели с пистолетом, стрельба ему не нужна: [no_target_reason]")
	var/mob/living/carbon/human/bystander = allocate(/mob/living/carbon/human, get_turf(session.current_body))
	var/unarmed_reason = lead.hex_block_reason(session.current_body, bystander)
	TEST_ASSERT(findtext(unarmed_reason, "нет боевого огнестрела") && findtext(unarmed_reason, armed_name), "Сглаз по безоружной цели на полигоне ведёт к цели с пистолетом: [unarmed_reason]")
	var/hunt_reason = lead.sound_hunt_reason(session.current_body)
	TEST_ASSERT(findtext(hunt_reason, armed_name) && findtext(hunt_reason, "«Стреляет»"), "Охота на звук без выстрелов на полигоне ведёт к стреляющей цели: [hunt_reason]")
	TEST_ASSERT(gun.training_origin?.resolve() == arena, "Пистолет принадлежит полигону и не уйдёт с него.")
	TEST_ASSERT(session.delete_target(gunman), "Цель удаляется.")
	TEST_ASSERT(QDELETED(gun), "Пистолет удаляется вместе с целью.")
	var/datum/heretic_path/path = GLOB.heretic_paths[PATH_LEAD]
	var/target_name = GLOB.antag_training_creatures["armed"]["name"]
	TEST_ASSERT(findtext(path.combat_practice, "«[target_name]»") && HERETIC_LEAD_STANDOFF_SHOOTERS == 3, "Совет Свинца ведёт к цели с пистолетом и называет троих для Мгновения.")

/// Тело в идущем обряде пульт не удаляет ни по одному, ни «Очистить своё» и объясняет почему; тело у руны не уходит под чистку залежавшихся.
/datum/unit_test/antag_training_target_ritual_guard/Run()
	var/datum/antag_training_session/session = allocate_training_session()
	TEST_ASSERT(session.prepare(), "Полигон должен подготовиться.")
	var/datum/antag_training_arena/arena = session.arena
	var/mob/living/carbon/human/offered = training_target_of(session, "corpse")
	var/obj/effect/eldritch/big/rune = new(get_turf(offered))
	TEST_ASSERT(rune.reserve_atoms(list(offered)), "Руна держит тело.")
	session.last_feedback = null
	training_squad_act(session, "target_delete", list("id" = REF(offered)))
	TEST_ASSERT(!QDELETED(offered), "Тело в обряде не удаляется.")
	TEST_ASSERT(findtext(session.last_feedback, "обряд"), "Отказ называет обряд: [session.last_feedback].")
	session.clear_personal_entities()
	TEST_ASSERT(!QDELETED(offered), "«Очистить своё» не трогает тело в обряде.")
	rune.release_atoms()

	var/mob/living/carbon/human/laid = training_target_of(session, "corpse")
	laid.forceMove(get_step(rune, EAST))
	training_age_corpse(laid)
	TEST_ASSERT(!(laid in arena.stale_dead_targets()), "Тело у руны не залежалось.")
	TEST_ASSERT(!(laid in session.own_dead_targets()), "Кнопка «Убрать моих мёртвых» тело у руны не трогает.")
	qdel(rune)
	TEST_ASSERT(laid in arena.stale_dead_targets(), "Без руны рядом залежавшееся тело уступает место.")
	training_squad_act(session, "target_delete", list("id" = REF(offered)))
	TEST_ASSERT(QDELETED(offered), "После обряда тело удаляется.")

/datum/unit_test/proc/training_shooter_spot(mob/living/gunman, dx, dy = 0)
	return locate(gunman.x + dx, gunman.y + dy, gunman.z)

/// Без галочки «Человек с пистолетом» молчит, с ней бьёт только по видимым создателю и его отряду, живой и не через стену.
/datum/unit_test/antag_training_armed_shooter/Run()
	var/list/sessions = training_squad_sessions(2)
	TEST_ASSERT(length(sessions) == 2, "Два участника на полигоне.")
	var/datum/antag_training_session/owner = sessions[1]
	var/datum/antag_training_session/stranger = sessions[2]
	var/datum/antag_training_arena/arena = owner.arena
	var/mob/living/carbon/human/quiet = arena.spawn_creature("armed", "range", FALSE, owner)
	TEST_ASSERT_NOTNULL(quiet, "Цель с пистолетом создана.")
	var/datum/component/antag_training_shooter/quiet_arms = quiet.GetComponent(/datum/component/antag_training_shooter)
	TEST_ASSERT(quiet_arms && !quiet_arms.shot_timer && isnull(quiet_arms.volley()), "Без галочки цель не стреляет.")
	TEST_ASSERT(owner.delete_target(quiet), "Тихая цель убрана.")
	training_squad_act(owner, "spawn", list("id" = "armed", "zone" = "range", "active" = TRUE))
	var/mob/living/carbon/human/gunman
	for(var/mob/living/carbon/human/body in arena.targets)
		if(body.GetComponent(/datum/component/antag_training_shooter))
			gunman = body
	TEST_ASSERT_NOTNULL(gunman, "Пульт создаёт стреляющую цель.")
	var/datum/component/antag_training_shooter/shooter = gunman.GetComponent(/datum/component/antag_training_shooter)
	var/mob/living/own = owner.current_body
	var/mob/living/other = stranger.current_body
	var/turf/near = training_shooter_spot(gunman, -3)
	other.forceMove(arena.entry_turf)
	own.forceMove(near)
	TEST_ASSERT(can_see(gunman, own, ANTAG_TRAINING_SHOOTER_RANGE), "Линия огня открыта.")
	TEST_ASSERT_EQUAL(shooter.volley(), own, "Стреляет по создателю на виду.")
	var/obj/structure/falsewall/wall = allocate(/obj/structure/falsewall, training_shooter_spot(gunman, -1))
	TEST_ASSERT_NULL(shooter.volley(), "Через стену не стреляет.")
	qdel(wall)
	own.forceMove(arena.entry_turf)
	TEST_ASSERT_NULL(shooter.volley(), "В центр полигона не стреляет.")
	other.forceMove(near)
	TEST_ASSERT_NULL(shooter.volley(), "Чужого участника не трогает.")
	var/datum/antag_training_squad/team = arena.create_squad(owner, "Альфа")
	team.add_member(stranger)
	TEST_ASSERT_EQUAL(shooter.volley(), other, "По отряду создателя стреляет.")
	stranger.connected = TRUE
	var/ssd_shot = shooter.volley()
	stranger.connected = FALSE
	TEST_ASSERT_NULL(ssd_shot, "По SSD не стреляет.")
	var/obj/item/gun/first = locate() in gunman.held_items
	gunman.Paralyze(1 SECONDS)
	TEST_ASSERT(!(first in gunman.held_items) && isturf(first.loc), "Сбитая с ног цель роняет пистолет.")
	TEST_ASSERT_NULL(shooter.volley(), "Лёжа без пистолета не стреляет.")
	var/list/budget = new_wait_budget(2 SECONDS, "цель встала")
	while(gunman.IsParalyzed() && wait_budget_tick(budget))
		continue
	TEST_ASSERT_EQUAL(shooter.volley(), other, "Вставшая цель подбирает пистолет и снова стреляет.")
	TEST_ASSERT(first in gunman.held_items, "Пистолет снова в руке.")
	gunman.death()
	TEST_ASSERT_NULL(shooter.volley(), "Мёртвая цель не стреляет.")
	gunman.dropItemToGround(first)
	first.forceMove(arena.entry_turf)
	training_squad_act(owner, "target_heal", list("id" = REF(gunman)))
	TEST_ASSERT(gunman.stat == CONSCIOUS && (first in gunman.held_items), "«Исцелить» возвращает отброшенный пистолет в руку.")
	gunman.dropItemToGround(first)
	other.put_in_hands(first)
	training_squad_act(owner, "target_heal", list("id" = REF(gunman)))
	var/obj/item/gun/second = locate() in gunman.held_items
	TEST_ASSERT(second && second != first && (first in other.held_items), "Пистолет унёс игрок: «Исцелить» выдаёт новый, чужой не отбирает.")
	other.dropItemToGround(first)
	qdel(first)
	gunman.dropItemToGround(second)
	TEST_ASSERT(owner.delete_target(gunman), "Цель удаляется.")
	TEST_ASSERT(QDELETED(second), "Пистолет на полу уходит вместе с целью.")

/// Учебная пуля для Свинца - чужая боевая: под огнём даёт патронташ, попадание и Ловля дают Свинец, а ран нет.
/datum/unit_test/antag_training_shooter_feeds_lead/Run()
	var/datum/antag_training_session/session = allocate_training_session()
	TEST_ASSERT(session.prepare(), "Полигон должен подготовиться.")
	TEST_ASSERT(session.prepare_path(PATH_LEAD, 1), "Подготовлен путь Свинца.")
	var/mob/living/carbon/human/gunman = session.arena.spawn_creature("armed", "range", TRUE, session)
	var/datum/component/antag_training_shooter/shooter = gunman?.GetComponent(/datum/component/antag_training_shooter)
	TEST_ASSERT_NOTNULL(shooter, "Стреляющая цель создана.")
	var/mob/living/carbon/human/body = session.current_body
	var/datum/antagonist/heretic/heretic = IS_HERETIC(body)
	var/datum/eldritch_knowledge/base_lead/lead = heretic.get_knowledge(/datum/eldritch_knowledge/base_lead)
	body.forceMove(training_shooter_spot(gunman, -1))
	lead.bandolier = 0
	lead.fire_heard = list()
	lead.combat_resource = 1
	COOLDOWN_RESET(lead, whiz_harvest)
	TEST_ASSERT_EQUAL(shooter.volley(), body, "Цель стреляет в еретика.")
	TEST_ASSERT_EQUAL(lead.bandolier, 1, "Выстрел цели в сторону еретика кладёт Свинец в патронташ.")
	var/list/budget = new_wait_budget(3 SECONDS, "учебная пуля долетела")
	while(lead.combat_resource < 2 && wait_budget_tick(budget))
		continue
	TEST_ASSERT_EQUAL(lead.combat_resource, 2, "Попавшая учебная пуля даёт Свинец, как пуля врага.")
	TEST_ASSERT(body.getBruteLoss() == 0 && body.getFireLoss() == 0 && !length(body.all_wounds), "Учебная пуля не ранит.")
	TEST_ASSERT(body.getStaminaLoss() <= 3 * ANTAG_TRAINING_SHOT_STAMINA, "Учебная пуля лишь чуть сбивает дыхание.")
	COOLDOWN_RESET(lead, whiz_harvest)
	var/datum/status_effect/heretic_lead_catch/window = body.apply_status_effect(/datum/status_effect/heretic_lead_catch, lead)
	TEST_ASSERT_EQUAL(shooter.volley(), body, "Цель стреляет в ловящего.")
	budget = new_wait_budget(3 SECONDS, "учебная пуля поймана")
	while(!window.caught && wait_budget_tick(budget))
		continue
	TEST_ASSERT(window.caught >= 1, "Ловля пули берёт учебную пулю.")
	body.remove_status_effect(window)
	lead.bandolier = 0
	lead.fire_heard = list()
	budget = new_wait_budget(ANTAG_TRAINING_SHOOTER_DELAY + 1 SECONDS, "цель стреляет сама")
	while(!lead.bandolier && wait_budget_tick(budget))
		continue
	TEST_ASSERT(lead.bandolier >= 1, "Цель с галочкой стреляет сама по таймеру, без ручного выстрела.")
