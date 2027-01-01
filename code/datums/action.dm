#define AB_CHECK_RESTRAINED 1
#define AB_CHECK_STUN 2
#define AB_CHECK_LYING 4
#define AB_CHECK_CONSCIOUS 8
#define AB_CHECK_ALIVE 16

	/// The name of the action
/datum/action
	var/name = "Generic Action"
	/// The description of what the action does, shown in button tooltips
	var/desc = null
	/// The target the action is attached to. If the target datum is deleted, the action is as well.
	/// Set in New() via the proc link_to(). PLEASE set a target if you're making an action
	var/datum/target = null
	/// Where any buttons we create should be by default. Accepts screen_loc and location defines
	var/default_button_position = SCRN_OBJ_IN_LIST
	/// This is who currently owns the action, and most often, this is who is using the action if it is triggered
	/// This can be the same as "target" but is not ALWAYS the same - this is set and unset with Grant() and Remove()
	var/mob/owner
	/// Flags that will determine of the owner / user of the action can... use the action
	var/check_flags = NONE
	var/required_mobility_flags = MOBILITY_USE
	var/processing = FALSE
	/// Whether the button becomes transparent when it can't be used, or just reddened
	var/transparent_when_unavailable = TRUE
	///List of all mobs that are viewing our action button -> A unique movable for them to view.
	var/list/viewers = list()

	/// full key we are bound to
	var/full_key

	var/atom/movable/screen/movable/action_button/button = null
	/// The style the button's tooltips appear to be
	var/buttontooltipstyle = ""

	/// This is the file for the BACKGROUND underlay icon of the button
	var/button_icon = 'icons/mob/actions/backgrounds.dmi'
	/// This is the icon state state for the BACKGROUND underlay icon of the button
	/// (If set to ACTION_BUTTON_DEFAULT_BACKGROUND, uses the hud's default background)
	var/background_icon_state = ACTION_BUTTON_DEFAULT_BACKGROUND

	/// This is the file for the icon that appears on the button
	var/icon_icon = 'icons/mob/actions.dmi'
	/// This is the icon state for the icon that appears on the button
	var/button_icon_state = "default"
	var/button_overlay_state

/datum/action/New(Target)
	link_to(Target)

/datum/action/proc/link_to(Target)
	target = Target
	RegisterSignal(Target, COMSIG_PARENT_QDELETING, PROC_REF(clear_ref), override = TRUE)

	if(isatom(Target))
		RegisterSignal(Target, COMSIG_ATOM_UPDATED_ICON, PROC_REF(OnUpdatedIcon))

/datum/action/Destroy()
	if(owner)
		Remove(owner)
	// Обнулить свой target было мало: сам предмет продолжал держать нас в actions, а его
	// собственный Destroy() до нас мог и не дойти (действие переживало предмет, если
	// удалялось отдельно). Вычёркиваемся сами.
	if(isitem(target))
		var/obj/item/item_target = target
		LAZYREMOVE(item_target.actions, src)
	target = null
	QDEL_LIST_ASSOC_VAL(viewers) // Qdel the buttons in the viewers list **NOT THE HUDS**
	return ..()

/// Signal proc that clears any references based on the owner or target deleting
/// If the owner's deleted, we will simply remove from them, but if the target's deleted, we will self-delete
/datum/action/proc/clear_ref(datum/ref)
	SIGNAL_HANDLER
	if(QDELETED(src))
		return
	if(ref == owner)
		Remove(owner)
	if(ref == target)
		qdel(src)

/datum/action/proc/Grant(mob/grant_to)
	if(isnull(grant_to))
		Remove(owner)
		return
	if(grant_to == owner)
		return // We already have it
	var/mob/previous_owner = owner
	// Сначала снимаем всё с прежнего владельца и только потом перезаписываем owner:
	// Remove() отписывает сигналы по owner, и при обратном порядке она отписывала
	// уже нового владельца, а подписки старого утекали - следующий Grant на того же
	// моба ловил "mob_statchange overridden. Use override = TRUE..." (маска в руки).
	if(!isnull(previous_owner))
		Remove(previous_owner)
	owner = grant_to
	RegisterSignal(owner, COMSIG_PARENT_QDELETING, PROC_REF(clear_ref), override = TRUE)

	// Register some signals based on our check_flags
	// so that our button icon updates when relevant
	if(check_flags & AB_CHECK_CONSCIOUS)
		RegisterSignal(owner, COMSIG_MOB_STATCHANGE, PROC_REF(update_status_on_signal))

	RegisterSignal(grant_to, COMSIG_MOB_KEYDOWN, PROC_REF(keydown), override = TRUE)
	GiveAction(grant_to)

/datum/action/proc/Remove(mob/remove_from)
	SHOULD_CALL_PARENT(TRUE)

	// Снимок обязателен: qdel кнопки внутри цикла зовёт action_button/Destroy, а тот
	// делает `linked_action.viewers -= our_hud`. Правка списка прямо во время
	// `for(... in viewers)` сдвигает индекс и пропускает следующий hud - его кнопка
	// остаётся жить с linked_action на нас и держит экшен до конца раунда.
	for(var/datum/hud/hud in viewers.Copy())
		var/atom/movable/screen/movable/action_button/button = viewers[hud]
		if(hud.mymob)
			HideFrom(hud.mymob)
		// HideFrom ищет кнопку по mymob.hud_used; если HUD мобу успели заменить,
		// поиск промахнётся и кнопка переживёт экшен. Добиваем по снимку.
		if(!QDELETED(button) && button.linked_action == src)
			qdel(button) // Mob destroyed; remove orphaned button to prevent GC failure
	LAZYREMOVE(remove_from?.actions, src) // We aren't always properly inserted into the viewers list, gotta make sure that action's cleared
	viewers = list()

	if(isnull(owner))
		return
	UnregisterSignal(owner, COMSIG_PARENT_QDELETING)

	// Clean up our check_flag signals
	UnregisterSignal(owner, list(
		COMSIG_MOB_STATCHANGE
	))

	if(target == owner)
		RegisterSignal(target, COMSIG_PARENT_QDELETING, PROC_REF(clear_ref), override = TRUE)
	UnregisterSignal(remove_from, COMSIG_MOB_KEYDOWN)
	if(owner == remove_from)
		owner = null

/// Actually triggers the effects of the action.
/// Called when the on-screen button is clicked, for example.
/datum/action/proc/Trigger(trigger_flags)
	if(!IsAvailable())
		return FALSE
	if(SEND_SIGNAL(src, COMSIG_ACTION_TRIGGER, target, owner) & COMPONENT_ACTION_BLOCK_TRIGGER)
		return FALSE
	return TRUE

/datum/action/proc/Process()
	return

/**
 * Whether our action is currently available to use or not
 * * silent - If false this is being called to check if we have any messages to show to the owner
 */
/datum/action/proc/IsAvailable(silent = FALSE)
	if(!owner || QDELETED(owner))
		return FALSE
	var/mob/living/L = owner
	if(istype(L) && !CHECK_ALL_MOBILITY(L, required_mobility_flags))
		return FALSE
	if(check_flags & AB_CHECK_RESTRAINED)
		if(owner.restrained())
			return FALSE
	if(check_flags & AB_CHECK_STUN)
		if(istype(L) && !CHECK_MOBILITY(L, MOBILITY_USE))
			return FALSE
	if(check_flags & AB_CHECK_LYING)
		if(istype(L) && !CHECK_MOBILITY(L, MOBILITY_STAND))
			// if (!silent)
			// 	owner.balloon_alert(owner, "must stand up!")
			return FALSE
	if(check_flags & AB_CHECK_CONSCIOUS)
		if(owner.stat)
			if (!silent)
				owner.balloon_alert(owner, "unconscious!")
			return FALSE
	if(check_flags & AB_CHECK_ALIVE)
		if(owner.stat == DEAD)
			return FALSE
	if(SEND_SIGNAL(src, COMSIG_ACTION_ISAVAILABLE, target, owner, silent) & COMPONENT_ACTION_NOT_AVAILABLE)
		return FALSE
	return TRUE

/datum/action/proc/format_tooltip(mob/viewer, base_description)
	return base_description

/datum/action/proc/UpdateButtons(status_only, force)
	for(var/datum/hud/hud in viewers)
		var/atom/movable/screen/movable/button = viewers[hud]
		UpdateButton(button, status_only, force)

/datum/action/proc/UpdateButton(atom/movable/screen/movable/action_button/button, status_only = FALSE, force = FALSE)
	if(!button)
		return
	if(!status_only)
		button.name = name
		button.desc = desc
		if(owner?.hud_used && background_icon_state == ACTION_BUTTON_DEFAULT_BACKGROUND)
			var/list/settings = owner.hud_used.get_action_buttons_icons()
			if(button.icon != settings["bg_icon"])
				button.icon = settings["bg_icon"]
			if(button.icon_state != settings["bg_state"])
				button.icon_state = settings["bg_state"]
		else
			var/background_file = background_icon_file()
			if(button.icon != background_file)
				button.icon = background_file
			if(button.icon_state != background_icon_state)
				button.icon_state = background_icon_state

		ApplyIcon(button, force)
		update_button_status(button)

	if(button_overlay_state)
		button.cut_overlay(button.button_overlay)
		button.button_overlay = mutable_appearance(icon = 'icons/mob/actions.dmi', icon_state = button_overlay_state)
		button.add_overlay(button.button_overlay)

	button.update_pinned_marker()
	if(!IsAvailable(TRUE))
		button.color = transparent_when_unavailable ? rgb(128,0,0,128) : rgb(128,0,0)
	else
		button.color = rgb(255,255,255,255)
		return TRUE

/// Способности еретика узнаются по фону bg_ecult и берут его из своего листа, а не из backgrounds.dmi tg.
/datum/action/proc/background_icon_file()
	if(background_icon_state == "bg_ecult")
		return 'modular_bluemoon/icons/mob/actions/heretic_backgrounds.dmi'
	return button_icon

/datum/action/proc/ApplyIcon(atom/movable/screen/movable/action_button/current_button, force = FALSE)
	if(icon_icon && button_icon_state && ((current_button.button_icon_state != button_icon_state) || force))
		current_button.cut_overlays()
		current_button.add_overlay(mutable_appearance(icon_icon, button_icon_state))
		current_button.button_icon_state = button_icon_state

/datum/action/proc/update_button_status(atom/movable/screen/movable/action_button/current_button, force = FALSE)
	current_button.update_keybind_maptext(full_key)
	if(IsAvailable(TRUE))
		current_button.color = rgb(255,255,255,255)
	else
		current_button.color = transparent_when_unavailable ? rgb(128,0,0,128) : rgb(128,0,0)

/datum/action/ghost
	icon_icon = 'icons/mob/mob.dmi'
	button_icon_state = "ghost"
	name = "Ghostize"
	desc = "Превратитесь в призрака и свободно вернитесь в свое тело."

/datum/action/ghost/Trigger()
	if(!..())
		return FALSE
	var/mob/M = target
	M.ghostize(can_reenter_corpse = TRUE, voluntary = TRUE)

/datum/action/proc/OnUpdatedIcon()
	SIGNAL_HANDLER
	UpdateButtons(force = TRUE)

/// Gives our action to the passed viewer.
/// Puts our action in their actions list and shows them the button.
/datum/action/proc/GiveAction(mob/viewer)
	var/datum/hud/our_hud = viewer.hud_used
	if(viewers[our_hud]) // Already have a copy of us? go away
		return

	LAZYOR(viewer.actions, src) // Move this in
	ShowTo(viewer)

/// Adds our action button to the screen of the passed viewer.
/datum/action/proc/ShowTo(mob/viewer)
	var/datum/hud/our_hud = viewer.hud_used
	if(!our_hud || viewers[our_hud]) // There's no point in this if you have no hud in the first place
		return

	var/atom/movable/screen/movable/action_button/button = our_hud.find_pinned_action(src)
	var/restoring_pinned = !isnull(button)
	if(!button)
		button = CreateButton()
		SetId(button, viewer)
	else
		button.linked_action = src
		button.actiontooltipstyle = buttontooltipstyle

	button.our_hud = our_hud
	viewers[our_hud] = button
	if(viewer.client)
		viewer.client.screen += button

	if(restoring_pinned)
		UpdateButton(button, force = TRUE)
	else
		button.load_position(viewer)
	viewer.update_action_buttons()

/// Removes our action from the passed viewer.
/datum/action/proc/HideFrom(mob/viewer)
	var/datum/hud/our_hud = viewer.hud_used
	var/atom/movable/screen/movable/action_button/button = viewers[our_hud]
	LAZYREMOVE(viewer.actions, src)
	if(button)
		if(button.pinned && viewer == owner && !QDELETED(viewer) && !QDELETED(our_hud))
			button.detach_pinned_action()
		else
			qdel(button)

/datum/action/proc/CreateButton()
	var/atom/movable/screen/movable/action_button/button = new()
	button.name = name
	button.linked_action = src
	button.actiontooltipstyle = buttontooltipstyle
	if(desc)
		button.desc = desc
	return button

/datum/action/proc/SetId(atom/movable/screen/movable/action_button/our_button, mob/owner)
	//button id generation
	var/bitfield = 0
	for(var/datum/action/action in owner.actions)
		if(action == src) // This could be us, which is dumb
			continue
		var/atom/movable/screen/movable/action_button/button = action.viewers[owner.hud_used]
		if(action.name == name && button?.id)
			bitfield |= button.id

	for(var/atom/movable/screen/movable/action_button/pinned_button as anything in owner.hud_used.pinned_action_buttons)
		if(pinned_button.name == name)
			bitfield |= pinned_button.id

	bitfield = ~bitfield // Flip our possible ids, so we can check if we've found a unique one
	for(var/i in 0 to 23) // We get 24 possible bitflags in dm
		var/bitflag = 1 << i // Shift us over one
		if(bitfield & bitflag)
			our_button.id = bitflag
			return

/// A general use signal proc that reacts to an event and updates JUST our button's status
/datum/action/proc/update_status_on_signal(datum/source, new_stat, old_stat)
	SIGNAL_HANDLER
	if(QDELETED(src))
		return
	UpdateButton(status_only = TRUE)

//Presets for item actions
/datum/action/item_action
	check_flags = AB_CHECK_RESTRAINED|AB_CHECK_STUN|AB_CHECK_LYING|AB_CHECK_CONSCIOUS
	button_icon_state = null
	// If you want to override the normal icon being the item
	// then change this to an icon state

/datum/action/item_action/New(Target)
	..()
	var/obj/item/I = target
	LAZYINITLIST(I.actions)
	I.actions += src

/datum/action/item_action/Destroy()
	var/obj/item/I = target
	if(I?.actions)
		I.actions -= src
		UNSETEMPTY(I.actions)
	return ..()

/datum/action/item_action/Trigger(trigger_flags)
	. = ..()
	if(!.)
		return FALSE
	if(target)
		var/obj/item/I = target
		I.ui_action_click(owner, src)
	return TRUE

/datum/action/item_action/ApplyIcon(atom/movable/screen/movable/action_button/current_button, force)
	var/obj/item/item_target = target
	if(button_icon && button_icon_state)
		// If set, use the custom icon that we set instead
		// of the item appearence
		..()
	else if((target && current_button.appearance_cache != item_target.appearance) || force) //replace with /ref comparison if this is not valid.
		var/old_layer = item_target.layer
		var/old_plane = item_target.plane
		var/old_pixel_x = item_target.pixel_x
		var/old_pixel_y = item_target.pixel_y
		var/old_pixel_z = item_target.pixel_z
		var/old_pixel_w = item_target.pixel_w

		item_target.layer = FLOAT_LAYER //AAAH
		item_target.plane = FLOAT_PLANE //^ what that guy said
		item_target.pixel_x = 0
		item_target.pixel_y = 0
		item_target.pixel_z = 0
		item_target.pixel_w = 0

		current_button.filters = null
		current_button.cut_overlays()
		current_button.add_overlay(item_target)

		item_target.layer = old_layer
		item_target.plane = old_plane
		item_target.pixel_x = old_pixel_x
		item_target.pixel_y = old_pixel_y
		item_target.pixel_z = old_pixel_z
		item_target.pixel_w = old_pixel_w
		current_button.appearance_cache = item_target.appearance

/datum/action/item_action/toggle_light
	name = "Toggle Light"

/datum/action/item_action/toggle_light/pda/Trigger(trigger_flags)
	if(istype(target, /obj/item/modular_computer/pda))
		var/obj/item/modular_computer/pda/P = target
		return P.toggle_light(owner)

/datum/action/item_action/toggle_hood
	name = "Toggle Hood"

/datum/action/item_action/toggle_firemode
	icon_icon = 'icons/mob/actions/actions_items.dmi'
	button_icon_state = "fireselect_no"
	name = "Toggle Firemode"

/datum/action/item_action/rcl_col
	name = "Change Cable Color"
	icon_icon = 'icons/mob/actions/actions_items.dmi'
	button_icon_state = "rcl_rainbow"

/datum/action/item_action/rcl_gui
	name = "Toggle Fast Wiring Gui"
	icon_icon = 'icons/mob/actions/actions_items.dmi'
	button_icon_state = "rcl_gui"

/datum/action/item_action/startchainsaw
	name = "Pull The Starting Cord"

/datum/action/item_action/toggle_gunlight
	name = "Toggle Gunlight"

/datum/action/item_action/toggle_mode
	name = "Toggle Mode"

/datum/action/item_action/toggle_barrier_spread
	name = "Toggle Barrier Spread"

/datum/action/item_action/equip_unequip_TED_Gun
	name = "Equip/Unequip TED Gun"

/datum/action/item_action/toggle_paddles
	name = "Toggle Paddles"

/datum/action/item_action/set_internals
	name = "Set Internals"
	default_button_position = SCRN_OBJ_INSERT_FIRST
	button_overlay_state = "ab_goldborder"

/datum/action/item_action/set_internals/UpdateButton(atom/movable/screen/movable/action_button/button, status_only = FALSE, force)
	if(!..()) // no button available
		return
	if(!iscarbon(owner))
		return
	var/mob/living/carbon/C = owner
	if(target == C.internal)
		button.icon_state = "template_active"

/datum/action/item_action/pick_color
	name = "Choose A Color"

/datum/action/item_action/toggle_mister
	name = "Toggle Mister"

/datum/action/item_action/activate_injector
	name = "Activate Injector"

/datum/action/item_action/toggle_helmet_light
	name = "Toggle Helmet Light"

/datum/action/item_action/toggle_welding_screen
	name = "Toggle Welding Screen"
	check_flags = AB_CHECK_RESTRAINED|AB_CHECK_STUN|AB_CHECK_CONSCIOUS
	required_mobility_flags = NONE
	icon_icon = 'icons/obj/clothing/hats.dmi'
	button_icon_state = "weldvisor" 			// for easier indication

/datum/action/item_action/toggle_welding_screen/Trigger()
	var/obj/item/clothing/head/hardhat/weldhat/H = target
	if(istype(H))
		H.toggle_welding_screen(owner)

/datum/action/item_action/toggle_welding_screen/plasmaman

/datum/action/item_action/toggle_welding_screen/plasmaman/Trigger()
	var/obj/item/clothing/head/helmet/space/plasmaman/H = target
	if(istype(H))
		H.toggle_welding_screen(owner)

/datum/action/item_action/toggle_headphones
	name = "Toggle Headphones"
	desc = "УНТЗ УНТЗ УНТЗ"

/datum/action/item_action/toggle_headphones/Trigger()
	var/obj/item/clothing/ears/headphones/H = target
	if(istype(H))
		H.toggle(owner)

/datum/action/item_action/toggle_unfriendly_fire
	name = "Toggle Friendly Fire \[ON\]"
	desc = "Включает или отключает урон союзникам от взрывов дубины."
	icon_icon = 'icons/mob/actions/actions_items.dmi'
	button_icon_state = "vortex_ff_on"

/datum/action/item_action/toggle_unfriendly_fire/Trigger()
	if(..())
		UpdateButtons()

/datum/action/item_action/toggle_unfriendly_fire/UpdateButton(atom/movable/screen/movable/action_button/button, status_only = FALSE, force)
	if(istype(target, /obj/item/hierophant_club))
		var/obj/item/hierophant_club/H = target
		if(H.friendly_fire_check)
			button_icon_state = "vortex_ff_off"
			name = "Toggle Friendly Fire \[OFF\]"
		else
			button_icon_state = "vortex_ff_on"
			name = "Toggle Friendly Fire \[ON\]"
	..()

/datum/action/item_action/vortex_recall
	name = "Vortex Recall"
	desc = "В любой момент переносит вас и всех поблизости к привязанному маяку иерофанта.<br>Если маяк ещё прикреплён к дубине, отсоединяет его."
	icon_icon = 'icons/mob/actions/actions_items.dmi'
	button_icon_state = "vortex_recall"

/datum/action/item_action/vortex_recall/IsAvailable(silent = FALSE)
	if(istype(target, /obj/item/hierophant_club))
		var/obj/item/hierophant_club/H = target
		if(H.teleporting)
			return FALSE
	return ..()

/datum/action/item_action/clock
	icon_icon = 'icons/mob/actions/actions_clockcult.dmi'
	background_icon_state = "bg_clock"
	buttontooltipstyle = "clockcult"

/datum/action/item_action/clock/IsAvailable(silent = FALSE)
	if(!is_servant_of_ratvar(owner))
		return FALSE
	return ..()

/datum/action/item_action/clock/toggle_visor
	name = "Create Judicial Marker"
	desc = "Позволяет создать оглушающую метку правосудия в любой видимой точке. Нажмите ещё раз, чтобы отключить."

/datum/action/item_action/clock/toggle_visor/IsAvailable(silent = FALSE)
	if(!is_servant_of_ratvar(owner))
		return FALSE
	if(istype(target, /obj/item/clothing/glasses/judicial_visor))
		var/obj/item/clothing/glasses/judicial_visor/V = target
		if(V.recharging)
			return FALSE
	return ..()

/datum/action/item_action/clock/hierophant
	name = "Hierophant Network"
	desc = "Позволяет вам незаметно разговаривать со всеми остальными слугами. Слушатели поблизости могут услышать ваш шепот, поэтому обязательно делайте это конфиденциально."
	button_icon_state = "hierophant_slab"

/datum/action/item_action/clock/quickbind
	name = "Quickbind"
	desc = "Если вы видите это, отправьте отчет об ошибке."
	var/scripture_index = 0 //the index of the scripture we're associated with

/datum/action/item_action/toggle_helmet_flashlight
	name = "Toggle Helmet Flashlight"

/datum/action/item_action/toggle_helmet_mode
	name = "Toggle Helmet Mode"

/datum/action/item_action/toggle

/datum/action/item_action/toggle/New(Target)
	..()
	var/obj/item/item_target = target
	name = "Toggle [item_target.name]"

/datum/action/item_action/toggle_nv
	name = "Toggle Night Vision"
	var/stored_cutoffs
	var/stored_colour
	var/stored_darkness_view
	var/stored_lighting_alpha

/datum/action/item_action/toggle_nv/New(obj/item/clothing/glasses/target)
	. = ..()
	target.AddElement(/datum/element/update_icon_updates_onmob)
	if(length(target.color_cutoffs))
		stored_cutoffs = target.color_cutoffs
		target.color_cutoffs = list()
	if(target.darkness_view)
		stored_darkness_view = target.darkness_view
		target.darkness_view = 0
	if(!isnull(target.lighting_alpha))
		stored_lighting_alpha = target.lighting_alpha
		target.lighting_alpha = null
	stored_colour = target.glass_colour_type
	target.flash_protect = 0
	target.update_icon()

/datum/action/item_action/toggle_nv/Trigger(trigger_flags)
	. = ..()
	if(!.)
		return FALSE
	if(!istype(target, /obj/item/clothing/glasses))
		return
	var/obj/item/clothing/glasses/goggles = target
	var/mob/living/carbon/holder = goggles.loc
	if(!istype(holder) || holder.glasses != goggles)
		holder = null
	if(stored_cutoffs)
		goggles.color_cutoffs = stored_cutoffs
		goggles.darkness_view = stored_darkness_view
		goggles.lighting_alpha = stored_lighting_alpha
		goggles.flash_protect = initial(goggles.flash_protect)
		stored_cutoffs = null
		stored_darkness_view = null
		stored_lighting_alpha = null
		if(stored_colour && ishuman(holder))
			goggles.change_glass_color(holder, stored_colour)
		playsound(goggles, 'sound/items/night_vision_on.ogg', 30, TRUE, -3)
	else
		stored_cutoffs = goggles.color_cutoffs
		stored_darkness_view = goggles.darkness_view
		stored_lighting_alpha = goggles.lighting_alpha
		stored_colour = goggles.glass_colour_type
		goggles.color_cutoffs = list()
		goggles.darkness_view = 0
		goggles.lighting_alpha = null
		goggles.flash_protect = 0
		if(stored_colour && ishuman(holder))
			goggles.change_glass_color(holder, null)
		playsound(goggles, 'sound/machines/click.ogg', 30, TRUE, -3)
	holder?.update_sight()
	goggles.update_icon()

/datum/action/item_action/halt
	name = "HALT!"

/datum/action/item_action/toggle_voice_box
	name = "Toggle Voice Box"

/datum/action/item_action/change
	name = "Change"

// Само действие обрабатывает /obj/item/picket_sign/ui_action_click - собственный Trigger()
// здесь только уводил бы нас мимо IsAvailable() и держал вторую ссылку на плакат.
/datum/action/item_action/nano_picket_sign
	name = "Retext Nano Picket Sign"

/datum/action/item_action/adjust // Требует чтобы в .dmi было в конце нужной вам модельки окончание _up (Пример sechailer_up)

/datum/action/item_action/adjust/New(Target)
	..()
	var/obj/item/item_target = target
	name = "Adjust [item_target.name]"


/datum/action/item_action/switch_hud
	name = "Switch HUD"

/datum/action/item_action/toggle_wings
	name = "Toggle Wings"

/datum/action/item_action/toggle_human_head
	name = "Toggle Human Head"

/datum/action/item_action/toggle_helmet
	name = "Toggle Helmet"

/datum/action/item_action/toggle_jetpack
	name = "Toggle Jetpack"

/datum/action/item_action/jetpack_stabilization
	name = "Toggle Jetpack Stabilization"

/datum/action/item_action/jetpack_stabilization/IsAvailable(silent = FALSE)
	var/obj/item/tank/jetpack/J = target
	if(!istype(J) || !J.on)
		return FALSE
	return ..()

/datum/action/item_action/hands_free
	check_flags = AB_CHECK_CONSCIOUS
	required_mobility_flags = NONE

/datum/action/item_action/hands_free/activate
	name = "Activate"

/datum/action/item_action/hands_free/shift_nerves
	name = "Shift Nerves"

/datum/action/item_action/explosive_implant
	check_flags = NONE
	required_mobility_flags = NONE
	name = "Activate Explosive Implant"

/datum/action/item_action/chem_implant
	check_flags = NONE
	required_mobility_flags = NONE
	name = "Activate Chemical Implant"

/datum/action/item_action/toggle_research_scanner
	name = "Toggle Research Scanner"
	icon_icon = 'icons/mob/actions/actions_items.dmi'
	button_icon_state = "scan_mode"
	var/active = FALSE

/datum/action/item_action/toggle_research_scanner/Trigger()
	if(IsAvailable())
		active = !active
		if(active)
			ADD_TRAIT(owner, TRAIT_RESEARCH_SCANNER, CLOTHING_TRAIT)
		else
			REMOVE_TRAIT(owner, TRAIT_RESEARCH_SCANNER, CLOTHING_TRAIT)
		to_chat(owner, span_notice("Научный сканер [target] был [active ? "активирован" : "деактивирован"]."))
		return TRUE

/datum/action/item_action/toggle_research_scanner/Remove(mob/M)
	if(owner && active)
		REMOVE_TRAIT(owner, TRAIT_RESEARCH_SCANNER, CLOTHING_TRAIT)
		active = FALSE
	..()

/datum/action/item_action/instrument
	name = "Use Instrument"
	desc = "Используйте указанный инструмент"

/datum/action/item_action/instrument/Trigger()
	if(istype(target, /obj/item/instrument))
		var/obj/item/instrument/I = target
		I.interact(usr)
		return
	return ..()

/datum/action/item_action/organ_action
	name = "Organ Action"
	check_flags = AB_CHECK_CONSCIOUS

/datum/action/item_action/organ_action/IsAvailable(silent = FALSE)
	var/obj/item/organ/attached_organ = target
	if(!attached_organ.owner)
		return FALSE
	return ..()

/datum/action/item_action/organ_action/toggle
	name = "Toggle Organ"

/datum/action/item_action/organ_action/toggle/New(Target)
	..()
	var/obj/item/organ/organ_target = target
	name = "Toggle [organ_target.name]"

/datum/action/item_action/organ_action/use
	name = "Use Organ"

/datum/action/item_action/organ_action/use/New(Target)
	..()
	var/obj/item/organ/organ_target = target
	name = "Use [organ_target.name]"

/datum/action/item_action/organ_action/toggle_zoom
	name = "Toggle Zoom"
	icon_icon = 'icons/mob/actions/actions_items.dmi'
	button_icon_state = "sniper_zoom"

/datum/action/item_action/organ_action/toggle_zoom/New(Target)
	..()
	var/obj/item/organ/organ_target = target
	name = "Toggle [organ_target.name] Zoom"


/datum/action/item_action/cult_dagger
	name = "Draw Blood Rune"
	desc = "Используйте ритуальный кинжал, чтобы создать мощную руну крови."
	icon_icon = 'icons/mob/actions/actions_cult.dmi'
	button_icon_state = "draw"
	buttontooltipstyle = "cult"
	background_icon_state = "bg_demon"
	default_button_position = "6:157,4:-2"

/datum/action/item_action/cult_dagger/Grant(mob/M)
	if(!iscultist(M))
		Remove(owner)
		return
	return ..()

/datum/action/item_action/cult_dagger/Trigger()
	for(var/obj/item/H in owner.held_items) //In case we were already holding another dagger
		if(istype(H, /obj/item/melee/cultblade/dagger))
			H.attack_self(owner)
			return
	var/obj/item/I = target
	if(owner.can_equip(I, ITEM_SLOT_HANDS))
		owner.temporarilyRemoveItemFromInventory(I)
		owner.put_in_hands(I)
		I.attack_self(owner)
	else
		to_chat(owner, "<span class='cultitalic'>Your hands are full!</span>")

//MGS Box
/datum/action/item_action/agent_box
	name = "Deploy Box"
	desc = "Найдите внутренний покой здесь, в коробке."
	check_flags = AB_CHECK_RESTRAINED|AB_CHECK_STUN|AB_CHECK_CONSCIOUS
	background_icon_state = "bg_agent"
	icon_icon = 'icons/mob/actions/actions_items.dmi'
	button_icon_state = "deploy_box"
	var/cooldown = 0
	var/boxtype = /obj/structure/closet/cardboard/agent

//Handles open and closing the box
/datum/action/item_action/agent_box/Trigger()
	. = ..()
	if(!.)
		return FALSE
	if(istype(owner.loc, /obj/structure/closet/cardboard/agent))
		var/obj/structure/closet/cardboard/agent/box = owner.loc
		owner.playsound_local(box, 'sound/misc/box_deploy.ogg', 50, TRUE)
		box.open()
		return
	//Box closing from here on out.
	if(!isturf(owner.loc)) //Don't let the player use this to escape mechs/welded closets.
		to_chat(owner, "<span class = 'notice'>You need more space to activate this implant.</span>")
		return
	if(cooldown < world.time - 100)
		var/box = new boxtype(owner.drop_location())
		owner.forceMove(box)
		cooldown = world.time
		owner.playsound_local(box, 'sound/misc/box_deploy.ogg', 50, TRUE)

/datum/action/item_action/removeAPCs
	name = "Relinquish APC"
	desc = "Отпустить ЛКП, передать управление обратно на станцию."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "hijackx"

/datum/action/item_action/removeAPCs/Trigger()
	var/list/areas = list()
	for (var/area/a in owner.siliconaccessareas)
		areas[a.name] = a
	var/removeAPC = tgui_input_list(usr, "Выберите ЛКП для отключения управления:", "Отключение управления ЛКП", areas, 1)
	if (!removeAPC)
		return
	var/area/area = areas[removeAPC]
	var/obj/machinery/power/apc/apc = area.get_apc()
	if (!apc || !(area in owner.siliconaccessareas))
		return
	apc.hijacker = null
	apc.update_icon()
	apc.set_hijacked_lighting()
	owner.toggleSiliconAccessArea(area)

/datum/action/item_action/accessAPCs
	name = "Access APC Interface"
	desc = "Откройте интерфейс ЛКП."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "hijacky"

/datum/action/item_action/accessAPCs/Trigger()
	var/list/areas = list()
	for (var/area/a in owner.siliconaccessareas)
		areas[a.name] = a
	var/accessAPC = tgui_input_list(usr, "Выберите ЛКП для доступа:", "Интерфейс ЛКП", areas, 1)
	if (!accessAPC)
		return
	var/area/area = areas[accessAPC]
	var/obj/machinery/power/apc/apc = area.get_apc()
	if (!apc || !(area in owner.siliconaccessareas))
		return
	apc.ui_interact(owner)

/datum/action/item_action/stealthmodetoggle
	name = "Toggle Stealth Mode"
	desc = "Переключает режим скрытности на имплантате захвата."
	icon_icon = 'icons/obj/implants.dmi'
	button_icon_state = "hijackz"

/datum/action/item_action/stealthmodetoggle/Trigger()
	var/obj/item/implant/hijack/H = target
	if (!istype(H))
		return
	if (H.stealthcooldown > world.time)
		to_chat(owner,"<span class='warning'>The hijack implant's stealth mode toggle is still rebooting!</span>")
		return
	H.stealthmode = !H.stealthmode
	for (var/area/area in H.imp_in.siliconaccessareas)
		var/obj/machinery/power/apc/apc = area.get_apc()
		if (apc)
			apc.set_hijacked_lighting()
			apc.update_icon()
	H.stealthcooldown = world.time + 15 SECONDS
	H.toggle_eyes()
	to_chat(owner,"<span class='notice'>You toggle the hijack implant's stealthmode [H.stealthmode ? "on" : "off"].</span>")

/datum/action/item_action/flash
	name = "Flash"

//Preset for spells
/datum/action/spell_action
	check_flags = 0
	background_icon_state = "bg_spell"

/datum/action/spell_action/New(Target)
	..()
	var/obj/effect/proc_holder/S = target
	S.action = src
	name = S.name
	desc = S.desc
	icon_icon = S.action_icon
	button_icon_state = S.action_icon_state
	background_icon_state = S.action_background_icon_state

/datum/action/spell_action/Destroy()
	var/obj/effect/proc_holder/S = target
	S.action = null
	target = null
	return ..()

/datum/action/spell_action/Trigger()
	if(!..())
		return FALSE
	if(target)
		var/obj/effect/proc_holder/S = target
		S.Trigger(usr)
		return TRUE

/datum/action/spell_action/IsAvailable(silent = FALSE)
	if(!target)
		return FALSE
	return TRUE

/datum/action/spell_action/spell

/datum/action/spell_action/spell/IsAvailable(silent = FALSE)
	if(!target)
		return FALSE
	var/obj/effect/proc_holder/spell/S = target
	if(owner)
		return S.can_cast(owner, FALSE, silent)
	return FALSE

/datum/action/spell_action/alien

/datum/action/spell_action/alien/IsAvailable(silent = FALSE)
	if(!target)
		return FALSE
	var/obj/effect/proc_holder/alien/ab = target
	if(owner)
		return ab.cost_check(ab.check_turf,owner,silent)
	return FALSE



//Preset for general and toggled actions
/datum/action/innate
	check_flags = NONE
	required_mobility_flags = NONE
	var/active = 0

/datum/action/innate/Trigger()
	if(!..())
		return FALSE
	if(!active)
		Activate()
	else
		Deactivate()
	return TRUE

/datum/action/innate/proc/Activate()
	return

/datum/action/innate/proc/Deactivate()
	return

//Preset for an action with a cooldown

/datum/action/cooldown
	check_flags = 0
	transparent_when_unavailable = FALSE
	// The default cooldown applied when StartCooldown() is called
	var/cooldown_time = 0
	// The actual next time this ability can be used
	var/next_use_time = 0
	// Whether or not you want the cooldown for the ability to display in text form
	var/text_cooldown = TRUE
	// Setting for intercepting clicks before activating the ability
	var/click_to_activate = FALSE
	// Shares cooldowns with other cooldown abilities of the same value, not active if null
	var/shared_cooldown

/datum/action/cooldown/IsAvailable()
	return ..() && (next_use_time <= world.time)

/// Starts a cooldown time to be shared with similar abilities, will use default cooldown time if an override is not specified
/datum/action/cooldown/proc/StartCooldown(override_cooldown_time)
	if(shared_cooldown)
		for(var/datum/action/cooldown/shared_ability in owner.actions - src)
			if(shared_cooldown == shared_ability.shared_cooldown)
				if(isnum(override_cooldown_time))
					shared_ability.StartCooldownSelf(override_cooldown_time)
				else
					shared_ability.StartCooldownSelf(cooldown_time)
	StartCooldownSelf(override_cooldown_time)

/// Starts a cooldown time for this ability only, will use default cooldown time if an override is not specified
/datum/action/cooldown/proc/StartCooldownSelf(override_cooldown_time)
	if(isnum(override_cooldown_time))
		next_use_time = world.time + override_cooldown_time
	else
		next_use_time = world.time + cooldown_time
	UpdateButtons()
	START_PROCESSING(SSfastprocess, src)

/datum/action/cooldown/Trigger(trigger_flags, atom/target)
	. = ..()
	if(!.)
		return
	if(!owner)
		return FALSE
	if(click_to_activate)
		if(target)
			// For automatic / mob handling
			return InterceptClickOn(owner, null, target)
		if(owner.click_intercept == src)
			owner.click_intercept = null
		else
			owner.click_intercept = src
		for(var/datum/action/cooldown/ability in owner.actions)
			ability.UpdateButtons()
		return TRUE
	return PreActivate(owner)

/// Intercepts client owner clicks to activate the ability
/datum/action/cooldown/proc/InterceptClickOn(mob/living/caller, params, atom/target)
	if(!IsAvailable())
		return FALSE
	if(!target)
		return FALSE
	PreActivate(target)
	caller.click_intercept = null
	return TRUE

/// For signal calling
/datum/action/cooldown/proc/PreActivate(atom/target)
	if(SEND_SIGNAL(owner, COMSIG_MOB_ABILITY_STARTED, src) & COMPONENT_BLOCK_ABILITY_START)
		return
	. = Activate(target)
	SEND_SIGNAL(owner, COMSIG_MOB_ABILITY_FINISHED, src)

/// To be implemented by subtypes
/datum/action/cooldown/proc/Activate(atom/target)
	return

/datum/action/cooldown/UpdateButton(atom/movable/screen/movable/action_button/button, status_only = FALSE, force = FALSE)
	. = ..()
	if(!button)
		return
	var/time_left = max(next_use_time - world.time, 0)
	if(button.cooldown_maptext)
		button.cut_overlay(button.cooldown_maptext)
		button.cooldown_maptext = null
	if(owner && text_cooldown && time_left)
		var/mutable_appearance/counter = new
		// Счётчик рисуется поверх иконки и остаётся белым при затемнении кнопки.
		counter.appearance_flags = RESET_COLOR | RESET_ALPHA
		counter.layer = FLOAT_LAYER
		counter.maptext_x = 8
		counter.maptext_width = 24
		counter.maptext_height = 16
		counter.maptext = MAPTEXT("<b>[round(time_left / (1 SECONDS), 0.1)]</b>")
		button.cooldown_maptext = counter
		button.add_overlay(counter)
	if(IsAvailable() && owner.click_intercept == src)
		button.color = COLOR_GREEN

/datum/action/cooldown/process()
	var/time_left = max(next_use_time - world.time, 0)
	if(!owner || time_left == 0)
		STOP_PROCESSING(SSfastprocess, src)
	UpdateButtons()

/datum/action/cooldown/Grant(mob/M)
	..()
	if(!owner)
		return
	UpdateButtons()
	if(next_use_time > world.time)
		START_PROCESSING(SSfastprocess, src)

//surf_ss13
/datum/action/item_action/bhop
	name = "Activate Jump Boots"
	desc = "Активирует встроенные двигатели прыжковых ботинок, позволяя преодолевать разрывы шириной в четыре клетки."
	icon_icon = 'icons/mob/actions/actions_items.dmi'
	button_icon_state = "jetboot"

/datum/action/item_action/wheelys
	name = "Toggle Wheely-Heel's Wheels"
	desc = "Выдвигает или убирает колёсики в каблуках обуви."
	icon_icon = 'icons/mob/actions/actions_items.dmi'
	button_icon_state = "wheelys"

/datum/action/item_action/kindleKicks
	name = "Activate Kindle Kicks"
	desc = "Стукните ботинками друг о друга, чтобы включить подсветку Kindle Kicks."
	icon_icon = 'icons/mob/actions/actions_items.dmi'
	button_icon_state = "kindleKicks"

//Small sprites
/datum/action/small_sprite
	name = "Toggle Giant Sprite"
	desc = "Другие всегда будут видеть в вас гиганта"
	button_icon_state = "smallqueen"
	background_icon_state = "bg_alien"
	var/small = FALSE
	var/small_icon
	var/small_icon_state

/datum/action/small_sprite/drake
	small_icon = 'icons/mob/lavaland/lavaland_monsters.dmi'
	small_icon_state = "ash_whelp"

/datum/action/small_sprite/megafauna/colossus
	small_icon_state = "Basilisk"

/datum/action/small_sprite/megafauna/bubblegum
	small_icon_state = "goliath2"

/datum/action/small_sprite/megafauna/legion
	small_icon_state = "mega_legion"

/datum/action/small_sprite/Trigger()
	..()
	if(!owner)
		return
	if(!small)
		var/image/I = image(icon = small_icon, icon_state = small_icon_state, loc = owner)
		I.override = TRUE
		I.pixel_x -= owner.pixel_x
		I.pixel_y -= owner.pixel_y
		owner.add_alt_appearance(/datum/atom_hud/alternate_appearance/basic, "smallsprite", I)
		small = TRUE
	else
		owner.remove_alt_appearance("smallsprite")
		small = FALSE

/datum/action/item_action/storage_gather_mode
	name = "Switch gathering mode"
	desc = "Переключает режим сбора предметов в контейнер."
	button_icon = 'icons/mob/actions/actions_items.dmi'
	background_icon_state = "storage_gather_switch"

/proc/get_action_of_type(mob/M, action_type)
	if(!M.actions || !ispath(action_type, /datum/action))
		return
	for(var/datum/action/A in M.actions)
		if(istype(A, action_type))
			return A
	return

/datum/action/item_action/toggle_cool_music
	name = "Activate AI-assistant"
	desc = "Активируйте крутого ИИ-помощника и пусть он говорит всякие крутые фразы."
	icon_icon = 'icons/mob/actions/actions_items.dmi'
	button_icon_state = "activate"
	var/hevsound = 0

/datum/action/item_action/toggle_cool_music/Trigger(mob/user, params)
	if(!.)
		return FALSE
	if(hevsound >= world.time)
		to_chat(user, span_warning("ИИ-ассистент [user] ушёл на перезагрузку."))
		SEND_SOUND(user, 'sound/machines/buzz-sigh.ogg')
		return
	hevsound = world.time + 30 SECONDS
	playsound(user.loc, 'modular_splurt/sound/halflife/hevsuit_firstpickup.ogg', 75, 0, 0)

//Advanced action types
//Those actions have cooldown, and unavailable until it ends
#define ADV_ACTION_TYPE_RECHARGE "recharge"
//Those actions are toggled on and off
#define ADV_ACTION_TYPE_TOGGLE "toggle"
//Those actions have cooldown, but u can turn the corresponding ability off before it ends,
//or do something else with a smart use of "action_ready" var
#define ADV_ACTION_TYPE_TOGGLE_RECHARGE "toggle_recharge"
//Those actions have charges and are unavailable until you regain at least one charge.
#define ADV_ACTION_TYPE_CHARGES "charges"

// This item actions have their own charges/cooldown system like spell procholders, but without all the unnecessary magic stuff
/datum/action/item_action/advanced
	var/recharge_text_color = "#FFFFFF"
	var/charge_type = ADV_ACTION_TYPE_RECHARGE //can be recharge, toggle, toggle_recharge or charges, see description in the defines file
	var/charge_max = 100 //recharge time in deciseconds if charge_type = "recharge" or "toggle_recharge", alternatively counts as starting charges if charge_type = "charges"
	var/charge_counter = 0 //can only use if it equals "recharge" or "toggle_recharge", ++ each decisecond if charge_type = "recharge" or -- each cast if charge_type = "charges"
	var/starts_charged = TRUE //Does this action start ready to go?
	var/still_recharging_msg = "<span class='notice'> action is still recharging.</span>"
	//toggle and toggle_recharge stuff
	var/action_ready = TRUE //Only for toggle and toggle_recharge charge_type. Toggle it via code yourself. Haha 'toggle', get it?
	var/icon_state_active = "bg_default_on"	//What icon_state we switch to when we toggle action active in "toggle" actions
	var/icon_state_disabled = "bg_default"	//Old icon_state we switch to when we toggle action back in "toggle" actions
	//cooldown overlay stuff
	var/coold_overlay_icon = 'icons/mob/screen_white.dmi'
	var/coold_overlay_icon_state = "template"
	var/no_count = FALSE  // This means that the action is charged but unavailable due to something else
	var/wait_time = 2 SECONDS // Prevents spamming the button. Only for "charges" type actions
	var/last_use_time = null

/datum/action/item_action/advanced/New()
	. = ..()
	still_recharging_msg = "<span class='notice'>[name] is still recharging.</span>"
	icon_state_disabled = background_icon_state
	last_use_time = world.time
	if(charge_type == ADV_ACTION_TYPE_CHARGES)
		UpdateButton()
		add_charges_overlay()
	if(starts_charged)
		charge_counter = charge_max
	else
		start_recharge()

/datum/action/item_action/advanced/proc/start_recharge()
	UpdateButton()
	START_PROCESSING(SSfastprocess, src)

/datum/action/item_action/advanced/process()
	charge_counter += 2
	UpdateButton()
	if(charge_counter < charge_max)
		return
	STOP_PROCESSING(SSfastprocess, src)
	action_ready = TRUE
	charge_counter = charge_max

/datum/action/item_action/advanced/proc/recharge_action() //resets charge_counter or readds one charge
	switch(charge_type)
		if(ADV_ACTION_TYPE_RECHARGE)
			charge_counter = charge_max
		if(ADV_ACTION_TYPE_TOGGLE)	//this type doesn't use those var's, but why not
			charge_counter = charge_max
		if(ADV_ACTION_TYPE_TOGGLE_RECHARGE)
			charge_counter = charge_max
		if(ADV_ACTION_TYPE_CHARGES)
			charge_counter++
			UpdateButton()
			add_charges_overlay()

/datum/action/item_action/advanced/proc/use_action()
	if(!IsAvailable(show_message = TRUE))
		return
	switch(charge_type)
		if(ADV_ACTION_TYPE_RECHARGE)
			charge_counter = 0
			start_recharge()
		if(ADV_ACTION_TYPE_TOGGLE)
			toggle_button_on_off()
			action_ready = !action_ready
		if(ADV_ACTION_TYPE_TOGGLE_RECHARGE)
			charge_counter = 0
			start_recharge()
		if(ADV_ACTION_TYPE_CHARGES)
			charge_counter--
			last_use_time = world.time
			UpdateButton()
			add_charges_overlay()

/* Basic availability checks in this proc.
 * Arguments:
 * show_message - Do we show recharging message to the caller?
 * ignore_ready - Are we ignoring the "action_ready" flag? Usefull when u call this check indirrectly.
 */
/datum/action/item_action/advanced/IsAvailable(show_message = FALSE, ignore_ready = FALSE)
	if(!..())
		return FALSE
	switch(charge_type)
		if(ADV_ACTION_TYPE_RECHARGE)
			if(charge_counter < charge_max)
				if(show_message)
					to_chat(owner, still_recharging_msg)
				return FALSE
		if(ADV_ACTION_TYPE_TOGGLE_RECHARGE)
			if(charge_counter < charge_max)
				if(action_ready && !ignore_ready)
					return TRUE
				if(show_message)
					to_chat(owner, still_recharging_msg)
				return FALSE
		if(ADV_ACTION_TYPE_CHARGES)
			if(world.time < last_use_time + wait_time)
				if(show_message)
					to_chat(owner, "<span class='warning'>[name] is already being used.</span>")
				return FALSE
			if(!charge_counter)
				if(show_message)
					to_chat(owner, "<span class='notice'>[name] has no charges left.</span>")
				return FALSE
	return TRUE

/datum/action/item_action/advanced/proc/get_availability_percentage()
	switch(charge_type)
		if(ADV_ACTION_TYPE_RECHARGE)
			if(charge_counter == 0)
				return FALSE
			if(charge_max == 0)
				return TRUE
			return charge_counter / charge_max
		if(ADV_ACTION_TYPE_TOGGLE_RECHARGE)
			if(action_ready)
				return TRUE
			if(charge_counter == 0)
				return FALSE
			if(charge_max == 0)
				return TRUE
			return charge_counter / charge_max
		if(ADV_ACTION_TYPE_CHARGES)
			if(charge_counter)
				return TRUE
			return FALSE

/datum/action/item_action/advanced/proc/apply_unavailable_effect()
	var/progress = get_availability_percentage()
	if(progress == 1)
		no_count = TRUE
	var/alpha = no_count ? 80 : 220 - 140 * progress
	var/image/img = image(coold_overlay_icon, icon_state = coold_overlay_icon_state)
	img.alpha = alpha
	img.appearance_flags = RESET_COLOR | RESET_ALPHA
	img.color = "#000000"
	img.plane = FLOAT_PLANE + 1
	button.add_overlay(img)
	if(!no_count && charge_type != ADV_ACTION_TYPE_CHARGES)
		add_percentage_overlay(progress)
	else if(charge_type == ADV_ACTION_TYPE_CHARGES)
		add_charges_overlay()
	no_count = FALSE //reset

/datum/action/item_action/advanced/proc/add_percentage_overlay(progress)
	// Make a holder for the charge text
	var/image/count_down_holder = image('icons/effects/effects.dmi', icon_state = "nothing")
	count_down_holder.plane = FLOAT_PLANE + 1.1
	count_down_holder.maptext = "<div style=\"font-size:6pt;color:[recharge_text_color];font:'Small Fonts';text-align:center;\" valign=\"bottom\">[round_down(progress * 100)]%</div>"
	button.add_overlay(count_down_holder)

/datum/action/item_action/advanced/proc/add_charges_overlay()
	// Make a holder for the charge text
	var/image/charges_holder = image('icons/effects/effects.dmi', icon_state = "nothing")
	charges_holder.plane = FLOAT_PLANE + 1.1
	charges_holder.maptext = "<div style=\"font-size:6pt;color:#ffffff;font:'Small Fonts';text-align:center;\" valign=\"bottom\">[charge_counter]/[charge_max]</div>"
	button.add_overlay(charges_holder)

	//visuals only
/datum/action/item_action/advanced/proc/toggle_button_on_off()
	if(!action_ready)
		icon_state_disabled = background_icon_state
		background_icon_state = "[background_icon_state]_on"
	else
		background_icon_state = icon_state_disabled
	UpdateButton()

//Ninja action type
///datum/action/item_action/advanced/ninja
//	coold_overlay_icon = 'icons/mob/actions/actions_ninja.dmi'
//	coold_overlay_icon_state = "background_green"
//	icon_state_active = "background_green_active"
//	icon_state_disabled = "background_green"
//
///datum/action/item_action/advanced/ninja/New(Target)
//	. = ..()
//	var/obj/item/clothing/suit/space/space_ninja/ninja_suit = target
//	if(istype(ninja_suit))
//		recharge_text_color = ninja_suit.color_choice
//		coold_overlay_icon_state = "background_[ninja_suit.color_choice]"
//
///datum/action/item_action/advanced/ninja/IsAvailable(show_message = FALSE, ignore_ready = FALSE)
//	if(!target && !istype(target, /obj/item/clothing/suit/space/space_ninja))
//		return FALSE
//	return ..()
//
///datum/action/item_action/advanced/ninja/apply_unavailable_effect()
//	var/obj/item/clothing/suit/space/space_ninja/ninja_suit = target
//	if(!istype(ninja_suit))
//		no_count = TRUE
//	. = ..()
//
///datum/action/item_action/advanced/ninja/toggle_button_on_off()
//	if(action_ready)
//		background_icon_state = icon_state_active
//	else
//		background_icon_state = icon_state_disabled
//	UpdateButton()

/datum/action/proc/keydown(mob/source, key, client/client, full_key)
	SIGNAL_HANDLER
	if(isnull(full_key) || full_key != src.full_key)
		return
	if(istype(source))
		if(source.next_click > world.time)
			return
		else
			source.next_click = world.time + CLICK_CD_RANGE
	INVOKE_ASYNC(src, PROC_REF(Trigger))
