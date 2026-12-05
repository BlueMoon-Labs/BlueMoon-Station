/obj/machinery/forge_vendor
	name = "forge supply terminal"
	desc = "Терминал снабжения кузнечного цеха. Принимает кузнечные очки за работу и выдаёт расходники, детали и лутбоксы."
	icon = 'icons/obj/vending.dmi'
	icon_state = "engivend"
	density = TRUE
	anchored = TRUE
	layer = BELOW_OBJ_LAYER
	use_power = IDLE_POWER_USE
	idle_power_usage = 20
	circuit = /obj/item/circuitboard/machine/forge_vendor

	var/list/product_records = list()
	var/list/stock = list()
	var/list/product_icons = list()
	var/last_message = "Терминал готов к работе."

/obj/machinery/forge_vendor/Initialize(mapload)
	. = ..()
	product_records = list(
		list("id" = "coal", "name" = "Уголь", "desc" = "Пять кусков топлива для горна.", "path" = /obj/item/stack/sheet/mineral/coal, "amount" = 5, "price" = 8, "stock" = 10, "category" = "Расходники"),
		list("id" = "metal", "name" = "Металл", "desc" = "Пять листов металла.", "path" = /obj/item/stack/sheet/metal, "amount" = 5, "price" = 12, "stock" = 8, "category" = "Расходники"),
		list("id" = "leather", "name" = "Кожа", "desc" = "Два листа кожи для брони.", "path" = /obj/item/stack/sheet/leather, "amount" = 2, "price" = 10, "stock" = 6, "category" = "Расходники"),
		list("id" = "cloth", "name" = "Ткань", "desc" = "Два листа ткани для подкладки.", "path" = /obj/item/stack/sheet/cloth, "amount" = 2, "price" = 8, "stock" = 6, "category" = "Расходники"),
		list("id" = "manipulator", "name" = "Манипулятор", "desc" = "Деталь для модуля привода.", "path" = /obj/item/stock_parts/manipulator, "amount" = 1, "price" = 20, "stock" = 3, "category" = "Детали"),
		list("id" = "micro_laser", "name" = "Микро-лазер", "desc" = "Деталь для модуля стабилизатора.", "path" = /obj/item/stock_parts/micro_laser, "amount" = 1, "price" = 20, "stock" = 3, "category" = "Детали"),
		list("id" = "matter_bin", "name" = "Контейнер", "desc" = "Деталь для модуля резервуара.", "path" = /obj/item/stock_parts/matter_bin, "amount" = 1, "price" = 15, "stock" = 3, "category" = "Детали"),
		list("id" = "lootbox", "name" = "Кузнечный лутбокс", "desc" = "Случайное кованое изделие. Открывается в руке.", "path" = /obj/item/forge_lootbox, "amount" = 1, "price" = 35, "stock" = 3, "category" = "Особое"),
		list("id" = "trophy_lootbox", "name" = "Трофейный лутбокс", "desc" = "Высококачественное снаряжение или уникальный модуль. Дорогая награда мастера.", "path" = /obj/item/forge_lootbox/trophy, "amount" = 1, "price" = 150, "stock" = 1, "category" = "Особое"),
		list("id" = "credits", "name" = "Кредиты 100", "desc" = "Пачка наличных для сделок вне кузницы.", "path" = /obj/item/stack/spacecash/c100, "amount" = 1, "price" = 25, "stock" = 5, "category" = "Особое"),
		list("id" = "blueprint", "name" = "Случайный чертёж", "desc" = "Схема редкого изделия. Может открыть новый рецепт.", "path" = /obj/item/forge_blueprint, "amount" = 1, "price" = 60, "stock" = 2, "category" = "Особое"),
		list("id" = "handbook", "name" = "Forge Handbook", "desc" = "Полное руководство по ковке, заточке и развитию мастера.", "path" = /obj/item/forge_handbook, "amount" = 1, "price" = 0, "stock" = 5, "category" = "Особое"),
		list("id" = "upgrade_speed", "name" = "Модуль привода", "desc" = "Ускоряет работу кузнечного оборудования.", "path" = /obj/item/forge_upgrade/speed, "amount" = 1, "price" = 45, "stock" = 2, "category" = "Особое"),
		list("id" = "upgrade_precision", "name" = "Модуль стабилизатора", "desc" = "Расширяет точные зоны оборудования.", "path" = /obj/item/forge_upgrade/precision, "amount" = 1, "price" = 45, "stock" = 2, "category" = "Особое"),
		list("id" = "upgrade_capacity", "name" = "Модуль резервуара", "desc" = "Увеличивает запасы топлива, реагентов и воды.", "path" = /obj/item/forge_upgrade/capacity, "amount" = 1, "price" = 45, "stock" = 2, "category" = "Особое"),
	)
	for(var/list/product in product_records)
		stock[product["id"]] = product["stock"]
		var/product_path = product["path"]
		var/obj/item/temp = new product_path()
		var/icon/flat = getFlatIcon(temp, no_anim = TRUE)
		if(flat)
			product_icons[product["id"]] = icon2base64_scaled(flat, 1)
		qdel(temp)

/obj/machinery/forge_vendor/attack_hand(mob/user)
	ui_interact(user)
	return TRUE

/obj/machinery/forge_vendor/proc/find_product(product_id)
	for(var/list/product in product_records)
		if(product["id"] == product_id)
			return product
	return null

/obj/machinery/forge_vendor/proc/spawn_product(list/product, mob/user)
	var/product_path = product["path"]
	var/amount = isnull(product["amount"]) ? 1 : product["amount"]
	var/obj/item/spawned
	if(ispath(product_path, /obj/item/stack))
		spawned = new product_path(get_turf(src), amount)
	else
		spawned = new product_path(get_turf(src))
	if(!spawned)
		return null
	if(user && user.put_in_hands(spawned))
		to_chat(user, span_notice("Вы получаете [spawned] из [src]."))
	else
		var/turf/drop_turf = get_turf(user)
		if(!drop_turf)
			drop_turf = get_turf(src)
		spawned.forceMove(drop_turf)
		visible_message(span_notice("[src] выдаёт [spawned]."))
	return spawned

/obj/machinery/forge_vendor/examine(mob/user)
	. = ..()
	var/datum/forge_codex/codex = get_forge_codex(user)
	. += span_notice("Кузнечных очков: <b>[codex ? codex.forge_points : 0]</b>.")
	. += span_notice("Очки начисляются за каждую завершённую работу над изделием.")

/obj/machinery/forge_vendor/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ForgeVendor", "Кузнечный терминал")
		ui.open()

/obj/machinery/forge_vendor/ui_data(mob/user)
	. = list()
	var/datum/forge_codex/codex = get_forge_codex(user)
	var/points = codex ? codex.forge_points : 0
	.["points"] = points
	.["message"] = last_message
	.["products"] = list()
	for(var/list/product in product_records)
		var/product_stock = isnull(stock[product["id"]]) ? 0 : stock[product["id"]]
		.["products"] += list(list(
			"id" = product["id"],
			"name" = product["name"],
			"desc" = product["desc"],
			"price" = product["price"],
			"stock" = product_stock,
			"category" = product["category"],
			"amount" = isnull(product["amount"]) ? 1 : product["amount"],
			"icon" = product_icons[product["id"]],
			"available" = product_stock > 0 && points >= product["price"],
		))

/obj/machinery/forge_vendor/ui_act(action, params)
	. = ..()
	if(.)
		return
	var/mob/user = usr
	if(!user)
		return TRUE

	switch(action)
		if("buy")
			var/list/product = find_product(params["id"])
			if(!product)
				return TRUE
			var/product_stock = isnull(stock[product["id"]]) ? 0 : stock[product["id"]]
			if(product_stock <= 0)
				last_message = "Этого товара больше нет на складе."
				SStgui.update_uis(src)
				return TRUE
			var/datum/forge_codex/codex = get_forge_codex(user)
			if(!codex)
				last_message = "У вас нет кузнечного кодекса."
				SStgui.update_uis(src)
				return TRUE
			if(!codex.spend_points(product["price"]))
				last_message = "Недостаточно кузнечных очков: нужно [product["price"]]."
				SStgui.update_uis(src)
				return TRUE
			var/obj/item/spawned = spawn_product(product, user)
			if(!spawned)
				codex.forge_points += product["price"]
				last_message = "Не удалось выдать товар. Очки возвращены."
				SStgui.update_uis(src)
				return TRUE
			stock[product["id"]] = product_stock - 1
			last_message = "Выдан [spawned.name]. Списано [product["price"]] очков."
			playsound(src, 'sound/machines/machine_vend.ogg', 35, TRUE)
		if("close")
			SStgui.close_user_uis(user, src)
			return TRUE

	SStgui.update_uis(src)
	return TRUE

/obj/item/circuitboard/machine/forge_vendor
	name = "forge supply terminal (circuit board)"
	build_path = /obj/machinery/forge_vendor
	req_components = list(
		/obj/item/stock_parts/matter_bin = 1,
		/obj/item/stock_parts/manipulator = 1,
	)
