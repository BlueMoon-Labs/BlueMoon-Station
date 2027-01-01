/datum/design/pin_electronic
	name = "Electronic Firing Pin"
	desc = "Небольшое устройство аутентификации, которое вставляется в ствольную коробку огнестрельного оружия для обеспечения работы. Правила безопасности NT требуют, чтобы все новые конструкции включали его."
	id = "pin_electronic"
	build_type = PROTOLATHE
	materials = list(/datum/material/silver = 600, /datum/material/diamond = 600, /datum/material/uranium = 200)
	build_path = /obj/item/firing_pin
	category = list("Firing Pins")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
