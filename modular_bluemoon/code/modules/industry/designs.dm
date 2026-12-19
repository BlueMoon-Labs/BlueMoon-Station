/datum/design/board/forge_furnace
	name = "Machine Design (Universal Forge Furnace)"
	desc = "Плата универсальной кузнечной печи."
	id = "forge_furnace"
	build_path = /obj/item/circuitboard/machine/forge_furnace
	research_icon = 'modular_bluemoon/icons/obj/machines/forge_research.dmi'
	research_icon_state = "forge_furnace"
	category = list("Cargo Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/board/universal_forge
	name = "Machine Design (Universal CNC Forge)"
	desc = "Плата универсального кузнечного станка."
	id = "universal_forge"
	build_path = /obj/item/circuitboard/machine/universal_forge
	research_icon = 'modular_bluemoon/icons/obj/machines/forge_research.dmi'
	research_icon_state = "universal_forge"
	category = list("Cargo Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/board/forge_grindstone
	name = "Machine Design (Pedal Grindstone)"
	desc = "Позволяет напечатать набор для сборки педального точильного станка."
	id = "forge_grindstone"
	build_path = /obj/item/forge_grindstone_kit
	research_icon = 'modular_bluemoon/icons/obj/machines/forge_research.dmi'
	research_icon_state = "forge_grindstone"
	category = list("Cargo Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/board/forge_wash_vat
	name = "Machine Design (Forge Wash Vat)"
	desc = "Плата промывочной ванны кузнечного цеха."
	id = "forge_wash_vat"
	build_path = /obj/item/circuitboard/machine/forge_wash_vat
	research_icon = 'modular_bluemoon/icons/obj/machines/forge_research.dmi'
	research_icon_state = "forge_wash_vat"
	category = list("Cargo Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/board/forge_vendor
	name = "Machine Design (Forge Supply Terminal)"
	desc = "Плата терминала снабжения кузнечного цеха."
	id = "forge_vendor"
	build_path = /obj/item/circuitboard/machine/forge_vendor
	research_icon = 'modular_bluemoon/icons/obj/machines/forge_research.dmi'
	research_icon_state = "forge_vendor"
	category = list("Cargo Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_ENGINEERING

/datum/techweb_node/industrial_smithing
	id = "industrial_smithing"
	display_name = "Industrial Blacksmithing"
	description = "Промышленные печи, прессы и автоматизация кузнечного производства."
	prereq_ids = list("engineering")
	design_ids = list("forge_furnace", "universal_forge", "forge_grindstone", "forge_wash_vat", "forge_vendor")
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 4500)
	category = "Engineering"
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE, RADIO_CHANNEL_ENGINEERING, RADIO_CHANNEL_SUPPLY)

/datum/techweb_node/advanced_metallurgy
	id = "advanced_metallurgy"
	display_name = "Advanced Metallurgy"
	description = "Стабилизация аномальных сплавов и производство легендарных кузнечных изделий."
	prereq_ids = list("industrial_smithing", "adv_engi", "basic_plasma")
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 7000)
	category = "Engineering"
	informing_radio_channels = list(RADIO_CHANNEL_SCIENCE, RADIO_CHANNEL_ENGINEERING, RADIO_CHANNEL_SUPPLY)
