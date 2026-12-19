// Bluemoon ADD: Full Vox body sprites from Scrubby (CC BY-SA 3.0).
// Bubber uses Better Vox Primalis art (TauCeti, modified by CandleJaxx).
// Paradise uses r_vox.dmi. Tails are still separate, selectable accessories.
GLOBAL_LIST_INIT(vox_body_models, list(
	"BlueMoon" = null,
	"Bubber Station" = 'modular_bluemoon/icons/mob/human/vox_model_bubber.dmi',
	"Paradise" = 'modular_bluemoon/icons/mob/human/vox_model_paradise.dmi',
))

/proc/resolve_vox_body_model(model)
	if(istext(model) && (model in GLOB.vox_body_models))
		return model
	return "BlueMoon"

/proc/can_dye_vox_body(datum/species/species, model) // Bluemoon ADD
	return istype(species, /datum/species/mammal/vox) && (resolve_vox_body_model(model) in list("BlueMoon", "Paradise"))

/proc/can_dye_vox_tail(datum/species/species) // Bluemoon ADD
	return istype(species, /datum/species/mammal/vox)

/proc/sanitize_vox_body_color(raw_color) // Bluemoon ADD
	return uppertext(sanitize_hexcolor(raw_color, 6, FALSE, VOX_BODY_COLOR_DEFAULT))

/proc/sanitize_vox_tail_color(raw_color) // Bluemoon ADD
	return uppertext(sanitize_hexcolor(raw_color, 6, FALSE, VOX_TAIL_COLOR_DEFAULT))

/proc/get_vox_body_color(list/features) // Bluemoon ADD
	return sanitize_vox_body_color(features?["vox_body_color"])

/proc/get_vox_body_dye(list/features) // Bluemoon ADD
	var/color = get_vox_body_color(features)
	return color == VOX_BODY_COLOR_DEFAULT ? null : color

/proc/get_vox_body_natural_color(list/features) // Bluemoon ADD: Brightest scale colour of each baked model.
	switch(resolve_vox_body_model(features?["vox_body_model"]))
		if("Paradise")
			return "808D11"
		if("Bubber Station")
			return "87B367"
	return VOX_BODY_COLOR_DEFAULT

/// Removed baked Paradise presets are migrated to equivalent scale colours.
/proc/get_legacy_vox_paradise_tone_color(tone) // Bluemoon ADD
	switch(tone)
		if("dark_green")
			return "6C741D"
		if("brown")
			return "895728"
		if("grey")
			return "59614E"
		if("emerald")
			return "0E6C3A"
		if("azure")
			return "1F5B55"
	return null

/proc/get_vox_body_display_color(list/features) // Bluemoon ADD: Show the current model's natural colour until a custom shade is chosen.
	var/color = get_vox_body_color(features)
	return color == VOX_BODY_COLOR_DEFAULT ? get_vox_body_natural_color(features) : color

/// Vox tails have their own colour, independent of the body plumage. Legacy saves may only have tail_primary.
/proc/get_vox_tail_color(list/features, advanced_color_system) // Bluemoon ADD
	if(features && ("vox_tail_color" in features))
		var/sanitized = sanitize_vox_tail_color(features["vox_tail_color"])
		if(sanitized != VOX_TAIL_COLOR_DEFAULT)
			return sanitized
	else
		var/legacy_color = features?["tail_primary"]
		if(istext(legacy_color) && legacy_color != "FFFFFF" && legacy_color != "F8F8F8")
			var/sanitized = sanitize_vox_tail_color(legacy_color)
			if(sanitized != VOX_TAIL_COLOR_DEFAULT)
				return sanitized
	return get_vox_body_natural_color(features)

/obj/item/bodypart/proc/get_vox_body_tint_icon() // Bluemoon ADD
	return is_paradise_vox_body_model_icon(base_bp_icon) ? 'modular_bluemoon/icons/mob/human/vox_model_paradise_tint.dmi' : 'modular_bluemoon/icons/mob/human/vox_body_tint.dmi'

/// Tint only the scales, underneath the character's markings. The original beak and claws still draw.
/obj/item/bodypart/proc/apply_vox_body_dye(image/part, state, direction) // Bluemoon ADD
	if(mutation_color || !vox_body_dye)
		return
	var/static/list/native_dye_states = icon_states('modular_bluemoon/icons/mob/human/vox_body_tint.dmi')
	var/static/list/paradise_dye_states = icon_states('modular_bluemoon/icons/mob/human/vox_model_paradise_tint.dmi')
	var/tint_icon = get_vox_body_tint_icon()
	var/list/dye_states = is_paradise_vox_body_model_icon(base_bp_icon) ? paradise_dye_states : native_dye_states
	if(!(state in dye_states))
		return
	var/image/dye = image(tint_icon, icon_state = state, layer = part.layer, dir = direction)
	dye.color = "#[vox_body_dye]"
	dye.appearance_flags = RESET_COLOR
	part.overlays += dye

/proc/get_vox_body_model_icon(mob/living/carbon/character)
	if(!isvox(character))
		return null
	return GLOB.vox_body_models[resolve_vox_body_model(character.dna.features["vox_body_model"])]

/proc/is_paradise_vox_body_model_icon(icon_file) // Bluemoon ADD
	return icon_file && icon_file == GLOB.vox_body_models["Paradise"]

/proc/is_vox_body_model_icon(icon_file)
	return icon_file && (icon_file == GLOB.vox_body_models["Bubber Station"] || is_paradise_vox_body_model_icon(icon_file)) // Bluemoon EDIT

/// Eyes render before the limbs refresh on a model change. Use the new preference for native heads.
/proc/get_vox_body_model_eye_icon(mob/living/carbon/human/character, obj/item/bodypart/head/head)
	if(!head.is_organic_limb() || head.animal_origin)
		return null
	if(head.original_owner && !IS_WEAKREF_OF(character, head.original_owner))
		return is_vox_body_model_icon(head.base_bp_icon) ? head.base_bp_icon : null
	return get_vox_body_model_icon(character)

/// Strip the baked tail from the original chest sprites, without changing either donor model.
/proc/use_tailless_vox_chest(image/chest)
	if(chest.icon_state != "vox_chest_m" && chest.icon_state != "vox_chest_f")
		return
	if(chest.icon == 'modular_splurt/icons/mob/vox.dmi')
		chest.icon_state = "legacy_[chest.icon_state]"
	else if(chest.icon != DEFAULT_BODYPART_ICON_ORGANIC)
		return
	chest.icon = 'modular_bluemoon/icons/mob/human/vox_tailless.dmi'

/// Vox markings follow the new anatomy without replacing the player's paint or colors.
/proc/apply_vox_body_model_marking(image/mark, model_icon, chest)
	if(mark.icon == 'modular_bluemoon/icons/mob/body_markings/vox_pack.dmi') // Bluemoon ADD: The pack has fitted masks in its own sheet.
		if(model_icon == GLOB.vox_body_models["Bubber Station"])
			mark.icon_state = "bubber_[mark.icon_state]"
		else if(is_paradise_vox_body_model_icon(model_icon)) // Bluemoon EDIT
			mark.icon_state = "paradise_[mark.icon_state]"
		return
	if(mark.icon != 'modular_bluemoon/icons/mob/body_markings/vox.dmi')
		return
	if(is_vox_body_model_icon(model_icon))
		// Paradise has its own fitted marking sheet.
		mark.icon = is_paradise_vox_body_model_icon(model_icon) ? GLOB.vox_body_models["Paradise"] : model_icon // Bluemoon EDIT
		mark.icon_state = "mark_[mark.icon_state]"
	else if(chest)
		mark.icon = 'modular_bluemoon/icons/mob/human/vox_tailless.dmi'
