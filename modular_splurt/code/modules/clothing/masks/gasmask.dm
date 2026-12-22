/obj/item/clothing/mask/gas
	is_edible = 0

/obj/item/clothing/mask/gas/radmask
	name = "radiation mask"
	desc = "Маска, которая в некоторой степени защищает пользователя от радиации. Не так эффективно, как радиационный капюшон, но лучше, чем ничего."
	icon = 'modular_splurt/icons/obj/clothing/masks.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/mask.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/mask_muzzle.dmi'
	icon_state = "radmask"
	item_state = "radmask"
	armor_type = /datum/armor/radmask

/obj/item/clothing/mask/gas/mime //Smaaalll edit here by Yawet. Makes the mime mask only hide the facial hair of an individual. Allows them to be examined (to see flavor text), and stops it from hiding ears. On request of Jglitch.
	flags_inv = HIDEFACIALHAIR

/obj/item/clothing/mask/gas/clown_hat // Not requested, but changed to allow examining too.
	flags_inv = HIDEFACIALHAIR

/obj/item/clothing/mask/gas/clown_hat_polychromic //Ditto
	flags_inv = HIDEFACIALHAIR

// GWTB-inspired thing wooo
/obj/item/clothing/mask/gas/goner
	name = "operative trencher gas mask"
	desc = "Защитная маска, закрывающая голову. Эту модель противогаза сделали дураки и романтически-апокалиптические люди. У него даже есть соответствующий фильтр!"
	icon = 'modular_splurt/icons/obj/clothing/masks.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/mask.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/mask_muzzle.dmi'
	icon_state = "goner_mask"
	flags_inv = HIDEEARS | HIDEEYES | HIDEFACE | HIDEHAIR | HIDEFACIALHAIR | HIDESNOUT
	armor_type = /datum/armor/full_and_goner_and_sechailer_mopp

/obj/item/clothing/mask/gas/goner/basic
	name = "trencher gas mask"
	desc = "Маска, закрывающая голову. Эту модель противогаза сделали дураки и романтически-апокалиптические люди. Все еще не подходит для блокировки потока газа."
	armor_type = /datum/armor/none

// Cosmetic gas mask for Bane Syndrome (masked_mook)
/obj/item/clothing/mask/gas/cosmetic
	name = "aesthetic gas mask"
	desc = "Маска, закрывающая лицо, напоминающая традиционный противогаз, но без функции дыхания."
	clothing_flags = NONE
	gas_transfer_coefficient = 0
	permeability_coefficient = 0

//Dr. K's Mask
/obj/item/clothing/mask/gas/tscmask
	name = "TSC mask"
	desc = "Старая маска из потерянного времени. Не гарантирует защиту от трансформации."
	icon = 'modular_splurt/icons/obj/clothing/masks.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/mask.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/mask_muzzle.dmi'
	icon_state = "tscmask"
	item_state = "tscmask"
	gas_transfer_coefficient = 0.2
	permeability_coefficient = 0.2
	flags_inv = HIDEFACE | HIDEFACIALHAIR | HIDESNOUT | HIDEEYES
	armor_type = /datum/armor/tscmask
