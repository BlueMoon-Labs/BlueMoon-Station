
/obj/item/clothing/under/rank/civilian/mime
	name = "mime's outfit"
	desc = "Это не очень красочно."
	icon_state = "mime"
	item_state = "mime"

/obj/item/clothing/under/rank/civilian/mime/skirt
	name = "mime's skirt"
	desc = "Это не очень красочно."
	icon_state = "mime_skirt"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

/obj/item/clothing/under/rank/civilian/mime/sexy
	name = "sexy mime outfit"
	desc = "Единственный раз, когда тебе НЕ НРАВИТСЯ смотреть на чью-то стойку."
	icon_state = "sexymime"
	item_state = "sexymime"
	body_parts_covered = CHEST|GROIN|LEGS
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE

/obj/item/clothing/under/rank/civilian/clown
	name = "clown suit"
	desc = "<i>'ГОНК!'</i>"
	icon_state = "clown"
	item_state = "clown"
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE //The clown suit must look funny, no taur alpha masks where possible.

/obj/item/clothing/under/rank/civilian/polychromic_clown
	name = "polychromic clown suit"
	desc = "<i>'ГОНК!'</i>"
	icon_state = "clown"
	item_state = "clown"
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE //The clown suit must look funny, no taur alpha masks where possible.
	var/list/poly_colors = list("#FF0000", "#FF99FF", "#FFFF00", "#FFFFFF")
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/civilian/polychromic_clown/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 4)

/obj/item/clothing/under/rank/civilian/clown/blue
	name = "blue clown suit"
	desc = "<i>'СИНИЙ СИГНАЛ!'</i>"
	icon_state = "blueclown"
	item_state = "blueclown"
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/civilian/clown/green
	name = "green clown suit"
	desc = "<i>'ЗЕЛЕНЫЙ СИГНАЛ!'</i>"
	icon_state = "greenclown"
	item_state = "greenclown"
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/civilian/clown/yellow
	name = "yellow clown suit"
	desc = "<i>'ЖЕЛТЫЙ СИГНАЛ!'</i>"
	icon_state = "yellowclown"
	item_state = "yellowclown"
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/civilian/clown/purple
	name = "purple clown suit"
	desc = "<i>'ФИОЛЕТОВЫЙ СИГНАЛ!'</i>"
	icon_state = "purpleclown"
	item_state = "purpleclown"
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/civilian/clown/orange
	name = "orange clown suit"
	desc = "<i>'ОРАНЖЕВЫЙ СИГНАЛ!'</i>"
	icon_state = "orangeclown"
	item_state = "orangeclown"
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/civilian/clown/rainbow
	name = "rainbow clown suit"
	desc = "<i>«Р А Д У Ж Н Ы Й ХОНК!»</i>"
	icon_state = "rainbowclown"
	item_state = "rainbowclown"
	fitted = FEMALE_UNIFORM_TOP
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/civilian/clown/jester
	name = "jester suit"
	desc = "Веселое платье, которое отлично подойдет, чтобы развлечь вашего хозяина, дядюшку."
	icon_state = "jester"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/under/rank/civilian/clown/sexy
	name = "sexy-clown suit"
	desc = "Это заставляет вас выглядеть ХОРОШО!"
	icon_state = "sexyclown"
	item_state = "sexyclown"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/civilian/clown/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/squeak, list('sound/items/bikehorn.ogg'=1), 50)

/obj/item/clothing/under/rank/civilian/clown/jester/harley
	name = "Harley Jester Suit"
	desc = "Веселое платье, которое отлично подойдет, чтобы развлечь вашего хозяина, дядюшку."
	icon_state = "harley_jester"
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	unique_reskin = list(
		"Basic" = list(
			RESKIN_ICON_STATE = "harley_jester"
		),
		"Alternative" = list(
			RESKIN_ICON_STATE = "alt_harley_jester"
		),
	)

/obj/item/clothing/suit/jacket/harley
	name = "Harley Jacket"
	desc = "Нет, клоунесса не включена в этот набор."
	icon_state = "harley_jacket"

/obj/item/clothing/underwear/briefs/harley
	name = "Harley Shorts"
	desc = "На самом деле это трусы."
	body_parts_covered = GROIN
	icon_state = "harley_shorts"

/obj/item/clothing/underwear/shirt/harley
	slot_flags = ITEM_SLOT_TOP
	name = "Harley Bra"
	desc = "Я ничего не боюсь."
	icon_state = "harley_bra"
