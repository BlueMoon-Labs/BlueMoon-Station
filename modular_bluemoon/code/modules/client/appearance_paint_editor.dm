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

/datum/character_setup/proc/open_genital_paint_editor(mob/user, part)
	if(!can_open_paint_editor(user) || !istext(part) || !(part in genital_sprite_lists()))
		return
	var/datum/hair_paint_editor/setup/accessory/genital/editor = new(src, part)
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
	return prepare_accessory_preview(character, editable, character.dna.features[part])

/datum/hair_paint_editor/setup/accessory/proc/prepare_accessory_preview(mob/living/carbon/human/character, list/editable, style, sprite)
	if(!length(editable))
		return FALSE
	appearance_snapshot = appearance_paint_canvas(editable)
	if(!appearance_snapshot)
		return FALSE
	appearance_snapshot["style"] = style
	appearance_snapshot["species"] = "[character.dna.species.type]"
	appearance_snapshot["model"] = character.dna.features["body_model"] == FEMALE ? FEMALE : MALE
	if(sprite)
		appearance_snapshot["sprite"] = sprite
	var/image/body = image(character)
	body.overlays -= editable
	draw_behind = TRUE
	for(var/image/layer as anything in editable)
		if(layer.layer >= -BODYPARTS_LAYER)
			draw_behind = FALSE
			break
	var/list/paint = get_paint(setup.prefs)
	return build_paint_preview(body, editable, appearance_paint_matches(paint, character, style) && paint["sprite"] == sprite ? paint : null)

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

/datum/hair_paint_editor/setup/accessory/genital
	var/organ_slot

/datum/hair_paint_editor/setup/accessory/genital/New(datum/character_setup/setup, part)
	organ_slot = part
	var/has_poses = part == ORGAN_SLOT_PENIS || part == ORGAN_SLOT_VAGINA
	..(setup, genital_paint_key(part, has_poses && setup.preview_aroused))

/datum/hair_paint_editor/setup/accessory/genital/current_character_state()
	var/datum/preferences/prefs = setup?.prefs
	if(!prefs?.pref_species || prefs.be_random_body || (NOGENITALS in prefs.pref_species.species_traits))
		return null
	var/list/features = prefs.features
	var/list/slot_features = get_genital_slot_dna_features()
	if(!features[slot_features[organ_slot]] || (organ_slot == ORGAN_SLOT_ANUS && !features["has_butt"]))
		return null
	var/list/state = list(
		prefs.pref_species.type, prefs.chosen_limb_id, prefs.skin_tone, prefs.use_custom_skin_tone,
		features["genitals_use_skintone"], features["body_model"], features["taur"], REF(get_paint(prefs)),
	)
	switch(organ_slot)
		if(ORGAN_SLOT_PENIS)
			state += list(setup.preview_aroused, features["cock_shape"], features["cock_color"], features["cock_taur"], features["cock_dynamic_size"])
			if(!features["cock_dynamic_size"])
				state += list(features["cock_length"], features["cock_sprite_size"])
			else if(setup.preview_aroused)
				state += list(features["cock_erect_length"], features["cock_erect_sprite_size"])
			else
				state += list(features["cock_flaccid_length"], features["cock_flaccid_sprite_size"])
		if(ORGAN_SLOT_VAGINA)
			state += list(setup.preview_aroused, features["vag_shape"], features["vag_color"])
		if(ORGAN_SLOT_TESTICLES)
			state += list(features["balls_shape"], features["balls_size"], features["balls_color"], features["legs"])
		if(ORGAN_SLOT_BREASTS)
			state += list(
				features["breasts_shape"], features["breasts_size"], features["breasts_color"],
				features["breasts_sprite_variant"], features["breasts_nipples"], features["breasts_nipples_color"],
			)
		if(ORGAN_SLOT_BUTT)
			state += list(features["butt_size"], features["butt_color"])
		if(ORGAN_SLOT_BELLY)
			state += list(features["belly_size"], features["belly_color"])
		if(ORGAN_SLOT_ANUS)
			state += list(features["anus_shape"], features["butt_size"], features["anus_color"])
	return json_encode(state)

/datum/hair_paint_editor/setup/accessory/genital/prepare_preview(mob/living/carbon/human/character)
	var/mob/living/carbon/human/dummy/mannequin = character
	if(!istype(mannequin))
		return FALSE
	mannequin.set_preview_genital_pose(setup.preview_aroused)
	var/obj/item/organ/genital/organ = mannequin.getorganslot(organ_slot)
	if(!istype(organ))
		return FALSE
	var/list/shapes = genital_sprite_lists()
	var/datum/sprite_accessory/accessory = shapes[organ_slot][organ.shape]
	if(!accessory?.is_allowed_for(setup.prefs.parent.ckey))
		return FALSE
	var/list/editable = list()
	mannequin.render_genital_overlays(organ, editable)
	if(!length(editable))
		return FALSE
	title = "Попиксельная раскраска: [organ.ru_name_capital]"
	if(accessory.alt_aroused)
		title += setup.preview_aroused ? " (возбуждённое состояние)" : " (спокойное состояние)"
	var/image/base = editable[1]
	return prepare_accessory_preview(mannequin, editable, organ.shape, "[base.icon]|[genital_paint_state_prefix(base.icon_state)]")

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
	return json_encode(list(prefs.pref_species.type, prefs.chosen_limb_id, prefs.features["body_model"], prefs.features["vox_body_model"], prefs.features["vox_body_color"], prefs.features["vox_limb_color"], prefs.features["vox_tail_color"], prefs.features["tail_primary"], prefs.features["legs"], prefs.features["taur"], entry.Copy(1, min(length(entry) + 1, 5)), REF(get_paint(prefs)))) // Bluemoon EDIT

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
