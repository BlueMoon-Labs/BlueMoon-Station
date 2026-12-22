/mob/living/simple_animal/hostile/megafauna/rogueprocess
	name = "Rogue Process"
	desc = "Когда-то это был экспериментальный механизм с продвинутым горнодобывающим ИИ, а теперь он жаждет крови."
	health = 2500
	maxHealth = 2500
	movement_type = GROUND
	attack_verb_continuous = "drills"
	attack_verb_simple = "drill"
	attack_sound = 'sound/weapons/drill.ogg'
	icon = 'modular_sand/icons/mob/lavaland/rogue.dmi'
	icon_state = "rogue"
	icon_living = "rogue"
	icon_dead = "rogue-broken"
	friendly_verb_continuous = "pokes"
	friendly_verb_simple = "poke"
	speak_emote = list("screeches")
	mob_biotypes = MOB_ROBOTIC
	melee_damage_lower = 40
	melee_damage_upper = 40
	speed = 1
	move_to_delay = 10
	ranged_cooldown_time = 80
	ranged = 1
	del_on_death = 0
	crusher_loot = list(/obj/structure/closet/crate/necropolis/rogue/crusher)
	loot = list(/obj/structure/closet/crate/necropolis/rogue)
	deathmessage = "sparkles and emits corrupted screams in agony, falling defeated on the ground."
	death_sound = 'sound/mecha/critdestr.ogg'
	anger_modifier = 0
	footstep_type = FOOTSTEP_MOB_HEAVY
	mob_biotypes = MOB_ROBOTIC
	var/special = FALSE
	wander = FALSE
	faction = list("mining", "boss")
	blood_volume = 0
	var/min_sparks = 1
	var/max_sparks = 4

/obj/item/gps/internal/rogueprocess
	icon_state = null
	gpstag = "Corrupted Signal"
	desc = "Он полон программ-вымогателей."
	invisibility = 100

/obj/item/projectile/plasma/rogue
	dismemberment = 0
	damage = 35
	pixels_per_second = TILES_TO_PIXELS(10)
	range = 21
	color = "#FF0000"

/mob/living/simple_animal/hostile/megafauna/rogueprocess/Initialize(mapload)
	. = ..()
	internal = new /obj/item/gps/internal/rogueprocess(src)

/mob/living/simple_animal/hostile/megafauna/rogueprocess/adjustHealth(amount, updating_health, forced)
	. = ..()
	if(.)
		anger_modifier = round(clamp(((maxHealth - health) / 42),0,60))
		move_to_delay = clamp(round((src.health/src.maxHealth) * 10), 2.5, 8)
		wander = FALSE
		do_sparks(rand(min_sparks,max_sparks), FALSE, src)

/mob/living/simple_animal/hostile/megafauna/rogueprocess/proc/can_continue_attack(atom/target)
	return !QDELETED(src) && loc && target && !QDELETED(target) && get_turf(target)

/mob/living/simple_animal/hostile/megafauna/rogueprocess/proc/can_continue_open_fire(atom/target)
	if(can_continue_attack(target))
		return TRUE
	if(!QDELETED(src))
		special = FALSE
		//сорванный приём не оставляет красный отлив телеграфа
		animate(src, color = initial(color), time = 3)
	return FALSE

/mob/living/simple_animal/hostile/megafauna/rogueprocess/OpenFire(target)
	if(special || !can_continue_open_fire(target))
		return FALSE
	ranged_cooldown = world.time + max((ranged_cooldown_time - anger_modifier), 30)
	switch(pick_ranged_attack(target))
		if(ROGUE_ATTACK_PLASMA_VOLLEY)
			INVOKE_ASYNC(src, PROC_REF(plasmashot), target)
			if(prob(80))
				sleep(6)
				if(!can_continue_open_fire(target))
					return FALSE
				INVOKE_ASYNC(src, PROC_REF(plasmashot), target)
				if(prob(50))
					sleep(6)
					if(!can_continue_open_fire(target))
						return FALSE
					INVOKE_ASYNC(src, PROC_REF(plasmashot), target)
		if(ROGUE_ATTACK_AIMED_SHOCKWAVE)
			animate(src, color = "#ff0000", time = 3)
			sleep(4)
			if(!can_continue_open_fire(target))
				return FALSE
			INVOKE_ASYNC(src, PROC_REF(shockwave), shockwave_dir(target), ROGUE_AIMED_SHOCKWAVE_RANGE, ROGUE_AIMED_SHOCKWAVE_STEP_TIME)
			animate(src, color = initial(color), time = 3)
		if(ROGUE_ATTACK_PLASMA_BURST)
			special = TRUE
			INVOKE_ASYNC(src, PROC_REF(plasmaburst), target, FALSE)
			sleep(6)
			if(!can_continue_open_fire(target))
				return FALSE
			INVOKE_ASYNC(src, PROC_REF(plasmaburst), target, TRUE)
			if(prob(50))
				sleep(6)
				if(!can_continue_open_fire(target))
					return FALSE
				INVOKE_ASYNC(src, PROC_REF(plasmashot), target, FALSE)
				if(prob(50))
					sleep(6)
					if(!can_continue_open_fire(target))
						return FALSE
					INVOKE_ASYNC(src, PROC_REF(plasmashot), target, FALSE)
			special = FALSE
		if(ROGUE_ATTACK_CROSS_SHOCKWAVE)
			special = TRUE
			animate(src, color = "#ff0000", time = 3)
			sleep(4)
			if(!can_continue_open_fire(target))
				return FALSE
			INVOKE_ASYNC(src, PROC_REF(shockwave), WEST, ROGUE_CROSS_SHOCKWAVE_RANGE, ROGUE_CROSS_SHOCKWAVE_STEP_TIME)
			INVOKE_ASYNC(src, PROC_REF(shockwave), EAST, ROGUE_CROSS_SHOCKWAVE_RANGE, ROGUE_CROSS_SHOCKWAVE_STEP_TIME)
			sleep(7)
			if(!can_continue_open_fire(target))
				return FALSE
			INVOKE_ASYNC(src, PROC_REF(shockwave), NORTH, ROGUE_CROSS_SHOCKWAVE_RANGE, ROGUE_CROSS_SHOCKWAVE_STEP_TIME)
			INVOKE_ASYNC(src, PROC_REF(shockwave), SOUTH, ROGUE_CROSS_SHOCKWAVE_RANGE, ROGUE_CROSS_SHOCKWAVE_STEP_TIME)
			animate(src, color = initial(color), time = 5)
			special = FALSE
		if(ROGUE_ATTACK_BURST_CHAIN)
			INVOKE_ASYNC(src, PROC_REF(plasmaburst), target)
			special = TRUE
			animate(src, color = "#ff0000", time = 3)
			sleep(5)
			if(!can_continue_open_fire(target))
				return FALSE
			INVOKE_ASYNC(src, PROC_REF(shockwave), shockwave_dir(target), ROGUE_CHAIN_SHOCKWAVE_RANGE)
			if(prob(60))
				sleep(5)
				if(!can_continue_open_fire(target))
					return FALSE
				INVOKE_ASYNC(src, PROC_REF(plasmaburst), target)
				sleep(5)
				if(!can_continue_open_fire(target))
					return FALSE
				INVOKE_ASYNC(src, PROC_REF(plasmaburst), target)
				if(prob(50))
					sleep(5)
					if(!can_continue_open_fire(target))
						return FALSE
					INVOKE_ASYNC(src, PROC_REF(plasmaburst), target)
			animate(src, color = initial(color), time = 3)
			special = FALSE
		if(ROGUE_ATTACK_PLASMA_CARDINALS)
			var/turf/up = locate(x, y + 10, z)
			var/turf/down = locate(x, y - 10, z)
			var/turf/left = locate(x - 10, y, z)
			var/turf/right = locate(x + 10, y, z)
			animate(src, color = "#ff0000", time = 3)
			special = TRUE
			sleep(3)
			if(!can_continue_open_fire(target))
				return FALSE
			INVOKE_ASYNC(src, PROC_REF(plasmaburst), left, TRUE)
			INVOKE_ASYNC(src, PROC_REF(plasmaburst), right, FALSE)
			sleep(3)
			if(!can_continue_open_fire(target))
				return FALSE
			INVOKE_ASYNC(src, PROC_REF(plasmashot), up, FALSE)
			INVOKE_ASYNC(src, PROC_REF(plasmashot), down, FALSE)
			sleep(10)
			if(!can_continue_open_fire(target))
				return FALSE
			animate(src, color = initial(color), time = 3)
			special = FALSE
			if(prob(35))
				animate(src, color = "#ff0000", time = 3)
				sleep(3)
				if(!can_continue_open_fire(target))
					return FALSE
				special = TRUE
				for(var/dire in GLOB.cardinals)
					INVOKE_ASYNC(src, PROC_REF(shockwave), dire, ROGUE_CARDINAL_SHOCKWAVE_RANGE, ROGUE_CARDINAL_SHOCKWAVE_STEP_TIME)
					sleep(6)
					if(!can_continue_open_fire(target))
						return FALSE
				animate(src, color = initial(color), time = 3)
				special = FALSE
		if(ROGUE_ATTACK_ULTI_SHOCKWAVE)
			special = TRUE
			INVOKE_ASYNC(src, PROC_REF(ultishockwave), ROGUE_ULTI_SHOCKWAVE_RANGE, ROGUE_ULTI_SHOCKWAVE_RING_TIME)
			sleep(10)
			if(!can_continue_open_fire(target))
				return FALSE
			special = FALSE

///Вплотную резак не стреляет: там бьём волной в сторону цели
/mob/living/simple_animal/hostile/megafauna/rogueprocess/proc/pick_ranged_attack(atom/target)
	var/plasma_reaches = get_dist(src, target) > ROGUE_PLASMA_MIN_DIST
	switch(anger_modifier)
		if(0 to 25)
			if(plasma_reaches && prob(50))
				return ROGUE_ATTACK_PLASMA_VOLLEY
			return ROGUE_ATTACK_AIMED_SHOCKWAVE
		if(25 to 50)
			if(plasma_reaches && prob(60))
				return ROGUE_ATTACK_PLASMA_BURST
			return ROGUE_ATTACK_CROSS_SHOCKWAVE
	if(prob(75))
		if(!plasma_reaches || prob(60))
			return ROGUE_ATTACK_BURST_CHAIN
		return ROGUE_ATTACK_PLASMA_CARDINALS
	return ROGUE_ATTACK_ULTI_SHOCKWAVE

/mob/living/simple_animal/hostile/megafauna/rogueprocess/proc/shockwave_dir(atom/target)
	return get_dir(src, target) || dir

/mob/living/simple_animal/hostile/megafauna/rogueprocess/can_ai_controller_move()
	return !special

/mob/living/simple_animal/hostile/megafauna/rogueprocess/Move()
	if(special)
		return FALSE
	. = ..()
	playsound(src.loc, 'sound/mecha/mechmove01.ogg', 200, 1, 2, 1)

/mob/living/simple_animal/hostile/megafauna/rogueprocess/Bump(atom/A)
	. = ..()
	if(isturf(A) || isobj(A) && A.density)
		A.ex_act(EXPLODE_HEAVY)
		DestroySurroundings()

/mob/living/simple_animal/hostile/megafauna/rogueprocess/proc/plasmashot(atom/target)
	if(!can_continue_attack(target) || get_dist(src, target) <= ROGUE_PLASMA_MIN_DIST)
		return FALSE
	visible_message("<span class='boldwarning'>[src] raises it's plasma cutter!</span>")
	sleep(3)
	if(!can_continue_attack(target))
		return FALSE
	var/turf/startloc = get_turf(src)
	var/obj/item/projectile/P = new /obj/item/projectile/plasma/rogue(startloc)
	playsound(src, 'sound/weapons/laser.ogg', 100, TRUE)
	P.preparePixelProjectile(target, startloc)
	P.firer = src
	P.original = target
	var/set_angle = Get_Angle(src, target)
	P.fire(set_angle)
	return TRUE

/mob/living/simple_animal/hostile/megafauna/rogueprocess/proc/plasmaburst(atom/target)
	if(!can_continue_attack(target) || get_dist(src, target) <= ROGUE_PLASMA_MIN_DIST)
		return FALSE
	visible_message("<span class='boldwarning'>[src] raises it's tri-shot plasma cutter!</span>")
	var/ogangle = Get_Angle(src, target)
	sleep(7)
	if(!can_continue_attack(target))
		return FALSE
	var/turf/startloc = get_turf(src)
	var/obj/item/projectile/P = new /obj/item/projectile/plasma/rogue(startloc)
	var/otherangle = ogangle + 45
	var/otherangle2 = ogangle - 45
	playsound(src, 'sound/weapons/laser.ogg', 100, TRUE)
	P.preparePixelProjectile(target, startloc)
	P.firer = src
	P.original = target
	P.fire(ogangle)
	var/obj/item/projectile/X = new /obj/item/projectile/plasma/rogue(startloc)
	playsound(src, 'sound/weapons/laser.ogg', 100, TRUE)
	X.preparePixelProjectile(target, startloc)
	X.firer = src
	X.original = target
	X.fire(otherangle)
	var/obj/item/projectile/Y = new /obj/item/projectile/plasma/rogue(startloc)
	playsound(src, 'sound/weapons/laser.ogg', 100, TRUE)
	Y.preparePixelProjectile(target, startloc)
	Y.firer = src
	Y.original = target
	Y.fire(otherangle2)
	return TRUE

/mob/living/simple_animal/hostile/megafauna/rogueprocess/proc/knockdown(range = 2)
	visible_message("<span class='boldwarning'>[src] smashes into the ground!</span>")
	playsound(src,'sound/misc/crunch.ogg', 200, 1)
	var/list/hit_things = list()
	sleep(7)
	if(QDELETED(src) || !loc)
		return
	for(var/turf/T in oview(range, src))
		new /obj/effect/temp_visual/small_smoke/halfsecond(T)
		for(var/mob/living/L in T.contents)
			if(L != src && !(L in hit_things))
				if(!faction_check(faction, L.faction))
					var/throwtarget = get_edge_target_turf(src, get_dir(src, L))
					L.safe_throw_at(throwtarget, 10, 1, src)
					L.Stun(20)
					L.apply_damage_type(40, BRUTE)
					hit_things += L
	sleep(3)

/mob/living/simple_animal/hostile/megafauna/rogueprocess/proc/shockwave(direction, range, wave_duration = ROGUE_SHOCKWAVE_STEP_TIME)
	visible_message("<span class='boldwarning'>[src] smashes the ground in a general direction!!</span>")
	playsound(src,'sound/misc/crunch.ogg', 200, 1)
	sleep(7)
	if(QDELETED(src) || !loc)
		return
	var/list/hit_things = list()
	var/turf/T = get_turf(src)
	if(!T)
		return
	var/ogdir = direction
	var/turf/otherT = get_step(T, turn(ogdir, 90))
	var/turf/otherT2 = get_step(T, turn(ogdir, -90))
	for(var/i in 1 to range)
		if(!T || !otherT || !otherT2)
			return
		new /obj/effect/temp_visual/small_smoke/halfsecond(T)
		new /obj/effect/temp_visual/small_smoke/halfsecond(otherT)
		new /obj/effect/temp_visual/small_smoke/halfsecond(otherT2)
		for(var/mob/living/L in T.contents)
			if(L != src && !(L in hit_things))
				var/throwtarget = get_edge_target_turf(T, get_dir(T, L))
				L.safe_throw_at(throwtarget, 5, 1, src)
				L.Stun(10)
				L.apply_damage_type(25, BRUTE)
				hit_things += L
		for(var/mob/living/L in otherT.contents)
			if(L != src && !(L in hit_things))
				var/throwtarget = get_edge_target_turf(otherT, get_dir(otherT, L))
				L.safe_throw_at(throwtarget, 5, 1, src)
				L.Stun(10)
				L.apply_damage_type(25, BRUTE)
				hit_things += L
		for(var/mob/living/L in otherT2.contents)
			if(L != src && !(L in hit_things))
				var/throwtarget = get_edge_target_turf(otherT2, get_dir(otherT2, L))
				L.safe_throw_at(throwtarget, 5, 1, src)
				L.Stun(10)
				L.apply_damage_type(25, BRUTE)
				hit_things += L
		T = get_step(T, ogdir)
		otherT = get_step(otherT, ogdir)
		otherT2 = get_step(otherT2, ogdir)
		sleep(wave_duration)
		if(QDELETED(src) || !loc)
			return

/mob/living/simple_animal/hostile/megafauna/rogueprocess/proc/ultishockwave(range, iteration_duration = ROGUE_ULTI_SHOCKWAVE_RING_TIME)
	visible_message("<span class='boldwarning'>[src] smashes the ground around them!!</span>")
	playsound(src,'sound/misc/crunch.ogg', 200, 1)
	sleep(10)
	if(QDELETED(src) || !loc)
		return
	var/list/hit_things = list()
	for(var/i in 1 to range)
		for(var/turf/T in (view(i, src) - view(i - 1, src)))
			if(!T)
				return
			new /obj/effect/temp_visual/small_smoke/halfsecond(T)
			for(var/mob/living/L in T.contents)
				if(L != src && !(L in hit_things) && !faction_check(L.faction, faction))
					var/throwtarget = get_edge_target_turf(T, get_dir(T, L))
					L.safe_throw_at(throwtarget, 5, 1, src)
					L.Stun(10)
					L.apply_damage_type(25, BRUTE)
					hit_things += L
		sleep(iteration_duration)
		if(QDELETED(src) || !loc)
			return
