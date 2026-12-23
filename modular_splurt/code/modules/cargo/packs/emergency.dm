/datum/supply_pack/emergency/radiatione_emergency_bikini
	name = "Emergency Beach Radiation Protection Crate"
	desc = "Переживите(?) и ядерное лето, и работу с двигателем суперматерии с двумя комплектами противорадиационных бикини. Каждый содержит маску, бикини и счётчик Гейгера. Мы даже добавим несколько баночек таблеток от радиации и последствий отравления."
	cost = 2000
	contains = list(/obj/item/clothing/mask/gas/radmask,
					/obj/item/clothing/mask/gas/radmask,
					/obj/item/clothing/under/radkini,
					/obj/item/clothing/under/radkini,
					/obj/item/geiger_counter,
					/obj/item/geiger_counter,
					/obj/item/storage/pill_bottle/mutarad,
					/obj/item/storage/firstaid/radbgone)
	crate_name = "beach radiation protection crate"
	crate_type = /obj/structure/closet/crate/radiation
