// Выдача, хирургия и роли используют один путь, который не вытесняет уже занятый слот.
/proc/implant_infection(mob/living/carbon/body, infection_type = /obj/item/organ/infection/romerol)
	RETURN_TYPE(/obj/item/organ/infection)
	if(!iscarbon(body) || QDELETED(body) || !ispath(infection_type, /obj/item/organ/infection))
		return null
	return body.grow_organ_in_slot(ORGAN_SLOT_ZOMBIE, infection_type, origin = ORGAN_ORIGIN_TRANSPLANT)

/obj/item/organ/infection
	name = "Festering Ooze"
	desc = "Чёрная паутина из гноя и тканей."
	icon_state = "blacktumor"
	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_ZOMBIE
	associated_slot = ORGAN_SLOT_BRAIN
	installed_signals = list(
		COMSIG_CARBON_BRAIN_SNAPSHOT = PROC_REF(on_brain_snapshot),
		COMSIG_MOB_ORGAN_REMOVE = PROC_REF(on_organ_lost),
	)
	var/causes_damage = TRUE
	var/old_species = /datum/species/human
	var/result_species
	var/living_transformation_time = 3 SECONDS
	var/revive_time_min = 45 SECONDS
	var/revive_time_max = 70 SECONDS
	var/datum/organ_task/reanimation
	var/raising = FALSE

/obj/item/organ/infection/Initialize(mapload)
	. = ..()
	GLOB.zombie_infection_list += src
	if(iscarbon(loc))
		var/mob/living/carbon/body = loc
		if(can_install_automatically(body))
			Insert(body)

/obj/item/organ/infection/Destroy()
	GLOB.zombie_infection_list -= src
	QDEL_NULL(reanimation)
	return ..()

/obj/item/organ/infection/Insert(mob/living/carbon/body, special, drop_if_replaced)
	. = ..()
	if(!. || !installed_in(body))
		return FALSE
	START_PROCESSING(SSobj, src)
	old_species = initial(old_species)

/obj/item/organ/infection/Remove(special)
	var/mob/living/carbon/previous = owner
	var/datum/species/form = previous?.dna?.species
	var/return_type = old_species
	. = ..()
	if(!.)
		return
	if(!owner)
		STOP_PROCESSING(SSobj, src)
	if(QDELETED(previous) || previous.getorganslot(slot))
		return
	cure(previous)
	if(result_species && form?.type == result_species && form.is_active_on(previous) && iszombie(previous) && return_type && !previous.getorganslot(slot))
		previous.set_species(return_type)

/obj/item/organ/infection/proc/cure(mob/living/carbon/body)
	return

// Обработчик извлечения может тут же пересадить орган или забрать его как предмет.
/obj/item/organ/infection/proc/remove_from_host(mob/living/carbon/body)
	if(!installed_in(body) || Remove() != body)
		return FALSE
	if(!QDELETED(src))
		discard_unclaimed()
	return TRUE

/obj/item/organ/infection/proc/transfer_to_clone(mob/living/carbon/body, mob/living/carbon/recipient)
	if(!installed_in(body) || !iscarbon(recipient) || QDELETED(recipient) || recipient.getorganslot(slot))
		return FALSE
	var/datum/species/form = recipient.dna?.species
	if(!form?.is_active_on(recipient) || !form.can_grow_organ(recipient, slot, type))
		return FALSE
	var/atom/fallback = body.drop_location()
	var/datum/organ_placement/position = new(src)
	if(Remove() == body && !QDELETED(src) && !owner && !loc)
		var/datum/species/original = body?.dna?.species
		. = !QDELETED(body) && form.is_active_on(recipient) && form.can_grow_organ(recipient, slot, type) && position.install(recipient, FALSE) && installed_in(recipient)
		if(!.)
			position.finish(body, original, fallback, FALSE, TRUE)
	qdel(position)

/obj/item/organ/infection/proc/on_brain_snapshot(mob/living/carbon/body, obj/item/organ/brain/brain, mob/living/brain/recipient)
	SIGNAL_HANDLER
	if(installed_in(body) && old_species && body.dna?.species?.type == result_species && !QDELETED(brain) && !QDELETED(recipient) && brain.brainmob == recipient && recipient.stored_dna)
		recipient.set_species(old_species)

/obj/item/organ/infection/proc/on_organ_lost(mob/living/carbon/body, obj/item/organ/removed)
	SIGNAL_HANDLER
	if(removed.slot == ORGAN_SLOT_BRAIN && installed_in(body))
		QDEL_NULL(reanimation)

/obj/item/organ/infection/proc/on_task_end(datum/organ_task/task)
	SIGNAL_HANDLER
	if(reanimation == task)
		reanimation = null

/obj/item/organ/infection/on_find(mob/living/finder)
	to_chat(finder, span_warning("Вокруг мозга туго сплетена отвратительная чёрная сеть из гноя и тканей."))

/obj/item/organ/infection/proc/can_rise(mob/living/carbon/body, obj/item/organ/brain/brain, allow_living = FALSE)
	// Вложенный мозг ММИ не является органом самого тела.
	return installed_in(body) && body.dna?.species?.is_active_on(body) && istype(brain) && !QDELETED(brain) && brain.owner == body && body.getorganslot(ORGAN_SLOT_BRAIN) == brain \
		&& !(body.mob_biotypes & MOB_MINERAL) && (body.stat == DEAD || (allow_living && !iszombie(body)))

/obj/item/organ/infection/proc/prepare_reanimation(mob/living/carbon/body)
	if(!result_species || reanimation || raising || !installed_in(body))
		return
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	if(!can_rise(body, brain))
		return
	reanimation = while_installed(CALLBACK(src, PROC_REF(zombify), body, brain), rand(revive_time_min, revive_time_max), body.dna.species)
	if(!reanimation)
		return
	RegisterSignal(reanimation, COMSIG_PARENT_QDELETING, PROC_REF(on_task_end))
	if(!iszombie(body))
		warn_host(body)

/obj/item/organ/infection/proc/warn_host(mob/living/carbon/body)
	to_chat(body, span_cultlarge("Кажется, ваше сердце остановилось... Однако что-то здесь не так! Жизнь не желает покидать вашу оболочку. Что-то поддерживает вашу жизнь и вызывает непреодолимый голод. Ничто, даже смерть, не сможет убить вас!"))

/obj/item/organ/infection/proc/zombify(mob/living/carbon/body = owner, obj/item/organ/brain/brain = body?.getorganslot(ORGAN_SLOT_BRAIN), allow_living = FALSE)
	if(!result_species || raising || !can_rise(body, brain, allow_living))
		return FALSE
	raising = TRUE
	QDEL_NULL(reanimation)
	. = raise_host(body)
	raising = FALSE

/obj/item/organ/infection/proc/raise_host(mob/living/carbon/body)
	if(!iszombie(body))
		if(!body.set_species(result_species) || !installed_in(body) || body.dna?.species?.type != result_species)
			return FALSE
		var/datum/species/converted = body.dna.species
		on_conversion(body)
		if(!converted.is_active_on(body))
			return FALSE
	if(!installed_in(body))
		return FALSE
	var/datum/species/form = body.dna.species
	body.setToxLoss(0, FALSE)
	if(!installed_in(body) || !form.is_active_on(body))
		return FALSE
	body.setOxyLoss(0, FALSE)
	if(!installed_in(body) || !form.is_active_on(body))
		return FALSE
	body.heal_overall_damage(INFINITY, INFINITY, INFINITY, FALSE, FALSE, TRUE)
	if(!installed_in(body) || !form.is_active_on(body) || !body.revive() || !installed_in(body) || !form.is_active_on(body))
		return FALSE
	on_rise(body)
	if(!installed_in(body) || !form.is_active_on(body))
		return FALSE
	playsound(body, 'sound/hallucinations/far_noise.ogg', 50, TRUE)
	body.do_jitter_animation(living_transformation_time)
	body.Stun(living_transformation_time)
	return TRUE

/obj/item/organ/infection/proc/on_conversion(mob/living/carbon/body)
	return

/obj/item/organ/infection/proc/on_rise(mob/living/carbon/body)
	body.visible_message(span_danger("[body] внезапно вздрагивает. В глазах вспыхивает неутолимый голод!"), span_alien("Вы голодны!"))

/obj/item/organ/infection/romerol
	result_species = /datum/species/zombie/infectious

/obj/item/organ/infection/romerol/Initialize(mapload)
	installed_signals[COMSIG_LIVING_DEATH] = PROC_REF(on_host_death)
	installed_signals[COMSIG_CARBON_REMOVE_LIMB] = PROC_REF(on_limb_lost)
	return ..()

/obj/item/organ/infection/romerol/associated_form_changed(mob/living/carbon/body, datum/species/form, datum/species/previous)
	if(form.type == result_species && previous && previous.type != result_species)
		old_species = previous.type

/obj/item/organ/infection/romerol/nodamage
	causes_damage = FALSE

/obj/item/organ/infection/romerol/proc/on_host_death(mob/living/carbon/body, gibbed)
	SIGNAL_HANDLER
	if(installed_in(body) && iszombie(body))
		qdel(src)

/obj/item/organ/infection/romerol/proc/on_limb_lost(mob/living/carbon/body, obj/item/bodypart/part, special, dismembered, limb_id)
	SIGNAL_HANDLER
	// Лечим до извлечения остальных органов из отсекаемой части, пока ещё можно вернуть прежнюю форму.
	if(!special && installed_in(body) && !QDELETED(part) && part.owner == body && installed_limb_id(body) == limb_id)
		transfer_to_limb(part, body)

/obj/item/organ/infection/romerol/cure(mob/living/carbon/body)
	var/datum/antagonist/zombie/role = body.mind?.has_antag_datum(/datum/antagonist/zombie)
	if(role && role.zombie_organ == src)
		role.zombie_organ = null
		body.mind.remove_antag_datum(/datum/antagonist/zombie)

/obj/item/organ/infection/romerol/process(seconds_per_tick, times_fired)
	var/mob/living/carbon/body = owner
	if(!installed_in(body))
		return PROCESS_KILL
	if(body.mob_biotypes & MOB_MINERAL)
		return
	if(causes_damage && !iszombie(body) && body.stat != DEAD)
		body.adjustToxLoss(seconds_per_tick, forced = TRUE)
		if(!installed_in(body))
			return
		body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 1)
		if(installed_in(body) && SPT_PROB(5, seconds_per_tick))
			to_chat(body, span_danger("Мне плоховато..."))
	prepare_reanimation(body)

/obj/item/organ/infection/romerol/on_conversion(mob/living/carbon/body)
	if(body.mind && !body.mind.has_antag_datum(/datum/antagonist/zombie))
		body.mind.add_antag_datum(body.training_origin ? /datum/antagonist/zombie/training : /datum/antagonist/zombie)
