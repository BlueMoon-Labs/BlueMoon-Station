/// Диагональный шаг Move делит на два прямых через соседние клетки: опора нужна под обеими, иначе цель провалится или сгорит по пути.
/proc/heretic_diagonal_step_safe(turf/here, direction)
	if(!ISDIAGONALDIR(direction))
		return TRUE
	var/turf/vertical = get_step(here, direction & (NORTH|SOUTH))
	var/turf/horizontal = get_step(here, direction & (EAST|WEST))
	return !isgroundlessturf(vertical) && !isgroundlessturf(horizontal)

/// Что на клетке ранит вошедшего, хотя пройти по ней можно: огонь, поле сдерживания, мина, взведённая ловушка. Имя в родительном падеже или null.
/proc/heretic_tile_hazard(turf/spot, mob/living/walker)
	if(!spot)
		return null
	for(var/atom/movable/thing as anything in spot)
		if(istype(thing, /obj/effect/hotspot))
			return "огня"
		if(istype(thing, /obj/machinery/field/containment))
			return "силового поля"
		if(istype(thing, /obj/machinery/field/generator))
			var/obj/machinery/field/generator/generator = thing
			if(length(generator.fields))
				return "силового поля"
		if(istype(thing, /obj/effect/mine))
			var/obj/effect/mine/mine = thing
			if(!mine.triggered)
				return "мины"
		else if(istype(thing, /obj/item/restraints/legcuffs/beartrap))
			var/obj/item/restraints/legcuffs/beartrap/snare = thing
			if(snare.armed)
				return "капкана"
		else if(istype(thing, /obj/structure/trap) && !istype(thing, /obj/structure/trap/eldritch))
			var/obj/structure/trap/trap = thing
			if(trap.charges > 0 && trap.last_trigger + trap.time_between_triggers <= world.time && !(walker?.mind && (walker.mind in trap.immune_minds)))
				return HERETIC_HIDDEN_HAZARD
	return null

/// Опасность на пути насильного шага чужого тела: на клетке шага и на обеих угловых клетках диагонали, через которые Move проводит тело. Из опасной клетки выйти можно куда угодно.
/proc/heretic_step_hazard(turf/here, turf/next, direction, mob/living/walker)
	if(heretic_tile_hazard(here, walker))
		return null
	. = heretic_tile_hazard(next, walker)
	if(. || !here || !ISDIAGONALDIR(direction))
		return
	return heretic_tile_hazard(get_step(here, direction & (NORTH|SOUTH)), walker) || heretic_tile_hazard(get_step(here, direction & (EAST|WEST)), walker)
