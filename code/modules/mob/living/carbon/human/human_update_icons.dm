	///////////////////////
	//UPDATE_ICONS SYSTEM//
	///////////////////////
/* Keep these comments up-to-date if you -insist- on hurting my code-baby ;_;
This system allows you to update individual mob-overlays, without regenerating them all each time.
When we generate overlays we generate the standing version and then rotate the mob as necessary..

As of the time of writing there are 20 layers within this list. Please try to keep this from increasing. //32 and counting, good job guys
	var/overlays_standing[20]		//For the standing stance

Most of the time we only wish to update one overlay:
	e.g. - we dropped the fireaxe out of our left hand and need to remove its icon from our mob
	e.g.2 - our hair colour has changed, so we need to update our hair icons on our mob
In these cases, instead of updating every overlay using the old behaviour (regenerate_icons), we instead call
the appropriate update_X proc.
	e.g. - update_l_hand()
	e.g.2 - update_hair()

Note: Recent changes by aranclanos+carn:
	update_icons() no longer needs to be called.
	the system is easier to use. update_icons() should not be called unless you absolutely -know- you need it.
	IN ALL OTHER CASES it's better to just call the specific update_X procs.

Note: The defines for layer numbers is now kept exclusvely in __DEFINES/misc.dm instead of being defined there,
	then redefined and undefiend everywhere else. If you need to change the layering of sprites (or add a new layer)
	that's where you should start.

All of this means that this code is more maintainable, faster and still fairly easy to use.

There are several things that need to be remembered:
>	Whenever we do something that should cause an overlay to update (which doesn't use standard procs
	( i.e. you do something like l_hand = /obj/item/something new(src), rather than using the helper procs)
	You will need to call the relevant update_inv_* proc

	All of these are named after the variable they update from. They are defined at the mob/ level like
	update_clothing was, so you won't cause undefined proc runtimes with usr.update_inv_wear_id() if the usr is a
	slime etc. Instead, it'll just return without doing any work. So no harm in calling it for slimes and such.


>	There are also these special cases:
		update_damage_overlays()	//handles damage overlays for brute/burn damage
		update_wound_overlays()		//handles bleeding wound overlays
		update_body()				//Handles updating your mob's body layer and mutant bodyparts
									as well as sprite-accessories that didn't really fit elsewhere (underwear, undershirts, socks, lips, eyes)
									//NOTE: update_mutantrace() is now merged into this!
		update_hair()				//Handles updating your hair overlay (used to be update_face, but mouth and
									eyes were merged into update_body())


*/

/mob/living/carbon/human/ComponentInitialize()
	. = ..()
	RegisterSignal(src, SIGNAL_TRAIT(TRAIT_HUMAN_NO_RENDER), TYPE_PROC_REF(/mob, regenerate_icons))

//HAIR OVERLAY
/mob/living/carbon/human/update_hair()
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		dna?.species?.handle_hair(src)
		update_body_hardlight()

///Глубина отсрочки пересборки мутантных частей тела. Пока больше нуля,
///update_mutant_bodyparts() только помечает заявку. Полная перерисовка
///(regenerate_icons) трогает семь слотов одежды подряд, и каждый честно гнал
///handle_mutant_bodyparts - самый дорогой по self проц в профиле раунда
///(226мкс на вызов), то есть ~1.6мс мусора на каждую перерисовку. Счётчик, а не
///флаг, чтобы вложенный regenerate_icons не снимал отсрочку внешнего.
/mob/living/carbon/human/var/defer_mutant_bodyparts_update = 0
///Была ли за время отсрочки хоть одна заявка на пересборку мутантных частей.
/mob/living/carbon/human/var/pending_mutant_bodyparts_update = FALSE

/// Масштаб роста, уже применённый к матрице спрайта.
/mob/living/carbon/human/var/sprite_height_scale = 1

//used when putting/removing clothes that hide certain mutant body parts to just update those and not update the whole body.
/mob/living/carbon/human/proc/update_mutant_bodyparts(block_recursive_calls = FALSE)
	if(defer_mutant_bodyparts_update)
		pending_mutant_bodyparts_update = TRUE
		return
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		dna.species.handle_mutant_bodyparts(src, null, block_recursive_calls)

// После реанимации персонаж может какое-то время оставаться без сознания.
/mob/living/carbon/human/var/blink_after_revive = FALSE

/mob/living/carbon/human/set_stat(new_stat)
	. = ..()
	if(isnull(.))
		return
	if(. == DEAD)
		blink_after_revive = TRUE
	if((. >= UNCONSCIOUS) == (stat >= UNCONSCIOUS))
		return
	update_body()
	if(stat < UNCONSCIOUS && blink_after_revive)
		blink_after_revive = FALSE
		var/obj/item/organ/eyes/eyes = getorganslot(ORGAN_SLOT_EYES)
		eyes?.blink(repetitions = 3, initial_delay = 0.2 SECONDS)

/mob/living/carbon/human/update_body(update_genitals = FALSE, block_recursive_calls = FALSE)
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		update_sprite_height()
		remove_overlay(BODY_LAYER)
		dna?.species?.handle_body(src, block_recursive_calls)
		..()
		if(update_genitals)
			update_genitals()

/mob/living/carbon/human/proc/update_sprite_height()
	var/preset = dna?.features?["character_height"]
	var/list/height = istext(preset) ? GLOB.character_height_presets[preset] : null
	var/height_scale = 1 + (height?["pixels"] || 0) / world.icon_size
	if(height_scale == sprite_height_scale)
		return

	// Масштабируем по локальной оси Y вокруг низа тайла: ширина, поза и опора остаются прежними.
	var/ratio = height_scale / sprite_height_scale
	var/foot_shift = (ratio - 1) * world.icon_size / 2
	var/matrix/pose = matrix(transform)
	pose.c += pose.b * foot_shift
	pose.f += pose.e * foot_shift
	pose.b *= ratio
	pose.e *= ratio
	transform = pose
	sprite_height_scale = height_scale
	update_small_sprite()

/mob/living/carbon/human/set_plane_offset(new_offset)
	. = ..()
	update_genitals()

/mob/living/carbon/human/update_fire()
	..((fire_stacks > 3) ? "Standing" : "Generic_mob_burning")

/mob/living/carbon/human/update_inv_handcuffed()
	var/bound = istype(handcuffed, /obj/item/restraints/handcuffs/armbinder)
	if(arms_bound_behind_back != bound)
		arms_bound_behind_back = bound
		if(dna?.species && !HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
			update_body_parts()
			if(w_uniform)
				update_inv_w_uniform()
			if(w_shirt || w_top)
				update_inv_w_shirt()
			if(wear_suit)
				update_inv_wear_suit()
			if(gloves || bloody_hands)
				update_inv_gloves()
			if(wrists || bloody_hands)
				update_inv_wrists()
	return ..()

/mob/living/carbon/human/proc/get_bound_arms_clothing_mask(existing_mask)
	if(existing_mask)
		return list(existing_mask, "armbinder_sleeves")
	return "armbinder_sleeves"

/* --------------------------------------- */
//For legacy support.
/mob/living/carbon/human/regenerate_icons(block_recursive_calls = FALSE)
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		if(!..())
			icon_render_key = null //invalidate bodyparts cache
			//Все update_inv_* ниже дёргают update_mutant_bodyparts(), и без
			//отсрочки полная перерисовка гоняла handle_mutant_bodyparts восемь
			//раз подряд на одном мобе. Копим заявки и выполняем одну в конце,
			//когда все слои одежды уже на месте.
			defer_mutant_bodyparts_update++
			update_body(TRUE, block_recursive_calls)
			update_hair()
			update_inv_w_uniform(block_recursive_calls)
			// Sandstorm edit
			update_inv_w_underwear(block_recursive_calls)
			update_inv_w_socks(block_recursive_calls)
			update_inv_w_shirt(block_recursive_calls)
			update_inv_ears_extra()
			update_inv_wrists()
			//
			update_inv_wear_id()
			update_inv_gloves()
			update_inv_glasses()
			update_inv_ears()
			update_inv_shoes()
			update_inv_s_store()
			update_inv_wear_mask(block_recursive_calls)
			update_inv_head(block_recursive_calls)
			update_inv_belt()
			update_inv_back()
			update_inv_wear_suit(block_recursive_calls)
			update_inv_pockets()
			update_inv_neck()
			defer_mutant_bodyparts_update--
			if(!defer_mutant_bodyparts_update && pending_mutant_bodyparts_update)
				pending_mutant_bodyparts_update = FALSE
				update_mutant_bodyparts(block_recursive_calls)
			update_transform()
			//mutations
			update_mutations_overlay()
			//damage overlays
			update_damage_overlays()
			update_bandage_overlays()
			//antagonism
			update_antag_overlays()
			//abductor stealth: re-apply disguise after any full icon refresh so it doesn't break over time
			if(istype(wear_suit, /obj/item/clothing/suit/armor/abductor/vest))
				var/obj/item/clothing/suit/armor/abductor/vest/V = wear_suit
				if(V.stealth_active && V.disguise)
					V.ReapplyDisguise()
			update_small_sprite()

/* --------------------------------------- */
//vvvvvv UPDATE_INV PROCS vvvvvv

/mob/living/carbon/human/apply_overlay(cache_index)
	. = ..()
	// ReapplyDisguise() calls update_inv_hands() -> apply_overlay(HANDS_LAYER / HANDS_BEHIND_LAYER); skip here to avoid infinite recursion
	if(cache_index == HANDS_LAYER || cache_index == HANDS_BEHIND_LAYER)
		return
	// Keep abductor stealth disguise when any single overlay updates (e.g. inventory change)
	if(istype(wear_suit, /obj/item/clothing/suit/armor/abductor/vest))
		var/obj/item/clothing/suit/armor/abductor/vest/V = wear_suit
		if(V.stealth_active && V.disguise)
			V.ReapplyDisguise()

/mob/living/carbon/human/update_antag_overlays()
	remove_overlay(ANTAG_LAYER)
	var/datum/antagonist/cult/D = src?.mind?.has_antag_datum(/datum/antagonist/cult) //check for cultism
	if(D && D.cult_team?.cult_ascendent == TRUE)
		var/istate = pick("halo1","halo2","halo3","halo4","halo5","halo6")
		var/mutable_appearance/new_cult_overlay = mutable_appearance('icons/effects/32x64.dmi', istate, -ANTAG_LAYER)
		overlays_standing[ANTAG_LAYER] = new_cult_overlay
	var/datum/antagonist/clockcult/C = src?.mind?.has_antag_datum(/datum/antagonist/clockcult) //check for clockcultism - surely one can't be both cult and clockie, right?
	if(C && !istype(C, /datum/antagonist/clockcult/training))
		var/obj/structure/destructible/clockwork/massive/celestial_gateway/G = GLOB.ark_of_the_clockwork_justiciar
		if(G && G.active && ishuman(src))
			var/mutable_appearance/new_cult_overlay = mutable_appearance('icons/effects/genetics.dmi', "servitude", -MUTATIONS_LAYER)
			overlays_standing[ANTAG_LAYER] = new_cult_overlay
	apply_overlay(ANTAG_LAYER)


/mob/living/carbon/human/update_inv_w_uniform(block_recursive_calls = FALSE)
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		remove_overlay(UNIFORM_LAYER)

		if(client && hud_used)
			var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_ICLOTHING) + 1]
			inv.update_icon()

		if(istype(w_uniform, /obj/item/clothing/under))
			var/obj/item/clothing/under/U = w_uniform
			U.screen_loc = ui_iclothing
			if(client && hud_used && hud_used.hud_shown)
				if(hud_used.inventory_shown)
					client.screen += w_uniform
			update_observer_view(w_uniform,1)

			if(wear_suit && (wear_suit.flags_inv & HIDEJUMPSUIT))
				return


			var/target_overlay = U.icon_state
			if(U.adjusted == ALT_STYLE)
				target_overlay = "[target_overlay]_d"

			var/alt_worn = dna.species.species_worn_icon(dna.species.icon_uniform, target_overlay) || U.mob_overlay_icon || 'icons/mob/clothing/uniform.dmi'
			var/variant_flag = NONE

			if((DIGITIGRADE in dna.species.species_traits) && U.mutantrace_variation & STYLE_DIGITIGRADE && !(U.mutantrace_variation & STYLE_NO_ANTHRO_ICON))
				var/digi_worn = U.anthro_mob_worn_overlay || 'icons/mob/clothing/uniform_digi.dmi'
				// Не оставляем персонажа без формы, если для вещи не нарисован дигиградный спрайт.
				if(icon_exists(digi_worn, target_overlay))
					alt_worn = digi_worn
					variant_flag |= STYLE_DIGITIGRADE

			var/mask
			if(dna.species.mutant_bodyparts["taur"])
				var/datum/sprite_accessory/taur/T = GLOB.taur_list[dna.features["taur"]]
				var/clip_flag = U.mutantrace_variation & T?.hide_legs
				if(clip_flag)
					variant_flag |= clip_flag
					mask = T.alpha_mask_state

			var/mutable_appearance/uniform_overlay

			var/gendered = (dna?.species.sexes && dna.features["body_model"] == FEMALE) ? U.fitted : NO_FEMALE_UNIFORM
			if(arms_bound_behind_back)
				mask = get_bound_arms_clothing_mask(mask)
			uniform_overlay = U.build_worn_icon( UNIFORM_LAYER, alt_worn, FALSE, gendered, target_overlay, variant_flag, FALSE, mask)

			if(OFFSET_UNIFORM in dna.species.offset_features)
				uniform_overlay.pixel_x += dna.species.offset_features[OFFSET_UNIFORM][1]
				uniform_overlay.pixel_y += dna.species.offset_features[OFFSET_UNIFORM][2]
			overlays_standing[UNIFORM_LAYER] = uniform_overlay

			//SPLURT EDIT
			// Оверлеи есть только у части формы из extra.dmi: без спрайта BYOND показывает имя отсутствующего стейта вместо вещи.
			if((has_penis() || has_strapon()) && icon_exists('modular_splurt/icons/mob/clothing/extra.dmi', "[U.icon_state]_penis"))
				uniform_overlay.add_overlay(mutable_appearance('modular_splurt/icons/mob/clothing/extra.dmi', "[U.icon_state]_penis"))
			if(has_breasts() && icon_exists('modular_splurt/icons/mob/clothing/extra.dmi', "[U.icon_state]_breasts"))
				uniform_overlay.add_overlay(mutable_appearance('modular_splurt/icons/mob/clothing/extra.dmi', "[U.icon_state]_breasts"))
			//SPLURT EDIT END

		apply_overlay(UNIFORM_LAYER)
		update_mutant_bodyparts(block_recursive_calls)

// Sandstorm edit
/mob/living/carbon/human/update_inv_w_underwear(block_recursive_calls = FALSE)
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		remove_overlay(UNDERWEAR_LAYER)

		if(client && hud_used)
			var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_UNDERWEAR) + 1]
			inv.update_icon()

		if(istype(w_underwear, /obj/item/clothing/underwear))
			var/obj/item/clothing/underwear/U = w_underwear
			U.screen_loc = ui_boxers
			if(client && hud_used && hud_used.hud_shown && hud_used.extra_shown)
				if(hud_used.inventory_shown)
					client.screen += w_underwear
			update_observer_view(w_underwear,1)

			if(w_uniform && (w_uniform.flags_inv & HIDEUNDERWEAR))
				return

			var/alt_worn = U.mob_overlay_icon || 'modular_sand/icons/mob/clothing/underwear.dmi'
			var/variant_flag = NONE

			if((DIGITIGRADE in dna.species.species_traits) && U.mutantrace_variation & STYLE_DIGITIGRADE && !(U.mutantrace_variation & STYLE_NO_ANTHRO_ICON))
				alt_worn = U.anthro_mob_worn_overlay || 'modular_sand/icons/mob/clothing/underwear_digi.dmi'
				variant_flag |= STYLE_DIGITIGRADE

			var/mask
			if(dna.species.mutant_bodyparts["taur"])
				var/datum/sprite_accessory/taur/T = GLOB.taur_list[dna.features["taur"]]
				var/clip_flag = U.mutantrace_variation & T?.hide_legs
				if(clip_flag)
					variant_flag |= clip_flag
					mask = T.alpha_mask_state

			var/mutable_appearance/underwear_overlay

			var/gendered = (dna?.species.sexes && dna.features["body_model"] == FEMALE) ? U.fitted : NO_FEMALE_UNIFORM
			underwear_overlay = U.build_worn_icon(UNDERWEAR_LAYER, alt_worn, FALSE, gendered, null, variant_flag, FALSE, mask)

			if(OFFSET_UNDERWEAR in dna.species.offset_features)
				underwear_overlay.pixel_x += dna.species.offset_features[OFFSET_UNDERWEAR][1]
				underwear_overlay.pixel_y += dna.species.offset_features[OFFSET_UNDERWEAR][2]
			overlays_standing[UNDERWEAR_LAYER] = underwear_overlay

		apply_overlay(UNDERWEAR_LAYER)
		update_mutant_bodyparts(block_recursive_calls)

/mob/living/carbon/human/update_inv_w_socks(block_recursive_calls = FALSE)
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		remove_overlay(SOCKS_LAYER)

		if(client && hud_used)
			var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_SOCKS) + 1]
			inv.update_icon()

		if(istype(w_socks, /obj/item/clothing/underwear))
			var/obj/item/clothing/underwear/U = w_socks
			U.screen_loc = ui_socks
			if(client && hud_used && hud_used.hud_shown && hud_used.extra_shown)
				if(hud_used.inventory_shown)
					client.screen += w_socks
			update_observer_view(w_socks,1)

			if(w_uniform && (w_uniform.flags_inv & HIDEUNDERWEAR))
				return

			var/alt_worn = U.mob_overlay_icon || 'modular_sand/icons/mob/clothing/underwear.dmi'
			var/variant_flag = NONE

			if((DIGITIGRADE in dna.species.species_traits) && U.mutantrace_variation & STYLE_DIGITIGRADE && !(U.mutantrace_variation & STYLE_NO_ANTHRO_ICON))
				alt_worn = U.anthro_mob_worn_overlay || 'modular_sand/icons/mob/clothing/underwear_digi.dmi'
				variant_flag |= STYLE_DIGITIGRADE
			else if(dna.species.mutant_bodyparts["limbs_id"] in list("moth", "moth_not_greyscale"))
				var/moth_socks = 'modular_bluemoon/icons/mob/clothing/socks_moth.dmi'
				if(icon_exists(moth_socks, U.item_state || U.icon_state))
					alt_worn = moth_socks

			var/mask
			if(dna.species.mutant_bodyparts["taur"])
				var/datum/sprite_accessory/taur/T = GLOB.taur_list[dna.features["taur"]]
				var/clip_flag = U.mutantrace_variation & T?.hide_legs
				if(clip_flag)
					variant_flag |= clip_flag
					mask = T.alpha_mask_state

			var/mutable_appearance/underwear_overlay

			var/gendered = (dna?.species.sexes && dna.features["body_model"] == FEMALE) ? U.fitted : NO_FEMALE_UNIFORM
			underwear_overlay = U.build_worn_icon(SOCKS_LAYER, alt_worn, FALSE, gendered, null, variant_flag, FALSE, mask)

			if(OFFSET_SOCKS in dna.species.offset_features)
				underwear_overlay.pixel_x += dna.species.offset_features[OFFSET_SOCKS][1]
				underwear_overlay.pixel_y += dna.species.offset_features[OFFSET_SOCKS][2]
			overlays_standing[SOCKS_LAYER] = underwear_overlay

		apply_overlay(SOCKS_LAYER)
		update_mutant_bodyparts(block_recursive_calls)

/mob/living/carbon/human/update_inv_w_shirt(block_recursive_calls = FALSE)
	update_shirt_overlay(w_shirt, ITEM_SLOT_SHIRT, SHIRT_LAYER, SHIRT_LAYER, ui_shirt, block_recursive_calls)
	update_inv_w_top(block_recursive_calls)

/mob/living/carbon/human/update_inv_w_top(block_recursive_calls = FALSE)
	var/worn_layer = show_bra_over_clothes() ? EXPOSED_BRA_LAYER : TOP_WORN_LAYER
	update_shirt_overlay(w_top, ITEM_SLOT_TOP, TOP_LAYER, worn_layer, ui_top, block_recursive_calls)

/mob/living/carbon/human/proc/update_shirt_overlay(obj/item/clothing/underwear/shirt, slot, cache_layer, worn_layer, screen_location, block_recursive_calls = FALSE)
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		remove_overlay(cache_layer)

		if(client && hud_used)
			var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(slot) + 1]
			inv?.update_icon()

		if(istype(shirt))
			var/obj/item/clothing/underwear/U = shirt
			U.screen_loc = screen_location
			if(client && hud_used && hud_used.hud_shown && hud_used.extra_shown)
				if(hud_used.inventory_shown)
					client.screen += shirt
			update_observer_view(shirt,1)

			if((w_uniform?.flags_inv & HIDEUNDERWEAR) || (slot == ITEM_SLOT_TOP && (wear_suit?.flags_inv & HIDEUNDERWEAR)))
				return

			var/alt_worn = U.mob_overlay_icon || 'modular_sand/icons/mob/clothing/underwear.dmi'
			var/variant_flag = NONE

			if((DIGITIGRADE in dna.species.species_traits) && U.mutantrace_variation & STYLE_DIGITIGRADE && !(U.mutantrace_variation & STYLE_NO_ANTHRO_ICON))
				alt_worn = U.anthro_mob_worn_overlay || 'modular_sand/icons/mob/clothing/underwear_digi.dmi'
				variant_flag |= STYLE_DIGITIGRADE

			var/mask
			if(dna.species.mutant_bodyparts["taur"])
				var/datum/sprite_accessory/taur/T = GLOB.taur_list[dna.features["taur"]]
				var/clip_flag = U.mutantrace_variation & T?.hide_legs
				if(clip_flag)
					variant_flag |= clip_flag
					mask = T.alpha_mask_state

			var/mutable_appearance/underwear_overlay

			var/gendered = (dna?.species.sexes && dna.features["body_model"] == FEMALE) ? U.fitted : NO_FEMALE_UNIFORM
			if(arms_bound_behind_back)
				mask = get_bound_arms_clothing_mask(mask)
			underwear_overlay = U.build_worn_icon(worn_layer, alt_worn, FALSE, gendered, null, variant_flag, FALSE, mask)

			if(OFFSET_SHIRT in dna.species.offset_features)
				underwear_overlay.pixel_x += dna.species.offset_features[OFFSET_SHIRT][1]
				underwear_overlay.pixel_y += dna.species.offset_features[OFFSET_SHIRT][2]
			overlays_standing[cache_layer] = underwear_overlay

		apply_overlay(cache_layer)
		update_mutant_bodyparts(block_recursive_calls)
//

/mob/living/carbon/human/update_inv_wear_id()
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		remove_overlay(ID_LAYER)

		if(client && hud_used)
			var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_ID) + 1]
			inv.update_icon()

		var/mutable_appearance/id_overlay = overlays_standing[ID_LAYER]

		if(wear_id)
			wear_id.screen_loc = ui_id
			if(client && hud_used && hud_used.hud_shown)
				client.screen += wear_id
			update_observer_view(wear_id)

			//TODO: add an icon file for ID slot stuff, so it's less snowflakey
			id_overlay = wear_id.build_worn_icon(default_layer = ID_LAYER, default_icon_file = 'icons/mob/mob.dmi', override_state = wear_id.item_state)
			if(OFFSET_ID in dna.species.offset_features)
				id_overlay.pixel_x += dna.species.offset_features[OFFSET_ID][1]
				id_overlay.pixel_y += dna.species.offset_features[OFFSET_ID][2]
			overlays_standing[ID_LAYER] = id_overlay
		apply_overlay(ID_LAYER)


/mob/living/carbon/human/update_inv_gloves()
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		remove_overlay(GLOVES_LAYER)

		if(client && hud_used && hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_GLOVES) + 1])
			var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_GLOVES) + 1]
			inv.update_icon()

		if(!arms_bound_behind_back && !gloves && bloody_hands)
			var/mutable_appearance/bloody_overlay = mutable_appearance('icons/effects/blood.dmi', "bloodyhands", -GLOVES_LAYER, color = blood_DNA_to_color(), blend_mode = blood_DNA_to_blend())
			if(get_num_arms(FALSE) < 2)
				if(has_left_hand(FALSE))
					bloody_overlay.icon_state = "bloodyhands_left"
				else if(has_right_hand(FALSE))
					bloody_overlay.icon_state = "bloodyhands_right"

			overlays_standing[GLOVES_LAYER] = bloody_overlay

		var/mutable_appearance/gloves_overlay = overlays_standing[GLOVES_LAYER]
		if(gloves)
			gloves.screen_loc = ui_gloves
			if(client && hud_used && hud_used.hud_shown)
				if(hud_used.inventory_shown)
					client.screen += gloves
			update_observer_view(gloves,1)
			if(arms_bound_behind_back)
				return
			var/species_icon = dna.species.species_worn_icon(dna.species.icon_hands, gloves.item_state || gloves.icon_state)
			var/vox_glove_state // Bluemoon ADD: Only the worn sprite changes; item icons and glove effects stay intact.
			if(isvox(src))
				var/static/list/yellow_vox_gloves = typecacheof(list(
					/obj/item/clothing/gloves/color/yellow,
					/obj/item/clothing/gloves/color/fyellow,
					/obj/item/clothing/gloves/color/red/insulated,
					/obj/item/clothing/gloves/color/latex,
					/obj/item/clothing/gloves/vox/insulated,
				))
				species_icon = 'modular_bluemoon/icons/mob/clothing/vox/gloves.dmi'
				vox_glove_state = is_type_in_typecache(gloves, yellow_vox_gloves) ? "gloves-vox-insulated" : "gloves-vox"
			overlays_standing[GLOVES_LAYER] = gloves.build_worn_icon(default_layer = GLOVES_LAYER, default_icon_file = species_icon || 'icons/mob/clothing/hands.dmi', override_state = vox_glove_state, use_mob_overlay_icon = !species_icon)
			gloves_overlay = overlays_standing[GLOVES_LAYER]
			if(vox_glove_state)
				gloves_overlay.color = null // Keep the yellow/black bracers even when the original gloves are tinted.
			if(OFFSET_GLOVES in dna.species.offset_features)
				gloves_overlay.pixel_x += dna.species.offset_features[OFFSET_GLOVES][1]
				gloves_overlay.pixel_y += dna.species.offset_features[OFFSET_GLOVES][2]
		overlays_standing[GLOVES_LAYER] = gloves_overlay
		apply_overlay(GLOVES_LAYER)

// Sandstorm edit
/mob/living/carbon/human/update_inv_wrists()
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		remove_overlay(WRISTS_LAYER)

		if(client && hud_used && hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_WRISTS) + 1])
			var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_WRISTS) + 1]
			inv.update_icon()

		if(!arms_bound_behind_back && !wrists && bloody_hands)
			var/mutable_appearance/bloody_overlay = mutable_appearance('icons/effects/blood.dmi', "bloodyhands", -WRISTS_LAYER, color = blood_DNA_to_color())
			if(get_num_arms(FALSE) < 2)
				if(has_left_hand(FALSE))
					bloody_overlay.icon_state = "bloodyhands_left"
				else if(has_right_hand(FALSE))
					bloody_overlay.icon_state = "bloodyhands_right"

			overlays_standing[WRISTS_LAYER] = bloody_overlay

		var/mutable_appearance/wrists_overlay = overlays_standing[WRISTS_LAYER]
		if(wrists)
			wrists.screen_loc = ui_wrists
			if(client && hud_used && hud_used.hud_shown && hud_used.extra_shown)
				if(hud_used.inventory_shown)
					client.screen += wrists
			update_observer_view(wrists,1)
			if(arms_bound_behind_back)
				return
			overlays_standing[WRISTS_LAYER] = wrists.build_worn_icon(default_layer = WRISTS_LAYER, default_icon_file = 'modular_sand/icons/mob/clothing/wrists.dmi')
			wrists_overlay = overlays_standing[WRISTS_LAYER]
			if(OFFSET_WRISTS in dna.species.offset_features)
				wrists_overlay.pixel_x += dna.species.offset_features[OFFSET_WRISTS][1]
				wrists_overlay.pixel_y += dna.species.offset_features[OFFSET_WRISTS][2]
		overlays_standing[WRISTS_LAYER] = wrists_overlay
		apply_overlay(WRISTS_LAYER)
//

/mob/living/carbon/human/update_inv_glasses()
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		remove_overlay(GLASSES_LAYER)

		if(!get_bodypart(BODY_ZONE_HEAD)) //decapitated
			return

		if(client && hud_used)
			var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_EYES) + 1]
			inv.update_icon()

		if(glasses)
			glasses.screen_loc = ui_glasses		//...draw the item in the inventory screen
			if(client && hud_used && hud_used.hud_shown)
				if(hud_used.inventory_shown)			//if the inventory is open ...
					client.screen += glasses				//Either way, add the item to the HUD
			update_observer_view(glasses,1)
			if(!(head && (head.flags_inv & HIDEEYES)) && !(wear_mask && (wear_mask.flags_inv & HIDEEYES)))
				var/species_icon = dna.species.species_worn_icon(dna.species.icon_eyes, glasses.icon_state)
				overlays_standing[GLASSES_LAYER] = glasses.build_worn_icon(default_layer = GLASSES_LAYER, default_icon_file = species_icon || 'icons/mob/clothing/eyes.dmi', override_state = glasses.icon_state, use_mob_overlay_icon = !species_icon)
			var/mutable_appearance/glasses_overlay = overlays_standing[GLASSES_LAYER]
			if(glasses_overlay)
				if(OFFSET_GLASSES in dna.species.offset_features)
					glasses_overlay.pixel_x += dna.species.offset_features[OFFSET_GLASSES][1]
					glasses_overlay.pixel_y += dna.species.offset_features[OFFSET_GLASSES][2]
				overlays_standing[GLASSES_LAYER] = glasses_overlay
		apply_overlay(GLASSES_LAYER)

/mob/living/carbon/human/update_inv_ears()
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		remove_overlay(EAR_LEFT_LAYER)

		if(!get_bodypart(BODY_ZONE_HEAD)) //decapitated
			return

		if(client && hud_used)
			var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_EARS_LEFT) + 1]
			inv.update_icon()

		if(ears)
			ears.screen_loc = ui_ears	//move the item to the appropriate screen loc
			if(client && hud_used && hud_used.hud_shown)
				if(hud_used.inventory_shown)			//if the inventory is open
					client.screen += ears					//add it to the client's screen
			update_observer_view(ears,1)
			var/icon_chosen = dna.species.species_worn_icon(dna.species.icon_ears, ears.item_state || ears.icon_state) || 'modular_sand/icons/mob/clothing/ears.dmi'
			overlays_standing[EAR_LEFT_LAYER] = ears.build_worn_icon(default_layer = EAR_LEFT_LAYER, default_icon_file = icon_chosen, use_mob_overlay_icon = FALSE)
			var/mutable_appearance/ears_overlay = overlays_standing[EAR_LEFT_LAYER]
			if(OFFSET_EARS in dna.species.offset_features)
				ears_overlay.pixel_x += dna.species.offset_features[OFFSET_EARS][1]
				ears_overlay.pixel_y += dna.species.offset_features[OFFSET_EARS][2]
			overlays_standing[EAR_LEFT_LAYER] = ears_overlay
		apply_overlay(EAR_LEFT_LAYER)

/mob/living/carbon/human/update_inv_ears_extra()
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		remove_overlay(EAR_RIGHT_LAYER)

		if(!get_bodypart(BODY_ZONE_HEAD)) //decapitated
			return

		if(client && hud_used)
			var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_EARS_RIGHT) + 1]
			inv.update_icon()

		if(ears_extra)
			ears_extra.screen_loc = ui_ears_extra	//move the item to the appropriate screen loc
			if(client && hud_used && hud_used.hud_shown && hud_used.extra_shown)
				if(hud_used.inventory_shown)			//if the inventory is open
					client.screen += ears_extra			//add it to the client's screen
			update_observer_view(ears_extra,1)
			var/icon_chosen = dna.species.species_worn_icon(dna.species.icon_ears, ears_extra.item_state || ears_extra.icon_state) || 'modular_sand/icons/mob/clothing/ears_extra.dmi'
			overlays_standing[EAR_RIGHT_LAYER] = ears_extra.build_worn_icon(default_layer = EAR_RIGHT_LAYER, default_icon_file = icon_chosen, use_mob_overlay_icon = FALSE)
			var/mutable_appearance/ears_overlay = overlays_standing[EAR_RIGHT_LAYER]
			if(OFFSET_EARS in dna.species.offset_features)
				ears_overlay.pixel_x += dna.species.offset_features[OFFSET_EARS][1]
				ears_overlay.pixel_y += dna.species.offset_features[OFFSET_EARS][2]
			overlays_standing[EAR_RIGHT_LAYER] = ears_overlay
		apply_overlay(EAR_RIGHT_LAYER)

/mob/living/carbon/human/update_inv_shoes()
	if(client && hud_used)
		for(var/plane_id in TRUE_PLANE_TO_OFFSETS(GRAVITY_PULSE_PLANE))
			var/atom/movable/screen/plane_master/master = hud_used.get_plane_master(plane_id)
			master?.refresh_backdrop(src)
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		remove_overlay(SHOES_LAYER)

		if(client && hud_used)
			var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_FEET) + 1]
			inv.update_icon()
		if(get_num_legs(FALSE) < 2)
			return

		if(dna.species.mutant_bodyparts["taur"])
			var/datum/sprite_accessory/taur/T = GLOB.taur_list[dna.features["taur"]]
			if(T?.hide_legs) //If only they actually made shoes unwearable. Please don't making cosmetics, guys.
				return

		if(shoes)
			var/obj/item/clothing/shoes/S = shoes
			shoes.screen_loc = ui_shoes					//move the item to the appropriate screen loc
			if(client && hud_used && hud_used.hud_shown)
				if(hud_used.inventory_shown)			//if the inventory is open
					client.screen += shoes					//add it to client's screen
			update_observer_view(shoes,1)

			var/alt_icon = dna.species.species_worn_icon(dna.species.icon_feet, S.icon_state) || S.mob_overlay_icon || 'icons/mob/clothing/feet.dmi'
			var/variation_flag = NONE
			if((DIGITIGRADE in dna.species.species_traits) && S.mutantrace_variation & STYLE_DIGITIGRADE && !(S.mutantrace_variation & STYLE_NO_ANTHRO_ICON))
				alt_icon = S.anthro_mob_worn_overlay || 'icons/mob/clothing/feet_digi.dmi'
				variation_flag |= STYLE_DIGITIGRADE

			overlays_standing[SHOES_LAYER] = shoes.build_worn_icon(SHOES_LAYER, alt_icon, FALSE, NO_FEMALE_UNIFORM, S.icon_state, variation_flag, FALSE)
			var/mutable_appearance/shoes_overlay = overlays_standing[SHOES_LAYER]
			if(OFFSET_SHOES in dna.species.offset_features)
				shoes_overlay.pixel_x += dna.species.offset_features[OFFSET_SHOES][1]
				shoes_overlay.pixel_y += dna.species.offset_features[OFFSET_SHOES][2]
			overlays_standing[SHOES_LAYER] = shoes_overlay
		apply_overlay(SHOES_LAYER)

/mob/living/carbon/human/update_inv_s_store()
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		remove_overlay(SUIT_STORE_LAYER)

		if(client && hud_used)
			var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_SUITSTORE) + 1]
			inv.update_icon()

		if(s_store)
			s_store.screen_loc = ui_sstore1
			if(client && hud_used && hud_used.hud_shown)
				client.screen += s_store
			update_observer_view(s_store)
			var/t_state = s_store.item_state
			if(!t_state)
				t_state = s_store.icon_state

			var/icon_chosen = dna.species.species_worn_icon(dna.species.icon_belt, t_state) || 'icons/mob/clothing/belt_mirror.dmi'

			var/s_store_layer = s_store.get_s_store_overlay_layer(src)
			var/mutable_appearance/s_store_overlay = mutable_appearance(((s_store.mob_overlay_icon) ? s_store.mob_overlay_icon : icon_chosen), t_state, -s_store_layer)
			s_store_overlay = center_image(s_store_overlay, s_store.worn_x_dimension, s_store.worn_y_dimension)
			s_store_overlay.color = s_store.color
			overlays_standing[SUIT_STORE_LAYER] = s_store_overlay
			if(OFFSET_S_STORE in dna.species.offset_features)
				s_store_overlay.pixel_x += dna.species.offset_features[OFFSET_S_STORE][1]
				s_store_overlay.pixel_y += dna.species.offset_features[OFFSET_S_STORE][2]
			overlays_standing[SUIT_STORE_LAYER] = s_store_overlay
		apply_overlay(SUIT_STORE_LAYER)
	if(s_store && s_store.s_store_overlay_layer_follows_dir())
		RegisterSignal(src, COMSIG_ATOM_DIR_AFTER_CHANGE, PROC_REF(on_s_store_dir_changed), override = TRUE)
	else
		UnregisterSignal(src, COMSIG_ATOM_DIR_AFTER_CHANGE)

/mob/living/carbon/human/proc/on_s_store_dir_changed(datum/source)
	SIGNAL_HANDLER
	if(!s_store || !s_store.s_store_overlay_layer_follows_dir())
		UnregisterSignal(src, COMSIG_ATOM_DIR_AFTER_CHANGE)
		return
	var/mutable_appearance/current_overlay = overlays_standing[SUIT_STORE_LAYER]
	if(current_overlay && current_overlay.layer == -s_store.get_s_store_overlay_layer(src))
		return
	update_inv_s_store()

/mob/living/carbon/human/update_inv_head(block_recursive_calls = FALSE)
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		remove_overlay(HEAD_LAYER)

		if(!get_bodypart(BODY_ZONE_HEAD)) //Decapitated
			return

		if(client && hud_used)
			var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_HEAD) + 1]
			inv.update_icon()

		if(head)
			head.screen_loc = ui_head
			if(client && hud_used && hud_used.hud_shown)
				if(hud_used.inventory_shown)
					client.screen += head
			update_observer_view(head,1)
			remove_overlay(HEAD_LAYER)
			var/obj/item/clothing/head/H = head
			var/alt_icon = dna.species.species_worn_icon(dna.species.icon_head, H.icon_state) || H.mob_overlay_icon || 'icons/mob/clothing/head.dmi'
			var/muzzled = FALSE
			var/variation_flag = NONE
			if(dna.species.mutant_bodyparts["mam_snouts"] && dna.features["mam_snouts"] != "None" && dna.features["mam_snouts"] != "Vox")
				muzzled = TRUE
			else if(dna.species.mutant_bodyparts["snout"] && dna.features["snout"] != "None" && dna.features["mam_snouts"] != "Vox")
				muzzled = TRUE
			if(muzzled && H.mutantrace_variation & STYLE_MUZZLE && !(H.mutantrace_variation & STYLE_NO_ANTHRO_ICON))
				var/muzzle_icon = H.anthro_mob_worn_overlay || 'icons/mob/clothing/head_muzzled.dmi'
				// Не оставляем персонажа без головного убора, если для предмета ещё не нарисован спрайт с мордой.
				if(icon_exists(muzzle_icon, H.icon_state))
					alt_icon = muzzle_icon
					variation_flag |= STYLE_MUZZLE

			overlays_standing[HEAD_LAYER] = H.build_worn_icon(HEAD_LAYER, alt_icon, FALSE, NO_FEMALE_UNIFORM, H.icon_state, variation_flag, FALSE)
			var/mutable_appearance/head_overlay = overlays_standing[HEAD_LAYER]

			if(OFFSET_HEAD in dna.species.offset_features)
				head_overlay.pixel_x += dna.species.offset_features[OFFSET_HEAD][1]
				head_overlay.pixel_y += dna.species.offset_features[OFFSET_HEAD][2]
			overlays_standing[HEAD_LAYER] = head_overlay
		apply_overlay(HEAD_LAYER)
		update_mutant_bodyparts(block_recursive_calls)

/mob/living/carbon/human/update_inv_belt()
	if(HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		return

	remove_overlay(BELT_LAYER)

	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_BELT) + 1]
		inv.update_icon()

	if(belt)
		var/obj/item/B = belt

		B.screen_loc = ui_belt
		if(client && hud_used && hud_used.hud_shown)
			client.screen += B
		update_observer_view(B)

		var/worn_state = B.item_state || B.icon_state
		var/worn_icon = dna.species.species_worn_icon(dna.species.icon_belt, worn_state) || B.mob_overlay_icon || 'icons/mob/clothing/belt.dmi'
		var/center = FALSE
		var/dimension_x = world.icon_size // 32
		var/dimension_y = world.icon_size // 32
		var/variation_flag = NONE

		var/datum/sprite_accessory/taur/T
		if(dna.species.mutant_bodyparts["taur"])
			T = GLOB.taur_list[dna.features["taur"]]
		if(HAS_TRAIT(src, TRAIT_NAGA_ANATOMY) && !get_bodypart(BODY_ZONE_L_LEG) && T?.severed_body_state)
			T = null

		if(B.mutantrace_variation)
			if(T?.taur_mode)
				var/init_worn_icon = worn_icon

				variation_flag |= (B.mutantrace_variation & T.taur_mode) || (B.mutantrace_variation & T.alt_taur_mode)

				if(variation_flag & (STYLE_HOOF_TAURIC | STYLE_SNEK_TAURIC | STYLE_PAW_TAURIC))
					worn_icon = 'icons/mob/clothing/belt_taur.dmi'

				if(worn_icon != init_worn_icon)
					if(B.taur_mob_worn_overlay)
						switch(variation_flag)
							if(STYLE_HOOF_TAURIC)
								worn_state += "_hooved"
							if(STYLE_SNEK_TAURIC)
								worn_state += "_naga"
							if(STYLE_PAW_TAURIC)
								worn_state += "_paws"
						worn_icon = B.taur_mob_worn_overlay
					center = T.center
					dimension_x = T.dimension_x
					dimension_y = T.dimension_y

		overlays_standing[BELT_LAYER] = B.build_worn_icon(BELT_LAYER, worn_icon, override_state = worn_state, style_flags = variation_flag, use_mob_overlay_icon = FALSE)

		var/mutable_appearance/belt_overlay = overlays_standing[BELT_LAYER]
		if(OFFSET_BELT in dna.species.offset_features)
			belt_overlay.pixel_x += dna.species.offset_features[OFFSET_BELT][1]
			belt_overlay.pixel_y += dna.species.offset_features[OFFSET_BELT][2]
		if(center)
			belt_overlay = center_image(belt_overlay, dimension_x, dimension_y)
		overlays_standing[BELT_LAYER] = belt_overlay

	apply_overlay(BELT_LAYER)

/mob/living/carbon/human/update_inv_wear_suit(block_recursive_calls = FALSE)
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		remove_overlay(SUIT_LAYER)

		if(client && hud_used)
			var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_OCLOTHING) + 1]
			inv.update_icon()

		if(wear_suit)
			var/obj/item/S = wear_suit
			wear_suit.screen_loc = ui_oclothing
			if(client && hud_used && hud_used.hud_shown)
				if(hud_used.inventory_shown)
					client.screen += wear_suit
			update_observer_view(wear_suit,1)

			var/worn_state = wear_suit.icon_state
			var/worn_icon = dna.species.species_worn_icon(dna.species.icon_suit, worn_state) || wear_suit.mob_overlay_icon || 'icons/mob/clothing/suit.dmi'
			var/obj/item/clothing/suit/suit = astype(S, /obj/item/clothing/suit)
			if(suit?.taur_flags_inv_changed)
				suit.flags_inv |= suit.taur_flags_inv_changed
				suit.taur_flags_inv_changed = NONE
			var/center = FALSE
			var/dimension_x = 32
			var/dimension_y = 32
			var/variation_flag = NONE
			var/datum/sprite_accessory/taur/T
			if(dna.species.mutant_bodyparts["taur"])
				T = GLOB.taur_list[dna.features["taur"]]
			var/missing_naga_tail = HAS_TRAIT(src, TRAIT_NAGA_ANATOMY) && !get_bodypart(BODY_ZONE_L_LEG) && T?.severed_body_state
			if(missing_naga_tail)
				T = null

			if(S.mutantrace_variation)

				var/taur_builded = FALSE

				if(T && suit)
					if(!isemptylist(suit.taur_types_icon_whitelist))
						for(var/special_taur_icon in suit.taur_types_icon_whitelist)
							if(dna.features["taur"] in suit.taur_types_icon_whitelist[special_taur_icon])
								worn_icon = 'modular_bluemoon/icons/mob/clothing/taur_custom_clothing.dmi'
								worn_state += special_taur_icon
								variation_flag = T.taur_mode
								center = !isnull(T) ? T.center : TRUE
								dimension_x = T?.dimension_x || 64
								dimension_y = T?.dimension_y || 32
								suit.flags_inv &= ~(HIDETAUR|HIDETAIL)
								suit.taur_flags_inv_changed |= HIDETAUR|HIDETAIL
								taur_builded = TRUE
								break

				if(!taur_builded)
					if(T?.taur_mode)
						var/init_worn_icon = worn_icon
						variation_flag |= S.mutantrace_variation & T.taur_mode || S.mutantrace_variation & T.alt_taur_mode
						switch(variation_flag)
							if(STYLE_HOOF_TAURIC)
								worn_icon = 'icons/mob/clothing/taur_hooved.dmi'
							if(STYLE_SNEK_TAURIC)
								worn_icon = 'icons/mob/clothing/taur_naga.dmi'
							if(STYLE_PAW_TAURIC)
								worn_icon = 'icons/mob/clothing/taur_canine.dmi'
						if(worn_icon != init_worn_icon) //worn icon sprite was changed, taur offsets will have to be applied.
							if(S.taur_mob_worn_overlay) //not going to make several new variables for all taur types. Nope.
								var/static/list/icon_to_state = list('icons/mob/clothing/taur_hooved.dmi' = "_hooved", 'icons/mob/clothing/taur_naga.dmi' = "_naga", 'icons/mob/clothing/taur_canine.dmi' = "_paws")
								worn_state += icon_to_state[worn_icon]
								worn_icon = S.taur_mob_worn_overlay
							center = T.center
							dimension_x = T.dimension_x
							dimension_y = T.dimension_y

					else if((DIGITIGRADE in dna.species.species_traits) && S.mutantrace_variation & STYLE_DIGITIGRADE && !(S.mutantrace_variation & STYLE_NO_ANTHRO_ICON)) //not a taur, but digitigrade legs.
						worn_icon = S.anthro_mob_worn_overlay || 'icons/mob/clothing/suit_digi.dmi'
						variation_flag |= STYLE_DIGITIGRADE

			var/sleeve_mask = missing_naga_tail ? "taur_mask_naga" : null
			if(arms_bound_behind_back)
				sleeve_mask = get_bound_arms_clothing_mask(sleeve_mask)
			var/mutable_appearance/suit_overlay = S.build_worn_icon(SUIT_LAYER, worn_icon, FALSE, NO_FEMALE_UNIFORM, worn_state, variation_flag, FALSE, sleeve_mask)
			if(center)
				suit_overlay = center_image(suit_overlay, dimension_x, dimension_y)
			// Обрезаем повреждения по костюму до наложения на тело тавра.
			if((variation_flag & STYLE_ALL_TAURIC) && suit?.damaged_clothes)
				suit_overlay.appearance_flags |= KEEP_TOGETHER
			if(OFFSET_SUIT in dna.species.offset_features)
				suit_overlay.pixel_x += dna.species.offset_features[OFFSET_SUIT][1]
				suit_overlay.pixel_y += dna.species.offset_features[OFFSET_SUIT][2]
			overlays_standing[SUIT_LAYER] = suit_overlay
		update_hair()
		update_mutant_bodyparts(block_recursive_calls)

		apply_overlay(SUIT_LAYER)

/mob/living/carbon/human/update_inv_pockets()
	if(client && hud_used)
		var/atom/movable/screen/inventory/inv

		inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_LPOCKET) + 1]
		inv.update_icon()

		inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_RPOCKET) + 1]
		inv.update_icon()

		if(l_store)
			l_store.screen_loc = ui_storage1
			if(hud_used.hud_shown)
				client.screen += l_store
			update_observer_view(l_store)

		if(r_store)
			r_store.screen_loc = ui_storage2
			if(hud_used.hud_shown)
				client.screen += r_store
			update_observer_view(r_store)


/mob/living/carbon/human/update_inv_wear_mask(block_recursive_calls = FALSE)
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		remove_overlay(FACEMASK_LAYER)

		if(!get_bodypart(BODY_ZONE_HEAD)) //Decapitated
			return

		if(client && hud_used)
			var/atom/movable/screen/inventory/inv = hud_used.inv_slots[TOBITSHIFT(ITEM_SLOT_MASK) + 1]
			inv.update_icon()

		if(wear_mask)
			wear_mask.screen_loc = ui_mask
			if(client && hud_used && hud_used.hud_shown)
				if(hud_used.inventory_shown)
					client.screen += wear_mask
			update_observer_view(wear_mask,1)
			var/obj/item/clothing/mask/M = wear_mask
			remove_overlay(FACEMASK_LAYER)
			var/alt_icon = dna.species.species_worn_icon(dna.species.icon_mask, M.icon_state) || M.mob_overlay_icon || 'icons/mob/clothing/mask.dmi'
			var/muzzled = FALSE
			var/variation_flag = NONE
			if(head && (head.flags_inv & HIDEMASK))
				return
			if(dna.species.mutant_bodyparts["mam_snouts"] && dna.features["mam_snouts"] != "None" && dna.features["mam_snouts"] != "Vox")
				muzzled = TRUE
			else if(dna.species.mutant_bodyparts["snout"] && dna.features["snout"] != "None" && dna.features["mam_snouts"] != "Vox")
				muzzled = TRUE
			if(muzzled && M.mutantrace_variation & STYLE_MUZZLE && !(M.mutantrace_variation & STYLE_NO_ANTHRO_ICON))
				var/muzzle_icon = M.anthro_mob_worn_overlay || 'icons/mob/clothing/mask_muzzled.dmi'
				// Не оставляем персонажа без маски, если для предмета ещё не нарисован спрайт с мордой.
				if(icon_exists(muzzle_icon, M.icon_state))
					alt_icon = muzzle_icon
					variation_flag |= STYLE_MUZZLE

			var/mutable_appearance/mask_overlay = M.build_worn_icon(FACEMASK_LAYER, alt_icon, FALSE, NO_FEMALE_UNIFORM, wear_mask.icon_state, variation_flag, FALSE)

			if(OFFSET_FACEMASK in dna.species.offset_features)
				mask_overlay.pixel_x += dna.species.offset_features[OFFSET_FACEMASK][1]
				mask_overlay.pixel_y += dna.species.offset_features[OFFSET_FACEMASK][2]
			overlays_standing[FACEMASK_LAYER] = mask_overlay
			apply_overlay(FACEMASK_LAYER)
		update_mutant_bodyparts(block_recursive_calls) //e.g. upgate needed because mask now hides lizard snout

/mob/living/carbon/human/update_inv_back()
	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		..()
		var/mutable_appearance/back_overlay = overlays_standing[BACK_LAYER]
		if(back_overlay)
			remove_overlay(BACK_LAYER)
			if(OFFSET_BACK in dna.species.offset_features)
				back_overlay.pixel_x += dna.species.offset_features[OFFSET_BACK][1]
				back_overlay.pixel_y += dna.species.offset_features[OFFSET_BACK][2]
				overlays_standing[BACK_LAYER] = back_overlay
			apply_overlay(BACK_LAYER)

/proc/wear_alpha_masked_version(state, icon, layer, female, alpha_mask)
	var/mask = "-[alpha_mask]"
	if(islist(alpha_mask))
		mask = "-"
		for(var/t in alpha_mask)
			mask += t
	var/index = "[state]-[icon]-[female][mask]"
	. = GLOB.alpha_masked_worn_icons[index]
	if(!.) 	//Create standing/laying icons if they don't exist
		. = generate_alpha_masked_clothing(index,state,icon,female,alpha_mask)
	return mutable_appearance(., layer = -layer)

/mob/living/carbon/human/proc/get_overlays_copy(list/unwantedLayers)
	var/list/out = new
	for(var/i in 1 to TOTAL_LAYERS)
		if(overlays_standing[i])
			if(i in unwantedLayers)
				continue
			out += overlays_standing[i]
	return out

//human HUD updates for items in our inventory

//update whether our neck item appears on our hud.
/mob/living/carbon/human/update_hud_neck(obj/item/I)
	I.screen_loc = ui_neck
	if(client && hud_used && hud_used.hud_shown)
		if(hud_used.inventory_shown)
			client.screen += I
	update_observer_view(I,1)

//update whether our back item appears on our hud.
/mob/living/carbon/human/update_hud_back(obj/item/I)
	I.screen_loc = ui_back
	if(client && hud_used && hud_used.hud_shown)
		client.screen += I
	update_observer_view(I)




/*
Does everything in relation to building the /mutable_appearance used in the mob's overlays list
covers:
 inhands and any other form of worn item
 centering large appearances
 layering appearances on custom layers
 building appearances from custom icon files

By Remie Richards (yes I'm taking credit because this just removed 90% of the copypaste in update_icons())

override_state: A string to use as the state, otherwise item_state or icon_state will be used.

default_layer: The layer to draw this on if no other layer is specified

default_icon_file: The icon file to draw states from if no other icon file is specified

isinhands: If true then mob_overlay_icon is skipped so that default_icon_file is used,
in this situation default_icon_file is expected to match either the lefthand_ or righthand_ file var

femalueuniform: A value matching a uniform item's fitted var, if this is anything but NO_FEMALE_UNIFORM, we
generate/load female uniform sprites matching all previously decided variables

style_flags: mutant race appearance flags, mostly used for worn_overlays()

alpha_mask: a text string or list of text, the actual icons are stored in a global list and associated with said text string(s).

use_mob_overlay_icon: if FALSE, it will always use the default_icon_file even if mob_overlay_icon is present.

*/
/obj/item/proc/build_worn_icon(default_layer = 0, default_icon_file = null, isinhands = FALSE, femaleuniform = NO_FEMALE_UNIFORM, override_state, style_flags = NONE, use_mob_overlay_icon = TRUE, alpha_mask)

	var/t_state
	t_state = override_state || item_state || icon_state

	//Find a valid icon file from variables+arguments
	var/file2use
	if(!isinhands && mob_overlay_icon && use_mob_overlay_icon)
		file2use = mob_overlay_icon
	if(!file2use)
		file2use = default_icon_file

	//Find a valid layer from variables+arguments
	var/layer2use
	if(alternate_worn_layer)
		layer2use = alternate_worn_layer
	if(!layer2use)
		layer2use = default_layer

	var/mutable_appearance/standing
	if(femaleuniform || alpha_mask)
		standing = wear_alpha_masked_version(t_state, file2use, layer2use, femaleuniform, alpha_mask)
	if(!standing)
		standing = mutable_appearance(file2use, t_state, -layer2use)
	if(!standing)
		return
	if(isinhands && t_state && file2use && !icon_exists(file2use, t_state))
		var/icon/held_sprite = generated_inhand_icon(t_state, file2use == righthand_file)
		if(held_sprite)
			standing.icon = held_sprite

	//Get the overlays for this item when it's being worn
	//eg: ammo counters, primed grenade flashes, etc.
	var/list/worn_overlays = worn_overlays(isinhands, file2use, t_state, style_flags)
	if(worn_overlays && worn_overlays.len)
		standing.overlays.Add(worn_overlays)

	standing = center_image(standing, isinhands ? inhand_x_dimension : worn_x_dimension, isinhands ? inhand_y_dimension : worn_y_dimension)
	if(!standing)
		return

	//Handle held offsets
	var/mob/M = loc
	if(istype(M))
		var/list/L = get_held_offsets()
		if(L)
			standing.pixel_x += L["x"] //+= because of center()ing
			standing.pixel_y += L["y"]

	standing.alpha = alpha
	standing.color = color

	return standing

#define INHAND_ICON_CACHE_MAX 512

/obj/item/proc/generated_inhand_icon(state, right_hand)
	var/static/list/cache = list()
	var/atlas = 'icons/mob/inhands/miniatures.dmi'
	var/key = "[lefthand_file]|[state]"
	if(!icon_exists(atlas, key))
		return
	var/cache_key = "[key]|[right_hand]"
	var/icon/result = cache[cache_key]
	if(result)
		return result
	var/icon/miniature = icon(atlas, key, SOUTH, 1)
	result = new /icon()
	for(var/facing in GLOB.cardinals)
		var/icon/pose = new /icon(miniature)
		// Координаты от нижнего левого угла, начиная с 1. Хват миниатюры — (6, 8).
		var/grip_x
		switch(facing)
			if(SOUTH)
				grip_x = 23
			if(NORTH)
				grip_x = 9
			if(EAST)
				grip_x = 21
			if(WEST)
				grip_x = 18
		var/flip = facing == NORTH || facing == WEST
		if(flip)
			pose.Flip(EAST)
		var/left = (flip ? 7 : 6) - grip_x + 1
		// Большой палец дальней руки на пиксель выше, чем у ближней.
		var/bottom = facing == EAST ? -3 : -2
		pose.Crop(left, bottom, left + 31, bottom + 31)
		if(facing == EAST)
			pose.DrawBox(null, 1, 1, 20, 32)
		else
			pose.DrawBox(null, grip_x - 1, 12, grip_x, 13)
		var/output_dir = facing
		if(right_hand)
			pose.Flip(EAST)
			if(facing == EAST || facing == WEST)
				output_dir = turn(facing, 180)
			else
				pose.Shift(WEST, 1)
		result.Insert(pose, icon_state = state, dir = output_dir)
	if(length(cache) >= INHAND_ICON_CACHE_MAX)
		cache.Cut(1, (INHAND_ICON_CACHE_MAX / 4) + 1)
	cache[cache_key] = result
	return result
#undef INHAND_ICON_CACHE_MAX

/obj/item/proc/get_held_offsets()
	var/list/L
	if(ismob(loc))
		var/mob/M = loc
		L = M.get_item_offsets_for_index(M.get_held_index_of_item(src))
	return L


//Can't think of a better way to do this, sadly
/mob/proc/get_item_offsets_for_index(i)
	switch(i)
		if(3) //odd = left hands
			return list("x" = 0, "y" = 16)
		if(4) //even = right hands
			return list("x" = 0, "y" = 16)
		else //No offsets or Unwritten number of hands
			return list("x" = 0, "y" = 0)



//produces a key based on the human's limbs
/mob/living/carbon/human/generate_icon_render_key(plane_offset = LIMB_PLANE_OFFSET(src))
	. = "[dna.species.mutant_bodyparts["limbs_id"]]"
	if(isjellyperson(src))
		// Ключ проверяется до update_limb(), поэтому учитываем и новый выбор в ДНК.
		. += "-slime-transparency=[sanitize_slime_transparency(dna.features["slime_transparency"])]"
	if(dna.species.override_bp_icon)
		. += "-override-[dna.species.id]"
	if(isvox(src)) // Bluemoon ADD: Invalidate the cached limbs when the selected model changes.
		var/vox_model = resolve_vox_body_model(dna.features["vox_body_model"])
		if(vox_model != "BlueMoon")
			. += "-vox-model=[vox_model]"
		if(can_dye_vox_body(dna.species, vox_model))
			var/vox_dye = get_vox_body_dye(dna.features) // Bluemoon ADD
			if(vox_dye)
				. += "-vox-dye=[vox_dye]"
			if(can_dye_vox_limbs(dna.species, vox_model))
				var/vox_limb_dye = get_vox_limb_dye(dna.features)
				if(vox_limb_dye)
					. += "-vox-limb-dye=[vox_limb_dye]"
	if(arms_bound_behind_back)
		. += "-arms-bound"
	if(plane_offset)
		. += "-floor[plane_offset]"
	. += "[dna.features["color_scheme"]]"

	if(dna.check_mutation(HULK))
		. += "-coloured-hulk"
	else if(dna.species.use_skintones)
		. += "-coloured-[skin_tone]"
	else if(dna.species.fixed_mut_color)
		. += "-coloured-[dna.species.fixed_mut_color]"
	else if(dna.features["mcolor"])
		. += "-coloured-[dna.features["mcolor"]]-[dna.features["mcolor2"]]-[dna.features["mcolor3"]]"
	else
		. += "-not_coloured"

	. += "-[dna.features["body_model"]]"
	var/painted_markings = appearance_paint_marking_hashes(dna.features["mam_body_markings"])
	if(painted_markings)
		. += "-painted-markings=[painted_markings]"

	var/is_taur = FALSE
	if(dna.species.mutant_bodyparts["taur"])
		var/datum/sprite_accessory/taur/T = GLOB.taur_list[dna.features["taur"]]
		if(T?.hide_legs)
			is_taur = TRUE

	var/static/list/leg_day = typecacheof(list(/obj/item/bodypart/r_leg, /obj/item/bodypart/l_leg))
	for(var/X in bodyparts)
		var/obj/item/bodypart/BP = X
		if(is_taur && leg_day[BP.type])
			continue

		. += "-[BP.body_zone]"
		if(!isnull(BP.slime_alpha))
			. += "-slime-alpha=[BP.slime_alpha]"
		if(BP.is_organic_limb(FALSE))
			. += "-organic"
		else
			. += "-robotic"
		if(BP.use_digitigrade)
			. += "-digitigrade[BP.use_digitigrade]"
			if(BP.digitigrade_type)
				. += "-[BP.digitigrade_type]"
		if(BP.dmg_overlay_type)
			. += "-[BP.dmg_overlay_type]"
		if(BP.species_id == "vox" && BP.original_owner && !IS_WEAKREF_OF(src, BP.original_owner)) // Bluemoon ADD: Grafted limbs keep their actual art.
			. += "-foreign-vox=[BP.base_bp_icon]-[BP.vox_body_dye]" // Bluemoon EDIT
		if(BP.body_markings_list?.len)
			. += "-[BP.body_markings_render_key()]"
		// Импланты рисуются на конечности: без них тело с трубкой и без неё делили одну запись кэша
		for(var/datum/bodypart_overlay/overlay as anything in BP.bodypart_overlays)
			for(var/extra_key in overlay.icon_render_key(BP))
				. += "-[overlay.type]-[extra_key]"
		if(BP.icon)
			. += "-[BP.icon]"
		else
			. += "-no_marking"

	if(HAS_TRAIT(src, TRAIT_HUSK))
		. += "-husk"

	if(dna?.features)
		. += "-allow_emissives=[dna.features["allow_emissives"]]"
		. += "-emissive_parts=[safe_json_encode(dna.features["emissive_parts"])]"

/mob/living/carbon/human/load_limb_from_cache()
	..()
	update_hair()

/mob/living/carbon/human/proc/update_observer_view(obj/item/I, inventory)
	if(observers && observers.len)
		for(var/M in observers)
			var/mob/dead/observe = M
			if(observe.client && observe.client.eye == src)
				if(observe.hud_used)
					if(inventory && !observe.hud_used.inventory_shown)
						continue
					observe.client.screen += I
			else
				observers -= observe
				if(!observers.len)
					observers = null
					break

// Only renders the head of the human
/mob/living/carbon/human/proc/update_body_parts_head_only()
	if(!dna)
		return

	if(!dna.species)
		return

	if(!HAS_TRAIT(src, TRAIT_HUMAN_NO_RENDER))
		return

	var/obj/item/bodypart/HD = get_bodypart("head")
	if(!istype(HD))
		return

	HD.update_limb()

	add_overlay(HD.get_limb_icon())
	update_damage_overlays()

	if(HD && !(HAS_TRAIT(src, TRAIT_HUSK)))
		// lipstick
		if(lip_style && (LIPS in dna.species.species_traits))
			var/mutable_appearance/lip_overlay = mutable_appearance('icons/mob/lips.dmi', "lips_[lip_style]", -BODY_LAYER)
			lip_overlay.color = lip_color
			if(OFFSET_LIPS in dna.species.offset_features)
				lip_overlay.pixel_x += dna.species.offset_features[OFFSET_LIPS][1]
				lip_overlay.pixel_y += dna.species.offset_features[OFFSET_LIPS][2]
			add_overlay(lip_overlay)

		// eyes
		if(!(NOEYES in dna.species.species_traits))
			var/has_eyes = getorganslot(ORGAN_SLOT_EYES)
			if(!has_eyes && !HAS_TRAIT(src, TRAIT_DULLAHAN))
				add_overlay(mutable_appearance('icons/mob/eyes.dmi', "eyes_missing", -BODY_LAYER))
			else
				var/left_state = DEFAULT_LEFT_EYE_STATE
				var/right_state = DEFAULT_RIGHT_EYE_STATE
				if(dna.species)
					var/eye_type = dna.species.eye_type
					if(GLOB.eye_types[eye_type])
						left_state = eye_type + "_left_eye"
						right_state = eye_type + "_right_eye"
				var/mutable_appearance/left_eye = mutable_appearance('icons/mob/eyes.dmi', left_state, -BODY_LAYER)
				var/mutable_appearance/right_eye = mutable_appearance('icons/mob/eyes.dmi', right_state, -BODY_LAYER)
				left_eye.category = "HEAD"
				right_eye.category = "HEAD"
				if((EYECOLOR in dna.species.species_traits) && has_eyes)
					left_eye.color = "#" + left_eye_color
					right_eye.color = "#" + right_eye_color
				if(OFFSET_EYES in dna.species.offset_features)
					left_eye.pixel_x += dna.species.offset_features[OFFSET_EYES][1]
					left_eye.pixel_y += dna.species.offset_features[OFFSET_EYES][2]
					right_eye.pixel_x += dna.species.offset_features[OFFSET_EYES][1]
					right_eye.pixel_y += dna.species.offset_features[OFFSET_EYES][2]
				add_overlay(left_eye)
				add_overlay(right_eye)


	dna.species.handle_hair(src)

	update_inv_head()
	update_inv_wear_mask()
