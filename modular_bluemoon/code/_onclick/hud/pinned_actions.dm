/datum/hud
	/// Закреплённые кнопки принадлежат HUD, в том числе пока их действие отсутствует.
	var/list/atom/movable/screen/movable/action_button/pinned_action_buttons = list()

/atom/movable/screen/movable/action_button
	var/pinned = FALSE
	var/pinned_action_type
	var/pinned_target_type
	var/pinned_action_name
	var/pinned_default_position = SCRN_OBJ_IN_LIST
	var/mutable_appearance/pinned_marker

/atom/movable/screen/movable/action_button/proc/set_pinned(new_pinned)
	if(pinned == new_pinned || !our_hud)
		return
	if(new_pinned)
		if(!linked_action || linked_action.owner != our_hud.mymob)
			return
		pinned_action_type = linked_action.type
		pinned_target_type = linked_action.target?.type
		pinned_action_name = initial(linked_action.name)
		pinned_default_position = linked_action.default_button_position
		our_hud.pinned_action_buttons |= src
	else
		our_hud.pinned_action_buttons -= src
		pinned_action_type = null
		pinned_target_type = null
		pinned_action_name = null
	pinned = new_pinned
	if(!pinned && !linked_action)
		qdel(src)
		return
	update_pinned_marker()

/atom/movable/screen/movable/action_button/proc/update_pinned_marker()
	if(!pinned && !pinned_marker)
		return
	cut_overlay(pinned_marker)
	if(!pinned)
		pinned_marker = null
		return
	if(!pinned_marker)
		pinned_marker = new
		pinned_marker.appearance_flags = RESET_COLOR | RESET_ALPHA
		pinned_marker.layer = FLOAT_LAYER
		pinned_marker.maptext_x = 2
		pinned_marker.maptext_y = 18
		pinned_marker.maptext = MAPTEXT("<span style='color:#ffd966'>*</span>")
	add_overlay(pinned_marker)

/atom/movable/screen/movable/action_button/proc/detach_pinned_action()
	if(our_hud.dragged_action_button == src)
		our_hud.hide_landings()
	linked_action.viewers -= our_hud
	linked_action = null
	last_hovored_ref = null
	appearance_cache = null
	button_icon_state = null
	cut_overlay(keybind_maptext)
	keybind_maptext = null
	cut_overlay(cooldown_maptext)
	cooldown_maptext = null
	maptext = ""
	color = rgb(128, 128, 128, 128)
	update_pinned_marker()
	our_hud.mymob.update_action_buttons()

/datum/hud/proc/find_pinned_action(datum/action/action)
	if(action.owner != mymob)
		return
	for(var/atom/movable/screen/movable/action_button/button as anything in pinned_action_buttons)
		if(QDELETED(button) || button.linked_action)
			continue
		if(button.pinned_action_type != action.type || button.pinned_target_type != action.target?.type || button.pinned_action_name != initial(action.name))
			continue
		return button
