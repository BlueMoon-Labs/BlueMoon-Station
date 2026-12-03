
/*
 * Recipe datum
 */
/datum/stack_recipe
	/// The title of the recipe
	var/title = "ERROR"
	/// What atom the recipe makes, typepath
	var/atom/result_type
	/// Amount of stack required to make
	var/req_amount = 1
	/// Amount of resulting atoms made
	var/res_amount = 1
	/// Max amount of resulting atoms made
	var/max_res_amount = 1
	/// How long it takes to make
	var/time = 0
	/// If only one of the resulting atom is allowed per turf
	var/one_per_turf = FALSE
	/// If the atom requires a floor below
	var/on_floor = FALSE
	/// Bitflag of additional placement checks required to place. (STACK_CHECK_CARDINALS|STACK_CHECK_ADJACENT)
	var/placement_checks = NONE
	/// If TRUE, the created atom will gain custom mat datums
	var/applies_mats = FALSE
	/// What trait, if any, boosts the construction speed of this item
	var/trait_booster
	/// How much the trait above, if supplied, boosts the construct speed of this item
	var/trait_modifier = 1
	/// If the atom checks that there are objects with density in the same turf when being built. TRUE by default
	var/check_density = TRUE

/datum/stack_recipe/New(
	title,
	result_type,
	req_amount = 1,
	res_amount = 1,
	max_res_amount = 1,
	time = 0,
	one_per_turf = FALSE,
	on_floor = FALSE,
	window_checks = FALSE,
	placement_checks = NONE,
	applies_mats = FALSE,
	trait_booster,
	trait_modifier = 1,
	check_density = TRUE,
)

	src.title = title
	src.result_type = result_type
	src.req_amount = req_amount
	src.res_amount = res_amount
	src.max_res_amount = max_res_amount
	src.time = time
	src.one_per_turf = one_per_turf
	src.on_floor = on_floor
	src.placement_checks = placement_checks
	src.applies_mats = applies_mats
	src.trait_booster = trait_booster
	src.trait_modifier = trait_modifier
	src.check_density = check_density

/// Uses the result's base sprite without instantiating a craftable atom.
/datum/stack_recipe/proc/get_preview_asset()
	var/static/list/previews_by_type = list()
	var/atom/result = result_type
	if(!result)
		return
	var/cached_asset = previews_by_type[result]
	if(!isnull(cached_asset) && (!cached_asset || SSassets.cache[cached_asset]))
		return cached_asset

	var/icon_file = initial(result.icon)
	var/icon_state = initial(result.icon_state) || ""
	if(!icon_exists(icon_file, icon_state))
		previews_by_type[result] = FALSE
		return

	var/icon/preview = icon(icon_file, icon_state, SOUTH, 1, FALSE)
	var/asset_name = register_icon_asset(preview)
	previews_by_type[result] = asset_name
	return asset_name

/*
 * Recipe list datum
 */
/datum/stack_recipe_list
	var/title = "ERROR"
	var/list/recipes

/datum/stack_recipe_list/New(title, recipes)
	src.title = title
	src.recipes = recipes
