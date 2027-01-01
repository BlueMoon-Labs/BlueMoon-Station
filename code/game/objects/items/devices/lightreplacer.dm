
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

#define FLOOR_REPLACER_CAPACITY 300
#define FLOOR_REPLACER_TILES_PER_SHEET 4
#define FLOOR_REPLACER_COOLING (1<<0)
#define FLOOR_REPLACER_DECALS (1<<1)
#define FLOOR_REPLACER_AREA_3 (1<<2)
#define FLOOR_REPLACER_AREA_6 (1<<3)
#define FLOOR_REPLACER_DELAY (0.5 SECONDS)
#define FLOOR_REPLACER_FAST_DELAY (0.1 SECONDS)

/obj/item/storage/floor_replacer
	name = "bluespace floor replacer"
	desc = "Блюспейс-устройство для дистанционной замены напольного покрытия. Принимает плитку и металл: один лист даёт четыре плитки. Активируйте в руке, чтобы выбрать покрытие, цвет, декаль и режим работы. Снятая плитка остаётся на полу."
	icon = 'icons/obj/floor_replacer.dmi'
	icon_state = "floor_replacer"
	item_state = "floor_replacer"
	lefthand_file = 'icons/mob/inhands/misc/floor_replacer_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/floor_replacer_righthand.dmi'
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BELT
	item_flags = NOBLUDGEON
	component_type = /datum/component/storage/concrete/stack/floor_replacer
	attack_speed = FLOOR_REPLACER_DELAY
	var/datum/weakref/selected_tiles
	var/replace_range = 7
	var/selected_stock_type
	var/list/selected_materials
	var/selected_style
	var/tile_color
	var/decal_color = "#EFB341"
	var/selected_decal = "none"
	var/lay_direction = SOUTH
	var/area_size = 1
	var/upgrades = NONE
	var/auto_lay = FALSE
	var/busy = FALSE
	var/datum/weakref/auto_user
	var/next_replace = 0
	var/static/list/decal_styles = list(
		"none" = "Без декали",
		"tile_corner" = "Угол",
		"tile_half_contrasted" = "Половина",
		"tile_opposing_corners" = "Противоположные углы",
		"tile_anticorner_contrasted" = "Три угла",
		"tile_fourcorners" = "Четыре угла",
		"trimline_corner_fill" = "Угол окантовки",
		"trimline_fill" = "Окантовка",
		"trimline_end_fill" = "Конец окантовки",
		"trimline_box_fill" = "Рамка",
		"warningline" = "Предупреждающая линия",
		"warninglinecorner" = "Угол предупреждающей линии",
		"arrows" = "Стрелки",
	)

/obj/item/storage/floor_replacer/ComponentInitialize()
	. = ..()
	var/datum/component/storage/storage = GetComponent(/datum/component/storage)
	var/static/list/tile_types = typecacheof(/obj/item/stack/tile)
	storage.can_hold = tile_types
	storage.max_w_class = WEIGHT_CLASS_NORMAL
	storage.max_items = FLOOR_REPLACER_CAPACITY
	storage.storage_flags = STORAGE_LIMIT_MAX_ITEMS | STORAGE_LIMIT_MAX_W_CLASS
	// Разные стопки доступны отдельно, даже если у их плиток общий merge_type.
	storage.display_numerical_stacking = FALSE
	storage.rustle_sound = FALSE
	RegisterSignal(src, COMSIG_MOVABLE_MOVED, PROC_REF(on_device_moved))

/obj/item/storage/floor_replacer/Destroy()
	stop_auto_lay()
	selected_tiles = null
	selected_materials = null
	return ..()

/obj/item/storage/floor_replacer/examine(mob/user)
	. = ..()
	var/datum/component/storage/concrete/stack/storage = GetComponent(/datum/component/storage)
	. += span_notice("Запас: [storage.total_stack_amount()]/[FLOOR_REPLACER_CAPACITY] плиток. Настройки открываются активацией в руке. Alt-клик открывает содержимое.")
	. += span_notice("На грунте и решётках в космосе расходуется дополнительная плитка на обшивку. В пустом космосе устройство не работает. Утопленные, усиленные и специальные покрытия требуют обычных инструментов.")
	. += span_notice("Автоукладка: [auto_lay ? "включена" : "выключена"]. Размер области: [area_size]×[area_size].")
	if(upgrades & FLOOR_REPLACER_COOLING)
		. += span_notice("Установлен диск ускорения.")
	if(upgrades & FLOOR_REPLACER_DECALS)
		. += span_notice("Установлен диск сохранения декалей.")
	if(upgrades & FLOOR_REPLACER_AREA_3)
		. += span_notice("Установлен диск области 3×3.")
	if(upgrades & FLOOR_REPLACER_AREA_6)
		. += span_notice("Установлен диск области 6×6.")

/obj/item/storage/floor_replacer/attackby(obj/item/item, mob/user, params)
	if(istype(item, /obj/item/floor_replacer_upgrade))
		var/obj/item/floor_replacer_upgrade/disk = item
		if(!disk.upgrade || (upgrades & disk.upgrade))
			to_chat(user, span_warning("Это улучшение уже установлено."))
			return
		if(!user.temporarilyRemoveItemFromInventory(disk))
			return
		upgrades |= disk.upgrade
		if(upgrades & FLOOR_REPLACER_COOLING)
			attack_speed = FLOOR_REPLACER_FAST_DELAY
		playsound(src, 'sound/machines/click.ogg', 50, TRUE)
		to_chat(user, span_notice("Вы установили [disk] в [src]."))
		qdel(disk)
		return
	if(istype(item, /obj/item/stack/sheet/metal))
		var/obj/item/stack/sheet/metal/metal = item
		var/datum/component/storage/concrete/stack/storage = GetComponent(/datum/component/storage)
		if(metal.is_cyborg || HAS_TRAIT(metal, TRAIT_NODROP) || SEND_SIGNAL(src, COMSIG_IS_STORAGE_LOCKED, user, TRUE))
			return
		var/sheets = min(metal.get_amount(), round(storage.remaining_space() / FLOOR_REPLACER_TILES_PER_SHEET))
		if(sheets < 1)
			to_chat(user, span_warning("Для переработки листа нужно место ещё для четырёх плиток."))
			return
		if(!metal.use(sheets))
			return
		// Не создаём переполненную стопку: штатный Initialize разделяет её на обычные.
		var/amount_left = sheets * FLOOR_REPLACER_TILES_PER_SHEET
		var/obj/item/stack/tile/plasteel/tile_type = /obj/item/stack/tile/plasteel
		while(amount_left > 0)
			var/obj/item/stack/tile/plasteel/tiles = new(null, min(amount_left, initial(tile_type.max_amount)))
			amount_left -= tiles.get_amount()
			if(!storage.handle_item_insertion(tiles, TRUE))
				tiles.forceMove(user.drop_location())
		to_chat(user, span_notice("Вы переработали [sheets] листов металла в [sheets * FLOOR_REPLACER_TILES_PER_SHEET] плиток."))
		return
	return ..()

/obj/item/storage/floor_replacer/attack_self(mob/user)
	if(user.get_active_held_item() != src || user.incapacitated())
		return
	return ..()

/obj/item/storage/floor_replacer/ui_state(mob/user)
	return GLOB.hands_state

/obj/item/storage/floor_replacer/ui_interact(mob/user, datum/tgui/ui)
	if(user.get_active_held_item() != src || user.incapacitated() || SEND_SIGNAL(src, COMSIG_IS_STORAGE_LOCKED, user, TRUE))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "FloorReplacer", "Блюспейс-укладчик пола")
		ui.open()

/obj/item/storage/floor_replacer/ui_static_data(mob/user)
	var/list/decals = list()
	for(var/style in decal_styles)
		decals += list(list("id" = style, "label" = decal_styles[style]))
	return list("decals" = decals)

/obj/item/storage/floor_replacer/ui_data(mob/user)
	var/obj/item/stack/tile/selected = find_tiles()
	var/list/stacks = list()
	var/total = 0
	for(var/obj/item/stack/tile/tiles in contents)
		if(QDELETED(tiles))
			continue
		total += tiles.get_amount()
		stacks += list(list("id" = REF(tiles), "label" = tiles.name, "amount" = tiles.get_amount(), "selected" = tiles == selected))
	var/list/styles = list()
	if(selected)
		var/list/available_styles = selected.tile_reskin_types
		if(!length(available_styles))
			available_styles = list(selected.type)
		for(var/obj/item/stack/tile/style as anything in available_styles)
			styles += list(list("id" = "[style]", "label" = initial(style.name), "icon" = icon2base64html(style, sourceonly = TRUE)))
	return list(
		"total" = total,
		"capacity" = FLOOR_REPLACER_CAPACITY,
		"stacks" = stacks,
		"styles" = styles,
		"style" = "[selected_style]",
		"tile_color" = tile_color,
		"decal_color" = decal_color,
		"decal" = selected_decal,
		"direction" = lay_direction,
		"area_size" = area_size,
		"area_3" = !!(upgrades & (FLOOR_REPLACER_AREA_3 | FLOOR_REPLACER_AREA_6)),
		"area_6" = !!(upgrades & FLOOR_REPLACER_AREA_6),
		"cooling" = !!(upgrades & FLOOR_REPLACER_COOLING),
		"preserve_decals" = !!(upgrades & FLOOR_REPLACER_DECALS),
		"auto_lay" = auto_lay,
	)

/obj/item/storage/floor_replacer/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	var/mob/user = usr
	if(QDELETED(user) || user.get_active_held_item() != src || user.incapacitated() || busy || SEND_SIGNAL(src, COMSIG_IS_STORAGE_LOCKED, user, TRUE))
		return FALSE
	switch(action)
		if("select_stack", "eject")
			if(!istext(params["id"]))
				return FALSE
			var/obj/item/stack/tile/tiles = locate(params["id"]) in contents
			if(QDELETED(tiles) || !istype(tiles) || tiles.loc != src)
				return FALSE
			if(action == "eject")
				SEND_SIGNAL(src, COMSIG_TRY_STORAGE_TAKE, tiles, user.drop_location(), TRUE)
				return TRUE
			selected_tiles = WEAKREF(tiles)
			selected_stock_type = tiles.type
			selected_materials = tiles.mats_per_unit
			selected_style = tiles.type
		if("style")
			if(!istext(params["id"]))
				return FALSE
			var/obj/item/stack/tile/tiles = find_tiles()
			var/style = text2path(params["id"])
			if(!tiles || (style != tiles.type && !(style in tiles.tile_reskin_types)))
				return FALSE
			selected_style = style
		if("area")
			if(!isnum(params["size"]) && !istext(params["size"]))
				return FALSE
			var/size = isnum(params["size"]) ? params["size"] : text2num(params["size"])
			if(size != 1 && !(size == 3 && (upgrades & (FLOOR_REPLACER_AREA_3 | FLOOR_REPLACER_AREA_6))) && !(size == 6 && (upgrades & FLOOR_REPLACER_AREA_6)))
				return FALSE
			area_size = size
		if("direction")
			if(!isnum(params["direction"]) && !istext(params["direction"]))
				return FALSE
			var/direction = isnum(params["direction"]) ? params["direction"] : text2num(params["direction"])
			if(!(direction in GLOB.cardinals))
				return FALSE
			lay_direction = direction
		if("decal")
			if(!istext(params["id"]) || !(params["id"] in decal_styles))
				return FALSE
			selected_decal = params["id"]
		if("tile_color", "decal_color")
			var/new_color = tgui_input_color(user, "Выберите цвет.", "Настройка покрытия", action == "tile_color" ? (tile_color || COLOR_WHITE) : decal_color)
			if(QDELETED(src) || QDELETED(user) || user.get_active_held_item() != src || user.incapacitated() || SEND_SIGNAL(src, COMSIG_IS_STORAGE_LOCKED, user, TRUE) || !new_color)
				return FALSE
			if(action == "tile_color")
				tile_color = new_color
			else
				decal_color = new_color
		if("reset_color")
			tile_color = null
		if("auto_lay")
			if(auto_lay)
				stop_auto_lay()
			else
				auto_lay = TRUE
				auto_user = WEAKREF(user)
				RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(on_user_moved))
				RegisterSignal(user, list(COMSIG_MOB_CLIENT_LOGOUT, COMSIG_PARENT_QDELETING), PROC_REF(on_auto_user_lost))
		else
			return FALSE
	return TRUE

/obj/item/storage/floor_replacer/proc/find_tiles()
	var/obj/item/stack/tile/tiles = selected_tiles?.resolve()
	if(!QDELETED(tiles) && tiles.loc == src && tiles.get_amount() > 0)
		return tiles
	for(var/obj/item/stack/tile/candidate in contents)
		if(QDELETED(candidate) || candidate.get_amount() < 1 || (selected_stock_type && (candidate.type != selected_stock_type || candidate.mats_per_unit != selected_materials)))
			continue
		selected_tiles = WEAKREF(candidate)
		selected_stock_type = candidate.type
		selected_materials = candidate.mats_per_unit
		if(!selected_style)
			selected_style = candidate.type
		return candidate
	return null

/obj/item/storage/floor_replacer/proc/use_tiles(amount, consume = TRUE)
	var/available = 0
	for(var/obj/item/stack/tile/tiles in contents)
		if(!QDELETED(tiles) && tiles.type == selected_stock_type && tiles.mats_per_unit == selected_materials)
			available += tiles.get_amount()
	if(available < amount)
		return FALSE
	if(consume)
		while(amount > 0)
			var/obj/item/stack/tile/tiles = find_tiles()
			var/to_use = min(amount, tiles.get_amount())
			tiles.use(to_use)
			amount -= to_use
	return TRUE

/obj/item/storage/floor_replacer/equipped(mob/user, slot, initial = FALSE)
	. = ..()
	if(slot != ITEM_SLOT_HANDS)
		stop_auto_lay()

/obj/item/storage/floor_replacer/dropped(mob/user, silent = FALSE)
	stop_auto_lay()
	return ..()

/obj/item/storage/floor_replacer/proc/stop_auto_lay()
	var/mob/user = auto_user?.resolve()
	if(user)
		UnregisterSignal(user, list(COMSIG_MOVABLE_MOVED, COMSIG_MOB_CLIENT_LOGOUT, COMSIG_PARENT_QDELETING))
	auto_user = null
	auto_lay = FALSE

/obj/item/storage/floor_replacer/proc/on_auto_user_lost(datum/source)
	SIGNAL_HANDLER

	stop_auto_lay()

/obj/item/storage/floor_replacer/proc/on_device_moved(datum/source)
	SIGNAL_HANDLER

	if(auto_lay && loc != auto_user?.resolve())
		stop_auto_lay()

/obj/item/storage/floor_replacer/proc/on_user_moved(mob/user, atom/old_loc, direction, forced)
	SIGNAL_HANDLER

	if(!auto_lay || busy || forced || !isturf(old_loc) || !isturf(user.loc) || old_loc == user.loc || get_dist(old_loc, user.loc) != 1 || old_loc.z != user.z)
		return
	INVOKE_ASYNC(src, PROC_REF(lay_under_user), user, user.loc)

/obj/item/storage/floor_replacer/proc/lay_under_user(mob/user, turf/target)
	var/mob/living/living_user = user
	if(!auto_lay || busy || QDELETED(user) || !istype(living_user) || !user.client || user.loc != target || user.get_active_held_item() != src || user.incapacitated() || !CHECK_MOBILITY(living_user, MOBILITY_USE) || SEND_SIGNAL(src, COMSIG_IS_STORAGE_LOCKED, user, TRUE))
		return
	busy = TRUE
	// При ходьбе меняется только клетка под ногами, независимо от размера ручной области.
	if(replace_floor(target, user))
		add_fingerprint(user)
	busy = FALSE

/obj/item/storage/floor_replacer/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	if(!isturf(target) && (!isobj(target) || !isturf(target.loc) || target.density || target.level != 1))
		return
	var/turf/center = get_turf(target)
	var/mob/living/living_user = user
	if(busy || !istype(living_user) || !isturf(user.loc) || user.get_active_held_item() != src || user.incapacitated() || !CHECK_MOBILITY(living_user, MOBILITY_USE))
		return
	if(!(center in view(replace_range, user)) || world.time < next_replace || !CheckAttackCooldown(user, center))
		return
	if(SEND_SIGNAL(src, COMSIG_IS_STORAGE_LOCKED, user, TRUE))
		return
	if(!find_tiles())
		to_chat(user, span_warning("Активируйте [src] в руке и выберите загруженную плитку."))
		return
	busy = TRUE
	var/list/visible_turfs = view(replace_range, user)
	var/offset = round((area_size - 1) / 2)
	var/start_x = max(1, center.x - offset)
	var/start_y = max(1, center.y - offset)
	var/end_x = min(world.maxx, center.x - offset + area_size - 1)
	var/end_y = min(world.maxy, center.y - offset + area_size - 1)
	var/replaced = 0
	for(var/turf/floor in block(locate(start_x, start_y, center.z), locate(end_x, end_y, center.z)))
		if(!(floor in visible_turfs))
			continue
		if(replace_floor(floor, user, click_parameters))
			replaced++
	busy = FALSE
	if(!replaced)
		to_chat(user, span_warning("Не удалось уложить покрытие: проверьте запас выбранной плитки, опору и состояние пола. Специальные полы нужно разобрать вручную."))
		return
	next_replace = world.time + attack_speed
	add_fingerprint(user)
	ApplyAttackCooldown(user, center)
	user.Beam(center, icon_state = "rped_upgrade", time = 1 SECONDS)
	playsound(src, 'sound/items/pshoom.ogg', 40, TRUE)

/obj/item/storage/floor_replacer/proc/replace_floor(turf/target, mob/user, click_parameters)
	var/obj/item/stack/tile/tiles = find_tiles()
	if(!tiles || in_virtual_safe_zone(target))
		return FALSE
	var/obj/item/stack/tile/style = selected_style
	if(style != tiles.type && !(style in tiles.tile_reskin_types))
		return FALSE
	var/turf/new_floor_type = initial(style.turf_type)
	if(initial(style.is_cyborg) || !ispath(new_floor_type, /turf/open/floor) || initial(new_floor_type.turf_height) <= -TURF_HEIGHT_BLOCK_THRESHOLD)
		return FALSE
	// Штатная укладка переносит краску плитки, иначе сохраняет исходный цвет типа пола.
	var/expected_color = tile_color || tiles.atom_colours?[WASHABLE_COLOUR_PRIORITY] || initial(new_floor_type.color)
	var/target_x = target.x
	var/target_y = target.y
	var/target_z = target.z
	var/turf/open/floor/floor = target
	var/turf/open/floor/plating/plating
	var/needs_plating = FALSE
	var/obj/structure/lattice/support
	if(isspaceturf(target))
		var/turf/open/space/space = target
		support = locate(/obj/structure/lattice) in space
		if(!support || !space.CanBuildHere())
			return FALSE
		needs_plating = TRUE
	else if(istype(floor))
		// BYOND приводит HEX-цвет турфа к нижнему регистру, initial() сохраняет исходный.
		var/current_color = floor.atom_colours?[FIXED_COLOUR_PRIORITY]
		var/same_color = current_color == expected_color || (istext(current_color) && istext(expected_color) && lowertext(current_color) == lowertext(expected_color))
		if(floor.type == new_floor_type && !floor.broken && !floor.burnt && floor.dir == lay_direction && same_color)
			if(selected_decal == "none")
				return FALSE
			var/list/existing_decals = list()
			SEND_SIGNAL(floor, COMSIG_TURF_GET_DECALS, existing_decals)
			for(var/list/decal as anything in existing_decals)
				if(decal[2] == 'icons/turf/decals.dmi' && decal[3] == selected_decal && decal[4] == lay_direction && decal[6] == decal_color)
					return FALSE
		var/base_floor_type = islist(floor.baseturfs) ? floor.baseturfs[length(floor.baseturfs)] : floor.baseturfs
		if(istype(floor, /turf/open/floor/plating/asteroid) || istype(floor, /turf/open/floor/plating/dirt) || (istype(floor, /turf/open/floor/grass) && !ispath(base_floor_type, /turf/open/floor/plating)))
			needs_plating = TRUE
		else if(istype(floor, /turf/open/floor/plating))
			plating = floor
			if(plating.broken || plating.burnt || !plating.attachment_holes)
				return FALSE
		else if(!ispath(base_floor_type, /turf/open/floor/plating) || !ispath(floor.floor_tile, /obj/item/stack/tile) || istype(floor, /turf/open/floor/tram) || istype(floor, /turf/open/floor/holofloor))
			return FALSE
	else
		return FALSE
	for(var/obj/obstacle in target)
		if(obstacle.level == 1 && length(obstacle.buckled_mobs))
			return FALSE
	var/cost = needs_plating ? 2 : 1
	if(!use_tiles(cost, consume = FALSE))
		return FALSE
	var/list/decals
	if(upgrades & FLOOR_REPLACER_DECALS)
		decals = list()
		SEND_SIGNAL(target, COMSIG_TURF_GET_DECALS, decals)
	if(needs_plating)
		plating = target.PlaceOnTop(/turf/open/floor/plating, flags = CHANGETURF_INHERIT_AIR)
		if(support)
			qdel(support)
	else if(!plating)
		plating = floor.remove_tile(silent = TRUE)
	if(!istype(plating))
		return FALSE
	// Временная плитка задаёт выбранный внешний вид, не перекрашивая весь запас.
	// Две единицы не дают use(1) удалить её до переноса материалов, цвета и состояния лампы.
	var/obj/item/stack/tile/preview = new style(null, 2)
	preview.set_mats_per_unit(tiles.mats_per_unit)
	preview.atom_colours = tiles.atom_colours?.Copy()
	if(istype(tiles, /obj/item/stack/tile/light) && istype(preview, /obj/item/stack/tile/light))
		var/obj/item/stack/tile/light/source_light = tiles
		var/obj/item/stack/tile/light/preview_light = preview
		preview_light.state = source_light.state
	plating.attackby(preview, user, click_parameters)
	var/placed = preview.get_amount() == 1
	qdel(preview)
	var/turf/new_floor = locate(target_x, target_y, target_z)
	if(placed)
		use_tiles(cost)
		new_floor.setDir(lay_direction)
		if(tile_color)
			new_floor.add_atom_colour(tile_color, FIXED_COLOUR_PRIORITY)
	else if(needs_plating)
		// Даже при отказе штатной укладки созданная обшивка не должна быть бесплатной.
		use_tiles(1)
	for(var/list/decal as anything in decals)
		// _AddElement заменяет путь типа ссылкой на цель, поэтому передаём копию снимка.
		new_floor._AddElement(decal.Copy())
	if(placed && selected_decal != "none")
		new_floor.AddElement(/datum/element/decal, 'icons/turf/decals.dmi', selected_decal, lay_direction, CLEAN_STRONG, decal_color, TURF_DECAL_LAYER)
	return placed

/datum/component/storage/concrete/stack/floor_replacer
	max_combined_stack_amount = FLOOR_REPLACER_CAPACITY

/datum/component/storage/concrete/stack/floor_replacer/slave_can_insert_object(datum/component/storage/slave, obj/item/item, stop_messages = FALSE, mob/user)
	. = ..()
	var/obj/item/stack/tile/tiles = item
	if(!. || !istype(tiles) || tiles.is_cyborg)
		return FALSE
	if(tiles.get_amount() > remaining_space())
		if(!stop_messages)
			to_chat(user, span_warning("В укладчике недостаточно места для всей стопки. Максимум — [FLOOR_REPLACER_CAPACITY] плиток."))
		return FALSE

/datum/component/storage/concrete/stack/floor_replacer/_insert_physical_item(obj/item/I, override = FALSE)
	var/obj/item/stack/tile/tiles = I
	if(QDELETED(tiles) || !istype(tiles) || tiles.is_cyborg || tiles.get_amount() > remaining_space())
		return FALSE
	// Родитель объединяет стопки по merge_type, теряя варианты покрытия. Здесь храним их отдельно.
	tiles.forceMove(real_location())
	refresh_mob_views()
	return TRUE

/obj/item/floor_replacer_upgrade
	name = "floor replacer upgrade disk"
	desc = "Диск улучшения блюспейс-укладчика пола. Установите его, применив к устройству."
	icon = 'icons/obj/module.dmi'
	icon_state = "datadisk3"
	var/upgrade = NONE

/obj/item/floor_replacer_upgrade/cooling
	name = "floor replacer upgrade: enhanced cooling"
	desc = "Сокращает задержку между дистанционными укладками с 0,5 до 0,1 секунды."
	icon_state = "datadisk1"
	upgrade = FLOOR_REPLACER_COOLING

/obj/item/floor_replacer_upgrade/decals
	name = "floor replacer upgrade: decal preservation"
	desc = "Сохраняет прежние декоративные узоры, цвета и разметку при замене покрытия. Не сохраняет грязь и кровь."
	icon_state = "datadisk2"
	upgrade = FLOOR_REPLACER_DECALS

/obj/item/floor_replacer_upgrade/area_3
	name = "floor replacer upgrade: area 3x3"
	desc = "Открывает дистанционную укладку на площади 3×3. Каждый пол должен быть видимым и находиться в пределах дальности устройства."
	icon_state = "datadisk4"
	upgrade = FLOOR_REPLACER_AREA_3

/obj/item/floor_replacer_upgrade/area_6
	name = "floor replacer upgrade: area 6x6"
	desc = "Открывает дистанционную укладку на площадях 3×3 и 6×6. Каждый пол должен быть видимым и находиться в пределах дальности устройства."
	icon_state = "datadisk6"
	upgrade = FLOOR_REPLACER_AREA_6

#undef FLOOR_REPLACER_CAPACITY
#undef FLOOR_REPLACER_TILES_PER_SHEET
#undef FLOOR_REPLACER_COOLING
#undef FLOOR_REPLACER_DECALS
#undef FLOOR_REPLACER_AREA_3
#undef FLOOR_REPLACER_AREA_6
#undef FLOOR_REPLACER_DELAY
#undef FLOOR_REPLACER_FAST_DELAY
