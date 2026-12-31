/obj/effect/proc_holder/spell/targeted/shapeshift
	name = "Shapechange"
	desc = "Take on the shape of another for a time to use their natural abilities. Once you've made your choice it cannot be changed."
	clothes_req = NONE
	charge_max = 200
	cooldown_min = 50
	range = -1
	include_user = 1
	invocation = "RAC'WA NO!"
	invocation_type = "shout"
	action_icon_state = "shapeshift"

	var/revert_on_death = TRUE
	var/die_with_shapeshifted_form = TRUE
	var/convert_damage = TRUE //If you want to convert the caster's health to the shift, and vice versa.
	var/convert_damage_type = BRUTE //Since simplemobs don't have advanced damagetypes, what to convert damage back into.
	var/shapeshift_type
	var/remove_on_restore = FALSE
	var/list/possible_shapes = list(/mob/living/simple_animal/mouse,\
		/mob/living/simple_animal/pet/dog/corgi,\
		/mob/living/simple_animal/hostile/carp/ranged/chaos,\
		/mob/living/simple_animal/bot/ed209,\
		/mob/living/simple_animal/hostile/poison/giant_spider/hunter/viper,\
		/mob/living/simple_animal/hostile/construct/armored)

/obj/effect/proc_holder/spell/targeted/shapeshift/cast(list/targets, mob/user = usr)
	var/mob/living/caster = user
	if(!istype(caster) || !(caster in targets) || !granted_to(caster))
		return FALSE
	if(locate(/obj/shapeshift_holder) in caster)
		return Restore(caster)
	if(!shapeshift_type)
		var/datum/mind/person = caster.mind
		var/old_key = caster.key
		var/list/forms = list()
		for(var/mob/living/form as anything in possible_shapes)
			forms[initial(form.name)] = form
		var/choice = tgui_input_list(caster, "Выберите животную форму!", "Время превращений!", forms)
		if(QDELETED(src) || QDELETED(caster) || caster.mind != person || caster.key != old_key || !granted_to(caster) || shapeshift_type || caster.incapacitated() || caster.mob_transforming || (locate(/obj/shapeshift_holder) in caster))
			return FALSE
		// Как и прежде, отказ от выбора закрепляет случайный облик.
		shapeshift_type = forms[choice || pick(forms)]
	return Shapeshift(caster)

/obj/effect/proc_holder/spell/targeted/shapeshift/proc/granted_to(mob/living/body)
	return !QDELETED(src) && !QDELETED(body) && action?.owner == body && ((src in body.mob_spell_list) || (src in body.mind?.spell_list))

/obj/effect/proc_holder/spell/targeted/shapeshift/proc/Shapeshift(mob/living/caster, datum/callback/validate)
	if(QDELETED(src) || QDELETED(caster) || (action?.owner && !granted_to(caster)))
		return FALSE
	return caster.begin_shapeshift(shapeshift_type, src, validate)

/obj/effect/proc_holder/spell/targeted/shapeshift/proc/Restore(mob/living/shape)
	if(QDELETED(shape))
		return FALSE
	var/obj/shapeshift_holder/holder = locate() in shape
	if(!holder || holder.source != src || holder.shape != shape)
		return FALSE
	return holder.restore()

// Выданная телом способность следует за временной формой только до возврата.
/obj/effect/proc_holder/spell/targeted/shapeshift/revoke()
	var/mob/body = action?.owner
	if(body)
		var/obj/shapeshift_holder/holder = locate() in body
		if(holder?.source == src && holder.slink)
			remove_on_restore = TRUE
			return
	return ..()

/obj/effect/proc_holder/spell/targeted/shapeshift/proc/on_shift(mob/living/caster, mob/living/shape)
	return

/obj/effect/proc_holder/spell/targeted/shapeshift/proc/on_return(mob/living/caster, mob/living/shape)
	return

/obj/effect/proc_holder/spell/targeted/shapeshift/dragon
	name = "Dragon Form"
	desc = "Take on the shape a lesser ash drake."
	invocation = "RAAAAAAAAWR!"

	shapeshift_type = /mob/living/simple_animal/hostile/megafauna/dragon/lesser

/mob/living/proc/begin_shapeshift(shape_type, obj/effect/proc_holder/spell/targeted/shapeshift/spell, datum/callback/validate, holder_type = /obj/shapeshift_holder)
	if(QDELETED(src) || !loc || stat == DEAD || mob_transforming || !ispath(shape_type, /mob/living) || !ispath(holder_type, /obj/shapeshift_holder))
		return
	if(locate(/obj/shapeshift_holder) in src)
		to_chat(src, span_warning("Вы уже сменили облик!"))
		return
	var/atom/origin = loc
	var/datum/mind/person = mind
	var/old_key = key
	var/mob/living/shape = new shape_type(origin)
	if(QDELETED(shape) || shape.mind || shape.key || shape.client)
		return
	shape.share_training_origin(src)
	if(isanimal(shape))
		var/mob/living/simple_animal/animal = shape
		animal.toggle_ai(AI_OFF)
		animal.wander = FALSE
	var/obj/shapeshift_holder/holder = new holder_type(shape)
	if(!QDELETED(holder) && !QDELETED(src) && !mob_transforming && loc == origin && mind == person && key == old_key && holder.enter(src, spell, validate))
		return holder
	if(!QDELETED(holder))
		qdel(holder)
	if(!QDELETED(shape) && !shape.mind && !shape.client && !shape.key)
		qdel(shape)

/obj/shapeshift_holder
	name = "Shapeshift holder"
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ON_FIRE | UNACIDABLE | ACID_PROOF
	var/mob/living/stored
	var/mob/living/shape
	var/datum/soullink/shapeshift/slink
	var/obj/effect/proc_holder/spell/targeted/shapeshift/source
	var/datum/weakref/person_ref
	var/original_ckey
	var/busy = FALSE
	var/revert_on_death = TRUE
	var/die_with_shape = TRUE
	var/damage_type
	var/list/old_whitelist
	var/list/old_blacklist
	var/old_clothes_req
	var/datum/action/innate/return_to_body/retry

/obj/shapeshift_holder/Initialize(mapload)
	. = ..()
	if(!isliving(loc))
		return INITIALIZE_HINT_QDEL
	shape = loc

/obj/shapeshift_holder/proc/enter(mob/living/caster, obj/effect/proc_holder/spell/targeted/shapeshift/spell, datum/callback/validate)
	if(busy || stored || QDELETED(shape) || (spell && QDELETED(spell)))
		return FALSE
	busy = TRUE
	stored = caster
	source = spell
	var/atom/origin = caster.loc
	var/datum/mind/person = caster.mind
	var/old_key = caster.key
	var/mob/granted = spell?.action?.owner
	if(granted && (granted != caster || !spell.granted_to(caster)))
		return FALSE
	if(spell)
		revert_on_death = spell.revert_on_death
		die_with_shape = spell.die_with_shapeshifted_form
		if(spell.convert_damage)
			damage_type = spell.convert_damage_type
			if(caster.maxHealth > 0)
				shape.apply_damage((caster.maxHealth - caster.health) / caster.maxHealth * shape.maxHealth, damage_type, forced = TRUE, wound_bonus = CANT_WOUND)
	if(QDELETED(src) || QDELETED(caster) || caster.loc != origin || caster.mob_transforming || QDELETED(shape) || shape.stat == DEAD)
		return FALSE
	caster.mob_transforming = TRUE
	if(caster.buckled)
		caster.buckled.unbuckle_mob(caster, force = TRUE)
	if(!QDELETED(src) && !QDELETED(caster) && caster.loc == origin)
		caster.forceMove(src)
	var/datum/callback/check = CALLBACK(src, PROC_REF(can_enter), origin, person, old_key, granted, validate)
	if(QDELETED(src) || !check.Invoke() || !caster.try_transfer_identity(shape, validate = check))
		if(!QDELETED(caster))
			caster.mob_transforming = FALSE
			if(caster.loc == src)
				caster.forceMove(!QDELETED(origin) ? origin : get_turf(shape))
		return FALSE
	// При выходе из Мансуса обработчик переноса высаживает обе формы на один тайл.
	if(!QDELETED(src) && !QDELETED(person) && can_finish_entry(caster, person) && isturf(shape.loc) && caster.loc == shape.loc)
		caster.forceMove(src)
	if(QDELETED(src) || !can_finish_entry(caster, person) || caster.loc != src)
		if(!QDELETED(caster))
			caster.mob_transforming = FALSE
		return FALSE
	if(shape.mind)
		person_ref = WEAKREF(shape.mind)
	original_ckey = shape.ckey
	slink = soullink(/datum/soullink/shapeshift, caster, shape)
	slink.source = src
	RegisterSignal(src, COMSIG_PARENT_PREQDELETED, PROC_REF(on_holder_deleting))
	RegisterSignal(shape, COMSIG_PARENT_PREQDELETED, PROC_REF(on_shape_deleting))
	RegisterSignal(caster, COMSIG_PARENT_PREQDELETED, PROC_REF(on_caster_predelete))
	RegisterSignal(caster, COMSIG_PARENT_QDELETING, PROC_REF(on_caster_deleting))
	if(!QDELETED(spell))
		RegisterSignal(spell, COMSIG_PARENT_QDELETING, PROC_REF(on_spell_deleting))
		old_whitelist = spell.mobs_whitelist
		old_blacklist = spell.mobs_blacklist
		old_clothes_req = spell.clothes_req
		spell.mobs_whitelist = null
		spell.mobs_blacklist = null
		spell.clothes_req = NONE
		if(spell in caster.mob_spell_list)
			shape.AddSpell(spell)
		spell.on_shift(caster, shape)
	else if(spell)
		allow_retry()
	busy = FALSE
	return !QDELETED(src)

/obj/shapeshift_holder/proc/can_finish_entry(mob/living/caster, datum/mind/person)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(caster) || QDELETED(shape) || stored != caster || loc != shape || caster.training_origin != shape.training_origin)
		return FALSE
	if(!caster.mob_transforming || caster.mind || caster.key || caster.client)
		return FALSE
	return !person || (!QDELETED(person) && shape.mind == person && person.current == shape)

/obj/shapeshift_holder/proc/can_enter(atom/origin, datum/mind/person, old_key, mob/granted, datum/callback/validate)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(src) || QDELETED(stored) || QDELETED(shape) || QDELETED(origin) || stored.loc != src || loc != shape || shape.loc != origin || stored.training_origin != shape.training_origin)
		return FALSE
	if(!stored.mob_transforming || stored.mind != person || stored.key != old_key || stored.stat == DEAD || shape.stat == DEAD)
		return FALSE
	if(source && (QDELETED(source) || (granted && (granted != stored || !source.granted_to(stored)))))
		return FALSE
	return !validate || validate.Invoke()

/obj/shapeshift_holder/proc/can_return(turf/destination)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(stored) || QDELETED(shape) || !destination || stored.loc != src || loc != shape || get_turf(shape) != destination || stored.training_origin != shape.training_origin)
		return FALSE
	if(person_ref)
		return !QDELETED(shape.mind) && shape.mind == person_ref.resolve() && shape.mind.current == shape
	return !shape.mind && shape.ckey == original_ckey

/obj/shapeshift_holder/proc/on_holder_deleting(obj/shapeshift_holder/holder, force)
	SIGNAL_HANDLER
	if(!slink || QDELETED(stored) || QDELETED(shape) || stored.loc != src || loc != shape)
		return
	// До Destroy ещё можно отменить удаление при вложенном вызове или невозможности возврата.
	if(!busy && restore(deleting_holder = TRUE))
		return
	if(!force && slink)
		return TRUE

/obj/shapeshift_holder/proc/on_shape_deleting(mob/living/body, force)
	SIGNAL_HANDLER
	if(!slink || body != shape)
		return
	// После записи разума форма ещё хранит способности тела до завершения возврата.
	if(busy && !force)
		return TRUE
	if(!busy)
		restore(deleting_shape = TRUE)
	// Даже при успешном возврате обработчик переноса мог отдать форму другому игроку.
	if(!force && !QDELETED(body) && (body.key || body.mind || body.client))
		return TRUE

/obj/shapeshift_holder/proc/on_caster_predelete(mob/living/body, force)
	SIGNAL_HANDLER
	if(!force && busy && body == stored && (body.mind || body.key || body.client))
		return TRUE

/obj/shapeshift_holder/proc/on_caster_deleting(mob/living/body)
	SIGNAL_HANDLER
	if(body != stored)
		return
	// Разрываем связь до ownerDies, а держатель удаляем после выхода тела из contents.
	unlink_form()
	QDEL_IN(src, 0)

/obj/shapeshift_holder/proc/on_spell_deleting(obj/effect/proc_holder/spell/spell)
	SIGNAL_HANDLER
	if(spell != source)
		return
	source = null
	allow_retry()

/obj/shapeshift_holder/proc/allow_retry()
	if(!QDELETED(src) && !QDELETED(stored) && !QDELETED(shape) && QDELETED(retry))
		retry = new(src)
		retry.Grant(shape)

/datum/action/innate/return_to_body
	name = "Return to Body"
	desc = "Повторить попытку вернуться в собственное тело."
	icon_icon = 'icons/mob/actions/actions_spells.dmi'
	button_icon_state = "shapeshift"

/datum/action/innate/return_to_body/Activate()
	var/obj/shapeshift_holder/holder = target
	if(istype(holder) && holder.retry == src && holder.shape == owner)
		holder.restore()

/obj/shapeshift_holder/Destroy()
	busy = TRUE
	if(slink)
		unlink_form()
	QDEL_NULL(retry)
	if(!QDELETED(stored) && stored.loc == src)
		stored.mob_transforming = FALSE
		var/turf/destination = get_turf(shape) || get_turf(src)
		if(destination)
			stored.forceMove(destination)
		else
			stored.moveToNullspace()
	stored = null
	shape = null
	source = null
	person_ref = null
	old_whitelist = null
	old_blacklist = null
	return ..()

/obj/shapeshift_holder/Moved()
	. = ..()
	if(!busy && slink && loc != shape)
		recover_connection()

/obj/shapeshift_holder/Exited(atom/movable/departing)
	. = ..()
	if(departing == stored && slink && !busy)
		recover_connection()

// При внешнем смещении сначала воссоединяем исходную пару и пробуем обычный возврат.
/obj/shapeshift_holder/proc/recover_connection(try_return = TRUE)
	if(QDELETED(src) || !slink || busy)
		return
	busy = TRUE
	if(!QDELETED(stored) && !QDELETED(shape) && stored.training_origin == shape.training_origin)
		if(loc != shape)
			forceMove(shape)
		if(!QDELETED(src) && !QDELETED(stored) && stored.loc != src && !stored.mind && !stored.key && !stored.client)
			stored.forceMove(src)
	busy = FALSE
	if(QDELETED(src))
		return
	if(QDELETED(stored) || QDELETED(shape) || stored.loc != src || loc != shape)
		if(!QDELETED(stored))
			stored.mob_transforming = FALSE
		qdel(src)
		return
	if(try_return)
		restore()

/obj/shapeshift_holder/proc/casterDeath()
	if(revert_on_death)
		restore()
	else if(!QDELETED(shape))
		shape.death()

/obj/shapeshift_holder/proc/shapeDeath()
	if(revert_on_death || !die_with_shape)
		restore()

/obj/shapeshift_holder/proc/unlink_form()
	QDEL_NULL(slink)
	UnregisterSignal(src, COMSIG_PARENT_PREQDELETED)
	if(shape)
		UnregisterSignal(shape, COMSIG_PARENT_PREQDELETED)
	if(stored)
		UnregisterSignal(stored, list(COMSIG_PARENT_PREQDELETED, COMSIG_PARENT_QDELETING))
	if(QDELETED(source))
		return
	UnregisterSignal(source, COMSIG_PARENT_QDELETING)
	source.mobs_whitelist = old_whitelist
	source.mobs_blacklist = old_blacklist
	source.clothes_req = old_clothes_req
	if(source.remove_on_restore || (QDELETED(stored) && (source in shape?.mob_spell_list)))
		source.revoke()
	else if(!QDELETED(stored) && (source in shape?.mob_spell_list))
		stored.AddSpell(source)
	source = null

/obj/shapeshift_holder/proc/restore(deleting_shape = FALSE, deleting_holder = FALSE)
	if(busy || !slink)
		return FALSE
	var/turf/destination = get_turf(shape)
	if(!can_return(destination))
		return FALSE
	busy = TRUE
	var/mob/living/body = stored
	var/mob/living/temporary = shape
	var/transferred = temporary.try_transfer_identity(body, validate = CALLBACK(src, PROC_REF(can_return), destination))
	// Общий перенос требует пустого источника. Если его уже заняли, завершаем только подтверждённый возврат своего разума.
	if(!transferred && slink && !QDELETED(body) && !QDELETED(temporary) && body.loc == src && loc == temporary && temporary.mind)
		var/datum/mind/person = person_ref?.resolve()
		transferred = person && temporary.mind != person && body.mind == person && person.current == body
	if(!transferred)
		busy = FALSE
		if(!QDELETED(src) && (QDELETED(body) || body.loc != src || loc != temporary))
			recover_connection(FALSE)
		return FALSE
	if(!slink || QDELETED(body) || QDELETED(temporary))
		return TRUE
	var/was_dead = body.stat == DEAD || (die_with_shape && temporary.stat == DEAD)
	var/stamcrit = !die_with_shape && temporary.stat == DEAD
	var/damage_percent = temporary.maxHealth > 0 ? (temporary.maxHealth - temporary.health) / temporary.maxHealth : 0
	if(!QDELETED(source))
		source.on_return(body, temporary)
	unlink_form()
	if(!QDELETED(body))
		body.mob_transforming = FALSE
		if(body.loc == src)
			body.forceMove(destination)
	// При внешнем удалении держателя его уже уберёт исходный qdel после сигнала.
	if(deleting_holder && loc == temporary)
		moveToNullspace()
	if(!QDELETED(body))
		if(was_dead)
			body.death()
		else if(stamcrit)
			body.adjustStaminaLoss(200)
		else if(damage_type)
			body.revive(full_heal = TRUE)
			if(!QDELETED(body))
				body.apply_damage(body.maxHealth * damage_percent, damage_type, forced = TRUE, wound_bonus = CANT_WOUND)
	if(!QDELETED(temporary) && !temporary.key && !temporary.mind && !temporary.client)
		temporary.release_shape_equipment(body, destination)
		if(!deleting_shape && !QDELETED(temporary) && !temporary.key && !temporary.mind && !temporary.client)
			qdel(temporary)
	if(!deleting_holder && !QDELETED(src))
		qdel(src)
	return TRUE

/mob/living/proc/release_shape_equipment(mob/living/body, turf/destination)
	return

/datum/soullink/shapeshift
	var/obj/shapeshift_holder/source

/datum/soullink/shapeshift/Destroy()
	source = null
	return ..()

/datum/soullink/shapeshift/ownerDies(gibbed, mob/living/owner)
	if(source)
		source.casterDeath()

/datum/soullink/shapeshift/sharerDies(gibbed, mob/living/sharer)
	if(source)
		source.shapeDeath()
