// Тут содержатся все вещи Ординаторов Трибунала
/obj/item/clothing/under/syndicate/ordinator
	name = "tribunal enlisted uniform"
	desc = "Стандартная униформа Трибунала Ординатора НаноТрейзен."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniforms.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|USE_TAUR_CLIP_MASK|STYLE_NO_ANTHRO_ICON
	icon_state = "ordinator"
	armor_type = /datum/armor/under_ordinator
	alt_covers_chest = FALSE
	can_adjust = FALSE

/obj/item/clothing/under/syndicate/ordinator/leader
	name = "tribunal officer uniform"
	desc = "Стандартная униформа Трибунала Ординатора НаноТрейзен. Этот весь покрыт золотыми полосками."
	icon = 'modular_bluemoon/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/uniforms.dmi'
	icon_state = "ordinatorLT"
	armor_type = /datum/armor/under_leader


/obj/item/clothing/suit/armor/hos/ordinator
	name = "flak jacket"
	desc = "Куртка, превосходно защищающая владельца от высокоскоростных твердых снарядов."
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	icon_state = "flakjacket"
	item_state = "greatcoat"
	tail_state = "none"
	body_parts_covered = CHEST|GROIN
	cold_protection = CHEST|GROIN|LEGS|ARMS
	heat_protection = CHEST|GROIN|LEGS|ARMS
	armor_type = /datum/armor/suit_ordinator

/obj/item/clothing/suit/armor/hos/ordinator/leader
	name = "coat flak jacket"
	desc = "Шинель, превосходно защищающая владельца от высокоскоростных твердых снарядов."
	icon = 'modular_bluemoon/icons/obj/clothing/suit.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/suit.dmi'
	icon_state = "coatjacket"
	body_parts_covered = CHEST|GROIN|ARMS|LEGS
	cold_protection = CHEST|GROIN|LEGS|ARMS
	heat_protection = CHEST|GROIN|LEGS|ARMS
	armor_type = /datum/armor/suit_leader
	brc_mitigation_bonus = 20  // BLUEMOON ADD

/obj/item/clothing/mask/gas/atmos/lfwb
	name = "gas mask"
	desc = "Маска, закрывающая лицо, которую можно подключить к источнику воздуха. фильтрует вредные газы из воздуха."
	icon = 'modular_bluemoon/icons/obj/clothing/masks.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/masks.dmi'
	mutantrace_variation = STYLE_MUZZLE|STYLE_NO_ANTHRO_ICON
	icon_state = "gas_mask"
	item_state = "gas_mask"

/obj/item/clothing/glasses/hud/security/lfwb
	name = "security tribunal HUD"
	desc = "Проекционный дисплей, который сканирует людей в поле зрения и предоставляет точные данные об их идентификационном статусе и записях безопасности."
	icon = 'modular_bluemoon/icons/obj/clothing/glasses.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/eyes.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	icon_state = "securityhud"

/obj/item/clothing/head/helmet/knight/ordinator
	name = "tribunal ordinator helmet"
	desc = "Стандартный шлем, который носят координаторы Трибунала. Кража оборудования Трибунала карается смертной казнью."
	icon = 'modular_bluemoon/icons/obj/clothing/hats.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/hats.dmi'
	mutantrace_variation = STYLE_MUZZLE|STYLE_NO_ANTHRO_ICON
	icon_state = "ordinator_helmet"
	item_state = "ordinator_helmet"
	armor_type = /datum/armor/head_ordinator
