/obj/item/assembly/health
	name = "health sensor"
	desc = "Used for scanning and monitoring health."
	icon_state = "health"
	custom_materials = list(/datum/material/iron=800, /datum/material/glass=200)
	attachable = TRUE

	var/scanning = FALSE
	var/health_scan
	var/alarm_health = HEALTH_THRESHOLD_CRIT

/obj/item/assembly/health/Initialize(mapload)
	. = ..()
	var/static/list/connections = list(COMSIG_CARBON_STATUS_TAB = PROC_REF(show_health))
	AddElement(/datum/element/connect_loc, connections)

/obj/item/assembly/health/proc/show_health(mob/living/carbon/body, list/lines)
	SIGNAL_HANDLER
	// Несколько датчиков в инвентаре показывают одну строку даже при выключенной тревоге.
	if(QDELETED(src) || loc != body || (locate(/obj/item/assembly/health) in body) != src)
		return
	var/list/reading = request_medical_scan(null, body, MEDICAL_SCAN_SENSOR)
	if(!QDELETED(src) && loc == body && isnum(reading?["absoluteHealth"]))
		lines += "Здоровье: [reading["absoluteHealth"]]"

/obj/item/assembly/health/examine(mob/user)
	. = ..()
	. += "Use it in hand to turn it off/on and Alt-click to swap between \"detect death\" mode and \"detect critical state\" mode."
	. += "[src.scanning ? "The sensor is on and you can see [health_scan] displayed on the screen" : "The sensor is off"]."

/obj/item/assembly/health/activate()
	if(!..())
		return FALSE//Cooldown check
	toggle_scan()
	return TRUE

/obj/item/assembly/health/toggle_secure()
	secured = !secured
	if(secured && scanning) //scanning state survives the unsecure/attach cycle, processing just pauses while unsecured
		START_PROCESSING(SSobj, src)
	else
		STOP_PROCESSING(SSobj, src)
	update_icon()
	return secured

/obj/item/assembly/health/AltClick(mob/living/user)
	if(alarm_health == HEALTH_THRESHOLD_CRIT)
		alarm_health = HEALTH_THRESHOLD_DEAD
		to_chat(user, "<span class='notice'>You toggle [src] to \"detect death\" mode.</span>")
	else
		alarm_health = HEALTH_THRESHOLD_CRIT
		to_chat(user, "<span class='notice'>You toggle [src] to \"detect critical state\" mode.</span>")

/obj/item/assembly/health/proc/monitored_body()
	RETURN_TYPE(/mob/living)
	var/atom/current = connected?.holder || src
	while(current && !ismob(current))
		current = current.loc
	return isliving(current) ? current : null

/obj/item/assembly/health/process()
	if(!scanning || !secured)
		return
	var/mob/living/body = monitored_body()
	var/list/reading = body ? request_medical_scan(null, body, MEDICAL_SCAN_SENSOR) : null
	if(QDELETED(src) || !scanning || !secured || QDELETED(body) || monitored_body() != body || !isnum(reading?["absoluteHealth"]))
		health_scan = null
		return
	health_scan = reading["absoluteHealth"]
	if(health_scan > alarm_health)
		return
	pulse()
	if(QDELETED(src))
		return
	audible_message("[icon2html(src, hearers(src))] *бип* *бип* *бип*")
	playsound(src, 'sound/machines/triple_beep.ogg', ASSEMBLY_BEEP_VOLUME, TRUE)
	if(scanning)
		toggle_scan()

/obj/item/assembly/health/proc/toggle_scan()
	if(!secured)
		return FALSE
	scanning = !scanning
	if(scanning)
		START_PROCESSING(SSobj, src)
	else
		STOP_PROCESSING(SSobj, src)
	return

/obj/item/assembly/health/attack_self(mob/user)
	. = ..()
	to_chat(user, "<span class='notice'>You toggle [src] [src.scanning ? "off" : "on"].</span>")
	toggle_scan()
