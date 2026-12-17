/obj/item/reagent_containers/glass/soup_pot
	name = "soup pot"
	desc = "Кастрюля для супов и варки ингредиентов на плите."
	icon = 'icons/obj/food/cooking_tools.dmi'
	icon_state = "pot"
	volume = 200
	amount_per_transfer_from_this = 10
	possible_transfer_amounts = list(5, 10, 20, 50, 100, 200)
	// Keep recipe liquids intact: milk and water otherwise react into virus food.
	reagent_flags = OPENCONTAINER | NO_REACT
	w_class = WEIGHT_CLASS_BULKY
	resistance_flags = FIRE_PROOF
	var/max_ingredients = 24
	var/obj/item/reagent_containers/food/snacks/cooked_dish
	/// Each portion consumes a full set of recipe ingredients.
	var/list/obj/item/reagent_containers/food/snacks/cooked_portions = list()
	var/max_portions = 6
	var/seconds_heated = 0
	var/recipe_checked = FALSE
	var/cooking_batch = FALSE
	var/static/list/datum/crafting_recipe/food/pot_recipes

/obj/item/reagent_containers/glass/soup_pot/Destroy()
	. = ..()
	cooked_dish = null
	cooked_portions = null

/obj/item/reagent_containers/glass/soup_pot/examine(mob/user)
	. = ..()
	. += examine_contents()
	. += span_notice("Можно сварить до [max_portions] порций за один цикл: положите несколько полных наборов ингредиентов. ПКМ пустой рукой достаёт последний ингредиент. Пустая миска разливает готовое блюдо.")

/obj/item/reagent_containers/glass/soup_pot/proc/examine_contents()
	if(cooked_dish)
		return span_notice("В кастрюле готовое блюдо: [cooked_dish.name]. Осталось порций: [length(cooked_portions)]. Подайте в пустой миске.")
	if(length(contents) || reagents.total_volume)
		return span_notice("В кастрюле: [length(contents) ? english_list(contents) : "нет твёрдых ингредиентов"]; жидкости [round(reagents.total_volume, 0.1)] ед.")
	return span_notice("Кастрюля пуста.")

/obj/item/reagent_containers/glass/soup_pot/Entered(atom/movable/arrived, atom/old_loc)
	. = ..()
	contents_changed()

/obj/item/reagent_containers/glass/soup_pot/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone == cooked_dish)
		cooked_portions -= gone
		cooked_dish = length(cooked_portions) ? cooked_portions[1] : null
	else
		cooked_portions -= gone
	contents_changed()

/obj/item/reagent_containers/glass/soup_pot/on_reagent_change(changetype)
	. = ..()
	contents_changed()

/obj/item/reagent_containers/glass/soup_pot/proc/contents_changed()
	if(cooking_batch || cooked_dish)
		return
	seconds_heated = 0
	recipe_checked = FALSE

/obj/item/reagent_containers/glass/soup_pot/update_icon_state()
	return // The glass container's fill sprites don't fit the pot.

/obj/item/reagent_containers/glass/soup_pot/update_overlays()
	..()
	return list()

/obj/item/reagent_containers/glass/soup_pot/attackby(obj/item/item, mob/user, params)
	if(cooked_dish && istype(item, /obj/item/reagent_containers/glass/bowl))
		return altattackby(item, user, params)
	if(load_ingredient(item, user))
		return TRUE
	return ..()

/obj/item/reagent_containers/glass/soup_pot/proc/load_ingredient(obj/item/item, mob/user, on_stove = FALSE)
	if(user.a_intent == INTENT_HARM)
		return FALSE
	if(cooked_dish && istype(item, /obj/item/reagent_containers/glass/bowl))
		return altattackby(item, user)
	if(istype(item, /obj/item/reagent_containers) && item.is_drainable())
		var/obj/item/reagent_containers/container = item
		if(!on_stove)
			return FALSE // Normal afterattack handles pouring into the pot itself.
		if(container.reagents?.total_volume && !cooked_dish)
			container.reagents.trans_to(src, container.amount_per_transfer_from_this, log = TRUE)
			playsound(src, 'sound/effects/slosh.ogg', 25, TRUE)
		return TRUE
	if(!can_add_ingredient(item))
		return FALSE
	if(cooked_dish)
		balloon_alert(user, "сначала разлейте блюдо!")
	else if(length(contents) >= max_ingredients)
		balloon_alert(user, "кастрюля полна!")
	else if(user.transferItemToLoc(item, src))
		to_chat(user, span_notice("Вы кладёте [item] в [src]."))
	return TRUE

/obj/item/reagent_containers/glass/soup_pot/proc/can_add_ingredient(obj/item/item)
	if(item == src || item.flags_1 & HOLOGRAM_1 || istype(item, /obj/item/reagent_containers/glass/bowl))
		return FALSE
	if(IS_EDIBLE(item))
		return TRUE
	if(!pot_recipes)
		load_recipes()
	for(var/datum/crafting_recipe/food/recipe as anything in pot_recipes)
		for(var/requirement in recipe.reqs)
			if(istype(item, requirement))
				return TRUE
	return FALSE

/obj/item/reagent_containers/glass/soup_pot/secondary_action_hint(mob/living/user, obj/item/held_item)
	if(!cooked_dish && length(contents))
		return "Достать последний ингредиент"
	return ..()

/obj/item/reagent_containers/glass/soup_pot/alt_attack_hand(mob/user)
	if(cooked_dish || !length(contents))
		return ..()
	var/obj/item/ingredient = contents[length(contents)]
	ingredient.forceMove(drop_location())
	user.put_in_hands(ingredient)
	return TRUE

/obj/item/reagent_containers/glass/soup_pot/secondary_attackby_hint(obj/item/held_item, mob/living/user)
	if(cooked_dish && istype(held_item, /obj/item/reagent_containers/glass/bowl))
		return "Подать блюдо в миске"
	return ..()

/obj/item/reagent_containers/glass/soup_pot/altattackby(obj/item/item, mob/user, params)
	if(!istype(item, /obj/item/reagent_containers/glass/bowl))
		return ..()
	if(!cooked_dish)
		balloon_alert(user, "блюдо не готово!")
		return TRUE
	if(item.reagents?.total_volume)
		balloon_alert(user, "нужна пустая миска!")
		return TRUE
	if(!user.transferItemToLoc(item, src))
		return TRUE
	qdel(item)
	var/obj/item/dish = cooked_dish
	dish.forceMove(drop_location())
	user.put_in_hands(dish)
	return TRUE

/obj/item/reagent_containers/glass/soup_pot/proc/load_recipes()
	pot_recipes = list()
	for(var/datum/crafting_recipe/food/recipe in GLOB.crafting_recipes)
		if(recipe.cooking_method == COOK_STOVE && !length(recipe.tools))
			pot_recipes += recipe

/obj/item/reagent_containers/glass/soup_pot/proc/heat_on_stove(delta_time, mob/cook)
	if(cooked_dish || (!length(contents) && !reagents.total_volume))
		return
	if(reagents.total_volume && reagents.chem_temp < T0C + 100)
		reagents.expose_temperature(T0C + 125, min(delta_time * 0.14, 1))
	seconds_heated += delta_time
	if(!recipe_checked && seconds_heated >= cooking_seconds_needed(COOK_STOVE))
		recipe_checked = TRUE
		if(cook_soup(cook))
			return
	if(reagents.chem_temp < T0C + 100)
		return
	var/water_volume = 0
	for(var/datum/reagent/water/water in reagents.reagent_list)
		water_volume += water.volume
	if(water_volume < COOKING_MIN_BOILING_WATER)
		return
	for(var/obj/item/ingredient in contents.Copy())
		if(ingredient.loc == src && ingredient.apply_cooking_heat(COOK_STOVE, delta_time, src))
			playsound(src, 'sound/machines/ding.ogg', 35, TRUE)

/obj/item/reagent_containers/glass/soup_pot/proc/cook_soup(mob/cook)
	if(!pot_recipes)
		load_recipes()
	var/datum/crafting_recipe/food/best_recipe
	var/list/best_plan
	var/best_batches = 0
	var/list/liquids = list(reagents)
	for(var/datum/crafting_recipe/food/recipe as anything in pot_recipes)
		if(!recipe.always_availible && !(recipe.type in cook?.mind?.learned_recipes))
			continue
		if(best_recipe && length(recipe.reqs) < length(best_recipe.reqs))
			continue
		var/list/plan
		var/batches = max_portions
		while(batches > 0)
			plan = recipe.plan_cooking(cook, contents, liquids, in_pot = TRUE, batches = batches)
			if(plan)
				break
			batches--
		if(!plan)
			continue
		if(best_recipe && length(recipe.reqs) == length(best_recipe.reqs))
			if(plan["exact_matches"] < best_plan["exact_matches"])
				continue
			if(plan["exact_matches"] == best_plan["exact_matches"] && plan["reagent_volume"] <= best_plan["reagent_volume"])
				continue // Prefer the complete, richer recipe (e.g. miso over milo soup).
		best_recipe = recipe
		best_plan = plan
		best_batches = batches
	if(!best_recipe)
		balloon_alert_to_viewers("состав не подходит для супа")
		return FALSE
	cooking_batch = TRUE
	for(var/batch in 1 to best_batches)
		// The scaled reservation proved that every portion fits. Consume one at a
		// time to preserve the original recipe's nutrition and ingredient parts.
		var/list/portion_plan = best_recipe.plan_cooking(cook, contents - cooked_portions, liquids, in_pot = TRUE, allow_extra = TRUE)
		var/list/ingredients = best_recipe.take_cooking_ingredients(portion_plan, src)
		cooked_portions += best_recipe.finish_cooking(src, ingredients, cook?.mind ? REF(cook.mind) : null)
	cooked_dish = cooked_portions[1]
	cooking_batch = FALSE
	playsound(src, 'sound/machines/ding.ogg', 35, TRUE)
	balloon_alert_to_viewers("блюдо готово")
	return TRUE
