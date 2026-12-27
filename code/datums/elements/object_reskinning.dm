/*
 * # Element: Object Reskinning
 *
 * Allows players to modify the appearance of their object (and other attributes if possible)
 * PLEASE DO NOT HAVE INVALID VALUES IN unique_reskin I DON'T EVEN WANT TO KNOW WHAT HAPPENS.
 * USAGE:
 * unique_reskins = list(
 * 	"skin 1" = list(
 * 		"desc" = "very cool description",
 * 		"icon" = 'very_cool_icon.dmi'
 *		),
 * 	"skin 2" = list(
 *		"desc" = "not as cool description",
 *		"icon" = 'the_boring_skin.dmi'
 * 		)
 * )
*/
/datum/element/object_reskinning
	element_flags = ELEMENT_DETACH

/datum/element/object_reskinning/Attach(obj/target)
	. = ..()
	if(!istype(target))
		return ELEMENT_INCOMPATIBLE
	if(!islist(target.unique_reskin) || !length(target.unique_reskin))
		message_admins("[src] was given to an object without any unique reskins, if you really need to, give it a couple skins first.")
		return ELEMENT_INCOMPATIBLE

	RegisterSignal(target, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine))
	RegisterSignal(target, target.reskin_binding, PROC_REF(reskin))
	RegisterSignal(target, COMSIG_ATOM_REQUESTING_CONTEXT_FROM_ITEM, PROC_REF(on_requesting_context_from_item))

/datum/element/object_reskinning/Detach(obj/source, force)
	UnregisterSignal(source, list(COMSIG_PARENT_EXAMINE, source.reskin_binding, COMSIG_ATOM_REQUESTING_CONTEXT_FROM_ITEM))
	return ..()

/datum/element/object_reskinning/proc/on_examine(obj/obj, mob/user, list/examine_list)
	examine_list += span_notice("[capitalize(replacetext(obj.reskin_binding, "_", "-"))] для рескина (Доступных опций: [length(obj.unique_reskin)]).")
	if(obj.always_reskinnable)
		examine_list += span_notice("Предмет не имеет ограничений на смену скина.")

/*
 * Reskins an object according to user's choice.
 * Will detach itself if there's no skins or if done successfully but not always reskinnable.
 *
 * Arguments:
 * * to_reskin The object we will be reskinning
 * * user The user who wants to choose a skin for the object
*/
/datum/element/object_reskinning/proc/reskin(obj/to_reskin, mob/user)
	// Just stop early
	if(!LAZYLEN(to_reskin.unique_reskin))
		message_admins("[ADMIN_LOOKUPFLW(user)] attempted to reskin an object that has no skins!")
		Detach(to_reskin)
		return FALSE

	// Can't use
	if(!user.canUseTopic(to_reskin, BE_CLOSE, NO_DEXTERY, NO_TK, check_resting = FALSE))
		return FALSE

	// Get our choices
	var/list/items = list()
	for(var/reskin_option in to_reskin.unique_reskin)
		var/list/reskin_data = to_reskin.unique_reskin[reskin_option]
		var/reskin_icon = reskin_data[RESKIN_ICON_STATE_FILE]
		var/reskin_icon_state = reskin_data[RESKIN_ICON_STATE]
		var/item_image
		if(reskin_icon || reskin_icon_state)
			var/preview_icon = reskin_icon ? reskin_icon : to_reskin.icon
			var/preview_icon_state = reskin_icon_state ? reskin_icon_state : to_reskin.icon_state
			var/mutable_appearance/preview = mutable_appearance(
				preview_icon,
				preview_icon_state,
				pixel_x = to_reskin.base_pixel_x,
				pixel_y = to_reskin.base_pixel_y,
			)
			if(to_reskin.color)
				preview.color = to_reskin.color
			var/reskin_overlay_state = reskin_data["overlay_state"]
			if(reskin_overlay_state)
				var/mutable_appearance/overlay_preview = mutable_appearance(preview_icon, reskin_overlay_state)
				overlay_preview.appearance_flags = RESET_COLOR
				preview.add_overlay(overlay_preview)
			item_image = preview
		else
			item_image = new /mutable_appearance(to_reskin)
		items += list("[reskin_option]" = item_image)

	// Display to the user
	var/pick = show_radial_menu(user, to_reskin, items, custom_check = CALLBACK(src, PROC_REF(check_reskin_menu), user, to_reskin), radius = 38, require_near = TRUE)
	if(!pick)
		return FALSE

	// Finish the work
	to_reskin.current_skin = LAZYLEN(to_reskin.unique_reskin[pick]) && pick || null
	for(var/reskin_var in to_reskin.unique_reskin[pick])
		to_reskin.vars[reskin_var] = to_reskin.unique_reskin[pick][reskin_var]
	to_chat(user, "[to_reskin] теперь имеет скин '[pick].'")
	to_reskin.reskin_obj(user)

	// Only once or always?
	if(!to_reskin.always_reskinnable)
		Detach(to_reskin)
	// BLUEMOON ADD START
	if(isitem(to_reskin))
		var/obj/item/item_to_reskin = to_reskin
		item_to_reskin.update_slot_icon()
	// BLUEMOON ADD END
	return TRUE

/**
  * Checks if we are allowed to interact with a radial menu for reskins
  *
  * Arguments:
  * * user The mob interacting with the menu
  * * obj The obj to be checking against
  */
/datum/element/object_reskinning/proc/check_reskin_menu(mob/user, obj/obj)
	if(QDELETED(obj))
		return FALSE
	if(!obj.always_reskinnable && obj.current_skin)
		return FALSE
	if(!istype(user))
		return FALSE
	if(user.incapacitated())
		return FALSE
	return TRUE

/datum/element/object_reskinning/proc/on_requesting_context_from_item(
	obj/source,
	list/context,
	obj/item/held_item,
	mob/living/user,
)
	SIGNAL_HANDLER

	switch(source.reskin_binding)
		if(COMSIG_CLICK_CTRL_SHIFT)
			LAZYSET(context[SCREENTIP_CONTEXT_CTRL_SHIFT_LMB], INTENT_ANY, "Сменить вид КПК")
		else
			LAZYSET(context[SCREENTIP_CONTEXT_ALT_LMB], INTENT_ANY, "Сменить вид: [source]")
	return CONTEXTUAL_SCREENTIP_SET
