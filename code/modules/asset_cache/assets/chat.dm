/datum/asset/spritesheet_batched/chat
	name = "chat"
	// Единственный лист, который нельзя собирать отложенно: классы спрайтов отсюда
	// подставляет речь (language.dm, hearted.dm, emoji_parse.dm, say.dm), а не окно tgui.
	// Речь зовут проки с SHOULD_NOT_SLEEP, дособрать лист по требованию оттуда нельзя -
	// значит он обязан быть готов ещё с инициализации.
	load_immediately = TRUE
	/// Файл, из которого языки берут иконку по умолчанию.
	var/default_language_file = 'icons/misc/language.dmi'

/datum/asset/spritesheet_batched/chat/create_spritesheets()
	insert_all_icons("emoji", 'icons/emoji.dmi')
	insert_all_icons("emoji", 'icons/emoji_32.dmi')
	// Значки BYOND-членства сохраняют исходные 32x32 и 28x28; до размера строки их уменьшает CSS чата.
	insert_icon("member-ooc", uni_icon('icons/obj/plushes.dmi', "plushie_nuke"))
	insert_icon("member-aooc", uni_icon('icons/member_content.dmi', "blag"))
	// Берём первые южные кадры из исходных DMI, без отдельного набора копий 16x16.
	var/static/list/profile_icons_by_file = list(
		'icons/obj/plushes.dmi' = list(
			"plushie_nuke", "cat", "plushie_bee", "plushie_slime", "teddy", "ninja_plushie_blue",
			"carpplush", "narplush", "plushie_snake", "plushie_lizard", "plushie_sus",
			"plushie_minisus", "plushie_awwman", "plushie_awake", "securityk9", "drake", "kobold", "plushie_lamp",
			"medihound", "scrubpuppy", "mr_buckety", "dr_scanny", "fermis", "moff",
			"plushie_spacelizard", "malfai", "corgi", "girlycorgi", "fox", "deer", "xeno",
			"gondola", "crab", "pupdozer", "bird", "sergal", "plushie_abductor",
		),
		'icons/obj/tools.dmi' = list(
			"wrench", "crowbar", "welder", "drill_screw", "jaws_cutter", "saw",
		),
		'icons/obj/advancedtools.dmi' = list(
			"adv_multitool", "adv_wrench", "adv_welder",
		),
		'icons/obj/assemblies/electronic_tools.dmi' = list(
			"analyzer", "debugger", "circuit_printer", "upgrade_disk",
		),
		'icons/obj/items_and_weapons.dmi' = list(
			"gavelhammer", "toyhammer", "camera", "binoculars", "umbrella_closed", "skateboard",
			"punching_glove", "blueprints", "pride", "rosary", "paint_red", "latexballon", "banner",
		),
		'icons/obj/food/food.dmi' = list(
			"donkpocket", "waffles", "chocolatebar", "fortune_cookie", "hotdog", "taco",
		),
		'icons/effects/effects.dmi' = list("flux"),
		'icons/obj/module.dmi' = list("nucleardisk"),
	)
	for(var/icon/icon_file as anything in profile_icons_by_file)
		var/list/profile_icons = profile_icons_by_file[icon_file]
		for(var/icon_id in profile_icons)
			insert_icon("ooc-profile-[icon_id]", uni_icon(icon_file, icon_id, SOUTH, 1))
	// Значки профессий перед тегом должности в рации (say.dm), HUD-значки 8x8 вдвое.
	for(var/job_state in icon_states('icons/ui_icons/tgui/jobs.dmi'))
		var/datum/universal_icon/job_badge = uni_icon('icons/ui_icons/tgui/jobs.dmi', job_state)
		insert_icon("job-[job_state]", job_badge.scale(16, 16))
	// pre-loading all lanugage icons also helps to avoid meta
	insert_all_icons("language", default_language_file)
	// catch languages which are pulling icons from another file
	var/list/states_by_file = list()
	for(var/datum/language/language_type as anything in typesof(/datum/language))
		var/icon/language_icon = initial(language_type.icon)
		if(language_icon == default_language_file)
			continue
		var/language_state = initial(language_type.icon_state)
		// Старый DM-путь молча пропускал спрайт, если такого стейта в файле нет
		// (Insert возвращал FALSE), а rust-g на неизвестный стейт валит весь лист.
		// В дереве языков есть абстрактные родители с icon_state = null - раньше они
		// давали спрайт-пустышку "language-", который никто не запрашивал. Сверяемся
		// заранее и кэшируем набор стейтов на файл, чтобы не читать DMI по разу на тип.
		var/list/states = states_by_file["[language_icon]"]
		if(isnull(states))
			states = icon_states(language_icon)
			states_by_file["[language_icon]"] = states
		if(!(language_state in states))
			continue
		insert_icon("language-[language_state]", uni_icon(language_icon, language_state))
