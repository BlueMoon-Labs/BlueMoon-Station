GLOBAL_LIST_EMPTY(preferences_datums)

/datum/preferences
	var/client/parent
	var/path
	var/vr_path
	var/default_slot = 1				//Holder so it doesn't default to slot 1, rather the last one used
	var/max_save_slots = 40
	var/character_slot_name = ""
	var/syndimatic_character_id
	var/last_ip
	/// Last CID the person was seen on
	var/last_id
	/// Do we log their clicks to disk?
	var/log_clicks = FALSE
	/// Characters they have joined the round under - Lazylist of names
	var/list/characters_joined_as
	// Слоты, которыми игрок вошёл в смену. Ключ — номер слота строкой, значение — данные для сохранения в конце смены.
	var/list/slots_joined_as
	/// Are we currently subject to respawn restrictions? Usually set by us using the "respawn" verb, but can be lifted by admins.
	var/respawn_restrictions_active = FALSE
	/// time of death we consider for respawns
	var/respawn_time_of_death = -INFINITY
	/// did they DNR? used to prevent respawns.
	var/dnr_triggered = FALSE
	/// did they cryo on their last ghost?
	var/respawn_did_cryo = FALSE

	// Intra-round persistence end

	var/icon/custom_holoform_icon
	var/list/cached_holoform_icons
	var/last_custom_holoform = 0

	// Character Directory
	var/show_in_directory = 1	//Show in Character Directory
	var/directory_tag = "Unset" //Sorting tag to use in character directory
	var/directory_erptag = "Unset"	//ditto, but for non-vore scenes
	var/directory_gendertag = "Unset"	//Gender tag for character directory
	var/directory_ad = ""		// Char directory ERP tag
	var/directory_noncon = null	// Char directory Non-con tag

	//Cooldowns for saving/loading. These are four are all separate due to loading code calling these one after another
	COOLDOWN_DECLARE(saveprefcooldown)
	COOLDOWN_DECLARE(loadprefcooldown)
	COOLDOWN_DECLARE(savecharcooldown)
	COOLDOWN_DECLARE(loadcharcooldown)

	//game-preferences
	var/lastchangelog = ""				//Saved changlog filesize to detect if there was a change
	var/lastchangelog_date = ""			//Дата самой свежей записи ченджлога, которую игрок уже видел
	var/custom_colors = TOGGLES_DEFAULT_CUSTOM_COLORS
	var/ooccolor = "#c43b23"
	var/aooccolor = "#ce254f"
	var/ooc_nickname = ""
	var/ooc_icon = OOC_PROFILE_DEFAULT_ICON
	var/ooc_effect = "none"
	var/enable_tips = TRUE
	var/tip_delay = 500 //tip delay in milliseconds

	//Отображение человека во вкладке Who
	var/show_in_who = TRUE

	//Antag preferences
	var/list/be_special = list(ROLE_SWARMER = ANTAG_PRIORITY_HIGH, ROLE_GLITCH = ANTAG_PRIORITY_HIGH)
	// Этапы (ANTAG_STAGE_*), на которых роль из be_special выключена отдельно:
	// ключ - роль, значение - список этапов. Пустой список у роли и отсутствие
	// ключа означают одно и то же: роль включена на всех своих этапах.
	var/list/be_special_stage_disabled = list()
	var/tmp/old_be_special = 0			//Bitflag version of be_special, used to update old savefiles and nothing more
										//If it's 0, that's good, if it's anything but 0, the owner of this prefs file's antag choices were,
										//autocorrected this round, not that you'd need to check that.

	var/UI_style = null
	var/outline_enabled = TRUE
	var/outline_color = COLOR_THEME_MIDNIGHT
	var/screentip_pref = SCREENTIP_PREFERENCE_ENABLED
	var/screentip_color = "#ffd391"
	var/screentip_images = TRUE
	var/hotkeys = TRUE

	///Runechat preference. If true, certain messages will be displayed on the map, not ust on the chat area. Boolean.
	var/chat_on_map = TRUE
	///Runechat preference for looc
	var/chat_on_map_looc = TRUE
	///Limit preference on the size of the message. Requires chat_on_map to have effect.
	var/max_chat_length = CHAT_MESSAGE_MAX_LENGTH
	///Whether non-mob messages will be displayed, such as machine vendor announcements. Requires chat_on_map to have effect. Boolean.
	var/see_chat_non_mob = TRUE
	var/runechat_anim = RUNECHAT_ANIM_RISE
	/// Реплика над головой передаёт эффект речи движением и оттенком
	var/runechat_speech_fx = TRUE
	var/runechat_lifespan_percent = 100
	var/runechat_text_size = RUNECHAT_SIZE_NORMAL
	var/runechat_font = RUNECHAT_FONT_DEFAULT
	var/runechat_backdrop = RUNECHAT_BACKDROP_NONE
	var/runechat_outline = 1
	var/runechat_outline_color = RUNECHAT_OUTLINE_BLACK
	var/runechat_opacity = RUNECHAT_OPACITY_MAX
	var/runechat_color_mode = RUNECHAT_COLOR_NAME
	var/runechat_custom_color = "#ffffff"
	var/runechat_width = RUNECHAT_WIDTH_NORMAL
	var/runechat_exit = RUNECHAT_EXIT_FADE
	var/runechat_stack_limit = RUNECHAT_STACK_UNLIMITED
	var/runechat_show_whisper = TRUE
	var/runechat_show_self = TRUE
	/// Значки языка и рации перед репликой
	var/runechat_show_icons = TRUE
	COOLDOWN_DECLARE(runechat_preview_cooldown)
	/// Custom Keybindings
	var/list/key_bindings = list()
	/// List with a key string associated to a list of keybindings. Unlike key_bindings, this one operates on raw key, allowing for binding a key that triggers regardless of if a modifier is depressed as long as the raw key is sent.
	var/list/modless_key_bindings = list()

	var/tgui_fancy = TRUE
	var/tgui_lock = TRUE
	var/tgui_input_mode = TRUE			// All the Input Boxes (Text,Number,List,Alert)
	var/tgui_input_verbs = TRUE 		// Все частоиспользуемые вербы: SAY, ME, OOC и т.д.
	var/tgui_large_buttons = TRUE
	var/tgui_swapped_buttons = FALSE
	var/tgui_panel_theme = "default"
	var/tgui_panel_state = ""
	var/character_setup_theme = "default"
	var/character_setup_single_view = FALSE
	var/character_setup_autosave = FALSE
	var/character_setup_preset_autosave = FALSE
	var/character_slot_name_replace = FALSE
	var/list/ui_zoom_preferences = list()
	var/windowflashing = TRUE
	var/adminhelp_windowflash = TRUE
	var/windownoise = TRUE
	var/examine_headshots = TRUE
	var/syndimatic_notifications = TRUE
	var/mood_vignette = TRUE
	var/toggles = TOGGLES_DEFAULT
	var/sound_toggles = (SOUND_BUTTONS|SOUND_TTS)
	/// A separate variable for deadmin toggles, only deals with those.
	var/deadmin = DEADMIN_AUTODMENTOR
	var/mentor_toggles = SOUND_MENTORHELP
	var/db_flags
	var/chat_toggles = TOGGLES_DEFAULT_CHAT
	/// Bitfield for chat mutes (MUTE_* flags).
	var/muted = NONE
	var/ticket_nickname = ""
	var/ghost_form = "ghost"
	var/ghost_orbit = GHOST_ORBIT_CIRCLE
	var/ghost_accs = GHOST_ACCS_DEFAULT_OPTION
	var/ghost_others = GHOST_OTHERS_DEFAULT_OPTION
	var/inquisitive_ghost = 1
	var/allow_midround_antag = 1
	var/preferred_map = null
	var/disable_combat_cursor = FALSE
	var/disable_combat_mouse_lock = FALSE
	var/smartlink = TRUE //BLUEMOON ADD: показывать боевой HUD (счётчик патронов); выключается квирком "Несовместимость со смартлинком"
	var/tg_playerpanel = "TG"
	var/pda_style = MONO
	var/pda_color = "#808000"
	var/pda_skin = PDA_SKIN_ALT
	var/pda_ringtone = "beep"
	var/pda_theme = PDA_THEME_NTOS
	var/list/alt_titles_preferences = list()

	// Modern UI translations
	var/use_modern_translations = TRUE		// Enable modern translation system for UI elements
	var/modern_ui_language = 0				// 0 = English, 1 = Russian

	var/hardsuit_tail_style = null // Пока не используется. Вскоре нужно будет бахнуть новых спрайтов.
	var/custom_blood_color = FALSE
	var/blood_color = BLOOD_COLOR_UNIVERSAL
	var/blood_type = BLOOD_TYPE_RANDOM

	var/uses_glasses_colour = 0
	var/surgical_disable_radial = FALSE 		// BLUEMOON ADD
	var/chem_dispenser_classic_view = TRUE		// BLUEMOON ADD - classic flat grid vs categorized view
	var/chem_dispenser_use_reagent_color = TRUE	// BLUEMOON ADD - show reagent color vs pH color on buttons
	var/chem_dispenser_show_icons = TRUE		// BLUEMOON ADD - show/hide reagent icons on buttons
	var/chem_dispenser_alphabetical_sort = TRUE	// BLUEMOON ADD - alphabetical vs declaration order in classic view
	var/ie_classic_circuit_ui = FALSE			// BLUEMOON ADD - integrated electronics: HTML browser UI vs TGUI
	var/neural_interface_visibility = TRUE      // BLUEMOON ADD - neural interface visibility flag

	// BLUEMOON ADD START || Colormate presets
	// Листы состоят из ключа, типа предмета и листа с именами престов и настройками цвета
	var/list/color_presets_tint = list() // Пример: list(/obj/item/clothing = list("Стандарт" = "#ffffff"))
	var/list/color_presets_hsv = list() // Пример: list(/obj/item/clothing = list("Стандарт" = list("hue" = 0, "sat" = 1, "val" = 1)))
	var/list/color_presets_matrix = list() // Пример: list(/obj/item/clothing = list("Стандарт" = list(1,0,0,0,1,0,0,0,1,0,0,0)))
	var/tmp/datum/loadout_color_handler/loadout_color_handler
	// BLUEMOON ADD END

	// BLUEMOON ADD START || Phobia selection
	var/phobia_type = null
	// BLUEMOON ADD END

	//character preferences
	var/real_name							//our character's name
	var/nameless = FALSE					//whether or not our character is nameless
	var/be_random_name = FALSE				//whether we'll have a random name every round
	var/be_random_body = FALSE				//whether we'll have a random body every round
	var/gender = MALE						//gender of character (well duh)
	var/age = 30							//age of character
	//Sandstorm CHANGES BEGIN
	var/erppref = "Ask"
	var/nonconpref = "No"
	var/vorepref = "Ask"
	var/mobsexpref = "No" 					//Added by Gardelin0 - Sex(mostly non-con) with hostile mobs(tentacles)
	var/tattoopref = "Ask"					//BLUEMOON ADD - Tattoo consent preference
	var/extremepref = "No" 					//This is for extreme shit, maybe even literal shit, better to keep it on no by default
	var/extremeharm = "No" 					//If "extreme content" is enabled, this option serves as a toggle for the related interactions to cause damage or not
	var/see_chat_emotes = TRUE
	var/view_pixelshift = FALSE
	var/enable_personal_chat_color = FALSE
	var/personal_chat_color = "#ffffff"
	var/lust_tolerance = 100
	var/sexual_potency = 15
	//Sandstorm CHANGES END
	var/underwear = "Nude"				//underwear type
	var/undie_color = "FFFFFF"
	var/undershirt = "Nude"				//undershirt type
	var/shirt_color = "FFFFFF"
	var/socks = "Nude"					//socks type
	var/socks_color = "FFFFFF"
	var/backbag = DBACKPACK				//backpack type
	var/jumpsuit_style = PREF_SUIT		//suit/skirt
	var/hair_style = "Bald"				//Hair type
	var/hair_color = "000000"				//Hair color
	var/facial_hair_style = "Shaved"	//Face hair type
	var/facial_hair_color = "000000"		//Facial hair color
	var/grad_style						//Hair gradient style
	var/grad_color = "FFFFFF"			//Hair gradient color
	var/list/hair_paint
	var/list/facial_hair_paint
	var/skin_tone = "caucasian1"		//Skin color
	var/use_custom_skin_tone = FALSE
	var/left_eye_color = "000000"		//Eye color
	var/right_eye_color = "000000"
	var/eye_type = DEFAULT_EYES_TYPE	//Eye type
	var/split_eye_colors = FALSE
	var/blink_enabled = FALSE		// Whether automatic blinking is enabled
	var/blink_style = BLINK_STYLE_NORMAL	// Blinking animation style
	var/blink_speed = BLINK_SPEED_NORMAL	// Blinking speed as a percentage of the base
	var/eyelid_color = ""			// Eyelid color without "#"; empty means skin color
	var/datum/species/pref_species = new /datum/species/human()	//Mutant race
	var/list/features = list(
"mcolor" = "FFFFFF",
"mcolor2" = "FFFFFF",
"mcolor3" = "FFFFFF",
"tail_lizard" = "Smooth",
"snout" = "Round",
"horns" = "None",
"horns_color" = "85615a",
"ears" = "None",
"wings" = "None",
"wings_color" = "FFF",
"insect_fluff_color" = null,
"insect_markings_color" = null,
"frills" = "None",
"deco_wings" = "None",
"spines" = "None",
"legs" = "Plantigrade",
"insect_wings" = "Plain",
"insect_fluff" = "None",
"insect_markings" = "None",
"arachnid_legs" = "Plain",
"arachnid_spinneret" = "Plain",
"arachnid_mandibles" = "Plain",
"mam_body_markings" = list(),
"allow_emissives" = FALSE,
"emissive_parts" = list(),
"mam_ears" = "None",
"mam_snouts" = "None",
"mam_tail" = "None",
"mam_tail_animated" = "None",
"xenodorsal" = "None",
"xenohead" = "None",
"xenotail" = "Xenomorph Tail",
"taur" = "None",
"hardsuit_with_tail" = FALSE,
"genitals_use_skintone" = FALSE,
"has_cock" = FALSE,
"cock_shape" = DEF_COCK_SHAPE,
"cock_length" = COCK_SIZE_DEF,
"cock_diameter_ratio" = COCK_DIAMETER_RATIO_DEF,
"cock_dynamic_size" = FALSE,
"cock_sprite_size" = COCK_SPRITE_SIZE_AUTO,
"cock_flaccid_sprite_size" = COCK_SPRITE_SIZE_AUTO,
"cock_erect_sprite_size" = COCK_SPRITE_SIZE_AUTO,
"cock_flaccid_length" = COCK_SIZE_DEF,
"cock_flaccid_width" = COCK_SIZE_DEF * COCK_DIAMETER_RATIO_DEF,
"cock_erect_length" = COCK_SIZE_DEF,
"cock_erect_width" = COCK_SIZE_DEF * COCK_DIAMETER_RATIO_DEF,
"cock_color" = "ffffff",
"cock_taur" = FALSE,
"has_balls" = FALSE,
"balls_color" = "ffffff",
"balls_shape" = DEF_BALLS_SHAPE,
"balls_size" = BALLS_SIZE_DEF,
"balls_cum_rate" = CUM_RATE,
"balls_cum_mult" = CUM_RATE_MULT,
"balls_fluid" = /datum/reagent/consumable/semen,
"balls_efficiency" = CUM_EFFICIENCY,
"has_breasts" = FALSE,
"breasts_color" = "ffffff",
"breasts_sprite_variant" = "New",
"breasts_nipples" = FALSE,
"breasts_nipples_color" = "ffffff",
"breasts_size" = BREASTS_SIZE_DEF,
"breasts_shape" = DEF_BREASTS_SHAPE,
"breasts_fluid" = /datum/reagent/consumable/milk,
"breasts_producing" = FALSE,
"has_vag" = FALSE,
"vag_shape" = DEF_VAGINA_SHAPE,
"vag_color" = "ffffff",
"has_womb" = FALSE,
"womb_fluid" = /datum/reagent/consumable/semen/femcum,
"has_butt" = FALSE,
"butt_color" = "ffffff",
"butt_size" = BUTT_SIZE_DEF,
"has_belly" = FALSE,
"has_anus" = FALSE,
"anus_color" = "ffffff",
"anus_shape" = DEF_ANUS_SHAPE,
"belly_color" = "ffffff",
"belly_size" = BELLY_SIZE_DEF,
"balls_visibility"  = GEN_VISIBLE_NO_UNDIES,
"breasts_visibility"= GEN_VISIBLE_NO_UNDIES,
"cock_visibility" = GEN_VISIBLE_NO_UNDIES,
"vag_visibility"   = GEN_VISIBLE_NO_UNDIES,
"butt_visibility" = GEN_VISIBLE_NO_UNDIES,
"belly_visibility" = GEN_VISIBLE_NO_UNDIES,
"anus_visibility" = GEN_VISIBLE_NO_UNDIES,
"breasts_accessible" = FALSE,
"cock_accessible" = FALSE,
"balls_accessible" = FALSE,
"vag_accessible" = FALSE,
"butt_accessible" = FALSE,
"anus_accessible" = FALSE,
"belly_accessible" = FALSE,
"cock_stuffing" = FALSE,
"balls_stuffing" = FALSE,
"vag_stuffing" = FALSE,
"breasts_stuffing" = FALSE,
"butt_stuffing" = FALSE,
"belly_stuffing" = FALSE,
"anus_stuffing" = FALSE,
"inert_eggs" = FALSE,
"ipc_screen" = "Sunburst",
"ipc_antenna" = "None",
"flavor_text" = "",
"naked_flavor_text" = "", //SPLURT edit
"silicon_flavor_text" = "",
"auto_borg_headshot" = TRUE,
"custom_species_lore" = "",
"custom_deathgasp" = "застывает и падает без сил, глаза мертвы и безжизненны...", // BLUEMOON ADD - пользовательский эмоут смерти
"custom_deathsound" = "По умолчанию", // BLUEMOON ADD - пользовательский эмоут смерти
"ooc_notes" = "",
"ass_photo" = "",
"meat_type" = "Mammalian",
"body_model" = MALE,
"vox_body_model" = "BlueMoon", // Bluemoon ADD
"vox_body_color" = VOX_BODY_COLOR_DEFAULT, // Bluemoon ADD
"vox_limb_color" = VOX_LIMB_COLOR_DEFAULT, // Bluemoon ADD
"vox_tail_color" = VOX_TAIL_COLOR_DEFAULT, // Bluemoon ADD
"body_size" = RESIZE_DEFAULT_SIZE,
"character_height" = CHARACTER_HEIGHT_AVERAGE,
"fuzzy" = FALSE,
"color_scheme" = OLD_CHARACTER_COLORING,
"neckfire" = FALSE,
"neckfire_color" = "ffffff",
"puddle_slime_fea" = FALSE,
"slime_independent_hair" = TRUE
)

	var/list/custom_emote_panel = list() //user custom emote panel

	var/custom_speech_verb = "default" //if your say_mod is to be something other than your races
	var/custom_speech_verb_ru = FALSE // Булевый тумблер использования русских глаголов речи у куклы при сейлогах
	var/custom_tongue = "default" //if your tongue is to be something other than your races
	var/list/language = list() //additional language your character has
	var/list/modified_limbs = list()
	var/list/organ_mods = list()
	// Только отклонения от видовой схемы: роль органа → хирургическая зона.
	var/list/organ_placements = list()
	var/list/implant_mods = list()
	var/chosen_limb_id //body sprite selected to load for the users limbs, null means default, is sanitized when loaded

	// Vocal bark prefs
	var/bark_id = "mutedc3"
	var/bark_speed = 4
	var/bark_pitch = 1
	var/bark_variance = 0.2
	COOLDOWN_DECLARE(bark_previewing)
	COOLDOWN_DECLARE(deathsound_preview)	// BLUEMOON ADD - пользовательский эмоут смерти
	COOLDOWN_DECLARE(laugh_preview)			// BLUEMOON ADD - выбор своего смеха

	/// Security record note section
	var/security_records
	/// Medical record note section
	var/medical_records

	var/list/custom_names = list()
	var/preferred_ai_core_display = "Blue"
	var/prefered_security_department = SEC_DEPT_RANDOM
	var/custom_species = null

	//Quirk list
	var/list/all_quirks = list()

	//Quirk category currently selected
	var/quirk_category = QUIRK_POSITIVE // defaults to positive, the first tab!

	//Job preferences 2.0 - indexed by job title , no key or value implies never
	var/list/job_preferences = list()

	// Want randomjob if preferences already filled - Donkie
	var/joblessrole = RETURNTOLOBBY  //defaults to 1 for fewer assistants // BLUEMOON EDIT - было BERANDOMJOB, выставил возвращение в лобби, чтобы не ливали в крио

	var/kb_capture_kb_name
	var/kb_capture_old_key
	var/kb_capture_independent = FALSE

	var/unlock_content = 0

	var/list/ignoring = list()

	var/clientfps = 120

	// Sound volume preferences
	var/sound_reverb = TRUE
	var/sound_volume_master = 100
	var/sound_volume_buttons = 100
	var/sound_volume_midi = 100
	var/sound_volume_ambience = 27
	var/sound_volume_ship_ambience = 35
	var/sound_volume_announcements = 100
	var/sound_volume_bark = 70
	var/sound_volume_prayers = 100
	var/sound_volume_adminhelp = 100
	var/sound_volume_instruments = 100
	var/sound_volume_jukeboxes = 100
	var/sound_volume_personal_jukeboxes = 100
	var/sound_volume_heretic_dance = 100
	var/sound_volume_heretic_sky = 100
	var/sound_volume_emote = 100
	var/sound_volume_mentorhelp = 100
	var/sound_volume_fax = 100

	var/parallax = PARALLAX_INSANE
	/// Показывать анимацию моргания век.
	var/blink_display = TRUE

	var/fullscreen = TRUE

	var/ambientocclusion = TRUE
	var/ash_storm_particles = TRUE
	var/lighting_blur = LIGHTING_BLUR_DEFAULT
	var/visibility_fade = VISIBILITY_FADE_DEFAULT
	var/visibility_transition = VISIBILITY_TRANSITION_DEFAULT
	var/multiz_performance = MULTIZ_PERFORMANCE_DISABLE
	var/multiz_parallax = TRUE
	var/lighting_brightness = LIGHTING_BRIGHTNESS_DEFAULT
	var/lighting_lamp_brightness = LIGHTING_LAMP_BRIGHTNESS_DEFAULT
	var/lighting_bloom_intensity = LIGHTING_BLOOM_INTENSITY_DEFAULT
	var/lighting_quality = LIGHTING_QUALITY_DEFAULT
	/// Затемнение экрана вместо блюра при близорукости.
	var/nearsigh_darkening = FALSE
	///Should we automatically fit the viewport?
	var/auto_fit_viewport = FALSE
	///Should we be in the widescreen mode set by the config?
	var/widescreenpref = TRUE
	///Strip menu style
	var/long_strip_menu = TRUE
	/// Режим ПКМ, RIGHT_CLICK_MODE_*. null - игрок не выбирал, решает конфиг.
	var/right_click_choice = null
	/// Сообщение о режимах ПКМ уже было
	var/right_click_notice_seen = FALSE
	/// Что делает Shift+ПКМ, RIGHT_CLICK_MODE_*. null - противоположное ПКМ.
	var/shift_right_click_choice = null
	/// Вид меню действий: настройка -> значение, варианты в GLOB.context_menu_style_choices. Нет ключа - по умолчанию.
	var/list/context_menu_style
	///What size should pixels be displayed as? 0 is strech to fit
	var/pixel_size = 0
	///What scaling method should we use?
	var/scaling_method = "normal"
	var/uplink_spawn_loc = UPLINK_PDA
	///The playtime_reward_cloak variable can be set to TRUE from the prefs menu only once the user has gained over 5K playtime hours. If true, it allows the user to get a cool looking roundstart cloak.
	var/playtime_reward_cloak = FALSE

	var/hud_toggle_flash = TRUE
	var/hud_toggle_color = "#ffffff"

	var/list/exp = list()
	var/list/menuoptions

	var/action_buttons_screen_locs = list()
	var/action_buttons_hide_on_spawn = FALSE

	//bad stuff
	var/vore_flags = 0
	var/list/belly_prefs = list()
	var/vore_taste = ""
	var/vore_smell = ""
	var/eating_privacy_global = FALSE
	var/toggleeatingnoise = TRUE
	var/toggledigestionnoise = TRUE
	var/hound_sleeper = TRUE
	var/cit_toggles = TOGGLES_CITADEL
	var/body_weight = NAME_WEIGHT_NORMAL
	var/normalized_size = RESIZE_NORMAL
	var/custom_laugh = "Default"
	var/metadollar_minute_pool = 0
	var/list/metadollar_pending_items = list()
	var/list/favorite_interactions
	var/use_arousal_multiplier = FALSE
	var/arousal_multiplier = 100
	var/use_moaning_multiplier = FALSE
	var/moaning_multiplier = 65
	var/use_custom_moan_sounds = FALSE
	var/list/custom_moan_sounds = list()
	var/datum/character_offer_instance/offer

	//backgrounds
	var/mutable_appearance/character_background
	var/icon/bgstate = "steel"
	var/list/bgstate_options = list("000", "midgrey", "FFF", "white", "steel", "techmaint", "dark", "plating", "reinforced")

	var/show_mismatched_markings = FALSE //determines whether or not the markings lists should show markings that don't match the currently selected species. Intentionally left unsaved.

	var/character_settings_tab = GENERAL_CHAR_TAB
	var/preferences_tab = GAME_PREFS_TAB

	var/no_tetris_storage = FALSE

	///loadout stuff
	var/gear_points = 20 // Больше очков - сочнее персонажи.
	var/list/gear_categories
	var/list/list/loadout_data = list()
	var/list/unlockable_loadout_data = list()
	var/loadout_slot = 1 // LOADOUT_PRESET_SLOT или один из общих слотов 1..MAXIMUM_LOADOUT_SAVES.
	var/list/character_presets = list()
	var/active_character_preset
	var/loadout_enabled = TRUE // BLUEMOON ADD - переключатель: спавниться с лодаутом или нет
	var/gear_category
	var/gear_subcategory

	var/screenshake = 100
	var/damagescreenshake = 2
	var/recoil_screenshake = 100
	var/arousable = TRUE
	var/sexknotting = FALSE // BLUEMOON ADD
	var/autostand = TRUE
	var/auto_ooc = FALSE

	///This var stores the amount of points the owner will get for making it out alive.
	var/hardcore_survival_score = 0

	///Someone thought we were nice! We get a little heart in OOC until we join the server past the below time (we can keep it until the end of the round otherwise)
	var/hearted
	///If we have a hearted commendations, we honor it every time the player loads preferences until this time has been passed
	var/hearted_until
	/// If we have persistent scars enabled
	var/persistent_scars = TRUE
	///If we want to broadcast deadchat connect/disconnect messages
	var/broadcast_login_logout = TRUE
	///What outfit typepaths we've favorited in the SelectEquipment menu
	var/list/favorite_outfits = list()
	/// We have 5 slots for persistent scars, if enabled we pick a random one to load (empty by default) and scars at the end of the shift if we survived as our original person
	var/list/scars_list = list("1" = "", "2" = "", "3" = "", "4" = "", "5" = "")
	/// Which of the 5 persistent scar slots we randomly roll to load for this round, if enabled. Actually rolled in [/datum/preferences/proc/load_character(slot)]
	var/scars_index = 1
	// Сохранённая модель NIF и список установленных программ в JSON.
	var/nif_persistent_data

	var/hide_ckey = FALSE //pref for hiding if your ckey shows round-end or not

	var/list/tcg_cards = list()
	var/list/tcg_decks = list()

	//SPLURT EDIT - gregnancy
	/// Does john spaceman's cum actually impregnate people?
	var/virility = 0
	/// Can john spaceman get gregnant if all conditions are right? (has a womb and is not on contraceptives)
	var/fertility = 0
	/// Does john spaceman look like a gluttonous slob if he pregent?
	var/pregnancy_inflation = FALSE
	/// Self explanitory
	var/pregnancy_breast_growth = FALSE

	var/egg_shell = "chicken"
	//SPLURT END

	var/loadout_errors = 0

	var/pref_queue
	var/char_queue
	/// world.time, позже которого отложенную запись префов больше не переносят.
	/// Каждый вызов внутри кулдауна перевзводил таймер, и игрок, который щёлкает
	/// тумблеры чаще кулдауна, не сохранялся вообще - до самого логаута.
	var/pref_queue_deadline = 0
	/// То же самое для записи персонажа.
	var/char_queue_deadline = 0
	/// Буфер склейки одиночных записей в savefile: ключ -> значение.
	/// Открытие savefile стоит столько же, сколько сама запись, поэтому поток правок
	/// одного ключа копится тут и уходит на диск одним открытием. См. save_single_pref().
	var/list/pending_single_prefs
	/// id таймера, который сбросит буфер одиночных записей на диск.
	var/single_pref_queue
	/// world.time, позже которого сброс буфера одиночных записей больше не переносят.
	var/single_pref_queue_deadline = 0

	var/silicon_lawset

	var/preferred_chaos_level = 2
	var/auto_capitalize_enabled = FALSE

	/// Character Setup browser UI theme (used by the "new" character creator UI).
	/// Supported values: "classic", "modern", "modern_classic", "modern_purple", "modern_green", "modern_neutral"
	var/charcreation_theme = "modern"

	/// Modern character creator: button shape preset (persisted).
	/// Supported values: "rect", "soft", "round".
	var/modern_button_shape = "round"

	/// Modern custom theme (player-configurable palette).
	var/modern_custom_enabled = FALSE
	var/modern_custom_bg_primary = "121212"
	var/modern_custom_bg_secondary = "1c1c1c"
	var/modern_custom_text_primary = "e6e6e6"
	var/modern_custom_text_secondary = "a8a8a8"
	var/modern_custom_button_bg = "1f1f1f"
	var/modern_custom_button_hover = "2a2a2a"
	var/modern_custom_button_active = "4da3ff"
	var/modern_custom_button_text = "0b1c2f"
	var/modern_custom_border_color = "2f2f2f"
	var/modern_custom_accent_color = "4da3ff"
	/// 0 = none, 1 = subtle stripes
	var/modern_custom_bg_pattern = 0
	/// UI-only state (not persisted)
	var/tmp/modern_custom_editor_open = FALSE
	/// UI-only state (not persisted): collapse the top-right theme picker
	var/tmp/modern_theme_picker_collapsed = TRUE /// UI tweak
	/// UI-only state (not persisted): play a one-shot collapse/expand animation on next render
	var/tmp/modern_theme_picker_animate = FALSE
	/// UI-only state (not persisted): open/close the quick settings popover (WIP)
	var/tmp/modern_theme_settings_open = FALSE
	/// UI state: collapse empty character slots in the top slot list (persisted in preferences)
	var/collapse_empty_character_slots = FALSE
	/// Имена персонажей по номеру слота для окна настройки; null - перечитать из сейвфайла
	var/tmp/list/slot_names_cache
	var/tmp/list/slot_custom_names_cache
	/// UI decoration level for modern theme: "minimal" (performance), "standard" (current), "enhanced" (gradients)
	var/ui_decoration_level = "enhanced"
	var/unholypref = "No"
	var/unholyhardpref = "No"
	var/new_character_creator = TRUE
	var/list/gfluid_blacklist = list()
	var/fuzzy = FALSE
	var/list/vending_layouts = list()
	// Пресеты капсул сохраняются в профиле пользователя между раундами.
	var/list/podlauncher_presets = list()
	// Формат отчётов всех медицинских анализаторов пользователя; по умолчанию TGUI.
	var/health_analyzer_chat = FALSE
	var/list/custom_emote_groups = list()
	var/list/custom_emote_chat_order = list()
	var/amplify_department_radio = FALSE
	// Ноль означает максимальный лимит фотографий для текущего уровня подписки.
	var/syndimatic_photo_limit = 0
	var/syndimatic_follow_notifications = TRUE
	var/list/custom_emote_chat_panel = list()
	var/custom_emote_sync = FALSE
	var/alt_click_turf_mode = ALT_CLICK_TURF_ALWAYS
	var/character_setup_appearance_split_view = TRUE
	var/list/rig_hardlight_layers = list()

/datum/preferences/proc/get_vending_layout(machine_type)
	return vending_layouts["[machine_type]"] || "grid"

/datum/preferences/proc/set_vending_layout(machine_type, layout)
	if(!(ispath(machine_type, /obj/machinery/vending) || ispath(machine_type, /obj/machinery/smartfridge) || ispath(machine_type, /obj/machinery/equipment_vendor)))
		return FALSE
	if(!(layout in list("grid", "list")) || get_vending_layout(machine_type) == layout)
		return FALSE
	vending_layouts["[machine_type]"] = layout
	save_single_pref("vending_layouts", vending_layouts.Copy())
	var/list/open_uis = parent?.mob?.tgui_open_uis
	for(var/datum/tgui/ui as anything in open_uis?.Copy())
		if(ui.src_object?.type == machine_type)
			ui.send_update()
	return TRUE

/datum/preferences/New(client/C)
	if(!GLOB.genital_fluids_list)
		build_genital_fluids_list()

	parent = C

	for(var/custom_name_id in GLOB.preferences_custom_names)
		custom_names[custom_name_id] = get_default_name(custom_name_id)

	UI_style = GLOB.available_ui_styles[1]
	if(istype(C))
		if(!IsGuestKey(C.key))
			load_path(C.ckey)
			unlock_content = C.IsByondMember() || IS_CKEY_DONATOR_GROUP(C.key, DONATOR_GROUP_TIER_1)
			if(unlock_content)
				max_save_slots += 8
			var/extra_slots = 0
			if(IS_CKEY_DONATOR_GROUP(C.key, DONATOR_GROUP_TIER_3))
				extra_slots = 30
			else if(IS_CKEY_DONATOR_GROUP(C.key, DONATOR_GROUP_TIER_2))
				extra_slots = 20
			else if(IS_CKEY_DONATOR_GROUP(C.key, DONATOR_GROUP_TIER_1))
				extra_slots = 10
			max_save_slots = max_save_slots + extra_slots
	var/loaded_preferences_successfully = load_preferences()
	if(loaded_preferences_successfully)
		if(load_character())
			return
	//we couldn't load character data so just randomize the character appearance + name
	random_character()		//let's create a random character then - rather than a fat, bald and naked man.
	key_bindings = deepCopyList(GLOB.hotkey_keybinding_list_by_key) // give them default keybinds and update their movement keys
	C?.ensure_keys_set(src)
	real_name = pref_species.random_name(gender,1)
	if(!loaded_preferences_successfully)
		save_preferences()
	save_character()		//let's save this new random character so it doesn't keep generating new ones.
	menuoptions = list()
	return

/datum/preferences/Destroy(force)
	// Буфер одиночных записей дописываем (в журнал или открытый файл) и только если
	// в буфере что-то есть. Полную запись (pref_queue/char_queue) НЕ форсируем -
	// она стоит сотню WRITE_FILE, а её данные и так лежат в переменных датума.
	flush_single_prefs()
	GLOB.player_save_migration_queue -= src
	// Перенос без буфера никому не нужен до следующей правки; копия .sav закрывается.
	player_save_storage?.abort_migration()
	if(pref_queue)
		deltimer(pref_queue)
		pref_queue = null
	if(char_queue)
		deltimer(char_queue)
		char_queue = null
	// Оффер персонажа лежит в GLOB.character_offers и нас не переживёт по смыслу: без qdel
	// в глобале остаётся висячая запись с сейвфайлом. Хендлер цвета лодаута держит обратную
	// ссылку на префы - живой хендлер превращает наш снос в харддел.
	QDEL_NULL(offer)
	QDEL_NULL(loadout_color_handler)
	QDEL_NULL(job_menu)
	QDEL_NULL(character_setup_ui)
	// GLOB.preferences_datums держит датум по ckey: удалённый, но не вычеркнутый оттуда
	// датум ушёл бы в харддел, а следующий вход этого ckey получил бы труп.
	for(var/registered_ckey in GLOB.preferences_datums)
		if(GLOB.preferences_datums[registered_ckey] != src)
			continue
		GLOB.preferences_datums -= registered_ckey
		break
	slots_joined_as = null
	// Датум вида принадлежит только префам (все присвоения pref_species - new, мобу уходит
	// тип, а не экземпляр), ссылок со стороны нет - хватает отпустить, рефкаунт освободит.
	pref_species = null
	return ..()

/datum/preferences/proc/reset_modern_custom_theme()
	modern_custom_bg_primary = initial(modern_custom_bg_primary)
	modern_custom_bg_secondary = initial(modern_custom_bg_secondary)
	modern_custom_text_primary = initial(modern_custom_text_primary)
	modern_custom_text_secondary = initial(modern_custom_text_secondary)
	modern_custom_button_bg = initial(modern_custom_button_bg)
	modern_custom_button_hover = initial(modern_custom_button_hover)
	modern_custom_button_active = initial(modern_custom_button_active)
	modern_custom_button_text = initial(modern_custom_button_text)
	modern_custom_border_color = initial(modern_custom_border_color)
	modern_custom_accent_color = initial(modern_custom_accent_color)
	modern_custom_bg_pattern = initial(modern_custom_bg_pattern)

/datum/preferences/proc/set_modern_custom_color(color_key, raw_value)
	if(isnull(raw_value))
		return FALSE
	var/value = "[raw_value]"
	value = replacetext(value, "#", "")
	// normalize short forms like FFF -> FFFFFF
	if(length(value) == 3)
		value = "[copytext(value,1,2)][copytext(value,1,2)][copytext(value,2,3)][copytext(value,2,3)][copytext(value,3,4)][copytext(value,3,4)]"
	value = sanitize_hexcolor(value, 6, FALSE, null)
	if(!value)
		return FALSE
	color_key = "[color_key]"
	switch(color_key)
		if("bg_primary")
			modern_custom_bg_primary = value
			return TRUE
		if("bg_secondary")
			modern_custom_bg_secondary = value
			return TRUE
		if("text_primary")
			modern_custom_text_primary = value
			return TRUE
		if("text_secondary")
			modern_custom_text_secondary = value
			return TRUE
		if("button_bg")
			modern_custom_button_bg = value
			return TRUE
		if("button_hover")
			modern_custom_button_hover = value
			return TRUE
		if("button_active")
			modern_custom_button_active = value
			return TRUE
		if("button_text")
			modern_custom_button_text = value
			return TRUE
		if("border_color")
			modern_custom_border_color = value
			return TRUE
		if("accent_color")
			modern_custom_accent_color = value
			return TRUE
	return FALSE

/// Во сколько раз больше MAX_FLAVOR_PREVIEW_LEN символов текста разбирается ради превью: запас на теги разметки
#define FLAVOR_PREVIEW_PARSE_SLACK 4

/// Начало описания персонажа для превью в окне настройки: полный текст до 4096 символов не кодируется
/proc/flavor_text_preview(text)
	var/text_head = copytext_char(text, 1, MAX_FLAVOR_PREVIEW_LEN * FLAVOR_PREVIEW_PARSE_SLACK)
	return replacetext(parsemarkdown_basic(html_encode(text_head), hyperlink = FALSE), "\n", " ")

#undef FLAVOR_PREVIEW_PARSE_SLACK

/**
 * Единая точка входа в меню персонажа: открываем только TGUI-окно.
 * rebuild_preview сохранён в сигнатуре - на него ссылаются внешние вызовы.
 */
/datum/preferences/proc/ShowChoices(mob/user, rebuild_preview = TRUE)
	if(!user || !user.client)
		return
	if(rebuild_preview && !QDELETED(character_setup_ui))
		character_setup_ui.preview_dirty = TRUE
	open_character_setup(user)

/datum/preferences/proc/ClearKeybindingCapture()
	kb_capture_kb_name = null
	kb_capture_old_key = null
	kb_capture_independent = FALSE

/datum/preferences/proc/ApplyKeybindingSet(mob/user, list/input)
	var/kb_name = input["keybinding"]
	if(!kb_name)
		return FALSE

	var/independent = input["independent"]
	var/clear_key = text2num(input["clear_key"])
	var/old_key = input["old_key"]
	var/special = input["special"]

	if(clear_key)
		if(independent)
			modless_key_bindings -= old_key
		else if(key_bindings[old_key])
			key_bindings[old_key] -= kb_name
			var/has_buttons = FALSE
			for(var/key in key_bindings)
				var/list/temp = key_bindings[key]
				if(!islist(temp))
					continue
				if(temp.Find(kb_name))
					has_buttons = TRUE
					break
			if(!has_buttons)
				LAZYADD(key_bindings["Unbound"], kb_name)
			if(!length(key_bindings[old_key]))
				key_bindings -= old_key
		if(special && user?.client)
			user.client.ensure_keys_set(src)
		return TRUE

	var/new_key = input["key"]
	var/AltMod = text2num(input["alt"]) ? "Alt" : ""
	var/CtrlMod = text2num(input["ctrl"]) ? "Ctrl" : ""
	var/ShiftMod = text2num(input["shift"]) ? "Shift" : ""

	if(GLOB._kbMap[new_key])
		new_key = GLOB._kbMap[new_key]

	var/full_key
	switch(new_key)
		if("Alt")
			full_key = "[new_key][CtrlMod][ShiftMod]"
		if("Ctrl")
			full_key = "[AltMod][new_key][ShiftMod]"
		if("Shift")
			full_key = "[AltMod][CtrlMod][new_key]"
		else
			full_key = "[AltMod][CtrlMod][ShiftMod][new_key]"

	if(independent)
		modless_key_bindings -= old_key
		modless_key_bindings[full_key] = kb_name
	else
		if(key_bindings[old_key])
			key_bindings[old_key] -= kb_name
			if(!length(key_bindings[old_key]))
				key_bindings -= old_key
		//Из savefile прилетает 0 вместо пустого списка: "type mismatch: 0 |= /list".
		//Апстрим закрывает это через LAZYOR, но тот проверяет только !L и пропустил
		//бы ненулевой мусор в записи - здесь нужен именно islist().
		if(!islist(key_bindings[full_key]))
			key_bindings[full_key] = list()
		key_bindings[full_key] |= list(kb_name)
		key_bindings[full_key] = sort_list(key_bindings[full_key])

	if(special && user?.client)
		user.client.ensure_keys_set(src)
	return TRUE

/datum/preferences/proc/SetChoices(mob/user)
	if(!SSjob)
		return
	if(!ismob(user) || !user.client?.prefs)
		return
	open_job_menu(user) // думаем

/datum/preferences/proc/SetJobPreferenceLevel(datum/job/job, level)
	if (!job)
		return FALSE

	if (level == JP_HIGH) // to high
		//Set all other high to medium
		for(var/j in job_preferences)
			if(job_preferences["[j]"] == JP_HIGH)
				job_preferences["[j]"] = JP_MEDIUM
				//technically break here

	job_preferences["[job.title]"] = level
	return TRUE

/datum/preferences/proc/ResetJobs()
	job_preferences = list()

/datum/preferences/proc/body_mod_organ_group(slot, datum/species/body_species = pref_species)
	if(!istext(slot))
		return null
	var/list/group = GLOB.body_modifications.groups[slot]
	if(!group || group["socket_type"] || group["anchor"] || group["additional"])
		return group
	var/organ_type = body_species?.resolve_organ_type(slot)
	var/list/catalogue = organ_type ? GLOB.body_modifications.organs[organ_type] : null
	return catalogue?["slot"] == slot ? catalogue : group

/datum/preferences/proc/body_mod_organ_option_available(slot, list/option, datum/species/body_species = pref_species)
	if(!option)
		return FALSE
	if(!body_species)
		return TRUE
	if(body_mod_organ_locked(slot, body_species) || !GLOB.body_modifications.requirements_met(option["requires"], body_species))
		return FALSE
	var/list/group = body_mod_organ_group(slot, body_species)
	if(group?["socket_type"])
		var/datum/organ_socket/socket = body_species.resolve_organ_socket(slot)?.socket
		return !option["path"] || socket?.allows_starting_type(option["path"])
	if(group?["anchor"])
		var/obj/item/organ/anchor = body_species.resolve_organ_type(group["anchor"])
		if(option["biological"] && (initial(anchor.organ_flags) & ORGAN_SYNTHETIC))
			return FALSE
	if(option["modification"])
		return option["path"] == body_species.resolve_organ_type(slot) && organ_modification_supported(option["path"], option["modification"])
	return TRUE

/datum/preferences/proc/body_mod_organ_option(slot, option_id, datum/species/body_species = pref_species)
	var/list/group = body_mod_organ_group(slot, body_species)
	if(!group)
		return null
	for(var/list/option in group["options"])
		if(option["id"] == option_id && body_mod_organ_option_available(slot, option, body_species))
			return option
	return null

// Общий ID допустим для другого тела только при совпадении самого выбора и его цены.
/datum/preferences/proc/body_mod_organ_option_for_body(slot, option_id, datum/species/body_species = pref_species)
	if(body_mod_organ_locked(slot) || body_mod_organ_locked(slot, body_species))
		return null
	var/list/option = body_mod_organ_option(slot, option_id)
	if(!option || body_species == pref_species)
		return option
	var/list/actual_option = body_mod_organ_option(slot, option_id, body_species)
	if(!actual_option || option["path"] != actual_option["path"] || option["modification"] != actual_option["modification"] || option["remove"] != actual_option["remove"] || option["cost"] != actual_option["cost"])
		return null
	return option

/datum/preferences/proc/body_mod_implant_option(implant_id)
	if(!istext(implant_id))
		return null
	return GLOB.body_modifications.implants[implant_id]

/// Импланты, которые занимают те же слоты, что и указанный: их выбор взаимоисключающий.
/datum/preferences/proc/body_mod_implant_conflicts(implant_id, list/selected_implants = implant_mods)
	. = list()
	var/list/option = body_mod_implant_option(implant_id)
	if(!option)
		return
	var/list/slots = option["slots"]
	for(var/other_id in selected_implants)
		if(other_id == implant_id)
			continue
		var/list/other = body_mod_implant_option(other_id)
		var/list/other_slots = other?["slots"]
		for(var/slot in slots)
			if(slot in other_slots)
				. += other_id
				break

/datum/preferences/proc/body_mod_implant_lock_reason(list/option, datum/species/body_species = pref_species, list/selected_quirks = all_quirks)
	if(!option || !body_species)
		return null
	if(!GLOB.body_modifications.requirements_met(option["requires"], body_species))
		return "В анатомии отсутствует необходимый разъём."
	for(var/quirk_name in option["incompatible_quirks"])
		if(islist(selected_quirks) && (quirk_name in selected_quirks))
			return "Несовместимо с особенностью «[quirk_name]»."
	var/list/slots = option["slots"]
	for(var/slot in slots)
		var/datum/organ_socket/socket = body_species.resolve_organ_socket(slot)?.socket
		if(socket && !(istype(socket, /datum/organ_socket/optional) && socket.accepts_type(option["path"])))
			return "Место для импланта занято штатным органом или устройством."
	return null

/datum/preferences/proc/body_mod_implant_locked(list/option, datum/species/body_species = pref_species, list/selected_quirks = all_quirks)
	return !!body_mod_implant_lock_reason(option, body_species, selected_quirks)

/datum/preferences/proc/body_mod_implant_swap_refund(implant_id, list/selected_implants = implant_mods)
	. = 0
	var/list/option = body_mod_implant_option(implant_id)
	if(!option)
		return
	for(var/conflicting_id in body_mod_implant_conflicts(implant_id, selected_implants))
		var/list/conflicting = body_mod_implant_option(conflicting_id)
		if(conflicting && !!conflicting["organ"] == !!option["organ"] && !body_mod_implant_locked(conflicting))
			. += conflicting["cost"]

/datum/preferences/proc/body_mod_organ_locked(slot, datum/species/body_species = pref_species)
	if(!body_species)
		return FALSE
	var/list/group = body_mod_organ_group(slot, body_species)
	if(!group || !GLOB.body_modifications.requirements_met(group["requires"], body_species))
		return TRUE
	if(group["socket_type"])
		var/datum/organ_socket/socket = body_species.resolve_organ_socket(slot)?.socket
		if(!istype(socket, group["socket_type"]))
			return TRUE
		for(var/list/option as anything in group["options"])
			if(option["path"] && socket.allows_starting_type(option["path"]))
				return FALSE
		return TRUE
	var/native_type = body_species.resolve_organ_type(slot)
	if(group["additional"])
		return native_type && !ispath(native_type, group["base"])
	if(group["anchor"])
		return !body_species.resolve_organ_type(group["anchor"]) || !!native_type
	return native_type != group["base"]

/datum/preferences/proc/organ_modifications_cost(list/selected_organs = organ_mods, list/selected_implants = implant_mods, datum/species/body_species = pref_species, list/selected_quirks = all_quirks)
	. = 0
	for(var/slot in selected_organs)
		if(!istext(slot))
			continue
		var/list/option = body_mod_organ_option_for_body(slot, selected_organs[slot], body_species)
		if(option)
			. += option["cost"]
	for(var/id in selected_implants)
		var/list/option = body_mod_implant_option(id)
		if(option?["organ"] && !body_mod_implant_locked(option, pref_species, selected_quirks) && (body_species == pref_species || !body_mod_implant_locked(option, body_species, selected_quirks)))
			. += option["cost"]

/datum/preferences/proc/organ_modification_balance(datum/species/body_species = pref_species)
	return ORGAN_MODIFICATION_BUDGET - organ_modifications_cost(body_species = body_species)

// Виды определяют исходное место. Вариант замены не может открыть закрытую область своего носителя.
/datum/preferences/proc/relocatable_organ(slot, datum/species/form = pref_species)
	RETURN_TYPE(/datum/body_modification)
	if(!istext(slot) || !form)
		return
	var/datum/organ_slot/place = form.resolve_organ_socket(slot)
	var/obj/item/organ/organ_type = form.resolve_organ_type(slot)
	if(organ_type)
		var/datum/body_modification/native = GLOB.body_modifications.declarations[organ_type]
		if(!length(native?.placement_zones) || place.limb_id != check_zone(place.zone) || !(place.zone in native.placement_zones))
			return
		if(organ_mods[slot])
			var/list/option = body_mod_organ_option_for_body(slot, organ_mods[slot], form)
			if(!option || option["remove"])
				return
			organ_type = option["path"] || organ_type
	else if(!place || istype(place.socket, /datum/organ_socket/optional))
		for(var/id in implant_mods)
			var/list/implant = body_mod_implant_option(id)
			var/list/slots = implant?["slots"]
			if(!implant?["organ"] || !slots?[slot] || length(slots) != 1 || length(implant["paths"]) != 1 || body_mod_implant_locked(implant, form))
				continue
			organ_type = implant["path"]
			break
	if(!ispath(organ_type, /obj/item/organ) || initial(organ_type.slot) != slot || initial(organ_type.limb_socket) || initial(organ_type.associated_slot) || (initial(organ_type.organ_flags) & (ORGAN_VITAL | ORGAN_UNREMOVABLE | ORGAN_NO_DISMEMBERMENT)))
		return
	var/datum/body_modification/metadata = GLOB.body_modifications.declarations[organ_type]
	if(length(metadata?.placement_zones))
		return metadata

/datum/preferences/proc/organ_placement_limb_available(limb_id, datum/species/form, mob/living/carbon/human/body)
	var/datum/limb_slot/limb = body ? body.limb_slots?[limb_id] : (form.limb_additions?[limb_id] || form.limb_layout?[limb_id])
	if((body || form.limb_layout) && !limb)
		return FALSE
	if(limb && (limb.zone != limb_id || !limb.allow_modules || length(limb.aliases)))
		return FALSE
	var/list/modified = modified_limbs?[limb_id]
	if(islist(modified) && length(modified) && modified[1] == LOADOUT_LIMB_AMPUTATED)
		return FALSE
	for(var/id in innate_features)
		var/datum/innate_feature/feature = GLOB.innate_features[id]
		if(feature?.replaces_required_bodyparts && (limb_id in feature.required_bodyparts) && feature.available(src))
			return FALSE
	return TRUE

// Первый вариант всегда возвращает орган на место. Остальные учитывают уже занятые области.
/datum/preferences/proc/organ_placement_options(slot, list/selected)
	var/datum/body_modification/metadata = relocatable_organ(slot)
	if(!metadata)
		return
	var/stock = pref_species.resolve_organ_zone(slot, metadata.item_type)
	if(!(stock in metadata.placement_zones))
		return
	var/list/zones = list(stock)
	if(!selected[slot] && length(selected) >= MAX_ORGAN_RELOCATIONS)
		return zones
	var/stock_type = pref_species.resolve_organ_type(slot)
	var/datum/body_modification/native = stock_type ? GLOB.body_modifications.declarations[stock_type] : null
	for(var/zone in metadata.placement_zones)
		if(zone == stock || (native && !(zone in native.placement_zones)))
			continue
		if(!organ_placement_limb_available(check_zone(zone), pref_species))
			continue
		var/occupied = FALSE
		for(var/other in selected)
			if(other != slot && selected[other] == zone)
				occupied = TRUE
				break
		if(!occupied)
			zones += zone
	return zones

/datum/preferences/proc/valid_organ_placements()
	var/list/valid = list()
	if(!islist(organ_placements))
		return valid
	for(var/slot in organ_placements)
		if(length(valid) >= MAX_ORGAN_RELOCATIONS)
			break
		if(!istext(slot) || !istext(organ_placements[slot]))
			continue
		var/list/zones = organ_placement_options(slot, valid)
		var/zone = organ_placements[slot]
		if(length(zones) && zone != zones[1] && (zone in zones))
			valid[slot] = zone
	return valid

// Предпросмотр схемы не создаёт моба и не запускает эффекты органов при каждом обновлении окна.
/datum/preferences/proc/build_anatomy_preview()
	var/list/rows = list()
	if(!pref_species)
		return rows
	var/list/slots = pref_species.organ_slots().Copy()
	slots |= organ_mods
	for(var/slot in slots)
		var/datum/organ_socket/socket = pref_species.resolve_organ_socket(slot)?.socket
		// Совместимый предмет не обязательно установлен: разъём может быть пустым.
		var/obj/item/item_type = socket?.item_type
		var/list/option = body_mod_organ_locked(slot) ? null : body_mod_organ_option(slot, organ_mods[slot])
		if(option?["path"])
			item_type = option["path"]
		if(!item_type)
			continue
		if(option?["remove"])
			continue
		var/obj/item/organ/organ_type = item_type
		var/title
		if(option?["path"])
			title = option["label"]
		else if(socket?.display_name)
			title = socket.display_name
		else if(ispath(organ_type, /obj/item/organ))
			title = initial(organ_type.ru_name) || initial(organ_type.name)
		else
			var/datum/body_modification/metadata = GLOB.body_modifications.declarations[item_type]
			title = metadata?.option?["label"] || initial(item_type.name)
		var/zone = pref_species.resolve_organ_zone(slot, ispath(organ_type, /obj/item/organ) ? organ_type : null)
		rows[slot] = list("slot" = slot, "name" = capitalize(title), "location" = zone && zone != "abstract" ? ru_parse_zone(zone) : "Внутри тела", "zone" = zone ? check_zone(zone) : null, "modified" = !!option?["path"])
	for(var/id in implant_mods)
		var/list/option = body_mod_implant_option(id)
		if(!option?["organ"] || body_mod_implant_locked(option))
			continue
		var/list/placements = option["slots"]
		for(var/slot in placements)
			var/zone = pref_species.resolve_organ_zone(slot) || placements[slot]
			rows[slot] = list("slot" = slot, "name" = option["label"], "location" = zone ? ru_parse_zone(zone) : "Внутри тела", "zone" = zone ? check_zone(zone) : null, "modified" = TRUE)
	if(!(NOGENITALS in pref_species.species_traits))
		for(var/obj/item/organ/genital/organ_type as anything in GLOB.genital_type_dna_features)
			if(!features[GLOB.genital_type_dna_features[organ_type]])
				continue
			var/slot = initial(organ_type.slot)
			var/zone = pref_species.resolve_organ_zone(slot, organ_type)
			rows[slot] = list("slot" = slot, "name" = capitalize(initial(organ_type.ru_name) || initial(organ_type.name)), "location" = zone ? ru_parse_zone(zone) : "Внутри тела", "zone" = zone ? check_zone(zone) : null, "modified" = FALSE)
	var/list/preview = list()
	var/list/selected = valid_organ_placements()
	for(var/slot in rows)
		var/list/row = rows[slot]
		var/list/zones = organ_placement_options(slot, selected)
		if(length(zones))
			var/list/locations = list()
			for(var/zone in zones)
				locations += list(list("id" = zone, "label" = ru_parse_zone(zone)))
			row["locations"] = locations
			row["position"] = selected[slot] || zones[1]
			if(selected[slot])
				row["location"] = ru_parse_zone(selected[slot])
				row["zone"] = check_zone(selected[slot])
		preview += list(row)
	return preview

// Кироши раньше был отдельным имплантом, теперь это выбор в группе глаз.
/datum/preferences/proc/migrate_kiroshi_body_mod(list/selected_organs = organ_mods, list/selected_implants = implant_mods)
	if(!islist(selected_organs) || !islist(selected_implants))
		return
	if(!selected_implants["kiroshi_optics"])
		return
	selected_implants -= "kiroshi_optics"
	if(!selected_organs[ORGAN_SLOT_EYES] && body_mod_organ_option(ORGAN_SLOT_EYES, "kiroshi"))
		selected_organs[ORGAN_SLOT_EYES] = "kiroshi"

/datum/preferences/proc/sanitize_body_mods()
	var/list/clean_organs = list()
	if(islist(organ_mods))
		for(var/slot in organ_mods)
			if(!istext(slot))
				continue
			var/list/option = body_mod_organ_option(slot, organ_mods[slot])
			if(!option || (!option["path"] && !option["remove"]))
				continue
			clean_organs[slot] = option["id"]
	organ_mods = clean_organs
	var/list/clean_implants = list()
	if(islist(implant_mods))
		for(var/implant_id in implant_mods)
			var/list/option = body_mod_implant_option(implant_id)
			if(!option || body_mod_implant_locked(option))
				continue
			// Взаимоисключающие импланты (руки, ноги, глаза) оставляем только первый.
			if(length(body_mod_implant_conflicts(option["id"], clean_implants)))
				continue
			// Дополнительный набор занимает все объявленные места.
			var/list/slots = option["slots"]
			for(var/slot in slots)
				organ_mods -= slot
			clean_implants[option["id"]] = TRUE
	implant_mods = clean_implants
	organ_placements = valid_organ_placements()

/datum/preferences/proc/drop_locked_body_mods()
	var/list/dropped = list()
	for(var/slot in organ_mods)
		if(body_mod_organ_locked(slot) || !body_mod_organ_option(slot, organ_mods[slot]))
			dropped += slot
	for(var/slot in dropped)
		organ_mods -= slot
	// Импланты, недоступные виду (например, руки у синтов с силовым кабелем), тоже снимаем.
	var/list/dropped_implants = list()
	for(var/implant_id in implant_mods)
		var/list/option = body_mod_implant_option(implant_id)
		if(option && body_mod_implant_locked(option))
			dropped_implants += implant_id
	for(var/implant_id in dropped_implants)
		implant_mods -= implant_id
	organ_placements = valid_organ_placements()

/datum/preferences/proc/migrate_legacy_body_mods(list/quirks = all_quirks, list/selected_organs = organ_mods, list/selected_implants = implant_mods, current_version = 98)
	if(!islist(quirks) || !islist(selected_organs) || !islist(selected_implants))
		return
	if(current_version < 99)
		migrate_legacy_organ_choices(quirks, selected_organs, selected_implants)
	var/static/list/power_modules = list(
		"Эффективное Энергопотребление" = "power_saving",
		"Генератор Хладагента" = "coolant_generator",
	)
	for(var/legacy_name in power_modules)
		if(!(legacy_name in quirks))
			continue
		var/id = power_modules[legacy_name]
		var/list/option = body_mod_implant_option(id)
		var/reason = option ? body_mod_implant_lock_reason(option, pref_species, quirks) : "Модуль отсутствует в каталоге."
		// Приоритет у уже выбранных деталей каждого конкретного пресета.
		if(!reason && !selected_implants[id])
			if(organ_modifications_cost(selected_organs, selected_implants, pref_species, quirks) + option["cost"] > ORGAN_MODIFICATION_BUDGET)
				reason = "Не хватает очков органов."
			else
				selected_implants[id] = TRUE
		if(reason)
			LAZYADD(., "«[legacy_name]»: [reason]")
		// Старый квирк больше не существует. Сохранить его как активный нельзя даже при отказе.
		quirks -= legacy_name

/datum/preferences/proc/migrate_legacy_organ_choices(list/quirks, list/selected_organs, list/selected_implants)
	migrate_synthetic_body_mods(quirks, selected_organs, selected_implants)
	migrate_kiroshi_body_mod(selected_organs, selected_implants)
	if(selected_organs[ORGAN_SLOT_BREATHING_TUBE])
		selected_implants["breathing_tube"] = TRUE
		selected_organs -= ORGAN_SLOT_BREATHING_TUBE
	var/static/list/legacy_quirks = list(
		"Глаза с Повышенной Светимостью" = "eyes",
		"Трубка для Горлового Дыхания" = "tube",
		"Имплант Для Дорсуалифоба" = "hide_backpack",
		"Тядзин" = "genital_fluid",
	)
	var/list/migrated
	for(var/quirk_name in legacy_quirks)
		if(quirk_name in quirks)
			quirks -= quirk_name
			LAZYADD(migrated, legacy_quirks[quirk_name])
	if(!length(migrated))
		return
	// Органы оплачиваются отдельно от особенностей, по текущим ценам и каталогу вида.
	var/budget = ORGAN_MODIFICATION_BUDGET - organ_modifications_cost(selected_organs, selected_implants, pref_species, quirks)
	if(("tube" in migrated) && !selected_implants["breathing_tube"])
		var/list/option = body_mod_implant_option("breathing_tube")
		if(option && !body_mod_implant_locked(option, pref_species, quirks) && budget >= option["cost"])
			selected_implants["breathing_tube"] = TRUE
			budget -= option["cost"]
	if(("eyes" in migrated) && !selected_organs[ORGAN_SLOT_EYES])
		for(var/id in list("glow", "robotic"))
			var/list/option = body_mod_organ_option(ORGAN_SLOT_EYES, id)
			if(option && budget >= option["cost"])
				selected_organs[ORGAN_SLOT_EYES] = id
				break
	if("hide_backpack" in migrated)
		selected_implants["hide_backpack"] = TRUE
	if("genital_fluid" in migrated)
		selected_implants["genital_fluid"] = TRUE

// Переносим выбор из старых квирков без повторной выдачи после последующих загрузок.
/datum/preferences/proc/migrate_synthetic_body_mods(list/quirks = all_quirks, list/selected_organs = organ_mods, list/selected_implants = implant_mods)
	if(!islist(quirks) || !islist(selected_organs) || !islist(selected_implants))
		return
	if(/datum/quirk/biogenerator::name in quirks)
		quirks -= /datum/quirk/biogenerator::name
		selected_implants["biogenerator"] = TRUE
		// Прежний биогенератор заменял штатный кабель; сохраняем именно тот выбор.
		if(!selected_organs[ORGAN_SLOT_LEFT_ARM_AUG])
			selected_organs[ORGAN_SLOT_LEFT_ARM_AUG] = "none"
	if(/datum/quirk/powersharing::name in quirks)
		quirks -= /datum/quirk/powersharing::name
		selected_implants["power_sharing"] = TRUE

// Обработчик может забрать или удалить исходный орган уже при извлечении.
/datum/organ_placement/starting
	var/previous_slot
	var/previous_damage

/datum/organ_placement/starting/New(obj/item/organ/installed)
	..()
	previous_slot = installed.slot
	previous_damage = installed.damage

// Сначала возвращаем тот же экземпляр. Штатная замена допустима только в пустое место того же тела.
/datum/organ_placement/starting/finish(mob/living/carbon/body, datum/species/expected_species, atom/fallback, committed, drop_if_replaced)
	. = ..()
	if(committed || !expected_species?.is_active_on(body) || previous_slot == ORGAN_SLOT_BRAIN || body.getorganslot(previous_slot))
		return
	var/native_type = expected_species.resolve_organ_type(previous_slot)
	if(!native_type)
		return
	var/obj/item/organ/stock = body.grow_organ_in_slot(previous_slot, native_type, null, special = TRUE)
	if(stock?.installed_in(body) && stock.organ_origin == ORGAN_ORIGIN_SPECIES)
		stock.setOrganDamage(previous_damage)

// Учёт происхождения защищает даже трансплантат того же типа, что и в редакторе.
/datum/preferences/proc/apply_organ_mod(mob/living/carbon/human/character, datum/species/body_species, organ_type, slot, modification_type, list/pending_grants, list/issued_items)
	RETURN_TYPE(/obj/item/organ)
	var/list/group = body_mod_organ_group(slot, body_species)
	if(!body_species?.is_active_on(character) || !ispath(organ_type, /obj/item/organ) || (slot && !group?["anchor"] && !group?["additional"] && !body_species.resolve_organ_type(slot)))
		return null
	var/obj/item/organ/previous = slot ? character.getorganslot(slot) : null
	if(previous)
		if(previous.slot != slot || previous.contains_identity() || (previous.organ_origin != ORGAN_ORIGIN_SPECIES && previous.organ_origin != ORGAN_ORIGIN_PREFERENCES))
			return null
		if(previous.type == organ_type && previous.organ_modification == modification_type)
			return previous.apply_starting_preferences(character, src) && body_species.is_active_on(character) && previous.installed_in(character) ? previous : null
	var/obj/item/organ/candidate = new organ_type()
	if(QDELETED(candidate) || candidate.owner || candidate.loc)
		return null
	// Дополнительная часть комплекта получает адрес в Initialize(). Уже выданную деталь не пересоздаём.
	if(!slot && body_species.is_active_on(character))
		var/obj/item/organ/installed = character.getorganslot(candidate.slot)
		if(installed?.type == organ_type && installed.organ_origin == ORGAN_ORIGIN_PREFERENCES && installed.installed_in(character))
			candidate.discard_unclaimed()
			return installed
	if(modification_type && !candidate.apply_organ_modification(modification_type))
		candidate.discard_unclaimed()
		return null
	var/datum/organ_placement/starting/restore
	var/atom/fallback
	if(body_species.is_active_on(character) && (!slot || (candidate.slot == slot && character.getorganslot(slot) == previous)) && body_species.can_grow_organ(character, candidate.slot, organ_type) && candidate.can_install_automatically(character, previous))
		// Сохраняем вытесняемый орган до проверки скидки. Сигнал извлечения может занять освободившееся место.
		if(pending_grants && previous)
			fallback = character.drop_location()
			restore = new(previous)
			previous.Remove(TRUE)
		if(!restore || (body_species.is_active_on(character) && !QDELETED(candidate) && !candidate.loc && body_species.can_grow_organ(character, slot, organ_type) && candidate.can_install_automatically(character)))
			candidate.organ_origin = ORGAN_ORIGIN_PREFERENCES
			candidate.apply_starting_preferences(character, src)
	var/installed_here = !QDELETED(candidate) && body_species.is_active_on(character) && candidate.installed_in(character) && candidate.organ_origin == ORGAN_ORIGIN_PREFERENCES
	if(pending_grants && installed_here)
		pending_grants[candidate] = restore
	else if(restore)
		restore.finish(character, body_species, fallback, FALSE, FALSE)
		qdel(restore)
	if(QDELETED(candidate))
		return null
	if(!candidate.owner)
		candidate.organ_origin = ORGAN_ORIGIN_TRANSPLANT
		candidate.discard_unclaimed(character?.drop_location())
	// Пересадка внутри Insert() прерывает установку, но уже выданный физический предмет остаётся в расходах.
	if(issued_items && !installed_here && !QDELETED(candidate))
		issued_items += candidate
	return installed_here ? candidate : null

/datum/preferences/proc/apply_prefs_body_mods(mob/living/carbon/human/character)
	if(!length(organ_mods) && !length(implant_mods) && !length(organ_placements))
		return TRUE
	if(QDELETED(character) || character.applying_body_mods)
		return FALSE
	var/datum/species/body_species = character.dna?.species
	character.applying_body_mods = TRUE
	. = body_species?.is_active_on(character) && apply_body_mod_plan(character, body_species)
	if(!QDELETED(character))
		character.applying_body_mods = FALSE
	if(!. && parent)
		to_chat(parent, span_warning("Не все выбранные модификации удалось установить. Проверьте состав тела и доступные места. Выбор в настройках сохранён."))

// В счёт входят только детали предыдущих выдач. После операции снимок больше не нужен.
/datum/preferences/proc/installed_body_mod_grants(mob/living/carbon/human/body, datum/species/form)
	var/list/grants = list()
	var/list/anatomy = body.installed_anatomy()
	for(var/slot in anatomy)
		var/obj/item/item = anatomy[slot]
		if(QDELETED(item))
			continue
		var/modification_type
		if(isorgan(item))
			var/obj/item/organ/organ = item
			if(organ.organ_origin != ORGAN_ORIGIN_PREFERENCES || organ.slot != slot || !organ.installed_in(body))
				continue
			modification_type = organ.organ_modification
		else if(!body.get_organ_socket(slot)?.granted_by_species || form.resolve_organ_socket(slot)?.socket.item_type == item.type)
			continue
		var/list/group = body_mod_organ_group(slot, form)
		for(var/list/option as anything in group?["options"])
			if(option["cost"] > 0 && option["path"] == item.type && option["modification"] == modification_type)
				grants += list(list("slot" = slot, "option" = option, "cost" = option["cost"], "grants" = list(item)))
				break
	// У парной детали могут остаться оба адреса или только один. Цена всего набора одна.
	for(var/id in GLOB.body_modifications.implants)
		var/list/option = body_mod_implant_option(id)
		if(!option["organ"] || option["cost"] <= 0)
			continue
		var/list/parts
		for(var/role in option["slots"])
			var/obj/item/organ/organ = anatomy[role]
			if(istype(organ) && organ.organ_origin == ORGAN_ORIGIN_PREFERENCES && (organ.type in option["paths"]) && organ.installed_in(body))
				LAZYOR(parts, organ)
		if(length(parts))
			grants += list(list("option" = option, "cost" = option["cost"], "grants" = parts))
	return grants

// Сверяем прежнюю покупку с заказом до первого сигнала. Замена в том же месте оплачивается вместо старой детали.
/datum/preferences/proc/reserve_body_mod_grants(mob/living/carbon/human/body, datum/species/form, list/steps, list/discounts, balance)
	var/list/reserved = installed_body_mod_grants(body, form)
	var/list/savings
	for(var/list/grant as anything in reserved)
		var/slot = grant["slot"]
		if(slot && discounts?[slot])
			continue
		var/list/matching
		for(var/list/step as anything in steps)
			if(slot ? step["slot"] == slot : step["option"] == grant["option"])
				matching = step
				break
		if(!matching)
			balance -= grant["cost"]
			if(balance < 0)
				return null
		else
			var/list/option = matching["option"]
			var/list/old_option = grant["option"]
			if(old_option["path"] != option["path"] || old_option["modification"] != option["modification"])
				matching["replaces"] = grant
				if(grant["cost"] > matching["cost"])
					LAZYADD(savings, list(matching))
				continue
			matching["existing"] = grant["grants"]
			matching["cost"] = 0
	// Удешевление оплаченного места проверяем до покупок, для которых нужны эти очки.
	if(length(savings))
		steps -= savings
		steps.Insert(1, savings)
	return reserved

/datum/preferences/proc/body_mod_grant_present(mob/living/carbon/human/body, list/existing, slot)
	if(!length(existing))
		return FALSE
	for(var/obj/item/item as anything in existing)
		if(QDELETED(item))
			return FALSE
		if(isorgan(item))
			var/obj/item/organ/organ = item
			if(organ.organ_origin != ORGAN_ORIGIN_PREFERENCES || !organ.installed_in(body))
				return FALSE
		else if(body.get_anatomy_item(slot) != item || !body.get_organ_socket(slot)?.granted_by_species)
			return FALSE
	return TRUE

// Фиксируем разрешённые варианты и места до первого сигнала. Настройки могут измениться прямо во время установки.
/datum/preferences/proc/apply_body_mod_plan(mob/living/carbon/human/character, datum/species/body_species)
	var/balance = organ_modification_balance(body_species)
	if(balance < 0 || organ_modification_balance() < 0)
		return FALSE
	var/list/steps = list()
	var/list/discounts
	var/complete = TRUE
	for(var/slot in organ_mods)
		var/list/option = body_mod_organ_option_for_body(slot, organ_mods[slot], body_species)
		if(!option)
			complete = FALSE
			continue
		if(option["cost"] < 0)
			LAZYSET(discounts, slot, option)
		else if(option["path"] || option["remove"])
			steps += list(list("slot" = slot, "option" = option, "cost" = option["cost"]))
	for(var/implant_id in implant_mods)
		var/list/option = body_mod_implant_option(implant_id)
		if(!option?["path"] || body_mod_implant_locked(option) || body_mod_implant_locked(option, body_species))
			complete = FALSE
			continue
		steps += list(list("option" = option, "cost" = option["organ"] ? option["cost"] : 0))
	var/list/placements = valid_organ_placements()
	var/list/placement_types = list()
	for(var/slot in placements)
		var/datum/body_modification/metadata = relocatable_organ(slot, body_species)
		if(metadata && metadata == relocatable_organ(slot))
			placement_types[slot] = metadata.item_type
		else
			complete = FALSE

	var/list/reserved = reserve_body_mod_grants(character, body_species, steps, discounts, balance)
	if(isnull(reserved))
		return FALSE
	return apply_body_mod_steps(character, body_species, steps, discounts, reserved, placements, placement_types) && complete

/datum/preferences/proc/apply_body_mod_steps(mob/living/carbon/human/character, datum/species/body_species, list/steps, list/discounts, list/reserved, list/placements, list/placement_types)
	var/complete = TRUE
	var/extra_points = 0
	// Скидка привязана к конкретному выданному предмету, а не только к типу или наличию разъёма.
	for(var/slot in discounts)
		var/list/option = discounts[slot]
		var/list/group = body_mod_organ_group(slot, body_species)
		if(!group?["socket_type"] || !apply_anatomy_device(character, body_species, slot, option) || !body_species.is_active_on(character))
			return FALSE
		var/obj/item/device = character.get_anatomy_item(slot)
		if(QDELETED(device) || device.type != option["path"])
			return FALSE
		discounts[slot] = device
		extra_points -= option["cost"]

	var/remaining = remaining_body_mod_points(reserved)
	var/list/expected = list()
	var/list/implants = list()
	var/list/pending_grants = length(discounts) || length(reserved) ? list() : null
	var/atom/fallback = character.drop_location()
	for(var/list/step as anything in steps)
		// Без скидки сразу подтверждаем возврат за предыдущую замену, пока не потратили его на следующую.
		if(!length(discounts) && length(pending_grants))
			if(!finish_body_mod_grants(character, body_species, reserved, steps, discounts, pending_grants, fallback, extra_points))
				complete = FALSE
			remaining = remaining_body_mod_points(reserved + steps)
		if(!body_species.is_active_on(character) || !body_discounts_installed(character, discounts))
			complete = FALSE
			break
		var/list/option = step["option"]
		var/slot = step["slot"]
		// Между шагами прежний предмет может уйти другому владельцу. Бесплатную копию не выдаём.
		var/list/existing = step["existing"]
		var/list/replaced = step["replaces"]
		var/list/obj/item/previous = replaced?["grants"]
		if((replaced && !body_mod_grant_present(character, previous, slot)) || (slot && existing && !body_mod_grant_present(character, existing, slot)))
			complete = FALSE
			continue
		var/credit = replaced?["cost"] || 0
		if(step["cost"] > 0 && step["cost"] > remaining + extra_points + credit)
			complete = FALSE
			continue
		var/list/obj/item/issued_items
		if(pending_grants && step["cost"] > 0)
			issued_items = list()
			step["grants"] = issued_items
		if(slot)
			if(body_mod_organ_option_for_body(slot, option["id"], body_species) != option)
				complete = FALSE
				continue
			if(option["remove"])
				var/obj/item/organ/current = character.getorganslot(slot)
				if(current && (current.organ_origin == ORGAN_ORIGIN_SPECIES || current.organ_origin == ORGAN_ORIGIN_PREFERENCES) && !current.contains_identity())
					current.Remove(TRUE)
					if(!QDELETED(current))
						current.discard_unclaimed(fallback)
				if(replaced && QDELETED(current))
					remaining += credit
				expected[slot] = null
				continue
			var/list/group = body_mod_organ_group(slot, body_species)
			if(group?["socket_type"])
				if(!apply_anatomy_device(character, body_species, slot, option, issued_items) || !body_species.is_active_on(character))
					if(length(issued_items) && !QDELETED(issued_items[1]))
						remaining -= step["cost"]
					complete = FALSE
					continue
				var/obj/item/device = character.get_anatomy_item(slot)
				if(QDELETED(device) || device.type != option["path"])
					complete = FALSE
					continue
				expected[slot] = device
				if(issued_items)
					issued_items |= device
					if(step["cost"] > remaining || length(pending_grants))
						pending_grants[device] = null
				if(replaced && (!length(previous) || QDELETED(previous[1])))
					remaining += credit
				remaining -= step["cost"]
				continue
		else if(body_mod_implant_locked(option, body_species))
			complete = FALSE
			continue
		else if(!option["organ"])
			var/obj/item/implant/implant = apply_starting_implant(character, body_species, option["path"])
			if(implant)
				implants += implant
			else
				complete = FALSE
			continue

		// У независимых частей общая цена. Полностью отклонённый комплект очков не расходует.
		var/list/paths = slot ? list(option["path"]) : option["paths"]
		var/installed = FALSE
		for(var/organ_type in paths)
			if(!body_species.is_active_on(character) || !body_discounts_installed(character, discounts) || (!slot && existing && !body_mod_grant_present(character, existing, slot)))
				complete = FALSE
				break
			// Временно сохраняем и деталь, чья прежняя цена нужна для покупки замены.
			var/conditional = step["cost"] > 0 && (step["cost"] > remaining || length(pending_grants))
			var/obj/item/organ/organ = apply_organ_mod(character, body_species, organ_type, slot, option["modification"], conditional ? pending_grants : null, issued_items)
			if(!organ)
				complete = FALSE
				continue
			installed = TRUE
			expected[organ.slot] = organ
			if(replaced && (!length(previous) || QDELETED(previous[1]) || pending_grants?[organ]))
				remaining += credit
			if(existing)
				existing |= organ
			else if(issued_items)
				issued_items |= organ
		if(installed || length(issued_items))
			remaining -= step["cost"]

	if(length(placements) && body_species.is_active_on(character) && body_discounts_installed(character, discounts))
		if(!apply_organ_placements(character, body_species, placements, placement_types, expected))
			complete = FALSE
	if(length(pending_grants) && !finish_body_mod_grants(character, body_species, reserved, steps, discounts, pending_grants, fallback, extra_points))
		return FALSE
	return complete && body_species.is_active_on(character) && body_discounts_installed(character, discounts) && body_mods_installed(character, expected, implants, placements)

// Прежние покупки занимают очки целиком, даже если без батареи уже превышают бюджет.
/datum/preferences/proc/remaining_body_mod_points(list/reserved)
	. = ORGAN_MODIFICATION_BUDGET
	for(var/list/grant as anything in reserved)
		for(var/obj/item/item as anything in grant["grants"])
			if(!QDELETED(item))
				. -= grant["cost"]
				break

// До удаления каждого оригинала проверяем оплату именно этой замены. Сигнал удаления может отозвать скидку или отменить возврат очков.
/datum/preferences/proc/finish_body_mod_grants(mob/living/carbon/human/body, datum/species/form, list/reserved, list/steps, list/discounts, list/pending, atom/fallback, extra_points)
	for(var/obj/item/organ/issued in pending)
		var/datum/organ_placement/starting/restore = pending[issued]
		if(!restore)
			continue
		if(!form.is_active_on(body) || QDELETED(issued) || !issued.installed_in(body) || issued.organ_origin != ORGAN_ORIGIN_PREFERENCES || issued.contains_identity())
			continue
		var/available = body_discounts_installed(body, discounts) ? extra_points : 0
		if(!(issued in unpaid_body_mods(reserved, steps, available, restore.organ)))
			restore.finish(body, form, fallback, TRUE, FALSE)
	// После сигналов опираемся только на фактически исчезнувшие предметы.
	var/discounts_valid = form.is_active_on(body) && body_discounts_installed(body, discounts)
	var/list/unpaid = unpaid_body_mods(reserved, steps, discounts_valid ? extra_points : 0)
	for(var/obj/item/item as anything in pending)
		if(!isorgan(item))
			if((item in unpaid) && form.is_active_on(body))
				var/datum/component/organ_socket/socket = body.get_organ_socket(unpaid[item])
				socket?.cancel_starting_item(body, form, item)
			continue
		var/obj/item/organ/issued = item
		var/datum/organ_placement/starting/restore = pending[issued]
		var/ours = form.is_active_on(body) && !QDELETED(issued) && issued.installed_in(body) && issued.organ_origin == ORGAN_ORIGIN_PREFERENCES && !issued.contains_identity()
		if(ours && (issued in unpaid))
			issued.Remove(TRUE)
			if(!QDELETED(issued))
				issued.discard_unclaimed(fallback)
		if(restore)
			if(!ours || (issued in unpaid))
				restore.finish(body, form, fallback, FALSE, FALSE)
			qdel(restore)
	pending.Cut()
	return discounts_valid && !length(unpaid)

// Сначала оплачиваем уцелевшие покупки, затем распределяем остаток между новыми наборами.
/datum/preferences/proc/unpaid_body_mods(list/reserved, list/steps, extra_points, obj/item/organ/retiring)
	var/list/unpaid = list()
	var/remaining = remaining_body_mod_points(reserved) + extra_points
	for(var/list/step as anything in steps)
		var/list/grants = step["grants"]
		for(var/obj/item/item as anything in grants)
			if(QDELETED(item))
				continue
			var/cost = step["cost"]
			var/list/replaced = step["replaces"]
			// До подтверждения учитывать разницу цен можно только для вытесняемого сейчас экземпляра.
			if(replaced && !QDELETED(retiring) && retiring == replaced["grants"][1] && !retiring.owner && !retiring.loc && !retiring.contains_identity())
				cost -= replaced["cost"]
			if(cost <= 0 || cost <= remaining)
				remaining -= cost
			else if(isorgan(item))
				unpaid += grants
			else
				unpaid[item] = step["slot"]
			break
	return unpaid

/datum/preferences/proc/apply_starting_implant(mob/living/carbon/human/character, datum/species/body_species, implant_type)
	RETURN_TYPE(/obj/item/implant)
	var/obj/item/implant/implant = locate(implant_type) in character.implants
	if(implant)
		return implant
	implant = new implant_type
	if(QDELETED(implant) || implant.imp_in || implant.loc)
		return null
	if(body_species.is_active_on(character))
		implant.implant(character, null, TRUE, TRUE, preserve = TRUE)
	if(QDELETED(implant))
		return null
	if(implant.imp_in == character)
		return implant
	if(!implant.imp_in && !implant.loc)
		qdel(implant)
	return null

/datum/preferences/proc/body_mods_installed(mob/living/carbon/human/body, list/expected, list/implants, list/placements)
	if(length(placements) && !body_placements_fit(body.dna.species, list()))
		return FALSE
	for(var/slot in expected)
		var/obj/item/item = expected[slot]
		if(body.get_anatomy_item(slot) != item)
			return FALSE
		if(!item)
			continue
		if(QDELETED(item))
			return FALSE
		if(isorgan(item))
			var/obj/item/organ/organ = item
			if(!organ.installed_in(body) || (organ.organ_origin != ORGAN_ORIGIN_PREFERENCES && organ.organ_origin != ORGAN_ORIGIN_SPECIES))
				return FALSE
			var/zone = placements[slot]
			if(zone)
				var/datum/organ_slot/place = body.dna.species.resolve_organ_socket(slot)
				var/obj/item/bodypart/limb = body.limbs_by_id?[check_zone(zone)]
				if(place?.zone != zone || place.limb_id != check_zone(zone) || QDELETED(limb) || limb.detaching || !organ.accessible_from_limb(limb, zone))
					return FALSE
			for(var/role in organ.limb_mount?.organ_slots)
				if(body.getorganslot(role) != organ)
					return FALSE
		else if(item.loc != body)
			return FALSE
	for(var/obj/item/implant/implant as anything in implants)
		if(QDELETED(implant) || implant.imp_in != body || !(implant in body.implants))
			return FALSE
	return TRUE

/datum/preferences/proc/body_discounts_installed(mob/living/carbon/human/body, list/discounts)
	for(var/slot in discounts)
		var/obj/item/device = discounts[slot]
		var/datum/component/organ_socket/socket = body.get_organ_socket(slot)
		if(QDELETED(device) || device.loc != body || QDELETED(socket) || socket.item != device || !socket.granted_by_species)
			return FALSE
	return TRUE

// Схема помнит хирургический адрес даже после извлечения органа. Учитываем и пустые перенесённые места.
/datum/preferences/proc/body_placements_fit(datum/species/form, list/changes)
	var/datum/species/stock = GLOB.species_datums[form.id]
	if(stock?.type != form.type)
		stock = pref_species
	var/list/occupied = list()
	for(var/slot in changes)
		var/zone = changes[slot]
		if(zone in occupied)
			return FALSE
		occupied += zone
	var/list/slots = form.organ_slots()
	for(var/slot in slots)
		if(changes[slot])
			continue
		var/datum/organ_slot/place = slots[slot]
		if(!istype(place.socket, /datum/organ_socket/optional))
			var/stock_type = stock?.resolve_organ_type(slot)
			var/datum/body_modification/native = stock_type ? GLOB.body_modifications.declarations[stock_type] : null
			if(!length(native?.placement_zones) || place.zone == stock.resolve_organ_zone(slot, stock_type))
				continue
		if(place.zone in occupied)
			return FALSE
		occupied += place.zone
	return length(occupied) <= MAX_ORGAN_RELOCATIONS

// Перемещаем только реально выданные органы. Трансплантат, общий прототип и схема настроек остаются у владельцев.
/datum/preferences/proc/apply_organ_placements(mob/living/carbon/human/body, datum/species/form, list/selected, list/placement_types, list/expected)
	if(form == pref_species || form == GLOB.species_datums[form.id] || !form.is_active_on(body))
		return FALSE
	var/complete = TRUE
	var/list/changes = list()
	for(var/slot in selected)
		if(!form.is_active_on(body))
			return FALSE
		var/zone = selected[slot]
		var/limb_id = check_zone(zone)
		var/obj/item/bodypart/limb = body.limbs_by_id?[limb_id]
		if(QDELETED(limb) || limb.detaching || limb.owner != body || limb.body_zone != limb_id || !organ_placement_limb_available(limb_id, form, body))
			complete = FALSE
			continue
		var/obj/item/organ/organ = body.getorganslot(slot)
		if(QDELETED(organ) || !organ.installed_in(body) || organ.slot != slot || organ.contains_identity() || (organ.organ_origin != ORGAN_ORIGIN_SPECIES && organ.organ_origin != ORGAN_ORIGIN_PREFERENCES))
			complete = FALSE
			continue
		var/datum/body_modification/metadata = GLOB.body_modifications.declarations[organ.type]
		if(!metadata || placement_types[slot] != organ.type || !(zone in metadata.placement_zones))
			complete = FALSE
			continue
		var/datum/organ_slot/place = form.resolve_organ_socket(slot)
		var/native_type = form.resolve_organ_type(slot)
		var/datum/body_modification/native = native_type ? GLOB.body_modifications.declarations[native_type] : null
		if(native_type ? !(zone in native?.placement_zones) : (place && (!istype(place.socket, /datum/organ_socket/optional) || !place.socket.accepts(organ))))
			complete = FALSE
			continue
		if(expected[slot] && expected[slot] != organ)
			complete = FALSE
			continue
		expected[slot] = organ
		changes[slot] = zone
	// Проверяем итог до первой записи, чтобы разрешить взаимный обмен местами и исключить наложение при отказе.
	if(!body_placements_fit(form, changes))
		return FALSE
	for(var/slot in changes)
		var/zone = changes[slot]
		var/limb_id = check_zone(zone)
		var/obj/item/organ/organ = expected[slot]
		var/datum/organ_slot/place = form.resolve_organ_socket(slot)
		if(place && place.zone == zone && place.limb_id == limb_id && organ.zone == zone)
			continue
		var/datum/organ_socket/socket = place?.socket
		if(!socket)
			socket = new /datum/organ_socket/optional(accepted_types = list(organ.type))
		form.set_organ_socket(slot, socket, limb_id, zone)
		organ.apply_species_zone(body)
		if(organ.zone != zone || !organ.installed_in(body))
			complete = FALSE
	for(var/obj/item/organ/linked as anything in body.internal_organs)
		if(linked.associated_slot && changes[linked.associated_slot])
			linked.apply_species_zone(body)
	return complete

// Меняем только штатную съёмную деталь; чужой трансплантат и его личность сохраняются.
/datum/preferences/proc/apply_anatomy_device(mob/living/carbon/human/body, datum/species/form, slot, list/option, list/issued_items)
	if(!form?.is_active_on(body) || body_mod_organ_locked(slot, form))
		return FALSE
	var/datum/organ_socket/socket = form.resolve_organ_socket(slot)?.socket
	return !!socket?.replace_starting_item(body, slot, option["path"], issued_items)

/// Боевые импланты (флаг "combat_permit" в ростере) требуют именного разрешения на использование.
/// Выдаёт пермит и вешает его на форму; вызывается после выдачи экипировки, когда есть форма и ID-карта.
/datum/preferences/proc/apply_combat_implant_permits(mob/living/carbon/human/character)
	if(!ishuman(character) || !islist(implant_mods))
		return
	var/list/authorized = list()
	for(var/implant_id in implant_mods)
		var/list/option = body_mod_implant_option(implant_id)
		if(!option || !option["combat_permit"] || !option["path"] || body_mod_implant_locked(option))
			continue
		var/obj/item/organ/implant_path = option["path"]
		var/min_code = initial(implant_path.active_security_level)
		if(isnull(min_code))
			continue
		authorized += list(list("name" = option["label"], "code" = min_code))
	if(!length(authorized))
		return
	var/obj/item/clothing/under/uniform = character.get_item_by_slot(ITEM_SLOT_ICLOTHING)
	if(!istype(uniform))
		return
	// Повторная выдача не плодит дубликаты: существующий пермит просто переоформляется.
	var/obj/item/clothing/accessory/permit/special/combat_implants/permit = locate() in uniform.accessories_attached
	if(permit)
		permit.authorize_implants(authorized)
		if(!permit.first_inited)
			permit.bind_to_user(character, TRUE)
		return
	permit = new(character)
	permit.authorize_implants(authorized)
	permit.bind_to_user(character, TRUE)
	if(!uniform.attach_accessory(permit, character, TRUE))
		character.equip_to_slot_or_del(permit, ITEM_SLOT_BACKPACK, TRUE)

/datum/preferences/proc/quirk_balance(list/selected_quirks = all_quirks)
	var/bal = BASE_QUIRK_BALANCE
	for(var/V in selected_quirks)
		var/datum/quirk/T = SSquirks.quirks[V]
		if(T)
			bal -= initial(T.value)
	for(var/modification in modified_limbs)
		bal += limb_modification_bonus(modified_limbs[modification][1])
	bal -= mob_size_name_to_quirk_cost(body_weight)
	for(var/implant_id in implant_mods)
		var/list/option = body_mod_implant_option(implant_id)
		if(option && !option["organ"] && !body_mod_implant_locked(option))
			bal -= option["cost"]
	bal -= innate_features_cost()
	return bal

/// Родные конечности синтетиков уже роботизированы, протез для них только внешний вид и очков не даёт.
/datum/preferences/proc/limb_modification_bonus(limb_kind)
	switch(limb_kind)
		if(LOADOUT_LIMB_PROSTHETIC)
			return (pref_species && (ROBOTIC_LIMBS in pref_species.species_traits)) ? 0 : 1
		if(LOADOUT_LIMB_AMPUTATED)
			return (pref_species && istype(pref_species, /datum/species/jelly)) ? 0 : 2
	return 0

// В старых сохранениях у протеза может не быть оформления. Повреждённая запись не должна удалять конечность.
/datum/preferences/proc/load_limb_modifications(list/saved)
	modified_limbs = list()
	if(!islist(saved))
		return
	var/prosthetics = 0
	for(var/zone in LOADOUT_ALLOWED_LIMB_TARGETS)
		var/list/entry = saved[zone]
		if(!islist(entry) || !length(entry))
			continue
		switch(entry[1])
			if(LOADOUT_LIMB_AMPUTATED)
				if(length(entry) == 1)
					modified_limbs[zone] = list(LOADOUT_LIMB_AMPUTATED)
			if(LOADOUT_LIMB_PROSTHETIC)
				if(length(entry) > 2 || prosthetics >= MAXIMUM_LOADOUT_PROSTHETICS)
					continue
				var/brand = length(entry) == 2 ? entry[2] : null
				modified_limbs[zone] = list(LOADOUT_LIMB_PROSTHETIC, (brand in GLOB.prosthetic_limb_types) ? brand : "prosthetic")
				prosthetics++

/datum/preferences/proc/GetQuirkBalance(mob/user)
	var/bal = quirk_balance()
	if(bal < 0)
		to_chat(user, span_danger("Баланс особенностей стал отрицательным ([bal]). Особенности и связанные с ними платные настройки сброшены."))
		all_quirks = list()
		body_weight = NAME_WEIGHT_NORMAL
		remove_paid_quirk_implants()
		return FALSE
	return bal

// Ручной и автоматический сброс особенностей затрагивают только их собственный бюджет.
/datum/preferences/proc/remove_paid_quirk_implants()
	for(var/implant_id in implant_mods.Copy())
		var/list/option = body_mod_implant_option(implant_id)
		if(option && !option["organ"] && option["cost"] > 0)
			implant_mods -= implant_id

/datum/preferences/proc/GetPositiveQuirkCount()
	. = 0
	for(var/q in all_quirks)
		if(SSquirks.quirk_points[q] > 0)
			.++

/datum/preferences/proc/get_sound_volume(sound_id)
	var/master = vars["sound_volume_master"]
	if(!isnum(master))
		master = 100
	if(sound_id == "master")
		return clamp(master, 0, 100)
	var/volume = 100
	if(sound_id && (sound_id in GLOB.sound_category_toggles) && !isnull(vars["sound_volume_[sound_id]"]))
		volume = vars["sound_volume_[sound_id]"]
	. = volume * clamp(master, 0, 100) / 100

// Административная выдача пересоздаёт квирки со всеми стартовыми эффектами и вещами.
/datum/preferences/proc/apply_spawn_quirks(mob/living/character, obj/item/new_heirloom)
	if(QDELETED(character))
		return FALSE
	for(var/datum/quirk/quirk as anything in character.roundstart_quirks.Copy())
		character.remove_quirk(quirk.type)
	// Административная выдача использует только новую реликвию текущего комплекта, а не ссылку от прежнего тела.
	character.mind?.set_assigned_heirloom(new_heirloom)
	SSquirks.AssignQuirks(character, character.client, TRUE, TRUE, null, FALSE, character, spawn_items = TRUE, preferences_source = src)
	return TRUE

// Полное применение персонажа из админской панели; VV и актуализатор используют copy_to().
/datum/preferences/proc/apply_to_existing_character(mob/living/carbon/human/character)
	if(QDELETED(character))
		return FALSE
	for(var/datum/quirk/quirk as anything in character.roundstart_quirks.Copy())
		character.remove_quirk(quirk.type)
	copy_to(character, icon_updates = FALSE, roundstart_checks = FALSE, initial_spawn = TRUE)
	apply_spawn_quirks(character)
	SSlanguage.AssignLanguage(character, character.client)
	apply_tattoos_to_human(character)
	post_copy_to(character)
	character.dna.update_dna_identity()
	character.regenerate_icons()
	return TRUE

// Подбор должности и спавн должны видеть один и тот же вид. Эталон человека здесь только для чтения.
/datum/preferences/proc/resolve_roundstart_species()
	var/datum/species/selected = pref_species
	// Во время проверки персонального доступа игрок может открыть другой слот.
	if(can_select_species(selected?.id, parent) && pref_species == selected)
		return selected
	return GLOB.species_datums[SPECIES_HUMAN]

/datum/preferences/proc/species_qualifies_for_rank(rank)
	var/datum/species/selected = resolve_roundstart_species()
	return selected.qualifies_for_rank(rank, features)

/datum/preferences/proc/copy_to(mob/living/carbon/human/character, icon_updates = 1, roundstart_checks = TRUE, initial_spawn = FALSE, force_random_name = FALSE)
	var/datum/species/chosen_species = roundstart_checks ? resolve_roundstart_species() : pref_species
	// Принудительное имя, как и обычное случайное, выбираем для фактического тела.
	var/body_name = (force_random_name || be_random_name) ? chosen_species.random_name(gender, force_random_name) : real_name

	if(be_random_body)
		random_character(gender)

	if(roundstart_checks && CONFIG_GET(flag/humans_need_surnames) && chosen_species.id == SPECIES_HUMAN)
		var/firstspace = findtext(body_name, " ")
		if(!firstspace)
			body_name += " [pick(GLOB.last_names)]"
		else if(firstspace == length(body_name))
			body_name += "[pick(GLOB.last_names)]"
	if(chosen_species == pref_species)
		real_name = body_name

	character.mob_weight = mob_size_name_to_num(body_weight) //BLUEMOON ADD записываем вес персонажа как цифру
	character.laugh_override = custom_laugh != "Default" ? custom_laugh : null //BLUEMOON ADD записываем вес персонажа как цифру

	//reset size if applicable
	if(character.dna.features["body_size"])
		var/initial_old_size = character.dna.features["body_size"]
		character.update_size(RESIZE_DEFAULT_SIZE, initial_old_size)

	character.real_name = nameless ? "[body_name] #[rand(10000, 99999)]" : body_name
	character.name = character.real_name
	character.nameless = nameless
	character.custom_species = custom_species

	character.gender = gender
	character.age = age

	character.fuzzy = fuzzy

	character.update_weight(character.mob_weight)
	character.left_eye_color = left_eye_color
	character.right_eye_color = right_eye_color
	var/obj/item/organ/eyes/organ_eyes = character.getorgan(/obj/item/organ/eyes)
	organ_eyes?.remember_body_colors(character)
	character.hair_color = hair_color
	character.facial_hair_color = facial_hair_color
	character.skin_tone = skin_tone
	character.dna.skin_tone_override = use_custom_skin_tone ? skin_tone : null
	character.hair_style = hair_style
	character.facial_hair_style = facial_hair_style
	character.grad_style = grad_style
	character.grad_color = grad_color
	/* skyrat edit
	character.underwear = underwear

	character.saved_underwear = underwear
	character.undershirt = undershirt
	character.saved_undershirt = undershirt
	character.socks = socks
	character.saved_socks = socks
	*/
	character.undie_color = undie_color
	character.shirt_color = shirt_color
	character.socks_color = socks_color
	character.taste_desc = vore_taste
	character.smell_desc = vore_smell
	character.eating_privacy_global = eating_privacy_global

	var/datum/dna/target_dna = character.dna
	var/datum/species/previous_species = target_dna.species
	var/list/previous_features = target_dna.features
	var/list/incoming = features.Copy()
	character.dna.features = incoming
	var/can_draw = hair_paint_allowed(parent)
	character.dna.features["mam_body_markings"] = appearance_paint_copy_markings(features["mam_body_markings"], include_paint = can_draw)
	if(!can_draw)
		character.dna.features -= "appearance_paint"
	// Смена вида не должна увидеть временно пустой выбор и пересоздать повреждённую анатомию.
	character.dna.features["innate_features"] = valid_innate_features()

	if(!character.set_species(chosen_species.type, icon_update = FALSE, pref_load = TRUE))
		if(!QDELETED(target_dna) && target_dna.species == previous_species && target_dna.features == incoming)
			target_dna.features = previous_features
		return FALSE
	var/datum/species/body_species = character.dna.species
	if(character.dna.species.can_choose_blood_type() && (blood_type in GLOB.regular_bloods))
		character.dna.set_blood_type(blood_type)
	if(can_draw)
		if(hair_paint)
			character.dna.features["hair_paint"] = hair_paint
		if(facial_hair_paint)
			character.dna.features["facial_hair_paint"] = facial_hair_paint
	character.dna.species.eye_type = eye_type
	if(chosen_limb_id && (chosen_limb_id in character.dna.species.allowed_limb_ids))
		character.dna.species.mutant_bodyparts["limbs_id"] = chosen_limb_id
	character.dna.real_name = character.real_name
	character.dna.nameless = character.nameless
	// BLUEMOON EDIT START - привязка флавора и лора кастомных рас к ДНК
	character.dna.custom_species = character.custom_species
	character.dna.custom_species_lore = features["custom_species_lore"]
	character.dna.flavor_text = features["flavor_text"]
	character.dna.naked_flavor_text = features["naked_flavor_text"]

	var/list/headshot_temp = features["headshot_links"]
	character.dna.headshot_links = LAZYCOPY(headshot_temp)
	listclearnulls(character.dna.headshot_links)

	headshot_temp = features["headshot_naked_links"]
	character.dna.headshot_naked_links = LAZYCOPY(headshot_temp)
	listclearnulls(character.dna.headshot_naked_links)

	// BLUEMOON ADD END
	character.dna.ooc_notes = features["ooc_notes"]
	if(custom_blood_color)
		character.dna.species.exotic_blood_color = blood_color //а раньше эта строчка была немного выше и всё ломалось, думайте, когда делаете врезки
	// BLUEMOON EDIT END

	var/old_size = RESIZE_DEFAULT_SIZE
	if(isdwarf(character))
		character.dna.features["body_size"] = RESIZE_DEFAULT_SIZE

	if(chosen_species.mutant_bodyparts["meat_type"] || ("meat_type" in GLOB.unlocked_mutant_parts))
		character.type_of_meat = GLOB.meat_types[features["meat_type"]]

	character.dna.features["lust_tolerance"] = lust_tolerance
	character.dna.features["sexual_potency"] = sexual_potency

	if(features["anus_accessible"])
		character.toggle_anus_always_accessible(TRUE)

	character.give_genitals(TRUE) //character.update_genitals() is already called on genital.update_appearance()

	character.update_size(get_size(character), old_size)
	character.update_sprite_height()

	//speech stuff
	if(custom_tongue != "default")
		var/new_tongue = GLOB.roundstart_tongues[custom_tongue]
		if(ispath(body_species.resolve_organ_type(ORGAN_SLOT_TONGUE), /obj/item/organ/tongue) && ispath(new_tongue, /obj/item/organ/tongue) && apply_organ_mod(character, body_species, new_tongue, ORGAN_SLOT_TONGUE))
			// Лечение и клон наследуют только успешно установленный язык этого персонажа.
			body_species.set_organ_socket(ORGAN_SLOT_TONGUE, new /datum/organ_socket/organ(new_tongue))
		if(!body_species.is_active_on(character))
			return FALSE
	if(!get_default_speech_verb(custom_speech_verb))
		character.dna.species.say_mod = custom_speech_verb

	character.set_bark(bark_id)
	character.vocal_speed = bark_speed
	character.vocal_pitch = bark_pitch
	character.vocal_pitch_range = bark_variance

	if(initial_spawn)
		apply_prefs_modified_limbs(character)
		if(!body_species.is_active_on(character))
			return FALSE
		apply_prefs_body_mods(character)
	if(!body_species.is_active_on(character))
		return FALSE
	apply_innate_features(character)
	if(!body_species.is_active_on(character))
		return FALSE
	SEND_SIGNAL(character, COMSIG_HUMAN_PREFS_COPIED_TO, src, icon_updates, roundstart_checks)
	if(!body_species.is_active_on(character))
		return FALSE

	//let's be sure the character updates
	if(icon_updates)
		character.update_body()
		character.update_hair()
	return body_species.is_active_on(character)

/datum/preferences/proc/copy_appearance_to(mob/living/carbon/human/character, icon_updates = 1)
	var/list/original_features = features
	var/list/appearance_features = features.Copy()
	appearance_features["body_size"] = RESIZE_DEFAULT_SIZE
	features = appearance_features
	. = copy_to(character, icon_updates, roundstart_checks = FALSE, initial_spawn = TRUE)
	features = original_features
	if(!.)
		return FALSE

	character.mob_weight = MOB_WEIGHT_NORMAL
	character.update_weight(MOB_WEIGHT_NORMAL)
	character.dna.features["body_size"] = RESIZE_DEFAULT_SIZE
	character.update_size(RESIZE_DEFAULT_SIZE)

/// Применяет к character сохранённые в префах модификации конечностей (протезы/ампутации).
/// Сбрасывает все робо-конечности до плотских, регенерирует отсутствующие и затем
/// накатывает modified_limbs из префов. Вызывается из copy_to() при initial_spawn,
/// а также из load_client_appearance() для гост-ролей, антагов и аналогичных спавнов
/// с загрузкой выбранного персонажа.
/datum/preferences/proc/apply_prefs_modified_limbs(mob/living/carbon/human/character)
	//delete any existing prosthetic limbs to make sure no remnant prosthetics are left over - But DO NOT delete those that are species-related
	for(var/obj/item/bodypart/part in character.bodyparts)
		if(part.is_robotic_limb(FALSE))
			qdel(part)
	character.regenerate_limbs() //regenerate limbs so now you only have normal limbs
	for(var/modified_limb in modified_limbs)
		if(HAS_TRAIT(character, TRAIT_NAGA_ANATOMY) && (modified_limb == BODY_ZONE_L_LEG || modified_limb == BODY_ZONE_R_LEG))
			continue
		var/modification = modified_limbs[modified_limb][1]
		var/obj/item/bodypart/old_part = character.get_bodypart(modified_limb)
		if(modification == LOADOUT_LIMB_PROSTHETIC)
			var/obj/item/bodypart/new_limb
			switch(modified_limb)
				if(BODY_ZONE_L_ARM)
					new_limb = new/obj/item/bodypart/l_arm/robot/surplus(character)
				if(BODY_ZONE_R_ARM)
					new_limb = new/obj/item/bodypart/r_arm/robot/surplus(character)
				if(BODY_ZONE_L_LEG)
					new_limb = new/obj/item/bodypart/l_leg/robot/surplus(character)
				if(BODY_ZONE_R_LEG)
					new_limb = new/obj/item/bodypart/r_leg/robot/surplus(character)
			var/prosthetic_type = modified_limbs[modified_limb][2]
			if(prosthetic_type != "prosthetic") //lets just leave the old sprites as they are
				new_limb.icon = file("icons/mob/augmentation/cosmetic_prosthetic/[prosthetic_type].dmi")
			new_limb.replace_limb(character)
		qdel(old_part)
	apply_amputation_paralysis(character)

/// Ампутация в редакторе даёт очки квирков, поэтому пришитая в раунде конечность
/// не должна снова заработать. Вешаем несъёмный паралич (как у квирка "Парализованный"):
/// трейт живёт на мобе и переживает пересадку или замену конечности.
/datum/preferences/proc/apply_amputation_paralysis(mob/living/carbon/human/character)
	var/static/list/paralysis_traits = list(
		BODY_ZONE_L_ARM = TRAIT_PARALYSIS_L_ARM,
		BODY_ZONE_R_ARM = TRAIT_PARALYSIS_R_ARM,
		BODY_ZONE_L_LEG = TRAIT_PARALYSIS_L_LEG,
		BODY_ZONE_R_LEG = TRAIT_PARALYSIS_R_LEG,
	)
	for(var/zone in paralysis_traits)
		REMOVE_TRAIT(character, paralysis_traits[zone], "character_setup_amputation")
	// Желе отращивает конечности и за ампутацию очков не получает — паралич ей не нужен.
	if(!isjellyperson(character))
		for(var/zone in modified_limbs)
			if(modified_limbs[zone][1] != LOADOUT_LIMB_AMPUTATED)
				continue
			// Наге ноги в редакторе не ампутируют, поэтому и паралича на них быть не должно.
			if(HAS_TRAIT(character, TRAIT_NAGA_ANATOMY) && (zone == BODY_ZONE_L_LEG || zone == BODY_ZONE_R_LEG))
				continue
			var/trait = paralysis_traits[zone]
			if(!trait)
				continue
			ADD_TRAIT(character, trait, "character_setup_amputation")
	character.update_disabled_bodyparts()

/datum/preferences/proc/post_copy_to(mob/living/carbon/human/character)
	apply_combat_implant_permits(character)
	//if no legs, and not a paraplegic or a slime, give them a free wheelchair
	if(modified_limbs[BODY_ZONE_L_LEG] == LOADOUT_LIMB_AMPUTATED && modified_limbs[BODY_ZONE_R_LEG] == LOADOUT_LIMB_AMPUTATED && !character.has_quirk(/datum/quirk/paraplegic) && !isjellyperson(character))
		if(character.buckled)
			character.buckled.unbuckle_mob(character)
		var/turf/T = get_turf(character)
		var/obj/structure/chair/spawn_chair = locate() in T
		var/obj/vehicle/ridden/wheelchair/wheels = new(T)
		if(spawn_chair) // Makes spawning on the arrivals shuttle more consistent looking
			wheels.setDir(spawn_chair.dir)
		wheels.buckle_mob(character)

/datum/preferences/proc/get_default_name(name_id)
	switch(name_id)
		if("human")
			return random_unique_name()
		if("ai")
			return pick(GLOB.ai_names)
		if("cyborg")
			return DEFAULT_CYBORG_NAME
		if("clown")
			return pick(GLOB.clown_names)
		if("mime")
			return pick(GLOB.mime_names)
	return random_unique_name()

/datum/preferences/proc/get_default_speech_verb(value)
	return (value == GLOB.speech_verbs[1] || value == GLOB.speech_verbs_ru[1])

/// Подпись и подсказка поля «Особые имена» по-русски; идентификатор (human/...)
/// остаётся английским - по нему сохраняется само имя.
/datum/preferences/proc/get_custom_namedata(name_id)
	var/list/ru_namedata = GLOB.preferences_custom_names_ru[name_id]
	if(ru_namedata)
		return ru_namedata
	return GLOB.preferences_custom_names[name_id]

/datum/preferences/proc/get_filtered_holoform(filter_type)
	if(!custom_holoform_icon)
		return
	LAZYINITLIST(cached_holoform_icons)
	if(!cached_holoform_icons[filter_type])
		cached_holoform_icons[filter_type] = process_holoform_icon_filter(custom_holoform_icon, filter_type)
	return cached_holoform_icons[filter_type]

/// Resets the client's keybindings. Asks them for which
/datum/preferences/proc/force_reset_keybindings()
	var/choice = tgui_alert(parent.mob, "Базовые назначения клавиш требуют сброса; эмоции сохранятся. Выберите раскладку.", "Сброс клавиш", list("Горячие клавиши", "Классика"))
	if(QDELETED(src) || !parent)
		return
	hotkeys = (choice != "Классика")
	force_reset_keybindings_direct(hotkeys)

/// Does the actual reset
/datum/preferences/proc/force_reset_keybindings_direct(hotkeys = TRUE)
	var/list/oldkeys = key_bindings
	key_bindings = (hotkeys) ? deepCopyList(GLOB.hotkey_keybinding_list_by_key) : deepCopyList(GLOB.classic_keybinding_list_by_key)

	for(var/key in oldkeys)
		if(!key_bindings[key])
			key_bindings[key] = oldkeys[key]
	parent?.ensure_keys_set(src)

/datum/preferences/proc/is_loadout_slot_available(slot)
	return TRUE // No category limits - loadout points handle balance

// BLUEMOON ADD START - выбор вещей из лодаута как семейной реликвии
///Searching for loadout item which `property` ([LOADOUT_ITEM], [LOADOUT_COLOR], etc) equals to `value`; returns this items, or FALSE if no gear matched conditions
/datum/preferences/proc/find_gear_with_property(save_slot, property, value)
	var/list/gear_list = loadout_data["SAVE_[save_slot]"]
	for(var/loadout_gear in gear_list)
		if(islist(loadout_gear) && loadout_gear[property] == value)
			return loadout_gear
	return FALSE

/datum/preferences/proc/has_loadout_gear(save_slot, gear_type)
	var/list/gear_list = loadout_data["SAVE_[save_slot]"]
	for(var/loadout_gear in gear_list)
		if(islist(loadout_gear) && loadout_gear[LOADOUT_ITEM] == gear_type)
			return loadout_gear
	return FALSE

/datum/preferences/proc/remove_gear_from_loadout(save_slot, gear_type)
	var/find_gear = has_loadout_gear(save_slot, gear_type)
	if(find_gear)
		loadout_data["SAVE_[save_slot]"] -= list(find_gear)

/datum/preferences/proc/can_use_unlockable(datum/gear/unlockable/unlockable_gear)
	if(unlockable_loadout_data[unlockable_gear.progress_key] >= unlockable_gear.progress_required)
		return TRUE
	return FALSE

/**
 * Get the given client's chat toggle prefs.
 *
 * Getter function for prefs.chat_toggles which guards against null client and null prefs.
 * The client object is fickle and can go null at times, so use this instead of directly accessing the var
 * if you want to ensure no runtimes.
 *
 * returns client.prefs.chat_toggles or FALSE if something went wrong.
 *
 * Arguments:
 * * client/prefs_holder - the client to get the chat_toggles pref from.
 */
/proc/get_chat_toggles(client/prefs_holder)
	if(!prefs_holder)
		return FALSE
	if(prefs_holder && !prefs_holder?.prefs)
		stack_trace("[prefs_holder?.mob] ([prefs_holder?.ckey]) had null prefs, which shouldn't be possible!")
		return FALSE

	return prefs_holder?.prefs.chat_toggles

/datum/preferences/proc/toggle_language(lang)
	if(lang in language)
		language -= lang
		return TRUE
	else if(check_language_maxhit())
		if(CONFIG_GET(number/max_languages) == 1)
			tgui_alert(usr, "You can only have 1 additional language!", timeout = 5 SECONDS)
		else
			tgui_alert(usr, "You can only have up to [CONFIG_GET(number/max_languages)] additional languages!", timeout = 5 SECONDS)
		return FALSE
	else
		language += lang
		return TRUE

/datum/preferences/proc/check_language_maxhit()
	if(CONFIG_GET(number/max_languages) == -1)
		return FALSE
	else if(language.len >= CONFIG_GET(number/max_languages))
		return TRUE

#define ACTION_HEADSHOT_LINK_NOOP 0
#define ACTION_HEADSHOT_LINK_REMOVE -1
#define HEADSHOT_LINK_MAX_LENGTH 400

/datum/preferences/vv_edit_var(var_name, var_value, massedit)
	if(var_name == NAMEOF(src, metadollar_minute_pool) || var_name == NAMEOF(src, metadollar_pending_items))
		if(usr)
			to_chat(usr, span_warning("Метадоллары нельзя менять через VV. Используйте команду TGS <b>metadollars</b> (add / remove / set)."))
		var/path_display = path || "no path"
		log_admin("Metadollars: VV edit of [var_name] blocked for prefs [path_display] by [key_name(usr)].")
		return FALSE
	return ..()

/**
 * Валидация ссылки на фото для TGUI-меню: ввод идёт полем в окне,
 * здесь остаётся только проверка формата и длины.
 */
/datum/preferences/proc/validate_headshot_link(user, usr_input)
	if (length(usr_input) > HEADSHOT_LINK_MAX_LENGTH)
		to_chat(user, span_warning("The link is too long! Max length: [HEADSHOT_LINK_MAX_LENGTH] characters!"))
		return ACTION_HEADSHOT_LINK_NOOP

	var/link = sanitize_headshot_link(usr_input)
	if(!link)
		to_chat(user, span_warning("The link must be a direct http(s):// image/video URL ending with .png, .jpg, .jpeg, .gif, .webm, or .mp4!"))
		return ACTION_HEADSHOT_LINK_NOOP
	return link

/// Ссылка в том виде, в каком её сохраняет редактор, или null, если редактор бы её не принял.
/proc/sanitize_headshot_link(link)
	var/static/link_regex = regex("^https?://.*\\.(jpg|png|jpeg|gif|webm|mp4)(\[?#].*)?$", "i")
	if(!istext(link) || length(link) > HEADSHOT_LINK_MAX_LENGTH || !findtext(link, link_regex))
		return null
	var/static/list/repl_chars = list("\n"="#","\t"="#","'"="","\""=""," "="")
	return sanitize(link, repl_chars)

/proc/headshot_preview_html(link, width = 140, height = 140)
	if(!link)
		return ""
	var/static/video_regex = regex("\\.(webm|mp4)(\[?#]|$)", "i")
	if(findtext(link, video_regex))
		return "<video src='[link]' autoplay loop muted playsinline style='border: 1px solid black; object-fit: contain;' width='[width]' height='[height]'></video>"
	return "<img src='[link]' referrerpolicy='no-referrer' style='border: 1px solid black; object-fit: contain;' width='[width]' height='[height]'>"

/datum/preferences/proc/mob_size_name_to_num(body_weight_name)
	switch(body_weight_name)
		if(NAME_WEIGHT_LIGHT)
			return MOB_WEIGHT_LIGHT
		if(NAME_WEIGHT_NORMAL)
			return MOB_WEIGHT_NORMAL
		if(NAME_WEIGHT_HEAVY)
			return MOB_WEIGHT_HEAVY
		if(NAME_WEIGHT_HEAVY_SUPER)
			return MOB_WEIGHT_HEAVY_SUPER
		else
			return MOB_WEIGHT_NORMAL

/datum/preferences/proc/mob_size_name_to_quirk_cost(body_weight_name)
	switch(body_weight_name)
		if(NAME_WEIGHT_HEAVY)
			return 1
		if(NAME_WEIGHT_HEAVY_SUPER)
			return 2
		else
			return 0

/**
 * Возвращает копию списка "имя -> аксессуар" без аксессуаров, недоступных для user_key.
 * Значения, не являющиеся аксессуарами, и элементы обычных (не ассоциативных) списков остаются как есть.
 */
/datum/preferences/proc/filter_accessories_by_ckey(list/accessories, user_key)
	. = list()
	for(var/name in accessories)
		var/value = accessories[name]
		if(istype(value, /datum/sprite_accessory))
			var/datum/sprite_accessory/accessory = value
			if(!accessory.is_allowed_for(user_key))
				continue
		if(isnull(value))
			. += name
		else
			.[name] = value

#undef HEADSHOT_LINK_MAX_LENGTH
#undef ACTION_HEADSHOT_LINK_NOOP
#undef ACTION_HEADSHOT_LINK_REMOVE
