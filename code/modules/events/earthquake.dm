// Ported from NovaSector's Chasmic Earthquake:
// https://github.com/NovaSector/NovaSector/blob/790477091686633e0f805696bc7036e9e22c83a7/code/modules/events/earthquake.dm
// The fault receives local ex_act damage; this fork has no SSexplosions turf queues.
/datum/round_event_control/earthquake
	name = "Chasmic Earthquake"
	description = "Землетрясение разрушает участок станции, образуя разлом в земле."
	typepath = /datum/round_event/earthquake
	category = EVENT_CATEGORY_ENGINEERING
	severity = DIRECTOR_SEVERITY_MAJOR
	min_players = 20
	max_occurrences = 3
	earliest_start = 35 MINUTES
	weight = 7
	family = "earthquakes"
	admin_setup = list(/datum/event_admin_setup/set_location/earthquake)

/datum/round_event_control/earthquake/can_fire(datum/director_signals/signals)
	return ..() && SSmapping.config?.planetary && length(earthquake_event_spawns())

/// Event landmarks on away missions must not become planetary station epicenters.
/proc/earthquake_event_spawns()
	var/list/spawns = list()
	for(var/obj/effect/landmark/event_spawn/spawn_point as anything in GLOB.generic_event_spawns)
		var/turf/spawn_turf = get_turf(spawn_point)
		if(spawn_turf && is_station_level(spawn_turf.z))
			spawns |= spawn_turf
	return spawns

/datum/round_event/earthquake
	start_when = 1
	announce_when = 3
	end_when = 25
	announce_chance = 25
	/// Center of the fault, resolved at start() after admin options have been applied.
	var/turf/epicenter
	var/turf/special_spot
	var/list/turfs_to_shred = list()
	var/list/underbelly = list()
	var/list/edges = list()

/datum/round_event/earthquake/start()
	if(!SSmapping.config?.planetary)
		abort_quake("карта не является планетарной")
		return

	if(special_spot)
		epicenter = special_spot
	else
		var/list/spawns = earthquake_event_spawns()
		if(!length(spawns))
			abort_quake("нет станционных точек появления событий")
			return
		epicenter = pick(spawns)
		epicenter = locate(clamp(epicenter.x + rand(-10, 10), 1, world.maxx), clamp(epicenter.y + rand(-10, 10), 1, world.maxy), epicenter.z)

	if(!epicenter || !is_station_level(epicenter.z))
		abort_quake("эпицентр находится вне станции")
		return

	prepare_fault()
	if(!length(turfs_to_shred))
		abort_quake("в эпицентре нет разрушаемого грунта")
		return

	message_admins("Землетрясение произойдёт в [get_area_name(epicenter)][ADMIN_JMP(epicenter)].")
	notify_ghosts("Обнаружен эпицентр землетрясения: [get_area_name(epicenter)]!", source = epicenter, header = "Землетрясение!")

/datum/round_event/earthquake/proc/abort_quake(reason)
	message_admins("Землетрясение отменено: [reason].")
	epicenter = null
	end_when = activeFor
	announce_chance = 0

/datum/round_event/earthquake/proc/midpoint(turf/first, turf/second)
	return locate(round((first.x + second.x) / 2), round((first.y + second.y) / 2), first.z)

/// Approximate the fault by a chain of midpoints, keeping a two-tile radius.
/datum/round_event/earthquake/proc/prepare_fault()
	turfs_to_shred.Cut()
	underbelly.Cut()
	edges.Cut()
	var/turf/high = locate(min(epicenter.x + rand(4, 10), world.maxx), min(epicenter.y + rand(4, 8), world.maxy), epicenter.z)
	var/turf/low = locate(max(epicenter.x - rand(4, 10), 1), max(epicenter.y - rand(4, 8), 1), epicenter.z)
	var/turf/high_midpoint = midpoint(high, epicenter)
	var/turf/low_midpoint = midpoint(low, epicenter)
	var/list/comparison_points = list(high, low, epicenter, high_midpoint, low_midpoint,
		midpoint(high, high_midpoint), midpoint(low, low_midpoint), midpoint(high_midpoint, epicenter), midpoint(low_midpoint, epicenter))

	for(var/turf/candidate in block(low, high))
		if(isspaceturf(candidate) || isopenspaceturf(candidate) || istype(candidate, /turf/closed/indestructible))
			continue
		var/nearest_distance = INFINITY
		for(var/turf/comparison_point as anything in comparison_points)
			nearest_distance = min(nearest_distance, get_dist(candidate, comparison_point))
		if(nearest_distance > 2)
			if(nearest_distance == 3)
				edges += candidate
			continue
		turfs_to_shred += candidate
		var/turf/below = GET_TURF_BELOW(candidate)
		if(below)
			underbelly |= below

/datum/round_event/earthquake/announce(fake)
	priority_announce("Системы планетарного мониторинга прогнозируют разрушительное землетрясение в ближайшее время.", "Сейсмический отчёт")

/datum/round_event/earthquake/tick()
	if(!epicenter)
		return
	if(ISMULTIPLE(activeFor, 5))
		for(var/turf/quake_turf as anything in turfs_to_shred)
			quake_turf.Shake(pixelshiftx = 1, pixelshifty = 1, duration = 1 SECONDS)
		if(ISMULTIPLE(activeFor, 10))
			for(var/mob/witness as anything in GLOB.player_list)
				if(!is_station_level(witness.z))
					continue
				shake_camera(witness, 1 SECONDS, 1)
				witness.playsound_local(witness, 'sound/effects/explosionfar.ogg', 75)
			for(var/turf/quake_turf as anything in underbelly)
				quake_turf.Shake(pixelshiftx = 1, pixelshifty = 1, duration = 1 SECONDS)

	if(activeFor == end_when - 2)
		for(var/turf/quake_turf as anything in turfs_to_shred)
			quake_turf.Shake(pixelshiftx = 3, pixelshifty = 3, duration = 1 SECONDS)
			for(var/mob/living/victim in quake_turf)
				victim.Knockdown(7 SECONDS)
				victim.Paralyze(5 SECONDS)
				to_chat(victim, span_warning("Земля под вами яростно трясётся, сбивая вас с ног!"))
		for(var/turf/quake_turf as anything in underbelly)
			quake_turf.Shake(pixelshiftx = 3, pixelshifty = 3, duration = 1 SECONDS)
			for(var/mob/living/carbon/victim in quake_turf)
				to_chat(victim, span_warning("Сверху доносится угрожающий грохот!"))

	if(activeFor == end_when - 1)
		for(var/turf/fault_turf as anything in turfs_to_shred)
			if(prob(90))
				damage_turf(fault_turf, EXPLODE_LIGHT)
		for(var/turf/below as anything in underbelly)
			if(ismineralturf(below))
				var/turf/closed/mineral/rock = below
				rock.gets_drilled()
		for(var/turf/edge as anything in edges)
			edge.Shake(pixelshiftx = 3, pixelshifty = 3, duration = 1 SECONDS)
		playsound(epicenter, 'sound/effects/creak1.ogg', 125, TRUE)

/// Apply explosion reactions only to the selected tile and its contents, without a blast wave.
/// Clear the previous blast ID temporarily so survivors of an earlier explosion are hit too.
/datum/round_event/earthquake/proc/damage_turf(turf/target, severity)
	var/previous_explosion_id = target.explosion_id
	target.explosion_id = 0
	target.ex_act(severity)
	target.explosion_id = previous_explosion_id

/datum/round_event/earthquake/end()
	if(!epicenter)
		return
	playsound(epicenter, 'sound/effects/explosionfar.ogg', 125, TRUE)
	for(var/mob/witness as anything in GLOB.player_list)
		if(!is_station_level(witness.z))
			continue
		shake_camera(witness, 2 SECONDS, 4)
		witness.playsound_local(witness, 'sound/effects/explosionfar.ogg', 75)

	for(var/turf/fault_turf as anything in turfs_to_shred)
		damage_turf(fault_turf, prob(10) ? EXPLODE_HEAVY : EXPLODE_DEVASTATE)
		// Natural ground ignores ex_act damage; expose its mapped chasm/lava baseturf.
		if(istype(fault_turf, /turf/open/floor/plating/asteroid) && prob(95))
			fault_turf.ScrapeAway(flags = CHANGETURF_INHERIT_AIR)
	for(var/turf/edge as anything in edges)
		damage_turf(edge, prob(25) ? EXPLODE_HEAVY : EXPLODE_LIGHT)

/datum/event_admin_setup/set_location/earthquake
	input_text = "Разместить эпицентр землетрясения на вашей текущей позиции?"

/datum/event_admin_setup/set_location/earthquake/apply_to_event(datum/round_event/earthquake/event)
	event.special_spot = chosen_turf
	var/log_message = "[key_name_admin(usr)] triggered an earthquake at [event.special_spot ? AREACOORD(event.special_spot) : "a random location"]."
	message_admins(log_message)
	log_admin(log_message)
