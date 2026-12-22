/obj/item/clothing/under/rank/medical/chief_medical_officer
	desc = "Это комбинезон, который носят те, кто имеет опыт работы на должности \"главного врача \". Обеспечивает незначительную биологическую защиту."
	name = "chief medical officer's jumpsuit"
	icon_state = "cmo"
	item_state = "w_suit"
	permeability_coefficient = 0.5
	armor_type = /datum/armor/bio10_wound5

/obj/item/clothing/under/rank/medical/chief_medical_officer/skirt
	name = "chief medical officer's jumpskirt"
	desc = "Это юбка-комбинезон, которую носят те, кто имеет опыт работы на должности \"главного врача \". Обеспечивает незначительную биологическую защиту."
	icon_state = "cmo_skirt"
	item_state = "w_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/medical/chief_medical_officer/turtleneck
	desc = "Эту водолазку носят те, кто имеет опыт работы на должности \"главного врача \". Он обеспечивает незначительную биологическую защиту для офицера с превосходным чувством стиля и практичности."
	name = "chief medical officer's turtleneck"
	icon_state = "cmoturtle"
	item_state = "w_suit"
	alt_covers_chest = TRUE
	mutantrace_variation = STYLE_DIGITIGRADE|USE_TAUR_CLIP_MASK

/obj/item/clothing/under/rank/medical/virologist
	desc = "Он изготовлен из специального волокна, обеспечивающего особую защиту от биологических опасностей. На нем есть нашивка со званием вирусолога."
	name = "virologist's jumpsuit"
	icon_state = "virology"
	item_state = "w_suit"
	permeability_coefficient = 0.5
	armor_type = /datum/armor/bio10_wound5

/obj/item/clothing/under/rank/medical/virologist/skirt
	name = "virologist's jumpskirt"
	desc = "Он изготовлен из специального волокна, обеспечивающего особую защиту от биологических опасностей. На нем есть нашивка со званием вирусолога."
	icon_state = "virology_skirt"
	item_state = "w_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/medical/chemist
	desc = "Он изготовлен из специального волокна, обеспечивающего особую защиту от биологических опасностей. На нем имеется нашивка с званием химика."
	name = "chemist's jumpsuit"
	icon_state = "chemistry"
	item_state = "w_suit"
	permeability_coefficient = 0.5
	armor_type = /datum/armor/chemist

/obj/item/clothing/under/rank/medical/chemist/skirt
	name = "chemist's jumpskirt"
	desc = "Он изготовлен из специального волокна, обеспечивающего особую защиту от биологических опасностей. На нем имеется нашивка с званием химика."
	icon_state = "chemistry_skirt"
	item_state = "w_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/medical/paramedic
	desc = "Он изготовлен из специального волокна, обеспечивающего незначительную защиту от биологических опасностей. На груди имеется белый крест, обозначающий, что владелец является обученным фельдшером."
	name = "paramedic jumpsuit"
	icon_state = "paramedic-dark"
	item_state = "w_suit"
	permeability_coefficient = 0.5
	armor_type = /datum/armor/bio10_wound5

/obj/item/clothing/under/rank/medical/paramedic/red
	name = "red paramedic jumpsuit"
	icon_state = "pmedred"
	item_state = "pmedred"
	can_adjust = FALSE
	icon = 'modular_bluemoon/phenyamomota/icon/obj/clothing/under.dmi'
	mob_overlay_icon = 'modular_bluemoon/phenyamomota/icon/mob/clothing/under.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/phenyamomota/icon/mob/clothing/under_digi.dmi'

/obj/item/clothing/under/rank/medical/paramedic/light
	desc = "Он изготовлен из специального волокна, обеспечивающего незначительную защиту от биологических опасностей. На груди имеется темно-синий крест, обозначающий, что владелец является обученным фельдшером."
	icon_state = "paramedic-light"

/obj/item/clothing/under/rank/medical/paramedic/skirt
	name = "paramedic jumpskirt"
	desc = "Он изготовлен из специального волокна, обеспечивающего незначительную защиту от биологических опасностей. На груди имеется белый крест, обозначающий, что владелец является обученным фельдшером."
	icon_state = "paramedic-dark_skirt"
	item_state = "w_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/medical/paramedic/skirt/light
	desc = "Он изготовлен из специального волокна, обеспечивающего незначительную защиту от биологических опасностей. На груди имеется темно-синий крест, обозначающий, что владелец является обученным фельдшером."
	icon_state = "paramedic_skirt"

/obj/item/clothing/under/rank/medical/doctor/nurse
	desc = "Это комбинезон, который обычно носят медсестры в медицинском отделении."
	name = "nurse's suit"
	icon_state = "nursesuit"
	item_state = "w_suit"
	mob_overlay_icon = 'icons/mob/clothing/uniform.dmi'
	permeability_coefficient = 0.5
	armor_type = /datum/armor/bio10_wound5
	body_parts_covered = CHEST|GROIN|ARMS
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/medical/doctor
	desc = "Он изготовлен из специального волокна, обеспечивающего незначительную защиту от биологических опасностей. На груди имеется крест, обозначающий, что владелец является обученным медицинским персоналом."
	name = "medical doctor's jumpsuit"
	icon_state = "medical"
	item_state = "w_suit"
	permeability_coefficient = 0.5
	armor_type = /datum/armor/bio10_wound5
	//unique_reskin = list(
	//	"Alt" = list("icon_state" = "med_alt")
	//)

/obj/item/clothing/under/rank/medical/doctor/util
	name = "medical utility uniform"
	desc = "Комбинезон универсальный для медицинского персонала"
	icon_state = "utilmed"
	item_state = "utilmed"
	can_adjust = FALSE

/obj/item/clothing/under/rank/medical/doctor/blue
	name = "blue medical scrubs"
	desc = "Он изготовлен из специального волокна, обеспечивающего незначительную защиту от биологических опасностей. Этот в нежно-голубом цвете."
	icon_state = "scrubsblue"
	can_adjust = FALSE

/obj/item/clothing/under/rank/medical/doctor/green
	name = "green medical scrubs"
	desc = "Он изготовлен из специального волокна, обеспечивающего незначительную защиту от биологических опасностей. Этот темно-зеленого цвета."
	icon_state = "scrubsgreen"
	can_adjust = FALSE

/obj/item/clothing/under/rank/medical/doctor/purple
	name = "purple medical scrubs"
	desc = "Он изготовлен из специального волокна, обеспечивающего незначительную защиту от биологических опасностей. Этот темно-фиолетового цвета."
	icon_state = "scrubspurple"
	can_adjust = FALSE

/obj/item/clothing/under/rank/medical/doctor/skirt
	name = "medical doctor's jumpskirt"
	desc = "Он изготовлен из специального волокна, обеспечивающего незначительную защиту от биологических опасностей. На груди имеется крест, обозначающий, что владелец является обученным медицинским персоналом."
	icon_state = "medical_skirt"
	item_state = "w_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER
