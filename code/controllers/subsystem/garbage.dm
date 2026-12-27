/*!
## Debugging GC issues

In order to debug `qdel()` failures, there are several tools available.
To enable these tools, define `TESTING` in [_compile_options.dm](https://github.com/tgstation/-tg-station/blob/master/code/_compile_options.dm).

First is a verb called "Find References", which lists **every** refererence to an object in the world. This allows you to track down any indirect or obfuscated references that you might have missed.

Complementing this is another verb, "qdel() then Find References".
This does exactly what you'd expect; it calls `qdel()` on the object and then it finds all references remaining.
This is great, because it means that `Destroy()` will have been called before it starts to find references,
so the only references you'll find will be the ones preventing the object from `qdel()`ing gracefully.

If you have a datum or something you are not destroying directly (say via the singulo),
the next tool is `QDEL_HINT_FINDREFERENCE`. You can return this in `Destroy()` (where you would normally `return ..()`),
to print a list of references once it enters the GC queue.

Finally is a verb, "Show qdel() Log", which shows the deletion log that the garbage subsystem keeps. This is helpful if you are having race conditions or need to review the order of deletions.

Note that for any of these tools to work `TESTING` must be defined.
By using these methods of finding references, you can make your life far, far easier when dealing with `qdel()` failures.
*/

/// Сколько первых warnfail одного типа за раунд получают обход client.images: он стоит ~100 мс без уступки тика.
#define GC_WARNFAIL_CLIENT_PROBE_PER_TYPE 3
#define GC_CLIENT_PROBE_NEEDED "needs_probe"
/// Харддел дороже этого (мс) уходит в harddels.log отдельной строкой: именно такие
/// одиночные del() и рвут тик (в раунде 9847 их было пять по ~169мс).
#define GC_HARDDEL_LOG_THRESHOLD_MS 10
/// Дешёвые хардделы копятся и уходят одной сводкой не чаще этого интервала - иначе
/// поток мелких удалений (те же /datum/gas_mixture) устроил бы лог-шторм.
#define GC_HARDDEL_LOG_AGGREGATE_INTERVAL (1 MINUTES)
/// Сколько типов максимум перечислять в сводке по дешёвым хардделам.
#define GC_HARDDEL_LOG_SUMMARY_MAX_TYPES 25

SUBSYSTEM_DEF(garbage)
	name = "Garbage"
	priority = FIRE_PRIORITY_GARBAGE
	wait = 1 SECONDS
	flags = SS_POST_FIRE_TIMING|SS_BACKGROUND|SS_NO_INIT
	runlevels = RUNLEVELS_DEFAULT | RUNLEVEL_LOBBY
	init_order = INIT_ORDER_GARBAGE

	/// Deciseconds to wait before promoting an entry to the next queue level.
	var/list/collection_timeout = list(GC_SOFTCHECK_TIMEOUT, GC_WARNFAIL_TIMEOUT, GC_HARDDEL_TIMEOUT)

	// Stat tracking
	var/delslasttick = 0 // number of del()'s we've done this tick
	var/gcedlasttick = 0 // number of things that gc'ed last tick
	var/totaldels = 0
	var/totalgcs = 0

	var/highest_del_ms = 0
	var/highest_del_type_string = ""

	var/list/pass_counts
	var/list/fail_counts

	/// Per-type qdel statistics datums, keyed by type path.
	var/list/items = list()

	// EMA stat tracking
	/// Exponential moving average: confirmed warnfail leaks per minute.
	var/leak_rate_avg = 0
	/// Exponential moving average: milliseconds spent hard-deleting per fire.
	var/harddel_ms_avg = 0
	/// Fires since last leak_rate update (denominator).
	var/leak_rate_fires = 0
	/// Confirmed warnfail leaks accumulated since last leak_rate update.
	var/leak_rate_fail_accumulator = 0

	/// Peak live queue depth per level seen this round.
	var/list/peak_queue_depths
	/// Effective hard-delete budget used on the last hard-delete pass.
	var/last_hd_budget_ms = GC_HARDDEL_BUDGET_MIN_MS
	/// Effective hard-delete cap used on the last hard-delete pass.
	var/last_hd_cap = GC_HARDDEL_MAX_PER_FIRE
	/// Effective hard-delete mode used on the last hard-delete pass.
	var/last_hd_mode = GC_HARDDEL_MODE_HOLD
	/// Whether overflow hard-delete mode was active on the last hard-delete pass.
	var/last_hd_overflow_mode = FALSE
	/// Whether garbage is currently scheduled as a background subsystem.
	var/last_hd_background_scheduling = TRUE
	/// Wall-clock time spent in the most recent hard-delete pass.
	var/last_hd_pass_ms = 0
	/// Rolling ratio of hard-delete passes that yielded early.
	var/last_hd_yield_ratio = 0
	/// TRUE when the rolling yield ratio is high despite the pass staying under its local budget.
	var/last_hd_mc_clipped = FALSE
	/// Recent harddelete queue growth over the last sampled interval.
	var/last_q3_depth_delta = 0
	/// Recent harddelete queue growth rate in entries per second.
	var/last_q3_depth_delta_per_second = 0
	/// Recent /datum/gas_mixture qdel rate in qdel()s per second.
	var/gas_mixture_qdel_rate_per_second = 0
	/// Recent /datum/gas_mixture hard-delete rate in deletes per second.
	var/gas_mixture_harddel_rate_per_second = 0
	/// World-time delta covered by the last queue-health sample window.
	var/last_queue_health_window_ds = 0
	/// Last world.time at which queue-health rates were sampled.
	var/last_queue_health_sample_time = 0
	/// Last sampled harddelete queue depth.
	var/last_q3_depth_sample = 0
	/// Last sampled /datum/gas_mixture qdel count.
	var/last_gas_mixture_qdel_sample = 0
	/// Last sampled /datum/gas_mixture hard-delete count.
	var/last_gas_mixture_harddel_sample = 0
	/// TRUE when the most recent queue-health sample qualifies for HOLD mode.
	var/last_hd_hold_sample_eligible = FALSE
	/// Consecutive HOLD-eligible queue-health samples.
	var/hd_hold_eligibility_streak = 0
	/// Rolling history of hard-delete pass yields.
	var/list/harddel_yield_history = list()
	/// Sum of the rolling hard-delete yield history.
	var/harddel_yield_total = 0
	/// Transient per-fire flag: did this fire reach the hard-delete stage?
	var/tmp/last_fire_hd_reached = FALSE
	/// Transient per-fire flag: did this fire yield during the hard-delete stage?
	var/tmp/last_fire_hd_yield = FALSE

	// Ring buffers — bounded size, O(1) cost per event.
	/// Last GC_FAILURE_RING_SIZE softcheck/warnfail events. Each entry: list(world.time, type_string, queue_level, qdel_hint).
	var/list/recent_failures = list()
	/// Last GC_HARDDEL_RING_SIZE hard deletes. Each entry: list(world.time, type_string, ms_cost).
	var/list/recent_hard_deletes = list()
	/// Periodic queue depth snapshots. Each entry: list(world.time, depth1, depth2, depth3).
	var/list/queue_depth_history = list()
	/// Тип, который прямо сейчас удаляется через del(). Только для чёрного ящика МК, вне HardDelete всегда null.
	var/hard_deleting_type

	// --- Агрегация дешёвых хардделов для harddels.log ---
	/// Сколько дешёвых хардделов накопилось с последней сводки.
	var/harddel_log_pending_count = 0
	/// Их суммарная стоимость в мс.
	var/harddel_log_pending_ms = 0
	/// Их разбивка по типам: строка типа -> count.
	var/list/harddel_log_pending_types = list()
	/// world.time последней сводки по дешёвым хардделам (0 = сводок ещё не было).
	var/harddel_log_last_flush = 0
	/// Counter for depth sampling — sample every GC_DEPTH_SAMPLE_INTERVAL fires.
	var/queue_depth_sample_counter = 0


	// Parallel array queue storage.
	// queue_origin_times[level] = list of world.time numerics when each datum first entered GC.
	// queue_times[level] = list of world.time numerics when each entry was queued.
	// queue_refs[level]  = list of the queued datums themselves (hard refs, see GC_QUEUE_ONLY_REFS).
	// queue_hints[level] = list of qdel_hint values (or null).
	// queue_types[level] = list of "[D.type]" strings (preserved after GC for diagnostics).
	// queue_heads[level] = integer index of the first unprocessed slot.
	// Slots are tombstoned (set to null) when processed, compacted when head > GC_COMPACT_THRESHOLD.
	var/list/queue_origin_times
	var/list/queue_times
	var/list/queue_refs
	var/list/queue_hints
	var/list/queue_types
	var/list/queue_heads
	/// Курсоры FilterSoftcheck(): первый ещё не проверенный слот softcheck для первой проверки и для повторной.
	var/list/softcheck_filter_heads = list(1, 1)

	/// Точечные запросы "найти ссылки при фейле": REF-строка -> TRUE.
	/// Строки REF держат только редкие записи: удерживаемые REF подряд созданных объектов стопорят BYOND на сотни мс на каждой ~981-й.
	var/list/reference_find_on_fail = list()
	/// Отложенные дорогие хардделы: REF-строка -> world.time первого откладывания.
	var/list/deferred_harddels = list()
	/// За раунд: сколько хардделов отложено, сколько из них собралось без del() и сколько снесено после ожидания.
	var/harddels_deferred = 0
	var/harddels_avoided = 0
	var/harddels_deferred_deleted = 0
	/// Рантайм-режим авто-сканов ссылок (GC_REFTRACK_*); -1 = ещё не прочитан из конфига.
	var/reftrack_mode = -1
	/// world.time последнего авто-скана.
	var/reftrack_last_autoscan = 0
	/// Авто-сканов запущено за раунд.
	var/reftrack_autoscans_this_round = 0
	/// Авто-сканов по типам за раунд: type string -> count.
	var/list/reftrack_autoscan_type_counts = list()
	/// Кэш пробы держателей-мобов: type string -> список реально объявленных "целевых" переменных.
	var/list/mob_target_var_cache = list()
	// TESTING builds compile the GC failure viewer branch that reads this hook;
	// unit tests and Spaceman also need the field even when their define sets differ.
	#if defined(TESTING) || defined(UNIT_TESTS) || defined(SPACEMAN_DMM)
	/// Diagnostic/test hook: skip async ref scans while still exercising GC control flow.
	var/test_ref_scan_skip_async = FALSE
	/// Test hook: подменяет ответ HardDeleteFreezeVisible(); null - считать по клиентам.
	var/test_freeze_visible = null
	#endif
	#ifdef REFERENCE_TRACKING_DEBUG
	/// Should we save found refs — used for unit testing.
	var/should_save_refs = FALSE
	#endif

	#ifdef GC_PROFILER
	/// Total fire() invocations this round — used for per-minute type dump cadence.
	var/profiler_fire_count = 0
	// Per-fire slot counters — reset at the top of each fire().
	var/profiler_sc_checked = 0  // non-tombstoned softcheck slots examined
	var/profiler_sc_tomb = 0     // tombstoned softcheck slots skipped
	var/profiler_wf_checked = 0
	var/profiler_wf_tomb = 0
	var/profiler_hd_checked = 0
	var/profiler_hd_tomb = 0
	// TRUE if MC_TICK_CHECK fired (early return) at that level this fire.
	var/profiler_sc_yield = FALSE
	var/profiler_wf_yield = FALSE
	var/profiler_hd_yield = FALSE
	var/profiler_hd_budget_ms = 0
	var/profiler_hd_cap = 0
	var/profiler_hd_mode = GC_HARDDEL_MODE_HOLD
	var/profiler_hd_background = TRUE
	var/profiler_hd_yield_ratio = 0
	var/profiler_hd_mc_clipped = FALSE
	var/profiler_hd_overflow_mode = FALSE
	/// MaybeCompact() invocations that actually ran this fire.
	var/profiler_compact_events = 0
	#endif


/datum/controller/subsystem/garbage/PreInit()
	InitQueues()
	last_hd_budget_ms = GetConfiguredHardDeleteBudgetMinMs()
	last_hd_cap = GetConfiguredHardDeleteHoldMaxPerFire()
	last_hd_mode = GC_HARDDEL_MODE_HOLD
	last_hd_background_scheduling = TRUE
	#ifdef GC_PROFILER
	rustg_log_write("data/logs/gc_profiler.csv", "world_time,fire_num,q1_depth,q2_depth,q3_depth,sc_ms,sc_checked,sc_tomb,sc_passed,sc_failed,sc_yield,wf_ms,wf_checked,wf_tomb,wf_passed,wf_failed,wf_yield,hd_ms,hd_checked,hd_tomb,hd_passed,hd_failed,hd_yield,total_ms,leak_rate_ema,harddel_ms_ema,hd_budget_ms,hd_cap,hd_overflow_mode,compact_events,hd_mode,hd_background,hd_yield_ratio,hd_mc_clipped\n", "false")
	rustg_log_write("data/logs/gc_profiler_types.csv", "world_time,type_path,qdels,failures,warnfails,hard_deletes,hard_delete_time_ms,hard_delete_max_ms,destroy_time_ms,slept_destroy,no_hint,softfail_alert_fails\n", "false")
	rustg_log_write("data/logs/gc_profiler_compact.csv", "world_time,level,head,old_len,compact_ms\n", "false")
	#endif

/datum/controller/subsystem/garbage/stat_entry(msg)
	var/list/depths = list()
	for (var/i in 1 to GC_QUEUE_COUNT)
		depths += GetQueueDepth(i)
	msg += "Q:[depths.Join(",")]|D:[delslasttick]|G:[gcedlasttick]|"
	msg += "GR:"
	if (!(delslasttick + gcedlasttick))
		msg += "n/a|"
	else
		msg += "[round((gcedlasttick / (delslasttick + gcedlasttick)) * 100, 0.01)]%|"
	msg += "TD:[totaldels]|TG:[totalgcs]|"
	if (!(totaldels + totalgcs))
		msg += "n/a|"
	else
		msg += "TGR:[round((totalgcs / (totaldels + totalgcs)) * 100, 0.01)]%"
	msg += "|LR:[round(leak_rate_avg, 0.01)]/мин"
	msg += "|HD:[round(harddel_ms_avg, 0.1)]мс"
	if (harddels_deferred)
		msg += " ОТЛ:[length(deferred_harddels)]/[harddels_deferred] сами:[harddels_avoided]"
	msg += " P:[pass_counts.Join(",")]"
	msg += "|F:[fail_counts.Join(",")]"
	return ..()

/datum/controller/subsystem/garbage/last_task()
	// del() внутри HardDelete - единственное место подсистемы, где мир способен встать
	// или умереть насовсем, поэтому тип, который сейчас в работе, важнее глубин очередей.
	if(hard_deleting_type)
		return "жёсткое удаление [hard_deleting_type]"
	var/list/depths = list()
	for(var/queue_index in 1 to GC_QUEUE_COUNT)
		depths += GetQueueDepth(queue_index)
	return "очереди сборки [depths.Join("/")]"

/datum/controller/subsystem/garbage/Shutdown()
	FlushHardDeleteLogSummary()
	var/list/dellog = list()
	if (harddels_deferred)
		dellog += "Отложенные хардделы: [harddels_deferred], собрались сами [harddels_avoided], ждали до конца раунда [length(deferred_harddels)], снесены после ожидания [harddels_deferred_deleted]"

	sortTim(items, cmp=GLOBAL_PROC_REF(cmp_qdel_item_time), associative = TRUE)
	for (var/path in items)
		var/datum/qdel_item/I = items[path]
		dellog += "Path: [path]"
		if (I.qdel_flags & QDEL_ITEM_SUSPENDED_FOR_LAG)
			dellog += "\tSUSPENDED FOR LAG"
		if (I.failures)
			dellog += "\tFailures: [I.failures]"
		if (I.warnfail_count)
			dellog += "\tWarnfail: [I.warnfail_count]"
		if (I.softfail_alert_failures)
			dellog += "\tSoftfail alerts: [I.softfail_alert_failures]"
		dellog += "\tqdel() Count: [I.qdels]"
		dellog += "\tDestroy() Cost: [I.destroy_time]ms"
		if (I.hard_deletes)
			dellog += "\tTotal Hard Deletes: [I.hard_deletes]"
			dellog += "\tTime Spent Hard Deleting: [I.hard_delete_time]ms"
			dellog += "\tHighest Time Spent Hard Deleting: [I.hard_delete_max]ms"
			if (I.hard_deletes_over_threshold)
				dellog += "\tHard Deletes Over Threshold: [I.hard_deletes_over_threshold]"
		if (I.slept_destroy)
			dellog += "\tSleeps: [I.slept_destroy]"
		if (I.no_respect_force)
			dellog += "\tIgnored force: [I.no_respect_force] times"
		if (I.no_hint)
			dellog += "\tNo hint: [I.no_hint] times"
	log_qdel(dellog.Join("\n"))

/datum/controller/subsystem/garbage/fire()
	#ifdef GC_PROFILER
	profiler_fire_count++
	var/profiler_fire_start = TICK_USAGE
	var/profiler_q1 = GetQueueDepth(GC_QUEUE_SOFTCHECK)
	var/profiler_q2 = GetQueueDepth(GC_QUEUE_WARNFAIL)
	var/profiler_q3 = GetQueueDepth(GC_QUEUE_HARDDELETE)
	profiler_sc_checked = 0; profiler_sc_tomb = 0; profiler_sc_yield = FALSE
	profiler_wf_checked = 0; profiler_wf_tomb = 0; profiler_wf_yield = FALSE
	profiler_hd_checked = 0; profiler_hd_tomb = 0; profiler_hd_yield = FALSE
	profiler_hd_budget_ms = 0; profiler_hd_cap = 0; profiler_hd_overflow_mode = FALSE
	profiler_hd_mode = last_hd_mode
	profiler_hd_background = last_hd_background_scheduling
	profiler_hd_yield_ratio = last_hd_yield_ratio
	profiler_hd_mc_clipped = last_hd_mc_clipped
	profiler_compact_events = 0
	var/list/profiler_pass_snap = pass_counts.Copy()
	var/list/profiler_fail_snap = fail_counts.Copy()
	#endif

	// Рантайм внутри del() уносит стек мимо строки, которая гасит hard_deleting_type, и
	// last_task() до конца раунда рапортовал бы о жёстком удалении, которого давно нет.
	// Снимаем метку здесь: к следующему проходу подсистема заведомо не внутри del().
	hard_deleting_type = null

	// Reset per-tick counters at the start of softcheck processing.
	delslasttick = 0
	gcedlasttick = 0
	last_hd_pass_ms = 0
	last_hd_mc_clipped = FALSE
	last_fire_hd_reached = FALSE
	last_fire_hd_yield = FALSE
	#ifdef GC_PROFILER
	profiler_hd_mc_clipped = FALSE
	#endif

	#ifdef GC_PROFILER
	var/profiler_t_sc = TICK_USAGE
	#endif
	var/stop_after_level = HandleLevel(GC_QUEUE_SOFTCHECK)
	#ifdef GC_PROFILER
	var/profiler_sc_ms = TICK_USAGE_TO_MS(profiler_t_sc)
	#endif
	if (state != SS_RUNNING || stop_after_level)
		#ifdef GC_PROFILER
		GCProfilerWriteFire(profiler_q1, profiler_q2, profiler_q3, profiler_sc_ms, -1, -1, profiler_fire_start, profiler_pass_snap, profiler_fail_snap)
		#endif
		FinalizeFireMetrics()
		return

	#ifdef GC_PROFILER
	var/profiler_t_wf = TICK_USAGE
	#endif
	stop_after_level = HandleLevel(GC_QUEUE_WARNFAIL)
	#ifdef GC_PROFILER
	var/profiler_wf_ms = TICK_USAGE_TO_MS(profiler_t_wf)
	#endif
	if (state != SS_RUNNING || stop_after_level)
		#ifdef GC_PROFILER
		GCProfilerWriteFire(profiler_q1, profiler_q2, profiler_q3, profiler_sc_ms, profiler_wf_ms, -1, profiler_fire_start, profiler_pass_snap, profiler_fail_snap)
		#endif
		FinalizeFireMetrics()
		return

	var/hd_fire_start = TICK_USAGE
	stop_after_level = HandleLevel(GC_QUEUE_HARDDELETE)
	last_fire_hd_reached = TRUE
	var/hd_fire_ms = TICK_USAGE_TO_MS(hd_fire_start)
	#ifdef GC_PROFILER
	var/profiler_hd_ms = hd_fire_ms
	#endif
	FinalizeHardDeleteFireMetrics(hd_fire_ms)
	#ifdef GC_PROFILER
	GCProfilerWriteFire(profiler_q1, profiler_q2, profiler_q3, profiler_sc_ms, profiler_wf_ms, profiler_hd_ms, profiler_fire_start, profiler_pass_snap, profiler_fail_snap)
	if (profiler_fire_count % 60 == 0)
		GCProfilerWriteTypes()
	#endif
	if (stop_after_level)
		FinalizeFireMetrics()
		return
	if (state == SS_PAUSED)
		state = SS_RUNNING
		FinalizeFireMetrics()
		return
	// If paused by hard-delete lag, let fire() be re-called next tick normally.
	FinalizeFireMetrics()

/datum/controller/subsystem/garbage/proc/InitQueues()
	if (!isnull(queue_times))
		return // Already initialized (Recover path called us first)
	queue_origin_times = new(GC_QUEUE_COUNT)
	queue_times  = new(GC_QUEUE_COUNT)
	queue_refs   = new(GC_QUEUE_COUNT)
	queue_hints  = new(GC_QUEUE_COUNT)
	queue_types  = new(GC_QUEUE_COUNT)
	queue_heads  = new(GC_QUEUE_COUNT)
	softcheck_filter_heads = list(1, 1)
	pass_counts  = new(GC_QUEUE_COUNT)
	fail_counts  = new(GC_QUEUE_COUNT)
	peak_queue_depths = new(GC_QUEUE_COUNT)
	for (var/i in 1 to GC_QUEUE_COUNT)
		queue_origin_times[i] = list()
		queue_times[i]      = list()
		queue_refs[i]       = list()
		queue_hints[i]      = list()
		queue_types[i]      = list()
		queue_heads[i]      = 1
		pass_counts[i]      = 0
		fail_counts[i]      = 0
		peak_queue_depths[i] = 0

/datum/controller/subsystem/garbage/proc/SaveQueueLevel(level, list/origins, list/times, list/refs, list/hints, list/types)
	queue_origin_times[level] = origins
	queue_times[level] = times
	queue_refs[level] = refs
	queue_hints[level] = hints
	queue_types[level] = types

/datum/controller/subsystem/garbage/proc/GetQueueDepth(level)
	if (level < 1 || level > GC_QUEUE_COUNT)
		return 0
	return max(length(queue_times[level]) - queue_heads[level] + 1, 0)

/datum/controller/subsystem/garbage/proc/GetProcessedQueueSlots(level)
	if (level < 1 || level > GC_QUEUE_COUNT)
		return 0
	return max(queue_heads[level] - 1, 0)

/datum/controller/subsystem/garbage/proc/GetConfiguredHardDeleteBudgetMinMs()
	var/value = CONFIG_GET(number/gc_harddel_budget_min_ms)
	if (!isnum(value) || value <= 0)
		return GC_HARDDEL_BUDGET_MIN_MS
	return value

/datum/controller/subsystem/garbage/proc/GetConfiguredHardDeleteBudgetMaxMs(budget_min_ms = null)
	if (!isnum(budget_min_ms))
		budget_min_ms = GetConfiguredHardDeleteBudgetMinMs()
	var/value = CONFIG_GET(number/gc_harddel_budget_max_ms)
	if (!isnum(value) || value < budget_min_ms)
		return max(budget_min_ms, GC_HARDDEL_BUDGET_MAX_MS)
	return value

/datum/controller/subsystem/garbage/proc/GetConfiguredHardDeleteHoldMaxPerFire(base_cap = null)
	if (!isnum(base_cap))
		base_cap = GetConfiguredHardDeleteMaxPerFire()
	var/value = CONFIG_GET(number/gc_harddel_hold_max_per_fire)
	if (!isnum(value) || value < 1)
		return clamp(GC_HARDDEL_HOLD_MAX_PER_FIRE, 1, max(base_cap, 1))
	return clamp(round(value), 1, max(base_cap, 1))

/datum/controller/subsystem/garbage/proc/GetConfiguredHardDeleteMaxPerFire()
	var/value = CONFIG_GET(number/gc_harddel_max_per_fire)
	if (!isnum(value) || value < 1)
		return max(GC_HARDDEL_MAX_PER_FIRE, 1)
	return round(value)

/datum/controller/subsystem/garbage/proc/GetConfiguredHardDeleteRecoverThreshold()
	var/value = CONFIG_GET(number/gc_harddel_recover_threshold)
	if (!isnum(value) || value < 0)
		return GC_HARDDEL_RECOVER_THRESHOLD
	return round(value)

/datum/controller/subsystem/garbage/proc/GetConfiguredHardDeleteTargetQ3DeltaPerSecond()
	var/value = CONFIG_GET(number/gc_harddel_target_q3_delta_per_second)
	if (!isnum(value))
		return GC_HARDDEL_TARGET_Q3_DELTA_PER_SECOND
	return value

/datum/controller/subsystem/garbage/proc/GetConfiguredHardDeleteModeHysteresisSamples()
	var/value = CONFIG_GET(number/gc_harddel_mode_hysteresis_samples)
	if (!isnum(value) || value < 1)
		return GC_HARDDEL_MODE_HYSTERESIS_SAMPLES
	return round(value)

/datum/controller/subsystem/garbage/proc/GetConfiguredHardDeleteOverflowThreshold()
	var/value = CONFIG_GET(number/gc_harddel_overflow_threshold)
	if (!isnum(value) || value < 0)
		return GC_HARDDEL_OVERFLOW_THRESHOLD
	return round(value)

/datum/controller/subsystem/garbage/proc/GetConfiguredHardDeleteOverflowBudgetMaxMs(budget_max_ms = null)
	if (!isnum(budget_max_ms))
		budget_max_ms = GetConfiguredHardDeleteBudgetMaxMs()
	var/value = CONFIG_GET(number/gc_harddel_overflow_budget_max_ms)
	if (!isnum(value) || value < budget_max_ms)
		return max(budget_max_ms, GC_HARDDEL_OVERFLOW_BUDGET_MAX_MS)
	return value

/datum/controller/subsystem/garbage/proc/GetConfiguredHardDeleteOverflowMaxPerFire(base_cap = null)
	if (!isnum(base_cap))
		base_cap = GetConfiguredHardDeleteMaxPerFire()
	var/value = CONFIG_GET(number/gc_harddel_overflow_max_per_fire)
	if (!isnum(value) || value < base_cap)
		return max(base_cap, GC_HARDDEL_OVERFLOW_MAX_PER_FIRE)
	return round(value)

/datum/controller/subsystem/garbage/proc/GetConfiguredHardDeleteLobbyBudgetMs()
	var/value = CONFIG_GET(number/gc_harddel_lobby_budget_ms)
	if (!isnum(value) || value <= 0)
		return GC_HARDDEL_LOBBY_BUDGET_MS
	return value

/datum/controller/subsystem/garbage/proc/GetConfiguredHardDeleteLobbyMaxPerFire()
	var/value = CONFIG_GET(number/gc_harddel_lobby_max_per_fire)
	if (!isnum(value) || value < 1)
		return max(GC_HARDDEL_LOBBY_MAX_PER_FIRE, 1)
	return round(value)

/datum/controller/subsystem/garbage/proc/GetConfiguredHardDeleteDeferMinMs()
	var/value = CONFIG_GET(number/gc_harddel_defer_min_ms)
	if (!isnum(value) || value < 0)
		return GC_HARDDEL_DEFER_MIN_MS
	return value

/datum/controller/subsystem/garbage/proc/GetConfiguredHardDeleteDeferMax()
	var/value = CONFIG_GET(number/gc_harddel_defer_max)
	if (!isnum(value) || value < 0)
		return GC_HARDDEL_DEFER_MAX
	return round(value)

/// Увидит ли кто-нибудь фриз от del() прямо сейчас.
/datum/controller/subsystem/garbage/proc/HardDeleteFreezeVisible()
	#if defined(TESTING) || defined(UNIT_TESTS) || defined(SPACEMAN_DMM)
	if (!isnull(test_freeze_visible))
		return test_freeze_visible
	#endif
	return length(GLOB.clients) > 0

/**
 * Откладывать ли харддел этой утечки.
 *
 * del() утечки стоит либо доли мс, либо 150-400 мс, и число внешних ссылок этого не
 * предсказывает (раунды 10652-10719: ровно одна у 1329 дешёвых и у 1364 дорогих).
 * Цену задаёт место держателя: кадр спящего прока - даром, переменная атома - пара мс,
 * переменная датума или список - обход кучи. Из DM его не видно, поэтому тип без замера
 * считаем дорогим, а измеренный судим по худшему del(): у людей и призраков бывает и 0.2, и 260 мс.
 *
 * Отложенное перепроверяется каждые GC_HARDDEL_TIMEOUT; не отпущенное сносится без
 * клиентов, в лобби или при переполнении очереди, остальное освобождает ребут.
 * Не откладываем хинты QDEL_HINT_HARDDEL/QUEUE_THEN_HARDDEL и всё сверх потолка.
 */
/datum/controller/subsystem/garbage/proc/ShouldDeferHardDelete(datum/qdel_item/I, refID, hint)
	if (last_hd_mode == GC_HARDDEL_MODE_LOBBY || last_hd_mode == GC_HARDDEL_MODE_OVERFLOW || !HardDeleteFreezeVisible())
		return FALSE
	if (deferred_harddels[refID])
		return TRUE
	var/min_ms = GetConfiguredHardDeleteDeferMinMs()
	if (!min_ms)
		return FALSE
	if (I.hard_deletes && max(I.hard_delete_avg_ms, I.hard_delete_max) < min_ms)
		return FALSE
	if (hint == QDEL_HINT_HARDDEL || hint == QDEL_HINT_QUEUE_THEN_HARDDEL || (I.qdel_flags & QDEL_ITEM_SUSPENDED_FOR_LAG))
		return FALSE
	return length(deferred_harddels) < GetConfiguredHardDeleteDeferMax()

/// Возвращает утечку в стадию харддела ещё на один GC_HARDDEL_TIMEOUT вместо del().
/datum/controller/subsystem/garbage/proc/DeferHardDelete(datum/D, datum/qdel_item/I, refID, hint, origin_time)
	if (!deferred_harddels[refID])
		deferred_harddels[refID] = world.time
		harddels_deferred++
		var/cost_note = I.hard_deletes ? "del() типа в среднем [round(I.hard_delete_avg_ms, 0.1)]мс" : "del() типа ещё не измерен"
		log_harddel("## GC: харддел отложен [D.type]: [cost_note], ждут [length(deferred_harddels)]")
	RequeueHardDelete(D, refID, hint, origin_time)

/// Снова ставит утечку в стадию харддела. Queue() сдвигает gc_destroyed, а по нему
/// окно GC-фейлов узнаёт объект для скана держателей - метку переносим вместе с ним.
/datum/controller/subsystem/garbage/proc/RequeueHardDelete(datum/D, refID, hint, origin_time)
	var/old_mark = D.gc_destroyed
	Queue(D, GC_QUEUE_HARDDELETE, hint, origin_time)
	if (!GLOB.gc_failure_cache)
		return
	var/datum/gc_failure_viewer/gc_failure_entry/entry = GLOB.gc_failure_cache.failures_by_ref[refID]
	if (entry?.target_gc_destroyed == old_mark)
		entry.target_gc_destroyed = D.gc_destroyed

/datum/controller/subsystem/garbage/proc/GetHardDeleteModeText(mode = null)
	if (!isnum(mode))
		mode = last_hd_mode
	switch (mode)
		if (GC_HARDDEL_MODE_HOLD)
			return "HOLD"
		if (GC_HARDDEL_MODE_RECOVER)
			return "RECOVER"
		if (GC_HARDDEL_MODE_OVERFLOW)
			return "OVERFLOW"
		if (GC_HARDDEL_MODE_LOBBY)
			return "LOBBY"
	return "UNKNOWN"

/datum/controller/subsystem/garbage/proc/GetHardDeleteMode(queue_depth)
	// During lobby, always use aggressive mode — there's tons of spare CPU.
	if (Master.current_runlevel == RUNLEVEL_LOBBY)
		return GC_HARDDEL_MODE_LOBBY

	var/overflow_threshold = GetConfiguredHardDeleteOverflowThreshold()
	if (queue_depth >= overflow_threshold)
		return GC_HARDDEL_MODE_OVERFLOW

	var/recover_threshold = GetConfiguredHardDeleteRecoverThreshold()
	if (queue_depth >= recover_threshold)
		return GC_HARDDEL_MODE_RECOVER

	if (queue_depth <= 0)
		return GC_HARDDEL_MODE_HOLD

	if (!last_queue_health_window_ds)
		return GC_HARDDEL_MODE_RECOVER

	if (last_hd_mode == GC_HARDDEL_MODE_HOLD)
		return last_hd_hold_sample_eligible ? GC_HARDDEL_MODE_HOLD : GC_HARDDEL_MODE_RECOVER

	if (hd_hold_eligibility_streak >= GetConfiguredHardDeleteModeHysteresisSamples())
		return GC_HARDDEL_MODE_HOLD

	return GC_HARDDEL_MODE_RECOVER

/datum/controller/subsystem/garbage/proc/ApplyHardDeleteMode(mode)
	last_hd_mode = mode
	last_hd_overflow_mode = (mode == GC_HARDDEL_MODE_OVERFLOW)
	last_hd_background_scheduling = (mode == GC_HARDDEL_MODE_HOLD)
	if (last_hd_background_scheduling)
		flags |= SS_BACKGROUND
	else
		flags &= ~SS_BACKGROUND

/datum/controller/subsystem/garbage/proc/FinalizeHardDeleteFireMetrics(hd_ms)
	last_hd_pass_ms = hd_ms
	if (!last_fire_hd_reached)
		last_hd_mc_clipped = FALSE
		return

	var/yielded = last_fire_hd_yield ? 1 : 0
	if (length(harddel_yield_history) >= GC_HARDDEL_YIELD_HISTORY_SIZE)
		harddel_yield_total -= harddel_yield_history[1]
		harddel_yield_history.Cut(1, 2)
	harddel_yield_history += yielded
	harddel_yield_total += yielded
	last_hd_yield_ratio = harddel_yield_total / max(length(harddel_yield_history), 1)
	last_hd_mc_clipped = (last_hd_yield_ratio >= 0.5) && (hd_ms > 0.1) && (hd_ms < last_hd_budget_ms * 0.9)

	#ifdef GC_PROFILER
	profiler_hd_mode = last_hd_mode
	profiler_hd_background = last_hd_background_scheduling
	profiler_hd_yield_ratio = last_hd_yield_ratio
	profiler_hd_mc_clipped = last_hd_mc_clipped
	#endif

/datum/controller/subsystem/garbage/proc/FinalizeFireMetrics()
	if (++queue_depth_sample_counter >= GC_DEPTH_SAMPLE_INTERVAL)
		queue_depth_sample_counter = 0
		var/list/sample = list(world.time)
		for (var/level in 1 to GC_QUEUE_COUNT)
			sample += GetQueueDepth(level)
		if (length(queue_depth_history) >= GC_DEPTH_HISTORY_SIZE)
			queue_depth_history.Cut(1, 2)
		queue_depth_history += list(sample)

		var/current_q3_depth = sample[GC_QUEUE_HARDDELETE + 1]
		var/datum/qdel_item/gas_item = GetItem(/datum/gas_mixture)
		var/current_gas_qdels = gas_item ? gas_item.qdels : 0
		var/current_gas_harddels = gas_item ? gas_item.hard_deletes : 0
		var/sample_window_ds = world.time - last_queue_health_sample_time
		if (last_queue_health_sample_time && sample_window_ds > 0)
			last_queue_health_window_ds = sample_window_ds
			last_q3_depth_delta = current_q3_depth - last_q3_depth_sample
			last_q3_depth_delta_per_second = last_q3_depth_delta / (sample_window_ds / 10)
			gas_mixture_qdel_rate_per_second = (current_gas_qdels - last_gas_mixture_qdel_sample) / (sample_window_ds / 10)
			gas_mixture_harddel_rate_per_second = (current_gas_harddels - last_gas_mixture_harddel_sample) / (sample_window_ds / 10)
			last_hd_hold_sample_eligible = \
				current_q3_depth < GetConfiguredHardDeleteRecoverThreshold() && \
				last_q3_depth_delta_per_second <= GetConfiguredHardDeleteTargetQ3DeltaPerSecond() && \
				(gas_mixture_qdel_rate_per_second <= 0 || gas_mixture_harddel_rate_per_second <= gas_mixture_qdel_rate_per_second)
			if (last_hd_hold_sample_eligible)
				hd_hold_eligibility_streak = min(hd_hold_eligibility_streak + 1, GetConfiguredHardDeleteModeHysteresisSamples())
			else
				hd_hold_eligibility_streak = 0
		last_queue_health_sample_time = world.time
		last_q3_depth_sample = current_q3_depth
		last_gas_mixture_qdel_sample = current_gas_qdels
		last_gas_mixture_harddel_sample = current_gas_harddels

	// Update confirmed leak EMA roughly every 60 seconds (60 fires at 1s interval).
	leak_rate_fires++
	if (leak_rate_fires >= 60)
		var/new_rate = leak_rate_fail_accumulator // failures per 60 fires ≈ per minute
		leak_rate_avg = leak_rate_avg * 0.7 + new_rate * 0.3
		leak_rate_fail_accumulator = 0
		leak_rate_fires = 0

/datum/controller/subsystem/garbage/proc/PushRecentFailure(type_path, level, hint, external_refs = -1)
	if (length(recent_failures) >= GC_FAILURE_RING_SIZE)
		recent_failures.Cut(1, 2)
	recent_failures += list(list(world.time, "[type_path]", level, hint, external_refs))

/datum/controller/subsystem/garbage/proc/PushWarnfailTime(datum/qdel_item/I)
	if (!I.failure_times)
		I.failure_times = list()
	if (length(I.failure_times) >= 10)
		I.failure_times.Cut(1, 2)
	I.failure_times += world.time

// ============================================================
// Queue engine
// ============================================================

/// Process all pending expired entries at the given queue level.
/// Uses tombstoning + head-pointer advancement — no static vars, safe across runtimes.
/datum/controller/subsystem/garbage/proc/HandleLevel(level)
	. = FALSE
	var/cut_off_time = world.time - collection_timeout[level]
	var/list/O = queue_origin_times[level]
	var/list/T = queue_times[level]
	var/list/R = queue_refs[level]
	var/list/H = queue_hints[level]
	var/list/Y = queue_types[level]
	var/head = queue_heads[level]
	var/qlen = length(T)
	// Hard-delete controller: fixed per-mode budgets/caps, with mode chosen from queue-health samples.
	var/hd_level_start = 0
	var/hd_budget = 0
	var/hd_count = 0
	var/hd_mode = GC_HARDDEL_MODE_HOLD
	var/hd_cap = GC_HARDDEL_MAX_PER_FIRE
	if (level == GC_QUEUE_HARDDELETE)
		var/hd_budget_min = GetConfiguredHardDeleteBudgetMinMs()
		var/hd_budget_max = GetConfiguredHardDeleteBudgetMaxMs(hd_budget_min)
		var/hd_overflow_budget_max = GetConfiguredHardDeleteOverflowBudgetMaxMs(hd_budget_max)
		hd_cap = GetConfiguredHardDeleteMaxPerFire()
		var/hd_hold_cap = GetConfiguredHardDeleteHoldMaxPerFire(hd_cap)
		var/hd_overflow_cap = GetConfiguredHardDeleteOverflowMaxPerFire(hd_cap)
		hd_level_start = TICK_USAGE
		var/queue_depth = max(qlen - head + 1, 0)
		hd_mode = GetHardDeleteMode(queue_depth)
		ApplyHardDeleteMode(hd_mode)
		switch (hd_mode)
			if (GC_HARDDEL_MODE_LOBBY)
				hd_budget = GetConfiguredHardDeleteLobbyBudgetMs()
				hd_cap = GetConfiguredHardDeleteLobbyMaxPerFire()
			if (GC_HARDDEL_MODE_HOLD)
				hd_budget = hd_budget_min
				hd_cap = hd_hold_cap
			if (GC_HARDDEL_MODE_RECOVER)
				hd_budget = hd_budget_max
			if (GC_HARDDEL_MODE_OVERFLOW)
				hd_budget = hd_overflow_budget_max
				hd_cap = hd_overflow_cap
		last_hd_budget_ms = hd_budget
		last_hd_cap = hd_cap
		#ifdef GC_PROFILER
		profiler_hd_budget_ms = hd_budget
		profiler_hd_cap = hd_cap
		profiler_hd_mode = hd_mode
		profiler_hd_background = last_hd_background_scheduling
		profiler_hd_overflow_mode = (hd_mode == GC_HARDDEL_MODE_OVERFLOW)
		#endif

	for (var/i in head to qlen)
		var/entry_time = T[i]
		if (isnull(entry_time)) // Tombstoned slot — already processed
			head = i + 1
			#ifdef GC_PROFILER
			switch (level)
				if (GC_QUEUE_SOFTCHECK)
					profiler_sc_tomb++
				if (GC_QUEUE_WARNFAIL)
					profiler_wf_tomb++
				if (GC_QUEUE_HARDDELETE)
					profiler_hd_tomb++
			#endif
			if (MC_TICK_CHECK || (hd_level_start && TICK_USAGE_TO_MS(hd_level_start) > hd_budget && pause()))
				SaveQueueLevel(level, O, T, R, H, Y)
				queue_heads[level] = head
				if (level == GC_QUEUE_HARDDELETE)
					last_fire_hd_yield = TRUE
				#ifdef GC_PROFILER
				switch (level)
					if (GC_QUEUE_SOFTCHECK)
						profiler_sc_yield = TRUE
					if (GC_QUEUE_WARNFAIL)
						profiler_wf_yield = TRUE
					if (GC_QUEUE_HARDDELETE)
						profiler_hd_yield = TRUE
				#endif
				return
			continue

		if (entry_time > cut_off_time)
			break // All remaining entries are newer; nothing more to do this fire

		var/origin_time = O[i]
		if (isnull(origin_time))
			origin_time = entry_time
		var/datum/D = R[i]
		// refcount() раньше чтения D.gc_destroyed: чтение вара через объект держит его во временном слоте кадра.
		var/collected = isnull(D) || refcount(D) == GC_QUEUE_ONLY_REFS || D.gc_destroyed != entry_time
		var/queued_hint = H[i]
		var/queued_type = Y[i]
		// REF-строка нужна только утечкам стадии харддела: отложенные хардделы ключуются по ней.
		var/refID

		// Pre-flight check for hard-delete: don't start an expensive del() if budget is tight.
		// Must happen BEFORE tombstoning — if we yield here, the entry stays intact for next fire.
		// Отложенная запись стоит копейки: бюджет и потолок del() на неё не тратим.
		var/defer_harddel = FALSE
		if (hd_level_start && !collected)
			refID = REF(D)
			var/datum/qdel_item/harddel_item = GetOrCreateItem(D.type)
			defer_harddel = ShouldDeferHardDelete(harddel_item, refID, queued_hint)
			var/type_avg_ms = harddel_item.hard_delete_avg_ms
			var/bootstrap_delete = (hd_count == 0) && ((type_avg_ms <= 0) || (hd_mode != GC_HARDDEL_MODE_HOLD))
			if (!bootstrap_delete && !defer_harddel)
				if (hd_count >= hd_cap)
					SaveQueueLevel(level, O, T, R, H, Y)
					queue_heads[level] = head
					MaybeCompact(level, head)
					return
				var/remaining = hd_budget - TICK_USAGE_TO_MS(hd_level_start)
				var/estimated_next_cost = (type_avg_ms > 0) ? type_avg_ms : max(harddel_ms_avg, 4)
				if (remaining < estimated_next_cost * 1.25)
					SaveQueueLevel(level, O, T, R, H, Y)
					queue_heads[level] = head
					MaybeCompact(level, head)
					return

		// Tombstone immediately so re-entrant qdels don't double-process this slot
		O[i] = null
		T[i] = null
		R[i] = null
		H[i] = null
		Y[i] = null
		head = i + 1

		#ifdef GC_PROFILER
		switch (level)
			if (GC_QUEUE_SOFTCHECK)
				profiler_sc_checked++
			if (GC_QUEUE_WARNFAIL)
				profiler_wf_checked++
			if (GC_QUEUE_HARDDELETE)
				profiler_hd_checked++
		#endif

		if (collected)
			// GC succeeded — nothing but this slot held the object
			gcedlasttick++
			totalgcs++
			pass_counts[level]++
			if (D && (length(reference_find_on_fail) || (hd_level_start && length(deferred_harddels))))
				refID = REF(D)
				reference_find_on_fail -= refID
				if (hd_level_start && deferred_harddels[refID])
					harddels_avoided++
					log_harddel("## GC: харддел не понадобился [queued_type]: собрался сам через [round((world.time - deferred_harddels[refID]) / 10)]с ожидания")
					deferred_harddels -= refID
		else
			if (hd_level_start && !defer_harddel)
				hd_count++
			fail_counts[level]++
			if (OnLevelFail(D, level, refID, origin_time, queued_hint))
				SaveQueueLevel(level, O, T, R, H, Y)
				queue_heads[level] = head
				MaybeCompact(level, head)
				return TRUE

		if (MC_TICK_CHECK || (hd_level_start && TICK_USAGE_TO_MS(hd_level_start) > hd_budget && pause()))
			SaveQueueLevel(level, O, T, R, H, Y)
			queue_heads[level] = head
			MaybeCompact(level, head)
			if (level == GC_QUEUE_HARDDELETE)
				last_fire_hd_yield = TRUE
			#ifdef GC_PROFILER
			switch (level)
				if (GC_QUEUE_SOFTCHECK)
					profiler_sc_yield = TRUE
				if (GC_QUEUE_WARNFAIL)
					profiler_wf_yield = TRUE
				if (GC_QUEUE_HARDDELETE)
					profiler_hd_yield = TRUE
			#endif
			return

	SaveQueueLevel(level, O, T, R, H, Y)
	queue_heads[level] = head
	MaybeCompact(level, head)
	if (level != GC_QUEUE_SOFTCHECK)
		return
	FilterSoftcheck(1, GC_SOFTCHECK_FILTER_DELAY)
	if (state == SS_RUNNING)
		FilterSoftcheck(2, GC_SOFTCHECK_RECHECK_DELAY)

/**
 * Отпускает записи softcheck старше delay, которые держит одна очередь.
 * Иначе каждый qdel-нутый объект жил бы GC_SOFTCHECK_TIMEOUT и был бы виден в `for(... in world)`.
 * Повторная проверка ловит объекты, которые держал другой удалённый объект из более поздней записи.
 */
/datum/controller/subsystem/garbage/proc/FilterSoftcheck(cursor, delay)
	var/cut_off_time = world.time - min(delay, collection_timeout[GC_QUEUE_SOFTCHECK])
	var/list/O = queue_origin_times[GC_QUEUE_SOFTCHECK]
	var/list/T = queue_times[GC_QUEUE_SOFTCHECK]
	var/list/R = queue_refs[GC_QUEUE_SOFTCHECK]
	var/list/H = queue_hints[GC_QUEUE_SOFTCHECK]
	var/list/Y = queue_types[GC_QUEUE_SOFTCHECK]
	var/qlen = length(T)
	var/start = max(softcheck_filter_heads[cursor], queue_heads[GC_QUEUE_SOFTCHECK])
	softcheck_filter_heads[cursor] = start
	for (var/i in start to qlen)
		var/entry_time = T[i]
		if (!isnull(entry_time))
			if (entry_time > cut_off_time)
				return
			var/datum/D = R[i]
			// Без чтения варов D: чтение через объект держит его во временном слоте кадра.
			if (D && refcount(D) == GC_QUEUE_ONLY_REFS)
				O[i] = null
				T[i] = null
				R[i] = null
				H[i] = null
				Y[i] = null
				gcedlasttick++
				totalgcs++
				pass_counts[GC_QUEUE_SOFTCHECK]++
				if (length(reference_find_on_fail))
					reference_find_on_fail -= REF(D)
		softcheck_filter_heads[cursor] = i + 1
		if (MC_TICK_CHECK)
			return

/// Handles a GC failure at the given queue level — logs, notifies, and escalates.
/datum/controller/subsystem/garbage/proc/OnLevelFail(datum/D, level, refID, origin_time, hint)
	. = FALSE
	var/type = D.type
	var/datum/qdel_item/I = GetOrCreateItem(type)
	// D держат локаль HandleLevel и наш аргумент; остальное - внешние держатели.
	var/external_refs = max(refcount(D) - GC_FAIL_PATH_INTERNAL_REFS, 0)
	if (isnull(refID) && (level != GC_QUEUE_SOFTCHECK || length(reference_find_on_fail)))
		refID = REF(D)

	switch (level)
		if (GC_QUEUE_SOFTCHECK)
			I.failures++
			PushRecentFailure(type, GC_QUEUE_SOFTCHECK, hint, external_refs)

			var/extra_name = leaked_display_name(D)

			// SLOWDESTROY types are expected to miss softcheck — skip noisy testing output.
			#ifdef TESTING
			if (hint != QDEL_HINT_SLOWDESTROY && !(I.qdel_flags & QDEL_ITEM_SKIP_REFSCAN))
				for (var/c in GLOB.admins)
					var/client/admin = c
					if (!check_rights_for(admin, R_ADMIN))
						continue
					to_chat(admin, "## TESTING: GC: -- [ADMIN_VV(D)] | [type][extra_name] не собрался (softcheck) --")
			#endif

			// SOFTFAIL_ALERT types notify admins as soon as they miss the normal softcheck window.
			if (hint == QDEL_HINT_SOFTFAIL_ALERT)
				I.softfail_alert_failures++
				gc_notify_opted_admins("GC softcheck alert: [type][extra_name] не собрался за [GC_SOFTCHECK_TIMEOUT / 10]с")

			// Точечные запросы (qdel_and_find_ref_if_fail, IFFAIL_FINDREFERENCE) работают в любом режиме.
			var/should_yield_for_scan = FALSE
			if (reference_find_on_fail[refID])
				// Запись снимается всегда: BYOND переиспользует ref-строки, и застрявший
				// ключ SKIP_REFSCAN-типа позже запустил бы скан по чужому датуму.
				reference_find_on_fail -= refID
				if (!(I.qdel_flags & QDEL_ITEM_SKIP_REFSCAN))
					should_yield_for_scan = TRUE
					ScheduleReferenceScan(D, external_refs > 0 ? external_refs : INFINITY)
			// Type-wide fast reftrack is a diagnostic aid; do not stall the whole GC pass for it.
			else if (GetReftrackMode() != GC_REFTRACK_OFF && (I.qdel_flags & QDEL_ITEM_FAST_REFTRACK) && !(I.qdel_flags & QDEL_ITEM_SKIP_REFSCAN))
				TryAutoScan(D, external_refs)

			if (hint == QDEL_HINT_QUEUE_THEN_HARDDEL)
				// Skip warnfail stage — no log_world, no admin notifications, no gc_failure_cache.
				Queue(D, GC_QUEUE_HARDDELETE, hint, origin_time)
			else
				Queue(D, GC_QUEUE_WARNFAIL, hint, origin_time)

			if (should_yield_for_scan)
				return TRUE

		if (GC_QUEUE_WARNFAIL)
			I.warnfail_count++
			PushWarnfailTime(I)
			leak_rate_fail_accumulator++
			PushRecentFailure(type, GC_QUEUE_WARNFAIL, hint, external_refs)
			var/extra_name = leaked_display_name(D)
			var/prompt_note = ""
			if (ismob(D))
				var/mob/leaked_mob = D
				if (leaked_mob.pending_native_prompts > 0)
					prompt_note = ", висящих нативных промптов: [leaked_mob.pending_native_prompts]"
			var/list/client_probe_state = list(GC_CLIENT_PROBE_NEEDED = FALSE)
			var/failure_context = build_warnfail_context(D, FALSE, client_probe_state)
			log_world("## GC: -- \ref[D] | [type][extra_name] не собрался (warnfail, ~[round((GC_SOFTCHECK_TIMEOUT + GC_WARNFAIL_TIMEOUT) / 10)]с, внешних ссылок: [external_refs][prompt_note][failure_context]) --")
			gc_notify_opted_admins("GC утечка: [type][extra_name] - [refID] не собрался за ~[round((GC_SOFTCHECK_TIMEOUT + GC_WARNFAIL_TIMEOUT) / 10)]с, внешних ссылок: [external_refs]")
			var/datum/gc_failure_viewer/gc_failure_entry/logged_failure = GLOB.gc_failure_cache.log_gc_failure(D, type, refID, origin_time, hint, external_refs)
			// Подтверждённая утечка - момент для авто-скана держателей (гейт рантайм-режимом).
			var/reftrack_mode_now = GetReftrackMode()
			if (!(I.qdel_flags & QDEL_ITEM_SKIP_REFSCAN) && (reftrack_mode_now == GC_REFTRACK_ALL || (reftrack_mode_now == GC_REFTRACK_FLAGGED && (I.qdel_flags & QDEL_ITEM_FAST_REFTRACK))))
				TryAutoScan(D, external_refs)
			Queue(D, GC_QUEUE_HARDDELETE, hint, origin_time)
			// Queue() advances gc_destroyed to the harddelete-stage timestamp.
			// Keep the viewer's identity marker in sync so its on-demand refscan
			// can still resolve this exact datum without accepting a reused ref.
			if(logged_failure)
				logged_failure.target_gc_destroyed = D.gc_destroyed
			if(client_probe_state[GC_CLIENT_PROBE_NEEDED] && I.warnfail_count <= GC_WARNFAIL_CLIENT_PROBE_PER_TYPE)
				addtimer(CALLBACK(src, PROC_REF(probe_warnfail_clients), refID, type, D.gc_destroyed), 0)

		if (GC_QUEUE_HARDDELETE)
			if (I.qdel_flags & QDEL_ITEM_SUSPENDED_FOR_LAG)
				// Suspended types stay visible by renewing their harddelete-stage timer instead of deleting.
				// This creates one new live slot per timeout interval and leaves a tombstoned prefix behind,
				// but MaybeCompact() bounds that growth once the processed prefix gets large enough.
				RequeueHardDelete(D, refID, hint, origin_time)
				return
			if (ShouldDeferHardDelete(I, refID, hint))
				DeferHardDelete(D, I, refID, hint, origin_time)
				return
			if (deferred_harddels[refID])
				harddels_deferred_deleted++
				var/reason = "переполнение очереди"
				if (last_hd_mode == GC_HARDDEL_MODE_LOBBY)
					reason = "лобби"
				else if (!HardDeleteFreezeVisible())
					reason = "игроков нет"
				log_harddel("## GC: отложенный харддел снесён [type]: ждал [round((world.time - deferred_harddels[refID]) / 10)]с, [reason]")
				deferred_harddels -= refID
			HardDelete(D)

/datum/controller/subsystem/garbage/proc/probe_warnfail_clients(ref_id, expected_type, destroyed_at)
	var/datum/target = locate(ref_id)
	if(isnull(target) || target.type != expected_type || target.gc_destroyed != destroyed_at)
		return FALSE
	var/list/hits = find_client_references(target, quiet = TRUE)
	log_world("## GC: клиентский поиск [ref_id] | [expected_type]: [length(hits) ? hits.Join("; ") : "держателей не найдено"]")
	return TRUE

/// Compact the dead prefix of a queue level if enough tombstoned entries have accumulated.
/datum/controller/subsystem/garbage/proc/MaybeCompact(level, head)
	if (head <= GC_COMPACT_THRESHOLD)
		return
	#ifdef GC_PROFILER
	var/profiler_compact_start = TICK_USAGE
	#endif
	var/list/origins = queue_origin_times[level]
	var/list/times = queue_times[level]
	var/list/refs  = queue_refs[level]
	var/list/hints = queue_hints[level]
	var/list/types = queue_types[level]
	#ifdef GC_PROFILER
	var/profiler_old_len = length(times)
	#endif
	origins.Cut(1, head)
	times.Cut(1, head)
	refs.Cut(1, head)
	hints.Cut(1, head)
	types.Cut(1, head)
	SaveQueueLevel(level, origins, times, refs, hints, types)
	queue_heads[level] = 1
	if (level == GC_QUEUE_SOFTCHECK)
		for (var/cursor in 1 to length(softcheck_filter_heads))
			softcheck_filter_heads[cursor] = max(softcheck_filter_heads[cursor] - (head - 1), 1)
	#ifdef GC_PROFILER
	profiler_compact_events++
	rustg_log_write("data/logs/gc_profiler_compact.csv", "[world.time],[level],[head],[profiler_old_len],[round(TICK_USAGE_TO_MS(profiler_compact_start), 0.01)]\n", "false")
	#endif

/// Enqueue a datum for GC checking at the given level.
/datum/controller/subsystem/garbage/proc/Queue(datum/D, level = GC_QUEUE_SOFTCHECK, qdel_hint = null, origin_time = null, queued_at = null)
	if (isnull(D))
		return
	if (level > GC_QUEUE_COUNT)
		HardDelete(D)
		return
	if (isnull(queued_at))
		queued_at = world.time
	if (!queued_at)
		queued_at = GC_DESTROYED_AT_WORLD_START
	if (isnull(origin_time))
		origin_time = queued_at
	D.gc_destroyed = queued_at

	var/list/O = queue_origin_times[level]
	var/list/T = queue_times[level]
	var/list/R = queue_refs[level]
	var/list/H = queue_hints[level]
	var/list/Y = queue_types[level]
	O += origin_time
	T += queued_at
	R += D
	H += qdel_hint
	Y += "[D.type]"
	SaveQueueLevel(level, O, T, R, H, Y)

	// Track peak live depth
	var/depth = GetQueueDepth(level)
	if (depth > peak_queue_depths[level])
		peak_queue_depths[level] = depth

/// Returns the datum currently represented by the queue slot, or null if the slot is stale.
/// held_only: и null, если датум держит только сама очередь (он уже собрался бы).
/datum/controller/subsystem/garbage/proc/GetQueuedDatum(level, index, held_only = FALSE)
	if (level < 1 || level > GC_QUEUE_COUNT)
		return null
	var/list/refs = queue_refs[level]
	if (index < 1 || index > length(refs))
		return null
	var/datum/D = refs[index]
	if (isnull(D) || (held_only && refcount(D) == GC_QUEUE_ONLY_REFS))
		return null
	var/list/times = queue_times[level]
	var/queued_at = times[index]
	if (isnull(queued_at) || D.gc_destroyed != queued_at)
		return null
	return D

/// Сколько уровней очереди держат датум в слоте; EXTERNAL_REFCOUNT вычитает эти ссылки.
/datum/controller/subsystem/garbage/proc/CountQueueSlots(datum/D)
	if (!D?.gc_destroyed || !queue_refs)
		return 0
	. = 0
	for (var/level in 1 to GC_QUEUE_COUNT)
		var/list/refs = queue_refs[level]
		if (D in refs)
			.++

/// Лежит ли в очереди level датум с этой REF-строкой. Для тестов и отладки: locate() годится, пока слот держит датум.
/datum/controller/subsystem/garbage/proc/IsRefQueued(level, ref_id)
	var/datum/D = locate(ref_id)
	return !isnull(D) && (D in queue_refs[level])

/// Imports queued entries while preserving both original qdel time and current stage time.
/datum/controller/subsystem/garbage/proc/RecoverQueueEntries(list/source_refs, list/source_times, list/source_origin_times, list/source_hints, list/source_heads)
	if (!islist(source_refs) || !islist(source_times) || !islist(source_hints) || !islist(source_heads))
		return
	for (var/i in 1 to min(length(source_refs), GC_QUEUE_COUNT))
		var/list/old_refs = source_refs[i]
		var/list/old_times = source_times[i]
		var/list/old_origins = islist(source_origin_times) && i <= length(source_origin_times) ? source_origin_times[i] : null
		var/list/old_hints = source_hints[i]
		var/old_head = source_heads[i]
		if (!islist(old_refs) || !islist(old_times) || !islist(old_hints))
			continue
		if (!isnum(old_head))
			old_head = 1
		for (var/j in old_head to length(old_refs))
			if (isnull(old_refs[j]) || isnull(old_times[j]))
				continue
			var/datum/D = old_refs[j]
			if (D.gc_destroyed == old_times[j])
				var/origin_time = islist(old_origins) && j <= length(old_origins) && !isnull(old_origins[j]) ? old_origins[j] : old_times[j]
				Queue(D, i, old_hints[j], origin_time, old_times[j])

/// Force-delete an object that failed to GC gracefully.
/// Separated into its own proc for profiling clarity.
/datum/controller/subsystem/garbage/proc/HardDelete(datum/D)
	++delslasttick
	++totaldels
	var/type = D.type
	var/refID = "\ref[D]"

	var/tick_usage = TICK_USAGE
	hard_deleting_type = type
	del(D)
	hard_deleting_type = null
	tick_usage = TICK_USAGE_TO_MS(tick_usage)

	var/datum/qdel_item/I = GetOrCreateItem(type)
	I.hard_deletes++
	I.hard_delete_time += tick_usage
	I.hard_delete_avg_ms = I.hard_delete_time / max(I.hard_deletes, 1)
	if (tick_usage > I.hard_delete_max)
		I.hard_delete_max = tick_usage
	if (tick_usage > highest_del_ms)
		highest_del_ms = tick_usage
		highest_del_type_string = "[type]"

	// Update hard-del EMA (simple running average per fire cycle)
	if (harddel_ms_avg <= 0)
		harddel_ms_avg = tick_usage
	else
		harddel_ms_avg = harddel_ms_avg * 0.9 + tick_usage * 0.1

	// Recent hard deletes ring buffer
	if (length(recent_hard_deletes) >= GC_HARDDEL_RING_SIZE)
		recent_hard_deletes.Cut(1, 2)
	recent_hard_deletes += list(list(world.time, "[type]", round(tick_usage, 0.1)))

	LogHardDelete("[type]", tick_usage)

	var/time = MS2DS(tick_usage)
	if (time > 0.1 SECONDS)
		postpone(time)
	var/threshold = CONFIG_GET(number/hard_deletes_overrun_threshold)
	if (threshold && (time > threshold SECONDS))
		if (!(I.qdel_flags & QDEL_ITEM_ADMINS_WARNED))
			log_game("Error: [type]([refID]) took longer than [threshold] seconds to delete (took [round(time/10, 0.1)] seconds to delete)")
			message_admins("Error: [type]([refID]) took longer than [threshold] seconds to delete (took [round(time/10, 0.1)] seconds to delete).")
			I.qdel_flags |= QDEL_ITEM_ADMINS_WARNED
		I.hard_deletes_over_threshold++
		var/overrun_limit = CONFIG_GET(number/hard_deletes_overrun_limit)
		if (overrun_limit && I.hard_deletes_over_threshold >= overrun_limit)
			I.qdel_flags |= QDEL_ITEM_SUSPENDED_FOR_LAG

/**
 * Пишет харддел в harddels.log.
 *
 * До этого в файл писал только рефтрекер, и при выключенном gc_reftrack_mode он за
 * весь раунд оставался пустым - в раунде 9847 при пяти хардделах по ~169мс там не было
 * ни строчки, и связать спайк в слоте Garbage с конкретным типом было нечем.
 *
 * Дорогие (от GC_HARDDEL_LOG_THRESHOLD_MS) пишутся поимённо и сразу - это они рвут тик.
 * Дешёвые копятся и уходят одной сводкой, чтобы поток мелких удалений не залил лог.
 */
/datum/controller/subsystem/garbage/proc/LogHardDelete(type_string, cost_ms)
	if (cost_ms >= GC_HARDDEL_LOG_THRESHOLD_MS)
		log_harddel("## HARD DELETE [type_string]: [round(cost_ms, 0.1)]мс, очередь харддела: [GetQueueDepth(GC_QUEUE_HARDDELETE)]")
		return

	harddel_log_pending_count++
	harddel_log_pending_ms += cost_ms
	harddel_log_pending_types[type_string] += 1
	// Первый дешёвый харддел раунда только заводит окно: сводить нечего.
	if (!harddel_log_last_flush)
		harddel_log_last_flush = world.time
		return
	if (world.time - harddel_log_last_flush < GC_HARDDEL_LOG_AGGREGATE_INTERVAL)
		return
	FlushHardDeleteLogSummary()

/// Сбрасывает накопленную сводку по дешёвым хардделам в harddels.log.
/datum/controller/subsystem/garbage/proc/FlushHardDeleteLogSummary()
	harddel_log_last_flush = world.time
	if (!harddel_log_pending_count)
		return
	var/list/parts = list()
	var/skipped_types = 0
	for (var/type_string in harddel_log_pending_types)
		if (length(parts) >= GC_HARDDEL_LOG_SUMMARY_MAX_TYPES)
			skipped_types++
			continue
		parts += "[type_string] x[harddel_log_pending_types[type_string]]"
	var/tail = skipped_types ? " (и ещё [skipped_types] типов)" : ""
	log_harddel("## HARD DELETE сводка (дешевле [GC_HARDDEL_LOG_THRESHOLD_MS]мс): [harddel_log_pending_count] шт на [round(harddel_log_pending_ms, 0.1)]мс | [parts.Join(", ")][tail]")
	harddel_log_pending_count = 0
	harddel_log_pending_ms = 0
	harddel_log_pending_types = list()

/// Sends a GC notification message only to admins who have opted into leak notifications.
/datum/controller/subsystem/garbage/proc/gc_notify_opted_admins(msg)
	for (var/c in GLOB.admins)
		var/client/admin = c
		if (!check_rights_for(admin, R_DEBUG))
			continue
		if (!admin.gc_leak_notify)
			continue
		to_chat(admin, "<span class='warning'>[msg]</span>")

/**
 * Дешёвый контекст-снапшот для строки warnfail: только прямые улики без ref-сканов.
 * Ловит самые частые классы держателей: не вынутый из loc/vis_contents предмет,
 * экран, оставшийся в client.screen живого клиента, живые таймеры с колбеком на датум,
 * забытый STOP_PROCESSING, бакл-связки мобов. Зовётся только на редких warnfail'ах -
 * стоимость не влияет на тик.
 */
/// Имя в строке утечки: у атома его name, у интерфейса tgui - сам интерфейс, его Destroy не обнуляет.
/datum/controller/subsystem/garbage/proc/leaked_display_name(datum/D)
	if (isatom(D))
		var/atom/A = D
		return " \"[A.name]\""
	if (istype(D, /datum/tgui))
		var/datum/tgui/ui = D
		return " \"[ui.interface]\""
	return ""

/datum/controller/subsystem/garbage/proc/build_warnfail_context(datum/D, allow_client_probe = TRUE, list/client_probe_state)
	var/list/notes = list()
	// D.active_timers после Destroy всегда null, а таймер чужого датума с D в аргументах
	// колбека там и не значился - поэтому смотрим колесо целиком.
	var/timer_holder = SStimer.describe_timer_holding(D)
	if (timer_holder)
		notes += "таймер: [timer_holder]"
	if (D.datum_flags & DF_ISPROCESSING)
		notes += "DF_ISPROCESSING всё ещё стоит"
	// datum/Destroy сам снимает все подписки - непустой signal_procs ПОСЛЕ Destroy
	// означает регистрацию после qdel; цели этих подписок держат датум в comp_lookup.
	// Гейт по gc_destroyed: у живого датума подписки штатны и уликой не являются.
	if (D.gc_destroyed && length(D.signal_procs))
		var/datum/first_signal_target = D.signal_procs[1]
		notes += "сигналы не сняты с [length(D.signal_procs)] целей (первая: [istype(first_signal_target) ? "[first_signal_target.type]" : "?"])"
	if (ismovable(D))
		var/atom/movable/movable = D
		if (movable.loc)
			var/loc_desc = "[movable.loc.type]"
			var/atom/outer = movable.loc.loc
			if (outer)
				loc_desc += " -> [outer.type]"
			notes += "всё ещё в loc: [loc_desc]"
		if (length(movable.vis_locs))
			var/atom/vis_holder = movable.vis_locs[1]
			notes += "в vis_contents у [vis_holder.type] ([length(movable.vis_locs)] держателей)"
		if (movable.orbiting)
			var/atom/orbit_parent = movable.orbiting.parent
			notes += "орбитит [orbit_parent ? "[orbit_parent.type]" : "?"]"
		if (istype(movable, /atom/movable/screen))
			for (var/client/candidate in GLOB.clients)
				if (movable in candidate.screen)
					notes += "в client.screen у [candidate.ckey]"
					break
	if (ismob(D))
		var/mob/leaked_mob = D
		if (leaked_mob.client)
			notes += "клиент ещё привязан: [leaked_mob.client.ckey]"
		// Именно mind.current -> моб: обратная ссылка пинит. Сам mob.mind после
		// Destroy штатно не чистится и держателем не является (ложная улика 9746).
		if (leaked_mob.mind?.current == leaked_mob)
			notes += "mind.current всё ещё указывает на моба"
		if (leaked_mob.buckled)
			notes += "бакнут к [leaked_mob.buckled.type]"
		if (length(leaked_mob.buckled_mobs))
			var/mob/living/rider = leaked_mob.buckled_mobs[1]
			notes += "на нём бакл: [rider.type]"
		notes += collect_ai_blackboard_holders(leaked_mob)
	// Прямая ссылка из переменной ДРУГОГО моба - самый частый держатель мобов на
	// ксенобио-ферме и самый незаметный: полный ref-скан на проде выключен, а ни
	// одна проба выше в чужие мобы не смотрит. Дёшево (см. collect_mob_target_holders),
	// но всё равно ищем только там, где остальные улики промолчали.
	if (!length(notes) && ismob(D))
		notes += collect_mob_target_holders(D)
	// Клиентские структуры (images, screen, seen_messages, eye) - не датумы, и полный
	// ref-скан мира их не видит в принципе.
	//
	// Идёт ПОСЛЕДНИМ и только когда все проверки выше промолчали. Проб не бесплатный:
	// он обходит client.images каждого клиента вручную, а с рунечатом это сотни image
	// на клиента при сотне с лишним клиентов - и всё это без уступки тика (yield = FALSE
	// обязателен, проб работает внутри обхода очереди сборки). В раунде 10146 SSgarbage
	// уже давал прогоны по 405 мс, добавлять ему такой обход на КАЖДЫЙ warnfail нельзя.
	//
	// Гейт ничего не теряет: улика ищется ровно там, где остальные ничего не нашли, а
	// warnfail с уже названным держателем в ней не нуждается.
	if(client_probe_state)
		client_probe_state[GC_CLIENT_PROBE_NEEDED] = !length(notes)
	if (!length(notes) && allow_client_probe)
		var/list/client_hits = find_client_references(D, quiet = TRUE, yield = FALSE)
		if (length(client_hits))
			notes += "клиентские держатели ([length(client_hits)]): [client_hits[1]]"
	// после остальных проб: непустой notes отключил бы их
	if (SStimer.holder_probe_truncated)
		notes += "проба таймеров оборвана по лимиту, колесо досмотрено не всё"
	if (!length(notes))
		return ""
	return "; улики: [notes.Join(", ")]"

/**
 * Ищет утёкшего моба в блэкбордах живых AI-контроллеров.
 *
 * Прод-раунд 10146: 25 легион-брудов и 10 clocktank/weak ушли в hard delete с
 * "внешних ссылок: 1/2" и пустым списком улик, а по attack.log видно, что дрались
 * они ДРУГ С ДРУГОМ - то есть первый подозреваемый в держателях это контроллер
 * противника. Ключи блэкборда снимаются только сигналом qdel цели, так что
 * уцелевший ключ не виден ни одной из прежних проверок.
 *
 * Обход идёт по бакетам статусов (GLOB.ai_controllers_by_status), а не по всем
 * мобам мира, и останавливается на первой находке: warnfail'ов десятки за раунд,
 * лишнего тика это стоить не должно.
 */
/datum/controller/subsystem/garbage/proc/collect_ai_blackboard_holders(mob/leaked_mob)
	for (var/status in GLOB.ai_controllers_by_status)
		for (var/datum/ai_controller/controller as anything in GLOB.ai_controllers_by_status[status])
			if (QDELETED(controller) || controller.pawn == leaked_mob)
				continue
			for (var/key in controller.blackboard)
				if (controller.blackboard[key] != leaked_mob)
					continue
				return list("держит блэкборд [controller.type] (паун [controller.pawn?.type || "null"]), ключ [key]")
	return list()

/// "Целевые" переменные мобов - те, что держат ДРУГОГО моба и чистятся только
/// собственным AI-тиком владельца. Список закрытый и короткий: проба обязана
/// оставаться дешёвой, а полный обход vars - это уже ref-скан.
GLOBAL_LIST_INIT(gc_mob_target_var_names, list(
	"target",           //monkey/combat.dm, hostile/simple_animal
	"Target",           //slime
	"Leader",           //slime
	"movement_target",  //cat
	"parrot_interest",  //parrot
	"parrot_perch",     //parrot
	"pulling",
	"pulledby",
	"riding_target",
	"enemies",          //monkey, hostile - цель лежит ключом списка
	"Friends",          //slime
	"friends",          //hostile
))

/**
 * Ищет утёкшего моба в "целевых" переменных других живых мобов.
 *
 * Прод-раунд 10151: 126 обезьян, 123 слайма, 5 мышей и 8 людей ушли в hard delete
 * с "внешних ссылок: 1" и ПУСТЫМ списком улик. Держатель этого класса - обычная
 * переменная соседнего моба (`monkey.target`, `slime.Target`/`Leader`,
 * `cat.movement_target`, `parrot.parrot_interest`), которую чистит только
 * собственный AI-тик держателя. Спящий держатель (рядом нет игрока, моб мёртв,
 * контроллер в IDLE) не тикает вообще, и удалённая цель висит в нём до конца
 * раунда. Ни блэкборд-проб, ни проверки loc/buckled/mind сюда не смотрят, а
 * авто-скан ссылок на проде выключен - warnfail печатал пустую строку улик.
 *
 * Цена: один проход по GLOB.mob_living_list с парой чтений vars на моба
 * (набор существующих имён кэшируется по типу), останов на первой находке.
 *
 * Ограничение: держатель, сам провалившийся в GC, из GLOB.mob_living_list уже
 * выписан - взаимная пара двух удалённых мобов этой пробой не ловится.
 */
/datum/controller/subsystem/garbage/proc/collect_mob_target_holders(mob/leaked_mob)
	for (var/mob/living/candidate as anything in GLOB.mob_living_list)
		if (isnull(candidate) || candidate == leaked_mob)
			continue
		var/list/candidate_vars = candidate.vars
		for (var/var_name in GetMobTargetVarNames(candidate))
			var/held = candidate_vars[var_name]
			if (held != leaked_mob && !(islist(held) && (leaked_mob in held)))
				continue
			return list("держит [candidate.type] [text_ref(candidate)], вар [var_name]")
	return list()

/// Какие из GLOB.gc_mob_target_var_names реально объявлены у этого типа мобов.
/// Кэш по типпасу: `"имя" in vars` - линейный поиск по трёмстам переменным, и без
/// кэша проба стоила бы сотни тысяч сравнений строк на каждый warnfail.
/datum/controller/subsystem/garbage/proc/GetMobTargetVarNames(mob/candidate)
	var/type_key = "[candidate.type]"
	var/list/cached = mob_target_var_cache[type_key]
	if (!isnull(cached))
		return cached
	cached = list()
	var/list/candidate_vars = candidate.vars
	for (var/var_name in GLOB.gc_mob_target_var_names)
		if (var_name in candidate_vars)
			cached += var_name
	mob_target_var_cache[type_key] = cached
	return cached

/// Schedules a reference scan for a GC-failed datum.
/// references_to_clear ограничивает поиск числом реально оставшихся ссылок (ранний выход).
/datum/controller/subsystem/garbage/proc/ScheduleReferenceScan(datum/D, references_to_clear = INFINITY)
	#ifdef UNIT_TESTS
	if (test_ref_scan_skip_async)
		return
	#endif
	INVOKE_ASYNC(D, TYPE_PROC_REF(/datum, find_references), references_to_clear, TRUE)

/// Текущий режим авто-сканов; первый вызов читает дефолт из конфига.
/datum/controller/subsystem/garbage/proc/GetReftrackMode()
	if (reftrack_mode < 0)
		var/value = CONFIG_GET(number/gc_reftrack_mode)
		reftrack_mode = isnum(value) ? clamp(round(value), GC_REFTRACK_OFF, GC_REFTRACK_ALL) : GC_REFTRACK_OFF
	return reftrack_mode

/// Разрешён ли сейчас авто-скан для этого типа (анти-шторм).
/datum/controller/subsystem/garbage/proc/CanAutoScan(type_string)
	var/cooldown_seconds = CONFIG_GET(number/gc_reftrack_autoscan_cooldown_seconds)
	if (!isnum(cooldown_seconds) || cooldown_seconds < 0)
		cooldown_seconds = GC_REFTRACK_AUTOSCAN_COOLDOWN / 10
	if (reftrack_last_autoscan && world.time - reftrack_last_autoscan < cooldown_seconds SECONDS)
		return FALSE
	var/max_per_round = CONFIG_GET(number/gc_reftrack_autoscan_max_per_round)
	if (!isnum(max_per_round) || max_per_round < 0)
		max_per_round = GC_REFTRACK_AUTOSCAN_MAX_PER_ROUND
	if (reftrack_autoscans_this_round >= max_per_round)
		return FALSE
	if (reftrack_autoscan_type_counts[type_string] >= GC_REFTRACK_AUTOSCAN_MAX_PER_TYPE)
		return FALSE
	return TRUE

/// Запускает авто-скан ссылок, если позволяет анти-шторм. TRUE = запущен.
/datum/controller/subsystem/garbage/proc/TryAutoScan(datum/D, external_refs)
	// Объект без внешних держателей уже может собраться сам после возврата из GC-прохода.
	if (external_refs <= 0)
		return FALSE
	var/type_string = "[D.type]"
	if (!CanAutoScan(type_string))
		return FALSE
	reftrack_last_autoscan = world.time
	reftrack_autoscans_this_round++
	reftrack_autoscan_type_counts[type_string] += 1
	log_reftracker("АВТО-СКАН #[reftrack_autoscans_this_round]: [type_string] [text_ref(D)], внешних ссылок: [external_refs]")
	ScheduleReferenceScan(D, external_refs > 0 ? external_refs : INFINITY)
	return TRUE

/// Returns the qdel_item datum for a type path or type-path string, or null if none exists yet.
/datum/controller/subsystem/garbage/proc/GetItem(type_path)
	if (isnull(type_path))
		return null
	return items["[type_path]"]

/// Returns the qdel_item datum for a type, creating it if it doesn't exist yet.
/datum/controller/subsystem/garbage/proc/GetOrCreateItem(type_path)
	var/key = "[type_path]"
	var/datum/qdel_item/I = items[key]
	if (!I)
		I = new /datum/qdel_item(type_path)
		items[key] = I
		// Default skip-refscan for noisy high-volume types
		if (ispath(type_path, /datum/gas_mixture))
			I.qdel_flags |= QDEL_ITEM_SKIP_REFSCAN
	return I

/datum/controller/subsystem/garbage/Recover()
	InitQueues() // Create queues before recovering data

	// Recover pending entries from the old subsystem instance's parallel arrays
	RecoverQueueEntries(SSgarbage.queue_refs, SSgarbage.queue_times, SSgarbage.queue_origin_times, SSgarbage.queue_hints, SSgarbage.queue_heads)
	last_hd_budget_ms = GetConfiguredHardDeleteBudgetMinMs()
	last_hd_cap = GetConfiguredHardDeleteHoldMaxPerFire()
	last_hd_mode = GC_HARDDEL_MODE_HOLD
	last_hd_background_scheduling = TRUE
	last_hd_pass_ms = 0
	last_hd_yield_ratio = 0
	last_hd_mc_clipped = FALSE
	last_hd_hold_sample_eligible = FALSE
	hd_hold_eligibility_streak = 0
	harddel_yield_history = list()
	harddel_yield_total = 0
	flags |= SS_BACKGROUND


// ============================================================
// qdel statistics
// ============================================================

/// Qdel Item: Holds statistics on each type that passes through qdel().
/datum/qdel_item
	/// Type path as a string.
	var/name = ""
	/// Total number of times this type has passed through qdel().
	var/qdels = 0
	/// Total milliseconds spent in Destroy() for this type.
	var/destroy_time = 0
	/// Times an object of this type failed soft-delete (softcheck).
	var/failures = 0
	/// Times an object of this type reached the warnfail queue (confirmed leak).
	var/warnfail_count = 0
	/// Times an object of this type required a hard delete (includes QDEL_HINT_HARDDEL).
	var/hard_deletes = 0
	/// Total milliseconds spent hard-deleting this type.
	var/hard_delete_time = 0
	/// Average milliseconds spent hard-deleting this type.
	var/hard_delete_avg_ms = 0
	/// Peak milliseconds for a single hard delete of this type.
	var/hard_delete_max = 0
	/// Number of hard deletes that exceeded the configured overrun threshold.
	var/hard_deletes_over_threshold = 0
	/// Times Destroy() returned LETMELIVE despite force=TRUE.
	var/no_respect_force = 0
	/// Times Destroy() returned null (no hint).
	var/no_hint = 0
	/// Times Destroy() slept (blocked the tick).
	var/slept_destroy = 0
	/// Flags — see QDEL_ITEM_* defines.
	var/qdel_flags = 0
	/// Times a QDEL_HINT_SOFTFAIL_ALERT object failed to GC within the softcheck window.
	var/softfail_alert_failures = 0
	/// Ring buffer of the last 10 confirmed warnfail timestamps (world.time values).
	var/list/failure_times = null

/datum/qdel_item/New(mytype)
	name = "[mytype]"


/// Should be treated as a replacement for the 'del' keyword.
///
/// Datums passed to this will be given a chance to clean up references to allow the GC to collect them.
/proc/qdel(datum/D, force=FALSE, ...)
	if (!D)
		return
	if (!istype(D))
		del(D)
		return

	var/datum/qdel_item/I = SSgarbage.GetOrCreateItem(D.type)
	I.qdels++

	if (isnull(D.gc_destroyed))
		if (SEND_SIGNAL(D, COMSIG_PARENT_PREQDELETED, force)) // Give components a chance to prevent deletion
			return
		D.gc_destroyed = GC_CURRENTLY_BEING_QDELETED
		var/start_time = world.time
		var/start_tick = world.tick_usage
		SEND_SIGNAL(D, COMSIG_PARENT_QDELETING, force) // Notify remaining components
		var/hint
		if(length(args) == 2)
			hint = D.Destroy(args[2])
		else
			hint = D.Destroy(arglist(args.Copy(2)))
		if (world.time != start_time)
			I.slept_destroy++
		else
			I.destroy_time += TICK_USAGE_TO_MS(start_tick)
		if (!D)
			return
		switch (hint)
			if (QDEL_HINT_QUEUE)
				SSgarbage.Queue(D, qdel_hint = hint)
			if (QDEL_HINT_IWILLGC)
				D.gc_destroyed = world.time || GC_DESTROYED_AT_WORLD_START
				return
			if (QDEL_HINT_LETMELIVE)
				if (!force)
					D.gc_destroyed = null
					return
				#ifdef TESTING
				if (!I.no_respect_force)
					testing("WARNING: [D.type] has been force deleted, but is \
						returning an immortal QDEL_HINT, indicating it does \
						not respect the force flag for qdel(). It has been \
						placed in the queue, further instances of this type \
						will also be queued.")
				#endif
				I.no_respect_force++
				SSgarbage.Queue(D, qdel_hint = hint)
			if (QDEL_HINT_HARDDEL)
				SSgarbage.Queue(D, GC_QUEUE_HARDDELETE, qdel_hint = hint)
			if (QDEL_HINT_HARDDEL_NOW)
				SSgarbage.HardDelete(D)
			if (QDEL_HINT_SOFTFAIL_ALERT)
				I.qdel_flags |= QDEL_ITEM_SOFTFAIL_ALERT
				SSgarbage.Queue(D, GC_QUEUE_SOFTCHECK, qdel_hint = hint)
			if (QDEL_HINT_SLOWDESTROY)
				I.qdel_flags |= QDEL_ITEM_SLOWDESTROY
				SSgarbage.Queue(D, GC_QUEUE_SOFTCHECK, qdel_hint = hint)
			if (QDEL_HINT_QUEUE_THEN_HARDDEL)
				SSgarbage.Queue(D, qdel_hint = hint)
			if (QDEL_HINT_FINDREFERENCE)
				SSgarbage.Queue(D, qdel_hint = hint)
				// Только асинхронно: qdel зовётся из не-спящих контекстов (Initialize и далее),
				// а find_references спит (CHECK_TICK) на протяжении всего обхода мира.
				SSgarbage.ScheduleReferenceScan(D)
			if (QDEL_HINT_IFFAIL_FINDREFERENCE)
				SSgarbage.Queue(D, qdel_hint = hint)
				SSgarbage.reference_find_on_fail[REF(D)] = TRUE
			else
				#ifdef TESTING
				if (!I.no_hint)
					testing("WARNING: [D.type] is not returning a qdel hint. It is being placed in the queue. Further instances of this type will also be queued.")
				#endif
				I.no_hint++
				SSgarbage.Queue(D, qdel_hint = hint)
	else if (D.gc_destroyed == GC_CURRENTLY_BEING_QDELETED)
		CRASH("[D.type] destroy proc was called multiple times, likely due to a qdel loop in the Destroy logic")

// To remove objects from weak references
/proc/qdel_weakref_resolve(datum/thing, force=FALSE)
	if(isweakref(thing))
		var/datum/weakref/ref = thing
		thing = ref.resolve()
	if(thing)
		qdel(thing, force)

/// Отпущен ли qdel-нутый датум по его REF-строке: освобождён, слот занят живым объектом или держит его одна очередь GC.
/proc/gc_ref_released(ref_id)
	var/datum/D = locate(ref_id)
	if (isnull(D))
		return TRUE
	var/external_refs = EXTERNAL_REFCOUNT(D)
	return !QDELING(D) || external_refs <= 0

// ============================================================
// GC Profiler — compile-time instrumentation (GC_PROFILER only)
// ============================================================

#ifdef GC_PROFILER

/// Write one CSV row per fire() call to data/logs/gc_profiler.csv.
/// sc/wf/hd_ms are -1 if that level was never reached (early return from MC yield).
/// pass_snap/fail_snap are snapshots from fire() start — used to emit per-fire deltas.
/datum/controller/subsystem/garbage/proc/GCProfilerWriteFire(q1, q2, q3, sc_ms, wf_ms, hd_ms, fire_start, list/pass_snap, list/fail_snap)
	var/total_ms = TICK_USAGE_TO_MS(fire_start)
	var/row = "[world.time],[profiler_fire_count],"
	row += "[q1],[q2],[q3],"
	row += "[round(sc_ms, 0.01)],[profiler_sc_checked],[profiler_sc_tomb],[pass_counts[GC_QUEUE_SOFTCHECK] - pass_snap[GC_QUEUE_SOFTCHECK]],[fail_counts[GC_QUEUE_SOFTCHECK] - fail_snap[GC_QUEUE_SOFTCHECK]],[profiler_sc_yield ? 1 : 0],"
	row += "[round(wf_ms, 0.01)],[profiler_wf_checked],[profiler_wf_tomb],[pass_counts[GC_QUEUE_WARNFAIL] - pass_snap[GC_QUEUE_WARNFAIL]],[fail_counts[GC_QUEUE_WARNFAIL] - fail_snap[GC_QUEUE_WARNFAIL]],[profiler_wf_yield ? 1 : 0],"
	row += "[round(hd_ms, 0.01)],[profiler_hd_checked],[profiler_hd_tomb],[pass_counts[GC_QUEUE_HARDDELETE] - pass_snap[GC_QUEUE_HARDDELETE]],[fail_counts[GC_QUEUE_HARDDELETE] - fail_snap[GC_QUEUE_HARDDELETE]],[profiler_hd_yield ? 1 : 0],"
	row += "[round(total_ms, 0.01)],[round(leak_rate_avg, 0.01)],[round(harddel_ms_avg, 0.01)],[round(profiler_hd_budget_ms, 0.01)],[profiler_hd_cap],[profiler_hd_overflow_mode ? 1 : 0],[profiler_compact_events],"
	row += "[profiler_hd_mode],[profiler_hd_background ? 1 : 0],[round(profiler_hd_yield_ratio, 0.01)],[profiler_hd_mc_clipped ? 1 : 0]"
	rustg_log_write("data/logs/gc_profiler.csv", "[row]\n", "false")

/// Write per-type stats for all types with failures or hard deletes to gc_profiler_types.csv.
/// Called every 60 fires (~1 minute).
/datum/controller/subsystem/garbage/proc/GCProfilerWriteTypes()
	for (var/path in items)
		var/datum/qdel_item/I = items[path]
		if (!I.failures && !I.hard_deletes)
			continue
		var/row = "[world.time],[path],[I.qdels],[I.failures],[I.warnfail_count],"
		row += "[I.hard_deletes],[round(I.hard_delete_time, 0.01)],[round(I.hard_delete_max, 0.01)],"
		row += "[round(I.destroy_time, 0.01)],[I.slept_destroy],[I.no_hint],[I.softfail_alert_failures]"
		rustg_log_write("data/logs/gc_profiler_types.csv", "[row]\n", "false")

#endif // GC_PROFILER

#undef GC_WARNFAIL_CLIENT_PROBE_PER_TYPE
#undef GC_CLIENT_PROBE_NEEDED
#undef GC_HARDDEL_LOG_THRESHOLD_MS
#undef GC_HARDDEL_LOG_AGGREGATE_INTERVAL
#undef GC_HARDDEL_LOG_SUMMARY_MAX_TYPES
