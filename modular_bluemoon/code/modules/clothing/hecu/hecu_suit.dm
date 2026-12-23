/obj/item/clothing/suit/armor/hecu
	name = "Powered Combat Vest"
	desc = "Бронекостюм под напряжением: электричество придаёт жёсткость его волокнам, создавая упругий защитный слой в ответ на кинетический удар. Оснащён счётчиком Гейгера, тактической рацией, проекционным дисплеем и инжектором боевого коктейля, позволяющим действовать даже после серьёзных ранений. Расположенный сзади внизу бортовой компьютер заметно утяжеляет задницу."
	icon = 'modular_bluemoon/icons/mob/clothing/hecu/hecucloth.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/hecu/hecumob.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/hecu/hecumob_digi.dmi'
	icon_state = "hecu_vest"
	item_state = "hecu_vest"
	mutantrace_variation = STYLE_DIGITIGRADE
	body_parts_covered = CHEST|GROIN|ARMS|LEGS
	cold_protection = CHEST|GROIN|ARMS|LEGS
	unique_reskin = list(
		"Basic" = list(
			RESKIN_ICON_STATE = "hecu_vest",
			RESKIN_ITEM_STATE = "hecu_vest"
		),
		"Corpsman" = list(
			RESKIN_ICON_STATE = "hecu_vest_medic",
			RESKIN_ITEM_STATE = "hecu_vest_medic"
		),
		"Basic Black" = list(
			RESKIN_ICON_STATE = "hecu_vest_black",
			RESKIN_ITEM_STATE = "hecu_vest_black"
		),
		"Corpsman Black" = list(
			RESKIN_ICON_STATE = "hecu_vest_medic_black",
			RESKIN_ITEM_STATE = "hecu_vest_medic_black"
		),
	)

/obj/item/storage/belt/military/assault/hecu
	name = "HECU warbelt"
	icon = 'modular_bluemoon/icons/mob/clothing/hecu/hecucloth.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/hecu/hecumob.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/hecu/hecumob_digi.dmi'
	icon_state = "hecu_belt"
	item_state = "hecu_belt"

/obj/item/storage/belt/military/assault/hecu/black
	name = "Black HECU warbelt"
	icon = 'modular_bluemoon/icons/mob/clothing/hecu/hecucloth.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/hecu/hecumob.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/hecu/hecumob_digi.dmi'
	icon_state = "hecu_belt_black"
	item_state = "hecu_belt_black"

/obj/item/storage/backpack/hecu
	name = "HECU Backpack"
	icon = 'modular_bluemoon/icons/mob/clothing/hecu/hecucloth.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/hecu/hecumob.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/hecu/hecumob_digi.dmi'
	icon_state = "hecu_pack"
	item_state = "hecu_pack"

/obj/item/storage/backpack/hecu/black
	name = "Black HECU Backpack"
	icon = 'modular_bluemoon/icons/mob/clothing/hecu/hecucloth.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/hecu/hecumob.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/hecu/hecumob_digi.dmi'
	icon_state = "hecu_pack_black"
	item_state = "hecu_pack_black"

/obj/item/storage/backpack/hecu/black/ert

/obj/item/storage/backpack/hecu/black/ert/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_volume = STORAGE_VOLUME_BAG_OF_HOLDING
