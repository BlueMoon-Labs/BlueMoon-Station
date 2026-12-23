//Pastry is a food that is made from dough which is made from wheat or rye flour.
//This file contains pastries that don't fit any existing categories.
////////////////////////////////////////////DONUTS////////////////////////////////////////////

/obj/item/reagent_containers/food/snacks/donut
	name = "donut"
	desc = "Прекрасно сочетается с крепким кофе."
	icon = 'icons/obj/food/donut.dmi'
	icon_state = "donut"
	bitesize = 5
	bonus_reagents = list(/datum/reagent/consumable/sugar = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/sugar = 2)
	filling_color = "#D2691E"
	tastes = list("donut" = 1)
	foodtype = JUNKFOOD | GRAIN | FRIED | SUGAR | BREAKFAST
	dunkable = TRUE
	var/decorated_icon = "donut_homer"
	var/is_decorated = FALSE
	var/extra_reagent = null
	var/decorated_adjective = "sprinkled"

/obj/item/reagent_containers/food/snacks/donut/Initialize(mapload)
	. = ..()
	if(prob(30))
		decorate_donut()

/obj/item/reagent_containers/food/snacks/donut/proc/decorate_donut()
	if(is_decorated || !decorated_icon)
		return
	is_decorated = TRUE
	name = "[decorated_adjective] [name]"
	icon_state = decorated_icon //delish~!
	reagents.add_reagent(/datum/reagent/consumable/sprinkles, 1)
	filling_color = "#FF69B4"
	return TRUE

/// Returns the sprite of the donut while in a donut box
/obj/item/reagent_containers/food/snacks/donut/proc/in_box_sprite()
	return "[icon_state]_inbox"

/obj/item/reagent_containers/food/snacks/donut/checkLiked(fraction, mob/M)	//Sec officers always love donuts
	if(last_check_time + 50 < world.time)
		if(ishuman(M))
			var/mob/living/carbon/human/H = M
			if(M.mind && HAS_TRAIT(M.mind, TRAIT_LAW_ENFORCEMENT_METABOLISM) && !HAS_TRAIT(H, TRAIT_AGEUSIA))
				to_chat(H,"<span class='notice'>I love this taste!</span>")
				H.adjust_disgust(-5 + -2.5 * fraction)
				SEND_SIGNAL(H, COMSIG_ADD_MOOD_EVENT, "fav_food", /datum/mood_event/favorite_food)
				last_check_time = world.time
				return
	..()

/obj/item/reagent_containers/food/snacks/donut/plain
	//Use this donut ingame

/obj/item/reagent_containers/food/snacks/donut/chaos
	name = "chaos donut"
	desc = "Как и жизнь, она никогда не бывает одинаковой на вкус."
	icon_state = "donut_chaos"
	bitesize = 10
	tastes = list("donut" = 3, "chaos" = 1)

/obj/item/reagent_containers/food/snacks/donut/chaos/Initialize(mapload)
	. = ..()
	extra_reagent = pick(/datum/reagent/consumable/nutriment, /datum/reagent/consumable/capsaicin, /datum/reagent/consumable/frostoil,
					/datum/reagent/drug/krokodil, /datum/reagent/toxin/plasma, /datum/reagent/consumable/coco,
					/datum/reagent/toxin/slimejelly, /datum/reagent/consumable/banana, /datum/reagent/consumable/berryjuice,
					/datum/reagent/medicine/omnizine)
	reagents.add_reagent(extra_reagent, 3)

/obj/item/reagent_containers/food/snacks/donut/meat
	name = "meat donut"
	desc = "На вкус так же отвратительно, как и выглядит."
	icon_state = "donut_meat"
	bonus_reagents = list(/datum/reagent/consumable/ketchup = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/ketchup = 2)
	tastes = list("meat" = 1)
	foodtype = JUNKFOOD | MEAT | GROSS | FRIED | BREAKFAST

/obj/item/reagent_containers/food/snacks/donut/berry
	name = "pink donut"
	desc = "Прекрасно сочетается с соевым латте."
	icon_state = "donut_pink"
	bonus_reagents = list(/datum/reagent/consumable/berryjuice = 3, /datum/reagent/consumable/sprinkles = 1) //Extra sprinkles to reward frosting
	filling_color = "#E57d9A"
	decorated_icon = "donut_homer"

/obj/item/reagent_containers/food/snacks/donut/trumpet
	name = "spaceman's donut"
	desc = "Прекрасно сочетается с холодным стаканом малка."
	icon_state = "donut_purple"
	bonus_reagents = list(/datum/reagent/medicine/polypyr = 3, /datum/reagent/consumable/sprinkles = 1)
	tastes = list("donut" = 3, "violets" = 1)
	is_decorated = TRUE
	filling_color = "#8739BF"

/obj/item/reagent_containers/food/snacks/donut/apple
	name = "apple donut"
	desc = "Прекрасно сочетается с шнапсом с корицей."
	icon_state = "donut_green"
	bonus_reagents = list(/datum/reagent/consumable/applejuice = 3, /datum/reagent/consumable/sprinkles = 1)
	tastes = list("donut" = 3, "green apples" = 1)
	is_decorated = TRUE
	filling_color = "#6ABE30"

/obj/item/reagent_containers/food/snacks/donut/caramel
	name = "caramel donut"
	desc = "Прекрасно сочетается с кружкой горячего какао."
	icon_state = "donut_beige"
	bonus_reagents = list(/datum/reagent/consumable/caramel = 3, /datum/reagent/consumable/sprinkles = 1)
	tastes = list("donut" = 3, "buttery sweetness" = 1)
	is_decorated = TRUE
	filling_color = "#D4AD5B"

/obj/item/reagent_containers/food/snacks/donut/choco
	name = "chocolate donut"
	desc = "Прекрасно сочетается со стаканом теплого молока."
	icon_state = "donut_choc"
	bonus_reagents = list(/datum/reagent/consumable/hot_coco = 3, /datum/reagent/consumable/sprinkles = 1) //the coco reagent is just bitter.
	tastes = list("donut" = 4, "bitterness" = 1)
	decorated_icon = "donut_choc_sprinkles"
	filling_color = "#4F230D"

/obj/item/reagent_containers/food/snacks/donut/blumpkin
	name = "blumpkin donut"
	desc = "Отлично сочетается с кружкой успокаивающего коктейля «Пьяный блампкин»."
	icon_state = "donut_blue"
	bonus_reagents = list(/datum/reagent/consumable/blumpkinjuice = 3, /datum/reagent/consumable/sprinkles = 1)
	tastes = list("donut" = 2, "blumpkin" = 1)
	is_decorated = TRUE
	filling_color = "#2788C4"

/obj/item/reagent_containers/food/snacks/donut/bungo
	name = "bungo donut"
	desc = "Отлично сочетается со стеклянной банкой коктейля «Восторг хиппи»."
	icon_state = "donut_yellow"
	bonus_reagents = list(/datum/reagent/consumable/bungojuice = 3, /datum/reagent/consumable/sprinkles = 1)
	tastes = list("donut" = 3, "tropical sweetness" = 1)
	is_decorated = TRUE
	filling_color = "#DEC128"

/obj/item/reagent_containers/food/snacks/donut/matcha
	name = "matcha donut"
	desc = "Прекрасно сочетается с чашкой чая."
	icon_state = "donut_olive"
	bonus_reagents = list(/datum/reagent/toxin/teapowder = 3, /datum/reagent/consumable/sprinkles = 1)
	tastes = list("donut" = 3, "matcha" = 1)
	is_decorated = TRUE
	filling_color = "#879630"

/obj/item/reagent_containers/food/snacks/donut/laugh
	name = "sweet pea donut"
	desc = "Прекрасно сочетается с бокалом Бастион Бурбон!"
	icon_state = "donut_laugh"
	bonus_reagents = list(/datum/reagent/consumable/laughter = 3)
	tastes = list("donut" = 3, "fizzy tutti frutti" = 1,)
	is_decorated = TRUE
	filling_color = "#803280"

//////////////////////JELLY DONUTS/////////////////////////

/obj/item/reagent_containers/food/snacks/donut/jelly
	name = "jelly donut"
	desc = "Что, завидно?"
	icon_state = "jelly"
	decorated_icon = "jelly_homer"
	bonus_reagents = list(/datum/reagent/consumable/sugar = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	extra_reagent = /datum/reagent/consumable/berryjuice
	tastes = list("jelly" = 1, "donut" = 3)
	foodtype = JUNKFOOD | GRAIN | FRIED | FRUIT | SUGAR | BREAKFAST

// Jelly donuts don't have holes, but look the same on the outside
/obj/item/reagent_containers/food/snacks/donut/jelly/in_box_sprite()
	return "[replacetext(icon_state, "jelly", "donut")]_inbox"

/obj/item/reagent_containers/food/snacks/donut/jelly/Initialize(mapload)
	. = ..()
	if(extra_reagent)
		reagents.add_reagent(extra_reagent, 3)

/obj/item/reagent_containers/food/snacks/donut/jelly/plain //use this ingame to avoid inheritance related crafting issues.

/obj/item/reagent_containers/food/snacks/donut/jelly/berry
	name = "pink jelly donut"
	desc = "Прекрасно сочетается с соевым латте."
	icon_state = "jelly_pink"
	bonus_reagents = list(/datum/reagent/consumable/berryjuice = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/nutriment/vitamin = 1) //Extra sprinkles to reward frosting.
	filling_color = "#E57d9A"
	decorated_icon = "jelly_homer"

/obj/item/reagent_containers/food/snacks/donut/jelly/trumpet
	name = "spaceman's jelly donut"
	desc = "Прекрасно сочетается с холодным стаканом малка."
	icon_state = "jelly_purple"
	bonus_reagents = list(/datum/reagent/medicine/polypyr = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("jelly" = 1, "donut" = 3, "violets" = 1)
	is_decorated = TRUE
	filling_color = "#8739BF"

/obj/item/reagent_containers/food/snacks/donut/jelly/apple
	name = "apple jelly donut"
	desc = "Прекрасно сочетается с шнапсом с корицей."
	icon_state = "jelly_green"
	bonus_reagents = list(/datum/reagent/consumable/applejuice = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("jelly" = 1, "donut" = 3, "green apples" = 1)
	is_decorated = TRUE
	filling_color = "#6ABE30"

/obj/item/reagent_containers/food/snacks/donut/jelly/caramel
	name = "caramel jelly donut"
	desc = "Прекрасно сочетается с кружкой горячего какао."
	icon_state = "jelly_beige"
	bonus_reagents = list(/datum/reagent/consumable/caramel = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("jelly" = 1, "donut" = 3, "buttery sweetness" = 1)
	is_decorated = TRUE
	filling_color = "#D4AD5B"

/obj/item/reagent_containers/food/snacks/donut/jelly/choco
	name = "chocolate jelly donut"
	desc = "Прекрасно сочетается со стаканом теплого молока."
	icon_state = "jelly_choco"
	bonus_reagents = list(/datum/reagent/consumable/hot_coco = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/nutriment/vitamin = 1) //the coco reagent is just bitter.
	tastes = list("jelly" = 1, "donut" = 4, "bitterness" = 1)
	decorated_icon = "jelly_choco_sprinkles"
	filling_color = "#4F230D"

/obj/item/reagent_containers/food/snacks/donut/jelly/blumpkin
	name = "blumpkin jelly donut"
	desc = "Отлично сочетается с кружкой успокаивающего коктейля «Пьяный блампкин»."
	icon_state = "jelly_blue"
	bonus_reagents = list(/datum/reagent/consumable/blumpkinjuice = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("jelly" = 1, "donut" = 2, "blumpkin" = 1)
	is_decorated = TRUE
	filling_color = "#2788C4"

/obj/item/reagent_containers/food/snacks/donut/jelly/bungo
	name = "bungo jelly donut"
	desc = "Отлично сочетается со стеклянной банкой коктейля «Восторг хиппи»."
	icon_state = "jelly_yellow"
	bonus_reagents = list(/datum/reagent/consumable/bungojuice = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("jelly" = 1, "donut" = 3, "tropical sweetness" = 1)
	is_decorated = TRUE
	filling_color = "#DEC128"

/obj/item/reagent_containers/food/snacks/donut/jelly/matcha
	name = "matcha jelly donut"
	desc = "Прекрасно сочетается с чашкой чая."
	icon_state = "jelly_olive"
	bonus_reagents = list(/datum/reagent/toxin/teapowder = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("jelly" = 1, "donut" = 3, "matcha" = 1)
	is_decorated = TRUE
	filling_color = "#879630"

/obj/item/reagent_containers/food/snacks/donut/jelly/laugh
	name = "sweet pea jelly donut"
	desc = "Прекрасно сочетается с бокалом Бастион Бурбон!"
	icon_state = "jelly_laugh"
	bonus_reagents = list(/datum/reagent/consumable/laughter = 3)
	tastes = list("jelly" = 3, "donut" = 1, "fizzy tutti frutti" = 1)
	is_decorated = TRUE
	filling_color = "#803280"

//////////////////////////SLIME DONUTS/////////////////////////

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly
	name = "jelly donut"
	desc = "Что, завидно?"
	icon_state = "jelly"
	extra_reagent = /datum/reagent/toxin/slimejelly
	foodtype = JUNKFOOD | GRAIN | FRIED | TOXIC | SUGAR | BREAKFAST

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/plain

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/berry
	name = "pink jelly donut"
	desc = "Прекрасно сочетается с соевым латте."
	icon_state = "jelly_pink"
	bonus_reagents = list(/datum/reagent/consumable/berryjuice = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/nutriment/vitamin = 1) //Extra sprinkles to reward frosting
	filling_color = "#E57d9A"

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/trumpet
	name = "spaceman's jelly donut"
	desc = "Прекрасно сочетается с холодным стаканом малка."
	icon_state = "jelly_purple"
	bonus_reagents = list(/datum/reagent/medicine/polypyr = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("jelly" = 1, "donut" = 3, "violets" = 1)
	is_decorated = TRUE
	filling_color = "#8739BF"

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/apple
	name = "apple jelly donut"
	desc = "Прекрасно сочетается с шнапсом с корицей."
	icon_state = "jelly_green"
	bonus_reagents = list(/datum/reagent/consumable/applejuice = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("jelly" = 1, "donut" = 3, "green apples" = 1)
	is_decorated = TRUE
	filling_color = "#6ABE30"

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/caramel
	name = "caramel jelly donut"
	desc = "Прекрасно сочетается с кружкой горячего какао."
	icon_state = "jelly_beige"
	bonus_reagents = list(/datum/reagent/consumable/caramel = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("jelly" = 1, "donut" = 3, "buttery sweetness" = 1)
	is_decorated = TRUE
	filling_color = "#D4AD5B"

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/choco
	name = "chocolate jelly donut"
	desc = "Прекрасно сочетается со стаканом теплого молока."
	icon_state = "jelly_choc"
	bonus_reagents = list(/datum/reagent/consumable/hot_coco = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/nutriment/vitamin = 1) //the coco reagent is just bitter.
	tastes = list("jelly" = 1, "donut" = 4, "bitterness" = 1)
	decorated_icon = "jelly_choc_sprinkles"
	filling_color = "#4F230D"

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/blumpkin
	name = "blumpkin jelly donut"
	desc = "Отлично сочетается с кружкой успокаивающего коктейля «Пьяный блампкин»."
	icon_state = "jelly_blue"
	bonus_reagents = list(/datum/reagent/consumable/blumpkinjuice = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("jelly" = 1, "donut" = 2, "blumpkin" = 1)
	is_decorated = TRUE
	filling_color = "#2788C4"

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/bungo
	name = "bungo jelly donut"
	desc = "Отлично сочетается со стеклянной банкой коктейля «Восторг хиппи»."
	icon_state = "jelly_yellow"
	bonus_reagents = list(/datum/reagent/consumable/bungojuice = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("jelly" = 1, "donut" = 3, "tropical sweetness" = 1)
	is_decorated = TRUE
	filling_color = "#DEC128"

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/matcha
	name = "matcha jelly donut"
	desc = "Прекрасно сочетается с чашкой чая."
	icon_state = "jelly_olive"
	bonus_reagents = list(/datum/reagent/toxin/teapowder = 3, /datum/reagent/consumable/sprinkles = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("jelly" = 1, "donut" = 3, "matcha" = 1)
	is_decorated = TRUE
	filling_color = "#879630"

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/laugh
	name = "sweet pea jelly donut"
	desc = "Прекрасно сочетается с бокалом Бастион Бурбон!"
	icon_state = "jelly_laugh"
	bonus_reagents = list(/datum/reagent/consumable/laughter = 3)
	tastes = list("jelly" = 3, "donut" = 1, "fizzy tutti frutti" = 1)
	is_decorated = TRUE
	filling_color = "#803280"

/obj/item/reagent_containers/food/snacks/donut/glaze
	name = "glazed donut"
	desc = "Пончик, глазированный сахаром."
	icon_state = "donut_glaze"
	bitesize = 10
	bonus_reagents = list(/datum/reagent/consumable/sugar = 3)
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 8)
	filling_color = "#FFFFFF"
	tastes = list("donut" = 1, "salt" = 3)
	foodtype = JUNKFOOD | GRAIN | FRIED | SUGAR

////////////////////////////////////////////MUFFINS////////////////////////////////////////////

/obj/item/reagent_containers/food/snacks/muffin
	name = "muffin"
	desc = "Вкусный и нежный тортик."
	icon_state = "muffin"
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	filling_color = "#F4A460"
	tastes = list("muffin" = 1)
	foodtype = GRAIN | SUGAR | BREAKFAST

/obj/item/reagent_containers/food/snacks/muffin/berry
	name = "berry muffin"
	icon_state = "berrymuffin"
	desc = "Вкусный и нежный пирог с ягодами."
	tastes = list("muffin" = 3, "berry" = 1)
	foodtype = GRAIN | FRUIT | SUGAR | BREAKFAST

/obj/item/reagent_containers/food/snacks/muffin/booberry
	name = "booberry muffin"
	icon_state = "berrymuffin"
	alpha = 125
	desc = "Мой желудок — кладбище! Ни одно живое существо не сможет утолить мою кровожадность!"
	tastes = list("muffin" = 3, "spookiness" = 1)
	foodtype = GRAIN | FRUIT | SUGAR | BREAKFAST

/obj/item/reagent_containers/food/snacks/muffin/poppy
	name = "poppy muffin"
	icon_state = "poppymuffin"
	desc = "Классический лимонно-маковый маффин. Не употреблять перед тестированием на наркотики."
	tastes = list("muffin" = 3, "lemon" = 1, "seeds" = 1)
	foodtype = GRAIN | SUGAR | BREAKFAST

/obj/item/reagent_containers/food/snacks/chawanmushi
	name = "chawanmushi"
	desc = "Легендарный яичный заварной крем, который превращает врагов в друзей. Наверное, слишком горячий для кошки."
	icon_state = "chawanmushi"
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	filling_color = "#FFE4E1"
	tastes = list("custard" = 1)
	foodtype = GRAIN | MEAT | VEGETABLES

////////////////////////////////////////////WAFFLES////////////////////////////////////////////

/obj/item/reagent_containers/food/snacks/waffles
	name = "waffles"
	desc = "Ммм, вафли."
	icon_state = "waffles"
	trash = /obj/item/trash/waffles
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#D2691E"
	tastes = list("waffles" = 1)
	foodtype = GRAIN | SUGAR | BREAKFAST

/obj/item/reagent_containers/food/snacks/soylentgreen
	name = "\improper Soylent Green"
	desc = "Не из людей. Честно." //Totally people.
	icon_state = "soylent_green"
	trash = /obj/item/trash/waffles
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#9ACD32"
	tastes = list("waffles" = 7, "people" = 1)
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/soylenviridians
	name = "\improper Soylent Virdians"
	desc = "Не из людей. Честно." //Actually honest for once.
	icon_state = "soylent_yellow"
	trash = /obj/item/trash/waffles
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#9ACD32"
	tastes = list("waffles" = 7, "the colour green" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/rofflewaffles
	name = "roffle waffles"
	desc = "Вафли от Roffle. Ко."
	icon_state = "rofflewaffles"
	trash = /obj/item/trash/waffles
	bitesize = 4
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/drug/mushroomhallucinogen = 2, /datum/reagent/consumable/nutriment/vitamin = 2)
	filling_color = "#00BFFF"
	tastes = list("waffle" = 1, "mushrooms" = 1)
	foodtype = GRAIN | VEGETABLES | SUGAR | BREAKFAST

////////////////////////////////////////////OTHER////////////////////////////////////////////

/obj/item/reagent_containers/food/snacks/cookie
	name = "cookie"
	desc = "ПЕЧЕНЬЕ!!!"
	icon_state = "COOKIE!!!"
	bitesize = 1
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 1)
	filling_color = "#F0E68C"
	tastes = list("cookie" = 1)
	foodtype = GRAIN | SUGAR
	dunkable = TRUE

/obj/item/reagent_containers/food/snacks/dogtreat
	name = "dog treat"
	desc = "Это Скуби-снэк. Верно?"
	icon_state = "dogtreat"
	bitesize = 1
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 1)
	filling_color = "#635444"
	tastes = list("meat" = 1, "dough" = 1)
	foodtype = GRAIN | MEAT

/obj/item/reagent_containers/food/snacks/donkpocket
	name = "\improper Donk-pocket"
	desc = "Любимая еда бывалого предателя."
	icon_state = "donkpocket"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	cooked_type = /obj/item/reagent_containers/food/snacks/donkpocket/warm
	filling_color = "#CD853F"
	tastes = list("meat" = 2, "dough" = 2, "laziness" = 1)
	foodtype = GRAIN
	var/list/cached_reagents_amount
	var/previous_typepath

/obj/item/reagent_containers/food/snacks/donkpocket/proc/cool_down()
	if(!previous_typepath) //This shouldn't happen.
		qdel(src)
		return
	var/spoiled = FALSE
	for(var/R in cached_reagents_amount)
		var/amount = cached_reagents_amount[R]
		if(reagents.get_reagent_amount(R) < amount)
			spoiled = TRUE
		reagents.remove_reagent(R, amount) //no reagent duping please.
	var/obj/item/reagent_containers/food/snacks/donkpocket/D = new previous_typepath(drop_location())
	D.create_reagents(D.volume, reagent_flags, reagent_value)
	reagents.trans_to(D, reagents.total_volume)
	if(spoiled)
		D.cooked_type = null
		D.desc += " Этот остыл и стал мягким, совершенно непригодным для приготовления пищи."
	qdel(src)

/obj/item/reagent_containers/food/snacks/donkpocket/warm
	name = "warm Donk-pocket"
	desc = "Горячая еда для опытного предателя."
	bonus_reagents = list(/datum/reagent/medicine/omnizine = 3)
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/medicine/omnizine = 3)
	cooked_type = null
	tastes = list("meat" = 2, "dough" = 2, "laziness" = 1)
	foodtype = GRAIN | ANTITOXIC

/obj/item/reagent_containers/food/snacks/donkpocket/warm/on_microwave_cooked(datum/source, atom/source_item, cooking_efficiency = 1)
	. = ..()
	for(var/R in bonus_reagents)
		LAZYSET(cached_reagents_amount, R, reagents.get_reagent_amount(R))
	previous_typepath = source_item.type
	addtimer(CALLBACK(src, PROC_REF(cool_down)), 7 MINUTES) //canonically they reverted back to normal after 7 minutes.

/obj/item/reagent_containers/food/snacks/donkpocket/warm/examine(mob/user)
	. = ..()
	if(!cooked_type && !previous_typepath) //maploaded cooked donk pockets won't cool down anyway.
		. += span_info("This one will stay warm for a long time, great.")

/obj/item/reagent_containers/food/snacks/dankpocket
	name = "\improper Dank-pocket"
	desc = "Еда, которую выбирают опытные ботаники."
	icon_state = "dankpocket"
	list_reagents = list(/datum/reagent/toxin/lipolicide = 3, /datum/reagent/drug/space_drugs = 3, /datum/reagent/consumable/nutriment = 4)
	filling_color = "#00FF00"
	tastes = list("meat" = 2, "dough" = 2)
	foodtype = GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/fortunecookie
	name = "fortune cookie"
	desc = "Настоящее пророчество в каждом печенье!"
	icon_state = "fortune_cookie"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 3)
	filling_color = "#F4A460"
	tastes = list("cookie" = 1)
	foodtype = GRAIN | SUGAR

/obj/item/reagent_containers/food/snacks/poppypretzel
	name = "poppy pretzel"
	desc = "Всё перепутано!"
	icon_state = "poppypretzel"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	filling_color = "#F0E68C"
	tastes = list("pretzel" = 1)
	foodtype = GRAIN | SUGAR

/obj/item/reagent_containers/food/snacks/plumphelmetbiscuit
	name = "plump helmet biscuit"
	desc = "Это превосходно приготовленное печенье из толстошлемника. В состав входят исключительно мелко нарезанный толстошлемник и хорошо смолотая мука из дварфийской пшеницы."
	icon_state = "phelmbiscuit"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	filling_color = "#F0E68C"
	tastes = list("mushroom" = 1, "biscuit" = 1)
	foodtype = GRAIN | VEGETABLES

/obj/item/reagent_containers/food/snacks/plumphelmetbiscuit/Initialize(mapload)
	var/fey = prob(10)
	if(fey)
		name = "exceptional plump helmet biscuit"
		desc = "Микроволновку охватило странное вдохновение! Она приготовила исключительное печенье из толстошлемника!"
		bonus_reagents = list(/datum/reagent/medicine/omnizine = 5, /datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
		foodtype += ANTITOXIC
	. = ..()
	if(fey)
		reagents.add_reagent(/datum/reagent/medicine/omnizine, 5)
		foodtype += ANTITOXIC

/obj/item/reagent_containers/food/snacks/cracker
	name = "cracker"
	desc = "Это соленый крекер."
	icon_state = "cracker"
	bitesize = 1
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 1)
	filling_color = "#F0E68C"
	tastes = list("cracker" = 1)
	foodtype = GRAIN

/obj/item/reagent_containers/food/snacks/hotdog
	name = "hotdog"
	desc = "Свежий длиннющий хот-дог, который так и просится в рот."
	icon_state = "hotdog"
	bitesize = 3
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 3)
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/ketchup = 3, /datum/reagent/consumable/nutriment/vitamin = 3)
	filling_color = "#8B0000"
	tastes = list("bun" = 3, "meat" = 2)
	foodtype = GRAIN | MEAT | VEGETABLES

/obj/item/reagent_containers/food/snacks/meatbun
	name = "meat bun"
	desc = "Имеет потенциал не быть Собакой."
	icon_state = "meatbun"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 2)
	filling_color = "#8B0000"
	tastes = list("bun" = 3, "meat" = 2)
	foodtype = GRAIN | MEAT | VEGETABLES

/obj/item/reagent_containers/food/snacks/khachapuri
	name = "khachapuri"
	desc = "Хлеб с яйцом и сыром?"
	icon_state = "khachapuri"
	list_reagents = list(/datum/reagent/consumable/nutriment = 12, /datum/reagent/consumable/nutriment/vitamin = 2)
	filling_color = "#FFFF4D"
	tastes = list("bread" = 1, "egg" = 1, "cheese" = 1)
	foodtype = GRAIN | MEAT | DAIRY

/obj/item/reagent_containers/food/snacks/sugarcookie
	name = "sugar cookie"
	desc = "Точно так же, как готовила твоя младшая сестра."
	icon_state = "sugarcookie"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/sugar = 3)
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 3)
	filling_color = "#CD853F"
	tastes = list("sweetness" = 1)
	foodtype = GRAIN | JUNKFOOD | SUGAR
	dunkable = TRUE

/obj/item/reagent_containers/food/snacks/chococornet
	name = "chocolate cornet"
	desc = "С какой стороны голова: толстый конец или тонкий?"
	icon_state = "chococornet"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#FFE4C4"
	tastes = list("biscuit" = 3, "chocolate" = 1)
	foodtype = GRAIN | JUNKFOOD

/obj/item/reagent_containers/food/snacks/oatmealcookie
	name = "oatmeal cookie"
	desc = "Лучшее из печенья и овсянки."
	icon_state = "oatmealcookie"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#D2691E"
	tastes = list("cookie" = 2, "oat" = 1)
	foodtype = GRAIN
	dunkable = TRUE

/obj/item/reagent_containers/food/snacks/raisincookie
	name = "raisin cookie"
	desc = "Зачем класть изюм в печенье?"
	icon_state = "raisincookie"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#F0E68C"
	tastes = list("cookie" = 1, "raisins" = 1)
	foodtype = GRAIN | FRUIT
	dunkable = TRUE

/obj/item/reagent_containers/food/snacks/cherrycupcake
	name = "cherry cupcake"
	desc = "Нежный кекс с кусочками вишни."
	icon_state = "cherrycupcake"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#F0E68C"
	tastes = list("cake" = 3, "cherry" = 1)
	foodtype = GRAIN | FRUIT | SUGAR

/obj/item/reagent_containers/food/snacks/bluecherrycupcake
	name = "blue cherry cupcake"
	desc = "Голубые вишни внутри вкусного кекса."
	icon_state = "bluecherrycupcake"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 3)
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#F0E68C"
	tastes = list("cake" = 3, "blue cherry" = 1)
	foodtype = GRAIN | FRUIT | SUGAR

/obj/item/reagent_containers/food/snacks/strawberrycupcake
	name = "strawberry cupcake"
	desc = "Клубника внутри вкусного кекса."
	icon_state = "strawberrycupcake"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 3)
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#F0E68C"
	tastes = list("cake" = 2, "strawberry" = 1)
	foodtype = GRAIN | FRUIT | SUGAR

/obj/item/reagent_containers/food/snacks/honeybun
	name = "honey bun"
	desc = "Булочка из липкого теста, глазированная медом."
	icon_state = "honeybun"
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/honey = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/honey = 5)
	filling_color = "#F2CE91"
	tastes = list("pastry" = 1, "sweetness" = 1)
	foodtype = GRAIN | SUGAR

#define PANCAKE_MAX_STACK 10

/obj/item/reagent_containers/food/snacks/pancakes
	name = "pancake"
	desc = "Пышный блинчик. Более мягкий и во всём лучший родственник вафли."
	icon_state = "pancakes_1"
	item_state = "pancakes"
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 1)
	filling_color = "#D2691E"
	tastes = list("pancakes" = 1)
	foodtype = GRAIN | SUGAR | BREAKFAST

/obj/item/reagent_containers/food/snacks/pancakes/blueberry
	name = "blueberry pancake"
	desc = "Пышный и вкусный черничный блинчик."
	icon_state = "bbpancakes_1"
	item_state = "bbpancakes"
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("pancakes" = 1, "blueberries" = 1)

/obj/item/reagent_containers/food/snacks/pancakes/chocolatechip
	name = "chocolate chip pancake"
	desc = "Пышный и вкусный блинчик с шоколадной крошкой."
	icon_state = "ccpancakes_1"
	item_state = "ccpancakes"
	bonus_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 2)
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("pancakes" = 1, "chocolate" = 1)

/obj/item/reagent_containers/food/snacks/pancakes/Initialize(mapload)
	. = ..()
	update_icon()

/obj/item/reagent_containers/food/snacks/pancakes/update_icon()
	if(contents.len)
		name = "stack of pancakes"
	else
		name = initial(name)
	if(contents.len < LAZYLEN(overlays))
		overlays-=overlays[overlays.len]

/obj/item/reagent_containers/food/snacks/pancakes/examine(mob/user)
	var/ingredients_listed = ""
	var/pancakeCount = contents.len
	switch(pancakeCount)
		if(0)
			desc = initial(desc)
		if(1 to 2)
			desc = "Стопка пышных блинов."
		if(3 to 6)
			desc = "Толстая стопка пышных блинов!"
		if(7 to 9)
			desc = "Грандиозная башенка из пышных и вкусных блинов!"
		if(PANCAKE_MAX_STACK to INFINITY)
			desc = "Массивный шпиль из пышных и вкусных блинов. Кажется, он может перевернуться!"
	var/originalBites = bitecount
	if (pancakeCount)
		var/obj/item/reagent_containers/food/snacks/S = contents[pancakeCount]
		bitecount = S.bitecount
	. = ..()
	if (pancakeCount)
		for(var/obj/item/reagent_containers/food/snacks/pancakes/ING in contents)
			ingredients_listed += "[ING.name], "
		. += "It contains [contents.len?"[ingredients_listed]":"no ingredient, "]on top of a [initial(name)]."
	bitecount = originalBites

/obj/item/reagent_containers/food/snacks/pancakes/attackby(obj/item/I, mob/living/user, params)
	if(istype(I, /obj/item/reagent_containers/food/snacks/pancakes/))
		var/obj/item/reagent_containers/food/snacks/pancakes/P = I
		if((contents.len >= PANCAKE_MAX_STACK) || ((P.contents.len + contents.len) > PANCAKE_MAX_STACK) || (reagents.total_volume >= volume))
			to_chat(user, "<span class='warning'>You can't add that many pancakes to [src]!</span>")
		else
			if(!user.transferItemToLoc(I, src))
				return
			to_chat(user, "<span class='notice'>You add the [I] to the [name].</span>")
			P.name = initial(P.name)
			contents += P
			update_snack_overlays(P)
			if (P.contents.len)
				for(var/V in P.contents)
					P = V
					P.name = initial(P.name)
					contents += P
					update_snack_overlays(P)
			P = I
			clearlist(P.contents)
		return
	else if(contents.len)
		var/obj/O = contents[contents.len]
		return O.attackby(I, user, params)
	..()

/obj/item/reagent_containers/food/snacks/pancakes/update_snack_overlays(obj/item/reagent_containers/food/snacks/P)
	var/mutable_appearance/pancake = mutable_appearance(icon, "[P.item_state]_[rand(1,3)]")
	pancake.pixel_x = rand(-1,1)
	pancake.pixel_y = 3 * contents.len - 1
	add_overlay(pancake)
	update_icon()

/obj/item/reagent_containers/food/snacks/pancakes/attack(mob/M, mob/user, def_zone, stacked = TRUE)
	if(user.a_intent == INTENT_HARM || !contents.len || !stacked)
		return ..()
	var/obj/item/O = contents[contents.len]
	. = O.attack(M, user, def_zone, FALSE)
	update_icon()

#undef PANCAKE_MAX_STACK

/obj/item/reagent_containers/food/snacks/pawcookie_raw
	name = "Raw paw form"
	desc = "Заготовка из теста в форме лапки. Нужно разогреть."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "rawpaw"
	cooked_type = /obj/item/reagent_containers/food/snacks/pawcookie
	list_reagents = list(/datum/reagent/consumable/nutriment = 3)
	tastes = list("cookie" = 1)
	foodtype = GRAIN | DAIRY

/obj/item/reagent_containers/food/snacks/pawcookie
	name = "PawCookie"
	desc = "Печенька с отпечатком лапки."
	icon = 'icons/obj/food/pawcookie.dmi'
	icon_state = "paw14"
	tastes = list("cookie" = 1)
	bonus_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/sugar = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 3)
	bitesize = 3
	foodtype = GRAIN | SUGAR

/obj/item/reagent_containers/food/snacks/pawcookie/Initialize()
	..()
	icon_state = pick("paw1", "paw2", "paw3", "paw4", "paw5", "paw6", "paw7", "paw8", "paw9", "paw10", "paw11", "paw12", "paw13", "paw14")

/obj/item/reagent_containers/food/snacks/pawgold
	name = "Golden paw"
	desc = "Блестящая лапка! Сытнее обычной."
	icon = 'icons/obj/food/food.dmi'
	icon_state = "pawg"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10)
	tastes = list("cookie" = 1)
	bitesize = 6
	foodtype = GRAIN | SUGAR

GLOBAL_LIST_INIT(paw_eater_progress, list()) 

/obj/item/reagent_containers/food/snacks/pawcookie/On_Consume(mob/living/user)
	. = ..()
	if(!user?.client)
		return
	var/state_index = text2num(copytext(icon_state, 4))
	var/needed = 7
	var/key = user.client.ckey
	var/list/eaten = GLOB.paw_eater_progress[key]
	if(!eaten)
		eaten = list()
		GLOB.paw_eater_progress[key] = eaten
	if(!(state_index in eaten))
		eaten |= state_index
		if(eaten.len == needed)
			user.client.increment_progress("achievement_pawlicker", 1)
			to_chat(user, span_warning("Ты съел половину от всех видов, но как можно остановиться?"))
			user.client.give_award(/datum/award/achievement/misc/pawlicker, user)
			var/obj/item/reagent_containers/food/snacks/pawgold/gold = new(get_turf(user))
			gold.pixel_x = rand(-6, 6)
			gold.pixel_y = 20
			animate(gold, pixel_y = 0, time = 20, easing = BOUNCE_EASING)
			playsound(gold, 'sound/effects/magic.ogg', 50, TRUE)
			addtimer(CALLBACK(user, TYPE_PROC_REF(/mob, emote), "yummers"), 1.5 SECONDS)
