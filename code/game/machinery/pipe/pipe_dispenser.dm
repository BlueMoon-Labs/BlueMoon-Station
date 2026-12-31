/obj/machinery/pipedispenser
	name = "pipe dispenser"
	desc = "Выдаёт множество разновидностей труб. Очень полезен, когда нужны трубы."
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "pipe_d"
	density = TRUE
	interaction_flags_machine = INTERACT_MACHINE_ALLOW_SILICON | INTERACT_MACHINE_OPEN_SILICON | INTERACT_MACHINE_OFFLINE
	var/wait = 0
	var/piping_layer = PIPING_LAYER_DEFAULT

/obj/machinery/pipedispenser/attack_paw(mob/user)
	return attack_hand(user)

/obj/machinery/pipedispenser/ui_interact(mob/user, datum/tgui/ui)
	open_simple_menu(user, ui, name)

/obj/machinery/pipedispenser/ui_data(mob/user)
	var/list/sections = list()
	var/static/list/category_labels = list("Pipes" = "Трубы", "Devices" = "Устройства", "Heat Exchange" = "Теплообмен", "Disposal Pipes" = "Мусорные трубы")
	var/list/recipes = GLOB.atmos_pipe_recipes
	if(istype(src, /obj/machinery/pipedispenser/disposal))
		recipes = GLOB.disposal_pipe_recipes
	else
		sections += list(tgui_menu_section("Слой труб", list(tgui_menu_row("Слой", piping_layer, list(
			tgui_menu_button("−", "layer", list("delta" = -1), piping_layer <= PIPING_LAYER_MIN),
			tgui_menu_button("+", "layer", list("delta" = 1), piping_layer >= PIPING_LAYER_MAX)
		)))))
	for(var/category in recipes)
		var/list/rows = list()
		for(var/datum/pipe_info/recipe as anything in recipes[category])
			var/list/buttons = list(tgui_menu_button("Выдать", "make", list("recipe" = REF(recipe), "dir" = NORTH)))
			if(recipe.dirtype == PIPE_BENDABLE || recipe.dirtype == /obj/item/pipe/binary/bendable)
				buttons += list(tgui_menu_button("Изогнутая", "make", list("recipe" = REF(recipe), "dir" = NORTHEAST)))
			rows += list(tgui_menu_row(recipe.name, null, buttons))
		sections += list(tgui_menu_section(category_labels[category] || category, rows))
	return list("sections" = sections)

/obj/machinery/pipedispenser/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	var/mob/living/user = usr
	if(!anchored || !istype(user) || !CHECK_MOBILITY(user, MOBILITY_USE) || !can_interact(user) || !user.canUseTopic(src))
		return
	if(action == "layer" && !istype(src, /obj/machinery/pipedispenser/disposal))
		if(!(params["delta"] in list(-1, 1)))
			return
		piping_layer = clamp(piping_layer + params["delta"], PIPING_LAYER_MIN, PIPING_LAYER_MAX)
		return TRUE
	if(action != "make" || istype(src, /obj/machinery/pipedispenser/disposal/transit_tube) || wait >= world.time)
		return
	var/list/recipes = istype(src, /obj/machinery/pipedispenser/disposal) ? GLOB.disposal_pipe_recipes : GLOB.atmos_pipe_recipes
	var/datum/pipe_info/selected
	for(var/category in recipes)
		var/list/category_recipes = recipes[category]
		selected = locate(params["recipe"]) in category_recipes
		if(selected)
			break
	if(!selected)
		return
	var/pipe_dir = params["dir"]
	if(pipe_dir != NORTH && (pipe_dir != NORTHEAST || (selected.dirtype != PIPE_BENDABLE && selected.dirtype != /obj/item/pipe/binary/bendable)))
		return
	if(istype(selected, /datum/pipe_info/meter))
		new /obj/item/pipe_meter(loc)
		wait = world.time + 1.5 SECONDS
	else if(istype(src, /obj/machinery/pipedispenser/disposal))
		var/obj/structure/disposalconstruct/pipe = new(loc, selected.id)
		if(!pipe.can_place())
			to_chat(user, span_warning("Недостаточно места для строительства!"))
			qdel(pipe)
			return
		pipe.setDir(pipe_dir)
		pipe.add_fingerprint(user)
		pipe.update_icon()
		wait = world.time + 1.5 SECONDS
	else
		var/obj/item/pipe/pipe = new(loc, selected.id, pipe_dir)
		pipe.setPipingLayer(piping_layer)
		pipe.add_fingerprint(user)
		wait = world.time + 1 SECONDS
	return TRUE

/obj/machinery/pipedispenser/attackby(obj/item/W, mob/user, params)
	add_fingerprint(user)
	if(istype(W, /obj/item/pipe) || istype(W, /obj/item/pipe_meter))
		to_chat(user, span_notice("Вы возвращаете [W] в [src]."))
		qdel(W)
		return
	return ..()

/obj/machinery/pipedispenser/wrench_act(mob/living/user, obj/item/I)
	if(default_unfasten_wrench(user, I, 40))
		SStgui.close_uis(src)
	return TRUE

/obj/machinery/pipedispenser/disposal
	name = "disposal pipe dispenser"
	desc = "Выдаёт трубы для транспортировки мусора."
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "pipe_d"
	density = TRUE

/obj/machinery/pipedispenser/disposal/MouseDrop_T(obj/structure/pipe, mob/living/user)
	if(!istype(user) || !CHECK_MOBILITY(user, MOBILITY_USE))
		return
	if(!istype(pipe, /obj/structure/disposalconstruct) && !istype(pipe, /obj/structure/c_transit_tube) && !istype(pipe, /obj/structure/c_transit_tube_pod))
		return
	if(get_dist(user, src) > 1 || get_dist(src, pipe) > 1 || pipe.anchored)
		return
	qdel(pipe)

/obj/machinery/pipedispenser/disposal/transit_tube
	name = "transit tube dispenser"
	desc = "Выдаёт трубы для транспортировки пассажиров."
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "pipe_d"
	density = TRUE

/obj/machinery/pipedispenser/disposal/transit_tube/ui_data(mob/user)
	var/list/rows = list()
	var/list/tubes = list(
		"Прямая труба" = TRANSIT_TUBE_STRAIGHT,
		"Прямая труба с пересечением" = TRANSIT_TUBE_STRAIGHT_CROSSING,
		"Изогнутая труба" = TRANSIT_TUBE_CURVED,
		"Диагональная труба" = TRANSIT_TUBE_DIAGONAL,
		"Диагональная труба с пересечением" = TRANSIT_TUBE_DIAGONAL_CROSSING,
		"Развилка" = TRANSIT_TUBE_JUNCTION,
		"Проходная станция" = TRANSIT_TUBE_STATION,
		"Конечная станция" = TRANSIT_TUBE_TERMINUS,
		"Капсула" = TRANSIT_TUBE_POD
	)
	for(var/label in tubes)
		rows += list(tgui_menu_row(label, null, list(tgui_menu_button("Выдать", "tube", list("tube" = tubes[label])))))
	return list("sections" = list(tgui_menu_section("Транспортные трубы", rows)))

/obj/machinery/pipedispenser/disposal/transit_tube/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	var/mob/living/user = usr
	if(action != "tube" || !anchored || wait >= world.time || !istype(user) || !CHECK_MOBILITY(user, MOBILITY_USE) || !can_interact(user) || !user.canUseTopic(src))
		return
	var/obj/structure/tube
	switch(params["tube"])
		if(TRANSIT_TUBE_STRAIGHT)
			tube = new /obj/structure/c_transit_tube(loc)
		if(TRANSIT_TUBE_STRAIGHT_CROSSING)
			tube = new /obj/structure/c_transit_tube/crossing(loc)
		if(TRANSIT_TUBE_CURVED)
			tube = new /obj/structure/c_transit_tube/curved(loc)
		if(TRANSIT_TUBE_DIAGONAL)
			tube = new /obj/structure/c_transit_tube/diagonal(loc)
		if(TRANSIT_TUBE_DIAGONAL_CROSSING)
			tube = new /obj/structure/c_transit_tube/diagonal/crossing(loc)
		if(TRANSIT_TUBE_JUNCTION)
			tube = new /obj/structure/c_transit_tube/junction(loc)
		if(TRANSIT_TUBE_STATION)
			tube = new /obj/structure/c_transit_tube/station(loc)
		if(TRANSIT_TUBE_TERMINUS)
			tube = new /obj/structure/c_transit_tube/station/reverse(loc)
		if(TRANSIT_TUBE_POD)
			tube = new /obj/structure/c_transit_tube_pod(loc)
	if(tube)
		tube.add_fingerprint(user)
		wait = world.time + 1.5 SECONDS
		return TRUE
