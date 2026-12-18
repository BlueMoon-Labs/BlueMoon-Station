GLOBAL_LIST_EMPTY(uplinks)
#define PEN_ROTATIONS 2

/**
 * Uplinks
 *
 * All /obj/item(s) have a hidden_uplink var. By default it's null. Give the item one with 'new(src') (it must be in it's contents). Then add 'uses.'
 * Use whatever conditionals you want to check that the user has an uplink, and then call interact() on their uplink.
 * You might also want the uplink menu to open if active. Check if the uplink is 'active' and then interact() with it.
**/
/datum/component/uplink
	dupe_mode = COMPONENT_DUPE_UNIQUE
	var/name = "InteQ uplink"
	var/active = FALSE
	var/lockable = TRUE
	var/locked = TRUE
	var/allow_restricted = TRUE
	var/requires_renegade = FALSE
	var/telecrystals
	var/selected_cat
	var/owner = null
	var/uplink_flag
	var/datum/uplink_purchase_log/purchase_log
	var/list/uplink_items
	var/hidden_crystals = 0
	var/unlock_note
	var/unlock_code
	var/failsafe_code
	var/compact_mode = FALSE
	var/debug = FALSE
	var/uplink_catalog_seed = 0
	/// Traitor contract rerolls used this round; first is free, then 1 TC each.
	var/traitor_contract_rerolls = 0
	///Instructions on how to access the uplink based on location
	var/unlock_text
	var/is_syndicate = FALSE
	var/list/previous_attempts
	/// Позиции, заблокированные предыдущими покупками именно в этом аплинке.
	var/list/blocked_uplink_items = list()
	var/uplink_theme = null

/datum/component/uplink/Initialize(_owner, _lockable = TRUE, _enabled = FALSE, uplink_flag = UPLINK_TRAITORS, starting_tc = TELECRYSTALS_DEFAULT, syndicate = FALSE, _allow_restricted = TRUE, _requires_renegade = FALSE)
	is_syndicate = syndicate
	if(!isitem(parent))
		return COMPONENT_INCOMPATIBLE
	uplink_catalog_seed = rand(1, 999999)


	RegisterSignal(parent, COMSIG_PARENT_ATTACKBY, PROC_REF(OnAttackBy))
	RegisterSignal(parent, COMSIG_ITEM_ATTACK_SELF, PROC_REF(interact))
	if(istype(parent, /obj/item/implant))
		RegisterSignal(parent, COMSIG_IMPLANT_ACTIVATED, PROC_REF(implant_activation))
		RegisterSignal(parent, COMSIG_IMPLANT_IMPLANTING, PROC_REF(implanting))
		RegisterSignal(parent, COMSIG_IMPLANT_OTHER, PROC_REF(old_implant))
		RegisterSignal(parent, COMSIG_IMPLANT_EXISTING_UPLINK, PROC_REF(new_implant))
	else if(istype(parent, /obj/item/modular_computer/pda))
		RegisterSignal(parent, COMSIG_PDA_CHANGE_RINGTONE, PROC_REF(new_ringtone))
		RegisterSignal(parent, COMSIG_TABLET_CHANGE_ID, PROC_REF(new_ringtone))
		// RegisterSignal(parent, COMSIG_PDA_CHECK_DETONATE, PROC_REF(check_detonate))
	else if(istype(parent, /obj/item/radio))
		RegisterSignal(parent, COMSIG_RADIO_NEW_FREQUENCY, PROC_REF(new_frequency))
	else if(istype(parent, /obj/item/pen))
		RegisterSignal(parent, COMSIG_PEN_ROTATED, PROC_REF(pen_rotation))

	GLOB.uplinks |= src

	if(_owner)
		owner = _owner
		LAZYINITLIST(GLOB.uplink_purchase_logs_by_key)
		if(GLOB.uplink_purchase_logs_by_key[owner])
			purchase_log = GLOB.uplink_purchase_logs_by_key[owner]
		else
			purchase_log = new(owner, src)
	lockable = _lockable
	active = _enabled
	allow_restricted = _allow_restricted
	requires_renegade = _requires_renegade
	src.uplink_flag = uplink_flag
	update_items()
	telecrystals = starting_tc
	if(!lockable)
		active = TRUE
		locked = FALSE

	previous_attempts = list()

/datum/component/uplink/InheritComponent(datum/component/uplink/U)
	lockable |= U.lockable
	active |= U.active
	uplink_flag |= U.uplink_flag
	requires_renegade |= U.requires_renegade
	if((is_syndicate && istype(U.telecrystals, /obj/item/stack/telecrystal/inteq)) || (!is_syndicate && !istype(U.telecrystals, /obj/item/stack/telecrystal/inteq)))
		return
	telecrystals += U.telecrystals
	if(purchase_log && U.purchase_log)
		purchase_log.MergeWithAndDel(U.purchase_log)
	traitor_contract_rerolls = max(traitor_contract_rerolls, U.traitor_contract_rerolls)

/datum/component/uplink/Destroy()
	// Аплинк - src_object собственного tgui: без закрытия открытое окно держит
	// компонент в SStgui.open_uis после удаления носителя (та же логика уже есть в lock)
	SStgui.close_uis(src)
	GLOB.uplinks -= src
	purchase_log = null
	return ..()

/datum/component/uplink/proc/update_items()
	var/updated_items
	updated_items = get_uplink_items(uplink_flag, TRUE, allow_restricted)
	update_sales(updated_items)
	uplink_items = updated_items

/datum/component/uplink/proc/update_sales(updated_items)
	var/discount_categories = list("Discounted Gear", "Discounted Team Gear", "Limited Stock Team Gear")
	if (uplink_items == null)
		return
	for (var/category in discount_categories) // Makes sure discounted items aren't renewed or replaced
		if (uplink_items[category] != null && updated_items[category] != null)
			// Имена скидок случайны и содержат процент: проверяем допустимость по базовому типу товара
			// в действующем каталоге, а не по случайному имени новой выборки.
			var/list/allowed_base_types = list()
			for(var/updated_category in updated_items)
				for(var/updated_name in updated_items[updated_category])
					var/datum/uplink_item/updated_item = updated_items[updated_category][updated_name]
					if(updated_item?.item)
						allowed_base_types[updated_item.item] = TRUE
			var/list/preserved_items = list()
			for(var/item_name in uplink_items[category])
				var/datum/uplink_item/old_item = uplink_items[category][item_name]
				if(old_item?.item && allowed_base_types[old_item.item])
					preserved_items[item_name] = old_item
			updated_items[category] = preserved_items

/// Matches purchase rules for /datum/uplink_item/var/hijack_only (nuke op, hijack, or martyr objective).
/datum/component/uplink/proc/can_access_hijack_uplink_items(mob/user)
	if(!user?.mind)
		return FALSE
	if(user.mind.has_antag_datum(/datum/antagonist/nukeop))
		return TRUE
	if(user.mind.has_objective(/datum/objective/hijack))
		return TRUE
	if(user.mind.has_objective(/datum/objective/martyr))
		return TRUE
	return FALSE

/// Те же условия, что и для строки в каталоге (hijack_only, blocked_round_types, роль, вид). Нужен для Random Item и защиты покупки.
/datum/component/uplink/proc/is_uplink_item_visible_to_user(mob/user, datum/uplink_item/I, check_reputation = TRUE)
	if(!I || I.limited_stock == 0 || (I.type in blocked_uplink_items))
		return FALSE
	if(requires_renegade && !user?.mind?.has_antag_datum(/datum/antagonist/inteq_renegade))
		return FALSE
	if(I.hijack_only && !can_access_hijack_uplink_items(user))
		return FALSE
	if(LAZYLEN(I.blocked_round_types) && (GLOB.round_type in I.blocked_round_types))
		return FALSE
	if(length(I.restricted_roles))
		if(!debug && user?.mind && !(user.mind.assigned_role in I.restricted_roles))
			return FALSE
	if(I.restricted_species)
		if(ishuman(user))
			var/is_inaccessible = TRUE
			var/mob/living/carbon/human/H = user
			for(var/F in I.restricted_species)
				if(F == H.dna.species.id || debug)
					is_inaccessible = FALSE
					break
			if(is_inaccessible)
				return FALSE
	if(check_reputation)
		var/datum/antagonist/inteq_renegade/renegade = user?.mind?.has_antag_datum(/datum/antagonist/inteq_renegade)
		var/datum/traitor_reputation_system/reputation_system = renegade?.reputation_system
		if(reputation_system)
			var/minimum_reputation = reputation_system.minimum_reputation_for_item(I)
			if(reputation_system.reputation < minimum_reputation)
				return FALSE
		var/datum/antagonist/inteq_recruit/recruit = user?.mind?.has_antag_datum(/datum/antagonist/inteq_recruit)
		if(recruit && (I.purchasable_from & UPLINK_TRAITORS))
			var/item_cost = initial(I.cost)
			if(item_cost >= 5)
				return FALSE
	return TRUE

/datum/component/uplink/proc/LoadTC(mob/user, obj/item/stack/telecrystal/TC, silent = FALSE)
	if((is_syndicate && istype(TC, /obj/item/stack/telecrystal/inteq)) || (!is_syndicate && !istype(TC, /obj/item/stack/telecrystal/inteq)))
		user.balloon_alert(user, "Аплинк не принимает валюту враждебной организации!")
		return
	if(!silent)
		to_chat(user, span_notice("You slot [TC] into [parent] and charge its internal uplink."))
	var/amt = TC.amount
	telecrystals += amt
	TC.use(amt)
	var/atom/uplink = parent
	log_uplink("[key_name(user)] loaded [amt] telecrystals into [uplink?.name]")
	SStgui.update_uis(src)

/datum/component/uplink/proc/OnAttackBy(datum/source, obj/item/I, mob/user)
	SIGNAL_HANDLER

	if(!active)
		return //no hitting everyone/everything just to try to slot tcs in!
	if(istype(I, /obj/item/stack/telecrystal))
		LoadTC(user, I)
	// CIT SPECIFIC: STEALING from unlocked uplink.
	if(active)
		if(I.GetComponent(/datum/component/uplink))
			var/datum/component/uplink/hidden_uplink = I.GetComponent(/datum/component/uplink)
			if(!hidden_uplink.active)
				return
			if(is_syndicate != hidden_uplink.is_syndicate)
				user.balloon_alert(user, "Аплинк не принимает валюту враждебной организации!")
				return
			if((requires_renegade || hidden_uplink.requires_renegade) && !user?.mind?.has_antag_datum(/datum/antagonist/inteq_renegade))
				user.balloon_alert(user, "Доступ к валюте ограничен.")
				return
			var/amt = hidden_uplink.telecrystals
			hidden_uplink.telecrystals -= amt
			src.telecrystals += amt
			to_chat(user, "<span class='notice'>You connect the [I] to your uplink, siphoning [amt] telecrystals before quickly undoing the connection.")
			SStgui.update_uis(src)
			SStgui.update_uis(hidden_uplink)
		else
			return
	// Товар, купленный со скидкой, нельзя вернуть через обычную запись каталога по полной цене.
	for(var/discount_category in list("Discounted Gear", "Discounted Team Gear", "Limited Stock Team Gear"))
		for(var/discount_name in uplink_items[discount_category])
			var/datum/uplink_item/discount_entry = uplink_items[discount_category][discount_name]
			if(discount_entry?.item == I.type)
				to_chat(user, span_warning("Товар, купленный со скидкой, возврату не подлежит."))
				return
	for(var/category in uplink_items)
		for(var/item in uplink_items[category])
			var/datum/uplink_item/UI = uplink_items[category][item]
			var/path = UI.refund_path || UI.item
			var/cost = UI.refund_amount || UI.cost
			if(I.type == path && UI.refundable && I.check_uplink_validity())
				telecrystals += cost
				var/atom/uplink = parent
				log_uplink("[key_name(user)] refunded [I.name] for [cost] telecrystals using [uplink?.name]")
				if(purchase_log)
					purchase_log.total_spent -= cost
				to_chat(user, span_notice("[I] refunded."))
				qdel(I)
				SStgui.update_uis(src)
				return

/datum/component/uplink/proc/interact(datum/source, mob/user)
	SIGNAL_HANDLER

	if(locked)
		return
	active = TRUE
	update_items()
	if(user)
		INVOKE_ASYNC(src, PROC_REF(ui_interact), user)
	// an unlocked uplink blocks also opening the PDA or headset menu
	return COMPONENT_NO_INTERACT


/datum/component/uplink/ui_state(mob/user)
	if(istype(parent, /obj/item/implant/uplink))
		return GLOB.not_incapacitated_state
	return GLOB.inventory_state

/datum/component/uplink/ui_interact(mob/user, datum/tgui/ui)
	active = TRUE
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Uplink", name)
		// This UI is only ever opened by one person,
		// and never is updated outside of user input.
		ui.set_autoupdate(FALSE)
		ui.open()

/// возвращает имя CSS-класса спрайта предмета для аплинка
/datum/component/uplink/proc/get_item_icon(atom/item)
	if(!ispath(item, /atom))
		return null
	var/static/datum/asset/spritesheet_batched/uplink/sheet
	sheet ||= get_asset_datum(/datum/asset/spritesheet_batched/uplink)
	var/imgid = GLOB.uplink_icon_map["[item]"]
	if(!imgid || !sheet.sprites[imgid])
		return null
	return sheet.icon_class_name(imgid)

/datum/component/uplink/ui_assets(mob/user)
	return list(get_asset_datum(/datum/asset/spritesheet_batched/uplink))

/datum/component/uplink/ui_data(mob/user)
	if(!user.mind)
		return
	var/list/data = list()
	data["telecrystals"] = telecrystals
	data["lockable"] = lockable
	data["compactMode"] = compact_mode
	/// data["uplink_type"] = name
	data["theme"] = uplink_theme || (is_syndicate ? "syndicate" : "inteq")
	data["currencySymbol"] = is_syndicate ? "TC" : "CR"
	data["categories"] = build_uplink_shop_categories(user)
	var/datum/antagonist/inteq_renegade/renegade = user.mind.has_antag_datum(/datum/antagonist/inteq_renegade)
	if(renegade?.reputation_system)
		data["reputationProfile"] = renegade.reputation_system.build_tgui_payload(telecrystals, user)
	return data

// Попадает ли товар в текущее окно ротации каталога Renegade. Без системы репутации ротации нет.
/datum/component/uplink/proc/is_uplink_item_in_rotation(mob/user, datum/uplink_item/I)
	var/datum/antagonist/inteq_renegade/renegade = user?.mind?.has_antag_datum(/datum/antagonist/inteq_renegade)
	if(!renegade?.reputation_system)
		return TRUE
	var/item_cost = get_purchase_cost(I)
	var/catalog_chance = 100
	if(item_cost >= 30)
		catalog_chance = 35
	else if(item_cost >= 20)
		catalog_chance = 50
	else if(item_cost >= 10)
		catalog_chance = 65
	if(catalog_chance >= 100)
		return TRUE
	var/rotation_window = round(world.time / (TRAITOR_REPUTATION_CATALOG_ROTATION))
	var/catalog_hash = md5("[uplink_catalog_seed]|[I.type]|[rotation_window]")
	var/catalog_rotation = text2num(copytext(catalog_hash, 1, 7), 16)
	return (catalog_rotation % 100) < catalog_chance

/// Список категорий для TGUI: без позиций, недоступных из‑за hijack_only, blocked_round_types, роли и вида.
/datum/component/uplink/proc/build_uplink_shop_categories(mob/user)
	var/list/out = list()
	var/datum/antagonist/inteq_renegade/renegade = user?.mind?.has_antag_datum(/datum/antagonist/inteq_renegade)
	var/datum/traitor_reputation_system/reputation_system = renegade?.reputation_system
	var/datum/antagonist/inteq_recruit/recruit = user?.mind?.has_antag_datum(/datum/antagonist/inteq_recruit)
	for(var/category in uplink_items)
		var/list/cat = list(
			"name" = category,
			"items" = (category == selected_cat ? list() : null))
		var/has_locked_item = FALSE
		for(var/item in uplink_items[category])
			var/datum/uplink_item/I = uplink_items[category][item]
			if(!is_uplink_item_visible_to_user(user, I, FALSE))
				continue
			if(reputation_system)
				var/minimum_reputation = reputation_system.minimum_reputation_for_item(I)
				if(reputation_system.reputation < minimum_reputation)
					if(!has_locked_item)
						cat["items"] += list(list(
							"name" = "Зашифрованная позиция",
							"cost" = 0,
							"desc" = "Сигнал ненадёжен. Требуется репутация: [minimum_reputation].",
							"icon" = null,
							"locked" = TRUE,
						))
						has_locked_item = TRUE
					continue
				if(!is_uplink_item_in_rotation(user, I))
					continue
			else if(recruit && (I.purchasable_from & UPLINK_TRAITORS) && initial(I.cost) >= 5)
				if(!has_locked_item)
					cat["items"] += list(list(
						"name" = "Недоступная позиция",
						"cost" = 0,
						"desc" = "Эта позиция недоступна завербованным агентам.",
						"icon" = null,
						"locked" = TRUE,
					))
					has_locked_item = TRUE
				continue
			cat["items"] += list(list(
				"name" = I.name,
				"cost" = get_purchase_cost(I),
				"desc" = I.desc,
				"icon" = get_item_icon(I.icon_state_override || I.item),
				"locked" = FALSE,
			))
		out += list(cat)
	return out

/datum/component/uplink/ui_static_data(mob/user)
	return list()

/datum/component/uplink/ui_act(action, params)
	. = ..()
	if(.)
		return
	if(action == "traitor_reputation_action")
		var/datum/antagonist/inteq_renegade/renegade = usr?.mind?.has_antag_datum(/datum/antagonist/inteq_renegade)
		var/datum/traitor_reputation_system/reputation_system = renegade?.reputation_system
		if(!reputation_system)
			return TRUE
		switch(params["subaction"])
			if("call_drop_pod")
				reputation_system.call_delivery_pod(usr, params["contract_id"])
			if("decline_delivery")
				reputation_system.decline_delivery(usr, params["contract_id"])
			if("reroll_contract")
				reputation_system.reroll_contract()
				usr?.playsound_local(usr, 'sound/machines/terminal_off.ogg', 50, FALSE)
			if("activate_contract")
				reputation_system.activate_contract(params["contract_id"])
			if("spawn_pvp_contract")
				reputation_system.spawn_pvp_contract()
				return TRUE
			if("menu_dossier")
				usr?.playsound_local(usr, 'sound/machines/uplinkpurchase.ogg', 35, FALSE)
			if("menu_category")
				usr?.playsound_local(usr, 'sound/machines/twobeep.ogg', 25, FALSE)
			if("activate_final_mission")
				reputation_system.activate_final_mission(usr)
			if("open_agent_chat")
				reputation_system.open_agent_chat(usr)
			if("comms_blackout")
				reputation_system.activate_comms_blackout(usr)
			if("false_alert")
				reputation_system.send_false_head_alert(usr)
			if("crew_recruit")
				reputation_system.recruit_crew(usr, params["target_ref"])
			if("refresh_recruit_candidates")
				if(!reputation_system.has_perk("crew_recruit"))
					return TRUE
			if("evac_priority")
				reputation_system.activate_evac_priority(usr)
			if("choose_ability")
				reputation_system.choose_granted_ability(usr, params["threshold"], params["ability_type"])
			if("cancel_ability")
				reputation_system.cancel_granted_ability(usr, params["threshold"])
		SStgui.update_uis(src)
		return TRUE
	switch(action)
		if("lock")
			active = FALSE
			locked = TRUE
			telecrystals += hidden_crystals
			hidden_crystals = 0
			SStgui.close_uis(src)
			return TRUE
	if(!active)
		return
	switch(action)
		if("buy_raw_tc")
			if(telecrystals <= 0)
				return
			if(requires_renegade && !usr?.mind?.has_antag_datum(/datum/antagonist/inteq_renegade))
				to_chat(usr, span_warning("Снятие валюты доступно только оперативникам InteQ Renegade."))
				return TRUE
			var/desired_amount = tgui_input_number(usr, "Сколько валюты снять?", "Снятие ТК-валюты", default = telecrystals, max_value = telecrystals)
			if(!desired_amount || desired_amount < 1 || isnan(desired_amount) || !isnum(desired_amount))
				return
			if(requires_renegade && !usr?.mind?.has_antag_datum(/datum/antagonist/inteq_renegade))
				to_chat(usr, span_warning("Снятие валюты доступно только оперативникам InteQ Renegade."))
				return TRUE
			purchase_raw_tc(usr, desired_amount)
			return TRUE
		if("buy")
			var/item_name = params["name"]
			var/list/buyable_items = list()
			for(var/category in uplink_items)
				buyable_items += uplink_items[category]
			if(item_name in buyable_items)
				var/datum/uplink_item/I = buyable_items[item_name]
				MakePurchase(usr, I)
				return TRUE
		if("select")
			selected_cat = params["category"]
			return TRUE
		if("compact_toggle")
			compact_mode = !compact_mode
			return TRUE

/datum/component/uplink/proc/get_purchase_cost(datum/uplink_item/U)
	if(istype(U, /datum/uplink_item/bundles_tc/reroll))
		return traitor_contract_rerolls ? 1 : 0
	return U.cost

/datum/component/uplink/proc/MakePurchase(mob/user, datum/uplink_item/U)
	if(!istype(U))
		return
	if (!user || user.incapacitated())
		return
	if(U.type in blocked_uplink_items)
		to_chat(user, span_warning("[U.name] is incompatible with previous purchases from this uplink."))
		return
	if(!is_uplink_item_visible_to_user(user, U))
		return
	if(!is_uplink_item_in_rotation(user, U))
		to_chat(user, span_warning("[U.name] недоступен в текущем окне ротации каталога."))
		return
	if(refuse_purchase(user, U))
		return

	var/purchase_cost = get_purchase_cost(U)
	if(telecrystals < purchase_cost || U.limited_stock == 0)
		return
	telecrystals -= purchase_cost

	U.purchase(user, src)
	record_purchase(U, purchase_cost)
	var/datum/antagonist/inteq_renegade/renegade = user?.mind?.has_antag_datum(/datum/antagonist/inteq_renegade)
	renegade?.reputation_system?.record_purchase(purchase_cost)
	return TRUE

/// Счётчик рероллов, остаток лимита и статистика раунда после покупки.
/datum/component/uplink/proc/record_purchase(datum/uplink_item/U, purchase_cost)
	if(istype(U, /datum/uplink_item/bundles_tc/reroll))
		traitor_contract_rerolls++
	else if(U.limited_stock > 0)
		U.limited_stock -= 1
	SSblackbox.record_feedback("nested tally", "traitor_uplink_items_bought", 1, list("[initial(U.name)]", "[purchase_cost]"))

/// TRUE - этот аплинк не продаёт предмет, кредиты не списываются.
/datum/component/uplink/proc/refuse_purchase(mob/user, datum/uplink_item/item)
	return FALSE

/// Предметы, среди которых Random Item выбирает покупку.
/datum/component/uplink/proc/random_item_candidates(mob/user, datum/uplink_item/random_item)
	. = list()
	for(var/category in uplink_items)
		for(var/item_name in uplink_items[category])
			var/datum/uplink_item/candidate = uplink_items[category][item_name]
			if(candidate == random_item || !candidate.item || istype(candidate, /datum/uplink_item/bundles_tc/reroll))
				continue
			if(telecrystals < candidate.cost || !is_uplink_item_visible_to_user(user, candidate) || !is_uplink_item_in_rotation(user, candidate))
				continue
			. += candidate

/datum/component/uplink/proc/record_random_item(datum/uplink_item/picked)
	SSblackbox.record_feedback("tally", "traitor_random_uplink_items_gotten", 1, initial(picked.name))

// Implant signal responses

/datum/component/uplink/proc/implant_activation()
	SIGNAL_HANDLER

	var/obj/item/implant/implant = parent
	locked = FALSE
	interact(null, implant.imp_in)

/datum/component/uplink/proc/implanting(datum/source, list/arguments)
	SIGNAL_HANDLER

	var/mob/user = arguments[2]
	owner = user?.key
	if(owner && !purchase_log)
		LAZYINITLIST(GLOB.uplink_purchase_logs_by_key)
		if(GLOB.uplink_purchase_logs_by_key[owner])
			purchase_log = GLOB.uplink_purchase_logs_by_key[owner]
		else
			purchase_log = new(owner, src)

/datum/component/uplink/proc/old_implant(datum/source, list/arguments, obj/item/implant/new_implant)
	SIGNAL_HANDLER

	// It kinda has to be weird like this until implants are components
	return SEND_SIGNAL(new_implant, COMSIG_IMPLANT_EXISTING_UPLINK, src)

/datum/component/uplink/proc/new_implant(datum/source, datum/component/uplink/uplink)
	SIGNAL_HANDLER

	// Защищённый баланс Renegade и разные валюты в обычный аплинк не сливаем:
	// новый имплант остаётся отдельным носителем со своими ограничениями вместо слияния в старый.
	if(requires_renegade || uplink.requires_renegade || is_syndicate != uplink.is_syndicate)
		return
	uplink.telecrystals += telecrystals
	return COMPONENT_DELETE_NEW_IMPLANT

// PDA signal responses

/datum/component/uplink/proc/new_ringtone(datum/source, mob/living/user, new_ring_text)
	SIGNAL_HANDLER

	if(trim(lowertext(new_ring_text)) != trim(lowertext(unlock_code)))
		if(trim(lowertext(new_ring_text)) == trim(lowertext(failsafe_code)))
			failsafe(user)
			return COMPONENT_STOP_RINGTONE_CHANGE
		return
	locked = FALSE
	interact(null, user)
	to_chat(user, span_hear("The PDA softly beeps."))
	return COMPONENT_STOP_RINGTONE_CHANGE

/datum/component/uplink/proc/check_detonate()
	SIGNAL_HANDLER

	// return COMPONENT_PDA_NO_DETONATE

// Radio signal responses

/datum/component/uplink/proc/new_frequency(datum/source, list/arguments)
	SIGNAL_HANDLER

	var/obj/item/radio/master = parent
	var/frequency = arguments[1]
	if(frequency != unlock_code)
		if(frequency == failsafe_code)
			failsafe(master.loc)
		return
	locked = FALSE
	if(ismob(master.loc))
		interact(null, master.loc)

// Pen signal responses

/datum/component/uplink/proc/pen_rotation(datum/source, degrees, mob/living/carbon/user)
	SIGNAL_HANDLER

	var/obj/item/pen/master = parent
	previous_attempts += degrees
	if(length(previous_attempts) > PEN_ROTATIONS)
		popleft(previous_attempts)

	if(compare_list(previous_attempts, unlock_code))
		locked = FALSE
		previous_attempts.Cut()
		master.degrees = 0
		interact(null, user)
		to_chat(user, span_warning("Your pen makes a clicking noise, before quickly rotating back to 0 degrees!"))

	else if(compare_list(previous_attempts, failsafe_code))
		failsafe(user)

/datum/component/uplink/proc/setup_unlock_code()
	unlock_code = generate_code()
	var/obj/item/P = parent
	if(istype(parent,/obj/item/modular_computer/pda))
		unlock_note = "<B>Uplink Passcode:</B> [unlock_code] ([P.name])."
	else if(istype(parent,/obj/item/radio))
		unlock_note = "<B>Radio Frequency:</B> [format_frequency(unlock_code)] ([P.name])."
	else if(istype(parent,/obj/item/pen))
		unlock_note = "<B>Uplink Degrees:</B> [english_list(unlock_code)] ([P.name])."

/datum/component/uplink/proc/generate_code()
	if(istype(parent,/obj/item/modular_computer/pda))
		return "[rand(100,999)] [pick(GLOB.phonetic_alphabet)]"
	else if(istype(parent,/obj/item/radio))
		return return_unused_frequency()
	else if(istype(parent,/obj/item/pen))
		var/list/L = list()
		for(var/i in 1 to PEN_ROTATIONS)
			L += rand(1, 360)
		return L

/datum/component/uplink/proc/failsafe(mob/living/carbon/user)
	if(!parent)
		return
	var/turf/T = get_turf(parent)
	if(!T)
		return
	message_admins("[ADMIN_LOOKUPFLW(user)] has triggered an uplink failsafe explosion at [AREACOORD(T)] The owner of the uplink was [ADMIN_LOOKUPFLW(owner)].")
	log_game("[key_name(user)] triggered an uplink failsafe explosion. The owner of the uplink was [key_name(owner)].")
	explosion(parent, devastation_range = 1, heavy_impact_range = 2, light_impact_range = 3)
	qdel(parent) //Alternatively could brick the uplink.

/datum/component/uplink/proc/purchase_raw_tc(mob/user, amount)
	if(amount <= 0 || amount > telecrystals)
		return FALSE
	telecrystals -= amount
	var/tc_type = is_syndicate ? /obj/item/stack/telecrystal : /obj/item/stack/telecrystal/inteq
	var/tcs = new tc_type(get_turf(user), amount)
	user.put_in_hands(tcs)
	log_uplink("[key_name(user)] purchased [amount] raw telecrystals from [parent]'s uplink")
	return TRUE

