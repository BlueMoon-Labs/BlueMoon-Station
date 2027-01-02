// Для дивана и тела действует один перехват падения на все выдачи.
/datum/element/stackable/soft_landing

/datum/element/stackable/soft_landing/Attach(datum/target)
	if(!isatom(target))
		return ELEMENT_INCOMPATIBLE
	. = ..()
	if(LAZYACCESS(attached_atoms, target) == 1)
		RegisterSignal(target, COMSIG_ATOM_INTERCEPT_Z_FALL, PROC_REF(intercept_z_fall))

/datum/element/stackable/soft_landing/Detach(datum/target)
	. = ..()
	if(!LAZYACCESS(attached_atoms, target))
		UnregisterSignal(target, COMSIG_ATOM_INTERCEPT_Z_FALL)

/datum/element/stackable/soft_landing/proc/intercept_z_fall(atom/soft_object, falling_movables, levels)
	SIGNAL_HANDLER

	var/turf/falling_spot = get_turf(soft_object)

	if(locate(/obj/structure/stairs) in falling_spot)
		return FALL_INTERCEPTED | FALL_NO_MESSAGE

	for(var/mob/living/falling_victim in falling_movables)
		if(soft_object == falling_victim)
			to_chat(falling_victim, span_notice("Ваше тело смягчает падение!"))
		else
			to_chat(falling_victim, span_notice("[soft_object] смягчает ваше падение!"))
	return FALL_INTERCEPTED | FALL_NO_MESSAGE
