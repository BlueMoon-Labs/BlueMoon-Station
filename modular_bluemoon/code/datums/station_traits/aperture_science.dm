/// Aperture Science station takeover — GLaDOS AI and Portal sentry turrets.
/datum/station_trait/aperture_science
	name = "Aperture Science"
	metashop_name = "Станция под контролем Aperture Science"
	metashop_cost = 25
	trait_type = STATION_TRAIT_NEUTRAL
	weight = 4
	show_in_report = TRUE
	report_message = "Станция была реквизирована Aperture Science. ИИ заменён на GLaDOS, турели — на испытательные образцы."
	trait_to_give = STATION_TRAIT_APERTURE_SCIENCE
	blacklist = list(/datum/station_trait/unique_ai)

/datum/station_trait/aperture_science/New()
	. = ..()
	RegisterSignal(SSdcs, COMSIG_GLOB_JOB_AFTER_SPAWN, PROC_REF(on_job_roundstart_spawn))
	RegisterSignal(SSdcs, COMSIG_GLOB_JOB_AFTER_LATEJOIN_SPAWN, PROC_REF(on_job_latejoin_spawn))

/datum/station_trait/aperture_science/Destroy()
	UnregisterSignal(SSdcs, list(COMSIG_GLOB_JOB_AFTER_SPAWN, COMSIG_GLOB_JOB_AFTER_LATEJOIN_SPAWN))
	return ..()

/datum/station_trait/aperture_science/revert()
	. = ..()
	var/obj/machinery/ai/data_core/core = GLOB.primary_data_core
	core?.update_appearance(UPDATE_ICON)

/datum/station_trait/aperture_science/on_round_start()
	. = ..()
	for(var/obj/machinery/porta_turret/turret in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/porta_turret))
		apply_aperture_turret_skin(turret)
	var/obj/machinery/ai/data_core/core = GLOB.primary_data_core
	if(QDELETED(core))
		return
	core.update_appearance(UPDATE_ICON)
	for(var/mob/living/silicon/ai/AI in core)
		apply_glados_theme(AI)

/datum/station_trait/aperture_science/proc/on_job_roundstart_spawn(datum/source, datum/job/job, mob/living/spawned, client/player_client)
	SIGNAL_HANDLER
	schedule_glados_theme(job, spawned)

/datum/station_trait/aperture_science/proc/on_job_latejoin_spawn(datum/source, datum/job/job, mob/living/spawned)
	SIGNAL_HANDLER
	schedule_glados_theme(job, spawned)

/datum/station_trait/aperture_science/proc/schedule_glados_theme(datum/job/job, mob/living/spawned)
	if(job?.type != /datum/job/ai)
		return
	var/mob/living/silicon/ai/AI = spawned
	if(!istype(AI))
		return
	addtimer(CALLBACK(AI, TYPE_PROC_REF(/mob/living/silicon/ai, deferred_aperture_glados_theme)), 1, TIMER_UNIQUE)
