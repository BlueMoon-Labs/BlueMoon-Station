// =============================================================================
// BLACK MESA TRIGGER ZONES
// Progressive difficulty system for ihategordon mission
// =============================================================================

// Trigger zone object - when a living player crosses it, difficulty increases
// Changed from landmark to effect because landmarks don't support Crossed()
/obj/effect/awaymission/blackmesa/difficulty_trigger
	name = "Difficulty Trigger Zone"
	icon = 'icons/effects/landmarks_static.dmi'
	icon_state = "x4"
	invisibility = INVISIBILITY_ABSTRACT // Completely invisible to players
	anchored = TRUE
	density = FALSE
	layer = TURF_LAYER // Changed from FLY_LAYER to TURF_LAYER for better collision detection
	var/trigger_id = 1 // 1-8 for progressive difficulty
	var/triggered = FALSE
	// Реестр всех триггеров этого типа: иначе remove_all_* сканировал
	// for(... in world) - полный обход всех атомов сервера на каждый
	// сработавший триггер.
	var/static/list/all_triggers = list()

/obj/effect/awaymission/blackmesa/difficulty_trigger/Initialize(mapload)
	. = ..()
	if(trigger_id < 1 || trigger_id > 8)
		trigger_id = 1
	all_triggers += src

/obj/effect/awaymission/blackmesa/difficulty_trigger/Destroy()
	all_triggers -= src
	. = ..()

/obj/effect/awaymission/blackmesa/difficulty_trigger/Crossed(atom/movable/AM)
	. = ..()
	if(!src)
		return
	if(!istype(get_area(src), /area/awaymission/ihategordon))
		return
	if(triggered)
		return
	if(!AM)
		return
	// Only trigger for living players (not mobs or ghosts)
	if(!isliving(AM))
		return
	var/mob/living/L = AM
	if(!L)
		return
	if(!L.client)
		return
	if(L.stat == DEAD)
		return


	// Check if previous trigger was activated (sequential progression)
	if(!GLOB.zombie_director)
		to_chat(L, "<span class='warning'>ERROR: Zombie director not initialized!</span>")
		return
	var/datum/ai_director/zombie_mission/D = GLOB.zombie_director
	if(!D)
		return


	// Trigger level N can only activate if current difficulty is N-1
	// Exception: trigger 1 can always activate (current difficulty 0)
	if(D.difficulty_level != (trigger_id - 1))
		to_chat(L, "<span class='warning'>Необходимо сначала активировать предыдущую триггер зону!</span>")
		return

	// Trigger the difficulty increase - mark as triggered first
	triggered = TRUE
	increase_difficulty(trigger_id)
	// Delete ALL triggers of this level
	remove_all_triggers_of_level(trigger_id)

/obj/effect/awaymission/blackmesa/difficulty_trigger/proc/increase_difficulty(trigger_level)
	if(!trigger_level)
		return
	if(!GLOB.zombie_director)
		return

	var/datum/ai_director/zombie_mission/D = GLOB.zombie_director
	if(!D)
		return
	if(!SSblackmesa_events)
		return

	// Increase difficulty level in director
	D.difficulty_level = trigger_level

	// Update zombie HP multiplier based on difficulty level
	switch(trigger_level)
		if(3)
			D.zombie_hp_multiplier = 1.5
		if(5)
			D.zombie_hp_multiplier = 2.0
		if(7)
			D.zombie_hp_multiplier = 2.5
		if(8)
			D.zombie_hp_multiplier = 3.0


	// Notify all players in the mission using mesa_announce for consistent styling
	var/announce_text = "Внимание! Зафиксировано повышение уровня опасности до уровня [trigger_level]. Ожидается усиление враждебной активности в секторе."
	var/announce_title = "DANGER LEVEL INCREASED"
	SSblackmesa_events.mesa_announce(announce_text, announce_title, 'sound/misc/alerts/alert.ogg')

/obj/effect/awaymission/blackmesa/difficulty_trigger/proc/remove_all_triggers_of_level(trigger_level)
	if(!trigger_level)
		return
	// Find and delete all triggers with the same trigger_id
	for(var/obj/effect/awaymission/blackmesa/difficulty_trigger/T in all_triggers.Copy())
		if(QDELETED(T))
			all_triggers -= T
			continue
		if(istype(get_area(T), /area/awaymission/ihategordon) && T.trigger_id == trigger_level)
			qdel(T)

// Define 8 trigger zones
/obj/effect/awaymission/blackmesa/difficulty_trigger/trigger1
	name = "Difficulty Trigger 1"
	trigger_id = 1

/obj/effect/awaymission/blackmesa/difficulty_trigger/trigger2
	name = "Difficulty Trigger 2"
	trigger_id = 2

/obj/effect/awaymission/blackmesa/difficulty_trigger/trigger3
	name = "Difficulty Trigger 3"
	trigger_id = 3

/obj/effect/awaymission/blackmesa/difficulty_trigger/trigger4
	name = "Difficulty Trigger 4"
	trigger_id = 4

/obj/effect/awaymission/blackmesa/difficulty_trigger/trigger5
	name = "Difficulty Trigger 5"
	trigger_id = 5

/obj/effect/awaymission/blackmesa/difficulty_trigger/trigger6
	name = "Difficulty Trigger 6"
	trigger_id = 6

/obj/effect/awaymission/blackmesa/difficulty_trigger/trigger7
	name = "Difficulty Trigger 7"
	trigger_id = 7

/obj/effect/awaymission/blackmesa/difficulty_trigger/trigger8
	name = "Difficulty Trigger 8"
	trigger_id = 8

// =============================================================================
// JET FLYBY TRIGGER ZONES
// Progressive flyby system for ihategordon mission
// Single trigger type with trigger_id (like generator buttons)
// =============================================================================

// Trigger zone object - when a living player crosses it, jet flies by (screen shake + sounds)
/obj/effect/awaymission/blackmesa/shake_trigger
	name = "Jet Flyby Trigger Zone"
	icon = 'icons/effects/landmarks_static.dmi'
	icon_state = "x3"
	invisibility = INVISIBILITY_ABSTRACT
	anchored = TRUE
	density = FALSE
	layer = TURF_LAYER
	var/trigger_id = 1 // Set in map editor to match wave number
	var/triggered = FALSE
	var/shake_duration = 2 SECONDS
	var/shake_strength = 3
	var/sound_volume = 75
	var/static/list/all_triggers = list()

/obj/effect/awaymission/blackmesa/shake_trigger/Initialize(mapload)
	. = ..()
	if(trigger_id < 1)
		trigger_id = 1
	all_triggers += src

/obj/effect/awaymission/blackmesa/shake_trigger/Destroy()
	all_triggers -= src
	. = ..()

/obj/effect/awaymission/blackmesa/shake_trigger/Crossed(atom/movable/AM)
	. = ..()
	if(!istype(get_area(src), /area/awaymission/ihategordon))
		return
	if(triggered)
		return
	if(!AM)
		return
	if(!isliving(AM))
		return
	var/mob/living/L = AM
	if(!L.client)
		return
	if(L.stat == DEAD)
		return

	// Check if previous trigger was activated (sequential progression)
	if(!GLOB.zombie_director)
		to_chat(L, "<span class='warning'>ERROR: Zombie director not initialized!</span>")
		return
	var/datum/ai_director/zombie_mission/D = GLOB.zombie_director
	if(!D)
		return

	// Trigger the shake effect - mark as triggered first
	triggered = TRUE
	trigger_shake_wave(trigger_id)
	// Delete ALL triggers with this trigger_id
	remove_all_shake_triggers_of_level(trigger_id)

/obj/effect/awaymission/blackmesa/shake_trigger/proc/trigger_shake_wave(trigger_level)
	if(!trigger_level)
		return

	// Get all living mobs in 5x5 range around the trigger
	var/list/affected_mobs = list()
	for(var/mob/living/L in range(5, src))
		if(L.client && L.stat != DEAD && istype(get_area(L), /area/awaymission/ihategordon))
			affected_mobs += L

	// Apply screen shake to all affected mobs
	for(var/mob/living/L in affected_mobs)
		shake_camera(L, shake_duration, shake_strength)

	// Play random jet sound to all affected mobs
	if(affected_mobs.len > 0)
		var/jet_sounds = list(
			'modular_bluemoon/sound/ambience/mesa/jet/jetfly.ogg',
			'modular_bluemoon/sound/ambience/mesa/jet/jetfly2.ogg',
			'modular_bluemoon/sound/ambience/mesa/jet/jetfly3.ogg',
			'modular_bluemoon/sound/ambience/mesa/jet/jetfly4.ogg',
			'modular_bluemoon/sound/ambience/mesa/jet/jetfly5.ogg',
			'modular_bluemoon/sound/ambience/mesa/jet/jetfly6.ogg'
		)
		var/picked_sound = pick(jet_sounds)
		for(var/mob/living/L in affected_mobs)
			L.playsound_local(get_turf(src), picked_sound, sound_volume, FALSE)

/obj/effect/awaymission/blackmesa/shake_trigger/proc/remove_all_shake_triggers_of_level(trigger_level)
	if(!trigger_level)
		return
	// Find and delete all triggers with the same trigger_id
	for(var/obj/effect/awaymission/blackmesa/shake_trigger/T in all_triggers.Copy())
		if(QDELETED(T))
			all_triggers -= T
			continue
		if(istype(get_area(T), /area/awaymission/ihategordon) && T.trigger_id == trigger_level)
			qdel(T)

// =============================================================================
// CONFLICT ZONE MARKERS
// Одноразовые метки на границе restricted_zone. Когда игрок пересекает метку
// после объявления войны/перемирия HECU, все в Секторе H получают крупное
// цветное сообщение и звук warsound.ogg. Метка удаляется при срабатывании.
// Тип - /obj/effect, а не landmark: landmark-атомы не получают Crossed()
// (см. комментарий у difficulty_trigger выше).
// =============================================================================

// Initialize с qdel по area убран: внешние турфы гейта - /area/space или
// вообще без area, и метка умирала при спавне. Crossed и так проверяет
// зону пересекающего игрока через mesa_actor_in_zone (area + границы миссии).
// Реестр всех меток типа: при срабатывании удаляются ВСЕ экземпляры,
// как remove_all_triggers_of_level у difficulty_trigger.
/obj/effect/awaymission/blackmesa/conflict_zone_marker
	name = "Conflict Zone Marker"
	icon = 'icons/effects/landmarks_static.dmi'
	icon_state = "x4"
	invisibility = INVISIBILITY_ABSTRACT // Completely invisible to players
	anchored = TRUE
	density = FALSE
	layer = TURF_LAYER
	var/triggered = FALSE
	var/static/list/all_markers = list()

/obj/effect/awaymission/blackmesa/conflict_zone_marker/Initialize(mapload)
	. = ..()
	all_markers += src

/obj/effect/awaymission/blackmesa/conflict_zone_marker/Destroy()
	all_markers -= src
	. = ..()

/obj/effect/awaymission/blackmesa/conflict_zone_marker/Crossed(atom/movable/AM)
	. = ..()
	if(triggered || QDELETED(src))
		return
	if(!AM || !isliving(AM))
		return
	var/mob/living/L = AM
	if(!L.client || L.stat == DEAD || isnewplayer(L))
		return
	if(!SSblackmesa_events)
		return
	var/mode = SSblackmesa_events.hecu_conflict_mode
	// Метка срабатывает только внутри Сектора H и только когда конфликт
	// уже объявлен - до этого она ждёт на месте.
	if(!SSblackmesa_events.mesa_actor_in_zone(L) || !mode)
		return
	triggered = TRUE
	remove_all_markers()
	SSblackmesa_events.mesa_conflict_zone_warning(mode)

/obj/effect/awaymission/blackmesa/conflict_zone_marker/proc/remove_all_markers()
	for(var/obj/effect/awaymission/blackmesa/conflict_zone_marker/M in all_markers.Copy())
		if(QDELETED(M))
			all_markers -= M
			continue
		qdel(M)

// =============================================================================
// HECU RETREAT MARKER
// Одноразовая метка (ставится на карту вручную): при пересечении игроком
// удаляет все гост-роли HECU кроме дезертира и выдаёт объявление BMAS
// о потере связи с отрядом. Метка удаляется при срабатывании.
// =============================================================================

// Реестр всех меток типа: при срабатывании удаляются ВСЕ экземпляры,
// как remove_all_triggers_of_level у difficulty_trigger.
/obj/effect/awaymission/blackmesa/hecu_retreat_marker
	name = "HECU Retreat Marker"
	icon = 'icons/effects/landmarks_static.dmi'
	icon_state = "x4"
	invisibility = INVISIBILITY_ABSTRACT // Completely invisible to players
	anchored = TRUE
	density = FALSE
	layer = TURF_LAYER
	var/triggered = FALSE
	var/static/list/all_markers = list()

/obj/effect/awaymission/blackmesa/hecu_retreat_marker/Initialize(mapload)
	. = ..()
	all_markers += src

/obj/effect/awaymission/blackmesa/hecu_retreat_marker/Destroy()
	all_markers -= src
	. = ..()

// Initialize с qdel по area убран - см. комментарий у conflict_zone_marker.
/obj/effect/awaymission/blackmesa/hecu_retreat_marker/Crossed(atom/movable/AM)
	. = ..()
	if(triggered || QDELETED(src))
		return
	if(!AM || !isliving(AM))
		return
	var/mob/living/L = AM
	if(!L.client || L.stat == DEAD || isnewplayer(L))
		return
	if(!SSblackmesa_events || !SSblackmesa_events.mesa_actor_in_zone(L))
		return
	triggered = TRUE
	remove_all_markers()
	SSblackmesa_events.mesa_hecu_retreat()

/obj/effect/awaymission/blackmesa/hecu_retreat_marker/proc/remove_all_markers()
	for(var/obj/effect/awaymission/blackmesa/hecu_retreat_marker/M in all_markers.Copy())
		if(QDELETED(M))
			all_markers -= M
			continue
		qdel(M)

// =============================================================================
// BOMBARDMENT TRIGGER ZONES
// Progressive bombardment system for ihategordon mission
// Logic: initiator trigger activates mode, strike triggers drop missiles on their location
// Single trigger type with trigger_id (like generator buttons)
// =============================================================================

// Bombardment mode tracker - stores which trigger IDs are active
GLOBAL_VAR_INIT(active_bombardment_modes, list())
// Реестр strike-триггеров: var/static нельзя дотянуться по typepath
// из другого типа, поэтому список живёт в GLOB (QDELETED-записи
// вычищаются при обходах).
GLOBAL_VAR_INIT(mesa_bombardment_strikes, list())

// Initiator trigger - activates bombardment mode for a trigger_id
/obj/effect/awaymission/blackmesa/bombardment_initiator
	name = "Bombardment Initiator"
	icon = 'icons/effects/landmarks_static.dmi'
	icon_state = "x1"
	invisibility = INVISIBILITY_ABSTRACT
	anchored = TRUE
	density = FALSE
	layer = TURF_LAYER
	var/trigger_id = 1 // Set in map editor to match wave number
	var/triggered = FALSE
	var/static/list/all_triggers = list()

/obj/effect/awaymission/blackmesa/bombardment_initiator/Initialize(mapload)
	. = ..()
	if(trigger_id < 1)
		trigger_id = 1
	all_triggers += src

/obj/effect/awaymission/blackmesa/bombardment_initiator/Destroy()
	all_triggers -= src
	. = ..()

/obj/effect/awaymission/blackmesa/bombardment_initiator/Crossed(atom/movable/AM)
	. = ..()
	if(!istype(get_area(src), /area/awaymission/ihategordon))
		return
	if(triggered)
		return
	if(!AM)
		return
	if(!isliving(AM))
		return
	var/mob/living/L = AM
	if(!L.client)
		return
	if(L.stat == DEAD)
		return

	// Activate bombardment mode for this trigger_id
	triggered = TRUE
	if(!GLOB.active_bombardment_modes)
		GLOB.active_bombardment_modes = list()
	GLOB.active_bombardment_modes["[trigger_id]"] = TRUE
	var/list/all_strikes = GLOB.mesa_bombardment_strikes
	if(!all_strikes)
		all_strikes = list()
	for(var/obj/effect/awaymission/blackmesa/bombardment_strike/strike in all_strikes.Copy())
		if(QDELETED(strike))
			all_strikes -= strike
			continue
		if(istype(get_area(strike), /area/awaymission/ihategordon) && strike.trigger_id == trigger_id)
			strike.trigger_bombardment()
	remove_all_strikes_of_level(trigger_id)
	// Delete ALL initiators with this trigger_id
	remove_all_initiators_of_level(trigger_id)

/obj/effect/awaymission/blackmesa/bombardment_initiator/proc/remove_all_initiators_of_level(trigger_level)
	if(!trigger_level)
		return
	for(var/obj/effect/awaymission/blackmesa/bombardment_initiator/T in all_triggers.Copy())
		if(QDELETED(T))
			all_triggers -= T
			continue
		if(istype(get_area(T), /area/awaymission/ihategordon) && T.trigger_id == trigger_level)
			qdel(T)

/obj/effect/awaymission/blackmesa/bombardment_initiator/proc/remove_all_strikes_of_level(trigger_level)
	if(!trigger_level)
		return
	var/list/all_strikes = GLOB.mesa_bombardment_strikes
	if(!all_strikes)
		return
	for(var/obj/effect/awaymission/blackmesa/bombardment_strike/T in all_strikes.Copy())
		if(QDELETED(T))
			all_strikes -= T
			continue
		if(istype(get_area(T), /area/awaymission/ihategordon) && T.trigger_id == trigger_level)
			qdel(T)

// Strike trigger - when crossed, drops missile on its location if mode is active
/obj/effect/awaymission/blackmesa/bombardment_strike
	name = "Bombardment Strike Zone"
	icon = 'icons/effects/landmarks_static.dmi'
	icon_state = "x2"
	invisibility = INVISIBILITY_ABSTRACT
	anchored = TRUE
	density = FALSE
	layer = TURF_LAYER
	var/trigger_id = 1 // Set in map editor to match wave number
	var/triggered = FALSE

/obj/effect/awaymission/blackmesa/bombardment_strike/Initialize(mapload)
	. = ..()
	if(trigger_id < 1)
		trigger_id = 1
	GLOB.mesa_bombardment_strikes += src

/obj/effect/awaymission/blackmesa/bombardment_strike/Destroy()
	GLOB.mesa_bombardment_strikes -= src
	. = ..()

/obj/effect/awaymission/blackmesa/bombardment_strike/Crossed(atom/movable/AM)
	. = ..()
	if(!istype(get_area(src), /area/awaymission/ihategordon))
		return
	if(triggered)
		return
	if(!AM)
		return
	if(!isliving(AM))
		return
	var/mob/living/L = AM
	if(!L.client)
		return
	if(L.stat == DEAD)
		return

	// Check if bombardment mode is active for this trigger_id
	if(!GLOB.active_bombardment_modes || !GLOB.active_bombardment_modes["[trigger_id]"])
		return

	trigger_bombardment()
	// Delete ALL strike triggers with this trigger_id
	remove_all_strikes_of_level(trigger_id)

/obj/effect/awaymission/blackmesa/bombardment_strike/proc/trigger_bombardment()
	if(triggered)
		return
	if(!istype(get_area(src), /area/awaymission/ihategordon))
		return
	triggered = TRUE
	drop_missile_pod(get_turf(src))

/obj/effect/awaymission/blackmesa/bombardment_strike/proc/drop_missile_pod(turf/drop_turf)
	if(!drop_turf || !istype(get_area(drop_turf), /area/awaymission/ihategordon))
		return

	// Play incoming sound
	playsound(drop_turf, 'sound/weapons/mortar_long_whistle.ogg', 80, TRUE)

	// Create bombardment pod (similar to negotiations_radio/bombardment system)
	var/obj/structure/closet/supplypod/centcompod/pod = new(null, STYLE_MISSILE)
	pod.name = "tactical bombardment pod"
	pod.desc = "Осколочно-фугасная тактическая бомбардировочная капсула."
	pod.delays = list(POD_TRANSIT = 20, POD_FALLING = 4, POD_OPENING = 30, POD_LEAVING = 30)
	pod.explosionSize = list(0, 3, 3, 5)
	pod.effectMissile = TRUE
	pod.damage = 75
	pod.effectGib = FALSE
	new /obj/effect/pod_landingzone(drop_turf, pod)

/obj/effect/awaymission/blackmesa/bombardment_strike/proc/remove_all_strikes_of_level(trigger_level)
	if(!trigger_level)
		return
	var/list/all_strikes = GLOB.mesa_bombardment_strikes
	if(!all_strikes)
		return
	for(var/obj/effect/awaymission/blackmesa/bombardment_strike/T in all_strikes.Copy())
		if(QDELETED(T))
			all_strikes -= T
			continue
		if(istype(get_area(T), /area/awaymission/ihategordon) && T.trigger_id == trigger_level)
			qdel(T)
