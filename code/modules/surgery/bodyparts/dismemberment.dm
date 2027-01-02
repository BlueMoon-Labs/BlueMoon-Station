
/obj/item/bodypart/proc/can_dismembered()
	if(dismemberable)
		return TRUE

// Решение о судьбе части принимается один раз, пока её ещё можно опросить на владельце.
/obj/item/bodypart/proc/dismember(dam_type = BRUTE, silent = TRUE, harmless = FALSE)
	SHOULD_CALL_PARENT(TRUE)
	var/mob/living/carbon/body = owner
	if(QDELETED(src) || QDELETED(body) || detaching || (body.status_flags & GODMODE) || HAS_TRAIT(body, TRAIT_NODISMEMBER))
		return FALSE
	var/response = SEND_SIGNAL(src, COMSIG_BODYPART_CHECK_DISMEMBER, body, dam_type, harmless)
	if((response & COMPONENT_LIMB_DISMEMBER_BLOCKED) || QDELETED(src) || QDELETED(body) || owner != body || detaching)
		return FALSE
	if(response & COMPONENT_LIMB_DISMEMBER_FATAL)
		body.death()
		return FALSE
	if(!dismemberable)
		return FALSE
	return perform_dismemberment(body, dam_type, silent, harmless, !(response & COMPONENT_LIMB_NO_BLEED))

/obj/item/bodypart/proc/perform_dismemberment(mob/living/carbon/body, dam_type, silent, harmless, can_bleed)
	if(!harmless)
		var/obj/item/bodypart/chest = body.get_bodypart(BODY_ZONE_CHEST)
		if(!QDELETED(chest) && chest != src)
			chest.receive_damage(clamp(brute_dam / 2 * chest.body_damage_coeff, 15, 50), clamp(burn_dam / 2 * chest.body_damage_coeff, 0, 50), wound_bonus = CANT_WOUND)
			if(QDELETED(src) || QDELETED(body) || owner != body)
				return FALSE
	if(!silent)
		body.visible_message(span_danger("<b>[body] теряет часть тела ([ru_name || name])!</b>"))
	if(!harmless)
		body.emote("realagony")
		SEND_SIGNAL(body, COMSIG_ADD_MOOD_EVENT, "dismembered", /datum/mood_event/dismembered)
	else
		body.emote("pain")
	if(QDELETED(src) || QDELETED(body) || owner != body)
		return FALSE
	var/dropped = drop_limb(dismembered = TRUE, voluntary = harmless)
	if(QDELETED(body) || owner == body)
		return FALSE
	body.update_equipment_speed_mods()
	if(!harmless && can_bleed)
		body.bleed(40)
	// Снятие уже состоялось, но обработчик мог забрать или уничтожить часть.
	if(!dropped || QDELETED(src) || owner || !isturf(loc))
		return TRUE
	if(!harmless)
		if(dam_type == BURN)
			burn()
			return TRUE
		add_mob_blood(body)
		if(can_bleed)
			body.bleed(rand(20, 40))
	var/direction = pick(GLOB.cardinals)
	var/t_range = rand(2, max(throw_range / 2, 2))
	var/turf/target_turf = get_turf(src)
	for(var/i in 1 to t_range - 1)
		var/turf/new_turf = get_step(target_turf, direction)
		if(!new_turf)
			break
		target_turf = new_turf
		if(new_turf.density)
			break
	throw_at(target_turf, throw_range, throw_speed)
	return TRUE

/obj/item/bodypart/head/dismember(dam_type = BRUTE, silent = TRUE, harmless = FALSE)
	if(!owner || HAS_TRAIT(owner, TRAIT_NODECAP))
		return FALSE
	return ..()

/obj/item/bodypart/chest/perform_dismemberment(mob/living/carbon/body, dam_type, silent, harmless, can_bleed)
	if(HAS_TRAIT(body, TRAIT_NOGUT))
		return FALSE
	var/turf/floor = get_turf(body)
	if(!floor)
		return FALSE
	var/mob/attacker = get_mob_by_ckey(body.lastattackerckey)
	var/fly_dir = attacker ? get_dir(attacker, body) : null
	if(can_bleed)
		body.bleed(50)
	playsound(floor, 'sound/misc/splort.ogg', 80, TRUE)
	. = list()
	var/list/organs = get_organs()
	var/obj/item/hidden = cavity_item
	if(body.consciousness_carrier && body.has_brain_in_bodypart(limb_slot_id))
		var/obj/item/carrier = body.remove_consciousness_carrier()
		if(!QDELETED(carrier))
			. += carrier
	for(var/obj/item/organ/organ as anything in organs)
		if(QDELETED(body) || QDELETED(src) || owner != body)
			return
		if(QDELETED(organ) || organ.owner != body || (organ.organ_flags & ORGAN_NO_DISMEMBERMENT) || organ.installed_limb_id(body) != limb_slot_id)
			continue
		organ.Remove()
		if(QDELETED(organ) || organ.owner || (organ.loc && organ.loc != body))
			continue
		organ.forceMove(floor)
		if(!QDELETED(organ) && !organ.owner && organ.loc == floor)
			organ.fly_away(fly_dir)
			. += organ
	if(QDELETED(body) || QDELETED(src) || owner != body)
		return
	if(!QDELETED(hidden) && hidden == cavity_item && hidden.loc == body)
		hidden.forceMove(floor)
		if(!QDELETED(hidden) && hidden.loc == floor)
			. += hidden
	if(length(.) && !QDELETED(body))
		body.visible_message(span_danger("<b>Внутренности [body] вываливаются на пол!</b>"))

//limb removal. The "special" argument is used for swapping a limb with a new one without the effects of losing a limb kicking in.
// "voluntary" marks deliberate detachment (например, модульные конечности) - квирк «Одна Жизнь» не должен уничтожать такую конечность.
/obj/item/bodypart/proc/drop_limb(special, dismembered, voluntary = FALSE)
	SHOULD_CALL_PARENT(TRUE)
	if(!owner || detaching || QDELETED(src))
		return
	detaching = TRUE
	var/atom/Tsec = owner.drop_location()
	var/mob/living/carbon/C = owner
	SEND_SIGNAL(C, COMSIG_CARBON_REMOVE_LIMB, src, special, dismembered, limb_slot_id, voluntary)
	if(QDELETED(src) || QDELETED(C) || owner != C)
		detaching = FALSE
		return
	SEND_SIGNAL(src, COMSIG_BODYPART_REMOVING, special)
	if(QDELETED(src) || QDELETED(C) || owner != C)
		detaching = FALSE
		return
	if(!special)
		detach_modules(C)
		if(QDELETED(src) || QDELETED(C) || owner != C)
			detaching = FALSE
			return
	var/list/detached_organs = special ? null : get_organs()
	update_limb(1)
	if(held_index && held_index <= length(C.hand_bodyparts) && C.hand_bodyparts[held_index] == src)
		C.dropItemToGround(C.get_item_for_held_index(held_index), TRUE)
	if(QDELETED(src) || QDELETED(C) || owner != C)
		detaching = FALSE
		return
	C.unindex_limb(src)
	native_limb = FALSE

	for(var/thing in scars)
		var/datum/scar/S = thing
		S.victim = null
		LAZYREMOVE(owner.all_scars, S)

	for(var/thing in wounds)
		var/datum/wound/W = thing
		W.remove_wound(TRUE)

	owner = null
	bleed_overlay_icon = null
	C.update_wound_overlays()
	C.update_bandage_overlays()

	for(var/datum/surgery/procedure as anything in C.surgeries?.Copy())
		if(procedure.operated_bodypart == src && !procedure.committing_step)
			qdel(procedure)

	for(var/obj/item/I in embedded_objects)
		embedded_objects -= I
		I.forceMove(src)
		I.unembedded()
	if(!C.has_embedded_objects())
		C.clear_alert("embeddedobject")
		SEND_SIGNAL(C, COMSIG_CLEAR_MOOD_EVENT, "embedded")

	if(!special)
		if(C.dna)
			for(var/X in C.dna.mutations) //some mutations require having specific limbs to be kept.
				var/datum/mutation/human/MT = X
				if(MT.limb_req && MT.limb_req == body_zone)
					C.dna.force_lose(MT)

		// Парный имплант уходит только с основной конечностью.
		for(var/obj/item/organ/organ as anything in detached_organs)
			if(QDELETED(organ) || organ.owner != C || organ.installed_limb_id(C) != limb_slot_id)
				continue
			organ.transfer_to_limb(src, C)
		if(C.consciousness_carrier && C.has_brain_in_bodypart(limb_slot_id))
			// Конечность уже отделена. Компонент снимет связь с телом даже при запрете переноса разума.
			C.consciousness_carrier.forceMove(src)

	SEND_SIGNAL(C, COMSIG_CARBON_POST_REMOVE_LIMB, src, special, dismembered, limb_slot_id, voluntary)
	if(QDELETED(src) || QDELETED(C))
		detaching = FALSE
		return
	update_icon_dropped()
	C.update_health_hud() //update the healthdoll
	C.update_body(FALSE, TRUE) // block recursive calls because we dont want to crash, i.e. don't tell a dullahan to update when dropping its limb
	C.update_hair()
	C.update_mobility()

	if(QDELETED(src) || owner || loc)
		detaching = FALSE
		return
	if(!Tsec)	// Tsec = null happens when a "dummy human" used for rendering icons on prefs screen gets its limbs replaced.
		qdel(src)
		return

	if(is_pseudopart)
		drop_organs(C)	//Psuedoparts shouldn't have organs, but just in case
		qdel(src)
		return

	forceMove(Tsec)
	detaching = FALSE
	// Перехваченная обработчиком часть уже не принадлежит инициатору снятия.
	return !QDELETED(src) && !owner && loc == Tsec

/**
  * get_mangled_state() is relevant for flesh and bone bodyparts, and returns whether this bodypart has mangled skin, mangled bone, or both (or neither i guess)
  *
  * Dismemberment for flesh and bone requires the victim to have the skin on their bodypart destroyed (either a critical cut or piercing wound), and at least a hairline fracture
  * (severe bone), at which point we can start rolling for dismembering. The attack must also deal at least 10 damage, and must be a brute attack of some kind (sorry for now, cakehat, maybe later)
  *
  * Returns: BODYPART_MANGLED_NONE if we're fine, BODYPART_MANGLED_FLESH if our skin is broken, BODYPART_MANGLED_BONE if our bone is broken, or BODYPART_MANGLED_BOTH if both are broken and we're up for dismembering
  */
/obj/item/bodypart/proc/get_mangled_state()
	. = BODYPART_MANGLED_NONE

	for(var/i in wounds)
		var/datum/wound/iter_wound = i
		if((iter_wound.wound_flags & MANGLES_BONE))
			. |= BODYPART_MANGLED_BONE
		if((iter_wound.wound_flags & MANGLES_FLESH))
			. |= BODYPART_MANGLED_FLESH

/**
  * try_dismember() is used, once we've confirmed that a flesh and bone bodypart has both the skin and bone mangled, to actually roll for it
  *
  * Mangling is described in the above proc, [/obj/item/bodypart/proc/get_mangled_state()]. This simply makes the roll for whether we actually dismember or not
  * using how damaged the limb already is, and how much damage this blow was for. If we have a critical bone wound instead of just a severe, we add +10% to the roll.
  * Lastly, we choose which kind of dismember we want based on the wounding type we hit with. Note we don't care about all the normal mods or armor for this
  *
  * Arguments:
  * * wounding_type: Either WOUND_BLUNT, WOUND_SLASH, or WOUND_PIERCE, basically only matters for the dismember message
  * * wounding_dmg: The damage of the strike that prompted this roll, higher damage = higher chance
  * * wound_bonus: Not actually used right now, but maybe someday
  * * bare_wound_bonus: ditto above
  */
/obj/item/bodypart/proc/try_dismember(wounding_type, wounding_dmg, wound_bonus, bare_wound_bonus)
	. = FALSE
	if(wounding_dmg < DISMEMBER_MINIMUM_DAMAGE)
		return

	var/base_chance = wounding_dmg + (get_damage() / max_damage * 50) // how much damage we dealt with this blow, + 50% of the damage percentage we already had on this bodypart
	if(locate(/datum/wound/blunt/critical) in wounds) // we only require a severe bone break, but if there's a critical bone break, we'll add 10% more
		base_chance += 10

	if(!prob(base_chance))
		return

	var/datum/wound/loss/dismembering = new
	return dismembering.apply_dismember(src, wounding_type)

//when a limb is dropped, the internal organs are removed from the mob and put into the limb
/obj/item/organ/proc/transfer_to_limb(obj/item/bodypart/LB, mob/living/carbon/C)
	if(!owner || owner != C || QDELETED(src))
		return
	Remove()
	if(QDELETED(src) || QDELETED(LB) || owner || (loc && loc != C))
		return
	forceMove(LB)

/obj/item/organ/brain/transfer_to_limb(obj/item/bodypart/LB, mob/living/carbon/C)
	..()
	// В других частях тела мозг остаётся обычным контейнером своего brainmob.
	var/obj/item/bodypart/head/head = LB
	if(!istype(head) || QDELETED(src) || loc != head)
		return
	head.brain = src
	if(brainmob)
		head.brainmob = brainmob
		brainmob = null
		// forceMove у мозгомоба перемещает его текущий контейнер.
		head.brainmob.doMove(head)
		head.brainmob.set_stat(DEAD)

/obj/item/organ/eyes/transfer_to_limb(obj/item/bodypart/LB, mob/living/carbon/C)
	..()
	var/obj/item/bodypart/head/head = LB
	if(istype(head) && !QDELETED(src) && loc == head)
		head.eyes = src

/obj/item/bodypart/chest/drop_limb(special, dismembered, voluntary)
	if(!special)
		return
	var/mob/living/carbon/body = owner
	. = ..()
	var/obj/item/item = cavity_item
	if(QDELETED(src) || owner || !body || QDELETED(item) || item.loc != body)
		return
	item.forceMove(src)
	if(!QDELETED(src) && !QDELETED(item) && item.loc == src && !bind_cavity_item(item))
		item.forceMove(drop_location())

/obj/item/bodypart/r_arm/drop_limb(special, dismembered, voluntary)
	var/mob/living/carbon/C = owner
	. = ..()
	if(!QDELETED(C) && owner != C && !special)
		if(C.handcuffed)
			C.handcuffed.forceMove(drop_location())
			C.handcuffed.dropped(C)
			C.handcuffed = null
			C.update_handcuffed()
		if(C.hud_used)
			var/atom/movable/screen/inventory/hand/R = C.hud_used.hand_slots["[held_index]"]
			if(R)
				R.update_icon()
		if(C.gloves)
			C.dropItemToGround(C.gloves, TRUE)
		C.update_inv_gloves() //to remove the bloody hands overlay


/obj/item/bodypart/l_arm/drop_limb(special, dismembered, voluntary)
	var/mob/living/carbon/C = owner
	. = ..()
	if(!QDELETED(C) && owner != C && !special)
		if(C.handcuffed)
			C.handcuffed.forceMove(drop_location())
			C.handcuffed.dropped(C)
			C.handcuffed = null
			C.update_handcuffed()
		if(C.hud_used)
			var/atom/movable/screen/inventory/hand/L = C.hud_used.hand_slots["[held_index]"]
			if(L)
				L.update_icon()
		if(C.gloves)
			C.dropItemToGround(C.gloves, TRUE)
		C.update_inv_gloves() //to remove the bloody hands overlay


/obj/item/bodypart/r_leg/drop_limb(special, dismembered, voluntary)
	if(owner && !special)
		if(owner.legcuffed)
			owner.legcuffed.forceMove(owner.drop_location()) //At this point bodypart is still in nullspace
			owner.legcuffed.dropped(owner)
			owner.legcuffed = null
			owner.update_inv_legcuffed()
		if(owner.shoes)
			owner.dropItemToGround(owner.shoes, TRUE)
	return ..()

/obj/item/bodypart/l_leg/drop_limb(special, dismembered, voluntary) //copypasta
	if(owner && !special)
		if(owner.legcuffed)
			owner.legcuffed.forceMove(owner.drop_location())
			owner.legcuffed.dropped(owner)
			owner.legcuffed = null
			owner.update_inv_legcuffed()
		if(owner.shoes)
			owner.dropItemToGround(owner.shoes, TRUE)
	return ..()

/obj/item/bodypart/head/drop_limb(special, dismembered, voluntary)
	if(!owner)                            // ← ранний выход
		return
	if(!special)
		//Drop all worn head items
		for(var/X in list(owner.glasses, owner.ears, owner.wear_mask, owner.head))
			var/obj/item/I = X
			owner.dropItemToGround(I, TRUE)

	owner.wash_cream() //clean creampie overlay

	//Handle dental implants
	for(var/datum/action/item_action/hands_free/activate_pill/AP in owner.actions)
		AP.Remove(owner)
		var/obj/pill = AP.target
		if(pill)
			pill.forceMove(src)

	name = "[owner.real_name]'s head"
	return ..()

// Проверяем новое место и право замены до снятия прежнего протеза.
/obj/item/bodypart/proc/replace_limb(mob/living/carbon/body, special, slot_id)
	return attach_limb(body, special, slot_id, TRUE)

/obj/item/bodypart/proc/fits_anatomy(mob/living/carbon/body, slot_id, list/proposed)
	return TRUE

/obj/item/bodypart/proc/compatible_limb_slot(mob/living/carbon/body, slot_id, special, replacing)
	var/datum/limb_slot/place = body.limb_slots?[slot_id]
	if(!place?.accepts(src) || detaching || (body.limbs_by_id[slot_id] && !replacing) || !fits_installed_modules(body, slot_id))
		return FALSE
	if(place.hand_index && (place.hand_index > length(body.hand_bodyparts) || body.hand_bodyparts[place.hand_index] != body.limbs_by_id[slot_id]))
		return FALSE
	return fits_anatomy(body, slot_id)

/obj/item/bodypart/head/compatible_limb_slot(mob/living/carbon/body, slot_id, special, replacing)
	return (!replacing || special || !body.limbs_by_id[slot_id]) && ..()

/obj/item/bodypart/proc/on_limb_attached(mob/living/carbon/body, special)
	return

// При смене схемы проверяем все новые части до снятия хотя бы одной прежней.
/obj/item/bodypart/proc/approve_attachment(mob/living/carbon/body, special, slot_id)
	SHOULD_CALL_PARENT(TRUE)
	var/obj/item/bodypart/old = body.limbs_by_id[slot_id]
	var/atom/previous_location = loc
	if(SEND_SIGNAL(body, COMSIG_CARBON_ATTACH_LIMB, src, special, slot_id, old) & COMPONENT_NO_ATTACH)
		return FALSE
	return !QDELETED(src) && !QDELETED(body) && !owner && previous_location == loc && body.limbs_by_id[slot_id] == old

/obj/item/bodypart/proc/attach_limb(mob/living/carbon/C, special, slot_id, replacing = FALSE)
	SHOULD_CALL_PARENT(TRUE)
	if(!istype(C) || QDELETED(C) || QDELETED(src) || owner)
		return FALSE
	if(!slot_id)
		slot_id = C.limb_slots?[limb_slot_id] ? limb_slot_id : body_zone
	if(!compatible_limb_slot(C, slot_id, special, replacing) || !approve_attachment(C, special, slot_id))
		return FALSE
	return attach_approved_limb(C, special, slot_id, replacing)

/obj/item/bodypart/proc/attach_approved_limb(mob/living/carbon/C, special, slot_id, replacing = FALSE)
	SHOULD_CALL_PARENT(TRUE)
	if(QDELETED(src) || QDELETED(C) || owner || !compatible_limb_slot(C, slot_id, special, replacing))
		return FALSE
	var/obj/item/bodypart/old = C.limbs_by_id[slot_id]
	var/atom/previous_location = loc
	// Перемещение из инструмента или лотка также вызывает сигналы. Прежняя часть пока остаётся на месте.
	moveToNullspace()
	if(QDELETED(C) || QDELETED(src) || owner || loc || C.limbs_by_id[slot_id] != old || !compatible_limb_slot(C, slot_id, special, replacing))
		if(!QDELETED(src) && !owner && !loc && !QDELETED(previous_location))
			forceMove(previous_location)
		return FALSE
	var/was_native = old?.native_limb
	if(old)
		old.drop_limb(TRUE)
	if(QDELETED(C) || QDELETED(src) || owner || loc || !C.index_limb(src, slot_id))
		if(!QDELETED(C) && !QDELETED(old) && !old.owner && !C.limbs_by_id[slot_id] && old.loc == C.drop_location())
			old.native_limb = was_native
			if(!old.attach_limb(C, TRUE, slot_id) && !QDELETED(old) && !old.owner)
				old.native_limb = FALSE
		if(!QDELETED(src) && !owner && !loc && !QDELETED(previous_location))
			forceMove(previous_location)
		return FALSE
	return finish_attachment(C, special, slot_id)

// Уведомления выходят после регистрации всех мест, если установлена целая схема.
/obj/item/bodypart/proc/finish_attachment(mob/living/carbon/C, special, slot_id)
	SHOULD_CALL_PARENT(TRUE)
	if(QDELETED(src) || QDELETED(C) || owner != C || C.limbs_by_id[slot_id] != src)
		return FALSE
	on_limb_attached(C, special)
	if(QDELETED(src) || QDELETED(C) || owner != C)
		return FALSE
	if(held_index)
		if(C.dna?.species?.mutanthands && !C.dna.losing_species && !is_pseudopart)
			C.put_in_hand(new C.dna.species.mutanthands(), held_index)
		if(C.hud_used)
			var/atom/movable/screen/inventory/hand/hand = C.hud_used.hand_slots["[held_index]"]
			if(hand)
				hand.update_icon()
		C.update_inv_gloves()

	// Занято только одно место. Завершающий шаг собственной операции закончит её сам.
	for(var/datum/surgery/procedure as anything in C.surgeries?.Copy())
		if(procedure.operated_limb_id == slot_id && !procedure.operated_bodypart && !procedure.committing_step)
			qdel(procedure)

	for(var/obj/item/carrier in contents.Copy())
		var/socket_id = stored_sockets?[carrier]
		if(socket_id)
			if(!install_module(carrier, socket_id, special = TRUE) && !QDELETED(carrier) && carrier.loc == src)
				carrier.forceMove(get_turf(C))
			continue
		if(!carrier.GetComponent(/datum/component/consciousness_carrier))
			if(isorgan(carrier))
				reattach_organ(C, carrier)
			continue
		var/target_zone = C.dna?.species?.resolve_organ_zone(ORGAN_SLOT_BRAIN)
		if(target_zone && C.anatomy_limb_id(ORGAN_SLOT_BRAIN, target_zone) == limb_slot_id && C.install_consciousness_carrier(carrier))
			continue
		if(!QDELETED(carrier) && carrier.loc == src)
			carrier.forceMove(get_turf(C))

	for(var/thing in scars)
		var/datum/scar/S = thing
		S.victim = C
		LAZYADD(C.all_scars, thing)

	// drop_limb() снимает раны из all_wounds жертвы, но оставляет их в wounds конечности. Из-за
	// этого apply_wound() сравнивал рану САМУ С СОБОЙ в проверке дублей и делал ей qdel: пришитая
	// обратно конечность возвращалась без своих ран. Восстанавливаем связь напрямую, по снапшоту -
	// apply_wound здесь не годится, он считает рану новой и дублирует записи с подпиской.
	for(var/datum/wound/W as anything in wounds?.Copy())
		W.reattach_to_victim(C)

	update_bodypart_damage_state()
	update_disabled()

	C.updatehealth()
	C.update_body(FALSE, TRUE) // again block recursive calls because dullahans will try update their icons by regenerating their head
	C.update_hair()
	C.update_damage_overlays()
	C.update_wound_overlays()
	C.update_mobility()
	SEND_SIGNAL(src, COMSIG_BODYPART_ATTACHED)
	if(!QDELETED(C) && !QDELETED(src) && owner == C)
		SEND_SIGNAL(C, COMSIG_CARBON_POST_ATTACH_LIMB, src, special, slot_id)
	return !QDELETED(src) && !QDELETED(C) && owner == C && C.limbs_by_id[slot_id] == src

// Пришивание не должно вытеснить работающий орган реципиента, в том числе
// через второй слот парного импланта. После извлечения зона донора уже сброшена.
/obj/item/bodypart/proc/reattach_organ(mob/living/carbon/recipient, obj/item/organ/organ)
	if(QDELETED(organ) || organ.owner || organ.loc != src)
		return FALSE
	var/target_zone = organ.zone_for_body(recipient)
	var/compatible = target_zone && recipient.anatomy_limb_id(organ.slot, target_zone) == limb_slot_id
	if(organ.limb_socket)
		return install_module(organ, organ.limb_socket, special = TRUE)
	if(compatible)
		for(var/slot in organ.get_organ_slots())
			if(recipient.get_anatomy_item(slot) || (slot == ORGAN_SLOT_BRAIN && recipient.brain_in_head() != (body_zone == BODY_ZONE_HEAD)))
				compatible = FALSE
				break
	if(compatible)
		organ.Insert(recipient)
	if(QDELETED(organ))
		return FALSE
	if(!organ.owner && organ.loc == src)
		organ.forceMove(get_turf(recipient))
	return organ.owner == recipient

/obj/item/bodypart/head/on_limb_attached(mob/living/carbon/C, special)
	// Перерисовка после установки органов и помады обновит real_name головы из тела реципиента.
	var/donor_name = real_name
	var/transfer_name = C.brain_in_head() && !C.get_anatomy_item(ORGAN_SLOT_BRAIN)
	if(brain)
		restore_brainmob()
		transfer_name = reattach_organ(C, brain)
		brain = null
	eyes = null

	if(ishuman(C))
		var/mob/living/carbon/human/H = C
		H.hair_color = hair_color
		H.hair_style = hair_style
		H.facial_hair_color = facial_hair_color
		H.facial_hair_style = facial_hair_style
		if(!special && H.dna)
			hair_paint_copy_features(detached_hair_paint, H.dna.features)
			if(detached_hair_paint)
				H.restore_hair_paint_appearance(check_identity_color = FALSE)
				if(hair_paint_get(H))
					H.update_hair_paint_identity(FALSE)
				if(hair_paint_get(H, TRUE))
					H.update_hair_paint_identity(TRUE)
		detached_hair_paint = null
		H.update_lips(lip_style, lip_color, stored_lipstick_trait)
	if(donor_name && transfer_name)
		C.real_name = donor_name
	real_name = ""
	name = initial(name)

	//Handle dental implants
	for(var/obj/item/reagent_containers/pill/P in src)
		for(var/datum/action/item_action/hands_free/activate_pill/AP in P.actions)
			P.forceMove(C)
			AP.Grant(C)
			break

//Regenerates all limbs. Returns amount of limbs regenerated
/mob/living/proc/regenerate_limbs(noheal = FALSE, list/excluded_limbs = list())
	SEND_SIGNAL(src, COMSIG_LIVING_REGENERATE_LIMBS, noheal, excluded_limbs)

/mob/living/carbon/regenerate_limbs(noheal = FALSE, list/excluded_limbs = list())
	. = ..()
	for(var/id in limb_slots)
		var/datum/limb_slot/place = limb_slots[id]
		if(!place.regenerates || (id in excluded_limbs) || (place.zone in excluded_limbs) || limbs_by_id[id])
			continue
		if(place.aliases && length(place.aliases & excluded_limbs))
			continue
		. += regenerate_limb(id, noheal)

/mob/living/proc/regenerate_limb(limb_zone, noheal)
	return

/mob/living/carbon/regenerate_limb(limb_zone, noheal)
	. = grow_limb_in_slot(get_surgery_zone(src, limb_zone), TRUE, noheal)
	// Желейный язык сохраняется в груди, а выбранный головной язык восстанавливаем по схеме вида.
	if(. && limb_zone == BODY_ZONE_HEAD && !noheal && isjellyperson(src) && !getorganslot(ORGAN_SLOT_TONGUE))
		dna.species.grant_species_organ(src, ORGAN_SLOT_TONGUE)

//органы смешно отлетают от стороны атакующего
/obj/item/organ/proc/fly_away(from_dir = null)
	if(QDELETED(src) || !isturf(loc))
		return
	var/angle = from_dir ? 90 - dir2angle(from_dir) + rand(-60, 60) : rand(0, 360)
	var/dist = rand(6, 20)
	animate(src, pixel_x=cos(angle)*dist, pixel_y=sin(angle)*dist, time = 3, easing = ELASTIC_EASING | EASE_OUT)
