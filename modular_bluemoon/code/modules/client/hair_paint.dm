/// Canonical BYOND directions, represented as keys in the TGUI payload and the save.
/proc/hair_paint_directions()
	var/static/list/directions = list("[SOUTH]", "[WEST]", "[NORTH]", "[EAST]")
	return directions

/proc/hair_paint_canvas()
	// Keep earlier hair and beard drawings anchored to the same 48×48 canvas.
	return list("width" = 48, "height" = 48, "x" = -8, "y" = -8)

/// Validate at the save boundary. Validated records are replaced wholesale, and may be shared by copies of DNA.
/proc/hair_paint_sanitize(list/paint, facial = FALSE)
	if(!islist(paint) || !istext(paint["style"]) || !istext(paint["species"]))
		return null
	var/list/styles = facial ? GLOB.facial_hair_styles_list : GLOB.hair_styles_list
	if(!styles[paint["style"]] || !ispath(text2path(paint["species"]), /datum/species))
		return null
	var/list/geometry = hair_paint_canvas()
	var/list/frames = appearance_paint_frames(paint["frames"], geometry["width"], geometry["height"], allow_legacy = TRUE)
	if(!frames)
		return null
	var/gradient = paint["gradient_style"]
	geometry += list(
		"style" = paint["style"],
		"species" = paint["species"],
		"base_color" = sanitize_hexcolor(paint["base_color"], 6),
		"gradient_style" = !facial && istext(gradient) && GLOB.hair_gradients_list[gradient] ? gradient : "None",
		"gradient_color" = sanitize_hexcolor(paint["gradient_color"], 6),
		"offset_x" = sanitize_integer(paint["offset_x"], -48, 48, 0),
		"offset_y" = sanitize_integer(paint["offset_y"], -48, 48, 0),
	)
	return appearance_paint_finish(geometry, frames)

/proc/hair_paint_matches_style(mob/living/carbon/human/character, list/paint, facial)
	return islist(paint) && paint["species"] == "[character.dna?.species?.type]" && paint["style"] == (facial ? character.facial_hair_style : character.hair_style)

/proc/hair_paint_get(mob/living/carbon/human/character, facial = FALSE)
	var/list/paint = character.dna?.features?[facial ? "facial_hair_paint" : "hair_paint"]
	if(!hair_paint_matches_style(character, paint, facial))
		return null
	var/color = lowertext(facial ? character.facial_hair_color : character.hair_color)
	// Identity blocks have only three digits; the stored paint keeps the original six.
	if(color != paint["base_color"] && !(length(color) == 3 && color == sanitize_hexcolor(paint["base_color"])))
		return null
	if(!facial && (paint["gradient_style"] != (character.grad_style || "None") || (character.grad_style && character.grad_style != "None" && paint["gradient_color"] != sanitize_hexcolor(character.grad_color, 6))))
		return null
	return paint

/// Copy the appearance alongside the identity portion of the genetic buffer, including an empty donor.
/proc/hair_paint_copy_features(list/source, list/destination)
	for(var/key in list("hair_paint", "facial_hair_paint"))
		var/list/paint = source?[key]
		if(paint)
			destination[key] = paint
		else
			destination -= key

/proc/hair_paint_capture(mob/living/carbon/character, list/buffer)
	if(!ishuman(character))
		return
	var/mob/living/carbon/human/human = character
	buffer["hair_paint"] = hair_paint_get(human)
	buffer["facial_hair_paint"] = hair_paint_get(human, TRUE)

/// Restores full colors and the hair gradient, which are not encoded in the old UI string.
/mob/living/carbon/human/proc/restore_hair_paint_appearance(check_identity_color = TRUE)
	var/list/hair = dna.features["hair_paint"]
	if(hair_paint_matches_style(src, hair, FALSE) && (!check_identity_color || hair_color == sanitize_hexcolor(hair["base_color"])))
		hair_color = hair["base_color"]
		grad_style = hair["gradient_style"]
		grad_color = hair["gradient_color"]
	var/list/beard = dna.features["facial_hair_paint"]
	if(hair_paint_matches_style(src, beard, TRUE) && (!check_identity_color || facial_hair_color == sanitize_hexcolor(beard["base_color"])))
		facial_hair_color = beard["base_color"]

/// Synchronize the two appearance blocks used when copying freshly painted hair.
/mob/living/carbon/human/proc/update_hair_paint_identity(facial)
	var/style = facial ? facial_hair_style : hair_style
	var/color = facial ? facial_hair_color : hair_color
	var/list/styles = facial ? GLOB.facial_hair_styles_list : GLOB.hair_styles_list
	dna.uni_identity = setblock(dna.uni_identity, facial ? DNA_FACIAL_HAIR_STYLE_BLOCK : DNA_HAIR_STYLE_BLOCK, construct_block(styles.Find(style), length(styles)))
	dna.uni_identity = setblock(dna.uni_identity, facial ? DNA_FACIAL_HAIR_COLOR_BLOCK : DNA_HAIR_COLOR_BLOCK, sanitize_hexcolor(color))

/// Avatar scanning copies painted layers without replacing the rest of the avatar's appearance.
/mob/living/carbon/human/proc/copy_painted_hair_from(mob/living/carbon/human/source)
	if(!dna?.species || dna.species.type != source.dna?.species?.type)
		return
	for(var/facial in list(FALSE, TRUE))
		var/paint_key = facial ? "facial_hair_paint" : "hair_paint"
		var/list/paint = hair_paint_get(source, facial)
		if(!paint)
			dna.features -= paint_key
			continue
		dna.features[paint_key] = paint
		if(facial)
			facial_hair_style = paint["style"]
			facial_hair_color = paint["base_color"]
		else
			hair_style = paint["style"]
			hair_color = paint["base_color"]
		update_hair_paint_identity(facial)
