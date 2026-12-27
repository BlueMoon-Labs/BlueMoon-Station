/obj/item/clothing/suit
	icon = 'icons/obj/clothing/suits.dmi'
	name = "suit"
	block_priority = BLOCK_PRIORITY_WEAR_SUIT
	var/fire_resist = T0C+100
	allowed = list(/obj/item/tank/internals/emergency_oxygen, /obj/item/tank/internals/plasmaman, /obj/item/melee/forge, /obj/item/melee/smith)

	drop_sound = 'sound/items/handling/cloth_drop.ogg'
	pickup_sound = 'sound/items/handling/cloth_pickup.ogg'
	slot_flags = ITEM_SLOT_OCLOTHING
	body_parts_covered = CHEST
	var/brc_mitigation_bonus = 0  // BLUEMOON ADD - BRC бонус брони
	var/brc_worn = FALSE  // BLUEMOON ADD - был ли бонус фактически применён при надевании
	var/blood_overlay_type = "suit"
	/// Существительное части одежды, которую мы toggle'им, например: "Кнопки", "Рукава"
	var/togglename = null
	var/suittoggled = FALSE
	limb_integrity = 0 // disabled for most exo-suits
	mutantrace_variation = STYLE_DIGITIGRADE

/obj/item/clothing/suit/worn_overlays(isinhands = FALSE, icon_file, used_state, style_flags = NONE)
	. = ..()
	if(!isinhands)
		if(damaged_clothes)
			var/mutable_appearance/damage = mutable_appearance('icons/effects/item_damage.dmi', "damaged[blood_overlay_type]")
			if(style_flags & STYLE_ALL_TAURIC)
				// Рисунок повреждений занимает один тайл в центре двухтайлового костюма.
				damage.pixel_x = world.icon_size / 2
				damage.blend_mode = BLEND_INSET_OVERLAY
			. += damage
		if(blood_DNA)
			var/file2use = (style_flags & STYLE_ALL_TAURIC) ? 'modular_citadel/icons/mob/64x32_effects.dmi' : 'icons/effects/blood.dmi'
			. += mutable_appearance(file2use, "[blood_overlay_type]blood", color = blood_DNA_to_color(), blend_mode = blood_DNA_to_blend())
		var/mob/living/carbon/human/M = loc
		if(!ishuman(loc))
			return
		if(tail_state && tail_state != "none" && M.dna?.features["hardsuit_with_tail"] && !M.get_bodypart_effect_params("tail"))
			// Для некоторых костюмов заявлена поддержка тавров, но в DMI нет нужного спрайта.
			var/has_taur_sprite = (style_flags & STYLE_ALL_TAURIC) && icon_exists(icon_file, used_state)
			var/open_rig = istype(src, /obj/item/clothing/suit/space/hardsuit) && !M.worn_suit_hides_tail()
			if(!has_taur_sprite && !open_rig)
				var/tail_icon = tail_suit_worn_overlay || 'modular_bluemoon/icons/mob/clothing/tails_digi.dmi'
				. += mutable_appearance(tail_icon, tail_state)
		var/obj/item/clothing/under/U = M.w_uniform
		//SANDSTORM EDIT
		if(istype(U) && !CHECK_BITFIELD(U.flags_inv, HIDEACCESSORY))
			for(var/obj/item/clothing/accessory/attached as anything in U.accessories_attached)
				if(CHECK_BITFIELD(attached.flags_inv, HIDEACCESSORY) || !attached.above_suit)
					continue
				. += attached.build_worn_icon()
		//SANDSTORM EDIT END

/obj/item/clothing/suit/update_clothes_damaged_state()
	..()
	if(ismob(loc))
		var/mob/M = loc
		M.update_inv_wear_suit()
