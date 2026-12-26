//Large and powerful, but timid. It won't engage anything above 50 health, or anything without legcuffs.
//It can fire fleshy snares that legcuff anyone that it hits, making them look especially tasty to the arachnid.
/mob/living/simple_animal/hostile/jungle/mega_arachnid
	name = "mega arachnid"
	desc = "Несмотря на свою внушительную физическую форму, он предпочитает устраивать засаду на свою добычу и вступает в бой только с уже искалеченным противником."
	icon = 'icons/mob/jungle/arachnid.dmi'
	icon_state = "arachnid"
	icon_living = "arachnid"
	icon_dead = "arachnid_dead"
	mob_biotypes = MOB_ORGANIC|MOB_BUG
	melee_damage_lower = 30
	melee_damage_upper = 30
	maxHealth = 300
	health = 300
	speed = 1
	ranged = 1
	pixel_x = -16
	move_to_delay = 10
	aggro_vision_range = 9
	speak_emote = list("chitters")
	attack_sound = 'sound/weapons/bladeslice.ogg'
	ranged_cooldown_time = 60
	projectiletype = /obj/item/projectile/mega_arachnid
	projectilesound = 'sound/weapons/pierce.ogg'
	alpha = 50

	footstep_type = FOOTSTEP_MOB_CLAW

/mob/living/simple_animal/hostile/jungle/mega_arachnid/BiologicalLife(delta_time, times_fired)
	if(!(. = ..()))
		return
	if(target && ranged_cooldown > world.time && iscarbon(target))
		var/mob/living/carbon/C = target
		if(!C.legcuffed && C.health < 50)
			retreat_distance = 9
			minimum_distance = 9
			alpha = 125
			return
	retreat_distance = 0
	minimum_distance = 0
	alpha = 255

/mob/living/simple_animal/hostile/jungle/mega_arachnid/Aggro()
	..()
	alpha = 255

/mob/living/simple_animal/hostile/jungle/mega_arachnid/LoseAggro()
	..()
	alpha = 50

// ===== Адаптер-профиль =====
// BiologicalLife продолжает крутить легаси-переменные застенчивости
// (retreat/minimum_distance и альфу невидимости) - band_sync зеркалирует их в
// блэкборд каждым планом, и кайт контроллера дышит вместе с Life: пока снаряд
// на кулдауне и жертва не покалечена, арахнид держит дистанцию 9, иначе
// жмёт вплотную. Снаряд-силок и милишка - делегация OpenFire/AttackingTarget.

///Скирмишер с живым кайт-бандом и милишкой, когда сам решил сблизиться
/datum/ai_controller/hostile_adapter/ranged_skirmisher/mega_arachnid
	planning_subtrees = list(
		/datum/ai_planning_subtree/find_hostile_targets,
		/datum/ai_planning_subtree/hostile_fsm,
		/datum/ai_planning_subtree/mega_arachnid_band_sync,
		/datum/ai_planning_subtree/maintain_distance,
		/datum/ai_planning_subtree/ranged_skirmish,
		/datum/ai_planning_subtree/attack_obstacle_in_path,
		/datum/ai_planning_subtree/hostile_melee_when_cornered,
	)

///Зеркало легаси-банда: retreat выставлен - кайтимся, снят - жмём вплотную
/datum/ai_planning_subtree/mega_arachnid_band_sync

/datum/ai_planning_subtree/mega_arachnid_band_sync/SelectBehaviors(datum/ai_controller/controller, delta_time)
	. = ..()
	var/mob/living/simple_animal/hostile/jungle/mega_arachnid/spider = controller.pawn
	if(!istype(spider))
		return
	if(spider.retreat_distance)
		controller.blackboard[BB_AI_MIN_DISTANCE] = spider.retreat_distance
		controller.blackboard[BB_AI_MAX_DISTANCE] = max(spider.minimum_distance, spider.retreat_distance + 2)
	else
		//легаси-бой: преследование вплотную (walk_to с minimum_distance 0)
		controller.blackboard[BB_AI_MIN_DISTANCE] = 1
		controller.blackboard[BB_AI_MAX_DISTANCE] = max(spider.minimum_distance, 1)

/obj/item/projectile/mega_arachnid
	name = "flesh snare"
	nodamage = 1
	damage = 0
	icon_state = "tentacle_end"

/obj/item/projectile/mega_arachnid/on_hit(atom/target, blocked = FALSE)
	if(iscarbon(target) && blocked < 100)
		var/obj/item/restraints/legcuffs/beartrap/mega_arachnid/B = new /obj/item/restraints/legcuffs/beartrap/mega_arachnid(get_turf(target))
		B.Crossed(target)
	..()

/obj/item/restraints/legcuffs/beartrap/mega_arachnid
	name = "fleshy restraints"
	desc = "Используется мегапаукообразными для обездвиживания добычи."
	item_flags = DROPDEL
	flags_1 = NONE
	icon_state = "tentacle_end"
	icon = 'icons/obj/projectiles.dmi'
	ignore_weight = TRUE
