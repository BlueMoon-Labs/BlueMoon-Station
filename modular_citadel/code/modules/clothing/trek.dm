/*/////////////////////////////////////////////////////////////////////////////////
///////																		///////
///////								Star Trek Stuffs						///////
///////																		///////
*//////////////////////////////////////////////////////////////////////////////////
//  <3 Nienhaus && Joan.
// I made the Voy and DS9 stuff tho. - Poojy
// Armor lists for even Heads of Staff is Nulled out do round start armor as well most armor going onto the suit itself rather then a armor slot - Trilby
///////////////////////////////////////////////////////////////////////////////////

//DS9

/obj/item/clothing/suit/storage/trek/ds9
	armor_type = /datum/armor/none
	name = "Padded Overcoat"
	desc = "Шинель, которую носили все офицеры 2380-х годов."
	icon = 'modular_citadel/icons/obj/clothing/trek_item_icon.dmi'
	icon_state = "trek_ds9_coat"
	mob_overlay_icon = 'modular_citadel/icons/mob/clothing/trek_mob_icon.dmi'
	item_state = "trek_ds9_coat"
	body_parts_covered = CHEST|GROIN|ARMS
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	permeability_coefficient = 0.50
	allowed = list(
		/obj/item/flashlight, /obj/item/analyzer,
		/obj/item/radio, /obj/item/tank/internals/emergency_oxygen,
		/obj/item/reagent_containers/hypospray, /obj/item/healthanalyzer,/obj/item/reagent_containers/syringe,
		/obj/item/reagent_containers/glass/bottle/vial,/obj/item/reagent_containers/glass/beaker,
		/obj/item/reagent_containers/pill,/obj/item/storage/pill_bottle, /obj/item/restraints/handcuffs,/obj/item/hypospray
		)

	brc_mitigation_bonus = 0  // BLUEMOON ADD

/obj/item/clothing/suit/storage/trek/ds9/equipped(mob/user, slot)  // BLUEMOON ADD
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus
		brc_worn = TRUE

/obj/item/clothing/suit/storage/trek/ds9/dropped(mob/user)  // BLUEMOON ADD
	. = ..()
	if(brc_worn && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)
		brc_worn = FALSE

/obj/item/clothing/suit/storage/trek/ds9/admiral // Only for adminuz
	name = "Admiral Overcoat"
	desc = "Специальное пальто адмиралтейства, позволяющее высшим флотским офицерам выглядеть модно и оставаться защищёнными."
	icon_state = "trek_ds9_coat_adm"
	item_state = "trek_ds9_coat_adm"
	permeability_coefficient = 0.01
	armor_type = /datum/armor/admiral_uniform_and_prison
	brc_mitigation_bonus = 15  // BLUEMOON ADD

//MODERN ish Joan sqrl sprites. I think

//For general use
/obj/item/clothing/suit/storage/fluff/fedcoat
	name = "Federation Uniform Jacket"
	desc = "Форменная куртка Объединённой Федерации. Установить фазеры на сногсшибательность."
	icon = 'modular_citadel/icons/obj/clothing/trek_item_icon.dmi'
	mob_overlay_icon = 'modular_citadel/icons/mob/clothing/trek_mob_icon.dmi'
	icon_state = "fedcoat"
	item_state = "fedcoat"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	blood_overlay_type = "coat"
	body_parts_covered = CHEST|GROIN|ARMS
	allowed = list(
		/obj/item/tank/internals/emergency_oxygen,
		/obj/item/flashlight,
		/obj/item/analyzer,
		/obj/item/radio,
		/obj/item/gun,
		/obj/item/melee/baton,
		/obj/item/restraints/handcuffs,
		/obj/item/reagent_containers/hypospray,
		/obj/item/hypospray,
		/obj/item/healthanalyzer,
		/obj/item/reagent_containers/syringe,
		/obj/item/reagent_containers/glass/bottle/vial,
		/obj/item/reagent_containers/glass/beaker,
		/obj/item/storage/pill_bottle,
		/obj/item/taperecorder)
	armor_type = /datum/armor/security_and_syndicate_basic
	brc_mitigation_bonus = 10  // BLUEMOON ADD
	var/unbuttoned = FALSE

/obj/item/clothing/suit/storage/fluff/fedcoat/equipped(mob/user, slot)  // BLUEMOON ADD
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus
		brc_worn = TRUE

/obj/item/clothing/suit/storage/fluff/fedcoat/dropped(mob/user)  // BLUEMOON ADD
	. = ..()
	if(brc_worn && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)
		brc_worn = FALSE

/obj/item/clothing/suit/storage/fluff/fedcoat/verb/toggle()
	set name = "Toggle coat buttons"
	set category = "Object"
	set src in usr

	var/mob/living/L = usr
	if(!istype(L) || !CHECK_MOBILITY(L, MOBILITY_USE))
		return FALSE

	switch(unbuttoned)
		if(FALSE)
			icon_state = "[initial(icon_state)]_open"
			item_state = "[initial(item_state)]_open"
			unbuttoned = TRUE
			to_chat(usr,"You unbutton the coat.")
		if(TRUE)
			icon_state = "[initial(icon_state)]"
			item_state = "[initial(item_state)]"
			unbuttoned = FALSE
			to_chat(usr,"You button up the coat.")
	usr.update_inv_wear_suit()

//Variants
/obj/item/clothing/suit/storage/fluff/fedcoat/medsci
	icon_state = "fedblue"
	item_state = "fedblue"
	armor_type = /datum/armor/bio50_acid45

/obj/item/clothing/suit/storage/fluff/fedcoat/eng
	icon_state = "fedeng"
	item_state = "fedeng"
	armor_type = /datum/armor/rad20_fire30_acid45

/obj/item/clothing/suit/storage/fluff/fedcoat/capt
	icon_state = "fedcapt"
	item_state = "fedcapt"
	armor_type = /datum/armor/command
	brc_mitigation_bonus = 15  // BLUEMOON ADD

//"modern" ones for fancy

/obj/item/clothing/suit/storage/fluff/modernfedcoat
	name = "Modern Federation Uniform Jacket"
	desc = "Современный форменный пиджак Объединённой Федерации."
	icon = 'modular_citadel/icons/obj/clothing/trek_item_icon.dmi'
	mob_overlay_icon = 'modular_citadel/icons/mob/clothing/trek_mob_icon.dmi'
	icon_state = "fedmodern"
	item_state = "fedmodern"
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	body_parts_covered = CHEST|GROIN|ARMS
	allowed = list(
	/obj/item/tank/internals/emergency_oxygen,
		/obj/item/flashlight,
		/obj/item/analyzer,
		/obj/item/radio,
		/obj/item/gun,
		/obj/item/melee/baton,
		/obj/item/restraints/handcuffs,
		/obj/item/reagent_containers/hypospray,
		/obj/item/hypospray,
		/obj/item/healthanalyzer,
		/obj/item/reagent_containers/syringe,
		/obj/item/reagent_containers/glass/bottle/vial,
		/obj/item/reagent_containers/glass/beaker,
		/obj/item/storage/pill_bottle,
		/obj/item/taperecorder)
	armor_type = /datum/armor/command
	brc_mitigation_bonus = 15  // BLUEMOON ADD

/obj/item/clothing/suit/storage/fluff/modernfedcoat/equipped(mob/user, slot)  // BLUEMOON ADD
	. = ..()
	if(slot == ITEM_SLOT_OCLOTHING && brc_mitigation_bonus > 0 && isliving(user))
		user.brc_mitigation += brc_mitigation_bonus
		brc_worn = TRUE

/obj/item/clothing/suit/storage/fluff/modernfedcoat/dropped(mob/user)  // BLUEMOON ADD
	. = ..()
	if(brc_worn && isliving(user))
		user.brc_mitigation = max(0, user.brc_mitigation - brc_mitigation_bonus)
		brc_worn = FALSE

//Variants
/obj/item/clothing/suit/storage/fluff/modernfedcoat/medsci
	icon_state = "fedmodernblue"
	item_state = "fedmodernblue"
	armor_type = /datum/armor/bio50_acid45


/obj/item/clothing/suit/storage/fluff/modernfedcoat/eng
	icon_state = "fedmoderneng"
	item_state = "fedmoderneng"
	armor_type = /datum/armor/rad20_fire30_acid45

/obj/item/clothing/suit/storage/fluff/modernfedcoat/sec
	icon_state = "fedmodernsec"
	item_state = "fedmodernsec"
	armor_type = /datum/armor/suit_sec
	brc_mitigation_bonus = 10  // BLUEMOON ADD

/obj/item/clothing/head/caphat/formal/fedcover
	name = "Federation Officer's Cap"
	armor_type = /datum/armor/head_captain
	desc = "Офицерская фуражка, требующая дисциплины от того, кто ее носит."
	icon = 'modular_citadel/icons/obj/clothing/trek_item_icon.dmi'
	icon_state = "fedcapofficer"
	mob_overlay_icon = 'modular_citadel/icons/mob/clothing/trek_mob_icon.dmi'
	item_state = "fedcapofficer"

//Variants
/obj/item/clothing/head/caphat/formal/fedcover/medsci
	icon_state = "fedcapsci"
	item_state = "fedcapsci"
	armor_type = /datum/armor/bio50_acid45

/obj/item/clothing/head/caphat/formal/fedcover/eng
	icon_state = "fedcapeng"
	item_state = "fedcapeng"
	armor_type = /datum/armor/rad20_fire30_acid45

/obj/item/clothing/head/caphat/formal/fedcover/sec
	icon_state = "fedcapsec"
	item_state = "fedcapsec"
	armor_type = /datum/armor/command_and_security

/obj/item/clothing/head/caphat/formal/fedcover/black
	icon_state = "fedcapblack"
	item_state = "fedcapblack"
	armor_type = /datum/armor/head_captain

//orvilike caps
/obj/item/clothing/head/kepi/orvi
	name = "\improper Federation kepi"
	desc = "Фуражка с козырьком, которую носят все офицеры с 2550-х годов."
	icon_state = "kepi_ass"

/obj/item/clothing/head/kepi/orvi/command
	icon_state = "kepi_com"
	armor_type = /datum/armor/head_captain

/obj/item/clothing/head/kepi/orvi/sec
	icon_state = "kepi_sec"
	armor_type = /datum/armor/command_and_security

/obj/item/clothing/head/kepi/orvi/eng
	icon_state = "kepi_eng"
	armor_type = /datum/armor/rad20_fire30_acid45

/obj/item/clothing/head/kepi/orvi/medsci
	icon_state = "kepi_medsci"
	armor_type = /datum/armor/bio50_acid45

/obj/item/clothing/head/kepi/orvi/service
	icon_state = "kepi_srv"
