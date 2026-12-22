/obj/item/seeds/gelthi
	name = "pack of gelthi seeds"
	desc = "Из этих семян вырастают растения гелти."
	icon = 'modular_splurt/code/modules/research/xenoarch/xenobotany/icons/seeds.dmi'
	icon_state = "gelthi"
	species = "gelthi"
	plantname = "Gelthi Plant"
	product = /obj/item/reagent_containers/food/snacks/grown/gelthi
	lifespan = 55
	endurance = 35
	yield = 5
	growing_icon = 'modular_splurt/code/modules/research/xenoarch/xenobotany/icons/growing.dmi'
	icon_grow = "gelthi-stage"
	growthstages = 3
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	reagents_add = list(/datum/reagent/gold = 0.1)

/obj/item/reagent_containers/food/snacks/grown/gelthi
	seed = /obj/item/seeds/gelthi
	name = "gelthi"
	desc = "Это маленький кусочек гельти."
	icon = 'modular_splurt/code/modules/research/xenoarch/xenobotany/icons/harvests.dmi'
	icon_state = "gelthi"
	filling_color = "#FF4500"
	bitesize = 100
	foodtype = FRUIT
	juice_results = list(/datum/reagent/gold = 0)
	tastes = list("gold" = 1)

