/// Нативные кузнечные версии старых пушек

/obj/item/melee/forge/smith_hammer
	name = "forged smith hammer"
	base_name = "smith hammer"
	forge_overlay_state = "hammerhandle"
	desc = "Тяжёлый кузнечный молот. Годится и для работы, и для драки."
	icon = 'icons/obj/smith.dmi'
	icon_state = "hammer"
	item_state = "hammeron"
	lefthand_file = 'icons/mob/inhands/weapons/hammers_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/hammers_righthand.dmi'
	force = 8
	throwforce = 6
	armour_penetration = 4
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_BELT
	sharpness = SHARP_NONE
	hitsound = 'sound/weapons/genhit.ogg'
	attack_verb = list("бьёт", "дробит")

/obj/item/melee/forge/coghead_club
	name = "forged coghead club"
	base_name = "coghead club"
	forge_overlay_state = "stick"
	desc = "Тяжёлая дубина с навершием-шестернёй. Простое, но злое оружие."
	icon = 'icons/obj/smith.dmi'
	icon_state = "coghead"
	item_state = "hammeron"
	lefthand_file = 'icons/mob/inhands/weapons/hammers_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/hammers_righthand.dmi'
	force = 12
	throwforce = 8
	armour_penetration = 6
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK
	sharpness = SHARP_NONE
	hitsound = 'sound/weapons/genhit.ogg'
	attack_verb = list("дробит", "ломает")

/obj/item/melee/forge/gladius
	name = "forged gladius"
	base_name = "gladius"
	forge_overlay_state = "gladiushilt"
	desc = "Короткий прямой меч. Быстрый и удобный в тесном бою."
	icon = 'icons/obj/smith.dmi'
	icon_state = "gladius"
	item_state = "claymore"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	force = 10
	throwforce = 6
	armour_penetration = 8
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_BELT
	sharpness = SHARP_EDGED
	attack_verb = list("режет", "рубит")

/obj/item/melee/forge/scimitar
	name = "forged scimitar"
	base_name = "scimitar"
	forge_overlay_state = "scimitarhilt"
	desc = "Изогнутый клинок с широкой режущей кромкой."
	icon = 'icons/obj/smith.dmi'
	icon_state = "scimitar"
	item_state = "claymore"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	force = 11
	throwforce = 6
	armour_penetration = 8
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_BELT
	sharpness = SHARP_EDGED
	attack_verb = list("режет", "рубит")

/obj/item/melee/forge/wakizashi
	name = "forged wakizashi"
	base_name = "wakizashi"
	forge_overlay_state = "wakihilt"
	desc = "Короткий японский клинок с хорошим парированием."
	icon = 'icons/obj/smith.dmi'
	icon_state = "waki"
	item_state = "shortsword"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	force = 9
	throwforce = 6
	armour_penetration = 10
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_BELT
	sharpness = SHARP_EDGED
	item_flags = ITEM_CAN_PARRY
	block_parry_data = /datum/block_parry_data/waki
	attack_verb = list("режет", "рубит")

/obj/item/melee/forge/sabre
	name = "forged sabre"
	base_name = "sabre"
	forge_overlay_state = "sabrehilt"
	desc = "Кавалерийская сабля с хорошим пробитием и парированием."
	icon = 'icons/obj/smith.dmi'
	icon_state = "sabre"
	item_state = "claymore"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	force = 11
	throwforce = 6
	armour_penetration = 9
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_BELT
	sharpness = SHARP_EDGED
	item_flags = ITEM_CAN_PARRY
	block_parry_data = /datum/block_parry_data/captain_saber
	hitsound = 'sound/weapons/rapierhit.ogg'
	attack_verb = list("режет", "рубит")

/obj/item/melee/forge/dagger
	name = "forged dagger"
	base_name = "dagger"
	forge_overlay_state = "daggerhilt"
	desc = "Маленький кованый кинжал. Быстрый и хорошо пробивает броню."
	icon = 'icons/obj/smith.dmi'
	icon_state = "dagger"
	item_state = "claymore"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	force = 7
	throwforce = 7
	armour_penetration = 10
	w_class = WEIGHT_CLASS_SMALL
	slot_flags = ITEM_SLOT_BELT
	sharpness = SHARP_POINTY
	attack_verb = list("колет", "режет")

/obj/item/melee/forge/broadsword
	name = "forged broadsword"
	base_name = "broadsword"
	forge_overlay_state = "broadhilt"
	desc = "Широкий двуручный меч. Тяжёлый, но сносит всё на пути."
	icon = 'icons/obj/smith.dmi'
	icon_state = "broadsword"
	item_state = "claymore"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	force = 12
	throwforce = 6
	armour_penetration = 8
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK
	sharpness = SHARP_EDGED
	attack_verb = list("рубит", "режет")

/obj/item/melee/forge/broadsword/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded = force, force_wielded = round(force * 1.8))

/obj/item/melee/forge/broadsword/configure(datum/forge_material/material, new_quality = 0)
	. = ..()
	if(!material)
		return
	var/datum/component/two_handed/grip = GetComponent(/datum/component/two_handed)
	if(grip)
		grip.force_unwielded = force
		grip.force_wielded = min(FORGE_MAX_WEAPON_FORCE, max(force, round(force * 1.8)))
	throwforce = max(1, round(force * 0.5))

/obj/item/melee/forge/nodachi
	name = "forged nodachi"
	base_name = "nodachi"
	forge_overlay_state = "katanahilt"
	desc = "Длинный двуручный японский клинок с хорошим парированием."
	icon = 'icons/obj/smith.dmi'
	icon_state = "katana-s"
	item_state = "katana"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	force = 11
	throwforce = 6
	armour_penetration = 10
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK
	sharpness = SHARP_EDGED
	item_flags = ITEM_CAN_PARRY
	block_parry_data = /datum/block_parry_data/captain_saber
	attack_verb = list("режет", "рубит")

/obj/item/melee/forge/nodachi/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded = force, force_wielded = round(force * 2))

/obj/item/melee/forge/nodachi/configure(datum/forge_material/material, new_quality = 0)
	. = ..()
	if(!material)
		return
	var/datum/component/two_handed/grip = GetComponent(/datum/component/two_handed)
	if(grip)
		grip.force_unwielded = force
		grip.force_wielded = min(FORGE_MAX_WEAPON_FORCE, max(force, round(force * 2)))
	throwforce = max(1, round(force * 0.5))

/obj/item/melee/forge/zweihander
	name = "forged zweihander"
	base_name = "zweihander"
	forge_overlay_state = "zweihilt"
	desc = "Огромный двуручный меч. Медленный, но чудовищно сильный в двух руках."
	icon = 'icons/obj/smith.dmi'
	icon_state = "zwei"
	item_state = "claymore"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	force = 10
	throwforce = 5
	armour_penetration = 6
	w_class = WEIGHT_CLASS_HUGE
	slot_flags = ITEM_SLOT_BACK
	sharpness = SHARP_EDGED
	attack_verb = list("рубит", "режет")

/obj/item/melee/forge/zweihander/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded = force, force_wielded = round(force * 2.5))

/obj/item/melee/forge/zweihander/configure(datum/forge_material/material, new_quality = 0)
	. = ..()
	if(!material)
		return
	var/datum/component/two_handed/grip = GetComponent(/datum/component/two_handed)
	if(grip)
		grip.force_unwielded = force
		grip.force_wielded = min(FORGE_MAX_WEAPON_FORCE, max(force, round(force * 2.5)))
	throwforce = max(1, round(force * 0.5))

/obj/item/melee/forge/javelin
	name = "forged javelin"
	base_name = "javelin"
	forge_overlay_state = "longhandle"
	desc = "Двуручное метательное копьё. Тяжёлое, но летит далеко."
	icon = 'icons/obj/smith.dmi'
	icon_state = "javelin"
	item_state = "claymore"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	force = 10
	throwforce = 20
	armour_penetration = 8
	reach = 2
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK
	sharpness = SHARP_POINTY
	attack_verb = list("колет", "пронзает")

/obj/item/melee/forge/javelin/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded = force, force_wielded = round(force * 1.5))
	AddComponent(/datum/component/jousting)

/obj/item/melee/forge/javelin/configure(datum/forge_material/material, new_quality = 0)
	. = ..()
	if(!material)
		return
	var/datum/component/two_handed/grip = GetComponent(/datum/component/two_handed)
	if(grip)
		grip.force_unwielded = force
		grip.force_wielded = min(FORGE_MAX_WEAPON_FORCE, max(force, round(force * 1.5)))
	throwforce = max(1, round(force * 2))

/obj/item/melee/forge/pike
	name = "forged pike"
	base_name = "pike"
	forge_overlay_state = "longhandle"
	desc = "Очень длинное копьё с увеличенной дистанцией удара."
	icon = 'icons/obj/smith.dmi'
	icon_state = "pike"
	item_state = "claymore"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	force = 10
	throwforce = 2
	armour_penetration = 10
	w_class = WEIGHT_CLASS_HUGE
	slot_flags = ITEM_SLOT_BACK
	reach = 2
	sharpness = SHARP_POINTY
	attack_verb = list("колет", "пронзает")

/obj/item/melee/forge/pike/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded = force, force_wielded = round(force * 1.75))

/obj/item/melee/forge/pike/configure(datum/forge_material/material, new_quality = 0)
	. = ..()
	if(!material)
		return
	var/datum/component/two_handed/grip = GetComponent(/datum/component/two_handed)
	if(grip)
		grip.force_unwielded = force
		grip.force_wielded = min(FORGE_MAX_WEAPON_FORCE, max(force, round(force * 1.75)))
	throwforce = max(1, round(force / 10))

/obj/item/melee/forge/halberd
	name = "forged halberd"
	base_name = "halberd"
	forge_overlay_state = "spearhandle"
	desc = "Древковое оружие с топором и крюком. Сильно в двух руках."
	icon = 'icons/obj/smith.dmi'
	icon_state = "halberd"
	item_state = "claymore"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	force = 12
	throwforce = 4
	armour_penetration = 12
	reach = 2
	w_class = WEIGHT_CLASS_HUGE
	slot_flags = ITEM_SLOT_BACK
	sharpness = SHARP_EDGED
	attack_verb = list("рубит", "режет")

/obj/item/melee/forge/halberd/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded = force, force_wielded = round(force * 2.2))
	AddComponent(/datum/component/jousting)

/obj/item/melee/forge/halberd/configure(datum/forge_material/material, new_quality = 0)
	. = ..()
	if(!material)
		return
	var/datum/component/two_handed/grip = GetComponent(/datum/component/two_handed)
	if(grip)
		grip.force_unwielded = force
		grip.force_wielded = min(FORGE_MAX_WEAPON_FORCE, max(force, round(force * 2.2)))
	throwforce = max(1, round(force / 3))

/obj/item/melee/forge/glaive
	name = "forged glaive"
	base_name = "glaive"
	forge_overlay_state = "longhandle"
	desc = "Длинное древковое оружие с широким лезвием."
	icon = 'icons/obj/smith.dmi'
	icon_state = "glaive"
	item_state = "claymore"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	force = 12
	throwforce = 8
	armour_penetration = 10
	reach = 2
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK
	sharpness = SHARP_EDGED
	attack_verb = list("режет", "рубит")

/obj/item/melee/forge/glaive/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded = force, force_wielded = round(force * 2))
	AddComponent(/datum/component/jousting)

/obj/item/melee/forge/glaive/configure(datum/forge_material/material, new_quality = 0)
	. = ..()
	if(!material)
		return
	var/datum/component/two_handed/grip = GetComponent(/datum/component/two_handed)
	if(grip)
		grip.force_unwielded = force
		grip.force_wielded = min(FORGE_MAX_WEAPON_FORCE, max(force, round(force * 2)))
	throwforce = max(1, force)
