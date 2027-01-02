/// Потолок кэша склеенных иконок градиента волос. Ключ - стиль градиента и стиль волос,
/// то есть множество замкнутое и небольшое; потолок стоит на случай кастомных стилей.
#define HAIR_GRADIENT_ICON_CACHE_MAX 512
/// Сколько записей снимается с головы кэша при переполнении - четверть потолка.
#define HAIR_GRADIENT_ICON_CACHE_EVICT 128

/datum/species/proc/handle_hair(mob/living/carbon/human/H, forced_colour)
	H.remove_overlay(HAIR_LAYER)
	var/list/standing = get_hair_overlays(H, forced_colour)
	if(!standing)
		return
	if(length(standing))
		H.overlays_standing[HAIR_LAYER] = standing
	H.apply_overlay(HAIR_LAYER)

/// The editor requests the selected, unpainted layers from the same renderer used in the world.
/datum/species/proc/get_hair_overlays(mob/living/carbon/human/H, forced_colour, list/editable, facial = FALSE, hardlight_projection = FALSE)
	var/obj/item/bodypart/head/HD = H.get_bodypart(BODY_ZONE_HEAD)
	if(!HD) //Decapitated
		return
	if(HAS_TRAIT(H, TRAIT_HUSK))
		return

	var/datum/sprite_accessory/S
	var/list/standing = list()

	var/hair_hidden = FALSE //ignored if the matching dynamic_X_suffix is non-empty
	var/facialhair_hidden = FALSE // ^

	var/dynamic_hair_suffix = "" //if this is non-null, and hair+suffix matches an iconstate, then we render that hair instead
	var/dynamic_fhair_suffix = ""

	//for augmented heads
	if(HD.is_robotic_limb(FALSE))
		return

	//we check if our hat or helmet hides our facial hair.
	if(H.head)
		var/obj/item/I = H.head
		if(istype(I, /obj/item/clothing))
			var/obj/item/clothing/C = I
			dynamic_fhair_suffix = C.dynamic_fhair_suffix
		if(I.flags_inv & HIDEFACIALHAIR)
			facialhair_hidden = TRUE

	if(H.wear_mask && istype(H.wear_mask))
		var/obj/item/clothing/mask/M = H.wear_mask
		dynamic_fhair_suffix = M.dynamic_fhair_suffix //mask > head in terms of facial hair
		if(M.flags_inv & HIDEFACIALHAIR)
			facialhair_hidden = TRUE

	// Скрытые волосы строим отдельно для проекции, не меняя флаги одежды.
	if(hardlight_projection && facialhair_hidden)
		dynamic_fhair_suffix = ""
	if(H.facial_hair_style && (FACEHAIR in species_traits) && (!facialhair_hidden || dynamic_fhair_suffix || hardlight_projection))
		S = GLOB.facial_hair_styles_list[H.facial_hair_style]
		if(S && facial_hair_matches_species(H.facial_hair_style, id)) // Bluemoon EDIT
			//List of all valid dynamic_fhair_suffixes
			var/static/list/fextensions
			if(!fextensions)
				var/icon/fhair_extensions = icon('icons/mob/facialhair_extensions.dmi')
				fextensions = list()
				for(var/s in fhair_extensions.IconStates(1))
					fextensions[s] = TRUE
				qdel(fhair_extensions)

			//Is hair+dynamic_fhair_suffix a valid iconstate?
			var/fhair_state = S.icon_state
			var/fhair_file = S.icon
			if(fextensions[fhair_state+dynamic_fhair_suffix])
				fhair_state += dynamic_fhair_suffix
				fhair_file = 'icons/mob/facialhair_extensions.dmi'

			var/mutable_appearance/facial_overlay = mutable_appearance(fhair_file, fhair_state, -HAIR_LAYER)
			facial_overlay.category = "HEAD"

			if(!forced_colour && S.do_colouration)
				if(hair_color)
					if(hair_color == "mutcolor")
						facial_overlay.color = "#" + H.dna.features["mcolor"]
					else
						facial_overlay.color = "#" + hair_color
				else
					facial_overlay.color = "#" + H.facial_hair_color
			else
				facial_overlay.color = forced_colour

			facial_overlay.alpha = hair_alpha

			if(OFFSET_FHAIR in H.dna.species.offset_features)
				facial_overlay.pixel_x += H.dna.species.offset_features[OFFSET_FHAIR][1]
				facial_overlay.pixel_y += H.dna.species.offset_features[OFFSET_FHAIR][2]

			if(!forced_colour && fhair_file == S.icon)
				if(editable && facial)
					editable += facial_overlay
				else
					var/list/paint = hair_paint_get(H, TRUE)
					if(paint && !appearance_paint_banned(resolve_mob_ban_ckey(H)))
						appearance_paint_apply(facial_overlay, paint)
			standing += facial_overlay

	if(H.head)
		var/obj/item/I = H.head
		if(istype(I, /obj/item/clothing))
			var/obj/item/clothing/C = I
			dynamic_hair_suffix = C.dynamic_hair_suffix
		if(I.flags_inv & HIDEHAIR)
			hair_hidden = TRUE

	if(H.wear_mask && istype(H.wear_mask))
		var/obj/item/clothing/mask/M = H.wear_mask
		if(!dynamic_hair_suffix) //head > mask in terms of head hair
			dynamic_hair_suffix = M.dynamic_hair_suffix
		if(M.flags_inv & HIDEHAIR)
			hair_hidden = TRUE

	if(hardlight_projection && hair_hidden)
		dynamic_hair_suffix = ""
	if(!hair_hidden || dynamic_hair_suffix || hardlight_projection)
		var/mutable_appearance/hair_overlay = mutable_appearance(layer = -HAIR_LAYER)
		hair_overlay.category = "HEAD"
		var/mutable_appearance/gradient_overlay = mutable_appearance(layer = -HAIR_LAYER)
		gradient_overlay.category = "HEAD"
		if((!hair_hidden || hardlight_projection) && !H.get_anatomy_item(ORGAN_SLOT_BRAIN) && H.brain_in_head() && !H.GetComponent(/datum/component/dullahan))
			if(!hardlight_projection && !(NOBLOOD in species_traits))
				hair_overlay.icon = 'icons/mob/human_parts.dmi'
				hair_overlay.icon_state = "debrained"

		else if(H.hair_style && (HAIR in species_traits))
			S = GLOB.hair_styles_list[H.hair_style]
			if(S)
				//List of all valid dynamic_hair_suffixes
				var/static/list/extensions
				if(!extensions)
					var/icon/hair_extensions = icon('icons/mob/hair_extensions.dmi') //hehe
					extensions = list()
					for(var/s in hair_extensions.IconStates(1))
						extensions[s] = TRUE
					qdel(hair_extensions)

				//Is hair+dynamic_hair_suffix a valid iconstate?
				var/hair_state = S.icon_state
				var/hair_file = S.icon
				if(extensions[hair_state+dynamic_hair_suffix])
					hair_state += dynamic_hair_suffix
					hair_file = 'icons/mob/hair_extensions.dmi'

				hair_overlay.icon = hair_file
				hair_overlay.icon_state = hair_state

				if(!forced_colour && S.do_colouration)
					if(hair_color)
						if(hair_color == "mutcolor")
							hair_overlay.color = "#" + H.dna.features["mcolor"]
						else
							hair_overlay.color = "#" + hair_color
					else
						hair_overlay.color = "#" + H.hair_color

					//Gradients
					grad_style = H.grad_style
					grad_color = H.grad_color
					if(grad_style)
						var/datum/sprite_accessory/gradient = GLOB.hair_gradients_list[grad_style]
						// Битый преф (стиль, которого больше нет в списке) без гарда
						// роняет весь handle_hair на каждом апдейте иконки моба.
						if(gradient)
							// Кэш обязателен. handle_hair зовётся на каждой перерисовке моба -
							// переодевание, шлем МОДа, расчленёнка, regenerate_icons, - и без него
							// каждый такой вызов строил ДВЕ рантайм-иконки и склеивал третью. Иконка,
							// попавшая в appearance, уезжает отдельным ресурсом каждому видящему
							// клиенту и живёт у него до конца сессии; fcopy_rsc делает из неё
							// неизменяемый слепок, который переиспользуется, а не рассылается заново.
							// Цвет в ключ НЕ входит: он накладывается оверлеем, а не в иконку.
							// Образец рядом - /obj/item/clothing/update_overlays().
							var/static/list/hair_gradient_icons = list()
							var/gradient_key = "[gradient.icon]-[gradient.icon_state]-[hair_file]-[hair_state]"
							var/icon/temp = hair_gradient_icons[gradient_key]
							if(!temp)
								// Под стражем: промах кэша строит ДВЕ рантайм-иконки и склеивает их,
								// а отказ /icon/New() обрывает handle_hair молча - и вместе с ним всю
								// перерисовку моба. Пустышка в кэш НЕ пишется: отказ аллокации - это
								// состояние минуты, а запомненная пустышка оставила бы носителя без
								// градиента до конца раунда.
								try
									var/icon/blended = icon(gradient.icon, gradient.icon_state)
									blended.Blend(icon(hair_file, hair_state), ICON_ADD)
									temp = fcopy_rsc(blended)
									hair_gradient_icons[gradient_key] = temp
									if(length(hair_gradient_icons) > HAIR_GRADIENT_ICON_CACHE_MAX)
										hair_gradient_icons.Cut(1, HAIR_GRADIENT_ICON_CACHE_EVICT + 1)
								catch(var/exception/icon_error)
									temp = note_icon_alloc_failure("градиент волос [gradient.icon_state] поверх [hair_state]", icon_error)
							gradient_overlay.icon = temp
							gradient_overlay.color = "#" + grad_color
						else if(!editable && !hardlight_projection)
							grad_style = null
							H.grad_style = null

				else
					hair_overlay.color = forced_colour

				hair_overlay.alpha = hair_alpha

				if(OFFSET_HAIR in H.dna.species.offset_features)
					hair_overlay.pixel_x += H.dna.species.offset_features[OFFSET_HAIR][1]
					hair_overlay.pixel_y += H.dna.species.offset_features[OFFSET_HAIR][2]

				if(!forced_colour && hair_file == S.icon)
					if(editable && !facial)
						editable += hair_overlay
						if(gradient_overlay.icon)
							editable += gradient_overlay
					else
						var/list/paint = hair_paint_get(H, FALSE)
						if(paint && !appearance_paint_banned(resolve_mob_ban_ckey(H)))
							appearance_paint_apply(hair_overlay, paint)
							appearance_paint_apply(gradient_overlay, paint, add_pixels = FALSE)

		if(hair_overlay.icon)
			standing += hair_overlay
			standing += gradient_overlay
	return standing

/// Разрешён ли расе выбранный стиль моргания.
/datum/species/proc/can_blink_style(style)
	if(!style)
		return FALSE
	if(!allowed_blink_styles)
		return (style in GLOB.blink_styles)
	return (style in allowed_blink_styles)

/datum/species/proc/handle_body(mob/living/carbon/human/H, block_recursive_calls = FALSE)
	H.remove_overlay(BODY_LAYER)

	var/list/standing = list()

	var/obj/item/bodypart/head/HD = H.get_bodypart(BODY_ZONE_HEAD)

	if(HD && !(HAS_TRAIT(H, TRAIT_HUSK)))
		// lipstick
		if(H.lip_style && (LIPS in species_traits))
			var/mutable_appearance/lip_overlay = mutable_appearance('icons/mob/lips.dmi', "lips_[H.lip_style]", -BODY_LAYER)
			lip_overlay.category = "HEAD"
			lip_overlay.color = H.lip_color

			if(OFFSET_LIPS in H.dna.species.offset_features)
				lip_overlay.pixel_x += H.dna.species.offset_features[OFFSET_LIPS][1]
				lip_overlay.pixel_y += H.dna.species.offset_features[OFFSET_LIPS][2]

			standing += lip_overlay

		// eyes
		// У видов с NOEYES глаза нарисованы прямо в спрайте головы, но веки для моргания всё равно нужны.
		var/hide_eye_overlay = (NOEYES in species_traits)
		var/obj/item/organ/eyes/eyes_organ = H.getorganslot(ORGAN_SLOT_EYES)
		var/has_eyes = eyes_organ || HAS_TRAIT(H, TRAIT_DULLAHAN) // if they are a dullahan just assume eyes exist
		if(!has_eyes)
			if(!hide_eye_overlay)
				standing += mutable_appearance('icons/mob/eyes.dmi', "eyes_missing", -BODY_LAYER)
		else
			var/left_state = DEFAULT_LEFT_EYE_STATE
			var/right_state = DEFAULT_RIGHT_EYE_STATE
			if(eye_type in GLOB.eye_types)
				left_state = "[eye_type]_left_eye"
				right_state = "[eye_type]_right_eye"
			/*BLUEMOON REMOVAL START - EYES
			var/mutable_appearance/left_eye = mutable_appearance('icons/mob/eyes.dmi', left_state, -BODY_LAYER)
			var/mutable_appearance/right_eye = mutable_appearance('icons/mob/eyes.dmi', right_state, -BODY_LAYER)
			BLUEMOON REMOVAL END - EYES*/
			//BLUEMON ADD - EYES. Это грубый костыль, чтобы не нужно было изменять оригинальный dmi файл
			var/eye_icon = 'modular_bluemoon/icons/mob/eyes.dmi' // Bluemoon EDIT
			if(eye_type == "vox") // Bluemoon ADD: Donor eye sockets use their own positions; the colors remain editable.
				eye_icon = get_vox_body_model_eye_icon(H, HD) || eye_icon
			var/mutable_appearance/left_eye = mutable_appearance(eye_icon, left_state, -BODY_LAYER)
			var/mutable_appearance/right_eye = mutable_appearance(eye_icon, right_state, -BODY_LAYER)
			//BLUEMON END - EYES. Туда скопированы оригинальные глаза. Если сплюрт добавит новые, нужно добавить их и сюда.
			//bro tip: можно сделать так, чтобы если не находил глаза в оригинале, ссылался на новый файл. Но автору не хватило сил
			left_eye.category = "HEAD"
			right_eye.category = "HEAD"
			var/eyelid_color = eyes_organ?.eyelid_color
			if(length(eyelid_color))
				eyelid_color = "#[eyelid_color]"
			else
				eyelid_color = HD.get_eyelid_color()
			if(!length(eyelid_color))
				// У синтетиков и видов без тона кожи цвет век всё равно нужен, иначе моргание молча отключается.
				eyelid_color = SKINTONE2HEX(H.skin_tone)
			if(!length(eyelid_color))
				eyelid_color = "#ffffff"
			// Глаза закрыты, когда носитель без сознания или мёртв.
			var/eyes_closed = eyes_organ?.blink_animation && H.stat >= UNCONSCIOUS
			if(eyes_closed)
				// Затемнённый цвет кожи читается как опущенное веко.
				var/list/closed_color = rgb2num(eyelid_color)
				left_eye.color = rgb(closed_color[1] * 0.85, closed_color[2] * 0.85, closed_color[3] * 0.85)
				right_eye.color = left_eye.color
			else if((EYECOLOR in species_traits) && has_eyes)
				left_eye.color = "#[H.left_eye_color]"
				right_eye.color = "#[H.right_eye_color]"
			if(OFFSET_EYES in offset_features)
				left_eye.pixel_x += offset_features[OFFSET_EYES][1]
				left_eye.pixel_y += offset_features[OFFSET_EYES][2]
				right_eye.pixel_x += offset_features[OFFSET_EYES][1]
				right_eye.pixel_y += offset_features[OFFSET_EYES][2]
			if(!hide_eye_overlay || (eyes_closed && !eyes_organ.clothing_hides_eyes()))
				standing += left_eye
				standing += right_eye
			if(eyes_organ && !eyes_closed)
				var/list/eyelids = eyes_organ.get_eyelid_overlays(H, left_eye, right_eye, eyelid_color)
				if(LAZYLEN(eyelids))
					standing += eyelids
			else if(eyes_organ)
				eyes_organ.clear_eyelids(H)
			// Свечение глаз — pixel-accurate glow copying the eye's exact icon/state/pixels
			// via emissive_copy (BlueMoon white emissive convention against the lighting mask)
			if(!hide_eye_overlay && !eyes_closed && has_emissive_part(H.dna?.features, "eyes"))
				standing += emissive_copy(left_eye, offset_spokesman = H)
				standing += emissive_copy(right_eye, offset_spokesman = H)

	if(H.nail_style && H.get_num_arms(FALSE))
		var/mutable_appearance/nail_overlay = mutable_appearance('modular_splurt/icons/mobs/nails.dmi', "nails", -NAIL_POLISH_LAYER)
		nail_overlay.color = H.nail_color
		standing += nail_overlay

	if(standing.len)
		H.overlays_standing[BODY_LAYER] = standing

	H.apply_overlay(BODY_LAYER)
	handle_mutant_bodyparts(H, null, block_recursive_calls)

// MARK: handle_mutant_bodyparts
/datum/species/proc/handle_mutant_bodyparts(mob/living/carbon/human/H, forced_colour, block_recursive_calls = FALSE, edit_part, list/editable)
	H.cleanup_overlays()
	if(!length(mutant_bodyparts))
		return
	var/tauric = H.have_tauric_body()
	var/obj/item/clothing/neck_cloak = H.wear_neck
	var/obj/item/clothing/suit_cloak = H.wear_suit
	var/list/relevant_layers = list()
	var/list/dna_feature_as_text_string = list()
	for(var/mutant_part in mutant_bodyparts)
		if((istype(neck_cloak) && neck_cloak.conceals_mutant_part(mutant_part)) || (istype(suit_cloak) && suit_cloak.conceals_mutant_part(mutant_part)))
			continue
		var/datum/sprite_accessory/accessory = visible_accessory(H, mutant_part, tauric)
		if(!accessory)
			continue
		for(var/layer in accessory.relevant_layers)
			LAZYADD(relevant_layers["[layer]"], accessory)
		dna_feature_as_text_string[accessory] = mutant_part

	var/static/list/layer_text = list(
		"[BODY_BEHIND_LAYER]" = "BEHIND",
		"[BODY_ADJ_LAYER]" = "ADJ",
		"[BODY_ADJ_UPPER_LAYER]" = "ADJUP",
		"[BODY_FRONT_LAYER]" = "FRONT",
		"[HORNS_LAYER]" = "HORNS",
		)

	var/g = (H.dna.features["body_model"] == FEMALE) ? "f" : "m"
	var/husk = HAS_TRAIT(H, TRAIT_HUSK)
	var/list/paintings = !husk && !forced_colour ? H.dna.features["appearance_paint"] : null
	var/list/expanded_parts = length(paintings) ? list() : null
	for(var/layer in relevant_layers)
		var/list/standing = list()
		var/layertext = layer_text[layer]
		if(!layertext) //shouldn't happen
			stack_trace("invalid layer '[layer]' found in the list of relevant layers on species.handle_mutant_bodyparts().")
			continue
		var/layernum = text2num(layer)
		for(var/bodypart in relevant_layers[layer])
			var/datum/sprite_accessory/S = bodypart
			var/part_layer = isnull(S.overlay_layer) ? -layernum : S.overlay_layer
			if(S.overlay_layer_offsets)
				part_layer += (S.overlay_layer_offsets[layertext] || 0)
			var/mutable_appearance/accessory_overlay = mutable_appearance(S.icon, layer = part_layer)
			accessory_overlay.category = S.mutable_category
			bodypart = S.mutant_part_string || dna_feature_as_text_string[S]
			var/paint_part = dna_feature_as_text_string[S]
			paint_part = GLOB.mutant_transform_list[paint_part] || paint_part
			var/list/paint = paintings?[paint_part]
			if(paint && !appearance_paint_matches(paint, H, H.dna.features[paint_part]))
				paint = null
			var/list/capture = edit_part == paint_part ? editable : null
			var/wing_color = H.dna.features[GLOB.colored_mutant_parts[bodypart]] || H.dna.features["wings_color"]
			if(S.gender_specific)
				accessory_overlay.icon_state = "[g]_[bodypart]_[S.icon_state]_[layertext]"
			else
				accessory_overlay.icon_state = "m_[bodypart]_[S.icon_state]_[layertext]"
			var/datum/sprite_accessory/taur/severed_taur
			if(bodypart == "taur" && HAS_TRAIT(H, TRAIT_NAGA_ANATOMY) && !H.get_bodypart(BODY_ZONE_L_LEG))
				var/datum/sprite_accessory/taur/taur = S
				// Без настроенного состояния сохраняем все исходные слои тавра.
				if(taur.severed_body_state)
					severed_taur = taur
					accessory_overlay.icon_state = "[S.gender_specific ? g : "m"]_taur_[taur.severed_body_state]_[layertext]"
			if(S.center)
				accessory_overlay = center_image(accessory_overlay, S.dimension_x, S.dimension_y)
			var/advanced_color_system = (H.dna.features["color_scheme"] == ADVANCED_CHARACTER_COLORING)

			var/mutant_string = S.mutant_part_string || bodypart
			if(mutant_string == "tailwag")
				mutant_string = "tail"
			var/emissive_part = mutant_string || GLOB.mutant_transform_list[bodypart] || bodypart
			var/glowing = !husk && has_emissive_part(H.dna.features, emissive_part)
			var/primary_string = advanced_color_system ? "[mutant_string]_primary" : "mcolor"
			var/secondary_string = advanced_color_system ? "[mutant_string]_secondary" : "mcolor2"
			var/tertiary_string = advanced_color_system ? "[mutant_string]_tertiary" : "mcolor3"
			// Запасные цвета относятся только к текущему слою и не дописываются в ДНК.
			var/primary_color = accessory_primary_color(H, mutant_string, primary_string, advanced_color_system)
			var/secondary_color = H.dna.features[secondary_string] || H.dna.features["mcolor2"] || "FFFFFF"
			var/tertiary_color = H.dna.features[tertiary_string] || H.dna.features["mcolor3"] || "FFFFFF"

			if(!husk)
				if(!forced_colour && S.do_colouration)
					switch(S.color_src)
						if(SKINTONE)
							accessory_overlay.color = SKINTONE2HEX(H.skin_tone)
						if(MUTCOLORS)
							if(fixed_mut_color)
								accessory_overlay.color = "#[fixed_mut_color]"
							else
								accessory_overlay.color = "#[primary_color]"
						if(MUTCOLORS2)
							if(fixed_mut_color2)
								accessory_overlay.color = "#[fixed_mut_color2]"
							else
								accessory_overlay.color = "#[primary_color]"
						if(MUTCOLORS3)
							if(fixed_mut_color3)
								accessory_overlay.color = "#[fixed_mut_color3]"
							else
								accessory_overlay.color = "#[primary_color]"

						if(MATRIXED)
							// В обычной схеме такие аксессуары используют свой отдельный цвет.
							var/legacy_matrix_color
							if(!advanced_color_system && S.use_advanced_matrix_palette)
								var/legacy_color_key = GLOB.colored_mutant_parts[bodypart]
								if(legacy_color_key)
									legacy_matrix_color = H.dna.features[legacy_color_key]
							var/list/accessory_colorlist = list()
							if(S.matrixed_sections == MATRIX_RED || S.matrixed_sections == MATRIX_RED_GREEN || S.matrixed_sections == MATRIX_RED_BLUE || S.matrixed_sections == MATRIX_ALL)
								accessory_colorlist += husk ? ReadRGB("#a3a3a3") : ReadRGB("[legacy_matrix_color || primary_color]00")
							else
								accessory_colorlist += husk ? ReadRGB("#a3a3a3") : ReadRGB("00000000")
							if(S.matrixed_sections == MATRIX_GREEN || S.matrixed_sections == MATRIX_RED_GREEN || S.matrixed_sections == MATRIX_GREEN_BLUE || S.matrixed_sections == MATRIX_ALL)
								accessory_colorlist += husk ? ReadRGB("#a3a3a3") : ReadRGB("[legacy_matrix_color || secondary_color]00")
							else
								accessory_colorlist += husk ? ReadRGB("#a3a3a3") : ReadRGB("00000000")
							if(S.matrixed_sections == MATRIX_BLUE || S.matrixed_sections == MATRIX_RED_BLUE || S.matrixed_sections == MATRIX_GREEN_BLUE || S.matrixed_sections == MATRIX_ALL)
								accessory_colorlist += husk ? ReadRGB("#a3a3a3") : ReadRGB("[legacy_matrix_color || tertiary_color]00")
							else
								accessory_colorlist += husk ? ReadRGB("#a3a3a3") : ReadRGB("00000000")
							accessory_colorlist += husk ? list(0, 0, 0) : list(0, 0, 0, hair_alpha)
							for(var/index in 1 to accessory_colorlist.len)
								accessory_colorlist[index] /= 255
							accessory_overlay.color = list(accessory_colorlist)

						if(HAIR)
							if(hair_color == "mutcolor")
								accessory_overlay.color = "#[H.dna.features["mcolor"]]"
							else
								accessory_overlay.color = "#[H.hair_color]"
						if(FACEHAIR)
							accessory_overlay.color = "#[H.facial_hair_color]"
						if(EYECOLOR)
							accessory_overlay.color = "#[H.left_eye_color]"
						if(HORNCOLOR)
							accessory_overlay.color = "#[H.dna.features["horns_color"]]"
						if(WINGCOLOR)
							accessory_overlay.color = "#[wing_color]"
				else
					accessory_overlay.color = forced_colour
			else
				if(bodypart == "ears")
					accessory_overlay.icon_state = "m_ears_none_[layertext]"
				if(bodypart == "tail")
					accessory_overlay.icon_state = "m_tail_husk_[layertext]"
				if(S.color_src == MATRIXED)
					var/list/accessory_colorlist = list()
					accessory_colorlist += husk ? ReadRGB("#a3a3a3") : ReadRGB("[primary_color]00")
					accessory_colorlist += husk ? ReadRGB("#a3a3a3") : ReadRGB("[secondary_color]00")
					accessory_colorlist += husk ? ReadRGB("#a3a3a3") : ReadRGB("[tertiary_color]00")
					accessory_colorlist += husk ? list(0, 0, 0) : list(0, 0, 0, hair_alpha)
					for(var/index in 1 to accessory_colorlist.len)
						accessory_colorlist[index] /= 255
					accessory_overlay.color = list(accessory_colorlist)

			if(OFFSET_MUTPARTS in H.dna.species.offset_features)
				accessory_overlay.pixel_x += H.dna.species.offset_features[OFFSET_MUTPARTS][1]
				accessory_overlay.pixel_y += H.dna.species.offset_features[OFFSET_MUTPARTS][2]

// MARK: добавление оверлея
			if(capture || paint)
				appearance_paint_accessory_layer(accessory_overlay, paint_part, paint, expanded_parts, capture)
			update_overlay_by_key(mutant_string, H, accessory_overlay)
			var/mutable_appearance/upper_limbs_overlay = S.get_upper_limbs_overlay(accessory_overlay, H)
			if(upper_limbs_overlay)
				standing += upper_limbs_overlay
			standing += accessory_overlay
			if(glowing)
				standing += emissive_copy(accessory_overlay, offset_spokesman = H)

			var/extra_state = severed_taur ? severed_taur.severed_body_extra_state : (S.extra ? S.icon_state : null)
			var/matrixed_severed_state = severed_taur?.get_matrixed_severed_state(H)
			if(matrixed_severed_state)
				extra_state = matrixed_severed_state
			if(severed_taur ? !!extra_state : S.extra) // Для обычного тавра сохраняем исходное условие extra.
				var/mutable_appearance/extra_accessory_overlay = mutable_appearance(S.icon, layer = part_layer)
				extra_accessory_overlay.category = S.mutable_category
				if(S.gender_specific)
					extra_accessory_overlay.icon_state = "[g]_[bodypart]_extra_[extra_state]_[layertext]"
				else
					extra_accessory_overlay.icon_state = "m_[bodypart]_extra_[extra_state]_[layertext]"
				if(S.center)
					extra_accessory_overlay = center_image(extra_accessory_overlay, S.dimension_x, S.dimension_y)

				var/extra_color_src = S.extra_color_src
				if(matrixed_severed_state)
					// Используем ту же окраску, включая принудительный цвет и эффекты основы культи.
					extra_accessory_overlay.color = accessory_overlay.color
					extra_color_src = NONE
				else if(severed_taur && !isnull(severed_taur.severed_body_extra_color_src))
					extra_accessory_overlay.color = severed_taur.get_severed_color(H, severed_taur.severed_body_extra_color_src)
					extra_color_src = NONE
				switch(extra_color_src) // Обычные слои сохраняют прежнюю схему окрашивания.
					if(MUTCOLORS)
						if(fixed_mut_color)
							extra_accessory_overlay.color = "#[fixed_mut_color]"
						else
							extra_accessory_overlay.color = "#[secondary_color]"
					if(MUTCOLORS2)
						if(fixed_mut_color2)
							extra_accessory_overlay.color = "#[fixed_mut_color2]"
						else
							extra_accessory_overlay.color = "#[secondary_color]"
					if(MUTCOLORS3)
						if(fixed_mut_color3)
							extra_accessory_overlay.color = "#[fixed_mut_color3]"
						else
							extra_accessory_overlay.color = "#[secondary_color]"
					if(HAIR)
						if(hair_color == "mutcolor")
							extra_accessory_overlay.color = "#[H.dna.features["mcolor3"]]"
						else
							extra_accessory_overlay.color = "#[H.hair_color]"
					if(FACEHAIR)
						extra_accessory_overlay.color = "#[H.facial_hair_color]"
					if(EYECOLOR)
						extra_accessory_overlay.color = "#[H.left_eye_color]"

					if(HORNCOLOR)
						extra_accessory_overlay.color = "#[H.dna.features["horns_color"]]"
					if(WINGCOLOR)
						extra_accessory_overlay.color = "#[wing_color]"

				if(OFFSET_MUTPARTS in H.dna.species.offset_features)
					extra_accessory_overlay.pixel_x += H.dna.species.offset_features[OFFSET_MUTPARTS][1]
					extra_accessory_overlay.pixel_y += H.dna.species.offset_features[OFFSET_MUTPARTS][2]

				if(capture || paint)
					appearance_paint_accessory_layer(extra_accessory_overlay, paint_part, paint, expanded_parts, capture)
				update_overlay_by_key(mutant_string, H, extra_accessory_overlay)
				standing += extra_accessory_overlay
				if(glowing)
					standing += emissive_copy(extra_accessory_overlay, offset_spokesman = H)

			var/extra2_state = severed_taur ? severed_taur.severed_body_extra2_state : (S.extra2 ? S.icon_state : null)
			if(severed_taur ? !!extra2_state : S.extra2) // Для обычного тавра сохраняем исходное условие extra2.
				var/mutable_appearance/extra2_accessory_overlay = mutable_appearance(S.icon, layer = part_layer)
				extra2_accessory_overlay.category = S.mutable_category
				if(S.gender_specific)
					extra2_accessory_overlay.icon_state = "[g]_[bodypart]_extra2_[extra2_state]_[layertext]"
				else
					extra2_accessory_overlay.icon_state = "m_[bodypart]_extra2_[extra2_state]_[layertext]"
				if(S.center)
					extra2_accessory_overlay = center_image(extra2_accessory_overlay, S.dimension_x, S.dimension_y)

				var/extra2_color_src = S.extra2_color_src
				if(severed_taur && !isnull(severed_taur.severed_body_extra2_color_src))
					extra2_accessory_overlay.color = severed_taur.get_severed_color(H, severed_taur.severed_body_extra2_color_src)
					extra2_color_src = NONE
				switch(extra2_color_src) // Обычные слои сохраняют прежнюю схему окрашивания.
					if(MUTCOLORS)
						if(fixed_mut_color)
							extra2_accessory_overlay.color = "#[fixed_mut_color]"
						else
							extra2_accessory_overlay.color = "#[tertiary_color]"
					if(MUTCOLORS2)
						if(fixed_mut_color2)
							extra2_accessory_overlay.color = "#[fixed_mut_color2]"
						else
							extra2_accessory_overlay.color = "#[tertiary_color]"
					if(MUTCOLORS3)
						if(fixed_mut_color3)
							extra2_accessory_overlay.color = "#[fixed_mut_color3]"
						else
							extra2_accessory_overlay.color = "#[tertiary_color]"
					if(HAIR)
						if(hair_color == "mutcolor3")
							extra2_accessory_overlay.color = "#[H.dna.features["mcolor"]]"
						else
							extra2_accessory_overlay.color = "#[H.hair_color]"
					if(HORNCOLOR)
						extra2_accessory_overlay.color = "#[H.dna.features["horns_color"]]"
					if(WINGCOLOR)
						extra2_accessory_overlay.color = "#[wing_color]"

				if(OFFSET_MUTPARTS in H.dna.species.offset_features)
					extra2_accessory_overlay.pixel_x += H.dna.species.offset_features[OFFSET_MUTPARTS][1]
					extra2_accessory_overlay.pixel_y += H.dna.species.offset_features[OFFSET_MUTPARTS][2]

				if(capture || paint)
					appearance_paint_accessory_layer(extra2_accessory_overlay, paint_part, paint, expanded_parts, capture)
				update_overlay_by_key(mutant_string, H, extra2_accessory_overlay)
				standing += extra2_accessory_overlay
				if(glowing)
					standing += emissive_copy(extra2_accessory_overlay, offset_spokesman = H)

		H.overlays_standing[layernum] = standing
	H.add_all_overlays()
	if(!block_recursive_calls)
		var/datum/component/dullahan/D = H.GetComponent(/datum/component/dullahan)
		if(D && D.dullahan_head)
			D.dullahan_head.update_appearance()

////////////////
//Tail Wagging//
////////////////

#define WAGGING_START "wag_start"
#define WAGGING_STOP "wag_stop"

/datum/species/proc/can_wag_tail(mob/living/carbon/human/H)
	if(!tail_type || !wagging_type)
		return FALSE
	// BLUEMOON ADD START - проверка наличия wag-спрайта, иначе хвост без анимации (напр. Shadekin Big and Fluffy) пропадает при вилянии
	if(is_wagging_tail())
		return TRUE
	if(H && H.dna && H.dna.features)
		var/tail_name = H.dna.features[tail_type]
		if(tail_name && tail_name != "None")
			var/list/animated_list = GLOB.mutant_reference_list[wagging_type]
			if(!animated_list || !(tail_name in animated_list))
				return FALSE
	// BLUEMOON ADD END
	return mutant_bodyparts[tail_type] || mutant_bodyparts[wagging_type]

/datum/species/proc/is_wagging_tail(mob/living/carbon/human/H)
	return mutant_bodyparts[wagging_type]

/// Replaces an associative key in mutant_bodyparts in-place, keeping its original position.
/// handle_mutant_bodyparts decides intra-layer overlay draw order from the iteration order of
/// mutant_bodyparts (every part in a layer shares the same numeric layer, so later entries draw
/// on top). A plain delete+add would move the tail entry to the end of the list, past insect_wings,
/// flipping the wagging tail in front of the wings. Renaming in place preserves draw order.
/// Returns TRUE if the key was found and replaced.
/datum/species/proc/swap_mutant_bodypart_key(old_key, new_key)
	if(!(old_key in mutant_bodyparts))
		return FALSE
	var/list/rebuilt = list()
	for(var/key in mutant_bodyparts)
		if(key == old_key)
			rebuilt[new_key] = mutant_bodyparts[old_key]
		else
			rebuilt[key] = mutant_bodyparts[key]
	mutant_bodyparts = rebuilt
	return TRUE

/datum/species/proc/start_wagging_tail(mob/living/carbon/human/H)
	if(tail_type && wagging_type)
		// BLUEMOON ADD START - не начинаем виляние без wag-спрайта, иначе хвост исчезнет до остановки через эмоут
		if(H && H.dna && H.dna.features)
			var/tail_name = H.dna.features[tail_type]
			if(tail_name && tail_name != "None")
				var/list/animated_list = GLOB.mutant_reference_list[wagging_type]
				if(!animated_list || !(tail_name in animated_list))
					return
		// BLUEMOON ADD END
		if(mutant_bodyparts[tail_type])
			swap_mutant_bodypart_key(tail_type, wagging_type)
			if(tail_type == "tail_lizard") //special lizard thing
				swap_mutant_bodypart_key("spines", "waggingspines")
			H.update_body()


/datum/species/proc/stop_wagging_tail(mob/living/carbon/human/H)
	if(tail_type && wagging_type)
		if(mutant_bodyparts[wagging_type])
			swap_mutant_bodypart_key(wagging_type, tail_type)
			if(tail_type == "tail_lizard") //special lizard thing
				swap_mutant_bodypart_key("waggingspines", "spines")
			H.update_body()

#undef HAIR_GRADIENT_ICON_CACHE_MAX
#undef HAIR_GRADIENT_ICON_CACHE_EVICT
