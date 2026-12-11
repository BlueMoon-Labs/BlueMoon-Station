// Function for updating back sprites
/mob/living/carbon/human/update_inv_back()
	. = ..()
	
	var/obj/item/clothing/neck_cloak = wear_neck
	var/obj/item/clothing/suit_cloak = wear_suit
	// Either worn cloak and the implant can conceal backwear independently.
	if(HAS_TRAIT(src, TRAIT_HIDE_BACKPACK) || (istype(neck_cloak) && neck_cloak.can_conceal && neck_cloak.conceal_back) || (istype(suit_cloak) && suit_cloak.can_conceal && suit_cloak.conceal_back))
		// Define back overlays
		var/mutable_appearance/back_overlay = overlays_standing[BACK_LAYER]
		
		// Check for existing overlay
		if(back_overlay)
			// Remove overlays
			remove_overlay(BACK_LAYER)

// Refresh concealment after equipping, removing, or replacing neckwear.
/mob/living/carbon/human/update_inv_neck()
	. = ..()
	update_inv_back()
	update_mutant_bodyparts()
