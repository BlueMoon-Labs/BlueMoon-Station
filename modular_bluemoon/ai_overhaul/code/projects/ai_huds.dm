/** Без исследованных HUD ИИ видит только штатную диагностику оборудования. */
/mob/living/silicon/ai
	med_hud = null
	sec_hud = null
	d_hud = DATA_HUD_DIAGNOSTIC_BASIC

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
		ai.set_project_sensors(security = DATA_HUD_SECURITY_ADVANCED, medical = ai.med_hud, diagnostic = ai.d_hud)

/datum/ai_project/security_hud/stop()
	ai.set_project_sensors(security = null, medical = ai.med_hud, diagnostic = ai.d_hud)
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
		ai.set_project_sensors(security = ai.sec_hud, medical = DATA_HUD_MEDICAL_ADVANCED, diagnostic = DATA_HUD_DIAGNOSTIC_ADVANCED)

/datum/ai_project/diag_med_hud/stop()
	ai.set_project_sensors(security = ai.sec_hud, medical = null, diagnostic = DATA_HUD_DIAGNOSTIC_BASIC)
	return ..()

/** Полностью заменяет сенсорные HUD ИИ; null отключает соответствующую категорию. */
/mob/living/silicon/ai/proc/set_project_sensors(security, medical, diagnostic)
	apply_sensor_huds(security, medical, diagnostic)
	if(decentralized && !QDELETED(deployed_shell) && deployed_shell.deployed && deployed_shell.mainframe == src)
		deployed_shell.apply_sensor_huds(security, medical, diagnostic)

// У каждого тела свой переключатель датчиков. Набор доступных HUD задают программы ИИ.
/mob/living/silicon/proc/apply_sensor_huds(security, medical, diagnostic)
	if(sec_hud == security && med_hud == medical && d_hud == diagnostic)
		return
	if(sensors_on)
		remove_sensors()
	sec_hud = security
	med_hud = medical
	d_hud = diagnostic
	if(sensors_on)
		add_sensors()
