/datum/preferences/update_character(current_version, savefile/S, datum/player_save_document/document)
	. = ..()
	if(current_version < 48.5)	//need to rewrite languages into a list, not being a list or null
		if(isnull(language))	//causes it to block preferences panel to be blocked and constant runtimes
			language = list()
		else
			var/tmp = language
			language = list(tmp)

/datum/preferences/update_preferences(current_version, savefile/S)
	// Citadel added a new bitfield to toggles, we need to push our prefs forward starting from the last bit
	if(current_version < 55)
		if(CHECK_BITFIELD(toggles, VERB_CONSENT))
			DISABLE_BITFIELD(toggles, VERB_CONSENT)
			ENABLE_BITFIELD(toggles, LEWD_VERB_SOUNDS)
		if(CHECK_BITFIELD(toggles, SOUND_BARK))
			DISABLE_BITFIELD(toggles, SOUND_BARK)
			ENABLE_BITFIELD(toggles, VERB_CONSENT)

	if(current_version < 59.1)
		// Just invert it, now it's a switch to see if you want it on, rather than off.
		TOGGLE_BITFIELD(toggles, LEWD_VERB_SOUNDS)

		// It may not be a default on cit, but this is meant to be default here at least.
		long_strip_menu = TRUE

	if(current_version < 75)
		toggles |= SOUND_EMOTE

	if(current_version < 76)
		mentor_toggles |= SOUND_MENTORHELP
		toggles |= SOUND_FAX

	. = ..()

/datum/preferences/write_preferences(bypass_cooldown, silent, list/patch_context)
	. = ..()
	if(!istype(., /savefile) && !istype(., /datum/player_save_document))
		return FALSE
	var/datum/player_save_document/document = istype(., /datum/player_save_document) ? . : null
	var/savefile/S = document ? null : .
	WRITE_PLAYER_SAVE(S, document, "favorite_interactions", favorite_interactions)

	WRITE_PLAYER_SAVE(S, document, "custom_verb_consent", custom_verb_consent)

	WRITE_PLAYER_SAVE(S, document, "show_heart_over_self", show_heart_over_self)
	WRITE_PLAYER_SAVE(S, document, "interaction_effect", interaction_effect)
	WRITE_PLAYER_SAVE(S, document, "block_partner_pixel_shift", block_partner_pixel_shift)
	WRITE_PLAYER_SAVE(S, document, "panel_tab_toggles", panel_tab_toggles)
	WRITE_PLAYER_SAVE(S, document, "dynamic_window_size", dynamic_window_size)
	WRITE_PLAYER_SAVE(S, document, "compact_custom_tab", compact_custom_tab)

	WRITE_PLAYER_SAVE(S, document, "use_arousal_multiplier", use_arousal_multiplier)
	WRITE_PLAYER_SAVE(S, document, "arousal_multiplier", arousal_multiplier)
	WRITE_PLAYER_SAVE(S, document, "use_moaning_multiplier", use_moaning_multiplier)
	WRITE_PLAYER_SAVE(S, document, "moaning_multiplier", moaning_multiplier)
	// Кастомные стоны сохраняются в слоте персонажа (character[slot]), см. bluemoon_character_pref_save.
	// Bluemoon prefs root (must run last вЂ” СЃРј. modular_bluemoon/preferences_savefile.dm)
	WRITE_PLAYER_SAVE(S, document, "favorite_tracks", favorite_tracks)
	WRITE_PLAYER_SAVE(S, document, "favorite_hair_styles", favorite_hair_styles)
	WRITE_PLAYER_SAVE(S, document, "playlists", playlists)
	WRITE_PLAYER_SAVE(S, document, "favorite_paintings_md5", favorite_paintings_md5)
	WRITE_PLAYER_SAVE(S, document, "metadollar_minute_pool", metadollar_minute_pool)
	WRITE_PLAYER_SAVE(S, document, "metadollar_pending_items", metadollar_pending_items)
	return .

/datum/preferences/read_preferences(bypass_cooldown)
	. = ..()
	if(!istype(., /savefile) && !istype(., /datum/player_save_document))
		return FALSE
	var/datum/player_save_document/document = istype(., /datum/player_save_document) ? . : null
	var/savefile/S = document ? null : .
	READ_PLAYER_SAVE(S, document, "favorite_interactions", favorite_interactions)

	READ_PLAYER_SAVE(S, document, "use_arousal_multiplier", use_arousal_multiplier)
	READ_PLAYER_SAVE(S, document, "arousal_multiplier", arousal_multiplier)
	READ_PLAYER_SAVE(S, document, "use_moaning_multiplier", use_moaning_multiplier)
	READ_PLAYER_SAVE(S, document, "moaning_multiplier", moaning_multiplier)

	favorite_interactions = SANITIZE_LIST(favorite_interactions)

	for(var/interaction in favorite_interactions)
		if(findtext(interaction, CUSTOM_INTERACTION_PREFIX))
			continue
		var/datum/interaction/interaction_path = ispath(interaction) ? interaction : text2path(interaction)
		if(!interaction_path)
			LAZYREMOVE(favorite_interactions, interaction)
			continue
		if(!initial(interaction_path.description))
			LAZYREMOVE(favorite_interactions, interaction)
			continue

	READ_PLAYER_SAVE(S, document, "custom_verb_consent", custom_verb_consent)
	custom_verb_consent = sanitize_integer(custom_verb_consent, 0, 1, TRUE)

	READ_PLAYER_SAVE(S, document, "show_heart_over_self", show_heart_over_self)
	show_heart_over_self = sanitize_integer(show_heart_over_self, 0, 1, initial(show_heart_over_self))

	READ_PLAYER_SAVE(S, document, "interaction_effect", interaction_effect)
	if(!(interaction_effect in GLOB.interaction_effects_list))
		interaction_effect = initial(interaction_effect)
	READ_PLAYER_SAVE(S, document, "block_partner_pixel_shift", block_partner_pixel_shift)
	block_partner_pixel_shift = sanitize_integer(block_partner_pixel_shift, 0, 1, initial(block_partner_pixel_shift))

	READ_PLAYER_SAVE(S, document, "panel_tab_toggles", panel_tab_toggles)
	panel_tab_toggles = sanitize_integer(panel_tab_toggles, 0, ALL_INTERACTION_MENU_TABS, initial(panel_tab_toggles))
	READ_PLAYER_SAVE(S, document, "dynamic_window_size", dynamic_window_size)
	dynamic_window_size = sanitize_integer(dynamic_window_size, 0, 1, initial(dynamic_window_size))
	READ_PLAYER_SAVE(S, document, "compact_custom_tab", compact_custom_tab)
	compact_custom_tab = sanitize_integer(compact_custom_tab, 0, 1, initial(compact_custom_tab))

	use_arousal_multiplier = sanitize_integer(use_arousal_multiplier, 0, 1, initial(use_arousal_multiplier))
	arousal_multiplier = sanitize_integer(arousal_multiplier, 0, 300, initial(arousal_multiplier))
	use_moaning_multiplier = sanitize_integer(use_moaning_multiplier, 0, 1, initial(use_moaning_multiplier))
	moaning_multiplier = sanitize_integer(moaning_multiplier, 0, 100, initial(moaning_multiplier))
	READ_PLAYER_SAVE(S, document, "favorite_tracks", favorite_tracks)
	favorite_tracks = sanitize_jukebox_track_list(favorite_tracks)
	READ_PLAYER_SAVE(S, document, "favorite_hair_styles", favorite_hair_styles)
	favorite_hair_styles = sanitize_hair_style_favorites(favorite_hair_styles)
	READ_PLAYER_SAVE(S, document, "favorite_paintings_md5", favorite_paintings_md5)
	favorite_paintings_md5 = SANITIZE_LIST(favorite_paintings_md5)
	READ_PLAYER_SAVE(S, document, "playlists", playlists)
	playlists = sanitize_jukebox_playlists(playlists)
	READ_PLAYER_SAVE(S, document, "metadollar_minute_pool", metadollar_minute_pool)
	metadollar_minute_pool = isnum(metadollar_minute_pool) ? clamp(round(metadollar_minute_pool), 0, 500) : 0
	READ_PLAYER_SAVE(S, document, "metadollar_pending_items", metadollar_pending_items)
	metadollar_pending_items = SANITIZE_LIST(metadollar_pending_items)
	return .

/datum/preferences/proc/sand_character_pref_load(savefile/S, persist_migration = TRUE, datum/player_save_document/document, needs_update)
	READ_PLAYER_SAVE(S, document, "custom_interactions", custom_interactions)
	if(!document && isnull(custom_interactions))
		// Legacy-данные лежали в корне сейвфайла — переносим их в текущий слот персонажа.
		// Миграция выполняется один раз: маркер в корне запрещает копировать список в новые слоты.
		var/current_dir = S.cd
		S.cd = "/"
		var/migrated = FALSE
		S["custom_interactions_migrated"] >> migrated
		var/list/legacy_custom_interactions
		S["custom_interactions"] >> legacy_custom_interactions
		if(!migrated && islist(legacy_custom_interactions))
			custom_interactions = legacy_custom_interactions
			S.cd = current_dir
			WRITE_FILE(S["custom_interactions"], custom_interactions)
			S.cd = "/"
			WRITE_FILE(S["custom_interactions_migrated"], TRUE)
			// Список и маркер фиксируются вместе, иначе следующий слот снова скопирует корень.
			if(persist_migration && !commit_player_save(S, current_dir))
				S.cd = current_dir
				return FALSE
		S.cd = current_dir
	custom_interactions = SANITIZE_LIST(custom_interactions)
	for(var/i in length(custom_interactions) to 1 step -1)
		var/datum/interaction/custom/custom = custom_interactions[i]
		if(!istype(custom))
			custom_interactions.Cut(i, i + 1)
			continue
		custom.sanitize_values()
		if(!custom.name || !custom.message)
			custom_interactions.Cut(i, i + 1)
			continue
	var/max_customs = get_custom_interaction_limit()
	if(length(custom_interactions) > max_customs)
		custom_interactions.Cut(max_customs + 1)

	if(needs_update >= 0 && needs_update < 88)
		for(var/datum/interaction/custom/custom as anything in custom_interactions)
			custom.requires_review = TRUE
	return TRUE

/datum/preferences/proc/sand_character_pref_save(savefile/S, datum/player_save_document/document)
	WRITE_PLAYER_SAVE(S, document, "custom_interactions", custom_interactions)
