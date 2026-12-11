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
