/// The real Chocolate Doom engine, entirely on the client.
/datum/computer_file/program/doom
	filename = "ntdoom"
	filedesc = "DOOM"
	extended_desc = "Легендарный шутер 1993 года. Первый эпизод включён; можно загрузить WAD полной версии. WASD — движение, стрелки — поворот, Ctrl — огонь, пробел — использовать."
	program_icon_state = "arcade"
	program_icon = "gamepad"
	category = PROGRAM_CATEGORY_MISC
	size = 12
	usage_flags = PROGRAM_ALL
	available_on_ntnet = TRUE
	requires_ntnet = FALSE
	tgui_id = "NtosDoom"

/datum/computer_file/program/doom/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/simple/ntos_doom),
		get_asset_datum(/datum/asset/simple/ntos_doom_shareware),
	)

/datum/computer_file/program/doom/ui_static_data(mob/user)
	return list("arcade" = FALSE)

/datum/computer_file/program/doom/ui_data(mob/user)
	return get_header_data()

/datum/asset/simple/ntos_doom
	assets = list(
		"doom-player.html" = 'html/doom/player.html',
		"doom-engine.js" = 'html/doom/engine.js',
	)

/datum/asset/simple/ntos_doom_shareware
	assets = list("doom-shareware.js" = 'html/doom/shareware.js')
