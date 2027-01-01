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
						  list(/datum/quirk/jiggly_ass::name,			/datum/quirk/steel_ass::name),
						  list(/datum/quirk/beastspirit::name, 			/datum/quirk/dullahan::name),
						  list(/datum/quirk/clearly_audible::name, 		/datum/quirk/mute::name),
						  /*list(/datum/quirk/no_smell::name, 			/datum/quirk/breathless::name),*/
						  list(/datum/quirk/shriek::name, 				/datum/quirk/mute::name),
						  list(/datum/quirk/nt_employee::name, 			/datum/quirk/syndi_employee::name),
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
	// Проверяем только сохранённый выбор игрока; прямые add_quirk() сохраняют ролевые возможности.
	prefs.sanitize_character_quirks()
	var/badquirk = FALSE
	var/list/my_quirks = prefs.all_quirks.Copy()
	var/list/conflicts
	var/list/compensation
	if(istext(job))
		job = SSjob.GetJob(job)

	// Обнуляем квирки, если по какой-либо причине у нас будут выбраны конфликтующие пары из блэклиста выше.
	// Обнуление, а не вырезание пар, важно ввиду возможного удаления дорогих отрицательных квирков из-за дешёвых позитивных.
	if(SSquirks.check_blacklist_conflicts(my_quirks))
		my_quirks.Cut()
		prefs.all_quirks.Cut()
		prefs.save_character()
		log_admin("All quirks for [key_name(user)] were reset due to quirk selection blacklist.")
	if(length(job?.blacklisted_quirks) && length(my_quirks))
		var/list/restrictions = job_quirk_restrictions(my_quirks, job.blacklisted_quirks, prefs.quirk_balance(my_quirks))
		conflicts = restrictions["conflicts"]
		compensation = restrictions["compensation"]
		if(length(conflicts))
			my_quirks -= conflicts
			my_quirks -= compensation
			log_admin("Quirks cut from [key_name(user)] due to job blacklist: [english_list(conflicts)]; balance: [english_list(compensation)]")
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
	if(!silent && length(conflicts))
		var/message = "На эту смену из-за ограничений профессии [job.title] сняты квирки: [jointext(conflicts, ", ")]."
		if(length(compensation))
			message += " Для баланса очков также сняты: [jointext(compensation, ", ")]."
		to_chat(to_chat_target || user, span_boldwarning(message))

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

// Меню профессий и выдача при спавне используют один расчёт, не меняющий настройки персонажа.
/datum/controller/subsystem/processing/quirks/proc/job_quirk_restrictions(list/selected_quirks, list/blacklisted_quirks, balance)
	var/list/banned = list()
	for(var/quirk_path in blacklisted_quirks)
		var/quirk_name = quirk_name_by_path(quirk_path)
		if(quirk_name)
			banned += quirk_name
	var/list/conflicts = selected_quirks & banned
	var/deficit = -total_points(conflicts) - max(0, balance)
	return list(
		"banned" = banned,
		"conflicts" = conflicts,
		"compensation" = deficit > 0 ? quirk_compensation(selected_quirks - conflicts, deficit) : list(),
	)

/datum/controller/subsystem/processing/quirks/proc/quirk_compensation(list/candidates, deficit)
	// В ячейке с индексом сумма + 1 храним самый короткий набор на эту сумму.
	// При равенстве сохраняем первый найденный вариант: сначала снимаем выбранное последним.
	var/list/best_by_sum = list(list())
	for(var/index = length(candidates); index >= 1; index--)
		var/quirk_name = candidates[index]
		var/points = quirk_points_by_name(quirk_name)
		if(points <= 0)
			continue
		var/previous_length = length(best_by_sum)
		best_by_sum.len += points
		// Обратный обход не даёт учесть один квирк дважды.
		for(var/source = previous_length; source >= 1; source--)
			var/list/subset = best_by_sum[source]
			if(isnull(subset))
				continue
			var/list/current = best_by_sum[source + points]
			if(isnull(current) || length(subset) + 1 < length(current))
				best_by_sum[source + points] = subset + quirk_name

	// Если положительных квирков не хватает, снимаем только их, оставляя прочие настройки как есть.
	for(var/index = min(deficit + 1, length(best_by_sum)); index <= length(best_by_sum); index++)
		if(!isnull(best_by_sum[index]))
			return best_by_sum[index]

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
