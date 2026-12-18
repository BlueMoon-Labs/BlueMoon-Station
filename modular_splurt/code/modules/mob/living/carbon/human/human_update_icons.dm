// Function for updating back sprites
/mob/living/carbon/human/update_inv_back()
	. = ..()
	
	// Backwear concealment is controlled by the implant's standalone action.
	if(HAS_TRAIT(src, TRAIT_HIDE_BACKPACK))
		// Define back overlays
		var/mutable_appearance/back_overlay = overlays_standing[BACK_LAYER]
		
		// Check for existing overlay
		if(back_overlay)
			// Remove overlays
			remove_overlay(BACK_LAYER)

// Refresh concealment after equipping, removing, or replacing neckwear.
/mob/living/carbon/human/update_inv_neck()
	. = ..()
	update_mutant_bodyparts()
