// Bluemoon ADD: Full Vox body sprites from Scrubby (CC BY-SA 3.0).
// Bubber uses Better Vox Primalis art (TauCeti, modified by CandleJaxx).
// Paradise uses r_vox.dmi. Tails are still separate, selectable accessories.
GLOBAL_LIST_INIT(vox_body_models, list(
	"BlueMoon" = null,
	"Bubber Station" = 'modular_bluemoon/icons/mob/human/vox_model_bubber.dmi',
	"Paradise" = 'modular_bluemoon/icons/mob/human/vox_model_paradise.dmi',
))

// Bluemoon ADD: Baked r_vox* palettes from SS220 Paradise (470d7ffd2a, CC BY-SA 3.0).
GLOBAL_LIST_INIT(vox_paradise_skin_tones, list(
	VOX_PARADISE_SKIN_TONE_DEFAULT = list("label" = "Зелёный (по умолчанию)", "icon" = 'modular_bluemoon/icons/mob/human/vox_model_paradise.dmi'),
	"dark_green" = list("label" = "Тёмно-зелёный", "icon" = 'modular_bluemoon/icons/mob/human/vox_model_paradise_dark_green.dmi'),
	"brown" = list("label" = "Коричневый", "icon" = 'modular_bluemoon/icons/mob/human/vox_model_paradise_brown.dmi'),
	"grey" = list("label" = "Серый", "icon" = 'modular_bluemoon/icons/mob/human/vox_model_paradise_grey.dmi'),
	"emerald" = list("label" = "Изумрудный", "icon" = 'modular_bluemoon/icons/mob/human/vox_model_paradise_emerald.dmi'),
	"azure" = list("label" = "Лазурный", "icon" = 'modular_bluemoon/icons/mob/human/vox_model_paradise_azure.dmi'),
))

/proc/resolve_vox_paradise_skin_tone(tone) // Bluemoon ADD
	return (istext(tone) && (tone in GLOB.vox_paradise_skin_tones)) ? tone : VOX_PARADISE_SKIN_TONE_DEFAULT

/proc/get_vox_paradise_skin_tone_options() // Bluemoon ADD
	var/list/options = list()
	for(var/tone in GLOB.vox_paradise_skin_tones)
		var/list/palette = GLOB.vox_paradise_skin_tones[tone]
		options[tone] = palette["label"]
	return options

/proc/resolve_vox_body_model(model)
	if(istext(model) && (model in GLOB.vox_body_models))
		return model
	return "BlueMoon"

/proc/can_dye_vox_body(datum/species/species, model) // Bluemoon ADD
	return istype(species, /datum/species/mammal/vox) && resolve_vox_body_model(model) == "BlueMoon"

/proc/can_choose_vox_paradise_skin_tone(datum/species/species, model) // Bluemoon ADD
	return istype(species, /datum/species/mammal/vox) && resolve_vox_body_model(model) == "Paradise"

/proc/sanitize_vox_body_color(raw_color) // Bluemoon ADD
	return uppertext(sanitize_hexcolor(raw_color, 6, FALSE, VOX_BODY_COLOR_DEFAULT))

/proc/get_vox_body_dye(list/features) // Bluemoon ADD
	var/color = features?["vox_body_color"]
	if(!color || color == VOX_BODY_COLOR_DEFAULT)
		return null
	color = sanitize_vox_body_color(color)
	return color == VOX_BODY_COLOR_DEFAULT ? null : color

/// Tint only the scales, underneath the character's markings. The original beak and claws still draw.
/obj/item/bodypart/proc/apply_vox_body_dye(image/part, state, direction) // Bluemoon ADD
	if(mutation_color)
		return
	var/static/list/dye_states = icon_states('modular_bluemoon/icons/mob/human/vox_body_tint.dmi')
	if(!(state in dye_states))
		return
	var/image/dye = image('modular_bluemoon/icons/mob/human/vox_body_tint.dmi', icon_state = state, layer = part.layer, dir = direction)
	dye.color = "#[vox_body_dye]"
	dye.appearance_flags = RESET_COLOR
	part.overlays += dye

/proc/get_vox_body_model_icon(mob/living/carbon/character)
	if(!isvox(character))
		return null
	var/model = resolve_vox_body_model(character.dna.features["vox_body_model"])
	if(model == "Paradise") // Bluemoon ADD
		var/tone = resolve_vox_paradise_skin_tone(character.dna.features["vox_paradise_skin_tone"])
		var/list/palette = GLOB.vox_paradise_skin_tones[tone]
		return palette["icon"]
	return GLOB.vox_body_models[model]

/proc/is_paradise_vox_body_model_icon(icon_file) // Bluemoon ADD
	if(!icon_file)
		return FALSE
	var/static/list/paradise_icons
	if(!paradise_icons)
		paradise_icons = list()
		for(var/tone in GLOB.vox_paradise_skin_tones)
			var/list/palette = GLOB.vox_paradise_skin_tones[tone]
			paradise_icons += palette["icon"]
	return icon_file in paradise_icons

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
		// All Paradise tones have the same silhouette and use the original marking sheet.
		mark.icon = is_paradise_vox_body_model_icon(model_icon) ? GLOB.vox_body_models["Paradise"] : model_icon // Bluemoon EDIT
		mark.icon_state = "mark_[mark.icon_state]"
	else if(chest)
		mark.icon = 'modular_bluemoon/icons/mob/human/vox_tailless.dmi'
