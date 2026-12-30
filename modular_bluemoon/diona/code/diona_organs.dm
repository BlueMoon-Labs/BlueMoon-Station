/obj/item/organ/heart/diona
	name = "circulatory siphonostele"
	ru_name = "кровеный сифоностель"
	desc = "Одеревеневший сосудистый сердечник, извлечённый из дионы-гештальта. Он сокращается в медленном ритме, гоняя соки."
	icon = 'modular_bluemoon/diona/icons/mob/nymph.dmi'
	icon_state = "nymph"

/datum/body_modification/organ_heart_diona
	item_type = /obj/item/organ/heart/diona
	organ_policy = list(
		"base" = /obj/item/organ/heart/diona,
		"modifications" = list(/datum/organ_modification/reinforced, /datum/organ_modification/regenerative),
	)

/obj/item/organ/lungs/diona
	name = "respiratory nodules"
	ru_name = "дыхательные клубеньки"
	desc = "Гроздь бледных клубеньков, фильтрующих воздух для дионы-гештальта."
	icon = 'modular_bluemoon/diona/icons/mob/nymph.dmi'
	icon_state = "nymph"

/obj/item/organ/liver/diona
	name = "nutrient sac"
	ru_name = "питательный мешок"
	desc = "Раздутый мешок, полный богатого питательными веществами сока дионы-гештальта."
	icon = 'modular_bluemoon/diona/icons/mob/nymph.dmi'
	icon_state = "nymph"

/datum/body_modification/organ_liver_diona
	item_type = /obj/item/organ/liver/diona
	organ_policy = list(
		"base" = /obj/item/organ/liver/diona,
		"modifications" = list(/datum/organ_modification/filtration, /datum/organ_modification/regenerative),
	)

/obj/item/organ/brain/diona
	name = "neural strata"
	ru_name = "нервные тяжи"
	desc = "Клубок волокнистых нитей, по которым разносятся коллективные мысли дионы-гештальта."
	icon = 'modular_bluemoon/diona/icons/mob/nymph.dmi'
	icon_state = "nymph"

/obj/item/organ/eyes/diona
	name = "receptor node"
	ru_name = "узел-рецептор"
	desc = "Луковичный рецептор, выращенный гештальтом дионы для восприятия света."
	icon = 'modular_bluemoon/diona/icons/mob/nymph.dmi'
	icon_state = "nymph"

/datum/body_modification/organ_eyes_diona
	item_type = /obj/item/organ/eyes/diona
	organ_policy = list(
		"base" = /obj/item/organ/eyes/diona,
		"modifications" = list(/datum/organ_modification/light_filter, /datum/organ_modification/regenerative),
	)

/obj/item/organ/appendix/diona
	name = "auxiliary bud"
	ru_name = "вспомогательная почка"
	desc = "Инертная почка у основания торса дионы-гештальта. Ботаники настаивают, что при должном уходе она может прорасти."
	icon = 'modular_bluemoon/diona/icons/mob/nymph.dmi'
	icon_state = "nymph"
