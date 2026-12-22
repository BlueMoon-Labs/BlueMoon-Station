/obj/item/clothing/shoes/clown_shoes/jester
	unique_reskin = list(
		"Original" = list(
			"icon_state" = "jester_shoes",
			"icon" = 'icons/obj/clothing/shoes.dmi',
			"mob_overlay_icon" = null
		),
		"Stripped" = list(
			"icon_state" = "striped_jester_shoes",
			"icon" = 'modular_splurt/icons/obj/clothing/shoes.dmi',
			"mob_overlay_icon" = 'modular_splurt/icons/mob/clothing/shoes.dmi'
		)
	)

/obj/item/clothing/shoes/clown_shoes/clussy_heels
	name = "Clussy heels"
	desc = "Самый глупый дрочка ногами всех времен."
	icon = 'modular_splurt/icons/obj/clothing/shoes.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/shoes.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/shoes_digi.dmi'
	icon_state = "clussy_heels"

/obj/item/clothing/shoes/footwraps
	name = "cloth footwraps"
	desc = "Рулон обработанного холста, используемый для обматывания когтей или лап."
	icon = 'modular_splurt/icons/obj/clothing/shoes.dmi'
	icon_state = "foot_wraps"
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/shoes.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/shoes_digi.dmi'

/obj/item/clothing/shoes/invisiboots
	name = "invisifiber footwraps"
	desc = "Набор прозрачных волокон, используемых для обматывания когтей или лап."
	icon = 'modular_splurt/icons/obj/clothing/shoes.dmi'
	icon_state = "foot_wraps_transparent"
	// No overlay, because they're invisible!

/obj/item/clothing/shoes/jackboots/toeless
	name = "toe-less jackboots"
	desc = "Модифицированная пара ботфортов, особенно дружественная к тем видам, у которых на пальцах ног имеются когти."
	icon = 'modular_splurt/icons/obj/clothing/shoes.dmi'
	icon_state = "jackboots-toeless"
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/shoes.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/shoes_digi.dmi'

/obj/item/clothing/shoes/jackboots/tall
	name = "tall heels jackboots"
	desc = "Пара ботфортов до колена на каблуке. Любой стиль, всегда."
	icon = 'modular_splurt/icons/obj/clothing/shoes.dmi'
	icon_state = "jackboots-heels-tall"
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/shoes.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/shoes_digi.dmi'

/obj/item/clothing/shoes/jackboots/tall/Initialize()
	. = ..()
	AddComponent(/datum/component/squeak, list('modular_splurt/sound/lewd/highheel1.ogg' = 1,'modular_splurt/sound/lewd/highheel2.ogg' = 1), 75)

/obj/item/clothing/shoes/jackboots/tall_default
	name = "tall jackboots"
	desc = "Пара ботфортов до колена. Любой стиль, всегда."
	icon = 'modular_splurt/icons/obj/clothing/shoes.dmi'
	icon_state = "jackboots-tall"
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/shoes.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/shoes_digi.dmi'

/obj/item/clothing/shoes/workboots/toeless
	name = "toe-less workboots"
	desc = "Пара рабочих ботинок без носков, предназначенных для использования в промышленных условиях. Модифицировано для видов, у которых на пальцах ног есть когти."
	icon = 'modular_splurt/icons/obj/clothing/shoes.dmi'
	icon_state = "workboots-toeless"
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/shoes.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/shoes_digi.dmi'

/obj/item/clothing/shoes/jackboots/cbrn
	name = "CBRN boots"
	desc = "Толстые чёрные ботинки химической, биологической, радиационной и ядерной защиты для работы в опасных условиях."
	icon = 'modular_splurt/icons/obj/clothing/shoes.dmi'
	icon_state = "cbrnboots"
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/shoes.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/shoes_digi.dmi'
	body_parts_covered = FEET
	clothing_flags = THICKMATERIAL
	resistance_flags = ACID_PROOF | FIRE_PROOF
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE
	armor_type = /datum/armor/cbrn
	is_edible = 0

/obj/item/clothing/shoes/jackboots/cbrn/mopp
	name = "MOPP boots"
	desc = "Толстые чёрные защитные ботинки MOPP для опасных боевых условий."
	armor_type = /datum/armor/suit_mopp
	clothing_flags = STOPSPRESSUREDAMAGE | THICKMATERIAL
	max_heat_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	cold_protection = FEET
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT

/obj/item/clothing/shoes/jackboots/cbrn/mopp/advance
	name = "advance MOPP boots"
	desc = "Толстые чёрные защитные ботинки MOPP для опасных боевых условий. Используются офицерами ЦентКом и сотрудниками ОБР."
	armor_type = /datum/armor/suit_mopp
	clothing_flags = NOSLIP | STOPSPRESSUREDAMAGE | THICKMATERIAL

//research nods
/datum/design/cbrn/cbrnboots
	name = "CBRN Boots"
	desc = "Ботинки химической, биологической, радиационной и ядерной защиты."
	id = "cbrn_boots"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 200, /datum/material/uranium = 50, /datum/material/iron = 200)
	build_path = /obj/item/clothing/shoes/jackboots/cbrn
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_ENGINEERING | DEPARTMENTAL_FLAG_SERVICE | DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cbrn/moppboots
	name = "MOPP Boots"
	desc = "Пара ботинок MOPP"
	id = "mopp_boots"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 200, /datum/material/uranium = 50, /datum/material/iron = 200)
	build_path = /obj/item/clothing/shoes/jackboots/cbrn/mopp
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/obj/item/clothing/shoes/highheel_sandals
	name = "high-heel sandals"
	desc = "Пара босоножек на высоком каблуке"
	icon = 'modular_splurt/icons/obj/clothing/shoes.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/shoes.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/shoes_digi.dmi'
	icon_state = "highheel_sandals"

/obj/item/clothing/shoes/highheel_sandals/Initialize()
	. = ..()
	AddComponent(/datum/component/squeak, list('modular_splurt/sound/lewd/highheel1.ogg' = 1,'modular_splurt/sound/lewd/highheel2.ogg' = 1), 20)
