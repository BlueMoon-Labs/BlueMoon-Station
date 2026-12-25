#define DOOR_RUNTIME_DURATION (90 SECONDS)
#define SAMOSBOR_START_DELAY (30 SECONDS)

/proc/is_samosbor_excluded_area(area/location)
	var/static/list/excluded_areas = typecacheof(list(
		/area/commons/dorms,
		/area/commons/toilet,
		/area/security/prison,
		/area/maintenance,
	))
	return location && excluded_areas[location.type]

/datum/round_event_control/door_runtime
	name = "Door Runtime"
	typepath = /datum/round_event/door_runtime
	max_occurrences = 1
	min_players = 10
	weight = 50
	category = EVENT_CATEGORY_AI
	severity = DIRECTOR_SEVERITY_MINOR
	family = "door_malf" // общая пауза с Grey Tide
	disruption = DIRECTOR_DISRUPTION_DISRUPTIVE // полуторминутный локдаун всей станции
	description = "Блокировка шлюзов. При Самосборе из вентиляции выходит фиолетовый газ и появляются враждебные существа. Шанс Самосбора при случайном запуске — 10%. Режим можно выбрать вручную."
	admin_setup = list(/datum/event_admin_setup/door_runtime_secret_mode)

/datum/round_event/door_runtime
	// Событие остаётся у директора до завершения отложенных выбросов и перезагрузки.
	end_when = 100
	var/force_secret_mode = FALSE
	var/secret_mode = FALSE
	/// Абсолютные сроки не зависят от числа тиков директора.
	var/samosbor_ends_at = 0
	var/samosbor_starts_at = 0
	var/next_samosbor_emission = 0
	var/emitting_samosbor = FALSE
	var/rebooted = FALSE
	var/list/samosbor_vents
	var/samosbor_mobs_remaining = 0
	var/list/samosbor_mob_types = list(
		/mob/living/simple_animal/hostile/netherworld,
		/mob/living/simple_animal/hostile/netherworld/blankbody,
		/mob/living/simple_animal/hostile/bread,
		/mob/living/simple_animal/hostile/killertomato,
	)
	var/list/samosbor_spawn_bag = list()
	var/samosbor_strain_id

/datum/round_event/door_runtime/announce()
	if(secret_mode)
		priority_announce("Через [SAMOSBOR_START_DELAY / (1 SECONDS)] секунд шлюзы закроются и из вентиляции хлынет фиолетовый газ. Самосбор не затронет общежития, туалеты, тюремное крыло и технические тоннели. Укройтесь в этих зонах и защитите органы дыхания. Это не учения.", "САМОСБОР САМОСБОР САМОСБОР САМОСБОР САМОСБОР САМОСБОР САМОСБОР САМОСБОР САМОСБОР САМОСБОР САМОСБОР САМОСБОР")
		for(var/mob/listener as anything in GLOB.player_list)
			if((listener.client?.prefs?.toggles & SOUND_MIDI) && is_station_level(listener.z))
				listener.playsound_local(listener, 'modular_bluemoon/sound/effects/samosbor.ogg', 25, FALSE, channel = CHANNEL_EVENT_MUSIC, pressure_affected = FALSE)
	else
		priority_announce("Вредоносное программное обеспечение обнаружено в системе контроля шлюзов. Задействованы протоколы изоляции. Пожалуйста, сохраняйте спокойствие.", "ВНИМАНИЕ: УЯЗВИМОСТЬ СЕТИ.")

/datum/round_event/door_runtime/start()
	secret_mode = force_secret_mode || (triggered_randomly && prob(10) && GLOB.round_type != ROUNDTYPE_EXTENDED)
	end_when = CEILING(DOOR_RUNTIME_DURATION / SSdirector.wait, 1) + 1
	addtimer(CALLBACK(src, PROC_REF(reboot)), DOOR_RUNTIME_DURATION)
	if(secret_mode)
		// Песня начинается в этот же тик. При тихом запуске администратором announce() пропускается.
		samosbor_ends_at = world.time + DOOR_RUNTIME_DURATION
		samosbor_starts_at = world.time + SAMOSBOR_START_DELAY
		addtimer(CALLBACK(src, PROC_REF(start_samosbor)), SAMOSBOR_START_DELAY)
		return
	start_lockdown(DOOR_RUNTIME_DURATION)

/datum/round_event/door_runtime/proc/start_lockdown(duration)
	// Станционных шлюзов тысячи: локдаун всех одним тиком - это секундный фриз,
	// а по персональному таймеру на дверь - залп из тысяч колбеков при разблокировке.
	// Поэтому обе волны идут одним списком через чанкованные глобальные проки,
	// не привязанные к времени жизни события.
	var/list/station_doors = list()
	for(var/obj/machinery/door/door in GLOB.airlocks)
		if(!is_station_level(door.z) || door.machine_stat)
			continue
		if(secret_mode && is_samosbor_excluded_area(get_area(door)))
			continue
		if(istype(door, /obj/machinery/door/airlock))
			var/obj/machinery/door/airlock/airlock = door
			if(!airlock.canAIControl())
				continue
		station_doors += door
	door_runtime_set_lockdown(station_doors, TRUE)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(door_runtime_set_lockdown), station_doors, FALSE), duration)
	var/obj/machinery/computer/communications/C = locate() in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/communications)
	if(C)
		C.post_status("alert", "lockdown")

/datum/round_event/door_runtime/tick()
	// Страховка от задержавшегося таймера: директор также ведёт начало и волны выбросов.
	if(!secret_mode || rebooted || !samosbor_starts_at || world.time < samosbor_starts_at)
		return
	if(isnull(samosbor_vents))
		start_samosbor()
	else if(world.time >= next_samosbor_emission)
		emit_samosbor()

/datum/round_event/door_runtime/end()
	reboot()

/datum/round_event/door_runtime/proc/start_samosbor()
	if(!secret_mode || !samosbor_starts_at || world.time < samosbor_starts_at || world.time >= samosbor_ends_at || !isnull(samosbor_vents))
		return
	// По два существа на живого активного игрока со станционной должностью за всё событие.
	for(var/mob/crew_member as anything in GLOB.player_list)
		if(crew_member.client && !crew_member.client.is_afk() && is_effective_crew_mob(crew_member))
			samosbor_mobs_remaining += 1
	samosbor_vents = get_samosbor_vents()
	start_lockdown(samosbor_ends_at - world.time)
	if(!length(samosbor_vents))
		message_admins("Самосбор: на станционных уровнях не найдено вентиляций или скрабберов для выброса тумана.")
		log_game("Samosbor: no station vents found for smoke emission.")
	emit_samosbor()

/datum/round_event/door_runtime/proc/get_samosbor_vents()
	var/list/vents = list()
	for(var/vent_type in list(
		/obj/machinery/atmospherics/components/unary/vent_pump,
		/obj/machinery/atmospherics/components/unary/vent_scrubber,
		/obj/machinery/atmospherics/components/binary/dp_vent_pump,
	))
		for(var/obj/machinery/atmospherics/vent as anything in SSmachines.get_machines_by_type_and_subtypes(vent_type))
			// Самосбор аномален: питание, трубы и сварка не препятствуют выбросам.
			if(!QDELETED(vent) && is_station_level(vent.z) && !is_samosbor_excluded_area(get_area(vent)))
				vents += vent
	return vents

/datum/round_event/door_runtime/proc/emit_samosbor()
	set waitfor = FALSE
	if(emitting_samosbor || world.time < next_samosbor_emission || world.time >= samosbor_ends_at)
		return
	emitting_samosbor = TRUE
	next_samosbor_emission = world.time + 15 SECONDS
	for(var/obj/machinery/atmospherics/vent as anything in samosbor_vents)
		if(world.time >= samosbor_ends_at)
			break
		if(QDELETED(vent) || !is_station_level(vent.z))
			continue
		emit_vent_smoke(vent)
		CHECK_TICK
	emitting_samosbor = FALSE
	if(world.time >= samosbor_ends_at)
		return
	// Сначала видимое облако, спустя три секунды из него выходят существа.
	addtimer(CALLBACK(src, PROC_REF(spawn_samosbor_mobs)), 3 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(emit_samosbor)), 15 SECONDS)

/// Самостоятельная процедура выброса, чтобы проверять её на настоящих вентилях без локдауна станции.
/datum/round_event/door_runtime/proc/emit_vent_smoke(obj/machinery/atmospherics/vent)
	var/turf/open/source = get_turf(vent)
	if(!istype(source) || is_samosbor_excluded_area(source.loc))
		return
	if(!samosbor_strain_id)
		samosbor_strain_id = create_samosbor_strain_id()
	var/datum/reagents/chemicals = new(100)
	chemicals.my_atom = vent
	chemicals.add_reagent(/datum/reagent/samosbor, 100, list("samosbor_strain_id" = samosbor_strain_id))
	var/datum/effect_system/smoke_spread/chem/samosbor/smoke = new
	// Как у Aphrodisiac Flood: небольшой бюджет распространения и без спама админам.
	smoke.set_up(chemicals, 5, source, TRUE)
	smoke.start()
	qdel(chemicals)

/datum/round_event/door_runtime/proc/spawn_samosbor_mobs()
	if(world.time >= samosbor_ends_at || samosbor_mobs_remaining <= 0)
		return
	var/list/candidates = list()
	var/list/seen_turfs = list()
	for(var/obj/effect/particle_effect/smoke/chem/samosbor/smoke as anything in GLOB.samosbor_smoke)
		if(QDELETED(smoke) || smoke.lifetime < 1 || !is_station_level(smoke.z))
			continue
		var/turf/open/gas_turf = get_turf(smoke)
		if(!istype(gas_turf) || seen_turfs[gas_turf] || is_samosbor_excluded_area(gas_turf.loc) || gas_turf.is_blocked_turf())
			continue
		seen_turfs[gas_turf] = TRUE
		candidates += gas_turf
		CHECK_TICK
	var/mobs_to_spawn = min(samosbor_mobs_remaining, length(candidates))
	for(var/i in 1 to mobs_to_spawn)
		if(world.time >= samosbor_ends_at || samosbor_mobs_remaining <= 0)
			return
		var/turf/open/spawn_turf = pick_n_take(candidates)
		var/obj/effect/particle_effect/smoke/chem/samosbor/smoke = locate() in spawn_turf
		if(!smoke || smoke.lifetime < 1 || is_samosbor_excluded_area(spawn_turf.loc) || spawn_turf.is_blocked_turf())
			continue
		if(!length(samosbor_spawn_bag))
			samosbor_spawn_bag = samosbor_mob_types.Copy()
		var/mob_type = pick_n_take(samosbor_spawn_bag)
		var/mob/living/simple_animal/hostile/creature = new mob_type(spawn_turf)
		creature.faction = list("samosbor")
		creature.visible_message(span_danger("Из фиолетового тумана проступает [creature]!"))
		samosbor_mobs_remaining--
		CHECK_TICK

/// Волна (раз)блокировки шлюзов события Door Runtime. Каждой двери свой INVOKE_ASYNC,
/// потому что close()/open() спят; CHECK_TICK между запусками размазывает волну по тикам.
/proc/door_runtime_set_lockdown(list/doors, lock)
	set waitfor = FALSE
	for(var/obj/machinery/door/door as anything in doors)
		if(QDELETED(door))
			continue
		if(lock)
			INVOKE_ASYNC(door, TYPE_PROC_REF(/obj/machinery/door, hostile_lockdown))
		else
			// Снимаем без проверки питания: дверь, обесточенная за эти 90с, иначе остаётся под болтами и током до конца раунда.
			INVOKE_ASYNC(door, TYPE_PROC_REF(/obj/machinery/door, disable_lockdown), FALSE)
		CHECK_TICK

/datum/round_event/door_runtime/proc/reboot()
	if(rebooted)
		return
	rebooted = TRUE
	samosbor_ends_at = 0
	samosbor_starts_at = 0
	samosbor_vents = null
	priority_announce("Автоматическая перезагрузка системы завершена. Хорошего вам дня.","ПЕРЕЗАГРУЗКА СЕТИ:")

/datum/event_admin_setup/door_runtime_secret_mode
	var/chose_secret = FALSE

/datum/event_admin_setup/door_runtime_secret_mode/prompt_admins()
	var/choice = tgui_alert(usr, "Включить «самосбор»?", "Door Runtime", list("Самосбор", "Обычный", "Отмена"))
	if(choice == "Отмена" || isnull(choice))
		return ADMIN_CANCEL_EVENT
	chose_secret = (choice == "Самосбор")

/datum/event_admin_setup/door_runtime_secret_mode/apply_to_event(datum/round_event/door_runtime/event)
	event.force_secret_mode = chose_secret

#undef SAMOSBOR_START_DELAY
#undef DOOR_RUNTIME_DURATION
