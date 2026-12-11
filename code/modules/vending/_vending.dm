/*
 * Vending machine types - Can be found under /code/modules/vending/
 */

/*

/obj/machinery/vending/[vendors name here]   // --vending machine template   :)
	name = ""
	desc = ""
	icon = ''
	icon_state = ""
	products = list()
	contraband = list()
	premium = list()
*/

/// List of vending machines that players can restock, so only vending machines that are on station or don't have a unique condition.
GLOBAL_LIST_EMPTY(vending_machines_to_restock)

#define MAX_VENDING_INPUT_AMOUNT 30
#define CUSTOM_VENDOR_MAX_ITEMS 350
/**
 * # vending record datum
 *
 * A datum that represents a product that is vendable
 */
/datum/data/vending_product
	name = "generic"
	///Typepath of the product that is created when this record "sells"
	var/product_path = null
	///How many of this product we currently have
	var/amount = 0
	///How many we can store at maximum
	var/max_amount = 0
	///Does the item have a custom price override
	var/custom_price
	///Does the item have a custom premium price override
	var/custom_premium_price
	///Whether spessmen with an ID with an age below AGE_MINOR (20 by default) can buy this item
	var/age_restricted = FALSE
	/// The category the product was in, if any.
	/// Sourced directly from product_categories.
	var/category
	///List of items that have been returned to the vending machine.
	var/list/returned_products

/datum/data/vending_product/Destroy()
	if(returned_products)
		for(var/obj/item/product as anything in returned_products)
			UnregisterSignal(product, COMSIG_PARENT_QDELETING)
		returned_products = null
	return ..()

/// Кладёт возвращённый предмет в учёт и подписывается на его удаление. Без подписки предмет,
/// уничтоженный внутри автомата (а не выданный обратно), навсегда оставался записанным в
/// returned_products - это и держало его от сборки в прод-раунде.
/datum/data/vending_product/proc/track_returned_product(obj/item/product)
	LAZYADD(returned_products, product)
	RegisterSignal(product, COMSIG_PARENT_QDELETING, PROC_REF(on_returned_product_deleted))

/// Снимает предмет с учёта: выдан обратно игроку или вытряхнут при разборке.
/datum/data/vending_product/proc/untrack_returned_product(obj/item/product)
	if(!product)
		return
	UnregisterSignal(product, COMSIG_PARENT_QDELETING)
	LAZYREMOVE(returned_products, product)

/datum/data/vending_product/proc/on_returned_product_deleted(datum/source)
	SIGNAL_HANDLER
	LAZYREMOVE(returned_products, source)

/**
 * # vending machines
 *
 * Captalism in the year 2525, everything in a vending machine, even love
 */
/obj/machinery/vending
	name = "\improper Vendomat"
	desc = "Обыкновенный автомат для продажи."
	icon = 'icons/obj/vending.dmi'
	icon_state = "generic"
	layer = BELOW_OBJ_LAYER
	density = TRUE
	verb_say = "beeps"
	verb_ask = "beeps"
	verb_exclaim = "beeps"
	max_integrity = 300
	integrity_failure = 0.33
	armor_type = /datum/armor/mailmat_and_vending
	circuit = /obj/item/circuitboard/machine/vendor
	payment_department = ACCOUNT_SRV
	light_power = 0.5
	light_range = MINIMUM_USEFUL_LIGHT_RANGE
	/// Is the machine active (No sales pitches if off)!
	var/active = 1
	///Are we ready to vend?? Is it time??
	var/vend_ready = TRUE
	///Next world time to send a purchase message
	var/purchase_message_cooldown
	///The ref of the last mob to shop with us
	var/last_shopper
	var/tilted = FALSE
	var/tiltable = TRUE
	var/squish_damage = 75
	var/forcecrit = 0
	var/num_shards = 7
	var/list/pinned_mobs = list()
	///Icon for the maintenance panel overlay
	//var/panel_type = "panel1"

	/**
	  * List of products this machine sells
	  *
	  * form should be list(/type/path = amount, /type/path2 = amount2)
	  */
	var/list/products = list()

	/**
	 * List of products this machine sells, categorized.
	 * Can only be used as an alternative to `products`, not alongside it.
	 *
	 * Form should be list(
	 * 	"name" = "Category Name",
	 * 	"icon" = "UI Icon (Font Awesome or tgfont)",
	 * 	"products" = list(/type/path = amount, ...),
	 * )
	 */
	var/list/product_categories = null

	/**
	  * List of products this machine sells when you hack it
	  *
	  * form should be list(/type/path = amount, /type/path2 = amount2)
	  */
	var/list/contraband = list()

	/**
	  * List of premium products this machine sells
	  *
	  * form should be list(/type/path, /type/path2) as there is only ever one in stock
	  */
	var/list/premium = list()

	///String of slogans separated by semicolons, optional
	var/product_slogans = ""
	///String of small ad messages in the vending screen - random chance
	var/product_ads = ""

	var/list/product_records = list()
	var/list/hidden_records = list()
	var/list/coin_records = list()
	var/list/slogan_list = list()
	///Small ad messages in the vending screen - random chance of popping up whenever you open it
	var/list/small_ads = list()
	///Message sent post vend (Thank you for shopping!)
	var/vend_reply
	///Last world tick we sent a vent reply
	var/last_reply = 0
	///Last world tick we sent a slogan message out
	var/last_slogan = 0
	///How many ticks until we can send another
	var/slogan_delay = 6000
	///Timer for the next slogan attempt; slogans run on their own timer instead of per-tick dice so idle vendors can machine_sleep()
	var/slogan_timer_id
	///Icon when vending an item to the user
	var/icon_vend
	///Icon to flash when user is denied a vend
	var/icon_deny
	///World ticks the machine is electified for
	var/seconds_electrified = MACHINE_NOT_ELECTRIFIED
	///When this is TRUE, we fire items at customers! We're broken!
	var/shoot_inventory = FALSE
	///How likely this is to happen (prob 100) per second
	var/shoot_inventory_chance = 1
	//Stop spouting those godawful pitches!
	var/shut_up = FALSE
	///can we access the hidden inventory?
	var/extended_inventory = FALSE
	///Are we checking the users ID
	var/scan_id = TRUE
	///Coins that we accept?
	var/obj/item/coin/coin
	///Bills we accept?
	var/obj/item/stack/spacecash/bill
	///Default price of items if not overridden
	var/default_price = 25
	///Default price of premium items if not overridden
	var/extra_price = 50
	/// Индекс цен сектора, по которому посчитаны текущие цены
	var/last_price_index = 1
	///Whether our age check is currently functional
	var/age_restrictions = TRUE
	///cost multiplier per department or access
	var/list/cost_multiplier_per_dept = list()
	/**
	  * Is this item on station or not
	  *
	  * if it doesn't originate from off-station during mapload, everything is free
	  */
	var/onstation = TRUE //if it doesn't originate from off-station during mapload, everything is free
	///A variable to change on a per instance basis on the map that allows the instance to force cost and ID requirements
	var/onstation_override = FALSE //change this on the object on the map to override the onstation check. DO NOT APPLY THIS GLOBALLY.

	///ID's that can load this vending machine wtih refills
	var/list/canload_access_list


	var/list/vending_machine_input = list()
	///Display header on the input view
	var/input_display_header = "Custom Vendor"

	//The type of refill canisters used by this machine.
	var/obj/item/vending_refill/refill_canister = null

	/// how many items have been inserted in a vendor
	var/loaded_items = 0

	///Name of lighting mask for the vending machine
	var/light_mask = "new-light-mask"

	/// used for narcing on underages
	var/obj/item/radio/Radio

	// BLUEMOON EDIT START - возможность кастомных звуков покупки
	/// Custom vending sound
	var/vending_sound = 'sound/machines/machine_vend.ogg'
	/// Will vending sound vary
	var/vending_sound_vary = TRUE
	// BLUEMOON EDIT END

/**
 * Initialize the vending machine
 *
 * Builds the vending machine inventory, sets up slogans and other such misc work
 *
 * This also sets the onstation var to:
 * * FALSE - if the machine was maploaded on a zlevel that doesn't pass the is_station_level check
 * * TRUE - all other cases
 */
/obj/machinery/vending/Initialize(mapload)
	var/build_inv = FALSE
	if(!refill_canister)
		circuit = null
		build_inv = TRUE
	. = ..()
	set_wires(new /datum/wires/vending(src))

	if(build_inv) //non-constructable vending machine
		build_products_from_categories()
		build_inventories()

	slogan_list = splittext(product_slogans, ";")
	slogan_list -= "" // vendors without slogans must not arm a pointless slogan timer
	// So not all machines speak at the exact same time.
	// The first time this machine says something will be at slogantime + this random value,
	// so if slogantime is 10 minutes, it will say it at somewhere between 10 and 20 minutes after the machine is crated.
	last_slogan = world.time + rand(0, slogan_delay)
	schedule_slogan()
	power_change()

	if(onstation_override) //overrides the checks if true.
		onstation = TRUE
		return
	if(mapload) //check if it was initially created off station during mapload.
		if(!is_station_level(z))
			onstation = FALSE
			if(circuit)
				circuit.onstation = onstation //sync up the circuit so the pricing schema is carried over if it's reconstructed.

	else if(circuit && (circuit.onstation != onstation)) //check if they're not the same to minimize the amount of edited values.
		onstation = circuit.onstation //if it was constructed outside mapload, sync the vendor up with the circuit's var so you can't bypass price requirements by moving / reconstructing it off station.
	if(onstation && !onstation_override)
		GLOB.vending_machines_to_restock += src //We need to keep track of the final onstation vending machines so we can keep them restocked.
	Radio = new /obj/item/radio(src)
	Radio.listening = 0

/obj/machinery/vending/Destroy()
	deltimer(slogan_timer_id)
	slogan_timer_id = null
	QDEL_NULL(wires)
	QDEL_NULL(coin)
	QDEL_NULL(bill)
	QDEL_NULL(Radio)
	QDEL_LIST(product_records)
	QDEL_LIST(hidden_records)
	QDEL_LIST(coin_records)
	GLOB.vending_machines_to_restock -= src
	return ..()

/obj/machinery/vending/can_speak()
	return !shut_up

//Better would be to make constructable child
/obj/machinery/vending/RefreshParts()
	SHOULD_CALL_PARENT(FALSE)
	if(!component_parts)
		return

	build_products_from_categories()

	QDEL_LIST(product_records)
	QDEL_LIST(hidden_records)
	QDEL_LIST(coin_records)

	build_inventories(start_empty = TRUE)

	for(var/obj/item/vending_refill/VR in component_parts)
		restock(VR)

/obj/machinery/vending/deconstruct(disassembled = TRUE)
	if(!refill_canister) //the non constructable vendors drop metal instead of a machine frame.
		if(!(flags_1 & NODECONSTRUCT_1))
			new /obj/item/stack/sheet/metal(loc, 3)
		qdel(src)
	else
		..()

/obj/machinery/vending/update_appearance(updates=ALL)
	. = ..()
	if(machine_stat & BROKEN)
		set_light(0)
		return
	set_light(powered() ? MINIMUM_USEFUL_LIGHT_RANGE : 0)


/obj/machinery/vending/update_icon_state()
	if(machine_stat & BROKEN)
		icon_state = "[initial(icon_state)]-broken"
		return ..()
	icon_state = "[initial(icon_state)][powered() ? null : "-off"]"
	return ..()


/obj/machinery/vending/update_overlays()
	. = ..()
	if(!light_mask)
		return
	if(light_mask && !(machine_stat & BROKEN) && powered())
		. += emissive_appearance(icon, light_mask, offset_spokesman = src)

/obj/machinery/vending/obj_break(damage_flag)
	. = ..()
	if(!.)
		return

	var/dump_amount = 0
	var/found_anything = TRUE
	while (found_anything)
		found_anything = FALSE
		for(var/record in shuffle(product_records))
			var/datum/data/vending_product/R = record

			//first dump any of the items that have been returned, in case they contain the nuke disk or something
			// Снапшот: снятие с учёта правит тот же список, а правка по ходу for() сдвигает
			// индекс и пропускает элементы - часть возвращённого не вытряхивалась вообще.
			for(var/obj/returned_obj_to_dump as anything in LAZYCOPY(R.returned_products))
				R.untrack_returned_product(returned_obj_to_dump)
				returned_obj_to_dump.forceMove(get_turf(src))
				step(returned_obj_to_dump, pick(GLOB.alldirs))
				R.amount--

			if(R.amount <= 0) //Try to use a record that actually has something to dump.
				continue
			var/dump_path = R.product_path
			if(!dump_path)
				continue
			R.amount--
			// busting open a vendor will destroy some of the contents
			if(found_anything && prob(80))
				continue

			var/obj/obj_to_dump = new dump_path(loc)
			step(obj_to_dump, pick(GLOB.alldirs))
			found_anything = TRUE
			dump_amount++
			if (dump_amount >= 16)
				return

GLOBAL_LIST_EMPTY(vending_products)
/**
 * Build the inventory of the vending machine from it's product and record lists
 *
 * This builds up a full set of /datum/data/vending_products from the product list of the vending machine type
 * Arguments:
 * * productlist - the list of products that need to be converted
 * * recordlist - the list containing /datum/data/vending_product datums
 * * categories - A list in the format of product_categories to source category from
 * * startempty - should we set vending_product record amount from the product list (so it's prefilled at roundstart)
 */
/obj/machinery/vending/proc/build_inventory(list/productlist, list/recordlist, list/categories, start_empty = FALSE)
	last_price_index = SSeconomy.price_index()
	default_price = round(initial(default_price) * last_price_index)
	extra_price = round(initial(extra_price) * last_price_index)

	var/list/product_to_category = list()
	for (var/list/category as anything in categories)
		var/list/products = category["products"]
		for (var/product_key in products)
			product_to_category[product_key] = category

	for(var/typepath in productlist)
		var/amount = productlist[typepath]
		if(isnull(amount))
			amount = 0

		var/obj/item/temp = typepath
		var/datum/data/vending_product/R = new /datum/data/vending_product()
		GLOB.vending_products[typepath] = 1
		R.name = initial(temp.name)
		R.product_path = typepath
		if(!start_empty)
			R.amount = amount
		R.max_amount = amount
		///Prices of vending machines are all increased uniformly.
		R.custom_price = round(initial(temp.custom_price) * last_price_index)
		R.custom_premium_price = round(initial(temp.custom_premium_price) * last_price_index)
		//R.age_restricted = initial(temp.age_restricted)
		R.category = product_to_category[typepath]
		recordlist += R

/obj/machinery/vending/proc/build_inventories(start_empty)
	build_inventory(products, product_records, product_categories, start_empty)
	build_inventory(contraband, hidden_records, create_categories_from(contraband, "mask", "Контрабанда"), start_empty)
	build_inventory(premium, coin_records, create_categories_from(premium, "coins", "Премиум"), start_empty)

/obj/machinery/vending/proc/create_categories_from(products, icon, name)
	return list(list(
		"name" = name,
		"icon" = icon,
		"products" = products,
	))

/obj/machinery/vending/proc/build_products_from_categories()
	if (isnull(product_categories))
		return

	products = list()

	for (var/list/category in product_categories)
		var/list/category_products = category["products"]
		for (var/product_key in category_products)
			products[product_key] += category_products[product_key]

/// Пересчёт всех цен автомата по текущему индексу цен сектора.
/obj/machinery/vending/proc/refresh_prices()
	reset_prices(product_records, coin_records + hidden_records)

/**
 * Reassign the prices of the vending machine from the sector price index, as provided by SSeconomy
 *
 * This rebuilds both /datum/data/vending_products lists for premium and standard products based on their most relevant pricing values.
 * Arguments:
 * * recordlist - the list of standard product datums in the vendor to refresh their prices.
 * * premiumlist - the list of premium product datums in the vendor to refresh their prices.
 */
/obj/machinery/vending/proc/reset_prices(list/recordlist, list/premiumlist)
	last_price_index = SSeconomy.price_index()
	default_price = round(initial(default_price) * last_price_index)
	extra_price = round(initial(extra_price) * last_price_index)
	for(var/datum/data/vending_product/record as anything in recordlist)
		var/obj/item/potential_product = record.product_path
		record.custom_price = round(initial(potential_product.custom_price) * last_price_index)
	for(var/datum/data/vending_product/record as anything in premiumlist)
		var/obj/item/potential_product = record.product_path
		var/premium_sanity = round(initial(potential_product.custom_premium_price))
		if(premium_sanity)
			record.custom_premium_price = round(premium_sanity * last_price_index)
			continue
		//For some ungodly reason, some premium only items only have a custom_price
		record.custom_premium_price = round(extra_price + (initial(potential_product.custom_price) * (last_price_index - 1)))

/**
 * Refill a vending machine from a refill canister
 *
 * This takes the products from the refill canister and then fills the products,contraband and premium product categories
 *
 * Arguments:
 * * canister - the vending canister we are refilling from
 */
/obj/machinery/vending/proc/restock(obj/item/vending_refill/canister)
	if (!canister.products)
		canister.products = products.Copy()
	if (!canister.contraband)
		canister.contraband = contraband.Copy()
	if (!canister.premium)
		canister.premium = premium.Copy()

	. = 0

	if (isnull(canister.product_categories) && !isnull(product_categories))
		canister.product_categories = product_categories.Copy()

	if (!isnull(canister.product_categories))
		var/list/products_unwrapped = list()
		for (var/list/category as anything in canister.product_categories)
			var/list/products = category["products"]
			for (var/product_key in products)
				products_unwrapped[product_key] += products[product_key]

		. += refill_inventory(products_unwrapped, product_records)
	else
		. += refill_inventory(canister.products, product_records)

	. += refill_inventory(canister.contraband, hidden_records)
	. += refill_inventory(canister.premium, coin_records)

	return .

/**
 * Refill our inventory from the passed in product list into the record list
 *
 * Arguments:
 * * productlist - list of types -> amount
 * * recordlist - existing record datums
 */
/obj/machinery/vending/proc/refill_inventory(list/productlist, list/recordlist)
	. = 0
	for(var/R in recordlist)
		var/datum/data/vending_product/record = R
		var/diff = min(record.max_amount - record.amount, productlist[record.product_path])
		if (diff)
			productlist[record.product_path] -= diff
			record.amount += diff
			. += diff

/**
 * Set up a refill canister that matches this machines products
 *
 * This is used when the machine is deconstructed, so the items aren't "lost"
 */
/obj/machinery/vending/proc/update_canister()
	if (!component_parts)
		return

	var/obj/item/vending_refill/R = locate() in component_parts
	if (!R)
		CRASH("Constructible vending machine did not have a refill canister")

	unbuild_inventory_into(product_records, R.products, R.product_categories)

	R.contraband = unbuild_inventory(hidden_records)
	R.premium = unbuild_inventory(coin_records)

/**
 * Given a record list, go through and and return a list of type -> amount
 */
/obj/machinery/vending/proc/unbuild_inventory(list/recordlist)
	. = list()
	for(var/R in recordlist)
		var/datum/data/vending_product/record = R
		.[record.product_path] += record.amount

/// Put stuff in product_categories if the products have a category, otherwise put them in products
/obj/machinery/vending/proc/unbuild_inventory_into(list/product_records, list/products, list/product_categories)
	products?.Cut()
	product_categories?.Cut()

	var/others_have_category = null

	var/list/categories_to_index = list()

	for (var/datum/data/vending_product/record as anything in product_records)
		var/list/category = record.category
		var/has_category = !isnull(category)

		if (isnull(others_have_category))
			others_have_category = has_category
		else if (others_have_category != has_category)
			if (has_category)
				WARNING("[record.product_path] in [type] has a category, but other products don't")
			else
				WARNING("[record.product_path] in [type] does not have a category, but other products do")

			continue

		if (has_category)
			var/index = categories_to_index.Find(category)

			if (index)
				var/list/category_in_list = product_categories[index]
				var/list/products_in_category = category_in_list["products"]
				products_in_category[record.product_path] += record.amount
			else
				categories_to_index += list(category)
				index = categories_to_index.len

				var/list/category_clone = category.Copy()

				var/list/initial_product_list = list()
				initial_product_list[record.product_path] = record.amount
				category_clone["products"] = initial_product_list

				product_categories += list(category_clone)
		else
			products[record.product_path] = record.amount

/**
 * Returns the total amount of items in the vending machine based on the product records and premium records, but not contraband
 */
/obj/machinery/vending/proc/total_loaded_stock()
	var/total = 0
	for(var/datum/data/vending_product/record as anything in product_records + coin_records)
		total += record.amount
	return total

/**
 * Returns the total amount of items in the vending machine based on the product records and premium records, but not contraband
 */
/obj/machinery/vending/proc/total_max_stock()
	var/total_max = 0
	for(var/datum/data/vending_product/record as anything in product_records + coin_records)
		total_max += record.max_amount
	return total_max

/obj/machinery/vending/crowbar_act(mob/living/user, obj/item/I)
	if(!component_parts)
		return FALSE
	default_deconstruction_crowbar(I)
	return TRUE

/obj/machinery/vending/wrench_act(mob/living/user, obj/item/tool)
	. = ..()
	if(!panel_open)
		return FALSE
	if(default_unfasten_wrench(user, tool, time = 6 SECONDS))
		unbuckle_all_mobs(TRUE)
		return TOOL_ACT_TOOLTYPE_SUCCESS
	return FALSE

/obj/machinery/vending/screwdriver_act(mob/living/user, obj/item/I)
	if(..())
		return TRUE
	if(anchored)
		default_deconstruction_screwdriver(user, icon_state, icon_state, I)
		update_appearance()
	else
		to_chat(user, span_warning("Для начала нужно закрепить [src]."))
	return TRUE

/obj/machinery/vending/attackby(obj/item/I, mob/living/user, params)
	if(panel_open && is_wire_tool(I))
		wires.interact(user)
		return

	if(refill_canister && istype(I, refill_canister))
		if (!panel_open)
			to_chat(user, span_warning("Для начала следует открутить панель техобслуживания!"))
		else if (machine_stat & (BROKEN|NOPOWER))
			to_chat(user, span_notice("[src] не отвечает на запросы."))
		else
			//if the panel is open we attempt to refill the machine
			var/obj/item/vending_refill/canister = I
			if(canister.get_part_rating() == 0)
				to_chat(user, span_warning("[canister] опустошена!"))
			else
				// instantiate canister if needed
				var/transferred = restock(canister)
				if(transferred)
					to_chat(user, span_notice("Вы загрузили [transferred] шт. предметов в [src]."))
				else
					to_chat(user, span_warning("Нечего пополнять!"))
			return
	if(compartmentLoadAccessCheck(user) && !SEND_SIGNAL(user, COMSIG_COMBAT_MODE_CHECK, COMBAT_MODE_ACTIVE))
		if(!is_operational())
			return
		if(!panel_open && canLoadItem(I))
			if(loadingAttempt(I, user))
				return STOP_ATTACK_PROC_CHAIN

		// На всякий случай тут нет проверки на panel_open
		if(istype(I, /obj/item/storage/bag)) //trays USUALLY
			var/obj/item/storage/T = I
			var/loaded = 0
			var/denied_items = 0
			for(var/obj/item/the_item in T.contents)
				if(contents.len >= MAX_VENDING_INPUT_AMOUNT) // no more than 30 item can fit inside, legacy from snack vending although not sure why it exists
					to_chat(user, span_warning("Внутреннее пространство [src] заполнено."))
					break
				if(canLoadItem(the_item) && loadingAttempt(the_item,user))
					SEND_SIGNAL(T, COMSIG_TRY_STORAGE_TAKE, the_item, src, TRUE)
					loaded++
				else
					denied_items++
			if(denied_items)
				to_chat(user, span_warning("[src] отклонил некоторые вещи!"))
			if(loaded)
				to_chat(user, span_notice("ВЫ ВСТАВИЛИ [loaded] шт. предметов внутрь [src]."))
			return STOP_ATTACK_PROC_CHAIN

	. = ..()
	if(tiltable && !tilted && I.force && obj_integrity <= max_integrity * 0.80)
		switch(rand(1, 100))
			if(1 to 5)
				freebie(user, 3)
			if(6 to 15)
				freebie(user, 2)
			if(16 to 25)
				freebie(user, 1)
			if(26 to 75)
				return
			if(76 to 90)
				tilt(user)
			if(91 to 100)
				tilt(user, crit=TRUE)

/obj/machinery/vending/proc/freebie(mob/fatty, freebies)
	visible_message(span_notice("[src] раздаёт [freebies > 1 ? "несколько бесплатных товаров" : "бесплатный товар"]!"))

	for(var/i in 1 to freebies)
		playsound(src, vending_sound, 50, TRUE, extrarange = -3)
		for(var/datum/data/vending_product/R in shuffle(product_records))

			if(R.amount <= 0) //Try to use a record that actually has something to dump.
				continue
			var/dump_path = R.product_path
			if(!dump_path)
				continue
			if(R.amount > LAZYLEN(R.returned_products)) //always give out new stuff that costs before free returned stuff, because of the risk getting gibbed involved
				new dump_path(get_turf(src))
			else
				var/obj/returned_obj_to_dump = LAZYACCESS(R.returned_products, LAZYLEN(R.returned_products)) //first in, last out
				R.untrack_returned_product(returned_obj_to_dump)
				returned_obj_to_dump.forceMove(get_turf(src))
			R.amount--
			break

///Tilts ontop of the atom supplied, if crit is true some extra shit can happen. Returns TRUE if it dealt damage to something.
/obj/machinery/vending/proc/tilt(atom/fatty, crit=FALSE)
	if(QDELETED(src) || !has_gravity(src))
		return
	visible_message(span_danger("[src] опрокидывается!"))
	tilted = TRUE
	panel_open = TRUE
	set_anchored(FALSE)
	layer = ABOVE_MOB_LAYER

	var/crit_case
	if(crit)
		crit_case = rand(1,6)

	if(forcecrit)
		crit_case = forcecrit

	. = FALSE

	if(in_range(fatty, src))
		for(var/mob/living/L in get_turf(fatty))
			var/was_alive = (L.stat != DEAD)
			//var/mob/living/carbon/C = L  (BLUEMOON CHANGE никогда не доверяй такой конструкции (причина рантаймов на 3 типе падения))

			// SEND_SIGNAL(L, COMSIG_ON_VENDOR_CRUSH)

			//BLUEMOON CHANGE START 100% проверяем, что мы пытаемся это сделать с карбном, а не кем-либо ещё
			if(istype(L, /mob/living/carbon))

				var/mob/living/carbon/C = L
			//BLUEMOON CHANGE END
				var/crit_rebate = 0 // lessen the normal damage we deal for some of the crits

				if(crit_case < 5) // the body/head asplode case has its own description
					C.visible_message(span_danger("[C] раздавлен [src]!"), \
						span_userdanger("Вы раздавлены [src]!"))

				switch(crit_case) // only carbons can have the fun crits
					if(1) // shatter their legs and bleed 'em
						crit_rebate = 60
						C.bleed(150)
						var/obj/item/bodypart/l_leg/l = C.get_bodypart(BODY_ZONE_L_LEG)
						if(l)
							l.receive_damage(brute=200, updating_health=TRUE)
						var/obj/item/bodypart/r_leg/r = C.get_bodypart(BODY_ZONE_R_LEG)
						if(r)
							r.receive_damage(brute=200, updating_health=TRUE)
						if(l || r)
							C.visible_message(span_danger("Ноги [C] дробятся с ужасающим хрустом!"), \
								span_userdanger("Ваши ноги дробятся с ужасающим хрустом!"))
					if(2) // pin them beneath the machine until someone untilts it
						forceMove(get_turf(C))
						buckle_mob(C, force=TRUE)
						C.visible_message(span_danger("[C] придавлен[C.ru_a()] [src]!"), \
							span_userdanger("Вы придавлены под [src]!"))
					if(3) // glass candy
						crit_rebate = 50
						for(var/i = 0, i < num_shards, i++)
							var/obj/item/shard/shard = new /obj/item/shard(get_turf(C))
							shard.embedding = list(embed_chance = 100, ignore_throwspeed_threshold = TRUE, impact_pain_mult=1, pain_chance=5)
							shard.updateEmbedding()
							C.hitby(shard, skipcatch = TRUE, hitpush = FALSE)
							shard.embedding = list()
							shard.updateEmbedding()
					if(4) // paralyze this binch
						// the new paraplegic gets like 4 lines of losing their legs so skip them
						visible_message(span_danger("Позвоночник [C] ломается с ужасным звуком!"), ignored_mobs = list(C))
						C.gain_trauma(/datum/brain_trauma/severe/paralysis/spinesnapped)
					if(5) // limb squish!
						for(var/i in C.bodyparts)
							var/obj/item/bodypart/squish_part = i
							if(squish_part.is_organic_limb())
								var/type_wound = pick(list(/datum/wound/blunt/critical, /datum/wound/blunt/severe, /datum/wound/blunt/moderate))
								squish_part.force_wound_upwards(type_wound)
							else
								squish_part.receive_damage(brute=30)
						C.visible_message(span_danger("Тело [C] искалечено массой [src]!"), \
							span_userdanger("Ваше тело искалечено массой [src]!"))
					if(6) // skull squish!
						var/obj/item/bodypart/head/O = C.get_bodypart(BODY_ZONE_HEAD)
						if(O)
							C.visible_message(span_danger("[O] взрывается фонтаном мозгов и крови под [src]!"), \
								span_userdanger("Ёб тв-"))
							O.dismember()
							O.drop_organs()
							qdel(O)
							new /obj/effect/gibspawner/human/bodypartless(get_turf(C))

				if(prob(30))
					C.apply_damage(max(0, squish_damage - crit_rebate), forced=TRUE, spread_damage=TRUE) // the 30% chance to spread the damage means you escape breaking any bones
				else
					C.take_bodypart_damage((squish_damage - crit_rebate)*0.5, wound_bonus = 5) // otherwise, deal it to 2 random limbs (or the same one) which will likely shatter something
					C.take_bodypart_damage((squish_damage - crit_rebate)*0.5, wound_bonus = 5)
				C.AddElement(/datum/element/squish, 80 SECONDS)
			else
				L.visible_message(span_danger("[L] раздавлен [src]!"), \
				span_userdanger("Вы раздавлены [src]!"))
				L.apply_damage(squish_damage, forced=TRUE)
				if(crit_case)
					L.apply_damage(squish_damage, forced=TRUE)
			if(was_alive && L.stat == DEAD && L.client)
				L.client.give_award(/datum/award/achievement/misc/vendor_squish, L) // good job losing a fight with an inanimate object idiot

			L.Paralyze(60)
			L.emote("realagony")
			. = TRUE
			playsound(L, 'sound/effects/blobattack.ogg', 40, TRUE)
			playsound(L, 'sound/effects/splat.ogg', 50, TRUE)

	var/matrix/M = matrix()
	M.Turn(pick(90, 270))
	transform = M

	if(get_turf(fatty) != get_turf(src))
		throw_at(get_turf(fatty), 1, 1, spin=FALSE) //, quickstart=FALSE)

/obj/machinery/vending/proc/untilt(mob/user)
	if(user)
		user.visible_message(span_notice("[user] ставит на место [src]."), \
			span_notice("Вы поставили на место [src]."))

	unbuckle_all_mobs(TRUE)

	tilted = FALSE
	layer = initial(layer)

	var/matrix/M = matrix()
	M.Turn(0)
	transform = M

/obj/machinery/vending/proc/loadingAttempt(obj/item/I, mob/user)
	. = TRUE
	if(!user.transferItemToLoc(I, src))
		return FALSE
	to_chat(user, span_notice("Вы вставили [I] внутрь приёмного слота [src]."))

	for(var/datum/data/vending_product/product_datum in product_records + coin_records + hidden_records)
		if(I.type == product_datum.product_path)
			product_datum.amount++
			product_datum.track_returned_product(I)
			return

	if(vending_machine_input[format_text(I.name)])
		vending_machine_input[format_text(I.name)]++
	else
		vending_machine_input[format_text(I.name)] = 1
	loaded_items++

/obj/machinery/vending/unbuckle_mob(mob/living/buckled_mob, force = FALSE, can_fall = TRUE)
	if(!force)
		return
	. = ..()

/**
 * Is the passed in user allowed to load this vending machines compartments
 *
 * Arguments:
 * * user - mob that is doing the loading of the vending machine
 */
/obj/machinery/vending/proc/compartmentLoadAccessCheck(mob/user)
	if(!canload_access_list)
		return TRUE
	else
		var/do_you_have_access = FALSE
		var/req_access_txt_holder = req_access_txt
		for(var/i in canload_access_list)
			req_access_txt = i
			if(!allowed(user) && !(obj_flags & EMAGGED) && scan_id)
				continue
			else
				do_you_have_access = TRUE
				break //you passed don't bother looping anymore
		req_access_txt = req_access_txt_holder // revert to normal (before the proc ran)
		if(do_you_have_access)
			return TRUE
		else
			to_chat(user, span_warning("Приёмный слот и[src] мигает красным: в доступе отказано."))
			return FALSE

/obj/machinery/vending/exchange_parts(mob/user, obj/item/storage/part_replacer/W)
	if(!istype(W))
		return FALSE
	if((flags_1 & NODECONSTRUCT_1) && !W.works_from_distance)
		return FALSE
	if(!component_parts || !refill_canister)
		return FALSE

	var/moved = 0
	if(panel_open || W.works_from_distance)
		if(W.works_from_distance)
			to_chat(user, display_parts(user))
		for(var/I in W)
			if(istype(I, refill_canister))
				moved += restock(I)
	else
		to_chat(user, display_parts(user))
	if(moved)
		to_chat(user, span_notice("[moved] шт. товара пополнено."))
		W.play_rped_sound()
	return TRUE

/obj/machinery/vending/on_deconstruction()
	update_canister()
	. = ..()

/obj/machinery/vending/emag_act(mob/user)
	if(obj_flags & EMAGGED)
		return
	obj_flags |= EMAGGED
	to_chat(user, span_notice("Вы взломали ограничения на товары [src]."))

/obj/machinery/vending/_try_interact(mob/user)
	if(seconds_electrified && !(machine_stat & NOPOWER))
		if(shock(user, 100))
			return

	if(tilted && !user.buckled && !isAI(user))
		to_chat(user, span_notice("Вы начали ставить на место [src]."))
		if(do_after(user, 50, target=src))
			untilt(user)
		return

	return ..()

/obj/machinery/vending/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/spritesheet_batched/vending),
	)

/obj/machinery/vending/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Vending", name)
		ui.open()

/obj/machinery/vending/ui_static_data(mob/user)
	var/list/data = list()
	data["onstation"] = onstation
	data["department"] = payment_department
	data["jobDiscount"] = DEPARTMENT_DISCOUNT
	data["product_records"] = list()

	var/list/categories = list()

	data["product_records"] = collect_records_for_static_data(product_records, categories, user)
	data["coin_records"] = collect_records_for_static_data(coin_records, categories, user, premium = TRUE)
	data["hidden_records"] = collect_records_for_static_data(hidden_records, categories, user, premium = TRUE)

	data["categories"] = categories

	return data

/obj/machinery/vending/proc/collect_records_for_static_data(list/records, list/categories, mob/user, premium)
	var/static/list/default_category = list(
		"name" = "Ассортимент",
		"icon" = "cart-shopping",
	)
	// Переводим подпись для зрителя, сохраняя ключ категории и исходный ассортимент.
	var/static/list/category_translations = list(
		"Ассортимент" = list("Inventory", "Ассортимент"),
		"Премиум" = list("Premium", "Премиум"),
		"Контрабанда" = list("Contraband", "Контрабанда"),
		"Kitchen Utensils" = list("Kitchen Utensils", "Кухонные принадлежности"),
		"Eating Utensils" = list("Eating Utensils", "Столовые приборы"),
		"Dinnerware" = list("Dinnerware", "Посуда"),
		"Condiments" = list("Condiments", "Приправы"),
		"Recipes" = list("Recipes", "Рецепты"),
		"Costumes" = list("Costumes", "Костюмы"),
		"Supernatural" = list("Supernatural", "Сверхъестественное"),
		"Entertainers" = list("Entertainers", "Артисты"),
		"Fancy" = list("Fancy", "Нарядное"),
		"Animals" = list("Animals", "Животные"),
		"Service" = list("Service", "Сервис"),
		"Other" = list("Other", "Прочее"),
		"Alcoholic" = list("Alcoholic", "Алкоголь"),
		"Non-Alcoholic" = list("Non-Alcoholic", "Безалкогольное"),
		"Glassware" = list("Glassware", "Бокалы"),
		"General" = list("General", "Основное"),
		"Head" = list("Head", "Головные уборы"),
		"Accessories" = list("Accessories", "Аксессуары"),
		"Under" = list("Under", "Униформа"),
		"Suits & Skirts" = list("Suits & Skirts", "Костюмы и юбки"),
		"Shoes" = list("Shoes", "Обувь"),
		"Special" = list("Special", "Особое"),
		"Backpacks" = list("Backpacks", "Рюкзаки"),
		"Undershirt" = list("Undershirt", "Майки"),
		"Underwear" = list("Underwear", "Бельё"),
		"Undersocks" = list("Undersocks", "Носки"),
		"Roleplay Clothing" = list("Roleplay Clothing", "Ролевая одежда"),
		"BDSM and Restraints" = list("BDSM and Restraints", "БДСМ и фиксаторы"),
		"Latex and Fetish" = list("Latex and Fetish", "Латекс и фетиш"),
		"Toys and Devices" = list("Toys and Devices", "Игрушки и устройства"),
		"Medications and Protection" = list("Medications and Protection", "Медицина и защита"),
		"Miscellaneous" = list("Miscellaneous", "Прочее"),
		"MOD parts" = list("MOD parts", "Детали МОД"),
		"Дробовики" = list("Shotguns", "Дробовики"),
		"SMG" = list("SMGs", "Пистолеты-пулемёты"),
		"Тяжёлое оружие" = list("Heavy Weapons", "Тяжёлое оружие"),
		"Пистолеты" = list("Pistols", "Пистолеты"),
		"Ближнее оружие" = list("Melee Weapons", "Ближнее оружие"),
		"Боевые искусства" = list("Martial Arts", "Боевые искусства"),
		"Медикаменты" = list("Medication", "Медикаменты"),
		"Fruits" = list("Fruits", "Фрукты"),
		"Vegetables" = list("Vegetables", "Овощи"),
		"Flowers" = list("Flowers", "Цветы"),
		"Cards" = list("Cards", "Карты"),
		"Art" = list("Art", "Творчество"),
		"cosmetic" = list("Cosmetics", "Косметика"),
	)
	var/datum/preferences/lang_prefs = user?.client?.prefs
	var/is_russian = lang_prefs?.use_modern_translations && lang_prefs?.modern_ui_language == 1

	var/list/out_records = list()

	for (var/datum/data/vending_product/record as anything in records)
		var/list/static_record = list(
			path = replacetext(replacetext("[record.product_path]", "/obj/item/", ""), "/", "-"),
			name = record.name,
			price = premium ? (record.custom_premium_price || extra_price) : (record.custom_price || default_price),
			max_amount = record.max_amount,
			ref = REF(record),
		)

		var/list/category = record.category || default_category
		if (!isnull(category))
			if (!(category["name"] in categories))
				var/list/labels = category_translations[category["name"]]
				categories[category["name"]] = list(
					"name" = labels ? labels[is_russian ? 2 : 1] : category["name"],
					"icon" = category["icon"],
				)

			static_record["category"] = category["name"]

		if (premium)
			static_record["premium"] = TRUE

		out_records += list(static_record)

	return out_records

/obj/machinery/vending/proc/append_stock_data(list/stock, list/free_stock, list/records)
	for(var/datum/data/vending_product/product_record as anything in records)
		var/record_ref = REF(product_record)
		stock[record_ref] = product_record.amount
		if(product_record.returned_products)
			free_stock[record_ref] = TRUE

/obj/machinery/vending/proc/collect_stock_data()
	var/list/stock = list()
	var/list/free_stock = list()
	append_stock_data(stock, free_stock, product_records)
	append_stock_data(stock, free_stock, coin_records)
	append_stock_data(stock, free_stock, hidden_records)
	return list(
		"stock" = stock,
		"free_stock" = free_stock,
	)

/obj/machinery/vending/ui_data(mob/user)
	. = list("user" = null)
	.["vending_layout"] = user.client?.prefs?.get_vending_layout(type) || "grid"
	var/obj/item/card/id/C
	if(iscyborg(user) || isAI(user) || isdrone(user))
		var/datum/bank_account/Civ = SSeconomy.get_dep_account(ACCOUNT_SCI)
		.["user"] = list()
		.["user"]["name"] = user.name
		.["user"]["cash"] = Civ.account_balance
		.["user"]["job"] = "Silicon"
		.["user"]["department"] = Civ.account_holder
	else if(isliving(user))
		var/mob/living/L = user
		C = L.get_idcard(TRUE)
	if(C?.registered_account)
		.["user"] = list()
		.["user"]["name"] = C.registered_account.account_holder
		.["user"]["cash"] = C.registered_account.account_balance
		if(C.registered_account.account_job)
			.["user"]["job"] = C.registered_account.account_job.title
			.["user"]["department"] = C.registered_account.account_job.paycheck_department
		else
			.["user"]["job"] = "БЕЗ РАБОТЫ"
			.["user"]["department"] = DEPARTMENT_UNASSIGNED
	// Ключ - REF записи (он же ref в статик-данных): имена товаров не уникальны,
	// и запись с совпадающим именем перекрывала чужой остаток - цифра в UI замирала.
	var/list/stock_data = collect_stock_data()
	.["stock"] = stock_data["stock"]
	.["free_stock"] = stock_data["free_stock"]

	.["extended_inventory"] = extended_inventory

/obj/machinery/vending/ui_act(action, params)
	. = ..()
	if(.)
		return
	switch(action)
		if("vend")
			. = vend(params)
		if("set_vending_layout")
			usr.client?.prefs?.set_vending_layout(type, params["layout"])
			return TRUE

/obj/machinery/vending/proc/can_vend(user, silent=FALSE)
	. = FALSE
	if(!vend_ready)
		return
	if(panel_open)
		to_chat(user, span_warning("The vending machine cannot dispense products while its service panel is open!"))
		return
	return TRUE


/obj/machinery/vending/proc/vend(list/params)
	. = TRUE
	if(!can_vend(usr))
		return
	vend_ready = FALSE //One thing at a time!!
	var/silicon_customer = FALSE
	if(iscyborg(usr) || isAI(usr) || isdrone(usr))
		silicon_customer = TRUE
	var/datum/data/vending_product/R = locate(params["ref"])
	var/list/record_to_check = product_records + coin_records
	if(extended_inventory)
		record_to_check = product_records + coin_records + hidden_records
	if(!R || !istype(R) || !R.product_path)
		vend_ready = TRUE
		return
	var/price_to_use = default_price
	if(R.custom_price)
		price_to_use = R.custom_price
	if(R in hidden_records)
		if(!extended_inventory)
			vend_ready = TRUE
			return
	else if (!(R in record_to_check))
		vend_ready = TRUE
		message_admins("Vending machine exploit attempted by [ADMIN_LOOKUPFLW(usr)]!")
		return
	if (R.amount <= 0)
		say("Запасы [R.name] распроданы.")
		flick(icon_deny,src)
		vend_ready = TRUE
		return
	if(onstation)
		var/obj/item/card/id/C
		var/datum/bank_account/account
		if(!silicon_customer)
			if(isliving(usr))
				var/mob/living/L = usr
				C = L.get_idcard(TRUE)
			if(!C)
				say("ID-карты не обнаружено.")
				flick(icon_deny,src)
				vend_ready = TRUE
				return
			else if (!C.registered_account)
				say("Банковского аккаунта не обнаружено.")
				flick(icon_deny,src)
				vend_ready = TRUE
				return
			/*else if(!C.registered_account.account_job)
				say("Departmental accounts have been blacklisted from personal expenses due to embezzlement.")
				flick(icon_deny, src)
				vend_ready = TRUE
				return */
		//else if(age_restrictions && R.age_restricted && (!C.registered_age || C.registered_age < AGE_MINOR))
		//	say("You are not of legal age to purchase [R.name].")
		//	flick(icon_deny,src)
		//	vend_ready = TRUE
		//	return
			account = C.registered_account
		else
			account = SSeconomy.get_dep_account(ACCOUNT_SCI)

		if(account?.account_job && account?.account_job.paycheck_department == payment_department)
			price_to_use = max(round(price_to_use * DEPARTMENT_DISCOUNT), 1) //No longer free, but signifigantly cheaper.
		var/premium = coin_records.Find(R) || hidden_records.Find(R)
		if(premium)
			price_to_use = R.custom_premium_price ? R.custom_premium_price : extra_price
		if(LAZYLEN(R.returned_products))
			price_to_use = 0 //returned items are free

		if(price_to_use)
			if(!econ_amount_valid(price_to_use))
				say("Некорректная цена товара. Покупка невозможна.")
				vend_ready = TRUE
				return
			if(!account?.has_money(price_to_use) || account.state == ACCOUNT_FROZEN)
				say(account?.state == ACCOUNT_FROZEN ? "Счёт заморожен финансовым аудитом, покупка невозможна." : "Недостаточно средств для покупки [R.name].")
				flick(icon_deny,src)
				vend_ready = TRUE
				return
			var/datum/bank_account/owner = SSeconomy.get_dep_account(payment_department)
			var/sink_share = premium ? SSeconomy.settings.vend_premium_sink_share : SSeconomy.settings.vend_wholesale_share
			var/wholesale = owner ? round(price_to_use * sink_share / 100) : price_to_use
			var/memo = "Покупка: [R.name]"
			if(owner && owner != account)
				SSeconomy.move(account, owner, price_to_use - wholesale, ECON_VEND, usr, memo)
			account.debit(wholesale, ECON_VEND_WHOLESALE, usr, memo)
			SSblackbox.record_feedback("amount", "vending_spent", price_to_use)
			//SSeconomy.track_purchase(account, price_to_use, name)
			log_econ("[price_to_use] credits were inserted into [src] by [account?.account_holder] to buy [R].")
	if(last_shopper != REF(usr) || purchase_message_cooldown < world.time)
		say("Благодарим вас за покупки у [src]!")
		purchase_message_cooldown = world.time + 5 SECONDS
		//This is not the best practice, but it's safe enough here since the chances of two people using a machine with the same ref in 5 seconds is fuck low
		last_shopper = REF(usr)
	use_power(active_power_usage)
	if(icon_vend) //Show the vending animation if needed
		flick(icon_vend,src)
	playsound(src, vending_sound, 50, TRUE, extrarange = -3)
	var/obj/item/vended_item
	if(!LAZYLEN(R.returned_products)) //always give out free returned stuff first, e.g. to avoid walling a traitor objective in a bag behind paid items
		vended_item = new R.product_path(get_turf(src))
		econ_mark_vended(vended_item, price_to_use)
	else
		vended_item = LAZYACCESS(R.returned_products, LAZYLEN(R.returned_products)) //first in, last out
		R.untrack_returned_product(vended_item)
		vended_item.forceMove(get_turf(src))
	R.amount--
	if(usr.CanReach(src) && usr.put_in_hands(vended_item))
		to_chat(usr, span_notice("Вы достали [R.name] из слота."))
	else
		to_chat(usr, span_warning("[capitalize(R.name)] падает на землю!"))
	SSblackbox.record_feedback("nested tally", "vending_machine_usage", 1, list("[type]", "[R.product_path]"))
	vend_ready = TRUE

/obj/machinery/vending/process(delta_time)
	if(machine_stat & (BROKEN|NOPOWER))
		return PROCESS_KILL
	if(!active)
		return

	if(seconds_electrified > MACHINE_NOT_ELECTRIFIED)
		seconds_electrified--

	if(shoot_inventory && DT_PROB(shoot_inventory_chance, delta_time))
		throw_item()

	// slogans run on their own timer (schedule_slogan()); with no countdown and no item-flinging
	// left there is nothing per-tick to do until the wires get pulsed again
	if(seconds_electrified <= MACHINE_NOT_ELECTRIFIED && !shoot_inventory)
		return machine_sleep()

///Arms the timer for the next slogan attempt. Replaces the old per-fire dice roll: waits out the
///slogan cooldown, then a random tail that mimics the old 2.5%-per-fire geometric wait.
/obj/machinery/vending/proc/schedule_slogan()
	if(slogan_timer_id || shut_up || !length(slogan_list))
		return
	var/delay = max(last_slogan + slogan_delay - world.time, 0) + rand(2 SECONDS, 80 SECONDS)
	slogan_timer_id = addtimer(CALLBACK(src, PROC_REF(slogan_tick)), delay, TIMER_STOPPABLE)

/obj/machinery/vending/proc/slogan_tick()
	slogan_timer_id = null
	if(shut_up || !length(slogan_list))
		return
	if(active && !(machine_stat & (BROKEN|NOPOWER)))
		speak(pick(slogan_list))
		last_slogan = world.time
	schedule_slogan()
/**
 * Speak the given message verbally
 *
 * Checks if the machine is powered and the message exists
 *
 * Arguments:
 * * message - the message to speak
 */
/obj/machinery/vending/proc/speak(message)
	if(machine_stat & (BROKEN|NOPOWER))
		return
	if(!message)
		return

	say(message)

/obj/machinery/vending/power_change()
	. = ..()
	if(powered())
		if(machine_sleeping)
			machine_wake()
		else // revive vendors process() killed outright on power loss
			START_PROCESSING(SSmachines, src)

//Somebody cut an important wire and now we're following a new definition of "pitch."
/**
 * Throw an item from our internal inventory out in front of us
 *
 * This is called when we are hacked, it selects a random product from the records that has an amount > 0
 * This item is then created and tossed out in front of us with a visible message
 */
/obj/machinery/vending/proc/throw_item()
	var/obj/throw_item = null
	var/mob/living/target = locate() in view(7,src)
	if(!target)
		return FALSE

	for(var/datum/data/vending_product/R in shuffle(product_records))
		if(R.amount <= 0) //Try to use a record that actually has something to dump.
			continue
		var/dump_path = R.product_path
		if(!dump_path)
			continue
		if(R.amount > LAZYLEN(R.returned_products)) //always throw new stuff that costs before free returned stuff, because of the hacking effort and time between throws involved
			throw_item = new dump_path(loc)
		else
			throw_item = LAZYACCESS(R.returned_products, LAZYLEN(R.returned_products)) //first in, last out
			throw_item.forceMove(loc)
			R.untrack_returned_product(throw_item)
		R.amount--
		break
	if(!throw_item)
		return FALSE

	pre_throw(throw_item)

	throw_item.throw_at(target, 16, 3)
	visible_message(span_danger("[src] запускает [throw_item] прямо в [target]!"))
	return TRUE
/**
 * A callback called before an item is tossed out
 *
 * Override this if you need to do any special case handling
 *
 * Arguments:
 * * I - obj/item being thrown
 */
/obj/machinery/vending/proc/pre_throw(obj/item/I)
	return
/**
 * Shock the passed in user
 *
 * This checks we have power and that the passed in prob is passed, then generates some sparks
 * and calls electrocute_mob on the user
 *
 * Arguments:
 * * user - the user to shock
 * * prb - probability the shock happens
 */
/obj/machinery/vending/proc/shock(mob/living/user, prb)
	if(!istype(user) || machine_stat & (BROKEN|NOPOWER)) // unpowered, no shock
		return FALSE
	if(!prob(prb))
		return FALSE
	do_sparks(5, TRUE, src)
	var/check_range = TRUE
	if(electrocute_mob(user, get_area(src), src, 0.7, check_range))
		return TRUE
	else
		return FALSE
/**
 * Are we able to load the item passed in
 *
 * Arguments:
 * * I - the item being loaded
 * * user - the user doing the loading
 */
/obj/machinery/vending/proc/canLoadItem(obj/item/I, mob/user)
	if((I.type in products) || (I.type in premium) || (I.type in contraband))
		return TRUE
	to_chat(user, span_warning("[src] не принимает [I]!"))
	return FALSE

/obj/machinery/vending/hitby(atom/movable/AM, skipcatch, hitpush, blocked, datum/thrownthing/throwingdatum)
	. = ..()
	var/mob/living/L = AM
	if(tilted || !istype(L) || !prob(20 * (throwingdatum.speed - L.throw_speed))) // hulk throw = +20%, neckgrab throw = +20%
		return

	tilt(L)

/obj/machinery/vending/attack_tk_grab(mob/user)
	to_chat(user, span_warning("[src] сопротивляется вашей ментальной хватке!"))

///Crush the mob that the vending machine got thrown at
// /obj/machinery/vending/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
// 	if(isliving(hit_atom) && !tilted) //  BLUEMOON EDIT вендор не падает когда он уже упал.
// 		tilt(fatty=hit_atom)
// 	return ..()

/obj/machinery/vending/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	if(isliving(hit_atom))
		tilt(fatty=hit_atom)
	return ..()

/obj/machinery/vending/custom
	name = "Custom Vendor"
	icon_state = "custom"
	icon_deny = "custom-deny"
	max_integrity = 400
	payment_department = NO_FREEBIES
	light_mask = "custom-light-mask"
	refill_canister = /obj/item/vending_refill/custom
	/// where the money is sent
	var/datum/bank_account/linked_account
	/// world.time конца аренды; после него прилавок не продаёт, пока аренду не продлят
	var/rented_until = 0
	/// max number of items that the custom vendor can hold
	var/max_loaded_items = CUSTOM_VENDOR_MAX_ITEMS
	/// Base64 cache of custom icons.
	var/list/base64_cache = list()
	//panel_type = "panel20"

/obj/machinery/vending/custom/examine(mob/user)
	. = ..()
	. += rent_examine()
	. += span_notice("[rentable ? "Арендатор" : "Владелец"] может изменить имя, рекламу и слоган ручкой.")

/obj/machinery/vending/custom/compartmentLoadAccessCheck(mob/user)
	. = FALSE
	if(!isliving(user))
		return FALSE
	var/mob/living/living_user = user
	var/obj/item/card/id/id_card = living_user.get_idcard(FALSE)
	if(id_card?.registered_account && id_card.registered_account == linked_account)
		return TRUE

/obj/machinery/vending/custom/canLoadItem(obj/item/I, mob/user)
	. = FALSE
	if(I.flags_1 & HOLOGRAM_1 || I.item_flags & ABSTRACT)
		say("Этот автомат не может принимать ненастоящие предметы.")
		return
	if(loaded_items >= max_loaded_items)
		say("Слишком много предметов в хранилище.")
		return
	if(isstack(I))
		say("Незакреплённые предметы могут создавать проблемы, попробуйте обернуть их упаковочной бумагой.")
		return
	if(I.custom_price)
		return TRUE

/obj/machinery/vending/custom/ui_interact(mob/user)
	if(!linked_account)
		balloon_alert(user, rentable ? "прилавок не арендован" : "автомат ни к кому не привязан")
		return FALSE
	return ..()

/obj/machinery/vending/custom/ui_data(mob/user)
	. = ..()
	.["access"] = compartmentLoadAccessCheck(user)
	.["vending_machine_input"] = list()
	for (var/O in vending_machine_input)
		if(vending_machine_input[O] > 0)
			var/base64
			var/price = 0
			for(var/obj/T in contents)
				if(format_text(T.name) == O)
					price = T.custom_price
					if(!base64)
						if(base64_cache[T.type])
							base64 = base64_cache[T.type]
						else
							base64 = icon2base64(getFlatIcon(T, no_anim=TRUE))
							base64_cache[T.type] = base64
					break
			var/list/data = list(
				name = O,
				price = price,
				img = base64,
				amount = vending_machine_input[O]
			)
			.["vending_machine_input"] += list(data)

/obj/machinery/vending/custom/ui_act(action, params)
	. = ..()
	if(.)
		return
	switch(action)
		if("dispense")
			if(isliving(usr) || iscyborg(usr) || isAI(usr) || isdrone(usr))
				vend_act(usr, params["item"])
			vend_ready = TRUE
			return TRUE

/obj/machinery/vending/custom/attackby(obj/item/I, mob/user, params)
	var/obj/item/card/id/swiped = I.GetID()
	if(swiped && isliving(user) && user.a_intent != INTENT_HARM)
		stall_swipe(user, swiped)
		return

	if(!linked_account)
		var/obj/item/card/id/held_card = (!rentable && isliving(user)) ? user.get_idcard(TRUE) : null
		if(held_card)
			claim_free(held_card.registered_account)
		else
			say(rentable ? "Прилавок не арендован: проведите по нему ID-картой, чтобы арендовать." : "Автомат ни к кому не привязан: проведите по нему ID-картой с личным счётом.")

	if(compartmentLoadAccessCheck(user))
		if(istype(I, /obj/item/pen))
			var/static/list/options = list("Имя", "Описание", "Слоганы")
			var/choice = tgui_input_list(user, "Что требуется изменить?", "Изменение маркетинга", options)
			var/some_input
			if(QDELETED(user) || !Adjacent(user))
				return
			switch(choice)
				if("Имя")
					some_input = tgui_input_text(user, "Укажите имя", "Имя", name, 20)
					if(!some_input)
						return
					name = capitalize(some_input)
				if("Описание")
					some_input = tgui_input_text(user, "Укажите описание", "Описание", desc, 60, TRUE, TRUE)
					if(!some_input)
						return
					desc = capitalize(some_input)
				if("Слоганы")
					var/static/list/slogan_options = list("Добавить", "Удалить", "Очистить все")
					while(choice && choice != "Очистить все" && !QDELETED(user) && Adjacent(user))
						some_input = null
						choice = tgui_input_list(user, "Что требуется изменить?", "Изменение слоганов", slogan_options)
						if(QDELETED(user) || !Adjacent(user))
							return
						switch(choice)
							if("Добавить")
								some_input = tgui_input_text(user, "Укажите слоган", "Новый слоган", max_length = 60)
								if(!some_input)
									continue
								slogan_list += capitalize(some_input)
								schedule_slogan()
							if("Удалить")
								if(!LAZYLEN(slogan_list))
									to_chat(user, span_warning("Нет слоганов для удаления"))
									continue
								choice = tgui_input_list(user, "Какой слоган удалить?", "Удаление слогана", slogan_list)
								if(!choice)
									continue
								slogan_list -= choice
							if("Очистить все")
								if(!LAZYLEN(slogan_list))
									to_chat(user, span_warning("Нет слоганов для удаления"))
									continue
								slogan_list.Cut()
			return

	return ..()

/obj/machinery/vending/custom/crowbar_act(mob/living/user, obj/item/I)
	if(linked_account) // Можно разобрать, но только если это владелец или нет аккаунта
		var/obj/item/card/id/C = user.get_idcard(FALSE)
		if(!istype(C) || C.registered_account != linked_account)
			return
	return ..()

/obj/machinery/vending/custom/deconstruct(disassembled)
	var/turf/T = get_turf(src)
	. = ..()
	if(T && !disassembled)
		explosion(T, devastation_range = -1, light_impact_range = 3)

/obj/machinery/vending/custom/Destroy()
	unbuckle_all_mobs(TRUE)
	var/turf/T = get_turf(src)
	if(T)
		for(var/obj/item/I in contents)
			I.forceMove(T)
	set_renter(null, 0)
	GLOB.econ_rental_stalls -= src
	return ..()

/**
 * Vends an item to the user. Handles all the logic:
 * Updating stock, account transactions, alerting users.
 * @return -- TRUE if a valid condition was met, FALSE otherwise.
 */
/obj/machinery/vending/custom/proc/vend_act(mob/living/user, choice)
	if(!vend_ready)
		return
	var/obj/item/dispensed_item
	var/obj/item/card/id/id_card = user.get_idcard(TRUE)
	vend_ready = FALSE
	if(!id_card || !id_card.registered_account)
		balloon_alert(usr, "ID-карты не обнаружено.")
		flick(icon_deny, src)
		return TRUE
	var/datum/bank_account/payee = id_card.registered_account
	for(var/obj/stock in contents)
		if(format_text(stock.name) == choice)
			dispensed_item = stock
			break
	if(!dispensed_item)
		return FALSE
	/// Charges the user if its not the owner
	if(!compartmentLoadAccessCheck(user))
		if(!can_sell())
			say("Аренда прилавка закончилась, продажи закрыты.")
			flick(icon_deny, src)
			return TRUE
		var/payment_problem = SSeconomy.personal_account_problem(payee, TRUE)
		if(payment_problem)
			to_chat(user, span_warning(payment_problem))
			flick(icon_deny, src)
			return TRUE
		payment_problem = SSeconomy.personal_account_problem(linked_account, FALSE)
		if(payment_problem)
			say("Продажа невозможна. [payment_problem]")
			flick(icon_deny, src)
			return TRUE
		if(!SSeconomy.move(payee, linked_account, dispensed_item.custom_price, ECON_PURCHASE, user, "Покупка: [dispensed_item]"))
			balloon_alert(user, "Недостаточно средств")
			return TRUE
		//linked_account.bank_talk("[payee.account_holder] made a [dispensed_item.custom_price]cr purchase at your custom vendor.")
		/// Log the transaction
		SSblackbox.record_feedback("amount", "vending_spent", dispensed_item.custom_price)
		log_econ("[dispensed_item.custom_price] credits were spent on [src] buying a \
		[dispensed_item] by [payee.account_holder], owned by [linked_account.account_holder].")
		/// Make an alert
		if(last_shopper != REF(usr) || purchase_message_cooldown < world.time)
			say("Спасибо за ваше покровительство, [user]!")
			purchase_message_cooldown = world.time + 5 SECONDS
			last_shopper = REF(usr)
	/// Remove the item
	loaded_items--
	use_power(active_power_usage)
	vending_machine_input[choice] = max(vending_machine_input[choice] - 1, 0)
	if(user.CanReach(src) && user.put_in_hands(dispensed_item))
		to_chat(user, span_notice("Вы взяли [dispensed_item.name] из слота."))
	else
		if(dispensed_item.loc == src)
			dispensed_item.forceMove(drop_location())
		to_chat(user, span_warning("[capitalize(dispensed_item.name)] падает на землю!"))
	return TRUE

/obj/machinery/vending/custom/unbreakable
	name = "Indestructible Vendor"
	resistance_flags = INDESTRUCTIBLE

/obj/item/vending_refill/custom
	machine_name = "Custom Vendor"
	icon_state = "refill_custom"
	custom_premium_price = PRICE_ABOVE_NORMAL

/obj/item/price_tagger
	name = "price tagger"
	desc = "Этот инструмент нужен для выставления цен на товары в автоматах продажи."
	icon = 'icons/obj/device.dmi'
	icon_state = "pricetagger"
	custom_premium_price = PRICE_ABOVE_NORMAL * 0.5
	///the price of the item
	var/price = 1

/obj/item/price_tagger/attack_self(mob/user)
	if(loc != user)
		to_chat(user, span_warning("Вы должны держать оценщик для продолжения!"))
		return
	var/chosen_price = tgui_input_number(user, "Set price", "Price", price)
	if(!chosen_price || QDELETED(user) || QDELETED(src) || !user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK) || loc != user)
		return
	price = chosen_price
	to_chat(user, span_notice(" The [src] будет выставлять ценник в [price] кр."))

/obj/item/price_tagger/afterattack(atom/target, mob/user, proximity)
	. = ..()
	if(!proximity)
		return
	if(isitem(target))
		var/obj/item/I = target
		I.custom_price = price
		to_chat(user, span_notice("Вы проставили ценник на [I] в [price] кр."))

/obj/machinery/vending/custom/greed //name and like decided by the spawn
	icon_state = "greed"
	icon_deny = "greed-deny"
	//panel_type = "panel4"
	max_integrity = 700
	max_loaded_items = CUSTOM_VENDOR_MAX_ITEMS*2
	light_mask = "greed-light-mask"
	custom_materials = list(/datum/material/gold = MINERAL_MATERIAL_AMOUNT * 5)

/obj/machinery/vending/custom/greed/Initialize(mapload)
	. = ..()
	//starts in a state where you can move it
	panel_open = TRUE
	set_anchored(FALSE)
	add_overlay("[initial(icon_state)]-panel")
	//and references the deity
	name = "[GLOB.deity]'s Consecrated Vendor"
	desc = "A vending machine created by [GLOB.deity]."
	slogan_list = list("[GLOB.deity] says: It's your divine right to buy!")
	schedule_slogan() // parent Initialize ran with an empty slogan_list and armed nothing
	add_filter("vending_outline", 9, list("type" = "outline", "color" = COLOR_VERY_SOFT_YELLOW))
	add_filter("vending_rays", 10, list("type" = "rays", "size" = 35, "color" = COLOR_VIVID_YELLOW))

#undef MAX_VENDING_INPUT_AMOUNT
#undef CUSTOM_VENDOR_MAX_ITEMS
