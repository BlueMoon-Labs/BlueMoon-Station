// Модель не хранит владельца или результаты прошлого измерения. Одну модель можно использовать
// для нескольких тел. При выборе действует тот же порядок, что у остальных функций физиологии.
/proc/thermal_regulation_for(mob/living/carbon/body)
	RETURN_TYPE(/datum/thermal_regulation)
	SHOULD_NOT_SLEEP(TRUE)
	if(body.comp_lookup?[COMSIG_CARBON_THERMOREGULATION])
		var/datum/thermal_regulation/model = body.dispatch_life_function(COMSIG_CARBON_THERMOREGULATION, 0, 0, LIFE_FUNCTION_QUERY | LIFE_FUNCTION_ALLOW_DEAD)
		if(istype(model) && !QDELETED(model))
			return model
	var/static/datum/thermal_regulation/standard = new
	return standard

/datum/thermal_regulation
	var/heat_alert = /atom/movable/screen/alert/sweat

/datum/thermal_regulation/proc/natural_adjustment(mob/living/carbon/body)
	if(HAS_TRAIT(body, TRAIT_COLDBLOODED))
		return 0
	var/difference = BODYTEMP_NORMAL - body.bodytemperature
	var/adjustment = difference * body.metabolism_efficiency / BODYTEMP_AUTORECOVERY_DIVISOR
	switch(body.bodytemperature)
		if(-INFINITY to BODYTEMP_COLD_DAMAGE_LIMIT)
			return max(adjustment, BODYTEMP_AUTORECOVERY_MINIMUM)
		if(BODYTEMP_COLD_DAMAGE_LIMIT to BODYTEMP_NORMAL)
			return max(adjustment, min(difference, BODYTEMP_AUTORECOVERY_MINIMUM / 4))
		if(BODYTEMP_NORMAL to BODYTEMP_HEAT_DAMAGE_LIMIT)
			return min(adjustment, max(difference, -BODYTEMP_AUTORECOVERY_MINIMUM / 4))
		if(BODYTEMP_HEAT_DAMAGE_LIMIT to INFINITY)
			return min(difference / BODYTEMP_AUTORECOVERY_DIVISOR, -BODYTEMP_AUTORECOVERY_MINIMUM)

/datum/thermal_regulation/proc/ambient_efficiency(mob/living/carbon/body, datum/gas_mixture/environment)
	return 1

/datum/thermal_regulation/proc/cooling_efficiency(mob/living/carbon/body, ambient)
	return 1

/datum/thermal_regulation/proc/passive_exchange(mob/living/carbon/body, efficiency)
	return

// Изоляция помогает сохранять тепло при переохлаждении, но мешает охлаждать перегретое тело.
/datum/thermal_regulation/proc/temperature_delta(temperature, ambient, exposure, natural, efficiency)
	var/exchange = exposure * (ambient - temperature)
	if(temperature < BODYTEMP_NORMAL)
		natural *= exposure + 1
	else
		natural *= 1 / (exposure + 1)
		if(ambient < temperature)
			exchange = exchange + BODYTEMP_NORMAL - temperature
	if(ambient < temperature)
		return natural + max(exchange * efficiency / BODYTEMP_COLD_DIVISOR, BODYTEMP_COOLING_MAX)
	return natural + min(exchange / BODYTEMP_HEAT_DIVISOR, BODYTEMP_HEATING_MAX)

/datum/thermal_regulation/proc/overheat(mob/living/carbon/human/body, damage)
	if(body.stat < UNCONSCIOUS && prob(damage))
		var/datum/species/form = body.dna?.species
		body.emote("scream")
		if(QDELETED(body) || body.dna?.species != form)
			return
	body.apply_damage(damage, BURN)

// null означает отсутствие совместимого контура. Нулевой запас можно восполнить.
/datum/thermal_regulation/proc/coolant_level(mob/living/carbon/body)
	return null

/datum/thermal_regulation/proc/draw_coolant(mob/living/carbon/body, amount)
	return null

/datum/thermal_regulation/hydraulic
	heat_alert = /atom/movable/screen/alert/sweat_robotic

/datum/thermal_regulation/hydraulic/natural_adjustment(mob/living/carbon/body)
	return 0

/datum/thermal_regulation/hydraulic/ambient_efficiency(mob/living/carbon/body, datum/gas_mixture/environment)
	if(!environment)
		return 0
	var/heat = clamp(1 + (body.bodytemperature - environment.return_temperature()) * SYNTH_HEAT_EFFICIENCY_COEFF, 0, SYNTH_SINGLE_INFLUENCE_COOLING_EFFECT_CAP)
	var/pressure = clamp(environment.return_pressure() / ONE_ATMOSPHERE, 0, SYNTH_SINGLE_INFLUENCE_COOLING_EFFECT_CAP)
	if(HAS_TRAIT(body, TRAIT_LOWPRESSURECOOLING))
		pressure = max(pressure, 1)
	return min(heat * pressure, SYNTH_TOTAL_ENVIRONMENT_EFFECT_CAP)

/datum/thermal_regulation/hydraulic/cooling_efficiency(mob/living/carbon/body, ambient)
	var/bonus = min(body.blood_volume * SYNTH_INTEGRATION_COOLANT_CAP, body.integrating_blood * SYNTH_INTEGRATION_COOLANT_PENALTY)
	var/available = min((body.blood_volume + bonus) / BLOOD_VOLUME_SAFE, 1)
	return min(available * ambient, SYNTH_MAX_COOLING_EFFICIENCY)

/datum/thermal_regulation/hydraulic/passive_exchange(mob/living/carbon/body, efficiency)
	body.adjust_bodytemperature(SYNTH_PASSIVE_HEAT_GAIN * (1 - efficiency), T0C + SYNTH_MIN_PASSIVE_COOLING_TEMP, T0C + SYNTH_MAX_PASSIVE_GAIN_TEMP)

/datum/thermal_regulation/hydraulic/overheat(mob/living/carbon/human/body, damage)
	body.adjustToxLoss(damage / 2, toxins_type = TOX_SYSCORRUPT)

/datum/thermal_regulation/hydraulic/coolant_level(mob/living/carbon/body)
	return body.blood_volume

/datum/thermal_regulation/hydraulic/draw_coolant(mob/living/carbon/body, amount)
	if(amount > 0)
		body.blood_volume = max(body.blood_volume - amount, 0)
	return body.blood_volume
