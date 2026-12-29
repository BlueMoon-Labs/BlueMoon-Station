#define HERETIC_TIDE_RANGE 5
#define HERETIC_TIDE_CHANNEL_MOVEMENT 2
#define HERETIC_TIDE_WAVE_RADIUS 2
#define HERETIC_TIDE_RELEASE_COST 2
#define HERETIC_TIDE_HARVEST_TIME (6 SECONDS)
#define HERETIC_TIDE_WELL_LIFETIME (12 SECONDS)
#define HERETIC_TIDE_WELL_INTERVAL (2 SECONDS)
#define HERETIC_TIDE_ASCENDED_CAPACITY 8
#define HERETIC_TIDE_PUDDLE_TIME (15 SECONDS)
#define HERETIC_TIDE_PRESSURE_INTERVAL (12 SECONDS)
#define HERETIC_TIDE_COLLISION_DAMAGE 8
#define HERETIC_TIDE_PUDDLE_RISE (0.3 SECONDS)
#define HERETIC_TIDE_PUDDLE_DRAIN (0.6 SECONDS)
#define HERETIC_TIDE_PUDDLE_DRAIN_SCALE 0.85
#define HERETIC_TIDE_STEP_SPLASH_COOLDOWN (0.3 SECONDS)
#define HERETIC_TIDE_SWELL_TIME (0.6 SECONDS)
#define HERETIC_TIDE_VOICE_WAVE_TIME (0.9 SECONDS)
#define HERETIC_TIDE_VOICE_FLASH_RANGE 5
#define HERETIC_TIDE_VOICE_FLASH_POWER 1.5
#define HERETIC_TIDE_VOICE_FLASH_TIME (0.5 SECONDS)
#define HERETIC_TIDE_VOICE_QUAKE 0.15
#define HERETIC_TIDE_VOICE_QUAKE_RADIUS 7
#define HERETIC_TIDE_VOICE_QUAKE_TIME (0.4 SECONDS)
#define HERETIC_TIDE_DELUGE_CHANNEL (1 SECONDS)
#define HERETIC_TIDE_SEA_RADIUS 4
#define HERETIC_TIDE_SEA_LIFETIME (15 SECONDS)
#define HERETIC_TIDE_SEA_PRESSURE_INTERVAL (4 SECONDS)
#define HERETIC_TIDE_BREACH_CRAFT "tide_breach"
#define HERETIC_TIDE_SOURCES_DATIVE "раковине, душу, туалету, кулеру, баку или лотку гидропоники"
#define HERETIC_TIDE_BREACH_CLUE "Вода не уходит в слив и темнее обычной. Перекрыть её можно гаечным ключом, сваркой, шваброй или нулевым жезлом."
#define HERETIC_TIDE_BREACH_WATER_TIME (HERETIC_TIDE_BREACH_REFRESH * 2)
#define HERETIC_TIDE_SPRING_CRAFT "tide_spring"
#define HERETIC_TIDE_SPRING_CLUE "Из источника воды бьёт чёрная вода. Перекройте источник гаечным ключом, заварите сваркой, уберите шваброй или коснитесь нулевым жезлом."
#define HERETIC_TIDE_SPRING_VOLUME 35
#define HERETIC_TIDE_CAPTURE "tide"
#define HERETIC_TIDE_DROWN_RANGE 4
#define HERETIC_TIDE_DROWN_COST 2
#define HERETIC_TIDE_DROWN_COOLDOWN (40 SECONDS)
#define HERETIC_TIDE_DROWN_TRAIT "heretic_tide_drowning"
#define HERETIC_TIDE_CURRENT_RANGE 8
#define HERETIC_TIDE_CURRENT_INTERVAL (1 SECONDS)
#define HERETIC_TIDE_CURRENT_COOLDOWN (30 SECONDS)
#define HERETIC_TIDE_DIVE_TIME (1.5 SECONDS)
#define HERETIC_TIDE_DIVE_REACH 1
#define HERETIC_TIDE_CHOKE_RISE 8
#define HERETIC_TIDE_SPIT_TIME (1.2 SECONDS)
#define HERETIC_TIDE_SPIT_VOLUME 40
#define HERETIC_TIDE_SPILL_DELAY (0.3 SECONDS)
#define HERETIC_TIDE_SPILL_TIME (1.3 SECONDS)
#define HERETIC_TIDE_SPILL_AHEAD 9
#define HERETIC_TIDE_SPILL_FRONT 4
#define HERETIC_TIDE_SPILL_BEHIND 2
#define HERETIC_TIDE_LYING_HEAD_EAST 90
#define HERETIC_TIDE_UNDERTOW_SLOWDOWN 3
#define HERETIC_TIDE_WADE_KNEE 1
#define HERETIC_TIDE_WADE_CHEST 2
#define HERETIC_TIDE_SUBMERGE_DELAY (2 SECONDS)
#define HERETIC_TIDE_SUBMERGE_REACH 1
#define HERETIC_TIDE_DEPTH_ALERT "heretic_tide_depth"
#define HERETIC_TIDE_RELEASE_VOLUME 65
#define HERETIC_TIDE_BREACH_VOLUME 50
#define HERETIC_TIDE_GURGLE_VOLUME 35
#define HERETIC_TIDE_WELL_PULSE_VOLUME 45
#define HERETIC_TIDE_WELL_DRAIN_VOLUME 40
#define HERETIC_TIDE_WELL_DRAIN_TIME (0.8 SECONDS)
#define HERETIC_TIDE_WELL_DRAIN_SCALE 0.4
#define HERETIC_TIDE_PUDDLE_SPREAD_SCALE 0.6

/// Свои звуки событий Пучины: у каждого события свой файл, без брызг tg и без звука хватки.
GLOBAL_LIST_INIT(heretic_tide_event_sounds, list(
	"current" = 'modular_bluemoon/sound/heretic/tide_current.ogg',
	"drown" = 'modular_bluemoon/sound/heretic/tide_drown.ogg',
	"spit" = 'modular_bluemoon/sound/heretic/tide_spit.ogg',
	"drain" = 'modular_bluemoon/sound/heretic/tide_drain.ogg',
))

/datum/heretic_path/tide
	id = PATH_TIDE
	deed_type = /datum/heretic_deed/tide
	name = "Пучина"
	tagline = "Затапливает отделы чёрной водой, топит в ней врагов и уходит в слив."
	craft_summary = "Хватка по раковине, душу, туалету, кулеру, баку или лотку гидропоники - прорыв на 5 минут, их до 3 (Сток - 5)."
	capture_summary = "Сброс тянет к вам, Захлёб через секунду немит, а в вашей воде кладёт на дно; сердце уводит в изнанку."
	escape_summary = "Уйти в слив: от своего прорыва к другому за 1,5 секунды, на другой этаж за 3; из изнанки - к прорыву."
	strength_points = list(
		"Прорыв 5 минут держит чёрную воду, Хватка по нему продлевает срок; враги в ней вязнут, вы быстрее.",
		"Сброс валит с ног и тянет врагов вплотную - сразу под Захлёб и сердце; колокол меняет его на отталкивание.",
		"Своя вода - прорыв, метка, Течение, море, изнанка: Захлёб в ней кладёт цель на дно до беспамятства.",
		"Уйти в слив можно с первой ступени, в том числе на другой этаж станции.",
		"С Тысячей саженей вы лечитесь на глубине своей воды и бьёте оттуда Сбросом бесплатно.",
		"Вознесение открывает родники в общих отсеках станции: пока они бьют, вас лечит вода прорывов, родников и моря.",
	)
	weakness_points = list(
		"Прорыв виден: вода не уходит в слив; ключ, сварка, швабра или нулевой жезл по источнику его закрывают.",
		"Захлёб срывают 1,5 секунды на сухом (можно волоком), святая вода, нулевой жезл, растолкать за 2 секунды.",
		"Крепкий захват и наручники отнимают силы пути; из слабого захвата в слив уйти можно, со Стоком и из крепкого.",
		"Лечитесь только неподвижно на глубине, а волны быстро расходуют давление.",
		"Обрушение выдаёт себя за секунду; воду вознёсшегося держат стены, окна, двери и машины.",
		"Половодье объявляют всей станции: перекрытые родники и прорывы лишают вознёсшегося лечения.",
	)
	knowledge = list(
		/datum/eldritch_knowledge/base_tide,
		/datum/eldritch_knowledge/tide_grasp,
		/datum/eldritch_knowledge/spell/tide_drown,
		/datum/eldritch_knowledge/tide_mark,
		/datum/eldritch_knowledge/tide_bell,
		/datum/eldritch_knowledge/spell/tide_current,
		/datum/eldritch_knowledge/spell/tide_well,
		/datum/eldritch_knowledge/tide_depth,
		/datum/eldritch_knowledge/spell/tide_deluge,
		/datum/eldritch_knowledge/final_eldritch/tide_final,
	)

/datum/eldritch_knowledge/base_tide
	name = "Берег без солнца"
	summary = "Сброс давления тянет врагов волной; Хватка по источнику воды открывает прорыв с чёрной водой."
	details = list(
		"Нож и лист металла создают гарпунный клинок; из изнанки вы выходите к своему прорыву.",
		"Сброс тянет врагов к вам и оставляет скользкую лужу; намокшие 8 секунд медленнее, вы на воде не скользите.",
		"Прорыв у любого источника воды 5 минут поит чёрной водой 2 клетки.",
		"Прорывов до 3 (со Стоком 5), новый вытесняет старый, Хватка по своему продлевает его на 5 минут; смерть их не закрывает.",
		"Вода натекает раз в 20 секунд, враги в ней вязнут; ключ, сварка, швабра или нулевой жезл по источнику её закрывают.",
		"Уйти в слив доступен сразу: 2 давления, перезарядка 60 секунд; на другой этаж +1 давление и 3 секунды.",
	)
	role = HERETIC_ROLE_CRAFT
	gain_text = "Море ушло, но я всё ещё слышал, как оно дышит под моими ногами."
	route = PATH_TIDE
	required_atoms = list(/obj/item/kitchen/knife, /obj/item/stack/sheet/metal)
	result_atoms = list(/obj/item/melee/sickly_blade/tide)
	combat_resource = 2
	combat_resource_name = "Давление"
	resource_rules = list(
		"Начальный запас 2 из 4, единица возвращается за 12 секунд, с Тысячей саженей быстрее; смерть сбрасывает запас.",
		"Клинок даёт единицу раз в 6 секунд, Хватка глубины - 2, взрыв метки - 1.",
		"Сброс, Захлебнуться и водоворот стоят 2, Уйти в слив - 2, с Течением 1, на другой этаж ещё +1; со Стоком на 1 дешевле.",
		"Обрушение расходует весь запас, минимум 2; Сброс с глубины Тысячи саженей бесплатный.",
	)
	combat_resource_action = /obj/effect/proc_holder/spell/self/heretic_tide/release
	grasp_visual = /obj/effect/temp_visual/heretic_tide/grasp
	grasp_sound = 'modular_bluemoon/sound/heretic/tide_grasp.ogg'
	grasp_catchphrase = "GE'LME SA'UKIA"
	var/mob/living/tide_body
	var/obj/structure/heretic_tide_well/active_well
	var/list/datum/status_effect/heretic_drenched/drenched = list()
	var/list/datum/status_effect/eldritch/tide/marks = list()
	var/list/obj/effect/heretic_tide_puddle/sea/sea = list()
	/// Источники с ремеслом «tide_breach», старейший первым; значение - прорыв.
	var/list/atom/breaches = list()
	/// Родники половодья: прорывы без срока и вне предела, значение - прорыв.
	var/list/atom/springs = list()
	var/spring_tide = FALSE
	var/spring_tide_receded = FALSE
	var/list/datum/status_effect/heretic_tide_drowning/drownings = list()
	var/list/obj/effect/heretic_tide_current/current_cells = list()
	var/obj/effect/proc_holder/spell/self/heretic_tide/dive/dive_power
	var/current_pulse_timer
	var/current_expiry_timer
	var/tide_failure
	var/inward_tide = TRUE
	var/tide_generation = 0
	var/ascension_active = FALSE
	var/submerged = FALSE
	var/submerge_timer
	var/list/obj/effect/abstract/heretic_vfx_attached/tide_immerse/depth_water
	var/static/list/water_sources = typecacheof(list(
		/obj/structure/sink,
		/obj/machinery/shower,
		/obj/structure/reagent_dispensers/watertank,
		/obj/structure/reagent_dispensers/water_cooler,
		/obj/structure/toilet,
		/obj/machinery/hydroponics,
	))
	var/static/list/release_sounds = list(
		'modular_bluemoon/sound/heretic/tide_release1.ogg',
		'modular_bluemoon/sound/heretic/tide_release2.ogg',
		'modular_bluemoon/sound/heretic/tide_release3.ogg',
	)
	COOLDOWN_DECLARE(ascended_pressure)
	COOLDOWN_DECLARE(drain_pull_cooldown)

/datum/eldritch_knowledge/base_tide/on_body_gain(mob/living/user)
	if(!user?.mind || tide_body == user)
		return
	if(tide_body)
		on_body_lose(tide_body)
	tide_body = user
	ADD_TRAIT(user, TRAIT_NOSLIPWATER, REF(src))
	RegisterSignal(user, COMSIG_PARENT_QDELETING, PROC_REF(on_body_deleted))
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(on_body_moved))
	grant_combat_power(user)
	grant_dive(user)
	update_capacity()
	COOLDOWN_START(src, ascended_pressure, HERETIC_TIDE_PRESSURE_INTERVAL)

/datum/eldritch_knowledge/base_tide/on_body_lose(mob/living/user)
	surface()
	if(tide_body)
		UnregisterSignal(tide_body, list(COMSIG_PARENT_QDELETING, COMSIG_MOVABLE_MOVED))
		REMOVE_TRAIT(tide_body, TRAIT_NOSLIPWATER, REF(src))
		tide_body.remove_movespeed_modifier(/datum/movespeed_modifier/heretic_tide_sea)
	tide_body = null
	remove_combat_power()
	QDEL_NULL(dive_power)
	clear_tide()

/datum/eldritch_knowledge/base_tide/proc/on_body_deleted(datum/source)
	SIGNAL_HANDLER
	on_body_lose(tide_body)

/datum/eldritch_knowledge/base_tide/on_death(mob/user)
	clear_tide()
	combat_resource = 0
	notify_resource_changed()

/datum/eldritch_knowledge/base_tide/Destroy()
	on_body_lose(tide_body)
	for(var/atom/source as anything in drains())
		close_breach(source)
	return ..()

/datum/eldritch_knowledge/base_tide/proc/clear_tide()
	tide_generation++
	surface()
	QDEL_NULL(active_well)
	for(var/datum/status_effect/heretic_drenched/effect as anything in drenched.Copy())
		qdel(effect)
	drenched.Cut()
	for(var/datum/status_effect/eldritch/tide/mark as anything in marks.Copy())
		qdel(mark)
	marks.Cut()
	for(var/datum/status_effect/heretic_tide_drowning/drowning as anything in drownings.Copy())
		qdel(drowning)
	drownings.Cut()
	QDEL_LIST(sea)
	clear_current()

/datum/eldritch_knowledge/base_tide/proc/can_use(mob/living/user, ignore_grab = FALSE)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	return !QDELETED(src) && isliving(user) && user == tide_body && !heretic_incapacitated(user, ignore_grab) && isturf(user.loc) && heretic?.selected_path == PATH_TIDE && heretic.get_knowledge(type) == src

/// Крепкий захват называется прямо: без причины отказ выглядит как поломка.
/datum/eldritch_knowledge/base_tide/proc/use_block_reason(mob/living/user)
	if(can_use(user))
		return null
	if(isliving(user) && user == tide_body && user.pulledby?.grab_state >= GRAB_AGGRESSIVE && !heretic_incapacitated(user, TRUE))
		return "Вас крепко держат: пока не вырветесь из захвата, силы Пучины недоступны. Из слабого захвата уйти в слив можно[subpath_is(HERETIC_SUBPATH_TIDE_DRAIN) ? ", со Стоком - и из крепкого, если стоите в своей воде" : ""]."
	var/containment = user == tide_body ? heretic_containment_reason(user) : null
	if(containment)
		return containment
	return "Способность недоступна вашему пути или текущему телу."

/datum/eldritch_knowledge/base_tide/proc/grant_dive(mob/living/user)
	if(!user.mind || !QDELETED(dive_power))
		return
	dive_power = new
	user.mind.AddSpell(dive_power)
	update_dive()

/datum/eldritch_knowledge/base_tide/proc/flowing()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(tide_body)
	var/datum/eldritch_knowledge/current = heretic?.get_knowledge(/datum/eldritch_knowledge/spell/tide_current)
	return !QDELETED(current)

/datum/eldritch_knowledge/base_tide/proc/dive_cost(atom/from_breach, atom/to_breach, mob/living/user)
	. = flowing() ? HERETIC_TIDE_DIVE_FLOW_COST : HERETIC_TIDE_DIVE_COST
	if(subpath_is(HERETIC_SUBPATH_TIDE_DRAIN))
		. = max(1, . - 1)
	. += other_floor(from_breach, to_breach) ? HERETIC_TIDE_DIVE_FLOOR_COST : 0
	. += grab_dive(user) ? HERETIC_TIDE_DRAIN_GRAB_COST : 0

/// Сток: в своей воде уход в слив рвёт и крепкую хватку.
/datum/eldritch_knowledge/base_tide/proc/grab_dive(mob/living/user)
	return user && user == tide_body && user.pulledby?.grab_state >= GRAB_AGGRESSIVE && subpath_is(HERETIC_SUBPATH_TIDE_DRAIN) && on_own_water(user)

/datum/eldritch_knowledge/base_tide/proc/breach_limit()
	return subpath_is(HERETIC_SUBPATH_TIDE_DRAIN) ? HERETIC_TIDE_DRAIN_BREACH_LIMIT : HERETIC_TIDE_BREACH_LIMIT

/datum/eldritch_knowledge/base_tide/proc/dive_cooldown()
	if(subpath_is(HERETIC_SUBPATH_TIDE_DRAIN))
		return flowing() ? HERETIC_TIDE_DRAIN_DIVE_FLOW_COOLDOWN : HERETIC_TIDE_DRAIN_DIVE_COOLDOWN
	return flowing() ? HERETIC_TIDE_DIVE_FLOW_COOLDOWN : HERETIC_TIDE_DIVE_COOLDOWN

/datum/eldritch_knowledge/base_tide/proc/drown_cooldown()
	return subpath_is(HERETIC_SUBPATH_TIDE_MAELSTROM) ? HERETIC_TIDE_MAELSTROM_DROWN_COOLDOWN : HERETIC_TIDE_DROWN_COOLDOWN

/datum/eldritch_knowledge/base_tide/proc/drown_duration(mob/living/victim)
	return subpath_is(HERETIC_SUBPATH_TIDE_MAELSTROM) && on_own_water(victim) ? HERETIC_TIDE_MAELSTROM_DROWN_DURATION : HERETIC_TIDE_DROWN_DURATION

/datum/eldritch_knowledge/base_tide/proc/bell_cooldown()
	return subpath_is(HERETIC_SUBPATH_TIDE_SURF) ? HERETIC_TIDE_SURF_BELL_COOLDOWN : HERETIC_TIDE_BELL_COOLDOWN

/datum/eldritch_knowledge/base_tide/proc/well_lifetime()
	return subpath_is(HERETIC_SUBPATH_TIDE_SURF) ? HERETIC_TIDE_SURF_WELL_LIFETIME : HERETIC_TIDE_WELL_LIFETIME

/// Числа развилки на кнопках: перезарядки слива и Захлёба.
/datum/eldritch_knowledge/base_tide/proc/refresh_subpath()
	update_dive()
	var/datum/antagonist/heretic/heretic = combat_resource_owner?.resolve()
	var/datum/eldritch_knowledge/spell/tide_drown/drown = heretic?.get_knowledge(/datum/eldritch_knowledge/spell/tide_drown)
	var/obj/effect/proc_holder/spell/drown_spell = drown?.granted_spell
	if(!QDELETED(drown_spell))
		var/ready = drown_spell.charge_counter >= drown_spell.charge_max
		drown_spell.charge_max = drown_cooldown()
		if(ready)
			drown_spell.charge_counter = drown_spell.charge_max
	notify_resource_changed()

/datum/heretic_subpath/tide/on_chosen(datum/antagonist/heretic/heretic, mob/living/user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic.get_knowledge(/datum/eldritch_knowledge/base_tide)
	tide?.refresh_subpath()

/datum/heretic_subpath/tide/on_lost(datum/antagonist/heretic/heretic, mob/living/body)
	var/datum/eldritch_knowledge/base_tide/tide = heretic.get_knowledge(/datum/eldritch_knowledge/base_tide)
	if(!QDELETED(tide))
		tide.refresh_subpath()

/datum/eldritch_knowledge/base_tide/proc/dive_time(atom/from_breach, atom/to_breach)
	return other_floor(from_breach, to_breach) ? HERETIC_TIDE_DIVE_FLOOR_TIME : HERETIC_TIDE_DIVE_TIME

/// Слив ведёт к прорывам своего уровня и других этажей той же связки уровней.
/datum/eldritch_knowledge/base_tide/proc/drain_reaches(atom/entry, atom/exit)
	var/turf/start = get_turf(entry)
	var/turf/finish = get_turf(exit)
	return start && finish && (start.z == finish.z || (finish.z in SSmapping.get_connected_levels(start.z)))

/datum/eldritch_knowledge/base_tide/proc/other_floor(atom/entry, atom/exit)
	var/turf/start = get_turf(entry)
	var/turf/finish = get_turf(exit)
	return start && finish && start.z != finish.z && drain_reaches(start, finish)

/datum/eldritch_knowledge/base_tide/proc/drains()
	return breaches + springs

/// Течение удешевляет уход в слив; готовая способность остаётся готовой при смене перезарядки.
/datum/eldritch_knowledge/base_tide/proc/update_dive()
	if(QDELETED(dive_power))
		return
	var/ready = dive_power.charge_counter >= dive_power.charge_max
	dive_power.charge_max = dive_cooldown()
	if(ready)
		dive_power.charge_counter = dive_power.charge_max

/datum/eldritch_knowledge/base_tide/proc/update_capacity()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(tide_body)
	var/datum/eldritch_knowledge/tide_depth/depth = heretic?.get_knowledge(/datum/eldritch_knowledge/tide_depth)
	combat_resource_max = ascension_active ? HERETIC_TIDE_ASCENDED_CAPACITY : depth ? depth.passive_values[depth.passive_level] : initial(combat_resource_max)
	combat_resource = min(combat_resource, combat_resource_max)
	notify_resource_changed()

/datum/eldritch_knowledge/base_tide/combat_resource_state()
	. = "Сброс сейчас [inward_tide ? "притягивает" : "отталкивает"]. Прорывов: [length(breaches)] из [breach_limit()]."
	if(spring_tide_active())
		. += " Половодье: открыто источников - [open_sources()], они лечат вас в воде прорывов, родников и моря; след у ног не лечит."

/datum/eldritch_knowledge/base_tide/on_eldritch_blade(atom/target, mob/user, proximity_flag, click_parameters)
	if(!can_use(user) || !proximity_flag || !COOLDOWN_FINISHED(src, resource_harvest) || !heretic_can_affect(user, target, chargecost = 0))
		return
	gain_combat_resource()
	COOLDOWN_START(src, resource_harvest, HERETIC_TIDE_HARVEST_TIME)

/datum/eldritch_knowledge/base_tide/on_life(mob/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!can_use(user))
		return
	for(var/obj/effect/heretic_tide_puddle/sea/puddle as anything in sea)
		for(var/mob/living/victim in puddle.loc)
			if(victim != user)
				keep_soaked(victim)
	for(var/atom/source as anything in drains())
		var/datum/heretic_tide_breach/breach = breaches[source] || springs[source]
		for(var/obj/effect/heretic_tide_puddle/breach/puddle as anything in breach.puddles)
			for(var/mob/living/victim in puddle.loc)
				if(victim != user)
					keep_soaked(victim)
	for(var/obj/effect/heretic_tide_current/cell as anything in current_cells)
		for(var/mob/living/victim in cell.loc)
			if(victim != user)
				keep_soaked(victim)
	if(submerged)
		heretic_heal_pool(user, HERETIC_TIDE_DEPTH_HEAL)
	if(ascension_active && spring_tide_active() && in_source_water(user))
		heretic_heal_pool(user, open_sources() * HERETIC_TIDE_SPRING_HEAL)
	var/in_own_sea = in_sea(user) || submerged
	if(in_own_sea && COOLDOWN_TIMELEFT(src, ascended_pressure) > HERETIC_TIDE_SEA_PRESSURE_INTERVAL)
		COOLDOWN_START(src, ascended_pressure, HERETIC_TIDE_SEA_PRESSURE_INTERVAL)
	if(!COOLDOWN_FINISHED(src, ascended_pressure))
		return
	gain_combat_resource()
	var/datum/eldritch_knowledge/tide_depth/depth = heretic?.get_knowledge(/datum/eldritch_knowledge/tide_depth)
	var/interval = HERETIC_TIDE_PRESSURE_INTERVAL - (depth ? 2 SECONDS * depth.passive_level : 0)
	if(ascension_active || in_own_sea)
		interval = min(interval, HERETIC_TIDE_SEA_PRESSURE_INTERVAL)
	COOLDOWN_START(src, ascended_pressure, interval)

/datum/eldritch_knowledge/base_tide/on_mansus_grasp(atom/target, mob/user, proximity_flag, click_parameters)
	if(!proximity_flag || !is_type_in_typecache(target, water_sources))
		return FALSE
	return open_breach(target, user)

/datum/eldritch_knowledge/base_tide/proc/open_breach(atom/source, mob/living/user)
	grasp_failure_reason = null
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!heretic || !can_use(user) || QDELETED(source) || !isturf(source.loc) || !is_type_in_typecache(source, water_sources))
		return FALSE
	if(source.GetComponent(/datum/component/heretic_craft))
		if(source in breaches)
			return extend_breach(source, user)
		grasp_failure_reason = (source in springs) ? "Этот родник половодья и так не иссякнет сам." : "На этом источнике уже лежит чужое ремесло."
		return FALSE
	grasp_failure_reason = heretic.deed_wait_reason(heretic.deed_key_for(source))
	if(grasp_failure_reason)
		return FALSE
	while(length(breaches) >= breach_limit())
		var/atom/oldest = breaches[1]
		log_game("[key_name(user)] теряет прорыв Пучины у [oldest] ([oldest.type]) в [AREACOORD(oldest)]: его вытеснил новый.")
		close_breach(oldest)
	source.AddComponent(/datum/component/heretic_craft, src, HERETIC_TIDE_BREACH_CRAFT, HERETIC_TIDE_BREACH_CLUE)
	var/datum/heretic_tide_breach/breach = new(source, src)
	breaches[source] = breach
	if(spring_tide_active())
		breach.make_permanent()
	playsound(source, 'modular_bluemoon/sound/heretic/tide_breach.ogg', HERETIC_TIDE_BREACH_VOLUME, TRUE)
	to_chat(user, span_eldritch("Вода в [source] больше не уходит в слив: прорыв открыт [breach.permanent ? "до конца половодья" : "на [DisplayTimeText(HERETIC_TIDE_BREACH_LIFETIME)], Хватка по нему продлит срок"]. Прорывов: [length(breaches)] из [breach_limit()]."))
	log_game("[key_name(user)] открывает прорыв Пучины у [source] ([source.type]) в [AREACOORD(source)].")
	heretic.advance_deed(heretic.deed_key_for(source), source)
	notify_resource_changed()
	lesson_event("breach", source)
	return TRUE

/// Продлённый прорыв вытесняется последним.
/datum/eldritch_knowledge/base_tide/proc/extend_breach(atom/source, mob/living/user)
	var/datum/heretic_tide_breach/breach = breaches[source]
	if(breach.permanent)
		grasp_failure_reason = "Этот прорыв и так не закроется до конца половодья."
		return FALSE
	breach.extend()
	breaches -= source
	breaches[source] = breach
	playsound(source, 'modular_bluemoon/sound/heretic/tide_breach.ogg', HERETIC_TIDE_BREACH_VOLUME, TRUE)
	to_chat(user, span_eldritch("Прорыв в [source] снова полон: он продержится ещё [DisplayTimeText(HERETIC_TIDE_BREACH_LIFETIME)]."))
	log_game("[key_name(user)] продлевает прорыв Пучины у [source] ([source.type]) в [AREACOORD(source)].")
	notify_resource_changed()
	return TRUE

/datum/eldritch_knowledge/base_tide/proc/close_breach(atom/source)
	var/datum/heretic_tide_breach/breach = breaches[source] || springs[source]
	if(!breach)
		return
	var/craft_id = breach.spring ? HERETIC_TIDE_SPRING_CRAFT : HERETIC_TIDE_BREACH_CRAFT
	breaches -= source
	springs -= source
	qdel(breach)
	qdel(heretic_craft_on(source, craft_id))
	if(QDELETED(src))
		return
	notify_resource_changed()
	if(spring_tide_active() && !open_sources())
		recede_spring_tide()

/datum/eldritch_knowledge/base_tide/on_craft_removed(atom/crafted, craft_id)
	if(craft_id == HERETIC_TIDE_BREACH_CRAFT || craft_id == HERETIC_TIDE_SPRING_CRAFT)
		close_breach(crafted)

/datum/eldritch_knowledge/base_tide/proc/spring_tide_active()
	return spring_tide && !spring_tide_receded

/datum/eldritch_knowledge/base_tide/proc/open_sources()
	return length(breaches) + length(springs)

/datum/eldritch_knowledge/base_tide/proc/in_own_flood(mob/living/user)
	var/datum/component/heretic_tide_flood/flood = user?.GetComponent(/datum/component/heretic_tide_flood)
	return !!flood?.own_puddle(user.loc)

/datum/eldritch_knowledge/base_tide/proc/start_spring_tide()
	set waitfor = FALSE
	if(spring_tide)
		return
	raise_spring_tide(spring_candidates())

/datum/eldritch_knowledge/base_tide/proc/spring_candidates()
	. = list()
	for(var/obj/machinery/machine as anything in SSmachines.get_all_machines())
		if(is_type_in_typecache(machine, water_sources) && spring_site(machine))
			. += machine
	for(var/obj/structure/fixture in world)
		if(is_type_in_typecache(fixture, water_sources) && spring_site(fixture))
			. += fixture
		CHECK_TICK

/// Родник бьёт только в общем отсеке самой станции, куда дойдёт любой: не в бриге, не в лаборатории, не в руине и не на шаттле.
/datum/eldritch_knowledge/base_tide/proc/spring_site(atom/source)
	if(QDELETED(source) || !isturf(source.loc) || !is_station_level(source.z) || source.GetComponent(/datum/component/heretic_craft))
		return FALSE
	var/area/place = get_area(source)
	return (place.type in GLOB.the_station_areas) && heretic_station_public_area(place)

/// Родники бьют сначала в разных отсеках, оставшиеся места добирают любые источники.
/datum/eldritch_knowledge/base_tide/proc/raise_spring_tide(list/candidates)
	if(spring_tide || QDELETED(src))
		return 0
	spring_tide = TRUE
	for(var/atom/source as anything in breaches)
		var/datum/heretic_tide_breach/breach = breaches[source]
		breach.make_permanent()
	var/list/shuffled = shuffle(candidates)
	var/list/used_areas = list()
	var/list/spring_areas = list()
	for(var/pass in 1 to 2)
		for(var/atom/source as anything in shuffled)
			if(length(springs) >= HERETIC_TIDE_SPRING_COUNT)
				break
			if(QDELETED(source) || !isturf(source.loc) || source.GetComponent(/datum/component/heretic_craft) || !is_type_in_typecache(source, water_sources))
				continue
			var/area/place = get_area(source)
			if(pass == 1 && (place in used_areas))
				continue
			used_areas |= place
			open_spring(source)
			spring_areas |= get_area_name(source, TRUE)
	for(var/atom/source as anything in breaches)
		spring_areas |= get_area_name(source, TRUE)
	var/where = english_list(spring_areas)
	log_game("[key_name(tide_body)] начинает половодье Пучины: родников [length(springs)], вечных прорывов [length(breaches)], отсеки: [where].")
	message_admins("[key_name_admin(tide_body)] начинает половодье Пучины: родников [length(springs)], вечных прорывов [length(breaches)] ([where]).")
	if(!open_sources())
		spring_tide_receded = TRUE
	else
		priority_announce("Из раковин, душевых и других источников воды на станции бьёт чёрная вода: [where]. Пока источники открыты, вознёсшийся еретик Пучины залечивает раны, стоя в чёрной воде у прорывов и родников. Перекройте их гаечным ключом, заварите сваркой, уберите шваброй или коснитесь нулевым жезлом.", "Половодье", 'sound/misc/notice1.ogg')
	notify_resource_changed()
	return length(springs)

/datum/eldritch_knowledge/base_tide/proc/open_spring(atom/source)
	source.AddComponent(/datum/component/heretic_craft, src, HERETIC_TIDE_SPRING_CRAFT, HERETIC_TIDE_SPRING_CLUE)
	springs[source] = new /datum/heretic_tide_breach(source, src, TRUE)
	new /obj/effect/temp_visual/heretic_tide/burst(get_turf(source))
	log_game("Половодье Пучины открывает родник у [source] ([source.type]) в [AREACOORD(source)].")

/datum/eldritch_knowledge/base_tide/proc/recede_spring_tide()
	spring_tide_receded = TRUE
	log_game("Половодье Пучины ([key_name(tide_body)]) отступает: экипаж перекрыл все источники.")
	message_admins("Половодье Пучины ([key_name_admin(tide_body)]) отступает: экипаж перекрыл все источники.")
	priority_announce("Последний источник чёрной воды перекрыт. Половодье отступило: вознёсшийся еретик Пучины больше не залечивает раны в чёрной воде.", "Половодье отступило", 'sound/misc/notice2.ogg')
	if(tide_body)
		to_chat(tide_body, span_userdanger("Последний родник перекрыт: половодье отступило, вода больше не лечит вас."))
	notify_resource_changed()

/datum/eldritch_knowledge/base_tide/pocket_exits(mob/living/user)
	. = list()
	for(var/atom/source as anything in breaches)
		heretic_add_pocket_exit(., "Прорыв - [get_area_name(source, TRUE)]", heretic_pocket_landing(get_turf(source)))

/datum/eldritch_knowledge/base_tide/pocket_door(mob/living/user, mob/living/victim)
	if(!door_holds(user, victim))
		return null
	return list("name" = "под воду", "text" = "Вода под [victim] темнеет и расступается.", "time" = HERETIC_POCKET_PULL_TIME, "check" = CALLBACK(src, PROC_REF(door_holds), user, victim))

/// Цель захлёбывается от своего «Захлебнуться» или готова к обряду на мокром полу, еретик рядом с ней.
/datum/eldritch_knowledge/base_tide/proc/door_holds(mob/living/user, mob/living/victim)
	if(!can_use(user) || QDELETED(victim) || !isturf(victim.loc) || victim.z != user.z || get_dist(user, victim) > 1)
		return FALSE
	for(var/datum/status_effect/heretic_tide_drowning/drowning as anything in drownings)
		if(drowning.owner == victim)
			return TRUE
	if(knocked_out_by_capture(victim))
		return TRUE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	return heretic.hunt_target_ready(victim) && on_wet_floor(victim)

/// Омут: тонущая цель охоты в воде другого своего прорыва этого уровня; подпись -> list("victim", "drain").
/datum/eldritch_knowledge/base_tide/proc/drain_pull_doors(mob/living/user, atom/through)
	. = list()
	if(!subpath_is(HERETIC_SUBPATH_TIDE_MAELSTROM))
		return
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/mob/living/carbon/human/victim = heretic?.hunt_target?.current
	if(!istype(victim) || victim.stat == DEAD)
		return
	for(var/atom/drain as anything in drains())
		if(drain_pull_holds(user, through, drain, victim))
			.[heretic_unique_label(., "Прорыв - [get_area_name(drain, TRUE)]: [victim.real_name]")] = list("victim" = victim, "drain" = drain)

/datum/eldritch_knowledge/base_tide/proc/drain_pull_holds(mob/living/user, atom/through, atom/drain, mob/living/victim)
	if(through == drain || !subpath_is(HERETIC_SUBPATH_TIDE_MAELSTROM) || !can_use(user))
		return FALSE
	var/list/network = drains()
	var/turf/entry = get_turf(through)
	var/turf/exit = get_turf(drain)
	if(!(through in network) || !(drain in network) || entry?.z != user.z || exit?.z != entry.z || get_dist(user, entry) > HERETIC_TIDE_DIVE_REACH)
		return FALSE
	if(QDELETED(victim) || !isturf(victim.loc) || victim.buckled || (victim.pulledby && victim.pulledby != user))
		return FALSE
	var/datum/heretic_tide_breach/breach = breaches[drain] || springs[drain]
	if(!breach?.puddle_at(victim.loc))
		return FALSE
	for(var/datum/status_effect/heretic_tide_drowning/drowning as anything in drownings)
		if(drowning.owner == victim)
			return TRUE
	return FALSE

/datum/eldritch_knowledge/base_tide/proc/on_drain_hand(atom/source, mob/living/user)
	if(!isliving(user) || user.a_intent != INTENT_HELP || !can_use(user))
		return NONE
	var/list/doors = drain_pull_doors(user, source)
	if(!length(doors))
		return NONE
	if(!COOLDOWN_FINISHED(src, drain_pull_cooldown))
		to_chat(user, span_warning("Слив ещё не тянет: осталось [heretic_capture_seconds_left(drain_pull_cooldown)] с."))
		return COMPONENT_NO_ATTACK_HAND
	INVOKE_ASYNC(src, PROC_REF(offer_drain_pull), user, source, doors)
	return COMPONENT_NO_ATTACK_HAND

/datum/eldritch_knowledge/base_tide/proc/offer_drain_pull(mob/living/user, atom/through, list/doors)
	if(!user.client)
		return FALSE
	var/choice = tgui_input_list(user, "Кого утянуть через слив?", "Омут", doors)
	if(!choice || QDELETED(src))
		return FALSE
	return drain_pull(user, through, choice)

/// Канал идёт, пока цель тонет в воде того прорыва; перезарядка тратится только на удачу.
/datum/eldritch_knowledge/base_tide/proc/drain_pull(mob/living/user, atom/through, choice)
	var/list/doors = drain_pull_doors(user, through)
	var/list/door = doors[choice]
	if(!door)
		to_chat(user, span_warning("У того прорыва больше некого утянуть."))
		return FALSE
	if(!COOLDOWN_FINISHED(src, drain_pull_cooldown))
		to_chat(user, span_warning("Слив ещё не тянет: осталось [heretic_capture_seconds_left(drain_pull_cooldown)] с."))
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/mob/living/victim = door["victim"]
	var/atom/drain = door["drain"]
	var/turf/entry = get_turf(victim)
	var/datum/callback/check = CALLBACK(src, PROC_REF(drain_pull_holds), user, through, drain, victim)
	if(!heretic.pocket_pull_check(user, victim, entry, check, TRUE))
		return FALSE
	new /obj/effect/temp_visual/heretic_tide/burst(entry)
	playsound(drain, GLOB.heretic_tide_event_sounds["drown"], HERETIC_TIDE_GURGLE_VOLUME, TRUE)
	log_game("[key_name(user)] тянет [key_name(victim)] через слив от [drain] в [AREACOORD(drain)] к прорыву в [AREACOORD(through)].")
	if(!heretic.pocket_pull(user, victim, entry, HERETIC_TIDE_MAELSTROM_PULL_TIME, check, "Чёрная вода у [drain] бурлит и тянет вниз.", victim_text = "Вода под вами бурлит и тянет в слив!", grip = FALSE))
		return FALSE
	COOLDOWN_START(src, drain_pull_cooldown, HERETIC_TIDE_MAELSTROM_PULL_COOLDOWN)
	return TRUE

/// Своя вода - лужи прорывов, родников, метки и моря этого знания, полоса Течения и весь пол своей изнанки; прилив вознесения сюда не входит.
/datum/eldritch_knowledge/base_tide/proc/on_own_water(atom/movable/thing)
	if(!isturf(thing?.loc))
		return FALSE
	if(in_own_pocket(thing) || on_own_current(thing))
		return TRUE
	for(var/obj/effect/heretic_tide_puddle/puddle in thing.loc)
		if(!QDELETED(puddle) && puddle.tide_ref?.resolve() == src)
			return TRUE
	return FALSE

/// Вода, что лечит в половодье: лужи своих прорывов и родников и своё море; след вознесения у ног и вода метки не в счёт.
/datum/eldritch_knowledge/base_tide/proc/in_source_water(atom/movable/thing)
	if(!isturf(thing?.loc))
		return FALSE
	for(var/obj/effect/heretic_tide_puddle/puddle in thing.loc)
		if(QDELETED(puddle) || puddle.tide_ref?.resolve() != src || istype(puddle, /obj/effect/heretic_tide_puddle/sea/mark))
			continue
		if(istype(puddle, /obj/effect/heretic_tide_puddle/breach) || istype(puddle, /obj/effect/heretic_tide_puddle/sea))
			return TRUE
	return FALSE

/datum/eldritch_knowledge/base_tide/proc/in_own_pocket(atom/movable/thing)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(tide_body)
	return heretic?.pocket?.active && heretic.pocket.contains(thing)

/datum/eldritch_knowledge/base_tide/proc/on_own_current(atom/movable/thing)
	if(!length(current_cells) || !isturf(thing?.loc))
		return FALSE
	for(var/obj/effect/heretic_tide_current/cell in thing.loc)
		if(!QDELETED(cell) && cell.tide_ref?.resolve() == src)
			return TRUE
	return FALSE

/// Мокрый пол для захлёба: своя вода Пучины или водяная лужа от любого источника, в том числе от Сброса.
/datum/eldritch_knowledge/base_tide/proc/on_wet_floor(atom/movable/thing)
	var/turf/open/place = thing?.loc
	if(!istype(place))
		return FALSE
	if(on_own_water(thing))
		return TRUE
	var/datum/component/wet_floor/wet = place.GetComponent(/datum/component/wet_floor)
	return wet && (wet.is_wet() & TURF_WET_WATER)

/datum/eldritch_knowledge/base_tide/proc/drown_block_reason(mob/living/user, atom/target, check_cost = TRUE)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/required = heretic?.get_knowledge(/datum/eldritch_knowledge/spell/tide_drown)
	if(QDELETED(required) || !can_use(user))
		return QDELETED(required) ? "Способность недоступна вашему пути или текущему телу." : use_block_reason(user)
	var/reason = heretic_capture_block_reason(user, target, HERETIC_TIDE_CAPTURE)
	if(reason)
		return reason
	var/mob/living/victim = target
	if(!isturf(victim.loc) || !line_clear(user, victim, HERETIC_TIDE_DROWN_RANGE))
		return "Цель должна стоять не дальше четырёх клеток по открытой линии."
	if(victim.has_status_effect(/datum/status_effect/heretic_tide_drowning))
		return "Цель уже захлёбывается."
	if(!on_wet_floor(victim))
		return "Захлебнуться может только цель на мокром полу: в вашей воде или в водяной луже."
	if(check_cost && combat_resource < HERETIC_TIDE_DROWN_COST)
		return "Нужно [HERETIC_TIDE_DROWN_COST] давления."
	return null

/datum/eldritch_knowledge/base_tide/proc/drown(mob/living/user, mob/living/victim)
	tide_failure = drown_block_reason(user, victim)
	if(tide_failure || !spend_combat_resource(HERETIC_TIDE_DROWN_COST))
		return FALSE
	var/turf/place = get_turf(victim)
	new /obj/effect/temp_visual/heretic_tide/warning/drown(place)
	addtimer(CALLBACK(src, PROC_REF(seal_drown), user, victim, place, tide_generation), HERETIC_TIDE_DROWN_TELEGRAPH)
	user.visible_message(span_danger("Вода под [victim] темнеет и тянется вверх!"), span_notice("Вода смыкается вокруг [victim]."))
	playsound(place, GLOB.heretic_tide_event_sounds["drown"], 40, TRUE)
	return TRUE

/datum/eldritch_knowledge/base_tide/proc/seal_drown(mob/living/user, mob/living/victim, turf/place, generation)
	if(QDELETED(src) || generation != tide_generation || QDELETED(user))
		return FALSE
	if(QDELETED(victim) || victim.loc != place)
		heretic_refund_capture(user, /obj/effect/proc_holder/spell/pointed/heretic_tide/drown, "Цель ушла из воды, и захлёб не случился.")
		return FALSE
	var/reason = drown_block_reason(user, victim, check_cost = FALSE)
	if(reason)
		heretic_refund_capture(user, /obj/effect/proc_holder/spell/pointed/heretic_tide/drown, "Захлёб сорвался: [reason]")
		return FALSE
	if(!victim.apply_status_effect(/datum/status_effect/heretic_tide_drowning, src))
		return FALSE
	new /obj/effect/temp_visual/heretic_tide/grasp(place)
	log_combat(user, victim, "заставляет захлебнуться водой Пучины")
	lesson_event("drown", victim, on_own_water(victim))
	return TRUE

/datum/eldritch_knowledge/base_tide/proc/create_current(mob/living/user, atom/target)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/required = heretic?.get_knowledge(/datum/eldritch_knowledge/spell/tide_current)
	var/turf/origin = get_turf(user)
	var/turf/destination = get_turf(target)
	if(!can_use(user) || QDELETED(required))
		tide_failure = QDELETED(required) ? "Способность недоступна вашему пути или текущему телу." : use_block_reason(user)
		return FALSE
	if(!destination || destination == origin || destination.z != origin.z || get_dist(origin, destination) > HERETIC_TIDE_CURRENT_RANGE)
		tide_failure = "Укажите другую клетку не дальше восьми клеток от себя."
		return FALSE
	var/list/turf/path = current_path(origin, destination)
	if(length(path) < 2)
		tide_failure = "Течению некуда идти: соседнюю клетку перекрывает преграда."
		return FALSE
	clear_current()
	for(var/index in 1 to length(path))
		var/turf/tile = path[index]
		var/direction = index < length(path) ? get_dir(tile, path[index + 1]) : get_dir(path[index - 1], tile)
		current_cells += new /obj/effect/heretic_tide_current(tile, src, direction, index == length(path))
	current_expiry_timer = addtimer(CALLBACK(src, PROC_REF(clear_current)), HERETIC_TIDE_CURRENT_LIFETIME, TIMER_STOPPABLE)
	current_pulse_timer = addtimer(CALLBACK(src, PROC_REF(current_pulse)), HERETIC_TIDE_CURRENT_INTERVAL, TIMER_STOPPABLE)
	playsound(origin, GLOB.heretic_tide_event_sounds["current"], 45, TRUE)
	update_water_haste()
	lesson_event("current", destination)
	return TRUE

/datum/eldritch_knowledge/base_tide/proc/current_path(turf/origin, turf/destination)
	. = list()
	var/turf/previous
	for(var/turf/tile as anything in get_line(origin, destination))
		if(isgroundlessturf(tile) || (previous && (!heretic_tile_passable(tile) || !heretic_step_open(previous, tile))))
			break
		. += tile
		previous = tile

/datum/eldritch_knowledge/base_tide/proc/current_carries(atom/movable/thing)
	if(thing.anchored || thing.throwing)
		return FALSE
	if(isitem(thing))
		return TRUE
	if(!isliving(thing))
		return FALSE
	var/mob/living/body = thing
	return !body.buckled && !(body.mobility_flags & MOBILITY_STAND) && !heretic_magic_ward(tide_body, body, chargecost = 0)

/datum/eldritch_knowledge/base_tide/proc/current_pulse()
	deltimer(current_pulse_timer)
	current_pulse_timer = addtimer(CALLBACK(src, PROC_REF(current_pulse)), HERETIC_TIDE_CURRENT_INTERVAL, TIMER_STOPPABLE)
	var/list/carried = list()
	for(var/obj/effect/heretic_tide_current/cell as anything in current_cells)
		if(cell.terminal || !isturf(cell.loc))
			continue
		for(var/atom/movable/thing in cell.loc)
			if(current_carries(thing))
				carried[thing] = cell.dir
	for(var/atom/movable/thing as anything in carried)
		if(!QDELETED(thing))
			step(thing, carried[thing])
	update_water_haste()

/datum/eldritch_knowledge/base_tide/proc/clear_current()
	deltimer(current_pulse_timer)
	deltimer(current_expiry_timer)
	current_pulse_timer = null
	current_expiry_timer = null
	QDEL_LIST(current_cells)
	update_water_haste()

/datum/eldritch_knowledge/base_tide/proc/adjacent_breach(mob/living/user)
	for(var/atom/source as anything in drains())
		var/turf/place = get_turf(source)
		if(place?.z == user.z && get_dist(user, place) <= HERETIC_TIDE_DIVE_REACH)
			return source
	return null

/datum/eldritch_knowledge/base_tide/proc/dive_exit(atom/to_breach)
	var/turf/center = get_turf(to_breach)
	if(!center || isgroundlessturf(center))
		return null
	if(!center.is_blocked_turf(exclude_mobs = TRUE))
		return center
	for(var/turf/open/tile in RANGE_TURFS(HERETIC_TIDE_DIVE_REACH, center))
		if(tile != center && !isgroundlessturf(tile) && !tile.is_blocked_turf(exclude_mobs = TRUE) && heretic_step_open(center, tile))
			return tile
	return null

/datum/eldritch_knowledge/base_tide/proc/dive_failure(mob/living/user, atom/from_breach, atom/to_breach)
	var/containment = heretic_containment_reason(user)
	if(containment)
		return containment
	if(!can_use(user, grab_dive(user)))
		return use_block_reason(user)
	var/list/network = drains()
	var/turf/entry = get_turf(from_breach)
	if(!(from_breach in network) || entry?.z != user.z || get_dist(user, entry) > HERETIC_TIDE_DIVE_REACH)
		return dive_entry_reason(user)
	if(!(to_breach in network) || to_breach == from_breach)
		return "Выйти можно только у другого своего прорыва."
	if(!drain_reaches(entry, to_breach))
		return "Этот прорыв на другом уровне, не связанном с вашим: слив ведёт только по этажам одной станции."
	if(user.buckled || user.anchored || HAS_TRAIT(user, TRAIT_NO_TELEPORT))
		return "Вас что-то держит на месте: уйти в воду не выйдет."
	var/turf/exit = dive_exit(to_breach)
	if(!exit)
		return "У того прорыва некуда выйти: все клетки рядом заняты."
	var/area/origin_area = get_area(user)
	var/area/exit_area = get_area(exit)
	if((origin_area.area_flags & NOTELEPORT) || (exit_area.area_flags & NOTELEPORT))
		return "Здесь вода не пропустит: вход или выход в зоне, закрытой для телепортации."
	var/cost = dive_cost(from_breach, to_breach, user)
	if(combat_resource < cost)
		if(grab_dive(user))
			return "Нужно [cost] давления: рывок из крепкой хватки стоит на [HERETIC_TIDE_DRAIN_GRAB_COST] дороже."
		return other_floor(from_breach, to_breach) ? "Нужно [cost] давления: переход на другой этаж стоит на [HERETIC_TIDE_DIVE_FLOOR_COST] дороже." : "Нужно [cost] давления."
	return null

/// Почему не уйти в слив отсюда: сколько своих прорывов и где ближайший.
/datum/eldritch_knowledge/base_tide/proc/dive_entry_reason(mob/living/user)
	var/list/network = drains()
	if(!length(network))
		return "Своих прорывов нет. Откройте прорыв Хваткой Мансуса по [HERETIC_TIDE_SOURCES_DATIVE]. Слив ведёт от одного своего прорыва к другому, так что их нужно два."
	if(length(network) == 1)
		return "Прорыв пока один ([get_area_name(network[1], TRUE)]), а слив ведёт от одного своего прорыва к другому: откройте второй Хваткой Мансуса по [HERETIC_TIDE_SOURCES_DATIVE]."
	var/atom/nearest
	var/list/elsewhere = list()
	for(var/atom/source as anything in network)
		var/turf/place = get_turf(source)
		if(place?.z != user.z)
			elsewhere |= get_area_name(source, TRUE)
		else if(!nearest || get_dist(user, place) < get_dist(user, nearest))
			nearest = source
	if(!nearest)
		return "Встаньте вплотную к своему прорыву: на этом этаже их нет, все на других этажах: [english_list(elsewhere)]."
	return "Встаньте вплотную к своему прорыву: ближайший - [nearest.name] ([get_area_name(nearest, TRUE)]), [get_dist(user, nearest)] кл. на [dir2text_ru(get_dir(user, nearest))]е."

/datum/eldritch_knowledge/base_tide/proc/dive_ready(mob/living/user, atom/from_breach, atom/to_breach)
	return !dive_failure(user, from_breach, to_breach)

/datum/eldritch_knowledge/base_tide/proc/dive(mob/living/user, atom/from_breach, atom/to_breach)
	tide_failure = dive_failure(user, from_breach, to_breach)
	if(tide_failure)
		return FALSE
	user.visible_message(span_warning("[user] шагает в чёрную воду у [from_breach] и уходит в неё с головой."), span_notice("Вы уходите в воду."))
	new /obj/effect/temp_visual/heretic_tide/wave(get_turf(user))
	playsound(from_breach, 'modular_bluemoon/sound/heretic/tide_dive.ogg', HERETIC_TIDE_BREACH_VOLUME, TRUE)
	var/list/sinking = heretic_tide_immerse(user, HERETIC_TIDE_WADE_CHEST)
	var/sink_time = dive_time(from_breach, to_breach)
	var/sunk_in = do_after(user, sink_time, target = from_breach, timed_action_flags = grab_dive(user) ? IGNORE_INCAPACITATED : NONE, extra_checks = CALLBACK(src, PROC_REF(dive_ready), user, from_breach, to_breach))
	heretic_tide_unimmerse(sinking)
	if(!sunk_in)
		tide_failure = dive_failure(user, from_breach, to_breach) || "Погружение прервано: до конца погружения стойте у прорыва неподвижно."
		return FALSE
	tide_failure = dive_failure(user, from_breach, to_breach)
	var/cost = dive_cost(from_breach, to_breach, user)
	if(tide_failure || !spend_combat_resource(cost))
		return FALSE
	var/turf/origin = get_turf(user)
	var/turf/exit = dive_exit(to_breach)
	var/mob/living/holder = grab_dive(user) ? user.pulledby : null
	if(!do_teleport(user, exit, channel = TELEPORT_CHANNEL_MAGIC) || get_turf(user) != exit)
		gain_combat_resource(cost)
		tide_failure = "Вода не вынесла вас: у выхода что-то мешает."
		return FALSE
	if(holder)
		if(holder.pulling == user)
			holder.stop_pulling()
		to_chat(holder, span_warning("[user] уходит в чёрную воду прямо из ваших рук!"))
		log_combat(user, holder, "уходит в слив Пучины из крепкой хватки")
	new /obj/effect/temp_visual/heretic_tide/burst(exit)
	playsound(exit, 'modular_bluemoon/sound/heretic/tide_emerge.ogg', HERETIC_TIDE_BREACH_VOLUME, TRUE)
	log_game("[key_name(user)] уходит в слив Пучины из [AREACOORD(origin)] к [to_breach] в [AREACOORD(exit)][origin.z != exit.z ? " через этажи" : ""].")
	update_water_haste()
	lesson_event("dive", to_breach)
	return TRUE

/datum/eldritch_knowledge/base_tide/proc/line_clear(atom/start, atom/end, max_distance = HERETIC_TIDE_RANGE)
	return !line_failure(start, end, max_distance)

/datum/eldritch_knowledge/base_tide/proc/line_failure(atom/start, atom/end, max_distance = HERETIC_TIDE_RANGE)
	var/turf/origin = get_turf(start)
	var/turf/destination = get_turf(end)
	if(!origin || !destination || origin.z != destination.z || get_dist(origin, destination) > max_distance)
		return "Цель вне досягаемости: выберите её не дальше [max_distance] клеток на этом же уровне."
	if(!heretic_edge_line_clear(origin, destination))
		return "Линию перекрывает преграда: стена, закрытая дверь, окно или машина. Столы и перила течению не мешают, направленное окно держит воду только со своей стороны."
	return null

/datum/eldritch_knowledge/base_tide/proc/soak(mob/living/victim)
	return victim.apply_status_effect(/datum/status_effect/heretic_drenched, src)

/// Стоящего в своей воде не перемачивает заново, а продлевает намокание.
/datum/eldritch_knowledge/base_tide/proc/keep_soaked(mob/living/victim)
	if(QDELETED(tide_body) || !heretic_can_affect(tide_body, victim, chargecost = 0))
		return
	var/datum/status_effect/heretic_drenched/water = victim.has_status_effect(/datum/status_effect/heretic_drenched)
	if(water?.tide_ref?.resolve() == src)
		water.refresh()
	else
		soak(victim)

/datum/eldritch_knowledge/base_tide/proc/in_sea(atom/movable/thing)
	if(!length(sea) || !isturf(thing?.loc))
		return FALSE
	for(var/obj/effect/heretic_tide_puddle/sea/puddle in thing.loc)
		if(puddle.tide_ref?.resolve() == src)
			return TRUE
	return FALSE

/datum/eldritch_knowledge/base_tide/proc/update_water_haste()
	if(!tide_body)
		return
	if(tide_body.stat != DEAD && !ascension_active && (on_own_water(tide_body) || on_own_current(tide_body)))
		tide_body.add_movespeed_modifier(/datum/movespeed_modifier/heretic_tide_sea)
	else
		tide_body.remove_movespeed_modifier(/datum/movespeed_modifier/heretic_tide_sea)
	if(submerged && !can_submerge())
		surface()
	else if(!submerged && !submerge_timer && can_submerge())
		submerge_timer = addtimer(CALLBACK(src, PROC_REF(submerge), tide_generation), HERETIC_TIDE_SUBMERGE_DELAY, TIMER_STOPPABLE)

/datum/eldritch_knowledge/base_tide/proc/on_body_moved(datum/source)
	SIGNAL_HANDLER
	surface()
	update_water_haste()

/// Тысяча саженей: неподвижный в своей воде еретик уходит на глубину.
/datum/eldritch_knowledge/base_tide/proc/can_submerge()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(tide_body)
	var/datum/eldritch_knowledge/depth = heretic?.get_knowledge(/datum/eldritch_knowledge/tide_depth)
	return can_use(tide_body) && !QDELETED(depth) && on_own_water(tide_body)

/datum/eldritch_knowledge/base_tide/proc/submerge(generation)
	submerge_timer = null
	if(generation != tide_generation || submerged || !can_submerge())
		return FALSE
	submerged = TRUE
	depth_water = heretic_tide_immerse(tide_body, HERETIC_TIDE_WADE_KNEE)
	tide_body.throw_alert(HERETIC_TIDE_DEPTH_ALERT, /atom/movable/screen/alert/heretic_tide_depth)
	tide_body.visible_message(span_warning("[tide_body] замирает, и чёрная вода поднимается вокруг него: раны под ней затягиваются, пока он стоит."), span_notice("Вы ушли на глубину: раны затягиваются, следующий Сброс бесплатный и бьёт на клетку дальше, давление копится быстрее. Шаг поднимет вас."))
	playsound(tide_body, 'modular_bluemoon/sound/heretic/tide_dive.ogg', HERETIC_TIDE_GURGLE_VOLUME, TRUE, SILENCED_SOUND_EXTRARANGE)
	return TRUE

/datum/eldritch_knowledge/base_tide/proc/surface()
	deltimer(submerge_timer)
	submerge_timer = null
	if(!submerged)
		return FALSE
	submerged = FALSE
	heretic_tide_unimmerse(depth_water)
	depth_water = null
	tide_body?.clear_alert(HERETIC_TIDE_DEPTH_ALERT)
	return TRUE

/datum/eldritch_knowledge/base_tide/proc/raise_sea(turf/center)
	for(var/turf/open/tile in RANGE_TURFS(HERETIC_TIDE_SEA_RADIUS, center))
		if(isgroundlessturf(tile) || istype(tile, /turf/open/lava) || !line_clear(center, tile, HERETIC_TIDE_SEA_RADIUS))
			continue
		var/obj/effect/heretic_tide_puddle/sea/puddle
		for(var/obj/effect/heretic_tide_puddle/sea/existing in tile)
			if(existing.tide_ref?.resolve() != src)
				continue
			if(istype(existing, /obj/effect/heretic_tide_puddle/sea/mark))
				qdel(existing)
				continue
			puddle = existing
			break
		if(puddle)
			puddle.refresh()
		else
			new /obj/effect/heretic_tide_puddle/sea(tile, src)
		for(var/mob/living/victim in tile)
			if(victim != tide_body)
				keep_soaked(victim)
	update_water_haste()

/// Взрыв метки выплёскивает под целью клетку своей воды; уже стоящую свою воду он не подменяет.
/datum/eldritch_knowledge/base_tide/proc/pool_under(mob/living/victim)
	var/turf/open/place = victim.loc
	if(!istype(place) || isgroundlessturf(place) || istype(place, /turf/open/lava))
		return null
	for(var/obj/effect/heretic_tide_puddle/puddle in place)
		if(QDELETED(puddle) || puddle.tide_ref?.resolve() != src)
			continue
		if(istype(puddle, /obj/effect/heretic_tide_puddle/sea/mark))
			puddle.refresh()
		return puddle
	. = new /obj/effect/heretic_tide_puddle/sea/mark(place, src)
	keep_soaked(victim)

/datum/eldritch_knowledge/base_tide/proc/wet_floor(turf/open/place)
	if(!istype(place) || isspaceturf(place) || istype(place, /turf/open/lava))
		return
	place.MakeSlippery(TURF_WET_WATER, min_wet_time = HERETIC_TIDE_PUDDLE_TIME, wet_time_to_add = 0)

/datum/eldritch_knowledge/base_tide/proc/move_with_tide(mob/living/victim, atom/center, inward, steps = 1, reach_center = FALSE, collide = TRUE)
	if(victim.anchored || victim.buckled || !isturf(victim.loc))
		return
	for(var/step_index in 1 to steps)
		if(inward && get_dist(victim, center) <= (reach_center ? 0 : 1))
			break
		var/direction = inward ? get_dir(victim, center) : get_dir(center, victim)
		if(!direction)
			break
		var/turf/destination = get_step(victim, direction)
		if(!destination || !isopenturf(destination) || destination.is_blocked_turf(exclude_mobs = TRUE))
			if(collide)
				slam(victim)
			break
		if(!step(victim, direction))
			break

/datum/eldritch_knowledge/base_tide/proc/slam(mob/living/victim)
	victim.adjustBruteLoss(HERETIC_TIDE_COLLISION_DAMAGE)
	victim.Knockdown(1.5 SECONDS)
	new /obj/effect/temp_visual/heretic_tide/burst(get_turf(victim))

/// Прибой: прижатого волной к преграде откат бьёт о неё ещё раз.
/datum/eldritch_knowledge/base_tide/proc/pinned_by_wave(mob/living/victim, turf/center)
	var/direction = get_dir(center, victim)
	var/turf/behind = direction && get_step(victim, direction)
	return direction && (!behind || !isopenturf(behind) || behind.is_blocked_turf(exclude_mobs = TRUE))

/datum/eldritch_knowledge/base_tide/proc/release(mob/living/user, ascended_wave = FALSE)
	if(!can_use(user))
		return FALSE
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/from_depth = !ascended_wave && submerged
	if(ascended_wave)
		if(!ascension_active)
			return FALSE
	else if(!from_depth && !spend_combat_resource(HERETIC_TIDE_RELEASE_COST))
		return FALSE
	surface()
	var/wave_radius = ascended_wave ? 3 : HERETIC_TIDE_WAVE_RADIUS + (from_depth ? HERETIC_TIDE_SUBMERGE_REACH : 0)
	var/turf/center = get_turf(user)
	if(from_depth)
		user.visible_message(span_danger("[user] вырывается из чёрной воды, и волна идёт следом!"), span_notice("Вы поднимаетесь с глубины вместе с волной."))
	if(ascended_wave)
		voice_fx(center, wave_radius)
		GLOB.heretic_sky.event(heretic?.get_knowledge(/datum/eldritch_knowledge/final_eldritch/tide_final))
	var/list/hit = list()
	for(var/mob/living/victim in range(wave_radius, center))
		if(!isturf(victim.loc) || !line_clear(center, victim, wave_radius) || !heretic_can_affect(user, victim))
			continue
		var/damage_before = victim.getBruteLoss()
		victim.adjustBruteLoss(ascended_wave ? 30 : 18)
		if(victim.getBruteLoss() > damage_before)
			heretic.advance_combat_deed(victim, PATH_TIDE)
		victim.adjustStaminaLoss(ascended_wave ? 40 : 24)
		soak(victim)
		move_with_tide(victim, center, inward_tide, ascended_wave ? 3 : 2)
		wet_floor(get_turf(victim))
		victim.Knockdown(ascended_wave ? 3 SECONDS : 2.5 SECONDS)
		hit += WEAKREF(victim)
		log_combat(user, victim, "поражает приливной волной")
	for(var/turf/tile in range(wave_radius, center))
		if(line_clear(center, tile, wave_radius))
			wet_floor(tile)
			wave_fx(tile, center)
	playsound(center, release_sound(), HERETIC_TIDE_RELEASE_VOLUME, TRUE)
	if(length(hit) && subpath_is(HERETIC_SUBPATH_TIDE_SURF))
		addtimer(CALLBACK(src, PROC_REF(backwash), center, inward_tide, hit, tide_generation), HERETIC_TIDE_SURF_BACKWASH_DELAY)
	return TRUE

/// Прибой: откат бьёт прижатых волной о преграду, остальных тащит на клетку против волны; стоящих вплотную к еретику не трогает, чтобы притяжение доводило до Хватки.
/datum/eldritch_knowledge/base_tide/proc/backwash(turf/center, inward, list/hit, generation)
	if(QDELETED(src) || generation != tide_generation || !tide_body || !subpath_is(HERETIC_SUBPATH_TIDE_SURF))
		return FALSE
	for(var/datum/weakref/ref as anything in hit)
		var/mob/living/victim = ref.resolve()
		if(QDELETED(victim) || victim.stat == DEAD || !isturf(victim.loc) || victim.z != center.z || !heretic_can_affect(tide_body, victim, chargecost = 0))
			continue
		if(victim.anchored || victim.buckled || (tide_body.z == victim.z && get_dist(tide_body, victim) <= 1))
			continue
		if(!inward && pinned_by_wave(victim, center))
			slam(victim)
		else
			move_with_tide(victim, center, !inward)
		new /obj/effect/temp_visual/heretic_tide/wave(get_turf(victim))
		log_combat(tide_body, victim, "откатывает волной Прибоя")
	playsound(center, release_sound(), HERETIC_TIDE_GURGLE_VOLUME, TRUE)
	return TRUE

/datum/eldritch_knowledge/base_tide/proc/release_sound()
	return pick(release_sounds)

/// Гребень катится по сносу: от центра, а при притяжении - к нему.
/datum/eldritch_knowledge/base_tide/proc/wave_fx(turf/tile, turf/center, inward = inward_tide)
	var/direction = get_dir(center, tile)
	if(!direction)
		direction = tide_body?.dir || SOUTH
	else if(inward)
		direction = REVERSE_DIR(direction)
	return new /obj/effect/temp_visual/heretic_tide/wave(tile, direction)

/// Голос Пучины: вода встаёт короной вокруг героя, от него расходятся волна и пена, пол дрожит.
/datum/eldritch_knowledge/base_tide/proc/voice_fx(turf/center, radius)
	var/ink = heretic_path_ink(PATH_TIDE)
	new /obj/effect/temp_visual/heretic_tide_swell(center)
	new /obj/effect/temp_visual/heretic_tide_swell/front(center)
	heretic_vfx_shockwave(center, ink, radius, HERETIC_TIDE_VOICE_WAVE_TIME)
	heretic_vfx_burst(center, /particles/heretic_ascension/tide/foam)
	heretic_vfx_flash(center, ink, HERETIC_TIDE_VOICE_FLASH_RANGE, HERETIC_TIDE_VOICE_FLASH_POWER, HERETIC_TIDE_VOICE_FLASH_TIME)
	heretic_vfx_quake(center, HERETIC_TIDE_VOICE_QUAKE_RADIUS, HERETIC_TIDE_VOICE_QUAKE, HERETIC_TIDE_VOICE_QUAKE_TIME)

/datum/eldritch_knowledge/base_tide/proc/create_well(mob/living/user, turf/place)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!can_use(user) || !heretic.get_knowledge(/datum/eldritch_knowledge/spell/tide_well) || !isopenturf(place) || isspaceturf(place) || istype(place, /turf/open/lava) || !line_clear(user, place) || !spend_combat_resource(HERETIC_TIDE_RELEASE_COST))
		return FALSE
	QDEL_NULL(active_well)
	active_well = new(place, src)
	active_well.pulse(erupting = TRUE)
	playsound(place, release_sound(), 45, TRUE)
	return TRUE

/datum/eldritch_knowledge/base_tide/proc/can_prepare_deluge(mob/living/user, turf/origin, turf/center, expected_generation)
	return can_use(user) && tide_generation == expected_generation && origin && user.z == origin.z && get_dist(user, origin) <= HERETIC_TIDE_CHANNEL_MOVEMENT && combat_resource >= HERETIC_TIDE_RELEASE_COST && line_clear(user, center)

/datum/eldritch_knowledge/base_tide/proc/deluge_turfs(mob/living/user, turf/center)
	var/list/affected = list()
	if(!can_use(user) || !line_clear(user, center))
		return affected
	for(var/turf/tile in range(HERETIC_TIDE_WAVE_RADIUS, center))
		if(line_clear(center, tile, HERETIC_TIDE_WAVE_RADIUS))
			affected += tile
	return affected

/// Обрушение поражает только предупреждённые клетки, оставшиеся доступными после подготовки.
/datum/eldritch_knowledge/base_tide/proc/deluge(mob/living/user, turf/center, list/telegraphed_turfs, expected_generation)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	if(!can_use(user) || tide_generation != expected_generation || !heretic.get_knowledge(/datum/eldritch_knowledge/spell/tide_deluge) || !length(telegraphed_turfs) || !line_clear(user, center) || combat_resource < HERETIC_TIDE_RELEASE_COST)
		return FALSE
	var/pressure = combat_resource
	spend_combat_resource(pressure)
	for(var/mob/living/victim in range(HERETIC_TIDE_WAVE_RADIUS, center))
		if(!isturf(victim.loc) || !(get_turf(victim) in telegraphed_turfs) || !line_clear(center, victim, HERETIC_TIDE_WAVE_RADIUS) || !heretic_can_affect(user, victim))
			continue
		victim.adjustBruteLoss(20 + pressure * 6)
		victim.adjustStaminaLoss(20 + pressure * 3)
		victim.Knockdown(2 SECONDS)
		soak(victim)
		new /obj/effect/temp_visual/heretic_tide/burst(get_turf(victim))
		log_combat(user, victim, "обрушивает толщу Пучины на")
	for(var/turf/tile as anything in telegraphed_turfs)
		if(line_clear(center, tile, HERETIC_TIDE_WAVE_RADIUS))
			wet_floor(tile)
	raise_sea(center)
	new /obj/effect/temp_visual/heretic_tide/burst(center)
	playsound(center, 'modular_bluemoon/sound/heretic/tide_deluge.ogg', 80, TRUE)
	return TRUE

/datum/status_effect/heretic_drenched
	id = "heretic_drenched"
	duration = 8 SECONDS
	tick_interval = -1
	status_type = STATUS_EFFECT_REPLACE
	alert_type = /atom/movable/screen/alert/status_effect/heretic_drenched
	on_remove_on_mob_delete = TRUE
	var/datum/weakref/tide_ref
	/// Капли с намокшего; снятие воды отпускает их догореть на полу.
	var/obj/effect/abstract/heretic_particle_holder/drips
	var/list/obj/effect/abstract/heretic_vfx_attached/tide_immerse/immersion
	var/immerse_depth = 0
	/// Захлёб на своей воде Пучины тянет на дно: вода смыкается над телом.
	var/sinking = FALSE

/datum/status_effect/heretic_drenched/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_tide/tide)
	if(QDELETED(tide))
		qdel(src)
		return
	tide_ref = WEAKREF(tide)
	return ..()

/datum/status_effect/heretic_drenched/on_apply()
	. = ..()
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	if(!tide || owner.stat == DEAD || IS_HERETIC(owner) || IS_HERETIC_MONSTER(owner))
		return FALSE
	tide.drenched += src
	owner.add_movespeed_modifier(/datum/movespeed_modifier/heretic_drenched)
	drips = heretic_vfx_attach_particles(owner, /particles/heretic_ascension/tide/drip, FALSE)
	var/datum/status_effect/heretic_tide_drowning/drowning = owner.has_status_effect(/datum/status_effect/heretic_tide_drowning)
	sinking = drowning?.sunk
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	update_immersion()
	return TRUE

/datum/status_effect/heretic_drenched/on_remove()
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	tide?.drenched.Remove(src)
	UnregisterSignal(owner, COMSIG_MOVABLE_MOVED)
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/heretic_drenched)
	heretic_vfx_release_particles(owner, drips)
	drips = null
	heretic_tide_unimmerse(immersion)
	immersion = null
	return ..()

/datum/status_effect/heretic_drenched/refresh()
	. = ..()
	update_immersion()

/datum/status_effect/heretic_drenched/proc/on_moved(datum/source)
	SIGNAL_HANDLER
	update_immersion()

/datum/status_effect/heretic_drenched/proc/wading_depth()
	if(!isturf(owner.loc) || (owner.movement_type & (FLYING | FLOATING)))
		return 0
	if(sinking)
		return HERETIC_TIDE_WADE_CHEST
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	if(tide?.in_own_pocket(owner) || tide?.on_own_current(owner))
		return HERETIC_TIDE_WADE_KNEE
	for(var/obj/effect/heretic_tide_puddle/puddle in owner.loc)
		if(!QDELETED(puddle))
			return HERETIC_TIDE_WADE_KNEE
	return 0

/datum/status_effect/heretic_drenched/proc/update_immersion()
	var/depth = wading_depth()
	if(depth == immerse_depth)
		return
	immerse_depth = depth
	heretic_tide_unimmerse(immersion)
	immersion = depth ? heretic_tide_immerse(owner, depth) : null

/datum/status_effect/heretic_drenched/be_replaced()
	on_remove()
	return ..()

/datum/status_effect/heretic_drenched/Destroy()
	. = ..()
	tide_ref = null
	return .

/datum/movespeed_modifier/heretic_drenched
	multiplicative_slowdown = 0.7
	blacklisted_movetypes = FLYING | FLOATING

/atom/movable/screen/alert/status_effect/heretic_drenched
	name = "Вода Пучины"
	desc = "Вода Пучины замедляет ваши шаги даже в нескользящей обуви. Полёт позволяет двигаться без этого замедления. Вода исчезнет через 8 секунд после последнего попадания магии или шага по чёрной воде Пучины."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "tide_drenched"

/datum/status_effect/eldritch/tide
	id = "tide_mark"
	mark_name = "Метка Пучины"
	mark_alert_state = "sigil_tide"
	effect_sprite_icon = 'modular_bluemoon/icons/obj/heretic_tide_effects.dmi'
	effect_sprite = "tide_mark"
	effect_sprite_layer = ABOVE_MOB_LAYER
	detonation_sound = 'modular_bluemoon/sound/heretic/tide_mark.ogg'
	detonation_visual = /obj/effect/temp_visual/heretic_tide/burst
	var/datum/weakref/tide_ref

/datum/status_effect/eldritch/tide/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_tide/tide)
	if(tide)
		tide_ref = WEAKREF(tide)
	return ..()

/datum/status_effect/eldritch/tide/on_apply()
	if(!..())
		return FALSE
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	if(!tide)
		return FALSE
	tide.marks += src
	return TRUE

/datum/status_effect/eldritch/tide/on_remove()
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	tide?.marks.Remove(src)
	return ..()

/datum/status_effect/eldritch/tide/on_effect()
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	if(tide?.can_use(tide.tide_body) && heretic_can_affect(tide.tide_body, owner, chargecost = 0))
		owner.adjustBruteLoss(8)
		owner.adjustStaminaLoss(12)
		tide.pool_under(owner)
		tide.lesson_event("mark", owner)
	return ..()

/obj/structure/heretic_tide_well
	name = "abyssal whirlpool"
	desc = "Вода вращается над сухим полом и тянет всё живое к чёрной воронке. Разбейте её или коснитесь нулевым жезлом, чтобы оборвать течение."
	icon = 'modular_bluemoon/icons/obj/heretic_tide_well.dmi'
	icon_state = "tide_whirlpool"
	pixel_x = -32
	pixel_y = -32
	anchored = TRUE
	density = FALSE
	max_integrity = 60
	layer = BELOW_MOB_LAYER
	var/datum/weakref/tide_ref
	var/expires_at
	var/outward = FALSE
	/// REF() целей, уже заплативших воронке заряд защиты.
	var/list/warded_victims
	var/static/list/churn_sounds = list(
		'modular_bluemoon/sound/heretic/tide_whirl_1.ogg',
		'modular_bluemoon/sound/heretic/tide_whirl_2.ogg',
	)
	COOLDOWN_DECLARE(well_pulse)

/obj/structure/heretic_tide_well/Initialize(mapload, datum/eldritch_knowledge/base_tide/tide)
	. = ..()
	if(QDELETED(tide))
		return INITIALIZE_HINT_QDEL
	tide_ref = WEAKREF(tide)
	expires_at = world.time + tide.well_lifetime()
	COOLDOWN_START(src, well_pulse, HERETIC_TIDE_WELL_INTERVAL)
	START_PROCESSING(SSobj, src)

/obj/structure/heretic_tide_well/Destroy()
	STOP_PROCESSING(SSobj, src)
	if(isturf(loc) && tide_ref)
		drain_away()
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	if(tide?.active_well == src)
		tide.active_well = null
	tide_ref = null
	return ..()

/obj/structure/heretic_tide_well/process()
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	if(!tide || QDELETED(tide.tide_body) || tide.tide_body.stat == DEAD || !IS_HERETIC(tide.tide_body) || world.time >= expires_at)
		qdel(src)
		return PROCESS_KILL
	if(!COOLDOWN_FINISHED(src, well_pulse))
		return
	COOLDOWN_START(src, well_pulse, HERETIC_TIDE_WELL_INTERVAL)
	pulse()

/obj/structure/heretic_tide_well/proc/pulse(erupting = FALSE)
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	var/mob/living/user = tide?.tide_body
	if(!tide || QDELETED(user) || user.stat == DEAD || !IS_HERETIC(user) || !tide.line_clear(user, src, 7) || world.time >= expires_at)
		return FALSE
	for(var/mob/living/victim in range(HERETIC_TIDE_WAVE_RADIUS, src))
		if(!isturf(victim.loc) || !tide.line_clear(src, victim, HERETIC_TIDE_WAVE_RADIUS))
			continue
		var/victim_key = REF(victim)
		if(!heretic_can_affect(user, victim, LAZYACCESS(warded_victims, victim_key) ? 0 : 1))
			LAZYSET(warded_victims, victim_key, TRUE)
			continue
		var/in_core = !outward && get_dist(victim, src) <= 1
		victim.adjustBruteLoss(erupting ? 12 : in_core ? 12 : 6)
		victim.adjustStaminaLoss(erupting ? 18 : in_core ? 12 : 8)
		tide.soak(victim)
		tide.move_with_tide(victim, src, !outward, reach_center = TRUE, collide = !outward)
		if(erupting || in_core)
			victim.Knockdown(erupting ? 1.5 SECONDS : 0.6 SECONDS)
		log_combat(user, victim, outward ? "оттесняет водоворотом" : "затягивает водоворотом")
	for(var/turf/tile in range(HERETIC_TIDE_WAVE_RADIUS, src))
		if(tide.line_clear(src, tile, HERETIC_TIDE_WAVE_RADIUS))
			tide.wet_floor(tile)
	new /obj/effect/temp_visual/heretic_tide/wave(get_turf(src))
	if(!erupting)
		churn()
	return TRUE

/// Оборот воронки слышен: удар воды и всасывание к центру. Возвращает сыгранный звук.
/obj/structure/heretic_tide_well/proc/churn()
	. = pick(churn_sounds)
	playsound(src, ., HERETIC_TIDE_WELL_PULSE_VOLUME, TRUE)

/// Воронка не пропадает рывком: вода проваливается в центр и стихает.
/obj/structure/heretic_tide_well/proc/drain_away()
	playsound(loc, GLOB.heretic_tide_event_sounds["drain"], HERETIC_TIDE_WELL_DRAIN_VOLUME, TRUE)
	var/obj/effect/temp_visual/heretic_vfx/ghost/drain = new(loc, src, null, HERETIC_TIDE_WELL_DRAIN_TIME)
	if(QDELETED(drain))
		return null
	drain.alpha = drain.model_share(255)
	drain.transform = matrix()
	animate(drain, alpha = 0, transform = matrix(HERETIC_TIDE_WELL_DRAIN_SCALE, 0, 0, 0, HERETIC_TIDE_WELL_DRAIN_SCALE, 0), time = HERETIC_TIDE_WELL_DRAIN_TIME, easing = SINE_EASING | EASE_IN)
	return drain

/obj/structure/heretic_tide_well/attackby(obj/item/item, mob/living/user)
	if(istype(item, /obj/item/nullrod))
		qdel(src)
		return
	return ..()

/obj/item/melee/sickly_blade/tide
	name = "abyssal harpoon"
	desc = "Изогнутый гарпун с бронзовой рукоятью. Внутри лезвия колышется чёрная вода, которой неведомы берега."
	icon = 'modular_bluemoon/icons/obj/heretic_tide.dmi'
	icon_state = "tide_blade"
	item_state = "tide_blade"
	route = PATH_TIDE
	mark_type = /datum/status_effect/eldritch/tide

/obj/item/heretic_path_relic/tide_bell
	name = "drowned bell"
	desc = "Водолазный колокол, умещающийся в ладони. Применение в руке переключает Сброс давления с притяжения на отталкивание и обратно. Щелчок по своей воронке в пяти клетках обращает её наружу или обратно: наружное течение отталкивает на клетку с 6 ушибами и 8 урона выносливости, без падения. Общая перезарядка - 10 секунд, с Прибоем - 3."
	icon_state = "tide_bell"

/obj/item/heretic_path_relic/tide_bell/attack_self(mob/living/user)
	ring(user)

/obj/item/heretic_path_relic/tide_bell/afterattack(atom/target, mob/living/user, proximity_flag, click_parameters)
	if(istype(target, /obj/structure/heretic_tide_well))
		return redirect_well(user, target)
	return ..()

/obj/item/heretic_path_relic/tide_bell/proc/redirect_well(mob/living/user, obj/structure/heretic_tide_well/well)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	if(!authorized(user) || !tide?.can_use(user) || !COOLDOWN_FINISHED(src, relic_cooldown) || QDELETED(well) || well.tide_ref?.resolve() != tide || world.time >= well.expires_at || !tide.line_clear(user, well))
		return FALSE
	well.outward = !well.outward
	well.color = well.outward ? "#7fb9c8" : initial(well.color)
	well.desc = well.outward ? "Вода расходится от центра. Раз в две секунды течение отталкивает на клетку, нанося 6 ушибов и 8 урона выносливости без падения. Разбейте воронку или коснитесь нулевым жезлом, чтобы оборвать течение." : initial(well.desc)
	COOLDOWN_START(src, relic_cooldown, tide.bell_cooldown())
	well.visible_message(span_warning("[well] меняет течение: вода теперь [well.outward ? "расходится от центра" : "стягивается в воронку"]!"))
	playsound(well, 'modular_bluemoon/sound/heretic/tide_bell.ogg', 45, FALSE)
	return TRUE

/obj/item/heretic_path_relic/tide_bell/proc/ring(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	if(!authorized(user) || !tide?.can_use(user) || !COOLDOWN_FINISHED(src, relic_cooldown))
		return FALSE
	tide.inward_tide = !tide.inward_tide
	tide.notify_resource_changed()
	COOLDOWN_START(src, relic_cooldown, tide.bell_cooldown())
	to_chat(user, span_eldritch("Колокол зовёт [tide.inward_tide ? "прилив: Сброс притягивает противников" : "отлив: Сброс отталкивает противников"]."))
	new /obj/effect/temp_visual/heretic_tide/wave(get_turf(user))
	flick("tide_bell_ring", src)
	playsound(user, 'modular_bluemoon/sound/heretic/tide_bell.ogg', 45, FALSE)
	return TRUE

/obj/effect/temp_visual/heretic_tide
	icon = 'modular_bluemoon/icons/obj/heretic_tide_effects.dmi'
	icon_state = "tide_wave"
	duration = 0.8 SECONDS
	randomdir = FALSE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	layer = ABOVE_MOB_LAYER

/obj/effect/temp_visual/heretic_tide/grasp
	icon_state = "tide_grasp"

/obj/effect/temp_visual/heretic_tide/wave

/obj/effect/temp_visual/heretic_tide/wave/Initialize(mapload, direction)
	. = ..()
	if(direction)
		setDir(direction)

/obj/effect/temp_visual/heretic_tide/burst
	icon_state = "tide_burst"
	duration = 1.9 SECONDS

/obj/effect/temp_visual/heretic_tide/warning
	icon_state = "tide_warning"
	duration = HERETIC_TIDE_DELUGE_CHANNEL

/obj/effect/temp_visual/heretic_tide/warning/drown
	duration = HERETIC_TIDE_DROWN_TELEGRAPH

/// Лужица выплюнутой воды: ложится перед лицом, у лежащего - у головы.
/obj/effect/temp_visual/heretic_tide/spill
	icon_state = "tide_choke_spill"
	duration = HERETIC_TIDE_SPILL_TIME
	plane = FLOOR_PLANE
	layer = ABOVE_NORMAL_TURF_LAYER

/obj/effect/temp_visual/heretic_tide/spill/Initialize(mapload, facing, lying)
	. = ..()
	if(lying)
		pixel_x = lying == HERETIC_TIDE_LYING_HEAD_EAST ? HERETIC_TIDE_SPILL_AHEAD : -HERETIC_TIDE_SPILL_AHEAD
		return
	switch(facing)
		if(EAST)
			pixel_x = HERETIC_TIDE_SPILL_AHEAD
		if(WEST)
			pixel_x = -HERETIC_TIDE_SPILL_AHEAD
		if(NORTH)
			pixel_y = HERETIC_TIDE_SPILL_BEHIND
		else
			pixel_y = -HERETIC_TIDE_SPILL_FRONT

/// Чёрная вода изо рта захлёбывающегося: поворачивается и ложится вместе с ним, пузыри всплывают над головой.
/obj/effect/abstract/heretic_vfx_attached/tide_choke
	vis_flags = VIS_INHERIT_PLANE | VIS_INHERIT_DIR

/obj/effect/abstract/heretic_vfx_attached/tide_choke/Initialize(mapload, atom/movable/host)
	transform = matrix(1, 0, 0, 0, 1, HERETIC_TIDE_CHOKE_RISE)
	return ..(mapload, host, 'modular_bluemoon/icons/obj/heretic_tide_effects.dmi', "tide_choke", 255, HERETIC_VFX_ATTACH_FADE, FALSE, FALSE)

/// Последний выплеск: вода рушится изо рта, у ног растекается лужица, струйки гаснут.
/obj/effect/abstract/heretic_vfx_attached/tide_choke/proc/spit_out()
	if(fading || QDELETED(src))
		return
	transform = null
	icon_state = "tide_choke_spit"
	var/atom/movable/host = host_ref?.resolve()
	if(host)
		playsound(host, GLOB.heretic_tide_event_sounds["spit"], HERETIC_TIDE_SPIT_VOLUME, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	addtimer(CALLBACK(src, PROC_REF(spill)), HERETIC_TIDE_SPILL_DELAY)
	fade_out(HERETIC_TIDE_SPIT_TIME)

/obj/effect/abstract/heretic_vfx_attached/tide_choke/proc/spill()
	var/mob/living/host = host_ref?.resolve()
	if(istype(host) && isturf(host.loc))
		new /obj/effect/temp_visual/heretic_tide/spill(host.loc, host.dir, host.lying)

/// Чёрная вода по колено или омутом над лежащим: дальний край под телом, ближний поверх и не поворачивается с ним.
/obj/effect/abstract/heretic_vfx_attached/tide_immerse

/obj/effect/abstract/heretic_vfx_attached/tide_immerse/Initialize(mapload, atom/movable/host, state, behind = FALSE)
	if(behind)
		vis_flags |= VIS_UNDERLAY
	return ..(mapload, host, 'modular_bluemoon/icons/obj/heretic_tide_effects.dmi', state, 255, HERETIC_VFX_ATTACH_FADE, FALSE)

/proc/heretic_tide_immerse(atom/movable/host, depth)
	var/state = depth >= HERETIC_TIDE_WADE_CHEST ? "tide_sink" : "tide_wade"
	return list(
		new /obj/effect/abstract/heretic_vfx_attached/tide_immerse(null, host, "[state]_back", TRUE),
		new /obj/effect/abstract/heretic_vfx_attached/tide_immerse(null, host, "[state]_front"),
	)

/proc/heretic_tide_unimmerse(list/water)
	for(var/obj/effect/abstract/heretic_vfx_attached/tide_immerse/layer as anything in water)
		layer.fade_out()

/// Корона воды вокруг вознёсшегося: задняя половина уходит под героя, передняя встаёт перед ним.
/obj/effect/temp_visual/heretic_tide_swell
	icon = 'modular_bluemoon/icons/effects/heretic_vfx.dmi'
	icon_state = "tide_swell_back"
	layer = BELOW_MOB_LAYER
	randomdir = FALSE
	duration = HERETIC_TIDE_SWELL_TIME

/obj/effect/temp_visual/heretic_tide_swell/front
	icon_state = "tide_swell_front"
	layer = ABOVE_MOB_LAYER

/// Пучина: капли стекают с намокшего и падают к ногам.
/particles/heretic_ascension/tide/drip
	icon_state = list("water_drop" = 1)
	count = 8
	spawning = 0.35
	position = generator("box", list(-8, -4, 0), list(8, 10, 0))
	velocity = list(0, -0.3, 0)
	gravity = list(0, -0.25)
	friction = 0
	lifespan = 0.9 SECONDS
	fade = 0.3 SECONDS
	fadein = 0.1 SECONDS

/// Пучина: брызги из-под шага по своей воде.
/particles/heretic_ascension/tide/step
	count = 8
	spawning = 8
	position = generator("box", list(-6, -13, 0), list(6, -9, 0))
	velocity = generator("box", list(-1.5, 1.5, 0), list(1.5, 3, 0))
	gravity = list(0, -0.45)
	friction = 0.02
	lifespan = 0.5 SECONDS
	fade = 0.2 SECONDS

/// Пучина: пена разлетается кольцом от Голоса Пучины.
/particles/heretic_ascension/tide/foam
	velocity = generator("circle", 4, 7)
	gravity = list(0, -0.2)
	friction = 0.12
	lifespan = 1 SECONDS
	fade = 0.4 SECONDS

/obj/effect/proc_holder/spell/self/heretic_tide
	clothes_req = FALSE
	invocation_type = "none"
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "tide_release"
	action_background_icon_state = "bg_ecult"
	charge_max = 20 SECONDS

/obj/effect/proc_holder/spell/self/heretic_tide/can_cast(mob/user, skipcharge, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	return ..() && heretic_check(user, tide?.can_use(user, ignores_grab(tide, user)), silent, tide?.use_block_reason(user) || "Способность недоступна вашему пути или текущему телу.")

/obj/effect/proc_holder/spell/self/heretic_tide/proc/ignores_grab(datum/eldritch_knowledge/base_tide/tide, mob/living/user)
	return FALSE

/obj/effect/proc_holder/spell/self/heretic_tide/release
	name = "Сброс давления"
	desc = "За 2 давления волна в двух клетках: 18 ушибов, 24 урона выносливости, падение на 2,5 секунды, и враги притягиваются к вам вплотную. Колокол меняет притяжение на отталкивание на две клетки, тогда упор в стену добавляет 8 ушибов. С глубины Тысячи саженей Сброс бесплатный и бьёт на клетку дальше. С Прибоем через секунду волна откатывает: прижатого к стене бьёт о неё снова (8 ушибов и падение на 1,5 секунды), остальных тащит на клетку назад и так же бьёт о преграду на пути; стоящих вплотную к вам откат не трогает."
	summary = "Волна в 2 клетках: 18 ушибов, 24 выносливости, падение на 2,5 секунды и притяжение к вам; 2 давления."
	charge_max = 15 SECONDS

/obj/effect/proc_holder/spell/self/heretic_tide/release/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	if(!tide?.release(user))
		heretic_revert_cast(user)

/obj/effect/proc_holder/spell/self/heretic_tide/leviathan
	name = "Голос Пучины"
	desc = "Бесплатная волна в трёх клетках после вознесения: 30 ушибов, 40 урона выносливости, падение на 3 секунды и снос на три клетки. Упор в стену добавляет 8 ушибов, пристёгнутых и закреплённых волна не сносит."
	summary = "Бесплатная волна в 3 клетках: 30 ушибов, 40 выносливости и падение на 3 секунды."
	charge_max = 30 SECONDS
	action_icon_state = "tide_ascend"

/obj/effect/proc_holder/spell/self/heretic_tide/leviathan/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	if(!tide?.release(user, ascended_wave = TRUE))
		heretic_revert_cast(user)

/obj/effect/proc_holder/spell/pointed/heretic_tide
	clothes_req = FALSE
	invocation_type = "none"
	range = HERETIC_TIDE_RANGE
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "tide_undertow"
	action_background_icon_state = "bg_ecult"
	charge_max = 20 SECONDS
	active_msg = "Укажите цель для магии Пучины."
	deactive_msg = "Вы отпускаете течение."

/obj/effect/proc_holder/spell/pointed/heretic_tide/can_cast(mob/user, skipcharge, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	return ..() && heretic_check(user, tide?.can_use(user), silent, tide?.use_block_reason(user) || "Способность недоступна вашему пути или текущему телу.")

/obj/effect/proc_holder/spell/pointed/heretic_tide/can_target(atom/target, mob/user, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	if(!heretic_check(user, tide, silent, "Способность недоступна вашему пути или текущему телу."))
		return FALSE
	var/reason = tide.line_failure(user, target)
	return heretic_check(user, !reason, silent, reason)

/obj/effect/proc_holder/spell/pointed/heretic_tide/well
	name = "Чёрный водоворот"
	desc = "За 2 давления воронка на 12 секунд (с Прибоем 16) в 5 клетках: первый удар в 2 клетках сбивает и притягивает, затем каждые 2 секунды тянет и бьёт. У неё 60 прочности, она работает, пока вы в 7 клетках без преград. Защищённого от магии не трогает и снимает с его защиты не больше одного заряда."
	summary = "Воронка на 12 секунд тянет и бьёт врагов в 2 клетках; 2 давления."
	charge_max = 30 SECONDS
	action_icon_state = "tide_well"

/obj/effect/proc_holder/spell/pointed/heretic_tide/well/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	if(!length(targets) || !tide?.create_well(user, get_turf(targets[1])))
		heretic_revert_cast(user)

/obj/effect/proc_holder/spell/pointed/heretic_tide/deluge
	name = "Обрушение толщи"
	desc = "Через секунду подготовки весь запас давления, не меньше 2, бьёт по области радиусом 2 в 5 клетках: 20 ушибов + 6 за давление и падение на 2 секунды. Затем 15 секунд море радиусом 4 мочит и замедляет врагов, а вам даёт давление раз в 4 секунды."
	summary = "Весь запас давления - удар по области и море на 15 секунд."
	charge_max = 25 SECONDS
	action_icon_state = "tide_deluge"

/obj/effect/proc_holder/spell/pointed/heretic_tide/deluge/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	var/turf/center = length(targets) ? get_turf(targets[1]) : null
	if(!tide?.can_use(user) || tide.combat_resource < HERETIC_TIDE_RELEASE_COST || !tide.line_clear(user, center))
		heretic_revert_cast(user)
		return
	var/list/telegraphed_turfs = tide.deluge_turfs(user, center)
	var/expected_generation = tide.tide_generation
	var/turf/origin = get_turf(user)
	for(var/turf/tile as anything in telegraphed_turfs)
		new /obj/effect/temp_visual/heretic_tide/warning(tile)
	user.visible_message(span_danger("[user] поднимает руки. Над полом проступает чёрная вода — сейчас обрушится прилив!"))
	playsound(center, 'modular_bluemoon/sound/heretic/tide_charge.ogg', 50, FALSE)
	if(!do_after(user, HERETIC_TIDE_DELUGE_CHANNEL, target = center, timed_action_flags = IGNORE_USER_LOC_CHANGE, extra_checks = CALLBACK(tide, TYPE_PROC_REF(/datum/eldritch_knowledge/base_tide, can_prepare_deluge), user, origin, center, expected_generation)) || QDELETED(src) || QDELETED(tide) || !tide.deluge(user, center, telegraphed_turfs, expected_generation))
		if(!QDELETED(src))
			heretic_revert_cast(user, "Подготовка сорвана: можно сместиться не дальше двух клеток от её начала. Сохраняйте видимость выбранной области в пяти клетках и возможность действовать; давление сохранено.")

/obj/effect/proc_holder/spell/pointed/heretic_tide/drown
	name = "Захлебнуться"
	desc = "За 2 давления вода секунду смыкается вокруг цели на мокром полу в 4 клетках. Не сошедшая с клетки цель 5 секунд захлёбывается: ни голоса, ни рации, за захлёб до 30 удушья (с Омутом в вашей воде - до 42). В вашей воде её тянет на дно, а если к концу ещё на мокром полу - теряет сознание на 10 секунд. Срывают полторы секунды на сухом, святая вода, нулевой жезл, защита от магии; растолкать - за 2 секунды. С Омутом захлёб в вашей воде длится 7 секунд, перезарядка 30 секунд; помощь по своему прорыву утягивает в изнанку цель охоты, что тонет у другого вашего прорыва."
	summary = "Через секунду цель на мокром полу 5 секунд захлёбывается, в вашей воде лежит на дне; 2 давления."
	range = HERETIC_TIDE_DROWN_RANGE
	charge_max = HERETIC_TIDE_DROWN_COOLDOWN
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "tide_drown"
	active_msg = "Укажите цель на мокром полу."

/obj/effect/proc_holder/spell/pointed/heretic_tide/drown/can_target(atom/target, mob/user, silent)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	if(!heretic_check(user, tide, silent, "Способность недоступна вашему пути или текущему телу."))
		return FALSE
	var/reason = tide.drown_block_reason(user, target)
	return heretic_check(user, !reason, silent, reason)

/obj/effect/proc_holder/spell/pointed/heretic_tide/drown/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	if(!length(targets) || !tide?.drown(user, targets[1]))
		heretic_revert_cast(user, tide?.tide_failure)

/obj/effect/proc_holder/spell/pointed/heretic_tide/current
	name = "Течение"
	desc = "На 20 секунд пускает полосу течения от вас к клетке не дальше 8 клеток. Полоса - ваша вода: враги на ней мокнут, Захлёб на ней тянет на дно. Раз в секунду она сносит лежащих и брошенные вещи, а вас ускоряет. Давление не тратит, перезарядка 30 секунд."
	summary = "Полоса вашей воды на 20 секунд: мочит врагов, сносит лежащих и вещи, ускоряет вас."
	range = HERETIC_TIDE_CURRENT_RANGE
	charge_max = HERETIC_TIDE_CURRENT_COOLDOWN
	active_msg = "Укажите, куда потечёт вода."

/obj/effect/proc_holder/spell/pointed/heretic_tide/current/can_target(atom/target, mob/user, silent)
	var/turf/origin = get_turf(user)
	var/turf/destination = get_turf(target)
	return heretic_check(user, origin && destination && destination != origin && destination.z == origin.z && get_dist(origin, destination) <= HERETIC_TIDE_CURRENT_RANGE, silent, "Укажите другую клетку не дальше восьми клеток от себя.")

/obj/effect/proc_holder/spell/pointed/heretic_tide/current/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	if(!length(targets) || !tide?.create_current(user, targets[1]))
		heretic_revert_cast(user, tide?.tide_failure)

/obj/effect/proc_holder/spell/self/heretic_tide/dive
	name = "Уйти в слив"
	desc = "Вплотную к своему прорыву выберите другой свой прорыв: через полторы секунды вы выходите у него. Стоит 2 давления, перезарядка 60 секунд; со знанием «Течение» - 1 давление и 30 секунд. Прорыв на другом этаже той же станции: +1 давление и 3 секунды погружения. Работает из слабого захвата, но не из крепкого. Со Стоком уход на 1 давление дешевле (не меньше 1), перезарядка 40 секунд, с Течением 20; стоя в своей воде, вы уходите и из крепкого захвата за 1 давление сверху."
	summary = "От своего прорыва к другому за 1,5 секунды, на другой этаж за 3; 2 давления, с Течением 1."
	charge_max = HERETIC_TIDE_DIVE_COOLDOWN
	action_icon = 'modular_bluemoon/icons/obj/heretic_actions.dmi'
	action_icon_state = "tide_dive"

/obj/effect/proc_holder/spell/self/heretic_tide/dive/ignores_grab(datum/eldritch_knowledge/base_tide/tide, mob/living/user)
	return tide?.grab_dive(user)

/obj/effect/proc_holder/spell/self/heretic_tide/dive/cast(list/targets, mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	var/atom/from_breach = tide?.adjacent_breach(user)
	if(!from_breach)
		heretic_revert_cast(user, tide?.dive_entry_reason(user) || "Способность недоступна вашему пути.")
		return
	var/list/exits = list()
	var/list/stack = SSmapping.get_connected_levels(user.z)
	for(var/atom/source as anything in tide.drains())
		var/turf/place = get_turf(source)
		if(source == from_breach || !tide.drain_reaches(user, place))
			continue
		var/floor = ""
		if(place.z != user.z)
			floor = stack.Find(place.z) > stack.Find(user.z) ? " (этаж выше, +[HERETIC_TIDE_DIVE_FLOOR_COST] давления)" : " (этаж ниже, +[HERETIC_TIDE_DIVE_FLOOR_COST] давления)"
		exits["[length(exits) + 1]. [source.name]: [get_area_name(source, TRUE)][floor]"] = source
	if(!length(exits))
		heretic_revert_cast(user, "Нужен второй прорыв на этом уровне или на другом этаже станции: выйти можно только у другого своего прорыва.")
		return
	var/choice = length(exits) == 1 ? exits[1] : tgui_input_list(user, "У какого прорыва выйти?", name, exits)
	if(QDELETED(src))
		return
	if(!(choice in exits))
		heretic_revert_cast(user, "Уход отменён: прорыв не выбран.")
		return
	if(QDELETED(tide) || !tide.dive(user, from_breach, exits[choice]))
		heretic_revert_cast(user, tide?.tide_failure)

/datum/eldritch_knowledge/tide_grasp
	name = "Хватка глубины"
	summary = "Хватка даёт 2 давления и мочит врага водой Пучины на 8 секунд."
	details = list(
		"Намокший враг замедлен даже в нескользящей обуви.",
		"Антимагия и союзники давления не дают.",
	)
	role = HERETIC_ROLE_GRASP
	gain_text = "На дне нет воздуха, но ладонь помнит вес каждого вдоха."
	cost = 1
	route = PATH_TIDE

/datum/eldritch_knowledge/tide_grasp/on_mansus_grasp(atom/target, mob/user, proximity_flag, click_parameters)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	if(!proximity_flag || !tide?.can_use(user) || !heretic_can_affect(user, target, chargecost = 0))
		return FALSE
	tide.gain_combat_resource(2)
	tide.soak(target)
	return TRUE

/datum/eldritch_knowledge/spell/tide_drown
	name = "Захлебнуться"
	summary = "За 2 давления цель на мокром полу 5 секунд захлёбывается, затем теряет сознание на 10 секунд."
	details = list(
		"Цель в 4 клетках по открытой линии должна стоять в вашей воде или в водяной луже, хоть от Сброса; мокрой одежды мало.",
		"Вода смыкается секунду: если цель сошла с клетки, захлёба нет, давление потрачено.",
		"Цель немеет: ни голоса, ни рации; 6 удушья в секунду, за захлёб до 30 (Омут - 42), выше 50 не поднимает и не убивает.",
		"В вашей воде - прорыв, метка, Течение, море, изнанка - захлёб тянет на дно: цель лежит и еле ползёт.",
		"Срывают 1,5 секунды на сухом, святая вода в крови или облитие, жезл, растолкать за 2 секунды, антимагия, ваша смерть.",
		"Сердце уводит цель с первой секунды захлёба; потом она минуту к нему невосприимчива. Перезарядка 40 секунд, с Омутом 30.",
	)
	role = HERETIC_ROLE_CAPTURE
	gain_text = "Я держал его под водой не руками. Вода сама помнила, как держать."
	cost = 1
	route = PATH_TIDE
	spell_to_add = /obj/effect/proc_holder/spell/pointed/heretic_tide/drown

/datum/eldritch_knowledge/tide_mark
	name = "Метка Пучины"
	summary = "Хватка ставит метку на 15 секунд; удар гарпуном её взрывает и разливает под целью вашу воду."
	details = list(
		"На груди цели висит якорь чёрной воды; удар гарпуном обрывает его на дно.",
		"Взрыв: 8 ушибов, 12 выносливости и единица давления владельцу клинка.",
		"Под целью на 9 секунд остаётся клетка вашей чёрной воды: она мочит, а Захлёб на ней тянет на дно.",
		"Так полный Захлёб возможен вдали от раковин; сошедшая с клетки цель из воды выходит.",
	)
	role = HERETIC_ROLE_MARK
	gain_text = "Вода отступила, оставив на коже очертания невозможного берега."
	cost = 2
	route = PATH_TIDE

/datum/eldritch_knowledge/tide_mark/on_mansus_grasp(atom/target, mob/user, proximity_flag, click_parameters)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	if(!proximity_flag || !tide?.can_use(user) || !heretic_can_affect(user, target, chargecost = 0))
		return FALSE
	var/mob/living/victim = target
	victim.apply_status_effect(/datum/status_effect/eldritch/tide, tide)
	return TRUE

/datum/eldritch_knowledge/tide_bell
	name = "Звон затонувшего храма"
	summary = "Лист золота и прут дают колокол: он переключает Сброс на отталкивание и обращает воронку."
	details = list(
		"Применение в руке переключает Сброс с притяжения на отталкивание на 2 клетки и обратно; упор в стену - 8 ушибов.",
		"Щелчок по своей воронке в 5 клетках обращает её наружу или обратно.",
		"Наружное течение раз в 2 секунды отталкивает на клетку: 6 ушибов, 8 выносливости, без падения.",
		"Давление не тратится, перезарядка 10 секунд, с Прибоем 3; колокол один и слушается только создателя.",
	)
	role = HERETIC_ROLE_RELIC
	gain_text = "В затонувшем храме всё ещё звонят к утренней службе."
	cost = 1
	route = PATH_TIDE
	required_atoms = list(/obj/item/stack/sheet/mineral/gold, /obj/item/stack/rods)
	result_atoms = list(/obj/item/heretic_path_relic/tide_bell)

/datum/eldritch_knowledge/tide_bell/recipe_snowflake_check(list/atoms, loc, list/selected_atoms, mob/living/user)
	return new_path_relic_available()

/datum/eldritch_knowledge/tide_bell/on_finished_recipe(mob/living/user, list/atoms, loc)
	return make_new_path_relic(user, get_turf(loc), /obj/item/heretic_path_relic/tide_bell)

/datum/eldritch_knowledge/spell/tide_current
	name = "Течение"
	summary = "Полоса вашей воды на 20 секунд сносит лежащих и вещи, ускоряет вас и удешевляет уход в слив."
	details = list(
		"Укажите клетку не дальше 8 клеток: полоса ложится от вас к ней и считается вашей водой.",
		"Враги на полосе мокнут, Захлёб на ней тянет на дно, а утопающего течение уносит к концу полосы.",
		"Раз в секунду сносит лежащих и брошенные вещи на клетку; стоящих, пристёгнутых и защищённых антимагией не трогает.",
		"Стены, закрытые двери, окна и машины обрывают полосу; новое течение заменяет прежнее.",
		"Без давления, перезарядка 30 секунд.",
		"С этим знанием Уйти в слив стоит 1 давление и перезаряжается 30 секунд вместо 60.",
	)
	role = HERETIC_ROLE_CONTROL
	gain_text = "Течения не спорят с берегом. Они просто уносят всё, что лежит у них на пути."
	cost = 2
	route = PATH_TIDE
	spell_to_add = /obj/effect/proc_holder/spell/pointed/heretic_tide/current

/datum/eldritch_knowledge/spell/tide_current/on_body_gain(mob/living/user)
	. = ..()
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	tide?.update_dive()

/datum/eldritch_knowledge/spell/tide_well
	name = "Чёрный водоворот"
	summary = "За 2 давления воронка на 12 секунд в 5 клетках тянет и бьёт врагов."
	details = list(
		"Первый удар в 2 клетках: 12 ушибов, 18 выносливости, падение на 1,5 секунды и притяжение.",
		"Каждые 2 секунды тянет врагов на клетку: на краю бьёт на 6 ушибов и 8 выносливости, у центра - на 12 и 12 и валит с ног.",
		"У воронки 60 прочности, нулевой жезл её разрушает; она работает, пока вы в 7 клетках от неё без преград.",
		"Защищённого от магии воронка не трогает.",
		"Одновременно одна, перезарядка 30 секунд.",
	)
	role = HERETIC_ROLE_ATTACK
	gain_text = "Воронка ведёт не вниз. Она ведёт домой."
	cost = 1
	route = PATH_TIDE
	spell_to_add = /obj/effect/proc_holder/spell/pointed/heretic_tide/well

/datum/eldritch_knowledge/tide_depth
	name = "Тысяча саженей"
	summary = "Запас давления до 5; неподвижно в своей воде вы уходите на глубину: там лечитесь и бьёте Сбросом даром."
	details = list(
		"Постойте 2 секунды неподвижно в своей воде - прорыв, метка, Течение, море или изнанка: вы уходите на глубину.",
		"На глубине вы лечите 2 ушиба или ожога в секунду, давление возвращается раз в 4 секунды; вас видно по колено в воде.",
		"Сброс с глубины бесплатный и бьёт на клетку дальше; он или любой шаг поднимают вас.",
	)
	role = HERETIC_ROLE_PASSIVE
	gain_text = "У глубины нет дна. Есть лишь предел того, что я готов вместить."
	cost = 2
	route = PATH_TIDE
	passive_values = list(5, 6, 7)
	passive_desc = "Запас давления: 5 / 6 / 7. Восстановление единицы: 10 / 8 / 6 секунд. Вознесение даёт запас 8 и восстановление за 4 секунды."

/datum/eldritch_knowledge/tide_depth/on_body_gain(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	tide?.update_capacity()

/datum/eldritch_knowledge/tide_depth/on_passive_upgrade(mob/living/user)
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	tide?.update_capacity()

/datum/eldritch_knowledge/spell/tide_deluge
	name = "Обрушение толщи"
	summary = "Весь запас давления обрушивается на область, затем разливается море на 15 секунд."
	details = list(
		"Через секунду подготовки область радиусом 2 в 5 клетках: 20 ушибов + 6 за давление, падение на 2 секунды.",
		"Выносливость: 20 + 3 за давление.",
		"Море радиусом 4: враги мокнут и замедляются, вы быстрее и получаете давление раз в 4 секунды.",
		"Вода не проходит сквозь стены, окна, закрытые двери и машины.",
		"Нужно не меньше 2 давления; в подготовке можно сместиться на 2 клетки, область стоит на месте.",
		"Если вы потеряете область из виду, уйдёте далеко или вас оглушат, удар сорвётся без расхода. Перезарядка 25 секунд.",
	)
	role = HERETIC_ROLE_ATTACK
	gain_text = "Я услышал треск стекла. Между нами и морем никогда не было ничего прочнее."
	cost = 2
	sacs_needed = HERETIC_PENULTIMATE_SACRIFICES
	route = PATH_TIDE
	spell_to_add = /obj/effect/proc_holder/spell/pointed/heretic_tide/deluge

/datum/eldritch_knowledge/final_eldritch/tide_final
	name = "Владыка Пучины"
	summary = "Половодье по всей станции, вода у ваших ног, давление растёт, открывается Голос Пучины."
	details = list(
		"Нужны 3 назначенные души и 3 человеческих трупа на руне станции; станция узнаёт место обряда, он длится 30 секунд.",
		"Запас давления 8, единица за 4 секунды; пол в 2 клетках вокруг вас залит водой.",
		"Половодье: прорывы не иссякают, в 6 источниках воды общих отсеков - коридоров, уборных, бара - бьют родники.",
		"Каждый открытый прорыв или родник лечит вас на 0,5 в секунду в воде прорывов, родников и моря; след у ног - нет.",
		"Экипаж закрывает источники ключом, сваркой, шваброй или нулевым жезлом; последний закрытый кончает половодье.",
		"Голос Пучины раз в 30 секунд: 30 ушибов, 40 выносливости, падение на 3 секунды и снос на 3 клетки.",
	)
	role = HERETIC_ROLE_ASCENSION
	gain_text = "Берег исчез. Осталось только моё дыхание, и море дышало вместе со мной. Теперь оно разливалось у моих ног, куда бы я ни шёл."
	route = PATH_TIDE
	required_atoms = list(/mob/living/carbon/human, /mob/living/carbon/human, /mob/living/carbon/human)
	ascension_spells = list(/obj/effect/proc_holder/spell/self/heretic_tide/leviathan)
	var/datum/weakref/tide_knowledge_ref

/datum/eldritch_knowledge/final_eldritch/tide_final/on_body_gain(mob/living/user)
	. = ..()
	if(!finished || applied_body != user)
		return
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	if(!tide)
		return
	tide_knowledge_ref = WEAKREF(tide)
	tide.ascension_active = TRUE
	tide.update_capacity()
	user.AddComponent(/datum/component/heretic_tide_flood, tide)

/// Половодье начинается один раз, с самого обряда: оживление и смена тела его не повторяют.
/datum/eldritch_knowledge/final_eldritch/tide_final/on_finished_recipe(mob/living/user, list/atoms, loc)
	. = ..()
	if(!. || simulated)
		return
	var/datum/antagonist/heretic/heretic = IS_HERETIC(user)
	var/datum/eldritch_knowledge/base_tide/tide = heretic?.get_knowledge(/datum/eldritch_knowledge/base_tide)
	tide?.start_spring_tide()

/datum/eldritch_knowledge/final_eldritch/tide_final/on_ascended_examine(datum/source, mob/examiner, list/examine_list)
	. = ..()
	var/datum/eldritch_knowledge/base_tide/tide = tide_knowledge_ref?.resolve()
	if(tide?.spring_tide_active() && tide.open_sources())
		examine_list += span_warning("Раны на нём затягиваются чёрной водой: пока из источников воды на станции бьют родники и открыты его прорывы, он лечится, стоя в их воде или в обрушенном море. Источников открыто: [tide.open_sources()]. Перекройте их ключом, сваркой, шваброй или нулевым жезлом.")

/datum/eldritch_knowledge/final_eldritch/tide_final/on_body_lose(mob/living/user)
	var/mob/living/body = applied_body || user
	qdel(body?.GetComponent(/datum/component/heretic_tide_flood))
	var/datum/eldritch_knowledge/base_tide/tide = tide_knowledge_ref?.resolve()
	tide_knowledge_ref = null
	if(tide)
		tide.ascension_active = FALSE
		tide.update_capacity()
	return ..()

/// Прилив: пол вокруг вознёсшегося залит его водой, враги в ней мокнут, а сам он по ней ходит быстрее.
/datum/component/heretic_tide_flood
	dupe_mode = COMPONENT_DUPE_UNIQUE
	var/datum/weakref/tide_ref
	var/list/obj/effect/heretic_tide_puddle/puddles = list()
	var/flood_timer
	COOLDOWN_DECLARE(step_splash)

/datum/component/heretic_tide_flood/Initialize(datum/eldritch_knowledge/base_tide/tide)
	if(!isliving(parent) || QDELETED(tide))
		return COMPONENT_INCOMPATIBLE
	tide_ref = WEAKREF(tide)

/datum/component/heretic_tide_flood/RegisterWithParent()
	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	RegisterSignal(parent, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine))
	flood()

/datum/component/heretic_tide_flood/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_MOVABLE_MOVED, COMSIG_PARENT_EXAMINE))
	var/mob/living/owner = parent
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/heretic_tide_flow)

/datum/component/heretic_tide_flood/Destroy()
	deltimer(flood_timer)
	flood_timer = null
	var/list/old_puddles = puddles
	puddles = list()
	QDEL_LIST(old_puddles)
	tide_ref = null
	return ..()

/datum/component/heretic_tide_flood/proc/flood()
	deltimer(flood_timer)
	flood_timer = addtimer(CALLBACK(src, PROC_REF(flood)), HERETIC_TIDE_FLOOD_INTERVAL, TIMER_STOPPABLE)
	var/mob/living/owner = parent
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	if(!tide?.ascension_active || owner.stat == DEAD || !isturf(owner.loc))
		return
	var/turf/center = owner.loc
	for(var/turf/open/tile in RANGE_TURFS(HERETIC_TIDE_FLOOD_RADIUS, center))
		if(!tide.line_clear(center, tile, HERETIC_TIDE_FLOOD_RADIUS) || !wet_tile(tile))
			continue
		for(var/mob/living/victim in tile)
			soak(victim)
	update_haste()

/datum/component/heretic_tide_flood/proc/wet_tile(turf/open/tile)
	if(!istype(tile) || isgroundlessturf(tile) || istype(tile, /turf/open/lava))
		return FALSE
	var/obj/effect/heretic_tide_puddle/puddle = own_puddle(tile)
	if(puddle)
		puddle.refresh()
	else
		new /obj/effect/heretic_tide_puddle(tile, src)
	return TRUE

/datum/component/heretic_tide_flood/proc/own_puddle(atom/place)
	if(!isturf(place))
		return null
	for(var/obj/effect/heretic_tide_puddle/puddle in place)
		if(!QDELETED(puddle) && puddle.flood_ref?.resolve() == src)
			return puddle
	return null

/datum/component/heretic_tide_flood/proc/soak(mob/living/victim)
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	if(tide?.ascension_active)
		tide.keep_soaked(victim)

/datum/component/heretic_tide_flood/proc/update_haste()
	var/mob/living/owner = parent
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	if(tide?.ascension_active && owner.stat != DEAD && own_puddle(owner.loc))
		owner.add_movespeed_modifier(/datum/movespeed_modifier/heretic_tide_flow)
	else
		owner.remove_movespeed_modifier(/datum/movespeed_modifier/heretic_tide_flow)

/datum/component/heretic_tide_flood/proc/puddle_gone(obj/effect/heretic_tide_puddle/puddle)
	puddles -= puddle
	var/mob/living/owner = parent
	if(owner.loc == puddle.loc)
		update_haste()

/datum/component/heretic_tide_flood/proc/on_moved(mob/living/source, atom/old_loc, movement_dir, forced)
	SIGNAL_HANDLER
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	if(tide?.ascension_active && source.stat != DEAD)
		if(wet_tile(source.loc) && COOLDOWN_FINISHED(src, step_splash) && heretic_vfx_watched(source))
			splash_step(source.loc)
	update_haste()

/// Брызги из-под шага по своей воде.
/datum/component/heretic_tide_flood/proc/splash_step(turf/place)
	COOLDOWN_START(src, step_splash, HERETIC_TIDE_STEP_SPLASH_COOLDOWN)
	heretic_vfx_burst(place, /particles/heretic_ascension/tide/step, HERETIC_VFX_BURST_TIME / 3, FALSE)

/datum/component/heretic_tide_flood/proc/on_examine(mob/living/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	examine_list += span_warning("У его ног разливается чёрная вода, за ним тянется мокрый след: пол в двух клетках от него залит, вошедшие в воду мокнут и замедляются, а по своей воде он ходит быстрее. Держитесь дальше двух клеток, не идите по следу и стреляйте издалека; стены, окна, закрытые двери и машины воду не пропускают, пристёгнутых и закреплённых его волна не сносит.")

/obj/effect/heretic_tide_puddle
	name = "abyssal water"
	desc = "Чёрная вода Пучины стоит на сухом полу. Вошедший в неё намокает и замедляется. Без хозяина рядом вода уходит за несколько секунд."
	icon = 'modular_bluemoon/icons/obj/heretic_tide_effects.dmi'
	icon_state = "tide_puddle"
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	plane = FLOOR_PLANE
	layer = ABOVE_NORMAL_TURF_LAYER
	var/datum/weakref/flood_ref
	var/datum/weakref/tide_ref
	var/expires_at
	var/expiry_timer
	var/lifetime = HERETIC_TIDE_FLOOD_LIFETIME

/obj/effect/heretic_tide_puddle/Initialize(mapload, datum/source)
	. = ..()
	if(QDELETED(source) || !attach(source))
		return INITIALIZE_HINT_QDEL
	var/static/list/loc_connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_entered),
	)
	AddElement(/datum/element/connect_loc, loc_connections)
	icon_state = puddle_state(loc)
	alpha = 0
	transform = matrix(HERETIC_TIDE_PUDDLE_SPREAD_SCALE, 0, 0, 0, HERETIC_TIDE_PUDDLE_SPREAD_SCALE, 0)
	animate(src, alpha = 255, transform = matrix(), time = HERETIC_TIDE_PUDDLE_RISE, easing = SINE_EASING | EASE_OUT)
	refresh()

/// Лужа случайной формы, но не той же, что у соседних по стороне: у каждой формы свой шаг кадра, и разлив не мигает в такт.
/obj/effect/heretic_tide_puddle/proc/puddle_state(turf/place)
	var/list/states = list(initial(icon_state))
	for(var/variant in 2 to HERETIC_TIDE_PUDDLE_VARIANTS)
		states += "[initial(icon_state)]_[variant]"
	var/list/free = states.Copy()
	for(var/direction in GLOB.cardinals)
		for(var/obj/effect/heretic_tide_puddle/neighbour in get_step(place, direction))
			free -= neighbour.icon_state
	return pick(length(free) ? free : states)

/obj/effect/heretic_tide_puddle/Destroy()
	if(isturf(loc))
		drain_away()
		for(var/mob/living/wader in loc)
			var/datum/status_effect/heretic_drenched/water = wader.has_status_effect(/datum/status_effect/heretic_drenched)
			water?.update_immersion()
	deltimer(expiry_timer)
	expiry_timer = null
	detach()
	return ..()

/obj/effect/heretic_tide_puddle/proc/attach(datum/component/heretic_tide_flood/flood)
	flood_ref = WEAKREF(flood)
	flood.puddles += src
	return TRUE

/obj/effect/heretic_tide_puddle/proc/detach()
	var/datum/component/heretic_tide_flood/flood = flood_ref?.resolve()
	flood?.puddle_gone(src)
	flood_ref = null
	tide_ref = null

/obj/effect/heretic_tide_puddle/proc/soak_arrival(mob/living/arrived)
	var/datum/component/heretic_tide_flood/flood = flood_ref?.resolve()
	flood?.soak(arrived)

/// Обновлённая вода держится ещё полный срок.
/obj/effect/heretic_tide_puddle/proc/refresh()
	deltimer(expiry_timer)
	expires_at = world.time + lifetime
	expiry_timer = QDEL_IN_STOPPABLE(src, lifetime)

/// Ушедшая вода, в срок или раньше, не пропадает рывком: её отпечаток стекает на месте.
/obj/effect/heretic_tide_puddle/proc/drain_away()
	var/obj/effect/temp_visual/heretic_vfx/ghost/drain = new(loc, src, null, HERETIC_TIDE_PUDDLE_DRAIN)
	if(QDELETED(drain))
		return
	drain.alpha = drain.model_share(255)
	drain.transform = matrix()
	animate(drain, alpha = 0, transform = matrix(HERETIC_TIDE_PUDDLE_DRAIN_SCALE, 0, 0, 0, HERETIC_TIDE_PUDDLE_DRAIN_SCALE, 0), time = HERETIC_TIDE_PUDDLE_DRAIN, easing = SINE_EASING | EASE_IN)

/obj/effect/heretic_tide_puddle/proc/on_entered(datum/source, atom/movable/arrived)
	SIGNAL_HANDLER
	if(isliving(arrived))
		soak_arrival(arrived)

/// Море после Обрушения: держится без хозяина рядом и принадлежит знанию, а не телу.
/obj/effect/heretic_tide_puddle/sea
	desc = "Чёрная вода Пучины разлилась после обрушения толщи. Вошедший в неё намокает и замедляется, а еретик в ней быстрее ходит и быстрее копит давление. Вода уходит через 15 секунд."
	lifetime = HERETIC_TIDE_SEA_LIFETIME

/obj/effect/heretic_tide_puddle/sea/attach(datum/eldritch_knowledge/base_tide/tide)
	tide_ref = WEAKREF(tide)
	tide.sea += src
	return TRUE

/obj/effect/heretic_tide_puddle/sea/detach()
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	tide_ref = null
	if(!tide)
		return
	tide.sea -= src
	if(tide.tide_body?.loc == loc)
		tide.update_water_haste()

/obj/effect/heretic_tide_puddle/sea/soak_arrival(mob/living/arrived)
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	if(tide && arrived != tide.tide_body)
		tide.keep_soaked(arrived)

/// Вода из взорванной метки: одна клетка ненадолго, но это своя вода, и Захлёб на ней тянет на дно.
/obj/effect/heretic_tide_puddle/sea/mark
	desc = "Чёрная вода выплеснулась из метки Пучины и стоит лужей на одной клетке. Вошедший в неё намокает и замедляется, а захлёбывающегося она тянет на дно. Через несколько секунд вода уходит."
	lifetime = HERETIC_TIDE_MARK_WATER_TIME

/// Вода прорыва держится, пока источник открыт: прорыв обновляет её раньше, чем она уйдёт.
/obj/effect/heretic_tide_puddle/breach
	desc = "Чёрная вода натекла из прорыва и не уходит в слив. Вошедший в неё намокает и замедляется. Прорыв закрывают гаечным ключом, сваркой, шваброй или нулевым жезлом по источнику воды."
	lifetime = HERETIC_TIDE_BREACH_WATER_TIME
	var/datum/weakref/breach_ref

/obj/effect/heretic_tide_puddle/breach/attach(datum/heretic_tide_breach/breach)
	breach_ref = WEAKREF(breach)
	tide_ref = WEAKREF(breach.tide)
	breach.puddles += src
	return TRUE

/obj/effect/heretic_tide_puddle/breach/detach()
	var/datum/heretic_tide_breach/breach = breach_ref?.resolve()
	breach?.puddles -= src
	breach_ref = null
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	tide_ref = null
	if(tide?.tide_body?.loc == loc)
		tide.update_water_haste()

/obj/effect/heretic_tide_puddle/breach/soak_arrival(mob/living/arrived)
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	if(tide && arrived != tide.tide_body)
		tide.keep_soaked(arrived)

/// Прорыв: вода из источника стоит вокруг него, пока его не закроют или не выйдет срок.
/datum/heretic_tide_breach
	var/atom/source
	var/datum/eldritch_knowledge/base_tide/tide
	var/list/obj/effect/heretic_tide_puddle/breach/puddles = list()
	var/refresh_timer
	var/expiry_timer
	/// Без срока: родник половодья или прорыв, который половодье сделало вечным.
	var/permanent = FALSE
	var/spring = FALSE

/datum/heretic_tide_breach/New(atom/source, datum/eldritch_knowledge/base_tide/tide, spring = FALSE)
	src.source = source
	src.tide = tide
	src.spring = spring
	if(spring)
		permanent = TRUE
	else
		expiry_timer = addtimer(CALLBACK(src, PROC_REF(expire)), HERETIC_TIDE_BREACH_LIFETIME, TIMER_STOPPABLE)
	RegisterSignal(source, COMSIG_ATOM_TOOL_ACT(TOOL_WRENCH), PROC_REF(on_wrench))
	RegisterSignal(source, COMSIG_ATOM_TOOL_ACT(TOOL_WELDER), PROC_REF(on_weld))
	RegisterSignal(source, COMSIG_ATOM_ITEM_INTERACTION, PROC_REF(on_item_interaction))
	RegisterSignal(source, COMSIG_ATOM_ATTACK_HAND, PROC_REF(on_hand))
	flood()

/datum/heretic_tide_breach/Destroy()
	deltimer(refresh_timer)
	deltimer(expiry_timer)
	refresh_timer = null
	expiry_timer = null
	UnregisterSignal(source, list(COMSIG_ATOM_TOOL_ACT(TOOL_WRENCH), COMSIG_ATOM_TOOL_ACT(TOOL_WELDER), COMSIG_ATOM_ITEM_INTERACTION, COMSIG_ATOM_ATTACK_HAND))
	var/list/old_puddles = puddles
	puddles = list()
	QDEL_LIST(old_puddles)
	source = null
	tide = null
	return ..()

/datum/heretic_tide_breach/proc/flood()
	deltimer(refresh_timer)
	refresh_timer = addtimer(CALLBACK(src, PROC_REF(flood)), HERETIC_TIDE_BREACH_REFRESH, TIMER_STOPPABLE)
	var/turf/center = get_turf(source)
	if(!center)
		return
	if(spring)
		playsound(source, 'modular_bluemoon/sound/heretic/tide_breach.ogg', HERETIC_TIDE_SPRING_VOLUME, TRUE)
	for(var/turf/open/tile in RANGE_TURFS(HERETIC_TIDE_BREACH_RADIUS, center))
		if(isgroundlessturf(tile) || istype(tile, /turf/open/lava) || !tide.line_clear(center, tile, HERETIC_TIDE_BREACH_RADIUS))
			continue
		var/obj/effect/heretic_tide_puddle/breach/puddle = puddle_at(tile)
		if(puddle)
			puddle.refresh()
		else
			new /obj/effect/heretic_tide_puddle/breach(tile, src)
		for(var/mob/living/victim in tile)
			if(victim != tide.tide_body)
				tide.keep_soaked(victim)
	tide.update_water_haste()

/datum/heretic_tide_breach/proc/puddle_at(turf/tile)
	for(var/obj/effect/heretic_tide_puddle/breach/puddle in tile)
		if(!QDELETED(puddle) && puddle.breach_ref?.resolve() == src)
			return puddle
	return null

/datum/heretic_tide_breach/proc/on_hand(atom/target, mob/living/user)
	SIGNAL_HANDLER
	return tide.on_drain_hand(source, user)

/datum/heretic_tide_breach/proc/expire()
	tide.close_breach(source)

/datum/heretic_tide_breach/proc/extend()
	if(permanent)
		return FALSE
	deltimer(expiry_timer)
	expiry_timer = addtimer(CALLBACK(src, PROC_REF(expire)), HERETIC_TIDE_BREACH_LIFETIME, TIMER_STOPPABLE)
	flood()
	return TRUE

/datum/heretic_tide_breach/proc/make_permanent()
	permanent = TRUE
	deltimer(expiry_timer)
	expiry_timer = null

/datum/heretic_tide_breach/proc/on_wrench(atom/target, mob/living/user, obj/item/tool)
	SIGNAL_HANDLER
	close_by_hand(user, tool, "перекрывает [source] гаечным ключом", "гаечным ключом")
	return TOOL_ACT_MELEE_CHAIN_BLOCKING

/datum/heretic_tide_breach/proc/on_weld(atom/target, mob/living/user, obj/item/tool)
	SIGNAL_HANDLER
	weld_shut(user, tool)
	return TOOL_ACT_MELEE_CHAIN_BLOCKING

/// Раковина разбирается ключом и моет предметы прямо в attackby, поэтому ключ, сварка, швабра и жезл перехватываются до него.
/datum/heretic_tide_breach/proc/on_item_interaction(atom/target, mob/living/user, obj/item/tool, params)
	SIGNAL_HANDLER
	if(tool.tool_behaviour == TOOL_WRENCH)
		close_by_hand(user, tool, "перекрывает [source] гаечным ключом", "гаечным ключом")
		return TOOL_ACT_MELEE_CHAIN_BLOCKING
	if(tool.tool_behaviour == TOOL_WELDER)
		weld_shut(user, tool)
		return TOOL_ACT_MELEE_CHAIN_BLOCKING
	if(istype(tool, /obj/item/mop))
		close_by_hand(user, tool, "вычерпывает шваброй чёрную воду из [source]", "шваброй")
		return TOOL_ACT_MELEE_CHAIN_BLOCKING
	if(!istype(tool, /obj/item/nullrod))
		return NONE
	var/datum/component/heretic_craft/craft = heretic_craft_on(source, spring ? HERETIC_TIDE_SPRING_CRAFT : HERETIC_TIDE_BREACH_CRAFT)
	craft?.on_attackby(source, tool, user, params)
	return TOOL_ACT_MELEE_CHAIN_BLOCKING

/datum/heretic_tide_breach/proc/weld_shut(mob/living/user, obj/item/tool)
	if(!tool.use(1))
		to_chat(user, span_warning("Чтобы заварить [source], нужна зажжённая сварка с топливом."))
		return FALSE
	close_by_hand(user, tool, "заваривает слив [source]", "сваркой")
	return TRUE

/datum/heretic_tide_breach/proc/close_by_hand(mob/living/user, obj/item/tool, action, method)
	if(tool.usesound)
		tool.play_tool_sound(source)
	else
		playsound(source, GLOB.heretic_tide_event_sounds["drain"], HERETIC_TIDE_WELL_DRAIN_VOLUME, TRUE)
	user.visible_message(span_warning("[user] [action], и чёрная вода уходит в слив."), span_notice("Вы закрываете [spring ? "родник" : "прорыв"] у [source], и чёрная вода уходит в слив."))
	log_game("[key_name(user)] закрывает [spring ? "родник половодья" : "прорыв"] Пучины у [source] ([source.type]) [method] в [AREACOORD(source)].")
	tide.close_breach(source)

/obj/effect/heretic_tide_current
	name = "abyssal current"
	desc = "По полу тянется тёмная полоса воды и течёт в одну сторону. Стоящих на ней она мочит и замедляет, а лежащих и брошенные вещи раз в секунду сносит на клетку к своему концу. Захлёбывающегося в ней тянет на дно. Течение держится 20 секунд."
	icon = 'modular_bluemoon/icons/obj/heretic_tide_effects.dmi'
	icon_state = "tide_current"
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	plane = FLOOR_PLANE
	layer = ABOVE_NORMAL_TURF_LAYER
	var/datum/weakref/tide_ref
	var/terminal = FALSE

/obj/effect/heretic_tide_current/Initialize(mapload, datum/eldritch_knowledge/base_tide/tide, direction, terminal = FALSE)
	. = ..()
	if(QDELETED(tide))
		return INITIALIZE_HINT_QDEL
	tide_ref = WEAKREF(tide)
	setDir(direction)
	src.terminal = terminal
	RegisterSignal(loc, COMSIG_PARENT_EXAMINE, PROC_REF(on_floor_examine))

/obj/effect/heretic_tide_current/Destroy()
	var/turf/place = loc
	tide_ref = null
	. = ..()
	if(!isturf(place))
		return
	for(var/mob/living/wader in place)
		var/datum/status_effect/heretic_drenched/water = wader.has_status_effect(/datum/status_effect/heretic_drenched)
		water?.update_immersion()

/obj/effect/heretic_tide_current/proc/on_floor_examine(turf/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	examine_list += span_warning(desc)

/datum/status_effect/heretic_tide_drowning
	var/held_since = 0
	id = "heretic_tide_drowning"
	duration = HERETIC_TIDE_DROWN_DURATION
	tick_interval = 1 SECONDS
	status_type = STATUS_EFFECT_UNIQUE
	on_remove_on_mob_delete = TRUE
	alert_type = /atom/movable/screen/alert/status_effect/heretic_tide_drowning
	examine_text = span_warning("SUBJECTPRONOUN захлёбывается: изо рта льётся чёрная вода, позвать на помощь не выходит. Вытащите на сухой пол и подержите там пару секунд, облейте святой водой, коснитесь нулевым жезлом или растолкайте за 2 секунды.")
	var/datum/weakref/tide_ref
	var/applied = FALSE
	var/interrupted = FALSE
	var/rescued = FALSE
	var/dry_since = 0
	/// В своей воде Пучины цель лежит и еле ползёт.
	var/sunk = FALSE
	var/obj/effect/abstract/heretic_vfx_attached/tide_choke/choke
	var/static/list/gurgle_sounds = list(
		'modular_bluemoon/sound/heretic/tide_gurgle1.ogg',
		'modular_bluemoon/sound/heretic/tide_gurgle2.ogg',
		'modular_bluemoon/sound/heretic/tide_gurgle3.ogg',
	)

/datum/status_effect/heretic_tide_drowning/on_creation(mob/living/new_owner, datum/eldritch_knowledge/base_tide/tide)
	tide_ref = WEAKREF(tide)
	if(tide)
		duration = tide.drown_duration(new_owner)
	return ..()

/datum/status_effect/heretic_tide_drowning/on_apply()
	. = ..()
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	if(!. || !tide)
		return FALSE
	applied = TRUE
	held_since = world.time
	tide.drownings += src
	ADD_TRAIT(owner, TRAIT_MUTE, HERETIC_TIDE_DROWN_TRAIT)
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	RegisterSignal(owner, COMSIG_PARENT_ATTACKBY, PROC_REF(on_attackby))
	RegisterSignal(owner, COMSIG_LIVING_HERETIC_SACRIFICE_STARTING, PROC_REF(on_sacrifice_starting))
	RegisterSignal(owner, COMSIG_LIVING_HERETIC_CAPTURE_SHAKEN, PROC_REF(on_shaken))
	RegisterSignal(owner, COMSIG_ATOM_EXPOSE_REAGENTS, PROC_REF(on_exposed))
	heretic_capture_hold(owner, HERETIC_TIDE_CAPTURE)
	choke = new(null, owner)
	tide.soak(owner)
	owner.visible_message(span_danger("[owner] захлёбывается: изо рта хлещет чёрная вода!"), span_userdanger("Горло заливает чёрная вода: ни крикнуть, ни позвать по рации!"))
	update_depth()
	gurgle()
	return TRUE

/datum/status_effect/heretic_tide_drowning/tick()
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	if(!tide || owner.stat == DEAD)
		qdel(src)
		return
	if(owner.reagents?.has_reagent(/datum/reagent/water/holywater))
		holy_rescue()
		return
	if(!still_wet(tide))
		dried_out()
		return
	if(!heretic_can_affect(tide.tide_body, owner, chargecost = 0))
		interrupted = TRUE
		qdel(src)
		return
	update_depth()
	gurgle()
	var/room = HERETIC_TIDE_DROWN_OXY_CAP - owner.getOxyLoss()
	if(room > 0)
		owner.adjustOxyLoss(min(HERETIC_TIDE_DROWN_OXY_PER_TICK, room))

/datum/status_effect/heretic_tide_drowning/proc/gurgle()
	. = pick(gurgle_sounds)
	playsound(owner, ., HERETIC_TIDE_GURGLE_VOLUME, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)

/// На своей воде Пучины захлёб тянет на дно: цель лежит и еле ползёт, на обычной луже - стоит как была.
/datum/status_effect/heretic_tide_drowning/proc/update_depth()
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	var/deep = !!tide?.on_own_water(owner)
	if(deep == sunk)
		return
	sunk = deep
	if(sunk)
		ADD_TRAIT(owner, TRAIT_FLOORED, HERETIC_TIDE_DROWN_TRAIT)
		owner.add_movespeed_modifier(/datum/movespeed_modifier/heretic_tide_undertow)
		owner.visible_message(span_danger("Чёрная вода утягивает [owner] на дно!"), span_userdanger("Вода тянет вас на дно: не встать, ползти тяжело. Выползайте из чёрной воды или зовите на помощь!"))
	else
		REMOVE_TRAIT(owner, TRAIT_FLOORED, HERETIC_TIDE_DROWN_TRAIT)
		owner.remove_movespeed_modifier(/datum/movespeed_modifier/heretic_tide_undertow)
	var/datum/status_effect/heretic_drenched/water = owner.has_status_effect(/datum/status_effect/heretic_drenched)
	if(water)
		water.sinking = sunk
		water.update_immersion()

/datum/status_effect/heretic_tide_drowning/proc/on_moved(datum/source)
	SIGNAL_HANDLER
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	if(!tide)
		qdel(src)
	else if(!still_wet(tide))
		dried_out()
	else
		update_depth()

/datum/status_effect/heretic_tide_drowning/proc/on_exposed(datum/source, list/exposed, datum/reagents/holder, method)
	SIGNAL_HANDLER
	for(var/datum/reagent/reagent as anything in exposed)
		if(istype(reagent, /datum/reagent/water/holywater))
			holy_rescue()
			return

/datum/status_effect/heretic_tide_drowning/proc/holy_rescue()
	owner.visible_message(span_warning("Святая вода выталкивает чёрную воду из горла [owner]."), span_notice("Святая вода выталкивает чёрную воду из горла: вы снова дышите."))
	log_game("[key_name(owner)] вырывается из захлёба Пучины святой водой в [AREACOORD(owner)].")
	interrupted = TRUE
	cough_up()

/datum/status_effect/heretic_tide_drowning/proc/dried_out()
	owner.visible_message(span_warning("[owner] выкашливает чёрную воду на сухой пол и снова дышит."), span_notice("Вы выкашливаете чёрную воду и снова можете дышать."))
	cough_up()

/// Цель вырвалась сама или ей помогли: вода выходит из горла.
/datum/status_effect/heretic_tide_drowning/proc/cough_up()
	rescued = TRUE
	qdel(src)

/// Шаг на сухое не обрывает захлёб сразу: цель должна пробыть вне воды HERETIC_TIDE_DROWN_DRY_GRACE.
/datum/status_effect/heretic_tide_drowning/proc/still_wet(datum/eldritch_knowledge/base_tide/tide)
	if(tide.on_wet_floor(owner))
		dry_since = 0
		return TRUE
	dry_since ||= world.time
	return world.time - dry_since < HERETIC_TIDE_DROWN_DRY_GRACE

/datum/status_effect/heretic_tide_drowning/proc/on_attackby(mob/living/source, obj/item/item, mob/living/user, params)
	SIGNAL_HANDLER
	if(!istype(item, /obj/item/nullrod))
		return NONE
	user.visible_message(span_warning("[user] касается [source] нулевым жезлом, и чёрная вода выплёскивается из горла."), span_notice("Вы касаетесь [source] нулевым жезлом, и вода отпускает."))
	log_game("[key_name(user)] развеивает захлёб Пучины у [key_name(source)] нулевым жезлом в [AREACOORD(source)].")
	cough_up()
	return COMPONENT_NO_AFTERATTACK

/datum/status_effect/heretic_tide_drowning/proc/on_sacrifice_starting(datum/source)
	SIGNAL_HANDLER
	interrupted = TRUE
	qdel(src)

/datum/status_effect/heretic_tide_drowning/proc/on_shaken(datum/source, mob/living/helper)
	SIGNAL_HANDLER
	interrupted = TRUE
	cough_up()

/datum/status_effect/heretic_tide_drowning/on_remove()
	if(!applied)
		return ..()
	UnregisterSignal(owner, list(COMSIG_MOVABLE_MOVED, COMSIG_PARENT_ATTACKBY, COMSIG_LIVING_HERETIC_SACRIFICE_STARTING, COMSIG_LIVING_HERETIC_CAPTURE_SHAKEN, COMSIG_ATOM_EXPOSE_REAGENTS))
	heretic_capture_unhold(owner, HERETIC_TIDE_CAPTURE)
	REMOVE_TRAIT(owner, TRAIT_FLOORED, HERETIC_TIDE_DROWN_TRAIT)
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/heretic_tide_undertow)
	var/datum/status_effect/heretic_drenched/water = owner.has_status_effect(/datum/status_effect/heretic_drenched)
	if(water?.sinking)
		water.sinking = FALSE
		water.update_immersion()
	if(QDELETED(owner))
		qdel(choke)
	else if(rescued)
		choke?.spit_out()
	else
		choke?.fade_out()
	choke = null
	REMOVE_TRAIT(owner, TRAIT_MUTE, HERETIC_TIDE_DROWN_TRAIT)
	var/datum/eldritch_knowledge/base_tide/tide = tide_ref?.resolve()
	tide_ref = null
	tide?.drownings -= src
	// Истёкший срок отличает естественный конец от срыва и снятия.
	var/knocked_out = !interrupted && tide && world.time > duration && owner.stat != DEAD && still_wet(tide) && heretic_can_affect(tide.tide_body, owner, chargecost = 0)
	if(knocked_out)
		owner.Unconscious(HERETIC_TIDE_DROWN_SLEEP)
		heretic_capture_knock_out(owner, tide, HERETIC_TIDE_CAPTURE, HERETIC_TIDE_DROWN_SLEEP)
		owner.visible_message(span_danger("[owner] обмякает, захлебнувшись чёрной водой."), span_userdanger("Вода заполняет лёгкие, и всё темнеет."))
	heretic_capture_release(owner, HERETIC_TIDE_CAPTURE, knocked_out ? HERETIC_TIDE_DROWN_SLEEP : 0, knocked_out ? INFINITY : heretic_capture_held_for(held_since))
	return ..()

/atom/movable/screen/alert/status_effect/heretic_tide_drowning
	name = "Захлёб"
	desc = "Горло залито чёрной водой: вы не можете говорить ни вслух, ни в рацию, удушье растёт. В чёрной воде Пучины вас тянет на дно: встать не выйдет, ползти тяжело. Выберитесь или пусть вас вытащат на сухой пол и продержитесь там пару секунд; спасают святая вода - выпить или облиться, нулевой жезл, растолкать за 2 секунды или защита от магии в руках. Иначе через несколько секунд вы потеряете сознание на 10 секунд."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "tide_drowning"

/atom/movable/screen/alert/heretic_tide_depth
	name = "Тысяча саженей"
	desc = "Вы на глубине своей воды: раны затягиваются на 2 в секунду, следующий Сброс бесплатный и бьёт на клетку дальше, давление возвращается раз в 4 секунды. Шаг, Сброс или смерть поднимают вас."
	icon = 'modular_bluemoon/icons/obj/heretic_alerts.dmi'
	icon_state = "tide_depth"

/datum/movespeed_modifier/heretic_tide_flow
	multiplicative_slowdown = -HERETIC_TIDE_FLOOD_HASTE

/datum/movespeed_modifier/heretic_tide_sea
	multiplicative_slowdown = -HERETIC_TIDE_FLOOD_HASTE

/datum/movespeed_modifier/heretic_tide_undertow
	multiplicative_slowdown = HERETIC_TIDE_UNDERTOW_SLOWDOWN
	flags = IGNORE_NOSLOW

#undef HERETIC_TIDE_RANGE
#undef HERETIC_TIDE_CHANNEL_MOVEMENT
#undef HERETIC_TIDE_WAVE_RADIUS
#undef HERETIC_TIDE_RELEASE_COST
#undef HERETIC_TIDE_HARVEST_TIME
#undef HERETIC_TIDE_WELL_LIFETIME
#undef HERETIC_TIDE_WELL_INTERVAL
#undef HERETIC_TIDE_ASCENDED_CAPACITY
#undef HERETIC_TIDE_PUDDLE_TIME
#undef HERETIC_TIDE_PRESSURE_INTERVAL
#undef HERETIC_TIDE_COLLISION_DAMAGE
#undef HERETIC_TIDE_PUDDLE_RISE
#undef HERETIC_TIDE_PUDDLE_DRAIN
#undef HERETIC_TIDE_PUDDLE_DRAIN_SCALE
#undef HERETIC_TIDE_STEP_SPLASH_COOLDOWN
#undef HERETIC_TIDE_SWELL_TIME
#undef HERETIC_TIDE_VOICE_WAVE_TIME
#undef HERETIC_TIDE_VOICE_FLASH_RANGE
#undef HERETIC_TIDE_VOICE_FLASH_POWER
#undef HERETIC_TIDE_VOICE_FLASH_TIME
#undef HERETIC_TIDE_VOICE_QUAKE
#undef HERETIC_TIDE_VOICE_QUAKE_RADIUS
#undef HERETIC_TIDE_VOICE_QUAKE_TIME
#undef HERETIC_TIDE_DELUGE_CHANNEL
#undef HERETIC_TIDE_SEA_RADIUS
#undef HERETIC_TIDE_SEA_LIFETIME
#undef HERETIC_TIDE_SEA_PRESSURE_INTERVAL
#undef HERETIC_TIDE_BREACH_CRAFT
#undef HERETIC_TIDE_BREACH_CLUE
#undef HERETIC_TIDE_SOURCES_DATIVE
#undef HERETIC_TIDE_BREACH_WATER_TIME
#undef HERETIC_TIDE_SPRING_CRAFT
#undef HERETIC_TIDE_SPRING_CLUE
#undef HERETIC_TIDE_SPRING_VOLUME
#undef HERETIC_TIDE_CAPTURE
#undef HERETIC_TIDE_DROWN_RANGE
#undef HERETIC_TIDE_DROWN_COST
#undef HERETIC_TIDE_DROWN_COOLDOWN
#undef HERETIC_TIDE_DROWN_TRAIT
#undef HERETIC_TIDE_CURRENT_RANGE
#undef HERETIC_TIDE_CURRENT_INTERVAL
#undef HERETIC_TIDE_CURRENT_COOLDOWN
#undef HERETIC_TIDE_DIVE_TIME
#undef HERETIC_TIDE_DIVE_REACH
#undef HERETIC_TIDE_CHOKE_RISE
#undef HERETIC_TIDE_SPIT_TIME
#undef HERETIC_TIDE_SPIT_VOLUME
#undef HERETIC_TIDE_SPILL_DELAY
#undef HERETIC_TIDE_SPILL_TIME
#undef HERETIC_TIDE_SPILL_AHEAD
#undef HERETIC_TIDE_SPILL_FRONT
#undef HERETIC_TIDE_SPILL_BEHIND
#undef HERETIC_TIDE_LYING_HEAD_EAST
#undef HERETIC_TIDE_UNDERTOW_SLOWDOWN
#undef HERETIC_TIDE_WADE_KNEE
#undef HERETIC_TIDE_WADE_CHEST
#undef HERETIC_TIDE_SUBMERGE_DELAY
#undef HERETIC_TIDE_SUBMERGE_REACH
#undef HERETIC_TIDE_DEPTH_ALERT
#undef HERETIC_TIDE_RELEASE_VOLUME
#undef HERETIC_TIDE_BREACH_VOLUME
#undef HERETIC_TIDE_GURGLE_VOLUME
#undef HERETIC_TIDE_WELL_PULSE_VOLUME
#undef HERETIC_TIDE_WELL_DRAIN_VOLUME
#undef HERETIC_TIDE_WELL_DRAIN_TIME
#undef HERETIC_TIDE_WELL_DRAIN_SCALE
#undef HERETIC_TIDE_PUDDLE_SPREAD_SCALE
