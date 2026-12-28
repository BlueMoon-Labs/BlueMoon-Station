/mob/living
	/// UP или DOWN, пока моб смотрит на соседний этаж.
	var/looking_vertically = NONE
	/// Глаз клиента на соседнем этаже. Держатель, а не турф, чтобы взгляд скользил вслед за мобом.
	var/obj/effect/abstract/looking_holder/looking_holder

/obj/effect/abstract/looking_holder
	// Иначе openspace после создания роняет глаз обратно к стрелку.
	anchored = TRUE
	invisibility = INVISIBILITY_ABSTRACT
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/look_direction
	/// Атом на турфе, за которым едет взгляд: сам моб или то, внутри чего он сидит.
	var/atom/movable/container
	var/mob/living/owner

/obj/effect/abstract/looking_holder/Initialize(mapload, mob/living/looker, direction)
	. = ..()
	if(!istype(looker))
		return INITIALIZE_HINT_QDEL
	owner = looker
	look_direction = direction
	RegisterSignal(owner, COMSIG_PARENT_QDELETING, PROC_REF(on_owner_qdeleting))
	RegisterSignal(owner, COMSIG_MOB_RESET_PERSPECTIVE, PROC_REF(on_owner_reset_perspective))
	update_container()

/obj/effect/abstract/looking_holder/Destroy(force)
	owner = null
	container = null
	return ..()

/obj/effect/abstract/looking_holder/proc/update_container()
	SIGNAL_HANDLER
	var/atom/movable/new_container = get_atom_on_turf(owner)
	if(new_container == container)
		return
	if(container)
		UnregisterSignal(container, COMSIG_MOVABLE_MOVED)
	if(container != owner)
		UnregisterSignal(owner, COMSIG_MOVABLE_MOVED)
	container = new_container
	RegisterSignal(container, COMSIG_MOVABLE_MOVED, PROC_REF(mirror_move))
	if(container != owner)
		RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(update_container))

/obj/effect/abstract/looking_holder/proc/mirror_move(datum/source)
	SIGNAL_HANDLER
	if(!isturf(owner.loc))
		update_container()
	set_glide_size(container.glide_size)
	var/turf/looking_turf = owner.get_looking_turf(look_direction, silent = TRUE)
	if(!looking_turf)
		owner.end_look()
		return
	abstract_move(looking_turf)

/obj/effect/abstract/looking_holder/proc/on_owner_qdeleting(datum/source)
	SIGNAL_HANDLER
	owner.end_look(reset_view = FALSE)

/// Камера, шкаф или forceMove() забрали глаз - взгляд кончился, но вид не трогаем.
/obj/effect/abstract/looking_holder/proc/on_owner_reset_perspective(datum/source, atom/new_eye)
	SIGNAL_HANDLER
	if(new_eye != src)
		owner.end_look(reset_view = FALSE)

/mob/living/proc/can_look_vertically()
	if(next_move > world.time)
		return FALSE
	if(incapacitated(ignore_restraints = TRUE))
		return FALSE
	return TRUE

/// Переводит глаз на соседний этаж. Повторный вызов в другую сторону только возвращает взгляд.
/mob/living/proc/look_vertically(direction, silent = FALSE)
	if(looking_vertically == direction)
		return FALSE
	if(looking_vertically)
		end_look()
		return FALSE
	if(!can_look_vertically())
		return FALSE
	var/turf/looking_turf = get_looking_turf(direction, silent)
	if(!looking_turf)
		return FALSE
	changeNext_move(CLICK_CD_LOOK_UP)
	looking_vertically = direction
	looking_holder = new(looking_turf, src, direction)
	reset_perspective(looking_holder)
	return TRUE

/mob/living/proc/end_look(reset_view = TRUE)
	if(!looking_vertically)
		return
	looking_vertically = NONE
	QDEL_NULL(looking_holder)
	if(reset_view)
		reset_perspective()

// Сначала пробуем свою клетку и направление взгляда, затем открытые края по сторонам и диагоналям.
/mob/living/proc/get_looking_turf(direction, silent = FALSE)
	var/turf/origin = get_turf(src)
	if(!origin)
		return null
	var/turf/other_level = get_step_multiz(origin, direction)
	if(!other_level)
		if(!silent)
			to_chat(src, span_warning((direction == UP ? "Выше этажей нет." : "Ниже этажей нет.")))
		return null
	if(can_see_through_edge(origin, other_level, direction))
		return other_level
	var/turf/front = get_step(other_level, dir)
	if(can_see_through_edge(get_step(origin, dir), front, direction))
		return front
	for(var/side in GLOB.alldirs)
		if(side == dir)
			continue
		var/turf/neighbour = get_step(other_level, side)
		if(can_see_through_edge(get_step(origin, side), neighbour, direction))
			return neighbour
	if(!silent)
		to_chat(src, span_warning((direction == UP ? "Рядом нет открытого прохода наверх." : "Рядом нет открытого прохода вниз.")))
	return null

// Проём над сплошной стеной и диагональ за закрытым углом не подходят для взгляда.
/mob/living/proc/can_see_through_edge(turf/entry, turf/exit_turf, direction)
	if(!entry || !exit_turf || entry.density || exit_turf.density)
		return FALSE
	var/turf/opening = direction == UP ? exit_turf : entry
	return opening.shows_level_below() && entry.Adjacent(src)

/mob/living/proc/toggle_look_vertically(direction)
	if(looking_vertically)
		end_look()
		to_chat(src, span_notice("Вы снова смотрите прямо перед собой."))
		return
	if(look_vertically(direction))
		to_chat(src, span_notice((direction == UP ? "Вы смотрите на этаж выше." : "Вы смотрите на этаж ниже.")))

/mob/living/verb/lookup()
	set name = "Look Up"
	set category = "IC.Z Layer Move"

	toggle_look_vertically(UP)

/mob/living/verb/lookdown()
	set name = "Look Down"
	set category = "IC.Z Layer Move"

	toggle_look_vertically(DOWN)
