//BDM pka
/obj/item/gun/energy/kinetic_accelerator/premiumka/bdminer
	name = "bloody accelerator"
	desc = "Модифицированный кинетический ускоритель премиум-класса с увеличенной вместимостью модификаторов и сокращённым временем перезарядки."
	icon = 'modular_sand/icons/obj/guns/energy.dmi'
	icon_state = "bdpka"
	item_state = "kineticgun"
	overheat_time = 14.5
	ammo_type = list(/obj/item/ammo_casing/energy/kinetic/premium/bdminer)
	max_mod_capacity = 125

/obj/item/gun/energy/kinetic_accelerator/premiumka/bdminer/attackby(obj/item/I, mob/user) //Intelligent solutions didn't work, i had to shitcode.
	if(istype(I, /obj/item/borg/upgrade/modkit))
		var/obj/item/borg/upgrade/modkit/MK = I
		switch(MK.type)
			if(/obj/item/borg/upgrade/modkit/chassis_mod)
				to_chat(user, span_userdanger("This modkit is unsuitable for [src]!"))
				return FALSE
			if(/obj/item/borg/upgrade/modkit/chassis_mod/orange)
				to_chat(user, span_userdanger("This modkit is unsuitable for [src]!"))
				return FALSE
			if(/obj/item/borg/upgrade/modkit/tracer)
				to_chat(user, span_userdanger("This modkit is unsuitable for [src]!"))
				return FALSE
			if(/obj/item/borg/upgrade/modkit/tracer/adjustable)
				to_chat(user, span_userdanger("This modkit is unsuitable for [src]!"))
				return FALSE
		MK.install(src, user)
	else
		..()

/obj/item/borg/upgrade/modkit/attackby(obj/item/A, mob/user)
	if(istype(A, /obj/item/gun/energy/kinetic_accelerator))
		if(istype(A, /obj/item/gun/energy/kinetic_accelerator/premiumka/bdminer)) //Read above.
			var/obj/item/borg/upgrade/modkit/MK = src
			switch(MK.type)
				if(/obj/item/borg/upgrade/modkit/chassis_mod)
					to_chat(user, span_userdanger("This modkit is unsuitable for [A]!"))
					return FALSE
				if(/obj/item/borg/upgrade/modkit/chassis_mod/orange)
					to_chat(user, span_userdanger("This modkit is unsuitable for [A]!"))
					return FALSE
				if(/obj/item/borg/upgrade/modkit/tracer)
					to_chat(user, span_userdanger("This modkit is unsuitable for [A]!"))
					return FALSE
				if(/obj/item/borg/upgrade/modkit/tracer/adjustable)
					to_chat(user, span_userdanger("This modkit is unsuitable for [A]!"))
					return FALSE
		install(A, user)
	else
		..()

/obj/item/gun/energy/kinetic_accelerator/nopenalty
	desc = "Самоперезаряжающийся горнодобывающий инструмент дальнего боя, наносящий повышенный урон при низком давлении. Этот кажется немного тяжелее, чем обычно."
	ammo_type = list(/obj/item/ammo_casing/energy/kinetic/nopenalty)

/obj/item/ammo_casing/energy/kinetic/nopenalty
	projectile_type = /obj/item/projectile/kinetic/nopenalty

/obj/item/projectile/kinetic/nopenalty

/obj/item/projectile/kinetic/nopenalty/prehit_pierce(atom/target)
	if(kinetic_gun)
		var/list/mods = kinetic_gun.modkits
		for(var/obj/item/borg/upgrade/modkit/M in mods)
			M.projectile_prehit(src, target, kinetic_gun)
	return PROJECTILE_PIERCE_NONE

/obj/item/projectile/kinetic/nopenalty/strike_thing(atom/target)
	var/turf/target_turf = get_turf(target)
	if(!target_turf)
		target_turf = get_turf(src)
	if(kinetic_gun) //hopefully whoever shot this was not very, very unfortunate.
		var/list/mods = kinetic_gun.modkits
		for(var/obj/item/borg/upgrade/modkit/M in mods)
			M.projectile_strike_predamage(src, target_turf, target, kinetic_gun)
		for(var/obj/item/borg/upgrade/modkit/M in mods)
			M.projectile_strike(src, target_turf, target, kinetic_gun)

/obj/item/ammo_casing/energy/kinetic/premium/bdminer
	projectile_type = /obj/item/projectile/kinetic/premium/bdminer

/obj/item/projectile/kinetic/premium/bdminer
	name = "bloody kinetic force"
	icon_state = "ka_tracer"
	color = "#FF0000"
	damage = 50
	damage_type = BRUTE
	flag = "bomb"
	range = 4
	log_override = TRUE

//Rapid KA
/obj/item/gun/energy/kinetic_accelerator/premiumka/rapid
	name = "Rapid accelerator"
	desc = "Кинетический ускоритель с разогнанным зарядным устройством и резервуаром под давлением меньшего размера."
	icon = 'modular_sand/icons/obj/guns/energy.dmi'
	icon_state = "rapidka"
	item_state = "kineticgun"
	can_flashlight = 0
	overheat_time = 12
	ammo_type = list(/obj/item/ammo_casing/energy/kinetic/premium/rapid)
	can_bayonet = FALSE
	max_mod_capacity = 80

/obj/item/ammo_casing/energy/kinetic/premium/rapid
	projectile_type = /obj/item/projectile/kinetic/premium/rapid

/obj/item/projectile/kinetic/premium/rapid
	name = "Rapid kinetic force"
	damage = 25
	damage_type = BRUTE
	flag = "bomb"
	range = 4
	log_override = TRUE


//Heavy KA
/obj/item/gun/energy/kinetic_accelerator/premiumka/heavy
	name = "Heavy accelerator"
	desc = "Довольно громоздкий кинетический ускоритель, способный раскалывать большие скопления породы и ранить тех, кто находится рядом с местом попадания."
	icon = 'modular_sand/icons/obj/guns/energy.dmi'
	icon_state = "heavyka"
	item_state = "kineticgun"
	flight_x_offset = 12
	flight_y_offset = 11
	overheat_time = 22
	ammo_type = list(/obj/item/ammo_casing/energy/kinetic/premium/heavy)
	max_mod_capacity = 80
	knife_x_offset = 15
	knife_y_offset = 8

/obj/item/gun/energy/kinetic_accelerator/premiumka/heavy/Initialize(mapload)
	. = ..()
	var/obj/item/borg/upgrade/modkit/aoe/heavy/initial_kit = new /obj/item/borg/upgrade/modkit/aoe/heavy(src)
	initial_kit.install(src)

/obj/item/ammo_casing/energy/kinetic/premium/heavy
	projectile_type = /obj/item/projectile/kinetic/premium/heavy

/obj/item/projectile/kinetic/premium/heavy
	name = "Heavy kinetic force"
	damage = 65
	damage_type = BRUTE
	flag = "bomb"
	range = 3
	log_override = TRUE

//Precise KA
/obj/item/gun/energy/kinetic_accelerator/premiumka/precise
	name = "Precise accelerator"
	desc = "Модифицированный ускоритель. Он пристрелян и оснащён суженным стволом для увеличения дальности стрельбы."
	icon = 'modular_sand/icons/obj/guns/energy.dmi'
	icon_state = "preciseka"
	item_state = "kineticgun"
	flight_x_offset = 16
	flight_y_offset = 13
	overheat_time = 18
	ammo_type = list(/obj/item/ammo_casing/energy/kinetic/premium/precise)
	max_mod_capacity = 80
	knife_x_offset = 21
	knife_y_offset = 13

/obj/item/ammo_casing/energy/kinetic/premium/precise
	projectile_type = /obj/item/projectile/kinetic/premium/precise

/obj/item/projectile/kinetic/premium/precise
	name = "Precise kinetic force"
	damage = 45
	damage_type = BRUTE
	flag = "bomb"
	range = 6
	log_override = TRUE

//Modular KA
/obj/item/gun/energy/kinetic_accelerator/premiumka/modular
	name = "Modular accelerator"
	desc = "Кинетический ускоритель в минимальной комплектации, который можно настроить под свои предпочтения."
	icon = 'modular_sand/icons/obj/guns/energy.dmi'
	icon_state = "modularka"
	item_state = "kineticgun"
	flight_x_offset = 15
	flight_y_offset = 21
	overheat_time = 30
	ammo_type = list(/obj/item/ammo_casing/energy/kinetic/premium/modular)
	max_mod_capacity = 180
	knife_x_offset = 14
	knife_y_offset = 14

/obj/item/ammo_casing/energy/kinetic/premium/modular
	projectile_type = /obj/item/projectile/kinetic/premium/modular

/obj/item/projectile/kinetic/premium/modular
	name = "Modular kinetic force"
	damage = 25
	damage_type = BRUTE
	flag = "bomb"
	range = 4
	log_override = TRUE

//BYOKA
/obj/item/gun/energy/kinetic_accelerator/premiumka/byoka
	name = "Custom accelerator"
	desc = "Вы не знаете, как он сделан, но это действительно кинетический ускоритель, достойный клоуна. Его ручка слегка пахнет бананами."
	icon = 'modular_sand/icons/obj/guns/energy.dmi'
	icon_state = "byoka"
	item_state = "kineticgun"
	overheat_time = 27
	ammo_type = list(/obj/item/ammo_casing/energy/kinetic/premium/byoka)
	max_mod_capacity = 300
	has_empty_icon = FALSE

/obj/item/ammo_casing/energy/kinetic/premium/byoka
	projectile_type = /obj/item/projectile/kinetic/premium/byoka

/obj/item/projectile/kinetic/premium/byoka
	name = "Odd kinetic force"
	damage = 0
	damage_type = BRUTE
	flag = "bomb"
	range = 1
	log_override = TRUE

//Ashen KA
/obj/item/gun/energy/kinetic_accelerator/premiumka/ashenka
	name = "Ashen accelerator"
	desc = "Кинетический ускоритель ушедшей эпохи, его конструкция излучает ауру страха и злобы. Держа его в руках, хочется охотиться..."
	icon = 'modular_sand/icons/obj/guns/energy.dmi'
	icon_state = "ashenka"
	item_state = "kineticgun"
	can_flashlight = 0
	overheat_time = 13.5
	ammo_type = list(/obj/item/ammo_casing/energy/kinetic/premium/ashen)
	can_bayonet = FALSE
	max_mod_capacity = 100

/obj/item/ammo_casing/energy/kinetic/premium/ashen
	projectile_type = /obj/item/projectile/kinetic/premium/ashen

/obj/item/projectile/kinetic/premium/ashen
	name = "harsh kinetic force"
	damage = 60
	damage_type = BRUTE
	flag = "bomb"
	range = 5
	log_override = TRUE

//Megafauna & other unique modkits
//bubblegum
/obj/item/borg/upgrade/modkit/shotgun
	name = "shotgun blast modification kit"
	desc = "Заставляет вас сделать 3 кинетических выстрела вместо одного."
	denied_type = /obj/item/borg/upgrade/modkit/aoe
	cost = 40
	modifier = 3
	// Несовместим с "decrease pressure penalty": два таких модуля снимают штраф давления полностью,
	// и вместе с тройным выстрелом КА убивает сотрудника станции с одного попадания.
	// Подробности - в /obj/item/borg/upgrade/modkit/indoors
	incompatible_modkits = list(/obj/item/borg/upgrade/modkit/indoors)

/obj/item/borg/upgrade/modkit/shotgun/modify_projectile(obj/item/projectile/kinetic/K)
	..()
	if(K.kinetic_gun)
		var/obj/item/gun/energy/kinetic_accelerator/KA = K.kinetic_gun
		var/obj/item/ammo_casing/energy/kinetic/C = KA.ammo_type[1]
		C.pellets = src.modifier
		C.variance = 45
		KA.chambered = C

/obj/item/borg/upgrade/modkit/shotgun/uninstall(obj/item/gun/energy/kinetic_accelerator/KA, mob/user)
	..()
	var/obj/item/ammo_casing/energy/kinetic/C = KA.ammo_type[1]
	C.pellets = initial(C.pellets)
	C.variance = initial(C.variance)
	KA.chambered = C

//drake
/obj/item/borg/upgrade/modkit/knockback
	name = "knockback modification kit"
	desc = "Ваши выстрелы отбрасывают цели."
	cost = 25
	modifier = 1
	var/burndam = 5

/obj/item/borg/upgrade/modkit/knockback/projectile_strike(obj/item/projectile/kinetic/K, turf/target_turf, atom/target, obj/item/gun/energy/kinetic_accelerator/KA)
	..()
	var/mob/living/simple_animal/T = target
	if(!istype(T))
		return
	if(T.stat != DEAD)
		playsound(T, 'sound/magic/fireball.ogg', 20, 1)
		new /obj/effect/temp_visual/fire(T.loc)
		step(target, get_dir(K, T))
		T.adjustFireLoss(burndam)

//hierophant

//warning: spaghetti (and copypasted) code ahead.

/obj/item/borg/upgrade/modkit/wall
	name = "wall modification kit"
	desc = "Создаёт стену при попадании в живое существо."
	cost = 40
	var/cooldown = 0
	var/cdmultiplier = 2.25

/obj/item/borg/upgrade/modkit/wall/projectile_prehit(obj/item/projectile/kinetic/K, atom/target, obj/item/gun/energy/kinetic_accelerator/KA)
	..()
	for(var/turf/T in getline(KA.loc, target.loc))
		new /obj/effect/temp_visual/hierophant/squares(T)
	if(istype(target, /mob/living))
		new /obj/effect/temp_visual/hierophant/telegraph/teleport(target.loc)
	if(istype(target, /mob/living/simple_animal) && ( world.time > cooldown))
		var/mob/living/F = K.firer
		var/dir_to_target = get_dir(F, target)
		var/turf/T = get_step(get_turf(F), dir_to_target)
		var/obj/effect/temp_visual/hierophant/wall/crusher/W = new /obj/effect/temp_visual/hierophant/wall/crusher(T, F) //a wall only you can pass!
		cooldown = world.time + (W.duration * cdmultiplier)
		var/turf/otherT = get_step(T, turn(F.dir, 90))
		if(otherT)
			new /obj/effect/temp_visual/hierophant/wall/crusher(otherT, F)
		otherT = get_step(T, turn(F.dir, -90))
		if(otherT)
			new /obj/effect/temp_visual/hierophant/wall/crusher(otherT, F)

//colossus

//essentially a penalty-less version of the rapid repeater

/obj/item/borg/upgrade/modkit/bolter
	name = "death bolt modification kit"
	desc = "Ускоряет перезарядку ваших выстрелов, если вы попали в моба или минерал."
	cost = 50
	modifier = 0.4

/obj/item/borg/upgrade/modkit/bolter/modify_projectile(obj/item/projectile/kinetic/K)
	..()
	K.name = "kinetic bolt"
	K.icon_state = "chronobolt"

/obj/item/borg/upgrade/modkit/bolter/projectile_strike_predamage(obj/item/projectile/kinetic/K, turf/target_turf, atom/target, obj/item/gun/energy/kinetic_accelerator/KA)
	..()
	var/valid_repeat = FALSE
	if(isliving(target))
		var/mob/living/L = target
		if(L.stat != DEAD)
			valid_repeat = TRUE
	if(ismineralturf(target_turf))
		valid_repeat = TRUE
	if(valid_repeat)
		KA.overheat = FALSE
		KA.attempt_reload(KA.overheat_time * src.modifier)

//legion
/mob/living/simple_animal/hostile/asteroid/hivelordbrood/explosivelegion
	name = "explosive legion skull"
	desc = "О нет."
	icon = 'icons/mob/lavaland/lavaland_monsters.dmi'
	icon_state = "legion_head"
	icon_living = "legion_head"
	icon_aggro = "legion_head"
	icon_dead = "legion_head"
	icon_gib = "syndicate_gib"
	friendly_verb_continuous = "buzzes near"
	friendly_verb_simple = "buzz near"
	vision_range = 10
	maxHealth = 5
	health = 5
	harm_intent_damage = 20
	melee_damage_lower = 20
	melee_damage_upper = 20
	attack_verb_continuous = "bites"
	attack_verb_simple = "bite"
	speak_emote = list("echoes")
	attack_sound = 'sound/weapons/pierce.ogg'
	throw_message = "is shrugged off by"
	pass_flags = PASSTABLE
	del_on_death = TRUE
	stat_attack = CONSCIOUS
	robust_searching = 1
	var/can_infest_dead = FALSE
	faction = list("explosive")

/mob/living/simple_animal/hostile/asteroid/hivelordbrood/explosivelegion/death()
	explosion(src.loc, 0, 0, 1, 2, 0, FALSE, 2)
	src.visible_message(span_danger("The [src] explodes!"))
	..()

/obj/item/borg/upgrade/modkit/skull
	name = "skull launcher modification kit"
	desc = "Ваши выстрелы создают взрывной череп легиона при ударе. Может иметь неприятные последствия."
	cost = 50

/obj/item/borg/upgrade/modkit/skull/projectile_strike(obj/item/projectile/kinetic/K, turf/target_turf, atom/target, obj/item/gun/energy/kinetic_accelerator/KA)
	..()
	if(isliving(target))
		if(istype(target, /mob/living/simple_animal))
			var/turf/spawn_turf = get_turf(target) || target_turf
			if(!spawn_turf)
				return
			var/mob/living/simple_animal/hostile/asteroid/hivelordbrood/explosivelegion/L = new(spawn_turf)
			L.GiveTarget(target)

//blood drunk miner
/obj/item/borg/upgrade/modkit/lifesteal/miner
	name = "resonant lifesteal crystal"
	desc = "Заставляет выстрелы кинетического ускорителя исцелять стрелка при попадании в живую цель."
	modifier = 4
	cost = 30
	denied_type = /obj/item/borg/upgrade/modkit/lifesteal/miner
	maximum_of_type = 2

//drakeling
/obj/item/borg/upgrade/modkit/fire
	name = "flamethrower modification kit"
	desc = "Ваши кинетические выстрелы наносят небольшое количество ожогов и извергают пламя."
	modifier = 10
	cost = 25

/obj/item/borg/upgrade/modkit/fire/projectile_prehit(obj/item/projectile/kinetic/K, atom/target, obj/item/gun/energy/kinetic_accelerator/KA)
	..()
	playsound(K.firer, 'sound/magic/fireball.ogg', 20, 1)
	var/list/hitlist = list()
	for(var/turf/T in getline(KA.loc, target.loc) - get_turf(K.firer))
		T.ensure_hotspot()
		T.hotspot_expose(700,50,1)
		for(var/mob/living/L in T.contents)
			if(L in hitlist || (L == K.firer))
				break
			else
				hitlist += L
				L.adjustFireLoss(src.modifier)
				to_chat(L, span_userdanger("You're hit by [KA]'s fire breath!"))
//king goat
/obj/item/borg/upgrade/modkit/cooldown/cooler
	name = "cooler modification kit"
	desc = "Позволяет вашему кинетическому ускорителю стрелять намного быстрее, но уменьшает урон на 10."
	modifier = 5
	cost = 35

/obj/item/borg/upgrade/modkit/cooldown/cooler/modify_projectile(obj/item/projectile/kinetic/K)
	K.damage -= (modifier *2)

//rogue process
/obj/item/borg/upgrade/modkit/plasma
	name = "plasma modification kit"
	desc = "Заставляет ваш ускоритель также выстреливать плазмой."
	modifier = 10
	cost = 35

/obj/item/borg/upgrade/modkit/plasma/projectile_prehit(obj/item/projectile/kinetic/K, atom/target, obj/item/gun/energy/kinetic_accelerator/KA)
	playsound(KA, 'sound/weapons/laser.ogg', 100, TRUE)
	var/turf/startloc = K.loc
	var/obj/item/projectile/P = new /obj/item/projectile/plasma/adv(startloc)
	P.starting = startloc
	P.firer = K.firer
	P.fired_from = KA
	P.yo = target.y - startloc.y
	P.xo = target.x - startloc.x
	P.original = target
	P.preparePixelProjectile(target, src)
	P.fire()

//gladiator
/obj/item/borg/upgrade/modkit/shielding
	name = "shielding modification kit"
	desc = "Заставляет ваш кинетический ускоритель блокировать <b>15%</b> всех атак, пока он удерживается."
	modifier = 15
	cost = 30

/obj/item/borg/upgrade/modkit/shielding/install(obj/item/gun/energy/kinetic_accelerator/KA, mob/user)
	. = ..()
	KA.block_chance += modifier

/obj/item/borg/upgrade/modkit/shielding/uninstall(obj/item/gun/energy/kinetic_accelerator/KA, forcemove)
	. = ..()
	KA.block_chance -= modifier

// 10mm modkit — ballistic shot; modkit effects only on impact (not every tile in flight).
/obj/item/gun/energy/kinetic_accelerator/tenmm
	desc = "Самоперезаряжающийся горнодобывающий инструмент дальнего боя, наносящий повышенный урон при низком давлении. Этот кажется немного тяжелее, чем обычно."
	ammo_type = list(/obj/item/ammo_casing/energy/kinetic/etenmm)

/obj/item/borg/upgrade/modkit/tenmm
	name = "10mm modification kit"
	desc = "Заставляет ваш ускоритель стрелять 10-миллиметровыми пулями вместо кинетических выстрелов."
	cost = 50

/obj/item/borg/upgrade/modkit/tenmm/install(obj/item/gun/energy/kinetic_accelerator/KA, mob/user)
	..()
	KA.ammo_type[1] = /obj/item/ammo_casing/energy/kinetic/etenmm
	var/obj/item/ammo_casing/energy/kinetic/etenmm/C = KA.ammo_type[1]
	KA.chambered = C

/obj/item/borg/upgrade/modkit/tenmm/uninstall(obj/item/gun/energy/kinetic_accelerator/KA, mob/user)
	..()
	KA.ammo_type[1] = initial(KA.ammo_type[1])
	var/obj/item/ammo_casing/energy/kinetic/C = KA.ammo_type[1]
	KA.chambered = C

/obj/item/ammo_casing/energy/kinetic/etenmm
	projectile_type = /obj/item/projectile/kinetic/etenmm
	select_name = "kinetic 10mm"
	fire_sound = 'sound/weapons/gunshot.ogg'

/// Ballistic PKA round: same numbers as /obj/item/projectile/bullet/c10mm, no kinetic pierce/mining-on-path.
/obj/item/projectile/kinetic/etenmm
	name = "10mm bullet"
	icon_state = "bullet"
	damage = 30
	damage_type = BRUTE
	flag = BULLET
	armour_penetration = 20
	range = 50
	hitsound_wall = "ricochet"
	log_override = FALSE
	// Ballistic round — skip /obj/item/projectile/kinetic pressure scaling.
	// Раньше это делалось через call(/obj/item/projectile/proc/prehit_pierce)(src, target):
	// такой вызов идёт как глобальный прок с src == null и падает на первом же попадании.
	ignores_pressure_penalty = TRUE

/obj/item/projectile/kinetic/etenmm/on_range()
	qdel(src)

/obj/item/projectile/kinetic/etenmm/strike_thing(atom/target)
	if(!kinetic_gun)
		return
	var/turf/target_turf = get_turf(target) || get_turf(src)
	for(var/obj/item/borg/upgrade/modkit/M in kinetic_gun.modkits)
		M.projectile_strike_predamage(src, target_turf, target, kinetic_gun)
	for(var/obj/item/borg/upgrade/modkit/M in kinetic_gun.modkits)
		M.projectile_strike(src, target_turf, target, kinetic_gun)
	// No mineral drilling or kinetic_blast — ballistic 10mm only.

//sif
/obj/item/borg/upgrade/modkit/critical
	name = "critical modification kit"
	desc = "Дает вашему кинетическому ускорителю <b>20%</b> шанс критически ранить вашу цель."
	modifier = 20
	var/multiplier = 2
	cost = 30

/obj/item/borg/upgrade/modkit/critical/modify_projectile(obj/item/projectile/kinetic/K)
	. = ..()
	if(prob(modifier))
		K.damage *= multiplier
		K.name = "critical [K.name]"

//This is Messy fucking code to get something to work... trust me, I wish i was good enough of a coder to not rely on this
//AoE blasts (Unremovable)
/obj/item/borg/upgrade/modkit/aoe/heavy
	name = "mining explosion"
	desc = "Заставляет Heavy KA работать правильно. Если это у вас есть, сообщите об этом ZenithEevee в Discord."
	denied_type = /obj/item/borg/upgrade/modkit/aoe
	turf_aoe = TRUE
	modifier = 0.33
	cost = 0

/obj/item/borg/upgrade/modkit/aoe/heavy/install(obj/item/gun/energy/kinetic_accelerator/KA)
	KA.modkits += src
	return TRUE

/obj/item/borg/upgrade/modkit/aoe/heavy/uninstall(obj/item/gun/energy/kinetic_accelerator/KA)
	return FALSE

/obj/item/borg/upgrade/modkit/aoe/heavy/modify_projectile(obj/item/projectile/kinetic/K)
	K.name = "heavy kinetic explosion"

/obj/item/gun/energy/kinetic_accelerator/premiumka
	unique_reskin = list(
		"Default" = list(
			"name" = "premium accelerator",
			"desc" = "Премиальный кинетический ускоритель с удлинённым стволом и увеличенным резервуаром давления.",
			"icon" = 'icons/obj/guns/energy.dmi',
			"icon_state" = "premiumgun",
			"item_state" = "premiumgun",
			"lefthand_file" = 'icons/mob/inhands/weapons/guns_lefthand.dmi',
			"righthand_file" = 'icons/mob/inhands/weapons/guns_righthand.dmi'
		),
		"Conscript's tapper" = list(
			"name" = "Conscript's tapper",
			"desc" = "Старый добрый кинетический пистолет, который был преобразован в инструмент для добычи полезных ископаемых и убийств, лучше работает в паре.", // lies
			"icon" = 'modular_sand/icons/obj/guns/energy.dmi',
			"icon_state" = "commando-gun",
			"item_state" = "commando-gun",
			"lefthand_file" = 'modular_sand/icons/mob/inhands/weapons/guns_lefthand.dmi',
			"righthand_file" = 'modular_sand/icons/mob/inhands/weapons/guns_righthand.dmi'
		)
	)

/obj/item/gun/energy/kinetic_accelerator/premiumka/reskin_obj(mob/user)
	. = ..()
	if(ismob(loc) && current_equipped_slot == ITEM_SLOT_HANDS)
		var/mob/update_hands = loc
		update_hands.update_inv_hands()

/obj/item/gun/energy/kinetic_accelerator/premiumka/update_overlays()
	. = ..()
	if(current_skin == "Conscript's tapper")
		if(can_shoot())
			. += "[icon_state]_cocked"
