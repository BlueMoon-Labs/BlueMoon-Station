/client/proc/manipulate_organs(mob/living/carbon/C = null)
	set name = "Manipulate Organs"
	set category = "Debug.9) Debug Verbs"
	if(!check_rights(0))
		return
	var/datum/admins/action_holder = holder
	if(isnull(C))
		if(!check_rights(0))
			return
		var/datum/admins/target_holder = holder
		var/list/targets = list()
		for(var/mob/living/carbon/target in world)
			targets += target
		C = tgui_input_list(src, "Выберите моба.", "Управление органами", targets)
		if(QDELETED(C) || !target_holder?.can_continue_admin_action(src, 0))
			return
	var/operation = tgui_input_list(usr, "Выберите операцию с органами.", "Управление органами", list("add organ", "add implant", "drop organ/implant", "remove organ/implant", "cancel"), "cancel", localize = TRUE)
	if(!operation || QDELETED(C) || !action_holder?.can_continue_admin_action(src, 0))
		return

	var/list/organs = list()
	switch(operation)
		if("add organ")
			for(var/path in subtypesof(/obj/item/organ))
				var/dat = replacetext("[path]", "/obj/item/organ/", ":")
				organs[dat] = path

			var/obj/item/organ/organ = tgui_input_list(usr, "Выберите тип органа:", "Управление органами", organs)
			if(!organ || QDELETED(C) || !action_holder?.can_continue_admin_action(src, 0))
				return
			organ = organs[organ]
			organ = new organ
			organ.Insert(C)
			log_admin("[key_name(usr)] has added organ [organ.type] to [key_name(C)]")
			message_admins("[key_name_admin(usr)] has added organ [organ.type] to [ADMIN_LOOKUPFLW(C)]")

		if("add implant")
			for(var/path in subtypesof(/obj/item/implant))
				var/dat = replacetext("[path]", "/obj/item/implant/", ":")
				organs[dat] = path

			var/obj/item/implant/organ = tgui_input_list(usr, "Выберите тип импланта:", "Управление органами", organs)
			if(!organ || QDELETED(C) || !action_holder?.can_continue_admin_action(src, 0))
				return
			organ = organs[organ]
			organ = new organ
			organ.implant(C)
			log_admin("[key_name(usr)] has added implant [organ.type] to [key_name(C)]")
			message_admins("[key_name_admin(usr)] has added implant [organ.type] to [ADMIN_LOOKUPFLW(C)]")

		if("drop organ/implant", "remove organ/implant")
			var/list/anatomy = C.installed_anatomy()
			var/list/seen = list()
			for(var/slot in anatomy)
				var/obj/item/device = anatomy[slot]
				if(QDELETED(device) || (device in seen))
					continue
				seen += device
				organs["[device.name] — [C.anatomy_location(slot, device)] ([device.type])"] = device

			for(var/X in C.implants)
				var/obj/item/implant/I = X
				organs["[I.name] ([I.type])"] = I

			var/obj/item/organ = tgui_input_list(usr, "Выберите орган или имплант:", "Управление органами", organs)
			if(!organ || QDELETED(C) || !action_holder?.can_continue_admin_action(src, 0))
				return
			organ = organs[organ]
			if(QDELETED(organ) || (!(organ in seen) && !(organ in C.implants)))
				return
			var/device_slot
			for(var/slot in anatomy)
				if(anatomy[slot] == organ && C.get_anatomy_item(slot) == organ)
					device_slot = slot
					break
			var/obj/item/organ/O
			var/obj/item/implant/I

			if(organ == C.consciousness_carrier)
				if(C.remove_consciousness_carrier() != organ)
					return
			else if(device_slot && C.dna?.species?.organ_sockets?[device_slot])
				var/datum/component/organ_socket/socket = C.get_organ_socket(device_slot)
				if(socket?.disconnect() != organ)
					return
			else if(isorgan(organ))
				O = organ
				if(O.owner != C)
					return
				O.Remove()
				if(O.owner)
					return
			else
				I = organ
				if(!istype(I) || I.imp_in != C)
					return
				I.removed(C)

			if(QDELETED(organ) || QDELETED(C))
				return
			organ.forceMove(get_turf(C))
			log_admin("[key_name(usr)] has removed [organ.type] from [key_name(C)]")
			message_admins("[key_name_admin(usr)] has removed [organ.type] from [ADMIN_LOOKUPFLW(C)]")

			if(operation == "remove organ/implant")
				qdel(organ)
			else if(I) // Put the implant in case.
				var/obj/item/implantcase/case = new(get_turf(C))
				case.imp = I
				I.forceMove(case)
				case.update_icon()
