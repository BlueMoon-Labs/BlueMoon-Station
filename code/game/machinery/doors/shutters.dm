/obj/machinery/door/poddoor/shutters
	gender = PLURAL
	name = "shutters"
	desc = "Механические металлические ставни с кнопочным управлением и магнитным уплотнением, обеспечивающим герметичность."
	icon = 'icons/obj/doors/shutters.dmi'
	layer = SHUTTER_LAYER
	closingLayer = SHUTTER_LAYER
	armor_type = /datum/armor/shutters
	damage_deflection = 20
	max_integrity = 100
	recipe_type = /datum/crafting_recipe/shutters

/obj/machinery/door/poddoor/shutters/preopen
	icon_state = "open"
	density = FALSE
	opacity = 0

// The below shutters are the original ones from the TG codebase. They are remaining as "secure" shutters. If anyone wants to improve their animation, feel free.
// The original shutters are now shutters_old.dmi; copy the naming format of the files into new a new .dmi to add new shutters that work with the poddoor code for animating the doors.
// Originally, the shutters were reskins of blast doors. Eighty hits with the Cap's sabre to destroy one shutter is far too powerful considering shutters cannot be deconstructed (yet).
// If you're a mapper and want super strong shutter, use the 'old' ones.

/obj/machinery/door/poddoor/shutters/old
	name = "strong shutters"
	desc = "Эти ставни имеют бронированный каркас; похоже на пласталь. Эти ставни выглядят достаточно прочными, чтобы выдержать взрывы."
	icon = 'icons/obj/doors/shutters_old.dmi'
	icon_state = "closed"
	armor_type = /datum/armor/old
	max_integrity = 300

/obj/machinery/door/poddoor/shutters/old/preopen
	icon_state = "open"
	density = FALSE
	opacity = 0

// End of old shutter stuff. Credit for the old shutter sprites to TG.

/obj/machinery/door/poddoor/shutters/radiation
	name = "radiation shutters"
	desc = "Облицованные свинцом ставни, выкрашенные в жёлтый цвет, со знаком радиационной опасности. Блокируют большую часть радиации"
	icon = 'icons/obj/doors/shutters_radiation.dmi'
	icon_state = "closed"
	rad_insulation = 0.2

/obj/machinery/door/poddoor/shutters/radiation/preopen
	icon_state = "open"
	density = FALSE
	opacity = 0
	rad_insulation = 1
/* //SPLURT edit, now handled better in modular
/obj/machinery/door/poddoor/shutters/radiation/do_animate(animation, from_bump = FALSE)
	..()
	switch(animation)
		if("opening")
			rad_insulation = 1
		if("closing")
			rad_insulation = -0.5
*/
// A 3x3 N2 SM setup won't irradiate you if you're behind the shutter at -0.9 insulation. If it starts to delam, it'll start irradiating you slowly. Keep the value between -0.1 to -0.9

/obj/machinery/door/poddoor/shutters/window
	name = "windowed shutters"
	desc = "Механические ставни, в которых есть какое-то пластиковое окно, позволяющее вам всегда видеть сквозь ставни."
	icon = 'icons/obj/doors/shutters_window.dmi'
	icon_state = "closed"
	opacity = 0
	glass = 1

/obj/machinery/door/poddoor/shutters/window/preopen
	icon_state = "open"
	density = FALSE
