/obj/item/cooking_preparation
	name = "uncooked dish"
	desc = "Ингредиенты собраны. Осталось приготовить блюдо."
	icon = 'icons/obj/food/food.dmi'
	icon_state = "badrecipe"
	w_class = WEIGHT_CLASS_SMALL
	resistance_flags = FLAMMABLE
	var/datum/crafting_recipe/food/recipe
	var/chef_source
	var/seconds_heated = 0

/obj/item/cooking_preparation/Initialize(mapload, datum/crafting_recipe/food/prepared_recipe, mob/cook)
	. = ..()
	if(!prepared_recipe)
		return
	recipe = prepared_recipe
	if(cook?.mind)
		chef_source = REF(cook.mind)
	var/obj/item/dish = recipe.result
	name = "заготовка: [recipe.name]"
	if(initial(dish.icon) && initial(dish.icon_state))
		icon = initial(dish.icon)
		icon_state = initial(dish.icon_state)
	w_class = initial(dish.w_class)
	color = "#e5c1a5"

/obj/item/cooking_preparation/Destroy()
	for(var/atom/movable/ingredient in contents.Copy())
		qdel(ingredient)
	recipe = null
	return ..()

/obj/item/cooking_preparation/examine(mob/user)
	. = ..()
	if(recipe)
		. += span_notice(cooking_method_instructions(recipe.cooking_method, direct = TRUE))

/obj/item/cooking_preparation/can_cook_on(method)
	return recipe?.cooking_method == method

/obj/item/cooking_preparation/apply_cooking_heat(method, delta_time, atom/location)
	if(!can_cook_on(method))
		return null
	seconds_heated += delta_time
	if(seconds_heated < cooking_seconds_needed(method))
		return null
	var/obj/item/dish = recipe.finish_cooking(location, contents.Copy(), chef_source)
	qdel(src)
	return dish

/obj/item/proc/can_cook_on(method)
	return FALSE

/// Returns the replacement item when heating changes the item, null otherwise.
/obj/item/proc/apply_cooking_heat(method, delta_time, atom/location)
	return null

/// Fit the visible food (including its overlays and tint) into a rectangle on a 32px appliance.
/proc/cooking_food_appearance(obj/item/food, left, bottom, width, height)
	var/icon/food_icon = getFlatIcon(food, no_anim = TRUE)
	var/icon_width = food_icon.Width()
	var/icon_height = food_icon.Height()
	var/min_x = icon_width + 1
	var/min_y = icon_height + 1
	var/max_x = 0
	var/max_y = 0
	for(var/x in 1 to icon_width)
		for(var/y in 1 to icon_height)
			if(!food_icon.GetPixel(x, y))
				continue
			min_x = min(min_x, x)
			min_y = min(min_y, y)
			max_x = max(max_x, x)
			max_y = max(max_y, y)
	if(!max_x)
		return null
	food_icon.Crop(min_x, min_y, max_x, max_y)
	var/scale = min(1, width / food_icon.Width(), height / food_icon.Height())
	var/preview_width = max(1, round(food_icon.Width() * scale))
	var/preview_height = max(1, round(food_icon.Height() * scale))
	food_icon.Scale(preview_width, preview_height)
	var/icon/preview = icon('icons/effects/effects.dmi', "nothing")
	preview.Blend(food_icon, ICON_OVERLAY, left + round((width - preview_width) / 2), bottom + round((height - preview_height) / 2))
	return mutable_appearance(preview)

/proc/cooking_seconds_needed(method)
	switch(method)
		if(COOK_GRIDDLE)
			return 8
		if(COOK_FRYER)
			return 10
	return 12

/// Select a heat source for ingredients that already have a named cooked result.
/proc/raw_food_heat_method(raw_type, cooked_type)
	if(!ispath(cooked_type, /obj/item/reagent_containers/food/snacks) || ispath(cooked_type, /obj/item/reagent_containers/food/snacks/donkpocket))
		return NONE
	switch(cooked_type)
		if(/obj/item/reagent_containers/food/snacks/boiledegg, /obj/item/reagent_containers/food/snacks/boiledspiderleg, /obj/item/reagent_containers/food/snacks/khinkali, /obj/item/reagent_containers/food/snacks/salad/boiledrice, /obj/item/reagent_containers/food/snacks/boiledspaghetti, /obj/item/reagent_containers/food/snacks/meat/crab)
			return COOK_STOVE
		if(/obj/item/reagent_containers/food/snacks/onionrings)
			return COOK_FRYER
		if(/obj/item/reagent_containers/food/snacks/dried_fish, /obj/item/reagent_containers/food/snacks/cheese_curds)
			return NONE
		if(/obj/item/reagent_containers/food/snacks/meatball, /obj/item/reagent_containers/food/snacks/toastedsandwich)
			return COOK_GRIDDLE
	if(ispath(raw_type, /obj/item/food/fishmeat) || ispath(cooked_type, /obj/item/food/grilled_moonfish) || ispath(cooked_type, /obj/item/food/grilled_octopus))
		if(ispath(cooked_type, /obj/item/food/cooked_fish/jellyfish))
			return COOK_STOVE
		return COOK_GRIDDLE
	if(ispath(raw_type, /obj/item/reagent_containers/food/snacks/grown))
		return NONE // Keep crop-specific interactions, such as popping corn in a microwave.
	if(ispath(cooked_type, /obj/item/reagent_containers/food/snacks/meat))
		return COOK_GRIDDLE
	return COOK_OVEN

/obj/item/reagent_containers/food/snacks/can_cook_on(method)
	var/raw_method = raw_food_heat_method(type, cooked_type)
	if(raw_method)
		return raw_method == method
	return method == COOK_GRIDDLE || method == COOK_OVEN

/obj/item/reagent_containers/food/snacks/apply_cooking_heat(method, delta_time, atom/location)
	if(!can_cook_on(method) || istype(src, /obj/item/reagent_containers/food/snacks/badrecipe))
		return null
	seconds_heated += delta_time
	if(raw_food_heat_method(type, cooked_type) == method)
		if(seconds_heated < cooking_seconds_needed(method))
			return null
		var/obj/item/reagent_containers/food/snacks/cooked = new cooked_type(location)
		cooked.reagents.clear_reagents()
		var/required_volume = reagents.total_volume
		for(var/reagent_type in cooked.bonus_reagents)
			required_volume += cooked.bonus_reagents[reagent_type]
		cooked.reagents.maximum_volume = max(cooked.reagents.maximum_volume, required_volume)
		reagents.trans_to(cooked, reagents.total_volume)
		for(var/chef_source in status_traits?[TRAIT_FOOD_CHEF_MADE])
			ADD_TRAIT(cooked, TRAIT_FOOD_CHEF_MADE, chef_source)
		cooked.econ_complexity = econ_complexity
		SEND_SIGNAL(cooked, COMSIG_ITEM_MICROWAVE_COOKED, src, 1)
		BLACKBOX_LOG_FOOD_MADE(cooked.type)
		qdel(src)
		return cooked
	// Like the old grill, the griddle can keep finished dishes warm without destroying them.
	if(method == COOK_OVEN && seconds_heated >= 24)
		var/obj/item/burned = new /obj/item/reagent_containers/food/snacks/badrecipe(location)
		qdel(src)
		return burned
	if(method == COOK_GRIDDLE && seconds_heated >= cooking_seconds_needed(method) && !HAS_TRAIT(src, TRAIT_FOOD_GRILLED))
		ADD_TRAIT(src, TRAIT_FOOD_GRILLED, INNATE_TRAIT)
		foodtype |= FRIED
		reagents.add_reagent(/datum/reagent/consumable/char, 1)
	return null

/// Small cosmetic steam puffs shared by the griddle and stovetop.
/obj/effect/temp_visual/cooking_steam
	icon_state = "smoke"
	color = "#ffffff"
	alpha = 100
	duration = 2 SECONDS

/obj/effect/temp_visual/cooking_steam/Initialize(mapload, offset_x = 0, offset_y = 0)
	. = ..()
	pixel_x = offset_x
	pixel_y = offset_y
	transform = matrix() * 0.35
	animate(src, pixel_y = offset_y + 10, alpha = 0, time = duration)
