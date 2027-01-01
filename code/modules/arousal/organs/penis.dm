/obj/item/organ/genital/penis
	name = "penis"
	ru_name = "член" // BLUEMOON ADD
	ru_name_v = "члене" // BLUEMOON ADD
	ru_name_capital = "Член" // BLUEMOON ADD
	desc = "Мужской репродуктивный орган."
	icon_state = "penis"
	icon = 'icons/obj/genitals/penis.dmi'
	zone = BODY_ZONE_PRECISE_GROIN
	slot = ORGAN_SLOT_PENIS
	masturbation_verb = "stroke"
	arousal_verb = "У тебя сильный стояк"
	unarousal_verb = "Твой стояк опускается"
	genital_flags = CAN_MASTURBATE_WITH|CAN_CLIMAX_WITH|GENITAL_CAN_AROUSE|UPDATE_OWNER_APPEARANCE|GENITAL_UNDIES_HIDDEN|GENITAL_CAN_TAUR|CAN_CUM_INTO|HAS_EQUIPMENT
	linked_organ_slot = ORGAN_SLOT_TESTICLES
	fluid_transfer_factor = 0.5
	shape = DEF_COCK_SHAPE
	size = 2 //arbitrary value derived from length and diameter for sprites.
	layer_index = PENIS_LAYER_INDEX

	var/length = 6 //inches
	var/max_length = 9
	var/min_length = 2
	var/prev_length = 6 //really should be renamed to prev_length
	var/diameter = 4.38
	var/diameter_ratio = COCK_DIAMETER_RATIO_DEF //0.25; check citadel_defines.dm
	var/dynamic_size = FALSE
	var/flaccid_length = COCK_SIZE_DEF
	var/erect_length = COCK_SIZE_DEF
	var/flaccid_width = COCK_SIZE_DEF * COCK_DIAMETER_RATIO_DEF
	var/erect_width = COCK_SIZE_DEF * COCK_DIAMETER_RATIO_DEF
	var/sprite_size = COCK_SPRITE_SIZE_AUTO
	var/flaccid_sprite_size = COCK_SPRITE_SIZE_AUTO
	var/erect_sprite_size = COCK_SPRITE_SIZE_AUTO

/obj/item/organ/genital/penis/proc/get_sprite_size_features(list/features)
	sprite_size = sanitize_inlist(features["cock_sprite_size"], GLOB.cock_sprite_sizes, COCK_SPRITE_SIZE_AUTO)
	flaccid_sprite_size = sanitize_inlist(features["cock_flaccid_sprite_size"], GLOB.cock_sprite_sizes, COCK_SPRITE_SIZE_AUTO)
	erect_sprite_size = sanitize_inlist(features["cock_erect_sprite_size"], GLOB.cock_sprite_sizes, COCK_SPRITE_SIZE_AUTO)

/obj/item/organ/genital/penis/size_to_state()
	var/chosen_size = dynamic_size ? (aroused_state ? erect_sprite_size : flaccid_sprite_size) : sprite_size
	if(chosen_size != COCK_SPRITE_SIZE_AUTO)
		var/list/profile = get_sprite_size_profile(dynamic_size ? aroused_state : null)
		var/list/size_labels = profile["size_labels"]
		if(size_labels[chosen_size])
			return chosen_size
	return ..()

/obj/item/organ/genital/penis/proc/get_sprite_size_profile(aroused)
	var/datum/dna/dna = owner?.dna
	var/has_taur = (genital_flags & GENITAL_CAN_TAUR) && dna?.species?.mutant_bodyparts["taur"]
	var/use_skintone = dna?.species?.use_skintones && !dna.skin_tone_override
	return get_cock_sprite_size_profile(shape, dna?.features, has_taur, use_skintone, aroused)

/obj/item/organ/genital/penis/proc/get_display_overlay(layer = FLOAT_LAYER)
	var/mob/living/carbon/human/wearer = owner
	var/datum/dna/dna = wearer?.dna
	var/datum/sprite_accessory/genitals/penis/accessory = GLOB.cock_shapes_list[shape]
	if(!dna || !accessory || accessory.icon_state == "none")
		return null

	var/use_taur = accessory.uses_taur_icon(dna.features, (genital_flags & GENITAL_CAN_TAUR) && dna.species.mutant_bodyparts["taur"])
	var/use_skintone = dna.species.use_skintones && !dna.skin_tone_override
	var/chosen_size = size_to_state()
	var/sprite_state = accessory.get_visible_sprite_state(chosen_size, use_taur, use_skintone, aroused_state)
	if(!sprite_state && use_taur)
		use_taur = FALSE
		sprite_state = accessory.get_visible_sprite_state(chosen_size, FALSE, use_skintone, aroused_state)
	if(!sprite_state)
		return null

	var/sprite_icon = use_taur ? accessory.taur_icon : accessory.icon
	var/sprite_color = dna.species.use_skintones && dna.features["genitals_use_skintone"] ? SKINTONE2HEX(wearer.skin_tone) : "#[dna.features["cock_color"]]"
	var/mutable_appearance/overlay = mutable_appearance(sprite_icon, sprite_state, layer, color = sprite_color)
	if(use_taur)
		return center_image(overlay, accessory.taur_dimension_x, accessory.taur_dimension_y)
	if(accessory.center)
		return center_image(overlay, accessory.dimension_x, accessory.dimension_y)
	return overlay

/obj/item/organ/genital/penis/proc/get_nearest_item_sprite(icon_shape, desired_size, skin_suffix)
	var/item_icon = initial(icon)
	var/static/list/cached_states = list()
	var/cache_key = "[item_icon]|[icon_shape]|[desired_size]|[skin_suffix]"
	var/nearest_state = cached_states[cache_key]
	if(!isnull(nearest_state))
		return nearest_state

	var/nearest_distance = INFINITY
	var/alternative_suffix = skin_suffix ? "" : "_s"
	nearest_state = FALSE
	for(var/size_option in GLOB.cock_sprite_sizes)
		if(size_option == COCK_SPRITE_SIZE_AUTO)
			continue
		var/distance = abs(text2num(size_option) - desired_size)
		// При одинаковом расстоянии оставляем меньшую ступень.
		if(distance >= nearest_distance)
			continue
		var/candidate = "penis_[icon_shape]_[size_option][skin_suffix]"
		if(!icon_exists(item_icon, candidate))
			candidate = "penis_[icon_shape]_[size_option][alternative_suffix]"
			if(!icon_exists(item_icon, candidate))
				continue
		nearest_state = candidate
		nearest_distance = distance
		if(!distance)
			break

	cached_states[cache_key] = nearest_state
	return nearest_state

/obj/item/organ/genital/penis/set_aroused_state(new_state, cause = "manual toggle")
	var/previous_state = aroused_state
	. = ..()
	if(dynamic_size && aroused_state != previous_state)
		apply_dynamic_size()

/obj/item/organ/genital/penis/proc/apply_dynamic_size()
	length = aroused_state ? erect_length : flaccid_length
	update()

/obj/item/organ/genital/penis/modify_size(modifier, min = -INFINITY, max = INFINITY)
	var/new_value = clamp(length + modifier, max(min, min_size ? min_size : -INFINITY), min(max_length ? max_length : INFINITY, max))
	if(new_value == length)
		return
	prev_length = length
	length = new_value
	update()
	..()

/obj/item/organ/genital/penis/update_size(modified = FALSE)
	if(length <= 0)//I don't actually know what round() does to negative numbers, so to be safe!!
		if(owner)
			to_chat(owner, "<span class='warning'>Вы чувствуете, как ваш пенис уменьшается в размерах по сравнению с вашим телом, а пах становится плоским!</b></span>")
		QDEL_IN(src, 1)
		if(linked_organ)
			QDEL_IN(linked_organ, 1)
		return
	var/rounded_length = round(length)
	var/new_size
	switch(rounded_length)
		if(0 to 12) //If modest size
			new_size = 1
		if(13 to 24) //If large
			new_size = 2
		if(23 to 50) //If massive
			new_size = 3
		if(51 to 90) //If comical
			new_size = 4 //no new sprites for anything larger yet //Now there is :3
		if(91 to INFINITY)
			new_size = 5

	// Раньше тут была проверка на размер яиц после увелечения члена, теперь вот так вот.
	size = new_size

	if(dynamic_size)
		diameter = aroused_state ? erect_width : flaccid_width
	else
		diameter = length * diameter_ratio

	if(owner)
		if (round(length) > round(prev_length))
			to_chat(owner, "<span class='warning'>Твой [pick(GLOB.dick_nouns)] начинает [pick("разбухать до", "расцветать до", "расширяться до", "пухнуть до", "расти с нетерпением до", "увеличиваться до")] [uppertext(round(length*get_size(owner)))]-см. Да!</b></span>")
		else if ((round(length) < round(prev_length)) && (length > 0.5))
			to_chat(owner, "<span class='warning'>Твой [pick(GLOB.dick_nouns)] начинает [pick("уменьшаться до", "сдуваться до", "колебаться до", "сокращаться до", "сморщиваться с сожалением до", "сдуваться до")] [uppertext(round(length*get_size(owner)))]-см. Не-ет!</b></span>")
	icon_state = sanitize_text("penis_[shape]_[size]")


/obj/item/organ/genital/penis/update_appearance()
	. = ..()
	update_knotting_from_shape()

	var/datum/sprite_accessory/genitals/penis/S = GLOB.cock_shapes_list[shape]

	// визуал
	var/icon_shape = S ? S.icon_state : "human"
	var/skin_suffix = ""

	// описание формы — ВАЖНО: БЕРЁМ icon_state
	var/lowershape = lowertext(S?.icon_state || "human")

	switch(lowershape)
		if("penis", "human")
			lowershape = "человеческий"
		if("knotted")
			lowershape = "узловатый"
		if("flared")
			lowershape = "конический"
		if("barbknot")
			lowershape = "узловатый и немного колючий"
		if("tapered")
			lowershape = "утончённый"
		if("tentacle")
			lowershape = "тентяклевидный"
		if("hemi")
			lowershape = "двойной"
		if("taperedteshari")
			lowershape = "тешарьский"
		if("hemiknot")
			lowershape = "двойной узловатый"
		if("bhemiknot")
			lowershape = "двойной, узловатый и немного колючий"
		if("pede_segmented")
			lowershape = "покрытый хитиновыми кольцами"
		if("pede_hemi")
			lowershape = "двойной, покрытый хитиновыми кольцами"
		if("pede_knotted")
			lowershape = "узловатый, покрытый хитиновыми кольцами"
		if("pede_barbed")
			lowershape = "покрытый хитиновыми кольцами с загнутыми назад шипами"
		if("pede_ovipositor")
			lowershape = "сегментированный яйцеклад с утолщениями по длине"
		if("pede_hose")
			lowershape = "гибкий, гофрированный, как шланг, с раструбом на конце"
		if("barbtapered")
			lowershape = "утончённый к концу и покрыт шипами"
		if("thick", "nondescript")
			lowershape = "обрезанный"
		else
			lowershape = "членовидный"

	if(owner)
		if(owner.dna.species.use_skintones && owner.dna.features["genitals_use_skintone"])
			if(ishuman(owner)) // Check before recasting type, although someone fucked up if you're not human AND have use_skintones somehow...
				var/mob/living/carbon/human/H = owner // only human mobs have skin_tone, which we need.
				color = SKINTONE2HEX(H.skin_tone)
				if(!H.dna.skin_tone_override)
					skin_suffix = "_s"
		else
			color = "#[owner.dna.features["cock_color"]]"
		if(S?.uses_taur_icon(owner.dna.features, (genital_flags & GENITAL_CAN_TAUR) && owner.dna.species.mutant_bodyparts["taur"]))
			lowershape = "крупный таурский, [lowershape]"

	var/item_icon = initial(icon)
	var/chosen_size = size_to_state()
	var/item_state = "penis_[icon_shape]_[size][skin_suffix]"
	if(istext(chosen_size))
		var/desired_size = text2num(chosen_size)
		var/manual_state = get_nearest_item_sprite(icon_shape, desired_size, skin_suffix)
		if(!manual_state && icon_shape != "human")
			manual_state = get_nearest_item_sprite("human", desired_size, skin_suffix)
		if(manual_state)
			item_state = manual_state
	if(icon != item_icon)
		icon = item_icon
	icon_state = item_state

	var/adjusted_length = round(length * (owner ? get_size(owner) : 1), 0.25)
	var/adjusted_diameter = round(diameter * (owner ? get_size(owner) : 1), 0.25)
	desc = "Вы наблюдаете [aroused_state ? "эрегированный" : "висящий"] [lowershape] [pick(GLOB.dick_nouns)]. По вашим оценкам, он примерно [adjusted_length] [adjusted_length != 1 ? "" : ""] сантиметров в длину и [adjusted_diameter] [adjusted_diameter != 1 ? "" : ""] сантиметров в ширину."

/obj/item/organ/genital/penis/get_features(mob/living/carbon/human/H)
	var/datum/dna/D = H.dna
	if(D.species.use_skintones && D.features["genitals_use_skintone"])
		color = SKINTONE2HEX(H.skin_tone)
	else
		color = "#[D.features["cock_color"]]"
	dynamic_size = !!D.features["cock_dynamic_size"]
	get_sprite_size_features(D.features)
	flaccid_length = isnum(D.features["cock_flaccid_length"]) ? D.features["cock_flaccid_length"] : D.features["cock_length"]
	erect_length = isnum(D.features["cock_erect_length"]) ? D.features["cock_erect_length"] : D.features["cock_length"]
	flaccid_width = isnum(D.features["cock_flaccid_width"]) ? D.features["cock_flaccid_width"] : D.features["cock_length"] * D.features["cock_diameter_ratio"]
	erect_width = isnum(D.features["cock_erect_width"]) ? D.features["cock_erect_width"] : D.features["cock_length"] * D.features["cock_diameter_ratio"]
	length = dynamic_size ? (aroused_state ? erect_length : flaccid_length) : D.features["cock_length"]
	max_length = D.features["cock_max_length"]
	min_length = D.features["cock_min_length"]
	diameter_ratio = D.features["cock_diameter_ratio"]
	diameter = dynamic_size ? (aroused_state ? erect_width : flaccid_width) : length * diameter_ratio
	shape = D.features["cock_shape"]
	prev_length = length
	toggle_visibility(D.features["cock_visibility"], FALSE)
	if(D.features["cock_stuffing"])
		toggle_visibility(GEN_ALLOW_EGG_STUFFING, FALSE)
	if(D.features["cock_accessible"])
		toggle_accessibility(TRUE)
