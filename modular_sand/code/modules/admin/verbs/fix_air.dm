// Proc taken from yogstation, credit to nichlas0010 for the original
/client/proc/fix_air(turf/open/T = null)
	set name = "Fix Air"
	set category = "Admin"
	set desc = "Восстанавливает атмосферу в указанном радиусе."
	if(isnull(T))
		if(!check_rights(R_ADMIN))
			return
		var/datum/admins/target_holder = holder
		var/list/targets = list()
		for(var/turf/open/target in world)
			targets += target
			CHECK_TICK
		T = tgui_input_list(src, "Выберите открытый тайл.", "Восстановление атмосферы", targets)
		if(QDELETED(T) || !target_holder?.can_continue_admin_action(src, R_ADMIN))
			return

	if(!holder)
		to_chat(src, "Only administrators may use this command.", confidential = TRUE)
		return

	if(check_rights(R_ADMIN, TRUE))
		var/range = tgui_input_number(usr, "Укажите радиус:", "Радиус", 2)
		if(isnull(range))
			return
		message_admins("[key_name_admin(usr)] fixed air with range [range] at [ADMIN_VERBOSEJMP(T)]")
		log_game("[key_name_admin(usr)] fixed air with range [range] at [AREACOORD(T)]")
		var/datum/gas_mixture/GM = new
		for(var/turf/open/F in range(range, T))
			if(F.blocks_air)
			//skip walls
				continue
			GM.parse_gas_string(F.initial_gas_mix)
			F.copy_air(GM)
