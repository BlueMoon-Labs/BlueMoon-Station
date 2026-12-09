// Mothic cuisine adapted from NovaSector's code/modules/food_and_drinks/food/moth.dm.
// BlueMoon uses snack reagents, cooked_type and slice_path instead of the newer food components.
// The three moffin states are taken from NovaSector's icons/obj/food/food.dmi.
/obj/item/reagent_containers/food/snacks/moth
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	w_class = WEIGHT_CLASS_SMALL
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 1)
	/// Cotton dishes give cloth eaters the same mood bonus as edible clothing.
	var/contains_cloth = FALSE

/obj/item/reagent_containers/food/snacks/moth/checkLiked(fraction, mob/M)
	..()
	if(contains_cloth && isliving(M) && (isinsect(M) || HAS_TRAIT(M, TRAIT_CLOTH_EATER)))
		SEND_SIGNAL(M, COMSIG_ADD_MOOD_EVENT, "cloth_consumed", /datum/mood_event/cloth_eaten, src)

// Ingredients and snacks.
/obj/item/reagent_containers/food/snacks/moth/herby_cheese
	name = "herby cheese"
	desc = "Мягкий сыр со свежей зеленью — один из основных продуктов кухни мотыльков."
	icon_state = "herby_cheese"
	trash = /obj/item/reagent_containers/glass/bowl
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 6)
	tastes = list("сыра" = 1, "трав" = 1)
	foodtype = DAIRY | VEGETABLES

/obj/item/reagent_containers/food/snacks/moth/grilled_cheese
	name = "grilled cheese"
	desc = "Сыр, действительно приготовленный на гриле, со следами от решётки."
	icon_state = "grilled_cheese"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 8)
	tastes = list("сыра" = 1, "поджаристой корочки" = 1)
	foodtype = DAIRY

/obj/item/reagent_containers/food/snacks/moth/mothic_salad
	name = "mothic salad"
	desc = "Капуста, красный лук и помидоры — основа бесчисленных салатов флота."
	icon_state = "mothic_salad"
	list_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list("салата" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/moth/toasted_seeds
	name = "toasted seeds"
	desc = "Хрустящая смесь семян — популярный лёгкий перекус среди мотыльков."
	icon_state = "toasted_seeds"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("семечек" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/moth/engine_fodder
	name = "engine fodder"
	desc = "Семечки, орехи, шоколад, попкорн и чипсы, чтобы у инженера флота всегда хватало сил."
	icon_state = "engine_fodder"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 6, /datum/reagent/consumable/sugar = 4)
	tastes = list("семечек" = 1, "орехов" = 1, "шоколада" = 1, "попкорна" = 1, "соли" = 1)
	foodtype = JUNKFOOD | GRAIN | FRIED | NUTS | VEGETABLES

/obj/item/reagent_containers/food/snacks/moth/mothic_pizza_dough
	name = "mothic pizza dough"
	desc = "Плотное тесто из пшеничной муки и кукурузы, готовое к добавлению начинки."
	icon_state = "mothic_pizza_dough"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	tastes = list("сырой муки" = 1, "кукурузы" = 1)
	foodtype = GRAIN | RAW

// Main courses. Raw dishes are cooked in the microwave, as with other BlueMoon food.
/obj/item/reagent_containers/food/snacks/moth/squeaking_stir_fry
	name = "skeklitmischtpoppl"
	desc = "Скрипучая обжарка: сырные зёрна, тофу, рис и овощи."
	icon_state = "squeaking_stir_fry"
	trash = /obj/item/reagent_containers/glass/bowl
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 8, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list("сыра" = 1, "тофу" = 1, "овощей" = 1)
	foodtype = DAIRY | VEGETABLES | GRAIN

/obj/item/reagent_containers/food/snacks/moth/sweet_chili_cabbage_wrap
	name = "sweet chili cabbage wrap"
	desc = "Приготовленный на гриле сыр и салат в капустном листе под сладким соусом чили."
	icon_state = "sweet_chili_cabbage_wrap"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 8, /datum/reagent/consumable/nutriment/vitamin = 8, /datum/reagent/consumable/capsaicin = 1)
	tastes = list("сыра" = 1, "салата" = 1, "сладкого чили" = 1)
	foodtype = DAIRY | VEGETABLES

/obj/item/reagent_containers/food/snacks/moth/loaded_curds
	name = "ozlsettitæloskekllön ede pommes"
	desc = "Жареные сырные зёрна и картофель фри под вегетарианским чили и щедрым слоем сыра."
	icon_state = "loaded_curds"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/protein = 10, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("сыра" = 2, "чили" = 1, "картофеля фри" = 1)
	foodtype = VEGETABLES | DAIRY | FRIED

/obj/item/reagent_containers/food/snacks/moth/baked_cheese
	name = "baked cheese wheel"
	desc = "Запечённая головка сыра — тягучая и восхитительно вкусная."
	icon_state = "baked_cheese"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 10, /datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("сыра" = 1)
	foodtype = DAIRY

/obj/item/reagent_containers/food/snacks/moth/baked_cheese_platter
	name = "stanntkraktælo"
	desc = "Запечённый сыр с хрустящим хлебом, который можно в него макать. Лучше всего разделить с друзьями."
	icon_state = "baked_cheese_platter"
	volume = 80
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 12, /datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list("сыра" = 1, "хлеба" = 1)
	foodtype = DAIRY | GRAIN

/obj/item/reagent_containers/food/snacks/moth/raw_green_lasagne
	name = "raw green lasagne al forno"
	desc = "Лазанья с сыром и зеленью, готовая к приготовлению в микроволновке."
	icon_state = "raw_green_lasagne"
	w_class = WEIGHT_CLASS_NORMAL
	volume = 80
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 6, /datum/reagent/consumable/nutriment/vitamin = 10)
	tastes = list("сыра" = 1, "трав" = 1, "макарон" = 1)
	foodtype = VEGETABLES | GRAIN | DAIRY | RAW
	cooked_type = /obj/item/reagent_containers/food/snacks/moth/green_lasagne

/obj/item/reagent_containers/food/snacks/moth/green_lasagne
	name = "green lasagne al forno"
	desc = "Зелёная лазанья с ароматными травами. Хватит на шесть порций."
	icon_state = "green_lasagne"
	w_class = WEIGHT_CLASS_NORMAL
	volume = 100
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 24, /datum/reagent/consumable/nutriment/vitamin = 18)
	tastes = list("сыра" = 1, "трав" = 1, "макарон" = 1)
	foodtype = VEGETABLES | GRAIN | DAIRY
	slice_path = /obj/item/reagent_containers/food/snacks/moth/green_lasagne_slice
	slices_num = 6

/obj/item/reagent_containers/food/snacks/moth/green_lasagne_slice
	name = "green lasagne al forno slice"
	desc = "Одна порция лазаньи с сыром и зеленью."
	icon_state = "green_lasagne_slice"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 4, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("сыра" = 1, "трав" = 1, "макарон" = 1)
	foodtype = VEGETABLES | GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/moth/raw_baked_rice
	name = "big rice pan"
	desc = "Картофель с рисом и овощным бульоном, уложенный слоями и готовый к приготовлению в микроволновке."
	icon_state = "raw_baked_rice"
	w_class = WEIGHT_CLASS_NORMAL
	volume = 100
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 10)
	tastes = list("риса" = 1, "картофеля" = 1, "овощей" = 1)
	foodtype = VEGETABLES | GRAIN | RAW
	cooked_type = /obj/item/reagent_containers/food/snacks/moth/big_baked_rice

/obj/item/reagent_containers/food/snacks/moth/big_baked_rice
	name = "big baked rice"
	desc = "Любимое блюдо флота с хрустящей картофельной корочкой. Разрежьте на шесть порций, чтобы поделиться."
	icon_state = "big_baked_rice"
	w_class = WEIGHT_CLASS_NORMAL
	volume = 100
	list_reagents = list(/datum/reagent/consumable/nutriment = 18, /datum/reagent/consumable/nutriment/vitamin = 42)
	tastes = list("риса" = 1, "картофеля" = 1, "овощей" = 1)
	foodtype = VEGETABLES | GRAIN
	slice_path = /obj/item/reagent_containers/food/snacks/moth/lil_baked_rice
	slices_num = 6

/obj/item/reagent_containers/food/snacks/moth/lil_baked_rice
	name = "lil baked rice"
	desc = "Одна порция риса с хрустящим запечённым картофелем."
	icon_state = "lil_baked_rice"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 7)
	tastes = list("риса" = 1, "картофеля" = 1, "овощей" = 1)
	foodtype = VEGETABLES | GRAIN

/obj/item/reagent_containers/food/snacks/moth/oven_baked_corn
	name = "oven-baked corn"
	desc = "Запечённая кукуруза с подрумяненными и слегка обугленными зёрнами."
	icon_state = "oven_baked_corn"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list("кукурузы" = 1, "поджаристой корочки" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/moth/buttered_baked_corn
	name = "buttered baked corn"
	desc = "Запечённая кукуруза со щедрой порцией сливочного масла."
	icon_state = "buttered_baked_corn"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 4, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list("кукурузы" = 1, "сливочного масла" = 1)
	foodtype = VEGETABLES | DAIRY

/obj/item/reagent_containers/food/snacks/moth/fiesta_corn_skillet
	name = "fiesta corn skillet"
	desc = "Сладко, остро, сочно и кукурузно до последнего зёрнышка."
	icon_state = "fiesta_corn_skillet"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 5, /datum/reagent/consumable/nutriment/vitamin = 10)
	tastes = list("кукурузы" = 1, "чили" = 1, "сыра" = 1)
	foodtype = VEGETABLES | JUNKFOOD | DAIRY | GRAIN | FRIED

/obj/item/reagent_containers/food/snacks/moth/raw_ratatouille
	name = "raw ratatouille"
	desc = "Нарезанные овощи с перечным соусом, готовые к приготовлению в микроволновке."
	icon_state = "raw_ratatouille"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 8)
	tastes = list("овощей" = 1, "перца" = 1)
	foodtype = VEGETABLES | RAW
	cooked_type = /obj/item/reagent_containers/food/snacks/moth/ratatouille

/obj/item/reagent_containers/food/snacks/moth/ratatouille
	name = "ratatouille"
	desc = "Идеальное блюдо, чтобы впечатлить злопамятного ресторанного критика. Крыса под поварским колпаком принесёт дополнительные очки."
	icon_state = "ratatouille"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 10)
	tastes = list("овощей" = 1, "запечённого перца" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/moth/mozzarella_sticks
	name = "mozzarella sticks"
	desc = "Небольшие сырные палочки, обжаренные в панировке. По рецепту флота."
	icon_state = "mozzarella_sticks"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/protein = 6)
	tastes = list("сливочного сыра" = 1, "панировки" = 1, "масла" = 1)
	foodtype = GRAIN | DAIRY | FRIED

/obj/item/reagent_containers/food/snacks/moth/raw_stuffed_peppers
	name = "raw voltölpaprik"
	desc = "Перцы, фаршированные сыром с зеленью и луком. Перед подачей приготовьте в микроволновке."
	icon_state = "raw_stuffed_pepper"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/protein = 6)
	tastes = list("сыра" = 1, "трав" = 1, "лука" = 1, "перца" = 1)
	foodtype = DAIRY | VEGETABLES | RAW
	cooked_type = /obj/item/reagent_containers/food/snacks/moth/stuffed_peppers

/obj/item/reagent_containers/food/snacks/moth/stuffed_peppers
	name = "voltölpaprik"
	desc = "Нежные перцы с восхитительной начинкой из расплавленного сыра."
	icon_state = "stuffed_pepper"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/protein = 8)
	tastes = list("сыра" = 1, "трав" = 1, "лука" = 1, "перца" = 1)
	foodtype = DAIRY | VEGETABLES

/obj/item/reagent_containers/food/snacks/moth/fueljacks_lunch
	name = "\improper Fueljack's lunch"
	desc = "Жареные овощи с сыром — обед с собой для мотыльков, обслуживающих топливосборщики флота."
	icon_state = "fueljacks_lunch"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/protein = 8)
	tastes = list("капусты" = 1, "картофеля" = 1, "лука" = 1, "чили" = 1, "сыра" = 1)
	foodtype = DAIRY | VEGETABLES

/obj/item/reagent_containers/food/snacks/moth/mac_balls
	name = "macheronirölen"
	desc = "Жареные шарики из макарон с сыром в кукурузной панировке, под томатным соусом."
	icon_state = "mac_balls"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/protein = 10)
	tastes = list("макарон" = 1, "кукурузного хлеба" = 1, "сыра" = 1)
	foodtype = DAIRY | VEGETABLES | FRIED | GRAIN

/obj/item/reagent_containers/food/snacks/moth/sustenance_bar
	name = "surplus fleet PSB"
	desc = "Упакованный питательный батончик из соевого белка и трав. Плотный, долго хранится и предельно практичен."
	icon_state = "sustenance_bar"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20)
	tastes = list("трав" = 1)
	foodtype = VEGETABLES | GRAIN

// Salads.
/obj/item/reagent_containers/food/snacks/moth/caprese_salad
	name = "caprese salad"
	desc = "Свежие помидоры, сыр и зелень под пикантной заправкой."
	icon_state = "caprese_salad"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 6, /datum/reagent/consumable/nutriment/vitamin = 8)
	tastes = list("сыра" = 1, "помидоров" = 1, "бальзамического уксуса" = 1)
	foodtype = DAIRY | VEGETABLES

/obj/item/reagent_containers/food/snacks/moth/fleet_salad
	name = "lörtonknusksolt"
	desc = "Салат флота с приготовленным на гриле сыром и хрустящими гренками."
	icon_state = "fleet_salad"
	trash = /obj/item/reagent_containers/glass/bowl
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 10, /datum/reagent/consumable/nutriment/vitamin = 12)
	tastes = list("сыра" = 1, "салата" = 1, "хлеба" = 1)
	foodtype = DAIRY | VEGETABLES | GRAIN

/obj/item/reagent_containers/food/snacks/moth/cotton_salad
	name = "flöfrölenknusksolt"
	desc = "Салат с необработанным хлопком и простой заправкой. Одно из любимых блюд мотыльков."
	icon_state = "cotton_salad"
	trash = /obj/item/reagent_containers/glass/bowl
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 14)
	tastes = list("хлопка" = 1, "салата" = 1)
	foodtype = VEGETABLES
	contains_cloth = TRUE

/obj/item/reagent_containers/food/snacks/moth/moth_kachumbari
	name = "\improper Kæniatknusksolt"
	desc = "Кенийский салат, прижившийся во флоте, с запечённой кукурузой и лаймовой заправкой."
	icon_state = "moth_kachumbari"
	trash = /obj/item/reagent_containers/glass/bowl
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 18)
	tastes = list("лука" = 1, "помидоров" = 1, "кукурузы" = 1, "чили" = 1, "трав" = 1)
	foodtype = VEGETABLES

// Soups and porridges use ordinary bowl recipes instead of NovaSector's soup reagents.
/obj/item/reagent_containers/food/snacks/moth/moth_cotton_soup
	name = "flöfrölenmæsch"
	desc = "Суп с хлопковыми шариками: необработанный хлопок в ароматном овощном бульоне."
	icon_state = "moth_cotton_soup"
	trash = /obj/item/reagent_containers/glass/bowl
	bitesize = 5
	volume = 80
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list("хлопка" = 1, "бульона" = 1)
	foodtype = VEGETABLES
	contains_cloth = TRUE

/obj/item/reagent_containers/food/snacks/moth/moth_cheese_soup
	name = "ælosterrmæsch"
	desc = "Сытный суп из сыра и батата."
	icon_state = "moth_cheese_soup"
	trash = /obj/item/reagent_containers/glass/bowl
	bitesize = 5
	volume = 80
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 8, /datum/reagent/consumable/nutriment = 6)
	tastes = list("сыра" = 1, "сливок" = 1, "батата" = 1)
	foodtype = DAIRY | GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/moth/moth_seed_soup
	name = "misklmæsch"
	desc = "Горьковатый бульон из семян, вкус которого уравновешен уксусом."
	icon_state = "moth_seed_soup"
	trash = /obj/item/reagent_containers/glass/bowl
	bitesize = 5
	volume = 80
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 8)
	tastes = list("горечи" = 1, "кислинки" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/moth/moth_bean_stew
	name = "prickeldröndolhaskl"
	desc = "Острая тушёная фасоль с капустой, кукурузой и множеством других овощей."
	icon_state = "moth_bean_stew"
	trash = /obj/item/reagent_containers/glass/bowl
	bitesize = 5
	volume = 100
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 10, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list("фасоли" = 1, "капусты" = 1, "острого соуса" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/moth/moth_oat_stew
	name = "häfmisklhaskl"
	desc = "Сытная похлёбка из овса, батата и корнеплодов."
	icon_state = "moth_oat_stew"
	trash = /obj/item/reagent_containers/glass/bowl
	bitesize = 5
	volume = 80
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list("овса" = 1, "батата" = 1, "моркови" = 1)
	foodtype = VEGETABLES | GRAIN

/obj/item/reagent_containers/food/snacks/moth/moth_fire_soup
	name = "tömpröttkrakklmæsch"
	desc = "Суп «Изжога»: нежно-розовый йогуртовый суп с обжигающей остротой чили."
	icon_state = "moth_fire_soup"
	trash = /obj/item/reagent_containers/glass/bowl
	bitesize = 5
	volume = 80
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 8, /datum/reagent/consumable/yoghurt = 10, /datum/reagent/consumable/capsaicin = 5)
	tastes = list("йогурта" = 1, "чили" = 2)
	foodtype = VEGETABLES | DAIRY

/obj/item/reagent_containers/food/snacks/moth/rice_porridge
	name = "rice porridge"
	desc = "Простая, но сытная рисовая каша, известная мотылькам как хёлльфлёфмискльслёск."
	icon_state = "rice_porridge"
	trash = /obj/item/reagent_containers/glass/bowl
	bitesize = 5
	list_reagents = list(/datum/reagent/consumable/nutriment = 8)
	tastes = list("риса" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/moth/hua_mulan_congee
	name = "Hua Mulan congee"
	desc = "Жизнерадостная миска рисовой каши, украшенной беконом и яичницей."
	icon_state = "hua_mulan_congee"
	trash = /obj/item/reagent_containers/glass/bowl
	volume = 80
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/protein = 10)
	tastes = list("риса" = 1, "бекона" = 1, "яиц" = 1)
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/moth/toechtauese_rice_porridge
	name = "töchtaüse rice porridge"
	desc = "Рисовая каша со сладким острым сиропом, популярная на кораблях флота мотыльков."
	icon_state = "toechtauese_rice_porridge"
	trash = /obj/item/reagent_containers/glass/bowl
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/sugar = 4, /datum/reagent/consumable/capsaicin = 1)
	tastes = list("риса" = 1, "сахара" = 1, "пряностей" = 1)
	foodtype = GRAIN | VEGETABLES | SUGAR

/obj/item/reagent_containers/food/snacks/moth/cornmeal_porridge
	name = "cornmeal porridge"
	desc = "Миска поленты: можно есть так или дополнить другими вкусами."
	icon_state = "cornmeal_porridge"
	trash = /obj/item/reagent_containers/glass/bowl
	list_reagents = list(/datum/reagent/consumable/nutriment = 8)
	tastes = list("кукурузной крупы" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/moth/cheesy_porridge
	name = "cheesy porridge"
	desc = "Густая нежная кукурузная каша с двумя видами сыра."
	icon_state = "cheesy_porridge"
	trash = /obj/item/reagent_containers/glass/bowl
	volume = 80
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/protein = 8)
	tastes = list("кукурузной крупы" = 1, "сыра" = 3)
	foodtype = DAIRY | GRAIN

/obj/item/reagent_containers/food/snacks/moth/fried_eggplant_polenta
	name = "fried eggplant and polenta"
	desc = "Сырная полента с жареным баклажаном и томатным соусом. Вкуснотища!"
	icon_state = "fried_eggplant_polenta"
	trash = /obj/item/reagent_containers/glass/bowl
	volume = 100
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/protein = 12, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list("кукурузной крупы" = 1, "сыра" = 1, "баклажана" = 1, "томатного соуса" = 1)
	foodtype = VEGETABLES | GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/moth/red_porridge
	name = "eltsløsk ül a priktæolk"
	desc = "Сладкая каша из красной свёклы с ванилью и йогуртом, которую обычно подают на десерт."
	icon_state = "red_porridge"
	trash = /obj/item/reagent_containers/glass/bowl
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/sugar = 8, /datum/reagent/consumable/yoghurt = 5)
	tastes = list("сладкой свёклы" = 1, "ванили" = 1, "йогурта" = 1)
	foodtype = VEGETABLES | SUGAR | DAIRY

// Pizza retains the standard pizza parent so boxes and slicing work normally.
/obj/item/reagent_containers/food/snacks/soup/moth_chili_sin_carne
	name = "chili sin carne"
	desc = "Сытный вегетарианский чили с фасолью, помидорами и луком."
	icon_state = "hotchili"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/protein = 6, /datum/reagent/consumable/capsaicin = 2)
	tastes = list("фасоли" = 1, "помидоров" = 1, "чили" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/moth/raw_mothic_margherita
	name = "raw mothic margherita pizza"
	desc = "Тесто по рецепту мотыльков с помидорами, сыром и зеленью. Для запекания поместите в микроволновку."
	icon_state = "raw_margherita_pizza"
	volume = 100
	list_reagents = list(/datum/reagent/consumable/nutriment = 15, /datum/reagent/consumable/nutriment/protein = 5)
	tastes = list("теста" = 1, "помидоров" = 1, "сыра" = 1)
	foodtype = GRAIN | VEGETABLES | DAIRY | RAW
	cooked_type = /obj/item/reagent_containers/food/snacks/pizza/mothic_margherita

/obj/item/reagent_containers/food/snacks/pizza/mothic_margherita
	name = "mothic margherita pizza"
	desc = "Классика флота: плотная хрустящая основа, помидоры, сыр и зелень."
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	icon_state = "margherita_pizza"
	volume = 100
	tastes = list("корочки" = 1, "помидоров" = 1, "сыра" = 1)
	slice_path = /obj/item/reagent_containers/food/snacks/pizzaslice/mothic_margherita

/obj/item/reagent_containers/food/snacks/pizzaslice/mothic_margherita
	name = "mothic margherita slice"
	desc = "Кусочек самой незатейливой пиццы мотыльков."
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	icon_state = "margherita_slice"
	tastes = list("корочки" = 1, "помидоров" = 1, "сыра" = 1)

/obj/item/reagent_containers/food/snacks/moth/raw_mothic_firecracker
	name = "raw mothic firecracker pizza"
	desc = "Кукуруза, сыр, соус барбекю и жгучие перцы. Для запекания поместите в микроволновку."
	icon_state = "raw_firecracker_pizza"
	volume = 100
	list_reagents = list(/datum/reagent/consumable/nutriment = 15, /datum/reagent/consumable/nutriment/protein = 5, /datum/reagent/consumable/capsaicin = 10)
	tastes = list("теста" = 1, "чили" = 1, "кукурузы" = 1, "соуса барбекю" = 1)
	foodtype = GRAIN | VEGETABLES | DAIRY | RAW
	cooked_type = /obj/item/reagent_containers/food/snacks/pizza/mothic_firecracker

/obj/item/reagent_containers/food/snacks/pizza/mothic_firecracker
	name = "mothic firecracker pizza"
	desc = "Когда эту пиццу называют обжигающей, это вовсе не шутка."
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	icon_state = "firecracker_pizza"
	volume = 100
	list_reagents = list(/datum/reagent/consumable/nutriment = 25, /datum/reagent/consumable/nutriment/protein = 8, /datum/reagent/consumable/capsaicin = 10)
	tastes = list("корочки" = 1, "чили" = 1, "кукурузы" = 1, "соуса барбекю" = 1)
	slice_path = /obj/item/reagent_containers/food/snacks/pizzaslice/mothic_firecracker

/obj/item/reagent_containers/food/snacks/pizzaslice/mothic_firecracker
	name = "mothic firecracker slice"
	desc = "Острый кусочек чего-то очень вкусного."
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	icon_state = "firecracker_slice"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/capsaicin = 2)
	tastes = list("корочки" = 1, "чили" = 1, "кукурузы" = 1, "соуса барбекю" = 1)

/obj/item/reagent_containers/food/snacks/moth/raw_mothic_five_cheese
	name = "raw mothic five-cheese pizza"
	desc = "Неприлично много сыра на тесте по рецепту мотыльков. Для запекания поместите в микроволновку."
	icon_state = "raw_five_cheese_pizza"
	volume = 100
	list_reagents = list(/datum/reagent/consumable/nutriment = 15, /datum/reagent/consumable/nutriment/protein = 5)
	tastes = list("теста" = 1, "сыра" = 3)
	foodtype = GRAIN | VEGETABLES | DAIRY | RAW
	cooked_type = /obj/item/reagent_containers/food/snacks/pizza/mothic_five_cheese

/obj/item/reagent_containers/food/snacks/pizza/mothic_five_cheese
	name = "mothic five-cheese pizza"
	desc = "Любимое блюдо мышей, крыс, мотыльков и английских изобретателей."
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	icon_state = "five_cheese_pizza"
	volume = 100
	list_reagents = list(/datum/reagent/consumable/nutriment = 25, /datum/reagent/consumable/nutriment/protein = 15, /datum/reagent/consumable/tomatojuice = 6)
	tastes = list("корочки" = 1, "сыра" = 3)
	slice_path = /obj/item/reagent_containers/food/snacks/pizzaslice/mothic_five_cheese

/obj/item/reagent_containers/food/snacks/pizzaslice/mothic_five_cheese
	name = "mothic five-cheese slice"
	desc = "Самый сырный кусочек во всей галактике."
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	icon_state = "five_cheese_slice"
	tastes = list("корочки" = 1, "сыра" = 3)

/obj/item/reagent_containers/food/snacks/moth/raw_mothic_white_pie
	name = "raw mothic white-pie pizza"
	desc = "Сыр, чеснок и белый соус с травами на тесте по рецепту мотыльков. Для запекания поместите в микроволновку."
	icon_state = "raw_white_pie_pizza"
	volume = 100
	list_reagents = list(/datum/reagent/consumable/nutriment = 15, /datum/reagent/consumable/nutriment/protein = 5)
	tastes = list("теста" = 1, "сыра" = 1, "трав" = 1, "чеснока" = 1)
	foodtype = GRAIN | VEGETABLES | DAIRY | RAW
	cooked_type = /obj/item/reagent_containers/food/snacks/pizza/mothic_white_pie

/obj/item/reagent_containers/food/snacks/pizza/mothic_white_pie
	name = "mothic white-pie pizza"
	desc = "Белый соус, чеснок, травы и много сыра."
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	icon_state = "white_pie_pizza"
	volume = 100
	list_reagents = list(/datum/reagent/consumable/nutriment = 25, /datum/reagent/consumable/nutriment/protein = 8, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("корочки" = 1, "сыра" = 1, "трав" = 1, "чеснока" = 1)
	slice_path = /obj/item/reagent_containers/food/snacks/pizzaslice/mothic_white_pie

/obj/item/reagent_containers/food/snacks/pizzaslice/mothic_white_pie
	name = "mothic white-pie slice"
	desc = "Кусочек пиццы мотыльков с нежным сливочным соусом и чесноком."
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	icon_state = "white_pie_slice"
	tastes = list("корочки" = 1, "сыра" = 1, "трав" = 1, "чеснока" = 1)

/obj/item/reagent_containers/food/snacks/moth/raw_mothic_pesto
	name = "raw mothic pesto pizza"
	desc = "Зелёная пицца с травами, сыром и помидорами. Для запекания поместите в микроволновку."
	icon_state = "raw_pesto_pizza"
	volume = 100
	list_reagents = list(/datum/reagent/consumable/nutriment = 15, /datum/reagent/consumable/nutriment/protein = 5)
	tastes = list("теста" = 1, "трав" = 1, "сыра" = 1)
	foodtype = GRAIN | VEGETABLES | DAIRY | RAW
	cooked_type = /obj/item/reagent_containers/food/snacks/pizza/mothic_pesto

/obj/item/reagent_containers/food/snacks/pizza/mothic_pesto
	name = "mothic pesto pizza"
	desc = "Зелёная, словно трава в саду. Хотя на кораблях флота садов не так уж много."
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	icon_state = "pesto_pizza"
	volume = 100
	tastes = list("корочки" = 1, "трав" = 1, "сыра" = 1)
	slice_path = /obj/item/reagent_containers/food/snacks/pizzaslice/mothic_pesto

/obj/item/reagent_containers/food/snacks/pizzaslice/mothic_pesto
	name = "mothic pesto slice"
	desc = "Кусочек пиццы мотыльков с чудесным ароматом трав."
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	icon_state = "pesto_slice"
	tastes = list("корочки" = 1, "трав" = 1, "сыра" = 1)

/obj/item/reagent_containers/food/snacks/moth/raw_mothic_garlic
	name = "raw mothic garlic pizzabread"
	desc = "Чеснок, сливочное масло и сыр на тесте по рецепту мотыльков. Для запекания поместите в микроволновку."
	icon_state = "raw_garlic_pizza"
	volume = 100
	list_reagents = list(/datum/reagent/consumable/nutriment = 15, /datum/reagent/consumable/nutriment/protein = 5)
	tastes = list("теста" = 1, "чеснока" = 1, "сливочного масла" = 1)
	foodtype = GRAIN | VEGETABLES | DAIRY | RAW
	cooked_type = /obj/item/reagent_containers/food/snacks/pizza/mothic_garlic

/obj/item/reagent_containers/food/snacks/pizza/mothic_garlic
	name = "mothic garlic pizzabread"
	desc = "Хрустящее признание в любви к чесноку, щедро сдобренное сливочным маслом."
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	icon_state = "garlic_pizza"
	volume = 100
	list_reagents = list(/datum/reagent/consumable/nutriment = 25, /datum/reagent/consumable/nutriment/protein = 8)
	tastes = list("корочки" = 1, "чеснока" = 1, "сливочного масла" = 1)
	slice_path = /obj/item/reagent_containers/food/snacks/pizzaslice/mothic_garlic

/obj/item/reagent_containers/food/snacks/pizzaslice/mothic_garlic
	name = "mothic garlic pizzabread slice"
	desc = "Маслянистый, чесночный и хрустящий."
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	icon_state = "garlic_slice"
	tastes = list("корочки" = 1, "чеснока" = 1, "сливочного масла" = 1)

// Bread and desserts.
/obj/item/reagent_containers/food/snacks/moth/raw_cornbread
	name = "raw cornbread"
	desc = "Кукурузно-пшеничное тесто, готовое к приготовлению в микроволновке."
	icon_state = "mothic_pizza_dough"
	list_reagents = list(/datum/reagent/consumable/nutriment = 12)
	tastes = list("сырой муки" = 1, "кукурузы" = 1)
	foodtype = GRAIN | RAW
	cooked_type = /obj/item/reagent_containers/food/snacks/store/bread/corn

/obj/item/reagent_containers/food/snacks/store/bread/corn
	name = "cornbread"
	desc = "Буханка хрустящего кукурузного хлеба по-деревенски. Разрежьте на шесть порций, чтобы поделиться."
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	icon_state = "cornbread"
	list_reagents = list(/datum/reagent/consumable/nutriment = 18)
	bonus_reagents = null
	tastes = list("кукурузного хлеба" = 1)
	foodtype = GRAIN
	slice_path = /obj/item/reagent_containers/food/snacks/breadslice/corn
	slices_num = 6

/obj/item/reagent_containers/food/snacks/breadslice/corn
	name = "cornbread slice"
	desc = "Кусок хрустящего кукурузного хлеба по-ковбойски."
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	icon_state = "cornbread_slice"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3)
	bonus_reagents = null
	tastes = list("кукурузного хлеба" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/moth/moth_cheese_cakes
	name = "ælorölen"
	desc = "Жареные творожные шарики, подаваемые с шоколадом и мёдом."
	icon_state = "moth_cheese_cakes"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 8, /datum/reagent/consumable/sugar = 12)
	tastes = list("чизкейка" = 1, "шоколада" = 1, "мёда" = 1)
	foodtype = SUGAR | FRIED | DAIRY | GRAIN

/obj/item/reagent_containers/food/snacks/store/cake/mothmallow
	name = "mothmallow tray"
	desc = "Воздушный веганский маршмеллоу со вкусом ванили и рома. Мотыльки называют эти сладости облачными квадратиками."
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	icon_state = "mothmallow_tray"
	volume = 100
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/sugar = 20)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/sugar = 4)
	tastes = list("ванили" = 1, "облаков" = 1, "рома" = 1)
	foodtype = VEGETABLES | SUGAR
	slice_path = /obj/item/reagent_containers/food/snacks/cakeslice/mothmallow
	slices_num = 6

/obj/item/reagent_containers/food/snacks/cakeslice/mothmallow
	name = "mothmallow"
	desc = "Маленькое воздушное облачко радости, цветом подозрительно напоминающее мотылька."
	icon = 'modular_bluemoon/icons/obj/food/moth.dmi'
	icon_state = "mothmallow_slice"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/sugar = 4)
	bonus_reagents = null
	tastes = list("ванили" = 1, "облаков" = 1, "рома" = 1)
	foodtype = VEGETABLES | SUGAR

/obj/item/reagent_containers/food/snacks/muffin/moffin
	name = "moffin"
	desc = "Маленький пышный кекс, украшенный кусочками одежды."
	icon = 'modular_bluemoon/icons/obj/food/moffin.dmi'
	icon_state = "moffin_1"
	tastes = list("кекса" = 3, "пыли" = 1, "ворса" = 1)
	foodtype = DAIRY | GRAIN | SUGAR | BREAKFAST

/obj/item/reagent_containers/food/snacks/muffin/moffin/Initialize(mapload)
	. = ..()
	icon_state = "moffin_[rand(1, 3)]"

/obj/item/reagent_containers/food/snacks/muffin/moffin/checkLiked(fraction, mob/M)
	..()
	if(isliving(M) && (isinsect(M) || HAS_TRAIT(M, TRAIT_CLOTH_EATER)))
		SEND_SIGNAL(M, COMSIG_ADD_MOOD_EVENT, "cloth_consumed", /datum/mood_event/cloth_eaten, src)
