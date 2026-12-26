/// Ритуальный ключ больше не взрывает печати: одну печать размыкает Открывающий удар, все видимые - Размыкание.
/datum/unit_test/heretic_lock_key_ignores_seals/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	var/mob/living/user = heretic.owner.current
	heretic.selected_path = PATH_LOCK
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_key)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/lock_release)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/lock_key/recipe = heretic.get_knowledge(/datum/eldritch_knowledge/lock_key)
	TEST_ASSERT(recipe.on_finished_recipe(user, list(), get_turf(user)), "Создаётся ритуальный ключ.")
	var/obj/item/heretic_path_relic/lock_key/key = recipe.new_path_relic_ref.resolve()
	allocated += key
	user.put_in_hands(key)
	var/turf/center = get_step(get_step(user, EAST), EAST)
	var/obj/structure/heretic_lock_seal/seal = knowledge.create_seal(center, user)
	TEST_ASSERT_NOTNULL(seal, "Печать стоит.")
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(center, EAST))
	user.a_intent = INTENT_HARM
	key.afterattack(seal, user, FALSE)
	TEST_ASSERT(!QDELETED(seal), "Ключ во вреде печать не взрывает.")
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "Ключ не ранит соседа печати.")
	TEST_ASSERT(COOLDOWN_FINISHED(key, relic_cooldown), "Щелчок ключом по печати не тратит откат ключа.")
	var/datum/eldritch_knowledge/lock_key/key_knowledge = allocate(/datum/eldritch_knowledge/lock_key)
	var/datum/eldritch_knowledge/spell/lock_release/release = allocate(/datum/eldritch_knowledge/spell/lock_release)
	TEST_ASSERT(!findtext(jointext(key_knowledge.details, " "), "печать"), "Ключница больше не обещает взрыв печати.")
	TEST_ASSERT(!findtext(jointext(release.details, " "), "ключом"), "Размыкание не называет ключ.")
	TEST_ASSERT(findtext(jointext(release.details, " "), "Открывающий удар"), "Размыкание называет одиночный взрыв Открывающим ударом.")
	TEST_ASSERT(!findtext(jointext(key.examine(user), " "), "Размыкани"), "Осмотр ключа не обещает взрыв печати.")
	knowledge.on_body_lose(user)
	TEST_ASSERT(QDELETED(seal), "Потеря тела удаляет печать.")

/// Печати расходуют ключи только при успешной установке и имеют общий предел.
/datum/unit_test/heretic_lock_seals/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	var/mob/living/user = heretic.owner.current
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/turf/first_place = get_step(user, EAST)
	var/obj/structure/heretic_lock_seal/first = knowledge.create_seal(first_place, user)
	TEST_ASSERT_NOTNULL(first, "Свободный пол принимает печать.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 1, "Успешная печать стоит один ключ.")
	TEST_ASSERT_EQUAL(first.max_integrity, 60, "Начальная печать имеет 60 прочности.")
	TEST_ASSERT_NULL(knowledge.create_seal(first_place, user), "На одну клетку нельзя поставить две печати.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 1, "Отклонённая установка не расходует ключ.")
	TEST_ASSERT(knowledge.valid_seal_turf(get_turf(user), user), "Печать встаёт и под стоящим человеком.")
	var/obj/structure/heretic_lock_seal/second = knowledge.create_seal(get_step(user, NORTH), user)
	TEST_ASSERT_NOTNULL(second, "Второй ключ создаёт вторую печать.")
	TEST_ASSERT_NULL(knowledge.create_seal(get_step(user, NORTHEAST), user), "Пустой запас не создаёт печать.")
	knowledge.gain_combat_resource(10)
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 4, "Ключи не переполняют запас.")
	knowledge.create_seal(get_step(user, NORTHEAST), user)
	knowledge.create_seal(get_step(first_place, EAST), user)
	TEST_ASSERT_EQUAL(length(knowledge.seals), 4, "Начальный предел равен четырём печатям.")
	TEST_ASSERT_NULL(knowledge.create_seal(get_step(get_step(user, NORTH), NORTH), user), "Лимит не обходится оставшимися ключами.")
	first.take_damage(100, BRUTE, MELEE)
	TEST_ASSERT(QDELETED(first), "Обычный урон разрушает печать.")
	TEST_ASSERT_EQUAL(length(knowledge.seals), 3, "Разрушение освобождает место в общем пределе.")

/// После заполнения запаса печати расходуют ключи и обновляют число на HUD до нуля.
/datum/unit_test/heretic_lock_resource_cap/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_LOCK)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/atom/movable/screen/alert/heretic_resource/indicator = user.alerts["heretic_path_resource"]
	TEST_ASSERT_NOTNULL(indicator, "Изучение Замка создаёт индикатор ключей.")
	knowledge.gain_combat_resource(10)
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 4, "Запас заполнен до четырёх ключей.")
	TEST_ASSERT_EQUAL(indicator.displayed_value, 4, "HUD показывает полный запас.")
	for(var/direction in list(EAST, NORTH, NORTHEAST, EAST))
		var/obj/structure/heretic_lock_seal/seal = knowledge.create_seal(get_step(user, direction), user)
		TEST_ASSERT_NOTNULL(seal, "После заполнения запаса ключ можно потратить на печать.")
		qdel(seal)
		TEST_ASSERT_EQUAL(indicator.displayed_value, knowledge.combat_resource, "Расход немедленно обновляет числовое состояние HUD.")
		TEST_ASSERT(findtext(indicator.maptext, ">[knowledge.combat_resource]/4</div>"), "Видимый текст HUD соответствует оставшимся ключам.")
		var/list/resource = knowledge.get_combat_resource_data()
		TEST_ASSERT_EQUAL(resource["value"], knowledge.combat_resource, "Кодекс показывает тот же остаток.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 0, "Четыре печати исчерпывают запас.")
	TEST_ASSERT(!knowledge.seal_spell.can_target(get_step(user, EAST), user, TRUE), "Пустой запас блокирует создание печати.")
	knowledge.gain_combat_resource()
	TEST_ASSERT_EQUAL(indicator.displayed_value, 1, "Добыча после опустошения обновляет HUD.")
	TEST_ASSERT(knowledge.seal_spell.can_target(get_step(user, EAST), user, TRUE), "Новый ключ снова позволяет создать печать.")

/// Союзники и антимагия проходят через печать, проверка прохода не тратит заряды защиты.
/datum/unit_test/heretic_lock_passage/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	var/mob/living/user = heretic.owner.current
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/turf/destination = get_step(user, EAST)
	var/obj/structure/heretic_lock_seal/seal = knowledge.create_seal(destination, user)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(destination, NORTH))
	TEST_ASSERT(seal.CanPass(user, destination), "Хозяин свободно проходит через печать.")
	TEST_ASSERT(!seal.CanPass(victim, destination), "Печать удерживает обычного противника.")
	TEST_ASSERT(!victim.Move(destination, SOUTH), "Настоящее движение не проходит сквозь печать.")
	var/datum/antagonist/heretic/ally = allocate_heretic(get_step(user, NORTH))
	TEST_ASSERT(seal.CanPass(ally.owner.current, destination), "Другой еретик тоже проходит через печать.")
	var/datum/component/anti_magic/protection = victim.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 5)
	TEST_ASSERT(seal.CanPass(victim, destination), "Защита от магии открывает проход.")
	TEST_ASSERT(seal.CanPass(victim, destination), "Повторная проверка прохода остаётся безопасной.")
	TEST_ASSERT_EQUAL(protection.charges, 5, "Проход не расходует заряды антимагии.")
	TEST_ASSERT(victim.Move(destination, SOUTH), "Защищённый противник действительно проходит через печать.")
	var/obj/item/nullrod/rod = allocate(/obj/item/nullrod)
	seal.attackby(rod, victim)
	TEST_ASSERT(QDELETED(seal), "Нуль-жезл сразу разрушает печать.")

/// Хватка отпирает реальные шлюзы и шкафы, сохраняя сварку и общий интервал добычи ключей.
/datum/unit_test/heretic_lock_opening/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	var/mob/living/user = heretic.owner.current
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_grasp)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/lock_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/lock_grasp)
	knowledge.combat_resource = 0
	user.a_intent = INTENT_DISARM
	var/obj/machinery/door/airlock/door = allocate(/obj/machinery/door/airlock, get_step(user, EAST))
	door.locked = TRUE
	door.welded = TRUE
	TEST_ASSERT(!grasp.on_mansus_grasp(door, user, TRUE), "Сварка не позволяет открыть шлюз.")
	TEST_ASSERT(door.locked, "Неудачная хватка не поднимает болты.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 0, "Неудача не создаёт ключ.")
	door.welded = FALSE
	TEST_ASSERT(grasp.on_mansus_grasp(door, user, TRUE), "Хватка открывает запертый шлюз.")
	TEST_ASSERT(!door.locked && !door.density, "Болты подняты, шлюз действительно открыт.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 1, "Успешное открытие даёт ключ.")
	TEST_ASSERT(!grasp.on_mansus_grasp(door, user, TRUE), "Открытый шлюз нельзя использовать повторно.")
	var/obj/structure/closet/closet = allocate(/obj/structure/closet, get_step(user, NORTH))
	closet.locked = TRUE
	TEST_ASSERT(grasp.on_mansus_grasp(closet, user, TRUE), "Хватка открывает запертый шкаф.")
	TEST_ASSERT(closet.opened && !closet.locked, "Шкаф открыт, а его замок снят.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 1, "Второй замок не обходит общий интервал добычи.")

/// Хватка на вреде запирает шлюз на 20 секунд, делит с отпиранием задержку ключей и снимает болты по сроку.
/datum/unit_test/heretic_lock_grasp_bolt/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	var/mob/living/user = heretic.owner.current
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_grasp)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/lock_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/lock_grasp)
	knowledge.combat_resource = 0
	var/obj/machinery/door/airlock/door = allocate(/obj/machinery/door/airlock, get_step(user, EAST))
	var/obj/machinery/door/airlock/second = allocate(/obj/machinery/door/airlock, get_step(user, NORTH))
	user.a_intent = INTENT_HARM
	TEST_ASSERT(grasp.on_mansus_grasp(door, user, TRUE), "Хватка на вреде запирает закрытый шлюз.")
	TEST_ASSERT(door.locked && door.density, "Шлюз остаётся закрытым на болты.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 1, "Запирание даёт ключ.")
	TEST_ASSERT(abs(timeleft(knowledge.grasp_bolts[door]) - 20 SECONDS) <= world.tick_lag, "Болты поднимутся через 20 секунд.")
	TEST_ASSERT(grasp.on_mansus_grasp(second, user, TRUE), "Второй шлюз тоже запирается.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 1, "Второе запирание не обходит общую задержку ключей.")
	knowledge.release_grasp_bolt(door)
	TEST_ASSERT(!door.locked && door.density, "По сроку болты поднимаются, шлюз остаётся закрытым.")
	TEST_ASSERT(!(door in knowledge.grasp_bolts), "Освобождённый шлюз больше не отслеживается.")
	user.a_intent = INTENT_DISARM
	TEST_ASSERT(grasp.on_mansus_grasp(second, user, TRUE), "В «Обезоружить» хватка открывает запертый ею шлюз.")
	TEST_ASSERT(!second.locked && !second.density, "Шлюз открыт и без болтов.")
	knowledge.release_grasp_bolt(second)
	TEST_ASSERT(!second.locked, "Срок запирания не опускает болты на уже открытом шлюзе.")
	TEST_ASSERT_EQUAL(length(knowledge.grasp_bolts), 0, "Все запирания освобождены.")
	user.a_intent = INTENT_HARM
	COOLDOWN_RESET(knowledge, resource_harvest)
	TEST_ASSERT(grasp.on_mansus_grasp(door, user, TRUE), "Шлюз снова заперт Хваткой.")
	var/timer = knowledge.grasp_bolts[door]
	door.unbolt()
	TEST_ASSERT(!(door in knowledge.grasp_bolts), "Поднятые кем-то болты Хватка забывает.")
	TEST_ASSERT_NULL(SStimer.timer_id_dict[timer], "Таймер Хватки снят вместе с чужим подъёмом болтов.")
	door.bolt()
	knowledge.release_grasp_bolt(door)
	TEST_ASSERT(door.locked, "Опущенные заново чужие болты Хватка не поднимает.")

/// Направленный удар проверяет препятствия, союзников и один раз расходует антимагию при попадании.
/datum/unit_test/heretic_lock_bolt/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	var/mob/living/user = heretic.owner.current
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	var/obj/effect/proc_holder/spell/pointed/heretic_lock/bolt/spell = allocate(/obj/effect/proc_holder/spell/pointed/heretic_lock/bolt)
	var/turf/middle = get_step(user, EAST)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(middle, EAST))
	var/obj/structure/blocker = allocate(/obj/structure, middle)
	blocker.density = TRUE
	TEST_ASSERT(!spell.can_target(victim, user, TRUE), "Даже прозрачное плотное препятствие блокирует удар.")
	spell.charge_counter = 0
	spell.cast(list(victim), user)
	TEST_ASSERT_EQUAL(spell.charge_counter, spell.charge_max, "Невозможный выстрел возвращает заряд.")
	TEST_ASSERT_EQUAL(victim.getFireLoss(), 0, "Сквозь препятствие нет урона.")
	qdel(blocker)
	var/datum/antagonist/heretic/ally = allocate_heretic(get_step(user, NORTH))
	TEST_ASSERT(!spell.can_target(ally.owner.current, user, TRUE), "Союзник не становится целью заклинания.")
	var/datum/component/anti_magic/protection = victim.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 5)
	TEST_ASSERT(!spell.can_target(victim, user, TRUE), "Защищённого от магии противника не выбрать.")
	spell.charge_counter = 0
	spell.cast(list(victim), user)
	TEST_ASSERT_EQUAL(spell.charge_counter, spell.charge_max, "Удар по защищённому возвращает перезарядку.")
	TEST_ASSERT_EQUAL(protection.charges, 5, "Защита не тратит заряды.")
	TEST_ASSERT_EQUAL(victim.getFireLoss(), 0, "Антимагия блокирует ожоги.")
	qdel(protection)
	spell.cast(list(victim), user)
	TEST_ASSERT(abs(victim.getFireLoss() - 25) < 0.001, "Незащищённая цель получает 25 ожогов.")
	TEST_ASSERT(abs(victim.getStaminaLoss() - 20) < 0.001, "Незащищённая цель получает 20 урона выносливости.")

/// Клинок активирует свою метку, добывает ключ и закрывает свободный проход позади противника.
/datum/unit_test/heretic_lock_mark/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	var/mob/living/user = heretic.owner.current
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_mark)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/lock_mark/mark_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/lock_mark)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	TEST_ASSERT(mark_knowledge.on_mansus_grasp(victim, user, TRUE), "Хватка накладывает метку Замка.")
	TEST_ASSERT_EQUAL(length(knowledge.marks), 1, "Знание отслеживает метку для очистки.")
	var/obj/item/melee/sickly_blade/lock/blade = allocate(/obj/item/melee/sickly_blade/lock)
	user.put_in_hands(blade)
	user.a_intent = INTENT_HARM
	blade.attack(victim, user)
	TEST_ASSERT(!victim.has_status_effect(/datum/status_effect/eldritch/lock), "Удар расходует метку.")
	TEST_ASSERT_EQUAL(length(knowledge.marks), 0, "Сработавшая метка больше не удерживается знанием.")
	TEST_ASSERT(abs(victim.getStaminaLoss() - 15) < 0.001, "Активация наносит 15 урона выносливости.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 3, "Активация возвращает один ключ.")
	TEST_ASSERT_EQUAL(length(knowledge.seals), 1, "За спиной появляется одна бесплатная печать.")
	var/obj/structure/heretic_lock_seal/seal = knowledge.seals[1]
	TEST_ASSERT_EQUAL(get_turf(seal), get_step(victim, EAST), "Печать появляется на стороне отступления от еретика.")
	TEST_ASSERT(seal.expires_at <= world.time + 8 SECONDS, "Метка создаёт короткую восьмисекундную печать.")

/// Размыкание рядом с несколькими печатями не складывает урон и заряды антимагии.
/datum/unit_test/heretic_lock_release/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	var/mob/living/user = heretic.owner.current
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	knowledge.create_seal(get_step(user, EAST), user)
	knowledge.create_seal(get_step(user, NORTH), user)
	var/turf/target_turf = get_step(user, NORTHEAST)
	var/mob/living/victim = allocate(/mob/living/carbon/human, target_turf)
	var/mob/living/protected = allocate(/mob/living/carbon/human, target_turf)
	var/datum/component/anti_magic/protection = protected.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 5)
	var/datum/antagonist/heretic/ally = allocate_heretic(target_turf)
	TEST_ASSERT(knowledge.release_seals(user), "Подготовленные печати размыкаются.")
	TEST_ASSERT(abs(victim.getBruteLoss() - 30) < 0.001, "Две соседние печати наносят 30 ушибов один раз.")
	TEST_ASSERT_EQUAL(protected.getBruteLoss(), 0, "Антимагия блокирует размыкание.")
	TEST_ASSERT_EQUAL(protection.charges, 4, "Защита расходуется один раз за всё применение.")
	TEST_ASSERT_EQUAL(ally.owner.current.getBruteLoss(), 0, "Другой еретик защищён от размыкания.")
	TEST_ASSERT_EQUAL(user.getBruteLoss(), 0, "Владелец не получает урон своих печатей.")
	TEST_ASSERT_EQUAL(length(knowledge.seals), 0, "Размыкание расходует все выбранные печати.")
	TEST_ASSERT(!knowledge.release_seals(user), "Без печатей заклинание не срабатывает.")

/// Снятие оплаченной печати возвращает ключ, но бесплатные печати не создают ресурс.
/datum/unit_test/heretic_lock_reclaim/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	var/mob/living/user = heretic.owner.current
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/obj/structure/heretic_lock_seal/paid = knowledge.create_seal(get_step(user, EAST), user)
	TEST_ASSERT_NOTNULL(paid, "Оплаченная печать создана.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 1, "Печать расходует ключ.")
	paid.on_attack_hand(user, INTENT_HELP)
	TEST_ASSERT(QDELETED(paid), "Ручное снятие убирает преграду.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 2, "Потраченный ключ возвращается.")
	var/obj/structure/heretic_lock_seal/free = knowledge.create_seal(get_step(user, NORTH), user, key_cost = 0)
	TEST_ASSERT_NOTNULL(free, "Бесплатная печать создана.")
	free.on_attack_hand(user, INTENT_HELP)
	TEST_ASSERT(QDELETED(free), "Бесплатную печать тоже можно снять.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 2, "Бесплатная печать не даёт лишний ключ.")
	var/obj/structure/heretic_lock_seal/broken = knowledge.create_seal(get_step(user, SOUTH), user)
	TEST_ASSERT_NOTNULL(broken, "Ещё одна печать создана.")
	broken.take_damage(100, BRUTE, MELEE)
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 1, "Уничтожение противником не возвращает ресурс.")

/// Усиление сохраняет повреждения и срок жизни уже созданных печатей.
/datum/unit_test/heretic_lock_hinges/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	var/mob/living/user = heretic.owner.current
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/obj/structure/heretic_lock_seal/seal = knowledge.create_seal(get_step(user, EAST), user)
	seal.take_damage(20, BRUTE, MELEE)
	var/original_expiry = seal.expires_at
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_hinges)
	TEST_ASSERT_EQUAL(seal.max_integrity, 90, "Изучение усиливает существующую печать.")
	TEST_ASSERT_EQUAL(seal.obj_integrity, 70, "Повреждение в 20 единиц сохраняется.")
	TEST_ASSERT_EQUAL(knowledge.seal_limit(), 10, "Изучение увеличивает общий предел до десяти.")
	var/datum/eldritch_knowledge/lock_hinges/hinges = heretic.get_knowledge(/datum/eldritch_knowledge/lock_hinges)
	hinges.passive_level = 3
	hinges.on_passive_upgrade(user)
	TEST_ASSERT_EQUAL(seal.max_integrity, 120, "Третий уровень даёт 120 прочности.")
	TEST_ASSERT_EQUAL(seal.obj_integrity, 100, "Покупка пассивки сохраняет прежние повреждения.")
	TEST_ASSERT_EQUAL(seal.expires_at, original_expiry, "Усиление не продлевает существование печати.")

/// Двор создаёт только предупреждённые свободные клетки и отклоняет старую подготовку после смерти.
/datum/unit_test/heretic_lock_court/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	var/mob/living/user = heretic.owner.current
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/turf/center = get_step(get_step(user, NORTHEAST), NORTHEAST)
	user.forceMove(center)
	var/list/positions = knowledge.court_turfs(center, user)
	TEST_ASSERT_EQUAL(length(positions), 8, "Открытый двор занимает восемь клеток вокруг центра.")
	TEST_ASSERT(!knowledge.raise_court(user, positions), "Начальный предел не вмещает полный двор.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 2, "Нехватка лимита не расходует ключи.")
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_hinges)
	var/generation = knowledge.court_generation
	knowledge.court_busy = TRUE
	knowledge.on_death(user)
	TEST_ASSERT(!knowledge.court_busy, "Смерть освобождает признак занятого заклинания.")
	TEST_ASSERT(!knowledge.raise_court(user, positions, expected_generation = generation), "Подготовка до смерти не завершается после возвращения в сознание.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 2, "Устаревшая подготовка не расходует ключи.")
	var/turf/blocked_place = positions[1]
	var/mob/living/blocker = allocate(/mob/living/carbon/human, blocked_place)
	TEST_ASSERT(knowledge.raise_court(user, positions, expected_generation = knowledge.court_generation), "Оставшиеся свободные места принимают двор.")
	TEST_ASSERT_EQUAL(length(knowledge.seals), 8, "Стоящего на краю двора печать накрывает.")
	TEST_ASSERT_EQUAL(get_turf(blocker), blocked_place, "Создание двора не выталкивает занятого моба.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 0, "Весь двор стоит два ключа.")
	for(var/obj/structure/heretic_lock_seal/seal as anything in knowledge.seals)
		TEST_ASSERT(get_turf(seal) in positions, "Печати появляются только на предупреждённых клетках.")

/// Двор на предельной дальности сохраняет дальнюю стену и пропускает занятую после предупреждения клетку.
/datum/unit_test/heretic_lock_court_edge/Run()
	var/turf/origin = locate(run_loc_floor_bottom_left.x - 1, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	var/turf/center = locate(origin.x + 5, origin.y, origin.z)
	var/turf/edge = get_step(center, EAST)
	var/datum/antagonist/heretic/heretic = allocate_heretic(origin)
	heretic.selected_path = PATH_LOCK
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_hinges)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	TEST_ASSERT_EQUAL(length(knowledge.court_turfs(edge, user)), 0, "Центр двора нельзя выбрать дальше пяти клеток.")
	TEST_ASSERT_NULL(knowledge.create_seal(edge, user), "Отдельная печать сохраняет прежнюю дальность.")
	var/list/positions = knowledge.court_turfs(center, user)
	TEST_ASSERT_EQUAL(length(positions), 8, "Предупреждение включает все восемь клеток ограды.")
	TEST_ASSERT(knowledge.raise_court(user, positions), "На предельной дальности создаётся полный двор.")
	TEST_ASSERT_EQUAL(length(knowledge.seals), 8, "Дальняя сторона ограды появляется вместе с остальными.")
	TEST_ASSERT(locate(/obj/structure/heretic_lock_seal) in edge, "Печать перекрывает дальний выход.")
	QDEL_LIST(knowledge.seals)
	knowledge.gain_combat_resource(2)
	var/obj/structure/closet/crate/blocker = allocate(/obj/structure/closet/crate, edge)
	TEST_ASSERT(knowledge.raise_court(user, positions), "Преграда на одной клетке не отменяет остальные печати.")
	TEST_ASSERT_EQUAL(length(knowledge.seals), 7, "Занятая после предупреждения клетка пропускается.")
	TEST_ASSERT(!(locate(/obj/structure/heretic_lock_seal) in get_turf(blocker)), "Двор не появляется внутри новой преграды.")

/// Ритуальный ключ работает при пустом запасе, оплачивается здоровьем и связан с владельцем знания.
/datum/unit_test/heretic_lock_relic/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	var/mob/living/user = heretic.owner.current
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_key)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/lock_key/recipe = heretic.get_knowledge(/datum/eldritch_knowledge/lock_key)
	TEST_ASSERT(recipe.on_finished_recipe(user, list(), get_turf(user)), "Обряд создаёт ритуальный ключ.")
	var/obj/item/heretic_path_relic/lock_key/key = recipe.new_path_relic_ref.resolve()
	allocated += key
	user.put_in_hands(key)
	key.cutting_time = 0
	TEST_ASSERT(!recipe.on_finished_recipe(user, list(), get_turf(user)), "Нельзя создать вторую работающую реликвию.")
	TEST_ASSERT(!key.cut_key(user), "Непустой запас не пополняется реликвией.")
	knowledge.combat_resource = 0
	TEST_ASSERT(key.cut_key(user), "При пустом запасе реликвия создаёт ключ.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 1, "Реликвия создаёт один ключ.")
	var/paid_damage = user.getBruteLoss()
	TEST_ASSERT(abs(paid_damage - 8) < 0.001, "Реликвия причиняет 8 ушибов.")
	knowledge.combat_resource = 0
	TEST_ASSERT(!key.cut_key(user), "Повторное применение ограничено перезарядкой.")
	TEST_ASSERT_EQUAL(user.getBruteLoss(), paid_damage, "Отказ не причиняет нового урона.")
	qdel(recipe)
	TEST_ASSERT(!key.authorized(user), "Удалённое знание отключает реликвию.")

/// Потеря тела удаляет печати, метки и только собственный экземпляр заклинания.
/datum/unit_test/heretic_lock_cleanup/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	var/mob/living/user = heretic.owner.current
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_mark)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/lock_mark/mark_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/lock_mark)
	var/obj/structure/heretic_lock_seal/seal = knowledge.create_seal(get_step(user, EAST), user)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, NORTH))
	mark_knowledge.on_mansus_grasp(victim, user, TRUE)
	var/datum/status_effect/eldritch/lock/mark = victim.has_status_effect(/datum/status_effect/eldritch/lock)
	var/obj/effect/proc_holder/spell/own_spell = knowledge.seal_spell
	var/obj/effect/proc_holder/spell/foreign_spell = allocate(/obj/effect/proc_holder/spell/pointed/heretic_lock/seal)
	heretic.owner.AddSpell(foreign_spell)
	knowledge.on_body_lose(user)
	TEST_ASSERT(QDELETED(seal), "Потеря тела удаляет печать.")
	TEST_ASSERT(QDELETED(mark), "Потеря тела снимает наложенную метку с чужого тела.")
	TEST_ASSERT(QDELETED(own_spell), "Потеря тела удаляет выданное знанием заклинание.")
	TEST_ASSERT(!QDELETED(foreign_spell), "Чужой экземпляр такого же заклинания сохраняется.")
	TEST_ASSERT_NULL(knowledge.lock_body, "Ссылка на старое тело очищается.")
	TEST_ASSERT_EQUAL(length(knowledge.seals) + length(knowledge.marks), 0, "В списках не остаётся старых эффектов.")
	knowledge.on_body_gain(user)
	TEST_ASSERT_NOTNULL(knowledge.seal_spell, "Новое получение тела восстанавливает способность.")
	var/obj/structure/heretic_lock_seal/expiring = knowledge.create_seal(get_step(user, EAST), user, lifetime = 0.1 SECONDS)
	TEST_ASSERT_NOTNULL(expiring, "Короткая печать создана.")
	TEST_ASSERT(wait_for_qdeleted(expiring), "По истечении срока печать удаляется сама.")
	TEST_ASSERT_EQUAL(length(knowledge.seals), 0, "Истечение срока освобождает общий предел.")

/datum/unit_test/proc/ascend_lock_fixture()
	var/datum/antagonist/heretic/heretic = allocate_heretic(run_loc_floor_bottom_left)
	heretic.selected_path = PATH_LOCK
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	heretic.gain_knowledge(/datum/eldritch_knowledge/final_eldritch/lock_final)
	var/mob/living/carbon/human/user = heretic.owner.current
	// view() печатей отбрасывает неосвещённые клетки, а освещённость арены зависит от того, когда до неё дойдёт SSlighting.
	user.see_in_dark = 8
	var/datum/eldritch_knowledge/final_eldritch/lock_final/finale = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/lock_final)
	finale.finished = TRUE
	heretic.ascended = TRUE
	finale.on_body_gain(user)
	return list("user" = user, "heretic" = heretic, "finale" = finale, "knowledge" = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock))

/datum/unit_test/proc/lock_keeper_turf(offset_x, offset_y)
	return locate(run_loc_floor_bottom_left.x + offset_x, run_loc_floor_bottom_left.y + offset_y, run_loc_floor_bottom_left.z)

/// Ключник перечисляет шлюзы в радиусе без двойников, заваренных и запретных помещений и выводит на клетку выбранного.
/datum/unit_test/heretic_lock_keeper_passage/Run()
	var/list/fixture = ascend_lock_fixture()
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_lock/knowledge = fixture["knowledge"]
	var/datum/eldritch_knowledge/final_eldritch/lock_final/finale = fixture["finale"]
	var/obj/effect/proc_holder/spell/self/heretic_lock/keeper/spell = locate() in finale.ascension_spell_instances
	TEST_ASSERT_NOTNULL(spell, "Вознесение Замка даёт Ключника.")
	TEST_ASSERT_EQUAL(spell.charge_max, HERETIC_LOCK_KEEPER_COOLDOWN, "Ключник перезаряжается 10 секунд.")
	var/obj/machinery/door/airlock/north_exit = allocate(/obj/machinery/door/airlock, lock_keeper_turf(0, 4))
	TEST_ASSERT_EQUAL(length(knowledge.keeper_destinations(user)), 0, "Без шлюза рядом Ключник не открывает переходов.")
	var/obj/machinery/door/airlock/entry = allocate(/obj/machinery/door/airlock, lock_keeper_turf(1, 0))
	var/obj/machinery/door/airlock/far_exit = allocate(/obj/machinery/door/airlock, lock_keeper_turf(4, 2))
	var/obj/machinery/door/airlock/twin = allocate(/obj/machinery/door/airlock, lock_keeper_turf(4, 3))
	var/obj/machinery/door/airlock/same_label = allocate(/obj/machinery/door/airlock, lock_keeper_turf(2, 4))
	var/obj/machinery/door/airlock/welded = allocate(/obj/machinery/door/airlock, lock_keeper_turf(3, 0))
	welded.welded = TRUE
	// Название зоны входит в подпись. На арене после других тестов могут остаться разные зоны.
	var/turf/label_tile = get_turf(same_label)
	var/area/old_area = get_area(label_tile)
	var/area/exit_area = get_area(far_exit)
	exit_area.contents.Add(label_tile)
	var/list/destinations = knowledge.keeper_destinations(user)
	old_area.contents.Add(label_tile)
	var/list/doors = list()
	var/list/labels = list()
	for(var/label in destinations)
		doors += destinations[label]
		labels[destinations[label]] = label
	TEST_ASSERT((north_exit in doors) && (far_exit in doors), "Шлюзы в радиусе доступны для выхода.")
	TEST_ASSERT(!(entry in doors), "Шлюз, у которого стоит еретик, не предлагается выходом.")
	TEST_ASSERT(!(twin in doors), "Соседняя створка того же проёма не дублирует выход.")
	TEST_ASSERT(!(welded in doors), "Заваренный шлюз не становится выходом.")
	TEST_ASSERT(same_label in doors, "Отдельный шлюз с тем же направлением и расстоянием сохраняется.")
	TEST_ASSERT(findtext(labels[north_exit], "север") && findtext(labels[north_exit], "4 кл."), "Подпись выхода называет направление и расстояние: [labels[north_exit]].")
	// Оба диагональных выхода в четырёх клетках. Порядок обхода шлюзов не гарантирован.
	TEST_ASSERT(labels[same_label] == "[labels[far_exit]] (2)" || labels[far_exit] == "[labels[same_label]] (2)", "Совпадающая подпись получает номер: [labels[same_label]], [labels[far_exit]].")
	TEST_ASSERT(!(far_exit in knowledge.keeper_destinations(user, 3)), "Шлюз дальше радиуса не предлагается.")
	var/area/room = get_area(user)
	var/original_flags = room.area_flags
	room.area_flags |= NOTELEPORT
	var/area_destinations = length(knowledge.keeper_destinations(user))
	var/area_teleport = knowledge.keeper_teleport(user, north_exit)
	room.area_flags = original_flags
	TEST_ASSERT_EQUAL(area_destinations, 0, "Помещение без телепортации закрыто для Ключника.")
	TEST_ASSERT(!area_teleport, "Запрет телепортации не пропускает переход.")
	TEST_ASSERT(knowledge.keeper_teleport(user, north_exit), "Ключник выводит через выбранный шлюз.")
	TEST_ASSERT_EQUAL(get_turf(user), get_turf(north_exit), "Еретик стоит на клетке выбранного шлюза.")
	addtimer(VARSET_CALLBACK(far_exit, welded, TRUE), 0.2 SECONDS)
	TEST_ASSERT(!knowledge.keeper_travel(user, far_exit), "Сварка выхода во время подготовки срывает переход.")
	TEST_ASSERT_EQUAL(get_turf(user), get_turf(north_exit), "Сорванный переход оставляет еретика на месте.")
	far_exit.welded = FALSE
	TEST_ASSERT(knowledge.keeper_travel(user, far_exit), "Секунда подготовки у шлюза открывает переход.")
	TEST_ASSERT_EQUAL(get_turf(user), get_turf(far_exit), "Переход с подготовкой приводит к выбранному шлюзу.")
	finale.on_body_lose(user)
	TEST_ASSERT(!knowledge.keeper_teleport(user, north_exit), "Без вознесения Ключник не работает.")

/// Шлюз за спиной вознёсшегося Замка закрывается на болты на 8 секунд; проём с человеком и чужие болты не трогаются.
/datum/unit_test/heretic_lock_keeper_bolts/Run()
	var/list/fixture = ascend_lock_fixture()
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/final_eldritch/lock_final/finale = fixture["finale"]
	var/datum/component/heretic_lock_keeper/keeper = user.GetComponent(/datum/component/heretic_lock_keeper)
	TEST_ASSERT_NOTNULL(keeper, "Вознесение Замка запирает шлюзы за героем.")
	var/obj/machinery/door/airlock/door = allocate(/obj/machinery/door/airlock, lock_keeper_turf(1, 0))
	door.machine_stat &= ~NOPOWER
	door.open(2)
	TEST_ASSERT(!door.density, "Шлюз открыт перед проходом.")
	user.forceMove(get_turf(door))
	user.forceMove(lock_keeper_turf(2, 0))
	TEST_ASSERT(wait_for_var(door, "locked", TRUE, 3 SECONDS), "Пройденный шлюз закрывается и опускает болты.")
	TEST_ASSERT(door.density, "Запертый за героем шлюз закрыт.")
	var/remaining = timeleft(keeper.bolted[door])
	TEST_ASSERT(remaining > HERETIC_LOCK_KEEPER_BOLT_TIME - 1 SECONDS && remaining <= HERETIC_LOCK_KEEPER_BOLT_TIME + world.tick_lag, "Болты держатся 8 секунд, осталось [remaining].")
	keeper.release_bolt(door)
	TEST_ASSERT(!door.locked && door.density, "По сроку болты поднимаются, шлюз остаётся закрытым.")
	TEST_ASSERT(!(door in keeper.bolted), "Освобождённый шлюз больше не отслеживается.")
	TEST_ASSERT(keeper.seal_behind(door), "Закрытый пустой шлюз запирается сразу.")
	door.unbolt()
	TEST_ASSERT(!(door in keeper.bolted), "Поднятые кем угодно болты больше не считаются болтами еретика.")
	door.bolt()
	keeper.release_bolt(door)
	TEST_ASSERT(door.locked, "Срок не поднимает болты, опущенные после этого кем-то другим.")
	door.unbolt()
	var/mob/living/carbon/human/bystander = allocate(/mob/living/carbon/human, get_turf(door))
	TEST_ASSERT(!keeper.seal_behind(door), "Шлюз с человеком в проёме не запирается.")
	TEST_ASSERT(!door.locked, "Болты не опускаются на человека.")
	bystander.forceMove(lock_keeper_turf(2, 2))
	var/list/examine_lines = list()
	SEND_SIGNAL(user, COMSIG_PARENT_EXAMINE, bystander, examine_lines)
	TEST_ASSERT(findtext(jointext(examine_lines, " "), "мультитул"), "Осмотр подсказывает, как снять болты.")
	TEST_ASSERT(keeper.seal_behind(door), "Опустевший проём снова запирается.")
	keeper.release_bolt(door)
	door.machine_stat |= NOPOWER
	TEST_ASSERT(!keeper.seal_behind(door), "Шлюз без питания не запирается.")
	TEST_ASSERT(!door.locked, "Болты шлюза без питания не опускаются.")
	door.machine_stat &= ~NOPOWER
	TEST_ASSERT(keeper.seal_behind(door), "С питанием шлюз снова запирается.")
	finale.on_body_lose(user)
	TEST_ASSERT_NULL(user.GetComponent(/datum/component/heretic_lock_keeper), "Потеря тела снимает Ключника.")
	TEST_ASSERT(!door.locked, "Потеря тела поднимает болты Ключника.")

/// Выбор Ключника держится до конца перехода: за секунду подготовки второй выбор не открыть, после перехода идёт перезарядка.
/datum/unit_test/heretic_lock_keeper_choice_lock/Run()
	var/list/fixture = ascend_lock_fixture()
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_lock/knowledge = fixture["knowledge"]
	var/datum/eldritch_knowledge/final_eldritch/lock_final/finale = fixture["finale"]
	var/obj/effect/proc_holder/spell/self/heretic_lock/keeper/spell = locate() in finale.ascension_spell_instances
	allocate(/obj/machinery/door/airlock, lock_keeper_turf(1, 0))
	var/obj/machinery/door/airlock/exit = allocate(/obj/machinery/door/airlock, lock_keeper_turf(4, 2))
	spell.charge_counter = spell.charge_max
	TEST_ASSERT(spell.can_cast(user, FALSE, TRUE), "У шлюза Ключник готов.")
	INVOKE_ASYNC(spell, TYPE_PROC_REF(/obj/effect/proc_holder/spell/self/heretic_lock/keeper, pass_through), user, knowledge, exit)
	TEST_ASSERT(spell.choosing, "Во время подготовки выбор ещё не закрыт.")
	TEST_ASSERT(!spell.can_cast(user, FALSE, TRUE), "Во время подготовки второй выбор не открыть.")
	TEST_ASSERT(wait_for_var(spell, "choosing", FALSE, 3 SECONDS), "Переход завершается.")
	TEST_ASSERT_EQUAL(get_turf(user), get_turf(exit), "Еретик вышел из выбранного шлюза.")
	TEST_ASSERT(spell.charge_counter < spell.charge_max, "После перехода идёт перезарядка.")

/// Без знания пути Замка вознесение не вешает на тело запирание шлюзов.
/datum/unit_test/heretic_lock_final_requires_path/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic(run_loc_floor_bottom_left)
	heretic.gain_knowledge(/datum/eldritch_knowledge/final_eldritch/lock_final)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/final_eldritch/lock_final/finale = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/lock_final)
	finale.finished = TRUE
	heretic.ascended = TRUE
	finale.on_body_gain(user)
	TEST_ASSERT_NULL(user.GetComponent(/datum/component/heretic_lock_keeper), "Без Тайны привратника шлюзы за спиной не запираются.")
	finale.on_body_lose(user)

/// Ключник: у обоих шлюзов открываются скважины, их связывает нить; переход рассыпает героя у входа и собирает у выхода, сорванный переход гасит порталы.
/datum/unit_test/heretic_lock_keeper_visuals/Run()
	var/list/fixture = ascend_lock_fixture()
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_lock/knowledge = fixture["knowledge"]
	var/obj/machinery/door/airlock/entry = allocate(/obj/machinery/door/airlock, lock_keeper_turf(1, 0))
	var/obj/machinery/door/airlock/exit = allocate(/obj/machinery/door/airlock, lock_keeper_turf(4, 2))
	var/turf/origin = get_turf(user)
	INVOKE_ASYNC(knowledge, TYPE_PROC_REF(/datum/eldritch_knowledge/base_lock, keeper_travel), user, exit)
	var/obj/effect/temp_visual/heretic_lock_portal/entry_portal = locate() in get_turf(entry)
	var/obj/effect/temp_visual/heretic_lock_portal/exit_portal = locate() in get_turf(exit)
	TEST_ASSERT_NOTNULL(entry_portal, "У входного шлюза открывается скважина.")
	TEST_ASSERT_NOTNULL(exit_portal, "У выходного шлюза открывается скважина.")
	TEST_ASSERT(entry_portal.ring in entry_portal.vis_contents, "Вокруг скважины щёлкает зубчатое колесо.")
	TEST_ASSERT(length(entry_portal.overlays) && length(entry_portal.ring.overlays), "Портал светится в темноте.")
	TEST_ASSERT(entry_portal.mouse_opacity == MOUSE_OPACITY_TRANSPARENT, "Портал не мешает кликам.")
	var/obj/effect/temp_visual/heretic_vfx/thread/thread = locate() in get_turf(entry)
	TEST_ASSERT_NOTNULL(thread, "Порталы связаны золотой нитью.")
	TEST_ASSERT_EQUAL(round(thread.angle), round(Get_Angle(get_turf(entry), get_turf(exit))), "Нить тянется к выходу.")
	TEST_ASSERT(!entry_portal.closing && !thread.settled, "Пока идёт подготовка, портал открыт и нить натянута.")
	TEST_ASSERT(wait_for_var(entry_portal, "closing", TRUE, 3 SECONDS), "Переход закрывает портал.")
	TEST_ASSERT_EQUAL(get_turf(user), get_turf(exit), "Герой вышел из выбранного шлюза, как раньше.")
	var/obj/effect/temp_visual/heretic_vfx/ghost/dissolve = locate() in origin
	TEST_ASSERT_NOTNULL(dissolve, "У входа герой рассыпается золотым призраком.")
	var/obj/effect/temp_visual/heretic_vfx/ghost/reform = locate() in get_turf(exit)
	TEST_ASSERT_NOTNULL(reform, "У выхода герой собирается из золота.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_vfx/converge) in get_turf(exit), "Ключи и искры стягиваются к выходу.")
	TEST_ASSERT(exit_portal.closing && thread.settled, "Второй портал и нить сходятся вместе с переходом.")
	TEST_ASSERT(wait_for_qdeleted(entry_portal) && wait_for_qdeleted(exit_portal), "Порталы исчезают.")
	TEST_ASSERT(wait_for_qdeleted(thread) && wait_for_qdeleted(dissolve) && wait_for_qdeleted(reform), "Нить и призраки гаснут.")
	var/obj/machinery/door/airlock/second_exit = allocate(/obj/machinery/door/airlock, lock_keeper_turf(0, 4))
	INVOKE_ASYNC(knowledge, TYPE_PROC_REF(/datum/eldritch_knowledge/base_lock, keeper_travel), user, second_exit)
	var/obj/effect/temp_visual/heretic_lock_portal/doomed = locate() in get_turf(second_exit)
	TEST_ASSERT_NOTNULL(doomed, "Новый переход снова открывает скважину.")
	second_exit.welded = TRUE
	TEST_ASSERT(wait_for_var(doomed, "closing", TRUE, 3 SECONDS), "Сорванный переход гасит портал.")
	TEST_ASSERT_EQUAL(get_turf(user), get_turf(exit), "Сорванный переход оставляет героя на месте.")
	TEST_ASSERT_NULL(locate(/obj/effect/temp_visual/heretic_vfx/ghost) in get_turf(second_exit), "Без перехода никто не собирается у выхода.")
	TEST_ASSERT(wait_for_qdeleted(doomed), "Погасший портал исчезает.")

/// Болты Ключника и хватки щёлкают над шлюзом замком-глифом с золотыми искрами.
/datum/unit_test/heretic_lock_bolt_visuals/Run()
	var/list/fixture = ascend_lock_fixture()
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_lock/knowledge = fixture["knowledge"]
	var/datum/component/heretic_lock_keeper/keeper = user.GetComponent(/datum/component/heretic_lock_keeper)
	var/obj/machinery/door/airlock/door = allocate(/obj/machinery/door/airlock, lock_keeper_turf(1, 0))
	door.machine_stat &= ~NOPOWER
	var/turf/door_turf = get_turf(door)
	var/list/before = list_vfx_bursts(door_turf)
	TEST_ASSERT(keeper.seal_behind(door), "Шлюз за героем запирается, как раньше.")
	TEST_ASSERT(door.locked, "Болты опущены.")
	var/obj/effect/temp_visual/heretic_lock_click/click = locate() in door_turf
	TEST_ASSERT_NOTNULL(click, "Над шлюзом щёлкает замок.")
	TEST_ASSERT(length(click.overlays), "Замок светится в темноте.")
	TEST_ASSERT(click.mouse_opacity == MOUSE_OPACITY_TRANSPARENT, "Замок не мешает кликам.")
	var/obj/effect/temp_visual/heretic_vfx/burst/sparks = find_vfx_burst(door_turf, /particles/heretic_ascension/lock/click, before)
	TEST_ASSERT_NOTNULL(sparks, "Щелчок выбивает золотые искры.")
	var/obj/machinery/door/airlock/second = allocate(/obj/machinery/door/airlock, lock_keeper_turf(0, 1))
	TEST_ASSERT(knowledge.bolt_door(second, user), "Хватка на вреде запирает шлюз, как раньше.")
	var/obj/effect/temp_visual/heretic_lock_click/grasp_click = locate() in get_turf(second)
	TEST_ASSERT_NOTNULL(grasp_click, "Запирание хваткой тоже щёлкает замком.")
	TEST_ASSERT(wait_for_qdeleted(click) && wait_for_qdeleted(grasp_click), "Замки гаснут.")
	TEST_ASSERT(wait_for_qdeleted(sparks, 3 SECONDS), "Искры догорают.")
	knowledge.release_grasp_bolt(second)
	keeper.release_bolt(door)

/// Дом без стен: над героем проворачивается ключ, по готовности печати поднимаются, идёт золотая волна; сорванный обряд гасит ключ без печатей.
/datum/unit_test/heretic_lock_house_visuals/Run()
	var/list/fixture = ascend_lock_fixture()
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_lock/knowledge = fixture["knowledge"]
	var/datum/eldritch_knowledge/final_eldritch/lock_final/finale = fixture["finale"]
	var/obj/effect/proc_holder/spell/self/heretic_lock/house/spell = locate() in finale.ascension_spell_instances
	user.forceMove(lock_keeper_turf(2, 2))
	var/turf/center = get_turf(user)
	var/list/before = list_vfx_bursts(center)
	INVOKE_ASYNC(spell, TYPE_PROC_REF(/obj/effect/proc_holder/spell, cast), list(user), user)
	var/obj/effect/temp_visual/heretic_lock_house_key/key = locate() in center
	TEST_ASSERT_NOTNULL(key, "Над героем появляется ключ Дома.")
	TEST_ASSERT(key.pixel_y > 0, "Ключ висит над головой.")
	TEST_ASSERT(length(key.overlays), "Ключ светится в темноте.")
	TEST_ASSERT(!key.released, "Пока идёт подготовка, ключ проворачивается.")
	TEST_ASSERT(wait_for_var(knowledge, "court_busy", FALSE, 4 SECONDS), "Дом поднимается.")
	TEST_ASSERT_EQUAL(length(knowledge.seals), 16, "Печатей шестнадцать, как раньше.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, knowledge.combat_resource_max, "Ключи восполнены, как раньше.")
	TEST_ASSERT(key.released, "Ключ доворачивается и уходит в героя.")
	var/obj/effect/temp_visual/heretic_vfx/shockwave/wave = locate() in center
	TEST_ASSERT_NOTNULL(wave, "От героя идёт золотая волна.")
	var/obj/effect/temp_visual/heretic_vfx/burst/sparks = find_vfx_burst(center, /particles/heretic_ascension/lock, before)
	TEST_ASSERT_NOTNULL(sparks, "Ключи и искры разлетаются.")
	TEST_ASSERT(wait_for_qdeleted(key) && wait_for_qdeleted(wave), "Ключ и волна гаснут.")
	knowledge.clear_lock_effects()
	spell.charge_counter = spell.charge_max
	INVOKE_ASYNC(spell, TYPE_PROC_REF(/obj/effect/proc_holder/spell, cast), list(user), user)
	var/obj/effect/temp_visual/heretic_lock_house_key/doomed = locate() in center
	TEST_ASSERT_NOTNULL(doomed, "Новый обряд снова поднимает ключ.")
	user.forceMove(lock_keeper_turf(1, 2))
	TEST_ASSERT(wait_for_var(doomed, "released", TRUE, 4 SECONDS), "Сорванный обряд гасит ключ.")
	TEST_ASSERT_EQUAL(length(knowledge.seals), 0, "Сорванный обряд не ставит печатей.")
	TEST_ASSERT(wait_for_qdeleted(doomed), "Погасший ключ исчезает.")

/datum/unit_test/heretic_lock_visual_types_create_and_destroy/Run()
	for(var/thing_type in list(/obj/effect/temp_visual/heretic_lock_portal, /obj/effect/abstract/heretic_lock_portal_ring, /obj/effect/temp_visual/heretic_lock_click, /obj/effect/temp_visual/heretic_lock_house_key))
		var/atom/movable/thing = new thing_type(run_loc_floor_bottom_left)
		qdel(thing)
		TEST_ASSERT(QDELETED(thing), "[thing_type] удаляется без ошибок.")

/// Полупрозрачный герой собирается у выхода бледнее.
/datum/unit_test/heretic_lock_passage_ghost/Run()
	var/datum/eldritch_knowledge/base_lock/lock = allocate(/datum/eldritch_knowledge/base_lock)
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, origin)
	var/turf/solid_landing = locate(origin.x + 2, origin.y, origin.z)
	var/turf/pale_landing = locate(origin.x + 4, origin.y, origin.z)
	lock.keeper_passage_fx(user, origin, solid_landing)
	var/obj/effect/temp_visual/heretic_vfx/ghost/solid = locate() in solid_landing
	TEST_ASSERT_NOTNULL(solid, "У выхода герой собирается из золота.")
	user.alpha = 100
	lock.keeper_passage_fx(user, origin, pale_landing)
	var/obj/effect/temp_visual/heretic_vfx/ghost/pale = locate() in pale_landing
	TEST_ASSERT(solid.peak_alpha > pale?.peak_alpha, "Полупрозрачный герой собирается бледнее: [solid.peak_alpha] и [pale?.peak_alpha].")
	TEST_ASSERT_EQUAL(pale?.peak_alpha, round(solid.peak_alpha * 100 / 255), "Призрак бледнеет в той же доле, что и герой.")
	TEST_ASSERT(wait_for_qdeleted(solid) && wait_for_qdeleted(pale), "Призраки гаснут.")

/area/unit_test_lock_deck
	name = "Lock Deck Test Room"
	requires_power = FALSE

/area/unit_test_lock_deck/second

/area/unit_test_lock_deck/third

/area/unit_test_lock_deck/fourth

/area/unit_test_lock_deck/fifth

/// Хватка в «Помощи» по шлюзу помечает его порогом: заряд тратится только на шлюзе и после задержки щелчка, дело на станции, улика, до четырёх с вытеснением; вне станции дело не двигается и паузы нет; Открытая ладонь в «Обезоружить» по-прежнему отпирает; нулевой жезл в любом намерении и снос шлюза снимают пометку, смерть и смена тела - нет, удаление знания - да.
/datum/unit_test/heretic_lock_door_craft/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_LOCK)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/turf/origin = get_turf(user)
	var/datum/heretic_test_station_level/station = new(origin.z)
	allocated += station
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, locate(origin.x + 2, origin.y + 2, origin.z))
	var/obj/machinery/door/airlock/door = allocate(/obj/machinery/door/airlock, get_step(origin, EAST))
	var/obj/item/melee/touch_attack/mansus_fist/fist = allocate(/obj/item/melee/touch_attack/mansus_fist)
	var/charges_before = fist.charges
	user.a_intent = INTENT_HELP
	fist.melee_attack_chain(user, get_step(origin, NORTH), attackchain_flags = ATTACK_IGNORE_CLICKDELAY)
	TEST_ASSERT(!QDELETED(fist) && fist.charges == charges_before, "Хватка по полу не тратит заряд.")
	user.next_action = world.time + 1 SECONDS
	fist.melee_attack_chain(user, door)
	TEST_ASSERT(!QDELETED(fist) && fist.charges == charges_before && !heretic_craft_on(door, "lock_threshold"), "Задержка щелчка не пускает Хватку к шлюзу.")
	user.next_action = 0
	fist.melee_attack_chain(user, door)
	TEST_ASSERT(QDELETED(fist) || fist.charges < charges_before, "Хватка по шлюзу в «Помощи» тратит заряд.")
	TEST_ASSERT_NOTNULL(heretic_craft_on(door, "lock_threshold"), "Шлюз стал порогом Замка.")
	TEST_ASSERT(door.density, "Пометка не открывает шлюз.")
	TEST_ASSERT_EQUAL(length(knowledge.marked_doors), 1, "Порог попал в список.")
	TEST_ASSERT_EQUAL(heretic.deed.progress, 1, "Порог на станции продвигает дело.")
	TEST_ASSERT(findtext(jointext(door.examine(crew), " "), "щёлкает сам по себе"), "Экипаж замечает улику при осмотре.")
	TEST_ASSERT(findtext(jointext(door.examine(user), " "), "Ваше ремесло"), "Владелец узнаёт свой порог.")
	var/list/resource = knowledge.get_combat_resource_data()
	TEST_ASSERT(findtext(resource["state"], "Порогов: 1 из [HERETIC_LOCK_DOOR_LIMIT]."), "Состояние запаса называет пороги: [resource["state"]]")
	COOLDOWN_RESET(heretic.deed, progress_cooldown)
	TEST_ASSERT(!knowledge.on_mansus_grasp(door, user, TRUE), "Свой порог второй раз не помечается.")
	TEST_ASSERT(findtext(knowledge.grasp_failure_reason, "уже ваш порог"), "Отказ называет порог: [knowledge.grasp_failure_reason]")
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_grasp)
	var/obj/machinery/door/airlock/bolted = allocate(/obj/machinery/door/airlock, get_step(origin, WEST))
	bolted.locked = TRUE
	fist = allocate(/obj/item/melee/touch_attack/mansus_fist)
	fist.melee_attack_chain(user, bolted)
	TEST_ASSERT(bolted.locked && bolted.density, "В «Помощи» Открытая ладонь шлюз не отпирает.")
	TEST_ASSERT_NOTNULL(heretic_craft_on(bolted, "lock_threshold"), "В «Помощи» Хватка помечает и запертый шлюз.")
	knowledge.unmark_door(bolted)
	fist = allocate(/obj/item/melee/touch_attack/mansus_fist)
	user.a_intent = INTENT_DISARM
	fist.melee_attack_chain(user, bolted)
	TEST_ASSERT(!bolted.locked && !bolted.density, "В «Обезоружить» Открытая ладонь отпирает шлюз настоящим щелчком.")
	TEST_ASSERT_NULL(heretic_craft_on(bolted, "lock_threshold"), "Отпирание шлюз не помечает.")
	user.a_intent = INTENT_HELP
	var/list/rooms = list(/area/unit_test_lock_deck, /area/unit_test_lock_deck/second, /area/unit_test_lock_deck/third, /area/unit_test_lock_deck/fourth)
	var/list/obj/machinery/door/airlock/doors = list()
	for(var/index in 1 to length(rooms))
		var/turf/spot = locate(origin.x + index - 1, origin.y + 3, origin.z)
		heretic_test_area(spot, rooms[index])
		doors += allocate(/obj/machinery/door/airlock, spot)
	COOLDOWN_START(heretic.deed, progress_cooldown, HERETIC_DEED_COOLDOWN)
	TEST_ASSERT(!knowledge.mark_door(user, doors[1]), "Во время паузы дела шлюз в новом отделе ждёт.")
	TEST_ASSERT(findtext(knowledge.grasp_failure_reason, "Слишком быстро"), "Отказ называет паузу дела: [knowledge.grasp_failure_reason]")
	for(var/obj/machinery/door/airlock/next_door as anything in doors)
		COOLDOWN_RESET(heretic.deed, progress_cooldown)
		TEST_ASSERT(knowledge.mark_door(user, next_door), "Шлюз в новом отделе помечается.")
	TEST_ASSERT_NULL(heretic_craft_on(door, "lock_threshold"), "Пятый порог вытесняет самый старый.")
	TEST_ASSERT(!QDELETED(door), "Вытесненный порог остаётся обычным шлюзом.")
	TEST_ASSERT_EQUAL(length(knowledge.marked_doors), HERETIC_LOCK_DOOR_LIMIT, "Держатся четыре порога.")
	TEST_ASSERT_EQUAL(length(heretic.deed.counted_keys), 5, "Каждый отдел засчитан один раз.")
	allocated -= station
	qdel(station)
	var/turf/away_spot = locate(origin.x + 4, origin.y + 4, origin.z)
	heretic_test_area(away_spot, /area/unit_test_lock_deck/fifth)
	var/obj/machinery/door/airlock/away = allocate(/obj/machinery/door/airlock, away_spot)
	COOLDOWN_START(heretic.deed, progress_cooldown, HERETIC_DEED_COOLDOWN)
	TEST_ASSERT(knowledge.mark_door(user, away), "Вне станции шлюз помечается и во время паузы дела.")
	TEST_ASSERT_EQUAL(length(heretic.deed.counted_keys), 5, "Порог вне станции дело не двигает.")
	var/obj/machinery/door/airlock/rodded = knowledge.marked_doors[1]
	var/integrity = rodded.obj_integrity
	var/obj/item/nullrod/rod = allocate(/obj/item/nullrod)
	crew.put_in_hands(rod)
	crew.a_intent = INTENT_HELP
	rod.melee_attack_chain(crew, rodded)
	TEST_ASSERT_NULL(heretic_craft_on(rodded, "lock_threshold"), "Нулевой жезл снимает пометку и не во вреде.")
	TEST_ASSERT(!(rodded in knowledge.marked_doors), "Снятый порог уходит из списка.")
	TEST_ASSERT(rodded.density && rodded.obj_integrity == integrity, "Жезл не открывает и не бьёт шлюз.")
	var/obj/machinery/door/airlock/broken = knowledge.marked_doors[1]
	qdel(broken)
	TEST_ASSERT(!(broken in knowledge.marked_doors), "Снесённый шлюз уходит из порогов.")
	var/obj/machinery/door/airlock/kept = knowledge.marked_doors[1]
	knowledge.on_death(user)
	knowledge.on_body_lose(user)
	TEST_ASSERT(heretic_craft_on(kept, "lock_threshold") && (kept in knowledge.marked_doors), "Смерть и смена тела пороги не снимают.")
	qdel(knowledge)
	TEST_ASSERT_NULL(heretic_craft_on(kept, "lock_threshold"), "Удаление знания снимает пороги.")
	TEST_ASSERT(!QDELETED(kept), "Шлюз после снятия порога остаётся.")

/datum/unit_test/proc/allocate_lock_door_passage()
	var/turf/origin = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_heretic(origin)
	heretic.selected_path = PATH_LOCK
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_key)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/lock_key/recipe = heretic.get_knowledge(/datum/eldritch_knowledge/lock_key)
	recipe.on_finished_recipe(user, list(), origin)
	var/obj/item/heretic_path_relic/lock_key/key = recipe.new_path_relic_ref.resolve()
	allocated += key
	user.put_in_hands(key)
	var/obj/machinery/door/airlock/entry = allocate(/obj/machinery/door/airlock, get_step(origin, EAST))
	var/obj/machinery/door/airlock/exit = allocate(/obj/machinery/door/airlock, locate(origin.x + 4, origin.y + 3, origin.z))
	knowledge.mark_door(user, entry)
	knowledge.mark_door(user, exit)
	return list("heretic" = heretic, "knowledge" = knowledge, "key" = key, "entry" = entry, "exit" = exit, "origin" = origin)

/// Ключ в намерении вреда по своему порогу за секунду на месте и 1 ключ выводит в проём другого порога без двухшаговой настройки; перезарядка 15 секунд.
/datum/unit_test/heretic_lock_door_passage/Run()
	var/list/fixture = allocate_lock_door_passage()
	var/datum/antagonist/heretic/heretic = fixture["heretic"]
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = fixture["knowledge"]
	var/obj/item/heretic_path_relic/lock_key/key = fixture["key"]
	var/obj/machinery/door/airlock/entry = fixture["entry"]
	var/obj/machinery/door/airlock/exit = fixture["exit"]
	TEST_ASSERT_EQUAL(length(knowledge.marked_doors), 2, "Два шлюза помечены порогами.")
	var/keys_before = knowledge.combat_resource
	user.a_intent = INTENT_HARM
	var/started = world.time
	INVOKE_ASYNC(key, TYPE_PROC_REF(/obj/item, melee_attack_chain), user, entry, null, ATTACK_IGNORE_CLICKDELAY)
	TEST_ASSERT_EQUAL(get_turf(user), fixture["origin"], "Во время поворота ключа еретик на месте.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_lock_portal) in get_turf(exit), "У выходного порога вспыхивает скважина.")
	var/list/budget = new_wait_budget(3 SECONDS, "переход ключом между порогами")
	while(get_turf(user) != get_turf(exit))
		if(!wait_budget_tick(budget))
			break
	TEST_ASSERT_EQUAL(get_turf(user), get_turf(exit), "Ключ выводит в проём другого порога.")
	TEST_ASSERT(world.time - started >= HERETIC_LOCK_DOOR_PASSAGE_TIME - 1, "Поворот ключа длится секунду: [world.time - started] дс.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, keys_before - 1, "Переход стоит 1 ключ.")
	TEST_ASSERT(entry.density && exit.density, "Переход не открывает шлюзы.")
	user.forceMove(fixture["origin"])
	TEST_ASSERT(!key.door_passage(user, entry, exit), "Сразу после перехода ключ восстанавливается.")
	TEST_ASSERT(findtext(key.passage_failure, "осталось [HERETIC_LOCK_THRESHOLD_COOLDOWN / (1 SECONDS)] с"), "Перезарядка перехода 15 секунд: [key.passage_failure]")
	COOLDOWN_RESET(key, passage_cooldown)
	key.door_passage_time = 0
	TEST_ASSERT(key.door_passage(user, entry, exit), "После перезарядки переход снова открыт.")
	TEST_ASSERT_EQUAL(get_turf(user), get_turf(exit), "Прямой вызов тоже выводит к выбранному порогу.")

/// Агрессивный захват выбивает ключ из рук и глушит путь Замка, но кнопка знания Ключницы за секунду на месте уводит к другому порогу, рвёт хватку и уносит ключ с пола; ключ из кармана и рюкзака тоже годится, ключ в стороне - нет.
/datum/unit_test/heretic_lock_door_passage_grabbed/Run()
	var/list/fixture = allocate_lock_door_passage()
	var/datum/antagonist/heretic/heretic = fixture["heretic"]
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = fixture["knowledge"]
	var/obj/item/heretic_path_relic/lock_key/key = fixture["key"]
	var/obj/machinery/door/airlock/entry = fixture["entry"]
	var/obj/machinery/door/airlock/exit = fixture["exit"]
	var/turf/origin = fixture["origin"]
	var/mob/living/carbon/human/grabber = allocate(/mob/living/carbon/human, get_step(origin, NORTH))
	grip(grabber, user, origin)
	TEST_ASSERT(grabber.pulling == user && grabber.grab_state == GRAB_AGGRESSIVE, "Напарник держит еретика агрессивным захватом.")
	TEST_ASSERT(!user.is_holding(key) && key.loc == origin, "Агрессивный захват выбивает ключ на пол: [key.loc].")
	TEST_ASSERT(!knowledge.valid_user(user), "Остальной путь в хватке закрыт.")
	var/datum/action/heretic_lock_passage/button = locate() in user.actions
	TEST_ASSERT_NOTNULL(button, "Кнопку перехода даёт знание Ключницы, а не ключ в руке.")
	TEST_ASSERT(button.IsAvailable(TRUE), "Кнопка перехода доступна в хватке.")
	var/keys_before = knowledge.combat_resource
	var/started = world.time
	button.Trigger()
	TEST_ASSERT_EQUAL(get_turf(user), origin, "Во время поворота ключа еретик на месте.")
	var/list/budget = new_wait_budget(3 SECONDS, "переход из хватки с ключом на полу")
	while(get_turf(user) != get_turf(exit))
		if(!wait_budget_tick(budget))
			break
	TEST_ASSERT_EQUAL(get_turf(user), get_turf(exit), "Кнопка выводит из хватки в проём другого порога: [key.passage_failure]")
	TEST_ASSERT(world.time - started >= HERETIC_LOCK_DOOR_PASSAGE_TIME - 1, "Поворот ключа длится секунду: [world.time - started] дс.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, keys_before - 1, "Переход стоит 1 ключ.")
	TEST_ASSERT_NULL(user.pulledby, "Переход рвёт хватку.")
	TEST_ASSERT_EQUAL(get_turf(key), get_turf(exit), "Ключ с пола уходит вместе с еретиком.")
	if(key.loc == user)
		user.temporarilyRemoveItemFromInventory(key, TRUE)
	user.forceMove(origin)
	COOLDOWN_RESET(key, passage_cooldown)
	var/obj/item/clothing/under/color/grey/uniform = allocate(/obj/item/clothing/under/color/grey)
	TEST_ASSERT(user.equip_to_slot_if_possible(uniform, ITEM_SLOT_ICLOTHING), "Надета форма с карманами.")
	TEST_ASSERT(user.equip_to_slot_if_possible(key, ITEM_SLOT_LPOCKET), "Ключ убран в карман.")
	grip(grabber, user, origin)
	TEST_ASSERT(grabber.grab_state == GRAB_AGGRESSIVE && key.loc == user, "Ключ в кармане хватка не выбивает.")
	button.Trigger()
	budget = new_wait_budget(3 SECONDS, "переход из хватки с ключом в кармане")
	while(get_turf(user) != get_turf(exit))
		if(!wait_budget_tick(budget))
			break
	TEST_ASSERT_EQUAL(get_turf(user), get_turf(exit), "Ключ в кармане тоже ведёт из хватки: [key.passage_failure]")
	TEST_ASSERT_EQUAL(key.loc, user, "Ключ остаётся при еретике.")
	user.forceMove(origin)
	COOLDOWN_RESET(key, passage_cooldown)
	knowledge.combat_resource = knowledge.combat_resource_max
	grip(grabber, user, origin)
	INVOKE_ASYNC(key, TYPE_PROC_REF(/obj/item/heretic_path_relic/lock_key, door_passage), user, entry, exit, TRUE)
	user.forceMove(get_step(origin, SOUTH))
	budget = new_wait_budget(3 SECONDS, "сорванный переход из хватки")
	while(key.busy)
		if(!wait_budget_tick(budget))
			break
	TEST_ASSERT(findtext(key.passage_failure, "прерван"), "Сдвиг с места срывает переход из хватки: [key.passage_failure]")
	TEST_ASSERT(get_turf(user) != get_turf(exit), "Сорванный переход не переносит.")
	user.forceMove(origin)
	user.transferItemToLoc(key, get_step(origin, SOUTH), TRUE)
	TEST_ASSERT(!key.door_passage(user, entry, exit, TRUE), "Ключ в стороне от еретика не ведёт.")
	TEST_ASSERT(findtext(key.passage_failure, "при вас"), "Отказ говорит, где должен быть ключ: [key.passage_failure]")
	var/obj/item/storage/backpack/bag = allocate(/obj/item/storage/backpack)
	TEST_ASSERT(user.equip_to_slot_if_possible(bag, ITEM_SLOT_BACK), "Рюкзак надет.")
	TEST_ASSERT(SEND_SIGNAL(bag, COMSIG_TRY_STORAGE_INSERT, key, null, TRUE, TRUE), "Ключ убран в рюкзак.")
	COOLDOWN_RESET(key, passage_cooldown)
	knowledge.combat_resource = knowledge.combat_resource_max
	grip(grabber, user, origin)
	TEST_ASSERT(grabber.grab_state == GRAB_AGGRESSIVE && key.loc == bag, "Ключ в рюкзаке хватка не выбивает.")
	button.Trigger()
	budget = new_wait_budget(3 SECONDS, "переход из хватки с ключом в рюкзаке")
	while(get_turf(user) != get_turf(exit))
		if(!wait_budget_tick(budget))
			break
	TEST_ASSERT_EQUAL(get_turf(user), get_turf(exit), "Ключ в рюкзаке тоже ведёт из хватки: [key.passage_failure]")
	TEST_ASSERT_EQUAL(key.loc, bag, "Ключ из рюкзака не перекладывается в руку.")
	var/datum/eldritch_knowledge/lock_key/recipe = heretic.get_knowledge(/datum/eldritch_knowledge/lock_key)
	recipe.on_body_lose(user)
	TEST_ASSERT(!(button in user.actions), "С телом уходит и кнопка.")
	recipe.on_body_gain(user)
	TEST_ASSERT(button in user.actions, "Новое тело получает ту же кнопку.")
	var/datum/heretic_path/path = GLOB.heretic_paths[PATH_LOCK]
	TEST_ASSERT(findtext(path.escape_summary, "хватк"), "Модель пути говорит, что переход работает из хватки.")
	TEST_ASSERT(findtext(path.weaknesses, "хватке"), "Слабые стороны называют хватку.")

/// Настоящий захват через тягу и grippedby: так он роняет вещи из рук, как в игре.
/datum/unit_test/heretic_lock_door_passage_grabbed/proc/grip(mob/living/carbon/human/grabber, mob/living/carbon/human/user, turf/origin)
	grabber.stop_pulling()
	grabber.forceMove(get_step(origin, NORTH))
	grabber.start_pulling(user)
	user.grippedby(grabber)

/// Наручники, щит разума, пустой запас, чужой или далёкий вход, порог на другом уровне или дальше 30 клеток, заваренный, запертый на болты или занятый выход, шаг во время поворота и запрет телепортации на входе или выходе срывают переход без траты ключа; отказы до поворота приходят сразу.
/datum/unit_test/heretic_lock_door_passage_refusals/Run()
	var/list/fixture = allocate_lock_door_passage()
	var/datum/antagonist/heretic/heretic = fixture["heretic"]
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = fixture["knowledge"]
	var/obj/item/heretic_path_relic/lock_key/key = fixture["key"]
	var/obj/machinery/door/airlock/entry = fixture["entry"]
	var/obj/machinery/door/airlock/exit = fixture["exit"]
	var/turf/origin = fixture["origin"]
	var/turf/exit_place = get_turf(exit)
	var/keys_before = knowledge.combat_resource
	var/refused_at = world.time
	user.handcuffed = allocate(/obj/item/restraints/handcuffs, user)
	user.update_handcuffed()
	TEST_ASSERT(!key.door_passage(user, entry, exit), "В наручниках переход закрыт.")
	TEST_ASSERT(findtext(key.passage_failure, "наручниках"), "Отказ называет наручники: [key.passage_failure]")
	user.uncuff()
	user.put_in_hands(key)
	ADD_TRAIT(user, TRAIT_MINDSHIELD, "heretic_lock_test")
	TEST_ASSERT(!key.door_passage(user, entry, exit), "Под щитом разума переход закрыт.")
	TEST_ASSERT(findtext(key.passage_failure, "Щит разума"), "Отказ называет щит разума: [key.passage_failure]")
	REMOVE_TRAIT(user, TRAIT_MINDSHIELD, "heretic_lock_test")
	ADD_TRAIT(user, TRAIT_NO_TELEPORT, "heretic_lock_test")
	TEST_ASSERT(!key.door_passage(user, entry, exit), "Запрет телепортации на владельце закрывает переход.")
	REMOVE_TRAIT(user, TRAIT_NO_TELEPORT, "heretic_lock_test")
	heretic.selected_path = PATH_TIDE
	TEST_ASSERT(!key.door_passage(user, entry, exit), "Другой путь закрывает переход.")
	heretic.selected_path = PATH_LOCK
	heretic.role_removed = TRUE
	TEST_ASSERT(!key.door_passage(user, entry, exit), "Снятая роль закрывает переход.")
	heretic.role_removed = FALSE
	user.dropItemToGround(key)
	TEST_ASSERT(!key.door_passage(user, entry, exit), "Ключ на полу не ведёт.")
	var/datum/antagonist/heretic/other = allocate_heretic(locate(origin.x + 2, origin.y + 2, origin.z))
	other.selected_path = PATH_LOCK
	other.owner.current.put_in_hands(key)
	TEST_ASSERT(!key.door_passage(other.owner.current, entry, exit), "Чужой разум ключом не пользуется.")
	other.owner.current.dropItemToGround(key)
	user.put_in_hands(key)
	knowledge.combat_resource = 0
	TEST_ASSERT(!key.door_passage(user, entry, exit), "Без ключей в запасе переход закрыт.")
	TEST_ASSERT(findtext(key.passage_failure, "нет ключей"), "Отказ называет запас: [key.passage_failure]")
	knowledge.combat_resource = keys_before
	var/obj/machinery/door/airlock/plain = allocate(/obj/machinery/door/airlock, get_step(origin, NORTH))
	TEST_ASSERT(!key.door_passage(user, plain, exit), "Непомеченный шлюз не вход.")
	TEST_ASSERT(findtext(key.passage_failure, "помеченного шлюза"), "Отказ называет вход: [key.passage_failure]")
	TEST_ASSERT(!key.door_passage(user, entry, plain), "Непомеченный шлюз не выход.")
	user.forceMove(locate(origin.x, origin.y + 2, origin.z))
	TEST_ASSERT(!key.door_passage(user, entry, exit), "Издалека переход не начинается.")
	TEST_ASSERT(findtext(key.passage_failure, "вплотную"), "Отказ называет расстояние: [key.passage_failure]")
	user.forceMove(origin)
	var/turf/elsewhere = locate(exit_place.x, exit_place.y, exit_place.z > 1 ? exit_place.z - 1 : exit_place.z + 1)
	exit.forceMove(elsewhere)
	TEST_ASSERT(!(exit in knowledge.door_exits(user, entry)), "Порог на другом уровне не предлагается.")
	TEST_ASSERT(!key.door_passage(user, entry, exit), "На другой уровень переход не ведёт.")
	TEST_ASSERT(findtext(key.passage_failure, "другом уровне"), "Отказ называет уровень: [key.passage_failure]")
	exit.forceMove(exit_place)
	var/far_x = origin.x > HERETIC_LOCK_DOOR_PASSAGE_RANGE + 1 ? origin.x - HERETIC_LOCK_DOOR_PASSAGE_RANGE - 1 : origin.x + HERETIC_LOCK_DOOR_PASSAGE_RANGE + 1
	var/turf/far_place = locate(far_x, origin.y, origin.z)
	exit.forceMove(far_place)
	TEST_ASSERT(!(exit in knowledge.door_exits(user, entry)), "Порог дальше 30 клеток не предлагается.")
	TEST_ASSERT(!key.door_passage(user, entry, exit), "Дальше 30 клеток переход не ведёт.")
	TEST_ASSERT(findtext(key.passage_failure, "дальше [HERETIC_LOCK_DOOR_PASSAGE_RANGE] клеток"), "Отказ называет дальность: [key.passage_failure]")
	exit.forceMove(exit_place)
	exit.bolt()
	TEST_ASSERT(!(exit in knowledge.door_exits(user, entry)), "Порог на болтах не предлагается.")
	TEST_ASSERT(!key.door_passage(user, entry, exit), "Выход на болтах не пускает.")
	TEST_ASSERT(findtext(key.passage_failure, "на болты"), "Отказ называет болты: [key.passage_failure]")
	exit.unbolt()
	exit.welded = TRUE
	TEST_ASSERT(!key.door_passage(user, entry, exit), "Заваренный выход не пускает.")
	TEST_ASSERT(findtext(key.passage_failure, "заварен"), "Отказ называет сварку: [key.passage_failure]")
	exit.welded = FALSE
	var/mob/living/carbon/human/guard = allocate(/mob/living/carbon/human, exit_place)
	TEST_ASSERT(!key.door_passage(user, entry, exit), "Занятый проём не пускает.")
	TEST_ASSERT(findtext(key.passage_failure, "выйти некуда"), "Отказ называет проём: [key.passage_failure]")
	qdel(guard)
	TEST_ASSERT_EQUAL(world.time, refused_at, "Отказы приходят сразу, без поворота ключа.")
	INVOKE_ASYNC(key, TYPE_PROC_REF(/obj/item/heretic_path_relic/lock_key, door_passage), user, entry, exit)
	user.forceMove(get_step(entry, NORTH))
	var/list/budget = new_wait_budget(3 SECONDS, "сорванный переход ключом")
	while(key.busy)
		if(!wait_budget_tick(budget))
			break
	TEST_ASSERT(findtext(key.passage_failure, "прерван"), "Шаг во время поворота срывает переход: [key.passage_failure]")
	TEST_ASSERT(get_turf(user) != exit_place, "Сорванный переход не переносит.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, keys_before, "Отказы и срыв не тратят ключ.")
	refused_at = world.time
	heretic_test_area(get_turf(user), /area/unit_test_sand_noteleport)
	TEST_ASSERT(!key.door_passage(user, entry, exit), "Из зоны без телепортации переход не ведёт.")
	TEST_ASSERT(findtext(key.passage_failure, "телепорт"), "Отказ называет зону входа: [key.passage_failure]")
	user.forceMove(origin)
	heretic_test_area(exit_place, /area/unit_test_sand_noteleport)
	TEST_ASSERT(!key.door_passage(user, entry, exit), "В зону без телепортации переход не ведёт.")
	TEST_ASSERT(findtext(key.passage_failure, "телепорт"), "Отказ называет зону выхода: [key.passage_failure]")
	TEST_ASSERT_EQUAL(world.time, refused_at, "Отказы зон приходят до поворота ключа.")
	TEST_ASSERT_EQUAL(get_turf(user), origin, "Отказанный переход не переносит.")

/datum/unit_test/heretic_lock_shackles/proc/await_shackles(mob/living/victim)
	var/list/budget = new_wait_budget(3 SECONDS, "призрачный замок на [victim]")
	while(!victim.has_status_effect(/datum/status_effect/heretic_lock_shackles))
		if(!wait_budget_tick(budget))
			break
	return victim.has_status_effect(/datum/status_effect/heretic_lock_shackles)

/// Замок на руках: стоящая, лёгшая сама, спящая, далёкая, скрытая непрозрачной преградой и защищённая от магии цель отказывают, чужая печать и соседство с двором не в счёт; цель в своей печати или в середине своего двора годится; через полсекунды на руках 12 секунд призрачные наручники, цель готова к обряду, вырваться можно за 8 секунд; по сроку наручники исчезают, после - минута невосприимчивости и 15 секунд общей передышки; ушедшая из-под замка цель свободна, а перезарядка возвращается.
/datum/unit_test/heretic_lock_shackles/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_LOCK
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_hinges)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/lock_shackles)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/spell/lock_shackles/shackles_knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/lock_shackles)
	var/obj/effect/proc_holder/spell/pointed/heretic_lock/shackles/spell = shackles_knowledge.granted_spell
	TEST_ASSERT(istype(spell), "Знание выдаёт Замок на руках.")
	TEST_ASSERT_EQUAL(spell.charge_max, 40 SECONDS, "Перезарядка Замка на руках 40 секунд.")
	var/turf/origin = get_turf(user)
	var/turf/victim_spot = locate(origin.x + 2, origin.y + 1, origin.z)
	var/mob/living/carbon/human/victim = allocate_hunt_victim(heretic, victim_spot)
	TEST_ASSERT(!knowledge.shackle(user, victim), "Стоящая цель без печати не сковывается.")
	TEST_ASSERT(findtext(knowledge.lock_failure, "сбитой с ног"), "Отказ называет условие: [knowledge.lock_failure]")
	victim.set_resting(TRUE, TRUE)
	TEST_ASSERT(findtext(knowledge.shackles_block_reason(user, victim), "сбитой с ног"), "Лёгшая сама цель не годится.")
	victim.set_resting(FALSE, TRUE)
	victim.SetSleeping(10 SECONDS)
	TEST_ASSERT(findtext(knowledge.shackles_block_reason(user, victim), "сбитой с ног"), "Спящая цель не считается сбитой.")
	victim.voluntary_sleep_until = world.time + 10 SECONDS
	TEST_ASSERT(findtext(knowledge.shackles_block_reason(user, victim), "сбитой с ног"), "Уснувшая сама цель тоже не годится.")
	victim.voluntary_sleep_until = 0
	victim.SetSleeping(0)
	var/datum/antagonist/heretic/stranger = allocate_heretic(locate(origin.x, origin.y + 4, origin.z))
	stranger.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/base_lock/foreign = stranger.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/obj/structure/heretic_lock_seal/foreign_seal = allocate(/obj/structure/heretic_lock_seal, victim_spot, foreign)
	foreign.seals += foreign_seal
	TEST_ASSERT(findtext(knowledge.shackles_block_reason(user, victim), "сбитой с ног"), "Чужая печать под целью не годится.")
	qdel(foreign_seal)
	var/list/positions = knowledge.court_turfs(victim_spot, user)
	TEST_ASSERT(knowledge.raise_court(user, positions, center = victim_spot), "Двор поднимается вокруг цели.")
	TEST_ASSERT_NULL(knowledge.shackles_block_reason(user, victim), "Цель в середине своего двора годится.")
	victim.forceMove(locate(origin.x + 2, origin.y + 3, origin.z))
	TEST_ASSERT(findtext(knowledge.shackles_block_reason(user, victim), "сбитой с ног"), "Соседство с печатью двора не в счёт.")
	QDEL_LIST(knowledge.seals)
	victim.forceMove(locate(origin.x + 4, origin.y + 1, origin.z))
	victim.DefaultCombatKnockdown(5 SECONDS, override_stamdmg = 0)
	TEST_ASSERT(findtext(knowledge.shackles_block_reason(user, victim), "[HERETIC_LOCK_SHACKLES_RANGE] клеток"), "Цель в четырёх клетках не берётся.")
	victim.forceMove(victim_spot)
	var/obj/structure/curtain = allocate(/obj/structure, locate(origin.x + 1, origin.y + 1, origin.z))
	curtain.opacity = TRUE
	TEST_ASSERT(findtext(knowledge.shackles_block_reason(user, victim), "на виду"), "Цель за непрозрачной преградой не берётся.")
	qdel(curtain)
	TEST_ASSERT_NULL(knowledge.shackles_block_reason(user, victim), "Сбитая цель в трёх клетках годится.")
	var/datum/component/anti_magic/protection = victim.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 5)
	TEST_ASSERT(!knowledge.shackle(user, victim), "Антимагия отталкивает замок.")
	TEST_ASSERT(findtext(knowledge.lock_failure, "защищена от магии"), "Отказ называет антимагию: [knowledge.lock_failure]")
	TEST_ASSERT_EQUAL(protection.charges, 5, "Проверка не тратит заряды антимагии.")
	qdel(protection)
	victim.set_resting(FALSE, TRUE)
	knowledge.combat_resource = max(knowledge.combat_resource, 1)
	var/obj/structure/heretic_lock_seal/pin = knowledge.create_seal(victim_spot, user)
	TEST_ASSERT_NOTNULL(pin, "Печать встаёт и под стоящим человеком.")
	allocated += pin
	TEST_ASSERT(!heretic.hunt_target_ready(victim), "До замка стоящая цель к обряду не готова.")
	var/started = world.time
	TEST_ASSERT(knowledge.shackle(user, victim), "Замок смыкается на цели в клетке своей печати.")
	TEST_ASSERT_NULL(victim.handcuffed, "Полсекунды замок только виден.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_lock/snap) in victim_spot, "Замок виден заранее.")
	var/datum/status_effect/heretic_lock_shackles/hold = await_shackles(victim)
	TEST_ASSERT_NOTNULL(hold, "Через полсекунды цель в призрачных наручниках.")
	TEST_ASSERT(world.time - started >= HERETIC_LOCK_SHACKLES_TELEGRAPH - 1, "Замок смыкается через полсекунды: [world.time - started] дс.")
	var/obj/item/restraints/handcuffs/heretic_lock/cuffs = victim.handcuffed
	TEST_ASSERT(istype(cuffs), "На руках призрачные наручники.")
	TEST_ASSERT(victim.restrained(), "Наручники сковывают руки.")
	TEST_ASSERT(heretic.hunt_target_ready(victim), "Скованная цель готова к обряду.")
	var/examined = victim.status_effect_examines()
	TEST_ASSERT(findtext(examined, "[victim.ru_who(TRUE)] не может развести руки") && !findtext(examined, "SUBJECTPRONOUN"), "Осмотр называет замок с местоимением в начале: [examined]")
	var/remaining = hold.duration - world.time
	TEST_ASSERT(remaining <= 12 SECONDS + 1 && remaining > 12 SECONDS - 1 SECONDS, "Наручники держат цель охоты 12 секунд: осталось [remaining] дс.")
	TEST_ASSERT_EQUAL(cuffs.breakouttime, 8 SECONDS, "Вырваться можно за 8 секунд.")
	TEST_ASSERT(findtext(knowledge.shackles_block_reason(user, victim), "уже в наручниках"), "Повторный замок называет наручники.")
	hold.held_since = world.time - HERETIC_LOCK_SHACKLES_DURATION
	hold.duration = world.time
	TEST_ASSERT(wait_for_qdeleted(hold), "Наручники кончаются по сроку.")
	TEST_ASSERT(QDELETED(cuffs) && isnull(victim.handcuffed), "По сроку наручники исчезают с рук.")
	TEST_ASSERT_NULL(locate(/obj/item/restraints/handcuffs) in victim_spot, "Наручники не остаются на полу.")
	var/datum/status_effect/heretic_capture_immunity/immunity = capture_immunity(victim, "lock")
	TEST_ASSERT_NOTNULL(immunity, "После замка цель невосприимчива.")
	TEST_ASSERT(abs(immunity.duration - world.time - HERETIC_CAPTURE_IMMUNITY) < 1, "Невосприимчивость к замку длится минуту.")
	TEST_ASSERT(findtext(heretic_capture_block_reason(user, victim, "glass"), "осталось 15 с"), "15 секунд цель закрыта и для других захватов.")
	spell.charge_counter = 0
	spell.cast(list(victim), user)
	TEST_ASSERT_EQUAL(spell.charge_counter, spell.charge_max, "Отказ замка возвращает перезарядку.")
	TEST_ASSERT(findtext(spell.heretic_failure_reason, "приходит в себя"), "Отказ называет невосприимчивость: [spell.heretic_failure_reason]")
	var/mob/living/carbon/human/runner = allocate(/mob/living/carbon/human, locate(origin.x + 1, origin.y + 2, origin.z))
	runner.DefaultCombatKnockdown(5 SECONDS, override_stamdmg = 0)
	var/deadline = world.time + HERETIC_LOCK_SHACKLES_TELEGRAPH
	spell.charge_counter = 0
	TEST_ASSERT(knowledge.shackle(user, runner, spell), "Замок начинает смыкаться на второй цели.")
	runner.forceMove(locate(origin.x + 1, origin.y + 3, origin.z))
	var/list/budget = new_wait_budget(3 SECONDS, "замок над ушедшей целью")
	while(timer_wheel_time() <= deadline + 1)
		if(!wait_budget_tick(budget))
			break
	TEST_ASSERT(isnull(runner.handcuffed) && isnull(runner.legcuffed), "Ушедшая из-под замка цель свободна.")
	TEST_ASSERT_NULL(runner.has_status_effect(/datum/status_effect/heretic_lock_shackles), "Рассыпавшийся замок не держит ушедшую цель.")
	TEST_ASSERT_EQUAL(spell.charge_counter, spell.charge_max, "Рассыпавшийся после предупреждения замок возвращает перезарядку.")

/// Призрачные наручники снимают кусачки и нулевой жезл без удара, рывок по таймеру наручников даже у цели без разума, снятие рук, 2 секунды растолкать, начало обряда, смерть и смена тела еретика; каждый раз они исчезают, не оставляя предмета, и дают невосприимчивость.
/datum/unit_test/heretic_lock_shackles_release/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_LOCK
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/lock_shackles)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/turf/origin = get_turf(user)
	var/turf/victim_spot = locate(origin.x + 2, origin.y + 2, origin.z)
	var/mob/living/carbon/human/victim = allocate_hunt_victim(heretic, victim_spot)
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, get_step(victim_spot, EAST))
	for(var/tool_type in list(/obj/item/wirecutters, /obj/item/nullrod))
		var/datum/status_effect/heretic_lock_shackles/hold = victim.apply_status_effect(/datum/status_effect/heretic_lock_shackles, knowledge)
		var/obj/item/cuffs = victim.handcuffed
		TEST_ASSERT(hold && istype(cuffs, /obj/item/restraints/handcuffs/heretic_lock), "Цель скована перед [tool_type].")
		var/obj/item/tool = allocate(tool_type)
		crew.put_in_hands(tool)
		tool.melee_attack_chain(crew, victim)
		TEST_ASSERT(QDELETED(hold) && QDELETED(cuffs) && isnull(victim.handcuffed), "[tool_type] снимает призрачные наручники.")
		TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "[tool_type] не бьёт скованного.")
		crew.dropItemToGround(tool)
	TEST_ASSERT_NOTNULL(capture_immunity(victim, "lock"), "Снятые наручники дают невосприимчивость.")
	var/mob/living/carbon/human/mindless = allocate(/mob/living/carbon/human, get_step(victim_spot, NORTH))
	var/datum/status_effect/heretic_lock_shackles/hold = mindless.apply_status_effect(/datum/status_effect/heretic_lock_shackles, knowledge)
	var/obj/item/cuffs = mindless.handcuffed
	TEST_ASSERT(istype(cuffs, /obj/item/restraints/handcuffs/heretic_lock), "На цели без разума наручники.")
	cuffs.breakouttime = 1
	TEST_ASSERT_NULL(mindless.mind, "Вырывается цель без разума.")
	INVOKE_ASYNC(mindless, TYPE_PROC_REF(/mob/living/carbon, resist_restraints))
	TEST_ASSERT(wait_for_qdeleted(hold), "Рывок по таймеру наручников освобождает.")
	TEST_ASSERT(QDELETED(cuffs) && isnull(mindless.handcuffed), "Сброшенные наручники исчезают.")
	TEST_ASSERT_NULL(locate(/obj/item/restraints/handcuffs) in get_turf(mindless), "Сброшенные наручники не остаются на полу.")
	hold = victim.apply_status_effect(/datum/status_effect/heretic_lock_shackles, knowledge)
	cuffs = victim.handcuffed
	victim.uncuff()
	TEST_ASSERT(QDELETED(hold) && QDELETED(cuffs), "Снятые с рук наручники исчезают.")
	TEST_ASSERT_NULL(locate(/obj/item/restraints/handcuffs) in victim_spot, "Снятые наручники не остаются на полу.")
	hold = victim.apply_status_effect(/datum/status_effect/heretic_lock_shackles, knowledge)
	cuffs = victim.handcuffed
	TEST_ASSERT(HAS_TRAIT(victim, TRAIT_HERETIC_CAPTURE_HOLD), "Наручники держат как общий захват.")
	victim.help_shake_act(crew)
	TEST_ASSERT(LAZYFIND(crew.do_afters, victim), "«Помощь» начинает расталкивать скованного.")
	TEST_ASSERT(wait_for_qdeleted(hold, HERETIC_CAPTURE_SHAKE_TIME * 2), "Две секунды растолкать снимают призрачные наручники.")
	TEST_ASSERT(QDELETED(cuffs) && isnull(victim.handcuffed) && !HAS_TRAIT(victim, TRAIT_HERETIC_CAPTURE_HOLD), "Растолканный свободен от наручников и захвата.")
	hold = victim.apply_status_effect(/datum/status_effect/heretic_lock_shackles, knowledge)
	SEND_SIGNAL(victim, COMSIG_LIVING_HERETIC_SACRIFICE_STARTING)
	TEST_ASSERT(QDELETED(hold) && isnull(victim.handcuffed), "Начало обряда снимает призрачные наручники.")
	hold = victim.apply_status_effect(/datum/status_effect/heretic_lock_shackles, knowledge)
	knowledge.on_death(user)
	TEST_ASSERT(QDELETED(hold) && isnull(victim.handcuffed), "Смерть еретика снимает призрачные наручники.")
	hold = victim.apply_status_effect(/datum/status_effect/heretic_lock_shackles, knowledge)
	knowledge.on_body_lose(user)
	TEST_ASSERT(QDELETED(hold) && isnull(victim.handcuffed), "Смена тела еретика снимает призрачные наручники.")
	TEST_ASSERT_EQUAL(length(knowledge.shackles), 0, "Знание не держит снятых наручников.")

/// Тексты Замка называют числа ремесла, захвата и ухода из дефайнов.
/datum/unit_test/heretic_lock_texts/Run()
	var/datum/heretic_path/path = GLOB.heretic_paths[PATH_LOCK]
	TEST_ASSERT(findtext(path.craft_summary, "до [HERETIC_LOCK_DOOR_LIMIT]"), "Модель пути называет предел порогов.")
	TEST_ASSERT(findtext(path.capture_summary, "[HERETIC_LOCK_SHACKLES_DURATION / (1 SECONDS)] секунд"), "Модель пути называет срок наручников.")
	TEST_ASSERT(findtext(path.escape_summary, "1 ключ") && findtext(path.escape_summary, "секунду"), "Модель пути называет цену и время перехода.")
	var/datum/eldritch_knowledge/spell/lock_shackles/shackles = allocate(/datum/eldritch_knowledge/spell/lock_shackles)
	var/shackles_text = jointext(shackles.details, " ")
	for(var/fact in list("[HERETIC_LOCK_SHACKLES_RANGE] клетках", "Полсекунды", "[HERETIC_LOCK_SHACKLES_BREAKOUT / (1 SECONDS)] секунд", "[HERETIC_LOCK_SHACKLES_DURATION / (1 SECONDS)] секунд", "[HERETIC_LOCK_SHACKLES_COOLDOWN / (1 SECONDS)] секунд", "до минуты", "[HERETIC_CAPTURE_SHARED_IMMUNITY / (1 SECONDS)] секунд"))
		TEST_ASSERT(findtext(shackles_text, fact), "Замок на руках называет «[fact]».")
	var/datum/eldritch_knowledge/lock_key/key = allocate(/datum/eldritch_knowledge/lock_key)
	var/key_text = jointext(key.details, " ")
	TEST_ASSERT(findtext(key_text, "перезарядка [HERETIC_LOCK_THRESHOLD_COOLDOWN / (1 SECONDS)] секунд") && findtext(key_text, "Секунда на месте"), "Ключница называет время и перезарядку перехода.")
	var/datum/eldritch_knowledge/base_lock/base = allocate(/datum/eldritch_knowledge/base_lock)
	TEST_ASSERT(findtext(jointext(base.details, " "), "до [HERETIC_LOCK_DOOR_LIMIT] (с Отмычкой [HERETIC_LOCK_PICK_DOOR_LIMIT]), новый вытесняет"), "База называет предел порогов и с Отмычкой.")
	var/obj/item/restraints/handcuffs/heretic_lock/cuffs = allocate(/obj/item/restraints/handcuffs/heretic_lock)
	TEST_ASSERT(findtext(cuffs.desc, "[HERETIC_LOCK_SHACKLES_DURATION / (1 SECONDS)] секунд"), "Описание наручников называет их срок.")
	TEST_ASSERT(findtext(path.strengths, "в наручниках [HERETIC_LOCK_SHACKLES_DURATION / (1 SECONDS)] секунд") && findtext(path.strengths, "в [HERETIC_LOCK_KEEPER_RANGE] клетках"), "Сильные стороны называют срок наручников и дальность Ключника.")
	TEST_ASSERT(findtext(path.weaknesses, "за [HERETIC_LOCK_SHACKLES_BREAKOUT / (1 SECONDS)] секунд"), "Слабые стороны называют время рывка.")
	var/obj/effect/proc_holder/spell/pointed/heretic_lock/shackles/spell = /obj/effect/proc_holder/spell/pointed/heretic_lock/shackles
	var/spell_desc = initial(spell.desc)
	for(var/fact in list("в [HERETIC_LOCK_SHACKLES_RANGE] клетках", "наручники на [HERETIC_LOCK_SHACKLES_DURATION / (1 SECONDS)] секунд", "за [HERETIC_LOCK_SHACKLES_BREAKOUT / (1 SECONDS)] секунд", "Перезарядка [HERETIC_LOCK_SHACKLES_COOLDOWN / (1 SECONDS)] секунд"))
		TEST_ASSERT(findtext(spell_desc, fact), "Кнопка Замка на руках называет «[fact]».")
	TEST_ASSERT(findtext(initial(spell.summary), "[HERETIC_LOCK_SHACKLES_DURATION / (1 SECONDS)] секунд"), "Строка кнопки называет срок наручников.")
	TEST_ASSERT(findtext(path.combat_practice, "в [HERETIC_LOCK_SHACKLES_RANGE] клетках") && findtext(path.combat_practice, "[HERETIC_LOCK_SHACKLES_DURATION / (1 SECONDS)] секунд в призрачных наручниках") && findtext(path.combat_practice, "[HERETIC_LOCK_SHACKLES_OTHER / (1 SECONDS)] секунды в призрачных наручниках"), "Полигон называет дальность и сроки наручников.")
	TEST_ASSERT(findtext(shackles_text, "Любого другого замок держит [HERETIC_LOCK_SHACKLES_OTHER / (1 SECONDS)] секунды") && findtext(spell_desc, "любому другому на [HERETIC_LOCK_SHACKLES_OTHER / (1 SECONDS)] секунды") && findtext(cuffs.desc, "[HERETIC_LOCK_SHACKLES_OTHER / (1 SECONDS)]-[HERETIC_LOCK_SHACKLES_DURATION / (1 SECONDS)] секунд"), "Замок на руках называет короткие наручники для прочих.")
	TEST_ASSERT(findtext(path.capture_summary, "на [HERETIC_LOCK_SHACKLES_OTHER / (1 SECONDS)] любому другому"), "Модель пути называет наручники для прочих.")
	for(var/summary in list(shackles.summary, initial(spell.summary)))
		TEST_ASSERT(findtext(summary, "цели охоты на [HERETIC_LOCK_SHACKLES_DURATION / (1 SECONDS)] секунд") && findtext(summary, "любому другому на [HERETIC_LOCK_SHACKLES_OTHER / (1 SECONDS)]"), "Строка замка не обещает 12 секунд каждому: [summary]")
	for(var/old_text in list(shackles_text, spell_desc, path.combat_practice, path.strengths, path.weaknesses))
		TEST_ASSERT(!findtext(old_text, "путает ноги") && !findtext(old_text, "путах"), "Путы на ногах больше не обещаются: [old_text]")
	TEST_ASSERT(findtext(key_text, "дальше [HERETIC_LOCK_DOOR_PASSAGE_RANGE] клеток") && findtext(key_text, "на болтах"), "Ключница называет дальность и болты.")
	TEST_ASSERT(findtext(path.escape_summary, "в [HERETIC_LOCK_DOOR_PASSAGE_RANGE] клетках"), "Модель пути называет дальность перехода.")
	var/datum/status_effect/heretic_lock_shackles/shackles_effect = /datum/status_effect/heretic_lock_shackles
	for(var/shake_text in list(shackles_text, spell_desc, path.combat_practice, path.weaknesses, cuffs.desc, initial(shackles_effect.examine_text)))
		TEST_ASSERT(findtext(shake_text, "растолка") && findtext(shake_text, "[HERETIC_CAPTURE_SHAKE_TIME / (1 SECONDS)] секунд"), "Замок называет «растолкать»: [shake_text]")
	TEST_ASSERT_EQUAL(path.knowledge[4], /datum/eldritch_knowledge/spell/lock_shackles, "Замок на руках на четвёртой ступени.")
	TEST_ASSERT_EQUAL(path.knowledge[6], /datum/eldritch_knowledge/lock_mark, "Метка Замка на шестой ступени.")
	TEST_ASSERT(findtext(path.weaknesses, "может заметить") && !findtext(jointext(base.details, " "), "слышит"), "Улика порога видна при осмотре, а не слышна.")

/// Дом без стен вознесения не двор для замка: стоящая цель внутри квадрата 5×5 не годится, как и за оградой.
/datum/unit_test/heretic_lock_shackles_house/Run()
	var/list/fixture = ascend_lock_fixture()
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/antagonist/heretic/heretic = fixture["heretic"]
	var/datum/eldritch_knowledge/base_lock/knowledge = fixture["knowledge"]
	var/datum/eldritch_knowledge/final_eldritch/lock_final/finale = fixture["finale"]
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/lock_shackles)
	var/obj/effect/proc_holder/spell/self/heretic_lock/house/spell = locate() in finale.ascension_spell_instances
	user.forceMove(lock_keeper_turf(2, 2))
	var/mob/living/carbon/human/inside = allocate(/mob/living/carbon/human, lock_keeper_turf(3, 3))
	var/mob/living/carbon/human/outside = allocate(/mob/living/carbon/human, lock_keeper_turf(5, 2))
	TEST_ASSERT(findtext(knowledge.shackles_block_reason(user, inside), "сбитой с ног"), "До Дома стоящая цель рядом не годится.")
	INVOKE_ASYNC(spell, TYPE_PROC_REF(/obj/effect/proc_holder/spell, cast), list(user), user)
	TEST_ASSERT(wait_for_var(knowledge, "court_busy", FALSE, 4 SECONDS), "Дом поднимается.")
	TEST_ASSERT(length(knowledge.seals), "Печати Дома стоят.")
	TEST_ASSERT(findtext(knowledge.shackles_block_reason(user, inside), "сбитой с ног"), "Цель внутри Дома для замка не готова.")
	TEST_ASSERT(findtext(knowledge.shackles_block_reason(user, outside), "сбитой с ног"), "Цель за оградой Дома не годится.")

/// Дверь Замка: цель в своих наручниках или готовая у своего порога уводится за дверь при еретике рядом; стоящая, далёкая от порога и у чужого порога - нет; наручники держат цель охоты 12 секунд, прочих 3 секунды и роняют оружие из рук; выходы - свои пороги без сварки и болтов.
/datum/unit_test/heretic_lock_pocket_door/Run()
	allocated += new /datum/heretic_test_station_level(run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_LOCK
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/lock_shackles)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/turf/origin = get_turf(user)
	var/obj/machinery/door/airlock/door = allocate(/obj/machinery/door/airlock, locate(origin.x + 2, origin.y, origin.z))
	TEST_ASSERT(knowledge.mark_door(user, door), "Шлюз стал порогом.")
	var/turf/spot = locate(origin.x + 2, origin.y + 1, origin.z)
	var/mob/living/carbon/human/victim = allocate_hunt_victim(heretic, spot)
	user.forceMove(get_step(spot, WEST))
	TEST_ASSERT_NULL(knowledge.pocket_door(user, victim), "Стоящую цель у порога Замок не уводит.")
	var/datum/status_effect/heretic_lock_shackles/hold = victim.apply_status_effect(/datum/status_effect/heretic_lock_shackles, knowledge)
	TEST_ASSERT(hold && abs(hold.duration - world.time - HERETIC_LOCK_SHACKLES_DURATION) < 1, "Цель охоты скована на 12 секунд.")
	var/list/door_entry = knowledge.pocket_door(user, victim)
	TEST_ASSERT_NOTNULL(door_entry, "Скованную цель у своего порога Замок уводит за дверь.")
	TEST_ASSERT_EQUAL(door_entry["name"], "за дверь", "Дверь Замка зовётся «за дверь».")
	TEST_ASSERT_EQUAL(door_entry["time"], HERETIC_POCKET_PULL_TIME, "Дверь Замка занимает [HERETIC_POCKET_PULL_TIME / (1 SECONDS)] с.")
	user.forceMove(locate(spot.x - 2, spot.y, spot.z))
	TEST_ASSERT_NULL(knowledge.pocket_door(user, victim), "Еретик не рядом с целью - двери нет.")
	victim.forceMove(locate(origin.x + 2, origin.y + 3, origin.z))
	user.forceMove(get_step(victim, WEST))
	TEST_ASSERT_NULL(knowledge.pocket_door(user, victim), "Дальше клетки от порога двери нет.")
	var/datum/antagonist/heretic/stranger = allocate_heretic(locate(origin.x + 4, origin.y + 4, origin.z))
	stranger.selected_path = PATH_LOCK
	stranger.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/base_lock/foreign = stranger.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/obj/machinery/door/airlock/foreign_door = allocate(/obj/machinery/door/airlock, get_step(victim, NORTH))
	TEST_ASSERT(foreign.mark_door(stranger.owner.current, foreign_door), "Чужой шлюз стал чужим порогом.")
	TEST_ASSERT_NULL(knowledge.pocket_door(user, victim), "У чужого порога двери нет.")
	qdel(hold)
	victim.forceMove(spot)
	user.forceMove(get_step(spot, WEST))
	TEST_ASSERT_NULL(knowledge.pocket_door(user, victim), "Без наручников стоящую цель не увести.")
	victim.DefaultCombatKnockdown(5 SECONDS, override_stamdmg = 0)
	door_entry = knowledge.pocket_door(user, victim)
	TEST_ASSERT_NOTNULL(door_entry, "Готовую цель у своего порога Замок тоже уводит.")
	TEST_ASSERT(heretic.pocket_pull(user, victim, spot, door_entry["time"], door_entry["check"], door_entry["text"]), "Дверь Замка уводит цель в изнанку.")
	TEST_ASSERT(heretic.pocket_holds(victim), "Цель в изнанке.")

	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y + 2, origin.z))
	var/obj/item/melee/baton/weapon = allocate(/obj/item/melee/baton)
	crew.put_in_hands(weapon)
	var/datum/status_effect/heretic_lock_shackles/other_hold = crew.apply_status_effect(/datum/status_effect/heretic_lock_shackles, knowledge)
	TEST_ASSERT(other_hold && abs(other_hold.duration - world.time - HERETIC_LOCK_SHACKLES_OTHER) < 1, "Не цель охоты скована только на 3 секунды.")
	TEST_ASSERT(istype(crew.handcuffed, /obj/item/restraints/handcuffs/heretic_lock) && isnull(crew.legcuffed), "Не цель охоты тоже получает наручники, а не путы.")
	TEST_ASSERT(!(weapon in crew.held_items) && isturf(weapon.loc), "Короткие наручники выбивают оружие из рук.")
	var/atom/movable/screen/alert/crew_alert = crew.alerts["handcuffed"]
	TEST_ASSERT(findtext(crew_alert?.desc, "пока не рассыплется") && !findtext(crew_alert?.desc, "[HERETIC_LOCK_SHACKLES_OTHER / (1 SECONDS)] секунд"), "Алерт скованного не выдаёт срок, а с ним и то, кто цель охоты: [crew_alert?.desc]")
	TEST_ASSERT(findtext(knowledge.shackles_block_reason(user, crew, check_ready = FALSE), "уже в наручниках"), "Второй замок на скованного не ложится.")
	var/obj/item/restraints/handcuffs/heretic_lock/short_cuffs = crew.handcuffed
	qdel(other_hold)
	TEST_ASSERT(QDELETED(short_cuffs) && isnull(crew.handcuffed), "Наручники исчезают вместе с замком.")
	TEST_ASSERT_NULL(locate(/obj/item/restraints/handcuffs) in get_turf(crew), "Наручники не остаются на полу.")

	var/obj/machinery/door/airlock/second = allocate(/obj/machinery/door/airlock, locate(origin.x + 5, origin.y, origin.z))
	TEST_ASSERT(knowledge.mark_door(user, second), "Второй шлюз стал порогом.")
	var/list/exits = knowledge.pocket_exits(user)
	TEST_ASSERT_EQUAL(length(exits), 2, "Выходы - два своих порога, чужой не в счёт.")
	for(var/label in exits)
		TEST_ASSERT(findtext(label, "Порог - "), "Выход подписан порогом и отделом: [label]")
		TEST_ASSERT(exits[label] == get_turf(door) || exits[label] == get_turf(second), "Выход - клетка своего порога.")
	second.welded = TRUE
	door.bolt()
	TEST_ASSERT_EQUAL(length(knowledge.pocket_exits(user)), 0, "Заваренный порог и порог на болтах - не выходы.")
	second.welded = FALSE
	door.unbolt()

/datum/unit_test/proc/allocate_lock_palm(turf/location)
	var/datum/antagonist/heretic/heretic = allocate_heretic(location)
	heretic.selected_path = PATH_LOCK
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_grasp)
	return heretic

/// Шкаф, открытый Ладонью, на 3 минуты становится дверью Замка: скованную цель рядом сердце уводит за дверь; чужой, просроченный и сломанный шкаф - нет; незапертый шкаф ключа не даёт.
/datum/unit_test/heretic_lock_closet_door/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_lock_palm(locate(origin.x + 1, origin.y, origin.z))
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/lock_shackles)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/lock_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/lock_grasp)
	knowledge.combat_resource = 0
	var/obj/structure/closet/closet = allocate(/obj/structure/closet, locate(origin.x + 2, origin.y, origin.z))
	allocate(/obj/structure/closet, locate(origin.x + 2, origin.y + 3, origin.z))
	user.a_intent = INTENT_DISARM
	TEST_ASSERT(grasp.on_mansus_grasp(closet, user, TRUE), "Ладонь открывает и незапертый шкаф.")
	TEST_ASSERT(closet.opened, "Шкаф открыт.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 0, "Незапертый шкаф ключа не даёт.")
	TEST_ASSERT(closet in knowledge.own_closets, "Открытый Ладонью шкаф стал дверью.")
	var/turf/spot = locate(origin.x + 2, origin.y + 1, origin.z)
	var/mob/living/carbon/human/victim = allocate_hunt_victim(heretic, spot)
	user.forceMove(locate(origin.x + 1, origin.y + 1, origin.z))
	TEST_ASSERT_NULL(knowledge.pocket_door(user, victim), "Стоящую цель у шкафа не увести.")
	var/datum/status_effect/heretic_lock_shackles/hold = victim.apply_status_effect(/datum/status_effect/heretic_lock_shackles, knowledge)
	var/list/door_entry = knowledge.pocket_door(user, victim)
	TEST_ASSERT_NOTNULL(door_entry, "Скованную цель у своего шкафа сердце уводит.")
	var/door_text = door_entry ? door_entry["text"] : ""
	TEST_ASSERT(findtext(door_text, "дверца"), "Текст двери называет шкаф: [door_text]")
	victim.forceMove(locate(origin.x + 2, origin.y + 2, origin.z))
	user.forceMove(locate(origin.x + 1, origin.y + 2, origin.z))
	TEST_ASSERT_NULL(knowledge.pocket_door(user, victim), "Шкаф, не открытый Ладонью, не дверь.")
	victim.forceMove(spot)
	user.forceMove(locate(origin.x + 1, origin.y + 1, origin.z))
	knowledge.own_closets[closet] = world.time - 1
	TEST_ASSERT_NULL(knowledge.pocket_door(user, victim), "Через 3 минуты шкаф больше не дверь.")
	TEST_ASSERT(!(closet in knowledge.own_closets), "Просроченный шкаф забыт.")
	closet.close()
	closet.locked = TRUE
	COOLDOWN_RESET(knowledge, resource_harvest)
	TEST_ASSERT(grasp.on_mansus_grasp(closet, user, TRUE), "Ладонь отпирает запертый шкаф.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 1, "Запертый шкаф даёт ключ.")
	TEST_ASSERT(abs(knowledge.own_closets[closet] - world.time - HERETIC_LOCK_CLOSET_DOOR_TIME) <= 1, "Шкаф снова дверь на 3 минуты.")
	qdel(closet)
	TEST_ASSERT_EQUAL(length(knowledge.own_closets), 0, "Сломанный шкаф забыт.")
	qdel(hold)

/// Ладонь отпирает консоль и пульт турелей на минуту, по сроку замок возвращается; пилота меха выкидывает и роняет, защищённого от магии не трогает.
/datum/unit_test/heretic_lock_palm_machines/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_lock_palm(locate(origin.x + 1, origin.y + 1, origin.z))
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/lock_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/lock_grasp)
	knowledge.combat_resource = 0
	user.a_intent = INTENT_DISARM
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y + 4, origin.z))
	var/obj/machinery/computer/secure_data/console = allocate(/obj/machinery/computer/secure_data, locate(origin.x + 2, origin.y + 1, origin.z))
	TEST_ASSERT(!console.allowed(crew), "Без доступа консоль закрыта.")
	TEST_ASSERT(grasp.on_mansus_grasp(console, user, TRUE), "Ладонь отпирает консоль.")
	TEST_ASSERT(console.allowed(crew), "Отпертая консоль пускает без доступа.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 1, "Отпертая консоль даёт ключ.")
	var/datum/component/heretic_lock_unlocked/unlocked = console.GetComponent(/datum/component/heretic_lock_unlocked)
	TEST_ASSERT_NOTNULL(unlocked, "Отпертая консоль помнит свой замок.")
	TEST_ASSERT(abs(timeleft(unlocked?.relock_timer) - HERETIC_LOCK_CONSOLE_TIME) <= world.tick_lag, "Консоль отперта на минуту.")
	unlocked?.relock()
	TEST_ASSERT(!console.allowed(crew), "По сроку доступ консоли возвращается.")
	var/obj/machinery/turretid/panel = allocate(/obj/machinery/turretid, locate(origin.x + 1, origin.y + 2, origin.z))
	TEST_ASSERT(panel.locked, "Пульт турелей заперт.")
	TEST_ASSERT(grasp.on_mansus_grasp(panel, user, TRUE), "Ладонь отпирает пульт турелей.")
	TEST_ASSERT(!panel.locked && panel.allowed(crew), "Пульт турелей отперт и без доступа.")
	qdel(panel.GetComponent(/datum/component/heretic_lock_unlocked))
	TEST_ASSERT(panel.locked && !panel.allowed(crew), "Снятый замок Ладони снова запирает пульт.")
	var/obj/vehicle/sealed/mecha/working/ripley/mech = allocate(/obj/vehicle/sealed/mecha/working/ripley, locate(origin.x, origin.y + 1, origin.z))
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human, get_turf(mech))
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	mech.dna_lock = "heretic_lock_test"
	TEST_ASSERT(pilot in mech.occupants, "Пилот в мехе.")
	var/datum/component/anti_magic/protection = pilot.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 5)
	grasp.on_mansus_grasp(mech, user, TRUE)
	TEST_ASSERT(pilot in mech.occupants, "Защищённого от магии пилота Ладонь не выкидывает.")
	qdel(protection)
	TEST_ASSERT(grasp.on_mansus_grasp(mech, user, TRUE), "Ладонь отпирает мех.")
	TEST_ASSERT(!(pilot in mech.occupants) && isturf(pilot.loc), "Пилот выброшен из меха.")
	TEST_ASSERT(pilot.IsKnockdown(), "Выброшенный пилот падает.")
	TEST_ASSERT_NULL(mech.dna_lock, "Замок ДНК меха снят.")

/// Ладонь в «Обезоружить» вынимает вещь из рюкзака цели в руку еретика; в других намерениях, с пустым рюкзаком, у защищённого от магии и у тела без игрока - нет.
/datum/unit_test/heretic_lock_burglar/Run()
	var/datum/antagonist/heretic/heretic = allocate_lock_palm()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/lock_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/lock_grasp)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	victim.mock_client = new /datum/client_interface()
	var/obj/item/storage/backpack/bag = allocate(/obj/item/storage/backpack)
	TEST_ASSERT(victim.equip_to_slot_if_possible(bag, ITEM_SLOT_BACK), "Рюкзак надет.")
	user.a_intent = INTENT_DISARM
	TEST_ASSERT(!grasp.on_mansus_grasp(victim, user, TRUE), "Из пустого рюкзака нечего взять.")
	var/obj/item/pen/loot = allocate(/obj/item/pen)
	TEST_ASSERT(SEND_SIGNAL(bag, COMSIG_TRY_STORAGE_INSERT, loot, null, TRUE, TRUE), "Вещь в рюкзаке.")
	user.a_intent = INTENT_HARM
	grasp.on_mansus_grasp(victim, user, TRUE)
	TEST_ASSERT_EQUAL(loot.loc, bag, "Во вреде Ладонь рюкзак не трогает.")
	user.a_intent = INTENT_DISARM
	var/datum/component/anti_magic/protection = victim.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 5)
	grasp.on_mansus_grasp(victim, user, TRUE)
	TEST_ASSERT_EQUAL(loot.loc, bag, "Защита от магии бережёт рюкзак.")
	qdel(protection)
	TEST_ASSERT(grasp.on_mansus_grasp(victim, user, TRUE), "Ладонь в «Обезоружить» отпирает рюкзак.")
	TEST_ASSERT(user.is_holding(loot), "Вещь из рюкзака в руке еретика.")
	var/obj/item/pen/left_behind = allocate(/obj/item/pen)
	TEST_ASSERT(SEND_SIGNAL(bag, COMSIG_TRY_STORAGE_INSERT, left_behind, null, TRUE, TRUE), "Вторая вещь в рюкзаке.")
	victim.mock_client = null
	TEST_ASSERT(!grasp.on_mansus_grasp(victim, user, TRUE), "Тело, оставленное игроком, Ладонь не обирает.")
	TEST_ASSERT_EQUAL(left_behind.loc, bag, "Вещь осталась в рюкзаке ушедшего игрока.")

/// Взрыв Метки Замка опускает на 6 секунд болты шлюзов комнаты цели: закрытый сразу, открытый пустой - захлопнув; шлюз другой комнаты и проём с человеком не трогает.
/datum/unit_test/heretic_lock_mark_room/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_heretic(origin)
	heretic.selected_path = PATH_LOCK
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_mark)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	for(var/list/cell in list(list(3, 2), list(4, 2), list(3, 3), list(4, 3)))
		heretic_test_area(locate(origin.x + cell[1], origin.y + cell[2], origin.z), /area/unit_test_lock_deck/third)
	var/obj/machinery/door/airlock/closed_door = allocate(/obj/machinery/door/airlock, locate(origin.x + 2, origin.y + 2, origin.z))
	var/obj/machinery/door/airlock/open_door = allocate(/obj/machinery/door/airlock, locate(origin.x + 3, origin.y + 1, origin.z))
	var/obj/machinery/door/airlock/busy_door = allocate(/obj/machinery/door/airlock, locate(origin.x + 4, origin.y + 1, origin.z))
	var/obj/machinery/door/airlock/far_door = allocate(/obj/machinery/door/airlock, locate(origin.x, origin.y + 4, origin.z))
	open_door.open(2)
	busy_door.open(2)
	var/mob/living/carbon/human/bystander = allocate(/mob/living/carbon/human, get_turf(busy_door))
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, locate(origin.x + 3, origin.y + 2, origin.z))
	victim.apply_status_effect(/datum/status_effect/eldritch/lock, knowledge)
	var/datum/status_effect/eldritch/lock/mark = victim.has_status_effect(/datum/status_effect/eldritch/lock)
	TEST_ASSERT_NOTNULL(mark, "Метка Замка наложена.")
	mark.on_effect()
	TEST_ASSERT(closed_door.locked && closed_door.density, "Закрытый шлюз комнаты опускает болты.")
	TEST_ASSERT(abs(timeleft(knowledge.grasp_bolts[closed_door]) - HERETIC_LOCK_ROOM_BOLT_TIME) <= world.tick_lag, "Болты комнаты держатся 6 секунд.")
	TEST_ASSERT(wait_for_var(open_door, "locked", TRUE, 3 SECONDS), "Открытый пустой шлюз комнаты захлопывается и запирается.")
	TEST_ASSERT(open_door.density, "Запертый шлюз закрыт.")
	TEST_ASSERT(!busy_door.locked && !busy_door.density, "Шлюз с человеком в проёме не трогается.")
	TEST_ASSERT(!far_door.locked, "Шлюз другой комнаты не запирается.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_lock_click) in get_turf(closed_door), "Над запертым шлюзом щёлкает замок.")
	knowledge.release_grasp_bolt(closed_door)
	knowledge.release_grasp_bolt(open_door)
	TEST_ASSERT(!closed_door.locked && !open_door.locked, "По сроку болты комнаты поднимаются.")
	qdel(bystander)

/datum/unit_test/proc/await_lock_seal(turf/place, max_wait)
	var/list/budget = new_wait_budget(max_wait, "печать на [place]")
	while(!(locate(/obj/structure/heretic_lock_seal) in place))
		if(!wait_budget_tick(budget))
			break
	return locate(/obj/structure/heretic_lock_seal) in place

/// Петли лабиринта: разбитая врагом печать вскоре встаёт на той же клетке один раз и с прежним сроком; снятая жезлом не встаёт; без Петель печать не возвращается.
/datum/unit_test/heretic_lock_hinges_rehinge/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_LOCK
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	knowledge.gain_combat_resource(10)
	knowledge.hinge_delay = 1
	var/turf/place = get_step(user, EAST)
	var/obj/structure/heretic_lock_seal/seal = knowledge.create_seal(place, user)
	seal.take_damage(500, BRUTE, MELEE)
	TEST_ASSERT(QDELETED(seal), "Без Петель печать разбита.")
	TEST_ASSERT_NULL(await_lock_seal(place, 0.5 SECONDS), "Без Петель печать не встаёт.")
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_hinges)
	seal = knowledge.create_seal(place, user)
	var/expires_at = seal.expires_at
	seal.take_damage(500, BRUTE, MELEE)
	TEST_ASSERT(QDELETED(seal), "Печать с Петлями тоже разбивается.")
	var/obj/structure/heretic_lock_seal/rehinged = await_lock_seal(place, 2 SECONDS)
	TEST_ASSERT_NOTNULL(rehinged, "Разбитая печать захлопывается снова.")
	TEST_ASSERT(rehinged?.rehinged, "Вернувшаяся печать помечена.")
	TEST_ASSERT(abs(rehinged?.expires_at - expires_at) <= 1, "Вернувшаяся печать живёт прежний срок.")
	TEST_ASSERT(rehinged in knowledge.seals, "Вернувшаяся печать в пределе.")
	rehinged?.take_damage(500, BRUTE, MELEE)
	TEST_ASSERT_NULL(await_lock_seal(place, 0.5 SECONDS), "Второй раз печать не встаёт.")
	seal = knowledge.create_seal(place, user)
	var/obj/item/nullrod/rod = allocate(/obj/item/nullrod)
	seal.attackby(rod, user)
	TEST_ASSERT(QDELETED(seal), "Жезл снимает печать.")
	TEST_ASSERT_NULL(await_lock_seal(place, 0.5 SECONDS), "Снятая жезлом печать не встаёт.")

/// Метка Замка висит на цели своим кольцом со скважиной, наручники рисуются своим золотым замком, а штатный рисунок tg не проступает; в руке у них свой рисунок.
/datum/unit_test/heretic_lock_own_visuals/Run()
	var/datum/status_effect/eldritch/lock/mark_type = /datum/status_effect/eldritch/lock
	var/mark_icon = initial(mark_type.effect_sprite_icon)
	TEST_ASSERT_EQUAL("[mark_icon]", "modular_bluemoon/icons/obj/heretic_lock_effects.dmi", "Метка Замка из своего листа.")
	TEST_ASSERT(initial(mark_type.effect_sprite) in icon_states(mark_icon), "Кольцо метки есть в листе.")
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_LOCK
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/mob/living/carbon/human/victim = allocate_hunt_victim(heretic, get_step(heretic.owner.current, EAST))
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, get_step(heretic.owner.current, NORTH))
	var/list/tg_states = icon_states('icons/mob/clothing/restraints.dmi')
	for(var/mob/living/carbon/human/prisoner as anything in list(victim, crew))
		var/datum/status_effect/heretic_lock_shackles/hold = prisoner.apply_status_effect(/datum/status_effect/heretic_lock_shackles, knowledge)
		var/obj/item/restraints/cuffs = prisoner.handcuffed
		TEST_ASSERT(hold && cuffs, "[prisoner] скован.")
		TEST_ASSERT(!(cuffs.item_state in tg_states), "Штатный рисунок [cuffs.item_state] не проступает.")
		TEST_ASSERT((cuffs.item_state in icon_states(cuffs.lefthand_file)) && (cuffs.item_state in icon_states(cuffs.righthand_file)), "В обеих руках у наручников есть рисунок [cuffs.item_state].")
		TEST_ASSERT(cuffs.icon_state in icon_states(cuffs.icon), "Значок [cuffs.icon_state] есть в листе.")
		var/found = FALSE
		for(var/mutable_appearance/overlay as anything in prisoner.overlays)
			if(overlay.icon_state == cuffs.icon_state)
				found = TRUE
		TEST_ASSERT(found, "На [prisoner] виден золотой замок [cuffs.icon_state].")
		qdel(hold)
		for(var/mutable_appearance/overlay as anything in prisoner.overlays)
			TEST_ASSERT(overlay.icon_state != cuffs.icon_state, "Снятый замок не остаётся рисунком.")

/// Каждое событие Замка звучит своим файлом, у частых несколько вариантов.
/datum/unit_test/heretic_lock_sounds/Run()
	for(var/kind in list("threshold", "seal", "unlock", "strike", "shackle", "ratchet", "turn", "arrive", "room"))
		TEST_ASSERT(isfile(heretic_lock_sound(kind)), "Событие [kind] звучит файлом.")
	var/list/seal_sounds = list()
	for(var/i in 1 to 30)
		seal_sounds |= heretic_lock_sound("seal")
	TEST_ASSERT(length(seal_sounds) > 1, "Печать звучит не одним файлом.")

/// Ладонь над отпертым шкафом щёлкает замком-глифом, а не второй вспышкой хватки; печать встаёт своей анимацией без вспышки хватки.
/datum/unit_test/heretic_lock_palm_click/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_lock_palm(locate(origin.x + 1, origin.y, origin.z))
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/obj/structure/closet/closet = allocate(/obj/structure/closet, locate(origin.x + 2, origin.y, origin.z))
	TEST_ASSERT(knowledge.open_lock(closet, user, harvest = TRUE), "Ладонь открывает шкаф.")
	var/turf/closet_turf = get_turf(closet)
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_lock_click) in closet_turf, "Над шкафом щёлкает замок.")
	for(var/obj/effect/temp_visual/heretic_lock/flash in closet_turf)
		TEST_ASSERT(flash.type != /obj/effect/temp_visual/heretic_lock, "Отпирание не добавляет вторую вспышку хватки.")
	knowledge.combat_resource = max(knowledge.combat_resource, 1)
	var/turf/seal_spot = locate(origin.x + 1, origin.y + 2, origin.z)
	var/obj/structure/heretic_lock_seal/seal = knowledge.create_seal(seal_spot, user)
	TEST_ASSERT_NOTNULL(seal, "Печать встала.")
	allocated += seal
	for(var/obj/effect/temp_visual/heretic_lock/flash in seal_spot)
		TEST_ASSERT(flash.type != /obj/effect/temp_visual/heretic_lock, "Печать не вспыхивает хваткой.")

/// Призрачные наручники нельзя унести в руке: снятые чужими руками, они рассыпаются, а не ложатся в ладонь.
/datum/unit_test/heretic_lock_restraints_never_held/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_lock_palm(origin)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/mob/living/carbon/human/helper = allocate(/mob/living/carbon/human, locate(origin.x + 2, origin.y, origin.z))
	var/mob/living/carbon/human/passerby = allocate(/mob/living/carbon/human, locate(origin.x + 1, origin.y, origin.z))
	passerby.apply_status_effect(/datum/status_effect/heretic_lock_shackles, knowledge)
	var/obj/item/restraints/handcuffs/heretic_lock/short_cuffs = passerby.handcuffed
	TEST_ASSERT(istype(short_cuffs), "Прохожему замок сковывает руки.")
	finish_unequip_mob(short_cuffs, passerby, helper)
	TEST_ASSERT_NULL(passerby.handcuffed, "Помощник снимает короткие наручники.")
	TEST_ASSERT(QDELETED(short_cuffs), "Снятые короткие наручники рассыпаются.")
	TEST_ASSERT(isnull(helper.get_active_held_item()) && isnull(helper.get_inactive_held_item()), "Короткие наручники не ложатся в руку помощника.")
	var/mob/living/carbon/human/target = allocate_hunt_victim(heretic, locate(origin.x + 1, origin.y + 1, origin.z))
	target.apply_status_effect(/datum/status_effect/heretic_lock_shackles, knowledge)
	var/obj/item/restraints/handcuffs/heretic_lock/manacles = target.handcuffed
	TEST_ASSERT(istype(manacles), "Цели охоты замок сковывает руки.")
	finish_unequip_mob(manacles, target, helper)
	TEST_ASSERT_NULL(target.handcuffed, "Помощник снимает наручники.")
	TEST_ASSERT(QDELETED(manacles), "Снятые наручники рассыпаются.")
	TEST_ASSERT(isnull(helper.get_active_held_item()) && isnull(helper.get_inactive_held_item()), "Наручники не ложатся в руку помощника.")

/// Петли лабиринта: рука в «Обезоружить» поворачивает свою печать на клетку дальше и отталкивает врага; упёртый враг остаётся в клетке печати; повёрнутая не захлопывается снова, захлопнувшаяся не поворачивается; без Петель и на откате поворота нет.
/datum/unit_test/heretic_lock_hinge_swing/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_LOCK
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	knowledge.gain_combat_resource(10)
	knowledge.hinge_delay = 1
	var/turf/origin = get_turf(user)
	var/turf/seal_spot = get_step(origin, EAST)
	var/turf/target_spot = get_step(seal_spot, EAST)
	var/turf/beyond = get_step(target_spot, EAST)
	var/obj/structure/heretic_lock_seal/seal = knowledge.create_seal(seal_spot, user)
	TEST_ASSERT_NOTNULL(seal, "Печать стоит.")
	allocated += seal
	var/mob/living/carbon/human/guard = allocate(/mob/living/carbon/human, target_spot)
	swing_by_hand(user, seal)
	TEST_ASSERT_EQUAL(seal.loc, seal_spot, "Без Петель печать не поворачивается.")
	TEST_ASSERT(findtext(knowledge.lock_failure, "Петли лабиринта"), "Отказ называет Петли: [knowledge.lock_failure]")
	TEST_ASSERT(!QDELETED(seal) && seal.obj_integrity == seal.max_integrity, "Своя рука в «Обезоружить» печать не бьёт.")
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_hinges)
	swing_by_hand(user, seal)
	TEST_ASSERT_EQUAL(seal.loc, target_spot, "Печать повернулась на клетку дальше от еретика.")
	TEST_ASSERT_EQUAL(guard.loc, beyond, "Стоявшего там врага печать оттолкнула.")
	TEST_ASSERT(seal.rehinged, "Повёрнутая печать израсходовала петли.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_lock_click) in target_spot, "Над повёрнутой печатью щёлкает замок.")
	user.forceMove(seal_spot)
	swing_by_hand(user, seal)
	TEST_ASSERT_EQUAL(seal.loc, target_spot, "Повёрнутая печать второй раз не поворачивается.")
	seal.take_damage(500, BRUTE, MELEE)
	TEST_ASSERT(QDELETED(seal), "Повёрнутая печать разбита.")
	TEST_ASSERT_NULL(await_lock_seal(target_spot, 0.5 SECONDS), "Повёрнутая печать не захлопывается снова.")
	COOLDOWN_RESET(knowledge, hinge_swing)
	user.forceMove(origin)
	guard.forceMove(target_spot)
	var/obj/structure/wall_piece = allocate(/obj/structure, beyond)
	wall_piece.density = TRUE
	wall_piece.anchored = TRUE
	var/obj/structure/heretic_lock_seal/second = knowledge.create_seal(seal_spot, user)
	swing_by_hand(user, second)
	TEST_ASSERT_EQUAL(second.loc, target_spot, "Печать поворачивается и к упёртому в стену врагу.")
	TEST_ASSERT_EQUAL(guard.loc, target_spot, "Упёртый враг остаётся на месте.")
	TEST_ASSERT(knowledge.held_by_seals(guard), "Неоттолкнутый враг оказался в клетке печати.")
	qdel(second)
	var/obj/structure/heretic_lock_seal/third = knowledge.create_seal(seal_spot, user)
	swing_by_hand(user, third)
	TEST_ASSERT_EQUAL(third.loc, seal_spot, "На откате поворот не срабатывает.")
	TEST_ASSERT(findtext(knowledge.lock_failure, "не готовы"), "Отказ называет откат: [knowledge.lock_failure]")
	COOLDOWN_RESET(knowledge, hinge_swing)
	qdel(guard)
	var/obj/structure/blocker = allocate(/obj/structure, target_spot)
	blocker.density = TRUE
	swing_by_hand(user, third)
	TEST_ASSERT_EQUAL(third.loc, seal_spot, "В стену печать не поворачивается.")
	TEST_ASSERT(findtext(knowledge.lock_failure, "свободного пола"), "Отказ называет преграду: [knowledge.lock_failure]")
	qdel(blocker)
	var/obj/structure/window/pane = allocate(/obj/structure/window, seal_spot)
	pane.setDir(EAST)
	swing_by_hand(user, third)
	TEST_ASSERT_EQUAL(third.loc, seal_spot, "Сквозь окно на своей клетке печать не поворачивается.")
	TEST_ASSERT(findtext(knowledge.lock_failure, "Окно"), "Отказ называет окно: [knowledge.lock_failure]")
	qdel(pane)
	third.rehinged = TRUE
	swing_by_hand(user, third)
	TEST_ASSERT_EQUAL(third.loc, seal_spot, "Захлопнувшаяся печать не поворачивается.")
	var/datum/eldritch_knowledge/lock_hinges/hinges = heretic.get_knowledge(/datum/eldritch_knowledge/lock_hinges)
	TEST_ASSERT(findtext(jointext(hinges.details, " "), "«Обезоружить»") && findtext(jointext(hinges.details, " "), "[HERETIC_LOCK_HINGE_SWING_COOLDOWN / (1 SECONDS)] секунд"), "Петли описывают поворот и его откат.")
	TEST_ASSERT(findtext(third.desc, "повернуть печать"), "Осмотр печати называет поворот.")

/// Значок ключей подписывает, что сделает Хватка в текущем намерении, и обновляется каждый тик жизни.
/datum/unit_test/heretic_lock_grasp_modes/Run()
	var/datum/antagonist/heretic/heretic = allocate_lock_palm()
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/list/expected = list(INTENT_HELP = "порог", INTENT_DISARM = "обокрасть", INTENT_GRAB = "отпереть", INTENT_HARM = "запереть")
	for(var/intent in expected)
		user.a_intent = intent
		knowledge.on_life(user)
		var/atom/movable/screen/alert/heretic_resource/indicator = user.alerts["heretic_path_resource"]
		TEST_ASSERT(findtext(indicator?.name, expected[intent]), "Значок в намерении [intent] называет «[expected[intent]]»: [indicator?.name]")
		var/list/resource = knowledge.get_combat_resource_data()
		TEST_ASSERT(findtext(resource["state"], "Хватка"), "Состояние объясняет Хватку в намерении [intent]: [resource["state"]]")
	user.a_intent = INTENT_HARM
	var/list/harm_resource = knowledge.get_combat_resource_data()
	TEST_ASSERT(findtext(harm_resource["state"], "болты"), "Режим вреда называет болты: [harm_resource["state"]]")
	var/datum/antagonist/heretic/novice = allocate_heretic(locate(user.x + 2, user.y, user.z))
	novice.selected_path = PATH_LOCK
	novice.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	var/datum/eldritch_knowledge/base_lock/novice_lock = novice.get_knowledge(/datum/eldritch_knowledge/base_lock)
	novice.owner.current.a_intent = INTENT_HARM
	var/list/novice_resource = novice_lock.get_combat_resource_data()
	TEST_ASSERT(findtext(novice_resource["name"], "удар"), "Без Ладони во вреде Хватка только бьёт: [novice_resource["name"]]")

/// Ладонь доходит до меха и рюкзака настоящим щелчком Хватки: пилот выброшен, вещь из рюкзака в руке еретика, а над жертвой щёлкает замок-улика.
/datum/unit_test/heretic_lock_palm_click_path/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_lock_palm(locate(origin.x + 1, origin.y + 1, origin.z))
	var/mob/living/carbon/human/user = heretic.owner.current
	// Пилота выбрасывает на случайную соседнюю клетку меха: мех по диагонали, чтобы пилот не врезался в еретика или жертву.
	var/obj/vehicle/sealed/mecha/working/ripley/mech = allocate(/obj/vehicle/sealed/mecha/working/ripley, locate(origin.x + 2, origin.y + 2, origin.z))
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human, get_turf(mech))
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	var/obj/item/melee/touch_attack/mansus_fist/fist = allocate(/obj/item/melee/touch_attack/mansus_fist)
	user.put_in_hands(fist)
	user.a_intent = INTENT_HARM
	user.next_action = 0
	fist.melee_attack_chain(user, mech)
	TEST_ASSERT(!(pilot in mech.occupants) && isturf(pilot.loc), "Щелчок Хваткой по меху выбрасывает пилота.")
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, locate(origin.x + 1, origin.y, origin.z))
	victim.mock_client = new /datum/client_interface()
	var/obj/item/storage/backpack/bag = allocate(/obj/item/storage/backpack)
	TEST_ASSERT(victim.equip_to_slot_if_possible(bag, ITEM_SLOT_BACK), "Рюкзак надет.")
	var/obj/item/pen/loot = allocate(/obj/item/pen)
	TEST_ASSERT(SEND_SIGNAL(bag, COMSIG_TRY_STORAGE_INSERT, loot, null, TRUE, TRUE), "Вещь в рюкзаке.")
	if(!QDELETED(fist))
		qdel(fist)
	fist = allocate(/obj/item/melee/touch_attack/mansus_fist)
	user.put_in_hands(fist)
	user.a_intent = INTENT_DISARM
	user.next_action = 0
	fist.melee_attack_chain(user, victim)
	TEST_ASSERT(user.is_holding(loot), "Щелчок Хваткой в «Обезоружить» вынимает вещь из рюкзака, а она в [loot.loc].")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_lock_click) in get_turf(victim), "Над обокраденным щёлкает замок-улика.")

/datum/unit_test/heretic_lock_hinge_swing/proc/swing_by_hand(mob/living/user, obj/structure/heretic_lock_seal/seal)
	user.next_action = 0
	seal.attack_hand(user, INTENT_DISARM)

/// Диагональный поворот печати не протаскивает врага через лаву на углу: Move делит шаг на два прямых, и враг остаётся в клетке печати.
/datum/unit_test/heretic_lock_hinge_swing/diagonal_hazard/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_LOCK
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_lock)
	heretic.gain_knowledge(/datum/eldritch_knowledge/lock_hinges)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	knowledge.gain_combat_resource(10)
	var/turf/seal_spot = get_step(user, NORTHEAST)
	var/turf/target_spot = get_step(seal_spot, NORTHEAST)
	var/obj/structure/heretic_lock_seal/seal = knowledge.create_seal(seal_spot, user)
	TEST_ASSERT_NOTNULL(seal, "Печать стоит.")
	allocated += seal
	var/mob/living/carbon/human/guard = allocate(/mob/living/carbon/human, target_spot)
	var/datum/unit_test_move_probe/probe = allocate(/datum/unit_test_move_probe)
	probe.RegisterSignal(guard, COMSIG_MOVABLE_MOVED, TYPE_PROC_REF(/datum/unit_test_move_probe, on_moved))
	var/list/lava = list()
	var/list/old_types = list()
	for(var/direction in list(NORTH, EAST))
		var/turf/side = get_step(target_spot, direction)
		old_types += side.type
		lava += side.ChangeTurf(/turf/open/lava/smooth, flags = CHANGETURF_INHERIT_AIR)
	swing_by_hand(user, seal)
	var/crossed_lava = length(probe.visited & lava)
	var/turf/guard_spot = get_turf(guard)
	probe.UnregisterSignal(guard, COMSIG_MOVABLE_MOVED)
	for(var/index in 1 to length(lava))
		var/turf/side = lava[index]
		side.ChangeTurf(old_types[index], flags = CHANGETURF_INHERIT_AIR)
	TEST_ASSERT_EQUAL(seal.loc, target_spot, "Печать повернулась по диагонали.")
	TEST_ASSERT(!crossed_lava, "Печать не протаскивает врага через лаву на углу диагонали.")
	TEST_ASSERT_EQUAL(guard_spot, target_spot, "Враг остался в клетке печати.")
	TEST_ASSERT(knowledge.held_by_seals(guard), "Неоттолкнутого врага держит повёрнутая печать.")

/// Засов: Метка запирает комнату на 10 секунд, свой запертый шлюз пропускает еретика насквозь и остаётся на болтах, экипаж - нет, заваренный или закрытый пожарным - никого; Замок на руках раз в 30 секунд.
/datum/unit_test/heretic_lock_subpath_bolt/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_lock_palm(origin)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/lock_release)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/obj/machinery/door/airlock/door = allocate(/obj/machinery/door/airlock, get_step(origin, EAST))
	var/turf/beyond = get_step(get_turf(door), EAST)
	TEST_ASSERT(knowledge.hold_bolts(door, 20 SECONDS), "Шлюз на болтах силы Замка.")
	user.Move(get_turf(door), EAST)
	TEST_ASSERT_EQUAL(get_turf(user), origin, "Без Засова свой запертый шлюз не пропускает.")
	TEST_ASSERT_EQUAL(knowledge.room_bolt_time(), HERETIC_LOCK_ROOM_BOLT_TIME, "Без Засова комната заперта на 6 секунд.")
	TEST_ASSERT_NULL(heretic.choose_subpath(user, HERETIC_SUBPATH_LOCK_BOLT), "Засов выбран.")
	var/bolt_timer = knowledge.grasp_bolts[door]
	user.Move(get_turf(door), EAST)
	TEST_ASSERT_EQUAL(get_turf(user), beyond, "Свой запертый шлюз пропускает еретика на клетку за собой.")
	TEST_ASSERT(door.locked && door.density, "Шлюз за спиной по-прежнему закрыт на болты.")
	TEST_ASSERT_EQUAL(knowledge.grasp_bolts[door], bolt_timer, "Таймер болтов не сбит проходом.")
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, origin)
	crew.Move(get_turf(door), EAST)
	TEST_ASSERT_EQUAL(get_turf(crew), origin, "Экипаж в запертый шлюз не проходит.")
	user.Move(get_turf(door), WEST)
	TEST_ASSERT_EQUAL(get_turf(user), beyond, "Занятая клетка за шлюзом не пускает еретика.")
	door.unbolt()
	TEST_ASSERT(!(door in knowledge.grasp_bolts), "Поднятые чужой рукой болты больше не свои.")
	door.bolt()
	crew.forceMove(get_step(origin, WEST))
	user.Move(get_turf(door), WEST)
	TEST_ASSERT_EQUAL(get_turf(user), beyond, "Чужие болты еретика не пропускают.")
	door.unbolt()
	TEST_ASSERT_EQUAL(knowledge.room_bolt_time(), 10 SECONDS, "С Засовом комната заперта на 10 секунд.")
	TEST_ASSERT(knowledge.slam_room_door(door), "Шлюз комнаты опускает болты.")
	TEST_ASSERT(abs(timeleft(knowledge.grasp_bolts[door]) - 10 SECONDS) <= world.tick_lag, "Болты комнаты держатся 10 секунд.")
	TEST_ASSERT_EQUAL(knowledge.shackles_cooldown(), 30 SECONDS, "С Засовом Замок на руках раз в 30 секунд.")
	user.forceMove(origin)
	door.welded = TRUE
	user.Move(get_turf(door), EAST)
	TEST_ASSERT_EQUAL(get_turf(user), origin, "Заваренный шлюз Засов не пропускает.")
	door.welded = FALSE
	var/obj/machinery/door/firedoor/closed/firedoor = allocate(/obj/machinery/door/firedoor/closed, get_turf(door))
	TEST_ASSERT(firedoor.density, "Пожарный шлюз в проёме закрыт.")
	user.Move(get_turf(door), EAST)
	TEST_ASSERT_EQUAL(get_turf(user), origin, "Закрытый пожарный шлюз в проёме Засов не пропускает.")
	TEST_ASSERT_NULL(knowledge.bolt_pass_landing(user, door), "Бамп в сам шлюз при закрытом пожарном тоже не пропускает.")
	qdel(firedoor)
	user.Move(get_turf(door), EAST)
	TEST_ASSERT_EQUAL(get_turf(user), beyond, "Без сварки и пожарного шлюза Засов снова пропускает.")

/// Отмычка: ключ от Ладони раз в 10 секунд, консоль открыта 2 минуты, порогов 6, ключ ведёт к порогу на другом этаже станции, но не с уровня вне станции.
/datum/unit_test/heretic_lock_subpath_pick/Run()
	var/list/fixture = allocate_lock_door_passage()
	var/datum/antagonist/heretic/heretic = fixture["heretic"]
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = fixture["knowledge"]
	var/obj/item/heretic_path_relic/lock_key/key = fixture["key"]
	var/obj/machinery/door/airlock/entry = fixture["entry"]
	var/turf/origin = fixture["origin"]
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/lock_release)
	var/turf/deck = free_station_deck()
	TEST_ASSERT_NOTNULL(deck, "На станции есть свободный пол.")
	TEST_ASSERT(deck.z != origin.z, "Станция на другом уровне.")
	var/datum/heretic_test_station_level/station_mark = new(origin.z)
	allocated += station_mark
	var/obj/machinery/door/airlock/far_door = allocate(/obj/machinery/door/airlock, deck)
	TEST_ASSERT(knowledge.mark_door(user, far_door), "Шлюз на станции помечен: [knowledge.grasp_failure_reason]")
	TEST_ASSERT(!(far_door in knowledge.door_exits(user, entry)), "Без Отмычки порог на другом этаже не предлагается.")
	TEST_ASSERT_EQUAL(knowledge.door_limit(), HERETIC_LOCK_DOOR_LIMIT, "Без Отмычки порогов до 4.")
	TEST_ASSERT_NULL(heretic.choose_subpath(user, HERETIC_SUBPATH_LOCK_PICK), "Отмычка выбрана.")
	TEST_ASSERT_EQUAL(knowledge.door_limit(), 6, "С Отмычкой порогов до 6.")
	TEST_ASSERT(findtext(knowledge.combat_resource_state(), "из 6"), "Значок называет предел 6: [knowledge.combat_resource_state()]")
	TEST_ASSERT_EQUAL(knowledge.console_time(), 2 MINUTES, "С Отмычкой консоль открыта 2 минуты.")
	var/obj/machinery/computer/secure_data/console = allocate(/obj/machinery/computer/secure_data, locate(origin.x, origin.y + 2, origin.z))
	COOLDOWN_RESET(knowledge, resource_harvest)
	var/keys_before = knowledge.combat_resource
	TEST_ASSERT(knowledge.unlock_console(console, user), "Консоль отперта.")
	var/datum/component/heretic_lock_unlocked/unlocked = console.GetComponent(/datum/component/heretic_lock_unlocked)
	TEST_ASSERT(abs(timeleft(unlocked?.relock_timer) - 2 MINUTES) <= world.tick_lag, "Консоль открыта 2 минуты.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, keys_before + 1, "Консоль дала ключ.")
	TEST_ASSERT(!knowledge.harvest_key(), "Второй ключ сразу не идёт.")
	TEST_ASSERT(abs(COOLDOWN_TIMELEFT(knowledge, resource_harvest) - 10 SECONDS) <= world.tick_lag, "С Отмычкой ключ раз в 10 секунд.")
	qdel(unlocked)
	TEST_ASSERT(far_door in knowledge.door_exits(user, entry), "С Отмычкой порог на другом этаже станции предлагается.")
	knowledge.combat_resource = 2
	TEST_ASSERT(key.door_passage(user, entry, far_door), "Ключ ведёт на другой этаж: [key.passage_failure]")
	TEST_ASSERT_EQUAL(get_turf(user), deck, "Еретик вышел из порога на станции.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 1, "Переход стоит 1 ключ.")
	user.forceMove(origin)
	user.put_in_hands(key)
	allocated -= station_mark
	qdel(station_mark)
	TEST_ASSERT(!(far_door in knowledge.door_exits(user, entry)), "С уровня вне станции Отмычка на станцию не ведёт.")

/// Створ: печать раз в 5 секунд, Размыкание бьёт на 40 и отбрасывает от печати; в крепкой хватке печать встаёт под держащим, рвёт хватку и отталкивает его за 1 ключ.
/datum/unit_test/heretic_lock_subpath_gate/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_lock_palm(origin)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/lock_release)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/obj/effect/proc_holder/spell/pointed/heretic_lock/seal/seal_spell = knowledge.seal_spell
	var/mob/living/carbon/human/grabber = allocate(/mob/living/carbon/human, get_step(origin, NORTH))
	grabber.start_pulling(user)
	user.grippedby(grabber)
	grabber.setGrabState(GRAB_AGGRESSIVE)
	TEST_ASSERT(user.pulledby == grabber && grabber.grab_state >= GRAB_AGGRESSIVE, "Еретик в крепкой хватке.")
	TEST_ASSERT(!seal_spell.can_cast(user, FALSE, TRUE), "Без Створа печать в хватке не ставится.")
	TEST_ASSERT_NULL(heretic.choose_subpath(user, HERETIC_SUBPATH_LOCK_GATE), "Створ выбран.")
	TEST_ASSERT(seal_spell.can_cast(user, FALSE, TRUE), "Со Створом печать ставится и в крепкой хватке.")
	TEST_ASSERT(!seal_spell.can_target(get_step(origin, EAST), user, TRUE), "В хватке печать встаёт только под держащим.")
	TEST_ASSERT(seal_spell.can_target(grabber, user, TRUE), "Держащий - годная цель печати.")
	heretic.ascended = TRUE
	TEST_ASSERT_NULL(knowledge.gate_grabber(user), "Вознёсшемуся хватка не мешает - Створ её не трогает.")
	TEST_ASSERT(seal_spell.can_target(get_step(origin, EAST), user, TRUE), "Вознёсшийся в хватке ставит печать куда угодно: [seal_spell.heretic_failure_reason]")
	heretic.ascended = FALSE
	var/turf/grab_spot = get_turf(grabber)
	knowledge.combat_resource = 2
	seal_spell.cast(list(grabber), user)
	TEST_ASSERT(locate(/obj/structure/heretic_lock_seal) in grab_spot, "Печать встала на клетке держащего.")
	TEST_ASSERT_NULL(user.pulledby, "Хватка разорвана.")
	TEST_ASSERT(get_turf(grabber) != grab_spot, "Держащего оттолкнуло с печати.")
	TEST_ASSERT_EQUAL(knowledge.combat_resource, 1, "Печать в хватке стоит 1 ключ.")
	TEST_ASSERT_EQUAL(seal_spell.charge_max, HERETIC_LOCK_GATE_SEAL_COOLDOWN, "Со Створом печать раз в 5 секунд.")
	qdel(locate(/obj/structure/heretic_lock_seal) in grab_spot)
	var/turf/seal_spot = get_step(origin, EAST)
	TEST_ASSERT_NOTNULL(knowledge.create_seal(seal_spot, user), "Печать для Размыкания.")
	var/turf/victim_spot = get_step(seal_spot, EAST)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, victim_spot)
	TEST_ASSERT(knowledge.release_seals(user), "Печать разомкнута.")
	TEST_ASSERT(abs(victim.getBruteLoss() - 40) < DAMAGE_PRECISION, "Со Створом Размыкание бьёт на 40: [victim.getBruteLoss()].")
	TEST_ASSERT_EQUAL(get_turf(victim), get_step(victim_spot, EAST), "Размыкание отбросило цель от печати.")
