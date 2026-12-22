/area/shuttle/solfed/corvette
	name = "Solar Federation Corvette"

/obj/item/circuitboard/computer/solfed/corvette
	build_path = /obj/machinery/computer/shuttle/solfed/corvette

/obj/machinery/computer/shuttle/solfed/corvette
	name = "Solar Federation Corvette Console"
	desc = "Используется для управления корветом Солнечной Федерации."
	req_access = list(ACCESS_SYNDICATE)
	light_color = LIGHT_COLOR_RED
	circuit = /obj/item/circuitboard/computer/solfed/corvette
	shuttleId = "solfed_corvette"
	possible_destinations = "syndicate_z5;syndicate_ne;syndicate_nw;syndicate_n;syndicate_se;syndicate_sw;syndicate_s;solfed_corvette_custom;whiteship_z4"

/obj/machinery/computer/camera_advanced/shuttle_docker/solfed/corvette
	name = "Solar Federation Corvette Computer"
	desc = "Используется для обозначения точного места транзита корвета Солнечной Федерации."
	shuttleId = "solfed_corvette"
	lock_override = NONE
	shuttlePortId = "solfed_corvette_custom"
	jump_to_ports = list("ds2_syndicate" = 1, "whiteship_home" = 1)
	view_range = 5.5
	x_offset = 7
	y_offset = 1
	space_turfs_only = FALSE

/area/shuttle/solfed/destroyer
	name = "Solar Federation Destroyer"

/obj/item/circuitboard/computer/solfed/destroyer
	build_path = /obj/machinery/computer/shuttle/solfed/destroyer

/obj/machinery/computer/shuttle/solfed/destroyer
	name = "Solar Federation Destroyer Console"
	desc = "Используется для управления Разрушителем Солнечной Федерации."
	req_access = list(ACCESS_SYNDICATE)
	light_color = LIGHT_COLOR_RED
	circuit = /obj/item/circuitboard/computer/solfed/destroyer
	shuttleId = "solfed_destroyer"
	possible_destinations = "syndicate_z5;syndicate_ne;syndicate_nw;syndicate_n;syndicate_se;syndicate_sw;syndicate_s;solfed_destroyer_custom;whiteship_z4"

/obj/machinery/computer/camera_advanced/shuttle_docker/solfed/destroyer
	name = "Solar Federation Destroyer Computer"
	desc = "Используется для обозначения точного места транзита Разрушителя Солнечной Федерации."
	shuttleId = "solfed_destroyer"
	lock_override = NONE
	shuttlePortId = "solfed_destroyer_custom"
	jump_to_ports = list("ds2_syndicate" = 1, "whiteship_home" = 1)
	view_range = 5.5
	x_offset = 7
	y_offset = 1
	space_turfs_only = FALSE

/area/shuttle/solfed/frigate
	name = "Solar Federation Battle Frigate"

/obj/item/circuitboard/computer/solfed/frigate
	build_path = /obj/machinery/computer/shuttle/solfed/frigate

/obj/machinery/computer/shuttle/solfed/frigate
	name = "Solar Federation Battle Frigate Console"
	desc = "Используется для управления боевым фрегатом Солнечной Федерации."
	req_access = list(ACCESS_SYNDICATE)
	light_color = LIGHT_COLOR_RED
	circuit = /obj/item/circuitboard/computer/solfed/frigate
	shuttleId = "solfed_frigate"
	possible_destinations = "syndicate_z5;syndicate_ne;syndicate_nw;syndicate_n;syndicate_se;syndicate_sw;syndicate_s;solfed_frigate_custom;whiteship_z4"

/obj/machinery/computer/camera_advanced/shuttle_docker/solfed/frigate
	name = "Solar Federation Battle Frigate Computer"
	desc = "Используется для обозначения точного места транзита боевого фрегата Солнечной Федерации."
	shuttleId = "solfed_frigate"
	lock_override = NONE
	shuttlePortId = "solfed_frigate_custom"
	jump_to_ports = list("ds2_syndicate" = 1, "whiteship_home" = 1)
	view_range = 5.5
	x_offset = 7
	y_offset = 1
	space_turfs_only = FALSE
