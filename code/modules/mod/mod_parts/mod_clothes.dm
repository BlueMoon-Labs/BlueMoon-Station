/obj/item/clothing/mod_part/head
	armor_type = /datum/armor/modsuit_parts_and_control
	name = "MOD helmet"
	desc = "Шлем для MOD-костюма."
	icon = 'modular_bluemoon/icons/obj/clothing/modsuit/mod_clothing.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/modsuit/mod_clothing.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/modsuit/mod_clothing_anthro.dmi'
	icon_state = "helmet"
	item_state = "helmet"
	body_parts_covered = HEAD
	heat_protection = HEAD
	cold_protection = HEAD
	max_heat_protection_temperature = SPACE_SUIT_MAX_TEMP_PROTECT
	min_cold_protection_temperature = SPACE_SUIT_MIN_TEMP_PROTECT
	clothing_flags = THICKMATERIAL|ALLOWINTERNALS
	resistance_flags = NONE
	flash_protect = 0
	flags_inv = HIDEFACIALHAIR
	flags_cover = NONE
	visor_flags = THICKMATERIAL|STOPSPRESSUREDAMAGE
	visor_flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR
	visor_flags_cover = HEADCOVERSMOUTH|HEADCOVERSEYES
	item_flags = IMMUTABLE_SLOW
	can_be_reinforced = FALSE
	var/alternate_layer = NECK_LAYER
	mutantrace_variation = STYLE_MUZZLE
	theme_category = HELMET_FLAGS
	slot_flags = ITEM_SLOT_HEAD
	var/vision_flags
	var/blockTracking = 0
	var/darkness_view = 2
	var/lighting_alpha
	var/lighting_cutoff = null
	var/list/color_cutoffs = null

/obj/item/clothing/mod_part/head/update_flags(list/used_skin)
	. = ..()
	alternate_worn_layer = used_skin["HELMET_LAYER"]
	alternate_layer = used_skin["HELMET_LAYER"]

/obj/item/clothing/mod_part/head/seal_part(seal)
	. = ..()
	if(seal)
		alternate_worn_layer = null
	else
		alternate_worn_layer = alternate_layer
	mod?.wearer?.update_inv_head()
	mod?.wearer?.update_inv_wear_mask()
	mod?.wearer?.update_hair()

//Дать на альт-клик отображать глаза поверх шлема.
/obj/item/clothing/mod_part/suit
	armor_type = /datum/armor/modsuit_parts_and_control
	name = "MOD chestplate"
	desc = "Нагрудник для MOD-костюма."
	icon = 'modular_bluemoon/icons/obj/clothing/modsuit/mod_clothing.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/modsuit/mod_clothing.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/modsuit/mod_clothing_anthro.dmi'
	icon_state = "chestplate"
	item_state = "chestplate"
	tail_state = ""
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	heat_protection = CHEST|GROIN|LEGS|ARMS
	cold_protection = CHEST|GROIN|LEGS|ARMS
	max_heat_protection_temperature = SPACE_SUIT_MAX_TEMP_PROTECT
	min_cold_protection_temperature = SPACE_SUIT_MIN_TEMP_PROTECT
	clothing_flags = THICKMATERIAL
	visor_flags = STOPSPRESSUREDAMAGE
	visor_flags_inv = HIDEJUMPSUIT
	item_flags = IMMUTABLE_SLOW
	can_be_reinforced = FALSE
	allowed = MOD_BASE_ALLOWED
	resistance_flags = NONE
	mutantrace_variation = STYLE_DIGITIGRADE
	theme_category = CHESTPLATE_FLAGS
	slot_flags = ITEM_SLOT_OCLOTHING
	exposed_genital_layer = EXPOSED_OVER_SUIT_LAYER
	var/taur_types_icon_whitelist = alist(	"_canine" = list("Canine", "Feline", "Eevee", "Virgo - Synthetic Feline",\
																"Virgo - Synthetic Feline (Inverted)", "Virgo - Synthetic Wolf", "Virgo - Synthetic Wolf (Inverted)"),)
	var/fire_resist = T0C+100
	var/blood_overlay_type = "armor"
	var/brc_mitigation_bonus = 0
	var/brc_applied = 0
	var/mob/living/brc_wearer

/obj/item/clothing/mod_part/suit/equipped(mob/user, slot)
	. = ..()
	update_brc()

/obj/item/clothing/mod_part/suit/dropped(mob/user)
	clear_brc()
	return ..()

/obj/item/clothing/mod_part/suit/Destroy()
	clear_brc()
	return ..()

/obj/item/clothing/mod_part/suit/proc/set_brc_bonus(bonus)
	brc_mitigation_bonus = bonus
	update_brc()

/obj/item/clothing/mod_part/suit/proc/update_brc()
	clear_brc()
	var/mob/living/carbon/human/user = loc
	if(!istype(user) || user.wear_suit != src || brc_mitigation_bonus <= 0)
		return
	brc_wearer = user
	brc_applied = brc_mitigation_bonus
	brc_wearer.brc_mitigation += brc_applied
	RegisterSignal(brc_wearer, COMSIG_PARENT_QDELETING, PROC_REF(on_brc_wearer_deleted))

/obj/item/clothing/mod_part/suit/proc/clear_brc()
	if(brc_wearer)
		UnregisterSignal(brc_wearer, COMSIG_PARENT_QDELETING)
		brc_wearer.brc_mitigation = max(0, brc_wearer.brc_mitigation - brc_applied)
	brc_wearer = null
	brc_applied = 0

/obj/item/clothing/mod_part/suit/proc/on_brc_wearer_deleted()
	SIGNAL_HANDLER
	clear_brc()

/obj/item/clothing/mod_part/suit/seal_part(seal)
	var/old_flags = flags_inv
	. = ..()
	mod?.wearer?.update_inv_wear_suit()
	mod?.wearer?.update_inv_w_uniform()
	if((old_flags ^ flags_inv) & HIDEJUMPSUIT)
		mod?.wearer?.update_genitals()

/obj/item/clothing/mod_part/gloves
	armor_type = /datum/armor/modsuit_parts_and_control
	name = "MOD gauntlets"
	desc = "Пара рукавиц для MOD-костюма."
	icon = 'modular_bluemoon/icons/obj/clothing/modsuit/mod_clothing.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/modsuit/mod_clothing.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/modsuit/mod_clothing_anthro.dmi'
	icon_state = "gauntlets"
	item_state = "gauntlets"
	body_parts_covered = HANDS|ARMS
	heat_protection = HANDS|ARMS
	cold_protection = HANDS|ARMS
	max_heat_protection_temperature = SPACE_SUIT_MAX_TEMP_PROTECT
	min_cold_protection_temperature = SPACE_SUIT_MIN_TEMP_PROTECT
	clothing_flags = THICKMATERIAL
	resistance_flags = NONE
	item_flags = IMMUTABLE_SLOW
	can_be_reinforced = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_NO_ANTHRO_ICON
	theme_category = GAUNTLETS_FLAGS
	slot_flags = ITEM_SLOT_GLOVES
	exposed_genital_layer = GENITALS_EXPOSED_LAYER
	var/datum/component/tackler/gloves_tackler
	var/transfer_blood = FALSE
	var/transfer_prints = FALSE

	var/saved_siemens_coefficient

/obj/item/clothing/mod_part/gloves/Destroy()
	clear_mod_tackler_component()
	. = ..()

/obj/item/clothing/mod_part/gloves/proc/clear_mod_tackler_component()
	if(!QDELETED(gloves_tackler)) // Bluemoon EDIT: Only release the profile owned by these gauntlets.
		gloves_tackler.release_tackle_equipment(src)
	gloves_tackler = null

/obj/item/clothing/mod_part/gloves/use_clothing_features_through_overslot()
	. = ..()
	var/obj/item/clothing/gloves/gloves_in_overslot = overslot

	if(!istype(gloves_in_overslot, /obj/item/clothing/gloves))
		return
	if(siemens_coefficient != 0)
		saved_siemens_coefficient = siemens_coefficient
		siemens_coefficient = gloves_in_overslot.siemens_coefficient //изоли

	if(!istype(gloves_in_overslot, /obj/item/clothing/gloves/tackler))
		return

	var/obj/item/clothing/gloves/tackler/G = gloves_in_overslot
	gloves_tackler = G.grant_tackler_component(mod.wearer, src) // Bluemoon EDIT

/obj/item/clothing/mod_part/gloves/restore_normal_features()
	. = ..()
	if(!isnull(saved_siemens_coefficient))
		siemens_coefficient = saved_siemens_coefficient
		saved_siemens_coefficient = null
	clear_mod_tackler_component()

/obj/item/clothing/mod_part/gloves/seal_part(seal)
	. = ..()
	mod?.wearer?.update_inv_gloves()

/obj/item/clothing/mod_part/gloves/proc/Touch(atom/A, proximity)
	return FALSE // return TRUE to cancel attack_hand()

/obj/item/clothing/mod_part/shoes
	armor_type = /datum/armor/modsuit_parts_and_control
	name = "MOD boots"
	desc = "Пара ботинок для MOD-костюма."
	icon = 'modular_bluemoon/icons/obj/clothing/modsuit/mod_clothing.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/modsuit/mod_clothing.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/icons/mob/clothing/modsuit/mod_clothing_anthro.dmi'
	icon_state = "boots"
	item_state = "boots"
	body_parts_covered = FEET|LEGS
	heat_protection = FEET|LEGS
	cold_protection = FEET|LEGS
	max_heat_protection_temperature = SPACE_SUIT_MAX_TEMP_PROTECT
	min_cold_protection_temperature = SPACE_SUIT_MIN_TEMP_PROTECT
	clothing_flags = THICKMATERIAL
	resistance_flags = NONE
	item_flags = IMMUTABLE_SLOW
	can_be_reinforced = FALSE
	mutantrace_variation = STYLE_DIGITIGRADE
	theme_category = BOOTS_FLAGS
	slot_flags = ITEM_SLOT_FEET

/obj/item/clothing/mod_part/shoes/seal_part(seal)
	. = ..()
	mod?.wearer?.update_inv_shoes()

/obj/item/clothing/mod_part/shoes/negates_gravity()
	return clothing_flags & NOSLIP
