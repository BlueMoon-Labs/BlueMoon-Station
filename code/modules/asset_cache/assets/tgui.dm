/datum/asset/simple/tgui
	keep_local_name = TRUE
	assets = list(
		"tgui.bundle.js" = file("tgui/public/tgui.bundle.js"),
		"tgui.bundle.css" = file("tgui/public/tgui.bundle.css"),
	)

/datum/asset/simple/tgui_forge
	assets = list(
		"forge_stage.webp" = 'tgui/packages/tgui/assets/forge_stage.webp',
		"forge_monitor_on.webp" = 'tgui/packages/tgui/assets/forge_monitor_on.webp',
		"forge_load.webp" = 'tgui/packages/tgui/assets/forge_load.webp',
		"forge_welding.webp" = 'tgui/packages/tgui/assets/forge_welding.webp',
	)

GLOBAL_LIST_EMPTY(tgui_lazy_assets)

/datum/asset/simple/tgui_lazy
	_abstract = /datum/asset/simple/tgui_lazy
	keep_local_name = TRUE
	var/interface_name

/datum/asset/simple/tgui_lazy/New(interface_name, file_ref)
	src.interface_name = interface_name
	assets = list("tgui.lazy.[lowertext(interface_name)].bundle.js" = file_ref)
	register()
	GLOB.tgui_lazy_assets[interface_name] = src

/datum/asset/simple/tgui_lazy/get_url_mappings()
	. = ..()
	var/dev_server_ip = CONFIG_GET(string/tgui_dev_server_ip)
	if(!length(dev_server_ip))
		dev_server_ip = world.GetConfig("env", "TGUI_DEV_SERVER_IP")
	if(!length(dev_server_ip))
		return
	for(var/name in .)
		.[name] = tgui_resolve_asset_url(name, .[name], dev_server_ip)

/proc/tgui_lazy_asset_file(interface_name)
	switch(interface_name)
		if("NtosWiki")
			return file("tgui/public/tgui.lazy.ntoswiki.bundle.js")
		if("AntagInfoBloodBrother")
			return file("tgui/public/tgui.lazy.antaginfobloodbrother.bundle.js")
		if("DnaConsole")
			return file("tgui/public/tgui.lazy.dnaconsole.bundle.js")
		if("ForbiddenLore")
			return file("tgui/public/tgui.lazy.forbiddenlore.bundle.js")
		if("Hypertorus")
			return file("tgui/public/tgui.lazy.hypertorus.bundle.js")
		if("NtosPapirus")
			return file("tgui/public/tgui.lazy.ntospapirus.bundle.js")
		if("NtosSyndimatic")
			return file("tgui/public/tgui.lazy.ntossyndimatic.bundle.js")
		if("PaiSoftware")
			return file("tgui/public/tgui.lazy.paisoftware.bundle.js")
		if("PortalDevice")
			return file("tgui/public/tgui.lazy.portaldevice.bundle.js")
		if("SentientDisease")
			return file("tgui/public/tgui.lazy.sentientdisease.bundle.js")
		if("SynthSystem")
			return file("tgui/public/tgui.lazy.synthsystem.bundle.js")
	return null

/proc/get_tgui_lazy_asset(interface_name)
	var/list/cache = GLOB.tgui_lazy_assets
	if(cache[interface_name])
		return cache[interface_name]
	var/file_ref = tgui_lazy_asset_file(interface_name)
	if(!file_ref)
		return null
	var/datum/asset/simple/tgui_lazy/lazy_asset = new /datum/asset/simple/tgui_lazy(interface_name, file_ref)
	return lazy_asset

/datum/asset/simple/tgui_panel
	keep_local_name = TRUE
	assets = list(
		"tgui-panel.bundle.js" = file("tgui/public/tgui-panel.bundle.js"),
		"tgui-panel.bundle.css" = file("tgui/public/tgui-panel.bundle.css"),
	)

/datum/asset/simple/examine_placeholders
	assets = list(
		"noheadshot_dark.png" = 'html/noheadshot_dark.png',
		"noheadshot_light.png" = 'html/noheadshot_light.png',
	)
