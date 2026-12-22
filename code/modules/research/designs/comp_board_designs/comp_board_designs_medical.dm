///////////////////
///MEDICAL Boards//
///////////////////

/datum/design/board/pandemic
	name = "Computer Design (PanD.E.M.I.C. 2200)"
	desc = "Позволяет создавать печатные платы, используемые для сборки PanD.E.M.I.C. консоль 2200."
	id = "pandemic"
	build_path = /obj/item/circuitboard/computer/pandemic
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

/datum/design/board/operating
	name = "Computer Design (Operating Computer)"
	desc = "Позволяет создавать печатные платы, используемые для сборки операционной компьютерной консоли."
	id = "operating"
	build_path = /obj/item/circuitboard/computer/operating
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/board/scan_console
	name = "Computer Design (DNA Machine)"
	desc = "Позволяет создавать печатные платы, используемые для создания новой консоли сканирования ДНК."
	id = "scan_console"
	build_path = /obj/item/circuitboard/computer/scan_consolenew
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/board/crewconsole
	name = "Computer Design (Crew monitoring computer)"
	desc = "Позволяет создавать печатные платы, используемые для сборки компьютера мониторинга экипажа."
	id = "crewconsole"
	build_path = /obj/item/circuitboard/computer/crew
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY

/datum/design/board/med_data
	name = "Computer Design (Medical Records)"
	desc = "Позволяет создавать печатные платы, используемые для создания консоли медицинских записей."
	id = "med_data"
	build_path = /obj/item/circuitboard/computer/med_data
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL | DEPARTMENTAL_FLAG_SECURITY
