/obj/item/clothing/neck/cloak/chronos
	name = "new mecca cape"
	desc = "A cloak that smells of the blood of cromags, soldiers from New Mecca, as well as whores from the limousine."
	icon = 'modular_bluemoon/icons/obj/clothing/cloaks.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/neck.dmi'
	icon_state = "torch_cape"
	item_state = "torch_cape"
	flags_inv = HIDEMASK|HIDEEARS|HIDEFACIALHAIR


/obj/item/clothing/neck/cloak/oversize
	name = "Oversized checkered shirt"
	desc = " A simple, sturdy oversized shirt from an unknown brand with a patch on the chest pocket that reads: Letting my heart speak"
	icon = 'modular_bluemoon/icons/obj/clothing/cloaks.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/neck.dmi'
	icon_state = "oversize"
	item_state = "oversize"
	flags_inv = HIDEEARS

// Sprites from NovaSector/NovaSector; attribution: modular_bluemoon/icons/xylix_cloak.LICENSE.md.
/obj/item/clothing/neck/cloak/xylix
	name = "antique Xylix cloak"
	desc = "Старинный плащ в виде пончо со светло-бирюзовыми деталями и золотистой каймой."
	icon = 'modular_bluemoon/icons/obj/clothing/xylix_cloak.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/xylix_cloak.dmi'
	icon_state = "xylixcloak"
	item_state = "xylixcloak"
	body_parts_covered = NECK|CHEST

/obj/item/clothing/neck/cloak/xylix/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#787878", "#ABE2DC", "#F5D54A"), 3)

// Sprites from NovaSector/NovaSector; attribution: modular_bluemoon/icons/antique_cloaks.LICENSE.md.
/obj/item/clothing/neck/cloak/antique_short
	name = "antique short cloak"
	desc = "Старинный короткий плащ с пышной меховой отделкой и декоративной цепочкой."
	icon = 'modular_bluemoon/icons/obj/clothing/antique_cloaks.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/antique_cloaks.dmi'
	icon_state = "shortcloak"
	item_state = "shortcloak"
	body_parts_covered = NECK

/obj/item/clothing/neck/cloak/antique_short/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#777777", "#FFFFCC", "#66FFFF"), 3)

/obj/item/clothing/neck/cloak/antique_see
	name = "antique Seecloak"
	desc = "Старинный плащ с узорной каймой и символом, смысл которого затерялся в веках."
	icon = 'modular_bluemoon/icons/obj/clothing/antique_cloaks.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/antique_cloaks.dmi'
	icon_state = "seecloak"
	item_state = "seecloak"
	body_parts_covered = NECK|HAND_LEFT|ARM_LEFT|CHEST

/obj/item/clothing/neck/cloak/antique_see/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#4D4D4D", "#FFFF99"), 2)

/obj/item/clothing/neck/cloak/antique_see/trimmed
	name = "trimmed antique Seecloak"
	desc = "Старинный плащ с узорной каймой без символа."
	icon_state = "seecloak_trimonly"
	item_state = "seecloak_trimonly"

/obj/item/clothing/neck/cloak/antique_matron
	name = "antique matron cloak"
	desc = "Большой старинный плащ с пышным меховым воротником и драгоценным камнем на застёжке."
	icon = 'modular_bluemoon/icons/obj/clothing/antique_cloaks.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/antique_cloaks.dmi'
	icon_state = "matroncloak"
	item_state = "matroncloak"
	body_parts_covered = NECK

/obj/item/clothing/neck/cloak/antique_matron/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#777777", "#FFFFCC", "#66FFFF"), 3)

