// Mutable appearances are an inbuilt byond datastructure. Read the documentation on them by hitting F1 in DM.
// Basically use them instead of images for overlays/underlays and when changing an object's appearance if you're doing so with any regularity.
// Unless you need the overlay/underlay to have a different direction than the base object. Then you have to use an image due to a bug.

// Mutable appearances are children of images, just so you know.

/mutable_appearance
	var/category // listen i want to store some meta information on mutable appearances don't judge me

/mutable_appearance/New(source)
	if(istype(source, /mutable_appearance))
		// BYOND 516.1690 фикс версии. Штатный копи портил часть копий. Копируем вручную. Люммокс, сука.
		var/mutable_appearance/from = source
		..(null)
		icon = from.icon
		icon_state = from.icon_state
		layer = from.layer
		plane = from.plane
		alpha = from.alpha
		color = from.color
		blend_mode = from.blend_mode
		dir = from.dir
		pixel_x = from.pixel_x
		pixel_y = from.pixel_y
		pixel_w = from.pixel_w
		pixel_z = from.pixel_z
		appearance_flags = from.appearance_flags
		maptext = from.maptext
		maptext_width = from.maptext_width
		maptext_height = from.maptext_height
		maptext_x = from.maptext_x
		maptext_y = from.maptext_y
		transform = from.transform
		if(from.overlays)
			overlays = from.overlays.Copy()
		if(from.underlays)
			underlays = from.underlays.Copy()
		filters = from.filters
		render_source = from.render_source
		render_target = from.render_target
		mouse_opacity = from.mouse_opacity
		invisibility = from.invisibility
		icon_w = from.icon_w
		icon_z = from.icon_z
		screen_loc = from.screen_loc
		override = from.override
		luminosity = from.luminosity
		opacity = from.opacity
		density = from.density
		mouse_over_pointer = from.mouse_over_pointer
		mouse_drag_pointer = from.mouse_drag_pointer
		mouse_drop_pointer = from.mouse_drop_pointer
		mouse_drop_zone = from.mouse_drop_zone
		animate_movement = from.animate_movement
		return
	..()
	plane = FLOAT_PLANE // No clue why this is 0 by default yet images are on FLOAT_PLANE
						// And yes this does have to be in the constructor, BYOND ignores it if you set it as a normal var

// Helper similar to image()
/proc/mutable_appearance(icon, icon_state = "", layer = FLOAT_LAYER, plane = FLOAT_PLANE, alpha = 255, appearance_flags = NONE, color = "#FFFFFF", blend_mode = BLEND_DEFAULT, pixel_x = 0, pixel_y = 0)
	var/mutable_appearance/MA = new()
	MA.icon = icon
	MA.icon_state = icon_state
	MA.layer = layer
	MA.plane = plane
	MA.alpha = alpha
	MA.appearance_flags |= appearance_flags
	MA.color = color
	MA.blend_mode = blend_mode
	MA.pixel_x = pixel_x
	MA.pixel_y = pixel_y
	return MA

