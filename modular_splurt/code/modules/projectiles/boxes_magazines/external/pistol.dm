// Pistol Magazines

/obj/item/ammo_box/magazine/m45
	name = "M1911 magazine (.45 Lethal)"
	desc = "Магазин для M1911."
	ammo_type = /obj/item/ammo_casing/c45/lethal

/obj/item/ammo_box/magazine/m45/rubber
	name = "M1911 magazine (.45 Rubber)"
	ammo_type = /obj/item/ammo_casing/c45

/obj/item/ammo_box/magazine/e45
	name = "Enforcer magazine (.45 Rubber)"
	icon = 'modular_splurt/icons/obj/ammo.dmi'
	icon_state = "enforcer"
	ammo_type = /obj/item/ammo_casing/c45
	caliber = ".45"
	desc = "Магазин для Mk. 58 с резиновыми патронами."
	max_ammo = 8

/obj/item/ammo_box/magazine/e45/update_icon()
	..()
	icon_state = "enforcer-[round(ammo_count())]"

/obj/item/ammo_box/magazine/e45/empty
	name = "Enforcer magazine"
	desc = "Магазин для Mk. 58."
	start_empty = 1
	custom_materials = list(/datum/material/iron = 600)

/obj/item/ammo_box/magazine/e45/lethal
	name = "Enforcer magazine (.45 Lethal)"
	desc = "Магазин для Mk. 58 с боевыми патронами."
	ammo_type = /obj/item/ammo_casing/c45/lethal

/obj/item/ammo_box/magazine/e45/hydra
	name = "Enforcer magazine (.45 Hydra)"
	desc = "Магазин для Mk. 58 с патронами Hydra-Shock."
	ammo_type = /obj/item/ammo_casing/c45/hydra

/obj/item/ammo_box/magazine/e45/taser
	name = "Enforcer magazine (.45 Taser)"
	desc = "Магазин для Mk. 58 с электрошоковыми патронами."
	ammo_type = /obj/item/ammo_casing/c45/taser

/obj/item/ammo_box/magazine/e45/trac
	name = "Enforcer magazine (.45 Tracking)"
	desc = "Магазин для Mk. 58 с патронами, внедряющими GPS-маячок."
	ammo_type = /obj/item/ammo_casing/c45/trac

/obj/item/ammo_box/magazine/e45/hotshot
	name = "Enforcer magazine (.45 Hotshot)"
	desc = "Магазин для Mk. 58 с патронами Hotshot."
	ammo_type = /obj/item/ammo_casing/c45/hotshot

/obj/item/ammo_box/magazine/e45/ion
	name = "Enforcer magazine (.45 Ion)"
	desc = "Магазин для Mk. 58 с ионными патронами."
	ammo_type = /obj/item/ammo_casing/c45/ion

/obj/item/ammo_box/magazine/e45/laser
	name = "Enforcer magazine (.45 Laser)"
	desc = "Магазин для Mk. 58 с лазерными патронами."
	ammo_type = /obj/item/ammo_casing/c45/laser

/obj/item/ammo_box/magazine/e45/stun
	name = "Enforcer magazine (.45 Stun)"
	desc = "Магазин для Mk. 58 с оглушающими патронами."
	ammo_type = /obj/item/ammo_casing/c45/stun

/obj/item/ammo_box/magazine/m9
	name = "Cheap handgun magazine (9mm Lethal)"
	icon = 'modular_splurt/icons/obj/ammo.dmi'
	icon_state = "m9mmds"
	ammo_type = /obj/item/ammo_casing/c9mm
	caliber = "9mm"
	desc = "Дешевый магазин для пистолета."
	max_ammo = 10

/obj/item/ammo_box/magazine/m9/update_icon()
	..()
	icon_state = "m9mmds-[ammo_count() ? "10" : "0"]"

/obj/item/ammo_box/magazine/m9/rubber
	name = "Cheap handgun magazine (9mm Rubber)"
	ammo_type = /obj/item/ammo_casing/c9mm/rubber

/obj/item/ammo_box/magazine/m22
	name = "Cheap handgun magazine (.22LR)"
	icon = 'modular_splurt/icons/obj/ammo.dmi'
	icon_state = "pistol22"
	ammo_type = /obj/item/ammo_casing/c22lr
	caliber = ".22"
	desc = "Дешевый магазин для пистолета."
	max_ammo = 12

/obj/item/ammo_box/magazine/m22/update_icon()
	..()
	icon_state = "pistol22-[ammo_count() ? "12" : "0"]"


/obj/item/ammo_box/magazine/m357
	name = "handgun magazine (.357)"
	icon_state = "50ae"
	ammo_type = /obj/item/ammo_casing/a357
	caliber = "357"
	max_ammo = 7
	multiple_sprites = 1

/obj/item/ammo_box/magazine/m357/ap
	name = "handgun magazine (.357 AP)"
	ammo_type = /obj/item/ammo_casing/a357/ap

/obj/item/ammo_box/magazine/m357/match
	name = "handgun magazine (.357 Match)"
	ammo_type = /obj/item/ammo_casing/a357/match

/obj/item/ammo_box/magazine/m357/dumdum
	name = "handgun magazine (.357 DumDum)"
	ammo_type = /obj/item/ammo_casing/a357/dumdum

/obj/item/ammo_box/magazine/m357/rubber
	name = "handgun magazine (.357 Rubber)"
	ammo_type = /obj/item/ammo_casing/a357/rubber



// Pistol Magazines for the Sec Tecfab, yes its just easier to put it here for my own Sanity - Radar

/datum/design/e45
	name = "Enforcer magazine (Empty)"
	id = "e45"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 600)
	build_path = /obj/item/ammo_box/magazine/e45/empty
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/e45/e45rubber
	name = "Enforcer magazine (.45 Rubber)"
	desc = "Магазин патронов .45 с резиновыми пулями для Mk. 58 Enforcer."
	id = "e45_rubber"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1200)
	build_path = /obj/item/ammo_box/magazine/e45

/datum/design/e45/e45lethal
	name = "Enforcer magazine (.45 Lethal)"
	desc = "Магазин боевых патронов .45 для Mk. 58 Enforcer."
	id = "e45_lethal"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1600)
	build_path = /obj/item/ammo_box/magazine/e45/lethal

/datum/design/e45/e45taser
	name = "Enforcer magazine (.45 Taser)"
	desc = "Магазин электрошоковых патронов .45 для Mk. 58 Enforcer."
	id = "e45_taser"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1200, /datum/material/silver = 50)
	build_path = /obj/item/ammo_box/magazine/e45/taser

/*
/datum/design/e45/e45trac
	name = "Enforcer magazine (.45 Tracking)"
	desc = "A magazine of .45 Tracking for the Mk. 58 Enforcer"
	id = "e45_trac"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1200)
	build_path = /obj/item/ammo_box/magazine/e45/trac
*/

/datum/design/e45/hotshot
	name = "Enforcer magazine (.45 Hotshot)"
	desc = "Магазин патронов .45 Hotshot для Mk. 58 Enforcer."
	id = "e45_hot"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1200, /datum/material/plasma = 50)
	build_path = /obj/item/ammo_box/magazine/e45/hotshot

/datum/design/e45/hydra
	name = "Enforcer magazine (.45 Hydra)"
	desc = "Магазин патронов .45 Hydra-Shock для Mk. 58 Enforcer."
	id = "e45_hydra"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1500)
	build_path = /obj/item/ammo_box/magazine/e45/hydra

/datum/design/e45/e45ion
	name = "Enforcer magazine (.45 Ion)"
	desc = "Магазин ионных патронов .45 для Mk. 58 Enforcer."
	id = "e45_ion"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1200, /datum/material/uranium = 50)
	build_path = /obj/item/ammo_box/magazine/e45/ion

/datum/design/e45/e45stun
	name = "Enforcer magazine (.45 Stun)"
	desc = "Магазин оглушающих патронов .45 для Mk. 58 Enforcer."
	id = "e45_stun"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1200, /datum/material/uranium = 50)
	build_path = /obj/item/ammo_box/magazine/e45/stun

/datum/design/e45/e45laser
	name = "Enforcer magazine (.45 Laser)"
	desc = "Магазин лазерных патронов .45 для Mk. 58 Enforcer."
	id = "e45_laser"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1200, /datum/material/uranium = 50, /datum/material/plasma = 50)
	build_path = /obj/item/ammo_box/magazine/e45/laser
