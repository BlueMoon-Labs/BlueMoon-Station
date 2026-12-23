
// Light Replacer (LR)
//
// ABOUT THE DEVICE
//
// This is a device supposedly to be used by Janitors and Janitor Cyborgs which will
// allow them to easily replace lights. This was mostly designed for Janitor Cyborgs since
// they don't have hands or a way to replace lightbulbs.
//
// HOW IT WORKS
//
// You attack a light fixture with it, if the light fixture is broken it will replace the
// light fixture with a working light; the broken light is then placed on the floor for the
// user to then pickup with a trash bag. If it's empty then it will just place a light in the fixture.
//
// HOW TO REFILL THE DEVICE
//
// It will need to be manually refilled with lights.
// If it's part of a robot module, it will charge when the Robot is inside a Recharge Station.
//
// EMAGGED FEATURES
//
// NOTICE: The Cyborg cannot use the emagged Light Replacer and the light's explosion was nerfed. It cannot create holes in the station anymore.
//
// I'm not sure everyone will react the emag's features so please say what your opinions are of it.
//
// When emagged it will rig every light it replaces, which will explode when the light is on.
// This is VERY noticable, even the device's name changes when you emag it so if anyone
// examines you when you're holding it in your hand, you will be discovered.
// It will also be very obvious who is setting all these lights off, since only Janitor Borgs and Janitors have easy
// access to them, and only one of them can emag their device.
//
// The explosion cannot insta-kill anyone with 30% or more health.

#define LIGHT_OK 0
#define LIGHT_EMPTY 1
#define LIGHT_BROKEN 2
#define LIGHT_BURNED 3


/obj/item/lightreplacer

	name = "light replacer"
	desc = "Устройство для автоматической замены ламп. Пополняется разбитыми или рабочими лампами либо листами стекла."

	icon = 'icons/obj/janitor.dmi'
	icon_state = "lightreplacer0"
	item_state = "electronic"
	lefthand_file = 'icons/mob/inhands/misc/devices_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/devices_righthand.dmi'

	flags_1 = CONDUCT_1
	w_class = WEIGHT_CLASS_SMALL
	slot_flags = ITEM_SLOT_BELT
	item_flags = SURGICAL_TOOL
	force = 8

	var/max_uses = 20
	var/uses = 0
	var/failmsg = ""
	// How much to increase per each glass?
	var/increment = 5
	// How much to take from the glass?
	var/decrement = 1
	var/charge = 1

	// Eating used bulbs gives us bulb shards
	var/bulb_shards = 0
	// when we get this many shards, we get a free bulb.
	var/shards_required = 4

	// whether it is "bluespace powered" (can be used at a range)
	var/bluespace_toggle = FALSE

/obj/item/lightreplacer/New()
	uses = max_uses / 2
	failmsg = "The [name]'s refill light blinks red."
	..()

/obj/item/lightreplacer/examine(mob/user)
	. = ..()
	. += status_string()

/obj/item/lightreplacer/attackby(obj/item/W, mob/user, params)

	if(istype(W, /obj/item/stack/sheet/glass))
		var/obj/item/stack/sheet/glass/G = W
		if(uses >= max_uses)
			to_chat(user, "<span class='warning'>[src.name] is full.</span>")
			return
		else if(G.use(decrement))
			AddUses(increment)
			to_chat(user, "<span class='notice'>You insert a piece of glass into the [src.name]. You have [uses] light\s remaining.</span>")
			return
		else
			to_chat(user, "<span class='warning'>You need one sheet of glass to replace lights!</span>")

	if(istype(W, /obj/item/shard))
		if(uses >= max_uses)
			to_chat(user, "<span class='warning'>[src.name] is full.</span>")
			return
		if(!user.temporarilyRemoveItemFromInventory(W))
			return
		AddUses(round(increment*0.75))
		to_chat(user, "<span class='notice'>You insert a shard of glass into the [src.name]. You have [uses] light\s remaining.</span>")
		qdel(W)
		return

	if(istype(W, /obj/item/light))
		var/obj/item/light/L = W
		if(L.status == 0) // LIGHT OKAY
			if(uses < max_uses)
				if(!user.temporarilyRemoveItemFromInventory(W))
					return
				AddUses(1)
				qdel(L)
		else
			if(!user.temporarilyRemoveItemFromInventory(W))
				return
			to_chat(user, "<span class='notice'>You insert the [L.name] into the [src.name]</span>")
			AddShards(1, user)
			qdel(L)
		return

	if(istype(W, /obj/item/storage))
		var/obj/item/storage/S = W
		var/found_lightbulbs = FALSE
		var/replaced_something = TRUE

		for(var/obj/item/I in S.contents)
			if(istype(I, /obj/item/light))
				var/obj/item/light/L = I
				found_lightbulbs = TRUE
				if(src.uses >= max_uses)
					break
				if(L.status == LIGHT_OK)
					replaced_something = TRUE
					AddUses(1)
					qdel(L)

				else if(L.status == LIGHT_BROKEN || L.status == LIGHT_BURNED)
					replaced_something = TRUE
					AddShards(1, user)
					qdel(L)

		if(!found_lightbulbs)
			to_chat(user, "<span class='warning'>\The [S] contains no bulbs.</span>")
			return

		if(!replaced_something && src.uses == max_uses)
			to_chat(user, "<span class='warning'>\The [src] is full!</span>")
			return

		to_chat(user, "<span class='notice'>You fill \the [src] with lights from \the [S]. " + status_string() + "</span>")

/obj/item/lightreplacer/emag_act()
	. = ..()
	if(obj_flags & EMAGGED)
		return
	log_admin("[key_name(usr)] emagged [src] at [AREACOORD(src)]")
	Emag()
	return TRUE

/obj/item/lightreplacer/attack_self(mob/user)
	to_chat(user, status_string())

/obj/item/lightreplacer/update_icon_state()
	icon_state = "lightreplacer[(obj_flags & EMAGGED ? 1 : 0)]"

/obj/item/lightreplacer/proc/status_string()
	return "It has [uses] light\s remaining (plus [bulb_shards] fragment\s)."

/obj/item/lightreplacer/proc/Use(mob/user)
	playsound(src.loc, 'sound/machines/click.ogg', 50, 1)
	AddUses(-1)
	return TRUE

// Negative numbers will subtract
/obj/item/lightreplacer/proc/AddUses(amount = 1)
	uses = clamp(uses + amount, 0, max_uses)

/obj/item/lightreplacer/proc/AddShards(amount = 1, user)
	bulb_shards += amount
	var/new_bulbs = round(bulb_shards / shards_required)
	if(new_bulbs > 0)
		AddUses(new_bulbs)
	bulb_shards = bulb_shards % shards_required
	if(new_bulbs != 0)
		to_chat(user, "<span class='notice'>\The [src] has fabricated a new bulb from the broken glass it has stored. It now has [uses] uses.</span>")
		playsound(src.loc, 'sound/machines/ding.ogg', 50, 1)
	return new_bulbs

/obj/item/lightreplacer/proc/Charge(var/mob/user)
	charge += 1
	if(charge > 3)
		AddUses(1)
		charge = 1

/obj/item/lightreplacer/proc/ReplaceLight(obj/machinery/light/target, mob/living/U, proximity)
	if(target.status != LIGHT_OK)
		if(!Use(U))
			return
		to_chat(U, "<span class='notice'>You replace the [target.fitting] with \the [src].</span>")

		if(!proximity && bluespace_toggle)
			// Display RPED beam
			U.Beam(target, icon_state = "rped_upgrade", time = 1 SECONDS)
			// Play RPED sound
			playsound(src, 'sound/items/pshoom.ogg', 40, 1)

		if(target.status != LIGHT_EMPTY)
			AddShards(1, U)
			target.status = LIGHT_EMPTY
			INVOKE_ASYNC(target, TYPE_PROC_REF(/obj/machinery/light, update))
		var/obj/item/light/L2 = new target.light_type()
		target.status = L2.status
		target.switchcount = L2.switchcount
		target.rigged = (obj_flags & EMAGGED ? 1 : 0)
		target.brightness = L2.brightness
		target.on = target.has_power()
		INVOKE_ASYNC(target, TYPE_PROC_REF(/obj/machinery/light, update))
		qdel(L2)
		if(target.on && target.rigged)
			target.explode()
		return
	else
		to_chat(U, "<span class='warning'>There is a working [target.fitting] already inserted!</span>")
		return

/obj/item/lightreplacer/proc/Emag()
	obj_flags ^= EMAGGED
	playsound(src.loc, "sparks", 100, 1)
	if(obj_flags & EMAGGED)
		name = "shortcircuited [initial(name)]"
	else
		name = initial(name)
	update_icon()

/obj/item/lightreplacer/proc/CanUse(mob/living/user)
	src.add_fingerprint(user)
	if(uses > 0)
		return TRUE
	else
		return FALSE

/obj/item/lightreplacer/afterattack(atom/T, mob/U, proximity)
	. = ..()
	if(!CanUse(U))
		to_chat(U, failmsg)
		return
	if(!proximity && !bluespace_toggle)
		return
	if(istype(T, /obj/machinery/light))
		ReplaceLight(T, U, proximity)
	else if(isturf(T))
		for(var/atom/A in T)
			if(istype(A, /obj/machinery/light))
				ReplaceLight(A, U, proximity)
				break

/obj/item/lightreplacer/proc/janicart_insert(mob/user, obj/structure/janitorialcart/J)
	J.put_in_cart(src, user)
	J.myreplacer = src
	J.update_icon()

/obj/item/lightreplacer/cyborg/janicart_insert(mob/user, obj/structure/janitorialcart/J)
	return

/obj/item/lightreplacer/blue
	name = "bluespace light replacer"
	desc = "Модифицированный заменитель ламп, который телепортирует лампы на место. Пополняется разбитыми или рабочими лампами либо листами стекла."
	icon_state = "lightreplacer_blue"
	bluespace_toggle = TRUE

/obj/item/lightreplacer/blue/update_icon_state()
	. = ..()
	icon_state = "lightreplacer_blue"

/obj/item/lightreplacer/blue/emag_act()
	return  // balancing against longrange explosions

#undef LIGHT_OK
#undef LIGHT_EMPTY
#undef LIGHT_BROKEN
#undef LIGHT_BURNED

/obj/item/storage/floor_replacer
	name = "bluespace floor replacer"
	desc = "Блюспейс-устройство для дистанционной замены напольного покрытия. Загрузите плитку и активируйте устройство в руке, чтобы выбрать покрытие, затем нажмите на видимый пол. Снятая плитка остаётся на полу."
	icon = 'icons/obj/floor_replacer.dmi'
	icon_state = "floor_replacer"
	item_state = "floor_replacer"
	lefthand_file = 'icons/mob/inhands/misc/floor_replacer_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/floor_replacer_righthand.dmi'
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BELT
	item_flags = NOBLUDGEON
	var/datum/weakref/selected_tiles
	var/replace_range = 7

/obj/item/storage/floor_replacer/ComponentInitialize()
	. = ..()
	var/datum/component/storage/storage = GetComponent(/datum/component/storage)
	var/static/list/tile_types = typecacheof(/obj/item/stack/tile)
	storage.can_hold = tile_types
	storage.max_w_class = WEIGHT_CLASS_NORMAL
	storage.max_items = 10
	storage.max_combined_w_class = storage.max_items * WEIGHT_CLASS_NORMAL
	storage.display_numerical_stacking = TRUE
	storage.rustle_sound = FALSE

/obj/item/storage/floor_replacer/Destroy()
	selected_tiles = null
	return ..()

/obj/item/storage/floor_replacer/examine(mob/user)
	. = ..()
	var/obj/item/stack/tile/tiles = selected_tiles?.resolve()
	if(!QDELETED(tiles) && tiles.loc == src)
		. += span_notice("Выбрано покрытие: [tiles.name]. Осталось плиток в выбранной стопке: [tiles.get_amount()].")
	. += span_notice("Вмещает до 10 стопок плитки. Утопленные покрытия нужно укладывать вручную; усиленные и специальные полы сначала нужно разобрать обычными инструментами.")

/obj/item/storage/floor_replacer/attack_self(mob/user)
	. = ..()
	if(user.get_active_held_item() != src || user.incapacitated())
		return
	var/list/choices = list()
	for(var/obj/item/stack/tile/tiles in contents)
		if(!QDELETED(tiles) && tiles.get_amount() > 0)
			choices["[length(choices) + 1]. [tiles.name] ([tiles.get_amount()])"] = tiles
	if(!length(choices))
		to_chat(user, span_warning("Сначала загрузите плитку в [src]."))
		return
	var/choice = tgui_input_list(user, "Выберите стопку плитки для укладки.", "Замена пола", choices)
	if(QDELETED(src) || QDELETED(user) || user.get_active_held_item() != src || user.incapacitated())
		return
	var/obj/item/stack/tile/tiles = choices[choice]
	if(QDELETED(tiles) || tiles.loc != src || tiles.get_amount() < 1)
		return
	selected_tiles = WEAKREF(tiles)
	to_chat(user, span_notice("Выбрано покрытие: [tiles.name]."))

/obj/item/storage/floor_replacer/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	if(!isturf(target) && (!isobj(target) || !isturf(target.loc) || target.density || target.level != 1))
		return
	var/turf/open/floor/floor = get_turf(target)
	if(!istype(floor) || !isturf(user.loc) || user.get_active_held_item() != src || user.incapacitated())
		return
	if(!(floor in view(replace_range, user)) || !CheckAttackCooldown(user, floor))
		return
	if(SEND_SIGNAL(src, COMSIG_IS_STORAGE_LOCKED, user, TRUE))
		return
	var/obj/item/stack/tile/tiles = selected_tiles?.resolve()
	if(QDELETED(tiles) || tiles.loc != src || tiles.get_amount() < 1)
		to_chat(user, span_warning("Активируйте [src] в руке и выберите загруженную плитку."))
		return
	var/turf/new_floor_type = tiles.turf_type
	if(!ispath(new_floor_type, /turf/open/floor) || initial(new_floor_type.turf_height) <= -TURF_HEIGHT_BLOCK_THRESHOLD)
		to_chat(user, span_warning("Утопленное покрытие нужно укладывать вручную."))
		return
	if(floor.type == new_floor_type && !floor.broken && !floor.burnt)
		return
	var/turf/open/floor/plating/plating = floor
	var/floor_x = floor.x
	var/floor_y = floor.y
	var/floor_z = floor.z
	if(!istype(plating))
		// Снимаем только обычное покрытие с обшивки, сохраняя нижние слои пола.
		var/base_floor_type = islist(floor.baseturfs) ? floor.baseturfs[length(floor.baseturfs)] : floor.baseturfs
		if(!ispath(base_floor_type, /turf/open/floor/plating) || !ispath(floor.floor_tile, /obj/item/stack/tile) || istype(floor, /turf/open/floor/tram) || istype(floor, /turf/open/floor/holofloor))
			to_chat(user, span_warning("Это покрытие сначала нужно разобрать обычными инструментами."))
			return
		plating = floor.remove_tile(silent = TRUE)
	if(!istype(plating))
		return
	var/previous_amount = tiles.get_amount()
	// Штатная укладка проверяет повреждения обшивки, пристёгнутых мобов и свойства плитки.
	plating.attackby(tiles, user, click_parameters)
	if(!QDELETED(tiles) && tiles.get_amount() == previous_amount)
		return
	add_fingerprint(user)
	var/turf/new_floor = locate(floor_x, floor_y, floor_z)
	ApplyAttackCooldown(user, new_floor)
	user.Beam(new_floor, icon_state = "rped_upgrade", time = 1 SECONDS)
	playsound(src, 'sound/items/pshoom.ogg', 40, TRUE)
