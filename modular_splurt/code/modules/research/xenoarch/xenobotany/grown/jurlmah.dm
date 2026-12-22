/obj/item/seeds/jurlmah
	name = "pack of jurlmah seeds"
	desc = "Из этих семян вырастают растения юрлмах."
	icon = 'modular_splurt/code/modules/research/xenoarch/xenobotany/icons/seeds.dmi'
	icon_state = "jurlmah"
	species = "jurlmah"
	plantname = "Jurlmah Plant"
	product = /obj/item/reagent_containers/food/snacks/grown/jurlmah
	lifespan = 55
	endurance = 35
	yield = 5
	growing_icon = 'modular_splurt/code/modules/research/xenoarch/xenobotany/icons/growing.dmi'
	icon_grow = "jurlmah-stage"
	growthstages = 5
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	reagents_add = list(/datum/reagent/medicine/cryoxadone = 0.1)

/obj/item/reagent_containers/food/snacks/grown/jurlmah
	seed = /obj/item/seeds/jurlmah
	name = "jurlmah"
	desc = "Это маленький кусочек юрлмаха."
	icon = 'modular_splurt/code/modules/research/xenoarch/xenobotany/icons/harvests.dmi'
	icon_state = "jurlmah"
	filling_color = "#FF4500"
	bitesize = 100
	foodtype = FRUIT
	juice_results = list(/datum/reagent/medicine/cryoxadone = 0)
	tastes = list("cold" = 1)

