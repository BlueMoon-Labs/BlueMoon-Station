/datum/sprite_accessory/horns/cow
	name = "Cow horns"
	icon = 'modular_bluemoon/icons/mob/mutant_bodyparts.dmi'
	icon_state = "hollyhorns"

/datum/sprite_accessory/horns/spiked
	name = "Spiked horns"
	icon = 'modular_bluemoon/icons/mob/mutant_bodyparts.dmi'
	icon_state = "spikehorns"

/datum/sprite_accessory/horns/layered_swept
	name = "Swept (Double)"
	icon = 'modular_bluemoon/icons/mob/horns.dmi'
	icon_state = "layeredswept"
	color_src = MATRIXED
	matrixed_sections = MATRIX_ALL
	use_advanced_matrix_palette = TRUE
	advanced_matrix_palette_defaults = list("primary" = "9BA9B5", "secondary" = "55616C", "tertiary" = "D7E4EC")
	do_colouration = TRUE
	recommended_species = list(SPECIES_LIZARD)
