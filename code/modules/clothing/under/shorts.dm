/obj/item/clothing/under/shorts
	name = "athletic shorts"
	desc = "95% полиэстер, 5% спандекс!"
	gender = PLURAL
	body_parts_covered = GROIN
	fitted = NO_FEMALE_UNIFORM
	can_adjust = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE //how do they show up on taurs otherwise?

/obj/item/clothing/under/shorts/red
	name = "red athletic shorts"
	icon_state = "redshorts"

/obj/item/clothing/under/shorts/green
	name = "green athletic shorts"
	icon_state = "greenshorts"

/obj/item/clothing/under/shorts/blue
	name = "blue athletic shorts"
	icon_state = "blueshorts"

/obj/item/clothing/under/shorts/black
	name = "black athletic shorts"
	icon_state = "blackshorts"

/obj/item/clothing/under/shorts/grey
	name = "grey athletic shorts"
	icon_state = "greyshorts"

/obj/item/clothing/under/shorts/purple
	name = "purple athletic shorts"
	icon_state = "purpleshorts"

/obj/item/clothing/under/shorts/polychromic
	name = "polychromic athletic shorts"
	desc = "95% Полихром, 5% Спандекс!"
	icon_state = "polyshortpants"
	item_state = "rainbow"
	mutantrace_variation = STYLE_DIGITIGRADE
	var/list/poly_colors = list("#FFFFFF", "#F08080")

/obj/item/clothing/under/shorts/polychromic/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 2)

/obj/item/clothing/under/shorts/polychromic/polyworkout
	name = "polychromatic workout shorts"
	desc = "Неестественно короткие и вызывающие шорты для любого, у кого зад больше, чем у среднестатистического недоедающего секретаря станции."
	icon_state = "workout"
	item_state = "rainbow"
	poly_colors = list("#323232", "#FFFFFF")

/obj/item/clothing/under/shorts/polychromic/pantsu
	name = "polychromic panties"
	desc = "Полосатые трусики топлесс. Теперь на 120 % больше полихромности!"
	icon_state = "polypantsu"
	item_state = "rainbow"
	body_parts_covered = GROIN
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	poly_colors = list("#FFFFFF", "#8CC6FF")
