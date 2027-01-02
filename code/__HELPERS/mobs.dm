/proc/random_blood_type()
	return pick(4;"O-", 36;"O+", 3;"A-", 28;"A+", 1;"B-", 20;"B+", 1;"AB-", 5;"AB+")

/proc/random_eye_color()
	switch(pick(20;"brown",20;"hazel",20;"grey",15;"blue",15;"green",1;"amber",1;"albino"))
		if("brown")
			return "630"
		if("hazel")
			return "542"
		if("grey")
			return pick("666","777","888","999","aaa","bbb","ccc")
		if("blue")
			return "36c"
		if("green")
			return "060"
		if("amber")
			return "fc0"
		if("albino")
			return pick("c","d","e","f") + pick("0","1","2","3","4","5","6","7","8","9") + pick("0","1","2","3","4","5","6","7","8","9")
		else
			return "000"

/proc/random_underwear(gender)
	if(!GLOB.underwear_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/underwear/bottom, GLOB.underwear_list, GLOB.underwear_m, GLOB.underwear_f)
	switch(gender)
		if(MALE)
			return pick(GLOB.underwear_m)
		if(FEMALE)
			return pick(GLOB.underwear_f)
		else
			return pick(GLOB.underwear_list)

/proc/random_undershirt(gender)
	if(!GLOB.undershirt_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/underwear/top, GLOB.undershirt_list, GLOB.undershirt_m, GLOB.undershirt_f)
	switch(gender)
		if(MALE)
			return pick(GLOB.undershirt_m)
		if(FEMALE)
			return pick(GLOB.undershirt_f)
		else
			return pick(GLOB.undershirt_list)

/proc/random_socks()
	if(!GLOB.socks_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/underwear/socks, GLOB.socks_list)
	return pick(GLOB.socks_list)

/// Случайный аксессуар без белого списка ckey: случайный облик не выдаёт чужие личные варианты.
/proc/pick_public_accessory(list/accessories)
	var/static/list/public_names = list()
	var/static/list/source_lengths = list()
	var/cache_key = REF(accessories)
	var/list/candidates = public_names[cache_key]
	if(!candidates || source_lengths[cache_key] != length(accessories))
		candidates = list()
		for(var/name in accessories)
			var/datum/sprite_accessory/accessory = accessories[name]
			if(istype(accessory) && length(accessory.ckeys_allowed))
				continue
			candidates += name
		public_names[cache_key] = candidates
		source_lengths[cache_key] = length(accessories)
	return length(candidates) ? pick(candidates) : "None"

/proc/random_features(intendedspecies, intended_gender)
	if(!GLOB.tails_list_lizard.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/tails/lizard, GLOB.tails_list_lizard)
	if(!GLOB.snouts_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/snouts, GLOB.snouts_list)
	if(!GLOB.horns_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/horns, GLOB.horns_list)
	if(!GLOB.ears_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/ears, GLOB.ears_list)
	if(!GLOB.frills_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/frills, GLOB.frills_list)
	if(!GLOB.spines_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/spines, GLOB.spines_list)
	if(!GLOB.legs_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/legs, GLOB.legs_list)
	if(!GLOB.wings_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/wings, GLOB.wings_list)
	if(!GLOB.deco_wings_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/deco_wings, GLOB.deco_wings_list)
	if(!GLOB.insect_wings_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/insect_wings, GLOB.insect_wings_list)
	if(!GLOB.insect_fluffs_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/insect_fluff, GLOB.insect_fluffs_list)
	if(!GLOB.insect_markings_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/insect_markings, GLOB.insect_markings_list)
	if(!GLOB.arachnid_legs_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/arachnid_legs, GLOB.arachnid_legs_list)
	if(!GLOB.arachnid_spinneret_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/arachnid_spinneret, GLOB.arachnid_spinneret_list)
	if(!GLOB.arachnid_mandibles_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/arachnid_mandibles, GLOB.arachnid_mandibles_list)

	//CIT CHANGES - genitals and such
	if(!GLOB.cock_shapes_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/genitals/penis, GLOB.cock_shapes_list)
	if(!GLOB.balls_shapes_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/genitals/testicles, GLOB.balls_shapes_list)
	if(!GLOB.vagina_shapes_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/genitals/vagina, GLOB.vagina_shapes_list)
	if(!GLOB.breasts_shapes_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/genitals/breasts, GLOB.breasts_shapes_list)
	if(!GLOB.butt_shapes_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/genitals/butt, GLOB.butt_shapes_list)
	if(!GLOB.belly_shapes_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/genitals/belly, GLOB.belly_shapes_list)
	if(!GLOB.anus_shapes_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/genitals/anus, GLOB.anus_shapes_list)
	if(!GLOB.ipc_screens_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/screen, GLOB.ipc_screens_list)
	if(!GLOB.ipc_antennas_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/antenna, GLOB.ipc_antennas_list)
	if(!GLOB.mam_body_markings_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/mam_body_markings, GLOB.mam_body_markings_list)
	if(!GLOB.mam_tails_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/tails/mam_tails, GLOB.mam_tails_list)
	if(!GLOB.mam_ears_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/ears/mam_ears, GLOB.mam_ears_list)
	if(!GLOB.mam_snouts_list.len)
		init_sprite_accessory_subtypes(/datum/sprite_accessory/snouts/mam_snouts, GLOB.mam_snouts_list)

	//snowflake check so people's ckey features don't get randomly put on unmonkeys/spawns
	var/list/snowflake_mam_tails_list = list()
	for(var/mtpath in GLOB.mam_tails_list)
		var/datum/sprite_accessory/tails/mam_tails/instance = GLOB.mam_tails_list[mtpath]
		if(istype(instance, /datum/sprite_accessory))
			var/datum/sprite_accessory/S = instance
			if(intendedspecies && S.recommended_species && !S.recommended_species.Find(intendedspecies))
				continue
			if(!S.ckeys_allowed)
				snowflake_mam_tails_list[S.name] = mtpath
	var/list/snowflake_ears_list = list()
	for(var/mepath in GLOB.mam_ears_list)
		var/datum/sprite_accessory/ears/mam_ears/instance = GLOB.mam_ears_list[mepath]
		if(istype(instance, /datum/sprite_accessory))
			var/datum/sprite_accessory/S = instance
			if(intendedspecies && S.recommended_species && !S.recommended_species.Find(intendedspecies))
				continue
			if(!S.ckeys_allowed)
				snowflake_ears_list[S.name] = mepath
	var/list/snowflake_mam_snouts_list = list()
	for(var/mspath in GLOB.mam_snouts_list)
		var/datum/sprite_accessory/snouts/mam_snouts/instance = GLOB.mam_snouts_list[mspath]
		if(istype(instance, /datum/sprite_accessory))
			var/datum/sprite_accessory/S = instance
			if(intendedspecies && S.recommended_species && !S.recommended_species.Find(intendedspecies))
				continue
			if(!S.ckeys_allowed)
				snowflake_mam_snouts_list[S.name] = mspath
	var/list/snowflake_ipc_antenna_list = list()
	for(var/mspath in GLOB.ipc_antennas_list)
		var/datum/sprite_accessory/snouts/mam_snouts/instance = GLOB.ipc_antennas_list[mspath]
		if(istype(instance, /datum/sprite_accessory))
			var/datum/sprite_accessory/S = instance
			if(intendedspecies && S.recommended_species && !S.recommended_species.Find(intendedspecies))
				continue
			if(!S.ckeys_allowed)
				snowflake_ipc_antenna_list[S.name] = mspath
	var/color1 = random_color()
	var/color2 = random_color()
	var/color3 = random_color()

	var/body_model = MALE
	switch(intended_gender)
		if(MALE, FEMALE)
			body_model = intended_gender
		if(PLURAL)
			body_model = pick(MALE,FEMALE)

	return(list(
		"mcolor"			= color1,
		"mcolor2"			= color2,
		"mcolor3"			= color3,
		"tail_lizard"		= pick_public_accessory(GLOB.tails_list_lizard),
		"wings"				= "None",
		"wings_color"		= "FFF",
		"deco_wings"		= "None",
		"snout"				= pick_public_accessory(GLOB.snouts_list),
		"horns"				= "None",
		"horns_color"		= "85615a",
		"ears"				= "None",
		"frills"			= pick_public_accessory(GLOB.frills_list),
		"spines"			= pick_public_accessory(GLOB.spines_list),
		"legs"				= "Plantigrade",
		"caps"				= pick_public_accessory(GLOB.caps_list),
		"insect_wings"		= pick_public_accessory(GLOB.insect_wings_list),
		"insect_fluff"		= "None",
		"insect_markings"	= pick_public_accessory(GLOB.insect_markings_list),
		"arachnid_legs"		= pick_public_accessory(GLOB.arachnid_legs_list),
		"arachnid_spinneret"	= pick_public_accessory(GLOB.arachnid_spinneret_list),
		"arachnid_mandibles"	= pick_public_accessory(GLOB.arachnid_mandibles_list),
		"taur"				= "None",
		"mam_body_markings" = list(),
		"allow_emissives" = FALSE,
		"emissive_parts" = list(),
		"mam_ears" 			= length(snowflake_ears_list) ? pick(snowflake_ears_list) : "None",
		"mam_snouts"		= length(snowflake_mam_snouts_list) ? pick(snowflake_mam_snouts_list) : "None",
		"mam_tail"			= (intendedspecies in list(SPECIES_HUMAN, SPECIES_VAMPIRE_WEAK)) ? "None" : (length(snowflake_mam_tails_list) ? pick(snowflake_mam_tails_list) : "None"),
		"mam_tail_animated" = "None",
		"xenodorsal"		= "None",
		"xenohead"			= "None",
		"xenotail"			= "Xenomorph Tail",
		"hardsuit_with_tail" = FALSE,
		"genitals_use_skintone"	= FALSE,
		"has_cock"			= FALSE,
		"cock_shape"		= pick_public_accessory(GLOB.cock_shapes_list),
		"cock_length"		= COCK_SIZE_DEF,
		"cock_diameter_ratio"	= COCK_DIAMETER_RATIO_DEF,
		"cock_dynamic_size"	= FALSE,
		"cock_sprite_size"	= COCK_SPRITE_SIZE_AUTO,
		"cock_flaccid_sprite_size" = COCK_SPRITE_SIZE_AUTO,
		"cock_erect_sprite_size" = COCK_SPRITE_SIZE_AUTO,
		"cock_flaccid_length"	= COCK_SIZE_DEF,
		"cock_flaccid_width"	= COCK_SIZE_DEF * COCK_DIAMETER_RATIO_DEF,
		"cock_erect_length"	= COCK_SIZE_DEF,
		"cock_erect_width"	= COCK_SIZE_DEF * COCK_DIAMETER_RATIO_DEF,
		"cock_color"		= pick("FFFFFF","7F7F7F", "7FFF7F", "7F7FFF", "FF7F7F", "7FFFFF", "FF7FFF", "FFFF7F"),
		"cock_taur"			= FALSE,
		"has_balls" 		= FALSE,
		"balls_color" 		= pick("FFFFFF","7F7F7F", "7FFF7F", "7F7FFF", "FF7F7F", "7FFFFF", "FF7FFF", "FFFF7F"),
		"balls_size"		= BALLS_SIZE_DEF,
		"balls_shape"		= DEF_BALLS_SHAPE,
		"balls_cum_rate"	= CUM_RATE,
		"balls_cum_mult"	= CUM_RATE_MULT,
		"balls_efficiency"	= CUM_EFFICIENCY,
		"has_breasts" 		= FALSE,
		"breasts_color" 	= pick("FFFFFF","7F7F7F", "7FFF7F", "7F7FFF", "FF7F7F", "7FFFFF", "FF7FFF", "FFFF7F"),
		"breasts_size" 		= pick(CONFIG_GET(keyed_list/breasts_cups_prefs)),
		"breasts_shape"		= DEF_BREASTS_SHAPE,
		"breasts_producing" = FALSE,
		"has_vag"			= FALSE,
		"vag_shape"			= pick_public_accessory(GLOB.vagina_shapes_list),
		"vag_color"			= pick("FFFFFF","7F7F7F", "7FFF7F", "7F7FFF", "FF7F7F", "7FFFFF", "FF7FFF", "FFFF7F"),
		"has_womb"			= FALSE,
		"has_butt"			= FALSE,
		"butt_size"			= BUTT_SIZE_DEF,
		"butt_color"		= pick("FFFFFF","7F7F7F", "7FFF7F", "7F7FFF", "FF7F7F", "7FFFFF", "FF7FFF", "FFFF7F"),
		//Hyper's belly stuff
		"has_belly" 		= FALSE,
		"belly_size"		= 1,
		"belly_color" 		= pick("FFFFFF","7F7F7F", "7FFF7F", "7F7FFF", "FF7F7F", "7FFFFF", "FF7FFF", "FFFF7F"),
		//Hyper's belly stuff

		//SPLURT's anus stuff
		"has_anus"			= FALSE,
		"anus_color"		= pick("FFFFFF","7F7F7F", "7FFF7F", "7F7FFF", "FF7F7F", "7FFFFF", "FF7FFF", "FFFF7F"),
		"anus_shape"		= DEF_ANUS_SHAPE,
		//SPLURT's anus stuff

		"balls_visibility"	= GEN_VISIBLE_NO_UNDIES,
		"breasts_visibility"= GEN_VISIBLE_NO_UNDIES,
		"cock_visibility"	= GEN_VISIBLE_NO_UNDIES,
		"vag_visibility"	= GEN_VISIBLE_NO_UNDIES,
		"butt_visibility"	= GEN_VISIBLE_NO_UNDIES,
		"belly_visibility"	= GEN_VISIBLE_NO_UNDIES,
		"anus_visibility" 	= GEN_VISIBLE_NO_UNDIES,

		"breasts_accessible" = FALSE,
		"cock_accessible" = FALSE,
		"balls_accessible" = FALSE,
		"vag_accessible" = FALSE,
		"butt_accessible" = FALSE,
		"anus_accessible" = FALSE,

		"cock_stuffing" = FALSE,
		"balls_stuffing" = FALSE,
		"vag_stuffing" = FALSE,
		"breasts_stuffing" = FALSE,
		"butt_stuffing" = FALSE,
		"belly_stuffing" = FALSE,
		"anus_stuffing" = FALSE,
		"inert_eggs" = FALSE,
		//SPLURT's custom fluids
		"balls_fluid"		= /datum/reagent/consumable/semen,
		"womb_fluid"		= /datum/reagent/consumable/semen/femcum,
		"breasts_fluid"		= /datum/reagent/consumable/milk,

		"breasts_accessible" = FALSE,
		"cock_accessible" = FALSE,
		"balls_accessible" = FALSE,
		"vag_accessible" = FALSE,
		"butt_accessible" = FALSE,
		"anus_accessible" = FALSE,
		"belly_accessible" = FALSE,

		"ipc_screen"		= length(snowflake_ipc_antenna_list) ? pick(snowflake_ipc_antenna_list) : "None",
		"ipc_antenna"		= "None",
		"flavor_text"		= "",
		"silicon_flavor_text"		= "",
		"naked_flavor_text" = "", //SPLURT edit
		"custom_deathgasp" = "застывает и падает без сил, глаза мертвы и безжизненны...", // BLUEMOON ADD - пользовательский эмоут смерти
		"custom_species_lore" = "",
		"headshot_links" = list(),
		"headshot_naked_links" = list(),
		"auto_borg_headshot" = TRUE,
		"meat_type"			= "Mammalian",
		"body_model"		= body_model,
		"body_size"			= RESIZE_DEFAULT_SIZE,
		"character_height"	= CHARACTER_HEIGHT_AVERAGE,
		"fuzzy"             = FALSE
		))

/proc/random_hair_style(gender)
	switch(gender)
		if(MALE)
			return pick(GLOB.hair_styles_male_list)
		if(FEMALE)
			return pick(GLOB.hair_styles_female_list)
		else
			return pick(GLOB.hair_styles_list)

/proc/random_facial_hair_style(gender, species_id) // Bluemoon EDIT
	var/list/styles
	switch(gender)
		if(MALE)
			styles = GLOB.facial_hair_styles_male_list
		if(FEMALE)
			styles = GLOB.facial_hair_styles_female_list
		else
			styles = GLOB.facial_hair_styles_list
	var/list/available_styles = filter_facial_hair_by_species(styles, species_id)
	return length(available_styles) ? pick(available_styles) : "Shaved"

/proc/random_unique_name(gender, attempts_to_find_unique_name=10)
	for(var/i in 1 to attempts_to_find_unique_name)
		if(gender==FEMALE)
			. = capitalize(pick(GLOB.first_names_female)) + " " + capitalize(pick(GLOB.last_names))
		else
			. = capitalize(pick(GLOB.first_names_male)) + " " + capitalize(pick(GLOB.last_names))

		if(!findname(.))
			break

/proc/random_unique_lizard_name(gender, attempts_to_find_unique_name=10)
	for(var/i in 1 to attempts_to_find_unique_name)
		. = capitalize(lizard_name(gender))

		if(!findname(.))
			break

/proc/random_unique_plasmaman_name(attempts_to_find_unique_name=10)
	for(var/i in 1 to attempts_to_find_unique_name)
		. = capitalize(plasmaman_name())

		if(!findname(.))
			break

/proc/random_unique_ethereal_name(attempts_to_find_unique_name=10)
	for(var/i in 1 to attempts_to_find_unique_name)
		. = capitalize(ethereal_name())

		if(!findname(.))
			break

/proc/random_unique_moth_name(attempts_to_find_unique_name=10)
	for(var/i in 1 to attempts_to_find_unique_name)
		. = capitalize(pick(GLOB.moth_first)) + " " + capitalize(pick(GLOB.moth_last))

		if(!findname(.))
			break

/proc/random_unique_arachnid_name(attempts_to_find_unique_name=10)
	for(var/i in 1 to attempts_to_find_unique_name)
		. = capitalize(pick(GLOB.arachnid_first)) + " " + capitalize(pick(GLOB.arachnid_last))

		if(!findname(.))
			break

#define SKINTONE2HEX(skin_tone) GLOB.skin_tones[skin_tone] || skin_tone

/proc/random_skin_tone()
	return pick(GLOB.skin_tones - GLOB.nonstandard_skin_tones)

//ordered by amount of tan. Keep the nonstandard skin tones last.
GLOBAL_LIST_INIT(skin_tones, list(
	"albino" = "#fff4e6",
	"caucasian1" = "#ffe0d1",
	"caucasian2" = "#fcccb3",
	"caucasian3" = "#e8b59b",
	"latino" = "#d9ae96",
	"mediterranean" = "#c79b8b",
	"asian1" = "#ffdeb3",
	"asian2" = "#e3ba84",
	"arab" = "#c4915e",
	"indian" = "#b87840",
	"african1" = "#754523",
	"african2" = "#471c18",
	"orange" = "#ffc905" //Spray tan overdose.
	))

GLOBAL_LIST_INIT(nonstandard_skin_tones, list("orange"))

GLOBAL_LIST_EMPTY(species_list)

GLOBAL_LIST_EMPTY(species_datums)

/proc/age2agedescription(age)
	switch(age)
		if(0 to 1)
			return "infant"
		if(1 to 3)
			return "toddler"
		if(3 to 13)
			return "child"
		if(13 to 19)
			return "teenager"
		if(19 to 30)
			return "young adult"
		if(30 to 45)
			return "adult"
		if(45 to 60)
			return "middle-aged"
		if(60 to 70)
			return "aging"
		if(70 to INFINITY)
			return "elderly"
		else
			return "unknown"

/proc/is_species(A, species_datum)
	. = FALSE
	if(ishuman(A))
		var/mob/living/carbon/human/H = A
		if(H.dna && istype(H.dna.species, species_datum))
			. = TRUE

/proc/ismasculine(A)
	. = FALSE
	if(iscarbon(A))
		var/mob/living/carbon/C = A
		if(C.dna.features["body_model"] == MALE)
			. = TRUE

/proc/isfeminine(A)
	. = FALSE
	if(iscarbon(A))
		var/mob/living/carbon/C = A
		if(C.dna.features["body_model"] == FEMALE)
			. = TRUE

/proc/spawn_atom_to_turf(spawn_type, target, amount, admin_spawn=FALSE, list/extra_args)
	var/turf/T = get_turf(target)
	if(!T)
		CRASH("attempt to spawn atom type: [spawn_type] in nullspace")

	var/list/new_args = list(T)
	if(extra_args)
		new_args += extra_args

	for(var/j in 1 to amount)
		var/atom/X = new spawn_type(arglist(new_args))
		if (admin_spawn)
			X.flags_1 |= ADMIN_SPAWNED_1

/proc/spawn_and_random_walk(spawn_type, target, amount, walk_chance=100, max_walk=3, always_max_walk=FALSE, admin_spawn=FALSE)
	var/turf/T = get_turf(target)
	var/step_count = 0
	if(!T)
		CRASH("attempt to spawn atom type: [spawn_type] in nullspace")

	for(var/j in 1 to amount)
		var/atom/movable/X = new spawn_type(T)
		if (admin_spawn)
			X.flags_1 |= ADMIN_SPAWNED_1

		if(always_max_walk || prob(walk_chance))
			if(always_max_walk)
				step_count = max_walk
			else
				step_count = rand(1, max_walk)

			for(var/i in 1 to step_count)
				step(X, pick(NORTH, SOUTH, EAST, WEST))

// Displays a message in deadchat, sent by source. source is not linkified, message is, to avoid stuff like character names to be linkified.
// Automatically gives the class deadsay to the whole message (message + source)
/proc/deadchat_broadcast(message, source=null, mob/follow_target=null, turf/turf_target=null, speaker_key=null, message_type=DEADCHAT_REGULAR, admin_only=FALSE, runechat_message=null)
	message = span_deadsay("[source][span_linkify(message)]")
#ifdef UNIT_TESTS
	if(GLOB.unit_test_deadchat_messages)
		GLOB.unit_test_deadchat_messages += message
#endif

	var/atom/training_source
	if(length(GLOB.antag_training_z) && !speaker_key && !isobserver(follow_target))
		if(is_antag_training_atom(follow_target))
			training_source = follow_target
		else if(is_antag_training_atom(turf_target))
			training_source = turf_target

	// Рунчат дедчата доступен только соседним призракам; обычные фильтры получателей применяются ниже.
	var/list/runechat_viewers
	if(runechat_message && isobserver(follow_target))
		runechat_viewers = get_hearers_in_view(DEFAULT_MESSAGE_RANGE, follow_target, SPATIAL_GRID_CONTENTS_TYPE_CLIENTS, include_relays = FALSE)

	for(var/mob/M in GLOB.player_list)
		var/chat_toggles = TOGGLES_DEFAULT_CHAT
		var/toggles = TOGGLES_DEFAULT
		var/list/ignoring
		if(M.client?.prefs)
			var/datum/preferences/prefs = M.client?.prefs
			chat_toggles = prefs.chat_toggles
			toggles = prefs.toggles
			ignoring = prefs.ignoring
		if(admin_only)
			if (!M.client?.holder)
				return
			else
				message += span_deadsay(" (This is viewable to admins only).")
		var/override = FALSE
		if(M.client?.holder && (chat_toggles & CHAT_DEAD))
			override = TRUE
		if(HAS_TRAIT(M, TRAIT_SIXTHSENSE))
			override = TRUE
		if(CONFIG_GET(flag/reveal_everything))
			if(SSticker.current_state == GAME_STATE_FINISHED)
				override = TRUE
		if(isnewplayer(M) && !override)
			continue
		if(M.stat != DEAD && !override)
			continue
		if(speaker_key && (speaker_key in ignoring))
			continue
		if(training_source && !antag_training_observer_hears(M, training_source))
			continue

		switch(message_type)
			if(DEADCHAT_DEATHRATTLE)
				if(toggles & DISABLE_DEATHRATTLE)
					continue
			if(DEADCHAT_ARRIVALRATTLE)
				if(toggles & DISABLE_ARRIVALRATTLE)
					continue

		if(isobserver(M))
			if(M.client?.prefs?.chat_on_map && LAZYFIND(runechat_viewers, M) && follow_target.invisibility <= M.see_invisible)
				M.create_chat_message(follow_target, raw_message = runechat_message, spans = list("deadsay"))
			var/rendered_message = message

			if(follow_target)
				var/F
				if(turf_target)
					F = FOLLOW_OR_TURF_LINK(M, follow_target, turf_target)
				else
					F = FOLLOW_LINK(M, follow_target)
				rendered_message = "[F] [message]"
			else if(turf_target)
				var/turf_link = TURF_LINK(M, turf_target)
				rendered_message = "[turf_link] [message]"

			to_chat(M, rendered_message, avoid_highlighting = speaker_key == M.key)
		else
			to_chat(M, message, avoid_highlighting = speaker_key == M.key)

//Used in chemical_mob_spawn. Generates a random mob based on a given gold_core_spawnable value.
/proc/create_random_mob(spawn_location, mob_class = HOSTILE_SPAWN)
	var/static/list/mob_spawn_meancritters = list() // list of possible hostile mobs
	var/static/list/mob_spawn_nicecritters = list() // and possible friendly mobs

	if(mob_spawn_meancritters.len <= 0 || mob_spawn_nicecritters.len <= 0)
		for(var/T in typesof(/mob/living/simple_animal))
			var/mob/living/simple_animal/SA = T
			switch(initial(SA.gold_core_spawnable))
				if(HOSTILE_SPAWN)
					mob_spawn_meancritters += T
				if(FRIENDLY_SPAWN)
					mob_spawn_nicecritters += T

	var/chosen
	if(mob_class == FRIENDLY_SPAWN)
		chosen = pick(mob_spawn_nicecritters)
	else
		chosen = pick(mob_spawn_meancritters)
	var/mob/living/simple_animal/C = new chosen(spawn_location)
	return C

/proc/passtable_on(target, source)
	var/mob/living/L = target
	if(!HAS_TRAIT(L, TRAIT_PASSTABLE) && L.pass_flags & PASSTABLE)
		ADD_TRAIT(L, TRAIT_PASSTABLE, INNATE_TRAIT)
	ADD_TRAIT(L, TRAIT_PASSTABLE, source)
	L.pass_flags |= PASSTABLE

/proc/passtable_off(target, source)
	var/mob/living/L = target
	REMOVE_TRAIT(L, TRAIT_PASSTABLE, source)
	if(!HAS_TRAIT(L, TRAIT_PASSTABLE))
		L.pass_flags &= ~PASSTABLE

/proc/dance_rotate(atom/movable/AM, datum/callback/callperrotate, set_original_dir=FALSE)
	set waitfor = FALSE
	var/originaldir = AM.dir
	for(var/i in list(NORTH,SOUTH,EAST,WEST,EAST,SOUTH,NORTH,SOUTH,EAST,WEST,EAST,SOUTH))
		if(!AM)
			return
		AM.setDir(i)
		callperrotate?.Invoke()
		sleep(1)
	if(set_original_dir)
		AM.setDir(originaldir)

/// Gets the client of the mob, allowing for mocking of the client.
/// You only need to use this if you know you're going to be mocking clients somewhere else.
#define GET_CLIENT(mob) (##mob.client || ##mob.mock_client)

#define IS_IN_STASIS(mob) (mob.has_status_effect(/datum/status_effect/grouped/stasis))

#define IS_BOLA_ENSNARED(mob) (mob.has_status_effect(/datum/status_effect/bola_snared))
#define IS_BEARTRAP_ENSNARED(mob) (mob.has_status_effect(/datum/status_effect/beartrap_ensnared))

/proc/set_criminal_status(mob/living/user, datum/data/record/target_records , criminal_status, comment, user_rank, list/authcard_access = list(), user_name)
	if(target_records.locked_security_reason)
		if(user)
			to_chat(user, span_warning("Статус ареста заблокирован. Причина: [target_records.locked_security_reason]"))
		return FALSE
	var/status = criminal_status
	var/old_status = target_records.fields["criminal"] // BLUEMOON ADD - логгирование
	var/their_name = target_records.fields["name"]
	var/their_rank = target_records.fields["rank"]
	var/display_target = html_encode(html_decode("[their_rank] [their_name]"))
	var/display_comment = html_encode(comment)
	switch(criminal_status)
		if("arrest", SEC_RECORD_STATUS_ARREST)
			status = SEC_RECORD_STATUS_ARREST
		if("none", SEC_RECORD_STATUS_NONE)
			status = SEC_RECORD_STATUS_NONE
		if("execute", SEC_RECORD_STATUS_EXECUTE)
			if((ACCESS_LAWYER in authcard_access) || (ACCESS_ARMORY in authcard_access))
				status = SEC_RECORD_STATUS_EXECUTE
				message_admins("[ADMIN_FULLMONTY(usr)] разрешил статус <span class='warning'>EXECUTION</span> для [display_target]. Причина: [display_comment]")
				usr.investigate_log("[key_name(usr)] разрешил статус EXECUTION для [their_rank] [their_name]. Причина: [comment]", INVESTIGATE_RECORDS)
			else
				return FALSE
		if("search", SEC_RECORD_STATUS_SEARCH)
			status = SEC_RECORD_STATUS_SEARCH
		if("monitor", SEC_RECORD_STATUS_MONITOR)
			status = SEC_RECORD_STATUS_MONITOR
		if("demote", SEC_RECORD_STATUS_DEMOTE)
			message_admins("[ADMIN_FULLMONTY(usr)] установил статус <span class='warning'>DEMOTE</span> для [display_target]. Причина: [display_comment]")
			usr.investigate_log("[key_name(usr)] установил статус DEMOTE для [their_rank] [their_name]. Причина: [comment]", INVESTIGATE_RECORDS)
			status = SEC_RECORD_STATUS_DEMOTE
		if("incarcerated", SEC_RECORD_STATUS_INCARCERATED)
			status = SEC_RECORD_STATUS_INCARCERATED
		if("parolled", SEC_RECORD_STATUS_PAROLLED)
			status = SEC_RECORD_STATUS_PAROLLED
		if("released", SEC_RECORD_STATUS_RELEASED)
			status = SEC_RECORD_STATUS_RELEASED
		if("discharged", SEC_RECORD_STATUS_DISCHARGED)
			status = SEC_RECORD_STATUS_DISCHARGED
	target_records.set_security_status(status)
	// Атрибуция активности антагов для директора: объявление в розыск/на казнь означает,
	// что СБ уже занята этим персонажем. Ищем разум по имени записи - смена личности (агент-ID)
	// уводит от атрибуции, это приемлемая цена дешёвого поиска на редком ручном действии.
	if(status == SEC_RECORD_STATUS_ARREST || status == SEC_RECORD_STATUS_EXECUTE)
		for(var/datum/mind/wanted_mind as anything in SSticker.minds)
			if(wanted_mind.name == their_name)
				SSdirector.bump_antag_activity(wanted_mind, DIRECTOR_ACTIVITY_WANTED)
				break
	log_admin("[key_name_admin(user)] set secstatus of [their_rank] [their_name] to [status], comment: [comment]")
	var/author = user_name || user?.name
	var/display_author = html_encode(html_decode("[author] ([user_rank])"))
	target_records.fields["comments"] += "Статус [status] установлен [display_author] [GLOB.current_date_string] [STATION_TIME_TIMESTAMP("hh:mm:ss", world.time)]. Причина: [display_comment]"
	// BLUEMOON EDIT - логгирование
	GLOB.data_core.append_sec_logs(
		target_records.fields["id"],
		"%%GEN_AUTH%% изменил статус с [old_status] на [target_records.fields["criminal"]]. Причина: [display_comment]",
		author,
		user_rank
	)
	// BLUEMOON EDIT END
	update_all_mob_security_hud()
	return TRUE

/proc/randomize_human(mob/living/carbon/human/H, soft = FALSE)
	if(!istype(H, /mob/living/carbon/human))
		return
	if(!soft)
		H.gender = pick(MALE, FEMALE)
		H.real_name = random_unique_name(H.gender)
		H.name = H.real_name
		H.underwear = random_underwear(H.gender)
		H.undie_color = random_short_color()
		H.undershirt = random_undershirt(H.gender)
		H.shirt_color = random_short_color()
		H.dna.blood_type = random_blood_type()
	H.dna.skin_tone_override = null
	H.skin_tone = random_skin_tone()
	H.hair_style = random_hair_style(H.gender)
	H.facial_hair_style = random_facial_hair_style(H.gender, H.dna?.species?.id) // Bluemoon EDIT
	H.hair_color = random_short_color()
	H.facial_hair_color = H.hair_color
	var/random_eye_color = random_eye_color()
	H.left_eye_color = random_eye_color
	H.right_eye_color = random_eye_color

	/*
	H.saved_underwear = H.underwear
	H.saved_undershirt = H.undershirt
	H.saved_socks = H.socks
	*/

	// Mutant randomizing, doesn't affect the mob appearance unless it's the specific mutant.
	H.dna.features["mcolor"] = sanitize_hexcolor(random_short_color(), 6)
	H.dna.features["mcolor2"] = sanitize_hexcolor(random_short_color(), 6)
	H.dna.features["mcolor3"] = sanitize_hexcolor(random_short_color(), 6)
	H.dna.features["tail_lizard"] = pick_public_accessory(GLOB.tails_list_lizard)
	H.dna.features["snout"] = pick_public_accessory(GLOB.snouts_list)
	H.dna.features["horns"] = pick_public_accessory(GLOB.horns_list)
	H.dna.features["frills"] = pick_public_accessory(GLOB.frills_list)
	H.dna.features["spines"] = pick_public_accessory(GLOB.spines_list)
	H.dna.features["insect_wings"] = pick_public_accessory(GLOB.insect_wings_list)
	H.dna.features["deco_wings"] = pick_public_accessory(GLOB.deco_wings_list)
	H.dna.features["insect_fluff"] = pick_public_accessory(GLOB.insect_fluffs_list)
	H.dna.features["arachnid_legs"] = pick_public_accessory(GLOB.arachnid_legs_list)
	H.dna.features["arachnid_spinneret"] = pick_public_accessory(GLOB.arachnid_spinneret_list)
	H.dna.features["arachnid_mandibles"] = pick_public_accessory(GLOB.arachnid_mandibles_list)
	H.dna.features["flavor_text"] = "" //Oh no.
	H.dna.features["body_model"] = H.gender

	H.set_bark(pick(GLOB.bark_random_list))
	H.vocal_pitch = BARK_PITCH_RAND(H.gender)
	H.vocal_pitch_range = BARK_VARIANCE_RAND

	SEND_SIGNAL(H, COMSIG_HUMAN_ON_RANDOMIZE)
	SEND_SIGNAL(H, COMSIG_HUMAN_BODY_FORM_CHANGED)

	H.update_body(TRUE)
	H.update_hair()
	H.update_body_parts()

// ==============================
// Описания каким органом ты трахаешь (BlueMoon Add)
// ==============================

/proc/get_penis_shape_desc(mob/living/carbon/human/H)
	var/obj/item/organ/genital/penis/P = H?.getorganslot(ORGAN_SLOT_PENIS)
	if(!P)
		if(H.has_strapon())
			//return "дилдо" т.к. дилдо не склоняется, заменяем на склоняемое слово
			return "страпон"
		else
			return "член"

	var/datum/sprite_accessory/S = GLOB.cock_shapes_list[P.shape]
	var/lowershape = lowertext(S?.icon_state || P.shape)

	switch(lowershape)
		if("penis", "human") return "член"
		if("knotted") return "узловатый член"
		if("flared") return "конический член"
		if("barbknot") return "узловатый шипованный член"
		if("tapered") return "утончённый член"
		if("tentacle") return "тентяклевидный член"
		if("taperedteshari") return "тешарьский член"
		if("taperedbarbed") return "утонченный шипованный член"
		if("thick", "nondescript") return "обрезанный член"
		// Если кто-то это будет трогать, придумайте что-то с окончаниями (автор не соизволил)
		// P.S. Ладно, я сам дописал, частично
		if("hemi") return "двойной член"
		if("hemiknot") return "двойной узловатый член"
		if("bhemiknot") return "двойной с узлами колючий член"
		if("pede_segmented") return "сегментированный член"
		if("pede_hemi") return "двойной сегментированный член"
		if("pede_knotted") return "узловатый сегментированный член"
		if("pede_barbed") return "шипованный сегментированный член"
		if("pede_ovipositor") return "яйцеклад"
		if("pede_hose") return "гофрированный член-трубка"

		else return "необычной формы член"

/// Прок проверяет наличие трейта, присваемого СИЛЬНЫМИ источниками невидимости. Это небольшой костыль, лучше делать контроллер с сравнением источников, как на TGMC.
/proc/check_strong_alpha_sources(mob/holder)
	// Мы должны проверять именно внешние источники, по типу костюма ниндзя
	if(HAS_TRAIT(holder, TRAIT_STRONG_INVISIBILITY))
		return TRUE
	return FALSE

/proc/check_weak_alpha_sources(mob/holder)
	if(HAS_TRAIT(holder, TRAIT_WEAK_INVISIBILITY))
		return TRUE
	return FALSE
