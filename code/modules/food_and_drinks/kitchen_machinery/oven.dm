/obj/machinery/oven
	name = "oven"
	desc = "Духовка с выдвижным противнем для выпечки."
	icon = 'icons/obj/machines/kitchen.dmi'
	icon_state = "oven_off"
	base_icon_state = "oven"
	layer = BELOW_OBJ_LAYER
	density = TRUE
	circuit = /obj/item/circuitboard/machine/oven
	resistance_flags = FIRE_PROOF
	idle_power_usage = 5
	active_power_usage = 400
	var/door_open = FALSE
	var/has_burner = FALSE
	var/burner_on = FALSE
	var/obj/item/storage/bag/tray/oven/used_tray
	var/obj/item/reagent_containers/glass/soup_pot/pot
	var/datum/weakref/cook_ref
	var/datum/looping_sound/oven/oven_loop
	var/datum/looping_sound/boiling/boiling_loop
	var/steam_cooldown = 0

/obj/machinery/oven/range
	name = "cooking range"
	desc = "Духовка с противнем и отдельной конфоркой для кастрюли."
	icon_state = "range_off"
	base_icon_state = "range"
	circuit = /obj/item/circuitboard/machine/oven/range
	has_burner = TRUE

/obj/machinery/oven/Initialize(mapload)
	. = ..()
	oven_loop = new(src, FALSE)
	boiling_loop = new(src, FALSE)
	if(mapload)
		set_tray(new /obj/item/storage/bag/tray/oven(src))
		if(has_burner)
			pot = new(src)
	update_appearance()

/obj/machinery/oven/Destroy()
	QDEL_NULL(oven_loop)
	QDEL_NULL(boiling_loop)
	if(used_tray)
		UnregisterSignal(used_tray, COMSIG_ATOM_UPDATED_ICON)
	used_tray = null
	pot = null
	cook_ref = null
	return ..()

/obj/machinery/oven/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone == used_tray)
		UnregisterSignal(used_tray, COMSIG_ATOM_UPDATED_ICON)
		used_tray = null
	else if(gone == pot)
		pot = null
		burner_on = FALSE
		cook_ref = null
	else
		return
	if(!QDELING(src))
		update_heating()

/obj/machinery/oven/examine(mob/user)
	. = ..()
	. += span_notice("ЛКМ открывает и закрывает дверцу. ПКМ пустой рукой открывает меню управления. Загрузите противень через открытую дверцу, ПКМ с подносом перекладывает на него блюда.")
	if(used_tray)
		. += span_notice("На противне: [length(used_tray.contents)] шт.")
	if(has_burner)
		. += span_notice("Меню по ПКМ управляет конфоркой и снимает кастрюлю. Alt-клик также снимает кастрюлю.")
		if(pot)
			. += pot.examine_contents()

/obj/machinery/oven/update_icon_state()
	icon_state = "[base_icon_state]_[is_baking() ? "on" : "off"]"
	return ..()

/obj/machinery/oven/update_overlays()
	. = ..()
	. += "[base_icon_state]_lid_[door_open ? "open" : "closed"]"
	if(length(used_tray?.contents))
		var/preview_height = has_burner ? 6 : 10
		// Replace the painted food behind the door with the actual tray contents.
		var/icon/window = icon('icons/effects/effects.dmi', "nothing")
		window.DrawBox("#302b28", 7, 6, 22, 5 + preview_height)
		. += mutable_appearance(window)
		var/columns = min(3, length(used_tray.contents))
		var/rows = CEILING(length(used_tray.contents) / columns, 1)
		for(var/index in 1 to length(used_tray.contents))
			var/obj/item/food = used_tray.contents[index]
			var/column = (index - 1) % columns
			var/row = round((index - 1) / columns)
			var/left = 7 + round(column * 16 / columns)
			var/bottom = 6 + round((rows - row - 1) * preview_height / rows)
			var/width = round((column + 1) * 16 / columns) - round(column * 16 / columns)
			var/height = round((rows - row) * preview_height / rows) - round((rows - row - 1) * preview_height / rows)
			. += cooking_food_appearance(food, left, bottom, width, height)
	if(pot)
		// Align the pot with the left burner drawn on the range sprite.
		. += mutable_appearance(pot.icon, pot.icon_state, pixel_x = -6, pixel_y = 14)
	if(has_burner && burner_on && is_operational())
		. += "range_on_flame"

/obj/machinery/oven/proc/set_tray(obj/item/storage/bag/tray/oven/tray)
	used_tray = tray
	RegisterSignal(used_tray, COMSIG_ATOM_UPDATED_ICON, PROC_REF(on_tray_updated))
	update_heating()

/obj/machinery/oven/proc/on_tray_updated(datum/source)
	SIGNAL_HANDLER
	update_heating()

/obj/machinery/oven/proc/is_baking()
	return !door_open && length(used_tray?.contents) && anchored && is_operational()

/obj/machinery/oven/proc/is_boiling()
	return burner_on && pot && anchored && is_operational()

/obj/machinery/oven/proc/update_heating()
	var/heating = is_baking() || is_boiling()
	use_power = heating ? ACTIVE_POWER_USE : IDLE_POWER_USE
	if(heating)
		machine_wake()
	if(is_baking())
		oven_loop?.start()
	else
		oven_loop?.stop()
	if(is_boiling() && !pot.cooked_dish && (length(pot.contents) || pot.reagents.total_volume))
		boiling_loop?.start()
	else
		boiling_loop?.stop()
	update_appearance()

/obj/machinery/oven/on_stat_update(old_value)
	. = ..()
	if(machine_stat & (NOPOWER | BROKEN | MAINT))
		burner_on = FALSE
		cook_ref = null
	update_heating()

/obj/machinery/oven/process(delta_time)
	if(!is_baking() && !is_boiling())
		update_heating()
		return machine_sleep()
	if(is_baking())
		for(var/obj/item/ingredient in used_tray.contents.Copy())
			if(ingredient.loc != used_tray)
				continue
			var/obj/item/output = ingredient.apply_cooking_heat(COOK_OVEN, delta_time, used_tray)
			if(output)
				update_appearance()
				if(istype(output, /obj/item/reagent_containers/food/snacks/badrecipe))
					visible_message(span_warning("Из [src] тянет гарью."))
				else
					playsound(src, 'sound/machines/ding.ogg', 35, TRUE)
	if(is_boiling())
		pot.heat_on_stove(delta_time, cook_ref?.resolve())
	var/steaming = is_boiling() && !pot.cooked_dish && (length(pot.contents) || pot.reagents.total_volume)
	if(steaming)
		boiling_loop.start()
	else
		boiling_loop.stop()
	steam_cooldown -= delta_time SECONDS
	if(steam_cooldown <= 0)
		steam_cooldown = COOKING_STEAM_INTERVAL
		if(steaming)
			new /obj/effect/temp_visual/cooking_steam(get_turf(src), -6, 23)

/obj/machinery/oven/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	if(act_intent == INTENT_HARM || panel_open)
		return ..()
	door_open = !door_open
	playsound(src, 'sound/machines/click.ogg', 30, TRUE)
	update_heating()
	return TRUE

/obj/machinery/oven/secondary_action_hint(mob/living/user, obj/item/held_item)
	return "Управление готовкой"

/obj/machinery/oven/alt_attack_hand(mob/user)
	if(!user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK) || panel_open)
		return TRUE
	var/door_action = door_open ? "Закрыть дверцу" : "Открыть дверцу"
	var/burner_action = burner_on ? "Выключить конфорку" : "Включить конфорку"
	var/list/options = list()
	options[door_action] = image('icons/mob/radial.dmi', "radial_use")
	if(door_open && used_tray)
		options["Достать противень"] = image(used_tray.icon, used_tray.icon_state)
	if(has_burner && pot)
		options[burner_action] = image('icons/mob/radial.dmi', "radial_use")
		options["Снять кастрюлю"] = image(pot.icon, pot.icon_state)
		if(!pot.cooked_dish && length(pot.contents))
			options["Достать ингредиент"] = image('icons/mob/radial.dmi', "radial_eject")
	var/choice = show_radial_menu(user, src, options, require_near = TRUE)
	if(!user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK) || panel_open)
		return TRUE
	if(choice == door_action)
		on_attack_hand(user)
	else if(choice == "Достать противень" && door_open && used_tray)
		var/obj/item/tray = used_tray
		tray.forceMove(drop_location())
		user.put_in_hands(tray)
	else if(choice == burner_action)
		toggle_burner(user)
	else if(choice == "Снять кастрюлю")
		AltClick(user)
	else if(choice == "Достать ингредиент")
		pot?.alt_attack_hand(user)
	return TRUE

/obj/machinery/oven/proc/toggle_burner(mob/user)
	if(!pot || !anchored || !is_operational())
		balloon_alert(user, "нужна кастрюля и питание!")
		return TRUE
	burner_on = !burner_on
	playsound(src, 'sound/machines/click.ogg', 30, TRUE)
	cook_ref = burner_on ? WEAKREF(user) : null
	balloon_alert(user, burner_on ? "конфорка включена" : "конфорка выключена")
	update_heating()
	return TRUE

/obj/machinery/oven/AltClick(mob/user)
	if(!pot || !user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK))
		return ..()
	var/obj/item/lifted_pot = pot
	lifted_pot.forceMove(drop_location())
	user.put_in_hands(lifted_pot)

/obj/machinery/oven/wrench_act(mob/living/user, obj/item/tool)
	if(default_unfasten_wrench(user, tool) == SUCCESSFUL_UNFASTEN)
		update_heating()
	return TOOL_ACT_TOOLTYPE_SUCCESS

/obj/machinery/oven/attackby(obj/item/item, mob/user, params)
	if(default_deconstruction_screwdriver(user, icon_state, icon_state, item) || default_deconstruction_crowbar(item))
		return TRUE
	if(user.a_intent == INTENT_HARM || panel_open || !anchored)
		return ..()
	if(has_burner && istype(item, /obj/item/reagent_containers/glass/soup_pot))
		if(!pot && user.transferItemToLoc(item, src))
			pot = item
			update_heating()
		return TRUE
	if(door_open && istype(item, /obj/item/storage/bag/tray/oven))
		if(!used_tray && user.transferItemToLoc(item, src))
			set_tray(item)
		return TRUE
	if(door_open && used_tray && item.can_cook_on(COOK_OVEN))
		SEND_SIGNAL(used_tray, COMSIG_TRY_STORAGE_INSERT, item, user)
		return TRUE
	if(pot && pot.load_ingredient(item, user, on_stove = TRUE))
		return TRUE
	return ..()

/obj/machinery/oven/secondary_attackby_hint(obj/item/held_item, mob/living/user)
	var/tray_hint = door_open ? used_tray?.secondary_attackby_hint(held_item, user) : null
	return tray_hint || pot?.secondary_attackby_hint(held_item, user) || ..()

/obj/machinery/oven/altattackby(obj/item/item, mob/user, params)
	if(door_open && used_tray?.altattackby(item, user, params))
		return TRUE
	if(pot?.altattackby(item, user, params))
		return TRUE
	return ..()

/obj/item/storage/bag/tray/oven
	name = "oven tray"
	desc = "Противень для запекания нескольких блюд сразу."
	// Sprite from tgstation/tgstation, icons/obj/service/kitchen.dmi (6eb2d1674a6116e16c72785a27fe68746c5898b4).
	icon = 'icons/obj/food/oven_tray.dmi'
	icon_state = "oven_tray"
	max_items = 6
	resistance_flags = FIRE_PROOF

/obj/item/storage/bag/tray/oven/ComponentInitialize()
	. = ..()
	var/datum/component/storage/storage = GetComponent(/datum/component/storage)
	storage.can_hold = typecacheof(list(/obj/item/reagent_containers/food/snacks, /obj/item/cooking_preparation))

/obj/item/storage/bag/tray/oven/secondary_attackby_hint(obj/item/held_item, mob/living/user)
	if(istype(held_item, /obj/item/storage/bag/tray) && length(contents))
		return "Снять блюда на поднос"
	return ..()

/obj/item/storage/bag/tray/oven/altattackby(obj/item/item, mob/user, params)
	if(!istype(item, /obj/item/storage/bag/tray) || item == src)
		return ..()
	if(SEND_SIGNAL(src, COMSIG_IS_STORAGE_LOCKED))
		return TRUE
	for(var/obj/item/food in contents.Copy())
		SEND_SIGNAL(item, COMSIG_TRY_STORAGE_INSERT, food, user, TRUE)
	return TRUE
