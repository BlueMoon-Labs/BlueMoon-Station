GLOBAL_VAR_INIT(zombie_director, null)

#define HECU_SLEEPER_DEATH_COOLDOWN 100 SECONDS

// =============================================================================
// FORWARD DECLARATIONS (ПРОТОТИПЫ)
// =============================================================================
/datum/ai_director/zombie_mission

// =============================================================================
// MAIN SUBSYSTEM
// =============================================================================
SUBSYSTEM_DEF(blackmesa_events)
	name = "Black Mesa Events"
	runlevels = RUNLEVEL_GAME
	wait = 3000
	var/list/event_controls = list()
	var/zombie_director_ref
	var/hecu_conflict_mode
	var/hecu_conflict_round_start_time
	var/list/hecu_role_landmarks = list()
	var/hecu_roles_activated = FALSE
	// Ставит маркер hecu_retreat_marker: после "потери связи с HECU" война
	// больше не должна выставлять machinegunner/sniper спавнеры.
	var/hecu_roles_purged = FALSE
	// HECU ghost roles that appear mid-round via hecu_role_spawn landmarks.
	// Excludes the deserter (/hecu/lost) and the war-only sniper/machinegunner.
	var/list/hecu_role_landmark_types = list(
		/obj/effect/landmark/awaymission/blackmesa/hecu_role_spawn/hecu,
		/obj/effect/landmark/awaymission/blackmesa/hecu_role_spawn/breacher,
		/obj/effect/landmark/awaymission/blackmesa/hecu_role_spawn/medic,
		/obj/effect/landmark/awaymission/blackmesa/hecu_role_spawn/engineer,
		/obj/effect/landmark/awaymission/blackmesa/hecu_role_spawn/leader,
	)
	var/list/area/cached_mission_areas = null
	// ckey -> world.time последней смерти игрока (в любой роли). Нужен для
	// кулдауна входа в боевые sleeper-роли HECU/Black Ops: недавно погибший
	// не может сразу переродиться sleeper'ом.
	var/list/recent_player_deaths = list()

/datum/controller/subsystem/blackmesa_events/Initialize(time, zlevel)
	if(SSticker)
		hecu_conflict_round_start_time = SSticker.round_start_time
	for(var/type in typesof(/datum/round_event_control/blackmesa))
		if(type == /datum/round_event_control/blackmesa)
			continue
		var/datum/round_event_control/E = new type()
		if(!E.typepath)
			continue
		event_controls += E


	initialize_zombie_director()
	zombie_director_ref = GLOB.zombie_director
	deploy_hecu_role_landmarks()
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH, PROC_REF(on_player_death))
	return ..()

/datum/controller/subsystem/blackmesa_events/fire(resumed = FALSE)
	// Подчистка протухших записей о смертях - assoc иначе растёт весь раунд.
	var/list/stale_deaths = list()
	for(var/dead_ckey in recent_player_deaths)
		if(world.time - recent_player_deaths[dead_ckey] > HECU_SLEEPER_DEATH_COOLDOWN)
			stale_deaths += dead_ckey
	for(var/dead_ckey in stale_deaths)
		recent_player_deaths -= dead_ckey

	// Mission load check - areas are static per round, cache the scan.
	// Z-level пересоздаётся при рестарте раунда - мёртвые area выкидываем из кэша.
	if(isnull(cached_mission_areas) || (cached_mission_areas.len && QDELETED(cached_mission_areas[1])))
		cached_mission_areas = get_areas(/area/awaymission/ihategordon, TRUE)
	var/list/mission_areas = cached_mission_areas
	if(!mission_areas || !mission_areas.len)
		return

	// Не крутим события на пустую мезу: без живых игроков в гейте любой
	// ивент (локаутдаун, блэкаут, орды) - это таймеры и сканы машин впустую.
	if(!mesa_has_living_players())
		return

	if(!length(event_controls))
		return

	// Get current difficulty level from zombie director
	var/current_difficulty = 0
	if(GLOB.zombie_director)
		var/datum/ai_director/zombie_mission/D = GLOB.zombie_director
		if(D)
			current_difficulty = D.difficulty_level

	var/list/possible_events = list()
	for(var/datum/round_event_control/E in event_controls)
		if(!E)
			continue
		if(E.max_occurrences > 0 && E.occurrences >= E.max_occurrences)
			continue
		// Check if event meets difficulty requirement
		if(istype(E, /datum/round_event_control/blackmesa))
			var/datum/round_event_control/blackmesa/BE = E
			if(BE && BE.min_difficulty_level > current_difficulty)
				continue
		possible_events += E

	if(!length(possible_events))
		return

	var/list/event_weights = list()
	for(var/datum/round_event_control/E in possible_events)
		if(!E)
			continue
		event_weights[E] = E.weight

	var/datum/round_event_control/selected = pickweight(event_weights)
	if(selected)
		selected.runEvent(random = TRUE)

// z-фолбэк для тайлов вне ihategordon-area (внешние плиты гейта/шлюза):
// достаточно было совпадения z с миссией, и игрок на любом другом контенте
// с тем же номером z (главная дека!) считался "на миссии" - ивенты и анонсы
// крутились весь раунд без людей в гейте. Теперь z-фолбэк требует ещё и
// попадания в прямоугольник карты миссии с запасом на плиты шлюза/шаттла
// за краем карты. Границы кладёт on_map_loaded в GLOB.ihategordon_zlevels.
var/ihategordon_zone_pad = 8

/datum/controller/subsystem/blackmesa_events/proc/mesa_turf_in_mission(turf/T)
	if(!T)
		return FALSE
	var/bounds = GLOB.ihategordon_zlevels[T.z]
	if(!bounds)
		return FALSE
	return T.x >= bounds[MAP_MINX] - ihategordon_zone_pad && T.x <= bounds[MAP_MAXX] + ihategordon_zone_pad && T.y >= bounds[MAP_MINY] - ihategordon_zone_pad && T.y <= bounds[MAP_MAXY] + ihategordon_zone_pad

/// Множество z-уровней миссии - для дешёвого отсева объектов на чужих z
/// до вызова get_area() в циклах по machines_by_type.
/datum/controller/subsystem/blackmesa_events/proc/mesa_mission_zset()
	var/zones = alist()
	for(var/z in GLOB.ihategordon_zlevels)
		zones[z] = TRUE
	return zones

// Есть ли живой игрок на месе: внутри area/awaymission/ihategordon или на
// тайле миссии вне area (тамбур, скалы - ивентовые area их не покрывают).
/datum/controller/subsystem/blackmesa_events/proc/mesa_has_living_players()
	for(var/mob/M in GLOB.player_list)
		if(!M || isnewplayer(M) || !isliving(M) || M.stat == DEAD)
			continue
		// Единая проверка с mesa_actor_in_zone:(area/turf-фолбэк) - игрок на
		// безarea-турфе внутри границ миссии тоже считается "на месе".
		if(mesa_actor_in_zone(M))
			return TRUE
	return FALSE

/datum/controller/subsystem/blackmesa_events/proc/mesa_announce(text, title = "", sound = null, excluded_faction = null)
	if(!text)
		return
	var/announcement = "<h1 class='alert'>Black Mesa Announcement System</h1>"
	if(title)
		announcement += "<br><h2 class='alert'>[html_encode(title)]</h2>"
	announcement += "<br>[span_alert("[html_encode(text)]")]<br>"

	var/s = sound ? sound(sound) : null
	var/players_notified = 0
	for(var/mob/M in GLOB.player_list)
		if(!M)
			continue
		if(isnewplayer(M))
			continue
		// Та же проверка, что у трансивера (mesa_actor_in_zone): area/ihategordon
		// ИЛИ тайл миссии вне area. Раньше тут был ранний continue при !A - игрок
		// на безarea-турфе внутри границ миссии не получал объявления вообще.
		if(!mesa_actor_in_zone(M))
			continue
		if(excluded_faction && isliving(M))
			var/mob/living/living_mob = M
			if(excluded_faction in living_mob.faction)
				continue
		to_chat(M, announcement)
		players_notified++
		if(s && M.client && M.client.prefs && (M.client.prefs.toggles & SOUND_ANNOUNCEMENTS))
			SEND_SOUND(M, s)

	log_world("mesa_announce: '[title]' - notified [players_notified] players in Black Mesa area")

// Объявление войны/перемирия HECU - в стилистике priority_announcement
// (тот же блок, что у объявлений ССО/синдиката), но с фильтром по зоне
// Сектора H. Звук идёт через send_announcement_sound - учитывает тумблер
// SOUND_ANNOUNCEMENTS и ползунок громкости объявлений.
/datum/controller/subsystem/blackmesa_events/proc/mesa_conflict_announce(text, title = "", sound_path = null, excluded_faction = null, important = FALSE)
	if(!text)
		return
	var/announcement = build_priority_announcement(text, title, type = null, sender_override = "HECU COMMAND", has_important_message = important)
	var/list/listeners = list()
	for(var/mob/M in GLOB.player_list)
		if(!M || isnewplayer(M))
			continue
		if(!mesa_actor_in_zone(M))
			continue
		if(excluded_faction && isliving(M))
			var/mob/living/living_mob = M
			if(excluded_faction in living_mob.faction)
				continue
		to_chat(M, announcement)
		if(M.client)
			listeners += M.client
	send_announcement_sound(sound_path, "announcements", listeners)
	log_world("mesa_conflict_announce: '[title]' - notified [listeners.len] players in Black Mesa area")

// Единая проверка "игрок в зоне Сектора H" для трансивера и declare_hecu_conflict:
// area/ihategordon ИЛИ тайл миссии вне area (турфы /area/space - тамбур, скалы).
/datum/controller/subsystem/blackmesa_events/proc/mesa_actor_in_zone(mob/L)
	var/turf/UT = get_turf(L)
	if(!UT)
		return FALSE
	if(istype(get_area(L), /area/awaymission/ihategordon))
		return TRUE
	return mesa_turf_in_mission(UT)

/datum/controller/subsystem/blackmesa_events/proc/declare_hecu_conflict(mob/living/user, conflict_mode, custom_announcement)
	if(SSticker && hecu_conflict_round_start_time != SSticker.round_start_time)
		hecu_conflict_round_start_time = SSticker.round_start_time
		hecu_conflict_mode = null
	if(hecu_conflict_mode)
		to_chat(user, span_warning("Конфликт уже был объявлен. Повторное объявление невозможно."))
		return FALSE
	if(!user || !user.client || !(FACTION_HECU in user.faction) || !mesa_actor_in_zone(user))
		to_chat(user, span_warning("Устройство работает только для HECU внутри гейта Сектора H."))
		return FALSE
	if(conflict_mode != "war" && conflict_mode != "truce")
		to_chat(user, span_warning("Выбран неизвестный режим объявления."))
		return FALSE

	hecu_conflict_mode = conflict_mode
	var/announcement = custom_announcement
	if(!announcement)
		if(conflict_mode == "war")
			announcement = "Командование HECU объявляет Сектор H зоной боевых действий. Приказ: уничтожить экспедиторов и учёных Чёрной Мезы, находившихся в гейте на момент объявления."
		else
			announcement = "Командование HECU объявляет перемирие. Из-за установления перемирия конфликт между HECU и персоналом Сектора H невозможен. Всем сотрудникам, кроме HECU, оставаться в гейте и соблюдать указания командования."

	if(conflict_mode == "war")
		mesa_conflict_announce(
			announcement,
			"HECU: ОБЪЯВЛЕНИЕ ВОЙНЫ",
			'modular_bluemoon/sound/ambience/mesa/hecudanger.ogg',
			important = TRUE,
		)
		issue_hecu_orders(
			"Приказ HECU: уничтожить экспедиторов и учёных Чёрной Мезы, находившихся в гейте в момент объявления войны.",
			"Уничтожить экспедиторов и учёных Чёрной Мезы, находившихся в Секторе H в момент объявления войны.",
		)
		if(!hecu_roles_purged)
			spawn_conflict_ghost_roles(
				/obj/effect/mob_spawn/human/black_mesa/hecu/machinegunner,
				/obj/effect/landmark/awaymission/blackmesa/hecu_machinegunner_spawn,
				1,
				"HECU: пулемётчик прибыл",
			)
			spawn_conflict_ghost_roles(
				/obj/effect/mob_spawn/human/black_mesa/hecu/sniper,
				/obj/effect/landmark/awaymission/blackmesa/hecu_sniper_spawn,
				1,
				"HECU: снайпер прибыл",
			)
		return TRUE

	mesa_conflict_announce(
		announcement,
		"HECU: ПЕРЕМИРИЕ",
		'modular_bluemoon/sound/ambience/mesa/BMAS1.ogg',
		FACTION_HECU,
	)
	issue_hecu_orders(
		"Перемирие установлено. HECU должны немедленно эвакуироваться из гейта Сектора H.",
		"Объединиться с персоналом и вторженцами, после чего немедленно эвакуироваться из гейта Сектора H.",
	)
	spawn_conflict_ghost_roles(
		/obj/effect/mob_spawn/human/black_mesa/hecu/blackops/assault,
		/obj/effect/landmark/awaymission/blackmesa/blackops_spawn,
		4,
		"Black Ops: доступны роли оперативников зачистки",
	)
	set_maximum_difficulty()
	return TRUE

/datum/controller/subsystem/blackmesa_events/proc/issue_hecu_orders(message, objective_text)
	for(var/mob/living/hecu in GLOB.player_list)
		if(!hecu.client || hecu.stat == DEAD || !(FACTION_HECU in hecu.faction))
			continue
		var/turf/HT = get_turf(hecu)
		if(!HT)
			continue
		if(!istype(get_area(hecu), /area/awaymission/ihategordon) && !mesa_turf_in_mission(HT))
			continue
		to_chat(hecu, span_warning(message))
		add_scenario_objective(hecu, objective_text)

/datum/controller/subsystem/blackmesa_events/proc/add_scenario_objective(mob/living/target, objective_text)
	if(!target.mind)
		return
	var/datum/antagonist/ghost_role/ghost_role = target.mind.has_antag_datum(/datum/antagonist/ghost_role)
	if(!ghost_role)
		return
	for(var/datum/objective/custom/existing_objective in ghost_role.objectives)
		if(existing_objective.explanation_text == objective_text)
			return
	var/datum/objective/custom/objective = new(objective_text)
	objective.owner = target.mind
	ghost_role.objectives += objective
	target.mind.announce_objectives()

/datum/controller/subsystem/blackmesa_events/proc/spawn_conflict_ghost_roles(spawner_type, landmark_type, amount, notify_header)
	var/list/spawn_landmarks = list()
	for(var/obj/effect/landmark/awaymission/blackmesa/landmark in GLOB.landmarks_list)
		if(!istype(landmark, landmark_type))
			continue
		if(istype(get_area(landmark), /area/awaymission/ihategordon))
			spawn_landmarks += landmark

	if(!length(spawn_landmarks))
		stack_trace("No valid Black Mesa landmarks for ghost role [spawner_type] at landmark [landmark_type].")
		return 0

	var/spawned_count = 0
	for(var/i in 1 to amount)
		var/obj/effect/landmark/awaymission/blackmesa/spawn_landmark = spawn_landmarks[((i - 1) % length(spawn_landmarks)) + 1]
		var/turf/spawn_turf = get_turf(spawn_landmark)
		if(!spawn_turf)
			stack_trace("Black Mesa ghost role landmark [spawn_landmark] has no turf.")
			continue
		var/obj/effect/mob_spawn/human/black_mesa/spawner = new spawner_type(spawn_turf)
		if(!spawner)
			continue
		spawned_count++
		notify_ghosts(
			"[spawner.name] is available in [get_area_name(spawn_turf)].",
			source = spawner,
			action = NOTIFY_ATTACK,
			header = notify_header,
			ignore_dnr_observers = TRUE,
		)
	if(spawned_count < amount)
		stack_trace("Only [spawned_count] of [amount] requested Black Mesa ghost role spawners could be placed for [spawner_type].")
	return spawned_count

/datum/controller/subsystem/blackmesa_events/proc/collect_hecu_role_landmarks()
	for(var/obj/effect/landmark/awaymission/blackmesa/hecu_role_spawn/L in GLOB.landmarks_list)
		if(istype(get_area(L), /area/awaymission/ihategordon))
			hecu_role_landmarks += L

/datum/controller/subsystem/blackmesa_events/proc/deploy_hecu_role_landmarks()
	if(hecu_role_landmarks.len)
		return
	var/list/camp_turfs = list()
	for(var/area_type in list(
		/area/awaymission/ihategordon/outsideofmesa/hecu_camp,
		/area/awaymission/ihategordon/hecu_camp_hall,
		/area/awaymission/ihategordon/hecu_camp_medbay,
		/area/awaymission/ihategordon/hecu_camp_bus_stop,
	))
		for(var/turf/T in get_area_turfs(area_type))
			if(T && !T.density && !T.is_blocked_turf())
				camp_turfs += T
	if(!camp_turfs.len)
		return
	for(var/landmark_type in hecu_role_landmark_types)
		var/turf/T = pick(camp_turfs)
		if(!T)
			continue
		camp_turfs -= T
		var/obj/effect/landmark/awaymission/blackmesa/hecu_role_spawn/L = new landmark_type(T)
		if(L)
			hecu_role_landmarks += L

/datum/controller/subsystem/blackmesa_events/proc/activate_hecu_roles()
	if(hecu_roles_activated)
		return
	if(!hecu_role_landmarks.len)
		collect_hecu_role_landmarks()
	deploy_hecu_role_landmarks()
	if(!hecu_role_landmarks.len)
		return
	var/spawned_count = 0
	// Метку удаляем ТОЛЬКО после успешной постановки её спавнера: занятый
	// или невалидный турф не должен сжигать роль навсегда. Нереализованные
	// метки остаются в списке, и следующий вход в зону анонса повторит
	// попытку только для них (deploy не дублирует - список не пуст).
	for(var/obj/effect/landmark/awaymission/blackmesa/hecu_role_spawn/L in hecu_role_landmarks.Copy())
		if(QDELETED(L))
			hecu_role_landmarks -= L
			continue
		var/turf/T = get_turf(L)
		var/obj/effect/mob_spawn/human/black_mesa/spawner = null
		if(T && !T.density && !T.is_blocked_turf() && L.spawner_type)
			spawner = new L.spawner_type(T)
		if(!spawner)
			continue
		if(get_turf(spawner) != T)
			// Объект без лока - фантом, убираем и пробуем позже.
			qdel(spawner)
			continue
		spawned_count++
		notify_ghosts(
			"Доступна гост-роль HECU: [spawner.name]. Нажмите на уведомление, чтобы перейти к спавнеру и выбрать эту роль.",
			source = spawner,
			action = NOTIFY_ATTACK,
			header = "Доступны гост-роли HECU",
			ignore_dnr_observers = TRUE,
		)
		qdel(L)
		hecu_role_landmarks -= L
	// Полный успех - больше не дёргаем. Остаток ждёт следующего Enter.
	if(!hecu_role_landmarks.len)
		hecu_roles_activated = TRUE
	if(spawned_count)
		mesa_announce(
			"Внимание! У лагеря HECU зафиксирована активность. Похоже, в Сектор H прибыло подкрепление. Рекомендуется проявлять осторожность.",
			"HECU: ПРИБЫТИЕ ПОДКРЕПЛЕНИЯ",
			'modular_bluemoon/sound/ambience/mesa/BMAS1.ogg',
		)

// Reminds players who take a Black Mesa ghost role AFTER the HECU conflict
// was declared about their current objectives. Does nothing pre-conflict.
/datum/controller/subsystem/blackmesa_events/proc/mesa_ghost_role_reminder(mob/user)
	if(!istype(user, /mob/living) || !user.client || !hecu_conflict_mode)
		return
	var/mob/living/L = user
	var/text
	if(hecu_conflict_mode == "truce")
		if(L.faction && (FACTION_HECU in L.faction))
			text = "Напоминание: действует перемирие HECU. Атаковать игроков и персонал Сектора H строго запрещено правилами. Ваша цель - соблюдать приказ командования и эвакуироваться из гейта."
		else
			text = "Напоминание: HECU объявило перемирие. Конфликт с HECU и его персоналом невозможен - оставайтесь в гейте и соблюдайте указания командования."
	else
		if(L.faction && ((FACTION_HECU in L.faction) || (FACTION_BLACKOPS in L.faction)))
			text = "Напоминание: HECU объявило войну. Ваша цель - уничтожить экспедиторов и учёных Чёрной Мезы, находившихся в Секторе H."
		else
			text = "Напоминание: HECU объявило войну Сектору H. Вы находитесь в зоне боевых действий - действуйте осторожно."
	to_chat(L, span_warning(text))

// Records the moment a player-controlled mob dies, regardless of the role it
// died in. Used by the HECU/Black Ops sleeper respawn cooldown.
/datum/controller/subsystem/blackmesa_events/proc/on_player_death(datum/source, mob/M, gibbed)
	SIGNAL_HANDLER
	if(!M || QDELETED(M) || !M.ckey || !M.mind || M.training_origin || M.voluntary_ghosted)
		return
	recent_player_deaths[M.ckey] = world.time

// Ticks remaining before the player may take a HECU/Black Ops sleeper ghost role.
// 0 means no cooldown is active.
/datum/controller/subsystem/blackmesa_events/proc/mesa_hecu_death_cooldown(ckey)
	if(!ckey)
		return 0
	var/death_time = recent_player_deaths[ckey]
	if(!death_time)
		return 0
	return max(0, (death_time + HECU_SLEEPER_DEATH_COOLDOWN) - world.time)

/datum/controller/subsystem/blackmesa_events/proc/set_maximum_difficulty()
	if(!GLOB.zombie_director)
		initialize_zombie_director()
	var/datum/ai_director/zombie_mission/director = GLOB.zombie_director
	if(!director)
		stack_trace("Could not raise Black Mesa difficulty: zombie director is unavailable.")
		return
	director.difficulty_level = 8
	director.zombie_hp_multiplier = 3.0
	mesa_announce(
		"Отряд ХЕКУ объявляет перемирие и ОТКАЗЫВАЕТСЯ следовать приказу по уничтожению свидетелей. Уровень опасности Сектора H повышен до максимального. Ожидается резкое усиление враждебной активности.",
		"МАКСИМАЛЬНЫЙ УРОВЕНЬ ОПАСНОСТИ",
		'modular_bluemoon/sound/ambience/mesa/BMAS3.ogg',
	)

/datum/controller/subsystem/blackmesa_events/proc/initialize_zombie_director()
	if(!GLOB.zombie_director)
		GLOB.zombie_director = new /datum/ai_director/zombie_mission()

// =============================================================================
// CONFLICT ZONE MARKERS
// Одноразовые невидимые метки, расставленные на карте вручную в DreamMaker
// (авто-расстановка убрана по запросу). При пересечении игроком после
// объявления войны/перемирия весь Сектор H получает крупное цветное
// сообщение и звук warsound.ogg. Метки удаляются при первом срабатывании.
// Тип - /obj/effect/awaymission/blackmesa/conflict_zone_marker
// (см. mesa_trigger_zones.dm; landmark-атомы не получают Crossed()).
// =============================================================================

// Крупное цветное предупреждение для всех игроков в Секторе H при пересечении
// метки границы conflict-зоны. Зелёным - при перемирии, красным - при войне.
/datum/controller/subsystem/blackmesa_events/proc/mesa_conflict_zone_warning(mode)
	var/text
	var/class
	if(mode == "war")
		text = "Они ждут вас. И они хотят вас убить. Открывайте огонь на поражение и уничтожайте капсулы, что-бы подкрепление не прибыло"
		class = "boldannounce"
	else
		text = "Вы чувствуете себя в безопасности. кажется, дальше по пути вас атаковать не будут"
		class = "greenannounce"
	var/announcement = "<h2><span class='[class] big'><b>[html_encode(text)]</b></span></h2>"
	var/list/listeners = list()
	for(var/mob/M in GLOB.player_list)
		if(!M || isnewplayer(M))
			continue
		if(!mesa_actor_in_zone(M))
			continue
		to_chat(M, announcement)
		if(M.client)
			listeners += M.client
	send_announcement_sound('modular_bluemoon/sound/ambience/mesa/war/warsound.ogg', "announcements", listeners)
	log_world("mesa_conflict_zone_warning: mode=[mode] - notified [listeners.len] players")

// =============================================================================
// HECU RETREAT
// Вызывается одноразовым маркером hecu_retreat_marker (mesa_trigger_zones.dm).
// Удаляет все спавнеры гост-ролей фракции HECU и гасит ещё не активированные
// hecu_role_spawn-лендмарки, чтобы activate_hecu_roles не выставил их повторно.
// Дезертир (/hecu/lost, faction = null) и Black Ops (FACTION_BLACKOPS)
// под фильтр не попадают и остаются доступными.
// =============================================================================

/datum/controller/subsystem/blackmesa_events/proc/mesa_hecu_retreat()
	var/removed = 0
	var/list/all_spawners = GLOB.mesa_hecu_role_spawners
	if(all_spawners)
		for(var/obj/effect/mob_spawn/human/black_mesa/hecu/spawner in all_spawners.Copy())
			if(QDELETED(spawner))
				all_spawners -= spawner
				continue
			if(!(spawner.faction && (FACTION_HECU in spawner.faction)))
				continue
			qdel(spawner)
			removed++
	// Гасим role-лендмарки: и уже собранные в hecu_role_landmarks, и
	// лежащие на карте, но ещё не собранные collect_hecu_role_landmarks
	// (он отработает только при следующем activate_hecu_roles).
	for(var/obj/effect/landmark/awaymission/blackmesa/hecu_role_spawn/L in GLOB.landmarks_list.Copy())
		if(!QDELETED(L))
			qdel(L)
	for(var/obj/effect/landmark/awaymission/blackmesa/hecu_role_spawn/L in hecu_role_landmarks.Copy())
		if(QDELETED(L))
			hecu_role_landmarks -= L
	// Блокируем повторную активацию: activate_hecu_roles() ранним выходом
	// не даст deploy_hecu_role_landmarks() выставить лендмарки заново.
	hecu_roles_activated = TRUE
	hecu_roles_purged = TRUE
	mesa_announce(
		"Связь с отрядом HECU была потеряна. приказ об отступлении всё ещё в силе",
		"ГЛАВНОЕ КОМАНДОВАНИЕ ОБЪЯВЛЯЕТ",
		'modular_bluemoon/sound/ambience/mesa/BMAS1.ogg',
	)
	log_world("mesa_hecu_retreat: removed [removed] HECU ghost role spawners")
