/datum/crafting_recipe/food/vox_meat_steak // Bluemoon ADD
	name = "Vox meat steak"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/vox = 1,
		/obj/item/reagent_containers/food/snacks/grown/garlic = 1,
		/obj/item/reagent_containers/food/snacks/grown/herbs = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato/sweet = 2,
		/datum/reagent/consumable/sodiumchloride = 5,
		/datum/reagent/consumable/blackpepper = 5,
		/datum/reagent/consumable/cooking_oil = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/meat/steak/vox
	subcategory = CAT_MEAT

/datum/crafting_recipe/food/vox_meat_pie // Bluemoon ADD
	name = "Vox meat pie"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/flatdough = 1,
		/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/vox = 1,
		/obj/item/organ/liver/vox = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/pie/meatpie/vox
	subcategory = CAT_PIE
