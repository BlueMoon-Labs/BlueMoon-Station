// Боеприпасы Abielle Smart-SMG — порт из MyHornyHell.
// Безгильзовый .160 Smart: гильза при выстреле исчезает, пуля сама наводится
// на цель (или ближайшего моба в auto_lock_range тайлов от точки прицеливания).

/obj/item/ammo_box/magazine/smartgun
	name = "Abielle magazine (.160 Smart)"
	desc = "Глубокий магазин под .160 Smart, подходящий для Abielle Smart-SMG."
	icon = 'modular_bluemoon/icons/obj/weapons/guns/ammo.dmi'
	icon_state = "smartgun"
	ammo_type = /obj/item/ammo_casing/caseless/smartgun
	max_ammo = 50
	multiple_sprites = 0
	caliber = "smartgun"

/obj/item/ammo_box/magazine/smartgun/update_icon_state()
	icon_state = "smartgun-[stored_ammo.len ? "full" : "empty"]"

/obj/item/ammo_casing/caseless/smartgun
	name = ".160 smart bullet"
	desc = "Пуля .160 Smart с небольшим зарядом метательного пороха на дне."
	icon = 'modular_bluemoon/icons/obj/weapons/guns/ammo.dmi'
	icon_state = "smartgun_casing"
	caliber = "smartgun"
	projectile_type = /obj/item/projectile/bullet/smartgun
	/// За сколько тайлов от точки прицеливания искать цель для автозахвата
	var/auto_lock_range = 2

/obj/item/ammo_casing/caseless/smartgun/ready_proj(atom/target, mob/living/user, quiet, zone_override = "", fired_from)
	. = ..()
	if(!BB)
		return
	if(!isturf(target))
		BB.set_homing_target(target)
		new /obj/effect/temp_visual/smartgun_target(get_turf(target))
	else
		var/atom/aimbot_target = locate(/mob/living) in range(auto_lock_range, target)
		if(aimbot_target)
			BB.set_homing_target(aimbot_target)
			new /obj/effect/temp_visual/smartgun_target(get_turf(aimbot_target))

/obj/item/projectile/bullet/smartgun
	name = ".160 smart bullet"
	icon = 'modular_bluemoon/icons/obj/weapons/guns/projectiles.dmi'
	icon_state = "smartgun"
	damage = 10
	pixels_per_second = TILES_TO_PIXELS(12)
	homing_turn_speed = 200
	homing_inaccuracy_min = 4
	homing_inaccuracy_max = 10
	embedding = list(embed_chance=10, fall_chance=5, jostle_chance=3, ignore_throwspeed_threshold=TRUE, pain_stam_pct=0.25, pain_mult=3, jostle_pain_mult=6, rip_time=0.5 SECONDS)

/obj/effect/temp_visual/smartgun_target
	name = "smartgun target reticle"
	desc = "Голографический прицел, который, вероятно, означает, что вам стоит бежать."
	icon_state = "launchpad_pull"
	duration = 0.25 SECONDS
