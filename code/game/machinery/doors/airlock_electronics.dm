/obj/item/electronics/airlock
	name = "airlock electronics"
	req_access = list(ACCESS_MAINT_TUNNELS)
	custom_price = PRICE_CHEAP
	/// A list of all granted accesses
	var/list/accesses = list()
	/// If the airlock should require ALL or only ONE of the listed accesses
	var/one_access = 0
	/// Unrestricted sides, or sides of the airlock that will open regardless of access
	var/unres_sides = 0
	///what name are we passing to the finished airlock
	var/passed_name
	/// A holder of the electronics, in case of them working as an integrated part
	var/holder

/obj/item/electronics/airlock/Destroy()
	accesses = null
	holder = null
	return ..()

/obj/item/electronics/airlock/examine(mob/user)
	. = ..()
	. += "<span class='notice'>Has a neat <i>selection menu</i> for modifying airlock access levels.</span>"
	// Электроника ставится не только в дверь: шкаф с ней становится запирающимся,
	// и единственное место, где об этом можно узнать - вот эта строка.
	. += "<span class='notice'>Ставится в дверь или прикладывается к шкафу, чтобы навесить на него замок с этим же доступом.</span>"

/**
 * Create a copy of the electronics
 * Arguments
 * * [location][atom]- the location to create the new copy in
 */
/obj/item/electronics/airlock/proc/create_copy(atom/location)
	var/obj/item/electronics/airlock/new_electronics = new(location)
	new_electronics.accesses = accesses.Copy()
	new_electronics.one_access = one_access
	new_electronics.unres_sides = unres_sides
	new_electronics.passed_name = passed_name
	return new_electronics

/obj/item/electronics/airlock/ui_state(mob/user)
	return GLOB.hands_state

/obj/item/electronics/airlock/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AirlockElectronics", name)
		ui.open()

/obj/item/electronics/airlock/ui_static_data(mob/user)
	var/list/data = list()
	var/list/regions = list()
	for(var/i in 1 to 7)
		var/list/accesses = list()
		for(var/access in get_region_accesses(i))
			if (get_access_desc(access))
				accesses += list(list(
					"desc" = replacetext(get_access_desc(access), "&nbsp", " "),
					"ref" = access,
				))

		regions += list(list(
			"name" = get_region_accesses_name(i),
			"regid" = i,
			"accesses" = accesses
		))

	data["regions"] = regions
	return data

/obj/item/electronics/airlock/ui_data()
	var/list/data = list()
	data["accesses"] = accesses
	data["oneAccess"] = one_access
	data["unres_direction"] = unres_sides
	data["passedName"] = passed_name
	return data

///shared by rcd & airlock electronics
/obj/item/electronics/airlock/proc/do_action(action, list/params)
	switch(action)
		if("clear_all")
			accesses = list()
			one_access = 0
		if("grant_all")
			accesses = get_all_accesses()
		if("one_access")
			one_access = !one_access
		if("set")
			var/access = text2num(params["access"])
			if (!(access in accesses))
				accesses += access
			else
				accesses -= access
		if("direc_set")
			var/unres_direction = text2num(params["unres_direction"])
			unres_sides ^= unres_direction //XOR, toggles only the bit that was clicked
		if("set_name")
			var/new_name = trim("[params["name"]]", MAX_NAME_LEN)
			passed_name = new_name
		if("grant_region")
			var/region = text2num(params["region"])
			if(isnull(region))
				return
			accesses |= get_region_accesses(region)
		if("deny_region")
			var/region = text2num(params["region"])
			if(isnull(region))
				return
			accesses -= get_region_accesses(region)

/obj/item/electronics/airlock/ui_act(action, params)
	if(..())
		return
	do_action(action, params)
	return TRUE

/obj/item/electronics/airlock/ui_host()
	if(holder)
		return holder
	return src
