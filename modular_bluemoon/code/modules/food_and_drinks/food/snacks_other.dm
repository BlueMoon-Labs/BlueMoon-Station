/obj/item/reagent_containers/food/snacks/spaghetti/rawnoodles
	name = "fresh noodles"
	desc = "Рисовая лапша, свежеприготовленная. Помните, нет никакого секретного ингредиента."
	icon = 'modular_bluemoon/icons/obj/food/food_ingredients.dmi'
	icon_state = "raw_noodles"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
	)
	tastes = list("rice" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/curd
	name = "curd"
	desc = "Кусок творога."
	icon = 'modular_bluemoon/icons/obj/food/food_ingredients.dmi'
	icon_state = "curd"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	tastes = list("curd" = 1)
	foodtype = DAIRY

// Rice Dough
/obj/item/reagent_containers/food/snacks/rice_dough
	name = "rice dough"
	desc = "Кусок теста, приготовленный из равных частей рисовой и пшеничной муки, для уникального вкуса."
	icon = 'modular_bluemoon/icons/obj/food/food_ingredients.dmi'
	icon_state = "rice_dough"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 6)
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	tastes = list("rice" = 1)
	foodtype = GRAIN
	cooked_type = /obj/item/reagent_containers/food/snacks/store/bread/reispan

/obj/item/reagent_containers/food/snacks/tonkatsuwurst
	name = "tonkatsuwurst"
	desc = "Тонкацувурст, представляющий собой культурное слияние немецкой и японской кухни, сочетает в себе карривурст и соус тонкацу, создавая что-то знакомое, но в то же время новое."
	icon = 'modular_bluemoon/icons/obj/food/food.dmi'
	icon_state = "tonkatsuwurst"
	bonus_reagents = list(
		/datum/reagent/consumable/nutriment/vitamin = 3,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/worcestershire = 2,
	)
	list_reagents = list(
		/datum/reagent/consumable/nutriment/vitamin = 3,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/worcestershire = 2,
	)
	tastes = list("sausage" = 1, "spicy sauce" = 1, "fries" = 1)
	foodtype = MEAT | VEGETABLES
	w_class = WEIGHT_CLASS_SMALL

/obj/item/reagent_containers/food/snacks/shrimpwrap
	name = "shrimp wrap"
	desc = "Мягкая тортилья, в которую завёрнуты жареные креветки, сыр и нашинкованная капуста."
	icon = 'modular_bluemoon/icons/obj/food/food.dmi'
	icon_state = "shrimp_wrap"
	bonus_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 4, /datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	filling_color = "#F0D8A0"
	tastes = list("tortilla" = 2, "shrimp" = 3, "cheese" = 1, "leaves" = 1)
	foodtype = SEAFOOD | DAIRY | GRAIN | VEGETABLES
	w_class = WEIGHT_CLASS_SMALL

// Shrimp pizza
/obj/item/reagent_containers/food/snacks/pizza/shrimp
	name = "shrimp pizza"
	desc = "Жирная пицца с жареными креветками, сыром и помидорами."
	icon = 'modular_bluemoon/icons/obj/food/food.dmi'
	icon_state = "shrimppizza"
	slice_path = /obj/item/reagent_containers/food/snacks/pizzaslice/shrimp
	bonus_reagents = list(/datum/reagent/consumable/nutriment/protein = 5, /datum/reagent/consumable/nutriment/vitamin = 8)
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 30, /datum/reagent/consumable/tomatojuice = 6, /datum/reagent/consumable/nutriment/vitamin = 8)
	tastes = list("crust" = 1, "tomato" = 1, "cheese" = 1, "shrimp" = 2)
	foodtype = GRAIN | VEGETABLES | DAIRY | SEAFOOD

/obj/item/reagent_containers/food/snacks/pizzaslice/shrimp
	name = "shrimp pizza slice"
	desc = "Пикантный кусочек пиццы с креветками."
	icon = 'modular_bluemoon/icons/obj/food/food.dmi'
	icon_state = "shrimppizzaslice"
	filling_color = "#F0D8A0"
	tastes = list("crust" = 1, "tomato" = 1, "cheese" = 1, "shrimp" = 2)
	foodtype = GRAIN | VEGETABLES | DAIRY | SEAFOOD

// Ebi Hosomaki
/obj/item/reagent_containers/food/snacks/shrimp_sushi
	name = "Ebi Hosomaki"
	desc = "Небольшой цилиндр риса и морских водорослей, завернутый вокруг жареных креветок."
	icon = 'modular_bluemoon/icons/obj/food/food.dmi'
	icon_state = "shrimp_sushi"
	bonus_reagents = list(/datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/consumable/nutriment = 1)
	bitesize = 1
	filling_color = "#F2EEEA"
	tastes = list("shrimp" = 2, "rice" = 1, "seaweed" = 1)
	foodtype = SEAFOOD | VEGETABLES | GRAIN

// Shrimp Onigiri
/obj/item/reagent_containers/food/snacks/shrimp_onigiri
	name = "Shrimp Onigiri"
	desc = "Креветки в рисовых шариках с гарниром из морских водорослей."
	icon = 'modular_bluemoon/icons/obj/food/food.dmi'
	icon_state = "shrimp_onigiri"
	bonus_reagents = list(/datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/sodiumchloride = 2)
	tastes = list("shrimp" = 1, "rice" = 3, "salt" = 1)
	foodtype = SEAFOOD | GRAIN

// Shrimp skewer
/obj/item/reagent_containers/food/snacks/kebab/shrimp
	name = "shrimp skewer"
	desc = "Жареные креветки на металлическом шампуре."
	icon = 'modular_bluemoon/icons/obj/food/food.dmi'
	icon_state = "shrimpskewer"
	tastes = list("shrimp" = 3, "metal" = 1)
	bonus_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/nutriment/vitamin = 4)
	foodtype = SEAFOOD
