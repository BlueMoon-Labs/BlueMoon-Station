#define HERETIC_BLADE_LUNGE_KNOCKDOWN (1.5 SECONDS)
#define HERETIC_BLADE_FEINT_WINDUP (0.6 SECONDS)
#define HERETIC_BLADE_FEINT_WINDOW (3 SECONDS)
#define HERETIC_BLADE_FEINT_COOLDOWN (8 SECONDS)
#define HERETIC_BLADE_FEINT_DAMAGE 10
#define HERETIC_BLADE_FEINT_RANGE 3
#define HERETIC_BLADE_IDLE_TEMPO_DELAY (8 SECONDS)
#define HERETIC_BLADE_IDLE_TEMPO_CAP 1
#define HERETIC_BLADE_REGROW_VOLUME 30
#define HERETIC_BLADE_OATH_CAPTURE "blade_oath"
#define HERETIC_BLADE_THROAT_CAPTURE "blade_throat"
#define HERETIC_BLADE_THROAT_CHECK (0.2 SECONDS)
#define HERETIC_BLADE_DUEL_WON "won"
#define HERETIC_BLADE_DUEL_LOST "lost"
#define HERETIC_BLADE_DUEL_DRAW "draw"
#define HERETIC_BLADE_CHALLENGE_ACCEPT "Принять"
#define HERETIC_BLADE_CHALLENGE_DECLINE "Отказаться"
#define HERETIC_BLADE_SURRENDER "Сдаться"
#define HERETIC_BLADE_KEEP_FIGHTING "Продолжить"
#define HERETIC_BLADE_THROAT_HINT_COOLDOWN (3 SECONDS)
#define HERETIC_BLADE_EVENT_VOLUME 50
#define HERETIC_BLADE_QUIET_VOLUME 30
#define HERETIC_BLADE_GONG_VOLUME 60
#define HERETIC_BLADE_HEARING_RANGE 7

/obj/item/melee/sickly_blade/duelist
	name = "dark blade"
	desc = "Тонкий тёмный клинок. Его отражение отстаёт от движения руки на долю секунды."
	icon = 'modular_bluemoon/icons/obj/heretic.dmi'
	icon_state = "dark_blade"
	item_state = "dark_blade"
	mark_type = /datum/status_effect/eldritch/blade
	route = PATH_BLADE
	block_chance = 0
	var/datum/mind/bound_mind
	/// Клинок лежит в сумке, на поясе или в кармане - вынутый, он бьёт из ножен.
	var/sheathed = FALSE
	var/drawn_at = -1

/obj/item/melee/sickly_blade/duelist/on_enter_storage(datum/component/storage/concrete/master)
	. = ..()
	sheathed = TRUE

/obj/item/melee/sickly_blade/duelist/equipped(mob/user, slot, initial = FALSE)
	. = ..()
	if(slot & ITEM_SLOT_HANDS)
		drawn_at = sheathed ? world.time : -1
		sheathed = FALSE
	else if(slot & (ITEM_SLOT_BELT | ITEM_SLOT_POCKETS | ITEM_SLOT_SUITSTORE | ITEM_SLOT_BACK))
		sheathed = TRUE

/obj/item/melee/sickly_blade/duelist/Moved(atom/OldLoc, Dir, Forced = FALSE)
	. = ..()
	if(isturf(loc))
		sheathed = FALSE
		drawn_at = -1

/datum/eldritch_knowledge/base_blade
	name = "Принцип поединка"
	summary = "Дуэль в изнанке, Хватка со спины и «Выжидание», в котором пули спереди в секторе 90 градусов уходят вбок."
	details = list(
		"Хватка со спины вдобавок парализует на 1,5 секунды и ранит на 10: хватит, чтобы приставить клинок к горлу.",
		"«Вызов» бросают человеку не дальше 5 клеток, где откроется изнанка, если оба 10 секунд без урона; ответ ждут 20 секунд.",
		"Отказ или молчание в 5 клетках идут в дело и валят с ног на 3 секунды; снова - через 5 минут.",
		"Принявший уходит с вами в изнанку на 60 секунд; там работают все приёмы клинка, а Хватка и чужая магия - поражение.",
		"Проигравшего 12 секунд держит клятва (растолкать - 2 секунды), а живое сердце сразу примет его целью охоты.",
		"Ваше поражение обнуляет Темп, роняет клинок и закрывает вызовы на 5 минут; 5 минут на вашей шее виден порез-знак.",
	)
	role = HERETIC_ROLE_CRAFT
	gain_text = "Между взмахом и раной есть мгновение. Отныне оно принадлежит мне."
	route = PATH_BLADE
	cost = 0
	required_atoms = list(/obj/item/kitchen/knife, /obj/item/stack/sheet/metal)
	result_atoms = list(/obj/item/melee/sickly_blade/duelist)
	combat_resource_name = "Темп"
	resource_rules = list(
		"Начальный запас 2 из 3; удар тёмным клинком даёт 1 Темп не чаще раза в 4 секунды, в Танце граней - каждый.",
		"Парирование, взрыв метки и шаг дела дают по 1 Темпу.",
		"Если Темп пуст и 8 секунд не было ударов клинком и парирований, возвращается 1 Темп.",
		"Выпад, финт и танец стоят по 1 Темпу, Последний выпад - 2, ответ после парирования бесплатен.",
		"Проигранная дуэль обнуляет Темп.",
	)
	combat_resource = 2
	combat_resource_max = 3
	combat_resource_action = /obj/effect/proc_holder/spell/self/heretic_blade/parry
	var/datum/weakref/riposte_target
	var/riposte_until = 0
	var/riposte_ready_at = 0
	var/feint_opening = FALSE
	var/datum/weakref/feint_knowledge_ref
	COOLDOWN_DECLARE(feint_cooldown)
	COOLDOWN_DECLARE(idle_tempo)
	var/datum/status_effect/heretic_parry/active_parry
	var/datum/status_effect/heretic_blade_opening/opening_effect
	var/next_strike_tempo = 0
	var/ascension_active = FALSE
	var/obj/effect/proc_holder/spell/pointed/heretic_blade_challenge/challenge_spell
	var/datum/weakref/challenger_ref
	var/datum/weakref/challenged_ref
	var/challenge_serial = 0
	var/challenge_timer
	var/challenge_failure
	/// Ключ вызванного -> момент, с которого его снова можно вызвать.
	var/list/challenge_repeat = list()
	COOLDOWN_DECLARE(challenge_lockout)
	var/datum/heretic_blade_duel/active_duel
	var/datum/weakref/last_riposte_victim
	var/last_riposte_at = 0
	/// Цель -> момент, с которого её снова можно обезоружить.
	var/list/disarm_ready_at = list()
	var/datum/status_effect/heretic_blade_throat/throat_hold
	var/throat_failure
	COOLDOWN_DECLARE(throat_hint)
	var/obj/effect/abstract/heretic_vfx_attached/challenge_mark
	var/datum/weakref/backstab_ref
	var/backstab_at = -1
	var/datum/weakref/body_ref
	COOLDOWN_DECLARE(recall_cooldown)
	var/recall_failure
	var/thrust_timer
	var/thrust_failure
	var/datum/weakref/thrust_line_ref
	/// Гарда: меченый, чей следующий удар вплотную клинок отобьёт сам.
	var/datum/weakref/guard_target
	var/guard_until = 0
	/// Остриё: стрелок, чью пулю отбил клинок.
	var/datum/weakref/point_target
	var/point_until = 0
	COOLDOWN_DECLARE(sheath_cooldown)

/datum/eldritch_knowledge/base_blade/New()
	var/list/lines = details.Copy()
	lines.Insert(1, "Нож и лист железа на руне дают тёмный клинок, до [HERETIC_BLADE_LIMIT]. Выжидание без клинка в руке зовёт его с пола в [HERETIC_BLADE_RECALL_RANGE] клетках.")
	details = lines
	return ..()

/datum/eldritch_knowledge/base_blade/on_body_gain(mob/living/user)
	grant_combat_power(user)
	if(user?.mind && QDELETED(challenge_spell))
		challenge_spell = new
		user.mind.AddSpell(challenge_spell)
	unwatch_body()
	if(isliving(user))
		body_ref = WEAKREF(user)
		RegisterSignal(user, COMSIG_MOB_ITEM_ATTACK, PROC_REF(on_item_attack))
		RegisterSignal(user, COMSIG_LIVING_RUN_BLOCK, PROC_REF(guard_block))

/datum/eldritch_knowledge/base_blade/proc/unwatch_body()
	var/mob/living/body = body_ref?.resolve()
	if(body)
		UnregisterSignal(body, list(COMSIG_MOB_ITEM_ATTACK, COMSIG_LIVING_RUN_BLOCK))
	body_ref = null
	backstab_ref = null
	guard_target = null
	point_target = null

/datum/eldritch_knowledge/base_blade/on_life(mob/user)
	if(combat_resource >= HERETIC_BLADE_IDLE_TEMPO_CAP || !COOLDOWN_FINISHED(src, idle_tempo) || user.stat != CONSCIOUS)
		return
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(heretic?.get_knowledge(type) != src)
		return
	gain_combat_resource(HERETIC_BLADE_IDLE_TEMPO_CAP - combat_resource)
	COOLDOWN_START(src, idle_tempo, HERETIC_BLADE_IDLE_TEMPO_DELAY)

/datum/eldritch_knowledge/base_blade/on_body_lose(mob/living/user)
	remove_combat_power()
	unwatch_body()
	QDEL_NULL(challenge_spell)
	clear_challenge()
	QDEL_NULL(active_parry)
	QDEL_NULL(opening_effect)
	QDEL_NULL(throat_hold)
	user?.remove_status_effect(/datum/status_effect/heretic_blade_dance)
	cancel_thrust()
	riposte_target = null
	riposte_until = 0
	riposte_ready_at = 0
	feint_opening = FALSE
	feint_knowledge_ref = null
	last_riposte_victim = null

/datum/eldritch_knowledge/base_blade/Destroy()
	unwatch_body()
	QDEL_NULL(challenge_spell)
	clear_challenge()
	QDEL_NULL(active_parry)
	QDEL_NULL(opening_effect)
	QDEL_NULL(throat_hold)
	cancel_thrust()
	created_blades = null
	challenge_repeat.Cut()
	disarm_ready_at.Cut()
	riposte_target = null
	feint_knowledge_ref = null
	last_riposte_victim = null
	return ..()

/datum/eldritch_knowledge/base_blade/combat_resource_state()
	var/mob/living/target = challenged_ref?.resolve()
	if(target)
		return "Вызов ждёт ответа: [target.name]."
	if(active_duel)
		return "Идёт дуэль с [active_duel.rival?.name]."
	if(!COOLDOWN_FINISHED(src, challenge_lockout))
		return "Вызов закрыт после поражения ещё на [heretic_capture_seconds_left(challenge_lockout)] с."
	return "Вызов готов."

/datum/eldritch_knowledge/base_blade/on_mansus_grasp(atom/target, mob/user, proximity_flag, click_parameters)
	if(active_duel && user == active_duel.champion && isliving(target))
		active_duel.finish(HERETIC_BLADE_DUEL_LOST, "Хватка в честном поединке")
		return FALSE
	var/backstab_target = backstab_at == world.time ? backstab_ref?.resolve() : null
	backstab_ref = null
	if(!proximity_flag || !isliving(target))
		return FALSE
	var/mob/living/victim = target
	var/from_behind = backstab_target == victim || heretic_blade_behind(user, victim)
	if(!from_behind || victim.stat == DEAD || !heretic_can_affect(user, victim, chargecost = 0))
		hint_throat(user, victim)
		return FALSE
	victim.Paralyze(HERETIC_BLADE_BACKSTAB_PARALYZE)
	victim.apply_damage(HERETIC_BLADE_BACKSTAB_BRUTE, BRUTE, BODY_ZONE_CHEST)
	heretic_blade_backstab_fx(user, victim)
	victim.balloon_alert(user, "удар со спины!")
	to_chat(victim, span_userdanger("Удар в спину! Тело не слушается."))
	log_combat(user, victim, "бьёт Хваткой со спины")
	hint_throat(user, victim)
	return TRUE

/// Хватка валит цель раньше, чем знания её видят, а упавший поворачивается: со спины ли удар, решается до касания.
/datum/eldritch_knowledge/base_blade/proc/on_item_attack(mob/living/user, mob/living/target)
	SIGNAL_HANDLER
	if(!istype(user.get_active_held_item(), /obj/item/melee/touch_attack/mansus_fist) || !heretic_blade_behind(user, target))
		return
	backstab_ref = WEAKREF(target)
	backstab_at = world.time

/// Нападающий за спиной стоящей цели: шаг от него к цели совпадает со взглядом цели хотя бы по одной оси.
/proc/heretic_blade_behind(atom/attacker, mob/living/target)
	if(!isturf(attacker?.loc) || !isturf(target?.loc) || target.lying || attacker.z != target.z)
		return FALSE
	var/approach = get_dir(attacker, target)
	return approach && (approach & target.dir)

/// Цель готова для клинка у горла: еретик, у которого он есть и готов, видит подсказку над ней.
/datum/eldritch_knowledge/base_blade/proc/hint_throat(mob/living/user, mob/living/victim)
	if(!COOLDOWN_FINISHED(src, throat_hint) || !QDELETED(throat_hold) || throat_block_reason(user, victim))
		return FALSE
	var/obj/effect/proc_holder/spell/pointed/heretic_blade_throat/spell = locate() in user.mind?.spell_list
	if(!spell || spell.charge_counter < spell.charge_max)
		return FALSE
	COOLDOWN_START(src, throat_hint, HERETIC_BLADE_THROAT_HINT_COOLDOWN)
	victim.balloon_alert(user, "клинок к горлу!")
	return TRUE

/datum/eldritch_knowledge/base_blade/pocket_door(mob/living/user, mob/living/victim)
	if(!throat_door_holds(user, victim))
		return null
	return list("name" = "разрезом", "text" = "Тёмный клинок у горла [victim] вспарывает сам воздух.", "time" = HERETIC_BLADE_THROAT_DOOR_TIME, "check" = CALLBACK(src, PROC_REF(throat_door_holds), user, victim))

/// Цель стоит под своим Клинком у горла этого еретика.
/datum/eldritch_knowledge/base_blade/proc/throat_door_holds(mob/living/user, mob/living/victim)
	return !QDELETED(throat_hold) && throat_hold.owner == victim && throat_hold.holder == user

/datum/eldritch_knowledge/base_blade/pocket_exits(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/turf/slash = slash_exit(heretic?.pocket?.entry_turf)
	if(!slash)
		return null
	return list("Разрез: в [HERETIC_BLADE_SLASH_MIN]-[HERETIC_BLADE_SLASH_MAX] клетках от входа" = slash)

/// Случайный безопасный пол станции в HERETIC_BLADE_SLASH_MIN-HERETIC_BLADE_SLASH_MAX клетках от входа, не в охране и не в командовании.
/// Свободная клетка резерва - пустота между комнатами: изнанка вернула бы вышедшего туда обратно ко входу.
/datum/eldritch_knowledge/base_blade/proc/slash_exit(turf/entry)
	if(!entry)
		return null
	var/list/candidates = list()
	var/reserved_level = SSmapping.level_trait(entry.z, ZTRAIT_RESERVED)
	for(var/turf/open/floor/spot in RANGE_TURFS(HERETIC_BLADE_SLASH_MAX, entry))
		if(get_dist(spot, entry) >= HERETIC_BLADE_SLASH_MIN && (!reserved_level || SSmapping.used_turfs[spot]) && is_safe_turf(spot) && heretic_pocket_landable(spot) && heretic_pocket_exit_allowed(spot) && is_heretic_escape_area(get_area(spot)))
			candidates += spot
	return length(candidates) ? pick(candidates) : null

/datum/eldritch_knowledge/base_blade/track_blade(obj/item/melee/sickly_blade/blade, mob/living/user)
	. = ..()
	var/obj/item/melee/sickly_blade/duelist/duelist = blade
	if(istype(duelist))
		duelist.bound_mind = user?.mind

/datum/eldritch_knowledge/base_blade/proc/held_blade(mob/living/user, ignore_grab = FALSE)
	if(!user?.mind || heretic_incapacitated(user, ignore_grab))
		return null
	var/datum/antagonist/heretic/heretic = user.mind.has_antag_datum(/datum/antagonist/heretic)
	if(heretic?.get_knowledge(type) != src)
		return null
	for(var/obj/item/melee/sickly_blade/duelist/blade in user.held_items)
		if(blade.bound_mind == user.mind)
			return blade
	return null

/// Хватка Мансуса во второй руке не мешает стойкам клинка.
/datum/eldritch_knowledge/base_blade/proc/offhand_free(mob/living/user)
	return ascension_active || length(user.get_empty_held_indexes()) || (locate(/obj/item/melee/touch_attack/mansus_fist) in user.held_items)

/// Свой клинок, лежащий на виду не дальше HERETIC_BLADE_RECALL_RANGE клеток.
/datum/eldritch_knowledge/base_blade/proc/recallable_blade(mob/living/user)
	for(var/datum/weakref/blade_ref in created_blades)
		var/obj/item/melee/sickly_blade/duelist/blade = blade_ref.resolve()
		if(blade?.bound_mind == user.mind && isturf(blade.loc) && (blade in view(HERETIC_BLADE_RECALL_RANGE, user)))
			return blade
	return null

/datum/eldritch_knowledge/base_blade/proc/recall_block_reason(mob/living/user)
	if(!COOLDOWN_FINISHED(src, recall_cooldown))
		return "Клинок ещё не откликнется на зов: [heretic_capture_seconds_left(recall_cooldown)] с."
	if(!length(user.get_empty_held_indexes()))
		return "Освободите руку для клинка."
	if(!recallable_blade(user))
		return "Возьмите собственный тёмный клинок в руку: на виду в [HERETIC_BLADE_RECALL_RANGE] клетках ни один ваш клинок не лежит."
	return null

/datum/eldritch_knowledge/base_blade/proc/recall_blade(mob/living/user)
	recall_failure = recall_block_reason(user)
	if(recall_failure)
		return FALSE
	var/obj/item/melee/sickly_blade/duelist/blade = recallable_blade(user)
	var/turf/lying_at = get_turf(blade)
	if(!user.put_in_hands(blade))
		recall_failure = "Клинок не лёг в руку."
		return FALSE
	COOLDOWN_START(src, recall_cooldown, HERETIC_BLADE_RECALL_COOLDOWN)
	heretic_blade_recall_fx(lying_at, user)
	return TRUE

/datum/eldritch_knowledge/base_blade/proc/begin_parry(mob/living/user)
	if(!held_blade(user) || !offhand_free(user) || !QDELETED(active_parry))
		return FALSE
	var/datum/antagonist/heretic/heretic = user.mind.has_antag_datum(/datum/antagonist/heretic)
	var/upgraded = heretic.get_knowledge(/datum/eldritch_knowledge/blade_guard)
	var/window = upgraded ? 3 SECONDS : 2 SECONDS
	active_parry = user.apply_status_effect(/datum/status_effect/heretic_parry, src, window, upgraded ? 4 : 3)
	if(active_parry)
		user.visible_message(span_warning("[user] поднимает тёмный клинок, выжидая чужой удар."), span_notice("Выжидание включено: блоков — [active_parry.blocks_left], длительность — [window / (1 SECONDS)] сек."))
	return !!active_parry

/datum/eldritch_knowledge/base_blade/proc/record_parry(mob/living/user, mob/living/attacker)
	gain_combat_resource()
	COOLDOWN_START(src, idle_tempo, HERETIC_BLADE_IDLE_TEMPO_DELAY)
	var/datum/antagonist/heretic/heretic = user.mind.has_antag_datum(/datum/antagonist/heretic)
	var/datum/eldritch_knowledge/blade_guard/guard = heretic?.get_knowledge(/datum/eldritch_knowledge/blade_guard)
	if(guard)
		user.adjustStaminaLoss(-guard.passive_values[guard.passive_level])
	open_riposte(user, attacker)

/// Окно ответного удара по attacker на 5 секунд.
/datum/eldritch_knowledge/base_blade/proc/open_riposte(mob/living/user, mob/living/attacker)
	if(!heretic_can_affect(user, attacker, chargecost = 0))
		return
	riposte_target = WEAKREF(attacker)
	riposte_until = world.time + 5 SECONDS
	riposte_ready_at = 0
	feint_opening = FALSE
	feint_knowledge_ref = null
	QDEL_NULL(opening_effect)
	opening_effect = attacker.apply_status_effect(/datum/status_effect/heretic_blade_opening, src)
	new /obj/effect/temp_visual/heretic_path_feedback(get_turf(user), "eye_flash", "#b4ceff", 6, get_dir(user, attacker))
	to_chat(user, span_notice("Удар отбит! Следующее попадание по [attacker] в течение пяти секунд станет ответным ударом."))

/datum/eldritch_knowledge/base_blade/proc/feint(mob/living/user, mob/living/target)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/blade_guard/guard = heretic?.get_knowledge(/datum/eldritch_knowledge/blade_guard)
	if(!held_blade(user) || QDELETED(guard) || !offhand_free(user) || !QDELETED(active_parry) || !COOLDOWN_FINISHED(src, feint_cooldown))
		return FALSE
	if(world.time < riposte_until || !valid_feint_target(user, target) || !spend_combat_resource())
		return FALSE
	feint_opening = TRUE
	feint_knowledge_ref = WEAKREF(guard)
	riposte_target = WEAKREF(target)
	riposte_ready_at = world.time + HERETIC_BLADE_FEINT_WINDUP
	riposte_until = riposte_ready_at + HERETIC_BLADE_FEINT_WINDOW
	QDEL_NULL(opening_effect)
	opening_effect = target.apply_status_effect(/datum/status_effect/heretic_blade_opening, src, TRUE)
	COOLDOWN_START(src, feint_cooldown, HERETIC_BLADE_FEINT_COOLDOWN)
	user.do_attack_animation(target, used_item = held_blade(user))
	user.visible_message(span_warning("[user] обманным движением клинка раскрывает защиту [target]!"))
	playsound(target, 'modular_bluemoon/sound/heretic/blade_feint.ogg', HERETIC_BLADE_EVENT_VOLUME, TRUE)
	return TRUE

/datum/eldritch_knowledge/base_blade/proc/clear_feint(datum/eldritch_knowledge/blade_guard/guard)
	if(!feint_opening || (guard && feint_knowledge_ref != guard.weak_reference))
		return
	feint_opening = FALSE
	feint_knowledge_ref = null
	riposte_target = null
	riposte_ready_at = 0
	riposte_until = 0
	QDEL_NULL(opening_effect)

/datum/eldritch_knowledge/base_blade/proc/valid_feint_target(mob/living/user, mob/living/target)
	if(!isturf(user?.loc) || !isturf(target?.loc) || !heretic_can_affect(user, target, chargecost = 0) || !(target in view(HERETIC_BLADE_FEINT_RANGE, user)))
		return FALSE
	for(var/turf/place as anything in get_line(user, target))
		if(place.is_blocked_turf(exclude_mobs = TRUE))
			return FALSE
	return TRUE

/// Клетки Последнего выпада: по прямой через цель и дальше, до HERETIC_BLADE_THRUST_LENGTH клеток от старта.
/proc/heretic_blade_thrust_path(turf/start, turf/aim)
	if(!start || !aim || start.z != aim.z)
		return list()
	var/delta_x = aim.x - start.x
	var/delta_y = aim.y - start.y
	var/span = max(abs(delta_x), abs(delta_y))
	if(!span)
		return list()
	var/finish_x = clamp(start.x + round(delta_x * HERETIC_BLADE_THRUST_LENGTH / span, 1), 1, world.maxx)
	var/finish_y = clamp(start.y + round(delta_y * HERETIC_BLADE_THRUST_LENGTH / span, 1), 1, world.maxy)
	var/turf/finish = locate(finish_x, finish_y, start.z)
	var/list/path = get_line(start, aim) - start
	if(finish && finish != aim)
		path |= get_line(aim, finish)
	return path

/// Стена, стол или закрытая дверь на клетке, направленное окно на грани шага, а по диагонали - ещё и угол из двух преград.
/proc/heretic_blade_thrust_blocked(turf/from, turf/tile)
	if(!tile || !isopenturf(tile) || tile.density)
		return TRUE
	for(var/atom/movable/obstacle as anything in tile)
		if(obstacle.density && !ismob(obstacle) && (!(obstacle.flags_1 & ON_BORDER_1) || ISDIAGONALDIR(obstacle.dir)))
			return TRUE
	return !heretic_step_open(from, tile)

/datum/eldritch_knowledge/base_blade/proc/thrust_block_reason(mob/living/user, atom/target)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!isliving(user) || heretic?.get_knowledge(type) != src || !heretic.get_knowledge(/datum/eldritch_knowledge/spell/blade_last_thrust))
		return "Способность недоступна вашему пути или текущему телу."
	if(thrust_timer)
		return "Вы уже замахнулись для выпада."
	if(!held_blade(user))
		return "Возьмите собственный тёмный клинок в руку."
	if(combat_resource < HERETIC_BLADE_THRUST_COST)
		return "Для Последнего выпада нужно [HERETIC_BLADE_THRUST_COST] Темпа, сейчас [combat_resource]."
	if(!isliving(target) || target == user)
		return "Укажите противника: выпад пройдёт по прямой сквозь него."
	var/mob/living/victim = target
	if(victim.stat == DEAD || heretic_mansus_ally(user, victim))
		return "Выпад направляют на живого противника, не на служителя Мансуса."
	if(!isturf(user.loc) || !isturf(victim.loc) || victim.z != user.z || get_dist(user, victim) > HERETIC_BLADE_THRUST_RANGE || !(victim in view(HERETIC_BLADE_THRUST_RANGE, user)))
		return "Противник должен быть на виду не дальше [HERETIC_BLADE_THRUST_RANGE] клеток."
	if(!heretic_can_affect(user, victim, chargecost = 0))
		return "Цель защищена от магии: выпад её не заденет."
	var/list/path = heretic_blade_thrust_path(get_turf(user), get_turf(victim))
	if(!length(path) || heretic_blade_thrust_blocked(get_turf(user), path[1]))
		return "Прямой путь перекрыт вплотную к вам."
	return null

/// Замах виден всем: линия прорастает по будущему пути, и сошедший с неё уходит от удара.
/datum/eldritch_knowledge/base_blade/proc/begin_thrust(mob/living/user, mob/living/target)
	thrust_failure = thrust_block_reason(user, target)
	if(thrust_failure)
		return FALSE
	var/turf/start = get_turf(user)
	var/list/path = heretic_blade_thrust_path(start, get_turf(target))
	user.setDir(get_dir(start, target))
	var/obj/effect/temp_visual/heretic_vfx/thread/line = heretic_vfx_thread(start, path[length(path)], heretic_path_ink(PATH_BLADE, TRUE), HERETIC_BLADE_THRUST_WINDUP * 2)
	line?.grow(HERETIC_BLADE_THRUST_WINDUP)
	thrust_line_ref = line ? WEAKREF(line) : null
	user.visible_message(span_danger("[user] отводит тёмный клинок назад, целясь по прямой сквозь [target]!"), span_notice("Замах: не сходите с места, пока клинок не сорвётся."))
	playsound(user, 'modular_bluemoon/sound/heretic/blade_feint.ogg', HERETIC_BLADE_EVENT_VOLUME, TRUE)
	thrust_timer = addtimer(CALLBACK(src, PROC_REF(release_thrust), user, start, path), HERETIC_BLADE_THRUST_WINDUP, TIMER_STOPPABLE)
	return TRUE

/datum/eldritch_knowledge/base_blade/proc/cancel_thrust()
	deltimer(thrust_timer)
	thrust_timer = null
	var/obj/effect/temp_visual/heretic_vfx/thread/line = thrust_line_ref?.resolve()
	line?.fizzle(HERETIC_BLADE_THRUST_WINDUP / 2)
	thrust_line_ref = null

/// Плотный живой на клетке, кроме самого еретика: на него не приземлиться.
/proc/heretic_blade_thrust_occupied(turf/tile, mob/living/user)
	for(var/mob/living/body in tile)
		if(body != user && body.density)
			return TRUE
	return FALSE

/// Мышь, таракан или бабочка под ногами не враг: место в строю пронзённых занимают тела, разумные или с игроком.
/proc/heretic_blade_thrust_foe(mob/living/body)
	return body.density || body.mind || GET_CLIENT(body)

/// Рывок по линии: первые HERETIC_BLADE_THRUST_TARGETS врагов пронзены, следующий враг или преграда останавливают.
/datum/eldritch_knowledge/base_blade/proc/release_thrust(mob/living/user, turf/start, list/path)
	thrust_timer = null
	var/obj/effect/temp_visual/heretic_vfx/thread/line = thrust_line_ref?.resolve()
	thrust_line_ref = null
	var/reason
	if(QDELETED(user) || get_turf(user) != start || !held_blade(user))
		reason = "Выпад сорвался: вы сошли с места, упали или выпустили клинок. Темп цел."
	else if(!spend_combat_resource(HERETIC_BLADE_THRUST_COST))
		reason = "Выпад сорвался: не хватило Темпа."
	if(reason)
		line?.fizzle(HERETIC_BLADE_THRUST_WINDUP / 2)
		if(!QDELETED(user))
			heretic_refund_capture(user, /obj/effect/proc_holder/spell/pointed/heretic_last_thrust, reason)
		return 0
	line?.snap(HERETIC_BLADE_THRUST_WINDUP / 2)
	var/list/struck = list()
	var/turf/previous = start
	var/turf/landing = start
	for(var/turf/tile as anything in path)
		if(heretic_blade_thrust_blocked(previous, tile))
			break
		var/stopped = FALSE
		for(var/mob/living/body in tile)
			if(body == user || body.stat == DEAD || (body in struck) || heretic_mansus_ally(user, body) || !heretic_blade_thrust_foe(body))
				continue
			if(length(struck) >= HERETIC_BLADE_THRUST_TARGETS)
				stopped = TRUE
				break
			if(heretic_can_affect(user, body))
				struck += body
		if(stopped)
			break
		new /obj/effect/temp_visual/heretic_afterimage(previous, user, heretic_path_ink(PATH_BLADE, TRUE))
		previous = tile
		if(!isgroundlessturf(tile) && !heretic_blade_thrust_occupied(tile, user))
			landing = tile
	var/thrust_dir = get_dir(start, path[length(path)])
	if(landing != start)
		user.forceMove(landing)
	user.setDir(thrust_dir)
	user.adjustStaminaLoss(HERETIC_BLADE_THRUST_SELF_STAMINA)
	COOLDOWN_START(src, idle_tempo, HERETIC_BLADE_IDLE_TEMPO_DELAY)
	for(var/mob/living/victim as anything in struck)
		victim.apply_damage(HERETIC_BLADE_THRUST_BRUTE, BRUTE, BODY_ZONE_CHEST)
		victim.adjustStaminaLoss(HERETIC_BLADE_THRUST_STAMINA)
		victim.Knockdown(HERETIC_BLADE_THRUST_KNOCKDOWN)
		new /obj/effect/temp_visual/dir_setting/heretic_slash(get_turf(victim), thrust_dir, TRUE)
		log_combat(user, victim, "пронзает Последним выпадом", addition = "старт [AREACOORD(start)], финиш [AREACOORD(landing)]")
	playsound(landing, 'modular_bluemoon/sound/heretic/blade_lunge.ogg', HERETIC_BLADE_GONG_VOLUME, TRUE)
	if(length(struck))
		user.visible_message(span_danger("[user] проносится сквозь строй, и тёмный клинок рассекает всех на своём пути!"), span_notice("Последний выпад задел: [length(struck)]."))
		hint_throat(user, struck[length(struck)])
	else
		user.visible_message(span_warning("[user] проносится по пустой линии: выпад ушёл в пустоту."), span_warning("Выпад никого не задел, Темп потрачен."))
		log_game("[key_name(user)] проводит Последний выпад впустую из [AREACOORD(start)] в [AREACOORD(landing)].")
	return length(struck)

/datum/eldritch_knowledge/base_blade/on_eldritch_blade(atom/target, mob/living/user, proximity_flag, click_parameters)
	if(!proximity_flag || !held_blade(user) || !heretic_can_affect(user, target, chargecost = 0))
		return
	COOLDOWN_START(src, idle_tempo, HERETIC_BLADE_IDLE_TEMPO_DELAY)
	sheath_strike(user, target)
	if(world.time >= next_strike_tempo || user.has_status_effect(/datum/status_effect/heretic_blade_dance))
		gain_combat_resource()
		next_strike_tempo = world.time + 4 SECONDS
	try_riposte(target, user)

/datum/eldritch_knowledge/base_blade/on_eldritch_blade_damage(mob/living/target, mob/living/user, strike_damage)
	if(!ascension_active || !held_blade(user))
		return
	var/stolen = round(strike_damage * HERETIC_BLADE_LIFESTEAL)
	heretic_heal_damage(user, stolen)
	if(stolen > 0)
		heretic_vfx_stream(target, user, /particles/heretic_ascension/blade/lifesteal)

/datum/eldritch_knowledge/base_blade/proc/try_riposte(mob/living/target, mob/living/user)
	if(!held_blade(user) || !user.Adjacent(target) || !heretic_can_affect(user, target, chargecost = 0))
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(feint_opening && (!feint_knowledge_ref?.resolve() || heretic.get_knowledge(/datum/eldritch_knowledge/blade_guard) != feint_knowledge_ref.resolve()))
		clear_feint()
		return FALSE
	if(world.time < riposte_ready_at || world.time >= riposte_until || riposte_target?.resolve() != target)
		return FALSE
	var/from_feint = feint_opening
	feint_opening = FALSE
	feint_knowledge_ref = null
	riposte_target = null
	riposte_until = 0
	riposte_ready_at = 0
	QDEL_NULL(opening_effect)
	var/mob/living/victim = target
	var/bonus = from_feint ? HERETIC_BLADE_FEINT_DAMAGE : 18
	if(ascension_active && !from_feint)
		bonus += 12
	victim.adjustBruteLoss(bonus)
	if(!from_feint)
		victim.adjustStaminaLoss(15)
	if(!from_feint && heretic.get_knowledge(/datum/eldritch_knowledge/blade_riposte))
		victim.Knockdown(HERETIC_BLADE_RIPOSTE_KNOCKDOWN)
	if(!from_feint && user.has_status_effect(/datum/status_effect/heretic_blade_dance))
		heretic_heal_damage(user, 5)
		gain_combat_resource()
	if(!from_feint)
		last_riposte_victim = WEAKREF(victim)
		last_riposte_at = world.time
		disarm(user, victim)
	new /obj/effect/temp_visual/dir_setting/heretic_slash(get_turf(user), get_dir(user, victim), TRUE)
	playsound(victim, heretic_blade_riposte_sound(), HERETIC_BLADE_EVENT_VOLUME, TRUE)
	user.visible_message(span_danger("[user] отвечает точным выпадом по [victim]!"))
	if(!from_feint)
		hint_throat(user, victim)
	return TRUE

/datum/status_effect/heretic_parry
	id = "heretic_parry"
	duration = 2 SECONDS
	tick_interval = 0.2 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/heretic_parry
	status_type = STATUS_EFFECT_REPLACE
	on_remove_on_mob_delete = TRUE
	var/datum/weakref/knowledge_ref
	var/expires_at
	var/blocks_left = 1
	var/stance_ready = TRUE
	var/list/stance_overlay

/datum/status_effect/heretic_parry/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_blade/knowledge, window, blocks)
	knowledge_ref = WEAKREF(knowledge)
	duration = window
	expires_at = world.time + window
	blocks_left = blocks
	. = ..()
	if(.)
		update_stance_feedback()

/datum/status_effect/heretic_parry/tick()
	if(world.time >= expires_at)
		qdel(src)
		return
	update_stance_feedback()

/datum/status_effect/heretic_parry/proc/update_stance_feedback()
	var/datum/eldritch_knowledge/base_blade/knowledge = knowledge_ref?.resolve()
	var/reason
	if(heretic_incapacitated(owner))
		reason = "Вы не можете действовать."
	else if(!knowledge?.held_blade(owner))
		reason = "Возьмите свой клинок в руку."
	else if(!knowledge.offhand_free(owner))
		reason = "Освободите вторую руку."
	if(reason && stance_ready)
		to_chat(owner, span_warning("Выжидание не действует! [reason]"))
	else if(!reason && !stance_ready)
		to_chat(owner, span_notice("Выжидание снова действует."))
	stance_ready = !reason
	if(linked_alert)
		var/remaining = CEILING(max(0, expires_at - world.time - 0.1) / (1 SECONDS), 1)
		linked_alert.name = stance_ready ? "Выжидание: активно" : "Выжидание: не действует"
		linked_alert.desc = "Осталось блоков: [blocks_left]; времени: [remaining] сек. [reason || "Держите свой клинок в руке и оставьте вторую руку свободной."]"
		linked_alert.color = stance_ready ? "#b6c9f4" : "#ff7766"
		linked_alert.maptext = MAPTEXT("<div style='text-align:center;font-size:8px;background-color:#17111d'>[stance_ready ? blocks_left : "!"]<br>[remaining]с</div>")
	return stance_ready

/atom/movable/screen/alert/status_effect/heretic_parry
	name = "Выжидание"
	desc = "Свой клинок и свободная вторая рука позволяют отражать атаки."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "blade_parry"
	maptext_width = 32
	maptext_height = 24

/datum/status_effect/heretic_parry/on_apply()
	. = ..()
	if(!.)
		return FALSE
	RegisterSignal(owner, COMSIG_LIVING_RUN_BLOCK, PROC_REF(parry_attack))
	RegisterSignal(owner, COMSIG_ATOM_UPDATE_OVERLAYS, PROC_REF(keep_stance_overlay))
	stance_overlay = heretic_blade_guard_appearance(owner)
	owner.update_icon()
	playsound(owner, 'modular_bluemoon/sound/heretic/blade_guard.ogg', HERETIC_BLADE_QUIET_VOLUME, TRUE)
	return TRUE

/datum/status_effect/heretic_parry/on_remove()
	UnregisterSignal(owner, list(COMSIG_LIVING_RUN_BLOCK, COMSIG_ATOM_UPDATE_OVERLAYS))
	owner.update_icon()
	stance_overlay = null
	var/datum/eldritch_knowledge/base_blade/knowledge = knowledge_ref?.resolve()
	if(knowledge?.active_parry == src)
		knowledge.active_parry = null
		if(!QDELETED(owner) && (world.time >= expires_at || !blocks_left))
			to_chat(owner, span_notice("Выжидание окончено: [blocks_left ? "время вышло" : "все блоки израсходованы"]."))
	return ..()

/datum/status_effect/heretic_parry/proc/keep_stance_overlay(atom/source, list/overlays)
	SIGNAL_HANDLER
	if(stance_overlay)
		overlays += stance_overlay

/datum/status_effect/heretic_parry/be_replaced()
	on_remove()
	return ..()

/// Видимый просвет в защите сообщает самой цели, что следующий ответ особенно опасен.
/datum/status_effect/heretic_blade_opening
	id = "heretic_blade_opening"
	duration = 5 SECONDS
	tick_interval = 1 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/heretic_blade_opening
	status_type = STATUS_EFFECT_MULTIPLE
	on_remove_on_mob_delete = TRUE
	var/datum/weakref/knowledge_ref
	var/mutable_appearance/opening_overlay
	var/from_feint = FALSE

/datum/status_effect/heretic_blade_opening/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_blade/knowledge, feint = FALSE)
	knowledge_ref = WEAKREF(knowledge)
	from_feint = feint
	if(from_feint)
		duration = HERETIC_BLADE_FEINT_WINDUP + HERETIC_BLADE_FEINT_WINDOW
	. = ..()
	if(linked_alert)
		linked_alert.desc = from_feint ? "Финт раскрыл вашу защиту: через 0,6 секунды следующий удар противника станет усиленным на 3 секунды. Разорвите дистанцию!" : "Ваш удар отбит: 5 секунд противник может ответить усиленным выпадом. Разорвите дистанцию!"
		update_countdown()

/datum/status_effect/heretic_blade_opening/on_apply()
	. = ..()
	if(!.)
		return FALSE
	opening_overlay = mutable_appearance('modular_bluemoon/icons/obj/heretic_blade_fx.dmi', "blade_opening", ABOVE_MOB_LAYER)
	RegisterSignal(owner, COMSIG_ATOM_UPDATE_OVERLAYS, PROC_REF(keep_opening_overlay))
	owner.update_icon()
	to_chat(owner, span_userdanger((from_feint ? "Противник проводит финт: через 0,6 секунды его следующий удар получит усиление на три секунды. Разорвите дистанцию!" : "Ваш удар отбит: пять секунд противник может ответить усиленным выпадом. Разорвите дистанцию!")))
	return TRUE

/datum/status_effect/heretic_blade_opening/tick()
	update_countdown()

/datum/status_effect/heretic_blade_opening/proc/update_countdown()
	if(!linked_alert)
		return
	var/left = CEILING(max(0, duration - world.time - 0.1) / (1 SECONDS), 1)
	linked_alert.maptext = MAPTEXT("<div style='text-align:center;font-size:8px;background-color:#17111d'>[left]с</div>")

/atom/movable/screen/alert/status_effect/heretic_blade_opening
	name = "Просвет в защите"
	desc = "Противник видит брешь в вашей защите: его следующий удар станет усиленным. Разорвите дистанцию!"
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "blade_opening"
	maptext_width = 32
	maptext_height = 12

/datum/status_effect/heretic_blade_opening/on_remove()
	UnregisterSignal(owner, COMSIG_ATOM_UPDATE_OVERLAYS)
	owner.update_icon()
	opening_overlay = null
	var/datum/eldritch_knowledge/base_blade/knowledge = knowledge_ref?.resolve()
	if(knowledge?.opening_effect == src)
		knowledge.opening_effect = null
	knowledge_ref = null
	return ..()

/datum/status_effect/heretic_blade_opening/proc/keep_opening_overlay(atom/source, list/overlays)
	SIGNAL_HANDLER
	if(opening_overlay)
		overlays += opening_overlay

/// Общий фильтр стойки и орбиты: какие атаки вообще можно отбить клинком.
/proc/heretic_blade_blockable(real_attack, damage, attack_type, list/return_list)
	if(!real_attack || (attack_type & ATTACK_TYPE_PARRY_COUNTERATTACK) || !(attack_type & (ATTACK_TYPE_MELEE | ATTACK_TYPE_UNARMED | ATTACK_TYPE_PROJECTILE | ATTACK_TYPE_THROWN)))
		return FALSE
	if((attack_type & ATTACK_TYPE_UNARMED) && !(attack_type & ATTACK_TYPE_MELEE) && damage <= 0)
		return FALSE
	return damage > 0 || (attack_type & (ATTACK_TYPE_UNARMED | ATTACK_TYPE_PROJECTILE)) || return_list?[BLOCK_CONTEXT_DAMAGE] > 0

/// Удар без указанного нападающего приписывается мобу, который сам и есть атакующий объект.
/proc/heretic_blade_aggressor(atom/object, mob/attacker)
	return attacker || (ismob(object) ? object : null)

/// Стойка и орбита решают одинаково, так что атаку берёт ровно один из них.
/datum/status_effect/heretic_parry/proc/would_parry(mob/living/source, attack_type, mob/attacker)
	if(world.time >= expires_at || blocks_left <= 0 || !update_stance_feedback())
		return FALSE
	if(ismob(attacker) && (attacker == source || heretic_mansus_ally(source, attacker)))
		return FALSE
	return (attack_type & (ATTACK_TYPE_PROJECTILE | ATTACK_TYPE_THROWN)) || source.Adjacent(attacker)

/datum/status_effect/heretic_parry/proc/parry_attack(mob/living/source, real_attack, atom/object, damage, attack_text, attack_type, armour_penetration, mob/living/attacker, def_zone, list/return_list, attack_direction)
	SIGNAL_HANDLER
	if(return_list?[HERETIC_BLOCK_ABSORBED] || !heretic_blade_blockable(real_attack, damage, attack_type, return_list))
		return BLOCK_NONE
	var/mob/aggressor = heretic_blade_aggressor(object, attacker)
	if(!would_parry(source, attack_type, aggressor))
		return BLOCK_NONE
	var/datum/eldritch_knowledge/base_blade/knowledge = knowledge_ref?.resolve()
	blocks_left--
	knowledge.record_parry(source, aggressor)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(source)
	heretic?.advance_combat_deed(aggressor, PATH_BLADE)
	playsound(source, 'modular_bluemoon/sound/heretic/parry.ogg', 60, TRUE)
	return_list?[HERETIC_BLOCK_ABSORBED] = TRUE
	. = BLOCK_SUCCESS
	if((attack_type & ATTACK_TYPE_PROJECTILE) && heretic_blade_deflectable(source, object))
		heretic_blade_deflect(source, object)
		. |= BLOCK_REDIRECTED
	if(!blocks_left)
		qdel(src)
	else
		update_stance_feedback()

/// Отбить пулю: снаряд в лицо, в секторе HERETIC_BLADE_DEFLECT_ARC, уходит вбок; остальные стойка просто гасит.
/proc/heretic_blade_deflectable(mob/living/source, atom/object)
	if(!istype(object, /obj/item/projectile))
		return FALSE
	var/obj/item/projectile/projectile = object
	if(projectile.hitscan)
		return FALSE
	var/incoming = SIMPLIFY_DEGREES(projectile.Angle + 180)
	return abs(MODULUS(incoming - dir2angle(source.dir) + 180, 360) - 180) <= HERETIC_BLADE_DEFLECT_ARC / 2

/proc/heretic_blade_deflect(mob/living/source, obj/item/projectile/projectile)
	projectile.ignore_source_check = TRUE
	projectile.setAngle(SIMPLIFY_DEGREES(projectile.Angle + pick(-HERETIC_BLADE_DEFLECT_TURN, HERETIC_BLADE_DEFLECT_TURN)))
	source.visible_message(span_warning("[source] отбивает [projectile] тёмным клинком в сторону!"), span_notice("Вы отбиваете [projectile] в сторону."))
	var/datum/antagonist/heretic/heretic = IS_HERETIC(source)
	var/datum/eldritch_knowledge/base_blade/blade = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	blade?.mark_shooter(source, projectile.firer)

/datum/eldritch_knowledge/blade_disarm
	name = "Обезоруживание"
	summary = "Ответный удар и взрыв метки выбивают предмет из активной руки цели."
	details = list(
		"Оружие, щит или дубинка отлетают на 2 клетки в сторону от вас; стена остановит их раньше.",
		"Одну цель можно обезоружить раз в 6 секунд, приросший к руке предмет не выпадет.",
		"Цель с пустой активной рукой после вашего ответного удара 3 секунды годится для Клинка у горла.",
		"Здесь выбирается школа клинка - Гарда, Остриё или Ножны; выбор до конца раунда.",
	)
	role = HERETIC_ROLE_CONTROL
	gain_text = "Я различаю в толпе лишь одно движение."
	route = PATH_BLADE
	cost = 1

/datum/eldritch_knowledge/blade_disarm/on_mark_detonated(mob/living/user, mob/living/target)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/blade = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	blade?.disarm(user, target)
	blade?.arm_guard(user, target)

/datum/eldritch_knowledge/base_blade/proc/school_is(mob/living/user, id)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	return heretic?.get_knowledge(type) == src && heretic.subpath_is(id)

/// Держит только чужая хватка: без неё еретик мог бы действовать.
/datum/eldritch_knowledge/base_blade/proc/held_only_by_grab(mob/living/user)
	return heretic_incapacitated(user) && !heretic_incapacitated(user, TRUE)

/datum/eldritch_knowledge/base_blade/proc/guard_escape_reason(mob/living/user)
	if(!school_is(user, HERETIC_SUBPATH_BLADE_GUARD))
		return "Вас крепко держат: из хватки Выжидание вырывает только Гарда."
	if(!held_blade(user, TRUE))
		return "Возьмите собственный тёмный клинок в руку."
	if(combat_resource < HERETIC_BLADE_GUARD_ESCAPE_COST)
		return "Чтобы вырваться из хватки, нужен [HERETIC_BLADE_GUARD_ESCAPE_COST] Темп, сейчас [combat_resource]."
	return null

/// Гарда: Выжидание в крепкой хватке за Темп вырывает еретика и открывает ответ держащему.
/datum/eldritch_knowledge/base_blade/proc/guard_escape(mob/living/user)
	var/mob/living/holder = user.pulledby
	if(!holder || guard_escape_reason(user) || !spend_combat_resource(HERETIC_BLADE_GUARD_ESCAPE_COST))
		return FALSE
	holder.stop_pulling()
	COOLDOWN_START(src, idle_tempo, HERETIC_BLADE_IDLE_TEMPO_DELAY)
	open_riposte(user, holder)
	heretic_blade_reflex_fx(user, holder)
	playsound(user, 'modular_bluemoon/sound/heretic/parry.ogg', 60, TRUE)
	user.visible_message(span_danger("[user] выворачивается из хватки [holder], и тёмный клинок уже смотрит ему в лицо!"), span_notice("Гарда: вы вырвались из хватки, ответ по [holder] открыт."))
	log_combat(user, holder, "вырывается из хватки Гардой")
	if(offhand_free(user))
		begin_parry(user)
	return TRUE

/// Гарда: после взрыва Метки Клинка следующий удар меченого вплотную клинок отбивает сам.
/datum/eldritch_knowledge/base_blade/proc/arm_guard(mob/living/user, mob/living/target)
	if(!isliving(target) || !school_is(user, HERETIC_SUBPATH_BLADE_GUARD))
		return FALSE
	guard_target = WEAKREF(target)
	guard_until = world.time + HERETIC_BLADE_GUARD_MARK_WINDOW
	return TRUE

/datum/eldritch_knowledge/base_blade/proc/guard_block(mob/living/source, real_attack, atom/object, damage, attack_text, attack_type, armour_penetration, mob/living/attacker, def_zone, list/return_list, attack_direction)
	SIGNAL_HANDLER
	if(return_list?[HERETIC_BLOCK_ABSORBED] || world.time >= guard_until || (attack_type & (ATTACK_TYPE_PROJECTILE | ATTACK_TYPE_THROWN)) || !heretic_blade_blockable(real_attack, damage, attack_type, return_list))
		return BLOCK_NONE
	var/mob/living/aggressor = heretic_blade_aggressor(object, attacker)
	if(!isliving(aggressor) || aggressor != guard_target?.resolve() || !source.Adjacent(aggressor) || !held_blade(source) || !school_is(source, HERETIC_SUBPATH_BLADE_GUARD))
		return BLOCK_NONE
	guard_target = null
	guard_until = 0
	record_parry(source, aggressor)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(source)
	heretic?.advance_combat_deed(aggressor, PATH_BLADE)
	heretic_blade_reflex_fx(source, aggressor)
	playsound(source, 'modular_bluemoon/sound/heretic/parry.ogg', 60, TRUE)
	source.visible_message(span_warning("Тёмный клинок в руке [source] сам встречает [attack_text]!"), span_notice("Гарда: клинок отбил [attack_text] меченого."))
	return_list?[HERETIC_BLOCK_ABSORBED] = TRUE
	return BLOCK_SUCCESS

/// Остриё: стрелок, чью пулю отбил клинок, на HERETIC_BLADE_POINT_MARK_DURATION становится мишенью Выпада.
/datum/eldritch_knowledge/base_blade/proc/mark_shooter(mob/living/user, mob/living/shooter)
	if(!isliving(shooter) || shooter == user || shooter.stat == DEAD || heretic_mansus_ally(user, shooter) || !school_is(user, HERETIC_SUBPATH_BLADE_POINT))
		return FALSE
	point_target = WEAKREF(shooter)
	point_until = world.time + HERETIC_BLADE_POINT_MARK_DURATION
	shooter.balloon_alert(user, "мишень острия!")
	if(GET_CLIENT(shooter))
		to_chat(shooter, span_warning("Пуля звенит о клинок, и клинок запомнил ваш выстрел."))
	return TRUE

/datum/eldritch_knowledge/base_blade/proc/point_marked(mob/living/user, mob/living/victim)
	return victim && world.time < point_until && point_target?.resolve() == victim && school_is(user, HERETIC_SUBPATH_BLADE_POINT)

/datum/eldritch_knowledge/base_blade/proc/lunge_cooldown(mob/living/user)
	return school_is(user, HERETIC_SUBPATH_BLADE_POINT) ? HERETIC_BLADE_POINT_LUNGE_COOLDOWN : HERETIC_BLADE_LUNGE_COOLDOWN

/datum/eldritch_knowledge/base_blade/proc/throat_cooldown(mob/living/user)
	return school_is(user, HERETIC_SUBPATH_BLADE_SHEATH) ? HERETIC_BLADE_SHEATH_THROAT_COOLDOWN : HERETIC_BLADE_THROAT_COOLDOWN

/// Ножны: первый удар в HERETIC_BLADE_SHEATH_WINDOW после того, как клинок вынут из сумки, кармана или с пояса, валит как Хватка со спины.
/datum/eldritch_knowledge/base_blade/proc/sheath_strike(mob/living/user, mob/living/victim)
	var/obj/item/melee/sickly_blade/duelist/blade = user.get_active_held_item()
	if(!istype(blade) || blade.bound_mind != user.mind || blade.drawn_at < 0)
		return FALSE
	var/drawn_at = blade.drawn_at
	blade.drawn_at = -1
	if(world.time > drawn_at + HERETIC_BLADE_SHEATH_WINDOW || !isliving(victim) || victim.stat == DEAD || !school_is(user, HERETIC_SUBPATH_BLADE_SHEATH) || !COOLDOWN_FINISHED(src, sheath_cooldown))
		return FALSE
	COOLDOWN_START(src, sheath_cooldown, HERETIC_BLADE_SHEATH_COOLDOWN)
	victim.Paralyze(HERETIC_BLADE_BACKSTAB_PARALYZE)
	victim.apply_damage(HERETIC_BLADE_BACKSTAB_BRUTE, BRUTE, BODY_ZONE_CHEST)
	heretic_blade_backstab_fx(user, victim)
	victim.balloon_alert(user, "удар из ножен!")
	to_chat(victim, span_userdanger("Клинок бьёт прямо из ножен! Тело не слушается."))
	log_combat(user, victim, "бьёт клинком из ножен")
	hint_throat(user, victim)
	return TRUE

/datum/heretic_subpath/blade/on_lost(datum/antagonist/heretic/heretic, mob/living/body)
	var/datum/eldritch_knowledge/base_blade/blade = heretic.get_knowledge(/datum/eldritch_knowledge/base_blade)
	if(blade)
		blade.guard_target = null
		blade.point_target = null

/datum/eldritch_knowledge/spell/blade_lunge
	name = "Шаг между ударами"
	summary = "Выпад: за 1 Темп рывок к врагу до 5 клеток по свободному пути."
	details = list(
		"Удар выпада: 20 ушибов, 20 урона выносливости и падение на 1,5 секунды.",
		"По только что парированному врагу выпад проводит ещё и ответный удар.",
		"Стены, столы и закрытые двери на пути отменяют выпад, Темп и перезарядка остаются.",
		"Промах по полу рядом с врагом наводит выпад на него. Перезарядка 10 секунд, с Остриём 6.",
	)
	role = HERETIC_ROLE_ATTACK
	gain_text = "Расстояние - лишь пауза между двумя ударами. Я её сокращаю."
	route = PATH_BLADE
	cost = 1
	spell_to_add = /obj/effect/proc_holder/spell/pointed/heretic_lunge

/datum/eldritch_knowledge/blade_mark
	name = "Метка поединка"
	summary = "Хватка ставит метку Клинка на 15 секунд, удар тёмным клинком её взрывает."
	details = list(
		"Взрыв отнимает у цели 25 выносливости и даёт вам 1 Темп.",
		"С Обезоруживанием взрыв ещё и выбивает предмет из руки цели.",
	)
	role = HERETIC_ROLE_MARK
	gain_text = "Порез отмечает того, с кем я ещё не закончил."
	route = PATH_BLADE
	cost = 2

/datum/eldritch_knowledge/blade_mark/on_mansus_grasp(atom/target, mob/living/user, proximity_flag)
	if(!proximity_flag || !heretic_can_affect(user, target))
		return FALSE
	var/mob/living/victim = target
	victim.apply_status_effect(/datum/status_effect/eldritch/blade)
	return TRUE

/datum/status_effect/eldritch/blade
	id = "blade_mark"
	mark_name = "Метка Клинка"
	mark_alert_state = "sigil_blade"
	effect_sprite = "emark5"
	effect_sprite_layer = ABOVE_MOB_LAYER
	detonation_sound = 'modular_bluemoon/sound/heretic/blade_mark.ogg'
	detonation_visual = /obj/effect/temp_visual/heretic_path_feedback/blade_mark

/datum/status_effect/eldritch/blade/on_effect()
	owner.adjustStaminaLoss(25)
	return ..()

/datum/eldritch_knowledge/blade_guard
	parent_type = /datum/eldritch_knowledge/spell
	spell_to_add = /obj/effect/proc_holder/spell/pointed/heretic_feint
	name = "Неподвижная грань"
	summary = "Выжидание дольше и крепче, открывается Финт, а вилка и два прута дают камертон."
	details = list(
		"Выжидание длится 3 секунды и держит 4 блока, парирование возвращает от 10 выносливости.",
		"Финт за 1 Темп раскрывает врага в 3 клетках: через 0,6 секунды у вас 3 секунды на удар с +10 ушибами.",
		"Финту нужны свой клинок и пустая вторая рука; с ответом он не складывается. Перезарядка 8 секунд.",
		"Камертон при пустом Темпе за 2 секунды настройки меняет 8 ушибов на 1 Темп, перезарядка 25 секунд.",
		"Для камертона нужен свой клинок во второй руке; камертон бывает только один.",
	)
	role = HERETIC_ROLE_PASSIVE
	gain_text = "Грань не движется. Она ждёт, и всё, что летит в неё, ломается само."
	route = PATH_BLADE
	cost = 1
	required_atoms = list(/obj/item/kitchen/fork, /obj/item/stack/rods, /obj/item/stack/rods)
	result_atoms = list(/obj/item/heretic_path_relic/tuning_fork)
	var/datum/weakref/blade_ref

/datum/eldritch_knowledge/blade_guard/on_body_gain(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	blade_ref = knowledge ? WEAKREF(knowledge) : null
	return ..()

/datum/eldritch_knowledge/blade_guard/on_body_lose(mob/living/user)
	var/datum/eldritch_knowledge/base_blade/knowledge = blade_ref?.resolve()
	knowledge?.clear_feint(src)
	blade_ref = null
	return ..()

/datum/eldritch_knowledge/blade_guard/Destroy()
	on_body_lose(null)
	return ..()

/datum/eldritch_knowledge/spell/blade_throat
	name = "Клинок у горла"
	summary = "Клинок у горла соседа: тот замирает до 12 секунд и идёт за вами шагом, а цель охоты можно увести разрезом."
	details = list(
		"Сбейте цель Хваткой или Выпадом и приставьте клинок, когда над ней всплывёт «клинок к горлу!»; замах - полсекунды.",
		"Цель с пустой активной рукой годится и 3 секунды после ответа Выжидания; от клинка спасает защита от магии.",
		"Заложник не двигается сам и идёт за вами шагом, обряд сердцем над ним работает; его можно растолкать за 2 секунды.",
		"Цель охоты у горла сердце уводит разрезом в изнанку за 1,5 секунды; нулевой жезл по любому из вас снимает захват.",
		"Захват срывается, если вы отойдёте дальше клетки, упадёте, вас оглушат, ударят на 15+ урона или клинок выпадет из руки.",
		"После захвата цель до минуты невосприимчива к нему и 15 секунд - к любому захвату. Перезарядка 45 секунд, с Ножнами 35.",
	)
	role = HERETIC_ROLE_CAPTURE
	gain_text = "Остриё замерло у самой кожи. Теперь он слушает каждое моё слово."
	route = PATH_BLADE
	cost = 2
	spell_to_add = /obj/effect/proc_holder/spell/pointed/heretic_blade_throat

/datum/eldritch_knowledge/spell/blade_last_thrust
	name = "Последний выпад"
	summary = "За 2 Темпа рывок на 5 клеток по прямой сквозь двух врагов: каждому 25 ушибов и падение на секунду."
	details = list(
		"Укажите врага не дальше 4 клеток: полсекунды замаха над полом прорастает линия, потом вы проноситесь по ней.",
		"Первые двое на линии получают 25 ушибов, 20 урона выносливости и падают на 1 секунду; третий враг вас остановит.",
		"Вы оказываетесь у них за спиной, а сбитого последним можно сразу взять Клинком у горла.",
		"Сошедший с линии за время замаха уходит от удара, а Темп сгорает. Защищённых от магии клинок минует.",
		"Стены, двери, столы и окна обрывают рывок, над пустотой не встать. Рывок стоит 25 выносливости, перезарядка 30 секунд.",
	)
	gain_text = "Один шаг, одна линия, и никого между мной и целью."
	role = HERETIC_ROLE_ATTACK
	route = PATH_BLADE
	cost = 1
	spell_to_add = /obj/effect/proc_holder/spell/pointed/heretic_last_thrust

/datum/eldritch_knowledge/blade_riposte
	name = "Ошибка противника"
	sacs_needed = HERETIC_PENULTIMATE_SACRIFICES
	summary = "Свой клинок раз в 20 секунд сам отбивает удар вплотную, а ответ сбивает врага с ног на 0,6 секунды."
	details = list(
		"Первый удар врага вплотную клинок в руке отбивает сам, без Выжидания и свободной руки; дальше 20 секунд ждать.",
		"Такое парирование даёт Темп, шаг дела и окно ответного удара, как обычное.",
		"Ответный удар после любого парирования сбивает врага на 0,6 секунды: сбитый годится для Клинка у горла.",
		"Поднятое Выжидание принимает удар раньше, клинки орбиты - позже; выстрелы и броски не отбиваются сами.",
		"Удар после финта не сбивает.",
	)
	role = HERETIC_ROLE_CONTROL
	gain_text = "Каждый промах - приглашение. Мой клинок принимает его раньше меня."
	route = PATH_BLADE
	cost = 2
	var/datum/weakref/body_ref
	var/reflex_ready_at = 0
	var/reflex_taken_at = -1
	var/datum/weakref/reflex_taken_ref

/datum/eldritch_knowledge/blade_riposte/on_body_gain(mob/living/user)
	release_body()
	if(!isliving(user))
		return
	body_ref = WEAKREF(user)
	RegisterSignal(user, COMSIG_LIVING_RUN_BLOCK, PROC_REF(reflex_block))

/datum/eldritch_knowledge/blade_riposte/on_body_lose(mob/living/user)
	release_body()

/datum/eldritch_knowledge/blade_riposte/Destroy()
	release_body()
	return ..()

/datum/eldritch_knowledge/blade_riposte/proc/release_body()
	var/mob/living/body = body_ref?.resolve()
	if(body)
		UnregisterSignal(body, COMSIG_LIVING_RUN_BLOCK)
	body_ref = null
	reflex_taken_ref = null

/// Сам ли клинок встретит эту атаку; принятая атака остаётся за ним до конца тика, так что орбита её не перехватит.
/datum/eldritch_knowledge/blade_riposte/proc/reflex_would_take(mob/living/source, atom/object, attack_type, mob/aggressor)
	if(reflex_taken_at == world.time && reflex_taken_ref?.resolve() == object)
		return TRUE
	if(body_ref?.resolve() != source || world.time < reflex_ready_at || source.stat != CONSCIOUS || !(attack_type & (ATTACK_TYPE_MELEE | ATTACK_TYPE_UNARMED)) || (attack_type & (ATTACK_TYPE_PROJECTILE | ATTACK_TYPE_THROWN)))
		return FALSE
	if(!ismob(aggressor) || aggressor == source || heretic_mansus_ally(source, aggressor) || !source.Adjacent(aggressor))
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(source)
	var/datum/eldritch_knowledge/base_blade/blade = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	if(!blade?.held_blade(source))
		return FALSE
	return QDELETED(blade.active_parry) || !blade.active_parry.would_parry(source, attack_type, aggressor)

/datum/eldritch_knowledge/blade_riposte/proc/reflex_block(mob/living/source, real_attack, atom/object, damage, attack_text, attack_type, armour_penetration, mob/living/attacker, def_zone, list/return_list, attack_direction)
	SIGNAL_HANDLER
	if(return_list?[HERETIC_BLOCK_ABSORBED] || !heretic_blade_blockable(real_attack, damage, attack_type, return_list))
		return BLOCK_NONE
	var/mob/aggressor = heretic_blade_aggressor(object, attacker)
	if(reflex_taken_at == world.time && reflex_taken_ref?.resolve() == object)
		return_list?[HERETIC_BLOCK_ABSORBED] = TRUE
		return BLOCK_SUCCESS
	if(!reflex_would_take(source, object, attack_type, aggressor))
		return BLOCK_NONE
	reflex_ready_at = world.time + HERETIC_BLADE_REFLEX_COOLDOWN
	reflex_taken_at = world.time
	reflex_taken_ref = WEAKREF(object)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(source)
	var/datum/eldritch_knowledge/base_blade/blade = heretic.get_knowledge(/datum/eldritch_knowledge/base_blade)
	blade.record_parry(source, aggressor)
	heretic.advance_combat_deed(aggressor, PATH_BLADE)
	heretic_blade_reflex_fx(source, aggressor)
	source.visible_message(span_warning("Тёмный клинок в руке [source] сам встречает [attack_text]!"), span_notice("Клинок сам отбил [attack_text]. Следующий такой отбив - через [HERETIC_BLADE_REFLEX_COOLDOWN / (1 SECONDS)] секунд."))
	return_list?[HERETIC_BLOCK_ABSORBED] = TRUE
	return BLOCK_SUCCESS

/datum/eldritch_knowledge/spell/blade_dance
	name = "Ритм поединка"
	summary = "Танец граней: за 1 Темп 10 секунд вы быстрее, а каждый удар клинком даёт Темп."
	details = list(
		"Пока длится танец, Темп приходит с каждого попадания тёмным клинком, без паузы в 4 секунды.",
		"Ответные удары во время танца лечат 5 ушибов и возвращают ещё 1 Темп.",
		"Выпавший из руки клинок обрывает танец. Перезарядка 30 секунд.",
	)
	role = HERETIC_ROLE_SUPPORT
	gain_text = "У поединка одна музыка - звон моей стали, и я танцую под неё."
	route = PATH_BLADE
	cost = 1
	spell_to_add = /obj/effect/proc_holder/spell/self/heretic_blade/dance

/datum/eldritch_knowledge/final_eldritch/blade_final
	name = "Последний поединок"
	summary = "Вокруг вас кружат четыре клинка, ваш клинок пьёт кровь, открывается Буря клинков."
	details = list(
		"Нужны 3 назначенные души и 3 человеческих трупа на руне станции; место обряда узнает станция, 30 секунд на помеху.",
		"Выжидание и финт больше не требуют свободной руки.",
		"Клинок орбиты целиком принимает один удар, бросок или снаряд; новый растёт раз в 6 секунд.",
		"Картечь - это отдельные дробины: один выстрел сдирает всю орбиту.",
		"Удар тёмным клинком по живому врагу лечит вам четверть урона, ответ после парирования +12 ушибов.",
		"Буря клинков: по клинку орбиты в каждого врага в 7 клетках, 20 ушибов и 20 выносливости, оружие выбито из руки.",
	)
	role = HERETIC_ROLE_ASCENSION
	gain_text = "Острие остановилось у самого сердца мира. Теперь вокруг меня кружит сталь, и каждый удар, летящий ко мне, встречает свой клинок."
	route = PATH_BLADE
	cost = 3
	sacs_needed = HERETIC_ASCENSION_SACRIFICES
	required_atoms = list(/mob/living/carbon/human, /mob/living/carbon/human, /mob/living/carbon/human)
	ascension_spells = list(/obj/effect/proc_holder/spell/self/heretic_blade/storm)
	var/datum/weakref/blade_knowledge_ref

/datum/eldritch_knowledge/final_eldritch/blade_final/on_body_gain(mob/living/user)
	. = ..()
	if(!finished || applied_body != user)
		return
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/blade = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	if(blade)
		blade.ascension_active = TRUE
		blade_knowledge_ref = WEAKREF(blade)
	user.AddComponent(/datum/component/heretic_blade_orbit)
	to_chat(user, span_notice("Вокруг вас кружат [HERETIC_BLADE_ORBIT_MAX] клинка: каждый принимает на себя один удар или выстрел. Кнопка «Буря клинков» бросает их в стрелков и бойцов на виду в [HERETIC_BLADE_STORM_RANGE] клетках и выбивает оружие из рук; брошенные отрастают раз в [HERETIC_BLADE_ORBIT_REGEN / (1 SECONDS)] секунд."))

/datum/eldritch_knowledge/final_eldritch/blade_final/on_body_lose(mob/living/user)
	var/mob/living/body = applied_body || user
	qdel(body?.GetComponent(/datum/component/heretic_blade_orbit))
	var/datum/eldritch_knowledge/base_blade/blade = blade_knowledge_ref?.resolve()
	if(blade)
		blade.ascension_active = FALSE
	blade_knowledge_ref = null
	return ..()

/datum/component/heretic_blade_orbit
	dupe_mode = COMPONENT_DUPE_UNIQUE
	var/list/obj/effect/heretic_orbit_blade/orbit_blades = list()
	var/regen_timer

/datum/component/heretic_blade_orbit/Initialize()
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE
	for(var/count in 1 to HERETIC_BLADE_ORBIT_MAX)
		add_blade()

/datum/component/heretic_blade_orbit/RegisterWithParent()
	RegisterSignal(parent, COMSIG_LIVING_RUN_BLOCK, PROC_REF(intercept))

/datum/component/heretic_blade_orbit/UnregisterFromParent()
	UnregisterSignal(parent, COMSIG_LIVING_RUN_BLOCK)

/datum/component/heretic_blade_orbit/Destroy()
	deltimer(regen_timer)
	regen_timer = null
	var/atom/movable/owner = parent
	var/turf/place = get_turf(owner)
	for(var/obj/effect/heretic_orbit_blade/blade as anything in orbit_blades)
		if(place)
			new /obj/effect/temp_visual/heretic_blade_fade(place, blade.orbit_angle())
		owner.vis_contents -= blade
	QDEL_LIST(orbit_blades)
	return ..()

/datum/component/heretic_blade_orbit/proc/add_blade(grown = FALSE)
	var/list/taken = list()
	for(var/obj/effect/heretic_orbit_blade/blade as anything in orbit_blades)
		taken += blade.slot
	var/slot = 0
	while(slot in taken)
		slot++
	var/obj/effect/heretic_orbit_blade/blade = new(null, slot, grown)
	orbit_blades += blade
	var/atom/movable/owner = parent
	owner.add_vis_on_floor(blade)

/datum/component/heretic_blade_orbit/proc/remove_blades(list/blades)
	var/atom/movable/owner = parent
	for(var/obj/effect/heretic_orbit_blade/blade as anything in blades)
		orbit_blades -= blade
		owner.vis_contents -= blade
		qdel(blade)
	start_regeneration()

/// Удар принимает клинок, ближайший на круге к стороне удара: он вспыхивает, а осколки летят туда же.
/datum/component/heretic_blade_orbit/proc/shatter_blade(attack_angle)
	var/obj/effect/heretic_orbit_blade/nearest
	var/nearest_gap = INFINITY
	for(var/obj/effect/heretic_orbit_blade/blade as anything in orbit_blades)
		var/gap = abs(MODULUS(blade.orbit_angle() - attack_angle + 180, 360) - 180)
		if(gap < nearest_gap)
			nearest = blade
			nearest_gap = gap
	if(!nearest)
		return
	var/atom/movable/owner = parent
	heretic_blade_shatter_fx(get_turf(owner), nearest.orbit_angle(), attack_angle)
	orbit_blades -= nearest
	owner.vis_contents -= nearest
	qdel(nearest)
	start_regeneration()

/datum/component/heretic_blade_orbit/proc/start_regeneration()
	if(!regen_timer && length(orbit_blades) < HERETIC_BLADE_ORBIT_MAX)
		regen_timer = addtimer(CALLBACK(src, PROC_REF(regenerate)), HERETIC_BLADE_ORBIT_REGEN, TIMER_STOPPABLE)

/datum/component/heretic_blade_orbit/proc/regenerate()
	regen_timer = null
	if(length(orbit_blades) >= HERETIC_BLADE_ORBIT_MAX)
		return
	add_blade(TRUE)
	heretic_vfx_burst(parent, /particles/heretic_ascension/blade/regrow)
	playsound(parent, 'modular_bluemoon/sound/heretic/blade_regrow.ogg', HERETIC_BLADE_REGROW_VOLUME, TRUE)
	start_regeneration()

/// Сторона, с которой пришёл удар: от нападающего, от места броска или против полёта снаряда.
/datum/component/heretic_blade_orbit/proc/attack_angle(mob/living/source, atom/object, mob/aggressor)
	var/turf/source_turf = get_turf(source)
	for(var/atom/origin as anything in list(aggressor, object))
		var/turf/origin_turf = get_turf(origin)
		if(origin_turf && origin_turf != source_turf)
			return Get_Angle(source_turf, origin_turf)
	if(istype(object, /obj/item/projectile))
		var/obj/item/projectile/projectile = object
		return MODULUS(projectile.Angle + 180, 360)
	return rand(0, 359)

/datum/component/heretic_blade_orbit/proc/intercept(mob/living/source, real_attack, atom/object, damage, attack_text, attack_type, armour_penetration, mob/living/attacker, def_zone, list/return_list, attack_direction)
	SIGNAL_HANDLER
	if(!length(orbit_blades) || source.stat == DEAD || return_list?[HERETIC_BLOCK_ABSORBED] || !heretic_blade_blockable(real_attack, damage, attack_type, return_list))
		return BLOCK_NONE
	var/mob/aggressor = heretic_blade_aggressor(object, attacker)
	if(ismob(aggressor) && (aggressor == source || heretic_mansus_ally(source, aggressor)))
		return BLOCK_NONE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(source)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	if(!QDELETED(knowledge?.active_parry) && knowledge.active_parry.would_parry(source, attack_type, aggressor))
		return BLOCK_NONE
	var/datum/eldritch_knowledge/blade_riposte/reflex = heretic?.get_knowledge(/datum/eldritch_knowledge/blade_riposte)
	if(reflex?.reflex_would_take(source, object, attack_type, aggressor))
		return BLOCK_NONE
	shatter_blade(attack_angle(source, object, aggressor))
	playsound(source, 'modular_bluemoon/sound/heretic/parry.ogg', 50, TRUE)
	source.visible_message(span_warning("Кружащий клинок принимает на себя [attack_text] и разлетается осколками!"), span_notice("Клинок орбиты отбил [attack_text]. Осталось клинков: [length(orbit_blades)]."))
	return_list?[HERETIC_BLOCK_ABSORBED] = TRUE
	return BLOCK_SUCCESS

/obj/effect/proc_holder/spell/self/heretic_blade
	clothes_req = FALSE
	charge_max = 10 SECONDS
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "mansus_grasp"
	action_background_icon_state = "bg_ecult"
	var/required_knowledge = /datum/eldritch_knowledge/base_blade
	var/requires_blade = TRUE
	var/resource_cost = 0

/obj/effect/proc_holder/spell/self/heretic_blade/can_cast(mob/user, skipcharge, silent)
	if(!..() || !heretic_require_knowledge(user, silent, required_knowledge) || !heretic_require_knowledge(user, silent, /datum/eldritch_knowledge/base_blade, resource_cost))
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	return heretic_check(user, !requires_blade || knowledge.held_blade(user), silent, "Возьмите собственный тёмный клинок в руку.")

/obj/effect/proc_holder/spell/self/heretic_blade/parry
	name = "Выжидание"
	desc = "За 2 секунды отбейте три удара или выстрела своим клинком; улучшенное Выжидание длится 3 секунды и даёт четыре блока. Каждый выстрел тратит блок, а пули и лазеры спереди в секторе 90 градусов отлетают в сторону. Вторая рука должна быть свободна или держать хватку Мансуса, после вознесения это не нужно. Парирование даёт бесплатный ответный удар. Без клинка в руке кнопка зовёт ваш клинок с пола не дальше 7 клеток, раз в 10 секунд. С Гардой в крепкой хватке кнопка за 1 Темп вырывает вас и открывает ответный удар по держащему."
	summary = "На 2 секунды: 3 блока, бесплатный ответ, пули вбок; без клинка в руке зовёт его с пола."
	charge_max = 8 SECONDS
	action_icon_state = "furious_steel"
	requires_blade = FALSE
	usable_while_grabbed = TRUE

/obj/effect/proc_holder/spell/self/heretic_blade/parry/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	if(knowledge?.held_only_by_grab(user))
		if(!knowledge.guard_escape(user))
			heretic_revert_cast(user, knowledge.guard_escape_reason(user))
		return
	if(knowledge && !knowledge.held_blade(user))
		if(knowledge.recall_blade(user))
			revert_cast(user)
		else
			heretic_revert_cast(user, knowledge.recall_failure)
		return
	if(!knowledge?.begin_parry(user))
		heretic_revert_cast(user)

/obj/effect/proc_holder/spell/self/heretic_blade/parry/can_cast(mob/user, skipcharge, silent)
	if(!..())
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_blade)
	if(knowledge.held_only_by_grab(user))
		var/escape_reason = knowledge.guard_escape_reason(user)
		return heretic_check(user, !escape_reason, silent, escape_reason)
	if(!knowledge.held_blade(user))
		var/reason = knowledge.recall_block_reason(user)
		return heretic_check(user, !reason, silent, reason)
	return heretic_check(user, QDELETED(knowledge.active_parry), silent, "Выжидание уже включено.") && heretic_check(user, knowledge.offhand_free(user), silent, "Выжидание не включено: освободите вторую руку.")

/obj/effect/proc_holder/spell/self/heretic_blade/dance
	name = "Танец граней"
	desc = "Потратьте 1 Темп: десять секунд ускоренного движения. Пока длится танец, каждое попадание тёмным клинком даёт Темп без обычной паузы в 4 секунды, а ответные удары ещё и лечат 5 ушибов и дают ещё 1 Темп. Потеря клинка прерывает танец."
	summary = "За 1 Темп 10 секунд быстрее, каждый удар клинком даёт Темп, ответ лечит 5 ушибов."
	required_knowledge = /datum/eldritch_knowledge/spell/blade_dance
	charge_max = 30 SECONDS
	action_icon_state = "cursed_steel"
	resource_cost = 1

/obj/effect/proc_holder/spell/self/heretic_blade/dance/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	if(!knowledge?.held_blade(user) || !heretic.get_knowledge(required_knowledge) || !knowledge.spend_combat_resource(resource_cost))
		heretic_revert_cast(user)
		return
	user.apply_status_effect(/datum/status_effect/heretic_blade_dance)

/datum/status_effect/heretic_blade_dance
	id = "heretic_blade_dance"
	duration = 10 SECONDS
	tick_interval = 0.5 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/heretic_blade_dance
	status_type = STATUS_EFFECT_REPLACE
	on_remove_on_mob_delete = TRUE

/datum/status_effect/heretic_blade_dance/on_apply()
	. = ..()
	if(!.)
		return FALSE
	owner.add_movespeed_modifier(/datum/movespeed_modifier/heretic_blade_dance)
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(leave_afterimage))
	heretic_blade_dance_start_fx(owner)
	return TRUE

/datum/status_effect/heretic_blade_dance/on_remove()
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/heretic_blade_dance)
	UnregisterSignal(owner, COMSIG_MOVABLE_MOVED)
	return ..()

/datum/status_effect/heretic_blade_dance/proc/leave_afterimage(atom/movable/source, atom/old_loc, movement_dir, forced)
	SIGNAL_HANDLER
	if(forced || !isturf(old_loc) || !isturf(source.loc))
		return
	heretic_blade_dance_step_fx(source, old_loc, movement_dir)

/datum/status_effect/heretic_blade_dance/tick()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(owner)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	if(!knowledge?.held_blade(owner))
		qdel(src)

/datum/movespeed_modifier/heretic_blade_dance
	multiplicative_slowdown = -0.4

/atom/movable/screen/alert/status_effect/heretic_blade_dance
	name = "Танец граней"
	desc = "10 секунд вы двигаетесь быстрее, каждое попадание клинком даёт Темп, а ответные удары лечат 5 ушибов. Выпустите клинок из рук - и танец оборвётся."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "blade_dance"

/obj/effect/proc_holder/spell/self/heretic_blade/storm
	name = "Буря клинков"
	desc = "Бросьте кружащие вокруг вас клинки в ближайших видимых врагов в семи клетках, по клинку на врага, до четырёх целей: каждый получает 20 ушибов и 20 урона выносливости, а оружие вылетает у него из руки. Окна, решётки и стены перехватывают клинки. Брошенные клинки отрастают по одному раз в 6 секунд. Перезарядка 30 секунд."
	summary = "Клинки орбиты летят во врагов в 7 клетках: 20 ушибов, 20 выносливости, оружие из рук."
	required_knowledge = /datum/eldritch_knowledge/final_eldritch/blade_final
	requires_blade = FALSE
	charge_max = HERETIC_BLADE_STORM_COOLDOWN
	action_icon_state = "blade_master"

/obj/effect/proc_holder/spell/self/heretic_blade/storm/can_cast(mob/user, skipcharge, silent)
	if(!..())
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_blade)
	var/datum/component/heretic_blade_orbit/orbit = user.GetComponent(/datum/component/heretic_blade_orbit)
	return heretic_check(user, knowledge.ascension_active, silent, "Сначала завершите вознесение.") && heretic_check(user, length(orbit?.orbit_blades), silent, "Вокруг вас не кружит ни одного клинка.")

/obj/effect/proc_holder/spell/self/heretic_blade/storm/proc/line_clear(atom/start, atom/end)
	var/turf/previous
	for(var/turf/tile as anything in get_line(get_turf(start), get_turf(end)))
		if(!heretic_line_tile_open(tile))
			return FALSE
		if(previous && previous.x != tile.x && previous.y != tile.y)
			if(!heretic_line_tile_open(locate(previous.x, tile.y, tile.z)) || !heretic_line_tile_open(locate(tile.x, previous.y, tile.z)))
				return FALSE
		previous = tile
	return TRUE

/obj/effect/proc_holder/spell/self/heretic_blade/storm/proc/storm_targets(mob/living/user, limit)
	var/list/candidates = list()
	for(var/mob/living/candidate in view(HERETIC_BLADE_STORM_RANGE, user))
		candidates += candidate
	var/list/chosen = list()
	for(var/distance in 1 to HERETIC_BLADE_STORM_RANGE)
		for(var/mob/living/candidate as anything in candidates)
			if(length(chosen) >= limit)
				return chosen
			if(get_dist(user, candidate) == distance && line_clear(user, candidate) && heretic_can_affect(user, candidate))
				chosen += candidate
	return chosen

/obj/effect/proc_holder/spell/self/heretic_blade/storm/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	var/datum/component/heretic_blade_orbit/orbit = user.GetComponent(/datum/component/heretic_blade_orbit)
	if(!knowledge?.ascension_active || !length(orbit?.orbit_blades))
		heretic_revert_cast(user)
		return
	if(!isturf(user.loc))
		heretic_revert_cast(user, "Сначала выйдите наружу: из укрытия или меха клинкам не вылететь.")
		return
	var/list/victims = storm_targets(user, min(length(orbit.orbit_blades), HERETIC_BLADE_STORM_TARGETS))
	if(!length(victims))
		heretic_revert_cast(user, "Рядом нет видимых врагов на открытой линии, клинкам некуда лететь.")
		return
	GLOB.heretic_sky.event(heretic?.get_knowledge(/datum/eldritch_knowledge/final_eldritch/blade_final))
	var/turf/origin = get_turf(user)
	var/list/launched = orbit.orbit_blades.Copy(1, length(victims) + 1)
	for(var/index in 1 to length(victims))
		var/mob/living/victim = victims[index]
		var/obj/effect/heretic_orbit_blade/blade = launched[index]
		heretic_blade_storm_fx(origin, victim, blade.orbit_angle(), index % 2 ? 1 : -1, index == 1)
		victim.apply_damage(HERETIC_BLADE_STORM_BRUTE, BRUTE, BODY_ZONE_CHEST)
		victim.adjustStaminaLoss(HERETIC_BLADE_STORM_STAMINA)
		knowledge.disarm(user, victim)
		log_combat(user, victim, "поражает Бурей клинков")
	orbit.remove_blades(launched)
	heretic_blade_storm_cast_fx(user)
	playsound(user, 'modular_bluemoon/sound/heretic/blade_storm.ogg', HERETIC_BLADE_GONG_VOLUME, TRUE)
	user.visible_message(span_danger("Клинки, кружившие вокруг [user], разом срываются к врагам!"))

/obj/effect/proc_holder/spell/pointed/heretic_lunge
	name = "Выпад"
	desc = "За 1 Темп сблизьтесь с противником до пяти клеток по свободному пути: 20 ушибов, 20 урона выносливости и падение на 1,5 секунды. По только что парированному противнику выпад сразу проводит и ответный удар. Требуется собственный тёмный клинок в руке. Перезарядка 10 секунд. С Остриём перезарядка 6 секунд, а к стрелку, чью пулю отбил клинок, выпад 4 секунды бесплатен и достаёт на 7 клеток."
	summary = "Рывок к врагу до 5 клеток за 1 Темп: 20 ушибов, 20 выносливости, падение на 1,5 секунды."
	clothes_req = FALSE
	charge_max = HERETIC_BLADE_LUNGE_COOLDOWN
	range = HERETIC_BLADE_LUNGE_RANGE
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "blade_lunge"
	action_background_icon_state = "bg_ecult"

/obj/effect/proc_holder/spell/pointed/heretic_lunge/can_target(atom/target, mob/user, silent)
	if(!heretic_check(user, isliving(target), silent, "Укажите самого противника: предметы и пол не подходят для выпада."))
		return FALSE
	var/mob/living/victim = target
	if(!heretic_check(user, victim.stat != DEAD, silent, "Выпад нельзя направить на мёртвую цель."))
		return FALSE
	if(!heretic_check(user, victim != user && !heretic_mansus_ally(user, victim), silent, "Выпад нельзя направить на себя или другого служителя Мансуса.", target = victim))
		return FALSE
	return heretic_check(user, heretic_can_affect(user, victim, chargecost = 0), silent, "Цель защищена от магии. Выпад её не достанет.", target = victim)

/obj/effect/proc_holder/spell/pointed/heretic_lunge/can_cast(mob/user, skipcharge, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	charge_max = knowledge ? knowledge.lunge_cooldown(user) : HERETIC_BLADE_LUNGE_COOLDOWN
	var/tempo_cost = knowledge?.point_marked(user, knowledge.point_target?.resolve()) ? 0 : 1
	if(!..() || !heretic_require_knowledge(user, silent, /datum/eldritch_knowledge/spell/blade_lunge) || !heretic_require_knowledge(user, silent, /datum/eldritch_knowledge/base_blade, tempo_cost))
		return FALSE
	return heretic_check(user, knowledge.held_blade(user), silent, "Возьмите собственный тёмный клинок в руку.")

/// Мишень Острия видна выпаду дальше обычного.
/obj/effect/proc_holder/spell/pointed/heretic_lunge/intercept_check(mob/user, atom/target, silent = FALSE)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	range = knowledge?.point_marked(user, target) ? HERETIC_BLADE_POINT_LUNGE_RANGE : HERETIC_BLADE_LUNGE_RANGE
	. = ..()
	range = HERETIC_BLADE_LUNGE_RANGE

/obj/effect/proc_holder/spell/pointed/heretic_lunge/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	var/mob/living/victim = length(targets) ? targets[1] : null
	var/free = isliving(victim) && knowledge?.point_marked(user, victim)
	var/reach = free ? HERETIC_BLADE_POINT_LUNGE_RANGE : HERETIC_BLADE_LUNGE_RANGE
	var/failure_reason
	if(!knowledge?.held_blade(user))
		failure_reason = "Возьмите собственный тёмный клинок в руку."
	else if(!heretic.get_knowledge(/datum/eldritch_knowledge/spell/blade_lunge))
		failure_reason = "Сначала изучите Выпад."
	else if(!isliving(victim))
		failure_reason = "Цель исчезла. Выберите самого противника."
	else if(!(victim in view(reach, user)))
		failure_reason = "Цель вышла из поля зрения или дальше [reach] клеток."
	else if(!free && knowledge.combat_resource < 1)
		failure_reason = "Для выпада нужен 1 Темп."
	if(failure_reason)
		user.log_message("Выпад отменён: [failure_reason] Клинок [!!knowledge?.held_blade(user)], знание [!!heretic?.get_knowledge(/datum/eldritch_knowledge/spell/blade_lunge)], цель [key_name(victim)], в поле зрения [victim in view(reach, user)], Темп [knowledge?.combat_resource].", LOG_ATTACK)
		heretic_revert_cast(user, failure_reason)
		return
	var/turf/start = get_turf(user)
	var/turf/route_step = start
	for(var/steps in 1 to reach)
		if(get_dist(route_step, victim) <= 1)
			break
		route_step = get_step_towards(route_step, victim)
		if(is_blocked_turf(route_step, TRUE))
			user.log_message("Выпад к [key_name(victim)] отменён: преграда [AREACOORD(route_step)], старт [AREACOORD(start)], Темп [knowledge.combat_resource] сохранён.", LOG_ATTACK)
			heretic_revert_cast(user, "Прямая линия для выпада перекрыта. Темп и перезарядка сохранены.")
			return
	if(!heretic_can_affect(user, victim))
		failure_reason = "Цель мертва или защищена от магии. Темп и перезарядка сохранены."
	else if(!free && !knowledge.spend_combat_resource())
		failure_reason = "Для выпада нужен 1 Темп. Перезарядка сохранена."
	if(failure_reason)
		user.log_message("Выпад к [key_name(victim)] отменён: [failure_reason] Темп [knowledge.combat_resource].", LOG_ATTACK)
		heretic_revert_cast(user, failure_reason)
		return
	if(free)
		knowledge.point_target = null
	for(var/steps in 1 to reach)
		if(user.Adjacent(victim))
			break
		new /obj/effect/temp_visual/heretic_afterimage(get_turf(user), user, "#a99aca")
		if(!step_towards(user, victim))
			break
	if(!user.Adjacent(victim))
		if(user.loc == start)
			if(free)
				knowledge.point_target = WEAKREF(victim)
			else
				knowledge.gain_combat_resource()
			heretic_revert_cast(user, "Сближение не удалось. Темп и перезарядка сохранены.")
		else
			heretic_check(user, FALSE, FALSE, "Вы не достали цель. Темп потрачен на сближение.")
		user.log_message("Выпад не достал [key_name(victim)] [AREACOORD(victim)]: старт [AREACOORD(start)], финиш [AREACOORD(user)], Темп [knowledge.combat_resource], возврат [user.loc == start].", LOG_ATTACK)
		return
	COOLDOWN_START(knowledge, idle_tempo, HERETIC_BLADE_IDLE_TEMPO_DELAY)
	var/damage_before = victim.getBruteLoss()
	victim.adjustBruteLoss(20)
	victim.adjustStaminaLoss(20)
	victim.Knockdown(HERETIC_BLADE_LUNGE_KNOCKDOWN)
	knowledge.try_riposte(victim, user)
	log_combat(user, victim, "поражает выпадом", addition = "старт [AREACOORD(start)]; ушибы: [round(victim.getBruteLoss() - damage_before, 0.1)]; Темп: [knowledge.combat_resource]")
	new /obj/effect/temp_visual/dir_setting/heretic_slash(get_turf(user), get_dir(user, victim))
	playsound(victim, 'modular_bluemoon/sound/heretic/blade_lunge.ogg', HERETIC_BLADE_EVENT_VOLUME, TRUE)
	knowledge.hint_throat(user, victim)

/obj/effect/proc_holder/spell/pointed/heretic_feint
	name = "Финт"
	desc = "За 1 Темп раскройте видимого противника до трёх клеток. Через 0,6 секунды следующее попадание клинком или выпадом в течение трёх секунд нанесёт ещё 10 ушибов. Нужны свой клинок и свободная вторая рука. Стены, Выжидание и уже открытый ответ мешают финту; усиления парирования на него не действуют."
	summary = "За 1 Темп раскрывает врага в 3 клетках: следующее попадание нанесёт ещё 10 ушибов."
	clothes_req = FALSE
	range = HERETIC_BLADE_FEINT_RANGE
	charge_max = HERETIC_BLADE_FEINT_COOLDOWN
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "blade_feint"
	action_background_icon_state = "bg_ecult"
	active_msg = "Выберите противника для финта."
	deactive_msg = "Вы опускаете остриё."

/obj/effect/proc_holder/spell/pointed/heretic_feint/can_cast(mob/user, skipcharge, silent)
	if(!..() || !heretic_require_knowledge(user, silent, /datum/eldritch_knowledge/blade_guard) || !heretic_require_knowledge(user, silent, /datum/eldritch_knowledge/base_blade, 1))
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	if(!heretic_check(user, knowledge.held_blade(user), silent, "Возьмите собственный тёмный клинок в руку.") || !heretic_check(user, knowledge.offhand_free(user), silent, "Освободите вторую руку для финта."))
		return FALSE
	if(!heretic_check(user, QDELETED(knowledge.active_parry), silent, "Сначала завершите Выжидание.") || !heretic_check(user, world.time >= knowledge.riposte_until, silent, "Сначала проведите доступный ответный удар или дождитесь конца его окна."))
		return FALSE
	return heretic_check(user, COOLDOWN_FINISHED(knowledge, feint_cooldown), silent, "Финт ещё восстанавливается.")

/obj/effect/proc_holder/spell/pointed/heretic_feint/can_target(atom/target, mob/user, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	return heretic_check(user, isliving(target) && knowledge?.valid_feint_target(user, target), silent, "Нужен доступный для удара противник рядом с вами, без защиты от магии.", target = target)

/obj/effect/proc_holder/spell/pointed/heretic_feint/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	if(!length(targets) || !isliving(targets[1]) || !knowledge?.feint(user, targets[1]))
		heretic_revert_cast(user)

/obj/effect/proc_holder/spell/pointed/heretic_last_thrust
	name = "Последний выпад"
	desc = "За 2 Темпа укажите врага не дальше 4 клеток. Полсекунды по полу прорастает линия рывка, затем вы проноситесь по ней на 5 клеток и встаёте у врагов за спиной. Первые двое на линии получают 25 ушибов, 20 урона выносливости и падают на 1 секунду, третий враг останавливает рывок. Сошедший с линии уходит от удара, а Темп сгорает. Стены, столы, закрытые двери и окна обрывают рывок; защищённых от магии клинок минует. Рывок отнимает у вас 25 выносливости. Перезарядка 30 секунд."
	summary = "За 2 Темпа после замаха рывок на 5 клеток сквозь двух врагов: 25 ушибов и падение каждому."
	clothes_req = FALSE
	range = HERETIC_BLADE_THRUST_RANGE
	charge_max = HERETIC_BLADE_THRUST_COOLDOWN
	action_icon = 'modular_bluemoon/icons/obj/heretic_blade_fx.dmi'
	action_icon_state = "last_thrust"
	action_background_icon_state = "bg_ecult"
	aim_assist_radius = 1
	active_msg = "Выберите врага: выпад пройдёт по прямой сквозь него."
	deactive_msg = "Вы опускаете остриё."

/obj/effect/proc_holder/spell/pointed/heretic_last_thrust/can_cast(mob/user, skipcharge, silent)
	if(!..() || !heretic_require_knowledge(user, silent, /datum/eldritch_knowledge/spell/blade_last_thrust) || !heretic_require_knowledge(user, silent, /datum/eldritch_knowledge/base_blade, HERETIC_BLADE_THRUST_COST))
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	return heretic_check(user, knowledge.held_blade(user), silent, "Возьмите собственный тёмный клинок в руку.") && heretic_check(user, !knowledge.thrust_timer, silent, "Вы уже замахнулись для выпада.")

/obj/effect/proc_holder/spell/pointed/heretic_last_thrust/can_target(atom/target, mob/user, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	var/reason = knowledge ? knowledge.thrust_block_reason(user, target) : "Способность недоступна вашему пути или текущему телу."
	return heretic_check(user, !reason, silent, reason, target = isliving(target) ? target : null)

/obj/effect/proc_holder/spell/pointed/heretic_last_thrust/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	if(!length(targets) || !knowledge?.begin_thrust(user, targets[1]))
		heretic_revert_cast(user, knowledge?.thrust_failure)

/datum/eldritch_knowledge/base_blade/proc/challenge_key(mob/living/target)
	var/datum/person = target.mind || target
	return REF(person)

/datum/eldritch_knowledge/base_blade/proc/challenge_busy_reason()
	if(active_duel)
		return "Дуэль уже идёт."
	if(challenged_ref?.resolve())
		return "Вы уже ждёте ответа на вызов."
	if(!COOLDOWN_FINISHED(src, challenge_lockout))
		return "После проигранной дуэли вызов закрыт ещё на [heretic_capture_seconds_left(challenge_lockout)] с."
	return null

/datum/eldritch_knowledge/base_blade/proc/challenge_block_reason(mob/living/user, atom/target)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!isliving(user) || heretic?.get_knowledge(type) != src || heretic.role_removed)
		return "Способность недоступна вашему пути или текущему телу."
	var/reason = heretic_containment_reason(user) || challenge_busy_reason()
	if(reason)
		return reason
	if(heretic_incapacitated(user) || !isturf(user.loc))
		return "Сейчас вы не можете бросить вызов."
	if(!ishuman(target) || target == user)
		return "Вызов бросают человеку."
	var/mob/living/carbon/human/rival = target
	if(!rival.mind)
		return "В этом теле нет того, кто примет вызов."
	if(heretic_mansus_ally(user, rival))
		return "Мансус не стравливает своих."
	if(rival.stat != CONSCIOUS)
		return "Вызов принимают только в сознании."
	if(!isturf(rival.loc) || rival.z != user.z || get_dist(user, rival) > HERETIC_BLADE_CHALLENGE_RANGE)
		return "Цель должна стоять не дальше [HERETIC_BLADE_CHALLENGE_RANGE] клеток."
	if(heretic_blade_hurt_recently(user))
		return "Вы ещё в бою: вызов возможен после [HERETIC_BLADE_CHALLENGE_CALM / (1 SECONDS)] секунд без урона."
	if(heretic_blade_hurt_recently(rival))
		return "[rival] ещё в бою: вызов возможен, когда [HERETIC_BLADE_CHALLENGE_CALM / (1 SECONDS)] секунд его никто не ранит."
	if(!heretic_can_affect(user, rival, chargecost = 0))
		return "Цель защищена от магии: клятва её не свяжет."
	var/repeat_at = challenge_repeat[challenge_key(rival)]
	if(repeat_at > world.time)
		return "[rival] уже отвечал на вызов: повторный - через [heretic_capture_seconds_left(repeat_at)] с."
	return heretic.deed_wait_reason("challenge:[challenge_key(rival)]") || heretic.pocket_pull_reason(user, rival, get_turf(rival), hunt_only = FALSE)

/// Запрос уходит игроку асинхронно, а без игрока в теле вызов сразу считается отказом.
/datum/eldritch_knowledge/base_blade/proc/challenge(mob/living/user, mob/living/target)
	challenge_failure = challenge_block_reason(user, target)
	if(challenge_failure)
		return FALSE
	open_challenge(user, target)
	if(!target.client)
		decline_duel(target, "в теле нет игрока", counts = FALSE)
	else
		INVOKE_ASYNC(src, PROC_REF(ask_duel), user, target, challenge_serial)
	return TRUE

/datum/eldritch_knowledge/base_blade/proc/open_challenge(mob/living/user, mob/living/target)
	challenge_serial++
	challenger_ref = WEAKREF(user)
	challenged_ref = WEAKREF(target)
	deltimer(challenge_timer)
	challenge_timer = addtimer(CALLBACK(src, PROC_REF(challenge_expired), challenge_serial), HERETIC_BLADE_CHALLENGE_TIMEOUT, TIMER_STOPPABLE)
	user.visible_message(span_warning("[user] вскидывает тёмный клинок в салюте и бросает [target] вызов на дуэль!"), span_notice("Вы бросаете вызов [target]. Ответ ждёт [HERETIC_BLADE_CHALLENGE_TIMEOUT / (1 SECONDS)] секунд."))
	log_game("[key_name(user)] бросает вызов на дуэль [key_name(target)] в [AREACOORD(user)].")
	challenge_mark?.fade_out()
	challenge_mark = heretic_blade_challenge_fx(user, target)
	notify_resource_changed()

/datum/eldritch_knowledge/base_blade/proc/close_challenge()
	deltimer(challenge_timer)
	challenge_timer = null
	challenger_ref = null
	challenged_ref = null
	challenge_mark?.fade_out()
	challenge_mark = null
	notify_resource_changed()

/datum/eldritch_knowledge/base_blade/proc/clear_challenge()
	close_challenge()
	active_duel?.finish(HERETIC_BLADE_DUEL_DRAW, "дуэлянт-еретик покинул тело")
	active_duel = null

/datum/eldritch_knowledge/base_blade/proc/ask_duel(mob/living/user, mob/living/target, serial)
	var/answer = tgui_alert(target, "[user.name] бросает вам вызов на дуэль. Примете - вас обоих уведёт на арену в изнанке, тесную комнату без свидетелей, на [HERETIC_BLADE_DUEL_DURATION / (1 SECONDS)] секунд: выбитый из сил, оглушённый или сдавшийся проиграл, толчок в стену дуэль не решает. Вызвавший дерётся клинком и его приёмами: Хватка или чужое заклинание - его поражение, и тогда [HERETIC_BLADE_BRAND_DURATION / (1 MINUTES)] минут на его шее будет виден свежий порез. Проигравшего вас клятва удержит на месте [HERETIC_BLADE_OATH_HOLD / (1 SECONDS)] секунд, и вызвавший сможет забрать вас в жертву. Если откажетесь или промолчите, стоя не дальше [HERETIC_BLADE_CHALLENGE_RANGE] клеток от него, вас запомнят трусом, а невидимый клинок собьёт вас с ног на [HERETIC_BLADE_REFUSAL_KNOCKDOWN / (1 SECONDS)] секунды.", "Вызов на дуэль", list(HERETIC_BLADE_CHALLENGE_ACCEPT, HERETIC_BLADE_CHALLENGE_DECLINE), HERETIC_BLADE_CHALLENGE_TIMEOUT)
	if(QDELETED(src) || serial != challenge_serial || challenged_ref?.resolve() != target)
		return
	if(answer == HERETIC_BLADE_CHALLENGE_ACCEPT)
		accept_duel(target)
	else
		decline_duel(target, answer ? "отказ" : "молчание")

/datum/eldritch_knowledge/base_blade/proc/challenge_expired(serial)
	if(serial != challenge_serial)
		return
	challenge_timer = null
	var/mob/living/target = challenged_ref?.resolve()
	if(target)
		decline_duel(target, "молчание")
	else
		close_challenge()

/datum/eldritch_knowledge/base_blade/proc/remember_challenge(mob/living/target)
	for(var/key in challenge_repeat.Copy())
		if(challenge_repeat[key] <= world.time)
			challenge_repeat -= key
	challenge_repeat[challenge_key(target)] = world.time + HERETIC_BLADE_CHALLENGE_REPEAT

/datum/eldritch_knowledge/base_blade/proc/accept_duel(mob/living/target)
	var/mob/living/user = challenger_ref?.resolve()
	if(!user || !target || challenged_ref?.resolve() != target)
		return FALSE
	close_challenge()
	var/turf/accepted_at = get_turf(target)
	log_game("[key_name(target)] принимает вызов на дуэль от [key_name(user)] в [AREACOORD(target)].")
	var/datum/heretic_blade_duel/duel = new(src, user, target)
	active_duel = duel
	var/reason = duel.start()
	if(reason)
		if(active_duel == duel)
			active_duel = null
		qdel(duel)
		to_chat(user, span_warning("Дуэль с [target] не началась: [reason]"))
		to_chat(target, span_warning("Дуэль не началась: [reason]"))
		log_game("Дуэль [key_name(user)] и [key_name(target)] не началась: [reason]")
		return FALSE
	remember_challenge(target)
	count_challenge(user, target, TRUE, accepted_at)
	notify_resource_changed()
	return TRUE

/datum/eldritch_knowledge/base_blade/proc/decline_duel(mob/living/target, reason, counts = TRUE)
	var/mob/living/user = challenger_ref?.resolve()
	if(!target || challenged_ref?.resolve() != target)
		return FALSE
	close_challenge()
	remember_challenge(target)
	log_game("[key_name(target)] не принимает вызов на дуэль от [key_name(user)]: [reason].")
	if(!user)
		return TRUE
	var/outcome = ""
	if(counts && refusal_in_reach(user, target))
		var/knocked = punish_refusal(user, target)
		var/counted = count_challenge(user, target, FALSE)
		outcome = " [knocked ? "Клинок сбил труса с ног на [HERETIC_BLADE_REFUSAL_KNOCKDOWN / (1 SECONDS)] секунды" : "Клинок лишь свистнул у его уха: игрок ушёл из тела"], [counted ? "вызов засчитан в дело" : "но дело сейчас шага не приняло"]."
	else if(counts)
		outcome = " Он был дальше [HERETIC_BLADE_CHALLENGE_RANGE] клеток или под защитой: ни падения, ни шага дела."
	to_chat(user, span_warning("[target] не принимает вызов: [reason].[outcome] Снова вызвать - через [HERETIC_BLADE_CHALLENGE_REPEAT / (1 MINUTES)] минут."))
	return TRUE

/datum/eldritch_knowledge/base_blade/proc/refusal_in_reach(mob/living/user, mob/living/target)
	return !QDELETED(target) && target.stat == CONSCIOUS && isturf(target.loc) && target.z == user.z && get_dist(user, target) <= HERETIC_BLADE_CHALLENGE_RANGE && heretic_can_affect(user, target, chargecost = 0)

/// Отказ или молчание рядом с вызвавшим не бесплатны: игрока в теле невидимый клинок сбивает с ног, пустому телу свистит у уха.
/datum/eldritch_knowledge/base_blade/proc/punish_refusal(mob/living/user, mob/living/target)
	heretic_blade_refusal_fx(target)
	if(!GET_CLIENT(target))
		target.visible_message(span_warning("Невидимый клинок со свистом рассекает воздух у самого уха [target]."), span_warning("Вы не приняли вызов, и у самого уха свистит невидимый клинок: вас запомнили трусом."))
		log_combat(user, target, "записывает в трусы за отказ от дуэли, без падения: в теле нет игрока")
		return FALSE
	target.Stun(HERETIC_BLADE_REFUSAL_STUN)
	target.Knockdown(HERETIC_BLADE_REFUSAL_KNOCKDOWN)
	target.visible_message(span_danger("Невидимый клинок бьёт [target] плашмя, и [target] валится с ног!"), span_userdanger("Вы не приняли вызов, и невидимый клинок сбивает вас с ног!"))
	log_combat(user, target, "сбивает с ног за отказ от дуэли")
	return TRUE

/// Шаг дела ложится на станции, где бросили или приняли вызов, а не в изнанке. Возвращает, принял ли дело сам вызов.
/datum/eldritch_knowledge/base_blade/proc/count_challenge(mob/living/user, mob/living/target, accepted, atom/trace_at = target)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!heretic)
		return FALSE
	var/key = challenge_key(target)
	var/counted = heretic.advance_deed("challenge:[key]", trace_at, silent = TRUE)
	if(accepted)
		heretic.advance_deed("duel:[key]", trace_at, silent = TRUE, chained = counted)
	return counted

/datum/eldritch_knowledge/base_blade/proc/finish_duel(datum/heretic_blade_duel/duel, outcome, reason)
	if(active_duel == duel)
		active_duel = null
	var/mob/living/user = duel.champion
	var/mob/living/rival = duel.rival
	var/datum/heretic_pocket/arena = duel.open_arena()
	log_game("Дуэль [key_name(user)] и [key_name(rival)] окончена ([outcome]): [reason].")
	switch(outcome)
		if(HERETIC_BLADE_DUEL_WON)
			if(user)
				to_chat(user, span_notice("Дуэль выиграна: [reason]."))
			var/bound = bind_oath(user, rival)
			var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
			var/hunted = rival?.mind && rival.mind == heretic?.hunt_target
			if(arena?.contains(rival) && (bound || hunted))
				arena.restart_timer(HERETIC_POCKET_DURATION)
				to_chat(user, span_notice("[hunted ? "Соперник - ваша цель охоты: проведите обряд сердцем здесь" : "Проигравший сам принял вызов: коснитесь его живым сердцем, и оно сразу примет его целью охоты, а обряд пройдёт здесь же"], пока держит клятва. Изнанка продержится ещё [HERETIC_POCKET_DURATION / (1 SECONDS)] с."))
			else
				arena?.collapse("дуэль выиграна", heretic_escapes = !bound)
				if(bound && user)
					to_chat(user, span_notice("Соперник сбежал, но клятва держит его у входа изнанки: живое сердце сразу примет его целью охоты."))
		if(HERETIC_BLADE_DUEL_LOST)
			arena?.collapse("дуэль проиграна", heretic_escapes = TRUE)
			combat_resource = 0
			COOLDOWN_START(src, challenge_lockout, HERETIC_BLADE_DUEL_LOCKOUT)
			brand_loser(user)
			if(user)
				to_chat(user, span_warning("Дуэль проиграна: [reason]. Темп потерян, новый вызов - через [HERETIC_BLADE_DUEL_LOCKOUT / (1 MINUTES)] минут."))
			if(rival)
				to_chat(rival, span_notice("Вы выиграли дуэль."))
		else
			arena?.collapse("дуэль окончена вничью", heretic_escapes = TRUE)
			for(var/mob/living/fighter in list(user, rival))
				to_chat(fighter, span_notice("Дуэль окончена без победителя: [reason]."))
	notify_resource_changed()

/datum/eldritch_knowledge/base_blade/proc/brand_loser(mob/living/user)
	if(QDELETED(user))
		return
	user.apply_status_effect(/datum/status_effect/heretic_blade_brand)
	for(var/obj/item/melee/sickly_blade/held in user.held_items)
		user.dropItemToGround(held)
	user.visible_message(span_warning("Клинок выскальзывает из руки [user], а на шее проступает свежий порез-знак."), span_userdanger("Клинок выскальзывает из руки, и шею обжигает клеймо проигранного поединка."))

/datum/eldritch_knowledge/base_blade/proc/bind_oath(mob/living/user, mob/living/rival)
	if(QDELETED(user) || QDELETED(rival))
		return FALSE
	var/reason = heretic_capture_block_reason(user, rival, HERETIC_BLADE_OATH_CAPTURE)
	if(reason)
		to_chat(user, span_warning("Клятва не легла на [rival]: [reason]"))
		to_chat(rival, span_notice("Вы проиграли дуэль, но клятва вас не связала."))
		return FALSE
	var/datum/status_effect/heretic_blade_oath/oath = rival.apply_status_effect(/datum/status_effect/heretic_blade_oath, user.mind)
	if(!oath || QDELETED(oath))
		return FALSE
	log_combat(user, rival, "связывает клятвой проигранной дуэли")
	return TRUE

/datum/eldritch_knowledge/base_blade/proc/disarm(mob/living/user, mob/living/victim)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!heretic?.get_knowledge(/datum/eldritch_knowledge/blade_disarm) || !isliving(victim) || !isturf(victim.loc))
		return FALSE
	var/key = REF(victim)
	if(disarm_ready_at[key] > world.time)
		return FALSE
	var/obj/item/weapon = victim.get_active_held_item()
	if(!weapon || HAS_TRAIT(weapon, TRAIT_NODROP) || (weapon.item_flags & (ABSTRACT | HAND_ITEM)) || !victim.dropItemToGround(weapon) || QDELETED(weapon))
		return FALSE
	var/direction = get_dir(user, victim) || user.dir
	var/turf/landing = get_turf(victim)
	for(var/step_index in 1 to HERETIC_BLADE_DISARM_DISTANCE)
		var/turf/next = get_step(landing, direction)
		if(!next || next.is_blocked_turf(TRUE))
			break
		landing = next
	weapon.forceMove(landing)
	for(var/old_key in disarm_ready_at.Copy())
		if(disarm_ready_at[old_key] <= world.time)
			disarm_ready_at -= old_key
	disarm_ready_at[key] = world.time + HERETIC_BLADE_DISARM_COOLDOWN
	new /obj/effect/temp_visual/dir_setting/heretic_slash(get_turf(victim), direction)
	victim.visible_message(span_danger("Тёмный клинок выбивает [weapon] из руки [victim]!"), span_userdanger("Тёмный клинок выбивает [weapon] у вас из руки!"))
	log_combat(user, victim, "выбивает [weapon] из руки")
	return TRUE

/datum/eldritch_knowledge/base_blade/proc/throat_ready(mob/living/victim)
	if(heretic_capture_downed(victim))
		return TRUE
	return !victim.get_active_held_item() && last_riposte_victim?.resolve() == victim && world.time - last_riposte_at <= HERETIC_BLADE_THROAT_WINDOW

/datum/eldritch_knowledge/base_blade/proc/throat_unready_reason(mob/living/victim, datum/antagonist/heretic/heretic)
	if(throat_ready(victim))
		return null
	if(victim.stat != CONSCIOUS && world.time >= victim.voluntary_sleep_until)
		return "[victim] уже без сил подняться: клинок у горла не нужен, поверженного живое сердце берёт и так."
	var/window = HERETIC_BLADE_THROAT_WINDOW / (1 SECONDS)
	var/knock_hint = "Сначала свалите: Хватка (со спины она ещё и парализует) или Выпад, и сразу клинок к горлу - над целью всплывёт «клинок к горлу!»."
	var/riposte_hint = heretic?.get_knowledge(/datum/eldritch_knowledge/blade_disarm) ? "Второй способ: поднимите Выжидание, отбейте удар и ответьте клинком - ответ выбьет оружие, и [window] секунды цель ваша." : "Второй способ: поднимите Выжидание, отбейте удар и ответьте клинком; если рука цели пуста, [window] секунды она ваша."
	var/obj/item/held = victim.get_active_held_item()
	if(held && last_riposte_victim?.resolve() == victim && world.time - last_riposte_at <= HERETIC_BLADE_THROAT_WINDOW)
		return "[victim] стоит и после ответа держит [held]. [knock_hint]"
	if(held)
		return "[victim] стоит на ногах с [held] в руке. [knock_hint] [riposte_hint]"
	return "[victim] стоит на ногах. [knock_hint] [riposte_hint]"

/datum/eldritch_knowledge/base_blade/proc/throat_block_reason(mob/living/user, atom/target, check_ready = TRUE)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!isliving(user) || heretic?.get_knowledge(type) != src || !heretic.get_knowledge(/datum/eldritch_knowledge/spell/blade_throat))
		return "Способность недоступна вашему пути или текущему телу."
	if(active_duel)
		return "В поединке клинок к горлу не приставляют: свалите соперника, и его свяжет клятва."
	var/reason = heretic_capture_block_reason(user, target, HERETIC_BLADE_THROAT_CAPTURE)
	if(reason)
		return reason
	if(!QDELETED(throat_hold))
		return "Вы уже держите заложника."
	var/mob/living/victim = target
	if(victim.has_status_effect(/datum/status_effect/heretic_blade_throat))
		return "У горла [victim] уже держат клинок."
	if(!held_blade(user))
		return "Возьмите собственный тёмный клинок в руку."
	if(!isturf(user.loc) || !isturf(victim.loc) || !user.Adjacent(victim))
		return "Цель должна стоять вплотную к вам."
	if(check_ready)
		return throat_unready_reason(victim, heretic)
	return null

/datum/eldritch_knowledge/base_blade/proc/draw_throat(mob/living/user, mob/living/victim)
	throat_failure = throat_block_reason(user, victim)
	if(throat_failure)
		return FALSE
	user.visible_message(span_danger("[user] заносит тёмный клинок к горлу [victim]!"), span_notice("Вы заносите клинок к горлу [victim]."))
	playsound(victim, 'modular_bluemoon/sound/heretic/blade_throat.ogg', 40, TRUE)
	heretic_blade_throat_fx(victim, HERETIC_BLADE_THROAT_TELEGRAPH)
	addtimer(CALLBACK(src, PROC_REF(seize_throat), user, victim), HERETIC_BLADE_THROAT_TELEGRAPH)
	return TRUE

/datum/eldritch_knowledge/base_blade/proc/seize_throat(mob/living/user, mob/living/victim)
	if(QDELETED(user) || QDELETED(victim))
		return FALSE
	var/reason = throat_block_reason(user, victim, check_ready = FALSE)
	if(reason)
		heretic_refund_capture(user, /obj/effect/proc_holder/spell/pointed/heretic_blade_throat, "Клинок у горла сорвался: [reason]")
		return FALSE
	var/datum/status_effect/heretic_blade_throat/hold = victim.apply_status_effect(/datum/status_effect/heretic_blade_throat, user, src)
	if(!hold || QDELETED(hold))
		return FALSE
	throat_hold = hold
	return TRUE

/proc/heretic_blade_hurt_recently(mob/living/fighter)
	var/mob/living/carbon/human/body = fighter
	return istype(body) && !isnull(body.last_hurt_at) && world.time - body.last_hurt_at < HERETIC_BLADE_CHALLENGE_CALM

/// Урон по всем видам без поправок конечностей: удар в руку считается целиком.
/proc/heretic_blade_damage_total(mob/living/body)
	return body.getBruteLoss() + body.getFireLoss() + body.getToxLoss() + body.getOxyLoss() + body.getCloneLoss() + body.getStaminaLoss()

/// Толчок в стену и прочие короткие падения дуэль не решают: проигрывает выбитый из сил, оглушённый или в крите.
/proc/heretic_blade_duel_beaten(mob/living/fighter)
	return fighter.stat != CONSCIOUS || (fighter.combat_flags & COMBAT_FLAG_HARD_STAMCRIT) || fighter.IsStun() || fighter.IsParalyzed() || fighter.IsUnconscious()

/datum/heretic_blade_duel
	var/datum/weakref/blade_ref
	var/mob/living/champion
	var/mob/living/rival
	var/datum/heretic_pocket/arena
	var/end_timer
	var/finished = FALSE
	var/datum/action/innate/heretic_blade_surrender/surrender_action

/datum/heretic_blade_duel/New(datum/eldritch_knowledge/base_blade/blade, mob/living/new_champion, mob/living/new_rival)
	. = ..()
	blade_ref = WEAKREF(blade)
	champion = new_champion
	rival = new_rival

/// Причина, по которой арена не открылась, или null; принятый вызов уводит обоих в изнанку без удержания.
/datum/heretic_blade_duel/proc/start()
	if(!fighters_ready())
		return "один из дуэлянтов лежит или не может драться."
	var/turf/first = get_turf(champion)
	var/turf/second = get_turf(rival)
	if(!first || !second || first.z != second.z || get_dist(first, second) > HERETIC_BLADE_CHALLENGE_RANGE)
		return "дуэлянты разошлись дальше [HERETIC_BLADE_CHALLENGE_RANGE] клеток."
	var/datum/antagonist/heretic/heretic = IS_HERETIC(champion)
	if(!heretic)
		return "вызвавший больше не еретик."
	var/reason = heretic.pocket_pull_reason(champion, rival, second, hunt_only = FALSE)
	if(reason)
		return reason
	if(!heretic.pocket_pull(champion, rival, second, 0, CALLBACK(src, PROC_REF(fighters_ready)), "[champion] вскидывает тёмный клинок в салюте, и [rival] принимает вызов.", hunt_only = FALSE, hold_on_entry = FALSE, victim_text = "Вы принимаете вызов, и [champion] вскидывает тёмный клинок в салюте.", duration = HERETIC_BLADE_DUEL_DURATION, intro = FALSE))
		return "арена в изнанке не открылась."
	if(QDELETED(src) || finished)
		heretic.pocket?.collapse("дуэль отменена")
		return "дуэль отменена."
	arena = heretic.pocket
	// Конец дуэли решает её таймер: изнанка держится с запасом, а разрывы называют срок дуэли.
	arena.restart_timer(HERETIC_BLADE_ARENA_DURATION, HERETIC_BLADE_DUEL_DURATION)
	RegisterSignal(arena, COMSIG_HERETIC_POCKET_COLLAPSING, PROC_REF(on_arena_collapsing))
	for(var/mob/living/fighter as anything in list(champion, rival))
		RegisterSignal(fighter, COMSIG_MOVABLE_MOVED, PROC_REF(on_fighter_moved))
		RegisterSignal(fighter, COMSIG_PARENT_QDELETING, PROC_REF(on_fighter_deleted))
	RegisterSignal(champion, COMSIG_MOB_CAST_SPELL, PROC_REF(on_champion_cast))
	surrender_action = new(src)
	surrender_action.Grant(rival)
	START_PROCESSING(SSfastprocess, src)
	end_timer = addtimer(CALLBACK(src, PROC_REF(expire)), HERETIC_BLADE_DUEL_DURATION, TIMER_STOPPABLE)
	var/ends_at = world.time + HERETIC_BLADE_DUEL_DURATION
	for(var/mob/living/fighter as anything in list(champion, rival))
		fighter.apply_status_effect(/datum/status_effect/heretic_blade_duel, ends_at, fighter == champion ? rival : champion)
	playsound(arena.center, 'modular_bluemoon/sound/heretic/blade_duel_start.ogg', HERETIC_BLADE_GONG_VOLUME, FALSE)
	to_chat(champion, span_notice("Арена в изнанке на [HERETIC_BLADE_DUEL_DURATION / (1 SECONDS)] секунд. Работают все приёмы клинка; упадёте, покинете арену, возьмётесь за Хватку или чужое заклинание - проиграете."))
	to_chat(rival, span_userdanger("Арена в изнанке на [HERETIC_BLADE_DUEL_DURATION / (1 SECONDS)] секунд. Упадёте или вырветесь из изнанки - проиграете; сдаться можно кнопкой «[HERETIC_BLADE_SURRENDER]». Если соперник возьмётся за Хватку или чужую магию, поражение его."))
	log_game("Дуэль [key_name(champion)] и [key_name(rival)] начинается в изнанке, вход в [AREACOORD(second)].")
	return null

/datum/heretic_blade_duel/proc/fighters_ready()
	for(var/mob/living/fighter as anything in list(champion, rival))
		if(QDELETED(fighter) || heretic_blade_duel_beaten(fighter) || heretic_capture_downed(fighter))
			return FALSE
	return TRUE

/// Изнанка этой дуэли, пока она открыта.
/datum/heretic_blade_duel/proc/open_arena()
	return arena?.active ? arena : null

/datum/heretic_blade_duel/proc/contains(atom/thing)
	return arena?.active && arena.contains(thing)

/datum/heretic_blade_duel/process(seconds_per_tick)
	check_outcome()

/datum/heretic_blade_duel/proc/check_outcome()
	if(finished)
		return
	if(QDELETED(champion) || champion.stat == DEAD || heretic_blade_duel_beaten(champion))
		finish(HERETIC_BLADE_DUEL_LOST, "вас свалили")
	else if(!contains(champion))
		finish(HERETIC_BLADE_DUEL_LOST, "вы покинули арену")
	else if(QDELETED(rival) || rival.stat == DEAD)
		finish(HERETIC_BLADE_DUEL_DRAW, "соперник погиб")
	else if(heretic_blade_duel_beaten(rival))
		finish(HERETIC_BLADE_DUEL_WON, "соперник повержен")
	else if(!contains(rival))
		finish(HERETIC_BLADE_DUEL_WON, "соперник покинул арену")

/datum/heretic_blade_duel/proc/surrender(mob/living/fighter)
	if(finished || fighter != rival)
		return FALSE
	rival.visible_message(span_warning("[rival] сдаётся."))
	finish(HERETIC_BLADE_DUEL_WON, "соперник сдался")
	return TRUE

/datum/heretic_blade_duel/proc/expire()
	end_timer = null
	finish(HERETIC_BLADE_DUEL_DRAW, "время вышло")

/datum/heretic_blade_duel/proc/finish(outcome, reason)
	if(finished)
		return
	finished = TRUE
	var/turf/near = arena?.active ? arena.center : get_turf(champion)
	var/turf/far = get_turf(rival)
	for(var/turf/spot in list(near, (!near || far?.z != near.z || get_dist(far, near) > HERETIC_BLADE_HEARING_RANGE) ? far : null))
		playsound(spot, 'modular_bluemoon/sound/heretic/blade_duel_end.ogg', HERETIC_BLADE_GONG_VOLUME, FALSE)
	var/datum/eldritch_knowledge/base_blade/blade = blade_ref?.resolve()
	if(blade)
		blade.finish_duel(src, outcome, reason)
	else if(arena?.active)
		arena.collapse("дуэль прервана")
	qdel(src)

/datum/heretic_blade_duel/proc/on_fighter_moved(datum/source)
	SIGNAL_HANDLER
	check_outcome()

/datum/heretic_blade_duel/proc/on_fighter_deleted(datum/source)
	SIGNAL_HANDLER
	check_outcome()

/// Упавший еретик проигрывает и тогда, когда арену закрыл его же крит; вырвавшийся соперник проигрывает; иначе закрытие снаружи - ничья.
/datum/heretic_blade_duel/proc/on_arena_collapsing(datum/source, reason, mob/living/culprit)
	SIGNAL_HANDLER
	if(QDELETED(champion) || champion.stat == DEAD || heretic_blade_duel_beaten(champion))
		finish(HERETIC_BLADE_DUEL_LOST, "вас свалили")
	else if(culprit && culprit == rival)
		finish(HERETIC_BLADE_DUEL_WON, "соперник вырвался из изнанки")
	else
		finish(HERETIC_BLADE_DUEL_DRAW, "арена закрылась: [reason]")

/datum/heretic_blade_duel/proc/on_champion_cast(mob/living/source, obj/effect/proc_holder/spell/spell)
	SIGNAL_HANDLER
	if(heretic_blade_duel_allowed(spell))
		return
	finish(HERETIC_BLADE_DUEL_LOST, "чужая магия в честном поединке")

/// Приёмы самого клинка и призыв сердца или кодекса поединок не нарушают.
/proc/heretic_blade_duel_allowed(obj/effect/proc_holder/spell/spell)
	return istype(spell, /obj/effect/proc_holder/spell/self/heretic_blade) || istype(spell, /obj/effect/proc_holder/spell/pointed/heretic_lunge) || istype(spell, /obj/effect/proc_holder/spell/pointed/heretic_feint) || istype(spell, /obj/effect/proc_holder/spell/pointed/heretic_last_thrust) || istype(spell, /obj/effect/proc_holder/spell/self/heretic_summon)

/datum/heretic_blade_duel/Destroy()
	finished = TRUE
	STOP_PROCESSING(SSfastprocess, src)
	deltimer(end_timer)
	end_timer = null
	QDEL_NULL(surrender_action)
	for(var/mob/living/fighter in list(champion, rival))
		UnregisterSignal(fighter, list(COMSIG_MOVABLE_MOVED, COMSIG_PARENT_QDELETING, COMSIG_MOB_CAST_SPELL))
		fighter.remove_status_effect(/datum/status_effect/heretic_blade_duel)
	if(arena)
		UnregisterSignal(arena, COMSIG_HERETIC_POCKET_COLLAPSING)
	var/datum/eldritch_knowledge/base_blade/blade = blade_ref?.resolve()
	if(blade?.active_duel == src)
		blade.active_duel = null
	champion = null
	rival = null
	arena = null
	blade_ref = null
	return ..()

/datum/action/innate/heretic_blade_surrender
	name = "Сдаться"
	desc = "Признать поражение в дуэли. Клятва удержит вас на месте 12 секунд."
	icon_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	button_icon_state = "blade_surrender"
	var/datum/heretic_blade_duel/duel
	var/asking = FALSE

/datum/action/innate/heretic_blade_surrender/New(datum/heretic_blade_duel/new_duel)
	. = ..()
	duel = new_duel

/datum/action/innate/heretic_blade_surrender/Destroy()
	duel = null
	return ..()

/datum/action/innate/heretic_blade_surrender/Activate()
	INVOKE_ASYNC(src, PROC_REF(confirm), owner)

/datum/action/innate/heretic_blade_surrender/proc/confirm(mob/living/fighter)
	if(asking)
		return
	asking = TRUE
	var/answer = wants_surrender(fighter)
	if(QDELETED(src))
		return
	asking = FALSE
	if(!answer || QDELETED(duel) || QDELETED(fighter) || fighter != owner)
		return
	duel.check_outcome()
	if(!QDELETED(duel))
		duel.surrender(fighter)

/// Дуэль не длится дольше своего срока, поэтому и окно сдачи не держит кнопку дольше.
/datum/action/innate/heretic_blade_surrender/proc/wants_surrender(mob/living/fighter)
	return tgui_alert(fighter, "Сдаться? Клятва дуэли удержит вас на месте [HERETIC_BLADE_OATH_HOLD / (1 SECONDS)] секунд.", "Дуэль", list(HERETIC_BLADE_SURRENDER, HERETIC_BLADE_KEEP_FIGHTING), HERETIC_BLADE_DUEL_DURATION) == HERETIC_BLADE_SURRENDER

/datum/status_effect/heretic_blade_oath
	id = "heretic_blade_oath"
	duration = HERETIC_BLADE_OATH_HOLD
	tick_interval = -1
	status_type = STATUS_EFFECT_UNIQUE
	on_remove_on_mob_delete = TRUE
	alert_type = /atom/movable/screen/alert/status_effect/heretic_blade_oath
	examine_text = span_warning("SUBJECTPRONOUN скован клятвой проигранной дуэли и не может пошевелиться. Удар нулевым жезлом разорвёт клятву, а растолкать его можно за 2 секунды.")
	var/datum/status_effect/incapacitating/paralyzed/heretic_ritual/restraint
	var/bound = FALSE
	/// Победивший в дуэли: его живое сердце берёт проигравшего целью без ожидания смены цели.
	var/datum/weakref/victor_ref

/datum/status_effect/heretic_blade_oath/on_creation(mob/living/new_owner, datum/mind/victor)
	victor_ref = victor ? WEAKREF(victor) : null
	return ..()

/datum/status_effect/heretic_blade_oath/on_apply()
	. = ..()
	if(!.)
		return
	// Свой экземпляр не продлевает и не снимает чужой паралич.
	restraint = new(list(owner, HERETIC_BLADE_OATH_HOLD, TRUE))
	bound = TRUE
	RegisterSignal(owner, COMSIG_PARENT_ATTACKBY, PROC_REF(on_attackby))
	RegisterSignals(owner, list(COMSIG_LIVING_HERETIC_SACRIFICE_STARTING, COMSIG_LIVING_HERETIC_CAPTURE_SHAKEN), PROC_REF(end_oath))
	heretic_capture_hold(owner, HERETIC_BLADE_OATH_CAPTURE)
	owner.visible_message(span_warning("[owner] застывает: клятва проигранной дуэли держит крепче цепей."), span_userdanger("Вы проиграли дуэль, и клятва сковывает вас на [HERETIC_BLADE_OATH_HOLD / (1 SECONDS)] секунд!"))

/datum/status_effect/heretic_blade_oath/proc/on_attackby(mob/living/source, obj/item/item, mob/living/user, params)
	SIGNAL_HANDLER
	if(istype(item, /obj/item/living_heart))
		return claim_by_heart(item, user)
	if(!istype(item, /obj/item/nullrod))
		return NONE
	user.visible_message(span_warning("[user] касается [source] нулевым жезлом, и клятва дуэли рвётся."), span_notice("Вы разрываете клятву дуэли нулевым жезлом."))
	log_game("[key_name(user)] разрывает клятву дуэли на [key_name(source)] нулевым жезлом в [AREACOORD(source)].")
	qdel(src)
	return COMPONENT_NO_AFTERATTACK

/// Касание сердцем победителя: проигравший сам принял вызов, поэтому смена цели не ждёт перезарядки.
/datum/status_effect/heretic_blade_oath/proc/claim_by_heart(obj/item/living_heart/heart, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!heretic || !user.mind || user.mind != victor_ref?.resolve() || heart.owner_mind != user.mind || !owner.mind || owner.mind == heretic.hunt_target)
		return NONE
	INVOKE_ASYNC(src, PROC_REF(claim_loser), heretic, user)
	return COMPONENT_NO_AFTERATTACK

/datum/status_effect/heretic_blade_oath/proc/claim_loser(datum/antagonist/heretic/heretic, mob/living/user)
	if(QDELETED(src) || QDELETED(owner) || QDELETED(heretic))
		return FALSE
	var/reason = heretic.claim_refusal_reason(owner)
	if(reason)
		owner.balloon_alert(user, "сердце молчит")
		to_chat(user, span_warning(reason))
		return FALSE
	heretic.set_hunt_target(owner.mind)
	playsound(user, GLOB.heretic_heart_sounds["claim"], HERETIC_BLADE_QUIET_VOLUME, FALSE, SILENCED_SOUND_EXTRARANGE)
	owner.balloon_alert(user, "новая цель")
	to_chat(user, span_boldnotice("Сердце принимает [owner.real_name]: вызов был принят добровольно, ждать смены цели не нужно. Коснитесь сердцем ещё раз, пока держит клятва, и обряд пройдёт здесь же. [heretic.hunt_corpse_note()]"))
	log_game("[key_name(user)] делает проигравшего дуэль [key_name(owner)] целью охоты в [AREACOORD(owner)].")
	return TRUE

/datum/status_effect/heretic_blade_oath/proc/end_oath(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/datum/status_effect/heretic_blade_oath/on_remove()
	UnregisterSignal(owner, list(COMSIG_PARENT_ATTACKBY, COMSIG_LIVING_HERETIC_SACRIFICE_STARTING, COMSIG_LIVING_HERETIC_CAPTURE_SHAKEN))
	// Чужой Paralyze мог продлить этот экземпляр: тогда он остаётся.
	if(!QDELETED(restraint) && restraint.duration <= duration)
		qdel(restraint)
	restraint = null
	if(bound)
		heretic_capture_unhold(owner, HERETIC_BLADE_OATH_CAPTURE)
		heretic_capture_release(owner, HERETIC_BLADE_OATH_CAPTURE)
	return ..()

/atom/movable/screen/alert/status_effect/heretic_blade_oath
	name = "Клятва дуэли"
	desc = "Вы проиграли дуэль и не можете пошевелиться, пока держит клятва, а победитель может забрать вас в жертву. Удар нулевым жезлом её разорвёт, а товарищ может вас растолкать за 2 секунды."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "blade_oath"

/datum/status_effect/heretic_blade_brand
	id = "heretic_blade_brand"
	duration = HERETIC_BLADE_BRAND_DURATION
	tick_interval = -1
	status_type = STATUS_EFFECT_REFRESH
	alert_type = /atom/movable/screen/alert/status_effect/heretic_blade_brand
	examine_text = span_warning("SUBJECTPRONOUN носит на шее свежий порез в форме знака: клеймо проигранного поединка.")

/atom/movable/screen/alert/status_effect/heretic_blade_brand
	name = "Клеймо поединка"
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "blade_brand"

/atom/movable/screen/alert/status_effect/heretic_blade_brand/Initialize(mapload)
	. = ..()
	desc = "Вы проиграли честный поединок: [HERETIC_BLADE_BRAND_DURATION / (1 MINUTES)] минут на вашей шее виден свежий порез-знак."

/// Отсчёт поединка у обоих дуэлянтов: сколько осталось до ничьей и с кем бой.
/datum/status_effect/heretic_blade_duel
	id = "heretic_blade_duel"
	duration = HERETIC_BLADE_DUEL_DURATION
	tick_interval = 1 SECONDS
	status_type = STATUS_EFFECT_UNIQUE
	on_remove_on_mob_delete = TRUE
	alert_type = /atom/movable/screen/alert/status_effect/heretic_blade_duel
	var/ends_at = 0
	var/rival_name

/datum/status_effect/heretic_blade_duel/on_creation(mob/living/new_owner, duel_ends_at, mob/living/rival)
	ends_at = duel_ends_at || world.time + HERETIC_BLADE_DUEL_DURATION
	duration = max(world.tick_lag, ends_at - world.time)
	rival_name = rival?.name
	. = ..()
	if(.)
		update_countdown()

/datum/status_effect/heretic_blade_duel/tick()
	update_countdown()

/datum/status_effect/heretic_blade_duel/proc/seconds_left()
	return CEILING(max(0, ends_at - world.time - 0.1) / (1 SECONDS), 1)

/datum/status_effect/heretic_blade_duel/proc/update_countdown()
	if(!linked_alert)
		return
	var/left = seconds_left()
	linked_alert.desc = "Поединок[rival_name ? " с [rival_name]" : ""]: осталось [left] с. Выбитый из сил, оглушённый, сдавшийся или сбежавший проигрывает; когда время выйдет - ничья."
	linked_alert.maptext = MAPTEXT("<div style='text-align:center;font-size:8px;background-color:#17111d'>[left]с</div>")

/atom/movable/screen/alert/status_effect/heretic_blade_duel
	name = "Поединок"
	desc = "Идёт поединок в изнанке."
	icon = 'modular_bluemoon/icons/obj/heretic_blade_fx.dmi'
	icon_state = "duel_alert"
	maptext_width = 32
	maptext_height = 12

/datum/status_effect/heretic_blade_throat
	var/held_since = 0
	id = "heretic_blade_throat"
	duration = HERETIC_BLADE_THROAT_DURATION
	tick_interval = HERETIC_BLADE_THROAT_CHECK
	status_type = STATUS_EFFECT_UNIQUE
	on_remove_on_mob_delete = TRUE
	alert_type = /atom/movable/screen/alert/status_effect/heretic_blade_throat
	examine_text = span_warning("К горлу приставлен тёмный клинок: это заложник. Удар нулевым жезлом по нему или по держащему обрывает захват, а заложника можно растолкать за 2 секунды.")
	var/mob/living/holder
	var/datum/weakref/blade_ref
	var/datum/status_effect/incapacitating/paralyzed/heretic_ritual/restraint
	var/holder_damage
	var/hit_at = -1
	var/hit_damage = 0
	var/release_reason
	var/held = FALSE
	var/obj/effect/abstract/heretic_throat_blade/steel

/datum/status_effect/heretic_blade_throat/on_creation(mob/living/new_owner, mob/living/new_holder, datum/eldritch_knowledge/base_blade/blade)
	holder = new_holder
	blade_ref = WEAKREF(blade)
	return ..()

/datum/status_effect/heretic_blade_throat/on_apply()
	. = ..()
	if(!.)
		return
	if(QDELETED(holder))
		return FALSE
	restraint = new(list(owner, HERETIC_BLADE_THROAT_DURATION, TRUE))
	held = TRUE
	held_since = world.time
	holder_damage = heretic_blade_damage_total(holder)
	RegisterSignal(owner, COMSIG_PARENT_ATTACKBY, PROC_REF(on_attackby))
	RegisterSignal(owner, COMSIG_LIVING_HERETIC_SACRIFICE_STARTING, PROC_REF(on_sacrifice))
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_hostage_moved))
	RegisterSignal(owner, COMSIG_LIVING_HERETIC_CAPTURE_SHAKEN, PROC_REF(on_shaken))
	RegisterSignal(owner, COMSIG_CARBON_PRE_MISC_HELP, PROC_REF(on_shake_attempt))
	heretic_capture_hold(owner, HERETIC_BLADE_THROAT_CAPTURE)
	heretic_capture_lock_pull(owner, holder, REF(src))
	steel = new(null, owner, holder)
	RegisterSignal(holder, COMSIG_PARENT_ATTACKBY, PROC_REF(on_attackby))
	RegisterSignal(holder, COMSIG_MOVABLE_MOVED, PROC_REF(on_holder_moved))
	RegisterSignal(holder, COMSIG_CARBON_UPDATEHEALTH, PROC_REF(on_holder_health))
	RegisterSignal(holder, COMSIG_PARENT_QDELETING, PROC_REF(on_holder_deleted))
	holder.visible_message(span_danger("[holder] приставляет тёмный клинок к горлу [owner]! Это заложник."), span_notice("Клинок у горла [owner]: ведите заложника шагом, не отходите дальше клетки и не выпускайте клинок."))
	to_chat(owner, span_userdanger("К вашему горлу приставлен клинок: вы не можете пошевелиться!"))
	log_combat(holder, owner, "приставляет клинок к горлу")

/datum/status_effect/heretic_blade_throat/tick()
	var/reason = break_reason()
	if(reason)
		release(reason)

/datum/status_effect/heretic_blade_throat/proc/break_reason()
	var/datum/eldritch_knowledge/base_blade/blade = blade_ref?.resolve()
	if(QDELETED(holder) || !blade)
		return "держащий исчез"
	if(holder.stat != CONSCIOUS || heretic_incapacitated(holder) || heretic_capture_downed(holder))
		return "держащего оглушили или сбили"
	if(!blade.held_blade(holder))
		return "клинок выпал из руки"
	if(holder.z != owner.z || get_dist(holder, owner) > 1)
		return "держащий отошёл"
	return null

/datum/status_effect/heretic_blade_throat/proc/release(reason)
	if(QDELETED(src))
		return
	release_reason = reason
	qdel(src)

/datum/status_effect/heretic_blade_throat/proc/on_holder_moved(atom/movable/source, atom/old_loc)
	SIGNAL_HANDLER
	if(isturf(old_loc) && get_dist(owner, holder) > 1 && get_dist(owner, old_loc) <= 1 && owner.z == old_loc.z)
		owner.Move(old_loc, get_dir(owner, old_loc))
	if(QDELETED(src))
		return
	if(get_dist(owner, holder) > 1 || owner.z != holder.z)
		release("держащий отошёл")

/datum/status_effect/heretic_blade_throat/proc/on_hostage_moved(atom/movable/source)
	SIGNAL_HANDLER
	// Диагональный шаг вслед за держащим идёт двумя половинами; первая может оказаться в двух клетках.
	if(owner.moving_diagonally == FIRST_DIAG_STEP)
		return
	if(get_dist(owner, holder) > 1 || owner.z != holder.z)
		release("заложника увели")

/datum/status_effect/heretic_blade_throat/proc/on_holder_health(mob/living/carbon/source)
	SIGNAL_HANDLER
	var/damage = heretic_blade_damage_total(holder)
	var/delta = damage - holder_damage
	holder_damage = damage
	if(delta <= 0)
		return
	// Один удар доходит несколькими пересчётами здоровья за тик, поэтому урон тика складывается.
	if(hit_at != world.time)
		hit_at = world.time
		hit_damage = 0
	hit_damage += delta
	if(round(hit_damage, DAMAGE_PRECISION) >= HERETIC_BLADE_THROAT_BREAK_DAMAGE)
		release("держащий получил сильный удар")

/datum/status_effect/heretic_blade_throat/proc/on_attackby(atom/source, obj/item/item, mob/living/user, params)
	SIGNAL_HANDLER
	if(!istype(item, /obj/item/nullrod))
		return NONE
	user.visible_message(span_warning("[user] касается [source] нулевым жезлом, и клинок у горла дрожит и опускается."), span_notice("Вы касаетесь [source] нулевым жезлом и освобождаете заложника."))
	log_game("[key_name(user)] освобождает заложника [key_name(owner)] нулевым жезлом в [AREACOORD(source)].")
	release("нулевой жезл")
	return COMPONENT_NO_AFTERATTACK

/datum/status_effect/heretic_blade_throat/proc/on_sacrifice(datum/source)
	SIGNAL_HANDLER
	release("начался обряд")

/datum/status_effect/heretic_blade_throat/proc/on_shaken(datum/source)
	SIGNAL_HANDLER
	release("заложника растолкали")

/datum/status_effect/heretic_blade_throat/proc/on_holder_deleted(datum/source)
	SIGNAL_HANDLER
	release("держащий исчез")

/datum/status_effect/heretic_blade_throat/proc/on_shake_attempt(mob/living/source, mob/living/helper)
	SIGNAL_HANDLER
	if(helper != owner && !IS_HERETIC(helper) && !IS_HERETIC_MONSTER(helper))
		steel?.glint()

/datum/status_effect/heretic_blade_throat/on_remove()
	UnregisterSignal(owner, list(COMSIG_PARENT_ATTACKBY, COMSIG_LIVING_HERETIC_SACRIFICE_STARTING, COMSIG_MOVABLE_MOVED, COMSIG_LIVING_HERETIC_CAPTURE_SHAKEN, COMSIG_CARBON_PRE_MISC_HELP))
	steel?.withdraw()
	steel = null
	if(holder)
		UnregisterSignal(holder, list(COMSIG_PARENT_ATTACKBY, COMSIG_MOVABLE_MOVED, COMSIG_CARBON_UPDATEHEALTH, COMSIG_PARENT_QDELETING))
	if(!QDELETED(restraint) && restraint.duration <= duration)
		qdel(restraint)
	restraint = null
	var/datum/eldritch_knowledge/base_blade/blade = blade_ref?.resolve()
	if(blade?.throat_hold == src)
		blade.throat_hold = null
	if(held)
		heretic_capture_unhold(owner, HERETIC_BLADE_THROAT_CAPTURE)
		heretic_capture_unlock_pull(owner, REF(src))
		if(holder)
			to_chat(holder, span_warning("Заложник свободен: [release_reason || "время вышло"]."))
		log_combat(holder, owner, "отпускает заложника", addition = release_reason || "время вышло")
		heretic_capture_release(owner, HERETIC_BLADE_THROAT_CAPTURE, held_for = heretic_capture_held_for(held_since))
	holder = null
	blade_ref = null
	return ..()

/atom/movable/screen/alert/status_effect/heretic_blade_throat
	name = "Клинок у горла"
	desc = "К горлу приставлен тёмный клинок: вы не двигаетесь сами и идёте за держащим. Спасёт сильный удар по нему, нулевой жезл, товарищ, который может вас растолкать за 2 секунды, или если вас уведут."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "blade_hostage"

/obj/effect/proc_holder/spell/pointed/heretic_blade_challenge
	name = "Вызов"
	desc = "Бросьте вызов на дуэль человеку не дальше 5 клеток; оба 10 секунд должны быть без урона. Вызов бросают только там, где может открыться изнанка. На ответ у него 20 секунд. Принявший уходит с вами в изнанку на 60 секунд: выбитый из сил, оглушённый или сдавшийся проиграл. Приёмы клинка, призыв сердца или кодекса разрешены, а Хватка или чужое заклинание - поражение; соперник, вырвавшийся из изнанки, проиграл. Победа связывает соперника клятвой на 12 секунд, растолкать его можно за 2 секунды; пока она держит, живое сердце сразу примет его целью охоты, и обряд пройдёт здесь же. Поражение обнуляет Темп, роняет клинок, на 5 минут оставляет на шее свежий порез-знак и закрывает вызовы на 5 минут. Отказ или молчание, пока он не дальше 5 клеток от вас, сбивают его с ног на 3 секунды: хватит, чтобы приставить клинок к горлу. Принятый вызов и отказ идут в дело; снова вызвать его можно через 5 минут."
	summary = "Дуэль с человеком в 5 клетках: изнанка на 60 секунд, проигравшего клятва отдаёт вашему сердцу."
	clothes_req = FALSE
	range = HERETIC_BLADE_CHALLENGE_RANGE
	charge_max = 1 SECONDS
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "blade_challenge"
	action_background_icon_state = "bg_ecult"
	aim_assist_radius = 1
	active_msg = "Выберите того, кому бросите вызов."
	deactive_msg = "Вы опускаете клинок."

/obj/effect/proc_holder/spell/pointed/heretic_blade_challenge/can_cast(mob/user, skipcharge, silent)
	if(!..() || !heretic_require_knowledge(user, silent, /datum/eldritch_knowledge/base_blade))
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_blade)
	var/reason = knowledge.challenge_busy_reason()
	return heretic_check(user, !reason, silent, reason)

/obj/effect/proc_holder/spell/pointed/heretic_blade_challenge/can_target(atom/target, mob/user, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	var/reason = knowledge ? knowledge.challenge_block_reason(user, target) : "Способность недоступна вашему пути или текущему телу."
	return heretic_check(user, !reason, silent, reason, target = isliving(target) ? target : null)

/obj/effect/proc_holder/spell/pointed/heretic_blade_challenge/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	if(!length(targets) || !knowledge?.challenge(user, targets[1]))
		heretic_revert_cast(user, knowledge?.challenge_failure)

/obj/effect/proc_holder/spell/pointed/heretic_blade_throat
	name = "Клинок у горла"
	desc = "Сбейте соседа Хваткой или Выпадом и сразу приставьте тёмный клинок к его горлу: готовая цель подсвечивается надписью «клинок к горлу!». Цель с пустой активной рукой годится и 3 секунды после ответного удара Выжидания. Через полсекунды цель замирает до 12 секунд и идёт за вами шагом, обряд сердцем над ней работает; цель охоты сердце уводит разрезом в изнанку за 1,5 секунды. Захват срывается, если вы шагнёте дальше клетки, упадёте, вас оглушат, ударят на 15+ урона или клинок выпадет из руки; заложника освобождает и нулевой жезл, а ещё его можно растолкать за 2 секунды. В поединке клинок к горлу не приставляют. Перезарядка 45 секунд, с Ножнами 35."
	summary = "Заложник: сбитый Хваткой или Выпадом сосед замирает до 12 секунд."
	clothes_req = FALSE
	range = 1
	charge_max = HERETIC_BLADE_THROAT_COOLDOWN
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "blade_throat"
	action_background_icon_state = "bg_ecult"
	aim_assist_radius = 1
	active_msg = "Выберите соседнюю цель для клинка у горла."
	deactive_msg = "Вы опускаете клинок."

/obj/effect/proc_holder/spell/pointed/heretic_blade_throat/can_cast(mob/user, skipcharge, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	charge_max = knowledge ? knowledge.throat_cooldown(user) : HERETIC_BLADE_THROAT_COOLDOWN
	if(!..() || !heretic_require_knowledge(user, silent, /datum/eldritch_knowledge/spell/blade_throat) || !heretic_require_knowledge(user, silent, /datum/eldritch_knowledge/base_blade))
		return FALSE
	return heretic_check(user, knowledge.held_blade(user), silent, "Возьмите собственный тёмный клинок в руку.") && heretic_check(user, QDELETED(knowledge.throat_hold), silent, "Вы уже держите заложника.")

/obj/effect/proc_holder/spell/pointed/heretic_blade_throat/can_target(atom/target, mob/user, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	var/reason = knowledge ? knowledge.throat_block_reason(user, target) : "Способность недоступна вашему пути или текущему телу."
	return heretic_check(user, !reason, silent, reason, target = isliving(target) ? target : null)

/obj/effect/proc_holder/spell/pointed/heretic_blade_throat/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_blade/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_blade)
	if(!length(targets) || !knowledge?.draw_throat(user, targets[1]))
		heretic_revert_cast(user, knowledge?.throat_failure)

#undef HERETIC_BLADE_LUNGE_KNOCKDOWN
#undef HERETIC_BLADE_FEINT_WINDUP
#undef HERETIC_BLADE_FEINT_WINDOW
#undef HERETIC_BLADE_FEINT_COOLDOWN
#undef HERETIC_BLADE_FEINT_DAMAGE
#undef HERETIC_BLADE_FEINT_RANGE
#undef HERETIC_BLADE_IDLE_TEMPO_DELAY
#undef HERETIC_BLADE_IDLE_TEMPO_CAP
#undef HERETIC_BLADE_REGROW_VOLUME
#undef HERETIC_BLADE_OATH_CAPTURE
#undef HERETIC_BLADE_THROAT_CAPTURE
#undef HERETIC_BLADE_THROAT_CHECK
#undef HERETIC_BLADE_DUEL_WON
#undef HERETIC_BLADE_DUEL_LOST
#undef HERETIC_BLADE_DUEL_DRAW
#undef HERETIC_BLADE_CHALLENGE_ACCEPT
#undef HERETIC_BLADE_CHALLENGE_DECLINE
#undef HERETIC_BLADE_SURRENDER
#undef HERETIC_BLADE_KEEP_FIGHTING
#undef HERETIC_BLADE_THROAT_HINT_COOLDOWN
#undef HERETIC_BLADE_EVENT_VOLUME
#undef HERETIC_BLADE_QUIET_VOLUME
#undef HERETIC_BLADE_GONG_VOLUME
#undef HERETIC_BLADE_HEARING_RANGE
