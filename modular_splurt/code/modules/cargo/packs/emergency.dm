/datum/supply_pack/emergency/radiatione_emergency_bikini
	name = "Emergency Beach Radiation Protection Crate"
	desc = "Выживите(?) в Ядерном Лете и в суперматерии Engine с двумя наборами Радкиниса. В каждом наборе есть маска, бикини и счетчик Гейгера. Мы даже добавим несколько баночек с таблетками, способными справиться с радиацией и последствиями отравления."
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
