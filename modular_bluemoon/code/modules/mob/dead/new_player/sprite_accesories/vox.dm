/datum/sprite_accessory/mam_body_markings/vox
	icon = 'modular_bluemoon/icons/mob/body_markings/vox.dmi'
	recommended_species = "vox" // исключительно стаф ковача

/datum/sprite_accessory/mam_body_markings/vox/vox
	name = "Partial - Vox Talon"
	icon_state = "vox"
	covered_limbs = list("Chest" =  MATRIX_RED, "Left Arm" =  MATRIX_RED, "Right Arm" =  MATRIX_RED, "Left Leg" = MATRIX_RED, "Right Leg" = MATRIX_RED)

/datum/sprite_accessory/mam_body_markings/vox/hands
	name = "Partial - Vox Talon (Hands)"
	icon_state = "vox_hands"
	covered_limbs = list("Left Arm" =  MATRIX_RED, "Right Arm" =  MATRIX_RED)

/datum/sprite_accessory/mam_body_markings/vox/tiger
	name = "Partial - Vox Tiger Tattoo"
	icon_state = "voxtiger"
	covered_limbs = list("Chest" =  MATRIX_RED, "Left Arm" =  MATRIX_RED, "Right Arm" =  MATRIX_RED, "Left Leg" = MATRIX_RED, "Right Leg" = MATRIX_RED)

/datum/sprite_accessory/mam_body_markings/vox/hive
	name = "Partial - Vox Hive Tattoo"
	icon_state = "voxhive"
	covered_limbs = list("Chest" =  MATRIX_RED)

/datum/sprite_accessory/mam_body_markings/vox/nightling
	name = "Partial - Vox Nightling Tattoo"
	icon_state = "voxnightling"
	covered_limbs = list("Chest" =  MATRIX_RED, "Left Arm" =  MATRIX_RED, "Right Arm" =  MATRIX_RED)

/datum/sprite_accessory/mam_body_markings/vox/heart
	name = "Partial - Vox Heart Tattoo"
	icon_state = "voxheart"
	covered_limbs = list("Right Arm" =  MATRIX_RED)

// Bluemoon ADD: Standing profiles are extracted from the BlueMoon torso. South is
// adapted from Bubber's classic Vox tail; north and wag use Paradise RU via Scrubby (CC BY-SA 3.0).
/datum/sprite_accessory/tails/mam_tails/vox
	name = "Vox"
	icon_state = "vox_tail"
	icon = 'modular_bluemoon/icons/mob/vox_tail.dmi'
	gender_specific = TRUE
	color_src = MUTCOLORS // Bluemoon EDIT: Grayscale tail follows the scale dye (or the advanced per-tail color).
	do_colouration = TRUE
	recommended_species = list(SPECIES_VOX)
	relevant_layers = list(BODY_BEHIND_LAYER, BODY_FRONT_LAYER) // Bluemoon EDIT: Show the resting tail above the body when facing north.

/datum/sprite_accessory/tails_animated/mam_tails_animated/vox
	name = "Vox"
	icon_state = "vox_tail"
	icon = 'modular_bluemoon/icons/mob/vox_tail.dmi'
	color_src = MUTCOLORS // Bluemoon EDIT: Animated tail is tinted with the same color as the resting one.
	do_colouration = TRUE
	recommended_species = list(SPECIES_VOX)

// Bluemoon ADD: Bubber/Skyrat's classic tail and wag cycle, and five Better Vox
// Primalis tails (TauCeti, modified by CandleJaxx), from Scrubby (CC BY-SA 3.0).
// Primalis gets its own cycle so the longer outline and forked tip do not change when it wags.
/datum/sprite_accessory/tails/mam_tails/vox/bubber
	name = "Vox (Bubber)"
	icon_state = "bubber_vox"
	icon = 'modular_bluemoon/icons/mob/vox_tails_bubber.dmi'
	gender_specific = FALSE
	color_src = MUTCOLORS // Bluemoon EDIT: The classic Bubber sheet is grayscale and follows the scale dye.
	do_colouration = TRUE
	relevant_layers = list(BODY_BEHIND_LAYER, BODY_FRONT_LAYER)

/datum/sprite_accessory/tails/mam_tails/vox/bubber/primalis
	name = "Vox Primalis Tail"
	icon_state = "primalis"
	color_src = NONE // Bluemoon ADD: Primalis variants keep their baked palettes.

/datum/sprite_accessory/tails/mam_tails/vox/bubber/primalis/albino
	name = "Vox Primalis Albino Tail"
	icon_state = "primalis_albino"

/datum/sprite_accessory/tails/mam_tails/vox/bubber/primalis/brown
	name = "Vox Primalis Brown Tail"
	icon_state = "primalis_brown"

/datum/sprite_accessory/tails/mam_tails/vox/bubber/primalis/darkteal
	name = "Vox Primalis Darkteal Tail"
	icon_state = "primalis_darkteal"

/datum/sprite_accessory/tails/mam_tails/vox/bubber/primalis/yellow
	name = "Vox Primalis Yellow Tail"
	icon_state = "primalis_yellow"

/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/bubber
	name = "Vox (Bubber)"
	icon_state = "bubber_vox"
	icon = 'modular_bluemoon/icons/mob/vox_tails_bubber.dmi'
	color_src = MUTCOLORS // Bluemoon EDIT: Matches the resting Bubber tail.
	do_colouration = TRUE

/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/bubber/primalis
	name = "Vox Primalis Tail"
	icon_state = "primalis"
	color_src = NONE // Bluemoon ADD: Primalis variants keep their baked palettes.

/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/bubber/primalis/albino
	name = "Vox Primalis Albino Tail"
	icon_state = "primalis_albino"

/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/bubber/primalis/brown
	name = "Vox Primalis Brown Tail"
	icon_state = "primalis_brown"

/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/bubber/primalis/darkteal
	name = "Vox Primalis Darkteal Tail"
	icon_state = "primalis_darkteal"

/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/bubber/primalis/yellow
	name = "Vox Primalis Yellow Tail"
	icon_state = "primalis_yellow"

/// Keep a selected Vox variant; older characters and unsupported styles use the original tail.
/proc/resolve_vox_tail_style(style) // Bluemoon ADD
	if(istext(style) && istype(GLOB.mam_tails_list[style], /datum/sprite_accessory/tails/mam_tails/vox))
		return style
	return "Vox"

// Bluemoon ADD: Vox facial hair sprites (CC BY-SA 3.0).
// Beards, mustache and neck quills: Paradise RU via Scrubby, lightened for multiplicative tinting.
// Mane: Bubber's Skyrat Vox facial hair via Scrubby. Small mane and tuft: Flareguy (vox_facial_hair.rsi).
/datum/sprite_accessory/facial_hair/vox
	icon = 'modular_bluemoon/icons/mob/vox_facial_hair.dmi'
	gender = NEUTER
	required_species = SPECIES_VOX

/datum/sprite_accessory/facial_hair/vox/colonel
	name = "Vox Colonel Beard"
	icon_state = "facial_vox_colonel"

/datum/sprite_accessory/facial_hair/vox/long_mustache
	name = "Vox Long Mustache"
	icon_state = "facial_vox_fu"

/datum/sprite_accessory/facial_hair/vox/neck_quills
	name = "Vox Neck Quills"
	icon_state = "facial_vox_neck"

/datum/sprite_accessory/facial_hair/vox/quill_beard
	name = "Vox Quill Beard"
	icon_state = "facial_vox_beard"

/datum/sprite_accessory/facial_hair/vox/mane
	name = "Vox Mane"
	icon_state = "facial_vox_mane"

/datum/sprite_accessory/facial_hair/vox/small_mane
	name = "Vox Small Mane"
	icon_state = "facial_vox_manesmall"

/datum/sprite_accessory/facial_hair/vox/tuft
	name = "Vox Tuft"
	icon_state = "facial_vox_tuft"

