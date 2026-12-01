/mob/living/simple_animal/hostile/abductor
	name = "Abductor Agent"
	desc = "Серокожий пришелец в облегающем, почти органическом скафандре."
	icon = 'icons/mob/simple_abductor.dmi'
	icon_state = "abductor"
	icon_living = "abductor"
	icon_dead = "abductor_dead"
	mob_biotypes = MOB_ORGANIC|MOB_HUMANOID
	speak_chance = 0
	turns_per_move = 5
	speed = 1
	stat_attack = CONSCIOUS
	robust_searching = TRUE
	maxHealth = 100
	health = 100
	harm_intent_damage = 5
	melee_damage_lower = 10
	melee_damage_upper = 10
	vision_range = 12
	aggro_vision_range = 12
	attack_verb_continuous = "бьёт"
	attack_verb_simple = "ударил"
	attack_sound = 'sound/weapons/punch1.ogg'
	a_intent = INTENT_HARM
	loot = list(/obj/effect/mob_spawn/human/corpse/abductor)
	atmos_requirements = list("min_oxy" = 0, "max_oxy" = 0, "min_tox" = 0, "max_tox" = 0, "min_co2" = 0, "max_co2" = 0, "min_n2" = 0, "max_n2" = 0)
	minbodytemp = 0
	faction = list(ROLE_ABDUCTOR)
	check_friendly_fire = TRUE
	status_flags = CANPUSH
	del_on_death = TRUE
	footstep_type = FOOTSTEP_MOB_SHOE
	dextrous = TRUE
	var/r_hand

/mob/living/simple_animal/hostile/abductor/Initialize(mapload)
	. = ..()
	held_items = list(null, null)
	if(r_hand)
		put_in_r_hand(new r_hand(src))

/mob/living/simple_animal/hostile/abductor/melee
	name = "Abductor Agent"
	melee_damage_lower = 15
	melee_damage_upper = 15
	attack_verb_continuous = "избивает"
	attack_verb_simple = "избил"
	attack_sound = 'sound/weapons/Egloves.ogg'
	r_hand = /obj/item/melee/baton/abductor

/mob/living/simple_animal/hostile/abductor/ranged
	name = "Abductor Agent"
	ranged = TRUE
	retreat_distance = 3
	minimum_distance = 3
	r_hand = /obj/item/gun/energy/alien
	casingtype = /obj/item/ammo_casing/energy/declone
	projectilesound = 'sound/weapons/pulse3.ogg'
	ranged_cooldown_time = 5 SECONDS
