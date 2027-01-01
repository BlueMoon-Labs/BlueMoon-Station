//Main code edits
/obj/item/clothing/mask/muzzle/attack_hand(mob/user, act_intent, attackchain_flags)
	if(iscarbon(user))
		var/mob/living/carbon/C = user
		if(src == C.wear_mask)
			if(HAS_TRAIT(src, TRAIT_NODROP))
				to_chat(user, span_warning("Тебе нужна помощь, чтобы снять ЭТО!"))
				return
			else
				if(!do_after(C, 60, target = src))
					return
	..()

//Own stuff

/* I'm sorry nuke but cit added their own
/obj/item/clothing/mask/rat/kitsune
	name = "kitsune mask"
	desc = "A mask made of soft vinyl and latex, representing the head of a mythical kitsune."
	icon = 'modular_splurt/icons/obj/clothing/masks.dmi'
	icon_state = "kitsune"
	item_state = "kitsune"
*/

/obj/item/clothing/mask/gas/cbrn
	name = "CBRN gas mask"
	desc = "Прочный противогаз химической, биологической, радиационной и ядерной защиты для работы в опасных условиях. Фильтрует воздух и подключается к дыхательному баллону."
	item_state = "gas_cbrn"
	icon_state = "gas_cbrn"
	icon = 'modular_splurt/icons/obj/clothing/masks.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/mask.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/mask_muzzle.dmi'
	gas_transfer_coefficient = 0.5
	permeability_coefficient = 0.5
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT
	flags_cover = MASKCOVERSEYES | MASKCOVERSMOUTH
	resistance_flags = ACID_PROOF | FIRE_PROOF
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE
	clothing_flags = THICKMATERIAL | BLOCK_GAS_SMOKE_EFFECT | ALLOWINTERNALS
	mutantrace_variation = STYLE_MUZZLE
	visor_flags_inv = 0
	armor_type = /datum/armor/cbrn_engineering
	is_edible = 0

/obj/item/clothing/mask/gas/sechailer/mopp
	name = "MOPP gas mask"
	desc = "Усиленный противогаз MOPP для опасных боевых условий. Фильтрует воздух и подключается к дыхательному баллону."
	item_state = "gas_mopp"
	icon_state = "gas_mopp"
	icon = 'modular_splurt/icons/obj/clothing/masks.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/mask.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/mask_muzzle.dmi' // BLUEMOON COMMENTING OUT using own states modular_bluemoon\icons\mob\clothing\mask_muzzled.dmi
	gas_transfer_coefficient = 0.01
	permeability_coefficient = 0.01
	armor_type = /datum/armor/full_and_goner_and_sechailer_mopp
	resistance_flags = ACID_PROOF | FIRE_PROOF
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE
	aggressiveness = 1
	clothing_flags = BLOCK_GAS_SMOKE_EFFECT | ALLOWINTERNALS | STOPSPRESSUREDAMAGE | THICKMATERIAL
	flags_cover = MASKCOVERSMOUTH | MASKCOVERSEYES
	flags_inv = HIDEFACIALHAIR|HIDEFACE|HIDEEARS|HIDEHAIR
	visor_flags = BLOCK_GAS_SMOKE_EFFECT | ALLOWINTERNALS
	visor_flags_inv = HIDEFACIALHAIR|HIDEFACE
	visor_flags_cover = MASKCOVERSMOUTH | MASKCOVERSEYES
	unique_reskin = list(
		"SEVA" = list(
			"icon_state" = "moppalt",
			"mob_overlay_icon" = 'modular_splurt/icons/mob/clothing/mask.dmi',
			"flags_inv" = HIDEFACIALHAIR|HIDEFACE
		)
	)

/obj/item/clothing/mask/gas/sechailer/mopp/adjustmask(mob/living/user)
	. = ..()
	var/base = current_skin ? unique_reskin[current_skin]["icon_state"] : initial(icon_state)
	if(mask_adjusted)
		icon_state = base + "_up"
	else
		icon_state = base
	// Обновляем моб оверлей
	if(ismob(loc))
		var/mob/M = loc
		M.update_inv_wear_mask()

/obj/item/clothing/mask/gas/sechailer/mopp/advance
	name = "advance MOPP gas mask"
	desc = "Усиленный противогаз MOPP для опасных боевых условий. Фильтрует воздух и подключается к дыхательному баллону. Используется сотрудниками ЦентКом и ОБР."
	armor_type = /datum/armor/mask_advance

//broken huds for loot

/obj/item/clothing/glasses/brokenhud/security
	name = "broken security HUD"
	desc = "Бывший проекционный дисплей, который сканирует людей в поле зрения и предоставляет точные данные об их идентификационном статусе и записях безопасности. По крайней мере, так оно и было. Теперь он просто закорочен"
	icon_state = "securityhud"
	glass_colour_type = /datum/client_colour/glass_colour/red

/obj/item/clothing/glasses/brokenhud/security/sunglasses
	name = "broken security HUDSunglasses"
	desc = "Солнцезащитные очки со сломанным HUD безопасности."
	icon_state = "sunhudsec"
	flash_protect = 1
	glass_colour_type = /datum/client_colour/glass_colour/darkred

/obj/item/clothing/glasses/brokenhud/security/night
	name = "broken night vision security HUD"
	desc = "Усовершенствованный проекционный дисплей, который предоставляет идентификационные данные и обзор в полной темноте. Однако электроника, похоже, больше не работает."
	icon_state = "hudnight_off"
	glass_colour_type = /datum/client_colour/glass_colour/green

/obj/item/clothing/glasses/brokenhud/health
	name = "borken health scanner HUD"
	desc = "Бывший проекционный дисплей, который сканирует людей в поле зрения и предоставляет точные данные о состоянии их здоровья. По крайней мере, так оно и было. Сейчас его просто закоротило."
	icon_state = "healthhud"
	glass_colour_type = /datum/client_colour/glass_colour/lightblue

/obj/item/clothing/glasses/brokenhud/health/night
	name = "broken night vision health scanner HUD"
	desc = "Усовершенствованный медицинский проекционный дисплей, позволяющий врачам находить пациентов в полной темноте. Однако электроника, похоже, больше не работает."
	icon_state = "hudnight_off"
	item_state = "glasses"
	glass_colour_type = /datum/client_colour/glass_colour/green

/obj/item/clothing/glasses/brokenhud/health/sunglasses
	name = "broken medical HUDSunglasses"
	desc = "Солнцезащитные очки со сломанным медицинским HUD."
	icon_state = "sunhudmed"
	flash_protect = 1
	glass_colour_type = /datum/client_colour/glass_colour/blue

/obj/effect/spawner/lootdrop/brokenhuds
	lootcount = 1
	loot = list(
				/obj/item/clothing/glasses/brokenhud/health/sunglasses = 16,
				/obj/item/clothing/glasses/brokenhud/health/night = 16,
				/obj/item/clothing/glasses/brokenhud/health = 16,
				/obj/item/clothing/glasses/brokenhud/security/night = 16,
				/obj/item/clothing/glasses/brokenhud/security/sunglasses = 16,
				/obj/item/clothing/glasses/brokenhud/security = 16,
				)
//research nods

/datum/design/cbrn/cbrnmask
	name = "CBRN Mask"
	desc = "Маска ХБРЯ."
	id = "cbrn_mask"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 200, /datum/material/uranium = 50, /datum/material/iron = 200)
	build_path = /obj/item/clothing/mask/gas/cbrn
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY | DEPARTMENTAL_FLAG_ENGINEERING | DEPARTMENTAL_FLAG_SERVICE | DEPARTMENTAL_FLAG_CARGO | DEPARTMENTAL_FLAG_SCIENCE | DEPARTMENTAL_FLAG_MEDICAL

/datum/design/cbrn/moppmask
	name = "MOPP Mask"
	desc = "Маска МОПП."
	id = "mopp_mask"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 200, /datum/material/uranium = 50, /datum/material/iron = 200)
	build_path = /obj/item/clothing/mask/gas/sechailer/mopp
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY

/obj/item/clothing/mask/muzzle/ballgag
	name = "ball gag"
	desc = "Чтобы прекратить этот ужасный шум — но более развратным способом."
	icon = 'modular_splurt/icons/obj/clothing/masks.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/mask.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/mask_muzzle.dmi'
	icon_state = "ballgag"
	item_state = "ballgag"
	mute = MUFFLE_MEDIUM

/obj/item/clothing/mask/ninja_replica
	name = "Replica Ninja Mask"
	desc = "Это маска ниндзя! Но через эту, кажется, можно дышать."
	icon_state = "s-ninja"
	item_state = "s-ninja_mask"
	flags_inv = HIDEEYES|HIDEFACE|HIDEFACIALHAIR|HIDESNOUT
	flags_cover = MASKCOVERSEYES | MASKCOVERSMOUTH
