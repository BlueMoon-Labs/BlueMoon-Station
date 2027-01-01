#define STORAGE_CAPACITY 30
#define LIQUID_CAPACITY 200
#define MIXER_CAPACITY 100

/obj/machinery/food_cart
	name = "food cart"
	desc = "Стенд для хот-догов нового поколения."
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "foodcart"
	density = TRUE
	anchored = FALSE
	use_power = NO_POWER_USE
	var/food_stored = 0
	var/glasses = 0
	var/portion = 10
	var/selected_drink
	var/list/stored_food = list()
	var/obj/item/reagent_containers/mixer

/obj/machinery/food_cart/Initialize(mapload)
	. = ..()
	create_reagents(LIQUID_CAPACITY, OPENCONTAINER | NO_REACT)
	mixer = new /obj/item/reagent_containers(src, MIXER_CAPACITY)
	mixer.name = "Mixer"

/obj/machinery/food_cart/Destroy()
	QDEL_NULL(mixer)
	return ..()

/obj/machinery/food_cart/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "FoodCart", "Тележка с едой")
		ui.open()

/obj/machinery/food_cart/ui_data(mob/user)
	var/list/ingredients = list()
	for(var/datum/reagent/reagent in reagents.reagent_list)
		ingredients += list(list("id" = REF(reagent), "name" = reagent.name, "volume" = reagent.volume))
	var/list/mixer_contents = list()
	for(var/datum/reagent/reagent in mixer.reagents.reagent_list)
		mixer_contents += list(list("id" = REF(reagent), "name" = reagent.name, "volume" = reagent.volume))
	var/list/food = list()
	for(var/food_name in stored_food)
		if(stored_food[food_name] > 0)
			food += list(list("id" = food_name, "name" = html_decode(food_name), "amount" = stored_food[food_name]))
	return list(
		"glasses" = glasses,
		"portion" = portion,
		"max_portion" = 50,
		"ingredients" = ingredients,
		"volume" = reagents.total_volume,
		"capacity" = reagents.maximum_volume,
		"mixer_contents" = mixer_contents,
		"mixer_volume" = mixer.reagents.total_volume,
		"mixer_capacity" = mixer.reagents.maximum_volume,
		"food" = food,
	)

/obj/machinery/food_cart/proc/isFull()
	return food_stored >= STORAGE_CAPACITY

/obj/machinery/food_cart/attackby(obj/item/O, mob/user, params)
	if(O.tool_behaviour == TOOL_WRENCH)
		default_unfasten_wrench(user, O, 0)
		return TRUE
	if(istype(O, /obj/item/reagent_containers/food/drinks/drinkingglass))
		var/obj/item/reagent_containers/food/drinks/drinkingglass/DG = O
		if(!DG.reagents.total_volume) //glass is empty
			qdel(DG)
			glasses++
			to_chat(user, "<span class='notice'>[src] accepts the drinking glass, sterilizing it.</span>")
	else if(istype(O, /obj/item/reagent_containers/food/snacks))
		if(isFull())
			to_chat(user, "<span class='warning'>[src] is at full capacity.</span>")
		else
			var/obj/item/reagent_containers/food/snacks/S = O
			if(!user.transferItemToLoc(S, src))
				return
			if(stored_food[sanitize(S.name)])
				stored_food[sanitize(S.name)]++
			else
				stored_food[sanitize(S.name)] = 1
	else if(istype(O, /obj/item/stack/sheet/glass))
		var/obj/item/stack/sheet/glass/G = O
		if(G.get_amount() >= 1)
			G.use(1)
			glasses += 4
			to_chat(user, "<span class='notice'>[src] accepts a sheet of glass.</span>")
	else if(istype(O, /obj/item/storage/bag/tray))
		var/obj/item/storage/bag/tray/T = O
		for(var/obj/item/reagent_containers/food/snacks/S in T.contents)
			if(isFull())
				to_chat(user, "<span class='warning'>[src] is at full capacity.</span>")
				break
			else
				if(SEND_SIGNAL(T, COMSIG_TRY_STORAGE_TAKE, S, src))
					if(stored_food[sanitize(S.name)])
						stored_food[sanitize(S.name)]++
					else
						stored_food[sanitize(S.name)] = 1
	else if(O.is_drainable())
		return
	else
		. = ..()
	SStgui.update_uis(src)

/obj/machinery/food_cart/ui_act(action, list/params)
	if(..())
		return
	switch(action)
		if("portion")
			var/amount = params["amount"]
			if(!isnum(amount))
				return FALSE
			portion = clamp(round(amount), 0, 50)
		if("dispense")
			var/food_name = params["id"]
			if(!istext(food_name) || !(food_name in stored_food) || stored_food[food_name] <= 0)
				return FALSE
			for(var/obj/item/reagent_containers/food/snacks/food in contents)
				if(sanitize(food.name) != food_name)
					continue
				food.forceMove(drop_location())
				stored_food[food_name]--
				log_combat(usr, src, "dispensed [food] from", null, "with [stored_food[food_name]] remaining")
				return TRUE
			return FALSE
		if("purge", "pour", "mix", "transfer", "m_pour")
			var/datum/reagents/source = reagents
			if(action == "transfer" || action == "m_pour")
				source = mixer.reagents
			var/datum/reagent/reagent = locate(params["id"]) in source.reagent_list
			if(!reagent)
				return FALSE
			if(action == "purge")
				source.del_reagent(reagent.type)
				return TRUE
			if(portion <= 0)
				return FALSE
			switch(action)
				if("pour", "m_pour")
					if(glasses <= 0)
						to_chat(usr, "<span class='warning'>Стаканы закончились!</span>")
						return FALSE
					var/obj/item/reagent_containers/food/drinks/drinkingglass/glass = new(drop_location())
					source.trans_id_to(glass, reagent.type, portion)
					glasses--
				if("mix")
					if(!source.trans_id_to(mixer, reagent.type, portion))
						to_chat(usr, "<span class='warning'>Миксер заполнен!</span>")
				if("transfer")
					if(!source.trans_id_to(src, reagent.type, portion))
						to_chat(usr, "<span class='warning'>Тележка заполнена!</span>")
		else
			return FALSE
	return TRUE

/obj/machinery/food_cart/deconstruct(disassembled = TRUE)
	if(!(flags_1 & NODECONSTRUCT_1))
		new /obj/item/stack/sheet/metal(loc, 4)
	qdel(src)

#undef STORAGE_CAPACITY
#undef LIQUID_CAPACITY
#undef MIXER_CAPACITY
