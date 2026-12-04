/mob/living/silicon/ai/proc/deferred_aperture_glados_theme()
	if(QDELETED(src) || !HAS_TRAIT(SSstation, STATION_TRAIT_APERTURE_SCIENCE))
		return
	apply_glados_theme(src)

/mob/camera/aiEye/setLoc(T, force_update = FALSE, dir)
	var/atom/old_loc = loc
	. = ..()
	if(QDELETED(ai) || (!force_update && loc == old_loc))
		return
	var/obj/machinery/ai/data_core/core = ai.loc
	if(istype(core) && core.uses_glados_appearance())
		core.update_appearance(UPDATE_ICON_STATE)
