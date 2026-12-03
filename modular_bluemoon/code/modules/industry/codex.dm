/datum/mind
	var/datum/forge_codex/forge_codex

/proc/get_forge_codex(mob/user)
	if(!user?.mind)
		return null
	if(!user.mind.forge_codex)
		user.mind.forge_codex = new /datum/forge_codex()
	return user.mind.forge_codex

/proc/get_forge_precision_bonus(mob/user)
	var/datum/forge_codex/codex = get_forge_codex(user)
	return codex ? codex.get_precision_bonus() : 0

/datum/forge_codex
	var/list/recipes = list()
	var/list/blueprints = list()
	var/list/affixes_seen = list()
	var/total_crafts = 0
	var/masterworks = 0
	var/forge_points = 0
	var/last_points_earned = 0
	var/best_quality

/datum/forge_codex/proc/get_completed_milestones()
	. = list()
	if(total_crafts >= 5)
		. += "Первые искры"
	if(total_crafts >= 15)
		. += "Подмастерье"
	if(masterworks >= 3)
		. += "Мастер-кузнец"
	if(total_crafts >= 25)
		. += "Рунный резонанс"
	var/list/unique_progress = get_unique_progress()
	if(unique_progress["total"] > 0 && unique_progress["discovered"] >= unique_progress["total"])
		. += "Легенда кузницы"

/datum/forge_codex/proc/record_craft(datum/forge_recipe/recipe, quality, datum/forge_affix/affix)
	if(!recipe)
		return
	var/list/before = get_completed_milestones()
	var/list/info = recipes[recipe.id]
	if(!info)
		info = list("crafts" = 0, "best" = null)
	info["crafts"]++
	if(isnull(info["best"]) || quality > info["best"])
		info["best"] = quality
	recipes[recipe.id] = info
	total_crafts++
	if(quality >= 3)
		masterworks++
	if(isnull(best_quality) || quality > best_quality)
		best_quality = quality
	if(affix)
		affixes_seen[affix.id] = (affixes_seen[affix.id] || 0) + 1
	blueprints[recipe.id] = TRUE
	last_points_earned = max(1, round(recipe.xp / 200) + max(0, quality))
	forge_points += last_points_earned
	return get_completed_milestones() - before

/datum/forge_codex/proc/knows_blueprint(recipe_id)
	return recipe_id && blueprints[recipe_id]

/datum/forge_codex/proc/discover_blueprint(recipe_id)
	if(!recipe_id || blueprints[recipe_id])
		return FALSE
	blueprints[recipe_id] = TRUE
	return TRUE

/datum/forge_codex/proc/spend_points(amount)
	if(amount <= 0 || forge_points < amount)
		return FALSE
	forge_points -= amount
	return TRUE

/datum/forge_codex/proc/get_xp_multiplier()
	var/multiplier = 1
	if(total_crafts >= 5)
		multiplier += 0.1
	if(masterworks >= 3)
		multiplier += 0.1
	if(total_crafts >= 25)
		multiplier += 0.1
	return multiplier

/datum/forge_codex/proc/get_precision_bonus()
	return total_crafts >= 15 ? 1 : 0

/datum/forge_codex/proc/get_affix_bonus()
	return total_crafts >= 25 ? 5 : 0

/datum/forge_codex/proc/get_unlocked_count()
	var/count = 0
	for(var/recipe_id in GLOB.forge_recipes)
		if(recipes[recipe_id] || blueprints[recipe_id])
			count++
	return count

/datum/forge_codex/proc/get_unique_progress()
	var/discovered = 0
	var/total = 0
	for(var/recipe_id in GLOB.forge_recipes)
		var/datum/forge_recipe/recipe = GLOB.forge_recipes[recipe_id]
		if(!recipe.unique)
			continue
		total++
		if(recipes[recipe_id] || blueprints[recipe_id])
			discovered++
	return list("discovered" = discovered, "total" = total)

/datum/forge_codex/proc/get_title()
	var/list/unique_progress = get_unique_progress()
	if(unique_progress["total"] > 0 && unique_progress["discovered"] >= unique_progress["total"])
		return "Легенда кузницы"
	if(masterworks >= 5)
		return "Мастер-кузнец"
	if(total_crafts >= 15)
		return "Подмастерье"
	return "Ученик"

/datum/forge_codex/proc/get_ui_summary()
	var/list/unique_progress = get_unique_progress()
	return list(
		"title" = get_title(),
		"total" = GLOB.forge_recipes.len,
		"unlocked" = get_unlocked_count(),
		"total_crafts" = total_crafts,
		"masterworks" = masterworks,
		"points" = forge_points,
		"best_quality" = isnull(best_quality) ? "—" : forge_quality_name(best_quality),
		"best_color" = isnull(best_quality) ? "#72827a" : forge_quality_color(best_quality),
		"unique_discovered" = unique_progress["discovered"],
		"unique_total" = unique_progress["total"],
		"affixes_seen" = affixes_seen.len,
		"affixes_total" = GLOB.forge_affixes.len,
		"recipes" = list(),
		"affixes" = list(),
		"milestones" = list(),
	)

/datum/forge_codex/proc/get_ui_data()
	var/list/entries = list()
	var/unlocked = 0
	var/unique_discovered = 0
	var/unique_total = 0
	for(var/recipe_id in GLOB.forge_recipes)
		var/datum/forge_recipe/recipe = GLOB.forge_recipes[recipe_id]
		var/list/info = recipes[recipe_id]
		var/best = info ? info["best"] : null
		if(info || blueprints[recipe_id])
			unlocked++
		if(recipe.unique)
			unique_total++
			if(info || blueprints[recipe_id])
				unique_discovered++
		entries += list(list(
			"id" = recipe.id,
			"name" = recipe.name,
			"category" = recipe.category,
			"unique" = recipe.unique,
			"known" = (info || blueprints[recipe_id]) ? TRUE : FALSE,
			"crafts" = info ? info["crafts"] : 0,
			"best" = best,
			"best_name" = isnull(best) ? "—" : forge_quality_name(best),
			"color" = isnull(best) ? "#72827a" : forge_quality_color(best),
		))
	var/list/affix_entries = list()
	for(var/affix_id in GLOB.forge_affixes)
		var/datum/forge_affix/affix = GLOB.forge_affixes[affix_id]
		var/seen = affixes_seen[affix_id] || 0
		affix_entries += list(list(
			"id" = affix.id,
			"name" = affix.name,
			"desc" = affix.desc,
			"color" = affix.color,
			"seen" = seen > 0,
			"count" = seen,
		))
	var/list/milestones = list(
		list(
			"name" = "Первые искры",
			"desc" = "Выковать 5 изделий",
			"progress" = min(total_crafts, 5),
			"target" = 5,
			"done" = total_crafts >= 5,
			"reward" = "+10% опыта",
		),
		list(
			"name" = "Подмастерье",
			"desc" = "Выковать 15 изделий",
			"progress" = min(total_crafts, 15),
			"target" = 15,
			"done" = total_crafts >= 15,
			"reward" = "Точность +1",
		),
		list(
			"name" = "Мастер-кузнец",
			"desc" = "Создать 3 шедевра",
			"progress" = min(masterworks, 3),
			"target" = 3,
			"done" = masterworks >= 3,
			"reward" = "+10% опыта",
		),
		list(
			"name" = "Рунный резонанс",
			"desc" = "Выковать 25 изделий",
			"progress" = min(total_crafts, 25),
			"target" = 25,
			"done" = total_crafts >= 25,
			"reward" = "+5% к шансу руны",
		),
		list(
			"name" = "Легенда кузницы",
			"desc" = "Открыть все уникальные рецепты",
			"progress" = unique_discovered,
			"target" = unique_total,
			"done" = unique_total > 0 && unique_discovered >= unique_total,
			"reward" = "Титул «Легенда кузницы»",
		),
	)
	return list(
		"title" = get_title(),
		"total" = GLOB.forge_recipes.len,
		"unlocked" = unlocked,
		"total_crafts" = total_crafts,
		"masterworks" = masterworks,
		"points" = forge_points,
		"best_quality" = isnull(best_quality) ? "—" : forge_quality_name(best_quality),
		"best_color" = isnull(best_quality) ? "#72827a" : forge_quality_color(best_quality),
		"unique_discovered" = unique_discovered,
		"unique_total" = unique_total,
		"affixes_seen" = affixes_seen.len,
		"affixes_total" = GLOB.forge_affixes.len,
		"recipes" = entries,
		"affixes" = affix_entries,
		"milestones" = milestones,
	)
