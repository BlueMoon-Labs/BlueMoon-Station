/datum/design/board/telepad
	name = "Machine Design (Telepad Board)"
	desc = "Печатная плата теленаучного телепада."
	id = "telepad"
	build_path = /obj/item/circuitboard/machine/telesci_pad
	category = list ("Teleportation Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/board/telesci_console
	name = "Computer Design (Telepad Control Console Board)"
	desc = "Позволяет создавать печатные платы, используемые для сборки теленаучной консоли."
	id = "telesci_console"
	build_path = /obj/item/circuitboard/computer/telesci_console
	category = list("Teleportation Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/mclunky_electronics
	name = "Machine Design (McLunky Circuit Board)"
	desc = "Теперь просто отдайте детали ботанику, и, возможно, он сможет вырабатывать для вас энергию!"
	id = "mclunky_circuit_board"
	build_type = AUTOLATHE | PROTOLATHE
	materials = list(/datum/material/iron = 1000, /datum/material/glass = 2000)
	build_path = /obj/item/circuitboard/machine/pacman/mclunky
	category = list("initial", "Electronics")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE | DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/board/autodoc
	name = "Machine Design (Autodoc)"
	desc = "Печатная плата для Autodoc."
	id = "autodoc"
	build_path = /obj/item/circuitboard/machine/autodoc
	category = list("Medical Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

//Cryptocurrency Miners
/datum/design/board/cryptominer
	name = "Machine Design (Cryptocurrency Miner)"
	desc = "Печатная плата для майнера криптовалюты."
	id = "cryptominer"
	build_path = /obj/item/circuitboard/machine/cryptominer
	category = list("Cargo Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO

/datum/design/board/cryptominer/syndie
	name = "Machine Design (Syndicate Cryptocurrency Miner)"
	desc = "Печатная плата синдикатного майнера криптовалюты."
	id = "cryptominersyndie"
	build_path = /obj/item/circuitboard/machine/cryptominer/syndie
	category = list("Cargo Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_CARGO

//BS miner
/datum/design/board/bluespace_miner
	name = "Machine Design (Bluespace Miner)"
	desc = "Печатная плата блюспейс-добытчика."
	id = "bluespace_miner"
	build_path = /obj/item/circuitboard/machine/bluespace_miner
	category = list("Production Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_ENGINEERING
