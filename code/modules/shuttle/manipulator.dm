/obj/machinery/shuttle_manipulator
	name = "shuttle manipulator"
	desc = "Я буду рассказывать это со вздохом\n\
		Где-нибудь много-много лет спустя:\n\
		Две дороги разошлись в лесу, и я,\n\
		Я выбрал ту, по которой меньше ходили,\n\
		И это всё изменило."

	icon = 'icons/obj/machines/shuttle_manipulator.dmi'
	icon_state = "holograph_on"

	density = TRUE

/obj/machinery/shuttle_manipulator/update_overlays()
	. = ..()
	var/mutable_appearance/hologram_projection = mutable_appearance(icon, "hologram_on")
	hologram_projection.pixel_y = 22
	var/mutable_appearance/hologram_ship = mutable_appearance(icon, "hologram_whiteship")
	hologram_ship.pixel_y = 27
	add_overlay(hologram_projection)
	add_overlay(hologram_ship)
	. += hologram_projection
	. += hologram_ship
