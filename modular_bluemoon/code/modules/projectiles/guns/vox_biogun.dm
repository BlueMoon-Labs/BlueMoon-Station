// Bluemoon ADD: Paradise's biocore launcher uses the native caseless-ammunition path in BlueMoon.

/obj/item/gun/ballistic/vox_biogun // Bluemoon ADD
	name = "Vox biocore launcher"
	desc = "Рейдерский метатель живых биоядер. Внутренний магазин вмещает три ядра."
	icon = 'modular_bluemoon/icons/obj/guns/vox_weapons.dmi'
	icon_state = "biogun"
	item_state = "spike_long0"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/vox/guns_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/vox/guns_righthand.dmi'
	w_class = WEIGHT_CLASS_HUGE
	slot_flags = ITEM_SLOT_BACK
	casing_ejector = FALSE
	can_suppress = FALSE
	gun_flags = 0
	fire_sound = 'sound/weapons/bolathrow.ogg'
	mag_type = /obj/item/ammo_box/magazine/internal/vox_biocore

/obj/item/gun/ballistic/vox_biogun/can_trigger_gun(mob/living/user) // Bluemoon ADD
	if(!isvox(user))
		to_chat(user, span_warning("Рукоять [src] рассчитана на когти вокса."))
		return FALSE
	return ..()

/obj/item/gun/ballistic/vox_biogun/can_shoot() // Bluemoon ADD
	return !!chambered?.BB

/obj/item/gun/ballistic/vox_biogun/attackby(obj/item/A, mob/user, params) // Bluemoon ADD
	if(!istype(A, /obj/item/ammo_casing/caseless/vox_biocore))
		return ..()
	if(!magazine || get_ammo() >= magazine.max_ammo)
		to_chat(user, span_warning("В [src] нет места для нового биоядра."))
		return TRUE
	if(magazine.attackby(A, user, params, TRUE))
		chamber_round()
		update_appearance()
		to_chat(user, span_notice("Ты заряжаешь биоядро в [src]."))
	return TRUE

/obj/item/gun/ballistic/vox_biogun/attack_self(mob/living/user) // Bluemoon ADD
	if(!chambered)
		to_chat(user, span_notice("[src] пуст."))
		return FALSE
	var/obj/item/ammo_casing/core = chambered
	chambered = null
	core.forceMove(drop_location())
	user.put_in_hands(core)
	chamber_round()
	update_appearance()
	return TRUE

/obj/item/gun/ballistic/vox_biogun/update_icon_state() // Bluemoon ADD
	. = ..()
	item_state = "spike_long[clamp(get_ammo(), 0, 3)]"

/obj/item/gun/ballistic/vox_biogun/update_overlays() // Bluemoon ADD
	. = ..()
	var/count = clamp(get_ammo(), 0, 3)
	if(count)
		. += "biogun_charge[count]"

/obj/item/ammo_box/magazine/internal/vox_biocore // Bluemoon ADD
	name = "Vox biocore chamber"
	ammo_type = /obj/item/ammo_casing/caseless/vox_biocore
	caliber = "vox_biocore"
	max_ammo = 3
	start_empty = TRUE

/obj/item/ammo_casing/caseless/vox_biocore // Bluemoon ADD
	name = "Vox biocore (viscerator)"
	desc = "Пульсирующее биоядро для метателя воксов. Высвобождает биомеханических существ при попадании."
	icon = 'modular_bluemoon/icons/obj/guns/vox_weapons.dmi'
	icon_state = "biocore"
	caliber = "vox_biocore"
	projectile_type = /obj/item/projectile/vox_biocore

/obj/item/ammo_casing/caseless/vox_biocore/stamina // Bluemoon ADD
	name = "Vox biocore (stakikamka)"
	projectile_type = /obj/item/projectile/vox_biocore/stamina

/obj/item/ammo_casing/caseless/vox_biocore/acid // Bluemoon ADD
	name = "Vox biocore (acikikid)"
	projectile_type = /obj/item/projectile/vox_biocore/acid

/obj/item/ammo_casing/caseless/vox_biocore/kusaka // Bluemoon ADD
	name = "Vox biocore (kusakika)"
	projectile_type = /obj/item/projectile/vox_biocore/kusaka

/obj/item/ammo_casing/caseless/vox_biocore/taran // Bluemoon ADD
	name = "Vox biocore (tarakikan)"
	projectile_type = /obj/item/projectile/vox_biocore/taran

/obj/item/ammo_casing/caseless/vox_biocore/tox // Bluemoon ADD
	name = "Vox biocore (toxikikic)"
	projectile_type = /obj/item/projectile/vox_biocore/tox

/obj/item/projectile/vox_biocore // Bluemoon ADD
	name = "airborne Vox biocore"
	icon = 'modular_bluemoon/icons/obj/guns/vox_weapons.dmi'
	icon_state = "biocore"
	damage = 20
	damage_type = BRUTE
	stamina = 20
	range = 25
	var/brood_type = /mob/living/simple_animal/hostile/viscerator/vox_brood
	var/brood_count = 3
	var/hatched = FALSE

/obj/item/projectile/vox_biocore/on_hit(atom/target, blocked = 0, pierce_hit) // Bluemoon ADD
	var/turf/landing = get_turf(target)
	if(!istype(landing, /turf/open))
		landing = get_step(landing, turn(dir, 180))
	hatch(landing)
	return ..()

/obj/item/projectile/vox_biocore/on_range() // Bluemoon ADD
	hatch(get_turf(src))
	return ..()

/// Releases the selected brood once, and only onto an open turf.
/obj/item/projectile/vox_biocore/proc/hatch(turf/landing) // Bluemoon ADD
	if(hatched || !istype(landing, /turf/open))
		return
	hatched = TRUE
	for(var/index in 1 to brood_count)
		new brood_type(landing)
	do_sparks(3, TRUE, landing)

/obj/item/projectile/vox_biocore/stamina // Bluemoon ADD
	brood_type = /mob/living/simple_animal/hostile/viscerator/vox_brood/stamina

/obj/item/projectile/vox_biocore/acid // Bluemoon ADD
	brood_type = /mob/living/simple_animal/hostile/viscerator/vox_brood/acid
	brood_count = 1

/obj/item/projectile/vox_biocore/kusaka // Bluemoon ADD
	brood_type = /mob/living/simple_animal/hostile/viscerator/vox_brood/kusaka
	brood_count = 4

/obj/item/projectile/vox_biocore/taran // Bluemoon ADD
	brood_type = /mob/living/simple_animal/hostile/viscerator/vox_brood/taran
	brood_count = 1

/obj/item/projectile/vox_biocore/tox // Bluemoon ADD
	brood_type = /mob/living/simple_animal/hostile/viscerator/vox_brood/tox

/mob/living/simple_animal/hostile/viscerator/vox_brood // Bluemoon ADD
	name = "Vox viscerator"
	desc = "Биомеханическое существо с кораблей-ковчегов воксов."
	icon = 'modular_bluemoon/icons/mob/vox_biocores.dmi'
	icon_state = "viscerator_vox_attack"
	icon_living = "viscerator_vox_attack"
	faction = list("Vox")
	gold_core_spawnable = NO_SPAWN
	limb_destroyer = FALSE
	melee_damage_lower = 10

/mob/living/simple_animal/hostile/viscerator/vox_brood/CanAttack(atom/the_target) // Bluemoon ADD
	return !isvox(the_target) && ..()

/mob/living/simple_animal/hostile/viscerator/vox_brood/stamina // Bluemoon ADD
	name = "stakikamka"
	icon_state = "stamina"
	icon_living = "stamina"
	melee_damage_type = STAMINA
	melee_damage_lower = 5
	melee_damage_upper = 15
	attack_verb_continuous = "wears out"
	attack_verb_simple = "wear out"

/mob/living/simple_animal/hostile/viscerator/vox_brood/acid // Bluemoon ADD
	name = "acikikid"
	icon_state = "acid"
	icon_living = "acid"
	maxHealth = 50
	health = 50
	melee_damage_type = BURN
	melee_damage_upper = 25

/mob/living/simple_animal/hostile/viscerator/vox_brood/kusaka // Bluemoon ADD
	name = "kusakika"
	icon_state = "kusaka"
	icon_living = "kusaka"
	melee_damage_lower = 5
	melee_damage_upper = 10
	armour_penetration = 30

/mob/living/simple_animal/hostile/viscerator/vox_brood/taran // Bluemoon ADD
	name = "tarakikan"
	icon_state = "taran"
	icon_living = "taran"
	maxHealth = 100
	health = 100
	speed = 2
	melee_damage_upper = 20
	armour_penetration = 20

/mob/living/simple_animal/hostile/viscerator/vox_brood/tox // Bluemoon ADD
	name = "toxikikic"
	icon_state = "tox"
	icon_living = "tox"
	melee_damage_type = TOX
	melee_damage_lower = 5
	melee_damage_upper = 10
	armour_penetration = 50
