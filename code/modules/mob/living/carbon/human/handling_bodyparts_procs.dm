/mob/living/carbon/human/proc/cleanup_overlays()
	remove_overlay(BODY_BEHIND_LAYER)
	remove_overlay(BODY_ADJ_LAYER)
	remove_overlay(BODY_ADJ_UPPER_LAYER)
	remove_overlay(BODY_FRONT_LAYER)
	remove_overlay(HORNS_LAYER)
	remove_overlay(BODYPART_EFFECT_LAYER)

/mob/living/carbon/human/proc/add_all_overlays()
	apply_overlay(BODY_BEHIND_LAYER)
	apply_overlay(BODY_ADJ_LAYER)
	apply_overlay(BODY_ADJ_UPPER_LAYER)
	apply_overlay(BODY_FRONT_LAYER)
	apply_overlay(HORNS_LAYER)
	apply_overlay(BODYPART_EFFECT_LAYER)

/mob/living/carbon/human/proc/have_tauric_body()
	return !!dna.species.mutant_bodyparts["taur"] && !!dna.features["taur"] && dna.features["taur"] != "None"

/datum/species/proc/visible_accessory(mob/living/carbon/human/body, part, tauric)
	RETURN_TYPE(/datum/sprite_accessory)
	var/list/catalog = GLOB.mutant_reference_list[part]
	if(!catalog)
		return
	var/feature = GLOB.mutant_transform_list[part] || part
	var/datum/sprite_accessory/accessory = catalog[body.dna.features[feature]]
	if(!accessory || accessory.icon_state == "none")
		return
	if(accessory.is_not_visible(body, tauric) && !body.get_bodypart_effect_params(accessory.mutant_part_string || feature))
		return
	return accessory.display_variant(body)

/datum/species/proc/accessory_primary_color(mob/living/carbon/human/body, part, color_key, advanced)
	return body.dna.features[color_key] || body.dna.features["mcolor"] || "FFFFFF"

/datum/species/proc/native_leg_style(mob/living/carbon/human/body)
	if(!mutant_bodyparts["legs"])
		return
	switch(body.dna.features["legs"])
		if("Avian")
			return "avian"
		if("Digitigrade")
			return "digitigrade"

// После изменения ДНК приводим к выбранной форме только собственные ноги.
// Форма донорской конечности остаётся у неё после пересадки.
/datum/species/proc/on_body_form_changed(mob/living/carbon/human/body, apply_legs = FALSE)
	SIGNAL_HANDLER
	SHOULD_CALL_PARENT(TRUE)
	if(!is_active_on(body))
		return
	sync_body_form(body, apply_legs)

/datum/species/proc/on_limb_attached(mob/living/carbon/human/body, obj/item/bodypart/part)
	SIGNAL_HANDLER
	SHOULD_CALL_PARENT(TRUE)
	if(!is_active_on(body) || QDELETED(part) || part.owner != body)
		return
	if(part.body_zone == BODY_ZONE_L_LEG || part.body_zone == BODY_ZONE_R_LEG)
		sync_body_form(body, part.native_limb)

/datum/species/proc/on_limb_removed(mob/living/carbon/human/body, obj/item/bodypart/part)
	SIGNAL_HANDLER
	SHOULD_CALL_PARENT(TRUE)
	if(is_active_on(body) && (part.body_zone == BODY_ZONE_L_LEG || part.body_zone == BODY_ZONE_R_LEG))
		sync_body_form(body)

/datum/species/proc/on_clothing_changed(mob/living/carbon/human/body, obj/item/item, slot)
	SIGNAL_HANDLER
	SHOULD_CALL_PARENT(TRUE)
	if(!(slot & (ITEM_SLOT_OCLOTHING | ITEM_SLOT_ICLOTHING | ITEM_SLOT_UNDERWEAR | ITEM_SLOT_SOCKS | ITEM_SLOT_SHIRT | ITEM_SLOT_TOP)))
		return
	if(is_active_on(body) && (DIGITIGRADE in species_traits))
		sync_leg_fit(body, body.have_tauric_body())

/datum/species/proc/sync_body_form(mob/living/carbon/human/body, apply_legs = FALSE)
	SHOULD_NOT_SLEEP(TRUE)
	var/tauric = body.have_tauric_body()
	var/datum/sprite_accessory/taur/taur = tauric ? GLOB.taur_list[body.dna.features["taur"]] : null
	if(body.physiology)
		switch(taur?.taur_mode)
			if(STYLE_HOOF_TAURIC)
				body.physiology.footstep_type = FOOTSTEP_MOB_SHOE
			if(STYLE_PAW_TAURIC)
				body.physiology.footstep_type = FOOTSTEP_MOB_CLAW
			if(STYLE_SNEK_TAURIC)
				body.physiology.footstep_type = FOOTSTEP_MOB_CRAWL
			else
				body.physiology.footstep_type = null
	sync_coiling_action(body, taur)
	if(!is_active_on(body))
		return
	var/leg_style = apply_legs ? native_leg_style(body) : null
	var/has_digitigrade = FALSE
	var/changed = FALSE
	for(var/obj/item/bodypart/part as anything in body.bodyparts)
		if(apply_legs && part.native_limb && (part.body_part == LEG_LEFT || part.body_part == LEG_RIGHT))
			if(part.digitigrade_type != leg_style || !!part.use_digitigrade != !!leg_style)
				part.digitigrade_type = leg_style
				part.use_digitigrade = leg_style ? FULL_DIGITIGRADE : NOT_DIGITIGRADE
				changed = TRUE
		if(part.use_digitigrade)
			has_digitigrade = TRUE
	var/trait_changed = has_digitigrade != (DIGITIGRADE in species_traits)
	if(trait_changed)
		if(has_digitigrade)
			species_traits |= DIGITIGRADE
		else
			species_traits -= DIGITIGRADE
	sync_leg_fit(body, tauric, changed || trait_changed)
	if(changed || trait_changed)
		body.refresh_leg_clothing()

// Костюм перекрывает комбинезон, а комбинезон перекрывает бельё. Топ скрывается рубашкой.
/datum/species/proc/clothing_compresses_legs(mob/living/carbon/human/body, tauric)
	if(body.wear_suit)
		return !(body.wear_suit.mutantrace_variation & STYLE_DIGITIGRADE) || (tauric && (body.wear_suit.mutantrace_variation & STYLE_ALL_TAURIC))
	if(body.w_uniform)
		return !(body.w_uniform.mutantrace_variation & STYLE_DIGITIGRADE)
	if(body.w_underwear && !(body.w_underwear.mutantrace_variation & STYLE_DIGITIGRADE))
		return TRUE
	if(body.w_socks && !(body.w_socks.mutantrace_variation & STYLE_DIGITIGRADE))
		return TRUE
	var/obj/item/clothing/shirt = body.w_shirt || body.w_top
	return shirt && !(shirt.mutantrace_variation & STYLE_DIGITIGRADE)

/datum/species/proc/sync_leg_fit(mob/living/carbon/human/body, tauric, changed = FALSE)
	if(DIGITIGRADE in species_traits)
		var/fit = clothing_compresses_legs(body, tauric) ? SQUISHED_DIGITIGRADE : FULL_DIGITIGRADE
		for(var/obj/item/bodypart/part as anything in body.bodyparts)
			if(part.use_digitigrade && part.use_digitigrade != fit)
				part.use_digitigrade = fit
				changed = TRUE
	if(changed)
		body.update_body_parts()

/mob/living/carbon/human/proc/refresh_leg_clothing()
	if(w_shirt || w_top)
		update_inv_w_shirt()
	if(w_socks)
		update_inv_w_socks()
	if(w_underwear)
		update_inv_w_underwear()
	if(w_uniform)
		update_inv_w_uniform()
	if(shoes)
		update_inv_shoes()
	if(wear_suit)
		update_inv_wear_suit()
