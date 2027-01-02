/obj/item/organ/heart/gland/heal
	true_name = "organic replicator"
	cooldown_low = 200
	cooldown_high = 400
	uses = -1
	human_only = TRUE
	icon_state = "health"
	mind_control_uses = 3
	mind_control_duration = 3000
	var/datum/weakref/blood_recovery

/obj/item/organ/heart/gland/heal/activate()
	if(!ownerCheck() || !(owner.mob_biotypes & MOB_ORGANIC))
		return
	var/mob/living/carbon/human/body = owner
	var/datum/species/form = body.dna?.species
	if(!form?.is_active_on(body))
		return
	for(var/obj/item/organ/cyberimp/implant in body.internal_organs)
		var/atom/fallback = body.drop_location()
		implant.Remove()
		if(!QDELETED(implant) && !implant.owner && !implant.loc && !QDELETED(fallback))
			implant.forceMove(fallback)
		if(form.is_active_on(body) && owner == body && !QDELETED(implant) && !implant.owner)
			expel(body, implant)
		return

	var/obj/item/organ/liver = body.getorganslot(ORGAN_SLOT_LIVER)
	if(!liver || liver.damage > liver.maxHealth / 2 || istype(liver, /obj/item/organ/liver/cybernetic))
		if(replace_organ(body, ORGAN_SLOT_LIVER, liver))
			return

	var/obj/item/organ/lungs = body.getorganslot(ORGAN_SLOT_LUNGS)
	if((!lungs && (HAS_TRAIT_FROM(body, TRAIT_AUXILIARY_LUNGS, SPECIES_TRAIT) || !HAS_TRAIT(body, TRAIT_NOBREATH))) || istype(lungs, /obj/item/organ/lungs/cybernetic))
		if(replace_organ(body, ORGAN_SLOT_LUNGS, lungs))
			return

	var/obj/item/organ/eyes = body.getorganslot(ORGAN_SLOT_EYES)
	if(!eyes || HAS_TRAIT_FROM(body, TRAIT_NEARSIGHT, EYE_DAMAGE) || HAS_TRAIT_FROM(body, TRAIT_BLIND, EYE_DAMAGE) || istype(eyes, /obj/item/organ/eyes/robotic))
		if(form.can_grow_organ(body, ORGAN_SLOT_EYES, form.resolve_organ_type(ORGAN_SLOT_EYES)))
			replace_eyes(body, eyes, form)
			return

	for(var/id in body.limb_slots)
		var/datum/limb_slot/place = body.limb_slots[id]
		if(!place.regenerates || (!place.hand_index && !place.support) || body.has_brain_in_bodypart(id))
			continue
		var/obj/item/bodypart/limb = body.limbs_by_id[id]
		if(!limb || limb.get_damage() >= limb.max_damage / 2 || limb.is_robotic_limb(FALSE))
			replace_limb(body, id, limb, form)
			return

	if(body.get_blood_id() && !blood_recovery?.resolve())
		var/tox_amount = 0
		for(var/datum/reagent/toxin/toxin in body.reagents.reagent_list)
			tox_amount += body.reagents.get_reagent_amount(toxin.type)
		if(body.getToxLoss() > 40 || tox_amount > 10)
			body.visible_message(span_warning("[body] извергает потоки крови!"), span_userdanger("Вас внезапно рвёт кровью!"))
			keep_replacing_blood(body, form)
			return
		if(body.blood_volume < BLOOD_VOLUME_OKAY)
			body.blood_volume = BLOOD_VOLUME_NORMAL
			to_chat(body, span_warning("Вы чувствуете, как пульсирует кровь."))
			return

	var/obj/item/bodypart/chest = body.get_bodypart(BODY_ZONE_CHEST)
	if(chest && (chest.get_damage() >= chest.max_damage / 4 || chest.is_robotic_limb(FALSE)))
		replace_chest(body, chest)

/obj/item/organ/heart/gland/heal/proc/expel(mob/living/carbon/body, obj/item/organ/organ)
	body.visible_message(span_warning("[body] извергает [organ]!"), span_userdanger("Вас внезапно рвёт, изо рта выпадает [organ]!"))
	body.vomit(0, TRUE, TRUE, 1, FALSE, FALSE, FALSE, TRUE)

// Отсутствующая в схеме роль не блокирует лечение следующих частей тела.
/obj/item/organ/heart/gland/heal/proc/replace_organ(mob/living/carbon/body, role, obj/item/organ/previous)
	var/datum/species/form = body.dna.species
	var/organ_type = form.resolve_organ_type(role)
	if(!form.can_grow_organ(body, role, organ_type))
		return FALSE
	if(body.grow_organ_in_slot(role, organ_type, previous, drop_if_replaced = TRUE) && owner == body)
		if(!QDELETED(previous) && !previous.owner)
			expel(body, previous)
		else if(!previous)
			to_chat(body, span_warning("Вы чувствуете странное урчание внутри."))
	return TRUE

/obj/item/organ/heart/gland/heal/proc/replace_eyes(mob/living/carbon/body, obj/item/organ/eyes, datum/species/form)
	if(eyes)
		var/atom/fallback = body.drop_location()
		body.visible_message(span_warning("Глаза [body] выпадают из глазниц!"), span_userdanger("Ваши глаза выпадают из глазниц!"))
		playsound(body, 'sound/effects/splat.ogg', 50, TRUE)
		eyes.Remove()
		if(!QDELETED(eyes) && !eyes.owner && !eyes.loc && !QDELETED(fallback))
			eyes.forceMove(fallback)
	else
		to_chat(body, span_warning("Вы чувствуете шевеление за глазницами."))
	if(owner == body && form.is_active_on(body) && !body.getorganslot(ORGAN_SLOT_EYES))
		while_installed(CALLBACK(src, PROC_REF(finish_replace_eyes), body, form), rand(10 SECONDS, 20 SECONDS), form)

/obj/item/organ/heart/gland/heal/proc/finish_replace_eyes(mob/living/carbon/body, datum/species/form)
	if(owner == body && form.grant_species_organ(body, ORGAN_SLOT_EYES))
		body.visible_message(span_warning("У [body] вырастают новые глаза!"), span_userdanger("В ваших глазницах вырастают новые глаза!"))

/obj/item/organ/heart/gland/heal/proc/replace_limb(mob/living/carbon/body, id, obj/item/bodypart/limb, datum/species/form)
	var/datum/limb_slot/place = body.limb_slots[id]
	if(limb)
		body.visible_message(span_warning("[limb] внезапно отрывается от тела [body]!"), span_userdanger("[limb] внезапно отделяется от вашего тела!"))
		playsound(body, "desceration", 50, TRUE, -1)
		limb.drop_limb()
	else
		to_chat(body, span_warning("Вы чувствуете покалывание на месте утраченной конечности."))
	if(owner == body && form.is_active_on(body) && body.limb_slots[id] == place && !body.limbs_by_id[id])
		while_installed(CALLBACK(src, PROC_REF(finish_replace_limb), body, id, place), rand(15 SECONDS, 30 SECONDS), form)

/obj/item/organ/heart/gland/heal/proc/finish_replace_limb(mob/living/carbon/body, id, datum/limb_slot/place)
	if(owner != body || QDELETED(place) || body.limb_slots[id] != place || !place.regenerates || !body.grow_limb_in_slot(id, add_scar = TRUE))
		return
	if(QDELETED(body) || owner != body)
		return
	body.visible_message(span_warning("У [body] с громким треском отрастает конечность!"), span_userdanger("У вас с громким треском отрастает конечность!"), span_warning("Вы слышите громкий треск."))
	playsound(body, 'sound/magic/demon_consume.ogg', 50, TRUE)

/obj/item/organ/heart/gland/heal/proc/keep_replacing_blood(mob/living/carbon/body, datum/species/form)
	blood_recovery = null
	if(owner != body || !form.is_active_on(body) || !body.get_blood_id())
		return
	body.vomit(0, TRUE, FALSE, 3, FALSE, FALSE, FALSE, TRUE)
	if(owner != body || !form.is_active_on(body))
		return
	body.Stun(1.5 SECONDS)
	body.adjustToxLoss(-15, TRUE, TRUE)
	if(owner != body || !form.is_active_on(body))
		return
	body.adjust_integration_blood(20)
	var/keep_going = body.blood_volume < BLOOD_VOLUME_NORMAL || body.getToxLoss()
	for(var/datum/reagent/toxin/toxin in body.reagents.reagent_list)
		var/toxin_type = toxin.type
		body.reagents.remove_reagent(toxin_type, 4)
		if(body.reagents.has_reagent(toxin_type))
			keep_going = TRUE
	if(keep_going && owner == body && form.is_active_on(body))
		blood_recovery = WEAKREF(while_installed(CALLBACK(src, PROC_REF(keep_replacing_blood), body, form), 3 SECONDS, form))

/obj/item/organ/heart/gland/heal/proc/replace_chest(mob/living/carbon/body, obj/item/bodypart/chest)
	var/id = chest.limb_slot_id
	var/native = chest.native_limb
	var/mechanical = chest.is_robotic_limb(FALSE)
	var/atom/fallback = body.drop_location()
	var/obj/item/bodypart/replacement = body.newBodyPart(id)
	if(!replacement)
		return
	replacement.native_limb = TRUE
	if(QDELETED(body) || owner != body || body.limbs_by_id?[id] != chest || !replacement.replace_limb(body, TRUE, id))
		if(!QDELETED(replacement) && !replacement.owner && !replacement.loc)
			qdel(replacement)
		return
	if(native && !QDELETED(chest) && !chest.owner && chest.loc == fallback && !length(chest.contents))
		qdel(chest)
	if(owner != body || QDELETED(body))
		return
	var/list/dirs = GLOB.alldirs.Copy()
	if(mechanical)
		body.visible_message(span_warning("Грудь [body] выталкивает механические детали, замещая их плотью!"), span_userdanger("Ваша грудь выталкивает механические детали!"))
		playsound(body, 'sound/magic/clockwork/anima_fragment_attack.ogg', 50, TRUE)
		for(var/i in 1 to 3)
			var/obj/effect/decal/cleanable/robot_debris/debris = new(get_turf(body))
			debris.streak(dirs)
	else
		body.visible_message(span_warning("Грудь [body] сбрасывает повреждённую плоть!"), span_warning("Повреждённая плоть вашей груди быстро восстанавливается!"))
		playsound(body, 'sound/effects/splat.ogg', 50, TRUE)
		for(var/i in 1 to 3)
			var/obj/effect/decal/cleanable/blood/gibs/gibs = new(get_turf(body))
			gibs.streak(dirs)
