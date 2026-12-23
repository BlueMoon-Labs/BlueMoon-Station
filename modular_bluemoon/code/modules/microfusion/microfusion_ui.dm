/obj/item/gun/microfusion/ui_state(mob/user)
	return GLOB.hands_state

/obj/item/gun/microfusion/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "MicrofusionGunControl", name)
		ui.open()

/obj/item/gun/microfusion/AltClick(mob/user)
	if(user.is_holding(src))
		ui_interact(user)
		return
	return ..()

/obj/item/gun/microfusion/ui_data(mob/user)
	var/list/data = list(
		"gun_name" = name,
		"gun_desc" = desc,
		"gun_heat_dissipation" = heat_dissipation_bonus,
		"cell" = null,
		"emitter" = null,
	)
	if(cell)
		var/list/cell_attachments = list()
		for(var/obj/item/microfusion_cell_attachment/attachment as anything in cell.attachments)
			cell_attachments += attachment.name
		data["cell"] = list(
			"name" = capitalize(cell.name),
			"charge" = round(cell.charge, 0.1),
			"max_charge" = cell.maxcharge,
			"meltdown" = cell.meltdown,
			"attachments" = cell_attachments,
		)
	if(phase_emitter)
		data["emitter"] = list(
			"name" = capitalize(phase_emitter.name),
			"integrity" = round(phase_emitter.integrity, 0.1),
			"max_integrity" = initial(phase_emitter.integrity),
			"current_heat" = round(phase_emitter.current_heat, 0.1),
			"max_heat" = phase_emitter.max_heat,
			"heat_percent" = phase_emitter.get_heat_percent(),
			"throttle_percentage" = phase_emitter.throttle_percentage,
			"heat_dissipation" = phase_emitter.heat_dissipation,
			"damaged" = phase_emitter.damaged,
			"hacked" = phase_emitter.hacked,
			"process_time" = phase_emitter.fire_delay,
			"cooling_system" = phase_emitter.cooling_system,
			"cooling_system_rate" = phase_emitter.cooling_system_rate,
		)
	var/list/gun_attachments = list()
	for(var/obj/item/microfusion_gun_attachment/attachment as anything in attachments)
		gun_attachments += list(list(
			"name" = capitalize(attachment.name),
			"desc" = attachment.desc,
			"slot" = capitalize(attachment.slot),
			"can_set_color" = istype(attachment, /obj/item/microfusion_gun_attachment/rgb),
			"ref" = REF(attachment),
		))
	data["attachments"] = gun_attachments
	return data

/obj/item/gun/microfusion/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = ui.user
	if(ui_status(user, state) != UI_INTERACTIVE || !can_modify_parts(user))
		return TRUE
	switch(action)
		if("eject_cell")
			return eject_part(cell, user)
		if("eject_emitter")
			return eject_part(phase_emitter, user)
		if("toggle_cooling")
			if(!phase_emitter || phase_emitter.damaged || (!phase_emitter.cooling_system && !cell))
				return FALSE
			phase_emitter.cooling_system = !phase_emitter.cooling_system
			return TRUE
		if("overclock_emitter")
			var/obj/item/microfusion_phase_emitter/emitter = phase_emitter
			if(!emitter?.hacked || emitter.damaged)
				return FALSE
			var/throttle = tgui_input_number(user, "Задайте порог теплового ограничения (1–300%). Значения выше 100% могут повредить излучатель.", "Разгон фазового излучателя", emitter.throttle_percentage)
			if(isnull(throttle) || phase_emitter != emitter || emitter.damaged || ui_status(user, state) != UI_INTERACTIVE || !can_modify_parts(user))
				return FALSE
			emitter.throttle_percentage = clamp(round(throttle), 1, 300)
			return TRUE
		if("remove_attachment")
			var/obj/item/microfusion_gun_attachment/attachment = locate(params["attachment_ref"]) in src
			if(attachment in attachments)
				return eject_part(attachment, user)
		if("set_color")
			var/obj/item/microfusion_gun_attachment/rgb/spectrograph = locate(params["attachment_ref"]) in src
			if(istype(spectrograph) && (spectrograph in attachments))
				spectrograph.select_color(user, src)
				return TRUE
