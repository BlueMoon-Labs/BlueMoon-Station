/obj/item/clothing/accessory/ring
	name = "gold ring"
	desc = "Крошечное золотое кольцо размером с палец."
	gender = NEUTER
	w_class = WEIGHT_CLASS_TINY
	slot_flags = ITEM_SLOT_ACCESSORY | ITEM_SLOT_GLOVES
	accessory_slot = ITEM_SLOT_GLOVES
	slot_equipment_priority = list(ITEM_SLOT_ACCESSORY, ITEM_SLOT_GLOVES, ITEM_SLOT_BACKPACK)
	icon = 'icons/obj/ring.dmi'
	mob_overlay_icon = 'icons/mob/clothing/hands.dmi'
	icon_state = "ringgold"
	item_state = "gring"
	strip_delay = 40
	/// Here as a reminder, do not add this, unsupported.
	above_suit = FALSE
	var/transfer_prints = TRUE // ахуеть кольца пальчиков не оставляли
	var/transfer_blood = 0
	var/strip_mod = 1
	var/strip_silence = FALSE

/obj/item/clothing/accessory/ring/suicide_act(mob/living/carbon/user)
	user.visible_message("<span class='suicide'>\[user] is putting the [src] in [user.ru_ego()] mouth! It looks like [user] is trying to choke on the [src]!</span>")
	return OXYLOSS

/obj/item/clothing/accessory/ring/attack_self(mob/user)
	user.visible_message("<span class='warning'>\The [user] gets down on one knee, presenting \the [src].</span>","<span class='warning'>You get down on one knee, presenting \the [src].</span>")

/obj/item/clothing/accessory/ring/proc/Touch(atom/A, proximity)
	return FALSE // return TRUE to cancel attack_hand()

/obj/item/clothing/accessory/ring/diamond
	name = "diamond ring"
	desc = "Дорогое кольцо, инкрустированное бриллиантом. Культуры использовали эти кольца во время ухаживания на протяжении тысячелетий."
	icon_state = "ringdiamond"
	item_state = "dring"

/obj/item/clothing/accessory/ring/silver
	name = "silver ring"
	desc = "Крошечное серебряное кольцо, размером с палец."
	icon_state = "ringsilver"
	item_state = "sring"

/obj/item/clothing/accessory/ring/custom
	name = "ring"
	desc = "Кольцо."
	icon_state = "ringsilver"
	item_state = "sring"
	obj_flags = UNIQUE_RENAME
