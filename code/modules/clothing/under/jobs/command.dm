/obj/item/clothing/under/rank/captain
	desc = "Это синий комбинезон с золотыми отметинами, обозначающими звание \"Captain\"."
	name = "captain's jumpsuit"
	icon_state = "captain"
	item_state = "b_suit"
	armor_type = /datum/armor/light_duty
	sensor_mode = SENSOR_COORDS
	sensor_flags = NONE

/obj/item/clothing/under/rank/captain/utility/syndicate
	armor_type = /datum/armor/command_and_syndicate_utility
	has_sensor = NO_SENSORS

/obj/item/clothing/under/rank/captain/util
	name = "command utility uniform"
	desc = "Спецодежда для командного состава."
	icon_state = "utilcom"
	item_state = "utilcom"
	armor_type = /datum/armor/command_and_syndicate_utility
	can_adjust = FALSE

/obj/item/clothing/under/rank/captain/skirt
	name = "captain's jumpskirt"
	desc = "Это синяя юбка-комбинезон с золотыми отметинами, обозначающими звание \"Captain\"."
	icon_state = "captain_skirt"
	item_state = "b_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/captain/suit
	name = "captain's suit"
	desc = "Зеленый костюм и желтый галстук. Олицетворяет авторитет."
	icon_state = "green_suit"
	item_state = "dg_suit"
	can_adjust = FALSE

/obj/item/clothing/under/rank/captain/suit/skirt
	name = "green suitskirt"
	desc = "Зеленая костюмная юбка и желтый галстук. Олицетворяет авторитет."
	icon_state = "green_suit_skirt"
	item_state = "dg_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/captain/parade
	name = "captain's parade uniform"
	desc = "Роскошная капитанская одежда для особых случаев."
	icon_state = "captain_parade"
	item_state = "by_suit"
	can_adjust = FALSE

/obj/item/clothing/under/rank/captain/femformal
	name = "captain's female formal outfit"
	desc = "По иронии судьбы откровенное синее платье с золотыми отметинами, обозначающими звание \"Captain\"."
	icon_state = "lewdcap"
	item_state = "lewdcap"
	alt_covers_chest = TRUE
	mutantrace_variation = STYLE_DIGITIGRADE|USE_TAUR_CLIP_MASK


//Bridge officer

/obj/item/clothing/under/rank/bridgeofficer
	name = "bridge officer outfit"
	desc = "Форма офицера мостика. Это заставляет вас чувствовать себя чрезвычайно важным, даже если это не так."
	icon_state = "bridgesec"
	item_state = "bridgesec"
	armor_type = /datum/armor/bridgeofficer
	alt_covers_chest = TRUE
	can_adjust = FALSE
	sensor_flags = NONE
	sensor_mode = SENSOR_COORDS

/obj/item/clothing/under/rank/bridgeofficer/skirt
	name = "bridge officer skirt"
	icon_state = "bridgesecf"
	item_state = "bridgesecf"
	body_parts_covered = CHEST|GROIN|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/bridgeofficer/formal
	name = "bridge officer formal outfit"
	desc = "Форма офицера мостика. Это формальный вариант."
	icon_state = "bridgesecformal"
	item_state = "bridgesecformal"
