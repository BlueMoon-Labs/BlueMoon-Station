/obj/item/clothing/underwear/shirt
	name = "shirt"
	desc = "Рубашка."
	icon_state = "undershirt"
	under_type = /obj/item/clothing/underwear/shirt
	body_parts_covered = CHEST | ARMS
	slot_flags = ITEM_SLOT_SHIRT
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON

// please make sure they're sorted alphabetically and categorized, above is the only exception

/obj/item/clothing/underwear/shirt/alien
	name = "alien shirt"
	desc = "Я ни о чем не жалею."
	icon_state = "undershirt_alien"

/obj/item/clothing/underwear/shirt/band
	name = "band shirt"
	icon_state = "undershirt_band"

/obj/item/clothing/underwear/shirt/bee
	name = "bee shirt"
	desc = "Будь собой, пчёлка!"
	icon_state = "undershirt_bee"

/obj/item/clothing/underwear/shirt/corset
	slot_flags = ITEM_SLOT_TOP
	name = "corset"
	desc = "Поддерживающая одежда, которую носят для придания туловищу желаемой формы (обычно более узкой талии или более пышных бёдер) в эстетических или медицинских целях, а также для поддержки груди."
	body_parts_covered = CHEST
	icon_state = "corset"

/obj/item/clothing/underwear/shirt/bluejersey
	name = "blue jersey shirt"
	icon_state = "undershirt_bluejersey"

/obj/item/clothing/underwear/shirt/bowling
	name = "red bowling shirt"
	icon_state = "undershirt_bowling_red"

/obj/item/clothing/underwear/shirt/bowling/cyan
	name = "cyan bowling shirt"
	icon_state = "undershirt_bowling_cyan"

/obj/item/clothing/underwear/shirt/bowling/grey
	name = "grey bowling shirt"
	icon_state = "undershirt_bowling_grey"

/obj/item/clothing/underwear/shirt/bowling/pink
	name = "pink bowling shirt"
	icon_state = "undershirt_bowling_pink"

/obj/item/clothing/underwear/shirt/bra
	slot_flags = ITEM_SLOT_TOP
	name = "bra"
	desc = "Бюстгальтер."
	body_parts_covered = CHEST
	icon_state = "bra"

/obj/item/clothing/underwear/shirt/bra/alt
	name = "bra (alt)"
	icon_state = "bra_alt"

/obj/item/clothing/underwear/shirt/bra/babydoll
	name = "babydoll"
	desc = "Ночная сорочка в стиле бэби-долл."
	icon_state = "babydoll"

/obj/item/clothing/underwear/shirt/bra/beekini
	name = "bee-kini bra"
	desc = "Жуж-жуж."
	icon_state = "bra_bee-kini"

/obj/item/clothing/underwear/shirt/bra/bikini
	name = "bikini"
	desc = "Бикини."
	body_parts_covered = CHEST | GROIN
	icon_state = "swimming"

/obj/item/clothing/underwear/shirt/bra/bikini/swimsuit
	name = "polychromic swimsuit"
	icon_state = "swimsuit"
	icon = 'modular_bluemoon/icons/obj/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	desc = "Идеально скроенный купальник, облегающий тело и не сковывающий вас ни в каких движениях."

/obj/item/clothing/underwear/shirt/bra/bikini/swimsuit/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#FFFFFF", "#FFFFFF"), 2, names = list("Main", "Collar"))

/obj/item/clothing/underwear/shirt/bra/bikini/swimsuit/alt
	name = "polychromic slim swimsuit"
	icon_state = "swimsuit_alt"

/obj/item/clothing/underwear/shirt/bra/bikini/swimsuit/horny
	name = "polychromic slim~ swimsuit"
	icon_state = "swimsuit_horny_alt"
	desc = "Идеально скроенный купальник, облегающий тело и не сковывающий ни в каких движениях... С дополнительным нижним креплением... Не думаю, что его можно правильно надеть, не вставив встроенную пробку."

/obj/item/clothing/underwear/shirt/bra/bikini/black
	name = "black bikini"
	icon_state = "swimming_black"

/obj/item/clothing/underwear/shirt/bra/bikini/blue
	name = "blue bikini"
	icon_state = "swimming_blue"

/obj/item/clothing/underwear/shirt/bra/bikini/red
	name = "red bikini"
	icon_state = "swimming_red"

/obj/item/clothing/underwear/shirt/top
	name = "top"
	desc = "Топ."
	slot_flags = ITEM_SLOT_TOP

/obj/item/clothing/underwear/shirt/top/bra_binder
	name = "Bra (binder)"
	icon_state = "bra_binder"
	body_parts_covered = CHEST

/obj/item/clothing/underwear/shirt/top/bra_binder/strapless
	name = "Bra (binder, strapless)"
	icon_state = "bra_binder_strapless"

/obj/item/clothing/underwear/shirt/bra/commie
	name = "commie bra"
	desc = "Захватить груди производства."
	icon_state = "bra_commie"

/obj/item/clothing/underwear/shirt/bra/fishnet
	name = "fishnet bra"
	icon_state = "bra_fishnet"

/obj/item/clothing/underwear/shirt/bra/fishnet/sleeves
	name = "sleeved fishnet bra"
	body_parts_covered = CHEST | ARMS
	icon_state = "bra_fishnet_sleeves"

/obj/item/clothing/underwear/shirt/bra/fishnet/sleeves/gloves
	name = "gloved fishnet bra"
	body_parts_covered = CHEST | ARMS | HANDS
	icon_state = "bra_fishnet_gloves"

/obj/item/clothing/underwear/shirt/bra/halterneck
	name = "halterneck bra"
	icon_state = "bra_halterneck"

/obj/item/clothing/underwear/shirt/bra/lizared
	name = "LIZARED Top"
	icon_state = "bra_LIZARED"

/obj/item/clothing/underwear/shirt/bra/kinky
	name = "kinky bra"
	desc = "Развратно."
	icon_state = "bra_kinky"

/obj/item/clothing/underwear/shirt/bra/neko
	name = "neko bra"
	desc = "В фаворе у кошко-\"девочек\"."
	icon_state = "bra_neko"

/obj/item/clothing/underwear/shirt/bra/sports
	name = "sports bra"
	icon_state = "bra_sports"

/obj/item/clothing/underwear/shirt/bra/sports/alt
	name = "sports bra (alt)"
	icon_state = "bra_sports_alt"

/obj/item/clothing/underwear/shirt/bra/strapless
	name = "strapless bra"
	icon_state = "bra_strapless"

/obj/item/clothing/underwear/shirt/bra/strapless/alt
	name = "strapless bra (alt)"
	icon_state = "bra_strapless_alt"

/obj/item/clothing/underwear/shirt/bra/striped
	name = "striped bra"
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "bra_striped"

/obj/item/clothing/underwear/shirt/bra/swimming
	name = "swimming bra"
	icon_state = "bra_swimming"

/obj/item/clothing/underwear/shirt/bra/swimming/alt
	name = "swimming bra (alt)"
	icon_state = "bra_swimming_alt"

/obj/item/clothing/underwear/shirt/bra/thin
	name = "thin bra"
	icon_state = "bra_thin"

/obj/item/clothing/underwear/shirt/bra/tubetop
	name = "tubetop bra"
	icon_state = "bra_tubetop"

/obj/item/clothing/underwear/shirt/bra/uk
	name = "uk bra"
	desc = "У тебя есть лицензия на эти сиськи?"
	icon_state = "bra_uk"

/obj/item/clothing/underwear/shirt/bra/usa
	name = "usa bra"
	desc = "Далеко не так свободно, как дать им подпрыгивать без поддержки."
	icon_state = "bra_assblastusa"

/obj/item/clothing/underwear/shirt/clown
	name = "clown shirt"
	desc = "ХОНК!"
	icon_state = "undershirt_clown"

/obj/item/clothing/underwear/shirt/commie
	name = "commie shirt"
	icon_state = "undershirt_commie"

/obj/item/clothing/underwear/shirt/cowboy
	name = "cowboy shirt"
	desc = "Йи-ха!"
	icon_state = "undershirt_cowboy"

/obj/item/clothing/underwear/shirt/cowboy/navy
	name = "navy cowboy shirt"
	icon_state = "undershirt_cowboy_navy"

/obj/item/clothing/underwear/shirt/cowboy/red
	name = "red cowboy shirt"
	icon_state = "undershirt_cowboy_red"

/obj/item/clothing/underwear/shirt/cowboy/short
	name = "short sleeved cowboy shirt"
	icon_state = "undershirt_cowboy_short"

/obj/item/clothing/underwear/shirt/cowboy/short/navy
	name = "short sleeved navy cowboy shirt"
	icon_state = "undershirt_cowboy_short_navy"

/obj/item/clothing/underwear/shirt/cowboy/short/red
	name = "short sleeved red cowboy shirt"
	icon_state = "undershirt_cowboy_short_red"

/obj/item/clothing/underwear/shirt/cowboy/short/white
	name = "short sleeved white cowboy shirt"
	icon_state = "undershirt_cowboy_short_white"

/obj/item/clothing/underwear/shirt/cowboy/white
	name = "white cowboy shirt"
	icon_state = "undershirt_cowboy_white"

/obj/item/clothing/underwear/shirt/ian
	name = "ian shirt"
	icon_state = "undershirt_ian"

/obj/item/clothing/underwear/shirt/ilovent
	name = "\"I love NT\" shirt"
	icon_state = "undershirt_ilovent"

/obj/item/clothing/underwear/shirt/long
	name = "longsleeved shirt"
	body_parts_covered = CHEST | ARMS
	icon_state = "undershirt_long"

/obj/item/clothing/underwear/shirt/long/striped
	name = "striped longsleeved shirt"
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "undershirt_long_striped"

/obj/item/clothing/underwear/shirt/long/striped/blue
	name = "blue striped longsleeved shirt"
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "undershirt_long_striped_blue"

/obj/item/clothing/underwear/shirt/lover
	name = "lover shirt"
	icon_state = "undershirt_lover"

/obj/item/clothing/underwear/shirt/matroska
	name = "matroska shirt"
	icon_state = "undershirt_matroska"

/obj/item/clothing/underwear/shirt/meat
	name = "meat shirt"
	icon_state = "undershirt_meat"

/obj/item/clothing/underwear/shirt/nano
	name = "NT shirt"
	icon_state = "undershirt_nano"

/obj/item/clothing/underwear/shirt/peace
	name = "peace shirt"
	icon_state = "undershirt_peace"

/obj/item/clothing/underwear/shirt/pogoman
	name = "pogoman shirt"
	icon_state = "undershirt_pogoman"

/obj/item/clothing/underwear/shirt/polo
	name = "polo shirt"
	icon_state = "undershirt_polo"

/obj/item/clothing/underwear/shirt/question
	name = "question shirt"
	icon_state = "undershirt_question"

/obj/item/clothing/underwear/shirt/redjersey
	name = "red jersey shirt"
	icon_state = "undershirt_redjersey"

/obj/item/clothing/underwear/shirt/shortsleeve
	name = "shortsleeve shirt"
	body_parts_covered = CHEST
	icon_state = "undershirt_short"

/obj/item/clothing/underwear/shirt/skull
	name = "skull shirt"
	icon_state = "undershirt_skull"

/obj/item/clothing/underwear/shirt/sportblue
	name = "blue sports shirt"
	icon_state = "undershirt_sport_blue"

/obj/item/clothing/underwear/shirt/sportgreen
	name = "green sports shirt"
	icon_state = "undershirt_sport_green"

/obj/item/clothing/underwear/shirt/sportred
	name = "red sports shirt"
	icon_state = "undershirt_sport_red"

/obj/item/clothing/underwear/shirt/ss13
	name = "SS13 shirt"
	icon_state = "undershirt_ss13"

/obj/item/clothing/underwear/shirt/striped
	name = "striped shirt"
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "undershirt_striped"

/obj/item/clothing/underwear/shirt/tanktop
	name = "tanktop shirt"
	body_parts_covered = CHEST
	icon_state = "undershirt_tanktop"

/obj/item/clothing/underwear/shirt/tanktop/alt
	name = "tanktop shirt (alt)"
	icon_state = "undershirt_tanktop_alt"

/obj/item/clothing/underwear/shirt/tanktop/fire
	name = "fire tanktop shirt"
	icon_state = "undershirt_tanktop_fire"

/obj/item/clothing/underwear/shirt/tanktop/midriff
	slot_flags = ITEM_SLOT_TOP
	name = "midriff tanktop shirt"
	icon_state = "undershirt_tanktop_midriff"

/obj/item/clothing/underwear/shirt/tanktop/midriff/alt
	name = "midriff tanktop shirt (alt)"
	icon_state = "undershirt_tanktop_midriff_alt"

/obj/item/clothing/underwear/shirt/tanktop/rainbow
	name = "rainbow tanktop shirt"
	icon_state = "undershirt_tanktop_rainbow"

/obj/item/clothing/underwear/shirt/tanktop/striped
	name = "striped tanktop shirt"
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "undershirt_tanktop_striped"

/obj/item/clothing/underwear/shirt/tanktop/sun
	name = "sun tanktop shirt"
	icon_state = "undershirt_tanktop_sun"

/obj/item/clothing/underwear/shirt/tiedye
	name = "tiedye shirt"
	icon_state = "undershirt_tiedye"

/obj/item/clothing/underwear/shirt/top/shibari
	name = "Shibari Ropes"
	body_parts_covered = CHEST
	icon_state = "shibari"

/obj/item/clothing/underwear/shirt/top/shibari_sleeved
	name = "Shibari Ropes - sleeves"
	icon_state = "shibari_sleeves"

/obj/item/clothing/underwear/shirt/uk
	name = "uk shirt"
	desc = "У меня заканчиваются британские шутки."
	icon_state = "undershirt_uk"

/obj/item/clothing/underwear/shirt/usa
	name = "usa shirt"
	desc = "Свобода и ожирение."
	icon_state = "undershirt_assblastusa"
