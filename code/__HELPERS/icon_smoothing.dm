
//generic (by snowflake) tile smoothing code; smooth your icons with this!
/*
	Each tile is divided in 4 corners, each corner has an appearance associated to it; the tile is then overlayed by these 4 appearances
	To use this, just set your atom's 'smooth' var to 1. If your atom can be moved/unanchored, set its 'can_be_unanchored' var to 1.
	If you don't want your atom's icon to smooth with anything but atoms of the same type, set the list 'canSmoothWith' to null;
	Otherwise, put all types you want the atom icon to smooth with in 'canSmoothWith' INCLUDING THE TYPE OF THE ATOM ITSELF.

	Each atom has its own icon file with all the possible corner states. See 'smooth_wall.dmi' for a template.

	DIAGONAL SMOOTHING INSTRUCTIONS
	To make your atom smooth diagonally you need all the proper icon states (see 'smooth_wall.dmi' for a template) and
	to add the 'SMOOTH_DIAGONAL' flag to the atom's smooth var (in addition to either SMOOTH_TRUE or SMOOTH_MORE).

	For turfs, what appears under the diagonal corners depends on the turf that was in the same position previously: if you make a wall on
	a plating floor, you will see plating under the diagonal wall corner, if it was space, you will see space.

	If you wish to map a diagonal wall corner with a fixed underlay, you must configure the turf's 'fixed_underlay' list var, like so:
		fixed_underlay = list("icon"='icon_file.dmi', "icon_state"="iconstatename")
	A non null 'fixed_underlay' list var will skip copying the previous turf appearance and always use the list. If the list is
	not set properly, the underlay will default to regular floor plating.

	To see an example of a diagonal wall, see '/turf/closed/wall/mineral/titanium' and its subtypes.
*/

//Redefinitions of the diagonal directions so they can be stored in one var without conflicts
#define N_NORTH		(1<<1)
#define N_SOUTH		(1<<2)
#define N_EAST		(1<<4)
#define N_WEST		(1<<8)
#define N_NORTHEAST	(1<<5)
#define N_NORTHWEST	(1<<9)
#define N_SOUTHEAST	(1<<6)
#define N_SOUTHWEST	(1<<10)

#define SMOOTH_FALSE	0				//not smooth
#define SMOOTH_TRUE		(1<<0)	//smooths with exact specified types or just itself
#define SMOOTH_MORE		(1<<1)	//smooths with all subtypes of specified types or just itself (this value can replace SMOOTH_TRUE)
#define SMOOTH_DIAGONAL	(1<<2)	//if atom should smooth diagonally, this should be present in 'smooth' var
#define SMOOTH_BORDER	(1<<3)	//atom will smooth with the borders of the map
#define SMOOTH_QUEUED	(1<<4)	//atom is currently queued to smooth.

#define NULLTURF_BORDER 123456789

#define DEFAULT_UNDERLAY_ICON 			'icons/turf/floors.dmi'
#define DEFAULT_UNDERLAY_ICON_STATE 	"plating"

/atom/var/smooth = SMOOTH_FALSE
/// Наложенные углы диагонального сглаживания: [nw, ne, sw, se], по индексам SMOOTH_CORNER_*.
/// Один ленивый список вместо четырёх переменных - четыре слота стояли на каждом из 1.2 млн
/// турфов мира, а список заводится только тем, кто реально сглаживается по диагонали.
/atom/var/list/smooth_corners

#define SMOOTH_CORNER_NW 1
#define SMOOTH_CORNER_NE 2
#define SMOOTH_CORNER_SW 3
#define SMOOTH_CORNER_SE 4
/atom/var/list/canSmoothWith = null // TYPE PATHS I CAN SMOOTH WITH~~~~~ If this is null and atom is smooth, it smooths only with itself
/atom/movable/var/can_be_unanchored = FALSE
/turf/var/list/fixed_underlay = null

/proc/calculate_adjacencies(atom/A)
	if(!A.loc)
		return FALSE

	var/adjacencies = 0
	var/smooth_flags = A.smooth
	var/area/source_area = isturf(A) ? A.loc : get_area(A)

	var/atom/AM
	if(ismovable(A))
		var/atom/movable/A_movable = A
		if(A_movable.can_be_unanchored && !A_movable.anchored)
			return FALSE
	// Таблица canSmoothWith одна на все направления: строим/берём её один раз.
	var/list/smooth_data
	if(A.canSmoothWith)
		smooth_data = get_smooth_canwith_data(A, A.canSmoothWith, smooth_flags & SMOOTH_MORE)

	for(var/direction in GLOB.cardinals)
		AM = find_type_in_direction(A, direction, source_area, smooth_data)
		if(AM == NULLTURF_BORDER)
			if(smooth_flags & SMOOTH_BORDER)
				adjacencies |= 1 << direction
		// Турф-цель (не движимый атом) считается подходящей без проверки anchored.
		else if(AM)
			adjacencies |= 1 << direction

	if(adjacencies & N_NORTH)
		if(adjacencies & N_WEST)
			AM = find_type_in_direction(A, NORTHWEST, source_area, smooth_data)
			if(AM == NULLTURF_BORDER)
				if(smooth_flags & SMOOTH_BORDER)
					adjacencies |= N_NORTHWEST
			else if(AM)
				adjacencies |= N_NORTHWEST
		if(adjacencies & N_EAST)
			AM = find_type_in_direction(A, NORTHEAST, source_area, smooth_data)
			if(AM == NULLTURF_BORDER)
				if(smooth_flags & SMOOTH_BORDER)
					adjacencies |= N_NORTHEAST
			else if(AM)
				adjacencies |= N_NORTHEAST

	if(adjacencies & N_SOUTH)
		if(adjacencies & N_WEST)
			AM = find_type_in_direction(A, SOUTHWEST, source_area, smooth_data)
			if(AM == NULLTURF_BORDER)
				if(smooth_flags & SMOOTH_BORDER)
					adjacencies |= N_SOUTHWEST
			else if(AM)
				adjacencies |= N_SOUTHWEST
		if(adjacencies & N_EAST)
			AM = find_type_in_direction(A, SOUTHEAST, source_area, smooth_data)
			if(AM == NULLTURF_BORDER)
				if(smooth_flags & SMOOTH_BORDER)
					adjacencies |= N_SOUTHEAST
			else if(AM)
				adjacencies |= N_SOUTHEAST

	return adjacencies

//do not use, use queue_smooth(atom)
/proc/smooth_icon(atom/A)
	if(!A || !A.smooth)
		return
	A.smooth &= ~SMOOTH_QUEUED
	if (!A.z)
		return
	if(QDELETED(A))
		return
	if(A.smooth & (SMOOTH_TRUE | SMOOTH_MORE))
		var/adjacencies = calculate_adjacencies(A)

		if(A.smooth & SMOOTH_DIAGONAL)
			A.diagonal_smooth(adjacencies)
		else
			cardinal_smooth(A, adjacencies)
			if(!length(A.overlays) && !A.icon_state)
				var/fallback_icon_state = initial(A.icon_state)
				if(fallback_icon_state)
					A.icon_state = fallback_icon_state

/atom/proc/diagonal_smooth(adjacencies)
	switch(adjacencies)
		if(N_NORTH|N_WEST)
			replace_smooth_overlays("d-se","d-se-0")
		if(N_NORTH|N_EAST)
			replace_smooth_overlays("d-sw","d-sw-0")
		if(N_SOUTH|N_WEST)
			replace_smooth_overlays("d-ne","d-ne-0")
		if(N_SOUTH|N_EAST)
			replace_smooth_overlays("d-nw","d-nw-0")

		if(N_NORTH|N_WEST|N_NORTHWEST)
			replace_smooth_overlays("d-se","d-se-1")
		if(N_NORTH|N_EAST|N_NORTHEAST)
			replace_smooth_overlays("d-sw","d-sw-1")
		if(N_SOUTH|N_WEST|N_SOUTHWEST)
			replace_smooth_overlays("d-ne","d-ne-1")
		if(N_SOUTH|N_EAST|N_SOUTHEAST)
			replace_smooth_overlays("d-nw","d-nw-1")

		else
			cardinal_smooth(src, adjacencies)
			return

	icon_state = ""
	return adjacencies

//only walls should have a need to handle underlays
/turf/closed/wall/diagonal_smooth(adjacencies)
	adjacencies = reverse_ndir(..())
	if(adjacencies)
		var/mutable_appearance/underlay_appearance = mutable_appearance(layer = TURF_LAYER, plane = FLOOR_PLANE)
		var/list/U = list(underlay_appearance)
		if(fixed_underlay)
			if(fixed_underlay["space"])
				underlay_appearance.icon = 'icons/turf/space.dmi'
				underlay_appearance.icon_state = SPACE_ICON_STATE
				underlay_appearance.plane = PLANE_SPACE
			else
				underlay_appearance.icon = fixed_underlay["icon"]
				underlay_appearance.icon_state = fixed_underlay["icon_state"]
		else
			var/turned_adjacency = turn(adjacencies, 180)
			var/turf/T = get_step(src, turned_adjacency)
			if(!T?.get_smooth_underlay_icon(underlay_appearance, src, turned_adjacency))
				T = get_step(src, turn(adjacencies, 135))
				if(!T?.get_smooth_underlay_icon(underlay_appearance, src, turned_adjacency))
					T = get_step(src, turn(adjacencies, 225))
			//if all else fails, ask our own turf
			if(!T?.get_smooth_underlay_icon(underlay_appearance, src, turned_adjacency) && !get_smooth_underlay_icon(underlay_appearance, src, turned_adjacency))
				underlay_appearance.icon = DEFAULT_UNDERLAY_ICON
				underlay_appearance.icon_state = DEFAULT_UNDERLAY_ICON_STATE
		underlays = U

		// Drop posters which were previously placed on this wall.
		for(var/obj/structure/sign/poster/P in src)
			P.roll_and_drop(src)


/// Плоская таблица строк углов для всех 2048 комбинаций битов N_*:
/// четыре строки на вариант (NW, NE, SW, SE). cardinal_smooth вызывается
/// сотни тысяч раз, поэтому комбинации считаются один раз.
/proc/build_smooth_corner_table()
	var/list/corner_table = list()
	corner_table.len = 2048 * 4
	for(var/adj in 0 to 2047)
		var/nw = "1-i"
		if((adj & N_NORTH) && (adj & N_WEST))
			nw = (adj & N_NORTHWEST) ? "1-f" : "1-nw"
		else if(adj & N_NORTH)
			nw = "1-n"
		else if(adj & N_WEST)
			nw = "1-w"

		var/ne = "2-i"
		if((adj & N_NORTH) && (adj & N_EAST))
			ne = (adj & N_NORTHEAST) ? "2-f" : "2-ne"
		else if(adj & N_NORTH)
			ne = "2-n"
		else if(adj & N_EAST)
			ne = "2-e"

		var/sw = "3-i"
		if((adj & N_SOUTH) && (adj & N_WEST))
			sw = (adj & N_SOUTHWEST) ? "3-f" : "3-sw"
		else if(adj & N_SOUTH)
			sw = "3-s"
		else if(adj & N_WEST)
			sw = "3-w"

		var/se = "4-i"
		if((adj & N_SOUTH) && (adj & N_EAST))
			se = (adj & N_SOUTHEAST) ? "4-f" : "4-se"
		else if(adj & N_SOUTH)
			se = "4-s"
		else if(adj & N_EAST)
			se = "4-e"

		var/index = adj * 4 + 1
		corner_table[index] = nw
		corner_table[index + 1] = ne
		corner_table[index + 2] = sw
		corner_table[index + 3] = se
	return corner_table

/proc/cardinal_smooth(atom/A, adjacencies)
	var/static/list/corner_table
	if(!corner_table)
		corner_table = build_smooth_corner_table()
	var/table_index = adjacencies * 4 + 1
	var/nw = corner_table[table_index]
	var/ne = corner_table[table_index + 1]
	var/sw = corner_table[table_index + 2]
	var/se = corner_table[table_index + 3]

	var/list/New
	var/list/removed
	var/list/corners = A.smooth_corners
	if(!corners)
		corners = list(null, null, null, null)
		A.smooth_corners = corners

	if(corners[SMOOTH_CORNER_NW] != nw)
		if(corners[SMOOTH_CORNER_NW])
			LAZYADD(removed, corners[SMOOTH_CORNER_NW])
		corners[SMOOTH_CORNER_NW] = nw
		LAZYADD(New, nw)

	if(corners[SMOOTH_CORNER_NE] != ne)
		if(corners[SMOOTH_CORNER_NE])
			LAZYADD(removed, corners[SMOOTH_CORNER_NE])
		corners[SMOOTH_CORNER_NE] = ne
		LAZYADD(New, ne)

	if(corners[SMOOTH_CORNER_SW] != sw)
		if(corners[SMOOTH_CORNER_SW])
			LAZYADD(removed, corners[SMOOTH_CORNER_SW])
		corners[SMOOTH_CORNER_SW] = sw
		LAZYADD(New, sw)

	if(corners[SMOOTH_CORNER_SE] != se)
		if(corners[SMOOTH_CORNER_SE])
			LAZYADD(removed, corners[SMOOTH_CORNER_SE])
		corners[SMOOTH_CORNER_SE] = se
		LAZYADD(New, se)

	if(removed)
		A.cut_overlay(removed)
	if(New)
		A.add_overlay(New)

/// Таблица «тип -> позиция в canSmoothWith» для быстрого поиска цели
/// сглаживания. Ключ кэша — тип источника (не список: список в роли
/// ассоциативного ключа в BYOND неожиданно дорог). У турфов canSmoothWith —
/// отдельный список на инстанс, поэтому сравнение ссылки на список не
/// срабатывало и таблица пересобиралась на каждый турф; содержимое задаётся
/// типом, так что достаточно проверить тип и длину списка.
/proc/get_smooth_canwith_data(atom/source, list/can_smooth, want_subtypes = FALSE)
	var/static/list/exact_cache = list()
	var/static/list/more_cache = list()
	var/list/cache = want_subtypes ? more_cache : exact_cache
	var/can_len = length(can_smooth)
	var/source_type = source.type
	var/list/entry = cache[source_type]
	if(entry && entry[1] == can_len)
		return entry
	var/list/lookup = list()
	var/min_content_index = 0
	var/index = 0
	if(want_subtypes)
		for(var/a_type in can_smooth)
			index++
			if(!min_content_index && ispath(a_type) && (ispath(a_type, /atom/movable) || ispath(/atom/movable, a_type)))
				min_content_index = index
			if(ispath(a_type))
				for(var/subtype in typesof(a_type))
					if(isnull(lookup[subtype]))
						lookup[subtype] = index
			else if(isnull(lookup[a_type]))
				lookup[a_type] = index
	else
		for(var/a_type in can_smooth)
			index++
			if(!min_content_index && ispath(a_type) && (ispath(a_type, /atom/movable) || ispath(/atom/movable, a_type)))
				min_content_index = index
			if(isnull(lookup[a_type]))
				lookup[a_type] = index
	entry = list(can_len, lookup, min_content_index)
	cache[source_type] = entry
	return entry

/proc/find_type_in_direction(atom/source, direction, area/source_area, list/smooth_data)
	var/turf/target_turf = get_step(source, direction)
	if(!target_turf)
		return NULLTURF_BORDER

	var/area/target_area = target_turf.loc
	if(!source_area)
		source_area = isturf(source) ? source.loc : get_area(source)
	if(target_area != source_area)
		if(source_area.canSmoothWithAreas && !is_type_in_typecache(target_area, source_area.canSmoothWithAreas))
			return null
		if(target_area.canSmoothWithAreas && !is_type_in_typecache(source_area, target_area.canSmoothWithAreas))
			return null
	else if(source_area.canSmoothWithAreas && !is_type_in_typecache(target_area, source_area.canSmoothWithAreas))
		return null

	var/list/can_smooth = source.canSmoothWith
	if(can_smooth)
		// Вместо перебора всего canSmoothWith и locate() по каждому типу
		// берём индекс цели из кэша; содержимое турфа тоже проверяем одним
		// проходом, сохраняя приоритет более ранних записей списка.
		if(!smooth_data)
			smooth_data = get_smooth_canwith_data(source, can_smooth, source.smooth & SMOOTH_MORE)
		var/list/lookup = smooth_data[2]
		var/min_content_index = smooth_data[3]
		var/best_index = lookup[target_turf.type]
		// Цель побеждает содержимое, если её индекс не позже первого типа,
		// способного совпасть с движимым атомом в contents.
		if(best_index && (!min_content_index || best_index <= min_content_index))
			return target_turf
		if(!best_index && !min_content_index)
			return null
		var/atom/best_atom = best_index ? target_turf : null
		var/list/tcontents = target_turf.contents
		if(length(tcontents))
			for(var/atom/content as anything in tcontents)
				var/content_index = lookup[content.type]
				if(content_index && (!best_index || content_index < best_index))
					best_index = content_index
					best_atom = content
		if(best_atom && ismovable(best_atom))
			var/atom/movable/movable_best = best_atom
			if(!movable_best.anchored)
				return null
		return best_atom
	else
		if(isturf(source))
			return source.type == target_turf.type ? target_turf : null
		var/list/tcontents = target_turf.contents
		if(!length(tcontents))
			return null
		var/atom/A = locate(source.type) in target_turf
		if(!A || A.type != source.type)
			return null
		if(ismovable(A))
			var/atom/movable/movable_A = A
			if(!movable_A.anchored)
				return null
		return A

//Icon smoothing helpers
/proc/smooth_zlevel(var/zlevel, now = FALSE)
	var/list/away_turfs = block(locate(1, 1, zlevel), locate(world.maxx, world.maxy, zlevel))
	for(var/V in away_turfs)
		var/turf/T = V
		if(T.smooth)
			if(now)
				smooth_icon(T)
			else
				queue_smooth(T)
		for(var/R in T)
			var/atom/A = R
			if(A.smooth)
				if(now)
					smooth_icon(A)
				else
					queue_smooth(A)

/atom/proc/clear_smooth_overlays()
	var/list/corners = smooth_corners
	if(!corners)
		return
	for(var/index in 1 to length(corners))
		cut_overlay(corners[index])
	smooth_corners = null

/atom/proc/replace_smooth_overlays(nw, ne, sw, se)
	clear_smooth_overlays()
	smooth_corners = list(nw, ne, sw, se)
	// Именно через += : list(...) с нулями внутри отдал бы в add_overlay пустые записи,
	// а `список += null` в DM молча ничего не добавляет - на этом и держался прежний код.
	var/list/applied = list()
	applied += nw
	applied += ne
	applied += sw
	applied += se
	add_overlay(applied)

/proc/reverse_ndir(ndir)
	switch(ndir)
		if(N_NORTH)
			return NORTH
		if(N_SOUTH)
			return SOUTH
		if(N_WEST)
			return WEST
		if(N_EAST)
			return EAST
		if(N_NORTHWEST)
			return NORTHWEST
		if(N_NORTHEAST)
			return NORTHEAST
		if(N_SOUTHEAST)
			return SOUTHEAST
		if(N_SOUTHWEST)
			return SOUTHWEST
		if(N_NORTH|N_WEST)
			return NORTHWEST
		if(N_NORTH|N_EAST)
			return NORTHEAST
		if(N_SOUTH|N_WEST)
			return SOUTHWEST
		if(N_SOUTH|N_EAST)
			return SOUTHEAST
		if(N_NORTH|N_WEST|N_NORTHWEST)
			return NORTHWEST
		if(N_NORTH|N_EAST|N_NORTHEAST)
			return NORTHEAST
		if(N_SOUTH|N_WEST|N_SOUTHWEST)
			return SOUTHWEST
		if(N_SOUTH|N_EAST|N_SOUTHEAST)
			return SOUTHEAST
		else
			return FALSE

//SSicon_smooth
/proc/queue_smooth_neighbors(atom/A)
	for(var/V in orange(1,A))
		var/atom/T = V
		if(T.smooth)
			queue_smooth(T)

//SSicon_smooth
/proc/queue_smooth(atom/A)
	if(!A.smooth || A.smooth & SMOOTH_QUEUED)
		return

	SSicon_smooth.smooth_queue += A
	SSicon_smooth.can_fire = 1
	A.smooth |= SMOOTH_QUEUED


//Example smooth wall
/turf/closed/wall/smooth
	name = "smooth wall"
	icon = 'icons/turf/smooth_wall.dmi'
	icon_state = "smooth"
	smooth = SMOOTH_TRUE|SMOOTH_DIAGONAL|SMOOTH_BORDER
	canSmoothWith = null
