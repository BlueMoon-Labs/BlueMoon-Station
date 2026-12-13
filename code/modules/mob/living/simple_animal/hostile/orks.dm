/mob/living/simple_animal/hostile/ork
	name = "Ork"
	desc = "Здоровенный зеленокожий громила с зазубренным тесаком. На клёпаном наплечнике красуются жёлто-чёрные шашки."
	icon = 'icons/mob/orks.dmi'
	icon_state = "ork"
	icon_living = "ork"
	icon_dead = "ork_dead"
	health = 260
	maxHealth = 260
	melee_damage_lower = 25
	melee_damage_upper = 35
	gender = MALE
	attack_verb_continuous = "рубит"
	attack_verb_simple = "рубит"
	attack_sound = 'sound/weapons/bladeslice.ogg'
	death_sound = SFX_ORK_DEATH
	obj_damage = 0
	environment_smash = ENVIRONMENT_SMASH_NONE
	can_damage_objects = FALSE
	robust_searching = TRUE
	stat_attack = UNCONSCIOUS
	faction = list("orks")

/mob/living/simple_animal/hostile/ork/Initialize(mapload)
	. = ..()
	ai_controller?.pack_morale = FALSE
	AddComponent(/datum/component/lifesteal, 25)

/mob/living/simple_animal/hostile/ork/play_melee_hit_sound(mob/living/victim)
	. = ..()
	if(prob(80))
		playsound(src, SFX_ORK_HIT, 50, TRUE, 1)
