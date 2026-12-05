// .50 (Sniper)

#define SNIPER_HEAD_GIB_CLOSE_RANGE 2
#define SNIPER_HEAD_GIB_CHANCE 50
#define SNIPER_HEAD_GIB_ARMOR_THRESHOLD 50

/obj/item/projectile/bullet/p50
	name = ".50 bullet"
	pixels_per_second = TILES_TO_PIXELS(25)
	damage = 70
	knockdown = 100
	dismemberment = 50
	armour_penetration = BULLET_BR10
	zone_accuracy_factor = 100
	var/breakthings = TRUE
	var/can_head_gib = TRUE
	wound_bonus = 20
	bare_wound_bonus = 10

/obj/item/projectile/bullet/p50/on_hit(atom/target, blocked = 0)
	if(isobj(target) && (blocked != 100) && breakthings)
		var/obj/O = target
		O.take_damage(80, BRUTE, BULLET, FALSE)
	. = ..()
	if(blocked >= 100)
		return .
	if(iscarbon(target) && can_head_gib)
		var/mob/living/carbon/C = target
		if(def_zone != BODY_ZONE_HEAD || !starting || get_dist(starting, get_turf(C)) > SNIPER_HEAD_GIB_CLOSE_RANGE)
			return .
		var/obj/item/bodypart/head_bp = C.get_bodypart(BODY_ZONE_HEAD)
		if(head_bp && C.getarmor(head_bp, BULLET) >= SNIPER_HEAD_GIB_ARMOR_THRESHOLD)
			return .
		if(prob(SNIPER_HEAD_GIB_CHANCE))
			C.gib_head()
	return .

/obj/item/projectile/bullet/p50/soporific
	armour_penetration = BULLET_BR0
	damage = 0
	dismemberment = 0
	knockdown = 0
	breakthings = FALSE
	can_head_gib = FALSE
	wound_bonus = 5
	bare_wound_bonus = 0

/obj/item/projectile/bullet/p50/soporific/on_hit(atom/target, blocked = FALSE)
	if((blocked != 100) && isliving(target))
		var/mob/living/L = target
		L.Sleeping(400)
	return ..()

/obj/item/projectile/bullet/p50/penetrator
	name = "penetrator round"
	icon_state = "gauss"
	damage = 60
	armour_penetration = BULLET_BR20
	projectile_piercing = PASSMOB
	projectile_phasing = (ALL & (~PASSMOB))
	dismemberment = 0
	knockdown = 0
	breakthings = FALSE

/obj/item/projectile/bullet/p50/penetrator/shuttle
	icon_state = "gaussstrong"
	damage = 25
	armour_penetration = BULLET_BR14
	pixels_per_second = TILES_TO_PIXELS(33.33)
	range = 16

#undef SNIPER_HEAD_GIB_CLOSE_RANGE
#undef SNIPER_HEAD_GIB_CHANCE
#undef SNIPER_HEAD_GIB_ARMOR_THRESHOLD
