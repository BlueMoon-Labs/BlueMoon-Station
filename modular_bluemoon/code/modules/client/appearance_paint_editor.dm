/datum/character_setup/proc/open_accessory_paint_editor(mob/user, part)
	if(!can_open_paint_editor(user) || !istext(part) || !(part in appearance_paint_accessory_parts()) || !prefs.parent.can_have_part(part))
		return
	var/list/reference = GLOB.mutant_reference_list[part]
	var/datum/sprite_accessory/accessory = reference?[prefs.features[part]]
	if(!accessory || accessory.icon_state == "none" || !accessory.is_allowed_for(user.ckey))
		to_chat(user, span_notice("Сначала выберите стиль этой части внешности."))
		return
	var/datum/hair_paint_editor/setup/accessory/editor = new(src, part)
	show_paint_editor(user, editor)

/datum/character_setup/proc/open_marking_paint_editor(mob/user, index)
	if(!can_open_paint_editor(user) || !isnum(index) || index != round(index))
		return
	var/list/entries = markings_list()
	if(!ISINRANGE(index, 1, length(entries)))
		return
	var/list/entry = entries[index]
	if(!islist(entry) || length(entry) < 2)
		return
	var/datum/sprite_accessory/marking = GLOB.mam_body_markings_list[entry[2]]
	if(!marking || !marking.is_allowed_for(user.ckey))
		return
	var/datum/hair_paint_editor/setup/marking/editor = new(src, index, entry)
	show_paint_editor(user, editor)

/datum/hair_paint_editor/setup/accessory
	var/part

/datum/hair_paint_editor/setup/accessory/New(datum/character_setup/setup, part)
	src.part = part
	..(setup, FALSE)
	selection = part
	title = "Попиксельная раскраска: [setup.prefs.features[part]]"

/datum/hair_paint_editor/setup/accessory/current_character_state()
	var/datum/preferences/prefs = setup?.prefs
	if(!prefs || prefs.be_random_body)
		return null
	return json_encode(list(prefs.pref_species.type, prefs.chosen_limb_id, prefs.features[part], prefs.features["body_model"], prefs.features["taur"], REF(get_paint(prefs))))

/datum/hair_paint_editor/setup/accessory/prepare_preview(mob/living/carbon/human/character)
	var/list/editable = list()
	character.dna.species.handle_mutant_bodyparts(character, block_recursive_calls = TRUE, edit_part = part, editable = editable)
	if(!length(editable))
		return FALSE
	appearance_snapshot = appearance_paint_canvas(editable)
	if(!appearance_snapshot)
		return FALSE
	appearance_snapshot["style"] = character.dna.features[part]
	appearance_snapshot["species"] = "[character.dna.species.type]"
	appearance_snapshot["model"] = character.dna.features["body_model"] == FEMALE ? FEMALE : MALE
	var/image/body = image(character)
	body.overlays -= editable
	draw_behind = TRUE
	for(var/image/layer as anything in editable)
		if(layer.layer >= -BODYPARTS_LAYER)
			draw_behind = FALSE
			break
	var/list/paint = get_paint(setup.prefs)
	return build_paint_preview(body, editable, appearance_paint_matches(paint, character, appearance_snapshot["style"]) ? paint : null)

/datum/hair_paint_editor/setup/accessory/get_paint(datum/preferences/prefs)
	return prefs.features["appearance_paint"]?[part]

/datum/hair_paint_editor/setup/accessory/set_paint(datum/preferences/prefs, list/paint)
	var/list/old_records = prefs.features["appearance_paint"]
	var/list/records = old_records?.Copy() || list()
	if(paint)
		records[part] = paint
	else
		records -= part
	if(length(records))
		prefs.features["appearance_paint"] = records
	else
		prefs.features -= "appearance_paint"

/datum/hair_paint_editor/setup/marking
	var/index
	var/list/entry

/datum/hair_paint_editor/setup/marking/New(datum/character_setup/setup, index, list/entry)
	src.index = index
	src.entry = entry
	..(setup, FALSE)
	selection = "marking-[index]"
	title = "Попиксельная раскраска маркинга: [entry[2]]"

/datum/hair_paint_editor/setup/marking/current_character_state()
	var/datum/preferences/prefs = setup?.prefs
	var/list/entries = setup?.markings_list()
	if(!prefs || prefs.be_random_body || index > length(entries) || entries[index] != entry)
		return null
	return json_encode(list(prefs.pref_species.type, prefs.chosen_limb_id, prefs.features["body_model"], prefs.features["vox_body_model"], prefs.features["vox_body_color"], prefs.features["vox_tail_color"], prefs.features["tail_primary"], prefs.features["legs"], prefs.features["taur"], entry.Copy(1, min(length(entry) + 1, 5)), REF(get_paint(prefs)))) // Bluemoon EDIT

/datum/hair_paint_editor/setup/marking/prepare_preview(mob/living/carbon/human/character)
	var/obj/item/bodypart/limb
	for(var/obj/item/bodypart/part as anything in character.bodyparts)
		if(part.body_part == entry[1])
			limb = part
			break
	var/datum/sprite_accessory/taur/taur = GLOB.taur_list[character.dna.features["taur"]]
	if(!limb || (taur?.hide_legs && (limb.body_zone == BODY_ZONE_L_LEG || limb.body_zone == BODY_ZONE_R_LEG)))
		return FALSE
	var/list/native_marking = limb.body_marking_data(entry)
	// Сохранённый рисунок отдаётся браузеру отдельно. Если оставить его в исходных
	// слоях, он применится к ним повторно: холст вырастет, а рисунок уедет.
	if(length(native_marking) >= 5)
		native_marking.len = 4
	var/list/editable = list(limb.body_marking_image(native_marking, limb.body_marking_state(native_marking)))
	for(var/icon_name in limb.aux_icons)
		editable += limb.body_marking_image(native_marking, "[native_marking[2]]_[icon_name]")
	var/list/paint = get_paint(setup.prefs)
	// Рисунок, сохранённый старой версией, мог получить холст с полями от
	// собственного расширения. Такой холст нужно сохранить, иначе кадры не
	// совпадут с новым и рисунок откроется пустым.
	var/list/saved_geometry
	if(appearance_paint_matches(paint, character, entry[2]))
		saved_geometry = appearance_paint_geometry(paint["width"], paint["height"], paint["x"], paint["y"])
	appearance_snapshot = saved_geometry || appearance_paint_canvas(editable)
	if(!appearance_snapshot)
		return FALSE
	appearance_snapshot["style"] = entry[2]
	appearance_snapshot["species"] = "[character.dna.species.type]"
	appearance_snapshot["model"] = character.dna.features["body_model"] == FEMALE ? FEMALE : MALE
	var/list/other_markings = character.dna.features["mam_body_markings"]
	other_markings.Cut(index, index + 1)
	character.icon_render_key = null
	character.update_body_parts()
	var/image/body = image(character)
	return build_paint_preview(body, editable, saved_geometry ? paint : null)

/datum/hair_paint_editor/setup/marking/get_paint(datum/preferences/prefs)
	return length(entry) >= 5 ? entry[5] : null

/datum/hair_paint_editor/setup/marking/set_paint(datum/preferences/prefs, list/paint)
	var/list/entries = prefs.features["mam_body_markings"]
	var/list/next_entry = entry.Copy(1, min(length(entry) + 1, 5))
	if(paint)
		next_entry.len = 5
		next_entry[5] = paint
	entries[index] = next_entry
	entry = next_entry

/// Optional blank design in the same per-limb lists as the built-in markings.
/datum/sprite_accessory/mam_body_markings/custom_drawing
	name = "Свой рисунок"
	icon = 'icons/blanks/32x32.dmi'
	icon_state = "nothing"

/datum/sprite_accessory/mam_body_markings/custom_drawing/is_allowed_for(user_key)
	return IS_CKEY_DONATOR_GROUP(user_key, DONATOR_GROUP_TIER_1)
