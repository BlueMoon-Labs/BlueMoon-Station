/obj/machinery/atmospherics/components/unary/passive_vent
	icon_state = "passive_vent_map-3"

	name = "passive vent"
	desc = "Открытый вентиляционный канал."
	can_unwrench = TRUE

	level = 1
	layer = GAS_SCRUBBER_LAYER

	pipe_state = "pvent"

/obj/machinery/atmospherics/components/unary/passive_vent/update_icon_nopipes()
	cut_overlays()
	if(showpipe)
		var/image/cap = getpipeimage(icon, "vent_cap", initialize_directions, piping_layer = piping_layer)
		add_overlay(cap)
	icon_state = "passive_vent"

/obj/machinery/atmospherics/components/unary/passive_vent/process_atmos()
	..()
	var/turf/location = get_turf(loc)
	if(isclosedturf(location))
		return

	var/active = FALSE

	var/datum/gas_mixture/external = location.return_air()
	var/datum/gas_mixture/internal = airs[1]
	if(!external || !internal)
		return
	var/external_pressure = external.return_pressure()
	var/internal_pressure = internal.return_pressure()
	var/pressure_delta = abs(external_pressure - internal_pressure)

	if(pressure_delta > 0.5)
		if(external.gc_share)
			if(internal_pressure > external_pressure)
				var/total_volume = internal.return_volume() + external.return_volume()
				var/vent_fraction = total_volume > 0 ? clamp(external.return_volume() / total_volume, 0, 1) : 0
				if(vent_fraction > 0)
					active = internal.vent_ratio(vent_fraction)
		else
			equalize_all_gases_in_list(list(internal, external))
			active = TRUE

	if(active)
		air_update_turf()
		update_parents()

/obj/machinery/atmospherics/components/unary/passive_vent/can_crawl_through()
	return TRUE

/obj/machinery/atmospherics/components/unary/passive_vent/layer1
	piping_layer = 1
	icon_state = "passive_vent_map-1"

/obj/machinery/atmospherics/components/unary/passive_vent/layer2
	piping_layer = 2
	icon_state = "passive_vent_map-2"

/obj/machinery/atmospherics/components/unary/passive_vent/layer4
	piping_layer = 4
	icon_state = "passive_vent_map-4"

/obj/machinery/atmospherics/components/unary/passive_vent/layer5
	piping_layer = 5
	icon_state = "passive_vent_map-5"
