/obj/item/ammo_casing/a308
	name = ".308 bullet casing"
	desc = "Гильза от пули .308."
	icon_state = "762-casing"
	caliber = ".308"
	projectile_type = /obj/item/projectile/bullet/a308
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 400)

/obj/item/projectile/bullet/a308
	name = ".308 bullet"
	damage = 45
	armour_penetration = BULLET_BR8   // .308 = 7,62x51, натовский снайперский калибр
	wound_bonus = 15
	wound_falloff_tile = 0

/obj/item/ammo_casing/a308/sleepy
	name = ".308 bullet casing (Soporific)"
	desc = "Снотворная оболочка для пули .308."
	projectile_type = /obj/item/projectile/bullet/a308/sleepy
	can_be_printed = FALSE

/obj/item/projectile/bullet/a308/sleepy
	name =".308 Soporific bullet"
	armour_penetration = 0
	damage = 0
	dismemberment = 0
	knockdown = 0

/obj/item/projectile/bullet/a308/sleepy/on_hit(atom/target, blocked = FALSE)
	if((blocked != 100) && isliving(target))
		var/mob/living/L = target
		L.Sleeping(200)
	return ..()

/obj/item/ammo_casing/a308/rubber
	name = ".308 bullet casing (Rubber)"
	desc = "Гильза от пули .308."
	icon_state = "762-casing"
	caliber = ".308"
	projectile_type = /obj/item/projectile/bullet/a308/rubber //bluemoon change
	harmful = FALSE
	advanced_print_req = FALSE
	custom_materials = list(/datum/material/glass = 400)

/obj/item/projectile/bullet/a308/rubber
	name = ".308 Rubber bullet"
	damage = 3
	armour_penetration = BULLET_BR0
	wound_bonus = 5
	stamina = 50
	sharpness = SHARP_NONE
	embedding = null

/obj/item/projectile/bullet/kaiju
	name = "8.83 Kaiju Bullet"
	damage = 100
	armour_penetration = BULLET_BR7   // всё равно - щитспавн
	wound_bonus = 5
	wound_falloff_tile = 0

/obj/item/ammo_casing/kaiju
	name = "8.83 Kaiju bullet casing"
	desc = "Гильза от пули Кайдзю."
	icon_state = "762-casing"
	caliber = "kaiju"
	projectile_type = /obj/item/projectile/bullet/kaiju

/obj/item/projectile/bullet/a543
	name = "5.43mm bullet"
	damage = 35
	armour_penetration = BULLET_BR7   // Винтовочный калибр розовой пушки из гейта
	wound_bonus = 12
	wound_falloff_tile = 0

/obj/item/ammo_casing/a543
	name = "5.43mm bullet casing"
	desc = "Гильза от пули 5,43 мм."
	icon_state = "762-casing"
	caliber = ".543"
	projectile_type = /obj/item/projectile/bullet/a543

/obj/item/projectile/bullet/a543/rubber
	name = "5.43mm Rubber bullet"
	damage = 1
	armour_penetration = BULLET_BR0
	wound_bonus = 5
	stamina = 30
	sharpness = SHARP_NONE
	embedding = null

/obj/item/ammo_casing/a543/rubber
	name = "5.43mm bullet casing"
	desc = "Гильза от пули 5,43 мм."
	icon_state = "762-casing"
	caliber = ".543"
	projectile_type = /obj/item/projectile/bullet/a543/rubber
	harmful = FALSE

/obj/item/ammo_casing/g45l
	name= ".45 Long bullet casing (Rubber)"
	desc = "Длинная гильза калибра .45."
	caliber = ".45l"
	projectile_type = /obj/item/projectile/bullet/g45l
	harmful = FALSE

/obj/item/ammo_casing/g45l/lehtal
	name= ".45 Long bullet casing (Lethal)"
	projectile_type = /obj/item/projectile/bullet/g45l/lethal

// .45 Long — BR0 резина, BR1 летальный
/obj/item/projectile/bullet/g45l
	name = ".45 Long Rubber bullet"
	damage = 3
	armour_penetration = BULLET_BR0
	wound_bonus = 5
	stamina = 35
	sharpness = SHARP_NONE
	embedding = null

/obj/item/projectile/bullet/g45l/lethal
	name = ".45 Long Lethal bullet"
	damage = 35
	armour_penetration = BULLET_BR7
	wound_bonus = 15
	stamina = 0
	sharpness = SHARP_EDGED
