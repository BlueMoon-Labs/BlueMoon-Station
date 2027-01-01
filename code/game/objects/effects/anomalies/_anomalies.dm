//Anomalies, used for anomaly events. Anomalies cause adverse effects on their surroundings and can be mitigated by signalling their respective frequency.
/obj/effect/anomaly
	name = "anomaly"
	desc = "Загадочная аномалия, обычно наблюдаемая только в той области космоса, вокруг которой вращается станция..."
	icon_state = "bhole3"
	density = FALSE
	anchored = TRUE
	light_range = 3

	var/obj/item/assembly/signaler/anomaly/aSignal = /obj/item/assembly/signaler/anomaly
	var/obj/item/raw_anomaly_core/raw_core
	var/area/impact_area

	var/lifespan = ANOMALY_COUNTDOWN_TIMER
	var/death_time

	var/countdown_colour
	var/obj/effect/countdown/anomaly/countdown

	/// Do we drop a core when we're neutralized?
	var/drops_core = TRUE
	///Do we keep on living forever?
	var/immortal = FALSE
	///Do we stay in one place?
	var/immobile = FALSE

/obj/effect/anomaly/Initialize(mapload, new_lifespan)
	. = ..()

	START_PROCESSING(SSobj, src)
	impact_area = get_area(src)

	if (!impact_area)
		return INITIALIZE_HINT_QDEL

	if(aSignal)
		aSignal = new aSignal(src)
		aSignal.code = rand(1,100)
		aSignal.anomaly_type = type

		aSignal.set_frequency(sanitize_frequency(rand(MIN_FREE_FREQ, MAX_FREE_FREQ), free = TRUE))

	if(new_lifespan)
		lifespan = new_lifespan
	death_time = world.time + lifespan
	countdown = new(src)
	if(countdown_colour)
		countdown.color = countdown_colour
	if(immortal)
		return
	countdown.start()

/obj/effect/anomaly/vv_edit_var(vname, vval)
	. = ..()
	if(vname == NAMEOF(src, immortal))
		if(vval)
			countdown.stop()
		else
			countdown.start()

/obj/effect/anomaly/process(seconds_per_tick)
	anomalyEffect(seconds_per_tick)
	if(death_time < world.time && !immortal)
		if(loc)
			detonate()
		qdel(src)

/obj/effect/anomaly/Destroy()
	STOP_PROCESSING(SSobj, src)
	QDEL_NULL(countdown)
	QDEL_NULL(aSignal)
	return ..()

/obj/effect/anomaly/proc/anomalyEffect(seconds_per_tick)
	if(!immobile && SPT_PROB(ANOMALY_MOVECHANCE, seconds_per_tick))
		step(src,pick(GLOB.alldirs))

/obj/effect/anomaly/proc/detonate()
	return

///Аномалия - поле, а не предмет: этажом ниже она не падает, независимо от якоря и гравитации.
/obj/effect/anomaly/can_z_move(direction, turf/start, turf/destination, z_move_flags = ZMOVE_FLIGHT_FLAGS, mob/living/rider)
	if(z_move_flags & ZMOVE_FALL_CHECKS)
		return FALSE
	return ..()

/obj/effect/anomaly/ex_act(severity, target)
	if(severity >= EXPLODE_DEVASTATE)
		qdel(src)
		return TRUE

	return FALSE

/obj/effect/anomaly/proc/anomalyNeutralize(neutralized_via_signal = TRUE)
	new /obj/effect/particle_effect/smoke/bad(loc)

	if(drops_core)
		if(!aSignal)
			stack_trace("An anomaly ([src]) exists that drops a core, yet has no core!")
		else
			if(!neutralized_via_signal || !raw_core) // Фоллбек: если добавят аному без сырого ядра, выпадет целое
				aSignal.forceMove(drop_location())
			else
				new raw_core(drop_location())
			aSignal = null
			raw_core = null
	// else, anomaly core gets deleted by qdel(src).

	qdel(src)

/obj/effect/anomaly/attackby(obj/item/weapon, mob/user, params)
	if(weapon.tool_behaviour == TOOL_ANALYZER && aSignal)
		to_chat(user, span_notice("Анализ... Нестабильное поле вокруг [src] колеблется флуктуациями частоты [format_frequency(aSignal.frequency)] и кода [aSignal.code]."))
		return TRUE

	return ..()

///Stabilize an anomaly, letting it stay around forever or untill destabilizes by a player. An anomaly without a core can't be signalled, but can be destabilized
/obj/effect/anomaly/proc/stabilize(anchor = FALSE, has_core = TRUE)
	immortal = TRUE
	name = (has_core ? "stable " : "hollow ") + name
	if(!has_core)
		drops_core = FALSE
		QDEL_NULL(aSignal)
	immobile = anchor
