// Cooking workflow adapted from /tg/station's kitchen rework, also used by NovaSector and Bubberstation.
/datum/crafting_recipe/food/proc/default_cooking_method()
	if(category != CAT_FOOD || !ispath(result, /obj/item/reagent_containers/food/snacks))
		return NONE
	var/obj/item/reagent_containers/food/snacks/dish = result
	if(initial(dish.cooked_type) || (initial(dish.foodtype) & RAW))
		return NONE // These recipes already make a raw item.
	switch(subcategory)
		if(CAT_BREAD, CAT_CAKE, CAT_PASTRY, CAT_PIE, CAT_PIZZA)
			return COOK_OVEN
		if(CAT_MEAT, CAT_EGG, CAT_SPAGHETTI)
			return COOK_GRIDDLE
		if(CAT_SOUP)
			return COOK_STOVE
		if(CAT_DONUT)
			if(/obj/item/reagent_containers/food/snacks/pastrybase in reqs)
				return COOK_FRYER
	// Category defaults miss dishes in modular and mixed categories. A ready dish
	// made from an ingredient requiring heat must also pass through an appliance.
	for(var/ingredient_type in reqs)
		if(!ispath(ingredient_type, /obj/item/reagent_containers/food/snacks))
			continue
		var/obj/item/reagent_containers/food/snacks/ingredient = ingredient_type
		var/heat_method = raw_food_heat_method(ingredient_type, initial(ingredient.cooked_type))
		if(heat_method)
			return heat_method
	return NONE

/// Check and reserve specific ingredients before moving anything out of the player's reach.
/datum/crafting_recipe/food/proc/plan_cooking(atom/cook, list/available_items, list/datum/reagents/liquid_sources, in_pot = FALSE, batches = 1, allow_extra = FALSE)
	var/list/items = list()
	var/list/liquids = list()
	var/list/instances = list()
	var/exact_matches = 0
	var/reagent_volume = 0
	for(var/requirement in cooking_requirements)
		if(in_pot && requirement == /obj/item/reagent_containers/glass/bowl)
			continue // Supplied when the soup is ladled out.
		var/needed = reqs[requirement] * batches
		if(ispath(requirement, /datum/reagent))
			for(var/datum/reagents/holder as anything in liquid_sources)
				for(var/datum/reagent/chemical as anything in holder.reagent_list)
					if(!istype(chemical, requirement) || (chemical.type in blacklist))
						continue
					var/taken = min(needed, chemical.volume - liquids[chemical])
					if(taken > 0)
						liquids[chemical] += taken
						reagent_volume += taken
						needed -= taken
						if(chemical.type == requirement)
							exact_matches++
					if(needed <= 0)
						break
				if(needed <= 0)
					break
		else
			instances[requirement] = list()
			for(var/obj/item/ingredient in available_items)
				if(QDELING(ingredient) || !istype(ingredient, requirement) || (ingredient.type in blacklist))
					continue
				if(isliving(ingredient.loc) && !isstack(ingredient))
					var/mob/living/holder = ingredient.loc
					if(!holder.canUnEquip(ingredient))
						continue
				var/available = 1
				if(isstack(ingredient))
					var/obj/item/stack/ingredient_stack = ingredient
					available = ingredient_stack.get_amount()
				var/taken = min(needed, available - items[ingredient])
				if(taken <= 0)
					continue
				items[ingredient] += taken
				instances[requirement] += ingredient
				if(ingredient.type == requirement)
					exact_matches++
				needed -= taken
				if(needed <= 0)
					break
		if(needed > 0)
			return null

	if(in_pot && !allow_extra && length(items) != length(available_items))
		return null // Extra solids must not be ignored (e.g. wish soup instead of stew).
	if(in_pot && !allow_extra)
		for(var/obj/item/stack/stack in available_items)
			if(items[stack] != stack.get_amount())
				return null
	if(in_pot && !allow_extra && !allow_extra_cooking_reagents)
		var/datum/reagents/pot_liquids = liquid_sources[1]
		if(length(liquids) != length(pot_liquids.reagent_list))
			return null // Wish soup must not consume an incomplete liquid recipe.
	for(var/catalyst in chem_catalysts)
		var/available = 0
		for(var/datum/reagents/holder as anything in liquid_sources)
			var/datum/reagent/chemical = holder.get_reagent(catalyst)
			if(chemical)
				available += chemical.volume - liquids[chemical]
		if(available < chem_catalysts[catalyst])
			return null
	if(!check_requirements(cook, instances))
		return null
	return list("items" = items, "liquids" = liquids, "exact_matches" = exact_matches, "reagent_volume" = reagent_volume)

/// Consume the reservation synchronously. Solid parts go through the usual snack CheckParts path.
/datum/crafting_recipe/food/proc/take_cooking_ingredients(list/plan, atom/location)
	var/list/datum/reagent/liquids = plan["liquids"]
	for(var/datum/reagent/chemical as anything in liquids)
		chemical.holder.remove_reagent(chemical.type, liquids[chemical], TRUE)

	. = list()
	var/list/items = plan["items"]
	for(var/obj/item/ingredient as anything in items)
		if(isstack(ingredient))
			var/obj/item/stack/ingredient_stack = ingredient
			var/amount = items[ingredient_stack]
			var/stack_type = ingredient_stack.type
			ingredient_stack.use(amount)
			. += new stack_type(location, amount, FALSE)
			continue
		. += ingredient

/datum/crafting_recipe/food/proc/finish_cooking(atom/location, list/ingredients, chef_source)
	var/obj/item/reagent_containers/food/snacks/dish = new result(location)
	dish.CheckParts(ingredients, src)
	if(!dish.reagents.total_volume && length(dish.list_reagents))
		dish.reagents.add_reagent_list(dish.list_reagents) // Liquid-only dishes may have no solid parts or bonuses.
	if(chef_source)
		ADD_TRAIT(dish, TRAIT_FOOD_CHEF_MADE, chef_source)
		dish.econ_complexity = length(reqs)
	SSblackbox.record_feedback("tally", "object_crafted", 1, dish.type)
	return dish

/proc/cooking_method_instructions(method, direct = FALSE)
	switch(method)
		if(COOK_OVEN)
			return direct ? "Запеките в духовке." : "Соберите заготовку и запеките её на противне в духовке."
		if(COOK_GRIDDLE)
			return direct ? "Обжарьте на жарочной поверхности." : "Соберите заготовку и обжарьте её на жарочной поверхности."
		if(COOK_FRYER)
			return direct ? "Обжарьте во фритюрнице." : "Соберите заготовку и обжарьте её во фритюрнице."
		if(COOK_STOVE)
			return direct ? "Сварите в кастрюле на плите." : "Положите ингредиенты в кастрюлю и влейте реагенты. Можно загрузить до шести наборов рецепта и сварить их за один цикл. Разлейте готовые порции в пустые миски."
	return null
