#define TRAIT_SOURCE "aurora_caelus"

/datum/round_event_control/aurora_caelus
	name = "Aurora Caelus"
	typepath = /datum/round_event/aurora_caelus
	max_occurrences = 1
	// Редкое зрелище, как и кометный пояс: на весе 10 большие шоу приедаются
	// (жалоба прода на кометы), держим оба на 3.
	weight = 3
	earliest_start = 10 MINUTES
	category = EVENT_CATEGORY_FRIENDLY
	description = "A colourful display can be seen through select windows. And the kitchen."

/datum/round_event_control/aurora_caelus/can_fire(datum/director_signals/signals)
	if(!CONFIG_GET(flag/starlight))
		return FALSE
	return ..()

/datum/round_event/aurora_caelus
	announce_when = 1
	start_when = 9
	end_when = 90
	var/list/aurora_colors = list("#A2FF80", "#A2FF8B", "#A2FF96", "#A2FFA5", "#A2FFB6", "#A2FFC7", "#A2FFDE", "#A2FFEE")
	var/aurora_progress = 0 //this cycles from 1 to 8, slowly changing colors from gentle green to gentle blue
	var/list/ion_overlays = list()
	var/datum/station_event_pacifism/pacifism
	/// Космо-турфы starlight-зон, собранные один раз в start(): перескан GLOB.sortedAreas
	/// с истайп-фильтром contents на КАЖДЫЙ перекрас стоил сотен мс атомарно в фаере директора.
	var/list/turf/open/space/aurora_turfs = list()

/datum/round_event/aurora_caelus/announce()
	priority_announce("[station_name()]: Безвредное облако ионов приближается к вашей станции, истощая свою энергию и стукаясь о корпус. NanoTrasen разрешает всем сотрудникам сделать короткий перерыв, чтобы расслабиться и понаблюдать за этим редким событием. В это время звездный свет будет ярким, но мягким, переходя от тихого зеленого к яркому синему цвету. Любой сотрудник, желающий увидеть эти огни самостоятельно, может отправиться в ближайший к ним район с видом на космос. Надеемся, что вам понравится это сияние.",
	sound = 'sound/misc/notice2.ogg',
	sender_override = "Отдел Метеорологии NanoTrasen")
	for(var/V in GLOB.player_list)
		var/mob/M = V
		if((M.client?.prefs?.toggles & SOUND_MIDI) && is_station_level(M.z))
			M.playsound_local(M, 'sound/ambience/aurora_caelus.ogg', 20, FALSE, channel = CHANNEL_EVENT_MUSIC, pressure_affected = FALSE)

/datum/round_event/aurora_caelus/start()
	pacifism = new(TRAIT_SOURCE)
	SSnightshift.starlight_override = TRUE
	for(var/area in GLOB.sortedAreas)
		var/area/A = area
		if(initial(A.dynamic_lighting) == DYNAMIC_LIGHTING_IFSTARLIGHT)
			for(var/turf/open/space/S in A)
				aurora_turfs += S
				S.set_light(S.light_range * 3, S.light_power * 0.5)
				CHECK_TICK
	for(var/client/C in GLOB.clients)
		if(!C.mob || !is_station_level(C.mob.z))
			continue
		add_ion_overlay(C)

/datum/round_event/aurora_caelus/tick()
	pacifism?.sync_mobs()
	if(activeFor % 5 == 0)
		aurora_progress = (aurora_progress % aurora_colors.len) + 1
		var/aurora_color = aurora_colors[aurora_progress]
		for(var/turf/open/space/S as anything in aurora_turfs)
			// Турф мог смениться на пол стройкой посреди события - перекрашивать его уже не надо
			if(!isspaceturf(S))
				continue
			S.set_light(l_color = aurora_color)
			CHECK_TICK
		for(var/client/C in ion_overlays)
			var/atom/movable/screen/aurora_ion_overlay/overlay = ion_overlays[C]
			if(overlay)
				overlay.update_ion_color(aurora_color)

/datum/round_event/aurora_caelus/end()
	QDEL_NULL(pacifism)
	SSnightshift.starlight_override = FALSE
	SSnightshift.last_starlight_color = null // Force recalc next fire
	fade_all_to_black()
	// Частицы продолжают летать ещё ~минуту после завершения события
	lingering_ion_fadeout()
	priority_announce("Событие, связанное с Космическим Сиянием, заканчивается. Звездный свет постепенно возвращается в нормальное состояние. Возвращайтесь на свое рабочее место и продолжайте работать в обычном режиме. Приятной смены [station_name()] и спасибо, что посмотрели за этим событием с нами.",
	sound = 'sound/misc/notice2.ogg',
	sender_override = "Отдел Метеорологии NanoTrasen")

/datum/round_event/aurora_caelus/kill()
	QDEL_NULL(pacifism)
	return ..()

/datum/round_event/aurora_caelus/Destroy()
	QDEL_NULL(pacifism)
	return ..()

/// Плавное гашение сияния: один асинхронный прок ступенями ведёт ВСЕ турфы разом.
/// Раньше на каждый космо-турф спавнился отдельный прок с циклом sleep(30) -
/// тысячи одновременно спящих проков и шторм set_light в один и тот же момент.
/datum/round_event/aurora_caelus/proc/fade_all_to_black()
	set waitfor = FALSE
	// Страховка от вечного цикла: диапазон утроен в start(), шаг 0.2 гасит его за ~20 ступеней
	var/steps_left = 40
	while(steps_left > 0)
		var/still_fading = FALSE
		for(var/turf/open/space/S as anything in aurora_turfs)
			if(!isspaceturf(S))
				continue
			if(S.light_range > initial(S.light_range))
				S.set_light(max(S.light_range - 0.2, initial(S.light_range)))
				still_fading = TRUE
			CHECK_TICK
		if(!still_fading)
			break
		steps_left--
		sleep(30)
	for(var/turf/open/space/S as anything in aurora_turfs)
		if(!isspaceturf(S))
			continue
		var/reset_color = GLOB.current_starlight_color || initial(S.light_color)
		var/reset_power = GLOB.current_starlight_power || initial(S.light_power)
		S.set_light(initial(S.light_range), reset_power, reset_color)
		CHECK_TICK
	aurora_turfs.Cut()

/datum/round_event/aurora_caelus/proc/add_ion_overlay(client/C)
	if(!C || ion_overlays[C])
		return
	var/atom/movable/screen/aurora_ion_overlay/overlay = new
	ion_overlays[C] = overlay
	C.screen += overlay
	overlay.fade_in(30)
	RegisterSignal(C, COMSIG_PARENT_QDELETING, PROC_REF(on_client_deleted), override = TRUE)

/// Ушедший клиент не держится в ion_overlays: BYOND искал бы его обходом мира.
/datum/round_event/aurora_caelus/proc/on_client_deleted(client/source)
	SIGNAL_HANDLER
	var/overlay = ion_overlays[source]
	ion_overlays -= source
	qdel(overlay)

/datum/round_event/aurora_caelus/proc/lingering_ion_fadeout()
	for(var/client/C in ion_overlays)
		var/atom/movable/screen/aurora_ion_overlay/overlay = ion_overlays[C]
		if(overlay?.particles)
			overlay.particles.spawning = 2
	addtimer(CALLBACK(src, PROC_REF(ion_stop_spawning)), 300)
	addtimer(CALLBACK(src, PROC_REF(ion_final_cleanup)), 600)

/datum/round_event/aurora_caelus/proc/ion_stop_spawning()
	for(var/client/C in ion_overlays)
		var/atom/movable/screen/aurora_ion_overlay/overlay = ion_overlays[C]
		if(overlay?.particles)
			overlay.particles.spawning = 0

/datum/round_event/aurora_caelus/proc/ion_final_cleanup()
	for(var/client/C in ion_overlays)
		var/atom/movable/screen/aurora_ion_overlay/overlay = ion_overlays[C]
		if(overlay)
			overlay.fade_out(50)
			QDEL_IN(overlay, 60)
		C?.screen -= overlay
		UnregisterSignal(C, COMSIG_PARENT_QDELETING)
	ion_overlays.Cut()

/datum/round_event/aurora_caelus/proc/remove_all_ion_overlays()
	for(var/client/C in ion_overlays)
		var/atom/movable/screen/aurora_ion_overlay/overlay = ion_overlays[C]
		if(overlay)
			overlay.fade_out(50)
			C?.screen -= overlay
			QDEL_IN(overlay, 60)
		UnregisterSignal(C, COMSIG_PARENT_QDELETING)
	ion_overlays.Cut()

#undef TRAIT_SOURCE

/datum/station_event_pacifism
	var/trait_source
	var/list/tracked_mobs = list()

/datum/station_event_pacifism/New(source)
	trait_source = source
	sync_mobs()

/datum/station_event_pacifism/proc/sync_mobs()
	for(var/mob/subject as anything in GLOB.mob_list)
		if(QDELETED(subject))
			continue
		if(!tracked_mobs[subject])
			tracked_mobs[subject] = TRUE
			RegisterSignal(subject, COMSIG_MOVABLE_Z_CHANGED, PROC_REF(on_z_changed))
			RegisterSignal(subject, COMSIG_MOVABLE_ENTERED_NULLSPACE, PROC_REF(on_nullspace))
			RegisterSignal(subject, COMSIG_PARENT_QDELETING, PROC_REF(on_mob_deleted))
		var/turf/subject_turf = get_turf(subject)
		update_mob(subject, subject_turf?.z)

/datum/station_event_pacifism/proc/update_mob(mob/subject, destination_z)
	if(destination_z && is_station_level(destination_z))
		ADD_TRAIT(subject, TRAIT_PACIFISM, trait_source)
	else
		REMOVE_TRAIT(subject, TRAIT_PACIFISM, trait_source)

/datum/station_event_pacifism/proc/on_z_changed(mob/source, old_z, new_z)
	SIGNAL_HANDLER
	// Другой обработчик мог уже перенести моба повторно: читаем его фактическое положение.
	var/turf/source_turf = get_turf(source)
	update_mob(source, source_turf?.z)

/datum/station_event_pacifism/proc/on_nullspace(mob/source)
	SIGNAL_HANDLER
	update_mob(source, null)

/datum/station_event_pacifism/proc/on_mob_deleted(mob/source)
	SIGNAL_HANDLER
	tracked_mobs -= source
	REMOVE_TRAIT(source, TRAIT_PACIFISM, trait_source)
	UnregisterSignal(source, list(COMSIG_MOVABLE_Z_CHANGED, COMSIG_MOVABLE_ENTERED_NULLSPACE, COMSIG_PARENT_QDELETING))

/datum/station_event_pacifism/Destroy()
	for(var/mob/subject as anything in tracked_mobs)
		REMOVE_TRAIT(subject, TRAIT_PACIFISM, trait_source)
		UnregisterSignal(subject, list(COMSIG_MOVABLE_Z_CHANGED, COMSIG_MOVABLE_ENTERED_NULLSPACE, COMSIG_PARENT_QDELETING))
	tracked_mobs.Cut()
	return ..()
