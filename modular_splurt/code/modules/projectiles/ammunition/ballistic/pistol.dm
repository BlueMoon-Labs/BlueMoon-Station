// .22 LR — BR0 (самый слабый боевой)
/obj/item/projectile/bullet/c22lr
	name = ".22 Long Rifle bullet"
	damage = 15
	armour_penetration = BULLET_BR0   // BLUEMOON ADD


/obj/item/ammo_casing/c22lr
	name = ".22 Long rifle bullet casing"
	desc = "Гильза от пули .22LR."
	caliber = ".22"
	projectile_type = /obj/item/projectile/bullet/c22lr

/obj/item/projectile/bullet/c22lr/rubber
	armour_penetration = BULLET_BR0
	damage = 1
	stamina = 15
	sharpness = SHARP_NONE
	embedding = null

/obj/item/ammo_casing/c22lr/rubber
	name = ".22 Long rifle bullet casing (rubber)"
	projectile_type = /obj/item/projectile/bullet/c22lr/rubber
	harmful = FALSE

/obj/item/ammo_casing/a357/rubber
	name = ".357 Rubber bullet casing"
	desc = "Патрон калибра .357 с резиновой пулей."
	caliber = "357"
	projectile_type = /obj/item/projectile/bullet/a357/rubber
	harmful = FALSE

/obj/item/projectile/bullet/a357/rubber
	name = ".357 Rubber bullet"
	damage = 15
	stamina = 90
	armour_penetration = BULLET_BR0
	sharpness = SHARP_NONE
	embedding = null

/datum/design/a357rubber
	name = "Revolver Bullet (.357 Rubber)"
	id = "a357r"
	build_type = AUTOLATHE
	materials = list(/datum/material/iron = 4000)
	build_path = /obj/item/ammo_casing/a357/rubber
	category = list("hacked", "Security")
