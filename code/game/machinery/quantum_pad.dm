/obj/machinery/quantumpad
	name = "quantum pad"
	desc = "Блюспейс квантово-связанный телепад, используемый для телепортации объектов на другие квантовые площадки."
	icon = 'icons/obj/telescience.dmi'
	icon_state = "qpad-idle"
	use_power = IDLE_POWER_USE
	idle_power_usage = 200
	active_power_usage = 5000
	obj_flags = CAN_BE_HIT | UNIQUE_RENAME
	circuit = /obj/item/circuitboard/machine/quantumpad
	var/teleport_cooldown = 400 //30 seconds base due to base parts
	var/teleport_speed = 50
	var/last_teleport //to handle the cooldown
	var/teleporting = FALSE //if it's in the process of teleporting
	var/power_efficiency = 1
	var/obj/machinery/quantumpad/linked_pad

	//mapping
	var/static/list/mapped_quantum_pads = list()
	var/map_pad_id = "" as text //what's my name
	var/map_pad_link_id = "" as text //who's my friend

/obj/machinery/quantumpad/fullupgrade/Initialize(mapload)
	. = ..()
	component_parts = list()
	component_parts += new /obj/item/circuitboard/machine/quantumpad/fullupgrade(null)
	component_parts += new /obj/item/stack/ore/bluespace_crystal(null)
	component_parts += new /obj/item/stock_parts/capacitor/giga(null)
	component_parts += new /obj/item/stock_parts/manipulator/atto(null)
	component_parts += new /obj/item/stack/cable_coil(null)
	component_parts += new /obj/item/stack/cable_coil(null)
	component_parts += new /obj/item/stack/cable_coil(null)
	component_parts += new /obj/item/stack/cable_coil(null)
	component_parts += new /obj/item/stack/cable_coil(null)
	RefreshParts()

/obj/machinery/quantumpad/Initialize(mapload)
	. = ..()
	if(map_pad_id)
		mapped_quantum_pads[map_pad_id] = src

#define QUANTUMPAD_ALERT_CATEGORY "quantumpad"

/obj/machinery/quantumpad/Crossed(atom/movable/AM, oldloc)
	. = ..()
	if(!isliving(AM))
		return
	var/mob/living/user = AM
	user.throw_alert(QUANTUMPAD_ALERT_CATEGORY, /atom/movable/screen/alert/object_master, new_master = src)

/obj/machinery/quantumpad/Uncrossed(atom/movable/AM)
	. = ..()
	if(!isliving(AM))
		return
	var/mob/living/user = AM
	user.clear_alert(QUANTUMPAD_ALERT_CATEGORY)

/obj/machinery/quantumpad/Destroy()
	mapped_quantum_pads -= map_pad_id
	for(var/mob/living/M in get_turf(src))
		M.clear_alert(QUANTUMPAD_ALERT_CATEGORY)
	return ..()

/// Линк односторонний и хранится у НАС на чужой пад: без подписки на его удаление
/// снесённый пад вечно висел бы в linked_pad всех, кто на него линкован
/obj/machinery/quantumpad/proc/set_linked_pad(obj/machinery/quantumpad/new_pad)
	if(linked_pad == new_pad)
		return
	if(linked_pad)
		UnregisterSignal(linked_pad, COMSIG_PARENT_QDELETING)
	linked_pad = new_pad
	if(linked_pad)
		RegisterSignal(linked_pad, COMSIG_PARENT_QDELETING, PROC_REF(on_linked_pad_qdeleting))

/obj/machinery/quantumpad/proc/on_linked_pad_qdeleting(datum/source)
	SIGNAL_HANDLER
	linked_pad = null

#undef QUANTUMPAD_ALERT_CATEGORY

/obj/machinery/quantumpad/examine(mob/user)
	. = ..()
	. += "<span class='notice'>It is [ linked_pad ? "currently" : "not"] linked to another pad.</span>"
	if(!panel_open)
		. += "<span class='notice'>The panel is <i>screwed</i> in, obstructing the linking device.</span>"
	else
		. += "<span class='notice'>The <i>linking</i> device is now able to be <i>scanned<i> with a multitool.</span>"

/obj/machinery/quantumpad/RefreshParts()
	var/E = 0
	for(var/obj/item/stock_parts/capacitor/C in component_parts)
		E += C.rating
	power_efficiency = E
	E = 0
	for(var/obj/item/stock_parts/manipulator/M in component_parts)
		E += M.rating
	teleport_speed = initial(teleport_speed)
	teleport_speed -= (E*10)
	teleport_cooldown = initial(teleport_cooldown)
	teleport_cooldown -= (E * 100)

/obj/machinery/quantumpad/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/riding_offhand))
		_try_interact(user)
		return TRUE
	if(default_deconstruction_screwdriver(user, "pad-idle-o", "qpad-idle", I))
		return

	if(panel_open)
		if(I.tool_behaviour == TOOL_MULTITOOL)
			I.buffer = src
			to_chat(user, "<span class='notice'>You save the data in [I]'s buffer. It can now be saved to pads with closed panels.</span>")
			return TRUE
	else if(I.tool_behaviour == TOOL_MULTITOOL)
		if(istype(I.buffer, /obj/machinery/quantumpad))
			if(I.buffer == src)
				to_chat(user, "<span class='warning'>You cannot link a pad to itself!</span>")
				return TRUE
			else
				set_linked_pad(I.buffer)
				to_chat(user, "<span class='notice'>You link [src] to the one in [I]'s buffer.</span>")
				return TRUE
		else
			to_chat(user, "<span class='warning'>There is no quantum pad data saved in [I]'s buffer!</span>")
			return TRUE

	else if(istype(I, /obj/item/quantum_keycard))
		var/obj/item/quantum_keycard/K = I
		if(K.qpad)
			to_chat(user, "<span class='notice'>You insert [K] into [src]'s card slot, activating it.</span>")
			interact(user, K.qpad)
		else
			to_chat(user, "<span class='notice'>You insert [K] into [src]'s card slot, initiating the link procedure.</span>")
			if(do_after(user, 40, target = src))
				to_chat(user, "<span class='notice'>You complete the link between [K] and [src].</span>")
				K.set_qpad(src)

	if(default_deconstruction_crowbar(I))
		return

	return ..()

/obj/machinery/quantumpad/interact(mob/user, obj/machinery/quantumpad/target_pad = linked_pad)
	if(QDELETED(target_pad)) //SPLURT edit
		if(!map_pad_link_id || !initMappedLink())
			to_chat(user, "<span class='warning'>Target pad not found!</span>")
			return
		target_pad = linked_pad //SPLURT edit

	if(world.time < last_teleport + teleport_cooldown)
		to_chat(user, "<span class='warning'>[src] is recharging power. Please wait [DisplayTimeText(last_teleport + teleport_cooldown - world.time)].</span>")
		return

	if(teleporting)
		to_chat(user, "<span class='warning'>[src] is charging up. Please wait.</span>")
		return

	if(target_pad.teleporting)
		to_chat(user, "<span class='warning'>Target pad is busy. Please wait.</span>")
		return

	if(target_pad.machine_stat & NOPOWER)
		to_chat(user, "<span class='warning'>Target pad is not responding to ping.</span>")
		return
	add_fingerprint(user)
	doteleport(user, target_pad)

/obj/machinery/quantumpad/proc/sparks()
	var/datum/effect_system/spark_spread/quantum/s = new
	s.set_up(5, 1, get_turf(src))
	s.start()

/obj/machinery/quantumpad/attack_ghost(mob/dead/observer/ghost)
	if(!linked_pad && map_pad_link_id)
		initMappedLink()
	if(linked_pad)
		ghost.forceMove(get_turf(linked_pad))
		return TRUE // Don't call parent - prevents attack_ai and ui_interact, so no teleport effect for ghosts
	return ..()

#define TELEPORT_SOMETHING(what_teleport) do_teleport(what_teleport, get_turf(target_pad),null,TRUE,null,null,null,null,TRUE, channel = TELEPORT_CHANNEL_QUANTUM)

/obj/machinery/quantumpad/proc/doteleport(mob/user, obj/machinery/quantumpad/target_pad = linked_pad)
	if(!target_pad)
		return
	playsound(get_turf(src), 'sound/weapons/flash.ogg', 25, TRUE)
	teleporting = TRUE

	spawn(teleport_speed)
		if(!src || QDELETED(src))
			teleporting = FALSE
			return
		if(machine_stat & NOPOWER)
			to_chat(user, "<span class='warning'>[src] is unpowered!</span>")
			teleporting = FALSE
			return
		if(!target_pad || QDELETED(target_pad) || target_pad.machine_stat & NOPOWER)
			to_chat(user, "<span class='warning'>Linked pad is not responding to ping. Teleport aborted.</span>")
			teleporting = FALSE
			return

		teleporting = FALSE
		last_teleport = world.time

		// use a lot of power
		use_power(10000 / power_efficiency)
		sparks()
		target_pad.sparks()

		flick("qpad-beam", src)
		playsound(get_turf(src), 'sound/weapons/emitter2.ogg', 25, TRUE)
		flick("qpad-beam", target_pad)
		playsound(get_turf(target_pad), 'sound/weapons/emitter2.ogg', 25, TRUE)
		var/list/ignored_atoms = list()
		for(var/atom/movable/ROI in get_turf(src))
			if(QDELETED(ROI) || (ROI in ignored_atoms))
				continue //sleeps in CHECK_TICK

			var/mob/living/L = (isliving(ROI) && ROI) || null

			// if is anchored, don't let through
			if(ROI.anchored)
				//only TP living mobs buckled to non anchored items
				if(L?.buckled && L.buckled.anchored)
					continue
				//Don't TP camera mobs
				else if(!isobserver(ROI))
					continue

			if(L)
				if(L?.buckled && isliving(L.buckled))
					continue
				if(LAZYLEN(L.buckled_mobs))
					var/datum/component/riding/human/riding_datum_human = L.GetComponent(/datum/component/riding/human)
					var/list/buckl_mobs = list()
					for(var/mob/living/I in L.buckled_mobs)
						buckl_mobs += I
						ignored_atoms += I
						TELEPORT_SOMETHING(I)
					L.unbuckle_all_mobs(TRUE)
					TELEPORT_SOMETHING(L)
					for(var/mob/living/buckled_mob in buckl_mobs)
						if(riding_datum_human && ishuman(L))
							var/mob/living/carbon/human/H = L
							H.buckle_mob(buckled_mob, TRUE, TRUE, buckle_type = riding_datum_human.buckle_type, auto_by_type = TRUE)
						else
							L.buckle_mob(buckled_mob, TRUE, TRUE)
					continue

			TELEPORT_SOMETHING(ROI)
			CHECK_TICK

#undef TELEPORT_SOMETHING

/obj/machinery/quantumpad/proc/initMappedLink()
	. = FALSE
	var/obj/machinery/quantumpad/link = mapped_quantum_pads[map_pad_link_id]
	if(link)
		set_linked_pad(link)
		. = TRUE

/obj/item/paper/guides/quantumpad
	name = "Quantum Pad For Dummies"
	default_raw_text = "<center><b>Dummies Guide To Quantum Pads</b></center><br><br><center>Do you hate the concept of having to use your legs, let alone <i>walk</i> to places? Well, with the Quantum Pad (tm), never again will the fear of cardio keep you from going places!<br><br><c><b>How to set up your Quantum Pad(tm)</b></center><br><br>1.Unscrew the Quantum Pad(tm) you wish to link.<br>2. Use your multi-tool to cache the buffer of the Quantum Pad(tm) you wish to link.<br>3. Apply the multi-tool to the secondary Quantum Pad(tm) you wish to link to the first Quantum Pad(tm)<br><br><center>If you followed these instructions carefully, your Quantum Pad(tm) should now be properly linked together for near-instant movement across the station! Bear in mind that this is technically a one-way teleport, so you'll need to do the same process with the secondary pad to the first one if you wish to travel between both.</center>"
