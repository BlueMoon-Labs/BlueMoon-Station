//Mantles!

/obj/item/clothing/neck/mantle
	name = "mantle"
	desc = "Тяжёлая стёганая накидка, чтобы плечам было тепло и стильно."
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
	desc = "Куча сшитой одежды, поверх которой намотаны бинты."
	icon_state = "cowboy_mantle"

//Mantles of the heads

/obj/item/clothing/neck/mantle/captain
	name = "captain's mantle"
	desc = "Модный предмет для правящей элиты. Стильно защищает верхнюю половину тела."
	icon_state = "capmantle"

/obj/item/clothing/neck/mantle/chief_engineer
	name = "chief engineer's mantle"
	desc = "Стильный представительный плащ для главного инженера."
	icon_state = "cemantle"

/obj/item/clothing/neck/mantle/chief_medical_officer
	name = "chief medical officer's mantle"
	desc = "Чистая впитывающая накидка на плечах главного врача."
	icon_state = "cmomantle"

/obj/item/clothing/neck/mantle/head_of_security
	name = "head of security's mantle"
	desc = "Накидка начальника службы безопасности. Осмелитесь ли вы примерить его мантию и взять на себя его обязанности?"
	icon_state = "hosmantle"

/obj/item/clothing/neck/mantle/head_of_personnel
	name = "head of personnel's mantle"
	desc = "Плащ главы персонала. Удивительно ухоженный."
	icon_state = "hopmantle"

//Research Director
/obj/item/clothing/neck/mantle/research_director
	name = "research director's mantle"
	desc = "Твидовая накидка научного руководителя. Пахнет наукой."
	icon_state = "rdmantle"

/obj/item/clothing/neck/mantle/New()
	..()
	AddComponent(/datum/component/spraycan_paintable)
	START_PROCESSING(SSobj, src)
	update_icon()
