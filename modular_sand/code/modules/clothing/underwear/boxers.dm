/obj/item/clothing/underwear/briefs
	name = "briefs"
	desc = "Без белья не останетесь."
	icon_state = "briefs"
	under_type = /obj/item/clothing/underwear/briefs
	body_parts_covered = GROIN
	slot_flags = ITEM_SLOT_UNDERWEAR
	var/worn_by_captain = FALSE

/obj/item/clothing/underwear/briefs/examine(mob/user)
	. = ..()
	if(worn_by_captain)
		. += "<b>Это однозначно <i>те самые</i> ношенные трусы капитана!</b>" // ты узнаешь их из тысячи...

/obj/item/clothing/underwear/briefs/equipped(mob/user, slot)
	. = ..()
	if((user.job == "Captain") && (slot == slot_flags))
		worn_by_captain = TRUE

// please make sure they're sorted alphabetically and categorized, above is the only exception

/obj/item/clothing/underwear/briefs/boxer_briefs //this typepath jesus
	name = "boxer briefs"
	icon_state = "boxer_briefs"

/obj/item/clothing/underwear/briefs/boxers
	name = "boxers"
	icon_state = "boxers"

/obj/item/clothing/underwear/briefs/boxers/bee_shorts
	name = "bee shorts"
	desc = "Это модно..."
	icon_state = "bee_shorts"

/obj/item/clothing/underwear/briefs/boxers/commie
	name = "commie boxers"
	desc = "Захватить средства воспроизводства."
	icon_state = "boxers_commie"

/obj/item/clothing/underwear/briefs/boxers/heart
	name = "heart boxers"
	icon_state = "boxers_heart"

/obj/item/clothing/underwear/briefs/boxers/long
	name = "long boxers"
	icon_state = "boxers_long"

/obj/item/clothing/underwear/briefs/boxers/striped
	name = "striped boxers"
	icon_state = "boxers_striped"

/obj/item/clothing/underwear/briefs/boxers/uk
	name = "uk boxers"
	desc = "У тебя есть лицензия на этот член?"
	icon_state = "boxers_uk"

/obj/item/clothing/underwear/briefs/boxers/usa
	name = "usa boxers"
	desc = "Не так свободно, как без трусов."
	icon_state = "boxers_assblastusa"

/obj/item/clothing/underwear/briefs/jockstrap
	name = "jockstrap"
	icon_state = "jockstrap"

/obj/item/clothing/underwear/briefs/mankini
	name = "mankini"
	desc = "Развратно."
	icon_state = "mankini"

/obj/item/clothing/underwear/briefs/panties
	name = "panties"
	desc = "Трусики."
	body_parts_covered = GROIN
	icon_state = "panties"

/obj/item/clothing/underwear/briefs/panties/alt
	name = "panties (alt)"
	icon_state = "panties_alt"

/obj/item/clothing/underwear/briefs/panties/beekini
	name = "bee-kini panties"
	icon_state = "panties_bee-kini"

/obj/item/clothing/underwear/briefs/panties/commie
	name = "commie panties"
	desc = "Захватить средства воспроизводства."
	icon_state = "panties_commie"

/obj/item/clothing/underwear/briefs/panties/fishnet
	name = "fishnet panties"
	desc = "Они особо ничего не скрывают..."
	icon_state = "panties_fishnet"

/obj/item/clothing/underwear/briefs/panties/kinky
	name = "kinky panties"
	icon_state = "panties_kinky"

/obj/item/clothing/underwear/briefs/panties/neko
	name = "neko panties"
	desc = "В фаворе у кошко-\"девочек\"."
	icon_state = "panties_neko"

/obj/item/clothing/underwear/briefs/panties/slim
	name = "slim panties"
	icon_state = "panties_slim"

/obj/item/clothing/underwear/briefs/panties/lizared
	name = "LIZARED panties"
	icon_state = "panties_LIZARED"

/obj/item/clothing/underwear/briefs/panties/striped
	name = "striped panties"
	icon_state = "panties_striped"

/obj/item/clothing/underwear/briefs/panties/swimming
	name = "swimming panties"
	icon_state = "panties_swimming"

/obj/item/clothing/underwear/briefs/panties/thin
	name = "thin panties"
	icon_state = "panties_slim"

/obj/item/clothing/underwear/briefs/panties/thong
	name = "thong"
	desc = "Более откровенно, чем обычные трусики."
	icon_state = "thong"

/obj/item/clothing/underwear/briefs/panties/thong/babydoll
	name = "babydoll thong"
	icon_state = "thong_babydoll"

/obj/item/clothing/underwear/briefs/panties/uk
	name = "uk panties"
	desc = "Вставьте сюда шутку о лицензии."
	icon_state = "panties_uk"

/obj/item/clothing/underwear/briefs/panties/usa
	name = "usa panties"
	desc = "Далеко не так свободно, как совсем без трусиков."
	icon_state = "panties_assblastusa"
