#define ACTION_BUTTON_DEFAULT_BACKGROUND "default"

/atom/movable/screen/movable/action_button
	var/datum/action/linked_action
	var/datum/hud/our_hud
	var/actiontooltipstyle = ""
	screen_loc = null
	mouse_over_pointer = MOUSE_HAND_POINTER

	var/button_icon_state
	var/appearance_cache
	var/mutable_appearance/button_overlay
	/// Where we are currently placed on the hud. SCRN_OBJ_DEFAULT asks the linked action what it thinks
	var/location = SCRN_OBJ_DEFAULT
	/// A unique bitflag, combined with the name of our linked action this lets us persistently remember any user changes to our position
	var/id
	/// A weakref of the last thing we hovered over
	/// God I hate how dragging works
	var/datum/weakref/last_hovored_ref
	var/mutable_appearance/keybind_maptext
	var/mutable_appearance/cooldown_maptext

/atom/movable/screen/movable/action_button/Destroy()
	if(our_hud)
		our_hud.pinned_action_buttons -= src
		if(our_hud.dragged_action_button == src)
			our_hud.hide_landings()
		var/mob/viewer = our_hud.mymob
		our_hud.floating_actions -= src
		if(location != SCRN_OBJ_DEFAULT)
			our_hud.hide_action(src)
		else
			screen_loc = null
		viewer?.client?.screen -= src
		linked_action?.viewers -= our_hud
		viewer?.update_action_buttons()
		our_hud = null
	linked_action = null
	return ..()

/atom/movable/screen/movable/action_button/proc/can_use(mob/user)
	if(!user)
		return FALSE
	if(our_hud && (our_hud != user.hud_used || our_hud.mymob != user))
		return FALSE
	if(isobserver(user))
		var/mob/dead/observer/dead_mob = user
		if(dead_mob.observetarget) // Observers can only click on action buttons if they're not observing something
			return FALSE

	if(linked_action)
		if(linked_action.viewers[user.hud_used])
			return TRUE
		return FALSE

	return TRUE

/atom/movable/screen/movable/action_button/Click(location,control,params)
	var/mob/user = usr
	our_hud?.hide_landings()
	last_hovored_ref = null
	if(QDELETED(src))
		return
	if(!can_use(user))
		return
	var/list/modifiers = params2list(params)
	if(LAZYACCESS(modifiers, CTRL_CLICK) && LAZYACCESS(modifiers, RIGHT_CLICK))
		if(!our_hud || (linked_action && linked_action.owner != user))
			return
		set_pinned(!pinned)
		if(!QDELETED(src))
			to_chat(user, span_notice("Кнопка «[name]» [pinned ? "закреплена" : "откреплена"]."))
		closeToolTip(user)
		return TRUE
	if(LAZYACCESS(modifiers, CTRL_CLICK))
		var/datum/hud/our_hud = user.hud_used
		if(!our_hud)
			return
		if(src.location == SCRN_OBJ_IN_PALETTE)
			our_hud.position_action(src, SCRN_OBJ_IN_LIST)
		else
			our_hud.position_action(src, SCRN_OBJ_IN_PALETTE)
		save_position()
		return TRUE
	if(LAZYACCESS(modifiers, SHIFT_CLICK))
		var/datum/hud/our_hud = user.hud_used
		if(!our_hud)
			return
		if(pinned && !linked_action)
			dump_save()
		set_pinned(FALSE)
		if(QDELETED(src))
			return TRUE
		our_hud.position_action(src, SCRN_OBJ_DEFAULT)
		return TRUE
	if(LAZYACCESS(modifiers, ALT_CLICK))
		begin_creating_bind(user)
		return TRUE
	if(!linked_action)
		return TRUE
	if(!user.CheckActionCooldown())
		return
	user.DelayNextAction(1)
	var/trigger_flags = NONE
	if(LAZYACCESS(modifiers, RIGHT_CLICK))
		TOGGLE_BITFIELD(trigger_flags, TRIGGER_RIGHT_CLICK)

	// SFX
	if(user.client)
		user.playsound_local(user, get_sfx(SFX_REMOTE_ACTION) || get_sfx(SFX_TERMINAL_TYPE), 60, FALSE, sound_id = "buttons")
		transform = turn(matrix() * 0.9, pick(-8, 8))
		alpha = 200
		animate(src, transform = matrix(), time = 0.4 SECONDS, alpha = 255)

	linked_action.Trigger(trigger_flags)

	return TRUE

/atom/movable/screen/movable/action_button/proc/begin_creating_bind(mob/user)
	if(!linked_action)
		return
	if(!isnull(linked_action.full_key))
		linked_action.full_key = null
		linked_action.update_button_status(src)
		return
	var/datum/action/action = linked_action
	var/new_key = tgui_input_text(user, "Введите клавишу или сочетание для этого действия с учётом регистра, например Space или CtrlE.", trim_input = FALSE)
	if(isnull(new_key) || QDELETED(src) || QDELETED(action) || linked_action != action || !can_use(user))
		return
	action.full_key = new_key
	action.update_button_status(src)

// Entered and Exited won't fire while you're dragging something, because you're still "holding" it
// Very much byond logic, but I want nice behavior, so we fake it with drag
/atom/movable/screen/movable/action_button/MouseDrag(atom/over_object, atom/src_location, atom/over_location, src_control, over_control, params)
	. = ..()
	if(QDELETED(src))
		return
	if(!can_use(usr))
		return
	if(IS_WEAKREF_OF(over_object, last_hovored_ref))
		return
	var/atom/old_object
	if(last_hovored_ref)
		old_object = last_hovored_ref?.resolve()
	else // If there's no current ref, we assume it was us. We also treat this as our "first go" location
		old_object = src
		var/datum/hud/our_hud = usr.hud_used
		our_hud?.generate_landings(src)

	if(old_object)
		old_object.MouseExited(over_location, over_control, params)

	if(isatom(over_location) && QDELETED(over_location))
		last_hovored_ref = null
		return
	last_hovored_ref = WEAKREF(over_object)
	over_object?.MouseEntered(over_location, over_control, params)

/atom/movable/screen/movable/action_button/MouseEntered(location, control, params)
	. = ..()
	// у кнопок свои действия на ПКМ, меню BYOND над ними не нужно
	if(usr.client)
		usr.client.show_popup_menus = FALSE
	if(!QDELETED(src))
		var/extra_desc = desc || ""
		var/ctrl_hint = (src.location == SCRN_OBJ_IN_PALETTE) ? "<br><b>Ctrl+ЛКМ</b> — вернуть на панель" : "<br><b>Ctrl+ЛКМ</b> — скрыть в палитре"
		extra_desc = "[extra_desc][ctrl_hint]"
		if(pinned || (linked_action && our_hud && linked_action.owner == our_hud.mymob))
			extra_desc += "<br><b>Ctrl+ПКМ</b> — [pinned ? "открепить кнопку" : "закрепить кнопку при потере действия"]"
		if(pinned && !linked_action)
			extra_desc += "<br>Действие недоступно. Кнопка снова заработает, когда способность или предмет вернётся."
		var/tooltip = linked_action ? linked_action.format_tooltip(usr, extra_desc) : extra_desc
		openToolTip(usr, src, params, title = name, content = tooltip, theme = actiontooltipstyle)

/atom/movable/screen/movable/action_button/MouseExited(location, control, params)
	closeToolTip(usr)
	usr.client?.refresh_popup_menus()
	return ..()

/atom/movable/screen/movable/action_button/MouseDrop(atom/over_object, src_location, over_location, src_control, over_control, params)
	last_hovored_ref = null
	if(QDELETED(src))
		our_hud?.hide_landings()
		return
	if(!can_use(usr))
		our_hud?.hide_landings()
		return
	var/datum/hud/active_hud = usr?.hud_used
	if(!active_hud)
		our_hud?.hide_landings()
		return
	if(over_object && QDELETED(over_object))
		active_hud.hide_landings()
		return
	if(over_object == src)
		active_hud.hide_landings()
		return
	if(istype(over_object, /atom/movable/screen/action_landing))
		var/atom/movable/screen/action_landing/reserve = over_object
		reserve.hit_by(src)
		active_hud.hide_landings()
		save_position()
		return
	active_hud.hide_landings()
	if(istype(over_object, /atom/movable/screen/button_palette) || istype(over_object, /atom/movable/screen/palette_scroll))
		active_hud.position_action(src, SCRN_OBJ_IN_PALETTE)
		save_position()
		return
	if(istype(over_object, /atom/movable/screen/movable/action_button))
		var/atom/movable/screen/movable/action_button/button = over_object
		active_hud.position_action_relative(src, button)
		save_position()
		return
	. = ..()
	active_hud.position_action(src, screen_loc)
	save_position()

/atom/movable/screen/movable/action_button/proc/save_position()
	var/mob/user = our_hud?.mymob
	if(!user?.client)
		return
	var/position_info = ""
	switch(location)
		if(SCRN_OBJ_FLOATING)
			position_info = screen_loc
		if(SCRN_OBJ_IN_LIST)
			position_info = SCRN_OBJ_IN_LIST
		if(SCRN_OBJ_IN_PALETTE)
			position_info = SCRN_OBJ_IN_PALETTE

	user.client.prefs.action_buttons_screen_locs["[name]_[id]"] = position_info
	// На диск уходит санированная КОПИЯ: потолки числа записей и длины строк иначе
	// действовали только на чтении, и файл рос без ограничений. Живой список не трогаем -
	// по нему кнопки ищут позиции в этом раунде.
	user.client.prefs.save_single_pref("action_buttons_screen_locs", sanitize_action_button_positions(user.client.prefs.action_buttons_screen_locs))

/atom/movable/screen/movable/action_button/proc/load_position()
	var/mob/user = our_hud?.mymob
	if(!user)
		return
	var/datum/preferences/user_prefs = user.client?.prefs
	var/position_info
	if(user_prefs)
		position_info = user_prefs.action_buttons_screen_locs["[name]_[id]"]
		if(!position_info && user_prefs.action_buttons_hide_on_spawn && ishuman(user) && (world.time - user.creation_time) <= 1 SECONDS)
			position_info = SCRN_OBJ_IN_PALETTE

	if(!position_info)
		position_info = SCRN_OBJ_DEFAULT
	if(!user.hud_used)
		return
	user.hud_used.position_action(src, position_info)

/atom/movable/screen/movable/action_button/proc/dump_save()
	var/mob/user = our_hud?.mymob
	if(!user?.client)
		return
	user.client.prefs.action_buttons_screen_locs -= "[name]_[id]"
	user.client.prefs.save_single_pref("action_buttons_screen_locs", sanitize_action_button_positions(user.client.prefs.action_buttons_screen_locs))

/**
 * This is a silly proc used in hud code code to determine what icon and icon state we should be using
 * for hud elements (such as action buttons) that don't have their own icon and icon state set.
 *
 * It returns a list, which is pretty much just a struct of info
 */
/datum/hud/proc/get_action_buttons_icons()
	. = list()
	.["bg_icon"] = ui_style
	.["bg_state"] = "template"

//see human and alien hud for specific implementations.

/mob/proc/update_action_buttons_icon(status_only = FALSE)
	if(QDELETED(src))
		return
	for(var/X in actions)
		var/datum/action/A = X
		A.UpdateButtons(status_only)

/**
 * This proc handles adding all of the mob's actions to their screen
 *
 * If you just need to update existing buttons, use [/mob/proc/update_mob_action_buttons]!
 *
 * Arguments:
 * * update_flags - reload_screen - bool, if TRUE, this proc will add the button to the screen of the passed mob as well
 */
/mob/proc/update_action_buttons(reload_screen = FALSE)
	if(QDELETED(src))
		return
	if(!hud_used || !client)
		return

	if(hud_used.hud_shown != HUD_STYLE_STANDARD)
		return

	for(var/datum/action/action as anything in actions)
		var/atom/movable/screen/movable/action_button/button = action.viewers[hud_used]
		action.UpdateButtons()
		if(reload_screen && button)
			client.screen += button

	if(reload_screen)
		client.screen |= hud_used.pinned_action_buttons
		hud_used.update_our_owner()
	// This holds the logic for the palette buttons
	hud_used.palette_actions.refresh_actions()

/atom/movable/screen/button_palette
	desc = "<b>Перетащите</b> кнопку, чтобы переместить её<br><b>Shift+ЛКМ</b> — сбросить позицию и закрепление кнопки<br><b>Ctrl+ЛКМ</b> — скрыть или показать кнопку в палитре<br><b>Ctrl+ПКМ</b> — закрепить или открепить кнопку при потере действия<br><b>Alt+ЛКМ</b> по палитре — сбросить все кнопки и закрепления"
	icon = 'icons/hud/64x16_actions.dmi'
	icon_state = "screen_gen_palette"
	screen_loc = ui_action_palette
	mouse_over_pointer = MOUSE_HAND_POINTER
	var/datum/hud/our_hud
	var/expanded = FALSE
	/// Id of any currently running timers that set our color matrix
	var/color_timer_id

/atom/movable/screen/button_palette/Destroy()
	if(our_hud)
		our_hud.mymob?.client?.screen -= src
		our_hud.toggle_palette = null
		our_hud = null
	return ..()

/atom/movable/screen/button_palette/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	update_appearance()

/atom/movable/screen/button_palette/proc/set_hud(datum/hud/our_hud)
	src.our_hud = our_hud
	refresh_owner()

/atom/movable/screen/button_palette/update_name(updates)
	. = ..()
	if(expanded)
		name = "Hide Buttons"
	else
		name = "Show Buttons"

/atom/movable/screen/button_palette/proc/refresh_owner()
	var/mob/viewer = our_hud.mymob
	if(viewer.client)
		viewer.client.screen |= src

	var/list/settings = our_hud.get_action_buttons_icons()
	var/ui_icon = "[settings["bg_icon"]]"
	var/static/regex/R
	if(!R)
		R = new(@"(screen_.+?)[\./]")
	R.Find(ui_icon)

	icon_state = "[R.group[1]]_palette"

/atom/movable/screen/button_palette/MouseEntered(location, control, params)
	. = ..()
	if(QDELETED(src))
		return
	show_tooltip(params)

/atom/movable/screen/button_palette/MouseExited()
	closeToolTip(usr)
	return ..()

/atom/movable/screen/button_palette/proc/show_tooltip(params)
	openToolTip(usr, src, params, title = name, content = desc)

GLOBAL_LIST_INIT(palette_added_matrix, list(0.4,0.5,0.2,0, 0,1.4,0,0, 0,0.4,0.6,0, 0,0,0,1, 0,0,0,0))
GLOBAL_LIST_INIT(palette_removed_matrix, list(1.4,0,0,0, 0.7,0.4,0,0, 0.4,0,0.6,0, 0,0,0,1, 0,0,0,0))

/atom/movable/screen/button_palette/proc/play_item_added()
	color_for_now(GLOB.palette_added_matrix)

/atom/movable/screen/button_palette/proc/play_item_removed()
	color_for_now(GLOB.palette_removed_matrix)

/atom/movable/screen/button_palette/proc/color_for_now(list/color)
	if(color_timer_id)
		return
	add_atom_colour(color, TEMPORARY_COLOUR_PRIORITY) //We unfortunately cannot animate matrix colors. Curse you lummy it would be ~~non~~trivial to interpolate between the two valuessssssssss
	color_timer_id = addtimer(CALLBACK(src, PROC_REF(remove_color), color), 2 SECONDS)

/atom/movable/screen/button_palette/proc/remove_color(list/to_remove)
	color_timer_id = null
	remove_atom_colour(TEMPORARY_COLOUR_PRIORITY, to_remove)

/atom/movable/screen/button_palette/proc/can_use(mob/user)
	if (isobserver(user))
		var/mob/dead/observer/O = user
		return !O.observetarget
	return TRUE

/atom/movable/screen/button_palette/Click(location, control, params)
	if(!can_use(usr))
		return

	var/list/modifiers = params2list(params)

	if(LAZYACCESS(modifiers, ALT_CLICK))
		for(var/atom/movable/screen/movable/action_button/pinned_button as anything in usr.hud_used.pinned_action_buttons.Copy())
			if(!pinned_button.linked_action)
				pinned_button.dump_save()
			pinned_button.set_pinned(FALSE)
		for(var/datum/action/action as anything in usr.actions) // Reset action positions to default
			for(var/datum/hud/hud as anything in action.viewers)
				var/atom/movable/screen/movable/action_button/button = action.viewers[hud]
				hud.position_action(button, SCRN_OBJ_DEFAULT)
		to_chat(usr, span_notice("Позиции и закрепления кнопок действий сброшены."))
		return TRUE

	set_expanded(!expanded)

/atom/movable/screen/button_palette/proc/clicked_while_open(datum/source, atom/target, atom/location, control, params, mob/user)
	if(istype(target, /atom/movable/screen/movable/action_button) || istype(target, /atom/movable/screen/palette_scroll) || target == src) // If you're clicking on an action button, or us, you can live
		return
	set_expanded(FALSE)
	if(source)
		UnregisterSignal(source, COMSIG_CLIENT_CLICK)

/atom/movable/screen/button_palette/proc/set_expanded(new_expanded)
	var/datum/action_group/our_group = our_hud.palette_actions
	if(!length(our_group.actions)) //Looks dumb, trust me lad
		new_expanded = FALSE
	if(expanded == new_expanded)
		return

	expanded = new_expanded
	our_group.refresh_actions()
	update_appearance()

	// usr тут может не быть вовсе: сюда приходят и через удаление моба (qdel -> HideFrom ->
	// hide_action -> remove_action), а не только по клику игрока.
	if(!usr?.client)
		return

	if(expanded)
		RegisterSignal(usr.client, COMSIG_CLIENT_CLICK, PROC_REF(clicked_while_open))
	else
		UnregisterSignal(usr.client, COMSIG_CLIENT_CLICK)

	closeToolTip(usr) //Our tooltips are now invalid, can't seem to update them in one frame, so here, just close them

/atom/movable/screen/palette_scroll
	icon = 'icons/mob/screen_gen.dmi'
	screen_loc = ui_palette_scroll
	mouse_over_pointer = MOUSE_HAND_POINTER
	/// How should we move the palette's actions?
	/// Positive scrolls down the list, negative scrolls back
	var/scroll_direction = 0
	var/datum/hud/our_hud

/atom/movable/screen/palette_scroll/proc/can_use(mob/user)
	if (isobserver(user))
		var/mob/dead/observer/O = user
		return !O.observetarget
	return TRUE

/atom/movable/screen/palette_scroll/proc/set_hud(datum/hud/our_hud)
	src.our_hud = our_hud
	refresh_owner()

/atom/movable/screen/palette_scroll/proc/refresh_owner()
	var/mob/viewer = our_hud.mymob
	if(viewer.client)
		viewer.client.screen |= src

	var/list/settings = our_hud.get_action_buttons_icons()
	icon = settings["bg_icon"]

/atom/movable/screen/palette_scroll/Click(location, control, params)
	if(!can_use(usr))
		return
	our_hud.palette_actions.scroll(scroll_direction)

/atom/movable/screen/palette_scroll/MouseEntered(location, control, params)
	. = ..()
	if(QDELETED(src))
		return
	openToolTip(usr, src, params, title = name, content = desc)

/atom/movable/screen/palette_scroll/MouseExited()
	closeToolTip(usr)
	return ..()

/atom/movable/screen/palette_scroll/down
	name = "Scroll Down"
	desc = "<b>Нажмите</b>, чтобы прокрутить расположенные выше действия вниз."
	icon_state = "scroll_down"
	scroll_direction = 1

/atom/movable/screen/palette_scroll/down/Destroy()
	if(our_hud)
		our_hud.mymob?.client?.screen -= src
		our_hud.palette_down = null
		our_hud = null
	return ..()

/atom/movable/screen/palette_scroll/up
	name = "Scroll Up"
	desc = "<b>Нажмите</b>, чтобы прокрутить расположенные выше действия вверх."
	icon_state = "scroll_up"
	scroll_direction = -1

/atom/movable/screen/palette_scroll/up/Destroy()
	if(our_hud)
		our_hud.mymob?.client?.screen -= src
		our_hud.palette_up = null
		our_hud = null
	return ..()

/// Exists so you have a place to put your buttons when you move them around
/atom/movable/screen/action_landing
	name = "Button Space"
	desc = "<b>Перетащите</b> кнопку в это место,<br>чтобы добавить её в группу"
	icon = 'icons/mob/screen_gen.dmi'
	icon_state = "reserved"
	// We want our whole 32x32 space to be clickable, so dropping's forgiving
	mouse_opacity = MOUSE_OPACITY_OPAQUE
	var/datum/action_group/owner

/atom/movable/screen/action_landing/Destroy()
	if(owner)
		owner.landing = null
		owner?.owner?.mymob?.client?.screen -= src
		owner.refresh_actions()
		owner = null
	return ..()

/atom/movable/screen/action_landing/proc/set_owner(datum/action_group/owner)
	src.owner = owner
	refresh_owner()

/atom/movable/screen/action_landing/proc/refresh_owner()
	var/datum/hud/our_hud = owner.owner
	var/mob/viewer = our_hud.mymob
	if(viewer.client)
		viewer.client.screen |= src

	var/list/settings = our_hud.get_action_buttons_icons()
	icon = settings["bg_icon"]

/// Reacts to having a button dropped on it
/atom/movable/screen/action_landing/proc/hit_by(atom/movable/screen/movable/action_button/button)
	var/datum/hud/our_hud = owner.owner
	our_hud.position_action(button, owner.location)

/atom/movable/screen/movable/action_button/proc/update_keybind_maptext(key)
	cut_overlay(keybind_maptext)
	if(!key)
		return
	keybind_maptext = new
	keybind_maptext.maptext = MAPTEXT("<span style='text-align: right'>[key]</span>")
	keybind_maptext.transform = keybind_maptext.transform.Translate(-4, length(key) > 1 ? -6 : 2) //with modifiers, its placed lower so cooldown is visible
	add_overlay(keybind_maptext)
