/obj/item/reagent_containers/food/snacks/jellybean
	name = "jelly bean"
	desc = "Довольно крупные, красочные бобы, наполненные сахаром."
	icon_state = "bean_template"
	icon = 'modular_splurt/icons/obj/food/food.dmi'
	bitesize = 4
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/sugar = 3)
	junkiness = 25
	filling_color = "#D2691E"
	tastes = list("candy" = 1)
	foodtype = JUNKFOOD | SUGAR
	var/list/possible_colors = list(
		"orange" = "#FF7B00",
		"black" = "#000000",
		"white" = "#FFFFFF",
		"yellow" = "#FFFF00",
		"purple" = "#822BFF",
		"green" = "#32CD32",
		"red" = "#FF0000",
		"blue" = "#0000FF",
		"capuccino" = "#663300",
		"plum" = "#00A2FF",
		"strawck" = "#ff88ff",
		"metallic" = "#454545",
		"crocin" = "#FF2BFF",
		"turd" = "#663300",
		"jizz" = "#FFFFFF",
		"margarita" = "#00aa00",
		"coconut" = "#CBB1CA",
		"raspberry" = "#7c1f1e",
		"blackberry" = "#3d1774",
		"cottonc" = "#D59998",
		"carmcorn" = "#FBFF23",
		"creamsoda" = "#b2b2b2",
		"watermelon" = "#008000",
		"melon" = "e0d12b",
		"chocop" = "#663300",
		"tutti" = "#FFFFFF",
		"scinnamon" = "#E4005B",
		"tmallow" = "#b2b2b2"
		)
	var/chosen_color

/obj/item/reagent_containers/food/snacks/jellybean/Initialize(mapload)
	if(!chosen_color)
		chosen_color = pick(possible_colors)
		switch(chosen_color)
			if("orange")
				tastes = list("orange" = 1)
			if("white", "jizz")
				tastes = list("marshmallow" = 1)
			if("yellow")
				tastes = list(pick("lime", "pineapple", "banana") = 1)
			if("purple")
				tastes = list("grape" = 1)
			if("green", "margarita")
				tastes = list(pick("kiwi", "lemon") = 1)
			if("red")
				tastes = list(pick("apple", "cherry") = 1)
			if("capuccino")
				tastes = list("capuccino" = 1)
			if("crocin", "strawck")
				tastes = list("strawberry" = 1)
			if("turd", "chocop")
				tastes = list("chocolate" = 1)
			if("coconut")
				tastes = list("coconut" = 1)
			if("raspberry")
				tastes = list("raspberry" = 1)
			if("blackberry")
				tastes = list("blackberry" = 1)
			if("cottonc", "plum")
				tastes = list("cotton candy" = 1)
			if("carmcorn")
				tastes = list("corn" = 1)
			if("creamsoda")
				tastes = list("cream soda" = 1)
			if("watermelon")
				tastes = list("watermelon" = 1)
			// BLUEMOON ADD START || melon
			if("watermelon")
				tastes = list("melon" = 1)
			// BLUEMOON ADD END
			if("tutti")
				tastes = list("fruits" = 1)
			if("scinnamon")
				tastes = list("cinnamon" = 1)
			if("tmallow")
				tastes = list("cinnamon" = 1, "marshmallow" = 1)
			else
				tastes = tastes
	. = ..()
	icon_state = replacetext(icon_state, "template", chosen_color)
	filling_color = possible_colors[chosen_color]

/obj/item/reagent_containers/food/snacks/jellybean/lewd
	desc = "Довольно крупная, красочная фасоль, полная сахара... или нет...?"

/obj/item/reagent_containers/food/snacks/jellybean/lewd/Initialize(mapload)
	if(!prob(50))
		return ..()

	chosen_color = pick(possible_colors)
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	switch(chosen_color)
		if("white", "jizz", "tutti", "coconut")
			tastes = list("semen" = 1)
			list_reagents = list(/datum/reagent/consumable/nutriment = 1, pick(/datum/reagent/consumable/semen, /datum/reagent/consumable/semen/femcum) = 3)
		if("black", "metallic", "creamsoda", "tmallow")
			tastes = list("dogborg balls" = 1)
			list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/sodiumchloride = 3)
		if("orange", "yellow", "carmcorn")
			tastes = list(pick("piss", "smegma") = 1)
		if("purple", "blackberry")
			list_reagents = list(/datum/reagent/consumable/ethanol/lean = 4)
		if("green", "margarita", "watermelon", "melon") // BLUEMOON EDIT || melon
			tastes = list(pick("sweat", "armpit", "feet") = 1)
			list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/sodiumchloride = 3)
		if("red", "raspberry", "scinnamon")
			list_reagents = list(/datum/reagent/blood = 4)
		if("capuccino", "turd", "chocop")
			tastes = list(pick("shit", "shart", "fart") = 1)
		if("crocin", "strawck")
			list_reagents = list(/datum/reagent/drug/aphrodisiacplus = 4)
		else
			tastes = list("musk" = 1)
			list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/sodiumchloride = 3)
	. = ..()

/obj/item/storage/fancy/jellybean_bowl
	name = "jelly bean bowl"
	desc = "Там написано \"возьми три\""
	icon = 'modular_splurt/icons/obj/food/food.dmi'
	icon_state = "bowl_beans"
	icon_type = "jelly bean"
	spawn_type = /obj/item/reagent_containers/food/snacks/jellybean

/obj/item/storage/fancy/jellybean_bowl/attack_self(mob/user)
	if(contents.len > 0)
		return
	fancy_open = !fancy_open
	if(!fancy_open)
		var/obj/item/stack/sheet/cardboard/cardboard = new /obj/item/stack/sheet/cardboard(user.drop_location())
		to_chat(user, span_notice("Складываю коробку из-под желейных бобов в картон."))
		user.put_in_active_hand(cardboard)
		qdel(src)
		return
	update_icon()

/obj/item/storage/fancy/jellybean_bowl/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_items = 10
	STR.can_hold = typecacheof(list(/obj/item/reagent_containers/food/snacks/jellybean))
	STR.rustle_sound = FALSE

/obj/item/storage/fancy/jellybean_bowl/update_icon_state()
	if(fancy_open)
		var/stage
		switch(contents.len)
			if(8 to 9)
				stage = 3
			if(4 to 7)
				stage = 2
			if(1 to 3)
				stage = 1
			if(0)
				stage = 0
			else
				stage = 4
		icon_state = "bowl_beans_[stage]"
	else
		icon_state = "bowl_beans"

/obj/item/storage/fancy/jellybean_bowl/Exited()
	. = ..()
	switch(contents.len)
		if(4 to 6)
			to_chat(usr, span_notice("You take another jelly bean. How disgusting..."))
		if(1 to 3)
			to_chat(usr, span_notice("You take another jelly bean. You feel like the scum of the earth."))
		if(0)
			to_chat(usr, span_notice("You took too much too fast. The jelly beans spill onto the floor."))
		else
			to_chat(usr, span_notice("You take a jelly bean from the bowl."))

/obj/item/storage/fancy/jellybean_bowl/examine(mob/user)
	. = ..()
	if(contents.len <= 0)
		. += "Look at what you've done."

/obj/item/storage/fancy/jellybean_pack
	name = "Mystery Beans"
	desc = "Полная пачка желейных конфет! Там написано, что вероятность найти конфету или... что-то еще составляет 50/50."
	icon = 'modular_splurt/icons/obj/food/food.dmi'
	icon_state = "bean_bag"
	icon_type = "jelly bean"
	spawn_type = /obj/item/reagent_containers/food/snacks/jellybean/lewd

/obj/item/storage/fancy/jellybean_pack/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_items = 27
	STR.can_hold = typecacheof(list(/obj/item/reagent_containers/food/snacks/jellybean/lewd))
	STR.rustle_sound = FALSE

/obj/item/storage/fancy/jellybean_pack/update_icon_state()
	if(fancy_open)
		icon_state = "bean_bagopen"
	else
		icon_state = "bean_bag"

/obj/item/reagent_containers/food/snacks/sfseeds
	name = "\improper Old Glory sunflower seeds"
	icon_state = "sfseeds"
	icon = 'modular_bluemoon/icons/obj/food/food.dmi'
	desc = "Семена подсолнечника, выращенные в стране свободной."
	trash = /obj/item/trash/sfseeds
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/sodiumchloride = 3)
	junkiness = 20
	filling_color = "##BCAAA4"
	tastes = list("americana" = 1)
	foodtype = JUNKFOOD
