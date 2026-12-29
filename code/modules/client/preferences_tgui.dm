/**
 * Выставить приоритет роли антагониста в be_special. Возвращает TRUE, если преф изменился.
 *
 * be_special ассоциативен, поэтому запись обязана идти по ключу - `be_special[role] = priority`.
 * Так было не всегда: старый код писал через `be_special += role`, а это на ассоциативном
 * списке дописывает НОВЫЙ элемент с тем же ключом и значением null. Значение получало
 * только первое вхождение, а выключение через `-=` снимало лишь одно из дублей, так что
 * роль оставалась включённой. Испорченные этим сейвы чинит миграция 78.
 *
 * * role - строка из GLOB.special_roles
 * * priority - отрицательное значение выключает роль, иначе это приоритет выдачи
 */
/datum/preferences/proc/set_antag_preference(role, priority)
	if(!(role in GLOB.special_roles))
		return FALSE
	if(priority < 0)
		if(!(role in be_special))
			return FALSE
		//чистим до конца: старые сейвы могли накопить дубли ключа
		while(role in be_special)
			be_special -= role
		// Глобальное выключение снимает и поэтапные отметки: роль не включена.
		be_special_stage_disabled -= role
		return TRUE
	be_special[role] = priority
	// Глобальное включение включает роль на всех этапах.
	be_special_stage_disabled -= role
	return TRUE

/datum/preferences/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		INVOKE_ASYNC(src, PROC_REF(refresh_antag_preference_bans), user.client)
		ui = new(user, src, "GamePreferences")
		ui.title = "Настройки"
		ui.open()

/datum/preferences/ui_status(mob/user, datum/tgui/ui)
	return UI_INTERACTIVE

/datum/preferences/ui_state(mob/user)
	return GLOB.self_state

/datum/preferences/ui_assets()
	. = ..() || list()
	. += get_asset_datum(/datum/asset/spritesheet_batched/antag_preferences)

/datum/preferences/ui_data(mob/user)
	. = list()
	.["hotkeys"] = hotkeys

	// Sound toggles
	.["sound_lobby"] = !!(toggles & SOUND_LOBBY)
	.["sound_midi"] = !!(toggles & SOUND_MIDI)
	.["sound_instruments"] = !!(toggles & SOUND_INSTRUMENTS)
	.["sound_jukeboxes"] = !!(toggles & SOUND_JUKEBOXES)
	.["sound_personal_jukeboxes"] = !!(toggles & SOUND_PERSONAL_JUKEBOXES)
	.["sound_ambience"] = !!(toggles & SOUND_AMBIENCE)
	.["sound_ship_ambience"] = !!(toggles & SOUND_SHIP_AMBIENCE)
	.["sound_announcements"] = !!(toggles & SOUND_ANNOUNCEMENTS)
	.["sound_bark"] = !!(toggles & SOUND_BARK)
	.["sound_tts"] = !!(sound_toggles & SOUND_TTS)
	.["sound_emote"] = !!(toggles & SOUND_EMOTE)
	.["sound_prayers"] = !!(toggles & SOUND_PRAYERS)
	.["sound_adminhelp"] = !!(toggles & SOUND_ADMINHELP)
	.["sound_mentorhelp"] = !!(mentor_toggles & SOUND_MENTORHELP)
	.["sound_fax"] = !!(toggles & SOUND_FAX)
	.["sound_reverb"] = !!sound_reverb
	.["sound_actions_button"] = !!(sound_toggles & SOUND_BUTTONS)

	// Sound volumes
	.["sound_volume_master"] = sound_volume_master
	.["sound_volume_buttons"] = sound_volume_buttons
	.["sound_volume_midi"] = sound_volume_midi
	.["sound_volume_ambience"] = sound_volume_ambience
	.["sound_volume_ship_ambience"] = sound_volume_ship_ambience
	.["sound_volume_announcements"] = sound_volume_announcements
	.["sound_volume_bark"] = sound_volume_bark
	.["sound_volume_prayers"] = sound_volume_prayers
	.["sound_volume_adminhelp"] = sound_volume_adminhelp
	.["sound_volume_mentorhelp"] = sound_volume_mentorhelp
	.["sound_volume_fax"] = sound_volume_fax
	.["sound_volume_instruments"] = sound_volume_instruments
	.["sound_volume_jukeboxes"] = sound_volume_jukeboxes
	.["sound_volume_emote"] = sound_volume_emote
	.["sound_volume_personal_jukeboxes"] = sound_volume_personal_jukeboxes
	.["sound_volume_heretic_dance"] = sound_volume_heretic_dance
	.["sound_volume_heretic_sky"] = sound_volume_heretic_sky

	// Graphics toggles
	.["parallax"] = parallax
	.["blink_display"] = blink_display
	.["ambient_occlusion"] = ambientocclusion
	.["ash_storm_particles"] = ash_storm_particles
	.["multiz_parallax"] = multiz_parallax
	.["widescreen"] = widescreenpref
	.["fullscreen"] = fullscreen
	.["fit_viewport"] = auto_fit_viewport
	.["clientfps"] = clientfps
	.["outline_enabled"] = outline_enabled
	.["screentip_pref"] = (screentip_pref == SCREENTIP_PREFERENCE_ENABLED)
	.["screentip_images"] = screentip_images
	.["tgui_fancy"] = tgui_fancy
	.["tgui_lock"] = tgui_lock
	.["chat_on_map"] = chat_on_map
	.["chat_on_map_looc"] = chat_on_map_looc
	.["see_chat_non_mob"] = see_chat_non_mob
	.["see_chat_emotes"] = see_chat_emotes
	.["runechat_anim"] = runechat_anim
	.["runechat_speech_fx"] = runechat_speech_fx
	.["runechat_lifespan_percent"] = runechat_lifespan_percent
	.["runechat_text_size"] = runechat_text_size
	.["runechat_font"] = runechat_font
	.["runechat_backdrop"] = runechat_backdrop
	.["runechat_outline"] = runechat_outline
	.["runechat_outline_color"] = runechat_outline_color
	.["runechat_opacity"] = runechat_opacity
	.["runechat_color_mode"] = runechat_color_mode
	.["runechat_width"] = runechat_width
	.["runechat_exit"] = runechat_exit
	.["runechat_stack_limit"] = runechat_stack_limit
	.["runechat_custom_color"] = runechat_custom_color
	.["runechat_show_whisper"] = runechat_show_whisper
	.["runechat_show_self"] = runechat_show_self
	.["runechat_show_icons"] = runechat_show_icons
	.["runechat_preview_available"] = runechat_preview_available(user)
	.["hud_button_flashes"] = hud_toggle_flash

	// Chat toggles
	.["chat_ooc"] = !!(chat_toggles & CHAT_OOC)
	.["chat_looc"] = !!(chat_toggles & CHAT_LOOC)
	.["chat_ghostears"] = !!(chat_toggles & CHAT_GHOSTEARS)
	.["chat_ghostsight"] = !!(chat_toggles & CHAT_GHOSTSIGHT)
	.["chat_ghostwhisper"] = !!(chat_toggles & CHAT_GHOSTWHISPER)
	.["chat_ghostpda"] = !!(chat_toggles & CHAT_GHOSTPDA)
	.["chat_ghostradio"] = !!(chat_toggles & CHAT_GHOSTRADIO)
	.["chat_dead"] = !!(chat_toggles & CHAT_DEAD)
	.["chat_prayer"] = !!(chat_toggles & CHAT_PRAYER)
	.["chat_radio"] = !!(chat_toggles & CHAT_RADIO)
	.["chat_pullr"] = !!(chat_toggles & CHAT_PULLR)
	.["chat_bankcard"] = !!(chat_toggles & CHAT_BANKCARD)
	.["chat_ghosthuds"] = !!(chat_toggles & CHAT_GHOSTHUDS)
	.["chat_ping_hint"] = !(chat_toggles & CHAT_NO_PING_HINT)
	var/ooc_profile_access = user?.client?.prefs == src && IS_CKEY_DONATOR_GROUP(user.client.key, DONATOR_GROUP_TIER_1)
	.["ooc_profile_access"] = ooc_profile_access
	if(ooc_profile_access)
		.["ooc_icon"] = ooc_icon
		.["ooc_effect"] = ooc_effect
		var/list/ooc_icon_options = list()
		for(var/icon_id in GLOB.ooc_profile_icons)
			ooc_icon_options += list(list("value" = icon_id, "label" = GLOB.ooc_profile_icons[icon_id]))
		.["ooc_icon_options"] = ooc_icon_options
		var/list/ooc_effect_options = list()
		for(var/effect_id in GLOB.ooc_profile_effects)
			if(!ooc_profile_effect_is_unlocked(user.client, effect_id))
				continue
			ooc_effect_options += list(list("value" = effect_id, "label" = GLOB.ooc_profile_effects[effect_id]))
		.["ooc_effect_options"] = ooc_effect_options
	.["windowflashing"] = windowflashing
	.["adminhelp_windowflash"] = adminhelp_windowflash
	.["windownoise"] = windownoise
	.["examine_headshots"] = examine_headshots
	.["mood_vignette"] = mood_vignette

	// Gameplay toggles
	.["no_antag"] = !!(toggles & NO_ANTAG)
	.["midround_antag"] = !!(toggles & MIDROUND_ANTAG)
	.["deathrattle"] = !(toggles & DISABLE_DEATHRATTLE)
	.["arrivalrattle"] = !(toggles & DISABLE_ARRIVALRATTLE)
	.["intent_style"] = !!(toggles & INTENT_STYLE)
	.["action_buttons_hide"] = action_buttons_hide_on_spawn
	.["autostand"] = autostand
	.["long_strip_menu"] = long_strip_menu
	.["amplify_department_radio"] = amplify_department_radio
	.["alt_click_turf_mode"] = alt_click_turf_mode
	.["right_click_mode"] = right_click_mode()
	.["shift_right_click_mode"] = shift_right_click_mode()
	var/list/menu_style = list()
	for(var/key in GLOB.context_menu_style_choices + CONTEXT_MENU_FREE_OPTIONS)
		menu_style[key] = context_menu_option(key)
	.["context_menu_style"] = menu_style
	.["context_menu_themes"] = GLOB.context_menu_themes
	var/list/menu_presets = list()
	for(var/preset_id in GLOB.context_menu_style_presets)
		var/list/preset = GLOB.context_menu_style_presets[preset_id]
		menu_presets += list(list("id" = preset_id, "name" = preset["name"], "desc" = preset["desc"]))
	.["context_menu_presets"] = menu_presets
	.["context_menu_preset"] = current_context_menu_preset()
	.["shift_invites"] = shift_invites
	.["nearsigh_darkening"] = nearsigh_darkening

	// Gameplay: combat
	.["disable_combat_cursor"] = disable_combat_cursor
	.["disable_combat_mouse_lock"] = disable_combat_mouse_lock
	.["smartlink"] = smartlink

	// Screenshake
	.["screenshake"] = screenshake
	.["damage_screenshake"] = damagescreenshake
	.["recoil_push"] = recoil_screenshake

	// Admin
	.["has_admin"] = !!check_rights_for(user?.client, R_ADMIN)
	if(.["has_admin"])
		.["deadmin"] = deadmin
		.["ticket_nickname"] = ticket_nickname

	// Mentor
	.["has_mentor"] = !!user?.client?.is_mentor()
	if(.["has_mentor"])
		.["dementor_on_login"] = !!(mentor_toggles & DEMENTOR_ON_LOGIN)
		.["dementor_on_deadmin"] = !!(deadmin & DEADMIN_AUTODMENTOR)

	. += build_antag_preferences_data(user)
	.["antag_objective_style"] = antag_objective_style
	.["antag_objective_styles"] = antag_objective_style_options()

	// Content toggles
	.["verb_consent"] = !!(toggles & VERB_CONSENT)
	.["ranged_verb_pref"] = !!(toggles & RANGED_VERBS_CONSENT)
	.["lewd_verb_sounds"] = !!(toggles & LEWD_VERB_SOUNDS)
	.["arousable"] = arousable
	.["sexknotting"] = sexknotting
	.["genital_examine"] = !!(cit_toggles & GENITAL_EXAMINE)
	.["vore_examine"] = !!(cit_toggles & VORE_EXAMINE)
	.["medihound_sleeper"] = !!(cit_toggles & MEDIHOUND_SLEEPER)
	.["eating_noises"] = !!(cit_toggles & EATING_NOISES)
	.["digestion_noises"] = !!(cit_toggles & DIGESTION_NOISES)
	.["trash_forcefeed"] = !!(cit_toggles & TRASH_FORCEFEED)
	.["forced_fem"] = !!(cit_toggles & FORCED_FEM)
	.["forced_masc"] = !!(cit_toggles & FORCED_MASC)
	.["hypno"] = !!(cit_toggles & HYPNO)
	.["bimbofication"] = !!(cit_toggles & BIMBOFICATION)
	.["breast_enlargement"] = !!(cit_toggles & BREAST_ENLARGEMENT)
	.["penis_enlargement"] = !!(cit_toggles & PENIS_ENLARGEMENT)
	.["butt_enlargement"] = !!(cit_toggles & BUTT_ENLARGEMENT)
	.["belly_inflation"] = !!(cit_toggles & BELLY_INFLATION)
	.["never_hypno"] = !(cit_toggles & NEVER_HYPNO)
	.["no_aphro"] = !(cit_toggles & NO_APHRO)
	.["no_ass_slap"] = !(cit_toggles & NO_ASS_SLAP)
	.["no_auto_wag"] = !(cit_toggles & NO_AUTO_WAG)
	.["chastity_pref"] = !!(cit_toggles & CHASTITY)
	.["stimulation_pref"] = !!(cit_toggles & STIMULATION)
	.["edging_pref"] = !!(cit_toggles & EDGING)
	.["cum_onto_pref"] = !!(cit_toggles & CUM_ONTO)
	.["sex_jitter"] = !!(cit_toggles & SEX_JITTER)
	.["no_disco_dance"] = !(cit_toggles & NO_DISCO_DANCE)
	.["gfluid_blacklist"] = gfluid_blacklist
	.["member_public"] = !!(toggles & MEMBER_PUBLIC)

	// Old settings restoration
	.["outline_color"] = outline_color
	.["screentip_color"] = screentip_color
	.["max_chat_length"] = max_chat_length
	.["view_pixelshift"] = view_pixelshift
	.["lighting_blur"] = lighting_blur
	.["visibility_fade"] = visibility_fade
	.["visibility_transition"] = visibility_transition
	.["multiz_performance"] = multiz_performance
	.["lighting_brightness"] = lighting_brightness
	.["lighting_lamp_brightness"] = lighting_lamp_brightness
	.["lighting_bloom_intensity"] = lighting_bloom_intensity
	.["lighting_quality"] = lighting_quality
	.["hud_toggle_color"] = hud_toggle_color
	.["tgui_input_mode"] = tgui_input_mode
	.["tgui_input_verbs"] = tgui_input_verbs
	.["UI_style"] = UI_style
	.["auto_capitalize_enabled"] = auto_capitalize_enabled
	.["preferred_chaos_level"] = preferred_chaos_level
	.["ghost_form"] = ghost_form
	.["ghost_orbit"] = ghost_orbit
	.["ghost_accs"] = ghost_accs
	.["ghost_others"] = ghost_others
	.["ooccolor"] = ooccolor
	.["aooccolor"] = aooccolor
	.["custom_colors"] = custom_colors

	// Keybindings
	var/list/kb_list = list()
	var/list/user_binds = list()
	var/list/user_modless_binds = list()
	for (var/key in key_bindings)
		for(var/kb_name in key_bindings[key])
			user_binds[kb_name] += list(key)
	for (var/key in modless_key_bindings)
		user_modless_binds[modless_key_bindings[key]] = key

	for (var/name in GLOB.keybindings_by_name)
		var/datum/keybinding/kb = GLOB.keybindings_by_name[name]
		var/independent_key = user_modless_binds[kb.name] || null
		var/list/keys = user_binds[kb.name] || list()
		var/list/default_keys = list()
		var/list/dk = hotkeys ? kb.hotkey_keys : kb.classic_keys
		if(LAZYLEN(dk))
			default_keys = dk.Copy()
		kb_list += list(list(
			"name" = kb.name,
			"full_name" = kb.full_name,
			"description" = kb.description,
			"category" = kb.category,
			"keys" = keys,
			"independent_key" = independent_key,
			"default_keys" = default_keys,
			"can_independent" = !kb.special && !kb.clientside,
		))
	.["keybindings"] = kb_list

	if(kb_capture_kb_name)
		var/datum/keybinding/capture_kb = GLOB.keybindings_by_name[kb_capture_kb_name]
		.["kb_capture"] = list(
			"keybinding" = kb_capture_kb_name,
			"old_key" = kb_capture_old_key,
			"independent" = kb_capture_independent,
			"full_name" = capture_kb?.full_name || kb_capture_kb_name,
			"description" = capture_kb?.description,
			"special" = capture_kb?.special || capture_kb?.clientside,
		)
	else
		.["kb_capture"] = null

/datum/preferences/ui_act(action, params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return

	var/mob/user = usr
	if(!user?.client)
		return

	switch(action)
		// Sound toggles
		if("toggle_sound")
			var/flag = params["flag"]
			// Имя переменной, которую тронула ветка: в savefile уходит только этот ключ. Ветки на
			// переменных, отличных от toggles, переставляют имя сами.
			var/dirty_var = "toggles"
			switch(flag)
				if("sound_lobby")
					toggles ^= SOUND_LOBBY
					if(toggles & SOUND_LOBBY)
						if(isnewplayer(user))
							user.client.playtitlemusic()
					else
						user.stop_sound_channel(CHANNEL_LOBBYMUSIC)
				if("sound_actions_button")
					sound_toggles ^= SOUND_BUTTONS
					dirty_var = "sound_toggles"
				if("sound_midi")
					toggles ^= SOUND_MIDI
					if(!(toggles & SOUND_MIDI))
						user.stop_sound_channel(CHANNEL_ADMIN)
						user.client?.tgui_panel?.stop_music()
				if("sound_instruments")
					toggles ^= SOUND_INSTRUMENTS
				if("sound_jukeboxes")
					toggles ^= SOUND_JUKEBOXES
				if("sound_personal_jukeboxes")
					toggles ^= SOUND_PERSONAL_JUKEBOXES
				if("sound_ambience")
					toggles ^= SOUND_AMBIENCE
					if(!(toggles & SOUND_AMBIENCE))
						SSambience.remove_ambience_client(user.client)
						user.client?.stop_ambience_channels()
				if("sound_ship_ambience")
					toggles ^= SOUND_SHIP_AMBIENCE
					if(!(toggles & SOUND_SHIP_AMBIENCE))
						user.stop_sound_channel(CHANNEL_BUZZ)
						user.client.ambience_playing = 0
				if("sound_announcements")
					toggles ^= SOUND_ANNOUNCEMENTS
				if("sound_bark")
					toggles ^= SOUND_BARK
				if("sound_tts")
					sound_toggles ^= SOUND_TTS
					dirty_var = "sound_toggles"
				if("sound_emote")
					toggles ^= SOUND_EMOTE
				if("sound_prayers")
					toggles ^= SOUND_PRAYERS
				if("sound_adminhelp")
					toggles ^= SOUND_ADMINHELP
				if("sound_mentorhelp")
					mentor_toggles ^= SOUND_MENTORHELP
					dirty_var = "mentor_toggles"
				if("sound_fax")
					toggles ^= SOUND_FAX
				if("sound_reverb")
					sound_reverb = !sound_reverb
					dirty_var = "sound_reverb"
			save_pref_var(dirty_var)
			tgui_or_html_refresh(user)
			return TRUE

		// Sound volumes
		if("set_volume")
			var/flag = params["flag"]
			var/value = clamp(text2num(params["value"]), 0, 100)
			if(copytext(flag, 1, 14) == "sound_volume_" && (flag in vars))
				vars[flag] = value
				// Проверка выше гарантирует, что flag - переменная громкости; в savefile тот же ключ.
				save_pref_var(flag)
				if(flag in list("sound_volume_master", "sound_volume_ambience", "sound_volume_ship_ambience"))
					user.client?.refresh_ambience_volume()
			tgui_or_html_refresh(user)
			return TRUE

		// Graphics toggles
		if("toggle_gfx")
			var/flag = params["flag"]
			var/dirty_var
			switch(flag)
				if("blink_display")
					blink_display = !blink_display
					dirty_var = "blink_display"
					if(ishuman(user))
						var/mob/living/carbon/human/human = user
						var/obj/item/organ/eyes/eyes = human.getorganslot(ORGAN_SLOT_EYES)
						if(eyes)
							if(blink_display)
								eyes.ensure_blinking(human)
							else
								eyes.stop_blinking()
				if("ambient_occlusion")
					ambientocclusion = !ambientocclusion
					dirty_var = "ambientocclusion"
					if(user?.hud_used)
						var/datum/hud/H = user.hud_used
						H.refresh_plane_backdrops(user, list(GAME_PLANE, ABOVE_WALL_PLANE, WALL_PLANE, FLOOR_PLANE, LIGHTING_PLANE, CHAT_PLANE))
				if("ash_storm_particles")
					ash_storm_particles = !ash_storm_particles
					dirty_var = "ash_storm_particles"
					// Вид пересобирается сразу: настройка меняет только частицы, урон бури остаётся.
					for(var/datum/weather/ash_storm/storm in SSweather.processing)
						storm.update_particle_viewer(user.client)
				if("multiz_parallax")
					multiz_parallax = !multiz_parallax
					rebuild_multiz_planes(user)
				if("widescreen")
					widescreenpref = !widescreenpref
					dirty_var = "widescreenpref"
					user.client?.view_size.setDefault(getScreenSize(widescreenpref))
				if("fullscreen")
					fullscreen = !fullscreen
					dirty_var = "fullscreen"
					user.client?.ToggleFullscreen()
				if("fit_viewport")
					auto_fit_viewport = !auto_fit_viewport
					dirty_var = "auto_fit_viewport"
					user.client?.fit_viewport()
				if("outline_enabled")
					outline_enabled = !outline_enabled
					dirty_var = "outline_enabled"
				if("screentip_pref")
					screentip_pref = (screentip_pref == SCREENTIP_PREFERENCE_ENABLED) ? SCREENTIP_PREFERENCE_DISABLED : SCREENTIP_PREFERENCE_ENABLED
					dirty_var = "screentip_pref"
				if("screentip_images")
					screentip_images = !screentip_images
					dirty_var = "screentip_images"
				if("tgui_fancy")
					tgui_fancy = !tgui_fancy
					dirty_var = "tgui_fancy"
				if("tgui_lock")
					tgui_lock = !tgui_lock
					dirty_var = "tgui_lock"
				if("chat_on_map")
					chat_on_map = !chat_on_map
					dirty_var = "chat_on_map"
				if("chat_on_map_looc")
					chat_on_map_looc = !chat_on_map_looc
					dirty_var = "chat_on_map_looc"
				if("see_chat_non_mob")
					see_chat_non_mob = !see_chat_non_mob
					dirty_var = "see_chat_non_mob"
				if("see_chat_emotes")
					see_chat_emotes = !see_chat_emotes
					dirty_var = "see_chat_emotes"
				if("runechat_speech_fx")
					runechat_speech_fx = !runechat_speech_fx
					dirty_var = "runechat_speech_fx"
				if("runechat_show_whisper")
					runechat_show_whisper = !runechat_show_whisper
					dirty_var = "runechat_show_whisper"
				if("runechat_show_self")
					runechat_show_self = !runechat_show_self
					dirty_var = "runechat_show_self"
				if("runechat_show_icons")
					runechat_show_icons = !runechat_show_icons
					dirty_var = "runechat_show_icons"
				if("hud_button_flashes")
					hud_toggle_flash = !hud_toggle_flash
					dirty_var = "hud_toggle_flash"
				if("mood_vignette")
					mood_vignette = !mood_vignette
					dirty_var = "mood_vignette"
				if("view_pixelshift")
					view_pixelshift = !view_pixelshift
					dirty_var = "view_pixelshift"
			save_pref_var(dirty_var)
			tgui_or_html_refresh(user)

		if("set_parallax")
			parallax = clamp(text2num(params["value"]), PARALLAX_DISABLE, PARALLAX_INSANE)
			parent?.parallax_holder?.Reset()
			save_pref_var("parallax")

		if("set_clientfps")
			clientfps = sanitize_clientfps(text2num(params["value"]))
			// Сохранение настройки само по себе не меняет частоту активного клиента.
			user.client.fps = clientfps
			save_pref_var("clientfps")

		if("set_runechat_anim")
			runechat_anim = sanitize_integer(text2num(params["value"]), RUNECHAT_ANIM_NONE, RUNECHAT_ANIM_LAST, initial(runechat_anim))
			save_pref_var("runechat_anim")

		if("runechat_preview")
			show_runechat_preview(user)

		if("set_runechat_val")
			var/value = text2num(params["value"])
			var/dirty_var
			switch(params["flag"])
				if("runechat_lifespan_percent")
					runechat_lifespan_percent = value
					dirty_var = "runechat_lifespan_percent"
				if("runechat_text_size")
					runechat_text_size = value
					dirty_var = "runechat_text_size"
				if("runechat_font")
					runechat_font = value
					dirty_var = "runechat_font"
				if("runechat_backdrop")
					runechat_backdrop = value
					dirty_var = "runechat_backdrop"
				if("runechat_outline")
					runechat_outline = value
					dirty_var = "runechat_outline"
				if("runechat_outline_color")
					runechat_outline_color = value
					dirty_var = "runechat_outline_color"
				if("runechat_opacity")
					runechat_opacity = value
					dirty_var = "runechat_opacity"
				if("runechat_color_mode")
					runechat_color_mode = value
					dirty_var = "runechat_color_mode"
				if("runechat_width")
					runechat_width = value
					dirty_var = "runechat_width"
				if("runechat_exit")
					runechat_exit = value
					dirty_var = "runechat_exit"
				if("runechat_stack_limit")
					runechat_stack_limit = value
					dirty_var = "runechat_stack_limit"
			if(dirty_var)
				sanitize_runechat_prefs()
				save_pref_var(dirty_var)

		if("set_runechat_color")
			runechat_custom_color = sanitize_hexcolor(params["value"], 6, TRUE, runechat_custom_color)
			save_pref_var("runechat_custom_color")

		// Chat toggles
		if("toggle_chat")
			var/flag = params["flag"]
			// dirty_key нужен там, где имя ключа в savefile разошлось с именем переменной.
			var/dirty_var = "chat_toggles"
			var/dirty_key
			switch(flag)
				if("chat_ooc")
					chat_toggles ^= CHAT_OOC
				if("chat_looc")
					chat_toggles ^= CHAT_LOOC
				if("chat_ghostears")
					chat_toggles ^= CHAT_GHOSTEARS
				if("chat_ghostsight")
					chat_toggles ^= CHAT_GHOSTSIGHT
				if("chat_ghostwhisper")
					chat_toggles ^= CHAT_GHOSTWHISPER
				if("chat_ghostpda")
					chat_toggles ^= CHAT_GHOSTPDA
				if("chat_ghostradio")
					chat_toggles ^= CHAT_GHOSTRADIO
				if("chat_dead")
					chat_toggles ^= CHAT_DEAD
				if("chat_prayer")
					chat_toggles ^= CHAT_PRAYER
				if("chat_radio")
					chat_toggles ^= CHAT_RADIO
				if("chat_pullr")
					chat_toggles ^= CHAT_PULLR
				if("chat_bankcard")
					chat_toggles ^= CHAT_BANKCARD
				if("chat_ghosthuds")
					chat_toggles ^= CHAT_GHOSTHUDS
					var/mob/dead/observer/ghost = parent?.mob
					if(istype(ghost))
						ghost.sync_data_huds()
				if("chat_ping_hint")
					chat_toggles ^= CHAT_NO_PING_HINT
				if("windowflashing")
					windowflashing = !windowflashing
					dirty_var = "windowflashing"
					// Единственный ключ префов, чьё имя разошлось с именем переменной.
					dirty_key = "windowflash"
				if("windownoise")
					windownoise = !windownoise
					dirty_var = "windownoise"
				if("examine_headshots")
					examine_headshots = !examine_headshots
					dirty_var = "examine_headshots"
				if("auto_capitalize_enabled")
					auto_capitalize_enabled = !auto_capitalize_enabled
					dirty_var = "auto_capitalize_enabled"
			save_pref_var(dirty_var, dirty_key)
			return TRUE

		// Gameplay toggles
		if("toggle_gameplay")
			var/flag = params["flag"]
			var/dirty_var
			switch(flag)
				if("no_antag")
					set_antag_roles_enabled(!!(toggles & NO_ANTAG))
					dirty_var = "toggles"
				if("midround_antag")
					toggles ^= MIDROUND_ANTAG
					dirty_var = "toggles"
				if("deathrattle")
					toggles ^= DISABLE_DEATHRATTLE
					dirty_var = "toggles"
				if("arrivalrattle")
					toggles ^= DISABLE_ARRIVALRATTLE
					dirty_var = "toggles"
				if("intent_style")
					toggles ^= INTENT_STYLE
					dirty_var = "toggles"
				if("action_buttons_hide")
					action_buttons_hide_on_spawn = !action_buttons_hide_on_spawn
					dirty_var = "action_buttons_hide_on_spawn"
				if("autostand")
					autostand = !autostand
					dirty_var = "autostand"
				if("long_strip_menu")
					long_strip_menu = !long_strip_menu
					dirty_var = "long_strip_menu"
				if("amplify_department_radio")
					amplify_department_radio = !amplify_department_radio
					dirty_var = "amplify_department_radio"
				if("nearsigh_darkening")
					nearsigh_darkening = !nearsigh_darkening
					dirty_var = "nearsigh_darkening"
					if(isliving(user))
						var/mob/living/L = user
						L.update_nearsighted_effect()
				if("shift_invites")
					shift_invites = !shift_invites
					dirty_var = "shift_invites"
				if("disable_combat_cursor")
					disable_combat_cursor = !disable_combat_cursor
					dirty_var = "disable_combat_cursor"
				if("disable_combat_mouse_lock")
					disable_combat_mouse_lock = !disable_combat_mouse_lock
					dirty_var = "disable_combat_mouse_lock"
				if("smartlink") //BLUEMOON ADD
					smartlink = !smartlink
					dirty_var = "smartlink"
					if(isliving(user))
						user.refresh_ammo_hud()
			save_pref_var(dirty_var)
			return TRUE

		if("set_alt_click_turf_mode")
			var/mode = params["value"]
			if(!isnum(mode) || !(mode in list(ALT_CLICK_TURF_ALWAYS, ALT_CLICK_TURF_ONLY, ALT_CLICK_TURF_NEVER)) || mode == alt_click_turf_mode)
				return
			alt_click_turf_mode = mode
			save_pref_var("alt_click_turf_mode")
			return TRUE

		if("set_antags", "set_antag_priority", "retry_antag_bans")
			return handle_antag_preferences_action(user, action, params)

		if("set_antag_objective_style")
			var/style = params["value"]
			if(!(style in GLOB.antag_objective_styles) || style == antag_objective_style)
				return
			antag_objective_style = style
			save_pref_var("antag_objective_style")
			return TRUE

		if("ticket_nickname")
			var/nickname = params["nickname"]
			if(istext(nickname))
				ticket_nickname = copytext_char(nickname, 1, 32)
			save_pref_var("ticket_nickname")
			return TRUE

		if("toggle_admin")
			var/flag = params["flag"]
			var/dirty_var = "deadmin"
			switch(flag)
				if("sound_adminhelp")
					toggles ^= SOUND_ADMINHELP
					dirty_var = "toggles"
				if("adminhelp_windowflash")
					adminhelp_windowflash = !adminhelp_windowflash
					dirty_var = "adminhelp_windowflash"
				if("deadmin_play_login")
					deadmin ^= DEADMIN_ONLOGIN
				if("deadmin_play_spawn")
					deadmin ^= DEADMIN_ONSPAWN
				if("deadmin_antagonist")
					deadmin ^= DEADMIN_ANTAGONIST
				if("deadmin_head")
					deadmin ^= DEADMIN_POSITION_HEAD
				if("deadmin_security")
					deadmin ^= DEADMIN_POSITION_SECURITY
				if("deadmin_silicon")
					deadmin ^= DEADMIN_POSITION_SILICON
				if("deadmin_autodementor")
					deadmin ^= DEADMIN_AUTODMENTOR
			save_pref_var(dirty_var)
			return TRUE

		if("toggle_mentor")
			if(!usr.client?.is_mentor())
				return TRUE
			var/flag = params["flag"]
			switch(flag)
				if("dementor_on_login")
					mentor_toggles ^= DEMENTOR_ON_LOGIN
			save_pref_var("mentor_toggles")
			return TRUE

		if("set_right_click_mode")
			parent?.set_right_click_mode(text2num(params["value"]))

		if("set_shift_right_click_mode")
			parent?.set_shift_right_click_mode(text2num(params["value"]))

		if("set_context_menu_style")
			set_context_menu_style(params["key"], params["value"])

		if("reset_context_menu_style")
			reset_context_menu_style()

		if("apply_context_menu_preset")
			apply_context_menu_preset(params["preset"])

		if("set_screenshake")
			var/flag = params["flag"]
			var/value = text2num(params["value"])
			var/dirty_var
			switch(flag)
				if("screenshake")
					screenshake = clamp(value, 0, 100)
					dirty_var = "screenshake"
				if("damage_screenshake")
					damagescreenshake = clamp(value, 0, 2)
					dirty_var = "damagescreenshake"
				if("recoil_push")
					recoil_screenshake = clamp(value, 0, 100)
					dirty_var = "recoil_screenshake"
			save_pref_var(dirty_var)

	// Graphics value setter
		if("set_gfx_val")
			var/flag = params["flag"]
			var/value = params["value"]
			var/dirty_var
			switch(flag)
				if("outline_color")
					outline_color = value
					dirty_var = "outline_color"
				if("screentip_color")
					screentip_color = value
					dirty_var = "screentip_color"
				if("hud_toggle_color")
					hud_toggle_color = value
					dirty_var = "hud_toggle_color"
				if("max_chat_length")
					max_chat_length = clamp(text2num(value), 0, 512)
					dirty_var = "max_chat_length"
				if("lighting_blur")
					lighting_blur = clamp(text2num(value), LIGHTING_BLUR_MIN, LIGHTING_BLUR_MAX)
					dirty_var = "lighting_blur"
					if(user?.hud_used)
						var/datum/hud/H = user.hud_used
						H.refresh_plane_backdrops(user, list(LIGHTING_PLANE, GAME_PLANE, ABOVE_WALL_PLANE, WALL_PLANE, FLOOR_PLANE, EMISSIVE_PLANE, LIGHTING_LAMPS_PLANE, FLOOR_LIGHTING_LAMPS_PLANE, LIGHTING_LAMPS_SELFGLOW, FLOOR_LIGHTING_LAMPS_SELFGLOW, LIGHTING_LAMPS_GLARE, FLOOR_LIGHTING_LAMPS_GLARE, LIGHTING_EXPOSURE_PLANE, O_LIGHTING_VISUAL_PLANE))
				if("visibility_fade")
					if(user.client.prefs != src || !isnum(value) || value != sanitize_integer(value, 0, VISIBILITY_FADE_MAX, null))
						return FALSE
					if(visibility_fade == value)
						return TRUE
					visibility_fade = value
					dirty_var = "visibility_fade"
					user.hud_used?.refresh_plane_backdrops(user, list(BLACKNESS_PLANE))
				if("visibility_transition")
					if(user.client.prefs != src || !isnum(value) || value != sanitize_integer(value, 0, VISIBILITY_TRANSITION_MAX, null))
						return FALSE
					if(visibility_transition == value)
						return TRUE
					visibility_transition = value
					dirty_var = "visibility_transition"
					user.hud_used?.refresh_plane_backdrops(user, list(BLACKNESS_PLANE))
				if("lighting_brightness")
					lighting_brightness = clamp(text2num(value), LIGHTING_BRIGHTNESS_MIN, LIGHTING_BRIGHTNESS_MAX)
					if(user?.hud_used)
						var/datum/hud/H = user.hud_used
						H.refresh_plane_backdrops(user, list(LIGHTING_PLANE, O_LIGHTING_VISUAL_PLANE, EMISSIVE_PLANE))
				if("lighting_lamp_brightness")
					lighting_lamp_brightness = clamp(text2num(value), LIGHTING_LAMP_BRIGHTNESS_MIN, LIGHTING_LAMP_BRIGHTNESS_MAX)
					if(user?.hud_used)
						var/datum/hud/H = user.hud_used
						H.refresh_plane_backdrops(user, list(LIGHTING_LAMPS_PLANE, FLOOR_LIGHTING_LAMPS_PLANE, LIGHTING_LAMPS_SELFGLOW, FLOOR_LIGHTING_LAMPS_SELFGLOW, LIGHTING_LAMPS_GLARE, FLOOR_LIGHTING_LAMPS_GLARE, LIGHTING_EXPOSURE_PLANE))
				if("lighting_bloom_intensity")
					lighting_bloom_intensity = clamp(text2num(value), LIGHTING_BLOOM_INTENSITY_MIN, LIGHTING_BLOOM_INTENSITY_MAX)
					if(user?.hud_used)
						var/datum/hud/H = user.hud_used
						H.refresh_plane_backdrops(user, list(LIGHTING_LAMPS_SELFGLOW, FLOOR_LIGHTING_LAMPS_SELFGLOW, EMISSIVE_PLANE))
				if("lighting_quality")
					lighting_quality = clamp(text2num(value), LIGHTING_QUALITY_FAST, LIGHTING_QUALITY_HIGH)
					if(lighting_quality == LIGHTING_QUALITY_FAST)
						// Откат к стандарту до LightUp: сброс всех параметров освещения
						lighting_blur = 0
						lighting_brightness = LIGHTING_BRIGHTNESS_DEFAULT
						lighting_lamp_brightness = LIGHTING_LAMP_BRIGHTNESS_DEFAULT
						lighting_bloom_intensity = 0
					if(user?.hud_used)
						var/datum/hud/H = user.hud_used
						H.refresh_plane_backdrops(user, list(LIGHTING_PLANE, GAME_PLANE, ABOVE_WALL_PLANE, WALL_PLANE, FLOOR_PLANE, EMISSIVE_PLANE, LIGHTING_LAMPS_PLANE, FLOOR_LIGHTING_LAMPS_PLANE, LIGHTING_LAMPS_SELFGLOW, FLOOR_LIGHTING_LAMPS_SELFGLOW, LIGHTING_LAMPS_GLARE, FLOOR_LIGHTING_LAMPS_GLARE, LIGHTING_EXPOSURE_PLANE, O_LIGHTING_VISUAL_PLANE))
				if("multiz_performance")
					multiz_performance = clamp(text2num(value), MULTIZ_PERFORMANCE_DISABLE, MAX_EXPECTED_Z_DEPTH - 1)
					rebuild_multiz_planes(user)
				if("preferred_chaos_level")
					preferred_chaos_level = clamp(text2num(value), 0, 3)
					dirty_var = "preferred_chaos_level"
			save_pref_var(dirty_var)

		if("toggle_gfx_val")
			var/flag = params["flag"]
			switch(flag)
				if("auto_capitalize_enabled")
					auto_capitalize_enabled = !auto_capitalize_enabled
			save_pref_var("auto_capitalize_enabled")

		if("set_ui_pref")
			var/flag = params["flag"]
			var/value = params["value"]
			var/dirty_var
			switch(flag)
				if("tgui_input_mode")
					tgui_input_mode = (value == "TGUI" ? TRUE : FALSE)
					dirty_var = "tgui_input_mode"
					user.client.ensure_keys_set(src)
				if("tgui_input_verbs")
					tgui_input_verbs = (value == "TGUI" ? TRUE : FALSE)
					dirty_var = "tgui_input_verbs"
					user.client.ensure_keys_set(src)
				if("UI_style")
					UI_style = value
					dirty_var = "UI_style"
					if(user?.hud_used)
						QDEL_NULL(user.hud_used)
						user.create_mob_hud()
						if(user.hud_used)
							user.hud_used.show_hud(1, user)
				if("ghost_form")
					ghost_form = value
					dirty_var = "ghost_form"
				if("ghost_orbit")
					ghost_orbit = value
					dirty_var = "ghost_orbit"
				if("ghost_accs")
					ghost_accs = value
					dirty_var = "ghost_accs"
				if("ghost_others")
					ghost_others = value
					dirty_var = "ghost_others"
			save_pref_var(dirty_var)
			if(dirty_var == "ghost_others" && isobserver(parent?.mob))
				var/mob/dead/observer/ghost = parent.mob
				ghost.update_sight()

		if("set_ooc_pref")
			var/flag = params["flag"]
			var/value = params["value"]
			var/dirty_var
			switch(flag)
				if("ooccolor")
					ooccolor = value
					dirty_var = "ooccolor"
				if("aooccolor")
					aooccolor = value
					dirty_var = "aooccolor"
				if("custom_colors")
					if(value)
						custom_colors |= CUSTOM_OOC
					else
						custom_colors &= ~CUSTOM_OOC
					dirty_var = "custom_colors"
				if("custom_aooc")
					if(value)
						custom_colors |= CUSTOM_AOOC
					else
						custom_colors &= ~CUSTOM_AOOC
					dirty_var = "custom_colors"
			save_pref_var(dirty_var)

		if("set_ooc_profile")
			if(user.client.prefs != src || !IS_CKEY_DONATOR_GROUP(user.client.key, DONATOR_GROUP_TIER_1))
				return TRUE
			var/flag = params["flag"]
			var/value = params["value"]
			var/dirty_var
			switch(flag)
				if("icon")
					if(!istext(value))
						return TRUE
					ooc_icon = sanitize_inlist(value, GLOB.ooc_profile_icons, OOC_PROFILE_DEFAULT_ICON)
					dirty_var = "ooc_icon"
				if("effect")
					if(!istext(value) || !(value in GLOB.ooc_profile_effects) || !ooc_profile_effect_is_unlocked(user.client, value))
						return TRUE
					ooc_effect = value
					dirty_var = "ooc_effect"
			if(dirty_var)
				save_pref_var(dirty_var)
			return TRUE

	// Content toggles
		if("pref")
			var/pref = params["pref"]
			var/dirty_var = "cit_toggles"
			switch(pref)
				if("verb_consent")
					toggles ^= VERB_CONSENT
					dirty_var = "toggles"
				if("ranged_verb_pref")
					toggles ^= RANGED_VERBS_CONSENT
					dirty_var = "toggles"
				if("lewd_verb_sounds")
					toggles ^= LEWD_VERB_SOUNDS
					dirty_var = "toggles"
				if("arousable")
					arousable = !arousable
					dirty_var = "arousable"
				if("sexknotting")
					sexknotting = !sexknotting
					dirty_var = "sexknotting"
				if("genital_examine")
					cit_toggles ^= GENITAL_EXAMINE
				if("vore_examine")
					cit_toggles ^= VORE_EXAMINE
				if("medihound_sleeper")
					cit_toggles ^= MEDIHOUND_SLEEPER
				if("eating_noises")
					cit_toggles ^= EATING_NOISES
				if("digestion_noises")
					cit_toggles ^= DIGESTION_NOISES
				if("trash_forcefeed")
					cit_toggles ^= TRASH_FORCEFEED
				if("forced_fem")
					cit_toggles ^= FORCED_FEM
				if("forced_masc")
					cit_toggles ^= FORCED_MASC
				if("hypno")
					cit_toggles ^= HYPNO
				if("bimbofication")
					cit_toggles ^= BIMBOFICATION
				if("breast_enlargement")
					cit_toggles ^= BREAST_ENLARGEMENT
				if("penis_enlargement")
					cit_toggles ^= PENIS_ENLARGEMENT
				if("butt_enlargement")
					cit_toggles ^= BUTT_ENLARGEMENT
				if("belly_inflation")
					cit_toggles ^= BELLY_INFLATION
				if("never_hypno")
					cit_toggles ^= NEVER_HYPNO
				if("no_aphro")
					cit_toggles ^= NO_APHRO
				if("no_ass_slap")
					cit_toggles ^= NO_ASS_SLAP
				if("no_auto_wag")
					cit_toggles ^= NO_AUTO_WAG
				if("chastity_pref")
					cit_toggles ^= CHASTITY
				if("stimulation_pref")
					cit_toggles ^= STIMULATION
				if("edging_pref")
					cit_toggles ^= EDGING
				if("cum_onto_pref")
					cit_toggles ^= CUM_ONTO
				if("sex_jitter")
					cit_toggles ^= SEX_JITTER
				if("no_disco_dance")
					cit_toggles ^= NO_DISCO_DANCE
				if("member_public")
					toggles ^= MEMBER_PUBLIC
					dirty_var = "toggles"
			save_pref_var(dirty_var)

		// Keybinding actions
		if("toggle_hotkeys")
			hotkeys = !hotkeys
			// ensure_keys_set перестраивает макросы клиента и key_bindings не трогает.
			user.client.ensure_keys_set(src)
			save_pref_var("hotkeys")

		if("keybinding_capture")
			var/datum/keybinding/kb = GLOB.keybindings_by_name[params["keybinding"]]
			if(!kb)
				return
			kb_capture_kb_name = kb.name
			kb_capture_old_key = params["old_key"] || "Unbound"
			kb_capture_independent = text2num(params["independent"])
			return

		if("keybinding_cancel")
			ClearKeybindingCapture()
			return

		if("keybindings_set")
			var/datum/keybinding/kb = GLOB.keybindings_by_name[params["keybinding"]]
			if(!kb)
				ClearKeybindingCapture()
				return
			params["special"] = kb.special || kb.clientside
			if(ApplyKeybindingSet(user, params))
				user.client.ensure_keys_set(src)
				save_preferences()
			ClearKeybindingCapture()
			return

		if("keybinding_reset")
			var/choice = tgui_alert(user, "Выберите стиль раскладки:", "Сброс клавиш", list("Горячие клавиши", "Классика", "Отмена"))
			if(choice == "Отмена")
				return
			hotkeys = (choice == "Горячие клавиши")
			key_bindings = hotkeys ? deepCopyList(GLOB.hotkey_keybinding_list_by_key) : deepCopyList(GLOB.classic_keybinding_list_by_key)
			modless_key_bindings = list()
			user.client.ensure_keys_set(src)
			save_preferences()

	. = TRUE

/datum/preferences/proc/tgui_or_html_refresh(mob/user)
	if(!user?.client)
		return
	var/datum/tgui/ui = SStgui.get_open_ui(user, src, "GamePreferences")
	if(ui)
		ui.send_update()
	else
		ShowChoices(user)

/// Перестраивает масштабы и видимость этажей во всех стопках plane master'ов.
/datum/preferences/proc/rebuild_multiz_planes(mob/user)
	var/datum/hud/our_hud = user?.hud_used
	if(!our_hud)
		return
	for(var/group_key in our_hud.master_groups)
		var/datum/plane_master_group/group = our_hud.master_groups[group_key]
		group.build_planes_offset(our_hud.current_plane_offset)
