/mob/living/carbon
	var/list/overlays_standing[TOTAL_LAYERS]
	/// Зеркальные копии части [var/overlays_standing] на эмиссивном плане. Хранятся отдельно,
	/// чтобы в кэше оставалось только настоящее изображение персонажа (по нему ходят тесты и
	/// код, который считает свечение).
	var/list/overlays_emissive_blockers[TOTAL_LAYERS]
	var/arms_bound_behind_back = FALSE

/mob/living/carbon/proc/apply_overlay(cache_index)
	if((. = overlays_standing[cache_index]))
		refresh_emissive_blockers(cache_index)
		if(overlays_emissive_blockers[cache_index])
			add_overlay(overlays_emissive_blockers[cache_index])
		add_overlay(.)
	update_small_sprite()
	SEND_SIGNAL(src, COMSIG_MODLINK_APPEARANCE_CHANGED)

/mob/living/carbon/proc/remove_overlay(cache_index)
	var/I = overlays_standing[cache_index]
	if(I)
		cut_overlay(I)
		overlays_standing[cache_index] = null
	remove_emissive_blockers(cache_index)
	update_small_sprite()
	SEND_SIGNAL(src, COMSIG_MODLINK_APPEARANCE_CHANGED)

/// Пересобирает блокеры для слоя. На эмиссивном плане блокер стоит на своём слое (например,
/// волосы на [HAIR_LAYER]), а свечение глаз глубже ([BODY_LAYER]) — поэтому волосы гасят
/// свечение глаз и своё, и чужое, ровно так же, как на игровом плане. Порядок внутри слоя
/// не важен: блокеры ничего не подсвечивают, они только стирают уже нарисованное свечение.
/mob/living/carbon/proc/refresh_emissive_blockers(cache_index)
	remove_emissive_blockers(cache_index)
	if(!(cache_index in GLOB.emissive_blocked_layers))
		return
	var/images = overlays_standing[cache_index]
	if(!images)
		return
	// Большинство слоёв (униформа, голова, обувь...) хранят один mutable_appearance, а не список.
	// Оборачиваем его, иначе блокеры строились бы только для списка волос и одежда
	// пропускала бы свечение тела насквозь.
	if(!islist(images))
		images = list(images)
	var/list/blockers
	for(var/image/im in images)
		// Эмиссивную копию гасить бессмысленно: она и так на эмиссивном плане.
		var/true_plane = PLANE_TO_TRUE(im.plane)
		if(true_plane == EMISSIVE_PLANE || true_plane == EMISSIVE_UNBLOCKABLE_PLANE)
			continue
		var/blocker = emissive_blocker_copy(im, src)
		if(blocker)
			LAZYADD(blockers, blocker)
	if(length(blockers) > 1)
		blockers = pack_emissive_blockers(blockers)
	if(blockers)
		overlays_emissive_blockers[cache_index] = blockers

/mob/living/carbon/proc/pack_emissive_blockers(list/blockers)
	var/list/by_layer = list()
	for(var/mutable_appearance/blocker as anything in blockers)
		if(blocker.blend_mode != BLEND_DEFAULT)
			return blockers
		LAZYADD(by_layer["[blocker.layer]"], blocker)
	. = list()
	for(var/layer_key in by_layer)
		var/list/layer_blockers = by_layer[layer_key]
		var/mutable_appearance/first_blocker = layer_blockers[1]
		if(length(layer_blockers) == 1)
			. += first_blocker
			continue
		// Один оверлей на слой сохраняет порядок перекрытия собственного свечения.
		var/mutable_appearance/group = mutable_appearance('icons/effects/effects.dmi', "nothing", first_blocker.layer, first_blocker.plane, appearance_flags = KEEP_TOGETHER | TILE_BOUND | PIXEL_SCALE)
		group.overlays = layer_blockers
		. += group

/mob/living/carbon/proc/remove_emissive_blockers(cache_index)
	var/blockers = overlays_emissive_blockers[cache_index]
	if(blockers)
		cut_overlay(blockers)
		overlays_emissive_blockers[cache_index] = null

/mob/living/carbon/regenerate_icons()
	if(mob_transforming)
		return TRUE
	update_inv_hands()
	update_inv_handcuffed()
	update_inv_legcuffed()
	update_fire()


/mob/living/carbon/update_inv_hands()
	remove_overlay(HANDS_LAYER)
	remove_overlay(HANDS_BEHIND_LAYER)
	if (handcuffed)
		drop_all_held_items()
		return

	var/list/hands = list()
	var/list/behindhands = list()
	for(var/obj/item/I in held_items)
		if(client && hud_used && hud_used.hud_version != HUD_STYLE_NOHUD)
			I.screen_loc = ui_hand_position(get_held_index_of_item(I), I.base_pixel_x, I.base_pixel_y)
			client.screen += I
			if(observers && observers.len)
				for(var/M in observers)
					var/mob/dead/observe = M
					if(observe.client && observe.client.eye == src)
						observe.client.screen += I
					else
						observers -= observe
						if(!observers.len)
							observers = null
							break

		var/icon_file = I.lefthand_file
		var/behind_file = I.lefthand_behind_file
		if(get_held_index_of_item(I) % 2 == 0)
			icon_file = I.righthand_file
			behind_file = I.righthand_behind_file

		hands += I.build_worn_icon(default_layer = HANDS_LAYER, default_icon_file = icon_file, isinhands = TRUE)
		if(behind_file)
			behindhands += I.build_worn_icon(default_layer = HANDS_BEHIND_LAYER, default_icon_file = behind_file, isinhands = TRUE)

	if(behindhands.len)
		overlays_standing[HANDS_BEHIND_LAYER] = behindhands
		apply_overlay(HANDS_BEHIND_LAYER)
	overlays_standing[HANDS_LAYER] = hands
	apply_overlay(HANDS_LAYER)

/mob/living/carbon/update_fire(var/fire_icon = "Generic_mob_burning")
	remove_overlay(FIRE_LAYER)

	if(on_fire)
		var/mutable_appearance/new_fire_overlay = mutable_appearance('icons/mob/OnFire.dmi', fire_icon, -FIRE_LAYER)
		new_fire_overlay.appearance_flags = RESET_COLOR
		overlays_standing[FIRE_LAYER] = new_fire_overlay

	apply_overlay(FIRE_LAYER)

/mob/living/carbon/update_damage_overlays()
	remove_overlay(DAMAGE_LAYER)
	var/list/images = list()
	var/list/blood_tint = wound_color_matrix(get_wound_color())
	var/hidden_parts = hidden_injury_parts()
	for(var/obj/item/bodypart/part as anything in bodyparts)
		if(!part.dmg_overlay_type || (part.body_part & hidden_parts))
			continue
		if(!part.brutestate && !part.burnstate && !part.trauma_state && !part.wound_burn_stage)
			continue
		part.add_damage_images(images, blood_tint)
	if(!length(images))
		return
	overlays_standing[DAMAGE_LAYER] = images
	apply_overlay(DAMAGE_LAYER)

/// Returns blood color used for wound bleeding overlays and brute damage overlays
/mob/living/carbon/proc/get_wound_color()
	return BLOOD_COLOR_HUMAN

/mob/living/carbon/human/get_wound_color()
	return dna?.species?.resolve_blood_color(dna) || BLOOD_COLOR_HUMAN

/// Handles bleeding overlays on the mob
/mob/living/carbon/proc/update_wound_overlays()
	remove_overlay(WOUND_LAYER)

	if(ishuman(src))
		var/mob/living/carbon/human/human_src = src
		if(NOBLOOD in human_src.dna?.species?.species_traits)
			return

	var/mutable_appearance/wound_overlay
	var/wound_color = get_wound_color()
	var/hidden_parts = hidden_injury_parts()
	for(var/obj/item/bodypart/iter_part as anything in bodyparts)
		if(iter_part.body_part & hidden_parts)
			continue
		if(iter_part.bleed_overlay_icon)
			wound_overlay ||= mutable_appearance('icons/mob/effects/bleed_overlays.dmi', "blank", -WOUND_LAYER, appearance_flags = KEEP_TOGETHER)
			wound_overlay.color = wound_color
			var/prefix = (iter_part.dmg_overlay_type in list("teshari", "vox", MONKEY_BODYPART)) ? "[iter_part.dmg_overlay_type]_" : ""
			wound_overlay.add_overlay("[prefix][iter_part.bleed_overlay_icon]")

	if(isnull(wound_overlay))
		return

	overlays_standing[WOUND_LAYER] = wound_overlay
	apply_overlay(WOUND_LAYER)

/// Handles gauze and splint overlays on limbs
/mob/living/carbon/proc/update_bandage_overlays()
	update_surgery_overlays()
	remove_overlay(MEDICINE_LAYER)

	var/mutable_appearance/bandage_overlay
	var/hidden_parts = hidden_injury_parts()
	for(var/obj/item/bodypart/bodypart as anything in bodyparts)
		if(bodypart.body_part & hidden_parts)
			continue
		if(istype(bodypart, /obj/item/bodypart/l_leg/naga_tail))
			continue
		var/obj/item/stack/medical/gauze/our_gauze = bodypart.current_gauze
		if(!our_gauze)
			continue
		bandage_overlay ||= mutable_appearance('icons/mob/effects/on_limb_overlays.dmi', "", -MEDICINE_LAYER)
		bandage_overlay.add_overlay(our_gauze.get_overlay_prefix(bodypart))

	if(isnull(bandage_overlay))
		return

	overlays_standing[MEDICINE_LAYER] = bandage_overlay
	apply_overlay(MEDICINE_LAYER)


/mob/living/carbon/update_inv_wear_mask()
	remove_overlay(FACEMASK_LAYER)

	if(!get_bodypart(BODY_ZONE_HEAD)) //Decapitated
		return

	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_MASK) + 1]
		inv?.update_icon()

	if(wear_mask)
		if(!(head && (head.flags_inv & HIDEMASK)))
			overlays_standing[FACEMASK_LAYER] = wear_mask.build_worn_icon(default_layer = FACEMASK_LAYER, default_icon_file = 'icons/mob/clothing/mask.dmi', override_state = wear_mask.icon_state)
		update_hud_wear_mask(wear_mask)

	apply_overlay(FACEMASK_LAYER)

/mob/living/carbon/update_inv_neck()
	remove_overlay(NECK_LAYER)

	if(client && hud_used && hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_NECK) + 1])
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_NECK) + 1]
		inv.update_icon()

	if(wear_neck)
		if(!(head && (head.flags_inv & HIDENECK)) || istype(wear_neck, /obj/item/clothing/head/mob_holder))
			var/chosen_icon = dna.species.species_worn_icon(dna.species.icon_neck, wear_neck.icon_state) || wear_neck.mob_overlay_icon || 'icons/mob/clothing/neck.dmi'
			overlays_standing[NECK_LAYER] = wear_neck.build_worn_icon(default_layer = NECK_LAYER, default_icon_file = chosen_icon, override_state = wear_neck.icon_state, use_mob_overlay_icon = FALSE)
		update_hud_neck(wear_neck)

	apply_overlay(NECK_LAYER)

/mob/living/carbon/update_inv_back()
	remove_overlay(BACK_LAYER)

	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_BACK) + 1]
		inv?.update_icon()

	if(back)
		var/chosen_icon = dna.species.species_worn_icon(dna.species.icon_back, back.icon_state) || back.mob_overlay_icon || 'icons/mob/clothing/back.dmi'
		overlays_standing[BACK_LAYER] = back.build_worn_icon(default_layer = BACK_LAYER, default_icon_file = chosen_icon, override_state = back.icon_state, use_mob_overlay_icon = FALSE)
		update_hud_back(back)

	apply_overlay(BACK_LAYER)

/mob/living/carbon/update_inv_head()
	remove_overlay(HEAD_LAYER)

	if(!get_bodypart(BODY_ZONE_HEAD)) //Decapitated
		return

	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_HEAD) + 1]
		inv?.update_icon()

	if(head)
		overlays_standing[HEAD_LAYER] = head.build_worn_icon(default_layer = HEAD_LAYER, default_icon_file = 'icons/mob/clothing/head.dmi', override_state = head.icon_state)
		update_hud_head(head)

	apply_overlay(HEAD_LAYER)


/mob/living/carbon/update_inv_handcuffed()
	remove_overlay(HANDCUFF_LAYER)
	if(handcuffed)
		var/worn_icon = handcuffed.mob_overlay_icon || 'icons/mob/clothing/restraints.dmi'
		var/mutable_appearance/cuffs = mutable_appearance(worn_icon, handcuffed.item_state, -handcuffed.handcuff_worn_layer)
		cuffs.color = handcuffed.color

		overlays_standing[HANDCUFF_LAYER] = cuffs
		apply_overlay(HANDCUFF_LAYER)

/mob/living/carbon/update_inv_legcuffed()
	if(legcuffed && HAS_TRAIT(src, TRAIT_NAGA_ANATOMY) && !legcuffed.can_apply_to_legs(src))
		dropItemToGround(legcuffed, TRUE)
	if(!istype(legcuffed, /obj/item/restraints/legcuffs/bola))
		remove_status_effect(/datum/status_effect/bola_snared)
	if(!istype(legcuffed, /obj/item/restraints/legcuffs/beartrap))
		remove_status_effect(/datum/status_effect/beartrap_ensnared)
	remove_overlay(LEGCUFF_LAYER)
	clear_alert("legcuffed")
	if(legcuffed)
		var/mutable_appearance/legcuffs = mutable_appearance('icons/mob/clothing/restraints.dmi', legcuffed.item_state, -LEGCUFF_LAYER)
		legcuffs.color = legcuffed.color

		overlays_standing[LEGCUFF_LAYER] = legcuffs
		apply_overlay(LEGCUFF_LAYER)
		if(istype(legcuffed, /obj/item/restraints/legcuffs/beartrap))
			throw_alert("legcuffed", /atom/movable/screen/alert/restrained/legcuffed/beartrap)
		else if(legcuffed.restrained_alert)
			throw_alert("legcuffed", legcuffed.restrained_alert)
		else
			throw_alert("legcuffed", /atom/movable/screen/alert/restrained/legcuffed, new_master = legcuffed)

//mob HUD updates for items in our inventory

//update whether handcuffs appears on our hud.
/mob/living/carbon/proc/update_hud_handcuffed()
	if(hud_used)
		for(var/hand in hud_used.hand_slots)
			var/atom/movable/screen/inventory/hand/H = hud_used.hand_slots[hand]
			if(H)
				H.update_icon()

//update whether our head item appears on our hud.
/mob/living/carbon/proc/update_hud_head(obj/item/I)
	return

//update whether our mask item appears on our hud.
/mob/living/carbon/proc/update_hud_wear_mask(obj/item/I)
	return

//update whether our neck item appears on our hud.
/mob/living/carbon/proc/update_hud_neck(obj/item/I)
	return

//update whether our back item appears on our hud.
/mob/living/carbon/proc/update_hud_back(obj/item/I)
	return

/mob/living/carbon/update_body()
	update_body_parts()

/mob/living/carbon/proc/update_body_parts()
	//CHECK FOR UPDATE
	var/oldkey = icon_render_key
	icon_render_key = generate_icon_render_key()
	if(oldkey == icon_render_key)
		return

	remove_overlay(BODYPARTS_LAYER)

	var/is_taur = FALSE
	if(dna?.species.mutant_bodyparts["taur"])
		var/datum/sprite_accessory/taur/T = GLOB.taur_list[dna.features["taur"]]
		if(T?.hide_legs)
			is_taur = TRUE

	for(var/X in bodyparts)
		var/obj/item/bodypart/BP = X
		BP.update_limb()

	icon_render_key = generate_icon_render_key()	//we need this here since update_limb() updates body_markings_list and changes icons

	//LOAD ICONS
	if(limb_icon_cache[icon_render_key])
		load_limb_from_cache()
		return

	//GENERATE NEW LIMBS
	var/static/list/leg_day = typecacheof(list(/obj/item/bodypart/r_leg, /obj/item/bodypart/l_leg))
	var/list/new_limbs = list()
	for(var/X in bodyparts)
		var/obj/item/bodypart/BP = X
		if(arms_bound_behind_back && (BP.body_part & ARMS))
			continue
		if(is_taur && leg_day[BP.type])
			continue
		new_limbs += BP.get_limb_icon()
	if(new_limbs.len)
		overlays_standing[BODYPARTS_LAYER] = new_limbs
		cache_limb_icons(icon_render_key, new_limbs)

	apply_overlay(BODYPARTS_LAYER)
	update_damage_overlays()
	update_wound_overlays()
	update_bandage_overlays()



/////////////////////
// Limb Icon Cache //
/////////////////////
/*
	Called from update_body_parts() these procs handle the limb icon cache.
	the limb icon cache adds an icon_render_key to a human mob, it represents:
	- skin_tone (if applicable)
	- gender
	- limbs (stores as the limb name and whether it is removed/fine, organic/robotic)
	These procs only store limbs as to increase the number of matching icon_render_keys
	This cache exists because drawing 6/7 icons for humans constantly is quite a waste
	See RemieRichards on irc.rizon.net #coderbus
*/

//produces a key based on the mob's limbs

/mob/living/carbon/proc/generate_icon_render_key(plane_offset = LIMB_PLANE_OFFSET(src))
	if(plane_offset)
		. += "-floor[plane_offset]"
	for(var/X in bodyparts)
		var/obj/item/bodypart/BP = X
		. += "-[BP.body_zone]"
		if(BP.use_digitigrade)
			. += "-digitigrade[BP.use_digitigrade]-[BP.digitigrade_type]"
		if(BP.animal_origin)
			. += "-[BP.animal_origin]"
		if(BP.is_organic_limb(FALSE))
			. += "-organic"
		else
			. += "-robotic"
		// Include any bodypart overlays (e.g. augment implants) so their sprite and
		// state participate in cache invalidation.
		if(BP.bodypart_overlays)
			for(var/datum/bodypart_overlay/overlay as anything in BP.bodypart_overlays)
				for(var/extra_key in overlay.icon_render_key(BP))
					. += "-[overlay]-[extra_key]"

	if(HAS_TRAIT(src, TRAIT_HUSK))
		. += "-husk"


/**
 * Положить набор конечностей в общий кэш, вытеснив самые старые записи.
 *
 * Кэш статический, то есть один на весь мир и на весь процесс, а пространство ключей у
 * generate_icon_render_key() неограниченное: сырые hex-цвета, JSON боди-маркингов, JSON
 * эмиссивных частей. Хуже того, манекен редактора персонажа (dummy.dm обнуляет
 * icon_render_key) пишет сюда постоянную запись на каждую перерисовку превью, а превью
 * перерисовывается на каждый клик в меню. За прод-раунд 10121 строка этого списка в
 * переписи памяти выросла с 4013 до 16718 слотов за двадцать пять минут и не собиралась
 * останавливаться: ни капа, ни вытеснения, ни сброса за раунд у него не было.
 *
 * Вытеснение FIFO, а не LRU: Cut(1, 2) снимает первую пару ключ-значение, то есть самую
 * раннюю вставленную (DM хранит ассоциативный список в порядке вставки), и стоит копейки.
 * LRU потребовал бы трогать список на каждом ПОПАДАНИИ, то есть в самом горячем месте.
 *
 * Вытесненная запись живых мобов не ломает: у моба свой список в
 * overlays_standing[BODYPARTS_LAYER], кэш держал лишь вторую ссылку, а промах чинится
 * обычной перегенерацией в update_body_parts().
 */
/mob/living/carbon/proc/cache_limb_icons(key, list/limbs)
	limb_icon_cache[key] = limbs
	while(length(limb_icon_cache) > LIMB_ICON_CACHE_MAX)
		limb_icon_cache.Cut(1, 2)

//change the mob's icon to the one matching its key
/mob/living/carbon/proc/load_limb_from_cache()
	if(limb_icon_cache[icon_render_key])
		remove_overlay(BODYPARTS_LAYER)
		overlays_standing[BODYPARTS_LAYER] = limb_icon_cache[icon_render_key]
		apply_overlay(BODYPARTS_LAYER)
	update_damage_overlays()
	update_wound_overlays()
	update_bandage_overlays()

//Ключ кэша частей тела несёт смещение этажа носителя: на новом этаже набор конечностей другой.
/mob/living/carbon/set_plane_offset(new_offset)
	. = ..()
	update_body()
	var/emissive_plane = GET_NEW_PLANE(EMISSIVE_PLANE, new_offset)
	for(var/cache_index in GLOB.emissive_blocked_layers)
		var/list/blockers = overlays_emissive_blockers[cache_index]
		if(!blockers)
			continue
		var/mutable_appearance/first_blocker = blockers[1]
		// Уже обновлённый блокер тела стоит перед свечением своего слоя.
		if(first_blocker.plane == emissive_plane)
			continue
		refresh_emissive_blockers(cache_index)
		if(overlays_emissive_blockers[cache_index])
			add_overlay(overlays_emissive_blockers[cache_index])
