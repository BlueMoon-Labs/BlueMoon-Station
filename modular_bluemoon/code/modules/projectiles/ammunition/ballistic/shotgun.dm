/obj/item/ammo_casing/shotgun/flechette
	name = "flechette shell"
	desc = "Гильза для дробовика, наполненная небольшими металлическими дротиками. Протыкает множество крошечных дырок как в мясе, так и в кевларе. Полезно для превращения внутреннего \
		во внешнее."
	icon = 'modular_bluemoon/icons/obj/ammo.dmi'
	icon_state = "flechette"
	projectile_type = /obj/item/projectile/bullet/pellet/shotgun_flechette
	pellets = 4
	variance = 15

/obj/item/ammo_casing/shotgun/frangible
	name = "frangible slug"
	desc = "Слабый противоматериальный снаряд, предназначенный для выбития шлюза, разрушения баррикад и сооружений. Неэффективен против людей."
	icon = 'modular_bluemoon/icons/obj/ammo.dmi'
	icon_state = "breacher"
	projectile_type = /obj/item/projectile/bullet/frangible_slug

/obj/item/ammo_casing/slug23
	name = "23 slug"
	desc = "Свинцовая пуля 23 калибра."
	icon = 'modular_bluemoon/icons/obj/ammo.dmi'
	icon_state = "23slug"
	caliber = "23"
	projectile_type = /obj/item/projectile/bullet/slug23

/obj/item/ammo_casing/slug_rubber23
	name = "23 rubber slug"
	desc = "Резиновая пуля 23 калибра."
	icon = 'modular_bluemoon/icons/obj/ammo.dmi'
	icon_state = "23ruberslug"
	caliber = "23"
	projectile_type = /obj/item/projectile/bullet/slug_rubber23
	harmful = FALSE

/obj/item/ammo_casing/buckshot23
	name = "23 buckshot shell"
	desc = "Картечь 23-го калибра."
	icon = 'modular_bluemoon/icons/obj/ammo.dmi'
	icon_state = "23buckshot"
	caliber = "23"
	projectile_type = /obj/item/projectile/bullet/pellet/buckshot23
	pellets = 8
	variance = 25

/obj/item/ammo_casing/rubbershot23
	name = "23 rubbershot shell"
	desc = "Резиновая дробовая гильза 23 калибра."
	icon = 'modular_bluemoon/icons/obj/ammo.dmi'
	icon_state = "23rubershot"
	caliber = "23"
	projectile_type = /obj/item/projectile/bullet/pellet/rubbershot23
	harmful = FALSE
	pellets = 8
	variance = 25

/obj/item/ammo_box/slug23
	name = "ammo box (23 slugs)"
	icon = 'modular_bluemoon/icons/obj/ammo.dmi'
	icon_state = "slug23box"
	ammo_type = /obj/item/ammo_casing/slug23
	caliber = "23"
	max_ammo = 12
	multiple_sprites = 0

/obj/item/ammo_box/slug_rubber23
	name = "ammo box (23 rubber slugs)"
	icon = 'modular_bluemoon/icons/obj/ammo.dmi'
	icon_state = "ruberslug23box"
	ammo_type = /obj/item/ammo_casing/slug_rubber23
	caliber = "23"
	max_ammo = 12
	multiple_sprites = 0

/obj/item/ammo_box/buckshot23
	name = "ammo box (23 buckshots)"
	icon = 'modular_bluemoon/icons/obj/ammo.dmi'
	icon_state = "buckshot23box"
	ammo_type = /obj/item/ammo_casing/buckshot23
	caliber = "23"
	max_ammo = 12
	multiple_sprites = 0

/obj/item/ammo_box/rubbershot23
	name = "ammo box (23 rubbershots)"
	icon = 'modular_bluemoon/icons/obj/ammo.dmi'
	icon_state = "rubershot23box"
	ammo_type = /obj/item/ammo_casing/rubbershot23
	caliber = "23"
	max_ammo = 12
	multiple_sprites = 0
