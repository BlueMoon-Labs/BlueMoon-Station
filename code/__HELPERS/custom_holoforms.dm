// Generates a holoform appearance
// Equipment list is slot = path.
/proc/generate_custom_holoform_from_prefs(datum/preferences/prefs, list/equipment_by_slot, list/inhand_equipment, copy_job = FALSE, apply_loadout = FALSE)
	ASSERT(prefs)
	var/mob/living/carbon/human/dummy/mannequin = generate_or_wait_for_human_dummy(DUMMY_HUMAN_SLOT_HOLOFORM)
	prefs.copy_to(mannequin)
	if(apply_loadout && prefs.parent)
		SSjob.equip_loadout(prefs.parent.mob, mannequin, bypass_prereqs = TRUE, is_dummy = TRUE)
		SSjob.post_equip_loadout(prefs.parent.mob, mannequin, bypass_prereqs = TRUE, is_dummy = TRUE)
	if(copy_job)
		var/datum/job/highest = prefs.get_highest_job()
		if(highest && !istype(highest, /datum/job/ai) && !istype(highest, /datum/job/cyborg))
			highest.equip(mannequin, TRUE, preference_source = prefs.parent)

	if(length(equipment_by_slot))
		for(var/slot in equipment_by_slot)
			var/obj/item/I = new equipment_by_slot[slot]
			mannequin.equip_to_slot_if_possible(I, slot, TRUE, TRUE, TRUE, TRUE)
	if(length(inhand_equipment))
		for(var/path in inhand_equipment)
			var/obj/item/I = new path
			mannequin.equip_to_slot_if_possible(I, ITEM_SLOT_HANDS, TRUE, TRUE, TRUE, TRUE)


	// Плоские снимки обрезают прозрачные края, поэтому сохраняем их смещение относительно
	// исходного тайла и размещаем все направления на общем холсте. Иначе асимметричные
	// детали спрайта могут сместиться или обрезаться при переключении направления.
	var/list/captures = list()
	var/list/capture_offsets = list()
	var/min_x = 1
	var/min_y = 1
	var/max_x = world.icon_size
	var/max_y = world.icon_size
	for(var/direction in GLOB.cardinals)
		mannequin.setDir(direction)
		CHECK_TICK
		var/icon/capture
		var/list/icon_offsets = list("x" = 0, "y" = 0)
		try
			capture = getFlatIcon(mannequin, icon_offsets = icon_offsets)
		catch(var/exception/capture_error)
			stack_trace("custom holoform: съёмка стороны [direction] не удалась: [capture_error]")
		CHECK_TICK
		if(!capture)
			continue
		captures["[direction]"] = capture
		var/capture_x = 1 - icon_offsets["x"]
		var/capture_y = 1 - icon_offsets["y"]
		capture_offsets["[direction]"] = list(capture_x, capture_y)
		min_x = min(min_x, capture_x)
		min_y = min(min_y, capture_y)
		max_x = max(max_x, capture_x + capture.Width() - 1)
		max_y = max(max_y, capture_y + capture.Height() - 1)

	var/icon/combined = new
	var/capture_width = max_x - min_x + 1
	var/capture_height = max_y - min_y + 1
	for(var/direction_key in captures)
		var/icon/capture = captures[direction_key]
		var/list/offset = capture_offsets[direction_key]
		var/icon/aligned_capture = new
		try
			aligned_capture.Crop(1, 1, capture_width, capture_height)
			aligned_capture.Blend(capture, ICON_OVERLAY, offset[1] - min_x + 1, offset[2] - min_y + 1)
			combined.Insert(aligned_capture, dir = text2num(direction_key))
		catch(var/exception/insert_error)
			stack_trace("custom holoform: вставка стороны [direction_key] не удалась: [insert_error]")
		CHECK_TICK

	unset_busy_human_dummy(DUMMY_HUMAN_SLOT_HOLOFORM)
	return combined

/proc/process_holoform_icon_filter(icon/I, filter_type, clone = TRUE)
	if(clone)
		I = icon(I)		//Clone
	switch(filter_type)
		if(HOLOFORM_FILTER_AI)
			I = getHologramIcon(I)
		if(HOLOFORM_FILTER_STATIC)
			I = getStaticIcon(I)
		if(HOLOFORM_FILTER_PAI)
			I = getPAIHologramIcon(I)
	return I

//Prompts this client for custom holoform parameters.
/proc/user_interface_custom_holoform(client/C)
	var/datum/preferences/target_prefs = C.prefs
	if(target_prefs.path)
		var/list/characters = list()
		// Имена слотов из кэша префов: свой savefile, открытый на время input(), держал бы файл игрока.
		var/list/slot_names = target_prefs.get_slot_names()
		if(slot_names)
			for(var/slot in 1 to length(slot_names))
				var/name = slot_names[slot]
				if(name)
					characters[name] = slot
			var/chosen_name = tgui_input_list(C, "Which character do you wish to use as your appearance.", items = characters)
			if(chosen_name)
				if(C.prefs.last_custom_holoform > world.time - CUSTOM_HOLOFORM_DELAY)
					to_chat(C.mob, "<span class='boldwarning'>You are attempting to set your custom holoform too fast!</span>")
					return
				target_prefs = new(C)
				if(!target_prefs.load_character(characters[chosen_name], TRUE))
					target_prefs = C.prefs

	ASSERT(target_prefs)
	//In the future, maybe add custom path allowances a la admin create outfit but for now..
	return generate_custom_holoform_from_prefs(target_prefs, null, null, TRUE, TRUE)

//Errors go to user.
/proc/generate_custom_holoform_from_prefs_safe(datum/preferences/prefs, mob/user)
	if(user)
		if(user.client.prefs.last_custom_holoform > world.time - CUSTOM_HOLOFORM_DELAY)
			to_chat(user, "<span class='boldwarning'>You are attempting to set your custom holoform too fast!</span>")
			return
	return generate_custom_holoform_from_prefs(prefs, null, null, TRUE, TRUE)
