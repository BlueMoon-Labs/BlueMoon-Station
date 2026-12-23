///obj/item/gun/ballistic/automatic/mk59
//	name = "\improper Mk. 59 Enforcer (.45)"
//	desc = "The mk59 version enforcer is equipped with a wire buttstock, which increases stabilization at the cost of weapon size."
//	icon = 'modular_bluemoon/icons/obj/guns/projectile48x32.dmi'
//	icon_state = "mk59"
//	w_class = WEIGHT_CLASS_BULKY
//	weapon_weight = WEAPON_LIGHT
//	spread = 1
//	mag_type = /obj/item/ammo_box/magazine/e45
//	can_suppress = TRUE
//	can_flashlight = 1
//	flight_x_offset = 31
//	flight_y_offset = 17
//	obj_flags = UNIQUE_RENAME
//	fire_delay = 0
//	fire_select_modes = list(SELECT_SEMI_AUTOMATIC)
//	burst_size = 1
//	automatic_burst_overlay = FALSE
//
///obj/item/gun/ballistic/automatic/mk59/update_icon_state()
//	icon_state = "[initial(icon_state)][chambered ? "" : "-e"][suppressed ? "-suppressed" : "" ][magazine && istype(magazine, /obj/item/ammo_box/magazine/e45/e45_extended) ? "-expended" : ""][magazine && istype(magazine, /obj/item/ammo_box/magazine/e45/e45_drum) ? "-drum" : ""]"

///obj/item/gun/ballistic/automatic/mk59/nomag
//	spawnwithmagazine = FALSE

/obj/item/gun/ballistic/automatic/mk60
	name = "\improper Mk. 60 Enforcer (.45)"
	desc = "Версия Mk60 добавляет к версии Mk59 предустановленный коллиматорный прицел, который помогает в быстром прицеливании, а также более простой спусковой механизм."
	icon = 'modular_bluemoon/icons/obj/guns/projectile48x32.dmi'
	icon_state = "mk60"
	w_class = WEIGHT_CLASS_BULKY
	weapon_weight = WEAPON_LIGHT
	spread = 0.5
	dual_wield_spread = 12
	fire_delay = 0
	mag_type = /obj/item/ammo_box/magazine/e45
	can_suppress = TRUE
	can_flashlight = 1
	flight_x_offset = 31
	flight_y_offset = 17
	obj_flags = UNIQUE_RENAME
	fire_select_modes = list(SELECT_SEMI_AUTOMATIC)
	burst_size = 1
	automatic_burst_overlay = FALSE
	load_sound = SFX_GUN_INSERT_FULL_MAGAZINE
	load_empty_sound = SFX_GUN_INSERT_EMPTY_MAGAZINE

/obj/item/gun/ballistic/automatic/mk60/update_icon_state()
	icon_state = "[initial(icon_state)][chambered ? "" : "-e"][suppressed ? "-suppressed" : "" ][magazine && istype(magazine, /obj/item/ammo_box/magazine/e45/e45_extended) ? "-expended" : ""][magazine && istype(magazine, /obj/item/ammo_box/magazine/e45/e45_drum) ? "-drum" : ""]"

/obj/item/gun/ballistic/automatic/mk60/nomag
	spawnwithmagazine = FALSE

/obj/item/gun/ballistic/automatic/mk60/mk62
	name = "\improper Mk. 62 Enforcer (.45)"
	desc = "Версия MK62 разработана для пилотов мехов в качестве оружия последнего шанса. Оснащённый прикладом, коллиматорным прицелом и встроенным тактическим фонарём, этот маленький дьявол отлично подходит для стрельбы с одной или двух рук."
	icon_state = "mk62"
	dual_wield_spread = 0
	mag_type = /obj/item/ammo_box/magazine/e45
	can_flashlight = 0
	obj_flags = UNIQUE_RENAME
	gunlight_state = "mini-light"

/obj/item/gun/ballistic/automatic/mk60/mk62/update_icon_state()
	icon_state = "[initial(icon_state)][chambered ? "" : "-e"][suppressed ? "-suppressed" : "" ][magazine && istype(magazine, /obj/item/ammo_box/magazine/e45/e45_extended) ? "-expended" : ""][magazine && istype(magazine, /obj/item/ammo_box/magazine/e45/e45_drum) ? "-drum" : ""]"

/obj/item/gun/ballistic/automatic/mk60/mk62/nomag
	spawnwithmagazine = FALSE

/obj/item/gun/ballistic/automatic/mk60/mk62/Initialize(mapload)
	gun_light = new /obj/item/flashlight/seclite(src)
	return ..()

/obj/item/gun/ballistic/automatic/mk60/vector
	name = "\improper Vector (.45)"
	desc = "Так и не пошёл в серию, но навсегда остался в памяти. Vector от L.G.B.T.- Tactical Arms — один из самых культовых образцов оружия, когда-либо созданных. Выплёвывает весь ваш свинец быстрее, чем вы успеете это осознать."
	burst_shot_delay = 1.5
	burst_size = 3
	fire_delay = 2
	fire_select_modes = list(SELECT_SEMI_AUTOMATIC, SELECT_BURST_SHOT, SELECT_FULLY_AUTOMATIC)
	automatic_burst_overlay = TRUE
	can_flashlight = 1
	weapon_weight = WEAPON_HEAVY
	icon_state = "vector"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/guns_righthand.dmi'
	item_state = "vector"


/obj/item/gun/ballistic/automatic/mk60/vector
	projectile_damage_multiplier = 0.75
