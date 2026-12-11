// Adapted from the supplied NovaSector recipes_moth.dm for BlueMoon's pantry and tablecraft.
// Olive oil becomes corn oil; unavailable cheese varieties use cheddar/curds.
// Pesto and bechamel are assembled from their ingredients, soups are bowl items.

/datum/crafting_recipe/food/herby_cheese
	name = "Herby cheese"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/curd_cheese = 1,
		/obj/item/reagent_containers/food/snacks/grown/herbs = 4,
		/obj/item/reagent_containers/glass/bowl = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/herby_cheese
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_grilled_cheese
	cooking_method = COOK_GRIDDLE
	name = "Grilled cheese (mothic)"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/cheesewedge = 2,
		/datum/reagent/consumable/cornoil = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/grilled_cheese
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/mothic_salad
	name = "Mothic salad"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/reagent_containers/food/snacks/onion_slice/red = 2,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/mothic_salad
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/toasted_seeds
	cooking_method = COOK_OVEN
	name = "Toasted seeds"
	reqs = list(
		/obj/item/seeds/sunflower = 1,
		/obj/item/seeds/pumpkin = 1,
		/obj/item/seeds/poppy = 1,
		/datum/reagent/consumable/cornoil = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/toasted_seeds
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/engine_fodder
	name = "Engine fodder"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/moth/toasted_seeds = 1,
		/obj/item/reagent_containers/food/snacks/chocolatebar = 1,
		/obj/item/reagent_containers/food/snacks/popcorn = 1,
		/obj/item/reagent_containers/food/snacks/roasted_peanuts = 1,
		/obj/item/reagent_containers/food/snacks/chips = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/engine_fodder
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/mothic_pizza_dough
	name = "Mothic pizza dough"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/dough = 1,
		/obj/item/reagent_containers/food/snacks/grown/corn = 1,
		/datum/reagent/consumable/flour = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/mothic_pizza_dough
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/squeaking_stir_fry
	cooking_method = COOK_GRIDDLE
	name = "Skeklitmischtpoppl (Squeaking stir fry)"
	reqs = list(
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/cheese_curds = 1,
		/obj/item/reagent_containers/food/snacks/tofu = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/salad/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/onion_slice = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/squeaking_stir_fry
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/sweet_chili_cabbage_wrap
	name = "Sweet chili cabbage wrap"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/moth/grilled_cheese = 1,
		/obj/item/reagent_containers/food/snacks/moth/mothic_salad = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/datum/reagent/consumable/honey = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/sweet_chili_cabbage_wrap
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/loaded_curds
	name = "Ozlsettitæloskekllön ede pommes (Loaded curds and fries)"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/soup/moth_chili_sin_carne = 1,
		/obj/item/reagent_containers/food/snacks/cheese_curds = 1,
		/obj/item/reagent_containers/food/snacks/onion_slice = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/fries = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/loaded_curds
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_baked_cheese
	cooking_method = COOK_OVEN
	name = "Baked cheese wheel"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/store/cheesewheel = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/baked_cheese
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/baked_cheese_platter
	name = "Stanntkraktælo (Baked cheese platter)"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/moth/baked_cheese = 1,
		/obj/item/reagent_containers/food/snacks/breadslice/plain = 3,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/baked_cheese_platter
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/raw_green_lasagne
	name = "Raw green lasagne al forno"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/moth/herby_cheese = 1,
		/obj/item/reagent_containers/food/snacks/boiledspaghetti = 2,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/datum/reagent/consumable/milk = 5,
		/datum/reagent/consumable/flour = 5,
		/datum/reagent/consumable/cornoil = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/raw_green_lasagne
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/raw_baked_rice
	name = "Big rice pan (raw)"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/soup/vegetable = 1,
		/obj/item/reagent_containers/food/snacks/salad/boiledrice = 2,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/grown/herbs = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/raw_baked_rice
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_oven_baked_corn
	cooking_method = COOK_OVEN
	name = "Oven-baked corn"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/corn = 1,
		/datum/reagent/consumable/cornoil = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/oven_baked_corn
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/buttered_baked_corn
	name = "Buttered baked corn"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/moth/oven_baked_corn = 1,
		/obj/item/reagent_containers/food/snacks/butter = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/buttered_baked_corn
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/fiesta_corn_skillet
	cooking_method = COOK_GRIDDLE
	name = "Fiesta corn skillet"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/moth/oven_baked_corn = 1,
		/obj/item/reagent_containers/food/snacks/cornchips = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 2,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/onion_slice = 2,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/fiesta_corn_skillet
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_ratatouille
	name = "Raw ratatouille"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/grown/onion/red = 1,
		/obj/item/reagent_containers/food/snacks/grown/eggplant = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/datum/reagent/consumable/cornoil = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/raw_ratatouille
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/mozzarella_sticks
	cooking_method = COOK_FRYER
	name = "Mozzarella sticks"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/breadslice/plain = 2,
		/datum/reagent/consumable/cornoil = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/mozzarella_sticks
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/raw_stuffed_peppers
	name = "Raw voltölpapriken (Stuffed peppers)"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/moth/herby_cheese = 1,
		/obj/item/reagent_containers/food/snacks/onion_slice = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/raw_stuffed_peppers
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/fueljacks_lunch
	name = "Fueljack's lunch"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
		/obj/item/reagent_containers/food/snacks/onion_slice = 2,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/fueljacks_lunch
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/mac_balls
	cooking_method = COOK_FRYER
	name = "Macheronirölen (Mac balls)"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/boiledspaghetti = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/grown/corn = 1,
		/datum/reagent/consumable/ketchup = 5,
		/datum/reagent/consumable/flour = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/mac_balls
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_sustenance_bar
	name = "Fleet sustenance bar"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/tofu = 2,
		/obj/item/reagent_containers/food/snacks/grown/herbs = 1,
		/datum/reagent/consumable/flour = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/sustenance_bar
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/hua_mulan_congee
	cooking_method = COOK_STOVE
	name = "Hua Mulan congee"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/moth/rice_porridge = 1,
		/obj/item/reagent_containers/food/snacks/meat/bacon = 1,
		/obj/item/reagent_containers/food/snacks/friedegg = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/hua_mulan_congee
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/fried_eggplant_polenta
	cooking_method = COOK_GRIDDLE
	name = "Fried eggplant and polenta"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/moth/cornmeal_porridge = 1,
		/obj/item/reagent_containers/food/snacks/grown/eggplant = 1,
		/obj/item/reagent_containers/food/snacks/breadslice/plain = 2,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/datum/reagent/consumable/ketchup = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/fried_eggplant_polenta
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/caprese_salad
	name = "Caprese salad"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/grown/herbs = 1,
		/datum/reagent/consumable/cornoil = 2,
		/datum/reagent/consumable/vinegar = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/caprese_salad
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/fleet_salad
	name = "Lörtonknusksolt (Fleet salad)"
	reqs = list(
		/datum/reagent/consumable/cornoil = 2,
		/datum/reagent/consumable/vinegar = 2,
		/obj/item/reagent_containers/food/snacks/breadslice/plain = 1,
		/obj/item/reagent_containers/food/snacks/moth/grilled_cheese = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/moth/mothic_salad = 1,
		/obj/item/reagent_containers/glass/bowl = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/fleet_salad
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/cotton_salad
	name = "Flöfrölenknusksolt (Cotton salad)"
	reqs = list(
		/datum/reagent/consumable/cornoil = 2,
		/datum/reagent/consumable/vinegar = 2,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/moth/mothic_salad = 1,
		/obj/item/grown/cotton = 2,
		/obj/item/reagent_containers/glass/bowl = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/cotton_salad
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_kachumbari
	name = "Kæniatknusksolt (Kenyan salad)"
	reqs = list(
		/datum/reagent/consumable/limejuice = 2,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/grown/herbs = 1,
		/obj/item/reagent_containers/food/snacks/grown/onion/red = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/moth/oven_baked_corn = 1,
		/obj/item/reagent_containers/glass/bowl = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/moth_kachumbari
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/raw_mothic_margherita
	name = "Raw mothic margherita pizza"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/moth/mothic_pizza_dough = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 2,
		/obj/item/reagent_containers/food/snacks/grown/herbs = 1,
		/datum/reagent/consumable/ketchup = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/raw_mothic_margherita
	subcategory = CAT_PIZZA

/datum/crafting_recipe/food/raw_mothic_firecracker
	name = "Raw mothic firecracker pizza"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/moth/mothic_pizza_dough = 1,
		/datum/reagent/consumable/bbqsauce = 10,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/moth/oven_baked_corn = 1,
		/obj/item/reagent_containers/food/snacks/grown/ghost_chili = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/raw_mothic_firecracker
	subcategory = CAT_PIZZA

/datum/crafting_recipe/food/raw_mothic_five_cheese
	name = "Raw mothic five-cheese pizza"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/moth/mothic_pizza_dough = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 2,
		/obj/item/reagent_containers/food/snacks/moth/herby_cheese = 1,
		/obj/item/reagent_containers/food/snacks/cheese_curds = 1,
		/obj/item/reagent_containers/food/snacks/curd_cheese = 1,
		/datum/reagent/consumable/ketchup = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/raw_mothic_five_cheese
	subcategory = CAT_PIZZA

/datum/crafting_recipe/food/raw_mothic_white_pie
	name = "Raw mothic white-pie pizza"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/moth/mothic_pizza_dough = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 2,
		/obj/item/reagent_containers/food/snacks/grown/garlic = 1,
		/obj/item/reagent_containers/food/snacks/grown/herbs = 1,
		/datum/reagent/consumable/milk = 5,
		/datum/reagent/consumable/flour = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/raw_mothic_white_pie
	subcategory = CAT_PIZZA

/datum/crafting_recipe/food/raw_mothic_pesto
	name = "Raw mothic pesto pizza"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/moth/mothic_pizza_dough = 1,
		/obj/item/reagent_containers/food/snacks/moth/herby_cheese = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/datum/reagent/consumable/ketchup = 5,
		/datum/reagent/consumable/cornoil = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/raw_mothic_pesto
	subcategory = CAT_PIZZA

/datum/crafting_recipe/food/raw_mothic_garlic
	name = "Raw mothic garlic pizzabread"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/moth/mothic_pizza_dough = 1,
		/obj/item/reagent_containers/food/snacks/butter = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/grown/garlic = 1,
		/obj/item/reagent_containers/food/snacks/grown/herbs = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/raw_mothic_garlic
	subcategory = CAT_PIZZA

/datum/crafting_recipe/food/moth_cornbread
	name = "Raw cornbread"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/dough = 1,
		/obj/item/reagent_containers/food/snacks/grown/corn = 1,
		/datum/reagent/consumable/sugar = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/raw_cornbread
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_cheese_cakes
	cooking_method = COOK_OVEN
	name = "Ælorölen (Cheesecake balls)"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/curd_cheese = 1,
		/obj/item/reagent_containers/food/snacks/chocolatebar = 1,
		/datum/reagent/consumable/flour = 5,
		/datum/reagent/consumable/sugar = 5,
		/datum/reagent/consumable/honey = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/moth_cheese_cakes
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/mothmallow
	name = "Mothmallows"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/soybeans = 1,
		/datum/reagent/consumable/vanilla = 5,
		/datum/reagent/consumable/sugar = 15,
		/datum/reagent/consumable/ethanol/rum = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/store/cake/mothmallow
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moffin
	cooking_method = COOK_OVEN
	name = "Moffin"
	reqs = list(
		/datum/reagent/consumable/milk = 5,
		/obj/item/reagent_containers/food/snacks/pastrybase = 1,
		/obj/item/stack/sheet/cloth = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/muffin/moffin
	subcategory = CAT_MOTH

// Soup recipes follow the existing BlueMoon bowl crafting convention.
/datum/crafting_recipe/food/moth_cotton_soup
	cooking_method = COOK_STOVE
	name = "Flöfrölenmæsch (Cottonball soup)"
	reqs = list(
		/datum/reagent/water = 10,
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/grown/cotton = 1,
		/obj/item/reagent_containers/food/snacks/grown/onion = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/grown/eggplant = 1,
		/obj/item/reagent_containers/food/snacks/moth/oven_baked_corn = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/moth_cotton_soup
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_cheese_soup
	cooking_method = COOK_STOVE
	name = "Ælosterrmæsch (Cheese soup)"
	reqs = list(
		/datum/reagent/water = 10,
		/datum/reagent/consumable/milk = 5,
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/doughslice = 2,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 2,
		/obj/item/reagent_containers/food/snacks/butter = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato/sweet = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/moth_cheese_soup
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_seed_soup
	cooking_method = COOK_STOVE
	name = "Misklmæsch (Seed soup)"
	reqs = list(
		/datum/reagent/water = 10,
		/datum/reagent/consumable/vinegar = 5,
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/seeds/sunflower = 1,
		/obj/item/seeds/poppy/lily = 1,
		/obj/item/seeds/ambrosia = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/moth_seed_soup
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_bean_stew
	cooking_method = COOK_STOVE
	name = "Prickeldröndolhaskl (Spicy bean stew)"
	reqs = list(
		/datum/reagent/water = 10,
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/beans = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/grown/onion = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/moth/oven_baked_corn = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/moth_bean_stew
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_oat_stew
	cooking_method = COOK_STOVE
	name = "Häfmisklhaskl (Oat stew)"
	reqs = list(
		/datum/reagent/water = 10,
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/oat = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato/sweet = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/moth_oat_stew
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_fire_soup
	cooking_method = COOK_STOVE
	name = "Tömpröttkrakklmæsch (Heartburn soup)"
	reqs = list(
		/datum/reagent/water = 10,
		/datum/reagent/consumable/yoghurt = 10,
		/datum/reagent/consumable/vinegar = 5,
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/ghost_chili = 1,
		/obj/item/reagent_containers/food/snacks/tofu = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/moth_fire_soup
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_rice_porridge
	cooking_method = COOK_STOVE
	name = "Rice porridge"
	reqs = list(
		/datum/reagent/water = 10,
		/datum/reagent/consumable/sodiumchloride = 1,
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/salad/boiledrice = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/rice_porridge
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_toechtauese_rice_porridge
	cooking_method = COOK_STOVE
	name = "Töchtaüse rice porridge"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/moth/rice_porridge = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/datum/reagent/consumable/sugar = 5,
		/datum/reagent/consumable/honey = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/toechtauese_rice_porridge
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_red_porridge
	cooking_method = COOK_STOVE
	name = "Eltsløsk ül a priktæolk (Red porridge and yoghurt)"
	reqs = list(
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/redbeet = 1,
		/datum/reagent/consumable/vanilla = 5,
		/datum/reagent/consumable/yoghurt = 10,
		/datum/reagent/consumable/sugar = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/red_porridge
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_cornmeal_porridge
	cooking_method = COOK_STOVE
	name = "Cornmeal porridge"
	reqs = list(
		/datum/reagent/water = 10,
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/corn = 1,
		/datum/reagent/consumable/flour = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/cornmeal_porridge
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_cheesy_porridge
	cooking_method = COOK_STOVE
	name = "Cheesy porridge"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/moth/cornmeal_porridge = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/curd_cheese = 1,
		/obj/item/reagent_containers/food/snacks/butter = 1,
		/datum/reagent/consumable/milk = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/moth/cheesy_porridge
	subcategory = CAT_MOTH

/datum/crafting_recipe/food/moth_chili_sin_carne
	cooking_method = COOK_STOVE
	name = "Chili Sin Carne (Vegetarian chili)"
	reqs = list(
		/datum/reagent/water = 10,
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/beans = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/grown/onion = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/soup/moth_chili_sin_carne
	subcategory = CAT_MOTH
