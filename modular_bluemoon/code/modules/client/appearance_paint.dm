#define APPEARANCE_PAINT_PADDING 8
#define APPEARANCE_PAINT_MAX_SIDE 128
#define APPEARANCE_PAINT_EMPTY "------"
#define APPEARANCE_PAINT_ERASED "......"
#define APPEARANCE_PAINT_CACHE_LIMIT 128
#define GENITAL_PAINT_MAX_SPRITE_LENGTH 256

/// Stored in top-first rows. An empty cell keeps the native pixel; an erased cell clears it.
/proc/appearance_paint_frames(list/submitted, width, height, allow_legacy = FALSE)
	if(!islist(submitted) || length(submitted) != 4)
		return null
	var/static/regex/invalid_character = regex(@"[^0-9a-fA-F.-]")
	var/list/frames = list()
	var/row_length = width * 6
	for(var/direction in hair_paint_directions())
		var/input_frame = submitted[direction]
		var/list/rows = list()
		if(allow_legacy && istext(input_frame) && length(input_frame) == row_length * height)
			for(var/start in 1 to length(input_frame) step row_length)
				rows += copytext(input_frame, start, start + row_length)
		else if(islist(input_frame) && length(input_frame) <= height)
			var/list/input_rows = input_frame
			rows = input_rows.Copy()
		else
			return null
		for(var/y in 1 to length(rows))
			var/row = rows[y]
			if(!istext(row) || length(row) > row_length || length(row) % 6 || invalid_character.Find(row))
				return null
			var/last_pixel = 0
			for(var/start in 1 to length(row) step 6)
				var/cell = copytext(row, start, start + 6)
				if(cell == APPEARANCE_PAINT_EMPTY)
					continue
				if(cell != APPEARANCE_PAINT_ERASED && (findtext(cell, "-") || findtext(cell, ".")))
					return null
				last_pixel = start + 5
			rows[y] = lowertext(copytext(row, 1, last_pixel + 1))
		while(length(rows) && !length(rows[length(rows)]))
			rows.len--
		frames[direction] = rows
	return frames

/// Only nonempty drawings need a save record or a generated sprite.
/proc/appearance_paint_finish(list/paint, list/frames)
	for(var/direction in frames)
		if(length(frames[direction]))
			paint["frames"] = frames
			paint["hash"] = md5(json_encode(paint))
			return paint
	return null

/proc/appearance_paint_geometry(width, height, x, y)
	if(!isnum(width) || width != round(width) || !ISINRANGE(width, 1, APPEARANCE_PAINT_MAX_SIDE))
		return null
	if(!isnum(height) || height != round(height) || !ISINRANGE(height, 1, APPEARANCE_PAINT_MAX_SIDE))
		return null
	if(!isnum(x) || x != round(x) || abs(x) > APPEARANCE_PAINT_MAX_SIDE || !isnum(y) || y != round(y) || abs(y) > APPEARANCE_PAINT_MAX_SIDE)
		return null
	if(x > 0 || y > 0 || x + width < world.icon_size || y + height < world.icon_size)
		return null
	return list("width" = width, "height" = height, "x" = x, "y" = y)

/proc/appearance_paint_layer_frame(image/original, direction, frame_number = 1)
	var/source_dir = original.dir && original.dir != SOUTH ? original.dir : direction
	var/icon/frame
	if(icon_exists(original.icon, original.icon_state))
		if(source_dir != SOUTH && !icon_state_has_directional_frames(original.icon, original.icon_state))
			source_dir = SOUTH
		frame = icon(original.icon, original.icon_state, source_dir, frame_number, FALSE)
	else
		frame = icon('icons/blanks/32x32.dmi', "nothing")
	if(islist(original.color))
		var/list/color_matrix = original.color
		if(length(color_matrix) == 1 && islist(color_matrix[1]))
			color_matrix = color_matrix[1]
		if(length(color_matrix) == 16)
			color_matrix = color_matrix.Copy()
			color_matrix += list(0, 0, 0, 0)
		if(length(color_matrix) == 12 || length(color_matrix) == 20)
			frame.MapColors(arglist(color_matrix))
	else if(original.color)
		frame.Blend(original.color, ICON_MULTIPLY)
	return frame

/// Animation timing is only looked up for a source that actually receives paint.
/proc/appearance_paint_animation(icon_file, icon_state)
	var/file_name = "[icon_file]"
	if(!findtext(file_name, ".dmi", -4))
		return null
	var/static/list/cache = list()
	var/list/states = cache[file_name]
	if(!islist(states))
		states = list()
		var/raw = RUSTG_CALL(RUST_G, "dmi_read_metadata")(file_name)
		var/list/metadata = copytext(raw, 1, 2) == "{" ? safe_json_decode(raw, null) : null
		for(var/list/state as anything in metadata?["states"])
			if(!state["movement"] && state["frames"] > 1)
				states[state["name"]] = state
		cache[file_name] = states
	return states[icon_state]

/// Mutates the freshly created appearance. Only the accessory's main layer adds new pixels;
/// secondary layers can still recolor or erase their native pixels at the same coordinates.
/proc/appearance_paint_apply(image/original, list/paint, add_pixels = TRUE)
	if(!paint || !original?.icon || !original.alpha)
		return
	var/static/list/icon_cache = list()
	var/color_key = islist(original.color) ? json_encode(original.color) : original.color
	var/key = "[paint["hash"]]|[original.icon]|[original.icon_state]|[original.dir]|[color_key]|[original.pixel_x]|[original.pixel_y]|[add_pixels]"
	var/list/cached = icon_cache[key]
	if(!cached || cached[4] != original.icon)
		try
			cached = appearance_paint_render(original, paint, add_pixels)
			cached[1] = fcopy_rsc(cached[1])
			icon_cache[key] = cached
			if(length(icon_cache) > APPEARANCE_PAINT_CACHE_LIMIT)
				icon_cache.Cut(1, APPEARANCE_PAINT_CACHE_LIMIT / 4 + 1)
		catch(var/exception/error)
			note_icon_alloc_failure("попиксельный рисунок", error)
			return
	original.icon = cached[1]
	original.icon_state = ""
	original.pixel_x = cached[2]
	original.pixel_y = cached[3]
	original.color = null

/proc/appearance_paint_render(image/original, list/paint, add_pixels)
	var/list/frames = paint["frames"]
	var/left = original.pixel_x
	var/bottom = original.pixel_y
	var/icon/native = appearance_paint_layer_frame(original, SOUTH)
	var/right = left + native.Width()
	var/top = bottom + native.Height()
	if(add_pixels)
		left = min(left, paint["x"])
		bottom = min(bottom, paint["y"])
		right = max(right, paint["x"] + paint["width"])
		top = max(top, paint["y"] + paint["height"])
	var/expand = left != original.pixel_x || bottom != original.pixel_y || right - left != native.Width() || top - bottom != native.Height()
	var/list/animation = appearance_paint_animation(original.icon, original.icon_state)
	var/list/delays = animation?["delay"]
	var/frame_count = animation?["frames"] || 1
	var/icon/result = new
	for(var/direction in hair_paint_directions())
		var/dir = text2num(direction)
		for(var/frame_index in 1 to frame_count)
			var/icon/frame = dir == SOUTH && frame_index == 1 ? native : appearance_paint_layer_frame(original, dir, frame_index)
			if(expand)
				frame.Crop(left - original.pixel_x + 1, bottom - original.pixel_y + 1, right - original.pixel_x, top - original.pixel_y)
			var/list/rows = frames[direction]
			var/icon/erase_mask = null
			for(var/y in 1 to length(rows))
				var/pixel_y = paint["y"] + paint["height"] - y - bottom + 1
				if(!ISINRANGE(pixel_y, 1, top - bottom))
					continue
				var/row = rows[y]
				var/pixel_x = paint["x"] - left + 1
				for(var/index in 1 to length(row) step 6)
					var/cell = copytext(row, index, index + 6)
					if(cell != APPEARANCE_PAINT_EMPTY && ISINRANGE(pixel_x, 1, right - left))
						if(cell == APPEARANCE_PAINT_ERASED)
							// Белое поле сохраняет исходную альфу, чёрные точки станут отверстиями.
							if(!erase_mask)
								erase_mask = icon('icons/blanks/32x32.dmi', "nothing")
								erase_mask.Crop(1, 1, right - left, top - bottom)
								erase_mask.DrawBox("#ffffff", 1, 1, right - left, top - bottom)
							erase_mask.DrawBox("#000000", pixel_x, pixel_y)
						else
							var/original_pixel = frame.GetPixel(pixel_x, pixel_y)
							var/present = original_pixel && copytext(original_pixel, 8) != "00"
							if(present || add_pixels)
								var/alpha = present ? (copytext(original_pixel, 8) || "ff") : "ff"
								frame.DrawBox("#[cell][alpha]", pixel_x, pixel_y)
					pixel_x++
			if(erase_mask)
				erase_mask.SwapColor("#000000", null)
				frame.AddAlphaMask(erase_mask)
			var/delay = frame_index <= length(delays) ? delays[frame_index] : null
			result.Insert(frame, "", dir, frame_index, FALSE, delay = delay)
	return list(result, left, bottom, original.icon)

/// Include the tile and the actual native sprite sizes, with room around them for new pixels.
/proc/appearance_paint_canvas(list/layers)
	var/left = -APPEARANCE_PAINT_PADDING
	var/bottom = -APPEARANCE_PAINT_PADDING
	var/right = world.icon_size + APPEARANCE_PAINT_PADDING
	var/top = world.icon_size + APPEARANCE_PAINT_PADDING
	for(var/image/layer as anything in layers)
		var/icon/frame = appearance_paint_layer_frame(layer, SOUTH)
		left = min(left, layer.pixel_x - APPEARANCE_PAINT_PADDING)
		bottom = min(bottom, layer.pixel_y - APPEARANCE_PAINT_PADDING)
		right = max(right, layer.pixel_x + frame.Width() + APPEARANCE_PAINT_PADDING)
		top = max(top, layer.pixel_y + frame.Height() + APPEARANCE_PAINT_PADDING)
	return appearance_paint_geometry(right - left, top - bottom, left, bottom)

/// Packed RGBA rows keep the 96-pixel wing previews small enough for TGUI.
/proc/appearance_paint_preview_rows(icon/source, width, height)
	var/list/rows = list()
	for(var/y in height to 1 step -1)
		var/list/row = new /list(width)
		for(var/x in 1 to width)
			var/pixel = source.GetPixel(x, y)
			row[x] = length(pixel) == 7 ? "[copytext(pixel, 2)]ff" : (copytext(pixel, 2) || "00000000")
		rows += row.Join()
	return rows

/proc/appearance_paint_sprite_rows(list/layers, direction, list/geometry)
	var/icon/canvas = icon('icons/blanks/32x32.dmi', "nothing")
	var/width = geometry["width"]
	var/height = geometry["height"]
	canvas.Crop(1, 1, width, height)
	for(var/image/layer as anything in layers)
		var/icon/frame = appearance_paint_layer_frame(layer, direction)
		if(layer.alpha < 255)
			frame.Blend(rgb(255, 255, 255, layer.alpha), ICON_MULTIPLY)
		var/x = geometry["x"] - layer.pixel_x + 1
		var/y = geometry["y"] - layer.pixel_y + 1
		frame.Crop(x, y, x + width - 1, y + height - 1)
		canvas.Blend(frame, ICON_OVERLAY)
	return appearance_paint_preview_rows(canvas, width, height)

/proc/appearance_paint_layer_order(image/left, image/right)
	return left.layer - right.layer

/proc/appearance_paint_body_rows(image/subject, direction, list/geometry)
	var/list/offsets = list()
	var/icon/body = getFlatIcon(subject, defdir = direction, no_anim = TRUE, icon_offsets = offsets)
	if(!isicon(body))
		return null
	var/x = offsets["x"] + geometry["x"] + 1
	var/y = offsets["y"] + geometry["y"] + 1
	body.Crop(x, y, x + geometry["width"] - 1, y + geometry["height"] - 1)
	return appearance_paint_preview_rows(body, geometry["width"], geometry["height"])

/proc/appearance_paint_accessory_parts()
	var/static/list/parts = list(
		"horns", "ears", "mam_ears", "snout", "mam_snouts", "xenohead",
		"tail_human", "tail_lizard", "mam_tail", "xenotail", "taur",
		"deco_wings", "wings", "insect_wings", "insect_markings",
	)
	return parts

/proc/appearance_paint_accessory_layer(image/sprite, part, list/paint, list/expanded_parts, list/editable)
	if(!icon_exists(sprite.icon, sprite.icon_state))
		return
	if(editable)
		editable += sprite
		return
	var/add_pixels = !(part in expanded_parts)
	if(add_pixels)
		expanded_parts += part
	appearance_paint_apply(sprite, paint, add_pixels)

/proc/appearance_paint_matches(list/paint, mob/living/carbon/human/character, style)
	// Рисунок привязан к виду и стилю части тела и сохраняется при смене пола или модели тела.
	return paint && paint["style"] == style && paint["species"] == "[character.dna.species.type]" && !appearance_paint_banned(resolve_mob_ban_ckey(character))

/proc/genital_paint_key(organ_slot, aroused)
	return aroused ? "[organ_slot]_aroused" : organ_slot

// Передний и задний слои одного спрайта используют общий рисунок.
/proc/genital_paint_state_prefix(state)
	return copytext(state, 1, findlasttext(state, "_") + 1)

/proc/apply_genital_paint(image/base, image/nipples, list/paint, source_icon)
	if(!icon_exists(base.icon, base.icon_state))
		return
	var/state_prefix = genital_paint_state_prefix(base.icon_state)
	// Рисунок привязан к исходному DMI даже при переносе профиля на передний слой.
	if(paint["sprite"] != "[source_icon]|[state_prefix]")
		return
	// Новые пиксели рисуем один раз. У тавров бывает только задний слой.
	var/add_pixels = base.layer == -GENITALS_FRONT_LAYER || !icon_exists(base.icon, "[state_prefix]FRONT")
	appearance_paint_apply(base, paint, add_pixels)
	if(nipples && icon_exists(nipples.icon, nipples.icon_state))
		appearance_paint_apply(nipples, paint, add_pixels = FALSE)

/proc/appearance_paint_record(list/paint, list/styles, genital = FALSE)
	if(!islist(paint) || !istext(paint["style"]) || !styles?[paint["style"]] || !istext(paint["species"]) || !ispath(text2path(paint["species"]), /datum/species))
		return null
	var/list/geometry = appearance_paint_geometry(paint["width"], paint["height"], paint["x"], paint["y"])
	if(!geometry)
		return null
	var/list/frames = appearance_paint_frames(paint["frames"], geometry["width"], geometry["height"])
	if(!frames)
		return null
	geometry["style"] = paint["style"]
	geometry["species"] = paint["species"]
	geometry["model"] = paint["model"] == FEMALE ? FEMALE : MALE
	if(genital)
		if(!istext(paint["sprite"]) || !ISINRANGE(length(paint["sprite"]), 1, GENITAL_PAINT_MAX_SPRITE_LENGTH))
			return null
		geometry["sprite"] = paint["sprite"]
	return appearance_paint_finish(geometry, frames)

/proc/appearance_paint_accessory_records(list/records)
	var/list/result = list()
	if(islist(records))
		for(var/part in appearance_paint_accessory_parts())
			var/list/paint = appearance_paint_record(records[part], GLOB.mutant_reference_list[part])
			if(paint)
				result[part] = paint
		var/list/shapes = genital_sprite_lists()
		for(var/organ_slot in shapes)
			var/list/paint = appearance_paint_record(records[organ_slot], shapes[organ_slot], genital = TRUE)
			if(paint)
				result[organ_slot] = paint
			var/key = genital_paint_key(organ_slot, TRUE)
			var/list/aroused = appearance_paint_record(records[key], shapes[organ_slot], genital = TRUE)
			if(aroused)
				var/datum/sprite_accessory/accessory = shapes[organ_slot][aroused["style"]]
				if(accessory.alt_aroused)
					result[key] = aroused
	return result

/// Body marking entries own their drawing, so reordering or removing a row carries its art with it.
/proc/appearance_paint_copy_markings(list/entries, include_paint = TRUE, validate = FALSE)
	if(!islist(entries))
		return entries
	var/list/result = list()
	for(var/list/entry as anything in entries)
		if(!islist(entry) || length(entry) < 2)
			continue
		var/list/copy = entry.Copy(1, min(length(entry) + 1, 5))
		if(length(copy) >= 3 && islist(copy[3]))
			var/list/colors = copy[3]
			copy[3] = colors.Copy()
		if(include_paint && length(entry) >= 5)
			var/list/paint = validate ? appearance_paint_record(entry[5], GLOB.mam_body_markings_list) : entry[5]
			if(paint)
				copy.len = 5
				copy[5] = paint
		result += list(copy)
	return result

/// Cache invalidation must see new art before update_limb() rebuilds its cached marking rows.
/proc/appearance_paint_marking_hashes(list/entries)
	var/list/hashes
	if(!islist(entries))
		return null
	for(var/list/entry as anything in entries)
		if(islist(entry) && length(entry) >= 5)
			var/list/paint = entry[5]
			if(paint)
				LAZYADD(hashes, "[entry[1]]/[entry[2]]/[paint["hash"]]")
	return hashes?.Join(";")

#undef APPEARANCE_PAINT_PADDING
#undef APPEARANCE_PAINT_MAX_SIDE
#undef APPEARANCE_PAINT_EMPTY
#undef APPEARANCE_PAINT_ERASED
#undef APPEARANCE_PAINT_CACHE_LIMIT
#undef GENITAL_PAINT_MAX_SPRITE_LENGTH
