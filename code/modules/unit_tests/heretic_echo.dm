/// Отмеченные клетки остаются на месте, а выход с них до удара позволяет уклониться.
/datum/unit_test/heretic_echo_telegraph_and_dodge/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST)
	var/datum/antagonist/heretic/heretic = allocate_heretic(center)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/staying = allocate(/mob/living/carbon/human, get_step(center, EAST))
	var/mob/living/dodging = allocate(/mob/living/carbon/human, get_step(center, NORTH))
	TEST_ASSERT(echo.release(user), "Начального резонанса хватает на первую волну.")
	TEST_ASSERT_EQUAL(echo.combat_resource, initial(echo.combat_resource), "Первый удар возвращает потраченную единицу резонанса.")
	TEST_ASSERT(abs(staying.getBruteLoss() - 12) <= DAMAGE_PRECISION, "Сплошная первая волна поражает цель сразу.")
	TEST_ASSERT_EQUAL(length(echo.attacks), 1, "Волна хранится как одна отложенная атака.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	TEST_ASSERT(length(attack.warnings), "Каждая запланированная волна имеет видимое предупреждение.")
	var/list/warnings = attack.warnings.Copy()
	dodging.forceMove(get_step(center, NORTHEAST))
	user.forceMove(get_step(center, SOUTHWEST))
	attack.resolve()
	TEST_ASSERT(abs(staying.getBruteLoss() - 36) <= DAMAGE_PRECISION, "Оставшийся на прежней клетке получает первый удар и сильный повтор.")
	TEST_ASSERT(abs(dodging.getBruteLoss() - 12) <= DAMAGE_PRECISION, "Ушедший на диагональ избегает сильного повтора.")
	TEST_ASSERT_EQUAL(user.getBruteLoss(), 0, "Собственная волна не ранит создателя.")
	TEST_ASSERT(QDELETED(attack), "Одиночная волна освобождает отложенную атаку.")
	TEST_ASSERT_EQUAL(length(echo.attacks), 0, "Завершённая волна освобождает место в лимите.")
	for(var/obj/effect/warning as anything in warnings)
		TEST_ASSERT(QDELETED(warning), "Завершённая волна удаляет предупреждения.")

/// Новая преграда останавливает уже подготовленную волну.
/datum/unit_test/heretic_echo_closing_obstacle/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST)
	var/datum/antagonist/heretic/heretic = allocate_heretic(center)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(get_step(center, EAST), EAST))
	TEST_ASSERT(echo.release(user), "Волна проходит по изначально свободной линии.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	var/obj/structure/closet/crate/blocker = allocate(/obj/structure/closet/crate, get_step(center, EAST))
	TEST_ASSERT(blocker.density, "Закрытый ящик перекрывает линию.")
	attack.resolve()
	TEST_ASSERT(abs(victim.getBruteLoss() - 12) <= DAMAGE_PRECISION, "Закрытая после первого удара линия блокирует сильный повтор.")
	TEST_ASSERT(abs(victim.getStaminaLoss() - 10) <= DAMAGE_PRECISION, "Преграда блокирует урон выносливости повторного такта.")

/// Открытая после предупреждения линия не добавляет в удар непомеченные клетки.
/datum/unit_test/heretic_echo_opening_obstacle/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST)
	var/datum/antagonist/heretic/heretic = allocate_heretic(center)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(get_step(center, EAST), EAST))
	var/obj/structure/closet/crate/blocker = allocate(/obj/structure/closet/crate, get_step(center, EAST))
	TEST_ASSERT(echo.release(user), "Преграда в одной стороне не отменяет всю волну.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	qdel(blocker)
	attack.resolve()
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "Открытие линии не превращает безопасную клетку в непредупреждённый удар.")

/// Волна пропускает союзников и закрытые контейнеры, тратя один заряд антимагии на цель.
/datum/unit_test/heretic_echo_target_protection/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST)
	var/datum/antagonist/heretic/heretic = allocate_heretic(center)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/protected = allocate(/mob/living/carbon/human, get_step(center, EAST))
	var/datum/component/anti_magic/protection = protected.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 5)
	var/datum/antagonist/heretic/ally = allocate_heretic(get_step(center, WEST))
	var/obj/structure/closet/closet = allocate(/obj/structure/closet, get_step(center, SOUTH))
	var/mob/living/hidden = allocate(/mob/living/carbon/human, closet)
	var/mob/living/dead = allocate(/mob/living/carbon/human, get_step(center, NORTH))
	dead.stat = DEAD
	TEST_ASSERT(echo.release(user), "Волна может быть подготовлена рядом с защищёнными целями.")
	TEST_ASSERT_EQUAL(protection.charges, 4, "Первая волна тратит один заряд; предупреждение повтора не тратит следующий.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	attack.resolve()
	TEST_ASSERT_EQUAL(protected.getBruteLoss(), 0, "Антимагия блокирует ушибы.")
	TEST_ASSERT_EQUAL(protected.getStaminaLoss(), 0, "Антимагия блокирует урон выносливости.")
	TEST_ASSERT_EQUAL(protection.charges, 3, "Каждый из двух тактов расходует ровно один заряд.")
	TEST_ASSERT_EQUAL(ally.owner.current.getBruteLoss(), 0, "Другой еретик защищён от волны.")
	TEST_ASSERT_EQUAL(hidden.getBruteLoss(), 0, "Волна не поражает содержимое контейнера.")
	TEST_ASSERT_EQUAL(dead.getBruteLoss(), 0, "Волна не атакует трупы.")

/// Сервер отвергает неизученные способности, чужое тело и расход отсутствующего резонанса.
/// Значок резонанса не говорит о лире и Крещендо раньше, чем они изучены.
/datum/unit_test/heretic_echo_resource_state_follows_knowledge/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/state = echo.combat_resource_state()
	TEST_ASSERT(findtext(state, "Прослушек: 0 из [HERETIC_ECHO_TAP_LIMIT]"), "С начала пути значок считает прослушки: [state]")
	TEST_ASSERT(!findtext(state, "Рисунок повторов") && !findtext(state, "Резонаторов") && !findtext(state, "лиры"), "Без лиры значок молчит о рисунке и резонаторах: [state]")
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_fork)
	state = echo.combat_resource_state()
	TEST_ASSERT(findtext(state, "Рисунок повторов: крест") && findtext(state, "Резонаторов: 0 из"), "С лирой значок называет рисунок и резонаторы: [state]")
	TEST_ASSERT(!findtext(state, "Выберите свой резонатор"), "Без Крещендо выбирать резонатор незачем: [state]")
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_crescendo)
	state = echo.combat_resource_state()
	TEST_ASSERT(findtext(state, "Выберите свой резонатор"), "С Крещендо значок подсказывает выбор резонатора: [state]")

/datum/unit_test/heretic_echo_authority/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/stranger = allocate(/mob/living/carbon/human, get_step(user, NORTH))
	var/turf/target = get_step(user, EAST)
	TEST_ASSERT(!echo.can_use(stranger), "Чужое тело не владеет знанием.")
	TEST_ASSERT(!echo.release(stranger), "Чужое тело не расходует резонанс владельца.")
	TEST_ASSERT(!echo.lullaby(user, stranger), "Нельзя вызвать неизученную Колыбельную напрямую.")
	TEST_ASSERT(!echo.create_resonator(user, target), "Без лиры резонатор не создаётся.")
	TEST_ASSERT(!echo.hush(user), "Нельзя вызвать неизученную Тишину напрямую.")
	TEST_ASSERT(!echo.fake_voice(user, null, "Капитан", "Проверка."), "Нельзя вызвать неизученный Чужой голос напрямую.")
	TEST_ASSERT(!echo.crescendo(user, target), "Нельзя вызвать неизученное Крещендо напрямую.")
	TEST_ASSERT(!echo.final_chorus(user), "Финал недоступен до вознесения.")
	TEST_ASSERT_EQUAL(echo.combat_resource, initial(echo.combat_resource), "Отказы сохраняют начальный запас.")
	echo.combat_resource = 0
	TEST_ASSERT(!echo.release(user), "Волна требует доступного резонанса.")
	TEST_ASSERT_EQUAL(length(echo.attacks), 0, "Отказы не оставляют запланированных атак.")
	TEST_ASSERT_EQUAL(length(echo.resonators), 0, "Отказы не оставляют резонаторов.")

/// Резонаторы ограничены количеством и разрушаются нулевым жезлом.
/datum/unit_test/heretic_echo_resonator_limits/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST)
	var/datum/antagonist/heretic/heretic = allocate_heretic(center)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_fork)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	echo.combat_resource = 4
	TEST_ASSERT(echo.create_resonator(user, get_step(center, EAST)), "Первый резонатор создаётся рядом.")
	TEST_ASSERT(echo.create_resonator(user, get_step(center, WEST)), "Второй резонатор создаётся рядом.")
	TEST_ASSERT_EQUAL(length(echo.resonators), 2, "Одновременно поддерживаются два резонатора.")
	var/resource_before = echo.combat_resource
	TEST_ASSERT(!echo.create_resonator(user, get_step(center, NORTH)), "Третий резонатор не обходит лимит.")
	TEST_ASSERT_EQUAL(echo.combat_resource, resource_before, "Отказ по лимиту не расходует резонанс.")
	var/obj/structure/heretic_echo_resonator/resonator = echo.resonators[1]
	var/obj/item/nullrod/nullrod = allocate(/obj/item/nullrod, user)
	resonator.attackby(nullrod, user)
	TEST_ASSERT(QDELETED(resonator), "Прикосновение нулевого жезла уничтожает резонатор.")
	TEST_ASSERT_EQUAL(length(echo.resonators), 1, "Разрушение освобождает место в лимите.")
	TEST_ASSERT(echo.create_resonator(user, get_step(center, NORTH)), "После разрушения можно создать новый резонатор.")

/// Перекрывающиеся отголоски не умножают урон и расход антимагии одного залпа.
/datum/unit_test/heretic_echo_overlapping_resonators/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST)
	var/datum/antagonist/heretic/heretic = allocate_heretic(center)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_fork)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	echo.combat_resource = 4
	TEST_ASSERT(echo.create_resonator(user, get_step(center, EAST)), "Первая точка повтора создана.")
	TEST_ASSERT(echo.create_resonator(user, get_step(center, WEST)), "Вторая точка повтора создана.")
	var/mob/living/protected = allocate(/mob/living/carbon/human, center)
	var/datum/component/anti_magic/protection = protected.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 5)
	var/mob/living/victim = allocate(/mob/living/carbon/human, center)
	TEST_ASSERT(echo.release(user), "Один залп захватывает прямую волну и повторы резонаторов.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	attack.resolve()
	TEST_ASSERT_EQUAL(protection.charges, 3, "Три перекрывающиеся зоны повтора расходуют один заряд после заряда первой волны.")
	TEST_ASSERT_EQUAL(protected.getBruteLoss(), 0, "Все составляющие залпа заблокированы одной проверкой защиты.")
	TEST_ASSERT(abs(victim.getBruteLoss() - 36) <= DAMAGE_PRECISION, "Первый удар и повтор наносят 36; перекрытия повторов не складываются.")

/// Смена тела удаляет старые волны и конструкции, сохраняя прогресс знания.
/datum/unit_test/heretic_echo_body_transfer_cleanup/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	var/mob/living/user = heretic.owner.current
	heretic.apply_innate_effects(user)
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_fork)
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	echo.combat_resource = 4
	TEST_ASSERT(echo.create_resonator(user, get_step(user, EAST)), "Прежнее тело создаёт резонатор.")
	TEST_ASSERT(echo.release(user), "Прежнее тело готовит волну.")
	var/obj/structure/heretic_echo_resonator/resonator = echo.resonators[1]
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	var/list/warnings = attack.warnings.Copy()
	var/obj/effect/proc_holder/spell/old_power = echo.combat_power
	var/old_generation = echo.echo_generation
	var/mob/living/carbon/human/new_body = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
	heretic.owner.transfer_to(new_body, TRUE)
	TEST_ASSERT_EQUAL(echo.echo_body, new_body, "Знание следует за разумом в новое тело.")
	TEST_ASSERT(echo.echo_generation > old_generation, "Смена тела инвалидирует старую последовательность атак.")
	TEST_ASSERT(QDELETED(resonator) && QDELETED(attack), "Прежние конструкции и атаки удалены.")
	TEST_ASSERT(QDELETED(old_power), "Способность прежнего тела удалена.")
	TEST_ASSERT(echo.combat_power && echo.combat_power != old_power, "Новое тело получает собственный экземпляр способности.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 2, "Смена тела не восстанавливает потраченный резонанс.")
	for(var/obj/effect/warning as anything in warnings)
		TEST_ASSERT(QDELETED(warning), "Предупреждения прежнего тела также удалены.")
	echo.gain_combat_resource()
	TEST_ASSERT(echo.release(new_body), "После перехода можно подготовить новую волну.")
	var/datum/heretic_echo_attack/new_attack = echo.attacks[1]
	qdel(heretic)
	TEST_ASSERT(QDELETED(new_attack), "Удаление роли останавливает волну нового тела.")

/// Смерть снимает эффекты с жертвы, гасит резонаторы и обнуляет запас.
/datum/unit_test/heretic_echo_death_cleanup/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_grasp)
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_mark)
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_fork)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/datum/eldritch_knowledge/echo_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/echo_grasp)
	var/datum/eldritch_knowledge/echo_mark/mark = heretic.get_knowledge(/datum/eldritch_knowledge/echo_mark)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	TEST_ASSERT(grasp.on_mansus_grasp(victim, user, TRUE, null), "Хватка оставляет остаточный звон.")
	TEST_ASSERT(mark.on_mansus_grasp(victim, user, TRUE, null), "Хватка оставляет метку.")
	TEST_ASSERT(length(echo.ringing) && length(echo.marks), "Знание отслеживает эффекты жертвы.")
	var/list/effects = echo.ringing + echo.marks
	TEST_ASSERT(echo.create_resonator(user, get_step(user, NORTH)), "До смерти создан резонатор.")
	TEST_ASSERT(echo.release(user), "До смерти подготовлен удар.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	var/obj/structure/heretic_echo_resonator/resonator = echo.resonators[1]
	user.stat = DEAD
	echo.on_death(user)
	TEST_ASSERT(QDELETED(attack) && QDELETED(resonator), "Смерть немедленно останавливает атаки и конструкции.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 0, "Смерть обнуляет резонанс.")
	TEST_ASSERT_EQUAL(length(echo.ringing) + length(echo.marks), 0, "Смерть освобождает списки эффектов.")
	for(var/datum/status_effect/effect as anything in effects)
		TEST_ASSERT(QDELETED(effect), "Каждый эффект умершего источника снят с жертвы.")

/// Настоящий таймер проводит удар после предупреждения и освобождает свои эффекты.
/datum/unit_test/heretic_echo_timer/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	victim.anchored = TRUE
	TEST_ASSERT(echo.release(user), "Волна запускается обычным игровым вызовом.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	var/list/warnings = attack.warnings.Copy()
	TEST_ASSERT(abs(victim.getBruteLoss() - 12) <= DAMAGE_PRECISION, "Первый такт ударяет сразу, пока сильный повтор ещё предупреждает.")
	TEST_ASSERT(wait_for_qdeleted(attack, 4 SECONDS), "Настоящий таймер завершает одиночный удар.")
	TEST_ASSERT(abs(victim.getBruteLoss() - 36) <= DAMAGE_PRECISION, "Таймер действительно добавляет сильный повтор к первому удару.")
	TEST_ASSERT_EQUAL(length(echo.attacks), 0, "В списке не остаётся завершённая атака.")
	for(var/obj/effect/warning as anything in warnings)
		TEST_ASSERT(QDELETED(warning), "Таймер снимает предупреждения после удара.")

/// Незавершённые атаки имеют общий предел, а освобождение слота допускает новый залп.
/datum/unit_test/heretic_echo_pending_limit/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	for(var/attack_index in 1 to 4)
		echo.gain_combat_resource()
		TEST_ASSERT(echo.release(user), "В пределах лимита можно подготовить очередную волну.")
	echo.gain_combat_resource()
	var/resource_before = echo.combat_resource
	TEST_ASSERT(!echo.release(user), "Пятая незавершённая атака отклоняется.")
	TEST_ASSERT_EQUAL(echo.combat_resource, resource_before, "Отказ по лимиту не списывает резонанс.")
	TEST_ASSERT_EQUAL(length(echo.attacks), 4, "Отклонённая атака не оставляет таймер или слот.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	attack.resolve()
	TEST_ASSERT(echo.release(user), "Завершённый залп освобождает место для следующего.")

/// Хватка, настоящее попадание и детонация метки пополняют запас без сбора на промахе.
/datum/unit_test/heretic_echo_blade_mark_cycle/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	for(var/knowledge in list(/datum/eldritch_knowledge/base_echo, /datum/eldritch_knowledge/echo_grasp, /datum/eldritch_knowledge/echo_mark))
		heretic.gain_knowledge(knowledge)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/datum/eldritch_knowledge/echo_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/echo_grasp)
	var/datum/eldritch_knowledge/echo_mark/mark = heretic.get_knowledge(/datum/eldritch_knowledge/echo_mark)
	var/obj/item/melee/sickly_blade/echo/blade = allocate(/obj/item/melee/sickly_blade/echo)
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	echo.combat_resource = 0
	TEST_ASSERT(grasp.on_mansus_grasp(victim, user, TRUE, null), "Хватка попадает по противнику.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 2, "Первая хватка даёт две единицы.")
	grasp.on_mansus_grasp(victim, user, TRUE, null)
	TEST_ASSERT_EQUAL(echo.combat_resource, 2, "Повторная хватка в тот же момент не обходит задержку сбора.")
	TEST_ASSERT(mark.on_mansus_grasp(victim, user, TRUE, null), "Хватка оставляет метку.")
	blade.afterattack(victim, user, TRUE, null)
	TEST_ASSERT_EQUAL(echo.combat_resource, 2, "afterattack без ранения не собирает ресурс.")
	user.a_intent = INTENT_HARM
	blade.attack(victim, user)
	TEST_ASSERT_EQUAL(echo.combat_resource, 4, "Настоящее попадание и активация метки дают по единице.")
	TEST_ASSERT(!victim.has_status_effect(/datum/status_effect/eldritch/echo), "Клинок активирует метку своего пути.")
	TEST_ASSERT_EQUAL(length(echo.attacks), 1, "Метка готовит отдельный избегаемый повтор.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	var/damage_after_melee = victim.getBruteLoss()
	victim.forceMove(get_step(get_step(victim, NORTH), NORTH))
	attack.resolve()
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), damage_after_melee, "Уход с отмеченного места позволяет избежать повторного удара метки.")

/// Камертон меняет будущий рисунок, сохраняя уже показанное предупреждение.
/datum/unit_test/heretic_echo_fork_pattern/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST)
	var/datum/antagonist/heretic/heretic = allocate_heretic(center)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_fork)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/datum/eldritch_knowledge/echo_fork/recipe = heretic.get_knowledge(/datum/eldritch_knowledge/echo_fork)
	TEST_ASSERT(recipe.on_finished_recipe(user, list(), center), "Обряд создаёт личный камертон.")
	var/obj/item/heretic_path_relic/echo_fork/fork = recipe.new_path_relic_ref.resolve()
	allocated += fork
	TEST_ASSERT(!recipe.on_finished_recipe(user, list(), center), "Второй камертон недоступен, пока существует первый.")
	TEST_ASSERT(!fork.retune(user), "Камертон на полу не переключает рисунок.")
	user.put_in_hands(fork)
	TEST_ASSERT(echo.release(user), "До настройки подготовлен крест.")
	var/datum/heretic_echo_attack/first_attack = echo.attacks[1]
	var/list/old_warnings = first_attack.warnings.Copy()
	TEST_ASSERT(fork.retune(user), "Создатель переключает рисунок в руке.")
	TEST_ASSERT(echo.diagonal_echo, "Новый рисунок идёт по диагоналям.")
	TEST_ASSERT(!fork.retune(user), "Повторная настройка ограничена перезарядкой.")
	TEST_ASSERT_EQUAL(length(first_attack.warnings - old_warnings), 0, "Старая волна сохраняет свои предупреждения.")
	var/mob/living/cardinal = allocate(/mob/living/carbon/human, get_step(center, EAST))
	var/mob/living/diagonal = allocate(/mob/living/carbon/human, get_step(center, NORTHEAST))
	first_attack.resolve()
	TEST_ASSERT(cardinal.getBruteLoss() > 0 && diagonal.getBruteLoss() == 0, "Первая волна остаётся крестом после настройки.")
	echo.gain_combat_resource()
	var/cardinal_damage = cardinal.getBruteLoss()
	TEST_ASSERT(echo.release(user), "Следующая волна использует новый рисунок.")
	var/datum/heretic_echo_attack/second_attack = echo.attacks[1]
	second_attack.resolve()
	TEST_ASSERT(abs(diagonal.getBruteLoss() - 36) <= DAMAGE_PRECISION, "После настройки диагональная цель получает и первую волну, и сильный повтор.")
	TEST_ASSERT(abs(cardinal.getBruteLoss() - cardinal_damage - 12) <= DAMAGE_PRECISION, "После настройки сплошной первый такт остаётся, но диагональный повтор не поражает прежний крест.")
	var/datum/antagonist/heretic/other = allocate_heretic(get_step(center, SOUTH))
	other.selected_path = PATH_ECHO
	other.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	other.gain_knowledge(/datum/eldritch_knowledge/echo_fork)
	user.dropItemToGround(fork, TRUE)
	other.owner.current.put_in_hands(fork)
	COOLDOWN_RESET(fork, relic_cooldown)
	TEST_ASSERT(!fork.retune(other.owner.current), "Другой еретик не настраивает чужой камертон.")

/// Удержанный повтор сохраняет рисунок, заново предупреждает и не продолжает диссонанс.
/datum/unit_test/heretic_echo_held_repeat/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST)
	var/datum/antagonist/heretic/heretic = allocate_heretic(center)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_fork)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/datum/eldritch_knowledge/echo_fork/recipe = heretic.get_knowledge(/datum/eldritch_knowledge/echo_fork)
	TEST_ASSERT(recipe.on_finished_recipe(user, list(), center), "Обряд создаёт лиру.")
	var/obj/item/heretic_path_relic/echo_fork/fork = recipe.new_path_relic_ref.resolve()
	allocated += fork
	TEST_ASSERT(!fork.hold_echo(user), "Лира на полу не готовит удержание.")
	var/datum/action/item_action/heretic_echo_hold/button = locate() in fork.actions
	TEST_ASSERT_NOTNULL(button, "У лиры своя кнопка удержания.")
	TEST_ASSERT(button.button_icon_state in icon_states(button.icon_icon), "Значок кнопки нарисован: [button.button_icon_state].")
	TEST_ASSERT_EQUAL(button.button_icon_state, "echo_hold_ready", "Кнопка показывает готовую лиру.")
	user.put_in_hands(fork)
	TEST_ASSERT(!fork.AltClick(user) && !echo.hold_next_repeat, "Alt-клик больше не готовит удержание.")
	TEST_ASSERT(fork.ui_action_click(user, button), "Кнопка готовит задержку следующего повтора.")
	TEST_ASSERT_EQUAL(button.button_icon_state, "echo_hold_armed", "Кнопка показывает подготовленное удержание.")
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(center, EAST))
	TEST_ASSERT(echo.release(user), "Последний удар запускается с удержанием.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	TEST_ASSERT(attack.held && !echo.hold_next_repeat, "Удержание применяется только к одному повтору.")
	TEST_ASSERT_EQUAL(button.button_icon_state, "echo_hold_held", "Пока звук держится, кнопка показывает удержание.")
	TEST_ASSERT(abs(victim.getBruteLoss() - 12) <= DAMAGE_PRECISION, "Первая волна всё равно наносит немедленный урон.")
	TEST_ASSERT(!attack.resolve(), "Удержанный повтор нельзя выпустить без нового предупреждения.")
	TEST_ASSERT(fork.ui_action_click(user, button), "Выпуск доступен во время перезарядки настройки.")
	TEST_ASSERT(!attack.held && length(attack.warnings), "Выпуск снова показывает предупреждение.")
	TEST_ASSERT_EQUAL(button.button_icon_state, "echo_hold_ready", "Выпущенный звук возвращает кнопку в готовность.")
	TEST_ASSERT(abs(victim.getBruteLoss() - 12) <= DAMAGE_PRECISION, "Само отпускание не наносит урона.")
	attack.resolve()
	TEST_ASSERT(abs(victim.getBruteLoss() - 36) <= DAMAGE_PRECISION, "Задержка сохраняет исходный урон двух волн.")
	TEST_ASSERT(!victim.has_status_effect(/datum/status_effect/heretic_echo_dissonance), "Задержанный такт не продлевает контроль первой волны.")
	COOLDOWN_RESET(fork, relic_cooldown)
	TEST_ASSERT(fork.hold_echo(user) && echo.release(user), "Можно подготовить следующий задержанный повтор.")
	var/datum/heretic_echo_attack/pending = echo.attacks[1]
	TEST_ASSERT_EQUAL(button.button_icon_state, "echo_hold_held", "Новое удержание снова видно на кнопке.")
	qdel(recipe)
	TEST_ASSERT(QDELETED(pending), "Потеря лиры как знания отменяет удержанный звук.")
	TEST_ASSERT(!echo.hold_next_repeat, "Потеря знания очищает подготовку.")
	TEST_ASSERT_EQUAL(button.button_icon_state, "echo_hold_ready", "Отменённое удержание снимается с кнопки.")

/// Удержание само заканчивается и всё равно оставляет время на уклонение.
/datum/unit_test/heretic_echo_held_timer/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	echo.hold_next_repeat = TRUE
	TEST_ASSERT(echo.release(user), "Подготавливается задержанный повтор.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	var/datum/weakref/attack_ref = WEAKREF(attack)
	sleep(3.1 SECONDS)
	attack = attack_ref.resolve()
	TEST_ASSERT(attack && !attack.held && length(attack.warnings), "Через три секунды таймер выпускает новое предупреждение.")
	TEST_ASSERT(wait_for_qdeleted(attack, 2 SECONDS), "Предупреждённый повтор завершается своим таймером.")

/// Удержанная волна рисуется своим стейтом и звучит тоном из набора, разгон включается за своё время до выпуска.
/datum/unit_test/heretic_echo_held_spinup/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	echo.hold_next_repeat = TRUE
	TEST_ASSERT(echo.release(user), "Подготавливается задержанный повтор.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	TEST_ASSERT(attack.held && length(attack.warnings), "Задержанный повтор отмечает клетки.")
	var/list/states = icon_states('modular_bluemoon/icons/obj/heretic_echo_effects.dmi')
	TEST_ASSERT(("echo_held" in states) && ("echo_held_spinup" in states), "У удержания и разгона есть свои стейты.")
	var/list/held_visuals = attack.warnings.Copy()
	for(var/obj/effect/visual as anything in held_visuals)
		TEST_ASSERT(istype(visual, /obj/effect/temp_visual/heretic_echo/warning/held) && visual.icon_state == "echo_held", "Удержанные клетки рисуются зависшей вибрацией, а не обычным предупреждением.")
	var/spinup_left = timeleft(attack.spinup_timer)
	TEST_ASSERT(spinup_left > 0, "Разгон ждёт своего момента.")
	TEST_ASSERT(abs(timeleft(attack.release_timer) - spinup_left - HERETIC_ECHO_SPINUP_TIME) < 0.01, "Разгон начинается ровно за время своей анимации до выпуска.")
	TEST_ASSERT_EQUAL(length(GLOB.heretic_echo_hold_sounds), length(GLOB.heretic_echo_spinup_sounds), "У каждого тона удержания свой разгон.")
	TEST_ASSERT(attack.hold_voice >= 1 && attack.hold_voice <= length(GLOB.heretic_echo_hold_sounds), "Тон удержания выбран из набора.")
	for(var/sound_file in GLOB.heretic_echo_hold_sounds + GLOB.heretic_echo_spinup_sounds)
		TEST_ASSERT(isfile(sound_file), "Звуки удержания и разгона - файлы ресурсов.")
	TEST_ASSERT(attack.spin_up(), "Разгон срабатывает на удержанной волне.")
	TEST_ASSERT_NULL(attack.spinup_timer, "Сработавший разгон не держит таймер.")
	TEST_ASSERT(attack.held, "Разгон не выпускает волну раньше таймера.")
	for(var/obj/effect/visual as anything in held_visuals)
		TEST_ASSERT(visual.icon_state == "echo_held_spinup", "Перед выпуском кольца раскручиваются.")
	TEST_ASSERT(attack.release_held(), "Выпуск после разгона показывает предупреждение.")
	for(var/obj/effect/visual as anything in held_visuals)
		TEST_ASSERT(QDELETED(visual), "Выпуск убирает кольца разгона.")
	for(var/obj/effect/visual as anything in attack.warnings)
		TEST_ASSERT(visual.icon_state == "echo_warning" && !istype(visual, /obj/effect/temp_visual/heretic_echo/warning/held), "После выпуска клетки отмечает обычное предупреждение.")

/// Ранний выпуск и потеря атаки снимают таймер разгона вместе с кольцами.
/datum/unit_test/heretic_echo_held_cleanup/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	echo.combat_resource = 4
	echo.hold_next_repeat = TRUE
	TEST_ASSERT(echo.release(user), "Подготавливается задержанный повтор.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	var/spinup_id = attack.spinup_timer
	TEST_ASSERT(attack.release_held(), "Лира выпускает удержание раньше срока.")
	TEST_ASSERT_NULL(timeleft(spinup_id), "Ранний выпуск отменяет разгон.")
	TEST_ASSERT(!attack.spin_up(), "Разгон после выпуска не трогает новые предупреждения.")
	for(var/obj/effect/visual as anything in attack.warnings)
		TEST_ASSERT(visual.icon_state == "echo_warning", "Ранний выпуск сразу показывает обычное предупреждение.")
	attack.resolve()
	TEST_ASSERT(QDELETED(attack), "Выпущенный повтор завершается.")
	echo.hold_next_repeat = TRUE
	TEST_ASSERT(echo.release(user), "Снова подготавливается задержанный повтор.")
	attack = echo.attacks[1]
	spinup_id = attack.spinup_timer
	var/release_id = attack.release_timer
	var/list/held_visuals = attack.warnings.Copy()
	TEST_ASSERT(length(held_visuals), "Удержание отмечает клетки.")
	qdel(attack)
	TEST_ASSERT_NULL(timeleft(spinup_id), "Удалённая атака не оставляет таймер разгона.")
	TEST_ASSERT_NULL(timeleft(release_id), "Удалённая атака не оставляет таймер выпуска.")
	for(var/obj/effect/visual as anything in held_visuals)
		TEST_ASSERT(QDELETED(visual), "Удалённая атака убирает кольца удержания.")

/// Разрушенный после предупреждения резонатор не выпускает свой повтор.
/datum/unit_test/heretic_echo_destroyed_relay/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST)
	var/datum/antagonist/heretic/heretic = allocate_heretic(center)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_fork)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	echo.combat_resource = 4
	TEST_ASSERT(echo.create_resonator(user, get_step(center, NORTHEAST)), "Резонатор создаётся вне прямого креста.")
	var/obj/structure/heretic_echo_resonator/resonator = echo.resonators[1]
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_turf(resonator))
	TEST_ASSERT(echo.release(user), "Волна готовит повтор резонатора.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	var/warned_victim = FALSE
	for(var/obj/effect/warning as anything in attack.warnings)
		if(warning.loc == victim.loc)
			warned_victim = TRUE
	TEST_ASSERT(warned_victim, "Точка резонатора действительно была включена в предупреждение.")
	qdel(resonator)
	attack.resolve()
	TEST_ASSERT(abs(victim.getBruteLoss() - 12) <= DAMAGE_PRECISION, "Разрушение отменяет подготовленный повтор; остаётся только урон первой волны.")

/// Крещендо чередует три предупреждённых рисунка вокруг неизменной точки.
/datum/unit_test/heretic_echo_crescendo_sequence/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST)
	var/datum/antagonist/heretic/heretic = allocate_heretic(center)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_crescendo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	echo.combat_resource = 4
	TEST_ASSERT(echo.crescendo(user, center), "Крещендо запускает последовательность.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 0, "Крещендо расходует весь запас.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	var/list/warnings = attack.warnings.Copy()
	var/mob/living/victim = allocate(/mob/living/carbon/human, get_step(center, NORTHEAST))
	var/mob/living/staying = allocate(/mob/living/carbon/human, get_step(center, EAST))
	var/mob/living/outer = allocate(/mob/living/carbon/human, get_step(get_step(get_step(center, EAST), EAST), EAST))
	user.forceMove(get_step(center, SOUTHWEST))
	attack.resolve()
	TEST_ASSERT(abs(staying.getBruteLoss() - 26) < 0.001, "Оставшаяся на кресте цель получает рассчитанный урон первого такта.")
	TEST_ASSERT(abs(outer.getBruteLoss() - 26) <= DAMAGE_PRECISION, "Крещендо достигает третьей клетки первым тактом.")
	TEST_ASSERT(staying.has_status_effect(/datum/status_effect/heretic_echo_ringing), "Крещендо оставляет Остаточный звон на поражённой цели.")
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "На первом такте безопасна диагональ.")
	TEST_ASSERT_EQUAL(attack.pulse_index, 2, "После креста начинается предупреждение диагоналей.")
	for(var/obj/effect/warning as anything in warnings)
		TEST_ASSERT(QDELETED(warning), "Предыдущие предупреждения сменяются новым рисунком.")
	TEST_ASSERT(length(attack.warnings), "Второй такт имеет собственное предупреждение.")
	victim.forceMove(get_step(center, EAST))
	attack.resolve()
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "На втором такте можно уйти с диагонали на прямую.")
	TEST_ASSERT_EQUAL(attack.pulse_index, 3, "Третий такт предупреждает внешнее кольцо.")
	victim.forceMove(center)
	attack.resolve()
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "Центр безопасен от внешнего кольца.")
	TEST_ASSERT(abs(outer.getBruteLoss() - 52) <= DAMAGE_PRECISION, "Последнее кольцо Крещендо проходит по третьему радиусу.")
	TEST_ASSERT(QDELETED(attack), "Три такта завершают последовательность.")

/// Лира выбирает один узел; поздние волны сохраняют выбор и не умножают урон пересечений.
/datum/unit_test/heretic_echo_conductor/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_heretic(center)
	heretic.selected_path = PATH_ECHO
	for(var/knowledge in list(/datum/eldritch_knowledge/base_echo, /datum/eldritch_knowledge/echo_fork, /datum/eldritch_knowledge/spell/echo_crescendo))
		heretic.gain_knowledge(knowledge)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/datum/eldritch_knowledge/echo_fork/recipe = heretic.get_knowledge(/datum/eldritch_knowledge/echo_fork)
	TEST_ASSERT(recipe.on_finished_recipe(user, list(), center), "Создаётся личная лира.")
	var/obj/item/heretic_path_relic/echo_fork/fork = recipe.new_path_relic_ref.resolve()
	allocated += fork
	user.put_in_hands(fork)
	echo.combat_resource = 4
	TEST_ASSERT(echo.create_resonator(user, get_step(get_step(center, EAST), EAST)), "Первый узел размещается справа.")
	TEST_ASSERT(echo.create_resonator(user, get_step(get_step(center, NORTH), NORTH)), "Второй узел размещается сверху.")
	var/obj/structure/heretic_echo_resonator/first = echo.resonators[1]
	var/obj/structure/heretic_echo_resonator/second = echo.resonators[2]
	TEST_ASSERT(fork.afterattack(first, user, FALSE), "Лира выбирает собственный удалённый узел.")
	var/mob/living/relayed = allocate(/mob/living/carbon/human, get_step(get_step(first, EAST), EAST))
	var/mob/living/unselected = allocate(/mob/living/carbon/human, get_step(get_step(second, NORTH), NORTH))
	TEST_ASSERT(isfloorturf(relayed.loc) && isfloorturf(unselected.loc), "Обе удалённые цели остаются внутри тестовой комнаты.")
	var/mob/living/overlap = allocate(/mob/living/carbon/human, get_step(center, EAST))
	echo.combat_resource = 4
	TEST_ASSERT(echo.crescendo(user, center), "Крещендо готовит поздний повтор.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 0, "Резонатор не меняет расход Крещендо.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	TEST_ASSERT(fork.afterattack(second, user, FALSE), "Можно выбрать другой узел для следующего заклинания.")
	attack.resolve()
	TEST_ASSERT(abs(relayed.getBruteLoss() - 26) <= DAMAGE_PRECISION, "Уже предупреждённая волна звучит у первоначального узла.")
	TEST_ASSERT_EQUAL(unselected.getBruteLoss(), 0, "Новый выбор не переносит уже подготовленную волну.")
	TEST_ASSERT(abs(overlap.getBruteLoss() - 26) <= DAMAGE_PRECISION, "Пересечение основного креста и узла наносит только один такт.")
	qdel(attack)
	TEST_ASSERT(fork.afterattack(first, user, FALSE), "Выбор возвращается к первому узлу.")
	echo.combat_resource = 4
	TEST_ASSERT(echo.crescendo(user, center), "Вторая последовательность готовится до разрушения.")
	attack = echo.attacks[1]
	qdel(first)
	TEST_ASSERT_NULL(echo.conductor_ref, "Разрушение убирает выбранный узел.")
	attack.resolve()
	TEST_ASSERT(abs(relayed.getBruteLoss() - 26) <= DAMAGE_PRECISION, "Разрушенный узел не наносит подготовленный урон.")
	TEST_ASSERT(abs(overlap.getBruteLoss() - 52) <= DAMAGE_PRECISION, "Основная область сохраняется при разрушении узла.")
	qdel(attack)
	TEST_ASSERT(fork.afterattack(second, user, FALSE), "Оставшийся узел доступен для финала.")
	heretic.ascended = TRUE
	heretic.gain_knowledge(/datum/eldritch_knowledge/final_eldritch/echo_final)
	var/datum/eldritch_knowledge/final_eldritch/echo_final/finale = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/echo_final)
	finale.finished = TRUE
	finale.on_body_gain(user)
	TEST_ASSERT(echo.final_chorus(user), "Последняя служба подхватывает выбранный узел.")
	attack = echo.attacks[1]
	attack.resolve()
	TEST_ASSERT_EQUAL(unselected.getBruteLoss(), 0, "Второе кольцо не наносит урон до своего предупреждения.")
	attack.resolve()
	TEST_ASSERT(abs(unselected.getBruteLoss() - 32) <= DAMAGE_PRECISION, "Второе кольцо финала доходит через выбранный узел.")
	qdel(attack)
	qdel(recipe)
	TEST_ASSERT_NULL(echo.conductor_ref, "Утрата знания лиры снимает выбор узла.")

/// Волны Последней службы перекрываются: стоящая рядом цель получает два удара подряд.
/datum/unit_test/heretic_echo_final_bands/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST)
	var/datum/antagonist/heretic/heretic = allocate_heretic(center)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/final_eldritch/echo_final)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/datum/eldritch_knowledge/final_eldritch/echo_final/finale = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/echo_final)
	heretic.ascended = TRUE
	finale.finished = TRUE
	finale.on_body_gain(user)
	var/mob/living/near = allocate(/mob/living/carbon/human, get_step(center, EAST))
	var/mob/living/far = allocate(/mob/living/carbon/human, locate(center.x - 3, center.y, center.z))
	TEST_ASSERT(isfloorturf(far.loc), "Дальняя цель стоит на полу комнаты.")
	TEST_ASSERT(echo.final_chorus(user), "Вознесённый еретик начинает Последнюю службу.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	attack.resolve()
	TEST_ASSERT(abs(near.getBruteLoss() - 32) <= DAMAGE_PRECISION, "Первая волна накрывает соседнюю клетку.")
	attack.resolve()
	TEST_ASSERT(abs(near.getBruteLoss() - 64) <= DAMAGE_PRECISION, "Вторая волна снова задевает цель на расстоянии одной клетки.")
	TEST_ASSERT_EQUAL(far.getBruteLoss(), 0, "Дальняя цель ещё вне первых двух волн.")
	attack.resolve()
	TEST_ASSERT(abs(near.getBruteLoss() - 64) <= DAMAGE_PRECISION, "Третья волна не достаёт до соседней клетки.")
	TEST_ASSERT(abs(far.getBruteLoss() - 32) <= DAMAGE_PRECISION, "Третья волна накрывает третью клетку.")
	TEST_ASSERT(QDELETED(attack), "Три волны завершают службу.")

/// Полный запас пассивки и вознесения сохраняется при переносе разума.
/datum/unit_test/heretic_echo_capacity_transfer/Run()
	for(var/ascended in list(FALSE, TRUE))
		var/datum/antagonist/heretic/heretic = allocate_heretic()
		heretic.selected_path = PATH_ECHO
		var/mob/living/old_body = heretic.owner.current
		heretic.apply_innate_effects(old_body)
		heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
		heretic.gain_knowledge(/datum/eldritch_knowledge/echo_sustain)
		var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
		var/datum/eldritch_knowledge/echo_sustain/sustain = heretic.get_knowledge(/datum/eldritch_knowledge/echo_sustain)
		sustain.passive_level = 3
		sustain.on_passive_upgrade(old_body)
		TEST_ASSERT_EQUAL(echo.combat_resource, initial(echo.combat_resource), "Расширение вместимости не начисляет резонанс.")
		if(ascended)
			heretic.ascended = TRUE
			heretic.gain_knowledge(/datum/eldritch_knowledge/final_eldritch/echo_final)
			var/datum/eldritch_knowledge/final_eldritch/echo_final/finale = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/echo_final)
			finale.finished = TRUE
			finale.on_body_gain(old_body)
		var/expected_max = ascended ? 8 : 7
		TEST_ASSERT_EQUAL(echo.combat_resource_max, expected_max, "Полный предел учитывает пассивку и вознесение.")
		echo.gain_combat_resource(20)
		var/mob/living/carbon/human/new_body = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
		heretic.owner.transfer_to(new_body, TRUE)
		TEST_ASSERT_EQUAL(echo.echo_body, new_body, "Путь следует за новым телом.")
		TEST_ASSERT_EQUAL(echo.combat_resource, expected_max, "Временное снятие сил не отрезает накопленный запас.")
		TEST_ASSERT_EQUAL(echo.combat_resource_max, expected_max, "Новое тело сохраняет полный предел.")
		TEST_ASSERT_EQUAL(sustain.passive_level, 3, "Перенос сохраняет уровень пассивки.")
		qdel(heretic)

/// Снятие роли обработчиком смерти жертвы немедленно обрывает оставшийся залп.
/datum/unit_test/heretic_echo_damage_cleanup
	var/datum/antagonist/heretic/role_to_remove

/datum/unit_test/heretic_echo_damage_cleanup/proc/on_victim_death(datum/source)
	SIGNAL_HANDLER
	QDEL_NULL(role_to_remove)

/datum/unit_test/heretic_echo_damage_cleanup/Run()
	for(var/immediate in list(TRUE, FALSE))
		var/datum/antagonist/heretic/heretic = allocate_heretic()
		heretic.selected_path = PATH_ECHO
		heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
		role_to_remove = heretic
		var/mob/living/user = heretic.owner.current
		var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
		var/turf/target_tile = get_step(user, EAST)
		var/mob/living/victim = allocate(/mob/living/carbon/human, target_tile)
		var/mob/living/bystander = allocate(/mob/living/carbon/human, target_tile)
		if(immediate)
			victim.setToxLoss(victim.health - (HEALTH_THRESHOLD_DEAD + 5), forced = TRUE)
		RegisterSignal(victim, COMSIG_MOB_DEATH, PROC_REF(on_victim_death))
		TEST_ASSERT(echo.release(user), "Запускается настоящая звуковая волна.")
		var/datum/heretic_echo_attack/attack
		if(!immediate)
			attack = echo.attacks[1]
			victim.setToxLoss(victim.getToxLoss() + victim.health - (HEALTH_THRESHOLD_DEAD + 5), forced = TRUE)
			attack.resolve()
		TEST_ASSERT_EQUAL(victim.stat, DEAD, "Урон первой цели запускает обработчик смерти.")
		TEST_ASSERT(QDELETED(heretic), "Обработчик удаляет роль.")
		TEST_ASSERT_EQUAL(length(echo.attacks), 0, "Удалённый источник не оставляет ни текущий, ни отложенный такт.")
		if(attack)
			TEST_ASSERT(QDELETED(attack), "Удаление роли отменяет уже подготовленный повтор.")
		TEST_ASSERT(abs(bystander.getBruteLoss() - (immediate ? 0 : 12)) <= DAMAGE_PRECISION, "После удаления источника текущий такт не ранит следующую цель.")
		TEST_ASSERT(!victim.has_status_effect(/datum/status_effect/heretic_echo_ringing), "Удалённый источник не оставляет новый статус после урона.")
		UnregisterSignal(victim, COMSIG_MOB_DEATH)
		qdel(victim)
		qdel(bystander)

/// Знания безопасно снимаются без тела после удаления разума.
/datum/unit_test/heretic_echo_unbound_cleanup/Run()
	var/datum/heretic_path/path = GLOB.heretic_paths[PATH_ECHO]
	for(var/knowledge_type in path.knowledge)
		var/datum/eldritch_knowledge/knowledge = allocate(knowledge_type)
		knowledge.on_lose(null)
		qdel(knowledge)
		TEST_ASSERT(QDELETED(knowledge), "Знание [knowledge_type] удаляется без владельца и незавершённых эффектов.")

/// Пустой запас восстанавливает базовую атаку, но не накапливает бесплатный полный залп.
/datum/unit_test/heretic_echo_empty_recovery/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	TEST_ASSERT_EQUAL(echo.combat_resource, 2, "Начальный запас даёт две попытки базовой атаки.")
	echo.combat_resource = 0
	COOLDOWN_RESET(echo, ascended_resonance)
	echo.on_life(user)
	TEST_ASSERT_EQUAL(echo.combat_resource, 1, "Пустой запас получает одну единицу.")
	COOLDOWN_RESET(echo, ascended_resonance)
	echo.on_life(user)
	TEST_ASSERT_EQUAL(echo.combat_resource, 1, "Обычное восстановление не заполняет весь запас.")
	echo.combat_resource = 0
	user.stat = UNCONSCIOUS
	COOLDOWN_RESET(echo, ascended_resonance)
	echo.on_life(user)
	TEST_ASSERT_EQUAL(echo.combat_resource, 0, "Недееспособный владелец не восстанавливает боевой запас.")

/// Сплошной первый такт покрывает края области, а расширенный повтор наказывает оставшегося в трёх клетках.
/datum/unit_test/heretic_echo_wide_opening/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST)
	var/datum/antagonist/heretic/heretic = allocate_heretic(center)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/side = allocate(/mob/living/carbon/human, get_step(get_step(center, EAST), NORTHEAST))
	var/mob/living/corner = allocate(/mob/living/carbon/human, get_step(get_step(center, NORTHEAST), NORTHEAST))
	var/mob/living/outer = allocate(/mob/living/carbon/human, get_step(get_step(get_step(center, EAST), EAST), EAST))
	TEST_ASSERT(echo.release(user), "Звуковая волна работает без резонаторов и лиры.")
	TEST_ASSERT(abs(side.getBruteLoss() - 12) <= DAMAGE_PRECISION, "Первый такт покрывает край вне креста и диагоналей.")
	TEST_ASSERT(abs(corner.getBruteLoss() - 12) <= DAMAGE_PRECISION, "Первый такт покрывает угол области 5×5.")
	TEST_ASSERT_EQUAL(outer.getBruteLoss(), 0, "Сильный дальний отзвук ещё не ударил.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 2, "Несколько целей возвращают только одну потраченную единицу.")
	side.forceMove(get_step(center, SOUTHEAST))
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	attack.resolve()
	TEST_ASSERT(abs(side.getBruteLoss() - 12) <= DAMAGE_PRECISION, "Подвижная цель может избежать сильного повтора.")
	TEST_ASSERT(abs(outer.getBruteLoss() - 24) <= DAMAGE_PRECISION, "Отзвук достигает третьей клетки.")
	TEST_ASSERT(!HAS_TRAIT(outer, TRAIT_MOBILITY_NOUSE), "Попадание только отзвука не вызывает контузию.")

/// Стена и закрытый диагональный угол гасят широкую первую волну без утечки на край области.
/datum/unit_test/heretic_echo_wide_opening_walls/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST)
	var/datum/antagonist/heretic/heretic = allocate_heretic(center)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/obj/blocker = allocate(/obj, get_step(center, EAST))
	blocker.density = TRUE
	var/mob/living/behind = allocate(/mob/living/carbon/human, get_step(get_step(center, EAST), EAST))
	var/mob/living/corner = allocate(/mob/living/carbon/human, get_step(get_step(center, NORTHEAST), NORTHEAST))
	var/mob/living/open = allocate(/mob/living/carbon/human, get_step(get_step(center, NORTH), NORTH))
	TEST_ASSERT(echo.release(user), "Свободная часть области принимает звуковую волну.")
	TEST_ASSERT_EQUAL(behind.getBruteLoss(), 0, "Плотная преграда блокирует прямой участок первой волны.")
	TEST_ASSERT_EQUAL(corner.getBruteLoss(), 0, "Первая волна не просачивается через закрытый диагональный угол.")
	TEST_ASSERT(abs(open.getBruteLoss() - 12) <= DAMAGE_PRECISION, "Открытая часть области получает полезный первый удар.")
	TEST_ASSERT(!corner.has_status_effect(/datum/status_effect/heretic_echo_ringing), "За закрытым углом нет скрытого Остаточного звона.")

/// Контузия останавливает одиночный выстрел, продолжение очереди и автоогонь без расхода патронов.
/datum/unit_test/heretic_echo_gun_interruption/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/shooter = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/obj/item/gun/ballistic/automatic/c20r/unrestricted/gun = allocate(/obj/item/gun/ballistic/automatic/c20r/unrestricted, get_turf(shooter))
	TEST_ASSERT(shooter.put_in_active_hand(gun), "Стрелок держит заряженное оружие.")
	gun.burst_size = 1
	var/turf/target = get_step(get_step(shooter, EAST), EAST)
	var/ammo_before = gun.get_ammo()
	TEST_ASSERT(ammo_before > 2, "Оружие действительно заряжено.")
	gun.last_fire = world.time - gun.fire_delay - 1
	gun.process_fire(target, shooter)
	TEST_ASSERT_EQUAL(gun.get_ammo(), ammo_before - 1, "Без контузии настоящий выстрел расходует патрон.")
	ammo_before = gun.get_ammo()
	var/datum/status_effect/heretic_echo_dissonance/dissonance = shooter.apply_status_effect(/datum/status_effect/heretic_echo_dissonance, echo)
	TEST_ASSERT(!QDELETED(dissonance), "Стрелок получает контузию.")
	gun.last_fire = world.time - gun.fire_delay - 1
	gun.process_fire(target, shooter)
	TEST_ASSERT_EQUAL(gun.get_ammo(), ammo_before, "Контузия останавливает прямой вызов стрельбы, включая отложенный выстрел второй руки.")
	gun.firing = TRUE
	TEST_ASSERT(!gun.do_burst_shot(shooter, target, iteration = 2), "Контузия обрывает уже начатую очередь.")
	TEST_ASSERT(!gun.firing, "Очередь не остаётся активной.")
	TEST_ASSERT_EQUAL(gun.get_ammo(), ammo_before, "Прерванная очередь сохраняет патроны.")
	var/datum/component/automatic_fire/automatic = gun.GetComponent(/datum/component/automatic_fire)
	if(!automatic)
		automatic = gun.AddComponent(/datum/component/automatic_fire)
	automatic.shooter = shooter
	automatic.target = target
	automatic.target_loc = target
	automatic.autofire_stat = AUTOFIRE_STAT_FIRING
	var/shot_result = automatic.process_shot()
	automatic.autofire_stat = AUTOFIRE_STAT_IDLE
	TEST_ASSERT(!shot_result, "Автоогонь приостанавливает выстрелы на время контузии.")
	TEST_ASSERT_EQUAL(gun.get_ammo(), ammo_before, "Автоогонь не расходует патроны во время контузии.")
	TEST_ASSERT(shooter.is_holding(gun), "Прерывание стрельбы не выбивает оружие из рук.")
	qdel(dissonance)
	shot_result = gun.do_autofire(gun, target, shooter, null)
	TEST_ASSERT(shot_result, "После контузии автоогонь снова выпускает выстрел.")
	TEST_ASSERT_EQUAL(gun.get_ammo(), ammo_before - 1, "После восстановления настоящий выстрел расходует патрон.")

/datum/unit_test/proc/ascend_echo_fixture(turf/center)
	var/datum/antagonist/heretic/heretic = allocate_heretic(center)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/final_eldritch/echo_final)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/final_eldritch/echo_final/finale = heretic.get_knowledge(/datum/eldritch_knowledge/final_eldritch/echo_final)
	heretic.ascended = TRUE
	finale.finished = TRUE
	finale.on_body_gain(user)
	return list("center" = center, "user" = user, "heretic" = heretic, "finale" = finale, "echo" = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo))

/datum/unit_test/proc/echo_test_bullet(atom/firer, damage)
	var/obj/item/projectile/bullet/bullet = allocate(/obj/item/projectile/bullet, get_turf(firer))
	bullet.damage = damage
	bullet.damage_type = BRUTE
	bullet.firer = firer
	bullet.starting = get_turf(firer)
	return bullet

/// Попадание по вознёсшемуся Эху отвечает отложенным крестом вокруг него; откат, слабые, свои и союзные удары отзвука не дают.
/datum/unit_test/heretic_echo_reprise/Run()
	var/list/fixture = ascend_echo_fixture(get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST))
	var/turf/center = fixture["center"]
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_echo/echo = fixture["echo"]
	var/datum/eldritch_knowledge/final_eldritch/echo_final/finale = fixture["finale"]
	var/datum/component/heretic_echo_reprise/reprise = user.GetComponent(/datum/component/heretic_echo_reprise)
	TEST_ASSERT_NOTNULL(reprise, "Вознесение Эха даёт отзвук.")
	var/mob/living/carbon/human/shooter = allocate(/mob/living/carbon/human, get_step(get_step(center, EAST), EAST))
	var/mob/living/carbon/human/diagonal = allocate(/mob/living/carbon/human, get_step(center, NORTHEAST))
	user.bullet_act(echo_test_bullet(shooter, 20), BODY_ZONE_CHEST)
	TEST_ASSERT(user.getBruteLoss() > HERETIC_ECHO_REPRISE_MIN_DAMAGE, "Пуля ранит вознёсшегося.")
	TEST_ASSERT_EQUAL(length(echo.attacks), 1, "Попадание запускает отзвук.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	TEST_ASSERT(length(attack.warnings), "Отзвук заранее отмечает крест.")
	user.bullet_act(echo_test_bullet(shooter, 20), BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(length(echo.attacks), 1, "Второе попадание в пределах двух секунд отзвука не даёт.")
	attack.resolve()
	TEST_ASSERT(abs(shooter.getBruteLoss() - HERETIC_ECHO_REPRISE_DAMAGE) <= DAMAGE_PRECISION, "Стрелок на кресте получает 15 ушибов.")
	TEST_ASSERT(abs(shooter.getStaminaLoss() - HERETIC_ECHO_REPRISE_STAMINA) <= DAMAGE_PRECISION, "Стрелок на кресте получает 15 урона выносливости.")
	TEST_ASSERT_EQUAL(diagonal.getBruteLoss(), 0, "Диагональ вне креста.")
	TEST_ASSERT(QDELETED(attack), "Отзвук звучит один раз.")
	COOLDOWN_RESET(reprise, reprise_cooldown)
	user.bullet_act(echo_test_bullet(shooter, HERETIC_ECHO_REPRISE_MIN_DAMAGE), BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(length(echo.attacks), 0, "Слабое попадание отзвука не даёт.")
	user.bullet_act(echo_test_bullet(user, 20), BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(length(echo.attacks), 0, "Собственный выстрел отзвука не даёт.")
	var/datum/antagonist/heretic/ally_heretic = allocate_heretic(get_step(center, NORTH))
	user.bullet_act(echo_test_bullet(ally_heretic.owner.current, 20), BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(length(echo.attacks), 0, "Союзный еретик отзвука не вызывает.")
	finale.on_body_lose(user)
	TEST_ASSERT_NULL(user.GetComponent(/datum/component/heretic_echo_reprise), "Потеря тела снимает отзвук.")

/// Слабость отзвука: дальние стрелки и те, кого закрывает преграда, не страдают.
/datum/unit_test/heretic_echo_reprise_weakness/Run()
	var/list/fixture = ascend_echo_fixture(run_loc_floor_bottom_left)
	var/turf/center = fixture["center"]
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_echo/echo = fixture["echo"]
	var/mob/living/carbon/human/far = allocate(/mob/living/carbon/human, locate(center.x, center.y + HERETIC_ECHO_REPRISE_RADIUS + 1, center.z))
	var/mob/living/carbon/human/covered = allocate(/mob/living/carbon/human, get_step(get_step(center, EAST), EAST))
	var/mob/living/carbon/human/open = allocate(/mob/living/carbon/human, get_step(center, SOUTH))
	allocate(/obj/structure/closet/crate, get_step(center, EAST))
	user.bullet_act(echo_test_bullet(far, 20), BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(length(echo.attacks), 1, "Дальний выстрел тоже запускает отзвук.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	attack.resolve()
	TEST_ASSERT(isfloorturf(far.loc), "Дальний стрелок стоит на полу комнаты.")
	TEST_ASSERT_EQUAL(far.getBruteLoss(), 0, "Стрелок дальше трёх клеток вне отзвука.")
	TEST_ASSERT_EQUAL(covered.getBruteLoss(), 0, "Преграда глушит отзвук.")
	TEST_ASSERT(abs(open.getBruteLoss() - HERETIC_ECHO_REPRISE_DAMAGE) <= DAMAGE_PRECISION, "Открытая линия креста поражается.")
	var/list/examine_lines = list()
	SEND_SIGNAL(user, COMSIG_PARENT_EXAMINE, far, examine_lines)
	TEST_ASSERT(findtext(jointext(examine_lines, " "), "издалека"), "Осмотр называет слабость отзвука.")

/datum/unit_test/heretic_echo_reprise_consumed
	var/block_hits = FALSE

/datum/unit_test/heretic_echo_reprise_consumed/proc/block_attack(datum/source)
	SIGNAL_HANDLER
	return block_hits ? BLOCK_SUCCESS : BLOCK_NONE

/// Заблокированное или слабое попадание не превращает постороннюю потерю здоровья в том же тике в отзвук.
/datum/unit_test/heretic_echo_reprise_consumed/Run()
	var/list/fixture = ascend_echo_fixture(get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST))
	var/turf/center = fixture["center"]
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_echo/echo = fixture["echo"]
	var/mob/living/carbon/human/shooter = allocate(/mob/living/carbon/human, get_step(get_step(center, EAST), EAST))
	RegisterSignal(user, COMSIG_LIVING_RUN_BLOCK, PROC_REF(block_attack))
	block_hits = TRUE
	user.bullet_act(echo_test_bullet(shooter, 20), BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(user.getBruteLoss(), 0, "Заблокированная пуля не ранит.")
	user.adjustBruteLoss(20)
	TEST_ASSERT_EQUAL(length(echo.attacks), 0, "Урон после заблокированного попадания отзвука не даёт.")
	block_hits = FALSE
	user.bullet_act(echo_test_bullet(shooter, HERETIC_ECHO_REPRISE_MIN_DAMAGE), BODY_ZONE_CHEST)
	user.adjustBruteLoss(20)
	TEST_ASSERT_EQUAL(length(echo.attacks), 0, "Урон после слабого попадания отзвука не даёт.")
	user.bullet_act(echo_test_bullet(shooter, 20), BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(length(echo.attacks), 1, "Настоящее попадание после них запускает отзвук.")
	UnregisterSignal(user, COMSIG_LIVING_RUN_BLOCK)

/// Отзвук молчит, пока герой не может действовать или все такты уже заняты.
/datum/unit_test/heretic_echo_reprise_guards/Run()
	var/list/fixture = ascend_echo_fixture(get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST))
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_echo/echo = fixture["echo"]
	var/datum/eldritch_knowledge/final_eldritch/echo_final/finale = fixture["finale"]
	user.Paralyze(10 SECONDS, ignore_canstun = TRUE)
	TEST_ASSERT(echo.reprise(user, finale), "Вознёсшегося оглушение не лишает отзвука.")
	user.SetParalyzed(0)
	QDEL_LIST(echo.attacks)
	user.handcuffed = allocate(/obj/item/restraints/handcuffs, user)
	user.update_handcuffed()
	TEST_ASSERT(!echo.reprise(user, finale), "Скованный еретик не отвечает отзвуком.")
	user.uncuff()
	var/started = 0
	while(started < 10 && echo.reprise(user, finale))
		started++
	TEST_ASSERT(started > 0 && started < 10, "Отзвуки упираются в предел одновременных тактов, а не звучат без конца.")
	TEST_ASSERT_EQUAL(length(echo.attacks), started, "Отказ сверх предела не создаёт лишних тактов.")

/// Кольца отзвука из прошлых тестов догорают, прежде чем считать новые; клетка теста своя, чужие отложенные кольца на неё не падают.
/datum/unit_test/proc/drain_echo_rings(turf/center)
	var/list/budget = new_wait_budget(2 SECONDS, "старые кольца отзвука")
	while(locate(/obj/effect/temp_visual/heretic_vfx/shockwave) in center)
		if(!wait_budget_tick(budget))
			return FALSE
	return TRUE

/// Отзвук расходится от героя золотыми кольцами одно за другим, затем звучит прежний крест.
/datum/unit_test/heretic_echo_reprise_rings/Run()
	var/list/fixture = ascend_echo_fixture(get_step(run_loc_floor_bottom_left, NORTH))
	var/turf/center = fixture["center"]
	TEST_ASSERT(drain_echo_rings(center), "Старые кольца догорели.")
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_echo/echo = fixture["echo"]
	var/datum/eldritch_knowledge/final_eldritch/echo_final/finale = fixture["finale"]
	var/mob/living/carbon/human/shooter = allocate(/mob/living/carbon/human, get_step(get_step(center, EAST), EAST))
	var/list/before = list_vfx_bursts(center)
	TEST_ASSERT(echo.reprise(user, finale), "Отзвук звучит.")
	TEST_ASSERT_EQUAL(length(echo.attacks), 1, "Отзвук готовит один крест.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	TEST_ASSERT(length(attack.warnings), "Крест отзвука по-прежнему отмечается сразу.")
	var/list/rings = list()
	for(var/obj/effect/temp_visual/heretic_vfx/shockwave/ring in center)
		rings += ring
	TEST_ASSERT_EQUAL(length(rings), 1, "Первое кольцо звука расходится в миг попадания.")
	TEST_ASSERT_NOTNULL(find_vfx_burst(center, /particles/heretic_ascension/echo, before), "Отзвук рассыпает латунные кольца.")
	var/list/budget = new_wait_budget(1 SECONDS, "кольца отзвука")
	while(length(rings) < 3 && wait_budget_tick(budget))
		for(var/obj/effect/temp_visual/heretic_vfx/shockwave/ring in center)
			rings |= ring
	TEST_ASSERT_EQUAL(length(rings), 3, "За первым кольцом расходятся ещё два.")
	TEST_ASSERT(!QDELETED(attack), "Кольца идут раньше креста.")
	attack.resolve()
	TEST_ASSERT(abs(shooter.getBruteLoss() - HERETIC_ECHO_REPRISE_DAMAGE) <= DAMAGE_PRECISION, "Крест наносит прежние 15 ушибов.")
	TEST_ASSERT(abs(shooter.getStaminaLoss() - HERETIC_ECHO_REPRISE_STAMINA) <= DAMAGE_PRECISION, "Крест наносит прежние 15 урона выносливости.")
	for(var/obj/effect/temp_visual/heretic_vfx/shockwave/ring as anything in rings)
		TEST_ASSERT(wait_for_qdeleted(ring), "Кольца отзвука гаснут.")

/// Последняя служба: колокол стягивает звук к герою, каждая волна расходится кольцом и поднимает пыль; урон прежний.
/datum/unit_test/heretic_echo_chorus_visuals/Run()
	var/list/fixture = ascend_echo_fixture(get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTH))
	var/turf/center = fixture["center"]
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_echo/echo = fixture["echo"]
	var/mob/living/carbon/human/near = allocate(/mob/living/carbon/human, get_step(center, EAST))
	TEST_ASSERT(drain_echo_rings(center), "Старые кольца догорели.")
	var/list/before = list_vfx_bursts(center)
	TEST_ASSERT(echo.final_chorus(user), "Последняя служба начинается.")
	var/obj/effect/temp_visual/heretic_vfx/gather/toll = locate() in center
	TEST_ASSERT_NOTNULL(toll, "Колокол стягивает звук к герою.")
	TEST_ASSERT_NOTNULL(user.get_filter(HERETIC_VFX_PULSE_FILTER), "Герой вспыхивает золотом, как колокол.")
	TEST_ASSERT_NULL(locate(/obj/effect/temp_visual/heretic_vfx/shockwave) in center, "До первого удара волна не расходится.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	attack.resolve()
	TEST_ASSERT(abs(near.getBruteLoss() - 32) <= DAMAGE_PRECISION, "Первая волна наносит прежние 32 ушиба.")
	var/obj/effect/temp_visual/heretic_vfx/shockwave/wave = locate() in center
	TEST_ASSERT_NOTNULL(wave, "Волна расходится кольцом в миг удара.")
	var/obj/effect/temp_visual/heretic_vfx/burst/dust = find_vfx_burst(center, /particles/heretic_ascension/echo/dust, before)
	TEST_ASSERT_NOTNULL(dust, "Волна поднимает пыль.")
	attack.resolve()
	attack.resolve()
	TEST_ASSERT(QDELETED(attack), "Три волны завершают службу.")
	TEST_ASSERT(abs(near.getBruteLoss() - 64) <= DAMAGE_PRECISION, "Волны по-прежнему дважды задевают соседнюю клетку.")
	TEST_ASSERT(wait_for_qdeleted(toll), "Кольцо колокола гаснет.")
	TEST_ASSERT(wait_for_qdeleted(wave), "Кольцо волны гаснет.")
	TEST_ASSERT(wait_for_qdeleted(dust, 3 SECONDS), "Пыль оседает.")

/mob/living/carbon/human/echo_chat_probe
	var/list/shown = list()

/mob/living/carbon/human/echo_chat_probe/show_message(msg, type, alt_msg, alt_type)
	shown += "[msg]"
	return ..()

/mob/living/carbon/human/echo_chat_probe/Destroy()
	shown = null
	return ..()

/mob/living/carbon/human/echo_chat_probe/proc/count_shown(fragment)
	. = 0
	for(var/line in shown)
		if(findtext(line, fragment))
			.++

/obj/machinery/telecomms/receiver/echo_radio_probe
	var/obj/item/radio/tracked_radio
	var/received = 0

/obj/machinery/telecomms/receiver/echo_radio_probe/receive_signal(datum/signal/subspace/signal)
	if(signal.source == tracked_radio)
		received++

/obj/machinery/telecomms/receiver/echo_radio_probe/Destroy()
	tracked_radio = null
	return ..()

/// Хватка ставит прослушку: речь у интеркома доходит до еретика ровно один раз, радио и своя речь нет; четыре прослушки, отвёртка и жезл снимают, смерть оставляет.
/datum/unit_test/heretic_echo_tap/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_ECHO)
	var/mob/living/carbon/human/echo_chat_probe/user = allocate(/mob/living/carbon/human/echo_chat_probe, run_loc_floor_bottom_left)
	heretic.owner.transfer_to(user, TRUE)
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	TEST_ASSERT_EQUAL(echo.echo_body, user, "Еретик слушает в теле-пробнике.")
	var/turf/origin = get_turf(user)
	var/obj/item/radio/intercom/intercom = allocate(/obj/item/radio/intercom, locate(origin.x + 2, origin.y, origin.z))
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, locate(origin.x + 3, origin.y, origin.z))
	TEST_ASSERT(!echo.on_mansus_grasp(crew, user, TRUE, null), "Живая цель не становится прослушкой.")
	TEST_ASSERT(echo.on_mansus_grasp(intercom, user, TRUE, null), "Хватка ставит прослушку на интерком.")
	TEST_ASSERT(intercom in echo.taps, "Интерком попадает в список прослушек.")
	TEST_ASSERT_NOTNULL(heretic_craft_on(intercom, "echo_tap"), "Прослушка - ремесло Эха.")
	TEST_ASSERT_EQUAL(heretic.deed.progress, 1, "Прослушка продвигает дело пути.")
	TEST_ASSERT(!echo.tap(intercom, user), "Тот же интерком второй раз не прослушивается.")
	TEST_ASSERT(findtext(jointext(intercom.examine(crew), " "), "повторяет слова с задержкой"), "Экипаж замечает прослушку при осмотре.")
	crew.say("Код от сейфа семь.", language = /datum/language/common, ignore_spam = TRUE)
	TEST_ASSERT_EQUAL(user.count_shown("«Код от сейфа семь.»"), 1, "Речь у интеркома доходит до еретика ровно один раз: [jointext(user.shown, " | ")]")
	TEST_ASSERT_EQUAL(user.count_shown("[get_area_name(intercom, TRUE)]: [crew.GetVoice()] говорит"), 1, "Пересказ называет отдел и говорящего: [jointext(user.shown, " | ")]")
	user.say("Это говорю я.", language = /datum/language/common, ignore_spam = TRUE)
	TEST_ASSERT_EQUAL(user.count_shown("«Это говорю я.»"), 0, "Своя речь еретика не возвращается через прослушку.")
	var/atom/movable/virtualspeaker/radio_voice = new(null, crew, intercom)
	allocated += radio_voice
	intercom.Hear("Сообщение по рации.", radio_voice, /datum/language/common, "Сообщение по рации.", FREQ_COMMON, list())
	TEST_ASSERT_EQUAL(user.count_shown("«Сообщение по рации.»"), 0, "Радиопередачу, которую транслирует интерком, прослушка не пересказывает.")
	var/list/extra = list()
	for(var/index in 1 to HERETIC_ECHO_TAP_LIMIT)
		var/obj/item/radio/intercom/more = allocate(/obj/item/radio/intercom, locate(origin.x + index - 2, origin.y + 4, origin.z))
		TEST_ASSERT(echo.tap(more, user), "Прослушка [index + 1] ставится.")
		extra += more
	TEST_ASSERT_EQUAL(length(echo.taps), HERETIC_ECHO_TAP_LIMIT, "Держится не больше [HERETIC_ECHO_TAP_LIMIT] прослушек.")
	TEST_ASSERT(!(intercom in echo.taps), "Новая прослушка вытесняет самую старую.")
	TEST_ASSERT_NULL(heretic_craft_on(intercom, "echo_tap"), "Вытесненный интерком чист.")
	intercom.Hear("Уже не слышно.", crew, /datum/language/common, "Уже не слышно.", null, list())
	TEST_ASSERT_EQUAL(user.count_shown("«Уже не слышно.»"), 0, "Снятая прослушка больше не пересказывает речь.")
	var/obj/item/radio/intercom/screwed = extra[1]
	var/obj/item/screwdriver/screwdriver = allocate(/obj/item/screwdriver, crew)
	crew.put_in_hands(screwdriver)
	screwdriver.melee_attack_chain(crew, screwed)
	TEST_ASSERT(!(screwed in echo.taps), "Отвёртка снимает прослушку.")
	TEST_ASSERT_NULL(heretic_craft_on(screwed, "echo_tap"), "Отвёртка убирает ремесло.")
	TEST_ASSERT(!screwed.unfastened, "Снятие прослушки не откручивает интерком от стены.")
	var/obj/item/radio/intercom/blessed = extra[2]
	var/obj/item/nullrod/rod = allocate(/obj/item/nullrod, crew)
	crew.dropItemToGround(screwdriver)
	crew.put_in_hands(rod)
	rod.melee_attack_chain(crew, blessed)
	TEST_ASSERT(!(blessed in echo.taps), "Нулевой жезл снимает прослушку.")
	echo.on_death(user)
	TEST_ASSERT_EQUAL(length(echo.taps), HERETIC_ECHO_TAP_LIMIT - 2, "Смерть еретика не снимает прослушки.")
	qdel(echo)
	for(var/obj/item/radio/intercom/left as anything in extra)
		TEST_ASSERT_NULL(heretic_craft_on(left, "echo_tap"), "Удаление знания снимает все прослушки.")

/obj/item/radio/headset/echo_ring_probe
	var/transmissions = 0

/obj/item/radio/headset/echo_ring_probe/talk_into_impl(atom/movable/M, message, channel, list/spans, datum/language/language)
	transmissions++

/// Звон глушит рацию, только если еретик владеет Звенящей хваткой; жалоба приходит один раз и только за свою рацию, обычная речь слышна, микрофон интеркома рядом тоже молчит.
/datum/unit_test/heretic_echo_ring_jams_radio
	var/list/heard = list()

/datum/unit_test/heretic_echo_ring_jams_radio/proc/on_heard(datum/source, list/hearing_args)
	SIGNAL_HANDLER
	heard += hearing_args[HEARING_RAW_MESSAGE]

/datum/unit_test/heretic_echo_ring_jams_radio/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/carbon/human/echo_chat_probe/victim = allocate(/mob/living/carbon/human/echo_chat_probe, get_step(user, EAST))
	var/mob/living/carbon/human/listener = allocate(/mob/living/carbon/human, get_step(victim, EAST))
	var/obj/item/radio/headset/echo_ring_probe/headset = allocate(/obj/item/radio/headset/echo_ring_probe)
	TEST_ASSERT(victim.equip_to_slot_if_possible(headset, ITEM_SLOT_EARS_LEFT), "Цель надевает гарнитуру.")
	RegisterSignal(listener, COMSIG_MOVABLE_HEAR, PROC_REF(on_heard))
	victim.say(";Проверка связи.", language = /datum/language/common, ignore_spam = TRUE)
	TEST_ASSERT_EQUAL(headset.transmissions, 1, "До звона цель говорит в рацию.")
	TEST_ASSERT(echo.set_ringing(victim), "Последний удар оставляет звон и без Звенящей хватки.")
	victim.say(";Звон мне не мешает.", language = /datum/language/common, ignore_spam = TRUE)
	TEST_ASSERT_EQUAL(headset.transmissions, 2, "Звон без Звенящей хватки рацию не глушит.")
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_grasp)
	var/datum/eldritch_knowledge/echo_grasp/grasp = heretic.get_knowledge(/datum/eldritch_knowledge/echo_grasp)
	TEST_ASSERT(grasp.on_mansus_grasp(victim, user, TRUE, null), "Хватка оставляет звон.")
	var/datum/status_effect/heretic_echo_ringing/ringing = victim.has_status_effect(/datum/status_effect/heretic_echo_ringing)
	TEST_ASSERT_NOTNULL(ringing, "Цель звенит.")
	TEST_ASSERT(abs(ringing.duration - world.time - 12 SECONDS) < 1, "Звон длится 12 секунд.")
	victim.say(";Помогите!", language = /datum/language/common, ignore_spam = TRUE)
	TEST_ASSERT_EQUAL(headset.transmissions, 2, "Со Звенящей хваткой звон глушит рацию цели.")
	TEST_ASSERT_EQUAL(victim.count_shown("не слышит вашего голоса"), 1, "Цель один раз узнаёт, что её рация заглушена.")
	var/obj/item/radio/intercom/intercom = allocate(/obj/item/radio/intercom, get_step(victim, NORTH))
	intercom.on = TRUE
	intercom.broadcasting = TRUE
	var/obj/machinery/telecomms/receiver/echo_radio_probe/receiver = allocate(/obj/machinery/telecomms/receiver/echo_radio_probe, get_step(user, NORTH))
	receiver.tracked_radio = intercom
	heard.Cut()
	victim.say("Меня слышно рядом.", language = /datum/language/common, ignore_spam = TRUE)
	TEST_ASSERT(findtext(jointext(heard, " "), "слышно рядом"), "Обычная речь звенящей цели слышна рядом.")
	TEST_ASSERT_EQUAL(receiver.received, 0, "Интерком с микрофоном не передаёт речь звенящей цели.")
	TEST_ASSERT_EQUAL(victim.count_shown("не слышит вашего голоса"), 1, "Чужой микрофон рядом не присылает цели жалоб.")
	listener.say("Меня слышно по рации.", language = /datum/language/common, ignore_spam = TRUE)
	TEST_ASSERT(receiver.received > 0, "Тот же интерком передаёт речь других.")
	qdel(ringing)
	victim.say(";Снова на связи.", language = /datum/language/common, ignore_spam = TRUE)
	TEST_ASSERT_EQUAL(headset.transmissions, 3, "Без звона рация снова передаёт голос.")

/// Колыбельная: отказ без звона и под антимагией; урон и уход дальше пяти клеток будят; досмотренная - сон 10 секунд, цель готова к обряду и минуту невосприимчива.
/datum/unit_test/heretic_echo_lullaby/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_lullaby)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/datum/eldritch_knowledge/spell/echo_lullaby/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/echo_lullaby)
	var/obj/effect/proc_holder/spell/pointed/heretic_echo/lullaby/spell = knowledge.granted_spell
	TEST_ASSERT(istype(spell), "Знание выдаёт Колыбельную.")
	TEST_ASSERT_EQUAL(spell.charge_max, 40 SECONDS, "Перезарядка 40 секунд.")
	var/turf/origin = get_turf(user)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, locate(origin.x + 2, origin.y, origin.z))
	echo.combat_resource = 4
	TEST_ASSERT(!echo.lullaby(user, victim), "Без звона Колыбельная не берёт цель.")
	TEST_ASSERT(findtext(echo.echo_failure, "звон"), "Отказ называет звон: [echo.echo_failure]")
	echo.set_ringing(victim)
	var/datum/component/anti_magic/protection = victim.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 5)
	TEST_ASSERT(!echo.lullaby(user, victim), "Антимагия защищает от Колыбельной.")
	TEST_ASSERT(findtext(echo.echo_failure, "защищена от магии"), "Отказ называет антимагию: [echo.echo_failure]")
	TEST_ASSERT_EQUAL(protection.charges, 5, "Проверка не тратит заряды антимагии.")
	qdel(protection)
	TEST_ASSERT_EQUAL(echo.combat_resource, 4, "Отказы не тратят резонанс.")
	TEST_ASSERT(spell.can_target(victim, user, TRUE), "Звенящая цель выбирается.")
	var/delay_before = victim.movement_delay()
	TEST_ASSERT(delay_before > 0, "У цели есть задержка шага: [delay_before].")
	TEST_ASSERT(echo.lullaby(user, victim), "Звенящая цель начинает засыпать.")
	TEST_ASSERT(abs(1 / victim.movement_delay() - (1 - HERETIC_ECHO_LULLABY_SLOWDOWN) / delay_before) < 0.001, "Засыпающая цель идёт на 40% медленнее: шаг [victim.movement_delay()] при [delay_before].")
	TEST_ASSERT_EQUAL(HERETIC_ECHO_LULLABY_SLOWDOWN, 0.4, "Замедление напева - 40%.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 2, "Колыбельная стоит 2 резонанса.")
	var/datum/status_effect/heretic_echo_lullaby/lullaby = victim.has_status_effect(/datum/status_effect/heretic_echo_lullaby)
	TEST_ASSERT_NOTNULL(lullaby, "Цель под Колыбельной.")
	TEST_ASSERT(abs(lullaby.duration - world.time - HERETIC_ECHO_LULLABY_DROWSE) < 1, "Дремота длится 3 секунды.")
	TEST_ASSERT(victim.eye_blurry > 0, "Зрение засыпающей цели плывёт.")
	TEST_ASSERT(!victim.IsSleeping(), "Во время дремоты цель ещё не спит.")
	TEST_ASSERT(!echo.lullaby(user, victim), "Вторая Колыбельная на ту же цель не накладывается.")
	var/mob/living/carbon/human/brawler = allocate(/mob/living/carbon/human, get_step(victim, NORTH))
	victim.set_last_attacker(brawler)
	victim.apply_damage(HERETIC_ECHO_LULLABY_WAKE_DAMAGE - 1, BRUTE)
	TEST_ASSERT(!QDELETED(lullaby), "Слабый удар не будит.")
	victim.apply_damage(HERETIC_ECHO_LULLABY_WAKE_DAMAGE, BRUTE)
	TEST_ASSERT(!QDELETED(lullaby), "Урон без удара другого существа не будит.")
	victim.set_last_attacker(victim)
	victim.apply_damage(HERETIC_ECHO_LULLABY_WAKE_DAMAGE, BRUTE)
	TEST_ASSERT(!QDELETED(lullaby), "Свой удар не будит.")
	victim.set_last_attacker(brawler)
	victim.apply_damage(HERETIC_ECHO_LULLABY_WAKE_DAMAGE * 2, STAMINA)
	TEST_ASSERT(!QDELETED(lullaby), "Урон выносливости не будит.")
	victim.help_shake_act(brawler)
	TEST_ASSERT(!QDELETED(lullaby), "Один клик «Помощи» не будит.")
	TEST_ASSERT(victim.has_movespeed_modifier(/datum/movespeed_modifier/heretic_echo_lullaby), "Пока идёт напев, цель замедлена.")
	victim.set_last_attacker(brawler)
	victim.apply_damage(HERETIC_ECHO_LULLABY_WAKE_DAMAGE, BRUTE)
	TEST_ASSERT(QDELETED(lullaby), "Удар другого существа от [HERETIC_ECHO_LULLABY_WAKE_DAMAGE] урона будит засыпающую цель.")
	TEST_ASSERT(!victim.IsSleeping(), "Разбуженная цель не спит.")
	TEST_ASSERT(!victim.has_movespeed_modifier(/datum/movespeed_modifier/heretic_echo_lullaby), "Разбуженная цель больше не замедлена.")
	TEST_ASSERT(findtext(heretic_capture_block_reason(user, victim, "echo"), "приходит в себя"), "Сорванная Колыбельная даёт короткую невосприимчивость.")
	var/datum/status_effect/heretic_capture_immunity/woken = capture_immunity(victim, "echo")
	TEST_ASSERT(woken.duration - world.time >= HERETIC_CAPTURE_MIN_IMMUNITY - 1 && woken.duration - world.time < HERETIC_CAPTURE_IMMUNITY, "Сорванная сразу Колыбельная даёт короткую невосприимчивость: [woken.duration - world.time] дс.")
	var/mob/living/carbon/human/runner = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y, origin.z))
	echo.set_ringing(runner)
	echo.combat_resource = 4
	TEST_ASSERT(echo.lullaby(user, runner), "Цель в четырёх клетках засыпает.")
	lullaby = runner.has_status_effect(/datum/status_effect/heretic_echo_lullaby)
	user.forceMove(locate(origin.x - 1, origin.y, origin.z))
	TEST_ASSERT(!QDELETED(lullaby), "Пять клеток ещё держат Колыбельную.")
	runner.forceMove(locate(origin.x + 5, origin.y, origin.z))
	TEST_ASSERT(QDELETED(lullaby), "Дальше пяти клеток Колыбельная обрывается.")
	TEST_ASSERT(!runner.IsSleeping(), "Ушедшая цель не спит.")
	user.forceMove(origin)
	var/mob/living/carbon/human/sleeper = allocate(/mob/living/carbon/human, locate(origin.x + 1, origin.y + 1, origin.z))
	echo.set_ringing(sleeper)
	echo.combat_resource = 4
	TEST_ASSERT(echo.lullaby(user, sleeper), "Третья цель начинает засыпать.")
	lullaby = sleeper.has_status_effect(/datum/status_effect/heretic_echo_lullaby)
	lullaby.duration = world.time
	TEST_ASSERT(wait_for_qdeleted(lullaby, 1 SECONDS), "Дремота заканчивается по сроку.")
	TEST_ASSERT(sleeper.IsSleeping(), "Досмотревшая Колыбельную цель спит.")
	TEST_ASSERT(sleeper.AmountSleeping() > HERETIC_ECHO_LULLABY_SLEEP - 1 SECONDS && sleeper.AmountSleeping() <= HERETIC_ECHO_LULLABY_SLEEP + DAMAGE_PRECISION, "Сон длится 10 секунд: [sleeper.AmountSleeping()] дс.")
	TEST_ASSERT_EQUAL(sleeper.voluntary_sleep_until, 0, "Сон не записывается как добровольный.")
	TEST_ASSERT(heretic.hunt_target_ready(sleeper), "Спящая цель готова к обряду.")
	TEST_ASSERT(findtext(heretic_capture_block_reason(user, sleeper, "echo"), "приходит в себя"), "После сна цель минуту невосприимчива.")
	var/datum/status_effect/heretic_capture_immunity/rested = capture_immunity(sleeper, "echo")
	TEST_ASSERT(abs(rested.duration - world.time - HERETIC_ECHO_LULLABY_SLEEP - HERETIC_CAPTURE_IMMUNITY) < 1, "Минута невосприимчивости отсчитывается от пробуждения: [rested.duration - world.time] дс.")
	TEST_ASSERT(!echo.lullaby(user, sleeper), "Невосприимчивую цель не усыпить.")
	var/mob/living/carbon/human/last = allocate(/mob/living/carbon/human, locate(origin.x + 2, origin.y + 2, origin.z))
	echo.set_ringing(last)
	echo.combat_resource = 4
	TEST_ASSERT(echo.lullaby(user, last), "Четвёртая цель начинает засыпать.")
	lullaby = last.has_status_effect(/datum/status_effect/heretic_echo_lullaby)
	echo.on_death(user)
	TEST_ASSERT(QDELETED(lullaby), "Смерть еретика обрывает Колыбельную.")
	TEST_ASSERT(!last.IsSleeping(), "Без еретика цель не засыпает.")

/// Чужой голос звучит у своего интеркома с выбранным именем и пометкой, не уходит в эфир и пишется в лог с ключом еретика; шум поднимается там же.
/datum/unit_test/heretic_echo_voice
	var/list/heard = list()
	var/mob/living/keyed

/datum/unit_test/heretic_echo_voice/proc/on_heard(datum/source, list/hearing_args)
	SIGNAL_HANDLER
	heard += list(list("message" = hearing_args[HEARING_MESSAGE], "freq" = hearing_args[HEARING_RADIO_FREQ]))

/datum/unit_test/heretic_echo_voice/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_voice)
	var/mob/living/carbon/human/echo_chat_probe/user = allocate(/mob/living/carbon/human/echo_chat_probe, run_loc_floor_bottom_left)
	heretic.owner.transfer_to(user, TRUE)
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/datum/eldritch_knowledge/spell/echo_voice/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/echo_voice)
	var/obj/effect/proc_holder/spell/self/heretic_echo/voice/spell = knowledge.granted_spell
	TEST_ASSERT(istype(spell), "Знание выдаёт Чужой голос.")
	TEST_ASSERT_EQUAL(spell.charge_max, 20 SECONDS, "Перезарядка 20 секунд.")
	var/turf/origin = get_turf(user)
	var/obj/item/radio/intercom/intercom = allocate(/obj/item/radio/intercom, locate(origin.x + 3, origin.y, origin.z))
	var/mob/living/carbon/human/listener = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y, origin.z))
	RegisterSignal(listener, COMSIG_MOVABLE_HEAR, PROC_REF(on_heard))
	TEST_ASSERT(!echo.fake_voice(user, intercom, "Капитан", "Все в бар."), "Интерком без прослушки не говорит.")
	TEST_ASSERT(findtext(echo.echo_failure, "прослуш"), "Отказ называет прослушку: [echo.echo_failure]")
	TEST_ASSERT_EQUAL(length(heard), 0, "Отказ не произносит фразу.")
	TEST_ASSERT(echo.tap(intercom, user), "Прослушка стоит.")
	intercom.on = TRUE
	intercom.broadcasting = TRUE
	var/obj/machinery/telecomms/receiver/echo_radio_probe/receiver = allocate(/obj/machinery/telecomms/receiver/echo_radio_probe, locate(origin.x, origin.y + 3, origin.z))
	receiver.tracked_radio = intercom
	listener.say("Проверка микрофона.", language = /datum/language/common, ignore_spam = TRUE)
	var/transmitted = receiver.received
	TEST_ASSERT(transmitted > 0, "Интерком с включённым микрофоном передаёт по рации обычную речь рядом.")
	heard.Cut()
	keyed = user
	user.ckey = "echovoicetester"
	user.logging[num2text(LOG_SAY)] = list()
	TEST_ASSERT(echo.fake_voice(user, intercom, "Капитан", "Все в бар."), "Интерком говорит чужим голосом.")
	TEST_ASSERT_EQUAL(length(heard), 1, "Слушатель рядом слышит фразу один раз.")
	var/list/line = heard[1]
	TEST_ASSERT(findtext(line["message"], "Капитан"), "Звучит выбранное имя: [line["message"]]")
	TEST_ASSERT(findtext(line["message"], "(сквозь помехи)"), "Фраза несёт пометку помех: [line["message"]]")
	TEST_ASSERT(findtext(line["message"], "Все в бар."), "Звучит сама фраза: [line["message"]]")
	TEST_ASSERT_NULL(line["freq"], "Голос звучит вслух у интеркома, а не по радио.")
	TEST_ASSERT_EQUAL(user.count_shown("«Все в бар.»"), 0, "Своя фраза не возвращается через прослушку.")
	TEST_ASSERT_EQUAL(receiver.received, transmitted, "Микрофон прослушанного интеркома не передаёт чужой голос по рации.")
	var/list/say_log = user.logging[num2text(LOG_SAY)]
	TEST_ASSERT(length(say_log), "Фраза записана в лог речи.")
	var/list/entry = say_log[length(say_log)]
	TEST_ASSERT_EQUAL(entry["ckey"], "echovoicetester", "Лог хранит настоящий ключ еретика.")
	TEST_ASSERT(findtext(entry["what"], "Все в бар.") && findtext(entry["what"], "Капитан"), "Лог хранит фразу и чужое имя: [entry["what"]]")
	heard.Cut()
	TEST_ASSERT(!echo.fake_voice(user, intercom, "Очень длинное имя для проверки", "Фраза."), "Имя длиннее [HERETIC_ECHO_VOICE_NAME_LEN] символов отклоняется.")
	TEST_ASSERT(!echo.fake_voice(user, intercom, "<b>Капитан</b>", "Фраза."), "Имя с разметкой отклоняется.")
	for(var/code in list(0x200B, 0x202E, 0x2066))
		TEST_ASSERT(!echo.fake_voice(user, intercom, "Кап[ascii2text(code)]итан", "Фраза."), "Имя с невидимым символом [code] отклоняется.")
	TEST_ASSERT(!echo.fake_voice(user, intercom, "Капитан", "   "), "Пустая фраза отклоняется.")
	TEST_ASSERT_EQUAL(length(heard), 0, "Отказы не произносят фраз.")
	TEST_ASSERT(echo.fake_voice(user, intercom, "Капитан", "<b>Жирный</b> текст"), "Фраза с разметкой звучит очищенной.")
	line = heard[1]
	TEST_ASSERT(!findtext(line["message"], "<b>"), "Разметка фразы экранируется: [line["message"]]")
	user.logging[num2text(LOG_GAME)] = list()
	TEST_ASSERT(!echo.fake_noise(user, intercom, "Неизвестный шум"), "Неизвестный шум отклоняется.")
	TEST_ASSERT(echo.fake_noise(user, intercom, "Крик"), "Интерком поднимает шум.")
	var/list/game_log = user.logging[num2text(LOG_GAME)]
	TEST_ASSERT_EQUAL(length(game_log), 1, "Шум записан в лог один раз.")
	var/list/noise_entry = game_log[1]
	TEST_ASSERT_EQUAL(noise_entry["ckey"], "echovoicetester", "Лог шума хранит настоящий ключ еретика.")
	user.ckey = null
	keyed = null

/datum/unit_test/heretic_echo_voice/Destroy()
	if(keyed)
		keyed.ckey = null
	keyed = null
	heard = null
	return ..()

/// Тишина, второй режим «Уйти в эфир» со своей перезарядкой: 4 секунды почти невидим и без шагов; урон, атака и заклинание обрывают её, облик и шаги возвращаются; в наручниках недоступна.
/datum/unit_test/heretic_echo_hush/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_ether)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/datum/eldritch_knowledge/spell/echo_ether/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/echo_ether)
	var/obj/effect/proc_holder/spell/self/heretic_echo/ether/spell = knowledge.granted_spell
	TEST_ASSERT(istype(spell), "Знание выдаёт «Уйти в эфир».")
	spell.perform(list(user), user = user)
	TEST_ASSERT_NOTNULL(user.has_status_effect(/datum/status_effect/heretic_echo_hush), "Вдали от интеркома способность сразу включает Тишину.")
	TEST_ASSERT(abs(spell.hush_cooldown - world.time - 60 SECONDS) < 1, "Тишина перезаряжается 60 секунд: [spell.hush_cooldown - world.time] дс.")
	TEST_ASSERT(COOLDOWN_FINISHED(spell, ether_cooldown), "Тишина не трогает перезарядку эфира.")
	qdel(user.has_status_effect(/datum/status_effect/heretic_echo_hush))
	var/alpha_before = user.alpha
	TEST_ASSERT(echo.hush(user), "Тишина накрывает еретика.")
	var/datum/status_effect/heretic_echo_hush/hush = user.has_status_effect(/datum/status_effect/heretic_echo_hush)
	TEST_ASSERT_NOTNULL(hush, "Тишина действует.")
	TEST_ASSERT(abs(hush.duration - world.time - HERETIC_ECHO_HUSH_DURATION) < 1, "Тишина длится 4 секунды.")
	TEST_ASSERT_EQUAL(user.alpha, HERETIC_ECHO_HUSH_ALPHA, "Еретик почти невидим.")
	TEST_ASSERT(HAS_TRAIT(user, TRAIT_SILENT_STEP), "Шаги еретика не слышны.")
	TEST_ASSERT(!echo.hush(user), "Вторая Тишина поверх первой не накладывается.")
	user.apply_damage(5, BRUTE)
	TEST_ASSERT(QDELETED(hush), "Урон обрывает Тишину.")
	TEST_ASSERT_EQUAL(user.alpha, alpha_before, "Урон возвращает облик.")
	TEST_ASSERT(!HAS_TRAIT(user, TRAIT_SILENT_STEP), "Урон возвращает шаги.")
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	var/obj/item/kitchen/knife/knife = allocate(/obj/item/kitchen/knife, user)
	user.put_in_hands(knife)
	user.a_intent = INTENT_HARM
	TEST_ASSERT(echo.hush(user), "Тишина снова доступна.")
	hush = user.has_status_effect(/datum/status_effect/heretic_echo_hush)
	knife.attack(victim, user)
	TEST_ASSERT(QDELETED(hush), "Атака обрывает Тишину.")
	TEST_ASSERT_EQUAL(user.alpha, alpha_before, "Атака возвращает облик.")
	TEST_ASSERT(echo.hush(user), "Тишина доступна после атаки.")
	hush = user.has_status_effect(/datum/status_effect/heretic_echo_hush)
	echo.combat_power.perform(list(user), user = user)
	TEST_ASSERT(QDELETED(hush), "Заклинание обрывает Тишину.")
	TEST_ASSERT(!HAS_TRAIT(user, TRAIT_SILENT_STEP), "Заклинание возвращает шаги.")
	TEST_ASSERT(echo.hush(user), "Тишина доступна после заклинания.")
	hush = user.has_status_effect(/datum/status_effect/heretic_echo_hush)
	user.throw_item(get_turf(victim))
	TEST_ASSERT(QDELETED(hush), "Бросок обрывает Тишину.")
	TEST_ASSERT(echo.hush(user), "Тишина доступна после броска.")
	hush = user.has_status_effect(/datum/status_effect/heretic_echo_hush)
	user.RangedAttack(victim)
	TEST_ASSERT(QDELETED(hush), "Дальняя атака обрывает Тишину.")
	var/obj/item/gun/ballistic/automatic/c20r/unrestricted/gun = allocate(/obj/item/gun/ballistic/automatic/c20r/unrestricted, get_turf(user))
	TEST_ASSERT(user.put_in_hands(gun), "Еретик берёт оружие.")
	gun.burst_size = 1
	TEST_ASSERT(echo.hush(user), "Тишина доступна после дальней атаки.")
	hush = user.has_status_effect(/datum/status_effect/heretic_echo_hush)
	gun.last_fire = world.time - gun.fire_delay - 1
	gun.process_fire(locate(user.x, user.y + 3, user.z), user)
	TEST_ASSERT(QDELETED(hush), "Выстрел обрывает Тишину.")
	TEST_ASSERT_EQUAL(user.alpha, alpha_before, "Выстрел возвращает облик.")
	user.alpha = 200
	TEST_ASSERT(echo.hush(user), "Тишина накрывает полупрозрачного еретика.")
	hush = user.has_status_effect(/datum/status_effect/heretic_echo_hush)
	hush.duration = world.time
	TEST_ASSERT(wait_for_qdeleted(hush, 1 SECONDS), "Тишина заканчивается по сроку.")
	TEST_ASSERT_EQUAL(user.alpha, 200, "Срок возвращает прежнюю прозрачность.")
	TEST_ASSERT(!HAS_TRAIT(user, TRAIT_SILENT_STEP), "Срок возвращает шаги.")
	user.alpha = alpha_before
	user.handcuffed = allocate(/obj/item/restraints/handcuffs, user)
	user.update_handcuffed()
	TEST_ASSERT(!echo.hush(user), "В наручниках Тишина недоступна.")
	TEST_ASSERT(findtext(echo.echo_failure, "наручниках"), "Отказ называет наручники: [echo.echo_failure]")
	user.uncuff()
	TEST_ASSERT(echo.hush(user), "Без наручников Тишина работает.")
	hush = user.has_status_effect(/datum/status_effect/heretic_echo_hush)
	echo.on_death(user)
	TEST_ASSERT(QDELETED(hush), "Смерть обрывает Тишину.")
	TEST_ASSERT_EQUAL(user.alpha, alpha_before, "Смерть возвращает облик.")

/// Лира ставит резонатор щелчком по полу в намерении «Помощь»: единица резонанса, не больше двух, раз в 8 секунд, только в руке создателя.
/datum/unit_test/heretic_echo_fork_resonator
	var/afterattack_signals = 0

/datum/unit_test/heretic_echo_fork_resonator/proc/count_afterattack(datum/source)
	SIGNAL_HANDLER
	afterattack_signals++

/datum/unit_test/heretic_echo_fork_resonator/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_heretic(center)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_fork)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/datum/eldritch_knowledge/echo_fork/recipe = heretic.get_knowledge(/datum/eldritch_knowledge/echo_fork)
	TEST_ASSERT(recipe.on_finished_recipe(user, list(), center), "Обряд создаёт лиру.")
	var/obj/item/heretic_path_relic/echo_fork/fork = recipe.new_path_relic_ref.resolve()
	allocated += fork
	echo.combat_resource = 4
	var/turf/first_spot = locate(center.x + 2, center.y, center.z)
	var/turf/second_spot = locate(center.x, center.y + 2, center.z)
	TEST_ASSERT(!fork.afterattack(first_spot, user, FALSE), "Лира на полу не ставит резонатор.")
	user.put_in_hands(fork)
	user.a_intent = INTENT_HARM
	fork.afterattack(first_spot, user, FALSE)
	TEST_ASSERT_EQUAL(length(echo.resonators), 0, "Вне намерения «Помощь» лира не ставит резонатор.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 4, "Промах лирой не тратит резонанс.")
	user.a_intent = INTENT_HELP
	RegisterSignal(fork, COMSIG_ITEM_AFTERATTACK, PROC_REF(count_afterattack))
	TEST_ASSERT(fork.afterattack(first_spot, user, FALSE), "Щелчок лирой по полу в «Помощи» ставит резонатор.")
	UnregisterSignal(fork, COMSIG_ITEM_AFTERATTACK)
	TEST_ASSERT_EQUAL(afterattack_signals, 1, "Щелчок лирой по полу доходит до сигналов предмета.")
	TEST_ASSERT_EQUAL(length(echo.resonators), 1, "Резонатор появился.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 3, "Резонатор стоит единицу резонанса.")
	var/obj/structure/heretic_echo_resonator/resonator = echo.resonators[1]
	TEST_ASSERT_EQUAL(get_turf(resonator), first_spot, "Резонатор стоит на выбранной клетке.")
	TEST_ASSERT(resonator.valid_source(), "Резонатор лиры проводит волны.")
	TEST_ASSERT(!fork.afterattack(second_spot, user, FALSE), "Следующий резонатор ждёт перезарядки лиры.")
	COOLDOWN_RESET(fork, resonator_cooldown)
	TEST_ASSERT(!fork.afterattack(first_spot, user, FALSE), "На занятую клетку второй резонатор не встаёт.")
	TEST_ASSERT(fork.afterattack(second_spot, user, FALSE), "Второй резонатор ставится после перезарядки.")
	COOLDOWN_RESET(fork, resonator_cooldown)
	TEST_ASSERT(!fork.afterattack(locate(center.x + 2, center.y + 2, center.z), user, FALSE), "Третий резонатор не обходит предел.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 2, "Отказы не тратят резонанс.")
	TEST_ASSERT(fork.afterattack(resonator, user, FALSE), "Щелчок по своему резонатору по-прежнему выбирает узел.")
	TEST_ASSERT_EQUAL(echo.conductor_ref?.resolve(), resonator, "Выбранный узел запомнен.")
	var/datum/antagonist/heretic/other = allocate_heretic(get_step(center, NORTH))
	other.selected_path = PATH_ECHO
	other.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	other.gain_knowledge(/datum/eldritch_knowledge/echo_fork)
	user.dropItemToGround(fork, TRUE)
	other.owner.current.put_in_hands(fork)
	COOLDOWN_RESET(fork, resonator_cooldown)
	qdel(resonator)
	TEST_ASSERT(!fork.afterattack(locate(center.x + 3, center.y + 3, center.z), other.owner.current, FALSE), "Чужая лира не ставит резонатор.")

/// Начало обряда обрывает Колыбельную без сна, даже если дремота уже досмотрена; невосприимчивость остаётся.
/datum/unit_test/heretic_echo_lullaby_sacrifice/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_lullaby)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(get_step(user, EAST), EAST))
	echo.set_ringing(victim)
	echo.combat_resource = 4
	TEST_ASSERT(echo.lullaby(user, victim), "Звенящая цель начинает засыпать.")
	var/datum/status_effect/heretic_echo_lullaby/lullaby = victim.has_status_effect(/datum/status_effect/heretic_echo_lullaby)
	lullaby.duration = world.time - 1
	SEND_SIGNAL(victim, COMSIG_LIVING_HERETIC_SACRIFICE_STARTING)
	TEST_ASSERT(QDELETED(lullaby), "Начало обряда обрывает Колыбельную.")
	TEST_ASSERT(!victim.IsSleeping(), "Оборванная обрядом Колыбельная не усыпляет.")
	TEST_ASSERT_NOTNULL(capture_immunity(victim, "echo"), "После Колыбельной невосприимчивость остаётся.")

/// Колыбельная обрывается, когда цель уносят в шкафу дальше пяти клеток, хотя сама цель не двигалась.
/datum/unit_test/heretic_echo_lullaby_container/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_lullaby)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/turf/origin = get_turf(user)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, locate(origin.x + 2, origin.y, origin.z))
	echo.set_ringing(victim)
	echo.combat_resource = 4
	TEST_ASSERT(echo.lullaby(user, victim), "Звенящая цель начинает засыпать.")
	var/sung_at = world.time
	var/datum/status_effect/heretic_echo_lullaby/lullaby = victim.has_status_effect(/datum/status_effect/heretic_echo_lullaby)
	var/obj/structure/closet/locker = allocate(/obj/structure/closet, get_turf(victim))
	victim.forceMove(locker)
	TEST_ASSERT(!QDELETED(lullaby), "В шкафу рядом Колыбельная продолжается.")
	user.forceMove(locate(origin.x - 1, origin.y, origin.z))
	locker.forceMove(locate(origin.x + 5, origin.y, origin.z))
	TEST_ASSERT(wait_for_qdeleted(lullaby, 1 SECONDS), "Унесённая в шкафу цель просыпается.")
	TEST_ASSERT(lullaby.interrupted && world.time - sung_at < HERETIC_ECHO_LULLABY_DROWSE, "Колыбельная оборвана раньше конца дремоты: [world.time - sung_at] дс.")
	TEST_ASSERT(!victim.IsSleeping(), "Унесённая цель не засыпает.")
	var/datum/heretic_path/path = GLOB.heretic_paths[PATH_ECHO]
	TEST_ASSERT(findtext(path.combat_practice, "не дальше пяти клеток"), "Полигон предупреждает держать мишень в пяти клетках.")

/// Дверь Эха: уснувшую от своей Колыбельной цель клик «Помощи» не будит, изнанка принимает её, хоть общая передышка захватов идёт, а 2 секунды растолкать будят; готовая цель - только у своего интеркома; выходы - свои интеркомы, снятые не в счёт.
/datum/unit_test/heretic_echo_pocket_door/Run()
	allocated += new /datum/heretic_test_station_level(run_loc_floor_bottom_left.z)
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_ECHO)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_lullaby)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/turf/spot = get_step(user, EAST)
	var/mob/living/carbon/human/victim = allocate_hunt_victim(heretic, spot)
	TEST_ASSERT_NULL(echo.pocket_door(user, victim), "Бодрствующую цель Эхо не уводит.")
	echo.set_ringing(victim)
	echo.combat_resource = 4
	TEST_ASSERT(echo.lullaby(user, victim), "Цель начинает засыпать.")
	var/datum/status_effect/heretic_echo_lullaby/lullaby = victim.has_status_effect(/datum/status_effect/heretic_echo_lullaby)
	lullaby.duration = world.time
	TEST_ASSERT(wait_for_qdeleted(lullaby, 1 SECONDS), "Колыбельная досмотрена.")
	TEST_ASSERT(victim.IsSleeping(), "Цель спит.")
	var/mob/living/carbon/human/helper = allocate(/mob/living/carbon/human, get_step(spot, NORTH))
	var/sleep_left = victim.AmountSleeping()
	victim.help_shake_act(helper)
	TEST_ASSERT(LAZYFIND(helper.do_afters, victim), "Клик «Помощи» начинает настоящую попытку растолкать.")
	helper.forceMove(get_step(helper, EAST))
	TEST_ASSERT(victim.IsSleeping() && victim.AmountSleeping() >= sleep_left - 1, "Клик «Помощи» не будит и не укорачивает сон: [victim.AmountSleeping()] дс.")
	TEST_ASSERT(findtext(heretic_capture_block_reason(user, victim, "sand"), "другого захвата"), "Общая передышка захватов идёт.")
	var/list/door = echo.pocket_door(user, victim)
	TEST_ASSERT_NOTNULL(door, "Уснувшую от своей Колыбельной цель Эхо уводит.")
	TEST_ASSERT(heretic.pocket_pull(user, victim, spot, door["time"], door["check"], door["text"]), "Изнанка принимает спящую цель, несмотря на передышку.")
	TEST_ASSERT(heretic.pocket_holds(victim), "Цель в изнанке.")
	TEST_ASSERT(victim.IsSleeping(), "В изнанке цель спит дальше.")
	heretic.pocket.collapse("проверка")
	SEND_SIGNAL(victim, COMSIG_LIVING_HERETIC_CAPTURE_SHAKEN, helper)
	TEST_ASSERT(!victim.IsSleeping(), "Растолканная цель просыпается.")
	TEST_ASSERT(!echo.knocked_out_by_capture(victim), "Проснувшуюся цель Эхо больше не уводит как спящую.")

	var/turf/dozer_spot = get_step(user, NORTH)
	var/mob/living/carbon/human/dozer = allocate(/mob/living/carbon/human, dozer_spot)
	dozer.Sleeping(10 SECONDS)
	TEST_ASSERT(heretic.hunt_target_ready(dozer), "Усыплённая чужим средством цель готова к обряду.")
	TEST_ASSERT_NULL(echo.pocket_door(user, dozer), "Готовую цель без Колыбельной вдали от интеркома Эхо не уводит.")
	var/obj/item/radio/intercom/intercom = allocate(/obj/item/radio/intercom, locate(dozer_spot.x + HERETIC_ECHO_TAP_DOOR_RANGE, dozer_spot.y, dozer_spot.z))
	TEST_ASSERT(echo.tap(intercom, user), "Интерком прослушан.")
	TEST_ASSERT_NOTNULL(echo.pocket_door(user, dozer), "Готовую цель у своего интеркома Эхо уводит.")
	var/list/exits = echo.pocket_exits(user)
	TEST_ASSERT_EQUAL(length(exits), 1, "Выход - свой интерком.")
	TEST_ASSERT(findtext(exits[1], "Интерком - "), "Выход подписан интеркомом и отделом: [exits[1]]")
	TEST_ASSERT_EQUAL(exits[exits[1]], get_turf(intercom), "Выход у своего интеркома.")
	echo.untap(intercom)
	TEST_ASSERT_EQUAL(length(echo.pocket_exits(user)), 0, "Снятая прослушка больше не выход.")
	TEST_ASSERT_NULL(echo.pocket_door(user, dozer), "Без прослушки готовую цель Эхо не уводит.")

/datum/unit_test/heretic_echo_ether
	var/ether_done = FALSE
	var/ether_result

/datum/unit_test/heretic_echo_ether/proc/ether_in_background(datum/eldritch_knowledge/base_echo/echo, mob/living/user, obj/item/radio/intercom/from_tap, obj/item/radio/intercom/to_tap)
	ether_result = echo.ether(user, from_tap, to_tap)
	ether_done = TRUE

/obj/effect/proc_holder/spell/self/heretic_echo/ether/answer_fixture
	var/answer
	var/list/offered

/obj/effect/proc_holder/spell/self/heretic_echo/ether/answer_fixture/choose_exit(mob/living/user, list/choices)
	offered = choices.Copy()
	return answer

/// Уйти в эфир: вплотную к своему интеркому за полторы секунды и единицу резонанса еретик выходит у другого своего интеркома на этом уровне, и тот хрипит; отказы - вдали, к чужому или тому же интеркому, на другой уровень, без резонанса, в наручниках, при шаге; у интеркома Тишина - второй выбор; у режимов свои перезарядки 45 и 60 секунд, после одного другой готов сразу.
/datum/unit_test/heretic_echo_ether/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_heretic(origin)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_ether)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/datum/eldritch_knowledge/spell/echo_ether/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/echo_ether)
	var/obj/effect/proc_holder/spell/self/heretic_echo/ether/spell = knowledge.granted_spell
	TEST_ASSERT(istype(spell), "Седьмая ступень Эха выдаёт «Уйти в эфир».")
	TEST_ASSERT(spell.charge_max <= 1 SECONDS, "Общая перезарядка кнопки не дольше секунды: режимы ждут только свою.")
	TEST_ASSERT_EQUAL(HERETIC_ECHO_ETHER_COOLDOWN, 45 SECONDS, "Эфир перезаряжается 45 секунд.")
	var/datum/heretic_path/path = GLOB.heretic_paths[PATH_ECHO]
	TEST_ASSERT_EQUAL(path.knowledge[7], /datum/eldritch_knowledge/spell/echo_ether, "«Уйти в эфир» - седьмая ступень.")
	var/obj/item/radio/intercom/near_tap = allocate(/obj/item/radio/intercom, get_step(origin, EAST))
	var/obj/item/radio/intercom/far_tap = allocate(/obj/item/radio/intercom, locate(origin.x + 4, origin.y + 4, origin.z))
	var/obj/item/radio/intercom/plain = allocate(/obj/item/radio/intercom, locate(origin.x + 4, origin.y, origin.z))
	TEST_ASSERT(echo.tap(near_tap, user), "Ближний интерком прослушан.")
	TEST_ASSERT(echo.tap(far_tap, user), "Дальний интерком прослушан.")
	echo.combat_resource = 0
	TEST_ASSERT(!echo.ether(user, near_tap, far_tap), "Без резонанса в эфир не уйти.")
	TEST_ASSERT(findtext(echo.echo_failure, "резонанс"), "Отказ называет резонанс: [echo.echo_failure]")
	echo.combat_resource = 2
	user.forceMove(locate(origin.x, origin.y + 3, origin.z))
	TEST_ASSERT(!echo.ether(user, near_tap, far_tap), "Вдали от своего интеркома в эфир не уйти.")
	TEST_ASSERT(findtext(echo.echo_failure, "вплотную"), "Отказ просит встать у интеркома: [echo.echo_failure]")
	TEST_ASSERT_EQUAL(length(echo.ether_choices(user)), 0, "Вдали от интеркома выходов нет.")
	user.forceMove(origin)
	TEST_ASSERT(!echo.ether(user, near_tap, plain), "Выйти можно только из своего интеркома.")
	TEST_ASSERT(!echo.ether(user, near_tap, near_tap), "Выйти из того же интеркома нельзя.")
	var/obj/item/radio/intercom/remote_tap = allocate(/obj/item/radio/intercom, locate(origin.x + 2, origin.y + 4, origin.z))
	TEST_ASSERT(echo.tap(remote_tap, user), "Третий интерком прослушан.")
	var/turf/elsewhere = locate(origin.x, origin.y, origin.z > 1 ? origin.z - 1 : origin.z + 1)
	TEST_ASSERT_NOTNULL(elsewhere, "Есть клетка на другом уровне.")
	remote_tap.forceMove(elsewhere)
	TEST_ASSERT(!echo.ether(user, near_tap, remote_tap), "К интеркому на другом уровне в эфир не уйти.")
	TEST_ASSERT(findtext(echo.echo_failure, "другом уровне"), "Отказ называет уровень: [echo.echo_failure]")
	var/list/choices = echo.ether_choices(user)
	TEST_ASSERT_EQUAL(length(choices), 1, "Выход - только другой свой интерком на этом уровне.")
	TEST_ASSERT_EQUAL(choices[choices[1]], far_tap, "Выход ведёт к дальнему интеркому.")
	TEST_ASSERT(findtext(choices[1], "Интерком - "), "Выход подписан интеркомом и отделом: [choices[1]]")
	INVOKE_ASYNC(src, PROC_REF(ether_in_background), echo, user, near_tap, far_tap)
	TEST_ASSERT(!ether_done, "Уход в эфир идёт каналом.")
	user.forceMove(get_step(origin, NORTH))
	TEST_ASSERT(wait_for_var(src, NAMEOF(src, ether_done), TRUE, HERETIC_ECHO_ETHER_TIME * 2), "Канал завершается.")
	TEST_ASSERT(!ether_result, "Шаг срывает уход в эфир.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 2, "Сорванный уход не тратит резонанс.")
	user.forceMove(origin)
	var/mob/living/carbon/human/echo_chat_probe/listener = allocate(/mob/living/carbon/human/echo_chat_probe, locate(origin.x + 3, origin.y + 3, origin.z))
	var/started = world.time
	TEST_ASSERT(echo.ether(user, near_tap, far_tap), "У своего интеркома еретик уходит в эфир.")
	TEST_ASSERT(world.time - started >= HERETIC_ECHO_ETHER_TIME - 1, "Уход занимает [HERETIC_ECHO_ETHER_TIME / (1 SECONDS)] с: [world.time - started] дс.")
	TEST_ASSERT_EQUAL(HERETIC_ECHO_ETHER_TIME, 1.5 SECONDS, "Уход в эфир длится полторы секунды.")
	TEST_ASSERT_EQUAL(get_turf(user), get_turf(far_tap), "Еретик выходит у дальнего интеркома.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 2 - HERETIC_ECHO_ETHER_COST, "Уход стоит [HERETIC_ECHO_ETHER_COST] резонанса.")
	TEST_ASSERT_EQUAL(HERETIC_ECHO_ETHER_COST, 1, "Уход в эфир стоит единицу резонанса.")
	TEST_ASSERT(listener.count_shown("хрипит") >= 1, "Динамик на выходе хрипит, рядом это слышно.")
	user.handcuffed = allocate(/obj/item/restraints/handcuffs, user)
	user.update_handcuffed()
	TEST_ASSERT(!echo.ether(user, far_tap, near_tap), "В наручниках в эфир не уйти.")
	TEST_ASSERT(findtext(echo.echo_failure, "наручниках"), "Отказ называет наручники: [echo.echo_failure]")
	user.uncuff()

	user.forceMove(origin)
	var/obj/effect/proc_holder/spell/self/heretic_echo/ether/answer_fixture/fixture = new
	user.mind.AddSpell(fixture)
	fixture.answer = "Тишина"
	TEST_ASSERT(fixture.cast_check(FALSE, user), "Кнопка готова.")
	fixture.perform(list(user), user = user)
	TEST_ASSERT_EQUAL(length(fixture.offered), 2, "У интеркома способность предлагает выход и Тишину.")
	TEST_ASSERT("Тишина" in fixture.offered, "Второй выбор у интеркома - Тишина.")
	TEST_ASSERT_NOTNULL(user.has_status_effect(/datum/status_effect/heretic_echo_hush), "Выбранная Тишина накрывает еретика.")
	TEST_ASSERT_EQUAL(get_turf(user), origin, "Тишина оставляет еретика на месте.")
	TEST_ASSERT(abs(fixture.hush_cooldown - world.time - 60 SECONDS) < 1, "Тишина перезаряжается 60 секунд.")
	TEST_ASSERT(COOLDOWN_FINISHED(fixture, ether_cooldown), "Тишина не запускает перезарядку эфира.")
	qdel(user.has_status_effect(/datum/status_effect/heretic_echo_hush))
	var/exit_label = fixture.offered[1]
	TEST_ASSERT(wait_for_var(fixture, "charge_counter", fixture.charge_max, 3 SECONDS), "Кнопка готова через секунду после Тишины.")
	TEST_ASSERT(fixture.cast_check(FALSE, user), "Сразу после Тишины кнопка нажимается.")
	fixture.answer = exit_label
	fixture.offered = null
	echo.combat_resource = 2
	fixture.perform(list(user), user = user)
	TEST_ASSERT_EQUAL(get_turf(user), get_turf(far_tap), "Сразу после Тишины уход в эфир готов.")
	TEST_ASSERT(!("Тишина" in fixture.offered), "Тишина на своей перезарядке не предлагается.")
	TEST_ASSERT(abs(fixture.ether_cooldown - world.time - HERETIC_ECHO_ETHER_COOLDOWN) < 1, "Эфир перезаряжается [HERETIC_ECHO_ETHER_COOLDOWN / (1 SECONDS)] секунд.")
	user.forceMove(origin)
	TEST_ASSERT(wait_for_var(fixture, "charge_counter", fixture.charge_max, 3 SECONDS), "Кнопка готова через секунду после эфира.")
	fixture.offered = null
	fixture.perform(list(user), user = user)
	TEST_ASSERT_NULL(fixture.offered, "На перезарядке эфира выход не предлагается.")
	TEST_ASSERT_EQUAL(get_turf(user), origin, "Эфир на своей перезарядке не уводит.")
	TEST_ASSERT_NULL(user.has_status_effect(/datum/status_effect/heretic_echo_hush), "Тишина на своей перезарядке не включается.")
	COOLDOWN_RESET(fixture, hush_cooldown)
	TEST_ASSERT(wait_for_var(fixture, "charge_counter", fixture.charge_max, 3 SECONDS), "Кнопка снова готова.")
	fixture.perform(list(user), user = user)
	TEST_ASSERT_NOTNULL(user.has_status_effect(/datum/status_effect/heretic_echo_hush), "Сразу после эфира Тишина готова.")
	TEST_ASSERT(!COOLDOWN_FINISHED(fixture, ether_cooldown), "Тишина не сбрасывает перезарядку эфира.")
	qdel(fixture)

/// Колыбельная поёт своим напевом: ноты летят от поющего к цели и гаснут, над головой своя нота, а не перекрашенная метка.
/datum/unit_test/heretic_echo_lullaby_song/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_lullaby)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/turf/origin = get_turf(user)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, locate(origin.x + 3, origin.y, origin.z))
	echo.set_ringing(victim)
	echo.combat_resource = 4
	var/list/before = list_vfx_bursts(origin)
	TEST_ASSERT(echo.lullaby(user, victim), "Колыбельная начинается.")
	var/obj/effect/temp_visual/heretic_vfx/burst/notes = find_vfx_burst(origin, /particles/heretic_ascension/echo/lullaby, before)
	TEST_ASSERT_NOTNULL(notes, "Ноты вылетают от поющего.")
	var/list/states = icon_states('modular_bluemoon/icons/obj/heretic_echo_effects.dmi')
	TEST_ASSERT(("echo_note_1" in states) && ("echo_note_2" in states), "Ноты Колыбельной нарисованы.")
	var/datum/status_effect/heretic_echo_lullaby/lullaby = victim.has_status_effect(/datum/status_effect/heretic_echo_lullaby)
	TEST_ASSERT_EQUAL(lullaby.note.icon_state, "echo_lullaby_note", "Над головой своя нота Колыбельной.")
	TEST_ASSERT("echo_lullaby_note" in states, "Нота над головой нарисована.")
	lullaby.duration = world.time
	TEST_ASSERT(wait_for_qdeleted(lullaby, 1 SECONDS), "Дремота заканчивается по сроку.")
	TEST_ASSERT(victim.IsSleeping(), "Цель засыпает под колыбельную.")
	TEST_ASSERT(wait_for_qdeleted(notes, 3 SECONDS), "Ноты долетают и гаснут.")

/// Прислушаться: база выдаёт способность; у прослушки видны силуэты живых в пяти клетках, но не мёртвых, не дальних и не самого еретика; сводка называет цель охоты у динамика.
/datum/unit_test/heretic_echo_listen/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_ECHO)
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/carbon/human/echo_chat_probe/user = allocate(/mob/living/carbon/human/echo_chat_probe, locate(origin.x + 2, origin.y + 3, origin.z))
	var/mob/living/old_body = heretic.owner.current
	heretic.owner.transfer_to(user, TRUE)
	qdel(old_body)
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	TEST_ASSERT(istype(echo.listen_spell) && (echo.listen_spell in user.mind.spell_list), "База Эха выдаёт «Прислушаться».")
	TEST_ASSERT(echo.listen_spell.action_icon_state in icon_states(echo.listen_spell.action_icon), "Значок «Прислушаться» нарисован.")
	TEST_ASSERT_NULL(echo.listen(user), "Без прослушки слушать нечем.")
	TEST_ASSERT(findtext(echo.echo_failure, "прослушку"), "Отказ просит поставить прослушку: [echo.echo_failure]")
	var/obj/item/radio/intercom/intercom = allocate(/obj/item/radio/intercom, origin)
	TEST_ASSERT(echo.tap(intercom, user), "Интерком прослушан.")
	var/mob/living/carbon/human/prey = allocate_hunt_victim(heretic, locate(origin.x + 1, origin.y + 1, origin.z))
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y, origin.z))
	var/mob/living/carbon/human/corpse = allocate(/mob/living/carbon/human, locate(origin.x, origin.y + 2, origin.z))
	corpse.death()
	var/mob/living/carbon/human/far = allocate(/mob/living/carbon/human, locate(origin.x + 6, origin.y + 1, origin.z))
	var/list/shown = echo.listen(user)
	TEST_ASSERT(islist(shown), "У своего интеркома еретик прислушивается: [echo.echo_failure]")
	var/turf/viewpoint = get_turf(user)
	var/list/marked = list()
	for(var/image/visual as anything in shown)
		TEST_ASSERT_EQUAL(visual.loc, viewpoint, "Образ держится на клетке еретика, которую тот видит всегда.")
		TEST_ASSERT_EQUAL(visual.plane, ABOVE_LIGHTING_PLANE, "Силуэт виден и в темноте.")
		marked["[visual.pixel_x],[visual.pixel_y]"] = TRUE
	for(var/mob/living/heard in list(prey, crew))
		TEST_ASSERT(marked["[(heard.x - viewpoint.x) * world.icon_size],[(heard.y - viewpoint.y) * world.icon_size]"], "Живой у прослушки виден силуэтом: [heard.x],[heard.y].")
	for(var/mob/living/unheard in list(corpse, far, user))
		TEST_ASSERT(!marked["[(unheard.x - viewpoint.x) * world.icon_size],[(unheard.y - viewpoint.y) * world.icon_size]"], "Мёртвый, дальний и сам еретик силуэтом не видны: [unheard.x],[unheard.y].")
	TEST_ASSERT(marked["[(intercom.x - viewpoint.x) * world.icon_size],[(intercom.y - viewpoint.y) * world.icon_size]"], "Интерком отзывается кольцом.")
	TEST_ASSERT_EQUAL(length(shown), 3, "Два силуэта и кольцо интеркома.")
	TEST_ASSERT_EQUAL(user.count_shown("живых рядом - 2"), 1, "Сводка считает живых у интеркома: [jointext(user.shown, " | ")]")
	TEST_ASSERT_EQUAL(user.count_shown("цель охоты у самого динамика"), 1, "Сводка называет цель охоты у динамика: [jointext(user.shown, " | ")]")
	prey.forceMove(locate(origin.x + 5, origin.y, origin.z))
	echo.listen(user)
	TEST_ASSERT_EQUAL(user.count_shown("цель охоты в 5 клетках от динамика"), 1, "Дальше трёх клеток сводка называет расстояние: [jointext(user.shown, " | ")]")

/// Прослушанный динамик через полторы секунды глухо повторяет два последних слова чужой фразы, не чаще раза в 10 секунд; снятая прослушка молчит.
/datum/unit_test/heretic_echo_tap_repeat/Run()
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_ECHO)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/turf/origin = get_turf(user)
	var/obj/item/radio/intercom/intercom = allocate(/obj/item/radio/intercom, locate(origin.x + 2, origin.y + 2, origin.z))
	TEST_ASSERT(echo.tap(intercom, user), "Интерком прослушан.")
	var/mob/living/carbon/human/echo_chat_probe/crew = allocate(/mob/living/carbon/human/echo_chat_probe, locate(origin.x + 3, origin.y + 2, origin.z))
	crew.say("Встречаемся у шлюза в полночь.", language = /datum/language/common, ignore_spam = TRUE)
	TEST_ASSERT_EQUAL(crew.count_shown("глухо доносится"), 0, "Динамик повторяет не сразу.")
	sleep(HERETIC_ECHO_REPEAT_DELAY + 2)
	TEST_ASSERT_EQUAL(crew.count_shown("«...в полночь.»"), 1, "Динамик глухо повторяет два последних слова: [jointext(crew.shown, " | ")]")
	crew.say("Ещё одна фраза рядом.", language = /datum/language/common, ignore_spam = TRUE)
	sleep(HERETIC_ECHO_REPEAT_DELAY + 2)
	TEST_ASSERT_EQUAL(crew.count_shown("глухо доносится"), 1, "Динамик повторяет не чаще раза в 10 секунд.")
	echo.untap(intercom)
	TEST_ASSERT(!(intercom in echo.tap_repeat_ready), "Снятая прослушка забывает свою задержку.")
	crew.say("Теперь никто не слушает.", language = /datum/language/common, ignore_spam = TRUE)
	sleep(HERETIC_ECHO_REPEAT_DELAY + 2)
	TEST_ASSERT_EQUAL(crew.count_shown("глухо доносится"), 1, "Чистый интерком ничего не повторяет.")

/// Долгое послезвучие: пустой запас восстанавливается до двух, удар клинком на полном запасе оставляет Остаточный звон; без знания ни того, ни другого.
/datum/unit_test/heretic_echo_sustain/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/obj/item/melee/sickly_blade/echo/blade = allocate(/obj/item/melee/sickly_blade/echo)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(user, EAST))
	user.a_intent = INTENT_HARM
	echo.combat_resource = echo.combat_resource_max
	blade.attack(victim, user)
	TEST_ASSERT_NULL(victim.has_status_effect(/datum/status_effect/heretic_echo_ringing), "Без Долгого послезвучия полный запас не звенит.")
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_sustain)
	TEST_ASSERT_EQUAL(echo.combat_resource_max, 5, "Знание поднимает запас до 5.")
	echo.combat_resource = 0
	for(var/expected in list(1, HERETIC_ECHO_SUSTAIN_FLOOR, HERETIC_ECHO_SUSTAIN_FLOOR))
		COOLDOWN_RESET(echo, ascended_resonance)
		echo.on_life(user)
		TEST_ASSERT_EQUAL(echo.combat_resource, expected, "Пустой запас восстанавливается до [HERETIC_ECHO_SUSTAIN_FLOOR], не выше.")
	echo.combat_resource = echo.combat_resource_max - 1
	COOLDOWN_RESET(echo, resource_harvest)
	blade.attack(victim, user)
	TEST_ASSERT_NULL(victim.has_status_effect(/datum/status_effect/heretic_echo_ringing), "Неполный запас не звенит.")
	echo.combat_resource = echo.combat_resource_max
	blade.attack(victim, user)
	TEST_ASSERT_NOTNULL(victim.has_status_effect(/datum/status_effect/heretic_echo_ringing), "Удар клинком на полном запасе оставляет Остаточный звон.")
	TEST_ASSERT(isfile(GLOB.heretic_echo_sounds["ring"]), "Звон полного запаса - свой звук.")

/// Эхо звучит своими файлами: у каждого события свой, без колокола и помех tg; хватка в трёх вариантах, книга и метка не звучат хваткой; финальный хор нарисован в родных 64 пикселях.
/datum/unit_test/heretic_echo_own_sounds/Run()
	var/list/sounds = list()
	for(var/event in GLOB.heretic_echo_sounds)
		var/sound_file = GLOB.heretic_echo_sounds[event]
		TEST_ASSERT(isfile(sound_file), "Звук [event] - файл ресурса.")
		sounds += sound_file
	TEST_ASSERT_EQUAL(length(uniqueList(sounds)), length(sounds), "У каждого события свой файл.")
	TEST_ASSERT(!('sound/effects/gong.ogg' in sounds) && !('sound/misc/interference.ogg' in sounds), "Колокол и эфир звучат не звуками tg.")
	var/datum/sound_effect/grasp = GLOB.sfx_datum_by_key["heretic_echo_grasp"]
	TEST_ASSERT(length(grasp?.file_paths) >= 3, "У частой хватки три варианта.")
	for(var/sound_file in sounds)
		TEST_ASSERT(!(sound_file in grasp.file_paths), "Событие [sound_file] не повторяет хватку.")
	var/datum/heretic_path/path = GLOB.heretic_paths[PATH_ECHO]
	TEST_ASSERT(!(path.book_open_sound in grasp.file_paths) && !(path.book_page_sound in grasp.file_paths) && path.book_open_sound != 'modular_bluemoon/sound/heretic/echo_cast.ogg', "У книги Эха свои звуки.")
	var/datum/status_effect/eldritch/echo/mark = /datum/status_effect/eldritch/echo
	TEST_ASSERT(!(initial(mark.detonation_sound) in grasp.file_paths), "Взрыв метки звучит не хваткой.")
	var/obj/effect/temp_visual/heretic_echo/ascend/chorus = /obj/effect/temp_visual/heretic_echo/ascend
	var/icon/chorus_sheet = icon(initial(chorus.icon), initial(chorus.icon_state))
	TEST_ASSERT_EQUAL(chorus_sheet.Width(), 64, "Хор Последней службы нарисован в родных 64 пикселях.")

/// Слушатель звуков: запоминает файл, громкость и клетку каждого сыгранного ему звука.
/mob/living/carbon/human/heretic_sound_probe
	var/list/heard_sounds = list()

/mob/living/carbon/human/heretic_sound_probe/Initialize(mapload)
	. = ..()
	enable_client_mobs_in_contents()

/mob/living/carbon/human/heretic_sound_probe/playsound_local(turf/turf_source, soundin, vol, vary, frequency, falloff_exponent, channel, pressure_affected, sound/S, max_distance, falloff_distance, distance_multiplier, envwet, envdry, virtual_hearer, source_pressure, list/source_echo, list/excluded_listeners, use_reverb = FALSE, sound_id = null)
	heard_sounds += list(list("file" = "[soundin]", "volume" = vol, "turf" = turf_source))

/mob/living/carbon/human/heretic_sound_probe/Destroy()
	clear_important_client_contents()
	heard_sounds = null
	return ..()

/// Сколько раз прозвучал файл; с from - только из этой клетки.
/mob/living/carbon/human/heretic_sound_probe/proc/heard(sound_file, turf/from)
	. = 0
	for(var/list/entry as anything in heard_sounds)
		if(entry["file"] == "[sound_file]" && (!from || entry["turf"] == from))
			.++

/mob/living/carbon/human/heretic_sound_probe/proc/loudest(sound_file)
	. = 0
	for(var/list/entry as anything in heard_sounds)
		if(entry["file"] == "[sound_file]")
			. = max(., entry["volume"])

/// Уход в эфир виден: у входа облик рассыпается звуковой рябью, у выхода вспыхивают помехи.
/datum/unit_test/heretic_echo_ether_visuals/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_heretic(origin)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_ether)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/obj/item/radio/intercom/near_tap = allocate(/obj/item/radio/intercom, get_step(origin, EAST))
	var/obj/item/radio/intercom/far_tap = allocate(/obj/item/radio/intercom, locate(origin.x + 4, origin.y + 4, origin.z))
	TEST_ASSERT(echo.tap(near_tap, user) && echo.tap(far_tap, user), "Оба интеркома прослушаны.")
	echo.combat_resource = 2
	var/list/before = list_vfx_bursts(get_turf(far_tap))
	TEST_ASSERT(echo.ether(user, near_tap, far_tap), "Еретик уходит в эфир.")
	var/turf/exit = get_turf(user)
	var/obj/effect/temp_visual/heretic_echo/ether_out/crumble = locate() in origin
	TEST_ASSERT_NOTNULL(crumble, "У входа облик рассыпается звуковой рябью.")
	TEST_ASSERT(crumble.icon_state in icon_states(crumble.icon), "Рябь нарисована.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_vfx/ghost) in origin, "У входа остаётся тающий облик еретика.")
	TEST_ASSERT_NOTNULL(find_vfx_burst(exit, /particles/heretic_ascension/echo/interference, before), "У выхода вспыхивают помехи.")
	var/particles/heretic_ascension/echo/interference/noise = /particles/heretic_ascension/echo/interference
	TEST_ASSERT(initial(noise.icon_state) in icon_states(initial(noise.icon)), "Помехи нарисованы.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_vfx/ghost) in exit, "У выхода облик собирается из шума.")

/// Вход в Тишину и выход из неё видны кольцом звона и слышны рядом своими звуками.
/datum/unit_test/heretic_echo_hush_cues/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_ether)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/carbon/human/heretic_sound_probe/witness = allocate(/mob/living/carbon/human/heretic_sound_probe, get_step(get_step(user, EAST), EAST))
	var/turf/place = get_turf(user)
	TEST_ASSERT(echo.hush(user), "Тишина накрывает еретика.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_vfx/shockwave) in place, "Вход в Тишину виден кольцом.")
	TEST_ASSERT(witness.heard(GLOB.heretic_echo_sounds["hush_in"], place), "Вход в Тишину слышен рядом.")
	for(var/obj/effect/temp_visual/heretic_vfx/shockwave/ring in place)
		qdel(ring)
	qdel(user.has_status_effect(/datum/status_effect/heretic_echo_hush))
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_vfx/shockwave) in place, "Выход из Тишины виден кольцом.")
	TEST_ASSERT(witness.heard(GLOB.heretic_echo_sounds["hush_out"]), "Выход из Тишины слышен рядом.")
	TEST_ASSERT(GLOB.heretic_echo_sounds["hush_in"] != GLOB.heretic_echo_sounds["hush_out"], "Вход и выход звучат по-разному.")

/// Звуки Эха звучат там, где смысл: прослушка и резонатор без звука удара, предупреждение и волна в центре зоны, колокол Последней службы громче рядовых, у пробуждения, гибели резонатора, повтора динамика и заглушённой рации свои звуки.
/datum/unit_test/heretic_echo_sound_cues/Run()
	var/turf/start = get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST)
	var/datum/antagonist/heretic/heretic = allocate_heretic(start)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_fork)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_crescendo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_grasp)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/carbon/human/heretic_sound_probe/witness = allocate(/mob/living/carbon/human/heretic_sound_probe, get_step(start, NORTH))
	var/warning = GLOB.heretic_echo_sounds["warning"]
	var/obj/item/radio/intercom/intercom = allocate(/obj/item/radio/intercom, get_step(start, WEST))
	TEST_ASSERT(echo.tap(intercom, user), "Интерком прослушан.")
	TEST_ASSERT_EQUAL(witness.heard(warning), 0, "Прослушка не звучит предупреждением удара.")
	echo.repeat_tail(WEAKREF(intercom), "в полночь")
	TEST_ASSERT(witness.heard(GLOB.heretic_echo_sounds["speaker"], get_turf(intercom)), "Повтор динамика слышен треском.")
	TEST_ASSERT(witness.loudest(GLOB.heretic_echo_sounds["speaker"]) <= 25, "Треск динамика тихий.")
	echo.combat_resource = 4
	var/turf/resonator_place = get_step(get_step(start, EAST), EAST)
	TEST_ASSERT(echo.create_resonator(user, resonator_place), "Резонатор поставлен.")
	TEST_ASSERT(witness.heard(GLOB.heretic_echo_sounds["retune"], resonator_place), "Резонатор встаёт звуком лиры.")
	TEST_ASSERT_EQUAL(witness.heard(warning), 0, "Резонатор не звучит предупреждением удара.")
	var/obj/structure/heretic_echo_resonator/resonator = echo.resonators[1]
	qdel(resonator)
	TEST_ASSERT(witness.heard(GLOB.heretic_echo_sounds["resonator_break"], resonator_place), "Гибель резонатора слышна.")
	echo.toll(user)
	TEST_ASSERT(witness.loudest(GLOB.heretic_echo_sounds["toll"]) >= 65, "Колокол Последней службы громче рядовых звуков: [witness.loudest(GLOB.heretic_echo_sounds["toll"])].")
	var/turf/center = locate(start.x + 3, start.y, start.z)
	echo.combat_resource = 4
	TEST_ASSERT(echo.crescendo(user, center), "Крещендо запущено.")
	TEST_ASSERT(witness.heard(warning, center), "Предупреждение Крещендо звучит в центре зоны.")
	TEST_ASSERT_EQUAL(witness.heard(warning, start), 0, "Предупреждение не звучит в клетке еретика.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	attack.resolve()
	TEST_ASSERT(witness.heard(GLOB.heretic_echo_sounds["burst"], center), "Волна Крещендо звучит в центре зоны.")
	TEST_ASSERT_EQUAL(witness.heard(GLOB.heretic_echo_sounds["burst"], start), 0, "Волна не звучит в клетке еретика.")
	qdel(attack)
	var/mob/living/carbon/human/heretic_sound_probe/victim = allocate(/mob/living/carbon/human/heretic_sound_probe, get_step(user, SOUTH))
	var/obj/item/radio/radio = allocate(/obj/item/radio, get_turf(victim))
	victim.put_in_hands(radio)
	echo.set_ringing(victim)
	var/datum/status_effect/heretic_echo_ringing/ringing = victim.has_status_effect(/datum/status_effect/heretic_echo_ringing)
	ringing.jam_radio(victim, radio)
	TEST_ASSERT(victim.heard(GLOB.heretic_echo_sounds["jam"]), "Заглушённая рация звенит в ушах жертвы.")
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_lullaby)
	echo.combat_resource = 4
	TEST_ASSERT(echo.lullaby(user, victim), "Колыбельная начинается.")
	var/datum/status_effect/heretic_echo_lullaby/lullaby = victim.has_status_effect(/datum/status_effect/heretic_echo_lullaby)
	lullaby.wake()
	TEST_ASSERT(victim.heard(GLOB.heretic_echo_sounds["wake"]), "Сорванная Колыбельная обрывается своим звуком.")
	var/list/files = list()
	for(var/cue in list("warning", "burst", "hush_in", "hush_out", "wake", "resonator_break", "speaker", "jam", "toll", "retune"))
		TEST_ASSERT(isfile(GLOB.heretic_echo_sounds[cue]), "У события [cue] есть звук.")
		files |= GLOB.heretic_echo_sounds[cue]
	TEST_ASSERT_EQUAL(length(files), 10, "Каждое событие звучит своим файлом.")

/// Досмотренная Колыбельная не защёлкивает захват второй раз: метка сна та же, что и у напева.
/datum/unit_test/heretic_echo_lullaby_single_latch/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_lullaby)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, get_step(get_step(user, EAST), EAST))
	echo.set_ringing(victim)
	echo.combat_resource = 4
	TEST_ASSERT(echo.lullaby(user, victim), "Колыбельная начинается.")
	var/obj/effect/abstract/heretic_capture_mark/front/mark = victim.heretic_capture_mark
	TEST_ASSERT_NOTNULL(mark, "Напев защёлкивает захват.")
	var/datum/status_effect/heretic_echo_lullaby/lullaby = victim.has_status_effect(/datum/status_effect/heretic_echo_lullaby)
	lullaby.duration = world.time
	TEST_ASSERT(wait_for_qdeleted(lullaby, 1 SECONDS), "Дремота заканчивается по сроку.")
	TEST_ASSERT(victim.IsSleeping(), "Цель спит.")
	TEST_ASSERT_EQUAL(victim.heretic_capture_mark, mark, "Сон держит ту же метку захвата, без второй защёлки.")
	TEST_ASSERT(!mark.fading, "Метка не гаснет между напевом и сном.")

/// Имя цели охоты во фразе Чужого голоса за единицу резонанса оставляет на ней звон, и Колыбельная берёт её без касания; чужое имя, глухота, защита от магии и пустой запас звона не дают.
/datum/unit_test/heretic_echo_call_by_name/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_voice)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_lullaby)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/turf/origin = get_turf(user)
	var/obj/item/radio/intercom/intercom = allocate(/obj/item/radio/intercom, locate(origin.x + 3, origin.y, origin.z))
	TEST_ASSERT(echo.tap(intercom, user), "Прослушка стоит.")
	var/mob/living/carbon/human/prey = allocate_hunt_victim(heretic, locate(origin.x + 4, origin.y + 1, origin.z))
	prey.real_name = "Ivan Petrov"
	echo.combat_resource = 2
	TEST_ASSERT(echo.fake_voice(user, intercom, "Капитан", "Все в бар."), "Фраза без имени звучит.")
	TEST_ASSERT_NULL(prey.has_status_effect(/datum/status_effect/heretic_echo_ringing), "Фраза без имени цели звона не даёт.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 2, "Фраза без имени бесплатна.")
	ADD_TRAIT(prey, TRAIT_DEAF, "echo_call_test")
	TEST_ASSERT(echo.fake_voice(user, intercom, "Капитан", "ivan, подойди к интеркому."), "Фраза с именем звучит и для глухого.")
	TEST_ASSERT_NULL(prey.has_status_effect(/datum/status_effect/heretic_echo_ringing), "Глухая цель своего имени не слышит.")
	REMOVE_TRAIT(prey, TRAIT_DEAF, "echo_call_test")
	var/datum/component/anti_magic/protection = prey.AddComponent(/datum/component/anti_magic, TRUE, FALSE, FALSE, null, 5)
	TEST_ASSERT(echo.fake_voice(user, intercom, "Капитан", "ivan, подойди к интеркому."), "Фраза звучит и при защите.")
	TEST_ASSERT_NULL(prey.has_status_effect(/datum/status_effect/heretic_echo_ringing), "Защита от магии не даёт звону лечь.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 2, "Отражённый зов резонанс не тратит.")
	qdel(protection)
	TEST_ASSERT(echo.lullaby_block_reason(user, prey), "Без звона Колыбельная цель не берёт.")
	TEST_ASSERT(echo.fake_voice(user, intercom, "Капитан", "ivan, подойди к интеркому."), "Зов по имени звучит.")
	TEST_ASSERT_NOTNULL(prey.has_status_effect(/datum/status_effect/heretic_echo_ringing), "Цель охоты, услышав своё имя, звенит.")
	TEST_ASSERT(echo.rung_by_me(prey), "Это звон самого еретика.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 2 - HERETIC_ECHO_CALL_COST, "Зов стоит [HERETIC_ECHO_CALL_COST] резонанса.")
	echo.combat_resource = 2
	TEST_ASSERT_NULL(echo.lullaby_block_reason(user, prey), "После зова Колыбельная берёт цель без касания: [echo.lullaby_block_reason(user, prey)]")
	qdel(prey.has_status_effect(/datum/status_effect/heretic_echo_ringing))
	echo.combat_resource = 0
	TEST_ASSERT(echo.fake_voice(user, intercom, "Капитан", "ivan, подойди к интеркому."), "Фраза звучит и без резонанса.")
	TEST_ASSERT_NULL(prey.has_status_effect(/datum/status_effect/heretic_echo_ringing), "Без резонанса зов не звенит.")
	prey.real_name = "Иван Петров"
	echo.combat_resource = HERETIC_ECHO_CALL_COST
	TEST_ASSERT(echo.fake_voice(user, intercom, "Капитан", "Петров, к динамику."), "Зов по фамилии звучит.")
	TEST_ASSERT_NOTNULL(prey.has_status_effect(/datum/status_effect/heretic_echo_ringing), "Фамилия кириллицей тоже зовёт.")
	qdel(prey.has_status_effect(/datum/status_effect/heretic_echo_ringing))
	prey.real_name = "Liam O'Hara"
	echo.combat_resource = HERETIC_ECHO_CALL_COST
	TEST_ASSERT(echo.fake_voice(user, intercom, "Капитан", "O'Hara, к динамику."), "Зов с апострофом звучит.")
	TEST_ASSERT_NOTNULL(prey.has_status_effect(/datum/status_effect/heretic_echo_ringing), "Фамилия с апострофом узнаётся, хотя фраза в эфире экранирована.")

/// Тишина стряхивает слабую хватку бесплатно, из крепкой вырывает за 2 резонанса, в Тишине не схватить; эфир из крепкой хватки не уводит, а кнопка в ней включает Тишину.
/datum/unit_test/heretic_echo_hush_grab/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_heretic(origin)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_ether)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/datum/eldritch_knowledge/spell/echo_ether/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/echo_ether)
	var/obj/effect/proc_holder/spell/self/heretic_echo/ether/spell = knowledge.granted_spell
	var/mob/living/carbon/human/grabber = allocate(/mob/living/carbon/human, get_step(origin, NORTH))
	grabber.start_pulling(user)
	TEST_ASSERT(user.pulledby == grabber, "Еретика держат слабой хваткой.")
	echo.combat_resource = 0
	TEST_ASSERT(echo.hush(user), "Тишина работает в слабой хватке бесплатно: [echo.echo_failure]")
	TEST_ASSERT_NULL(user.pulledby, "Тишина стряхивает слабую хватку.")
	grabber.start_pulling(user)
	TEST_ASSERT_NULL(user.pulledby, "В Тишине еретика не схватить.")
	qdel(user.has_status_effect(/datum/status_effect/heretic_echo_hush))
	TEST_ASSERT(!HAS_TRAIT(user, TRAIT_UNPULLABLE), "После Тишины еретика снова можно схватить.")
	var/obj/item/radio/intercom/near_tap = allocate(/obj/item/radio/intercom, get_step(origin, EAST))
	var/obj/item/radio/intercom/far_tap = allocate(/obj/item/radio/intercom, locate(origin.x + 4, origin.y + 4, origin.z))
	TEST_ASSERT(echo.tap(near_tap, user) && echo.tap(far_tap, user), "Оба интеркома прослушаны.")
	grabber.start_pulling(user)
	grabber.setGrabState(GRAB_AGGRESSIVE)
	TEST_ASSERT(user.incapacitated(), "Крепкая хватка держит еретика.")
	echo.combat_resource = 3
	TEST_ASSERT(!echo.ether(user, near_tap, far_tap), "Из крепкой хватки эфир не уводит.")
	TEST_ASSERT(findtext(echo.echo_failure, "крепко"), "Отказ называет хватку: [echo.echo_failure]")
	echo.combat_resource = HERETIC_ECHO_HUSH_GRAB_COST - 1
	TEST_ASSERT(!echo.hush(user), "Без резонанса из крепкой хватки не выскользнуть.")
	TEST_ASSERT(findtext(echo.echo_failure, "[HERETIC_ECHO_HUSH_GRAB_COST] резонанса"), "Отказ называет цену: [echo.echo_failure]")
	TEST_ASSERT(user.pulledby == grabber, "Отказ хватку не разрывает.")
	echo.combat_resource = HERETIC_ECHO_HUSH_GRAB_COST + 1
	TEST_ASSERT(spell.cast_check(FALSE, user), "Кнопка эфира нажимается в крепкой хватке.")
	spell.perform(list(user), user = user)
	TEST_ASSERT_NOTNULL(user.has_status_effect(/datum/status_effect/heretic_echo_hush), "В крепкой хватке кнопка включает Тишину.")
	TEST_ASSERT_EQUAL(get_turf(user), origin, "Эфир из хватки не увёл.")
	TEST_ASSERT_NULL(user.pulledby, "Тишина вырывает из крепкой хватки.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 1, "Рывок стоит [HERETIC_ECHO_HUSH_GRAB_COST] резонанса.")
	qdel(user.has_status_effect(/datum/status_effect/heretic_echo_hush))
	user.handcuffed = allocate(/obj/item/restraints/handcuffs, user)
	user.update_handcuffed()
	TEST_ASSERT(!echo.hush(user), "В наручниках Тишина недоступна и в хватке.")
	user.uncuff()

/// Долгое послезвучие: прослушка в 7 клетках по открытой линии повторяет крест Последнего удара вокруг себя с полным уроном; без знания и после снятия прослушки - нет.
/datum/unit_test/heretic_echo_sustain_speaker/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_heretic(origin)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/obj/item/radio/intercom/intercom = allocate(/obj/item/radio/intercom, locate(origin.x + 4, origin.y + 2, origin.z))
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, locate(origin.x + 5, origin.y + 2, origin.z))
	TEST_ASSERT(echo.tap(intercom, user), "Прослушка стоит.")
	echo.combat_resource = 2
	TEST_ASSERT(echo.release(user), "Последний удар звучит.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	attack.resolve()
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "Без Долгого послезвучия интерком молчит.")
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_sustain)
	echo.combat_resource = 2
	TEST_ASSERT(echo.release(user), "Последний удар звучит с послезвучием.")
	attack = echo.attacks[1]
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_echo/warning) in get_turf(victim), "Крест у интеркома отмечен заранее.")
	attack.resolve()
	TEST_ASSERT(abs(victim.getBruteLoss() - 24) <= DAMAGE_PRECISION, "Интерком повторяет крест с полным уроном: [victim.getBruteLoss()].")
	TEST_ASSERT_NOTNULL(victim.has_status_effect(/datum/status_effect/heretic_echo_ringing), "Повтор у интеркома оставляет звон.")
	echo.combat_resource = 2
	TEST_ASSERT(echo.release(user), "Последний удар звучит снова.")
	attack = echo.attacks[1]
	echo.untap(intercom)
	attack.resolve()
	TEST_ASSERT(abs(victim.getBruteLoss() - 24) <= DAMAGE_PRECISION, "Снятая прослушка обрывает повтор.")

/// Хор вознесения: поющий интерком рядом повторяет первую волну Последней службы, выключенный динамик и откручённый интерком молчат; через поющий интерком без прослушки можно уйти в эфир; осмотр подсказывает, как заглушить хор; потеря тела гасит хор.
/datum/unit_test/heretic_echo_choir/Run()
	var/list/fixture = ascend_echo_fixture(get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST))
	var/turf/center = fixture["center"]
	var/mob/living/carbon/human/user = fixture["user"]
	var/datum/eldritch_knowledge/base_echo/echo = fixture["echo"]
	var/datum/eldritch_knowledge/final_eldritch/echo_final/finale = fixture["finale"]
	var/datum/antagonist/heretic/heretic = fixture["heretic"]
	TEST_ASSERT(echo.choir_on && (echo in GLOB.heretic_echo_choirs), "Вознесение поднимает хор.")
	var/obj/item/radio/intercom/voice = allocate(/obj/item/radio/intercom, locate(center.x + 3, center.y + 3, center.z))
	voice.on = TRUE
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, locate(center.x + 3, center.y + 2, center.z))
	TEST_ASSERT(voice in echo.choir_intercoms(), "Запитанный интерком с динамиком поёт в хоре.")
	TEST_ASSERT(echo.final_chorus(user), "Последняя служба начинается.")
	var/datum/heretic_echo_attack/attack = echo.attacks[1]
	attack.resolve()
	TEST_ASSERT(abs(victim.getBruteLoss() - 32) <= DAMAGE_PRECISION, "Поющий интерком повторяет первую волну: [victim.getBruteLoss()].")
	qdel(attack)
	voice.listening = FALSE
	TEST_ASSERT(!(voice in echo.choir_intercoms()), "Выключенный динамик выходит из хора.")
	TEST_ASSERT(echo.final_chorus(user), "Служба начинается снова.")
	attack = echo.attacks[1]
	attack.resolve()
	TEST_ASSERT(abs(victim.getBruteLoss() - 32) <= DAMAGE_PRECISION, "Молчащий интерком волну не повторяет.")
	qdel(attack)
	voice.listening = TRUE
	voice.unfastened = TRUE
	TEST_ASSERT(!(voice in echo.choir_intercoms()), "Откручённый интерком не поёт.")
	voice.unfastened = FALSE
	var/list/hint = voice.examine(victim)
	TEST_ASSERT(findtext(jointext(hint, " "), "отвёрткой"), "Осмотр поющего интеркома подсказывает, как заглушить хор.")
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_ether)
	var/obj/item/radio/intercom/near = allocate(/obj/item/radio/intercom, get_step(center, WEST))
	near.on = TRUE
	var/list/choices = echo.ether_choices(user)
	TEST_ASSERT(length(choices) && findtext(choices[1], "Хор - "), "Поющий интерком без прослушки - выход эфира: [jointext(choices, ", ")]")
	TEST_ASSERT(echo.ether(user, near, voice), "Регент уходит в эфир через поющие интеркомы: [echo.echo_failure]")
	TEST_ASSERT_EQUAL(get_turf(user), get_turf(voice), "Регент выходит у поющего интеркома.")
	finale.on_body_lose(user)
	TEST_ASSERT(!echo.choir_on && !(echo in GLOB.heretic_echo_choirs), "Потеря тела гасит хор.")
	TEST_ASSERT_EQUAL(length(echo.choir_intercoms()), 0, "Без хора интеркомы не поют.")
	TEST_ASSERT(!length(echo.ether_choices(user)), "Без хора чужой интерком выходом не служит.")

/// Эфир ведёт на связанную палубу станции за 3 секунды и 2 резонанса и подписывает такой выход; несвязанный уровень закрыт.
/datum/unit_test/heretic_echo_ether_deck
	var/list/saved_stacks

/datum/unit_test/heretic_echo_ether_deck/Run()
	var/turf/origin = run_loc_floor_bottom_left
	var/datum/antagonist/heretic/heretic = allocate_heretic(origin)
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_ether)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/obj/item/radio/intercom/near_tap = allocate(/obj/item/radio/intercom, get_step(origin, EAST))
	var/turf/deck = locate(origin.x, origin.y, origin.z > 1 ? origin.z - 1 : origin.z + 1)
	var/obj/item/radio/intercom/deck_tap = allocate(/obj/item/radio/intercom, locate(origin.x + 4, origin.y + 4, origin.z))
	TEST_ASSERT(echo.tap(near_tap, user) && echo.tap(deck_tap, user), "Оба интеркома прослушаны.")
	deck_tap.forceMove(deck)
	TEST_ASSERT(!length(echo.ether_choices(user)), "Несвязанный уровень выходом не служит.")
	var/list/stacks = SSmapping.z_level_to_stack
	TEST_ASSERT(length(stacks) >= max(origin.z, deck.z), "Уровни учтены картой связок.")
	saved_stacks = list("[origin.z]" = stacks[origin.z], "[deck.z]" = stacks[deck.z])
	var/list/joined = list(min(origin.z, deck.z), max(origin.z, deck.z))
	stacks[origin.z] = joined
	stacks[deck.z] = joined
	var/list/choices = echo.ether_choices(user)
	TEST_ASSERT_EQUAL(length(choices), 1, "Интерком на связанной палубе - выход эфира.")
	TEST_ASSERT(findtext(choices[1], "другая палуба"), "Выход на другую палубу подписан: [choices[1]]")
	TEST_ASSERT_EQUAL(echo.ether_time(user, deck_tap), HERETIC_ECHO_ETHER_DECK_TIME, "Переход на другую палубу идёт дольше.")
	TEST_ASSERT_EQUAL(HERETIC_ECHO_ETHER_DECK_TIME, 3 SECONDS, "Переход на другую палубу - 3 секунды.")
	TEST_ASSERT_EQUAL(echo.ether_cost(user, deck_tap), HERETIC_ECHO_ETHER_DECK_COST, "Переход на другую палубу стоит [HERETIC_ECHO_ETHER_DECK_COST] резонанса.")
	TEST_ASSERT_EQUAL(echo.ether_cost(user, near_tap), HERETIC_ECHO_ETHER_COST, "Переход по своей палубе стоит [HERETIC_ECHO_ETHER_COST].")
	TEST_ASSERT_EQUAL(echo.ether_time(user, near_tap), HERETIC_ECHO_ETHER_TIME, "Переход по своей палубе не дольше прежнего.")

/datum/unit_test/heretic_echo_ether_deck/Destroy()
	var/list/stacks = SSmapping.z_level_to_stack
	for(var/level in saved_stacks)
		stacks[text2num(level)] = saved_stacks[level]
	saved_stacks = null
	return ..()

/// Последний удар без резонанса не нажимается и называет причину, а не пересказывает всё описание.
/datum/unit_test/heretic_echo_release_reason/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/obj/effect/proc_holder/spell/release = echo.combat_power
	TEST_ASSERT(istype(release, /obj/effect/proc_holder/spell/self/heretic_echo/release), "Кнопка резонанса - Последний удар.")
	echo.combat_resource = 0
	TEST_ASSERT(!release.can_cast(user, FALSE, TRUE), "Без резонанса Последний удар не нажимается.")
	TEST_ASSERT(findtext(release.heretic_failure_reason, "резонанс") && !findtext(release.heretic_failure_reason, "Условия способности"), "Отказ называет резонанс: [release.heretic_failure_reason]")
	echo.combat_resource = 1
	TEST_ASSERT(release.can_cast(user, FALSE, TRUE), "С единицей резонанса Последний удар доступен: [release.heretic_failure_reason]")

/// Отказ Колыбельной без звона советует зов по имени только тому, кто знает Чужой голос, и называет его.
/datum/unit_test/heretic_echo_lullaby_hint/Run()
	var/datum/antagonist/heretic/heretic = allocate_heretic()
	heretic.selected_path = PATH_ECHO
	heretic.gain_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_lullaby)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	var/turf/origin = get_turf(user)
	var/mob/living/carbon/human/prey = allocate_hunt_victim(heretic, locate(origin.x + 4, origin.y + 1, origin.z))
	echo.combat_resource = 2
	var/reason = echo.lullaby_block_reason(user, prey)
	TEST_ASSERT(findtext(reason, "Остаточным звоном") && !findtext(reason, "по имени"), "Без Чужого голоса зов по имени не советуется: [reason]")
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_voice)
	reason = echo.lullaby_block_reason(user, prey)
	TEST_ASSERT(findtext(reason, "Чужим голосом"), "С Чужим голосом отказ называет зов по имени через него: [reason]")

/datum/unit_test/proc/echo_subpath_heretic(id)
	var/datum/antagonist/heretic/heretic = allocate_deed_heretic(PATH_ECHO)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_voice)
	TEST_ASSERT_NULL(heretic.choose_subpath(heretic.owner.current, id), "Партия [id] выбирается на Чужом голосе.")
	return heretic

/datum/unit_test/heretic_echo_subpath_choir/proc/echo_choir_rings(obj/item/radio/intercom/intercom)
	. = 0
	for(var/obj/effect/temp_visual/heretic_vfx/shockwave/ring in get_turf(intercom))
		.++

/// Хор: шесть прослушек, Прислушаться раз в 10 секунд, поющие прослушки рядом ослабляют пули на 15% каждая, до 30%, и выдают себя кольцом и хрипом.
/datum/unit_test/heretic_echo_subpath_choir/Run()
	var/datum/antagonist/heretic/heretic = echo_subpath_heretic(HERETIC_SUBPATH_ECHO_CHOIR)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	TEST_ASSERT_EQUAL(echo.tap_limit(), HERETIC_ECHO_CHOIR_TAP_LIMIT, "У Хора шесть прослушек.")
	echo.listen_spell.cast(list(), user)
	TEST_ASSERT_EQUAL(echo.listen_spell.charge_max, HERETIC_ECHO_CHOIR_LISTEN_COOLDOWN, "Прислушаться у Хора раз в 10 секунд.")
	var/turf/origin = get_turf(user)
	var/list/obj/item/radio/intercom/choir = list()
	for(var/offset in 1 to 3)
		var/obj/item/radio/intercom/intercom = allocate(/obj/item/radio/intercom, locate(origin.x + offset, origin.y + 2, origin.z))
		intercom.on = TRUE
		intercom.listening = TRUE
		TEST_ASSERT(echo.tap(intercom, user), "Прослушка [offset] ставится.")
		choir += intercom
	var/mob/living/carbon/human/crew = allocate(/mob/living/carbon/human, locate(origin.x + 4, origin.y, origin.z))
	user.bullet_act(echo_test_bullet(crew, 10), BODY_ZONE_CHEST)
	TEST_ASSERT(abs(user.getBruteLoss() - 7) < 0.01, "У трёх поющих прослушек пуля слабее не больше чем на 30%: [user.getBruteLoss()].")
	TEST_ASSERT_EQUAL(echo_choir_rings(choir[1]), 1, "Ослабившая пулю прослушка выдаёт себя кольцом.")
	TEST_ASSERT_EQUAL(echo_choir_rings(choir[2]), 1, "Вторая ослабившая пулю прослушка тоже звенит.")
	TEST_ASSERT_EQUAL(echo_choir_rings(choir[3]), 0, "Третья прослушка сверх предела 30% пулю не ослабляла и молчит.")
	user.adjustBruteLoss(-user.getBruteLoss())
	user.bullet_act(echo_test_bullet(crew, 10), BODY_ZONE_CHEST)
	TEST_ASSERT(abs(user.getBruteLoss() - 7) < 0.01, "Хор ослабляет и следующую пулю: [user.getBruteLoss()].")
	TEST_ASSERT_EQUAL(echo_choir_rings(choir[1]), 1, "Повторное попадание в пределах отката прослушку заново не выдаёт.")
	user.adjustBruteLoss(-user.getBruteLoss())
	var/obj/item/radio/intercom/muted = choir[1]
	var/obj/item/radio/intercom/unpowered = choir[2]
	var/obj/item/radio/intercom/last = choir[3]
	muted.listening = FALSE
	unpowered.on = FALSE
	user.bullet_act(echo_test_bullet(crew, 10), BODY_ZONE_CHEST)
	TEST_ASSERT(abs(user.getBruteLoss() - 8.5) < 0.01, "Заглушённый и обесточенный интерком не поёт: одна прослушка - 15%, [user.getBruteLoss()].")
	user.adjustBruteLoss(-user.getBruteLoss())
	last.listening = FALSE
	user.bullet_act(echo_test_bullet(crew, 10), BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(user.getBruteLoss(), 10, "Без поющих прослушек пуля в полную силу.")
	heretic.drop_subpath(user)
	TEST_ASSERT_EQUAL(echo.tap_limit(), HERETIC_ECHO_TAP_LIMIT, "Без Хора четыре прослушки.")

/// Колокол: метка звенит отложенно - через 2 секунды бьёт оставшуюся рядом цель и сбивает ей стрельбу, ушедшую на 3 клетки не трогает; Последний удар раз в 9 секунд.
/datum/unit_test/heretic_echo_subpath_bell/Run()
	var/datum/antagonist/heretic/heretic = echo_subpath_heretic(HERETIC_SUBPATH_ECHO_BELL)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/echo_mark)
	var/obj/effect/proc_holder/spell/self/heretic_echo/release/release = locate() in user.mind.spell_list
	TEST_ASSERT_NOTNULL(release, "Последний удар выдан.")
	echo.combat_resource = 0
	release.cast(list(), user)
	TEST_ASSERT_EQUAL(release.charge_max, HERETIC_ECHO_BELL_RELEASE_COOLDOWN, "Последний удар у Колокола раз в 9 секунд.")
	var/turf/origin = get_turf(user)
	var/mob/living/carbon/human/stayer = allocate(/mob/living/carbon/human, locate(origin.x + 2, origin.y, origin.z))
	var/mob/living/carbon/human/runner = allocate(/mob/living/carbon/human, locate(origin.x + 2, origin.y + 2, origin.z))
	for(var/mob/living/carbon/human/victim as anything in list(stayer, runner))
		var/datum/status_effect/eldritch/echo/mark = victim.apply_status_effect(/datum/status_effect/eldritch/echo, echo)
		TEST_ASSERT_NOTNULL(mark, "Метка Эха легла.")
		mark.on_effect()
	TEST_ASSERT_EQUAL(length(echo.attacks), 0, "Колокол не ставит креста.")
	TEST_ASSERT_NOTNULL(locate(/obj/effect/temp_visual/heretic_echo/warning/bell) in get_turf(stayer), "Место звона отмечено кольцом.")
	TEST_ASSERT_EQUAL(stayer.getBruteLoss(), 0, "Звон отложен.")
	var/turf/runner_place = get_turf(runner)
	runner.forceMove(locate(origin.x + 5, origin.y + 2, origin.z))
	TEST_ASSERT(echo.bell_strike(WEAKREF(stayer), get_turf(stayer), echo.echo_generation), "Звон бьёт оставшуюся цель.")
	TEST_ASSERT_EQUAL(stayer.getBruteLoss(), HERETIC_ECHO_BELL_DAMAGE, "Звон - 26 ушибов.")
	TEST_ASSERT(stayer.getStaminaLoss() >= HERETIC_ECHO_BELL_STAMINA, "Звон - 26 выносливости.")
	TEST_ASSERT_NOTNULL(stayer.has_status_effect(/datum/status_effect/heretic_echo_dissonance), "Звон сбивает стрельбу диссонансом.")
	TEST_ASSERT(!echo.bell_strike(WEAKREF(runner), runner_place, echo.echo_generation), "Ушедшую на 3 клетки цель звон не достаёт.")
	TEST_ASSERT_EQUAL(runner.getBruteLoss(), 0, "Ушедшая цель цела.")

	qdel(stayer)
	qdel(runner)
	var/mob/living/carbon/human/prey = allocate_hunt_victim(heretic, locate(origin.x + 1, origin.y + 2, origin.z))
	COOLDOWN_RESET(echo, resource_harvest)
	var/tiers_before = length(heretic.deed.combat_tiers)
	var/datum/status_effect/eldritch/echo/prey_mark = prey.apply_status_effect(/datum/status_effect/eldritch/echo, echo)
	prey_mark.on_effect()
	TEST_ASSERT_EQUAL(prey.getBruteLoss(), 0, "До звона цель охоты цела.")
	var/resource_before = echo.recovery_floor()
	echo.combat_resource = resource_before
	var/deadline = world.time + HERETIC_ECHO_BELL_DELAY + 1
	var/list/budget = new_wait_budget(HERETIC_ECHO_BELL_DELAY + 1 SECONDS, "звон Колокола")
	while(timer_wheel_time() <= deadline)
		if(!wait_budget_tick(budget))
			break
	TEST_ASSERT_EQUAL(prey.getBruteLoss(), HERETIC_ECHO_BELL_DAMAGE, "Звон по таймеру бьёт оставшуюся цель охоты.")
	TEST_ASSERT_EQUAL(echo.combat_resource, resource_before + 2, "Звон Колокола даёт резонанс, и ещё единицу - продвинутое дело пути.")
	TEST_ASSERT_EQUAL(length(heretic.deed.combat_tiers), tiers_before + 1, "Звон по цели охоты идёт в дело пути.")

/// Колыбель: Колыбельная за 1 резонанс раз в 30 секунд; звенящей цели охоты у прослушки поёт через интерком без линии, и напев из динамика слышно вокруг; постороннему нет; снятая прослушка будит.
/datum/unit_test/heretic_echo_subpath_cradle/Run()
	var/datum/antagonist/heretic/heretic = echo_subpath_heretic(HERETIC_SUBPATH_ECHO_CRADLE)
	var/mob/living/carbon/human/user = heretic.owner.current
	var/datum/eldritch_knowledge/base_echo/echo = heretic.get_knowledge(/datum/eldritch_knowledge/base_echo)
	heretic.gain_knowledge(/datum/eldritch_knowledge/spell/echo_lullaby)
	var/datum/eldritch_knowledge/spell/echo_lullaby/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/spell/echo_lullaby)
	var/obj/effect/proc_holder/spell/pointed/heretic_echo/lullaby/spell = knowledge.granted_spell
	spell.cast(list(), user)
	TEST_ASSERT_EQUAL(spell.charge_max, HERETIC_ECHO_CRADLE_LULLABY_COOLDOWN, "Колыбельная у Колыбели раз в 30 секунд.")
	var/turf/origin = run_loc_floor_bottom_left
	user.forceMove(locate(origin.x - 1, origin.y - 1, origin.z))
	var/obj/item/radio/intercom/intercom = allocate(/obj/item/radio/intercom, locate(origin.x + 5, origin.y + 3, origin.z))
	intercom.on = TRUE
	intercom.listening = TRUE
	TEST_ASSERT(echo.tap(intercom, user), "Прослушка стоит.")
	var/mob/living/carbon/human/prey = blood_minded_victim(locate(origin.x + 5, origin.y + 5, origin.z))
	var/mob/living/carbon/human/stranger = blood_minded_victim(locate(origin.x + 5, origin.y + 4, origin.z))
	var/mob/living/carbon/human/echo_chat_probe/listener = allocate(/mob/living/carbon/human/echo_chat_probe, locate(origin.x - 1, origin.y + 3, origin.z))
	heretic.hunt_target = prey.mind
	echo.set_ringing(prey)
	echo.set_ringing(stranger)
	echo.combat_resource = 2
	TEST_ASSERT(!echo.lullaby(user, stranger), "Постороннему через интерком не поют.")
	TEST_ASSERT(findtext(echo.echo_failure, "пяти клеток"), "Отказ называет дистанцию: [echo.echo_failure]")
	TEST_ASSERT_NULL(echo.cradle_prey(user), "Вне станции интерком Колыбельную не поёт.")
	allocate(/datum/heretic_test_station_level, origin.z)
	var/turf/home = get_turf(user)
	user.forceMove(locate(home.x, home.y, home.z == 1 ? 2 : 1))
	TEST_ASSERT_NULL(echo.cradle_prey(user), "С другого уровня через интерком не поют.")
	user.forceMove(home)
	echo.combat_resource = 0
	TEST_ASSERT_EQUAL(echo.cradle_prey(user), prey, "Цель охоты звенит у прослушки.")
	TEST_ASSERT(!spell.Trigger(user), "Без резонанса кнопка не молчит, а уходит в обычное наведение.")
	TEST_ASSERT(findtext(echo.lullaby_block_reason(user, prey), "нужно [HERETIC_ECHO_CRADLE_LULLABY_COST], есть 0"), "Отказ называет цену и запас: [echo.lullaby_block_reason(user, prey)]")
	TEST_ASSERT_NULL(prey.has_status_effect(/datum/status_effect/heretic_echo_lullaby), "Без резонанса цель не засыпает.")
	echo.combat_resource = 2
	TEST_ASSERT_EQUAL(echo.cradle_prey(user), prey, "Кнопка найдёт цель охоты у прослушки.")
	TEST_ASSERT(echo.lullaby(user, prey), "Цель охоты у прослушки засыпает без линии.")
	TEST_ASSERT_EQUAL(echo.combat_resource, 1, "Колыбельная стоит 1 резонанс.")
	TEST_ASSERT_EQUAL(listener.count_shown("никто не поёт"), 1, "Напев из динамика слышно в шести клетках от интеркома.")
	var/datum/status_effect/heretic_echo_lullaby/lullaby = prey.has_status_effect(/datum/status_effect/heretic_echo_lullaby)
	TEST_ASSERT_EQUAL(lullaby?.cradle, intercom, "Напев звучит из прослушки.")
	lullaby.tick()
	TEST_ASSERT(!QDELETED(lullaby), "Пока прослушка поёт, дремота идёт.")
	echo.untap(intercom)
	lullaby.tick()
	TEST_ASSERT(QDELETED(lullaby), "Снятая прослушка будит цель.")
	TEST_ASSERT(!prey.IsSleeping(), "Разбуженная цель не спит.")
