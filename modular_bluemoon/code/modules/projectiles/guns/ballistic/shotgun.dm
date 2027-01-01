#define KS23_HEAD_GIB_CLOSE_RANGE 2
#define KS23_HEAD_GIB_CHANCE 30
#define KS23_HEAD_GIB_ARMOR_THRESHOLD 50
#define KS23_RUBBER_HEAD_EFFECT_CHANCE 25

// КС-23 слаг — BR4, огромный калибр
/obj/item/projectile/bullet/slug23
	name = "23 shotgun slug"
	damage = 70
	stamina = 70
	armour_penetration = BULLET_BR10
	sharpness = SHARP_POINTY
	wound_bonus = 5

/obj/item/projectile/bullet/slug23/on_hit(atom/target, blocked = 0)
	if(isobj(target) && (blocked != 100))
		var/obj/O = target
		O.take_damage(80, BRUTE, BULLET, FALSE)
	. = ..()
	if(blocked >= 100)
		return .
	if(iscarbon(target))
		var/mob/living/carbon/C = target
		if(def_zone != BODY_ZONE_HEAD || !starting || get_dist(starting, get_turf(C)) > KS23_HEAD_GIB_CLOSE_RANGE)
			return .
		var/obj/item/bodypart/head_bp = C.get_bodypart(BODY_ZONE_HEAD)
		if(head_bp && C.getarmor(head_bp, BULLET) >= KS23_HEAD_GIB_ARMOR_THRESHOLD)
			return .
		if(prob(KS23_HEAD_GIB_CHANCE))
			C.gib_head()
	return .

/obj/item/projectile/bullet/slug_rubber23
	name = "23 rubber slug"
	damage = 20
	stamina = 120
	armour_penetration = BULLET_BR0
	wound_bonus = 2
	sharpness = SHARP_NONE
	embedding = null

	nonlethal_headshot_chance = KS23_RUBBER_HEAD_EFFECT_CHANCE

/obj/item/projectile/bullet/pellet/rubbershot23
	name = "23 rubbershot pellet"
	icon_state = "pellet"
	damage = 3
	stamina = 18
	armour_penetration = BULLET_BR0
	sharpness = SHARP_NONE
	embedding = null

	nonlethal_headshot_chance = KS23_RUBBER_HEAD_EFFECT_CHANCE

// Стартовые AP для пеллетов — высокие, но быстро падают через Range()
// КС-23 боевая дробь — BR3 в упор (шьёт бронежилет), BR0 на 4+ тайлах
/obj/item/projectile/bullet/pellet/buckshot23
	name = "23 buckshot pellet"
	icon_state = "pellet"
	damage = 12
	stamina = 8
	wound_bonus = 5
	bare_wound_bonus = 5
	wound_falloff_tile = -2.5
	armour_penetration = BULLET_BR8 // у этого вообще было не правильно выставленно АП

/obj/item/ammo_box/magazine/internal/shot/KS23
	name = "KS-23 shotgun internal magazine"
	ammo_type = /obj/item/ammo_casing/buckshot23
	caliber = "23"
	max_ammo = 3

/obj/item/gun/ballistic/shotgun/KS23
	name = "KS-23 shotgun"
	desc = "Военные преступления – это весело!"
	icon = 'modular_bluemoon/icons/obj/guns/projectile.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/guns_righthand.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/back.dmi'
	fire_sound = 'modular_bluemoon/sound/weapons/fire_KS23.ogg'
	icon_state = "KS-23"
	item_state = "KS-23"
	fire_delay = 7
	mag_type = /obj/item/ammo_box/magazine/internal/shot/KS23

/obj/item/gun/ballistic/shotgun/KS23/pump_unload(mob/M)
	if(chambered)//We have a shell in the chamber
		chambered.forceMove(drop_location())//Eject casing
		chambered.bounce_away()
		chambered = null
		playsound(src, 'modular_bluemoon/sound/weapons/shell_fall_KS23.ogg', 45, 1)

/obj/item/gun/ballistic/shotgun/KS23/Inquisitor
	name = "Righteous Wrath of the Faithful"
	desc = "Не бойся, Джон!"
	icon_state = "KS-23TheInquisitor"
	item_state = "KS-23TheInquisitor"
