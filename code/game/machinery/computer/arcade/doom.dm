/// Standalone cabinets share the PDA game's client engine and local saves.
/obj/machinery/computer/arcade/doom
	name = "DOOM"
	desc = "Игровой автомат с классическим шутером DOOM. Всё ещё запускается даже на этом железе."
	circuit = /obj/item/circuitboard/computer/arcade/doom
	light_color = LIGHT_COLOR_RED

/obj/machinery/computer/arcade/doom/ui_interact(mob/user, datum/tgui/ui)
	if(!isliving(user))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "NtosDoom", name)
		ui.open()

/obj/machinery/computer/arcade/doom/ui_status(mob/user)
	if(!is_operational)
		return UI_CLOSE
	return ..()

/obj/machinery/computer/arcade/doom/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/simple/ntos_doom),
		get_asset_datum(/datum/asset/simple/ntos_doom_shareware),
	)

/obj/machinery/computer/arcade/doom/ui_data(mob/user)
	return list("arcade" = TRUE)
