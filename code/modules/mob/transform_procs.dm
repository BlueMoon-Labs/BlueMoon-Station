#define TRANSFORMATION_DURATION 22

// Снимок создаётся до сигналов переноса. Замены и детали, занятые обработчиками, не принадлежат превращению.
/mob/living/carbon/proc/generated_anatomy_items()
	var/list/items = list()
	if(carrier_granted_by_species && consciousness_carrier)
		items[ORGAN_SLOT_BRAIN] = consciousness_carrier
	for(var/slot in dna?.species?.organ_sockets)
		var/datum/component/organ_socket/socket = get_organ_socket(slot)
		if(socket?.granted_by_species && socket.item)
			items[slot] = socket.item
	return items

/mob/living/carbon/proc/discard_transformation_organs(list/generated = internal_organs.Copy(), list/items)
	var/atom/fallback = drop_location()
	for(var/obj/item/organ/organ as anything in generated)
		if(QDELETED(organ) || organ.owner != src || organ.contains_identity())
			continue
		organ.remove_for_transformation()
		if(!QDELETED(organ))
			organ.discard_unclaimed(fallback)
	for(var/slot in items)
		var/obj/item/device = items[slot]
		if(QDELETED(src) || QDELETED(device) || device.loc != src)
			continue
		if(slot == ORGAN_SLOT_BRAIN)
			if(carrier_granted_by_species && consciousness_carrier == device)
				clear_consciousness_carrier()
			continue
		var/datum/component/organ_socket/socket = get_organ_socket(slot)
		if(!socket?.granted_by_species || socket.item != device || socket.disconnect() != device)
			continue
		if(!QDELETED(device) && device.loc == src && !(SEND_SIGNAL(device, COMSIG_ITEM_CHECK_SOCKET) & COMPONENT_ITEM_INSTALLED))
			qdel(device)

// Перенос между формами одного вида сохраняет источник выдачи. Квирки передают свои органы отдельно.
/mob/living/carbon/proc/transfer_transformation_organs(mob/living/carbon/destination)
	var/list/placements = list()
	var/source_species = dna?.species?.type
	var/atom/fallback = destination.drop_location() || drop_location()
	for(var/obj/item/organ/organ as anything in internal_organs.Copy())
		if(QDELETED(organ) || organ.owner != src || organ.organ_origin == ORGAN_ORIGIN_QUIRK)
			continue
		placements += new /datum/organ_placement(organ)
		organ.remove_for_transformation()
	for(var/datum/organ_placement/position as anything in placements)
		if(!position.install(destination, source_species && source_species == destination.dna?.species?.type))
			position.finish(null, null, fallback, committed = TRUE, drop_if_replaced = TRUE)
		qdel(position)
	if(!QDELETED(src) && !QDELETED(destination))
		SEND_SIGNAL(src, COMSIG_CARBON_TRANSFER_ANATOMY, destination, fallback)

// Одноразовая заготовка принадлежит превращению, пока её не занял другой персонаж.
/mob/proc/try_transformation_transfer(mob/destination, mind_transfer = TRUE, transfer_after = TRUE, force_key_move = FALSE, datum/callback/validate)
	if(destination == src)
		return FALSE
	if(try_transfer_identity(destination, mind_transfer, transfer_after, force_key_move, validate))
		return TRUE
	if(!QDELETED(destination) && !destination.key && !destination.mind && !destination.client)
		qdel(destination)
	return FALSE

// Для двух существующих тел решение об освобождении каждого остаётся у их владельца.
/mob/proc/try_transfer_identity(mob/destination, mind_transfer = TRUE, transfer_after = TRUE, force_key_move = FALSE, datum/callback/validate)
	if(QDELETED(src) || QDELETED(destination) || destination == src || destination.key || destination.mind || destination.client)
		return FALSE
	var/datum/mind/person = mind
	if(person && mind_transfer)
		var/was_active = person.active
		if(!transfer_after)
			person.active = FALSE
		var/accepted = person.try_transfer_from(src, destination, force_key_move, validate)
		if(!accepted && !QDELETED(person) && person.current == src)
			person.active = was_active
		return accepted
	if(transfer_after && ckey)
		var/previous_key = ckey
		return transfer_ckey(destination, validate = validate) && !QDELETED(destination) && destination.ckey == previous_key
	// У моба без игрока и разума переносить нечего.
	return !validate || validate.Invoke()

// Во время анимации оставляем экипировку и облик у владельца до решения о переносе.
/mob/living/carbon/proc/begin_primate_transformation()
	. = CALLBACK(src, PROC_REF(can_finish_primate_change), mind, key, dna, dna?.species, stat == DEAD)
	mob_transforming = TRUE
	Paralyze(TRANSFORMATION_DURATION, ignore_canstun = TRUE)
	invisibility = INVISIBILITY_MAXIMUM

/mob/living/carbon/proc/monkeyize(tr_flags = (TR_KEEPITEMS | TR_KEEPVIRUS | TR_KEEPSTUNS | TR_KEEPREAGENTS | TR_DEFAULTMSG))
	if(mob_transforming || transformation_timer)
		return
	var/previous_invisibility = invisibility
	var/datum/callback/validate = begin_primate_transformation()
	new /obj/effect/temp_visual/monkeyify(loc)
	transformation_timer = addtimer(CALLBACK(src, PROC_REF(finish_monkeyize), tr_flags, previous_invisibility, validate), TRANSFORMATION_DURATION, TIMER_UNIQUE)

/mob/living/carbon/proc/finish_monkeyize(tr_flags, previous_invisibility = invisibility, datum/callback/validate)
	transformation_timer = null
	return finish_primate_transformation(tr_flags, TRUE, previous_invisibility, validate)

/mob/living/carbon/proc/humanize(tr_flags = (TR_KEEPITEMS | TR_KEEPVIRUS | TR_KEEPSTUNS | TR_KEEPREAGENTS | TR_DEFAULTMSG))
	if(mob_transforming || transformation_timer)
		return
	var/previous_invisibility = invisibility
	var/datum/callback/validate = begin_primate_transformation()
	new /obj/effect/temp_visual/monkeyify/humanify(loc)
	sleep(TRANSFORMATION_DURATION)
	if(!QDELETED(src))
		return finish_primate_transformation(tr_flags, FALSE, previous_invisibility, validate)

/mob/living/carbon/proc/can_finish_primate_change(datum/mind/person, old_key, datum/dna/identity, datum/species/form, was_dead)
	SHOULD_NOT_SLEEP(TRUE)
	return !QDELETED(src) && loc && mind == person && key == old_key && (stat == DEAD) == was_dead && !QDELETED(identity) && dna == identity && !QDELETED(form) && form.is_active_on(src)

/mob/living/carbon/proc/primate_transfer_ready(datum/callback/validate, mob/living/carbon/destination, datum/species/form)
	SHOULD_NOT_SLEEP(TRUE)
	return validate.Invoke() && !QDELETED(destination) && destination.loc == loc && !QDELETED(form) && form.is_active_on(destination)

/mob/living/carbon/proc/cancel_primate_change(previous_invisibility, mob/living/carbon/destination)
	if(!QDELETED(destination) && !destination.key && !destination.client && !destination.mind)
		qdel(destination)
	if(!QDELETED(src))
		mob_transforming = FALSE
		invisibility = previous_invisibility

/mob/living/carbon/proc/finish_primate_transformation(tr_flags, to_monkey, previous_invisibility, datum/callback/validate)
	if(QDELETED(src))
		return
	if(!validate)
		validate = CALLBACK(src, PROC_REF(can_finish_primate_change), mind, key, dna, dna?.species, stat == DEAD)
	if(!validate.Invoke())
		return cancel_primate_change(previous_invisibility)

	mob_transforming = TRUE
	var/list/missing_limbs = get_missing_limbs()
	var/mob/living/carbon/destination
	if(to_monkey)
		destination = new /mob/living/carbon/monkey(loc)
		if(tr_flags & TR_HASHNAME)
			destination.name = "monkey ([copytext_char(md5(real_name), 2, 6)])"
			destination.real_name = destination.name
	else
		destination = new /mob/living/carbon/human(loc)

	if(!validate.Invoke() || QDELETED(destination) || !dna.transfer_identity(destination) || !validate.Invoke())
		return cancel_primate_change(previous_invisibility, destination)
	var/datum/species/form = destination.dna.species
	destination.updateappearance(icon_update = !to_monkey, mutcolor_update = !to_monkey)
	if(!primate_transfer_ready(validate, destination, form))
		return cancel_primate_change(previous_invisibility, destination)
	if(!to_monkey)
		if(findtext(destination.dna.real_name, "monkey", 1, 7))
			destination.real_name = random_unique_name(destination.gender)
			destination.dna.generate_unique_enzymes(destination)
		else
			destination.real_name = destination.dna.real_name
		destination.name = destination.real_name
	if(tr_flags & TR_KEEPSE)
		// До подтверждения переноса нельзя менять гены исходного тела через общую ссылку.
		destination.dna.mutation_index = dna.mutation_index.Copy()
		destination.dna.default_mutation_genes = dna.default_mutation_genes.Copy()
		destination.dna.set_se(to_monkey, GET_INITIALIZED_MUTATION(RACEMUT))
		if(!to_monkey)
			destination.domutcheck()

	if(!primate_transfer_ready(validate, destination, form))
		return cancel_primate_change(previous_invisibility, destination)
	var/list/generated_parts = length(missing_limbs) ? destination.limbs_by_id?.Copy() : null
	var/list/generated
	var/list/generated_items
	if((tr_flags & TR_KEEPORGANS) || length(missing_limbs))
		generated = destination.internal_organs.Copy()
	if(tr_flags & TR_KEEPORGANS)
		generated_items = destination.generated_anatomy_items()
	if(!try_transformation_transfer(destination, validate = CALLBACK(src, PROC_REF(primate_transfer_ready), validate, destination, form)))
		return cancel_primate_change(previous_invisibility)
	if(QDELETED(src))
		return destination

	if(tr_flags & TR_KEEPORGANS)
		destination.discard_transformation_organs(generated, generated_items)
		if(QDELETED(src) || QDELETED(destination))
			return destination
	destination.suiciding = suiciding
	destination.hellbound = hellbound
	destination.a_intent = to_monkey ? INTENT_HARM : INTENT_HELP
	if(tr_flags & TR_KEEPITEMS)
		var/list/dropped = drop_transformation_equipment(!to_monkey)
		for(var/obj/item/item as anything in dropped)
			if(!QDELETED(item) && !item.anchored && item.loc == destination.loc)
				destination.equip_to_appropriate_slot(item)

	if(tr_flags & TR_KEEPVIRUS)
		destination.diseases = diseases
		diseases = list()
		for(var/datum/disease/disease as anything in destination.diseases)
			disease.affected_mob = destination
		if(!to_monkey)
			destination.med_hud_set_status()
	if(tr_flags & TR_KEEPDAMAGE)
		destination.setToxLoss(getToxLoss(), FALSE)
		destination.adjustBruteLoss(getBruteLoss(), FALSE)
		destination.setOxyLoss(getOxyLoss(), FALSE)
		destination.setCloneLoss(getCloneLoss(), FALSE)
		destination.adjustFireLoss(getFireLoss(), FALSE)
		if(!(tr_flags & TR_KEEPORGANS))
			destination.setOrganLoss(ORGAN_SLOT_BRAIN, getOrganLoss(ORGAN_SLOT_BRAIN))
		destination.adjustStaminaLoss(getStaminaLoss(), FALSE)
		destination.updatehealth()
		destination.radiation = radiation

	var/datum/antagonist/changeling/changeling = destination.mind?.has_antag_datum(/datum/antagonist/changeling)
	if(changeling)
		if(to_monkey)
			changeling.purchasedpowers += new /datum/action/changeling/humanform
		else
			for(var/datum/action/changeling/humanform/power in changeling.purchasedpowers)
				changeling.purchasedpowers -= power
		changeling.regain_powers()

	for(var/obj/item/bodypart/chest/chest in bodyparts.Copy())
		if(!QDELETED(chest) && chest.owner == src && chest.cavity_item)
			chest.transfer_cavity_item(destination)

	// Список отсутствующих мест содержит их идентификаторы, в том числе у дополнительных рук.
	for(var/id in missing_limbs)
		var/obj/item/bodypart/part = generated_parts?[id]
		if(QDELETED(part) || part.owner != destination || destination.limbs_by_id?[id] != part)
			continue
		if(!(tr_flags & TR_KEEPORGANS))
			for(var/obj/item/organ/organ as anything in part.get_organs())
				if(QDELETED(organ) || organ.owner != destination || !(organ in generated) || organ.contains_identity() || (changeling && istype(organ, /obj/item/organ/brain)))
					continue
				organ.remove_for_transformation()
				if(!QDELETED(organ))
					organ.discard_unclaimed(destination.drop_location())
		var/atom/fallback = destination.drop_location()
		part.drop_limb(TRUE)
		if(!QDELETED(part) && !part.owner && part.loc == fallback && !length(part.contents))
			qdel(part)

	if(tr_flags & TR_KEEPORGANS)
		transfer_transformation_organs(destination)
	if(tr_flags & TR_KEEPIMPLANTS)
		transfer_transformation_implants(destination)
	if(tr_flags & TR_DEFAULTMSG)
		to_chat(destination, span_bold(to_monkey ? "Теперь вы обезьяна." : "Теперь вы человек."))

	if(QDELETED(src) || QDELETED(destination) || mind || key || client)
		return cancel_primate_change(previous_invisibility)
	transfer_trait_datums(destination)
	transfer_observers_to(destination)
	for(var/field in loc?.vars)
		if(loc.vars[field] == src)
			loc.vars[field] = destination
	if(!QDELETED(src) && !mind && !key && !client)
		qdel(src)
	return destination

/mob/living/carbon/proc/drop_transformation_equipment(force)
	var/list/equipment = get_equipped_items(TRUE)
	equipment |= held_items
	var/list/dropped = list()
	var/atom/fallback = drop_location()
	for(var/obj/item/item in equipment)
		if(QDELETED(item) || item.loc != src || !dropItemToGround(item, force))
			continue
		if(force && client)
			client.screen -= item
		if(!QDELETED(item) && item.loc == fallback)
			dropped += item
	return dropped

// Установленный предмет остаётся частью старого тела до переноса разума.
// Сброс на пол запустил бы обычное извлечение и забрал игрока до превращения.
/mob/living/carbon/proc/drop_transformation_items(delete_items = FALSE)
	for(var/obj/item/W in src)
		if(W == consciousness_carrier || (SEND_SIGNAL(W, COMSIG_ITEM_CHECK_SOCKET) & COMPONENT_ITEM_INSTALLED))
			continue
		if(delete_items)
			qdel(W)
		else
			dropItemToGround(W)

/mob/proc/AIize(transfer_after = TRUE)
	if(mob_transforming)
		return
	var/list/turf/landmark_loc = list()
	for(var/obj/effect/landmark/start/ai/sloc in GLOB.landmarks_list)
		if(locate(/mob/living/silicon/ai) in sloc.loc)
			continue
		var/obj/machinery/ai/data_core/core = locate() in sloc.loc
		if(core && (locate(/mob/living/silicon/ai) in core))
			continue
		if(sloc.primary_ai)
			LAZYCLEARLIST(landmark_loc)
			landmark_loc += sloc.loc
			break
		landmark_loc += sloc.loc
	if(!landmark_loc.len)
		to_chat(src, "Oh god sorry we can't find an unoccupied AI spawn location, so we're spawning you on top of someone.")
		for(var/obj/effect/landmark/start/ai/sloc in GLOB.landmarks_list)
			landmark_loc += sloc.loc

	if(!landmark_loc.len)
		message_admins("Could not find ai landmark for [src]. Yell at a mapper! We are spawning them at their current location.")
		landmark_loc += loc

	if(client)
		stop_sound_channel(CHANNEL_LOBBYMUSIC)

	var/datum/mind/person = mind
	var/was_active = person?.active
	mob_transforming = TRUE
	if(person && !transfer_after)
		person.active = FALSE
	// Создаваемый ИИ принимает разум в Initialize().
	var/mob/living/silicon/ai/ai = new(pick(landmark_loc), null, src)
	if(QDELETED(ai) || (person && (person.current != ai || ai.mind != person)) || (!person && !try_transformation_transfer(ai, transfer_after = transfer_after)))
		if(!QDELETED(person) && person.current == src)
			person.active = was_active
		if(!QDELETED(src))
			mob_transforming = FALSE
		return
	if(!QDELETED(src) && iscarbon(src))
		var/mob/living/carbon/body = src
		body.drop_transformation_items()
	qdel(src)
	return ai

/mob/living/carbon/human/proc/Robotize(delete_items = 0, transfer_after = TRUE, client/cyborg_preferences = null)
	if(mob_transforming)
		return
	mob_transforming = TRUE
	var/mob/living/silicon/robot/R = new(loc, null, !!cyborg_preferences)
	// При позднем входе Login() показывает законы уже во время переноса сознания.
	if(cyborg_preferences)
		setup_silicon_law_prefs(R, cyborg_preferences)
	R.gender = gender
	R.invisibility = 0
	if(!try_transformation_transfer(R, transfer_after = transfer_after))
		if(!QDELETED(src))
			mob_transforming = FALSE
		return
	if(!QDELETED(src))
		drop_transformation_items(delete_items)

	R.apply_pref_name("cyborg")

	if(R.mmi)
		R.mmi.name = "Man-Machine Interface: [real_name]"
		if(R.mmi.brain)
			R.mmi.brain.name = "[real_name]'s brain"
		if(R.mmi.brainmob)
			R.mmi.brainmob.real_name = real_name //the name of the brain inside the cyborg is the robotized human's name.
			R.mmi.brainmob.name = real_name

	R.fuzzy = fuzzy

	R.job = "Cyborg"
	R.notify_ai(NEW_BORG)

	. = R
	qdel(src)

// Все необратимые изменения исходного тела выполняются после подтверждения переноса.
/mob/proc/finish_animal_transformation(mob/living/animal, mind_transfer, message, equipment_only = FALSE)
	if(mob_transforming || QDELETED(src))
		if(!QDELETED(animal) && !animal.key && !animal.mind)
			qdel(animal)
		return
	mob_transforming = TRUE
	if(!try_transformation_transfer(animal, mind_transfer))
		if(!QDELETED(src))
			mob_transforming = FALSE
		return
	if(!QDELETED(src) && iscarbon(src))
		var/mob/living/carbon/body = src
		if(equipment_only)
			body.drop_transformation_equipment(TRUE)
		else if(ishuman(body))
			body.drop_transformation_items()
	to_chat(animal, span_bold(message))
	qdel(src)
	return animal

/mob/living/carbon/human/proc/Alienize(mind_transfer = TRUE)
	if(mob_transforming)
		return
	var/alien_type = pick(/mob/living/carbon/alien/humanoid/hunter, /mob/living/carbon/alien/humanoid/sentinel, /mob/living/carbon/alien/humanoid/drone)
	var/mob/living/carbon/alien/humanoid/alien = new alien_type(loc)
	alien.a_intent = INTENT_HARM
	return finish_animal_transformation(alien, mind_transfer, "Теперь вы ксеноморф.")

/mob/living/carbon/human/proc/slimeize(reproduce, mind_transfer = TRUE)
	if(mob_transforming)
		return
	var/mob/living/simple_animal/slime/slime = new(loc)
	slime.a_intent = INTENT_HARM
	var/count = reproduce ? pick(14;2, 3, 4) : 1
	var/food = round(nutrition / count)
	var/atom/origin = loc
	if(reproduce)
		slime.set_nutrition(food)
	if(!finish_animal_transformation(slime, mind_transfer, "Теперь вы слайм. Скри-и-и!"))
		return
	// Остальных потомков создаём только при успешном превращении.
	if(reproduce)
		step_away(slime, origin)
		for(var/i in 2 to count)
			var/mob/living/simple_animal/slime/offspring = new(origin)
			offspring.set_nutrition(food)
			step_away(offspring, origin)
	return slime

/mob/proc/become_overmind(starting_points = 60, mind_transfer = FALSE)
	if(mob_transforming)
		return
	var/mob/camera/blob/overmind = new(get_turf(src), starting_points)
	if(!try_transformation_transfer(overmind, mind_transfer))
		return
	qdel(src)
	return overmind

/mob/living/carbon/human/proc/corgize(mind_transfer = TRUE)
	if(mob_transforming)
		return
	var/mob/living/simple_animal/pet/dog/corgi/corgi = new(loc)
	corgi.a_intent = INTENT_HARM
	return finish_animal_transformation(corgi, mind_transfer, "Теперь вы корги. Гав-гав!")

/mob/living/carbon/proc/gorillize(mind_transfer = TRUE)
	if(mob_transforming)
		return
	var/mob/living/simple_animal/hostile/gorilla/gorilla = new(get_turf(src))
	gorilla.a_intent = INTENT_HARM
	. = finish_animal_transformation(gorilla, mind_transfer, "Теперь вы горилла. У-у-у!", equipment_only = TRUE)
	if(.)
		SSblackbox.record_feedback("amount", "gorillas_created", 1)

/mob/proc/Animalize(mind_transfer = TRUE)
	if(mob_transforming)
		return
	var/datum/mind/person = mind
	var/mobpath = tgui_input_list(usr, "В моба какого типа превратить [src]?", "Выбор типа", typesof(/mob/living/simple_animal))
	if(!ispath(mobpath, /mob/living/simple_animal) || QDELETED(src) || mob_transforming || person != mind)
		return
	if(person)
		var/transfer_choice = tgui_alert(usr, "Перенести разум в нового моба?", "Перенос разума", list("Да", "Нет"))
		if(isnull(transfer_choice) || QDELETED(src) || mob_transforming || person != mind)
			return
		mind_transfer = transfer_choice == "Да"
	var/mob/living/simple_animal/animal = new mobpath(loc)
	if(QDELETED(animal))
		return
	animal.a_intent = INTENT_HARM
	return finish_animal_transformation(animal, mind_transfer, "Вы чувствуете в себе звериные повадки.")


/* Certain mob types have problems and should not be allowed to be controlled by players.
 *
 * This proc is here to force coders to manually place their mob in this list, hopefully tested.
 * This also gives a place to explain -why- players shouldnt be turn into certain mobs and hopefully someone can fix them.
 */
/mob/proc/safe_animal(MP)

//Bad mobs! - Remember to add a comment explaining what's wrong with the mob
	if(!MP)
		return FALSE	//Sanity, this should never happen.

	if(ispath(MP, /mob/living/simple_animal/hostile/construct))
		return FALSE //Verbs do not appear for players.

//Good mobs!
	if(ispath(MP, /mob/living/simple_animal/pet/cat))
		return TRUE
	if(ispath(MP, /mob/living/simple_animal/pet/dog/corgi))
		return TRUE
	if(ispath(MP, /mob/living/simple_animal/crab))
		return TRUE
	if(ispath(MP, /mob/living/simple_animal/hostile/carp))
		return TRUE
	/*if(ispath(MP, /mob/living/simple_animal/hostile/mushroom))
		return TRUE*/
	if(ispath(MP, /mob/living/simple_animal/hostile/construct/shade))
		return TRUE
	if(ispath(MP, /mob/living/simple_animal/hostile/killertomato))
		return TRUE
	if(ispath(MP, /mob/living/simple_animal/mouse))
		return TRUE //It is impossible to pull up the player panel for mice (Fixed! - Nodrak)
	if(ispath(MP, /mob/living/simple_animal/hostile/bear))
		return TRUE //Bears will auto-attack mobs, even if they're player controlled (Fixed! - Nodrak)
	if(ispath(MP, /mob/living/simple_animal/parrot))
		return TRUE //Parrots are no longer unfinished! -Nodrak

	//Not in here? Must be untested!
	return FALSE

#undef TRANSFORMATION_DURATION

/mob/living/proc/turn_into_pickle()
	if(mob_transforming)
		return
	if(istype(src, /mob/living/simple_animal/pickle))
		var/mob/living/simple_animal/pickle/pickle = src
		if(!pickle.restore_body())
			return
		qdel(src)
		return
	var/mob/living/simple_animal/pickle/new_pickle = new(get_turf(src))
	if(!try_transformation_transfer(new_pickle))
		return
	new_pickle.original_body = src
	var/obj/item/card/id/mob_access_card = get_idcard()
	if(mob_access_card)
		new_pickle.access_card = mob_access_card
	forceMove(new_pickle)
