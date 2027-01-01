/obj/item/clothing/wrists/donator/bm
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/hands.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/hands.dmi'

/obj/item/clothing/wrists/donator/bm/modern_watch
	name = "modern watch"
	desc = "Оригинальные часы «Delta-watch XL». Сделаны на Сол-3."
	gender = MALE
	icon_state = "e_watchdog"
	item_state = "e_watchdog"
	body_parts_covered = HAND_LEFT | ARM_LEFT
	attack_verb = list("showed the time to")

/obj/item/clothing/wrists/donator/bm/modern_watch/examine(mob/user)
	. = ..()
	. += "<span class='info'>Station Time: [STATION_TIME_TIMESTAMP("hh:mm:ss", world.time)]"

/obj/item/clothing/wrists/donator/bm/modern_watch/attack(mob/target, mob/user)
	. = ..()
	to_chat(target, "<span class='info'>Station Time: [STATION_TIME_TIMESTAMP("hh:mm:ss", world.time)]")

/obj/item/clothing/wrists/donator/bm/savannah_tailbow
    name = "tailbow"
    desc = "Нарядный бант на хвост для вашего сладкого котика."
    icon_state = "tailbow"
