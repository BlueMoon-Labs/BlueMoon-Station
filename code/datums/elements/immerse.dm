// Содержимое, которое не должно получать визуальную маску погружения.
GLOBAL_LIST_INIT(immerse_ignored_movable, typecacheof(list(
	/obj/effect,
	/mob/dead,
	/obj/item/projectile,
)))

// Визуальный элемент воды обрезает спрайты содержимого турфа по уровню воды.
/datum/element/immerse
	element_flags = ELEMENT_DETACH | ELEMENT_BESPOKE
	id_arg_index = 2

	// Ассоциативный список турф с элементом,  список затронутых атомов.
	var/list/attached_turf_contents = list()
	// Кэш иконок масок по ширине и высоте.
	var/list/immersion_masks = list()
	// Состояние иконки маски.
	var/mask_icon = "immerse"
	// Прозрачность маски, задающая полупрозрачность подводной части.
	var/alpha = 180
	// Глубина погружения в пикселях для жидкостных бассейнов. 0 — обычная маска воды.
	var/water_depth = 0

/datum/element/immerse/Attach(turf/target, mask_icon = "immerse", alpha = 180, water_depth = 0)
	. = ..()
	if(!isturf(target) || !mask_icon)
		return ELEMENT_INCOMPATIBLE

	src.mask_icon = mask_icon
	src.alpha = alpha
	src.water_depth = water_depth

	RegisterSignal(target, SIGNAL_ADDTRAIT(TRAIT_IMMERSE_STOPPED), PROC_REF(stop_immersion))
	RegisterSignal(target, SIGNAL_REMOVETRAIT(TRAIT_IMMERSE_STOPPED), PROC_REF(start_immersion))

	if(!HAS_TRAIT(target, TRAIT_IMMERSE_STOPPED))
		start_immersion(target)

/datum/element/immerse/Detach(turf/source)
	if(istype(source))
		UnregisterSignal(source, list(SIGNAL_ADDTRAIT(TRAIT_IMMERSE_STOPPED), SIGNAL_REMOVETRAIT(TRAIT_IMMERSE_STOPPED)))
		stop_immersion(source)
	return ..()

// Включает погружение для турфа и уже находящихся на нём атомов.
/datum/element/immerse/proc/start_immersion(turf/source)
	SIGNAL_HANDLER
	if(!isturf(source) || !isnull(attached_turf_contents[source]))
		return
	RegisterSignals(source, list(COMSIG_ATOM_ENTERED, COMSIG_ATOM_CREATED), PROC_REF(on_init_or_entered))
	RegisterSignal(source, COMSIG_ATOM_EXITED, PROC_REF(on_atom_exited))
	attached_turf_contents[source] = list()
	for(var/atom/movable/movable as anything in source)
		if(!(movable.flags_1 & INITIALIZED_1) || movable.invisibility >= INVISIBILITY_OBSERVER)
			continue
		on_init_or_entered(source, movable)

// Снимает погружение со всех атомов турфа и отключает его сигналы.
/datum/element/immerse/proc/stop_immersion(turf/source)
	SIGNAL_HANDLER
	if(!isturf(source))
		return
	UnregisterSignal(source, list(COMSIG_ATOM_ENTERED, COMSIG_ATOM_CREATED, COMSIG_ATOM_EXITED))
	var/list/turf_contents = attached_turf_contents[source]
	if(islist(turf_contents))
		for(var/atom/movable/movable as anything in turf_contents.Copy())
			remove_from_element(source, movable)
	attached_turf_contents -= source

/datum/element/immerse/proc/on_init_or_entered(turf/source, atom/movable/movable)
	SIGNAL_HANDLER
	if(QDELETED(movable))
		return
	if(HAS_TRAIT(movable, TRAIT_IMMERSED))
		return
	if(is_type_in_typecache(movable, GLOB.immerse_ignored_movable))
		return
	if(movable.invisibility >= INVISIBILITY_OBSERVER)
		return
	if(!ISINRANGE(PLANE_TO_TRUE(movable.plane), FLOOR_PLANE, GAME_PLANE))
		return
	if(movable.layer >= ABOVE_ALL_MOB_LAYER)
		return

	var/atom/movable/buckled = null
	if(isliving(movable))
		var/mob/living/living_mob = movable
		buckled = living_mob.buckled

	RegisterSignal(movable, COMSIG_QDELETING, PROC_REF(on_movable_qdel))
	try_immerse(movable, buckled)

	var/list/turf_contents = attached_turf_contents[source]
	LAZYINITLIST(turf_contents)
	attached_turf_contents[source] = turf_contents
	turf_contents |= movable
	ADD_TRAIT(movable, TRAIT_IMMERSED, ELEMENT_TRAIT(src))

/datum/element/immerse/proc/on_movable_qdel(atom/movable/source)
	SIGNAL_HANDLER
	remove_from_element(source.loc, source)

/datum/element/immerse/proc/try_immerse(atom/movable/movable, atom/movable/buckled)
	var/atom/movable/to_check = buckled || movable
	if(!(to_check.movement_type & MOVETYPES_NOT_TOUCHING_GROUND))
		add_immerse_overlay(movable)
	if(buckled)
		return
	RegisterSignal(movable, COMSIG_MOVETYPE_FLAG_ENABLED, PROC_REF(on_move_flag_enabled))
	RegisterSignal(movable, COMSIG_MOVETYPE_FLAG_DISABLED, PROC_REF(on_move_flag_disabled))

/datum/element/immerse/proc/try_unimmerse(atom/movable/movable, atom/movable/buckled)
	var/atom/movable/to_check = buckled || movable
	if(!(to_check.movement_type & MOVETYPES_NOT_TOUCHING_GROUND))
		remove_immerse_overlay(movable)
	if(buckled)
		return
	UnregisterSignal(movable, list(COMSIG_MOVETYPE_FLAG_ENABLED, COMSIG_MOVETYPE_FLAG_DISABLED))

/datum/element/immerse/proc/on_move_flag_enabled(atom/movable/source, flag, old_movement_type)
	SIGNAL_HANDLER
	if(!(flag & MOVETYPES_NOT_TOUCHING_GROUND) || (old_movement_type & MOVETYPES_NOT_TOUCHING_GROUND))
		return
	remove_immerse_overlay(source)
	if(length(source.buckled_mobs))
		for(var/mob/living/buckled_mob as anything in source.buckled_mobs)
			remove_immerse_overlay(buckled_mob)

/datum/element/immerse/proc/on_move_flag_disabled(atom/movable/source, flag, old_movement_type)
	SIGNAL_HANDLER
	if(!(flag & MOVETYPES_NOT_TOUCHING_GROUND) || (source.movement_type & MOVETYPES_NOT_TOUCHING_GROUND))
		return
	add_immerse_overlay(source)
	if(length(source.buckled_mobs))
		for(var/mob/living/buckled_mob as anything in source.buckled_mobs)
			add_immerse_overlay(buckled_mob)

// Атом покинул водный турф, переносим учёт на новый водный турф или снимаем погружение.
/datum/element/immerse/proc/on_atom_exited(turf/source, atom/movable/exited, atom/new_loc)
	SIGNAL_HANDLER
	if(QDELETED(exited))
		remove_from_element(source, exited)
		return
	if(isnull(new_loc) || isnull(attached_turf_contents[new_loc]))
		remove_from_element(source, exited)
		return
	LAZYREMOVE(attached_turf_contents[source], exited)
	var/list/new_turf_contents = attached_turf_contents[new_loc]
	LAZYINITLIST(new_turf_contents)
	attached_turf_contents[new_loc] = new_turf_contents
	new_turf_contents |= exited

// Снимает сигналы, фильтр и трейт с атома.
/datum/element/immerse/proc/remove_from_element(turf/source, atom/movable/movable)
	if(isnull(movable))
		return
	var/atom/movable/buckled = null
	if(isliving(movable))
		var/mob/living/living_mob = movable
		buckled = living_mob.buckled

	try_unimmerse(movable, buckled)
	remove_immerse_overlay(movable)

	var/removed = FALSE
	var/list/turf_contents = source ? attached_turf_contents[source] : null
	if(islist(turf_contents) && (movable in turf_contents))
		LAZYREMOVE(turf_contents, movable)
		removed = TRUE
	if(!removed)
		// Атом мог уже сменить loc при удалении, поэтому подчищаем его из прежнего турфа.
		for(var/turf/registered_turf as anything in attached_turf_contents)
			var/list/registered_contents = attached_turf_contents[registered_turf]
			if(islist(registered_contents) && (movable in registered_contents))
				LAZYREMOVE(registered_contents, movable)
				break

	UnregisterSignal(movable, list(COMSIG_QDELETING, COMSIG_MOVETYPE_FLAG_ENABLED, COMSIG_MOVETYPE_FLAG_DISABLED))
	REMOVE_TRAIT(movable, TRAIT_IMMERSED, ELEMENT_TRAIT(src))

// Создаёт иконку маски нужного размера из состояния immerse/immerse_deep.
/datum/element/immerse/proc/generate_immerse_mask(width, height)
	if(!width || !height)
		return
	var/icon_size = world.icon_size
	width = ceil(width / icon_size) * icon_size
	height = ceil(height / icon_size) * icon_size

	var/mask_key = "[width]-[height]-[water_depth]"
	var/icon/target_mask = immersion_masks[mask_key]
	if(target_mask)
		return target_mask

	var/icon/immerse_icon = generate_immerse_depth_icon(icon_size)
	if(height > icon_size)
		var/fill_tiles = ceil((height / icon_size - 1) / 2)
		immerse_icon.Crop(1, 1 - fill_tiles * icon_size, icon_size, icon_size)
		var/icon/fill_icon = icon('icons/effects/alphacolors.dmi')
		for(var/y_tile in 1 to fill_tiles)
			immerse_icon.Blend(fill_icon, ICON_OVERLAY, 1, 1 + (y_tile - 1) * icon_size)

	// Повторяем готовую маску по ширине, сохраняя глубину и размер волн.
	if(width > icon_size)
		var/icon/column_icon = new(immerse_icon)
		immerse_icon.Crop(1, 1, width, column_icon.Height())
		for(var/x_tile in 2 to (width / icon_size))
			immerse_icon.Blend(column_icon, ICON_OVERLAY, 1 + (x_tile - 1) * icon_size, 1)
	immerse_icon.ChangeOpacity(alpha / 255)
	immersion_masks[mask_key] = immerse_icon
	return immerse_icon

// Создаёт маску с линией воды на заданной глубине от низа спрайта.
/datum/element/immerse/proc/generate_immerse_depth_icon(icon_size)
	if(!water_depth)
		return icon('icons/effects/effects.dmi', mask_icon)
	if(water_depth >= icon_size)
		return icon('icons/effects/alphacolors.dmi')
	var/icon/base_mask = icon('icons/effects/effects.dmi', mask_icon)
	if(water_depth == icon_size / 2)
		return base_mask
	var/icon/band = new(base_mask)
	band.Crop(1, 1, icon_size, icon_size / 2)
	band.Scale(icon_size, water_depth)
	var/icon/depth_mask = icon('icons/effects/alphacolors.dmi', "transparent")
	depth_mask.Blend(band, ICON_OVERLAY, 1, 1)
	return depth_mask

// Применяет к атому полупрозрачную маску, скрывающую нижнюю часть спрайта.
/datum/element/immerse/proc/add_immerse_overlay(atom/movable/movable)
	if(QDELETED(movable))
		return
	var/list/dimensions = get_movable_icon_dimensions(movable)
	var/movable_width = dimensions[1]
	var/movable_height = dimensions[2]
	// Тело тавра центрируется поверх базовой иконки и выступает за неё с обеих сторон.
	if(ishuman(movable))
		var/mob/living/carbon/human/human = movable
		var/datum/sprite_accessory/taur/taur = GLOB.taur_list[human.dna?.features["taur"]]
		if(taur)
			movable_width = max(movable_width, taur.dimension_x)
	var/target_height = max(world.icon_size - movable.pixel_z, world.icon_size)
	var/icon/immerse_mask = generate_immerse_mask(movable_width, target_height)
	if(!immerse_mask)
		return
	var/mask_y = -floor((movable_height - world.icon_size) / 2) - movable.pixel_z
	var/mask_flags = MASK_INVERSE
	if(isobj(movable))
		// BYOND учитывает альфа-маску при ПКМ. Прямая маска пропускает весь силуэт
		// объекта на любой глубине, включая выступающие за иконку слои.
		var/padding = max(world.icon_size, movable_height - world.icon_size + abs(movable.pixel_z))
		var/key = "object-[REF(immerse_mask)]-[padding]"
		var/icon/object_mask = immersion_masks[key]
		if(!object_mask)
			object_mask = new(immerse_mask)
			object_mask.Crop(1 - world.icon_size, 1 - padding, object_mask.Width() + world.icon_size, object_mask.Height() + padding)
			object_mask.invert_immersion_alpha()
			// Даже при максимальной непрозрачности воды сохраняем ненулевую альфу маски.
			object_mask.SwapColor(null, "#ffffff01")
			immersion_masks[key] = object_mask
		immerse_mask = object_mask
		mask_flags = 0
	movable.add_filter(IMMERSE_MASK_FILTER, 1000, alpha_mask_filter(y = mask_y, icon = immerse_mask, flags = mask_flags))

// Белая маска с обратной альфой сохраняет цвет исходного спрайта при умножении.
/icon/proc/invert_immersion_alpha()
	Blend(COLOR_BLACK, ICON_MULTIPLY)
	Blend(COLOR_WHITE, ICON_UNDERLAY)
	BecomeAlphaMask()

/datum/element/immerse/proc/remove_immerse_overlay(atom/movable/movable)
	movable.remove_filter(IMMERSE_MASK_FILTER)

/datum/element/immerse/proc/get_movable_icon_dimensions(atom/movable/movable)
	var/static/list/icon_sizes = list()
	var/icon_file = movable.icon
	if(isnull(icon_file))
		return list(0, 0)
	var/list/dimensions = icon_sizes[icon_file]
	if(isnull(dimensions))
		var/list/raw_dimensions = get_icon_dimensions(icon_file)
		if(!length(raw_dimensions))
			return list(0, 0)
		dimensions = list(raw_dimensions["width"], raw_dimensions["height"])
		icon_sizes[icon_file] = dimensions
	return dimensions
