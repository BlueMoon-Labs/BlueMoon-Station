// Bluemoon ADD: Vox quills from Paradise's vox_hair.dmi and Flareguy (CC BY-SA 3.0).
// Import only styles that don't repeat the existing Vox and Primalis choices.
/datum/sprite_accessory/hair/vox_sprite_pack
	icon = 'modular_bluemoon/icons/mob/vox_hair_pack.dmi'
	recommended_species = list(SPECIES_VOX)

/datum/sprite_accessory/hair/vox_sprite_pack/bushy
	name = "Vox Bushy Quills"
	icon_state = "hair_vox_pack_bushy"

/datum/sprite_accessory/hair/vox_sprite_pack/flowing
	name = "Vox Flowing Quills"
	icon_state = "hair_vox_pack_flowing"

/datum/sprite_accessory/hair/vox_sprite_pack/hawk
	name = "Vox Swept Hawk"
	icon_state = "hair_vox_pack_hawk"

/datum/sprite_accessory/hair/vox_sprite_pack/hedgehog
	name = "Vox Hedgehog Quills"
	icon_state = "hair_vox_pack_hedgehog"

/datum/sprite_accessory/hair/vox_sprite_pack/long_braid
	name = "Vox Long Braid"
	icon_state = "hair_vox_pack_long_braid"

/datum/sprite_accessory/hair/vox_sprite_pack/mad_scientist
	name = "Vox Mad Scientist Quills"
	icon_state = "hair_vox_pack_mad_scientist"

/datum/sprite_accessory/hair/vox_sprite_pack/short_braid
	name = "Vox Short Braid"
	icon_state = "hair_vox_pack_short_braid"

/datum/sprite_accessory/hair/vox_sprite_pack/slick
	name = "Vox Slick Quills"
	icon_state = "hair_vox_pack_slick"

/datum/sprite_accessory/hair/vox_sprite_pack/spotted
	name = "Vox Spotted Quills"
	icon_state = "hair_vox_pack_spotty"

/datum/sprite_accessory/hair/vox_sprite_pack/wise_braids
	name = "Vox Wise Braids"
	icon_state = "hair_vox_pack_wise_braid"

// Bluemoon ADD: Tails from vgstation13, adapted by Bhijn, Errant and Flareguy (CC BY-SA 3.0).
// South is redrawn behind the legs; north uses the front overlay. Each style keeps its own six-frame wag.
/datum/sprite_accessory/tails/mam_tails/vox/sprite_pack
	name = null
	icon_state = null
	icon = 'modular_bluemoon/icons/mob/vox_tails_pack.dmi'
	gender_specific = FALSE
	color_src = MUTCOLORS
	do_colouration = TRUE

/datum/sprite_accessory/tails/mam_tails/vox/sprite_pack/curled
	name = "Vox Curled Tail"
	icon_state = "curled"

/datum/sprite_accessory/tails/mam_tails/vox/sprite_pack/broad
	name = "Vox Broad Tail"
	icon_state = "broad"

/datum/sprite_accessory/tails/mam_tails/vox/sprite_pack/short_tail
	name = "Vox Short Tail"
	icon_state = "short"

/datum/sprite_accessory/tails/mam_tails/vox/sprite_pack/docked
	name = "Vox Docked Tail"
	icon_state = "docked"

/datum/sprite_accessory/tails/mam_tails/vox/sprite_pack/spiked
	name = "Vox Spiked Tail"
	icon_state = "spiked"

/datum/sprite_accessory/tails/mam_tails/vox/sprite_pack/split
	name = "Vox Split Tail"
	icon_state = "split"

/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/sprite_pack
	name = null
	icon_state = null
	icon = 'modular_bluemoon/icons/mob/vox_tails_pack.dmi'
	color_src = MUTCOLORS
	do_colouration = TRUE

/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/sprite_pack/curled
	name = "Vox Curled Tail"
	icon_state = "curled"

/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/sprite_pack/broad
	name = "Vox Broad Tail"
	icon_state = "broad"

/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/sprite_pack/short_tail
	name = "Vox Short Tail"
	icon_state = "short"

/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/sprite_pack/docked
	name = "Vox Docked Tail"
	icon_state = "docked"

/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/sprite_pack/spiked
	name = "Vox Spiked Tail"
	icon_state = "spiked"

/datum/sprite_accessory/tails_animated/mam_tails_animated/vox/sprite_pack/split
	name = "Vox Split Tail"
	icon_state = "split"

// Bluemoon ADD: Impstation markings by Carousel (CC BY-SA 3.0), fitted to all three Vox models.
// Each gradient is one marking with separately tintable channels, not several menu entries.
/datum/sprite_accessory/mam_body_markings/vox/sprite_pack
	icon = 'modular_bluemoon/icons/mob/body_markings/vox_pack.dmi'
	recommended_species = list(SPECIES_VOX)

/datum/sprite_accessory/mam_body_markings/vox/sprite_pack/arm_stripes
	name = "Vox - Arm Stripes"
	icon_state = "arm_stripes"
	covered_limbs = list("Left Arm" = MATRIX_RED, "Right Arm" = MATRIX_RED)

/datum/sprite_accessory/mam_body_markings/vox/sprite_pack/arm_inlays
	name = "Vox - Arm Inlays"
	icon_state = "arm_inlays"
	covered_limbs = list("Left Arm" = MATRIX_RED, "Right Arm" = MATRIX_RED)

/datum/sprite_accessory/mam_body_markings/vox/sprite_pack/hand_gradient
	name = "Vox - Hand Gradient"
	icon_state = "hand_gradient"
	covered_limbs = list("Left Arm" = MATRIX_ALL, "Right Arm" = MATRIX_ALL)

/datum/sprite_accessory/mam_body_markings/vox/sprite_pack/leg_stripes
	name = "Vox - Leg Stripes"
	icon_state = "leg_stripes"
	covered_limbs = list("Left Leg" = MATRIX_RED, "Right Leg" = MATRIX_RED)

/datum/sprite_accessory/mam_body_markings/vox/sprite_pack/foot_gradient
	name = "Vox - Foot Gradient"
	icon_state = "foot_gradient"
	covered_limbs = list("Left Leg" = MATRIX_RED_GREEN, "Right Leg" = MATRIX_RED_GREEN)

/datum/sprite_accessory/mam_body_markings/vox/sprite_pack/cheeks
	name = "Vox - Cheeks"
	icon_state = "cheeks"
	covered_limbs = list("Head" = MATRIX_RED)

/datum/sprite_accessory/mam_body_markings/vox/sprite_pack/face_gradient
	name = "Vox - Face Gradient"
	icon_state = "face_gradient"
	covered_limbs = list("Head" = MATRIX_ALL)

/datum/sprite_accessory/mam_body_markings/vox/sprite_pack/beak_two_tone
	name = "Vox - Two-Tone Beak"
	icon_state = "beak_two_tone"
	covered_limbs = list("Head" = MATRIX_RED_GREEN)

/datum/sprite_accessory/mam_body_markings/vox/sprite_pack/chest_plumage
	name = "Vox - Chest Plumage"
	icon_state = "chest_plumage"
	covered_limbs = list("Chest" = MATRIX_RED)

/datum/sprite_accessory/mam_body_markings/vox/sprite_pack/belly_patch
	name = "Vox - Belly Patch"
	icon_state = "belly_patch"
	covered_limbs = list("Chest" = MATRIX_RED)
