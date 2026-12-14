/** Возвращает отдельную базу лаборатории либо штатную научную базу станции. */
/proc/ai_station_techweb(atom/source)
	RETURN_TYPE(/datum/techweb)
	var/area/ai_debug_lab/lab_area = get_area(source)
	if(istype(lab_area))
		return lab_area.research
	return SSresearch.science_tech

/** Обеспечивает совместимость стартовых исследований оборудования ИИ со штатной базой. */
/datum/techweb_node/ai_hardware
	id = "ai_hardware"
	display_name = "Инфраструктура ИИ"
	description = "Распределённые ядра и базовое нейронное вычислительное оборудование."
	starting_node = TRUE
	design_ids = list(
		"ai_ethernet_coil",
		"ai_network_bridge",
		"ai_master_subcontroller",
		"ram1",
		"cpu_basic",
		"ai_server_overview",
		"ai_resource_distribution",
		"server_cabinet",
		"ai_data_core",
		"ai_core_display",
		"ai_server_module",
		"ai_control",
		"ai_overclocking",
		"ai_floor_cooler",
	)
