/obj/item/organ/cyberimp/arm
	name = "arm-mounted implant"
	desc = "Вы не должны этого видеть! Помогите администратору и сообщите об этом как о проблеме на github!"
	zone = BODY_ZONE_R_ARM
	organ_flags = ORGAN_SYNTHETIC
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
	owner?.unregister_mousewheel_handler(src)
	return ..()

/obj/item/organ/cyberimp/arm/proc/on_mousewheel(mob/living/carbon/user, atom/target, delta_x, delta_y, list/modifiers)
	if(owner != user || !delta_y)
		return FALSE
	var/active_slot = (user.active_hand_index % 2 == 0) ? ORGAN_SLOT_RIGHT_ARM_AUG : ORGAN_SLOT_LEFT_ARM_AUG
	if(user.getorganslot(active_slot) != src)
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

/// Dual-arm augments display the augment overlay on both limbs.
/obj/item/organ/cyberimp/arm/get_bodypart_zones()
	if(is_dual_arm_implant())
		return list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)
	return ..()

/// A dual-arm implant counts as being inside either arm, so it can be extracted from both.
/obj/item/organ/cyberimp/arm/occupies_zone(target_zone)
	if(is_dual_arm_implant())
		return target_zone == BODY_ZONE_L_ARM || target_zone == BODY_ZONE_R_ARM
	return ..()

/// Surgery may install a dual-arm implant into either arm; it takes over both afterwards.
/obj/item/organ/cyberimp/arm/can_insert_into_zone(target_zone)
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

/// Выбивает из рук всё, что удерживается на стороне(ах), в которые вживлён имплант.
/obj/item/organ/cyberimp/arm/proc/emp_drop_held_items()
	if(!owner)
		return
	for(var/limb_zone in get_bodypart_zones())
		var/side = (limb_zone == BODY_ZONE_R_ARM) ? "right" : "left"
		for(var/obj/item/held in owner.get_held_items_for_side(side, all = TRUE))
			owner.dropItemToGround(held)

/// ЭМИ прожигает конечность(и), в которую вживлён имплант.
/obj/item/organ/cyberimp/arm/proc/emp_damage_limbs(severity)
	if(!owner)
		return
	for(var/limb_zone in get_bodypart_zones())
		var/obj/item/bodypart/L = owner.get_bodypart(limb_zone)
		if(L)
			L.receive_damage(brute = severity / 20, burn = severity / 10)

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

	// A dual-arm augment deploys into whichever hand was activated (the active hand),
	// falling back to the other hand. A single-arm augment always uses its own arm.
	var/arm_index
	if(is_dual_arm_implant())
		var/active_side = (owner.active_hand_index % 2 == 0) ? BODY_ZONE_R_ARM : BODY_ZONE_L_ARM
		var/other_side = (active_side == BODY_ZONE_R_ARM) ? BODY_ZONE_L_ARM : BODY_ZONE_R_ARM
		arm_index = owner.get_empty_held_index_for_side(active_side) || owner.get_empty_held_index_for_side(other_side)
	else
		arm_index = owner.get_empty_held_index_for_side(zone) || owner.get_empty_held_index_for_side("left")

	if(!arm_index)
		to_chat(owner, span_warning("Your [name] fails to activate!"))
		return FALSE

	var/obj/item/arm_item = owner.get_item_for_held_index(arm_index)

	if(arm_item)
		if(!owner.dropItemToGround(arm_item))
			to_chat(owner, span_warning("Your [arm_item] interferes with [src]!"))
			return FALSE
		else
			to_chat(owner, span_notice("You drop [arm_item] to activate [src]!"))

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
	for(var/i in 1 to owner.held_items.len)
		if(i == primary_index)
			continue
		other_index = i
		break
	if(!other_index)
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
	desc = "Кибернетический имплантат, позволяющий пользователю излучать исцеляющий луч из руки."
	aug_overlay = "toolkit_med"
	contents = newlist(/obj/item/gun/medbeam)

///////////////
//Tools  Arms//
///////////////

/obj/item/organ/cyberimp/arm/toolset
	name = "integrated toolset implant"
	desc = "Урезанная версия набора инструментов инженерного киборга, предназначенная для установки на руку субъекта. Содержит все необходимые инструменты."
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
	desc = "Набор хирургических инструментов, спрятанный за скрытой панелью на руке пользователя."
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
	desc = "Набор инструментов для уборки на руке пользователя."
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
	desc = "Набор разных гаджетов, спрятанных за скрытой панелью на руке пользователя."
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
	desc = "Вариант имплантата ручной пушки, стреляющий смертоносными лазерными лучами. Пушка выходит из руки субъекта и остается внутри, когда не используется."
	icon_state = "arm_laser"
	aug_overlay = "toolkit"
	contents = newlist(/obj/item/gun/energy/laser/mounted)

/obj/item/organ/cyberimp/arm/gun/taser
	name = "arm-mounted taser implant"
	desc = "Вариант имплантата ручной пушки, стреляющий электродами и дизейблерными выстрелами. Пушка выходит из руки субъекта и остается внутри, когда не используется."
	icon_state = "arm_taser"
	aug_overlay = "toolkit"
	contents = newlist(/obj/item/gun/energy/e_gun/advtaser/mounted)

/obj/item/organ/cyberimp/arm/flash
	name = "integrated high-intensity photon projector" //Why not
	desc = "Встроенный проектор, закрепленный на руке пользователя, можно использовать в качестве мощной вспышки."
	aug_overlay = "toolkit"
	contents = newlist(/obj/item/assembly/flash/armimplant)

/obj/item/organ/cyberimp/arm/flash/Initialize(mapload)
	. = ..()
	if(locate(/obj/item/assembly/flash/armimplant) in items_list)
		var/obj/item/assembly/flash/armimplant/F = locate(/obj/item/assembly/flash/armimplant) in items_list
		F.I = src

/obj/item/organ/cyberimp/arm/baton
	name = "arm electrification implant"
	desc = "Незаконный боевой имплантат, позволяющий пользователю наносить отключающий электрошок из руки."
	aug_overlay = "toolkit"
	contents = newlist(/obj/item/borg/stun)

/obj/item/organ/cyberimp/arm/combat
	name = "combat cybernetics implant"
	desc = "Мощный кибернетический имплантат, содержащий боевые модули, встроенные в руку пользователя."
	aug_overlay = "toolkit"
	contents = newlist(/obj/item/melee/transforming/energy/blade/hardlight, /obj/item/gun/medbeam, /obj/item/borg/stun, /obj/item/assembly/flash/armimplant)

/obj/item/organ/cyberimp/arm/combat/Initialize(mapload)
	. = ..()
	if(locate(/obj/item/assembly/flash/armimplant) in items_list)
		var/obj/item/assembly/flash/armimplant/F = locate(/obj/item/assembly/flash/armimplant) in items_list
		F.I = src

/obj/item/organ/cyberimp/arm/esword
	name = "arm-mounted energy blade"
	desc = "Незаконный и очень опасный кибернетический имплантат, способный выпускать смертоносный клинок концентрированной энергии."
	aug_overlay = "toolkit"
	contents = newlist(/obj/item/melee/transforming/energy/blade/hardlight)

/obj/item/organ/cyberimp/arm/shield
	name = "arm-mounted riot shield"
	desc = "Развертываемый щит, помогающий справиться с гражданскими беспорядками."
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
	contents = newlist(/obj/item/apc_powercord)
	zone = "l_arm"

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

	if(loc == human_user && isrobotic(human_user) && HAS_TRAIT(human_user, TRAIT_BLUEMOON_POWERSHARING))
		. += span_info("Режим передачи энергии <b>[power_sharing_mod ? "включён" : "выключен"]</b>, вы можете переключить его, <b>использовав в руке</b> свой зарядный кабель.")
		. += span_green("\n У вас в текущий момент <b>[human_user.nutrition]</b> юнитов заряда или приблизительно <b>[human_user.nutrition * 6]W</b> мощности остатка.")

/obj/item/apc_powercord/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	user.DelayNextAction(CLICK_CD_MELEE)

	if(!ishuman(user) || !proximity_flag)
		return ..()
	var/mob/living/carbon/human/H = user

	if(in_use)
		to_chat(H, span_warning("[src] уже подключили к чему-то!"))
		return

	var/obj/item/organ/stomach/ipc/cell = locate(/obj/item/organ/stomach/ipc) in H.internal_organs
	if(!cell)
		to_chat(H, span_warning("У вас отсутствует аккумуляторная батарея!"))
		return

	if(power_sharing_mod)
		if(H.nutrition <= NUTRITION_LEVEL_STARVING)
			to_chat(user, span_warning("У вас слишком малый заряд для передачи!"))
			return

		if(istype(target, /obj/machinery/power/apc))
			var/obj/machinery/power/apc/A = target
			if(A.cell && A.cell.charge <= A.cell.maxcharge - 50)
				in_use = TRUE
				apc_powershare_loop(A, H)
				return

		else if(istype(target, /obj/item/stock_parts/cell))
			var/obj/item/stock_parts/cell/C = target
			if(C.charge <= C.maxcharge - 50)
				in_use = TRUE
				cell_powershare_loop(C, H)
				return

		else if(istype(target, /mob/living/carbon/human))
			var/mob/living/carbon/human/comrade = target
			if(comrade.is_wearing_mod())
				var/obj/item/mod/control/target_mod = comrade.is_wearing_mod()
				var/obj/item/stock_parts/cell/target_cell = target_mod.get_cell()
				cell_powershare_loop(target_cell, H)
				do_sparks(1, FALSE, target_mod.drop_location())
			if(comrade == H)
				to_chat(H, span_warning("Вы не можете заряжать самого себя!"))
				return
			if(!isrobotic(comrade))
				to_chat(H, span_warning("[target] – органик! Увы..."))
				return
			var/obj/item/apc_powercord/c_cord = locate(/obj/item/apc_powercord) in comrade.held_items
			if(!c_cord)
				to_chat(H, span_warning("Попросите [comrade] извлечь [comrade.ru_ego()] кабель питания!"))
				return
			var/obj/item/organ/stomach/ipc/c_cell = locate(/obj/item/organ/stomach/ipc) in comrade.internal_organs
			if(!c_cell)
				to_chat(H, span_warning("У [comrade] нет аккумуляторной батареи!"))
				return
			if(comrade.nutrition >= NUTRITION_LEVEL_WELL_FED)
				to_chat(H, span_warning("[comrade] уже заряжен[comrade.ru_a()]!"))
				return
			playsound(src, 'sound/misc/menu/ui_select1.ogg', 30, 1, -1)
			synth_powershare_loop(comrade, H)

		else if(istype(target, /mob/living/silicon/robot))
			var/mob/living/silicon/robot/borgy = target
			if(!borgy.cell)
				to_chat(H, span_warning("У [borgy] нет аккумуляторной батареи!"))
				return
			if(borgy.cell.charge >= borgy.cell.maxcharge - 50)
				to_chat(H, span_warning("[borgy] имеет полный заряд!"))
				return
			in_use = TRUE
			playsound(src, 'sound/misc/menu/ui_select1.ogg', 30, 1, -1)
			cyborg_powershare_loop(borgy, H)

		to_chat(H, span_warning("Вы не можете зарядить [target]!"))
		return ..()

	else
		if(H.nutrition >= NUTRITION_LEVEL_WELL_FED)
			to_chat(user, span_warning("Вы полностью заряжены!"))
			return

		if(istype(target, /obj/machinery/power/apc))
			var/obj/machinery/power/apc/A = target
			if(A.cell && A.cell.charge > 0)
				in_use = TRUE
				apc_powerdraw_loop(A, H)
				return

		else if(istype(target, /obj/item/stock_parts/cell))
			var/obj/item/stock_parts/cell/C = target
			if(C.charge > 0)
				in_use = TRUE
				cell_powerdraw_loop(C, H)
				return

		to_chat(user, span_warning("Нет заряда, который можно взять от [target]."))
		return ..()

/obj/item/apc_powercord/attack_self(mob/user)
	. = ..()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	if(!isrobotic(H) || !HAS_TRAIT(H, TRAIT_BLUEMOON_POWERSHARING))
		to_chat(H, span_warning("У вас нет приспособлений для раздачи энергии!"))
		return
	power_sharing_mod = !power_sharing_mod
	playsound(src, 'sound/misc/menu/ui_select1.ogg', 30, 1, -1)
	to_chat(H, span_notice("Раздача энергии [power_sharing_mod ? "включена" : "выключена"]."))

/obj/item/apc_powercord/proc/apc_powerdraw_loop(obj/machinery/power/apc/A, mob/living/carbon/human/H)
	H.visible_message(span_notice("[H] подключает разъём питания к [A]."), span_notice("Вы начинаете забирать энергию из [A]."))
	while(do_after(H, 10, target = A))
		if(loc != H)
			to_chat(H, span_warning("Чтобы зарядиться, держите разъём питания снаружи!"))
			break
		if(A.cell.charge == 0)
			to_chat(H, span_warning("У [A] недостаточно заряда, чтобы поделиться."))
			break
		A.charging = 1
		if(A.cell.charge >= 500)
			do_sparks(1, FALSE, A)
			H.adjust_nutrition(30)
			A.cell.use(300)
			to_chat(H, span_notice("Вы забираете часть накопленного заряда для себя."))
		else
			H.adjust_nutrition(A.cell.charge/6)
			A.cell.use(A.cell.charge)
			to_chat(H, span_notice("Вы забираете столько энергии, сколько [A] может отдать."))
			break
		if(H.nutrition > NUTRITION_LEVEL_WELL_FED)
			to_chat(H, span_notice("Теперь вы полностью заряжены."))
			break
	in_use = FALSE
	H.visible_message(span_notice("[H] отсоединяется от [A]."), span_notice("Вы отсоединяетесь от [A]."))

/obj/item/apc_powercord/proc/apc_powershare_loop(obj/machinery/power/apc/A, mob/living/carbon/human/H)
	H.visible_message(span_notice("[H] подключает разъём питания к [A]."), span_notice("Вы начинаете передавать энергию [A]."))
	while(do_after(H, 10, target = A))
		if(loc != H)
			to_chat(H, span_warning("Чтобы заряжать, держите разъём питания снаружи!"))
			break
		if(!power_sharing_mod)
			to_chat(H, span_warning("Вы отключили режим передачи энергии. Операция прервана."))
			break
		if(H.nutrition <= NUTRITION_LEVEL_STARVING)
			to_chat(H, span_warning("Ваш заряд слишком мал для передачи!"))
			break
		if(!A.cell)
			to_chat(H, span_warning("В APC отсутствует аккумуляторная батарея!"))
			break
		if(A.cell.charge >= A.cell.maxcharge - 50)
			to_chat(H, span_warning("[A] полностью заряжен."))
			break

		H.adjust_nutrition(-50)
		do_sparks(1, FALSE, A)
		A.cell.give(300)
		to_chat(H, span_notice("Вы передаёте часть заряда [A]."))

	in_use = FALSE
	H.visible_message(span_notice("[H] отсоединяется от [A]."), span_notice("Вы отсоединяетесь от [A]."))

/obj/item/apc_powercord/proc/cell_powerdraw_loop(obj/item/stock_parts/cell/C, mob/living/carbon/human/H)
	H.visible_message(span_notice("[H] подключает кабель питания к [C]."), span_notice("Вы начинаете забирать энергию из [C]."))
	while(do_after(H, 10, target = C))
		if(loc != H)
			to_chat(H, span_warning("Чтобы зарядиться, держите разъём питания снаружи!"))
			break
		if(C.charge == 0)
			to_chat(H, span_warning("У [C] больше не осталось заряда."))
			break
		var/siphoned_charge = min(C.charge, 2000)
		C.use(siphoned_charge)
		do_sparks(1, FALSE, C)
		H.adjust_nutrition(siphoned_charge / 100)	//Less efficient on a pure power basis than APC recharge. Still a very viable way of gaining nutrition. (100 nutrition / base 10k cell)
		if(H.nutrition > NUTRITION_LEVEL_WELL_FED)
			to_chat(H, span_notice("Теперь вы полностью заряжены."))
			break
	in_use = FALSE
	H.visible_message(span_notice("[H] отсоединяет [src] от [C]."), span_notice("Вы отсоединяетесь от [C]."))

/obj/item/apc_powercord/proc/cell_powershare_loop(obj/item/stock_parts/cell/C, mob/living/carbon/human/H)
	H.visible_message(span_notice("[H] подключает кабель питания к [C]."), span_notice("Вы начинаете заряжать [C]."))
	while(do_after(H, 10, target = C))
		if(loc != H)
			to_chat(H, span_warning("Чтобы заряжать, держите разъём питания снаружи!"))
			break
		if(!power_sharing_mod)
			to_chat(H, span_warning("Вы отключили режим передачи энергии. Операция прервана."))
			break
		if(H.nutrition <= NUTRITION_LEVEL_STARVING)
			to_chat(H, span_warning("Ваш заряд слишком мал для передачи!"))
			break
		if(C.charge >= C.maxcharge - 50)
			to_chat(H, span_warning("[C] полностью заряжен."))
			break

		H.adjust_nutrition(-50)
		C.give(300)
		do_sparks(1, FALSE, C)
		to_chat(H, span_notice("Вы передаёте часть заряда [C]."))

	in_use = FALSE
	H.visible_message(span_notice("[H] отсоединяется от [C]."), span_notice("Вы отсоединяетесь от [C]."))

/obj/item/apc_powercord/proc/synth_powershare_loop(mob/living/carbon/human/charged_synth, mob/living/carbon/human/H)
	H.visible_message(span_notice("[H] соединяет [H.p_their()] кабель питания с кабелем [charged_synth]."), span_notice("Вы начинаете передавать энергию [charged_synth]."))
	while(do_after(H, 10, target = charged_synth))
		if(loc != H)
			to_chat(H, span_warning("Чтобы заряжать, держите разъём питания снаружи!"))
			break
		if(!power_sharing_mod)
			to_chat(H, span_warning("Вы отключили режим передачи энергии. Операция прервана."))
			break
		if(H.nutrition <= NUTRITION_LEVEL_STARVING)
			to_chat(H, span_warning("Ваш заряд слишком мал для передачи!"))
			break
		if(charged_synth.nutrition >= NUTRITION_LEVEL_WELL_FED)
			to_chat(H, span_warning("[charged_synth] полностью заряжен[charged_synth.ru_a()]!"))
			break
		var/obj/item/apc_powercord/c_cord = locate(/obj/item/apc_powercord) in charged_synth.held_items
		if(!c_cord)
			to_chat(H, span_warning("Попросите [charged_synth] не убирать [charged_synth.ru_ego()] кабель питания!"))
			break

		H.adjust_nutrition(-30)
		charged_synth.adjust_nutrition(30)
		do_sparks(1, FALSE, charged_synth)
		to_chat(H, span_notice("Вы передаёте часть заряда [charged_synth]."))

	in_use = FALSE
	H.visible_message(span_notice("[charged_synth] отсоединяет кабель питания [H] от себя."), span_notice("Вы отсоединяетесь от [charged_synth]."))

/obj/item/apc_powercord/proc/cyborg_powershare_loop(mob/living/silicon/robot/B, mob/living/carbon/human/H)
	H.visible_message(span_notice("[H] вставляет разъём питания в зарядный порт [B]."), span_notice("Вы начинаете передавать энергию [B]."))
	while(do_after(H, 10, target = B))
		if(loc != H)
			to_chat(H, span_warning("Чтобы заряжать, держите разъём питания снаружи!"))
			break
		if(!power_sharing_mod)
			to_chat(H, span_warning("Вы отключили режим передачи энергии. Операция прервана."))
			break
		if(H.nutrition <= NUTRITION_LEVEL_STARVING)
			to_chat(H, span_warning("Ваш заряд слишком мал для передачи!"))
			break
		if(!B.cell)
			to_chat(H, span_warning("У [B] отсутствует аккумуляторная батарея!"))
			break
		if(B.cell.charge >= B.cell.maxcharge - 50)
			to_chat(H, span_warning("[B] полностью заряжен."))
			break

		H.adjust_nutrition(-50)
		B.cell.give(300)
		do_sparks(1, FALSE, B)
		to_chat(H, span_notice("Вы передаёте часть заряда [B]."))

	in_use = FALSE
	H.visible_message(span_notice("[H] отсоединяется от [B]."), span_notice("Вы отсоединяетесь от [B]."))
