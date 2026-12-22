/obj/item/clothing/under/suit/tuxedo
	name = "tuxedo"
	desc = "Формальный черный смокинг. Он излучает классность."
	icon = 'modular_splurt/icons/obj/clothing/under/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/under/suits.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/under/suits_digi.dmi'
	icon_state = "tuxedo"
	can_adjust = FALSE

/obj/item/clothing/under/suit/carpskin
	name = "carpskin suit"
	desc = "Роскошный костюм, изготовленный только из тончайшей чешуи, идеально подходит для проведения хитрых деловых сделок."
	icon = 'modular_splurt/icons/obj/clothing/under/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/under/suits.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/under/suits_digi.dmi'
	icon_state = "carpskin_suit"

/obj/item/clothing/under/suit/pencil
	name = "black pencilskirt"
	desc = "Чистая белая рубашка с облегающей черной юбкой-карандаш."
	icon_state = "black_pencil"
	icon = 'modular_splurt/icons/obj/clothing/under/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/under/suits.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/under/suits_digi.dmi'
	fitted = FEMALE_UNIFORM_TOP //So it won't create holes in skirt texture. - Gardelin0
	mutantrace_variation = STYLE_DIGITIGRADE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/suit/pencil/black_really
	name = "executive pencilskirt"
	desc = "Элегантный костюм с облегающей черной юбкой-карандаш."
	icon_state = "really_black_pencil"

/obj/item/clothing/under/suit/pencil/charcoal
	name = "charcoal pencilskirt"
	desc = "Чистая белая рубашка и облегающая темно-серая юбка-карандаш."
	icon_state = "charcoal_pencil"

/obj/item/clothing/under/suit/pencil/navy
	name = "navy pencilskirt"
	desc = "Чистая белая рубашка и облегающая темно-синяя юбка-карандаш."
	icon_state = "navy_pencil"

/obj/item/clothing/under/suit/pencil/burgandy
	name = "burgandy pencilskirt"
	desc = "Чистая белая рубашка и облегающая бордово-красная юбка-карандаш."
	icon_state = "burgandy_pencil"

/obj/item/clothing/under/suit/pencil/checkered
	name = "checkered pencilskirt"
	desc = "Чистая белая рубашка и облегающая серая клетчатая юбка-карандаш."
	icon_state = "checkered_pencil"

/obj/item/clothing/under/suit/pencil/tan
	name = "tan pencilskirt"
	desc = "Чистая белая рубашка и облегающая коричневая юбка-карандаш."
	icon_state = "tan_pencil"

/obj/item/clothing/under/suit/pencil/green
	name = "green pencilskirt"
	desc = "Чистая белая рубашка и облегающая зеленая юбка-карандаш."
	icon_state = "green_pencil"

/obj/item/clothing/under/suit/scarface
	name = "cuban suit"
	desc = "Шелковый костюм цвета яйо и малиновая рубашка. Ты просто умеешь прятаться, как лгать. Я, у меня нет такой проблемы. Я всегда говорю правду. Даже когда я лгу."
	icon_state = "scarface"
	icon = 'modular_splurt/icons/obj/clothing/under/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/under/suits.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/under/suits_digi.dmi'

/obj/item/clothing/under/suit/black_really_collared
	name = "wide-collared executive suit"
	desc = "Формальный черный костюм с широким воротником, предназначенный для лучших сотрудников станции."
	icon_state = "really_black_suit_collar"
	icon = 'modular_splurt/icons/obj/clothing/under/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/under/suits.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/under/suits_digi.dmi'

/obj/item/clothing/under/suit/black_really_collared/skirt
	name = "wide-collared executive suitskirt"
	desc = "Формальный черный костюм с широким воротником, предназначенный для лучших сотрудников станции."
	icon_state = "really_black_suit_skirt_collar"
	icon = 'modular_splurt/icons/obj/clothing/under/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/under/suits.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/under/suits_digi.dmi'
	body_parts_covered = CHEST|GROIN|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	fitted = FEMALE_UNIFORM_TOP
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/suit/inferno
	name = "inferno suit"
	desc = "Достаточно стильно, чтобы произвести впечатление на дьявола."
	obj_flags = UNIQUE_RENAME
	icon_state = "lucifer"
	icon = 'modular_splurt/icons/obj/clothing/under/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/under/suits.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/under/suits_digi.dmi'
	unique_reskin = list(
		"Pride" = list("icon_state" = "lucifer"),
		"Wrath" = list("icon_state" = "justice"),
		"Gluttony" = list("icon_state" = "malina"),
		"Envy" = list("icon_state" = "zdara"),
		"Vanity" = list("icon_state" = "cereberus"),
	)

/obj/item/clothing/under/suit/inferno/skirt
	name = "inferno suitskirt"
	icon_state = "modeus"
	unique_reskin = list(
		"Lust" = list("icon_state" = "modeus"),
		"Sloth" = list("icon_state" = "pande"),
	)
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/suit/inferno/beeze
	name = "designer inferno suit"
	desc = "Роскошный фрак с пышным бантом на груди и значком NT."
	icon_state = "beeze"
	obj_flags = NONE
	unique_reskin = null

/obj/item/clothing/under/suit/helltaker
	name = "red shirt with white pants"
	desc = "Нет времени. Занят сбором девочек."
	icon_state = "helltaker"
	icon = 'modular_splurt/icons/obj/clothing/under/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/under/suits.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/under/suits_digi.dmi'

/obj/item/clothing/under/suit/helltaker/skirt
	name = "red shirt with white skirt"
	desc = "Нет времени. Занят сбором мальчиков."
	icon_state = "helltakerskirt"
	fitted = FEMALE_UNIFORM_TOP
	mutantrace_variation = STYLE_DIGITIGRADE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/suit/error
	name = "error suit"
	desc = "Упс! Кажется, тот, кто сделал этот костюм, забыл скачать для него базовую ткань!"
	icon = 'modular_splurt/icons/obj/clothing/under/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/under/suits.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/under/suits_digi.dmi'
	icon_state = "error_suit"

