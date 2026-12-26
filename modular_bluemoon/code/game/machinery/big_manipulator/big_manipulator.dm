/obj/machinery/big_manipulator
	name = "big manipulator"
	desc = "Управляет разными объектами. Действительно, революционная инновация..."
	icon = 'modular_bluemoon/icons/obj/machines/big_manipulator_parts/big_manipulator_core.dmi'
	icon_state = "core"
	density = TRUE
	circuit = /obj/item/circuitboard/machine/big_manipulator

	/// Is the manipulator turned on?
	var/on = FALSE
	/// Was the next cycle already scheduled?
	var/next_cycle_scheduled = FALSE

	/// How quickly the manipulator will process it's actions.
	var/speed_multiplier = 1
	var/min_speed_multiplier = MIN_SPEED_MULTIPLIER_TIER_1
	var/max_speed_multiplier = MAX_SPEED_MULTIPLIER_TIER_1

	/// The object inside the manipulator.
	var/datum/weakref/held_object = null
	/// Weakref to the ID that locked this manipulator.
	var/datum/weakref/id_lock = null
	/// Inserted manipulator task disk.
	var/obj/item/disk/manipulator/task_disk = null
	/// The manipulator's arm.
	var/obj/effect/big_manipulator_arm/manipulator_arm = null
	/// Is the power access wire cut? Disables the power button if `TRUE`.
	var/power_access_wire_cut = FALSE
	/// Is harm mode unlocked (via emag or wire hack)?
	var/harm_unlocked = FALSE
	/// Is interact mode unlocked (via emag)?
	var/interact_unlocked = FALSE
	/// Dummy user for attackby calls (interact task).
	var/mob/living/simple_animal/dummy_user

	/// How many tasks total we can have.
	var/interaction_point_limit = MAX_TASKS_TIER_1

	/// A list of tasks for the manipulator.
	var/list/tasks = list()
	/// The task we're currently working on.
	var/datum/manipulator_task/current_task

	/// Is the manipulator in the process of stopping?
	var/stopping = FALSE
	/// Is the manipulator waiting for a turf signal to retry?
	var/waiting_for_signal = FALSE
	/// Turfs we registered enter/exit signals on while waiting.
	var/list/signal_turfs = list()

	/// Which tasking scenario we use for iterating tasks.
	var/tasking_strategy = TASKING_SEQUENTIAL
	/// Tasking strategy instance.
	var/datum/tasking_strategy/master_tasking

/// Attempts to find a suitable turf near the manipulator for creating a cargo task.
/obj/machinery/big_manipulator/proc/find_suitable_turf()
	var/turf/base = get_turf(src)
	for(var/turf/checked_turf in orange(base, 1))
		if(!isclosedturf(checked_turf))
			return checked_turf
	return null

/// Attempts to create a new task and assign it to the list.
/obj/machinery/big_manipulator/proc/create_new_task(mob/user, task_type, turf/new_turf)
	if(length(tasks) >= interaction_point_limit)
		balloon_alert(user, "task limit reached!")
		return FALSE

	var/obj/item/stock_parts/manipulator/locate_manipulator = locate() in component_parts
	var/manipulator_tier = locate_manipulator ? locate_manipulator.rating : 1

	var/datum/manipulator_task/new_task
	var/needs_turf = task_type in list(TASK_TYPE_PICKUP, TASK_TYPE_DROP, TASK_TYPE_THROW)

	if(needs_turf)
		if(!new_turf)
			new_turf = find_suitable_turf()
		if(!new_turf)
			return FALSE

	switch(task_type)
		if(TASK_TYPE_PICKUP)
			new_task = new /datum/manipulator_task/cargo/pickup(new_turf, manipulator_tier)
		if(TASK_TYPE_DROP)
			new_task = new /datum/manipulator_task/cargo/dropoff_base/drop(new_turf, manipulator_tier)
		if(TASK_TYPE_THROW)
			new_task = new /datum/manipulator_task/cargo/dropoff_base/throw(new_turf, manipulator_tier)
		if(TASK_TYPE_WAIT)
			new_task = new /datum/manipulator_task/simple/wait()
		if(TASK_TYPE_HARM)
			new_task = new /datum/manipulator_task/harm()
		if(TASK_TYPE_INTERACT)
			new_task = new /datum/manipulator_task/interact()

	if(QDELETED(new_task))
		return FALSE

	tasks += new_task

	if(istype(new_task, /datum/manipulator_task/cargo))
		var/datum/manipulator_task/cargo/cargo_task = new_task
		cargo_task.offset_dx = new_turf.x - x
		cargo_task.offset_dy = new_turf.y - y

	return new_task

/obj/machinery/big_manipulator/Initialize(mapload)
	. = ..()
	create_manipulator_arm()
	process_upgrades()
	if(on)
		toggle_power_state(null)
	set_wires(new /datum/wires/big_manipulator(src))
	update_strategies()

/obj/machinery/big_manipulator/update_overlays()
	. = ..()
	if(panel_open)
		. += "panel"

/// Checks the component tiers, adjusting the properties of the manipulator.
/obj/machinery/big_manipulator/proc/process_upgrades()
	var/obj/item/stock_parts/manipulator/locate_manipulator = locate() in component_parts
	if(!locate_manipulator)
		return

	var/manipulator_tier = locate_manipulator.rating
	switch(manipulator_tier)
		if(-INFINITY to 1)
			min_speed_multiplier = MIN_SPEED_MULTIPLIER_TIER_1
			max_speed_multiplier = MAX_SPEED_MULTIPLIER_TIER_1
			interaction_point_limit = MAX_TASKS_TIER_1
		if(2)
			min_speed_multiplier = MIN_SPEED_MULTIPLIER_TIER_2
			max_speed_multiplier = MAX_SPEED_MULTIPLIER_TIER_2
			interaction_point_limit = MAX_TASKS_TIER_2
		if(3)
			min_speed_multiplier = MIN_SPEED_MULTIPLIER_TIER_3
			max_speed_multiplier = MAX_SPEED_MULTIPLIER_TIER_3
			interaction_point_limit = MAX_TASKS_TIER_3
		if(4 to INFINITY)
			min_speed_multiplier = MIN_SPEED_MULTIPLIER_TIER_4
			max_speed_multiplier = MAX_SPEED_MULTIPLIER_TIER_4
			interaction_point_limit = MAX_TASKS_TIER_4

	active_power_usage = 100 * BASE_POWER_USAGE * manipulator_tier

/obj/machinery/big_manipulator/examine(mob/user)
	. = ..()

/obj/machinery/big_manipulator/AltClick(mob/user)
	. = ..()
	eject_task_disk(user)
	return

/obj/machinery/big_manipulator/deconstruct(disassembled)
	drop_held_atom()
	task_disk?.forceMove(drop_location())
	task_disk = null
	unregister_task_turf_signals()
	QDEL_NULL(manipulator_arm)
	QDEL_LIST(tasks)
	id_lock = null
	return ..()

/// Dummy mob subtype that can never leave its parent.
/mob/living/simple_animal/manipulator_dummy
	name = "manipulator arm"
	invisibility = INVISIBILITY_ABSTRACT
	status_flags = GODMODE
	health = INFINITY
	maxHealth = INFINITY

/mob/living/simple_animal/manipulator_dummy/forceMove(atom/destination)
	if(destination == loc)
		return ..()
	if(istype(loc, /obj/machinery/big_manipulator))
		return
	return ..()

/mob/living/simple_animal/manipulator_dummy/Move(NewLoc, direct)
	return FALSE

/mob/living/simple_animal/manipulator_dummy/Process_Spacemove(movement_dir, movement_type)
	return FALSE

/obj/machinery/big_manipulator/New(loc)
	. = ..()
	if(interact_unlocked)
		create_dummy_user()

/obj/machinery/big_manipulator/Destroy(force)
	drop_held_atom()
	unregister_task_turf_signals()
	QDEL_NULL(task_disk)
	QDEL_NULL(manipulator_arm)
	QDEL_NULL(dummy_user)
	QDEL_LIST(tasks)
	id_lock = null
	return ..()

/obj/machinery/big_manipulator/Moved(atom/old_loc, movement_dir, forced, list/old_locs)
	. = ..()
	if(dummy_user && dummy_user.loc != src)
		dummy_user.forceMove(src)

/// Creates the dummy user for interact attackby.
/obj/machinery/big_manipulator/proc/create_dummy_user()
	if(dummy_user)
		return
	dummy_user = new /mob/living/simple_animal/manipulator_dummy(src)
	ADD_TRAIT(dummy_user, TRAIT_PACIFISM, "manipulator")

/// Removes an invalid task from the list.
/obj/machinery/big_manipulator/proc/remove_invalid_task(datum/manipulator_task/task)
	if(!task)
		return
	tasks -= task
	qdel(task)

/obj/machinery/big_manipulator/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		return FALSE

	balloon_alert(user, "overloaded")
	obj_flags |= EMAGGED
	harm_unlocked = TRUE
	interact_unlocked = TRUE
	create_dummy_user()

	return TRUE

/obj/machinery/big_manipulator/wrench_act(mob/living/user, obj/item/tool)
	default_unfasten_wrench(user, tool, time = 1 SECONDS)
	return TRUE

/obj/machinery/big_manipulator/can_be_unfasten_wrench(mob/user, silent)
	if(on || stopping)
		to_chat(user, span_warning("[src] is activated!"))
		return FAILED_UNFASTEN
	return ..()

/obj/machinery/big_manipulator/default_unfasten_wrench(mob/user, obj/item/wrench, time)
	. = ..()
	if(. == SUCCESSFUL_UNFASTEN)
		if(anchored)
			validate_all_tasks()

/obj/machinery/big_manipulator/screwdriver_act(mob/living/user, obj/item/tool)
	if(!(tool.tool_behaviour == TOOL_SCREWDRIVER))
		return FALSE
	playsound(loc, 'sound/items/screwdriver.ogg', 50, 1)
	panel_open = !panel_open
	update_icon()
	to_chat(user, panel_open ? span_notice("You unscrew the maintenance panel of [src].") : span_notice("You screw the maintenance panel of [src] back on."))
	return TRUE

/obj/machinery/big_manipulator/crowbar_act(mob/living/user, obj/item/tool)
	return default_deconstruction_crowbar(tool)

/obj/machinery/big_manipulator/attackby(obj/item/some_item, mob/user, params)
	if(istype(some_item, /obj/item/disk/manipulator))
		if(on || stopping)
			balloon_alert(user, "turn it off first!")
			return
		if(task_disk)
			task_disk.forceMove(drop_location())
			task_disk = null
		if(!user.transferItemToLoc(some_item, src))
			return
		task_disk = some_item
		balloon_alert(user, "disk inserted")
		SStgui.update_uis(src)
		return

	if(panel_open && is_wire_tool(some_item))
		wires.interact(user)
		return

	if(isidcard(some_item))
		if(!id_lock)
			id_lock = WEAKREF(some_item)
			balloon_alert(user, "successfully locked")
			return
		var/obj/item/card/id/resolve_id = id_lock.resolve()
		if(some_item != resolve_id)
			balloon_alert(user, "locked by another id")
			return
		id_lock = null
		balloon_alert(user, "successfully unlocked")
		return

	return ..()

/obj/machinery/big_manipulator/RefreshParts()
	. = ..()
	process_upgrades()

/// Attaching the arm effect to the core.
/obj/machinery/big_manipulator/proc/create_manipulator_arm()
	manipulator_arm = new /obj/effect/big_manipulator_arm(src)
	manipulator_arm.dir = NORTH
	vis_contents += manipulator_arm

/obj/machinery/big_manipulator/proc/toggle_power_state(mob/user)
	var/newly_on = !on

	if(!user)
		on = newly_on
		return

	if(newly_on)
		if(!powered())
			balloon_alert(user, "no power!")
			return

		if(!anchored)
			balloon_alert(user, "anchor first!")
			return

		validate_all_tasks()

		on = newly_on
		SStgui.update_uis(src)
		if(current_task)
			step_tasks()
		else
			try_kickstart(user)

	else
		on = newly_on
		next_cycle_scheduled = FALSE
		unregister_task_turf_signals()
		waiting_for_signal = FALSE
		SStgui.update_uis(src)

/// Validates all cargo tasks, removing those on closed turfs.
/obj/machinery/big_manipulator/proc/validate_all_tasks()
	for(var/datum/manipulator_task/cargo/cargo_task in tasks)
		if(!cargo_task.is_valid())
			tasks -= cargo_task
			qdel(cargo_task)

/// Attempts to press the power button.
/obj/machinery/big_manipulator/proc/try_press_on(mob/living/user)
	if(power_access_wire_cut)
		balloon_alert(user, "unresponsive!")
		return

	if(stopping)
		balloon_alert(user, "stopping in progress!")
		return

	toggle_power_state(user)
	if(on)
		balloon_alert(user, "activated")
	else
		balloon_alert(user, "deactivated")

/obj/machinery/big_manipulator/ui_interact(mob/user, datum/tgui/ui)
	if(id_lock)
		to_chat(user, span_warning("[src] is locked behind ID authentication!"))
		ui?.close()
		return
	if(!anchored)
		to_chat(user, span_warning("[src] isn't attached to the ground!"))
		ui?.close()
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "BigManipulator")
		ui.open()

/obj/machinery/big_manipulator/ui_data(mob/user)
	var/list/data = list()
	data["active"] = on
	data["stopping"] = stopping
	data["speed_multiplier"] = speed_multiplier
	data["min_speed_multiplier"] = min_speed_multiplier
	data["max_speed_multiplier"] = max_speed_multiplier
	data["manipulator_position"] = "[x],[y]"
	data["tasking_strategy"] = tasking_strategy
	data["disk_inserted"] = !isnull(task_disk)
	data["disk_read_only"] = task_disk?.read_only
	data["disk_task_count"] = length(task_disk?.tasks_data)
	data["harm_unlocked"] = harm_unlocked
	data["interact_unlocked"] = interact_unlocked

	var/list/tasks_data = list()
	for(var/datum/manipulator_task/task as anything in tasks)
		var/list/td = list()
		td["name"] = task.name
		td["id"] = REF(task)

		if(istype(task, /datum/manipulator_task/cargo/pickup))
			td["task_type"] = TASK_TYPE_PICKUP
			var/datum/manipulator_task/cargo/pickup/t = task
			td["turf"] = "[t.offset_dx],[t.offset_dy]"
			td["pickup_eagerness"] = t.pickup_eagerness

		else if(istype(task, /datum/manipulator_task/cargo/dropoff_base/drop))
			td["task_type"] = TASK_TYPE_DROP
			var/datum/manipulator_task/cargo/dropoff_base/drop/t = task
			td["turf"] = "[t.offset_dx],[t.offset_dy]"
			td["overflow_status"] = t.overflow_status

		else if(istype(task, /datum/manipulator_task/cargo/dropoff_base/throw))
			td["task_type"] = TASK_TYPE_THROW
			var/datum/manipulator_task/cargo/dropoff_base/throw/t = task
			td["turf"] = "[t.offset_dx],[t.offset_dy]"
			td["throw_range"] = t.throw_range

		else if(istype(task, /datum/manipulator_task/simple/wait))
			td["task_type"] = TASK_TYPE_WAIT
			var/datum/manipulator_task/simple/wait/t = task
			td["time"] = t.time_seconds

		else if(istype(task, /datum/manipulator_task/harm))
			td["task_type"] = TASK_TYPE_HARM
			var/datum/manipulator_task/harm/t = task
			td["harm_dir"] = t.harm_dir
			td["turf"] = t.harm_dir

		else if(istype(task, /datum/manipulator_task/interact))
			td["task_type"] = TASK_TYPE_INTERACT
			var/datum/manipulator_task/interact/t = task
			td["harm_dir"] = t.harm_dir
			td["turf"] = t.harm_dir

		tasks_data += list(td)

	data["tasks_data"] = tasks_data
	return data

/obj/machinery/big_manipulator/ui_act(action, params, datum/tgui/ui)
	. = ..()
	if(.)
		return

	switch(action)
		if("run_cycle")
			try_press_on(ui.user)
			return TRUE

		if("drop_held_atom")
			drop_held_atom()
			return TRUE

		if("create_task")
			create_new_task(ui.user, params["task_type"])
			maybe_wake()
			return TRUE

		if("reset_tasking_index")
			master_tasking.current_index = 1
			balloon_alert(ui.user, "tasking index reset")
			maybe_wake()
			return TRUE

		if("cycle_tasking_strategy")
			var/new_strategy = params["new_strategy"]
			if(new_strategy in list(TASKING_SEQUENTIAL, TASKING_STRICT))
				tasking_strategy = new_strategy
				update_strategies()
			maybe_wake()
			return TRUE

		if("adjust_task_param")
			var/success = adjust_param_for_task(params["taskId"], params["param"], params["value"], ui.user)
			if(success)
				maybe_wake()
			return success

		if("disk_eject")
			return eject_task_disk(ui.user)

		if("disk_read")
			if(read_disk_tasks(ui.user))
				maybe_wake()
			return TRUE

		if("disk_write")
			return write_disk_tasks(ui.user)

		if("disk_clear")
			return clear_disk_tasks(ui.user)

/obj/machinery/big_manipulator/proc/eject_task_disk(mob/user)
	if(on || stopping)
		balloon_alert(user, "turn it off first!")
		return FALSE
	if(!task_disk)
		return FALSE
	var/obj/item/disk/manipulator/ejectable_disk = task_disk
	task_disk = null
	if(istype(user) && user.put_in_hands(ejectable_disk))
		balloon_alert(user, "disk ejected")
	else
		ejectable_disk.forceMove(drop_location())
		balloon_alert(user, "disk dropped")
	SStgui.update_uis(src)
	return TRUE

/obj/machinery/big_manipulator/proc/clear_disk_tasks(mob/user)
	if(on || stopping)
		balloon_alert(user, "turn it off first!")
		return FALSE
	if(!task_disk)
		return FALSE
	if(task_disk.read_only)
		balloon_alert(user, "disk protected")
		return FALSE
	task_disk.set_tasks(list())
	balloon_alert(user, "cleared")
	SStgui.update_uis(src)
	return TRUE

/obj/machinery/big_manipulator/proc/write_disk_tasks(mob/user)
	if(on || stopping)
		balloon_alert(user, "turn it off first!")
		return FALSE
	if(!task_disk)
		return FALSE
	if(task_disk.read_only)
		balloon_alert(user, "disk protected")
		return FALSE

	var/list/out = list()
	for(var/datum/manipulator_task/task as anything in tasks)
		out += list(task.serialize_task())

	task_disk.set_tasks(out)
	balloon_alert(user, "written")
	SStgui.update_uis(src)
	return TRUE

/obj/machinery/big_manipulator/proc/read_disk_tasks(mob/user)
	if(on || stopping)
		balloon_alert(user, "turn it off first!")
		return FALSE
	if(!task_disk)
		return FALSE

	QDEL_LIST(tasks)
	tasks = list()
	current_task = null

	var/turf/base = get_turf(src)
	var/obj/item/stock_parts/manipulator/locate_manipulator = locate() in component_parts
	var/manipulator_tier = locate_manipulator ? locate_manipulator.rating : 1

	for(var/list/task_data as anything in task_disk.tasks_data)
		if(length(tasks) >= interaction_point_limit)
			break
		if(!islist(task_data))
			continue
		var/task_type = task_data["type"]
		if(!ispath(task_type, /datum/manipulator_task))
			continue
		var/datum/manipulator_task/new_task
		if(ispath(task_type, /datum/manipulator_task/cargo))
			if(!base)
				continue
			var/list/offset = task_data["offset"]
			if(!islist(offset))
				continue
			var/dx = offset["dx"]
			var/dy = offset["dy"]
			if(!isnum(dx) || !isnum(dy))
				continue
			if(dx < -1 || dx > 1 || dy < -1 || dy > 1)
				continue
			if(dx == 0 && dy == 0)
				continue
			var/turf/target_turf = locate(base.x + dx, base.y + dy, base.z)
			if(!target_turf || isclosedturf(target_turf))
				continue
			new_task = new task_type(target_turf, manipulator_tier, serialized_data = task_data)
			if(istype(new_task, /datum/manipulator_task/cargo))
				var/datum/manipulator_task/cargo/c = new_task
				c.offset_dx = dx
				c.offset_dy = dy
		else
			new_task = new task_type(serialized_data = task_data)
		if(!new_task || QDELETED(new_task))
			continue
		tasks += new_task

	process_upgrades()
	validate_all_tasks()
	balloon_alert(user, "loaded")
	SStgui.update_uis(src)
	return TRUE

/obj/machinery/big_manipulator/proc/adjust_param_for_task(task_ref, param, value, mob/user)
	if(!param)
		return FALSE

	var/datum/manipulator_task/target_task = locate(task_ref) in tasks
	if(!target_task)
		return FALSE

	switch(param)
		if("set_name")
			if(!value)
				return FALSE
			target_task.name = sanitize_name(value)
			return TRUE

		if("set_wait_time")
			if(!istype(target_task, /datum/manipulator_task/simple/wait))
				return FALSE
			var/datum/manipulator_task/simple/wait/t = target_task
			var/num_value = text2num(value)
			if(isnull(num_value))
				return FALSE
			t.time_seconds = clamp(num_value, 1, 60)
			return TRUE

		if("remove_task")
			tasks.Remove(target_task)
			qdel(target_task)
			return TRUE

		if("move_up")
			var/idx = tasks.Find(target_task)
			if(idx <= 1)
				return FALSE
			tasks.Swap(idx, idx - 1)
			return TRUE

		if("move_down")
			var/idx = tasks.Find(target_task)
			if(idx >= length(tasks))
				return FALSE
			tasks.Swap(idx, idx + 1)
			return TRUE

		if("move_to")
			// Harm tasks: map numpad buttons to 8 directions.
			if(istype(target_task, /datum/manipulator_task/harm))
				var/datum/manipulator_task/harm/harm_task = target_task
				var/button_number = text2num(value)
				switch(button_number)
					if(1)
						harm_task.harm_dir = NORTHWEST
					if(2)
						harm_task.harm_dir = NORTH
					if(3)
						harm_task.harm_dir = NORTHEAST
					if(4)
						harm_task.harm_dir = WEST
					if(6)
						harm_task.harm_dir = EAST
					if(7)
						harm_task.harm_dir = SOUTHWEST
					if(8)
						harm_task.harm_dir = SOUTH
					if(9)
						harm_task.harm_dir = SOUTHEAST
					else
						return FALSE
				return TRUE
			// Interact tasks: map numpad buttons to 8 directions.
			if(istype(target_task, /datum/manipulator_task/interact))
				var/datum/manipulator_task/interact/interact_task = target_task
				var/button_number = text2num(value)
				switch(button_number)
					if(1)
						interact_task.harm_dir = NORTHWEST
					if(2)
						interact_task.harm_dir = NORTH
					if(3)
						interact_task.harm_dir = NORTHEAST
					if(4)
						interact_task.harm_dir = WEST
					if(6)
						interact_task.harm_dir = EAST
					if(7)
						interact_task.harm_dir = SOUTHWEST
					if(8)
						interact_task.harm_dir = SOUTH
					if(9)
						interact_task.harm_dir = SOUTHEAST
					else
						return FALSE
				return TRUE
			// Cargo tasks: move turf position.
			if(!istype(target_task, /datum/manipulator_task/cargo))
				return FALSE
			var/datum/manipulator_task/cargo/cargo_task = target_task
			var/button_number = text2num(value)
			if(button_number < 1 || button_number > 9)
				return FALSE
			var/dx = ((button_number - 1) % 3) - 1
			var/dy = 1 - round((button_number - 1) / 3)
			var/turf/new_turf = locate(x + dx, y + dy, z)
			if(!new_turf || isclosedturf(new_turf))
				return FALSE
			cargo_task.interaction_turf = new_turf
			cargo_task.offset_dx = dx
			cargo_task.offset_dy = dy
			return TRUE

		if("cycle_pickup_eagerness")
			if(!istype(target_task, /datum/manipulator_task/cargo/pickup))
				return FALSE
			var/datum/manipulator_task/cargo/pickup/cycle_target_task = target_task
			cycle_target_task.pickup_eagerness = cycle_value(cycle_target_task.pickup_eagerness, list(PICKUP_CAN_WAIT, PICKUP_EAGER))
			return TRUE

		if("cycle_overflow_status")
			if(!istype(target_task, /datum/manipulator_task/cargo/dropoff_base/drop))
				return FALSE
			var/datum/manipulator_task/cargo/dropoff_base/drop/cycle_target_task = target_task
			cycle_target_task.overflow_status = cycle_value(cycle_target_task.overflow_status, list(POINT_OVERFLOW_ALLOWED, POINT_OVERFLOW_HELD, POINT_OVERFLOW_FORBIDDEN))
			return TRUE

		if("cycle_throw_range")
			if(!istype(target_task, /datum/manipulator_task/cargo/dropoff_base/throw))
				return FALSE
			var/datum/manipulator_task/cargo/dropoff_base/throw/cycle_target_task = target_task
			cycle_target_task.throw_range = cycle_value(cycle_target_task.throw_range, list(1, 2, 3, 4, 5, 6, 7))
			return TRUE

		if("cycle_harm_dir")
			if(!istype(target_task, /datum/manipulator_task/harm))
				return FALSE
			var/datum/manipulator_task/harm/cycle_target_task = target_task
			cycle_target_task.harm_dir = cycle_value(cycle_target_task.harm_dir, list(NORTH, EAST, SOUTH, WEST))
			return TRUE

/// Cycles the given value in the given list.
/obj/machinery/big_manipulator/proc/cycle_value(current_value, list/possible_values)
	var/current_index = possible_values.Find(current_value)
	if(current_index == 0)
		return possible_values[1]
	return possible_values[(current_index % length(possible_values)) + 1]

/// Retries the task loop if we're waiting for a signal and the machine is on.
/obj/machinery/big_manipulator/proc/maybe_wake()
	if(on && !stopping && waiting_for_signal)
		something_happened()

/obj/machinery/big_manipulator/proc/update_strategies()
	master_tasking = create_strategy(tasking_strategy)

/obj/machinery/big_manipulator/proc/create_strategy(strategy_mode)
	switch(strategy_mode)
		if(TASKING_SEQUENTIAL)
			return new /datum/tasking_strategy/sequential()
		if(TASKING_STRICT)
			return new /datum/tasking_strategy/strict()
	return new /datum/tasking_strategy/sequential()
