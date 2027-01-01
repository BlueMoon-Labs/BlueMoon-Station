#define ROASTED_PEANUT_BUTTER_AMOUNT 3

/obj/item/seeds/peanutseed
	name = "pack of peanut seeds"
	desc = "Из этих семян вырастают плоды, которые ботанически классифицируются как бобовые, но в обиходе называются орехами."
	icon_state = "seed-peanut"
	species = "peanut"
	plantname = "Peanut Vines"
	product = /obj/item/reagent_containers/food/snacks/grown/peanut
	yield = 6
	growthstages = 4
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.02, /datum/reagent/consumable/nutriment = 0.15, /datum/reagent/consumable/cooking_oil = 0.03)

/obj/item/reagent_containers/food/snacks/grown/peanut
	seed = /obj/item/seeds/peanutseed
	name = "peanut"
	desc = "Арахис для любителей похрустеть. Сначала обжарьте или высушите его, затем измельчите в арахисовую пасту."
	icon_state = "peanut"
	filling_color = "#C4AE7A"
	bitesize = 100
	foodtype = VEGETABLES
	cooked_type = /obj/item/reagent_containers/food/snacks/roasted_peanuts

/obj/item/reagent_containers/food/snacks/grown/peanut/make_dryable()
	AddElement(/datum/element/dryable, /obj/item/reagent_containers/food/snacks/roasted_peanuts)

/obj/item/reagent_containers/food/snacks/roasted_peanuts
	name = "roasted peanuts"
	desc = "Горсть жареного арахиса, с солью или без. Его можно измельчить в арахисовую пасту."
	icon_state = "roasted_peanuts"
	foodtype = VEGETABLES
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 1)
	juice_results = list(/datum/reagent/consumable/peanut_butter = ROASTED_PEANUT_BUTTER_AMOUNT)
	grind_results = list(/datum/reagent/consumable/peanut_butter = ROASTED_PEANUT_BUTTER_AMOUNT)

#undef ROASTED_PEANUT_BUTTER_AMOUNT
