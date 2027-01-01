/obj/item/ammo_casing/caseless/magspear
	name = "magnetic spear"
	desc = "Копье многоразового использования, которое обычно заряжается в кинетические ружья."
	projectile_type = /obj/item/projectile/bullet/reusable/magspear
	caliber = "speargun"
	icon_state = "magspear"
	throwforce = 15 //still deadly when thrown
	throw_speed = 3

/obj/item/ammo_casing/caseless/laser
	name = "laser casing"
	desc = "Вы не должны этого видеть."
	caliber = LASER
	icon_state = "s-casing-live"
	projectile_type = /obj/item/projectile/beam
	fire_sound = 'sound/weapons/laser.ogg'
	firing_effect_type = /obj/effect/temp_visual/dir_setting/firing_effect/energy

/obj/item/ammo_casing/caseless/laser/lasgun
	projectile_type = /obj/item/projectile/beam/laser/lasgun
	fire_sound = 'sound/weapons/lasgun.ogg'
	firing_effect_type = /obj/effect/temp_visual/dir_setting/firing_effect/energy
	click_cooldown_override = 1

/obj/item/ammo_casing/caseless/laser/gatling
	projectile_type = /obj/item/projectile/beam/weak/penetrator
	variance = 0.8
	click_cooldown_override = 1
