/datum/metadollar_shop
	var/client/owner
	var/inteq_mode = FALSE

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

/datum/metadollar_shop/ui_static_data(mob/user)
	return list(
		"legit" = build_catalog_list("legit"),
		"smuggle" = build_catalog_list("smuggle"),
	)

/datum/metadollar_shop/ui_data(mob/user)
	var/list/data = list()
	data["balance"] = owner?.ckey ? SSmetadollars.get_metadollars(owner.ckey) : 0
	data["inteqMode"] = inteq_mode
	data["onlinePlayers"] = length(GLOB.player_list)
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
		if("toggle_smuggle")
			var/enabled = islist(params) ? params["enabled"] : null
			inteq_mode = isnull(enabled) ? !inteq_mode : enabled == TRUE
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
			if(inteq_mode && entry.catalog != "smuggle")
				qdel(entry)
				return TRUE
			if(!inteq_mode && entry.catalog != "legit")
				qdel(entry)
				return TRUE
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
