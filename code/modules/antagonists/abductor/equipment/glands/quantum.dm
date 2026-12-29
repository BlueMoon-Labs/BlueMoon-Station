/obj/item/organ/heart/gland/quantum
	true_name = "quantic de-observation matrix"
	cooldown_low = 150
	cooldown_high = 150
	uses = -1
	icon_state = "emp"
	mind_control_uses = 2
	mind_control_duration = 1200
	var/mob/living/carbon/entangled_mob
	var/datum/organ_task/pending_swap

/obj/item/organ/heart/gland/quantum/activate()
	if(entangled_mob || !ownerCheck())
		return
	for(var/mob/living/carbon/partner in oview(7, owner))
		if(QDELETED(partner))
			continue
		entangle(partner)
		return

/obj/item/organ/heart/gland/quantum/proc/entangle(mob/living/carbon/partner)
	if(entangled_mob || QDELETED(partner) || partner == owner || !ownerCheck())
		return FALSE
	pending_swap = while_installed(CALLBACK(src, PROC_REF(quantum_swap), owner, partner), rand(1 MINUTES, 4 MINUTES))
	if(!pending_swap)
		return FALSE
	entangled_mob = partner
	RegisterSignal(partner, COMSIG_PARENT_QDELETING, PROC_REF(clear_entanglement))
	return TRUE

/obj/item/organ/heart/gland/quantum/proc/quantum_swap(mob/living/carbon/host, mob/living/carbon/partner)
	if(owner != host || entangled_mob != partner || !ownerCheck() || QDELETED(partner))
		return
	// Каждая телепортация может удалить участника, извлечь железу или начать новую связь.
	var/datum/organ_task/current = pending_swap
	var/turf/origin = get_turf(host)
	var/turf/destination = get_turf(partner)
	if(origin && destination && do_teleport(host, destination, channel = TELEPORT_CHANNEL_QUANTUM))
		if(QDELETED(src) || pending_swap != current || owner != host || !ownerCheck() || QDELETED(partner) || entangled_mob != partner)
			return
		if(get_turf(host) == destination && get_turf(partner) == destination)
			to_chat(host, span_warning("Вы внезапно оказываетесь в другом месте!"))
			if(do_teleport(partner, origin, channel = TELEPORT_CHANNEL_QUANTUM) && !QDELETED(partner) && get_turf(partner) == origin)
				to_chat(partner, span_warning("Вы внезапно оказываетесь в другом месте!"))
	if(!QDELETED(src) && pending_swap == current)
		pending_swap = null
		if(!active_mind_control)
			clear_entanglement()

/obj/item/organ/heart/gland/quantum/mind_control(command, mob/living/user)
	. = ..()
	if(!. || QDELETED(entangled_mob) || !ishuman(entangled_mob) || entangled_mob.stat >= DEAD)
		return
	show_order(entangled_mob, command)
	antag_training_admin_log(owner, "[key_name(owner)] mirrored an abductor mind control message to [key_name(entangled_mob)]: [command]", "[key_name(owner)] mirrored an abductor mind control message to [key_name(entangled_mob)]: [command]")

/obj/item/organ/heart/gland/quantum/clear_mind_control()
	forget_order(entangled_mob)
	. = ..()
	if(!pending_swap)
		clear_entanglement()

/obj/item/organ/heart/gland/quantum/Remove(special = FALSE)
	QDEL_NULL(pending_swap)
	return ..()

/obj/item/organ/heart/gland/quantum/proc/clear_entanglement()
	SIGNAL_HANDLER
	if(entangled_mob)
		UnregisterSignal(entangled_mob, COMSIG_PARENT_QDELETING)
	entangled_mob = null
	QDEL_NULL(pending_swap)
