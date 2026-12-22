/obj/item/reagent_containers/food/snacks/soup/satsuma_black
	name = "Satsuma Black Soup"
	desc = "Насыщенный, насыщенный суп из морепродуктов и лапши с Марса, в котором используются чернила кальмара, придающие сильный вкус моря."
	icon = 'modular_bluemoon/icons/obj/food/soupsalad.dmi'
	icon_state = "satsuma_black"
	// bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 11) - незнаю что сюда добавлять
	list_reagents = list(
		/datum/reagent/consumable/nutriment/vitamin = 4,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/nutriment/soup/satsuma_black = 30)
	tastes = list("seafood" = 1, "tofu" = 1, "noodles" = 1)
	trash = /obj/item/reagent_containers/glass/bowl
	filling_color = "#161513"
	foodtype = SEAFOOD | GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/soup/shoyu_ramen
	name = "shōyu ramen"
	desc = "Рамен на основе соевого соуса с лапшой, рыбными котлетами, мясом на гриле и вареным яйцом."
	icon = 'modular_bluemoon/icons/obj/food/soupsalad.dmi'
	icon_state = "shoyu_ramen"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/vitamin = 8,
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/consumable/nutriment/soup/shoyu_ramen = 30)
	tastes = list("egg" = 1, "fish" = 1, "noodles" = 1, "meat" = 1, "broth" = 1)
	filling_color = "#7a5816"
	foodtype = MEAT | GRAIN | VEGETABLES | SEAFOOD

/obj/item/reagent_containers/food/snacks/soup/secret_noodle_soup
	name = "secret Noodle Soup"
	desc = "Сделано по секретному семейному рецепту (он есть в нескольких кулинарных книгах). Вы спросите, в чем секретный ингредиент? Ну, скажем так, может быть что угодно..."
	icon = 'modular_bluemoon/icons/obj/food/soupsalad.dmi'
	icon_state = "secret_noodle_soup"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/soup/secret_noodle_soup = 30,
		/datum/reagent/consumable/nutriment/protein = 6)
	tastes = list("noodles" = 1, "chicken" = 1, "aromatic broth" = 1)
	trash = /obj/item/reagent_containers/glass/bowl
	color = "#D9BB79"
	foodtype = MEAT | VEGETABLES | GRAIN

/obj/item/reagent_containers/food/snacks/soup/new_osaka_sunrise
	name = "new Osaka Sunrise Soup"
	desc = "Яркий, ароматный суп мисо с тофу, который обычно является частью традиционного марсианского завтрака, по крайней мере, в столице."
	icon = 'modular_bluemoon/icons/obj/food/soupsalad.dmi'
	icon_state = "new_osaka_sunrise"
	tastes = list("miso" = 1, "tofu" = 1, "onion" = 1, "eggplant" = 1)
	list_reagents = list(
		/datum/reagent/consumable/nutriment/soup/new_osaka_sunrise = 30,
		/datum/reagent/consumable/nutriment/vitamin = 8,
		/datum/reagent/consumable/nutriment/protein = 2)
	trash = /obj/item/reagent_containers/glass/bowl
	color = "#EAB26E"
	foodtype = VEGETABLES | BREAKFAST

/obj/item/reagent_containers/food/snacks/soup/miso
	name = "Miso Soup"
	desc = "Лучший суп на свете! Ням!!!"
	icon = 'modular_bluemoon/icons/obj/food/soupsalad.dmi'
	icon_state = "misosoup"
	tastes = list("miso" = 1)
	list_reagents = list(
		/datum/reagent/consumable/nutriment/soup/miso = 30,
		/datum/reagent/water = 10)
	trash = /obj/item/reagent_containers/glass/bowl
	color = "#EAB26E"
	foodtype = VEGETABLES | BREAKFAST

/obj/item/reagent_containers/food/snacks/soup/gyuramen
	name = "gyuramen miy käzu"
	desc = "Насыщенный рамен из говядины, лука и сыра, гармонично сочетающий в себе несколько культурных веяний в одном вкуснейшем блюде."
	icon = 'modular_bluemoon/icons/obj/food/soupsalad.dmi'
	icon_state = "gyuramen"
	tastes = list("beef broth" = 1, "onion" = 1, "cheese" = 1)
	list_reagents = list(
		/datum/reagent/consumable/nutriment/soup/gyuramen = 20,
		/datum/reagent/consumable/nutriment/vitamin = 2,
		/datum/reagent/consumable/nutriment/protein = 10)
	trash = /obj/item/reagent_containers/glass/bowl
	color = "#442621"
	foodtype = MEAT | GRAIN | DAIRY | VEGETABLES

/obj/item/reagent_containers/food/snacks/soup/dragon_ramen
	name = "\improper Dragon Style ramen"
	desc = "Для любителей рамэна, которые ненавидят свои вкусовые рецепторы и пищеварительный тракт. Традиционно готовится из семи разных перцев чили, хотя после двух или около того смысл как бы теряется."
	icon = 'modular_bluemoon/icons/obj/food/soupsalad.dmi'
	icon_state = "gyuramen"
	tastes = list("meat" = 1, "liquid hot magma" = 1, "noodles" = 1)
	list_reagents = list(
		/datum/reagent/consumable/nutriment/soup/dragon_ramen = 30,
		/datum/reagent/consumable/nutriment/vitamin = 4,
		/datum/reagent/consumable/nutriment/protein = 6,)
	trash = /obj/item/reagent_containers/glass/bowl
	color = "#980F00"
	foodtype = SEAFOOD | GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/soup/foxs_prize_soup
	name = "fox's prize soup"
	desc = "Первоначально основанный на классическом китайском супе из яичных капель, суп-приз лисы повторяет эту концепцию, добавляя абурааге и даси, создавая блюдо, которое действительно понравится любой голодной лисе."
	icon = 'modular_bluemoon/icons/obj/food/soupsalad.dmi'
	icon_state = "foxs_prize_soup"
	tastes = list("egg" = 1, "chicken" = 1, "fried tofu" = 1, "umami broth" = 1)
	list_reagents = list(
		/datum/reagent/consumable/nutriment/soup/foxs_prize_soup = 30,
		/datum/reagent/consumable/nutriment/protein = 6,
		)
	trash = /obj/item/reagent_containers/glass/bowl
	color = "#E9B200"
	foodtype = MEAT | VEGETABLES

/obj/item/reagent_containers/food/snacks/soup/secret_noodle_soup
	name = "secret noodle soup"
	desc = "Сделано по секретному семейному рецепту (он есть в нескольких кулинарных книгах). Вы спросите, в чем секретный ингредиент? Ну, скажем так, может быть что угодно..."
	icon = 'modular_bluemoon/icons/obj/food/soupsalad.dmi'
	icon_state = "foxs_prize_soup"
	tastes = list("noodles" = 1, "chicken" = 1, "aromatic broth" = 1)
	list_reagents = list(
		/datum/reagent/consumable/nutriment/soup/secret_noodle_soup = 30,
		/datum/reagent/consumable/nutriment/protein = 6,
		)
	trash = /obj/item/reagent_containers/glass/bowl
	color = "#D9BB79"
	foodtype = MEAT | VEGETABLES | GRAIN

/obj/item/reagent_containers/food/snacks/soup/dashi
	name = "Dashi soup"
	desc = "Этот исходный бульон, приготовленный из комбу и кацуобуси, составляет основу большого количества японских блюд."
	icon = 'icons/obj/food/soupsalad.dmi'
	icon_state = "wishsoup"
	tastes = list("umami" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment/soup/dashi = 30)
	trash = /obj/item/reagent_containers/glass/bowl
	color = "#D49D26"
	foodtype = MEAT | VEGETABLES

/obj/item/reagent_containers/food/snacks/soup/shrimp
	name = "shrimp soup"
	desc = "Теплый бульон с жареными креветками, помидорами и чесноком."
	icon = 'modular_bluemoon/icons/obj/food/food.dmi'
	icon_state = "shrimpsoup"
	bonus_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("shrimp" = 2, "tomato" = 1, "garlic" = 1)
	foodtype = SEAFOOD | VEGETABLES
