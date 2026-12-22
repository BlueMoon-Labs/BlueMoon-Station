/datum/design/bluespacespray
	name = "Bluespace Spray"
	desc = "Блюспейс-распылитель в некоторых местах может быть запрещен законом из-за звуковых сигналов."
	id = "bluespacespray"
	build_type = PROTOLATHE
	materials = list(/datum/material/glass = 2250, /datum/material/plasma = 2250, /datum/material/diamond = 185, /datum/material/bluespace = 185)
	build_path = /obj/item/reagent_containers/spray/bluespace
	category = list("Misc", "Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SERVICE

/datum/design/dropper
	name = "Dropper"
	desc = "Капельница. Вмещает до 5 единиц."
	id = "dropper"
	build_type = PROTOLATHE | AUTOLATHE
	materials = list(/datum/material/plastic = 500)
	build_path = /obj/item/reagent_containers/dropper
	category = list("Misc", "Medical Designs")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/shuttle_smoothsail_upgrade
	name = "Shuttle Smooth Sailing Upgrade"
	desc = "Диск, который обеспечивает более устойчивое движение без необходимости применения грубой силы. (Заставляет шаттлы не разбрасывать вещи)"
	id = "disk_shuttle_smoothsail"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 1000)
	build_path = /obj/item/shuttle_smoothsail
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_ENGINEERING
