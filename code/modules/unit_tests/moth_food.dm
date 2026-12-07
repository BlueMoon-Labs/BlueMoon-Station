/// Exercise the port through snack crafting, microwave conversion and real slicing.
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
			var/result = SEND_SIGNAL(dish, COMSIG_ITEM_MICROWAVE_ACT)
			TEST_ASSERT(result & COMPONENT_MICROWAVE_SUCCESS, "[dish.type] cannot be microwaved")
			var/obj/item/reagent_containers/food/snacks/cooked = locate(cooked_type) in kitchen
			TEST_ASSERT_NOTNULL(cooked, "Microwave did not produce [cooked_type]")
			allocated += cooked
			dish = cooked
			TEST_ASSERT(!(dish.foodtype & RAW), "[dish.type] is still raw after microwaving")
			TEST_ASSERT(dish.reagents.total_volume > 0, "[dish.type] lost its reagents when microwaved")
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
