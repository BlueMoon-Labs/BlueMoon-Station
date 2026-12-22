// Bluemoon ADD: Food adapted from ss220-space/Paradise (470d7ffd2a6eb5a13cf1d4ffaac9f3a1ea50b894).
// Sprites: Paradise Station RU and Bubberstation (meat pie), via Scrubby. CC BY-SA 3.0 (https://creativecommons.org/licenses/by-sa/3.0/).

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/vox // Bluemoon ADD
	name = "vox meat"
	desc = "Кусок сырого мяса воксов. Имеет слабый химический запах."
	icon = 'modular_bluemoon/icons/obj/food/vox_food.dmi'
	icon_state = "meat_vox"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/misc/vox_food_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/misc/vox_food_righthand.dmi'
	cooked_type = null
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 3,
		/datum/reagent/toxin = 1,
	)
	filling_color = "#0C5AC0"
	tastes = list("chicken meat" = 1)
	foodtype = MEAT | RAW | TOXIC

/obj/item/reagent_containers/food/snacks/meat/steak/vox // Bluemoon ADD
	name = "vox meat steak"
	desc = "Приправленный стейк Vox подается с картофелем фри из сладкого картофеля."
	icon = 'modular_bluemoon/icons/obj/food/vox_food.dmi'
	icon_state = "meatstake_vox"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3)
	bonus_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/vitamin = 3,
	)
	tastes = list("vox meat" = 1, "garlic" = 1, "herbs" = 1, "chicken" = 1, "sweet potato" = 2)

/obj/item/reagent_containers/food/snacks/meat/steak/vox/CheckParts(list/parts_list, datum/crafting_recipe/food/recipe) // Bluemoon ADD
	. = ..()
	// Cooking removes the toxin naturally present in a slab, not extra contaminants.
	reagents.remove_reagent(/datum/reagent/toxin, 1)

/obj/item/reagent_containers/food/snacks/pie/meatpie/vox // Bluemoon ADD
	name = "vox meat pie"
	desc = "Золотой пирог с мясом и печенью воксов."
	icon = 'modular_bluemoon/icons/obj/food/vox_food.dmi'
	item_state = "pie"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 6,
		/datum/reagent/consumable/nutriment/protein = 3,
		/datum/reagent/toxin = 1,
	)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("pie" = 2, "chicken meat" = 1, "vox meat" = 1)
	foodtype = GRAIN | MEAT | TOXIC
	w_class = WEIGHT_CLASS_SMALL

/obj/item/reagent_containers/food/snacks/fried_vox // Bluemoon ADD
	name = "\improper Kentucky Fried Vox"
	desc = "Ведро вокси, ура!"
	icon = 'modular_bluemoon/icons/obj/food/vox_food.dmi'
	icon_state = "fried_vox"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/misc/vox_food_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/misc/vox_food_righthand.dmi'
	w_class = WEIGHT_CLASS_SMALL
	trash = /obj/item/trash/fried_vox
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/protein = 5,
	)
	tastes = list("quills" = 1, "the shoal" = 1)
	foodtype = MEAT | FRIED
