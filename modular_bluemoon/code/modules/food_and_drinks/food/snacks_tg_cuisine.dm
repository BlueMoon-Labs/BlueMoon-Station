// Dishes shared by NovaSector and Bubberstation, adapted to BlueMoon's snack and slicing code.
// DMI states from NovaSector 8a1449582eb4c4c5e3e410d64b720d0da74455bc, icons/obj/food (CC BY-SA 3.0).
// MidoriWroth: food expansions, pierogi, sushi and stroganoff artwork (tgstation#77516, #66380, #67239, #67279).
// Krysonism: fried chicken artwork (tgstation#54721). Other states are from the same upstream food atlases.

/obj/item/reagent_containers/food/snacks/salad/greek
	name = "Greek salad"
	desc = "Огурцы, помидоры, красный лук, сыр и оливки с масляной заправкой."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "greek_salad"
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("свежие овощи" = 2, "оливки" = 1, "сыр" = 1)
	foodtype = VEGETABLES | FRUIT | DAIRY

/obj/item/reagent_containers/food/snacks/salad/spring
	name = "spring salad"
	desc = "Хрустящий салат из капусты, моркови и молодого горошка."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "spring_salad"
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("капуста" = 2, "морковь" = 1, "горошек" = 1)

/obj/item/reagent_containers/food/snacks/salad/potato
	name = "potato salad"
	desc = "Картофельный салат с рублеными яйцами, луком и майонезом."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "potato_salad"
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/consumable/mayonnaise = 3)
	tastes = list("картофель" = 2, "яйцо" = 2, "майонез" = 1, "лук" = 1)
	foodtype = VEGETABLES | MEAT

/obj/item/reagent_containers/food/snacks/salad/antipasto
	name = "antipasto salad"
	desc = "Итальянская закуска из мяса, сыра, оливок, помидоров и зелени."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "antipasto_salad"
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("зелень" = 2, "мясо" = 2, "сыр" = 2, "оливки" = 1)
	foodtype = MEAT | VEGETABLES | FRUIT | DAIRY

/obj/item/reagent_containers/food/snacks/pita_bread
	name = "pita bread"
	desc = "Мягкая средиземноморская лепёшка, которую удобно макать в соус."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "pita_bread"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("лепёшка" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/tzatziki_sauce
	name = "tzatziki sauce"
	desc = "Густой соус со свежим огурцом, чесноком и маслом."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "tzatziki_sauce"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 5)
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("чеснок" = 2, "огурец" = 2)
	foodtype = VEGETABLES | SAUCE

/obj/item/reagent_containers/food/snacks/tzatziki_and_pita_bread
	name = "pita with tzatziki"
	desc = "Кусочки мягкой питы с огуречно-чесночным соусом."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "tzatziki_and_pita_bread"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 8)
	tastes = list("лепёшка" = 2, "дзадзики" = 2)
	foodtype = VEGETABLES | GRAIN

/obj/item/reagent_containers/food/snacks/sauteed_eggplant
	name = "sautéed eggplant"
	desc = "Толстые ломтики баклажана, обжаренные с рубленым чесноком."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "sauteed_eggplant"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 4)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("баклажан" = 3, "чеснок" = 1)
	foodtype = VEGETABLES | FRIED

/obj/item/reagent_containers/food/snacks/stuffed_eggplant
	name = "stuffed eggplant"
	desc = "Запечённая половинка баклажана с мясной, овощной и сырной начинкой."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "stuffed_eggplant"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/protein = 4, /datum/reagent/consumable/nutriment/vitamin = 6)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("печёный баклажан" = 3, "сыр" = 2, "мясо" = 2)
	foodtype = VEGETABLES | MEAT | DAIRY

/obj/item/reagent_containers/food/snacks/baba_ghanoush
	name = "baba ghanoush"
	desc = "Паста из баклажана, чеснока и лимонного сока. Подаётся с питой."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "baba_ghanoush"
	trash = /obj/item/reagent_containers/glass/bowl
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 6)
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("баклажан" = 3, "лепёшка" = 2, "лимон" = 1, "чеснок" = 1)
	foodtype = VEGETABLES | GRAIN

/obj/item/reagent_containers/food/snacks/bechamel_sauce
	name = "béchamel sauce"
	desc = "Классический белый соус из молока, муки и сливочного масла."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "bechamel_sauce"
	trash = /obj/item/reagent_containers/glass/bowl
	list_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 3)
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("сливки" = 1)
	foodtype = DAIRY | GRAIN | SAUCE

/obj/item/reagent_containers/food/snacks/moussaka
	name = "moussaka"
	desc = "Слоёная запеканка из баклажанов и мяса под соусом бешамель. Можно разрезать на порции."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "moussaka"
	w_class = WEIGHT_CLASS_NORMAL
	volume = 80
	slice_path = /obj/item/reagent_containers/food/snacks/moussaka/slice
	slices_num = 4
	list_reagents = list(/datum/reagent/consumable/nutriment = 30, /datum/reagent/consumable/nutriment/protein = 20, /datum/reagent/consumable/nutriment/vitamin = 10)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("печёные баклажаны" = 3, "мясо" = 2, "бешамель" = 2)
	foodtype = MEAT | VEGETABLES | GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/moussaka/slice
	name = "slice of moussaka"
	desc = "Порция слоёной баклажанной запеканки с мясом и бешамелем."
	icon_state = "moussaka_slice"
	w_class = WEIGHT_CLASS_SMALL
	volume = 20
	slice_path = null
	slices_num = 0
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/nutriment/protein = 5, /datum/reagent/consumable/nutriment/vitamin = 2)

/obj/item/reagent_containers/food/snacks/salad/gumbo/scaleburn
	name = "scaleburn gumbo"
	desc = "Острый густой суп с мясом унатха, перцем и рисом."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "scaleburn_gumbo"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/protein = 4)
	bonus_reagents = list(/datum/reagent/consumable/capsaicin = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("острый перец" = 2, "мясо унатха" = 2, "рис" = 1)
	foodtype = MEAT | VEGETABLES | GRAIN

/obj/item/reagent_containers/food/snacks/stuffed_eggplant/dionaea_garden
	name = "dionaea garden bake"
	desc = "Запечённый баклажан с растительным мясом дионы, сыром и свежими травами."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "dionaea_garden"
	slice_path = null
	slices_num = 0
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 6)
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("печёный баклажан" = 2, "свежие травы" = 2, "растительная начинка" = 2)
	foodtype = VEGETABLES | DAIRY

/obj/item/reagent_containers/food/snacks/goliathcalamari/moth_crisps
	name = "mothwing crunch"
	desc = "Хрустящие ломтики мяса моли в пряной панировке."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "mothwing_crunch"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/protein = 5)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("хрустящая корочка" = 2, "мясо моли" = 2, "перец" = 1)
	foodtype = MEAT | FRIED

/obj/item/reagent_containers/food/snacks/salad/ethereal_spark_bowl
	name = "ethereal spark bowl"
	desc = "Рисовая миска с мясом этериала и кисло-сладкой заправкой."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "ethereal_spark_bowl"
	list_reagents = list(/datum/reagent/consumable/nutriment = 9, /datum/reagent/consumable/nutriment/protein = 4)
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("рис" = 2, "искристое мясо" = 2, "кисло-сладкий соус" = 1)
	foodtype = MEAT | GRAIN

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/teshari
	name = "teshari meat"
	desc = "Кусок свежего мяса тешари. Пахнет сладковато и немного перьями."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "teshari_meat"
	cooked_type = null
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/protein = 3)
	filling_color = "#b87558"
	tastes = list("сладкое мясо" = 1, "перья" = 1)
	foodtype = MEAT | RAW

/obj/item/reagent_containers/food/snacks/salad/teshari_moon_pilaf
	name = "teshari moon pilaf"
	desc = "Душистый рис с мясом тешари, грибами и луком."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "teshari_moon_pilaf"
	list_reagents = list(/datum/reagent/consumable/nutriment = 11, /datum/reagent/consumable/nutriment/protein = 5)
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("рис" = 2, "мясо тешари" = 2, "грибы" = 1, "лук" = 1)
	foodtype = MEAT | GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/teshari_thanksgiving_turkey
	name = "teshari thanksgiving turkey"
	desc = "Пышно запечённая тешари с картофелем, кукурузой и травами к праздничному столу."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "teshari_thanksgiving_turkey"
	slice_path = null
	slices_num = 0
	list_reagents = list(/datum/reagent/consumable/nutriment = 16, /datum/reagent/consumable/nutriment/protein = 9)
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("запечённое мясо тешари" = 3, "картофель" = 2, "кукуруза" = 1, "травы" = 1)
	foodtype = MEAT | VEGETABLES

/obj/item/reagent_containers/food/snacks/salad/crew_hearth_stew
	name = "crew hearth stew"
	desc = "Сытное рагу из человеческого мяса, картофеля и грибов."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "crew_hearth_stew"
	list_reagents = list(/datum/reagent/consumable/nutriment = 11, /datum/reagent/consumable/nutriment/protein = 5)
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("мясо" = 2, "картофель" = 2, "грибы" = 1)
	foodtype = MEAT | VEGETABLES

/obj/item/reagent_containers/food/snacks/mammal_herb_roast
	name = "mammal herb roast"
	desc = "Запечённое мясо антропоморфа с травами и золотистым картофелем."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "mammal_herb_roast"
	list_reagents = list(/datum/reagent/consumable/nutriment = 12, /datum/reagent/consumable/nutriment/protein = 6)
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("жареное мясо" = 3, "травы" = 2, "картофель" = 1)
	foodtype = MEAT | VEGETABLES

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/shadekin
	name = "shadekin meat"
	desc = "Тёмный кусок мяса шейдокина, холодный даже после разделки."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "shadekin_meat"
	cooked_type = null
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/protein = 3)
	filling_color = "#39284d"
	tastes = list("ночь" = 2, "мясо" = 1)
	foodtype = MEAT | RAW

/obj/item/reagent_containers/food/snacks/salad/shadekin_night_roast
	name = "shadekin night roast"
	desc = "Тёмное жаркое с грибами и пряными травами — любимое блюдо шейдокинов."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "shadekin_night_roast"
	list_reagents = list(/datum/reagent/consumable/nutriment = 12, /datum/reagent/consumable/nutriment/protein = 5)
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("ночное мясо" = 2, "грибы" = 2, "пряные травы" = 1)
	foodtype = MEAT | VEGETABLES

/obj/item/reagent_containers/food/snacks/kebab/shadekin
	name = "shadekin shadow skewer"
	desc = "Шашлычок из мяса шейдокина с грибами и острым перцем."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "shadekin_shadow_skewer"
	list_reagents = list(/datum/reagent/consumable/nutriment = 9, /datum/reagent/consumable/nutriment/protein = 4)
	bonus_reagents = list(/datum/reagent/consumable/capsaicin = 2)
	tastes = list("ночное мясо" = 2, "грибы" = 1, "острый перец" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/meat/slab/human/mutant/abductor
	name = "abductor meat"
	desc = "Плотный кусок мяса абдуктора с холодным металлическим блеском."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "abductor_meat"
	cooked_type = null
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/protein = 4)
	filling_color = "#8a9ab5"
	tastes = list("мясо" = 1, "металл" = 1)
	foodtype = MEAT | RAW

/obj/item/reagent_containers/food/snacks/soup/vox_aurora_ramen
	name = "vox aurora ramen"
	desc = "Горячий рамэн с мясом вокса, чесноком и зеленью."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "vox_aurora_ramen"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/protein = 4)
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("рамэн" = 2, "мясо вокса" = 2, "чеснок" = 1)
	foodtype = MEAT | GRAIN | TOXIC

/obj/item/reagent_containers/food/snacks/salad/dionaea_sunroot_terrine
	name = "dionaea sunroot terrine"
	desc = "Запечённая овощная террина с растительным мясом дионы и корнеплодами."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "dionaea_sunroot_terrine"
	list_reagents = list(/datum/reagent/consumable/nutriment = 11, /datum/reagent/consumable/nutriment/vitamin = 5)
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("растительная начинка" = 2, "корнеплоды" = 2, "травы" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/abductor_plasma_fritter
	name = "abductor plasma fritter"
	desc = "Хрустящая жареная котлета из мяса абдуктора с плазменной пылью."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "abductor_plasma_fritter"
	list_reagents = list(/datum/reagent/consumable/nutriment = 9, /datum/reagent/consumable/nutriment/protein = 5)
	bonus_reagents = list(/datum/reagent/consumable/capsaicin = 1)
	tastes = list("хрустящая корочка" = 2, "мясо абдуктора" = 2, "плазма" = 1)
	foodtype = MEAT | FRIED

/obj/item/reagent_containers/food/snacks/falafel
	name = "falafel"
	desc = "Хрустящие шарики из бобов, зелени, лука и чеснока, обжаренные во фритюре."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "falafel"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 2)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("бобы" = 2, "зелень" = 2, "лук" = 1, "чеснок" = 1)
	foodtype = VEGETABLES | FRIED

/obj/item/reagent_containers/food/snacks/pierogi
	name = "pierogi"
	desc = "Вареники с картофельной начинкой и луком."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "pierogi"
	trash = /obj/item/reagent_containers/glass/bowl
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 2)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("картофель" = 2, "лук" = 1)
	foodtype = GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/pierogi/cheese
	name = "cheese pierogi"
	desc = "Вареники с картофелем и сыром."
	icon_state = "cheese_pierogi"
	tastes = list("картофель" = 2, "сыр" = 1)
	foodtype = GRAIN | VEGETABLES | DAIRY

/obj/item/reagent_containers/food/snacks/pierogi/meat
	name = "meat pierogi"
	desc = "Вареники с картофелем и мясом."
	icon_state = "meat_pierogi"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("картофель" = 2, "мясо" = 1)
	foodtype = GRAIN | VEGETABLES | MEAT

/obj/item/reagent_containers/food/snacks/mac_n_cheese
	name = "mac and cheese"
	desc = "Макароны, запечённые под сливочно-сырным соусом и хрустящими сухарями."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "mac_n_cheese"
	trash = /obj/item/trash/plate
	bitesize = 4
	list_reagents = list(/datum/reagent/consumable/nutriment = 9, /datum/reagent/consumable/nutriment/vitamin = 2)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("сыр" = 2, "макароны" = 2, "сухари" = 1)
	foodtype = GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/carbonara
	name = "spaghetti carbonara"
	desc = "Спагетти с беконом, сыром, чёрным перцем и нежным яичным соусом."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "carbonara"
	trash = /obj/item/trash/plate
	bitesize = 4
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/protein = 6, /datum/reagent/consumable/nutriment/vitamin = 4)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("спагетти" = 2, "бекон" = 2, "сыр" = 1, "чёрный перец" = 1)
	foodtype = GRAIN | MEAT | DAIRY

/obj/item/reagent_containers/food/snacks/fried_chicken
	name = "fried chicken"
	desc = "Курица в хрустящей панировке, обжаренная во фритюре."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "fried_chicken1"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 6, /datum/reagent/consumable/nutriment/vitamin = 2)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("курица" = 3, "панировка" = 1)
	foodtype = MEAT | FRIED

/obj/item/reagent_containers/food/snacks/beef_stroganoff
	name = "beef stroganoff"
	desc = "Говядина, тушённая с грибами, луком и томатами в сливочном соусе."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "beefstroganoff"
	trash = /obj/item/reagent_containers/glass/bowl
	bitesize = 4
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 16, /datum/reagent/consumable/nutriment/vitamin = 4)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("говядина" = 3, "грибы" = 2, "сливки" = 1)
	foodtype = MEAT | VEGETABLES | DAIRY

/obj/item/reagent_containers/food/snacks/beef_wellington
	name = "beef wellington"
	desc = "Говядина с грибами и беконом под корочкой слоёного теста. Можно разрезать на порции."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "beef_wellington"
	w_class = WEIGHT_CLASS_NORMAL
	volume = 75
	slice_path = /obj/item/reagent_containers/food/snacks/beef_wellington/slice
	slices_num = 3
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 21, /datum/reagent/consumable/nutriment/vitamin = 6)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("говядина" = 3, "грибы" = 2, "бекон" = 1, "слоёное тесто" = 1)
	foodtype = MEAT | VEGETABLES | GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/beef_wellington/slice
	name = "slice of beef wellington"
	desc = "Порция говядины с грибами и беконом в слоёном тесте."
	icon_state = "beef_wellington_slice"
	w_class = WEIGHT_CLASS_SMALL
	volume = 25
	slice_path = null
	slices_num = 0
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 7, /datum/reagent/consumable/nutriment/vitamin = 2)

/obj/item/reagent_containers/food/snacks/futomaki_sushi_roll
	name = "futomaki sushi roll"
	desc = "Толстый ролл с рыбой, варёным яйцом и огурцом. Можно разрезать на порции."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "futomaki_sushi_roll"
	slice_path = /obj/item/reagent_containers/food/snacks/futomaki_sushi_roll/slice
	slices_num = 4
	list_reagents = list(/datum/reagent/consumable/nutriment = 12, /datum/reagent/consumable/nutriment/protein = 8, /datum/reagent/consumable/nutriment/vitamin = 4)
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("рис" = 2, "рыба" = 2, "яйцо" = 1, "огурец" = 1, "водоросли" = 1)
	foodtype = GRAIN | VEGETABLES | MEAT | SEAFOOD | RAW

/obj/item/reagent_containers/food/snacks/futomaki_sushi_roll/slice
	name = "slice of futomaki"
	desc = "Кусочек футомаки с рыбой, яйцом и огурцом."
	icon_state = "futomaki_sushi_slice"
	slice_path = null
	slices_num = 0
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/consumable/nutriment/vitamin = 1)

/obj/item/reagent_containers/food/snacks/philadelphia_sushi_roll
	name = "Philadelphia sushi roll"
	desc = "Ролл с рыбным филе, нежным сыром и огурцом. Можно разрезать на порции."
	icon = 'modular_bluemoon/icons/obj/food/tg_cuisine.dmi'
	icon_state = "philadelphia_sushi_roll"
	slice_path = /obj/item/reagent_containers/food/snacks/philadelphia_sushi_roll/slice
	slices_num = 4
	list_reagents = list(/datum/reagent/consumable/nutriment = 12, /datum/reagent/consumable/nutriment/protein = 8, /datum/reagent/consumable/nutriment/vitamin = 8)
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("рис" = 2, "рыба" = 2, "сливочный сыр" = 1, "огурец" = 1)
	foodtype = GRAIN | VEGETABLES | DAIRY | SEAFOOD | RAW

/obj/item/reagent_containers/food/snacks/philadelphia_sushi_roll/slice
	name = "slice of Philadelphia roll"
	desc = "Кусочек ролла «Филадельфия» с рыбным филе, сыром и огурцом."
	icon_state = "philadelphia_sushi_slice"
	slice_path = null
	slices_num = 0
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
