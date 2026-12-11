// Adapted from the shared tablecraft recipes in NovaSector and Bubberstation.
// Olive oil uses BlueMoon's cooking oil, which can be ground from olives.

/datum/crafting_recipe/food/greek_salad
	name = "Greek salad"
	reqs = list(
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/olive = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/onion_slice/red = 2,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/datum/reagent/consumable/cooking_oil = 5,
		/obj/item/reagent_containers/food/snacks/grown/cucumber = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/salad/greek
	subcategory = CAT_SALAD

/datum/crafting_recipe/food/spring_salad
	name = "Spring salad"
	reqs = list(
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 2,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/grown/peas = 1,
		/datum/reagent/consumable/cooking_oil = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/salad/spring
	subcategory = CAT_SALAD

/datum/crafting_recipe/food/potato_salad
	name = "Potato salad"
	reqs = list(
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 2,
		/obj/item/reagent_containers/food/snacks/boiledegg = 2,
		/obj/item/reagent_containers/food/snacks/grown/onion = 1,
		/datum/reagent/consumable/mayonnaise = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/salad/potato
	subcategory = CAT_SALAD

/datum/crafting_recipe/food/antipasto_salad
	name = "Antipasto salad"
	reqs = list(
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 2,
		/obj/item/reagent_containers/food/snacks/grown/olive = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/meat/cutlet = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/salad/antipasto
	subcategory = CAT_SALAD

/datum/crafting_recipe/food/pita_bread
	name = "Pita bread"
	reqs = list(
		/datum/reagent/consumable/flour = 10,
		/datum/reagent/water = 5,
		/datum/reagent/consumable/cooking_oil = 2,
		/datum/reagent/consumable/sugar = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/pita_bread
	subcategory = CAT_BREAD
	cooking_method = COOK_OVEN

/datum/crafting_recipe/food/tzatziki_sauce
	name = "Tzatziki sauce"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/cucumber = 1,
		/obj/item/reagent_containers/food/snacks/grown/garlic = 1,
		/datum/reagent/consumable/cooking_oil = 2,
		/datum/reagent/consumable/sodiumchloride = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/tzatziki_sauce
	subcategory = CAT_MISCFOOD

/datum/crafting_recipe/food/tzatziki_and_pita_bread
	name = "Pita with tzatziki"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/tzatziki_sauce = 1,
		/obj/item/reagent_containers/food/snacks/pita_bread = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/tzatziki_and_pita_bread
	subcategory = CAT_BREAD
	cooking_method = NONE

/datum/crafting_recipe/food/sauteed_eggplant
	name = "Sautéed eggplant"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/eggplant = 1,
		/obj/item/reagent_containers/food/snacks/grown/garlic = 1,
		/datum/reagent/consumable/cooking_oil = 3,
	)
	result = /obj/item/reagent_containers/food/snacks/sauteed_eggplant
	subcategory = CAT_MISCFOOD
	cooking_method = COOK_GRIDDLE

/datum/crafting_recipe/food/stuffed_eggplant
	name = "Stuffed eggplant"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/eggplant = 1,
		/obj/item/reagent_containers/food/snacks/grown/garlic = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/meat/cutlet = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/stuffed_eggplant
	subcategory = CAT_MEAT
	cooking_method = COOK_OVEN

/datum/crafting_recipe/food/baba_ghanoush
	name = "Baba ghanoush"
	reqs = list(
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/pita_bread = 1,
		/obj/item/reagent_containers/food/snacks/grown/eggplant = 1,
		/obj/item/reagent_containers/food/snacks/grown/garlic = 1,
		/datum/reagent/consumable/cooking_oil = 5,
		/datum/reagent/consumable/lemonjuice = 3,
	)
	result = /obj/item/reagent_containers/food/snacks/baba_ghanoush
	subcategory = CAT_MISCFOOD

/datum/crafting_recipe/food/bechamel_sauce
	name = "Béchamel sauce"
	reqs = list(
		/obj/item/reagent_containers/glass/bowl = 1,
		/datum/reagent/consumable/milk = 10,
		/datum/reagent/consumable/flour = 5,
		/obj/item/reagent_containers/food/snacks/butter = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/bechamel_sauce
	subcategory = CAT_MISCFOOD
	cooking_method = COOK_STOVE

/datum/crafting_recipe/food/moussaka
	name = "Moussaka"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/eggplant = 2,
		/obj/item/reagent_containers/food/snacks/grown/garlic = 1,
		/obj/item/reagent_containers/food/snacks/grown/onion = 1,
		/obj/item/reagent_containers/food/snacks/meat/cutlet = 1,
		/obj/item/reagent_containers/food/snacks/bechamel_sauce = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moussaka
	subcategory = CAT_MEAT
	cooking_method = COOK_OVEN

/datum/crafting_recipe/food/falafel
	name = "Falafel"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/soybeans = 1,
		/obj/item/reagent_containers/food/snacks/grown/garlic = 1,
		/obj/item/reagent_containers/food/snacks/grown/onion = 1,
		/obj/item/reagent_containers/food/snacks/grown/herbs = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/falafel
	subcategory = CAT_MISCFOOD
	cooking_method = COOK_FRYER

/datum/crafting_recipe/food/pierogi
	name = "Pierogi"
	reqs = list(
		/obj/item/reagent_containers/glass/bowl = 1,
		/datum/reagent/water = 10,
		/obj/item/reagent_containers/food/snacks/doughslice = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
		/obj/item/reagent_containers/food/snacks/grown/onion = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/pierogi
	subcategory = CAT_MISCFOOD
	cooking_method = COOK_STOVE

/datum/crafting_recipe/food/pierogi/cheese
	name = "Cheese pierogi"
	reqs = list(
		/obj/item/reagent_containers/glass/bowl = 1,
		/datum/reagent/water = 10,
		/obj/item/reagent_containers/food/snacks/doughslice = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/pierogi/cheese

/datum/crafting_recipe/food/pierogi/meat
	name = "Meat pierogi"
	reqs = list(
		/obj/item/reagent_containers/glass/bowl = 1,
		/datum/reagent/water = 10,
		/obj/item/reagent_containers/food/snacks/doughslice = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
		/obj/item/reagent_containers/food/snacks/meat/cutlet = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/pierogi/meat

/datum/crafting_recipe/food/mac_n_cheese
	name = "Mac and cheese"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledspaghetti = 1,
		/obj/item/reagent_containers/food/snacks/bechamel_sauce = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 2,
		/obj/item/reagent_containers/food/snacks/breadslice/plain = 1,
		/datum/reagent/consumable/blackpepper = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/mac_n_cheese
	subcategory = CAT_SPAGHETTI
	cooking_method = COOK_OVEN

/datum/crafting_recipe/food/carbonara
	name = "Spaghetti carbonara"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledspaghetti = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/meat/bacon = 1,
		/obj/item/reagent_containers/food/snacks/egg = 1,
		/datum/reagent/consumable/blackpepper = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/carbonara
	subcategory = CAT_SPAGHETTI
	cooking_method = COOK_GRIDDLE

/datum/crafting_recipe/food/fried_chicken
	name = "Fried chicken"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meat/slab/chicken = 1,
		/datum/reagent/consumable/flour = 5,
		/datum/reagent/consumable/corn_starch = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/fried_chicken
	subcategory = CAT_MEAT
	cooking_method = COOK_FRYER

/datum/crafting_recipe/food/beef_stroganoff
	name = "Beef stroganoff"
	reqs = list(
		/obj/item/reagent_containers/glass/bowl = 1,
		/datum/reagent/consumable/flour = 5,
		/datum/reagent/consumable/milk = 5,
		/datum/reagent/consumable/sodiumchloride = 2,
		/datum/reagent/consumable/blackpepper = 2,
		/obj/item/reagent_containers/food/snacks/grown/mushroom = 2,
		/obj/item/reagent_containers/food/snacks/grown/onion = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/meat/steak = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/beef_stroganoff
	subcategory = CAT_MEAT
	cooking_method = COOK_STOVE

/datum/crafting_recipe/food/beef_wellington
	name = "Beef wellington"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meat/steak = 1,
		/obj/item/reagent_containers/food/snacks/grown/mushroom = 1,
		/obj/item/reagent_containers/food/snacks/grown/garlic = 1,
		/obj/item/reagent_containers/food/snacks/meat/bacon = 1,
		/obj/item/reagent_containers/food/snacks/flatdough = 1,
		/datum/reagent/consumable/cream = 5,
		/datum/reagent/consumable/sodiumchloride = 2,
		/datum/reagent/consumable/blackpepper = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/beef_wellington
	subcategory = CAT_MEAT
	cooking_method = COOK_OVEN

/datum/crafting_recipe/food/futomaki_sushi_roll
	cooking_method = NONE // Served raw.
	name = "Futomaki sushi roll"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sea_weed = 1,
		/obj/item/reagent_containers/food/snacks/sushi_rice = 1,
		/obj/item/reagent_containers/food/snacks/boiledegg = 1,
		/obj/item/food/fishmeat = 1,
		/obj/item/reagent_containers/food/snacks/grown/cucumber = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/futomaki_sushi_roll
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/philadelphia_sushi_roll
	cooking_method = NONE // Served raw.
	name = "Philadelphia sushi roll"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sea_weed = 1,
		/obj/item/reagent_containers/food/snacks/sushi_rice = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/food/fishmeat = 1,
		/obj/item/reagent_containers/food/snacks/grown/cucumber = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/philadelphia_sushi_roll
	subcategory = CAT_SEAFOOD
