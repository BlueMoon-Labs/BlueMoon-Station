SUBSYSTEM_DEF(machines)
	name = "Machines"
	init_order = INIT_ORDER_MACHINES
	flags = SS_KEEP_TIMING
	wait = 2 SECONDS
	paced = TRUE

	/// Assosciative list of all machines that exist.
	VAR_PRIVATE/list/machines_by_type = list()

	/// All machines, not just those that are processing.
	VAR_PRIVATE/list/all_machines = list()

	/// Кэш объединённых списков машин для повторных запросов по базовому типу.
	VAR_PRIVATE/list/machines_by_subtype_cache = list()

	var/list/processing = list()
	var/list/currentrun = list()
	///List of all powernets on the server.
	var/list/datum/powernet/powernets = list()
	///How many machines currently sit in machine_sleep() (off the processing list, drawing statically). Diagnostics only.
	var/sleeping_machines = 0
	var/static/list/bluespaceminer_by_zlevel[][] //BLUEMOON ADD счётчик бс майнеров на z уровне

/datum/controller/subsystem/machines/Initialize()
	makepowernets()
	fire()
	return ..()

//BLUEMOON ADD счётчик бс майнеров на z уровне
/datum/controller/subsystem/machines/proc/MaxZChanged()
	if (!islist(bluespaceminer_by_zlevel))
		bluespaceminer_by_zlevel = new /list(world.maxz,0)
	while (SSmachines.bluespaceminer_by_zlevel.len < world.maxz)
		SSmachines.bluespaceminer_by_zlevel.len++
		SSmachines.bluespaceminer_by_zlevel[bluespaceminer_by_zlevel.len] = list()
//BLUEMOON ADD END

/datum/controller/subsystem/machines/proc/makepowernets()
	for(var/datum/powernet/power_network as anything in powernets)
		qdel(power_network)
	powernets.Cut()

	for(var/obj/structure/cable/power_cable as anything in GLOB.cable_list)
		if(!power_cable.powernet)
			var/datum/powernet/new_powernet = new()
			new_powernet.add_cable(power_cable)
			propagate_network(power_cable, power_cable.powernet)

/datum/controller/subsystem/machines/fire(resumed = FALSE)
	var/slice_start_usage = TICK_USAGE
	if (!resumed)
		for(var/datum/powernet/powernet as anything in powernets)
			powernet.reset() //reset the power state.
		src.currentrun = processing.Copy()
		current_pass_cost_ms = 0
	var/profiling = profile_armed

	//cache for sanic speed (lists are references anyways)
	var/list/currentrun = src.currentrun

	while(currentrun.len)
		var/obj/machinery/thing = currentrun[currentrun.len]
		currentrun.len--
		var/machine_type = thing?.type
		var/item_start_usage
		if(profiling)
			item_start_usage = TICK_USAGE
#if defined(TESTING) || defined(AI_MOB_ARENA_MACHINES_BENCH)
		var/datum/machines_benchmark/bench = GLOB.machines_benchmark_run
		var/bench_tick_start = bench ? TICK_USAGE : 0
#endif
		if(!QDELETED(thing) && thing.process(wait * 0.1) != PROCESS_KILL)
			if(thing.use_power)
				thing.auto_use_power() //add back the power state
		else
			processing -= thing
			if (!QDELETED(thing))
				thing.datum_flags &= ~DF_ISPROCESSING
		if(profiling && machine_type)
			profile_note(machine_type, max(0, TICK_DELTA_TO_MS(TICK_USAGE - item_start_usage)))
#if defined(TESTING) || defined(AI_MOB_ARENA_MACHINES_BENCH)
		if(bench && machine_type)
			bench.record_machine_cost(machine_type, TICK_USAGE - bench_tick_start)
#endif
		if (MC_TICK_CHECK)
			current_pass_cost_ms += max(0, TICK_DELTA_TO_MS(TICK_USAGE - slice_start_usage))
			return
	current_pass_cost_ms += max(0, TICK_DELTA_TO_MS(TICK_USAGE - slice_start_usage))
	on_pass_finished(length(processing))

/// Registers a machine with the machine subsystem; should only be called by the machine itself during its creation.
/datum/controller/subsystem/machines/proc/register_machine(obj/machinery/machine)
	LAZYADD(machines_by_type[machine.type], machine)
	all_machines |= machine
	machines_by_subtype_cache.Cut()

/// Removes a machine from the machine subsystem; should only be called by the machine itself inside Destroy.
/datum/controller/subsystem/machines/proc/unregister_machine(obj/machinery/machine)
	var/list/existing = machines_by_type[machine.type]
	existing -= machine
	if(!length(existing))
		machines_by_type -= machine.type
	all_machines -= machine
	machines_by_subtype_cache.Cut()

/// Gets a list of all machines that are either the passed type or a subtype.
/datum/controller/subsystem/machines/proc/get_machines_by_type_and_subtypes(obj/machinery/machine_type)
	if(!ispath(machine_type))
		machine_type = machine_type.type
	if(!ispath(machine_type, /obj/machinery))
		CRASH("called get_machines_by_type_and_subtypes with a non-machine type [machine_type]")
	var/list/cached_machines = machines_by_subtype_cache[machine_type]
	if(!cached_machines)
		cached_machines = list()
		for(var/next_type in typesof(machine_type))
			var/list/found_machines = machines_by_type[next_type]
			if(found_machines)
				cached_machines += found_machines
		machines_by_subtype_cache[machine_type] = cached_machines
	return cached_machines.Copy()

/// Gets a list of all machines that are the exact passed type.
/datum/controller/subsystem/machines/proc/get_machines_by_type(obj/machinery/machine_type)
	if(!ispath(machine_type))
		machine_type = machine_type.type
	if(!ispath(machine_type, /obj/machinery))
		CRASH("called get_machines_by_type with a non-machine type [machine_type]")

	var/list/machines = machines_by_type[machine_type]
	return machines?.Copy() || list()

/datum/controller/subsystem/machines/proc/get_all_machines()
	return all_machines.Copy()

/datum/controller/subsystem/machines/proc/get_machine_count()
	return length(all_machines)

/datum/controller/subsystem/machines/proc/get_machine_type_count()
	return length(machines_by_type)

/datum/controller/subsystem/machines/stat_entry(msg)
	msg = "M:[length(all_machines)]|MT:[length(machines_by_type)]|PM:[length(processing)]|SLP:[sleeping_machines]|PN:[length(powernets)]"
	return ..()

/datum/controller/subsystem/machines/last_task()
	return "машин в проходе [length(currentrun)] из [length(processing)], спит [sleeping_machines]"

/datum/controller/subsystem/machines/proc/setup_template_powernets(list/cables)
	var/obj/structure/cable/PC
	for(var/A in 1 to cables.len)
		PC = cables[A]
		if(!PC.powernet)
			var/datum/powernet/NewPN = new()
			NewPN.add_cable(PC)
			propagate_network(PC,PC.powernet)

/datum/controller/subsystem/machines/Recover()
	if(isnum(SSmachines.sleeping_machines))
		sleeping_machines = SSmachines.sleeping_machines
	if(islist(SSmachines.processing))
		processing = SSmachines.processing
	if(islist(SSmachines.powernets))
		powernets = SSmachines.powernets
	if(islist(SSmachines.all_machines))
		all_machines = SSmachines.all_machines
	if(islist(SSmachines.machines_by_type))
		machines_by_type = SSmachines.machines_by_type
