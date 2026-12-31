/**
 * Two Handed Component
 *
 * When applied to an item it will make it two handed
 *
 */
/datum/component/two_handed
	dupe_mode = COMPONENT_DUPE_UNIQUE_PASSARGS 		// Only one of the component can exist on an item
	var/wielded = FALSE 							/// Are we holding the two handed item properly
	var/force_multiplier = 0						/// The multiplier applied to force when wielded, does not work with force_wielded, and force_unwielded
	var/force_wielded = 0	 						/// The force of the item when weilded
	var/force_unwielded = 0		 					/// The force of the item when unweilded
	var/wieldsound = FALSE 							/// Play sound when wielded
	var/unwieldsound = FALSE 						/// Play sound when unwielded
	var/attacksound = FALSE							/// Play sound on attack when wielded
	var/require_twohands = FALSE					/// Does it have to be held in both hands
	var/icon_wielded = FALSE						/// The icon that will be used when wielded
	var/obj/item/offhand/offhand_item = null		/// Reference to the offhand created for the item
	var/mob/living/carbon/wield_user = null		/// Reference to the mob currently wielding this item (for signal cleanup)
	var/sharpened_increase = 0					/// The amount of increase recived from sharpening the item

/**
 * Two Handed component
 *
 * vars:
 * * require_twohands (optional) Does the item need both hands to be carried
 * * wieldsound (optional) The sound to play when wielded
 * * unwieldsound (optional) The sound to play when unwielded
 * * attacksound (optional) The sound to play when wielded and attacking
 * * force_multiplier (optional) The force multiplier when wielded, do not use with force_wielded, and force_unwielded
 * * force_wielded (optional) The force setting when the item is wielded, do not use with force_multiplier
 * * force_unwielded (optional) The force setting when the item is unwielded, do not use with force_multiplier
 * * icon_wielded (optional) The icon to be used when wielded
 */
/datum/component/two_handed/Initialize(require_twohands=FALSE, wieldsound=FALSE, unwieldsound=FALSE, attacksound=FALSE, \
										force_multiplier=0, force_wielded=0, force_unwielded=0, icon_wielded=FALSE)
	if(!isitem(parent))
		return COMPONENT_INCOMPATIBLE

	src.require_twohands = require_twohands
	src.wieldsound = wieldsound
	src.unwieldsound = unwieldsound
	src.attacksound = attacksound
	src.force_multiplier = force_multiplier
	src.force_wielded = force_wielded
	src.force_unwielded = force_unwielded
	src.icon_wielded = icon_wielded

// Inherit the new values passed to the component
#define ISWIELDED(O) (SEND_SIGNAL(O, COMSIG_ITEM_CHECK_WIELDED) & COMPONENT_IS_WIELDED)

// Inherit the new values passed to the component
/datum/component/two_handed/InheritComponent(datum/component/two_handed/new_comp, original, require_twohands, wieldsound, unwieldsound, \
											force_multiplier, force_wielded, force_unwielded, icon_wielded)
	if(!original)
		return
	if(require_twohands)
		src.require_twohands = require_twohands
	if(wieldsound)
		src.wieldsound = wieldsound
	if(unwieldsound)
		src.unwieldsound = unwieldsound
	if(attacksound)
		src.attacksound = attacksound
	if(force_multiplier)
		src.force_multiplier = force_multiplier
	if(force_wielded)
		src.force_wielded = force_wielded
	if(force_unwielded)
		src.force_unwielded = force_unwielded
	if(icon_wielded)
		src.icon_wielded = icon_wielded

// register signals withthe parent item
/datum/component/two_handed/RegisterWithParent()
	RegisterSignal(parent, COMSIG_ITEM_EQUIPPED, PROC_REF(on_equip))
	RegisterSignal(parent, COMSIG_ITEM_DROPPED, PROC_REF(on_drop))
	RegisterSignal(parent, COMSIG_ITEM_ATTACK_SELF, PROC_REF(on_attack_self))
	RegisterSignal(parent, COMSIG_ITEM_ATTACK, PROC_REF(on_attack))
	RegisterSignal(parent, COMSIG_ATOM_UPDATE_ICON, PROC_REF(on_update_icon), override = TRUE)
	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	RegisterSignal(parent, COMSIG_ITEM_SHARPEN_ACT, PROC_REF(on_sharpen))
	RegisterSignal(parent, COMSIG_ITEM_CHECK_WIELDED, PROC_REF(get_wielded))

// Remove all siginals registered to the parent item
/datum/component/two_handed/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_ITEM_EQUIPPED,
								COMSIG_ITEM_DROPPED,
								COMSIG_ITEM_ATTACK_SELF,
								COMSIG_ITEM_ATTACK,
								COMSIG_ATOM_UPDATE_ICON,
								COMSIG_MOVABLE_MOVED,
								COMSIG_ITEM_SHARPEN_ACT,
								COMSIG_ITEM_CHECK_WIELDED))

/datum/component/two_handed/Destroy()
	// Cleanup the MOB_SWAP_HANDS signal registered during wield()
	if(wield_user)
		UnregisterSignal(wield_user, COMSIG_MOB_SWAP_HANDS)
		wield_user = null
	if(offhand_item)
		UnregisterSignal(offhand_item, list(COMSIG_ITEM_DROPPED, COMSIG_PARENT_QDELETING))
		if(!QDELETED(offhand_item))
			qdel(offhand_item)
		offhand_item = null
	return ..()

/// Оффхенд удаляется в обход unwield (self-qdel в equipped) - отпускаем ссылку.
/datum/component/two_handed/proc/on_offhand_deleted(datum/source)
	SIGNAL_HANDLER
	if(source != offhand_item)
		return
	offhand_item = null
	// Самопроизвольное удаление оффхенда должно восстановить силу, имя, трейт
	// и сигнал владельца так же, как обычный unwield().
	if(wielded && wield_user)
		unwield(wield_user)

/// Triggered on attack self of the item containing the component
/datum/component/two_handed/proc/on_attack_self(datum/source, mob/user)
	if(!user.is_holding(parent))
		return			//give no quarter to telekinesis powergaemrs (telekinetic wielding will desync the offhand and result in all sorts of bugs so no until someone codes it properly)
	if(wielded)
		unwield(user)
	else
		wield(user)

/**
 * Wield the two handed item in both hands
 *
 * vars:
 * * user The mob/living/carbon that is wielding the item
 */
/datum/component/two_handed/proc/wield(mob/living/carbon/user)
	if(wielded)
		return
	if(ismonkey(user))
		to_chat(user, "<span class='warning'>Слишком тяжело: в обе руки не взять.</span>")
		return
	var/hand_index = user.get_held_index_of_item(parent)
	if(!hand_index)
		hand_index = user.active_hand_index
	var/offhand_index = user.get_inactive_hand_index(hand_index)
	if(!offhand_index || user.get_item_for_held_index(offhand_index) || !user.has_hand_for_held_index(offhand_index))
		if(require_twohands)
			to_chat(user, "<span class='notice'>[parent] не удержать одной рукой!</span>")
			user.dropItemToGround(parent, force=TRUE)
		else
			to_chat(user, "<span class='warning'>Вторая рука должна быть свободна!</span>")
		return
	if(user.calculate_emply_hand_slots() < 1)
		if(require_twohands)
			user.dropItemToGround(parent, force=TRUE)
		to_chat(user, "<span class='warning'>Не хватает целых рук.</span>")
		return

	// wield update status
	if(SEND_SIGNAL(parent, COMSIG_TWOHANDED_WIELD, user) & COMPONENT_TWOHANDED_BLOCK_WIELD)
		return // blocked wield from item
	wielded = TRUE
	wield_user = user
	ADD_TRAIT(parent, TRAIT_WIELDED, REF(src))
	RegisterSignal(user, COMSIG_MOB_SWAP_HANDS, PROC_REF(on_swap_hands))

	// update item stats and name
	var/obj/item/parent_item = parent
	if(force_multiplier)
		parent_item.force *= force_multiplier
	else if(force_wielded)
		parent_item.force = force_wielded
	if(sharpened_increase)
		parent_item.force += sharpened_increase

	if(iscyborg(user))
		to_chat(user, "<span class='notice'>Вы целиком отдаёте модуль под [parent].</span>")
	else
		to_chat(user, "<span class='notice'>Вы берёте [parent] в обе руки.</span>")
	parent_item.name = "[parent_item.name] (Wielded)"
	parent_item.update_icon()

	// Play sound if one is set
	if(wieldsound)
		playsound(parent_item.loc, wieldsound, 50, TRUE)

	// Let's reserve the other hand
	offhand_item = new(user)
	offhand_item.name = "[parent_item.name] - offhand"
	offhand_item.desc = "Your second grip on [parent_item]."
	offhand_item.wielded = TRUE
	RegisterSignal(offhand_item, COMSIG_ITEM_DROPPED, PROC_REF(on_drop))
	// Оффхенд умеет самоудаляться (equipped в не-руку) - без сигнала компонент
	// оставался с висящей ссылкой на удалённый оффхенд.
	RegisterSignal(offhand_item, COMSIG_PARENT_QDELETING, PROC_REF(on_offhand_deleted))
	user.put_in_hand(offhand_item, offhand_index)

/**
 * Unwield the two handed item
 *
 * vars:
 * * user The mob/living/carbon that is unwielding the item
 * * show_message (option) show a message to chat on unwield
 */
/datum/component/two_handed/proc/unwield(mob/living/carbon/user, show_message=TRUE)
	if(!wielded || !user)
		return

	// wield update status
	wielded = FALSE
	wield_user = null
	UnregisterSignal(user, COMSIG_MOB_SWAP_HANDS)
	SEND_SIGNAL(parent, COMSIG_TWOHANDED_UNWIELD, user)
	REMOVE_TRAIT(parent, TRAIT_WIELDED, REF(src))

	// update item stats
	var/obj/item/parent_item = parent
	if(sharpened_increase)
		parent_item.force -= sharpened_increase
	if(force_multiplier)
		parent_item.force /= force_multiplier
	else if(force_unwielded)
		parent_item.force = force_unwielded

	// update the items name to remove the wielded status
	var/sf = findtext(parent_item.name, " (Wielded)", -10) // 10 == length(" (Wielded)")
	if(sf)
		parent_item.name = copytext(parent_item.name, 1, sf)
	else
		parent_item.name = "[initial(parent_item.name)]"

	// Update icons
	parent_item.update_icon()
	if(user.get_item_by_slot(ITEM_SLOT_BACK) == parent_item) // Bluemoon Edit-Fix || if(user.get_item_by_slot(ITEM_SLOT_BACK) == parent)
		user.update_inv_back()

	// Bluemoon Addition - Start || Доп. проверка
	if(user.get_item_by_slot(ITEM_SLOT_BELT) == parent_item)
		user.update_inv_belt()
	// Bluemoon Addition - End

	user.update_inv_hands() // Bluemoon Edit-Fix || Вынес, чтобы обновляло всегда.

	// BLUEMOON FIX - require_twohands предмет нельзя удерживать одной рукой:
	// при анвилде сбрасываем его на пол. Проверка is_holding нужна, чтобы не ломать
	// перенос предмета в другой слот (тогда unwield вызывается из on_equip/on_drop,
	// а предмет уже удалён из held_items другим кодом).
	if(require_twohands && user.is_holding(parent))
		user.dropItemToGround(parent, force=TRUE)

	// Show message if requested
	if(show_message)
		if(iscyborg(user))
			to_chat(user, "<span class='notice'>Вы освобождаете модуль.</span>")
		else if(require_twohands)
			to_chat(user, "<span class='notice'>Вы роняете [parent].</span>")
		else
			to_chat(user, "<span class='notice'>Теперь вы держите [parent] одной рукой.</span>")

	// Play sound if set
	if(unwieldsound)
		playsound(parent_item.loc, unwieldsound, 50, TRUE)

	// Remove the object in the offhand
	if(offhand_item)
		UnregisterSignal(offhand_item, list(COMSIG_ITEM_DROPPED, COMSIG_PARENT_QDELETING))
		if(!QDELETED(offhand_item))
			qdel(offhand_item)
	// Clear any old refrence to an item that should be gone now
	offhand_item = null

/**
 * on_attack triggers on attack with the parent item
 */
/datum/component/two_handed/proc/on_attack(obj/item/source, mob/living/target, mob/living/user)
	if(wielded && attacksound)
		var/obj/item/parent_item = parent
		playsound(parent_item.loc, attacksound, 50, TRUE)

/**
 * on_update_icon triggers on call to update parent items icon
 *
 * Updates the icon using icon_wielded if set
 */
/datum/component/two_handed/proc/on_update_icon(datum/source)
	if(icon_wielded && wielded)
		var/obj/item/parent_item = parent
		if(parent_item)
			parent_item.icon_state = icon_wielded
			return COMSIG_ATOM_NO_UPDATE_ICON_STATE

/**
 * on_moved Triggers on item moved
 */
/datum/component/two_handed/proc/on_moved(datum/source, mob/user, dir)
	unwield(user)

/**
 * on_equip Triggers when the parent item gets equipped to any slot
 * Unwields if the item was wielded (e.g. put into backpack while wielded)
 * Auto-wields if the item requires two hands and is equipped to hands
 */
/datum/component/two_handed/proc/on_equip(datum/source, mob/living/carbon/user, slot)
	SIGNAL_HANDLER
	if(wielded)
		unwield(user)
	// Auto-wield require_twohands items when picked up into hands
	if(require_twohands && !wielded && (slot & ITEM_SLOT_HANDS))
		wield(user)

/**
 * on_drop Triggers when the parent item or offhand item is dropped
 * Unwields if the item was wielded
 */
/datum/component/two_handed/proc/on_drop(datum/source, mob/living/carbon/user)
	SIGNAL_HANDLER
	if(wielded)
		unwield(user)

/**
 * on_swap_hands Triggers on swapping hands, blocks swap if the other hand is busy
 */
/datum/component/two_handed/proc/on_swap_hands(mob/user, obj/item/held_item)
	if(!held_item)
		return
	if(held_item == parent)
		return COMPONENT_BLOCK_SWAP

/**
 * on_sharpen Triggers on usage of a sharpening stone on the item
 */
/datum/component/two_handed/proc/on_sharpen(obj/item/item, amount, max_amount)
	if(!item)
		return COMPONENT_BLOCK_SHARPEN_BLOCKED
	if(sharpened_increase)
		return COMPONENT_BLOCK_SHARPEN_ALREADY
	var/wielded_val = 0
	if(force_multiplier)
		var/obj/item/parent_item = parent
		if(wielded)
			wielded_val = parent_item.force
		else
			wielded_val = parent_item.force * force_multiplier
	else
		wielded_val = force_wielded
	if(wielded_val > max_amount)
		return COMPONENT_BLOCK_SHARPEN_MAXED
	sharpened_increase = min(amount, (max_amount - wielded_val))
	return COMPONENT_BLOCK_SHARPEN_APPLIED

// За время вращения владелец может потерять двуручный хват, а голову могут пересадить.
/datum/component/two_handed/proc/spinning_blade_suicide(mob/living/carbon/user, start_message)
	var/obj/item/blade = parent
	if(!wielded || wield_user != user)
		user.visible_message(span_suicide("[user] бьёт себя рукоятью [blade]. Похоже, клинок так и не включился!"))
		return BRUTELOSS
	var/obj/item/bodypart/head/original = user.get_bodypart(BODY_ZONE_HEAD)
	user.visible_message(span_suicide(start_message))
	for(var/step_index in 1 to 24)
		if(QDELETED(user))
			return MANUAL_SUICIDE
		if(QDELETED(src) || QDELETED(blade) || !wielded || wield_user != user || !user.is_holding(blade))
			user.visible_message(span_suicide("[user] в панике начинает задыхаться!"))
			return OXYLOSS
		var/direction = pick(GLOB.alldirs)
		user.Move(get_step(user, direction), direction)
		if(QDELETED(user))
			return MANUAL_SUICIDE
		user.emote("spin")
		if(QDELETED(user))
			return MANUAL_SUICIDE
		if(step_index == 3 && original)
			if(QDELETED(original) || original.owner != user || user.get_bodypart(BODY_ZONE_HEAD) != original)
				return BRUTELOSS
			if(QDELETED(src) || QDELETED(blade) || !wielded || wield_user != user || !user.is_holding(blade))
				return OXYLOSS
			original.drop_limb()
			if(QDELETED(user))
				return MANUAL_SUICIDE
			if(user.stat == DEAD)
				return BRUTELOSS
		sleep(0.3 SECONDS)
	return BRUTELOSS

/datum/component/two_handed/proc/get_wielded(obj/item/source)
	SIGNAL_HANDLER

	if(wielded)
		return COMPONENT_IS_WIELDED
	else
		return 0


/**
 * The offhand dummy item for two handed items
 *
 */
/obj/item/offhand
	name = "offhand"
	icon_state = "offhand"
	w_class = WEIGHT_CLASS_HUGE
	item_flags = ABSTRACT | DROPDEL //BLUEMOON CHANGE взрыв мог выбить двуручник из рук и удалить его, а offhand оставался
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	var/wielded = FALSE // Off Hand tracking of wielded status

/obj/item/offhand/Destroy()
	wielded = FALSE
	return ..()

/obj/item/offhand/equipped(mob/user, slot)
	. = ..()
	if(wielded && !user.is_holding(src) && !QDELETED(src))
		qdel(src)
