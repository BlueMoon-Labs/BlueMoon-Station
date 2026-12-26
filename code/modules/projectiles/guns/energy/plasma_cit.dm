/obj/item/gun/energy/plasma //Not intended to be used, use its children instead.
	name = "plasma gun"
	desc = "Мощная плазменная пушка. Ты никогда не должен этого видеть."
	icon_state = "xray"
	w_class = WEIGHT_CLASS_NORMAL
	ammo_type = list(/obj/item/ammo_casing/energy/plasmagun)
	cell_type = /obj/item/stock_parts/cell/pulse/carbine
	ammo_x_offset = 2
	shaded_charge = 1
	lefthand_file = 'modular_citadel/icons/mob/citadel/guns_lefthand.dmi'
	righthand_file = 'modular_citadel/icons/mob/citadel/guns_righthand.dmi'


/obj/item/gun/energy/plasma/rifle
	name = "plasma cannon"
	desc = "Передовая пушка, использующая плазму в сердечнике с облицовкой из урана-235 для выпуска мощных радиоактивных энергетических зарядов."
	icon_state = "alienrifle"
	item_state = null
	icon = 'modular_citadel/icons/obj/guns/VGguns.dmi'
	w_class = WEIGHT_CLASS_BULKY
	ammo_type = list(/obj/item/ammo_casing/energy/plasmagun/rifle)
	ammo_x_offset = 4
	cell_type = /obj/item/stock_parts/cell/plasma/heavy
	fire_delay = 13


/obj/item/gun/energy/plasma/light
	name = "plasma rifle"
	desc = "Передовая винтовка, использующая плазму в сердечнике с облицовкой из урана-235 для выпуска радиоактивных энергетических зарядов."
	icon_state = "lightalienrifle"
	item_state = null
	icon = 'modular_citadel/icons/obj/guns/VGguns.dmi'
	ammo_type = list(/obj/item/ammo_casing/energy/plasmagun/light)
	ammo_x_offset = 2
	cell_type = /obj/item/stock_parts/cell/plasma/light
	fire_delay = 6

/obj/item/gun/energy/plasma/MP40k
	name = "Plasma MP40k"
	desc = "Плазменный MP40k. Люблю запах плазмы по утрам."
	icon_state = "PlasMP"
	item_state = null
	icon = 'modular_citadel/icons/obj/guns/VGguns.dmi'
	ammo_type = list(/obj/item/ammo_casing/energy/plasmagun/MP40k)
	ammo_x_offset = 3

//Laser rifles, technically lazer, but w/e

/obj/item/gun/energy/laser/rifle
	name = "laser rifle"
	desc = "Лазерная винтовка, выданная высокопоставленным членам некой теневой корпорации."
	icon_state = "xcomlasergun"
	item_state = null
	icon = 'modular_citadel/icons/obj/guns/VGguns.dmi'
	cell_type = /obj/item/stock_parts/cell/pulse/carbine
	ammo_type = list(/obj/item/ammo_casing/energy/lasergun)
	ammo_x_offset = 4
	lefthand_file = 'modular_citadel/icons/mob/citadel/guns_lefthand.dmi'
	righthand_file = 'modular_citadel/icons/mob/citadel/guns_righthand.dmi'

/obj/item/gun/energy/laser/LaserAK
	name = "Laser AK470"
	desc = "Лазерный АК. Смерть решает все проблемы. Нет человека, нет проблемы."
	icon_state = "LaserAK"
	item_state = null
	icon = 'modular_citadel/icons/obj/guns/VGguns.dmi'
	cell_type = /obj/item/stock_parts/cell/pulse/carbine
	ammo_type = list(/obj/item/ammo_casing/energy/laser)
	ammo_x_offset = 4
	lefthand_file = 'modular_citadel/icons/mob/citadel/guns_lefthand.dmi'
	righthand_file = 'modular_citadel/icons/mob/citadel/guns_righthand.dmi'
