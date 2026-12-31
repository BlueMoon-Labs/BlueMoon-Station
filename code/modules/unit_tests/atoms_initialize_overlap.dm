/obj/effect/atoms_init_probe
	name = "atoms init probe"

/// Съедает бюджет тика, и обход InitializeAtoms() уступает тик на CHECK_TICK, как при загрузке большого шаблона.
/obj/effect/atoms_init_probe/tick_eater

/obj/effect/atoms_init_probe/tick_eater/Initialize(mapload)
	. = ..()
	Master.current_ticklimit = -1

// Следующий атом проверяет освобождение слота до окончания общей инициализации шаблона.
/obj/effect/atoms_init_probe/snapshot_check
	var/list/source_list
	var/previous_released = FALSE

/obj/effect/atoms_init_probe/snapshot_check/Initialize(mapload)
	. = ..()
	previous_released = length(source_list) && isnull(source_list[1])
	source_list = null

/datum/unit_test/atoms_initialize_releases_consumed_snapshot/Run()
	SSatoms.map_loader_begin()
	var/obj/effect/turf_decal/decal = new(run_loc_floor_bottom_left)
	var/obj/effect/atoms_init_probe/snapshot_check/probe = new(run_loc_floor_bottom_left)
	var/obj/effect/atoms_init_probe/preserved = new(run_loc_floor_bottom_left)
	SSatoms.map_loader_stop()
	allocated += list(decal, probe, preserved)
	var/list/snapshot = list(decal, probe)
	probe.source_list = snapshot
	SSatoms.InitializeAtoms(snapshot, release_processed = TRUE)
	TEST_ASSERT(QDELETED(decal), "Декаль должна удалиться после переноса внешности на турф")
	TEST_ASSERT(probe.previous_released, "Следующий Initialize() всё ещё видит удалённую декаль в снимке")
	TEST_ASSERT_NULL(snapshot[1], "Обработанный слот декали не освобождён")
	TEST_ASSERT_NULL(snapshot[2], "Обработанный слот живого атома не освобождён")

	var/list/borrowed = list(preserved)
	SSatoms.InitializeAtoms(borrowed)
	TEST_ASSERT_EQUAL(borrowed[1], preserved, "Обычный вызов изменил список, принадлежащий вызывающему")

/// Две загрузки шаблонов, чьи InitializeAtoms() перекрылись, возвращают обычный режим, и созданная потом машина не застревает в late_loaders.
/datum/unit_test/atoms_initialize_overlap
	var/slow_load_done = FALSE

/datum/unit_test/atoms_initialize_overlap/proc/load_slow(list/atoms)
	SSatoms.InitializeAtoms(atoms)
	slow_load_done = TRUE

/datum/unit_test/atoms_initialize_overlap/Run()
	TEST_ASSERT_EQUAL(SSatoms.initialized, INITIALIZATION_INNEW_REGULAR, "Тест начинается в обычном режиме инициализации.")
	SSatoms.map_loader_begin()
	var/obj/effect/atoms_init_probe/tick_eater/slow = new(run_loc_floor_bottom_left)
	var/obj/effect/atoms_init_probe/fast = new(run_loc_floor_bottom_left)
	SSatoms.map_loader_stop()
	allocated += slow
	allocated += fast
	INVOKE_ASYNC(src, PROC_REF(load_slow), list(slow))
	TEST_ASSERT(!slow_load_done, "Первая загрузка уступила тик посреди обхода.")
	SSatoms.InitializeAtoms(list(fast))
	var/list/budget = new_wait_budget(2 SECONDS, "первая загрузка дошла до конца")
	while(!slow_load_done && wait_budget_tick(budget))
		continue
	TEST_ASSERT(slow_load_done, "Первая загрузка закончилась.")
	var/mode_after = SSatoms.initialized

	var/obj/machinery/atmospherics/pipe/simple/pipe = new(run_loc_floor_top_right)
	var/waiting_late = (pipe in SSatoms.late_loaders)
	qdel(pipe)
	var/pipe_refs = EXTERNAL_REFCOUNT(pipe)
	TEST_ASSERT(mode_after == INITIALIZATION_INNEW_REGULAR, "После обеих загрузок новые атомы снова создаются не как часть карты, а режим [mode_after].")
	TEST_ASSERT(!waiting_late, "Труба, поставленная после загрузок, не ждёт чужой загрузки в late_loaders.")
	TEST_ASSERT(pipe_refs == 0, "Удалённую трубу держит только локальная переменная теста, а чужих ссылок [pipe_refs].")

/datum/unit_test/atoms_initialize_overlap/Destroy()
	// Красный прогон оставляет режим карты: остальные тесты мира не должны его унаследовать.
	SSatoms.initialized = INITIALIZATION_INNEW_REGULAR
	return ..()

/// Сборка шаблона, начатая посреди чужого InitializeAtoms(), снимает со стека его MAPLOAD уже после его конца и не оставляет режим карты.
/datum/unit_test/atoms_map_loader_after_overlap
	var/slow_load_done = FALSE

/datum/unit_test/atoms_map_loader_after_overlap/proc/load_slow(list/atoms)
	SSatoms.InitializeAtoms(atoms)
	slow_load_done = TRUE

/datum/unit_test/atoms_map_loader_after_overlap/Run()
	TEST_ASSERT_EQUAL(SSatoms.initialized, INITIALIZATION_INNEW_REGULAR, "Тест начинается в обычном режиме инициализации.")
	SSatoms.map_loader_begin()
	var/obj/effect/atoms_init_probe/tick_eater/slow = new(run_loc_floor_bottom_left)
	var/obj/effect/atoms_init_probe/fast = new(run_loc_floor_bottom_left)
	SSatoms.map_loader_stop()
	allocated += slow
	allocated += fast
	INVOKE_ASYNC(src, PROC_REF(load_slow), list(slow))
	TEST_ASSERT(!slow_load_done, "Первая загрузка уступила тик посреди обхода.")
	SSatoms.map_loader_begin()
	var/list/budget = new_wait_budget(2 SECONDS, "первая загрузка дошла до конца")
	while(!slow_load_done && wait_budget_tick(budget))
		continue
	SSatoms.map_loader_stop()
	TEST_ASSERT(slow_load_done, "Первая загрузка закончилась.")
	SSatoms.InitializeAtoms(list(fast))
	TEST_ASSERT_EQUAL(SSatoms.initialized, INITIALIZATION_INNEW_REGULAR, "После второй сборки новые атомы снова создаются не как часть карты.")

/datum/unit_test/atoms_map_loader_after_overlap/Destroy()
	SSatoms.map_loader_initialized.Cut()
	SSatoms.initialized = INITIALIZATION_INNEW_REGULAR
	return ..()

/// prepare_deletion() кладёт в очередь слабую ссылку: конец загрузки удаляет сам атом, а не ссылку.
/datum/unit_test/atoms_queued_deletion_resolves

/datum/unit_test/atoms_queued_deletion_resolves/Run()
	var/obj/effect/atoms_init_probe/doomed = allocate(/obj/effect/atoms_init_probe)
	SSatoms.queued_deletions += WEAKREF(doomed)
	SSatoms.InitializeAtoms(list())
	TEST_ASSERT(QDELETED(doomed), "Атом из очереди удаления должен удаляться в конце загрузки.")
