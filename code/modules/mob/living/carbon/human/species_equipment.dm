/datum/species/proc/give_important_for_life(mob/living/carbon/human/body)
	if(is_active_on(body) && ispath(outfit_important_for_life, /datum/outfit))
		return body.equipOutfit(outfit_important_for_life)
	return FALSE

/datum/species/proc/auto_equip(mob/living/carbon/human/H)
	// handles the equipping of species-specific gear
	return

/datum/species/proc/can_equip(obj/item/I, slot, disable_warning, mob/living/carbon/human/H, bypass_equip_delay_self = FALSE, clothing_check = FALSE, list/return_warning)
	if(istype(I, /obj/item/radio/headset) && (slot in list(ITEM_SLOT_EARS_LEFT, ITEM_SLOT_EARS_RIGHT)) && !H.equipping_outfit && (isrobotic(H) || (SEND_SIGNAL(H, COMSIG_CARBON_RADIO_CAPABILITIES) & COMPONENT_RADIO_INSTALLED)))
		if(return_warning)
			return_warning[1] = span_warning("Синтетики используют встроенную радиосистему, гарнитура им не нужна.")
		return FALSE

	if(slot in no_equip)
		if(!I.species_exception || !is_type_in_list(src, I.species_exception))
			return FALSE

	if(clothing_check && (slot in H.check_obscured_slots()))
		if(return_warning)
			return_warning[1] = "<span class='warning'>You are unable to equip that with your current garments in the way!</span>"
		return FALSE

	var/num_arms = H.get_num_arms(FALSE)
	var/num_legs = H.get_num_legs(FALSE)

	switch(slot)
		if(ITEM_SLOT_HANDS)
			if(H.get_empty_held_indexes())
				return TRUE
			return FALSE
		if(ITEM_SLOT_MASK)
			if(H.wear_mask)
				return FALSE
			if(!(I.slot_flags & ITEM_SLOT_MASK))
				return FALSE
			if(!H.get_bodypart(BODY_ZONE_HEAD))
				return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		if(ITEM_SLOT_NECK)
			if(H.wear_neck)
				return FALSE
			if( !(I.slot_flags & ITEM_SLOT_NECK) )
				return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		if(ITEM_SLOT_BACK)
			if(H.back)
				return FALSE
			if( !(I.slot_flags & ITEM_SLOT_BACK) )
				return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		if(ITEM_SLOT_OCLOTHING)
			if(H.wear_suit)
				return FALSE
			if( !(I.slot_flags & ITEM_SLOT_OCLOTHING) )
				return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		if(ITEM_SLOT_GLOVES)
			if(H.gloves)
				return FALSE
			if( !(I.slot_flags & ITEM_SLOT_GLOVES) )
				return FALSE
			if(num_arms < 2)
				return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		// Sandstorm edit
		if(ITEM_SLOT_WRISTS)
			if(H.wrists)
				return FALSE
			if( !(I.slot_flags & ITEM_SLOT_WRISTS) )
				return FALSE
			if(num_arms < 2)
				return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		//
		if(ITEM_SLOT_FEET)
			if(HAS_TRAIT(H, TRAIT_NAGA_ANATOMY))
				return FALSE
			if(H.shoes)
				return FALSE
			if( !(I.slot_flags & ITEM_SLOT_FEET) )
				return FALSE
			if(num_legs < 2)
				return FALSE
			if(DIGITIGRADE in species_traits)
				if(!is_species(H, /datum/species/lizard/ashwalker))
					H.update_inv_shoes()
				else
					return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		if(ITEM_SLOT_BELT)
			if(H.belt)
				return FALSE
			if(!(I.item_flags & NO_UNIFORM_REQUIRED))
				var/obj/item/bodypart/O = H.get_bodypart(BODY_ZONE_CHEST)
				if(!H.w_uniform && !nojumpsuit && (!O || !O.is_robotic_limb()))
					if(return_warning)
						return_warning[1] = "<span class='warning'>You need a jumpsuit before you can attach this [I.name]!</span>"
					return FALSE
			if(!(I.slot_flags & ITEM_SLOT_BELT))
				return
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		if(ITEM_SLOT_EYES)
			if(H.glasses)
				return FALSE
			if(!(I.slot_flags & ITEM_SLOT_EYES))
				return FALSE
			if(!H.get_bodypart(BODY_ZONE_HEAD))
				return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		if(ITEM_SLOT_HEAD)
			if(H.head)
				return FALSE
			if(!(I.slot_flags & ITEM_SLOT_HEAD))
				return FALSE
			if(!H.get_bodypart(BODY_ZONE_HEAD))
				return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		if(ITEM_SLOT_EARS_LEFT) // Sandstorm edit
			if(H.ears)
				return FALSE
			if(!(I.slot_flags & ITEM_SLOT_EARS))
				return FALSE
			if(!H.get_bodypart(BODY_ZONE_HEAD))
				return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		// Sandstorm edit
		if(ITEM_SLOT_EARS_RIGHT)
			if(H.ears_extra)
				return FALSE
			if(!(I.slot_flags & ITEM_SLOT_EARS))
				return FALSE
			if(!H.get_bodypart(BODY_ZONE_HEAD))
				return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		if(ITEM_SLOT_UNDERWEAR)
			if(H.w_underwear)
				return FALSE
			if( !(I.slot_flags & ITEM_SLOT_UNDERWEAR) )
				return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		if(ITEM_SLOT_SOCKS)
			if(HAS_TRAIT(H, TRAIT_NAGA_ANATOMY))
				return FALSE
			if(H.w_socks)
				return FALSE
			if( !(I.slot_flags & ITEM_SLOT_SOCKS) )
				return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		if(ITEM_SLOT_SHIRT)
			if(H.w_shirt)
				return FALSE
			if( !(I.slot_flags & ITEM_SLOT_SHIRT) )
				return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		if(ITEM_SLOT_TOP)
			if(H.w_top)
				return FALSE
			if(!(I.slot_flags & ITEM_SLOT_TOP))
				return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		//
		if(ITEM_SLOT_ICLOTHING)
			if(H.w_uniform)
				return FALSE
			if( !(I.slot_flags & ITEM_SLOT_ICLOTHING) )
				return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		if(ITEM_SLOT_ID)
			if(H.wear_id)
				return FALSE
			if(!(I.item_flags & NO_UNIFORM_REQUIRED))
				var/obj/item/bodypart/O = H.get_bodypart(BODY_ZONE_CHEST)
				if(!H.w_uniform && !nojumpsuit && (!O || !O.is_robotic_limb()))
					if(return_warning)
						return_warning[1] = "<span class='warning'>You need a jumpsuit before you can attach this [I.name]!</span>"
					return FALSE
			if( !(I.slot_flags & ITEM_SLOT_ID) )
				return FALSE
			return equip_delay_self_check(I, H, bypass_equip_delay_self)
		if(ITEM_SLOT_LPOCKET)
			if(HAS_TRAIT(I, TRAIT_NODROP)) //Pockets aren't visible, so you can't move TRAIT_NODROP items into them.
				return FALSE
			if(H.l_store)
				return FALSE

			var/obj/item/bodypart/O = H.get_bodypart(BODY_ZONE_L_LEG)

			if(!H.w_uniform && !nojumpsuit && (!O || !O.is_robotic_limb()))
				if(return_warning)
					return_warning[1] = "<span class='warning'>You need a jumpsuit before you can attach this [I.name]!</span>"
				return FALSE
			if( I.w_class <= WEIGHT_CLASS_SMALL || (I.slot_flags & ITEM_SLOT_POCKETS) )
				return TRUE
		if(ITEM_SLOT_RPOCKET)
			if(HAS_TRAIT(I, TRAIT_NODROP))
				return FALSE
			if(H.r_store)
				return FALSE

			var/obj/item/bodypart/O = H.get_bodypart(BODY_ZONE_R_LEG)

			if(!H.w_uniform && !nojumpsuit && (!O || !O.is_robotic_limb()))
				if(return_warning)
					return_warning[1] = "<span class='warning'>You need a jumpsuit before you can attach this [I.name]!</span>"
				return FALSE
			if( I.w_class <= WEIGHT_CLASS_SMALL || (I.slot_flags & ITEM_SLOT_POCKETS) )
				return TRUE
			return FALSE
		if(ITEM_SLOT_SUITSTORE)
			if(HAS_TRAIT(I, TRAIT_NODROP))
				return FALSE
			if(H.s_store)
				return FALSE
			if(!H.wear_suit)
				if(return_warning)
					return_warning[1] = "<span class='warning'>You need a suit before you can attach this [I.name]!</span>"
				return FALSE
			if(!H.wear_suit.allowed)
				if(return_warning)
					return_warning[1] = "You somehow have a suit with no defined allowed items for suit storage, stop that."
				return FALSE
			if(I.w_class > WEIGHT_CLASS_BULKY && !(I.slot_flags & ITEM_SLOT_SUITSTORE))
				if(return_warning)
					return_warning[1] = "The [I.name] is too big to attach."
				return FALSE
			if( istype(I, /obj/item/modular_computer/pda) || istype(I, /obj/item/pen) || is_type_in_list(I, H.wear_suit.allowed) )
				return TRUE
			return FALSE
		if(ITEM_SLOT_HANDCUFFED)
			if(H.handcuffed)
				return FALSE
			if(!istype(I, /obj/item/restraints/handcuffs))
				return FALSE
			if(num_arms < 2)
				return FALSE
			return TRUE
		if(ITEM_SLOT_LEGCUFFED)
			if(H.legcuffed)
				return FALSE
			if(!istype(I, /obj/item/restraints/legcuffs))
				return FALSE
			var/obj/item/restraints/legcuffs/restraint = I
			if(!restraint.can_apply_to_legs(H))
				return FALSE
			if(num_legs < 2 && !HAS_TRAIT(H, TRAIT_NAGA_ANATOMY))
				return FALSE
			return TRUE
		if(ITEM_SLOT_BACKPACK)
			if(H.back)
				if(SEND_SIGNAL(H.back, COMSIG_TRY_STORAGE_CAN_INSERT, I, H, TRUE))
					return TRUE
			return FALSE
		if(ITEM_SLOT_ACCESSORY)
			if(istype(I, /obj/item/clothing/accessory/ring))
				if(istype(H.gloves))
					var/obj/item/clothing/gloves/attaching_target = H.gloves
					if(length(attaching_target.accessories_attached) > attaching_target.max_accessories)
						if(return_warning)
							return_warning[1] = "\The [attaching_target] is at maximum capacity!"
						return FALSE
					if(attaching_target.dummy_thick)
						if(return_warning)
							return_warning[1] = "\The [attaching_target] are too bulky and cannot have accessories attached to it!"
						return FALSE
					else
						return TRUE
				else if(return_warning)
					return_warning[1] = "\The [H.w_uniform] cannot have any attachments."
				return FALSE
			else
				if(istype(H.w_uniform, /obj/item/clothing/under))
					var/obj/item/clothing/under/attaching_target = H.w_uniform
					if(length(attaching_target.accessories_attached) > attaching_target.max_accessories)
						if(return_warning)
							return_warning[1] = "\The [attaching_target] is at maximum capacity!"
						return FALSE
					if(attaching_target.dummy_thick)
						if(return_warning)
							return_warning[1] = "\The [attaching_target] is too bulky and cannot have accessories attached to it!"
						return FALSE
					else
						return TRUE
				else if(return_warning)
					return_warning[1] = "\The [H.w_uniform] cannot have any attachments."
				return FALSE
	return FALSE //Unsupported slot

/datum/species/proc/equip_delay_self_check(obj/item/I, mob/living/carbon/human/H, bypass_equip_delay_self)
	if(!I.equip_delay_self || bypass_equip_delay_self)
		return TRUE
	H.visible_message("<span class='notice'>[H] одевается в [I]...</span>", "<span class='notice'>Ты натягиваешь [I]...</span>")
	return do_after(H, I.equip_delay_self, target = H)

/datum/species/proc/before_equip_job(datum/job/J, mob/living/carbon/human/H, visualsOnly = FALSE)
	return

/datum/species/proc/after_equip_job(datum/job/J, mob/living/carbon/human/H, visualsOnly = FALSE)
	H.update_mutant_bodyparts()
