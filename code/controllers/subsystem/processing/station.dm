PROCESSING_SUBSYSTEM_DEF(station)
	name = "Station"
	init_order = INIT_ORDER_STATION
	flags = SS_BACKGROUND
	runlevels = RUNLEVEL_GAME
	wait = 5 SECONDS

	///A list of currently active station traits
	var/list/station_traits = list()
	/// Ckeys that purchased an aspect this shift, even if the aspect was later reverted.
	var/list/metashop_aspect_buyers = list()
	/// Last round numbers when aspects with metashop_round_cooldown were purchased.
	var/list/metashop_aspect_last_purchase_rounds = list()
	///Assoc list of trait type || assoc list of traits with weighted value. Used for picking traits from a specific category.
	var/list/selectable_traits_by_types = alist(STATION_TRAIT_POSITIVE = list(), STATION_TRAIT_NEUTRAL = list(), STATION_TRAIT_NEGATIVE = list())
	///Currently active announcer. Starts as a type but gets initialized after traits are selected
	var/datum/centcom_announcer/announcer = /datum/centcom_announcer/default

/datum/controller/subsystem/processing/station/Initialize(timeofday)

	//If doing unit tests we don't do none of that trait shit ya know?
	#ifndef UNIT_TESTS
	SetupTraits()
	#endif

	announcer = new announcer() //Initialize the station's announcer datum
	load_metashop_aspect_cooldowns()

	return ..()

///Rolls for the amount of traits and adds them to the traits list
/datum/controller/subsystem/processing/station/proc/SetupTraits()
	if (fexists(FUTURE_STATION_TRAITS_FILE))
		var/forced_traits_contents = file2text(FUTURE_STATION_TRAITS_FILE)
		fdel(FUTURE_STATION_TRAITS_FILE)

		var/list/forced_traits_text_paths = json_decode(forced_traits_contents)
		forced_traits_text_paths = SANITIZE_LIST(forced_traits_text_paths)

		for (var/trait_text_path in forced_traits_text_paths)
			var/station_trait_path = text2path(trait_text_path)
			if (!ispath(station_trait_path, /datum/station_trait) || station_trait_path == /datum/station_trait)
				var/message = "Invalid station trait path [station_trait_path] was requested in the future station traits!"
				log_game(message)
				message_admins(message)
				continue

			setup_trait(station_trait_path)

		return

	for(var/i in subtypesof(/datum/station_trait))
		var/datum/station_trait/trait_typepath = i

		// If forced, (probably debugging), just set it up now, keep it out of the pool.
		if(initial(trait_typepath.force))
			setup_trait(trait_typepath)
			continue

		if(initial(trait_typepath.trait_flags) & STATION_TRAIT_ABSTRACT || initial(trait_typepath.weight) == 0)
			continue //Dont add abstract ones to it
		selectable_traits_by_types[initial(trait_typepath.trait_type)][trait_typepath] = initial(trait_typepath.weight)

	var/positive_trait_count = pick(20;0, 5;1, 1;2)
	var/neutral_trait_count = pick(10;0, 10;1, 3;2)
	var/negative_trait_count = pick(20;0, 5;1, 1;2)
	can_fire = FALSE
	pick_traits(STATION_TRAIT_POSITIVE, positive_trait_count)
	pick_traits(STATION_TRAIT_NEUTRAL, neutral_trait_count)
	pick_traits(STATION_TRAIT_NEGATIVE, negative_trait_count)

///Picks traits of a specific category (e.g. bad or good) and a specified amount, then initializes them and adds them to the list of traits.
/datum/controller/subsystem/processing/station/proc/pick_traits(trait_sign, amount)
	if(!amount)
		return
	for(var/iterator in 1 to amount)
		var/datum/station_trait/trait_type = pickweight(selectable_traits_by_types[trait_sign]) //Rolls from the table for the specific trait type
		setup_trait(trait_type)

///Creates a given trait of a specific type, while also removing any blacklisted ones from the future pool.
/datum/controller/subsystem/processing/station/proc/setup_trait(datum/station_trait/trait_type)
	var/datum/station_trait/trait_instance = new trait_type()
	can_fire = can_fire || trait_instance.trait_processes
	station_traits += trait_instance
	log_game("Station Trait: [trait_instance.name] chosen for this round.")
	if(!trait_instance.blacklist)
		return
	for(var/i in trait_instance.blacklist)
		var/datum/station_trait/trait_to_remove = i
		selectable_traits_by_types[initial(trait_to_remove.trait_type)] -= trait_to_remove

/// Lobby purchases apply to this round, so close them if the lobby is waiting for a reboot.
/datum/controller/subsystem/processing/station/proc/trait_purchases_open()
	return SSticker?.current_state == GAME_STATE_PREGAME && !SSticker.mapvote_restarter_in_progress

/// Shared by the shop display and the purchase transaction.
/datum/controller/subsystem/processing/station/proc/metashop_aspect_purchase_block(buyer_ckey)
	if(!trait_purchases_open())
		return "Доступно только до начала раунда"
	if(buyer_ckey in metashop_aspect_buyers)
		return "Вы уже купили аспект на эту смену"
	if(length(metashop_aspect_buyers) >= METASHOP_ASPECT_ROUND_LIMIT)
		return "Лимит покупок на смену исчерпан"
	return null

/datum/controller/subsystem/processing/station/proc/metashop_aspect_hazard_block(datum/station_trait/trait_path)
	if(!initial(trait_path.metashop_major_hazard))
		return null
	for(var/datum/station_trait/active_trait as anything in station_traits)
		if(active_trait.metashop_major_hazard)
			return "На станции уже активен опасный аспект"
	return null

/datum/controller/subsystem/processing/station/proc/metashop_aspect_cooldown_block(datum/station_trait/trait_path)
	var/cooldown = initial(trait_path.metashop_round_cooldown)
	if(cooldown <= 0)
		return null
	var/current_round = text2num(GLOB.round_id)
	if(current_round <= 0)
		return null
	var/last_round = metashop_aspect_last_purchase_rounds["[trait_path]"] || 0
	if(last_round <= 0)
		return null
	var/rounds_passed = current_round - last_round
	if(rounds_passed >= cooldown)
		return null
	var/rounds_left = cooldown - rounds_passed
	var/rounds_word = "раундов"
	var/rounds_mod100 = rounds_left % 100
	var/rounds_mod10 = rounds_left % 10
	if(rounds_mod100 < 11 || rounds_mod100 > 14)
		if(rounds_mod10 == 1)
			rounds_word = "раунд"
		else if(rounds_mod10 >= 2 && rounds_mod10 <= 4)
			rounds_word = "раунда"
	return "Можно будет вызвать снова через [rounds_left] [rounds_word]"

/datum/controller/subsystem/processing/station/proc/metashop_aspect_trait_purchase_block(datum/station_trait/trait_path)
	return metashop_aspect_hazard_block(trait_path) || metashop_aspect_cooldown_block(trait_path)

/datum/controller/subsystem/processing/station/proc/record_metashop_aspect_purchase(datum/station_trait/trait_path)
	var/cooldown = initial(trait_path.metashop_round_cooldown)
	if(cooldown <= 0)
		return
	var/current_round = text2num(GLOB.round_id)
	if(current_round <= 0)
		return
	metashop_aspect_last_purchase_rounds["[trait_path]"] = current_round
	save_metashop_aspect_cooldowns()

/datum/controller/subsystem/processing/station/proc/load_metashop_aspect_cooldowns()
	metashop_aspect_last_purchase_rounds = list()
	if(!fexists(METASHOP_ASPECT_COOLDOWNS_FILE))
		return
	var/raw = file2text(METASHOP_ASPECT_COOLDOWNS_FILE)
	if(!length(raw))
		return
	var/list/loaded = rustg_json_is_valid(raw) ? json_decode(raw) : null
	if(!islist(loaded))
		return
	for(var/trait_text in loaded)
		var/last_round = text2num("[loaded[trait_text]]")
		if(last_round > 0)
			metashop_aspect_last_purchase_rounds[trait_text] = last_round

/datum/controller/subsystem/processing/station/proc/save_metashop_aspect_cooldowns()
	var/list/data = list()
	for(var/trait_text in metashop_aspect_last_purchase_rounds)
		var/last_round = metashop_aspect_last_purchase_rounds[trait_text]
		if(isnum(last_round) && last_round > 0)
			data[trait_text] = last_round
	rustg_file_write(json_encode(data), METASHOP_ASPECT_COOLDOWNS_FILE)

/// A lobby purchase must work on the loaded map and coexist with every active trait.
/datum/controller/subsystem/processing/station/proc/can_purchase_trait(datum/station_trait/trait_path)
	if(!ispath(trait_path, /datum/station_trait) || trait_path == /datum/station_trait)
		return FALSE
	if(initial(trait_path.trait_flags) & (STATION_TRAIT_ABSTRACT | STATION_TRAIT_NO_LOBBY_PURCHASE))
		return FALSE
	if(initial(trait_path.metashop_cost) <= 0 || initial(trait_path.weight) <= 0 || initial(trait_path.force) || !initial(trait_path.can_revert))
		return FALSE
	var/list/trait_blacklist = initial(trait_path.blacklist)
	for(var/datum/station_trait/active_trait as anything in station_traits)
		if(active_trait.type == trait_path || (active_trait.type in trait_blacklist) || (trait_path in active_trait.blacklist))
			return FALSE
	return TRUE

