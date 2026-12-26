/obj/machinery/atmospherics/components/unary/relief_valve
	name = "pressure relief valve"
	desc = "Клапан, выпускающий газ в атмосферу при достижении заданного давления и закрывающийся после его падения ниже другого порога."
	icon = 'icons/obj/atmospherics/components/relief_valve.dmi'
	icon_state = "relief_valve-e-map"
	can_unwrench = TRUE
	interaction_flags_machine = INTERACT_MACHINE_OFFLINE | INTERACT_MACHINE_WIRES_IF_OPEN | INTERACT_MACHINE_ALLOW_SILICON | INTERACT_MACHINE_OPEN_SILICON | INTERACT_MACHINE_SET_MACHINE
	var/opened = FALSE
	var/open_pressure = ONE_ATMOSPHERE * 3
	var/close_pressure = ONE_ATMOSPHERE
	pipe_state = "relief_valve-e"

// No per-layer map sprite for this one, so the offset is spelled out instead.
/obj/machinery/atmospherics/components/unary/relief_valve/layer1
	piping_layer = 1
	pixel_x = (1 - PIPING_LAYER_DEFAULT) * PIPING_LAYER_P_X
	pixel_y = (1 - PIPING_LAYER_DEFAULT) * PIPING_LAYER_P_Y

/obj/machinery/atmospherics/components/unary/relief_valve/layer2
	piping_layer = 2
	pixel_x = (2 - PIPING_LAYER_DEFAULT) * PIPING_LAYER_P_X
	pixel_y = (2 - PIPING_LAYER_DEFAULT) * PIPING_LAYER_P_Y

/obj/machinery/atmospherics/components/unary/relief_valve/layer4
	piping_layer = 4
	pixel_x = (4 - PIPING_LAYER_DEFAULT) * PIPING_LAYER_P_X
	pixel_y = (4 - PIPING_LAYER_DEFAULT) * PIPING_LAYER_P_Y

/obj/machinery/atmospherics/components/unary/relief_valve/layer5
	piping_layer = 5
	pixel_x = (5 - PIPING_LAYER_DEFAULT) * PIPING_LAYER_P_X
	pixel_y = (5 - PIPING_LAYER_DEFAULT) * PIPING_LAYER_P_Y

/obj/machinery/atmospherics/components/unary/relief_valve/atmos
	close_pressure = ONE_ATMOSPHERE * 2

/obj/machinery/atmospherics/components/unary/relief_valve/atmos/atmos_waste
	name = "atmos waste relief valve"

/obj/machinery/atmospherics/components/unary/relief_valve/update_icon_nopipes()
	cut_overlays()

	if(!nodes[1] || !opened || !is_operational)
		icon_state = "relief_valve-e"
		return

	icon_state = "relief_valve-e-blown"

/obj/machinery/atmospherics/components/unary/relief_valve/process_atmos()
	..()

	if(!is_operational)
		return

	var/datum/gas_mixture/air_contents = airs[1]
	var/our_pressure = air_contents.return_pressure()
	if(opened && our_pressure < close_pressure)
		opened = FALSE
		update_icon_nopipes()
	else if(!opened && our_pressure >= open_pressure)
		opened = TRUE
		update_icon_nopipes()
	if(opened)
		var/datum/gas_mixture/environment = loc.return_air()
		if(!environment)
			return
		var/pressure_delta = abs(our_pressure - environment.return_pressure())
		if(pressure_delta > 0.1)
			var/active = FALSE
			if(environment.gc_share)
				if(our_pressure > environment.return_pressure())
					var/total_volume = air_contents.return_volume() + environment.return_volume()
					var/vent_fraction = total_volume > 0 ? clamp(environment.return_volume() / total_volume, 0, 1) : 0
					if(vent_fraction > 0)
						active = air_contents.vent_ratio(vent_fraction)
			else
				equalize_all_gases_in_list(list(air_contents,environment))
				active = TRUE
			if(active)
				air_update_turf()
				update_parents()

/obj/machinery/atmospherics/components/unary/relief_valve/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AtmosRelief", name)
		ui.open()

/obj/machinery/atmospherics/components/unary/relief_valve/ui_data()
	var/list/data = list()
	data["open_pressure"] = round(open_pressure)
	data["close_pressure"] = round(close_pressure)
	data["max_pressure"] = round(50*ONE_ATMOSPHERE)
	// Клапан ловит уставки друг о друга, и панель должна показывать те же
	// границы, что применяет ui_act: иначе введённое молча уезжает.
	data["min_open_pressure"] = round(close_pressure)
	data["max_close_pressure"] = round(open_pressure)
	data["opened"] = opened
	data["ports"] = ui_port_data()
	return data

/obj/machinery/atmospherics/components/unary/relief_valve/ui_act(action, params)
	if(..())
		return
	switch(action)
		if("open_pressure")
			var/pressure = params["pressure"]
			if(pressure == "max")
				pressure = 50*ONE_ATMOSPHERE
				. = TRUE
			else if(pressure == "input")
				pressure = tgui_input_number(usr, "Новое выходное давление ([close_pressure]–[50*ONE_ATMOSPHERE] кПа):", name, open_pressure)
				if(!isnull(pressure) && !..())
					. = TRUE
			else if(text2num(pressure) != null)
				pressure = text2num(pressure)
				. = TRUE
			if(.)
				open_pressure = clamp(pressure, close_pressure, 50*ONE_ATMOSPHERE)
				investigate_log("open pressure was set to [open_pressure] kPa by [key_name(usr)]", INVESTIGATE_ATMOS)
		if("close_pressure")
			var/pressure = params["pressure"]
			if(pressure == "max")
				pressure = open_pressure
				. = TRUE
			else if(pressure == "input")
				pressure = tgui_input_number(usr, "Новое выходное давление (0–[open_pressure] кПа):", name, close_pressure)
				if(!isnull(pressure) && !..())
					. = TRUE
			else if(text2num(pressure) != null)
				pressure = text2num(pressure)
				. = TRUE
			if(.)
				close_pressure = clamp(pressure, 0, open_pressure)
				investigate_log("close pressure was set to [close_pressure] kPa by [key_name(usr)]", INVESTIGATE_ATMOS)
	update_icon()
