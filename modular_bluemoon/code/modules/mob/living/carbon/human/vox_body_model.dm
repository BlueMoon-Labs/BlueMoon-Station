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

/proc/get_vox_body_model_icon(mob/living/carbon/character)
	if(!isvox(character))
		return null
	return GLOB.vox_body_models[resolve_vox_body_model(character.dna.features["vox_body_model"])]

/proc/is_vox_body_model_icon(icon_file)
	return icon_file && (icon_file == GLOB.vox_body_models["Bubber Station"] || icon_file == GLOB.vox_body_models["Paradise"])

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
		else if(model_icon == GLOB.vox_body_models["Paradise"])
			mark.icon_state = "paradise_[mark.icon_state]"
		return
	if(mark.icon != 'modular_bluemoon/icons/mob/body_markings/vox.dmi')
		return
	if(is_vox_body_model_icon(model_icon))
		mark.icon = model_icon
		mark.icon_state = "mark_[mark.icon_state]"
	else if(chest)
		mark.icon = 'modular_bluemoon/icons/mob/human/vox_tailless.dmi'
