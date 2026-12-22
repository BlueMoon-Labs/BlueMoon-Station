// Pistol Magazines

/obj/item/ammo_box/magazine/e45/e45_extended
	name = "Extended Enforcer magazine (.45 Rubber)"
	desc = "Расширенный Mk. 58 журнал."
	icon = 'modular_splurt/icons/obj/ammo.dmi'
	icon_state = "enforcer-ext"
	ammo_type = /obj/item/ammo_casing/c45
	caliber = ".45"
	max_ammo = 12
	w_class = WEIGHT_CLASS_SMALL
	custom_materials = list(/datum/material/iron = 12000)

/obj/item/ammo_box/magazine/e45/e45_extended/update_icon()
	..()
	icon_state = "enforcer-ext-[round(ammo_count())]"

/obj/item/ammo_box/magazine/e45/e45_extended/empty
	name = "Extended Enforcer magazine"
	desc = "Расширенный Mk. 58 журнал."
	start_empty = 1
	custom_materials = list(/datum/material/iron = 1200)

/obj/item/ammo_box/magazine/e45/e45_extended/lethal
	name = "Extended Enforcer magazine (.45 Lethal)"
	desc = "Расширенный Mk. 58 журнал. Заряжен смертоносными патронами."
	ammo_type = /obj/item/ammo_casing/c45/lethal

/obj/item/ammo_box/magazine/e45/e45_extended/hydra
	name = "Extended Enforcer magazine (.45 Hydra)"
	desc = "Расширенный Mk. 58 журнал. Заряжен Гидра-шоком."
	ammo_type = /obj/item/ammo_casing/c45/hydra

/obj/item/ammo_box/magazine/e45/e45_extended/taser
	name = "Extended Enforcer magazine (.45 Taser)"
	desc = "Расширенный Mk. 58 журнал. Заряжен электрошокерами."
	ammo_type = /obj/item/ammo_casing/c45/taser

/obj/item/ammo_box/magazine/e45/e45_extended/trac
	name = "Extended Enforcer magazine (.45 Tracking)"
	desc = "Расширенный Mk. 58 журнал. Заряжен трассирующими патронами."
	ammo_type = /obj/item/ammo_casing/c45/trac

/obj/item/ammo_box/magazine/e45/e45_extended/hotshot
	name = "Extended Enforcer magazine (.45 Hotshot)"
	desc = "Расширенный Mk. 58 журнал. Заряжен патронами Hotshot."
	ammo_type = /obj/item/ammo_casing/c45/hotshot

/obj/item/ammo_box/magazine/e45/e45_extended/ion
	name = "Extended Enforcer magazine (.45 Ion)"
	desc = "Расширенный Mk. 58 журнал. Заряжен ионными патронами."
	ammo_type = /obj/item/ammo_casing/c45/ion

/obj/item/ammo_box/magazine/e45/e45_extended/laser
	name = "Extended Enforcer magazine (.45 Laser)"
	desc = "Расширенный Mk. 58 журнал. Заряжен лазерными патронами."
	ammo_type = /obj/item/ammo_casing/c45/laser

/obj/item/ammo_box/magazine/e45/e45_extended/stun
	name = "Extended Enforcer magazine (.45 Stun)"
	desc = "Расширенный Mk. 58 журнал. Заряжен оглушающими патронами."
	ammo_type = /obj/item/ammo_casing/c45/stun

///////////////////// DRUM /////////////////////

/obj/item/ammo_box/magazine/e45/e45_drum
	name = "Drum Enforcer magazine (.45 Rubber)"
	icon = 'modular_splurt/icons/obj/ammo.dmi'
	icon_state = "enforcer-drum"
	ammo_type = /obj/item/ammo_casing/c45
	caliber = ".45"
	desc = "Барабан Мк. Журнал 58, в основном известный своими джемами."
	max_ammo = 28
	w_class = WEIGHT_CLASS_NORMAL
	custom_materials = list(/datum/material/iron = 30000)

/obj/item/ammo_box/magazine/e45/e45_drum/update_icon()
	..()
	icon_state = "enforcer-drum-[round(ammo_count())]"

/obj/item/ammo_box/magazine/e45/e45_drum/empty
	name = "Drum Enforcer magazine"
	desc = "Барабан Мк. Журнал 58, в основном известный своими джемами."
	start_empty = 1
	custom_materials = list(/datum/material/iron = 17000)

/obj/item/ammo_box/magazine/e45/e45_drum/lethal
	name = "Enforcer drum (.45 Lethal)"
	desc = "Мк. 58 барабан. Заряжен смертоносными патронами."
	ammo_type = /obj/item/ammo_casing/c45/lethal

/obj/item/ammo_box/magazine/e45/e45_drum/hydra
	name = "Enforcer drum (.45 Hydra)"
	desc = "Мк. 58 барабан. Заряжен Гидра-шоком."
	ammo_type = /obj/item/ammo_casing/c45/hydra

/obj/item/ammo_box/magazine/e45/e45_drum/taser
	name = "Enforcer drum (.45 Taser)"
	desc = "Мк. 58 барабан. Заряжен электрошокерами."
	ammo_type = /obj/item/ammo_casing/c45/taser

/obj/item/ammo_box/magazine/e45/e45_drum/trac
	name = "Enforcer drum (.45 Tracking)"
	desc = "Мк. 58 барабан. Заряжен трассирующими патронами."
	ammo_type = /obj/item/ammo_casing/c45/trac

/obj/item/ammo_box/magazine/e45/e45_drum/hotshot
	name = "Enforcer drum (.45 Hotshot)"
	desc = "Мк. 58 барабан. Заряжен патронами Hotshot."
	ammo_type = /obj/item/ammo_casing/c45/hotshot

/obj/item/ammo_box/magazine/e45/e45_drum/ion
	name = "Enforcer drum (.45 Ion)"
	desc = "Мк. 58 барабан. Заряжен ионными патронами."
	ammo_type = /obj/item/ammo_casing/c45/ion

/obj/item/ammo_box/magazine/e45/e45_drum/laser
	name = "Enforcer drum (.45 Laser)"
	desc = "Мк. 58 барабан. Заряжен лазерными патронами."
	ammo_type = /obj/item/ammo_casing/c45/laser

/obj/item/ammo_box/magazine/e45/e45_drum/stun
	name = "Enforcer drum (.45 Stun)"
	desc = "Мк. 58 барабан. Заряжен оглушающими патронами."
	ammo_type = /obj/item/ammo_casing/c45/stun

///////////////////// DATUM DESIGN /////////////////////

/datum/design/c9mm_box
	name = "Ammo Box (9mm)"
	desc = "Коробка с боеприпасами, содержащая 30 патронов девятимильного калибра."
	id = "c9mm_box"
	build_type =  PROTOLATHE
	materials = list(/datum/material/iron = 30000)
	build_path = /obj/item/ammo_box/c9mm
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE
