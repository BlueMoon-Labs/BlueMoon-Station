/obj/machinery/griddle
	name = "griddle"
	desc = "Жарочная поверхность для мяса, яиц и других блюд."
	icon = 'icons/obj/machines/kitchen.dmi'
	icon_state = "griddle1_off"
	layer = BELOW_OBJ_LAYER
	density = TRUE
	circuit = /obj/item/circuitboard/machine/griddle
	resistance_flags = FIRE_PROOF
	idle_power_usage = 5
	active_power_usage = 350
	var/on = FALSE
	var/max_items = 8
	var/list/obj/item/griddle_items = list()
	var/datum/looping_sound/grill/grill_loop
	var/steam_cooldown = 0

/obj/machinery/griddle/Initialize(mapload)
	. = ..()
	grill_loop = new(src, FALSE)

/obj/machinery/griddle/Destroy()
	QDEL_NULL(grill_loop)
	return ..()

/obj/machinery/griddle/Entered(atom/movable/arrived, atom/old_loc)
	. = ..()
	if(!isitem(arrived))
		return
	var/obj/item/food = arrived
	if(food.can_cook_on(COOK_GRIDDLE))
		griddle_items += food
		update_heating()

/obj/machinery/griddle/Exited(atom/movable/gone, direction)
	. = ..()
	if(!(gone in griddle_items))
		return
	griddle_items -= gone
	if(!QDELING(src))
		update_heating()

/obj/machinery/griddle/update_icon_state()
	icon_state = on && anchored && is_operational() ? "griddle1_on" : "griddle1_off"
	return ..()

/obj/machinery/griddle/update_overlays()
	. = ..()
	if(!length(griddle_items))
		return
	var/columns = min(4, length(griddle_items))
	var/rows = CEILING(length(griddle_items) / columns, 1)
	// Keep every dish inside the cooking surface, clear of the rim and controls.
	for(var/index in 1 to length(griddle_items))
		var/obj/item/food = griddle_items[index]
		var/column = (index - 1) % columns
		var/row = round((index - 1) / columns)
		var/left = 4 + round(column * 24 / columns)
		var/bottom = 12 + round((rows - row - 1) * 15 / rows)
		var/width = round((column + 1) * 24 / columns) - round(column * 24 / columns) - 1
		var/height = round((rows - row) * 15 / rows) - round((rows - row - 1) * 15 / rows) - 1
		. += cooking_food_appearance(food, left, bottom, width, height)

/obj/machinery/griddle/examine(mob/user)
	. = ..()
	if(!anchored)
		. += span_warning("<b>Нагрев недоступен:</b> гриль не закреплён.")
	else if(!is_operational())
		. += span_warning("<b>Нагрев недоступен:</b> проверьте питание и исправность гриля.")
	else if(on)
		. += span_notice("<b>Нагрев включён.</b> [length(griddle_items) ? "Блюда на поверхности готовятся." : "Поверхность готова к жарке. Положите на неё продукты."]")
	else
		. += span_notice("<b>Нагрев выключен.</b> Блюда на поверхности не готовятся.")
	. += span_notice("ПКМ пустой рукой открывает меню управления нагревом и снятия блюд. ЛКМ пустой рукой снимает блюдо. Противнем можно загрузить сразу несколько блюд, а ПКМ с противнем — снять их.")
	if(length(griddle_items))
		. += span_notice("На поверхности: [english_list(griddle_items)].")

/obj/machinery/griddle/proc/update_heating()
	var/heating = on && anchored && is_operational() && length(griddle_items)
	use_power = heating ? ACTIVE_POWER_USE : IDLE_POWER_USE
	if(heating)
		machine_wake()
		grill_loop?.start()
	else
		grill_loop?.stop()
	update_appearance()

/obj/machinery/griddle/on_stat_update(old_value)
	. = ..()
	if(!is_operational())
		on = FALSE
	update_heating()

/obj/machinery/griddle/process(delta_time)
	if(!on || !anchored || !is_operational() || !length(griddle_items))
		update_heating()
		return machine_sleep()
	steam_cooldown -= delta_time SECONDS
	if(steam_cooldown <= 0)
		steam_cooldown = COOKING_STEAM_INTERVAL
		new /obj/effect/temp_visual/cooking_steam(get_turf(src), 0, 18)
	for(var/obj/item/food as anything in griddle_items.Copy())
		if(food.loc != src)
			continue
		var/obj/item/output = food.apply_cooking_heat(COOK_GRIDDLE, delta_time, src)
		if(output && output.loc == src && !(output in griddle_items))
			griddle_items += output
			update_heating()
		if(istype(output, /obj/item/reagent_containers/food/snacks/badrecipe))
			visible_message(span_warning("На [src] что-то подгорело!"))
		else if(output)
			playsound(src, 'sound/machines/ding.ogg', 35, TRUE)

/obj/machinery/griddle/wrench_act(mob/living/user, obj/item/tool)
	if(default_unfasten_wrench(user, tool) == SUCCESSFUL_UNFASTEN)
		update_heating()
	return TOOL_ACT_TOOLTYPE_SUCCESS

/obj/machinery/griddle/attackby(obj/item/item, mob/user, params)
	if(default_deconstruction_screwdriver(user, icon_state, icon_state, item) || default_deconstruction_crowbar(item))
		return TRUE
	if(user.a_intent == INTENT_HARM || panel_open || !anchored)
		return ..()
	if(istype(item, /obj/item/storage/bag/tray))
		for(var/obj/item/food in item.contents.Copy())
			if(length(griddle_items) >= max_items)
				break
			if(food.can_cook_on(COOK_GRIDDLE))
				SEND_SIGNAL(item, COMSIG_TRY_STORAGE_TAKE, food, src)
		return TRUE
	if(!item.can_cook_on(COOK_GRIDDLE))
		return ..()
	if(length(griddle_items) >= max_items)
		balloon_alert(user, "нет места!")
	else
		user.transferItemToLoc(item, src)
	return TRUE

/obj/machinery/griddle/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	if(!length(griddle_items) || act_intent == INTENT_HARM)
		return ..()
	var/obj/item/food = griddle_items[1]
	food.forceMove(drop_location())
	user.put_in_hands(food)
	return TRUE

/obj/machinery/griddle/secondary_action_hint(mob/living/user, obj/item/held_item)
	return "Управление готовкой"

/obj/machinery/griddle/alt_attack_hand(mob/user)
	if(!user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK) || panel_open)
		return TRUE
	var/heat_action = on ? "Выключить нагрев" : "Включить нагрев"
	var/list/options = list()
	options[heat_action] = image('icons/mob/radial.dmi', "radial_use")
	if(length(griddle_items))
		options["Снять блюдо"] = image('icons/mob/radial.dmi', "radial_eject")
	var/choice = show_radial_menu(user, src, options, require_near = TRUE)
	if(!user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK) || panel_open)
		return TRUE
	if(choice == heat_action)
		toggle_heat(user)
	else if(choice == "Снять блюдо")
		on_attack_hand(user)
	return TRUE

/obj/machinery/griddle/proc/toggle_heat(mob/user)
	if(!anchored)
		balloon_alert(user, "гриль не закреплён!")
		return TRUE
	if(!is_operational())
		balloon_alert(user, "гриль не работает!")
		return TRUE
	on = !on
	balloon_alert(user, on ? "нагрев включён" : "нагрев выключен")
	to_chat(user, span_notice("Вы [on ? "включаете" : "выключаете"] нагрев [src]."))
	playsound(src, 'sound/machines/click.ogg', 30, TRUE)
	update_heating()
	return TRUE

/obj/machinery/griddle/secondary_attackby_hint(obj/item/held_item, mob/living/user)
	if(istype(held_item, /obj/item/storage/bag/tray) && length(griddle_items))
		return "Снять блюда на поднос"
	return ..()

/obj/machinery/griddle/altattackby(obj/item/item, mob/user, params)
	if(!istype(item, /obj/item/storage/bag/tray))
		return ..()
	for(var/obj/item/food as anything in griddle_items.Copy())
		SEND_SIGNAL(item, COMSIG_TRY_STORAGE_INSERT, food, user, TRUE)
	return TRUE
