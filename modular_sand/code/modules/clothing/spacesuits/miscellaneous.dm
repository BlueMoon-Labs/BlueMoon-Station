//Radiation
/obj/item/clothing/head/helmet/space/rad
	unique_reskin = list(
		"Default" = list(
			"name" = "Radiation Voidsuit Helmet",
			"desc" = "Специальный шлем, защищающий от радиации и космоса. Больше ничего, к сожалению.",
			"icon" = 'icons/obj/clothing/hats.dmi',
			"icon_state" = "cespace_helmet",
			"mob_overlay_icon" = null,
			"anthro_mob_worn_overlay" = null
		),
		"Hazard" = list(
			"name" = "Hazard Helmet",
			"desc" = "Шлем, дополняющий защитный костюм. Хватит на него смотреть, идите приносить компании прибыль.",
			"icon" = 'modular_sand/icons/obj/clothing/hats.dmi',
			"icon_state" = "lethalhelmet",
			"mob_overlay_icon" = 'modular_sand/icons/mob/clothing/head.dmi',
			"anthro_mob_worn_overlay" = 'modular_sand/icons/mob/clothing/head_muzzled.dmi'
		)
	)

/obj/item/clothing/head/helmet/space/rad/reskin_obj(mob/user)
	. = ..()
	if(user.get_item_by_slot(ITEM_SLOT_HEAD) == src)
		user.update_inv_head()

/obj/item/clothing/suit/space/rad
	unique_reskin = list(
		"Default" = list(
			"name" = "Radiation Voidsuit",
			"desc" = "Специальный костюм, защищающий от радиации и космоса. Больше ничего, к сожалению.",
			"icon" = 'icons/obj/clothing/suits.dmi',
			"icon_state" = "hardsuit-rad",
			"mob_overlay_icon" = null,
			"anthro_mob_worn_overlay" = null,
			"mutantrace_variation" = NONE
		),
		"Hazard" = list(
			"name" = "Hazard Suit",
			"desc" = "Костюм, подходящий для сотрудников компании, защищенный от радиации и космоса, теперь вперед, пока вас не уволили за лень.",
			"icon" = 'modular_sand/icons/obj/clothing/suits.dmi',
			"icon_state" = "lethalsuit",
			"mob_overlay_icon" = 'modular_sand/icons/mob/clothing/suit.dmi',
			"anthro_mob_worn_overlay" = 'modular_sand/icons/mob/clothing/suit_digi.dmi',
			"mutantrace_variation" = STYLE_DIGITIGRADE,
			"tail_state" = "hev"
		)
	)

/obj/item/clothing/suit/space/rad/reskin_obj(mob/user)
	. = ..()
	if(user.get_item_by_slot(ITEM_SLOT_OCLOTHING) == src)
		user.update_inv_wear_suit()
