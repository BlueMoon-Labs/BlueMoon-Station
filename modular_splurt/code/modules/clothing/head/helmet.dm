// GWTB-inspired stuff wooo
/obj/item/clothing/head/helmet
	is_edible = 0

/obj/item/clothing/head/helmet/goner
	name = "trencher helmet"
	desc = "Шлем типа No Man's Land с нанесенной фиолетовой краской."
	icon = 'modular_splurt/icons/obj/clothing/head.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/head.dmi'
	icon_state = "goner_helmet"
	flags_inv = HIDEHAIR
	armor_type = /datum/armor/head_goner // Normal helmet's + BIO&RAD

/obj/item/clothing/head/helmet/goner/fake
	name = "trencher helmet replica"
	desc = "Пластиковый шлем, покрытый фиолетовой краской. Защищает не хуже картонной коробки с надписью «Бомбоубежище»."
	armor_type = /datum/armor/none

/obj/item/clothing/head/helmet/goner/fake/poly
	name = "polychromic trencher helmet"
	desc = "Пластиковый шлем с полихромным пятном. Защищает не хуже картонной коробки с надписью «Бомбоубежище»."
	var/list/poly_colors = list("#D9D9D9")

/obj/item/clothing/head/helmet/goner/fake/poly/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 1)

/obj/item/clothing/head/helmet/goner/red
	name = "red trencher helmet"
	desc = "Шлем типа No Man's Land с нанесением красной краски."
	icon_state = "goner_helmet_r"

/obj/item/clothing/head/helmet/goner/green
	name = "green trencher helmet"
	desc = "Шлем типа No Man's Land с нанесенной зеленой краской."
	icon_state = "goner_helmet_g"

/obj/item/clothing/head/helmet/goner/blue
	name = "blue trencher helmet"
	desc = "Шлем типа No Man's Land с нанесенной синей краской."
	icon_state = "goner_helmet_b"

/obj/item/clothing/head/helmet/goner/yellow
	name = "yellow trencher helmet"
	desc = "Шлем типа No Man's Land с нанесением желтой краски."
	icon_state = "goner_helmet_y"

/obj/item/clothing/head/helmet/goner/officer
	name = "trencher officer cap"
	desc = "Армейская офицерская фуражка с фиолетовой булавкой."
	icon_state = "goner_offcap"
	dynamic_hair_suffix = ""
	flags_inv = 0

/obj/item/clothing/head/helmet/goner/officer/fake
	name = "trencher officer cap replica"
	desc = "Дешевая офицерская фуражка. Отлично подходит для людей с комплексом Наполеона."
	armor_type = /datum/armor/none

/obj/item/clothing/head/helmet/goner/officer/fake/poly
	name = "polychromic trencher officer cap"
	desc = "Дешевая офицерская фуражка с полихромной булавкой."
	var/list/poly_colors = list("#F2F2F2")

/obj/item/clothing/head/helmet/goner/officer/fake/poly/classic
	name = "polychromic trencher old cap"
	icon_state = "goner_offcap_old"

/obj/item/clothing/head/helmet/goner/officer/fake/poly/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, poly_colors, 1)

/obj/item/clothing/head/helmet/goner/officer/red
	name = "red trencher officer cap"
	desc = "Армейская офицерская фуражка с красной булавкой."
	icon_state = "goner_offcap_r"

/obj/item/clothing/head/helmet/goner/officer/green
	name = "green trencher officer cap"
	desc = "Армейская офицерская фуражка с зеленой булавкой."
	icon_state = "goner_offcap_g"

/obj/item/clothing/head/helmet/goner/officer/blue
	name = "blue trencher officer cap"
	desc = "Армейская офицерская фуражка с синей булавкой."
	icon_state = "goner_offcap_b"

/obj/item/clothing/head/helmet/goner/officer/yellow
	name = "yellow trencher officer cap"
	desc = "Армейская офицерская фуражка с желтой булавкой."
	icon_state = "goner_offcap_y"
