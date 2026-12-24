/// Exercise the port through snack crafting, appliance cooking and real slicing.
/datum/unit_test/moth_food_preparation/Run()
	var/mob/living/carbon/human/chef = allocate(/mob/living/carbon/human)
	var/obj/item/kitchen/knife/knife = allocate(/obj/item/kitchen/knife)
	var/turf/kitchen = run_loc_floor_bottom_left
	var/recipes_checked = 0
	for(var/datum/crafting_recipe/food/recipe in GLOB.crafting_recipes)
		if(!ispath(recipe.result, /obj/item/reagent_containers/food/snacks/moth) && recipe.subcategory != CAT_MOTH)
			continue
		recipes_checked++
		var/list/ingredients = list()
		for(var/ingredient_type in recipe.reqs)
			if(!ispath(ingredient_type, /obj/item))
				continue
			for(var/i in 1 to recipe.reqs[ingredient_type])
				ingredients += allocate(ingredient_type)
		var/obj/item/reagent_containers/food/snacks/dish = allocate(recipe.result, kitchen)
		dish.CheckParts(ingredients, recipe)
		TEST_ASSERT(dish.reagents.total_volume > 0, "[recipe.type] crafts an empty snack")
		TEST_ASSERT(dish.icon_state in icon_states(dish.icon), "Missing sprite on [dish.type]")
		if(dish.cooked_type)
			var/cooked_type = dish.cooked_type
			var/method = raw_food_heat_method(dish.type, cooked_type)
			var/obj/item/reagent_containers/food/snacks/cooked = dish.apply_cooking_heat(method, cooking_seconds_needed(method), kitchen)
			TEST_ASSERT_NOTNULL(cooked, "Kitchen appliance did not produce [cooked_type]")
			allocated += cooked
			dish = cooked
			TEST_ASSERT(!(dish.foodtype & RAW), "[dish.type] is still raw after cooking")
			TEST_ASSERT(dish.reagents.total_volume > 0, "[dish.type] lost its reagents when cooked")
			TEST_ASSERT(dish.icon_state in icon_states(dish.icon), "Missing cooked sprite on [dish.type]")
		if(dish.slice_path)
			var/slice_type = dish.slice_path
			var/slice_count = dish.slices_num
			var/total_reagents = dish.reagents.total_volume
			dish.StartProcessingAtom(chef, knife, list(TOOL_PROCESSING_RESULT = slice_type, TOOL_PROCESSING_AMOUNT = slice_count, TOOL_PROCESSING_TIME = 0))
			var/actual_slices = 0
			var/sliced_reagents = 0
			for(var/obj/item/reagent_containers/food/snacks/slice in kitchen)
				if(!istype(slice, slice_type))
					continue
				allocated += slice
				actual_slices++
				sliced_reagents += slice.reagents.total_volume
				TEST_ASSERT(abs(slice.reagents.total_volume - total_reagents / slice_count) < 0.1, "Uneven portions for [recipe.type]")
				TEST_ASSERT(slice.icon_state in icon_states(slice.icon), "Missing slice sprite on [slice.type]")
				qdel(slice)
			TEST_ASSERT_EQUAL(actual_slices, slice_count, "Wrong number of portions for [recipe.type]")
			TEST_ASSERT(abs(sliced_reagents - total_reagents) < 0.1, "Slicing [recipe.type] changed its total reagents")
		else
			qdel(dish)
	TEST_ASSERT(recipes_checked > 0, "Moth recipes were not registered")

/// Craft every recipe with real nearby ingredients, including drainable reagents.
/datum/unit_test/moth_food_crafting/Run()
	var/mob/living/carbon/human/chef = allocate(/mob/living/carbon/human)
	var/datum/component/personal_crafting/crafting = chef.GetComponent(/datum/component/personal_crafting)
	TEST_ASSERT_NOTNULL(crafting, "Chef has no crafting component")
	for(var/datum/crafting_recipe/food/registered_recipe in GLOB.crafting_recipes)
		if(!ispath(registered_recipe.result, /obj/item/reagent_containers/food/snacks/moth) && registered_recipe.subcategory != CAT_MOTH)
			continue
		if(registered_recipe.cooking_method == COOK_STOVE)
			continue // Stove recipes use the pot directly, not the tablecraft backend.
		var/datum/crafting_recipe/food/recipe = new registered_recipe.type
		allocated += recipe
		recipe.time = 0
		var/list/items = list()
		var/list/stacks = list()
		var/list/reagent_containers = list()
		for(var/ingredient_type in recipe.reqs)
			var/amount = recipe.reqs[ingredient_type]
			if(ispath(ingredient_type, /datum/reagent))
				var/obj/item/reagent_containers/glass/beaker/container = allocate(/obj/item/reagent_containers/glass/beaker)
				reagent_containers[ingredient_type] = container
			else if(ispath(ingredient_type, /obj/item/stack))
				var/obj/item/stack/ingredient = allocate(ingredient_type, get_turf(chef), amount + 1)
				stacks[ingredient] = amount
			else
				for(var/i in 1 to amount)
					items += allocate(ingredient_type)
		if(length(reagent_containers))
			TEST_ASSERT(!crafting.check_contents(chef, recipe, crafting.get_surroundings(chef)), "[recipe.type] is available without required reagents")
			var/missing_reagent_result = crafting.construct_item(chef, recipe)
			TEST_ASSERT(!isatom(missing_reagent_result), "[recipe.type] crafted without required reagents")
		for(var/reagent_type in reagent_containers)
			var/obj/item/reagent_containers/container = reagent_containers[reagent_type]
			// A separate beaker per reagent prevents preparation-time reactions.
			container.reagents.add_reagent(reagent_type, recipe.reqs[reagent_type] + 1)
		TEST_ASSERT(crafting.check_contents(chef, recipe, crafting.get_surroundings(chef)), "Ingredients for [recipe.type] are not available")
		var/result = crafting.construct_item(chef, recipe)
		if(recipe.cooking_method)
			TEST_ASSERT(istype(result, /obj/item/cooking_preparation), "[recipe.type] skipped its preparation step")
			var/obj/item/cooking_preparation/preparation = result
			allocated += preparation
			result = preparation.apply_cooking_heat(recipe.cooking_method, cooking_seconds_needed(recipe.cooking_method), get_turf(chef))
		TEST_ASSERT(istype(result, recipe.result), "[recipe.type] did not craft its expected result: [result]")
		allocated += result
		for(var/obj/item/ingredient as anything in items)
			TEST_ASSERT(QDELETED(ingredient), "[recipe.type] did not consume [ingredient.type]")
		for(var/obj/item/stack/ingredient as anything in stacks)
			TEST_ASSERT_EQUAL(ingredient.amount, 1, "[recipe.type] consumed the wrong stack amount")
			qdel(ingredient)
		for(var/reagent_type in reagent_containers)
			var/obj/item/reagent_containers/container = reagent_containers[reagent_type]
			TEST_ASSERT_EQUAL(container.reagents.get_reagent_amount(reagent_type), 1, "[recipe.type] consumed the wrong reagent amount")
			qdel(container)
		qdel(result)

/// A topped-up raw pizza must not lose any of its contents when baked.
/datum/unit_test/moth_pizza_reagent_capacity/Run()
	var/turf/kitchen = run_loc_floor_bottom_left
	var/pizzas_checked = 0
	for(var/datum/crafting_recipe/food/recipe in GLOB.crafting_recipes)
		if(!ispath(recipe.result, /obj/item/reagent_containers/food/snacks/moth))
			continue
		var/obj/item/reagent_containers/food/snacks/raw_type = recipe.result
		if(!ispath(initial(raw_type.cooked_type), /obj/item/reagent_containers/food/snacks/pizza))
			continue
		pizzas_checked++
		var/obj/item/reagent_containers/food/snacks/raw = allocate(raw_type, kitchen)
		raw.reagents.add_reagent(/datum/reagent/water, raw.reagents.maximum_volume - raw.reagents.total_volume)
		var/list/contents = list()
		for(var/datum/reagent/reagent as anything in raw.reagents.reagent_list)
			contents[reagent.type] = reagent.volume
		var/expected_volume = raw.reagents.total_volume
		var/cooked_type = raw.cooked_type
		var/obj/item/reagent_containers/food/snacks/cooked = raw.apply_cooking_heat(COOK_OVEN, cooking_seconds_needed(COOK_OVEN), kitchen)
		TEST_ASSERT_NOTNULL(cooked, "Baking [raw_type] did not produce a pizza")
		allocated += cooked
		TEST_ASSERT_EQUAL(cooked.reagents.total_volume, expected_volume, "[cooked_type] lost reagents when cooked at capacity")
		for(var/reagent_type in contents)
			TEST_ASSERT(abs(cooked.reagents.get_reagent_amount(reagent_type) - contents[reagent_type]) < 0.01, "[cooked_type] lost [reagent_type] when cooked")
		qdel(cooked)
	TEST_ASSERT_EQUAL(pizzas_checked, 6, "All six mothic pizzas must be checked")

/// Water alone must not consume an incomplete soup batch; the completed dish keeps plant reagents.
/datum/unit_test/stovetop_soup/Run()
	var/mob/living/carbon/human/chef = allocate(/mob/living/carbon/human)
	var/obj/item/reagent_containers/glass/soup_pot/pot = allocate(/obj/item/reagent_containers/glass/soup_pot)
	var/obj/item/reagent_containers/food/snacks/grown/tomato/first_tomato = allocate(/obj/item/reagent_containers/food/snacks/grown/tomato, pot)
	first_tomato.reagents.add_reagent(/datum/reagent/consumable/sodiumchloride, 2)
	pot.reagents.add_reagent(/datum/reagent/water, 20)
	pot.heat_on_stove(cooking_seconds_needed(COOK_STOVE), chef)
	TEST_ASSERT_NULL(pot.cooked_dish, "Water turned into wish soup even though the pot had a tomato")
	TEST_ASSERT_EQUAL(first_tomato.loc, pot, "The incomplete recipe lost its tomato")
	TEST_ASSERT_EQUAL(pot.reagents.get_reagent_amount(/datum/reagent/water), 20, "The incomplete recipe consumed water")
	var/obj/item/reagent_containers/food/snacks/grown/tomato/second_tomato = allocate(/obj/item/reagent_containers/food/snacks/grown/tomato)
	second_tomato.forceMove(pot)
	var/cooking_time = cooking_seconds_needed(COOK_STOVE)
	pot.heat_on_stove(cooking_time - 1, chef)
	TEST_ASSERT_NULL(pot.cooked_dish, "Soup was cooked too early")
	pot.heat_on_stove(1, chef)
	var/obj/item/reagent_containers/food/snacks/soup/tomato/soup = pot.cooked_dish
	TEST_ASSERT(istype(soup), "The pot did not select tomato soup")
	allocated += soup
	TEST_ASSERT(soup.reagents.has_reagent(/datum/reagent/consumable/sodiumchloride, 2), "Tomato soup lost a reagent from the harvest")
	TEST_ASSERT_EQUAL(pot.reagents.get_reagent_amount(/datum/reagent/water), 10, "The pot consumed the wrong amount of water")
	var/obj/item/reagent_containers/glass/bowl/bowl = allocate(/obj/item/reagent_containers/glass/bowl)
	chef.put_in_hands(bowl)
	pot.altattackby(bowl, chef)
	TEST_ASSERT_NULL(pot.cooked_dish, "The served dish could be ladled out again")
	TEST_ASSERT_EQUAL(soup.loc, chef, "The cook didn't receive the bowl of soup")

/// Multiple complete ingredient sets cook together, without free portions or nutrition.
/datum/unit_test/stovetop_soup_batch/Run()
	var/mob/living/carbon/human/chef = allocate(/mob/living/carbon/human)
	var/obj/item/reagent_containers/glass/soup_pot/pot = allocate(/obj/item/reagent_containers/glass/soup_pot)
	for(var/index in 1 to 4)
		allocate(/obj/item/reagent_containers/food/snacks/grown/tomato, pot)
	pot.reagents.add_reagent(/datum/reagent/water, 20)
	pot.heat_on_stove(cooking_seconds_needed(COOK_STOVE), chef)
	TEST_ASSERT_EQUAL(length(pot.cooked_portions), 2, "Four tomatoes must cook two full portions in one cycle")
	TEST_ASSERT_EQUAL(pot.reagents.total_volume, 0, "The batch did not consume exactly two recipe sets")
	for(var/index in 1 to 2)
		var/obj/item/reagent_containers/food/snacks/soup/tomato/soup = pot.cooked_dish
		TEST_ASSERT(istype(soup), "The batch changed its recipe while serving")
		allocated += soup
		var/obj/item/reagent_containers/glass/bowl/bowl = allocate(/obj/item/reagent_containers/glass/bowl)
		chef.put_in_hands(bowl)
		pot.attackby(bowl, chef)
		TEST_ASSERT_EQUAL(soup.loc, chef, "The bowl did not serve the next portion")
		soup.forceMove(get_turf(chef))
	TEST_ASSERT_NULL(pot.cooked_dish, "The empty batch can still serve a portion")
	TEST_ASSERT_EQUAL(length(pot.cooked_portions), 0, "Served portions stayed in the pot")

/// Real bowl clicks must serve food objects, both on the range and on the pot itself.
/datum/unit_test/stovetop_soup_serving_clicks/Run()
	for(var/on_stove in list(FALSE, TRUE))
		for(var/secondary_click in list(FALSE, TRUE))
			var/mob/living/carbon/human/chef = allocate(/mob/living/carbon/human)
			var/obj/item/reagent_containers/glass/soup_pot/pot = allocate(/obj/item/reagent_containers/glass/soup_pot)
			var/atom/target = pot
			if(on_stove)
				var/obj/machinery/oven/range/oven = allocate(/obj/machinery/oven/range)
				pot.forceMove(oven)
				oven.pot = pot
				target = oven
			for(var/index in 1 to 4)
				allocate(/obj/item/reagent_containers/food/snacks/grown/tomato, pot)
			pot.reagents.add_reagent(/datum/reagent/water, 25)
			pot.heat_on_stove(cooking_seconds_needed(COOK_STOVE), chef)
			TEST_ASSERT_EQUAL(length(pot.cooked_portions), 2, "The serving test did not prepare two portions")
			for(var/index in 1 to 2)
				var/obj/item/reagent_containers/food/snacks/soup/tomato/soup = pot.cooked_dish
				TEST_ASSERT(istype(soup), "The next portion is not tomato soup")
				allocated += soup
				var/expected_volume = soup.reagents.total_volume
				var/obj/item/reagent_containers/glass/bowl/bowl = allocate(/obj/item/reagent_containers/glass/bowl)
				TEST_ASSERT(chef.put_in_active_hand(bowl), "The chef could not hold the empty bowl")
				TEST_ASSERT(bowl.CheckAttackCooldown(chef, target), "The serving test was blocked by click cooldown")
				if(secondary_click)
					bowl.rightclick_melee_attack_chain(chef, target)
				else
					bowl.melee_attack_chain(chef, target)
				TEST_ASSERT(QDELETED(bowl), "The serving click did not consume the empty bowl (stove=[on_stove], secondary=[secondary_click])")
				TEST_ASSERT_EQUAL(chef.get_active_held_item(), soup, "The serving click did not replace the bowl with soup")
				TEST_ASSERT_EQUAL(length(pot.cooked_portions), 2 - index, "The serving click took the wrong number of portions")
				TEST_ASSERT_EQUAL(soup.reagents.total_volume, expected_volume, "Serving changed the portion's nutrition")
				TEST_ASSERT_EQUAL(pot.reagents.get_reagent_amount(/datum/reagent/water), 5, "Serving transferred the leftover cooking water")
				chef.dropItemToGround(soup)
			TEST_ASSERT_NULL(pot.cooked_dish, "The soup stayed in the pot after both serving clicks")

/// Emptying a pot on an active burner must stop its boiling sound.
/datum/unit_test/stovetop_empty_pot_sound/Run()
	var/obj/machinery/oven/range/oven = allocate(/obj/machinery/oven/range)
	var/obj/item/reagent_containers/glass/soup_pot/pot = allocate(/obj/item/reagent_containers/glass/soup_pot, oven)
	oven.set_machine_stat(0)
	oven.pot = pot
	oven.burner_on = TRUE
	pot.reagents.add_reagent(/datum/reagent/water, 5)
	oven.process(1)
	TEST_ASSERT_NOTNULL(oven.boiling_loop.timerid, "A filled pot did not start the boiling sound")
	pot.reagents.clear_reagents()
	oven.process(1)
	TEST_ASSERT_NULL(oven.boiling_loop.timerid, "The empty pot kept its boiling sound running")

/// A machine cannot turn stove ingredients into an unusable preparation.
/datum/unit_test/stovetop_machine_crafting/Run()
	var/obj/machinery/power/manufacturing/crafter/cooker/cooker = allocate(/obj/machinery/power/manufacturing/crafter/cooker)
	var/turf/kitchen = get_turf(cooker)
	var/datum/crafting_recipe/food/tomatosoup/recipe = allocate(/datum/crafting_recipe/food/tomatosoup)
	var/obj/item/reagent_containers/food/snacks/grown/tomato/first_tomato = allocate(/obj/item/reagent_containers/food/snacks/grown/tomato, kitchen)
	var/obj/item/reagent_containers/food/snacks/grown/tomato/second_tomato = allocate(/obj/item/reagent_containers/food/snacks/grown/tomato, kitchen)
	var/obj/item/reagent_containers/glass/beaker/water = allocate(/obj/item/reagent_containers/glass/beaker, kitchen)
	allocate(/obj/item/reagent_containers/glass/bowl, kitchen)
	water.reagents.add_reagent(/datum/reagent/water, 10)
	TEST_ASSERT(cooker.craftsman.check_contents(cooker, recipe, cooker.craftsman.get_surroundings(cooker)), "The cooker could not find the complete soup ingredients")
	var/result = cooker.craftsman.construct_item(cooker, recipe)
	TEST_ASSERT(istext(result), "The cooker created a preparation that cannot be boiled")
	TEST_ASSERT_EQUAL(first_tomato.loc, kitchen, "Rejecting the recipe consumed a tomato")
	TEST_ASSERT_EQUAL(second_tomato.loc, kitchen, "Rejecting the recipe consumed a tomato")
	TEST_ASSERT_EQUAL(water.reagents.get_reagent_amount(/datum/reagent/water), 10, "Rejecting the recipe consumed water")

/// Microwave reheating must not replace the oven, griddle or stovetop.
/datum/unit_test/kitchen_microwave_separation/Run()
	for(var/raw_type in list(/obj/item/reagent_containers/food/snacks/dough, /obj/item/reagent_containers/food/snacks/meat/slab, /obj/item/reagent_containers/food/snacks/egg, /obj/item/food/fishmeat))
		var/obj/item/reagent_containers/food/snacks/raw = allocate(raw_type)
		var/expected_volume = raw.reagents.total_volume
		TEST_ASSERT(!(raw.microwave_act() & COMPONENT_MICROWAVE_SUCCESS), "Microwave cooked [raw_type] without its designated appliance")
		TEST_ASSERT(!QDELETED(raw), "Microwave destroyed the raw ingredient")
		TEST_ASSERT_EQUAL(raw.reagents.total_volume, expected_volume, "Microwave changed the raw ingredient's contents")
		TEST_ASSERT(!(SEND_SIGNAL(raw, COMSIG_ITEM_MICROWAVE_ACT) & COMPONENT_MICROWAVE_SUCCESS), "A microwave signal bypassed the appliance requirement")
	var/obj/item/reagent_containers/food/snacks/meat/steak/plain/steak = allocate(/obj/item/reagent_containers/food/snacks/meat/steak/plain)
	var/expected_volume = steak.reagents.total_volume
	TEST_ASSERT(steak.microwave_act() & COMPONENT_MICROWAVE_SUCCESS, "Microwave cannot reheat a cooked steak")
	TEST_ASSERT(!QDELETED(steak), "Reheating destroyed a finished dish")
	TEST_ASSERT_EQUAL(steak.reagents.total_volume, expected_volume, "Reheating changed the dish's nutrition")

// Решётка костра жарит мясо и рыбу с учётом времени, а не через обработчик микроволновки.
/datum/unit_test/kitchen_bonfire_cooking/Run()
	var/obj/structure/bonfire/bonfire = allocate(/obj/structure/bonfire)
	var/turf/kitchen = get_turf(bonfire)
	bonfire.grill = TRUE
	bonfire.StartBurning()
	TEST_ASSERT(bonfire.burning, "The test bonfire did not ignite")
	STOP_PROCESSING(SSobj, bonfire)
	var/mob/living/carbon/human/chef = allocate(/mob/living/carbon/human, get_step(kitchen, EAST))
	for(var/raw_type in list(/obj/item/reagent_containers/food/snacks/meat/slab, /obj/item/food/fishmeat))
		var/obj/item/reagent_containers/food/snacks/raw = allocate(raw_type)
		var/cooked_type = raw.cooked_type
		var/expected_volume = raw.reagents.total_volume
		TEST_ASSERT(chef.put_in_active_hand(raw), "The chef could not hold [raw_type]")
		bonfire.attackby(raw, chef)
		TEST_ASSERT_EQUAL(raw.loc, kitchen, "The bonfire did not accept [raw_type] onto its grill")
		bonfire.process(cooking_seconds_needed(COOK_GRIDDLE) - 1)
		TEST_ASSERT(!QDELETED(raw), "The bonfire cooked [raw_type] before enough heating time elapsed")
		bonfire.process(1)
		TEST_ASSERT(QDELETED(raw), "The bonfire did not cook [raw_type]")
		var/obj/item/reagent_containers/food/snacks/cooked = locate(cooked_type) in kitchen
		TEST_ASSERT_NOTNULL(cooked, "The bonfire did not produce [cooked_type]")
		allocated += cooked
		TEST_ASSERT(!(cooked.foodtype & RAW), "The bonfire's cooked result is still raw")
		for(var/reagent_type in cooked.bonus_reagents)
			expected_volume += cooked.bonus_reagents[reagent_type]
		TEST_ASSERT_EQUAL(cooked.reagents.total_volume, expected_volume, "The bonfire changed the cooked ingredient's nutrition")
		qdel(cooked)

// Костёр готовит заготовки для жарки, но не подменяет духовку и варку в кастрюле.
/datum/unit_test/kitchen_bonfire_heat_methods/Run()
	var/obj/structure/bonfire/bonfire = allocate(/obj/structure/bonfire)
	var/turf/kitchen = get_turf(bonfire)
	bonfire.grill = TRUE
	bonfire.StartBurning()
	TEST_ASSERT(bonfire.burning, "The test bonfire did not ignite")
	STOP_PROCESSING(SSobj, bonfire)
	var/datum/crafting_recipe/food/kebab/recipe = allocate(/datum/crafting_recipe/food/kebab)
	TEST_ASSERT_EQUAL(recipe.cooking_method, COOK_GRIDDLE, "The kebab recipe no longer requires grilling")
	var/obj/item/cooking_preparation/preparation = allocate(/obj/item/cooking_preparation, kitchen, recipe)
	allocate(/obj/item/stack/rods, preparation, 1, FALSE)
	for(var/index in 1 to 2)
		allocate(/obj/item/reagent_containers/food/snacks/meat/steak/plain, preparation)
	var/obj/item/reagent_containers/food/snacks/egg/egg = allocate(/obj/item/reagent_containers/food/snacks/egg, kitchen)
	var/obj/item/reagent_containers/food/snacks/dough/dough = allocate(/obj/item/reagent_containers/food/snacks/dough, kitchen)
	bonfire.process(cooking_seconds_needed(COOK_GRIDDLE))
	TEST_ASSERT(QDELETED(preparation), "The bonfire did not cook a griddle preparation")
	var/obj/item/reagent_containers/food/snacks/kebab/monkey/kebab = locate(recipe.result) in kitchen
	TEST_ASSERT_NOTNULL(kebab, "The bonfire did not produce the prepared kebab")
	allocated += kebab
	TEST_ASSERT(kebab.reagents.total_volume > 0, "The bonfire produced an empty kebab")
	TEST_ASSERT(!QDELETED(egg), "The bonfire boiled an egg without a pot")
	TEST_ASSERT_EQUAL(egg.seconds_heated, 0, "The bonfire applied stovetop heat to an egg")
	TEST_ASSERT(!QDELETED(dough), "The bonfire baked dough without an oven")
	TEST_ASSERT_EQUAL(dough.seconds_heated, 0, "The bonfire applied oven heat to dough")

/// Combining full ingredients must preserve every reagent and leave room for the cooking bonus.
/datum/unit_test/kitchen_combined_reagent_capacity/Run()
	var/datum/crafting_recipe/food/kebab/recipe = allocate(/datum/crafting_recipe/food/kebab)
	var/list/ingredients = list(allocate(/obj/item/stack/rods, run_loc_floor_bottom_left, 1, FALSE))
	var/expected_volume = 0
	for(var/index in 1 to 2)
		var/obj/item/reagent_containers/food/snacks/meat/steak/plain/steak = allocate(/obj/item/reagent_containers/food/snacks/meat/steak/plain)
		steak.reagents.clear_reagents()
		steak.reagents.add_reagent(/datum/reagent/consumable/nutriment, steak.reagents.maximum_volume)
		expected_volume += steak.reagents.total_volume
		ingredients += steak
	var/obj/item/reagent_containers/food/snacks/dish = recipe.finish_cooking(run_loc_floor_bottom_left, ingredients)
	allocated += dish
	for(var/reagent_type in dish.bonus_reagents)
		expected_volume += dish.bonus_reagents[reagent_type]
	TEST_ASSERT_EQUAL(dish.reagents.total_volume, expected_volume, "Cooking discarded reagents from a full ingredient")

/// A full raw ingredient must still receive its cooked result's nutrition bonus.
/datum/unit_test/kitchen_raw_reagent_capacity/Run()
	var/obj/item/reagent_containers/food/snacks/meat/slab/meat = allocate(/obj/item/reagent_containers/food/snacks/meat/slab)
	meat.reagents.clear_reagents()
	meat.reagents.add_reagent(/datum/reagent/consumable/nutriment, meat.reagents.maximum_volume)
	var/expected_volume = meat.reagents.total_volume
	var/obj/item/reagent_containers/food/snacks/dish = meat.apply_cooking_heat(COOK_GRIDDLE, cooking_seconds_needed(COOK_GRIDDLE), run_loc_floor_bottom_left)
	TEST_ASSERT_NOTNULL(dish, "The griddle did not cook a full meat slab")
	allocated += dish
	for(var/reagent_type in dish.bonus_reagents)
		expected_volume += dish.bonus_reagents[reagent_type]
	TEST_ASSERT_EQUAL(dish.reagents.total_volume, expected_volume, "A full raw ingredient lost its cooking bonus")

/// Salt water is still water when boiling individual ingredients.
/datum/unit_test/kitchen_saltwater_boiling/Run()
	var/obj/item/reagent_containers/glass/soup_pot/pot = allocate(/obj/item/reagent_containers/glass/soup_pot)
	var/obj/item/reagent_containers/food/snacks/egg/egg = allocate(/obj/item/reagent_containers/food/snacks/egg, pot)
	pot.reagents.add_reagent(/datum/reagent/water/salt, 10)
	pot.reagents.chem_temp = T0C + 100
	pot.heat_on_stove(cooking_seconds_needed(COOK_STOVE))
	TEST_ASSERT(QDELETED(egg), "Boiling salt water did not cook an egg")
	var/obj/item/reagent_containers/food/snacks/boiledegg/boiled_egg = locate() in pot
	TEST_ASSERT_NOTNULL(boiled_egg, "The pot did not contain a boiled egg")
	allocated += boiled_egg

/// All appliance preparations must consume a complete ingredient set and produce their named dish.
/datum/unit_test/kitchen_preparation_recipes/Run()
	var/mob/living/carbon/human/chef = allocate(/mob/living/carbon/human)
	var/datum/component/personal_crafting/crafting = chef.GetComponent(/datum/component/personal_crafting)
	var/obj/machinery/oven/oven = allocate(/obj/machinery/oven)
	var/obj/item/storage/bag/tray/oven/tray = allocate(/obj/item/storage/bag/tray/oven, oven)
	oven.set_machine_stat(0)
	oven.set_tray(tray)
	var/obj/machinery/griddle/griddle = allocate(/obj/machinery/griddle)
	griddle.set_machine_stat(0)
	griddle.on = TRUE
	var/obj/machinery/deepfryer/fryer = allocate(/obj/machinery/deepfryer)
	fryer.set_machine_stat(0)
	var/recipes_checked = 0
	for(var/datum/crafting_recipe/food/recipe in GLOB.crafting_recipes)
		if(!recipe.cooking_method || recipe.cooking_method == COOK_STOVE)
			continue
		recipes_checked++
		var/list/ingredients = list()
		for(var/requirement in recipe.reqs)
			var/amount = recipe.reqs[requirement]
			if(ispath(requirement, /datum/reagent))
				var/obj/item/reagent_containers/glass/beaker/container = allocate(/obj/item/reagent_containers/glass/beaker)
				container.reagents.maximum_volume = max(container.reagents.maximum_volume, amount)
				container.reagents.add_reagent(requirement, amount)
				ingredients += container
			else if(ispath(requirement, /obj/item/stack))
				ingredients += allocate(requirement, get_turf(chef), amount, FALSE)
			else
				for(var/index in 1 to amount)
					ingredients += allocate(requirement)
		for(var/catalyst in recipe.chem_catalysts)
			var/obj/item/reagent_containers/glass/beaker/container = allocate(/obj/item/reagent_containers/glass/beaker)
			container.reagents.add_reagent(catalyst, recipe.chem_catalysts[catalyst])
			ingredients += container
		var/result = crafting.construct_cooking_item(chef, recipe)
		if(!istype(result, /obj/item/cooking_preparation))
			TEST_FAIL("[recipe.type] could not prepare its complete ingredient set: [result]")
		else
			var/obj/item/cooking_preparation/preparation = result
			allocated += preparation
			chef.put_in_active_hand(preparation)
			var/atom/output_location
			switch(recipe.cooking_method)
				if(COOK_OVEN)
					oven.door_open = TRUE
					oven.attackby(preparation, chef)
					oven.door_open = FALSE
					oven.process(cooking_seconds_needed(COOK_OVEN))
					output_location = tray
				if(COOK_GRIDDLE)
					griddle.attackby(preparation, chef)
					griddle.process(cooking_seconds_needed(COOK_GRIDDLE))
					output_location = griddle
				if(COOK_FRYER)
					fryer.reagents.add_reagent(/datum/reagent/consumable/cooking_oil, fryer.reagents.maximum_volume)
					fryer.attackby(preparation, chef)
					fryer.process(cooking_seconds_needed(COOK_FRYER))
					output_location = fryer
			var/obj/item/reagent_containers/food/snacks/dish = locate(recipe.result) in output_location
			if(!istype(dish, recipe.result))
				TEST_FAIL("[recipe.type] did not produce [recipe.result] in its appliance")
			else if(!dish.reagents.total_volume)
				TEST_FAIL("[recipe.type] produced an empty dish")
			qdel(dish)
			qdel(preparation)
			if(recipe.cooking_method == COOK_FRYER)
				fryer.reset_frying()
		for(var/obj/item/ingredient as anything in ingredients)
			qdel(ingredient)
	TEST_ASSERT(recipes_checked > 0, "No preparation recipes were checked")

/// The fryer must finish a recipe only while powered, then serve the actual dish.
/datum/unit_test/kitchen_fryer_cooking/Run()
	var/mob/living/carbon/human/chef = allocate(/mob/living/carbon/human)
	var/datum/component/personal_crafting/crafting = chef.GetComponent(/datum/component/personal_crafting)
	var/datum/crafting_recipe/food/fishandchips/recipe = allocate(/datum/crafting_recipe/food/fishandchips)
	allocate(/obj/item/reagent_containers/food/snacks/fries)
	allocate(/obj/item/reagent_containers/food/snacks/carpmeat)
	var/obj/item/cooking_preparation/preparation = crafting.construct_cooking_item(chef, recipe)
	TEST_ASSERT(istype(preparation), "Could not prepare fish and chips")
	allocated += preparation
	var/obj/machinery/deepfryer/fryer = allocate(/obj/machinery/deepfryer)
	fryer.set_machine_stat(0)
	chef.put_in_active_hand(preparation)
	fryer.attackby(preparation, chef)
	TEST_ASSERT_EQUAL(fryer.frying, preparation, "The fryer did not accept its preparation")
	fryer.process(cooking_seconds_needed(COOK_FRYER) - 1)
	TEST_ASSERT(!QDELETED(preparation), "The fryer finished the recipe too early")
	fryer.set_machine_stat(NOPOWER)
	fryer.process(cooking_seconds_needed(COOK_FRYER))
	TEST_ASSERT(!QDELETED(preparation), "The fryer cooked during a power outage")
	fryer.set_machine_stat(0)
	fryer.process(1)
	var/obj/item/reagent_containers/food/snacks/dish = fryer.frying
	TEST_ASSERT(istype(dish, recipe.result), "The fryer did not produce fish and chips")
	allocated += dish
	TEST_ASSERT(dish.foodtype & FRIED, "The dish did not receive the fried food flag")
	fryer.on_attack_hand(chef)
	TEST_ASSERT_EQUAL(chef.get_active_held_item(), dish, "The fryer did not serve the finished dish")
	TEST_ASSERT_NULL(dish.GetComponent(/datum/component/fried), "Serving replaced the recipe with generic fried food")
	TEST_ASSERT_NULL(fryer.frying, "Serving left a stale frying item")

/// A stuck ingredient must not produce a preparation while remaining in the chef's hand.
/datum/unit_test/kitchen_stuck_ingredient/Run()
	var/mob/living/carbon/human/chef = allocate(/mob/living/carbon/human)
	var/datum/component/personal_crafting/crafting = chef.GetComponent(/datum/component/personal_crafting)
	var/datum/crafting_recipe/food/corgiburger/recipe = allocate(/datum/crafting_recipe/food/corgiburger)
	var/obj/item/reagent_containers/food/snacks/meat/slab/corgi/meat = allocate(/obj/item/reagent_containers/food/snacks/meat/slab/corgi)
	var/obj/item/reagent_containers/food/snacks/bun/bun = allocate(/obj/item/reagent_containers/food/snacks/bun)
	chef.put_in_active_hand(meat)
	ADD_TRAIT(meat, TRAIT_NODROP, TRAIT_SOURCE_UNIT_TESTS)
	var/result = crafting.construct_cooking_item(chef, recipe)
	if(isatom(result))
		allocated += result
	TEST_ASSERT(istext(result), "A preparation was created without consuming the stuck meat")
	TEST_ASSERT_EQUAL(meat.loc, chef, "Rejecting preparation moved the stuck meat")
	TEST_ASSERT(!QDELETED(bun), "Rejecting preparation consumed the bun")

/// Extra seasoning must not block rice, and incomplete rice must not become wish soup.
/datum/unit_test/kitchen_seasoned_rice/Run()
	var/mob/living/carbon/human/chef = allocate(/mob/living/carbon/human)
	var/obj/item/reagent_containers/glass/soup_pot/pot = allocate(/obj/item/reagent_containers/glass/soup_pot)
	pot.reagents.add_reagent(/datum/reagent/water, 40)
	pot.reagents.add_reagent(/datum/reagent/consumable/rice, 5)
	pot.reagents.add_reagent(/datum/reagent/consumable/sodiumchloride, 1)
	pot.heat_on_stove(cooking_seconds_needed(COOK_STOVE), chef)
	TEST_ASSERT_NULL(pot.cooked_dish, "Incomplete rice turned into wish soup")
	TEST_ASSERT_EQUAL(pot.reagents.get_reagent_amount(/datum/reagent/water), 40, "Incomplete rice consumed its water")
	pot.reagents.add_reagent(/datum/reagent/consumable/rice, 5)
	pot.heat_on_stove(cooking_seconds_needed(COOK_STOVE), chef)
	TEST_ASSERT(istype(pot.cooked_dish, /obj/item/reagent_containers/food/snacks/sushi_rice), "Seasoning blocked the complete sushi rice recipe")

/// Real rice-sack clicks must cook and serve sushi rice on the range.
/datum/unit_test/kitchen_sushi_rice_clicks/Run()
	for(var/on_stove in list(FALSE, TRUE))
		var/mob/living/carbon/human/chef = allocate(/mob/living/carbon/human)
		var/obj/machinery/oven/range/oven = allocate(/obj/machinery/oven/range)
		var/obj/item/reagent_containers/glass/soup_pot/pot = allocate(/obj/item/reagent_containers/glass/soup_pot)
		var/atom/target = pot
		if(on_stove)
			pot.forceMove(oven)
			oven.pot = pot
			target = oven
		var/obj/item/reagent_containers/food/condiment/rice/rice = allocate(/obj/item/reagent_containers/food/condiment/rice)
		rice.amount_per_transfer_from_this = 10
		chef.put_in_active_hand(rice)
		rice.melee_attack_chain(chef, target)
		TEST_ASSERT_EQUAL(pot.reagents.get_reagent_amount(/datum/reagent/consumable/rice), 10, "Rice-sack click failed (on_stove=[on_stove])")
		chef.dropItemToGround(rice)
		var/obj/item/reagent_containers/glass/beaker/water = allocate(/obj/item/reagent_containers/glass/beaker)
		water.reagents.add_reagent(/datum/reagent/water, 40)
		water.amount_per_transfer_from_this = 40
		chef.put_in_active_hand(water)
		water.melee_attack_chain(chef, target)
		TEST_ASSERT_EQUAL(pot.reagents.get_reagent_amount(/datum/reagent/water), 40, "Water click failed (on_stove=[on_stove])")
		chef.dropItemToGround(water)
		if(!on_stove)
			chef.put_in_active_hand(pot)
			oven.attackby(pot, chef)
		oven.set_machine_stat(0)
		oven.toggle_burner(chef)
		for(var/second in 1 to cooking_seconds_needed(COOK_STOVE))
			oven.process(1)
		TEST_ASSERT(istype(pot.cooked_dish, /obj/item/reagent_containers/food/snacks/sushi_rice), "The range failed to cook sushi rice (on_stove=[on_stove])")
		var/obj/item/reagent_containers/glass/bowl/bowl = allocate(/obj/item/reagent_containers/glass/bowl)
		chef.put_in_active_hand(bowl)
		bowl.melee_attack_chain(chef, oven)
		TEST_ASSERT(istype(chef.get_active_held_item(), /obj/item/reagent_containers/food/snacks/sushi_rice), "The bowl failed to serve sushi rice")
		qdel(chef.get_active_held_item())
		qdel(oven)
		qdel(chef)
		qdel(rice)
		qdel(water)

/// Exercise every registered stovetop recipe, including liquid-only sushi rice.
/datum/unit_test/kitchen_stovetop_recipes/Run()
	var/mob/living/carbon/human/chef = allocate(/mob/living/carbon/human)
	var/recipes_checked = 0
	for(var/datum/crafting_recipe/food/recipe in GLOB.crafting_recipes)
		if(recipe.cooking_method != COOK_STOVE || length(recipe.tools) || !recipe.always_availible)
			continue
		recipes_checked++
		var/obj/item/reagent_containers/glass/soup_pot/pot = allocate(/obj/item/reagent_containers/glass/soup_pot)
		for(var/requirement in recipe.reqs)
			var/amount = recipe.reqs[requirement]
			if(ispath(requirement, /datum/reagent))
				pot.reagents.add_reagent(requirement, amount)
			else if(requirement == /obj/item/reagent_containers/glass/bowl)
				continue
			else if(ispath(requirement, /obj/item/stack))
				allocate(requirement, pot, amount, FALSE)
			else
				for(var/index in 1 to amount)
					allocate(requirement, pot)
		for(var/catalyst in recipe.chem_catalysts)
			pot.reagents.add_reagent(catalyst, recipe.chem_catalysts[catalyst])
		pot.heat_on_stove(cooking_seconds_needed(COOK_STOVE), chef)
		if(!istype(pot.cooked_dish, recipe.result))
			TEST_FAIL("[recipe.type] produced [pot.cooked_dish?.type] instead of [recipe.result]")
		else
			TEST_ASSERT_EQUAL(length(pot.cooked_portions), 1, "[recipe.type] did not cook exactly one portion")
			TEST_ASSERT(pot.cooked_dish.reagents.total_volume > 0, "[recipe.type] produced an empty dish")
			if(istype(pot.cooked_dish, /obj/item/reagent_containers/food/snacks/soup/mystery))
				var/obj/item/reagent_containers/food/snacks/soup/mystery/soup = pot.cooked_dish
				TEST_ASSERT(soup.reagents.has_reagent(soup.extra_reagent, 5), "Mystery soup lost its random reagent when crafted")
		qdel(pot)
	TEST_ASSERT(recipes_checked > 0, "No stovetop recipes were checked")

/datum/unit_test/kitchen_recipe_heat_requirements/Run()
	var/datum/crafting_recipe/food/corgiburger/burger = allocate(/datum/crafting_recipe/food/corgiburger)
	TEST_ASSERT_EQUAL(burger.cooking_method, COOK_GRIDDLE, "A burger made from raw meat bypasses the griddle")
	var/datum/crafting_recipe/food/sushi_rice/rice = allocate(/datum/crafting_recipe/food/sushi_rice)
	TEST_ASSERT_EQUAL(rice.cooking_method, COOK_STOVE, "Sushi rice bypasses boiling")
	var/datum/crafting_recipe/food/sashimi/sashimi = allocate(/datum/crafting_recipe/food/sashimi)
	TEST_ASSERT_EQUAL(sashimi.cooking_method, NONE, "Sashimi must remain a raw dish")

/datum/unit_test/oven_cooking/Run()
	var/mob/living/carbon/human/chef = allocate(/mob/living/carbon/human)
	var/obj/machinery/oven/oven = allocate(/obj/machinery/oven)
	var/obj/item/storage/bag/tray/oven/tray = allocate(/obj/item/storage/bag/tray/oven)
	var/obj/item/reagent_containers/food/snacks/dough/dough = allocate(/obj/item/reagent_containers/food/snacks/dough)
	oven.set_machine_stat(0)
	oven.on_attack_hand(chef)
	chef.put_in_hands(tray)
	oven.attackby(tray, chef)
	TEST_ASSERT_EQUAL(oven.used_tray, tray, "The open oven did not accept its tray")
	chef.put_in_hands(dough)
	oven.attackby(dough, chef)
	TEST_ASSERT_EQUAL(dough.loc, tray, "The oven did not load dough onto the tray")
	oven.process(20)
	TEST_ASSERT_EQUAL(dough.seconds_heated, 0, "The oven baked with the door open")
	oven.on_attack_hand(chef)
	var/cooking_time = cooking_seconds_needed(COOK_OVEN)
	oven.process(cooking_time - 1)
	TEST_ASSERT(!QDELETED(dough), "The oven baked the bread too early")
	oven.set_machine_stat(NOPOWER)
	oven.process(20)
	TEST_ASSERT(!QDELETED(dough), "The oven baked during a power outage")
	oven.set_machine_stat(0)
	oven.process(1)
	var/obj/item/bread = locate(/obj/item/reagent_containers/food/snacks/store/bread/plain) in tray
	TEST_ASSERT_NOTNULL(bread, "The oven did not finish baking after power returned")
	allocated += bread

	var/obj/item/storage/bag/tray/serving_tray = allocate(/obj/item/storage/bag/tray)
	chef.put_in_hands(serving_tray)
	oven.altattackby(serving_tray, chef)
	TEST_ASSERT_EQUAL(bread.loc, tray, "The serving tray took food through the closed oven door")

	allocate(/obj/item/reagent_containers/food/snacks/breadslice/plain, tray)
	var/datum/component/storage/serving_storage = serving_tray.GetComponent(/datum/component/storage)
	serving_storage.max_items = 1
	oven.on_attack_hand(chef)
	TEST_ASSERT(oven.altattackby(serving_tray, chef), "The open oven did not accept the serving tray for pickup")
	TEST_ASSERT_EQUAL(length(serving_tray.contents), 1, "The serving tray did not collect exactly as much food as it could hold")
	TEST_ASSERT_EQUAL(length(tray.contents), 1, "Food that did not fit on the serving tray did not stay in the oven")
	TEST_ASSERT_EQUAL(oven.used_tray, tray, "Picking up food removed the baking tray from the oven")

/// Full and partial stacks must be spent even when the source cannot leave the cook's hand.
/datum/unit_test/cooking_stack_consumption/Run()
	var/mob/living/carbon/human/chef = allocate(/mob/living/carbon/human)
	var/datum/component/personal_crafting/crafting = chef.GetComponent(/datum/component/personal_crafting)
	var/datum/crafting_recipe/food/kebab/recipe = allocate(/datum/crafting_recipe/food/kebab)
	recipe.time = 0
	for(var/amount in 1 to 2)
		var/obj/item/stack/rods/rod = allocate(/obj/item/stack/rods, get_turf(chef), amount, FALSE)
		chef.put_in_hands(rod)
		ADD_TRAIT(rod, TRAIT_NODROP, TRAIT_SOURCE_UNIT_TESTS)
		allocate(/obj/item/reagent_containers/food/snacks/meat/steak/plain, get_turf(chef))
		allocate(/obj/item/reagent_containers/food/snacks/meat/steak/plain, get_turf(chef))
		var/obj/item/cooking_preparation/preparation = crafting.construct_item(chef, recipe)
		TEST_ASSERT(istype(preparation), "Kebab did not produce a preparation from a held rod")
		allocated += preparation
		if(amount == 1)
			TEST_ASSERT(QDELETED(rod), "The entire held stack must be consumed")
		else
			TEST_ASSERT_EQUAL(rod.get_amount(), 1, "A partial held stack must lose exactly one rod")
		var/obj/item/stack/rods/part = locate() in preparation
		TEST_ASSERT_NOTNULL(part, "The preparation must receive a separate rod")
		TEST_ASSERT_NOTEQUAL(part, rod, "The preparation must not reuse the held stack")
		qdel(preparation)
		qdel(rod)

/datum/unit_test/griddle_finished_food/Run()
	var/obj/machinery/griddle/griddle = allocate(/obj/machinery/griddle)
	griddle.set_machine_stat(0)
	griddle.on = TRUE
	var/obj/item/reagent_containers/food/snacks/meat/crab/crab = allocate(/obj/item/reagent_containers/food/snacks/meat/crab)
	crab.forceMove(griddle)
	griddle.process(8)
	TEST_ASSERT(HAS_TRAIT(crab, TRAIT_FOOD_GRILLED), "Finished food must still receive the grill bonus")
	griddle.process(24)
	TEST_ASSERT(!QDELETED(crab), "Keeping a finished dish on the griddle must not destroy it")
	TEST_ASSERT_EQUAL(crab.loc, griddle, "The finished dish must stay on the griddle")
	var/obj/item/reagent_containers/food/snacks/meat/slab/meat = allocate(/obj/item/reagent_containers/food/snacks/meat/slab)
	meat.forceMove(griddle)
	var/cooked_type = meat.cooked_type
	griddle.process(cooking_seconds_needed(COOK_GRIDDLE))
	TEST_ASSERT(QDELETED(meat), "Raw meat must still cook on the griddle")
	var/obj/item/cooked = locate(cooked_type) in griddle
	TEST_ASSERT_NOTNULL(cooked, "The griddle must produce the meat's cooked result")
	allocated += cooked
	griddle.process(24)
	TEST_ASSERT(!QDELETED(cooked), "Newly cooked meat must not burn while kept on the griddle")

/datum/unit_test/kitchen_food_previews/Run()
	var/obj/machinery/griddle/griddle = allocate(/obj/machinery/griddle)
	var/icon/empty_griddle = getFlatIcon(griddle, no_anim = TRUE)
	// Deliberately put the visible pixels against the edge of a larger canvas.
	var/icon/marker = icon('icons/effects/effects.dmi', "nothing")
	marker.Crop(1, 1, 64, 64)
	marker.DrawBox("#ff00ff", 1, 1, 24, 16)
	for(var/count in 1 to 8)
		var/obj/item/reagent_containers/food/snacks/badrecipe/food = allocate(/obj/item/reagent_containers/food/snacks/badrecipe)
		food.icon = marker
		food.icon_state = ""
		food.color = null
		food.forceMove(griddle)
		var/icon/loaded_griddle = getFlatIcon(griddle, no_anim = TRUE)
		var/visible_pixels = 0
		for(var/x in 1 to 32)
			for(var/y in 1 to 32)
				if(loaded_griddle.GetPixel(x, y) == empty_griddle.GetPixel(x, y))
					continue
				visible_pixels++
				TEST_ASSERT(x >= 4 && x <= 29 && y >= 11 && y <= 27, "[count] dishes: food covered the griddle rim or controls at [x],[y]")
		TEST_ASSERT(visible_pixels > 0, "[count] dishes: the griddle has no visible food")

	var/obj/machinery/oven/range/oven = allocate(/obj/machinery/oven/range)
	var/obj/item/storage/bag/tray/oven/tray = allocate(/obj/item/storage/bag/tray/oven, oven)
	oven.set_machine_stat(0)
	oven.set_tray(tray)
	oven.machine_sleep()
	var/obj/item/reagent_containers/food/snacks/badrecipe/baked_food = allocate(/obj/item/reagent_containers/food/snacks/badrecipe)
	baked_food.icon = marker
	baked_food.icon_state = ""
	baked_food.color = null
	baked_food.forceMove(tray)
	TEST_ASSERT(!oven.machine_sleeping, "Adding food to the tray did not wake the closed oven")
	var/icon/loaded_oven = getFlatIcon(oven, no_anim = TRUE)
	var/food_visible = FALSE
	for(var/x in 1 to 32)
		for(var/y in 1 to 32)
			if(loaded_oven.GetPixel(x, y) != "#ff00ff")
				continue
			food_visible = TRUE
			TEST_ASSERT(y < 16, "The oven preview covered the stovetop")
	TEST_ASSERT(food_visible, "Adding food to the tray did not update the oven preview")
	baked_food.forceMove(get_turf(oven))
	var/icon/empty_oven = getFlatIcon(oven, no_anim = TRUE)
	for(var/x in 1 to 32)
		for(var/y in 1 to 32)
			TEST_ASSERT(empty_oven.GetPixel(x, y) != "#ff00ff", "Removing food left a stale oven preview")
	tray.forceMove(get_turf(oven))
	TEST_ASSERT_NULL(oven.used_tray, "Removing the tray left it attached to the oven")
	oven.machine_sleep()
	baked_food.forceMove(tray)
	TEST_ASSERT(oven.machine_sleeping, "A detached tray still updated the oven")

/// Onion smoke retains its old chemistry while the slices keep equal full shares.
/datum/unit_test/onion_slicing_smoke/Run()
	var/mob/living/carbon/human/chef = allocate(/mob/living/carbon/human)
	var/obj/item/kitchen/knife/knife = allocate(/obj/item/kitchen/knife)
	var/turf/kitchen = get_turf(chef)
	for(var/onion_type in list(/obj/item/reagent_containers/food/snacks/grown/onion, /obj/item/reagent_containers/food/snacks/grown/onion/red))
		var/obj/item/reagent_containers/food/snacks/grown/onion/onion = allocate(onion_type)
		onion.reagents.clear_reagents()
		var/red_onion = istype(onion, /obj/item/reagent_containers/food/snacks/grown/onion/red)
		onion.reagents.add_reagent(/datum/reagent/consumable/nutriment, red_onion ? 8 : 12)
		if(red_onion)
			onion.reagents.add_reagent(/datum/reagent/consumable/tearjuice, 4)
		var/slice_type = onion.slice_path
		onion.StartProcessingAtom(chef, knife, list(TOOL_PROCESSING_RESULT = slice_type, TOOL_PROCESSING_AMOUNT = onion.slices_num, TOOL_PROCESSING_TIME = 0))
		var/slice_count = 0
		for(var/obj/item/reagent_containers/food/snacks/onion_slice/slice in kitchen)
			allocated += slice
			slice_count++
			TEST_ASSERT(abs(slice.reagents.total_volume - 6) < 0.01, "Onion portions must receive equal shares")
			TEST_ASSERT(abs(slice.reagents.get_reagent_amount(/datum/reagent/consumable/tearjuice) - (red_onion ? 2 : 0)) < 0.01, "Onion slices lost their tear juice")
			qdel(slice)
		TEST_ASSERT_EQUAL(slice_count, 2, "Onion must produce two portions")
		var/obj/effect/particle_effect/smoke/chem/smoke = locate() in kitchen
		TEST_ASSERT_NOTNULL(smoke, "Slicing the onion did not produce smoke")
		allocated += smoke
		TEST_ASSERT(abs(smoke.reagents.total_volume - 3) < 0.01, "Onion smoke must retain its former reagent volume")
		TEST_ASSERT(abs(smoke.reagents.get_reagent_amount(/datum/reagent/consumable/tearjuice) - (red_onion ? 1 : 0)) < 0.01, "Onion smoke lost its tear juice")
		smoke.process()
		TEST_ASSERT_EQUAL(chef.eye_blurry > 0, red_onion, "Only red onion smoke should irritate the chef's eyes")
		qdel(smoke)

/// Ordinary foods also retain their nutrition when the shared slicing code runs.
/datum/unit_test/food_slicing_reagent_shares/Run()
	var/mob/living/carbon/human/chef = allocate(/mob/living/carbon/human)
	var/obj/item/kitchen/knife/knife = allocate(/obj/item/kitchen/knife)
	var/obj/item/reagent_containers/food/snacks/pizza/margherita/pizza = allocate(/obj/item/reagent_containers/food/snacks/pizza/margherita)
	var/turf/kitchen = get_turf(pizza)
	var/portion_volume = pizza.reagents.total_volume / pizza.slices_num
	var/portion_count = pizza.slices_num
	var/list/option = list(TOOL_PROCESSING_RESULT = pizza.slice_path, TOOL_PROCESSING_AMOUNT = portion_count, TOOL_PROCESSING_TIME = 0)
	pizza.StartProcessingAtom(chef, knife, option)
	var/slice_count = 0
	for(var/obj/item/reagent_containers/food/snacks/pizzaslice/margherita/slice in kitchen)
		allocated += slice
		slice_count++
		TEST_ASSERT(abs(slice.reagents.total_volume - portion_volume) < 0.1, "Ordinary pizza lost reagents during slicing")
	TEST_ASSERT_EQUAL(slice_count, portion_count, "Ordinary pizza produced the wrong number of slices")
	TEST_ASSERT_NULL(option[TOOL_PROCESSING_REAGENTS_PER_RESULT], "Slicing changed the reusable recipe")

/// The cloth bonus belongs to cotton dishes and cloth eaters, including the moffin.
/datum/unit_test/moth_food_cloth_mood/Run()
	var/mob/living/carbon/human/eater = allocate(/mob/living/carbon/human)
	var/datum/component/mood/mood = eater.GetComponent(/datum/component/mood)
	TEST_ASSERT_NOTNULL(mood, "Human has no mood component")
	var/list/cloth_dishes = list(
		/obj/item/reagent_containers/food/snacks/moth/cotton_salad,
		/obj/item/reagent_containers/food/snacks/moth/moth_cotton_soup,
		/obj/item/reagent_containers/food/snacks/muffin/moffin,
	)
	for(var/dish_type in cloth_dishes)
		var/obj/item/reagent_containers/food/snacks/dish = allocate(dish_type)
		dish.checkLiked(0.1, eater)
		TEST_ASSERT_NULL(mood.mood_events["cloth_consumed"], "Ordinary human received the cloth bonus")
		ADD_TRAIT(eater, TRAIT_CLOTH_EATER, TRAIT_SOURCE_UNIT_TESTS)
		dish.checkLiked(0.1, eater)
		TEST_ASSERT_NOTNULL(mood.mood_events["cloth_consumed"], "Cloth eater received no bonus from [dish_type]")
		REMOVE_TRAIT(eater, TRAIT_CLOTH_EATER, TRAIT_SOURCE_UNIT_TESTS)
		SEND_SIGNAL(eater, COMSIG_CLEAR_MOOD_EVENT, "cloth_consumed")
		eater.set_species(/datum/species/insect)
		dish.checkLiked(0.1, eater)
		TEST_ASSERT_NOTNULL(mood.mood_events["cloth_consumed"], "Insect received no bonus from [dish_type]")
		eater.set_species(/datum/species/human)
		SEND_SIGNAL(eater, COMSIG_CLEAR_MOOD_EVENT, "cloth_consumed")
