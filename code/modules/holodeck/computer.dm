/*
	Holodeck Update

	The on-station holodeck area is of type [holodeck_type].
	All subtypes of [program_type] are loaded into the program cache or emag programs list.
	If init_program is null, a random program will be loaded on startup.
	If you don't wish this, set it to the offline program or another of your choosing.

	You can use this to add holodecks with minimal code:
	1) Define new areas for the holodeck programs
	2) Map them
	3) Create a new control console that uses those areas

	Non-mapped areas should be skipped but you should probably comment them out anyway.
	The base of program_type will always be ignored; only subtypes will be loaded.
*/

#define HOLODECK_CD 25
#define HOLODECK_DMG_CD 500

/obj/machinery/computer/holodeck
	name = "holodeck control console"
	idle_sleeps = FALSE // own periodic work in process(); must not doze off via the parent typing-indicator path
	desc = "A computer used to control a nearby holodeck."
	icon_screen = "holocontrol"
	idle_power_usage = 10
	active_power_usage = 50

	var/area/holodeck/linked
	var/area/holodeck/program
	var/area/holodeck/last_program
	var/area/offline_program = /area/holodeck/rec_center/offline

	var/list/program_cache
	var/list/emag_programs

	// Splitting this up allows two holodecks of the same size
	// to use the same source patterns.  Y'know, if you want to.
	var/holodeck_type = /area/holodeck/rec_center	// locate(this) to get the target holodeck
	var/program_type = /area/holodeck/rec_center	// subtypes of this (but not this itself) are loadable programs

	var/active = FALSE
	var/damaged = FALSE
	var/list/spawned = list()
	var/list/effects = list()
	var/current_cd = 0
	var/list/program_sources

/obj/machinery/computer/holodeck/Initialize(mapload)
	..()
	return INITIALIZE_HINT_LATELOAD

/obj/machinery/computer/holodeck/LateInitialize()
	if(ispath(holodeck_type, /area))
		linked = pop(get_areas(holodeck_type, FALSE))
	if(ispath(offline_program, /area))
		offline_program = pop(get_areas(offline_program), FALSE)
	// the following is necessary for power reasons
	if(!linked || !offline_program)
		log_world("No matching holodeck area found")
		qdel(src)
		return
	var/area/AS = get_area(src)
	if(istype(AS, /area/holodeck))
		log_mapping("Holodeck computer cannot be in a holodeck, This would cause circular power dependency.")
		qdel(src)
		return
	else
		linked.linked = src
		/*
		var/area/my_area = get_area(src)
		if(my_area)
			linked.power_usage = my_area.power_usage
		else
			linked.power_usage = new /list(AREA_USAGE_LEN)
		*/
	generate_program_list()
	load_program(offline_program, FALSE, FALSE)

/obj/machinery/computer/holodeck/Destroy()
	emergency_shutdown()
	if(linked)
		linked.linked = null
		//linked.power_usage = new /list(AREA_USAGE_LEN)
	return ..()

/obj/machinery/computer/holodeck/power_change()
	. = ..()
	toggle_power(!machine_stat)

/obj/machinery/computer/holodeck/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		if(program_type == /area/holodeck/rec_center && !program_sources[/area/holodeck/rec_center/vr_playtime])
			generate_program_list()
		ui = new(user, src, "Holodeck", name)
		ui.open()

/obj/machinery/computer/holodeck/ui_data(mob/user)
	var/list/data = list()

	data["default_programs"] = program_cache
	if(obj_flags & EMAGGED)
		data["emagged"] = TRUE
		data["emag_programs"] = emag_programs
	data["program"] = program?.type
	data["can_toggle_safety"] = hasSiliconAccessInArea(user) || IsAdminGhost(user)

	return data

/obj/machinery/computer/holodeck/ui_act(action, params)
	if(..())
		return
	. = TRUE
	switch(action)
		if("load_program")
			if(!istext(params["type"]))
				return FALSE
			var/program_to_load = text2path(params["type"])
			if(!ispath(program_to_load, program_type))
				return FALSE
			var/datum/weakref/source_ref = program_sources[program_to_load]
			var/area/holodeck/source = source_ref?.resolve()
			if(!source || !length(source.contents))
				return FALSE
			if(source.restricted)
				if(!(obj_flags & EMAGGED))
					return FALSE
				log_game("[key_name(usr)] has loaded the restricted holodeck program [source.type]")
				message_admins("[ADMIN_LOOKUPFLW(usr)] has loaded the restricted holodeck program [source.type]")
			load_program(source)
		if("safety")
			if((obj_flags & EMAGGED) && program)
				emergency_shutdown()
			nerf(obj_flags & EMAGGED)
			obj_flags ^= EMAGGED
			say("Safeties restored. Restarting...")
			if(obj_flags & EMAGGED)
				to_chat(usr,"<span class='warning'>You vastly increase projector power and override the safety and security protocols.</span>")
				log_game("[key_name(usr)] has disabled safeties on the holodeck computer")
				message_admins("[ADMIN_LOOKUPFLW(usr)] has disabled safeties on the holodeck computer")
			else
				to_chat(usr,"<span class='notice'>You restore the safeties to the holodeck.</span>")
				log_game("[key_name(usr)] has reenabled safeties on the holodeck computer")
				message_admins("[ADMIN_LOOKUPFLW(usr)] has reenabled safeties on the holodeck computer")

/obj/machinery/computer/holodeck/process()
	if(damaged && prob(10))
		for(var/turf/T in linked)
			if(prob(5))
				do_sparks(2, 1, T)
				return

	if(!..() || !active || program == offline_program)
		// power_change() keeps `active` TRUE whenever the console is powered, so an unused
		// holodeck otherwise walks floorcheck() over every linked turf each fire for nothing.
		// Sleep until toggle_power()/load_program() bring a real program up.
		if(!damaged && !length(typing_users))
			return machine_sleep()
		return

	if(!floorcheck())
		emergency_shutdown()
		damaged = TRUE
		for(var/mob/M in urange(10,src))
			M.show_message("The holodeck overloads!")

		for(var/turf/T in linked)
			if(prob(30))
				do_sparks(2, 1, T)
			T.ex_act(EXPLODE_LIGHT)
			T.hotspot_expose(700,25,1)

	if(!(obj_flags & EMAGGED))
		// derez() правит spawned, поэтому обходим снимок - иначе часть уехавших
		// за пределы голодека предметов проскакивает проверку
		for(var/item in spawned.Copy())
			if(!(get_turf(item) in linked))
				derez(item, 0)
	for(var/e in effects)
		var/obj/effect/holodeck_effect/HE = e
		HE.tick()

	if(!spawned || !effects)
		return
	active_power_usage = 50 + spawned.len * 3 + effects.len * 5

/obj/machinery/computer/holodeck/emag_act(mob/user)
	. = ..()
	if(obj_flags & EMAGGED)
		return
	log_admin("[key_name(usr)] emagged [src] at [AREACOORD(src)]")
	if(!LAZYLEN(emag_programs))
		to_chat(user, "[src] does not seem to have a card swipe port. It must be an inferior model.")
		return
	playsound(src, "sparks", 75, TRUE)
	obj_flags |= EMAGGED
	to_chat(user, "<span class='warning'>You vastly increase projector power and override the safety and security protocols.</span>")
	say("Warning. Automatic shutoff and derezzing protocols have been corrupted. Please call Nanotrasen maintenance and do not use the simulator.")
	log_game("[key_name(user)] emagged the Holodeck Control Console")
	message_admins("[ADMIN_LOOKUPFLW(user)] emagged the Holodeck Control Console.")
	nerf(!(obj_flags & EMAGGED))

/obj/machinery/computer/holodeck/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	emergency_shutdown()

/obj/machinery/computer/holodeck/ex_act(severity, target, origin)
	emergency_shutdown()
	return ..()

/obj/machinery/computer/holodeck/blob_act(obj/structure/blob/B)
	emergency_shutdown()
	return ..()

/obj/machinery/computer/holodeck/proc/generate_program_list()
	// Берём зоны из того же списка, что и get_area_turfs() при проекции.
	program_cache = list()
	emag_programs = list()
	program_sources = list()
	var/list/other_programs = list()
	for(var/area/holodeck/source in GLOB.sortedAreas)
		if(QDELETED(source) || source.type == program_type || !istype(source, program_type) || !length(source.contents))
			continue
		if(program_sources[source.type])
			continue
		program_sources[source.type] = WEAKREF(source)
		var/list/info = list("name" = source.name, "type" = source.type)
		if(source.restricted)
			emag_programs += list(info)
		else if(source == offline_program || source.type == /area/holodeck/rec_center/vr_playtime)
			// Обе кнопки должны быть видны без прокрутки даже в уменьшенном окне.
			program_cache += list(info)
		else
			other_programs += list(info)
	program_cache += other_programs

/obj/machinery/computer/holodeck/proc/toggle_power(toggleOn = FALSE)
	if(active == toggleOn)
		return

	machine_wake()
	if(toggleOn)
		if(last_program && last_program != offline_program)
			addtimer(CALLBACK(src, PROC_REF(load_program), last_program, TRUE), 25)
		active = TRUE
	else
		last_program = program
		load_program(offline_program, TRUE)
		active = FALSE

/obj/machinery/computer/holodeck/proc/emergency_shutdown()
	last_program = program
	load_program(offline_program, TRUE)
	active = FALSE

/obj/machinery/computer/holodeck/proc/floorcheck()
	for(var/turf/T in linked)
		if(!(T.turf_flags & TURF_INTACT) || isspaceturf(T))
			return FALSE
	return TRUE

/obj/machinery/computer/holodeck/proc/nerf(active)
	for(var/obj/item/I in spawned)
		I.damtype = active ? STAMINA : initial(I.damtype)
	for(var/e in effects)
		var/obj/effect/holodeck_effect/HE = e
		HE.safety(active)

/**
 * A sleeper can also be the real body of somebody in a deathmatch lobby. That VR
 * component lives on the arena body, not on the copied sleeper, so the eject
 * signal alone would leave them in the game after their capsule was derezed.
 */
/obj/machinery/computer/holodeck/proc/eject_deathmatch_player(mob/real_body)
	for(var/lobby_ref in GLOB.deathmatch_lobbies)
		var/datum/deathmatch_lobby/lobby = lobby_ref
		if(!istype(lobby))
			continue
		for(var/player_ref in lobby.players)
			var/datum/deathmatch_player/player = player_ref
			if(istype(player) && player.real_body == real_body)
				lobby.remove_player(player, "the holodeck shut down")
				return

/**
 * Holodeck capsules are copied machines, so their VR sessions live on the copies
 * in spawned[]. Opening a sleeper sends COMSIG_MACHINE_EJECT_OCCUPANT, which the
 * virtual_reality component turns into quit() - the player is back in their real
 * body before derez() deletes the hologram. Covers shutdown and program swaps.
 */
/obj/machinery/computer/holodeck/proc/eject_vr_capsule_occupants()
	for(var/obj/machinery/vr_sleeper/sleeper in spawned)
		if(!sleeper.occupant)
			continue
		var/mob/real_body = sleeper.occupant
		eject_deathmatch_player(real_body)
		var/notice_target = sleeper.vr_mob || real_body
		to_chat(notice_target, span_warning("The holodeck is shutting down. Disconnecting from virtual reality."))
		sleeper.open_machine()

/obj/machinery/computer/holodeck/proc/load_program(area/A, force = FALSE, add_delay = TRUE)
	if(!is_operational())
		A = offline_program
		force = TRUE

	if(program == A)
		return
	if(current_cd > world.time && !force)
		say("ERROR. Recalibrating projection apparatus.")
		return
	if(add_delay)
		current_cd = world.time + HOLODECK_CD
		if(damaged)
			current_cd += HOLODECK_DMG_CD
	machine_wake() // a program swap always needs process() (derez sweep, effects, floorcheck)
	active = (A != offline_program)
	use_power = active + IDLE_POWER_USE

	for(var/e in effects)
		var/obj/effect/holodeck_effect/HE = e
		HE.deactivate(src)

	for(var/turf/T in linked)
		for(var/obj/effect/O in T)
			if(is_cleanable(O))
				qdel(O)

	eject_vr_capsule_occupants()
	// derez() правит spawned, снимок обязателен - иначе часть клонов старой
	// программы остаётся на голодеке до конца раунда
	for(var/item in spawned.Copy())
		derez(item, !force)

	program = A
	// note nerfing does not yet work on guns, should
	// should also remove/limit/filter reagents?
	// this is an exercise left to others I'm afraid.  -Sayu
	spawned = A.copy_contents_to(linked, 1, nerf_weapons = !(obj_flags & EMAGGED))
	for(var/obj/machinery/M in spawned)
		M.flags_1 |= NODECONSTRUCT_1
	for(var/obj/structure/S in spawned)
		S.flags_1 |= NODECONSTRUCT_1
	effects = list()

	addtimer(CALLBACK(src, PROC_REF(finish_spawn)), 30)

/obj/machinery/computer/holodeck/proc/finish_spawn()
	var/list/added = list()
	// Снимок обязателен: ниже мы правим spawned, а правка списка прямо в обходе
	// по нему проматывает индекс, и стоящий за удалённым эффект не активируется
	var/list/pending = list()
	for(var/obj/effect/holodeck_effect/HE in spawned)
		pending += HE
	for(var/obj/effect/holodeck_effect/HE as anything in pending)
		if(QDELETED(HE))
			continue
		effects += HE
		spawned -= HE
		var/atom/x = HE.activate(src)
		if(istype(x) || islist(x))
			spawned += x // holocarp are not forever
			added += x
		// activate() у спавнера мобов создаёт живого симпла со всей обвязкой -
		// это ~80-110мс на штуку. Прок висит в колбеке таймера, спать безопасно
		CHECK_TICK
	for(var/obj/machinery/M in added)
		M.flags_1 |= NODECONSTRUCT_1
	for(var/obj/structure/S in added)
		S.flags_1 |= NODECONSTRUCT_1

/obj/machinery/computer/holodeck/proc/derez(obj/O, silent = TRUE, forced = FALSE)
	// Emagging a machine creates an anomaly in the derez systems.
	if(O && (obj_flags & EMAGGED) && !machine_stat && !forced)
		if((ismob(O) || ismob(O.loc)) && prob(50))
			addtimer(CALLBACK(src, PROC_REF(derez), O, silent), 50) // may last a disturbingly long time
			return

	spawned -= O
	if(!O)
		return
	var/turf/T = get_turf(O)
	for(var/atom/movable/AM in O) // these should be derezed if they were generated
		AM.forceMove(T)
		if(ismob(AM))
			silent = FALSE					// otherwise make sure they are dropped

	if(!silent)
		visible_message("<span class='notice'>[O] fades away!</span>")
	qdel(O)

#undef HOLODECK_CD
#undef HOLODECK_DMG_CD
