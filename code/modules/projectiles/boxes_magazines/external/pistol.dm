/obj/item/ammo_box/magazine/m10mm
	name = "pistol magazine (10mm)"
	desc = "Пистолетный магазин."
	icon = 'icons/obj/ammo.dmi'
	icon_state = "9x19p"
	ammo_type = /obj/item/ammo_casing/c10mm
	caliber = "10mm"
	max_ammo = 16
	multiple_sprites = 2

/obj/item/ammo_box/magazine/m10mm/fire
	name = "pistol magazine (10mm incendiary)"
	icon_state = "9x19pI"
	desc = "Пистолетный магазин с зажигательными патронами."
	ammo_type = /obj/item/ammo_casing/c10mm/fire

/obj/item/ammo_box/magazine/m10mm/hp
	name = "pistol magazine (10mm HP)"
	icon_state = "9x19pH"
	desc= "Пистолетный магазин с экспансивными патронами. Крайне эффективны против небронированных целей, но почти бесполезны против защитной одежды."
	ammo_type = /obj/item/ammo_casing/c10mm/hp

/obj/item/ammo_box/magazine/m10mm/ap
	name = "pistol magazine (10mm AP)"
	icon_state = "9x19pA"
	desc= "Пистолетный магазин с бронебойными патронами. Пробивают броню, но менее эффективны против небронированных целей."
	ammo_type = /obj/item/ammo_casing/c10mm/ap

/obj/item/ammo_box/magazine/m10mm/soporific
	name = "pistol magazine (10mm soporific)"
	icon = 'modular_citadel/icons/obj/guns/cit_guns.dmi'
	icon_state = "9x19pS"
	desc = "Пистолетный магазин с патронами, вводящими в цель различные запрещённые усыпляющие вещества."
	ammo_type = /obj/item/ammo_casing/c10mm/soporific

/obj/item/ammo_box/magazine/m45
	name = "handgun magazine (.45)"
	icon_state = "45-8"
	ammo_type = /obj/item/ammo_casing/c45
	caliber = ".45"
	max_ammo = 8

/obj/item/ammo_box/magazine/m45/update_icon()
	..()
	icon_state = "45-[round(ammo_count())]"

/obj/item/ammo_box/magazine/m45/kitchengun
	name = "handgun magazine (.45 cleaning)"
	desc = "БАХ! БАХ! БАХ!"
	ammo_type = /obj/item/ammo_casing/c45/kitchengun

/obj/item/ammo_box/magazine/pistolm9mm
	name = "pistol magazine (9mm)"
	icon_state = "9x19p"
	ammo_type = /obj/item/ammo_casing/c9mm
	caliber = "9mm"
	max_ammo = 16
	multiple_sprites = 2

/obj/item/ammo_box/magazine/pistolm9mm/ap
	name = "pistol magazine (9mm AP)"
	icon_state = "9x19pA"
	ammo_type = /obj/item/ammo_casing/c9mm/ap

/obj/item/ammo_box/magazine/pistolm9mm/inc
	name = "pistol magazine (9mm incendiary)"
	icon_state = "9x19pI"
	ammo_type = /obj/item/ammo_casing/c9mm/inc

/obj/item/ammo_box/magazine/pistolm9mm/update_icon()
	..()
	icon_state = "9x19p-[ammo_count() ? "16" : "0"]"

/obj/item/ammo_box/magazine/m50
	name = "handgun magazine (.50ae)"
	icon_state = "50ae"
	ammo_type = /obj/item/ammo_casing/a50AE
	caliber = ".50"
	max_ammo = 7
	multiple_sprites = 1
