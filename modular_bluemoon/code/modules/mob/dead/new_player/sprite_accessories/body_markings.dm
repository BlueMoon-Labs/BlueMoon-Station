/datum/sprite_accessory/insect_fluff/neckfluff
	icon = 'modular_bluemoon/icons/mob/wings.dmi'
	icon_state = "neckfluff"

/datum/sprite_accessory/insect_fluff/neckfluff/mutcolors
	name = "Neckfluff (Primary)"
	color_src = MUTCOLORS

/datum/sprite_accessory/insect_fluff/neckfluff/mutcolors2
	name = "Neckfluff (Secondary)"
	color_src = MUTCOLORS2

/datum/sprite_accessory/insect_fluff/neckfluff/mutcolors3
	name = "Neckfluff (Tertiary)"
	color_src = MUTCOLORS3

/datum/sprite_accessory/insect_fluff/neckfluff/hair
	name = "Neckfluff (Hair)"
	color_src = HAIR

/datum/sprite_accessory/insect_fluff/acradors_neckfluff
	name = "Neckfluff (Acradors 1)"
	icon_state = "neckfluff_acradors_1"
	icon = 'modular_bluemoon/icons/mob/body_markings/large-icons/acradors_neck.dmi'
	color_src = MATRIXED
	matrixed_sections = MATRIX_RED
	relevant_layers = list(BODY_FRONT_LAYER)

/datum/sprite_accessory/insect_fluff/acradors_neckfluff/second
	name = "Neckfluff (Acradors 2)"
	icon_state = "neckfluff_acradors_2"

/datum/sprite_accessory/insect_fluff/acradors_neckfluff/third
	name = "Neckfluff (Acradors 3)"
	icon_state = "neckfluff_acradors_3"

/datum/sprite_accessory/insect_fluff/acradors_neckfluff/fourth
	name = "Neckfluff (Acradors 4)"
	icon_state = "neckfluff_acradors_4"

/datum/sprite_accessory/insect_fluff/acradors_neckfluff/fifth
	name = "Neckfluff (Acradors 5)"
	icon_state = "neckfluff_acradors_5"

/datum/sprite_accessory/insect_fluff/acradors_neckfluff/sixth
	name = "Neckfluff (Acradors 6)"
	icon_state = "neckfluff_acradors_6"

/datum/sprite_accessory/mam_body_markings/splotches
	name = "Splotches"
	icon_state = "splotches"
	icon = 'modular_bluemoon/icons/mob/body_markings/splotches.dmi'
	covered_limbs = list("Head" = MATRIX_RED, "Chest" = MATRIX_RED, "Left Leg" = MATRIX_RED, "Right Leg" = MATRIX_RED, "Left Arm" = MATRIX_RED, "Right Arm" = MATRIX_RED)

/datum/sprite_accessory/mam_body_markings/splotches/swap
	name = "Splotches Swap"
	icon_state = "splotcheswap"
	covered_limbs = list("Head" = MATRIX_RED)

/datum/sprite_accessory/mam_body_markings/frostscale
	name = "Frostyscale"
	icon = 'modular_bluemoon/icons/mob/body_markings/frostscale.dmi'
	icon_state = "frostscale"
	color_src = MATRIXED
	matrixed_sections = MATRIX_ALL
	covered_limbs = list("Head" = MATRIX_ALL, "Chest" = MATRIX_ALL, "Left Leg" = MATRIX_ALL, "Right Leg" = MATRIX_ALL, "Left Arm" = MATRIX_ALL, "Right Arm" = MATRIX_ALL)
	recommended_species = list(SPECIES_LIZARD)
