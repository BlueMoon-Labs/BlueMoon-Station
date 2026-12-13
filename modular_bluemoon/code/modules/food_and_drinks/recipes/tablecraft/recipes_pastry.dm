/datum/crafting_recipe/food/glazed_curd
	cooking_method = NONE
	time = 15
	name = "Glazed Curd"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/curd = 1,
		/obj/item/reagent_containers/food/snacks/chocolatebar = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/glazed_curd
	subcategory = CAT_PASTRY

/datum/crafting_recipe/food/glazed_curd/strawberry
	name = "Strawberry Glazed Curd"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/curd = 1,
		/obj/item/reagent_containers/food/snacks/chocolatebar = 1,
		/obj/item/reagent_containers/food/snacks/grown/strawberry = 1
	)
	result = /obj/item/reagent_containers/food/snacks/glazed_curd/strawberry
	subcategory = CAT_PASTRY
