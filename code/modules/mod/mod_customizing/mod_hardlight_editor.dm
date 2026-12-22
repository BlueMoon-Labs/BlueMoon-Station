/proc/valid_mod_hardlight_style(new_color, effect_type)
	var/static/regex/hex_color = regex(@"^#[0-9a-fA-F]{6}$")
	return istext(new_color) && hex_color.Find(new_color) && ispath(effect_type, /datum/overlay_effect)

/obj/item/mod/control/proc/set_hardlight_style(new_color, effect_type)
	if(!valid_mod_hardlight_style(new_color, effect_type))
		return FALSE
	if(hardlight_effect.type == effect_type && hardlight_effect.color == new_color)
		return TRUE
	var/datum/overlay_effect/old_effect = hardlight_effect
	hardlight_effect = new effect_type()
	hardlight_effect.apply_color(new_color)
	update_hardlight()
	qdel(old_effect)
	return TRUE

/datum/mod_hardlight_editor
	var/datum/weakref/mod_ref
	var/atom/movable/screen/map_view/mod_hardlight/preview

/datum/mod_hardlight_editor/New(datum/source)
	mod_ref = WEAKREF(source)
	return ..()

/datum/mod_hardlight_editor/Destroy()
	SStgui.close_uis(src)
	QDEL_NULL(preview)
	mod_ref = null
	return ..()

/datum/mod_hardlight_editor/proc/get_hardlight_wearer()
	var/datum/source = mod_ref?.resolve()
	if(istype(source, /obj/item/mod/control))
		var/obj/item/mod/control/mod = source
		return mod.wearer
	if(istype(source, /datum/action/item_action/rig_hardlight))
		var/datum/action/item_action/rig_hardlight/rig = source
		return rig.get_sealed_wearer()

/datum/mod_hardlight_editor/proc/get_hardlight_effect()
	var/datum/source = mod_ref?.resolve()
	if(istype(source, /obj/item/mod/control))
		var/obj/item/mod/control/mod = source
		return mod.hardlight_effect
	if(istype(source, /datum/action/item_action/rig_hardlight))
		var/datum/action/item_action/rig_hardlight/rig = source
		return rig.hardlight_effect

/datum/mod_hardlight_editor/proc/apply_hardlight_style(new_color, effect_type)
	var/datum/source = mod_ref?.resolve()
	if(istype(source, /obj/item/mod/control))
		var/obj/item/mod/control/mod = source
		return mod.set_hardlight_style(new_color, effect_type)
	if(istype(source, /datum/action/item_action/rig_hardlight))
		var/datum/action/item_action/rig_hardlight/rig = source
		return rig.set_hardlight_style(new_color, effect_type)
	return FALSE

/datum/mod_hardlight_editor/ui_state(mob/user)
	return GLOB.conscious_state

/datum/mod_hardlight_editor/ui_status(mob/user, datum/ui_state/state)
	if(user != get_hardlight_wearer() || !get_hardlight_effect())
		return UI_CLOSE
	return GLOB.conscious_state.can_use_topic(src, user)

/datum/mod_hardlight_editor/ui_interact(mob/user, datum/tgui/ui)
	if(ui_status(user) != UI_INTERACTIVE)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		var/mob/living/carbon/human/wearer = get_hardlight_wearer()
		var/datum/overlay_effect/effect = get_hardlight_effect()
		if(!wearer || !effect)
			return
		QDEL_NULL(preview)
		preview = new()
		preview.generate_view("mod_hardlight_[REF(src)]")
		preview.snapshot(wearer, effect)
		ui = new(user, src, "MODHardlight", "Настройка hardlight")
		ui.set_autoupdate(FALSE)
		ui.open()
		preview.display_to(user, ui.window)

/datum/mod_hardlight_editor/ui_close(mob/user)
	QDEL_NULL(preview)
	return ..()

/datum/mod_hardlight_editor/ui_data(mob/user)
	var/datum/overlay_effect/effect = get_hardlight_effect()
	return list("color" = effect?.color, "effect" = "[effect?.type]")

/datum/mod_hardlight_editor/ui_static_data(mob/user)
	if(user != get_hardlight_wearer() || !get_hardlight_effect())
		return list()
	var/list/effects = list()
	for(var/effect_type in typesof(/datum/overlay_effect))
		effects += list(list("id" = "[effect_type]", "name" = initial(effect_type:name)))
	return list("mapRef" = preview?.assigned_map, "effects" = effects, "has_field" = !!length(preview?.sources))

/datum/mod_hardlight_editor/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..() || ui_status(usr) != UI_INTERACTIVE)
		return FALSE
	var/mob/living/carbon/human/wearer = get_hardlight_wearer()
	if(!wearer)
		return FALSE
	switch(action)
		if("apply")
			return apply_hardlight_style(params["color"], text2path(params["effect"]))
		if("preview")
			preview?.update_preview(wearer, params["color"], text2path(params["effect"]), params["direction"], params["zoom"])
	return FALSE

/atom/movable/screen/map_view/mod_hardlight
	name = "hardlight preview"
	var/mutable_appearance/body
	var/matrix/body_transform
	var/list/base_overlays
	var/list/sources
	var/list/source_positions
	var/list/styles = list()
	var/current_effect
	var/current_color
	var/shown_offset = 0
	var/atom/movable/screen/background/background

/atom/movable/screen/map_view/mod_hardlight/Destroy()
	body = null
	body_transform = null
	base_overlays = null
	sources = null
	source_positions = null
	styles = null
	QDEL_NULL(background)
	return ..()

/atom/movable/screen/map_view/mod_hardlight/ensure_plane_group()
	if(!popup_plane_group)
		popup_plane_group = new /datum/plane_master_group/popup/on_demand(PLANE_GROUP_POPUP_WINDOW(src), assigned_map)
	popup_plane_group.ensure_popup_depth(shown_offset)
	return popup_plane_group

/atom/movable/screen/map_view/mod_hardlight/display_to_client(client/show_to)
	. = ..()
	if(show_to && background)
		show_to.register_map_obj(background)

/atom/movable/screen/map_view/mod_hardlight/proc/snapshot(mob/living/carbon/human/human, datum/overlay_effect/effect)
	body = new()
	body.appearance = human.appearance
	body_transform = matrix(human.transform)
	body.pixel_x = 0
	body.pixel_y = 0
	// Сохраняем порядок всех слоёв, заменяем только проекции этого источника.
	base_overlays = human.get_overlays_copy()
	sources = list()
	source_positions = list()
	for(var/index in 1 to length(base_overlays))
		var/mutable_appearance/projection = base_overlays[index]
		if(!istype(projection) || projection.used_effect_datum != effect || !projection.hardlight_icon)
			continue
		var/mutable_appearance/copy = new()
		copy.appearance = projection.appearance
		copy.name = projection.name
		copy.hardlight_icon = projection.hardlight_icon
		copy.hardlight_state = projection.hardlight_state
		sources += copy
		source_positions += index
	body.overlays = base_overlays
	current_effect = effect.type
	current_color = effect.color
	shown_offset = PLANE_TO_OFFSET(human.plane)
	set_position((MOD_HARDLIGHT_PREVIEW_TILES + 1) / 2, (MOD_HARDLIGHT_PREVIEW_TILES + 1) / 2)
	background = new()
	background.assigned_map = assigned_map
	background.del_on_map_removal = FALSE
	background.fill_rect(1, 1, MOD_HARDLIGHT_PREVIEW_TILES, MOD_HARDLIGHT_PREVIEW_TILES)
	set_view(SOUTH, MOD_HARDLIGHT_PREVIEW_ZOOM)

/atom/movable/screen/map_view/mod_hardlight/proc/set_view(direction, zoom)
	body.setDir(direction)
	body.transform = matrix(body_transform).Scale(zoom)
	overlays = list(body)

/atom/movable/screen/map_view/mod_hardlight/proc/update_preview(mob/living/carbon/human/human, new_color, effect_type, direction, zoom)
	if(!valid_mod_hardlight_style(new_color, effect_type) || !(direction in GLOB.cardinals) || !isnum(zoom))
		return FALSE
	if(new_color != current_color || effect_type != current_effect)
		var/list/style = styles["[effect_type]"]
		if(!style)
			style = build_style(human, effect_type)
			styles["[effect_type]"] = style
		var/list/colored = base_overlays.Copy()
		for(var/index in 1 to length(style))
			var/mutable_appearance/layer = style[index]
			var/mutable_appearance/copy = new()
			copy.appearance = layer.appearance
			copy.color = new_color
			colored[source_positions[index]] = copy
		body.overlays = colored
		current_effect = effect_type
		current_color = new_color
	body_transform = matrix(human.transform)
	set_view(direction, clamp(zoom, MOD_HARDLIGHT_PREVIEW_MIN_ZOOM, MOD_HARDLIGHT_PREVIEW_MAX_ZOOM))
	return TRUE

/atom/movable/screen/map_view/mod_hardlight/proc/build_style(mob/living/carbon/human/human, effect_type)
	var/datum/overlay_effect/effect = new effect_type()
	effect.apply_color(COLOR_WHITE)
	var/list/layers = list()
	for(var/mutable_appearance/source as anything in sources)
		var/mutable_appearance/layer = new()
		layer.appearance = source.appearance
		layer.icon = human.get_overlayed_icon(icon(source.hardlight_icon, source.hardlight_state), effect)
		layer.icon_state = ""
		layer.color = null
		layers += layer
	qdel(effect)
	return layers
