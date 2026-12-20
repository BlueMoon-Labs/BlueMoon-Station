/datum/techweb_node/mod_basic
	id = "mod"
	starting_node = TRUE
	display_name = "Basic Modular Suits"
	description = "Специализированные силовые костюмы с размещением за спиной и различными модулями."
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)
	design_ids = list(
		"mod_shell",
		"mod_helmet",
		"mod_chestplate",
		"mod_gauntlets",
		"mod_boots",
		"mod_plating_standard",
		"mod_paint_kit",
		"mod_storage",
		"mod_plasma",
		"modlink_scryer",
		"nifsoft_scryer",
		"nif_hud_adapter",
		"mod_longfall",
		"mod_thermal_regulator",
		"mod_sign_radio",
		"mod_welding",
		"mod_mouthhole",
		"mod_flashlight",
	)

/datum/techweb_node/mod_advanced
	id = "mod_advanced"
	display_name = "Advanced Modular Suits"
	description = "Более продвинутые модули для улучшения модульных костюмов."
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)
	prereq_ids = list("mod", "robotics")
	design_ids = list(
		"mod_plating_mining",
		"mod_plating_cargo_worker",
		"mod_visor_diaghud",
		"nifsoft_diagnostic",
		"nifsoft_science",
		"nifsoft_appraisal",
		"mod_gps",
		"mod_mister_janitor",
		"mod_safety",
		"mod_reagent_scanner",
		"mod_clamp",
		"mod_loader_clamp",
		"mod_magnet",
		"mod_drill",
		"mod_orebag",
		"mod_storage_extended",
		"mod_circuit_adapter",
		"mod_armor",
		"pai_module",
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 2500)

/datum/techweb_node/mod_engineering
	id = "mod_engineering"
	display_name = "Engineering Modular Suits"
	description = "Инженерные костюмы для инженеров в силовых костюмах."
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)
	prereq_ids = list("mod_advanced", "engineering")
	design_ids = list(
		"mod_plating_engineering",
		"mod_visor_meson",
		"nifsoft_meson",
		"mod_t_ray",
		"mod_magboot",
		"mod_tether",
		"mod_constructor",
		"mod_mister_atmos",
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 2500)

/datum/techweb_node/mod_advanced_engineering
	id = "mod_advanced_engineering"
	display_name = "Advanced Engineering Modular Suits"
	description = "Продвинутые инженерные костюмы для продвинутых инженеров в силовых костюмах."
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)
	prereq_ids = list("mod_engineering", "adv_engi")
	design_ids = list(
		"mod_plating_atmospheric",
		"mod_jetpack",
		"mod_rad_protection",
		"mod_emp_shield",
		"mod_diamondgen",
		"mod_urangen",
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 3500)

/datum/techweb_node/mod_medical
	id = "mod_medical"
	display_name = "Medical Modular Suits"
	description = "Медицинские костюмы для быстрого спасения."
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)
	prereq_ids = list("mod_advanced", "biotech")
	design_ids = list(
		"mod_plating_medical",
		"mod_visor_medhud",
		"nifsoft_medical",
		"mod_health_analyzer",
		"mod_injector",
		"mod_organizer",
		"mod_patienttransport",
		"mod_quick_carry",
		"mod_dna_lock",
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 2500)

/datum/techweb_node/mod_advanced_medical
	id = "mod_advanced_medical"
	display_name = "Advanced Medical Modular Suits"
	description = "Продвинутые медицинские костюмы для более быстрого спасения."
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)
	prereq_ids = list("mod_medical", "adv_biotech")
	design_ids = list(
		"mod_defib",
		"mod_threadripper",
		"mod_statusreadout",
		"mod_surgicalprocessor",
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 3500)

/datum/techweb_node/mod_security
	id = "mod_security"
	display_name = "Security Modular Suits"
	description = "Костюмы охраны для борьбы с космической преступностью."
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)
	prereq_ids = list("mod_advanced", "sec_basic")
	design_ids = list(
		"mod_plating_security",
		"mod_visor_sechud",
		"nifsoft_security",
		"mod_stealth",
		"mod_mag_harness",
		"mod_holster",
		"mod_pathfinder",
		"mod_sonar",
		"mod_projectile_dampener",
		"mod_criminalcapture",
		"mod_mirage_grenade",
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 2500)

/datum/techweb_node/mod_entertainment
	id = "mod_entertainment"
	display_name = "Entertainment Modular Suits"
	description = "Силовые костюмы для защиты от сред с низким чувством юмора."
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)
	prereq_ids = list("mod_advanced", "clown")
	design_ids = list(
		"mod_plating_cosmohonk",
		"mod_bikehorn",
		"mod_waddle",
		"mod_microwave_beam",
		"mod_bananagen",
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 2500)

/datum/techweb_node/mod_anomaly
	id = "mod_anomaly"
	display_name = "Anomalock Modular Suits"
	description = "Модули для модульных костюмов, для работы которых требуются ядра аномалий."
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)
	prereq_ids = list("mod_advanced", "anomaly_research")
	design_ids = list(
		"mod_antigrav",
		"mod_teleporter",
		"mod_kinesis",
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 2500)

// BLUEMOON ADD START - новые (старые) модули для модсьюта
/datum/techweb_node/mod_superior
	id = "mod_superior"
	display_name = "Superior Modular Suits"
	description = "Конструктивно улучшенные версии старых модулей, которые могут значительно повысить полезность модульных костюмов."
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)
	prereq_ids = list("mod_anomaly")
	design_ids = list(
		"mod_springlock_advanced",
		"mod_emp_shield_advanced",
		"mod_harness_system",
		"mod_energy_shield",
		"mod_teslagen",
		"adv_mod_jet",
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 7500)
// BLUEMOON ADD END
