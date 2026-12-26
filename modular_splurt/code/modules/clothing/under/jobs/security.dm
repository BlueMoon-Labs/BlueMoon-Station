/*
 * Contains:
 *		Security
 *		Detective
 *		Navy uniforms
 */

/*
 * Security
 */

/obj/item/clothing/under/rank/security/officer/metrocop
	name = "Civil Protection Jumpsuit"
	desc = "Возьмите эту банку."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/uniform_digi.dmi'
	icon_state = "metrocop_s"
	item_state = "metrocop_s"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC

/obj/item/clothing/under/rank/security/officer/peacekeeper
	name = "security peacekeeper jumpsuit"
	desc = "Поддерживая порядок удар за ударом дубинки."
	icon_state = "policecadetalt"
	item_state = "policecadetalt"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC
	unique_reskin = list(
		"Jacket" = list("icon_state" = "policecadetalt"),
	)

/*
 * Head of Security
 */

/obj/item/clothing/under/rank/security/head_of_security/peacekeeper
	name = "head of security's peacekeeper jumpsuit"
	desc = "Поддерживая порядок удар за ударом дубинки."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/uniform_digi.dmi'
	icon_state = "hos_black"
	item_state = "hos_black"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC


/*
 * Warden
 */

/obj/item/clothing/under/rank/security/warden/peacekeeper
	name = "warden's peacekeeper jumpsuit"
	desc = "Поддерживая порядок удар за ударом дубинки."
	icon = 'modular_splurt/icons/obj/clothing/uniforms.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/uniform.dmi'
	anthro_mob_worn_overlay = 'modular_splurt/icons/mob/clothing/uniform_digi.dmi'
	icon_state = "warden_black"
	item_state = "warden_black"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_ALL_TAURIC
