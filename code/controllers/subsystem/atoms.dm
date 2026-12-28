#define BAD_INIT_QDEL_BEFORE 1
#define BAD_INIT_DIDNT_INIT 2
#define BAD_INIT_SLEPT 4
#define BAD_INIT_NO_HINT 8

SUBSYSTEM_DEF(atoms)
	name = "Atoms"
	init_order = INIT_ORDER_ATOMS
	flags = SS_NO_FIRE

	var/old_initialized
	/// Сколько вызовов InitializeAtoms() идёт сейчас: шаблоны грузятся параллельно и уступают тик посреди обхода.
	var/mapload_runs = 0

	//WHITE-STEEL PORT: стек предыдущих значений initialized для map_loader_begin/stop.
	//Нужен, чтобы вложенные begin/stop не перезаписывали общий old_initialized.
	var/list/map_loader_initialized = list()

	var/list/late_loaders = list()

	var/list/BadInitializeCalls = list()

	/// Atoms that will be deleted once the subsystem is initialized
	var/list/queued_deletions = list()
	/// Турфы, которым декали запросили update_icon во время InitializeAtoms: обновляем один раз в конце прохода.
	var/list/decal_update_queue = list()

	initialized = INITIALIZATION_INSSATOMS

	#ifdef ATOM_STATISTICS_LOGGING		// --- ATOM STATISTICS LOGGING ---
	var/atoms_count = 0
	var/total_duration = 0
	var/atom_types = list()
	var/type_counts = list()
	var/type_times = list()
	#endif								// --- END ATOM STATISTICS LOGGING ---

/datum/controller/subsystem/atoms/Initialize(timeofday)
	GLOB.fire_overlay.appearance_flags = RESET_COLOR
	setupGenetics() //to set the mutations' sequence

	initialized = INITIALIZATION_INNEW_MAPLOAD
	InitializeAtoms()
	initialized = INITIALIZATION_INNEW_REGULAR

	#ifdef ATOM_STATISTICS_LOGGING		// --- ATOM STATISTICS LOGGING ---
	Savelog()
	#endif								// --- END ATOM STATISTICS LOGGING ---

	return ..()

/datum/controller/subsystem/atoms/last_task()
	if(initialized == INITIALIZATION_INSSATOMS)
		return "инициализация атомов карты, поздних загрузчиков [length(late_loaders)]"
	return "поздних загрузчиков [length(late_loaders)], в очереди на удаление [length(queued_deletions)]"

// release_processed передаёт владение временным списком: обработанные слоты освобождаются до CHECK_TICK.
/datum/controller/subsystem/atoms/proc/InitializeAtoms(list/atoms, release_processed = FALSE)
	if(initialized == INITIALIZATION_INSSATOMS)
		return

	// Режим до загрузки запоминает только первый из перекрывшихся вызовов: второй увидел бы MAPLOAD первого и вернул бы его навсегда,
	// и каждая машина, созданная потом где угодно, висела бы в late_loaders до следующей загрузки шаблона.
	if(!mapload_runs++)
		old_initialized = initialized
	initialized = INITIALIZATION_INNEW_MAPLOAD

	var/count
	var/list/mapload_arg = list(TRUE)

	#ifdef ATOM_STATISTICS_LOGGING			// --- ATOM STATISTICS LOGGING ---
	var/list/logged_atoms = list()
	var/list/logged_times = list()

	var/start_time
	var/total_start_time

	total_start_time = world.timeofday
	#endif									// --- END ATOM STATISTICS LOGGING ---

	var/checked = 0
	if(atoms)
		count = atoms.len
		for(var/I in 1 to count)
			var/atom/A = atoms[I]
			// Атом мог быть qdel-нут и hard-del-нут (del() нуллит слот списка),
			// пока инициализация ползла по CHECK_TICK - как в цикле late_loaders.
			if(isnull(A))
				continue
			var/needs_initialization = !(A.flags_1 & INITIALIZED_1)
			if(needs_initialization)
				if(A.type == /turf/open/space/basic && !QDELING(A))
					var/turf/open/space/basic/basic_turf = A
					#ifdef ATOM_STATISTICS_LOGGING		// --- ATOM STATISTICS LOGGING ---
					start_time = TICK_USAGE
					basic_turf.initialize_basic_map_turf()
					LAZYADD(logged_atoms, A.type)
					LAZYADD(logged_times, TICK_USAGE_TO_MS(start_time))
					#else								// --- END ATOM STATISTICS LOGGING ---
					basic_turf.initialize_basic_map_turf()
					#endif
					SEND_SIGNAL(A, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZE)
				else
					#ifdef ATOM_STATISTICS_LOGGING		// --- ATOM STATISTICS LOGGING ---
					start_time = TICK_USAGE
					InitAtom(A, mapload_arg)
					LAZYADD(logged_atoms,A.type)
					LAZYADD(logged_times, TICK_USAGE_TO_MS(start_time))
					#else								// --- END ATOM STATISTICS LOGGING ---
					InitAtom(A, mapload_arg)
					#endif
			if(release_processed)
				atoms[I] = null
			A = null
			// Бюджет тика проверяем раз в 64 атома, а не на каждом: сам
			// world.tick_usage в цикле на 1,3 млн атомов стоил секунды.
			if(needs_initialization && !(++checked & 63))
				CHECK_TICK
		// Последний неполный пакет тоже должен уступить тик, если бюджет уже исчерпан.
		if(checked & 63)
			CHECK_TICK
	else
		count = 0
		for(var/atom/A as anything in world)
			if(!(A.flags_1 & INITIALIZED_1))
				if(A.type == /turf/open/space/basic && !QDELING(A))
					var/turf/open/space/basic/basic_turf = A
					#ifdef ATOM_STATISTICS_LOGGING		// --- ATOM STATISTICS LOGGING ---
					start_time = TICK_USAGE
					basic_turf.initialize_basic_map_turf()
					LAZYADD(logged_atoms, A.type)
					LAZYADD(logged_times, TICK_USAGE_TO_MS(start_time))
					#else								// --- END ATOM STATISTICS LOGGING ---
					basic_turf.initialize_basic_map_turf()
					#endif
					SEND_SIGNAL(A, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZE)
				else
					#ifdef ATOM_STATISTICS_LOGGING		// --- ATOM STATISTICS LOGGING ---
					start_time = TICK_USAGE
					InitAtom(A, mapload_arg)
					LAZYADD(logged_atoms,A.type)
					LAZYADD(logged_times, TICK_USAGE_TO_MS(start_time))
					#else								// --- END ATOM STATISTICS LOGGING ---
					InitAtom(A, mapload_arg)
					#endif
				++count
				if(!(++checked & 63))
					CHECK_TICK
		if(checked & 63)
			CHECK_TICK

	testing("Initialized [count] atoms")
	pass(count)

	#ifdef ATOM_STATISTICS_LOGGING		// --- ATOM STATISTICS LOGGING ---
	// --- ATOM LOADING TIMER & GROUPING ---
	total_duration += (world.timeofday - total_start_time) / 10

	atoms_count = atoms_count + logged_atoms.len

	for(var/I in 1 to logged_atoms.len)
		var/the_type = logged_atoms[I]
		if(isnull(the_type)) continue
		if(the_type in atom_types)
			type_counts[the_type] += 1
			type_times[the_type] += logged_times[I]
		else
			atom_types[the_type] = TRUE
			type_counts[the_type] = 1
			type_times[the_type] = logged_times[I]
		CHECK_TICK
	#endif								// --- END ATOM STATISTICS LOGGING ---

	// Режим INSSATOMS здесь ставит чужой загрузчик посреди сборки: его вернёт map_loader_stop().
	if(!--mapload_runs && initialized == INITIALIZATION_INNEW_MAPLOAD)
		initialized = old_initialized

	// Список забирается целиком: LateInitialize() может уснуть, и параллельный вызов не должен вычистить его посреди обхода.
	var/list/to_late_init = late_loaders
	late_loaders = list()
	try
		for(var/atom/A as anything in to_late_init)
			if(QDELETED(A))
				continue
			A.LateInitialize()
	catch(var/exception/late_init_error)
		// Не оставляем декали без обновления, если последний проход прервался.
		if(!mapload_runs)
			flush_decal_updates()
		throw late_init_error
	testing("Late initialized [length(to_late_init)] atoms")

	var/list/to_delete = queued_deletions
	queued_deletions = list()
	// prepare_deletion() кладёт слабые ссылки: удалять надо сам атом, а не ссылку на него.
	for(var/datum/weakref/queued_deletion as anything in to_delete)
		qdel(queued_deletion.resolve())

	testing("[length(to_delete)] atoms were queued for deletion.")

	if(!mapload_runs)
		flush_decal_updates()

/datum/controller/subsystem/atoms/proc/flush_decal_updates()
	if(!length(decal_update_queue))
		return
	var/list/queue = decal_update_queue
	decal_update_queue = list()
	for(var/turf/T as anything in queue)
		if(QDELETED(T))
			continue
		T.update_icon()
		CHECK_TICK

/// Init this specific atom
/datum/controller/subsystem/atoms/proc/InitAtom(atom/A, list/arguments)
	var/the_type = A.type
	if(QDELING(A))
		BadInitializeCalls[the_type] |= BAD_INIT_QDEL_BEFORE
		return TRUE

	// Точный /turf/open/space/basic на маплоаде идёт быстрым путём: таких
	// турфов ~850 тыс., и полный InitAtom/Initialize для них слишком дорог.
	if(the_type == /turf/open/space/basic)
		var/turf/open/space/basic/basic_turf = A
		if(arguments[1])
			basic_turf.initialize_basic_map_turf()
		else
			basic_turf.Initialize(FALSE)
		SEND_SIGNAL(A, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZE)
		return FALSE

	#ifdef UNIT_TESTS
	var/start_tick = world.time
	#endif

	// Как в S.P.L.U.R.T-tgs: у карты/шаблонов в списке один mapload, и
	// arglist() на каждый из ~1,5 млн атомов только добавляет накладные расходы.
	var/result
	if(length(arguments) == 1)
		result = A.Initialize(arguments[1])
	else
		result = A.Initialize(arglist(arguments))

	#ifdef UNIT_TESTS
	if(start_tick != world.time)
		BadInitializeCalls[the_type] |= BAD_INIT_SLEPT
	#endif

	var/qdeleted = FALSE

	if(result != INITIALIZE_HINT_NORMAL)
		switch(result)
			if(INITIALIZE_HINT_LATELOAD)
				if(arguments[1])	//mapload
					late_loaders += A
				else
					A.LateInitialize()
			if(INITIALIZE_HINT_QDEL)
				qdel(A)
				qdeleted = TRUE
			if(INITIALIZE_HINT_QDEL_FORCE)
				qdel(A, force = TRUE)
				qdeleted = TRUE
			else
				BadInitializeCalls[the_type] |= BAD_INIT_NO_HINT

	if(!A)	//possible harddel
		qdeleted = TRUE
	else if(!(A.flags_1 & INITIALIZED_1))
		BadInitializeCalls[the_type] |= BAD_INIT_DIDNT_INIT
	else
		SEND_SIGNAL(A,COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZE)

	return qdeleted || QDELING(A)

/datum/controller/subsystem/atoms/proc/map_loader_begin()
	//WHITE-STEEL PORT: держим стек предыдущих значений. Раньше использовался общий
	//old_initialized, который перезаписывает InitializeAtoms(), из-за чего при
	//вложенных begin/stop (build_coordinate -> instance_atom -> stoplag) или при
	//исключении initialized мог застрять в INSSATOMS(0) - и двери/стёкла руин
	//через раз не инициализировались.
	map_loader_initialized += initialized
	initialized = INITIALIZATION_INSSATOMS

/datum/controller/subsystem/atoms/proc/map_loader_stop()
	var/list/stack = map_loader_initialized
	var/len = length(stack)
	if(!len)
		//Не должно случаться, но не оставляем initialized в INSSATOMS навсегда.
		initialized = INITIALIZATION_INNEW_REGULAR
		return
	var/restored = stack[len]
	stack.len = len - 1
	// Сборка, начатая посреди чужого InitializeAtoms(), сняла его MAPLOAD, а он уже закончился.
	if(restored == INITIALIZATION_INNEW_MAPLOAD && !mapload_runs)
		restored = INITIALIZATION_INNEW_REGULAR
	initialized = restored

/datum/controller/subsystem/atoms/proc/map_loader_abort()
	//Полный сброс маплоадера после исключения (напр. в build_coordinate), когда
	//стек begin/stop не сбалансирован. Иначе initialized остаётся INSSATOMS и
	//все последующие атомы (двери, стёкла) перестают инициализироваться.
	map_loader_initialized.Cut()
	initialized = INITIALIZATION_INNEW_REGULAR

/datum/controller/subsystem/atoms/Recover()
	initialized = SSatoms.initialized
	if(initialized == INITIALIZATION_INNEW_MAPLOAD)
		InitializeAtoms()
	old_initialized = SSatoms.old_initialized
	BadInitializeCalls = SSatoms.BadInitializeCalls
	map_loader_initialized = SSatoms.map_loader_initialized

/datum/controller/subsystem/atoms/proc/setupGenetics()
	var/list/mutations = subtypesof(/datum/mutation/human)
	shuffle_inplace(mutations)
	for(var/A in subtypesof(/datum/generecipe))
		var/datum/generecipe/GR = A
		GLOB.mutation_recipes[initial(GR.required)] = initial(GR.result)
	for(var/i in 1 to LAZYLEN(mutations))
		var/path = mutations[i] //byond gets pissy when we do it in one line
		var/datum/mutation/human/B = new path ()
		B.alias = "Mutation [i]"
		GLOB.all_mutations[B.type] = B
		GLOB.full_sequences[B.type] = generate_gene_sequence(B.blocks)
		GLOB.alias_mutations[B.alias] = B.type
		if(B.locked)
			continue
		if(B.quality == POSITIVE)
			GLOB.good_mutations |= B
		else if(B.quality == NEGATIVE)
			GLOB.bad_mutations |= B
		else if(B.quality == MINOR_NEGATIVE)
			GLOB.not_good_mutations |= B
		CHECK_TICK

/datum/controller/subsystem/atoms/proc/InitLog()
	. = ""
	for(var/path in BadInitializeCalls)
		. += "Path : [path] \n"
		var/fails = BadInitializeCalls[path]
		if(fails & BAD_INIT_DIDNT_INIT)
			. += "- Didn't call atom/Initialize(mapload)\n"
		if(fails & BAD_INIT_NO_HINT)
			. += "- Didn't return an Initialize hint\n"
		if(fails & BAD_INIT_QDEL_BEFORE)
			. += "- Qdel'd in New()\n"
		if(fails & BAD_INIT_SLEPT)
			. += "- Slept during Initialize()\n"

#ifdef ATOM_STATISTICS_LOGGING		// --- ATOM STATISTICS LOGGING ---
/datum/controller/subsystem/atoms/proc/atom_load_log()
	var/msg = list()
	msg += "=== ATOM LOADING STATISTICS ===\nTotal atoms initialized: [atoms_count]\nTotal duration: [total_duration] seconds\n"

	for(var/path in atom_types)
		var/num = type_counts[path]
		var/duration = type_times[path]
		msg += "[path]:\n  Count: [num]\n  Duration: [duration] ms\n  Avg per atom: [duration / num] ms\n"
		CHECK_TICK

	return jointext(msg, "\n")
#endif								// --- END ATOM STATISTICS LOGGING ---

/// Prepares an atom to be deleted once the atoms SS is initialized.
/datum/controller/subsystem/atoms/proc/prepare_deletion(atom/target)
	if (initialized == INITIALIZATION_INNEW_REGULAR)
		// Atoms SS has already completed, just kill it now.
		qdel(target)
	else
		queued_deletions += WEAKREF(target)

/datum/controller/subsystem/atoms/Shutdown()
	Savelog()

/datum/controller/subsystem/atoms/proc/Savelog()
	var/initlog = InitLog()
	if(initlog)
		fdel("[GLOB.log_directory]/initialize.log")
		text2file(initlog, "[GLOB.log_directory]/initialize.log")

	#ifdef ATOM_STATISTICS_LOGGING		// --- ATOM STATISTICS LOGGING ---
	var/atom_log = atom_load_log()
	if(atom_log)
		fdel("[GLOB.log_directory]/atom_loading_stats.log")
		text2file(atom_log, "[GLOB.log_directory]/atom_loading_stats.log")
	#endif								// --- END ATOM STATISTICS LOGGING ---
