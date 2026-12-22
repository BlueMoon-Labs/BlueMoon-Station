	//Cybersun hardsuit

/obj/item/clothing/head/helmet/space/hardsuit/cybersun
	name = "Cybersun Hardsuit Helmet"
	desc = "Прототип шлема-скафандра с экспериментальными броневыми пластинами, очень хорошо защищающий от лазерного оружия, но дающий ограниченную защиту от чего-либо еще."
	icon = 'icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'icons/mob/clothing/head.dmi'
	anthro_mob_worn_overlay = 'icons/mob/clothing/head_muzzled.dmi'
	icon_state = "hardsuit0-cybersun"
	item_state = "syndie_helm"
	hardsuit_type = "cybersun"

	armor_type = /datum/armor/cybersun
	strip_delay = 60
	actions_types = list()
	mutantrace_variation = STYLE_MUZZLE
	unique_reskin = null

/obj/item/clothing/suit/space/hardsuit/cybersun
	name = "Cybersun Hardsuit"
	desc = "Прототип скафандра с экспериментальными броневыми листами, очень хорошо защищающий от лазерного оружия, но дающий ограниченную защиту от чего-либо еще. Требуется, чтобы пользователь активировал внутренний механизм, чтобы снять его, поэтому его очень сложно снять с кого-то другого."
	icon = 'icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'icons/mob/clothing/suit.dmi'
	anthro_mob_worn_overlay = 'icons/mob/clothing/suit_digi.dmi'
	icon_state = "hardsuit-cybersun"
	item_state = "syndie_hardsuit"
	tail_state = "hos"
	hardsuit_type = "cybersun"

	armor_type = /datum/armor/cybersun
	strip_delay = 60
	slowdown = 0.25
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/cybersun
	actions_types = list(/datum/action/item_action/toggle_helmet)
	jetpack = /obj/item/tank/jetpack/suit
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC
	unique_reskin = null

/obj/item/clothing/suit/space/hardsuit/cybersun/Initialize()
	. = ..()
	allowed = GLOB.security_hardsuit_allowed
