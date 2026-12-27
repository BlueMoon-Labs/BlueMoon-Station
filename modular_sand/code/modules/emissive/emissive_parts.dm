/proc/emissives_allowed(datum/dna/dna)
	return dna && dna.features?["allow_emissives"]

GLOBAL_LIST_INIT(emissive_parts_list, list(
	"eyes",
	"penis", "testicles", "vagina", "breasts", "butt", "anus", "belly",
	"horns", "ears", "tail", "snout", "wings", "frills", "spines", "caps",
	"moth_antennae"
))

/proc/has_emissive_part(list/features, part)
	if(!features?["allow_emissives"])
		return FALSE
	return emissive_part_enabled(features, part)

/proc/emissive_part_enabled(list/features, part)
	var/list/parts = features?["emissive_parts"]
	return islist(parts) && (part in parts)

/proc/toggle_emissive_part(list/features, part)
	if(!features || !(part in GLOB.emissive_parts_list))
		return FALSE
	if(!islist(features["emissive_parts"]))
		features["emissive_parts"] = list()
	var/list/parts = features["emissive_parts"]
	if(part in parts)
		parts -= part
	else
		parts += part
		features["allow_emissives"] = TRUE
	return (part in parts)

/// Слои, оверлеи которых зеркалятся на эмиссивный план как блокеры: только то, что
/// закрывает тело (волосы, головные уборы, одежда). Лишнего не добавлять: каждая зеркальная иконка — это
/// дополнительные пиксели в bound_icon персонажа, а полное зеркалирование всех оверлеев
/// (как было в откаченном коммите 2ddd290) упиралось в лимит клиента и давало ERROR-спрайт.
/// Общий силуэт перекрывает внешний свет. Маски тела и одежды учитывают порядок
/// слоёв собственного свечения. Маски с одинаковым слоем собираются вместе.
GLOBAL_LIST_INIT(emissive_blocked_layers, list(
	BODYPARTS_LAYER, BODY_BEHIND_LAYER, BODY_ADJ_LAYER, BODY_ADJ_UPPER_LAYER, BODY_FRONT_LAYER, HORNS_LAYER,
	HAIR_LAYER, HEAD_LAYER, FACEMASK_LAYER, GLASSES_LAYER, NECK_LAYER,
	UNIFORM_LAYER, DRESS_LAYER, SHIRT_LAYER, TOP_LAYER, SHOES_LAYER,
	UNDERWEAR_LAYER, SOCKS_LAYER, GLOVES_LAYER, SUIT_LAYER, BELT_LAYER, BACK_LAYER
))

/// Builds a white emissive copy of a source appearance on the [EMISSIVE_PLANE], using BlueMoon's
/// single-channel white emissive convention (KEEP_TOGETHER|TILE_BOUND|PIXEL_SCALE). This is the
/// mechanism that the rest of this codebase uses to render body-part glow against the lighting mask.
/// The copy keeps the source layer by default: on the emissive plane the drawing order has to match
/// the game plane, otherwise a blocking item cannot punch the alpha out of the glow below it.
/// Nested overlays are dropped because they are not on the emissive plane and would add pixels.
/proc/emissive_copy(mutable_appearance/source, layer = null, atom/offset_spokesman)
	var/mutable_appearance/emissive = new /mutable_appearance(source)
	emissive.layer = isnull(layer) ? source.layer : layer
	emissive.overlays = null
	emissive.plane = EMISSIVE_PLANE
	if(offset_spokesman)
		SET_PLANE_EXPLICIT(emissive, EMISSIVE_PLANE, offset_spokesman)
	emissive.color = GLOB.emissive_color
	emissive.appearance_flags = (emissive.appearance_flags & ~KEEP_APART) | KEEP_TOGETHER | TILE_BOUND | PIXEL_SCALE
	return align_head_emissive(source, emissive)

// У высоких ушей центр кадра выше центра тела. Вращаем и свечение, и блокер
// вокруг центра тайла, оставляя смещения и локальную трансформацию внутри группы.
/proc/align_head_emissive(image/source, mutable_appearance/mask)
	var/mutable_appearance/part = astype(source, /mutable_appearance)
	if(part?.category != "HEAD" || !part.icon)
		return mask

	// У раскрашенных в игре иконок размер зависит от рисунка. Кэшируем только размеры DMI.
	var/icon/frame = part.icon
	if(istype(frame))
		if(frame.Width() == world.icon_size && frame.Height() == world.icon_size)
			return mask
	else
		var/list/size = context_menu_icon_size(part.icon)
		if(size[1] == world.icon_size && size[2] == world.icon_size)
			return mask

	var/mutable_appearance/group = mutable_appearance('icons/effects/effects.dmi', "nothing", mask.layer, mask.plane, appearance_flags = mask.appearance_flags)
	group.category = part.category
	mask.plane = FLOAT_PLANE
	mask.layer = FLOAT_LAYER
	mask.appearance_flags = NONE
	group.overlays = list(mask)
	return group

// Координаты надетой вещи становятся известны только после центрирования и смещений вида.
/mutable_appearance/emissive_clothing
	var/glow_icon
	var/glow_state

// В руках и вне слоёв одежды нет отдельного блокера, к которому можно привязать свечение.
#define WORN_GLOW_LAYER_OFFSET 0.05

/obj/item/proc/with_worn_glow(mutable_appearance/worn, glow_icon, glow_state, slot_layer)
	if(!icon_exists(glow_icon, glow_state))
		return worn
	// Блокер хранится по слою слота, даже когда предмет рисуется на другом слое.
	if(!iscarbon(loc) || !(slot_layer in GLOB.emissive_blocked_layers))
		worn.overlays += emissive_appearance(glow_icon, glow_state, layer = worn.layer + WORN_GLOW_LAYER_OFFSET, appearance_flags = PIXEL_SCALE, offset_spokesman = src)
		return worn
	var/mutable_appearance/emissive_clothing/lit = new(worn)
	lit.glow_icon = glow_icon
	lit.glow_state = glow_state
	return lit

#undef WORN_GLOW_LAYER_OFFSET

// Сначала совмещаем силуэт и свет в координатах тела. Готовая группа поворачивается
// вокруг центра тайла вместе с носителем, в том числе для спрайтов тавров шириной 64 пикселя.
/mutable_appearance/emissive_clothing/proc/build_emissive_group(atom/wearer)
	var/mutable_appearance/group = mutable_appearance('icons/effects/effects.dmi', "nothing", layer, EMISSIVE_PLANE, alpha, appearance_flags = EMISSIVE_APPEARANCE_FLAGS | TILE_BOUND | PIXEL_SCALE)
	SET_PLANE_EXPLICIT(group, EMISSIVE_PLANE, wearer)
	var/mutable_appearance/silhouette = new(src)
	silhouette.overlays = null
	silhouette.underlays = null
	silhouette.appearance_flags = NONE
	silhouette.plane = FLOAT_PLANE
	silhouette.alpha = 255
	silhouette.layer = FLOAT_LAYER
	silhouette.color = GLOB.em_block_color
	var/mutable_appearance/glow = new(silhouette)
	glow.icon = glow_icon
	glow.icon_state = glow_state
	glow.color = GLOB.emissive_color
	// Силуэт уже учитывает скрытые рукава и отсутствующий хвост наги.
	glow.blend_mode = BLEND_INSET_OVERLAY
	group.overlays = list(silhouette, glow)
	return group

/// Blocker counterpart of [proc/emissive_copy]: the same icon on the same layer, painted in the
/// blocking color so it erases the glow drawn below it on the emissive plane. Callers must place
/// the blocker in front of the glow it protects (see `/mob/living/carbon/apply_overlay`).
/proc/emissive_blocker_copy(image/source, atom/offset_spokesman)
	if(istype(source, /mutable_appearance/emissive_clothing))
		var/mutable_appearance/emissive_clothing/worn = source
		return worn.build_emissive_group(offset_spokesman)
	if(!source?.icon || !source.icon_state)
		return null
	var/mutable_appearance/blocker = new /mutable_appearance(source)
	blocker.overlays = null
	blocker.plane = EMISSIVE_PLANE
	if(offset_spokesman)
		SET_PLANE_EXPLICIT(blocker, EMISSIVE_PLANE, offset_spokesman)
	blocker.color = GLOB.em_block_color
	blocker.appearance_flags = (blocker.appearance_flags & ~KEEP_APART) | KEEP_TOGETHER | TILE_BOUND | PIXEL_SCALE
	return align_head_emissive(source, blocker)
