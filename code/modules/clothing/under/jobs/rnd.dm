/obj/item/clothing/under/rank/rnd/research_director
	desc = "Этот костюм носят те, кто знает, как достичь должности \"директора по исследованиям\". Его ткань обеспечивает незначительную защиту от биологических загрязнений."
	name = "research director's vest suit"
	icon_state = "director"
	item_state = "lb_suit"
	armor_type = /datum/armor/research_director
	can_adjust = FALSE

/obj/item/clothing/under/rank/rnd/research_director/skirt
	name = "research director's vest suitskirt"
	desc = "Это костюмная юбка, которую носят те, кто знает, как достичь должности \"Директора по исследованиям\". Его ткань обеспечивает незначительную защиту от биологических загрязнений."
	icon_state = "director_skirt"
	item_state = "lb_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/rnd/research_director/alt
	desc = "Может быть, когда-нибудь вы создадите своего собственного получеловека-полусвинью. Его ткань обеспечивает незначительную защиту от биологических загрязнений."
	name = "research director's tan suit"
	icon_state = "rdwhimsy"
	item_state = "rdwhimsy"
	armor_type = /datum/armor/alt_and_turtleneck
	can_adjust = TRUE
	alt_covers_chest = TRUE

/obj/item/clothing/under/rank/rnd/research_director/alt/skirt
	name = "research director's tan suitskirt"
	desc = "Может быть, когда-нибудь вы создадите своего собственного получеловека-полусвинью. Его ткань обеспечивает незначительную защиту от биологических загрязнений."
	icon_state = "rdwhimsy_skirt"
	item_state = "rdwhimsy"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/rnd/research_director/turtleneck
	desc = "Темно-фиолетовая водолазка и светло-коричневые брюки цвета хаки — для режиссера с превосходным чувством стиля."
	name = "research director's turtleneck"
	icon_state = "rdturtle"
	item_state = "p_suit"
	armor_type = /datum/armor/alt_and_turtleneck
	can_adjust = TRUE
	alt_covers_chest = TRUE

/obj/item/clothing/under/rank/rnd/research_director/turtleneck/skirt
	name = "research director's turtleneck skirt"
	desc = "Темно-фиолетовая водолазка и светло-коричневая юбка цвета хаки — идеальный вариант для режиссера с превосходным чувством стиля."
	icon_state = "rdturtle_skirt"
	item_state = "p_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/rnd/scientist
	desc = "Он изготовлен из специального волокна, обеспечивающего незначительную защиту от взрывчатых веществ. На нем есть маркировка, обозначающая владельца как ученого."
	name = "scientist's jumpsuit"
	icon_state = "toxins"
	item_state = "w_suit"
	permeability_coefficient = 0.5
	armor_type = /datum/armor/scientist

/obj/item/clothing/under/rank/rnd/scientist/utility/syndicate
	desc = "Рабочая униформа, которую носят научные сотрудники."
	armor_type = /datum/armor/command_and_syndicate_utility
	has_sensor = NO_SENSORS

/obj/item/clothing/under/rank/rnd/scientist/util
	name = "science utility uniform"
	desc = "Спецодежда для научного персонала"
	icon_state = "utilsci"
	item_state = "utilsci"
	can_adjust = FALSE

/obj/item/clothing/under/rank/rnd/scientist/skirt
	name = "scientist's jumpskirt"
	desc = "Он изготовлен из специального волокна, обеспечивающего незначительную защиту от взрывчатых веществ. На нем есть маркировка, обозначающая владельца как ученого."
	icon_state = "toxins_skirt"
	item_state = "w_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/rnd/roboticist
	desc = "Это утягивающее черное платье с усиленными швами; отлично подходит для промышленных работ."
	name = "roboticist's jumpsuit"
	icon_state = "robotics"
	item_state = "robotics"
	resistance_flags = NONE

/obj/item/clothing/under/rank/rnd/roboticist/sleek
	name = "sleek roboticist's jumpsuit"
	icon_state = "robosleek"
	item_state = "robosleek"
	can_adjust = FALSE

/obj/item/clothing/under/rank/rnd/roboticist/skirt
	name = "roboticist's jumpskirt"
	desc = "Это утягивающее черное платье с усиленными швами; отлично подходит для промышленных работ."
	icon_state = "robotics_skirt"
	item_state = "robotics"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/rnd/geneticist
	desc = "Он изготовлен из специального волокна, обеспечивающего особую защиту от биологических опасностей. На нем есть полоса генетического ранга."
	name = "geneticist's jumpsuit"
	icon_state = "genetics"
	item_state = "w_suit"
	permeability_coefficient = 0.5
	armor_type = /datum/armor/bio10_wound5

/obj/item/clothing/under/rank/rnd/geneticist/skirt
	name = "geneticist's jumpskirt"
	desc = "Он изготовлен из специального волокна, обеспечивающего особую защиту от биологических опасностей. На нем есть полоса генетического ранга."
	icon_state = "genetics_skirt"
	item_state = "w_suit"
	body_parts_covered = CHEST|GROIN|ARMS
	can_adjust = FALSE
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	alternate_worn_layer = DRESS_LAYER
