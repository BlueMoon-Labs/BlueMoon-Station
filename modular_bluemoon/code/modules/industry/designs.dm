/datum/design/board/forge_furnace
	name = "Machine Design (Universal Forge Furnace)"
	desc = "The circuit board for a universal blacksmithing furnace."
	id = "forge_furnace"
	build_path = /obj/item/circuitboard/machine/forge_furnace
	category = list("Cargo Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/board/universal_forge
	name = "Machine Design (Universal CNC Forge)"
	desc = "The circuit board for a universal CNC forge."
	id = "universal_forge"
	build_path = /obj/item/circuitboard/machine/universal_forge
	category = list("Cargo Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/board/forge_wash_vat
	name = "Machine Design (Forge Wash Vat)"
	desc = "The circuit board for a forge wash vat."
	id = "forge_wash_vat"
	build_path = /obj/item/circuitboard/machine/forge_wash_vat
	category = list("Cargo Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/board/forge_vendor
	name = "Machine Design (Forge Supply Terminal)"
	desc = "The circuit board for a forge supply terminal."
	id = "forge_vendor"
	build_path = /obj/item/circuitboard/machine/forge_vendor
	category = list("Cargo Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_ENGINEERING

/datum/techweb_node/industrial_smithing
	id = "industrial_smithing"
	display_name = "Industrial Blacksmithing"
	description = "Промышленные печи, прессы и автоматизация кузнечного производства."
	prereq_ids = list("engineering")
	design_ids = list("forge_furnace", "universal_forge", "forge_wash_vat", "forge_vendor")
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
