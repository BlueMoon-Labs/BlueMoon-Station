/// The server owns the canvas and the appearance it was built from; drawing stays in the browser.
/datum/hair_paint_editor
	var/facial = FALSE
	var/title
	var/draw_behind = FALSE
	var/list/frames
	var/list/backgrounds
	var/list/initial_paint
	var/list/appearance_snapshot
	var/character_state
	var/response_number = 0
	var/closed = FALSE
	var/submitting = FALSE
	var/datum/tgui_input_color/color_picker
	var/brush_color
	var/brush_color_revision = 0

/datum/hair_paint_editor/New(facial)
	src.facial = facial
	title = facial ? "Редактор бороды" : "Редактор волос"

/datum/hair_paint_editor/Destroy(force, ...)
	closed = TRUE
	QDEL_NULL(color_picker)
	SStgui.close_uis(src)
	return ..()

/datum/hair_paint_editor/proc/current_character_state()
	return null

/datum/hair_paint_editor/proc/character_unchanged()
	return !isnull(character_state) && current_character_state() == character_state

/datum/hair_paint_editor/proc/prepare_preview(mob/living/carbon/human/character)
	if(HAS_TRAIT(character, TRAIT_HUMAN_NO_RENDER) || (!facial && HAS_TRAIT(character, TRAIT_BALD)))
		return FALSE
	var/list/editable = list()
	var/list/native_layers = character.dna.species.get_hair_overlays(character, editable = editable, facial = facial)
	if(!length(editable))
		return FALSE
	var/mutable_appearance/base_layer = editable[1]
	appearance_snapshot = hair_paint_canvas() + list(
		"style" = facial ? character.facial_hair_style : character.hair_style,
		"species" = "[character.dna.species.type]",
		"base_color" = sanitize_hexcolor(facial ? character.facial_hair_color : character.hair_color, 6),
		"gradient_style" = facial ? "None" : (character.grad_style || "None"),
		"gradient_color" = sanitize_hexcolor(character.grad_color, 6),
		"offset_x" = base_layer.pixel_x,
		"offset_y" = base_layer.pixel_y,
	)
	var/image/body = image(character)
	if(character.overlays_standing[HAIR_LAYER])
		body.overlays -= character.overlays_standing[HAIR_LAYER]
	body.overlays += native_layers - editable
	return build_paint_preview(body, editable, hair_paint_get(character, facial))

/datum/hair_paint_editor/proc/build_paint_preview(image/body, list/editable, list/existing_paint)
	if(!appearance_snapshot || !length(editable))
		return FALSE
	if(existing_paint)
		if(existing_paint["width"] == appearance_snapshot["width"] && existing_paint["height"] == appearance_snapshot["height"] && existing_paint["x"] == appearance_snapshot["x"] && existing_paint["y"] == appearance_snapshot["y"])
			initial_paint = existing_paint["frames"]
	body.dir = SOUTH
	sortTim(editable, GLOBAL_PROC_REF(appearance_paint_layer_order))
	var/list/new_frames = list()
	var/list/new_backgrounds = list()
	for(var/direction in hair_paint_directions())
		CHECK_TICK
		if(QDELETED(src) || closed)
			return FALSE
		new_frames[direction] = appearance_paint_sprite_rows(editable, text2num(direction), appearance_snapshot)
		new_backgrounds[direction] = appearance_paint_body_rows(body, text2num(direction), appearance_snapshot)
		if(!new_backgrounds[direction])
			return FALSE
	frames = new_frames
	backgrounds = new_backgrounds
	return TRUE

/datum/hair_paint_editor/ui_state(mob/user)
	return GLOB.always_state

/datum/hair_paint_editor/ui_status(mob/user, datum/ui_state/state)
	return closed || QDELETED(src) ? UI_CLOSE : UI_INTERACTIVE

/datum/hair_paint_editor/ui_interact(mob/user, datum/tgui/ui)
	if(!frames || ui_status(user) != UI_INTERACTIVE)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "HairPaint", title)
		ui.set_autoupdate(FALSE)
		if(!ui.open())
			qdel(ui)
			qdel(src)

/datum/hair_paint_editor/ui_static_data(mob/user)
	return list(
		"frames" = frames,
		"backgrounds" = backgrounds,
		"paint" = initial_paint,
		"title" = title,
		"width" = appearance_snapshot["width"],
		"height" = appearance_snapshot["height"],
		"draw_behind" = draw_behind,
	)

/datum/hair_paint_editor/ui_data(mob/user)
	return list(
		"response" = response_number,
		"color_picker_open" = !!color_picker,
		"brush_color" = brush_color,
		"brush_color_revision" = brush_color_revision,
	)

/datum/hair_paint_editor/proc/pick_brush_color(mob/user, datum/tgui_input_color/picker)
	if(color_picker != picker)
		return
	picker.ui_interact(user)
	picker.wait()
	if(color_picker != picker)
		return
	if(picker.entry && ui_status(user) == UI_INTERACTIVE && character_unchanged())
		brush_color = lowertext(picker.entry)
		brush_color_revision++
	QDEL_NULL(color_picker)
	SStgui.update_uis(src)

/datum/hair_paint_editor/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	var/mob/user = ui.user
	if(submitting || ui_status(user) != UI_INTERACTIVE)
		return FALSE
	if(action == "cancel")
		ui.close()
		return TRUE
	if(!islist(params))
		return FALSE
	if(action == "pick_color")
		var/color = params["color"]
		if(color_picker || !istext(color) || length(color) != 7 || !GLOB.is_color.Find(color) || !character_unchanged())
			return FALSE
		color_picker = new(user, "", "Цвет кисти", color, 0)
		INVOKE_ASYNC(src, PROC_REF(pick_brush_color), user, color_picker)
		return TRUE
	if(action != "save")
		return FALSE
	if(!character_unchanged())
		to_chat(user, span_warning("Внешность персонажа изменилась. Откройте редактор заново."))
		ui.close()
		return TRUE
	var/list/submitted = appearance_paint_frames(params["frames"], appearance_snapshot["width"], appearance_snapshot["height"])
	if(!submitted)
		response_number++
		to_chat(user, span_warning("Некорректные данные рисунка."))
		return TRUE
	var/list/paint = appearance_paint_finish(appearance_snapshot.Copy(), submitted)
	submitting = TRUE
	var/saved = save_paint(paint, user)
	submitting = FALSE
	if(closed)
		qdel(src)
	else if(saved)
		ui.close()
	else
		response_number++
		to_chat(user, span_warning("Не удалось сохранить рисунок."))
	return TRUE

/datum/hair_paint_editor/proc/save_paint(list/paint, mob/user)
	return FALSE

/datum/hair_paint_editor/ui_close(mob/user)
	. = ..()
	closed = TRUE
	QDEL_NULL(color_picker)
	if(!submitting && !QDELETED(src))
		QDEL_IN(src, 0)

/datum/hair_paint_editor/setup
	var/datum/character_setup/setup
	var/slot
	var/revision
	var/selection

/datum/hair_paint_editor/setup/New(datum/character_setup/setup, facial)
	..(facial)
	src.setup = setup
	slot = setup.prefs.default_slot
	revision = setup.character_revision
	selection = facial ? "facial_hair" : "hair"
	character_state = current_character_state()

/datum/hair_paint_editor/setup/Destroy(force, ...)
	if(setup?.hair_paint_editor == src)
		setup.hair_paint_editor = null
	setup = null
	return ..()

/datum/hair_paint_editor/setup/ui_status(mob/user, datum/ui_state/state)
	var/datum/preferences/prefs = setup?.prefs
	if(..() == UI_CLOSE || !prefs || !user?.client || user.client != prefs.parent || user.client.prefs != prefs || !hair_paint_allowed(user.client))
		return UI_CLOSE
	return prefs.default_slot == slot && setup.character_revision == revision ? UI_INTERACTIVE : UI_CLOSE

/datum/hair_paint_editor/setup/current_character_state()
	var/datum/preferences/prefs = setup?.prefs
	if(!prefs || prefs.be_random_body)
		return null
	return json_encode(list(
		"species" = REF(prefs.pref_species),
		"style" = facial ? prefs.facial_hair_style : prefs.hair_style,
		"color" = facial ? prefs.facial_hair_color : prefs.hair_color,
		"gradient" = facial ? null : prefs.grad_style,
		"gradient_color" = facial ? null : prefs.grad_color,
		"mutant_color" = prefs.features["mcolor"],
		"paint" = REF(facial ? prefs.facial_hair_paint : prefs.hair_paint),
	))

/datum/hair_paint_editor/setup/proc/prepare(mob/user)
	var/mob/living/carbon/human/dummy/mannequin = generate_or_wait_for_human_dummy(DUMMY_HUMAN_SLOT_HAIR_PICKER, regenerate = FALSE)
	var/ready = FALSE
	try
		if(ui_status(user) == UI_INTERACTIVE && character_unchanged())
			setup.prefs.copy_to(mannequin, icon_updates = TRUE, roundstart_checks = FALSE, initial_spawn = TRUE)
			ready = !QDELETED(src) && prepare_preview(mannequin)
	catch(var/exception/error)
		if(is_icon_alloc_failure(error))
			note_icon_alloc_failure("предпросмотр раскраски волос", error)
		else
			stack_trace("Ошибка предпросмотра раскраски волос: [error]")
	if(GLOB.human_dummy_list[DUMMY_HUMAN_SLOT_HAIR_PICKER] == mannequin)
		unset_busy_human_dummy(DUMMY_HUMAN_SLOT_HAIR_PICKER)
	return ready && ui_status(user) == UI_INTERACTIVE && character_unchanged()

/datum/hair_paint_editor/setup/save_paint(list/paint, mob/user)
	if(ui_status(user) != UI_INTERACTIVE || !character_unchanged())
		return FALSE
	var/datum/character_setup/menu = setup
	var/datum/preferences/prefs = menu.prefs
	var/list/previous_paint = get_paint(prefs)
	set_paint(prefs, paint)
	if(!prefs.save_character(bypass_cooldown = TRUE, silent = TRUE))
		if(prefs.default_slot == slot && menu.character_revision == revision && current_character_state() && get_paint(prefs) == paint)
			set_paint(prefs, previous_paint)
		return FALSE
	if(!QDELETED(menu))
		menu.preview_dirty = TRUE
		SStgui.update_uis(menu)
	return TRUE

/datum/hair_paint_editor/setup/proc/get_paint(datum/preferences/prefs)
	return facial ? prefs.facial_hair_paint : prefs.hair_paint

/datum/hair_paint_editor/setup/proc/set_paint(datum/preferences/prefs, list/paint)
	if(facial)
		prefs.facial_hair_paint = paint
	else
		prefs.hair_paint = paint

/datum/character_setup/proc/can_open_paint_editor(mob/user)
	return prefs && user?.client?.prefs == prefs && prefs.parent == user.client && hair_paint_allowed(user.client)

/datum/character_setup/proc/open_hair_paint_editor(mob/user, facial)
	if(!can_open_paint_editor(user))
		return
	var/datum/hair_paint_editor/setup/editor = new(src, facial)
	show_paint_editor(user, editor)

/datum/character_setup/proc/show_paint_editor(mob/user, datum/hair_paint_editor/setup/editor)
	if(hair_paint_editor?.selection == editor.selection && hair_paint_editor.ui_status(user) == UI_INTERACTIVE && hair_paint_editor.character_unchanged())
		qdel(editor)
		hair_paint_editor.ui_interact(user)
		return
	QDEL_NULL(hair_paint_editor)
	hair_paint_editor = editor
	if(editor.prepare(user))
		editor.ui_interact(user)
	else if(!QDELETED(editor))
		qdel(editor)
		to_chat(user, span_warning("Выбранная часть внешности недоступна для редактирования."))
