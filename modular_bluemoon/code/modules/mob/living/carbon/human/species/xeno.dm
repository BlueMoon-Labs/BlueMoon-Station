/datum/species/xeno
	exotic_blood_color = BLOOD_COLOR_XENO
	typing_indicator_state = /obj/effect/overlay/typing_indicator/additional/alien
	eye_type = ""
	nojumpsuit = TRUE
	ass_image = 'icons/ass/assalien.png'

	burnmod = 1.3 // Лазер наносит 26 урона вместо 20
	heatmod = 1.3 // Горячая атмосфера в 1.3 раз опаснее, как и поджёг
	siemens_coeff = 1.3 // Урон от электризации шлюзов, молний и иного в 1.3 сильнее
	punchdamagelow = 5
	punchstunthreshold = 10 // Роняют на пол с шансом 20%
	disarm_bonus = 12 // Обычные толчки такие же эффективные, как и пуш в стену (только не роняют), т.к. иначе, для ксеносов имеет смысл только хармить, потому что там можно эффективнее валить на пол
	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes/night_vision/hybrids),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue),
				ORGAN_SLOT_RESIN_SPINNER = new /datum/organ_socket/organ(/obj/item/organ/alien/resinspinner/hybrids, regenerates = FALSE),
			),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart),
			ORGAN_SLOT_LUNGS = new /datum/organ_socket/organ(/obj/item/organ/lungs),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach),
			BODY_ZONE_PRECISE_GROIN = list(
				ORGAN_SLOT_APPENDIX = new /datum/organ_socket/organ(/obj/item/organ/appendix),
			),
		),
	)


/obj/item/organ/alien/resinspinner/hybrids
	name = "hybrids resin spinner"
	resin_capabilities = XENO_SPIN_RESIN | XENO_USE_NEST
	alien_powers = list(/obj/effect/proc_holder/alien/resin/hybrids)

/obj/item/organ/eyes/night_vision/hybrids
	name = "heat-seeking eyes"
	desc = "These eyes seem to have incredible sensitivity to bright light, offset by basic night vision. It seems they are rudimentary and their owner actually uses other senses to examine the world."
	see_in_dark = 8
	flash_protect = -3

/obj/effect/proc_holder/alien/resin/hybrids // Ослабленная версия
	desc = "Secrete tough malleable resin. Takes time to build and all structures are weak, but hey, it's free!"
	plasma_cost = 0
	structures = list(
		"resin wall" = /obj/structure/alien/resin/wall/weak,
		"resin membrane" = /obj/structure/alien/resin/membrane/weak,
		"resin nest" = /obj/structure/bed/nest/weak,
		"not-spreading glowing resin" = /obj/structure/alien/weeds/node/weak,
		"resin floor" = /obj/structure/alien/weeds/weak)
	build_time = 2 SECONDS
	build_prompt = "Выберите постройку. Все конструкции из этой смолы очень уязвимы."

/obj/structure/alien/resin/wall/weak
	name = "weak resin wall"
	desc = "Thick resin solidified into a wall. Looks pretty weak."
	max_integrity = 50
	canSmoothWith = list(/obj/structure/alien/resin/wall/weak, /obj/structure/alien/resin/membrane/weak)

/obj/structure/alien/resin/membrane/weak
	name = "weak resin membrane"
	desc = "Resin just thin enough to let light pass through. Looks pretty weak."
	max_integrity = 30
	canSmoothWith = list(/obj/structure/alien/resin/wall/weak, /obj/structure/alien/resin/membrane/weak)

/obj/structure/bed/nest/weak
	name = "alien nest"
	desc = "It's a gruesome pile of thick, sticky resin shaped like a nest. Looks pretty weak."
	weak = TRUE
	max_integrity = 25

/obj/structure/alien/weeds/node/weak
	name = "weak glowing resin"
	desc = "Blue bioluminescence shines from beneath the surface. Seems like it doesn't expands and weed."
	icon_state = "weednode"
	weak = TRUE

/obj/structure/alien/weeds/weak
	max_integrity = 5
