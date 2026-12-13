/datum/round_event_control/anomaly
	name = "Anomaly: Energetic Flux"
	typepath = /datum/round_event/anomaly

	min_players = 30
	// База аномалий - одновременно живое событие: слабый флюкс (harmful-тайминги вместо
	// dangerous у Hyper-Energetic). В tg заглушена max_occurrences = 0, у нас включена по
	// просьбе прода; подтипы всё равно ставят enabled явно (наследование не полагается на базу).
	enabled = TRUE
	max_occurrences = 5
	weight = 15
	earliest_start = 10 MINUTES
	category = EVENT_CATEGORY_ANOMALIES
	severity = DIRECTOR_SEVERITY_MODERATE // дефолт категории ANOMALIES - MAJOR, слабый флюкс им не является
	family = "anomaly" // наследуется всеми аномалиями: общий фолл-офф, раунд не превращается в парад аномалий
	description = "This anomaly shocks and explodes. Weak variant of the Hyper-Energetic Flux."
	admin_setup = list(/datum/event_admin_setup/set_location/anomaly)

/datum/round_event/anomaly
	start_when = ANOMALY_START_HARMFUL_TIME
	announce_when = ANOMALY_ANNOUNCE_HARMFUL_TIME
	var/area/impact_area
	var/datum/anomaly_placer/placer = new()
	var/obj/effect/anomaly/anomaly_path = /obj/effect/anomaly/flux
	///The admin-chosen spawn location.
	var/turf/spawn_location
	/// Подтипы с ANOMALY_ANNOUNCE_DANGEROUS_TEXT поднимают зелёный код при появлении.
	var/raise_orange_alert = FALSE

/datum/round_event/anomaly/announce(fake)
	// False Alarm creates an event and calls announce(TRUE) without start(). A
	// normal anomaly has already selected impact_area in start(), but the fake
	// path still needs a plausible area for its announcement.
	if(!impact_area)
		impact_area = spawn_location ? get_area(spawn_location) : placer.findValidArea(fail_silently = TRUE)
	if(!impact_area)
		message_admins("Объявление аномалии пропущено: подходящей зоны воздействия не нашлось.")
		return
	priority_announce("Обнаружен гипер-энергетический поток на [ANOMALY_ANNOUNCE_DANGEROUS_TEXT] [impact_area.name].", "ВНИМАНИЕ: АРХ-АНОМАЛИЯ", 'sound/announcer/classic/anomaly/anomaly_flux.ogg')

/datum/round_event/anomaly/start()
	var/turf/anomaly_turf
	if(spawn_location)
		impact_area = get_area(spawn_location)
		anomaly_turf = spawn_location
	else
		impact_area = placer.findValidArea()
		anomaly_turf = placer.findValidTurf(impact_area)

	if(!anomaly_turf)
		return

	. = new anomaly_path(anomaly_turf)
	if(.)
		// Базовый флюкс тоже использует опасный анонс; прочие подтипы включают флаг явно.
		if((type == /datum/round_event/anomaly || raise_orange_alert) && GLOB.security_level == SEC_LEVEL_GREEN)
			SSsecurity_level.set_level(SEC_LEVEL_ORANGE)
		apply_anomaly_properties(.)
		announce_to_ghosts(.)

/// Make any further post-creation modifications to the anomaly
/datum/round_event/anomaly/proc/apply_anomaly_properties(obj/effect/anomaly/new_anomaly)
	return

/datum/event_admin_setup/set_location/anomaly
	input_text = "Spawn anomaly at your current location?"

/datum/event_admin_setup/set_location/anomaly/apply_to_event(datum/round_event/anomaly/event)
	event.spawn_location = chosen_turf

