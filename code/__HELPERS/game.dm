//supposedly the fastest way to do this according to https://gist.github.com/Giacom/be635398926bb463b42a
#define RANGE_TURFS(RADIUS, CENTER) \
	block( \
		locate(max(CENTER.x-(RADIUS),1),          max(CENTER.y-(RADIUS),1),          CENTER.z), \
		locate(min(CENTER.x+(RADIUS),world.maxx), min(CENTER.y+(RADIUS),world.maxy), CENTER.z) \
	)

/// Returns either the error landmark or the location of the room. Needless to say, if this is used, it means things have gone awry.
#define GET_ERROR_ROOM ((locate(/obj/effect/landmark/error) in GLOB.landmarks_list) || locate(4,4,1))

#define Z_TURFS(ZLEVEL) block(locate(1,1,ZLEVEL), locate(world.maxx, world.maxy, ZLEVEL))
#define CULT_POLL_WAIT 2400

/proc/get_area_name(atom/X, format_text = FALSE, get_base_area = FALSE)
	var/area/A = get_base_area ? get_base_area(X) : get_area(X)
	if(!A)
		return null
	var/name = A.name
	if(!name)
		return ""
	return format_text ? format_text(name) : name

/proc/get_areas_in_range(dist=0, atom/center=usr)
	if(!dist)
		var/turf/T = get_turf(center)
		return T ? list(T.loc) : list()
	if(!center)
		return list()

	var/list/turfs = RANGE_TURFS(dist, center)
	var/list/areas = list()
	for(var/V in turfs)
		var/turf/T = V
		areas |= T.loc
	return areas

/proc/get_adjacent_areas(atom/center)
	. = list(get_area(get_ranged_target_turf(center, NORTH, 1)),
			get_area(get_ranged_target_turf(center, SOUTH, 1)),
			get_area(get_ranged_target_turf(center, EAST, 1)),
			get_area(get_ranged_target_turf(center, WEST, 1)))
	listclearnulls(.)

/proc/get_open_turf_in_dir(atom/center, dir)
	var/turf/open/T = get_ranged_target_turf(center, dir, 1)
	if(istype(T))
		return T

/proc/get_adjacent_open_turfs(atom/center)
	. = list(get_open_turf_in_dir(center, NORTH),
			get_open_turf_in_dir(center, SOUTH),
			get_open_turf_in_dir(center, EAST),
			get_open_turf_in_dir(center, WEST))
	listclearnulls(.)

/proc/get_adjacent_open_areas(atom/center)
	. = list()
	var/list/adjacent_turfs = get_adjacent_open_turfs(center)
	for(var/I in adjacent_turfs)
		. |= get_area(I)

/**
 * Get a bounding box of a list of atoms.
 *
 * Arguments:
 * - atoms - List of atoms. Can accept output of view() and range() procs.
 *
 * Returns: list(x1, y1, x2, y2)
 */
/proc/get_bbox_of_atoms(list/atoms)
	var/list/list_x = list()
	var/list/list_y = list()
	for(var/_a in atoms)
		var/atom/a = _a
		list_x += a.x
		list_y += a.y
	return list(
		min(list_x),
		min(list_y),
		max(list_x),
		max(list_y))

// Like view but bypasses luminosity check

/proc/get_hear(range, atom/source)

	var/lum = source.luminosity
	source.luminosity = 6

	var/list/heard = view(range, source)
	source.luminosity = lum

	return heard

/**
 * Ассоц-набор турфов в view(5) от турфа источника речи, без учёта освещения.
 *
 * Однословный кэш на тик: все слушатели одного сообщения обрабатываются
 * синхронно подряд, поэтому первый вызов платит за view(), остальные читают
 * готовый набор. Раньше compose_message() гонял view(5) на КАЖДОГО слушателя.
 * Направление проверки перевёрнуто (view от источника, а не от слушателя) -
 * для турф-центров view симметричен с точностью до углов, а тут только
 * косметика размера текста.
 */
/proc/get_speech_visible_turfs(turf/sourceturf)
	var/static/turf/cached_source
	var/static/cached_time = -1
	var/static/list/cached_turfs

	if(cached_source == sourceturf && cached_time == world.time)
		return cached_turfs

	cached_source = sourceturf
	cached_time = world.time
	cached_turfs = list()

	var/lum = sourceturf.luminosity
	sourceturf.luminosity = 6
	for(var/turf/visible_turf in view(5, sourceturf))
		cached_turfs[visible_turf] = TRUE
	sourceturf.luminosity = lum

	return cached_turfs

/proc/alone_in_area(area/the_area, mob/must_be_alone, check_type = /mob/living/carbon)
	var/area/our_area = get_area(the_area)
	for(var/C in GLOB.alive_mob_list)
		if(!istype(C, check_type))
			continue
		if(C == must_be_alone)
			continue
		if(our_area == get_area(C))
			return FALSE
	return TRUE

//We used to use linear regression to approximate the answer, but Mloc realized this was actually faster.
//And lo and behold, it is, and it's more accurate to boot.
/proc/cheap_hypotenuse(Ax,Ay,Bx,By)
	return sqrt(abs(Ax - Bx)**2 + abs(Ay - By)**2) //A squared + B squared = C squared

/proc/circlerange(center=usr,radius=3)

	var/turf/centerturf = get_turf(center)
	var/list/turfs = new/list()
	var/rsq = radius * (radius+0.5)

	for(var/atom/T in range(radius, centerturf))
		var/dx = T.x - centerturf.x
		var/dy = T.y - centerturf.y
		if(dx*dx + dy*dy <= rsq)
			turfs += T

	//turfs += centerturf
	return turfs

/proc/circleview(center=usr,radius=3)

	var/turf/centerturf = get_turf(center)
	var/list/atoms = new/list()
	var/rsq = radius * (radius+0.5)

	for(var/atom/A in view(radius, centerturf))
		var/dx = A.x - centerturf.x
		var/dy = A.y - centerturf.y
		if(dx*dx + dy*dy <= rsq)
			atoms += A

	//turfs += centerturf
	return atoms

/proc/get_dist_euclidian(atom/Loc1 as turf|mob|obj,atom/Loc2 as turf|mob|obj)
	var/dx = Loc1.x - Loc2.x
	var/dy = Loc1.y - Loc2.y

	var/dist = sqrt(dx**2 + dy**2)

	return dist

/proc/circlerangeturfs(center=usr,radius=3)

	var/turf/centerturf = get_turf(center)
	var/list/turfs = new/list()
	var/rsq = radius * (radius+0.5)

	for(var/turf/T in range(radius, centerturf))
		var/dx = T.x - centerturf.x
		var/dy = T.y - centerturf.y
		if(dx*dx + dy*dy <= rsq)
			turfs += T
	return turfs

/proc/circleviewturfs(center=usr,radius=3)		//Is there even a diffrence between this proc and circlerangeturfs()?

	var/turf/centerturf = get_turf(center)
	var/list/turfs = new/list()
	var/rsq = radius * (radius+0.5)

	for(var/turf/T in view(radius, centerturf))
		var/dx = T.x - centerturf.x
		var/dy = T.y - centerturf.y
		if(dx*dx + dy*dy <= rsq)
			turfs += T
	return turfs

/** recursive_organ_check
  * inputs: O (object to start with)
  * outputs:
  * description: A pseudo-recursive loop based off of the recursive mob check, this check looks for any organs held
  *				 within 'O', toggling their frozen flag. This check excludes items held within other safe organ
  *				 storage units, so that only the lowest level of container dictates whether we do or don't decompose
  */
/proc/recursive_organ_check(atom/O)

	var/list/processing_list = list(O)
	var/list/processed_list = list()
	var/index = 1
	var/obj/item/organ/found_organ

	while(index <= length(processing_list))

		var/atom/A = processing_list[index]

		if(istype(A, /obj/item/organ))
			found_organ = A
			found_organ.organ_flags ^= ORGAN_FROZEN

		else if(istype(A, /mob/living/carbon))
			var/mob/living/carbon/Q = A
			for(var/organ in Q.internal_organs)
				found_organ = organ
				found_organ.organ_flags ^= ORGAN_FROZEN

		for(var/atom/B in A)	//objects held within other objects are added to the processing list, unless that object is something that can hold organs safely
			if(!processed_list[B] && !istype(B, /obj/structure/closet/crate/freezer) && !istype(B, /obj/structure/closet/secure_closet/freezer))
				processing_list+= B

		index++
		processed_list[A] = A

	return


// Better recursive loop, technically sort of not actually recursive cause that shit is stupid, enjoy.
//No need for a recursive limit either
/proc/recursive_mob_check(atom/O,client_check=1,sight_check=1,include_radio=1)

	var/list/processing_list = list(O)
	var/list/processed_list = list()
	var/list/found_mobs = list()

	while(processing_list.len)

		var/atom/A = processing_list[1]
		var/passed = 0

		if(ismob(A))
			var/mob/A_tmp = A
			passed=1

			if(client_check && !A_tmp.client)
				passed=0

			if(sight_check && !isInSight(A_tmp, O))
				passed=0

		else if(include_radio && istype(A, /obj/item/radio))
			passed=1

			if(sight_check && !isInSight(A, O))
				passed=0

		if(passed)
			found_mobs |= A

		for(var/atom/B in A)
			if(!processed_list[B])
				processing_list |= B

		processing_list.Cut(1, 2)
		processed_list[A] = A

	return found_mobs

/**
 * Все слышащие movables в видимости от турфа source (без учёта освещения).
 *
 * Кандидаты берутся из канала contents_type спатиал-грида (по умолчанию
 * HEARING; playsound передаёт CLIENTS), затем на их турфы расставляются
 * /mob/oranges_ear и один hearers() фильтрует по линии видимости только
 * мобов-ушей вместо перебора всего содержимого view(): см. комментарий
 * в oranges_ear.dm.
 */
/proc/get_hearers_in_view(R, atom/source, contents_type = SPATIAL_GRID_CONTENTS_TYPE_HEARING, include_relays = TRUE)
	var/turf/T = get_turf(source)
	. = list()
	if(!T)
		return

	var/list/protean_hearers
	if(contents_type == SPATIAL_GRID_CONTENTS_TYPE_HEARING)
		for(var/mob/living/listener in GLOB.protean_listeners)
			if(QDELETED(listener))
				continue
			var/turf/listener_turf = get_turf(listener)
			if(listener_turf?.z == T.z && get_dist(listener_turf, T) <= R)
				LAZYADD(protean_hearers, listener)
	if(!SSspatial_grid.initialized)
		return legacy_get_hearers_in_view(R, T, protean_hearers, include_relays)

	if(R <= 0) //только турф источника
		if(length(protean_hearers))
			. |= protean_hearers
		for(var/atom/movable/target as anything in T)
			var/list/hearables_from_this_atom = target.important_recursive_contents?[contents_type]
			if(hearables_from_this_atom)
				. += hearables_from_this_atom
	else
		var/list/hearables_from_grid = SSspatial_grid.orthogonal_range_search(T, contents_type, R)
		if(length(protean_hearers))
			hearables_from_grid |= protean_hearers
		if(!length(hearables_from_grid))
			return

		var/list/assigned_oranges_ears = SSspatial_grid.assign_oranges_ears(hearables_from_grid)

		//тот же примитив видимости, что у старого пути (view + подсветка):
		//типизация по /mob заставляет view() обходить только мобовый связный
		//список контентов турфов - в этом и есть выигрыш ушей
		var/lum = T.luminosity
		T.luminosity = 6
		for(var/mob/oranges_ear/ear in view(R, T))
			. += ear.references
		T.luminosity = lum

		for(var/mob/oranges_ear/remaining_ear as anything in assigned_oranges_ears)
			remaining_ear.unassign()

	if(contents_type != SPATIAL_GRID_CONTENTS_TYPE_HEARING || !include_relays)
		return

	//сигнал сохраняем: дуллахан слышит телом через голову и т.п.
	//итерируем снапшот - обработчики дописывают слушателей в выходной список
	var/list/found_hearers = .
	for(var/atom/movable/hearer as anything in found_hearers.Copy())
		//харддел слушателя внутри контейнера оставляет null в
		//important_recursive_contents - не рантаймим и не отдаём его дальше
		if(isnull(hearer))
			found_hearers -= null
			continue
		SEND_SIGNAL(hearer, COMSIG_ATOM_HEARER_IN_VIEW, null, found_hearers)

///старый BFS-обход view(); нужен только до инициализации спатиал-грида
/proc/legacy_get_hearers_in_view(R, turf/T, list/extra_hearers, include_relays = TRUE)
	. = list()
	var/list/processing = list()
	var/list/visible_atoms
	if(R == 0)
		visible_atoms = list(T)
		processing += T.contents
	else
		var/lum = T.luminosity
		T.luminosity = 6
		visible_atoms = view(R, T)
		for(var/atom/movable/AM in visible_atoms)
			processing.Add(AM)
		T.luminosity = lum
	var/i = 0
	var/lim = length(processing)
	while(i < lim)
		var/atom/A = processing[++i]
		if(A.flags_1 & HEAR_1)
			. += A
			if(include_relays)
				SEND_SIGNAL(A, COMSIG_ATOM_HEARER_IN_VIEW, processing, .)
		if(length(A.contents))
			processing += A.contents
			lim = length(processing)
	for(var/atom/movable/listener as anything in extra_hearers)
		if(QDELETED(listener) || !(get_turf(listener) in visible_atoms) || (listener in .))
			continue
		. |= listener
		if(include_relays)
			SEND_SIGNAL(listener, COMSIG_ATOM_HEARER_IN_VIEW, processing, .)

/**
 * То же, что get_hearers_in_view, но без учёта видимости: чистый радиус.
 * С гридом это выборка ячеек плюс фильтр дистанции, без view() вообще.
 */
/proc/get_hearers_in_range(R, atom/source)
	var/turf/T = get_turf(source)
	. = list()
	if(!T)
		return

	if(SSspatial_grid.initialized)
		if(R <= 0) //только турф источника
			for(var/atom/movable/target as anything in T)
				var/list/hearables_from_this_atom = target.important_recursive_contents?[RECURSIVE_CONTENTS_HEARING_SENSITIVE]
				if(hearables_from_this_atom)
					. += hearables_from_this_atom
		else
			for(var/atom/movable/hearable as anything in SSspatial_grid.orthogonal_range_search(T, SPATIAL_GRID_CONTENTS_TYPE_HEARING, R))
				if(get_dist(T, hearable) <= R)
					. += hearable

		var/list/found_hearers = .
		for(var/atom/movable/hearer as anything in found_hearers.Copy())
			SEND_SIGNAL(hearer, COMSIG_ATOM_HEARER_IN_VIEW, null, found_hearers)
		return

	//фолбэк до инита грида
	var/list/processing = range(R, source)
	var/i = 0
	while(i < length(processing))
		var/atom/A = processing[++i]
		if(A.flags_1 & HEAR_1)
			. += A
			SEND_SIGNAL(A, COMSIG_ATOM_HEARER_IN_VIEW, processing, .)
		processing += A.contents

//viewers() but with a signal, for blacklisting.
/proc/fov_viewers(depth = world.view, atom/center)
	if(!center)
		return
	. = viewers(depth, center)
	for(var/k in .)
		var/mob/M = k
		SEND_SIGNAL(M, COMSIG_MOB_FOV_VIEWER, center, depth, .)

#define SIGNV(X) ((X<0)?-1:1)

/proc/inLineOfSight(X1,Y1,X2,Y2,Z=1,PX1=16.5,PY1=16.5,PX2=16.5,PY2=16.5)
	var/turf/T
	if(X1==X2)
		if(Y1==Y2)
			return TRUE //Light cannot be blocked on same tile
		else
			var/s = SIGN(Y2-Y1)
			Y1+=s
			while(Y1!=Y2)
				T=locate(X1,Y1,Z)
				if(T.opacity)
					return FALSE
				Y1+=s
	else
		var/m=(32*(Y2-Y1)+(PY2-PY1))/(32*(X2-X1)+(PX2-PX1))
		var/b=(Y1+PY1/32-0.015625)-m*(X1+PX1/32-0.015625) //In tiles
		var/signX = SIGN(X2-X1)
		var/signY = SIGN(Y2-Y1)
		if(X1<X2)
			b+=m
		while(X1!=X2 || Y1!=Y2)
			if(round(m*X1+b-Y1))
				Y1+=signY //Line exits tile vertically
			else
				X1+=signX //Line exits tile horizontally
			T=locate(X1,Y1,Z)
			if(T.opacity)
				return FALSE
	return TRUE
#undef SIGNV


/proc/isInSight(atom/A, atom/B)
	var/turf/Aturf = get_turf(A)
	var/turf/Bturf = get_turf(B)

	if(!Aturf || !Bturf)
		return FALSE

	if(inLineOfSight(Aturf.x,Aturf.y, Bturf.x,Bturf.y,Aturf.z))
		return TRUE

	else
		return FALSE


/proc/get_cardinal_step_away(atom/start, atom/finish) //returns the position of a step from start away from finish, in one of the cardinal directions
	//returns only NORTH, SOUTH, EAST, or WEST
	var/dx = finish.x - start.x
	var/dy = finish.y - start.y
	if(abs(dy) > abs (dx)) //slope is above 1:1 (move horizontally in a tie)
		if(dy > 0)
			return get_step(start, SOUTH)
		else
			return get_step(start, NORTH)
	else
		if(dx > 0)
			return get_step(start, WEST)
		else
			return get_step(start, EAST)


/proc/try_move_adjacent(atom/movable/AM)
	var/turf/T = get_turf(AM)
	for(var/direction in GLOB.cardinals)
		if(AM.Move(get_step(T, direction)))
			break

/proc/get_mob_by_key(key)
	var/ckey = ckey(key)
	for(var/i in GLOB.player_list)
		var/mob/M = i
		if(M.ckey == ckey)
			return M
	return null

/proc/considered_alive(datum/mind/M, enforce_human = TRUE)
	if(M && M.current)
		if(enforce_human)
			var/mob/living/carbon/human/H
			if(ishuman(M.current))
				H = M.current
			return M.current.stat != DEAD && !issilicon(M.current) && !isbrain(M.current) && (!H || H.dna.species.id != "memezombies")
		else if(isliving(M.current))
			return M.current.stat != DEAD
	return FALSE

/proc/considered_afk(datum/mind/M)
	return !M || !M.current || !M.current.client || M.current.client.is_afk()

/proc/ScreenText(obj/O, maptext="", screen_loc=ui_fullscreen, maptext_height=480, maptext_width=480)
	if(!isobj(O))
		O = new /atom/movable/screen/text()
	O.maptext = MAPTEXT(maptext)
	O.maptext_height = maptext_height
	O.maptext_width = maptext_width
	O.screen_loc = screen_loc
	return O

/// Removes an image from a client's `.images`. Useful as a callback: pass WEAKREF(client), a client in timer arguments outlives its logout.
/proc/remove_image_from_client(image/image, datum/weakref/client_ref)
	var/client/remove_from = isweakref(client_ref) ? client_ref.resolve() : client_ref
	remove_from?.images -= image

/proc/remove_images_from_clients(image/I, list/client_refs)
	for(var/datum/weakref/client_ref as anything in client_refs)
		var/client/C = client_ref.resolve()
		C?.images -= I

/proc/flick_overlay(image/I, list/show_to, duration)
	// Таймер держит только weakref: пузырь речи висит 3 с у всех слышавших, и клиента, ушедшего в это окно, BYOND искал бы обходом мира.
	var/list/client_refs = list()
	// Мобы в списке - ошибка вызывателя (мех раньше слал слышащих вперемешку с клиентами): пропускаем, а не рантайм на каждую реплику.
	for(var/viewer in show_to)
		if(!istype(viewer, /client) && !istype(viewer, /datum/client_interface))
			continue
		var/client/C = viewer
		C.images += I
		client_refs += WEAKREF(C)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(remove_images_from_clients), I, client_refs), duration, TIMER_CLIENT_TIME)

/proc/flick_overlay_view_global(image/I, atom/target, duration) //wrapper for the above, flicks to everyone who can see the target atom
	var/list/viewing = list()
	for(var/m in viewers(target))
		var/mob/M = m
		if(M.client)
			viewing += M.client
	flick_overlay(I, viewing, duration)

/atom/movable/flick_visual

/// Показывает переданный образ поверх атома на время duration.
/// Возвращает созданный объект, его можно анимировать, удалится сам по таймеру.
/atom/proc/flick_overlay_view(mutable_appearance/display, duration)
	if(!display)
		return null

	var/mutable_appearance/passed_appearance = \
		istext(display) \
			? mutable_appearance(icon, display, layer) \
			: display

	if(passed_appearance.layer == FLOAT_LAYER)
		passed_appearance.layer = layer + 0.1
	var/atom/movable/flick_visual/visual = new()
	visual.appearance = passed_appearance
	visual.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/atom/movable/lies_to_children = src
	lies_to_children.vis_contents += visual
	QDEL_IN_CLIENT_TIME(visual, duration)
	return visual

/area/flick_overlay_view(mutable_appearance/display, duration)
	return

/proc/get_active_player_count(var/alive_check = 0, var/afk_check = 0, var/human_check = 0)
	// Get active players who are playing in the round
	var/active_players = 0
	for(var/i = 1; i <= GLOB.player_list.len; i++)
		var/mob/M = GLOB.player_list[i]
		if(M && M.client)
			if(alive_check && M.stat)
				continue
			else if(afk_check && M.client.is_afk())
				continue
			else if(human_check && !ishuman(M))
				continue
			else if(isnewplayer(M)) // exclude people in the lobby
				continue
			else if(isobserver(M)) // Ghosts are fine if they were playing once (didn't start as observers)
				var/mob/dead/observer/O = M
				if(O.started_as_observer) // Exclude people who started as observers
					continue
			active_players++
	return active_players

/proc/get_total_player_count()
	var/total_players = 0
	for(var/mob/M in GLOB.player_list)
		if(M && M.client)
			total_players++
	return total_players

/proc/showCandidatePollWindow(mob/M, poll_time, Question, list/candidates, ignore_category, time_passed, flashwindow = TRUE)
	set waitfor = 0

	SEND_SOUND(M, 'sound/misc/notice2.ogg') //Alerting them to their consideration
	if(flashwindow)
		window_flash(M.client)
	var/list/options = list("Да", "Нет")
	if(ignore_category)
		options += "Больше не спрашивать в этом раунде"
	var/choice = tgui_alert(M, Question, "Ответьте за [DisplayTimeText(poll_time)]", options, timeout = poll_time, autofocus = FALSE)
	if(QDELETED(M))
		return
	switch(choice)
		if("Да")
			to_chat(M, "<span class='notice'>Choice registered: Yes.</span>")
			if(time_passed + poll_time <= world.time)
				to_chat(M, "<span class='danger'>Sorry, you answered too late to be considered!</span>")
				SEND_SOUND(M, 'sound/machines/buzz-sigh.ogg')
				candidates -= M
			else
				candidates += M
		if("Нет")
			to_chat(M, "<span class='danger'>Choice registered: No.</span>")
			candidates -= M
		if("Больше не спрашивать в этом раунде")
			var/list/L = GLOB.poll_ignore[ignore_category]
			if(!L)
				GLOB.poll_ignore[ignore_category] = list()
			GLOB.poll_ignore[ignore_category] += M.ckey
			to_chat(M, "<span class='danger'>Choice registered: Never for this round.</span>")
			candidates -= M
		else
			candidates -= M

/proc/pollGhostCandidates(Question, jobbanType, datum/game_mode/gametypeCheck, be_special_flag = 0, poll_time = 30 SECONDS, ignore_category = null, flashwindow = TRUE, minimum_required = 1, priority_check, poll_header = null, poll_alert_pic = null, additional_jobban = null, be_special_stage = ANTAG_STAGE_MIDROUND)
	if(!isnum(poll_time) || poll_time <= 0)
		stack_trace("pollGhostCandidates: invalid poll_time ([poll_time]) — check call site argument order; using 30 SECONDS.")
		poll_time = 30 SECONDS
	var/list/candidates
	if(isnull(priority_check))
		priority_check = GLOB.master_mode != ROUNDTYPE_EXTENDED
	if(priority_check)
		var/list/priority_candidates = get_all_ghost_role_eligible(priority_only = TRUE)
		. = pollCandidates(Question, jobbanType, gametypeCheck, be_special_flag, poll_time, ignore_category, flashwindow, priority_candidates, poll_header, poll_alert_pic, additional_jobban, be_special_stage)
		var/result_len = LAZYLEN(.)
		if(result_len >= minimum_required)
			return .
		candidates = get_all_ghost_role_eligible(priority_only = FALSE)
		candidates -= priority_candidates

		var/const/min_low_pool_time = 6 SECONDS
		var/low_pool_time = poll_time <= min_low_pool_time ? poll_time : max(min_low_pool_time, round(poll_time/2))
		var/list/low_priority_candidates = pollCandidates(Question, jobbanType, gametypeCheck, be_special_flag, low_pool_time, ignore_category, flashwindow, candidates, poll_header, poll_alert_pic, additional_jobban, be_special_stage)
		if(!result_len)
			return low_priority_candidates

		var/need = minimum_required - result_len
		while(need-- > 0 && LAZYLEN(low_priority_candidates))
			. += pick_n_take(low_priority_candidates)
		return .

	else
		candidates = get_all_ghost_role_eligible(priority_only = FALSE)
		return pollCandidates(Question, jobbanType, gametypeCheck, be_special_flag, poll_time, ignore_category, flashwindow, candidates, poll_header, poll_alert_pic, additional_jobban, be_special_stage)

/proc/pollCandidates(Question, jobbanType, datum/game_mode/gametypeCheck, be_special_flag = 0, poll_time = 300, ignore_category = null, flashwindow = TRUE, list/group = null, poll_header = null, poll_alert_pic = null, additional_jobban = null, be_special_stage = ANTAG_STAGE_MIDROUND)
	var/list/result = list()
	if(!LAZYLEN(group))
		return result
	if(!Question)
		Question = "Would you like to be a special role?"
	var/list/candidates = list()
	for(var/m in group)
		var/mob/M = m
		if(!M.key || !M.client || (ignore_category && GLOB.poll_ignore[ignore_category] && (M.ckey in GLOB.poll_ignore[ignore_category])))
			continue
		if(be_special_flag)
			if(!(M.client.prefs) || !M.client.prefs.antag_preference_enabled_for_stage(be_special_flag, be_special_stage))
				continue
		if(gametypeCheck)
			if(!gametypeCheck.age_check(M.client))
				continue
		if(jobbanType)
			if(jobban_isbanned(M, jobbanType) || QDELETED(M) || jobban_isbanned(M, ROLE_INTEQ) || QDELETED(M))
				continue
		if(additional_jobban && (jobban_isbanned(M, additional_jobban) || QDELETED(M)))
			continue

		candidates += M
	if(!LAZYLEN(candidates))
		return result

	result = SSpolling.poll_ghost_prefiltered(
		Question,
		poll_time,
		ignore_category,
		flashwindow,
		candidates,
		poll_header,
		poll_alert_pic,
		null,
		null,
	)
	listclearnulls(result)
	if(be_special_flag)
		// Пока шёл опрос, игрок мог отключить роль или выйти из игры.
		for(var/mob/candidate as anything in result.Copy())
			if(QDELETED(candidate) || !candidate.client?.prefs?.antag_preference_enabled_for_stage(be_special_flag, be_special_stage))
				result -= candidate
	if(additional_jobban && length(result))
		// A ban may have been applied while the poll was open.
		for(var/mob/candidate as anything in result.Copy())
			if(jobban_isbanned(candidate, additional_jobban) || QDELETED(candidate))
				result -= candidate
	return result

/proc/pollCandidatesForMob(Question, jobbanType, datum/game_mode/gametypeCheck, be_special_flag = 0, poll_time = 300, mob/M, ignore_category = null, flashwindow = TRUE, minimum_required = 1, priority_check)
	. = pollGhostCandidates(Question, jobbanType, gametypeCheck, be_special_flag, poll_time, ignore_category, flashwindow, minimum_required, priority_check)
	if(islist(M))
		var/list/mobs = M
		for(var/i = mobs.len, i >= 1, --i)
			var/atom/A = mobs[i]
			if(!A || QDELETED(A) || !A.loc)
				mobs.Cut(i, i + 1)
	else if(!M || QDELETED(M) || !M.loc)
		return list()

/proc/makeBody(mob/dead/observer/G_found) // Uses stripped down and bastardized code from respawn character
	if(!G_found || !G_found.key)
		return

	//First we spawn a dude.
	var/mob/living/carbon/human/new_character = new//The mob being spawned.
	SSjob.SendToLateJoin(new_character)

	G_found.client.prefs.copy_to(new_character)
	new_character.dna.update_dna_identity()
	G_found.transfer_ckey(new_character, FALSE)

	return new_character

/proc/send_to_playing_players(thing) //sends a whatever to all playing players; use instead of to_chat(world, where needed)
	for(var/M in GLOB.player_list)
		if(M && !isnewplayer(M))
			to_chat(M, thing)

/proc/window_flash(client/C, ignorepref = FALSE)
	if(ismob(C))
		var/mob/M = C
		if(M.client)
			C = M.client
	if(!C || (!C.prefs.windowflashing && !ignorepref))
		return
	winset(C, "mainwindow", "flash=5")

///Send a message in common radio when a player arrives
/proc/announce_arrival(mob/living/carbon/human/character, rank)
	if(!SSticker.IsRoundInProgress() || QDELETED(character))
		return
	var/area/player_area = get_area(character)
	deadchat_broadcast("<span class='game'> has arrived at the station at <span class='name'>[player_area.name]</span>.</span>", "<span class='game'><span class='name'>[character.real_name]</span> ([rank])</span>", follow_target = character, message_type=DEADCHAT_ARRIVALRATTLE)
	if((!GLOB.announcement_systems.len) || (!character.mind))
		return
	if((character.mind.assigned_role == "Cyborg") || (character.mind.assigned_role == character.mind.special_role) || (character.mind.assigned_role == "Stowaway"))
		return

	var/displayed_rank = rank
	if(character.client && character.client.prefs && character.client?.prefs?.alt_titles_preferences[rank])
		displayed_rank = character.client?.prefs?.alt_titles_preferences[rank]
	var/obj/machinery/announcement_system/announcer = pick(GLOB.announcement_systems)
	announcer.announce("ARRIVAL", character.real_name, rank, displayed_rank, list()) //make the list empty to make it announce it in common

/proc/lavaland_equipment_pressure_check(turf/T)
	. = FALSE
	if(!istype(T))
		return
	var/datum/gas_mixture/environment = T.return_air()
	if(!istype(environment))
		return
	var/pressure = environment.return_pressure()
	if(pressure <= LAVALAND_EQUIPMENT_EFFECT_PRESSURE)
		. = TRUE

/**
 * Расчёт мультипликатора урона при атмосферном давлении ниже 1-й атмосферы.
 *
 * Аргументы:
 * - turf/T - турф, в котором произошёл выстрел/расчёт урона/e.t.c.
 * - pressure_treshold - давление в кПа, ниже которого урон не уменьшается.
 * - decrease_mult - мультипликатор урона, обычно как переменная у отдельно взятого айтема.
 *
 * На выходе идёт линейное lerp() уменьшение урона интерполяцией, без округлений числа.
 */
/proc/get_pressure_damage_multiplier(turf/T, pressure_treshold, decrease_mult)
	if(!istype(T))
		return 1

	var/datum/gas_mixture/environment = T.return_air()
	if(!istype(environment) || (pressure_treshold >= ONE_ATMOSPHERE))
		return 1

	var/pressure = environment.return_pressure()
	if(pressure <= pressure_treshold) // Не только лаваленд, но и любой турф с давлением ниже дефайна
		return 1
	if(pressure >= ONE_ATMOSPHERE)
		return decrease_mult

	var/t = (pressure - pressure_treshold)/(ONE_ATMOSPHERE - pressure_treshold)
	return lerp(1, decrease_mult, t)

/proc/ispipewire(item)
	var/static/list/pipe_wire = list(
		/obj/machinery/atmospherics,
		/obj/structure/disposalpipe,
		/obj/structure/cable
	)
	return (is_type_in_list(item, pipe_wire))

// Find a obstruction free turf that's within the range of the center. Can also condition on if it is of a certain area type.
/proc/find_obstruction_free_location(var/range, var/atom/center, var/area/specific_area)
	var/list/turfs = RANGE_TURFS(range, center)
	var/list/possible_loc = list()
	for(var/turf/found_turf in turfs)
		var/area/turf_area = get_area(found_turf)
		if(specific_area)	// We check if both the turf is a floor, and that it's actually in the area. // We also want a location that's clear of any obstructions.
			if(!istype(turf_area, specific_area))
				continue
		if(!isspaceturf(found_turf))
			if(!is_blocked_turf(found_turf))
				possible_loc.Add(found_turf)
	if(possible_loc.len < 1)	// Need at least one free location.
		return FALSE
	return pick(possible_loc)

/proc/power_fail(duration_min, duration_max)
	for(var/P in GLOB.apcs_list)
		var/obj/machinery/power/apc/C = P
		if(!QDELETED(C) && C.cell && SSmapping.level_trait(C.z, ZTRAIT_STATION))
			var/area/A = C.area
			if(GLOB.typecache_powerfailure_safe_areas[A.type])
				continue
			C.energy_fail(rand(duration_min,duration_max))
			CHECK_TICK

/// Finds vent pumps on large atmos networks suitable for vent-spawn antagonists.
/proc/find_vent_spawns()
	var/list/vents = list()
	var/list/vent_pumps = SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/atmospherics/components/unary/vent_pump)
	for(var/obj/machinery/atmospherics/components/unary/vent_pump/temp_vent as anything in vent_pumps)
		if(QDELETED(temp_vent))
			continue
		if(!SSmapping.level_trait(temp_vent.loc.z, ZTRAIT_STATION) || temp_vent.welded)
			continue
		var/datum/pipeline/temp_vent_parent = temp_vent.parents[1]
		if(!temp_vent_parent)
			continue
		// Stops antagonists getting stuck in small networks (Security, Virology, etc.)
		if(temp_vent_parent.other_atmosmch.len <= 20)
			continue
		vents += temp_vent
	return vents
