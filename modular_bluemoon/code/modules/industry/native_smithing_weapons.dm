/// Нативные кузнечные версии старых пушек

/obj/item/melee/forge/smith_hammer
	name = "forged smith hammer"
	base_name = "smith hammer"
	desc = "Тяжёлый кузнечный молот. Годится и для работы, и для драки."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "hammer"
	legacy_state = "legacy_forge_smith_hammer"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "hammerhandle"
	force = 8
	throwforce = 6
	armour_penetration = 4
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_SUITSTORE
	sharpness = SHARP_NONE
	hitsound = 'sound/weapons/genhit.ogg'
	attack_verb = list("бьёт", "дробит")

/obj/item/melee/forge/coghead_club
	name = "forged coghead club"
	base_name = "coghead club"
	desc = "Тяжёлая дубина с навершием-шестернёй. Простое, но злое оружие."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "coghead"
	legacy_state = "legacy_forge_coghead_club"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "stick"
	force = 12
	throwforce = 8
	armour_penetration = 6
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_SUITSTORE
	sharpness = SHARP_NONE
	hitsound = 'sound/weapons/genhit.ogg'
	attack_verb = list("дробит", "ломает")

/obj/item/melee/forge/gladius
	name = "forged gladius"
	base_name = "gladius"
	desc = "Короткий прямой меч. Быстрый и удобный в тесном бою."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "gladius"
	legacy_state = "legacy_forge_gladius"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "gladiushilt"
	force = 10
	throwforce = 6
	armour_penetration = 8
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_SUITSTORE
	sharpness = SHARP_EDGED
	attack_verb = list("режет", "рубит")

/obj/item/melee/forge/scimitar
	name = "forged scimitar"
	base_name = "scimitar"
	desc = "Изогнутый клинок с широкой режущей кромкой."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "scimitar"
	legacy_state = "legacy_forge_scimitar"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "scimitarhilt"
	force = 11
	throwforce = 6
	armour_penetration = 8
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_SUITSTORE
	sharpness = SHARP_EDGED
	attack_verb = list("режет", "рубит")

/obj/item/melee/forge/wakizashi
	name = "forged wakizashi"
	base_name = "wakizashi"
	desc = "Короткий японский клинок с хорошим парированием."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "waki"
	legacy_state = "legacy_forge_wakizashi"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "wakihilt"
	force = 9
	throwforce = 6
	armour_penetration = 10
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_SUITSTORE
	sharpness = SHARP_EDGED
	item_flags = ITEM_CAN_PARRY
	block_parry_data = /datum/block_parry_data/waki
	attack_verb = list("режет", "рубит")

/obj/item/melee/forge/sabre
	name = "forged sabre"
	base_name = "sabre"
	desc = "Кавалерийская сабля с хорошим пробитием и парированием."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "sabre"
	legacy_state = "legacy_forge_sabre"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "sabrehilt"
	force = 11
	throwforce = 6
	armour_penetration = 9
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_SUITSTORE
	sharpness = SHARP_EDGED
	item_flags = ITEM_CAN_PARRY
	block_parry_data = /datum/block_parry_data/captain_saber
	hitsound = 'sound/weapons/rapierhit.ogg'
	attack_verb = list("режет", "рубит")

/obj/item/melee/forge/dagger
	name = "forged dagger"
	base_name = "dagger"
	desc = "Маленький кованый кинжал. Быстрый и хорошо пробивает броню."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "dagger"
	legacy_state = "legacy_forge_dagger"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "daggerhilt"
	force = 7
	throwforce = 7
	armour_penetration = 10
	w_class = WEIGHT_CLASS_SMALL
	slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_SUITSTORE
	sharpness = SHARP_POINTY
	attack_verb = list("колет", "режет")

/obj/item/melee/forge/broadsword
	name = "forged broadsword"
	base_name = "broadsword"
	desc = "Широкий двуручный меч. Тяжёлый, но сносит всё на пути."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "broadsword"
	legacy_state = "legacy_forge_broadsword"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "broadhilt"
	force = 12
	throwforce = 6
	armour_penetration = 8
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_SUITSTORE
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
	desc = "Длинный двуручный японский клинок с хорошим парированием."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "nodachi"
	legacy_state = "legacy_forge_nodachi"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "katanahilt"
	legacy_icon_state = "katana-s"
	force = 11
	throwforce = 6
	armour_penetration = 10
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_SUITSTORE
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
	desc = "Огромный двуручный меч. Медленный, но чудовищно сильный в двух руках."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "zwei"
	legacy_state = "legacy_forge_zweihander"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "zweihilt"
	force = 10
	throwforce = 5
	armour_penetration = 6
	w_class = WEIGHT_CLASS_HUGE
	slot_flags = ITEM_SLOT_SUITSTORE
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
	desc = "Двуручное метательное копьё. Тяжёлое, но летит далеко."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "javelin"
	legacy_state = "legacy_forge_javelin"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "longhandle"
	force = 10
	throwforce = 20
	armour_penetration = 8
	reach = 2
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_SUITSTORE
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
	desc = "Очень длинное копьё с увеличенной дистанцией удара."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "pike"
	legacy_state = "legacy_forge_pike"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "longhandle"
	force = 10
	throwforce = 2
	armour_penetration = 10
	w_class = WEIGHT_CLASS_HUGE
	slot_flags = ITEM_SLOT_SUITSTORE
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
	desc = "Древковое оружие с топором и крюком. Сильно в двух руках."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "halberd"
	legacy_state = "legacy_forge_halberd"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "spearhandle"
	force = 12
	throwforce = 4
	armour_penetration = 12
	reach = 2
	w_class = WEIGHT_CLASS_HUGE
	slot_flags = ITEM_SLOT_SUITSTORE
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
	desc = "Длинное древковое оружие с широким лезвием."
	icon = 'modular_bluemoon/icons/obj/smith/redmoon_weapons32.dmi'
	icon_state = "glaive"
	legacy_state = "legacy_forge_glaive"
	legacy_icon = 'icons/obj/smith.dmi'
	legacy_overlay_state = "longhandle"
	force = 12
	throwforce = 8
	armour_penetration = 10
	reach = 2
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_SUITSTORE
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
