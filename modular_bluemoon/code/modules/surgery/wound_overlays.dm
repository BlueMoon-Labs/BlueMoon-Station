/mob/living/carbon/proc/hidden_injury_parts()
	. = arms_bound_behind_back ? ARMS : NONE
	if(dna?.species?.mutant_bodyparts?["taur"])
		var/datum/sprite_accessory/taur/taur = GLOB.taur_list[dna.features["taur"]]
		if(taur?.hide_legs)
			. |= LEGS

/// Перекрашиваем красную составляющую (R - G), сохраняя светлые блики и тени.
/proc/wound_color_matrix(blood_color)
	if(!blood_color || blood_color == BLOOD_COLOR_HUMAN)
		return
	var/list/channels = ReadRGB(blood_color)
	if(!channels)
		return
	var/red = channels[1] / 255
	var/green = channels[2] / 255
	var/blue = channels[3] / 255
	return rgb_construct_color_matrix(red, green, blue, 1 - red, 1 - green, -blue, 0, 0, 1, 0, 0, 0)

/datum/wound
	var/trauma_state
	var/overlay_priority = NONE

/datum/wound/pierce
	trauma_state = "pierce"
	overlay_priority = 1

// У глаза собственный направленный оверлей кровотечения.
/datum/wound/pierce/severe/eye
	trauma_state = null
	overlay_priority = NONE

/datum/wound/slash
	trauma_state = "slash"
	overlay_priority = 2

/datum/wound/blunt/critical
	trauma_state = "fracture"
	overlay_priority = 3

/obj/item/bodypart
	/// Особые травмы остаются видимыми даже после снятия обычного урона.
	var/trauma_state
	var/wound_burn_stage = NONE

/obj/item/bodypart/proc/add_damage_images(list/images, blood_tint, direction = 0)
	var/prefix = "[dmg_overlay_type]_[body_zone]"
	var/burn = max(burnstate, wound_burn_stage)
	if(burn)
		images += image('icons/mob/dam_mob.dmi', "[prefix]_0[burn]", -DAMAGE_LAYER, direction)

	var/detail = trauma_state
	if(!detail && brutestate)
		detail = "[brutestate]0"
	if(!detail)
		return
	var/image/injury = image('icons/mob/dam_mob.dmi', "[prefix]_[detail]", -DAMAGE_LAYER, direction)
	if(blood_tint && dmg_overlay_type != "robotic" && dmg_overlay_type != "synth")
		injury.color = blood_tint
	images += injury
