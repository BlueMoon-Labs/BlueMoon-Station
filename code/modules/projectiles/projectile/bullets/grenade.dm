// 40mm (Grenade Launcher

/obj/item/projectile/bullet/a40mm
	name ="40mm grenade"
	desc = "ВОЗЬМИ НАСТОЯЩЕЕ ОРУЖИЕ"
	icon_state= "bolter"
	damage = 60
	armour_penetration = BULLET_BR6   // BLUEMOON ADD

/obj/item/projectile/bullet/a40mm/on_hit(atom/target, blocked = FALSE)
	..()
	explosion(target, -1, 0, 2, 1, 0, flame_range = 3)
	return BULLET_ACT_HIT
