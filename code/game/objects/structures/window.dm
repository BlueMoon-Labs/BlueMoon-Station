/proc/do_electrochromatic_toggle(new_status, id)
	var/list/linked = GLOB.electrochromatic_window_lookup["[id]"]
	if(!linked)
		return
	for(var/obj/structure/window/window_trim in linked)
		new_status ? window_trim.electrochromatic_dim() : window_trim.electrochromatic_off()
	for(var/obj/machinery/door/window/interior_trim in linked)
		new_status ? interior_trim.electrochromatic_dim() : interior_trim.electrochromatic_off()
	for(var/obj/structure/curtain_static/glass/gl_curtain in linked)
		new_status ? gl_curtain.electrochromatic_dim() : gl_curtain.electrochromatic_off()
	for(var/obj/machinery/door/airlock/gl_airlock in linked)
		if(gl_airlock.glass)
			new_status ? gl_airlock.electrochromatic_dim() : gl_airlock.electrochromatic_off()

/obj/structure/window
	name = "window"
	desc = "A window."
	icon_state = "window"
	density = TRUE
	layer = ABOVE_OBJ_LAYER //Just above doors
	pressure_resistance = 4*ONE_ATMOSPHERE
	anchored = TRUE //initially is 0 for tile smoothing
	max_integrity = 25
	pass_flags_self = PASSGLASS
	var/ini_dir = null
	var/state = WINDOW_OUT_OF_FRAME
	var/reinf = FALSE
	var/extra_reinforced = FALSE
	var/heat_resistance = 800
	var/decon_speed = 30
	var/wtype = "glass"
	var/fulltile = FALSE
	var/obj/item/stack/sheet/glass_type = /obj/item/stack/sheet/glass
	var/glass_amount = 1
	can_be_unanchored = TRUE
	resistance_flags = ACID_PROOF
	armor_type = /datum/armor/fire80_acid100
	CanAtmosPass = ATMOS_PASS_PROC
	var/real_explosion_block	//ignore this, just use explosion_block
	var/breaksound = "shatter"
	var/hitsound = 'sound/effects/Glasshit.ogg'
	rad_insulation = RAD_VERY_LIGHT_INSULATION
	rad_flags = RAD_PROTECT_CONTENTS
	obj_flags = CAN_BE_HIT | BLOCKS_CONSTRUCTION_DIR | IGNORE_DENSITY //BLUEMOON ADD
	flags_1 = ON_BORDER_1|DEFAULT_RICOCHET_1
	flags_ricochet =  RICOCHET_HARD
	ricochet_chance_mod = 0.4
	attack_hand_speed = CLICK_CD_MELEE
	attack_hand_is_action = TRUE

	explosion_flags = EXPLOSION_FLAG_HARD_OBSTACLE
	wave_explosion_block = EXPLOSION_BLOCK_WINDOW
	wave_explosion_multiply = EXPLOSION_DAMPEN_WINDOW

	/// Electrochromatic status
	var/electrochromatic_status = NOT_ELECTROCHROMATIC
	/// Electrochromatic ID. Set the first character to ! to replace with a SSmapping generated pseudorandom obfuscated ID for mapping purposes.
	var/electrochromatic_id
	///Datum that the shard and debris type is pulled from for when the glass is broken.
	var/cleanable_type = /obj/effect/decal/cleanable/glass
	var/datum/material/glass_material_datum = /datum/material/glass
	/// Emergency package installed explicitly by a window spawner or RCD.
	var/airbag_installed = FALSE
	/// Prevent two simultaneous Alt-clicks from removing the same package twice.
	var/airbag_disarming = FALSE

/obj/structure/window/examine(mob/user)
	. = ..()
	if(airbag_installed)
		. += span_warning("Мигающий красный индикатор указывает на установленный аирбаг. <b>Alt-клик</b>, чтобы обезвредить и снять его.")
	if(electrochromatic_status != NOT_ELECTROCHROMATIC)
		. += "<span class='notice'>The window has electrochromatic circuitry on it.</span>"
	if(reinf)
		if(anchored && state == WINDOW_SCREWED_TO_FRAME)
			. += "<span class='notice'>The window is <b>screwed</b> to the frame.</span>"
		else if(anchored && state == WINDOW_IN_FRAME)
			. += "<span class='notice'>The window is <i>unscrewed</i> but <b>pried</b> into the frame.</span>"
		else if(anchored && state == WINDOW_OUT_OF_FRAME)
			. += "<span class='notice'>The window is out of the frame, but could be <i>pried</i> in. It is <b>screwed</b> to the floor.</span>"
		else if(!anchored)
			. += "<span class='notice'>The window is <i>unscrewed</i> from the floor, and could be deconstructed by <b>wrenching</b>.</span>"
		switch(state)
			if(PRWINDOW_SECURE)
				if(extra_reinforced)
					. += "It's been screwed in with one way screws, you'd need to <b>heat their solder cover</b> to have any chance of backing them out."
				else
					. += "It's been screwed in with solid screws, you'd need to <b>screw them</b> out to unsecure the window."
			if(PRWINDOW_BOLTS_HEATED)
				. += "The solder cover melts away, and you'll likely be able to <b>unscrew them</b> now."
			if(PRWINDOW_BOLTS_OUT)
				. += "The screws have been removed, revealing a small gap you could fit a <b>prying tool</b> in."
			if(PRWINDOW_POPPED)
				. += "The main plate of the window has popped out of the frame, exposing some bars that look like they can be <b>cut</b>."
			if(PRWINDOW_BARS_CUT)
				. += "The main pane can be easily moved out of the way to reveal some <b>bolts</b> holding the frame in."
	else
		if(anchored)
			. += "<span class='notice'>The window is <b>screwed</b> to the floor.</span>"
		else
			. += "<span class='notice'>The window is <i>unscrewed</i> from the floor, and could be deconstructed by <b>wrenching</b>.</span>"
	// Теплопроводность остекления не видна ничем, и вычислять её приходилось
	// градусником по соседней комнате - строкой осмотра игрок хотя бы знает,
	// чем отгораживаться от печи.
	if(anchored && density)
		if(BlockThermalConductivity())
			. += "<span class='notice'>Стекло <b>не проводит тепло</b>: за ним можно держать раскалённое помещение.</span>"
		else
			. += "<span class='warning'>Стекло <b>проводит тепло</b>: жар из соседнего помещения будет просачиваться сквозь него.</span>"

/obj/structure/window/Initialize(mapload, direct)
	. = ..()
	AddElement(/datum/element/atmos_sensitive, mapload)
	if(direct)
		setDir(direct)

	if(extra_reinforced && anchored)
		state = PRWINDOW_SECURE

	else if(reinf && anchored)
		state = WINDOW_SCREWED_TO_FRAME


	if(mapload && electrochromatic_id && electrochromatic_id[1] == "!")
		electrochromatic_id = SSmapping.get_obfuscated_id(electrochromatic_id)

	ini_dir = dir
	air_update_turf(TRUE)

	if(fulltile)
		setDir()

	//windows only block while reinforced and fulltile, so we'll use the proc
	real_explosion_block = explosion_block
	explosion_block = EXPLOSION_BLOCK_PROC

	if(electrochromatic_status != NOT_ELECTROCHROMATIC)
		var/old = electrochromatic_status
		make_electrochromatic()
		if(old == ELECTROCHROMATIC_DIMMED)
			electrochromatic_dim()

	// BLUEMOON ADD: holiday decorations on mapped fulltile windows.
	if(mapload && fulltile)
		decorate_for_holiday()

/obj/structure/window/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/simple_rotation,ROTATION_ALTCLICK | ROTATION_CLOCKWISE | ROTATION_COUNTERCLOCKWISE | ROTATION_VERBS ,null,CALLBACK(src, PROC_REF(can_be_rotated)),CALLBACK(src, PROC_REF(after_rotation)))

/obj/structure/window/rcd_vals(mob/user, obj/item/construction/rcd/the_rcd)
	switch(the_rcd.mode)
		if(RCD_DECONSTRUCT)
			return list("mode" = RCD_DECONSTRUCT, "delay" = 20, "cost" = 5)
	return FALSE

/obj/structure/window/rcd_act(mob/user, var/obj/item/construction/rcd/the_rcd)
	switch(the_rcd.mode)
		if(RCD_DECONSTRUCT)
			to_chat(user, span_notice("Вы разбираете окно."))
			qdel(src)
			return TRUE
	return FALSE

/obj/structure/window/wave_explosion_damage(power, datum/wave_explosion/explosion)
	return EXPLOSION_POWER_STANDARD_SCALE_WINDOW_DAMAGE(power, explosion.window_shatter_mod)

/obj/structure/window/narsie_act()
	add_atom_colour(NARSIE_WINDOW_COLOUR, FIXED_COLOUR_PRIORITY)

/obj/structure/window/ratvar_act()
	if(!fulltile)
		new/obj/structure/window/reinforced/clockwork(get_turf(src), dir)
	else
		new/obj/structure/window/reinforced/clockwork/fulltile(get_turf(src))
	qdel(src)

/obj/structure/window/singularity_pull(S, current_size)
	..()
	if(current_size >= STAGE_FIVE)
		deconstruct(FALSE)

/obj/structure/window/setDir(direct)
	if(!fulltile)
		..()
	else
		..(FULLTILE_WINDOW_DIR)

/obj/structure/window/CanAllowThrough(atom/movable/mover, turf/target)
	. = ..()
	if(.)
		return
	if(dir == FULLTILE_WINDOW_DIR)
		return FALSE	//full tile window, you can't move into it!
	var/attempted_dir = get_dir(loc, target)
	if(attempted_dir == dir)
		return
	if(istype(mover, /obj/structure/window))
		var/obj/structure/window/W = mover
		if(!valid_window_location(loc, W.ini_dir))
			return FALSE
	else if(istype(mover, /obj/structure/windoor_assembly))
		var/obj/structure/windoor_assembly/W = mover
		if(!valid_window_location(loc, W.ini_dir))
			return FALSE
	else if(istype(mover, /obj/machinery/door/window) && !valid_window_location(loc, mover.dir))
		return FALSE
	else if(attempted_dir != dir)
		return TRUE

/obj/structure/window/CheckExit(atom/movable/O, turf/target)
	if(istype(O) && (O.pass_flags & PASSGLASS))
		return TRUE
	if(get_dir(O.loc, target) == dir)
		return FALSE
	return TRUE

/obj/structure/window/attack_tk(mob/user)
	user.DelayNextAction(CLICK_CD_MELEE)
	user.visible_message("<span class='notice'>Что-то стучится в [src].</span>")
	balloon_alert(user, "Тук-тук!")
	add_fingerprint(user)
	playsound(src, 'sound/effects/Glassknock.ogg', 50, 1)

/obj/structure/window/attack_hulk(mob/living/carbon/human/user, does_attack_animation = 0)
	if(!can_be_reached(user))
		return TRUE
	. = ..()

/obj/structure/window/on_attack_hand(mob/user as mob|obj, act_intent = user.a_intent, unarmed_attack_flags)
	if(!can_be_reached(user))
		return
	if(user.a_intent == INTENT_HARM)
		user.visible_message(span_warning("[user] долбится об [src]!"))
		balloon_alert_to_viewers("СТУК!!!")
		take_damage(20, BRUTE, MELEE, 0)
		var/mob/living/carbon/human/pro_user = user
		pro_user.apply_damage(11, BRUTE, user.active_hand_index == 1 ? BODY_ZONE_L_ARM : BODY_ZONE_R_ARM, wound_bonus = 10)
		playsound(src, 'sound/effects/Glassknock.ogg', 100, 1)
	else
		user.visible_message("[user] стучится в [src].")
		balloon_alert_to_viewers("Тук-тук!")
		playsound(src, 'sound/effects/Glassknock.ogg', 50, 1)
	add_fingerprint(user)

/obj/structure/window/attack_paw(mob/user)
	user.DelayNextAction()
	return attack_hand(user)

/obj/structure/window/attack_generic(mob/user, damage_amount = 0, damage_type = BRUTE, damage_flag = 0, sound_effect = 1)	//used by attack_alien, attack_animal, and attack_slime
	if(!can_be_reached(user))
		return
	..()

/obj/structure/window/attackby(obj/item/I, mob/living/user, params)
	if(!can_be_reached(user))
		return TRUE //skip the afterattack

	add_fingerprint(user)

	if(istype(I, /obj/item/airbag_module))
		var/obj/item/airbag_module/module = I
		if(airbag_installed)
			balloon_alert(user, "Airbag уже установлен")
			return STOP_ATTACK_PROC_CHAIN
		if(module.armed)
			balloon_alert(user, "Airbag уже активирован!")
			return STOP_ATTACK_PROC_CHAIN
		if(!user.transferItemToLoc(module, src))
			return STOP_ATTACK_PROC_CHAIN
		if(!install_airbag())
			user.put_in_hands(module)
			return STOP_ATTACK_PROC_CHAIN
		module.transfer_fingerprints_to(src)
		qdel(module)
		playsound(src, 'sound/machines/click.ogg', 50, TRUE)
		balloon_alert(user, "Airbag установлен")
		return STOP_ATTACK_PROC_CHAIN

	if(I.tool_behaviour == TOOL_WELDER && user.a_intent == INTENT_HELP)
		if(obj_integrity < max_integrity)
			if(!I.tool_start_check(user, amount=0))
				return

			to_chat(user, "<span class='notice'>Вы начинаете чинить [src]...</span>")
			if(I.use_tool(src, user, 40, volume=50))
				obj_integrity = max_integrity
				update_nearby_icons()
				to_chat(user, "<span class='notice'>Вы починили [src].</span>")
		else
			to_chat(user, "<span class='warning'>[src] is already in good condition!</span>")
		return

	if(istype(I, /obj/item/electronics/electrochromatic_kit) && user.a_intent != INTENT_HARM)
		var/obj/item/electronics/electrochromatic_kit/K = I
		if(electrochromatic_status != NOT_ELECTROCHROMATIC)
			to_chat(user, "<span class='warning'>[src] is already electrochromatic!</span>")
			return
		if(anchored)
			to_chat(user, "<span class='warning'>[src] must not be attached to the floor!</span>")
			return
		if(!K.id)
			to_chat(user, "<span class='warning'>[K] has no ID set!</span>")
			return
		if(!user.temporarilyRemoveItemFromInventory(K))
			to_chat(user, "<span class='warning'>[K] is stuck to your hand!</span>")
			return
		user.visible_message("<span class='notice'>[user] upgrades [src] with [I].</span>", "<span class='notice'>You upgrade [src] with [I].</span>")
		make_electrochromatic(K.id)
		qdel(K)

	if(!(flags_1 & NODECONSTRUCT_1) && !(state >= PRWINDOW_FRAME_BOLTED))
		if(I.tool_behaviour == TOOL_SCREWDRIVER)
			I.play_tool_sound(src, 75)
			if(state == WINDOW_SCREWED_TO_FRAME || state == WINDOW_IN_FRAME && anchored)
				to_chat(user, "<span class='notice'>You begin to [state == WINDOW_SCREWED_TO_FRAME ? "unscrew the window from":"screw the window to"] the frame...</span>")
				if(I.use_tool(src, user, decon_speed, extra_checks = CALLBACK(src, PROC_REF(check_state_and_anchored), state, anchored)))
					if(extra_reinforced && state == WINDOW_IN_FRAME)
						state = PRWINDOW_SECURE
					else
						state = (state == WINDOW_IN_FRAME ? WINDOW_SCREWED_TO_FRAME : WINDOW_IN_FRAME)
					to_chat(user, "<span class='notice'>You [state == WINDOW_IN_FRAME ? "unfasten the window from":"fasten the window to"] the frame.</span>")
			else if(state == WINDOW_OUT_OF_FRAME)
				to_chat(user, "<span class='notice'>You begin to [anchored ? "unscrew the frame from":"screw the frame to"] the floor...</span>")
				if(I.use_tool(src, user, decon_speed, extra_checks = CALLBACK(src, PROC_REF(check_state_and_anchored), state, anchored)))
					setAnchored(!anchored)
					to_chat(user, "<span class='notice'>You [anchored ? "fasten the frame to":"unfasten the frame from"] the floor.</span>")
			return


		else if(I.tool_behaviour == TOOL_CROWBAR && reinf && (state == WINDOW_OUT_OF_FRAME || state == WINDOW_IN_FRAME) && anchored)
			to_chat(user, "<span class='notice'>You begin to lever the window [state == WINDOW_OUT_OF_FRAME ? "into":"out of"] the frame...</span>")
			I.play_tool_sound(src, 75)
			if(I.use_tool(src, user, decon_speed, extra_checks = CALLBACK(src, PROC_REF(check_state_and_anchored), state, anchored)))
				state = (state == WINDOW_OUT_OF_FRAME ? WINDOW_IN_FRAME : WINDOW_OUT_OF_FRAME)
				to_chat(user, "<span class='notice'>You pry the window [state == WINDOW_IN_FRAME ? "into":"out of"] the frame.</span>")
			return

		else if(I.tool_behaviour == TOOL_WRENCH && !anchored)
			I.play_tool_sound(src, 75)
			to_chat(user, "<span class='notice'> You begin to disassemble [src]...</span>")
			if(I.use_tool(src, user, decon_speed, extra_checks = CALLBACK(src, PROC_REF(check_state_and_anchored), state, anchored)))
				var/obj/item/stack/sheet/G = new glass_type(user.loc, glass_amount)
				G.add_fingerprint(user)
				playsound(src, 'sound/items/Deconstruct.ogg', 50, 1)
				to_chat(user, "<span class='notice'>You successfully disassemble [src].</span>")
				qdel(src)
			return
	if(!reinf || !anchored)
		return ..()
	switch(state)
		if(PRWINDOW_SECURE)
			if(extra_reinforced)
				if(I.tool_behaviour == TOOL_WELDER && user.a_intent == INTENT_HARM)
					user.visible_message("<span class='notice'>[user] holds \the [I] to the security screws on \the [src]...</span>",
											"<span class='notice'>You begin heating the security screws on \the [src]...</span>")
					if(I.use_tool(src, user, 180, volume = 100))
						to_chat(user, "<span class='notice'>The security bolts are glowing white hot and look ready to be removed.</span>")
						state = PRWINDOW_BOLTS_HEATED
						addtimer(CALLBACK(src, PROC_REF(cool_bolts)), 300)
					return
			else
				if(I.tool_behaviour == TOOL_SCREWDRIVER)
					user.visible_message("<span class='notice'>[user] digs into the screws and starts removing them...</span>",
										"<span class='notice'>You dig into the screws hard and they start turning...</span>")
					if(I.use_tool(src, user, 80, volume = 50))
						state = PRWINDOW_BOLTS_OUT
						to_chat(user, "<span class='notice'>The screws come out, and a gap forms around the edge of the pane.</span>")
					return
		if(PRWINDOW_BOLTS_HEATED)
			if(I.tool_behaviour == TOOL_SCREWDRIVER)
				user.visible_message("<span class='notice'>[user] digs into the security screws and starts removing them...</span>",
										"<span class='notice'>You dig into the screws hard and they start turning...</span>")
				if(I.use_tool(src, user, 80, volume = 50))
					state = PRWINDOW_BOLTS_OUT
					to_chat(user, "<span class='notice'>The screws come out, and a gap forms around the edge of the pane.</span>")
				return
		if(PRWINDOW_BOLTS_OUT)
			if(I.tool_behaviour == TOOL_CROWBAR)
				user.visible_message("<span class='notice'>[user] wedges \the [I] into the gap in the frame and starts prying...</span>",
										"<span class='notice'>You wedge \the [I] into the gap in the frame and start prying...</span>")
				if(I.use_tool(src, user, 50, volume = 50))
					state = PRWINDOW_POPPED
					to_chat(user, "<span class='notice'>The panel pops out of the frame, exposing some thin metal bars that looks like they can be cut.</span>")
				return
		if(PRWINDOW_POPPED)
			if(I.tool_behaviour == TOOL_WIRECUTTER)
				user.visible_message("<span class='notice'>[user] starts cutting the exposed bars on \the [src]...</span>",
										"<span class='notice'>You start cutting the exposed bars on \the [src]</span>")
				if(I.use_tool(src, user, 30, volume = 50))
					state = PRWINDOW_BARS_CUT
					to_chat(user, "<span class='notice'>The panels falls out of the way exposing the frame bolts.</span>")
				return
		if(PRWINDOW_BARS_CUT)
			if(I.tool_behaviour == TOOL_WRENCH)
				user.visible_message("<span class='notice'>[user] starts unfastening \the [src] from the frame...</span>",
					"<span class='notice'>You start unfastening the bolts from the frame...</span>")
				if(I.use_tool(src, user, 50, volume = 50))
					to_chat(user, "<span class='notice'>You unscrew the bolts from the frame and the window pops loose.</span>")
					state = WINDOW_OUT_OF_FRAME
					setAnchored(FALSE)
				return
	return ..()

/obj/structure/window/proc/cool_bolts()
	if(state == PRWINDOW_BOLTS_HEATED)
		state = PRWINDOW_SECURE
		visible_message("<span class='notice'>The bolts on \the [src] look like they've cooled off...</span>")

/obj/structure/window/setAnchored(anchorvalue)
	..()
	air_update_turf(TRUE)
	update_nearby_icons()

/obj/structure/window/proc/electrochromatic_dim()
	if(electrochromatic_status == ELECTROCHROMATIC_DIMMED)
		return
	electrochromatic_status = ELECTROCHROMATIC_DIMMED
	var/current = color
	add_atom_colour("#222222", FIXED_COLOUR_PRIORITY)
	var/newcolor = color
	if(color != current)
		color = current
		animate(src, color = newcolor, time = 2)

/obj/structure/window/proc/electrochromatic_off()
	if(electrochromatic_status == ELECTROCHROMATIC_OFF)
		return
	electrochromatic_status = ELECTROCHROMATIC_OFF
	var/current = color
	remove_atom_colour(FIXED_COLOUR_PRIORITY, "#222222")
	var/newcolor = color
	if(color != current)
		color = current
		animate(src, color = newcolor, time = 2)

/obj/structure/window/proc/remove_electrochromatic()
	electrochromatic_off()
	electrochromatic_status = NOT_ELECTROCHROMATIC
	if(!electrochromatic_id)
		return
	var/list/L = GLOB.electrochromatic_window_lookup["[electrochromatic_id]"]
	if(L)
		L -= src
	electrochromatic_id = null

/obj/structure/window/vv_edit_var(var_name, var_value)
	var/check_status
	if(var_name == NAMEOF(src, electrochromatic_id))
		if(electrochromatic_id && GLOB.electrochromatic_window_lookup["[electrochromatic_id]"])
			GLOB.electrochromatic_window_lookup[electrochromatic_id] -= src
	if(var_name == NAMEOF(src, electrochromatic_status))
		check_status = TRUE
	. = ..()		//do this first incase it runtimes.
	if(var_name == NAMEOF(src, electrochromatic_id))
		if((electrochromatic_status != NOT_ELECTROCHROMATIC) && electrochromatic_id)
			LAZYINITLIST(GLOB.electrochromatic_window_lookup[electrochromatic_id])
			GLOB.electrochromatic_window_lookup[electrochromatic_id] += src
	if(check_status)
		if(electrochromatic_status == NOT_ELECTROCHROMATIC)
			remove_electrochromatic()
			return
		else if(electrochromatic_status == ELECTROCHROMATIC_OFF)
			if(!electrochromatic_id)
				return
			else
				make_electrochromatic()
			electrochromatic_off()
			return
		else if(electrochromatic_status == ELECTROCHROMATIC_DIMMED)
			if(!electrochromatic_id)
				return
			else
				make_electrochromatic()
			electrochromatic_dim()
			return
		else
			remove_electrochromatic()

/obj/structure/window/proc/make_electrochromatic(new_id = electrochromatic_id)
	remove_electrochromatic()
	if(!new_id)
		CRASH("Attempted to make electrochromatic with null ID.")
	electrochromatic_id = new_id
	electrochromatic_status = ELECTROCHROMATIC_OFF
	LAZYINITLIST(GLOB.electrochromatic_window_lookup["[electrochromatic_id]"])
	GLOB.electrochromatic_window_lookup[electrochromatic_id] |= src

/obj/structure/window/update_atom_colour()
	. = ..()
	if(electrochromatic_status == ELECTROCHROMATIC_DIMMED || (color && (color_hex2num(color) < 255)))
		set_opacity(TRUE)
	else
		set_opacity(FALSE)

/obj/structure/window/proc/check_state(checked_state)
	if(state == checked_state)
		return TRUE

/obj/structure/window/proc/check_anchored(checked_anchored)
	if(anchored == checked_anchored)
		return TRUE

/obj/structure/window/proc/check_state_and_anchored(checked_state, checked_anchored)
	return check_state(checked_state) && check_anchored(checked_anchored)

/obj/structure/window/proc/can_be_reached(mob/user)
	if(!fulltile)
		if(get_dir(user,src) & dir)
			for(var/obj/O in loc)
				if(!O.CanPass(user, user.loc, 1))
					return FALSE
	return TRUE

/obj/structure/window/take_damage(damage_amount, damage_type = BRUTE, damage_flag = 0, sound_effect = 1)
	. = ..()
	if(.) //received damage
		update_nearby_icons()

/obj/structure/window/play_attack_sound(damage_amount, damage_type = BRUTE, damage_flag = 0)
	switch(damage_type)
		if(BRUTE)
			if(damage_amount)
				playsound(src, hitsound, 75, 1)
			else
				playsound(src, 'sound/weapons/tap.ogg', 50, 1)
		if(BURN)
			playsound(src, 'sound/items/Welder.ogg', 100, 1)

/obj/structure/window/deconstruct(disassembled = TRUE)
	if(QDELETED(src) || in_virtual_safe_zone(src))
		return
	if(!disassembled)
		deploy_window_safety()
	if(!disassembled)
		playsound(src, breaksound, 70, 1)
		if(!(flags_1 & NODECONSTRUCT_1))
			for(var/obj/item/shard/debris in spawnDebris(drop_location()))
				transfer_fingerprints_to(debris) // transfer fingerprints to shards only
	qdel(src)
	update_nearby_icons()

///Spawns shard and debris decal based on the glass_material_datum, spawns rods if window is reinforned and number of shards/rods is determined by the window being fulltile or not.
/obj/structure/window/proc/spawnDebris(location)
	var/datum/material/glass_material_ref = GET_MATERIAL_REF(glass_material_datum)
	var/obj/item/shard_type = glass_material_ref.shard_type
	var/obj/effect/decal/debris_type = glass_material_ref.debris_type
	var/list/dropped_debris = list()
	if(!isnull(shard_type))
		dropped_debris += new shard_type(location)
		if (fulltile)
			dropped_debris += new shard_type(location)
	if(!isnull(debris_type))
		dropped_debris += new debris_type(location)
	if (reinf)
		dropped_debris += new /obj/item/stack/rods(location, (fulltile ? 2 : 1))
	return dropped_debris

/obj/structure/window/proc/can_be_rotated(mob/user,rotation_type)
	if (get_dist(src,user) > 1)
		if (iscarbon(user))
			var/mob/living/carbon/H = user
			if (!(H.dna && H.dna.check_mutation(TK) && tkMaxRangeCheck(src,H)))
				return FALSE
		else
			return FALSE
	if(anchored)
		to_chat(user, "<span class='warning'>[src] cannot be rotated while it is fastened to the floor!</span>")
		return FALSE

	var/target_dir = turn(dir, rotation_type == ROTATION_CLOCKWISE ? -90 : 90)

	if(!valid_window_location(loc, target_dir))
		to_chat(user, "<span class='warning'>[src] cannot be rotated in that direction!</span>")
		return FALSE
	return TRUE

/obj/structure/window/proc/after_rotation(mob/user,rotation_type)
	air_update_turf(TRUE)
	ini_dir = dir
	add_fingerprint(user)

/obj/structure/window/Destroy()
	density = FALSE
	air_update_turf(TRUE)
	update_nearby_icons()
	if(electrochromatic_status != NOT_ELECTROCHROMATIC)
		new /obj/item/electronics/electrochromatic_kit(drop_location())
		// Intentionally not setting the ID so you can't decon one to know all of the IDs.
	remove_electrochromatic()
	return ..()

/obj/structure/window/Move()
	var/turf/T = loc
	. = ..()
	setDir(ini_dir)
	move_update_air(T)

/obj/structure/window/CanAtmosPass(turf/T)
	if(!anchored || !density)
		return TRUE
	return !(FULLTILE_WINDOW_DIR == dir || dir == get_dir(loc, T))

//This proc is used to update the icons of nearby windows.
/obj/structure/window/proc/update_nearby_icons()
	update_icon()
	if(smooth)
		queue_smooth_neighbors(src)

//merges adjacent full-tile windows into one
/obj/structure/window/update_overlays()
	. = ..()
	if(QDELETED(src) || !fulltile)
		return
	var/ratio = obj_integrity / max_integrity
	ratio = CEILING(ratio*4, 1) * 25

	if(smooth)
		queue_smooth(src)

	if(ratio > 75)
		return
	. += mutable_appearance('icons/obj/structures.dmi', "damage[ratio]", -(layer+0.1))

/obj/structure/window/temperature_expose(datum/gas_mixture/air, exposed_temperature, exposed_volume)

	if(exposed_temperature > (T0C + heat_resistance))
		take_damage(round(exposed_volume / 100), BURN, 0, 0)
	..()

// Flameless path: a room hot enough to break glass does it without a hotspot
// ever touching the pane.
/obj/structure/window/should_atmos_process(datum/gas_mixture/exposed_air, exposed_temperature)
	return exposed_temperature > (T0C + heat_resistance)

/obj/structure/window/atmos_expose(datum/gas_mixture/exposed_air, exposed_temperature)
	take_damage(round(exposed_air.return_volume() / 100), BURN, 0, 0)

/obj/structure/window/get_dumping_location(obj/item/storage/source,mob/user)
	return null

/obj/structure/window/CanAStarPass(obj/item/card/id/ID, to_dir, atom/movable/caller)
	if(!density)
		return TRUE
	if((dir == FULLTILE_WINDOW_DIR) || (dir == to_dir))
		return FALSE

	return TRUE

/obj/structure/window/GetExplosionBlock()
	return reinf && fulltile ? real_explosion_block : 0

/obj/structure/window/spawner/east
	dir = EAST

/obj/structure/window/spawner/west
	dir = WEST

/obj/structure/window/spawner/north
	dir = NORTH

/obj/structure/window/unanchored
	anchored = FALSE

/obj/structure/window/reinforced
	name = "reinforced window"
	desc = "A window that is reinforced with metal rods."
	icon_state = "rwindow"
	reinf = TRUE
	heat_resistance = 1600
	armor_type = /datum/armor/structure_window_reinforced
	max_integrity = 50
	explosion_block = 1
	wave_explosion_block = EXPLOSION_BLOCK_REINFORCED_WINDOW
	wave_explosion_multiply = EXPLOSION_DAMPEN_REINFORCED_WINDOW
	glass_type = /obj/item/stack/sheet/rglass
	glass_material_datum = /datum/material/glass
	rad_insulation = RAD_HEAVY_INSULATION
	ricochet_chance_mod = 0.8

/obj/structure/window/reinforced/spawner/east
	dir = EAST

/obj/structure/window/reinforced/spawner/west
	dir = WEST

/obj/structure/window/reinforced/spawner/north
	dir = NORTH

/obj/structure/window/reinforced/unanchored
	anchored = FALSE

/obj/structure/window/plasma
	name = "plasma window"
	desc = "A window made out of a plasma-silicate alloy. It looks insanely tough to break and burn through."
	icon_state = "plasmawindow"
	reinf = FALSE
	heat_resistance = 25000
	armor_type = /datum/armor/window_plasma
	max_integrity = 150
	explosion_block = 1
	wave_explosion_block = EXPLOSION_BLOCK_BOROSILICATE_WINDOW
	wave_explosion_multiply = EXPLOSION_DAMPEN_BOROSILICATE_WINDOW
	glass_type = /obj/item/stack/sheet/plasmaglass
	cleanable_type = /obj/effect/decal/cleanable/glass/plasma
	glass_material_datum = /datum/material/alloy/plasmaglass
	rad_insulation = RAD_NO_INSULATION

// Плазменное стекло держит тепло: неармированное обычное гоняет его
// коэффициентом окна (0.1), армированное цельное - нет (см. ниже), а плазма
// при этом ещё и пожар достойно держит. Раньше теплоизоляцию давала только
// армированная плазма, теперь весь сплав - у него и heat_resistance 25000.
// Гейт по density: разбитое окно снимает печать сразу (Destroy() гасит density
// и просит пересчёт соседства), иначе она пережила бы саму панель до следующего
// стороннего апдейта турфа.
/obj/structure/window/plasma/BlockThermalConductivity()
	// fulltile обязателен. BlockThermalConductivity() направления не принимает, а
	// LINDA_system зовёт её внутри цикла по сторонам без всякой фильтрации - то
	// есть печать выходит КРУГОВОЙ. Газ же у окна directional: CanAtmosPass()
	// пропускает три стороны из четырёх. Одна панель в дверном проёме иначе
	// перекрывала бы тепло со всех сторон, продолжая пропускать воздух с трёх, -
	// на мастере ровно это делала армированная плазма своим безусловным TRUE.
	return anchored && density && fulltile

/obj/structure/window/plasma/spawner/east
	dir = EAST

/obj/structure/window/plasma/spawner/west
	dir = WEST

/obj/structure/window/plasma/spawner/north
	dir = NORTH

/obj/structure/window/plasma/unanchored
	anchored = FALSE

/obj/structure/window/plasma/reinforced
	name = "reinforced plasma window"
	desc = "A window made out of a plasma-silicate alloy and a rod matrix. It looks hopelessly tough to break and is most likely nigh fireproof."
	icon_state = "plasmarwindow"
	reinf = TRUE
	extra_reinforced = TRUE
	heat_resistance = 50000
	armor_type = /datum/armor/plasma_window_reinforced
	max_integrity = 500
	explosion_block = 2
	wave_explosion_block = EXPLOSION_BLOCK_EXTREME
	wave_explosion_multiply = EXPLOSION_BLOCK_EXTREME
	glass_type = /obj/item/stack/sheet/plasmarglass
	glass_material_datum = /datum/material/alloy/plasmaglass

/obj/structure/window/plasma/reinforced/spawner/east
	dir = EAST

/obj/structure/window/plasma/reinforced/spawner/west
	dir = WEST

/obj/structure/window/plasma/reinforced/spawner/north
	dir = NORTH

/obj/structure/window/plasma/reinforced/unanchored
	anchored = FALSE

/obj/structure/window/reinforced/tinted
	name = "tinted window"
	icon_state = "twindow"
	opacity = 1
/obj/structure/window/reinforced/tinted/frosted
	name = "frosted window"
	icon_state = "fwindow"

/* Full Tile Windows (more obj_integrity) */

/obj/structure/window/fulltile
	icon = 'icons/obj/smooth_structures/window.dmi'
	icon_state = "window"
	dir = FULLTILE_WINDOW_DIR
	max_integrity = 50
	fulltile = TRUE
	shadow_weight = 0.1
	flags_1 = PREVENT_CLICK_UNDER_1
	obj_flags = CAN_BE_HIT //BLUEMOON ADD
	smooth = SMOOTH_TRUE
	canSmoothWith = list(
		/turf/closed/wall,
		/turf/closed/wall/r_wall,
		/turf/closed/wall/mineral/silver,
		/obj/structure/falsewall,
		/obj/structure/falsewall/brass,
		/obj/structure/falsewall/reinforced,
		/turf/closed/wall/rust,
		/turf/closed/wall/r_wall/rust,
		/turf/closed/wall/clockwork,
		/turf/closed/indestructible/riveted,
		/obj/structure/window/fulltile,
		/obj/structure/window/reinforced/fulltile,
		/obj/structure/window/reinforced/tinted/fulltile,
		/obj/structure/window/plasma/fulltile,
		/obj/structure/window/plasma/reinforced/fulltile
		)
	glass_amount = 2

/obj/structure/window/fulltile/unanchored
	anchored = FALSE

/obj/structure/window/plasma/fulltile
	icon = 'icons/obj/smooth_structures/plasma_window.dmi'
	icon_state = "plasmawindow"
	dir = FULLTILE_WINDOW_DIR
	max_integrity = 300
	fulltile = TRUE
	flags_1 = PREVENT_CLICK_UNDER_1
	smooth = SMOOTH_TRUE
	canSmoothWith = list(
		/turf/closed/wall,
		/turf/closed/wall/r_wall,
		/obj/structure/falsewall,
		/obj/structure/falsewall/brass,
		/obj/structure/falsewall/reinforced,
		/turf/closed/wall/rust,
		/turf/closed/wall/r_wall/rust,
		/turf/closed/wall/clockwork,
		/turf/closed/indestructible/riveted,
		/obj/structure/window/fulltile,
		/obj/structure/window/reinforced/fulltile,
		/obj/structure/window/reinforced/tinted/fulltile,
		/obj/structure/window/plasma/fulltile,
		/obj/structure/window/plasma/reinforced/fulltile
		)
	glass_amount = 2

/obj/structure/window/plasma/fulltile/unanchored
	anchored = FALSE

/obj/structure/window/plasma/reinforced/fulltile
	icon = 'icons/obj/smooth_structures/rplasma_window.dmi'
	icon_state = "rplasmawindow"
	dir = FULLTILE_WINDOW_DIR
	max_integrity = 1000
	fulltile = TRUE
	flags_1 = PREVENT_CLICK_UNDER_1
	smooth = SMOOTH_TRUE
	// BLUEMOON ADD - фикс соединения со стенами
	canSmoothWith = list(
		/turf/closed/wall,
		/turf/closed/wall/r_wall,
		/obj/structure/falsewall,
		/obj/structure/falsewall/brass,
		/obj/structure/falsewall/reinforced,
		/turf/closed/wall/rust,
		/turf/closed/wall/r_wall/rust,
		/turf/closed/wall/clockwork,
		/turf/closed/indestructible/riveted,
		/obj/structure/window/fulltile,
		/obj/structure/window/reinforced/fulltile,
		/obj/structure/window/reinforced/tinted/fulltile,
		/obj/structure/window/plasma/fulltile,
		/obj/structure/window/plasma/reinforced/fulltile
		)
	// BLUEMOON ADD END
	glass_amount = 2

/obj/structure/window/plasma/reinforced/fulltile/unanchored
	anchored = FALSE

/obj/structure/window/reinforced/fulltile
	icon = 'icons/obj/smooth_structures/reinforced_window.dmi'
	icon_state = "r_window"
	dir = FULLTILE_WINDOW_DIR
	max_integrity = 100
	fulltile = TRUE
	flags_1 = PREVENT_CLICK_UNDER_1
	smooth = SMOOTH_TRUE
	canSmoothWith = list(
		/turf/closed/wall,
		/turf/closed/wall/r_wall,
		/turf/closed/wall/rust,
		/turf/closed/wall/r_wall/rust,
		/turf/closed/wall/clockwork,
		/turf/closed/indestructible/riveted,
		/obj/structure/falsewall,
		/obj/structure/falsewall/brass,
		/obj/structure/falsewall/reinforced,
		/obj/structure/window/fulltile,
		/obj/structure/window/reinforced/fulltile,
		/obj/structure/window/reinforced/tinted/fulltile,
		/obj/structure/window/plasma/fulltile,
		/obj/structure/window/plasma/reinforced/fulltile,
		/obj/structure/window/reinforced/fulltile/indestructable
		)
	level = 3
	glass_amount = 2

// Штатное остекление станций, в том числе IceMoon. Держать газ оно обязано
// ещё и держать тепло: иначе планетарная атмосфера в 150 K вытягивает тепло
// прямо через окна жилых отсеков. Гейт по anchored/density/fulltile снимает
// печать сразу при разбитом или демонтированном окне.
/obj/structure/window/reinforced/fulltile/BlockThermalConductivity()
	return anchored && density && fulltile

/obj/structure/window/reinforced/fulltile/unanchored
	anchored = FALSE

/obj/structure/window/proc/install_airbag()
	if(airbag_installed || QDELETED(src))
		return FALSE
	qdel(GetComponent(/datum/component/simple_rotation))
	airbag_installed = TRUE
	return TRUE

// Огонь и кислота могут обойти deconstruct(), поэтому защита срабатывает до родителя.
/obj/structure/window/obj_destruction(damage_flag)
	deploy_window_safety()
	return ..()

/obj/structure/window/proc/deploy_window_safety()
	if(!isturf(loc))
		return
	// Окно уже разбивается: проверяем перепад через открывшийся проём,
	// учитывая реальные атмосферные соединения и остальные преграды.
	density = FALSE
	for(var/obj/machinery/door/firedoor/firelock in loc)
		if(!firelock.density && firelock.is_holding_pressure(include_open = TRUE))
			firelock.emergency_pressure_stop()
	deploy_airbag()

/obj/structure/window/proc/deploy_airbag()
	if(!airbag_installed || !isturf(loc))
		return
	airbag_installed = FALSE
	new /obj/item/airbag_module/immediate_arm(get_turf(src))

/obj/structure/window/AltClick(mob/user)
	if(!airbag_installed)
		return ..()
	if(airbag_disarming || !isliving(user) || !user.canUseTopic(src, BE_CLOSE, FALSE, TRUE, FALSE))
		return
	airbag_disarming = TRUE
	balloon_alert(user, "Обезвреживание airbag...")
	if(!do_after(user, 3 SECONDS, target = src))
		airbag_disarming = FALSE
		return TRUE
	if(QDELETED(src))
		return TRUE
	airbag_disarming = FALSE
	if(!airbag_installed)
		return TRUE
	airbag_installed = FALSE
	add_fingerprint(user)
	var/obj/item/airbag_module/module = new(drop_location())
	transfer_fingerprints_to(module)
	user.put_in_hands(module)
	balloon_alert(user, "Airbag снят")
	return TRUE

/obj/structure/window/reinforced/tinted/fulltile
	icon = 'icons/obj/smooth_structures/tinted_window.dmi'
	icon_state = "tinted_window"
	dir = FULLTILE_WINDOW_DIR
	fulltile = TRUE
	flags_1 = PREVENT_CLICK_UNDER_1
	smooth = SMOOTH_TRUE
	canSmoothWith = list(
		/turf/closed/wall,
		/turf/closed/wall/r_wall,
		/obj/structure/falsewall,
		/obj/structure/falsewall/brass,
		/obj/structure/falsewall/reinforced,
		/turf/closed/wall/rust,
		/turf/closed/wall/r_wall/rust,
		/turf/closed/wall/clockwork,
		/turf/closed/wall/r_wall/syndicate,
		/turf/closed/wall/r_wall/syndicate/nodiagonal,
		/turf/closed/indestructible/riveted,
		/obj/structure/window/fulltile,
		/obj/structure/window/reinforced/fulltile,
		/obj/structure/window/reinforced/tinted/fulltile,
		/obj/structure/window/plasma/fulltile,
		/obj/structure/window/plasma/reinforced/fulltile
		)
	level = 3
	glass_amount = 2

/obj/structure/window/reinforced/fulltile/ice
	icon = 'icons/obj/smooth_structures/rice_window.dmi'
	icon_state = "ice_window"
	max_integrity = 150
	canSmoothWith = list(
		/turf/closed/wall,
		/turf/closed/wall/r_wall,
		/turf/closed/wall/rust,
		/turf/closed/wall/r_wall/rust,
		/turf/closed/wall/clockwork,
		/turf/closed/indestructible/riveted,
		/obj/structure/falsewall,
		/obj/structure/falsewall/brass,
		/obj/structure/falsewall/reinforced,
		/obj/structure/window/fulltile,
		/obj/structure/window/reinforced/fulltile,
		/obj/structure/window/reinforced/fulltile/ice,
		/obj/structure/window/reinforced/tinted/fulltile,
		/obj/structure/window/plasma/fulltile,
		/obj/structure/window/plasma/reinforced/fulltile
		)
	level = 3
	glass_amount = 2

/obj/structure/window/shuttle
	name = "shuttle window"
	desc = "A reinforced, air-locked pod window."
	icon = 'icons/obj/smooth_structures/shuttle_window.dmi'
	icon_state = "shuttle_window"
	dir = FULLTILE_WINDOW_DIR
	max_integrity = 100
	wtype = "shuttle"
	fulltile = TRUE
	flags_1 = PREVENT_CLICK_UNDER_1
	reinf = TRUE
	heat_resistance = 1600
	armor_type = /datum/armor/plastitanium_and_shuttle
	smooth = SMOOTH_MORE|SMOOTH_TRUE
	canSmoothWith = list(/turf/closed/wall/mineral/titanium, /obj/machinery/door/airlock/shuttle, /obj/machinery/door/airlock, /obj/structure/window/shuttle, /obj/structure/shuttle/engine/heater, /obj/structure/falsewall/titanium, /turf/closed/indestructible/riveted)
	explosion_block = 3
	level = 3
	glass_type = /obj/item/stack/sheet/titaniumglass
	cleanable_type = /obj/effect/decal/cleanable/glass/titanium
	glass_material_datum = /datum/material/alloy/titaniumglass
	glass_amount = 2
	ricochet_chance_mod = 0.9

// Корпусное остекление шаттлов и синдикатских баз - цельный лист в обшивке, а
// не перегородка: держать за собой вакуум и не держать тепло оно не может.
/obj/structure/window/shuttle/BlockThermalConductivity()
	return anchored && density

/obj/structure/window/shuttle/narsie_act()
	add_atom_colour("#3C3434", FIXED_COLOUR_PRIORITY)

/obj/structure/window/shuttle/tinted
	opacity = TRUE

/obj/structure/window/shuttle/unanchored
	anchored = FALSE

/obj/structure/window/plastitanium
	name = "plastitanium window"
	desc = "An evil looking window of plasma and titanium."
	icon = 'icons/obj/smooth_structures/plastitanium_window.dmi'
	icon_state = "plastitanium_window"
	dir = FULLTILE_WINDOW_DIR
	max_integrity = 100
	wtype = "shuttle"
	fulltile = TRUE
	flags_1 = PREVENT_CLICK_UNDER_1
	reinf = TRUE
	extra_reinforced = TRUE
	heat_resistance = 1600
	armor_type = /datum/armor/plastitanium_and_shuttle
	smooth = SMOOTH_MORE|SMOOTH_TRUE
	canSmoothWith = list(/turf/closed/wall/r_wall/syndicate, /turf/closed/wall/r_wall/r_plastitanium, /turf/closed/wall/mineral/plastitanium, /obj/structure/window/plastitanium, /obj/structure/shuttle/engine, /obj/structure/falsewall/plastitanium, /turf/closed/indestructible/riveted)
	explosion_block = 3
	level = 3
	glass_type = /obj/item/stack/sheet/plastitaniumglass
	cleanable_type = /obj/effect/decal/cleanable/glass/plastitanium
	glass_material_datum = /datum/material/alloy/plastitaniumglass
	glass_amount = 2

/obj/structure/window/plastitanium/BlockThermalConductivity()
	return anchored && density

/obj/structure/window/plastitanium/unanchored
	anchored = FALSE

//pirate ship windows
/obj/structure/window/plastitanium/pirate
	desc = "Yarr this window be explosion proof!"
	explosion_block = 30

/obj/structure/window/plastitanium/pirate/unanchored
	anchored = FALSE

/obj/structure/window/reinforced/clockwork
	name = "brass window"
	desc = "A paper-thin pane of translucent yet reinforced brass."
	icon = 'icons/obj/smooth_structures/clockwork_window.dmi'
	icon_state = "clockwork_window_single"
	resistance_flags = FIRE_PROOF | ACID_PROOF
	max_integrity = 80
	armor_type = /datum/armor/window_clockwork
	explosion_block = 2 //fancy AND hard to destroy. the most useful combination.
	wave_explosion_block = EXPLOSION_BLOCK_BOROSILICATE_WINDOW
	wave_explosion_multiply = EXPLOSION_DAMPEN_BOROSILICATE_WINDOW
	decon_speed = 40
	extra_reinforced = TRUE
	glass_type = /obj/item/stack/tile/brass
	glass_amount = 1
	reinf = FALSE
	var/made_glow = FALSE

/obj/structure/window/reinforced/clockwork/Initialize(mapload, direct)
	. = ..()
	change_construction_value(fulltile ? 2 : 1)

/obj/structure/window/reinforced/clockwork/spawnDebris(location)
	. = list()
	var/gearcount = fulltile ? 4 : 2
	for(var/i in 1 to gearcount)
		. += new /obj/item/clockwork/alloy_shards/medium/gear_bit(location)

/obj/structure/window/reinforced/clockwork/setDir(direct)
	if(!made_glow)
		var/obj/effect/E = new /obj/effect/temp_visual/ratvar/window/single(get_turf(src))
		E.setDir(direct)
		made_glow = TRUE
	..()

/obj/structure/window/reinforced/clockwork/Destroy()
	change_construction_value(fulltile ? -2 : -1)
	return ..()

/obj/structure/window/reinforced/clockwork/ratvar_act()
	if(GLOB.ratvar_awakens)
		obj_integrity = max_integrity
		update_icon()

/obj/structure/window/reinforced/clockwork/narsie_act()
	take_damage(rand(25, 75), BRUTE)
	if(!QDELETED(src))
		var/previouscolor = color
		color = "#960000"
		animate(src, color = previouscolor, time = 8)
		addtimer(CALLBACK(src, TYPE_PROC_REF(/atom, update_atom_colour)), 8)

/obj/structure/window/reinforced/clockwork/unanchored
	anchored = FALSE

/obj/structure/window/reinforced/clockwork/fulltile
	icon_state = "clockwork_window"
	smooth = SMOOTH_TRUE
	canSmoothWith = list(/obj/structure/window/reinforced/clockwork/fulltile, /turf/closed/indestructible/riveted)
	fulltile = TRUE
	flags_1 = PREVENT_CLICK_UNDER_1
	dir = FULLTILE_WINDOW_DIR
	max_integrity = 120
	level = 3
	glass_amount = 2

/obj/structure/window/reinforced/clockwork/Initialize(mapload, direct)
	made_glow = TRUE
	new /obj/effect/temp_visual/ratvar/window(get_turf(src))
	return ..()


/obj/structure/window/reinforced/clockwork/fulltile/unanchored
	anchored = FALSE

/obj/structure/window/paperframe
	armor_type = /datum/armor/none
	name = "paper frame"
	desc = "A fragile separator made of thin wood and paper."
	icon = 'icons/obj/smooth_structures/paperframes.dmi'
	icon_state = "frame"
	dir = FULLTILE_WINDOW_DIR
	opacity = TRUE
	max_integrity = 15
	fulltile = TRUE
	flags_1 = PREVENT_CLICK_UNDER_1
	smooth = SMOOTH_TRUE
	canSmoothWith = list(/obj/structure/window/paperframe, /obj/structure/mineral_door/paperframe, /turf/closed/indestructible/riveted)
	glass_amount = 2
	glass_type = /obj/item/stack/sheet/paperframes
	heat_resistance = 233
	decon_speed = 10
	CanAtmosPass = ATMOS_PASS_YES
	resistance_flags = FLAMMABLE
	breaksound = 'sound/items/poster_ripped.ogg'
	hitsound = 'sound/weapons/slashmiss.ogg'
	var/static/mutable_appearance/torn = mutable_appearance('icons/obj/smooth_structures/paperframes.dmi',icon_state = "torn", layer = ABOVE_OBJ_LAYER - 0.1)
	var/static/mutable_appearance/paper = mutable_appearance('icons/obj/smooth_structures/paperframes.dmi',icon_state = "paper", layer = ABOVE_OBJ_LAYER - 0.1)

/obj/structure/window/paperframe/Initialize(mapload)
	. = ..()
	update_icon()

/obj/structure/window/paperframe/spawnDebris(location)
	. = list(new /obj/item/stack/sheet/mineral/wood(location))
	for (var/i in 1 to rand(1,4))
		. += new /obj/item/paper/natural(location)

/obj/structure/window/paperframe/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	add_fingerprint(user)
	if(user.a_intent != INTENT_HARM)
		user.visible_message("[user] стучится в [src].")
		balloon_alert(user, "Тук-тук!")
		playsound(src, "pageturn", 50, 1)
	else
		take_damage(4,BRUTE,MELEE, 0)
		playsound(src, hitsound, 50, 1)
		if(!QDELETED(src))
			user.visible_message("<span class='danger'>[user] tears a hole in [src].</span>")
			update_icon()

/obj/structure/window/paperframe/update_icon()
	if(obj_integrity < max_integrity)
		cut_overlay(paper)
		add_overlay(torn)
		set_opacity(FALSE)
	else
		cut_overlay(torn)
		add_overlay(paper)
		set_opacity(TRUE)
	queue_smooth(src)

/obj/structure/window/paperframe/attackby(obj/item/W, mob/user)
	if(W.get_temperature())
		fire_act(W.get_temperature())
		return
	if(user.a_intent == INTENT_HARM)
		return ..()
	if(istype(W, /obj/item/paper) && obj_integrity < max_integrity)
		user.visible_message("[user] starts to patch the holes in \the [src].")
		if(do_after(user, 20, target = src))
			obj_integrity = min(obj_integrity+4,max_integrity)
			qdel(W)
			user.visible_message("[user] patches some of the holes in \the [src].")
			if(obj_integrity == max_integrity)
				update_icon()
			return
	..()
	update_icon()

/obj/structure/window/bronze
	name = "brass window"
	desc = "A paper-thin pane of translucent yet reinforced brass. Nevermind, this is just weak bronze!"
	icon = 'icons/obj/smooth_structures/clockwork_window.dmi'
	icon_state = "clockwork_window_single"
	glass_type = /obj/item/stack/tile/bronze

/obj/structure/window/bronze/unanchored
	anchored = FALSE

/obj/structure/window/bronze/fulltile
	icon_state = "clockwork_window"
	canSmoothWith = list(/obj/structure/window/bronze/fulltile, /turf/closed/indestructible/riveted)
	smooth = SMOOTH_TRUE
	fulltile = TRUE
	flags_1 = PREVENT_CLICK_UNDER_1
	dir = FULLTILE_WINDOW_DIR
	max_integrity = 50
	glass_amount = 2

/obj/structure/window/bronze/fulltile/unanchored
	anchored = FALSE

// Window airbags, ported from WhiteMoon (Gandalf2k15; original sprites by TauCeti).
/obj/item/airbag_module
	name = "airbag"
	desc = "Небольшой пакет с пиропатроном. Нажмите им по окну, чтобы установить аирбаг. Либо активируйте его и отойдите: через две секунды он развернёт аварийную мембрану."
	icon = 'modular_bluemoon/icons/obj/structures/inflatable.dmi'
	icon_state = "airbag_safe"
	w_class = WEIGHT_CLASS_SMALL
	max_integrity = 10
	var/detonate_time = 2 SECONDS
	var/drop_type = /obj/structure/inflatable/airbag
	var/immediate_arm = FALSE
	var/armed = FALSE
	var/armed_sound = 'sound/items/airbag_arm.ogg'
	var/bang_sound = 'sound/effects/airbag_bang.ogg'
	var/anchor_timer
	var/detonate_timer

/obj/item/airbag_module/Initialize(mapload)
	. = ..()
	if(immediate_arm)
		anchored = TRUE
		arm()

/obj/item/airbag_module/Destroy()
	if(anchor_timer)
		deltimer(anchor_timer)
		anchor_timer = null
	if(detonate_timer)
		deltimer(detonate_timer)
		detonate_timer = null
	return ..()

/obj/item/airbag_module/update_icon_state()
	. = ..()
	icon_state = "airbag_[armed ? "armed" : "safe"]"

/obj/item/airbag_module/attack_self(mob/user)
	. = ..()
	arm()

/obj/item/airbag_module/proc/arm()
	if(armed || QDELETED(src))
		return FALSE
	armed = TRUE
	balloon_alert_to_viewers("активирован!")
	if(!anchored)
		anchor_timer = addtimer(CALLBACK(src, PROC_REF(deploy_anchor)), 1 SECONDS, TIMER_STOPPABLE)
	detonate_timer = addtimer(CALLBACK(src, PROC_REF(bang)), detonate_time, TIMER_STOPPABLE)
	playsound(src, armed_sound, 50)
	update_icon()
	return TRUE

/obj/item/airbag_module/proc/deploy_anchor()
	if(!isturf(loc) || anchored)
		return
	balloon_alert_to_viewers("якорь развёрнут!")
	anchored = TRUE

/obj/item/airbag_module/proc/bang()
	if(!armed || QDELETED(src))
		return
	armed = FALSE
	var/turf/deployment_turf = get_turf(src)
	if(!deployment_turf)
		qdel(src)
		return
	var/obj/structure/inflatable/created_object = new drop_type(deployment_turf)
	transfer_fingerprints_to(created_object)
	playsound(src, bang_sound, 50, pressure_affected = FALSE)
	do_smoke(range = 1, location = deployment_turf)
	qdel(src)
	return created_object

/obj/item/airbag_module/immediate_arm
	immediate_arm = TRUE

/obj/structure/inflatable/airbag
	name = "window airbag"
	desc = "Аварийная мембрана, закрывающая проём разбитого окна."
	icon_state = "airbag_wall"
	max_integrity = 40
	CanAtmosPass = ATMOS_PASS_NO
	intact = /obj/item/airbag_module
	torn = null

// Направленные подтипы окон-спавнеров для карт.
MAPPING_DIRECTIONAL_HELPERS(/obj/structure/window/reinforced/spawner, 0)
MAPPING_DIRECTIONAL_HELPERS(/obj/structure/window/spawner, 0)

