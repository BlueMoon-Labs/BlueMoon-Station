/obj/machinery/forge_vendor
	parent_type = /obj/machinery/equipment_vendor
	name = "forge supply terminal"
	desc = "Терминал снабжения кузнечного цеха. Принимает кузнечные очки за работу и выдаёт расходники, детали и лутбоксы."
	icon = 'icons/obj/vending.dmi'
	icon_state = "forge"
	icon_deny = "forge-deny"
	panel_open_icon = "forge-panel"
	density = TRUE
	anchored = TRUE
	layer = BELOW_OBJ_LAYER
	use_power = IDLE_POWER_USE
	idle_power_usage = 20
	circuit = /obj/item/circuitboard/machine/forge_vendor
	point_label = "Кузнечные очки"
	undiscounted_items = list(/obj/item/forge_handbook)
	var/obj/item/vending_refill/refill_canister = /obj/item/vending_refill/forge_vendor

	var/list/product_defs = list(
		list("name" = "Уголь", "desc" = "Пять кусков топлива для горна.", "path" = /obj/item/stack/sheet/mineral/coal, "amount" = 5, "price" = 8, "stock" = 10, "category" = "Consumables"),
		list("name" = "Металл", "desc" = "Пять листов металла.", "path" = /obj/item/stack/sheet/metal, "amount" = 5, "price" = 12, "stock" = 8, "category" = "Consumables"),
		list("name" = "Кожа", "desc" = "Два листа кожи для брони.", "path" = /obj/item/stack/sheet/leather, "amount" = 2, "price" = 10, "stock" = 6, "category" = "Consumables"),
		list("name" = "Ткань", "desc" = "Два листа ткани для подкладки.", "path" = /obj/item/stack/sheet/cloth, "amount" = 2, "price" = 8, "stock" = 6, "category" = "Consumables"),
		list("name" = "Манипулятор", "desc" = "Деталь для модуля привода.", "path" = /obj/item/stock_parts/manipulator, "amount" = 1, "price" = 20, "stock" = 3, "category" = "Parts"),
		list("name" = "Микро-лазер", "desc" = "Деталь для модуля стабилизатора.", "path" = /obj/item/stock_parts/micro_laser, "amount" = 1, "price" = 20, "stock" = 3, "category" = "Parts"),
		list("name" = "Контейнер", "desc" = "Деталь для модуля резервуара.", "path" = /obj/item/stock_parts/matter_bin, "amount" = 1, "price" = 15, "stock" = 3, "category" = "Parts"),
		list("name" = "Кузнечный лутбокс", "desc" = "Случайное кованое изделие. Открывается в руке.", "path" = /obj/item/forge_lootbox, "amount" = 1, "price" = 35, "stock" = 3, "category" = "Special"),
		list("name" = "Трофейный лутбокс", "desc" = "Высококачественное снаряжение или уникальный модуль. Дорогая награда мастера.", "path" = /obj/item/forge_lootbox/trophy, "amount" = 1, "price" = 150, "stock" = 1, "category" = "Special"),
		list("name" = "Кредиты 100", "desc" = "Пачка наличных для сделок вне кузницы.", "path" = /obj/item/stack/spacecash/c100, "amount" = 1, "price" = 25, "stock" = 5, "category" = "Special"),
		list("name" = "Случайный чертёж", "desc" = "Схема редкого изделия. Может открыть новый рецепт.", "path" = /obj/item/forge_blueprint, "amount" = 1, "price" = 60, "stock" = 2, "category" = "Special"),
		list("name" = "Forge Handbook", "desc" = "Полное руководство по ковке, заточке и развитию мастера.", "path" = /obj/item/forge_handbook, "amount" = 1, "price" = 0, "stock" = 5, "category" = "Special"),
		list("name" = "Модуль привода", "desc" = "Ускоряет работу кузнечного оборудования.", "path" = /obj/item/forge_upgrade/speed, "amount" = 1, "price" = 45, "stock" = 2, "category" = "Special"),
		list("name" = "Модуль стабилизатора", "desc" = "Расширяет точные зоны оборудования.", "path" = /obj/item/forge_upgrade/precision, "amount" = 1, "price" = 45, "stock" = 2, "category" = "Special"),
		list("name" = "Модуль резервуара", "desc" = "Увеличивает запасы топлива, реагентов и воды.", "path" = /obj/item/forge_upgrade/capacity, "amount" = 1, "price" = 45, "stock" = 2, "category" = "Special"),
		list("name" = "Модуль нагрева", "desc" = "Нагревает печь с 500°C и усиливает поддув горна.", "path" = /obj/item/forge_upgrade/heating, "amount" = 1, "price" = 45, "stock" = 2, "category" = "Special"),
	)

	var/list/forge_category_order = list("Consumables", "Parts", "Special")
	var/list/forge_category_labels = list(
		"Consumables" = list("ru" = "Расходники", "icon" = "box"),
		"Parts" = list("ru" = "Детали", "icon" = "cogs"),
		"Special" = list("ru" = "Особое", "icon" = "gem"),
	)

	/// Метаданные и остатки привязаны к REF записи товара.
	var/list/product_descs = list()
	var/list/product_amounts = list()
	var/list/stock = list()

/obj/machinery/forge_vendor/Initialize(mapload)
	prize_list = list()
	product_descs = list()
	product_amounts = list()
	stock = list()
	for(var/list/def in product_defs)
		prize_list += new /datum/data/mining_equipment(def["name"], def["path"], def["price"], def["category"])
	. = ..()
	sync_product_metadata()

/obj/machinery/forge_vendor/RefreshParts()
	sync_product_metadata()
	. = ..()
	stock = list()
	for(var/datum/data/mining_equipment/prize as anything in prize_list)
		stock[REF(prize)] = 0
	var/list/stock_template = get_refill_stock_template()
	var/obj/item/vending_refill/forge_vendor/component_canister
	if(component_parts)
		component_canister = locate() in component_parts
	if(component_canister)
		if(isnull(component_canister.products))
			component_canister.products = stock_template
		restock_from_products(component_canister.products)
		sync_component_canister()
	else
		restock_from_products(stock_template)

/obj/machinery/forge_vendor/proc/sync_product_metadata()
	product_descs = list()
	product_amounts = list()
	for(var/i in 1 to length(prize_list))
		if(i > length(product_defs))
			break
		var/datum/data/mining_equipment/prize = prize_list[i]
		var/list/def = product_defs[i]
		var/ref = REF(prize)
		product_descs[ref] = def["desc"]
		product_amounts[ref] = def["amount"]

/obj/machinery/forge_vendor/proc/get_refill_stock_template()
	. = list()
	for(var/list/def in product_defs)
		.[def["path"]] = def["stock"]

/obj/machinery/forge_vendor/proc/get_current_stock_by_path()
	. = list()
	for(var/i in 1 to length(prize_list))
		if(i > length(product_defs))
			break
		var/datum/data/mining_equipment/prize = prize_list[i]
		var/list/def = product_defs[i]
		var/ref = REF(prize)
		.[def["path"]] = isnull(stock[ref]) ? 0 : stock[ref]

/obj/machinery/forge_vendor/proc/sync_component_canister()
	if(!component_parts)
		return
	var/obj/item/vending_refill/forge_vendor/component_canister = locate() in component_parts
	if(component_canister)
		component_canister.products = get_current_stock_by_path()

/obj/machinery/forge_vendor/proc/restock_from_products(list/available)
	if(!islist(available))
		return 0
	. = 0
	for(var/i in 1 to length(prize_list))
		if(i > length(product_defs))
			break
		var/list/def = product_defs[i]
		var/product_path = def["path"]
		var/available_amount = available[product_path]
		if(!available_amount)
			continue
		var/datum/data/mining_equipment/prize = prize_list[i]
		var/ref = REF(prize)
		var/current_amount = isnull(stock[ref]) ? 0 : stock[ref]
		var/to_add = min(def["stock"] - current_amount, available_amount)
		if(to_add <= 0)
			continue
		stock[ref] = current_amount + to_add
		available[product_path] = available_amount - to_add
		. += to_add

/obj/machinery/forge_vendor/proc/restock(obj/item/vending_refill/forge_vendor/canister)
	if(!istype(canister))
		return 0
	if(isnull(canister.products))
		canister.products = get_refill_stock_template()
	var/transferred = restock_from_products(canister.products)
	if(transferred)
		sync_component_canister()
	return transferred

/obj/machinery/forge_vendor/on_deconstruction()
	sync_component_canister()
	return ..()

/obj/machinery/forge_vendor/redeem_voucher(obj/item/voucher, mob/user)
	return FALSE

/obj/machinery/forge_vendor/examine(mob/user)
	. = ..()
	var/datum/forge_codex/codex = get_forge_codex(user)
	. += span_notice("Кузнечных очков: <b>[codex ? codex.forge_points : 0]</b>.")
	. += span_notice("Очки начисляются за каждую завершённую работу над изделием.")
	. += span_notice("Для пополнения ассортимента открутите панель обслуживания и вставьте набор пополнения кузнечного терминала.")

/obj/machinery/forge_vendor/attackby(obj/item/item, mob/user, params)
	if(refill_canister && istype(item, refill_canister))
		if(!panel_open)
			to_chat(user, span_warning("Для начала следует открутить панель техобслуживания!"))
		else if(machine_stat & (BROKEN|NOPOWER))
			to_chat(user, span_notice("[src] не отвечает на запросы."))
		else
			var/obj/item/vending_refill/forge_vendor/canister = item
			if(canister.get_part_rating() == 0)
				to_chat(user, span_warning("[canister] опустошена!"))
			else
				var/transferred = restock(canister)
				if(transferred)
					to_chat(user, span_notice("Вы загрузили [transferred] шт. товаров в [src]."))
					playsound(src, 'sound/machines/machine_vend.ogg', 50, TRUE, extrarange = -3)
					SStgui.update_uis(src)
				else
					to_chat(user, span_warning("Нечего пополнять!"))
		return TRUE
	return ..()

/obj/machinery/forge_vendor/examine_display_content(mob/user)
	var/datum/forge_codex/codex = get_forge_codex(user)
	return "– Кузнечные очки: [span_green("[codex ? codex.forge_points : 0]")]. Скидка: [span_green("[get_discount() * 100]%")]"

/obj/machinery/forge_vendor/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Vending", "Кузнечный терминал")
		ui.open()

/obj/machinery/forge_vendor/update_icon_state()
	if(machine_stat & BROKEN)
		icon_state = "[initial(icon_state)]-broken"
		return
	if(panel_open)
		icon_state = panel_open_icon
		return
	return ..()

/obj/machinery/forge_vendor/ui_static_data(mob/user)
	. = list()
	.["point_vendor"] = TRUE
	.["point_label"] = point_label
	.["onstation"] = TRUE
	.["discount"] = get_discount()
	.["track_stock"] = TRUE
	.["product_records"] = list()
	for(var/datum/data/mining_equipment/prize as anything in prize_list)
		var/ref = REF(prize)
		.["product_records"] += list(list(
			"path" = replacetext(replacetext("[prize.equipment_path]", "/obj/item/", ""), "/", "-"),
			"name" = prize.equipment_name,
			"desc" = product_descs[ref] || "",
			"price" = prize.cost,
			"category" = prize.category || "Special",
			"ref" = ref,
		))
	.["categories"] = list()
	for(var/category in forge_category_order)
		var/list/labels = forge_category_labels[category]
		if(!labels)
			continue
		.["categories"][category] = list("name" = labels["ru"], "icon" = labels["icon"])

/obj/machinery/forge_vendor/ui_data(mob/user)
	. = list("user" = null, "stock" = list())
	.["vending_layout"] = user?.client?.prefs?.get_vending_layout(type) || "grid"
	var/datum/forge_codex/codex = get_forge_codex(user)
	if(codex)
		var/job_title = "КУЗНЕЦ"
		var/obj/item/card/id/card = user?.get_idcard(TRUE)
		if(card?.registered_account?.account_job?.title)
			job_title = card.registered_account.account_job.title
		else if(istext(user?.mind?.assigned_role))
			job_title = user.mind.assigned_role
		.["user"] = list(
			"cash" = codex.forge_points,
			"name" = user.real_name || user.name || "Кузнец",
			"job" = job_title,
		)
	for(var/ref in stock)
		.["stock"][ref] = stock[ref]

/obj/machinery/forge_vendor/ui_act(action, params, datum/tgui/ui, datum/ui_state/state)
	if(action != "purchase")
		return ..()
	if(!ui || ui.status != UI_INTERACTIVE)
		return TRUE
	SEND_SIGNAL(src, COMSIG_UI_ACT, usr, action)
	var/mob/user = usr
	if(!user)
		return TRUE
	if(ui_status(user, state) != UI_INTERACTIVE)
		return TRUE
	add_fingerprint(user)
	if(!istext(params["ref"]))
		flick(icon_deny, src)
		return TRUE
	var/datum/data/mining_equipment/prize = locate(params["ref"]) in prize_list
	if(!prize)
		flick(icon_deny, src)
		return TRUE
	var/ref = REF(prize)
	var/product_stock = isnull(stock[ref]) ? 0 : stock[ref]
	if(product_stock <= 0)
		to_chat(user, span_warning("Этого товара больше нет на складе."))
		flick(icon_deny, src)
		return TRUE
	var/datum/forge_codex/codex = get_forge_codex(user)
	if(!codex)
		to_chat(user, span_warning("У вас нет кузнечного кодекса."))
		flick(icon_deny, src)
		return TRUE
	if(!codex.spend_points(prize.cost))
		to_chat(user, span_warning("Недостаточно кузнечных очков: нужно [prize.cost]."))
		flick(icon_deny, src)
		return TRUE
	var/obj/item/spawned = spawn_product(prize, ref, user)
	if(!spawned)
		codex.forge_points += prize.cost
		to_chat(user, span_warning("Не удалось выдать товар. Очки возвращены."))
		flick(icon_deny, src)
		return TRUE
	stock[ref] = product_stock - 1
	sync_component_canister()
	to_chat(user, span_notice("Вы получаете [spawned] из [src]. Списано [prize.cost] очков."))
	playsound(src, 'sound/machines/machine_vend.ogg', 50, TRUE, extrarange = -3)
	flick("forge-vend", src)
	SStgui.update_uis(src)
	return TRUE

/obj/machinery/forge_vendor/proc/spawn_product(datum/data/mining_equipment/prize, ref, mob/user)
	var/amount = isnull(product_amounts[ref]) ? 1 : product_amounts[ref]
	var/product_path = prize.equipment_path
	var/obj/item/spawned
	if(ispath(product_path, /obj/item/stack))
		spawned = new product_path(get_turf(src), amount)
	else
		spawned = new product_path(get_turf(src))
	if(!spawned)
		return null
	if(user && user.put_in_hands(spawned))
		return spawned
	var/turf/drop_turf = get_turf(user)
	if(!drop_turf)
		drop_turf = get_turf(src)
	spawned.forceMove(drop_turf)
	visible_message(span_notice("[src] выдаёт [spawned]."))
	return spawned

/obj/item/vending_refill/forge_vendor
	machine_name = "Forge Supply Terminal"
	icon_state = "refill_parts"
	desc = "Заказной набор пополнения для кузнечного терминала снабжения. Вставьте его в открытую панель терминала, чтобы восстановить ассортимент."

/obj/item/vending_refill/forge_vendor/get_part_rating()
	if(isnull(products))
		return INFINITY
	. = 0
	for(var/product_path in products)
		. += products[product_path] || 0
	return .

/obj/item/circuitboard/machine/forge_vendor
	name = "forge supply terminal (circuit board)"
	build_path = /obj/machinery/forge_vendor
	req_components = list(
		/obj/item/stock_parts/matter_bin = 1,
		/obj/item/stock_parts/manipulator = 1,
		/obj/item/vending_refill/forge_vendor = 1,
	)

/datum/supply_pack/vending/forge_vendor
	name = "Forge Supply Terminal Refill Crate"
	desc = "Содержит заказной набор пополнения для кузнечного терминала снабжения. Вставьте баллон в открытую панель терминала, чтобы восстановить товарный запас."
	cost = 1500
	contains = list(/obj/item/vending_refill/forge_vendor)
	crate_name = "forge supply terminal refill crate"
