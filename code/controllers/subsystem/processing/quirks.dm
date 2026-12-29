//Used to process and handle roundstart quirks
// - Quirk strings are used for faster checking in code
// - Quirk datums are stored and hold different effects, as well as being a vector for applying trait string
PROCESSING_SUBSYSTEM_DEF(quirks)
	name = "Quirks"
	init_order = INIT_ORDER_QUIRKS
	flags = SS_BACKGROUND
	runlevels = RUNLEVEL_GAME
	wait = 1 SECONDS

	var/list/quirks = list()		//Assoc. list of all roundstart quirk datum types; "name" = /path/
	var/list/quirk_names_by_path = list()
	var/list/quirk_points = list()	//Assoc. list of quirk names and their "point cost"; positive numbers are good traits, and negative ones are bad
	var/list/quirk_objects = list()	//A list of all quirk objects in the game, since some may process
	var/list/quirk_blacklist = list() //A list a list of quirks that can not be used with each other. Format: list(quirk1,quirk2),list(quirk3,quirk4)

/datum/controller/subsystem/processing/quirks/Initialize(timeofday)
	if(!quirks.len)
		SetupQuirks()
		//BLUEMOON ADD чиним под русский текст и добавляем всё в одном листе
		// Раз изначально сделали через названия квирков, то типизируем хоть через ::name
		quirk_blacklist = list(
						  list(/datum/quirk/blindness::name,			/datum/quirk/nearsighted::name),
						  list(/datum/quirk/jolly::name,				/datum/quirk/depression::name,		/datum/quirk/apathetic::name),
						  list(/datum/quirk/no_taste::name,				/datum/quirk/deviant_tastes::name),
						  list(/datum/quirk/pineapple_liker::name,		/datum/quirk/pineapple_hater::name),
						  list(/datum/quirk/alcohol_tolerance::name,	/datum/quirk/alcohol_intolerance::name),
						  list(/datum/quirk/alcohol_intolerance::name,	/datum/quirk/drunkhealing::name),
						  list(/datum/quirk/asiat::name, 				/datum/quirk/ukraine::name),
						  list(/datum/quirk/no_guns::name,				"Ужасный стрелок"),
						  list(/datum/quirk/less_nightmare::name, 		/datum/quirk/lightless::name),
						  list(/datum/quirk/less_nightmare::name, 		/datum/quirk/nyctophobia::name),
						  list(/datum/quirk/less_nightmare::name, 		/datum/quirk/restorative_metabolism::name),
						  list(/datum/quirk/hallowed::name,				/datum/quirk/cursed_blood::name),
						  list(/datum/quirk/hallowed::name,				/datum/quirk/bloodfledge::name),
						  list(/datum/quirk/thirsty::name,				/datum/quirk/bloodfledge::name),
						  list(/datum/quirk/thirsty::name,				/datum/quirk/incubus::name),
						  list(/datum/quirk/thirsty::name,				/datum/quirk/succubus::name),
						  list(/datum/quirk/thirsty::name, 				/datum/quirk/powersaving::name),
						  list(/datum/quirk/thirsty::name, 				/datum/quirk/coolant_generator::name),
						  list(/datum/quirk/jiggly_ass::name,			/datum/quirk/steel_ass::name),
						  list(/datum/quirk/beastspirit::name, 			/datum/quirk/dullahan::name),
						  list(/datum/quirk/clearly_audible::name, 		/datum/quirk/mute::name),
						  /*list(/datum/quirk/no_smell::name, 			/datum/quirk/breathless::name),*/
						  list(/datum/quirk/shriek::name, 				/datum/quirk/mute::name),
						  list(/datum/quirk/nt_employee::name, 			/datum/quirk/syndi_employee::name),
						  list(/datum/quirk/powersaving::name, 			/datum/quirk/hungry::name),
						  list(/datum/quirk/syscleaner::name, 			/datum/quirk/restorative_metabolism::name),
						  list(/datum/quirk/restorative_nanobots::name, /datum/quirk/restorative_metabolism::name),
						  list(/datum/quirk/water_vulnerability::name, 	/datum/quirk/bluemoon_shower_need::name),
						  list(/datum/quirk/compatible_with_nanites::name, /datum/quirk/nanites_immunity::name),
						  )
		//BLUEMOON ADD END
	return ..()

/datum/controller/subsystem/processing/quirks/proc/SetupQuirks()
// Sort by Positive, Negative, Neutral; and then by name
	var/list/quirk_list = sort_list(subtypesof(/datum/quirk), GLOBAL_PROC_REF(cmp_quirk_asc))

	for(var/V in quirk_list)
		var/datum/quirk/T = V
		quirks[initial(T.name)] = T
		quirk_points[initial(T.name)] = initial(T.value)
		quirk_names_by_path[T] = initial(T.name)

/datum/controller/subsystem/processing/quirks/proc/AssignQuirks(mob/living/user, client/cli, spawn_effects, roundstart = FALSE, datum/job/job, silent = FALSE, mob/to_chat_target, spawn_items = TRUE, datum/preferences/preferences_source, creating_character = FALSE)
	SHOULD_CALL_PARENT(TRUE)
	var/datum/preferences/prefs = preferences_source || cli?.prefs
	if(!prefs)
		return
	var/badquirk = FALSE
	var/list/my_quirks = prefs.all_quirks.Copy()
	var/list/cut
	if(istext(job))
		job = SSjob.GetJob(job)

	// Обнуляем квирки, если по какой-либо причине у нас будут выбраны конфликтующие пары из блэклиста выше.
	// Обнуление, а не вырезание пар, важно ввиду возможного удаления дорогих отрицательных квирков из-за дешёвых позитивных.
	if(SSquirks.check_blacklist_conflicts(my_quirks))
		my_quirks.Cut()
		prefs.all_quirks.Cut()
		prefs.save_character()
		log_admin("All quirks for [key_name(user)] were reset due to quirk selection blacklist.")
	if(job?.blacklisted_quirks)
		cut = filter_quirks(my_quirks, job.blacklisted_quirks)
		if(LAZYLEN(cut))
			log_admin("Quirks cut from [key_name(user)] due to job blacklist: [english_list(cut)]")
	// Не распространяем стартовый эффект на квирки, полученные до этой выдачи.
	var/list/previous_quirks = (spawn_effects && creating_character) ? user.roundstart_quirks.Copy() : null
	for(var/V in my_quirks)
		if(V in quirks)
			var/datum/quirk/Q = quirks[V]
			user.add_quirk(Q, spawn_effects, spawn_items)
		else
			log_admin("Invalid quirk \"[V]\" in client [cli?.ckey] preferences")
			prefs.all_quirks -= V
			badquirk = TRUE
	if(badquirk)
		prefs.save_character()
	if (!silent && LAZYLEN(cut))
		to_chat(to_chat_target || user, "<span class='boldwarning'>Некоторые выбранные вами квирки были убраны, так как конфликтуют с выбранной должностью: [english_list(cut)].</span>")
	// if (!silent && LAZYLEN(quirk_blacklist))
	// 	to_chat(to_chat_target || user, "<span class='boldwarning'>Некоторые выбранные вами квирки несовместимы! Все квирки сброшены.</span>")

	var/mob/living/carbon/human/H = user
	if(istype(H) && H.dna?.species)
		var/datum/species/S = H.dna.species
		if(S.remove_blacklisted_quirks(H))
			to_chat(to_chat_target || user, "<span class='boldwarning'>Some quirks have been cut from your character due to them conflicting with your species: [english_list(S.removed_quirks)]</span>")
			if(LAZYLEN(S.removed_quirks))
				log_admin("Quirks cut from [key_name(user)] due to species blacklist: [english_list(S.removed_quirks)]")
		if(previous_quirks && !QDELETED(H))
			var/list/added_quirks = H.roundstart_quirks - previous_quirks
			if(length(added_quirks))
				SEND_SIGNAL(H, COMSIG_CARBON_INITIAL_QUIRKS, added_quirks)

/datum/controller/subsystem/processing/quirks/proc/quirk_path_by_name(name)
	return quirks[name]

/datum/controller/subsystem/processing/quirks/proc/quirk_points_by_name(name)
	return quirk_points[name]

/datum/controller/subsystem/processing/quirks/proc/quirk_name_by_path(path)
	return quirk_names_by_path[path]

/datum/controller/subsystem/processing/quirks/proc/total_points(list/quirk_names)
	. = 0
	for(var/i in quirk_names)
		. += quirk_points_by_name(i)

/datum/controller/subsystem/processing/quirks/proc/filter_quirks(list/our_quirks, list/blacklisted_quirks)
	var/list/cut = list()
	var/list/banned_names = list()
	var/pointscut = 0
	for(var/i in blacklisted_quirks)
		var/name = quirk_name_by_path(i)
		if(name)
			banned_names += name
	var/list/blacklisted = our_quirks & banned_names
	if(length(blacklisted))
		for(var/i in blacklisted)
			our_quirks -= i
			cut += i
			pointscut += quirk_points_by_name(i)
	if (pointscut != 0)
		for (var/i in shuffle(our_quirks))
			if (quirk_points_by_name(i) < pointscut || (pointscut < 0) ? quirk_points_by_name(i) <= 0 : quirk_points_by_name(i) >= 0)
				continue
			else
				our_quirks -= i
				cut += i
				pointscut += quirk_points_by_name(i)
			if (pointscut >= 0)
				break
	/*	//Code to automatically reduce positive quirks until balance is even.
	var/points_used = total_points(our_quirks)
	if(points_used > 0)
		//they owe us points, let's collect.
		for(var/i in our_quirks)
			var/points = quirk_points_by_name(i)
			if(points > 0)
				cut += i
				our_quirks -= i
				points_used -= points
			if(points_used <= 0)
				break

	 //Nah, let's null all non-neutrals out.
	if (pointscut < 0)// only if the pointscutting didn't work.
		if(cut.len)
			for(var/i in our_quirks)
				if(quirk_points_by_name(i) != 0)
					//cut += i		-- Commented out: Only show the ones that triggered the quirk purge.
					our_quirks -= i
	*/

	return cut

/mob/proc/get_quirk(typepath)
	for(var/datum/quirk/Q in SSquirks.quirk_objects)
		if(Q.quirk_holder == src && istype(Q, typepath))
			return Q
	return null

// Прок ищет квирки на предмет блеклист-пар из списка quirk_blacklist
// Есть конфликт - TRUE
/datum/controller/subsystem/processing/quirks/proc/check_blacklist_conflicts(list/quirks)
	if(!SSquirks?.quirk_blacklist || !quirks || !quirks.len)
		return FALSE // Нет квирков = нет проверки. Нет блеклиста = нет проверки.
	for (var/list/pair in SSquirks.quirk_blacklist)
		var/conflict = 0
		for (var/name in pair)
			if (name in quirks)
				conflict++
		if (conflict > 1)
			return TRUE
	return FALSE
