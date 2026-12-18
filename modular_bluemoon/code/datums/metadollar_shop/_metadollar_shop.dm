#define METADOLLAR_CATALOG_LEGIT "legit"
#define METADOLLAR_CATALOG_SMUGGLE "smuggle"
#define METADOLLAR_CATALOG_ASPECTS "aspects"

/datum/metadollar_shop
	var/client/owner
	var/active_catalog = METADOLLAR_CATALOG_LEGIT

/datum/metadollar_shop/New(client/owner)
	src.owner = owner

/datum/metadollar_shop/ui_state(mob/user)
	return GLOB.always_state

/datum/metadollar_shop/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "MetadollarShop")
		ui.open()

/datum/metadollar_shop/ui_assets(mob/user)
	return list(get_asset_datum(/datum/asset/spritesheet_batched/metadollar_shop))

/datum/metadollar_shop/proc/build_catalog_list(catalog_key)
	var/datum/asset/spritesheet_batched/metadollar_shop/sprites = get_asset_datum(/datum/asset/spritesheet_batched/metadollar_shop)
	var/list/out = list()
	for(var/T in subtypesof(/datum/metadollar_shop_item/item))
		if(T == /datum/metadollar_shop_item/item)
			continue
		var/datum/metadollar_shop_item/item/I = new T()
		if(!I.is_visible(src))
			qdel(I)
			continue
		if(I.catalog != catalog_key)
			qdel(I)
			continue
		out += list(list(
			"id" = "[T]",
			"name" = I.name,
			"desc" = I.desc,
			"cost" = I.cost,
			"minPlayers" = I.minimum_players,
			"sprite" = sprites.icon_class_name(sprites.sprite_id(T)),
		))
		qdel(I)
	return out

/datum/metadollar_shop/proc/build_aspect_list()
	var/datum/asset/spritesheet_batched/metadollar_shop/sprites = get_asset_datum(/datum/asset/spritesheet_batched/metadollar_shop)
	var/list/aspects = list()
	for(var/datum/station_trait/trait_path as anything in subtypesof(/datum/station_trait))
		if(!SSstation.can_purchase_trait(trait_path))
			continue
		aspects += list(list(
			"id" = "[trait_path]",
			"name" = initial(trait_path.metashop_name) || initial(trait_path.name),
			"desc" = initial(trait_path.metashop_description) || initial(trait_path.report_message) || "",
			"cost" = initial(trait_path.metashop_cost),
			"majorHazard" = initial(trait_path.metashop_major_hazard),
			"purchaseBlock" = SSstation.metashop_aspect_trait_purchase_block(trait_path),
			"sprite" = sprites.icon_class_name(sprites.sprite_id(trait_path)),
		))
	return aspects

/datum/metadollar_shop/ui_static_data(mob/user)
	return list(
		METADOLLAR_CATALOG_LEGIT = build_catalog_list(METADOLLAR_CATALOG_LEGIT),
		METADOLLAR_CATALOG_SMUGGLE = build_catalog_list(METADOLLAR_CATALOG_SMUGGLE),
	)

/datum/metadollar_shop/ui_data(mob/user)
	var/list/data = list()
	data["balance"] = owner?.ckey ? SSmetadollars.get_metadollars(owner.ckey) : 0
	data["activeCatalog"] = active_catalog
	data["onlinePlayers"] = length(GLOB.player_list)
	if(active_catalog == METADOLLAR_CATALOG_ASPECTS)
		data[METADOLLAR_CATALOG_ASPECTS] = build_aspect_list()
		data["aspectPurchaseBlock"] = SSstation.metashop_aspect_purchase_block(owner?.ckey)
		data["aspectPurchases"] = length(SSstation.metashop_aspect_buyers)
		data["aspectPurchaseLimit"] = METASHOP_ASPECT_ROUND_LIMIT
	data["leaderboard"] = SSmetadollars?.get_leaderboard_ui_data() || list()
	return data

/datum/metadollar_shop/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(!owner?.prefs)
		return TRUE
	switch(action)
		if("topup")
			var/mob/topupper = usr
			if(!istype(topupper))
				return TRUE
			tgui_alert_async(topupper, "Для пополнения счёта напишите \"SmiLeY\"/\"5mi1ey_owo\". Спасибо!", "Пополнение счёта")
			return TRUE
		if("select_catalog")
			var/catalog = params?["catalog"]
			if(catalog != METADOLLAR_CATALOG_LEGIT && catalog != METADOLLAR_CATALOG_SMUGGLE && catalog != METADOLLAR_CATALOG_ASPECTS)
				return FALSE
			active_catalog = catalog
			return TRUE
		if("buy_aspect")
			var/id = params?["id"]
			if(active_catalog != METADOLLAR_CATALOG_ASPECTS || !istext(id))
				return FALSE
			var/datum/metadollar_shop_item/force_aspect/purchase = new
			purchase.purchase_trait(owner, text2path(id))
			qdel(purchase)
			return TRUE
		if("buy")
			var/id = params["id"]
			if(isnull(id))
				return FALSE
			id = "[id]"
			var/path = text2path(id)
			if(!ispath(path, /datum/metadollar_shop_item/item))
				return FALSE
			var/datum/metadollar_shop_item/entry = new path()
			if(entry.catalog == active_catalog)
				entry.try_purchase(owner)
			qdel(entry)
			return TRUE
	return FALSE

/datum/asset/spritesheet_batched/metadollar_shop
	name = "metadollar_shop"

/datum/asset/spritesheet_batched/metadollar_shop/proc/sprite_id(entry_type)
	return replacetext(copytext("[entry_type]", 2), "/", "-")

#define METADOLLAR_SHOP_PREVIEW_TYPE(entry) (istype(entry, /datum/metadollar_shop_item/item/antag_token) \
	? astype(entry, /datum/metadollar_shop_item/item/antag_token).token_spawn_type \
	: entry.spawn_type)

/datum/asset/spritesheet_batched/metadollar_shop/create_spritesheets()
	// The aspect icon states use sprite_id(trait_path) as their names.
	insert_all_icons(null, 'icons/ui_icons/tgui/metashop_aspects.dmi')
	for(var/entry_type in subtypesof(/datum/metadollar_shop_item/item))
		var/datum/metadollar_shop_item/item/entry = new entry_type()
		var/obj/item/preview_type = METADOLLAR_SHOP_PREVIEW_TYPE(entry)
		var/preview_icon_state = entry.preview_icon_state
		qdel(entry)
		if(!preview_type)
			continue
		var/icon_file = initial(preview_type.icon)
		var/icon_state = preview_icon_state || initial(preview_type.icon_state)
		if(!icon_file || copytext("[icon_file]", -4) != ".dmi" || !length(icon_state) || !icon_exists(icon_file, icon_state))
			continue
		insert_icon(sprite_id(entry_type), uni_icon(icon_file, icon_state, SOUTH, color = initial(preview_type.color)))

#undef METADOLLAR_SHOP_PREVIEW_TYPE
