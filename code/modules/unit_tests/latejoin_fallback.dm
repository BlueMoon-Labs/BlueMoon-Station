/// Латеджойнер на карте без кресел и зоны шаттла прибытия попадает в комнату ошибок ЦК, а не в нуллспейс.
/datum/unit_test/latejoin_without_arrivals_lands_somewhere
	allowed_runtime_patterns = list("Unable to find last resort spawn point")

/datum/unit_test/latejoin_without_arrivals_lands_somewhere/Run()
	var/list/saved_trackers = SSjob.latejoin_trackers
	var/list/saved_areas = GLOB.sortedAreas
	var/area/saved_arrivals = GLOB.areas_by_type[/area/shuttle/arrival]
	var/list/areas_without_arrivals = list()
	for(var/area/station_area as anything in saved_areas)
		if(!istype(station_area, /area/shuttle/arrival))
			areas_without_arrivals += station_area
	SSjob.latejoin_trackers = list()
	GLOB.sortedAreas = areas_without_arrivals
	GLOB.areas_by_type[/area/shuttle/arrival] = null

	var/mob/living/carbon/human/latejoiner = allocate(/mob/living/carbon/human)
	latejoiner.moveToNullspace()
	SSjob.SendToLateJoin(latejoiner)
	var/turf/landed = get_turf(latejoiner)

	SSjob.latejoin_trackers = saved_trackers
	GLOB.sortedAreas = saved_areas
	GLOB.areas_by_type[/area/shuttle/arrival] = saved_arrivals
	TEST_ASSERT_NOTNULL(landed, "Латеджойнер без точки прибытия остался в нуллспейсе")

/datum/unit_test/latejoin_requires_eligible_assignment/Run()
	// AttemptLateSpawn is a lobby action and needs a connected client; check its guards in source.
	var/source = read_source_file("code/modules/mob/dead/new_player/new_player.dm")
	var/admission = _extract_proc_body(source, "/mob/dead/new_player/proc/AttemptLateSpawn(rank)", "\n/mob/dead/new_player/proc/")
	TEST_ASSERT(admission && findtext(admission, "|| latejoin_pending"), "The lobby must have at most one active latejoin attempt per player")
	var/lock_set = findtext(admission, "latejoin_pending = TRUE")
	var/attempt = findtext(admission, "perform_late_spawn(rank, client_ref)")
	var/catch_start = findtext(admission, "catch(var/exception/failure)", attempt)
	var/exception_reset = findtext(admission, "latejoin_pending = FALSE", catch_start)
	var/rethrow = findtext(admission, "throw failure", exception_reset)
	var/normal_reset = findtext(admission, "\n\tlatejoin_pending = FALSE", rethrow)
	TEST_ASSERT(lock_set && attempt > lock_set && catch_start > attempt && exception_reset > catch_start && rethrow > exception_reset, "An exception must clear the latejoin lock before being rethrown")
	TEST_ASSERT(normal_reset > rethrow, "A normal return, including FALSE, must also clear the latejoin lock after try/catch")
	var/body = _extract_proc_body(source, "/mob/dead/new_player/proc/perform_late_spawn(rank,", "\n/mob/dead/new_player/proc/")
	TEST_ASSERT_NOTNULL(body, "The lobby spawn implementation must be readable")
	var/first_check = findtext(body, "IsJobUnavailable(rank, latejoin = TRUE)")
	var/undock_wait = findtext(body, "RequireUndocked(src)")
	var/second_check = findtext(body, "IsJobUnavailable(rank, latejoin = TRUE)", undock_wait)
	TEST_ASSERT(first_check && undock_wait > first_check && second_check > undock_wait, "Latejoin-specific eligibility must be checked before and after waiting for arrivals")
	var/same_client = findtext(body, "client != client_ref.resolve()", second_check)
	var/assignment = findtext(body, "if(!SSjob.AssignRole(src, rank, latejoin = TRUE))")
	var/assignment_denied = findtext(body, "return FALSE", assignment)
	var/queue_removal = findtext(body, "SSticker.queued_players -= src")
	var/spawn_character = findtext(body, "create_character(TRUE")
	TEST_ASSERT(same_client > second_check && assignment > same_client && assignment_denied > assignment && spawn_character > assignment_denied, "Character creation requires the same session and a successful assignment")
	var/released_slot = findtext(body, "job.current_positions--", spawn_character)
	TEST_ASSERT(released_slot > spawn_character && queue_removal > released_slot, "An aborted spawn must release the job slot and keep the join queue intact")
	var/job_source = read_source_file("code/controllers/subsystem/job.dm")
	var/reserve = _extract_proc_body(job_source, "/datum/controller/subsystem/job/proc/AssignRole(", "\n/datum/")
	TEST_ASSERT_NOTNULL(reserve, "Role assignment must be readable")
	var/slot_check = findtext(reserve, "!has_latejoin_slot(job, role_client)")
	TEST_ASSERT(slot_check && findtext(reserve, "job.current_positions++") > slot_check, "The final reservation must check the current slot cap before incrementing it")
