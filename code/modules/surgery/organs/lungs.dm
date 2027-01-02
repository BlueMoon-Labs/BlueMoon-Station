#define LUNGS_MAX_HEALTH 300
#define NITROUS_SLEEP_DURATION (30 SECONDS)

/obj/item/organ/lungs
	name = "lungs"
	ru_name = "лёгкие"
	ru_name_capital = "Лёгкие"
	desc = "Looking at them makes you start manual breathing."
	icon_state = "lungs"
	zone = BODY_ZONE_CHEST
	slot = ORGAN_SLOT_LUNGS
	allows_surgical_dressing = TRUE
	nanite_overflow_stage = NANITE_OVERFLOW_CENTRAL
	gender = PLURAL
	w_class = WEIGHT_CLASS_NORMAL

	var/failed = FALSE
	var/operated = FALSE	//whether we can still have our damages fixed through surgery

	//health
	maxHealth = 3 * STANDARD_ORGAN_THRESHOLD

	healing_factor = STANDARD_ORGAN_HEALING
	decay_factor = STANDARD_ORGAN_DECAY
	high_threshold = 0.6 * LUNGS_MAX_HEALTH	//threshold at 180
	low_threshold = 0.3 * LUNGS_MAX_HEALTH	//threshold at 90

	high_threshold_passed = "<span class='warning'>You feel some sort of constriction around your chest as your breathing becomes shallow and rapid.</span>"
	now_fixed = "<span class='warning'>Your lungs seem to once again be able to hold air.</span>"
	high_threshold_cleared = "<span class='info'>The constriction around your chest loosens as your breathing calms down.</span>"

	food_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/medicine/salbutamol = 5)
	life_functions = list(COMSIG_LIVING_HANDLE_BREATHING = PROC_REF(process_breathing))
	life_function_priority = LIFE_PRIORITY_FALLBACK
	absence_stage = COMSIG_LIVING_HANDLE_BREATHING
	absence_handler = /obj/item/organ/lungs/proc/process_breathing

	//Breath damage
	var/breathing_class = BREATH_OXY // can be a gas instead of a breathing class
	var/safe_breath_min = 16
	var/safe_breath_max = 50
	var/safe_breath_dam_min = MIN_TOXIC_GAS_DAMAGE
	var/safe_breath_dam_max = MAX_TOXIC_GAS_DAMAGE
	var/safe_damage_type = OXY
	var/list/gas_min = list()
	var/list/gas_max = list(
		GAS_CO2 = 30, // Yes it's an arbitrary value who cares?
		GAS_METHYL_BROMIDE = 1,
		GAS_PLASMA = (MOLES_GAS_VISIBLE * 2)
	)
	var/list/gas_damage = list(
		"default" = list(
			min = MIN_TOXIC_GAS_DAMAGE,
			max = MAX_TOXIC_GAS_DAMAGE,
			damage_type = OXY
		),
		GAS_PLASMA = list(
			min = MIN_TOXIC_GAS_DAMAGE,
			max = MAX_TOXIC_GAS_DAMAGE,
			damage_type = TOX
		)
	)

	var/SA_para_min = 1 //nitrous values
	var/SA_sleep_min = 5
	var/BZ_trip_balls_min = 1 //BZ gas
	var/BZ_brain_damage_min = 10 // partial pressure over 10: 33% per tick for 3 brain damage, max 150
	var/gas_stimulation_min = 0.002 //Nitryl and Stimulum
	var/helium_speech_min = 5
	var/tritium_irradiation_moles_min = 1
	var/tritium_irradiation_moles_max = 15
	var/tritium_irradiation_probability_min = 10
	var/tritium_irradiation_probability_max = 60
	var/helium_voice_active = FALSE

	var/cold_message = "your face freezing and an icicle forming"
	var/cold_level_1_threshold = 260
	var/cold_level_2_threshold = 200
	var/cold_level_3_threshold = 120
	var/cold_level_1_damage = COLD_GAS_DAMAGE_LEVEL_1 //Keep in mind with gas damage levels, you can set these to be negative, if you want someone to heal, instead.
	var/cold_level_2_damage = COLD_GAS_DAMAGE_LEVEL_2
	var/cold_level_3_damage = COLD_GAS_DAMAGE_LEVEL_3
	var/cold_damage_type = BURN

	var/hot_message = "your face burning and a searing heat"
	var/heat_level_1_threshold = 360
	var/heat_level_2_threshold = 400
	var/heat_level_3_threshold = 1000
	var/heat_level_1_damage = HEAT_GAS_DAMAGE_LEVEL_1
	var/heat_level_2_damage = HEAT_GAS_DAMAGE_LEVEL_2
	var/heat_level_3_damage = HEAT_GAS_DAMAGE_LEVEL_3
	var/heat_damage_type = BURN

	var/smell_sensitivity = 1

	var/crit_stabilizing_reagent = /datum/reagent/medicine/epinephrine

/datum/body_modification/organ_lungs
	item_type = /obj/item/organ/lungs
	group = list(
		"base" = /obj/item/organ/lungs,
		"label" = "Лёгкие",
		"options" = list(list(
			"id" = "organic",
			"label" = "Обычные",
			"cost" = 0,
		)),
	)
	organ_policy = list(
		"base" = /obj/item/organ/lungs,
		"modifications" = list(/datum/organ_modification/breathing, /datum/organ_modification/gas_filter),
		"replacements" = list(/obj/item/organ/lungs),
	)

/obj/item/organ/lungs/New()
	. = ..()
	populate_gas_info()

/obj/item/organ/lungs/can_perform_life_function(mob/living/carbon/body, function_signal, datum/subject)
	if(function_signal == COMSIG_LIVING_HANDLE_BREATHING)
		// Отказ лёгких не отменяет попытки вдоха и удушье.
		return ORGAN_INSTALLED_IN(src, body)
	return ..()

// При утрате предусмотренных схемой лёгких этот же proc вызывается без экземпляра органа.
/obj/item/organ/lungs/proc/process_breathing(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/biological_tick/tick)
	if(tick?.body != body || !tick.valid_organ_context(src, ORGAN_SLOT_LUNGS))
		return
	// Виртуальная точка входа сохраняет исключения отдельных типов тел.
	body.handle_breathing(times_fired)

// Прямой API тела и биологическая стадия используют одну последовательность вдохов.
/obj/item/organ/lungs/proc/process_breathing_cycle(mob/living/carbon/body, times_fired)
	if(QDELETED(body) || body.stat == DEAD || (src && (QDELETED(src) || !ORGAN_PLACEMENT_MATCHES(src, body))))
		return
	var/datum/dna/current_dna = body.dna
	var/datum/species/current_species = current_dna?.species
	var/list/current_layout = current_species?.organ_layout
	if(current_dna?.losing_species || (current_species && !current_species.resolve_organ_type(ORGAN_SLOT_LUNGS)))
		return
	var/next_breath = 4
	var/obj/item/organ/lungs = body.getorganslot(ORGAN_SLOT_LUNGS)
	var/obj/item/organ/heart = body.getorganslot(ORGAN_SLOT_HEART)
	if(lungs && lungs.damage > lungs.high_threshold)
		next_breath--
	if(heart && heart.damage > heart.high_threshold)
		next_breath--
	if(!body.client && next_breath >= 4)
		next_breath *= 2
	var/breath_phase = body.client ? times_fired : times_fired + body.life_periodic_phase
	if((breath_phase % next_breath) != 0 && !body.failed_last_breath)
		if(istype(body.loc, /obj/))
			var/obj/container = body.loc
			container.handle_internal_lifeform(body, 0)
		return
	body.breathe()
	if(QDELETED(body) || body.stat == DEAD || LIFE_ANATOMY_CHANGED(body.dna, current_dna, current_species, current_layout) || body.getorganslot(ORGAN_SLOT_LUNGS) != lungs || (src && QDELETED(src)))
		return
	if(body.failed_last_breath)
		if(!HAS_TRAIT(body, TRAIT_CHOKE_SLUT))
			SEND_SIGNAL(body, COMSIG_ADD_MOOD_EVENT, "suffocation", /datum/mood_event/suffocation)
	else
		body.clear_mood_event_if_set("suffocation")

// Проверка отдельного вдоха сохраняет прежний урон и вызывается только при фактической утрате лёгких.
/obj/item/organ/lungs/proc/process_absent_breath(mob/living/carbon/human/body)
	if(QDELETED(body) || body.stat == DEAD || body.getorganslot(ORGAN_SLOT_LUNGS) || HAS_TRAIT(body, TRAIT_NOBREATH))
		return
	var/datum/dna/current_dna = body.has_dna()
	var/datum/species/current_species = current_dna?.species
	var/list/current_layout = current_species?.organ_layout
	if(current_dna?.losing_species || (current_species && !current_species.resolve_organ_type(ORGAN_SLOT_LUNGS)))
		return
	if(body.health >= body.crit_threshold)
		body.adjustOxyLoss(HUMAN_MAX_OXYLOSS + 1)
	else if(!HAS_TRAIT(body, TRAIT_NOCRITDAMAGE))
		body.adjustOxyLoss(HUMAN_CRIT_MAX_OXYLOSS)
	if(QDELETED(body) || body.stat == DEAD || body.has_dna() != current_dna || current_dna?.losing_species || current_dna?.species != current_species || current_species?.organ_layout != current_layout || body.getorganslot(ORGAN_SLOT_LUNGS))
		return FALSE
	body.failed_last_breath = TRUE
	switch(current_species?.breathid)
		if("o2")
			body.throw_alert("not_enough_oxy", /atom/movable/screen/alert/not_enough_oxy)
		if("tox")
			body.throw_alert("not_enough_tox", /atom/movable/screen/alert/not_enough_tox)
		if("co2")
			body.throw_alert("not_enough_co2", /atom/movable/screen/alert/not_enough_co2)
		if("n2")
			body.throw_alert("not_enough_nitro", /atom/movable/screen/alert/not_enough_nitro)
		if("ch3br")
			body.throw_alert("not_enough_ch3br", /atom/movable/screen/alert/not_enough_ch3br)
	return FALSE

/obj/item/organ/lungs/proc/populate_gas_info()
	gas_min[breathing_class] = safe_breath_min
	gas_max[breathing_class] = safe_breath_max
	gas_damage[breathing_class] = list(
		min = safe_breath_dam_min,
		max = safe_breath_dam_max,
		damage_type = safe_damage_type
	)
	if(ispath(breathing_class))
		var/datum/breathing_class/class = GLOB.gas_data.breathing_classes[breathing_class]
		for(var/g in class.gases)
			if(class.gases[g] > 0)
				gas_min -= g

//TODO: lung health affects lung function
/obj/item/organ/lungs/onDamage(damage_mod) //damage might be too low atm.
	var/cached_damage = damage
	if (maxHealth == INFINITY)
		return
	if(cached_damage+damage_mod < 0)
		cached_damage = 0
		return

	cached_damage += damage_mod
	if ((cached_damage/ maxHealth) > 1)
		to_chat(owner, "<span class='userdanger'>You feel your lungs collapse within your chest as you gasp for air, unable to inflate them anymore!</span>")
		owner.emote("gasp")
		SSblackbox.record_feedback("tally", "fermi_chem", 1, "Lungs lost")
		//qdel(src) - Handled elsewhere for now.
	else if ((cached_damage / maxHealth) > 0.75)
		to_chat(owner, "<span class='warning'>It's getting really hard to breathe!!</span>")
		owner.emote("gasp")
		owner.Dizzy(3)
	else if ((cached_damage / maxHealth) > 0.5)
		owner.Dizzy(2)
		to_chat(owner, "<span class='notice'>Your chest is really starting to hurt.</span>")
		owner.emote("cough")
	else if ((cached_damage / maxHealth) > 0.2)
		to_chat(owner, "<span class='notice'>You feel an ache within your chest.</span>")
		owner.emote("cough")
		owner.Dizzy(1)

/obj/item/organ/lungs/proc/check_breath(datum/gas_mixture/breath, mob/living/carbon/human/H)
//TODO: add lung damage = less oxygen gains
	var/breathModifier = (5-(5*(damage/maxHealth)/2)) //range 2.5 - 5
	if((H.status_flags & GODMODE))
		return
	if(HAS_TRAIT(H, TRAIT_NOBREATH))
		return

	if(!breath || (breath.total_moles() == 0))
		if(H.reagents.has_reagent(crit_stabilizing_reagent))
			return
		if(H.health >= H.crit_threshold)
			H.adjustOxyLoss(HUMAN_MAX_OXYLOSS)
		else if(!HAS_TRAIT(H, TRAIT_NOCRITDAMAGE))
			H.adjustOxyLoss(HUMAN_CRIT_MAX_OXYLOSS)

		H.failed_last_breath = TRUE
		var/alert_category
		var/alert_type
		if(ispath(breathing_class))
			var/datum/breathing_class/class = GLOB.gas_data.breathing_classes[breathing_class]
			alert_category = class.low_alert_category
			alert_type = class.low_alert_datum
		else
			var/list/breath_alert_info = GLOB.gas_data.breath_alert_info
			if(breathing_class in breath_alert_info)
				var/list/alert = breath_alert_info[breathing_class]["not_enough_alert"]
				alert_category = alert["alert_category"]
				alert_type = alert["alert_type"]
		if(alert_category)
			H.throw_alert(alert_category, alert_type)
		return FALSE

	#define PP_MOLES(X) ((X / total_moles) * pressure)

	#define PP(air, gas) PP_MOLES(air.get_moles(gas))

	var/gas_breathed = 0

	var/pressure = breath.return_pressure()
	var/total_moles = breath.total_moles()
	var/list/breath_alert_info = GLOB.gas_data.breath_alert_info
	var/list/breath_results = GLOB.gas_data.breath_results
	var/list/breathing_classes = GLOB.gas_data.breathing_classes
	var/list/mole_adjustments = list()
	for(var/entry in gas_min)
		var/required_pp = 0
		var/required_moles = 0
		var/safe_min = gas_min[entry]
		var/alert_category = null
		var/alert_type = null
		if(ispath(entry))
			var/datum/breathing_class/class = breathing_classes[entry]
			var/list/gases = class.gases
			var/list/products = class.products
			alert_category = class.low_alert_category
			alert_type = class.low_alert_datum
			for(var/gas in gases)
				var/moles = breath.get_moles(gas)
				var/multiplier = gases[gas]
				mole_adjustments[gas] = (gas in mole_adjustments) ? mole_adjustments[gas] - moles : -moles
				required_pp += PP_MOLES(moles) * multiplier
				required_moles += moles
				if(multiplier > 0)
					var/to_add = moles * multiplier
					for(var/product in products)
						mole_adjustments[product] = (product in mole_adjustments) ? mole_adjustments[product] + to_add : to_add
		else
			required_moles = breath.get_moles(entry)
			required_pp = PP_MOLES(required_moles)
			if(entry in breath_alert_info)
				var/list/alert = breath_alert_info[entry]["not_enough_alert"]
				alert_category = alert["alert_category"]
				alert_type = alert["alert_type"]
			mole_adjustments[entry] = -required_moles
			mole_adjustments[breath_results[entry]] = required_moles
		if(required_pp < safe_min)
			var/multiplier = handle_too_little_breath(H, required_pp, safe_min, required_moles)
			if(required_moles > 0)
				multiplier /= required_moles
			for(var/adjustment in mole_adjustments)
				mole_adjustments[adjustment] *= multiplier
			if(alert_category)
				H.throw_alert(alert_category, alert_type)
		else
			H.failed_last_breath = FALSE
			if(H.health >= H.crit_threshold)
				H.adjustOxyLoss(-breathModifier)
			if(alert_category)
				H.clear_alert(alert_category)
	var/list/danger_reagents = GLOB.gas_data.breath_reagents_dangerous
	for(var/entry in gas_max)
		var/found_pp = 0
		var/datum/breathing_class/breathing_class = entry
		var/datum/reagent/danger_reagent = null
		var/alert_category = null
		var/alert_type = null
		if(ispath(breathing_class))
			breathing_class = breathing_classes[breathing_class]
			alert_category = breathing_class.high_alert_category
			alert_type = breathing_class.high_alert_datum
			danger_reagent = breathing_class.danger_reagent
			found_pp = breathing_class.get_effective_pp(breath)
		else
			danger_reagent = danger_reagents[entry]
			if(entry in breath_alert_info)
				var/list/alert = breath_alert_info[entry]["too_much_alert"]
				alert_category = alert["alert_category"]
				alert_type = alert["alert_type"]
			found_pp = PP(breath, entry)
		if(found_pp > gas_max[entry])
			if(istype(danger_reagent))
				H.reagents.add_reagent(danger_reagent,1)
			var/list/damage_info = (entry in gas_damage) ? gas_damage[entry] : gas_damage["default"]
			var/dam = found_pp / gas_max[entry] * 10
			H.apply_damage_type(clamp(dam, damage_info["min"], damage_info["max"]), damage_info["damage_type"])
			if(alert_category && alert_type)
				H.throw_alert(alert_category, alert_type)
		else if(alert_category)
			H.clear_alert(alert_category)
	var/list/breath_reagents = GLOB.gas_data.breath_reagents
	var/static/datum/reagents/reagents_holder = new
	reagents_holder.clear_reagents()
	reagents_holder.chem_temp = breath.return_temperature()
	for(var/gas in breath.get_gases())
		if(gas in breath_reagents)
			var/datum/reagent/R = breath_reagents[gas]
			reagents_holder.add_reagent(R, breath.get_moles(gas) * initial(R.molarity))
			mole_adjustments[gas] = (gas in mole_adjustments) ? mole_adjustments[gas] - breath.get_moles(gas) : -breath.get_moles(gas)
	reagents_holder.reaction(H, VAPOR, from_gas = 1)
	H.smell(breath)
	for(var/gas in mole_adjustments)
		breath.adjust_moles(gas, mole_adjustments[gas])

	if(breath)	// If there's some other shit in the air lets deal with it here.

	// N2O

		var/SA_pp = PP(breath, GAS_NITROUS)
		if(SA_pp > SA_para_min) // Enough to make us stunned for a bit
			H.Unconscious(6 SECONDS) // 60 gives them one second to wake up and run away a bit!
			if(SA_pp > SA_sleep_min) // Enough to make us sleep as well
				H.voluntary_sleep_until = 0 // Наркоз заменяет добровольный сон.
				// Запас сна перекрывает интервал вдохов, в том числе 16 секунд без клиента, и не накапливается.
				H.Sleeping(NITROUS_SLEEP_DURATION)
		else if(SA_pp > 0.25)	// There is sleeping gas in their lungs, but only a little, so give them a bit of a warning
			if(prob(20))
				H.emote(pick("giggle", "laugh"))
				SEND_SIGNAL(owner, COMSIG_ADD_MOOD_EVENT, "chemical_euphoria", /datum/mood_event/chemical_euphoria)
		else
			owner.clear_mood_event_if_set("chemical_euphoria")

	// BZ

		var/bz_pp = PP(breath, GAS_BZ)
		if(bz_pp > BZ_brain_damage_min)
			H.hallucination += 10
			H.reagents.add_reagent(/datum/reagent/bz_metabolites, clamp(bz_pp, 1, 5))
			if(prob(33))
				H.adjustOrganLoss(ORGAN_SLOT_BRAIN, 3, 150)
		else if(bz_pp > BZ_trip_balls_min)
			H.hallucination += 5
			H.reagents.add_reagent(/datum/reagent/bz_metabolites, clamp(bz_pp, 1, 5))

	// Nitryl
		var/nitryl_pp = PP(breath,GAS_NITRYL)
		if(nitryl_pp > 0.0001)
			if (prob(nitryl_pp))
				to_chat(H, "<span class='alert'>Your mouth feels like it's burning!</span>")
			if (nitryl_pp >40)
				H.emote("gasp")
				H.adjustFireLoss(10)
				if (prob(nitryl_pp/2))
					to_chat(H, "<span class='alert'>Your throat closes up!</span>")
					H.silent = max(H.silent, 3)
			else
				H.adjustFireLoss(nitryl_pp/2)
		gas_breathed = breath.get_moles(GAS_NITRYL)
		if (gas_breathed > gas_stimulation_min)
			H.reagents.add_reagent(/datum/reagent/nitryl,1)

		breath.adjust_moles(GAS_NITRYL, -gas_breathed)

	// Freon — burn damage + slowdown (reagent from breath_reagent)
		gas_breathed = breath.get_moles(GAS_FREON)
		if (gas_breathed > 0.0001)
			var/freon_pp = PP(breath, GAS_FREON)
			if (prob(freon_pp))
				to_chat(H, "<span class='alert'>Your mouth feels like it's burning!</span>")
			if (freon_pp > 40)
				H.emote("gasp")
				H.adjustFireLoss(15)
				if (prob(freon_pp / 2))
					to_chat(H, "<span class='alert'>Your throat closes up!</span>")
					H.silent = max(H.silent, 6)
			else
				H.adjustFireLoss(freon_pp / 4)

	// Halon — oxyloss on inhale (reagent from breath_reagent)
		gas_breathed = breath.get_moles(GAS_HALON)
		if (gas_breathed > 0.0001)
			var/halon_pp = PP(breath, GAS_HALON)
			if(halon_pp > gas_stimulation_min)
				H.adjustOxyLoss(5)

	// Nitrium — speed boost at moderate concentrations, side effects at high pressure
		gas_breathed = breath.get_moles(GAS_NITRIUM)
		if (gas_breathed > 0.0001)
			var/nitrium_pp = PP(breath, GAS_NITRIUM)
			if(prob(20))
				H.emote("burp")
			if(prob(nitrium_pp) && nitrium_pp > 15)
				H.adjustOrganLoss(ORGAN_SLOT_LUNGS, nitrium_pp * 0.1)
				to_chat(H, "<span class='notice'>You feel a burning sensation in your chest</span>")
			if(nitrium_pp > 5)
				var/existing = H.reagents.get_reagent_amount(/datum/reagent/nitrium_low_metabolization)
				H.reagents.add_reagent(/datum/reagent/nitrium_low_metabolization, max(0, 2 - existing))
			if(nitrium_pp > 10)
				var/existing = H.reagents.get_reagent_amount(/datum/reagent/nitrium_high_metabolization)
				H.reagents.add_reagent(/datum/reagent/nitrium_high_metabolization, max(0, 2 - existing))
			breath.adjust_moles(GAS_NITRIUM, -gas_breathed)

	// Stimulum
		gas_breathed = PP(breath,GAS_STIMULUM)
		if (gas_breathed > gas_stimulation_min)
			var/existing = H.reagents.get_reagent_amount(/datum/reagent/stimulum)
			H.reagents.add_reagent(/datum/reagent/stimulum, max(0, 5 - existing))
		breath.adjust_moles(GAS_STIMULUM, -gas_breathed)

	// Pluoxium — organ healing reagent while knocked out (8x O2 handled by breathing_class)
		var/pluox_pp = PP(breath, GAS_PLUOXIUM)
		if(pluox_pp > gas_stimulation_min)
			var/existing = H.reagents.get_reagent_amount(/datum/reagent/pluoxium)
			H.reagents.add_reagent(/datum/reagent/pluoxium, max(0, 1 - existing))

	// Hyper-noblium
		gas_breathed = breath.get_moles(GAS_HYPERNOB)
		if (gas_breathed > 0.0001)
			var/hypernob_pp = PP(breath, GAS_HYPERNOB)
			if(hypernob_pp > gas_stimulation_min)
				var/existing = H.reagents.get_reagent_amount(/datum/reagent/hypernoblium)
				H.reagents.add_reagent(/datum/reagent/hypernoblium, max(0, 1 - existing))
			breath.adjust_moles(GAS_HYPERNOB, -gas_breathed)

	// Zauker
		gas_breathed = breath.get_moles(GAS_ZAUKER)
		if (gas_breathed > 0.0001)
			var/zauker_pp = PP(breath, GAS_ZAUKER)
			if(zauker_pp > gas_stimulation_min)
				var/existing = H.reagents.get_reagent_amount(/datum/reagent/zauker)
				H.reagents.add_reagent(/datum/reagent/zauker, max(0, 1 - existing))
			breath.adjust_moles(GAS_ZAUKER, -gas_breathed)

	// Healium — кладём реагент в кровь (как заукер выше), а не лечим напрямую:
	// иначе облако газа лечило бесплатно и мимо любого баланса реагента
		gas_breathed = breath.get_moles(GAS_HEALIUM)
		if (gas_breathed > 0.0001)
			var/healium_pp = PP(breath, GAS_HEALIUM)
			if(healium_pp > gas_stimulation_min)
				var/existing = H.reagents.get_reagent_amount(/datum/reagent/healium)
				H.reagents.add_reagent(/datum/reagent/healium, max(0, 1 - existing))
			breath.adjust_moles(GAS_HEALIUM, -gas_breathed)

	// Helium — high-pitched voice
		gas_breathed = breath.get_moles(GAS_HELIUM)
		if (gas_breathed > 0.0001)
			var/helium_pp = PP(breath, GAS_HELIUM)
			if(helium_pp > helium_speech_min)
				if(!helium_voice_active)
					helium_voice_active = TRUE
					RegisterSignal(H, COMSIG_MOB_SAY, PROC_REF(handle_helium_speech))
			else if(helium_voice_active)
				helium_voice_active = FALSE
				UnregisterSignal(H, COMSIG_MOB_SAY, PROC_REF(handle_helium_speech))
			breath.adjust_moles(GAS_HELIUM, -gas_breathed)
		else if(helium_voice_active)
			helium_voice_active = FALSE
			UnregisterSignal(H, COMSIG_MOB_SAY, PROC_REF(handle_helium_speech))

	// Tritium — toxin damage and irradiation chance
		gas_breathed = breath.get_moles(GAS_TRITIUM)
		if (gas_breathed > 0.0001)
			var/trit_pp = PP(breath, GAS_TRITIUM)
			var/moles_visible = MOLES_GAS_VISIBLE * BREATH_PERCENTAGE
			if(gas_breathed > moles_visible)
				H.adjustToxLoss(clamp(gas_breathed * 15, MIN_TOXIC_GAS_DAMAGE, MAX_TOXIC_GAS_DAMAGE))
			if(trit_pp > tritium_irradiation_moles_min)
				var/lerp_scale = min(tritium_irradiation_moles_max, trit_pp - tritium_irradiation_moles_min) / (tritium_irradiation_moles_max - tritium_irradiation_moles_min)
				var/chance = LERP(tritium_irradiation_probability_min, tritium_irradiation_probability_max, lerp_scale)
				if(prob(chance))
					H.radiation += max(trit_pp, 1)
			breath.adjust_moles(GAS_TRITIUM, -gas_breathed)

	// Miasma
		gas_breathed = breath.get_moles(GAS_MIASMA)
		if (gas_breathed > 0.0001)
			var/miasma_pp = PP(breath, GAS_MIASMA)
			if(miasma_pp > MINIMUM_MOLES_DELTA_TO_MOVE)
				if(prob(0.05 * miasma_pp))
					var/datum/disease/advance/miasma_disease = new /datum/disease/advance/random(TRUE, 2, 3)
					miasma_disease.name = "Unknown"
					miasma_disease.try_infect(owner)
				if(!HAS_TRAIT(owner, TRAIT_ANOSMIA))
					switch(miasma_pp)
						if(0.25 to 5)
							SEND_SIGNAL(owner, COMSIG_CLEAR_MOOD_EVENT, "smell")
							if(prob(5))
								to_chat(owner, "<span class='notice'>There is an unpleasant smell in the air.</span>")
						if(5 to 15)
							if(prob(15))
								to_chat(owner, "<span class='warning'>You smell something horribly decayed inside this room.</span>")
								SEND_SIGNAL(owner, COMSIG_ADD_MOOD_EVENT, "smell", /datum/mood_event/disgust/bad_smell)
						if(15 to 30)
							if(prob(5))
								to_chat(owner, "<span class='warning'>The stench of rotting carcasses is unbearable!</span>")
								SEND_SIGNAL(owner, COMSIG_ADD_MOOD_EVENT, "smell", /datum/mood_event/disgust/nauseating_stench)
								owner.vomit()
						if(30 to INFINITY)
							if(prob(15))
								to_chat(owner, "<span class='warning'>The stench of rotting carcasses is unbearable!</span>")
								SEND_SIGNAL(owner, COMSIG_ADD_MOOD_EVENT, "smell", /datum/mood_event/disgust/nauseating_stench)
								owner.vomit()
						else
							SEND_SIGNAL(owner, COMSIG_CLEAR_MOOD_EVENT, "smell")
					owner.adjust_disgust(0.1 * miasma_pp)
			breath.adjust_moles(GAS_MIASMA, -gas_breathed)
		else
			owner.clear_mood_event_if_set("smell")

		handle_breath_temperature(breath, H)
	return TRUE


/obj/item/organ/lungs/proc/handle_too_little_breath(mob/living/carbon/human/H = null, breath_pp = 0, safe_breath_min = 0, true_pp = 0)
	. = 0
	if(!H || !safe_breath_min) //the other args are either: Ok being 0 or Specifically handled.
		return FALSE

	if(prob(20))
		H.emote("gasp")
	if(breath_pp > 0)
		var/ratio = safe_breath_min/breath_pp
		H.adjustOxyLoss(min(5*ratio, HUMAN_MAX_OXYLOSS)) // Don't fuck them up too fast (space only does HUMAN_MAX_OXYLOSS after all!
		H.failed_last_breath = TRUE
		. = true_pp*ratio/6
	else
		H.adjustOxyLoss(HUMAN_MAX_OXYLOSS)
		H.failed_last_breath = TRUE


/obj/item/organ/lungs/proc/handle_breath_temperature(datum/gas_mixture/breath, mob/living/carbon/human/H) // called by human/life, handles temperatures
	var/breath_temperature = breath.return_temperature()

	if(!HAS_TRAIT(H, TRAIT_RESISTCOLD)) // COLD DAMAGE
		var/cold_modifier = H.dna.species.coldmod
		if(breath_temperature < cold_level_3_threshold)
			H.apply_damage_type(cold_level_3_damage*cold_modifier, cold_damage_type)
			H.adjustOrganLoss(ORGAN_SLOT_LUNGS, (cold_level_3_damage*cold_modifier*2))
		if(breath_temperature > cold_level_3_threshold && breath_temperature < cold_level_2_threshold)
			H.apply_damage_type(cold_level_2_damage*cold_modifier, cold_damage_type)
			H.adjustOrganLoss(ORGAN_SLOT_LUNGS, (cold_level_2_damage*cold_modifier*2))
		if(breath_temperature > cold_level_2_threshold && breath_temperature < cold_level_1_threshold)
			H.apply_damage_type(cold_level_1_damage*cold_modifier, cold_damage_type)
			H.adjustOrganLoss(ORGAN_SLOT_LUNGS, (cold_level_1_damage*cold_modifier*2))
		if(breath_temperature < cold_level_1_threshold)
			if(prob(20))
				to_chat(H, "<span class='warning'>You feel [cold_message] in your [name]!</span>")

	if(!HAS_TRAIT(H, TRAIT_RESISTHEAT)) // HEAT DAMAGE
		var/heat_modifier = H.dna.species.heatmod
		if(breath_temperature > heat_level_1_threshold && breath_temperature < heat_level_2_threshold)
			H.apply_damage_type(heat_level_1_damage*heat_modifier, heat_damage_type)
			H.adjustOrganLoss(ORGAN_SLOT_LUNGS, (heat_level_1_damage*heat_modifier*2))
		if(breath_temperature > heat_level_2_threshold && breath_temperature < heat_level_3_threshold)
			H.apply_damage_type(heat_level_2_damage*heat_modifier, heat_damage_type)
			H.adjustOrganLoss(ORGAN_SLOT_LUNGS, (heat_level_2_damage*heat_modifier*2))
		if(breath_temperature > heat_level_3_threshold)
			H.apply_damage_type(heat_level_3_damage*heat_modifier, heat_damage_type)
			H.adjustOrganLoss(ORGAN_SLOT_LUNGS, (heat_level_3_damage*heat_modifier*2))
		if(breath_temperature > heat_level_1_threshold)
			if(prob(20))
				to_chat(H, "<span class='warning'>You feel [hot_message] in your [name]!</span>")

/obj/item/organ/lungs/applyOrganDamage(d, maximum = maxHealth)
	. = ..()
	if(!.)
		return
	if(!failed && organ_flags & ORGAN_FAILING)
		if(owner && owner.stat == CONSCIOUS && !HAS_TRAIT(owner, TRAIT_NOBREATH))
			owner.visible_message("<span class='danger'>[owner] grabs [owner.p_their()] throat, struggling for breath!</span>", \
								"<span class='userdanger'>You suddenly feel like you can't breathe!</span>")
		failed = TRUE
	else if(!(organ_flags & ORGAN_FAILING))
		failed = FALSE

/obj/item/organ/lungs/ipc
	name = "ipc cooling system"
	icon_state = "lungs-c"
	organ_flags = ORGAN_SYNTHETIC
	installed_signals = list(COMSIG_CARBON_COOLING_STATUS = PROC_REF(on_cooling_status))
	ru_name = "система охлаждения"
	var/is_cooling = FALSE
	var/cooling_coolant_drain = 5
	var/next_warn = BLOOD_VOLUME_NORMAL
	var/cooling_rate = 1

/datum/body_modification/organ_lungs_ipc
	item_type = /obj/item/organ/lungs/ipc
	organ_policy = list(
		"base" = /obj/item/organ/lungs/ipc,
		"modifications" = list(/datum/organ_modification/cooling/economical, /datum/organ_modification/cooling/intensive),
	)

/obj/item/organ/lungs/ipc/Remove(special = FALSE)
	. = ..()
	if(. && !owner)
		is_cooling = FALSE
		next_warn = BLOOD_VOLUME_NORMAL

/obj/item/organ/lungs/ipc/proc/on_cooling_status(mob/living/carbon/body, obj/item/device)
	SIGNAL_HANDLER
	if(QDELETED(src) || owner != body || (device && device != src))
		return NONE
	if(organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP))
		return COOLING_INSTALLED | COOLING_FAILED
	return COOLING_INSTALLED | (is_cooling ? COOLING_ACTIVE : NONE)

/obj/item/organ/lungs/ipc/emp_act(severity)
	var/mob/living/carbon/body = owner
	. = ..()
	if((. & EMP_PROTECT_SELF) || QDELETED(body) || QDELETED(src) || owner != body)
		return
	to_chat(body, span_warning("Обнаружена неисправность системы охлаждения!"))
	switch(severity)
		if(1 to 50)
			body.adjust_bodytemperature(30 * TEMPERATURE_DAMAGE_COEFFICIENT)
		if(50 to INFINITY)
			body.adjust_bodytemperature(100 * TEMPERATURE_DAMAGE_COEFFICIENT)
	if(prob(10))
		organ_flags |= ORGAN_SYNTHETIC_EMP
		is_cooling = FALSE
		if(!isnull(thermal_regulation_for(body).coolant_level(body)))
			to_chat(body, span_userdanger("Система охлаждения выходит из строя. Срочно замените её!"))

/obj/item/organ/lungs/ipc/ui_action_click(mob/user, actiontype)
	var/mob/living/carbon/body = owner
	if(user != body || QDELETED(body))
		return
	var/datum/thermal_regulation/model = thermal_regulation_for(body)
	if(owner != body || QDELETED(body) || QDELETED(src))
		return
	var/volume = model.coolant_level(body)
	if(isnull(volume) || (organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP)))
		is_cooling = FALSE
		to_chat(user, span_notice("Система активного охлаждения недоступна."))
		return
	if(!is_cooling && volume < cooling_coolant_drain)
		to_chat(user, span_warning("Для запуска охлаждения не хватает гидравлической жидкости."))
		return
	is_cooling = !is_cooling
	to_chat(user, span_notice("Активное охлаждение [is_cooling ? "включено" : "выключено"]. Уровень гидравлической жидкости — [round(volume / BLOOD_VOLUME_NORMAL * 100, 0.1)]%."))
	next_warn = max(next_warn, volume - BLOOD_VOLUME_NORMAL * 0.1)

/obj/item/organ/lungs/ipc/on_life(seconds, times_fired)
	var/mob/living/carbon/body = owner
	. = ..()
	if(!is_cooling || QDELETED(body) || QDELETED(src) || owner != body)
		return
	if(!. || (organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP)) || body.stat >= SOFT_CRIT)
		is_cooling = FALSE
		to_chat(body, span_warning("Защита отключила активное охлаждение."))
		return
	var/datum/thermal_regulation/model = thermal_regulation_for(body)
	if(owner != body || QDELETED(body) || QDELETED(src) || !is_cooling)
		return
	var/volume = model.coolant_level(body)
	if(isnull(volume) || volume < cooling_coolant_drain)
		is_cooling = FALSE
		to_chat(body, span_warning("Активное охлаждение отключено. Проверьте контур и запас гидравлической жидкости."))
		return
	var/difference = body.bodytemperature - T20C
	if(abs(difference) < SYNTH_ACTIVE_COOLING_TEMP_BOUNDARY)
		return
	var/datum/gas_mixture/air = body.loc?.return_air()
	var/efficiency = model.cooling_efficiency(body, model.ambient_efficiency(body, air))
	var/actual_drain = cooling_coolant_drain * max(1 - efficiency, 0.2)
	if(!air || air.return_pressure() < ONE_ATMOSPHERE * SYNTH_ACTIVE_COOLING_LOW_PRESSURE_THRESHOLD)
		actual_drain *= SYNTH_ACTIVE_COOLING_LOW_PRESSURE_PENALTY
	volume = model.draw_coolant(body, actual_drain)
	if(isnull(volume) || QDELETED(body) || QDELETED(src) || owner != body)
		return
	if(difference > 0)
		body.adjust_bodytemperature(cooling_rate * clamp((T0C - body.bodytemperature) * max(efficiency, 0.5) / BODYTEMP_COLD_DIVISOR, BODYTEMP_COOLING_MAX, -SYNTH_ACTIVE_COOLING_MIN_ADJUSTMENT))
	else
		body.adjust_bodytemperature(cooling_rate * clamp(-difference * max(efficiency, 0.5) / BODYTEMP_HEAT_DIVISOR, SYNTH_ACTIVE_COOLING_MIN_ADJUSTMENT, BODYTEMP_HEATING_MAX))
	if(volume <= next_warn)
		var/message = "Уровень гидравлической жидкости снизился до [round(volume / BLOOD_VOLUME_NORMAL * 100, 0.1)]%."
		to_chat(body, volume > BLOOD_VOLUME_BAD ? span_notice(message) : span_warning(message))
		next_warn -= BLOOD_VOLUME_NORMAL * 0.1

/obj/item/organ/lungs/plasmaman
	name = "plasma filter"
	desc = "A spongy rib-shaped mass for filtering plasma from the air."
	icon_state = "lungs-plasma"
	breathing_class = BREATH_PLASMA
	maxHealth = INFINITY//I don't understand how plamamen work, so I'm not going to try t give them special lungs atm
	ru_name = "плазменный фильтр"

/datum/body_modification/organ_lungs_plasmaman
	item_type = /obj/item/organ/lungs/plasmaman
	organ_policy = list(
		"base" = /obj/item/organ/lungs/plasmaman,
		"modifications" = list(/datum/organ_modification/breathing),
	)

/obj/item/organ/lungs/plasmaman/populate_gas_info()
	..()
	gas_max -= GAS_PLASMA

/obj/item/organ/lungs/cybernetic
	name = "basic cybernetic lungs"
	desc = "A basic cybernetic version of the lungs found in traditional humanoid entities."
	icon_state = "lungs-c"
	organ_flags = ORGAN_SYNTHETIC
	maxHealth = STANDARD_ORGAN_THRESHOLD * 0.5

	var/emp_vulnerability = 1 //The value the severity of emps are divided by to determine the likelihood of permanent damage.

/datum/body_modification/organ_lungs_cybernetic
	item_type = /obj/item/organ/lungs/cybernetic
	option = list("id" = "cyber", "label" = "Кибернетические", "cost" = 0, "path" = /obj/item/organ/lungs/cybernetic)

/obj/item/organ/lungs/cybernetic/tier2
	name = "cybernetic lungs"
	desc = "A cybernetic version of the lungs found in traditional humanoid entities. Allows for greater intakes of oxygen than organic lungs, requiring slightly less pressure."
	icon_state = "lungs-c-u"
	maxHealth = 1.5 * STANDARD_ORGAN_THRESHOLD
	safe_breath_min = 13
	safe_breath_max = 100
	emp_vulnerability = 2
	smell_sensitivity = 1.5

/datum/body_modification/organ_lungs_cybernetic_tier2
	item_type = /obj/item/organ/lungs/cybernetic/tier2
	option = list("id" = "tier2", "label" = "Кибернетические II", "cost" = 1, "path" = /obj/item/organ/lungs/cybernetic/tier2)

/obj/item/organ/lungs/cybernetic/tier3
	name = "upgraded cybernetic lungs"
	desc = "A more advanced version of the stock cybernetic lungs. Features the ability to filter out various airbourne toxins and carbon dioxide even at heavy levels."
	icon_state = "lungs-c-u2"
	maxHealth = 2 * STANDARD_ORGAN_THRESHOLD
	safe_breath_min = 4 //You could literally be breathing the thinnest amount of oxygen and be fine
	safe_breath_max = 250 //Or be in an enriched oxygen room for that matter
	gas_max = list(
		GAS_PLASMA = 30,
		GAS_CO2 = 30,
		GAS_METHYL_BROMIDE = 10
	)
	SA_para_min = 30
	SA_sleep_min = 50
	BZ_brain_damage_min = 30
	emp_vulnerability = 3
	smell_sensitivity = 2

	cold_level_1_threshold = 200
	cold_level_2_threshold = 140
	cold_level_3_threshold = 100
	maxHealth = 550

/datum/body_modification/organ_lungs_cybernetic_tier3
	item_type = /obj/item/organ/lungs/cybernetic/tier3
	option = list("id" = "tier3", "label" = "Кибернетические III", "cost" = 2, "path" = /obj/item/organ/lungs/cybernetic/tier3)

/obj/item/organ/lungs/cybernetic/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	// У базовой модели риск малого взрыва растёт с силой ЭМИ: 50% при severity 100.
	try_basic_cybernetic_detonation(severity * 0.5)
	if(!COOLDOWN_FINISHED(src, severe_cooldown)) //So we cant just spam emp to kill people.
		owner.losebreath += 20
		COOLDOWN_START(src, severe_cooldown, 30 SECONDS)
	if(prob(severity/emp_vulnerability)) //Chance of permanent effects
		organ_flags |= ORGAN_SYNTHETIC_EMP //Starts organ faliure - gonna need replacing soon.

/obj/item/organ/lungs/ashwalker
	name = "ash lungs"
	desc = "blackened lungs identical from specimens recovered from lavaland, unsuited to higher air pressures."
	icon_state = "lungs-ll"
	safe_breath_min = 3 //able to handle much thinner oxygen, something something ash storm adaptation
	safe_breath_max = 18 // Air standards is 22kPa of O2, LL is 14kPa

	cold_level_1_threshold = 280 // Ash Lizards can't take the cold very well, station air is only just warm enough
	cold_level_2_threshold = 240
	cold_level_3_threshold = 200

	heat_level_1_threshold = 400 // better adapted for heat, obv. Lavaland standard is 300
	heat_level_2_threshold = 600 // up 200 from level 1, 1000 is silly but w/e for level 3

/datum/body_modification/organ_lungs_ashwalker
	item_type = /obj/item/organ/lungs/ashwalker
	organ_policy = list(
		"base" = /obj/item/organ/lungs/ashwalker,
		"modifications" = list(/datum/organ_modification/breathing, /datum/organ_modification/heat_exchange),
	)

/obj/item/organ/lungs/ashwalker/populate_gas_info()
	// humans usually breathe 21 but require 16/17, so 80% - 1, which is more lenient but it's fine
	#define SAFE_THRESHOLD_RATIO 0.8
	var/datum/gas_mixture/breath = SSair.planetary[LAVALAND_DEFAULT_ATMOS] // y'all know
	if(breath == null)
		return
	if(breath.get_moles(GAS_METHANE) > 0.1)
		breathing_class = BREATH_METHANE
	var/pressure = breath.return_pressure()
	var/total_moles = breath.total_moles()
	for(var/id in breath.get_gases())
		var/this_pressure = PP(breath, id)
		if(id in gas_min)
			var/req_pressure = (this_pressure * SAFE_THRESHOLD_RATIO) - 1
			if(req_pressure > 0)
				gas_min[id] = req_pressure
			else
				gas_min -= id // if there's not even enough of the gas to register, we shouldn't need it
		if(id in gas_max)
			gas_max[id] += this_pressure
	var/bz = breath.get_moles(GAS_BZ) // snowflaked cause it's got special behavior, of course
	if(bz)
		BZ_trip_balls_min += bz
		BZ_brain_damage_min += bz

	gas_max[GAS_N2] = max(15, PP(breath, GAS_N2) + 3) // don't want ash lizards breathing on station; sometimes they might be able to, though
	var/datum/breathing_class/class = GLOB.gas_data.breathing_classes[breathing_class]
	var/o2_pp = class.get_effective_pp(breath)
	safe_breath_min = min(3, 0.3 * o2_pp)
	safe_breath_max = max(18, 1.3 * o2_pp + 1)
	..()
	#undef SAFE_THRESHOLD_RATIO

/obj/item/organ/lungs/slime
	name = "slime vacuole"
	ru_name = "вакуоль слайма"
	ru_name_capital = "Вакуоль слайма"
	icon_state = "lungs-s"
	desc = "Крупный органоид, запасающий кислород и другие важные газы, а также усваивающий плазму."
	zone = BODY_ZONE_CHEST
	organ_flags = ORGAN_UNREMOVABLE

	cold_level_1_threshold = 285
	cold_level_2_threshold = 260
	cold_level_3_threshold = 230

	maxHealth = 250
	var/plasma_absorption_multiplier = 1

/datum/body_modification/organ_lungs_slime
	item_type = /obj/item/organ/lungs/slime
	organ_policy = list(
		"base" = /obj/item/organ/lungs/slime,
		"modifications" = list(/datum/organ_modification/breathing, /datum/organ_modification/plasma_absorption),
	)

/obj/item/organ/lungs/slime/populate_gas_info()
	. = ..()
	gas_max -= GAS_PLASMA

/obj/item/organ/lungs/slime/check_breath(datum/gas_mixture/breath, mob/living/carbon/human/H)
	. = ..()
	if(!. || !breath)
		return
	var/total_moles = breath.total_moles()
	if(!total_moles)
		return
	var/pressure = breath.return_pressure()
	var/plasma_pp = PP(breath, GAS_PLASMA)
	absorb_plasma(0.2 * plasma_pp * plasma_absorption_multiplier)

/obj/item/organ/lungs/slime/proc/absorb_plasma(amount)
	if(!owner || owner.stat == DEAD)
		return
	owner.blood_volume = min(BLOOD_VOLUME_MAXIMUM, owner.blood_volume + amount)

/obj/item/organ/lungs/ashwalker/populate_gas_info()
	..()
	gas_max -= GAS_PLASMA

/obj/item/organ/lungs/yamerol
	name = "Yamerol lungs"
	desc = "A temporary pair of lungs made from self assembling yamerol molecules."
	maxHealth = 200
	color = "#68e83a"

/obj/item/organ/lungs/yamerol/on_life()
	. = ..()
	if(.)
		applyOrganDamage(2) //Yamerol lungs are temporary

/obj/item/organ/lungs/proc/handle_helium_speech(mob/living/carbon/breather, list/speech_args)
	SIGNAL_HANDLER
	speech_args[SPEECH_SPANS] |= SPAN_SMALL_VOICE

#undef PP
#undef PP_MOLES
#undef NITROUS_SLEEP_DURATION

/obj/item/organ/lungs/scan_damage(datum/medical_scan/scan)
	if(organ_flags & ORGAN_FAILING)
		return span_alert("Лёгкие не обеспечивают дыхание. Угроза удушья.")
	if(damage > high_threshold)
		return span_alert("Газообмен значительно затруднён. Риск дыхательной недостаточности.")
	if(damage > low_threshold && scan.advanced)
		return span_alert("Газообмен затруднён. Дыхательный резерв снижен.")
	if(damage && scan.advanced)
		return span_info("Газообмен сохранён. Дыхательный резерв снижен.")
	return ..()

/obj/item/organ/lungs/ipc/scan_damage(datum/medical_scan/scan)
	if(organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP))
		return span_alert("Контур охлаждения неисправен. Активное охлаждение недоступно.")
	if(damage > high_threshold || (damage && scan.advanced))
		return span_info("Активное охлаждение [is_cooling ? "включено" : "выключено"].")

/obj/item/organ/lungs/lizard
	name = "reptilian lungs"
	desc = "Дыхательный орган рептилии. Сохраняет потребность в кислороде."
	ru_name = "лёгкие рептилии"

/datum/body_modification/organ_lungs_lizard
	item_type = /obj/item/organ/lungs/lizard
	organ_policy = list(
		"base" = /obj/item/organ/lungs/lizard,
		"modifications" = list(/datum/organ_modification/breathing, /datum/organ_modification/heat_exchange),
		"replacements" = list(/obj/item/organ/lungs),
	)

/obj/item/organ/lungs/tracheal
	name = "tracheal network"
	desc = "Разветвлённый дыхательный орган насекомого, усваивающий кислород."
	ru_name = "трахейная сеть"

/datum/body_modification/organ_lungs_tracheal
	item_type = /obj/item/organ/lungs/tracheal
	organ_policy = list(
		"base" = /obj/item/organ/lungs/tracheal,
		"modifications" = list(/datum/organ_modification/breathing, /datum/organ_modification/gas_filter),
		"replacements" = list(/obj/item/organ/lungs),
	)

/obj/item/organ/lungs/arachnid
	name = "book lungs"
	desc = "Пластинчатый дыхательный орган паукообразного, усваивающий кислород."
	ru_name = "лёгочные мешки"

/datum/body_modification/organ_lungs_arachnid
	item_type = /obj/item/organ/lungs/arachnid
	organ_policy = list(
		"base" = /obj/item/organ/lungs/arachnid,
		"modifications" = list(/datum/organ_modification/breathing, /datum/organ_modification/reinforced),
		"replacements" = list(/obj/item/organ/lungs),
	)

/obj/item/organ/lungs/teshari
	name = "teshari air sacs"
	desc = "Компактный дыхательный орган тешари с кислородным газообменом."
	ru_name = "воздушные мешки тешари"

/datum/body_modification/organ_lungs_teshari
	item_type = /obj/item/organ/lungs/teshari
	organ_policy = list(
		"base" = /obj/item/organ/lungs/teshari,
		"modifications" = list(/datum/organ_modification/breathing, /datum/organ_modification/gas_filter),
		"replacements" = list(/obj/item/organ/lungs),
	)

/obj/item/organ/lungs/shrimp
	name = "branchial chambers"
	desc = "Жаберные камеры креветки, приспособленные к газообмену с воздухом. Для дыхания им нужен кислород."
	ru_name = "жаберные камеры"

/datum/body_modification/organ_lungs_shrimp
	item_type = /obj/item/organ/lungs/shrimp
	organ_policy = list(
		"base" = /obj/item/organ/lungs/shrimp,
		"modifications" = list(/datum/organ_modification/breathing, /datum/organ_modification/gas_filter),
		"replacements" = list(/obj/item/organ/lungs),
	)

/obj/item/organ/lungs/pod
	name = "respiratory nodules"
	desc = "Газообменные ткани растения. Фотосинтез не отменяет потребность этого организма в дыхании."
	ru_name = "дыхательные клубеньки"

/datum/body_modification/organ_lungs_pod
	item_type = /obj/item/organ/lungs/pod
	organ_policy = list(
		"base" = /obj/item/organ/lungs/pod,
		"modifications" = list(/datum/organ_modification/breathing, /datum/organ_modification/heat_exchange),
		"replacements" = list(/obj/item/organ/lungs),
	)

/obj/item/organ/lungs/ethereal
	name = "electrolytic lungs"
	desc = "Газообменный орган эфириала. Электрическое питание не заменяет дыхание."
	ru_name = "электролитические лёгкие"

/datum/body_modification/organ_lungs_ethereal
	item_type = /obj/item/organ/lungs/ethereal
	organ_policy = list(
		"base" = /obj/item/organ/lungs/ethereal,
		"modifications" = list(/datum/organ_modification/breathing, /datum/organ_modification/heat_exchange),
		"replacements" = list(/obj/item/organ/lungs),
	)
