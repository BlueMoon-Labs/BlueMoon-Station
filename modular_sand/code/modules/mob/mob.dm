// Configuration defines
#define PROTOLOCK_DURING_LOWPOP CONFIG_GET(flag/protolock_during_lowpop)
#define PROTOLOCK_ALL_ACCESS CONFIG_GET(flag/protolock_all_access)
#define PROTOLOCK_DURING_CODERED CONFIG_GET(flag/protolock_during_codered)

// Only Clients should have a panel for them, okay?
/mob/Login()
	. = ..()
	if(!client)
		return
	if(!client.disclaimer_shown && !client.prefs?.bm_disclaimer_accepted)
		client.disclaimer_shown = TRUE
		addtimer(CALLBACK(client, TYPE_PROC_REF(/client, show_disclaimer), TRUE), 2 SECONDS)
	AddComponent(/datum/component/interaction_menu_granter)

/mob/Logout()
	qdel(GetComponent(/datum/component/interaction_menu_granter))
	. = ..()

/mob/Initialize(mapload)
	. = ..()
	register_context()

/mob/add_context(atom/source, list/context, obj/item/held_item, mob/living/user)
	. = ..()
	if(user.GetComponent(/datum/component/interaction_menu_granter))
		LAZYSET(context[SCREENTIP_CONTEXT_CTRL_SHIFT_LMB], INTENT_ANY, "Взаимодействовать")
		return CONTEXTUAL_SCREENTIP_SET

///Adjust the thirst of a mob
/mob/proc/adjust_thirst(change, max = THIRST_LEVEL_THRESHOLD)
	thirst = clamp(thirst + change, 0, max)

/mob/proc/set_thirst(change)
	thirst = max(0, change)

/proc/production_staff_below_minimum(positions, minimum_staff)
	// Смерть и отключение не освобождают должность. Уход в крио освобождает её через SSjob.FreeRole().
	if(istext(positions))
		var/datum/job/job = SSjob.GetJob(positions)
		return (job?.current_positions || 0) < minimum_staff

	if(!islist(positions))
		return FALSE

	var/staff_count = 0
	for(var/job_title in positions)
		var/datum/job/job = SSjob.GetJob(job_title)
		if(!job)
			continue
		staff_count += job.current_positions
		if(staff_count >= minimum_staff)
			return FALSE
	return TRUE

/proc/is_production_understaffed(obj/machinery/machine_target)
	if(PROTOLOCK_DURING_LOWPOP)
		return FALSE

	var/minimum_staff = CONFIG_GET(number/protolock_min_staff)
	if(isnull(minimum_staff))
		// Совместимость с конфигами до появления порога по отделам.
		return !CONFIG_GET(flag/jobs_have_minimal_access)
	if(minimum_staff <= 0)
		return FALSE

	var/obj/machinery/rnd/production/production = machine_target
	if(!istype(production))
		return istype(machine_target, /obj/machinery/mecha_part_fabricator) && production_staff_below_minimum("Roboticist", minimum_staff = 1)
	switch(production.allowed_department_flags & ~DEPARTMENTAL_FLAG_ALL)
		if(DEPARTMENTAL_FLAG_ENGINEERING)
			return production_staff_below_minimum(GLOB.engineering_positions, minimum_staff)
		if(DEPARTMENTAL_FLAG_MEDICAL)
			return production_staff_below_minimum(GLOB.medical_positions, minimum_staff)
		if(DEPARTMENTAL_FLAG_CARGO)
			return production_staff_below_minimum(GLOB.supply_positions, minimum_staff)
		if(DEPARTMENTAL_FLAG_SCIENCE)
			// У принтера робототехники тот же отдел, что и у научного принтера.
			if(istype(production, /obj/machinery/rnd/production/circuit_imprinter/department/science/robotic))
				return production_staff_below_minimum("Roboticist", minimum_staff = 1)
			return production_staff_below_minimum(GLOB.science_positions, minimum_staff)
		if(DEPARTMENTAL_FLAG_SECURITY)
			return production_staff_below_minimum(GLOB.security_positions, minimum_staff)
		if(DEPARTMENTAL_FLAG_SERVICE)
			// Общий список гражданских включает и тех, кто не работает в сервисе.
			var/static/list/service_positions
			service_positions ||= GLOB.civilian_positions - list("Assistant", "Prisoner", "Stowaway")
			return production_staff_below_minimum(service_positions, minimum_staff)
	return FALSE

/mob/proc/can_use_production(obj/machinery/machine_target)
	//Makes the protolocks able to be disabled
	if(PROTOLOCK_ALL_ACCESS)
		return PROTOLOCK_ACCESS_NORMAL

	// RedCode and above
	if(PROTOLOCK_DURING_CODERED && GLOB.security_level >= SEC_LEVEL_RED && is_station_level(machine_target.z))
		return PROTOLOCK_ACCESS_CODERED

	// Сотруднику с доступом не нужно пересчитывать состав отдела.
	if(machine_target.allowed(src))
		return PROTOLOCK_ACCESS_NORMAL

	if(is_production_understaffed(machine_target))
		return PROTOLOCK_ACCESS_LOWPOP

	// Define user ID card
	var/obj/item/card/id/user_id = get_idcard()

	// Check if ID card was found
	if(!istype(user_id))
		return FALSE

	// Check for Captain
	if(ACCESS_CAPTAIN in user_id.access)
		// Allow usage
		return PROTOLOCK_ACCESS_CAPTAIN

	// Check for ORM access
	if(ACCESS_MINERAL_STOREROOM in user_id.access)
		// Allow use
		return PROTOLOCK_ACCESS_MINERAL

	// User has no access
	return FALSE

/mob/proc/can_use_production_topic(obj/machinery/rnd/production/machine_target, action)
	// Basic actions that are always permitted
	// This includes syncing research
	if((machine_target.obj_flags & EMAGGED) || action == "sync_research")
		return TRUE

	// Define user's access type
	var/user_access = src.can_use_production(machine_target)

	// Switch result based on access type
	// This currently doesn't do anything special
	switch(user_access)
		// Type: Low population
		if(PROTOLOCK_ACCESS_LOWPOP)
			return TRUE

		// Type: Code red unlock
		if(PROTOLOCK_ACCESS_CODERED)
			return TRUE

		// Type: Standard
		if(PROTOLOCK_ACCESS_NORMAL)
			return TRUE

		// Type: Captain
		if(PROTOLOCK_ACCESS_CAPTAIN)
			return TRUE

		// Type: Mineral / ORM
		if(PROTOLOCK_ACCESS_MINERAL)
			// Check if permitted topic
			if(action == "remove_mat")
				return TRUE

	// Default to false
	return FALSE

/mob/proc/can_use_mechfab_topic(obj/machinery/mecha_part_fabricator/machine_target, action)
	// Basic actions that are always permitted
	if((machine_target.obj_flags & EMAGGED) || action == "sync_rnd")
		return TRUE

	// Define user's access type
	var/user_access = src.can_use_production(machine_target)

	// Switch result based on access type
	// This currently doesn't do anything special
	switch(user_access)
		// Type: Low population
		if(PROTOLOCK_ACCESS_LOWPOP)
			return TRUE

		// Type: Standard
		if(PROTOLOCK_ACCESS_NORMAL)
			return TRUE

		// Type: Code red unlock
		if(PROTOLOCK_ACCESS_CODERED)
			return TRUE

		// Type: Captain
		if(PROTOLOCK_ACCESS_CAPTAIN)
			return TRUE

		// Type: Mineral / ORM
		if(PROTOLOCK_ACCESS_MINERAL)
			// Check if permitted topic
			if(action == "remove_mat")
				return TRUE

			// Topic prohibited
			// Deny usage
			else
				return FALSE

	// Default to false
	return FALSE

#undef PROTOLOCK_DURING_LOWPOP
#undef PROTOLOCK_ALL_ACCESS
#undef PROTOLOCK_DURING_CODERED
