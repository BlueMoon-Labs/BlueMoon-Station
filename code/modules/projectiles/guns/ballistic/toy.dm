/obj/item/gun/ballistic/automatic/toy
	name = "foam force SMG"
	desc = "Прототип игрушечного пистолета-пулемёта, стреляющего очередями по три выстрела. Для детей от 8 лет."
	icon = 'icons/obj/guns/toy.dmi'
	icon_state = "saber"
	item_state = "gun"
	mag_type = /obj/item/ammo_box/magazine/toy/smg
	fire_sound = 'sound/weapons/gunshot_smg.ogg'
	force = 0
	throwforce = 0
	burst_size = 3
	can_suppress = TRUE
	clumsy_check = 0
	item_flags = NONE
	casing_ejector = FALSE
	gun_flags = 0 //пенные дротики не дымят порохом

/obj/item/gun/ballistic/automatic/toy/unrestricted
	pin = /obj/item/firing_pin

/obj/item/gun/ballistic/automatic/toy/pistol
	name = "foam force pistol"
	desc = "Небольшой, легко скрываемый игрушечный пистолет. Возраст от 8 лет и старше."
	icon_state = "pistol"
	w_class = WEIGHT_CLASS_SMALL
	mag_type = /obj/item/ammo_box/magazine/toy/pistol
	fire_sound = 'sound/weapons/gunshot.ogg'
	burst_size = 1
	fire_delay = 0
	actions_types = list()
	automatic_burst_overlay = FALSE

/obj/item/gun/ballistic/automatic/toy/pistol/update_icon_state()
	icon_state = "[initial(icon_state)][chambered ? "" : "-e"][suppressed ? "-suppressed" : ""]"

/obj/item/gun/ballistic/automatic/toy/pistol/riot
	mag_type = /obj/item/ammo_box/magazine/toy/pistol/riot

/obj/item/gun/ballistic/automatic/toy/pistol/riot/Initialize(mapload)
	magazine = new /obj/item/ammo_box/magazine/toy/pistol/riot(src)
	return ..()

/obj/item/gun/ballistic/automatic/toy/pistol/unrestricted
	pin = /obj/item/firing_pin

/obj/item/gun/ballistic/automatic/toy/pistol/riot/unrestricted
	pin = /obj/item/firing_pin

/obj/item/gun/ballistic/automatic/toy/pistol/enforcer
	name = "foam enforcer"
	desc = "Версия Enforcer, стреляющая поролоновыми снарядами, для обучения новых кадетов, которым нельзя доверить резиновые пули."
	icon_state = "enforcer"
	mag_type = /obj/item/ammo_box/magazine/toy/enforcer
	can_flashlight = TRUE

/obj/item/gun/ballistic/automatic/toy/pistol/enforcer/update_icon()
	..()
	overlays.Cut()
	if(gun_light)
		var/iconF = "Enforcer_light"
		if(gun_light.on)
			iconF = "Enforcer_light-on"
		overlays += image(icon = 'icons/obj/guns/projectile.dmi', icon_state = iconF, pixel_x = 0)

/obj/item/gun/ballistic/automatic/toy/pistol/enforcer/ui_action_click()
	toggle_gunlight()

/obj/item/gun/ballistic/shotgun/toy
	name = "foam force shotgun"
	desc = "Игрушечный дробовик с деревянной фурнитурой и подствольным магазином на четыре патрона. Для детей от 8 лет."
	icon = 'icons/obj/guns/toy.dmi'
	force = 0
	throwforce = 0
	mag_type = /obj/item/ammo_box/magazine/internal/shot/toy
	clumsy_check = FALSE
	item_flags = NONE
	casing_ejector = FALSE
	can_suppress = FALSE
	weapon_weight = WEAPON_MEDIUM
	pb_knockback = 0
	gun_flags = 0 //пенные дротики не дымят порохом

/obj/item/gun/ballistic/shotgun/toy/process_chamber(mob/living/user, empty_chamber = 0)
	..()
	if(chambered && !chambered.BB)
		QDEL_NULL(chambered) // qdel без обнуления оставлял висящую ссылку на дротик

/obj/item/gun/ballistic/shotgun/toy/unrestricted
	pin = /obj/item/firing_pin

/obj/item/gun/ballistic/shotgun/toy/crossbow
	name = "foam force crossbow"
	desc = "Оружие, любимое многими чрезмерно активными детьми. Возраст от 8 лет и старше."
	icon = 'icons/obj/toys/toy.dmi'
	icon_state = "foamcrossbow"
	item_state = "crossbow"
	mag_type = /obj/item/ammo_box/magazine/internal/shot/toy/crossbow
	fire_sound = 'sound/items/syringeproj.ogg'
	slot_flags = ITEM_SLOT_BELT
	w_class = WEIGHT_CLASS_SMALL

/obj/item/gun/ballistic/automatic/c20r/toy //This is the syndicate variant with syndicate firing pin and riot darts.
	name = "donksoft SMG"
	desc = "Игрушечный пистолет-пулемёт C-20r по схеме булл-пап, стреляющий очередями по два выстрела. Для детей от 8 лет."
	icon = 'icons/obj/guns/toy.dmi'
	can_suppress = TRUE
	item_flags = NONE
	mag_type = /obj/item/ammo_box/magazine/toy/smgm45/riot
	casing_ejector = FALSE
	clumsy_check = FALSE
	gun_flags = 0 //пенные дротики не дымят порохом

/obj/item/gun/ballistic/automatic/c20r/toy/unrestricted //Use this for actual toys
	pin = /obj/item/firing_pin
	mag_type = /obj/item/ammo_box/magazine/toy/smgm45

/obj/item/gun/ballistic/automatic/c20r/toy/unrestricted/riot
	mag_type = /obj/item/ammo_box/magazine/toy/smgm45/riot

/obj/item/gun/ballistic/automatic/l6_saw/toy //This is the syndicate variant with syndicate firing pin and riot darts.
	name = "donksoft LMG"
	desc = "Сильно модифицированный игрушечный ручной пулемет, получивший обозначение «L6 SAW». Возраст от 8 лет и старше."
	icon = 'icons/obj/guns/toy.dmi'
	can_suppress = FALSE
	item_flags = NONE
	mag_type = /obj/item/ammo_box/magazine/toy/m762/riot
	casing_ejector = FALSE
	clumsy_check = FALSE
	gun_flags = 0 //пенные дротики не дымят порохом

/obj/item/gun/ballistic/automatic/l6_saw/toy/unrestricted //Use this for actual toys
	pin = /obj/item/firing_pin
	mag_type = /obj/item/ammo_box/magazine/toy/m762

/obj/item/gun/ballistic/automatic/l6_saw/toy/unrestricted/riot
	mag_type = /obj/item/ammo_box/magazine/toy/m762/riot

/obj/item/gun/ballistic/automatic/toy/magrifle
	name = "foamag rifle"
	desc = "Магнитная винтовка, стреляющая поролоновыми снарядами. Для детей от 8 лет."
	icon_state = "foamagrifle"
	obj_flags = NONE
	mag_type = /obj/item/ammo_box/magazine/toy/foamag
	fire_sound = 'sound/weapons/magrifle.ogg'
	burst_size = 1
	actions_types = null
	fire_delay = 3
	spread = 60
	recoil = 0.1
	can_suppress = FALSE
	inaccuracy_modifier = 0.5
	weapon_weight = WEAPON_MEDIUM
	dualwield_spread_mult = 1.4
	w_class = WEIGHT_CLASS_BULKY
	automatic_burst_overlay = FALSE

/obj/item/gun/ballistic/shotgun/toy/mag
	name = "foam force magpistol"
	desc = "Причудливая игрушка, продаваемая вместе со светящимися дротиками из пенопласта. Возраст от 8 лет и старше."
	icon_state = "toymag"
	item_state = "gun"
	mag_type = /obj/item/ammo_box/magazine/internal/shot/toy/mag
	fire_sound = 'sound/weapons/magpistol.ogg'
	fire_delay = 2
	recoil = 0.1
	inaccuracy_modifier = 0.25
	dualwield_spread_mult = 1.4
	slot_flags = ITEM_SLOT_BELT
	w_class = WEIGHT_CLASS_NORMAL
	weapon_weight = WEAPON_MEDIUM
