// У каждого вида собственный источник. Остальные источники света тела не трогаем.
/datum/species
	var/tmp/obj/effect/dummy/luminescent_glow/species/glow

/datum/species/proc/set_species_glow(mob/living/carbon/body, radius, power, color)
	if(!is_active_on(body))
		return
	if(QDELETED(glow) || glow.loc != body)
		QDEL_NULL(glow)
		if(radius <= 0 || !is_active_on(body))
			return
		var/obj/effect/dummy/luminescent_glow/species/light_source = new(body)
		if(!is_active_on(body) || QDELETED(light_source) || light_source.loc != body || !QDELETED(glow))
			qdel(light_source)
			return
		glow = light_source
		RegisterSignal(glow, COMSIG_PARENT_QDELETING, PROC_REF(on_glow_deleted))
	glow.set_light(radius, power, color)

/datum/species/proc/on_glow_deleted(obj/effect/dummy/luminescent_glow/species/source)
	SIGNAL_HANDLER
	if(glow == source)
		glow = null

/obj/effect/dummy/luminescent_glow
	name = "luminescent glow"
	desc = "Источник свечения тела."
	icon_state = "nothing"
	light_color = "#FFFFFF"
	light_range = LUMINESCENT_DEFAULT_GLOW

/obj/effect/dummy/luminescent_glow/Initialize(mapload)
	. = ..()
	if(!isliving(loc))
		return INITIALIZE_HINT_QDEL

/obj/effect/dummy/luminescent_glow/species
	light_range = 0

/obj/effect/dummy/luminescent_glow/species/Moved(atom/old_loc, direction, forced = FALSE)
	. = ..()
	if(old_loc && loc != old_loc && !QDELETED(src))
		qdel(src)

/datum/species/proc/on_body_environment(mob/living/carbon/human/body, datum/gas_mixture/environment)
	SIGNAL_HANDLER
	if(is_active_on(body))
		handle_environment(environment, body)

/datum/species/proc/on_body_fire(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	if(is_active_on(body))
		handle_fire(body)

/datum/species/proc/on_body_radiation(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	if(is_active_on(body) && handle_mutations_and_radiation(body))
		return COMPONENT_RADIATION_HANDLED
	return NONE

/datum/species/proc/on_body_breath(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	if(is_active_on(body) && breathe(body))
		return COMPONENT_BLOCK_BREATH
	return NONE

/datum/species/proc/on_body_ignite(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	if(is_active_on(body) && !CanIgniteMob(body))
		return COMPONENT_BLOCK_IGNITION
	return NONE

/datum/species/proc/on_body_extinguish(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	if(is_active_on(body) && ExtinguishMob(body))
		return COMPONENT_BLOCK_EXTINGUISH
	return NONE

/datum/species/proc/handle_mutations_and_radiation(mob/living/carbon/human/body)
	if(HAS_TRAIT(body, TRAIT_RADIMMUNE))
		return TRUE
	var/protection = SEND_SIGNAL(body, COMSIG_CARBON_RADIATION_SYMPTOMS)
	if(!is_active_on(body) || (protection & COMPONENT_BLOCK_RADIATION_PROCESSING))
		return TRUE
	var/radiation = body.radiation
	if(!radiation || (protection & COMPONENT_BLOCK_RADIATION_SYMPTOMS))
		return FALSE
	if(radiation > RAD_MOB_KNOCKDOWN && prob(RAD_MOB_KNOCKDOWN_PROB))
		if(CHECK_MOBILITY(body, MOBILITY_STAND))
			body.emote("collapse")
		if(!is_active_on(body))
			return TRUE
		body.DefaultCombatKnockdown(RAD_MOB_KNOCKDOWN_AMOUNT)
		if(!is_active_on(body))
			return TRUE
		to_chat(body, span_danger("Вы чувствуете слабость."))
	if(radiation > RAD_MOB_VOMIT && prob(RAD_MOB_VOMIT_PROB))
		body.vomit(10, TRUE)
	if(!is_active_on(body))
		return TRUE
	if(radiation > RAD_MOB_MUTATE && prob(1))
		to_chat(body, span_danger("Вы мутируете!"))
		body.easy_randmut(NEGATIVE + MINOR_NEGATIVE)
		if(!is_active_on(body))
			return TRUE
		body.emote("gasp")
		if(!is_active_on(body))
			return TRUE
		body.domutcheck()
		if(!is_active_on(body))
			return TRUE
	if(radiation > RAD_MOB_HAIRLOSS && prob(15) && body.hair_style != "Bald" && (HAIR in species_traits))
		to_chat(body, span_danger("Ваши волосы начинают выпадать клочьями..."))
		go_bald(body)
	return FALSE

/datum/species/proc/go_bald(mob/living/carbon/human/H)
	if(QDELETED(H))
		return
	H.facial_hair_style = "Shaved"
	H.hair_style = "Bald"
	H.update_hair()

/datum/species/proc/breathe(mob/living/carbon/human/H)
	if(HAS_TRAIT(H, TRAIT_NOBREATH))
		return TRUE

/datum/species/proc/handle_environment(datum/gas_mixture/environment, mob/living/carbon/human/body)
	if(!environment || !is_active_on(body))
		return
	if(istype(body.loc, /obj/machinery/atmospherics/components/unary/cryo_cell))
		return

	var/loc_temp = body.get_temperature(environment)

	var/turf/ambient_turf = get_turf(body)
	if(istype(ambient_turf))
		for(var/obj/machinery/shower/shower in ambient_turf.contents)
			if(!shower.on)
				continue
			switch(shower.watertemp)
				if("freezing")
					loc_temp = min(loc_temp, SHOWER_FREEZING_LOCAL_TEMP)
				if("boiling")
					loc_temp = max(loc_temp, SHOWER_BOILING_LOCAL_TEMP)

	// Жидкость влияет пропорционально глубине погружения.
	if(isturf(body.loc))
		var/turf/liquid_turf = body.loc
		if(liquid_turf.liquids && liquid_turf.liquids.liquid_state > LIQUID_STATE_PUDDLE)
			var/submergment_percent = SUBMERGEMENT_PERCENT(body, liquid_turf.liquids)
			loc_temp = (loc_temp*(1-submergment_percent)) + (liquid_turf.liquids.temp * submergment_percent)

	var/datum/thermal_regulation/regulation = thermal_regulation_for(body)
	if(!is_active_on(body))
		return
	// Во время пожара нагревом занимается обработчик огня.
	if(!body.on_fire)
		var/natural = 0
		var/cooling_efficiency = 1
		if(body.stat != DEAD)
			natural = regulation.natural_adjustment(body)
			cooling_efficiency = regulation.cooling_efficiency(body, regulation.ambient_efficiency(body, environment))
		regulation.passive_exchange(body, cooling_efficiency)
		if(!is_active_on(body))
			return
		var/temperature = body.bodytemperature
		var/exposure = 1 - body.get_thermal_protection(loc_temp, loc_temp < temperature)
		body.adjust_bodytemperature(regulation.temperature_delta(temperature, loc_temp, exposure, natural, cooling_efficiency))
		if(!is_active_on(body))
			return
		switch((loc_temp - body.bodytemperature) * exposure)
			if(-INFINITY to -50)
				body.throw_alert("tempfeel", /atom/movable/screen/alert/cold, 3)
			if(-50 to -35)
				body.throw_alert("tempfeel", /atom/movable/screen/alert/cold, 2)
			if(-35 to -20)
				body.throw_alert("tempfeel", /atom/movable/screen/alert/cold, 1)
			if(-20 to 1)
				body.clear_alert("tempfeel")
			if(1 to 15)
				body.throw_alert("tempfeel", /atom/movable/screen/alert/hot, 1)
			if(15 to 30)
				body.throw_alert("tempfeel", /atom/movable/screen/alert/hot, 2)
			if(30 to INFINITY)
				body.throw_alert("tempfeel", /atom/movable/screen/alert/hot, 3)

	if(body.bodytemperature > (BODYTEMP_HEAT_DAMAGE_LIMIT + hot_offset) && !HAS_TRAIT(body, TRAIT_RESISTHEAT))
		SEND_SIGNAL(body, COMSIG_CLEAR_MOOD_EVENT, "cold")
		if(!is_active_on(body))
			return
		SEND_SIGNAL(body, COMSIG_ADD_MOOD_EVENT, "hot", /datum/mood_event/hot)
		if(!is_active_on(body))
			return

		body.remove_movespeed_modifier(/datum/movespeed_modifier/cold)

		var/fire_modifier = body.fire_stacks / 50
		if(!body.on_fire)
			fire_modifier = min(fire_modifier, 0)
		var/burn_damage = max(log(2 - fire_modifier, body.bodytemperature - BODYTEMP_NORMAL) - 5, 0)
		if(burn_damage)
			var/severity = burn_damage <= 2 ? 1 : (burn_damage <= 4 ? 2 : 3)
			body.throw_alert("temp", regulation.heat_alert, severity)
		regulation.overheat(body, burn_damage * heatmod * body.physiology.heat_mod)

	else if(body.bodytemperature < (BODYTEMP_COLD_DAMAGE_LIMIT + cold_offset) && !HAS_TRAIT(body, TRAIT_RESISTCOLD))
		SEND_SIGNAL(body, COMSIG_CLEAR_MOOD_EVENT, "hot")
		if(!is_active_on(body))
			return
		SEND_SIGNAL(body, COMSIG_ADD_MOOD_EVENT, "cold", /datum/mood_event/cold)
		if(!is_active_on(body))
			return
		body.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/cold, multiplicative_slowdown = (((BODYTEMP_COLD_DAMAGE_LIMIT + cold_offset) - body.bodytemperature) / COLD_SLOWDOWN_FACTOR))
		// Замёрзший труп больше не получает урона холодом.
		if(body.stat != DEAD || body.bodytemperature > BODYTEMP_FROZEN_THRESHOLD)
			var/cold_damage = 0
			var/shiver_level = 0
			switch(body.bodytemperature)
				if(200 to BODYTEMP_COLD_DAMAGE_LIMIT)
					shiver_level = 1
					cold_damage = COLD_DAMAGE_LEVEL_1
				if(120 to 200)
					shiver_level = 2
					cold_damage = COLD_DAMAGE_LEVEL_2
				else
					shiver_level = 3
					cold_damage = COLD_DAMAGE_LEVEL_3
			if(shiver_level)
				body.throw_alert("temp", /atom/movable/screen/alert/shiver, shiver_level)
				body.apply_damage(cold_damage * coldmod * body.physiology.cold_mod, BURN)

	else
		body.remove_movespeed_modifier(/datum/movespeed_modifier/cold)
		body.clear_alert("temp")
		body.clear_mood_event_if_set("cold")
		if(!is_active_on(body))
			return
		body.clear_mood_event_if_set("hot")

	if(!is_active_on(body) || QDELETED(environment))
		return
	var/pressure = environment.return_pressure()
	var/adjusted_pressure = body.calculate_affecting_pressure(pressure)
	switch(adjusted_pressure)
		if(HAZARD_HIGH_PRESSURE to INFINITY)
			if(!HAS_TRAIT(body, TRAIT_RESISTHIGHPRESSURE))
				body.adjustBruteLoss(min(((adjusted_pressure / HAZARD_HIGH_PRESSURE) -1 ) * PRESSURE_DAMAGE_COEFFICIENT, MAX_HIGH_PRESSURE_DAMAGE) * body.physiology.pressure_mod)
				if(!is_active_on(body))
					return
				body.throw_alert("pressure", /atom/movable/screen/alert/highpressure, 2)
			else
				body.clear_alert("pressure")
		if(WARNING_HIGH_PRESSURE to HAZARD_HIGH_PRESSURE)
			body.throw_alert("pressure", /atom/movable/screen/alert/highpressure, 1)
		if(WARNING_LOW_PRESSURE to WARNING_HIGH_PRESSURE)
			body.clear_alert("pressure")
		if(HAZARD_LOW_PRESSURE to WARNING_LOW_PRESSURE)
			body.throw_alert("pressure", /atom/movable/screen/alert/lowpressure, 1)
		else
			if(HAS_TRAIT(body, TRAIT_RESISTLOWPRESSURE))
				body.clear_alert("pressure")
			else
				body.adjustBruteLoss(LOW_PRESSURE_DAMAGE * body.physiology.pressure_mod)
				if(!is_active_on(body))
					return
				body.throw_alert("pressure", /atom/movable/screen/alert/lowpressure, 2)

// Выбираем внешний слой каждой зоны. Для белья учитываем покрытие рук и ног без кистей и стоп.
/datum/species/proc/exposed_layer(mob/living/carbon/human/body, zone, extremities = NONE, obj/item/accessory)
	var/coverage = zone | extremities
	if(body.wear_suit?.body_parts_covered & coverage)
		return body.wear_suit
	if(accessory?.body_parts_covered & coverage)
		return accessory
	if(body.w_uniform && (zone == CHEST || (body.w_uniform.body_parts_covered & coverage)))
		return body.w_uniform
	if(body.w_shirt?.body_parts_covered & zone)
		return body.w_shirt
	if(body.w_top?.body_parts_covered & zone)
		return body.w_top
	if(body.w_socks?.body_parts_covered & zone)
		return body.w_socks
	if(body.w_underwear?.body_parts_covered & zone)
		return body.w_underwear
	if(zone == ARMS)
		return body.wrists

/datum/species/proc/handle_fire(mob/living/carbon/human/body, no_protection = FALSE)
	if(!body.on_fire || HAS_TRAIT(body, TRAIT_NOFIRE))
		return
	var/list/burning_items
	var/obj/item/headgear = body.head || body.wear_neck || body.wear_mask || body.glasses
	if(headgear)
		LAZYADD(burning_items, headgear)
	else
		if(body.ears)
			LAZYADD(burning_items, body.ears)
		if(body.ears_extra)
			LAZYOR(burning_items, body.ears_extra)
	var/obj/item/chest = exposed_layer(body, CHEST)
	var/obj/item/arms = exposed_layer(body, ARMS, HANDS, body.gloves)
	var/obj/item/legs = exposed_layer(body, LEGS, FEET, body.shoes)
	if(chest)
		LAZYOR(burning_items, chest)
	if(arms)
		LAZYOR(burning_items, arms)
	if(legs)
		LAZYOR(burning_items, legs)
	for(var/obj/item/item as anything in burning_items)
		if(QDELETED(item) || item.loc != body || (item.resistance_flags & FIRE_PROOF))
			continue
		item.take_damage(body.fire_stacks, BURN, FIRE, 0)
		if(!is_active_on(body) || !body.on_fire)
			return
	var/thermal_protection = no_protection ? 0 : body.easy_thermal_protection()
	if(thermal_protection >= FIRE_IMMUNITY_MAX_TEMP_PROTECT)
		return
	if(thermal_protection >= FIRE_SUIT_MAX_TEMP_PROTECT)
		body.adjust_bodytemperature(11)
		return
	body.adjust_bodytemperature(BODYTEMP_HEATING_MAX + (body.fire_stacks * 12))
	if(is_active_on(body))
		SEND_SIGNAL(body, COMSIG_ADD_MOOD_EVENT, "on_fire", /datum/mood_event/on_fire)

/datum/species/proc/CanIgniteMob(mob/living/carbon/human/H)
	if(HAS_TRAIT(H, TRAIT_NOFIRE))
		return FALSE
	return TRUE

/datum/species/proc/ExtinguishMob(mob/living/carbon/human/H)
	return
