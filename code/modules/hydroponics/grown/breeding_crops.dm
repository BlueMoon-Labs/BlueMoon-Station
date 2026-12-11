/obj/item/seeds/cucumber
	name = "pack of cucumber seeds"
	desc = "Из этих семян вырастут огурцы."
	icon = 'icons/obj/hydroponics/plant_breeding.dmi'
	icon_state = "seed-cucumber"
	species = "cucumber"
	plantname = "Cucumber Plant"
	product = /obj/item/reagent_containers/food/snacks/grown/cucumber
	growing_icon = 'icons/obj/hydroponics/plant_breeding.dmi'
	maturation = 10
	production = 1
	yield = 5
	instability = 15
	graft_gene = /datum/plant_gene/trait/safe_instability
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment = 0.1)

/obj/item/reagent_containers/food/snacks/grown/cucumber
	seed = /obj/item/seeds/cucumber
	name = "cucumber"
	desc = "Хрустящий огурец прямо с грядки."
	icon_state = "cucumber"
	foodtype = VEGETABLES
	tastes = list("огурец" = 1)

/obj/item/seeds/olive
	name = "pack of olive seeds"
	desc = "Из этих семян вырастет оливковое дерево."
	icon = 'icons/obj/hydroponics/plant_breeding.dmi'
	icon_state = "seed-olive"
	species = "olive"
	plantname = "Olive Tree"
	product = /obj/item/reagent_containers/food/snacks/grown/olive
	growing_icon = 'icons/obj/hydroponics/plant_breeding.dmi'
	lifespan = 100
	endurance = 35
	maturation = 10
	yield = 5
	graft_gene = /datum/plant_gene/trait/stable_stats
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment = 0.1)

/obj/item/reagent_containers/food/snacks/grown/olive
	seed = /obj/item/seeds/olive
	name = "olive"
	desc = "Солоноватый плод, из которого можно выжать масло для готовки."
	icon_state = "olive"
	foodtype = FRUIT
	tastes = list("оливка" = 1)
	grind_results = list(/datum/reagent/consumable/cooking_oil = 0)

/obj/item/seeds/plum
	name = "pack of plum seeds"
	desc = "Из этих семян вырастет сливовое дерево."
	icon = 'icons/obj/hydroponics/plant_breeding.dmi'
	icon_state = "seed-plum"
	species = "plum"
	plantname = "Plum Tree"
	product = /obj/item/reagent_containers/food/snacks/grown/plum
	growing_icon = 'icons/obj/hydroponics/plant_breeding.dmi'
	lifespan = 55
	endurance = 35
	yield = 5
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/plum/plumb)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment = 0.1)

/obj/item/reagent_containers/food/snacks/grown/plum
	seed = /obj/item/seeds/plum
	name = "plum"
	desc = "Спелая слива с кислой кожицей."
	icon_state = "plum"
	foodtype = FRUIT
	tastes = list("слива" = 1)

/obj/item/seeds/plum/plumb
	name = "pack of plumb seeds"
	desc = "Из этих семян вырастут необычайно тяжёлые сливы."
	icon_state = "seed-plumb"
	icon_harvest = "plumb-harvest"
	plantname = "Plumb Tree"
	product = /obj/item/reagent_containers/food/snacks/grown/plum/plumb
	mutatelist = null
	graft_gene = /datum/plant_gene/trait/never_mutate
	rarity = 30
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment = 0.1, /datum/reagent/iron = 0.04)

/obj/item/reagent_containers/food/snacks/grown/plum/plumb
	seed = /obj/item/seeds/plum/plumb
	name = "plumb"
	desc = "Эта слива тяжелее, чем выглядит."
	icon_state = "plumb"
	tastes = list("слива" = 1, "металл" = 1)
