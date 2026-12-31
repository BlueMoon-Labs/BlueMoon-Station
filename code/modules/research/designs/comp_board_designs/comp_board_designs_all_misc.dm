///////////////////Computer Boards///////////////////////////////////
/datum/design/board
	name = "Computer Design ( NULL ENTRY )"
	desc = "Пустая компьютерная плата!"
	build_type = IMPRINTER
	materials = list(/datum/material/glass = 1000)

/datum/design/board/arcade_battle
	name = "Computer Design (Battle Arcade Machine)"
	desc = "Позволяет создавать печатные платы, используемые для сборки нового игрового автомата."
	id = "arcade_battle"
	build_path = /obj/item/circuitboard/computer/arcade/battle
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/orion_trail
	name = "Computer Design (Orion Trail Arcade Machine)"
	desc = "Позволяет изготавливать платы для сборки нового игрового автомата Orion Trail."
	id = "arcade_orion"
	build_path = /obj/item/circuitboard/computer/arcade/orion_trail
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/arcade_minesweeper
	name = "Computer Design (Minesweeper Arcade Machine)"
	desc = "Позволяет создать плату игрового автомата «Сапёр» с тремя размерами поля."
	id = "arcade_minesweeper"
	build_path = /obj/item/circuitboard/computer/arcade/minesweeper
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/arcade_pong
	name = "Computer Design (Pong Arcade Machine)"
	desc = "Позволяет создать плату игрового автомата с пинг-понгом и призами за победу."
	id = "arcade_pong"
	build_path = /obj/item/circuitboard/computer/arcade/pong
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/slot_machine
	name = "Computer Design (Slot Machine)"
	desc = "Позволяет изготавливать платы для сборки нового азартного игрового автомата."
	id = "slotmachine"
	build_path = /obj/item/circuitboard/computer/slot_machine
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/libraryconsole
	name = "Computer Design (Library Console)"
	desc = "Позволяет создавать печатные платы, используемые для сборки новой библиотечной консоли."
	id = "libraryconsole"
	build_path = /obj/item/circuitboard/computer/libraryconsole
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/flight_control
	name = "Computer Design (Shuttle Flight Controls)"
	desc = "Позволяет изготавливать платы для сборки консоли управления полётом шаттла."
	id = "shuttle_control"
	build_path = /obj/item/circuitboard/computer/shuttle/flight_control
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/board/shuttle_docker
	name = "Computer Design (Private Navigation Computer)"
	desc = "Позволяет изготавливать платы для консоли выбора произвольных пунктов назначения полёта."
	id = "shuttle_docker"
	build_path = /obj/item/circuitboard/computer/shuttle/docker
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_ENGINEERING
