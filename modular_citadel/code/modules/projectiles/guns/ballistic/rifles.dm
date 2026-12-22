
///////XCOM X9 AR///////

/obj/item/gun/ballistic/automatic/x9	//will be adminspawn only so ERT or something can use them
	name = "\improper X9 Assault Rifle"
	desc = "Довольно старая конструкция дешевого и надежного автомата, предназначенного для борьбы с неизвестными врагами. Использует патроны калибра 5,56 мм."
	icon = 'modular_citadel/icons/obj/guns/cit_guns.dmi'
	icon_state = "x9"
	item_state = "arg"
	slot_flags = 0
	mag_type = /obj/item/ammo_box/magazine/m556	//Uses the m90gl's magazine, just like the NT-ARG
	fire_sound = 'sound/weapons/rifleshot.ogg'
	can_suppress = 0
	burst_size = 6	//in line with XCOMEU stats. This can fire 5 bursts from a full magazine.
	fire_delay = 1
	spread = 30	//should be 40 for XCOM memes, but since its adminspawn only, might as well make it useable
	recoil = 1
	automatic_burst_overlay = FALSE

///toy memes///

/obj/item/ammo_box/magazine/toy/x9
	name = "foam force X9 magazine"
	icon = 'modular_citadel/icons/obj/guns/cit_guns.dmi'
	icon_state = "toy9magazine"
	max_ammo = 30
	multiple_sprites = 2
	custom_materials = list(/datum/material/iron = 200)

/obj/item/gun/ballistic/automatic/x9/toy
	name = "\improper Foam Force X9"
	desc = "Старый, но надежный автомат, созданный для борьбы с неизвестными врагами. Похоже, что его поспешно переоборудовали. Возраст от 8 лет и старше."
	icon = 'modular_citadel/icons/obj/guns/cit_guns.dmi'
	icon_state = "toy9"
	can_suppress = 0
	obj_flags = 0
	mag_type = /obj/item/ammo_box/magazine/toy/x9
	casing_ejector = 0
	spread = 90		//MAXIMUM XCOM MEMES (actually that'd be 180 spread)
	w_class = WEIGHT_CLASS_BULKY
	weapon_weight = WEAPON_HEAVY

///////security rifles special ammo///////

/obj/item/ammo_casing/c46x30mm/rubber
	name = "4.6x30mm rubberbullet casing"
	desc = "Резиновая гильза от пули размером 4,6х30 мм."
	caliber = "4.6x30mm"
	projectile_type = /obj/item/projectile/bullet/c46x30mm/rubber
	harmful = FALSE
	custom_materials = list(/datum/material/glass = 400)

/obj/item/ammo_box/magazine/wt550m9/wtrubber
	name = "wt550 magazine (Rubber bullets 4.6x30mm)"
	icon_state = "46x30mmtA-20"
	ammo_type = /obj/item/ammo_casing/c46x30mm/rubber

/obj/item/projectile/bullet/c46x30mm/rubber
	name = "4.6x30mm bullet"
	damage = 2.5
	stamina = 30
	wound_bonus = 3
	armour_penetration = BULLET_BR0 //стас не проверил сплюртовские файлы и у ВТ резины было пробитие как у обычного патрона

///toy memes///

/obj/item/ammo_box/magazine/toy/x9
	name = "foam force X9 magazine"
	icon = 'modular_citadel/icons/obj/guns/cit_guns.dmi'
	icon_state = "toy9magazine"
	max_ammo = 30
	multiple_sprites = 2
	custom_materials = list(/datum/material/iron = 200)

/obj/item/gun/ballistic/automatic/x9/toy
	name = "\improper Foam Force X9"
	desc = "Старый, но надежный автомат, созданный для борьбы с неизвестными врагами. Похоже, что его поспешно переоборудовали. Возраст от 8 лет и старше."
	icon = 'modular_citadel/icons/obj/guns/cit_guns.dmi'
	icon_state = "toy9"
	can_suppress = 0
	obj_flags = 0
	mag_type = /obj/item/ammo_box/magazine/toy/x9
	casing_ejector = 0
	spread = 90		//MAXIMUM XCOM MEMES (actually that'd be 180 spread)
	w_class = WEIGHT_CLASS_BULKY
	weapon_weight = WEAPON_HEAVY


//////Flechette Launcher//////

///projectiles///

/obj/item/projectile/bullet/cflechetteap	//shreds armor but no wounds
	name = "flechette (armor piercing)"
	damage = 15
	armour_penetration = BULLET_BR13
	wound_bonus = 10

/obj/item/projectile/bullet/cflechettes		//causes wounds fast but is heavily countered by armor
	name = "flechette (serrated)"
	damage = 15
	dismemberment = 10
	wound_bonus = 15
	armour_penetration = BULLET_BR3 //почему у нюкерской пушки БР ноль???
	sharpness = SHARP_EDGED
	wound_falloff_tile = 0

///ammo casings (CASELESS AMMO CASINGS WOOOOOOOO)///

/obj/item/ammo_casing/caseless/flechetteap
	name = "flechette (armor piercing)"
	desc = "Игла, изготовленная из вольфрамового сплава."
	projectile_type = /obj/item/projectile/bullet/cflechetteap
	caliber = "flechette"
	throwforce = 1
	throw_speed = 3

/obj/item/ammo_casing/caseless/flechettes
	name = "flechette (serrated)"
	desc = "Зазубренное стрело, изготовленное из специального сплава, способное резко деформироваться при проникновении в человеческую плоть."
	projectile_type = /obj/item/projectile/bullet/cflechettes
	caliber = "flechette"
	throwforce = 2
	throw_speed = 3
	embedding = list("embedded_pain_multiplier" = 0, "embed_chance" = 40, "embedded_fall_chance" = 10)

///magazine///

/obj/item/ammo_box/magazine/flechette
	name = "flechette magazine (armor piercing)"
	icon = 'modular_citadel/icons/obj/guns/cit_guns.dmi'
	icon_state = "flechettemag"
	ammo_type = /obj/item/ammo_casing/caseless/flechetteap
	caliber = "flechette"
	max_ammo = 40
	multiple_sprites = 2

/obj/item/ammo_box/magazine/flechette/s
	name = "flechette magazine (serrated)"
	ammo_type = /obj/item/ammo_casing/caseless/flechettes

///the gun itself///

/obj/item/gun/ballistic/automatic/flechette
	name = "\improper CX Flechette Launcher"
	desc = "Пистолет-пулемет с иглой и нетрадиционной рамкой булл-пап."
	icon = 'modular_citadel/icons/obj/guns/cit_guns.dmi'
	icon_state = "flechettegun"
	item_state = "gun"
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = 0
	pin = /obj/item/firing_pin/implant/pindicate
	mag_type = /obj/item/ammo_box/magazine/flechette
	fire_sound = 'sound/weapons/rifleshot.ogg'
	can_suppress = 0
	burst_size = 5
	fire_delay = 1
	casing_ejector = 0
	spread = 10
	recoil = 0.05
	automatic_burst_overlay = FALSE
	var/magtype = "flechettegun"
	projectile_damage_multiplier = 1.65

/obj/item/gun/ballistic/automatic/flechette/update_overlays()
	. = ..()
	if(magazine)
		. += "[magtype]-magazine"

/obj/item/gun/ballistic/automatic/flechette/update_icon_state()
	icon_state = "[initial(icon_state)][chambered ? "" : "-e"]"

///unique variant///

/obj/item/projectile/bullet/cflechetteshredder	//you only get this with a 30TC bundle,5 magazines, as such this should be the superior ammotype
	name = "flechette (shredder)"
	damage = 10
	dismemberment = 15
	wound_bonus = 20
	armour_penetration = BULLET_BR20
	sharpness = SHARP_EDGED
	wound_falloff_tile = 0

/obj/item/ammo_casing/caseless/flechetteshredder
	name = "flechette (shredder)"
	desc = "Зубчатое лезвие из специального сплава, образующее монофильную кромку."
	projectile_type = /obj/item/projectile/bullet/cflechetteshredder

/obj/item/ammo_box/magazine/flechette/shredder
	name = "flechette magazine (shredder)"
	icon_state = "shreddermag"
	ammo_type = /obj/item/ammo_casing/caseless/flechetteshredder

/obj/item/gun/ballistic/automatic/flechette/shredder
	name = "\improper CX Shredder"
	desc = "Пистолет-пулемет с иглами, изготовленный из сверхлегкого углепластика, оптимизированный для стрельбы зазубренными мононитями."
	w_class = WEIGHT_CLASS_SMALL
	spread = 15
	recoil = 0.1
	magtype = "shreddergun"

/*/////////////////////////////////////////////////////////////
//////////////////////// Zero's Meme //////////////////////////
*//////////////////////////////////////////////////////////////
/obj/item/ammo_box/magazine/toy/AM4B
	name = "foam force AM4-B magazine"
	icon = 'modular_citadel/icons/obj/guns/cit_guns.dmi'
	icon_state = "AM4MAG-60"
	max_ammo = 60
	multiple_sprites = 0
	custom_materials = list(/datum/material/iron = 200)

/obj/item/gun/ballistic/automatic/AM4B
	name = "AM4-B"
	desc = "Реликвия ушедшей эпохи. Никто толком не знает, почему оно здесь. Имеет полихромное покрытие."
	icon = 'modular_citadel/icons/obj/guns/cit_guns.dmi'
	icon_state = "AM4"
	item_state = "arg"
	mag_type = /obj/item/ammo_box/magazine/toy/AM4B
	can_suppress = 0
	item_flags = NEEDS_PERMIT
	casing_ejector = 0
	spread = 30		//Assault Rifleeeeeee
	w_class = WEIGHT_CLASS_NORMAL
	burst_size = 1	//Shh.
	fire_delay = 15
	automatic_burst_overlay = FALSE
	var/body_state = "AM4-Body"
	var/body_color = "#3333aa"

/obj/item/gun/ballistic/automatic/AM4B/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/update_icon_updates_onmob)

/obj/item/gun/ballistic/automatic/AM4B/update_overlays()
	. = ..()
	if(!body_state)
		return
	var/mutable_appearance/body_overlay = mutable_appearance('modular_citadel/icons/obj/guns/cit_guns.dmi', body_state)
	if(body_color)
		body_overlay.color = body_color
	. += body_overlay

/obj/item/gun/ballistic/automatic/AM4B/AltClick(mob/living/user)
	. = ..()
	if(!in_range(src, user))	//Basic checks to prevent abuse
		return
	. = TRUE
	if(user.incapacitated() || !istype(user))
		to_chat(user, "<span class='warning'>You can't do that right now!</span>")
		return
	if(alert("Are you sure you want to recolor your gun?", "Confirm Repaint", "Yes", "No") == "Yes")
		var/body_color_input = tgui_input_color(usr,"","Choose Shroud Color",body_color)
		if(body_color_input)
			body_color = sanitize_hexcolor(body_color_input, desired_format=6, include_crunch=1)
		update_icon()

/obj/item/gun/ballistic/automatic/AM4B/examine(mob/user)
	. = ..()
	. += "<span class='notice'>Alt-click to recolor it.</span>"

/obj/item/ammo_box/magazine/toy/AM4C
	name = "foam force AM4-C magazine"
	icon = 'modular_citadel/icons/obj/guns/cit_guns.dmi'
	icon_state = "AM4MAG-32"
	max_ammo = 32
	multiple_sprites = 0
	custom_materials = list(/datum/material/iron = 200)

/obj/item/gun/ballistic/automatic/AM4C
	name = "AM4-C"
	desc = "Реликвия ушедшей эпохи. Этот кажется более новым, но менее эффективным."
	icon = 'modular_citadel/icons/obj/guns/cit_guns.dmi'
	icon_state = "AM4C"
	item_state = "arg"
	mag_type = /obj/item/ammo_box/magazine/toy/AM4C
	can_suppress = 0
	item_flags = NEEDS_PERMIT
	casing_ejector = 0
	spread = 45		//Assault Rifleeeeeee
	w_class = WEIGHT_CLASS_NORMAL
	burst_size = 4	//Shh.
	fire_delay = 1
	automatic_burst_overlay = FALSE
