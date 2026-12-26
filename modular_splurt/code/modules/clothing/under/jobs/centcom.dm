/obj/item/clothing/under/rank/centcom
	name = "centcom base uniform"
	desc = "Вам не следовало это видеть, и не только потому, что это принадлежит ЦентКому!"
	icon = 'modular_splurt/icons/obj/clothing/centcom.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/centcom.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/centcom_digi.dmi'
	icon_state = "debug"
	item_state = "debug"

// Actual CC uniforms

/obj/item/clothing/under/rank/centcom/highranking
	name = "high ranking centcom officer jumpsuit"
	desc = "Ох блин, босс здесь."
	icon_state = "centcom"
	item_state = "centcom"
	can_adjust = TRUE

/obj/item/clothing/under/rank/centcom/highrankingfem
	name = "high ranking centcom officer jumpskirt"
	desc = "Ох блин, босс здесь."
	icon_state = "centcom_skirt"
	item_state = "centcom_skirt"
	can_adjust = TRUE
	alternate_worn_layer = DRESS_LAYER

/obj/item/clothing/under/rank/centcom/officer
	name = "centcom officer jumpsuit"
	desc = "Подтянутый, зелёный и злой. Так и пахнет самомнением."
	icon_state = "official"
	item_state = "official"
	can_adjust = TRUE

/obj/item/clothing/under/rank/centcom/officer/turtleneck
	name = "CentCom official's turtleneck"
	desc = "Строгий костюм с удобной тёплой водолазкой, который носят бумагомараки ЦентКома. Такая форма обычно встречается у инспекторов. Серебряная пряжка ремня позволяет легко определить их ранг."
	icon_state = "official_turtleneck"// Sprites by Ebin-Halcyon

/obj/item/clothing/under/rank/centcom/sweater
	name = "high ranking centcom officer sweater"
	desc = "В фаворе у некоего \"советника\" на мостике."
	icon_state = "officer"
	item_state = "officer"
	can_adjust = TRUE

/obj/item/clothing/under/rank/centcom/sweaterfem
	name = "high ranking centcom officer sweaterskirt"
	desc = "В фаворе у некоей невесты-фембоя, работающей \"советником\"."
	icon_state = "officer_skirt"
	item_state = "officer_skirt"
	can_adjust = TRUE

/obj/item/clothing/under/rank/centcom/sweater/replica
	name = "CentCom turtleneck replica"
	desc = "Униформа, сделанная из дешевых материалов и напоминающая то, что носят большинство офицеров ЦентКома, имеет вполне очевидный логотип Donk Co. на воротнике."
	icon_state = "fakecent"
	item_state = "fakecent"
	can_adjust = FALSE

/obj/item/clothing/under/rank/centcom/sweaterfem/replica
	name = "CentCom turtleneck skirt replica"
	desc = "Униформа, сделанная из дешевых материалов и напоминающая то, что носят большинство офицеров ЦентКома, имеет вполне очевидный логотип Donk Co. на воротнике."
	icon_state = "fakecent_skirt"
	item_state = "fakecent_skirt"
	can_adjust = FALSE

/obj/item/clothing/under/rank/centcom/intern
	name = "centcom intern jumpsuit"
	desc = "Униформа, которую носят стажеры ЦентКома, с рубашкой-поло для облегчения идентификации их звания."
	icon_state = "intern"
	item_state = "intern"
	can_adjust = FALSE

/obj/item/clothing/under/rank/centcom/tactical
	name = "tactical centcom uniform"
	desc = "Никакого технорусского."
	icon_state = "military"
	item_state = "military"
	can_adjust = FALSE

/obj/item/clothing/under/rank/centcom/tacticalengi
	name = "tactical engie centcom uniform"
	desc = "\"Я решаю практические проблемы.\""
	icon_state = "military_eng"
	item_state = "military_eng"
	can_adjust = FALSE


/*
* UNIFORMS
*/

/obj/item/clothing/under/rank/centcom/consultant
	name = "CentCom representative's suit"
	desc = "Элегантная униформа представителей ЦентКома на станции: удобные брюки и серебряные знаки различия, обозначающие ранг \"Представитель\"."
	icon_state = "rep"
	item_state = "rep"

/obj/item/clothing/under/rank/centcom/consultant/skirt
	name = "CentCom representative's suitskirt"
	desc = "Элегантная униформа представителей ЦентКома на станции: удобная юбка и серебряные знаки различия, обозначающие ранг \"Представитель\"."
	icon_state = "rep_skirt"
	item_state = "rep_skirt"
	alternate_worn_layer = DRESS_LAYER
