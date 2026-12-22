// Bluespace wallet
/obj/item/storage/wallet/bluespace
	name = "\improper wallet of holding"
	desc = "Свидетельство высокомерия науки. Здесь хранится в три раза больше украденных удостоверений личности."
	icon = 'modular_splurt/icons/obj/storage.dmi'
	icon_state = "wallet_bluespace"

	// Copied from bag of holding
	resistance_flags = FIRE_PROOF
	item_flags = NO_MAT_REDEMPTION
	rad_flags = RAD_PROTECT_CONTENTS | RAD_NO_CONTAMINATE

/obj/item/storage/wallet/bluespace/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_items = 12

/obj/item/storage/wallet/bluespace/update_icon_state()
	// Don't update icons
	return

// Tailbags
/obj/item/storage/wallet/tailbag
	name = "tailbag"
	desc = "Сумка для хранения мелких вещей. Он крепится вокруг основания хвоста."
	icon = 'modular_splurt/icons/obj/storage.dmi'
	icon_state = "tailbag"

/obj/item/storage/wallet/tailbag/update_icon_state()
	// Don't update icons
	return

/obj/item/storage/wallet/tailbag/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_items = 6
	// The parent wallet whitelist is a shared static now: never mutate it in
	// place (the old `can_hold |=` poisoned every wallet). Build the merged
	// tailbag whitelist once and reuse it for every tailbag.
	var/static/list/tailbag_can_hold
	if(isnull(tailbag_can_hold))
		tailbag_can_hold = STR.can_hold | typecacheof(list( // Extra items that can go in tailbags, on top of common wallet list
	/obj/item/restraints/handcuffs,
	/obj/item/assembly/flash,
	/obj/item/laser_pointer,
	/obj/item/modular_computer/pda,
	/obj/item/paicard,
	/obj/item/storage/fancy/cigarettes,
	/obj/item/clothing/accessory/necklace,
	/obj/item/clothing/accessory/medal,
	/obj/item/clothing/accessory/lawyers_badge,
	/obj/item/clothing/accessory/talisman,
	/obj/item/clothing/accessory/pride,
	/obj/item/clothing/accessory/fireresist,
	/obj/item/clothing/accessory/lavawalk,
	/obj/item/clothing/accessory/badge,
	/obj/item/clothing/accessory/badge_nt,
	/obj/item/clothing/accessory/badge_syndi,
	/obj/item/clothing/accessory/booma_patch,
	/obj/item/clothing/accessory/skull_patch,
	/obj/item/clothing/accessory/ac_patch,
	/obj/item/clothing/accessory/monolith_patch,
	/obj/item/clothing/accessory/tratch_patch,
		/obj/item/clothing/accessory/paws_patch,
		/obj/item/buttplug,
		))
	STR.can_hold = tailbag_can_hold

/obj/item/storage/wallet/tailbag/xtralg
	name = "XL Tailbag"
	desc = "Большая хвостовая сумка для более крупных существ."
	icon = 'modular_splurt/icons/obj/storage.dmi'
	icon_state = "tailbag_xl"

/obj/item/storage/wallet/tailbag/xtralg/update_icon_state()
	// Don't update icons
	return

/obj/item/storage/wallet/tailbag/xtralg/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_items = 8

//
