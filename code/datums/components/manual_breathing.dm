/datum/component/manual_breathing
	dupe_mode = COMPONENT_DUPE_UNIQUE

	var/obj/item/organ/lungs/L
	var/warn_grace = FALSE
	var/warn_dying = FALSE
	var/last_breath
	var/check_every = 12 SECONDS
	var/grace_period = 6 SECONDS
	var/damage_rate = 1 // organ damage taken per tick
	var/datum/emote/next_breath_type = /datum/emote/inhale

/datum/component/manual_breathing/Initialize()
	if(!iscarbon(parent))
		return COMPONENT_INCOMPATIBLE

/datum/component/manual_breathing/Destroy(force, silent)
	if(!silent && !QDELETED(parent))
		to_chat(parent, span_notice("Вы снова дышите автоматически."))
	if(force && iscarbon(parent))
		UnregisterFromParent()
	return ..()

/datum/component/manual_breathing/RegisterWithParent()
	RegisterSignal(parent, COMSIG_MOB_EMOTE, PROC_REF(check_emote))
	RegisterSignals(parent, list(COMSIG_MOB_ORGAN_ADD, COMSIG_MOB_ORGAN_REMOVE, COMSIG_MOB_STATCHANGE), PROC_REF(sync_lungs))
	sync_lungs(parent)
	if(L)
		to_chat(parent, span_notice("Вы внезапно осознаёте, что теперь вам нужно дышать вручную."))

/datum/component/manual_breathing/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_MOB_EMOTE, COMSIG_MOB_ORGAN_ADD, COMSIG_MOB_ORGAN_REMOVE, COMSIG_MOB_STATCHANGE))
	L = null
	STOP_PROCESSING(SSdcs, src)

// COMSIG_LIVING_REVIVE приходит ещё до проверки, удалось ли оживить тело.
/datum/component/manual_breathing/proc/sync_lungs(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent)
		return
	var/obj/item/organ/lungs/current
	if(!QDELETED(body) && body.stat != DEAD)
		current = body.getorganslot(ORGAN_SLOT_LUNGS)
	if(!istype(current) || QDELETED(current) || current.owner != body)
		current = null
	if(current == L)
		return
	L = current
	if(!L)
		STOP_PROCESSING(SSdcs, src)
		return
	last_breath = world.time
	warn_grace = FALSE
	warn_dying = FALSE
	START_PROCESSING(SSdcs, src)

/datum/component/manual_breathing/process()
	var/mob/living/carbon/body = parent
	if(QDELETED(body) || body.stat == DEAD || QDELETED(L) || L.owner != body || body.getorganslot(ORGAN_SLOT_LUNGS) != L)
		L = null
		return PROCESS_KILL

	if(world.time > (last_breath + check_every + grace_period))
		if(!warn_dying)
			to_chat(body, span_userdanger("Вы задыхаетесь! Пора [next_breath_type == /datum/emote/inhale ? "вдохнуть" : "выдохнуть"] (*[initial(next_breath_type.key)])!"))
			warn_dying = TRUE

		if(!(body.status_flags & GODMODE))
			// adjustOrganLoss() дополнительно вызвал бы кашель и головокружение через onDamage().
			L.applyOrganDamage(damage_rate)
			body.losebreath += 0.8
	else if(world.time > (last_breath + check_every))
		if(!warn_grace)
			to_chat(body, span_danger("Вам нужно [next_breath_type == /datum/emote/inhale ? "вдохнуть" : "выдохнуть"] (*[initial(next_breath_type.key)])."))
			warn_grace = TRUE

/datum/component/manual_breathing/proc/check_emote(mob/living/carbon/user, datum/emote/emote)
	SIGNAL_HANDLER
	if(QDELETED(src) || user != parent || QDELETED(L) || L.owner != user || user.stat == DEAD)
		return
	if(emote.type == next_breath_type)
		if(next_breath_type == /datum/emote/inhale)
			next_breath_type = /datum/emote/exhale
		else
			next_breath_type = /datum/emote/inhale

		warn_grace = FALSE
		warn_dying = FALSE
		last_breath = world.time

		user.losebreath = max(0, user.losebreath - 0.4)
