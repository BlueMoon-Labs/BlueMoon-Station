// see code/module/crafting/table.dm

///////////////////////Sushi Components///////////////////////////

/datum/crafting_recipe/food/sushi_rice
	cooking_method = COOK_STOVE
	name = "Sushi Rice"
	reqs = list(
		/datum/reagent/water  = 40,
		/datum/reagent/consumable/rice = 10
	)
	result = /obj/item/reagent_containers/food/snacks/sushi_rice
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/sea_weed
	name = "Sea Weed Sheet"
	reqs = list(
		/datum/reagent/water = 30,
		/datum/reagent/consumable/soysauce = 5,
		/obj/item/reagent_containers/food/snacks/grown/kudzupod = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sea_weed
	subcategory = CAT_SEAFOOD

//////////////////////////Sushi/////////////////////////////////

/datum/crafting_recipe/food/sashimi
	cooking_method = NONE // Served raw.
	name = "Sashimi"
	reqs = list(
		/datum/reagent/consumable/soysauce = 5,
		/obj/item/reagent_containers/food/snacks/spidereggs = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1
	)
	result = /obj/item/reagent_containers/food/snacks/sashimi
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/riceball
	name = "Onigiri"
	reqs = list(
		/datum/reagent/consumable/soysauce = 1,
		/obj/item/reagent_containers/food/snacks/sea_weed = 1,
		/obj/item/reagent_containers/food/snacks/sushi_rice = 1
	)
	result = /obj/item/reagent_containers/food/snacks/riceball
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/sushie_egg
	name = "Tobiko"
	reqs = list(
		/datum/reagent/consumable/soysauce = 6,
		/obj/item/reagent_containers/food/snacks/spidereggs = 1,
		/obj/item/reagent_containers/food/snacks/sea_weed = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/tobiko
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/sushie_basic
	cooking_method = NONE // Served raw.
	name = "Funa Hosomaki"
	reqs = list(
		/datum/reagent/consumable/soysauce = 3,
		/obj/item/reagent_containers/food/snacks/sushi_rice = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 2,
		/obj/item/reagent_containers/food/snacks/sea_weed = 3,
	)
	result = /obj/item/reagent_containers/food/snacks/sushie_basic
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/sushie_adv
	cooking_method = NONE // Served raw.
	name = "Funa Nigiri"
	reqs = list(
		/datum/reagent/consumable/soysauce = 5,
		/obj/item/reagent_containers/food/snacks/sushi_rice = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1
	)
	result = /obj/item/reagent_containers/food/snacks/sushie_adv
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/sushie_pro
	cooking_method = NONE // Served raw.
	name = "Well made Funa Nigiri"
	reqs = list(
		/datum/reagent/consumable/soysauce = 10,
		/obj/item/reagent_containers/food/snacks/sushi_rice = 2,
		/obj/item/reagent_containers/food/snacks/carpmeat = 5,
		/obj/item/reagent_containers/food/snacks/sea_weed = 1
	)
	result = /obj/item/reagent_containers/food/snacks/sushie_pro
	subcategory = CAT_SEAFOOD

//////////////////////////////////////////////FISH///////////////////////////////////////////

/datum/crafting_recipe/food/tuna_can
	name = "Can of Tuna"
	reqs = list(
		/datum/reagent/consumable/sodiumchloride = 15,
		/datum/reagent/consumable/cooking_oil = 5,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/tuna
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/crab_rangoon
	cooking_method = COOK_FRYER
	name = "Crab Rangoon"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/doughslice = 1,
		/datum/reagent/consumable/cream = 5,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/meat/crab = 1
	)
	result = /obj/item/reagent_containers/food/snacks/crab_rangoon
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/cubancarp
	cooking_method = COOK_GRIDDLE
	name = "Cuban carp"
	reqs = list(
		/datum/reagent/consumable/flour = 5,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1
	)
	result = /obj/item/reagent_containers/food/snacks/cubancarp
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/fishfingers
	cooking_method = COOK_FRYER
	name = "Fish fingers"
	reqs = list(
		/datum/reagent/consumable/flour = 5,
		/obj/item/reagent_containers/food/snacks/bun = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1
	)
	result = /obj/item/reagent_containers/food/snacks/fishfingers
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/fishandchips
	cooking_method = COOK_FRYER
	name = "Fish and chips"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/fries = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1
	)
	result = /obj/item/reagent_containers/food/snacks/fishandchips
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/fishfry
	cooking_method = COOK_FRYER
	name = "Fish fry"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/corn = 1,
		/obj/item/reagent_containers/food/snacks/grown/peas =1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1
	)
	result = /obj/item/reagent_containers/food/snacks/fishfry
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/vegetariansushiroll
	name ="Vegetarian sushi roll"
	reqs = list(
		/datum/reagent/consumable/soysauce = 3,
		/obj/item/reagent_containers/food/snacks/sushi_rice = 1,
		/obj/item/reagent_containers/food/snacks/sea_weed = 3,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1
	)
	result = /obj/item/reagent_containers/food/snacks/vegetariansushiroll
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/spicyfiletroll
	cooking_method = NONE // Served raw.
	name ="Spicy filet sushi roll"
	reqs = list(
		/datum/reagent/consumable/soysauce = 3,
		/obj/item/reagent_containers/food/snacks/sushi_rice = 1,
		/obj/item/reagent_containers/food/snacks/sea_weed = 3,
		/obj/item/reagent_containers/food/snacks/carpmeat = 2,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/grown/onion = 1
	)
	result = /obj/item/reagent_containers/food/snacks/spicyfiletsushiroll
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/meat_poke
	name ="Meat poke"
	reqs = list(
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/sea_weed = 1,
		/obj/item/reagent_containers/food/snacks/sushi_rice = 1,
		/obj/item/reagent_containers/food/snacks/meat/cutlet = 3,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/reagent_containers/food/snacks/tofu = 1,
		/datum/reagent/consumable/soysauce = 1
	)
	result = /obj/item/reagent_containers/food/snacks/meat_poke
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/fish_poke
	cooking_method = NONE // Served raw.
	name ="Fish poke"
	reqs = list(
		/obj/item/reagent_containers/glass/bowl = 1,
		/obj/item/reagent_containers/food/snacks/sea_weed = 1,
		/obj/item/reagent_containers/food/snacks/sushi_rice = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1,
		/obj/item/reagent_containers/food/snacks/tofu = 1,
		/datum/reagent/consumable/soysauce = 1
	)
	result = /obj/item/reagent_containers/food/snacks/fish_poke
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/sushi_feline
	cooking_method = NONE // Served raw.
	name = "Neko roll"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sushi_rice = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1,
		/datum/reagent/consumable/soysauce = 2,
		/datum/reagent/consumable/sugar = 1
	)
	result = /obj/item/reagent_containers/food/snacks/sushi_feline
	subcategory = CAT_SEAFOOD

/datum/crafting_recipe/food/sushi_feline/nekobara
	name = "Nekobara roll"
	reqs = list(
		/datum/reagent/consumable/soysauce = 5,
		/datum/reagent/consumable/sugar = 2,
		/obj/item/reagent_containers/food/snacks/sushi_rice = 4,
		/obj/item/reagent_containers/food/snacks/carpmeat = 2
	)
	result = /obj/item/reagent_containers/food/snacks/sushi_feline/nekobara
	subcategory = CAT_SEAFOOD
