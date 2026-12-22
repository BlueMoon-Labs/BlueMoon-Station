/obj/item/blackmarket_uplink
	name = "Black Market Uplink"
	desc = "Смесь подпространственного усилителя, радиоприемника и анализатора.  Каким-то образом удалось получить доступ к черному рынку с переменным запасом в ограниченном количестве по завышенным ценам. Возврата нет, ответственность за получение товара лежит на клиенте."
	icon = 'icons/obj/blackmarket.dmi'
	icon_state = "uplink"
	var/viewing_category
	var/viewing_market
	var/selected_item
	var/buying
	var/money = 0 // How much money is inserted into the uplink.
	/// Происхождение внесённых денег и все ли они сняты со счёта: выведенный голочип наследует их
	var/money_origin
	var/money_withdrawn = FALSE
	var/list/accessible_markets = list(/datum/blackmarket_market/blackmarket,
									   /datum/blackmarket_market/syndi) // List of typepaths for "/datum/blackmarket_market"s that this uplink can access.

/obj/item/blackmarket_uplink/Initialize(mapload)
	. = ..()
	if(accessible_markets.len)
		viewing_market = accessible_markets[1]
		var/list/categories = SSblackmarket.markets[viewing_market].categories
		if(categories && categories.len)
			viewing_category = categories[1]

/obj/item/blackmarket_uplink/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/holochip) || istype(I, /obj/item/stack/spacecash) || istype(I, /obj/item/coin))
		var/worth = I.get_item_credit_value()
		if(!worth)
			to_chat(user, "<span class='warning'>[I] doesn't seem to be worth anything!</span>")
			return
		if(!SSeconomy.cash_in(list(I), null, worth, user, "Наличные в аплинк чёрного рынка", reason = ECON_BLACKMARKET))
			to_chat(user, span_warning("[src] не принимает [I]."))
			return
		money_withdrawn = (money ? money_withdrawn : TRUE) && econ_cash_withdrawn(I)
		money_origin = econ_cash_origin_join(money ? money_origin : null, econ_cash_origin_of(I))
		money += worth
		to_chat(user, "<span class='notice'>You slot [I] into [src] and it reports a total of [money] credits inserted.</span>")
		qdel(I)
		return
	. = ..()

/obj/item/blackmarket_uplink/AltClick(mob/user)
	if(!isliving(user) || !user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK))
		return
	var/amount_to_remove =  FLOOR(input(user, "How much do you want to withdraw? Current Amount: [money]", "Withdraw Funds", 5) as num|null, 1)
	if(!user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK))
		return
	if(!amount_to_remove || amount_to_remove < 0)
		return
	if(amount_to_remove > money)
		to_chat(user, "<span class='warning'>There is only [money] credits in [src]</span>")
		return
	withdraw_money(user, amount_to_remove)

/// Вывод денег аплинка голочипом в руки user: чип наследует происхождение внесённых денег.
/obj/item/blackmarket_uplink/proc/withdraw_money(mob/user, amount_to_remove)
	SSeconomy.move(null, SSeconomy.cash_account, amount_to_remove, ECON_BLACKMARKET, user, "Наличные из аплинка чёрного рынка")
	var/obj/item/holochip/holochip = new (user.drop_location(), amount_to_remove)
	econ_cash_pass_on(holochip, money_origin, money_withdrawn, "из аплинка чёрного рынка,")
	money -= amount_to_remove
	holochip.name = "washed " + holochip.name
	user.put_in_hands(holochip)
	to_chat(user, "<span class='notice'>You withdraw [amount_to_remove] credits into a holochip.</span>")
	return holochip

/obj/item/blackmarket_uplink/examine(mob/user)
	. = ..()
	. += span_notice("Цены лотов идут за рынком контрабанды в секторе, сейчас ×[round(econ_blackmarket_price(100) / 100, 0.01)] к прайсу: изъятия СБ и таможни NT поднимают их.")
	. += span_notice("Купленное здесь NT и Вольные торговцы выкупают не дороже [round(econ_import_resale_factor() * 100)]% уплаченного.")

/obj/item/blackmarket_uplink/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "BlackMarketUplink", name)
		ui.open()

/obj/item/blackmarket_uplink/ui_data(mob/user)
	var/list/data = list()
	var/datum/blackmarket_market/market = viewing_market ? SSblackmarket.markets[viewing_market] : null
	data["categories"] = market ? market.categories : null
	data["delivery_methods"] = list()
	if(market)
		for(var/delivery in market.shipping)
			data["delivery_methods"] += list(list("name" = delivery, "price" = market.shipping[delivery]))
	data["money"] = money
	data["buying"] = buying
	data["items"] = list()
	data["viewing_category"] = viewing_category
	data["viewing_market"] = viewing_market
	if(viewing_category && market)
		if(market.available_items[viewing_category])
			for(var/datum/blackmarket_item/I in market.available_items[viewing_category])
				data["items"] += list(list(
					"id" = I.type,
					"name" = I.name,
					"cost" = market.item_price(I, user),
					"amount" = I.stock,
					"desc" = I.desc || I.name
				))
	return data

/obj/item/blackmarket_uplink/ui_static_data(mob/user)
	var/list/data = list()
	data["delivery_method_description"] = SSblackmarket.shipping_method_descriptions
	data["ltsrbt_built"] = SSblackmarket.telepads.len
	data["markets"] = list()
	for(var/M in accessible_markets)
		var/datum/blackmarket_market/BM = SSblackmarket.markets[M]
		data["markets"] += list(list(
			"id" = M,
			"name" = BM.name
		))
	return data

/obj/item/blackmarket_uplink/ui_act(action, params)
	if(..())
		return
	switch(action)
		if("set_category")
			if(isnull(params["category"]))
				return
			if(isnull(viewing_market))
				return
			if(!(params["category"] in SSblackmarket.markets[viewing_market].categories))
				return
			viewing_category = params["category"]
			. = TRUE
		if("set_market")
			if(isnull(params["market"]))
				return
			var/market = text2path(params["market"])
			if(!(market in accessible_markets))
				return
			viewing_market = market
			var/list/categories = SSblackmarket.markets[viewing_market].categories
			if(categories && categories.len)
				viewing_category = categories[1]
			else
				viewing_category = null
			. = TRUE
		if("select")
			if(isnull(params["item"]))
				return
			var/item = text2path(params["item"])
			selected_item = item
			buying = TRUE
			. = TRUE
		if("cancel")
			selected_item = null
			buying = FALSE
			. = TRUE
		if("buy")
			if(isnull(params["method"]))
				return
			if(isnull(selected_item))
				buying = FALSE
				return
			var/datum/blackmarket_market/market = SSblackmarket.markets[viewing_market]
			market.purchase(selected_item, viewing_category, params["method"], src, usr)
			buying = FALSE
			selected_item = null
