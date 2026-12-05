/obj/item/tank
	name = "tank"
	icon = 'icons/obj/tank.dmi'
	icon_state = "generic"
	lefthand_file = 'icons/mob/inhands/equipment/tanks_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/tanks_righthand.dmi'
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BACK
	mob_overlay_icon = 'icons/mob/clothing/back.dmi' //since these can also get thrown into suit storage slots. if something goes on the belt, set this to null.
	hitsound = 'sound/weapons/smash.ogg'
	pressure_resistance = ONE_ATMOSPHERE * 5
	force = 5
	throwforce = 10
	throw_speed = 1
	throw_range = 4
	custom_materials = list(/datum/material/iron = 500)
	actions_types = list(/datum/action/item_action/set_internals)
	armor_type = /datum/armor/item_tank
	var/datum/gas_mixture/air_contents = null
	var/distribute_pressure = ONE_ATMOSPHERE
	var/integrity = 3
	var/volume = 70
	/// Icon state when in a tank holder. Null makes it incompatible with tank holder.
	var/tank_holder_icon_state = "holder_generic"

/obj/item/tank/ui_action_click(mob/user)
	toggle_internals(user)

/obj/item/tank/proc/toggle_internals(mob/user)
	var/mob/living/carbon/H = user
	if(!istype(H))
		return

	if(H.internal == src)
		to_chat(H, "<span class='notice'>Вы закрутили вентиль [src].</span>")
		playsound(loc, 'sound/mobs/humanoids/breathing/internals_off.ogg', 15, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
		H.internal = null
	else
		if(!H.getorganslot(ORGAN_SLOT_BREATHING_TUBE))
			if(HAS_TRAIT(H, TRAIT_NO_INTERNALS))
				to_chat(H, "<span class='warning'>Due to cumbersome equipment or anatomy, you are currently unable to use internals!</span>")
				return
			var/obj/item/clothing/check
			var/internals = FALSE

			for(check in GET_INTERNAL_SLOTS(H))
				if(istype(check, /obj/item/clothing/mask))
					var/obj/item/clothing/mask/M = check
					if(M.mask_adjusted)
						M.adjustmask(H)
				if((check.clothing_flags & ALLOWINTERNALS))
					internals = TRUE

			if(!internals)
				to_chat(H, "<span class='warning'>Вы не надели маску для дыхания!</span>")
				return

		if(H.internal)
			to_chat(H, "<span class='notice'>Вы подключили свою маску к [src].</span>")
		else
			to_chat(H, "<span class='notice'>Вы провернули вентиль [src].</span>")
		playsound(loc, 'sound/mobs/humanoids/breathing/internals_on.ogg', 15, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
		H.internal = src
	H.update_action_buttons_icon()

/obj/item/tank/Initialize(mapload)
	. = ..()

	air_contents = new(volume) //liters
	air_contents.set_temperature(T20C)

	populate_gas()

	START_PROCESSING(SSobj, src)

/obj/item/tank/proc/populate_gas()
	return

/obj/item/tank/DoRevenantThrowEffects(atom/target)
	if(air_contents)
		var/turf/open/location = get_turf(src)
		if(istype(location))
			location.assume_air(air_contents)
			air_contents.clear()
			visible_message("<span class='warning'[src] leaks gas!")

/obj/item/tank/Destroy()
	if(air_contents)
		QDEL_NULL(air_contents)

	STOP_PROCESSING(SSobj, src)
	. = ..()

// /obj/item/tank/ComponentInitialize()
// 	. = ..()
// 	if(tank_holder_icon_state)
// 		AddComponent(/datum/component/container_item/tank_holder, tank_holder_icon_state)

/obj/item/tank/examine(mob/user)
	var/obj/icon = src
	. = ..()
	if(istype(src.loc, /obj/item/assembly))
		icon = src.loc
	if(!in_range(src, user) && !isobserver(user))
		if(icon == src)
			. += "<span class='notice'>Если вы хотите больше информации, вам придётся подойти ближе.</span>"
		return

	. += "<span class='notice'>Манометр сообщает давление в [round(src.air_contents.return_pressure(),0.01)] кПа.</span>"

	var/celsius_temperature = src.air_contents.return_temperature()-T0C
	var/descriptive

	if (celsius_temperature < 20)
		descriptive = "холодной"
	else if (celsius_temperature < 40)
		descriptive = "комнатной температуры"
	else if (celsius_temperature < 80)
		descriptive = "тёплой"
	else if (celsius_temperature < 100)
		descriptive = "нагретой"
	else if (celsius_temperature < 300)
		descriptive = "горячей"
	else
		descriptive = "обжигающе горячей"

	. += "<span class='notice'>Поверхность ощущается [descriptive].</span>"

/obj/item/tank/blob_act(obj/structure/blob/B)
	if(B && B.loc == loc)
		var/turf/location = get_turf(src)
		if(!location)
			qdel(src)

		if(air_contents)
			location.assume_air(air_contents)

		qdel(src)

/obj/item/tank/analyzer_act(mob/living/user, obj/item/I)
	atmosanalyzer_scan(air_contents, user, src)
	return TRUE

/obj/item/tank/deconstruct(disassembled = TRUE)
	if(!disassembled)
		var/turf/T = get_turf(src)
		if(T)
			T.assume_air(air_contents)
			air_update_turf()
		playsound(src.loc, 'sound/effects/spray.ogg', 10, TRUE, -3)
	qdel(src)

/obj/item/tank/suicide_act(mob/user)
	var/mob/living/carbon/human/H = user
	user.visible_message("<span class='suicide'>[user] is putting [src]'s valve to [user.ru_ego()] lips! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	playsound(loc, 'sound/effects/spray.ogg', 10, TRUE, -3)
	if(!QDELETED(H) && air_contents && air_contents.return_pressure() >= 1000)
		for(var/obj/item/W in H)
			H.dropItemToGround(W)
			if(prob(50))
				step(W, pick(GLOB.alldirs))
		ADD_TRAIT(H, TRAIT_DISFIGURED, TRAIT_GENERIC)
		H.gib_animation()
		sleep(3)
		H.adjustBruteLoss(1000) //to make the body super-bloody
		H.spawn_gibs()
		H.spill_organs()
		H.spread_bodyparts()
		return MANUAL_SUICIDE
	else
		to_chat(user, "<span class='warning'>There isn't enough pressure in [src] to commit suicide with...</span>")
	return SHAME

/obj/item/tank/attackby(obj/item/W, mob/user, params)
	add_fingerprint(user)
	if(istype(W, /obj/item/assembly_holder))
		bomb_assemble(W,user)
	else
		. = ..()

/obj/item/tank/ui_state(mob/user)
	return GLOB.hands_state

/obj/item/tank/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Tank", name)
		ui.open()

/obj/item/tank/ui_static_data(mob/user)
	. = list (
		"defaultReleasePressure" = round(TANK_DEFAULT_RELEASE_PRESSURE),
		"minReleasePressure" = round(TANK_MIN_RELEASE_PRESSURE),
		"maxReleasePressure" = round(TANK_MAX_RELEASE_PRESSURE),
		"leakPressure" = round(TANK_LEAK_PRESSURE),
		"fragmentPressure" = round(TANK_FRAGMENT_PRESSURE)
	)

/obj/item/tank/ui_data(mob/user)
	. = list(
		"tankPressure" = round(air_contents.return_pressure()),
		"releasePressure" = round(distribute_pressure)
	)

	var/mob/living/carbon/C = user
	if(!istype(C))
		C = loc.loc
	if(istype(C) && C.internal == src)
		.["connected"] = TRUE

/obj/item/tank/ui_act(action, params)
	. = ..()
	if(.)
		return
	switch(action)
		if("pressure")
			var/pressure = params["pressure"]
			if(pressure == "reset")
				pressure = initial(distribute_pressure)
				. = TRUE
			else if(pressure == "min")
				pressure = TANK_MIN_RELEASE_PRESSURE
				. = TRUE
			else if(pressure == "max")
				pressure = TANK_MAX_RELEASE_PRESSURE
				. = TRUE
			else if(text2num(pressure) != null)
				pressure = text2num(pressure)
				. = TRUE
			if(.)
				distribute_pressure = clamp(round(pressure), TANK_MIN_RELEASE_PRESSURE, TANK_MAX_RELEASE_PRESSURE)

/obj/item/tank/remove_air(amount)
	excite_tank()
	return air_contents.remove(amount)

/obj/item/tank/remove_air_ratio(ratio)
	excite_tank()
	return air_contents.remove_ratio(ratio)

/obj/item/tank/return_air()
	return air_contents

/obj/item/tank/return_analyzable_air()
	return air_contents

/obj/item/tank/assume_air(datum/gas_mixture/giver)
	air_contents.merge(giver)

	excite_tank()
	check_status()
	return TRUE

/obj/item/tank/assume_air_moles(datum/gas_mixture/giver, moles)
	giver.transfer_to(air_contents, moles)

	excite_tank()
	check_status()
	return TRUE

/obj/item/tank/assume_air_ratio(datum/gas_mixture/giver, ratio)
	giver.transfer_ratio_to(air_contents, ratio)

	excite_tank()
	check_status()
	return TRUE

/obj/item/tank/proc/remove_air_volume(volume_to_return)
	if(!air_contents)
		return null

	var/tank_pressure = air_contents.return_pressure()
	var/actual_distribute_pressure = clamp(tank_pressure, 0, distribute_pressure)

	var/moles_needed = actual_distribute_pressure*volume_to_return/(R_IDEAL_GAS_EQUATION*air_contents.return_temperature())

	return remove_air(moles_needed)

/obj/item/tank/rad_act(pulse_strength)
	. = ..()
	if(air_contents?.react_to_radiation(pulse_strength))
		excite_tank()

/obj/item/tank/process()
	//Allow for reactions
	var/reacted = air_contents?.react()
	check_status() // may qdel us (rupture/meltdown)
	if(QDELETED(src) || !air_contents)
		return
	// Anything still in motion keeps the tank on SSobj: an active reaction, pressure in
	// the leak/rupture band, integrity mid-regen, contents hot enough to melt the shell,
	// or being docked in a portable that can pump into our mixture directly. A settled
	// tank parks itself and waits for excite_tank() from one of the air mutators.
	if(reacted || integrity < initial(integrity))
		return
	if(air_contents.return_pressure() > TANK_LEAK_PRESSURE || air_contents.return_temperature() > TANK_MELT_TEMPERATURE)
		return
	if(istype(loc, /obj/machinery/portable_atmospherics))
		return
	return PROCESS_KILL

///Puts the tank back on SSobj after its contents changed; process() re-parks it once the
///mixture settles. Every path that mutates air_contents from outside must call this.
/obj/item/tank/proc/excite_tank()
	if(QDELETED(src))
		return
	START_PROCESSING(SSobj, src)

/obj/item/tank/proc/check_status()
	//Handle exploding, leaking, and rupturing of the tank

	if(!air_contents)
		return FALSE

	var/pressure = air_contents.return_pressure()
	var/temperature = air_contents.return_temperature()

	if(pressure > TANK_FRAGMENT_PRESSURE)
		if(src.loc && istype(src.loc, /obj/item/transfer_valve) && SSmapping.level_trait(src.loc.z, ZTRAIT_PACT_SIEGE))
			return
		if(!istype(src.loc, /obj/item/transfer_valve))
			var/turf/rupture_turf = get_turf(loc || src)
			message_admins("Explosive tank rupture! Last key to touch the tank was [src.fingerprintslast].")
			log_grief("Explosive tank rupture! Last key to touch tank: [src.fingerprintslast || "null"] at [AREACOORD(rupture_turf)]")
		//Give the gas a chance to build up more pressure through reacting
		for(var/i in 1 to TANK_POST_FRAGMENT_REACTIONS)
			air_contents.react(src)

		pressure = air_contents.return_pressure()
		var/range = (pressure-TANK_FRAGMENT_PRESSURE)/TANK_FRAGMENT_SCALE
		var/turf/epicenter = get_turf(loc)
		var/mob/living/tank_attacker
		if(fingerprintslast)
			var/mob/M = get_mob_by_ckey(fingerprintslast)
			if(isliving(M))
				tank_attacker = M

		explosion(epicenter, round(range*0.25), round(range*0.5), round(range), round(range*1.5), attacker = tank_attacker)
		if(istype(src.loc, /obj/item/transfer_valve))
			var/obj/item/transfer_valve/TV = src.loc
			log_grief("TTV explosion at [AREACOORD(epicenter)] range~[round(range,0.01)] (dev=[round(range*0.25)],heavy=[round(range*0.5)],light=[round(range)],flash=[round(range*1.5)]) tank_last=[src.fingerprintslast || "null"] valve_last=[TV.fingerprintslast || "null"] attacker=[tank_attacker ? key_name(tank_attacker) : "null"]")
			qdel(src.loc)
		else
			log_grief("Tank explosion at [AREACOORD(epicenter)] ranges(dev=[round(range*0.25)],heavy=[round(range*0.5)],light=[round(range)]) last_touch=[src.fingerprintslast || "unknown"] attacker=[tank_attacker ? key_name(tank_attacker) : "null"]")
			qdel(src)

	else if(pressure > TANK_RUPTURE_PRESSURE || temperature > TANK_MELT_TEMPERATURE)
		if(integrity <= 0)
			var/turf/T = get_turf(src)
			if(!T)
				return
			T.assume_air(air_contents)
			playsound(src.loc, 'sound/effects/spray.ogg', 10, TRUE, -3)
			qdel(src)
		else
			integrity--

	else if(pressure > TANK_LEAK_PRESSURE)
		if(integrity <= 0)
			var/turf/T = get_turf(src)
			if(!T)
				return
			var/datum/gas_mixture/leaked_gas = air_contents.remove_ratio(0.25)
			T.assume_air(leaked_gas)
			qdel(leaked_gas)
		else
			integrity--

	else if(integrity < 3)
		integrity++
