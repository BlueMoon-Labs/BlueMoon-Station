/*

Usage:
Override /Run() to run your test code

Call TEST_FAIL() to fail the test (You should specify a reason)

You may use /New() and /Destroy() for setup/teardown respectively

You can use the run_loc_floor_bottom_left and run_loc_floor_top_right to get turfs for testing

*/

GLOBAL_DATUM(current_test, /datum/unit_test)
GLOBAL_VAR_INIT(failed_any_test, FALSE)
GLOBAL_VAR(test_log)

// BLUEMOON EDIT START: Invalid Space Turfs
/// When unit testing, all logs sent to log_mapping are stored here and retrieved in log_mapping unit test.
GLOBAL_LIST_EMPTY(unit_test_mapping_logs)
// BLUEMOON EDIT END: Invalid Space Turfs

/// Areas of map-loaded start landmarks by landmark type: roundstart deletes the landmarks before the tests run.
GLOBAL_LIST_EMPTY(unit_test_start_landmark_areas)
/// Turfs of the same landmarks, by landmark type.
GLOBAL_LIST_EMPTY(unit_test_start_landmark_turfs)

/// Parallel dm-test shards write their asset caches into separate directories.
GLOBAL_VAR_INIT(unit_test_spritesheet_dir, "data/spritesheets_unit_tests/[unit_test_shard_subdir()]")
GLOBAL_VAR_INIT(unit_test_asset_json_dir, "data/asset_cache/[unit_test_shard_subdir()]")

/proc/unit_test_shard_subdir()
	var/instance = world.params[UNIT_TEST_INSTANCE_PARAMETER]
	if(instance)
		return "[instance]/"
	var/shard_param = world.params[UNIT_TEST_SHARD_PARAMETER]
	return shard_param ? "shard[splittext(shard_param, "/")[1]]/" : ""

/// A list of every test that is currently focused.
/// Use the PERFORM_ALL_TESTS macro instead.
GLOBAL_VAR_INIT(focused_tests, focused_tests())

/proc/focused_tests()
	var/list/focused_tests = list()
	for (var/datum/unit_test/unit_test as anything in runnable_unit_tests())
		if (initial(unit_test.focus))
			focused_tests += unit_test

	return focused_tests.len > 0 ? focused_tests : null

/proc/is_abstract_unit_test(datum/unit_test/test_path)
	return initial(test_path.abstract_type) == test_path

/// Every test type except abstract parents.
/proc/runnable_unit_tests()
	var/list/runnable = list()
	for(var/test_path in subtypesof(/datum/unit_test))
		if(!is_abstract_unit_test(test_path))
			runnable += test_path
	return runnable

/datum/unit_test
	/// A type equal to this is a shared parent without Run() and is never run.
	var/abstract_type = /datum/unit_test
	//Bit of metadata for the future maybe
	var/list/procs_tested

	/// The bottom left floor turf of the testing zone
	var/turf/run_loc_floor_bottom_left

	/// The top right floor turf of the testing zone
	var/turf/run_loc_floor_top_right
	///The priority of the test, the larger it is the later it fires
	var/priority = TEST_DEFAULT
	//internal shit
	var/focus = FALSE
	var/succeeded = TRUE
	var/list/allocated
	/// Allocated instances whose Destroy() refuses non-forced deletion (e.g. lighting_object);
	/// cleaned up with qdel(force = TRUE) so they don't leak into subsequent tests
	var/list/allocated_force_qdel
	var/list/fail_reasons
	/// This test validates production-map content and is excluded from the
	/// LOWMEMORYMODE hermetic profile. The full-map profile runs only these tests.
	var/requires_full_map = FALSE
	/// Подстроки рантаймов, которые тест ОЖИДАЕТ (канарейки-гварды со stack_trace):
	/// совпавший рантайм не проваливает тест. Матч по findtext с текстом ошибки.
	var/list/allowed_runtime_patterns

	var/static/datum/turf_reservation/reservation

/proc/cmp_unit_test_priority(datum/unit_test/a, datum/unit_test/b)
	return initial(a.priority) - initial(b.priority)

/datum/unit_test/New()
	if (QDELETED(reservation))
		reservation = null
	if (isnull(reservation))
		// 9x9 со стеновым кордоном по периметру: рабочая арена - центральные
		// 5x5, вокруг неё кольцо пола-фартука (часть тестов ставит фикстуры на
		// get_step(run_loc, WEST/SOUTH) - один тайл за ареной). Без кордона
		// кромка граничит с космосом резервного z и вентилируется на каждом
		// фаере SSair; с tg-паритетным полным сбросом арена уходит в вакуум за
		// секунды, а спейсвинд полной дельтой расшвыривает фикстуры (труп для
		// кокона паука, питомца pet_bonus) - тесты флачат по скорости раннера.
		reservation = SSmapping.RequestBlockReservation(9, 9, border_type_override = /turf/closed/wall)

	allocated = new
	allocated_force_qdel = new
	run_loc_floor_bottom_left = locate(reservation.bottom_left_coords[1] + 2, reservation.bottom_left_coords[2] + 2, reservation.bottom_left_coords[3])
	run_loc_floor_top_right = locate(reservation.top_right_coords[1] - 2, reservation.top_right_coords[2] - 2, reservation.top_right_coords[3])

	// Свет СТРОГО до сброса зоны: create_lighting_for_zlevel может уйти в полный краул z
	// с CHECK_TICK-снами (self-heal гард видит недофлашенную отложку конкурентного краула,
	// например шаттлового on-demand инита транзитного z на раундстарте). Если спать ПОСЛЕ
	// сброса турфов, за время сна успевает отработать SSair: края зоны граничат с космосом
	// резервного z и вентилируются, по зоне расползаются градиенты - и воздухочувствительные
	// тесты (atmos_stalled_turf_rests и родня) флачат в зависимости от таймингов раннера.
	// Сброс зоны - последний шаг, между ним и Run() снов нет.
	create_lighting_for_zlevel(run_loc_floor_bottom_left.z)

	var/ring_left = reservation.bottom_left_coords[1]
	var/ring_bottom = reservation.bottom_left_coords[2]
	var/ring_right = reservation.top_right_coords[1]
	var/ring_top = reservation.top_right_coords[2]
	for (var/turf/reserved_turf in reservation.reserved_turfs)
		// Кордон перестраиваем обратно в стену (тест мог сломать его взрывом),
		// внутренность - в чистый пол.
		if(reserved_turf.x == ring_left || reserved_turf.x == ring_right || reserved_turf.y == ring_bottom || reserved_turf.y == ring_top)
			if(!iswallturf(reserved_turf))
				reserved_turf.ChangeTurf(/turf/closed/wall)
			continue
		reserved_turf.ChangeTurf(/turf/open/floor/plasteel)

	TEST_ASSERT(isfloorturf(run_loc_floor_bottom_left), "run_loc_floor_bottom_left was not a floor ([run_loc_floor_bottom_left])")
	TEST_ASSERT(isfloorturf(run_loc_floor_top_right), "run_loc_floor_top_right was not a floor ([run_loc_floor_top_right])")

/datum/unit_test/Destroy()
#ifdef REFERENCE_TRACKING_DEBUG
	// The find_reference tests turn this on and skip turning it off when an assertion returns early.
	SSgarbage.should_save_refs = FALSE
#endif
	QDEL_LIST(allocated)
	for(var/thing in allocated_force_qdel)
		qdel(thing, force = TRUE)
	allocated_force_qdel.Cut()
	// clear the test area
	for (var/turf/turf in block(locate(1, 1, run_loc_floor_bottom_left.z), locate(world.maxx, world.maxy, run_loc_floor_bottom_left.z)))
		for (var/content in turf.contents)
			if (istype(content, /obj/effect/landmark))
				continue
			qdel(content)
	// BYOND держит атомы последнего view()/range() до следующего вызова; в тихом тестовом мире без сброса они становятся хардделами.
	pass(view(0, run_loc_floor_bottom_left))
	return ..()

/datum/unit_test/proc/Run()
	TEST_FAIL("Run() called parent or not implemented")

/// TRUE = этот рантайм ожидаем тестом (проверка канарейки) и не должен его валить.
/datum/unit_test/proc/runtime_allowed(exception/E)
	for(var/pattern in allowed_runtime_patterns)
		if(findtext("[E]", pattern))
			return TRUE
	return FALSE

/datum/unit_test/proc/Fail(reason = "No reason", file = "OUTDATED_TEST", line = 1)
	succeeded = FALSE

	if(!istext(reason))
		reason = "FORMATTED: [reason != null ? reason : "NULL"]"

	LAZYADD(fail_reasons, list(list(reason, file, line)))

/// Allocates an instance of the provided type, and places it somewhere in an available loc
/// Instances allocated through this proc will be destroyed when the test is over
/datum/unit_test/proc/allocate(type, ...)
	var/list/arguments = args.Copy(2)
	// Только у атомов первый аргумент — место создания. Датумы ожидают свои
	// аргументы (например, клиента или объём реагентов) либо значения по умолчанию.
	if(ispath(type, /atom))
		if(!length(arguments))
			arguments = list(run_loc_floor_bottom_left)
		else if(isnull(arguments[1]))
			arguments[1] = run_loc_floor_bottom_left
	var/instance
	// Byond will throw an index out of bounds if arguments is empty in that arglist call. Sigh
	if(length(arguments))
		instance = new type(arglist(arguments))
	else
		instance = new type()
	// Моб теста без клиента иначе SSD с начала мира: в долгом прогоне автокрио удаляет его посреди теста.
	if(isliving(instance))
		var/mob/living/allocated_living = instance
		allocated_living.lastclienttime = world.time
	else if(isobserver(instance))
		var/mob/dead/observer/allocated_ghost = instance
		allocated_ghost.lastclienttime = world.time
	allocated += instance
	return instance

/// Запас в тиках колеса бакетов сверх срока ожидания. Курсор, доехавший ровно до
/// срока, гарантирует только то, что бакет вскрыт: колбек выдаётся через
/// InvokeAsync и свою работу может доделывать уже следующим тиком.
#define UNIT_TEST_WAIT_GRACE_TICKS 10
/// Потолок ожидания по РЕАЛЬНОМУ времени, отсчитывается от конца окна: страховка
/// от вечного цикла, если SStimer встал совсем. От конца, а не от начала, чтобы
/// потолок никогда не подрезал само окно на медленном мировом времени. Потолок
/// щедрый сознательно: на перегруженном CI-раннере SStimer может не получать
/// тактов дольше 10 реальных секунд (наблюдалось на layeniastation), и жадный
/// потолок валит тест раньше, чем колесо доедет до срока. Платим этим временем
/// только в двух случаях - мёртвый SStimer или задушенный раннер, и в обоих
/// спешить некуда.
#define UNIT_TEST_WAIT_HARD_LIMIT (60 SECONDS)

#define WAIT_BUDGET_WORLD_DEADLINE 1
#define WAIT_BUDGET_REAL_DEADLINE 2
#define WAIT_BUDGET_TIMER_FIRES 3
#define WAIT_BUDGET_DESCRIPTION 4

/// Забирает подсистему у МК на время теста и возвращает прежний can_fire для release_subsystem().
/// Писать state поверх стоящей в очереди подсистемы нельзя: МК ставит её второй раз, и очередь замыкается в кольцо.
/datum/unit_test/proc/detach_subsystem(datum/controller/subsystem/subsystem)
	. = subsystem.can_fire
	subsystem.can_fire = FALSE
	if(subsystem.state == SS_QUEUED || subsystem.state == SS_PAUSED || subsystem.state == SS_PAUSING)
		subsystem.dequeue()
		subsystem.state = SS_IDLE

/// Отдаёт подсистему МК: в очередь она встанет сама на ближайшем CheckQueue.
/datum/unit_test/proc/release_subsystem(datum/controller/subsystem/subsystem, can_fire = TRUE)
	subsystem.state = SS_IDLE
	subsystem.can_fire = can_fire

/// Один fire() подсистемы руками. Не ignite(): тот на паузе внутри fire() зовёт enqueue().
/datum/unit_test/proc/fire_subsystem(datum/controller/subsystem/subsystem, resumed = FALSE)
	var/saved_can_fire = detach_subsystem(subsystem)
	subsystem.state = SS_RUNNING
	subsystem.fire(resumed)
	release_subsystem(subsystem, saved_can_fire)

/// Бюджет одного ожидания отложенной работы, см. wait_budget_tick().
/datum/unit_test/proc/new_wait_budget(max_wait, description)
	return list(world.time + max_wait, null, null, description)

/// Мировое время, до которого колесо бакетов SStimer уже разобрано. Таймер,
/// назначенный на более поздний момент, физически не мог сработать: его бакет ещё
/// не вскрывали. Курсор считается от head_offset, потому что при отставании колеса
/// он уходит в прошлое относительно world.time - именно эта разница и есть
/// опоздание таймеров.
/datum/unit_test/proc/timer_wheel_time()
	return SStimer.head_offset + TICKS2DS(SStimer.practical_offset - 1)

/// Снимок состояния колеса для сообщения о таймауте. ТОЛЬКО прямые чтения полей:
/// спящая диагностика чинит то, что описывает, и уводит разбор в сторону
/// (история флака nightshift_admin_controls).
/datum/unit_test/proc/wait_budget_diagnostics(list/budget)
	var/wheel = timer_wheel_time()
	return "world.time [world.time], срок [budget[WAIT_BUDGET_WORLD_DEADLINE]], курсор колеса [wheel] \
		(отставание [max(0, world.time - wheel)] дс), проходов SStimer за ожидание \
		[SStimer.times_fired - budget[WAIT_BUDGET_TIMER_FIRES]], state [SStimer.state], \
		бакетов [SStimer.bucket_count], second_queue [length(SStimer.second_queue)]"

/// Спит тик и отвечает, остался ли бюджет ожидания. FALSE = сдаёмся.
///
/// Окно меряется мировым временем, но истёкшее окно само по себе не приговор: на
/// перегруженном раннере world.time продолжает идти, пока колесо таймеров ползёт
/// позади него, так что назначенный внутри окна таймер может ни разу не получить
/// шанса исполниться - и тест падает на загрузке машины, а не на баге.
///
/// Раньше запасом служили десять полных проходов SStimer, и это был неверный
/// счётчик: МК считает проход только за незапаузенный прогон
/// (master.dm, times_fired++ стоит после SS_PAUSED-ветки), а задушенный SStimer
/// паузится каждый фаер - то есть счётчик замирает ровно в том случае, ради
/// которого запас и вводился. В CI это выглядело как три теста подряд (pet_bonus,
/// insane_clown, bee_pollination), сжигающих по 60 секунд потолка и падающих с
/// "SStimer так и не набрал положенных полных проходов".
///
/// Честный признак - позиция курсора колеса: пока он не прошёл срок, бакет с нашей
/// отложкой ещё не вскрывали, и падать не за что. Прошёл - работа была выдана, и
/// невыполненное условие уже настоящий баг. Потолок по реальному времени остаётся
/// страховкой на случай совсем вставшего SStimer.
/datum/unit_test/proc/wait_budget_tick(list/budget)
	if(world.time >= budget[WAIT_BUDGET_WORLD_DEADLINE])
		if(isnull(budget[WAIT_BUDGET_REAL_DEADLINE]))
			budget[WAIT_BUDGET_REAL_DEADLINE] = REALTIMEOFDAY + UNIT_TEST_WAIT_HARD_LIMIT
			budget[WAIT_BUDGET_TIMER_FIRES] = SStimer.times_fired
		else if(timer_wheel_time() > budget[WAIT_BUDGET_WORLD_DEADLINE] + TICKS2DS(UNIT_TEST_WAIT_GRACE_TICKS))
			log_test("\tWAIT TIMEOUT: [budget[WAIT_BUDGET_DESCRIPTION]] - окно вышло, колесо таймеров его прошло: [wait_budget_diagnostics(budget)]")
			return FALSE
		else if(REALTIMEOFDAY >= budget[WAIT_BUDGET_REAL_DEADLINE])
			log_test("\tWAIT TIMEOUT: [budget[WAIT_BUDGET_DESCRIPTION]] - потолок по реальному времени, колесо таймеров так и не дошло до срока: [wait_budget_diagnostics(budget)]")
			return FALSE
	sleep(world.tick_lag)
	return TRUE

/// Крутит мир, пока target.var_name не станет expected или не кончится бюджет
/// ожидания. Отложенную работу (addtimer, spawn) исполняет SStimer/планировщик,
/// а sleep(N) отмеряет только мировое время: на загруженном раннере колбэк не
/// успевает за фиксированные 1-2 деци, и тест падает на медленной машине, а не
/// на баге. TRUE = дождались.
/datum/unit_test/proc/wait_for_var(datum/target, var_name, expected, max_wait = 2 SECONDS)
	var/list/budget = new_wait_budget(max_wait, "[target?.type].[var_name] == [expected]")
	while(!QDELETED(target) && target.vars[var_name] != expected)
		if(!wait_budget_tick(budget))
			break
	return !QDELETED(target) && target.vars[var_name] == expected

/// Крутит мир, пока target не уйдёт в qdel или не кончится бюджет ожидания.
/// Отложенный qdel живёт на SStimer, поэтому фиксированный sleep его не
/// гарантирует - см. wait_for_var. TRUE = дождались.
/datum/unit_test/proc/wait_for_qdeleted(datum/target, max_wait = 2 SECONDS)
	var/list/budget = new_wait_budget(max_wait, "QDELETED([target?.type])")
	while(!QDELETED(target))
		if(!wait_budget_tick(budget))
			break
	return QDELETED(target)

#undef UNIT_TEST_WAIT_GRACE_TICKS
#undef UNIT_TEST_WAIT_HARD_LIMIT
#undef WAIT_BUDGET_WORLD_DEADLINE
#undef WAIT_BUDGET_REAL_DEADLINE
#undef WAIT_BUDGET_TIMER_FIRES
#undef WAIT_BUDGET_DESCRIPTION

/// Reads repository source files for structural audit tests. Test worlds run from the repository root.
/datum/unit_test/proc/read_source_file(source_path)
	return file2text(source_path)

/*
/datum/unit_test/proc/test_screenshot(name, icon/icon)
	if (!istype(icon))
		TEST_FAIL("[icon] is not an icon.")
		return

	var/path_prefix = replacetext(replacetext("[type]", "/datum/unit_test/", ""), "/", "_")
	name = replacetext(name, "/", "_")

	var/filename = "code/modules/unit_tests/screenshots/[path_prefix]_[name].png"

	if (fexists(filename))
		var/data_filename = "data/screenshots/[path_prefix]_[name].png"
		fcopy(icon, data_filename)
		log_test("\t[path_prefix]_[name] was found, putting in data/screenshots")
	else if (fexists("code"))
		// We are probably running in a local build
		fcopy(icon, filename)
		TEST_FAIL("Screenshot for [name] did not exist. One has been created.")
	else
		// We are probably running in real CI, so just pretend it worked and move on
		fcopy(icon, "data/screenshots_new/[path_prefix]_[name].png")

		log_test("\t[path_prefix]_[name] was put in data/screenshots_new")

/// Helper for screenshot tests to take an image of an atom from all directions and insert it into one icon
/datum/unit_test/proc/get_flat_icon_for_all_directions(atom/thing, no_anim = TRUE)
	var/icon/output = icon('icons/effects/effects.dmi', "nothing")

	for (var/direction in GLOB.cardinals)
		var/icon/partial = getFlatIcon(thing, defdir = direction, no_anim = no_anim)
		output.Insert(partial, dir = direction)

	return output
*/
/// Реакция из SSair.gas_reactions по её id, или null. Атмос-тесты дёргают реакции
/// напрямую (мимо индексатора кандидатов), и один и тот же поиск был скопирован по
/// файлам пять раз.
/proc/unit_test_find_gas_reaction(reaction_id)
	for(var/datum/gas_reaction/candidate as anything in SSair?.gas_reactions)
		if(candidate.id == reaction_id)
			return candidate
	return null

/// Logs a test message. Will use GitHub action syntax found at https://docs.github.com/en/actions/using-workflows/workflow-commands-for-github-actions
/datum/unit_test/proc/log_for_test(text, priority, file, line)
	var/map_name = SSmapping.config.map_name

	// Need to escape the text to properly support newlines.
	var/annotation_text = replacetext(text, "%", "%25")
	annotation_text = replacetext(annotation_text, "\n", "%0A")

	log_world("::[priority] file=[file],line=[line],title=[map_name]: [type]::[annotation_text]")

/proc/RunUnitTest(test_path, list/test_results)
/*
	if (ispath(test_path, /datum/unit_test/focus_only))
		return
*/
	var/wall_start = REALTIMEOFDAY
	var/obj/docking_port/mobile/emergency/emergency_shuttle = SSshuttle.emergency
	var/emergency_mode = emergency_shuttle?.mode
	var/emergency_timer = emergency_shuttle?.timer
	var/emergency_timer_length = emergency_shuttle?.last_timer_length
	var/datum/unit_test/test = new test_path

	GLOB.current_test = test
	var/duration = REALTIMEOFDAY

	log_world("::group::[test_path]")
	test.Run()

	duration = REALTIMEOFDAY - duration
	GLOB.current_test = null
	GLOB.failed_any_test |= !test.succeeded

	var/list/log_entry = list("[test.succeeded ? "PASS" : "FAIL"]: [test_path] [duration / 10]s")
	var/list/fail_reasons = test.fail_reasons

	for(var/reasonID in 1 to LAZYLEN(fail_reasons))
		var/text = fail_reasons[reasonID][1]
		var/file = fail_reasons[reasonID][2]
		var/line = fail_reasons[reasonID][3]
		var/map_name = SSmapping.config.map_name // BLUEMOON EDIT END: Invalid Space Turfs

		test.log_for_test(text, "error", file, line)

		// Normal log message
		log_entry += "\tREASON #[reasonID]: [text] at [file]:[line],title=[map_name]"

	var/message = log_entry.Join("\n")
	log_test(message)

	var/test_output_desc = "[test_path] [duration / 10]s"
	if (test.succeeded)
		log_world("[TEST_OUTPUT_GREEN("PASS")] [test_output_desc]")

	log_world("::endgroup::")

	if (!test.succeeded)
		log_world("::error::[TEST_OUTPUT_RED("FAIL")] [test_output_desc]")

	test_results[test_path] = list("status" = test.succeeded ? UNIT_TEST_PASSED : UNIT_TEST_FAILED, "message" = message, "name" = test_path)

	qdel(test)
	// Удалённая в тесте консоль связи или ИИ зовёт autoEvac(): на карте без своих консолей это вызов эвакуации на все следующие тесты.
	if(emergency_shuttle && emergency_shuttle == SSshuttle.emergency && emergency_shuttle.mode != emergency_mode)
		log_test("NOTE: [test_path] left the emergency shuttle in mode [emergency_shuttle.mode], restored [emergency_mode]")
		emergency_shuttle.mode = emergency_mode
		emergency_shuttle.timer = emergency_timer
		emergency_shuttle.last_timer_length = emergency_timer_length
	test_results[test_path]["wall"] = (REALTIMEOFDAY - wall_start) / 10

/// Tests named in a list file, one type path per line: shards and focused runs reuse one compiled dmb.
/// Unknown names fail the run. Returns null when no file was given.
/proc/unit_tests_from_list_file(list_path, list/test_results)
	if(!list_path)
		return null
	var/list/listed_tests = list()
	for(var/line in splittext(file2text(list_path), "\n"))
		line = trim_reduced(line)
		if(!length(line))
			continue
		var/test_path = text2path(line)
		if(ispath(test_path, /datum/unit_test) && test_path != /datum/unit_test)
			if(!is_abstract_unit_test(test_path))
				listed_tests |= test_path
			continue
		GLOB.failed_any_test = TRUE
		log_test("FAIL: [line] 0s\n\tREASON #1: нет такого теста ([list_path])")
		test_results[line] = list("status" = UNIT_TEST_FAILED, "message" = "Unknown test", "name" = line)
	return listed_tests

/// Part K of N ("K/N") of the run. Every shard computes the same greedy split by
/// past wall time from the durations file, so the shards end at about the same time.
/proc/unit_tests_for_shard(list/tests_to_run, shard_param, durations_path, list/test_results)
	if(!shard_param)
		return tests_to_run
	var/list/shard_parts = splittext(shard_param, "/")
	var/shard_index = text2num(shard_parts[1])
	var/shard_count = length(shard_parts) == 2 ? text2num(shard_parts[2]) : null
	if(!shard_count || shard_index < 1 || shard_index > shard_count)
		CRASH("Bad [UNIT_TEST_SHARD_PARAMETER] value: [shard_param]")
	var/list/durations = durations_path && fexists(durations_path) ? json_decode(file2text(durations_path)) : list()
	var/list/weighted = list()
	for(var/test_path in tests_to_run)
		weighted["[test_path]"] = durations["[test_path]"] || UNIT_TEST_DEFAULT_WALL
	sortTim(weighted, GLOBAL_PROC_REF(cmp_numeric_dsc), associative = TRUE)
	var/list/loads = new /list(shard_count)
	for(var/i in 1 to shard_count)
		loads[i] = 0
	var/list/mine = list()
	for(var/test_name in weighted)
		var/lightest = 1
		for(var/i in 2 to shard_count)
			if(loads[i] < loads[lightest])
				lightest = i
		loads[lightest] += weighted[test_name]
		if(lightest == shard_index)
			mine[test_name] = TRUE
	var/list/shard_tests = list()
	for(var/test_path in tests_to_run)
		if(mine["[test_path]"])
			shard_tests += test_path
		else
			test_results[test_path] = list("status" = UNIT_TEST_SKIPPED, "message" = "Runs in another shard", "name" = test_path)
	log_test("Shard [shard_index]/[shard_count]: [length(shard_tests)] of [length(tests_to_run)] tests, ~[round(loads[shard_index])]s by past runs")
	return shard_tests

/proc/RunUnitTests()
	CHECK_TICK

	// Поздний посев станционных комнат (ticker.dm, addtimer +60с после раундстарта)
	// иначе идёт параллельно тестам: immediate-GC тесты с нулевыми таймаутами доводят
	// его qdel-нутые атомы до del() прямо из списка InitializeAtoms - шторм
	// world-обходов и фантомные warnfail в счётчиках. Сеем синхронно до первого
	// теста; таймер потом отработает вхолостую по пустому списку лендмарков.
	SSmapping.seedStation(TRUE)

	var/list/test_results = list()
	var/list/tests_to_run = unit_tests_from_list_file(world.params[UNIT_TEST_LIST_PARAMETER], test_results)
	var/list/focused_tests = list()
	if(isnull(tests_to_run))
		tests_to_run = runnable_unit_tests()
		for (var/_test_to_run in tests_to_run)
			var/datum/unit_test/test_to_run = _test_to_run
			if (initial(test_to_run.focus))
				focused_tests += test_to_run
	if(length(focused_tests))
		tests_to_run = focused_tests
	else
		var/list/profile_tests = list()
		for(var/_test_to_run in tests_to_run)
			var/datum/unit_test/test_to_run = _test_to_run
			var/include_test = TRUE
			#ifdef UNIT_TEST_PROFILE_HERMETIC
			include_test = !initial(test_to_run.requires_full_map)
			#endif
			#ifdef UNIT_TEST_PROFILE_FULL_MAP
			include_test = initial(test_to_run.requires_full_map)
			#endif
			if(include_test)
				profile_tests += test_to_run
			else
				test_results[test_to_run] = list(
					"status" = UNIT_TEST_SKIPPED,
					"message" = "Skipped by unit test profile",
					"name" = test_to_run,
				)
		tests_to_run = profile_tests

	tests_to_run = sortTim(tests_to_run, GLOBAL_PROC_REF(cmp_unit_test_priority))
	tests_to_run = unit_tests_for_shard(tests_to_run, world.params[UNIT_TEST_SHARD_PARAMETER], world.params[UNIT_TEST_DURATIONS_PARAMETER], test_results)

	for(var/unit_path in tests_to_run)
		CHECK_TICK //We check tick first because the unit test we run last may be so expensive that checking tick will lock up this loop forever
		RunUnitTest(unit_path, test_results)

	var/file_name = "[GLOB.log_directory]/unit_tests.json"
	fdel(file_name)
	file(file_name) << json_encode(test_results)

	var/datum/turf_reservation/shared_reservation = /datum/unit_test::reservation
	if (QDELETED(shared_reservation))
		/datum/unit_test::reservation = null
	else if (!isnull(shared_reservation))
		qdel(shared_reservation)
		/datum/unit_test::reservation = null

	SSticker.force_ending = TRUE
	//We have to call this manually because del_text can preceed us, and SSticker doesn't fire in the post game
	SSticker.ready_for_reboot = TRUE
	SSticker.standard_reboot()

/// Roundstart callbacks run before ticker flips to PLAYING and PostSetup is
/// asynchronous. Poll those explicit readiness conditions instead of sleeping
/// an arbitrary ten seconds before every test run.
/// Tests also wait for the background seeding of the free z-level pool, so they run on a settled world.
/proc/RunUnitTestsWhenReady(deadline)
	if(isnull(deadline))
		deadline = world.time + 10 MINUTES
	if(world.time > deadline)
		// Nothing else would end this round: fail the run and reboot instead of waiting forever.
		GLOB.failed_any_test = TRUE
		log_test("FAIL: unit test round bootstrap did not finish ticker PostSetup within ten minutes")
		SSticker.Reboot("Unit test round bootstrap timed out", "unit test timeout", 1)
		CRASH("Unit test round bootstrap did not finish ticker PostSetup within ten minutes")
	if(!SSticker.HasRoundStarted() || !SSticker.setup_done || SSzclear.is_seeding_pool())
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(RunUnitTestsWhenReady), deadline), world.tick_lag)
		return
	RunUnitTests()

// /datum/map_template/unit_tests
// 	name = "Unit Tests Zone"
// 	mappath = "_maps/templates/unit_tests.dmm"
