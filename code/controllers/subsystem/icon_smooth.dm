SUBSYSTEM_DEF(icon_smooth)
	name = "Icon Smoothing"
	init_order = INIT_ORDER_ICON_SMOOTHING
	wait = 1
	priority = FIRE_PRIOTITY_SMOOTHING
	flags = SS_TICKER

	var/list/smooth_queue = list()
	var/list/deferred = list()

/datum/controller/subsystem/icon_smooth/last_task()
	return "в очереди сглаживания [length(smooth_queue)], отложено [length(deferred)]"

/datum/controller/subsystem/icon_smooth/fire()
	var/list/cached = smooth_queue
	while(cached.len)
		var/atom/A = cached[cached.len]
		cached.len--
		// Жёстко удалённый атом оставляет в очереди null
		if(QDELETED(A))
			if(MC_TICK_CHECK)
				return
			continue
		if (A.flags_1 & INITIALIZED_1)
			smooth_icon(A)
		else
			deferred += A
		if (MC_TICK_CHECK)
			return

	if (!cached.len)
		if (deferred.len)
			smooth_queue = deferred
			deferred = cached
		else
			can_fire = 0

/datum/controller/subsystem/icon_smooth/Initialize()
	// Как в S.P.L.U.R.T-tgs: обходим только очередь сглаживания, которую
	// заполнили атомы при инициализации, а не сканируем целые z-уровни.
	// На MetaStation станция вообще не z1/z2, а прежний обход z1/z2 только
	// тратил время на пустые уровни.
	var/list/queue = smooth_queue
	smooth_queue = list()
	var/objects_processed = 0
	while(length(queue))
		var/atom/A = queue[length(queue)]
		queue.len--
		if(QDELETED(A) || !(A.smooth & SMOOTH_QUEUED) || !A.z)
			continue
		smooth_icon(A)
		objects_processed++
		if(!(objects_processed & 63))
			CHECK_TICK

	return ..()
