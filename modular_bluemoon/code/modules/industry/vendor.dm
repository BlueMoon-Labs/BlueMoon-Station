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
	for(var/list/def in product_defs)
		prize_list += new /datum/data/mining_equipment(def["name"], def["path"], def["price"], def["category"])
	. = ..()
	for(var/i in 1 to prize_list.len)
		var/datum/data/mining_equipment/prize = prize_list[i]
		var/list/def = product_defs[i]
		var/ref = REF(prize)
		product_descs[ref] = def["desc"]
		product_amounts[ref] = def["amount"]
		stock[ref] = def["stock"]

/obj/machinery/forge_vendor/redeem_voucher(obj/item/voucher, mob/user)
	return FALSE

/obj/machinery/forge_vendor/examine(mob/user)
	. = ..()
	var/datum/forge_codex/codex = get_forge_codex(user)
	. += span_notice("Кузнечных очков: <b>[codex ? codex.forge_points : 0]</b>.")
	. += span_notice("Очки начисляются за каждую завершённую работу над изделием.")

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

/obj/item/circuitboard/machine/forge_vendor
	name = "forge supply terminal (circuit board)"
	build_path = /obj/machinery/forge_vendor
	req_components = list(
		/obj/item/stock_parts/matter_bin = 1,
		/obj/item/stock_parts/manipulator = 1,
	)
