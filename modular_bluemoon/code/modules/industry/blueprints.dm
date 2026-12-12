GLOBAL_LIST_INIT(forge_blueprint_recipes, list(
	"star_breaker",
	"living_sword",
	"komar_knife",
	"molot_maul",
))

/obj/item/forge_blueprint
	name = "forge blueprint"
	desc = "Пожелтевшая схема редкого изделия. Используйте в руке, чтобы изучить рецепт."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "paper_words"
	color = "#d9c27a"
	w_class = WEIGHT_CLASS_SMALL
	var/recipe_id

/obj/item/forge_blueprint/Initialize(mapload)
	. = ..()
	if(!recipe_id)
		recipe_id = pick(GLOB.forge_blueprint_recipes)
	var/datum/forge_recipe/recipe = get_forge_recipe(recipe_id)
	if(recipe)
		name = "blueprint: [recipe.get_item_name()]"
		desc = "Схема изделия «[recipe.name]». Используйте в руке, чтобы добавить рецепт в кодекс мастера."
	else
		name = "ruined blueprint"
		desc = "Чертёж выцвел, и прочитать его невозможно."

/obj/item/forge_blueprint/attack_self(mob/user, modifiers)
	. = ..()
	if(.)
		return
	if(!recipe_id)
		to_chat(user, span_warning("Чертёж испорчен."))
		return TRUE
	var/datum/forge_recipe/recipe = get_forge_recipe(recipe_id)
	if(!recipe)
		to_chat(user, span_warning("Чертёж испорчен."))
		return TRUE
	var/datum/forge_codex/codex = get_forge_codex(user)
	if(!codex)
		to_chat(user, span_warning("У вас нет кузнечного кодекса."))
		return TRUE
	if(codex.knows_blueprint(recipe_id))
		to_chat(user, span_warning("Этот рецепт уже известен вашему кодексу."))
		return TRUE
	codex.discover_blueprint(recipe_id)
	to_chat(user, span_notice("Вы изучаете [recipe.name]. Рецепт добавлен в кодекс мастера."))
	playsound(src, 'sound/items/handling/paper_pickup.ogg', 30, TRUE, 2, SOUND_FALLOFF_EXPONENT, rand(0.9, 1.1))
	qdel(src)
	return TRUE
