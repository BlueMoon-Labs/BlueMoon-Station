/obj/item/clothing/under/rank/blueshield/formal/pmc_leader_jumpsuit
	name = "PMC command fatigues"
	desc = "Белый комплект спецодежды, предназначенный для частных охранников. На костюме красуется символ корпорации «НаноТрейзен». Этот костюм выглядит так, будто принадлежит высокопоставленному офицеру."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	icon_state = "officer_jumpsuit"
	item_state = "officer_jumpsuit"

/obj/item/clothing/under/aesculapius
	name = "aesculapius uniform"
	desc = "Рубашка с брюками на подтяжках."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	icon_state = "esculap"
	item_state = "esculap"

/obj/item/clothing/under/butler
	name = "butler uniform"
	desc = "Яркая официальная одежда дворецкого."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	icon_state = "butler_s"
	item_state = "butler_s"

/obj/item/clothing/under/common
	name = "ridiculous clothes"
	desc = "Выглядит очень старым."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	icon_state = "common"
	item_state = "common"

/obj/item/clothing/under/baron
	name = "rich clothes"
	desc = "Украшено драгоценными камнями и цепочками."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	icon_state = "baron"
	item_state = "baron"

/obj/item/clothing/under/chaplain/krashly_ver
	name = "chaplain clothes"
	desc = "Черный мундир с вышитым крестом."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	icon_state = "chaplain"
	item_state = "chaplain"


//Plasmaman outfit
	//centcom//
/obj/item/clothing/under/plasmaman/captain/centcom
	name = "central command envirosuit"
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	icon_state = "centcom_envirosuit"
	item_state = "centcom_envirosuit"

//InteQ

/obj/item/clothing/under/inteq
	name = "brown combat turtleneck"
	desc = "Сидит удобно, не сковывает движений, а главное очень стильный."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/krashly/icons/mob/clothing/under_digidrated.dmi'
	icon_state = "inteq"
	item_state = "inteq"
	armor_type = /datum/armor/inteq_and_syndicate
	has_sensor = NO_SENSORS

/obj/item/clothing/under/inteq/Initialize(mapload)
	. = ..()
	var/obj/item/clothing/accessory/indiv_number/A = new (src)
	attach_accessory(A)

/obj/item/clothing/under/inteq/honorable_vanguard
	name = "black combat turtleneck"
	desc = "Сидит удобно, не сковывает движений, а главное очень стильный."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/krashly/icons/mob/clothing/under_digidrated.dmi'
	icon_state = "inteq_honorable"
	item_state = "inteq_honorable"

/obj/item/clothing/under/inteq/skirt
	name = "brown combat skirtleneck"
	desc = "Сидит удобно, не сковывает движений, а главное очень стильный."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	icon_state = "inteq_skirt"
	item_state = "inteq_skirt"
	mutantrace_variation = STYLE_DIGITIGRADE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/inteq/eng
	name = "brown engineering turtleneck"
	desc = "Сидит удобно, не сковывает движений, а главное очень стильный."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/krashly/icons/mob/clothing/under_digidrated.dmi'
	icon_state = "inteqeng"
	item_state = "inteqeng"

/obj/item/clothing/under/inteq/eng_skirt
	name = "brown engineering skirtleneck"
	desc = "Сидит удобно, не сковывает движений, а главное очень стильный."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	icon_state = "inteqeng_skirt"
	item_state = "inteqeng_skirt"
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/inteq/maid
	name = "brown combat maidsuit"
	desc = "Сидит удобно, не сковывает движений, а главное очень стильный. Боевые горничные!"
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	icon_state = "inteqmaid"
	item_state = "inteqmaid"
	body_parts_covered = CHEST|GROIN
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/inteq/maid/Initialize(mapload)
	. = ..()
	var/obj/item/clothing/accessory/maidapron/inteq/A = new (src)
	attach_accessory(A)

/obj/item/clothing/accessory/maidapron/inteq
	name = "InteQ maid apron"
	desc = "Лучшая часть костюма горничной."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	icon_state = "maidapron"
	item_state = "maidapron"

/obj/item/clothing/under/inteq/med
	name = "white combat turtleneck"
	desc = "Сидит удобно, не сковывает движений, а главное очень стильный. Предназначен для полевых медиков."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/krashly/icons/mob/clothing/under_digidrated.dmi'
	icon_state = "inteqmed"
	item_state = "inteqmed"

/obj/item/clothing/under/inteq/med_skirt
	name = "white combat skirtleneck"
	desc = "Сидит удобно, не сковывает движений, а главное очень стильный. Предназначен для полевых медиков."
	icon = 'modular_bluemoon/krashly/icons/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/krashly/icons/mob/clothing/under.dmi'
	icon_state = "inteqmed_skirt"
	item_state = "inteqmed_skirt"
	mutantrace_variation = STYLE_DIGITIGRADE
	alternate_worn_layer = DRESS_LAYER
