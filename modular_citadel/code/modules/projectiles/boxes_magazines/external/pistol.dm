/datum/design/m10mm/fire
	name = "pistol magazine (10mm incendiary)"
	desc = "Оружейный магазин. Заряжен патронами, которые поджигают цель.."
	id = "10mminc"
	build_type = PROTOLATHE
	materials = list(/datum/material/plasma = 5000, /datum/material/iron = 7500)
	build_path = /obj/item/ammo_box/magazine/m10mm/fire
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/m10mm
	name = "pistol magazine (10mm)"
	desc = "Оружейный магазин."
	id = "10mm"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 6000)
	build_path = /obj/item/ammo_box/magazine/m10mm
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE
	min_security_level = SEC_LEVEL_AMBER

/datum/design/m10mm/hp
	name = "pistol magazine (10mm HP)"
	desc = "Оружейный магазин. Заряжен патронами с экспансивными пулями, чрезвычайно эффективными против небронированных целей, но почти бесполезными против защитной одежды."
	id = "10mmhp"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 7500, /datum/material/glass = 5000)
	build_path = /obj/item/ammo_box/magazine/m10mm/hp
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/m10mm/ap
	name = "pistol magazine (10mm AP)"
	desc = "Оружейный магазин. Заряжен патронами, которые пробивают броню, но менее эффективны против обычных целей."
	id = "10mmap"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 7500, /datum/material/titanium = 6500)
	build_path = /obj/item/ammo_box/magazine/m10mm/ap
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/bolt_clip
	name = "Surplus Rifle Clip"
	desc = "Обойма для быстрого заряжания винтовок с продольно-скользящим затвором. Содержит 5 патронов."
	id = "bolt_clip"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 8000)
	build_path = /obj/item/ammo_box/a762
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/m45 //Kinda NT in theory
	name = "handgun magazine (.45)"
	id = "m45"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 8000)
	build_path = /obj/item/ammo_box/magazine/m45
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/pistolm9mm
	name = "pistol magazine (9mm)"
	desc = "Оружейный магазин."
	id = "pistolm9mm"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 7500)
	build_path = /obj/item/ammo_box/magazine/pistolm9mm
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE

/*
/datum/design/sl357
	name = "revolver speedloader (.357)"
	desc = "A revolver speedloader."
	id = "sl357"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 30000)
	build_path = /obj/item/ammo_box/a357
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/sl357ap
	name = "revolver speedloader (.357 AP)"
	desc = "A revolver speedloader. Cuts through like a hot knife through butter."
	id = "sl357ap"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 30000, /datum/material/titanium = 5000)
	build_path = /obj/item/ammo_box/a357/ap
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/sl357dumdum
	name = "revolver speedloader (.357 DumDum)"
	desc = "A revolver speedloader. Rip and tar the naked flash."
	id = "sl357dumdum"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 30000, /datum/material/glass = 5000)
	build_path = /obj/item/ammo_box/a357/dumdum
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE
*/

/datum/design/m10apbox
	name = "ammo box (10mm Armour Piercing)"
	desc = "Коробка с 20 патронами, пробивающими броню ценой сниженного прямого урона."
	id = "m10apbox"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 30000, /datum/material/titanium = 6000)
	build_path = /obj/item/ammo_box/c10mm/ap
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/m10firebox
	name = "ammo box (10mm Incendiary)"
	desc = "Коробка с 20 патронами, поджигающими людей ценой сниженного прямого урона."
	id = "m10firebox"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 30000, /datum/material/plasma = 6000)
	build_path = /obj/item/ammo_box/c10mm/fire
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/m10hpbox
	name = "ammo box (10mm Hollowpoint)"
	desc = "Коробка с 20 патронами, разрывающими небронированных противников, но совершенно неэффективными против брони."
	id = "m10hpbox"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 30000, /datum/material/glass = 6000)
	build_path = /obj/item/ammo_box/c10mm/hp
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_SCIENCE
