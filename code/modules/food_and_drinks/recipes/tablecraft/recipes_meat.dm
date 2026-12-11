// see code/module/crafting/table.dm

////////////////////////////////////////////////KEBABS////////////////////////////////////////////////

/datum/crafting_recipe/food/humankebab
	name = "Human kebab"
	reqs = list(
		/obj/item/stack/rods = 1,
		/obj/item/reagent_containers/food/snacks/meat/steak/plain/human = 2
	)
	result = /obj/item/reagent_containers/food/snacks/kebab/human
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/kebab
	name = "Kebab"
	reqs = list(
		/obj/item/stack/rods = 1,
		/obj/item/reagent_containers/food/snacks/meat/steak = 2
	)
	result = /obj/item/reagent_containers/food/snacks/kebab/monkey
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/shawarma
	cooking_method = NONE
	name = "Shawarma"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meat/ready_kebab = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/datum/reagent/consumable/mayonnaise = 5
	)
	result = /obj/item/reagent_containers/food/snacks/shawarma
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/shawarma_cheese
	cooking_method = NONE
	name = "Cheese shawarma"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meat/ready_kebab = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/reagent_containers/food/snacks/store/cheesewheel = 1,
		/datum/reagent/consumable/mayonnaise = 5
	)
	result = /obj/item/reagent_containers/food/snacks/shawarma/cheese
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/shawarma_spicy
	cooking_method = NONE
	name = "Spicy shawarma"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meat/ready_kebab = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/datum/reagent/consumable/mayonnaise = 5
	)
	result = /obj/item/reagent_containers/food/snacks/shawarma/spicy
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/tofukebab
	name = "Tofu kebab"
	reqs = list(
		/obj/item/stack/rods = 1,
		/obj/item/reagent_containers/food/snacks/tofu = 2
	)
	result = /obj/item/reagent_containers/food/snacks/kebab/tofu
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/tailkebab
	name = "Lizard tail kebab"
	reqs = list(
		/obj/item/stack/rods = 1,
		/obj/item/organ/tail/lizard = 1
	)
	result = /obj/item/reagent_containers/food/snacks/kebab/tail
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/fiestaskewer
	name = "Fiesta Skewer"
	reqs = list(
		/obj/item/stack/rods = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/meat/cutlet = 1,
		/obj/item/reagent_containers/food/snacks/grown/corn = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1
	)
	result = /obj/item/reagent_containers/food/snacks/kebab/fiesta
	subcategory = CAT_MEAT

// see code/module/crafting/table.dm

////////////////////////////////////////////////MR SPIDER////////////////////////////////////////////////

/datum/crafting_recipe/food/spidereggsham
	name = "Spider eggs ham"
	reqs = list(
		/datum/reagent/consumable/sodiumchloride = 1,
		/obj/item/reagent_containers/food/snacks/spidereggs = 1,
		/obj/item/reagent_containers/food/snacks/meat/cutlet/spider = 2
	)
	result = /obj/item/reagent_containers/food/snacks/spidereggsham
	subcategory = CAT_MEAT

////////////////////////////////////////////////MISC RECIPE's////////////////////////////////////////////////

/datum/crafting_recipe/food/meatslab
	cooking_method = NONE
	name = "Meat Slab"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meat/rawcutlet = 3,
	)
	tools = list(/obj/item/kitchen/efink)
	result = /obj/item/reagent_containers/food/snacks/meat/slab
	subcategory = CAT_MEAT


/datum/crafting_recipe/food/ribs
	name = "BBQ Ribs"
	reqs = list(
		/datum/reagent/consumable/bbqsauce = 5,
		/obj/item/reagent_containers/food/snacks/meat/steak/plain = 2,
		/obj/item/stack/rods = 2
	)
	result = /obj/item/reagent_containers/food/snacks/bbqribs
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/nugget
	cooking_method = COOK_FRYER
	name = "Chicken nugget"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meat/cutlet = 1
	)
	result = /obj/item/reagent_containers/food/snacks/nugget
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/sweet_and_sour
	name = "Sweet and sour \"chicken\""
	reqs = list(
		/obj/item/reagent_containers/food/snacks/nugget = 2,
		/obj/item/reagent_containers/food/snacks/pineappleslice = 1,
		/datum/reagent/consumable/soysauce = 2,
		/datum/reagent/consumable/sodiumchloride = 1
	)
	result = /obj/item/reagent_containers/food/snacks/sweet_and_sour
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/corndog
	cooking_method = COOK_FRYER
	name = "Corndog meal"
	reqs = list(
		/obj/item/stack/rods = 1,
		/obj/item/reagent_containers/food/snacks/meat/cutlet = 1,
		/obj/item/reagent_containers/food/snacks/bun = 1,
		/datum/reagent/consumable/mustard = 5,
		/datum/reagent/consumable/ketchup = 5
	)
	result = /obj/item/reagent_containers/food/snacks/corndog
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/cornedbeef
	name = "Corned beef"
	reqs = list(
		/datum/reagent/consumable/sodiumchloride = 5,
		/obj/item/reagent_containers/food/snacks/meat/steak = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 2
	)
	result = /obj/item/reagent_containers/food/snacks/cornedbeef
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/bearsteak
	cooking_method = NONE // This recipe is flambéed with a lighter.
	name = "Filet migrawr"
	reqs = list(
		/datum/reagent/consumable/ethanol/manly_dorf = 5,
		/obj/item/reagent_containers/food/snacks/meat/steak/bear = 1,
	)
	tools = list(/obj/item/lighter)
	result = /obj/item/reagent_containers/food/snacks/bearsteak
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/stewedsoymeat
	name = "Stewed soymeat"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/soydope = 2,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1
	)
	result = /obj/item/reagent_containers/food/snacks/stewedsoymeat
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/sausage
	name = "Sausage"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meatball = 1,
		/obj/item/reagent_containers/food/snacks/meat/cutlet = 2
	)
	result = /obj/item/reagent_containers/food/snacks/sausage
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/meatloaf
	cooking_method = COOK_OVEN
	name = "Meatloaf"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meat/cutlet = 4,
		/datum/reagent/consumable/eggyolk = 10,
		/datum/reagent/consumable/ketchup = 5
	)
	result = /obj/item/reagent_containers/food/snacks/meatloaf
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/pigblanket
	cooking_method = COOK_OVEN
	name = "Pig in a Blanket"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/bun = 1,
		/obj/item/reagent_containers/food/snacks/butter = 1,
		/obj/item/reagent_containers/food/snacks/meat/cutlet = 1
	)
	result = /obj/item/reagent_containers/food/snacks/pigblanket
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/ratkebab
	name = "Rat Kebab"
	reqs = list(
		/obj/item/stack/rods = 1,
		/obj/item/reagent_containers/food/snacks/deadmouse = 1
	)
	result = /obj/item/reagent_containers/food/snacks/kebab/rat
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/doubleratkebab
	name = "Double Rat Kebab"
	reqs = list(
		/obj/item/stack/rods = 1,
		/obj/item/reagent_containers/food/snacks/deadmouse = 2
	)
	result = /obj/item/reagent_containers/food/snacks/kebab/rat/double
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/ricepork
	name = "Rice and pork"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/salad/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/meat/cutlet = 2
	)
	result = /obj/item/reagent_containers/food/snacks/salad/ricepork
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/gumbo
	cooking_method = COOK_STOVE
	name = "Black eyed gumbo"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/salad/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/grown/peas = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/meat/cutlet = 1
	)
	result = /obj/item/reagent_containers/food/snacks/salad/gumbo
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/goliathcalamari
	cooking_method = COOK_FRYER
	name = "Goliath Calamari"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meat/slab/goliath = 2,
		/datum/reagent/consumable/cooking_oil = 10
	)
	result = /obj/item/reagent_containers/food/snacks/goliathcalamari
	subcategory = CAT_MEAT

// MARTIAN //
/datum/crafting_recipe/food/katsu_fillet
	cooking_method = COOK_FRYER
	name = "Katsu fillet"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meat/rawcutlet = 1,
		/obj/item/reagent_containers/food/snacks/breadslice/reispan = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/katsu_fillet
	subcategory = CAT_EAST

/datum/crafting_recipe/food/surstromming
	cooking_method = NONE
	name = "Surstromming"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/carpmeat = 10,
		/obj/item/stack/sheet/metal = 1
	)
	result = /obj/item/reagent_containers/food/snacks/surstromming
	subcategory = CAT_MEAT
