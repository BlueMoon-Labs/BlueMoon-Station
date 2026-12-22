/obj/item/seeds/cocaleaf
	name = "coca leaf seed pack"
	desc = "Из этих семян вырастают кусты коки. Они заставляют вас чувствовать себя энергичным, просто глядя на них..."
	icon = 'modular_bluemoon/icons/obj/hydroponics/cocoleaf.dmi'
	growing_icon = 'modular_bluemoon/icons/obj/hydroponics/cocoleaf.dmi'
	icon_state = "seed-cocoleaf"
	species = "cocoleaf"
	plantname = "Coca Leaves"
	maturation = 8
	potency = 20
	growthstages = 1
	growing_icon_offset_y = 10
	product = /obj/item/reagent_containers/food/snacks/grown/cocaleaf
	mutatelist = list()
	reagents_add = list(/datum/reagent/drug/cocaine = 0.3, /datum/reagent/consumable/nutriment = 0.15)

/obj/item/reagent_containers/food/snacks/grown/cocaleaf
	seed = /obj/item/seeds/cocaleaf
	name = "coca leaf"
	desc = "Лист куста коки, содержащий мощный психоактивный алкалоид, известный как «кокаин»."
	icon = 'modular_bluemoon/icons/obj/hydroponics/cocoleaf.dmi'
	icon_state = "cocoleaf"
	foodtype = FRUIT
	tastes = list("leaves" = 1)
	distill_reagent = /datum/reagent/consumable/ethanol/sins_delight
	recycle_result = /obj/item/reagent_containers/cocaine
	prefer_grind = TRUE // пестик по умолчанию давит предмет в жидкость, а нам нужен порошок

/obj/item/reagent_containers/food/snacks/grown/cocaleaf/on_grind()
	..()
	new /obj/item/reagent_containers/cocaine(drop_location())
