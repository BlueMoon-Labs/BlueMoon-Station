
/////////////////////////engineering tech/////////////////////////
/datum/techweb_node/engineering
	id = "engineering"
	display_name = "Industrial Engineering"
	description = "Повторный курс современных инженерных технологий."
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE, RADIO_CHANNEL_ENGINEERING)
	prereq_ids = list("base")
	design_ids = list("solarcontrol", "recharger", "powermonitor", "rped", "pacman", "adv_capacitor", "adv_scanning", "emitter", "high_cell", "adv_matter_bin",
	"atmosalerts", "atmos_control", "recycler", "autolathe", /*"autolathe_secure",*/ "high_micro_laser", "nano_mani", "mesons", "thermomachine", "scrubber", "pump", "crystallizer", "rad_collector", "tesla_coil", "grounding_rod",
	"apc_control", "power control", "airlock_board", "firelock_board", "airalarm_electronics", "firealarm_electronics", "multi_cell_charger", "stack_console", "stack_machine", "rcd_ammo", "oxygen_tank",
	"plasma_tank", "emergency_oxygen", "emergency_oxygen_engi", "plasmaman_tank_belt", "colormate", "conveyor_sorter",
	"big_manipulator", "manipulator_task_disk", "manucrafter", "manucraftercooker")
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 6000)

/datum/techweb_node/adv_engi
	id = "adv_engi"
	display_name = "Advanced Engineering"
	description = "Расширяем границы физики — по одному удару бензопилой."
	informing_radio_channels = list(RADIO_CHANNEL_ENGINEERING)
	prereq_ids = list("engineering", "emp_basic")
	design_ids = list("engine_goggles", "magboots", "hardsuitjpack", "forcefield_projector", "weldingmask" , "rcd_loaded", "rcd_ammo_large", "rcd_upgrade_frames", "rpd", "sheetifier")
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 4000)

/datum/techweb_node/rcd_upgrade
	id = "rcd_upgrade"
	display_name = "RCD upgrade"
	description = "Продвинутые улучшения для Rapid Construction Device."
	informing_radio_channels = list(RADIO_CHANNEL_ENGINEERING)
	prereq_ids = list("adv_engi")
	design_ids = list("rcd_upgrade_simple_circuits", "rcd_upgrade_anti_interrupt", "rcd_upgrade_cooling")
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 4000)

/datum/techweb_node/anomaly
	id = "anomaly_research"
	display_name = "Anomaly Research"
	description = "Раскройте потенциал таинственных аномалий, появляющихся на станции."
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE)
	prereq_ids = list("adv_engi", "practical_bluespace")
	design_ids = list("reactive_armour", "anomaly_neutralizer", "explosive_compressor")
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 3500)

/datum/techweb_node/high_efficiency
	id = "high_efficiency"
	display_name = "High Efficiency Parts"
	description = "Тонко отработанные методы производства, обеспечивающие точность до пикометра."
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE, RADIO_CHANNEL_ENGINEERING)
	prereq_ids = list("engineering", "datatheory")
	design_ids = list("pico_mani", "super_matter_bin")
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 5000)

/datum/techweb_node/adv_power
	id = "adv_power"
	display_name = "Advanced Power Manipulation"
	description = "Как добыть побольше электричества."
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE, RADIO_CHANNEL_ENGINEERING)
	prereq_ids = list("engineering")
	design_ids = list("smes", "super_cell", "hyper_cell", "super_capacitor", "superpacman", "mrspacman", "power_turbine", "power_turbine_console", "power_compressor", "circulator", "teg")
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 3000)

/*
/datum/techweb_node/basic_meteor_defense
	id = "basic_meteor_defense"
	display_name = "Meteor Defense Research"
	description = "Раскройте тайну, почему ЦК решил не строить это вокруг станции самостоятельно."
	prereq_ids = list("adv_engi", "high_efficiency")
	design_ids = list("meteor_defence", "meteor_console")

/datum/techweb_node/adv_meteor_defense
	id = "adv_meteor_defense"
	display_name = "Meteor Defense Research"
	description = "Новые и улучшенные системы кодирования и захвата целей для защиты от метеоритов!"
	prereq_ids = list("basic_meteor_defense", "adv_datatheory", "emp_adv")
	design_ids = list("meteor_disk")
*/
