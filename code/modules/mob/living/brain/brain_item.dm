#define BRAIN_DAMAGE_SYMPTOM_THRESHOLD 30
#define BRAIN_DAMAGE_SYMPTOM_CHANCE 3
#define BRAIN_DAMAGE_DROOL_CHANCE 25

/obj/item/organ/brain
	name = "brain"
	ru_name = "мозг"
	ru_name_capital = "Мозг"
	desc = "A piece of juicy meat found in a person's head."
	icon_state = "brain"
	throw_speed = 3
	throw_range = 5
	layer = ABOVE_MOB_LAYER
	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_BRAIN
	nanite_overflow_stage = NANITE_OVERFLOW_CRITICAL
	supported_operations = BRAIN_OP_SURGERY | BRAIN_OP_NECROSIS
	organ_flags = ORGAN_VITAL
	attack_verb = list("attacked", "slapped", "whacked")
	///The brain's organ variables are significantly more different than the other organs, with half the decay rate for balance reasons, and twice the maxHealth
	decay_factor = STANDARD_ORGAN_DECAY	/ 2		//30 minutes of decaying to result in a fully damaged brain, since a fast decay rate would be unfun gameplay-wise
	healing_factor = STANDARD_ORGAN_HEALING / 2

	maxHealth	= BRAIN_DAMAGE_DEATH
	low_threshold = 45
	high_threshold = 120
	installed_signals = list(COMSIG_CARBON_BRAIN_EFFECTS = PROC_REF(on_brain_effects))
	var/mob/living/brain/brainmob = null
	var/brain_death = FALSE //if the brainmob was intentionally killed by attacking the brain after removal, or by severe braindamage
	var/decoy_override = FALSE	//I apologize to the security players, and myself, who abused this, but this is going to go.
	var/changeling_original_vital
	var/changeling_original_decoy
	//two variables necessary for calculating whether we get a brain trauma or not
	var/damage_delta = 0

	var/list/datum/brain_trauma/traumas = list()
	// В интерфейсе орган остаётся внутри предмета и не занимает второй слот в теле.
	var/mob/living/carbon/linked_body

/obj/item/organ/brain/remove_for_transformation()
	return Remove(TRUE, TRUE)

/obj/item/organ/brain/shrimp
	name = "cerebral ganglia"
	ru_name = "надглоточные ганглии"
	ru_name_capital = "Надглоточные ганглии"
	desc = "Парные нервные узлы креветки. Объединяют сигналы органов чувств и хранят личность; их извлечение оставляет тело без сознания."

/datum/body_modification/organ_brain_shrimp
	item_type = /obj/item/organ/brain/shrimp
	organ_policy = list(
		"base" = /obj/item/organ/brain/shrimp,
	)

// Один физический носитель в черепе: сохраняет личность, травмы и предел прочности обычного мозга.
/obj/item/organ/brain/bone_marrow
	name = "awakened bone marrow"
	desc = "Пробуждённый костный мозг. Поддерживает сознание скелета, восприятие мира и речь через резонанс костей."
	icon_state = "tonguebone"
	ru_name = "пробуждённый костный мозг"
	ru_name_capital = "Пробуждённый костный мозг"
	life_functions = list(COMSIG_CARBON_METABOLISM = PROC_REF(metabolize_reagents))
	installed_signals = list(
		COMSIG_CARBON_BRAIN_EFFECTS = PROC_REF(on_brain_effects),
		COMSIG_CARBON_QUERY_SENSE = PROC_REF(offer_sense),
		COMSIG_CARBON_SENSE_IMPACT = PROC_REF(on_sense_impact),
	)
	var/deaf_until = 0

/obj/item/organ/brain/bone_marrow/Insert(mob/living/carbon/C, special = 0, no_id_transfer = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(.)
		C.update_tint()
		C.update_sight()

/obj/item/organ/brain/bone_marrow/Remove(special = FALSE, no_id_transfer = FALSE)
	. = ..()
	var/mob/living/carbon/body = .
	if(!QDELETED(body))
		body.update_tint()
		body.update_sight()

/obj/item/organ/brain/bone_marrow/applyOrganDamage(d, maximum = maxHealth)
	. = ..()
	if(!QDELETED(owner))
		owner.update_tint()

/obj/item/organ/brain/bone_marrow/proc/offer_sense(mob/living/carbon/body, role, datum/language/language)
	SIGNAL_HANDLER
	if(QDELETED(src) || owner != body || (role != ORGAN_SLOT_EYES && role != ORGAN_SLOT_EARS && role != ORGAN_SLOT_TONGUE))
		return
	. = COMPONENT_SENSE_PRESENT
	if(brain_death || (organ_flags & (ORGAN_FAILING | ORGAN_SYNTHETIC_EMP)))
		return
	switch(role)
		if(ORGAN_SLOT_EYES)
			return . | COMPONENT_SENSE_AVAILABLE
		if(ORGAN_SLOT_EARS)
			if(world.time >= deaf_until && !HAS_TRAIT(body, TRAIT_DEAF))
				return . | COMPONENT_SENSE_AVAILABLE
		if(ORGAN_SLOT_TONGUE)
			if(!language || is_type_in_typecache(language, GLOB.articulated_languages))
				return . | COMPONENT_SENSE_AVAILABLE

/obj/item/organ/brain/bone_marrow/proc/on_sense_impact(mob/living/carbon/body, role, strength, duration)
	SIGNAL_HANDLER
	if(owner != body || QDELETED(src) || (organ_flags & ORGAN_FAILING))
		return
	if(role == ORGAN_SLOT_EYES && strength > 0)
		body.blind_eyes(strength)
		body.blur_eyes(strength * 3)
	else if(role == ORGAN_SLOT_EARS)
		deaf_until = max(deaf_until, world.time + max(0, duration))

/obj/item/organ/brain/bone_marrow/can_perform_life_function(mob/living/carbon/body, function_signal, datum/subject)
	return ..() && (function_signal != COMSIG_CARBON_METABOLISM || !body.getorganslot(ORGAN_SLOT_LIVER))

/obj/item/organ/brain/bone_marrow/fully_heal_organ(admin_revive)
	deaf_until = 0
	. = ..()
	if(!QDELETED(owner))
		owner.update_tint()

// Реагенты действуют и выводятся без отдельной печени; бесплатной фильтрации токсинов нет.
/obj/item/organ/brain/bone_marrow/proc/metabolize_reagents(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/subject)
	body.reagents?.metabolize(body, delta_time, times_fired, can_overdose = TRUE)

/obj/item/organ/brain/contains_identity()
	return !!(brainmob?.mind || brainmob?.key)

/obj/item/organ/brain/Insert(mob/living/carbon/C, special = 0, no_id_transfer = FALSE, drop_if_replaced = TRUE)
	if(linked_body)
		return FALSE
	var/obj/item/organ/brain/previous = iscarbon(C) ? C.getorganslot(ORGAN_SLOT_BRAIN) : null
	var/datum/mind/previous_person = istype(previous) && !previous.decoy_override ? C.mind : null
	var/previous_origin = previous?.organ_origin
	if(previous_person || previous?.contains_identity())
		drop_if_replaced = TRUE
	// Аргументы родителю пересобираются, а не пробрасываются как есть: третий позиционный
	// у него - drop_if_replaced, а у мозга - no_id_transfer, поэтому голый ..() отдавал ему
	// FALSE, и старый мозг не выпадал на пол, а удалялся вместе с brainmob, унося разум
	// владельца безвозвратно.
	. = ..(C, special, drop_if_replaced)
	// Родитель отказал (не карбон, либо мозг уже стоит в этом теле) - тело нам не принадлежит,
	// и переименование, QDEL_NULL(brainmob) и перенос разума выполнять нельзя.
	if(!.)
		return

	var/is_changeling = C.mind?.has_antag_datum(/datum/antagonist/changeling)
	if(is_changeling)
		apply_changeling_effects()

	if(is_changeling && !no_id_transfer)	//congrats, you're trapped in a body you don't control
		name = initial(name)
		if(brainmob && !(C.stat == DEAD || (HAS_TRAIT(C, TRAIT_DEATHCOMA))))
			to_chat(brainmob, "<span class = danger>You can't feel your body! You're still just a brain!</span>")
		forceMove(C)
		C.update_hair()
		//Remove() обнулил owner траум - без восстановления они навсегда
		//рантаймят в on_life (Cannot read null.status_traits) у живого тела
		reattach_traumas()
		return

	if(brainmob)
		var/mob/living/brain/resident = brainmob
		var/datum/callback/validate = CALLBACK(src, PROC_REF(can_transfer_identity_to_body), C, resident)
		// При запрете извлечения личность остаётся в теле даже с пустым слотом.
		var/blocked_removal = previous_person && C.mind == previous_person
		var/transferred = TRUE
		if((C.mind || C.key || C.client) && (brainmob.mind || brainmob.key))
			transferred = FALSE
		else if(resident.mind)
			transferred = resident.mind.try_transfer_from(resident, C, validate = validate)
		else if(resident.key)
			var/resident_key = resident.key
			transferred = resident.transfer_ckey(C, validate = validate) && !QDELETED(C) && C.key == resident_key
		if(!transferred)
			if(!QDELETED(src) && owner == C)
				Remove(TRUE, TRUE)
				if(!QDELETED(src) && !owner && !QDELETED(C))
					forceMove(C.drop_location())
			// Возвращаем снятый при замене орган, если запрет сохранил в теле его владельца.
			if(blocked_removal && !QDELETED(C) && C.mind == previous_person && !C.getorganslot(ORGAN_SLOT_BRAIN))
				if(!QDELETED(previous) && !previous.owner && !previous.brainmob && previous.loc == get_turf(C) && previous.Insert(C, special = TRUE))
					previous.organ_origin = previous_origin
			return FALSE

		// Перенос вызывает и завершающие сигналы: они также могли заменить физический носитель.
		if(QDELETED(src) || !installed_in(C) || brainmob != resident || QDELETED(resident) || resident.loc != src)
			return FALSE
		QDEL_NULL(brainmob)

	name = initial(name)
	apply_neural_effects(C)

	//Update the body's icon so it doesnt appear debrained anymore
	C.update_hair()

// Проверяем тот же мозг и его содержимое после сигналов непосредственно перед переносом личности.
/obj/item/organ/brain/proc/can_transfer_identity_to_body(mob/living/carbon/body, mob/living/brain/resident)
	return !QDELETED(src) && installed_in(body) && body.getorganslot(ORGAN_SLOT_BRAIN) == src && !linked_body \
		&& !QDELETED(resident) && brainmob == resident && resident.loc == src && !body.mind && !body.key && !body.client

/obj/item/organ/brain/Remove(special = FALSE, no_id_transfer = FALSE)
	// Снимаем подписку до сигналов извлечения, пока новая установка ещё невозможна.
	if(owner && signal_procs?[owner]?[COMSIG_CARBON_BRAIN_TRAUMAS] && (src in owner.internal_organs))
		UnregisterSignal(owner, COMSIG_CARBON_BRAIN_TRAUMAS)
	. = ..()
	var/mob/living/carbon/C = .
	if(C && owner != C && linked_body != C)
		remove_neural_effects(C)

	if(C && !no_id_transfer)
		transfer_identity(C)
	// До transfer_identity() мозг должен оставаться рудиментарным для прежнего владельца.
	restore_changeling_effects()
	if(C)
		C.update_hair()

/obj/item/organ/brain/proc/apply_changeling_effects()
	if(isnull(changeling_original_vital))
		changeling_original_vital = organ_flags & ORGAN_VITAL
		changeling_original_decoy = decoy_override
	organ_flags &= ~ORGAN_VITAL
	decoy_override = TRUE

/obj/item/organ/brain/proc/restore_changeling_effects()
	if(!isnull(changeling_original_vital))
		organ_flags = (organ_flags & ~ORGAN_VITAL) | changeling_original_vital
		decoy_override = changeling_original_decoy
		changeling_original_vital = null
		changeling_original_decoy = null

/obj/item/organ/brain/proc/connect_neural_interface(mob/living/carbon/body)
	if(owner || linked_body || QDELETED(body) || !loc || loc != body.consciousness_carrier)
		return FALSE
	linked_body = body
	RegisterSignal(body, COMSIG_CARBON_QUERY_TRAUMA_BRAIN, PROC_REF(offer_trauma_brain))
	RegisterSignal(body, COMSIG_LIVING_MEDICAL_SCAN, PROC_REF(on_neural_scan))
	apply_neural_effects(body)
	return linked_body == body

/obj/item/organ/brain/proc/disconnect_neural_interface(mob/living/carbon/body)
	if(!body || linked_body != body)
		return
	UnregisterSignal(body, list(COMSIG_CARBON_QUERY_TRAUMA_BRAIN, COMSIG_LIVING_MEDICAL_SCAN, COMSIG_CARBON_BRAIN_TRAUMAS))
	linked_body = null
	remove_neural_effects(body)

/obj/item/organ/brain/proc/offer_trauma_brain(mob/living/carbon/body, list/response)
	SIGNAL_HANDLER
	if(!QDELETED(src) && !QDELETED(body) && body == linked_body && loc == body.consciousness_carrier && body.get_consciousness_component())
		response += src

// В отличие от постоянных функций органа, тик травм нужен только при непустом списке.
/obj/item/organ/brain/proc/update_trauma_subscription()
	var/mob/living/carbon/body = owner || linked_body
	if(QDELETED(src) || QDELETED(body) || (owner && !installed_in(body)))
		return
	if(!length(traumas))
		UnregisterSignal(body, COMSIG_CARBON_BRAIN_TRAUMAS)
	else if(!signal_procs?[body]?[COMSIG_CARBON_BRAIN_TRAUMAS])
		RegisterSignal(body, COMSIG_CARBON_BRAIN_TRAUMAS, PROC_REF(offer_trauma_tick))

/obj/item/organ/brain/proc/offer_trauma_tick(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/life_function/request, datum/subject)
	SIGNAL_HANDLER
	if(QDELETED(src) || QDELETED(body) || !length(traumas) || (owner != body && linked_body != body))
		return
	var/role = limb_mount ? "[limb_mount.primary_id]/[limb_mount.socket_id]" : slot
	// Штатная обработка травм уступает органу, явно замещающему эту функцию.
	request.offer(src, PROC_REF(process_brain_traumas), role, LIFE_PRIORITY_FALLBACK, TYPE_PROC_REF(/datum, can_perform_life_function))

/obj/item/organ/brain/can_perform_life_function(mob/living/carbon/body, function_signal, datum/subject)
	if(function_signal == COMSIG_CARBON_BRAIN_TRAUMAS)
		// Повреждение и ЭМИ не останавливают уже приобретённые травмы мозга.
		return !QDELETED(src) && !QDELETED(body) && body.get_trauma_brain() == src
	return ..()

/obj/item/organ/brain/proc/process_brain_traumas(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/subject)
	if(!length(traumas) || !can_perform_life_function(body, function_signal, subject))
		return
	var/datum/dna/current_dna = body.dna
	var/datum/species/current_species = current_dna?.species
	var/list/current_layout = current_species?.organ_layout
	var/datum/biological_tick/tick = astype(subject, /datum/biological_tick)
	for(var/datum/brain_trauma/trauma as anything in traumas)
		if(QDELETED(src) || QDELETED(body) || body.stat == DEAD || LIFE_ANATOMY_CHANGED(body.dna, current_dna, current_species, current_layout) || (tick && (tick.body != body || !BIOLOGICAL_TICK_VALID(tick, FALSE))) || (owner != body && linked_body != body))
			return
		if(!QDELETED(trauma) && trauma.owner == body)
			trauma.on_life()

/obj/item/organ/brain/proc/on_brain_effects(mob/living/carbon/body, delta_time, times_fired, datum/biological_tick/tick)
	SIGNAL_HANDLER
	if(ishuman(body) && ORGAN_INSTALLED_IN(src, body))
		process_brain_effects(body, tick, src, damage)

// Для ММИ источник — само устройство в разъёме, а урон оно читает со своего ядра.
/obj/item/organ/brain/proc/process_brain_effects(mob/living/carbon/body, datum/biological_tick/tick, obj/item/source, brain_damage)
	SHOULD_CALL_PARENT(TRUE)
	SHOULD_NOT_SLEEP(TRUE)
	if(tick?.body != body || !BIOLOGICAL_TICK_VALID(tick, FALSE) || QDELETED(source) || body.get_anatomy_item(ORGAN_SLOT_BRAIN) != source)
		return
	if(brain_damage < BRAIN_DAMAGE_SYMPTOM_THRESHOLD)
		body.clear_mood_event_if_set("brain_damage")
		return
	SEND_SIGNAL(body, COMSIG_ADD_MOOD_EVENT, "brain_damage", /datum/mood_event/brain_damage)
	if(!BIOLOGICAL_TICK_VALID(tick, FALSE) || QDELETED(source) || body.get_anatomy_item(ORGAN_SLOT_BRAIN) != source)
		return
	if(!prob(BRAIN_DAMAGE_SYMPTOM_CHANCE) || body.dispatch_life_function(COMSIG_CARBON_BRAIN_SYMPTOM, 0, 0))
		return
	if(!BIOLOGICAL_TICK_VALID(tick, FALSE) || QDELETED(source) || body.get_anatomy_item(ORGAN_SLOT_BRAIN) != source)
		return
	if(prob(BRAIN_DAMAGE_DROOL_CHANCE))
		body.emote("drool")
	else
		body.say(pick_list_replacements(BRAIN_DAMAGE_FILE, "brain_damage"), forced = "brain damage")

/obj/item/organ/brain/proc/on_neural_scan(mob/living/carbon/body, datum/medical_scan/scan)
	SIGNAL_HANDLER
	if(body == linked_body && (scan.mode & MEDICAL_SCAN_HEALTH))
		scan.offer(src, PROC_REF(read_neural_scan))

/obj/item/organ/brain/proc/read_neural_scan(mob/living/carbon/body, datum/medical_scan/scan)
	SHOULD_NOT_SLEEP(TRUE)
	if(body != linked_body || loc != body.consciousness_carrier || !body.get_consciousness_component())
		return
	var/description = trim("[scan_damage(scan)] [scan_notes(scan)]")
	if(length(description))
		scan.add_diagnosis("[span_info("[capitalize(ru_name || name)]:")] [description]")

/obj/item/organ/brain/proc/apply_neural_effects(mob/living/carbon/body)
	reattach_traumas()
	if(QDELETED(body) || (body != owner && body != linked_body))
		return
	if(damage > BRAIN_DAMAGE_MILD)
		var/datum/skill_modifier/S
		ADD_SKILL_MODIFIER_BODY(/datum/skill_modifier/brain_damage, null, body, S)
	if(damage > BRAIN_DAMAGE_SEVERE)
		var/datum/skill_modifier/S
		ADD_SKILL_MODIFIER_BODY(/datum/skill_modifier/heavy_brain_damage, null, body, S)

/obj/item/organ/brain/proc/remove_neural_effects(mob/living/carbon/body)
	for(var/datum/brain_trauma/trauma as anything in traumas.Copy())
		if(QDELETED(trauma) || trauma.owner != body)
			continue
		trauma.on_lose(TRUE)
		if(!QDELETED(trauma) && trauma.owner == body)
			trauma.owner = null
	if(!QDELETED(body))
		REMOVE_SKILL_MODIFIER_BODY(/datum/skill_modifier/brain_damage, null, body)
		REMOVE_SKILL_MODIFIER_BODY(/datum/skill_modifier/heavy_brain_damage, null, body)
		if(ishuman(body) && !body.get_anatomy_item(ORGAN_SLOT_BRAIN))
			body.clear_mood_event_if_set("brain_damage")

/obj/item/organ/brain/proc/reattach_traumas()
	if(!length(traumas))
		return
	update_trauma_subscription()
	var/mob/living/carbon/body = owner || linked_body
	for(var/datum/brain_trauma/trauma as anything in traumas.Copy())
		if(QDELETED(body) || (body != owner && body != linked_body))
			return
		if(QDELETED(trauma) || trauma.owner == body)
			continue
		trauma.owner = body
		trauma.on_gain()

/obj/item/organ/brain/proc/transfer_identity(mob/living/L)
	// organ/Destroy зовёт Remove(TRUE): без этого удаляемый мозг заводил себе новый brainmob
	if(QDELETED(src) || QDELETED(L) || linked_body || (owner && (owner != L || (loc && loc != L) || owner.getorganslot(slot) != src)))
		return
	// Установленный носитель может подготовить перенос до извлечения. После сигналов связь должна остаться прежней.
	var/mob/living/carbon/expected_owner = owner
	var/atom/expected_location = loc
	name = "[L.name]'s [initial(name)]"
	// Во время завершающего сигнала установки прежний внутренний моб уже пуст, но ещё существует.
	// При немедленном извлечении возвращаем личность в него, сохраняя тот же физический мозг.
	if(brainmob && (QDELETED(brainmob) || brainmob.loc != src || brainmob.mind || brainmob.key || brainmob.client))
		return

	var/datum/mind/original = L.mind
	if(QDELETED(original))
		return
	var/mob/living/brain/recipient = brainmob || new /mob/living/brain(src)
	brainmob = recipient
	// Мозг из тела лежит в nullspace: метку полигона brainmob берёт у владельца.
	brainmob.training_origin = L.training_origin
	brainmob.name = L.real_name
	brainmob.real_name = L.real_name
	brainmob.timeofhostdeath = L.timeofdeath
	if(L.has_dna())
		var/mob/living/carbon/C = L
		if(!brainmob.stored_dna)
			brainmob.stored_dna = new /datum/dna/stored(brainmob)
		C.dna.copy_dna(brainmob.stored_dna)
		if(HAS_TRAIT(L, TRAIT_GENELESS))
			ADD_TRAIT(brainmob, TRAIT_GENELESS, ORGAN_TRAIT)
		if(HAS_TRAIT(L, TRAIT_NOCLONE))
			LAZYSET(brainmob.status_traits, TRAIT_NOCLONE, L.status_traits[TRAIT_NOCLONE])
		// Sandstorm edit: DNC Order quirk
		if(HAS_TRAIT(L, TRAIT_DNC_ORDER))
			LAZYSET(brainmob.status_traits, TRAIT_DNC_ORDER, L.status_traits[TRAIT_DNC_ORDER])
		// End Sandstorm edit
		SEND_SIGNAL(C, COMSIG_CARBON_BRAIN_SNAPSHOT, src, recipient)
	// Снимок не даёт обработчику права перенести нового владельца либо заменить получателя.
	if(QDELETED(L) || QDELETED(original) || L.mind != original || !can_receive_identity(recipient, expected_owner, expected_location) \
		|| (!decoy_override && !original.try_transfer_from(L, recipient, validate = CALLBACK(src, PROC_REF(can_receive_identity), recipient, expected_owner, expected_location))))
		var/free_recipient = !QDELETED(recipient) && !recipient.mind && !recipient.key && !recipient.client
		if(brainmob == recipient && (QDELETED(recipient) || recipient.loc != src || free_recipient))
			brainmob = null
		if(free_recipient && recipient.loc == src)
			qdel(recipient)
		return
	if(!QDELETED(recipient))
		to_chat(recipient, span_notice("Вы немного дезориентированы. Для мозга без тела это нормально."))

/obj/item/organ/brain/proc/can_receive_identity(mob/living/brain/recipient, mob/living/carbon/expected_owner, atom/expected_location)
	return !QDELETED(src) && owner == expected_owner && loc == expected_location && (!expected_owner || (!QDELETED(expected_owner) && expected_owner.getorganslot(slot) == src)) \
		&& !linked_body && !QDELETED(recipient) && brainmob == recipient && recipient.loc == src && !recipient.mind && !recipient.key && !recipient.client

/obj/item/organ/brain/attackby(obj/item/O, mob/user, params)
	user.DelayNextAction(CLICK_CD_MELEE)
	if(istype(O, /obj/item/organ_storage)) //BUG_PROBABLE_CAUSE
		return //Borg organ bags shouldn't be killing brains

	if(check_for_repair(O, user))
		return TRUE

	if(brainmob)
		O.attack(brainmob, user) //Oh noooeeeee

	if((organ_flags & ORGAN_FAILING) && O.is_drainable() && O.reagents.has_reagent(/datum/reagent/medicine/neurine)) //Neurine fixes dead brains
		. = TRUE //don't do attack animation.
		var/cached_Bdamage = brainmob?.health
		var/datum/reagent/medicine/neurine/N = reagents.has_reagent(/datum/reagent/medicine/neurine)
		var/datum/reagent/medicine/mannitol/M1 = reagents.has_reagent(/datum/reagent/medicine/mannitol)

		if(O.reagents.has_reagent(/datum/reagent/medicine/mannitol))//Just a quick way to bolster the effects if someone mixes up a batch.
			N.volume *= (M1.volume*0.5)

		if(!O.reagents.has_reagent(/datum/reagent/medicine/neurine, 10))
			to_chat(user, "<span class='warning'>There's not enough neurine in [O] to restore [src]!</span>")
			return

		user.visible_message("<span class='notice'>[user] starts to pour the contents of [O] onto [src].</span>", "<span class='notice'>You start to slowly pour the contents of [O] onto [src].</span>")
		if(!do_after(user, 6 SECONDS, src))
			to_chat(user, "<span class='warning'>You failed to pour [O] onto [src]!</span>")
			return

		user.visible_message("<span class='notice'>[user] pours the contents of [O] onto [src], causing it to reform its original shape and turn a slightly brighter shade of pink.</span>", "<span class='notice'>You pour the contents of [O] onto [src], causing it to reform its original shape and turn a slightly brighter shade of pink.</span>")
		setOrganDamage((damage - (0.10 * maxHealth)*(N.volume/10)))	//heals a small amount, and by using "setorgandamage", we clear the failing variable if that was up
		O.reagents.clear_reagents()

		if(cached_Bdamage <= HEALTH_THRESHOLD_DEAD) //Fixing dead brains yeilds a trauma
			if((cached_Bdamage <= HEALTH_THRESHOLD_DEAD) && (brainmob.health > HEALTH_THRESHOLD_DEAD))
				if(prob(80))
					gain_trauma_type(BRAIN_TRAUMA_MILD, natural_gain = TRUE)
				else if(prob(50))
					gain_trauma_type(BRAIN_TRAUMA_SEVERE, natural_gain = TRUE)
				else
					gain_trauma_type(BRAIN_TRAUMA_SPECIAL, natural_gain = TRUE)
		return

	if((organ_flags & ORGAN_FAILING) && O.is_drainable() && O.reagents.has_reagent(/datum/reagent/medicine/mannitol)) //attempt to heal the brain
		. = TRUE //don't do attack animation.
		var/datum/reagent/medicine/mannitol/M = reagents.has_reagent(/datum/reagent/medicine/mannitol)
		if(brain_death || brainmob?.health <= HEALTH_THRESHOLD_DEAD) //if the brain is fucked anyway, do nothing
			to_chat(user, "<span class='warning'>[src] is far too damaged, you'll have to use neurine on it!</span>")
			return

		if(!O.reagents.has_reagent(/datum/reagent/medicine/mannitol, 10))
			to_chat(user, "<span class='warning'>There's not enough mannitol in [O] to restore [src]!</span>")
			return

		user.visible_message("<span class='notice'>[user] starts to pour the contents of [O] onto [src].</span>", "<span class='notice'>You start to slowly pour the contents of [O] onto [src].</span>")
		if(!do_after(user, 6 SECONDS, src))
			to_chat(user, "<span class='warning'>You failed to pour [O] onto [src]!</span>")
			return

		user.visible_message("<span class='notice'>[user] pours the contents of [O] onto [src], causing it to reform its original shape and turn a slightly brighter shade of pink.</span>", "<span class='notice'>You pour the contents of [O] onto [src], causing it to reform its original shape and turn a slightly brighter shade of pink.</span>")
		setOrganDamage((damage - (0.05 * maxHealth)*(M.volume/10)))	//heals a small amount, and by using "setorgandamage", we clear the failing variable if that was up
		O.reagents.clear_reagents()
		return



/obj/item/organ/brain/examine(mob/user)
	. = ..()

	if(user.suiciding)
		. += "<span class='info'>It's started turning slightly grey. They must not have been able to handle the stress of it all.</span>"
	else if(brainmob)
		if(brainmob.get_ghost(FALSE, TRUE))
			if(brain_death || brainmob.health <= HEALTH_THRESHOLD_DEAD)
				. += "<span class='info'>It's lifeless and severely damaged, only the strongest of chems will save it.</span>"
			else if(organ_flags & ORGAN_FAILING)
				. += "<span class='info'>It seems to still have a bit of energy within it, but it's rather damaged... You may be able to restore it with some <b>mannitol</b>.</span>"
			else
				. += "<span class='info'>You can feel the small spark of life still left in this one.</span>"
		else if(organ_flags & ORGAN_FAILING)
			. += "<span class='info'>It seems particularly lifeless and is rather damaged... You may be able to restore it with some <b>mannitol</b> incase it becomes functional again later.</span>"
		else
			. += "<span class='info'>This one seems particularly lifeless. Perhaps it will regain some of its luster later.</span>"
	else
		if(decoy_override)
			if(organ_flags & ORGAN_FAILING)
				. += "<span class='info'>It seems particularly lifeless and is rather damaged... You may be able to restore it with some <b>mannitol</b> incase it becomes functional again later.</span>"
			else
				. += "<span class='info'>This one seems particularly lifeless. Perhaps it will regain some of its luster later.</span>"
		else
			. += "<span class='info'>This one is completely devoid of life.</span>"

/obj/item/organ/brain/attack(mob/living/carbon/C, mob/user)
	if(!istype(C))
		return ..()

	add_fingerprint(user)

	var/target_zone = zone_for_body(C)
	if(user.zone_selected != target_zone || !can_insert_into_zone(target_zone, C))
		return ..()

	if(target_zone == BODY_ZONE_HEAD)
		if((C.head && (C.head.flags_cover & HEADCOVERSEYES)) || (C.wear_mask && (C.wear_mask.flags_cover & MASKCOVERSEYES)) || (C.glasses && (C.glasses.flags_1 & GLASSESCOVERSEYES)))
			to_chat(user, span_warning("Сначала освободите голову пациента от мешающей экипировки!"))
			return
	else if(!get_location_accessible(C, target_zone))
		to_chat(user, span_warning("Одежда мешает установке мозга!"))
		return

	if(C.getorganslot(ORGAN_SLOT_BRAIN))
		return ..()
	if(owner || !C.get_bodypart(check_zone(target_zone)) || !user.temporarilyRemoveItemFromInventory(src))
		return

	if(!Insert(C))
		if(!QDELETED(user) && !QDELETED(src) && loc == user && !owner)
			user.put_in_hands(src)
		return
	var/body_zone_name = ru_kogo_zone(target_zone)
	if(C == user)
		C.visible_message(span_danger("[user] вставляет [src] себе в [body_zone_name]!"), span_userdanger("Вы вставляете [src] себе в [body_zone_name]!"))
	else
		C.visible_message(span_danger("[user] вставляет [src] в [body_zone_name] [C]!"), span_userdanger("[user] вставляет вам [src] в [body_zone_name]!"))
		to_chat(user, span_notice("Вы вставляете [src] в [body_zone_name] [C]."))

/obj/item/organ/brain/fully_heal_organ(admin_revive)
	// При нулевом уроне applyOrganDamage() не пересчитывает этот признак.
	brain_death = FALSE
	return ..()

/obj/item/organ/brain/applyOrganDamage(var/d, var/maximum = maxHealth)
	var/mob/living/carbon/patient = owner || linked_body
	if(d > 0 && linked_body && (linked_body.status_flags & GODMODE))
		return FALSE
	. = ..()
	if(!. || QDELETED(patient) || (patient != owner && patient != linked_body))
		return
	if(damage >= BRAIN_DAMAGE_DEATH) //rip
		if(patient.stat != DEAD)
			to_chat(patient, span_userdanger("В вашем мозгу гаснет последняя искра жизни..."))
			patient.death()
		brain_death = TRUE
	else
		brain_death = FALSE

/obj/item/organ/brain/check_damage_thresholds(mob/M)
	var/mob/living/carbon/patient = owner || linked_body
	. = ..()
	if(ishuman(patient) && prev_damage < BRAIN_DAMAGE_ASYNC_BLINKING && damage >= BRAIN_DAMAGE_ASYNC_BLINKING)
		var/obj/item/organ/eyes/eyes = patient.getorganslot(ORGAN_SLOT_EYES)
		if(eyes && !eyes.blink_enabled)
			eyes.ensure_blinking(patient)
	//if we're not more injured than before, return without gambling for a trauma
	if(damage <= prev_damage)
		if(damage < prev_damage && patient)
			if(prev_damage > BRAIN_DAMAGE_MILD && damage <= BRAIN_DAMAGE_MILD)
				REMOVE_SKILL_MODIFIER_BODY(/datum/skill_modifier/brain_damage, null, patient)
			if(prev_damage > BRAIN_DAMAGE_SEVERE && damage <= BRAIN_DAMAGE_SEVERE)
				REMOVE_SKILL_MODIFIER_BODY(/datum/skill_modifier/heavy_brain_damage, null, patient)
		return
	damage_delta = damage - prev_damage
	if(damage > BRAIN_DAMAGE_MILD)
		if(prob(damage_delta * (1 + max(0, (damage - BRAIN_DAMAGE_MILD)/100)))) //Base chance is the hit damage; for every point of damage past the threshold the chance is increased by 1% //learn how to do your bloody math properly goddamnit
			gain_trauma_type(BRAIN_TRAUMA_MILD, natural_gain = TRUE)
			if(prev_damage <= BRAIN_DAMAGE_MILD && patient)
				var/datum/skill_modifier/S
				ADD_SKILL_MODIFIER_BODY(/datum/skill_modifier/brain_damage, null, patient, S)
	if(damage > BRAIN_DAMAGE_SEVERE)
		if(prob(damage_delta * (1 + max(0, (damage - BRAIN_DAMAGE_SEVERE)/100)))) //Base chance is the hit damage; for every point of damage past the threshold the chance is increased by 1%
			if(prob(20))
				gain_trauma_type(BRAIN_TRAUMA_SPECIAL, natural_gain = TRUE)
			else
				gain_trauma_type(BRAIN_TRAUMA_SEVERE, natural_gain = TRUE)
			if(prev_damage <= BRAIN_DAMAGE_SEVERE && patient)
				var/datum/skill_modifier/S
				ADD_SKILL_MODIFIER_BODY(/datum/skill_modifier/heavy_brain_damage, null, patient, S)
	if (patient)
		if(patient.stat < UNCONSCIOUS) //conscious or soft-crit
			var/brain_message
			if(prev_damage < BRAIN_DAMAGE_MILD && damage >= BRAIN_DAMAGE_MILD)
				brain_message = "<span class='warning'>You feel lightheaded.</span>"
			else if(prev_damage < BRAIN_DAMAGE_SEVERE && damage >= BRAIN_DAMAGE_SEVERE)
				brain_message = "<span class='warning'>You feel less in control of your thoughts.</span>"
			else if(prev_damage < (BRAIN_DAMAGE_DEATH - 20) && damage >= (BRAIN_DAMAGE_DEATH - 20))
				brain_message = "<span class='warning'>You can feel your mind flickering on and off...</span>"

			if(.)
				. += "\n[brain_message]"
			else
				return brain_message

/obj/item/organ/brain/Destroy()
	// Удалением вложенного моба занимается контейнер, если моб всё ещё находится в нём.
	brainmob = null
	disconnect_neural_interface(linked_body)
	QDEL_LIST(traumas)
	if(owner?.mind)
		owner.mind.set_current(null)
	return ..()

//other types of brains

/obj/item/organ/brain/alien
	name = "alien brain"
	desc = "We barely understand the brains of terrestial animals. Who knows what we may find in the brain of such an advanced species?"
	icon_state = "brain-x"

/obj/item/organ/brain/ipc
	name = "positronic brain"
	ru_name = IPC_POSIBRAIN_NAME
	ru_name_capital = "Позитронный мозг"
	desc = "A cube of shining metal, four inches to a side and covered in shallow grooves. It has an IPC serial number engraved on the top. It is usually slotted into the head of synthetic crewmembers."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "posibrain-ipc"
	supported_operations = BRAIN_OP_REPAIR | BRAIN_OP_REBOOT
	organ_flags = ORGAN_NO_SPOIL // BLUEMOON ADD - мозг синтетиков не должен гнить, но если сделать его синтетическим, то он может полностью сломаться от ЭМИ (а там только замена). Так что такой флаг

/obj/item/organ/brain/slime
	name = "slime nucleus"
	desc = "A slimey membranous mass from a slimeperson."
	icon_state = "brain-s"

/obj/item/organ/brain/proc/check_for_repair(obj/item/item, mob/user)
	return FALSE


////////////////////////////////////TRAUMAS////////////////////////////////////////

/obj/item/organ/brain/proc/has_trauma_type(brain_trauma_type = /datum/brain_trauma, resilience = TRAUMA_RESILIENCE_ABSOLUTE)
	for(var/X in traumas)
		var/datum/brain_trauma/BT = X
		if(istype(BT, brain_trauma_type) && (BT.resilience <= resilience))
			return BT

/obj/item/organ/brain/proc/get_traumas_type(brain_trauma_type = /datum/brain_trauma, resilience = TRAUMA_RESILIENCE_ABSOLUTE)
	. = list()
	for(var/X in traumas)
		var/datum/brain_trauma/BT = X
		if(istype(BT, brain_trauma_type) && (BT.resilience <= resilience))
			. += BT

/obj/item/organ/brain/proc/can_gain_trauma(datum/brain_trauma/trauma, resilience, natural_gain = FALSE)
	var/mob/living/carbon/patient = owner || linked_body
	if(!ispath(trauma))
		trauma = trauma.type
	if(!initial(trauma.can_gain))
		return FALSE
	if(!resilience)
		resilience = initial(trauma.resilience)
	if(QDELETED(patient) || patient.stat == DEAD)
		return FALSE

	var/resilience_tier_count = 0
	for(var/X in traumas)
		if(istype(X, trauma))
			return FALSE
		var/datum/brain_trauma/T = X
		if(resilience == T.resilience)
			resilience_tier_count++

	var/max_traumas
	switch(resilience)
		if(TRAUMA_RESILIENCE_BASIC)
			max_traumas = TRAUMA_LIMIT_BASIC
		if(TRAUMA_RESILIENCE_SURGERY)
			max_traumas = TRAUMA_LIMIT_SURGERY
		if(TRAUMA_RESILIENCE_WOUND)
			max_traumas = TRAUMA_LIMIT_WOUND
		if(TRAUMA_RESILIENCE_LOBOTOMY)
			max_traumas = TRAUMA_LIMIT_LOBOTOMY
		if(TRAUMA_RESILIENCE_MAGIC)
			max_traumas = TRAUMA_LIMIT_MAGIC
		if(TRAUMA_RESILIENCE_ABSOLUTE)
			max_traumas = TRAUMA_LIMIT_ABSOLUTE

	if(natural_gain && resilience_tier_count >= max_traumas)
		return FALSE
	return TRUE

//Proc to use when directly adding a trauma to the brain, so extra args can be given
/obj/item/organ/brain/proc/gain_trauma(datum/brain_trauma/trauma, resilience, ...)
	var/list/arguments = list()
	if(args.len > 2)
		arguments = args.Copy(3)
	. = brain_gain_trauma(trauma, resilience, arguments)

//Direct trauma gaining proc. Necessary to assign a trauma to its brain. Avoid using directly.
/obj/item/organ/brain/proc/brain_gain_trauma(datum/brain_trauma/trauma, resilience, list/arguments)
	var/mob/living/carbon/patient = owner || linked_body
	if(!can_gain_trauma(trauma, resilience))
		return

	var/datum/brain_trauma/actual_trauma
	if(ispath(trauma))
		if(!LAZYLEN(arguments))
			actual_trauma = new trauma() //arglist with an empty list runtimes for some reason
		else
			actual_trauma = new trauma(arglist(arguments))
	else
		actual_trauma = trauma

	if(actual_trauma.brain) //we don't accept used traumas here
		WARNING("gain_trauma was given an already active trauma.")
		return

	traumas += actual_trauma
	actual_trauma.brain = src
	if(length(traumas) == 1)
		update_trauma_subscription()
	if(patient)
		actual_trauma.owner = patient
		actual_trauma.on_gain()
	if(resilience)
		actual_trauma.resilience = resilience
	SSblackbox.record_feedback("tally", "traumas", 1, actual_trauma.type)
	return actual_trauma

//Add a random trauma of a certain subtype
/obj/item/organ/brain/proc/gain_trauma_type(brain_trauma_type = /datum/brain_trauma, resilience, natural_gain = FALSE)
	var/list/datum/brain_trauma/possible_traumas = list()
	for(var/T in subtypesof(brain_trauma_type))
		var/datum/brain_trauma/BT = T
		if(can_gain_trauma(BT, resilience, natural_gain) && initial(BT.random_gain))
			possible_traumas += BT

	if(!LAZYLEN(possible_traumas))
		return

	var/trauma_type = pick(possible_traumas)
	return gain_trauma(trauma_type, resilience)

//Cure a random trauma of a certain resilience level
/obj/item/organ/brain/proc/cure_trauma_type(brain_trauma_type = /datum/brain_trauma, resilience = TRAUMA_RESILIENCE_BASIC)
	var/list/traumas = get_traumas_type(brain_trauma_type, resilience)
	if(LAZYLEN(traumas))
		qdel(pick(traumas))

/obj/item/organ/brain/proc/cure_all_traumas(resilience = TRAUMA_RESILIENCE_BASIC)
	var/list/traumas = get_traumas_type(resilience = resilience)
	for(var/X in traumas)
		qdel(X)

/obj/item/organ/brain/scan_damage(datum/medical_scan/scan)
	if(organ_flags & ORGAN_FAILING)
		return span_alert("Нейронная активность отсутствует. Рекомендован нейрин.")
	if(damage > BRAIN_DAMAGE_SEVERE)
		return span_alert("Высокий риск тяжёлых неврологических нарушений.")
	if(damage > BRAIN_DAMAGE_MILD)
		return span_alert("Риск неврологических нарушений.")
	return ..()

/obj/item/organ/brain/scan_failure(diagnosis)
	if(organ_flags & ORGAN_FAILING)
		return diagnosis
	return ..()

/obj/item/organ/brain/scan_notes(datum/medical_scan/scan)
	var/mob/living/carbon/patient = owner || linked_body
	// Учитываем маскировку травм у владельца.
	var/list/visible_traumas = patient.get_traumas()
	if(scan.advanced && damage > 0 && maxHealth > 0)
		. += " " + span_info("Активность: [round((1 - damage / maxHealth) * 100, 1)]%.")

	if(LAZYLEN(visible_traumas))
		var/list/trauma_text = list()
		for(var/datum/brain_trauma/B in visible_traumas)
			var/trauma_desc = ""
			switch(B.resilience)
				if(TRAUMA_RESILIENCE_SURGERY)
					trauma_desc += "серьёзной "
				if(TRAUMA_RESILIENCE_LOBOTOMY)
					trauma_desc += "глубоко укоренившейся "
				if(TRAUMA_RESILIENCE_MAGIC, TRAUMA_RESILIENCE_ABSOLUTE)
					trauma_desc += "неизлечимой "
			trauma_desc += B.scan_desc
			trauma_text += trauma_desc
		. += " " + span_alert("Церебральные травмы: [english_list(trauma_text)].")
	if(ishuman(patient) && scan.advanced)
		if(patient.hallucinating())
			. += " " + span_info("Галлюцинации.")
		if(patient.has_status_effect(/datum/status_effect/chem/enthrall))
			. += " " + span_info("Аномальная активность.")
		if(patient.reagents?.has_reagent(/datum/reagent/fermi/astral))
			if(patient.mind)
				. += " " + span_danger("Возможна одержимость.")
			else
				. += " " + span_notice("Астральная проекция.")

#undef BRAIN_DAMAGE_SYMPTOM_THRESHOLD
#undef BRAIN_DAMAGE_SYMPTOM_CHANCE
#undef BRAIN_DAMAGE_DROOL_CHANCE
