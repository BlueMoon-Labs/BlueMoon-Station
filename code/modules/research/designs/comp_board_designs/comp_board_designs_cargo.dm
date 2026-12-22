///////////////////
///CARGO Boards////
///////////////////

/datum/design/board/quantum_console
	name = "Computer Design (Quantum Console)"
	desc = "Печатная плата квантовой консоли."
	id = "quantum_console"
	build_path = /obj/item/circuitboard/computer/quantum_console
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/board/cargo
	name = "Computer Design (Supply Console)"
	desc = "Позволяет создавать печатные платы, используемые для сборки консоли питания."
	id = "cargo"
	build_path = /obj/item/circuitboard/computer/cargo
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO

/datum/design/board/cargorequest
	name = "Computer Design (Supply Request Console)"
	desc = "Позволяет создавать печатные платы, используемые для создания консоли запросов на поставку."
	id = "cargorequest"
	build_path = /obj/item/circuitboard/computer/cargo/request
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO

/datum/design/board/bounty
	name = "Computer Design (Contract Console)"
	desc = "Плата консоли контрактов NT всех отделов."
	id = "bounty"
	build_path = /obj/item/circuitboard/computer/bounty
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO

/datum/design/board/mining
	name = "Computer Design (Outpost Status Display)"
	desc = "Позволяет создавать печатные платы, используемые для создания консоли отображения статуса аванпоста."
	id = "mining"
	build_path = /obj/item/circuitboard/computer/mining
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_SECURITY

/datum/design/board/miningshuttle
	name = "Computer Design (Mining Shuttle Console)"
	desc = "Позволяет создавать печатные платы, используемые для сборки консоли шахтного шаттла."
	id = "miningshuttle"
	build_path = /obj/item/circuitboard/computer/mining_shuttle
	category = list("Computer Boards")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO

/datum/design/board/bountypad_control
	name = "Computer Design (Contract Terminal)"
	desc = "Плата пульта пункта подработки: контракты NT и отправка с пада подработки."
	id = "bounty_pad_control"
	build_path = /obj/item/circuitboard/computer/bountypad
	category = list("Cargo Machinery")
