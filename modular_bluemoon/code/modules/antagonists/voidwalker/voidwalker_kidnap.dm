#define VOIDWALKER_ROOM_SIZE 15

/area/voidwalker_void
	name = "Voidwalker void"
	requires_power = FALSE
	has_gravity = STANDARD_GRAVITY
	dynamic_lighting = DYNAMIC_LIGHTING_DISABLED
	area_flags = NOTELEPORT | HIDDEN_AREA | RADIO_BLACKOUT

/turf/open/indestructible/voidwalker
	name = "cosmic void"
	icon = 'icons/turf/space.dmi'
	icon_state = "0"
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	flags_1 = NOJAUNT_1
	baseturfs = /turf/open/indestructible/voidwalker

/turf/closed/indestructible/voidwalker
	name = "edge of the void"
	icon = 'icons/turf/space.dmi'
	icon_state = "black"
	flags_1 = NOJAUNT_1
	baseturfs = /turf/closed/indestructible/voidwalker

/// Owns one victim's room independently of the abductor's life or connection.
/datum/voidwalker_abduction
	var/datum/turf_reservation/reservation
	var/turf/center
	var/turf/return_turf
	var/mob/living/carbon/human/victim
	var/obj/effect/wisp_mobile/wisp
	var/return_timer
	var/finishing = FALSE
	var/atom/previous_remote_control
	var/static/list/driver_traits = list(TRAIT_STASIS, TRAIT_NOSOFTCRIT, TRAIT_NOHARDCRIT, TRAIT_HANDS_BLOCKED, TRAIT_NODEATH)

/datum/voidwalker_abduction/proc/prepare()
	reservation = SSmapping.RequestBlockReservation(VOIDWALKER_ROOM_SIZE, VOIDWALKER_ROOM_SIZE)
	if(!reservation)
		return FALSE
	RegisterSignal(reservation, COMSIG_PARENT_QDELETING, PROC_REF(reservation_deleted))
	var/area/voidwalker_void/room = GLOB.areas_by_type[/area/voidwalker_void] || new /area/voidwalker_void
	var/left = reservation.bottom_left_coords[1]
	var/bottom = reservation.bottom_left_coords[2]
	var/right = reservation.top_right_coords[1]
	var/top = reservation.top_right_coords[2]
	for(var/turf/tile as anything in reservation.reserved_turfs)
		room.contents += tile
		var/edge = tile.x == left || tile.x == right || tile.y == bottom || tile.y == top
		var/turf/replacement = tile.ChangeTurf(edge ? /turf/closed/indestructible/voidwalker : /turf/open/indestructible/voidwalker)
		if(!edge)
			replacement.icon_state = "[rand(0, 20)]"
	center = locate(round((left + right) / 2), round((bottom + top) / 2), reservation.bottom_left_coords[3])
	for(var/i in 1 to 20)
		new /obj/effect/wisp_food(random_floor())
	return TRUE

/datum/voidwalker_abduction/proc/random_floor()
	return locate(rand(reservation.bottom_left_coords[1] + 1, reservation.top_right_coords[1] - 1), rand(reservation.bottom_left_coords[2] + 1, reservation.top_right_coords[2] - 1), center.z)

/datum/voidwalker_abduction/proc/take(mob/living/carbon/human/new_victim)
	if(!center || QDELETED(new_victim) || new_victim.stat == DEAD || new_victim.has_trauma_type(/datum/brain_trauma/voided))
		return FALSE
	return_turf = choose_return_turf()
	if(!return_turf)
		return FALSE
	wisp = new(center)
	if(!new_victim.forceMove(wisp))
		QDEL_NULL(wisp)
		return FALSE
	wisp.abduction = src
	victim = new_victim
	victim.stop_pulling()
	victim.pulledby?.stop_pulling()
	victim.buckled?.unbuckle_mob(victim, TRUE)
	victim.unbuckle_all_mobs(TRUE)
	victim.heal_overall_damage(80, 20)
	victim.adjustOxyLoss(-100)
	victim.SetSleeping(0)
	victim.SetUnconscious(0)
	victim.SetAllImmobility(0)
	victim.gain_trauma(/datum/brain_trauma/voided)
	for(var/trait in driver_traits)
		ADD_TRAIT(victim, trait, REF(src))
	victim.setStaminaLoss(0)
	victim.updatehealth()
	RegisterSignal(victim, COMSIG_PARENT_QDELETING, PROC_REF(victim_deleted))
	RegisterSignal(victim, COMSIG_LIVING_LIFE, PROC_REF(stasis_tick))
	previous_remote_control = victim.remote_control
	victim.remote_control = wisp
	return_timer = addtimer(CALLBACK(src, PROC_REF(finish)), 60 SECONDS, TIMER_STOPPABLE)
	to_chat(victim, span_userdanger("Вы видите пустоту между звёздами. Двигайтесь огоньком и собирайте свет, чтобы залечить раны. Через минуту вас вернёт на станцию."))
	return TRUE

/datum/voidwalker_abduction/proc/choose_return_turf()
	return get_safe_random_station_turf() || get_turf(SSjob.get_last_resort_spawn_points())

/datum/voidwalker_abduction/proc/stasis_tick()
	SIGNAL_HANDLER
	return COMPONENT_INTERRUPT_LIFE_BIOLOGICAL | COMPONENT_INTERRUPT_LIFE_PHYSICAL | COMPONET_INTERRUPT_STATUS_EFFECTS

/datum/voidwalker_abduction/proc/finish(delete_after = TRUE)
	if(finishing)
		return
	finishing = TRUE
	deltimer(return_timer)
	return_timer = null
	if(!QDELETED(victim))
		UnregisterSignal(victim, COMSIG_PARENT_QDELETING)
		UnregisterSignal(victim, COMSIG_LIVING_LIFE)
		// Refresh the destination: the station may have changed during the minute.
		var/turf/destination = choose_return_turf() || return_turf
		if(victim.remote_control == wisp)
			victim.remote_control = QDELETED(previous_remote_control) ? null : previous_remote_control
		if(istype(get_area(victim), /area/voidwalker_void) || victim.loc == wisp)
			victim.forceMove(destination)
		for(var/trait in driver_traits)
			REMOVE_TRAIT(victim, trait, REF(src))
		victim.updatehealth()
		if(is_station_level(victim.z))
			to_chat(victim, span_boldwarning("Вы снова на станции. Пустота смотрит на вас."))
		else
			to_chat(victim, span_boldwarning("Похищение закончилось. Пустота смотрит на вас."))
	if(delete_after)
		qdel(src)

/datum/voidwalker_abduction/proc/reservation_deleted(datum/source)
	SIGNAL_HANDLER
	finish()

/datum/voidwalker_abduction/proc/victim_deleted(datum/source)
	SIGNAL_HANDLER
	victim = null
	finish()

/datum/voidwalker_abduction/Destroy()
	if(!finishing)
		finish(FALSE)
	deltimer(return_timer)
	if(!QDELETED(wisp))
		qdel(wisp)
	wisp = null
	if(reservation)
		UnregisterSignal(reservation, COMSIG_PARENT_QDELETING)
		for(var/turf/tile as anything in reservation.reserved_turfs)
			for(var/atom/movable/leftover as anything in tile.contents.Copy())
				if(QDELETED(leftover))
					continue
				if(iseffect(leftover) && !length(leftover.contents))
					qdel(leftover)
				else
					leftover.forceMove(return_turf || get_turf(SSjob.get_last_resort_spawn_points()))
		if(!QDELETED(reservation))
			qdel(reservation)
		reservation = null
	victim = null
	center = null
	return_turf = null
	previous_remote_control = null
	return ..()

/obj/effect/wisp_mobile
	name = "wisp"
	icon = 'modular_bluemoon/icons/obj/weapons/voidwalker_items.dmi'
	icon_state = "wisp"
	light_range = 4
	light_color = COLOR_WHITE
	var/datum/voidwalker_abduction/abduction
	var/next_move = 0

/obj/effect/wisp_mobile/Initialize(mapload, datum/voidwalker_abduction/owner)
	. = ..()
	abduction = owner
	color = pick("#00ccff", "#b12bff", "#28ff94", "#ff7597")

/obj/effect/wisp_mobile/relaymove(mob/living/user, direction)
	if(!abduction || next_move > world.time)
		return
	next_move = world.time + 0.5 SECONDS
	var/turf/destination = get_step(src, direction)
	if(!destination)
		return
	if(destination.density)
		var/turf/opposite = get_turf(src)
		var/reverse = turn(direction, 180)
		for(var/i in 1 to VOIDWALKER_ROOM_SIZE)
			var/turf/next = get_step(opposite, reverse)
			if(!istype(next, /turf/open/indestructible/voidwalker))
				break
			opposite = next
		destination = opposite
	if(!istype(destination, /turf/open/indestructible/voidwalker))
		return
	forceMove(destination)
	var/obj/effect/wisp_food/food = locate() in destination
	if(food)
		qdel(food)
		user.heal_ordered_damage(15, list(BRUTE, BURN, OXY))
		new /obj/effect/wisp_food(abduction.random_floor())

/obj/effect/wisp_mobile/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone == abduction?.victim && !abduction.finishing)
		abduction.finish()

/obj/effect/wisp_mobile/Destroy()
	var/datum/voidwalker_abduction/owner = abduction
	abduction = null
	// Leave the reservation before finish() releases its turfs.
	moveToNullspace()
	if(owner && !QDELETED(owner) && !owner.finishing)
		owner.finish()
	return ..()

/obj/effect/wisp_food
	name = "cosmic light"
	icon = 'modular_bluemoon/icons/obj/weapons/voidwalker_items.dmi'
	icon_state = "wisp"
	color = COLOR_YELLOW
	light_range = 2

#undef VOIDWALKER_ROOM_SIZE
