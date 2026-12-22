/turf/closed/wall/mineral/cult
	name = "runed metal wall"
	desc = "Холодная металлическая стена, украшенная неразборчивыми символами. От их изучения у вас начинает кружиться голова."
	icon = 'icons/turf/walls/cult_wall.dmi'
	icon_state = "cult"
	canSmoothWith = null
	smooth = SMOOTH_MORE
	sheet_type = /obj/item/stack/sheet/runed_metal
	sheet_amount = 1
	explosion_block = 10
	girder_type = /obj/structure/girder/cult

/turf/closed/wall/mineral/cult/Initialize(mapload)
	new /obj/effect/temp_visual/cult/turf(src)
	. = ..()

/turf/closed/wall/mineral/cult/devastate_wall()
	new sheet_type(get_turf(src), sheet_amount)

/turf/closed/wall/mineral/cult/Exited(atom/movable/AM, atom/newloc)
	. = ..()
	if(istype(AM, /mob/living/simple_animal/hostile/construct/harvester)) //harvesters can go through cult walls, dragging something with
		var/mob/living/simple_animal/hostile/construct/harvester/H = AM
		var/atom/movable/stored_pulling = H.pulling
		if(stored_pulling)
			stored_pulling.setDir(get_dir(stored_pulling.loc, newloc))
			stored_pulling.forceMove(src)
			H.start_pulling(stored_pulling, supress_message = TRUE)

/turf/closed/wall/mineral/cult/ratvar_act()
	. = ..()
	if(istype(src, /turf/closed/wall/mineral/cult)) //if we haven't changed type
		var/previouscolor = color
		color = "#FAE48C"
		animate(src, color = previouscolor, time = 8)
		addtimer(CALLBACK(src, TYPE_PROC_REF(/atom, update_atom_colour)), 8)

/turf/closed/wall/mineral/cult/artificer
	name = "runed stone wall"
	desc = "Холодная каменная стена, украшенная неразборчивыми символами. От их изучения у вас начинает кружиться голова."

/turf/closed/wall/mineral/cult/artificer/break_wall()
	new /obj/effect/temp_visual/cult/turf(get_turf(src))
	return null //excuse me we want no runed metal here

/turf/closed/wall/mineral/cult/artificer/devastate_wall()
	new /obj/effect/temp_visual/cult/turf(get_turf(src))

//Clockwork wall: Causes nearby tinkerer's caches to generate components.
/turf/closed/wall/clockwork
	name = "clockwork wall"
	desc = "Огромный кусок теплого металла. Звон механизмов исходит изнутри."
	explosion_block = 5
	hardness = 10
	slicing_duration = 80
	sheet_type = /obj/item/stack/tile/brass
	sheet_amount = 1
	girder_type = /obj/structure/destructible/clockwork/wall_gear
	baseturfs = /turf/open/floor/clockwork/reebe
	var/heated
	var/obj/effect/clockwork/overlay/wall/realappearance

/turf/closed/wall/clockwork/Initialize(mapload)
	. = ..()
	new /obj/effect/temp_visual/ratvar/wall(src)
	new /obj/effect/temp_visual/ratvar/beam(src)
	realappearance = new /obj/effect/clockwork/overlay/wall(src)
	realappearance.linked = src

/turf/closed/wall/clockwork/Destroy()
	if(realappearance)
		qdel(realappearance)
		realappearance = null
	if(heated)
		var/mob/camera/eminence/E = get_eminence()
		if(E)
			E.superheated_walls--

	return ..()

/turf/closed/wall/clockwork/rcd_vals(mob/user, obj/item/construction/rcd/the_rcd)
	if(heated && the_rcd.canRturf)
		return ..()

/turf/closed/wall/clockwork/rcd_act(mob/user, obj/item/construction/rcd/the_rcd, passed_mode)
	if(heated && the_rcd.canRturf)
		return ..()

/turf/closed/wall/clockwork/try_destroy(obj/item/I, mob/user, turf/T)
	if(!heated)
		return ..()
	if(!istype(I, /obj/item/pickaxe/drill/jackhammer))
		return FALSE
	to_chat(user, "<span class='notice'>You begin to smash though [src]...</span>")
	if(!do_after(user, 7 SECONDS, src))
		return FALSE
	I.play_tool_sound(src)
	visible_message("<span class='warning'>[user] smashes through [src] with [I]!</span>", "<span class='italics'>You hear the grinding of metal.</span>")
	dismantle_wall()
	return TRUE

/turf/closed/wall/clockwork/ReplaceWithLattice()
	..()
	for(var/obj/structure/lattice/L in src)
		L.ratvar_act()

/turf/closed/wall/clockwork/narsie_act()
	..()
	if(istype(src, /turf/closed/wall/clockwork)) //if we haven't changed type
		var/previouscolor = color
		color = "#960000"
		animate(src, color = previouscolor, time = 8)
		addtimer(CALLBACK(src, TYPE_PROC_REF(/atom, update_atom_colour)), 8)

/turf/closed/wall/clockwork/dismantle_wall(devastated=0, explode=0, silent = FALSE)
	if(devastated || explode)
		devastate_wall()
		ScrapeAway()
	else
		if(!silent)
			playsound(src, 'sound/items/welder.ogg', 100, 1)
		var/newgirder = break_wall()
		if(newgirder) //maybe we want a gear!
			transfer_fingerprints_to(newgirder)
		ScrapeAway()

	for(var/obj/O in src) //Eject contents!
		if(istype(O, /obj/structure/sign/poster))
			var/obj/structure/sign/poster/P = O
			P.roll_and_drop(src)
		else
			O.forceMove(src)

/turf/closed/wall/clockwork/devastate_wall()
	for(var/i in 1 to 2)
		new/obj/item/clockwork/alloy_shards/large(src)
	for(var/i in 1 to 2)
		new/obj/item/clockwork/alloy_shards/medium(src)
	for(var/i in 1 to 3)
		new/obj/item/clockwork/alloy_shards/small(src)

/turf/closed/wall/clockwork/attack_hulk(mob/living/user, does_attack_animation = 0)
	..()
	if(heated)
		to_chat(user, "<span class='userdanger'>The wall is searing hot to the touch!</span>")
		user.adjustFireLoss(5)
		playsound(src, 'sound/machines/fryer/deep_fryer_emerge.ogg', 50, TRUE)

/turf/closed/wall/clockwork/mech_melee_attack(obj/vehicle/sealed/mecha/M)
	..()
	if(heated)
		for(var/mob/living/MB in M.occupants)
			to_chat(MB, "<span class='userdanger'>The wall's intense heat completely reflects your [M.name]'s attack!</span>")
		M.take_damage(20, BURN)

/turf/closed/wall/clockwork/proc/turn_up_the_heat()
	if(!heated)
		name = "superheated [name]"
		visible_message("<span class='warning'>[src] sizzles with heat!</span>")
		playsound(src, 'sound/machines/fryer/deep_fryer_emerge.ogg', 50, TRUE)
		heated = TRUE
		hardness = -100 //Lower numbers are tougher, so this makes the wall essentially impervious to smashing
		slicing_duration = 150
		animate(realappearance, color = "#FFC3C3", time = 5)
	else
		name = initial(name)
		visible_message("<span class='notice'>[src] cools down.</span>")
		heated = FALSE
		hardness = initial(hardness)
		slicing_duration = initial(slicing_duration)
		animate(realappearance, color = initial(realappearance.color), time = 25)


/turf/closed/wall/vault
	icon = 'icons/turf/walls.dmi'
	icon_state = "rockvault"

/turf/closed/wall/ice
	icon = 'icons/turf/walls/icedmetal_wall.dmi'
	icon_state = "iced"
	desc = "Стена, покрытая толстым слоем льда."
	canSmoothWith = null
	hardness = 35
	slicing_duration = 150 //welding through the ice+metal
	turf_flags = TURF_FLAGS_DEFAULT | TURF_BULLET_SIZZLE

/turf/closed/wall/rust
	name = "rusted wall"
	desc = "Ржавая металлическая стена."
	icon = 'icons/turf/walls/rusty_wall.dmi'
	hardness = 45

/turf/closed/wall/rust/rust_heretic_act()
	ScrapeAway()

/turf/closed/wall/r_wall/rust
	name = "rusted reinforced wall"
	desc = "Огромный кусок ржавого армированного металла."
	icon = 'icons/turf/walls/rusty_reinforced_wall.dmi'
	hardness = 15

/turf/closed/wall/r_wall/rust/rust_heretic_act()
	if(prob(50))
		return
	ScrapeAway()

/turf/closed/wall/mineral/bronze
	name = "clockwork wall"
	desc = "Огромный кусок бронзы, украшенный шестеренками и винтиками."
	icon = 'icons/turf/walls/clockwork_wall.dmi'
	icon_state = "clockwork_wall"
	sheet_type = /obj/item/stack/sheet/bronze
	sheet_amount = 2
	girder_type = /obj/structure/girder/bronze

/turf/closed/wall/rock
	name = "reinforced rock"
	desc = "У него есть металлические стойки, которые необходимо приварить, прежде чем его можно будет добыть."
	icon = 'modular_citadel/code/modules/festive/red_brick_wall.dmi'
	icon_state = "red_brick"
	base_icon_state = "red_brick"
	sheet_amount = 1
	hardness = 50
	girder_type = null

/turf/closed/wall/rock/porous
	name = "reinforced porous rock"
	desc = "Эта скала наполнена карманами пригодного для дыхания воздуха. Он имеет металлические стойки для защиты от мин."

//yoo RED ROCK RED ROCK

/turf/closed/mineral/asteroid
	name = "iron rock"
	icon_state = "red_brick"
	icon = 'modular_citadel/code/modules/festive/red_brick_wall.dmi'
	smooth_icon = 'modular_citadel/code/modules/festive/red_brick_wall.dmi'
	base_icon_state = "red_brick"
	stops_meteors = TRUE

/turf/closed/mineral/random/stationside/asteroid
	name = "iron rock"
	icon_state = "red_rock"
	icon = 'modular_bluemoon/icons/turf/station_rock.dmi'
	smooth_icon = 'modular_bluemoon/icons/turf/station_rock.dmi'
	base_icon_state = "red_rock"

/turf/closed/mineral/random/stationside/asteroid/porus
	name = "porous iron rock"
	desc = "Эта скала наполнена карманами пригодного для дыхания воздуха."
	baseturfs = /turf/open/floor/plating/asteroid

#define POROUS_STRUTS_MESSAGE_COOLDOWN (2 SECONDS)

/turf/closed/mineral/asteroid/porous
	name = "reinforced porous rock"
	desc = "Порода с карманами воздуха. Металлические распорки не дают её копать, пока их не срежут сваркой."
	baseturfs = /turf/open/floor/plating/asteroid
	/// Распорки держат кирку, бур и КА; взрыв, мех и трамвай ломают породу вместе с ними.
	var/struts = TRUE

/turf/closed/mineral/asteroid/porous/attackby(obj/item/tool, mob/user, params)
	if(!struts)
		return ..()
	if(tool.tool_behaviour == TOOL_MINING)
		if(last_act + POROUS_STRUTS_MESSAGE_COOLDOWN > world.time)
			return
		last_act = world.time
		to_chat(user, span_warning("Распорки не дают копать породу: сначала срежьте их сваркой."))
		return
	if(tool.tool_behaviour != TOOL_WELDER)
		return ..()
	to_chat(user, span_notice("Вы начинаете срезать распорки..."))
	if(!tool.use_tool(src, user, 5 SECONDS, amount = 1, volume = 50) || !struts)
		return
	cut_struts()
	to_chat(user, span_notice("Распорки срезаны, породу можно копать."))

/turf/closed/mineral/asteroid/porous/proc/cut_struts()
	struts = FALSE
	name = "porous rock"
	desc = "Порода с карманами воздуха."

/turf/closed/mineral/asteroid/porous/gets_drilled(user, give_exp = FALSE)
	if(struts && ismob(user))
		to_chat(user, span_warning("Распорки не дают копать породу: сначала срежьте их сваркой."))
		return
	return ..()

#undef POROUS_STRUTS_MESSAGE_COOLDOWN
