/obj/machinery/door
	name = "door"
	desc = "Он открывается и закрывается."
	icon = 'icons/obj/doors/doorint.dmi'
	icon_state = "door1"
	opacity = 1
	density = TRUE
	move_resist = MOVE_FORCE_VERY_STRONG
	layer = OPEN_DOOR_LAYER
	power_channel = ENVIRON
	max_integrity = 350
	damage_deflection = 10
	armor_type = /datum/armor/door
	CanAtmosPass = ATMOS_PASS_DENSITY
	flags_1 = PREVENT_CLICK_UNDER_1|DEFAULT_RICOCHET_1
	ricochet_chance_mod = 0.8

	interaction_flags_atom = INTERACT_ATOM_UI_INTERACT

	wave_explosion_block = EXPLOSION_BLOCK_DENSE_FILLER
	wave_explosion_multiply = EXPLOSION_DAMPEN_DENSE_FILLER

	explosion_flags = EXPLOSION_FLAG_HARD_OBSTACLE | EXPLOSION_FLAG_DENSITY_DEPENDENT

	var/secondsElectrified = 0
	var/air_tight = FALSE	//TRUE means density will be set as soon as the door begins to close
	var/shockedby
	var/visible = TRUE // To explain: Whether the door can block line of sight when closed or not.
	var/operating = FALSE
	var/opening_passable_delay = 0.5 SECONDS
	var/glass = FALSE
	var/welded = FALSE
	var/normalspeed = TRUE
	var/heat_proof = FALSE // For rglass-windowed airlocks and firedoors
	var/emergency = FALSE // Emergency access override
	var/sub_door = FALSE // true if it's meant to go under another door.
	var/closingLayer = CLOSED_DOOR_LAYER
	var/autoclose = FALSE //does it automatically close after some time
	var/safe = TRUE //whether the door detects things and mobs in its way and reopen or crushes them.
	var/locked = FALSE //whether the door is bolted or not.
	var/assemblytype //the type of door frame to drop during deconstruction
	var/datum/effect_system/spark_spread/spark_system

	var/real_explosion_block	//ignore this, just use explosion_block
	var/poddoor = FALSE
	var/unres_sides = 0 //Unrestricted sides. A bitflag for which direction (if any) can open the door with no access
	/// Whether or not the door can be opened by hand (used for blast doors and shutters)
	var/can_open_with_hands = TRUE
	/// Whether or not this door can be opened through a door remote
	var/opens_with_door_remote = FALSE
	/// Special operating mode for elevator doors
	var/elevator_mode = FALSE
	/// Current elevator status for processing
	var/elevator_status
	/// What specific lift ID do we link with?
	var/transport_linked_id

/obj/machinery/door/examine(mob/user)
	. = ..()
	if(!poddoor)
		. += "<span class='notice'>Панель обслуживания закреплена <b>винтами</b>.</span>"

/obj/machinery/door/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()

	if(!can_open_with_hands)
		return .

	if(isaicamera(user) || issilicon(user))
		return .

	if(isnull(held_item) && Adjacent(user))
		LAZYSET(context[SCREENTIP_CONTEXT_LMB], INTENT_ANY, (density ? "Открыть" : "Закрыть"))
		return CONTEXTUAL_SCREENTIP_SET

/obj/machinery/door/Initialize(mapload)
	. = ..()
	set_init_door_layer()
	update_freelook_sight()
	air_update_turf(TRUE)
	register_context()
	GLOB.airlocks += src
	if(elevator_mode)
		if(transport_linked_id)
			elevator_status = LIFT_PLATFORM_LOCKED
			GLOB.elevator_doors += src
		else
			stack_trace("Elevator door [src] ([x],[y],[z]) has no linked elevator ID!")
	spark_system = new /datum/effect_system/spark_spread
	spark_system.set_up(2, 1, src)

	//doors only block while dense though so we have to use the proc
	real_explosion_block = explosion_block
	explosion_block = EXPLOSION_BLOCK_PROC

/obj/machinery/door/proc/set_init_door_layer()
	if(density)
		layer = closingLayer
	else
		layer = initial(layer)

/obj/machinery/door/power_change()
	..()
	update_icon()

/obj/machinery/door/Destroy()
	update_freelook_sight()
	GLOB.airlocks -= src
	if(elevator_mode)
		GLOB.elevator_doors -= src
	if(spark_system)
		qdel(spark_system)
		spark_system = null
	return ..()

/obj/machinery/door/Bumped(atom/movable/AM)
	if(operating || (obj_flags & EMAGGED) || (!can_open_with_hands && density))
		return
	if(ismob(AM))
		var/mob/B = AM
		if((isdrone(B) || iscyborg(B)) && B.stat)
			return
		if(isliving(AM))
			var/mob/living/M = AM
			if(M.restrained() && !check_access(null))
				return
			bumpopen(M)
			return
	return

/obj/machinery/door/Move()
	var/turf/T = loc
	. = ..()
	move_update_air(T)

/obj/machinery/door/CanAllowThrough(atom/movable/mover, turf/target)
	. = ..()
	if(.)
		return

	if(isswarmer(mover) && istype(src, /obj/machinery/door/airlock))
		var/mob/living/simple_animal/hostile/swarmer/swarmer = mover
		if(swarmer.sliding_under_doors && !swarmer_actions_blocked(swarmer))
			return TRUE

	// Snowflake handling for PASSGLASS.
	if(istype(mover) && (mover.pass_flags & PASSGLASS))
		return !opacity

/obj/machinery/door/proc/bumpopen(mob/user)
	if(operating || !can_open_with_hands)
		return
	add_fingerprint(user)
	if(!src.requiresID())
		user = null

	if(density && !(obj_flags & EMAGGED))
		if(allowed(user))
			open()
		else
			do_animate("deny", from_bump = TRUE)
	return

/obj/machinery/door/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	return try_to_activate_door(user)

/obj/machinery/door/attack_tk(mob/user)
	if(requiresID() && !allowed(null))
		return
	..()

/obj/machinery/door/proc/try_to_activate_door(mob/user, access_bypass = FALSE)
	add_fingerprint(user)
	if(operating || (obj_flags & EMAGGED) || !can_open_with_hands)
		return
	if(elevator_mode && elevator_status != LIFT_PLATFORM_UNLOCKED)
		return
	var/bitrunner_access = in_virtual_safe_zone(src) && is_bitrunner_avatar(user)
	if(in_virtual_safe_zone(src) && !bitrunner_access)
		if(density)
			do_animate("deny")
		return
	if(!requiresID())
		user = null //so allowed(user) always succeeds
	if(access_bypass || bitrunner_access || allowed(user))
		if(density)
			open()
		else
			close()
		return TRUE
	if(density)
		do_animate("deny")

/// Пишет дистанционное управление этой дверью во все серверы сообщений — вкладка
/// "Remote Logs" в Message Monitor Console. device — чем управляли (пульт,
/// интерфейс шлюза, программа и т.п.), action — что сделали ("opened" и т.п.).
/obj/machinery/door/proc/log_remote_use(mob/user, action, device)
	for(var/obj/machinery/telecomms/message_server/server in GLOB.telecomms_list)
		server.log_remote_door(user, src, action, device)

/obj/machinery/door/allowed(mob/M)
	if(in_virtual_safe_zone(src))
		return is_bitrunner_avatar(M)
	if(emergency)
		return TRUE
	if(unrestricted_side(M))
		return TRUE
	return ..()

/obj/machinery/door/proc/unrestricted_side(mob/M) //Allows for specific side of airlocks to be unrestrected (IE, can exit maint freely, but need access to enter)
	return get_dir(src, M) & unres_sides

/obj/machinery/door/proc/try_to_weld(obj/item/W, mob/user)
	if(!W.tool_behaviour == TOOL_WELDER)
		return
	return

/obj/machinery/door/proc/try_to_crowbar(obj/item/I, mob/user)
	return

// Бамп меха использует выбранный захват, а не предметы в руках пилота.
/obj/machinery/door/proc/try_mecha_bump_open(mob/user)
	if(!istype(user.loc, /obj/vehicle/sealed/mecha))
		return FALSE
	var/obj/vehicle/sealed/mecha/mecha = user.loc
	if(!(mecha.occupants[user] & VEHICLE_CONTROL_EQUIPMENT))
		return FALSE
	for(var/obj/item/mecha_parts/mecha_equipment/medical/rescue_jaw/jaws in list(mecha.selected, mecha.selected_right))
		if(jaws.chassis == mecha)
			jaws.action(user, src)
			return TRUE
	return FALSE

// Пилот остаётся внутри меха при движении, поэтому проверяем и клетку.
/obj/machinery/door/proc/bump_open_checks(mob/user, turf/starting_turf)
	return !QDELETED(user) && get_turf(user) == starting_turf && get_dist(src, user) <= 1

// Соседи при открытой двери: читаем текущие преграды без перестройки кэша атмосферы.
/obj/machinery/door/proc/get_open_atmos_neighbors()
	var/list/neighbors = list()
	var/turf/open/our_turf = loc
	if(!isopenturf(our_turf) || our_turf.blocks_air)
		return neighbors
	var/was_dense = density
	density = FALSE
	for(var/direction in GLOB.cardinals_multiz)
		if((flags_1 & ON_BORDER_1) && direction != dir)
			continue
		var/turf/open/neighbor = get_step_multiz(our_turf, direction)
		if(!isopenturf(neighbor) || neighbor.blocks_air)
			continue
		if(direction & (UP|DOWN))
			if(!CANVERTICALATMOSPASS(our_turf, neighbor))
				continue
		else if(!CANATMOSPASS(our_turf, neighbor))
			continue
		neighbors += neighbor
	density = was_dense
	return neighbors

// Удерживает ли закрытая дверь опасный перепад давления между своей плиткой и
// соседними. Порог задан в кПа, см. DOOR_PRESSURE_DIFFERENCE_TOLERANCE.
/obj/machinery/door/proc/is_holding_pressure(pressure_tolerance = DOOR_PRESSURE_DIFFERENCE_TOLERANCE, include_open = FALSE)
	if(!density && !include_open)
		return FALSE
	var/turf/open/our_turf = loc
	// Плитка под дверью может оказаться закрытой: стену строят поверх содержимого
	// турфа, её же оставляют культ и перенос шаттла. У закрытого турфа нет .air,
	// и безусловный каст падал рантаймом, а упавший проц возвращает null - то есть
	// дверь молча считалась не удерживающей ничего и открывалась в разгерметизацию.
	if(!isopenturf(our_turf) || !our_turf.air)
		return FALSE

	var/list/neighbors = get_open_atmos_neighbors()
	if(!length(neighbors))
		return FALSE

	var/min_pressure = our_turf.air.return_pressure()
	var/max_pressure = min_pressure
	for(var/turf/open/adjacent in neighbors)
		if(!adjacent.air)
			continue
		var/pressure = adjacent.air.return_pressure()
		min_pressure = min(min_pressure, pressure)
		max_pressure = max(max_pressure, pressure)
	return (max_pressure - min_pressure) > pressure_tolerance

/obj/machinery/door/attackby(obj/item/I, mob/user, params)
	if(in_virtual_safe_zone(src) && (!is_bitrunner_avatar(user) || I.tool_behaviour || istype(I, /obj/item/access_key) || istype(I, /obj/item/fireaxe) || user.a_intent == INTENT_HARM))
		return TRUE
	if(istype(I, /obj/item/access_key))
		var/obj/item/access_key/key = I
		return key.attempt_open_door(user, src)
	else if(user.a_intent != INTENT_HARM && (I.tool_behaviour == TOOL_CROWBAR || istype(I, /obj/item/fireaxe)))
		try_to_crowbar(I, user)
		return TRUE
	else if(I.tool_behaviour == TOOL_WELDER)
		try_to_weld(I, user)
		return TRUE
	else if(!(I.item_flags & NOBLUDGEON) && user.a_intent != INTENT_HARM)
		try_to_activate_door(user)
		return TRUE
	return ..()

/obj/machinery/door/take_damage(damage_amount, damage_type = BRUTE, damage_flag = 0, sound_effect = 1, attack_dir)
	. = ..()
	if(. && obj_integrity > 0)
		if(damage_amount >= 10 && prob(30))
			spark_system.start()

/obj/machinery/door/play_attack_sound(damage_amount, damage_type = BRUTE, damage_flag = 0)
	switch(damage_type)
		if(BRUTE)
			if(glass)
				playsound(loc, 'sound/effects/glasshit.ogg', 90, 1)
			else if(damage_amount)
				playsound(loc, 'sound/weapons/smash.ogg', 50, 1)
			else
				playsound(src, 'sound/weapons/tap.ogg', 50, 1)
		if(BURN)
			playsound(src.loc, 'sound/items/welder.ogg', 100, 1)

/obj/machinery/door/emp_act(severity)
	. = ..()
	if (. & EMP_PROTECT_SELF)
		return
	if(in_virtual_safe_zone(src))
		return
	if(prob(severity/5) && (istype(src, /obj/machinery/door/airlock) || istype(src, /obj/machinery/door/window)) )
		INVOKE_ASYNC(src, PROC_REF(open))

/obj/machinery/door/proc/unelectrify()
	secondsElectrified = MACHINE_NOT_ELECTRIFIED

/obj/machinery/door/update_icon_state()
	if(density)
		icon_state = "door1"
	else
		icon_state = "door0"

/obj/machinery/door/proc/do_animate(animation, from_bump = FALSE)
	switch(animation)
		if("opening")
			if(panel_open)
				flick("o_doorc0", src)
			else
				flick("doorc0", src)
		if("closing")
			if(panel_open)
				flick("o_doorc1", src)
			else
				flick("doorc1", src)
		if("deny")
			if(!machine_stat)
				flick("door_deny", src)


/obj/machinery/door/proc/open()
	if(!density)
		return TRUE
	if(operating)
		return
	operating = TRUE
	do_animate("opening")
	set_opacity(0)
	sleep(opening_passable_delay)
	density = FALSE
	air_update_turf(TRUE)
	update_freelook_sight()
	sleep(5)
	layer = initial(layer)
	update_icon()
	set_opacity(0)
	operating = FALSE
	if(autoclose)
		spawn(autoclose)
			close()
	return TRUE

/obj/machinery/door/proc/close()
	if(density)
		return TRUE
	if(operating || welded)
		return
	if(safe)
		for(var/atom/movable/M in get_turf(src))
			if(M.density && M != src) //something is blocking the door
				if(autoclose)
					autoclose_in(60)
				return

	operating = TRUE

	do_animate("closing")
	layer = closingLayer
	if(air_tight)
		density = TRUE
		// Плотность меняется раньше смежности: сохранённый обход уже недействителен.
		if(SSair)
			SSair.decompression_geometry_revision = (SSair.decompression_geometry_revision + 1) % SHORT_REAL_LIMIT
	sleep(5)
	density = TRUE
	sleep(5)
	update_icon()
	if(visible && !glass)
		set_opacity(1)
	operating = FALSE
	air_update_turf(TRUE)
	update_freelook_sight()
	if(safe)
		CheckForMobs()
	else if(!(flags_1 & ON_BORDER_1))
		crush()
	return TRUE

/obj/machinery/door/proc/CheckForMobs()
	if(locate(/mob/living) in get_turf(src))
		sleep(1)
		open()

/obj/machinery/door/proc/crush()
	for(var/mob/living/L in get_turf(src))
		L.visible_message("<span class='warning'>[src] closes on [L], crushing [L.ru_na()]!</span>", "<span class='userdanger'>[src] closes on you and crushes you!</span>")
		if(iscarbon(L))
			var/mob/living/carbon/C = L
			for(var/i in C.all_wounds) // should probably replace with signal
				var/datum/wound/W = i
				W.crush(DOOR_CRUSH_DAMAGE)
		if(isalien(L))  //For xenos
			L.adjustBruteLoss(DOOR_CRUSH_DAMAGE * 1.5) //Xenos go into crit after aproximately the same amount of crushes as humans.
			L.emote("roar")
		else if(ishuman(L)) //For humans
			L.adjustBruteLoss(DOOR_CRUSH_DAMAGE)
			if(!HAS_TRAIT(L, TRAIT_ROBOTIC_ORGANISM)) // BLUEMOON ADD - роботы не кричат от боли
				L.emote("scream")
			L.DefaultCombatKnockdown(100)
		else if(ismonkey(L)) //For monkeys
			L.adjustBruteLoss(DOOR_CRUSH_DAMAGE)
			L.DefaultCombatKnockdown(100)
		else //for simple_animals & borgs
			L.adjustBruteLoss(DOOR_CRUSH_DAMAGE)
		var/turf/location = get_turf(src)
		//add_blood_DNA doesn't work for borgs/xenos, but add_blood_floor does.
		if(iscarbon(L))
			var/mob/living/carbon/C = L
			C.bleed(DOOR_CRUSH_DAMAGE)
		else
			L.add_splatter_floor(location)
	for(var/obj/vehicle/sealed/mecha/M in get_turf(src))
		M.take_damage(DOOR_CRUSH_DAMAGE)

/obj/machinery/door/proc/autoclose()
	if(!QDELETED(src) && !density && !operating && !locked && !welded && autoclose)
		close()

/obj/machinery/door/proc/autoclose_in(wait)
	addtimer(CALLBACK(src, PROC_REF(autoclose)), wait, TIMER_UNIQUE | TIMER_NO_HASH_WAIT | TIMER_OVERRIDE)

/obj/machinery/door/proc/requiresID()
	return TRUE

/obj/machinery/door/proc/hasPower()
	return !(machine_stat & NOPOWER)

/obj/machinery/door/proc/update_freelook_sight()
	if(!glass && GLOB.cameranet)
		GLOB.cameranet.updateVisibility(src, 0)

/obj/machinery/door/BlockThermalConductivity() // All non-glass airlocks block heat, this is intended.
	if(opacity || heat_proof)
		return TRUE
	return FALSE

/obj/machinery/door/morgue
	icon = 'icons/obj/doors/doormorgue.dmi'

/obj/machinery/door/get_dumping_location(obj/item/storage/source,mob/user)
	return null

/obj/machinery/door/proc/lock()
	return

/obj/machinery/door/proc/unlock()
	return

/obj/machinery/door/proc/hostile_lockdown(mob/origin)
	if(!machine_stat) //So that only powered doors are closed.
		close() //Close ALL the doors!

/obj/machinery/door/proc/disable_lockdown()
	if(!machine_stat) //Opens only powered doors.
		open() //Open everything!

/obj/machinery/door/ex_act(severity, target, origin)
	//if it blows up a wall it should blow up a door
	..(severity ? max(1, severity - 1) : 0, target)

/obj/machinery/door/GetExplosionBlock()
	return density ? real_explosion_block : 0

/obj/machinery/door/wave_explosion_damage(power, datum/wave_explosion/explosion)
	. = ..()
	if(!density)
		return . * EXPLOSION_DAMAGE_OPEN_DOOR_FACTOR

/obj/machinery/door/shuttleRotate(rotation, params)
	. = ..()
	if(!unres_sides)
		return
	var/new_unres_sides
	for(var/direction in GLOB.cardinals)
		if(unres_sides & direction)
			new_unres_sides |= angle2dir_cardinal(rotation+dir2angle(direction))
	unres_sides = new_unres_sides
	update_icon()

/**
 * Signal handler for checking if we notify our surrounding that access requirements are lifted accordingly to a newly set security level
 *
 * Arguments:
 * * source The datum source of the signal
 * * new_level The new security level that is in effect
 */
/obj/machinery/door/proc/check_security_level(datum/source, new_level)
	SIGNAL_HANDLER
	return
