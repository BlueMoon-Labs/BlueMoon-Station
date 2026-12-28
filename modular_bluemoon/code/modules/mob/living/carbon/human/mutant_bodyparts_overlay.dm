GLOBAL_LIST_INIT(mutant_overlays_cache, list())
GLOBAL_LIST_INIT(body_hardlight_layers, list(BODY_ZONE_HEAD, BODY_ZONE_CHEST, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))

#define MUTANT_OVERLAY_CACHE_MAX 1024
#define MUTANT_OVERLAY_CACHE_EVICT (MUTANT_OVERLAY_CACHE_MAX / 4)

//overlay_params ключи
#define OVERLAYS_LAYER_NAME_KEY_INDEX 1
#define OVERLAYS_EFFECT_DATUM_INDEX 3

#define SNOUT_APPEARANCE "snout"
#define TAIL_APPEARANCE "tail"
#define EARS_APPEARANCE "ears"
#define INSECT_WINGS_APPEARANCE "insect_wings"
#define DECO_WINGS_APPEARANCE "deco_wings"
#define TAUR_APPEARANCE "taur"
#define INSECT_FLUFF_APPEARANCE "insect_fluff"
#define HORNS_APPEARANCE "horns"
#define HAIR_APPEARANCE "hair"

#define PENIS_APPEARANCE "penis"
#define TESTICLES_APPEARANCE "testicles"
#define VAGINA_APPEARANCE "vagina"
#define BREASTS_APPEARANCE "breasts"
#define BUTT_APPEARANCE "butt"
#define BELLY_APPEARANCE "belly"

GLOBAL_LIST_INIT(mutant_overlay_layers, list(
	SNOUT_APPEARANCE,
	TAIL_APPEARANCE,
	EARS_APPEARANCE,
	INSECT_WINGS_APPEARANCE,
	INSECT_FLUFF_APPEARANCE,
	TAUR_APPEARANCE,
	HORNS_APPEARANCE,
	HAIR_APPEARANCE,
))

GLOBAL_LIST_INIT(mutant_overlay_genital_layers, list(
	BREASTS_APPEARANCE,
	VAGINA_APPEARANCE,
	TESTICLES_APPEARANCE,
	PENIS_APPEARANCE,
	BUTT_APPEARANCE,
	BELLY_APPEARANCE,
))

//К сожалению, некоторые части тела не просвечивают через одежду, даже если они видны по is_not_visible
//приходится искусственно выявлять их и повышать layer вручную.
GLOBAL_LIST_INIT(mutant_overlay_layer_bumps, list(
	BREASTS_APPEARANCE = 100,
	VAGINA_APPEARANCE = 100,
	TESTICLES_APPEARANCE = 100,
	PENIS_APPEARANCE = 100,
	BUTT_APPEARANCE = 100,
	BELLY_APPEARANCE = 100,
	SNOUT_APPEARANCE = 40,
))

//-----MARK: M_APPERANCE
/mutable_appearance
	var/color_tone
	var/datum/overlay_effect/used_effect_datum
	var/hardlight_icon
	var/hardlight_state

//Этот прок важен для пересоздания точно такого же оверлея
//Он сохраняет наложенный эффект,цвет и т.д.
/mutable_appearance/proc/copy_special_MA_params(layer, effect_datum)
	var/list/params = list()
	params += isnull(layer) ? src.name : layer
	params += isnull(effect_datum) ? used_effect_datum : effect_datum
	return params

//-----MARK: CACHE
/mob/living/carbon/human/proc/clear_old_cache_if_it_need()
	if(GLOB.mutant_overlays_cache.len > MUTANT_OVERLAY_CACHE_MAX)
		GLOB.mutant_overlays_cache.Cut(1, MUTANT_OVERLAY_CACHE_EVICT + 1)

/mob/living/carbon/human/proc/generate_accessory_cache_key(mutable_appearance/accessory_overlay, datum/overlay_effect/effect_datum)
	// У слоёв из редактора одинаковое текстовое имя и пустой icon_state.
	return "\ref[accessory_overlay.icon]|[accessory_overlay.icon_state]|[effect_datum.type]|[effect_datum.color]|[effect_datum.need_use_color]"

//---MARK: HUMAN PROCS
/mob/living/carbon/human
	var/list/mutant_part_appearances = list() //Хранит списки по ключам слоя. tail = list(tail_FRONT, tail_ADJ). Содержимое это mutable_apperance
	var/list/layers_for_apply_effect = list()
	var/list/rig_bodypart_effect_layers = list()
	var/datum/overlay_effect/rig_hardlight_source

//По сути, просто берёт иконку, красит её в цвет, в половину меняет прозрачность и накладывает эффект через блэнд.
//Правит иконку на месте, поэтому кормить его можно только свежесозданной.
/mob/living/carbon/human/proc/get_overlayed_icon(icon/A, datum/overlay_effect/effect_datum)
	var/icon/flat_icon = A
	if(effect_datum.need_use_color)
		flat_icon.ColorTone(effect_datum.color)
	if(effect_datum.icon) //Может накладывать любой эффект по форме спрайта
		var/icon/alpha_mask = effect_datum.pre_build_icon
		var/icon/M = new(alpha_mask)
		// Не сжимаем маску: Scale() из PR #4605 обрезает проекции.
		// Сохраняем исходную текстуру и анимацию; повторяем маску только для крупных спрайтов.
		var/source_width = flat_icon.Width()
		var/source_height = flat_icon.Height()
		var/mask_width = M.Width()
		var/mask_height = M.Height()
		if(mask_width > 0 && mask_height > 0 && (source_width > mask_width || source_height > mask_height))
			var/icon/tile = new(M)
			M.Crop(1, 1, source_width, source_height)
			for(var/x = 1, x <= source_width, x += mask_width)
				for(var/y = 1, y <= source_height, y += mask_height)
					if(x == 1 && y == 1)
						continue
					// OR сохраняет пиксели уже заполненных участков.
					M.Blend(tile, ICON_OR, x, y)
		flat_icon.Blend(M, ICON_ADD)
	return flat_icon

/mob/living/carbon/human/proc/use_effect_by_params(mutable_appearance/accessory_overlay, list/overlay_params, target_index)
	var/datum/overlay_effect/effect_datum = overlay_params[OVERLAYS_EFFECT_DATUM_INDEX]
	var/layer_name = overlay_params[OVERLAYS_LAYER_NAME_KEY_INDEX]
	var/cache_list_key = generate_accessory_cache_key(accessory_overlay, effect_datum)
	var/list/cached = GLOB.mutant_overlays_cache[cache_list_key]
	var/icon/template
	if(cached && cached[1] == accessory_overlay.icon)
		template = cached[2]
	else
		template = fcopy_rsc(get_overlayed_icon(icon(accessory_overlay.icon, accessory_overlay.icon_state), effect_datum))
		// Держим исходный ресурс до вытеснения записи, чтобы BYOND не переиспользовал его ссылку.
		GLOB.mutant_overlays_cache[cache_list_key] = list(accessory_overlay.icon, template)
		clear_old_cache_if_it_need()

	var/MA_layer = accessory_overlay.layer
	var/layer_bump = GLOB.mutant_overlay_layer_bumps[layer_name]
	if(layer_bump)
		MA_layer += layer_bump

	var/mutable_appearance/overlay_MA = mutable_appearance(icon = template, layer = MA_layer, plane = accessory_overlay.plane, alpha = LIGHTING_PLANE_ALPHA_VISIBLE, appearance_flags = accessory_overlay.appearance_flags, color = effect_datum.color, pixel_x = accessory_overlay.pixel_x, pixel_y = accessory_overlay.pixel_y, blend_mode=BLEND_OVERLAY)
	// Локальная геометрия принадлежит части тела; рост и поза наследуются от моба.
	overlay_MA.transform = accessory_overlay.transform
	overlay_MA.pixel_w = accessory_overlay.pixel_w
	overlay_MA.pixel_z = accessory_overlay.pixel_z
	overlay_MA.dir = accessory_overlay.dir
	overlay_MA.name = "[layer_name]_[accessory_overlay.icon_state]"
	overlay_MA.hardlight_icon = accessory_overlay.icon
	overlay_MA.hardlight_state = accessory_overlay.icon_state
	overlay_MA.used_effect_datum = effect_datum

	if(isnull(target_index))
		target_index = (layer_name in GLOB.mutant_overlay_genital_layers) ? GENITAL_EFFECT_LAYER : BODYPART_EFFECT_LAYER
	return add_new_overlay_effect_in_standing(target_index, overlay_MA)

//MARK: Обновление и применение
/datum/species/proc/update_overlay_by_key(key, mob/living/carbon/human/H, mutable_appearance/accessory_overlay)
	var/list/overlay_params = H.get_bodypart_effect_params(key)
	if(!overlay_params)
		return FALSE
	accessory_overlay = H.use_effect_by_params(accessory_overlay, overlay_params)

//Обновляем только те проходы, которых коснулась правка. null = оба.
/mob/living/carbon/human/proc/update_overlayed_parts(list/changed_layers)
	if((!changed_layers || (TAIL_APPEARANCE in changed_layers)) && wear_suit?.tail_state && dna?.features["hardsuit_with_tail"])
		// Хвост костюма входит в слой одежды. Его обновление также пересобирает волосы и мутантные части.
		update_inv_wear_suit()
	else
		if(!changed_layers || (HAIR_APPEARANCE in changed_layers))
			update_hair()
		else if(has_common_layer(changed_layers, GLOB.body_hardlight_layers))
			update_body_hardlight()
		if(!changed_layers || has_common_layer(changed_layers, GLOB.mutant_overlay_layers) || has_common_layer(changed_layers, list("ipc_antenna", "xenodorsal", "spines", "deco_wings")))
			update_mutant_bodyparts()
	if(!changed_layers || has_common_layer(changed_layers, GLOB.mutant_overlay_genital_layers))
		update_genitals()

/mob/living/carbon/human/update_body_parts()
	var/old_render_key = icon_render_key
	. = ..()
	update_body_hardlight()
	// Замена ног и сжатие диги одеждой меняют вырезы, даже если размер органа прежний.
	if(old_render_key != icon_render_key && getorganslot(ORGAN_SLOT_TESTICLES))
		update_genitals()

/mob/living/carbon/human/proc/update_body_hardlight()
	if(!length(overlays_standing[BODY_HARDLIGHT_LAYER]) && !get_bodypart_effect_params(HAIR_APPEARANCE) && !has_common_layer(layers_for_apply_effect, GLOB.body_hardlight_layers) && !has_common_layer(rig_bodypart_effect_layers, GLOB.body_hardlight_layers))
		return
	remove_overlay(BODY_HARDLIGHT_LAYER)
	var/datum/sprite_accessory/taur/taur = dna?.species?.mutant_bodyparts["taur"] ? GLOB.taur_list[dna.features["taur"]] : null
	for(var/obj/item/bodypart/part as anything in bodyparts)
		if(arms_bound_behind_back && (part.body_part & ARMS))
			continue
		// У наги/тавра ноги скрыты базовым рендером; не проецируем их поверх хвоста.
		if(taur?.hide_legs && (part.body_zone == BODY_ZONE_L_LEG || part.body_zone == BODY_ZONE_R_LEG))
			continue
		var/list/params = get_bodypart_effect_params(part.body_zone)
		if(!params)
			continue
		// В списке могут быть пустые слои от get_bodypart_overlay_images().
		for(var/image/limb_icon in part.get_limb_icon())
			if(!limb_icon.icon)
				continue
			var/mutable_appearance/base = new
			base.appearance = limb_icon.appearance
			base.layer = -BODYPART_EFFECT_LAYER
			use_effect_by_params(base, params, BODY_HARDLIGHT_LAYER)
	add_hair_hardlight()
	apply_overlay(BODY_HARDLIGHT_LAYER)

/mob/living/carbon/human/proc/get_hardlight_hair_overlays()
	return dna?.species?.get_hair_overlays(src, hardlight_projection = TRUE)

/mob/living/carbon/human/proc/add_hair_hardlight()
	var/list/params = get_bodypart_effect_params(HAIR_APPEARANCE)
	if(!params)
		return
	for(var/mutable_appearance/hair as anything in get_hardlight_hair_overlays())
		if(!hair.icon || !hair.alpha)
			continue
		var/mutable_appearance/base = new /mutable_appearance(hair)
		base.layer = -BODYPART_EFFECT_LAYER
		var/mutable_appearance/projection = use_effect_by_params(base, params, BODY_HARDLIGHT_LAYER)
		projection.alpha = hair.alpha

/mob/living/carbon/human/proc/has_common_layer(list/changed_layers, list/target_layers)
	for(var/layer in changed_layers)
		if(layer in target_layers)
			return TRUE
	return FALSE

/mob/living/carbon/human/proc/apply_bodypart_overlays(list/layers, update = TRUE, datum/overlay_effect/effect_datum)
	var/list/target_layers = layers ? layers : (GLOB.mutant_overlay_layers + GLOB.mutant_overlay_genital_layers)
	var/datum/overlay_effect/target_datum = effect_datum ? effect_datum : new /datum/overlay_effect/mod_effect
	for(var/layer in target_layers)
		apply_overlay_on_bodypart(layer, color, target_datum)
	if(update)
		update_overlayed_parts(target_layers)

/mob/living/carbon/human/proc/apply_overlay_on_bodypart(layer, color, effect_datum)
	if(!(layer in layers_for_apply_effect))
		layers_for_apply_effect[layer] = list(layer, color, effect_datum)

/mob/living/carbon/human/proc/add_new_overlay_effect_in_standing(new_item_index, mutable_appearance/additional_appearance)
	if(!overlays_standing[new_item_index])
		overlays_standing[new_item_index] = list()
	overlays_standing[new_item_index] += additional_appearance
	return additional_appearance

//MARK: Очистка
/mob/living/carbon/human/proc/clear_bodypart_overlays(update = TRUE, key)
	var/list/changed_layers
	if(isnull(key))
		layers_for_apply_effect = list()
	else
		if(!(key in layers_for_apply_effect))
			return FALSE
		layers_for_apply_effect -= key
		changed_layers = list(key)
	if(update)
		update_overlayed_parts(changed_layers)
	return TRUE

/mob/living/carbon/human/proc/remove_overlay_by_bodypart_key(key, need_update_body)
	return clear_bodypart_overlays(need_update_body, key)

/// Только визуальная проверка хвоста: открытый RIG не скрывает обычный хвост.
/// Флаги одежды и поведение остальных костюмов не меняются.
/mob/living/carbon/human/proc/worn_suit_hides_tail(hide_flag = HIDETAIL)
	if(!wear_suit || !(wear_suit.flags_inv & hide_flag))
		return FALSE
	if(istype(wear_suit, /obj/item/clothing/suit/space/hardsuit))
		if(wear_suit.loc != src)
			return FALSE
		var/datum/action/item_action/rig_hardlight/field = locate(/datum/action/item_action/rig_hardlight) in wear_suit.actions
		if(!QDELETED(field))
			return !!field.get_sealed_wearer()
	return TRUE

// Поля герметичной одежды используют отдельный канал; семантика MOD сохраняется.
/mob/living/carbon/human/proc/get_bodypart_effect_params(key)
	if(key == "tailwag")
		key = TAIL_APPEARANCE
	var/list/params = layers_for_apply_effect[key]
	if(params)
		return params
	return rig_bodypart_effect_layers[key]

/mob/living/carbon/human/proc/set_rig_hardlight(list/layers, datum/overlay_effect/effect_datum, refresh_tail = FALSE)
	if(QDELETED(src) || QDELETED(effect_datum))
		return
	var/list/changed_layers = rig_bodypart_effect_layers.Copy() | layers
	// Герметизация меняет видимость хвоста даже без выбранных проекций.
	if(refresh_tail)
		changed_layers |= list(TAIL_APPEARANCE)
	rig_bodypart_effect_layers = list()
	rig_hardlight_source = length(layers) ? effect_datum : null
	for(var/key in layers)
		rig_bodypart_effect_layers[key] = list(key, color, effect_datum)
	if(length(changed_layers))
		update_overlayed_parts(changed_layers)

/mob/living/carbon/human/proc/clear_rig_hardlight(datum/overlay_effect/effect_datum, refresh_tail = FALSE)
	if(!effect_datum || rig_hardlight_source != effect_datum)
		if(refresh_tail && !QDELETED(src))
			update_overlayed_parts(list(TAIL_APPEARANCE))
		return
	var/list/changed_layers = rig_bodypart_effect_layers.Copy()
	if(refresh_tail)
		changed_layers |= list(TAIL_APPEARANCE)
	rig_bodypart_effect_layers = list()
	rig_hardlight_source = null
	if(!QDELETED(src) && length(changed_layers))
		update_overlayed_parts(changed_layers)

#undef MUTANT_OVERLAY_CACHE_MAX
#undef MUTANT_OVERLAY_CACHE_EVICT
#undef OVERLAYS_LAYER_NAME_KEY_INDEX
#undef OVERLAYS_EFFECT_DATUM_INDEX
