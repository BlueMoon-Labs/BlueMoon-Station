/datum/species
	var/icon_accessories
	var/icon_back
	var/icon_belt
	var/icon_ears
	var/icon_eyes
	var/icon_feet
	var/icon_feet64
	var/icon_hands
	var/icon_head
	var/icon_mask
	var/icon_neck
	var/icon_suit
	var/icon_uniform

/// Видовой файл одежды слота, если в нём нарисована эта вещь; иначе null, и вещь рисуется обычным спрайтом.
/datum/species/proc/species_worn_icon(species_file, worn_state)
	if(species_file && icon_exists(species_file, worn_state))
		return species_file
	return null


/datum/species/althelp(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/martial_art/attacker_style)
	if(user == target && istype(user))
		if(HAS_TRAIT(user, TRAIT_FLOORED))
			to_chat(user, "<span class='warning'>You can't seem to force yourself up right now!</span>")
			return
	. = ..()
