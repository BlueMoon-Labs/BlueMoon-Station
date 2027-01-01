/obj/item/storage/backpack/duffelbag/syndie/med/sleeperbundle
	desc = "Большая спортивная сумка с различными усыпляющими химикатами, ручным химическим распылителем, гранатой со слезоточивым газом, штурмовой винтовкой Donksoft, коробкой дротиков для подавления беспорядков, дротиковым пистолетом и коробкой шприцов."

/obj/item/storage/backpack/duffelbag/syndie/med/sleeperbundle/PopulateContents()
	new /obj/item/reagent_containers/spray/chemsprayer/sleeper(src)
	new /obj/item/storage/box/syndie_kit/sleeper(src)
	new /obj/item/gun/syringe/syndicate(src)
	new /obj/item/storage/box/syringes(src)
	new /obj/item/grenade/chem_grenade/teargas(src)
	new /obj/item/grenade/chem_grenade/teargas(src)
	new /obj/item/grenade/chem_grenade/teargas(src)

/obj/item/storage/backpack/sloogshell
	name = "Sloog shell"
	desc = "Большая раковина, принадлежащая, вероятно, очень большой улитке или слизню... Подождите... В ней можно хранить вещи?"
	icon = 'modular_splurt/icons/obj/storage.dmi'
	icon_state = "sloog_backpack"
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/64_back.dmi'
	worn_x_dimension = 64
