//Contains: Engineering department jumpsuits
/obj/item/clothing/under/rank/engineering/chief_engineer
	desc = "Это заметный комбинезон, который вручается инженерам, достаточно безумным, чтобы получить звание \"Главный инженер\". Имеет незначительную радиационную защиту."
	name = "chief engineer's jumpsuit"
	icon_state = "chiefengineer"
	item_state = "gy_suit"
	armor_type = /datum/armor/under_chief_engineer
	resistance_flags = NONE

/obj/item/clothing/under/rank/engineering/chief_engineer/skirt
	name = "chief engineer's jumpskirt"
	desc = "Это заметная юбка-комбинезон, вручаемая инженерам, достаточно безумным, чтобы получить звание \"Главный инженер\". Имеет незначительную радиационную защиту."
	icon_state = "chiefengineer_skirt"
	item_state = "gy_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/engineering/atmospheric_technician
	desc = "Это комбинезон, который носят атмосферники. Обеспечивает достойную противопожарную защиту."
	name = "atmospheric technician's jumpsuit"
	icon_state = "atmos"
	item_state = "atmos_suit"
	armor_type = /datum/armor/atmospheric_technician
	resistance_flags = NONE

/obj/item/clothing/under/rank/engineering/atmospheric_technician/skirt
	name = "atmospheric technician's jumpskirt"
	desc = "Это юбка-комбинезон, который носят атмосферники."
	icon_state = "atmos_skirt"
	item_state = "atmos_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/engineering/engineer
	desc = "Это оранжевый комбинезон повышенной видимости, который носят инженеры. Имеет незначительную радиационную защиту."
	name = "engineer's jumpsuit"
	icon_state = "engine"
	item_state = "engi_suit"
	armor_type = /datum/armor/engineer
	resistance_flags = NONE
	unique_reskin = list(
		"Alt" = list("icon_state" = "eng_alt")
	)

/obj/item/clothing/under/rank/engineering/engineer/mechanic
	name = "mechanic's jumpsuit"
	desc = "комбинезон старого механика"
	icon_state = "mechanic"
	item_state = "mechanic"
	can_adjust = FALSE

/obj/item/clothing/under/rank/engineering/engineer/util
	name = "engineering utility uniform"
	desc = "коммунальный комбинезон для инженерного персонала"
	icon_state = "utileng"
	item_state = "utileng"
	can_adjust = FALSE

/obj/item/clothing/under/rank/engineering/engineer/util/syndicate
	armor_type = /datum/armor/command_and_syndicate_utility
	has_sensor = NO_SENSORS

/obj/item/clothing/under/rank/engineering/engineer/hazard
	name = "engineer's hazard jumpsuit"
	desc = "Комбинезон повышенной видимости, изготовленный из жаро- и радиационно-стойких материалов."
	icon_state = "hazard_orange"
	item_state = "engi_suit"
	alt_covers_chest = TRUE

/obj/item/clothing/under/rank/engineering/engineer/hazard/green
	icon_state = "hazard_green"
	item_state = "g_suit"

/obj/item/clothing/under/rank/engineering/engineer/hazard/white
	icon_state = "hazard_white"
	item_state = "gy_suit"

/obj/item/clothing/under/rank/engineering/engineer/skirt
	name = "engineer's jumpskirt"
	desc = "Это оранжевая юбка-комбинезон повышенной видимости, которую носят инженеры."
	icon_state = "engine_skirt"
	item_state = "engi_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER
