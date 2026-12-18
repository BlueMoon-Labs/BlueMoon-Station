////////////////////////////////////////////////SALAD////////////////////////////////////////////////


/datum/crafting_recipe/food/yakisoba_katsu
	cooking_method = COOK_GRIDDLE
	name = "Yakisoba katsu"
	reqs = list(
		/datum/reagent/consumable/worcestershire = 3,
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/boiledspaghetti = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/onion_slice = 1,
		/obj/item/reagent_containers/food/snacks/katsu_fillet = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/salad/yakisoba_katsu
	subcategory = CAT_SALAD

/datum/crafting_recipe/food/bulgogi_noodles
	cooking_method = COOK_GRIDDLE
	name = "Bulgogi noodles"
	reqs = list(
		/datum/reagent/consumable/nutriment/soup/teriyaki = 4,
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/spaghetti/boilednoodles = 1,
		/obj/item/reagent_containers/food/snacks/meat/cutlet = 1,
		/obj/item/reagent_containers/food/snacks/grown/apple = 1,
		/obj/item/reagent_containers/food/snacks/grown/garlic = 1,
		/obj/item/reagent_containers/food/snacks/onion_slice = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/salad/bulgogi_noodles
	subcategory = CAT_SALAD

/datum/crafting_recipe/food/shrimpcaesar
	name = "Shrimp Caesar salad"
	reqs = list(
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/grown/garlic = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/meat/shrimp = 3,
	)
	result = /obj/item/reagent_containers/food/snacks/salad/shrimpcaesar
	subcategory = CAT_SALAD
