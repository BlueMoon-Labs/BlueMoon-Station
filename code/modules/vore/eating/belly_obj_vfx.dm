// Полноэкранный оверлей добычи (Vore FX)
/atom/movable/screen/fullscreen/scaled/vore
	icon = 'icons/mob/vore_fullscreens/flesh.dmi'
	icon_state = "base"
	layer = VORE_LAYER

/obj/belly/proc/apply_fullscreen(mob/living/L, fullscreen_category = "vore_belly")
	if(!istype(L) || !L.client)
		return
	if(!belly_fullscreen)
		L.clear_fullscreen(fullscreen_category, 0)
		return
	var/atom/movable/screen/fullscreen/scaled/vore/fullscreen_overlay = L.overlay_fullscreen(fullscreen_category, /atom/movable/screen/fullscreen/scaled/vore)
	if(!fullscreen_overlay)
		return

	fullscreen_overlay.alpha = fullscreen_alpha
	fullscreen_overlay.icon = file("icons/mob/vore_fullscreens/[belly_fullscreen].dmi")
	fullscreen_overlay.cut_overlays()
	var/image/overlay_image = image(fullscreen_overlay.icon, "base") //Would be cool if overlay_image could just include color and alpha in the image define so we don't have to copy paste
	overlay_image.color = fullscreen_color || null
	overlay_image.alpha = alpha
	fullscreen_overlay.add_overlay(overlay_image)

/obj/belly/proc/update_fullscreen()
	for(var/mob/living/M in contents)
		apply_fullscreen(M)
	if(owner.fullscreens["vore_belly_self"])
		apply_fullscreen(owner, "vore_belly_self")
