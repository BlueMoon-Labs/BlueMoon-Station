/obj/item/ammo_casing/energy/laser/microfusion
	name = "microfusion energy lens"
	projectile_type = /obj/item/projectile/beam/laser/microfusion
	e_cost = 100
	select_name = "laser"
	fire_sound = 'modular_bluemoon/code/modules/modular_laser_rifle/sounds/laser.ogg'

/obj/item/ammo_casing/energy/laser/microfusion/Initialize(mapload, obj/item/ammo_casing/energy/laser/microfusion/previous_lens)
	if(previous_lens)
		projectile_type = previous_lens.projectile_type
		e_cost = previous_lens.e_cost
		pellets = previous_lens.pellets
		variance = previous_lens.variance
		harmful = previous_lens.harmful
	return ..()

/obj/item/ammo_casing/energy/laser/microfusion/fire_casing(atom/target, mob/living/user, params, distro, quiet, zone_override, spread, atom/fired_from)
	if(!get_turf(target) || !get_turf(user))
		return FALSE
	return ..()

/obj/item/ammo_casing/energy/laser/microfusion/ready_proj(atom/target, mob/living/user, quiet, zone_override, fired_from)
	. = ..()
	var/obj/item/gun/microfusion/gun = fired_from
	if(!BB || !istype(gun))
		return
	var/obj/item/microfusion_gun_attachment/rgb/spectrograph = locate(/obj/item/microfusion_gun_attachment/rgb) in gun.attachments
	if(!spectrograph)
		return
	BB.icon = 'modular_bluemoon/code/modules/microfusion/icons/projectiles.dmi'
	BB.icon_state = istype(BB, /obj/item/projectile/beam/microfusion_disabler) ? "disabler_greyscale" : "laser_greyscale"
	BB.glow_icon = BB.icon
	BB.glow_icon_state = BB.icon_state
	BB.color = spectrograph.beam_color
	BB.fired_light_color = spectrograph.beam_color

/obj/item/projectile/beam/laser/microfusion
	name = "microfusion laser"
	icon = 'modular_bluemoon/code/modules/microfusion/icons/projectiles.dmi'
	glow_icon = 'modular_bluemoon/code/modules/microfusion/icons/projectiles.dmi'
	glow_icon_state = null
	fired_light_color = LIGHT_COLOR_RED
	damage = 25

/obj/item/projectile/beam/microfusion_disabler
	parent_type = /obj/item/projectile/beam/disabler
	name = "microfusion disabler laser"
	icon = 'modular_bluemoon/code/modules/microfusion/icons/projectiles.dmi'
	icon_state = "disabler"
	glow_icon_state = null
	fired_light_color = LIGHT_COLOR_LIGHTBLUE
	damage = 41

/obj/item/projectile/beam/laser/microfusion/superheated
	name = "superheated microfusion laser"
	icon_state = "laser_greyscale"
	damage = 20
	color = LIGHT_COLOR_FIRE
	light_color = LIGHT_COLOR_FIRE
	fired_light_color = LIGHT_COLOR_FIRE

/obj/item/projectile/beam/laser/microfusion/superheated/on_hit(atom/target, blocked = FALSE)
	. = ..()
	if(blocked < 100 && isliving(target))
		var/mob/living/living = target
		living.adjust_fire_stacks(2)
		living.IgniteMob()

/obj/item/projectile/beam/laser/microfusion/hellfire
	name = "hellfire microfusion laser"
	icon_state = "laser_greyscale"
	wound_bonus = 15
	damage = 20
	pixels_per_second = TILES_TO_PIXELS(29)
	color = LIGHT_COLOR_FLARE
	light_color = LIGHT_COLOR_FLARE
	fired_light_color = LIGHT_COLOR_FLARE

/obj/item/projectile/beam/laser/microfusion/scatter
	name = "scatter microfusion laser"
	damage = 25 / 3

/obj/item/projectile/beam/laser/microfusion/scatter/max
	damage = 25 / 7

/obj/item/projectile/beam/laser/microfusion/repeater
	damage = 12.5

/obj/item/projectile/beam/laser/microfusion/penetrator
	name = "focused microfusion laser"
	damage = 20
	armour_penetration = 50

/obj/item/projectile/beam/laser/microfusion/lance
	name = "lance microfusion laser"
	damage = 50
	tracer_type = /obj/effect/projectile/tracer/heavy_laser
	muzzle_type = /obj/effect/projectile/muzzle/heavy_laser
	impact_type = /obj/effect/projectile/impact/heavy_laser
	pixels_per_second = TILES_TO_PIXELS(44)

/obj/item/projectile/beam/laser/microfusion/xray
	name = "x-ray microfusion laser"
	icon_state = "laser_greyscale"
	color = COLOR_GREEN
	light_color = COLOR_GREEN
	fired_light_color = COLOR_GREEN
	projectile_piercing = PASSCLOSEDTURF | PASSGRILLE | PASSGLASS

/obj/item/projectile/beam/laser/microfusion/honk
	name = "funny microfusion laser"
	icon_state = "laser_greyscale"
	color = COLOR_VIVID_YELLOW
	light_color = COLOR_VIVID_YELLOW
	fired_light_color = COLOR_VIVID_YELLOW
	damage_type = STAMINA
	damage = 25
	flag = ENERGY
	hitsound = 'sound/misc/slip.ogg'
	impact_type = /obj/effect/projectile/impact/disabler

/obj/item/projectile/beam/laser/microfusion/honk/on_hit(atom/target, blocked = FALSE)
	. = ..()
	if(blocked < 100 && isliving(target))
		var/mob/living/living = target
		living.slip(2 SECONDS, 0, src, NO_SLIP_WHEN_WALKING)
