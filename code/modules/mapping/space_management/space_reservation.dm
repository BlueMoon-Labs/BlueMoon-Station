
//Yes, they can only be rectangular.
//Yes, I'm sorry.
/datum/turf_reservation
	var/list/reserved_turfs = list()
	var/width = 0
	var/height = 0
	var/bottom_left_coords[3]
	var/top_right_coords[3]
	var/wipe_reservation_on_release = TRUE
	var/turf_type = /turf/open/space
	var/borderturf
	/// Additional flags passed to ChangeTurf during Reserve()
	var/changeturf_flags = CHANGETURF_SKIP
	// Метки учитываем отдельно: turf.empty() намеренно оставляет их на карте.
	var/list/reservation_landmarks

/datum/turf_reservation/transit
	turf_type = /turf/open/space/transit
	borderturf = /turf/open/space/transit/border

/datum/turf_reservation/proc/Release()
	reservation_landmarks = null
	SSmapping.used_turfs -= reserved_turfs // bulk removal — O(n) instead of O(n²)
	SSmapping.reserve_turfs(reserved_turfs)
	reserved_turfs.Cut()

/datum/turf_reservation/transit/Release()
	for(var/turf/open/space/transit/T in reserved_turfs)
		for(var/atom/movable/AM in T)
			dump_in_space(AM)
	. = ..()

/datum/turf_reservation/proc/Reserve(width, height, zlevel)
	if(width > world.maxx || height > world.maxy || width < 1 || height < 1)
		return FALSE
	var/list/avail = SSmapping.unused_turfs["[zlevel]"]
	var/turf/BL
	var/turf/TR
	var/list/turf/final = list()
	var/passing = FALSE
	for(var/i in avail)
		CHECK_TICK
		BL = i
		if(!(BL.flags_1 & UNUSED_RESERVATION_TURF_1))
			continue
		if(BL.x + width > world.maxx || BL.y + height > world.maxy)
			continue
		TR = locate(BL.x + width - 1, BL.y + height - 1, BL.z)
		if(!(TR.flags_1 & UNUSED_RESERVATION_TURF_1))
			continue
		final = block(BL, TR)
		if(!final)
			continue
		passing = TRUE
		for(var/I in final)
			var/turf/checking = I
			if(!(checking.flags_1 & UNUSED_RESERVATION_TURF_1))
				passing = FALSE
				break
		if(!passing)
			continue
		break
	if(!passing || !istype(BL) || !istype(TR))
		return FALSE
	bottom_left_coords = list(BL.x, BL.y, BL.z)
	top_right_coords = list(TR.x, TR.y, TR.z)
	for(var/i in final)
		var/turf/T = i
		reserved_turfs += T // block() guarantees unique turfs — no dedup needed
		T.flags_1 &= ~UNUSED_RESERVATION_TURF_1
		SSmapping.used_turfs[T] = src
		if(borderturf && (T.x == BL.x || T.x == TR.x || T.y == BL.y || T.y == TR.y))
			T.ChangeTurf(borderturf, borderturf, changeturf_flags)
		else
			T.ChangeTurf(turf_type, turf_type, changeturf_flags)
	// `-=` сдвигает хвост пула за каждую выданную клетку; проход с фильтром по флагу линеен.
	var/list/still_unused = list()
	for(var/turf/free as anything in avail)
		if(free.flags_1 & UNUSED_RESERVATION_TURF_1)
			still_unused += free
	SSmapping.unused_turfs["[BL.z]"] = still_unused
	src.width = width
	src.height = height
	return TRUE

/datum/turf_reservation/New()
	LAZYADD(SSmapping.turf_reservations, src)

/datum/turf_reservation/Destroy()
	SSmapping.release_queue -= src
	reservation_landmarks = null
	SSmapping.used_turfs -= reserved_turfs
	for(var/turf/reserved as anything in reserved_turfs)
		free_turf(reserved)
	reserved_turfs.Cut()
	LAZYREMOVE(SSmapping.turf_reservations, src)
	return ..()

/datum/turf_reservation/proc/free_turf(turf/reserved)
	if(QDELETED(reserved))
		return
	reserved.empty(null)
	var/turf/freed = reserved.ChangeTurf(turf_type, turf_type, CHANGETURF_DEFER_CHANGE)
	if(QDELETED(freed))
		return
	LAZYINITLIST(SSmapping.unused_turfs["[freed.z]"])
	SSmapping.unused_turfs["[freed.z]"] += freed
	freed.flags_1 |= UNUSED_RESERVATION_TURF_1
	GLOB.areas_by_type[world.area].contents += freed
	CALCULATE_ADJACENT_TURFS(freed)

// Очередь владеет резервацией до последней клетки. При полном сбросе Destroy дочистит остаток.
/datum/turf_reservation/proc/release_gradually()
	if(QDELETED(src) || (src in SSmapping.release_queue))
		return
	if(!length(reserved_turfs) || !SSmapping.initialized || SSmapping.clearing_reserved_turfs)
		qdel(src)
		return
	reservation_landmarks = null
	SSmapping.used_turfs -= reserved_turfs
	SSmapping.release_queue += src
	SSmapping.can_fire = TRUE

/datum/turf_reservation/transit/Destroy()
	for(var/turf/open/space/transit/T in reserved_turfs)
		for(var/atom/movable/AM in T)
			dump_in_space(AM)
	. = ..()
