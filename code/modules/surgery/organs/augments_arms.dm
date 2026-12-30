/obj/item/organ/cyberimp/arm
	name = "arm-mounted implant"
	desc = "You shouldn't see this! Adminhelp and report this as an issue on github!"
	zone = BODY_ZONE_R_ARM
	organ_flags = ORGAN_SYNTHETIC
	limb_socket = LIMB_SOCKET_AUGMENT
	icon_state = "implant-toolkit"
	w_class = WEIGHT_CLASS_NORMAL
	actions_types = list(/datum/action/item_action/organ_action/toggle)

	var/list/items_list = list()
	// Used to store a list of all items inside, for multi-item implants.
	// I would use contents, but they shuffle on every activation/deactivation leading to interface inconsistencies.

	var/obj/item/holder = null
	/// Secondary deployed item for dual-arm augments (one copy in each hand).
	var/obj/item/holder_offhand = null
	// You can use this var for item path, it would be converted into an item on New()
	var/retracting = FALSE
	/// While implanted, this augment binds both arm slots and can be deployed/extracted from either arm.
	/// Only blade/claw augments opt in; tool, gun and shield augments stay in a single arm.
	var/occupies_both_arms = FALSE

/obj/item/organ/cyberimp/arm/Initialize(mapload)
	. = ..()
	if(ispath(holder))
		holder = new holder(src)

	update_icon()
	SetSlotFromZone()
	for(var/obj/item/I in contents)
		add_item(I)

/obj/item/organ/cyberimp/arm/Destroy()
	QDEL_LIST(items_list)
	QDEL_NULL(holder)
	QDEL_NULL(holder_offhand)
	return ..()

/obj/item/organ/cyberimp/arm/Insert(mob/living/carbon/M, special = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(.)
		M.register_mousewheel_handler(src, PROC_REF(on_mousewheel), MOUSEWHEEL_PRIORITY_IMPLANT)

/obj/item/organ/cyberimp/arm/Remove(special = FALSE)
	// При переносе органа активная часть не должна остаться в руке прежнего владельца.
	if(owner && (!QDELETED(holder) || holder_offhand))
		Retract(TRUE)
	owner?.unregister_mousewheel_handler(src)
	return ..()

/obj/item/organ/cyberimp/arm/proc/on_mousewheel(mob/living/carbon/user, atom/target, delta_x, delta_y, list/modifiers)
	if(owner != user || !delta_y)
		return FALSE
	var/obj/item/bodypart/active = user.get_active_hand()
	if(!active || active.module_at(limb_mount?.socket_id) != src)
		return FALSE
	var/obj/item/active_item = user.get_active_held_item()
	if(!active_item || length(items_list) <= 1 || !(active_item in items_list))
		return FALSE
	// Активный имплант забирает событие и при отказе активации, чтобы не менять зону прицеливания.
	if(!activate_allowed(user = user, silent = FALSE))
		return TRUE
	var/obj/item/next_item = delta_y < 0 ? next_list_item(active_item, items_list) : previous_list_item(active_item, items_list)
	if(Retract(TRUE))
		Extend(next_item)
	return TRUE

/// Arm augments use directional sprites (_left/_right) determined by which arm the implant is in.
/obj/item/organ/cyberimp/arm/get_overlay_state(image_layer, obj/item/bodypart/limb)
	var/side_zone = limb?.body_zone || zone
	return "[aug_overlay][side_zone == BODY_ZONE_L_ARM ? "_left" : "_right"]"

/obj/item/organ/cyberimp/arm/proc/add_item(obj/item/I)
	if(I in items_list)
		return
	I.forceMove(src)

	// Убираем возможность класть предметы на стол и в инвентарь
	I.item_flags |= ABSTRACT
	ADD_TRAIT(I, TRAIT_NODROP, IMPLANT_NODROP)

	items_list += I
	// ayy only dropped signal for performance, we can't possibly have shitcode that doesn't call it when removing items from a mob, right?
	// .. right??!
	RegisterSignal(I, COMSIG_ITEM_DROPPED, PROC_REF(magnetic_catch))

/obj/item/organ/cyberimp/arm/proc/magnetic_catch(datum/source, mob/user)
	SIGNAL_HANDLER
	. = COMPONENT_DROPPED_RELOCATION
	var/obj/item/I = source			//if someone is misusing the signal, just runtime
	if(I in items_list)
		if(I in contents)		//already in us somehow? i probably shouldn't catch this so it's easier to spot bugs but eh..
			return
		I.visible_message(span_notice("[I] snaps back into [src]!"))
		if(I == holder)
			Retract()
		else
			I.forceMove(src)
			RetractPLaySound()

/obj/item/organ/cyberimp/arm/proc/SetSlotFromZone()
	switch(zone)
		if(BODY_ZONE_L_ARM)
			slot = ORGAN_SLOT_LEFT_ARM_AUG
		if(BODY_ZONE_R_ARM)
			slot = ORGAN_SLOT_RIGHT_ARM_AUG
		else
			CRASH("Invalid zone for [type]")

/// TRUE if this augment is explicitly configured to bind both arms at once
/// (mantis blades, claw implants, Ratvar's brass claw).
/obj/item/organ/cyberimp/arm/proc/is_dual_arm_implant()
	return occupies_both_arms

/// Dual-arm augments hold both arm slots simultaneously, while `zone` decides the primary side.
/// Single-arm augments keep the default behaviour and only occupy their own slot.
/obj/item/organ/cyberimp/arm/get_organ_slots()
	if(is_dual_arm_implant())
		return list(ORGAN_SLOT_LEFT_ARM_AUG, ORGAN_SLOT_RIGHT_ARM_AUG)
	return ..()

/// A dual-arm implant counts as being inside either arm, so it can be extracted from both.
/obj/item/organ/cyberimp/arm/occupies_zone(target_zone)
	if(is_dual_arm_implant())
		return target_zone == BODY_ZONE_L_ARM || target_zone == BODY_ZONE_R_ARM
	return ..()

/// Surgery may install a dual-arm implant into either arm; it takes over both afterwards.
/obj/item/organ/cyberimp/arm/can_insert_into_zone(target_zone, mob/living/carbon/target)
	if(is_dual_arm_implant())
		return target_zone == BODY_ZONE_L_ARM || target_zone == BODY_ZONE_R_ARM
	return ..()

/// Re-point a dual-arm implant at the arm it is being installed into.
/obj/item/organ/cyberimp/arm/prepare_insert(mob/living/carbon/target, target_zone)
	. = ..()
	if(is_dual_arm_implant())
		set_arm_zone(target_zone)

/// Changes the primary arm of the implant (sprite direction and default deployment side).
/obj/item/organ/cyberimp/arm/proc/set_arm_zone(new_zone)
	if(new_zone != BODY_ZONE_L_ARM && new_zone != BODY_ZONE_R_ARM)
		return FALSE
	if(zone == new_zone)
		return TRUE
	zone = new_zone
	SetSlotFromZone()
	update_icon()
	return TRUE

/obj/item/organ/cyberimp/arm/update_icon_state()
	if(zone == BODY_ZONE_R_ARM)
		transform = null
	else // Mirroring the icon
		transform = matrix(-1, 0, 0, 0, 1, 0)

/obj/item/organ/cyberimp/arm/examine(mob/user)
	. = ..()
	if(is_dual_arm_implant())
		. += "<span class='info'>[src] is installed as a single unit into both arms at once, filling both slots. The side shown only affects the sprite; you can use a screwdriver to mirror it.</span>"
	else
		. += "<span class='info'>[src] is assembled in the [zone == BODY_ZONE_R_ARM ? "right" : "left"] arm configuration. You can use a screwdriver to reassemble it.</span>"

/obj/item/organ/cyberimp/arm/screwdriver_act(mob/living/user, obj/item/I)
	. = ..()
	if(.)
		return TRUE
	I.play_tool_sound(src)
	set_arm_zone(zone == BODY_ZONE_R_ARM ? BODY_ZONE_L_ARM : BODY_ZONE_R_ARM)
	to_chat(user, "<span class='notice'>You mirror [src]'s sprite to the [zone == BODY_ZONE_R_ARM ? "right" : "left"] side.</span>")

/obj/item/organ/cyberimp/arm/deactivate(removing)
	. = ..()
	Retract()

/obj/item/organ/cyberimp/arm/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	if(!owner)
		return
	to_chat(owner, "<span class='warning'>[src] is hit by EMP!</span>")
	// Сначала прячем развёрнутое железо обратно в имплант, чтобы ЭМИ не выбило его из рук.
	Retract()
	emp_drop_held_items()
	emp_damage_limbs(severity)
	emp_implant_malfunction(severity)

// Импульс задевает только руки, к которым подключён этот экземпляр.
/obj/item/organ/cyberimp/arm/proc/emp_drop_held_items()
	for(var/obj/item/bodypart/part as anything in installed_parts())
		if(QDELETED(part) || !owner || part.owner != owner)
			continue
		var/obj/item/held = owner.get_item_for_held_index(part.held_index)
		if(held)
			owner.dropItemToGround(held)

// Горячая клавиша выбирает первое гнездо по схеме. Свернуть можно любой выдвинутый модуль.
/obj/item/bodypart/proc/arm_module_for_action(obj/item/held)
	RETURN_TYPE(/obj/item/organ/cyberimp/arm)
	for(var/socket_id in module_sockets)
		var/obj/item/organ/cyberimp/arm/module = module_at(socket_id)
		if(istype(module) && !QDELETED(module) && module.owner == owner && (!held || held == module.holder || held == module.holder_offhand))
			return module

/// Переопределяется имплантами, у которых есть опасная активная часть, срабатывающая сама по себе.
/obj/item/organ/cyberimp/arm/proc/emp_implant_malfunction(severity)
	return

/obj/item/organ/cyberimp/arm/proc/Retract(silent = FALSE)
	if(holder_offhand)
		UnregisterSignal(holder_offhand, COMSIG_ITEM_DROPPED)
		QDEL_NULL(holder_offhand)
	if(!holder || (holder in src) || retracting)
		return

	// Отказанный перенос зовёт dropped() -> magnetic_catch() -> Retract() по кругу.
	retracting = TRUE
	owner.transferItemToLoc(holder, src, TRUE)
	retracting = FALSE
	holder = null
	if(!silent)
		RetractPLaySound()
	return TRUE

// If it is necessary to process sounds in a special way
/obj/item/organ/cyberimp/arm/proc/RetractPLaySound()
	playsound(get_turf(owner), 'sound/mecha/mechmove03.ogg', 30, 1)

/obj/item/organ/cyberimp/arm/proc/Extend(obj/item/item)
	if(!(item in src))
		return FALSE

	if(QDELETED(owner) || !limb_mount?.installed)
		return FALSE
	var/list/parts = installed_parts()
	if(is_dual_arm_implant() && length(parts) != 2)
		return FALSE
	var/arm_index
	for(var/obj/item/bodypart/part as anything in parts)
		if(!owner.has_hand_for_held_index(part.held_index) || owner.get_item_for_held_index(part.held_index))
			continue
		arm_index = part.held_index
		if(arm_index == owner.active_hand_index)
			break
	if(!arm_index)
		to_chat(owner, span_warning("Не удалось активировать [name]."))
		return FALSE

	item.resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	item.slot_flags = null
	item.set_custom_materials(null)

	var/result = owner.put_in_hand(item, arm_index)
	if(!result)
		to_chat(owner, span_warning("Your [name] fails to activate!"))
		return FALSE
	holder = item

	// Activate the hand that now holds our item.
	owner.swap_hand(result)//... or the 1st hand if the index gets lost somehow

	// Dual-arm augments deploy one copy in each hand at the same time.
	if(is_dual_arm_implant() && !deploy_offhand(item))
		to_chat(owner, span_warning("Your [name] fails to deploy its second copy!"))
		Retract(TRUE)
		return FALSE

	ExtendPlaySound(item)
	return TRUE

/// Раскрывает вторую копию двурукого импланта во вторую руку.
/// Предмет из второй руки выпадает: имплант занимает обе руки и не должен раскрываться наполовину.
/obj/item/organ/cyberimp/arm/proc/deploy_offhand(obj/item/item)
	if(holder_offhand)
		return TRUE
	if(!owner)
		return FALSE
	var/primary_index = owner.get_held_index_of_item(holder)
	var/other_index
	for(var/obj/item/bodypart/part as anything in installed_parts())
		if(part.held_index != primary_index && owner.has_hand_for_held_index(part.held_index))
			other_index = part.held_index
			break
	if(!primary_index || !other_index)
		return FALSE
	var/obj/item/other_item = owner.get_item_for_held_index(other_index)
	if(other_item)
		if(!owner.dropItemToGround(other_item))
			return FALSE
		to_chat(owner, span_notice("You drop [other_item] to activate [src]!"))
	var/obj/item/offhand = new item.type(src)
	offhand.resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	offhand.slot_flags = null
	offhand.set_custom_materials(null)
	offhand.item_flags |= ABSTRACT
	ADD_TRAIT(offhand, TRAIT_NODROP, IMPLANT_NODROP)
	if(!owner.put_in_hand(offhand, other_index))
		qdel(offhand)
		return FALSE
	holder_offhand = offhand
	RegisterSignal(offhand, COMSIG_ITEM_DROPPED, PROC_REF(on_offhand_dropped))
	return TRUE

/obj/item/organ/cyberimp/arm/proc/on_offhand_dropped(datum/source, mob/user)
	SIGNAL_HANDLER
	if(source != holder_offhand)
		return
	UnregisterSignal(holder_offhand, COMSIG_ITEM_DROPPED)
	QDEL_NULL(holder_offhand)

// If it is necessary to process sounds in a special way
/obj/item/organ/cyberimp/arm/proc/ExtendPlaySound(obj/item/I)
	playsound(get_turf(owner), 'sound/mecha/mechmove03.ogg', 30, 1)

/obj/item/organ/cyberimp/arm/ui_action_click(mob/user, actiontype)
	if(!holder || (holder in src))
		holder = null
		if(contents.len == 1)
			Extend(contents[1])
		else
			var/list/choice_list = list()
			for(var/obj/item/I in items_list)
				var/image/choice_icon = image(I)
				choice_icon.pixel_x = I.base_pixel_x
				choice_icon.pixel_y = I.base_pixel_y
				choice_list[I] = choice_icon
			var/obj/item/choice = show_radial_menu(owner, owner, choice_list)
			if(owner && owner == usr && owner.stat != DEAD && (src in owner.internal_organs) && !holder && (choice in contents))
				// This monster sanity check is a nice example of how bad input is.
				Extend(choice)
	else
		Retract()

/obj/item/organ/cyberimp/arm/activate_allowed(datum/action/action, mob/user, silent)
	. = ..()
	if(!.)
		return
	if(crit_fail || (organ_flags & ORGAN_FAILING) || (!holder && !contents.len))
		if(!silent)
			to_chat(owner, span_warning("The [src] doesn't respond. It seems to be broken..."))
		return FALSE

/obj/item/organ/cyberimp/arm/medibeam
	name = "integrated medical beamgun"
	desc = "A cybernetic implant that allows the user to project a healing beam from their hand."
	aug_overlay = "toolkit_med"
	contents = newlist(/obj/item/gun/medbeam)

///////////////
//Tools  Arms//
///////////////

/obj/item/organ/cyberimp/arm/toolset
	name = "integrated toolset implant"
	desc = "A stripped-down version of the engineering cyborg toolset, designed to be installed on subject's arm. Contains all necessary tools."
	aug_overlay = "toolkit_engi"
	contents = newlist(/obj/item/screwdriver/cyborg,
						/obj/item/crowbar/cyborg,
						/obj/item/wrench/cyborg,
						/obj/item/wirecutters/cyborg,
						/obj/item/weldingtool/largetank/cyborg,
						/obj/item/multitool/cyborg)

/obj/item/organ/cyberimp/arm/toolset/Retract(silent)
	var/obj/item/weldingtool/weldingtool = holder
	. = ..()
	if(. && istype(weldingtool) && weldingtool.welding)
		weldingtool.switched_off(owner)

/obj/item/organ/cyberimp/arm/toolset/emag_act()
	. = ..()
	if(obj_flags & EMAGGED)
		return
	log_admin("[key_name(usr)] emagged [src] at [AREACOORD(src)]")
	obj_flags |= EMAGGED
	to_chat(usr, "<span class='notice'>You unlock [src]'s integrated knife!</span>")
	add_item(new /obj/item/kitchen/knife/combat/cyborg)
	return TRUE

/obj/item/organ/cyberimp/arm/surgery
	name = "surgical toolset implant"
	desc = "A set of surgical tools hidden behind a concealed panel on the user's arm."
	aug_overlay = "toolkit_med"
	contents = newlist(/obj/item/surgical_drapes,
						/obj/item/scalpel/augment,
						/obj/item/hemostat/augment,
						/obj/item/retractor/augment,
						/obj/item/circular_saw/augment,
						/obj/item/cautery/augment,
						/obj/item/blood_filter/augment,
						/obj/item/surgicaldrill/augment)

/obj/item/organ/cyberimp/arm/surgery/emag_act()
	. = ..()
	if(obj_flags & EMAGGED)
		return
	log_admin("[key_name(usr)] emagged [src] at [AREACOORD(src)]")
	obj_flags |= EMAGGED
	to_chat(usr, "<span class='notice'>You unlock [src]'s integrated knife!</span>")
	add_item(new /obj/item/kitchen/knife/combat/cyborg)
	return TRUE

/obj/item/organ/cyberimp/arm/janitor
	name = "janitorial tools implant"
	desc = "A set of janitorial tools on the user's arm."
	aug_overlay = "toolkit"
	contents = newlist(/obj/item/lightreplacer, /obj/item/holosign_creator, /obj/item/soap/nanotrasen, /obj/item/reagent_containers/spray/cyborg_drying, /obj/item/mop/advanced, /obj/item/paint/paint_remover, /obj/item/reagent_containers/glass/beaker/large, /obj/item/reagent_containers/spray/cleaner) //Beaker if for refilling sprays

/obj/item/organ/cyberimp/arm/janitor/emag_act()
	. = ..()
	if(obj_flags & EMAGGED)
		return
	log_admin("[key_name(usr)] emagged [src] at [AREACOORD(src)]")
	obj_flags |= EMAGGED
	to_chat(usr, "<span class='notice'>You unlock [src]'s integrated deluxe cleaning supplies!</span>")
	add_item(new /obj/item/soap/syndie) //We add not replace.
	add_item(new /obj/item/reagent_containers/spray/cyborg_lube)
	return TRUE

/obj/item/organ/cyberimp/arm/service
	name = "service toolset implant"
	desc = "A set of miscellaneous gadgets hidden behind a concealed panel on the user's arm."
	aug_overlay = "toolkit_engi"
	contents = newlist(/obj/item/extinguisher/mini, /obj/item/kitchen/knife/combat/bone/plastic, /obj/item/hand_labeler, /obj/item/pen, /obj/item/reagent_containers/dropper, /obj/item/kitchen/rollingpin, /obj/item/reagent_containers/glass/beaker/large, /obj/item/reagent_containers/syringe,/obj/item/reagent_containers/food/drinks/shaker, /obj/item/radio/off, /obj/item/camera, /obj/item/modular_computer/tablet/preset/cargo)

/obj/item/organ/cyberimp/arm/service/emag_act()
	. = ..()
	if(obj_flags & EMAGGED)
		return
	log_admin("[key_name(usr)] emagged [src] at [AREACOORD(src)]")
	obj_flags |= EMAGGED
	to_chat(usr, "<span class='notice'>You unlock [src]'s integrated real knife!</span>")
	add_item(new /obj/item/kitchen/knife/combat/cyborg)
	return TRUE

///////////////
//Combat Arms//
///////////////

/obj/item/organ/cyberimp/arm/gun/laser
	name = "arm-mounted laser implant"
	desc = "A variant of the arm cannon implant that fires lethal laser beams. The cannon emerges from the subject's arm and remains inside when not in use."
	icon_state = "arm_laser"
	aug_overlay = "toolkit"
	contents = newlist(/obj/item/gun/energy/laser/mounted)

/obj/item/organ/cyberimp/arm/gun/taser
	name = "arm-mounted taser implant"
	desc = "A variant of the arm cannon implant that fires electrodes and disabler shots. The cannon emerges from the subject's arm and remains inside when not in use."
	icon_state = "arm_taser"
	aug_overlay = "toolkit"
	contents = newlist(/obj/item/gun/energy/e_gun/advtaser/mounted)

/obj/item/organ/cyberimp/arm/flash
	name = "integrated high-intensity photon projector" //Why not
	desc = "An integrated projector mounted onto a user's arm that is able to be used as a powerful flash."
	aug_overlay = "toolkit"
	contents = newlist(/obj/item/assembly/flash/armimplant)

/obj/item/organ/cyberimp/arm/flash/Initialize(mapload)
	. = ..()
	if(locate(/obj/item/assembly/flash/armimplant) in items_list)
		var/obj/item/assembly/flash/armimplant/F = locate(/obj/item/assembly/flash/armimplant) in items_list
		F.I = src

/obj/item/organ/cyberimp/arm/baton
	name = "arm electrification implant"
	desc = "An illegal combat implant that allows the user to administer disabling shocks from their arm."
	aug_overlay = "toolkit"
	contents = newlist(/obj/item/borg/stun)

/obj/item/organ/cyberimp/arm/combat
	name = "combat cybernetics implant"
	desc = "A powerful cybernetic implant that contains combat modules built into the user's arm."
	aug_overlay = "toolkit"
	contents = newlist(/obj/item/melee/transforming/energy/blade/hardlight, /obj/item/gun/medbeam, /obj/item/borg/stun, /obj/item/assembly/flash/armimplant)

/obj/item/organ/cyberimp/arm/combat/Initialize(mapload)
	. = ..()
	if(locate(/obj/item/assembly/flash/armimplant) in items_list)
		var/obj/item/assembly/flash/armimplant/F = locate(/obj/item/assembly/flash/armimplant) in items_list
		F.I = src

/obj/item/organ/cyberimp/arm/esword
	name = "arm-mounted energy blade"
	desc = "An illegal and highly dangerous cybernetic implant that can project a deadly blade of concentrated energy."
	aug_overlay = "toolkit"
	contents = newlist(/obj/item/melee/transforming/energy/blade/hardlight)

/obj/item/organ/cyberimp/arm/shield
	name = "arm-mounted riot shield"
	desc = "A deployable riot shield to help deal with civil unrest."
	aug_overlay = "toolkit"
	contents = newlist(/obj/item/shield/riot/implant)

/obj/item/organ/cyberimp/arm/shield/Extend(obj/item/I, silent = FALSE)
	if(I.obj_integrity == 0)				//that's how the shield recharge works
		if(!silent)
			to_chat(owner, "<span class='warning'>[I] is still too unstable to extend. Give it some time!</span>")
		return FALSE
	return ..()

/obj/item/organ/cyberimp/arm/shield/Insert(mob/living/carbon/M, special = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(.)
		RegisterSignal(M, COMSIG_LIVING_ACTIVE_BLOCK_START, PROC_REF(on_signal))

/obj/item/organ/cyberimp/arm/shield/Remove(special = FALSE)
	UnregisterSignal(owner, COMSIG_LIVING_ACTIVE_BLOCK_START)
	return ..()

/obj/item/organ/cyberimp/arm/shield/proc/on_signal(datum/source, obj/item/blocking_item, list/other_items)
	if(!blocking_item && activate_allowed(silent = TRUE))
		var/obj/item/shield/S = locate() in contents
		if(!Extend(S, TRUE))
			return
		other_items += S

/obj/item/organ/cyberimp/arm/shield/emag_act()
	. = ..()
	if(obj_flags & EMAGGED)
		return
	log_admin("[key_name(usr)] emagged [src] at [AREACOORD(src)]")
	obj_flags |= EMAGGED
	to_chat(usr, "<span class='notice'>You unlock [src]'s high-power flash!</span>")
	var/obj/item/assembly/flash/armimplant/F = new
	add_item(F)
	F.I = src

/obj/item/organ/cyberimp/arm/shield/sec_level
	name = "Corporate arm-mounted riot shield"
	active_security_level = RIOT_SHIELD_SEC_LEVEL

/////////////////


//IPC/Synth Arm//


/////////////////

/obj/item/organ/cyberimp/arm/power_cord
	name = "power cord implant"
	desc = "Внутренний зарядный кабель, подсоединённый к аккумуляторной батарее. Полезен, если вы \"питаетесь\" вольтами."
	ru_name = "зарядный кабель"
	ru_name_capital = "Зарядный кабель"
	contents = newlist(/obj/item/apc_powercord)
	zone = "l_arm"
	slot = ORGAN_SLOT_LEFT_ARM_AUG
	installed_signals = list(COMSIG_LIVING_POWER_CAPABILITIES = PROC_REF(on_cord_query))

/datum/body_modification/organ_cyberimp_arm_power_cord
	item_type = /obj/item/organ/cyberimp/arm/power_cord
	group = list(
		"base" = /obj/item/organ/cyberimp/arm/power_cord,
		"label" = "Зарядный кабель",
		"additional" = TRUE,
		"requires" = list(ORGAN_SLOT_POWER_CELL = /datum/organ_socket/item/cell),
		"options" = list(list(
			"id" = "stock",
			"label" = "Штатный",
			"cost" = 0,
		), list(
			"id" = "none",
			"label" = "Без кабеля",
			"cost" = 0,
			"remove" = TRUE,
		)),
	)
	option = list("id" = "cord", "label" = "Встроенный зарядный кабель", "cost" = 0, "path" = /obj/item/organ/cyberimp/arm/power_cord)

/obj/item/organ/cyberimp/arm/power_cord/proc/on_cord_query(mob/living/carbon/body, datum/power_connection/connection)
	SIGNAL_HANDLER
	if(!QDELETED(src) && owner == body && limb_mount?.installed && (!connection?.plug || holder == connection.plug))
		return POWER_CAP_CORD

/obj/item/apc_powercord
	name = "power cord"
	desc = "Внутренний зарядный кабель, подсоединённый к аккумуляторной батарее. Полезен, если вы работаете от тока, в противном случае – не слишком."
	icon = 'icons/obj/power.dmi'
	icon_state = "wire1"
	var/in_use = FALSE	//No stacking doafters
	/// Powercord shares power with others, not draws
	var/power_sharing_mod = FALSE

/obj/item/apc_powercord/examine(user)
	. = ..()
	if(in_use)
		. += span_info("К чему-то подсоединено!")

	if(!ishuman(user))
		return
	var/mob/living/carbon/human/human_user = user

	if(loc == human_user && (SEND_SIGNAL(human_user, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SHARING))
		. += span_info("Режим передачи энергии <b>[power_sharing_mod ? "включён" : "выключен"]</b>, вы можете переключить его, <b>использовав в руке</b> свой зарядный кабель.")
		var/datum/power_connection/connection = new(human_user)
		if(!isnull(connection.level))
			. += span_green("\n У вас в текущий момент <b>[connection.level]</b> юнитов заряда или приблизительно <b>[connection.level * 6]W</b> мощности остатка.")
		qdel(connection)

// После ожидания проверяем прежние деталь, поставщика энергии и направление обмена.
/obj/item/apc_powercord/proc/connection_active(mob/living/carbon/human/body, datum/power_connection/connection, sharing)
	if(QDELETED(src) || QDELETED(body) || QDELETED(connection) || connection.body != body)
		return FALSE
	if(power_sharing_mod != sharing || !(src in body.held_items) || !connection.refresh())
		return FALSE
	return !sharing || (connection.capabilities & POWER_CAP_SHARING)

/obj/item/apc_powercord/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	user.DelayNextAction(CLICK_CD_MELEE)
	if(!ishuman(user) || !proximity_flag)
		return ..()
	var/mob/living/carbon/human/body = user
	if(in_use)
		to_chat(body, span_warning("Кабель уже подключён!"))
		return
	var/sharing = power_sharing_mod
	var/datum/power_connection/connection = new(body, src)
	if(!connection_active(body, connection, sharing))
		to_chat(body, span_warning(sharing ? "Передача энергии недоступна." : "Подключение к накопителю недоступно."))
		qdel(connection)
		return
	if(sharing ? (connection.capabilities & POWER_CAP_LOW) : (connection.capabilities & POWER_CAP_FULL))
		to_chat(body, span_warning(sharing ? "У вас слишком мало заряда для передачи!" : "Вы полностью заряжены!"))
		qdel(connection)
		return
	in_use = TRUE
	if(sharing && ishuman(target))
		var/mob/living/carbon/human/recipient = target
		var/obj/item/mod/control/suit = recipient.is_wearing_mod()
		if(!QDELETED(suit?.get_cell()))
			exchange_with_device(body, connection, suit, sharing, recipient)
		else if(body == recipient)
			to_chat(body, span_warning("Вы не можете заряжать самого себя!"))
		else
			exchange_with_body(body, connection, recipient)
	else if(istype(target, /obj/machinery/power/apc) || istype(target, /obj/item/stock_parts/cell) || (sharing && istype(target, /mob/living/silicon/robot)))
		exchange_with_device(body, connection, target, sharing)
	else
		to_chat(body, span_warning(sharing ? "Вы не можете зарядить [target]!" : "Нет заряда, который можно взять от [target]."))
		. = ..()
	qdel(connection)
	if(!QDELETED(src))
		in_use = FALSE

/obj/item/apc_powercord/attack_self(mob/user)
	. = ..()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	if(!(SEND_SIGNAL(H, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_SHARING))
		to_chat(H, span_warning("У вас нет приспособлений для раздачи энергии!"))
		return
	power_sharing_mod = !power_sharing_mod
	playsound(src, 'sound/misc/menu/ui_select1.ogg', 30, 1, -1)
	to_chat(H, span_notice("Раздача энергии [power_sharing_mod ? "включена" : "выключена"]."))

#define CORD_SHARE_COST 50
#define CORD_SHARE_CHARGE 300
#define CORD_APC_THRESHOLD 500
#define CORD_APC_DRAW 300
#define CORD_APC_GAIN 30
#define CORD_APC_REMAINDER_RATIO 6
#define CORD_CELL_DRAW 2000
#define CORD_CELL_RATIO 100
#define CORD_BODY_TRANSFER 30

// Проверка повторяется после ожидания, после согласования и перед зачислением. Предмет в чужом разъёме не является свободной ячейкой.
/obj/item/apc_powercord/proc/device_connected(mob/living/carbon/human/body, datum/power_connection/connection, atom/movable/device, obj/item/stock_parts/cell/cell, sharing, mob/living/carbon/human/wearer, atom/origin)
	if(!connection_active(body, connection, sharing) || QDELETED(device) || QDELETED(cell) || cell == connection.storage || device.get_cell() != cell)
		return FALSE
	if(wearer && (QDELETED(wearer) || wearer.is_wearing_mod() != device))
		return FALSE
	if(device == cell && (cell.loc != origin || (SEND_SIGNAL(cell, COMSIG_ITEM_CHECK_SOCKET) & COMPONENT_ITEM_INSTALLED)))
		return FALSE
	return body.Adjacent(wearer || device) || device.loc == body || wearer == body

/obj/item/apc_powercord/proc/exchange_with_device(mob/living/carbon/human/body, datum/power_connection/connection, atom/movable/device, sharing, mob/living/carbon/human/wearer)
	var/obj/item/stock_parts/cell/cell = device.get_cell()
	if(QDELETED(cell))
		to_chat(body, span_warning("У [device] отсутствует аккумуляторная батарея!"))
		return
	var/obj/machinery/power/apc/controller = astype(device, /obj/machinery/power/apc)
	var/datum/callback/check = CALLBACK(src, PROC_REF(device_connected), body, connection, device, cell, sharing, wearer, cell.loc)
	if(!check.Invoke())
		qdel(check)
		return
	body.visible_message(span_notice("[body] подключает кабель питания к [device]."), span_notice(sharing ? "Вы начинаете заряжать [device]." : "Вы начинаете забирать энергию из [device]."))
	while(do_after(body, 1 SECONDS, target = wearer || device))
		if(!check.Invoke())
			break
		if(sharing && (connection.capabilities & POWER_CAP_LOW))
			to_chat(body, span_warning("Ваш заряд слишком мал для передачи!"))
			break
		if(sharing ? cell.charge >= cell.maxcharge - CORD_SHARE_COST : cell.charge <= 0)
			to_chat(body, span_warning(sharing ? "[device] полностью заряжен." : "У [device] больше нет заряда."))
			break
		var/body_amount
		var/cell_amount
		var/take_remainder = FALSE
		if(sharing)
			body_amount = -CORD_SHARE_COST
			cell_amount = CORD_SHARE_CHARGE
		else if(controller)
			take_remainder = cell.charge < CORD_APC_THRESHOLD
			cell_amount = take_remainder ? -cell.charge : -CORD_APC_DRAW
			body_amount = take_remainder ? -cell_amount / CORD_APC_REMAINDER_RATIO : CORD_APC_GAIN
		else
			cell_amount = -min(cell.charge, CORD_CELL_DRAW)
			body_amount = -cell_amount / CORD_CELL_RATIO
		var/datum/power_exchange/local = connection.prepare(src, body_amount)
		if(!local || !check.Invoke())
			qdel(local)
			break
		var/datum/power_exchange/remote = new
		remote.storage = cell
		remote.requester = src
		var/success = cell.prepare_exchange(remote, cell_amount) && (sharing ? local.send_to(remote, check) : remote.send_to(local, check))
		qdel(remote)
		qdel(local)
		if(!success || QDELETED(body) || QDELETED(device))
			break
		if(!sharing && controller)
			controller.charging = 1
		do_sparks(1, FALSE, device)
		if(sharing)
			to_chat(body, span_notice("Вы передаёте часть заряда [device]."))
		else if(take_remainder)
			to_chat(body, span_notice("Вы забираете оставшийся заряд [device]."))
			break
		else if(connection.capabilities & POWER_CAP_STOP_CHARGING)
			to_chat(body, span_notice("Теперь вы полностью заряжены."))
			break
	qdel(check)
	if(!QDELETED(body) && !QDELETED(device))
		body.visible_message(span_notice("[body] отсоединяет кабель от [device]."), span_notice("Вы отсоединяетесь от [device]."))

/obj/item/apc_powercord/proc/bodies_connected(mob/living/carbon/human/body, datum/power_connection/connection, datum/power_connection/recipient)
	if(!connection_active(body, connection, TRUE) || !recipient.refresh() || !(recipient.capabilities & POWER_CAP_SOCKET))
		return FALSE
	var/mob/living/carbon/human/other = recipient.body
	var/obj/item/mod/control/suit = other.is_wearing_mod()
	return body.Adjacent(other) && QDELETED(suit?.get_cell()) && connection.storage != recipient.storage

/obj/item/apc_powercord/proc/exchange_with_body(mob/living/carbon/human/body, datum/power_connection/connection, mob/living/carbon/human/other)
	var/obj/item/apc_powercord/other_cord = locate() in other.held_items
	if(!other_cord)
		to_chat(body, span_warning("Попросите [other] извлечь [other.ru_ego()] кабель питания!"))
		return
	var/datum/power_connection/recipient = new(other, other_cord)
	var/datum/callback/check = CALLBACK(src, PROC_REF(bodies_connected), body, connection, recipient)
	if(!check.Invoke() || (recipient.capabilities & POWER_CAP_FULL))
		to_chat(body, span_warning("[other] не может принять заряд."))
		qdel(check)
		qdel(recipient)
		return
	playsound(src, 'sound/misc/menu/ui_select1.ogg', 30, 1, -1)
	body.visible_message(span_notice("[body] соединяет свой кабель питания с кабелем [other]."), span_notice("Вы начинаете передавать энергию [other]."))
	while(do_after(body, 1 SECONDS, target = other))
		if(!check.Invoke())
			break
		if(connection.capabilities & POWER_CAP_LOW)
			to_chat(body, span_warning("Ваш заряд слишком мал для передачи!"))
			break
		if(recipient.capabilities & POWER_CAP_FULL)
			to_chat(body, span_warning("[other] полностью заряжен[other.ru_a()]!"))
			break
		var/datum/power_exchange/debit = connection.prepare(src, -CORD_BODY_TRANSFER)
		var/datum/power_exchange/credit = recipient.prepare(other_cord, CORD_BODY_TRANSFER)
		var/success = debit?.send_to(credit, check)
		qdel(debit)
		qdel(credit)
		if(!success || QDELETED(other) || QDELETED(body))
			break
		do_sparks(1, FALSE, other)
		to_chat(body, span_notice("Вы передаёте часть заряда [other]."))
	qdel(check)
	qdel(recipient)
	if(!QDELETED(body) && !QDELETED(other))
		body.visible_message(span_notice("[other] отсоединяет кабель питания [body] от себя."), span_notice("Вы отсоединяетесь от [other]."))

#undef CORD_SHARE_COST
#undef CORD_SHARE_CHARGE
#undef CORD_APC_THRESHOLD
#undef CORD_APC_DRAW
#undef CORD_APC_GAIN
#undef CORD_APC_REMAINDER_RATIO
#undef CORD_CELL_DRAW
#undef CORD_CELL_RATIO
#undef CORD_BODY_TRANSFER
