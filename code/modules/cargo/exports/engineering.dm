/datum/export/plutonium_rod
	cost = 20000
	unit_name = "Plutonium Rod"
	export_types = list(/obj/item/fuel_rod/plutonium)
	exclude_types = list(/obj/item/fuel_rod/plutonium/reactor_leak)

// Фиксированный выкуп ЦК за утилизацию груза с утечки.
/datum/export/reactor_leak_barrel
	cost = 125
	unit_name = "reactor cargo radium barrel"
	export_types = list(/obj/structure/reagent_dispensers/urbanismbarrel/radium/reactor_leak)

/datum/export/reactor_leak_core
	cost = 150
	unit_name = "reactor cargo core"
	export_types = list(/obj/item/nuke_core/reactor_leak)

/datum/export/reactor_leak_cell
	cost = 60
	unit_name = "reactor cargo power cell"
	export_types = list(/obj/item/stock_parts/cell/bluespacereactor/reactor_leak)

/datum/export/reactor_leak_rod
	cost = 125
	unit_name = "reactor cargo fuel rod"
	export_types = list(/obj/item/fuel_rod/plutonium/reactor_leak, /obj/item/fuel_rod/reactor_leak)

/datum/export/reactor_leak_fragment
	cost = 75
	unit_name = "irradiated shielding fragment"
	export_types = list(/obj/item/reactor_leak_fragment)

/datum/export/reactor_leak_sample
	cost = 40
	unit_name = "sealed reactor waste sample"
	export_types = list(/obj/item/reactor_leak_sample)

/datum/export/radiation_response_supplies
	cost = 10
	unit_name = "radiation response supply item"
	export_types = list(/obj/item/broom/liquidator, /obj/item/nuke_core_container/nt, /obj/item/tank/internals/doubleoxygen, /obj/item/tank/internals/plasmamandouble)
