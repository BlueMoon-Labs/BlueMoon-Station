#define ICECREAM_VANILLA 1
#define ICECREAM_CHOCOLATE 2
#define ICECREAM_STRAWBERRY 3
#define ICECREAM_PEACH 4
#define ICECREAM_GRAPE 5
#define ICECREAM_BLUE 6
#define ICECREAM_CUSTOM 7
#define CONE_WAFFLE 8
#define CONE_CHOC 9
#define ICECREAM_MAX_BATCH 5

/obj/machinery/icecream_vat
	name = "ice cream vat"
	desc = "Дин-алин-динь-дон. Получите мороженое, одобренное НаноТрейзен!"
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "icecream_vat"
	density = TRUE
	anchored = FALSE
	use_power = NO_POWER_USE
	layer = BELOW_OBJ_LAYER
	max_integrity = 300
	var/list/product_types = list()
	var/static/list/product_names = list("Ванильное", "Шоколадное", "Клубничное", "Персиковое", "Виноградное", "Синее", "Авторское", "Вафельный", "Шоколадный")
	var/dispense_flavour = ICECREAM_VANILLA
	var/flavour_name = "vanilla"
	var/obj/item/reagent_containers/beaker = null
	var/static/list/icecream_vat_reagents = list(
		/datum/reagent/consumable/milk = 6,
		/datum/reagent/consumable/flour = 6,
		/datum/reagent/consumable/sugar = 6,
		/datum/reagent/consumable/ice = 6,
		/datum/reagent/consumable/coco = 6,
		/datum/reagent/consumable/vanilla = 6,
		/datum/reagent/consumable/berryjuice = 6,
		/datum/reagent/consumable/ethanol/singulo = 6,
		/datum/reagent/consumable/peachjuice = 6,
		/datum/reagent/consumable/grapejuice = 6)
	var/custom_taste
	var/custom_color

/obj/machinery/icecream_vat/proc/get_ingredient_list(type)
	switch(type)
		if(ICECREAM_CHOCOLATE)
			return list(/datum/reagent/consumable/milk, /datum/reagent/consumable/ice, /datum/reagent/consumable/coco)
		if(ICECREAM_STRAWBERRY)
			return list(/datum/reagent/consumable/milk, /datum/reagent/consumable/ice, /datum/reagent/consumable/berryjuice)
		if(ICECREAM_CUSTOM)
			return list(/datum/reagent/consumable/milk, /datum/reagent/consumable/ice)
		if(ICECREAM_PEACH)
			return list(/datum/reagent/consumable/milk, /datum/reagent/consumable/ice, /datum/reagent/consumable/peachjuice)
		if(ICECREAM_GRAPE)
			return list(/datum/reagent/consumable/milk, /datum/reagent/consumable/ice, /datum/reagent/consumable/grapejuice)
		if(ICECREAM_BLUE)
			return list(/datum/reagent/consumable/milk, /datum/reagent/consumable/ice, /datum/reagent/consumable/ethanol/singulo)
		if(CONE_WAFFLE)
			return list(/datum/reagent/consumable/flour, /datum/reagent/consumable/sugar)
		if(CONE_CHOC)
			return list(/datum/reagent/consumable/flour, /datum/reagent/consumable/sugar, /datum/reagent/consumable/coco)
		else //ICECREAM_VANILLA
			return list(/datum/reagent/consumable/milk, /datum/reagent/consumable/ice, /datum/reagent/consumable/vanilla)


/obj/machinery/icecream_vat/proc/get_flavour_name(flavour_type)
	switch(flavour_type)
		if(ICECREAM_CHOCOLATE)
			return "chocolate"
		if(ICECREAM_STRAWBERRY)
			return "strawberry"
		if(ICECREAM_PEACH)
			return "peach"
		if(ICECREAM_GRAPE)
			return "grape"
		if(ICECREAM_BLUE)
			return "blue"
		if(ICECREAM_CUSTOM)
			return "custom"
		if(CONE_WAFFLE)
			return "waffle"
		if(CONE_CHOC)
			return "chocolate"
		else //ICECREAM_VANILLA
			return "vanilla"


/obj/machinery/icecream_vat/Initialize(mapload)
	. = ..()
	while(product_types.len < 9)
		product_types.Add(5)
	create_reagents(100, OPENCONTAINER | NO_REACT)
	for(var/reagent in icecream_vat_reagents)
		reagents.add_reagent(reagent, icecream_vat_reagents[reagent])

/obj/machinery/icecream_vat/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "IcecreamVat", "Чан для мороженого")
		ui.open()

/obj/machinery/icecream_vat/ui_data(mob/user)
	var/list/products = list()
	for(var/product in list(ICECREAM_VANILLA, ICECREAM_STRAWBERRY, ICECREAM_CHOCOLATE, ICECREAM_PEACH, ICECREAM_GRAPE, ICECREAM_BLUE, ICECREAM_CUSTOM, CONE_WAFFLE, CONE_CHOC))
		var/list/ingredients = list()
		var/available_batches = ICECREAM_MAX_BATCH
		for(var/ingredient in get_ingredient_list(product))
			var/datum/reagent/reagent = GLOB.chemical_reagents_list[ingredient]
			ingredients += reagent.name
			available_batches = min(available_batches, FLOOR(reagents.get_reagent_amount(ingredient) / 3, 1))
		if(product == ICECREAM_CUSTOM)
			ingredients += "ароматизатор по желанию"
		products += list(list(
			"id" = product,
			"name" = product_names[product],
			"is_cone" = product >= CONE_WAFFLE,
			"amount" = product_types[product],
			"ingredients" = jointext(ingredients, ", "),
			"available_batches" = available_batches,
		))
	var/list/vat_contents = list()
	for(var/datum/reagent/reagent in reagents.reagent_list)
		vat_contents += list(list("id" = REF(reagent), "name" = reagent.name, "volume" = reagent.volume))
	var/list/beaker_contents = list()
	if(beaker)
		for(var/datum/reagent/reagent in beaker.reagents.reagent_list)
			beaker_contents += list(list("id" = REF(reagent), "name" = reagent.name, "volume" = reagent.volume))
	return list(
		"products" = products,
		"selected" = dispense_flavour,
		"flavour" = product_names[dispense_flavour],
		"max_batch" = ICECREAM_MAX_BATCH,
		"custom_taste" = html_decode(custom_taste),
		"custom_color" = custom_color,
		"vat_contents" = vat_contents,
		"vat_volume" = reagents.total_volume,
		"vat_capacity" = reagents.maximum_volume,
		"beaker_loaded" = !!beaker,
		"beaker_contents" = beaker_contents,
		"beaker_volume" = beaker ? beaker.reagents.total_volume : 0,
		"beaker_capacity" = beaker ? beaker.reagents.maximum_volume : 0,
	)

/obj/machinery/icecream_vat/attackby(obj/item/O, mob/user, params)
	if(istype(O, /obj/item/reagent_containers/food/snacks/icecream))
		var/obj/item/reagent_containers/food/snacks/icecream/I = O
		if(!I.ice_creamed)
			if(product_types[dispense_flavour] > 0)
				visible_message("[icon2html(src, viewers(src))] <span class='info'>[user] scoops delicious [flavour_name] ice cream into [I].</span>")
				product_types[dispense_flavour] -= 1
				if(beaker && beaker.reagents.total_volume)
					I.add_ice_cream(flavour_name, beaker.reagents, custom_color, custom_taste)
				else
					I.add_ice_cream(flavour_name)
				if(I.reagents.total_volume < 10)
					I.reagents.add_reagent(/datum/reagent/consumable/sugar, 10 - I.reagents.total_volume)
				SStgui.update_uis(src)
			else
				to_chat(user, "<span class='warning'>There is not enough ice cream left!</span>")
		else
			to_chat(user, "<span class='notice'>[O] already has ice cream in it.</span>")
		return TRUE
	if(istype(O, /obj/item/reagent_containers) && !(O.item_flags & ABSTRACT) && O.is_open_container())
		. = TRUE //no afterattack
		var/obj/item/reagent_containers/B = O
		if(!user.transferItemToLoc(B, src))
			return
		replace_beaker(user, B)
		to_chat(user, "<span class='notice'>You add [B] to [src].</span>")
		update_icon()
		return
	else if(O.is_drainable())
		return
	else
		return ..()

/obj/machinery/icecream_vat/proc/RefillFromBeaker()
	if(!beaker || !beaker.reagents)
		return
	for(var/datum/reagent/R in beaker.reagents.reagent_list)
		if(R.type in icecream_vat_reagents)
			beaker.reagents.trans_id_to(src, R.type, R.volume)
			say("Загружаю реагент.")
			playsound(src, 'sound/items/drink.ogg', 25, 1)
	return

/obj/machinery/icecream_vat/proc/make(mob/user, make_type, amount)
	var/recipe_amount = amount * 3 //prevents reagent duping by requring roughly the amount of reagenst you gain back by grinding.
	for(var/R in get_ingredient_list(make_type))
		if(reagents.has_reagent(R, recipe_amount))
			continue
		amount = 0
		break
	if(amount)
		for(var/R in get_ingredient_list(make_type))
			reagents.remove_reagent(R, recipe_amount)
		product_types[make_type] += amount
		if(make_type > 7)
			visible_message("<span class='info'>[user] готовит рожки. Вид: [product_names[make_type]].</span>")
		else
			visible_message("<span class='info'>[user] готовит мороженое. Вкус: [product_names[make_type]].</span>")
	else
		to_chat(user, "<span class='warning'>Недостаточно ингредиентов для приготовления!</span>")

/obj/machinery/icecream_vat/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	switch(action)
		if("select", "cone", "make")
			var/product = params["id"]
			if(!isnum(product) || product != round(product) || product < ICECREAM_VANILLA || product > CONE_CHOC)
				return FALSE
			switch(action)
				if("select")
					if(product >= CONE_WAFFLE)
						return FALSE
					dispense_flavour = product
					flavour_name = get_flavour_name(product)
					visible_message("<span class='notice'>[usr] выбирает мороженое в чане. Вкус: [product_names[product]].</span>")
				if("cone")
					if(product < CONE_WAFFLE)
						return FALSE
					var/cone_name = get_flavour_name(product)
					if(product_types[product] < 1)
						to_chat(usr, "<span class='warning'>Рожки этого вида закончились!</span>")
						return FALSE
					product_types[product]--
					var/obj/item/reagent_containers/food/snacks/icecream/cone = new(drop_location())
					cone.set_cone_type(cone_name)
					visible_message("<span class='info'>[usr] достаёт хрустящий рожок из чана. Вид: [product_names[product]].</span>")
				if("make")
					var/amount = params["amount"]
					if(!isnum(amount))
						return FALSE
					make(usr, product, clamp(round(amount), 1, ICECREAM_MAX_BATCH))
		if("purge")
			var/datum/reagent/reagent = locate(params["id"]) in reagents.reagent_list
			if(!reagent)
				return FALSE
			reagents.del_reagent(reagent.type)
		if("refill")
			RefillFromBeaker()
		if("eject")
			replace_beaker(usr)
		if("custom_taste")
			var/new_taste = tgui_input_text(usr, "Задайте вкус авторского мороженого (до 50 символов). Оставьте поле пустым, чтобы вернуть вкус по умолчанию.", "Вкус авторского мороженого", html_decode(custom_taste), max_length = 50, encode = TRUE)
			if(QDELETED(src) || QDELETED(usr) || ui_status(usr, state) != UI_INTERACTIVE || isnull(new_taste))
				return FALSE
			custom_taste = new_taste
		if("custom_color")
			var/new_color = tgui_input_color(usr, "Выберите цвет авторского мороженого. Нажмите «Отмена», чтобы вернуть цвет по умолчанию.", "Цвет авторского мороженого", custom_color)
			if(QDELETED(src) || QDELETED(usr) || ui_status(usr, state) != UI_INTERACTIVE)
				return FALSE
			custom_color = new_color
		if("reset_custom")
			custom_taste = null
			custom_color = null
		else
			return FALSE
	return TRUE

/obj/item/reagent_containers/food/snacks/icecream
	name = "ice cream cone"
	desc = "Вкусный вафельный рожок, но нет мороженого."
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "icecream_cone_waffle" // Default for admin-spawned cones; set_cone_type overrides this when dispensed.
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	tastes = list("cream" = 2, "waffle" = 1)
	var/ice_creamed = 0
	var/cone_type
	bitesize = 4
	foodtype = DAIRY | SUGAR

/obj/item/reagent_containers/food/snacks/icecream/Initialize(mapload)
	. = ..()
	reagents.maximum_volume = 20

/obj/item/reagent_containers/food/snacks/icecream/proc/set_cone_type(var/cone_name)
	cone_type = cone_name
	icon_state = "icecream_cone_[cone_name]"
	switch (cone_type)
		if ("waffle")
			reagents.add_reagent(/datum/reagent/consumable/nutriment, 1)
		if ("chocolate")
			reagents.add_reagent(/datum/reagent/consumable/coco, 1) // chocolate ain't as nutritious kids

	desc = "Вкусный рожок [cone_name], но без мороженого."


/obj/item/reagent_containers/food/snacks/icecream/proc/add_ice_cream(flavour_name, datum/reagents/R, custom_color, custom_taste)
	name = "[flavour_name] icecream"
	switch (flavour_name) // adding the actual reagents advertised in the ingredient list
		if ("vanilla")
			desc = "Вкусный рожок [cone_type] с начинкой из ванильного мороженого. Все остальные виды мороженого берут оттуда контент."
			reagents.add_reagent(/datum/reagent/consumable/vanilla, 3)
			filling_color = "#ECE1C1"
		if ("chocolate")
			desc = "Вкусный рожок [cone_type] с начинкой из шоколадного мороженого. Удивительно, но сделано из настоящего какао."
			reagents.add_reagent(/datum/reagent/consumable/coco, 3)
			filling_color = "#93673B"
		if ("strawberry")
			desc = "Вкусный рожок [cone_type] с клубничным мороженым. Определенно не из настоящей клубники."
			reagents.add_reagent(/datum/reagent/consumable/berryjuice, 3)
			filling_color = "#EFB4B4"
		if ("peach")
			desc = "Вкусный рожок [cone_type] с начинкой из персикового мороженого. Обязательно из настоящих персиков!"
			reagents.add_reagent(/datum/reagent/consumable/peachjuice, 3)
			filling_color = "#E78108"
		if ("grape")
			desc = "Вкусный рожок [cone_type] с начинкой из виноградного мороженого. Удивительно, но он сделан из настоящего розового винограда, а не из настоящего сахарного тростника."
			reagents.add_reagent(/datum/reagent/consumable/grapejuice, 3)
			filling_color = "#FF1493"
		if ("blue")
			desc = "Вкусный рожок [cone_type] с начинкой из голубого мороженого. Сделано из настоящего... синего?"
			reagents.add_reagent(/datum/reagent/consumable/ethanol/singulo, 3)
			filling_color = "#ACBCED"
		if ("mob")
			desc = "Подозрительный рожок [cone_type], наполненный ярко-красным мороженым. Это, наверное, не клубника..."
			reagents.add_reagent(/datum/reagent/liquidgibs, 3)
			filling_color = "#EFB4B4"
		if ("custom")
			if(R && R.total_volume >= 4) //consumable reagents have stronger taste so higher volume will allow non-food flavourings to break through better.
				var/mutable_appearance/flavoring = mutable_appearance(icon,"icecream_custom")
				var/datum/reagent/master = R.get_master_reagent()
				flavoring.color = custom_color ? custom_color : master.color
				filling_color = custom_color ? custom_color : master.color
				if(custom_taste)
					tastes = list("[custom_taste]" = 1)
					reagents.force_alt_taste = TRUE
				name = "[master.name] icecream"
				desc = "Вкусный рожок [cone_type] с начинкой домашнего мороженого. Сделано из настоящего [master.name]. Разве это не что-то?"
				R.trans_to(src, 4)
				add_overlay(flavoring)
			else
				name = "bland icecream"
				desc = "Вкусный рожок [cone_type], наполненный анемичным, безвкусным мороженым. Вы задаетесь вопросом, почему его вообще взяли."
				add_overlay("icecream_custom")
	if(flavour_name != "custom")
		src.add_overlay("icecream_[flavour_name]")
	ice_creamed = 1

/obj/item/reagent_containers/food/snacks/icecream/proc/add_mob_flavor(var/mob/M)
	add_ice_cream("mob")
	name = "[M.name] icecream"

/obj/machinery/icecream_vat/deconstruct(disassembled = TRUE)
	if(!(flags_1 & NODECONSTRUCT_1))
		new /obj/item/stack/sheet/metal(loc, 4)
	qdel(src)

/obj/machinery/icecream_vat/AltClick(mob/living/user)
	. = ..()
	if(!istype(user) || !user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK))
		return
	replace_beaker(user)
	return TRUE

/obj/machinery/icecream_vat/proc/replace_beaker(mob/living/user, obj/item/reagent_containers/new_beaker)
	if(beaker)
		beaker.forceMove(drop_location())
		if(user && Adjacent(user) && user.can_hold_items())
			user.put_in_hands(beaker)
	if(new_beaker)
		beaker = new_beaker
	else
		beaker = null
	SStgui.update_uis(src)
	return TRUE

#undef ICECREAM_VANILLA
#undef ICECREAM_CHOCOLATE
#undef ICECREAM_STRAWBERRY
#undef ICECREAM_PEACH
#undef ICECREAM_GRAPE
#undef ICECREAM_BLUE
#undef ICECREAM_CUSTOM
#undef CONE_WAFFLE
#undef CONE_CHOC
#undef ICECREAM_MAX_BATCH
