/datum/movespeed_modifier/status_effect/mesa_horde_slow
	multiplicative_slowdown = 1

/datum/status_effect/mesa_horde_slow
	id = "mesa_horde_slow"
	duration = 6
	status_type = STATUS_EFFECT_REFRESH
	alert_type = null

/datum/status_effect/mesa_horde_slow/on_apply()
	. = ..()
	if(.)
		owner.add_movespeed_modifier(/datum/movespeed_modifier/status_effect/mesa_horde_slow)

/datum/status_effect/mesa_horde_slow/on_remove()
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/status_effect/mesa_horde_slow)
	return ..()

/obj/effect/decal/cleanable/acid_ooze
	name = "acid ooze"
	desc = "Пузырящаяся лужа кислой грязи, которая горит при контакте."
	icon = 'icons/effects/effects.dmi'
	icon_state = "greenglow"
	color = "#32CD32"
	layer = ABOVE_NORMAL_TURF_LAYER
	anchored = TRUE
	density = FALSE
	var/damage_per_tick = 5
	var/duration = 100
	var/processing = FALSE
	var/alist/warn_times = alist()

/obj/effect/decal/cleanable/acid_ooze/Initialize(mapload)
	. = ..()

	start_processing()
	QDEL_IN(src, duration)

/obj/effect/decal/cleanable/acid_ooze/Entered(atom/movable/AM)
	. = ..()
	if(!AM)
		return
	if(can_burn(AM))
		start_processing()

/obj/effect/decal/cleanable/acid_ooze/proc/start_processing()
	if(!processing)
		processing = TRUE
		START_PROCESSING(SSobj, src)

/obj/effect/decal/cleanable/acid_ooze/process()
	// do_burn() жжёт только живых - если на турфе пусто, выключаем
	// обработку до следующего Entered(), иначе лужа крутила SSobj
	// весь duration впустую.
	if(!burn_stuff())
		processing = FALSE
		STOP_PROCESSING(SSobj, src)

/obj/effect/decal/cleanable/acid_ooze/proc/can_burn(atom/movable/target)
	if(!target)
		return FALSE
	if(isobj(target))
		var/obj/O = target
		if(O.resistance_flags & ACID_PROOF)
			return FALSE
	if(isliving(target))
		var/mob/living/L = target
		if(L.stat == DEAD)
			return FALSE
		if(istype(L, /mob/living/simple_animal/hostile/infected))
			return FALSE
	return TRUE

/obj/effect/decal/cleanable/acid_ooze/proc/burn_stuff()
	var/something_burning = FALSE
	for(var/atom/movable/AM in get_turf(src))
		// do_burn() работает только с живыми - предметы на лужe не должны
		// держать процессор живым, ничего не сжигая.
		if(!isliving(AM) || !can_burn(AM))
			continue
		do_burn(AM)
		something_burning = TRUE
	return something_burning

/obj/effect/decal/cleanable/acid_ooze/proc/do_burn(atom/movable/target)
	if(QDELETED(target))
		return
	if(isobj(target))
		return
	else if(isliving(target))
		var/mob/living/L = target

		L.adjustFireLoss(damage_per_tick)
		if(L.client)
			var/last_warn = warn_times[L] || 0
			if(world.time - last_warn > 30)
				warn_times[L] = world.time
				to_chat(L, span_warning("The acid ooze burns you!"))

/obj/item/projectile/neurotox/acid_spit
	name = "acid spit"
	icon_state = "declone"
	damage = 15
	damage_type = BURN
	nodamage = FALSE
	flag = "acid"
	impact_effect_type = /obj/effect/temp_visual/impact_effect/acid_spit
	hitsound = 'modular_bluemoon/sound/creatures/mesa/bullsquid/splat1.ogg'
	hitsound_wall = 'modular_bluemoon/sound/creatures/mesa/bullsquid/splat1.ogg'

/obj/effect/temp_visual/impact_effect/acid_spit
	icon_state = "greenglow"
	color = "#32CD32"
	icon = 'icons/effects/effects.dmi'
	layer = ABOVE_ALL_MOB_LAYER
	duration = 3

/obj/effect/temp_visual/impact_effect/acid_spit/Initialize(mapload)
	. = ..()
	var/turf/T = get_turf(src)
	if(!T)
		return
	for(var/x_offset = -1 to 1)
		for(var/y_offset = -1 to 1)
			var/turf/pool_turf = locate(T.x + x_offset, T.y + y_offset, T.z)
			if(pool_turf && !pool_turf.density)
				new /obj/effect/decal/cleanable/acid_ooze(pool_turf)

/obj/item/projectile/neurotox/acid_spit/on_hit(atom/target, blocked = FALSE)
	. = ..()
	if(!target)
		return
	if(isliving(target))
		var/mob/living/L = target
		if(!L)
			return
		L.adjustFireLoss(10)
		if(L.client)
			to_chat(L, span_warning("The acid burns your skin!"))

/obj/item/projectile/mesa_tank_rock
	name = "stone shard"
	icon = 'icons/obj/meteor.dmi'
	icon_state = "small1"
	damage = 20
	damage_type = BRUTE
	flag = BULLET
	hitsound = 'sound/effects/meteorimpact.ogg'
	hitsound_wall = 'sound/effects/meteorimpact.ogg'

/obj/item/projectile/mesa_tank_rock/on_hit(atom/target, blocked = FALSE, pierce_hit)
	. = ..()
	if(isliving(target))
		var/mob/living/victim = target
		var/atom/throw_target = get_edge_target_turf(victim, get_dir(firer, victim))
		victim.throw_at(throw_target, 3, 1, firer)
		victim.mesa_tank_stun(3 SECONDS, ignore_canstun = TRUE)

// Стан от ударов/камней танка: полный эффект оглушения (не стрелять, не
// двигаться), но оружие остаётся в руках. Без флага mesa_no_disarm потеря
// MOBILITY_HOLD в update_mobility выбивала бы все предметы через
// drop_all_held_items - см. BLUEMOON EDIT в code/modules/mob/living/living_mobility.dm.
/mob/living/var/mesa_no_disarm = FALSE

/mob/living/proc/mesa_tank_stun(amount, updating = TRUE, ignore_canstun = FALSE)
	// Флаг ДО Stun: apply_status_effect(updating=TRUE) внутри Stun синхронно
	// зовёт update_mobility - без флага предметы выбивались до его установки.
	mesa_no_disarm = TRUE
	Stun(amount, updating, ignore_canstun)
	if(!IsStun())
		mesa_no_disarm = FALSE
		return
	// Окно защиты чуть длиннее стана; повторные удары продлевают его
	// через TIMER_OVERRIDE. Если после снятия флага моб всё ещё выведен
	// из строя по другой причине - update_mobility выбьет предметы штатно.
	addtimer(CALLBACK(src, PROC_REF(mesa_tank_stun_end)), amount + 10, TIMER_UNIQUE | TIMER_STOPPABLE | TIMER_OVERRIDE)

/mob/living/proc/mesa_tank_stun_end()
	mesa_no_disarm = FALSE
	update_mobility()

/datum/ai_controller/hostile_adapter/mesa_tank
	ai_pack_role = AI_ROLE_TANK
	pursuit_leashed = FALSE
	planning_subtrees = list(
		/datum/ai_planning_subtree/find_hostile_targets,
		/datum/ai_planning_subtree/hostile_fsm/mesa_tank,
		/datum/ai_planning_subtree/attack_obstacle_in_path,
		/datum/ai_planning_subtree/mesa_tank_rock_attack,
		/datum/ai_planning_subtree/tactical_approach,
		/datum/ai_planning_subtree/hostile_melee,
	)
	idle_behavior = /datum/idle_behavior/idle_random_walk/hostile_ambience

/datum/ai_planning_subtree/hostile_fsm/mesa_tank/should_retreat(datum/ai_controller/controller)
	return FALSE

/datum/ai_planning_subtree/mesa_tank_rock_attack
	var/minimum_range = 3

/datum/ai_planning_subtree/mesa_tank_rock_attack/SelectBehaviors(datum/ai_controller/controller, delta_time)
	. = ..()
	var/mob/living/simple_animal/hostile/infected/tank/tank = controller.pawn
	if(!istype(tank))
		return
	if(tank.ranged_telegraph_timer_id)
		return SUBTREE_RETURN_FINISH_PLANNING
	// Не запускаем камень во время восстановления после melee-удара -
	// иначе танк бил и кидал без перерыва, стакая стан на цель.
	if(world.time < tank.attack_recovery_until)
		return
	var/atom/target = controller.blackboard[BB_AI_CURRENT_TARGET]
	if(QDELETED(target) || tank.ranged_cooldown > world.time)
		return
	var/distance = get_dist(tank, target)
	if(distance < minimum_range || distance > AI_RANGED_MAX_FIRE_RANGE || !can_see(tank, target, AI_RANGED_MAX_FIRE_RANGE))
		return

	if(tank.CheckRangedFireLane(target))
		return
	tank.target = target
	tank.telegraphed_open_fire(target)
	return SUBTREE_RETURN_FINISH_PLANNING

/mob/living/simple_animal/hostile/infected
	name = "infected"
	desc = "Ужасное существо, которое когда-то было человеком."
	icon = 'modular_bluemoon/icons/mob/mesa_mobs.dmi'
	icon_state = "scientist_zombie"
	icon_living = "scientist_zombie"
	icon_dead = "zombie_dead"
	mob_biotypes = list(MOB_ORGANIC, MOB_HUMANOID)
	faction = list(FACTION_XEN)
	turns_per_move = 0
	maxHealth = 40
	health = 40
	speed = 0
	melee_damage_lower = 10
	melee_damage_upper = 15
	attack_verb_continuous = "slashes"
	attack_verb_simple = "slash"
	attack_sound = 'sound/creatures/zombie_attack.ogg'
	speak = list('sound/creatures/zombie_idle1.ogg', 'sound/creatures/zombie_idle2.ogg', 'sound/creatures/zombie_idle3.ogg')
	atmos_requirements = list("min_oxy" = 0, "max_oxy" = 0, "min_tox" = 0, "max_tox" = 0, "min_co2" = 0, "max_co2" = 0, "min_n2" = 0, "max_n2" = 0)
	minbodytemp = 0
	maxbodytemp = 1500
	robust_searching = 1
	search_objects = 1
	wanted_objects = list(/obj/structure/urbanism_generator)
	environment_smash = ENVIRONMENT_SMASH_NONE
	gold_core_spawnable = NO_SPAWN
	density = TRUE
	mouse_opacity = MOUSE_OPACITY_OPAQUE
	vision_range = 25
	aggro_vision_range = 30
	var/is_runner = FALSE
	var/corpse_cleanup_time = 5 MINUTES

	pass_flags = PASSTABLE | PASSFENCE
	pass_flags_self = NONE
	sight = SEE_MOBS | SEE_TURFS
	move_on_shuttle = TRUE
	stop_automated_movement = 0

	wound_bonus = 0
	bare_wound_bonus = 0
	sharpness = SHARP_NONE

/mob/living/simple_animal/hostile/infected/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/swarming)

	// wanted_objects уже тайпкэш от hostile/Initialize - расширяем его до
	// подтипов и кэшируем по типу, чтобы не гонять typecacheof на каждого зомби.
	cache_wanted_objects_subtypes()

///Расширение wanted_objects до подтипов - то же, что делали Initialize
///сабтипов напрямую, но результат кэшируется по типу моба: typecacheof
///обходит всё дерево типов и на каждой волне съедал десятки мс на моба.
/mob/living/simple_animal/hostile/infected/proc/cache_wanted_objects_subtypes()
	var/static/list/wanted_objects_subtypes_cache = list()
	if(!wanted_objects_subtypes_cache[type])
		wanted_objects_subtypes_cache[type] = typecacheof(wanted_objects, TRUE)
	wanted_objects = wanted_objects_subtypes_cache[type]

///Второй проход расширения для сабтипов, которые уже получили кэш от
///infected/Initialize: повторяем старое поведение typecacheof(wanted_objects, TRUE),
///но один раз на тип, а не на каждого моба.
/mob/living/simple_animal/hostile/infected/proc/cache_wanted_objects_subtypes_deep()
	var/static/list/wanted_objects_subtypes_deep_cache = list()
	if(!wanted_objects_subtypes_deep_cache[type])
		wanted_objects_subtypes_deep_cache[type] = typecacheof(wanted_objects, TRUE)
	wanted_objects = wanted_objects_subtypes_deep_cache[type]

/mob/living/simple_animal/hostile/infected/Move(atom/newloc, dir, step_x, step_y)
	if(handle_fence_movement(newloc))
		return TRUE
	. = ..()

/mob/living/simple_animal/hostile/infected/CanAttack(atom/the_target)
	if(!the_target)
		return FALSE
	if(istype(the_target, /obj/structure/urbanism_generator/fuel))

		return FALSE
	if(istype(the_target, /obj/structure/urbanism_generator))
		var/obj/structure/urbanism_generator/G = the_target
		if(!G || (!G.activating && !G.active && !G.waiting_for_fuel))
			return FALSE
	return ..()

/mob/living/simple_animal/hostile/infected/AttackingTarget()
	var/is_horde_mob = (type == /mob/living/simple_animal/hostile/infected) || type == /mob/living/simple_animal/hostile/infected/modular || istype(src, /mob/living/simple_animal/hostile/infected/runner) || istype(src, /mob/living/simple_animal/hostile/infected/bruiser)
	if(!is_horde_mob)
		return ..()
	if(!isliving(target))
		return ..()
	if(QDELETED(src) || QDELETED(target))
		return
	var/atom/attack_target = target
	if(SEND_SIGNAL(src, COMSIG_HOSTILE_ATTACKINGTARGET, attack_target) & COMPONENT_HOSTILE_NO_ATTACK)
		return
	if(QDELETED(src) || QDELETED(attack_target))
		return

	var/mob/living/victim = attack_target
	face_atom(victim)
	if(!CheckActionCooldown(CLICK_CD_MELEE))
		return
	DelayNextAction()
	if(HAS_TRAIT(src, TRAIT_PACIFISM))
		return FALSE

	in_melee = TRUE
	if(attack_sound)
		playsound(victim, attack_sound, 50, TRUE, 1)
	do_attack_animation(victim)
	visible_message(
		"<span class='danger'>\The [src] [attack_verb_continuous] [victim]!</span>",
		"<span class='userdanger'>\The [src] [attack_verb_continuous] you!</span>",
		target = victim,
		target_message = "<span class='danger'>\The [src] [attack_verb_continuous] you!</span>",
	)
	log_combat(src, victim, "attacked")

	var/damage_amount = istype(src, /mob/living/simple_animal/hostile/infected/bruiser) ? 3 : 2
	victim.apply_damage(damage_amount, BRUTE, null, forced = TRUE)
	victim.apply_status_effect(/datum/status_effect/mesa_horde_slow)
	return TRUE

/mob/living/simple_animal/hostile/infected/death(gibbed)
	. = ..(gibbed)
	if(!ckey)
		toggle_ai(AI_OFF)

	QDEL_IN(src, corpse_cleanup_time)

/mob/living/simple_animal/hostile/infected/emote(act, m_type = 1, message = null, intentional = FALSE, message_override = null)
	if(act && lowertext(act) == "deathgasp" && !src.deathsound && !istype(src, /mob/living/simple_animal/hostile/infected/tank))
		return
	..(act, m_type, message, intentional, message_override)

/mob/living/simple_animal/hostile/infected/Destroy()
	if(GLOB.zombie_director)
		var/datum/ai_director/zombie_mission/D = GLOB.zombie_director
		if(D && (src in D.active_zombies))
			D.active_zombies -= src
	return ..()

/mob/living/simple_animal/hostile/infected/Aggro()
	. = ..()
	if(speak && speak.len && prob(30))
		playsound(src, pick(speak), 70, TRUE)

/mob/living/simple_animal/hostile/infected/proc/handle_fence_movement(atom/newloc)
	if(newloc)
		for(var/obj/structure/fence/nocut/F in newloc)
			if(F && F.Adjacent(src))
				forceMove(newloc)
				return TRUE
	return FALSE

/mob/living/simple_animal/hostile/infected/runner
	name = "runner infected"
	desc = "Быстро движущееся зараженное существо. Он движется с ужасающей скоростью."
	icon = 'modular_bluemoon/icons/mob/mesa_mobs.dmi'
	icon_state = "hecu_zombie"
	icon_living = "hecu_zombie"
	maxHealth = 51
	health = 51
	speed = 0
	melee_damage_lower = 8
	melee_damage_upper = 12
	sight = SEE_MOBS | SEE_TURFS
	robust_searching = 1
	is_runner = TRUE

/mob/living/simple_animal/hostile/infected/bruiser
	name = "bruiser infected"
	desc = "Заражённое существо тяжелого телосложения с толстой мышечной массой. Это может повлечь за собой большое наказание."
	icon = 'modular_bluemoon/icons/mob/gonome.dmi'
	icon_state = "former_gonome"
	icon_living = "former_gonome"
	icon_dead = "former_dead"
	maxHealth = 60
	health = 60
	speed = 2
	turns_per_move = 0
	melee_damage_lower = 15
	melee_damage_upper = 25
	sight = SEE_MOBS | SEE_TURFS
	robust_searching = 1
	environment_smash = ENVIRONMENT_SMASH_NONE
	harm_intent_damage = 20
	obj_damage = 40

	wound_bonus = 0
	bare_wound_bonus = 0
	sharpness = SHARP_NONE

/mob/living/simple_animal/hostile/infected/bruiser/Move(atom/newloc, dir, step_x, step_y)
	if(handle_fence_movement(newloc))
		return TRUE
	. = ..()

/mob/living/simple_animal/hostile/infected/bruiser/Aggro()
	. = ..()
	if(speak && speak.len && prob(40))
		playsound(src, pick(speak), 80, TRUE)

/mob/living/simple_animal/hostile/infected/bruiser/alt
	icon_state = "former_gonome_alt"
	icon_living = "former_gonome_alt"

/mob/living/simple_animal/hostile/infected/acid_spitter
	name = "acid spitter infected"
	desc = "Заражённое существо тяжелого телосложения с раздутыми кислотными железами. Он может плеваться едкой кислотой и взрывается, образуя токсичную лужу, когда его убивают."
	icon = 'modular_bluemoon/icons/mob/gonome.dmi'
	icon_state = "boomer"
	icon_living = "boomer"
	icon_dead = "former_dead"
	maxHealth = 70
	health = 70
	speed = 2
	turns_per_move = 0
	melee_damage_lower = 15
	melee_damage_upper = 25
	melee_damage_type = BURN
	sight = SEE_MOBS | SEE_TURFS
	robust_searching = 1
	environment_smash = ENVIRONMENT_SMASH_NONE
	harm_intent_damage = 20
	obj_damage = 40

	ranged = TRUE
	ranged_cooldown_time = 40
	retreat_distance = 4
	minimum_distance = 3
	projectiletype = /obj/item/projectile/neurotox/acid_spit
	projectilesound = 'sound/effects/blobattack.ogg'

	wound_bonus = 0
	bare_wound_bonus = 0
	sharpness = SHARP_NONE

/mob/living/simple_animal/hostile/infected/acid_spitter/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/swarming)
	cache_wanted_objects_subtypes_deep()

/mob/living/simple_animal/hostile/infected/acid_spitter/Move(atom/newloc, dir, step_x, step_y)
	if(handle_fence_movement(newloc))
		return TRUE
	. = ..()

/mob/living/simple_animal/hostile/infected/acid_spitter/Aggro()
	. = ..()
	if(speak && speak.len && prob(40))
		playsound(src, pick(speak), 80, TRUE)

/mob/living/simple_animal/hostile/infected/acid_spitter/death(gibbed)
	. = ..(gibbed)
	var/turf/death_turf = get_turf(src)
	if(!death_turf)
		return
	for(var/x_offset = -1 to 1)
		for(var/y_offset = -1 to 1)
			var/turf/pool_turf = locate(death_turf.x + x_offset, death_turf.y + y_offset, death_turf.z)
			if(pool_turf && !pool_turf.density)
				new /obj/effect/decal/cleanable/acid_ooze(pool_turf)
	playsound(death_turf, 'sound/effects/splat.ogg', 100, TRUE)
	if(!ckey)
		toggle_ai(AI_OFF)

/datum/ai_controller/hostile_adapter/blackmesa_charger
	ai_pack_role = AI_ROLE_TANK
	planning_subtrees = list(
		/datum/ai_planning_subtree/find_hostile_targets,
		/datum/ai_planning_subtree/hostile_fsm,
		/datum/ai_planning_subtree/hostile_charge,
		/datum/ai_planning_subtree/attack_obstacle_in_path,
		/datum/ai_planning_subtree/hostile_break_away,
	)
	idle_behavior = /datum/idle_behavior/idle_random_walk/hostile_ambience

/mob/living/simple_animal/hostile/infected/charger
	name = "charger infected"
	desc = "Мускулистое зараженное существо, созданное для скорости. Он заряжается с высокой скоростью, чтобы поразить цель."
	icon = 'modular_bluemoon/icons/mob/gonome.dmi'
	icon_state = "charger"
	icon_living = "charger"
	icon_dead = "former_dead"
	maxHealth = 100
	health = 100
	speed = 2
	turns_per_move = 0
	melee_damage_lower = 10
	melee_damage_upper = 15
	sight = SEE_MOBS | SEE_TURFS
	robust_searching = 1
	environment_smash = ENVIRONMENT_SMASH_NONE
	harm_intent_damage = 15
	obj_damage = 40
	wound_bonus = 0
	bare_wound_bonus = 0
	sharpness = SHARP_NONE

	charger = TRUE
	charge_distance = 25
	charge_frequency = 4 SECONDS
	knockdown_time = 2 SECONDS
	minimum_distance = 3
	retreat_distance = 5
	ai_profile_type = /datum/ai_controller/hostile_adapter/blackmesa_charger
	speak = list('modular_bluemoon/sound/creatures/mesa/charger/alert_01.ogg', 'modular_bluemoon/sound/creatures/mesa/charger/alert_02.ogg')
	deathsound = 'modular_bluemoon/sound/creatures/mesa/charger/die_02.ogg'
	var/next_pain_sound_time = 0
	var/charge_damage = 40
	var/charge_stamina_damage = 60
	var/charge_hit_target = FALSE
	var/charge_recovery_time = 4 SECONDS
	var/charge_recovering = FALSE

/mob/living/simple_animal/hostile/infected/charger/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/swarming)
	cache_wanted_objects_subtypes_deep()

	COOLDOWN_START(src, charge_cooldown, 0)

/mob/living/simple_animal/hostile/infected/charger/Move(atom/newloc, dir, step_x, step_y)
	if(handle_fence_movement(newloc))
		return TRUE
	if(charge_state)
		new /obj/effect/temp_visual/decoy/fading(loc, src)
		shake_camera(src, 1, 1)
	. = ..()

/mob/living/simple_animal/hostile/infected/charger/can_ai_controller_move()
	return !charge_state && !charge_windup_timer

/mob/living/simple_animal/hostile/infected/charger/Aggro()
	. = ..()
	if(speak && speak.len && prob(40))
		playsound(src, pick(speak), 80, TRUE)

/mob/living/simple_animal/hostile/infected/charger/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	if(!charge_state)
		return ..()

	if(isliving(hit_atom))
		var/mob/living/L = hit_atom
		if(!L)
			return

		charge_hit_target = TRUE
		L.visible_message("<span class='danger'>[src] slams into [L]!</span>", "<span class='userdanger'>[src] slams into you!</span>")
		playsound(get_turf(L), 'modular_bluemoon/sound/creatures/mesa/charger/attacksound.ogg', 100, TRUE)

		L.apply_damage(charge_damage, BRUTE)
		L.adjustStaminaLoss(charge_stamina_damage)
		if(L.client)
			to_chat(L, span_userdanger("You're slammed by the charger!"))

		shake_camera(L, 4, 3)
		shake_camera(src, 2, 3)

		var/throwtarget = get_edge_target_turf(src, get_dir(src, get_step_away(L, src)))
		L.throw_at(throwtarget, 5, 1, src)

	else if(hit_atom.density && !hit_atom.CanPass(src, get_turf(hit_atom)))
		visible_message("<span class='danger'>[src] crashes into [hit_atom]!</span>")
		playsound(get_turf(src), 'modular_bluemoon/sound/creatures/mesa/charger/attacksound.ogg', 100, TRUE)
		Stun(40)
	charge_end()

/mob/living/simple_animal/hostile/infected/charger/enter_charge(var/atom/target)
	if(!target || QDELETED(target) || charge_recovering || !target.has_gravity())
		return FALSE
	// Сначала родительская проверка: без mobility/grav/cooldown она вернёт FALSE
	// и не поставит таймер - телеграф и звук в этом случае показывать нельзя.
	if(!..())
		return FALSE

	visible_message("<span class='danger'><b>[src]</b> braces for a charge!</span>")
	playsound(src, pick(list('modular_bluemoon/sound/creatures/mesa/charger/charge_01.ogg', 'modular_bluemoon/sound/creatures/mesa/charger/charge_02.ogg')), 100, TRUE)
	var/obj/effect/temp_visual/decoy/telegraph = new /obj/effect/temp_visual/decoy(loc, src)
	if(telegraph)
		animate(telegraph, alpha = 0, color = "#FF0000", transform = matrix() * 2, time = 15)
	return TRUE

/mob/living/simple_animal/hostile/infected/charger/charge_end()
	if(!charge_state)
		return
	. = ..()
	charge_hit_target = FALSE
	addtimer(CALLBACK(src, PROC_REF(start_retreat)), 1 SECONDS)

/mob/living/simple_animal/hostile/infected/charger/proc/start_retreat()
	if(!src || QDELETED(src))
		return
	charge_recovering = TRUE
	addtimer(CALLBACK(src, PROC_REF(stop_retreat)), charge_recovery_time)

/mob/living/simple_animal/hostile/infected/charger/proc/stop_retreat()
	if(!src || QDELETED(src))
		return
	charge_recovering = FALSE

/mob/living/simple_animal/hostile/infected/charger/AttackingTarget(atom/target)
	. = ..()

	return

/mob/living/simple_animal/hostile/infected/charger/apply_damage(damage = 0, damagetype = BRUTE, def_zone = null, blocked = FALSE, forced = FALSE, spread_damage = FALSE, wound_bonus = 0, bare_wound_bonus = 0, sharpness = SHARP_NONE)
	. = ..(damage, damagetype, def_zone, blocked, forced, spread_damage, wound_bonus, bare_wound_bonus, sharpness)
	if(!. || stat == DEAD)
		return .
	if(world.time >= next_pain_sound_time && prob(20))
		next_pain_sound_time = world.time + 3 SECONDS
		playsound(src, 'modular_bluemoon/sound/creatures/mesa/charger/pain_03.ogg', 70, TRUE)
	return .

/mob/living/simple_animal/hostile/infected/charger/death(gibbed)
	. = ..(gibbed)
	charge_state = FALSE
	if(!ckey)
		toggle_ai(AI_OFF)

/datum/ai_planning_subtree/ranged_skirmish/blackmesa_hunter
	max_range = 12

/datum/ai_controller/hostile_adapter/blackmesa_hunter
	ai_pack_role = AI_ROLE_HUNTER
	planning_subtrees = list(
		/datum/ai_planning_subtree/find_hostile_targets,
		/datum/ai_planning_subtree/hostile_fsm,
		/datum/ai_planning_subtree/maintain_distance,
		/datum/ai_planning_subtree/ranged_skirmish/blackmesa_hunter,
		/datum/ai_planning_subtree/attack_obstacle_in_path,
		/datum/ai_planning_subtree/hostile_break_away,
	)
	idle_behavior = /datum/idle_behavior/idle_random_walk/hostile_ambience

/mob/living/simple_animal/hostile/infected/hunter
	name = "hunter infected"
	desc = "Ужасающее существо, которое бесшумно движется во тьме, охотясь на изолированную добычу смертельными прыжками."
	icon = 'modular_bluemoon/icons/mob/gonome.dmi'
	icon_state = "gonome_fast"
	icon_living = "gonome_fast"
	icon_dead = "former_dead"
	mob_biotypes = list(MOB_ORGANIC, MOB_HUMANOID)
	faction = list(FACTION_XEN)
	maxHealth = 70
	health = 70
	speed = -1
	turns_per_move = 0
	melee_damage_lower = 25
	melee_damage_upper = 35
	attack_verb_continuous = "mauls"
	attack_verb_simple = "maul"
	attack_sound = 'modular_bluemoon/sound/creatures/mesa/hunter/punch2.ogg'
	speak = list('modular_bluemoon/sound/creatures/mesa/hunter/hunter1.ogg', 'modular_bluemoon/sound/creatures/mesa/hunter/hunter2.ogg')
	deathsound = 'modular_bluemoon/sound/creatures/mesa/hunter/death.ogg'
	atmos_requirements = list("min_oxy" = 0, "max_oxy" = 0, "min_tox" = 0, "max_tox" = 0, "min_co2" = 0, "max_co2" = 0, "min_n2" = 0, "max_n2" = 0)
	minbodytemp = 0
	maxbodytemp = 1500
	robust_searching = 1
	search_objects = 1
	wanted_objects = list(/obj/structure/urbanism_generator)
	environment_smash = ENVIRONMENT_SMASH_NONE
	gold_core_spawnable = NO_SPAWN
	density = TRUE
	mouse_opacity = MOUSE_OPACITY_OPAQUE
	vision_range = 40
	aggro_vision_range = 40
	pass_flags = PASSTABLE | PASSFENCE
	pass_flags_self = NONE
	sight = SEE_MOBS | SEE_TURFS
	move_on_shuttle = TRUE
	stop_automated_movement = 0
	wound_bonus = 0
	bare_wound_bonus = 0
	sharpness = SHARP_NONE

	var/is_stealthed = FALSE
	var/stealth_alpha = 60
	var/leap_damage = 35
	var/miss_stun_duration = 1.5 SECONDS
	var/last_light_check = 0
	var/light_check_interval = 20

	ranged = TRUE
	ai_profile_type = /datum/ai_controller/hostile_adapter/blackmesa_hunter
	ranged_message = "leaps"
	ranged_cooldown_time = 25
	var/jumpdistance = 12
	var/jumpspeed = 2
	var/is_leaping = FALSE
	var/leap_cooldown = 0
	var/next_vocalization = 0

	dodge_prob = 60

	retreat_distance = 5
	minimum_distance = 3

/mob/living/simple_animal/hostile/infected/hunter/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/swarming)
	cache_wanted_objects_subtypes_deep()

	is_stealthed = TRUE
	animate(src, alpha = stealth_alpha, time = 0)

/mob/living/simple_animal/hostile/infected/hunter/Move(atom/newloc, dir, step_x, step_y)
	if(handle_fence_movement(newloc))
		return TRUE

	if(!target && !is_leaping && prob(15))

		var/random_offset = pick(NORTH, SOUTH, EAST, WEST, NORTHEAST, NORTHWEST, SOUTHEAST, SOUTHWEST)
		if(random_offset && random_offset != dir)
			var/turf/random_turf = get_step(src, random_offset)
			if(random_turf && !random_turf.density)
				. = ..(random_turf, random_offset, step_x, step_y)
				return

	. = ..()

/mob/living/simple_animal/hostile/infected/hunter/can_ai_controller_move()
	return !is_leaping

/mob/living/simple_animal/hostile/infected/hunter/Life()
	. = ..()
	if(speak && speak.len && prob(5) && world.time >= next_vocalization)
		playsound(get_turf(src), pick(speak), 70, FALSE)
		next_vocalization = world.time + 3 SECONDS
	handle_stealth()

/mob/living/simple_animal/hostile/infected/hunter/proc/exit_stealth()
	if(!is_stealthed)
		return
	is_stealthed = FALSE
	animate(src, alpha = 255, time = 3)

/mob/living/simple_animal/hostile/infected/hunter/proc/handle_stealth()

	if(!is_stealthed)
		return
	if(world.time < last_light_check + light_check_interval)
		return
	last_light_check = world.time

	for(var/obj/machinery/light/L in view(8, src))
		if(L && L.on)
			exit_stealth()
			return
	for(var/mob/living/carbon/C in view(6, src))
		if(C && C.luminosity > 3)
			exit_stealth()
			return

/mob/living/simple_animal/hostile/infected/hunter/CanAttack(atom/the_target)
	if(!the_target)
		return FALSE

	if(isliving(the_target))
		var/mob/living/L = the_target
		if(L)

			var/ally_count = 0
			for(var/mob/living/M in view(7, L))
				if(M != L && M != src && faction_check_mob(L, M))
					ally_count++

			if(ally_count >= 3 && prob(70))
				return FALSE

	return ..()

/mob/living/simple_animal/hostile/infected/hunter/AttackingTarget()
	var/atom/attack_target = target
	. = ..()
	if(!attack_target || QDELETED(attack_target))
		return
	if(isliving(attack_target))
		var/mob/living/L = attack_target
		if(L && L.client && L.stat != DEAD)

			shake_camera(L, 2, 2)

/mob/living/simple_animal/hostile/infected/hunter/OpenFire(atom/A)
	if(!A || QDELETED(A) || world.time < leap_cooldown || is_leaping)
		return
	if(check_friendly_fire)
		for(var/turf/T in getline(src,A))
			for(var/mob/living/L in T)
				if(L == src || L == A)
					continue
				if(faction_check_mob(L) && !attack_same)
					return

	var/distance = get_dist(src, A)
	if(distance < 3 || distance > jumpdistance || !A.has_gravity())
		return

	exit_stealth()
	visible_message("<span class='danger'><b>[src]</b> [ranged_message] at [A]!</span>")
	playsound(get_turf(src), 'modular_bluemoon/sound/creatures/mesa/hunter/hscream.ogg', 90, FALSE)
	shake_camera(src, 2, 2)
	is_leaping = TRUE
	leap_cooldown = world.time + 5 SECONDS
	// Бросок может быть отменён компонентом на COMSIG_MOVABLE_PRE_THROW
	// (например magnetic_catch) - тогда throw_impact/Bump не придут и без
	// сброса флага хищник навсегда потеряет подвижность.
	if(!throw_at(A, jumpdistance, jumpspeed, spin = FALSE, diagonals_first = TRUE))
		is_leaping = FALSE
	ranged_cooldown = world.time + ranged_cooldown_time

/mob/living/simple_animal/hostile/infected/hunter/Bump(atom/A)
	if(!A)
		return
	if(is_leaping)
		return handle_leap_impact(A)
	return ..()

/mob/living/simple_animal/hostile/infected/hunter/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	if(!is_leaping)
		return ..()
	return handle_leap_impact(hit_atom)

/mob/living/simple_animal/hostile/infected/hunter/proc/handle_leap_impact(atom/hit_atom)
	if(!hit_atom)
		is_leaping = FALSE
		return
	is_leaping = FALSE
	if(isliving(hit_atom))
		var/mob/living/L = hit_atom
		if(!L || L.stat == DEAD)
			return
		L.apply_damage(leap_damage, BRUTE)
		L.Paralyze(20)
		shake_camera(L, 4, 3)
		shake_camera(src, 2, 3)
	else if(hit_atom.density && !hit_atom.CanPass(src, get_turf(hit_atom)))
		visible_message("<span class='danger'>[src] crashes into [hit_atom]!</span>")
		playsound(get_turf(src), 'modular_bluemoon/sound/creatures/mesa/hunter/punch2.ogg', 70, FALSE)
		Stun(miss_stun_duration)

/mob/living/simple_animal/hostile/infected/hunter/death(gibbed)
	. = ..(gibbed)
	is_leaping = FALSE
	is_stealthed = FALSE
	animate(src, alpha = 255, time = 5)
	if(!ckey)
		toggle_ai(AI_OFF)

/mob/living/simple_animal/hostile/infected/hunter/Destroy()
	. = ..()

/obj/effect/landmark/zombie_spawn
	name = "zombie spawn"
	icon_state = "x"
	invisibility = INVISIBILITY_ABSTRACT
	anchored = TRUE
	layer = MID_LANDMARK_LAYER

	var/spawn_chance = 30
	var/spawn_mob_types = list(
		/mob/living/simple_animal/hostile/infected = 70,
		/mob/living/simple_animal/hostile/infected/bruiser = 30
	)
	var/spawn_mob_types_diff4 = list(
		/mob/living/simple_animal/hostile/infected = 40,
		/mob/living/simple_animal/hostile/infected/bruiser = 25,
		/mob/living/simple_animal/hostile/infected/acid_spitter = 20,
		/mob/living/simple_animal/hostile/infected/charger = 15
	)
	var/spawn_mob_types_diff5 = list(
		/mob/living/simple_animal/hostile/infected = 55,
		/mob/living/simple_animal/hostile/infected/bruiser = 20,
		/mob/living/simple_animal/hostile/infected/bruiser/alt = 10,
		/mob/living/simple_animal/hostile/infected/acid_spitter = 5,
		/mob/living/simple_animal/hostile/infected/charger = 7,
		/mob/living/simple_animal/hostile/infected/hunter = 3
	)

/obj/effect/landmark/zombie_spawn/Initialize(mapload)
	. = ..()
	if(mapload && prob(spawn_chance))
		spawn_zombie()
	return INITIALIZE_HINT_QDEL

/obj/effect/landmark/zombie_spawn/proc/spawn_zombie()
	var/turf/spawn_turf = get_turf(src)
	if(!spawn_turf)
		return

	if(spawn_turf.density)
		return

	for(var/atom/movable/A in spawn_turf)
		if(A.density)
			return

	var/datum/ai_director/zombie_mission/director = GLOB.zombie_director
	if(director && director.count_active_zombies() >= director.max_active_zombies)
		return

	var/list/current_spawn_types = spawn_mob_types
	if(director)
		if(director.difficulty_level >= 5)
			current_spawn_types = spawn_mob_types_diff5
		else if(director.difficulty_level >= 4)
			current_spawn_types = spawn_mob_types_diff4

	var/mob_type = pickweight(current_spawn_types)
	if(!mob_type)
		return

	var/mob/living/simple_animal/hostile/infected/Z = new mob_type(spawn_turf)
	if(Z)
		if(director)
			if(director.zombie_hp_multiplier > 1.0)
				Z.maxHealth = round(Z.maxHealth * director.zombie_hp_multiplier)
				Z.health = Z.maxHealth

			director.active_zombies += Z

/mob/living/simple_animal/hostile/infected/tank
	name = "tank infected"
	desc = "Огромное зараженное существо, чьи сильные удары отправляют своих жертв в полет."
	icon = 'modular_bluemoon/icons/mob/tank.dmi'
	icon_state = "tank"
	icon_living = "tank"
	icon_dead = "tankdead"
	maxHealth = 1000
	health = 1000
	speed = 1
	retreat_distance = null
	ai_profile_type = /datum/ai_controller/hostile_adapter/mesa_tank
	melee_damage_lower = 40
	melee_damage_upper = 40
	attack_verb_continuous = "smashes"
	attack_verb_simple = "smash"
	attack_sound = 'modular_bluemoon/sound/creatures/mesa/tank/tankhit.ogg'
	deathsound = 'modular_bluemoon/sound/creatures/mesa/tank/tankdead.ogg'
	speak = null
	footstep_type = FOOTSTEP_MOB_HEAVY
	var/list/tank_idle_sounds = list(
		'modular_bluemoon/sound/creatures/mesa/tank/tankidle.ogg',
		'modular_bluemoon/sound/creatures/mesa/tank/tankidle1.ogg',
	)
	var/list/tank_aggro_sounds = list(
		'modular_bluemoon/sound/creatures/mesa/tank/tankaggro.ogg',
		'modular_bluemoon/sound/creatures/mesa/tank/tankaggro2.ogg',
		'modular_bluemoon/sound/creatures/mesa/tank/tankaggro3.ogg',
		'modular_bluemoon/sound/creatures/mesa/tank/tankaggro4.ogg',
	)
	var/next_idle_sound = 0
	var/next_step_shake = 0
	var/attack_recovery_until = 0
	var/tank_theme_channel
	var/tank_idle_channel
	var/list/tank_theme_listeners = list()
	// Все живые танки: тему у слушателя ведёт ближайший агрившийся танк,
	// иначе два танка в радиусе наслаивали одинаковый трек на разные каналы.
	var/static/list/tank_mobs = list()
	// theme_until - grace-окно после потери цели (world.time, децисекунды).
	// Без него тема гасла на первом же тике после того, как игрок вышел из
	// зрения танка, и рестартовала с нуля при каждом ре-агро.
	var/tank_theme_until = 0
	var/tank_theme_grace = 100
	var/tank_theme_range = 20
	// update_theme_listeners() сканирует player_list и tank_mobs - на
	// BiologicalLife (2с) это лишняя работа; grace-окно 10с позволяет
	// обновлять реже. Aggro() по-прежнему зовёт её мгновенно.
	var/next_theme_update = 0
	// listener -> tank, владеющий темой игрока прямо сейчас. Без этого два
	// агрировавшихся танка играли один трек на двух каналах одновременно.
	var/static/theme_listener_owners = alist()
	ranged_message = "hurls a stone shard"
	ranged_cooldown_time = 5 SECONDS
	ranged_telegraph_duration = 2 SECONDS
	projectiletype = /obj/item/projectile/mesa_tank_rock
	projectilesound = 'sound/effects/meteorimpact.ogg'

/mob/living/simple_animal/hostile/infected/tank/Initialize(mapload)
	. = ..()
	tank_mobs += src
	tank_theme_channel = SSsounds.reserve_sound_channel(src)
	tank_idle_channel = SSsounds.reserve_sound_channel(src)

/mob/living/simple_animal/hostile/infected/tank/BiologicalLife(seconds, times_fired)
	if(!(. = ..()))
		return

	if(world.time >= next_theme_update)
		next_theme_update = world.time + 40
		update_theme_listeners()
	if(target || stat == DEAD || world.time < next_idle_sound)
		return
	playsound(src, sound(pick(tank_idle_sounds), channel = tank_idle_channel), 65, TRUE, channel = tank_idle_channel)
	next_idle_sound = world.time + rand(80, 160)

/mob/living/simple_animal/hostile/infected/tank/Move(atom/newloc, dir, step_x, step_y)
	if(world.time < attack_recovery_until)
		return FALSE
	. = ..()
	if(. && world.time >= next_step_shake)
		next_step_shake = world.time + 10
		for(var/mob/living/nearby_mob in viewers(6, src))
			if(nearby_mob.client && istype(get_area(nearby_mob), /area/awaymission/ihategordon))
				shake_camera(nearby_mob, 1, 1)

/mob/living/simple_animal/hostile/infected/tank/can_ai_controller_move()
	return !ranged_telegraph_timer_id

/mob/living/simple_animal/hostile/infected/tank/AttackingTarget()
	if(world.time < attack_recovery_until)
		return FALSE
	if(!isliving(target))
		return ..()
	if(QDELETED(src) || QDELETED(target))
		return
	var/mob/living/victim = target
	if(SEND_SIGNAL(src, COMSIG_HOSTILE_ATTACKINGTARGET, victim) & COMPONENT_HOSTILE_NO_ATTACK)
		return
	if(QDELETED(src) || QDELETED(victim))
		return

	face_atom(victim)
	if(!CheckActionCooldown(CLICK_CD_MELEE))
		return
	DelayNextAction()
	if(HAS_TRAIT(src, TRAIT_PACIFISM))
		return FALSE

	in_melee = TRUE
	playsound(src, pick(tank_aggro_sounds), 80, TRUE)
	playsound(victim, attack_sound, 50, TRUE, 1)
	do_attack_animation(victim)
	visible_message(
		"<span class='danger'>\The [src] [attack_verb_continuous] [victim]!</span>",
		"<span class='userdanger'>\The [src] [attack_verb_continuous] you!</span>",
		target = victim,
		target_message = "<span class='danger'>\The [src] [attack_verb_continuous] you!</span>",
	)
	log_combat(src, victim, "attacked")
	victim.apply_damage(40, BRUTE, null, forced = TRUE)
	victim.mesa_tank_stun(2 SECONDS)
	var/throwtarget = get_edge_target_turf(src, get_dir(src, get_step_away(victim, src)))
	victim.throw_at(throwtarget, 3, 1, src)
	// 3с паузы после удара: стан длится 2с, при равных значениях цель
	// оставалась в стане почти без перерыва, пока танк стоял рядом.
	attack_recovery_until = world.time + (3 SECONDS)
	return TRUE

/mob/living/simple_animal/hostile/infected/tank/telegraphed_open_fire(atom/fire_target)
	if(QDELETED(fire_target) || stat == DEAD || ranged_telegraph_timer_id)
		return FALSE
	ranged_cooldown = world.time + ranged_cooldown_time + ranged_telegraph_duration
	// Блокируем melee на время телеграфа: finish_telegraphed_open_fire
	// продлит attack_recovery_until ещё на 3с после броска. Без этого
	// танк бил игрока вплотную, пока "целился" камнем.
	attack_recovery_until = world.time + ranged_telegraph_duration
	if(isliving(fire_target))
		var/mob/living/victim = fire_target
		if(victim.client)
			to_chat(victim, span_userdanger("В вас целится [src] камнем!"))
	ranged_telegraph_timer_id = addtimer(CALLBACK(src, PROC_REF(finish_telegraphed_open_fire), fire_target), ranged_telegraph_duration, TIMER_STOPPABLE)
	playsound(src, pick(tank_aggro_sounds), 80, TRUE)
	return TRUE

/mob/living/simple_animal/hostile/infected/tank/finish_telegraphed_open_fire(atom/fire_target)
	. = ..()
	// После броска камня танк "перезаряжается" 3 секунды: без этого он
	// мгновенно переходил в melee и бил на 40 BRUTE без окна на отход.
	// Тот же attack_recovery_until, что и после удара, только длиннее.
	if(.)
		attack_recovery_until = world.time + (3 SECONDS)
	return .

/mob/living/simple_animal/hostile/infected/tank/Aggro()
	. = ..()
	playsound(src, pick(tank_aggro_sounds), 80, TRUE)
	update_theme_listeners()

// Танк считается "в теме", пока цель жива или ещё не вышло grace-окно -
// короткие провалы цели ИИ не должны обрывать музыку.
/mob/living/simple_animal/hostile/infected/tank/proc/theme_is_active()
	return isliving(target) || world.time < tank_theme_until

/mob/living/simple_animal/hostile/infected/tank/proc/update_theme_listeners()
	if(stat == DEAD || QDELETED(src))
		return

	// Пока цель жива - продлеваем окно; потеряли - тема дотикает grace-период.
	if(isliving(target))
		tank_theme_until = world.time + tank_theme_grace

	// Выход из зоны ihategordon не шлёт сигнала - перепроверяем записанных
	// слушателей даже без цели, иначе тема играла бы у покинувших область
	// до смерти/удаления танка.
	for(var/mob/listener in tank_theme_listeners.Copy())
		var/listener_valid = listener && !QDELETED(listener) && listener.stat != DEAD && listener.client && listener.client.prefs && (listener.client.prefs.toggles & SOUND_AMBIENCE) && istype(get_area(listener), /area/awaymission/ihategordon)
		// Тему слушателя ведёт ближайший агрившийся танк: если нас обошёл
		// более близкий танк (или мы потеряли цель) - отдаём ему канал.
		if(listener_valid && closest_theme_tank_for(listener) != src) {
			stop_theme_listener_sound(listener)
			unregister_theme_listener(listener)
			continue
		}
		if(!listener_valid) {
			stop_theme_listener_sound(listener)
			unregister_theme_listener(listener)
		}

	if(!theme_is_active())
		return

	for(var/mob/living/player in GLOB.player_list)
		if(!player || QDELETED(player) || !player.client)
			continue
		if(player in tank_theme_listeners)
			continue
		if(!(player.client.prefs && (player.client.prefs.toggles & SOUND_AMBIENCE)))
			continue
		if(!istype(get_area(player), /area/awaymission/ihategordon))
			continue
		// Тему слушателя ведёт ближайший к нему агрировавшийся танк -
		// дальние танки не должны накладывать свой трек поверх.
		if(closest_theme_tank_for(player) != src)
			continue
		// Перехват у прежнего владельца: глушим его канал и снимаем
		// регистрацию, иначе два танка играли трек на двух каналах разом.
		var/mob/living/simple_animal/hostile/infected/tank/old_owner = theme_listener_owners[player]
		if(old_owner && old_owner != src && !QDELETED(old_owner)) {
			old_owner.stop_theme_listener_sound(player)
			old_owner.unregister_theme_listener(player)
		}
		SEND_SOUND(player, sound('modular_bluemoon/sound/creatures/mesa/tank/tanktheme.ogg', repeat = TRUE, volume = 50, channel = tank_theme_channel))
		register_theme_listener(player)
		theme_listener_owners[player] = src

// Ближайший к слушателю агрировавшийся живой танк - владелец его темы.
/mob/living/simple_animal/hostile/infected/tank/proc/closest_theme_tank_for(mob/listener)
	var/best = null
	var/best_dist = 0
	var/turf/listener_turf = get_turf(listener)
	if(!listener_turf)
		return null
	for(var/mob/living/simple_animal/hostile/infected/tank/T in tank_mobs)
		if(!T || QDELETED(T) || T.stat == DEAD || !T.theme_is_active())
			continue
		var/turf/tank_turf = get_turf(T)
		if(!tank_turf || tank_turf.z != listener_turf.z)
			continue
		var/dist = get_dist(tank_turf, listener_turf)
		// Без лимита дальности тема играла всей области миссии, пока
		// где-то на карте дрался хоть один танк.
		if(dist > T.tank_theme_range)
			continue
		if(!best || dist < best_dist) {
			best = T
			best_dist = dist
		}
	return best

/mob/living/simple_animal/hostile/infected/tank/proc/register_theme_listener(mob/listener)
	if(!listener || !istype(listener))
		return

	unregister_theme_listener(listener)
	tank_theme_listeners += listener
	RegisterSignal(listener, COMSIG_LIVING_DEATH, PROC_REF(on_theme_listener_death), override = TRUE)
	RegisterSignal(listener, COMSIG_MOB_GHOSTIZE, PROC_REF(on_theme_listener_ghostize), override = TRUE)
	RegisterSignal(listener, COMSIG_PARENT_QDELETING, PROC_REF(on_theme_listener_qdeleting), override = TRUE)
	if(listener.mind)
		RegisterSignal(listener.mind, COMSIG_MIND_TRANSFER, PROC_REF(on_theme_listener_mind_transfer), override = TRUE)

/mob/living/simple_animal/hostile/infected/tank/proc/unregister_theme_listener(mob/listener, datum/mind/mind)
	if(!listener)
		return
	var/datum/mind/listener_mind = mind
	if(!listener_mind && !QDELETED(listener))
		listener_mind = listener.mind
	UnregisterSignal(listener, list(COMSIG_LIVING_DEATH, COMSIG_MOB_GHOSTIZE, COMSIG_PARENT_QDELETING))
	if(listener_mind && !QDELETED(listener_mind))
		UnregisterSignal(listener_mind, COMSIG_MIND_TRANSFER)
	tank_theme_listeners -= listener
	if(theme_listener_owners[listener] == src)
		theme_listener_owners -= listener

/mob/living/simple_animal/hostile/infected/tank/proc/stop_theme_listener_sound(mob/listener)
	if(!listener || QDELETED(listener) || !tank_theme_channel)
		return
	listener.stop_sound_channel(tank_theme_channel)

/mob/living/simple_animal/hostile/infected/tank/proc/on_theme_listener_death(mob/living/source, gibbed)
	SIGNAL_HANDLER
	stop_theme_listener_sound(source)
	unregister_theme_listener(source)

/mob/living/simple_animal/hostile/infected/tank/proc/on_theme_listener_ghostize(mob/source, can_reenter_corpse = FALSE, special = FALSE, penalize = FALSE, voluntary = FALSE)
	SIGNAL_HANDLER
	stop_theme_listener_sound(source)
	unregister_theme_listener(source)

/mob/living/simple_animal/hostile/infected/tank/proc/on_theme_listener_qdeleting(mob/source)
	SIGNAL_HANDLER
	// Без стопа repeat-трек оставался крутиться на клиенте навсегда.
	stop_theme_listener_sound(source)
	unregister_theme_listener(source, source.mind)

/mob/living/simple_animal/hostile/infected/tank/proc/on_theme_listener_mind_transfer(datum/mind/source, mob/new_character, mob/old_character)
	SIGNAL_HANDLER
	if(!old_character || !(old_character in tank_theme_listeners))
		UnregisterSignal(source, COMSIG_MIND_TRANSFER)
		return
	stop_theme_listener_sound(new_character)
	stop_theme_listener_sound(old_character)
	unregister_theme_listener(old_character, source)

/mob/living/simple_animal/hostile/infected/tank/proc/stop_tank_sounds()
	for(var/mob/listener in tank_theme_listeners.Copy())
		stop_theme_listener_sound(listener)
		unregister_theme_listener(listener)
	for(var/mob/listener in GLOB.player_list)
		if(QDELETED(listener))
			continue
		listener.stop_sound_channel(tank_theme_channel)
		listener.stop_sound_channel(tank_idle_channel)
	tank_theme_listeners.Cut()

/mob/living/simple_animal/hostile/infected/tank/death(gibbed)
	stop_tank_sounds()
	return ..(gibbed)

/mob/living/simple_animal/hostile/infected/tank/Destroy()
	tank_mobs -= src
	stop_tank_sounds()
	SSsounds.free_datum_channels(src)
	return ..()
