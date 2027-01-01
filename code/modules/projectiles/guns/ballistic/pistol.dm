/obj/item/gun/ballistic/automatic/pistol
	name = "\improper Makarov pistol"
	desc = "Небольшой, легко скрываемый пистолет калибра 10 мм. Имеет ствол с резьбой для глушителей."
	icon_state = "pistol"
	w_class = WEIGHT_CLASS_SMALL
	mag_type = /obj/item/ammo_box/magazine/m10mm
	can_suppress = TRUE
	burst_size = 1
	fire_delay = 0
	fire_select_modes = list(SELECT_SEMI_AUTOMATIC)
	automatic_burst_overlay = FALSE
	reskin_binding = COMSIG_CLICK_ALT
	fire_sound = 'sound/weapons/gun/pistol/shot.ogg'
	load_sound = SFX_GUN_INSERT_FULL_MAGAZINE
	load_empty_sound = SFX_GUN_INSERT_EMPTY_MAGAZINE
	lock_back_sound ='sound/weapons/gun_chamber_round.ogg'
	dualwield_spread_mult = 0.7

/obj/item/gun/ballistic/automatic/pistol/no_mag
	spawnwithmagazine = FALSE

/obj/item/gun/ballistic/automatic/pistol/update_icon_state()
	icon_state = "[initial(icon_state)][chambered ? "" : "-e"][suppressed ? "-suppressed" : ""]"

/obj/item/gun/ballistic/automatic/pistol/suppressed/Initialize(mapload)
	. = ..()
	var/obj/item/suppressor/S = new(src)
	install_suppressor(S)

//(reskinnable Makarov)
/obj/item/gun/ballistic/automatic/pistol/modular
	name = "Modular Pistol"
	desc = "Небольшой, легко скрываемый пистолет калибра 10 мм. Имеет ствол с резьбой для глушителей."
	icon = 'modular_citadel/icons/obj/guns/cit_guns.dmi'
	icon_state = "cde"
	can_unsuppress = TRUE
	automatic_burst_overlay = FALSE
	obj_flags = UNIQUE_RENAME
	unique_reskin = list(
		"Default" = list("icon_state" = "cde"),
		"N-99" = list("icon_state" = "n99"),
		"Stealth" = list("icon_state" = "stealthpistol"),
		"HKVP-78" = list("icon_state" = "vp78"),
		"Luger" = list("icon_state" = "p08b"),
		"Mk.58" = list("icon_state" = "secguncomp"),
		"PX4 Storm" = list("icon_state" = "px4")
	)

/obj/item/gun/ballistic/automatic/pistol/modular/update_icon_state()
	if(current_skin)
		icon_state = "[unique_reskin[current_skin]["icon_state"]][chambered ? "" : "-e"][suppressed ? "-suppressed" : ""]"
	else
		icon_state = "[initial(icon_state)][chambered ? "" : "-e"][suppressed ? "-suppressed" : ""]"

/obj/item/gun/ballistic/automatic/pistol/modular/update_overlays()
	. = ..()
	if(magazine && suppressed)
		. += "[current_skin ? unique_reskin[current_skin]["icon_state"] : initial(icon_state)]-magazine-sup"	//Yes, this means the default iconstate can't have a magazine overlay
	else if (magazine)
		. += "[current_skin ? unique_reskin[current_skin]["icon_state"] : initial(icon_state)]-magazine"

/obj/item/gun/ballistic/automatic/pistol/m1911
	name = "\improper M1911"
	desc = "Классический пистолет калибра .45 с небольшим магазином. Имеет ствол с резьбой для глушителей."
	icon_state = "m1911"
	w_class = WEIGHT_CLASS_NORMAL
	mag_type = /obj/item/ammo_box/magazine/m45

/obj/item/gun/ballistic/automatic/pistol/m1911/no_mag
	spawnwithmagazine = FALSE

/obj/item/gun/ballistic/automatic/pistol/m1911/kitchengun
	name = "\improper Kitchen Gun (TM)"
	desc = "Попрощайтесь с грязью с Kitchen Gun (TM)! Лазерный прицел и аксессуары ночного видения продаются отдельно."
	icon_state = "kitchengun"
	can_suppress = FALSE
	mag_type = /obj/item/ammo_box/magazine/m45/kitchengun

/obj/item/gun/ballistic/automatic/pistol/deagle
	name = "\improper Desert Eagle"
	desc = "Прочный пистолет калибра .50 AE."
	icon_state = "deagle"
	force = 14
	mag_type = /obj/item/ammo_box/magazine/m50
	can_suppress = FALSE
	automatic_burst_overlay = FALSE
	obj_flags = UNIQUE_RENAME
	w_class = WEIGHT_CLASS_NORMAL
	fire_sound = 'modular_bluemoon/kovac_shitcode/sound/weapons/deagle.ogg'
	unique_reskin = list(
		"Desert Eagle" = list("icon_state" = "deagle"),
		"Desert Eagle Gold" = list("icon_state" = "deagleg"),
		"Desert Eagle Camo" = list("icon_state" = "deaglecamo")
	)

/obj/item/gun/ballistic/automatic/pistol/deagle/update_overlays()
	. = ..()
	if(magazine)
		. += "deagle_magazine"

/obj/item/gun/ballistic/automatic/pistol/deagle/update_icon_state()
	icon_state = "[initial(icon_state)][chambered ? "" : "-e"]"

/obj/item/gun/ballistic/automatic/pistol/deagle/gold
	desc = "Позолоченный Desert Eagle, сталь которого непревзойдённые марсианские оружейники сложили при ковке более миллиона раз. Использует патроны .50 AE."
	icon_state = "deagleg"
	item_state = "deagleg"

/obj/item/gun/ballistic/automatic/pistol/deagle/camo
	desc = "Deagle марки Deagle для оперативников, оперативно проводящих операции. Использует патроны .50 AE."
	icon_state = "deaglecamo"
	item_state = "deagleg"

/obj/item/gun/ballistic/automatic/pistol/APS
	name = "Stechkin APS Pistol"
	desc = "Оригинальная русская версия широко распространенного пистолета Синдиката. Использует патроны калибра 9 мм. Имеет ствол с резьбой для глушителей."
	icon_state = "aps"
	w_class = WEIGHT_CLASS_SMALL
	mag_type = /obj/item/ammo_box/magazine/pistolm9mm
	burst_size = 4
	fire_delay = 3
	fire_select_modes = list(SELECT_SEMI_AUTOMATIC, SELECT_BURST_SHOT, SELECT_FULLY_AUTOMATIC)

/obj/item/gun/ballistic/automatic/pistol/stickman
	name = "flat gun"
	desc = "Двумерный пистолет... что?"
	can_suppress = FALSE
	icon_state = "flatgun"

/obj/item/gun/ballistic/automatic/pistol/stickman/pickup(mob/living/user)
	. = ..()
	to_chat(user, "<span class='notice'>As you try to pick up [src], it slips out of your grip..</span>")
	if(prob(50))
		to_chat(user, "<span class='notice'>..and vanishes from your vision! Where the hell did it go?</span>")
		qdel(src)
		user.update_icons()
	else
		to_chat(user, "<span class='notice'>..and falls into view. Whew, that was a close one.</span>")
		user.dropItemToGround(src)

////////////Anti Tank Pistol////////////

/obj/item/gun/ballistic/automatic/pistol/antitank
	name = "Anti Tank Pistol"
	desc = "Совершенно непрактичное и нелепое чудовище в виде пистолета, стреляющего патронами калибра .50. Отдача может вывихнуть запястье."
	icon = 'modular_citadel/icons/obj/guns/cit_guns.dmi'
	icon_state = "atp"
	item_state = "pistol"
	recoil = 4
	mag_type = /obj/item/ammo_box/magazine/sniper_rounds
	fire_delay = 50
	burst_size = 1
	can_suppress = FALSE
	w_class = WEIGHT_CLASS_NORMAL
	fire_select_modes = list(SELECT_SEMI_AUTOMATIC)
	fire_sound = 'sound/weapons/noscope.ogg'
	spread = 20		//damn thing has no rifling.
	automatic_burst_overlay = FALSE

/obj/item/gun/ballistic/automatic/pistol/antitank/update_overlays()
	. = ..()
	if(magazine)
		. += "atp-mag"

/obj/item/gun/ballistic/automatic/pistol/antitank/update_icon_state()
	icon_state = "[initial(icon_state)][chambered ? "" : "-e"]"

/obj/item/gun/ballistic/automatic/pistol/antitank/syndicate
	name = "Syndicate Anti Tank Pistol"
	desc = "Совершенно непрактичное и нелепое чудовище в виде пистолета, стреляющего патронами калибра .50. Без надлежащего упора отдача может вывихнуть сразу несколько суставов."
	pin = /obj/item/firing_pin/implant/pindicate
