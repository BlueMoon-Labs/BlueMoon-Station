#define BLACKLISTED_GENITALS list(/obj/item/organ/genital/breasts, /obj/item/organ/genital/belly)

/obj/item/organ/genital/proc/can_be_chastened()
	for(var/blacklisted_genital in BLACKLISTED_GENITALS)
		if(type in typesof(blacklisted_genital))
			return FALSE

	return TRUE

/obj/item/key/chastity_key
	name = "cage key"
	icon_state = "key"
	desc = "You better not lose this."

/obj/item/genital_equipment/chastity_cage
	name = "chastity cage"
	desc = "Feeling submissive yet?"
	icon = 'modular_splurt/icons/obj/lewd_items/chastity.dmi'
	icon_state = "standard_cage"
	mob_overlay_icon = 'modular_splurt/icons/obj/lewd_items/chastity.dmi'
	w_class = WEIGHT_CLASS_TINY
	genital_slot = ORGAN_SLOT_PENIS

	var/obj/item/key/chastity_key/key
	var/obj/item/clothing/underwear/chastity_belt/belt

	var/break_require = TOOL_WIRECUTTER //Which tool is required to break the chastity_cage
	var/break_time = 25 SECONDS

	var/obj/item/organ/genital/genital
	var/mutable_appearance/cage_overlay
	var/worn_icon_state

	var/overlay_layer = -(GENITALS_FRONT_LAYER - 0.01)
	var/is_overlay_on

	var/cage_sprite
	var/resizeable = TRUE
	var/cage_overlay_shape
	var/mutable_appearance/skin_overlay

/obj/item/genital_equipment/chastity_cage/Initialize(mapload, obj/item/key/chastity_key/newkey = null)
	. = ..()

	if(!key)
		key = newkey

	color = pick(list(COLOR_LIGHT_PINK, COLOR_STRONG_VIOLET, null))

/obj/item/genital_equipment/chastity_cage/Destroy()
	if(equipment?.holder_genital)
		item_removed(src, equipment.holder_genital, usr)
	key = null
	belt = null
	return ..()

/obj/item/genital_equipment/chastity_cage/item_inserting(datum/source, obj/item/organ/genital/G, mob/user)
	. = TRUE

	if(belt)
		return TRUE

	if(!(G.owner.client?.prefs.cit_toggles & CHASTITY))
		to_chat(user, span_warning("They don't want you to do that!"))
		return FALSE

	return equip(user, G.owner, G)

/obj/item/genital_equipment/chastity_cage/item_inserted(datum/source, obj/item/organ/genital/G, mob/user)
	. = TRUE

	if(belt)
		return belt.handle_cage_equipping(source, G, user)

	var/mob/living/carbon/human/H = G.owner

	playsound(source, 'modular_sand/sound/lewd/latex.ogg', 50, 1, -1) // making it a belt sound

	//turn that flag on
	ENABLE_BITFIELD(G.genital_flags, GENITAL_CHASTENED)
	H.update_genitals()

	RegisterSignal(G, COMSIG_ORGAN_INSERTED, PROC_REF(on_organ_inserted))
	RegisterSignal(G, COMSIG_ORGAN_REMOVED, PROC_REF(on_organ_removed))
	RegisterSignal(src, COMSIG_MOVABLE_MOVED, PROC_REF(on_cage_moved))
	on_organ_inserted(G)

/obj/item/genital_equipment/chastity_cage/item_removing(datum/source, obj/item/organ/genital/G, mob/user)
	. = TRUE

	if(!equipment.holder_genital)
		return FALSE

	var/mob/living/carbon/human/H = G.owner

	var/obj/item/I = user.get_active_held_item()

	if(!I)
		to_chat(user, "<span class='warning'>You need \a [break_require] or its key to take it off!</span>")
		return FALSE

	if(I == key)
		to_chat(user, "<span class='warning'>You wield \the [I.name] and unlock the cage!</span>")
		return TRUE

	if(break_require == TOOL_WIRECUTTER && I.tool_behaviour == break_require)
		if(!do_mob(user, H, break_time))
			return FALSE
	else if(break_require == TOOL_WELDER && I.tool_behaviour == break_require)
		if(!I.tool_start_check(user, 0))
			return FALSE

		playsound(G.owner, pick(list('sound/items/welder.ogg', 'sound/items/welder2.ogg')), 100)
		if(!do_mob(user, H, break_time))
			return FALSE
	else if(break_require == TOOL_MULTITOOL && I.tool_behaviour == break_require)
		if(!do_mob(user, H, break_time))
			return FALSE
	else
		to_chat(user, span_warning("You can't take \the [src] off with \the [I.name]!"))
		return FALSE

	to_chat(user, span_warning("You manage to break \the [src] with \the [I.name]!"))
	qdel(src)
	return FALSE

/obj/item/genital_equipment/chastity_cage/item_removed(datum/source, obj/item/organ/genital/G, mob/user)
	. = TRUE

	if(belt)
		return belt.handle_cage_dropping(source, G, user)

	UnregisterSignal(G, list(COMSIG_ORGAN_INSERTED, COMSIG_ORGAN_REMOVED))
	UnregisterSignal(src, COMSIG_MOVABLE_MOVED)
	on_organ_removed(G)
	DISABLE_BITFIELD(G.genital_flags, GENITAL_CHASTENED)
	if(ishuman(G.owner) && !QDELETED(G.owner))
		var/mob/living/carbon/human/H = G.owner
		H.update_genitals()

/obj/item/genital_equipment/chastity_cage/proc/equip(mob/user, mob/living/carbon/target, obj/item/organ/genital/penor)
	. = TRUE

	if(target.has_penis() == HAS_EXPOSED_GENITAL && CHECK_BITFIELD(penor?.genital_flags, HAS_EQUIPMENT))
		if(locate(/obj/item/genital_equipment/chastity_cage) in penor.contents)
			to_chat(user, "<span class='notice'>\The [target] already have a cage on them!</span>")
			return FALSE
		if(isliving(target) && isliving(user))
			target.visible_message("<span class='warning'>\The <b>[user]</b> is trying to put \the [name] on \the <b>[target]</b>!</span>",\
						"<span class='warning'>\The <b>[user]</b> is trying to put \the [name] on you!</span>")
		if(!do_mob(user, target, 4 SECONDS))
			return FALSE
	else
		return FALSE

/obj/item/genital_equipment/chastity_cage/proc/try_insert_equipment(mob/living/source, obj/item/organ/genital/G, mob/user)
	SIGNAL_HANDLER

	if(source == equipment.get_wearer())
		to_chat(user, "<span class='warning'>You got to take [source.p_their()] cage off first!</span>")
		return TRUE

/obj/item/genital_equipment/chastity_cage/proc/on_organ_inserted(obj/item/organ/genital/G)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/H = G.owner
	if(!istype(H) || QDELETED(H))
		return
	RegisterSignal(H, COMSIG_MOB_UPDATE_GENITALS, PROC_REF(mob_update_genitals))
	mob_update_genitals(H)

/obj/item/genital_equipment/chastity_cage/proc/on_cage_moved(datum/source, atom/old_loc)
	SIGNAL_HANDLER
	var/obj/item/organ/genital/G = equipment?.holder_genital
	if(G && old_loc == G && loc != G)
		equipment.holder_genital = null
		item_removed(src, G, null)

/obj/item/genital_equipment/chastity_cage/proc/on_organ_removed(obj/item/organ/genital/G)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/H = G.owner
	if(istype(H))
		UnregisterSignal(H, COMSIG_MOB_UPDATE_GENITALS)
		set_cage_visibility(H, FALSE)
	cage_overlay = null
	skin_overlay = null
	cage_overlay_shape = null
	cage_sprite = null

/obj/item/genital_equipment/chastity_cage/proc/mob_update_genitals(mob/living/carbon/human/source)
	SIGNAL_HANDLER
	var/obj/item/organ/genital/G = equipment?.holder_genital
	if(QDELETED(source) || G?.owner != source)
		return
	var/show_overlay = !!G.is_exposed()
	if(show_overlay)
		refresh_cage_overlay(G, source)
	set_cage_visibility(source, show_overlay)

/obj/item/genital_equipment/chastity_cage/proc/set_cage_visibility(mob/living/carbon/human/H, visible)
	if(!!is_overlay_on == visible)
		return
	is_overlay_on = visible
	if(visible)
		H.add_overlay(cage_overlay)
		if(skin_overlay)
			H.add_overlay(skin_overlay)
	else
		H.cut_overlay(cage_overlay)
		if(skin_overlay)
			H.cut_overlay(skin_overlay)

/obj/item/genital_equipment/chastity_cage/proc/refresh_cage_overlay(obj/item/organ/genital/G, mob/living/carbon/human/H)
	var/datum/sprite_accessory/genitals/penis/accessory = GLOB.cock_shapes_list[G.shape]
	var/use_taur = resizeable && accessory?.uses_taur_icon(H.dna.features, (G.genital_flags & GENITAL_CAN_TAUR) && H.dna.species.mutant_bodyparts["taur"])
	var/overlay_icon = use_taur ? 'modular_splurt/icons/obj/lewd_items/chastity_taur.dmi' : initial(mob_overlay_icon)
	var/cage_style = worn_icon_state || icon_state
	var/is_barbknot = use_taur && accessory.icon_state == "barbknot" && (cage_style == "standard_cage" || cage_style == "metal_cage")
	var/new_cage_sprite
	if(resizeable)
		var/visual_size = G.size_to_state()
		if(istext(visual_size))
			visual_size = text2num(visual_size)
		if(is_barbknot)
			new_cage_sprite = clamp(visual_size, 1, 4)
		else if(use_taur)
			new_cage_sprite = clamp(visual_size, 1, 3)
		else
			new_cage_sprite = clamp(round((visual_size + 1) / 2), 1, 3)

	// Обновляем оверлей только при смене видимой ступени, формы или цвета отдельного слоя.
	if(cage_overlay && cage_sprite == new_cage_sprite && cage_overlay_shape == G.shape && cage_overlay.icon == overlay_icon && (!skin_overlay || skin_overlay.color == G.color))
		return
	set_cage_visibility(H, FALSE)
	cage_sprite = new_cage_sprite
	cage_overlay_shape = G.shape
	mob_overlay_icon = overlay_icon

	if(is_barbknot && icon_state == "estim_cage")
		cage_style = icon_state
	var/size_suffix = resizeable ? "_[cage_sprite]" : ""
	var/overlay_state = "worn_[cage_style][is_barbknot ? "_barbknot" : ""][size_suffix][use_taur ? "_taur" : ""]"
	cage_overlay = mutable_appearance(overlay_icon, overlay_state, overlay_layer, color = color)
	if(use_taur)
		cage_overlay = center_image(cage_overlay, accessory.taur_dimension_x, accessory.taur_dimension_y)
	else if(accessory?.center)
		cage_overlay = center_image(cage_overlay, accessory.dimension_x, accessory.dimension_y)
	skin_overlay = build_skin_overlay(G)

/obj/item/genital_equipment/chastity_cage/proc/build_skin_overlay(obj/item/organ/genital/G)
	return null

#undef BLACKLISTED_GENITALS
