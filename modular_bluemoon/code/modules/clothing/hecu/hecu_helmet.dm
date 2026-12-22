/obj/item/clothing/head/helmet/hecu
	name = "Powered Combat Helmet"
	desc = "Устаревший боевой шлем, разработанный в начале 21 века на Сол-3, с уровнем защиты III-A. Содержит точки крепления для очков ночного видения AN/PVS."
	icon = 'modular_bluemoon/icons/mob/clothing/hecu/hecucloth.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/hecu/hecumob.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/hecu/hecumob_muzzled.dmi'
	icon_state = "hecu_helm"
	item_state = "hecu_helm"
	mutantrace_variation = STYLE_MUZZLE
	flash_protect = 1
	flags_cover = null // Doesn't cover eyes.
	unique_reskin = list(
		"Basic" = list(
			RESKIN_ICON_STATE = "hecu_helm",
			RESKIN_ITEM_STATE = "hecu_helm"
		),
		"Corpsman" = list(
			RESKIN_ICON_STATE = "hecu_helm_medic",
			RESKIN_ITEM_STATE = "hecu_helm_medic"
		),
		"Basic Black" = list(
			RESKIN_ICON_STATE = "hecu_helm_black",
			RESKIN_ITEM_STATE = "hecu_helm_black"
		),
		"Corpsman Black" = list(
			RESKIN_ICON_STATE = "hecu_helm_medic_black",
			RESKIN_ITEM_STATE = "hecu_helm_medic_black"
		),
	)

/obj/item/clothing/mask/gas/german
	name = "Black Gas Mask"
	desc = "Черный противогаз. Ты моя мамочка?"
	icon_state = "m38_mask"
	item_state = "m38_mask"
	flags_inv = HIDEEARS|HIDEEYES|HIDEFACE|HIDEFACIALHAIR|HIDESNOUT

/obj/item/clothing/mask/gas/soviet
	name = "Soviet Gas Mask"
	desc = "Белый противогаз с зеленым фильтром, к нему прикреплена маленькая наклейка, гласящая, что в нем больше нет асбеста."
	alternate_screams = RUSSIAN_SCREAMS
	icon_state = "gp5_mask"
	item_state = "gp5_mask"
	flags_inv = HIDEEARS|HIDEEYES|HIDEFACE|HIDEFACIALHAIR|HIDEHAIR|HIDESNOUT

/obj/item/clothing/mask/gas/hecu
	name = "M40 gas mask"
	desc = "Устаревшая полевая защитная маска, разработанная в 20 веке на Сол-3. Он предназначен для защиты от химических агентов, биологических агентов и частиц ядерных осадков. Он не защищает пользователя от аммиака или недостатка кислорода, хотя фильтр можно заменить трубкой для любого воздушного баллона."
	icon_state = "hecu"
	item_state = "hecu"
	flags_inv = HIDEEARS|HIDEEYES|HIDEFACE|HIDEFACIALHAIR|HIDESNOUT
