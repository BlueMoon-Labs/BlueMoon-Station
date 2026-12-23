
////////////////////////////////////////////OTHER////////////////////////////////////////////

/obj/item/reagent_containers/food/snacks/store/cheesewheel
	name = "cheese wheel"
	desc = "Большой круг великолепного чеддера."
	icon = 'modular_bluemoon/icons/obj/food/food.dmi'
	icon_state = "cheesewheel"
	slice_path = /obj/item/reagent_containers/food/snacks/cheesewedge
	slices_num = 5
	list_reagents = list(/datum/reagent/consumable/nutriment = 15, /datum/reagent/consumable/nutriment/vitamin = 5)
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("cheese" = 1)
	foodtype = DAIRY



/obj/item/reagent_containers/food/snacks/royalcheese
	name = "royal cheese"
	desc = "Взойдите на трон. Поглотите головку сыра. Почувствуйте СИЛУ."
	icon_state = "royalcheese"
	list_reagents = list(/datum/reagent/consumable/nutriment = 15, /datum/reagent/consumable/nutriment/vitamin = 5, /datum/reagent/gold = 20, /datum/reagent/toxin/mutagen = 5)
	w_class = WEIGHT_CLASS_BULKY
	tastes = list("cheese" = 4, "royalty" = 1)
	foodtype = DAIRY

/obj/item/reagent_containers/food/snacks/cheesewedge
	name = "cheese wedge"
	desc = "Кусок-треугольник великоголепного чеддера. Сырный круг, от которого его отрезали, не мог уйти далеко."
	icon = 'modular_bluemoon/icons/obj/food/food.dmi'
	icon_state = "cheesewedge"
	filling_color = "#FFD700"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("cheese" = 1)
	foodtype = DAIRY

/obj/item/reagent_containers/food/snacks/curd_cheese
	name = "curd cheese"
	desc = "Творожный сыр, известный под многими именами в человеческой кухне, полезен для самых разных блюд."
	icon_state = "curd_cheese"
	cooked_type = /obj/item/reagent_containers/food/snacks/cheese_curds
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/cream = 1)
	tastes = list("cream" = 1, "cheese" = 1)
	w_class = WEIGHT_CLASS_SMALL
	foodtype = DAIRY

/obj/item/reagent_containers/food/snacks/cheese_curds
	name = "cheese curds"
	desc = "Не путать с творожным сыром. Вкусно прожаренный во фритюре."
	icon_state = "cheese_curds"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/cream = 1)
	tastes = list("cream" = 1, "cheese" = 1)
	w_class = WEIGHT_CLASS_SMALL

/obj/item/reagent_containers/food/snacks/watermelonslice
	name = "watermelon slice"
	desc = "Кусочек водянистого добра."
	icon_state = "watermelonslice"
	filling_color = "#FF1493"
	tastes = list("watermelon" = 1)
	foodtype = FRUIT
	juice_results = list(/datum/reagent/consumable/watermelonjuice = 5)

// BLUEMOON ADD START || melon
/obj/item/reagent_containers/food/snacks/melonslice
	name = "melon slice"
	desc = "Кусочек водянистого добра."
	icon_state = "melonslice"
	filling_color = "#FFCC00"
	tastes = list("melon" = 1)
	foodtype = FRUIT
	juice_results = list(/datum/reagent/consumable/melonjuice = 5)

/obj/item/reagent_containers/food/snacks/melonslice/space
	name = "space melon slice"
	desc = "Кусочек чего-то странного, вроде жидкой пустоты."
	icon_state = "spacemelonslice"
	filling_color = "#147cb9"
	tastes = list("spacemelon" = 1)
// BLUEMOON ADD END

/obj/item/reagent_containers/food/snacks/candy_corn
	name = "candy corn"
	desc = "Горсть конфет в форме кукурузных зёрен. Можно хранить в шляпе детектива."
	icon_state = "candy_corn"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/sugar = 2)
	filling_color = "#FF8C00"
	tastes = list("candy corn" = 1)
	foodtype = JUNKFOOD | SUGAR

/obj/item/reagent_containers/food/snacks/chocolatebar
	name = "chocolate bar"
	desc = "Такой сладкий и полнящий перекус..."
	icon_state = "chocolatebar"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/sugar = 2, /datum/reagent/consumable/coco = 2)
	filling_color = "#A0522D"
	tastes = list("chocolate" = 1)
	foodtype = JUNKFOOD | SUGAR
	dunkable = TRUE

/obj/item/reagent_containers/food/snacks/hugemushroomslice
	name = "huge mushroom slice"
	desc = "Кусочек огромного гриба."
	icon_state = "hugemushroomslice"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("mushroom" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/popcorn
	name = "popcorn"
	desc = "Теперь пора найти интересное зрелище. Или кино."
	icon = 'modular_bluemoon/icons/obj/food/food.dmi'
	icon_state = "popcorn"
	trash = /obj/item/trash/popcorn
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	bitesize = 0.1 //this snack is supposed to be eating during looooong time. And this it not dinner food! --rastaf0
	filling_color = "#FFEFD5"
	tastes = list("popcorn" = 3, "butter" = 1)
	foodtype = JUNKFOOD

/obj/item/reagent_containers/food/snacks/popcorn/Initialize(mapload)
	. = ..()
	eatverb = pick("bite","crunch","nibble","gnaw","gobble","chomp")

/obj/item/reagent_containers/food/snacks/loadedbakedpotato
	name = "loaded baked potato"
	desc = "Полностью запеченный."
	icon_state = "loadedbakedpotato"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	filling_color = "#D2B48C"
	tastes = list("potato" = 1)
	foodtype = VEGETABLES | DAIRY

/obj/item/reagent_containers/food/snacks/fries
	name = "space fries"
	desc = "Также известно как \"Картошка-фри\", \"Френч-фрай\", и так далее."
	icon_state = "fries"
	trash = /obj/item/trash/plate
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	filling_color = "#FFD700"
	tastes = list("fries" = 3, "salt" = 1)
	foodtype = VEGETABLES | GRAIN | FRIED
	dunkable = TRUE

/obj/item/reagent_containers/food/snacks/tatortot
	name = "tator tot"
	desc = "Большой жареный картофельный наггетс, который может попытаться убить вас под предлогом борьбы с антагонистами. А может и нет."
	icon_state = "tatortot"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	filling_color = "FFD700"
	tastes = list("potato" = 3, "valids" = 1)
	foodtype = FRIED | VEGETABLES
	dunkable = TRUE

/obj/item/reagent_containers/food/snacks/soydope
	name = "soy dope"
	desc = "Допинг из сои."
	icon_state = "soydope"
	trash = /obj/item/trash/plate
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	filling_color = "#DEB887"
	tastes = list("soy" = 1)
	foodtype = VEGETABLES
	dunkable = TRUE

/obj/item/reagent_containers/food/snacks/cheesyfries
	name = "cheesy fries"
	desc = "Картошка фри. Под сыром. Ну а как же."
	icon_state = "cheesyfries"
	trash = /obj/item/trash/plate
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	filling_color = "#FFD700"
	tastes = list("fries" = 3, "cheese" = 1)
	foodtype = VEGETABLES | GRAIN

/obj/item/reagent_containers/food/snacks/chilicheesefries
	name = "chili cheese fries"
	desc = "Картошка фри, приправленная сыром и перцем чили."
	icon_state = "chilicheesefries"
	trash = /obj/item/trash/plate
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#FFD700"
	tastes = list("fries" = 3, "cheese" = 1)
	foodtype = VEGETABLES | GRAIN

/obj/item/reagent_containers/food/snacks/badrecipe
	name = "burned mess"
	desc = "За такое кого-то следует разжаловать из поваров."
	icon_state = "badrecipe"
	list_reagents = list(/datum/reagent/toxin/bad_food = 30)
	filling_color = "#8B4513"
	foodtype = GROSS
	dunkable = TRUE

/obj/item/reagent_containers/food/snacks/carrotfries
	name = "carrot fries"
	desc = "Вкусная морковь фри из свежих корнеплодов."
	icon_state = "carrotfries"
	trash = /obj/item/trash/plate
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/medicine/oculine = 3, /datum/reagent/consumable/nutriment/vitamin = 2)
	filling_color = "#FFA500"
	tastes = list("carrots" = 3, "salt" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/candiedapple
	name = "candied apple"
	desc = "Яблоко в сладкой сахарной оболочке."
	icon_state = "candiedapple"
	bitesize = 3
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/sugar = 3)
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 2)
	filling_color = "#FF4500"
	tastes = list("apple" = 2, "sweetness" = 2)
	foodtype = JUNKFOOD | FRUIT | SUGAR

/obj/item/reagent_containers/food/snacks/mint
	name = "mint"
	desc = "Тоненький, как вафля."
	icon_state = "mint"
	bitesize = 1
	trash = /obj/item/trash/plate
	list_reagents = list(/datum/reagent/toxin/minttoxin = 2)
	filling_color = "#800000"
	foodtype = TOXIC | SUGAR

/obj/item/reagent_containers/food/snacks/eggwrap
	name = "egg wrap"
	desc = "Предшественник «Свиней в одеяле»."
	icon_state = "eggwrap"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 3)
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	filling_color = "#F0E68C"
	tastes = list("egg" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/beans
	name = "tin of beans"
	desc = "Музыкальный фрукт в чуть менее музыкальном контейнере."
	icon_state = "beans"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 10)
	filling_color = "#B22222"
	tastes = list("beans" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/swirl_lollipop
	name = "Swirl Lollipop"
	desc = "Огромный леденец с радужной спиралью. Говорят, в нём повышенное содержание сахара."
	icon_state = "swirl_lollipop"
	item_state = "swirl_lollipop"
	list_reagents = list(
		/datum/reagent/consumable/sugar = 30,
		/datum/reagent/drug/happiness = 5, //swirl lollipops make everyone happy!
		/datum/reagent/medicine/omnizine = 2,
	)
	bonus_reagents = list(/datum/reagent/medicine/omnizine = 3)
	tastes = list("whimsical joy" = 1, "sugar" = 2)
	foodtype = JUNKFOOD | SUGAR
	slot_flags = ITEM_SLOT_MASK

/obj/item/reagent_containers/food/snacks/swirl_lollipop/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/chewable)

/obj/item/reagent_containers/food/snacks/spidereggs
	name = "spider eggs"
	desc = "Гроздь сочных паучьих яиц. Отличный гарнир, когда вы не заботитесь о своем здоровье."
	icon_state = "spidereggs"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/toxin = 2)
	filling_color = "#008000"
	tastes = list("cobwebs" = 1)
	foodtype = MEAT | TOXIC

/obj/item/reagent_containers/food/snacks/spiderling
	name = "spiderling"
	desc = "Он слегка дёргается в руке. Фу..."
	icon_state = "spiderling"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/toxin = 4)
	filling_color = "#00800"
	tastes = list("cobwebs" = 1, "guts" = 2)
	foodtype = MEAT | TOXIC

/obj/item/reagent_containers/food/snacks/spiderlollipop
	name = "spider lollipop"
	desc = "Все еще отвратительно, но, по крайней мере, в нем есть гора сахара."
	icon_state = "spiderlollipop"
	item_state = "lollipop_stick"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/toxin = 1, /datum/reagent/iron = 10, /datum/reagent/consumable/sugar = 5, /datum/reagent/medicine/omnizine = 2) //lollipop, but vitamins = toxins
	filling_color = "#00800"
	tastes = list("cobwebs" = 1, "sugar" = 2)
	foodtype = JUNKFOOD | SUGAR | ANTITOXIC
	slot_flags = ITEM_SLOT_MASK

/obj/item/reagent_containers/food/snacks/tobiko
	name = "tobiko"
	desc = "Яйца паука, завернутые в тонкий соленый стручок Кудзу"
	icon_state = "sushie_egg"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 2)
	filling_color = "#FF3333" // R225 G051 B051
	tastes = list("seaweed" = 1, "cobwebs" = 1, "salty" = 2)
	foodtype = MEAT | VEGETABLES

/obj/item/reagent_containers/food/snacks/chococoin
	name = "chocolate coin"
	desc = "Полностью съедобная праздничная монета, которую не подбросишь на орла и решку."
	icon_state = "chococoin"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/sugar = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/coco = 1)
	filling_color = "#A0522D"
	tastes = list("chocolate" = 1)
	foodtype = JUNKFOOD | SUGAR

/obj/item/reagent_containers/food/snacks/fudgedice
	name = "fudge dice"
	desc = "Маленький кубик шоколада, который имеет менее интенсивный вкус, если съесть слишком много шоколада за раз."
	icon_state = "chocodice"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/sugar = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/coco = 1)
	filling_color = "#A0522D"
	trash = /obj/item/dice/fudge
	tastes = list("fudge" = 1)
	foodtype = JUNKFOOD | SUGAR

/obj/item/reagent_containers/food/snacks/chocoorange
	name = "chocolate orange"
	desc = "Праздничный шоколадный апельсин."
	icon_state = "chocoorange"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/sugar = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 1)
	filling_color = "#A0522D"
	tastes = list("chocolate" = 3, "oranges" = 1)
	foodtype = JUNKFOOD | SUGAR

/obj/item/reagent_containers/food/snacks/eggplantparm
	name = "eggplant parmigiana"
	desc = "Единственный хороший рецепт баклажанов."
	icon_state = "eggplantparm"
	trash = /obj/item/trash/plate
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 3)
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 2)
	filling_color = "#BA55D3"
	tastes = list("eggplant" = 3, "cheese" = 1)
	foodtype = VEGETABLES | DAIRY

/obj/item/reagent_containers/food/snacks/tortilla
	name = "tortilla"
	desc = "Основа для всех ваших буррито."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "tortilla"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#FFEFD5"
	tastes = list("tortilla" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/burrito
	name = "burrito"
	desc = "Вкуснятина, завёрнутая в тортилью."
	icon_state = "burrito"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#FFEFD5"
	tastes = list("torilla" = 2, "meat" = 3)
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/cheesyburrito
	name = "cheesy burrito"
	desc = "Это буррито с сырной начинкой."
	icon_state = "cheesyburrito"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 2)
	filling_color = "#FFD800"
	tastes = list("torilla" = 2, "meat" = 3, "cheese" = 1)
	foodtype = GRAIN | MEAT | DAIRY

/obj/item/reagent_containers/food/snacks/carneburrito
	name = "carne asada burrito"
	desc = "Лучшее буррито для любителей мяса."
	icon_state = "carneburrito"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#A0522D"
	tastes = list("torilla" = 2, "meat" = 4)
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/fuegoburrito
	name = "fuego plasma burrito"
	desc = "Суперострый буррито."
	icon_state = "fuegoburrito"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 3)
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/capsaicin = 5, /datum/reagent/consumable/nutriment/vitamin = 3)
	filling_color = "#FF2000"
	tastes = list("torilla" = 2, "meat" = 3, "hot peppers" = 1)
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/yakiimo
	name = "yaki imo"
	desc = "Сделано из жареного сладкого картофеля!"
	icon_state = "yakiimo"
	trash = /obj/item/trash/plate
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 4)
	filling_color = "#8B1105"
	tastes = list("sweet potato" = 1)
	foodtype = GRAIN | VEGETABLES | SUGAR

/obj/item/reagent_containers/food/snacks/roastparsnip
	name = "roast parsnip"
	desc = "Сладкий и хрустящий."
	icon_state = "roastparsnip"
	trash = /obj/item/trash/plate
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 4)
	filling_color = "#FF5500"
	tastes = list("parsnip" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/melonfruitbowl
	name = "melon fruit bowl"
	desc = "Для людей, которым нужны съедобные фруктовые тарелки."
	icon_state = "melonfruitbowl"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 4)
	filling_color = "#FF5500"
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("melon" = 1)
	foodtype = FRUIT

/obj/item/reagent_containers/food/snacks/nachos
	name = "nachos"
	desc = "Чипсы из Космической Мексики."
	icon_state = "nachos"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 2)
	filling_color = "#F4A460"
	tastes = list("nachos" = 1)
	foodtype = VEGETABLES | FRIED

/obj/item/reagent_containers/food/snacks/cheesynachos
	name = "cheesy nachos"
	desc = "Восхитительное сочетание начос и плавящегося сыра."
	icon_state = "cheesynachos"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 3)
	filling_color = "#FFD700"
	tastes = list("nachos" = 2, "cheese" = 1)
	foodtype = VEGETABLES | FRIED | DAIRY

/obj/item/reagent_containers/food/snacks/cubannachos
	name = "Cuban nachos"
	desc = "Это опасно острые начос."
	icon_state = "cubannachos"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 3)
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/capsaicin = 8, /datum/reagent/consumable/nutriment/vitamin = 4)
	filling_color = "#DC143C"
	tastes = list("nachos" = 2, "hot pepper" = 1)
	foodtype = VEGETABLES | FRIED | DAIRY

/obj/item/reagent_containers/food/snacks/melonkeg
	name = "melon keg"
	desc = "Кто знал, что водка — это фрукт?"
	icon_state = "melonkeg"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3)
	list_reagents = list(/datum/reagent/consumable/nutriment = 9, /datum/reagent/consumable/ethanol/vodka = 15, /datum/reagent/consumable/nutriment/vitamin = 4)
	filling_color = "#FFD700"
	volume = 80
	bitesize = 5
	tastes = list("grain alcohol" = 1, "fruit" = 1)
	foodtype = FRUIT | ALCOHOL

/obj/item/reagent_containers/food/snacks/honeybar
	name = "honey nut bar"
	desc = "Овсяные хлопья и орехи спрессованы в брусок, скрепленный медовой глазурью."
	icon_state = "honeybar"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/honey = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/honey = 5)
	filling_color = "#F2CE91"
	tastes = list("oats" = 3, "nuts" = 2, "honey" = 1)
	foodtype = FRUIT | SUGAR

/obj/item/reagent_containers/food/snacks/stuffedlegion
	name = "stuffed legion"
	desc = "Бывший череп проклятого человека, наполненный мясом голиафа. Здесь есть декоративный бассейн из лавы, сделанный из кетчупа и острого соуса."
	icon_state = "stuffed_legion"
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/consumable/capsaicin = 1, /datum/reagent/medicine/tricordrazine = 5)
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 5, /datum/reagent/consumable/capsaicin = 2, /datum/reagent/medicine/tricordrazine = 10)
	tastes = list("death" = 2, "rock" = 1, "meat" = 1, "hot peppers" = 1)
	foodtype = MEAT

/obj/item/reagent_containers/food/snacks/powercrepe
	name = "Powercrepe"
	desc = "С большой силой приходят великие блины.  Выглядит как блин с желе, но обладает внушительной мощью."
	icon_state = "powercrepe"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 3, /datum/reagent/iron = 10)
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 5, /datum/reagent/consumable/cherryjelly = 5)
	force = 20
	throwforce = 10
	block_chance = 50
	armour_penetration = MELEE_AP_EXCLUSIVE
	attack_verb = list("slapped", "slathered")
	w_class = WEIGHT_CLASS_BULKY
	tastes = list("cherry" = 1, "crepe" = 1)
	foodtype = GRAIN | FRUIT | SUGAR

/obj/item/reagent_containers/food/snacks/lollipop
	name = "lollipop"
	desc = "Вкусный леденец. Станет отличным подарком ко Дню святого Валентина."
	icon = 'icons/obj/lollipop.dmi'
	icon_state = "lollipop_stick"
	item_state = "lollipop_stick"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1, /datum/reagent/iron = 10, /datum/reagent/consumable/sugar = 5, /datum/reagent/medicine/omnizine = 2)	//Honk
	var/mutable_appearance/head
	var/headcolor = rgb(0, 0, 0)
	tastes = list("candy" = 1)
	foodtype = JUNKFOOD | SUGAR | ANTITOXIC
	slot_flags = ITEM_SLOT_MASK

/obj/item/reagent_containers/food/snacks/lollipop/Initialize(mapload)
	. = ..()
	head = mutable_appearance('icons/obj/lollipop.dmi', "lollipop_head")
	change_head_color(rgb(rand(0, 255), rand(0, 255), rand(0, 255)))

/obj/item/reagent_containers/food/snacks/lollipop/proc/change_head_color(C)
	headcolor = C
	cut_overlay(head)
	head.color = C
	add_overlay(head)

/obj/item/reagent_containers/food/snacks/lollipop/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	..(hit_atom)
	throw_speed = 1
	throwforce = 0

/obj/item/reagent_containers/food/snacks/lollipop/cyborg
	var/spamchecking = TRUE

/obj/item/reagent_containers/food/snacks/lollipop/cyborg/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(spamcheck)), 1200)

/obj/item/reagent_containers/food/snacks/lollipop/cyborg/equipped(mob/living/user, slot)
	. = ..(user, slot)
	spamchecking = FALSE

/obj/item/reagent_containers/food/snacks/lollipop/cyborg/proc/spamcheck()
	if(spamchecking)
		qdel(src)

// Gum
/obj/item/reagent_containers/food/snacks/bubblegum
	name = "bubblegum"
	desc = "Резиновая полоска жвачки. Не совсем сытно, но занимает вас."
	icon = 'icons/obj/lollipop.dmi'
	icon_state = "bubblegum"
	color = "#E48AB5" // craftable custom gums someday?
	list_reagents = list(/datum/reagent/consumable/sugar = 10, /datum/reagent/medicine/bicaridine = 2, /datum/reagent/medicine/kelotane = 2) //Ржака.
	tastes = list("candy" = 1)
	foodtype = JUNKFOOD
	slot_flags = ITEM_SLOT_MASK
	w_class = WEIGHT_CLASS_TINY

	/// The amount to metabolize per second
	var/metabolization_amount = REAGENTS_METABOLISM / 2

/obj/item/reagent_containers/food/snacks/bubblegum/suicide_act(mob/living/user)
	user.visible_message(span_suicide("[user] swallows [src]! It looks like [user.p_theyre()] trying to commit suicide!"))
	qdel(src)
	return TOXLOSS

/obj/item/reagent_containers/food/snacks/bubblegum/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/chewable, metabolization_amount = metabolization_amount)

/obj/item/reagent_containers/food/snacks/bubblegum/nicotine
	name = "nicotine gum"
	list_reagents = list(
		/datum/reagent/drug/nicotine = 10,
		/datum/reagent/consumable/menthol = 5,
	)
	tastes = list("mint" = 1)
	color = "#60A584"

/obj/item/reagent_containers/food/snacks/bubblegum/happiness
	name = "HP+ gum"
	desc = "Резиновая полоска жвачки. Пахнет забавно."
	list_reagents = list(/datum/reagent/drug/happiness = 15)
	tastes = list("paint thinner" = 1)
	color = "#EE35FF"

/obj/item/reagent_containers/food/snacks/bubblegum/bubblegum
	name = "bubblegum gum"
	desc = "Упругая полоска жвачки. Есть её кажется вам плохой идеей."
	color = "#913D3D"
	list_reagents = null // Кровь добавляем конкретную, поэтому не добавляем реагенты базово
	tastes = list("hell" = 1, "people" = 1)
	metabolization_amount = REAGENTS_METABOLISM

/obj/item/reagent_containers/food/snacks/bubblegum/bubblegum/add_initial_reagents()
	reagents.add_reagent(/datum/reagent/blood, 15, list("donor"=null,"viruses"=null,"blood_DNA"=null,"bloodcolor"=bloodtype_to_color("O-"), "bloodblend" = BLEND_MULTIPLY, "blood_type"="O-","resistances"=null,"trace_chem"=null))

/obj/item/reagent_containers/food/snacks/bubblegum/bubblegum/On_Consume(mob/living/eater)
	. = ..()
	if(iscarbon(eater))
		hallucinate(eater)

///This proc has a 50% chance to have a bubblegum line appear, with an 85% chance for just text and 15% for a bubblegum hallucination and scarier text.
/obj/item/reagent_containers/food/snacks/bubblegum/bubblegum/proc/hallucinate(mob/living/carbon/victim)
	if(isbloodfledge(victim)) //BLUEMOON ADD вполне жевательная жвачка для кровососов
		return
	if(prob(50)) //cursed by bubblegum
		return
	if(prob(15))
		new /datum/hallucination/oh_yeah(victim, TRUE)
	else
		to_chat(victim, span_warning("[pick("Вы слышите слабый шепот.", "Вы чувствуете запах пепла.", "Вы чувствуете жар.", "Вы слышите громкий рёв вдалеке.")]"))

/obj/item/reagent_containers/food/snacks/bubblegum/bubblegum/suicide_act(mob/living/user)
	user.say(";[pick(BUBBLEGUM_HALLUCINATION_LINES)]")
	return ..()

/obj/item/reagent_containers/food/snacks/gumball
	name = "gumball"
	desc = "Красочная, сладкая жевательная резинка."
	icon = 'icons/obj/lollipop.dmi'
	icon_state = "gumball"
	item_state = "bubblegum"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/medicine/bicaridine = 2, /datum/reagent/medicine/kelotane = 2)	//Kek
	tastes = list("candy")
	foodtype = JUNKFOOD

/obj/item/reagent_containers/food/snacks/gumball/Initialize(mapload)
	. = ..()
	color = rgb(rand(0, 255), rand(0, 255), rand(0, 255))
	AddElement(/datum/element/chewable)

/obj/item/reagent_containers/food/snacks/gumball/cyborg
	var/spamchecking = TRUE

/obj/item/reagent_containers/food/snacks/gumball/cyborg/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(spamcheck)), 1200)

/obj/item/reagent_containers/food/snacks/gumball/cyborg/equipped(mob/living/user, slot)
	. = ..(user, slot)
	spamchecking = FALSE

/obj/item/reagent_containers/food/snacks/gumball/cyborg/proc/spamcheck()
	if(spamchecking)
		qdel(src)

/obj/item/reagent_containers/food/snacks/taco
	name = "taco"
	desc = "Традиционный тако с мясом, сыром и салатом."
	icon_state = "taco"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 2)
	filling_color = "F0D830"
	tastes = list("taco" = 4, "meat" = 2, "cheese" = 2, "lettuce" = 1)
	foodtype = MEAT | DAIRY | GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/taco/plain
	desc = "Традиционный тако с мясом и сыром, без кроличьего корма."
	icon_state = "taco_plain"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("taco" = 4, "meat" = 2, "cheese" = 2)
	foodtype = MEAT | DAIRY | GRAIN

/obj/item/reagent_containers/food/snacks/branrequests
	name = "Bran Requests Cereal"
	desc = "Сухие хлопья для ваших потребностей в полезных отрубях. Удивительный вкус изюма и соли."
	icon = 'modular_bluemoon/icons/obj/food/food.dmi'
	icon_state = "bran_requests"
	trash = /obj/item/trash/brancereal
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/consumable/sodiumchloride = 5)
	bonus_reagents = list(/datum/reagent/consumable/sodiumchloride = 10)
	tastes = list("bran" = 4, "raisins" = 3, "salt" = 1)
	foodtype = GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/butter
	name = "stick of butter"
	desc = "Палочка восхитительного, золотого, жирного добра."
	icon_state = "butter"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	filling_color = "#FFD700"
	tastes = list("butter" = 1)
	foodtype = DAIRY

/obj/item/reagent_containers/food/snacks/butter/margarine
	name = "stick of margarine"
	desc = "Палочка слабосоленого растительного масла."
	icon_state = "marge"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/cornoil = 2, /datum/reagent/consumable/sodiumchloride = 1)
	filling_color = "#FFD700"
	tastes = list("butter" = 1)
	foodtype = JUNKFOOD

/obj/item/reagent_containers/food/snacks/mashedpotato
	name = "mashed potatoes"
	desc = "Нарезанный кубиками и размятый картофель, подается со сметаной."
	icon_state = "mashedpotato"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/consumable/sodiumchloride = 1)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#FFD700"
	tastes = list("butter" = 1, "sour cream" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/butteredpotato
	name = "buttered potatoes"
	desc = "Картофельное пюре подается с большой порцией сливочного масла и сметаны."
	icon_state = "buttermash"
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/nutriment/vitamin = 2, /datum/reagent/consumable/sodiumchloride = 2)
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#FFD700"
	tastes = list("potatoes" = 1, "sour cream" = 1, "butter" = 1)
	foodtype = GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/onionrings
	name = "onion rings"
	desc = "Кусочки лука в кляре."
	icon_state = "onionrings"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3)
	filling_color = "#C0C9A0"
	gender = PLURAL
	tastes = list("batter" = 3, "onion" = 1)
	foodtype = VEGETABLES

/obj/item/reagent_containers/food/snacks/pineappleslice
	name = "pineapple slice"
	desc = "Нарезанный кусочек сочного ананаса."
	icon_state = "pineapple_slice"
	filling_color = "#F6CB0B"
	juice_results = list(/datum/reagent/consumable/pineapplejuice = 3)
	tastes = list("pineapple" = 1)
	foodtype = FRUIT | PINEAPPLE

/obj/item/reagent_containers/food/snacks/tinychocolate
	name = "chocolate"
	desc = "Маленькая сладкая шоколадная конфета. С «клубничной» начинкой!"
	icon_state = "tiny_chocolate"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/sugar = 1, /datum/reagent/consumable/coco = 1)
	filling_color = "#A0522D"
	tastes = list("chocolate" = 1)
	foodtype = JUNKFOOD | SUGAR

/obj/item/reagent_containers/food/snacks/riceball
	name = "onigiri"
	desc = "Слегка подсоленный рисовый шарик в оболочке из кудзу."
	icon_state = "riceball"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/sodiumchloride = 2)
	tastes = list("rice" = 3, "salt" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/cannedpeaches
	name = "Canned Peaches"
	desc = "Консервированная банка неплохих и спелых персиков в собственном соку."
	icon = 'modular_bluemoon/icons/obj/food/food.dmi'
	icon_state = "peachcan"
	list_reagents = list(/datum/reagent/consumable/peachjuice = 20, /datum/reagent/consumable/sugar = 8, /datum/reagent/consumable/nutriment = 2)
	filling_color = "#ffdf26"
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("peaches" = 7, "tin" = 1)
	foodtype = FRUIT | SUGAR

/obj/item/reagent_containers/food/snacks/cannedpeaches/maint
	name = "Maintenance Peaches"
	desc = "У меня есть рот и я должен есть."
	icon = 'modular_bluemoon/icons/obj/food/food.dmi'
	icon_state = "peachcanmaint"
	tastes = list("peaches" = 1, "tin" = 7)

/obj/item/reagent_containers/food/snacks/crab_rangoon
	name = "Crab Rangoon"
	desc = "У него много названий, например, крабовые слойки, сырные вонтоны, крабовые пельмени? Как бы вы их ни называли, это невероятная порция краба со сливками и сыром."
	icon_state = "crabrangoon"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 5)
	filling_color = "#f2efdc"
	w_class = WEIGHT_CLASS_SMALL
	tastes = list("cream cheese" = 4, "crab" = 3, "crispiness" = 2)
	foodtype = MEAT | DAIRY | GRAIN | SEAFOOD

/obj/item/reagent_containers/food/snacks/chocolatestrawberry
	name = "Chocolate dipped strawberries"
	desc = "Клубника, слегка обмакнутая в шоколад."
	icon_state = "chocolatestrawberry"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/nutriment = 2)
	filling_color = "#ffdf26"
	tastes = list("strawberries" = 5, "chocolate" = 3)
	foodtype = FRUIT | SUGAR
	dunkable = TRUE

/obj/item/reagent_containers/food/snacks/chocolatebanana
	name = "Chocolate dipped banana"
	desc = "Банан, обмакнутый в шоколад и закрепленный на палочке."
	icon_state = "banana_coco"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#ffdf26"
	tastes = list("banana" = 5, "chocolate" = 3)
	foodtype = FRUIT | SUGAR
	dunkable = TRUE

/obj/item/reagent_containers/food/snacks/cornchips
	name = "boritos corn chips"
	desc = "Треугольные кукурузные чипсы. Какие-то пресные, но с соусом должны сочетаться просто отлично."
	icon = 'modular_bluemoon/icons/obj/food/food.dmi'
	icon_state = "boritos"
	trash = /obj/item/trash/boritos
	bitesize = 2
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/cooking_oil = 2, /datum/reagent/consumable/sodiumchloride = 3)
	filling_color = "#ECA735"
	tastes = list("fried corn" = 1)
	foodtype = JUNKFOOD | FRIED
	dunkable = TRUE

/obj/item/reagent_containers/food/snacks/marshmallow
	name = "marshmallow"
	desc = "Зефир с начинкой из пышного зефирного пуха."
	icon_state = "marshmallow"
	list_reagents = list(/datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/nutriment = 2)
	filling_color = "#fafafa"
	w_class = WEIGHT_CLASS_TINY
	tastes = list("marshmallow" = 2)
	foodtype = SUGAR | JUNKFOOD
	var/burned = 0

/obj/item/reagent_containers/food/snacks/marshmallow/attackby(obj/item/I, mob/user)
	switch (I.get_temperature())
		if (355 to 1500)
			if (prob(30))
				burnmallow()
		if (1500 to 2000)
			if (prob(50))
				burnmallow()
			else
				burnmallow(TRUE)
		if (2000 to 3000)
			if (prob(10))
				burnmallow()
			else
				burnmallow(TRUE)
		if (3000 to INFINITY)
			burnmallow(TRUE)
	return ..()

/obj/item/reagent_containers/food/snacks/marshmallow/proc/burnmallow(reallyburned = FALSE)
	if (reallyburned && burned == 1)
		icon_state = "marshmallowrburned"
	else if (burned == 0)
		icon_state = "marshmallowburned"

/obj/item/reagent_containers/food/snacks/marshmallow/examine(mob/user)
	. = ..()
	if (burned == 2)
		. += "It looks very burned."
	if (burned == 1)
		. += "It looks just right for eating!"

/obj/item/reagent_containers/food/snacks/marshmallow/fire_act(temp,volume)
	switch (temp)
		if (355 to 1500)
			if (prob(30))
				burnmallow()
		if (1500 to 2000)
			if (prob(50))
				burnmallow()
			else
				burnmallow(TRUE)
		if (2000 to 3000)
			if (prob(10))
				burnmallow()
			else
				burnmallow(TRUE)
		if (3000 to 7000)
			burnmallow(TRUE)
		if (7000 to INFINITY)
			burn()
	..()

//Easter Stuff

/obj/item/reagent_containers/food/snacks/chocolatebunny
	name = "chocolate bunny"
	desc = "Содержит менее 10% настоящего кролика!"
	icon_state = "chocolatebunny"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/sugar = 2, /datum/reagent/consumable/coco = 2)
	filling_color = "#A0522D"

/obj/item/reagent_containers/food/snacks/soup/mammi
	name = "Mammi"
	desc = "Миска размокшего хлеба с молоком. Вызывает не самые приятные ассоциации с испражнениями."
	icon_state = "mammi"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 1)

/obj/item/reagent_containers/food/snacks/hotcrossbun
	bitesize = 2
	name = "hot-cross bun"
	desc = "Крест символизирует ассистентов, умерших за ваши грехи."
	icon_state = "hotcrossbun"
