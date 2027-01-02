#define TRANSFORM_TRAITS list(TRAIT_RESISTLOWPRESSURE, TRAIT_RESISTHIGHPRESSURE, TRAIT_RESISTHEAT, TRAIT_RESISTCOLD, TRAIT_HANDS_BLOCKED)
#define SUIT_TRANSFORMATION_DURATION (1.2 SECONDS)

/obj/item/organ/brain/protean
	name = "protean core"
	ru_name = "ядро протеана"
	ru_name_capital = "Ядро протеана"
	desc = "An advanced positronic brain, typically found in the core of a protean."
	icon = PROTEAN_ORGAN_SPRITE
	icon_state = "posi1"
	zone = BODY_ZONE_CHEST
	organ_flags = ORGAN_SYNTHETIC | ORGAN_NANOMACHINE
	status = ORGAN_ROBOTIC
	supported_operations = BRAIN_OP_REPAIR

	var/dead = FALSE
	var/transform_cycle = 0
	var/mob/living/carbon/transform_user
	var/obj/item/mod/control/pre_equipped/protean/transform_suit
	var/user_invisibility
	var/suit_invisibility
	var/transform_delay = 5 SECONDS
	var/transform_animation = 1.2 SECONDS
	var/rebuild_time = 30 SECONDS
	var/rebuilding = FALSE
	var/rebuild_cycle = 0

	var/datum/weakref/repair_task
	var/retreat_timer_id
	var/retreat_animation_timer_id

	var/list/limb_cache
	var/static/list/repairable_roles = list(ORGAN_SLOT_EYES, ORGAN_SLOT_TONGUE, ORGAN_SLOT_EARS, ORGAN_SLOT_LIVER)
	COOLDOWN_DECLARE(message_cooldown)
	COOLDOWN_DECLARE(refactory_cooldown)
	COOLDOWN_DECLARE(orchestrator_cooldown)

/obj/item/organ/brain/protean/Destroy(force)
	end_transform()
	set_transform_traits(FALSE)
	cancel_repair()
	deltimer(retreat_timer_id)
	retreat_timer_id = null
	limb_cache = null
	return ..()

/obj/item/organ/brain/protean/Insert(mob/living/carbon/receiver, special = FALSE, no_id_transfer = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(!. || owner != receiver)
		return
	if(!isprotean(receiver))
		while_installed(CALLBACK(src, PROC_REF(reject_from_body), receiver), 1 SECONDS)
		return
	receiver.SetStun(0)
	RegisterSignal(receiver, COMSIG_LIVING_DEATH, PROC_REF(on_owner_death))
	RegisterSignal(receiver, COMSIG_MOB_STATCHANGE, PROC_REF(on_owner_status_changed))
	RegisterSignal(receiver, COMSIG_MOVABLE_MOVED, PROC_REF(on_owner_moved))
	RegisterSignal(receiver, COMSIG_CARBON_POST_ATTACH_LIMB, PROC_REF(on_limb_attached))
	RegisterSignal(receiver, COMSIG_MOB_GHOSTIZE, PROC_REF(on_owner_dnr))
	cache_limbs(receiver)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(receiver)
	if(suit && receiver.loc == suit)
		on_owner_moved(receiver)

	if(receiver.stat == DEAD && !dead)
		retreat_timer_id = addtimer(CALLBACK(src, PROC_REF(emergency_retreat), receiver), 0, TIMER_STOPPABLE)

/obj/item/organ/brain/protean/Remove(special = FALSE, no_id_transfer = FALSE)
	end_transform()
	rebuilding = FALSE
	var/mob/living/carbon/brain_owner = owner
	// Эффект и отсчёт следующей проверки относятся к прежней установке ядра.
	brain_owner?.remove_movespeed_modifier(/datum/movespeed_modifier/protean_slowdown)
	COOLDOWN_RESET(src, orchestrator_cooldown)
	COOLDOWN_RESET(src, refactory_cooldown)
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(brain_owner)
	suit?.stop_servo()
	set_transform_traits(FALSE)
	if(istype(brain_owner?.loc, /obj/item/mod/control/pre_equipped/protean))
		UnregisterSignal(brain_owner.loc, COMSIG_MOVABLE_MOVED)
	cancel_repair()
	deltimer(retreat_timer_id)
	retreat_timer_id = null
	. = ..()
	if(!brain_owner)
		return
	if(istype(brain_owner.remote_control, /obj/item/mod/control/pre_equipped/protean))
		brain_owner.remote_control = null
	if(isprotean(brain_owner) && !QDELING(brain_owner) && !special)
		brain_owner.Stun(INFINITY, ignore_canstun = TRUE)
	UnregisterSignal(brain_owner, list(COMSIG_LIVING_DEATH, COMSIG_MOB_STATCHANGE, COMSIG_MOVABLE_MOVED, COMSIG_CARBON_POST_ATTACH_LIMB, COMSIG_MOB_GHOSTIZE))

/obj/item/organ/brain/protean/proc/on_owner_dnr(mob/living/source, can_reenter)
	SIGNAL_HANDLER
	if(can_reenter || !installed_in(source))
		return
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(source)
	suit?.set_distress_signal(FALSE)

/obj/item/organ/brain/protean/proc/reject_from_body(mob/living/carbon/body)
	if(QDELETED(body) || owner != body || body.getorganslot(slot) != src || isprotean(body))
		return
	var/atom/fallback = body.drop_location() || body
	Remove()
	if(QDELETED(src) || owner || loc || QDELETED(fallback))
		return
	forceMove(fallback)
	if(!QDELETED(body) && !QDELETED(src) && !owner && loc == fallback)
		to_chat(body, span_danger("Ядро наномашин несовместимо с вашим телом!"))
		balloon_alert_to_viewers("отторжение!", vision_distance = 1)

/obj/item/organ/brain/protean/var/static/list/cached_visual_vars = list(
	"base_bp_icon", "species_id", "no_update", "species_color", "body_gender",
	"body_markings_list", "markings_color", "use_digitigrade", "digitigrade_type"
)

/obj/item/organ/brain/protean/proc/cache_limbs(mob/living/carbon/target)
	LAZYINITLIST(limb_cache)
	for(var/id in limb_cache.Copy())
		if(!target.limb_slots?[id])
			limb_cache -= id
	for(var/obj/item/bodypart/limb as anything in target.bodyparts)
		if(limb.limb_slot_id)
			limb_cache[limb.limb_slot_id] = snapshot_limb(limb)

/obj/item/organ/brain/protean/proc/on_limb_attached(mob/living/carbon/source, obj/item/bodypart/new_limb, special)
	SIGNAL_HANDLER
	if(QDELETED(src) || QDELETED(source) || owner != source || QDELETED(new_limb) || new_limb.owner != source)
		return
	LAZYINITLIST(limb_cache)
	limb_cache[new_limb.limb_slot_id] = snapshot_limb(new_limb)

/obj/item/organ/brain/protean/proc/snapshot_limb(obj/item/bodypart/limb)
	var/list/data = list("type" = limb.type)
	for(var/visual_var in cached_visual_vars)
		var/list/value = limb.vars[visual_var]
		data[visual_var] = islist(value) ? value.Copy() : value
	return data

// COMSIG_LIVING_REVIVE приходит до проверки успеха. Только выход из DEAD отменяет последствия смерти.
/obj/item/organ/brain/protean/proc/on_owner_status_changed(mob/living/carbon/source, new_stat, old_stat)
	SIGNAL_HANDLER
	if(old_stat != DEAD || new_stat == DEAD || !installed_in(source) || source.stat == DEAD || !isprotean(source))
		return
	deltimer(retreat_timer_id)
	retreat_timer_id = null
	end_transform()
	dead = FALSE
	cancel_repair()
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(source)
	suit?.set_distress_signal(FALSE)

/obj/item/organ/brain/protean/proc/on_owner_death(mob/living/source, gibbed)
	SIGNAL_HANDLER
	if(!installed_in(source) || !isprotean(source))
		return
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(source)
	suit?.stop_servo()

	if(dead || retreat_timer_id || !installed_in(source) || !isprotean(source))
		return

	retreat_timer_id = addtimer(CALLBACK(src, PROC_REF(emergency_retreat), source), 0, TIMER_STOPPABLE)

/obj/item/organ/brain/protean/proc/emergency_retreat(mob/living/carbon/body)
	if(!installed_in(body))
		return
	retreat_timer_id = null
	if(dead || body.stat != DEAD || !isprotean(body))
		return
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(body)
	if(QDELETED(suit))
		return
	end_transform()
	var/datum/species/mammal/protean/species = body.dna.species
	var/datum/action/innate/ability/slime_blobform/protean/puddle = locate() in species.form_abilities
	puddle?.reset_form()
	if(!installed_in(body) || body.stat != DEAD || retreat_timer_id || !species.is_active_on(body) || get_protean_modsuit(body) != suit)
		return
	dead = TRUE
	var/cycle = begin_transform(suit)
	var/moving = body.loc != suit
	if(!retreat_into_suit(body, suit, cycle) || !is_transform_current(cycle))
		end_transform(cycle)
		return
	body.remove_status_effect(/datum/status_effect/protean_low_power_mode/low_power)
	if(!is_transform_current(cycle) || body.loc != suit)
		end_transform(cycle)
		return
	suit.set_distress_signal(can_repair())
	if(moving)
		retreat_animation_timer_id = addtimer(CALLBACK(src, PROC_REF(finish_emergency_retreat), cycle), SUIT_TRANSFORMATION_DURATION, TIMER_STOPPABLE)
		return
	finish_emergency_retreat(cycle)

/obj/item/organ/brain/protean/proc/finish_emergency_retreat(cycle)
	if(!is_transform_current(cycle) || !dead || transform_user.stat != DEAD || transform_user.loc != transform_suit)
		end_transform(cycle)
		return
	var/mob/living/carbon/body = transform_user
	end_transform(cycle)
	if(IS_CHANGELING(body))
		to_chat(body, span_danger("Нечто аномальное пронизывает вашу наномассу и собирает её заново..."))
		revive_timer()
	else
		qdel(body.getorganslot(ORGAN_SLOT_STOMACH))
		if(installed_in(body))
			to_chat(body, span_danger("Без основной массы ваша хрупкая фабрика распадается. Вам потребуется помощь."))

/obj/item/organ/brain/protean/proc/retreat_into_suit(mob/living/carbon/body, obj/item/mod/control/pre_equipped/protean/suit, cycle)
	if(!is_transform_current(cycle) || transform_user != body || transform_suit != suit)
		return FALSE
	if(body.loc == suit)
		return TRUE
	var/atom/current_loc = body.drop_location()
	if(QDELETED(current_loc))
		return FALSE
	body.ExtinguishMob()
	if(!is_transform_current(cycle))
		return FALSE
	body.visible_message(span_warning("[body] втягивается в [suit]!"))
	body.invisibility = INVISIBILITY_ABSTRACT
	new /obj/effect/temp_visual/protean_to_suit(current_loc, body.dir)
	if(suit.loc == body && !body.transferItemToLoc(suit, current_loc, force = TRUE))
		return FALSE
	if(!is_transform_current(cycle) || body.contains(suit))
		return FALSE
	if(!suit.wearer)
		REMOVE_TRAIT(suit, TRAIT_NODROP, PROTEAN_TRAIT)
	body.forceMove(suit)
	return body.loc == suit

/obj/item/organ/brain/protean/on_life(seconds_per_tick, times_fired)
	. = ..()
	var/mob/living/carbon/body = owner
	if(dead || !installed_in(body) || !isprotean(body))
		return
	handle_refactory(body.getorganslot(ORGAN_SLOT_STOMACH))
	if(!installed_in(body) || !isprotean(body))
		return
	handle_orchestrator(body.getorganslot(ORGAN_SLOT_HEART))
	if(installed_in(body) && isprotean(body) && body.health <= HEALTH_THRESHOLD_FULLCRIT && !dead)

		owner.death()

/obj/item/organ/brain/protean/proc/handle_refactory(obj/item/organ/organ)
	var/mob/living/carbon/body = owner
	if(!body || body.loc == get_protean_modsuit(body))
		return
	if(istype(organ, /obj/item/organ/stomach/protean) && organ.installed_in(body) && !(organ.organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP)))
		return
	body.adjustBruteLoss(PROTEAN_MISSING_STOMACH_DAMAGE, forced = TRUE, only_organic = FALSE)
	if(!installed_in(body) || !isprotean(body) || body.getorganslot(ORGAN_SLOT_STOMACH) != organ)
		return
	if(istype(organ, /obj/item/organ/stomach/protean) && !(organ.organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP)))
		return
	if(COOLDOWN_FINISHED(src, refactory_cooldown))
		to_chat(body, span_warning("Без исправного рефактория ваша наномасса постепенно разрушается!"))
		COOLDOWN_START(src, refactory_cooldown, PROTEAN_ORGAN_WARNING_TIME)

/obj/item/organ/brain/protean/proc/handle_orchestrator(obj/item/organ/organ)
	var/mob/living/carbon/body = owner
	if(!body || !COOLDOWN_FINISHED(src, orchestrator_cooldown) || body.loc == get_protean_modsuit(body))
		return

	if(!istype(organ, /obj/item/organ/heart/protean) || !organ.installed_in(body) || (organ.organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP)))
		body.Knockdown(1 SECONDS)
		if(!installed_in(body) || !isprotean(body) || body.getorganslot(ORGAN_SLOT_HEART) != organ)
			return
		if(istype(organ, /obj/item/organ/heart/protean) && !(organ.organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP)))
			return
		body.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/protean_slowdown, multiplicative_slowdown = PROTEAN_STARVATION_SLOWDOWN)
		to_chat(body, span_warning("Без исправного оркестратора вам трудно передвигаться!"))
	else
		body.remove_movespeed_modifier(/datum/movespeed_modifier/protean_slowdown)

	COOLDOWN_START(src, orchestrator_cooldown, PROTEAN_ORGAN_WARNING_TIME)

/datum/movespeed_modifier/protean_slowdown
	variable = TRUE

/obj/item/organ/brain/protean/proc/go_into_suit(forced)
	set waitfor = FALSE
	var/mob/living/carbon/body = owner
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(body)
	if(!body || !suit || dead || body.loc == suit || !isturf(body.loc) || transform_user || rebuilding)
		return FALSE
	var/cycle = begin_transform(suit)
	if(!forced && !do_after(body, transform_delay))
		end_transform(cycle)
		return FALSE
	if(!is_transform_current(cycle))
		end_transform(cycle)
		return FALSE
	if(dead || !isturf(body.loc) || body.back != suit || body.incapacitated())
		end_transform(cycle)
		return FALSE
	body.ExtinguishMob()
	if(!is_transform_current(cycle) || body.back != suit)
		end_transform(cycle)
		return FALSE
	suit.retract_parts()
	if(!is_transform_current(cycle) || body.back != suit || !suit.drop_suit() || !is_transform_current(cycle) || body.contains(suit) || !isturf(body.loc) || suit.loc != body.loc)
		end_transform(cycle)
		return FALSE
	body.visible_message(span_warning("[body] втягивается в [suit]!"))
	body.invisibility = INVISIBILITY_ABSTRACT
	new /obj/effect/temp_visual/protean_to_suit(body.loc, body.dir)
	body.forceMove(suit)
	if(!is_transform_current(cycle) || body.loc != suit)
		end_transform(cycle)
		return FALSE
	body.remove_status_effect(/datum/status_effect/protean_low_power_mode/low_power)
	sleep(transform_animation)
	if(!is_transform_current(cycle) || body.loc != suit)
		end_transform(cycle)
		return FALSE
	end_transform(cycle)
	return TRUE

/obj/item/organ/brain/protean/proc/on_owner_moved(mob/living/source, atom/old_loc, dir, forced, list/old_locs)
	SIGNAL_HANDLER
	if(!installed_in(source) || source.loc == old_loc)
		return
	if(istype(old_loc, /obj/item/mod/control/pre_equipped/protean))
		var/obj/item/mod/control/pre_equipped/protean/old_suit = old_loc
		UnregisterSignal(old_loc, COMSIG_MOVABLE_MOVED)
		if(source.remote_control == old_loc)
			source.remote_control = null
			old_suit.stop_servo()
		if(installed_in(source) && source.loc != get_protean_modsuit(source))
			set_transform_traits(FALSE)
			source.SetStun(0)
	// Оба способа сворачивания дают эффекты только после попадания в собственный корпус.
	if(!istype(source.loc, /obj/item/mod/control/pre_equipped/protean) || !installed_in(source) || source.loc != get_protean_modsuit(source))
		return
	RegisterSignal(source.loc, COMSIG_MOVABLE_MOVED, PROC_REF(on_suit_moved), override = TRUE)
	source.remote_control = source.loc
	on_suit_moved(source.loc)
	set_transform_traits(TRUE)

/obj/item/organ/brain/protean/proc/on_suit_moved(obj/item/source, atom/old_loc, dir, forced, list/old_locs)
	SIGNAL_HANDLER
	if(!installed_in(owner) || source != owner.loc || isnull(owner.client))
		return
	if(isturf(source.loc))
		owner.reset_perspective(source.loc)
	else
		owner.reset_perspective(source)

/obj/item/organ/brain/protean/proc/leave_modsuit()
	set waitfor = FALSE
	var/mob/living/carbon/body = owner
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(body)
	if(!body || !suit || body.loc != suit || transform_user || rebuilding)
		return FALSE
	if(dead || body.stat == DEAD)
		to_chat(body, span_warning("Your mass is destroyed. You are unable to leave."))
		return FALSE
	var/cycle = begin_transform(suit)
	if(!do_after(body, transform_delay, suit, IGNORE_INCAPACITATED, progress_loc = body))
		end_transform(cycle)
		return FALSE
	if(!is_transform_current(cycle))
		end_transform(cycle)
		return FALSE
	if(dead || body.loc != suit || !get_turf(suit))
		end_transform(cycle)
		return FALSE
	// Части костюма убираем синхронно ДО дропа с носителя: отложенный
	// conceal из dropped() зависит от wearer, который к тому моменту уже
	// обнулён, и развёрнутые части остаются на бывшем носителе.
	suit.retract_parts()
	if(!is_transform_current(cycle) || !suit.drop_suit() || !is_transform_current(cycle) || body.loc != suit)
		end_transform(cycle)
		return FALSE
	var/datum/component/storage/storage = suit.loc?.GetComponent(/datum/component/storage)
	storage?.remove_from_storage(suit, get_turf(suit))
	if(!is_transform_current(cycle) || body.loc != suit || !get_turf(suit))
		end_transform(cycle)
		return FALSE
	suit.invisibility = INVISIBILITY_ABSTRACT
	new /obj/effect/temp_visual/protean_from_suit(get_turf(suit), body.dir)
	sleep(transform_animation)
	if(!is_transform_current(cycle))
		end_transform(cycle)
		return FALSE
	if(dead || body.loc != suit || !get_turf(suit))
		end_transform(cycle)
		return FALSE
	if(!suit.drop_suit() || !is_transform_current(cycle) || body.loc != suit || !get_turf(suit))
		end_transform(cycle)
		return FALSE
	body.forceMove(get_turf(suit))
	if(!is_transform_current(cycle) || body.loc == suit)
		end_transform(cycle)
		return FALSE
	if(body.get_item_by_slot(ITEM_SLOT_BACK))
		body.dropItemToGround(body.get_item_by_slot(ITEM_SLOT_BACK), TRUE)
	if(!is_transform_current(cycle))
		end_transform(cycle)
		return FALSE
	if(!body.equip_to_slot_if_possible(suit, ITEM_SLOT_BACK, disable_warning = TRUE) || !is_transform_current(cycle) || body.back != suit)
		end_transform(cycle)
		return FALSE
	body.apply_status_effect(/datum/status_effect/protean_low_power_mode/reform)
	body.visible_message(span_warning("[body] восстанавливает тело из [suit]!"))
	end_transform(cycle)
	return TRUE

/obj/item/organ/brain/protean/proc/replace_limbs()
	var/mob/living/carbon/body = owner
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(body)
	var/obj/item/organ/stomach/protean/stomach = body?.getorganslot(ORGAN_SLOT_STOMACH)
	if(!body || !suit || body.loc != suit || dead || rebuilding || transform_user)
		return FALSE
	if(!istype(stomach) || stomach.metal < PROTEAN_REBUILD_COST)
		to_chat(body, span_warning("Not enough metal to heal body!"))
		return FALSE
	if(!has_repairable_damage(body))
		to_chat(body, span_notice("Your body does not need repairs."))
		return FALSE
	rebuilding = TRUE
	rebuild_cycle++
	var/rebuild_id = rebuild_cycle
	var/cycle = transform_cycle
	var/ready = do_after(body, rebuild_time, suit, IGNORE_INCAPACITATED, progress_loc = body)
	if(rebuild_id == rebuild_cycle)
		rebuilding = FALSE
	if(cycle != transform_cycle)
		return FALSE
	if(!ready || QDELETED(src) || owner != body || QDELETED(suit) || get_protean_modsuit(body) != suit || body.loc != suit || dead)
		return FALSE
	if(QDELETED(stomach) || body.getorganslot(ORGAN_SLOT_STOMACH) != stomach || stomach.metal < PROTEAN_REBUILD_COST)
		return FALSE
	if(!has_repairable_damage(body))
		return FALSE
	stomach.metal -= PROTEAN_REBUILD_COST
	rebuild_limbs(body)
	rebuild_organs(body)
	return TRUE

/obj/item/organ/brain/protean/proc/has_repairable_damage(mob/living/carbon/body)
	if(!installed_in(body) || !isprotean(body))
		return FALSE
	var/datum/species/form = body.dna.species
	for(var/obj/item/bodypart/limb as anything in body.bodyparts)
		if(limb.brute_dam > 0 || limb.burn_dam > 0 || limb.stamina_dam > 0)
			return TRUE
	for(var/id in limb_cache)
		var/datum/limb_slot/place = body.limb_slots?[id]
		if(place?.regenerates && !body.limbs_by_id?[id])
			return TRUE
	for(var/organ_slot in repairable_roles)
		var/organ_type = form.resolve_organ_type(organ_slot)
		if(!form.can_grow_organ(body, organ_slot, organ_type))
			continue
		var/obj/item/organ/organ = body.getorganslot(organ_slot)
		if(!organ || organ.damage > 0 || (!istype(organ, organ_type) && !form.accepts_transplant(organ, form, organ_type)))
			return TRUE
	return FALSE

/obj/item/organ/brain/protean/proc/rebuild_limbs(mob/living/carbon/body)
	if(!installed_in(body) || !isprotean(body))
		return FALSE
	var/datum/species/form = body.dna.species
	for(var/obj/item/bodypart/existing as anything in body.bodyparts.Copy())
		if(!QDELETED(existing) && existing.owner == body)
			existing.heal_damage(existing.brute_dam, existing.burn_dam, existing.stamina_dam)
		if(!installed_in(body) || !form.is_active_on(body))
			return FALSE
	for(var/id in limb_cache?.Copy())
		var/datum/limb_slot/place = body.limb_slots?[id]
		if(!place?.regenerates || body.limbs_by_id?[id])
			continue
		var/list/cached = limb_cache[id]
		var/limb_type = cached["type"]
		if(!ispath(limb_type, /obj/item/bodypart))
			continue
		var/obj/item/bodypart/new_limb = new limb_type()
		if(QDELETED(new_limb) || new_limb.owner || new_limb.loc)
			continue
		for(var/visual_var in cached_visual_vars)
			var/list/value = cached[visual_var]
			new_limb.vars[visual_var] = islist(value) ? value.Copy() : value
		if(installed_in(body) && form.is_active_on(body))
			new_limb.attach_limb(body, special = TRUE, slot_id = id)
		if(!QDELETED(new_limb) && !new_limb.owner && !new_limb.loc && !length(new_limb.contents))
			qdel(new_limb)
		if(!installed_in(body) || !form.is_active_on(body))
			return FALSE
		if(!QDELETED(new_limb) && new_limb.owner == body && body.limbs_by_id?[id] == new_limb)
			new_limb.update_limb(TRUE)
	body.update_body(TRUE)
	if(installed_in(body) && form.is_active_on(body))
		body.update_body_parts()
		return TRUE
	return FALSE

/obj/item/organ/brain/protean/proc/rebuild_organs(mob/living/carbon/body)
	if(!installed_in(body) || !isprotean(body))
		return FALSE
	var/datum/species/form = body.dna.species
	for(var/organ_slot in repairable_roles)
		var/organ_type = form.resolve_organ_type(organ_slot)
		if(!form.can_grow_organ(body, organ_slot, organ_type))
			continue
		var/obj/item/organ/organ = body.getorganslot(organ_slot)
		if(!organ || (!istype(organ, organ_type) && !form.accepts_transplant(organ, form, organ_type)))
			form.grant_species_organ(body, organ_slot, organ, special = TRUE)
		else
			organ.setOrganDamage(0)
		if(!installed_in(body) || !form.is_active_on(body))
			return FALSE
	return TRUE

/obj/item/organ/brain/protean/proc/revive()
	repair_task = null
	var/mob/living/carbon/body = owner
	if(!can_repair())
		return
	var/obj/item/organ/stomach/protean/refactory = body.getorganslot(ORGAN_SLOT_STOMACH)
	if(!istype(refactory) || !refactory.installed_in(body) || (refactory.organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP)))
		return
	if(body.stat == DEAD)
		body.revive(full_heal = TRUE)
	else
		body.fully_heal()
	if(!installed_in(body) || !isprotean(body) || body.stat == DEAD)
		return
	dead = FALSE
	playsound(body, 'sound/machines/ping.ogg', 30)
	to_chat(body, span_warning("Вы восстановили всю свою массу!"))
	var/obj/item/mod/control/pre_equipped/protean/suit = get_protean_modsuit(body)
	suit?.set_distress_signal(FALSE)
	if(!QDELETED(body) && body.loc == suit)
		body.SetStun(0)

/obj/item/organ/brain/protean/proc/revive_timer()
	if(repair_task?.resolve() || !dead || !can_repair())
		return
	var/obj/item/organ/stomach/protean/refactory = owner.getorganslot(ORGAN_SLOT_STOMACH)
	if(!istype(refactory) || !refactory.installed_in(owner) || (refactory.organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP)))
		return
	// Отсоединение любой из двух деталей прерывает ремонт, даже если её сразу поставили обратно.
	var/duration = IS_CHANGELING(owner) ? PROTEAN_CHANGELING_REPAIR_TIME : PROTEAN_REPAIR_TIME
	var/datum/organ_task/task = refactory.while_installed(CALLBACK(src, PROC_REF(revive)), duration, owner.dna.species)
	if(task)
		repair_task = WEAKREF(task)
		balloon_alert_to_viewers("восстановление")

/obj/item/organ/brain/protean/proc/cancel_repair()
	var/datum/organ_task/task = repair_task?.resolve()
	repair_task = null
	if(task)
		qdel(task)

/obj/effect/temp_visual/protean_to_suit
	name = "to_suit"
	icon = PROTEAN_ORGAN_SPRITE
	icon_state = "to_puddle"
	duration = SUIT_TRANSFORMATION_DURATION

/obj/effect/temp_visual/protean_from_suit
	name = "from_suit"
	icon = PROTEAN_ORGAN_SPRITE
	icon_state = "from_puddle"
	duration = SUIT_TRANSFORMATION_DURATION

/obj/item/organ/brain/protean/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	if(!owner || owner.stat == DEAD)
		return
	switch(severity)
		if(PROTEAN_EMP_THRESHOLD to INFINITY)
			to_chat(owner, span_boldwarning("Your core nanites [pick("buzz erratically", "surge chaotically")]!"))
			owner.set_drugginess(max(owner.druggy, 40 SECONDS))
		else
			to_chat(owner, span_warning("Your core nanites feel [pick("fuzzy", "unruly", "sluggish")]."))
			owner.set_drugginess(max(owner.druggy, 20 SECONDS))

/obj/item/organ/brain/protean/proc/set_transform_traits(enabled)
	if(!owner)
		return
	if(enabled)
		GLOB.protean_listeners |= owner
	else
		GLOB.protean_listeners -= owner
	for(var/trait in TRANSFORM_TRAITS)
		if(enabled)
			ADD_TRAIT(owner, trait, PROTEAN_TRAIT)
		else
			REMOVE_TRAIT(owner, trait, PROTEAN_TRAIT)

/obj/item/organ/brain/protean/proc/can_repair()
	if(!installed_in(owner) || !isprotean(owner) || owner.suiciding)
		return FALSE
	var/mob/dead/observer/ghost = owner.get_ghost(TRUE)
	return !ghost || ghost.can_reenter_corpse

#undef TRANSFORM_TRAITS
#undef SUIT_TRANSFORMATION_DURATION

/obj/item/organ/brain/protean/proc/begin_transform(obj/item/mod/control/pre_equipped/protean/suit)
	transform_cycle++
	transform_user = owner
	transform_suit = suit
	user_invisibility = owner.invisibility
	suit_invisibility = suit.invisibility
	RegisterSignal(suit, COMSIG_PARENT_QDELETING, PROC_REF(on_transform_suit_deleted))
	return transform_cycle

/obj/item/organ/brain/protean/proc/is_transform_current(cycle)
	return cycle == transform_cycle && installed_in(owner) && isprotean(owner) && owner == transform_user && !QDELETED(transform_suit) && get_protean_modsuit(owner) == transform_suit

/obj/item/organ/brain/protean/proc/end_transform(cycle)
	if(!isnull(cycle) && cycle != transform_cycle)
		return
	transform_cycle++
	if(retreat_animation_timer_id)
		deltimer(retreat_animation_timer_id)
		retreat_animation_timer_id = null
	if(transform_user)
		transform_user.invisibility = user_invisibility
	if(transform_suit)
		UnregisterSignal(transform_suit, COMSIG_PARENT_QDELETING)
		transform_suit.invisibility = suit_invisibility
	transform_user = null
	transform_suit = null

/obj/item/organ/brain/protean/proc/on_transform_suit_deleted(datum/source)
	SIGNAL_HANDLER
	end_transform()
