/obj/item/crowbar
	name = "pocket crowbar"
	desc = "Небольшой ломик. Этот удобный инструмент пригодится во многих случаях, например, для снятия напольной плитки или открытия дверей без электропитания."
	icon = 'icons/obj/tools.dmi'
	icon_state = "crowbar"
	lefthand_file = 'icons/mob/inhands/equipment/tools_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/tools_righthand.dmi'
	usesound = 'sound/items/crowbar.ogg'
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BELT
	item_flags = SURGICAL_TOOL
	force = 5
	throwforce = 7
	w_class = WEIGHT_CLASS_SMALL
	custom_materials = list(/datum/material/iron=50)
	drop_sound = 'sound/items/handling/crowbar_drop.ogg'
	pickup_sound = 'sound/items/handling/crowbar_pickup.ogg'

	attack_verb = list("attacked", "bashed", "battered", "bludgeoned", "whacked")
	tool_behaviour = TOOL_CROWBAR
	toolspeed = 1
	armor_type = /datum/armor/tools_and_misc

	wound_bonus = 7
	bare_wound_bonus = 8

/obj/item/crowbar/suicide_act(mob/user)
	user.visible_message("<span class='suicide'>[user] is beating themself to death with [src]! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	playsound(loc, 'sound/weapons/genhit.ogg', 50, 1, -1)
	return (BRUTELOSS)

/obj/item/crowbar/red
	icon_state = "crowbar_red"
	force = 8

/obj/item/crowbar/red/sec
	icon_state = "crowbar_sec"
	item_state = "crowbar_sec"

/obj/item/crowbar/brass
	name = "brass crowbar"
	desc = "Латунный лом. На ощупь он слегка теплый."
	resistance_flags = FIRE_PROOF | ACID_PROOF
	icon_state = "crowbar_clock"
	toolspeed = 0.5

/obj/item/crowbar/brass/family
	toolspeed = 1

/obj/item/crowbar/ashwalker
	name = "bone crowbar"
	desc = "Простейший лом из костей."
	icon = 'icons/obj/mining.dmi'
	icon_state = "crowbar_bone"
	toolspeed = 0.75

/obj/item/crowbar/bronze
	name = "bronze plated crowbar"
	desc = "Лом с бронзовым покрытием."
	icon_state = "crowbar_brass"
	toolspeed = 0.95

/obj/item/crowbar/abductor
	name = "alien crowbar"
	desc = "Лом из твёрдого света. Кажется, он сам всё поддевает, не требуя никаких усилий."
	icon = 'icons/obj/abductor.dmi'
	usesound = 'sound/weapons/sonic_jackhammer.ogg'
	icon_state = "crowbar"
	toolspeed = 0.1

/obj/item/crowbar/large
	name = "crowbar"
	desc = "Это большой лом. Он не помещается в карманы, потому что он большой."
	force = 12
	w_class = WEIGHT_CLASS_NORMAL
	throw_speed = 3
	throw_range = 3
	custom_materials = list(/datum/material/iron=70)
	icon_state = "crowbar_large"
	item_state = "crowbar"
	toolspeed = 0.5

/obj/item/crowbar/large/get_belt_overlay()
	return mutable_appearance('icons/obj/clothing/belt_overlays.dmi', "crowbar")

/obj/item/crowbar/large/heavy
	name = "heavy crowbar"
	desc = "Это большой лом. Он не помещается в карманы, потому что он большой. Он кажется странно тяжелым.."
	force = 14 // BLUEMOON - HEAVY_CROWBAR_DAMAGE_CHANGE - EDIT (было 20)
	icon_state = "crowbar_powergame"

/obj/item/crowbar/cyborg
	name = "hydraulic crowbar"
	desc = "Компактный, но мощный гидравлический инструмент для взлома. Заменяет лом у строительных киборгов."
	icon = 'icons/obj/items_cyborg.dmi'
	icon_state = "crowbar_cyborg"
	usesound = 'sound/items/jaws_pry.ogg'
	force = 10
	toolspeed = 0.5

/obj/item/crowbar/power
	name = "jaws of life"
	desc = "Спасательный гидравлический инструмент, уменьшенный с помощью магии науки. Оснащён насадкой для взлома."
	icon_state = "jaws_pry"
	item_state = "jawsoflife"
	lefthand_file = 'modular_sand/icons/mob/inhands/equipment/tools_lefthand.dmi'
	righthand_file = 'modular_sand/icons/mob/inhands/equipment/tools_righthand.dmi'
	custom_materials = list(/datum/material/iron=150,/datum/material/silver=50,/datum/material/titanium=25)
	usesound = 'sound/items/jaws_pry.ogg'
	force = 15
	toolspeed = 0.25
	can_force_powered = TRUE

/obj/item/crowbar/power/get_belt_overlay()
	return mutable_appearance('icons/obj/clothing/belt_overlays.dmi', item_state, layer = (FLOAT_LAYER + 0.01))

/obj/item/crowbar/power/syndicate
	name = "Syndicate jaws of life"
	desc = "Переработанная карманная копия стандартного спасательного гидравлического инструмента НаноТрейзен. В режиме лома позволяет силой открывать шлюзы."
	icon = 'icons/obj/tools.dmi'
	icon_state = "jaws_syndie_pry"
	item_state = "jawsoflife_syndi"
	force = 20
	toolspeed = 0.20

// Fix of sprite change
/obj/item/crowbar/power/syndicate/attack_self(mob/user)
	playsound(get_turf(user), 'sound/items/change_jaws.ogg', 50, 1)
	var/obj/item/wirecutters/power/syndicate/cutjaws = new /obj/item/wirecutters/power/syndicate(drop_location())
	cutjaws.name = name
	to_chat(user, "<span class='notice'>You attach the cutting jaws to [src].</span>")
	qdel(src)
	user.put_in_active_hand(cutjaws)

/obj/item/crowbar/power/suicide_act(mob/user)
	user.visible_message("<span class='suicide'>[user] is putting [user.ru_ego()] head in [src], it looks like [user.p_theyre()] trying to commit suicide!</span>")
	playsound(loc, 'sound/items/jaws_pry.ogg', 50, 1, -1)
	return (BRUTELOSS)

/obj/item/crowbar/power/attack_self(mob/user)
	playsound(get_turf(user), 'sound/items/change_jaws.ogg', 50, 1)
	var/obj/item/wirecutters/power/cutjaws = new /obj/item/wirecutters/power(drop_location())
	cutjaws.name = name
	to_chat(user, "<span class='notice'>You attach the cutting jaws to [src].</span>")
	qdel(src)
	user.put_in_active_hand(cutjaws)

/obj/item/crowbar/advanced
	name = "advanced crowbar"
	desc = "Почти удавшаяся попытка учёных воспроизвести лом похитителей. Использует ту же технологию, но рукоятка не вполне справляется с нагрузкой."
	icon = 'icons/obj/advancedtools.dmi'
	usesound = 'sound/weapons/sonic_jackhammer.ogg'
	icon_state = "adv_crowbar"
	toolspeed = 0.2
// BLUEMOON ADD START black skin
	unique_reskin = list(
		"Carbonized" = list(
			RESKIN_ICON_STATE = "adv_crowbar_black",
		),
		"Titanium" = list(
			RESKIN_ICON_STATE = "adv_crowbar",
		)
	)
// BLUEMOON ADD END

