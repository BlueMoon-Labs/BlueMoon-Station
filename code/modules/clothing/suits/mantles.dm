//Mantles!

/obj/item/clothing/neck/mantle
	name = "mantle"
	desc = "Тяжелая стеганая мантия согреет плечи и сделает ее стильной."
	icon = 'icons/obj/clothing/cloaks.dmi'
	icon_state = "mantle"
	body_parts_covered = CHEST | ARMS
	cold_protection = CHEST | ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT

/obj/item/clothing/neck/mantle/regal
	name = "regal shawl"
	desc = "Роскошная шаль для знати, изготовленная из высококачественных материалов."
	icon_state = "regal_mantle"

/obj/item/clothing/neck/mantle/old
	name = "old scarf"
	desc = "Рваная тканевая накидка, выцветшая с годами. Слабо пахнет сигарами."
	icon_state = "old_mantle"

/obj/item/clothing/neck/mantle/cowboy
	name = "old wrappings"
	desc = "Куча сшитой одежды с прикрывающими ее бинтами."
	icon_state = "cowboy_mantle"

//Mantles of the heads

/obj/item/clothing/neck/mantle/captain
	name = "captain's mantle"
	desc = "Образец моды для правящей элиты. Защитите свою верхнюю половину стильно."
	icon_state = "capmantle"

/obj/item/clothing/neck/mantle/chief_engineer
	name = "chief engineer's mantle"
	desc = "Изящный, авторитетный плащ, созданный для главного инженера."
	icon_state = "cemantle"

/obj/item/clothing/neck/mantle/chief_medical_officer
	name = "chief medical officer's mantle"
	desc = "Впитывающее чистое покрывало на плечах главного врача."
	icon_state = "cmomantle"

/obj/item/clothing/neck/mantle/head_of_security
	name = "head of security's mantle"
	desc = "Плащ, который носит начальник службы безопасности. Осмелитесь ли вы принять их мантию?"
	icon_state = "hosmantle"

/obj/item/clothing/neck/mantle/head_of_personnel
	name = "head of personnel's mantle"
	desc = "Плащ для руководителя личного состава. Он удивительно хорошо сохранился."
	icon_state = "hopmantle"

//Research Director
/obj/item/clothing/neck/mantle/research_director
	name = "research director's mantle"
	desc = "Твидовая мантия директора по исследованиям. Пахнет наукой."
	icon_state = "rdmantle"

/obj/item/clothing/neck/mantle/New()
	..()
	AddComponent(/datum/component/spraycan_paintable)
	START_PROCESSING(SSobj, src)
	update_icon()
