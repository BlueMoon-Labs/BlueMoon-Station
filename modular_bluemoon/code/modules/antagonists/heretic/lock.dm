#define HERETIC_LOCK_RANGE 5
#define HERETIC_LOCK_COURT_RADIUS 1
#define HERETIC_LOCK_SEAL_LIFETIME (30 SECONDS)
#define HERETIC_LOCK_BASE_LIMIT 4
#define HERETIC_LOCK_UPGRADED_LIMIT 10
#define HERETIC_LOCK_ASCENDED_LIMIT 16
#define HERETIC_LOCK_GRASP_BOLT_TIME (20 SECONDS)
#define HERETIC_LOCK_HARVEST_COOLDOWN (20 SECONDS)
#define HERETIC_LOCK_KEEPER_SEAL_DELAY (0.2 SECONDS)
#define HERETIC_LOCK_KEEPER_CLOSE_WAIT (1 SECONDS)
#define HERETIC_LOCK_PORTAL_OPEN (0.3 SECONDS)
#define HERETIC_LOCK_PORTAL_CLOSE (0.35 SECONDS)
#define HERETIC_LOCK_PORTAL_FAILSAFE (5 SECONDS)
#define HERETIC_LOCK_PORTAL_START 0.2
#define HERETIC_LOCK_PORTAL_FLARE 1.25
#define HERETIC_LOCK_PORTAL_FLARE_SHARE 0.3
#define HERETIC_LOCK_PORTAL_CLICK (0.08 SECONDS)
#define HERETIC_LOCK_PORTAL_LIGHT_RANGE 2
#define HERETIC_LOCK_PORTAL_LIGHT_POWER 1.2
#define HERETIC_LOCK_THREAD_SNAP (0.3 SECONDS)
#define HERETIC_LOCK_DISSOLVE_TIME (0.35 SECONDS)
#define HERETIC_LOCK_DISSOLVE_SQUEEZE 0.55
#define HERETIC_LOCK_DISSOLVE_STRETCH 1.3
#define HERETIC_LOCK_DISSOLVE_RISE 8
#define HERETIC_LOCK_REFORM_TIME (0.4 SECONDS)
#define HERETIC_LOCK_REFORM_WIDE 1.5
#define HERETIC_LOCK_REFORM_FLAT 0.6
#define HERETIC_LOCK_REFORM_RADIUS 40
#define HERETIC_LOCK_REFORM_ARMS 5
#define HERETIC_LOCK_REFORM_SWIRL 0.5
#define HERETIC_LOCK_GHOST_ALPHA 200
#define HERETIC_LOCK_STREAM_TIME (0.2 SECONDS)
#define HERETIC_LOCK_ARRIVAL_FLASH_RANGE 3
#define HERETIC_LOCK_ARRIVAL_FLASH_POWER 1
#define HERETIC_LOCK_ARRIVAL_FLASH_TIME (0.4 SECONDS)
#define HERETIC_LOCK_CLICK_TIME (0.65 SECONDS)
#define HERETIC_LOCK_KEY_HEIGHT 24
#define HERETIC_LOCK_KEY_SINK 6
#define HERETIC_LOCK_KEY_APPEAR (0.25 SECONDS)
#define HERETIC_LOCK_KEY_HOLD (0.42 SECONDS)
#define HERETIC_LOCK_KEY_RELEASE (0.35 SECONDS)
#define HERETIC_LOCK_KEY_FAILSAFE (4 SECONDS)
#define HERETIC_LOCK_KEY_START 0.5
#define HERETIC_LOCK_KEY_SINK_SCALE 0.6
#define HERETIC_LOCK_HOUSE_WAVE_RADIUS 3
#define HERETIC_LOCK_HOUSE_WAVE_TIME (0.8 SECONDS)
#define HERETIC_LOCK_HOUSE_FLASH_RANGE 4
#define HERETIC_LOCK_HOUSE_FLASH_POWER 2
#define HERETIC_LOCK_HOUSE_FLASH_TIME (0.5 SECONDS)
#define HERETIC_LOCK_HOUSE_QUAKE 0.12
#define HERETIC_LOCK_HOUSE_QUAKE_RADIUS 7
#define HERETIC_LOCK_HOUSE_QUAKE_TIME (0.35 SECONDS)
#define HERETIC_LOCK_HOUSE_RISE (0.25 SECONDS)
#define HERETIC_LOCK_HOUSE_RISE_SWEEP (0.3 SECONDS)
#define HERETIC_LOCK_HOUSE_GLINT_SWEEP (0.6 SECONDS)
#define HERETIC_LOCK_HOUSE_GLINT_TIME (0.3 SECONDS)
#define HERETIC_LOCK_SEAL_SQUASH 0.15
#define HERETIC_LOCK_SWING_TIME (0.2 SECONDS)
#define HERETIC_LOCK_DOOR_CRAFT "lock_threshold"
#define HERETIC_LOCK_DOOR_CLUE "Замок этого шлюза время от времени щёлкает сам по себе."
#define HERETIC_LOCK_CAPTURE "lock"
#define HERETIC_LOCK_ROOM_RANGE 7
#define HERETIC_LOCK_PILOT_KNOCKDOWN (2 SECONDS)
#define HERETIC_LOCK_EFFECTS_ICON 'modular_bluemoon/icons/obj/heretic_lock_effects.dmi'
#define HERETIC_LOCK_COURT_TELEGRAPH_VOLUME 45
#define HERETIC_LOCK_HOUSE_TELEGRAPH_VOLUME 50
#define HERETIC_LOCK_COURT_ROOM_VOLUME 50
#define HERETIC_LOCK_HOUSE_ROOM_VOLUME 60

/datum/heretic_path/lock
	id = PATH_LOCK
	deed_type = /datum/heretic_deed/lock
	name = "Замок"
	tagline = "Отпирает шлюзы и шкафы, запирает врагов печатями и шагает от порога к порогу."
	craft_summary = "Хватка в «Помощи» делает шлюз вашим порогом, до 4 (с Отмычкой 6); порог в новом отделе продвигает дело пути."
	capture_summary = "Замок на руках: наручники на 12 секунд цели охоты и на 3 любому другому; у порога или шкафа - в изнанку."
	escape_summary = "У порога выберите другой в 30 клетках и постойте секунду: за 1 ключ вы выходите там, даже из хватки."
	strength_points = list(
		"Печати режут коридоры: враги упираются в них, а вы, слуги и Открывающий удар проходите насквозь.",
		"Ладонь отпирает шлюзы, шкафы, консоли и турели, выкидывает пилота из меха и тащит вещи из рюкзаков.",
		"Замок на руках выбивает оружие у любого на 3 секунды, а цель охоты держит в наручниках 12 секунд.",
		"Взрыв Метки Замка на 6 секунд опускает болты шлюзов комнаты цели: она заперта с вами.",
		"Помеченные шлюзы - отходы в 30 клетках и выходы из изнанки: секунда на месте, и вы у другого порога.",
		"Вознёсшийся выходит из любого шлюза в 15 клетках, а двери за ним сами опускают болты.",
	)
	weakness_points = list(
		"Печати разбиваются, а нулевой жезл снимает и печати, и пометки шлюзов касанием.",
		"Наручники снимают кусачки и нулевой жезл, товарищ растолкает за 2 секунды, а скованный вырвется за 8 секунд.",
		"Кроме цели охоты, наручники держат лишь 3 секунды: выбитое оружие тут же можно поднять.",
		"Переходу нужен ключ и выход в 30 клетках; в крепкой хватке путь молчит, кроме «Шагнуть в порог» и Створа.",
		"Осмотрев помеченный шлюз, экипаж может заметить, что его замок щёлкает сам по себе.",
		"Против запертых комнат работает инженерия: болты Метки и вознёсшегося поднимают ИИ, пульт или мультитул.",
	)
	knowledge = list(
		/datum/eldritch_knowledge/base_lock,
		/datum/eldritch_knowledge/lock_grasp,
		/datum/eldritch_knowledge/spell/lock_bolt,
		/datum/eldritch_knowledge/spell/lock_shackles,
		/datum/eldritch_knowledge/lock_key,
		/datum/eldritch_knowledge/lock_mark,
		/datum/eldritch_knowledge/spell/lock_release,
		/datum/eldritch_knowledge/lock_hinges,
		/datum/eldritch_knowledge/spell/lock_court,
		/datum/eldritch_knowledge/final_eldritch/lock_final,
	)

/datum/eldritch_knowledge/base_lock
	name = "Тайна привратника"
	summary = "Печати-преграды за ключи, а Хватка в «Помощи» по шлюзу делает его вашим порогом."
	details = list(
		"Нож и лом на руне дают клинок-ключ, он же работает как лом.",
		"«Запечатать проход» за 1 ключ ставит печать на свободный пол в 5 клетках, даже под человеком; она стоит 30 секунд.",
		"Держится до 4 печатей; вы, слуги Мансуса и защищённые от магии проходите сквозь них.",
		"Хватка в «Помощи» по шлюзу помечает его порогом: до 4 (с Отмычкой 6), новый вытесняет старый; новый отдел - шаг дела.",
		"Осмотрев порог, экипаж может заметить, что замок щёлкает сам по себе; нулевой жезл снимает пометку.",
		"Пороги - выходы из изнанки; готовую цель у порога или шкафа, открытого Ладонью, сердце уводит за дверь.",
	)
	role = HERETIC_ROLE_CRAFT
	gain_text = "Любая стена однажды была дверью. Любая дверь помнит свой ключ."
	route = PATH_LOCK
	required_atoms = list(/obj/item/kitchen/knife, /obj/item/crowbar)
	result_atoms = list(/obj/item/melee/sickly_blade/lock)
	combat_resource = 2
	combat_resource_max = 4
	combat_resource_name = "Ключи"
	resource_rules = list(
		"Начальный запас 2 из 4 ключей, после вознесения до 6.",
		"Взрыв Метки Замка клинком даёт 1 ключ.",
		"Открытая ладонь даёт 1 ключ за вскрытый замок, консоль или мех и за запертый шлюз, раз в 20 секунд.",
		"Печать стоит 1 ключ; снятая своей рукой в «Помощи» она возвращает его, бесплатные печати - нет.",
		"Замкнутый двор стоит 2 ключа, переход ритуальным ключом между порогами - 1.",
		"При пустом запасе ритуальный ключ в руке даёт 1 ключ за 8 ушибов, раз в 30 секунд.",
	)
	grasp_visual = /obj/effect/temp_visual/heretic_lock
	grasp_sound = 'modular_bluemoon/sound/heretic/lock_knock.ogg'
	grasp_catchphrase = "SPY'NA UZ'SIDARO"
	var/mob/living/lock_body
	var/list/seals = list()
	var/list/marks = list()
	/// Шкафы, открытые Ладонью: шкаф -> world.time, до которого он дверь захвата.
	var/list/obj/structure/closet/own_closets = list()
	var/hinge_delay = HERETIC_LOCK_HINGE_DELAY
	var/obj/effect/proc_holder/spell/pointed/heretic_lock/seal/seal_spell
	var/ascension_active = FALSE
	var/court_busy = FALSE
	var/court_generation = 0
	/// Шлюзы, закрытые хваткой: шлюз -> таймер снятия болтов.
	var/list/grasp_bolts = list()
	/// Шлюзы-пороги ремесла, старейший первым.
	var/list/obj/machinery/door/airlock/marked_doors = list()
	var/list/datum/status_effect/heretic_lock_shackles/shackles = list()
	var/lock_failure
	COOLDOWN_DECLARE(hinge_swing)

/datum/eldritch_knowledge/base_lock/on_body_gain(mob/living/user)
	if(!user?.mind || lock_body == user)
		return
	if(lock_body)
		on_body_lose(lock_body)
	lock_body = user
	RegisterSignal(user, COMSIG_PARENT_QDELETING, PROC_REF(on_body_deleted))
	RegisterSignal(user, COMSIG_MOVABLE_BUMP, PROC_REF(on_body_bump))
	seal_spell = new
	user.mind.AddSpell(seal_spell)

/datum/eldritch_knowledge/base_lock/on_body_lose(mob/living/user)
	if(lock_body)
		UnregisterSignal(lock_body, list(COMSIG_PARENT_QDELETING, COMSIG_MOVABLE_BUMP))
	lock_body = null
	QDEL_NULL(seal_spell)
	clear_lock_effects()

/datum/eldritch_knowledge/base_lock/on_death(mob/user)
	clear_lock_effects()

/datum/eldritch_knowledge/base_lock/Destroy()
	on_body_lose(lock_body)
	for(var/obj/machinery/door/airlock/door as anything in grasp_bolts.Copy())
		release_grasp_bolt(door)
	for(var/obj/machinery/door/airlock/door as anything in marked_doors.Copy())
		unmark_door(door)
	for(var/obj/structure/closet/closet as anything in own_closets.Copy())
		forget_closet(closet)
	return ..()

/datum/eldritch_knowledge/base_lock/proc/on_body_deleted(datum/source)
	SIGNAL_HANDLER
	on_body_lose(lock_body)

/datum/eldritch_knowledge/base_lock/proc/clear_lock_effects()
	court_generation++
	court_busy = FALSE
	for(var/obj/structure/heretic_lock_seal/seal as anything in seals.Copy())
		qdel(seal)
	for(var/datum/status_effect/eldritch/lock/mark as anything in marks.Copy())
		qdel(mark)
	for(var/datum/status_effect/heretic_lock_shackles/hold as anything in shackles.Copy())
		qdel(hold)
	seals.Cut()
	marks.Cut()

/datum/eldritch_knowledge/base_lock/get_combat_resource_data()
	var/list/data = ..()
	var/list/mode = grasp_mode()
	data["name"] = "Ключи: [mode[1]]"
	return data

/datum/eldritch_knowledge/base_lock/combat_resource_state()
	var/list/mode = grasp_mode()
	return "Порогов: [length(marked_doors)] из [door_limit()]. [mode[2]]"

/datum/eldritch_knowledge/base_lock/proc/door_limit()
	return subpath_is(HERETIC_SUBPATH_LOCK_PICK) ? HERETIC_LOCK_PICK_DOOR_LIMIT : HERETIC_LOCK_DOOR_LIMIT

/datum/eldritch_knowledge/base_lock/proc/harvest_cooldown()
	return subpath_is(HERETIC_SUBPATH_LOCK_PICK) ? HERETIC_LOCK_PICK_HARVEST_COOLDOWN : HERETIC_LOCK_HARVEST_COOLDOWN

/datum/eldritch_knowledge/base_lock/proc/console_time()
	return subpath_is(HERETIC_SUBPATH_LOCK_PICK) ? HERETIC_LOCK_PICK_CONSOLE_TIME : HERETIC_LOCK_CONSOLE_TIME

/datum/eldritch_knowledge/base_lock/proc/room_bolt_time()
	return subpath_is(HERETIC_SUBPATH_LOCK_BOLT) ? HERETIC_LOCK_BOLT_ROOM_TIME : HERETIC_LOCK_ROOM_BOLT_TIME

/datum/eldritch_knowledge/base_lock/proc/shackles_cooldown()
	return subpath_is(HERETIC_SUBPATH_LOCK_BOLT) ? HERETIC_LOCK_BOLT_SHACKLES_COOLDOWN : HERETIC_LOCK_SHACKLES_COOLDOWN

/datum/eldritch_knowledge/base_lock/proc/seal_cooldown()
	return subpath_is(HERETIC_SUBPATH_LOCK_GATE) ? HERETIC_LOCK_GATE_SEAL_COOLDOWN : 8 SECONDS

/datum/eldritch_knowledge/base_lock/proc/release_damage()
	if(ascension_active)
		return 45
	return subpath_is(HERETIC_SUBPATH_LOCK_GATE) ? HERETIC_LOCK_GATE_RELEASE_DAMAGE : 30

/// Отмычка водит ключ и к порогу на другом этаже станции; иначе порог на том же уровне в HERETIC_LOCK_DOOR_PASSAGE_RANGE клетках.
/datum/eldritch_knowledge/base_lock/proc/threshold_reaches(turf/origin, turf/landing)
	if(!origin || !landing)
		return FALSE
	if(origin.z == landing.z)
		return get_dist(origin, landing) <= HERETIC_LOCK_DOOR_PASSAGE_RANGE
	return subpath_is(HERETIC_SUBPATH_LOCK_PICK) && is_station_level(origin.z) && is_station_level(landing.z)

/// Что сделает Хватка в текущем намерении: короткая подпись значка и полная строка.
/datum/eldritch_knowledge/base_lock/proc/grasp_mode()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(lock_body)
	var/palm = heretic?.get_knowledge(/datum/eldritch_knowledge/lock_grasp)
	switch(lock_body?.a_intent)
		if(INTENT_HELP)
			return list("порог", "Хватка в «Помощи»: шлюз станет вашим порогом[palm ? ", шкаф откроется" : ""].")
		if(INTENT_DISARM)
			if(palm)
				return list("отпереть, обокрасть", "Хватка в «Обезоружить»: откроет шлюз, шкаф, консоль или мех, а у человека вынет вещь из рюкзака.")
		if(INTENT_GRAB)
			if(palm)
				return list("отпереть", "Хватка в «Захвате»: откроет шлюз, шкаф, консоль или мех.")
		if(INTENT_HARM)
			if(palm)
				return list("запереть", "Хватка во «Вреде»: опустит болты закрытого шлюза на [HERETIC_LOCK_GRASP_BOLT_TIME / (1 SECONDS)] секунд.")
	return list("удар", "Хватка в этом намерении только бьёт; в «Помощи» шлюз станет порогом.")

/datum/eldritch_knowledge/base_lock/on_life(mob/user)
	if(user && user == lock_body)
		var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
		heretic?.update_combat_resource_alert(FALSE, user)

/datum/eldritch_knowledge/base_lock/on_mansus_grasp(atom/target, mob/user, proximity_flag, click_parameters)
	grasp_failure_reason = null
	if(!proximity_flag || user.a_intent != INTENT_HELP || !istype(target, /obj/machinery/door/airlock))
		return FALSE
	return mark_door(user, target)

/datum/eldritch_knowledge/base_lock/proc/mark_door(mob/living/user, obj/machinery/door/airlock/door)
	grasp_failure_reason = null
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!heretic || !valid_user(user) || !istype(door) || QDELETED(door) || !isturf(door.loc))
		return FALSE
	if(door.GetComponent(/datum/component/heretic_craft))
		grasp_failure_reason = (door in marked_doors) ? "Этот шлюз уже ваш порог: выберите другой." : "На этом шлюзе уже лежит чужое ремесло."
		return FALSE
	if(door.resistance_flags & INDESTRUCTIBLE)
		grasp_failure_reason = "Этот шлюз не поддаётся ни одному ключу."
		return FALSE
	var/key = heretic.deed_key_for(door)
	var/counts_for_deed = is_station_level(door.z)
	if(counts_for_deed)
		grasp_failure_reason = heretic.deed_wait_reason(key)
		if(grasp_failure_reason)
			return FALSE
	var/limit = door_limit()
	while(length(marked_doors) >= limit)
		var/obj/machinery/door/airlock/oldest = marked_doors[1]
		log_game("[key_name(user)] теряет порог Замка на [oldest] в [AREACOORD(oldest)]: его вытеснил новый.")
		unmark_door(oldest)
	door.AddComponent(/datum/component/heretic_craft, src, HERETIC_LOCK_DOOR_CRAFT, HERETIC_LOCK_DOOR_CLUE)
	marked_doors += door
	RegisterSignal(door, COMSIG_ATOM_ITEM_INTERACTION, PROC_REF(on_door_tool))
	heretic_lock_click_fx(door)
	playsound(door, heretic_lock_sound("threshold"), 35, TRUE, SILENCED_SOUND_EXTRARANGE)
	to_chat(user, span_eldritch("[door] теперь ваш порог: [get_area_name(door, TRUE)]. Порогов: [length(marked_doors)] из [limit]."))
	log_game("[key_name(user)] помечает [door] порогом Замка в [AREACOORD(door)].")
	if(counts_for_deed)
		heretic.advance_deed(key, door)
	notify_resource_changed()
	return TRUE

/datum/eldritch_knowledge/base_lock/proc/unmark_door(obj/machinery/door/airlock/door)
	if(!(door in marked_doors))
		return
	marked_doors -= door
	UnregisterSignal(door, COMSIG_ATOM_ITEM_INTERACTION)
	qdel(heretic_craft_on(door, HERETIC_LOCK_DOOR_CRAFT))
	notify_resource_changed()

/datum/eldritch_knowledge/base_lock/on_craft_removed(atom/crafted, craft_id)
	if(craft_id == HERETIC_LOCK_DOOR_CRAFT)
		unmark_door(crafted)

/// Не во вреде шлюз открывается от любого предмета раньше, чем жезл дойдёт до attackby ремесла.
/datum/eldritch_knowledge/base_lock/proc/on_door_tool(obj/machinery/door/airlock/source, mob/living/user, obj/item/tool, params)
	SIGNAL_HANDLER
	var/datum/component/heretic_craft/craft = heretic_craft_on(source, HERETIC_LOCK_DOOR_CRAFT)
	if(!craft || !istype(tool, /obj/item/nullrod))
		return NONE
	craft.on_attackby(source, tool, user)
	return TOOL_ACT_MELEE_CHAIN_BLOCKING

/datum/eldritch_knowledge/base_lock/proc/door_exits(mob/living/user, obj/machinery/door/airlock/entry)
	. = list()
	var/turf/origin = get_turf(user)
	for(var/obj/machinery/door/airlock/door as anything in marked_doors)
		if(door != entry && threshold_reaches(origin, get_turf(door)) && !door.welded && !door.locked)
			. += door

/datum/eldritch_knowledge/base_lock/pocket_exits(mob/living/user)
	. = list()
	for(var/obj/machinery/door/airlock/door as anything in marked_doors)
		if(!door.welded && !door.locked)
			heretic_add_pocket_exit(., "Порог - [get_area_name(door, TRUE)]", get_turf(door))

/datum/eldritch_knowledge/base_lock/pocket_door(mob/living/user, mob/living/victim)
	var/atom/door = holding_door(user, victim)
	if(!door)
		return null
	var/text = istype(door, /obj/structure/closet) ? "Дверца [door] распахивается не внутрь, а в темноту за спиной [victim]." : "Замок ближнего шлюза щёлкает, и за спиной [victim] открывается дверь, которой здесь не было."
	return list("name" = "за дверь", "text" = text, "time" = HERETIC_POCKET_PULL_TIME, "check" = CALLBACK(src, PROC_REF(door_holds), user, victim))

/datum/eldritch_knowledge/base_lock/proc/door_holds(mob/living/user, mob/living/victim)
	return !isnull(holding_door(user, victim))

/// Свой порог или шкаф, открытый Ладонью, вплотную к цели в своих наручниках или готовой; еретик рядом с ней.
/datum/eldritch_knowledge/base_lock/proc/holding_door(mob/living/user, mob/living/victim)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!valid_user(user) || QDELETED(victim) || !isturf(victim.loc) || victim.z != user.z || get_dist(user, victim) > 1)
		return null
	if(!shackled_by(victim) && !heretic.hunt_target_ready(victim))
		return null
	for(var/obj/machinery/door/airlock/door as anything in marked_doors)
		if(door.z == victim.z && get_dist(door, victim) <= 1)
			return door
	for(var/obj/structure/closet/closet as anything in own_closets.Copy())
		if(own_closets[closet] < world.time)
			forget_closet(closet)
		else if(isturf(closet.loc) && closet.z == victim.z && get_dist(closet, victim) <= 1)
			return closet
	return null

/datum/eldritch_knowledge/base_lock/proc/remember_closet(obj/structure/closet/closet)
	if(!(closet in own_closets))
		RegisterSignal(closet, COMSIG_PARENT_QDELETING, PROC_REF(on_closet_deleted))
	own_closets[closet] = world.time + HERETIC_LOCK_CLOSET_DOOR_TIME

/datum/eldritch_knowledge/base_lock/proc/forget_closet(obj/structure/closet/closet)
	own_closets -= closet
	UnregisterSignal(closet, COMSIG_PARENT_QDELETING)

/datum/eldritch_knowledge/base_lock/proc/on_closet_deleted(obj/structure/closet/source)
	SIGNAL_HANDLER
	forget_closet(source)

/datum/eldritch_knowledge/base_lock/proc/shackled_by(mob/living/victim)
	for(var/datum/status_effect/heretic_lock_shackles/hold as anything in shackles)
		if(hold.owner == victim)
			return TRUE
	return FALSE

/// Цель охоты этого еретика замок держит долго, любого другого - коротко.
/datum/eldritch_knowledge/base_lock/proc/shackles_long(mob/living/victim)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(lock_body)
	return victim?.mind && victim.mind == heretic?.hunt_target

/datum/eldritch_knowledge/base_lock/proc/held_by_seals(mob/living/victim)
	var/turf/place = get_turf(victim)
	for(var/obj/structure/heretic_lock_seal/seal as anything in seals)
		if(seal.loc == place)
			return TRUE
		var/turf/center = seal.court_center
		if(center && center.z == place.z && get_dist(center, place) < seal.court_radius)
			return TRUE
	return FALSE

/datum/eldritch_knowledge/base_lock/proc/shackles_block_reason(mob/living/user, atom/target, check_ready = TRUE)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/required = heretic?.get_knowledge(/datum/eldritch_knowledge/spell/lock_shackles)
	if(!user || user != lock_body || heretic?.selected_path != PATH_LOCK || heretic.role_removed || QDELETED(required))
		return "Способность недоступна вашему пути или текущему телу."
	var/reason = heretic_capture_block_reason(user, target, HERETIC_LOCK_CAPTURE)
	if(reason)
		return reason
	if(!valid_user(user))
		return "Вы не можете действовать: дождитесь окончания оглушения и выйдите на пол."
	if(!iscarbon(target))
		return "Призрачный замок смыкается только на руках гуманоида."
	var/mob/living/carbon/victim = target
	if(victim.handcuffed)
		return "Цель уже в наручниках."
	if(victim.get_num_arms(FALSE) < 2 && !victim.get_arm_ignore())
		return "У цели нет двух рук: замку не за что взяться."
	if(!isturf(victim.loc) || victim.z != user.z || get_dist(user, victim) > HERETIC_LOCK_SHACKLES_RANGE || !can_see(user, victim, HERETIC_LOCK_SHACKLES_RANGE))
		return "Цель должна стоять на полу у вас на виду не дальше 3 клеток."
	if(check_ready && !heretic_capture_downed(victim) && !held_by_seals(victim))
		return "Замок смыкается только на сбитой с ног или обессиленной цели либо на цели в клетке вашей печати или внутри вашего Замкнутого двора. Сон и добровольный отдых не в счёт."
	return null

/datum/eldritch_knowledge/base_lock/proc/shackle(mob/living/user, mob/living/victim, obj/effect/proc_holder/spell/spell)
	lock_failure = shackles_block_reason(user, victim)
	if(lock_failure)
		return FALSE
	var/turf/place = get_turf(victim)
	new /obj/effect/temp_visual/heretic_lock/snap(place)
	addtimer(CALLBACK(src, PROC_REF(seal_shackles), user, victim, place, court_generation, spell ? WEAKREF(spell) : null), HERETIC_LOCK_SHACKLES_TELEGRAPH)
	user.visible_message(span_danger("Вокруг запястий [victim] проступает золотой замок!"), span_notice("Замок смыкается на руках [victim]."))
	playsound(place, heretic_lock_sound("shackle"), 45, TRUE)
	return TRUE

/datum/eldritch_knowledge/base_lock/proc/seal_shackles(mob/living/user, mob/living/victim, turf/place, generation, datum/weakref/spell_ref)
	if(QDELETED(src) || QDELETED(user) || generation != court_generation)
		return FALSE
	if(QDELETED(victim) || victim.loc != place)
		return shackles_fizzled(user, spell_ref, "Цель ушла из-под замка, и он рассыпался.")
	var/reason = shackles_block_reason(user, victim, check_ready = FALSE)
	if(reason)
		return shackles_fizzled(user, spell_ref, "Замок рассыпался: [reason]")
	var/datum/status_effect/heretic_lock_shackles/hold = victim.apply_status_effect(/datum/status_effect/heretic_lock_shackles, src)
	if(!hold || QDELETED(hold))
		return shackles_fizzled(user, spell_ref, "Замок рассыпался: сковать цель не вышло.")
	log_combat(user, victim, "сковывает призрачными наручниками")
	return TRUE

/datum/eldritch_knowledge/base_lock/proc/shackles_fizzled(mob/living/user, datum/weakref/spell_ref, reason)
	var/obj/effect/proc_holder/spell/spell = spell_ref?.resolve()
	if(spell)
		spell.heretic_revert_cast(user, "[reason] Перезарядка возвращена.")
	else
		to_chat(user, span_warning(reason))
	return FALSE

/datum/eldritch_knowledge/base_lock/proc/valid_threshold_door(obj/machinery/door/airlock/door)
	return istype(door) && !QDELETED(door) && isturf(door.loc) && !door.welded && !door.operating && !(door.resistance_flags & INDESTRUCTIBLE)

/datum/eldritch_knowledge/base_lock/proc/keeper_area_open(turf/place)
	var/area/place_area = get_area(place)
	if(!place_area || (place_area.area_flags & NOTELEPORT) || istype(place_area, /area/centcom) || istype(place_area, /area/shuttle/transit))
		return FALSE
	if(!istype(place_area, /area/shuttle))
		return TRUE
	var/obj/docking_port/mobile/shuttle = SSshuttle.get_containing_shuttle(place)
	return !istype(shuttle?.get_docked(), /obj/docking_port/stationary/transit)

/datum/eldritch_knowledge/base_lock/proc/valid_keeper_door(obj/machinery/door/airlock/door)
	return istype(door) && !QDELETED(door) && isturf(door.loc) && !door.welded && !(door.machine_stat & BROKEN) && !(door.resistance_flags & INDESTRUCTIBLE) && keeper_area_open(door.loc)

/datum/eldritch_knowledge/base_lock/proc/keeper_entry(mob/living/user)
	if(!ascension_active || !valid_user(user) || !keeper_area_open(user.loc))
		return null
	for(var/obj/machinery/door/airlock/door in range(1, user))
		if(valid_keeper_door(door) && (door.loc == user.loc || user.Adjacent(door)))
			return door
	return null

/// Подпись -> шлюз, ближние первыми; вторая створка того же проёма не повторяется.
/datum/eldritch_knowledge/base_lock/proc/keeper_destinations(mob/living/user, range = HERETIC_LOCK_KEEPER_RANGE)
	var/list/destinations = list()
	if(!keeper_entry(user))
		return destinations
	var/turf/origin = get_turf(user)
	var/list/by_distance = new /list(range)
	for(var/obj/machinery/door/airlock/door in GLOB.airlocks)
		if(door.z != origin.z)
			continue
		var/distance = get_dist(origin, door)
		if(distance < HERETIC_LOCK_KEEPER_MIN_DISTANCE || distance > range || !valid_keeper_door(door))
			continue
		LAZYADD(by_distance[distance], door)
	var/list/chosen = list()
	for(var/list/bucket as anything in by_distance)
		for(var/obj/machinery/door/airlock/door as anything in bucket)
			var/twin = FALSE
			for(var/obj/machinery/door/airlock/other as anything in chosen)
				if(get_dist(door, other) <= 1)
					twin = TRUE
					break
			if(twin)
				continue
			chosen += door
			var/label = "[get_area_name(door, TRUE)] - [dir2text_ru(get_dir(origin, door))], [get_dist(origin, door)] кл."
			var/unique_label = label
			var/copy = 1
			while(destinations[unique_label])
				copy++
				unique_label = "[label] ([copy])"
			destinations[unique_label] = door
	return destinations

/datum/eldritch_knowledge/base_lock/proc/can_keeper_travel(mob/living/user, obj/machinery/door/airlock/exit)
	return valid_keeper_door(exit) && exit.z == user.z && exit.loc != user.loc && get_dist(user, exit) <= HERETIC_LOCK_KEEPER_RANGE && keeper_entry(user)

/datum/eldritch_knowledge/base_lock/proc/keeper_travel(mob/living/user, obj/machinery/door/airlock/exit, channel = HERETIC_LOCK_KEEPER_CHANNEL)
	if(!can_keeper_travel(user, exit))
		return FALSE
	var/obj/machinery/door/airlock/entry = keeper_entry(user)
	var/obj/effect/temp_visual/heretic_lock_portal/entry_portal = new(get_turf(entry || user))
	var/obj/effect/temp_visual/heretic_lock_portal/exit_portal = new(get_turf(exit))
	var/obj/effect/temp_visual/heretic_vfx/thread/thread = heretic_vfx_thread(entry_portal, exit_portal, heretic_path_ink(PATH_LOCK), HERETIC_LOCK_PORTAL_FAILSAFE)
	thread?.grow(max(channel, HERETIC_LOCK_PORTAL_OPEN))
	playsound(exit, heretic_lock_sound("turn"), 50, TRUE)
	user.visible_message(span_warning("[user] поворачивает невидимый ключ в шлюзе. В другом шлюзе неподалёку вспыхивает золотая скважина!"))
	var/travelled = FALSE
	if(!channel || do_after(user, channel, target = user, extra_checks = CALLBACK(src, PROC_REF(can_keeper_travel), user, exit)))
		travelled = keeper_teleport(user, exit)
	entry_portal.close(travelled)
	exit_portal.close(travelled)
	if(travelled)
		thread?.snap(HERETIC_LOCK_THREAD_SNAP)
	else
		thread?.fizzle(HERETIC_LOCK_THREAD_SNAP)
	return travelled

/datum/eldritch_knowledge/base_lock/proc/keeper_teleport(mob/living/user, obj/machinery/door/airlock/exit)
	if(!can_keeper_travel(user, exit))
		return FALSE
	var/turf/origin = get_turf(user)
	var/turf/landing = get_turf(exit)
	if(!do_teleport(user, landing, channel = TELEPORT_CHANNEL_MAGIC) || get_turf(user) != landing)
		return FALSE
	keeper_passage_fx(user, origin, landing)
	log_game("[key_name(user)] проходит Ключником из [AREACOORD(origin)] в [AREACOORD(landing)].")
	return TRUE

/// Ключник: герой рассыпается ключами у входа, искры летят по нити, у выхода он собирается из золота.
/datum/eldritch_knowledge/base_lock/proc/keeper_passage_fx(mob/living/user, turf/origin, turf/landing)
	var/ink = heretic_path_ink(PATH_LOCK)
	var/list/tint = heretic_vfx_ink_tint(ink)
	var/obj/effect/temp_visual/heretic_vfx/ghost/dissolve = heretic_vfx_ghost(user, origin, tint, HERETIC_LOCK_DISSOLVE_TIME, TRUE)
	if(dissolve)
		var/matrix/stretched = matrix(dissolve.transform)
		stretched.Scale(HERETIC_LOCK_DISSOLVE_SQUEEZE, HERETIC_LOCK_DISSOLVE_STRETCH)
		animate(dissolve, transform = stretched, alpha = 0, pixel_y = dissolve.pixel_y + HERETIC_LOCK_DISSOLVE_RISE, time = HERETIC_LOCK_DISSOLVE_TIME, easing = QUAD_EASING | EASE_IN)
	heretic_vfx_burst(origin, /particles/heretic_ascension/lock)
	heretic_vfx_stream(origin, landing, /particles/heretic_ascension/lock/passage, HERETIC_LOCK_STREAM_TIME)
	var/obj/effect/temp_visual/heretic_vfx/ghost/reform = heretic_vfx_ghost(user, landing, tint, HERETIC_LOCK_REFORM_TIME, TRUE)
	if(reform)
		var/matrix/natural = matrix(reform.transform)
		var/matrix/spread = matrix(natural)
		spread.Scale(HERETIC_LOCK_REFORM_WIDE, HERETIC_LOCK_REFORM_FLAT)
		reform.transform = spread
		reform.alpha = 0
		animate(reform, transform = natural, alpha = reform.model_share(HERETIC_LOCK_GHOST_ALPHA), time = HERETIC_LOCK_REFORM_TIME / 2, easing = CUBIC_EASING | EASE_OUT)
		animate(alpha = 0, time = HERETIC_LOCK_REFORM_TIME / 2, easing = SINE_EASING | EASE_IN)
	heretic_vfx_converge(landing, /particles/heretic_ascension/lock/passage, HERETIC_LOCK_REFORM_RADIUS, HERETIC_LOCK_REFORM_TIME, HERETIC_LOCK_STREAM_TIME, HERETIC_LOCK_REFORM_ARMS, HERETIC_LOCK_REFORM_SWIRL)
	heretic_vfx_pulse(user, ink, 2, HERETIC_LOCK_REFORM_TIME)
	heretic_vfx_flash(landing, ink, HERETIC_LOCK_ARRIVAL_FLASH_RANGE, HERETIC_LOCK_ARRIVAL_FLASH_POWER, HERETIC_LOCK_ARRIVAL_FLASH_TIME)
	playsound(landing, heretic_lock_sound("arrive"), 50, TRUE)

/// Звук события Замка; у частых событий несколько вариантов.
/proc/heretic_lock_sound(kind)
	var/static/list/sounds = list(
		"threshold" = list('modular_bluemoon/sound/heretic/lock_threshold_1.ogg', 'modular_bluemoon/sound/heretic/lock_threshold_2.ogg', 'modular_bluemoon/sound/heretic/lock_threshold_3.ogg'),
		"seal" = list('modular_bluemoon/sound/heretic/lock_seal_1.ogg', 'modular_bluemoon/sound/heretic/lock_seal_2.ogg', 'modular_bluemoon/sound/heretic/lock_seal_3.ogg'),
		"unlock" = list('modular_bluemoon/sound/heretic/lock_unlock_1.ogg', 'modular_bluemoon/sound/heretic/lock_unlock_2.ogg'),
		"strike" = list('modular_bluemoon/sound/heretic/lock_strike_1.ogg', 'modular_bluemoon/sound/heretic/lock_strike_2.ogg'),
		"shackle" = list('modular_bluemoon/sound/heretic/lock_shackle_1.ogg', 'modular_bluemoon/sound/heretic/lock_shackle_2.ogg'),
		"ratchet" = list('modular_bluemoon/sound/heretic/lock_ratchet.ogg'),
		"turn" = list('modular_bluemoon/sound/heretic/lock_turn.ogg'),
		"arrive" = list('modular_bluemoon/sound/heretic/lock_arrive.ogg'),
		"room" = list('modular_bluemoon/sound/heretic/lock_room.ogg'),
	)
	return pick(sounds[kind])

/// Замок-глиф щёлкает над запертым шлюзом, из-под дужки брызжут золотые искры.
/proc/heretic_lock_click_fx(atom/door)
	var/turf/place = get_turf(door)
	if(!place)
		return
	new /obj/effect/temp_visual/heretic_lock_click(place)
	heretic_vfx_burst(place, /particles/heretic_ascension/lock/click, HERETIC_VFX_BURST_TIME / 2)

/// Скважина-портал Ключника: зубчатое колесо щёлкает по зубцу вокруг дышащей скважины; сходится поворотом ключа или гаснет.
/obj/effect/temp_visual/heretic_lock_portal
	icon = 'modular_bluemoon/icons/effects/heretic_vfx.dmi'
	icon_state = "lock_portal_core"
	layer = ABOVE_OBJ_LAYER
	randomdir = FALSE
	duration = HERETIC_LOCK_PORTAL_FAILSAFE
	var/obj/effect/abstract/heretic_lock_portal_ring/ring
	var/closing = FALSE

/obj/effect/temp_visual/heretic_lock_portal/Initialize(mapload)
	. = ..()
	add_overlay(emissive_appearance(icon, icon_state, offset_spokesman = src))
	ring = new(null)
	add_vis_on_floor(ring)
	transform = matrix(HERETIC_LOCK_PORTAL_START, 0, 0, 0, HERETIC_LOCK_PORTAL_START, 0)
	alpha = 0
	animate(src, transform = matrix(), alpha = 255, time = HERETIC_LOCK_PORTAL_OPEN, easing = BACK_EASING | EASE_OUT)
	set_light(HERETIC_LOCK_PORTAL_LIGHT_RANGE, HERETIC_LOCK_PORTAL_LIGHT_POWER, heretic_path_ink(PATH_LOCK))

/obj/effect/temp_visual/heretic_lock_portal/proc/close(unlocked)
	if(closing || QDELETED(src))
		return
	closing = TRUE
	deltimer(timerid)
	timerid = QDEL_IN_STOPPABLE(src, HERETIC_LOCK_PORTAL_CLOSE)
	if(!unlocked)
		animate(src, alpha = 0, time = HERETIC_LOCK_PORTAL_CLOSE, easing = SINE_EASING | EASE_IN)
		return
	animate(src, transform = matrix(HERETIC_LOCK_PORTAL_FLARE, 0, 0, 0, HERETIC_LOCK_PORTAL_FLARE, 0), time = HERETIC_LOCK_PORTAL_CLOSE * HERETIC_LOCK_PORTAL_FLARE_SHARE, easing = CUBIC_EASING | EASE_OUT)
	animate(transform = matrix(HERETIC_LOCK_PORTAL_START, 0, 0, 0, HERETIC_LOCK_PORTAL_START, 0), alpha = 0, time = HERETIC_LOCK_PORTAL_CLOSE * (1 - HERETIC_LOCK_PORTAL_FLARE_SHARE), easing = QUAD_EASING | EASE_IN)

/obj/effect/temp_visual/heretic_lock_portal/Destroy()
	vis_contents -= ring
	QDEL_NULL(ring)
	return ..()

/// Колесо вокруг скважины: щелчок по зубцу нарисован кадрами стейта.
/obj/effect/abstract/heretic_lock_portal_ring
	icon = 'modular_bluemoon/icons/effects/heretic_vfx.dmi'
	icon_state = "lock_portal"
	layer = FLOAT_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	vis_flags = VIS_INHERIT_PLANE

/obj/effect/abstract/heretic_lock_portal_ring/Initialize(mapload)
	. = ..()
	add_floor_overlay(emissive_appearance(icon, icon_state, offset_spokesman = src))

/// Замок: ключи и искры переходящего героя, быстрые и без разлёта.
/particles/heretic_ascension/lock/passage
	count = 20
	spawning = 8
	position = generator("circle", 0, 6)
	velocity = generator("circle", 0, 1)
	gravity = list(0, 0)
	friction = 0
	lifespan = 0.4 SECONDS
	fade = 0.15 SECONDS

/// Замок: короткий веер искр из-под щёлкнувшей дужки.
/particles/heretic_ascension/lock/click
	icon_state = list("gold_spark" = 1)
	count = 10
	spawning = 10
	position = generator("box", list(-6, 2, 0), list(6, 6, 0))
	velocity = generator("box", list(-3, 1, 0), list(3, 4, 0))
	gravity = list(0, -0.35)
	friction = 0.08
	lifespan = 0.7 SECONDS
	fade = 0.3 SECONDS

/obj/effect/temp_visual/heretic_lock_click
	icon = 'modular_bluemoon/icons/effects/heretic_vfx.dmi'
	icon_state = "lock_click"
	randomdir = FALSE
	duration = HERETIC_LOCK_CLICK_TIME

/obj/effect/temp_visual/heretic_lock_click/Initialize(mapload)
	. = ..()
	add_overlay(emissive_appearance(icon, icon_state, offset_spokesman = src))

/// Ключ Дома над героем: проворачивается по щелчку за время подготовки, затем уходит в героя или гаснет.
/obj/effect/temp_visual/heretic_lock_house_key
	icon = 'modular_bluemoon/icons/effects/heretic_vfx.dmi'
	icon_state = "lock_house_key"
	randomdir = FALSE
	duration = HERETIC_LOCK_KEY_FAILSAFE
	pixel_y = HERETIC_LOCK_KEY_HEIGHT
	var/released = FALSE
	var/static/list/turn_steps = list(0.45, -0.45, -1)

/obj/effect/temp_visual/heretic_lock_house_key/Initialize(mapload)
	. = ..()
	add_overlay(emissive_appearance(icon, icon_state, offset_spokesman = src))
	alpha = 0
	transform = matrix(HERETIC_LOCK_KEY_START, 0, 0, 0, HERETIC_LOCK_KEY_START, 0)
	animate(src, alpha = 255, transform = matrix(), time = HERETIC_LOCK_KEY_APPEAR, easing = BACK_EASING | EASE_OUT)
	var/matrix/held = matrix()
	for(var/width_share in turn_steps)
		animate(transform = held, time = HERETIC_LOCK_KEY_HOLD)
		var/matrix/turned = matrix(width_share, 0, 0, 0, 1, 0)
		animate(transform = turned, time = HERETIC_LOCK_PORTAL_CLICK, easing = BACK_EASING | EASE_OUT, flags = ANIMATION_LINEAR_TRANSFORM)
		held = turned

/obj/effect/temp_visual/heretic_lock_house_key/proc/release(unlocked)
	if(released || QDELETED(src))
		return
	released = TRUE
	deltimer(timerid)
	timerid = QDEL_IN_STOPPABLE(src, HERETIC_LOCK_KEY_RELEASE)
	if(!unlocked)
		animate(src, alpha = 0, time = HERETIC_LOCK_KEY_RELEASE, easing = SINE_EASING | EASE_IN)
		return
	animate(src, transform = matrix(), time = HERETIC_LOCK_PORTAL_CLICK, easing = BACK_EASING | EASE_OUT, flags = ANIMATION_LINEAR_TRANSFORM)
	animate(pixel_y = HERETIC_LOCK_KEY_SINK, transform = matrix(HERETIC_LOCK_KEY_SINK_SCALE, 0, 0, 0, HERETIC_LOCK_KEY_SINK_SCALE, 0), alpha = 0, time = HERETIC_LOCK_KEY_RELEASE - HERETIC_LOCK_PORTAL_CLICK, easing = QUAD_EASING | EASE_IN)

/// Ключник: шлюз за спиной вознёсшегося закрывается и опускает болты.
/datum/component/heretic_lock_keeper
	dupe_mode = COMPONENT_DUPE_UNIQUE
	/// Шлюз -> таймер подъёма; запись снимается, как только болты поднимает кто угодно.
	var/list/obj/machinery/door/airlock/bolted = list()

/datum/component/heretic_lock_keeper/Initialize()
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE

/datum/component/heretic_lock_keeper/RegisterWithParent()
	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	RegisterSignal(parent, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine))

/datum/component/heretic_lock_keeper/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_MOVABLE_MOVED, COMSIG_PARENT_EXAMINE))

/datum/component/heretic_lock_keeper/Destroy()
	for(var/obj/machinery/door/airlock/door as anything in bolted.Copy())
		release_bolt(door)
	return ..()

/// Закрытие отложено: иначе шлюз захлопнется перед тем, кого герой тащит за собой.
/datum/component/heretic_lock_keeper/proc/on_moved(mob/living/source, atom/old_loc, dir, forced)
	SIGNAL_HANDLER
	if(!isturf(old_loc) || old_loc == source.loc)
		return
	var/obj/machinery/door/airlock/door = locate() in old_loc
	if(door)
		addtimer(CALLBACK(src, PROC_REF(seal_behind), door), HERETIC_LOCK_KEEPER_SEAL_DELAY)

/datum/component/heretic_lock_keeper/proc/can_seal(obj/machinery/door/airlock/door)
	return !QDELETED(src) && !QDELETED(door) && isturf(door.loc) && door.hasPower() && !door.locked && !door.welded && !(door.resistance_flags & INDESTRUCTIBLE) && !(locate(/mob/living) in door.loc)

/datum/component/heretic_lock_keeper/proc/seal_behind(obj/machinery/door/airlock/door)
	if(!can_seal(door))
		return FALSE
	var/give_up_at = world.time + HERETIC_LOCK_KEEPER_CLOSE_WAIT
	while(door.operating && world.time < give_up_at)
		sleep(world.tick_lag)
		if(!can_seal(door))
			return FALSE
	if(!door.density && !door.close(TRUE))
		return FALSE
	if(!can_seal(door) || !door.density)
		return FALSE
	if(door in bolted)
		forget_bolt(door)
	door.bolt()
	RegisterSignals(door, list(COMSIG_AIRLOCK_UNBOLTED, COMSIG_PARENT_QDELETING), PROC_REF(forget_bolt))
	bolted[door] = addtimer(CALLBACK(src, PROC_REF(release_bolt), door), HERETIC_LOCK_KEEPER_BOLT_TIME, TIMER_STOPPABLE)
	heretic_lock_click_fx(door)
	return TRUE

/datum/component/heretic_lock_keeper/proc/release_bolt(obj/machinery/door/airlock/door)
	if(!(door in bolted))
		return FALSE
	forget_bolt(door)
	if(!QDELETED(door) && door.locked)
		door.unbolt()
	return TRUE

/datum/component/heretic_lock_keeper/proc/forget_bolt(obj/machinery/door/airlock/source)
	SIGNAL_HANDLER
	deltimer(bolted[source])
	bolted -= source
	UnregisterSignal(source, list(COMSIG_AIRLOCK_UNBOLTED, COMSIG_PARENT_QDELETING))

/datum/component/heretic_lock_keeper/proc/on_examine(mob/living/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	examine_list += span_warning("Запитанные шлюзы за его спиной сами захлопываются и на 8 секунд опускают болты: поднимите их через ИИ, пульт шлюзов или мультитулом. Заваренный или сломанный шлюз ему не выход, а нулевой жезл разбивает его печати.")

/datum/eldritch_knowledge/base_lock/proc/valid_user(mob/living/user, ignore_grab = FALSE)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	return user && user == lock_body && heretic?.get_knowledge(type) == src && user.stat == CONSCIOUS && !heretic_incapacitated(user, ignore_grab) && isturf(user.loc)

/datum/eldritch_knowledge/base_lock/proc/seal_limit()
	if(ascension_active)
		return HERETIC_LOCK_ASCENDED_LIMIT
	var/datum/antagonist/heretic/heretic = IS_HERETIC(lock_body)
	return heretic?.get_knowledge(/datum/eldritch_knowledge/lock_hinges) ? HERETIC_LOCK_UPGRADED_LIMIT : HERETIC_LOCK_BASE_LIMIT

/datum/eldritch_knowledge/base_lock/proc/seal_integrity()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(lock_body)
	var/datum/eldritch_knowledge/lock_hinges/hinges = heretic?.get_knowledge(/datum/eldritch_knowledge/lock_hinges)
	return hinges ? hinges.passive_values[hinges.passive_level] : 60

/datum/eldritch_knowledge/base_lock/proc/valid_seal_turf(turf/place, mob/living/user, list/visible, distance = HERETIC_LOCK_RANGE)
	if(!valid_user(user) || !istype(place, /turf/open/floor) || place.z != user.z || get_dist(user, place) > distance)
		return FALSE
	if(!visible)
		visible = view(distance, user)
	// Печать встаёт и под стоящего: так цель оказывается «в клетке вашей печати» для Замка на руках.
	if(!(place in visible) || place.is_blocked_turf(exclude_mobs = TRUE))
		return FALSE
	for(var/obj/structure/heretic_lock_seal/seal in place)
		return FALSE
	return TRUE

/// silent - печать встаёт в ряду двора или Дома, у которых один общий звук.
/datum/eldritch_knowledge/base_lock/proc/create_seal(turf/place, mob/living/user, key_cost = 1, lifetime = HERETIC_LOCK_SEAL_LIFETIME, list/visible, distance = HERETIC_LOCK_RANGE, silent = FALSE)
	if(length(seals) >= seal_limit() || combat_resource < key_cost || !valid_seal_turf(place, user, visible, distance))
		return null
	if(key_cost && !spend_combat_resource(key_cost))
		return null
	var/obj/structure/heretic_lock_seal/seal = new(place, src, lifetime, silent)
	seal.reclaimable_key = key_cost > 0
	seals += seal
	return seal

/// Дом без стен: от героя идёт золотая волна, печати поднимаются из пола по кругу, как поворот ключа, по ним пробегает блик.
/datum/eldritch_knowledge/base_lock/proc/house_raised_fx(mob/living/user, list/positions)
	var/ink = heretic_path_ink(PATH_LOCK)
	var/turf/center = get_turf(user)
	heretic_vfx_shockwave(center, ink, HERETIC_LOCK_HOUSE_WAVE_RADIUS, HERETIC_LOCK_HOUSE_WAVE_TIME)
	heretic_vfx_burst(center, /particles/heretic_ascension/lock)
	heretic_vfx_flash(center, ink, HERETIC_LOCK_HOUSE_FLASH_RANGE, HERETIC_LOCK_HOUSE_FLASH_POWER, HERETIC_LOCK_HOUSE_FLASH_TIME)
	heretic_vfx_quake(center, HERETIC_LOCK_HOUSE_QUAKE_RADIUS, HERETIC_LOCK_HOUSE_QUAKE, HERETIC_LOCK_HOUSE_QUAKE_TIME)
	for(var/turf/place as anything in positions)
		for(var/obj/structure/heretic_lock_seal/seal in place)
			if(seal.knowledge_ref?.resolve() != src)
				continue
			var/sweep = Get_Angle(center, place) / 360
			seal.rise_from_floor(HERETIC_LOCK_HOUSE_RISE + HERETIC_LOCK_HOUSE_RISE_SWEEP * sweep)
			addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(heretic_vfx_pulse), seal, ink, 1, HERETIC_LOCK_HOUSE_GLINT_TIME), HERETIC_LOCK_HOUSE_GLINT_SWEEP * sweep)

/datum/eldritch_knowledge/base_lock/proc/can_open_lock(atom/target, mob/living/user, any_closet = FALSE)
	if(!valid_user(user) || QDELETED(target) || !isturf(target.loc) || target.z != user.z || get_dist(target, user) > HERETIC_LOCK_RANGE || !(target in view(HERETIC_LOCK_RANGE, user)))
		return FALSE
	if(istype(target, /obj/machinery/door/airlock))
		var/obj/machinery/door/airlock/door = target
		return door.density && !door.welded && !door.operating && !(door.resistance_flags & INDESTRUCTIBLE)
	if(istype(target, /obj/structure/closet))
		var/obj/structure/closet/closet = target
		return !closet.opened && (closet.locked || any_closet) && !closet.welded && !(closet.resistance_flags & INDESTRUCTIBLE)
	return FALSE

/// С harvest это Ладонь: ключ и дело за настоящий замок, а любой открытый ею шкаф на время становится дверью захвата.
/datum/eldritch_knowledge/base_lock/proc/open_lock(atom/target, mob/living/user, harvest = FALSE)
	if(!can_open_lock(target, user, any_closet = harvest))
		return FALSE
	var/generation = court_generation
	var/opened = FALSE
	var/was_locked = TRUE
	if(istype(target, /obj/machinery/door/airlock))
		var/obj/machinery/door/airlock/door = target
		var/was_bolted = door.locked
		door.unbolt()
		opened = door.open(2)
		if(!opened && was_bolted && !QDELETED(door))
			door.bolt()
	else
		var/obj/structure/closet/closet = target
		was_locked = closet.locked
		closet.locked = FALSE
		opened = closet.open(user)
		if(!QDELETED(closet))
			if(!opened)
				closet.locked = was_locked
			closet.update_icon()
	if(!opened)
		return FALSE
	if(QDELETED(src) || !valid_user(user) || generation != court_generation)
		return TRUE
	if(harvest && istype(target, /obj/structure/closet))
		remember_closet(target)
	if(harvest && was_locked)
		harvest_key()
		var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
		if(heretic)
			heretic.advance_deed(heretic.deed_key_for(target), get_turf(target), silent = TRUE)
	heretic_lock_click_fx(target)
	playsound(target, heretic_lock_sound("unlock"), 45, TRUE)
	log_game("[key_name(user)] отпирает [target] силой Замка в [AREACOORD(target)].")
	return TRUE

/datum/eldritch_knowledge/base_lock/proc/harvest_key()
	if(!COOLDOWN_FINISHED(src, resource_harvest))
		return FALSE
	gain_combat_resource()
	COOLDOWN_START(src, resource_harvest, harvest_cooldown())
	return TRUE

/datum/eldritch_knowledge/base_lock/proc/can_bolt_door(obj/machinery/door/airlock/door, mob/living/user)
	return valid_user(user) && istype(door) && !QDELETED(door) && isturf(door.loc) && user.Adjacent(door) && door.density && !door.locked && !door.welded && !door.operating && !(door.resistance_flags & INDESTRUCTIBLE)

/// Хватка на вреде запирает шлюз на 20 секунд; ключ идёт из общего с отпиранием отката.
/datum/eldritch_knowledge/base_lock/proc/bolt_door(obj/machinery/door/airlock/door, mob/living/user)
	if(!can_bolt_door(door, user) || !hold_bolts(door, HERETIC_LOCK_GRASP_BOLT_TIME))
		return FALSE
	harvest_key()
	door.visible_message(span_warning("Засовы [door] с лязгом опускаются сами собой!"))
	log_game("[key_name(user)] запирает [door] силой Замка на [HERETIC_LOCK_GRASP_BOLT_TIME / (1 SECONDS)] с в [AREACOORD(door)].")
	return TRUE

/// Болты, опущенные силой Замка, поднимаются сами через time, если раньше их не поднял кто-то другой.
/datum/eldritch_knowledge/base_lock/proc/hold_bolts(obj/machinery/door/airlock/door, time)
	door.bolt()
	if(!door.locked)
		return FALSE
	RegisterSignals(door, list(COMSIG_PARENT_QDELETING, COMSIG_AIRLOCK_UNBOLTED), PROC_REF(forget_grasp_bolt), override = TRUE)
	deltimer(grasp_bolts[door])
	grasp_bolts[door] = addtimer(CALLBACK(src, PROC_REF(release_grasp_bolt), door), time, TIMER_STOPPABLE)
	heretic_lock_click_fx(door)
	return TRUE

/// Шлюзы комнаты цели: стоят в её отделе или выходят в него проёмом.
/datum/eldritch_knowledge/base_lock/proc/room_doors(mob/living/victim)
	. = list()
	var/area/room = get_area(victim)
	for(var/obj/machinery/door/airlock/door in range(HERETIC_LOCK_ROOM_RANGE, victim))
		if(!isturf(door.loc) || door.welded || door.locked || door.operating || (door.resistance_flags & INDESTRUCTIBLE))
			continue
		var/turf/door_turf = door.loc
		var/borders = door_turf.loc == room
		for(var/direction in GLOB.cardinals)
			var/turf/side = get_step(door_turf, direction)
			if(side?.loc == room)
				borders = TRUE
		if(borders)
			. += door

/// Взрыв Метки Замка: шлюзы комнаты цели захлопываются и опускают болты.
/datum/eldritch_knowledge/base_lock/proc/lock_room(mob/living/victim)
	var/list/doors = room_doors(victim)
	if(!length(doors))
		return FALSE
	for(var/obj/machinery/door/airlock/door as anything in doors)
		INVOKE_ASYNC(src, PROC_REF(slam_room_door), door)
	playsound(victim, heretic_lock_sound("room"), 50, TRUE)
	to_chat(victim, span_userdanger("Замки вокруг щёлкают разом: шлюзы этой комнаты опустили болты!"))
	return TRUE

/datum/eldritch_knowledge/base_lock/proc/slam_room_door(obj/machinery/door/airlock/door)
	if(!door.density && !door.close(TRUE))
		return FALSE
	if(QDELETED(src) || QDELETED(door) || !door.density || door.locked)
		return FALSE
	return hold_bolts(door, room_bolt_time())

/datum/eldritch_knowledge/base_lock/proc/release_grasp_bolt(obj/machinery/door/airlock/door)
	if(!(door in grasp_bolts))
		return
	forget_grasp_bolt(door)
	if(!QDELETED(door) && door.locked)
		door.unbolt()

/// Засов: свой шлюз на болтах пропускает еретика на клетку за собой и остаётся запертым.
/datum/eldritch_knowledge/base_lock/proc/on_body_bump(mob/living/source, atom/bumped)
	SIGNAL_HANDLER
	if(istype(bumped, /obj/machinery/door/airlock) && (bumped in grasp_bolts))
		pass_bolted_door(source, bumped)

/datum/eldritch_knowledge/base_lock/proc/bolt_pass_landing(mob/living/user, obj/machinery/door/airlock/door)
	if(!subpath_is(HERETIC_SUBPATH_LOCK_BOLT) || !valid_user(user) || !(door in grasp_bolts) || !door.locked || door.welded || !isturf(door.loc) || get_dist(user, door) != 1)
		return null
	var/turf/door_turf = door.loc
	if(door_turf.is_blocked_turf(source_atom = user, ignore_atoms = list(door)))
		return null
	var/direction = get_dir(user, door)
	if(!(direction in GLOB.cardinals))
		return null
	var/turf/beyond = get_step(door, direction)
	if(!isopenturf(beyond) || isgroundlessturf(beyond) || beyond.is_blocked_turf(source_atom = user))
		return null
	return beyond

/datum/eldritch_knowledge/base_lock/proc/pass_bolted_door(mob/living/user, obj/machinery/door/airlock/door)
	var/turf/beyond = bolt_pass_landing(user, door)
	if(!beyond)
		return FALSE
	var/turf/origin = get_turf(user)
	user.forceMove(beyond)
	heretic_lock_click_fx(door)
	playsound(door, heretic_lock_sound("turn"), 40, TRUE)
	log_game("[key_name(user)] проходит сквозь свой запертый [door] (Засов) из [AREACOORD(origin)] в [AREACOORD(beyond)].")
	return TRUE

/// Болты, поднятые кем-то раньше срока, больше не свои: таймер Хватки их не трогает.
/datum/eldritch_knowledge/base_lock/proc/forget_grasp_bolt(obj/machinery/door/airlock/source)
	SIGNAL_HANDLER
	deltimer(grasp_bolts[source])
	grasp_bolts -= source
	UnregisterSignal(source, list(COMSIG_PARENT_QDELETING, COMSIG_AIRLOCK_UNBOLTED))

/datum/eldritch_knowledge/base_lock/proc/release_seals(mob/living/user, obj/structure/heretic_lock_seal/only_seal)
	if(!valid_user(user))
		return FALSE
	if(only_seal && (QDELETED(only_seal) || !(only_seal in seals) || only_seal.knowledge_ref?.resolve() != src))
		return FALSE
	var/list/selected = list()
	// Цель -> клетка печати, от которой её отбросит Створ.
	var/list/victims = list()
	var/list/visible = view(HERETIC_LOCK_RANGE, user)
	for(var/obj/structure/heretic_lock_seal/seal as anything in seals)
		if(only_seal && seal != only_seal)
			continue
		if(!(seal in visible) || seal.z != user.z || get_dist(user, seal) > HERETIC_LOCK_RANGE)
			continue
		selected += seal
		for(var/mob/living/victim in view(1, seal))
			if(isturf(victim.loc) && seal.Adjacent(victim) && !victims[victim])
				victims[victim] = get_turf(seal)
	if(!length(selected))
		return FALSE
	for(var/obj/structure/heretic_lock_seal/seal as anything in selected)
		new /obj/effect/temp_visual/heretic_lock/release(get_turf(seal))
		qdel(seal)
	var/knockback = subpath_is(HERETIC_SUBPATH_LOCK_GATE)
	for(var/mob/living/victim as anything in victims)
		if(!heretic_can_affect(user, victim))
			continue
		var/damage_before = victim.getBruteLoss()
		victim.adjustBruteLoss(release_damage())
		if(victim.getBruteLoss() > damage_before)
			var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
			heretic?.advance_combat_deed(victim, PATH_LOCK)
		if(knockback)
			gate_push(victim, victims[victim])
		log_combat(user, victim, "разомкнул печати вокруг")
	playsound(user, 'modular_bluemoon/sound/heretic/lock_release.ogg', 55, TRUE)
	return TRUE

/// Створ: цель отлетает на клетку прочь от печати, если за ней пол.
/datum/eldritch_knowledge/base_lock/proc/gate_push(mob/living/victim, turf/from)
	var/direction = get_dir(from, victim)
	var/turf/here = get_turf(victim)
	var/turf/beyond = direction && get_step(here, direction)
	if(!beyond || isgroundlessturf(beyond) || !heretic_diagonal_step_safe(here, direction) || heretic_step_hazard(here, beyond, direction, victim) || !victim.Move(beyond, direction))
		return FALSE
	to_chat(victim, span_userdanger("Разомкнутая печать отбрасывает вас!"))
	return TRUE

/// Створ: держащий еретика в крепкой хватке, под которым встанет печать.
/datum/eldritch_knowledge/base_lock/proc/gate_grabber(mob/living/user)
	if(!subpath_is(HERETIC_SUBPATH_LOCK_GATE) || !valid_user(user, ignore_grab = TRUE) || valid_user(user))
		return null
	var/mob/living/holder = user.pulledby
	if(!isliving(holder) || holder.grab_state < GRAB_AGGRESSIVE || !isturf(holder.loc) || holder.z != user.z)
		return null
	return holder

/datum/eldritch_knowledge/base_lock/proc/gate_seal(mob/living/user)
	lock_failure = null
	var/mob/living/holder = gate_grabber(user)
	if(!holder)
		lock_failure = "Печать под держащим встаёт только в крепкой хватке."
		return FALSE
	var/turf/place = get_turf(holder)
	if(!heretic_can_affect(user, holder, chargecost = 0, notify = FALSE))
		lock_failure = "Печать не держит того, кто вас схватил."
	else if(length(seals) >= seal_limit())
		lock_failure = "Достигнут предел печатей: [length(seals)]/[seal_limit()]."
	else if(combat_resource < 1)
		lock_failure = "В запасе пути нет ключей."
	else if(!istype(place, /turf/open/floor) || place.is_blocked_turf(exclude_mobs = TRUE) || (locate(/obj/structure/heretic_lock_seal) in place))
		lock_failure = "Под держащим нет свободного пола для печати."
	if(lock_failure || !spend_combat_resource(1))
		return FALSE
	holder.stop_pulling()
	gate_push(holder, get_turf(user))
	var/obj/structure/heretic_lock_seal/seal = new(place, src)
	seal.reclaimable_key = TRUE
	seals += seal
	holder.visible_message(span_danger("Из пола под [holder] вырастает золотая печать и вырывает [user] из хватки!"), span_userdanger("Из пола под вами вырастает золотая печать и вырывает [user] из ваших рук!"))
	log_combat(user, holder, "рвёт хватку печатью Створа")
	return TRUE

/datum/eldritch_knowledge/base_lock/proc/court_turfs(turf/center, mob/living/user, radius = HERETIC_LOCK_COURT_RADIUS)
	var/list/positions = list()
	if(!valid_user(user) || !istype(center, /turf/open/floor) || center.z != user.z || get_dist(user, center) > HERETIC_LOCK_RANGE)
		return positions
	var/area_reach = HERETIC_LOCK_RANGE + radius
	var/list/visible = view(area_reach, user)
	if(!(center in visible))
		return positions
	for(var/turf/open/floor/place in range(radius, center))
		if(get_dist(place, center) == radius && valid_seal_turf(place, user, visible, distance = area_reach))
			positions += place
	return positions

/datum/eldritch_knowledge/base_lock/proc/raise_court(mob/living/user, list/positions, key_cost = 2, expected_generation, radius = HERETIC_LOCK_COURT_RADIUS, turf/center, room_volume = HERETIC_LOCK_COURT_ROOM_VOLUME)
	if(!valid_user(user) || combat_resource < key_cost || (!isnull(expected_generation) && court_generation != expected_generation))
		return FALSE
	var/list/available = list()
	var/area_reach = HERETIC_LOCK_RANGE + radius
	var/list/visible = view(area_reach, user)
	for(var/turf/place as anything in positions)
		if(valid_seal_turf(place, user, visible, distance = area_reach))
			available += place
	if(length(available) < 3 || length(seals) + length(available) > seal_limit())
		return FALSE
	if(key_cost && !spend_combat_resource(key_cost))
		return FALSE
	for(var/turf/place as anything in available)
		var/obj/structure/heretic_lock_seal/seal = create_seal(place, user, key_cost = 0, visible = visible, distance = area_reach, silent = TRUE)
		if(seal && center)
			seal.court_center = center
			seal.court_radius = radius
	playsound(center || get_turf(user), heretic_lock_sound("room"), room_volume, TRUE)
	return TRUE

/obj/structure/heretic_lock_seal
	var/reclaimable_key = FALSE
	name = "labyrinth seal"
	desc = "Золотые зубья перекрывают проход. Печать можно разбить кулаками, оружием или снарядами, нулевой жезл снимает её сразу. Еретики, их слуги и защищённые от магии проходят свободно. Если еретик знает Петли лабиринта, разбитая печать через 3 секунды захлопывается снова, а его рука может повернуть печать на соседнюю клетку."
	icon = 'modular_bluemoon/icons/obj/heretic_lock_gate.dmi'
	icon_state = "lock_barrier"
	density = TRUE
	anchored = TRUE
	max_integrity = 60
	obj_integrity = 60
	CanAtmosPass = ATMOS_PASS_YES
	var/datum/weakref/knowledge_ref
	var/expiry_timer
	var/expires_at
	/// Центр Замкнутого двора, частью которого поднята печать.
	var/turf/court_center
	var/court_radius = 0
	/// Уже захлопывалась на Петлях лабиринта: второй раз не встанет.
	var/rehinged = FALSE

/obj/structure/heretic_lock_seal/Initialize(mapload, datum/eldritch_knowledge/base_lock/knowledge, lifetime = HERETIC_LOCK_SEAL_LIFETIME, silent = FALSE)
	. = ..()
	if(!knowledge)
		return INITIALIZE_HINT_QDEL
	knowledge_ref = WEAKREF(knowledge)
	max_integrity = knowledge.seal_integrity()
	obj_integrity = max_integrity
	alpha = 0
	animate(src, alpha = 255, time = 0.3 SECONDS)
	flick("lock_closing", src)
	expires_at = world.time + lifetime
	expiry_timer = QDEL_IN_STOPPABLE(src, lifetime)
	if(!silent)
		playsound(src, heretic_lock_sound("seal"), 35, TRUE)

/// Печать Дома поднимается из пола: сплющенная у пола, она вырастает с отскоком за rise_time.
/obj/structure/heretic_lock_seal/proc/rise_from_floor(rise_time)
	transform = matrix(1, 0, 0, 0, HERETIC_LOCK_SEAL_SQUASH, -world.icon_size * (1 - HERETIC_LOCK_SEAL_SQUASH) / 2)
	animate(src, transform = matrix(), time = rise_time, easing = BACK_EASING | EASE_OUT, flags = ANIMATION_PARALLEL)

/// Петли лабиринта: печать, разбитая чужой силой, один раз захлопывается снова.
/obj/structure/heretic_lock_seal/obj_destruction(damage_flag)
	var/datum/eldritch_knowledge/base_lock/knowledge = knowledge_ref?.resolve()
	if(knowledge && !rehinged && isturf(loc))
		knowledge.queue_rehinge(loc, expires_at, court_center, court_radius)
	return ..()

/obj/structure/heretic_lock_seal/Destroy()
	deltimer(expiry_timer)
	var/datum/eldritch_knowledge/base_lock/knowledge = knowledge_ref?.resolve()
	knowledge?.seals -= src
	knowledge_ref = null
	court_center = null
	return ..()

/obj/structure/heretic_lock_seal/CanAllowThrough(atom/movable/mover, turf/target)
	if(..())
		return TRUE
	if(!isliving(mover))
		return FALSE
	var/datum/eldritch_knowledge/base_lock/knowledge = knowledge_ref?.resolve()
	return !knowledge || !heretic_can_affect(knowledge.lock_body, mover, chargecost = 0)

/obj/structure/heretic_lock_seal/on_attack_hand(mob/living/user, act_intent = user.a_intent, unarmed_attack_flags)
	. = ..()
	if(.)
		return
	var/datum/eldritch_knowledge/base_lock/knowledge = knowledge_ref?.resolve()
	if(user == knowledge?.lock_body && act_intent == INTENT_HELP)
		if(reclaimable_key)
			reclaimable_key = FALSE
			knowledge.gain_combat_resource()
		qdel(src)
		return
	if(user == knowledge?.lock_body && act_intent == INTENT_DISARM)
		knowledge.swing_seal(user, src)
		return
	user.do_attack_animation(src, ATTACK_EFFECT_PUNCH)
	user.changeNext_move(CLICK_CD_MELEE)
	take_damage(5, BRUTE, MELEE, TRUE)

/obj/structure/heretic_lock_seal/attackby(obj/item/item, mob/living/user)
	if(istype(item, /obj/item/nullrod))
		qdel(src)
		return
	return ..()

/datum/eldritch_knowledge/base_lock/proc/queue_rehinge(turf/place, expires_at, turf/court_center, court_radius)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(lock_body)
	if(!heretic?.get_knowledge(/datum/eldritch_knowledge/lock_hinges) || expires_at - world.time <= hinge_delay)
		return FALSE
	addtimer(CALLBACK(src, PROC_REF(rehinge), place, expires_at, court_center, court_radius, court_generation), hinge_delay)
	return TRUE

/datum/eldritch_knowledge/base_lock/proc/rehinge(turf/place, expires_at, turf/court_center, court_radius, generation)
	if(generation != court_generation || length(seals) >= seal_limit() || expires_at <= world.time)
		return null
	if(!istype(place, /turf/open/floor) || place.is_blocked_turf(exclude_mobs = TRUE) || (locate(/obj/structure/heretic_lock_seal) in place))
		return null
	var/obj/structure/heretic_lock_seal/seal = new(place, src, expires_at - world.time)
	seal.rehinged = TRUE
	seal.court_center = court_center
	seal.court_radius = court_radius
	seals += seal
	seal.visible_message(span_danger("Разбитая печать проворачивается на петлях и захлопывается снова!"))
	return seal

/datum/eldritch_knowledge/base_lock/proc/swing_failure(mob/living/user, obj/structure/heretic_lock_seal/seal)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!heretic?.get_knowledge(/datum/eldritch_knowledge/lock_hinges))
		return "Поворачивать печати учат Петли лабиринта."
	if(!valid_user(user) || QDELETED(seal) || !(seal in seals) || !isturf(seal.loc) || seal.loc == user.loc || !user.Adjacent(seal))
		return "Встаньте вплотную к своей печати, но не на её клетку."
	if(seal.rehinged)
		return "Петли этой печати уже сработали: повернуть её нельзя."
	if(!COOLDOWN_FINISHED(src, hinge_swing))
		return "Петли ещё не готовы: [CEILING(COOLDOWN_TIMELEFT(src, hinge_swing) / (1 SECONDS), 1)] с."
	var/turf/place = get_step(seal, get_dir(user, seal))
	if(!istype(place, /turf/open/floor) || place.is_blocked_turf(exclude_mobs = TRUE) || (locate(/obj/structure/heretic_lock_seal) in place))
		return "За печатью нет свободного пола: поворачивать её некуда."
	if(!heretic_step_open(get_turf(seal), place))
		return "Окно или угол стен не пускают печать дальше: поворачивать её некуда."
	return null

/// Петли лабиринта: печать переходит на клетку дальше от еретика и отталкивает врага, стоящего там.
/datum/eldritch_knowledge/base_lock/proc/swing_seal(mob/living/user, obj/structure/heretic_lock_seal/seal)
	lock_failure = swing_failure(user, seal)
	if(lock_failure)
		to_chat(user, span_warning(lock_failure))
		return FALSE
	var/direction = get_dir(user, seal)
	var/turf/origin = get_turf(seal)
	var/turf/place = get_step(origin, direction)
	for(var/mob/living/victim in place)
		if(!heretic_can_affect(user, victim, chargecost = 0, notify = FALSE))
			continue
		var/turf/beyond = get_step(place, direction)
		if(beyond && !isgroundlessturf(beyond) && heretic_diagonal_step_safe(place, direction) && !heretic_step_hazard(place, beyond, direction, victim) && victim.Move(beyond, direction))
			to_chat(victim, span_userdanger("Золотая печать проворачивается на петлях и отбрасывает вас!"))
		else
			to_chat(victim, span_userdanger("Золотая печать захлопывается прямо вокруг вас!"))
		log_combat(user, victim, "поворачивает на петлях печать Замка на")
	seal.rehinged = TRUE
	seal.forceMove(place)
	seal.pixel_x = (origin.x - place.x) * world.icon_size
	seal.pixel_y = (origin.y - place.y) * world.icon_size
	animate(seal, pixel_x = 0, pixel_y = 0, time = HERETIC_LOCK_SWING_TIME, easing = BACK_EASING | EASE_OUT)
	heretic_lock_click_fx(place)
	playsound(place, heretic_lock_sound("ratchet"), 45, TRUE)
	seal.visible_message(span_danger("Печать со скрежетом проворачивается на петлях!"))
	COOLDOWN_START(src, hinge_swing, HERETIC_LOCK_HINGE_SWING_COOLDOWN)
	return TRUE

/obj/effect/temp_visual/heretic_lock
	icon = HERETIC_LOCK_EFFECTS_ICON
	icon_state = "lock_grasp"
	randomdir = FALSE
	duration = 0.8 SECONDS

/obj/effect/temp_visual/heretic_lock/release
	icon_state = "lock_open"
	duration = 1.2 SECONDS

/obj/effect/temp_visual/heretic_lock/snap
	icon_state = "lock_snap"
	duration = HERETIC_LOCK_SHACKLES_TELEGRAPH

/obj/effect/temp_visual/heretic_lock/warning
	icon_state = "lock_warning"
	duration = 2 SECONDS
	alpha = 200

/obj/item/melee/sickly_blade/lock
	name = "key blade"
	desc = "Клинок с зубцами старого ключа. Он отпирает плоть и служит ломом; метка Замка превращает его удар в новый запертый проход."
	icon = 'modular_bluemoon/icons/obj/heretic_lock.dmi'
	icon_state = "key_blade"
	item_state = "key_blade"
	route = PATH_LOCK
	mark_type = /datum/status_effect/eldritch/lock
	tool_behaviour = TOOL_CROWBAR
	toolspeed = 0.8

/datum/eldritch_knowledge/lock_grasp
	name = "Открытая ладонь"
	summary = "Хватка отпирает шлюзы, шкафы, консоли и мехи, тащит вещи из рюкзаков, а во вреде запирает шлюз."
	details = list(
		"В «Обезоружить» и «Захват» Хватка открывает закрытый шлюз, даже на болтах, а во «Вреде» опускает болты на 20 секунд.",
		"В «Помощи» шлюз становится порогом, шкаф открывается в любом намерении.",
		"Открытый Ладонью шкаф 3 минуты служит дверью захвата: скованную рядом цель сердце уводит в изнанку.",
		"В любом намерении консоль и пульт турелей минуту пускают без доступа, а пилот без антимагии выпадает из меха.",
		"В «Обезоружить» по человеку с игроком в теле вынимает вещь из рюкзака вам в руку: щелчок видят и слышат все рядом.",
		"Настоящий замок даёт 1 ключ раз в 20 секунд; вскрытый в новом отделе шлюз или шкаф двигает дело.",
		"С Отмычкой ключ идёт раз в 10 секунд, а консоль открыта 2 минуты.",
	)
	role = HERETIC_ROLE_GRASP
	gain_text = "Привратник показал мне пустую ладонь. По ту сторону стены кто-то отодвинул засов."
	cost = 1
	route = PATH_LOCK

/datum/eldritch_knowledge/lock_grasp/on_mansus_grasp(atom/target, mob/living/user, proximity_flag, click_parameters)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	if(!proximity_flag || !target || !knowledge?.valid_user(user) || !user.Adjacent(target))
		return FALSE
	if(user.a_intent == INTENT_HELP && istype(target, /obj/machinery/door/airlock))
		return FALSE
	if(user.a_intent == INTENT_HARM && istype(target, /obj/machinery/door/airlock) && knowledge.bolt_door(target, user))
		return TRUE
	if(istype(target, /obj/vehicle/sealed/mecha))
		return knowledge.unlock_mech(target, user)
	if(istype(target, /obj/machinery/computer) || istype(target, /obj/machinery/turretid))
		return knowledge.unlock_console(target, user)
	if(iscarbon(target))
		return user.a_intent == INTENT_DISARM && knowledge.pick_bag(target, user)
	return knowledge.open_lock(target, user, harvest = TRUE)

/datum/eldritch_knowledge/base_lock/proc/unlock_console(obj/machinery/machine, mob/living/user)
	if(QDELETED(machine))
		return FALSE
	var/open_time = console_time()
	machine.AddComponent(/datum/component/heretic_lock_unlocked, open_time)
	harvest_key()
	heretic_lock_click_fx(machine)
	playsound(machine, heretic_lock_sound("unlock"), 40, TRUE)
	machine.balloon_alert(user, open_time > 1 MINUTES ? "отперто на [open_time / (1 MINUTES)] минуты" : "отперто на минуту")
	log_game("[key_name(user)] отпирает [machine] силой Замка в [AREACOORD(machine)].")
	return TRUE

/// Ладонь отпирает мех: замок ДНК снят, пилоты без защиты от магии выброшены и сбиты с ног.
/datum/eldritch_knowledge/base_lock/proc/unlock_mech(obj/vehicle/sealed/mecha/mech, mob/living/user)
	var/unlocked = !isnull(mech.dna_lock)
	mech.dna_lock = null
	mech.dna_lock_name = null
	for(var/mob/living/pilot as anything in LAZYCOPY(mech.occupants))
		if(isAI(pilot) || !heretic_can_affect(user, pilot))
			continue
		mech.mob_exit(pilot, randomstep = TRUE)
		pilot.Knockdown(HERETIC_LOCK_PILOT_KNOCKDOWN)
		to_chat(pilot, span_userdanger("Замки кабины [mech] щёлкают сами, и люк выплёвывает вас наружу!"))
		log_combat(user, pilot, "выбрасывает Ладонью Замка из меха", mech)
		unlocked = TRUE
	if(!unlocked)
		return FALSE
	harvest_key()
	heretic_lock_click_fx(mech)
	playsound(mech, heretic_lock_sound("unlock"), 50, TRUE)
	return TRUE

/// Ладонь в «Обезоружить» отпирает рюкзак цели: случайная вещь из него ложится в руку еретика.
/datum/eldritch_knowledge/base_lock/proc/pick_bag(mob/living/carbon/victim, mob/living/user)
	var/obj/item/bag = victim.back
	if(!GET_CLIENT(victim) || !bag?.GetComponent(/datum/component/storage) || !heretic_can_affect(user, victim, chargecost = 0))
		return FALSE
	var/list/contents = list()
	SEND_SIGNAL(bag, COMSIG_TRY_STORAGE_RETURN_INVENTORY, contents, FALSE)
	for(var/obj/item/thing as anything in contents.Copy())
		if(HAS_TRAIT(thing, TRAIT_NODROP) || (thing.item_flags & ABSTRACT))
			contents -= thing
	if(!length(contents))
		return FALSE
	var/obj/item/loot = pick(contents)
	if(!SEND_SIGNAL(bag, COMSIG_TRY_STORAGE_TAKE, loot, user.drop_location(), TRUE))
		return FALSE
	user.put_in_hands(loot)
	heretic_lock_click_fx(victim)
	playsound(victim, heretic_lock_sound("unlock"), 50, TRUE)
	user.visible_message(span_warning("Застёжка [bag] на [victim] громко щёлкает, и из рюкзака выскальзывает [loot] - прямо в ладонь [user]!"), span_notice("Застёжка [bag] щёлкает под ладонью: [loot] у вас в руке."), span_hear("Рядом громко щёлкает расстёгнутая застёжка."), ignored_mobs = victim)
	to_chat(victim, span_userdanger("Застёжка вашего рюкзака сама щёлкает, и из него выскальзывает [loot] - прямо в ладонь [user]!"))
	log_combat(user, victim, "вынимает Ладонью Замка [loot] из рюкзака")
	return TRUE

/// Замок консоли или пульта турелей, отпертый Ладонью: доступ снят на время, затем возвращается.
/datum/component/heretic_lock_unlocked
	dupe_mode = COMPONENT_DUPE_UNIQUE_PASSARGS
	var/list/saved_access
	var/list/saved_one_access
	var/saved_locked
	var/saved_authenticated
	var/relock_timer

/datum/component/heretic_lock_unlocked/Initialize(duration)
	if(!istype(parent, /obj/machinery))
		return COMPONENT_INCOMPATIBLE
	var/obj/machinery/machine = parent
	machine.gen_access()
	saved_access = machine.req_access.Copy()
	saved_one_access = machine.req_one_access.Copy()
	machine.req_access = list()
	machine.req_one_access = list()
	if(istype(machine, /obj/machinery/turretid))
		var/obj/machinery/turretid/panel = machine
		saved_locked = panel.locked
		panel.locked = FALSE
	if(istype(machine, /obj/machinery/computer))
		var/obj/machinery/computer/console = machine
		saved_authenticated = console.authenticated
		console.authenticated = TRUE
	relock_timer = addtimer(CALLBACK(src, PROC_REF(relock)), duration, TIMER_STOPPABLE)

/datum/component/heretic_lock_unlocked/InheritComponent(datum/component/new_comp, i_am_original, duration)
	deltimer(relock_timer)
	relock_timer = addtimer(CALLBACK(src, PROC_REF(relock)), duration, TIMER_STOPPABLE)

/datum/component/heretic_lock_unlocked/proc/relock()
	qdel(src)

/datum/component/heretic_lock_unlocked/Destroy()
	deltimer(relock_timer)
	var/obj/machinery/machine = parent
	if(!QDELETED(machine))
		machine.req_access = saved_access
		machine.req_one_access = saved_one_access
		if(istype(machine, /obj/machinery/turretid))
			var/obj/machinery/turretid/panel = machine
			panel.locked = saved_locked
		if(istype(machine, /obj/machinery/computer))
			var/obj/machinery/computer/console = machine
			console.authenticated = saved_authenticated
	return ..()

/datum/eldritch_knowledge/spell/lock_bolt
	name = "Открывающий удар"
	summary = "Удар в 5 клетках: 25 ожогов и 20 выносливости врагу, либо открытый замок, либо взрыв своей печати."
	details = list(
		"Бьёт видимого врага по прямой; плотные преграды, кроме ваших печатей, останавливают удар.",
		"Удар сквозь свою печать ставит изученную Метку Замка.",
		"По шлюзу или запертому шкафу открывает его; сварку и неразрушимые двери не берёт.",
		"По своей печати: секунда на месте, затем 30 ушибов врагам рядом (со Створом 40 и отброс), ключ не возвращается.",
		"Врага с защитой от магии удар не выбирает, перезарядка не тратится.",
		"Бесплатно, перезарядка 18 секунд.",
	)
	role = HERETIC_ROLE_ATTACK
	gain_text = "Я спросил, где кончается дверь. «Там, где кончается твоя рука», — ответил он и протянул её через зал."
	cost = 1
	route = PATH_LOCK
	spell_to_add = /obj/effect/proc_holder/spell/pointed/heretic_lock/bolt

/datum/eldritch_knowledge/lock_mark
	name = "Метка Замка"
	summary = "Хватка и удар сквозь печать метят врага на 15 секунд; клинок взрывает метку и запирает комнату."
	details = list(
		"Взрыв клинком: 15 урона выносливости и 1 ключ.",
		"За спиной врага встаёт бесплатная печать на 8 секунд, если там свободный пол и есть место в пределе.",
		"Шлюзы комнаты цели в 7 клетках захлопываются и на 6 секунд (с Засовом 10) опускают болты; проём с людьми не трогается.",
		"Болты поднимают ИИ, пульт шлюзов или мультитул; сварку и неразрушимые шлюзы метка не трогает.",
	)
	role = HERETIC_ROLE_MARK
	gain_text = "Гостям не полагались ключи. Их имена становились замочными скважинами."
	cost = 2
	route = PATH_LOCK

/datum/eldritch_knowledge/lock_mark/on_mansus_grasp(atom/target, mob/living/user, proximity_flag, click_parameters)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	if(!proximity_flag || !knowledge?.valid_user(user) || !heretic_can_affect(user, target))
		return FALSE
	var/mob/living/victim = target
	victim.apply_status_effect(/datum/status_effect/eldritch/lock, knowledge)
	return TRUE

/datum/status_effect/eldritch/lock
	id = "lock_mark"
	mark_name = "Метка Замка"
	effect_sprite_icon = HERETIC_LOCK_EFFECTS_ICON
	effect_sprite = "lock_mark"
	effect_sprite_layer = ABOVE_MOB_LAYER
	mark_alert_state = "sigil_lock"
	detonation_visual = /obj/effect/temp_visual/heretic_lock/release
	detonation_sound = 'modular_bluemoon/sound/heretic/lock_release.ogg'
	var/datum/weakref/knowledge_ref

/datum/status_effect/eldritch/lock/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_lock/knowledge)
	if(knowledge)
		knowledge_ref = WEAKREF(knowledge)
	return ..()

/datum/status_effect/eldritch/lock/on_apply()
	if(!..())
		return FALSE
	var/datum/eldritch_knowledge/base_lock/knowledge = knowledge_ref?.resolve()
	if(!knowledge)
		return FALSE
	knowledge.marks += src
	return TRUE

/datum/status_effect/eldritch/lock/on_remove()
	var/datum/eldritch_knowledge/base_lock/knowledge = knowledge_ref?.resolve()
	knowledge?.marks -= src
	return ..()

/datum/status_effect/eldritch/lock/on_effect()
	var/datum/eldritch_knowledge/base_lock/knowledge = knowledge_ref?.resolve()
	var/mob/living/user = knowledge?.lock_body
	if(knowledge?.valid_user(user) && heretic_can_affect(user, owner, chargecost = 0))
		owner.adjustStaminaLoss(15)
		if(isturf(owner.loc))
			knowledge.create_seal(get_step(owner, get_dir(user, owner)), user, key_cost = 0, lifetime = 8 SECONDS)
			knowledge.lock_room(owner)
	return ..()

/datum/eldritch_knowledge/lock_key
	name = "Ключница"
	summary = "Лом и лист золота дают ритуальный ключ: переход между вашими порогами за 1 ключ."
	details = list(
		"В намерении вреда нажмите ключом на свой помеченный шлюз вплотную и выберите другой порог на уровне.",
		"Секунда на месте, и вы выходите в проёме выбранного шлюза. 1 ключ, перезарядка 15 секунд.",
		"Перехода нет, если выход дальше 30 клеток или на другом уровне, заварен, на болтах, проём занят или телепорт запрещён.",
		"Кнопка «Шагнуть в порог» ведёт и из крепкой хватки, если ключ при вас или у ног; сдвиг с места срывает переход.",
		"При пустом запасе ключ в руке даёт 1 ключ за 2 секунды и 8 ушибов, раз в 30 секунд.",
		"С Отмычкой ключ ведёт и к порогу на другом этаже станции, без предела в 30 клеток.",
	)
	role = HERETIC_ROLE_RELIC
	gain_text = "На поясе привратника не осталось места. Последний ключ он носил под кожей."
	cost = 1
	route = PATH_LOCK
	required_atoms = list(/obj/item/crowbar, /obj/item/stack/sheet/mineral/gold)
	result_atoms = list(/obj/item/heretic_path_relic/lock_key)
	var/datum/action/heretic_lock_passage/passage_button

/datum/eldritch_knowledge/lock_key/recipe_snowflake_check(list/atoms, loc, list/selected_atoms, mob/living/user)
	return new_path_relic_available()

/datum/eldritch_knowledge/lock_key/on_finished_recipe(mob/living/user, list/atoms, loc)
	return make_new_path_relic(user, get_turf(loc), /obj/item/heretic_path_relic/lock_key)

/datum/eldritch_knowledge/lock_key/on_body_gain(mob/living/user)
	if(!passage_button)
		passage_button = new(src)
	passage_button.Grant(user)

/datum/eldritch_knowledge/lock_key/on_body_lose(mob/living/user)
	passage_button?.Remove(passage_button.owner)

/datum/eldritch_knowledge/lock_key/Destroy()
	QDEL_NULL(passage_button)
	return ..()

/obj/item/heretic_path_relic/lock_key
	name = "steward's key"
	desc = "Ритуальный ключ водит между помеченными шлюзами-порогами. Переход стоит 1 ключ из запаса пути; сам предмет не расходуется."
	icon_state = "lock_key"
	item_flags = NOBLUDGEON
	var/cutting_time = 2 SECONDS
	var/door_passage_time = HERETIC_LOCK_DOOR_PASSAGE_TIME
	var/passage_failure
	COOLDOWN_DECLARE(passage_cooldown)

/obj/item/heretic_path_relic/lock_key/examine(mob/user)
	. = ..()
	. += span_notice("<b>Переход между порогами:</b> помеченные Хваткой шлюзы - ваши пороги. Встаньте вплотную к одному, включите намерение вреда и нажмите на него ключом, затем выберите другой порог на этом уровне не дальше [HERETIC_LOCK_DOOR_PASSAGE_RANGE] клеток. Секунду стойте на месте: вы выйдете в проёме выбранного шлюза. Переход стоит 1 ключ из запаса пути, перезарядка 15 секунд.")
	. += span_notice("<b>Из чужой хватки:</b> кнопка «Шагнуть в порог» начинает тот же переход от вашего порога вплотную, даже когда вас крепко держат и ключ выпал из рук. Ключ годится в руке, в кармане, в сумке или на полу под вами и уходит с вами. Выберите выход, затем секунду стойте на месте: сдвиг срывает переход.")
	. += span_notice("<b>Получить ключ при пустом запасе:</b> активируйте предмет в руке (по умолчанию Z) и подождите 2 секунды. Цена — 8 ушибов, перезарядка 30 секунд.")
	if(user.mind == creator?.resolve() && !COOLDOWN_FINISHED(src, passage_cooldown))
		. += span_notice("До следующего перехода: [CEILING(COOLDOWN_TIMELEFT(src, passage_cooldown) / (1 SECONDS), 1)] с.")

/obj/item/heretic_path_relic/lock_key/afterattack(atom/target, mob/living/user, proximity_flag, click_parameters)
	. = ..()
	if(busy || !authorized(user))
		return
	if(proximity_flag && user.a_intent == INTENT_HARM && istype(target, /obj/machinery/door/airlock))
		door_passage(user, target)

/// Кнопка перехода: ключ на теле еретика на любой глубине или на его клетке, ведь агрессивный захват выбивает вещи из рук.
/obj/item/heretic_path_relic/lock_key/proc/carried_by(mob/living/user)
	if(isturf(loc))
		return loc == user.loc
	for(var/atom/holder = loc; holder && !isturf(holder); holder = holder.loc)
		if(holder == user)
			return TRUE
	return FALSE

/// Свой порог под ногами или вплотную, ближайший первым.
/obj/item/heretic_path_relic/lock_key/proc/nearest_threshold(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	for(var/obj/machinery/door/airlock/door as anything in knowledge?.marked_doors)
		if(door.loc == user.loc)
			return door
		if(!. && user.Adjacent(door))
			. = door

/datum/action/heretic_lock_passage
	name = "Шагнуть в порог"
	desc = "Переход ключом от вашего порога вплотную, даже в крепкой чужой хватке и с выбитым из рук ключом: он годится в руке, в кармане, в сумке или на полу под вами. Выберите выход, затем секунду стойте на месте; цена и перезарядка как у перехода ключом."
	icon_icon = 'modular_bluemoon/icons/obj/heretic_relics.dmi'
	button_icon_state = "lock_key"
	background_icon_state = "bg_ecult"
	check_flags = AB_CHECK_CONSCIOUS
	required_mobility_flags = NONE

/datum/action/heretic_lock_passage/Trigger(trigger_flags)
	. = ..()
	if(!.)
		return
	var/datum/eldritch_knowledge/lock_key/recipe = target
	var/obj/item/heretic_path_relic/lock_key/key = recipe?.new_path_relic_ref?.resolve()
	if(QDELETED(key))
		to_chat(owner, span_warning("Ритуального ключа нет: соберите его обрядом Ключницы из лома и листа золота."))
		return FALSE
	INVOKE_ASYNC(key, TYPE_PROC_REF(/obj/item/heretic_path_relic/lock_key, door_passage), owner, key.nearest_threshold(owner), null, TRUE)
	return TRUE

/// Причины отказа, не зависящие от выбранного выхода: их видно до меню выбора.
/obj/item/heretic_path_relic/lock_key/proc/door_passage_start_failure(mob/living/user, obj/machinery/door/airlock/entry, from_button = FALSE)
	var/containment = heretic_containment_reason(user)
	if(containment)
		return containment
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	if(from_button && !carried_by(user))
		return "Ключ должен быть при вас: в руке, в кармане, в сумке или на полу под вами."
	if(!authorized(user, ignore_grab = TRUE, require_held = !from_button) || !knowledge?.valid_user(user, ignore_grab = TRUE) || heretic.role_removed || heretic.selected_path != PATH_LOCK)
		return "[from_button ? "Стойте на полу" : "Держите ритуальный ключ в руке и стойте на полу"]: переход открыт только владельцу ключа на пути Замка."
	if(user.buckled || user.anchored || HAS_TRAIT(user, TRAIT_NO_TELEPORT))
		return "Вас удерживает крепление или запрет телепортации."
	var/area/origin_area = get_area(user)
	if(origin_area.area_flags & NOTELEPORT)
		return "Пространство здесь заперто для телепортации: переход не открывается."
	if(!COOLDOWN_FINISHED(src, passage_cooldown))
		return "Ключ ещё восстанавливает переход: осталось [heretic_capture_seconds_left(passage_cooldown)] с."
	if(knowledge.combat_resource < 1)
		return "В запасе пути нет ключей. Активируйте ритуальный ключ в руке (по умолчанию Z), чтобы получить 1 ключ за 8 ушибов."
	if(!(entry in knowledge.marked_doors))
		return "Переход начинается только у вашего помеченного шлюза."
	if(entry.loc != user.loc && !user.Adjacent(entry))
		return "Встаньте вплотную к своему порогу."
	return null

/obj/item/heretic_path_relic/lock_key/proc/door_passage_failure(mob/living/user, obj/machinery/door/airlock/entry, obj/machinery/door/airlock/exit, from_button = FALSE)
	. = door_passage_start_failure(user, entry, from_button)
	if(.)
		return
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	if(QDELETED(exit) || exit == entry || !(exit in knowledge.marked_doors))
		return "Выйти можно только из другого вашего помеченного шлюза."
	var/turf/landing = get_turf(exit)
	if(!knowledge.threshold_reaches(get_turf(user), landing))
		if(landing?.z != user.z)
			return "Этот порог на другом уровне: переход не выходит за пределы уровня."
		return "Этот порог дальше [HERETIC_LOCK_DOOR_PASSAGE_RANGE] клеток: ключ до него не достаёт."
	if(landing == get_turf(user))
		return "Вы уже в проёме этого порога."
	if(!knowledge.valid_threshold_door(exit))
		return "Выходной шлюз заварен, движется или не допускает переход."
	if(exit.locked)
		return "Выходной шлюз закрыт на болты: переход туда не ведёт."
	var/area/landing_area = get_area(landing)
	if(landing_area.area_flags & NOTELEPORT)
		return "Выходной порог в зоне, запертой для телепортации: переход туда не ведёт."
	if(landing.is_blocked_turf(source_atom = user, ignore_atoms = list(exit)))
		return "В проёме выходного шлюза кто-то стоит: выйти некуда."
	return null

/obj/item/heretic_path_relic/lock_key/proc/door_passage_ready(mob/living/user, obj/machinery/door/airlock/entry, obj/machinery/door/airlock/exit, from_button = FALSE)
	return !door_passage_failure(user, entry, exit, from_button)

/obj/item/heretic_path_relic/lock_key/proc/choose_door_exit(mob/living/user, list/exits)
	if(length(exits) <= 1)
		return length(exits) ? exits[1] : null
	var/list/choices = list()
	for(var/obj/machinery/door/airlock/door as anything in exits)
		var/label = door.z == user.z ? "[get_area_name(door, TRUE)] - [dir2text_ru(get_dir(user, door))], [get_dist(user, door)] кл." : "[get_area_name(door, TRUE)] - другой этаж"
		var/unique_label = label
		var/copy = 1
		while(choices[unique_label])
			copy++
			unique_label = "[label] ([copy])"
		choices[unique_label] = door
	busy = TRUE
	var/choice = tgui_input_list(user, "Из какого порога выйти?", name, choices)
	busy = FALSE
	return choice ? choices[choice] : null

/obj/item/heretic_path_relic/lock_key/proc/door_passage(mob/living/user, obj/machinery/door/airlock/entry, obj/machinery/door/airlock/exit, from_button = FALSE)
	if(busy)
		return FALSE
	passage_failure = door_passage_start_failure(user, entry, from_button)
	if(passage_failure)
		to_chat(user, span_warning(passage_failure))
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic.get_knowledge(/datum/eldritch_knowledge/base_lock)
	if(!exit)
		var/list/exits = knowledge.door_exits(user, entry)
		if(!length(exits))
			if(knowledge.subpath_is(HERETIC_SUBPATH_LOCK_PICK))
				passage_failure = "Ни в [HERETIC_LOCK_DOOR_PASSAGE_RANGE] клетках на этом уровне, ни на других этажах станции нет другого вашего порога без сварки и болтов: пометьте ещё один шлюз Хваткой в «Помощи»."
			else
				passage_failure = "На этом уровне в [HERETIC_LOCK_DOOR_PASSAGE_RANGE] клетках нет другого вашего порога: пометьте ещё один шлюз Хваткой в «Помощи»."
			to_chat(user, span_warning(passage_failure))
			return FALSE
		exit = choose_door_exit(user, exits)
		if(!exit)
			return FALSE
	passage_failure = door_passage_failure(user, entry, exit, from_button)
	if(passage_failure)
		to_chat(user, span_warning(passage_failure))
		return FALSE
	busy = TRUE
	var/turf/origin = get_turf(user)
	var/turf/landing = get_turf(exit)
	var/obj/effect/temp_visual/heretic_lock_portal/entry_portal = new(get_turf(entry))
	var/obj/effect/temp_visual/heretic_lock_portal/exit_portal = new(landing)
	var/obj/effect/temp_visual/heretic_vfx/thread/thread = heretic_vfx_thread(entry_portal, exit_portal, heretic_path_ink(PATH_LOCK), HERETIC_LOCK_PORTAL_FAILSAFE)
	thread?.grow(max(door_passage_time, HERETIC_LOCK_PORTAL_OPEN))
	playsound(exit, heretic_lock_sound("turn"), 50, TRUE)
	user.visible_message(span_warning("[user] поворачивает золотой ключ у [entry]. В другом шлюзе вспыхивает скважина!"), span_notice("Ключ поворачивается: секунду стойте на месте."))
	var/completed = !door_passage_time || do_after(user, door_passage_time, target = user, timed_action_flags = IGNORE_INCAPACITATED, extra_checks = CALLBACK(src, PROC_REF(door_passage_ready), user, entry, exit, from_button))
	busy = FALSE
	passage_failure = door_passage_failure(user, entry, exit, from_button) || (completed ? null : "Переход прерван: секунду стойте на месте[from_button ? "" : " с ключом в руке"]. Ключ из запаса не потрачен.")
	var/travelled = FALSE
	if(!passage_failure && knowledge.spend_combat_resource())
		travelled = do_teleport(user, landing, channel = TELEPORT_CHANNEL_MAGIC) && get_turf(user) == landing
		if(!travelled)
			knowledge.gain_combat_resource()
			passage_failure = "Телепортация сорвалась. Ключ возвращён в запас пути."
	entry_portal.close(travelled)
	exit_portal.close(travelled)
	if(!travelled)
		thread?.fizzle(HERETIC_LOCK_THREAD_SNAP)
		if(passage_failure)
			to_chat(user, span_warning(passage_failure))
		return FALSE
	thread?.snap(HERETIC_LOCK_THREAD_SNAP)
	if(loc == origin)
		forceMove(landing)
		user.put_in_hands(src)
	COOLDOWN_START(src, passage_cooldown, HERETIC_LOCK_THRESHOLD_COOLDOWN)
	knowledge.keeper_passage_fx(user, origin, landing)
	log_game("[key_name(user)] проходит ключом между порогами Замка из [AREACOORD(origin)] в [AREACOORD(landing)].")
	return TRUE

/obj/item/heretic_path_relic/lock_key/proc/can_cut(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	return authorized(user) && COOLDOWN_FINISHED(src, relic_cooldown) && knowledge?.valid_user(user) && !knowledge.combat_resource

/obj/item/heretic_path_relic/lock_key/attack_self(mob/living/user)
	return cut_key(user)

/obj/item/heretic_path_relic/lock_key/proc/cut_key(mob/living/user)
	if(busy || !can_cut(user))
		return FALSE
	busy = TRUE
	user.visible_message(span_warning("[user] медленно проворачивает золотой ключ в собственной ладони."))
	var/completed = do_after(user, cutting_time, target = user, extra_checks = CALLBACK(src, PROC_REF(can_cut), user))
	busy = FALSE
	if(!completed || !can_cut(user))
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	user.adjustBruteLoss(8)
	knowledge.gain_combat_resource()
	COOLDOWN_START(src, relic_cooldown, 30 SECONDS)
	playsound(user, heretic_lock_sound("turn"), 40, TRUE)
	return TRUE

/datum/eldritch_knowledge/spell/lock_shackles
	name = "Замок на руках"
	summary = "Наручники: цели охоты на 12 секунд, любому другому на 3; цель сбита или стоит в вашей печати."
	details = list(
		"Цель в 3 клетках на виду: сбитая с ног, обессиленная, в клетке вашей печати или в середине Замкнутого двора.",
		"Полсекунды замок виден заранее: если цель ушла, он рассыпается, а перезарядка возвращается.",
		"Всё из рук падает; цель охоты скована 12 секунд, вырваться - 8 секунд. Любого другого замок держит 3 секунды.",
		"Если цель охоты у вашего порога или шкафа, открытого Ладонью, сердце за секунду уводит её в изнанку.",
		"Кусачки и нулевой жезл снимают замок сразу, товарищ растолкает за 2 секунды; защита от магии спасает от него.",
		"После выхода цель до минуты невосприимчива к замку и 15 секунд - к любому захвату. Перезарядка 40 секунд, с Засовом 30.",
	)
	role = HERETIC_ROLE_CAPTURE
	gain_text = "Привратник не запирал гостей. Он запирал им руки, и двери становились не нужны."
	cost = 2
	route = PATH_LOCK
	spell_to_add = /obj/effect/proc_holder/spell/pointed/heretic_lock/shackles

/datum/status_effect/heretic_lock_shackles
	var/held_since = 0
	id = "heretic_lock_shackles"
	duration = HERETIC_LOCK_SHACKLES_DURATION
	tick_interval = -1
	status_type = STATUS_EFFECT_UNIQUE
	on_remove_on_mob_delete = TRUE
	alert_type = null
	examine_text = span_warning("SUBJECTPRONOUN не может развести руки: запястья сжимает призрачный золотой замок. Кусачки срезают его, нулевой жезл снимает касанием, а растолкать можно за 2 секунды.")
	var/datum/weakref/lock_ref
	var/obj/item/restraints/handcuffs/heretic_lock/cuffs
	var/mutable_appearance/cuffs_overlay
	var/applied = FALSE

/datum/status_effect/heretic_lock_shackles/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_lock/knowledge)
	lock_ref = WEAKREF(knowledge)
	if(!knowledge?.shackles_long(new_owner))
		duration = HERETIC_LOCK_SHACKLES_OTHER
	return ..()

/datum/status_effect/heretic_lock_shackles/on_apply()
	. = ..()
	var/datum/eldritch_knowledge/base_lock/knowledge = lock_ref?.resolve()
	if(!. || !knowledge || !iscarbon(owner))
		return FALSE
	var/mob/living/carbon/prisoner = owner
	if(prisoner.handcuffed)
		return FALSE
	cuffs = new(prisoner)
	cuffs.hold_ref = WEAKREF(src)
	prisoner.handcuffed = cuffs
	prisoner.update_handcuffed()
	var/atom/movable/screen/alert/restrained/handcuffed/heretic_lock/cuffs_alert = prisoner.alerts["handcuffed"]
	if(istype(cuffs_alert))
		cuffs_alert.desc = "Золотой замок сковал ваши руки, пока не рассыплется сам: в них ничего не удержать. Нажмите, чтобы вырваться за [HERETIC_LOCK_SHACKLES_BREAKOUT / (1 SECONDS)] секунд. Кусачки срезают замок, нулевой жезл снимает касанием, товарищ растолкает вас за [HERETIC_CAPTURE_SHAKE_TIME / (1 SECONDS)] секунды."
	applied = TRUE
	held_since = world.time
	cuffs_overlay = mutable_appearance(cuffs.icon, cuffs.icon_state, -HANDCUFF_LAYER)
	owner.add_overlay(cuffs_overlay)
	knowledge.shackles += src
	RegisterSignal(owner, COMSIG_ATOM_ITEM_INTERACTION, PROC_REF(on_tool))
	RegisterSignals(owner, list(COMSIG_LIVING_HERETIC_SACRIFICE_STARTING, COMSIG_LIVING_HERETIC_CAPTURE_SHAKEN), PROC_REF(end_hold))
	heretic_capture_hold(owner, HERETIC_LOCK_CAPTURE)
	heretic_lock_click_fx(owner)
	owner.visible_message(span_danger("На руках [owner] защёлкивается призрачный золотой замок!"), span_userdanger("Ваши руки скованы призрачным замком!"))

/datum/status_effect/heretic_lock_shackles/proc/on_tool(mob/living/source, mob/living/user, obj/item/tool, params)
	SIGNAL_HANDLER
	var/cutting = tool.tool_behaviour == TOOL_WIRECUTTER
	if(!cutting && !istype(tool, /obj/item/nullrod))
		return NONE
	user.visible_message(span_warning("[user] [cutting ? "перекусывает" : "касается нулевым жезлом"] призрачный замок на [source], и тот рассыпается."), span_notice("Призрачный замок на [source] рассыпается."))
	log_game("[key_name(user)] снимает призрачные наручники Замка с [key_name(source)] ([tool.type]) в [AREACOORD(source)].")
	qdel(src)
	return TOOL_ACT_MELEE_CHAIN_BLOCKING

/datum/status_effect/heretic_lock_shackles/proc/end_hold(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/datum/status_effect/heretic_lock_shackles/on_remove()
	if(applied)
		UnregisterSignal(owner, list(COMSIG_ATOM_ITEM_INTERACTION, COMSIG_LIVING_HERETIC_SACRIFICE_STARTING, COMSIG_LIVING_HERETIC_CAPTURE_SHAKEN))
		heretic_capture_unhold(owner, HERETIC_LOCK_CAPTURE)
		owner.cut_overlay(cuffs_overlay)
		cuffs_overlay = null
		var/obj/item/restraints/held = cuffs
		cuffs = null
		if(!QDELETED(held))
			qdel(held)
		heretic_capture_release(owner, HERETIC_LOCK_CAPTURE, held_for = heretic_capture_held_for(held_since))
	var/datum/eldritch_knowledge/base_lock/knowledge = lock_ref?.resolve()
	knowledge?.shackles -= src
	lock_ref = null
	return ..()

/// item_state нет в restraints.dmi: на теле рисуется свой золотой замок, а не штатные наручники.
/obj/item/restraints/handcuffs/heretic_lock
	name = "phantom shackles"
	desc = "Призрачный золотой замок на запястьях. Он рассыпается сам через 3-12 секунд, кусачки срезают его, нулевой жезл снимает касанием, товарищ растолкает за 2 секунды, а вырваться можно, как из обычных наручников."
	icon = HERETIC_LOCK_EFFECTS_ICON
	icon_state = "lock_shackles"
	item_state = "lock_shackles"
	lefthand_file = 'modular_bluemoon/icons/obj/heretic_lock_shackles_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/obj/heretic_lock_shackles_righthand.dmi'
	item_flags = DROPDEL
	flags_1 = NONE
	custom_materials = null
	breakouttime = HERETIC_LOCK_SHACKLES_BREAKOUT
	restrained_alert = /atom/movable/screen/alert/restrained/handcuffed/heretic_lock
	var/datum/weakref/hold_ref

/atom/movable/screen/alert/restrained/handcuffed/heretic_lock
	name = "Призрачные наручники"
	desc = "Золотой замок сковал ваши руки: цель охоты еретика он держит 12 секунд, любого другого - 3. В руках ничего не удержать. Нажмите, чтобы вырваться за 8 секунд. Кусачки срезают замок, нулевой жезл снимает касанием, товарищ растолкает вас за 2 секунды."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "lock_shackled"

/obj/item/restraints/handcuffs/heretic_lock/Destroy()
	var/datum/status_effect/heretic_lock_shackles/hold = hold_ref?.resolve()
	hold_ref = null
	. = ..()
	if(!QDELETED(hold))
		qdel(hold)

/obj/effect/proc_holder/spell/pointed/heretic_lock/shackles
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "lock_shackles"
	name = "Замок на руках"
	desc = "Наведите на сбитую с ног или обессиленную цель в 3 клетках либо на цель в своей печати или в середине Замкнутого двора: через полсекунды смыкаются призрачные наручники, и всё из рук падает. Цели охоты наручники на 12 секунд, любому другому на 3 секунды. Кусачки и нулевой жезл снимают замок, товарищ растолкает за 2 секунды, вырваться можно за 8 секунд. Цель охоты у порога или открытого Ладонью шкафа сердце уводит в изнанку. Перезарядка 40 секунд, с Засовом 30."
	summary = "Наручники: цели охоты на 12 секунд, любому другому на 3; цель сбита или стоит в вашей печати."
	active_msg = "Выберите цель для призрачного замка."
	deactive_msg = "Замок гаснет в ладони."
	range = HERETIC_LOCK_SHACKLES_RANGE
	charge_max = HERETIC_LOCK_SHACKLES_COOLDOWN
	aim_assist = TRUE

/obj/effect/proc_holder/spell/pointed/heretic_lock/shackles/can_target(atom/target, mob/user, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/reason = knowledge ? knowledge.shackles_block_reason(user, target) : "Способность недоступна вашему пути или текущему телу."
	return heretic_check(user, !reason, silent, reason, target = target)

/obj/effect/proc_holder/spell/pointed/heretic_lock/shackles/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	if(!length(targets) || !knowledge?.shackle(user, targets[1], src))
		heretic_revert_cast(user, knowledge?.lock_failure)
		return
	charge_max = knowledge.shackles_cooldown()

/// Шлюз, консоль и мех забирают щелчок предметом себе, поэтому Хватка Замка идёт к ним мимо attackby.
/obj/item/melee/touch_attack/mansus_fist/pre_attack(atom/target, mob/living/user, params, attackchain_flags, damage_multiplier)
	. = ..()
	if(. & STOP_ATTACK_PROC_CHAIN)
		return
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock))
		return
	var/palm_target = istype(target, /obj/machinery/computer) || istype(target, /obj/machinery/turretid) || istype(target, /obj/vehicle/sealed/mecha)
	if(!istype(target, /obj/machinery/door/airlock) && !(palm_target && heretic.get_knowledge(/datum/eldritch_knowledge/lock_grasp)))
		return
	afterattack(target, user, TRUE, params)
	return . | STOP_ATTACK_PROC_CHAIN

/datum/eldritch_knowledge/spell/lock_release
	name = "Размыкание"
	summary = "Разрушает ваши видимые печати в 5 клетках: враги рядом получают 30 ушибов, со Створом 40 и отброс."
	details = list(
		"Урон приходит один раз за применение, сколько бы печатей ни стояло рядом.",
		"Стены закрывают от взрыва; союзники и защищённые от магии не страдают. Перезарядка 25 секунд.",
		"Одну печать, не трогая остальных, взрывает Открывающий удар по ней: секунда на месте, тот же урон.",
		"Здесь же кнопка «Выбрать ключ»: Засов, Отмычка или Створ, выбор до конца раунда.",
	)
	role = HERETIC_ROLE_ATTACK
	gain_text = "Однажды все засовы отодвинулись разом. Только тогда я услышал, сколько людей стояло у дверей."
	cost = 1
	route = PATH_LOCK
	spell_to_add = /obj/effect/proc_holder/spell/self/heretic_lock/release

/datum/eldritch_knowledge/lock_hinges
	name = "Петли лабиринта"
	summary = "Печатей до 10 и прочнее, разбитая захлопывается снова, а рука в «Обезоружить» поворачивает печать на петлях."
	details = list(
		"Предел печатей растёт с 4 до 10, прочность - с 60 до 90 и дальше по закалке.",
		"Разбитая врагом печать через 3 секунды встаёт на той же клетке, один раз и с прежним сроком, даже под человеком.",
		"Поворот: пустой рукой в «Обезоружить» по своей печати вплотную - она переходит на клетку дальше от вас.",
		"Стоящего там врага печать отталкивает на клетку; кого толкать некуда, тот остаётся в клетке вашей печати.",
		"Петли у печати одни: повёрнутая не захлопнется снова, захлопнувшаяся не повернётся. Поворот раз в 6 секунд.",
		"Нулевой жезл и снятие рукой в «Помощи» убирают печать насовсем.",
	)
	role = HERETIC_ROLE_PASSIVE
	gain_text = "Дом покоился на петлях. Привратник смазывал их тем, что оставалось от непрошеных гостей."
	cost = 2
	route = PATH_LOCK
	passive_values = list(90, 105, 120)
	passive_desc = "Прочность печатей 90 / 105 / 120."

/datum/eldritch_knowledge/lock_hinges/on_body_gain(mob/living/user)
	on_passive_upgrade(user)

/datum/eldritch_knowledge/lock_hinges/on_passive_upgrade(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	for(var/obj/structure/heretic_lock_seal/seal as anything in knowledge?.seals)
		var/damage = seal.max_integrity - seal.obj_integrity
		seal.max_integrity = passive_values[passive_level]
		seal.obj_integrity = max(0, seal.max_integrity - damage)

/datum/eldritch_knowledge/spell/lock_court
	name = "Замкнутый двор"
	summary = "За 2 ключа поднимает 8 печатей по краю квадрата 3×3 вокруг видимой точки в 5 клетках."
	details = list(
		"2 секунды будущие печати видны заранее; клетки с преградами пропускаются, стоящих накрывает.",
		"Нужны хотя бы 3 свободные клетки и место в общем пределе печатей.",
		"Цель в середине двора можно сковать Замком на руках, даже если она на ногах.",
		"Перезарядка 40 секунд.",
	)
	role = HERETIC_ROLE_CONTROL
	gain_text = "Я вышел во двор. Восемь дверей закрылись за мной, хотя вошёл я только через одну."
	cost = 2
	sacs_needed = HERETIC_PENULTIMATE_SACRIFICES
	route = PATH_LOCK
	spell_to_add = /obj/effect/proc_holder/spell/pointed/heretic_lock/court

/datum/eldritch_knowledge/final_eldritch/lock_final
	name = "Отпереть Лабиринт"
	summary = "До 16 печатей и 6 ключей, Размыкание на 45, а любой шлюз станции становится вашим выходом."
	details = list(
		"Нужны 3 назначенные души и 3 человеческих трупа на руне станции; обряд длится 30 секунд, и станция узнаёт, где он идёт.",
		"«Ключник»: стоя в шлюзе или рядом, выберите шлюз в 15 клетках на уровне; через секунду вы выходите из него.",
		"Заваренные, сломанные, неразрушимые шлюзы и зоны без телепортации не подходят; перезарядка 10 секунд.",
		"Запитанный шлюз за вами сам закрывается на болты на 8 секунд, если в проёме никого нет.",
		"Эти болты поднимают ИИ, пульт шлюзов или мультитул.",
		"«Дом без стен»: за 2 секунды до 16 печатей по краю 5×5 вокруг вас и полный запас ключей; раз в 60 секунд.",
	)
	role = HERETIC_ROLE_ASCENSION
	gain_text = "Привратник поклонился и исчез. Связка ключей осталась у меня, и каждая дверь Дома узнала нового хозяина."
	route = PATH_LOCK
	required_atoms = list(/mob/living/carbon/human, /mob/living/carbon/human, /mob/living/carbon/human)
	ascension_spells = list(/obj/effect/proc_holder/spell/self/heretic_lock/house, /obj/effect/proc_holder/spell/self/heretic_lock/keeper)
	var/datum/weakref/lock_knowledge_ref

/datum/eldritch_knowledge/final_eldritch/lock_final/on_body_gain(mob/living/user)
	. = ..()
	if(!finished || applied_body != user)
		return
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	if(!knowledge)
		return
	lock_knowledge_ref = WEAKREF(knowledge)
	knowledge.ascension_active = TRUE
	knowledge.combat_resource_max = 6
	knowledge.notify_resource_changed()
	user.AddComponent(/datum/component/heretic_lock_keeper)

/datum/eldritch_knowledge/final_eldritch/lock_final/on_body_lose(mob/living/user)
	var/mob/living/body = applied_body || user
	qdel(body?.GetComponent(/datum/component/heretic_lock_keeper))
	var/datum/eldritch_knowledge/base_lock/knowledge = lock_knowledge_ref?.resolve()
	lock_knowledge_ref = null
	if(knowledge)
		knowledge.ascension_active = FALSE
		knowledge.combat_resource_max = 4
		knowledge.combat_resource = min(knowledge.combat_resource, knowledge.combat_resource_max)
		knowledge.clear_lock_effects()
		knowledge.notify_resource_changed()
	return ..()

/obj/effect/proc_holder/spell/pointed/heretic_lock
	clothes_req = FALSE
	invocation_type = "none"
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "lock_seal"
	action_background_icon_state = "bg_ecult"
	range = HERETIC_LOCK_RANGE
	selection_type = "view"
	aim_assist = FALSE

/obj/effect/proc_holder/spell/pointed/heretic_lock/can_cast(mob/user, skipcharge, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	return ..() && heretic_check(user, knowledge?.valid_user(user, grab_cast_allowed(user, knowledge)), silent, "Способность недоступна вашему пути или текущему телу.")

/obj/effect/proc_holder/spell/pointed/heretic_lock/proc/grab_cast_allowed(mob/living/user, datum/eldritch_knowledge/base_lock/knowledge)
	return FALSE

/obj/effect/proc_holder/spell/pointed/heretic_lock/seal
	name = "Запечатать проход"
	summary = "За 1 ключ печать на полу в 5 клетках на 30 секунд."
	desc = "За 1 ключ создайте печать на свободном полу в пяти клетках на 30 секунд, даже под человеком - тогда он в клетке вашей печати. Одновременно до 4 печатей, с «Петлями лабиринта» - до 10, после вознесения - до 16. Еретики, слуги и антимагия проходят свободно. Снятая рукой в «Помощи» печать возвращает ключ. Перезарядка 8 секунд. Створ: раз в 5 секунд, а в крепкой хватке печать встаёт под держащим, рвёт хватку и отталкивает его."
	active_msg = "Укажите пол для печати: без преград, можно под человеком."
	deactive_msg = "Ключ возвращается в ладонь."
	charge_max = 8 SECONDS

/obj/effect/proc_holder/spell/pointed/heretic_lock/seal/grab_cast_allowed(mob/living/user, datum/eldritch_knowledge/base_lock/knowledge)
	return !isnull(knowledge?.gate_grabber(user))

/obj/effect/proc_holder/spell/pointed/heretic_lock/seal/can_target(atom/target, mob/user, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/mob/living/holder = knowledge?.gate_grabber(user)
	if(holder)
		if(!heretic_check(user, knowledge.combat_resource >= 1, silent, "Нужен 1 ключ; сейчас [knowledge.combat_resource]."))
			return FALSE
		return heretic_check(user, get_turf(target) == get_turf(holder), silent, "В хватке печать встаёт только под тем, кто вас держит.")
	if(!heretic_require_knowledge(user, silent, /datum/eldritch_knowledge/base_lock, 1))
		return FALSE
	if(!heretic_check(user, length(knowledge.seals) < knowledge.seal_limit(), silent, "Достигнут предел печатей: [length(knowledge.seals)]/[knowledge.seal_limit()]. Снимите свою печать пустой рукой на намерении помощи или дождитесь её исчезновения."))
		return FALSE
	return heretic_check(user, isturf(target) && knowledge.valid_seal_turf(target, user), silent, "Укажите видимый пол в пяти клетках от себя. Там, где стоит стена, машина или другая печать, печать не появится.")

/obj/effect/proc_holder/spell/pointed/heretic_lock/seal/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	if(knowledge?.gate_grabber(user))
		if(!knowledge.gate_seal(user))
			heretic_revert_cast(user, knowledge.lock_failure)
			return
	else if(!knowledge?.create_seal(targets[1], user))
		heretic_revert_cast(user)
		return
	charge_max = knowledge.seal_cooldown()

/obj/effect/proc_holder/spell/pointed/heretic_lock/bolt
	action_icon_state = "lock_bolt"
	name = "Открывающий удар"
	summary = "25 ожогов и 20 выносливости врагу в 5 клетках, открытый замок или взрыв своей печати."
	desc = "Наносит 25 ожогов и 20 урона выносливости видимому врагу либо открывает шлюз или запертый шкаф в пяти клетках. Проходит через ваши печати, накладывая за ними изученную метку Замка. Своя печать вместо этого размыкается после секунды неподвижной подготовки: 30 ушибов соседним врагам (со Створом 40 и отброс), без возврата ключа. Защищённого от магии не выбрать. Перезарядка 18 секунд."
	active_msg = "Выберите противника, замок или свою печать."
	deactive_msg = "Вы отпускаете невидимый ключ."
	charge_max = 18 SECONDS
	aim_assist = TRUE
	var/opening_seal = FALSE

/obj/effect/proc_holder/spell/pointed/heretic_lock/bolt/can_cast(mob/user, skipcharge, silent)
	return heretic_check(user, !opening_seal, silent, "Печать уже размыкается. Не двигайтесь до окончания подготовки.") && ..()

/obj/effect/proc_holder/spell/pointed/heretic_lock/bolt/proc/can_open_seal(mob/living/user, obj/structure/heretic_lock_seal/seal, turf/place)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/spell/lock_bolt/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/spell/lock_bolt)
	return !QDELETED(src) && knowledge?.granted_spell == src && !QDELETED(seal) && seal.loc == place && can_target(seal, user, TRUE)

/obj/effect/proc_holder/spell/pointed/heretic_lock/bolt/proc/clear_shot(atom/target, mob/living/user)
	if(!target || !isturf(target.loc) || !isturf(user.loc) || target.z != user.z || get_dist(target, user) > range || !(target in view(range, user)))
		return FALSE
	var/turf/target_turf = get_turf(target)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	for(var/turf/place as anything in get_line(user, target))
		if(place == get_turf(user) || place == target_turf)
			continue
		if(place.density || place.is_blocked_turf(exclude_mobs = TRUE, ignore_atoms = knowledge?.seals))
			return FALSE
	return TRUE

/obj/effect/proc_holder/spell/pointed/heretic_lock/bolt/can_target(atom/target, mob/living/user, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	if(!knowledge?.valid_user(user) || !clear_shot(target, user))
		return heretic_check(user, FALSE, silent, "Выберите противника, запертый шлюз, шкаф или свою печать на прямой линии.")
	if(istype(target, /obj/structure/heretic_lock_seal))
		var/obj/structure/heretic_lock_seal/seal = target
		return heretic_check(user, (seal in knowledge.seals) && seal.knowledge_ref?.resolve() == knowledge, silent, "Разомкнуть можно только собственную печать.")
	if(!isliving(target))
		return heretic_check(user, knowledge.can_open_lock(target, user), silent, "Выберите противника, запертый шлюз, шкаф или свою печать на прямой линии.")
	var/mob/living/victim = target
	if(!heretic_check(user, victim != user && victim.stat != DEAD && !heretic_mansus_ally(user, victim), silent, "Выберите противника, запертый шлюз, шкаф или свою печать на прямой линии.", target = victim))
		return FALSE
	return heretic_check(user, heretic_can_affect(user, victim, chargecost = 0), silent, "Цель защищена от магии: удар её не достанет.", target = victim)

/obj/effect/proc_holder/spell/pointed/heretic_lock/bolt/cast(list/targets, mob/living/user)
	if(!length(targets) || opening_seal)
		return
	var/atom/target = targets[1]
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	if(!can_target(target, user, TRUE))
		heretic_revert_cast(user)
		return
	if(istype(target, /obj/structure/heretic_lock_seal))
		var/obj/structure/heretic_lock_seal/seal = target
		var/turf/place = get_turf(seal)
		if(!can_open_seal(user, seal, place))
			heretic_revert_cast(user)
			return
		opening_seal = TRUE
		new /obj/effect/temp_visual/heretic_lock/warning(place)
		seal.visible_message(span_danger("Зубья печати раздвигаются, готовясь ударить наружу!"))
		playsound(seal, heretic_lock_sound("ratchet"), 45, TRUE)
		var/completed = do_after(user, 1 SECONDS, target = user, extra_checks = CALLBACK(src, PROC_REF(can_open_seal), user, seal, place))
		if(QDELETED(src))
			return
		opening_seal = FALSE
		if(!completed || !can_open_seal(user, seal, place) || !knowledge.release_seals(user, seal))
			heretic_revert_cast(user, "Размыкание прервано или печать больше недоступна.")
		return
	if(isliving(target))
		if(!heretic_can_affect(user, target))
			heretic_revert_cast(user, "Цель защищена от магии: удар её не достанет.")
			return
		var/mob/living/victim = target
		victim.adjustFireLoss(25)
		victim.adjustStaminaLoss(20)
		if(heretic.get_knowledge(/datum/eldritch_knowledge/lock_mark))
			var/list/trajectory = get_line(user, target)
			for(var/obj/structure/heretic_lock_seal/seal as anything in knowledge.seals)
				if(seal.loc != user.loc && (seal.loc in trajectory))
					victim.apply_status_effect(/datum/status_effect/eldritch/lock, knowledge)
					break
		log_combat(user, victim, "поразил Открывающим ударом")
	else if(!knowledge.open_lock(target, user))
		heretic_revert_cast(user)
		return
	for(var/turf/place as anything in get_line(user, target))
		new /obj/effect/temp_visual/heretic_lock/release(place)
	playsound(user, heretic_lock_sound("strike"), 50, TRUE)

/obj/effect/proc_holder/spell/pointed/heretic_lock/court
	action_icon_state = "lock_court"
	name = "Замкнутый двор"
	summary = "За 2 ключа 8 печатей по краю квадрата 3×3 вокруг выбранной точки."
	desc = "За 2 ключа после 2 секунд предупреждения поднимает печати по краю квадрата 3×3. Клетки с преградами остаются проходами, стоящих на краю печать накрывает; нужен запас лимита печатей. Перезарядка 40 секунд."
	active_msg = "Выберите центр двора."
	deactive_msg = "Очертания двора исчезают."
	charge_max = 40 SECONDS
	self_castable = TRUE

/obj/effect/proc_holder/spell/pointed/heretic_lock/court/can_target(atom/target, mob/living/user, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	if(!isturf(target) || !knowledge || knowledge.court_busy || knowledge.combat_resource < 2)
		return heretic_check(user, FALSE, silent, "Двор требует 2 ключа, минимум три свободных клетки для печатей и место в их общем пределе.")
	var/list/positions = knowledge.court_turfs(target, user)
	return heretic_check(user, length(positions) >= 3 && length(knowledge.seals) + length(positions) <= knowledge.seal_limit(), silent, "Двор требует 2 ключа, минимум три свободных клетки для печатей и место в их общем пределе.")

/obj/effect/proc_holder/spell/pointed/heretic_lock/court/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	if(!can_target(targets[1], user, TRUE))
		heretic_revert_cast(user)
		return
	var/list/positions = knowledge.court_turfs(targets[1], user)
	var/generation = knowledge.court_generation
	knowledge.court_busy = TRUE
	for(var/turf/place as anything in positions)
		new /obj/effect/temp_visual/heretic_lock/warning(place)
	playsound(targets[1], heretic_lock_sound("ratchet"), HERETIC_LOCK_COURT_TELEGRAPH_VOLUME, TRUE)
	var/completed = do_after(user, 2 SECONDS, target = user)
	if(QDELETED(knowledge))
		return
	if(generation == knowledge.court_generation)
		knowledge.court_busy = FALSE
	if(QDELETED(src))
		return
	if(!completed || !knowledge.raise_court(user, positions, expected_generation = generation, center = targets[1]))
		heretic_revert_cast(user)

/obj/effect/proc_holder/spell/self/heretic_lock
	clothes_req = FALSE
	invocation_type = "none"
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "lock_release"
	action_background_icon_state = "bg_ecult"

/obj/effect/proc_holder/spell/self/heretic_lock/can_cast(mob/user, skipcharge, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	return ..() && heretic_check(user, knowledge?.valid_user(user), silent, "Способность недоступна вашему пути или текущему телу.")

/obj/effect/proc_holder/spell/self/heretic_lock/release
	name = "Размыкание"
	summary = "Ваши видимые печати взрываются: 30 ушибов врагам рядом, со Створом 40 и отброс."
	desc = "Разрушьте собственные видимые печати в пяти клетках. Враги рядом с ними получают 30 ушибов, один раз за применение. Со Створом - 40 ушибов и отброс на клетку от печати. Перезарядка 25 секунд."
	charge_max = 25 SECONDS

/obj/effect/proc_holder/spell/self/heretic_lock/release/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	if(!knowledge?.release_seals(user))
		heretic_revert_cast(user)

/obj/effect/proc_holder/spell/self/heretic_lock/keeper
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "lock_keeper"
	name = "Ключник"
	summary = "Выход из другого шлюза в 15 клеток на уровне через секунду на месте."
	desc = "Стоя в шлюзе или рядом с ним, выберите другой шлюз в пятнадцати клетках на этом уровне. Оба шлюза вспыхивают золотой скважиной, и после секунды неподвижности вы выходите из выбранного. Заваренные, сломанные и неразрушимые шлюзы и помещения без телепортации не подходят. Перезарядка 10 секунд."
	charge_max = HERETIC_LOCK_KEEPER_COOLDOWN
	var/choosing = FALSE

/obj/effect/proc_holder/spell/self/heretic_lock/keeper/can_cast(mob/user, skipcharge, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	if(!..() || !heretic_check(user, knowledge?.ascension_active, silent, "Сначала завершите вознесение.") || !heretic_check(user, !choosing, silent, "Выход уже выбирается."))
		return FALSE
	return heretic_check(user, knowledge.keeper_entry(user), silent, "Встаньте в шлюзе или рядом с ним. Заваренный, сломанный или неразрушимый шлюз и помещение без телепортации не подходят.")

/obj/effect/proc_holder/spell/self/heretic_lock/keeper/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	var/list/destinations = knowledge?.keeper_destinations(user)
	if(!length(destinations) || !user.client)
		heretic_revert_cast(user, "В пятнадцати клетках на этом уровне нет другого шлюза, открытого для перехода.")
		return
	choosing = TRUE
	var/choice = tgui_input_list(user, "Из какого шлюза выйти?", name, destinations, timeout = HERETIC_LOCK_KEEPER_COOLDOWN)
	if(QDELETED(src))
		return
	pass_through(user, knowledge, choice ? destinations[choice] : null)

/// Выбор держится до конца подготовки: иначе откат успевает закончиться и открыть второй переход.
/obj/effect/proc_holder/spell/self/heretic_lock/keeper/proc/pass_through(mob/living/user, datum/eldritch_knowledge/base_lock/knowledge, obj/machinery/door/airlock/exit)
	choosing = TRUE
	var/travelled = exit && !QDELETED(knowledge) && knowledge.keeper_travel(user, exit)
	if(QDELETED(src))
		return
	choosing = FALSE
	if(!exit)
		heretic_revert_cast(user, "Выход не выбран.")
		return
	if(!travelled)
		heretic_revert_cast(user, "Переход сорван: вы сошли с места, выход заварен или сломан.")
		return
	charge_counter = 0
	start_recharge()

/obj/effect/proc_holder/spell/self/heretic_lock/house
	action_icon_state = "lock_ascension"
	name = "Дом без стен"
	summary = "До 16 печатей по краю 5×5 вокруг вас и полный запас ключей."
	desc = "После 2 секунд предупреждения окружите себя до 16 печатями по краю квадрата 5×5, бесплатно. Прежние печати занимают общий лимит. Успех восполняет запас до 6 ключей. Перезарядка 60 секунд."
	charge_max = 60 SECONDS

/obj/effect/proc_holder/spell/self/heretic_lock/house/can_cast(mob/user, skipcharge, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	return ..() && heretic_check(user, knowledge?.ascension_active, silent, "Сначала завершите вознесение.") && heretic_check(user, !knowledge.court_busy, silent, "Предыдущий двор ещё создаётся.")

/obj/effect/proc_holder/spell/self/heretic_lock/house/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_lock/knowledge = heretic?.get_knowledge(/datum/eldritch_knowledge/base_lock)
	if(!knowledge?.ascension_active || knowledge.court_busy)
		heretic_revert_cast(user)
		return
	var/turf/center = get_turf(user)
	var/list/positions = knowledge.court_turfs(center, user, radius = 2)
	var/generation = knowledge.court_generation
	if(length(positions) < 3 || length(positions) + length(knowledge.seals) > knowledge.seal_limit())
		heretic_revert_cast(user)
		return
	knowledge.court_busy = TRUE
	for(var/turf/place as anything in positions)
		new /obj/effect/temp_visual/heretic_lock/warning(place)
	var/obj/effect/temp_visual/heretic_lock_house_key/key = new(get_turf(user))
	playsound(user, heretic_lock_sound("turn"), HERETIC_LOCK_HOUSE_TELEGRAPH_VOLUME, TRUE)
	var/completed = do_after(user, 2 SECONDS, target = user)
	if(QDELETED(knowledge))
		key.release(FALSE)
		return
	if(generation == knowledge.court_generation)
		knowledge.court_busy = FALSE
	if(QDELETED(src))
		key.release(FALSE)
		return
	if(!completed || !knowledge.ascension_active || !knowledge.raise_court(user, positions, key_cost = 0, expected_generation = generation, radius = 2, room_volume = HERETIC_LOCK_HOUSE_ROOM_VOLUME))
		key.release(FALSE)
		heretic_revert_cast(user)
		return
	key.release(TRUE)
	knowledge.house_raised_fx(user, positions)
	heretic_sky_event_for(user, /datum/eldritch_knowledge/final_eldritch/lock_final)
	knowledge.gain_combat_resource(knowledge.combat_resource_max)

#undef HERETIC_LOCK_RANGE
#undef HERETIC_LOCK_COURT_RADIUS
#undef HERETIC_LOCK_SEAL_LIFETIME
#undef HERETIC_LOCK_BASE_LIMIT
#undef HERETIC_LOCK_UPGRADED_LIMIT
#undef HERETIC_LOCK_ASCENDED_LIMIT
#undef HERETIC_LOCK_GRASP_BOLT_TIME
#undef HERETIC_LOCK_HARVEST_COOLDOWN
#undef HERETIC_LOCK_KEEPER_SEAL_DELAY
#undef HERETIC_LOCK_KEEPER_CLOSE_WAIT
#undef HERETIC_LOCK_PORTAL_OPEN
#undef HERETIC_LOCK_PORTAL_CLOSE
#undef HERETIC_LOCK_PORTAL_FAILSAFE
#undef HERETIC_LOCK_PORTAL_START
#undef HERETIC_LOCK_PORTAL_FLARE
#undef HERETIC_LOCK_PORTAL_FLARE_SHARE
#undef HERETIC_LOCK_PORTAL_CLICK
#undef HERETIC_LOCK_PORTAL_LIGHT_RANGE
#undef HERETIC_LOCK_PORTAL_LIGHT_POWER
#undef HERETIC_LOCK_THREAD_SNAP
#undef HERETIC_LOCK_DISSOLVE_TIME
#undef HERETIC_LOCK_DISSOLVE_SQUEEZE
#undef HERETIC_LOCK_DISSOLVE_STRETCH
#undef HERETIC_LOCK_DISSOLVE_RISE
#undef HERETIC_LOCK_REFORM_TIME
#undef HERETIC_LOCK_REFORM_WIDE
#undef HERETIC_LOCK_REFORM_FLAT
#undef HERETIC_LOCK_REFORM_RADIUS
#undef HERETIC_LOCK_REFORM_ARMS
#undef HERETIC_LOCK_REFORM_SWIRL
#undef HERETIC_LOCK_GHOST_ALPHA
#undef HERETIC_LOCK_STREAM_TIME
#undef HERETIC_LOCK_ARRIVAL_FLASH_RANGE
#undef HERETIC_LOCK_ARRIVAL_FLASH_POWER
#undef HERETIC_LOCK_ARRIVAL_FLASH_TIME
#undef HERETIC_LOCK_CLICK_TIME
#undef HERETIC_LOCK_KEY_HEIGHT
#undef HERETIC_LOCK_KEY_SINK
#undef HERETIC_LOCK_KEY_APPEAR
#undef HERETIC_LOCK_KEY_HOLD
#undef HERETIC_LOCK_KEY_RELEASE
#undef HERETIC_LOCK_KEY_FAILSAFE
#undef HERETIC_LOCK_KEY_START
#undef HERETIC_LOCK_KEY_SINK_SCALE
#undef HERETIC_LOCK_HOUSE_WAVE_RADIUS
#undef HERETIC_LOCK_HOUSE_WAVE_TIME
#undef HERETIC_LOCK_HOUSE_FLASH_RANGE
#undef HERETIC_LOCK_HOUSE_FLASH_POWER
#undef HERETIC_LOCK_HOUSE_FLASH_TIME
#undef HERETIC_LOCK_HOUSE_QUAKE
#undef HERETIC_LOCK_HOUSE_QUAKE_RADIUS
#undef HERETIC_LOCK_HOUSE_QUAKE_TIME
#undef HERETIC_LOCK_HOUSE_RISE
#undef HERETIC_LOCK_HOUSE_RISE_SWEEP
#undef HERETIC_LOCK_HOUSE_GLINT_SWEEP
#undef HERETIC_LOCK_HOUSE_GLINT_TIME
#undef HERETIC_LOCK_SEAL_SQUASH
#undef HERETIC_LOCK_SWING_TIME
#undef HERETIC_LOCK_DOOR_CRAFT
#undef HERETIC_LOCK_DOOR_CLUE
#undef HERETIC_LOCK_CAPTURE
#undef HERETIC_LOCK_ROOM_RANGE
#undef HERETIC_LOCK_PILOT_KNOCKDOWN
#undef HERETIC_LOCK_EFFECTS_ICON
#undef HERETIC_LOCK_COURT_TELEGRAPH_VOLUME
#undef HERETIC_LOCK_HOUSE_TELEGRAPH_VOLUME
#undef HERETIC_LOCK_COURT_ROOM_VOLUME
#undef HERETIC_LOCK_HOUSE_ROOM_VOLUME
