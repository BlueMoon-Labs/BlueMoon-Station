///////////////////
///SECURITY Boards/
///////////////////

/datum/design/board/seccamera
	name = "Computer Design (Security Camera)"
	desc = "Позволяет создавать печатные платы, используемые для создания компьютеров с камерами видеонаблюдения."
	id = "seccamera"
	build_path = /obj/item/circuitboard/computer/security
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/board/shuttleseccamera
	name = "Computer Design (Shuttle-Linked Security Camera)"
	desc = "То же, что и обычная консоль камеры наблюдения, но при подключении к шаттлу обеспечивает доступ к камерам на этом шаттле."
	id = "shuttleseccamera"
	build_path = /obj/item/circuitboard/computer/security/shuttle
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/board/secdata
	name = "Computer Design (Security Records Console)"
	desc = "Позволяет создавать печатные платы, используемые для создания консоли записей безопасности."
	id = "secdata"
	build_path = /obj/item/circuitboard/computer/secure_data
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/board/prisonmanage
	name = "Computer Design (Prisoner Management Console)"
	desc = "Позволяет создавать печатные платы, используемые для создания консоли управления заключенными."
	id = "prisonmanage"
	build_path = /obj/item/circuitboard/computer/prisoner
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/datum/design/board/brig_assistant_console
	name = "Computer Design (Brig Assistant Tasks Console)"
	desc = "Плата консоли заданий брига, через которую оплачивают штрафы."
	id = "brig_assistant_console"
	build_path = /obj/item/circuitboard/computer/brig_assistant_console
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/*

/datum/design/board/comconsole
	name = "Computer Design (Communications)"
	desc = "Allows for the construction of circuit boards used to build a communications console."
	id = "comconsole"
	build_path = /obj/item/circuitboard/computer/communications
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY	| DEPARTMENTAL_FLAG_ENGINEERING 	//Honestly should have a bridge techfab for this sometime.

*/ //BlueMoon removal
