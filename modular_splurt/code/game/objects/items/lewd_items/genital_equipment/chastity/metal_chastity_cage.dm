/obj/item/genital_equipment/chastity_cage/metal
	name = "metal chastity cage"
	icon_state = "metal_cage"

	break_time = 40 SECONDS
	break_require = TOOL_WELDER

	var/skin_overlay_layer = -(GENITALS_FRONT_LAYER - 0.01)

/obj/item/genital_equipment/chastity_cage/metal/build_skin_overlay(obj/item/organ/genital/G)
	return mutable_appearance(cage_overlay.icon, "[cage_overlay.icon_state]_skin", skin_overlay_layer, color = G.color, pixel_x = cage_overlay.pixel_x, pixel_y = cage_overlay.pixel_y)

