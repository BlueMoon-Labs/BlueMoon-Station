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
	var/body = _extract_proc_body(source, "/mob/dead/new_player/proc/AttemptLateSpawn(rank)", "\n/mob/dead/new_player/proc/")
	TEST_ASSERT_NOTNULL(body, "The lobby spawn implementation must be readable")
	var/first_check = findtext(body, "IsJobUnavailable(rank, latejoin = TRUE)")
	var/undock_wait = findtext(body, "RequireUndocked(src)")
	var/second_check = findtext(body, "IsJobUnavailable(rank, latejoin = TRUE)", undock_wait)
	TEST_ASSERT(first_check && undock_wait > first_check && second_check > undock_wait, "Latejoin-specific eligibility must be checked before and after waiting for arrivals")
	var/assignment = findtext(body, "if(!SSjob.AssignRole(src, rank, latejoin = TRUE))")
	var/assignment_denied = findtext(body, "return FALSE", assignment)
	var/queue_removal = findtext(body, "SSticker.queued_players -= src")
	var/spawn_character = findtext(body, "create_character(TRUE")
	TEST_ASSERT(assignment > second_check && assignment_denied > assignment && queue_removal > assignment_denied && spawn_character > queue_removal, "A rejected assignment must leave the queue and character untouched")
