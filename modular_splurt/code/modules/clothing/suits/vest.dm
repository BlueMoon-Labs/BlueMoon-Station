/obj/item/clothing/suit/brigdoc
	name = "Brig Physician Armored Vest"
	desc = "Пуленепробиваемый жилет для врачей брига."
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mobs/suits.dmi'
	icon_state = "brigphysicianvest"
	item_state = "brigphysicianvest"
	armor_type = /datum/armor/brigdoc_and_fakearmor_press
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	brc_mitigation_bonus = BRC_MITIGATION_10  // BLUEMOON ADD
	unique_reskin = list(
		"Alt" = list("icon_state" = "secmed_vest"),
		"Normal" = list("icon_state" = "brigphysicianvest")
	)

/obj/item/clothing/suit/brigdoc/equipped(mob/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus
		brc_worn = TRUE

/obj/item/clothing/suit/brigdoc/dropped(mob/user)
	. = ..()
	if(brc_worn && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)
		brc_worn = FALSE
// BLUEMOON ADD END

/obj/item/clothing/suit/armor/brigdoc
	name = "Brig Physician Armored Coat"
	desc = "Тёмно-красный лабораторный халат с бронежилетом для врачей брига. Для работы в опасных условиях."
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mobs/suits.dmi'
	icon_state = "secmed_armor"
	item_state = "secmed_armor"
	brc_mitigation_bonus = 10  // BLUEMOON ADD
	unique_reskin = list(
		"Альтернатива" = list("icon_state" = "secmed_armor_alt"),
		"Стандарт" = list("icon_state" = "secmed_armor")
	)

/obj/item/clothing/suit/armor/brigdoc/labcoat
	name = "Brig Physician Lab Coat"
	desc = "Тёмно-красный лабораторный халат для врачей брига."
	icon_state = "secmed_labcoat"
	item_state = "secmed_labcoat"
	unique_reskin = list(
		"Устаревший" = list("icon_state" = "old_brigphysicianvest"),
		"Стандарт" = list("icon_state" = "secmed_labcoat")
	)

/obj/item/clothing/suit/armor/vest/blueshield
	name = "blueshield armored vest"
	desc = "Легкий жилет с синим щитом."
	icon_state = "guard_armor"
	item_state = "guard_armor"
	armor_type = /datum/armor/suit_blueshield
	brc_mitigation_bonus = 15  // BLUEMOON ADD

/obj/item/clothing/suit/armor/vest/blueshield/spacecoat
	name = "Blueshield Peacekeeper Spacecoat"
	desc = "Шинель, усиленная специальным сплавом для дополнительной защиты."
	icon_state = "peacekeeper_spacecoat"
	item_state = "peacekeeper_spacecoat"
	icon = 'modular_bluemoon/kovac_shitcode/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_bluemoon/kovac_shitcode/icons/mob/clothing/suit.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/kovac_shitcode/icons/mob/clothing/suit.dmi'

/obj/item/clothing/suit/armor/vest/blueshield/jacket
	name = "blueshield armored jacket"
	desc = "Куртка с логотипом NT."
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mobs/suits.dmi'
	icon_state = "blueshield_alt"
	item_state = "blueshield_alt"

/obj/item/clothing/suit/armor/vest/blueshield/coat
	name = "blueshield armored coat"
	desc = "Модный образец бронированного стиля."
	icon_state = "blueshieldcoat"
	item_state = "blueshieldcoat"

/obj/item/clothing/suit/fakearmor/press
	name = "press armored vest"
	desc = "Лёгкий жилет для репортажей о последних событиях. Даёт чувство защищённости."
	icon_state = "press_armor"
	item_state = "press_armor"
	armor_type = /datum/armor/brigdoc_and_fakearmor_press
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	dog_fashion = null

/obj/item/clothing/suit/armor/vest/command
	name = "command staff armored vest"
	desc = "Бронежилет I типа, обеспечивающий достойную защиту от большинства типов повреждений. Предназначен для офицера командования."
	icon_state = "press_armor"
	item_state = "press_armor"
	dog_fashion = null

/obj/item/clothing/suit/armor/vest/peacekeeper
	name = "peacekeeper's armored vest"
	desc = "Бронежилет I типа, обеспечивающий достойную защиту от большинства типов повреждений. Его использует миролюбивый офицер."
	icon_state = "peacekeeper"
	item_state = "peacekeeper"
	unique_reskin = list(
		"Blue" = list(
			"icon_state" = "bluepeacekeeper",
			"item_state" = "bluepeacekeeper",
			"name" = "peacekeeper's blue armored vest",
			"desc" = "Бронежилет I типа, обеспечивающий достойную защиту от большинства типов повреждений. Такие используют самые обычные миротворческие силы.")
	)
	dog_fashion = null

/obj/item/clothing/suit/armor/vest/metrocop
	name = "Civil Protection Armored Vest"
	desc = "Вам кажется, что он может не остановить учёного, вооружённого одним лишь ломом."
	icon_state = "metrocop_armor"
	item_state = "metrocop_armor"
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/suit.dmi'
	dog_fashion = null

/obj/item/clothing/suit/armor/vest/warden/peacekeeper
	name = "warden's peacekeeper armored trench coat"
	desc = "Тяжелый плащ с вшитым в него бронежилетом. Используется миролюбивым надзирателем"
	icon_state = "peacekeeper_trench_warden"
	item_state = "peacekeeper_trench_warden"
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/suit.dmi'
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON // BLUEMOON ADD - фикс отсутствия спрайта для персонажей с альтернативными ногами

/obj/item/clothing/suit/armor/hos/peacekeeper
	name = "head of security's peacekeeper armored trench coat"
	desc = "Тяжелый плащ с вшитым в него бронежилетом. Используется миролюбивым главой службы безопасности"
	icon_state = "peacekeeper_trench_hos"
	item_state = "peacekeeper_trench_hos"
	icon = 'modular_splurt/icons/obj/clothing/suits.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/suit.dmi'

/obj/item/clothing/suit/sling
	name = "rifle sling"
	desc = "Ремень с универсальными креплениями для различного длинноствольного оружия и даже дыхательных баллонов."
	icon = 'icons/obj/clothing/belts.dmi'
	mob_overlay_icon = 'icons/mob/clothing/belt.dmi'
	icon_state = "bandolier"
	item_state = "bandolier"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	allowed = list(/obj/item/tank/internals, /obj/item/gun/ballistic/shotgun/varmintrifle, /obj/item/gun/ballistic/shotgun/huntingrifle, /obj/item/gun/ballistic/shotgun/hunting, /obj/item/gun/ballistic/shotgun/doublebarrel, /obj/item/gun/ballistic/revolver/doublebarrel/sawn, /obj/item/gun/ballistic/shotgun/leveraction, /obj/item/gun/ballistic/shotgun/brush, /obj/item/gun/ballistic/shotgun/brush2, /obj/item/gun/energy/e_gun)

/datum/design/r_sling
	name = "Rifle Sling"
	id = "r_sling"
	build_type = BIOGENERATOR
	materials = list(/datum/material/biomass = 600)
	build_path = /obj/item/clothing/suit/sling
	category = list("initial","Organic Materials")
