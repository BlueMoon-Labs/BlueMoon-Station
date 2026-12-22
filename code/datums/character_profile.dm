/mob/living/carbon/human
	var/datum/description_profile/profile
	/**
	 * Отображение описания и изображений оголенного тела персонажа в окне осмотра вне зависимости от наличия закрывающей одежды. Переключается через панельку.
	 * Не сохраняется в настройках игрока, т.к. задумывается как временное состояние для конкретных ЕРП ситуаций, не требующее переноса между раундами.
	 */
	var/force_naked_flavor = FALSE

/mob/living/silicon/robot
	var/datum/description_profile/robot/profile

/proc/is_erp_antagonist_profile(mob/living/target)
	if(iswendigo(target) || isqareen(target))
		return TRUE
	if(istype(target, /mob/living/simple_animal/hostile/regalrat/lust))
		return TRUE
	if(istype(target, /mob/living/simple_animal))
		var/mob/living/simple_animal/animal = target
		return animal.show_erp_profile
	return FALSE

/client/verb/regenerate_cached_character_appearance()
	set name = "Regenerate Cached Profile Appearance"
	set category = "OOC"
	set desc = "Восстанавливает кэшированный внешний вид вашего персонажа в его профиле."

	if (usr.name in GLOB.cached_previews)
		GLOB.cached_previews[usr.name] = getFlatIcon(usr)
		to_chat(usr, span_notice("Your cached appearance has been regenerated."))
	else
		to_chat(usr, span_boldwarning("Your current mob was not found in the appearance cache."))

GLOBAL_LIST_EMPTY(cached_previews)

/datum/description_profile
	var/datum/weakref/host
	var/list/viewer_screens
	var/list/formatted_text_cache
	var/current_bg_state = "plating"
	var/static/list/preview_backgrounds = list("plating", "engine", "showroomfloor", "freezerfloor", "floor_padded", "grimy")

/datum/description_profile/New(var/host_mob)
	. = ..()
	host = WEAKREF(host_mob)


/datum/description_profile/Destroy(force, ...)
	SStgui.close_uis(src)
	var/mob/M = host?.resolve()
	if(M)
		UnregisterSignal(M, COMSIG_ATOM_UPDATED_ICON)
	host = null
	for(var/mob/viewer as anything in viewer_screens)
		release_examine_screen(viewer, viewer_screens[viewer])
	viewer_screens = null
	formatted_text_cache = null
	return ..()

/datum/description_profile/proc/on_host_icon_updated(datum/source, updates, result)
	SIGNAL_HANDLER
	update_preview()

/datum/description_profile/ui_status(mob/user, datum/ui_state/state)
	. = ..()
	if(. <= UI_DISABLED)
		return .
	var/mob/M = host.resolve()
	if(get_turf(M) == get_turf(user) || (M in view(10, user)))
		return .
	return UI_UPDATE

/datum/description_profile/ui_state()
	return GLOB.always_state

/datum/description_profile/ui_close(mob/user)
	var/atom/movable/screen/map_view/examine_panel_screen/viewer_screen = LAZYACCESS(viewer_screens, user)
	LAZYREMOVE(viewer_screens, user)
	release_examine_screen(user, viewer_screen)

#define EXAMINE_SCREEN_POOL_MAX 2

/// Экраны осмотра одного клиента. Стопка из ~30 plane master'ов стоила ~1 мс на сборку и столько же на снос при каждом открытии окна.
/datum/examine_screen_pool
	var/client/owner
	/// Все экраны пула, и свободные, и открытые: имена их карт уникальны только внутри пула.
	var/list/atom/movable/screen/map_view/examine_panel_screen/screens = list()
	var/list/atom/movable/screen/map_view/examine_panel_screen/idle = list()
	var/serial = 0

/datum/examine_screen_pool/New(client/owner)
	. = ..()
	if(owner)
		src.owner = owner
		RegisterSignal(owner, COMSIG_PARENT_QDELETING, PROC_REF(on_owner_deleted))

/datum/examine_screen_pool/Destroy()
	if(owner)
		UnregisterSignal(owner, COMSIG_PARENT_QDELETING)
		if(owner.examine_screens == src)
			owner.examine_screens = null
		owner = null
	for(var/atom/movable/screen/map_view/examine_panel_screen/screen as anything in screens)
		screen.home_pool = null
	screens = null
	QDEL_LIST(idle)
	return ..()

/datum/examine_screen_pool/proc/on_owner_deleted(client/source)
	SIGNAL_HANDLER
	qdel(src)

/datum/examine_screen_pool/proc/take()
	var/atom/movable/screen/map_view/examine_panel_screen/screen
	if(length(idle))
		screen = idle[length(idle)]
		idle.len--
		return screen
	screen = new
	screen.generate_view("examine_panel_[++serial]_map")
	screen.home_pool = src
	screens += screen
	return screen

/datum/examine_screen_pool/proc/release(atom/movable/screen/map_view/examine_panel_screen/screen)
	if(QDELETED(screen))
		return
	if(screen.home_pool != src || length(idle) >= EXAMINE_SCREEN_POOL_MAX)
		qdel(screen)
		return
	screen.reset_for_pool()
	idle |= screen

#undef EXAMINE_SCREEN_POOL_MAX

/client/var/datum/examine_screen_pool/examine_screens

/proc/take_examine_screen(client/viewer)
	if(!viewer)
		var/atom/movable/screen/map_view/examine_panel_screen/screen = new
		screen.generate_view("examine_panel_[REF(screen)]_map")
		return screen
	if(!viewer.examine_screens)
		viewer.examine_screens = new(viewer)
	return viewer.examine_screens.take()

/proc/release_examine_screen(mob/viewer, atom/movable/screen/map_view/examine_panel_screen/screen)
	if(QDELETED(screen))
		return
	screen.hide_from(viewer)
	var/datum/examine_screen_pool/pool = screen.home_pool
	if(QDELETED(pool))
		qdel(screen)
		return
	pool.release(screen)

/atom/movable/screen/map_view/examine_panel_screen
	name = "description profile screen"
	icon = 'icons/turf/floors.dmi'
	icon_state = "plating"
	var/cached_target_appearance
	/// Этаж, на плоскостях которого нарисована показанная внешность.
	var/shown_offset = 0
	/// Пул клиента, которому принадлежит имя карты экрана.
	var/datum/examine_screen_pool/home_pool
	/// Окно, чьего показа ждёт экран: в пул он уходит без этой подписки.
	var/datum/tgui_window/awaited_window

/atom/movable/screen/map_view/examine_panel_screen/ensure_plane_group()
	if(!popup_plane_group)
		popup_plane_group = new /datum/plane_master_group/popup/on_demand(PLANE_GROUP_POPUP_WINDOW(src), assigned_map)
	popup_plane_group.ensure_popup_depth(shown_offset)
	return popup_plane_group

/atom/movable/screen/map_view/examine_panel_screen/Destroy()
	if(home_pool)
		home_pool.screens -= src
		home_pool.idle -= src
		home_pool = null
	cached_target_appearance = null
	awaited_window = null
	return ..()

/atom/movable/screen/map_view/examine_panel_screen/display_to(mob/show_to, datum/tgui_window/window)
	if(window && !window.visible)
		awaited_window = window
	return ..()

/atom/movable/screen/map_view/examine_panel_screen/proc/reset_for_pool()
	if(awaited_window)
		UnregisterSignal(awaited_window, COMSIG_TGUI_WINDOW_VISIBLE)
		awaited_window = null
	cut_overlays()
	cached_target_appearance = null
	setDir(initial(dir))
	icon_state = initial(icon_state)

/atom/movable/screen/map_view/examine_panel_screen/proc/update_character(mob/target)
	var/target_appearance = target.appearance
	if(cached_target_appearance == target_appearance)
		return
	var/mutable_appearance/current_mob_appearance = new(target)
	current_mob_appearance.setDir(SOUTH)
	current_mob_appearance.transform = matrix()
	current_mob_appearance.pixel_x = 0
	current_mob_appearance.pixel_y = 0
	cut_overlays()
	add_overlay(current_mob_appearance)
	cached_target_appearance = target_appearance
	shown_offset = PLANE_TO_OFFSET(target.plane)
	popup_plane_group?.ensure_popup_depth(shown_offset)

/datum/description_profile/ui_static_data(mob/user, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	var/data[0]
	var/mob/living/M = host.resolve()

	data["directory_visible"] = M?.client?.prefs?.show_in_directory

	// BLUEMOON EDIT START - перепривязка к ДНК и майнду флаворов

	if(iscarbon(M))
		var/mob/living/carbon/H = M
		data["oocnotes"] = format_text("oocnotes", H.dna?.ooc_notes)
		// mechanical_erp_verbs_examine AHEAD
		if(H.client?.prefs.toggles & VERB_CONSENT)
			data["erp_verbs"] = "Allowed"
		else
			data["erp_verbs"] = "Text Only"
		// mechanical_erp_verbs_examine END
	if(!iscarbon(M) && M)
		var/datum/preferences/prefs = M.client?.prefs
		var/list/features = prefs?.features
		data["oocnotes"] = format_text("oocnotes", M.mind?.ooc_notes || (features ? features["ooc_notes"] : null))
		if(is_erp_antagonist_profile(M))
			data["flavortext"] = ""
			data["hide_body_description"] = TRUE
		else
			data["flavortext"] = format_text("flavortext", M.mind?.flavor_text || (features ? features["flavor_text"] : null))
		data["species_name"] = "ЕРП-антагонист"
		data["custom_species_lore"] = ""
		if(prefs && (prefs.toggles & VERB_CONSENT))
			data["erp_verbs"] = "Allowed"
		else
			data["erp_verbs"] = "Text Only"
	if (isobserver(user))
		data["security_records"] = format_text("security_records", html_decode(M?.client?.prefs.security_records)) // Призраки видят записи в профиле персонажа.
		data["medical_records"] = format_text("medical_records", html_decode(M?.client?.prefs.medical_records))
	// BLUEMOON EDIT END
	data["vore_tag"] = M?.client?.prefs?.vorepref || "No"
	data["erp_tag"] = M?.client?.prefs?.erppref || "No"
	data["mob_tag"] = M?.client?.prefs?.mobsexpref || "No"
	data["nc_tag"] = M?.client?.prefs?.nonconpref || "No"
	data["unholy_tag"] = M?.client?.prefs?.unholypref || "No"
	data["unholy_hard_tag"] = M?.client?.prefs?.unholyhardpref || "No"
	data["extreme_tag"] = M?.client?.prefs?.extremepref || "No"
	data["very_extreme_tag"] = M?.client?.prefs?.extremeharm || "No"
	data["tattoo_tag"] = M?.client?.prefs?.tattoopref || "No"
	add_antag_opt_in_data(data, M)

	return data

/datum/description_profile/proc/add_antag_opt_in_data(list/data, mob/living/target)
	var/level = target?.mind ? target.mind.get_effective_antag_opt_in_level() : antag_opt_in_default_level()
	data["antag_opt_in"] = antag_opt_in_level_name(level)
	data["antag_opt_in_color"] = antag_opt_in_level_color(level)
	data["antag_opt_in_desc"] = GLOB.antag_opt_in_descriptions["[level]"]

/proc/format_flavor_for_tgui(text)
	if(!text)
		return ""
	var/encoded = html_encode(text)
	var/parsed = parsemarkdown_basic(encoded, hyperlink = FALSE)
	// Заголовки, разделители и списки уже имеют отступы. Сохраняем переносы внутри обычного текста.
	var/static/regex/before_block = regex(@"\n{1,2}(?=<(?:h[2-5]|hr|ul|/ul|li)>)", "g")
	var/static/regex/after_block = regex(@"(</h[2-5]>|<hr>|</ul>)\n{1,2}", "g")
	parsed = replacetext(parsed, before_block, "")
	parsed = replacetext(parsed, after_block, "$1")
	parsed = replacetext(parsed, "</center>\n", "</center>")
	return replacetext(parsed, "\n", "<br>")

/datum/description_profile/proc/format_text(field, text)
	if(!text)
		LAZYREMOVE(formatted_text_cache, field)
		return ""
	var/list/cached = LAZYACCESS(formatted_text_cache, field)
	if(cached && cached[1] == text)
		return cached[2]
	var/formatted = format_flavor_for_tgui(text)
	LAZYSET(formatted_text_cache, field, list(text, formatted))
	return formatted

/datum/description_profile/ui_data(mob/user)
	. = ..()
	var/data[0]
	var/mob/living/M = host.resolve()
	var/unknown = FALSE
	var/profile_name = M.get_visible_name()
	var/unknown_name = "Неизвестный"

	var/atom/movable/screen/map_view/examine_panel_screen/viewer_screen = LAZYACCESS(viewer_screens, user)
	data["character_ref"] = viewer_screen?.assigned_map
	// BLUEMOON EDIT START - правка видимости текстов персонажа и привязка их к ДНК
	if (iscarbon(M))
		var/mob/living/carbon/C = M
		unknown = (C.wear_mask && (C.wear_mask.flags_inv & HIDEFACE) && !isobserver(user)) || (C.head && (C.head.flags_inv & HIDEFACE) && !isobserver(user))
		if(ishuman(C))
			var/mob/living/carbon/human/H = C
			unknown = H.examine_identity_hidden(user, check_prosopagnosia = FALSE)
			unknown_name = H.examine_unknown_name(user)
		if(is_erp_antagonist_profile(C))
			data["flavortext"] = ""
			data["flavortext_naked"] = ""
			data["hide_body_description"] = TRUE
		else
			data["flavortext"] = (!unknown) ? format_text("flavortext", C.dna?.flavor_text) : "Скрыто"
		data["headshot_links"] = (!unknown) ? (C.dna.headshot_links.Copy() || "") : list()
		data["species_name"] = (!unknown) ? (C.dna?.custom_species || C.dna?.species) : "????"
		var/race_lore = C.dna?.custom_species_lore
		if(!length(race_lore) && !length(C.dna?.custom_species)) // BLUEMOON ADD - лор вида подставляем только без своего названия вида, иначе профиль описывал бы другой вид
			var/datum/species/species_datum = C.dna?.species
			if(species_datum)
				race_lore = species_datum.get_species_lore_text() // BLUEMOON ADD - лор вида, если игрок не задал свой
		data["custom_species_lore"] = (!unknown) ? format_text("custom_species_lore", race_lore) : ""
		if (istype(M, /mob/living/carbon/human))
			var/mob/living/carbon/human/H = C
			var/can_see_naked = !unknown && H.can_show_naked_flavor() && !is_erp_antagonist_profile(H)
			data["flavortext_naked"] = can_see_naked ? format_text("flavortext_naked", C.dna?.naked_flavor_text) : ""
			data["headshot_naked_links"] =  (check_rights_for(user.client, R_ADMIN) && isobserver(user)) || ((!unknown) && can_see_naked) ? (C.dna.headshot_naked_links.Copy() || "") : list()
	// BLUEMOON EDIT END

	data["is_unknown"] = unknown
	data["profile_name"] = unknown ? unknown_name : profile_name

	return data

/datum/description_profile/proc/update_preview(mob/user)
	var/mob/living/M = host.resolve()
	if(!M)
		return

	var/list/screens_to_update = list()
	if(user)
		var/atom/movable/screen/map_view/examine_panel_screen/vs = LAZYACCESS(viewer_screens, user)
		if(vs)
			screens_to_update += vs
	else
		for(var/mob/viewer in viewer_screens)
			screens_to_update += viewer_screens[viewer]

	for(var/atom/movable/screen/map_view/examine_panel_screen/vs as anything in screens_to_update)
		vs.icon_state = current_bg_state
		vs.update_character(M)

/datum/description_profile/ui_interact(mob/user, datum/tgui/ui, datum/tgui/parent_ui)
	var/mob/living/M = host.resolve()

	var/atom/movable/screen/map_view/examine_panel_screen/viewer_screen = LAZYACCESS(viewer_screens, user)
	if(isnull(viewer_screen))
		viewer_screen = take_examine_screen(user.client)
		LAZYSET(viewer_screens, user, viewer_screen)

	viewer_screen.icon_state = current_bg_state
	viewer_screen.update_character(M)

	ui = SStgui.try_update_ui(user, src, ui)
	if (!ui)
		ui = new(user, src, "CharacterProfile", "Профиль персонажа")
		ui.open()
		viewer_screen.display_to(user, ui.window)

/datum/description_profile/ui_act(action, list/params)
	. = ..()
	if (.)
		return

	var/atom/movable/screen/map_view/examine_panel_screen/viewer_screen = LAZYACCESS(viewer_screens, usr)

	switch (action)
		if("character_directory")
			var/static/datum/character_directory/character_directory = new
			character_directory.ui_interact(usr)
		if("char_right")
			if(viewer_screen)
				viewer_screen.setDir(turn(viewer_screen.dir, -90))
		if("char_left")
			if(viewer_screen)
				viewer_screen.setDir(turn(viewer_screen.dir, 90))
		if("change_background")
			current_bg_state = next_list_item(current_bg_state, preview_backgrounds)
			update_preview()
			return TRUE


/datum/description_profile/robot/ui_interact(mob/user, datum/tgui/ui)
	var/mob/living/M = host.resolve()
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "CyborgProfile", "Профиль юнита [M || "неизвестный юнит"]")
		ui.open()

/datum/description_profile/robot/ui_static_data(mob/user, datum/tgui/ui, datum/ui_state/state)
	var/data[0]
	data["auto_headshot_url"] = null
	var/mob/living/M = host.resolve()
	if(!M || !istype(M))
		return
	if(M.mind)
		data["silicon_flavor_text"] = format_text("silicon_flavor_text", M.mind.silicon_flavor_text)
		data["oocnotes"] = format_text("oocnotes", M.mind.ooc_notes)
		var/list/headshot_links
		if(M.mind.auto_borg_headshot)
			headshot_links = list()
			if(user?.client)
				var/auto_headshot = costly_icon2html(M, user.client, sourceonly = TRUE)
				if(auto_headshot)
					headshot_links += auto_headshot
					data["auto_headshot_url"] = auto_headshot
		else
			headshot_links = M.mind.headshot_links.Copy() || list()
		data["headshot_links"] = headshot_links
	if(M.client?.prefs)
		var/datum/preferences/prefs = M.client.prefs
		data["vore_tag"] = prefs.vorepref
		data["erp_tag"] = prefs.erppref
		data["mob_tag"] = prefs.mobsexpref
		data["nc_tag"] = prefs.nonconpref
		data["unholy_tag"] = prefs.unholypref
		data["unholy_hard_tag"] = prefs.unholyhardpref
		data["extreme_tag"] = prefs.extremepref
		data["very_extreme_tag"] = prefs.extremeharm
		data["tattoo_tag"] = prefs.tattoopref
	else for(var/i in list("vore_tag", "erp_tag", "mob_tag", "nc_tag", "unholy_tag", "unholy_hard_tag", "extreme_tag", "very_extreme_tag", "tattoo_tag"))
		data[i] = "No"
	add_antag_opt_in_data(data, M)

	return data
