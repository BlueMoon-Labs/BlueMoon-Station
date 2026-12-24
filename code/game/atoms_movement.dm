// File for movement procs for atom/movable


////////////////////////////////////////
// Here's where we rewrite how byond handles movement except slightly different
// To be removed on step_ conversion
// All this work to prevent a second bump
/atom/movable/Move(atom/newloc, direct=0, glide_size_override = 0)
	. = FALSE
	if(!newloc || newloc == loc)
		return

	if(!direct)
		direct = get_dir(src, newloc)
	setDir(direct)

	if(!loc.Exit(src, newloc))
		return

	if(!newloc.Enter(src, src.loc))
		return

	if (SEND_SIGNAL(src, COMSIG_MOVABLE_PRE_MOVE, newloc) & COMPONENT_MOVABLE_BLOCK_PRE_MOVE)
		return

	// Past this is the point of no return
	var/atom/oldloc = loc
	var/area/oldarea = get_area(oldloc)
	var/area/newarea = get_area(newloc)
	if((training_origin || (!oldarea && length(GLOB.antag_training_z)) || (oldarea != newarea && (istype(oldarea, /area/antag_training) || istype(newarea, /area/antag_training)))) && !training_move_allowed(newloc))
		return
	loc = newloc
	. = TRUE
	oldloc.Exited(src, newloc)
	if(oldarea != newarea)
		oldarea.Exited(src, newloc)

	if(length(oldloc.contents))
		for(var/atom/movable/thing as anything in oldloc)
			if(thing == src) // Multi tile objects
				continue
			thing.Uncrossed(src)

	newloc.Entered(src, oldloc)
	if(oldarea != newarea)
		newarea.Entered(src, oldloc)

	if(loc && length(loc.contents))
		for(var/atom/movable/thing as anything in loc)
			if(thing == src) // Multi tile objects
				continue
			thing.Crossed(src)

/**
 * meant for movement with zero side effects. only use for objects that are supposed to move "invisibly" (like camera mobs or ghosts)
 * if you want something to move onto a tile with a beartrap or recycler or tripmine or mouse without that object knowing about it at all, use this
 * most of the time you want forceMove()
 */
/atom/movable/proc/abstract_move(atom/new_loc)
	if(ANTAG_TRAINING_MOVE_GATED(src, new_loc) && !training_move_allowed(new_loc))
		return FALSE
	var/atom/old_loc = loc
	var/turf/old_turf = get_turf(old_loc)
	var/turf/new_turf = get_turf(new_loc)
	loc = new_loc
	//Порядок как в doMove(): loc уже новый, слушатели читают get_turf(src).
	if(old_turf && !new_turf)
		onEnteredNullspace(old_turf.z)
	else if(old_turf?.z != new_turf?.z)
		onTransitZ(old_turf?.z, new_turf?.z)
	Moved(old_loc)
	return TRUE

/atom/movable/Move(atom/newloc, direct, glide_size_override = 0)
	var/atom/movable/pullee = pulling
	var/turf/T = loc
	if(!moving_from_pull)
		check_pulling()
	if(!loc || !newloc)
		return FALSE
	var/atom/oldloc = loc
	// forceMove в Entered или Crossed может сбросить флаг до конца вложенного шага.
	var/diagonal_part = moving_diagonally
	//Early override for some cases like diagonal movement
	if(glide_size_override)
		set_glide_size(glide_size_override, FALSE)

	if(loc != newloc)
		if (!(direct & (direct - 1))) //Cardinal move
			. = ..()
		else //Diagonal move, split it into cardinal moves
			moving_diagonally = FIRST_DIAG_STEP
			var/first_step_dir
			// The `&& moving_diagonally` checks are so that a forceMove taking
			// place due to a Crossed, Bumped, etc. call will interrupt
			// the second half of the diagonal movement, or the second attempt
			// at a first half if step() fails because we hit something.
			if (direct & NORTH)
				if (direct & EAST)
					if (step(src, NORTH) && moving_diagonally)
						first_step_dir = NORTH
						moving_diagonally = SECOND_DIAG_STEP
						. = step(src, EAST)
					else if (moving_diagonally && step(src, EAST))
						first_step_dir = EAST
						moving_diagonally = SECOND_DIAG_STEP
						. = step(src, NORTH)
				else if (direct & WEST)
					if (step(src, NORTH) && moving_diagonally)
						first_step_dir = NORTH
						moving_diagonally = SECOND_DIAG_STEP
						. = step(src, WEST)
					else if (moving_diagonally && step(src, WEST))
						first_step_dir = WEST
						moving_diagonally = SECOND_DIAG_STEP
						. = step(src, NORTH)
			else if (direct & SOUTH)
				if (direct & EAST)
					if (step(src, SOUTH) && moving_diagonally)
						first_step_dir = SOUTH
						moving_diagonally = SECOND_DIAG_STEP
						. = step(src, EAST)
					else if (moving_diagonally && step(src, EAST))
						first_step_dir = EAST
						moving_diagonally = SECOND_DIAG_STEP
						. = step(src, SOUTH)
				else if (direct & WEST)
					if (step(src, SOUTH) && moving_diagonally)
						first_step_dir = SOUTH
						moving_diagonally = SECOND_DIAG_STEP
						. = step(src, WEST)
					else if (moving_diagonally && step(src, WEST))
						first_step_dir = WEST
						moving_diagonally = SECOND_DIAG_STEP
						. = step(src, SOUTH)
			if(moving_diagonally == SECOND_DIAG_STEP)
				if(!.)
					setDir(first_step_dir)
				else if (!inertia_moving)
					inertia_next_move = world.time + inertia_move_delay
					newtonian_move(direct)
			moving_diagonally = 0
			if(length(buckled_mobs) && loc != oldloc)
				notify_buckled_movement(oldloc)
			return

	if(!loc || (loc == oldloc && oldloc != newloc))
		last_move = 0
		if(currently_z_moving)
			set_currently_z_moving(FALSE, TRUE)
		return

	setDir(direct)
	if(.)
		Moved(oldloc, direct)
	if(. && pulling && pulling == pullee && pulling != moving_from_pull) //we were pulling a thing and didn't lose it during our move.
		if(pulling.anchored)
			stop_pulling()
		else
			var/pull_dir = get_dir(src, pulling)
			//puller and pullee more than one tile away or in diagonal position
			if(get_dist(src, pulling) > 1 || (moving_diagonally != SECOND_DIAG_STEP && ((pull_dir - 1) & pull_dir)))
				pulling.moving_from_pull = src
				pulling.Move(T, get_dir(pulling, T), glide_size) //the pullee tries to reach our previous position
				pulling.moving_from_pull = null
			check_pulling()


	//glide_size strangely enough can change mid movement animation and update correctly while the animation is playing
	//This means that if you don't override it late like this, it will just be set back by the movement update that's called when you move turfs.
	if(glide_size_override)
		set_glide_size(glide_size_override, FALSE)

	last_move = direct
	if(. && has_buckled_mobs())
		if(!handle_buckled_mob_movement(loc, direct, glide_size_override))
			if(currently_z_moving)
				set_currently_z_moving(FALSE, TRUE)
			return FALSE
		if(!diagonal_part)
			notify_buckled_movement(oldloc)

	// Флаг взводит Enter() у openspace, а роняем уже здесь: падать можно только после состоявшегося шага.
	if(currently_z_moving)
		if(. && loc == newloc)
			var/turf/pitfall = get_turf(src)
			pitfall?.zFall(src, falling_from_move = TRUE)
		else
			set_currently_z_moving(FALSE, TRUE)

// Moved() пассажира приходит на каждую половину диагонали. Здесь уже известен итог шага.
/atom/movable/proc/notify_buckled_movement(atom/old_loc)
	SHOULD_CALL_PARENT(TRUE)
	for(var/mob/living/passenger as anything in buckled_mobs)
		SEND_SIGNAL(passenger, COMSIG_MOB_BUCKLED_MOVED, old_loc)

/atom/movable/proc/handle_buckled_mob_movement(newloc, direct, glide_size_override)
	for(var/mob/living/buckled_mob as anything in buckled_mobs)
		if(!buckled_mob.Move(newloc, direct, glide_size_override))
			forceMove(buckled_mob.loc)
			last_move = buckled_mob.last_move
			inertia_dir = last_move
			buckled_mob.inertia_dir = last_move
			return FALSE
	return TRUE

//Called after a successful Move(). By this point, we've already moved
/atom/movable/proc/Moved(atom/OldLoc, Dir, Forced = FALSE)
	SHOULD_CALL_PARENT(TRUE)
	if(plane_offset_stale && isturf(loc))
		update_plane_offset(null, loc.z)
	if(SSreplay?.recording)
		SSreplay.capture(src, defer_sprite = TRUE)
		SSreplay.record_step(src, Forced)
	SEND_SIGNAL(src, COMSIG_MOVABLE_MOVED, OldLoc, Dir, Forced)

	//спатиал-грид: перекладываем содержимое наших каналов при пересечении
	//границы ячеек (для большинства movables это одна null-проверка ключа)
	if(HAS_SPATIAL_GRID_CONTENTS(src))
		var/turf/old_turf = get_turf(OldLoc)
		var/turf/new_turf = get_turf(src)
		if(old_turf && new_turf && (old_turf.z != new_turf.z \
			|| GET_SPATIAL_INDEX(old_turf.x) != GET_SPATIAL_INDEX(new_turf.x) \
			|| GET_SPATIAL_INDEX(old_turf.y) != GET_SPATIAL_INDEX(new_turf.y)))
			SSspatial_grid.exit_cell(src, old_turf)
			SSspatial_grid.enter_cell(src, new_turf)
		else if(old_turf && !new_turf)
			SSspatial_grid.exit_cell(src, old_turf)
		else if(new_turf && !old_turf)
			SSspatial_grid.enter_cell(src, new_turf)
	// Diagonal intents are split into two cardinals inside Move(); the second half lands here.
	if (!inertia_moving && !HAS_TRAIT(src, TRAIT_HYPERSPACED))
		inertia_next_move = world.time + inertia_move_delay
		newtonian_move(Dir)
	return TRUE

// Make sure you know what you're doing if you call this, this is intended to only be called by byond directly.
// You probably want CanPass()
/atom/movable/Cross(atom/movable/AM)
	. = TRUE
	SEND_SIGNAL(src, COMSIG_MOVABLE_CROSS, AM)
	return CanPass(AM, AM.loc, TRUE)

//oldloc = old location on atom, inserted when forceMove is called and ONLY when forceMove is called!
/atom/movable/Crossed(atom/movable/AM, oldloc)
	// SHOULD_CALL_PARENT(TRUE)
	. = ..()
	SEND_SIGNAL(src, COMSIG_MOVABLE_CROSSED, AM)

/**
 * Спрашивают, когда что-то СОБИРАЕТСЯ покинуть турф, на котором мы стоим -
 * вернуть FALSE значит не пустить. Так работают бордюрные объекты: боковое окно
 * или перила пропускают во все стороны, кроме своей.
 *
 * Зовётся только из [/turf/Exit] и только для атомов с `blocks_exit_checks`.
 * Нативный проход BYOND по contents отключён (см. [/atom/Exit]), потому что он
 * дёргал этот прок на КАЖДОМ атоме в турфе при каждом шаге - 553k вызовов за 78
 * секунд раунда 9800, притом что запретить выход не могло почти ничто.
 *
 * Поэтому переопределение Uncross() на типе, у которого `blocks_exit_checks`
 * выключен (любой /mob, любой /obj/item), НЕ РАБОТАЕТ - оно просто не будет
 * вызвано. Нужен запрет выхода на таком типе - вешай COMSIG_ATOM_EXIT через
 * /datum/element/connect_loc, это дешевле и не требует обхода contents.
 */
/atom/movable/Uncross(atom/movable/AM, atom/newloc)
	. = ..()
	if(SEND_SIGNAL(src, COMSIG_MOVABLE_UNCROSS, AM) & COMPONENT_MOVABLE_BLOCK_UNCROSS)
		return FALSE
	if(isturf(newloc) && !CheckExit(AM, newloc))
		return FALSE

/atom/movable/Uncrossed(atom/movable/AM)
	SEND_SIGNAL(src, COMSIG_MOVABLE_UNCROSSED, AM)

/atom/movable/Bump(atom/A)
	if(!A)
		CRASH("Bump was called with no argument.")
	SEND_SIGNAL(src, COMSIG_MOVABLE_BUMP, A)
	. = ..()
	if(!QDELETED(throwing))
		throwing.finalize(hit = TRUE, target = A)
		. = TRUE
		if(QDELETED(A))
			return
	A.Bumped(src)

/atom/movable/proc/onTransitZ(old_z,new_z)
	SEND_SIGNAL(src, COMSIG_MOVABLE_Z_CHANGED, old_z, new_z)
	// A listener (stationloving) can move us to another z; that nested call already set planes for the final z.
	var/turf/current_turf = get_turf(src)
	if(new_z && current_turf?.z != new_z)
		return
	if(SSmapping.max_plane_offset)
		//Вещи в руках, в рюкзаке и органы на карте не рисуются, а пересчёт их оверлеев - основная цена смены этажа.
		var/atom/movable/holder = loc
		if(isturf(loc) || ismob(src) || (ismovable(holder) && (src in holder.vis_contents)))
			update_plane_offset(old_z, new_z)
		else if(!plane_offset_stale && (old_z ? GET_Z_PLANE_OFFSET(old_z) : 0) != (new_z ? GET_Z_PLANE_OFFSET(new_z) : 0))
			plane_offset_stale = TRUE
	if(hud_memberships)
		update_hud_z_group(new_z)
	for (var/atom/movable/AM as anything in src) // Notify contents of Z-transition. This can be overridden IF we know the items contents do not care.
		AM.onTransitZ(old_z,new_z)

///Separate from COMSIG_MOVABLE_Z_CHANGED: its older listeners do not all accept a null destination.
/atom/movable/proc/onEnteredNullspace(old_z)
	SEND_SIGNAL(src, COMSIG_MOVABLE_ENTERED_NULLSPACE, old_z, null)
	if(hud_memberships)
		update_hud_z_group(null)
	for(var/atom/movable/movable_content as anything in src)
		movable_content.onEnteredNullspace(old_z)

///Proc to modify the movement_type and hook behavior associated with it changing.
/atom/movable/proc/setMovetype(newval)
	if(movement_type == newval)
		return
	. = movement_type
	movement_type = newval

///////////// FORCED MOVEMENT /////////////

/atom/movable/proc/forceMove(atom/destination)
	. = FALSE
	if(destination == null) //destination destroyed due to explosion
		return

	if(destination)
		. = doMove(destination)
	else
		CRASH("No valid destination passed into forceMove")

/atom/movable/proc/moveToNullspace()
	return doMove(null)

/atom/movable/proc/doMove(atom/destination)
	. = FALSE
	if(ANTAG_TRAINING_MOVE_GATED(src, destination) && !training_move_allowed(destination))
		return
	if(destination)
		// Возврат qdel-нутого мувера в мир = вечный пин ссылкой из contents турфа
		// (класс "post-qdel forceMove" по уликам warnfail раунда 9746: обсерверы,
		// оффхенды). Отказываем и именуем виновника - стек тут синхронный.
		if(QDELETED(src))
			stack_trace("doMove qdel-нутого [type] в [destination] ([destination.type])")
			return
		//Внутри вертикальной группы захват не рвём: разрыв решает ZMOVE_CHECK_PULLEDBY, когда переедут все.
		if(pulledby && !currently_z_moving)
			pulledby.stop_pulling()
		var/atom/oldloc = loc
		var/same_loc = oldloc == destination
		var/area/old_area = get_area(oldloc)
		var/area/destarea = get_area(destination)

		loc = destination
		moving_diagonally = 0

		if(!same_loc)
			if(oldloc)
				oldloc.Exited(src, destination)
				if(old_area && old_area != destarea)
					old_area.Exited(src, destination)
			if(oldloc && length(oldloc.contents))
				for(var/atom/movable/AM as anything in oldloc)
					AM.Uncrossed(src)
			var/turf/oldturf = get_turf(oldloc)
			var/turf/destturf = get_turf(destination)
			var/old_z = (oldturf ? oldturf.z : null)
			var/dest_z = (destturf ? destturf.z : null)
			if (old_z != dest_z)
				onTransitZ(old_z, dest_z)
			destination.Entered(src, oldloc)
			if(destarea && old_area != destarea)
				destarea.Entered(src, oldloc)

			if(length(destination.contents))
				for(var/atom/movable/AM as anything in destination)
					if(AM == src)
						continue
					AM.Crossed(src, oldloc)

		Moved(oldloc, NONE, TRUE)
		. = TRUE

	//If no destination, move the atom into nullspace (don't do this unless you know what you're doing)
	else
		. = TRUE
		if (loc)
			var/atom/oldloc = loc
			var/turf/old_turf = get_turf(oldloc)
			var/area/old_area = get_area(oldloc)
			//эта ветка не зовёт Moved(), поэтому спатиал-грид чистим сами:
			//иначе уход в nullspace оставит вечную ссылку в старой ячейке,
			//а возврат зарегистрирует вторую (см. Moved в этом файле)
			if(HAS_SPATIAL_GRID_CONTENTS(src))
				var/turf/old_grid_turf = get_turf(oldloc)
				if(old_grid_turf)
					SSspatial_grid.exit_cell(src, old_grid_turf)
			oldloc.Exited(src, null)
			if(old_area)
				old_area.Exited(src, null)
			loc = null
			if(SSreplay?.recording && !QDELETED(src))
				SSreplay.forget(src)
			if(old_turf)
				onEnteredNullspace(old_turf.z)

/**
 * Called whenever an object moves and by mobs when they attempt to move themselves through space
 * And when an object or action applies a force on src, see [newtonian_move][/atom/movable/proc/newtonian_move]
 *
  * return FALSE to have src start/keep drifting in a no-grav area and 1 to stop/not start drifting
  *
  * Mobs should return TRUE if they should be able to move of their own volition, see [/client/proc/Move]
  *
  * Arguments:
  * * movement_dir - 0 when stopping or any dir when trying to move
  */
/atom/movable/proc/Process_Spacemove(movement_dir = 0)
	if(has_gravity(src))
		return TRUE

	if(pulledby && (pulledby.pulledby != src || moving_from_pull))
		return TRUE

	if(throwing)
		return TRUE

	if(!isturf(loc))
		return TRUE

	var/turf/T = get_turf(src)
	if(length(T.contents) && (locate(/obj/structure/lattice) in T))
		return TRUE
	for(var/dir in GLOB.alldirs)
		var/turf/adj = get_step(T, dir)
		if(adj && length(adj.contents) && (locate(/obj/structure/lattice) in adj))
			return TRUE

	return FALSE

/// Only moves the object if it's under no gravity
/atom/movable/proc/newtonian_move(direction)
	if(!isturf(loc) || Process_Spacemove(0))
		inertia_dir = 0
		return FALSE

	inertia_dir = direction
	if(!direction)
		return TRUE
	// Дрейф наследует текущую цену шага носителя: выбегание в космос на бегу
	// не должно сбрасывать темп до дефолтных 5 дс на тайл. Пока есть опора,
	// сюда не доходим вовсе (ранний bail выше), так что ходьба по полу не трогает var.
	if(ismob(src))
		var/mob/drift_mob = src
		inertia_move_delay = max(drift_mob.movement_step_cost(FALSE), world.tick_lag)
	// Свежий дрейф не ждёт полный шаговый интервал: Moved() уже положил нам
	// кулдаун +inertia_move_delay, и без сброса вход в полёт подвисал бы.
	if(!(src in SSspacedrift.processing))
		inertia_next_move = world.time
	inertia_last_loc = loc
	SSspacedrift.processing[src] = src
	return TRUE
