/** Даёт расширенный охранный HUD при работающей программе. */
/datum/ai_project/security_hud
	name = "Расширенный HUD безопасности"
	description = "Анализ записей службы безопасности и имплантов слежения."
	research_cost = 1250
	ram_required = 2
	category = AI_PROJECT_HUDS

/datum/ai_project/security_hud/run_project(force_run = FALSE)
	. = ..(force_run)
	if(.)
		ai.set_project_sensors(security = DATA_HUD_SECURITY_ADVANCED)

/datum/ai_project/security_hud/stop()
	ai.set_project_sensors(security = DATA_HUD_SECURITY_BASIC)
	return ..()

/** Даёт медицинский и диагностический HUD при работающей программе. */
/datum/ai_project/diag_med_hud
	name = "Расширенный медицинский и диагностический HUD"
	description = "Анализ медицинских записей и диагностических данных."
	research_cost = 1000
	ram_required = 1
	category = AI_PROJECT_HUDS

/datum/ai_project/diag_med_hud/run_project(force_run = FALSE)
	. = ..(force_run)
	if(.)
		ai.set_project_sensors(medical = DATA_HUD_MEDICAL_ADVANCED, diagnostic = DATA_HUD_DIAGNOSTIC_ADVANCED)

/datum/ai_project/diag_med_hud/stop()
	ai.set_project_sensors(medical = DATA_HUD_MEDICAL_BASIC, diagnostic = DATA_HUD_DIAGNOSTIC_BASIC)
	return ..()

/** Заменяет сенсорный HUD проекта, не затрагивая остальные источники сенсорных признаков. */
/mob/living/silicon/ai/proc/set_project_sensors(security, medical, diagnostic)
	if(sensors_on)
		remove_sensors()
	sec_hud = security || sec_hud
	med_hud = medical || med_hud
	d_hud = diagnostic || d_hud
	if(sensors_on)
		add_sensors()
