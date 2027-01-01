/obj/item/reagent_containers/food/snacks/vegetariansushiroll
	name = "vegetarian sushi roll"
	desc = "Ролл из простых вегетарианских суши с рисом, морковью и картофелем. Разрезается на кусочки!"
	icon = 'modular_splurt/icons/obj/food/sushi.dmi'
	icon_state = "vegetariansushiroll"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 12,
		/datum/reagent/consumable/nutriment/vitamin = 4,
	)
	tastes = list("boiled rice" = 4, "carrots" = 2, "potato" = 2)
	foodtype = VEGETABLES
	w_class = WEIGHT_CLASS_SMALL

/obj/item/reagent_containers/food/snacks/spicyfiletsushiroll
	name = "spicy filet sushi roll"
	desc = "Ролл вкусных, пикантных суши с рыбой и овощами. Разрезается на кусочки!"
	icon = 'modular_splurt/icons/obj/food/sushi.dmi'
	icon_state = "spicyfiletroll"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 12,
		/datum/reagent/consumable/capsaicin = 4,
		/datum/reagent/consumable/nutriment/vitamin = 4,
	)
	tastes = list("boiled rice" = 4, "fish" = 2, "spicyness" = 2)
	foodtype = VEGETABLES | MEAT | SEAFOOD | RAW
	w_class = WEIGHT_CLASS_SMALL

/obj/item/reagent_containers/food/snacks/meat_poke
	name = "meat poke"
	desc = "Простое поке: рис снизу, овощи и мясо сверху. Перед едой следует перемешать."
	icon = 'modular_splurt/icons/obj/food/soupsalad.dmi'
	icon_state = "pokemeat"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 11,
		/datum/reagent/consumable/nutriment/vitamin = 5,
	)
	foodtype = MEAT | VEGETABLES
	tastes = list("rice and meat" = 4, "lettuce" = 2, "soy sauce" = 2)
	trash = /obj/item/reagent_containers/glass/bowl
	w_class = WEIGHT_CLASS_SMALL

/obj/item/reagent_containers/food/snacks/fish_poke
	name = "fish poke"
	desc = "Простое поке: рис снизу, овощи и рыба сверху. Перед едой следует перемешать."
	icon = 'modular_splurt/icons/obj/food/soupsalad.dmi'
	icon_state = "pokefish"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 5,
		/datum/reagent/consumable/nutriment/vitamin = 4,
	)
	foodtype = MEAT | VEGETABLES | SEAFOOD | RAW
	tastes = list("rice and fish" = 4, "lettuce" = 2, "soy sauce" = 2)
	trash = /obj/item/reagent_containers/glass/bowl
	w_class = WEIGHT_CLASS_SMALL

/obj/item/reagent_containers/food/snacks/sushi_feline
	name = "neko roll"
	desc = "Милый суши-ролл в форме кошачьей мордочки. Такой очаровательный, что даже жалко есть."
	icon = 'modular_splurt/icons/obj/food/sushi.dmi'
	icon_state = "nekoroll"
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/sugar = 1
	)
	tastes = list("rice" = 1, "fish" = 1, "cuteness" = 1)
	foodtype = MEAT | VEGETABLES | SEAFOOD | RAW
	w_class = WEIGHT_CLASS_SMALL

/obj/item/reagent_containers/food/snacks/sushi_feline/nekobara
	name = "nekobara roll"
	desc = "Горсть риса с неумело изображённой кошачьей мордочкой. Ещё и пахнет рыбой."
	icon_state = "bignekoroll"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 5,
		/datum/reagent/consumable/nutriment/vitamin = 5,
		/datum/reagent/consumable/sugar = 2
	)
	tastes = list("rice" = 1, "fish" = 1, "wastefulness" = 1)
